local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/godArm/GodArmBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
GodArmBookData=g.mainData_TM.godArmBookData
GodArmBookInfoItemAttr=_RT"godArm.component.attr.GodArmBookInfoItemAttr"
GodArmBookInfoItemGift=_RT"godArm.component.attr.GodArmBookInfoItemGift"
_B(_M,"ctor",3268,"initLayout",3887)
function addDataToUI(a)
local b=GodArmBookData.attrMap
for c,d in pairs(b)do
local e=a:createItem(c,d)
a.listView:pushBackCustomItem(e)
end
end
function addDataToUI(a)
a:removeItem()
a.godArmBookInfoItemAttr=GodArmBookInfoItemAttr:new()
a.godArmBookInfoItemAttr:setData()
a.listView:pushBackCustomItem(a.godArmBookInfoItemAttr)
a.godArmBookInfoItemGift=GodArmBookInfoItemGift:new()
a.godArmBookInfoItemGift:setData()
a.listView:pushBackCustomItem(a.godArmBookInfoItemGift)
end
_B(_M,"removeItem",1305)
_BT(_M,"getName",408) end)
_R("game/game_TM/modules_TM/godArm/GodArmBookResetPanel",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodArmBookUtil=_RT"godArm.GodArmBookUtil"
godArmBookData=g.mainData_TM.godArmBookData
_B(_M,"ctor",2789,"init",7834)
_BT(_M,"setDataToUI",5961)
_B(_M,"setListViewPos",6295,"createTabEvent",4774,"createTabSound",3342,"dispose",2)
_BT(_M,"getName",409) end)
_R("game/game_TM/modules_TM/godArm/GodArmBookStarUpPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")
GodArmBookData=g.mainData_TM.godArmBookData
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"ctor",2503,"init",4909,"initPanel",8322)
function setData(a,b)
local c=clone(b.attrMap,true)
local d=g.databaseManager_TM.godArmBookReader:getRowById(b.id)
local e=g.databaseManager_TM.godArmBookStarReader:getRowById(d.godArm_star_consume[b.star+1])
GodArmBookData:_addAttrs(e["star_suit_attr"],c)
a.suitNameLab:setText(d.name)
a.star1:setStarNum(b.star)
a.star2:setStarNum(b.star+1)
local f=g.databaseManager.affixReader
local h=GodArmBookData:createShowTable(c)
for i=1,4 do
local j=a.attrUI[i]
if h[i]then
local k=h[i][1]
j.bg:setVisible(true)
j.attr:setText(f:getShowValue(k,b.attrMap[k]or 0))
j.attrNext:setText(f:getShowValue(k,h[i][2]))
j.name:setText(f:getName(k))
else
j.bg:setVisible(false)
end
end
a:refreshCostItem()
local l=0
for m,n in ipairs(GodArmBookData._suitData)do
l=l+n.star
end
local o=GodArmBookData:getUnlockGift(l+1)
if o then
a.giftData=o
a.giftImg:setVisible(true)
a.giftName:setText(o.name)
a.giftDes:setText(o.des)
else
a.giftImg:setVisible(false)
end
local p=g.mainData_TM.heroFormationData:getAllOrangeGodItemUpgradeLevelSum()
a.allFormationStarNum:setText(string.format("%d/%d",p,e.formation_total_star_num))
if p<e.formation_total_star_num then
color=ccc3(0xff,0x00,0x00)
else
color=ccc3(0x00,0xff,0x00)
end
a.allFormationStarNum:setColor(color)
end
_BT(_M,"refreshCostItem",7937)
_B(_M,"onStarUp",613,"createTabEvent",5421,"createTabSound",4390)
_BT(_M,"onTouchCostSlot",6480,"regNote",3458,"removeNote",2381,"getName",410)
_B(_M,"clear",3033) end)
_R("game/game_TM/modules_TM/godArm/GodArmBookStarUpSuccessPanel",function(...) module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
GodArmBookData=g.mainData_TM.godArmBookData
_B(_M,"parseArgs",3501)
function updateValue(a)
a.star1:setStarNum(a.data.star-1)
a.star2:setStarNum(a.data.star)
a.panel_gift:setVisible(false)
local b=g.databaseManager_TM.godArmBookReader:getRowById(a.data.id)
local c=g.databaseManager_TM.godArmBookStarReader:getRowById(b.godArm_star_consume[a.data.star]).star_suit_attr
local d={}
for e,f in ipairs(c)do
d[f[1]]=f[2]
end
local h=a.data.attrMap
local i={}
for j,k in pairs(h)do
table.insert(i,{j,k})
end
a.attr_add={}
for l=1,4 do
local m=a[string.format("label_attrName%s",l)]
local n=a[string.format("label_attrBefore%s",l)]
local o=a[string.format("label_attrAfter%s",l)]
local p=a[string.format("label_num%s",l)]
local q=a[string.format("image_point%s",l)]
local r=a[string.format("image_add%s",l)]
local s=i[l]
if(s)then
local t=s[1]
local u,v=s[2]-(d[t]or 0),s[2]
local w=g.databaseManager.affixReader:getName(t)
m:setText(w)
n:setText(u)
o:setText(v)
p:setText(0)
a.attr_add[l]=v-u
else
m:setVisible(false)
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
r:setVisible(false)
end
end
end
_BT(_M,"_creatImage",7658)
_B(_M,"createCell",4964,"addEffect",6813)
_BT(_M,"getName",411)
_B(_M,"clear",4256,"close",1887) end)
_R("game/game_TM/modules_TM/godArm/GodArmColorGoldPanel",function(...) module(...,_SM"godArm.GodArmColorGoldPanel",_PS)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmColorGoldUtil=_RT"armColorGold.ArmColorGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
GodArmProxy=_RT"godArm.GodArmProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"initLayout",3184,"setCanColorGoldUp",2863,"setCanOperate",2169,"createTabSound",2588,"createEventTable",3087) _BT(_M,"showUpColorGoldOkPanelQuick",6951)
function onButtonColorGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.colorGold_rank
local b=function(b)
a:updateValue()
a:updateLihuiSprite(b)
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local c=function()
if a.arm.colorGold_level~=0 then
a.select_level=a.arm["colorGold_level"]+1
a:playUpLevelEffect(b)
else
a.select_level=a.arm["colorGold_level"]+1
b(true)
a:playUpRankEffect(function()
a:showUpColorGoldOkPanelQuick(a.rank_before)
end)
end
end
if a._proxy:sendGodArmToColorGoldQuick(a.arm,c)then
a:setCanOperate(false)
else
a:setCanOperate(true)
end
end end)
_R("game/game_TM/modules_TM/godArm/GodArmDarkGoldPanel",function()return function(...) module(...,_SM"godArm.GodArmDarkGoldPanel",_PS)
_M=getfenv(1)
local _MainBase=_RM"godArm.GodArmDarkGoldPanel"
local _MainArmDark=_RM"armDarkGold.ArmDarkGoldPanel"
local _TMArmDark=_RT"armDarkGold.ArmDarkGoldPanel"
for _k,_v in pairs(_TMArmDark)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"then
if rawget(_MainBase,_k)==nil or rawget(_MainBase,_k)==rawget(_MainArmDark,_k)then
_M[_k]=_v
end
end
end
GodArmProxy=_RT"godArm.GodArmProxy"
function initLayout(a)
a._panel=g.baseJsonUI:new(a:getJsonName())
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a.panel_arm=a._panel:getUIByName("Panel_wujianglihui")
a._lb_name=a._panel:getUIByName("Label_heroname")
a._lb_class=a._panel:getUIByName("Label_pinji")
g.util.addLabelStroke(a._lb_class)
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._panel:getUIByName("Label_pinji_title"))
a._btn_auto=a._panel:getUIByName("Button_auto")
a._btn_auto:setVisible(true)
a._btn_darkGold=a._panel:getUIByName("Button_achievement_finish")
a._btn_darkGold:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")
a.panel_item1=a._panel:getUIByName("Panel_item1")
a.panel_item2=a._panel:getUIByName("Panel_item2")
a._lb_gold_condition=a._panel:getUIByName("Label_tipe")
a._lb_copper=a._panel:getUIByName("Label_num3")
a._img_copper=a._panel:getUIByName("Image_coin")
a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")
a.label_level_before=a._panel:getUIByName("Label_level_before")
a.label_level_after=a._panel:getUIByName("Label_level_after")
a.giftUnlockImg=a._panel:getUIByName("Image_giftUnlock")
a.label_gift_name=a._panel:getUIByName("Label_gift_name")
a.label_gift_des=a._panel:getUIByName("Label_gift_des")
a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")
a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")
a.label_attr_all=a._panel:getUIByName("Label_attrs_all")
a.panel_spine=a._panel:getUIByName("Panel_spine")
for b=1,5 do
a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)
a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)
a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)
end
local c,d=a:getDarkGoldRankMax()
for e=1,c do
a["panel_rank"..e]=a._panel:getUIByName("Panel_big"..e)
a["image_rank"..e]=a._panel:getUIByName("Image_big"..e.."_light")
a["image_rank"..e]:setVisible(false)
end
for f=1,d-1 do
a["image_level_dark"..f]=a._panel:getUIByName("Image_stone"..f.."_dark")
a["image_level_choose"..f]=a._panel:getUIByName("Image_stone"..f.."_choose")
end
a._star=ArmRedStarView:new()
local h=a:getEffectPos()
for i=1,a.arm["darkGold_rank"]do
a["image_rank"..i]:setVisible(true)
end
a.amature=UIEffectUtil:playArmature("anjinshenbingTX",nil,ccp(0,0),1,a.panel_spine)
a.panel_spine:setVisible(false)
a:initJieItem()
a:initSlot()
a:addArmBg()
end
function updateCondition(a)
if(a.arm:isDarkGoldMax())then
a._lb_gold_condition:setText(lang("translate_2396"))
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["god_arm_darkGold_limit"]
if(a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_GOLD and(true or a.arm.progress_level>=b[1]))then
a.can_up_darkGold=true
a._btn_darkGold:setVisible(true)
a._btn_auto:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=string.format(lang("translate_2492"))
a._lb_gold_condition:setText(c)
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
function updateMaterials(a)
if(a.arm:isDarkGoldMax())then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b,c=a:getDarkGoldRankMax()
local d=a.arm.darkGold_rank*c+a.select_level
local e=a.arm.dbItem
local f=e["darkGold_cost1_id"]
local h=e["darkGold_cost1_num"]
local i=false
if f then
local j=ccc3(0xce,0xba,0xad)
if true then
local k,l=f,h[d]
a["slot_item1"]:addContent(k)
local m=g.mainData_TM.bagData:getNumByTempId(k)
if(m<l)then
j=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num1:setText(string.format("%s/%s",m,l))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
end
a.label_num1:setColor(j)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
local n=e["darkGold_cost2_id"]
local o=e["darkGold_cost2_num"]
if n and c==a.select_level then
local p=ccc3(0xce,0xba,0xad)
local q,r=n,o[a.arm.darkGold_rank+1]
a["slot_item2"]:addContent(q)
local s=#a._proxy:getNoOperationGodArm(q)
if(s<r)then
p=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num2:setText(string.format("%s/%s",s,r))
a["panel_item2"]:setVisible(true)
a.label_num2:setVisible(true)
a.label_num2:setColor(p)
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
local t=e["darkGold_cost_coin"]
if t and t>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(t)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
if a.can_up_darkGold then
if a.select_level>a.arm["darkGold_level"]+1 then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
else
a._btn_darkGold:setVisible(true)
a._btn_auto:setVisible(true)
end
end
if i then
a._btn_darkGold:setTitleText(lang("ui_203"))
else
a._btn_darkGold:setTitleText(lang("ui_1763"))
end
end
_BT(_M,"updateAttrValue",8280)
function onButtonToDarkGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.arm["darkGold_level"]+1
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanel()
b()
end)
end
end
if a._proxy:sendGodArmToDarkGold(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToDarkGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.darkGold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=function()
if a.arm.darkGold_level~=0 then
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["darkGold_rank"]do
a["image_rank"..c]:setVisible(true)
end
else
a.select_level=a.arm["darkGold_level"]+1
for d=a.rank_before+1,a.arm["darkGold_rank"]-1 do
a["image_rank"..d]:setVisible(true)
end
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendGodArmToDarkGoldQuick(a.arm,c)then
a:setCanOperate(false)
end
end
function createEventTable(a)
local b={}
b["Button_achievement_finish"]=function()a:onButtonToDarkGold()end
b["Button_auto"]=function()a:onButtonToDarkGoldQuick()end
b["Button_back"]=function()a:onButtonExit()end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelIcon(1)end
b["Panel_item2"]=function()a:onPanelIcon(2)end
local c,d=a:getDarkGoldRankMax()
for e=1,c do
b["Panel_touch"..e]=function()a:onPanelAttr(e)end
end
for f=1,d-1 do
b["Image_stone"..f.."_dark"]=function()a:onPanelLevel(f)end
end
return b
end
function createTabSound(a)
local b={}
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
local c,d=a:getDarkGoldRankMax()
for e=1,c do
b["Panel_touch"..e]=g.soundConst.SOUND_CHAT_SEND_BTN
end
for f=1,d-1 do
b["Image_stone"..f.."_dark"]=g.soundConst.SOUND_CHAT_SEND_BTN
end
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end end end,true)
_R("game/game_TM/modules_TM/godArm/GodArmMainPanel",function(...) module(...,_SU"BasePanel",_PS)GodArmInfoUIAdapter=_RT"godArm.component.GodArmInfoUIAdapter"GodArmWashUIAdapter=_RT"godArm.component.GodArmWashUIAdapter"GodArmUpgradeUIAdapter=_RT"godArm.component.GodArmUpgradeUIAdapter"GodArmRealWashUIAdapter=_RT"godArm.component.GodArmRealWashUIAdapter"GodArmGoldUIAdapter=_RT"godArm.component.GodArmGoldUIAdapter"ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"FormationUtil=_RT"heroFormation.FormationUtil"FormationProxy=_RT"formation.FormationProxy"GodArmProxy=_RT"godArm.GodArmProxy"TabButtonList=require"ui.TabButtonList"UIEffectUtil=require"ui.UIEffectUtil"CircularQueue=require"lib.CircularQueue"PAGE_INFO=1 PAGE_WASH=2 PAGE_ADVANCE=3 PAGE_REAL_WASH=4 PAGE_GOLD=5 TYPE_DEFAULT=0 TYPE_FORMATION=1 adapterMap={}adapterMap[PAGE_INFO]=GodArmInfoUIAdapter adapterMap[PAGE_WASH]=GodArmWashUIAdapter adapterMap[PAGE_ADVANCE]=GodArmUpgradeUIAdapter adapterMap[PAGE_REAL_WASH]=GodArmRealWashUIAdapter adapterMap[PAGE_GOLD]=GodArmGoldUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER}resourcesUIMap[PAGE_WASH]={{g.priceTypeConst.ITEM,19007},g.priceTypeConst.COPPER}resourcesUIMap[PAGE_REAL_WASH]={g.priceTypeConst.FC}resourcesUIMap[PAGE_GOLD]={g.priceTypeConst.FC}adapterInsMap=nil
_B(_M,"ctor",6875)
_BT(_M,"addNoter",6184,"removeNoter",5261)
_B(_M,"dataReady",3664,"loadRes",3672,"removeRes",3675,"initLayout",7602,"initQueue",3950,"touchChangeArm",3794,"createTabSound",4109,"createEventTable",5059,"leftHandler",4352,"rightHandler",4351,"bagUpdate",7230,"updateRedPoint",6098)
function updateAttr(a,b)a.item=b.data a:updateRedPoint()end
_B(_M,"setItem",188,"setPage",2913,"initTabButtons",8068,"_tabBtnsHandler",1503,"setTabBtnListVisible",6799,"isArmCanRealWash",2865,"isArmCanGold",2487,"showUIAdapter",7073,"getUIAdapter",6889,"addResourceUI",5907,"sendRemoveArm",2132)
_BT(_M,"sendChangeArm",6820,"getName",412)
_B(_M,"closeHandler",143,"clear",6857,"onDarkGold",1565)
_BT(_M,"close",1471) end)
_R("game/game_TM/modules_TM/godArm/GodArmProxy",function()return function(...) module(...,_SM"godArm.GodArmProxy",_PS)
local _BaseProxy_TM=require("core.BaseProxy_TM")
_getMainData=_BaseProxy_TM._getMainData
_getDatabaseManager=_BaseProxy_TM._getDatabaseManager
_getNetwork=_BaseProxy_TM._getNetwork
_getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData
_M=getfenv(1)
_ins=nil
_B(_M,"ins",3539)
ItemFactory=require("game.game_TM.struct_TM.item.ItemFactory"):ins()
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
function init(a)
a.realwash_map=g.mainData_TM.userdata.godArm_realwash_map or{}
a.godArm_realwash_config=g.mainData_TM.userdata.godArm_realwash_config or{}
end
function sendGodArmOneKeyRealWash(a,b,c,d,e)
local f,h=a:isCanRealWash(b,c)
if(f==false)then
return
end
g.network:sendMsg("tmForge.godArmOneKeyRealWash",function(d,f)a:onGodArmOneKeyRealWash(d,f,b,c,h,e)end,{b.id,c-1,d})
end
function sendGodArmRealWash(a,b,c,d)
local e,f=a:isCanRealWash(b,c)
if(e==false)then
return
end
g.network:sendMsg("tmForge.godArmRealWash",function(e,g)a:onGodArmRealWash(e,g,b,c,f,d)end,{b.id,c-1})
end
function sendGodArmRealWashSave(a,b,c,d)
g.network:sendMsg("tmForge.godArmRealWashSave",
function(e,f)
a:onGodArmRealWashSave(e,f,b,c,d)
end,
{b["id"],c-1})
end
function sendGodArmRealWashCancel(a,b,c,d)
g.network:sendMsg("tmForge.godArmRealWashCancel",
function(e,f)
a:onGodArmRealWashCancel(e,f,b,c,d)
end,
{b["id"],c-1})
end
function sendGodArmLock(a,b,c)
g.network:sendMsg("tmForge.godArmLock",
function(d,e)
a:onGodArmLock(d,e,b,c)
end,
{b["id"]})
end
function sendGodArmUnLock(a,b,c)
g.network:sendMsg("tmForge.godArmUnLock",
function(d,e)
a:onGodArmUnLock(d,e,b,c)
end,
{b["id"]})
end
function sendGodArmRealWashSwap(a,b,c,d)
local e=a.godArm_realwash_config["realwash_change_use"][1]
if(g.spendManager_TM:checkIsEnoughByInfo(e[1],e[3],true)==false)then
return
end
g.network:sendMsg("tmForge.godArmRealWashSwap",
function(e,f)
a:onGodArmRealWashSwap(e,f,b,c,d)
end,
{b["id"],c["id"]})
end
function addGem(a,b,c,d,e)
g.network:sendMsg("tmForge.attachGemToGodArm",
function(f,g)
a:onAddGem(f,g,b,c,d,e)
end,
{b["id"],c,d})
end
function godArmToRed(a,b,c)
g.network:sendMsg("tmForge.toRedGodArm",
function(d,e)
a:onGodArmToRed(d,e,b,c)
end,{b["id"]}
)
end
function godArmToGold(a,b,c)
g.network:sendMsg("tmForge.toGoldGodArm",
function(d,e)
a:onGodArmToGold(d,e,b,c)
end,{b["id"]}
)
end
function sendGodArmToDarkGold(a,b,c)
if(a:isGodArmCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toDarkGoldGodArm",function(d,e)
a:onToDarkGold(d,e,b,c)
end,{b.id})
return true
end
function sendGodArmToDarkGoldQuick(a,b,c)
if(a:isGodArmCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToDarkGoldGodArm",function(d,e)
a:onToDarkGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function onToDarkGoldQuick(a,b,c,d,e)
if(b)then
local f,h=b.god_arm_dark_gold_rank,b.god_arm_dark_gold_level
local i=g.mainData_TM.userdata.currentConfig["god_arm_darkGold_number"][2]
local j=f*i+h
local k=d.darkGold_level_attr_index
local l=d.dbItem.darkGold_cost_coin*(j-k)
g.mainData_TM.userdata:delCopper(l)
d:darkGoldLevelUpQuick(f,h)
sendNotification(g.noteConst_TM.GODARM_TO_DARK_GOLD,d)
if(d:isDarkGoldMax())then
if d.formationPos then
local m=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=m,["gap"]=-50})
end
d:initSuit()
end
if(e)then
e()
end
end
end
function sendGodArmToPurpleGold(a,b,c)
if(a:isGodArmCanToPurpleGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toPurpleGoldGodArm",function(d,e)
a:onToPurpleGold(d,e,b,c)
end,{b.id})
return true
end
function sendGodArmToPurpleGoldQuick(a,b,c)
if(a:isGodArmCanToPurpleGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToPurpleGoldGodArm",function(d,e)
a:onToPurpleGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function onToPurpleGoldQuick(a,b,c,d,e)
if(b)then
local f,h=b.god_arm_purple_gold_rank,b.god_arm_purple_gold_level
local i=g.mainData_TM.userdata.currentConfig["arm_purpleGold_number"][2]
local j=f*i+h
local k=d.purpleGold_level_attr_index
local l=d.dbItem.purpleGold_cost_coin*(j-k)
g.mainData_TM.userdata:delCopper(l)
d:purpleGoldLevelUpQuick(f,h)
sendNotification(g.noteConst_TM.GODARM_TO_DARK_GOLD,d)
if(d:isPurpleGoldMax())then
if d.formationPos then
local m=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=m,["gap"]=-50})
end
end
if(e)then
e()
end
end
end
function sendGodArmToColorGold(a,b,c)
if(a:isGodArmCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toColorGoldGodArm",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendGodArmToColorGoldQuick(a,b,c)
if(a:isGodArmCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToColorGoldGodArm",function(d,e)
a:onToColorGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function onToColorGoldQuick(a,b,c,d,e)
if(b)then
local f=d["dbItem"]["colorGold_cost_coin"]
local h=d.colorGold_level_attr_index
d:colorGoldLevelUpQuick(b.color_gold_rank,b.color_gold_level)
local i=d.colorGold_level_attr_index
local j=i-h
g.mainData_TM.userdata:delCopper(f*j)
if(d:isColorGoldMax())then
if d.formationPos then
local k=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=k,["gap"]=-50})
end
sendNotification(g.noteConst_TM.ARM_TO_GOLD_OK,d)
d:initSuit()
d:setColorGoldGifts(d.colorGoldGifts)
end
if(e)then
e()
end
end
end
function godArmChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeColorGoldGodArmRoute",function(e,f)
a:onGodArmChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function godArmChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseColorGoldGodArmRoute",function(e,f)
a:onGodArmChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function godArmResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetColorGoldGodArmGift",function(d,e)
a:onGodArmResetGift(b,c)
end,{b.id})
end
_BT(_M,"onGodArmResetGift",6627)
function godArmAddGift(a,b,c,d)
if(a:isGodArmCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addColorGoldGodArmGift",function(e,f)
a:onGodArmAddGift(b,c,d)
end,{b.id,c})
end
function sendGodArmToTrayGold(a,b,c)
if(a:isGodArmCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toNirvanaGoldGodArm",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function godArmChangeTrayGoldRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeNirvanaGoldGodArmRoute",function(e,f)
a:onGodArmChangeTrayGoldRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function godArmChooseTrayGoldRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseNirvanaGoldGodArmRoute",function(e,f)
a:onGodArmChooseTrayGoldRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function godArmResetTrayGoldGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetNirvanaGoldGodArmGift",function(d,e)
a:onGodArmResetTrayGoldGift(b,c)
end,{b.id})
end
function onGodArmResetTrayGoldGift(a,b,c)
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
g.spendManager_TM:spendByInfo(g.priceTypeConst.COPPER,d)
b.trayGoldRoute=0
b.trayGoldGifts={}
b._trayGoldGiftPointUsed=0
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData_TM.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst_TM.COLOR_GOLD_GIFT_CHANGE)
if c then
c()
end
end
function godArmAddTrayGoldGift(a,b,c,d)
if(a:isGodArmCanAddTrayGoldGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addNirvanaGoldGodArmGift",function(e,f)
a:onGodArmAddTrayGoldGift(b,c,d)
end,{b.id,c})
end end end,true)
_R("game/game_TM/modules_TM/godArm/GodArmPurpleGoldPanel",function(...) module(...,_SM"godArm.GodArmPurpleGoldPanel",_PS)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmPurpleGoldUtil=_RT"armPurpleGold.ArmPurpleGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
GodArmProxy=_RT"godArm.GodArmProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
HeroPurpleGoldJieItem=_RT"heroPurpleGold.HeroPurpleGoldJieItem"
ArmPurpleGoldConst=_RT"armPurpleGold.ArmPurpleGoldConst"
_showPurpleGoldMorale=false
_B(_M,"initLayout",3183,"setCanPurpleGoldUp",2771)
function setCanOperate(a,b)super.setCanOperate(a,b)a._btn_auto:setTouchEnabled(b)end
_B(_M,"createTabSound",2588,"createEventTable",3088) _BT(_M,"showUpPurpleGoldOkPanelQuick",6952)
function onButtonPurpleGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.purpleGold_rank
local b=function(b)
a:updateValue()
a:updateJieItem()
a:updateLihuiSprite(b)
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local c=function()
if a.arm.purpleGold_level~=0 then
a.select_level=a.arm["purpleGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["purpleGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,d,0,nil,nil,0.9)
end
else
a.select_level=a.arm["purpleGold_level"]+1
for e=a.rank_before+1,a.arm["purpleGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,f,0,nil,nil,0.9)
end
for g=1,3 do
local h=a.arm.purpleGold_rank-1
if h<g then
a["image_rank"..g]:setOpacity(0)
else
a["image_rank"..g]:setOpacity(255)
end
a["item_jie"..g]:setVisible(h==g-1)
a["image_rankBg"..g]:setOpacity(h<g-1 and 255 or 0)
a["image_rankBg2"..g]:setVisible(h>=g)
a["image_rankBg3"..g]:setVisible(h==g-1)
end
a:playUpRankEffect(function()
a:showUpPurpleGoldOkPanelQuick(a.rank_before)
b(true)
end)
end
end
if a._proxy:sendGodArmToPurpleGoldQuick(a.arm,c)then
a:setCanOperate(false)
else
a:setCanOperate(true)
end
end end)
_R("game/game_TM/modules_TM/godArm/GodArmWashAttrResultPanel",function(...) module(...,_SU"BasePanel",_PS)
GodArmProxy=_RT"godArm.GodArmProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"ctor",5246,"dataReady",152) _BT(_M,"initLayout",8261)
_BT(_M,"getName",413)
_B(_M,"closeHandler",811,"dispose",1023) end)
_R("game/game_TM/modules_TM/godArm/component/GodArmBookStarPreviewItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",6972)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.affixReader
local e=g.databaseManager_TM.godArmBookStarReader:getRowById(b)
for f=1,4 do
local h=e.star_suit_attr[f]
if h then
a.attrLab[f].attrName:setVisible(true)
a.starNumLab:setText("X"..c)
a.attrLab[f].attrName:setText(d:getAffixNameById(h[1]))
a.attrLab[f].attr:setText(d:getShowValue(h[1],h[2]))
else
a.attrLab[f].attrName:setVisible(false)
end
end
end end)
_R("game/game_TM/modules_TM/godArm/component/GodArmGoldStoneComposeProxy",function(...) module(...,_SC"BaseProxy",_PS)currentSelectItemTid=nil _ins=nil
_B(_M,"ins",951,"ctor",1009)
_BT(_M,"essentialData",1494,"getGemData",5808)
_B(_M,"sortGemData",6645,"select",6074)
function composeGem(a,b,c)g.network:sendMsg("tmExchange.composeGem",function(b,d)a:onComposeGem(b,d,c)end,{b,1})end
_BT(_M,"onComposeGem",3423) end)
_R("game/game_TM/modules_TM/godArm/component/GodArmInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
GodArmInfoItemAttr=_RT"godArm.component.attr.GodArmInfoItemAttr"
GodArmInfoItemWash=_RT"godArm.component.attr.GodArmInfoItemWash"
GodArmInfoItemUpgrade=_RT"godArm.component.attr.GodArmInfoItemUpgrade"
GodArmInfoItemGift=_RT"godArm.component.attr.GodArmInfoItemGift"
GodArmInfoItemUnion=_RT"godArm.component.attr.GodArmInfoItemUnion"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
BagConsts=_RM"bag.BagConst.BagConsts"
FormationUtil=_RT"heroFormation.FormationUtil"
GodArmInfoItemRealWash=_RT"godArm.component.attr.GodArmInfoItemRealWash"
GodArmProxy=_RT"godArm.GodArmProxy"
UIEffectUtil=_RU"UIEffectUtil"
godArmMainPanel=nil
panel=nil
function ctor(a)
a.proxy=GodArmProxy:ins()
a:initLayout()
regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst_TM.ARM_TO_GOLD_OK,a.bagUpdate,a)
regNotification(g.noteConst_TM.COLOR_GOLD_GIFT_CHANGE,a.bagUpdate,a)
end
_B(_M,"initLayout",8331,"createTabSound",3355)
function createEventTable(a)
local b={}
b["Button_genghuan"]=function()a:onButtonChange()end
b["Button_xiexia"]=function()a:onButtonTakeOff()end
b["Button_dark_gold"]=function()g.moduleManager.open(g.panelNameConst_TM.godArmDarkGoldPanel,{a.item})end
b["Button_purple_gold"]=function()g.moduleManager.open(g.panelNameConst_TM.godArmPurpleGoldPanel,{a.item})end
b["Button_color_gold"]=function()
if a.proxy:isGodArmCanEnterColorGold(a.item,true)then
g.moduleManager.open(g.panelNameConst_TM.godArmColorGoldPanel,{a.item})
end
end
b["Button_tray_gold"]=function()
if a.proxy:isGodArmCanEnterTrayGold(a.item,true)then
g.moduleManager.open(g.panelNameConst_TM.godArmTrayGoldPanel,{a.item})
end
end
return b
end
_B(_M,"onButtonChange",1584)
_BT(_M,"onButtonTakeOff",3990)
function setItem(a,b)
a.item=b
a:removeItem()
a.godArmInfoItemAttr=GodArmInfoItemAttr:new()
a.godArmInfoItemAttr:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemAttr)
a.godArmInfoItemWash=GodArmInfoItemWash:new()
a.godArmInfoItemWash:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemWash)
a.godArmInfoItemUpgrade=GodArmInfoItemUpgrade:new()
a.godArmInfoItemUpgrade:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemUpgrade)
if(b:isHaveRealWash())then
a.godArmInfoItemRealWash=GodArmInfoItemRealWash:new()
a.godArmInfoItemRealWash:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemRealWash)
end
if a.item:isHasGift()==true then
a.godArmInfoItemGift=GodArmInfoItemGift:new()
a.godArmInfoItemGift:setItem(b,b["upgrade_level"])
a.listView:pushBackCustomItem(a.godArmInfoItemGift)
end
if a.item:isHasUnion()==true then
a.godArmInfoItemUnion=GodArmInfoItemUnion:new()
a.godArmInfoItemUnion:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemUnion)
end
if(a.godArmMainPanel)then
if a.godArmMainPanel.is_other_view==true or a.godArmMainPanel.type==0 then
a.label_equip:setText(" ")
a:setBtnVisible(false)
end
end
a:_addArmBg()
local c=a.item:getHeroInfo()
if(c)then
a.label_equip:setText(string.format(lang("pet_8"),c:getName()))
else
a.label_equip:setText(" ")
end
if(a.godArmMainPanel.is_other_view)then
a.label_equip:setText(" ")
end
local d=false
if(a.godArmMainPanel and a.godArmMainPanel.type==1)then
d=FormationUtil:isHaveBetterArm(a.item["type"],a.item,a.item:getHeroInfo())
end
a.red_change:setVisible(d)
if(a.godArmMainPanel)then
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_145)and a.item:isCanUpDarkGold()then
a.darkGoldIcon:setVisible(true)
a.darkGoldRed:setVisible(a.proxy:isGodArmCanToDarkGold(a.item))
else
a.darkGoldIcon:setVisible(false)
end
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_173)and a.item:isCanUpPurpleGold()then
a.purpleGoldIcon:setVisible(true)
a.purpleGoldRed:setVisible(a.proxy:isGodArmCanToPurpleGold(a.item))
else
a.purpleGoldIcon:setVisible(false)
end
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_198)and a.item:isCanUpColorGold()then
a.colorGoldIcon:setVisible(true)
a.colorGoldRed:setVisible(a.proxy:isGodArmCanToColorGold(a.item)or a.proxy:isGiftRedPoint(a.item))
else
a.colorGoldIcon:setVisible(false)
end
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_232)and a.item:isCanUpTrayGold()then
a.trayGoldIcon:setVisible(false)
a.trayGoldRed:setVisible(a.proxy:isGodArmCanToTrayGold(a.item)or a.proxy:isTrayGoldGiftRedPoint(a.item))
else
a.trayGoldIcon:setVisible(false)
end
a.gildGoldIcon:setVisible(false)
end
end
_B(_M,"setBtnVisible",2152,"setDbItem",5810,"update",1346,"_addArmBg",8221,"removeItem",1305)
function dispose(a)
if a.red_gold_effect_bg then
a.red_gold_effect_bg:removeFromParentAndCleanup(true)
a.red_gold_effect_bg=nil
end
if a.armBg~=nil then
a.panel_bigIcon:removeChild(a.armBg)
a.armBg=nil
end
removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst_TM.ARM_TO_GOLD_OK,a)
removeNotification(g.noteConst_TM.COLOR_GOLD_GIFT_CHANGE,a)
super.dispose(a)
end
_B(_M,"bagUpdate",615) end)
_R("game/game_TM/modules_TM/godArm/component/GodArmRealWashUIAdapter",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)GodArmProxy=require("game.game_TM.modules_TM.godArm.GodArmProxy")
TabButtonList=require("ui.TabButtonList")GodArmRealWashAttrItem=require("game.game_TM.modules_TM.godArm.component.GodArmRealWashAttrItem")
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")FormationTipUtil=require("game.game_TM.modules_TM.heroFormation.FormationTipUtil")
UIEffectUtil=require("ui.UIEffectUtil")attr_index=nil oneKeyIndex_quality_map={4,4,4,4}
oneKeyIndex_des_map={lang("translate_1023"),lang("translate_1023"),lang("translate_1023"),lang("translate_1023")}
function ctor(self)self.proxy=GodArmProxy:ins()self.select_oneKeyIndex_map={}self:loadRes()self:regNote()
self:initLayout()end function dispose(self)if self.red_gold_effect_bg then self.red_gold_effect_bg:removeFromParentAndCleanup(true)
self.red_gold_effect_bg=nil end self.armBg=nil self:removeRes()self:removeNote()super.dispose(self)end
function loadRes(self)g.assetManager:loadRes("common/zhuangbeixilianTX")g.assetManager:loadRes("common/zhuangbeixilianTX_tihuan")
end function removeRes(self)g.assetManager:removeRes("common/zhuangbeixilianTX")g.assetManager:removeRes("common/zhuangbeixilianTX_tihuan")
end function initLayout(self)self.panel=g.baseJsonUI:new("UI_godarm_grow_realwash")self.panel_attr1=self.panel:getUIByName("Panel_attr1")
self.panel_attr3=self.panel:getUIByName("Panel_attr3")self.label_condition=self.panel:getUIByName("Label_condition")
self.label_explain=self.panel:getUIByName("Label_explain")self.button_cancel=self.panel:getUIByName("Button_cancel")
self.button_wash=self.panel:getUIByName("Button_wash")self.button_replace=self.panel:getUIByName("Button_replace")
self.button_lock=self.panel:getUIByName("Button_lock")self.panel_shenbing_xianshi=self.panel:getUIByName("Panel_shenbing_xianshi")
self.label_name=self.panel:getUIByName("Label_name")self.label_equip=self.panel:getUIByName("Label_equip")
self.label_class=self.panel:getUIByName("Label_class")self.label_type=self.panel:getUIByName("Label_type")
self.label_class_name=self.panel:getUIByName("Label_class_name")self.image_bg_attrwash=self.panel:getUIByName("Image_bg_attrwash")
self.label_cost=self.panel:getUIByName("Label_cost1")self.image_cost=self.panel:getUIByName("Image_cost1")
self.label_desc1=self.panel:getUIByName("Label_desc1")self.panel_red_gold_effect=self.panel:getUIByName("Panel_red_gold_effect")
g.util.addLabelStroke(self.label_name,ccc3(0,0,0))g.util.addLabelStroke(self.label_equip,ccc3(0,0,0))g.util.addLabelStroke(self.label_class,ccc3(0,0,0))
g.util.addLabelStroke(self.label_type,ccc3(0,0,0))g.util.addLabelStroke(self.label_class_name,ccc3(0,0,0))
self.panel:addEvent(self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())self:initTabButtons(1)
self:initAttrItem()self:initOneKeyIndex()end
function initOneKeyIndex(self)self["image_autowash_bg"]=self.panel:getUIByName("Image_autorewash_bg")self["image_autowash_on"]=self.panel:getUIByName("Image_autorewash_on")
self["label_autowash_des"]=self.panel:getUIByName("Label_autorewash")end
function updateOneKeyIndex(self)self["label_autowash_des"]:setText(oneKeyIndex_des_map[self.attr_index])
local color=ccc3(g.qualityColourConst.getColourByQualityId(oneKeyIndex_quality_map[self.attr_index]))self["label_autowash_des"]:setColor(color)
local b=self.select_oneKeyIndex_map[self.attr_index]self["image_autowash_on"]:setVisible(b or false)end
function regNote(self)regNotification(g.noteConst_TM.BAG_DATA_CHANGE,self.onBagChange,self)
regNotification(g.noteConst_TM.GODARM_REALWASH_SWAP_OK,self.onRealWashSwapOk,self)end
function removeNote(self)removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,self)removeNotification(g.noteConst_TM.GODARM_REALWASH_SWAP_OK,self)
end function onRealWashSwapOk(self)self:updateAttrItem()end
function onBagChange(self)self:updateUseRes()end
function createEventTable(self)local t={}t["Button_wash"]=function()self:onButtonWash()end t["Button_cancel"]=function()self:onButtonCancel()end
t["Button_replace"]=function()self:onButtonReplace()end t["Button_lock"]=function()self:onButtonLock()end
t["Button_attrshow"]=function()self:onButtonAttrShow()end t["Button_attrchange"]=function()self:onButtonAttrchange()end
t["Image_autorewash_bg"]=function()self:onAutoWashBg()end return t end
function createTabSound(self)local tab={}tab["Button_wash"]=58 tab["Button_cancel"]=58 tab["Button_replace"]=58
tab["Button_lock"]=58 tab["Button_attrchange"]=58 return tab end
function onAutoWashBg(self)local b=self.select_oneKeyIndex_map[self.attr_index]if(b)then self.select_oneKeyIndex_map[self.attr_index]=nil
else self.select_oneKeyIndex_map[self.attr_index]=true end self:updateOneKeyIndex()end
function initAttrItem(self)self.attr_item1=GodArmRealWashAttrItem:new()self.attr_item2=GodArmRealWashAttrItem:new()
self.panel_attr1:addChild(self.attr_item1)self.panel_attr3:addChild(self.attr_item2)end
function initTabButtons(self,index)local btn1=self.panel:getUIByName("Button_realwash_attr1")local btn2=self.panel:getUIByName("Button_realwash_attr2")
local btn3=self.panel:getUIByName("Button_realwash_attr3")local btn4=self.panel:getUIByName("Button_realwash_attr4")
self.tabButtons=TabButtonList:new()self.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
self.tabButtons:setAllDefaultSound()local btnList={btn1,btn2,btn3,btn4}self.btnList=btnList local btnMap={}
btnMap[btn1]=function()self:_tabBtnsHandler(1)end btnMap[btn2]=function()self:_tabBtnsHandler(2)end
btnMap[btn3]=function()self:_tabBtnsHandler(3)end btnMap[btn4]=function()self:_tabBtnsHandler(4)end self.tabButtons:setButtons(btnMap)
self.tabButtons:setBtnList(btnList)end
function setTabBtnListVisible(self)self.tabButtons:resetBtnVisible()local indexMap={}local wash_attr_num=self.item["realwash_attr_num"]
for index=1,4 do if(index>wash_attr_num)then indexMap[index]=true end end if(next(indexMap))then self.tabButtons:setBtnVisible(indexMap)
end end function _tabBtnsHandler(self,index)self.attr_index=index self:updateAttrItem()self:updateUseRes()
local des=string.format(lang("ui_2074"),self.proxy.godArm_realwash_config["wash_max_star"][self.attr_index],self.proxy.godArm_realwash_config["godarm_attr_name"][self.attr_index])
self.label_desc1:setText(des)local is_can_wash=self.item:isOpenRealWashAttr(index)self.button_wash:setTouchEnabled(is_can_wash)
if(is_can_wash)then g.util:shader(self.button_wash,0,true)else g.util:shader(self.button_wash,1,true)end
self:updateOneKeyIndex()end function checkLastWashId(self,callback)local last_wash_id=self.item:getLastRealWashId(self.attr_index)
if last_wash_id then local record=g.databaseManager_TM.godArmRealwashReader:getRowById(last_wash_id)local wash_mind_level=self.proxy.godArm_realwash_config["wash_mind_level"][self.attr_index]
if record["star"]>=wash_mind_level then local data={cancelCb=nil,sureCb=callback,tip1=string.format(lang("zyl_11"),record["star"]),
tip2=nil,spendNum=0,title=lang("zyl_12"),cancelBtnText=lang("zyl_13"),sureBtnText=lang("zyl_14")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)
else callback()end else callback()end end
function onButtonAttrchange(self)local wash_id=nil for i=1,4 do local last_wash_id=self.item:getLastRealWashId(i)
if(last_wash_id)then g.alertSuspend:showAlert(lang("translate_1086"))return end end g.moduleManager.open(g.panelNameConst_TM.godArmAttrTranslatePanel,self.item)
end function onButtonAttrShow(self)g.moduleManager.open(g.panelNameConst_TM.godArmWashNotePanel)end
function onButtonLock(self)local callback=function()self:updateLockButton()end if self.item:getIsLock()then
self.proxy:sendGodArmUnLock(self.item,callback)else self.proxy:sendGodArmLock(self.item,callback)end end
function updateLockButton(self)if not self.item:getIsLock()then self.button_lock:loadTextures("jsonUI/publicSource/button/public_button_realwash_lock1.png",nil,nil)
else self.button_lock:loadTextures("jsonUI/publicSource/button/public_button_realwash_lock2.png",nil,nil)
end end function onButtonWash(self)if(self.is_ban_button)then return end local callback=nil local b=self.select_oneKeyIndex_map[self.attr_index]
if(b)then local quality=self.oneKeyIndex_quality_map[self.attr_index]callback=function()local fun=function()
self.proxy:sendGodArmOneKeyRealWash(self.item,self.attr_index,quality,
function(ret)self:onWashFinish()g.moduleManager.open(g.panelNameConst_TM.godArmRealWashAutoResultPanel,ret)
end)end if(self.useType=="item"and self.proxy.is_close_heroWashAutoAlert)then fun()else local data={}data["callback"]=fun
data["cost_type"]=self.useType g.moduleManager.open(g.panelNameConst_TM.godArmRealWashAutoAlertPanel,data)
end end else callback=function()self.proxy:sendGodArmRealWash(self.item,self.attr_index,function()self:onWashFinish()end)
end end self:checkLastWashId(callback)end
function onWashFinish(self)self.is_ban_button=true if(g.openTest==false)then g.alertSuspend:showAlert(string.format(lang("shen_63"),self.item:getRealWashCount(self.attr_index)))
end self:updateAttrItem()g.uiEffectUtil:playArmature("zhuangbeixilianTX","zhuangbeixilianTX",ccp(0,0),1,self.image_bg_attrwash)
AudioEngine.playEffectByID(496)self.is_ban_button=nil end
function onButtonCancel(self)if(self.is_ban_button)then return end local last_wash_id=self.item:getLastRealWashId(self.attr_index)
if(last_wash_id)then self.proxy:sendGodArmRealWashCancel(self.item,self.attr_index,function()self:onWashFinish()end)
end end function onButtonReplace(self)local last_wash_id=self.item:getLastRealWashId(self.attr_index)if(last_wash_id)then
self.proxy:sendGodArmRealWashSave(self.item,self.attr_index,function()self:onWashSaveFinish()end)end end
function onWashSaveFinish(self)self.is_ban_button=true local finish_callback=function()FormationTipUtil:showFcTip()
self:updateAttrItem()self.is_ban_button=nil end g.uiEffectUtil:playArmature("zhuangbeixilianTX_tihuan",nil,ccp(0,0),1,self.image_bg_attrwash,nil,finish_callback)
g.uiEffectUtil:delayDoCallback(self.panel,1,function()AudioEngine.playEffectByID(497)end)g.uiEffectUtil:delayDoCallback(self.panel,40,function()AudioEngine.playEffectByID(498)end)
g.uiEffectUtil:delayDoCallback(self.panel,70,function()AudioEngine.playEffectByID(499)end)end
function updateAttrItem(self)local real_washId=self.item:getRealWashId(self.attr_index)local last_real_washId=self.item:getLastRealWashId(self.attr_index)
local open_wash_level=self.proxy.realwash_map[self.item["origin_quality"]][self.attr_index]local is_open_wash=self.item:isOpenRealWashAttr(self.attr_index)
self.attr_item1:setVisible(real_washId~=nil)self.attr_item1:setWashId(real_washId,is_open_wash)if(not is_open_wash and not real_washId)then
self.label_condition:setVisible(true)self.label_condition:setText(string.format(lang("ui_2075"),open_wash_level))
else self.label_condition:setVisible(false)end if(last_real_washId)then self.attr_item2:setVisible(true)
self.label_explain:setVisible(false)self.attr_item2:setWashId(last_real_washId,true)else self.attr_item2:setVisible(false)
self.label_explain:setVisible(true)end if(last_real_washId)then self.button_cancel:setVisible(true)self.button_replace:setVisible(true)
else self.button_cancel:setVisible(false)self.button_replace:setVisible(false)end end
function update(self,item)self.item=item local index=self:getFirstAttrIndex()self.tabButtons:setDefaultSelect(self.btnList[index])
self:_tabBtnsHandler(index)self:setTabBtnListVisible()self:updateLockButton()self:addArmBg()end
function getFirstAttrIndex(self)for index=1,4 do local id=self.item:getLastRealWashId(index)if(id)then return index end
end return 1 end function setItem(self,item)self:update(item)end
function addArmBg(self)if self.red_gold_effect_bg then self.red_gold_effect_bg:removeFromParentAndCleanup(true)
self.red_gold_effect_bg=nil end local effect_name=self.item["dbItem"]["red_gold_effect"]if effect_name then
self.red_gold_effect_bg=UIEffectUtil:playArmature(effect_name,nil,ccp(0,0),0,self.panel_red_gold_effect)
end if self.armBg then self.armBg:removeFromParentAndCleanup(true)self.armBg=nil end self.armBg=BaseItemBigIcon:new()
self.armBg:setPosition(ccp(100,100))self.armBg:setItemInfo(self.item)self.armBg:playFloat()self.panel_shenbing_xianshi:addChild(self.armBg)
self.label_name:setText(self.item:getNameWithUpgradeLevel())self.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(self.item.dbItem.quality)))
local heroInfo=self.item:getHeroInfo()if(heroInfo)then self.label_equip:setText(string.format(lang("pet_8"),heroInfo:getName()))
else self.label_equip:setText(" ")end self.label_class:setText(self.item["dbItem"]["item_class"])self.label_type:setText(g.armConst.getGodArmNameByType(self.item.dbItem.godarm_class))
end function updateUseRes(self)local wash_use=self.proxy.godArm_realwash_config["godarm_wash_money"][self.attr_index]
local use_item=self.proxy.godArm_realwash_config["godarm_wash_item"][self.attr_index]local has_num=g.mainData_TM.bagData:getNumByTempId(use_item[2])
local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(use_item[2],nil,g.databaseManager_TM and g.databaseManager_TM.smallIconReader)
if has_num>=use_item[3]then self.useType="item"if path then self.image_cost:loadTexture(path)end self.label_cost:setText(use_item[3])
else self.useType="money"self.image_cost:loadTexture(g.priceIconFactory_TM:getPriceIconPath(wash_use[1]))
self.label_cost:setText(wash_use[3])end end
end end,true)
_R("game/game_TM/modules_TM/godArm/component/GodArmUpgradeUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
GodArmProxy=_RT"godArm.GodArmProxy"
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
UIEffectUtil=_RU"UIEffectUtil"
godArmMainPanel=nil
panel=nil
_B(_M,"ctor",2198)
_BT(_M,"regNote",1430,"removeNote",841)
_B(_M,"initLayout",8358)
_BT(_M,"updateCost",8410)
_B(_M,"createEventTable",2646,"createTabSound",3377)
_BT(_M,"onButtonUpgrade",5057)
_B(_M,"setItem",708)
_BT(_M,"update",5566)
_B(_M,"onBagChange",181,"_addArmBg",8150)
function updateAttr(a)
Logger.showInfo("maxlv--%s",a.item:getMaxUpgradeLv())
local b=a.item:getUpgradeLevel()
local c=a.item:getUpgradeLevel()+1
a.tfd_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
a.tfd_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
local d,e=a.item:getMaxUpgradeLv()
local f=a.item:getAdvancedGift(c)
if f==nil or e==true then
a.pl_gift:setVisible(false)
else
a.pl_gift:setVisible(true)
local h=g.databaseManager_TM.herogiftReader:getRowById(f)
a.tfd_gift:setText("["..h["name"].."]"..h["des"])
end
a.tfd_name1:setText(a.item:getUpgradeName())
a.tfd_name2:setText(a.item:getUpgradeName(a.item:getUpgradeLevel()+1))
a.tfd_lv1:setText(a.item:getUpgradeLevel())
a.tfd_lv2:setText(a.item:getUpgradeLevel()+1)
if e==true then
a.tfd_name2:setText("MAX")
a.tfd_lv2:setText(a.item:getUpgradeLevel())
c=b
end
for i,j in ipairs(a.item:getUpgradeAttrList(b))do
local k=g.databaseManager.affixReader:getName(j[1])
a["label_attr"..i]:setText(string.format("%s",j[2]))
a["label_name"..i]:setText(string.format("%s:",k))
end
for l,m in ipairs(a.item:getUpgradeAttrList(c))do
local n=g.databaseManager.affixReader:getName(m[1])
a["label_attrAF"..l]:setText(string.format("%s",m[2]))
a["label_nameAF"..l]:setText(string.format("%s:",n))
end
end
_B(_M,"dispose",7582) end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmBookInfoItemAttr",function(...) module(...,_SU"BaseUI",_PS)GodArmBookData=g.mainData_TM.godArmBookData
_B(_M,"ctor",152,"initLayout",6055,"createInstance",239,"setData",7448) _BT(_M,"createItem",7815) end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmBookInfoItemGift",function(...) module(...,_SU"BaseUI",_PS)GodArmBookData=g.mainData_TM.godArmBookData
_B(_M,"ctor",152,"initLayout",6054,"createInstance",239)
_BT(_M,"setData",8139)
function createItem(a,b,c)
local d=g.databaseManager.affixReader
local e=g.databaseManager_TM.herogiftReader:getRowById(c[1])
local f
if c[3]then
f=ccc3(0x2f,0xf1,0x35)
else
f=ccc3(0xff,0xc8,0x5c)
end
local h=Layout:create()
h:setSize(CCSizeMake(100,100))
local i=Label:create()
i:setFontSize(22)
i:setColor(f)
i:setAnchorPoint(ccp(0,0))
i:setPosition(ccp(50,50))
i:setText(string.format(lang("translate_1119"),c[2]))
h:addChild(i)
local j=string.format("+%s",d:getShowValue(b,c))
local k=Label:create()
k:setFontSize(22)
k:setColor(f)
k:setAnchorPoint(ccp(0,0))
k:setPosition(ccp(300,50))
k:setText(string.format(lang("translate_1120"),e.name))
h:addChild(k)
local l=string.format("+%s",d:getShowValue(b,c))
local m=Label:create()
m:setFontSize(22)
m:setColor(f)
m:setAnchorPoint(ccp(0,0))
m:setPosition(ccp(50,0))
m:setText(e.des)
h:addChild(m)
return h
end end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmDarkGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
ArmDarkGoldUtil=_RT"armDarkGold.ArmDarkGoldUtil"
_B(_M,"ctor",152,"initLayout",3894)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=ArmDarkGoldUtil:getAttr(b.arm,b["rank"]-1,0)
local f=ArmDarkGoldUtil:getAttr(b.arm,b["rank"],0)
local h=#f
if h<5 and f[h][1]==9999999 then
f[5]=f[h]
f[h]=nil
end
for i=1,5 do
local j=f[i]
local k=a.panel:getUIByName("Image_jiantou"..i+2)
local l=a.panel:getUIByName("Label_attr_name"..i)
local m=a.panel:getUIByName("Label_attr_before"..i)
local n=a.panel:getUIByName("Label_attr_after"..i)
if j then
local o=j[1]
local p=j[2]
local q
if o==9999999 then
q=lang("translate_2327")
l:setText("")
m:setText("")
n:setText("")
k:setVisible(false)
else
q=g.databaseManager.affixReader:getName(o)
end
l:setText(q)
m:setText(e[o]or 0)
n:setText(p)
k:setVisible(true)
else
l:setText("")
m:setText("")
n:setText("")
k:setVisible(false)
end
l:setPositionY(l:getPositionY()-15*i)
m:setPositionY(m:getPositionY()-15*i)
n:setPositionY(n:getPositionY()-15*i)
k:setPositionY(k:getPositionY()-15*i)
end
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a.panel:getUIByName("Image_title1"):setVisible(false)
if h<5 then
local r=a.panel:getUIByName("Image_deco3")
r:setPositionY(r:getPositionY()-(h-5)*30)
local s=a.panel:getUIByName("Image_title1")
s:setPositionY(s:getPositionY()-(h-5)*30)
local t=a.panel:getUIByName("Image_deco4")
t:setPositionY(t:getPositionY()-(h-5)*30)
local u=a.panel:getUIByName("Label_attr_name5")
u:setPositionY(u:getPositionY()-(h-5)*30)
local v=a.panel:getUIByName("Label_attr_before5")
v:setPositionY(v:getPositionY()-(h-5)*30)
local w=a.panel:getUIByName("Image_jiantou7")
w:setPositionY(w:getPositionY()-(h-5)*30)
local x=a.panel:getUIByName("Label_attr_after5")
x:setPositionY(x:getPositionY()-(h-5)*30)
end
end
_B(_M,"createInstance",239) end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmInfoItemAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6330)
function setItem(a,b)
a.item=b
for c,d in ipairs(a.item.dbItem.base_ids)do
local e=g.databaseManager.affixReader:getName(d[1])
Logger.showInfo("PetInfoItemAttr--%s--%s",a.item.dbItem.base_ids,d)
a["label_attr"..c]:setText(string.format("%s",d[2]))
a["label_name"..c]:setText(string.format("%s:",e))
end
end
function setDbItem(a,b)
for c,d in ipairs(b.base_ids)do
local e=g.databaseManager.affixReader:getName(d[1])
a["label_attr"..c]:setText(string.format("%s",d[2]))
a["label_name"..c]:setText(string.format("%s:",e))
end
end
_B(_M,"update",706,"createInstance",239) end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmInfoItemUnion",function(...) module(...,_SU"BaseUI",_PS)
GodArmJiBanCell=_RT"godArm.component.attr.GodArmJiBanCell"
_cellHeight=104
_titleHeight=50
ImageArr={"publicSource/word/public_word_baowujiban.png","publicSource/word/public_word_zhuangbeijiban.png","publicSource/word/public_word_peishijiban.png"}
_B(_M,"createInstance",199,"ctor",1013,"init",6414,"setItem",7863,"setDbItem",7940) end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmInfoItemUpgrade",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6331)
function setItem(a,b)
a.item=b
Logger.showInfo("getUpgradeAttrList--%s",b:getUpgradeAttrList(b:getUpgradeLevel()))
for c,d in ipairs(b:getUpgradeAttrList(b:getUpgradeLevel()))do
local e=g.databaseManager.affixReader:getName(d[1])
a["label_attr"..c]:setText(string.format("%s",d[2]))
a["label_name"..c]:setText(string.format("%s:",e))
end
end
function setDbItem(a,b)
for c,d in ipairs(b["upgrade_add"])do
local e=g.databaseManager.affixReader:getName(d[1])
a["label_attr"..c]:setText(string.format("%s",d[2]))
a["label_name"..c]:setText(string.format("%s:",e))
end
end
_B(_M,"update",706,"createInstance",239) end)
_R("game/game_TM/modules_TM/godArm/component/attr/GodArmPurpleGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
ArmPurpleGoldUtil=_RT"armPurpleGold.ArmPurpleGoldUtil"
_B(_M,"ctor",152,"initLayout",3896)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=ArmPurpleGoldUtil:getAttr(b.arm,b["rank"]-1,0)
local f=ArmPurpleGoldUtil:getAttr(b.arm,b["rank"],0)
local h=#f
if h<5 and f[h][1]==9999999 then
f[5]=f[h]
f[h]=nil
end
for i=1,5 do
local j=f[i]
local k=a.panel:getUIByName("Image_jiantou"..i+2)
local l=a.panel:getUIByName("Label_attr_name"..i)
local m=a.panel:getUIByName("Label_attr_before"..i)
local n=a.panel:getUIByName("Label_attr_after"..i)
if j then
local o=j[1]
local p=j[2]
local q
if o==9999999 then
q=lang("ui_3583")
l:setText("")
m:setText("")
n:setText("")
k:setVisible(false)
else
q=g.databaseManager.affixReader:getName(o)
end
l:setText(q)
m:setText(e[o]or 0)
n:setText(p)
k:setVisible(true)
else
l:setText("")
m:setText("")
n:setText("")
k:setVisible(false)
end
l:setPositionY(l:getPositionY()-15*i)
m:setPositionY(m:getPositionY()-15*i)
n:setPositionY(n:getPositionY()-15*i)
k:setPositionY(k:getPositionY()-15*i)
end
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a.panel:getUIByName("Image_title1"):setVisible(false)
if h<5 then
local r=a.panel:getUIByName("Image_deco3")
r:setPositionY(r:getPositionY()-(h-5)*30)
local s=a.panel:getUIByName("Image_title1")
s:setPositionY(s:getPositionY()-(h-5)*30)
local t=a.panel:getUIByName("Image_deco4")
t:setPositionY(t:getPositionY()-(h-5)*30)
local u=a.panel:getUIByName("Label_attr_name5")
u:setPositionY(u:getPositionY()-(h-5)*30)
local v=a.panel:getUIByName("Label_attr_before5")
v:setPositionY(v:getPositionY()-(h-5)*30)
local w=a.panel:getUIByName("Image_jiantou7")
w:setPositionY(w:getPositionY()-(h-5)*30)
local x=a.panel:getUIByName("Label_attr_after5")
x:setPositionY(x:getPositionY()-(h-5)*30)
end
end
_B(_M,"createInstance",239) end)
_R("game/game_TM/modules_TM/godArm/component/GodArmRealWashAutoResultPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)
function ctor(self,options,args)super.ctor(self)self.ret=args self:initLayout()self:setOutSideClose(true)
end function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_autowash_result")self:addWidget(self.panel)
self.panel:getUIByName("Label_desc4"):setText(string.format(lang("translate_1025"),self.ret["refreshNum"]))
self.panel:getUIByName("Label_name"):setText(string.format(lang("translate_1025"),self.ret["refreshNum"]))
local record=g.databaseManager_TM.godArmRealwashReader:getRowById(self.ret["washId"])self.panel:getUIByName("Label_star"):setText(record["star"])
self.panel:getUIByName("Label_name"):setText(record["des"])local color=ccc3(g.qualityColourConst.getColourByQualityId(record["quality"]))
self.panel:getUIByName("Label_star"):setColor(color)self.panel:getUIByName("Label_name"):setColor(color)
self.panel:getUIByName("Label_star"):setPosition(ccp(80,-20))self.panel:getUIByName("Image_star"):setPosition(ccp(93,-20))
for i=1,2 do self["panel_cost"..i]=self.panel:getUIByName("Panel_cost"..i)self["label_cost"..i]=self.panel:getUIByName("Label_cost"..i)
self["Image_cost"..i]=self.panel:getUIByName("Image_cost"..i)end self.panel_cost1:setVisible(false)self.panel_cost2:setVisible(false)
local index=1 local info=self.ret["cost"]self["panel_cost"..index]:setVisible(true)local type,id,num=info[1],info[2],info[3]
if(type==4)then local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(id,nil,g.databaseManager_TM and g.databaseManager_TM.smallIconReader)
if path then self["Image_cost"..index]:loadTexture(path)end self["label_cost"..index]:setText(num)else
self["Image_cost"..index]:loadTexture(g.priceIconFactory_TM:getPriceIconPath(type))self["label_cost"..index]:setText(num)
end end function getName(self)return g.panelNameConst_TM.godArmRealWashAutoResultPanel end
end end,true)
