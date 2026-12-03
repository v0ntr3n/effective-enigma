local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroYanWu/YanWuMainPanel",function(...) module(...,_SU"BasePanel",_PS)YanWuInfoUIAdapter=_RM"heroYanWu.component.YanWuInfoUIAdapter"YanWuStrengthUIAdapter=_RM"heroYanWu.component.YanWuStrengthUIAdapter"YanWuRefineUIAdapter=_RM"heroYanWu.component.YanWuRefineUIAdapter"YanWuSoulUIAdapter=_RM"heroYanWu.component.YanWuSoulUIAdapter"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"YanWuProxy=_RM"heroYanWu.YanWuProxy"FormationUtil=_RM"heroFormation.FormationUtil"YanWuItemBigIcon=_RM"heroYanWu.component.YanWuItemBigIcon"HeroConst=_RC"HeroConst"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"YanWuSoulSlot=_RM"heroYanWu.component.YanWuSoulSlot"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_REFINE=3 PAGE_SOUL=4 page=nil TYPE_DEFAULT=0 TYPE_FORMATION=1 type=nil adapterMap={}adapterMap[PAGE_INFO]=YanWuInfoUIAdapter adapterMap[PAGE_STRENGTH]=YanWuStrengthUIAdapter adapterMap[PAGE_REFINE]=YanWuRefineUIAdapter adapterMap[PAGE_SOUL]=YanWuSoulUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_REFINE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_SOUL]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}currentAdapterClass=nil adapterInsMap=nil itemList=nil item_index=nil is_can_operate=nil is_item_levelUp=nil yanwu_soul_slot_tb=nil
_B(_M,"upToTopLayer",3699)
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a.is_item_levelUp=false a.yanwu_soul_slot_tb={}a.proxy=YanWuProxy:ins()a:dataReady()end
_B(_M,"dataReady",3036)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_yanwu_main"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.label_owner=a.panel:getUIByName"Label_owner"a.label_type=a.panel:getUIByName"Label_type"g.util.addLabelStrokeHex(a.label_type,"000000")a.image_typeBg=a.panel:getUIByName"Image_typeBg"a.image_typeBg:setVisible(false)a.label_grade=a.panel:getUIByName"Label_gradeNum"a.label_grade:setVisible(false)a.panel_cover_tab=a.panel:getUIByName"Panel_cover_tab"a.panel_cover_tab:setVisible(false)a.button_change=a.panel:getUIByName"Button_change"a.button_discharge=a.panel:getUIByName"Button_discharge"a.panel_icon=a.panel:getUIByName"Panel_icon"a.image_red=a.panel:getUIByName"Image_red"a.image_left=a.panel:getUIByName"Image_left"a.image_right=a.panel:getUIByName"Image_right"a:initItemList()a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)local b=a.panel:getUIByName"Button_label2"a._reinforceRedPoint=a:_creatRedPoint(b)local c=a.panel:getUIByName"Button_label3"a._refineRedPoint=a:_creatRedPoint(c)local d=a.panel:getUIByName"Button_label4"a._yanWuSoulRedPoint=a:_creatRedPoint(d)for e=1,4 do a["panel_slot"..e]=a.panel:getUIByName("Panel_soul_"..e)end end
function initItemList(a)if a.type==TYPE_FORMATION then a.itemList=g.mainData.heroFormationData:getAllYanWu()for b,c in ipairs(a.itemList)do if a.item==c then a.item_index=b break end end a.queue=CircularQueue:new()a.queue:init(a.itemList,a.item)end if a.itemList==nil then a.image_left:setVisible(false)a.image_right:setVisible(false)end end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_discharge=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Image_right=g.soundConst.SOUND_CHANGE_PAGE_BTN return b end
function createEventTable(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_change=function()a:onButtonChange()end b.Button_discharge=function()a:onButtonDischarge()end b.Image_left=function()a:leftHandler()end b.Image_right=function()a:rightHandler()end return b end
function addNoter(a)regNotification(g.noteConst.HERO_ADD_YANWU_OK,a.closeHandler,a)regNotification(g.noteConst.HERO_REMOVE_YANWU_OK,a.closeHandler,a)regNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a.closeHandler,a)regNotification(g.noteConst.YANWU_REINFORCE_OK,a.onReinforceOk,a)regNotification(g.noteConst.YANWU_ADVANCED_OK,a.onAdvanceOk,a)if not hasNotification(g.noteConst.YANWU_SOUL_SELECTED,a)then regNotification(g.noteConst.YANWU_SOUL_SELECTED,a.update_yanwu_soul,a)end end
_B(_M,"onReinforceOk",122)
function removeNoter(a)removeNotification(g.noteConst.HERO_ADD_YANWU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_YANWU_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a)removeNotification(g.noteConst.YANWU_REINFORCE_OK,a)removeNotification(g.noteConst.YANWU_ADVANCED_OK,a)if hasNotification(g.noteConst.YANWU_SOUL_SELECTED,a)then removeNotification(g.noteConst.YANWU_SOUL_SELECTED,a)end end
_B(_M,"closeHandler",143,"leftHandler",2959,"rightHandler",2957,"onAdvanceOk",2538)
function changeItem(a)local b if a.item then b=a.item.formationPos end a.item=a.queue.currentItem.value if a.item.formationPos~=b then local c=a.item:getHeroInfo()if c then g.alertSuspend:showAlert(string.format(lang"translate_3513",c:getName()))end end a:setItem()a:createYanWuSoulSlot(4)if a.currentAdapterPage==PAGE_REFINE and a.item.dbItem.if_progress==0 then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end a:setTabBtnListVisible()end
function onButtonChange(a)if a.type==TYPE_FORMATION then local b=a.item:getHeroInfo()if b then local c,d=FormationUtil:getToFitYanWu(a.item.formationPos,a.item.yanWuPos)if#c>0 or#d then local e={}e.formationPos=a.item.formationPos e.yanWuPos=a.item.yanWuPos e.bagItems=c e.heroItems=d g.moduleManager.open(g.panelNameConst.yanWuSelectPanel,e)a:closeHandler()else g.alertSuspend:showAlert(lang"translate_3413")end end end end
function onButtonDischarge(a)if a.type==TYPE_FORMATION then a.proxy:sendRemoveYanWu(a.item.formationPos,a.item.yanWuPos)end end
_B(_M,"showUI",2109)
function showUIAdapter(a,b)local c=adapterMap[b]if a.uiAdapter then a.uiAdapter.panel:setVisible(false)end a.currentAdapterClass=c a.currentAdapterPage=b a.uiAdapter=a:getUIAdapter(b)a:createYanWuSoulSlot(b)end
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view c:setItem(a.item)c.yanWuMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
function updateSoulAdapter(a)local b=a.adapterInsMap[4]b:update(a.item)end
_B(_M,"setItem",7865)
function addYanWuBg(a)local b=a.item and a.item.templateId or nil if a.yanWuBg and not tolua.isnull(a.yanWuBg)and a._lastBgTemplateId==b then a.yanWuBg:setItemInfo(a.item)return end a:clearYanWuBg()a._lastBgTemplateId=b a.yanWuBg=YanWuItemBigIcon:new()a.yanWuBg:setItemInfo(a.item)a.panel_icon:addChild(a.yanWuBg,1)a.yanWuBg:playFloat()end
function clearYanWuBg(a)a._lastBgTemplateId=nil if a.yanWuBg then if not tolua.isnull(a.yanWuBg)then a.yanWuBg:dispose()a.yanWuBg:removeFromParentAndCleanup(true)end a.yanWuBg=nil end end
_B(_M,"setPage",2913)
function initTabButtons(a,b)local c=a.panel:getUIByName"Button_label1"local d=a.panel:getUIByName"Button_label2"local e=a.panel:getUIByName"Button_label3"local f=a.panel:getUIByName"Button_label4"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local g={c,d,e,f}a.btnList=g local h={}h[c]=function()a:_tabBtnsHandler(1)end h[d]=function()a:_tabBtnsHandler(2)end h[e]=function()a:_tabBtnsHandler(3)end h[f]=function()a:_tabBtnsHandler(4)end a.tabButtons:setButtons(h)a.tabButtons:setDefaultSelect(g[b])a.tabButtons:setBtnList(g)a:setTabBtnListVisible()end
function _checkRedPoint(a)if a._refineRedPoint then a._refineRedPoint:setVisible(a.proxy:checkCanRefineYanWu(a.item,false))end if a._reinforceRedPoint then a._reinforceRedPoint:setVisible(a.proxy:checkCanReinforceYanWu(a.item,false)and not a.item:isReinforceLimit())end a:checkYanWuSoulRed()end
_B(_M,"_tabBtnsHandler",1503)
function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if a.type==TYPE_DEFAULT then end if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_REFINE]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
_B(_M,"addResourceUI",4511)
function getName(a)return g.panelNameConst.yanWuMainPanel end
_B(_M,"clear",6190,"playAdvanceEffect",2050,"playAdvanceSucessEffect",3536,"createArmature",3142,"_creatRedPoint",5973)
function createYanWuSoulSlot(a,b)a:clear_slot()if b~=4 then return end for c=1,4 do a["slot"..c]=YanWuSoulSlot:new()a["slot"..c]:setData(a.item,c)a["panel_slot"..c]:addChild(a["slot"..c])table.insert(a.yanwu_soul_slot_tb,a["slot"..c])end end
function clear_slot(a)for b,c in ipairs(a.yanwu_soul_slot_tb)do c:dispose()c:removeFromParentAndCleanup(true)c=nil end a.yanwu_soul_slot_tb={}end
function select_gem(a)for b,c in ipairs(a.yanwu_soul_slot_tb)do c:update_slot()end end
function update_yanwu_soul(a,b)local c=b.data.op local d=b.data.pos for e,f in ipairs(a.yanwu_soul_slot_tb)do f:update_slot()end if c=="add"or c=="transfer"then local g=a.yanwu_soul_slot_tb[d]g:playEffect()end a:updateSoulAdapter()a:checkYanWuSoulRed()end
function checkYanWuSoulRed(a)if a._yanWuSoulRedPoint then a._yanWuSoulRedPoint:setVisible(a.proxy:checkYanWuSoulRed(a.item))end end end)
_R("game/modules/heroYanWu/YanWuProxy",function(...) module(...,_SC"BaseProxy",_PS)
SpiritUtil=_RM"heroSpirit.SpiritUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
BagConsts=_RM"bag.BagConst.BagConsts"
yanWuSelectPanel_formationPos=nil
yanWuSelectPanel_yanWuPos=nil
_ins=nil
_B(_M,"ins",951,"ctor",223)
function isEquiped(a,b,c,d)
local e=g.mainData.heroFormationData:getAllYanWu()
for f,h in pairs(e)do
if(h.dbItem.base_yanwuid==b and h.formationPos==c and h.yanWuPos~=d)then
return true
end
end
return false
end
function sendAddYanWu(a,b,c,d)
local e=g.mainData.heroFormationData:getYanWuInfo(b)
local f=e:getItem(c)
if(f)then
if(g.mainData.bagData:checkBagIsFullByTid(f["dbItem"]["id"]))then
return
end
if f:haveYanWuSouls()and g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
end
g.network:sendMsg("yanWu.add",
function(e,f)
a:onAddYanWu(e,f,b,c,d)
end,
{b,c,d["id"]})
end
function onAddYanWu(a,b,c,d,e,f)
local h=g.mainData.heroFormationData:getHeroInfo(d)
local i=AttrCalculateUtil:getShowAttrMap(h)
local j=g.mainData.heroFormationData:getYanWuInfo(d)
j:addItem(f,e)
local k=FormationTipUtil:getHeroAttrChange(i,h)
g.tipsManager:showAttributeChangeTips({["attr"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
local l={}
l[e]=f
sendNotification(g.noteConst.HERO_ADD_YANWU_OK,l)
end
function sendRemoveYanWu(a,b,c)
local d=g.mainData.heroFormationData:getYanWuInfo(b)
local e=d:getItem(c)
if e and e:haveYanWuSouls()and g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
g.network:sendMsg("yanWu.remove",
function(d,e)
a:onRemoveYanWu(d,e,b,c)
end,
{b,c})
end
function onRemoveYanWu(a,b,c,d,e)
local f=g.mainData.heroFormationData:getHeroInfo(d)
local h=AttrCalculateUtil:getShowAttrMap(f)
local i=g.mainData.heroFormationData:getYanWuInfo(d)
i:removeItem(e)
local j=FormationTipUtil:getHeroAttrChange(h,f)
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.HERO_REMOVE_YANWU_OK,e)
end
function sendTransferYanWu(a,b,c,d,e)
local f=g.mainData.heroFormationData:getYanWuInfo(c)
local h=f:getItem(e)
if(h)then
if(g.mainData.bagData:checkBagIsFullByTid(h["dbItem"]["id"]))then
return
end
if h:haveYanWuSouls()and g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
end
g.network:sendMsg("yanWu.transfer",
function(f,g)
a:onTransferYanWu(f,g,b,c,d,e)
end,
{b,c,d,e})
end
function onTransferYanWu(a,b,c,d,e,f,h)
local i=g.mainData.heroFormationData:getHeroInfo(e)
local j=AttrCalculateUtil:getShowAttrMap(i)
local k=g.mainData.heroFormationData:getYanWuInfo(d)
local l=g.mainData.heroFormationData:getYanWuInfo(e)
local m=k:getItem(f)
k:removeItem(f)
l:addItem(m,h)
local n=FormationTipUtil:getHeroAttrChange(j,i)
g.tipsManager:showAttributeChangeTips({["attr"]=n,["gap"]=-50})
FormationTipUtil:showFcTip()
local o={}
o[h]=m
sendNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,o)
end
function sendReinforceYanWu(a,b,c)
if not a:checkCanReinforceYanWu(b,true)then return end
if(b:isReinforceLimit())then
g.alertSuspend:showAlert(lang("hero_spirit_12"))
return
end
g.network:sendMsg("forge.reinforceYanWu",
function(d,e)
a:onReinforceYanWu(d,e,b,c)
end,
{b["id"]})
end
function onReinforceYanWu(a,b,c,d,e)
local f=g.databaseManager.yanWuInfoReader:getAdvanceCoin(d["templateId"],d.reinforce_level)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)
d:setReinforceLevel(d["reinforce_level"]+1)
local h={}
h["item"]=d
if e then e()end
sendNotification(g.noteConst.YANWU_REINFORCE_OK,h)
end
_B(_M,"resetAdvanceCostItems",208)
function getYanWuMaterialNum(a,b,c,d)
if not b then
return 0
end
if d then
a:resetAdvanceCostItems()
else
if not a._advance_cost_items then
a:resetAdvanceCostItems()
end
end
local e=a._advance_cost_items[b]
local f=g.itemFactory:getItemTypeByTid(b)
if g.itemConsts.ITEM_TYPE_NORMAL==f or g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT==f then
local h=g.mainData.bagData:getNumByTempId(b)
if not e then
e=h
end
a._advance_cost_items[b]=math.min(h,e)
return a._advance_cost_items[b]
end
local i=g.mainData.bagData:getItemByTempId(b)
if not i then
return 0
end
local j=0
for k,l in pairs(i)do
local m=l["progress_level"]
local n=l["reinforce_level"]
local o=l["dbItem"]["id"]
local p=true
if c and c["id"]==l["id"]then
p=false
end
if p then
local q=l["dbItem"]["if_exp"]
if 0==tonumber(q)then
local r=l:isReinforced()
local s=l:isProgressed()
if r or s then
p=false
end
end
end
if p then
j=j+1
end
end
if not e then
e=j
end
a._advance_cost_items[b]=math.min(e,j)
return a._advance_cost_items[b]
end
_B(_M,"getProgressMaxLevel",712,"getMaxLevel",711)
function checkCanReinforceYanWu(a,b,c)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_195,c)then return false end
local d=b["templateId"]
local e=b["reinforce_level"]
local f=g.databaseManager.yanWuInfoReader:getAdvanceCoin(d,e)
local h=g.databaseManager.yanWuInfoReader:getAdvanceItems(d,e)
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f,c)then return false end
for i,j in pairs(h)do
local k=a:getYanWuMaterialNum(j["id"],b,true)
if k<j["num"]then
if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j["id"]})end
return false
end
end
return true
end
function checkCanRefineYanWu(a,b,c)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_195,c)then return false end
if b:getProgressLevelMax()=="max"then
return false
end
local d=b["templateId"]
local e=b["progress_level"]-1
local f=g.databaseManager.yanWuInfoReader:getAdvanceProgressCoin(d,e)
local h=g.databaseManager.yanWuInfoReader:getAdvanceProgressItems(d,e)
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f,c)then return false end
for i,j in pairs(h)do
local k=a:getYanWuMaterialNum(j["id"],b,true)
if k<j["num"]then
if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j["id"]})end
return false
end
end
return true
end
function refineYanWu(a,b,c)
if not a:checkCanRefineYanWu(b,true)then return end
g.network:sendMsg("forge.progressYanWu",
function(d,e)
a:onRefineYanWu(d,b,c)
end,
{b["id"]})
end
function onRefineYanWu(a,b,c,d)
local e=c.progress_level+1
local f=e>c:getProgressLevelMax()
c:setProgressLevel(e)
if d then d(f)end
sendNotification(g.noteConst.YANWU_ADVANCED_OK,c)
end
function getBagYanWuSouls(a)
local b={}
for c,d in pairs(g.mainData.bagData.bagYanWuSoulMap)do
table.insert(b,d)
end
a:sortYanWuSoulBagData(b)
return b
end
function getEquipYanWuSouls(a,b)
local c={}
for d,e in pairs(g.mainData.heroFormationData:getAllYanWuSoul())do
if e.yanWu_id~=b then
table.insert(c,e)
end
end
a:sortYanWuSoulBagData(c)
return c
end
_B(_M,"sortYanWuSoulBagData",7515)
function checkYanWuSoulConflictType(a,b,c,d)
local e=b.yanwu_soul_slot_map
for f,g in pairs(e)do
if g.dbItem.soul_type==c.dbItem.soul_type and g.position~=d then
return true
end
end
return false
end
function addYanWuSoul(a,b,c,d,e)
if c and c:getYanWuSoulByPos(b)and g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
if a:checkYanWuSoulConflictType(c,d,b)then
g.alertSuspend:showAlert(lang("translate_3522"))
return
end
local f=c.id
local h=d.id
g.network:sendMsg("yanWu.addYanWuSoul",function(f,g)a:onAddYanWuSoul(f,g,e,b,c,d)end,{f,h,b})
end
function onAddYanWuSoul(a,b,c,d,e,f,h)
if b=="type_conflict"then
g.alertSuspend:showAlert(lang("translate_3523"))
return
end
if b=="ok"then
h:setYanWuIdAndSoulPos(f.id,e)
h:setYanWuFormationPosAndPos(f.formationPos,f.yanWuPos)
f:addYanWuSoul(h,e)
sendNotification(g.noteConst.YANWU_SOUL_SELECTED,{op="add",pos=e})
if d then d()end
FormationTipUtil:showFcTip()
end
end
function transferYanWuSoul(a,b,c,d,e)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
if a:checkYanWuSoulConflictType(c,d,b)then
g.alertSuspend:showAlert(lang("translate_3522"))
return
end
local f=d:getYanWuInfo().id
local h=c.id
local i=d.position
local j=b
g.network:sendMsg("yanWu.transferYanWuSoul",function(f,g)a:onTransferYanWuSoul(f,g,e,b,c,d)end,{f,h,i,j})
end
function onTransferYanWuSoul(a,b,c,d,e,f,h)
if b=="type_conflict"then
g.alertSuspend:showAlert(lang("translate_3523"))
return
end
if b=="ok"then
local i=h:getYanWuInfo()
i:removeYanWuSoulByPos(h.position)
h:setYanWuIdAndSoulPos(f.id,e)
h:setYanWuFormationPosAndPos(f.formationPos,f.yanWuPos)
f:addYanWuSoul(h,e)
sendNotification(g.noteConst.YANWU_SOUL_SELECTED,{op="transfer",pos=e})
if d then d()end
FormationTipUtil:showFcTip()
end
end
function removeYanWuSoul(a,b,c,d)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then return end
g.network:sendMsg("yanWu.removeYanWuSoul",function(e,f)a:onRemoveYanWuSoul(e,f,b,c,d)end,{c.id,b.position})
end
function onRemoveYanWuSoul(a,b,c,d,e,f)
if b=="ok"then
local h=d:getYanWuInfo()
h:removeYanWuSoulByPos(d.position)
if f then f()end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.YANWU_SOUL_SELECTED,{op="remove",pos=d.position})
end
end
function checkYanWuSoulRed(a,b)
for c=1,4 do
if b:checkRedByPos(c)then
return true
end
end
return false
end end)
_R("game/modules/heroYanWu/YanWuSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
YanWuProxy=_RM"heroYanWu.YanWuProxy"
YanWuItemIcon=_RS"itemIcon.YanWuItemIcon"
formationPos=nil
yanWuPos=nil
callback_close=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(468,140))
a.proxy=YanWuProxy:ins()
a.formationPos=a.proxy.yanWuSelectPanel_formationPos
a.yanWuPos=a.proxy.yanWuSelectPanel_yanWuPos
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_heroFormation_yanwuChooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.itemName=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.lb_quality=b:getUIByName("Label_progress")
a.label_hero=b:getUIByName("Label_hero")
a.image_frame=b:getUIByName("Image_frame")
a.image_bg=b:getUIByName("Image_bg")
a.label_des=b:getUIByName("Label_union")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
b:getUIByName("Image_frame"):setTouchEnabled(true)
end
_B(_M,"createEventTable",4196,"createTabSound",1319,"onTouchIcon",2)
function addItemHandler(a)
if a.proxy:isEquiped(a.item.dbItem.base_yanwuid,a.formationPos,a.yanWuPos)then
g.alertSuspend:showAlert(lang("translate_3414"))
return
end
if(a.item["formationPos"]==nil)then
a.proxy:sendAddYanWu(a.formationPos,a.yanWuPos,a.item)
else
a.proxy:sendTransferYanWu(a.item["formationPos"],a.formationPos,a.item["yanWuPos"],a.yanWuPos)
end
end
function setData(a,b)
if not b then
return
end
a.item=b
a.itemName:setText(b["dbItem"]["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a.label_level:setText("LV."..b["reinforce_level"])
a.lb_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_quality:setText(string.format(lang("translate_3415"),b.dbItem.color,b.progress_level))
a.label_des:setText(" ")
local c=b:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
if(a.item["formationPos"])then
a.button_equip:setTitleText(lang("hero_spirit_14"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("hero_spirit_15"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
a:addAttr(a.item["attrMap"])
a:addIcon()
end
function addIcon(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=YanWuItemIcon:new()
c:setItemInfo(a.item,120)
a._itemIcon=c
a.image_frame:addChild(c)
end
_B(_M,"addAttr",3627)
function createAttribute(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.image_bg:getSize())
for c,d in ipairs(b)do
if c<=4 then
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(180,a.image_bg:getSize().height-30*c))
a._attrPanel:addChild(e)
end
end
a._attrPanel:setScale(0.7)
a.image_bg:addChild(a._attrPanel)
end
_B(_M,"createLabel",7577,"dispose",1547,"createInstance",239) end)
_R("game/modules/heroYanWu/YanWuSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
YanWuSelectItem=_RM"heroYanWu.YanWuSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
SpiritUtil=_RM"heroSpirit.SpiritUtil"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.yanWuPos=c["yanWuPos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
YanWuProxy:ins().yanWuSelectPanel_formationPos=a.formationPos
YanWuProxy:ins().yanWuSelectPanel_yanWuPos=a.yanWuPos
a.cellClass=YanWuSelectItem
a.cellHeight=140
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
function regNote(a)
regNotification(g.noteConst.HERO_ADD_YANWU_OK,a.close,a)
regNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.HERO_ADD_YANWU_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_armChoose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),a.cellClass,a.cellHeight,ArmSelectTitleItem,titleCellHeight,0,2,468)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getItems())
end
_B(_M,"cellCreater",5439,"getBagItems",4502,"getItems",7848,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.yanWuSelectPanel end end)
_R("game/modules/heroYanWu/component/AdvancedCostCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TemplateItem=_RS"item.TemplateItem"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
_B(_M,"createInstance",239,"_createItemIcon",6953)
function setData(a,b,c)
a._id=b.id
a._needNum=b.num
a._item=TemplateItem:new()
a._advanceItem=b.item
a._item:initData(a._id)
local d=YanWuProxy:ins():getYanWuMaterialNum(a._id,a._advanceItem,true)
a:_createItemIcon(b.id,b.num)
local e=ccc3(g.qualityColourConst.getColourByQualityId(a._item.dbItem.quality))
a._nameLbl:setColor(e)
a._nameLbl:setPosition(ccp(a._icon:getSize().width+10,a._icon:getSize().height-25))
a._nameLbl:setText(a._item.dbItem.name)
a._numLbl:setText(d)
local f=a._nameLbl:getPositionX()
a._numLbl:setPositionX(f)
a._needNumLbl:setText(string.format("/%d",a._needNum))
a._needNumLbl:setPositionX(f+a._numLbl:getSize().width)
local h=ccc3(0xce,0xba,0xad)
if d<a._needNum then
h=ccc3(0xfe,0x1a,0x0e)
end
a._numLbl:setColor(h)
end
_B(_M,"ctor",8188,"getIcon",53,"_clearItem",3584,"dispose",967) end)
_R("game/modules/heroYanWu/component/YanWuAttCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",1680)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_yanwuAtt_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_att_name")
g.util.addLabelStroke(a.label_att_name,ccc3(0x42,0x1f,0x1b))
a.label_at_num=a._panel:getUIByName("Label_att_num")
a.label_add_att=a._panel:getUIByName("Label_add_att")
a:addNoter()
end
_B(_M,"addNoter",1425,"removeNoter",839,"onPlay",4132,"setData",3007,"updateCell",7499,"playAction",2126,"stopLabelAction",2576) end)
_R("game/modules/heroYanWu/component/YanWuAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4916,"_getColor",4515,"_getGiftNum",713,"_creatLabelName",4894,"_creatLabelDes",6129)
function _initGift(a,b,c,d)
a._container:removeAllChildrenWithCleanup(true)
local e=#b
local f=0
local h=150
for i=e,1,-1 do
local j=b[i]
local k=j.pro_level
local l=j.color
local m=j.gift_id
local n=j.quality
local o=false
local p=b.item.dbItem.quality_gift[c]
if type(p)=="table"then
for q,r in ipairs(p)do
o=o or(r==m)
end
else
o=p==m
end
local s,t=a:_getColor(o)
local u=g.databaseManager.herogiftReader:getRowById(m)
local v=a:_creatLabelName(t,u["name"])
a._container:addChild(v)
local w=nil
if(u["special_gift"]==1)then
w=ImageView:create()
w:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(w)
w:setAnchorPoint(ccp(0,1))
end
local x=u.des or lang("heroFormation_2")
local y=string.format("<tp=1,c=%s,fs=22,>%s@|",s,x)
if n<d or(n<=d and k<=c)then
y=y
else
y=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_3438").."@|",l,k)..y
end
y="<>"..y
local z=a:_creatLabelDes(y)
a._container:addChild(z)
f=f+z:getTextHeight()+7
v:setPosition(ccp(25,f))
z:setPosition(ccp(h-15,f))
if(w)then
w:setPosition(ccp(-7,f+5))
end
end
f=f+3
local A=0
a:setSize(CCSize(a.panel:getSize().width,f+A))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroYanWu/component/YanWuDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_Tips_yanwuStrengthCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c,d,e,f,h,i,j)
if b==nil then return end
if e then
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,e))
end
local k=0
for l,m in ipairs(b)do
if m[1]~=0 then
k=k+1
end
end
local n=k+1
local o=0
g.util.dump(i,"gift_datagift_datagift_data")
if i and i[h]then
if(type(i[h])=="table")then
for p=#(i[h]),1,-1 do
if i[h][p]~=0 then
local q=g.databaseManager.herogiftReader:getRowById(i[h][p])
local r=a:createLabel(q.des,nil,false,false,true)
o=o+r.num
r:setPosition(ccp(30,_labelHeight*(o-1*r.num)+5+a._noteHeight))
a:addChild(r)
end
end
else
if i[h]~=0 then
local s=g.databaseManager.herogiftReader:getRowById(i[h])
local t=a:createLabel(s.des,nil,false,false,true)
o=o+t.num
t:setPosition(ccp(30,_labelHeight*(o-1*t.num)+5+a._noteHeight))
a:addChild(t)
end
end
end
n=n+o
for u=#b,1,-1 do
local v=b[u][1]
if v~=0 then
o=o+1
local w=b[u][2]
local x=a:createLabel(v,w)
x:setPosition(ccp(30,_labelHeight*(o-1)+5+a._noteHeight))
a:addChild(x)
end
end
if f then
local y=a:createLabel(c,d,true)
y:setPosition(ccp(30,_labelHeight*(n-1)+5+a._noteHeight))
a:addChild(y)
end
if h then
local z=a:createLabel(c,d,false,h,nil,j)
z:setPosition(ccp(30,_labelHeight*(n-1)+5+a._noteHeight))
a:addChild(z)
end
local A=n*_labelHeight+_titleHeight+a._noteHeight
a.panel_title:setPositionY(_labelHeight*n+5+a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,A))
a:setSize(CCSizeMake(a.panel:getSize().width,A))
end
_B(_M,"setSuitData",8298,"createSuitNameLabel",6956,"createSuitLabel",7908)
function createLabel(a,b,c,d,e,f,h)
local i=1
local j=CCLabelTTF:create("","",22)
j:setColor(ccc3(0xce,0xba,0xad))
j:ignoreAnchorPointForPosition(false)
j:setAnchorPoint(ccp(0,0))
j:setPositionX(0)
j:setHorizontalAlignment(kCCTextAlignmentLeft)
j:setVerticalAlignment(kCCTextAlignmentCenter)
local k=CCLabelTTF:create("","",22)
k:setColor(ccc3(0xFF,0xFF,0xFF))
k:ignoreAnchorPointForPosition(false)
k:setAnchorPoint(ccp(0,0))
k:setPositionX(0)
k:setHorizontalAlignment(kCCTextAlignmentLeft)
k:setVerticalAlignment(kCCTextAlignmentCenter)
if d then
j:setString(b)
k:setString(c)
elseif e then
j:setString(b)
k:setString(c)
k:setColor(ccc3(g.qualityColourConst.getColourByQualityId(h)))
elseif f then
j:setString(b)
local l=j:getContentSize().width
local m=400
i=math.ceil(l/m)
j:setDimensions(CCSizeMake(m,_labelHeight*i))
k:setVisible(false)
else
j:setString(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
k:setString(g.databaseManager.affixReader:getShowValue(b,c))
end
local n=Layout:create()
n:setSize(CCSizeMake(200,30))
n.num=i
if f then
n:setSize(CCSizeMake(j:getDimensions().width,j:getDimensions().height))
n.num=i
end
n:addNode(j)
k:setPositionX(140)
n:addNode(k)
return n
end end)
_A("game/modules/heroYanWu/component/YanWuDetailInfo","game/modules/heroSoulJade/component/SoulStoneDetailInfo")
_R("game/modules/heroYanWu/component/YanWuInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
item=nil
YanWuAttrItemGift=_RM"heroYanWu.component.YanWuAttrItemGift"
YanWuDetailCell=_RM"heroYanWu.component.YanWuDetailCell"
YanWuDetailInfo=_RM"heroYanWu.component.YanWuDetailInfo"
FormationProxy=_RM"formation.FormationProxy"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
is_other_view=nil
_B(_M,"ctor",152,"initLayout",3971,"dispose",1402,"setItem",1242,"update",706,"removeItem",1305,"addItem",2528)
function updateListView(a)
a._baseCell=YanWuDetailCell:new()
local b=string.format("%s:",lang("hero_spirit_1"))
local c=nil
if(a.is_other_view)then
c=string.format("%s/%s",a.item.reinforce_level,a.item.dbItem.progress_limit or 999)
else
c=string.format("%s/%s",a.item.reinforce_level,a.item.dbItem.progress_limit)
end
a._baseCell:setData(a.item["attrMap"],b,c,nil,true)
a.listView:pushBackCustomItem(a._baseCell)
local d=YanWuDetailCell:new()
local e=a.item.dbItem.color..a.item.progress_level..lang("arm_26")
local f={}
for h,i in ipairs(a.item["progressAttrMap"])do
if i[2]~=0 then
table.insert(f,i)
end
end
d:setData(f,lang("quality"),e,"public_word_shengpinshuxing",false,a.item.progress_level,nil,a.item.dbItem.quality)
a.listView:pushBackCustomItem(d)
local j=YanWuAttrItemGift:new()
local k=g.databaseManager.yanWuInfoReader:getSameTypeAllGiftIds(a.item.dbItem.id)
k.item=a.item
j:_initGift(k,a.item.progress_level,a.item.dbItem.quality)
a.listView:pushBackCustomItem(j)
local l=YanWuDetailCell:new()
l:setSuitData("public_word_liansuoshuxing",a.item)
a.listView:pushBackCustomItem(l)
a._infoCell=YanWuDetailInfo:new()
a._infoCell:setData(a.item.dbItem.des or"")
a.listView:pushBackCustomItem(a._infoCell)
end end)
_R("game/modules/heroYanWu/component/YanWuItemBigIcon",function(...) module(...,_SU"BaseUI",_PS)
TemplateItem=_RS"item.TemplateItem"
UIEffectUtil=_RU"UIEffectUtil"
PetArmatureView=_RM"pet.component.PetArmatureView"
_B(_M,"createInstance",199,"ctor",1532,"setTemplateId",2780)
function setItemInfo(a,b)
a.itemInfo=b
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_PET or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
a.pet_view=PetArmatureView:new()
a:addChild(a.pet_view)
if(a.itemInfo["dbItem"]["lh_id"])then
a.pet_view:addLihui(a.itemInfo["dbItem"]["lh_id"])
else
a.pet_view:addArmature(a.itemInfo["dbItem"]["motion_id"])
end
a.pet_view:setPosition(ccp(0,-130))
return
end
local c=0.9
a:addDarkGoldArmEffectDownDown()
a:addTreasureEffectDown()
a:addAwakeEffectDown()
a:addBrochureEffectDown()
a:addGoldArmEffectDown()
if a.icon==nil then
a.icon=ImageView:create()
a.icon:loadTexture(a.itemInfo.large_pic)
a:addChild(a.icon)
a.icon:setScale(c)
end
if b.dbItem.offset and#b.dbItem.offset>0 then
a.icon:setPosition(ccp(b.dbItem.offset[1],b.dbItem.offset[2]))
end
a:setSize(a.icon:getSize())
if b.dbItem.effect_name or b.dbItem.big_effect_name then
if a.effectSprite==nil then
if b.dbItem.big_effect_name then
a:addEffect(b.dbItem.big_effect_name,a:getEffectPath())
else
a:addEffect(b.dbItem.effect_name,a:getEffectPath())
end
a.effectSprite:setPositionX(a.effectSprite:getPositionX()+5)
a.effectSprite:setScale(c)
if b.dbItem.offset and#b.dbItem.offset>0 then
a.effectSprite:setPosition(ccp(b.dbItem.offset[1],b.dbItem.offset[2]))
end
end
end
a:addBrochureEffect()
a:addTreasureEffectUp()
a:addBrochureEffectUp()
a:addAwakeEffectUp()
a:addGoldArmEffectUp()
end
function getEffectPath(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
return"arms/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
return"treasure/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
return"awake/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then
return"spirit/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_FRAGMENT then
return"godArm/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
return"Brochure/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_YANWU then
return"common/"
end
end
_B(_M,"addEffect",6092,"addTreasureEffectDown",7284,"addAwakeEffectDown",8013,"addAwakeEffectUp",7801,"addBrochureEffectDown",7297,"addDarkGoldArmEffectDownDown",7296,"addGoldArmEffectDown",7570,"addBrochureEffect",6800,"addBrochureEffectUp",7298,"addGoldArmEffectUp",7571,"addTreasureEffectUp",7285,"playFloat",7470,"dispose",6721) end)
_R("game/modules/heroYanWu/component/YanWuPrePanel",function(...) module(...,_SU"BasePanel",_PS)
YanWuInfoUIAdapter=_RM"heroYanWu.component.YanWuInfoUIAdapter"
YanWuStrengthUIAdapter=_RM"heroYanWu.component.YanWuStrengthUIAdapter"
YanWuRefineUIAdapter=_RM"heroYanWu.component.YanWuRefineUIAdapter"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
CircularQueue=require("lib.CircularQueue")
YanWuProxy=_RM"heroYanWu.YanWuProxy"
FormationUtil=_RM"heroFormation.FormationUtil"
YanWuItemBigIcon=_RM"heroYanWu.component.YanWuItemBigIcon"
HeroConst=_RC"HeroConst"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
PAGE_INFO=1
PAGE_STRENGTH=2
PAGE_REFINE=3
page=nil
TYPE_DEFAULT=0
TYPE_FORMATION=1
type=nil
adapterMap={}
adapterMap[PAGE_INFO]=YanWuInfoUIAdapter
adapterMap[PAGE_STRENGTH]=YanWuStrengthUIAdapter
adapterMap[PAGE_REFINE]=YanWuRefineUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={}
resourcesUIMap[PAGE_STRENGTH]={}
resourcesUIMap[PAGE_REFINE]={}
currentAdapterClass=nil
adapterInsMap=nil
itemList=nil
item_index=nil
is_can_operate=nil
is_item_levelUp=nil
function upToTopLayer(a)
if a.uiAdapter and a.uiAdapter.upToTopLayer then
a.uiAdapter:upToTopLayer()
end
super.upToTopLayer(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._resourcesUI=nil
a.adapterInsMap={}
a.item=c["item"]
a.page=c["page"]or PAGE_INFO
a.type=c["type"]or TYPE_DEFAULT
a.is_other_view=c["is_other_view"]or false
a.is_item_levelUp=false
a.proxy=YanWuProxy:ins()
g.assetManager:loadRes("common/baowujinglian_ui_1")
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
a:dataReady()
end
_B(_M,"dataReady",3036)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_yanwu_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.label_owner=a.panel:getUIByName("Label_owner")
a.label_type=a.panel:getUIByName("Label_type")
g.util.addLabelStrokeHex(a.label_type,"000000")
a.image_typeBg=a.panel:getUIByName("Image_typeBg")
a.image_typeBg:setVisible(false)
a.label_grade=a.panel:getUIByName("Label_gradeNum")
a.label_grade:setVisible(false)
a.panel_cover_tab=a.panel:getUIByName("Panel_cover_tab")
a.panel_cover_tab:setVisible(false)
a.button_change=a.panel:getUIByName("Button_change")
a.button_discharge=a.panel:getUIByName("Button_discharge")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.image_red=a.panel:getUIByName("Image_red")
a.image_left=a.panel:getUIByName("Image_left")
a.image_left:setVisible(false)
a.image_right=a.panel:getUIByName("Image_right")
a.image_right:setVisible(false)
a:initItemList()
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
local b=a.panel:getUIByName("Button_label3")
a._refineRedPoint=a:_creatRedPoint(b)
end
function initItemList(a)
if(a.type==TYPE_FORMATION)then
a.itemList=g.mainData.heroFormationData:getAllYanWu()
for b,c in ipairs(a.itemList)do
if(a.item==c)then
a.item_index=b
break
end
end
a.queue=CircularQueue:new()
a.queue:init(a.itemList,a.item)
end
if(a.itemList==nil)then
a.image_left:setVisible(false)
a.image_right:setVisible(false)
end
end
_B(_M,"createTabSound",5607)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Button_change"]=function()a:onButtonChange()end
b["Button_discharge"]=function()a:onButtonDischarge()end
b["Image_left"]=function()a:leftHandler()end
b["Image_right"]=function()a:rightHandler()end
return b
end
function addNoter(a)
regNotification(g.noteConst.HERO_ADD_YANWU_OK,a.closeHandler,a)
regNotification(g.noteConst.HERO_REMOVE_YANWU_OK,a.closeHandler,a)
regNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a.closeHandler,a)
regNotification(g.noteConst.YANWU_REINFORCE_OK,a.onReinforceOk,a)
end
_B(_M,"onReinforceOk",122)
function removeNoter(a)
removeNotification(g.noteConst.HERO_ADD_YANWU_OK,a)
removeNotification(g.noteConst.HERO_REMOVE_YANWU_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a)
removeNotification(g.noteConst.YANWU_REINFORCE_OK,a)
end
_B(_M,"closeHandler",143)
function leftHandler(a)
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["pre"]
a:changeItem()
end
end
function rightHandler(a)
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["next"]
a:changeItem()
end
end
function toRedSetItem(a)
a:setItem()
if(a.uiAdapter)then
a.uiAdapter:update(a.item)
end
end
function changeItem(a)
local b=nil
if(a.item)then
b=a.item.formationPos
end
a.item=a.queue.currentItem["value"]
if(a.item.formationPos~=b)then
local c=a.item:getHeroInfo()
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3513"),c:getName()))
end
end
a:setItem()
if(a.currentAdapterPage==PAGE_REFINE and a.item["dbItem"]["if_progress"]==0)then
a:showUIAdapter(PAGE_INFO)
a:addResourceUI(PAGE_INFO)
a.tabButtons:setDefaultSelect(a.btnList[1])
else
if(a.uiAdapter)then
a.uiAdapter:update(a.item)
end
end
a:setTabBtnListVisible()
end
function onButtonChange(a)
if(a.type==TYPE_FORMATION)then
local b=a.item:getHeroInfo()
if b then
local c,d=FormationUtil:getToFitYanWu(a.item["formationPos"],a.item["yanWuPos"])
if(#c>0 or#d)then
local e={}
e["formationPos"]=a.item["formationPos"]
e["yanWuPos"]=a.item["yanWuPos"]
e["bagItems"]=c
e["heroItems"]=d
g.moduleManager.open(g.panelNameConst.yanWuSelectPanel,e)
a:closeHandler()
else
g.alertSuspend:showAlert(lang("translate_3413"))
end
end
end
end
function onButtonDischarge(a)
if(a.type==TYPE_FORMATION)then
a.proxy:sendRemoveYanWu(a.item["formationPos"],a.item["yanWuPos"])
end
end
_B(_M,"showUIAdapter",5126)
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
c.is_other_view=a.is_other_view
c:setItem(a.item)
c.yanWuMainPanel=a
else
c:update(a.item)
end
c.panel:setVisible(true)
return c
end
function setItem(a)
local b=a.item.dbItem
a.label_name:setText(b["name"])
local c=ccc3(g.qualityColourConst.getColourByQualityId(b["quality"]))
a.label_name:setColor(c)
a.image_red:setVisible(false)
a.button_change:setVisible(false)
a.button_discharge:setVisible(false)
a.label_owner:setText("")
a:addYanWuBg()
end
function addYanWuBg(a)
a:clearYanWuBg()
a.yanWuBg=YanWuItemBigIcon:new()
a.yanWuBg:setItemInfo(a.item)
a.panel_icon:addChild(a.yanWuBg,1)
a.yanWuBg:playFloat()
end
function clearYanWuBg(a)
if a.yanWuBg then
a.yanWuBg:dispose()
a.yanWuBg:removeFromParentAndCleanup(true)
a.yanWuBg=nil
end
end
function setPage(a)a:initTabButtons(a.page)a:showUIAdapter(a.page)end
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_label1")
local d=a.panel:getUIByName("Button_label2")
d:setVisible(false)
local e=a.panel:getUIByName("Button_label3")
e:setVisible(false)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local f={c}
a.btnList=f
local g={}
g[c]=function()a:_tabBtnsHandler(1)end
a.tabButtons:setButtons(g)
a.tabButtons:setDefaultSelect(f[b])
a.tabButtons:setBtnList(f)
a:setTabBtnListVisible()
end
function _checkRedPoint(a)
if a._refineRedPoint then
a._refineRedPoint:setVisible(a.proxy:checkCanRefineYanWu(a.item,false))
end
end
_B(_M,"_tabBtnsHandler",1503)
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b={}
if(a.type==TYPE_DEFAULT)then
end
if(a.is_other_view)then
b[PAGE_STRENGTH]=true
b[PAGE_REFINE]=true
end
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
_B(_M,"addResourceUI",4650)
function getName(a)return g.panelNameConst.yanWuPrePanel end
function clear(a)
g.assetManager:removeRes("common/baowujinglian_ui_1")
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
if(a.is_item_levelUp)then
sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)
end
a:removeNoter()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a.currentAdapterClass=nil
a.uiAdapter=nil
for b,c in pairs(a.adapterInsMap)do
c:dispose()
end
a.adapterInsMap=nil
end
function playAdvanceEffect(a,b,c)
local d=function()
if b then
b(c)
end
end
a:createArmature("wujiangshengji_shengji_up",a.panel_icon,ccp(0,-140),2,d)
a:createArmature("wujiangshengji_shengji_down",a.panel_icon,ccp(0,-110),0)
end
function playAdvanceSucessEffect(a,b,c,d,e,f)
if a._effect_util then
local g=function()
if d then
d(e)
end
a:_checkRedPoint()
end
a._effect_util:playSucessEffect("shengji",b,c,g,f)
end
end
_B(_M,"createArmature",7279,"_creatRedPoint",5973) end)
_R("game/modules/heroYanWu/component/YanWuProgressOkPanel",function(...) YanWuProxy=_RM"heroYanWu.YanWuProxy"
module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)
a.before_item=b.before_item
a.after_item=b.after_item
a._proxy=YanWuProxy:ins()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_yanwu_toRed_success")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
a.label_dengji=a.panel:getUIByName("Label_dengji")
a.label_lv_before=a.panel:getUIByName("Label_lvBefore")
a.label_lv_after=a.panel:getUIByName("Label_lvTored")
a.label_lv_before:setVisible(false)
a.label_lv_after:setVisible(false)
a.label_dengji:setVisible(false)
a.label_dengji:setText(lang("ui_582"))
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
end
function updateValue(a)
local b=a.before_item.dbItem.quality_affix[a.before_item.progress_level]
local c=a.before_item.dbItem.quality_affix_num[a.before_item.progress_level]
local d=a.after_item.dbItem.quality_affix[a.after_item.progress_level]
local e=a.after_item.dbItem.quality_affix_num[a.after_item.progress_level]
if type(b)=="table"then
b=a.before_item.dbItem.quality_affix[a.before_item.progress_level][1]
c=a.before_item.dbItem.quality_affix_num[a.before_item.progress_level][1]
else
b=a.before_item.dbItem.quality_affix[a.before_item.progress_level]
c=a.before_item.dbItem.quality_affix_num[a.before_item.progress_level]
end
if type(d)=="table"then
d=a.after_item.dbItem.quality_affix[a.after_item.progress_level][1]
e=a.after_item.dbItem.quality_affix_num[a.after_item.progress_level][1]
else
d=a.after_item.dbItem.quality_affix[a.after_item.progress_level]
e=a.after_item.dbItem.quality_affix_num[a.after_item.progress_level]
end
g.util.dump(b,"be_quality_affix_keybe_quality_affix_key")
g.util.dump(d,"af_quality_affix_keyaf_quality_affix_key")
if b and b~=0 and b~=109 and b~=114 and b~=115 and b~=111
and d~=0 and d~=109 and d~=114 and d~=115 and d~=111
then
local f=g.databaseManager.affixReader:getName(b)
local h=c/10000*100
local i=e/10000*100
a.label_lv_before:setText(f.."+"..h.."%")
a.label_lv_after:setText(f.."+"..i.."%")
else
a.label_dengji.no=true
a.label_lv_before.no=true
a.label_lv_after.no=true
end
a.labelName1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.before_item.dbItem.quality)))
a.labelName2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.after_item.dbItem.quality)))
a.labelName1:setText(string.format(lang("translate_3437"),a.before_item.dbItem.name,a.before_item.dbItem.color,a.before_item.progress_level))
a.labelName2:setText(string.format(lang("translate_3437"),a.after_item.dbItem.name,a.after_item.dbItem.color,a.after_item.progress_level))
a.label_unlock:setText("")
a.label_des:setText("")
local j={109,114,115,111}
a.attr_add={}
for k=1,4 do
local l=a[string.format("label_attrName%s",k)]
local m=a[string.format("label_attrBefore%s",k)]
local n=a[string.format("label_attrAfter%s",k)]
local o=a[string.format("label_num%s",k)]
local p=j[k]
local q=g.databaseManager.affixReader:getName(p)
local r=nil
local s=nil
for t,u in ipairs(a.before_item.attrMap)do
local v=u[1]
local w=u[2]
if p==v then
r=w
break
end
end
for x,y in ipairs(a.before_item.progressAttrMap)do
local z=y[1]
local A=y[2]
if p==z then
r=r+A
break
end
end
for B,C in ipairs(a.after_item.progressAttrMap)do
local D=C[1]
local E=C[2]
if p==D then
s=E
break
end
end
local F=a:_calculateAttrBase(p,a.after_item)
l:setText(q)
m:setText(r)
n:setText(F)
o:setText(0)
a.attr_add[k]=F-r
end
end
_B(_M,"_calculateAttrBase",5084,"_creatImage",4697,"addArmatureFirst",6616,"addArmature",2,"clear",3300)
function playAction(a)
UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)
UIEffectUtil:playFadeIn(a.image_shadow,122,125)
if(a.haveGift)then
UIEffectUtil:playFadeIn(a.image_bg_des,316,321)
UIEffectUtil:playFadeIn(a.label_unlock,316,321)
local b=function()
a._dialogLbl:setText(a.des)
end
UIEffectUtil:delayDoCallback(a.label_des,321,b)
end
UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)
UIEffectUtil:playFadeIn(a.labelName1,160,166)
UIEffectUtil:playFadeIn(a.labelName2,160,166)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,175,182,-40,nil,function()AudioEngine.playEffectByID(413)end)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr2,180,187,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr3,185,192,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,190,197,-40)
a.panel_add:setVisible(false)
local c,d=a.panel_add:getPosition()
a.panel_add:setPosition(ccp(c,d-40))
if a.attr_add then
local e=function()
a.panel_add:setVisible(true)
if not a.label_dengji.no then
a.label_dengji:setVisible(true)
end
if not a.label_lv_before.no then
a.label_lv_before:setVisible(true)
end
if not a.label_lv_after.no then
a.label_lv_after:setVisible(true)
end
end
local f=CCArray:create()
f:addObject(CCDelayTime:create(206/60))
f:addObject(CCCallFunc:create(e))
f:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))
f:addObject(CCMoveBy:create(5/60,ccp(0,-22)))
f:addObject(CCMoveBy:create(3/60,ccp(0,7)))
f:addObject(CCCallFunc:create(function()a:playLabelRoll()end))
a.panel_add:runAction(CCSequence:create(f))
end
UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel:getParent(),2,1,2/60,1,nil)end)
end
_B(_M,"close",2268)
function getName(a)return g.panelNameConst.yanWuProgressOkPanel end end)
_R("game/modules/heroYanWu/component/YanWuRefineUIAdapter",function(...) module(...,seeall"lib.Class",_PS)YanWuProxy=_RM"heroYanWu.YanWuProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"YanWuAttCell=_RM"heroYanWu.component.YanWuAttCell"AdvancedCostCell=_RM"heroYanWu.component.AdvancedCostCell"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"
_B(_M,"update",706,"setItem",1234)
function _refreshLayout(a)local b=a._item.progress_level local c=a._proxy:getProgressMaxLevel(a._item)local d=a.panel:getUIByName"Image_point"local e=a.panel:getUIByName"Button_advance"d:setVisible(true)if type(c)=="string"then a._lvLbl:setText(lang"translate_3435")e:setVisible(false)else a._lvLbl:setText(string.format("%d/%d",b,c))e:setVisible(true)end local f=false if type(c)=="string"or b>=c then d:setVisible(false)a._nextLvLbl:setText""a._strengthLvLimitLbl:setText""f=true else a._strengthLvLimitLbl:setText""a._nextLvLbl:setText(string.format("%d/%d",b+1,c))end a:setAttr(f)a:setCost(type(c)=="string")end
function setCost(a,b)b=b or false a.panel:getUIByName"Label_levelMax":setVisible(false)local c=a.panel:getUIByName"Panel_cost"c:setVisible(false)if b then a._itemListView:resetData{}else local d=a._item.templateId local e=a._item.progress_level-1 local f=g.databaseManager.yanWuInfoReader:getAdvanceProgressCoin(d,e)local h=a.panel:getUIByName"Label_cost"h:setText(f)local i=g.databaseManager.yanWuInfoReader:getAdvanceProgressItems(d,e)h={}for j,k in ipairs(i)do h[j]={id=k.id,num=k.num,item=a._item}end a._itemListView:resetData(h)end end
function setAttr(a,b)a:removeAllItems()local c={}if a._item.progressAttrMap then for d,e in ipairs(a._item.progressAttrMap)do if e[1]~=0 then local f={}f.att_name=e[1]f.att_num=g.databaseManager.affixReader:getShowValue(e[1],e[2])local h=e[3]if h and(not b)then local i=h-e[2]f.add_value=g.databaseManager.affixReader:getShowValue(e[1],i)end local j=YanWuAttCell:new()j:setData(f)a._listView:pushBackCustomItem(j)end end end if not next(a._item.dbItem.quality_gift)then return end local k=a._item.progress_level local l=k+1 local m=a._item.dbItem.quality_gift[k]local n=a._item.dbItem.quality_gift[l]local o=false if type(m)=="table"then for p,q in ipairs(m)do o=true end else if m~=0 then o=true end end local r=a:createLabel(true,o and lang"translate_3416"or lang"translate_3436")a._listView:pushBackCustomItem(r)if type(m)=="table"then for s,t in ipairs(m)do if t~=0 then local u=g.databaseManager.herogiftReader:getRowById(t).des local v=a:createLabel(false,u)a._listView:pushBackCustomItem(v)end end else if m~=0 then local w=g.databaseManager.herogiftReader:getRowById(m).des local x=a:createLabel(false,w)a._listView:pushBackCustomItem(x)end end if(not n)or n==0 then return end local y=a:createLabel(true,lang"translate_3417")a._listView:pushBackCustomItem(y)if type(n)=="table"then for z,A in ipairs(n)do if A~=0 then local B=g.databaseManager.herogiftReader:getRowById(A).des local C=a:createLabel(false,B)a._listView:pushBackCustomItem(C)end end else if n~=0 then local D=g.databaseManager.herogiftReader:getRowById(n).des local E=a:createLabel(false,D)a._listView:pushBackCustomItem(E)end end end
function createLabel(a,b,c)local d=CCLabelTTF:create(c,"",22)d:setColor(ccc3(0xce,0xba,0xad))d:ignoreAnchorPointForPosition(false)d:setAnchorPoint(ccp(0,0))d:setPositionX(0)d:setHorizontalAlignment(kCCTextAlignmentLeft)local e=d:getContentSize().width local f=400 local g=math.ceil(e/f)if b then d:setDimensions(CCSizeMake(f,30))else d:setDimensions(CCSizeMake(f,30*g))d:setPositionX(30)end local h=Layout:create()h:setSize(CCSizeMake(d:getDimensions().width,d:getDimensions().height))h:addNode(d)return h end
_B(_M,"addNoter",1429,"removeNoter",841,"ctor",3025,"bagUpdate",36)
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_yanwu_refine"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._lvLbl_name=a.panel:getUIByName"Label_level_name"a._lvLbl_name:setText(lang"ui_4017")a._lvLbl=a.panel:getUIByName"Label_level"a._nextLvLbl=a.panel:getUIByName"Label_next_level"a._strengthLvLimitLbl=a.panel:getUIByName"Label_levelLimit"a._listView=a.panel:getUIByName"ListView_att"a._itemListView=ListViewWithBaseCellAdapter:new()a._itemListView:regUI(a.panel:getUIByName"ListView_item",AdvancedCostCell,215)local b=a.panel:getUIByName"Button_advance"b:setTitleText(lang"ui_4015")b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end
function _lvUpHandler(a)local b=clone(a._item)local c=function(c)a:_refreshLayout()FormationTipUtil:showFcTip()AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)g.loadingManager:hideBlankLoading()if c then local d={before_item=b,after_item=a._item}g.moduleManager.open(g.panelNameConst.yanWuProgressOkPanel,d)end end a._proxy:refineYanWu(a._item,c)end
_B(_M,"getShowAttrData",36,"createEventTable",2443,"createTabSound",1816,"dispose",4337,"upToTopLayer",132,"removeAllItems",1300,"playAdvanceCostFlyEffect",1860,"playUpRankEffect",1514) end)
_R("game/modules/heroYanWu/component/YanWuSoulAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=24 _titleHeight=40
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_tips_yanwu_soul_cell")
a.panel_title=a.panel:getUIByName("Panel_title")
a:addChild(a.panel)
end
_B(_M,"setData",7661)
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xce,0xba,0xad))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xFF,0xFF,0xFF))
e:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(150)
f:addChild(e)
return f
end end)
_R("game/modules/heroYanWu/component/YanWuSoulChangePanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
_B(_M,"dispose",965,"ctor",5527)
function dataReady(a)a:initLayout()a:setData()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_yanwu_soul_check")
a.panel:addEvent(a:createEventTable())
a:addWidget(a.panel)
a.panel_bg=a.panel:getUIByName("Panel_10")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.panel_bg:setTouchEnabled(false)
a:setOutSideClose(true)
end
_B(_M,"createEventTable",4190)
function onChange(a)
g.moduleManager.open(g.panelNameConst.yanWuSoulSelectPanel,{pos=a.pos,yanwu_info=a.yanwu_info})
a:close()
end
function onTakeOff(a)
local b=function()
g.alertSuspend:showAlert(lang("translate_3518"))
a:close()
end
a.proxy:removeYanWuSoul(a.yanwu_soul,a.yanwu_info,b)
end
function setData(a)
local b=a.yanwu_info:getYanWuSoulByPos(a.pos)
a.lb_name:setText(b["dbItem"]["name"])
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a:addIcon(b["dbItem"]["id"])
a:addAttr(b.dbItem["attr"])
a.yanwu_soul=b
end
_B(_M,"addIcon",5394,"addAttr",3627,"createAttribute",7188,"createLabel",7577)
function createLabelNormal(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(1,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(100,24))
f:addChild(d)
d:setPositionX(50)
e:setPositionX(60)
f:addChild(e)
return f
end
function getName(a)return g.panelNameConst.yanWuSoulChangePanel end end)
_R("game/modules/heroYanWu/component/YanWuSoulInfoCell",function(...) module(...,_SU"BaseUI",_PS)
BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"
HalidomConst=_RC"HalidomConst"
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_show_gem_cell_cell")
a:addChild(a.panel)
a.img_gem=a.panel:getUIByName("Image_gem")
a.panel_attrs=a.panel:getUIByName("Panel_attrs")
a.img_gem:setPositionX(a.img_gem:getPositionX()+10)
a.panel_attrs:setPositionX(a.panel_attrs:getPositionX()+10)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
a.item=b
local d=b:getYanWuSoulByPos(c)
a.yanWuSoul=d
if d then
a:addYanWuSoulIcon(d)
a:addAttr(d.dbItem["attr"])
else
a:addNote(c)
end
end
function addNote(a,b)
local c=Label:create()
c:setFontSize(20)
c:setColor(ccc3(0xff,0xc8,0x5c))
c:setAnchorPoint(ccp(0,0))
c:setText(lang("translate_3516"))
local d=a.item.dbItem.soul_unlock_type[b][1]
if a.item.dbItem.quality<d then
c:setText(lang("translate_3517"))
end
local e,f=a:checkYanWuSoulOpen()
if not e then
c:setText(string.format(lang("translate_714"),f))
end
local g=(a.panel_attrs:getSize().width-c:getSize().width)/2
local h=(a.panel_attrs:getSize().height-c:getSize().height)/2
c:setPosition(ccp(g,h))
if a.item.dbItem.quality<d then
c:setPosition(ccp(g+20,h))
end
a.panel_attrs:addChild(c)
end
_B(_M,"checkYanWuSoulOpen",4499,"addYanWuSoulIcon",6169,"addAttr",3627,"createAttribute",7419,"createLabel",7577)
function createLabelNormal(a,b,c)
local d=Label:create()
d:setFontSize(20)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(1,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(20)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(g.databaseManager.affixReader:getShowValue(b,math.floor(c)))
local f=Layout:create()
f:setSize(CCSizeMake(130,22))
f:addChild(d)
d:setPositionX(60)
e:setPositionX(70)
f:addChild(e)
return f
end
_B(_M,"dispose",224) end)
_R("game/modules/heroYanWu/component/YanWuSoulSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
function dispose(a)
a.yanWuSoul=nil
a.proxy=nil
a.callback_close=nil
super.dispose(a)
end
_B(_M,"createInstance",239)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(460,133))
a.proxy=YanWuProxy:ins()
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_yanwu_soul_choose_inlay")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.lb_name=b:getUIByName("Label_name")
a.img_icon=b:getUIByName("Image_icon")
a.panel_attr=b:getUIByName("Panel_attr")
a.lb_belong=b:getUIByName("Label_inlay")
a.button_equip=b:getUIByName("Button_go")
a.button_loot=b:getUIByName("Button_loot")
end
_B(_M,"createEventTable",4200,"createTabSound",2277)
function setInfo(a,b,c)a.yanwu_info=b a.pos=c end
function equip(a)
local b=function()
a.callback_close()
end
a.proxy:addYanWuSoul(a.pos,a.yanwu_info,a.yanWuSoul,b)
end
function translate(a)
local b=function()
a.callback_close()
end
a.proxy:transferYanWuSoul(a.pos,a.yanwu_info,a.yanWuSoul,b)
end
function setData(a,b)
a.lb_name:setText(b["dbItem"]["name"])
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a:addIcon(b["dbItem"]["id"])
local c=b:getYanWuInfo()
if c then
local d=c:getHeroInfo()
local e=nil
if(d)then
e=d:getName()
else
e=" "
end
a.lb_belong:setText(string.format(lang("translate_3521"),e,c.dbItem.name))
a.button_equip:setVisible(false)
a.button_loot:setVisible(true)
else
a.lb_belong:setText(" ")
a.button_equip:setVisible(true)
a.button_loot:setVisible(false)
end
a:addAttr(b.dbItem["attr"])
a.yanWuSoul=b
end
_B(_M,"addIcon",5395,"addAttr",3627,"createAttribute",7188,"createLabel",7577)
function createLabelNormal(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..": "..g.databaseManager.affixReader:getShowValue(b,c))
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText("")
local f=Layout:create()
f:setSize(CCSizeMake(100,24))
f:addChild(d)
d:setPositionX(0)
e:setPositionX(0)
f:addChild(e)
return f
end end)
_R("game/modules/heroYanWu/component/YanWuSoulSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
YanWuSoulSelectItem=_RM"heroYanWu.component.YanWuSoulSelectItem"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
_B(_M,"dispose",1678,"ctor",5527,"dataReady",820,"regNote",2,"removeNote",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_armChoose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.lb_hide=a.panel:getUIByName("Label_hide")
a.lb_hide:setText(lang("translate_1699"))
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),YanWuSoulSelectItem,133,ArmSelectTitleItem,30,0,2,460)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getYanWuSouls())
a:setOutSideClose(true)
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("YanWuSoulSelectItem")
if d~=nil then
return d
end
d=YanWuSoulSelectItem:new()
d:setCellType("YanWuSoulSelectItem")
d:setInfo(a.yanwu_info,a.pos)
d.callback_close=function()a:close()end
return d
end
_B(_M,"createEventTable",2649,"createTabSound",1325)
function onCheckBox(a)a:setYanWuSouls()end
function setYanWuSouls(a)
local b=not a.checkBox:getSelectedState()
if(b)then
a.listView:resetData(a:getBagYanWuSouls())
else
a.listView:resetData(a:getYanWuSouls())
end
end
function getBagYanWuSouls(a,b)
local c={}
for d,e in ipairs(a.proxy:getBagYanWuSouls())do
table.insert(c,e)
end
local f=ListViewTitleDto:new()
f:setData(lang("translate_1700"))
table.insert(c,1,f)
return c
end
function getYanWuSouls(a)
local b={}
local c=ListViewTitleDto:new()
c:setData(lang("translate_1700"))
table.insert(b,c)
for d,e in ipairs(a.proxy:getBagYanWuSouls())do
table.insert(b,e)
end
local f=ListViewTitleDto:new()
f:setData(lang("translate_1701"))
table.insert(b,f)
for g,h in ipairs(a.proxy:getEquipYanWuSouls(a.yanwu_info.id))do
table.insert(b,h)
end
return b
end
function getName(a)return g.panelNameConst.yanWuSoulSelectPanel end end)
_R("game/modules/heroYanWu/component/YanWuSoulSlot",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a:addNoter()
a:_initLayout()
end
function addNoter(a)
if not hasNotification(g.noteConst.YANWU_SOUL_SELECTED,a)then
regNotification(g.noteConst.YANWU_SOUL_SELECTED,a.updateRp,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.YANWU_SOUL_SELECTED,a)then
removeNotification(g.noteConst.YANWU_SOUL_SELECTED,a)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_yanwu_soul_slot")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.panel_effect_up=a.panel:getUIByName("Panel_effect_up")
a.img_add=a.panel:getUIByName("Image_inlay")
a.lb_lock=a.panel:getUIByName("Label_lock")
a.img_lock=a.panel:getUIByName("Image_lock")
a.lb_gem=a.panel:getUIByName("Label_gem")
a.img_red=a.panel:getUIByName("Image_inlay_red")
a.img_gem=a.panel:getUIByName("Image_gem")
a:addChild(a.panel)
a.img_add:setTouchEnabled(true)
a.img_gem:setTouchEnabled(true)
a.img_gem:ignoreContentAdaptWithSize(false)
a.img_gem:setSize(CCSize(100,100))
g.util.addLabelStroke(a.lb_lock,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_gem,ccc3(0,0,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b="UI_shenqibaoshixiangqianiTX_xunhuan"
g.uiEffectUtil:playArmature(b,b,ccp(0,0),1,a.panel_effect)
a.panel_effect:setVisible(false)
UIEffectUtil:playFloat(a.img_add,ccp(0,-8),ccp(0,8),1.5)
UIEffectUtil:playFloat(a.img_gem,ccp(0,-8),ccp(0,8),1.5)
end
function createTabEvent(a)
local b={}
b["Image_inlay"]=function()a:addYanWuSoul()end
b["Image_gem"]=function()a:selected_gem()end
return b
end
_B(_M,"createTabSound",3382)
function setData(a,b,c)
a.yanwu_info=b
a.pos=c
a:update_slot()
end
_B(_M,"playEffect",4006)
function updateRp(a)
if a.img_red then
a.img_red:setVisible(a.yanwu_info:checkRedByPos(a.pos))
end
end
function update_slot(a)
a.lb_gem:setVisible(false)
a.img_red:setVisible(false)
a.img_gem:setVisible(false)
a.panel_effect:setVisible(false)
a.lb_lock:setText(SLOT_UNLOCK_TAB)
local b,c=a:checkYanWuSoulOpen()
if b then
local d=a.yanwu_info.dbItem.soul_unlock_type[a.pos][1]
local e=a.yanwu_info.dbItem.soul_unlock_type[a.pos][2]
if a.yanwu_info.dbItem.quality>=d then
a.lb_lock:setVisible(false)
a.img_lock:setVisible(false)
a.img_add:setVisible(true)
a:checkAddYanWuSoul()
a:updateRp()
else
a.lb_lock:setVisible(true)
a.img_lock:setVisible(true)
a.img_add:setVisible(false)
a.lb_lock:setText(e)
end
else
a.lb_lock:setVisible(true)
a.img_lock:setVisible(true)
a.img_add:setVisible(false)
a.lb_lock:setText(string.format(lang("translate_714"),c))
end
end
_B(_M,"checkYanWuSoulOpen",4499)
function checkAddYanWuSoul(a)
a.img_gem:setVisible(false)
local b=a.yanwu_info:getYanWuSoulByPos(a.pos)
if b then
a.img_gem:setVisible(true)
local c=b.small_pic
a.img_gem:loadTexture(c)
a.img_add:setVisible(false)
a.panel_effect:setVisible(true)
a.lb_gem:setText(b.dbItem.name)
a.lb_gem:setVisible(true)
end
end
function addYanWuSoul(a)
if a.yanwu_info and a.yanwu_info.formationPos then
g.moduleManager.open(g.panelNameConst.yanWuSoulSelectPanel,{pos=a.pos,yanwu_info=a.yanwu_info})
else
g.alertSuspend:showAlert(lang("translate_3519"))
end
end
function selected_gem(a)
if a.yanwu_info and a.yanwu_info.formationPos then
g.moduleManager.open(g.panelNameConst.yanWuSoulChangePanel,{pos=a.pos,yanwu_info=a.yanwu_info})
else
g.alertSuspend:showAlert(lang("translate_3520"))
end
end
function dispose(a)
a:removeNoter()
a.yanwu_info=nil
a.pos=nil
super.dispose(a)
end end)
_R("game/modules/heroYanWu/component/YanWuSoulTitle",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_tips_yanwu_soul_cell_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",36,"dispose",224) end)
_R("game/modules/heroYanWu/component/YanWuSoulUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
item=nil
YanWuSoulInfoCell=_RM"heroYanWu.component.YanWuSoulInfoCell"
YanWuSoulAttrDetailCell=_RM"heroYanWu.component.YanWuSoulAttrDetailCell"
YanWuSoulTitle=_RM"heroYanWu.component.YanWuSoulTitle"
FormationProxy=_RM"formation.FormationProxy"
YanWuProxy=_RM"heroYanWu.YanWuProxy"
is_other_view=nil
_B(_M,"ctor",152,"initLayout",3971,"dispose",1402,"setItem",1242,"update",706,"removeItem",1305,"addItem",2528)
function updateListView(a)
local b=YanWuSoulAttrDetailCell:new()
b:setData(a.item.yanWuSoulAttrMap)
a.listView:pushBackCustomItem(b)
local c=YanWuSoulTitle:new()
c:setData(a.currentData)
a.listView:pushBackCustomItem(c)
for d=1,4 do
local e=YanWuSoulInfoCell:new()
e:setData(a.item,d)
a.listView:pushBackCustomItem(e)
end
end end)
_R("game/modules/heroYanWu/component/YanWuStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)YanWuProxy=_RM"heroYanWu.YanWuProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"YanWuAttCell=_RM"heroYanWu.component.YanWuAttCell"AdvancedCostCell=_RM"heroYanWu.component.AdvancedCostCell"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
function addNoter(a)regNotification(g.noteConst.YANWU_REINFORCE_OK,a.reinforceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.YANWU_REINFORCE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function bagUpdate(a)if a._inReinforceReq or(a.panel and not a.panel:isVisible())then return end if a._refreshLayout then a:_refreshLayout()end end
_B(_M,"update",706)
function reinforceOk(a,b)a._inReinforceReq=nil a:setItem(b.data.item)end
_B(_M,"setItem",1234)
function _refreshLayout(a)local b=a._item.reinforce_level local c=a._proxy:getMaxLevel(a._item)local d=a.panel:getUIByName"Image_point"d:setVisible(true)a._lvLbl:setText(string.format("%d/%d",b,c))local e=false if b>=c then d:setVisible(false)a._nextLvLbl:setText""a._strengthLvLimitLbl:setText""e=true else a._strengthLvLimitLbl:setText""a._nextLvLbl:setText(string.format("%d/%d",b+1,c))end a:setAttr(e)a:setCost(e)end
function setCost(a,b)b=b or false a.panel:getUIByName"Label_levelMax":setVisible(b)local c=a.panel:getUIByName"Panel_cost"if b then c:setVisible(false)else c:setVisible(true)end if b then a._itemListView:resetData{}else local d=a._item.templateId local e=a._item.reinforce_level local f=g.databaseManager.yanWuInfoReader:getAdvanceCoin(d,e)local h=a.panel:getUIByName"Label_cost"h:setText(f)local i=g.databaseManager.yanWuInfoReader:getAdvanceItems(d,e)h={}for j,k in ipairs(i)do h[j]={id=k.id,num=k.num,item=a._item}end a._itemListView:resetData(h)end end
function setAttr(a,b)if not a._listView then a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName"ListView_att",YanWuAttCell,45,5,1,200,0)end local c={}for d,e in ipairs(a._item.attrMap)do local f={}f.att_name=e[1]f.att_num=g.databaseManager.affixReader:getShowValue(e[1],e[2])local h=e[3]if h and(not b)then local i=h-e[2]f.add_value=g.databaseManager.affixReader:getShowValue(e[1],i)end table.insert(c,f)end a._listView:resetData(c)end
_B(_M,"ctor",3025)
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_yanwu_refine"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._lvLbl_name=a.panel:getUIByName"Label_level_name"a._lvLbl_name:setText(lang"translate_3419")a._lvLbl=a.panel:getUIByName"Label_level"a._nextLvLbl=a.panel:getUIByName"Label_next_level"a._strengthLvLimitLbl=a.panel:getUIByName"Label_levelLimit"a.panel:getUIByName"Label_levelMax":setText(lang"ui_4020")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName"ListView_att",YanWuAttCell,45,5,1,200,0)a._itemListView=ListViewWithBaseCellAdapter:new()a._itemListView:regUI(a.panel:getUIByName"ListView_item",AdvancedCostCell,215)local b=a.panel:getUIByName"Button_advance"b:setTitleText(lang"translate_825")b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end
function _lvUpHandler(a)if a._inReinforceReq then return end local b=function()a._inReinforceReq=nil a:_refreshLayout()FormationTipUtil:showFcTip()AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)g.loadingManager:hideBlankLoading()end a._inReinforceReq=true if not a._proxy:sendReinforceYanWu(a._item,b)then a._inReinforceReq=nil end end
_B(_M,"getShowAttrData",36,"createEventTable",2443,"createTabSound",1816,"dispose",5501,"upToTopLayer",132,"playAdvanceCostFlyEffect",1860) end)
_R("game/modules/heroYanWu/compose/YanWuSoulComposeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
YanWuSoulComposeProxy=_RM"heroYanWu.compose.YanWuSoulComposeProxy"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_B(_M,"createInstance",239)
function ctor(a)
super.ctor(a)
regNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,a.onYanWuSoulSelected,a)
a.proxy=YanWuSoulComposeProxy:ins()
a:setSize(CCSize(100,100))
if a.effectSprite==nil then
a.effectSprite=a:createEffect("zhuangbeiTX_cheng_taozhuang","formation/")
a.effectSprite:play()
end
a.effectSprite:setPosition(ccp(50,50))
a:addNode(a.effectSprite,2)
a.effectSprite:setVisible(false)
end
_B(_M,"createEffect",4733,"setData",4410)
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
if a.typeIcon then
a.typeIcon:removeFromParentAndCleanup(true)
a.typeIcon=nil
end
a.itemIcon=BaseItemIcon:new()
a.itemIcon:setTemplateId(b.dbItem.id,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100,b.num)
a:addChild(a.itemIcon,1)
if b.dbItem.soul_type>=5 then
a.typeIcon=g.baseJsonUI:new("UI_yanwu_soul_type")
local c=a.typeIcon:getUIByName("Label_type")
c:setText(b.dbItem.world_show)
g.util.addLabelStroke(c,ccc3(0x89,0x16,0))
a:addChild(a.typeIcon,2)
a.typeIcon:setPosition(ccp(65,65))
a.typeIcon:setScale(0.85)
end
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
end
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(58)
if a.proxy.currentSelectItemTid==a._data.dbItem.id then return end
a.proxy.currentSelectItemTid=a._data.dbItem.id
sendNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,{tid=a._data.dbItem.id,num=a._data.num})
a:checkSelected()
end
end
_B(_M,"checkSelected",3988,"onYanWuSoulSelected",139)
function dispose(a)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
if hasNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,a)then
removeNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,a)
end
super.dispose(a)
print("YanWuSoulComposeCell dispose")
end end)
_R("game/modules/heroYanWu/compose/YanWuSoulComposePanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"YanWuSoulComposeProxy=_RM"heroYanWu.compose.YanWuSoulComposeProxy"TabButtonList=require"ui.TabButtonList"YanWuSoulComposeCell=_RM"heroYanWu.compose.YanWuSoulComposeCell"BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"ROW_HAS_NUM=4 COMPOSE_NEED_NUM=3
function ctor(a,b,c)super.ctor(a,b,c)g.assetManager:loadRes"formation/zhuangbeiTX_cheng_taozhuang"g.assetManager:loadRes"common/baoshihechengTX_hebing"a.proxy=YanWuSoulComposeProxy:ins()a._isOk=true a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
_B(_M,"dispose",5413)
function getName(a)return g.panelNameConst.yanWuSoulComposePanel end
_B(_M,"dataReady",4157)
function regNote(a)regNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,a.onSelected,a)end
function removeNote(a)if hasNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,a)then removeNotification(g.noteConst.YANWU_SOUL_COMPOSE_SELECTED,a)end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_yanwu_soul_composite"a.listview=a.panel:getUIByName"ListView_show"a.btnYanWuSoulCompose=a.panel:getUIByName"Button_soul_composite"a.panel_befor1=a.panel:getUIByName"Panel_befor1"a.panel_befor2=a.panel:getUIByName"Panel_befor2"a.panel_befor3=a.panel:getUIByName"Panel_befor3"a.panel_after=a.panel:getUIByName"Panel_after"a.img_effect=a.panel:getUIByName"Image_34"a.bt_add=a.panel:getUIByName"Button_add"a:addWidget(a.panel)a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"initComposeIcons",7202,"createTabEvent",4000,"createTabSound",3090)
function initBtnInfo(a)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnYanWuSoulCompose]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btnYanWuSoulCompose)end
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,YanWuSoulComposeCell,100,10,ROW_HAS_NUM,100,10)end
function onBtnCallback(a)a._listViewAdapter:resetData(a.proxy:getYanWuSoulData())end
_B(_M,"hideIcons",3882)
function onSelected(a,b)a:hideIcons()a.bt_add:setTitleText(lang"ui_702")local c=a.proxy.currentSelectItemTid local d=g.mainData.bagData:getNumByTempId(c)local e=g.itemFactory:getRecord(c).after if not e then g.alertSuspend:showAlert(lang"translate_3514")return end if d>0 then local f=(d>COMPOSE_NEED_NUM)and COMPOSE_NEED_NUM or d for h=1,f do a["icon_before"..h]:setTemplateId(c,80,1)a["icon_before"..h]:setVisible(true)g.floatTipsManager:regNode(a["icon_before"..h],g.floatTipsTypeConst.GEM_TYPE,{tid=c})end if e then a.icon_after:setTemplateId(e,80,1)a.icon_after:setVisible(true)g.floatTipsManager:regNode(a.icon_after,g.floatTipsTypeConst.GEM_TYPE,{tid=e})if d>=COMPOSE_NEED_NUM then g.util:shader(a.icon_after,0,true)a.bt_add:setTitleText(lang"ui_218")else g.util:shader(a.icon_after,1,true)a.bt_add:setTitleText(lang"ui_702")end end end end
function add(a)if not a._isOk then return end local b=a.proxy.currentSelectItemTid local c=g.mainData.bagData:getNumByTempId(b)local d=(b and g.itemFactory:getRecord(b).after)if c<COMPOSE_NEED_NUM or(not d)then a.proxy:select(function()a:_update()end)else local e=function()local b=function()a:_update()a._isOk=true end local c="baoshihechengTX_hebing"g.uiEffectUtil:playArmatureOnce(c,c,ccp(a.img_effect:getPosition()),1,a.panel,nil,b)AudioEngine.playEffectByID(539)end a._isOk=false a.proxy:composeYanWuSoul(a.proxy.currentSelectItemTid,e)end end
function _update(a)a._isOk=true a._listViewAdapter:resetData(a.proxy:getYanWuSoulData())a:onSelected()end end)
_R("game/modules/heroYanWu/compose/YanWuSoulComposeProxy",function(...) module(...,_SC"BaseProxy",_PS)currentSelectItemTid=nil _ins=nil
_B(_M,"ins",951,"ctor",1009,"essentialData",1494)
function getYanWuSoulData(a)
local b={}
for c,d in pairs(g.mainData.bagData.bagYanWuSoulMap)do
if b[d.templateId]==nil then
b[d.templateId]=d.num
else
b[d.templateId]=d.num+b[d.templateId]
end
end
local e={}
for f,h in pairs(b)do
local i={}
i.dbItem=g.itemFactory:getRecord(f)
i.num=h
table.insert(e,i)
end
a:sortYanWuSoulData(e)
return e
end
function sortYanWuSoulData(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.dbItem.soul_level~=b.dbItem.soul_level then
return a.dbItem.soul_level>b.dbItem.soul_level
end
if a.num~=b.num then
return a.num>b.num
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id>b.dbItem.id
end
end
)
end
function select(a,b)
local c
for d,e in ipairs(a:getYanWuSoulData())do
if e.num>=3 and e["dbItem"]["after"]then
c=e["dbItem"]["id"]
break
end
end
if c then
a.currentSelectItemTid=c
if b then b()end
else
g.alertSuspend:showAlert(lang("translate_3515"))
end
end
function composeYanWuSoul(a,b,c)
g.network:sendMsg("exchange.composeYanWuSoul",function(b,d)a:onComposeYanWuSoul(b,d,c)end,{b,1})
end
_B(_M,"onComposeYanWuSoul",2330) end)
