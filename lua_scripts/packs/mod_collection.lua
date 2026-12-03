local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/collection/CollectionContentSix",function(...) module(...,_SU"BaseListViewCell",_PS)
CollectionContentUnit=_RM"collection.CollectionContentUnit"
CollectionContentOtherUnit=_RM"collection.collectionOther.CollectionContentOtherUnit"
function ctor(a)
a._unit_list={}
a:initLayout()
super.ctor(a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_collection_locationmap")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
for b=1,6 do
a["panel_location"..b]=a.panel:getUIByName("Panel_location"..b)
end
end
_B(_M,"createTabSound",533,"createEventTable",533)
function setData(a,b,c)
super.setData(a,b)
a.data=b
for d=1,6 do
if a._unit_list[d]then
a._unit_list[d]:dispose()
a._unit_list[d]:removeFromParentAndCleanup(true)
a._unit_list[d]=nil
end
end
for e,f in pairs(a.data)do
local h=e%6
if h==0 then
h=6
end
if g.mainData.collectionData:getOtherInfo()then
a._unit_list[h]=CollectionContentOtherUnit:new(f)
else
a._unit_list[h]=CollectionContentUnit:new(f)
end
a["panel_location"..h]:addChild(a._unit_list[h])
end
end
function dispose(a)
for b=1,6 do
if a._unit_list[b]then
a._unit_list[b]:dispose()
a._unit_list[b]:removeFromParentAndCleanup(true)
a._unit_list[b]=nil
end
end
a._unit_list={}
super.dispose(a)
end end)
_R("game/modules/collection/CollectionContentUnit",function(...) module(...,_SU"BaseUI",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
_B(_M,"ctor",4942)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_cell")
a:addChild(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._panel_shadow=a.layout:getUIByName("Panel_shadow")
a._panel_display=a.layout:getUIByName("Panel_display")
a._panel_effect=a.layout:getUIByName("Panel_effect")
a._panel_effect_unlock=a.layout:getUIByName("Panel_unlock")
a._image_display=a.layout:getUIByName("Image_display")
a._image_rp=a.layout:getUIByName("Image_redPoint")
a._label_name=a.layout:getUIByName("Label_name")
a.effect_lock=g.uiEffectUtil:playArmature("collection_normal","collection_normal",ccp(0,0),1,a._panel_effect)
a._panel_effect:setVisible(false)
end
_B(_M,"refreshUI",7335)
function refreshFashionUI(a)
local b=g.databaseManager.fashionReader:getRowById(a.data.fashion_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockFashionById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasFashionById(a.data.fashion_id))
end
function refreshGodAnimalUI(a)
local b=g.databaseManager.godAnimalInfoReader:getRowById(a.data.godanimal_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockGodAnimalById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasGodAnimalById(a.data.godanimal_id))
end
function refreshTopAnimalUI(a)
local b=g.databaseManager.topAnimalInfoReader:getRowById(a.data.topanimal_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockTopAnimalById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasTopAnimalById(a.data.topanimal_id))
end
function refreshGodArmUI(a)
local b=g.databaseManager.godInfoReader:getRowById(a.data.godarm_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockGodArmById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasGodArmById(a.data.godarm_id))
end
function refreshDressUI(a)
local b=g.databaseManager.heroDressReader:getRowById(a.data.dress_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockFashionExById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasGodFashionExById(a.data.dress_id))
end
function refreshHalidomUI(a)
local b=g.databaseManager.halidomSysReader:getRowById(a.data.halidom_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockHalidomById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasHalidomById(a.data.halidom_id))
end
function refreshPierreUI(a)
a._label_name:setText(a.data.slots)
local b=g.mainData.collectionData:unlockPierreById(a.data.id)
if b then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasPierreById(a.data.dressHero_id))
end
function refreshPloyUI(a)
a._label_name:setText(a.data.slots)
local b=g.mainData.collectionData:unlockPloyById(a.data.id)
if b then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData.collectionData:hasPloyById(a.data.ploy_id))
end
_B(_M,"createInstance",239,"addNoter",2,"removeNoter",2,"createTabSound",2000,"createEventTable",2664,"onClick",6907)
function onClickFashionUI(a)
local b=g.mainData.collectionData:unlockFashionById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasFashionById(a.data.fashion_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(1,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_2898"))
end
end
function onClickGodAnimalUI(a)
local b=g.mainData.collectionData:unlockGodAnimalById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasGodAnimalById(a.data.godanimal_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(2,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_2899"))
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
end
end
function onClickTopAnimalUI(a)
local b=g.mainData.collectionData:unlockTopAnimalById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasTopAnimalById(a.data.topanimal_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(8,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_4521"))
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
end
end
function onClickGodArmUI(a)
local b=g.mainData.collectionData:unlockGodArmById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasGodArmById(a.data.godarm_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(3,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_2931"))
end
end
function onClickDressUI(a)
local b=g.mainData.collectionData:unlockFashionExById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasGodFashionExById(a.data.dress_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(4,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_2898"))
end
end
function onClickHalidomUI(a)
local b=g.mainData.collectionData:unlockHalidomById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasHalidomById(a.data.halidom_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(5,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_2931"))
end
end
function onClickPierreUI(a)
local b=g.mainData.collectionData:unlockPierreById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasPierreById(a.data.dressHero_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(6,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_4262"))
end
end
function onClickPloyUI(a)
local b=g.mainData.collectionData:unlockPloyById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
if g.mainData.collectionData:hasPloyById(a.data.ploy_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(7,a.data.id,function(...)
g.rewardManager:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_4378"))
end
end
_B(_M,"loadRes",1697,"removeRes",1704,"dispose",1689) end)
_R("game/modules/collection/CollectionDetail2",function(...) module(...,_SU"BasePanel",_PS)
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
TopAnimalArmatureView=_RM"topAnimal.component.TopAnimalArmatureView"
function ctor(a,b,c)
super.ctor(a)
a.data=c
a:initlayout()
a:setBlackBg(false)
if a.data.topanimal_id then
a:updateGodAnimalInfo()
a:refreshTopAnimalUI()
a._label_title:setText(lang("translate_4522"))
else
a:updateGodAnimalInfo()
a:refreshGodAnimalUI()
end
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_detail2")
a:addWidget(a.layout)
a._label_title=a.layout:getUIByName("Label_title")
a._panel_lh=a.layout:getUIByName("Panel_lh")
a._panel_lh:setScale(0.75)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._label_content=a.layout:getUIByName("Label_content")
g.util.addLabelStrokeHex(a._label_content,"000000")
end
_B(_M,"refreshGodAnimalUI",6307,"removeGodArmArmatrueView",3077)
function refreshTopAnimalUI(a)
local b=g.databaseManager.topAnimalInfoReader:getRowById(a.data.topanimal_id)
local c=b["lh_id"]
local d=b["motion_id"]
a.godArmArmatrueView=TopAnimalArmatureView:new()
a._panel_lh:addChild(a.godArmArmatrueView)
if(c)then
a.godArmArmatrueView:addLihui(c)
else
a.godArmArmatrueView:addArmature(d)
end
end
_B(_M,"updateGodAnimalInfo",4171,"createTabSound",3338,"createEventTable",4184,"getName",383,"goBack",2545,"dispose",985) end)
_R("game/modules/collection/CollectionDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
LihuiSprite=_RU"lihui.LihuiSprite"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
TopAnimalArmatureView=_RM"topAnimal.component.TopAnimalArmatureView"
CollectionAttrDetailItemAttr=_RM"collection.collectionAttrDetail.CollectionAttrDetailItemAttr"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
HalidomIconEffect=_RM"halidom.main.component.HalidomIconEffect"
PloyIconEffect=_RM"ploy.component.PloyIconEffect"
PloyItem=_RM"ploy.PloyItem"
_B(_M,"ctor",5525,"initlayout",7706)
function refreshUI(a)
if a.data.fashion_id then
a:refreshFashionUI()
elseif a.data.godanimal_id then
a._button_next:setVisible(true)
a:refreshGodAnimalUI()
elseif a.data.godarm_id then
a:refreshGodArmUI()
elseif a.data.dress_id then
a:refreshDressUI()
elseif a.data.halidom_id then
a:refreshHalidomUI()
elseif a.data.dressHero_id then
a:refreshPierreUI()
elseif a.data.ploy_id then
a:refreshPloyUI()
elseif a.data.topanimal_id then
a._button_next:setVisible(true)
a:refreshTopAnimalUI()
end
end
_B(_M,"refreshAttr",4049,"removeItem",1305,"refreshFashionUI",6783,"refreshGodAnimalUI",6911)
function refreshTopAnimalUI(a)
local b=g.databaseManager.topAnimalInfoReader:getRowById(a.data.topanimal_id)
local c=b["lh_id"]
local d=b["motion_id"]
a.godArmArmatrueView=TopAnimalArmatureView:new()
a._panel_lh:addChild(a.godArmArmatrueView)
if(c)then
a.godArmArmatrueView:addLihui(c)
else
a.godArmArmatrueView:addArmature(d)
end
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
_B(_M,"refreshGodArmUI",7212,"refreshDressUI",6913,"refreshHalidomUI",6200,"refreshPierreUI",6912,"refreshPloyUI",6830,"addPloySpine",8010,"addEffect",5724,"removeGodArmArmatrueView",5313,"removeHeroArmature",5156,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"createTabSound",1920,"createEventTable",4185,"godAnimalInfoPanel",2544,"getName",384)
function removeEffect(a)
if a.bigIcon then
a.bigIcon:dispose()
a.bigIcon:removeFromParentAndCleanup(true)
a.bigIcon=nil
end
end
_B(_M,"dispose",3799) end)
_R("game/modules/collection/CollectionFashionExPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside4")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectionFashionExStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionFashionExPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionFashionPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectionFashionStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionFashionPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionGodAnimalPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside2")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectionGodAnimalStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionGodAnimalPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionGodArmPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside3")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectionGodArmStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionGodArmPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionHalidomPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside5")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectionHalidomStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionHalidomPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionMainPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIButton=_RU"Button"
CollectionComponentInfo=_RM"collection.collectionComponent.CollectionComponentInfo"
CollectionComponentBottom=_RM"collection.collectionComponent.CollectionComponentBottom"
CollectionComponentCollection=_RM"collection.collectionComponent.CollectionComponentCollection"
CollectionComponentTitle=_RM"collection.collectionComponent.CollectionComponentTitle"
CollectionComponentAttr=_RM"collection.collectionComponent.CollectionComponentAttr"
PANEL_NODE={
[1]="_panel_shizhuangcollection",
[2]="_panel_godanimalcollection",
[3]="_panel_dress",
[4]="_panel_godarm",
[5]="_panel_pierre",
[6]="_panel_ploy",
[7]="_panel_topanimalcollection",
}
IMAGE_NODE={
[1]="_image_shizhuangBg",
[2]="_image_godAnimalBg",
[3]="_image_dressbgBg",
[4]="_image_godArmBg",
[5]="_image_peirreBg",
[6]="_image_ployBg",
[7]="_image_topAnimalBg",
}
PAGE_INDEX={
[1]={1,2,3,4},
[2]={5,6,7}
}
PROGRESS_BG={
[1]={
[1]="public_bg_sphere25.png",
[2]="public_bg_sphere50.png",
[3]="public_bg_sphere100.png"
},
[2]={
[1]="public_bg_heroSkin_sphere25.png",
[2]="public_bg_heroSkin_sphere50.png",
[3]="public_bg_heroSkin_sphere100.png"
}
}
EFFECTINDEXCHANGE={
[1]=1,
[2]=2,
[3]=4,
[4]=5,
[5]=7,
[6]=6,
[7]=8,
}
IMGINDEXCHANGE={
[1]=1,
[2]=2,
[3]=3,
[4]=4,
[5]=6,
[6]=5,
[7]=7,
}
_B(_M,"ctor",6454,"dataReady",3667)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_main")
a:addWidget(a.layout)
a._image_bg1=a.layout:getUIByName("Image_bg")
a._image_bg2=a.layout:getUIByName("Image_page2Bg")
a._image_godanimalcollection=a.layout:getUIByName("Image_godanimalcollection")
a._image_shizhuang=a.layout:getUIByName("Image_shizhuang")
a._image_godArm=a.layout:getUIByName("Image_godarm")
a._image_dress=a.layout:getUIByName("Image_dress")
a._image_pierre=a.layout:getUIByName("Image_heroSkin")
a._image_ploy=a.layout:getUIByName("Image_ploy")
a._image_topanimalcollection=a.layout:getUIByName("Image_topAnimal")
a._image_godAnimalBg=a.layout:getUIByName("Image_godanimalBg")
a._image_shizhuangBg=a.layout:getUIByName("Image_shizhuangBg")
a._image_godArmBg=a.layout:getUIByName("Image_godarmbg")
a._image_dressbgBg=a.layout:getUIByName("Image_dressbg")
a._image_peirreBg=a.layout:getUIByName("Image_heroSkinBg")
a._image_ployBg=a.layout:getUIByName("Image_ployBg")
a._image_topAnimalBg=a.layout:getUIByName("Image_topAnimalbg")
a._panel_godanimalcollection=a.layout:getUIByName("Panel_effect1")
a._panel_shizhuangcollection=a.layout:getUIByName("Panel_effect2")
a._panel_dress=a.layout:getUIByName("Panel_effect4")
a._panel_godarm=a.layout:getUIByName("Panel_effect5")
a._panel_pierre=a.layout:getUIByName("Panel_effect6")
a._panel_ploy=a.layout:getUIByName("Panel_effect7")
a._panel_topanimalcollection=a.layout:getUIByName("Panel_effect8")
a._panel_jiantou=a.layout:getUIByName("Panel_list")
a._panel_receive=a.layout:getUIByName("Panel_effect3")
a._image_red_godanimal=a.layout:getUIByName("Image_red_godanimal")
a._image_red_shizhuang=a.layout:getUIByName("Image_red_shizhuang")
a._image_godArmRed=a.layout:getUIByName("Image_red_godarm")
a._image_dressRed=a.layout:getUIByName("Image_red_dress")
a._image_pierreRed=a.layout:getUIByName("Image_red_heroSkin")
a._image_ployRed=a.layout:getUIByName("Image_red_ploy")
a._image_red_topanimal=a.layout:getUIByName("Image_red_topAnimal")
a._image_leftRed=a.layout:getUIByName("Image_pageRed_left")
a._image_rightRed=a.layout:getUIByName("Image_pageRed_right")
a._progressBar_main=a.layout:getUIByName("ProgressBar_main")
a._progress=a.layout:getUIByName("Image_prograss1")
a._label_others=a.layout:getUIByName("Label_others")
a._label_others:setVisible(false)
a._label_collection_score=a.layout:getUIByName("Label_collectionscore")
g.util.addLabelStrokeHex(a._label_collection_score,"421f1b")
a._button_thumbsup=a.layout:getUIByName("Button_thumbsup")
a._button_thumbsup:setVisible(false)
a._button_like_reward=a.layout:getUIByName("Button_thumbsupreceive")
a._label_likestimes=a.layout:getUIByName("Label_likestimes")
a._rp_like_reward=a.layout:getUIByName("Image_reddot_receive2")
a._panel_boxlocation=a.layout:getUIByName("Panel_boxlocation")
a._button_moreup=a.layout:getUIByName("Button_moreup")
a._button_moredown=a.layout:getUIByName("Button_moredown")
a._panel_overview=a.layout:getUIByName("Panel_overview")
a._button_receive2=a.layout:getUIByName("Button_receive2")
a._button_right=a.layout:getUIByName("Button_pageRight")
a._button_left=a.layout:getUIByName("Button_pageLeft")
a._listView_morecontent=a.layout:getUIByName("ListView_morecontent")
a._listView_morecontent2=a.layout:getUIByName("ListView_morecontent2")
a._panel_cut=a.layout:getUIByName("Panel_cut")
a._panel_pos=ccp(a._panel_overview:getPosition())
a._panel_godanimalcollection:setTag(1)
a._panel_shizhuangcollection:setTag(2)
a._panel_godarm:setTag(3)
a._panel_dress:setTag(4)
a._panel_pierre:setTag(5)
a._panel_ploy:setTag(6)
a._panel_topanimalcollection:setTag(7)
a._image_progressbg=a.layout:getUIByName("Image_prograssbg")
a._image_progressbg:setVisible(false)
a._label_others_0=a.layout:getUIByName("Label_others_0")
a._label_others_0:setColor(ccc3(249,240,209))
g.util.addLabelStrokeHex(a._label_others_0,"421f1b")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
local b={
function()a:godAnimalCollectionHandler()end,
function()a:shiZhuangHandler()end,
function()a:halidomHandler()end,
function()a:dressHandler()end,
function()a:pierreHandler()end,
function()a:ployHandler()end,
function()a:topAnimalCollectionHandler()end,
}
local c={529,530,532,531,529,529,530}
local function d(a,d)
local e=a:getTag()
if d==TOUCH_EVENT_BEGAN then
a:setScale(1.02)
AudioEngine.playEffectByID(c[e])
else
local f=false
if d==TOUCH_EVENT_ENDED then
f=true
if b[e]then
b[e]()
end
elseif d==TOUCH_EVENT_CANCELED then
f=true
end
if f then
a:setScale(1)
end
end
end
a._panel_godanimalcollection:addTouchEventListener(d)
a._panel_shizhuangcollection:addTouchEventListener(d)
a._panel_dress:addTouchEventListener(d)
a._panel_godarm:addTouchEventListener(d)
a._panel_pierre:addTouchEventListener(d)
a._panel_ploy:addTouchEventListener(d)
a._panel_topanimalcollection:addTouchEventListener(d)
a:addNodeEffect()
end
_B(_M,"removeAllBox",4758,"initBox",8234,"initNewBox",8246,"refreshBox",8197,"refreshLike",5055,"refreshUI",6313)
function initAllCollection(a,b)
a._listView_morecontent:setVisible(false)
a._listView_morecontent2:setVisible(false)
if a.historicalListTab[a._curIndex]and not b then
a.historicalListTab[a._curIndex]:setVisible(true)
return
end
if a._curIndex==1 then
a.historicalListTab[a._curIndex]=a._listView_morecontent
elseif a._curIndex==2 then
a.historicalListTab[a._curIndex]=a._listView_morecontent2
end
a.historicalListTab[a._curIndex]:setVisible(true)
a:removeItemByIndex()
a.collectionComponentTitleAllAttr=CollectionComponentTitle:new()
a.collectionComponentTitleAllAttr:setTitle(lang("translate_2929"))
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentTitleAllAttr)
a._curSizeHeight=a.collectionComponentTitleAllAttr:getSize().height
local c=g.mainData.collectionData:getCollectionAttrMap(a._curIndex or 1)
for d,e in ipairs(g.mainData.collectionData:getCollectionAttrMapForThreeByData(c))do
a.collectionComponentAttr=CollectionComponentAttr:new()
a.collectionComponentAttr:setData(e)
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentAttr)
a._curSizeHeight=a._curSizeHeight+a.collectionComponentAttr:getSize().height
end
a.collectionComponentInfo=CollectionComponentInfo:new({curIndex=a._curIndex})
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentInfo)
a._curSizeHeight=a._curSizeHeight+a.collectionComponentInfo:getSize().height
local f=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local h=f.collection_score
local i=g.mainData.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]
local j=false
a._totalSizeHeight=a._curSizeHeight
for k,l in ipairs(h)do
j=i[tostring(k)]
a.collectionComponentCollection=CollectionComponentCollection:new({curIndex=a._curIndex})
a.collectionComponentCollection:setNum(l)
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentCollection)
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentCollection:getSize().height
if j then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentCollection:getSize().height
end
local m=g.mainData.collectionData:getStaticSingleAttrMap(k,a._curIndex)
for n,o in ipairs(g.mainData.collectionData:getCollectionAttrMapForThreeByData(m))do
a.collectionComponentAttr=CollectionComponentAttr:new()
a.collectionComponentAttr:setData(o,j)
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentAttr)
if j then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentAttr:getSize().height
end
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentAttr:getSize().height
end
a.collectionComponentBottom=CollectionComponentBottom:new()
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentBottom)
if j then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentBottom:getSize().height
end
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentBottom:getSize().height
end
end
_B(_M,"removeItem",3791)
function removeItemByIndex(a,b)
local c=a._curIndex or 1
if c==1 then
if a._listView_morecontent then
a._listView_morecontent:removeAllItems()
end
else
if a._listView_morecontent2 then
a._listView_morecontent2:removeAllItems()
end
end
end
function updateRdAll(a)
a._leftRed=false
a._rightRed=false
a:refreshFashionRp()
a:refreshGodAnimalRp()
a:refreshGodArmRp()
a:refreshDressRp()
a:refreshPierreRp()
a:refreshPloyRp()
a:refreshTopAnimalRp()
a._image_leftRed:setVisible(a._leftRed)
a._image_rightRed:setVisible(a._rightRed)
end
_B(_M,"refreshFashionRp",3928,"refreshGodAnimalRp",3929)
function refreshTopAnimalRp(a)
local b=g.mainData.collectionData:refreshTopAnimalRp()
if not a._leftRed then
a._leftRed=b
end
a._image_red_topanimal:setVisible(b)
end
_B(_M,"refreshGodArmRp",3930,"refreshDressRp",4635,"refreshPierreRp",4636,"refreshPloyRp",4637,"godAnimalCollectionHandler",1131)
function topAnimalCollectionHandler(a)
g.moduleManager.open(g.panelNameConst.collectionTopAnimalPanel)
end
_B(_M,"shiZhuangHandler",1130,"godArmHandler",1132,"dressHandler",1129,"halidomHandler",1133,"pierreHandler",1134,"ployHandler",1135,"initTimer",2,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2,"addNoter",4251,"removeNoter",2925,"createTabSound",6664,"createEventTable",7478)
function getAllReward(a)
local b=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.collection_score
local d=g.mainData.collectionData:getAllScore(a._curIndex or 1)
local e=g.mainData.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]
local f=true
for h,i in ipairs(c)do
if d>=i and(not e[tostring(h)])and f then
a:boxClick(a._curIndex or 1,h)
f=false
end
end
if f then
local j=lang("translate_2930")
if a._curIndex==2 then
j=lang("translate_4514")
end
g.alertSuspend:showAlert(j)
end
end
_B(_M,"getNextIndex",6969,"btnUp",7626,"btnDown",7741,"jiantouClick",3068,"pageChange",6887,"updatePageBtn",5419,"shuoming",1418,"reciveLikeReward",1660,"boxClick",2502,"checkIsCanShowEff",6046)
function addNodeEffect(a)
local b=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.entrance_effect
if not c or#c==0 then
return
end
local d={
[1]="_image_shizhuang",
[2]="_image_godanimalcollection",
[3]="_image_dress",
[4]="_image_godArm",
[5]="_image_pierre",
[6]="_image_ploy",
[7]="_image_topanimalcollection",
}
for e,f in pairs(c)do
if a:checkIsCanShowEff(f,e)and not a["IsShowEff_"..f]then
a["IsShowEff_"..f]=true
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=f
h.path="MagicEffect/"
local i=g.actionDisplayManager:getActionSprite(h)
i:play()
i:setPosition(ccp(a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().width/2,a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().height/2))
a[PANEL_NODE[IMGINDEXCHANGE[e]]]:addNode(i)
a[d[IMGINDEXCHANGE[e]]]:setVisible(false)
end
end
end
_B(_M,"updateCurIndex",7031,"getName",386,"removeEffect",2,"dispose",3800) end)
_R("game/modules/collection/CollectionPierrePanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside6")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectioPierreStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionPierrePanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionPloyPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside7")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectioPloyStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionPloyPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/CollectionProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.collectionData}end
_B(_M,"_moduleRequestMethodName",294,"parseData",1252,"getPageViewListData",6173,"getInfo",891,"setInfo",1253)
function csUnlockFashion(a,b,c,d,e)
g.network:sendMsg(g.netConst.CS_COLLECTION_UNLOCK,function(f,h)
if f=="type error"then
g.alertSuspend:showAlert(lang("translate_2889"))
return
end
if f=="can not unlock"then
g.alertSuspend:showAlert(lang("translate_2890"))
return
end
if f=="already unlocked"then
g.alertSuspend:showAlert(lang("translate_2891"))
return
end
if f=="ok"then
if d then
d()
end
local i,j=AttrCalculateUtil:getTotalFc()
local k=a:getInfo()
local l={}
for m,n in pairs(k[tostring(b)])do
l[m]=n
end
l[tostring(c)]=true
k[tostring(b)]=l
k.flag_for_client=(not k.flag_for_client)and true or false
a:setInfo(k)
if e then
e()
end
local o,p=AttrCalculateUtil:getTotalFc()
local q=AttrCalculateUtil:getAttrMapDis(j,p,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=q,["gap"]=-50})
g.mainData.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
end,{b,c})
end
function csGetScoreReward(a,b,c,d)
g.network:sendMsg(g.netConst.CS_COLLECTION_GET_SCORE_REWARD,function(e,f)
if e=="index error"then
g.alertSuspend:showAlert(lang("translate_2892"))
return
end
if e=="already got"then
g.alertSuspend:showAlert(lang("translate_2893"))
return
end
if e=="ok"then
if d then
d()
end
local h,i=AttrCalculateUtil:getTotalFc()
local j=a:getInfo()
local k=j.scoreRewardStatus["page_"..b]
k[tostring(c)]=true
j.flag_for_client=(not j.flag_for_client)and true or false
a:setInfo(j)
local l=g.mainData.collectionData:getCollectionConfigStaticData()[b or 1]
local m=l.main_prograss_reward
local n={}
table.insert(n,m[c])
g.rewardManager:addRewardsByFixTb(n,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,n)
local o,p=AttrCalculateUtil:getTotalFc()
local q=AttrCalculateUtil:getAttrMapDis(i,p,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=q,["gap"]=-50})
g.mainData.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
end,{b,c})
end
function csReciveLikeReward(a,b,c)
g.network:sendMsg(g.netConst.CS_COLLECTION_GET_LIKE_REWARD,function(d,e)
if d=="already got"then
g.alertSuspend:showAlert(lang("translate_2893"))
return
end
if d=="ok"then
if c then
c()
end
local f,h=AttrCalculateUtil:getTotalFc()
local i=a:getInfo()
local j=i.likedRewardStatus
local k=g.mainData.collectionData:getLikeNum()
local l=g.mainData.collectionData:getCollectionConfigStaticData()[b or 1]
local m=l.likes_reward_score
local n=l.likes_reward
local o={}
for p,q in ipairs(m)do
local r=a:getInfo().likedRewardStatus
if k>=q and(not r[tostring(p)])then
j[tostring(p)]=true
table.insert(o,n[p])
end
end
i.flag_for_client=(not i.flag_for_client)and true or false
a:setInfo(i)
g.rewardManager:addRewardsByFixTb(o,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,o)
local s,t=AttrCalculateUtil:getTotalFc()
local u=AttrCalculateUtil:getAttrMapDis(h,t,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=u,["gap"]=-50})
g.mainData.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
end,{b,index})
end
function csLike(a,b,c)
g.network:sendMsg(g.netConst.CS_COLLECTION_LIKE,function(b,d)
if b=="uid error"then
g.alertSuspend:showAlert(lang("translate_2894"))
return
end
if b=="times limit"then
g.alertSuspend:showAlert(lang("translate_2895"))
return
end
if b=="ok"then
if c then
c()
end
local e=a:getInfo()
e.todayLikeNum=e.todayLikeNum+1
e.flag_for_client=(not e.flag_for_client)and true or false
a:setInfo(e)
g.alertSuspend:showAlert(lang("translate_2896"))
end
end,{b})
end end)
_R("game/modules/collection/CollectionTopAnimalPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
CollectionContentSix=_RM"collection.CollectionContentSix"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
_B(_M,"ctor",5016)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_inside8")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.layout:getUIByName("ListView_show")
end
_B(_M,"initPageView",5992)
function refreshPageList(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=a.proxy:getPageViewListData(g.mainData.collectionData:getCollectionTopAnimalStaticData())
a._listViewAdapter:refreshData(c)
end
_B(_M,"refreshUI",704,"refreshProgress",2,"loadRes",2,"removeRes",2,"addNoter",3905,"removeNoter",2925,"createTabSound",1966,"createEventTable",2636)
function getName(a)return g.panelNameConst.collectionTopAnimalPanel end
_B(_M,"removeEffect",2,"removePageView",2114,"dispose",3160) end)
_R("game/modules/collection/collectionAttrDetail/CollectionAttrDetailItemAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6359,"createInstance",239,"setData",8406,"createItemGift",7835,"createItem",7835) end)
_R("game/modules/collection/collectionAttrDetail/CollectionAttrDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionAttrDetailItemAttr=_RM"collection.collectionAttrDetail.CollectionAttrDetailItemAttr"
_B(_M,"ctor",3865,"initLayout",3886,"addDataToUI",4049,"removeItem",1305)
function getName(a)return g.panelNameConst.collectionAttrDetailPanel end end)
_R("game/modules/collection/collectionComponent/CollectionComponentAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_collection_topcell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,2 do
a["title"..b]=a.panel:getUIByName("Label_nextattr"..b)
a["titlenum"..b]=a.panel:getUIByName("Label_nextattrnum"..b)
a["title"..b]:setColor(ccc3(255,200,92))
end
end
function setData(a,b,c)
local d=g.databaseManager.affixReader
for e=1,2 do
a["title"..e]:setVisible(false)
a["titlenum"..e]:setVisible(false)
end
local f=0
for h,i in pairs(b)do
f=f+1
a["title"..f]:setVisible(true)
a["title"..f]:setText(lang("translate_1060")..d:getName(h)..":")
a["titlenum"..f]:setVisible(true)
a["titlenum"..f]:setText(d:getShowValue(h,i))
a["titlenum"..f]:setColor(ccc3(255,248,208))
if c then
a["titlenum"..f]:setColor(ccc3(66,205,70))
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/collection/collectionComponent/CollectionComponentBottom",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_collection_topcell3")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"createInstance",239) end)
_R("game/modules/collection/collectionComponent/CollectionComponentCollection",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)a._data=b a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_collection_topcell2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titleLab=a.panel:getUIByName("Label_collectionpoint")
a.titleNum=a.panel:getUIByName("Label_collectionpoint_num")
a.titleLab:setColor(ccc3(160,106,72))
a.titleNum:setColor(ccc3(160,106,72))
local b=lang("ui_3639")
if a._data.curIndex==2 then
b=lang("translate_4261")
end
a.titleLab:setText(b)
end
function setNum(a,b)a.titleNum:setText(b)end
_B(_M,"createInstance",239) end)
_R("game/modules/collection/collectionComponent/CollectionComponentInfo",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)a._data=b a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_collection_topcell4")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._labe_name=a.panel:getUIByName("Label_name")
local b=lang("ui_3638")
if a._data.curIndex==2 then
b=lang("translate_4263")
end
a._labe_name:setText(b)
end
_B(_M,"createInstance",239) end)
_R("game/modules/collection/collectionComponent/CollectionComponentTitle",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_collection_celltitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titleLab=a.panel:getUIByName("Label_name")
a.titleLab:setColor(ccc3(159,105,71))
end
function setTitle(a,b)a.titleLab:setText(b)end
_B(_M,"createInstance",239) end)
_R("game/modules/collection/collectionOther/CollectionContentOtherUnit",function(...) module(...,_SU"BaseUI",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
_B(_M,"ctor",4942)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_cell")
a:addChild(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._panel_shadow=a.layout:getUIByName("Panel_shadow")
a._panel_display=a.layout:getUIByName("Panel_display")
a._image_display=a.layout:getUIByName("Image_display")
a._image_rp=a.layout:getUIByName("Image_redPoint")
a._image_rp:setVisible(false)
a._label_name=a.layout:getUIByName("Label_name")
a._panel_effect=a.layout:getUIByName("Panel_effect")
a.effect_lock=g.uiEffectUtil:playArmature("collection_normal","collection_normal",ccp(0,0),1,a._panel_effect)
a._panel_effect:setVisible(false)
end
_B(_M,"refreshUI",7335)
function refreshFashionUI(a)
local b=g.databaseManager.fashionReader:getRowById(a.data.fashion_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockOtherFashionById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
function refreshGodAnimalUI(a)
local b=g.databaseManager.godAnimalInfoReader:getRowById(a.data.godanimal_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockOtherGodAnimalById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_shadow:setVisible(true)
a._panel_effect:setVisible(false)
end
function refreshTopAnimalUI(a)
local b=g.databaseManager.topAnimalInfoReader:getRowById(a.data.topanimal_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockOtherTopAnimalById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_shadow:setVisible(true)
a._panel_effect:setVisible(false)
end
function refreshGodArmUI(a)
local b=g.databaseManager.godInfoReader:getRowById(a.data.godarm_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockOtherGodArmById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
function refreshDressUI(a)
local b=g.databaseManager.heroDressReader:getRowById(a.data.dress_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockOtherDressById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
function refreshHalidomUI(a)
local b=g.databaseManager.halidomSysReader:getRowById(a.data.halidom_id)
a._label_name:setText(b.name)
local c=g.mainData.collectionData:unlockOtherHalidomById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
function refreshPierreUI(a)
a._label_name:setText(a.data.slots)
local b=g.mainData.collectionData:unlockOtherPierreById(a.data.id)
if b then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
function refreshPloyUI(a)
a._label_name:setText(a.data.slots)
local b=g.mainData.collectionData:unlockOtherPloyById(a.data.id)
if b then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
_B(_M,"createInstance",239,"addNoter",2,"removeNoter",2,"createTabSound",2000,"createEventTable",2664,"onClick",6907)
function onClickFashionUI(a)
local b=g.mainData.collectionData:unlockOtherFashionById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickGodAnimalUI(a)
local b=g.mainData.collectionData:unlockOtherGodAnimalById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickTopAnimalUI(a)
local b=g.mainData.collectionData:unlockOtherTopAnimalById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickGodArmUI(a)
local b=g.mainData.collectionData:unlockOtherGodArmById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickDressUI(a)
local b=g.mainData.collectionData:unlockOtherDressById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickHalidomUI(a)
local b=g.mainData.collectionData:unlockOtherHalidomById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickPierreUI(a)
local b=g.mainData.collectionData:unlockOtherPierreById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
function onClickPloyUI(a)
local b=g.mainData.collectionData:unlockOtherPloyById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst.collectionDetailPanel,a.data)
return
end
end
_B(_M,"loadRes",1697,"removeRes",1704,"dispose",1689) end)
_R("game/modules/collection/collectionOther/CollectionMainOtherPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIButton=_RU"Button"
PANEL_NODE={
[1]="_panel_shizhuangcollection",
[2]="_panel_godanimalcollection",
[3]="_panel_dress",
[4]="_panel_godarm",
[5]="_panel_pierre",
[6]="_panel_ploy",
[7]="_panel_topanimalcollection",
}
IMAGE_NODE={
[1]="_image_shizhuangBg",
[2]="_image_godAnimalBg",
[3]="_image_dressbgBg",
[4]="_image_godArmBg",
[5]="_image_peirreBg",
[6]="_image_ployBg",
[7]="_image_topAnimalBg",
}
PAGE_INDEX={
[1]={1,2,3,4},
[2]={5,6,7}
}
EFFECTINDEXCHANGE={
[1]=1,
[2]=2,
[3]=4,
[4]=5,
[5]=7,
[6]=6,
[7]=8,
}
IMGINDEXCHANGE={
[1]=1,
[2]=2,
[3]=3,
[4]=4,
[5]=6,
[6]=5,
[7]=7,
}
_B(_M,"ctor",5978)
function dataReady(a)
a:loadRes()
a:initlayout()
a:addOtherData()
a:addNoter()
a:refreshUI()
a:updatePageBtn()
a:updateCurIndex()
a:panelReady()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_main")
a:addWidget(a.layout)
a._image_bg1=a.layout:getUIByName("Image_bg")
a._image_bg2=a.layout:getUIByName("Image_page2Bg")
a._image_godanimalcollection=a.layout:getUIByName("Image_godanimalcollection")
a._image_shizhuang=a.layout:getUIByName("Image_shizhuang")
a._image_godArm=a.layout:getUIByName("Image_godarm")
a._image_dress=a.layout:getUIByName("Image_dress")
a._image_pierre=a.layout:getUIByName("Image_heroSkin")
a._image_ploy=a.layout:getUIByName("Image_ploy")
a._image_topanimalcollection=a.layout:getUIByName("Image_topAnimal")
a._panel_godanimalcollection=a.layout:getUIByName("Panel_effect1")
a._panel_shizhuangcollection=a.layout:getUIByName("Panel_effect2")
a._panel_dress=a.layout:getUIByName("Panel_effect4")
a._panel_godarm=a.layout:getUIByName("Panel_effect5")
a._panel_pierre=a.layout:getUIByName("Panel_effect6")
a._panel_ploy=a.layout:getUIByName("Panel_effect7")
a._panel_topanimalcollection=a.layout:getUIByName("Panel_effect8")
a._image_godAnimalBg=a.layout:getUIByName("Image_godanimalBg")
a._image_shizhuangBg=a.layout:getUIByName("Image_shizhuangBg")
a._image_godArmBg=a.layout:getUIByName("Image_godarmbg")
a._image_dressbgBg=a.layout:getUIByName("Image_dressbg")
a._image_peirreBg=a.layout:getUIByName("Image_heroSkinBg")
a._image_ployBg=a.layout:getUIByName("Image_ployBg")
a._image_topAnimalBg=a.layout:getUIByName("Image_topAnimalbg")
a._panel_receive=a.layout:getUIByName("Panel_effect3")
a._label_others=a.layout:getUIByName("Label_others")
a._label_others:setText(string.format(lang("translate_2900"),a.name))
g.util.addLabelStroke(a._label_others,ccc3(0,0,0))
a._image_red_godanimal=a.layout:getUIByName("Image_red_godanimal")
a._image_red_shizhuang=a.layout:getUIByName("Image_red_shizhuang")
a._image_godArmRed=a.layout:getUIByName("Image_red_godarm")
a._image_dressRed=a.layout:getUIByName("Image_red_dress")
a._image_pierreRed=a.layout:getUIByName("Image_red_heroSkin")
a._image_ployRed=a.layout:getUIByName("Image_red_ploy")
a._image_red_topanimal=a.layout:getUIByName("Image_red_topAnimal")
a._image_red_godanimal:setVisible(false)
a._image_red_shizhuang:setVisible(false)
a._image_godArmRed:setVisible(false)
a._image_dressRed:setVisible(false)
a._image_pierreRed:setVisible(false)
a._image_ployRed:setVisible(false)
a._image_red_topanimal:setVisible(false)
a._image_leftRed=a.layout:getUIByName("Image_pageRed_left")
a._image_rightRed=a.layout:getUIByName("Image_pageRed_right")
a._image_leftRed:setVisible(false)
a._image_rightRed:setVisible(false)
a._button_right=a.layout:getUIByName("Button_pageRight")
a._button_left=a.layout:getUIByName("Button_pageLeft")
a._image_progressbg=a.layout:getUIByName("Image_prograssbg")
a._image_progressbg:setVisible(false)
a._button_thumbsup=a.layout:getUIByName("Button_thumbsup")
a._button_thumbsup:setVisible(false)
a._progress=a.layout:getUIByName("Image_prograss1")
a._progress:setVisible(false)
a._label_collection_score=a.layout:getUIByName("Label_collectionscore")
a._label_collection_score:setVisible(false)
a._button_shuoming=a.layout:getUIByName("Button_shuoming")
a._button_like_reward=a.layout:getUIByName("Button_thumbsupreceive")
a._label_likestimes=a.layout:getUIByName("Label_likestimes")
a._rp_like_reward=a.layout:getUIByName("Image_reddot_receive2")
a.layout:getUIByName("Label_others_0"):setVisible(false)
a._button_moreup=a.layout:getUIByName("Button_moreup")
a._button_moredown=a.layout:getUIByName("Button_moredown")
a._panel_overview=a.layout:getUIByName("Panel_overview")
a._button_receive2=a.layout:getUIByName("Button_receive2")
a._button_moreup:setVisible(false)
a._button_moredown:setVisible(false)
a._panel_overview:setVisible(false)
a._button_receive2:setVisible(false)
a._button_shuoming:setVisible(false)
a._button_like_reward:setVisible(false)
a._label_likestimes:setVisible(false)
a._rp_like_reward:setVisible(false)
a._panel_boxlocation=a.layout:getUIByName("Panel_boxlocation")
a._panel_boxlocation:setVisible(false)
a._panel_godanimalcollection:setTag(1)
a._panel_shizhuangcollection:setTag(2)
a._panel_godarm:setTag(3)
a._panel_dress:setTag(4)
a._panel_pierre:setTag(5)
a._panel_ploy:setTag(6)
a._panel_topanimalcollection:setTag(7)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
local b={
function()a:godAnimalCollectionHandler()end,
function()a:shiZhuangHandler()end,
function()a:halidomHandler()end,
function()a:dressHandler()end,
function()a:pierreHandler()end,
function()a:ployHandler()end,
function()a:topAnimalCollectionHandler()end,
}
local c={529,530,532,531,529,529,530}
local function d(a,d)
local e=a:getTag()
if d==TOUCH_EVENT_BEGAN then
a:setScale(1.02)
AudioEngine.playEffectByID(c[e])
else
local f=false
if d==TOUCH_EVENT_ENDED then
f=true
if b[e]then
b[e]()
end
elseif d==TOUCH_EVENT_CANCELED then
f=true
end
if f then
a:setScale(1)
end
end
end
a._panel_godanimalcollection:addTouchEventListener(d)
a._panel_shizhuangcollection:addTouchEventListener(d)
a._panel_dress:addTouchEventListener(d)
a._panel_godarm:addTouchEventListener(d)
a._panel_pierre:addTouchEventListener(d)
a._panel_ploy:addTouchEventListener(d)
a._panel_topanimalcollection:addTouchEventListener(d)
a:addNodeEffect()
end
_B(_M,"addOtherData",1089,"removeOtherData",834,"refreshUI",2,"godAnimalCollectionHandler",2213)
function topAnimalCollectionHandler(a)
g.moduleManager.open(g.panelNameConst.collectionTopAnimalPanel,a.data["2"])
end
_B(_M,"shiZhuangHandler",2212,"godArmHandler",2214,"dressHandler",2211,"halidomHandler",2215,"pierreHandler",2216,"ployHandler",2217,"initTimer",2,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"createTabSound",5102,"createEventTable",6017)
function pageChange(a,b)
local c=a._curIndex+b
if c>#PAGE_INDEX then
c=#PAGE_INDEX
end
if c<1 then
c=1
end
if c~=a._curIndex then
a._curIndex=c
a:updatePageBtn()
a:updateCurIndex()
end
end
_B(_M,"updatePageBtn",5419,"updateCurIndex",5959,"like",5889,"checkIsCanShowEff",5778)
function addNodeEffect(a)
local b=g.mainData.collectionData:getCollectionConfigStaticData()[1]
local c=b.entrance_effect
if not c or#c==0 then
return
end
local d={
[1]="_image_shizhuang",
[2]="_image_godanimalcollection",
[3]="_image_dress",
[4]="_image_godArm",
[5]="_image_pierre",
[6]="_image_ploy",
[7]="_image_topanimalcollection",
}
for e,f in pairs(c)do
if a:checkIsCanShowEff(f,e)then
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=f
h.path="MagicEffect/"
local i=g.actionDisplayManager:getActionSprite(h)
i:play()
i:setPosition(ccp(a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().width/2,a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().height/2))
a[PANEL_NODE[IMGINDEXCHANGE[e]]]:addNode(i)
a[d[IMGINDEXCHANGE[e]]]:setVisible(false)
end
end
end
_B(_M,"getName",385,"removeEffect",2,"dispose",3802) end)
