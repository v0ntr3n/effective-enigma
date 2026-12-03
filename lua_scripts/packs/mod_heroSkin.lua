local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/heroSkin/HeroSkinDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroSkinInfoUIAdapter=_RM"heroSkin.component.HeroSkinInfoUIAdapter"
HeroSkinStrengthUIAdapter=_RM"heroSkin.component.HeroSkinStrengthUIAdapter"
HeroSkinStarUIAdapter=_RM"heroSkin.component.HeroSkinStarUIAdapter"
LihuiSprite=_RU"lihui.LihuiSprite"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
CircularQueue=require("lib.CircularQueue")
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
PAGE_INFO=1
PAGE_STRENGTH=2
PAGE_STAR=3
page=nil
TYPE_DEFAULT=0
TYPE_FORMATION=1
type=nil
adapterMap={}
adapterMap[PAGE_INFO]=HeroSkinInfoUIAdapter
adapterMap[PAGE_STRENGTH]=HeroSkinStrengthUIAdapter
adapterMap[PAGE_STAR]=HeroSkinStarUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_STAR]={g.priceTypeConst.FC,g.priceTypeConst.GOLD}
currentAdapterClass=nil
adapterInsMap=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a._resourcesUI=nil
a.adapterInsMap={}
a.motion_id_map={}
a.hero_isLihui=c.hero_isLihui
a.current_id=c.id
a.skinItem=g.mainData.heroSkinData:getSkinById(a.current_id)
a.page=c.page or PAGE_INFO
a.type=c.type or TYPE_DEFAULT
a.is_other_view=c.is_other_view or false
a.item=g.mainData.heroSkinData:getSkinById(a.current_id)
a:initQueue(c.itemList)
a:dataReady()
end
function dataReady(a)
a:addNoter()
a:loadRes()
a:initLayout()
a:addHeroView()
a:setPage()
a:resetLastGiftNeedLevel()
a:updateRedPoint()
end
function loadRes(a)
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
g.assetManager:loadRes("common/wjlihuisjTX_renwu")
g.assetManager:loadRes("common/baowujinglian_ui_1")
end
function removeRes(a)
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
g.assetManager:removeRes("common/wjlihuisjTX_renwu")
g.assetManager:removeRes("common/baowujinglian_ui_1")
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_DetailMain")
a:addWidget(a.panel)
if(a.queue==nil)then
a.panel:getUIByName("Button_left"):setVisible(false)
a.panel:getUIByName("Button_right"):setVisible(false)
end
a.image_name=a.panel:getUIByName("Image_name")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.image_red=a.panel:getUIByName("Image_red")
a.Image_red_star=a.panel:getUIByName("Image_red_star")
a.label_heroName=a.panel:getUIByName("Label_heroName")
g.util.addLabelStrokeHex(a.label_heroName,"191473")
local b=a.skinItem.dbItem
if b.name_art then
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",b.name_art))
else
a.image_name:setVisible(false)
end
a.label_heroName:setText(b.name)
a:addEffectName(b)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._effect_util=a.ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
function addEffectName(a,b)
if a.armature_name then
a.armature_name:removeFromParentAndCleanup(true)
a.armature_name=nil
end
local c=b.dress_name_effect
if c then
g.assetManager:loadRes("common/"..c)
a.armature_name=UIEffectUtil:playArmature(c,nil,ccp(110,535),0,a.panel)
a.armature_name:setScale(0.8)
end
end
_B(_M,"addHeroView",2915)
function addLihuiSprite(a)
local b=a.skinItem.dbItem
local c=b.lh_id
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(c)
a.panel_hero:addChild(a.armature)
a.armature:setPosition(ccp(0,0))
end
function addArmature(a)
local b=a.skinItem.dbItem
local c=b.motion_id
local d=g.databaseManager.heroModelReader:getRowById(c)
a:loadArmatureRes(c)
local e={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=b["is_scale"],motion_effect=d["motion_effect"]}
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(0,25))
a.armature:setScale(1.38)
a.panel_hero:addNode(a.armature)
end
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556,"removeHeroView",5156,"initQueue",36,"createTabSound",1920,"createEventTable",2600)
function addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a.bagUpdate,a)
regNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,a.bagUpdate,a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.bagUpdate,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,a)
end
_B(_M,"bagUpdate",188)
function leftHandler(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["pre"]
a:touchChangeBrochure()
end
end
function rightHandler(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["next"]
a:touchChangeBrochure()
end
end
_B(_M,"setPage",2913)
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_information")
local d=a.panel:getUIByName("Button_lv")
local e=a.panel:getUIByName("Button_star")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17))
a.tabButtons:setAllDefaultSound()
local f={c,d,e}
a.btnList=f
local g={}
g[c]=function()a:_tabBtnsHandler(1)end
g[d]=function()a:_tabBtnsHandler(2)end
g[e]=function()a:_tabBtnsHandler(3)end
a.tabButtons:setButtons(g)
a.tabButtons:setDefaultSelect(f[b])
a.tabButtons:setBtnList(f)
a:setTabBtnListVisible()
end
_B(_M,"_tabBtnsHandler",1503)
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b={}
if(a.type==TYPE_DEFAULT)then
end
if a.is_other_view then
b[PAGE_STRENGTH]=true
end
if not a.item.isActivate then
b[PAGE_STRENGTH]=true
end
if not a.item.dbItem.heroSkin_dressStar_open then
b[PAGE_STAR]=true
end
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
function showUIAdapter(a,b)
local c=a.adapterMap[b]
if a.uiAdapter then
a.uiAdapter.panel:setVisible(false)
end
a.currentAdapterClass=c
a.currentAdapterPage=b
a.uiAdapter=a:getUIAdapter(b)
end
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=a.adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
c.is_other_view=a.is_other_view
c:setItem(a.item)
c.heroSkinDetailPanel=a
else
c:update(a.item)
end
c.panel:setVisible(true)
return c
end
function addResourceUI(a,b)
if(a._resourcesUI==nil)then
a._resourcesUI=a.ResourcesUI:new()
a:addChild(a._resourcesUI)
end
a._resourcesUI:regInfo(resourcesUIMap[b])
end
function updateRedPoint(a)
a.image_red:setVisible(a.skinItem:isSkinCanLevelUp())
a.Image_red_star:setVisible(a.skinItem:isSkinCanStarUp())
end
_B(_M,"createArmature",7279,"setIsPlayEffect",36)
function playStrengthEffect(a,b,c)
local d=function()
if b then
b(c)
end
end
a:createArmature("wujiangshengji_shengji_up",a.panel_pet,ccp(0,-140),2,d)
a:createArmature("wujiangshengji_shengji_down",a.panel_pet,ccp(0,-110),0)
end
_B(_M,"playStrengthSucessEffect",3772,"resetLastGiftNeedLevel",2431)
function getCurGiftNeedLevel(a)
local b=nil
local c=nil
b,c=a.item:getNextStrengthGift()
return b,c
end
function checkIsOpenNewGift(a)
local b=nil
local c=a.item.reinforce_level
b=a.item:getCurStrengthGiftByLevel(c)
if a._last_gift_need_level and c>=a._last_gift_need_level then
return b
end
end
function playShowGift(a,b,c,d,e)
local f=a:checkIsOpenNewGift()
if f then
local h=function()
local c={}
c["item"]=a.item
c["gift_id"]=f
c["call_back"]=e
c["level_up"]=b
g.moduleManager.open(g.panelNameConst.heroSkinStrengthOkPanel,c)
a:resetLastGiftNeedLevel()
end
h()
else
e()
end
end
function playLvUpEffect(a,b,c,d)
a._is_play_effect=true
if b<=0 then
if d then
d()
a._is_play_effect=nil
end
g.alertSuspend:showAlert(lang("translate_4264"))
return
end
local e=function()
if a._effect_util then
local e=function()
a.FormationTipUtil:showFcTip()
local c=function()
a._is_play_effect=nil
a.FormationTipUtil:showFcTip()
end
a:playShowGift(b,cur_tag_click,a._cur_click_tag,c)
if d then
d()
end
end
a._effect_util:playSucessEffect("qianghua",b,c,e,nil,nil)
if(a.armature.class_name~="LihuiSprite")then
a.armature:setCallBack(function()a:onPlayVictoryFinish()end)
a.armature:playArmature(g.fightConst.VICTORY_)
end
end
end
e()
end
function playStarUpEffect(a,b,c,d)
a._is_play_effect=true
if b<=0 then
if d then
d()
a._is_play_effect=nil
end
g.alertSuspend:showAlert(lang("translate_1218"))
return
end
local e=function()
if a._effect_util then
local e=function()
a.FormationTipUtil:showFcTip()
local c=function()
a._is_play_effect=nil
a.FormationTipUtil:showFcTip()
end
a:playShowGift(b,cur_tag_click,a._cur_click_tag,c)
if d then
d()
end
end
a._effect_util:playSucessEffect("qianghua",b,c,e,nil,nil)
if(a.armature.class_name~="LihuiSprite")then
a.armature:setCallBack(function()a:onPlayVictoryFinish()end)
a.armature:playArmature(g.fightConst.VICTORY_)
end
end
end
e()
end
_B(_M,"onPlayVictoryFinish",2341,"addLvUpSound",776)
function getName(a)return g.panelNameConst.heroSkinDetailPanel end
_B(_M,"closeHandler",1210)
function clear(a)
a._is_play_effect=nil
a:removeNoter()
a:removeRes()
a:clearArmatureRes()
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a.currentAdapterClass=nil
a.uiAdapter=nil
for b,c in pairs(a.adapterInsMap)do
c:dispose()
end
a.adapterInsMap=nil
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
end end)
_R("game/modules/heroSkin/HeroSkinPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroSkinSelectCell=_RM"heroSkin.component.HeroSkinSelectCell"
HeroSkinProxy=_RM"heroSkin.HeroSkinProxy"
LihuiSprite=_RU"lihui.LihuiSprite"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
DEFAULT_ID=1
hero_isLihui=nil
function ctor(a,b,c)
super.ctor(a)
a.enter_soundId=c.soundId
a.heroInfo=c.heroInfo
a.proxy=HeroSkinProxy:ins()
a.proxy:init()
a.motion_id_map={}
a:addNoter()
a:loadRes()
a:initLayout()
a:initButtonQiehuan()
a:initSkinItem()
local d=a.heroInfo.record.heroSkin_dress_id[1]
a:onSelectItem(d)
a:updateButton()
end
function addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a.bagUpdate,a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.bagUpdate,a)
regNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,a.bagUpdate,a)
regNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a.bagUpdate,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a)
end
_B(_M,"loadRes",621,"removeRes",630,"bagUpdate",188)
function updateRedPoint(a)
for b,c in ipairs(a.item_list)do
c:setEquip()
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_main")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_item")
a.button_equip_attr=a.panel:getUIByName("Button_equip_attr")
a.button_equip_looks=a.panel:getUIByName("Button_equip_looks")
a.button_equip_remove=a.panel:getUIByName("Button_equip_remove")
a.button_strength=a.panel:getUIByName("Button_strength")
a.button_huoqu=a.panel:getUIByName("Button_huoqu")
a.image_name=a.panel:getUIByName("Image_name")
a.panel_have=a.panel:getUIByName("Panel_have")
a.button_qiehuan=a.panel:getUIByName("Button_qiehuan")
a.panel_location=a.panel:getUIByName("Panel_location")
a.Label_des1=a.panel:getUIByName("Label_des1")
a.Label_des2=a.panel:getUIByName("Label_des2")
g.util.addLabelStrokeHex(a.Label_des1,"371f23")
g.util.addLabelStrokeHex(a.Label_des2,"371f23")
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a.button_huoqu:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function playHeroSound(a,b)
local c=a:_getRandomId(b)
if(c)then
a.soundId=AudioEngine.playEffectByID(c)
if(a.soundId)then
a:removeEnterHeroSound()
end
end
end
_B(_M,"_getRandomId",3862,"removeHeroSound",2585,"removeEnterHeroSound",2583)
function update(a)
local b=a.skinItem.dbItem
local c=b.lihui_id
a:removeHeroSound()
a:playHeroSound(b.default_sound)
a:addHeroView()
if a.skinItem.isActivate then
a.panel_have:setVisible(true)
a.button_huoqu:setVisible(false)
local d=g.mainData.heroFormationData:getSkinInfo(a.heroInfo.formationPos)
a.button_equip_looks:setVisible(a.current_id~=a.heroInfo.dress_id)
a.button_equip_attr:setVisible(a.current_id~=d.id)
else
a.panel_have:setVisible(false)
a.button_huoqu:setVisible(true)
end
if(b.name_art)then
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",b.name_art))
else
a.image_name:setVisible(false)
end
a:addEffectName(b)
end
function addEffectName(a,b)
if(a.armature_name)then
a.armature_name:removeFromParentAndCleanup(true)
a.armature_name=nil
end
local c=b.dress_name_effect
if c then
g.assetManager:loadRes("common/"..c)
a.armature_name=UIEffectUtil:playArmature(c,nil,ccp(731,220),0,a.panel:getUIByName("Image_bg"))
end
end
function addHeroView(a)
a:removeHeroView()
if a.hero_isLihui then
a:addLihuiSprite()
else
a:addArmature()
end
end
function addLihuiSprite(a)
local b=a.skinItem.dbItem
local c=b.lh_id
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(c)
a.panel_location:addChild(a.armature)
a.armature:setPosition(ccp(0,0))
end
function addArmature(a)
local b=a.skinItem.dbItem
local c=b.motion_id
local d=g.databaseManager.heroModelReader:getRowById(c)
a:loadArmatureRes(c)
local e={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=b["is_scale"],motion_effect=d["motion_effect"]}
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(0,25))
a.armature:setScale(1.38)
a.panel_location:addNode(a.armature)
end
_B(_M,"removeHeroView",5156)
function initSkinItem(a)
a.item_list={}
for b,c in ipairs(a.heroInfo.record.heroSkin_dress_id)do
local d=HeroSkinSelectCell:new()
d:setId(c)
d:setHeroInfo(a.heroInfo)
d:setEquip()
d.callback=function(b)a:onSelectItem(b)end
a.listView:pushBackCustomItem(d)
table.insert(a.item_list,d)
end
end
function onSelectItem(a,b)
for c,d in ipairs(a.item_list)do
d:setSelect(d.id==b)
end
if(b==a.current_id)then
return
end
a.current_id=b
a.skinItem=g.mainData.heroSkinData:getSkinById(a.current_id)
if(a.current_id==DEFAULT_ID)then
else
end
a:update()
end
function closeHandler(a)
g.mainData.heroSkinData:clearNewSkinInfo(a.current_id)
sendNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,0)
g.mainData.heroSkinData:checkRedPoint()
a:close()
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()a:closeHandler()end
b["Button_equip_looks"]=function()a:onButtonEquipLooks()end
b["Button_equip_attr"]=function()a:onButtonEquipAttr()end
b["Button_strength"]=function()a:onButtonStrength()end
b["Button_reborn"]=function()a:onButtonReborn()end
b["Button_huoqu"]=function()a:onButtonHuoqu()end
b["Button_qiehuan"]=function()a:onButtonQiehuan()end
b["Panel_touch"]=function()a:onPanelTouch()end
b["Button_equip_remove"]=function()a:onButtonRemoveAll()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=4
b["Button_equip_looks"]=2
b["Button_equip_attr"]=2
b["Button_strength"]=2
b["Button_reborn"]=2
b["Button_huoqu"]=2
b["Button_qiehuan"]=2
b["Button_equip_remove"]=2
return b
end
_B(_M,"initButtonQiehuan",4766)
function onPanelTouch(a)
g.moduleManager.open(g.panelNameConst.heroSkinDetailPanel,{id=a.current_id,itemList=a.items,hero_isLihui=a.hero_isLihui})
end
function onButtonReborn(a)
if(a.current_id==a.heroInfo.dress_id)then
g.alertSuspend:showAlert(lang("hero_fashion_1"))
return
end
local b=g.mainData.heroFormationData:getSkinInfo(a.heroInfo.formationPos)
if(a.current_id==b.id)then
g.alertSuspend:showAlert(lang("translate_4266"))
return
end
local c=a.skinItem.reinforce_level
local d=a.skinItem.start_level
if c<1 and d<1 then
g.alertSuspend:showAlert(lang("translate_4518"))
return
end
a.proxy:sendRebornSkinPreview(a.current_id,function(b)
local c=g.databaseManager.heroSkinConfigReader:getRowById(1).reborn_cost
local d={type=99,hasMoney={type=c[1][1],price=c[1][3]}}
local e=function()a.proxy:sendRebornSkin(a.current_id,b)end
g.moduleManager.open(g.panelNameConst.getRewardTip,{b,e,d})
end)
end
function onButtonQiehuan(a)
a.hero_isLihui=not a.hero_isLihui
if a.hero_isLihui then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
a:addHeroView()
end
function onButtonHuoqu(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1)then
return g.alertSuspend:showAlert(lang("ui_1718"))
end
g.moduleManager.open(g.panelNameConst.festivalActivityPanel,1)
end
function updateButton(a)
local b=false
local c=g.mainData.heroFormationData:getSkinInfo(a.heroInfo.formationPos)
if a.current_id==a.heroInfo.dress_id or a.current_id==c.id then
b=true
end
a.button_equip_remove:setVisible(b)
end
function onButtonRemoveAll(a)
local b=function()
for b,c in ipairs(a.item_list)do
c:setEquip()
end
a.button_equip_looks:setVisible(true)
a.button_equip_attr:setVisible(true)
g.alertSuspend:showAlert(lang("translate_704"))
AudioEngine.playEffectByID(428)
a:updateButton()
end
a.proxy:sendRemoveSkinAll(a.heroInfo,a.current_id,b)
end
function onButtonEquipAttr(a)
local b=function()
for b,c in ipairs(a.item_list)do
c:setEquip()
end
a.button_equip_attr:setVisible(false)
g.alertSuspend:showAlert(lang("translate_704"))
AudioEngine.playEffectByID(428)
a:updateButton()
end
a.proxy:sendSetSkinAttr(a.heroInfo,a.current_id,1,b)
end
function onButtonEquipLooks(a)
local b=function()
for b,c in ipairs(a.item_list)do
c:setEquip()
end
a.button_equip_looks:setVisible(false)
g.alertSuspend:showAlert(lang("translate_704"))
AudioEngine.playEffectByID(428)
a:updateButton()
end
a.proxy:sendSetSkinLooks(a.heroInfo,a.current_id,2,b)
end
function onButtonStrength(a)
local b=a.skinItem.dbItem
g.moduleManager.open(g.panelNameConst.heroSkinDetailPanel,{id=a.current_id,page=2,itemList=a.items,hero_isLihui=a.hero_isLihui})
end
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556,"clear",5254)
function getName(a)return g.panelNameConst.heroSkinPanel end end)
_R("game/modules/heroSkin/HeroSkinPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionInfoAttrItem=_RM"fashion.component.FashionInfoAttrItem"
HeroSkinGiftCell=_RM"heroSkin.component.attr.HeroSkinGiftCell"
HeroSkinStarPreviwNewCell=_RM"heroSkin.component.attr.HeroSkinStarPreviwNewCell"
LihuiSprite=_RU"lihui.LihuiSprite"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,c)
a.id=c or 2
a.motion_id_map={}
super.ctor(a)
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_information")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_4")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.image_name=a.panel:getUIByName("Image_name")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture("jsonUI/publicSource/word/public_word_heroskintitle.png")
a.image_title:setPosition(ccp(13,1))
local b=g.databaseManager.heroDressReader:getRowById(a.id)
local c=FashionInfoAttrItem:new()
c:setRecord(b)
a.listView:pushBackCustomItem(c)
if b.heroSkin_dressStar_open then
local d=g.mainData.heroSkinData:getSkinById(b.id)
for e=1,b.star_limit do
local f=HeroSkinStarPreviwNewCell:new()
f:setItem(d,e)
a.listView:pushBackCustomItem(f)
end
end
local h=HeroSkinGiftCell:new()
h:setItem({dbItem=b,reinforce_level=-1})
a.listView:pushBackCustomItem(h)
if b.name_art then
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",b["name_art"]))
else
a.image_name:setVisible(false)
end
a:addEffectName(b)
a:addHeroView()
end
function addHeroView(a)
a:removeHeroView()
local b=g.databaseManager.heroDressReader:getRowById(a.id)
if b.lihui_id then
a:addLihuiSprite(b)
else
a:addArmature(b)
end
end
_B(_M,"removeHeroView",5156)
function addArmature(a,b)
local c=b.motion_id
local d=g.databaseManager.heroModelReader:getRowById(c)
a:loadArmatureRes(c)
local e={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=b["is_scale"],motion_effect=d["motion_effect"]}
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(165+12,12-60))
a.armature:setScale(1.38)
a.panel_hero:addNode(a.armature)
end
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556)
function addLihuiSprite(a,b)
local c=b.lihui_id
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(c)
a.panel_hero:addChild(a.armature)
a.armature:setPosition(ccp(165+12,12-60))
a.armature:setScale(0.85)
end
function addEffectName(a,b)
local c=b.dress_name_effect
if c then
g.assetManager:loadRes("common/"..c)
a.armature_name=UIEffectUtil:playArmature(c,nil,ccp(339,521),0,a.panel:getUIByName("Panel_2"))
end
end
_B(_M,"createEventTable",2599,"createTabSound",1315)
function getName(a)return g.panelNameConst.heroSkinPreviewPanel end
function clear(a)a:clearArmatureRes()end end)
_R("game/modules/heroSkin/HeroSkinProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
dress_info=nil
selectMatrialMap={}
_ins=nil
_B(_M,"ins",951,"ctor",223)
function getHeroSkinUpQuicklyList(a)
local b={}
local c=g.databaseManager.heroSkinConfigReader:getRowById(1)
local d=c.item_order
for e,f in ipairs(d)do
local h=g.mainData.bagData:getItemByTempId(f[1])
local i=g.mainData.bagData:getNumByTempId(f[1])
table.insert(b,{id=f[1],num=i,exp=f[2],item=h[1]})
end
return b
end
function getHeroSkinUpMatrialsItems(a,b,c)
local d={}
local e=g.databaseManager.heroSkinConfigReader:getRowById(1)
local f=e.item_order
local h=0
for i,j in ipairs(f)do
local k=g.mainData.bagData:getItemByTempId(j[1])
local l=g.mainData.bagData:getNumByTempId(j[1])
for m=1,l do
if c then
if#d<5 and h<b:calThirtyExpLimit()then
table.insert(d,{item=k[1],exp=j[2]})
h=h+j[2]
end
else
table.insert(d,{item=k[1],exp=j[2]})
end
end
end
return d
end
_B(_M,"init",2)
function sendRemoveSkinAll(a,b,c,d)
if not g.mainData.heroSkinData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_HEROSKIN_REMOVE_ALL,
function(a,c)
b:setDressId(a.dress_id)
local e=AttrCalculateUtil:getShowAttrMap(b)
local f=g.mainData.heroFormationData:getSkinInfo(b.formationPos)
if f and f:getItem()and f:getItem().formationPos then
f:removeAllItem()
end
local h=FormationTipUtil:getHeroAttrChange(e,b)
g.tipsManager:showAttributeChangeTips({["attr"]=h,["gap"]=-50})
FormationTipUtil:showFcTip()
if d then
d()
end
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,b.formationPos)
g.mainData.heroSkinData:checkRedPoint()
end,
{b.hid})
end
function sendSetSkinAttr(a,b,c,d,e)
if not g.mainData.heroSkinData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_HEROSKIN_SETHEROSKIN,
function(a,d)
local f=AttrCalculateUtil:getShowAttrMap(b)
local h=g.mainData.heroFormationData:getSkinInfo(b.formationPos)
local i=g.mainData.heroSkinData:getSkinById(c)
h:addItem(i)
local j=FormationTipUtil:getHeroAttrChange(f,b)
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
if e then
e()
end
sendNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN)
g.mainData.heroSkinData:checkRedPoint()
end,
{b.hid,c,d})
end
function sendSetSkinLooks(a,b,c,d,e)
if not g.mainData.heroSkinData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_HEROSKIN_SETHEROSKIN,
function(a,d)
b:setDressId(c)
if(e)then
e()
end
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,b.formationPos)
FormationTipUtil:showFcTip()
end,
{b.hid,c,d})
end
function sendSkinReinforceRequest(a,b,c)
if not g.mainData.heroSkinData:isOpen()then
return
end
local d={}
local e=0
for f,h in ipairs(a.selectMatrialMap)do
local i=h.item.templateId
if not d[tostring(i)]then
d[tostring(i)]=0
end
if d[tostring(i)]then
d[tostring(i)]=d[tostring(i)]+1
end
e=e+h.exp
end
function fun()
g.network:sendMsg(g.netConst.CS_HEROSKIN_UPGRADE,
function(d,e)
b:setReinforceLevel(d.lv,d.cur_exp)
a.selectMatrialMap={}
sendNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,c)
end,
{b.dbItem.id,d})
end
if e>b:calMaxExpLimit()then
g.alertManager:showAlert(lang("translate_4265"),function(...)
fun()
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
else
fun()
end
end
function sendRebornSkinPreview(a,b,c)
if not g.mainData.heroSkinData:isOpen()then
return
end
local d=g.databaseManager.heroSkinConfigReader:getRowById(1).reborn_cost
if(g.spendManager:checkIsEnoughByInfo(d[1][1],d[1][2],true)==false)then
return
end
g.network:sendMsg(g.netConst.CS_HEROSKIN_REBORN_SHOW,
function(a,b)
if c then
c(a)
end
end,
{b})
end
function sendRebornSkin(a,b,c)
if not g.mainData.heroSkinData:isOpen()then
return
end
local d=g.databaseManager.heroSkinConfigReader:getRowById(1).reborn_cost
if(g.spendManager:checkIsEnoughByInfo(d[1][1],d[1][3],true)==false)then
return
end
if g.util:checkBagsFullByRewards(c)then
return
end
g.network:sendMsg(g.netConst.CS_HEROSKIN_REBORN,
function(a,e)
g.spendManager:spendByInfo(d[1][1],d[1][3])
g.rewardManager:addRewardsByFixTb(c,false)
local f=g.mainData.heroSkinData:getSkinById(b)
f:reborn()
FormationTipUtil:showFcTip()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,add_level)
g.mainData.heroSkinData:checkRedPoint()
end,
{b})
end
function sortHeroSkin(a,b)
local c=a["item"]["dbItem"]["quality"]
local d=b["item"]["dbItem"]["quality"]
if c==d then
local e=a["exp"]
local f=b["exp"]
if e==f then
local g=a["item"]["id"]
local h=b["item"]["id"]
if g~=h then
return g<h
end
else
return exp_a<exp_b
end
else
return c<d
end
end
function sendSkinStarRequest(a,b,c)
if not g.mainData.heroSkinData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_HEROSKIN_UPSTAR,
function(a,d)
local e,f=b:getStarLevelAndNext()
local h=b.dbItem.star_expend[f]
b:setStarLevel(a.star_lv)
b:setStarNum(a.num)
sendNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,c)
end,
{b.dbItem.id})
end end)
_R("game/modules/heroSkin/component/HeroSkinInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HeroSkinInfoDesCell=_RM"heroSkin.component.attr.HeroSkinInfoDesCell"
HeroSkinLvProgress=_RM"heroSkin.component.attr.HeroSkinLvProgress"
HeroSkinGiftCell=_RM"heroSkin.component.attr.HeroSkinGiftCell"
HeroSkinStarDesCell=_RM"heroSkin.component.attr.HeroSkinStarDesCell"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_info")
a.listView=a.panel:getUIByName("ListView_detail")
end
function setItem(a,b)
a:removeItem()
a.HeroSkinLvProgress=HeroSkinLvProgress:new()
a.HeroSkinLvProgress:setItem(b)
a.listView:pushBackCustomItem(a.HeroSkinLvProgress)
a.heroSkinInfoDesCell=HeroSkinInfoDesCell:new()
a.heroSkinInfoDesCell:setItem(b)
a.listView:pushBackCustomItem(a.heroSkinInfoDesCell)
if b.start_level>0 then
a.HeroSkinStarDesCell=HeroSkinStarDesCell:new()
a.HeroSkinStarDesCell:setItem(b)
a.listView:pushBackCustomItem(a.HeroSkinStarDesCell)
end
a.heroSkinGiftCell=HeroSkinGiftCell:new()
a.heroSkinGiftCell:setItem(b)
a.listView:pushBackCustomItem(a.heroSkinGiftCell)
end
_B(_M,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/heroSkin/component/HeroSkinMaterialSlot",function(...) module(...,_SU"BaseSlotAdapter",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
function _createIcon(a)
local b=BaseItemIcon:new()
b:setItemInfo(a._data.item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_70)
b:updateNums(0)
local c=b:getSize()
local d=ccp(-c.width*0.5,-c.height*0.5)
b:setPosition(d)
return b
end end)
_R("game/modules/heroSkin/component/HeroSkinSelectCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
HeroSkinProxy=_RM"heroSkin.HeroSkinProxy"
callback=nil
id=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(125,115))
a.proxy=HeroSkinProxy:ins()
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_heroSkin_item")
a:addChild(b)
a.image_bg=b:getUIByName("Image_bg")
a.image_shape=b:getUIByName("Image_shape")
a.image_attr=b:getUIByName("Image_attr")
a.image_frame=b:getUIByName("Image_frame")
a.image_frame:setTouchEnabled(true)
a.image_red=b:getUIByName("Image_red")
a.image_shape:setVisible(false)
a.image_attr:setVisible(false)
a.image_red:setVisible(false)
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
end
function setTouchFrame(a)a.image_frame:setTouchEnabled(false)end
function setHeroInfo(a,b)a.heroInfo=b end
function setId(a,b)
a.id=b
a.skinItem=g.mainData.heroSkinData:getSkinById(b)
local c=a.skinItem.dbItem
local d=c.head_pic
a.icon=ImageView:create()
a.icon:loadTexture(string.format("gameImage/icon/%s.png",d))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(100,100))
local e=100
local f=nil
local h=e/100
local i=ccp(e/2,e/2)
if c.quality==9 then
f=UIEffectUtil:playArmature("frame_9",nil,i,0,a.image_frame)
elseif c.quality==10 then
f=UIEffectUtil:playArmature("frame_10",nil,i,0,a.image_frame)
elseif c.quality==11 then
f=UIEffectUtil:playArmature("frame_11",nil,i,0,a.image_frame)
elseif c.quality==12 then
f=UIEffectUtil:playArmature("frame_12",nil,i,0,a.image_frame)
end
a.image_frame:addChild(a.icon)
local j=a.skinItem.isActivate
if j then
a.icon:setOpacity(255)
else
a.icon:setOpacity(150)
end
a:addNewTip()
end
_B(_M,"createEventTable",2651)
function createTabSound(a)
local b={}
b["Image_bg"]=58
return b
end
_B(_M,"setSelect",935)
function setEquip(a)
local b=g.mainData.heroFormationData:getSkinInfo(a.heroInfo.formationPos)
if a.id==a.heroInfo.dress_id and a.id==b.id then
a.image_shape:setVisible(true)
a.image_attr:setVisible(true)
a.image_attr:setPositionX(61)
elseif(a.id==a.heroInfo.dress_id)then
a.image_shape:setVisible(true)
a.image_attr:setVisible(false)
a.image_attr:setPositionX(61)
elseif(a.id==b.id)then
a.image_shape:setVisible(false)
a.image_attr:setVisible(true)
a.image_attr:setPositionX(91)
else
a.image_shape:setVisible(false)
a.image_attr:setVisible(false)
end
a.image_red:setVisible(a.skinItem:isSkinCanLevelUp()or a.skinItem:isSkinCanStarUp())
end
function onTouch(a)
if a.callback then
a.callback(a.id)
end
if a.armature then
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
g.mainData.heroSkinData:clearNewSkinInfo(a.id)
g.mainData.heroSkinData:checkRedPoint()
end
end
function addNewTip(a)
if g.mainData.heroSkinData.skinMapNew[a.id]then
a.armature=UIEffectUtil:playArmature("newziUI",nil,ccp(105,90),0,a)
a.armature:setAnchorPoint(ccp(1,0.5))
end
end end)
_R("game/modules/heroSkin/component/HeroSkinStarNewAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a)
super.ctor(a,options,args)
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_new_preview")
a:addWidget(a.panel)
local b=g.databaseManager.heroSkinConfigReader:getRowById(1)
local c=b.attr_name
local d={b.attr_des1,b.attr_des2}
for e=1,2 do
local f=a.panel:getUIByName(string.format("Image_name%d",e))
local h=a.panel:getUIByName(string.format("Label_attrDes%d",e))
h:setText(d[e])
f:loadTexture(string.format("publicSource/word/%s.png",c[e]))
end
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.heroSkinStarNewAttrPanel end end)
_R("game/modules/heroSkin/component/HeroSkinStarPreviwPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroSkinStarPreviwCell=_RM"heroSkin.component.attr.HeroSkinStarPreviwCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a:initLayout()
a:update(c.item)
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_star_preview")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_starPreview")
end
function setItem(a,b)
a:removeItem()
for c=1,b.dbItem.star_limit do
a.HeroSkinStarPreviwCell=HeroSkinStarPreviwCell:new()
a.HeroSkinStarPreviwCell:setItem(b,c)
a.listView:pushBackCustomItem(a.HeroSkinStarPreviwCell)
end
end
_B(_M,"update",1346,"removeItem",1305,"dispose",1402)
function getName(a)return g.panelNameConst.heroSkinStarPreviwPanel end end)
_R("game/modules/heroSkin/component/HeroSkinStarUIAdapter",function()return function(...) module(...,seeall"lib.Class",_PS)HeroSkinProxy=_RM"heroSkin.HeroSkinProxy"HeroSkinStarAttrCell=_RM"heroSkin.component.attr.HeroSkinStarAttrCell"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
function ctor(a)a._proxy=HeroSkinProxy:ins()a:initLayout()a:addNoter()end
function addNoter(a)regNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,a.onReinforceOk,a)regNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a.onReinforceOk,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,a)removeNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_heroSkin_star"a.listView=a.panel:getUIByName"ListView_show"a.Panel_star1=a.panel:getUIByName"Panel_star1"a.Label_starNum1=a.panel:getUIByName"Label_starNum1"a.Panel_star2=a.panel:getUIByName"Panel_star2"a.Label_starNum2=a.panel:getUIByName"Label_starNum2"a.Image_jiantou=a.panel:getUIByName"Image_jiantou"a.Image_cost=a.panel:getUIByName"Image_cost"a.Label_star_num=a.panel:getUIByName"Label_star_num"g.util.addLabelStrokeHex(a.Label_star_num,"94471b")a.ProgressBar_star=a.panel:getUIByName"ProgressBar_star"a.Label_star=a.panel:getUIByName"Label_star"a.Image_star_limit=a.panel:getUIByName"Image_star_limit"a._listViewAttrAdapter=ListViewWithBaseCellAdapter:new()a._listViewAttrAdapter:regUI(a.listView,HeroSkinStarAttrCell,44,5,1,320,0)a.Button_star=a.panel:getUIByName"Button_star"a.Image_star0=a.panel:getUIByName"Image_star0"a.Label_limitUp=a.panel:getUIByName"Label_limitUp"a.Image_expBg=a.panel:getUIByName"Image_expBg"a.Label_des1=a.panel:getUIByName"Label_des1"a.Label_des2=a.panel:getUIByName"Label_des2"g.util.addLabelStrokeHex(a.Label_des1,"371f23")g.util.addLabelStrokeHex(a.Label_des2,"371f23")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"addStar",7256)
function updateAttr(a)a.Panel_star1:removeAllChildrenWithCleanup(true)a.Panel_star2:removeAllChildrenWithCleanup(true)a.Image_cost:removeAllChildrenWithCleanup(true)a.Image_cost:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.item.dbItem.icon))local b,c,d,e=a.item:calStarColorAndNum()for f=1,c do a:addStar(a.Panel_star1,f,b,c)end for h=1,e do a:addStar(a.Panel_star2,h,d,c)end local i,j=a.item:getStarLevelAndNext()a.Label_starNum1:setText(string.format(lang"translate_4500",i))a.Label_starNum2:setText(string.format(lang"translate_4500",j))local k=a.item:getStarAttrData()a._listViewAttrAdapter:resetData(k)local l=a.item.star_materials local m=a.item.dbItem.star_expend[j]a.Label_star_num:setText(l)a.Label_star:setText(string.format("%d/%d",l,m))a.ProgressBar_star:setPercent(l/m*100)local n=i>=a.item.dbItem.star_limit a.Image_star_limit:setVisible(n)a.Button_star:setVisible(not n)a.Image_star0:setVisible(i==0)a.Label_limitUp:setVisible(n)a.Panel_star2:setVisible(not n)a.Image_jiantou:setVisible(not n)a.Image_expBg:setVisible(not n)end
function setItem(a,b)a._is_play_effect=false a.item=b a:updateAttr()end
_B(_M,"update",706,"removeItem",2)
function dispose(a)a:removeNoter()if a._listViewAttrAdapter then a._listViewAttrAdapter:dispose()end super.dispose(a)end
function createEventTable(a)local b={}b.Button_star=function()a._is_play_effect=false local b,c=a.item:getStarLevelAndNext()local d=a.item.star_materials local e=a.item.dbItem.star_expend[c]if d<e then g.alertSuspend:showAlert(lang"translate_2935")return end a._proxy:sendSkinStarRequest(a.item,1)end b.Image_cost=function()g.moduleManager.open(g.panelNameConst.heroSkinPreviewPanel,a.item.dbItem.id)end b.Button_yulan_new=function()g.moduleManager.open(g.panelNameConst.heroSkinStarNewAttrPanel)end b.Button_yulan=function()g.moduleManager.open(g.panelNameConst.heroSkinStarPreviwPanel,{item=a.item})end return b end
function createTabSound(a)local b={}b.Button_star=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_cost=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
if not _patchedV1192_6_HeroSkinStarUIAdapter then _patchedV1192_6_HeroSkinStarUIAdapter=true local e,c,n,o,i,p,j=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall function refreshStarButton(a)if a.Button_star and not(tolua and tolua.isnull and tolua.isnull(a.Button_star))then a.Button_star:setTouchEnabled(not a._is_play_effect)end end function onReinforceOk(a,b)a._is_play_effect=false local d=b and b.data local f=e(d)=="table"and(c(d.star_up)or c(d[1])or 1)or(c(d)or 1)a._add_level=f local h={}local k=(a.item and a.item.getStarAttrData)and a.item:getStarAttrData()or{}for l,m in i(k or{})do if e(m)=="table"then table.insert(h,{m[1],m[2]})end end a:updateAttr()a:refreshStarButton()local n=function()a._is_play_effect=false a:updateAttr()a:refreshStarButton()if FormationTipUtil and FormationTipUtil.showFcTip then j(FormationTipUtil.showFcTip,FormationTipUtil)end if a.heroSkinDetailPanel and a.heroSkinDetailPanel.addLvUpSound then a.heroSkinDetailPanel:addLvUpSound()end end if g.panelNameConst and g.panelNameConst.heroSkinStarUpOkPanel and a.item then local o={item=a.item,call_back=n,level_up=f}g.moduleManager.open(g.panelNameConst.heroSkinStarUpOkPanel,o)else n()end end end end end,true)
_R("game/modules/heroSkin/component/HeroSkinStarUpOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)a.heroInfo=b.item a.heroInfo.record=b.item.dbItem a.call_back=b.call_back end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_heroSkin_progressSuccess"a:addWidget(a.panel)a.labelName1=a.panel:getUIByName"Label_name1"a.Image_xuhua=a.panel:getUIByName"Image_xuhua"a.pl_star2=a.panel:getUIByName"Panel_star2"a.pl_star1=a.panel:getUIByName"Panel_star1"a.Label_star1=a.panel:getUIByName"Label_star1"a.Label_star2=a.panel:getUIByName"Label_star2"a.img_pointBig=a.panel:getUIByName"Image_pointBig"a.pl_star1_out=a.panel:getUIByName"Panel_panelStar1_out"g.util.addLabelStrokeHex(a.labelName1,"000000")a.title=a.panel:getUIByName"Image_title"a.image_bg_attr=a.panel:getUIByName"Image_bg_attr"a.image_shadow=a.panel:getUIByName"Image_shadow"a.Image_star0=a.panel:getUIByName"Image_star0"a.panel_hero=a.panel:getUIByName"Panel_hero"a.panel_up=a.panel:getUIByName"Panel_up"a.panel_gift=a.panel:getUIByName"Panel_gift"a.panel_skill=a.panel:getUIByName"Panel_skill"a._dialogLbl=DialogTyper:new()a._dialogLbl:regLabel(a.label_des)for b=1,6 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))end a.panel_attr1=a.panel:getUIByName"Panel_attr1"a.panel_attr2=a.panel:getUIByName"Panel_attr2"a.panel_attr3=a.panel:getUIByName"Panel_attr3"a.panel_attr4=a.panel:getUIByName"Panel_attr4"a.panel_attr5=a.panel:getUIByName"Panel_attr5"a.panel_attr6=a.panel:getUIByName"Panel_attr6"a.panel_add=a.panel:getUIByName"Panel_add"a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_shengxingchenggong"))end
_B(_M,"addStar",7256)
function updateValue(a)local b=a.heroInfo.start_level local c=a.heroInfo.dbItem local d=g.databaseManager.affixReader local e=a.heroInfo:getStarAttrData(b-1)for f=1,6 do local h=a[string.format("label_attrName%s",f)]local i=a[string.format("label_attrBefore%s",f)]local j=a[string.format("label_attrAfter%s",f)]local k=a[string.format("label_num%s",f)]local l=a[string.format("image_point%s",f)]local m=a[string.format("image_add%s",f)]local n=e[f]if n then local o=n[1]local p=n[2]local q=n[3]local r=q-p if r<0 then r=0 end local s=d:getName(o)if n[4]==1 then s=lang"translate_1060"..d:getName(o)end h:setText(s)i:setText(g.databaseManager.affixReader:getShowValue(o,p))j:setText(g.databaseManager.affixReader:getShowValue(o,q))k:setText(0)else h:setVisible(false)i:setVisible(false)j:setVisible(false)k:setVisible(false)l:setVisible(false)m:setVisible(false)end end a.pl_star1:removeAllChildrenWithCleanup(true)a.pl_star2:removeAllChildrenWithCleanup(true)local t,u,v,w=a.heroInfo:calStarColorAndNum()for x=1,u do a:addStar(a.pl_star1,x,t,u)end local y,z,A,B=a.heroInfo:calStarColorAndNum(b-1)for C=1,z do a:addStar(a.pl_star2,C,y,z)end a.Label_star1:setText(string.format(lang"translate_4500",b-1))a.Label_star2:setText(string.format(lang"translate_4500",b))a.Image_star0:setVisible(b-1==0)end
function playAction(a)UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)UIEffectUtil:playFadeIn(a.image_shadow,122,125)if a.haveGift then UIEffectUtil:playFadeIn(a.image_bg_des,316,321)UIEffectUtil:playFadeIn(a.label_unlock,316,321)local b=function()a._dialogLbl:setText(a.des)end UIEffectUtil:delayDoCallback(a.label_des,321,b)end UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)UIEffectUtil:playFadeIn(a.labelName1,160,166)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,175,182,-40,nil,function()AudioEngine.playEffectByID(413)end)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr2,180,187,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr3,185,192,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,190,197,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr5,190,197,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr6,190,197,-40)a.panel_add:setVisible(false)local c,d=a.panel_add:getPosition()a.panel_add:setPosition(ccp(c,d-40))if a.attr_add then local e=function()a.panel_add:setVisible(true)end local f=CCArray:create()f:addObject(CCDelayTime:create(.01))f:addObject(CCCallFunc:create(e))f:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))f:addObject(CCMoveBy:create(5/60,ccp(0,-22)))f:addObject(CCMoveBy:create(3/60,ccp(0,7)))f:addObject(CCCallFunc:create(function()a:playLabelRoll()end))a.panel_add:runAction(CCSequence:create(f))end UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel:getParent(),2,1,2/60,1,nil)end)end
_B(_M,"clearAdditionComp",2,"close",2270)
function getName(a)return g.panelNameConst.heroSkinStarUpOkPanel end end)
_R("game/modules/heroSkin/component/HeroSkinStrengthOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)a.heroInfo=b.item a.heroInfo.record=b.item.dbItem a.gift_id=b.gift_id a.call_back=b.call_back a.level_up=b.level_up end
function updateValue(a)a.title:loadTexture"jsonUI/publicSource/word/public_word_qianghua.png"local b=a.heroInfo.reinforce_level local c=a.heroInfo.dbItem local d=g.databaseManager.affixReader local e,f,h=g.qualityColourConst.getColourByQualityId(c.quality)a.labelName1:setColor(ccc3(e,f,h))a.labelName2:setColor(ccc3(e,f,h))a.labelName1:setText(string.format("%s+%d",c.name,b-a.level_up))a.labelName2:setText(string.format("%s+%d",c.name,b))local i=a.gift_id if i then a.haveGift=true local j=g.databaseManager.herogiftReader:getRowById(i)a.label_unlock:setText(j.name)a.label_des:setText" "a.des=j.des or"des"else a.panel_gift:setVisible(false)end local k=a.heroInfo:getReinforceAdd(b)local l=g.attrUtil:getAttrMap(a.heroInfo:getReinforceAdd(b-a.level_up))a.attr_add={}for m=1,4 do local n=a[string.format("label_attrName%s",m)]local o=a[string.format("label_attrBefore%s",m)]local p=a[string.format("label_attrAfter%s",m)]local q=a[string.format("label_num%s",m)]local r=a[string.format("image_point%s",m)]local s=a[string.format("image_add%s",m)]local t=k[m]if t then local u=t[1]local v=math.floor(l[u])local w=math.floor(t[2])local x=d:getName(u)n:setText(x)o:setText(v)p:setText(w)q:setText(0)a.attr_add[m]=w-v else n:setVisible(false)o:setVisible(false)p:setVisible(false)q:setVisible(false)r:setVisible(false)s:setVisible(false)end end end
function addArmatureFirst(a)local b=a:_creatArmture()a.armature=b b:setPosition(ccp(300,240))b:setAnchorPoint(ccp(.5,.5))a.panel_hero:addChild(b)local c=function()b:setVisible(false)end local d=CCArray:create()d:addObject(CCDelayTime:create(.01))d:addObject(CCCallFunc:create(c))b:runAction(CCSequence:create(d))end
function addArmature(a)local b=a:_creatImage()b:setPosition(ccp(300,180))b:setAnchorPoint(ccp(.5,.5))a.panel_hero:addChild(b)b:setVisible(false)local c=function()b:setVisible(true)b:setScale(.52)end local d=function()b:setVisible(false)a.armature:setVisible(true)end local e=CCArray:create()e:addObject(CCDelayTime:create(.01))e:addObject(CCCallFunc:create(c))e:addObject(CCScaleTo:create(3/60,1))e:addObject(CCScaleTo:create(43/60,1.3))e:addObject(CCScaleTo:create(4/60,.52))e:addObject(CCCallFunc:create(d))b:runAction(CCSequence:create(e))end
_B(_M,"_creatArmture",261)
function _creatImage(a)local b=ImageView:create()local c=a.heroInfo.all_pic local d=string.format("%s%s.png",g.resPathConst.GameImage,c)b:loadTexture(d)return b end
_B(_M,"close",2270)
function getName(a)return g.panelNameConst.heroSkinStrengthOkPanel end end)
_R("game/modules/heroSkin/component/HeroSkinStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)HeroSkinProxy=_RM"heroSkin.HeroSkinProxy"HeroSkinMaterialSlot=_RM"heroSkin.component.HeroSkinMaterialSlot"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"_proxy=nil _max_matrial_num=5 _matrial_temp=nil _is_animation=nil _add_level=nil _is_play_effect=nil _lst_exp_info=nil _lst_send_success=nil _bag_is_update=nil
function addNoter(a)regNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,a.onReinforceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function dispose(a)a:removeNoter()a:stopAnimation()a:playPlusAction(false)if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil if a._progress_adapter then a._progress_adapter:dispose()end a._progress_adapter=nil a.panel:removeFromParentAndCleanup(true)a.item=nil a._proxy=nil a._max_matrial_num=nil a._matrial_temp=nil a._is_animation=nil a._is_play_effect=nil a._lst_send_success=nil a._bag_is_update=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b,c)a._proxy=HeroSkinProxy:ins()a._proxy.selectMatrialMap={}a._lst_send_success=true a._bag_is_update=true a._is_play_effect=nil a._bag_is_update=true a._add_level=0 a:initLayout()a:addNoter()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_heroSkin_lvUp"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initMaterialSlot()a.btn_strength=a.panel:getUIByName"Button_strength"a.btn_strength:setTitleText(lang"strength")a.btn_strength:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_autoAdd=a.panel:getUIByName"Button_autoAdd"a.btn_autoAdd:setTitleText(lang"auto_add")a.btn_autoAdd:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_levelUp=a.panel:getUIByName"Button_quickLevelup"a.btn_levelUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._lb_lv_name=a.panel:getUIByName"Label_lv"a._lb_level=a.panel:getUIByName"Label_level"a._progress_bar=a.panel:getUIByName"ProgressBar_exp"a._lb_exp=a.panel:getUIByName"Label_exp"g.util.addLabelStroke(a._lb_exp,ccc3(0,0,0))a._progress_adapter=ProgressBarAdapter:new()local b={}b.label_level=a._lb_level b.bar=a._progress_bar b.label_per=a._lb_exp a._progress_adapter:regUI(b)a._progress_add_bar=a.panel:getUIByName"ProgressBar_addexp"a.labelAttrName={}a.labelAttr={}a.labelAttrNew={}a.imagePoint={}for c=1,4 do a.labelAttrName[c]=a.panel:getUIByName(string.format("Label_attrName%d",c))a.labelAttrName[c]:setText""a.labelAttr[c]=a.panel:getUIByName(string.format("Label_attr%d",c))a.labelAttr[c]:setText""a.labelAttrNew[c]=a.panel:getUIByName(string.format("Label_attrNew%d",c))a.labelAttrNew[c]:setText""a.imagePoint[c]=a.panel:getUIByName(string.format("Image_point%d",c))a.imagePoint[c]:setVisible(false)end a._img_gift=a.panel:getUIByName"Image_talent"a._lb_arm_gift=a.panel:getUIByName"Label_talent"end
function updateProgress(a)local b,c,d=a.item:getReinforceExp()a._lst_exp_info={}a._lst_exp_info[1]=b a._lst_exp_info[2]=c a._lst_exp_info[3]=d a._lb_level:setText(string.format("%d",b))local e=string.format("%d/%d",c,d)a._progress_bar:setPercent(c/d*100)a._lb_exp:setText(e)a._progress_add_bar:setPercent(0)local f=a.item:getReinforceMax()if b>=f then a._lb_exp:setText(lang"ui_2457")a._progress_bar:setPercent(100)end end
function updateGift(a)local b,c=a.item:getNextProgressGift()if b then a._img_gift:setVisible(true)local d=g.databaseManager.herogiftReader:getRowById(b)local e=string.format(lang"arm_gift_lock_level",c)local f=string.format("【%s】%s (%s)",d.name,d.des,e)a._lb_arm_gift:setText(f)else a._img_gift:setVisible(false)end end
function updateAttr(a)local b=a.item.reinforce_level local c=g.attrUtil:getAttrMap(a.item:getReinforceAdd(b))local d=a.item.dbItem.base_attr local e={}if a._add_level>0 then e=g.attrUtil:getAttrMap(a.item:getReinforceAdd(b+a._add_level))end for f=1,#d do local h=d[f][1]local i=c[h]a.labelAttrName[f]:setText(g.databaseManager.affixReader:getRowById(h).display_name..":")a.labelAttr[f]:setText(g.databaseManager.affixReader:getShowValue(h,i))a.labelAttrNew[f]:setVisible(a._add_level>0)a.imagePoint[f]:setVisible(a._add_level>0)if a._add_level>0 then i=e[h]a.labelAttrNew[f]:setText(g.databaseManager.affixReader:getShowValue(h,i))end end end
_B(_M,"getMaterialSlot",2178)
function creatMaterialSlot(a,b)local c=HeroSkinMaterialSlot:new()local d=a.panel:getUIByName(b)c:regUi(d)return c end
_B(_M,"initMaterialSlot",4593)
function removeArm(a)a._lb_level:setText" "if a._list_adapter then a._list_adapter:resetData{}end a._progress_bar:setPercent(0)a._lb_exp:setText" "a:clearMaterial()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a._matrial_temp={}if a._progress_adapter then a._progress_adapter:removeTimer()end end
_B(_M,"setItem",1242,"update",1242)
function addItem(a)a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a._proxy.selectMatrialMap={}a:removeArm()a:stopAnimation()if not a.item then return end a:updateProgress()a:updateGift()a:playPlusAction(true)a:updateAttr()a:refreshStrengthButton()end
function addMateril(a,b,c)if c then a._matrial_temp=b or{}else a._matrial_temp={}for d,e in ipairs(a._proxy.selectMatrialMap)do table.insert(a._matrial_temp,e)end end for f=1,a._max_matrial_num do local g=a:getMaterialSlot(f)g:removeContent()a:setMaterialCloseVisible(f,false)end for h,i in pairs(a._matrial_temp)do local j=a:getMaterialSlot(h)j:addContent(i)a:setMaterialCloseVisible(h,true)end a:calculateMaterilCost()a:updateAttr()a:refreshStrengthButton()end
function removeMateril(a,b,c)local d=0 for e,f in ipairs(a._proxy.selectMatrialMap)do if f.index==b.index then d=e break end end if d>0 then table.remove(a._proxy.selectMatrialMap,d)end a:calculateMaterilCost()local g=c if g then a._matrial_temp[g]=nil a:setMaterialCloseVisible(g,false)end a:updateAttr()end
function clearMaterial(a)for b=1,a._max_matrial_num do local c=a:getMaterialSlot(b)c:removeContent()a:setMaterialCloseVisible(b,false)end a._matrial_temp={}a._proxy.selectMatrialMap={}end
function calculateMaterilCost(a)a._add_level=0 local b=0 local c=0 for d,e in ipairs(a._proxy.selectMatrialMap)do c=c+e.exp or 0 end local f,g,h=a.item:getReinforceExp()c=g+c a._progress_add_bar:setPercent(c/h*100)a._lb_exp:setText(string.format("%d/%d",c,h))if c>0 then local i=a.item:getReinforceMax()local j=f while c>0 do local k=a.item:getNeedExpByLevel(j)if c>=k then c=c-k if j>=i then j=i c=0 else j=j+1 end g=0 else c=0 end end a._add_level=j-f a._lb_level:setText(string.format("%d",j))a:startAnimation()if a._add_level<=0 then a:stopAnimation()end else a._lb_level:setText(string.format("%d",f))a:stopAnimation()end end
_B(_M,"setMaterialCloseVisible",4137)
function onReinforceOk(a,b)a._add_level=b.data local c={}local d,e,f=a.item:getReinforceExp()local h=g.attrUtil:getAttrMap(a.item:getReinforceAdd(d))local i=a.item.dbItem.base_attr for j=1,#i do local k=i[j][1]local l=h[k]table.insert(c,{k,l})end a._lst_send_success=true a._bag_is_update=true a._is_play_effect=nil a._is_play_effect=nil a.heroSkinDetailPanel:playLvUpEffect(a._add_level,c,function()a._is_play_effect=nil a._add_level=0 a:updateGift()a:stopAnimation()a:clearMaterial()a:updateAttr()a:refreshStrengthButton()a:updateProgress()end)a.heroSkinDetailPanel:addLvUpSound()end
_B(_M,"bagUpdate",104)
function onButtonStrengthHandler(a)if a._is_play_effect then return end if a._lst_send_success and a._bag_is_update then local b=a._proxy:sendSkinReinforceRequest(a.item,a._add_level)if b then a._lst_send_success=nil a._bag_is_update=nil end end end
function quickLevelup(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a.item:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local b=a._proxy:getHeroSkinUpMatrialsItems(a.item,true)if b and#b>0 then a._proxy.selectMatrialMap={}a:clearMaterial()a:stopAnimation()a:updateProgress()a:refreshStrengthButton()g.moduleManager.open(g.panelNameConst.heroSkinUpQuickPanel,{item=a.item,cb=function(...)end})else g.alertSuspend:showAlert(lang"translate_3040")end end
function autoAddMaterial(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a.item:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local b=a._proxy:getHeroSkinUpMatrialsItems(a.item,true)if b and#b>0 then a:clearMaterial()a._proxy.selectMatrialMap={}for c=1,a._max_matrial_num do local d=b[c]if d then table.insert(a._proxy.selectMatrialMap,{index=c,item=d.item,exp=d.exp})end end a:addMateril()else g.alertSuspend:showAlert(lang"translate_3040")end end
function mSlotHandler(a,b)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a.item:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local c=a:getMaterialSlot(b)if c._data then a:removeMateril(c._data,b)c:removeContent()a:refreshStrengthButton()else local d=function()a:addMateril()end g.moduleManager.open(g.panelNameConst.heroSkinUpMaterialPanle,{a.item,d})end end
_B(_M,"createEventTable",7275,"createTabSound",6468)
function stopAnimation(a)a._progress_add_bar:stopAllActions()a._lb_exp:stopAllActions()a._lb_lv_name:stopAllActions()a._lb_lv_name:setOpacity(255)a._lb_level:stopAllActions()a._lb_level:setOpacity(255)for b=1,#a.item.dbItem.base_attr do a.labelAttrNew[b]:stopAllActions()a.imagePoint[b]:stopAllActions()end a._is_animation=false end
_B(_M,"startAnimation",192,"getAddAnimation",5457,"playPlusAction",598)
function refreshStrengthButton(a)local b=0 for c,d in ipairs(a._proxy.selectMatrialMap)do b=b+1 end local e=b>0 a.btn_strength:setVisible(e)a.btn_autoAdd:setVisible(not e)end end)
_R("game/modules/heroSkin/component/HeroSkinUpMaterialCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_item=nil
_callback=nil
_B(_M,"createInstance",239)
function dispose(a)
a._callback=nil
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
super.dispose(a)
end
_B(_M,"ctor",3232)
function initLayout(a)
local b=g.baseJsonUI:new("UI_heroSkin_chooseItem")
a._panel=b
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a._lb_name=b:getUIByName("Label_name")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._lb_exp=b:getUIByName("Label_exp")
a._check_box=b:getUIByName("CheckBox_12")
end
_B(_M,"regCallback",550)
function regMapItem(a,b,c)a._map_item=b end
function setData(a,b,c)
a:clearData()
a._index=c
a._item=b.item
a._exp=b.exp
a:updateCell()
end
function updateCell(a)
a.icon=BaseItemIcon:new()
a.icon:setItemInfo(a._item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.icon:updateNums(0)
a._panel:addChild(a.icon)
local b=a.icon:getSize()
a.icon:setPosition(ccp(10,14))
a._lb_name:setText(a._item["dbItem"]["name"])
local c=a._item.dbItem.quality
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a._lb_name:setColor(d)
a._lb_exp:setText(string.format(lang("translate_2176"),a._exp))
local e=false
for f,h in ipairs(a._map_item)do
if a._index==h.index then
e=true
break
end
end
a._check_box:setSelectedState(e)
end
function clearData(a)
a._item=nil
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a._check_box:setSelectedState(false)
end
function onclickbgHandler(a)
local b=a._check_box:getSelectedState()
local c=a._callback(not b,a._item,a._exp,a._index)
if not b then
if c then
a._check_box:setSelectedState(true)
else
a._check_box:setSelectedState(false)
end
else
a._check_box:setSelectedState(false)
end
end
_B(_M,"createEventTable",2652,"createTabSound",1983) end)
_R("game/modules/heroSkin/component/HeroSkinUpMaterialPanle",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroSkinUpMaterialCell=_RM"heroSkin.component.HeroSkinUpMaterialCell"
HeroSkinProxy=_RM"heroSkin.HeroSkinProxy"
_addMaterialCallback=nil
_selectCellNum=0
_selectCellMax=5
item=nil
_proxy=nil
onceExpLimit=nil
exp=nil
_B(_M,"dispose",3544)
function ctor(a,b,c)
super.ctor(a,b,c)
a.item=c[1]
a._addMaterialCallback=c[2]
a._proxy=HeroSkinProxy:ins()
a._proxy.selectMatrialMap={}
a._selectItemList=a._proxy.selectMatrialMap
a.onceExpLimit=a.item:calThirtyExpLimit()
a.exp=0
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_heroSkin_choose")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(b)
local c=b:getUIByName("Button_confirm")
c:setTitleText(lang("ok"))
c:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a._lb_need_exp=b:getUIByName("Label_exp_need")
g.util.addLabelStroke(a._lb_need_exp,ccc3(0,0,0))
local d,e,f=a.item:getReinforceExp()
a._lb_need_exp:setText(tostring(f-e))
a._lb_add_exp=b:getUIByName("Label_exp")
g.util.addLabelStroke(a._lb_add_exp,ccc3(0,0,0))
local h=0
for i,j in ipairs(a._selectItemList)do
h=h+j.exp
end
a._lb_add_exp:setText(h)
for k,l in ipairs(a._selectItemList)do
a._selectCellNum=a._selectCellNum+1
end
local m=b:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(m,nil,140,5,2,460,10)
a._list_adapter:regCellCreater(a.cellCreater,a)
a:refreshItems()
end
function refreshItems(a)
local b=a._proxy:getHeroSkinUpMatrialsItems(a.item)or{}
a._list_adapter:resetData(b)
end
function cellCreater(a,b,c)
local d="item"
local e=a._list_adapter:getCellByCellTypeFromPool(d)
if e then
return e
end
local f=HeroSkinUpMaterialCell:new()
f:setCellType(d)
local g=function(b,c,d,e)
if b then
a._selectCellNum=a._selectCellNum+1
else
a._selectCellNum=a._selectCellNum-1
end
local f=a._selectCellNum<=a._selectCellMax
if b then
f=a._selectCellNum<=a._selectCellMax and a.exp<a.onceExpLimit
end
if f then
a:fixItemMapAndExp(b,c,d,e)
end
a:_fixSelectCellNum()
return f
end
f:regCallback(g)
f:regMapItem(a._selectItemList)
return f
end
function fixItemMapAndExp(a,b,c,d,e)
if b then
table.insert(a._selectItemList,{index=e,item=c,exp=d})
else
local f=0
for g,h in ipairs(a._selectItemList)do
if h.index==e then
f=g
break
end
end
if f>0 then
table.remove(a._selectItemList,f)
end
end
a.exp=0
for i,j in ipairs(a._selectItemList)do
a.exp=a.exp+j.exp
end
a._lb_add_exp:setText(a.exp)
end
function _fixSelectCellNum(a)
if a._selectCellNum>a._selectCellMax then
a._selectCellNum=a._selectCellMax
end
end
function onButtonConfirm(a)a._proxy.selectMatrialMap=a._selectItemList a:close()end
_B(_M,"close",952,"createEventTable",2618,"createTabSound",1933)
function getName(a)return g.panelNameConst.heroSkinUpMaterialPanle end end)
_R("game/modules/heroSkin/component/HeroSkinUpQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroSkinProxy=_RM"heroSkin.HeroSkinProxy"
FormationUtil=_RM"heroFormation.FormationUtil"
item=nil
select_num=nil
add_level=nil
chooseID=nil
onceExpLimit=nil
skinMatrialMap=nil
proxy=nil
cb=nil
maxLimit=100
function ctor(a,b,c)
super.ctor(a,b,c)
a.skinMatrialMap={}
a.item=c.item
a.cb=c.cb
a.proxy=HeroSkinProxy:ins()
a.onceExpLimit=a.item:calThirtyExpLimit()
a.select_num=0
a.add_level=0
a:initMateril()
a:initLayout()
a:setOutSideClose(true)
end
function initMateril(a)a.materialList=a.proxy:getHeroSkinUpQuicklyList()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_quickLevelupPanel")
a:addWidget(a.panel)
a.image_icon=a.panel:getUIByName("Image_icon")
local b=a.item.dbItem.head_pic
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(90,90))
a.icon:loadTexture(string.format("gameImage/icon/%s.png",b))
local c=a.image_icon:getContentSize()
a.icon:setPosition(ccp(c.width/2,c.height/2))
a.image_icon:addChild(a.icon)
a.label_name=a.panel:getUIByName("Label_name")
a.label_level1=a.panel:getUIByName("Label_level1")
a.label_level1:setText(a.item.reinforce_level)
a.label_level2=a.panel:getUIByName("Label_level2")
a.label_level2:setText(a.item.reinforce_level)
a.arrow=a.panel:getUIByName("Image_12")
a.label_exp=a.panel:getUIByName("Label_exp")
a.label_exp:setText(0)
a.label_num=a.panel:getUIByName("Label_num")
a.label_num:setText(0)
a.label_name:setText(a.item.dbItem.name)
g.util.addLabelStrokeHex(a.label_name,"191473")
a.labelNumList={}
a.materialBg={}
a.labelExpList={}
a.imageChoose={}
for d=1,#a.materialList do
local e=a.materialList[d]
a.imageChoose[d]=a.panel:getUIByName(string.format("Image_choose%d",d))
a.imageChoose[d]:setVisible(false)
a.labelExpList[d]=a.panel:getUIByName(string.format("Label_exp%d",d))
a.labelExpList[d]:setText(string.format(lang("translate_2176"),e.exp))
a.labelNumList[d]=a.panel:getUIByName(string.format("Label_num%d",d))
a.labelNumList[d]:setText(string.format("%s/%s",0,e.num))
a.materialBg[d]=a.panel:getUIByName(string.format("Image_materialBg%d",d))
local f=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,e.id,1,g.priceTypeConst.TYPE_2,false,nil,false)
f:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED and not tolua.isnull(a)then
a:onChoose(d)
end
end)
f:setTouchEnabled(true)
a.materialBg[d]:addChild(f)
end
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createEventTable(a)
local b={}
b["Button_add"]=function()a:onButtonChg(1)end
b["Button_add10"]=function()a:onButtonChg(10)end
b["Button_max"]=function()a:onButtonChgMax()end
b["Button_reduce"]=function()a:onButtonChg(-1)end
b["Button_reduce10"]=function()a:onButtonChg(-10)end
b["Button_min"]=function()a:onButtonChgMin()end
b["Button_cancel"]=function()a:onButtonCancel()end
b["Button_confirm"]=function()a:onButtonConfirm()end
return b
end
function createTabSound(a)
local b={}
b["Button_add"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_max"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_reduce"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_min"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onChoose(a,b)
local c=a.imageChoose[b]:isVisible()
for d,e in ipairs(a.materialList)do
if d~=b then
a.imageChoose[d]:setVisible(false)
end
end
if c then
a.chooseID=nil
else
a.chooseID=b
end
a.imageChoose[b]:setVisible(not c)
a:onButtonChgMin()
end
function onButtonConfirm(a)
if a.select_num==0 then
g.alertSuspend:showAlert(lang("translate_1052"))
return
end
local b=function(...)
a.proxy.selectMatrialMap=a.skinMatrialMap
a.cb()
a.proxy:sendSkinReinforceRequest(a.item,a.add_level)
a:close()
end
b()
end
_B(_M,"onButtonCancel",143)
function onButtonChgMax(a)local b=a:getListMaxNum()a:onButtonChg(b)end
function onButtonChgMin(a)local b=a:getListMaxNum()a:onButtonChg(-b)end
function getListMaxNum(a)
local b=0
for c,d in ipairs(a.materialList)do
if a.chooseID==c or a.chooseID==nil then
b=b+d.num
end
end
return b
end
function onButtonChg(a,b)
local c=a.select_num+b
local d=a:getListMaxNum()
if(c>d)then
c=d
elseif(c<0)then
c=0
end
local e=0
local f=0
local g=false
a.showAlert=false
for h,i in ipairs(a.materialList)do
if a.chooseID==h or a.chooseID==nil then
for j=1,i.num do
f=f+1
e=e+i.exp
if e>=a.onceExpLimit then
g=true
break
end
end
end
if g then
break
end
end
if c>f then
c=f
end
a:updateMaterilaNum(c)
end
_B(_M,"updateMaterilaNum",2764)
function updateSelectMaterial(a)
local b=a.select_num
a.skinMatrialMap={}
local c=0
local d=0
for e,f in ipairs(a.materialList)do
a.labelNumList[e]:setText(string.format("%s/%s",0,f.num))
end
for g,h in ipairs(a.materialList)do
if a.chooseID==g or a.chooseID==nil then
if b>=h.num then
a.labelNumList[g]:setText(string.format("%s/%s",h.num,h.num))
b=b-h.num
c=c+h.num*h.exp
for i=1,h.num do
d=d+1
table.insert(a.skinMatrialMap,{index=d,item=h.item,exp=h.exp})
end
else
a.labelNumList[g]:setText(string.format("%s/%s",b,h.num))
c=c+b*h.exp
for j=1,b do
d=d+1
table.insert(a.skinMatrialMap,{index=d,item=h.item,exp=h.exp})
end
break
end
end
end
a.label_exp:setText(c)
local k,l,m=a.item:getReinforceExp()
local n=k
c=c+l
if c>0 then
local o=a.item:getReinforceMax()
while c>0 do
local p=a.item:getNeedExpByLevel(n)
if c>=p then
c=c-p
if n>=o then
n=o
c=0
else
n=n+1
end
else
c=0
end
end
end
a.add_level=n-k
a.label_level2:setText(string.format("%d",n))
end
_B(_M,"clear",2)
function dispose(a)
a.item=nil
a.select_num=nil
a.add_level=nil
a.chooseID=nil
a.onceExpLimit=nil
a.skinMatrialMap=nil
a.proxy=nil
a.cb=nil
end
function getName(a)return g.panelNameConst.heroSkinUpQuickPanel end end)
_R("game/modules/heroSkin/component/attr/HeroSkinGiftCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_tianfu")
a.panel_title=a.panel:getUIByName("Image_title")
a._container=a.panel:getUIByName("Panel_3")
a:addChild(a.panel)
end
function setItem(a,b)
local c=b.dbItem.strength_gift
local d=b.reinforce_level
a:setData(c,d)
end
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
if b==nil then return end
for f=#b,1,-1 do
local h=b[f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i<=c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
l="42cd46"
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("heroFormation_2")
local p=string.format("<tp=1,c=%s,fs=22,> %s@|",l,o)
if(i>c)then
p=string.format(lang("translate_1403"),i)..p
end
p="<>"..p
local q=g.stringUtil.getShowStrLen(o)
local r=255
if q>r then
local s=string.sub(o,1,g.stringUtil.getLenByShowLen3(o,r))
local t=string.sub(o,g.stringUtil.getLenByShowLen3(o,r)+1)
p=string.format("<><tp=1,c=ffc85c,fs=22,>"..lang("hero_fashion_8").."@|<tp=1,c=%s,fs=22,>%s@|<tp=1,c=%s,fs=22,>%s@|",i or f,l,s,l,t)
end
local u,v=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(u,CCSize(a._container:getSize().width-e-80,0),v)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+25
a.panel_title:setPositionY(d)
local w=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+w))
end end)
_R("game/modules/heroSkin/component/attr/HeroSkinInfoDesCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_attr")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a:addChild(a.panel)
end
function setItem(a,b,c)
a.item=b
local d=b.dbItem.base_attr
a:setData(d,levelName,level)
end
function setData(a,b,c,d)
if b==nil then
return
end
local e=#b
local f=e*_labelHeight+_titleHeight+a._noteHeight
local g=a.item.reinforce_level
local h=0
for i=e,1,-1 do
h=h+1
local j=b[i][1]
local k=a.item.attrMap[b[i][1]]
local l=a:createLabel(j,k)
l:setPosition(ccp(60,_labelHeight*(h-1)+5+a._noteHeight))
a:addChild(l)
end
a.panel_title:setPositionY(f-_titleHeight+10)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,f))
a:setSize(CCSizeMake(a.panel:getSize().width,f))
end
function createLabel(a,b,c,d)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xce,0xba,0xad))
e:setAnchorPoint(ccp(0,0))
e:setPositionX(100)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xFF,0xFF,0xFF))
f:setAnchorPoint(ccp(0,0))
if d==true then
e:setText(b)
f:setText(c)
else
e:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
f:setText(g.databaseManager.affixReader:getShowValue(b,c))
end
local h=Layout:create()
h:setSize(CCSizeMake(200,30))
h:addChild(e)
f:setPositionX(180)
h:addChild(f)
return h
end end)
_R("game/modules/heroSkin/component/attr/HeroSkinLvProgress",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_level")
a.label_level=a.panel:getUIByName("Label_level")
a.label_exp=a.panel:getUIByName("Label_exp")
a.progressBar_exp=a.panel:getUIByName("ProgressBar_exp")
a:addChild(a.panel)
a:setSize(CCSizeMake(a.panel:getSize().width,a.panel:getSize().height))
end
function setItem(a,b)
local c=b.dbItem
local d=b.reinforce_level
a.label_level:setText(d)
local e=#c.strength_item_use
local f=c.strength_item_use[e]
if d<e then
f=c.strength_item_use[d+1]
a.label_exp:setText(string.format("%d/%d",b.reinforce_exp,f))
local g=b.reinforce_exp/f
a.progressBar_exp:setPercent(g*100)
else
a.label_exp:setText(lang("ui_2457"))
a.progressBar_exp:setPercent(100)
end
end end)
_R("game/modules/heroSkin/component/attr/HeroSkinStarAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_star_cell")
a.Label_attrName1=a.panel:getUIByName("Label_attrName1")
a.Label_attr1=a.panel:getUIByName("Label_attr1")
a.Label_attrNew1=a.panel:getUIByName("Label_attrNew1")
a:addChild(a.panel)
end
function setData(a,b,c,d)
super.setData(a,b)
a.data=b
local e=g.databaseManager.affixReader:getRowById(a.data[1])["display_name"]..":"
if a.data[4]==1 then
e=lang("translate_1060")..g.databaseManager.affixReader:getRowById(a.data[1])["display_name"]..":"
end
a.Label_attrName1:setText(e)
a.Label_attr1:setText(g.databaseManager.affixReader:getShowValue(a.data[1],a.data[2]))
a.Label_attrNew1:setText(g.databaseManager.affixReader:getShowValue(a.data[1],a.data[3]))
end
function createLabel(a,b,c,d)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xce,0xba,0xad))
e:setAnchorPoint(ccp(0,0))
e:setPositionX(0)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xFF,0xFF,0xFF))
f:setAnchorPoint(ccp(0,0))
if d==true then
e:setText(b)
f:setText(c)
else
e:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
f:setText(g.databaseManager.affixReader:getShowValue(b,c))
end
local h=Layout:create()
h:setSize(CCSizeMake(300,30))
h:addChild(e)
f:setPositionX(180)
h:addChild(f)
return h
end end)
_R("game/modules/heroSkin/component/attr/HeroSkinStarDesCell",function(...) module(...,_SU"BaseUI",_PS)
_labelHeight=50
_titleHeight=50
_starHeight=40
_noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_star_attr")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a.Panel_star=a.panel:getUIByName("Panel_star")
a.Label_starNum=a.panel:getUIByName("Label_starNum")
a:addChild(a.panel)
end
function setItem(a,b,c)
a.item=b
a:creatStars()
local d=b:getStarAttrData()
a.Label_starNum:setText(string.format(lang("translate_4500"),b.start_level))
a:setData(d,levelName,level)
end
function creatStars(a)
local b,c,d,e=a.item:calStarColorAndNum()
local f={"public_icon_star1","public_icon_star2","public_icon_star3","public_icon_star4"}
local h=a.Panel_star:getContentSize().width
local i=(c-1)*(h/12)
for j=1,c do
local k=ImageView:create()
k:setAnchorPoint(ccp(0.5,0))
k:setPosition(ccp(h/2+(j-1)*30-i,0))
k:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,f[b]))
a.Panel_star:addChild(k)
end
end
function setData(a,b,c,d)
if b==nil then
return
end
local e=#b
local f=e*_labelHeight+_titleHeight+a._noteHeight+a._starHeight
local g=a.item.reinforce_level
local h=0
for i=e,1,-1 do
h=h+1
local j=b[i][1]
local k=b[i][2]
local l=b[i][4]
local m=a:createLabel(l,j,k)
m:setPosition(ccp(60,_labelHeight*(h-1)+5+a._noteHeight))
a:addChild(m)
end
a.panel_title:setPositionY(f-_titleHeight+10)
a.Panel_star:setPositionY(f-_titleHeight-a._starHeight+10)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,f))
a:setSize(CCSizeMake(a.panel:getSize().width,f))
end
function createLabel(a,b,c,d,e)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xff,0xf8,0xd0))
f:setAnchorPoint(ccp(1,0))
f:setPositionX(140)
local h=ImageView:create()
h:setAnchorPoint(ccp(0.5,0.5))
h:loadTexture("publicSource/deco/public_deco_small_frame.png")
h:setScale9Enabled(true)
h:setCapInsets(CCRect(22,22,2,2))
h:setSize(CCSize(170,44))
local i=Label:create()
i:setFontSize(22)
i:setColor(ccc3(0xff,0xc8,0x5c))
i:setAnchorPoint(ccp(0,0))
if e==true then
f:setText(c)
i:setText(d)
else
local j=g.databaseManager.affixReader:getRowById(c)["display_name"]..":"
if b==1 then
j=lang("translate_1060")..g.databaseManager.affixReader:getRowById(c)["display_name"]..":"
end
f:setText(j)
i:setText(g.databaseManager.affixReader:getShowValue(c,d))
end
local k=Layout:create()
k:setSize(CCSizeMake(300,45))
k:addChild(f)
h:setPosition(ccp(230,13))
k:addChild(h)
i:setPositionX(210)
k:addChild(i)
return k
end end)
_R("game/modules/heroSkin/component/attr/HeroSkinStarPreviwCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=50 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_star_preview_cell")
a.Label_star_level=a.panel:getUIByName("Label_star_level")
a.Image_line=a.panel:getUIByName("Image_line")
a:addChild(a.panel)
end
function setItem(a,b,c)
a.item=b
a.isGreen=c<=a.item.start_level
local d=b:getStarAttrList(c)
a.Label_star_level:setText(string.format(lang("translate_4501"),c))
a:setData(d)
end
function setData(a,b)
if b==nil then
return
end
local c=#b
local d=c*_labelHeight+_titleHeight
local e=0
for f=c,1,-1 do
e=e+1
local g=b[f][1]
local h=b[f][2]
local i=b[f][3]
local j=a:createLabel(i,g,h)
j:setPosition(ccp(60,_labelHeight*(e-1)+5+a._noteHeight+20))
a:addChild(j)
end
a.Label_star_level:setPositionY(d-_titleHeight+30)
a.Image_line:setPositionY(0)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
end
function createLabel(a,b,c,d,e)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xFF,0xC8,0x5C))
f:setAnchorPoint(ccp(1,0))
f:setPositionX(200)
local h=Label:create()
h:setFontSize(22)
h:setColor(ccc3(0xFF,0xFF,0xFF))
h:setAnchorPoint(ccp(0,0))
if e==true then
f:setText(c)
h:setText(d)
else
local i=g.databaseManager.affixReader:getRowById(c)["display_name"]..":"
if b==1 then
i=lang("translate_1060")..g.databaseManager.affixReader:getRowById(c)["display_name"]..":"
end
f:setText(i)
h:setText(g.databaseManager.affixReader:getShowValue(c,d))
end
if a.isGreen then
f:setColor(ccc3(0x52,0xf9,0x1e))
h:setColor(ccc3(0x52,0xf9,0x1e))
end
local j=Layout:create()
j:setSize(CCSizeMake(580,45))
j:addChild(f)
h:setPositionX(260)
j:addChild(h)
return j
end end)
_R("game/modules/heroSkin/component/attr/HeroSkinStarPreviwNewCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=50 _titleHeight=0 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroSkin_star_attr_message")
a.Label_star_level=a.panel:getUIByName("Label_star")
a.panel_title=a.panel:getUIByName("Panel_title")
a:addChild(a.panel)
end
function setItem(a,b,c)
a.item=b
local d=b:getStarAttrList(c)
a.Label_star_level:setText(string.format(lang("translate_1149"),c))
a.panel_title:setVisible(c==1)
a:setData(d)
end
function setData(a,b)
if b==nil then
return
end
local c=#b
if star==1 then
_titleHeight=50
end
local d=c*_labelHeight+_titleHeight
local e=0
for f=c,1,-1 do
e=e+1
local g=b[f][1]
local h=b[f][2]
local i=b[f][3]
local j=a:createLabel(i,g,h)
j:setPosition(ccp(60,_labelHeight*(e-1)-10))
a:addChild(j)
end
a.Label_star_level:setPositionY(d-_titleHeight-50)
a.panel_title:setPositionY(d-_titleHeight-20)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
end
function createLabel(a,b,c,d,e)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xFF,0xC8,0x5C))
f:setAnchorPoint(ccp(0,0))
f:setPositionX(100)
local h=Label:create()
h:setFontSize(20)
h:setColor(ccc3(0xFF,0xF8,0xD0))
h:setAnchorPoint(ccp(0,0))
if e==true then
f:setText(c)
h:setText(d)
else
local i=g.databaseManager.affixReader:getRowById(c)["display_name"]..":"
if b==1 then
i=lang("translate_1060")..g.databaseManager.affixReader:getRowById(c)["display_name"]..":"
end
f:setText(i)
h:setText(g.databaseManager.affixReader:getShowValue(c,d))
end
if a.isGreen then
f:setColor(ccc3(0x52,0xf9,0x1e))
h:setColor(ccc3(0x52,0xf9,0x1e))
end
local j=Layout:create()
j:setSize(CCSizeMake(580,45))
j:addChild(f)
h:setPositionX(300)
j:addChild(h)
return j
end end)
