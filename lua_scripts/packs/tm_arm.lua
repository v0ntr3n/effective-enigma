local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/arm/ArmExtMainPanel",function(...) module(...,_SM"arm.ArmExtMainPanel",_PS)
ArmInfoUIAdapter=_RT"arm.component.ArmInfoUIAdapter"
ArmStrengthUIAdapter=_RT"arm.component.ArmStrengthUIAdapter"
ArmAdvanceUIAdapter=_RT"arm.component.ArmAdvanceUIAdapter"
ArmWashUIAdapter=_RT"arm.component.ArmWashUIAdapter"
ArmRuneUIAdapter=_RT"arm.component.ArmRuneUIAdapter"
BaoWuAdvanceUIAdapter=_RT"arm.component.BaoWuAdvanceUIAdapter"
BaoWuStrengthUIAdapter=_RT"arm.component.BaoWuStrengthUIAdapter"
AwakeInfoUIAdapter=_RT"arm.component.AwakeInfoUIAdapter"
AwakeAdvanceUIAdapter=_RT"arm.component.AwakeAdvanceUIAdapter"
ArmProxy=_RT"arm.ArmProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationUtil=_RT"heroFormation.FormationUtil"
ArmRedProxy=_RT"armRed.ArmRedProxy"
ArmGoldProxy=_RT"armGold.ArmGoldProxy"
ArmDarkGoldProxy=_RT"armDarkGold.ArmDarkGoldProxy"
ArmPurpleGoldProxy=_RT"armPurpleGold.ArmPurpleGoldProxy"
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
ArmTrayGoldProxy=_RT"armTrayGold.ArmTrayGoldProxy"
FormationProxy=_RT"formation.FormationProxy"
ArmEvolveProxy=_RT"armEvolve.ArmEvolveProxy"
_enableGildAndIronGold=false
function initLayout(a)
super.initLayout(a)
a._btn_gildGold:setVisible(false)
a._img_gildGold_red:setVisible(false)
end
function initResouceUI(a)
a._resourcesUI=a.ResourcesFreeCombineUI:new()
if(ArmConst.isAwake(a.arm_type))then
a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,305001},g.priceTypeConst.COPPER})
else
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
end
local b=a._resourcesUI:getOriginalY()
a._resourcesUI:setPositionY(b+10)
a:addChild(a._resourcesUI)
end
function changeResouceUI(a,b)
if(ArmConst.isAwake(a.arm_type))then
a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,305001},g.priceTypeConst.COPPER})
else
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
end
if b==1 and(ArmConst.isArm(a.arm_type))then
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.TOWER_COIN,{g.priceTypeConst.ITEM,15103}})
end
end
function initButtons(a,b)
super.initButtons(a,b)
a._btn_wash:setVisible(false)
a._btn_rune:setVisible(false)
end
_B(_M,"checkCanWash",6,"checkCanRune",6)
function updateShowChange(a,...)
super.updateShowChange(a,...)
a._btn_gildGold:setVisible(false)
end
function createTabSound(a)
local b=super.createTabSound(a)
b["Button_gildGold"]=nil
return b
end
function createEventTable(a)
local b=super.createEventTable(a)
b["Button_gildGold"]=nil
b["Button_ironGold"]=nil
return b
end end)
_R("game/game_TM/modules_TM/arm/ArmProxy",function()return function(...) module(...,_SM"arm.ArmProxy",_PS)
_M=getfenv(1)
local _BaseProxyTM=require("core.BaseProxy_TM")
_getMainData=_BaseProxyTM._getMainData
_getDatabaseManager=_BaseProxyTM._getDatabaseManager
_getNetwork=_BaseProxyTM._getNetwork
_getOpenSwitchData=_BaseProxyTM._getOpenSwitchData
_ins=nil
_B(_M,"ins",3539)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
ItemFactory=require("game.game_TM.struct_TM.item.ItemFactory")
function sendRuneUpRequest(a,b,c,d)
if not a:isCanRuneUp(b,c)then
return
end
g.network:sendMsg("tmForge.upgradeRune",
function(a)
b.runeId=b.runeId+1
b:_calculateAttr()
b:_setCalculateFlag()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.NOTE_RUNE_ARM_CHANGE,b)
d()
end,
{b.id})
end
function checkRuneReset(a,b)
if b.runeId<=0 then
g.alertSuspend:showAlert(lang("translate_2490"))
return
end
local c=b.runeId
local d={}
local e=g.databaseManager.runeArmReader:getAllIds()
for f,h in ipairs(e)do
local i=g.databaseManager.runeArmReader:getRowById(h)
if h<=c then
local j=i.rune_cost_item
for k=1,#j do
d[j[k]]=(d[j[k]]or 0)+i.rune_cost_num[k]
end
end
end
local l={}
for m,n in pairs(d)do
table.insert(l,{g.priceTypeConst.ITEM,m,n})
end
local o={type=4,quality=nil}
local p=function()
g.network:sendMsg("tmRefinery.rebornRune",function(a)
b.runeId=0
b:_calculateAttr()
b:_setCalculateFlag()
if b:getArmInfo()then b:getArmInfo():_calculateAttr()end
FormationTipUtil:showFcTip()
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,l)
sendNotification(g.noteConst_TM.NOTE_RUNE_ARM_RESET)
sendNotification(g.noteConst_TM.NOTE_RUNE_ARM_CHANGE,b)
end,{b.id})
end
g.moduleManager.open(g.panelNameConst_TM.getRewardTip,{l,p,o})
end
function sendTreasureAdvance5Request(a,b)
if(b==nil)then return end
if not a:checkTreasureAdvanceRequest(b,true)then
return
end
g.network:sendMsg(g.netConst_TM.CS_FORGE_UPGRADE_TREASURE5,
function(c,d)
a:onTreasureUpgrade5Response(c,d,b)
end,
{b.id})
return true
end
function onTreasureUpgrade5Response(a,b,c,d)
local e=d["templateId"]
local f=d["progress_level"]
local h=b["level"]
local i=0
for j=f,h-1 do
i=i+g.databaseManager_TM.treasureInfoReader:getTreasureAdvanceCoin(e,j)
local k=g.databaseManager_TM.treasureInfoReader:getTreasureAdvanceItems(e,j)
for l,m in pairs(k)do
local n=m["id"]
local o=m["num"]
a._baowu_advance_cost_items=a._baowu_advance_cost_items or{}
local p=a._baowu_advance_cost_items[n]
if not p then
p=a:getTreasureMaterialNum(n,d)or 0
end
a._baowu_advance_cost_items[n]=math.max(p-o,0)
end
end
g.mainData_TM.userdata:delCopper(i)
d:setProgressLevel(h)
sendNotification(g.noteConst_TM.ARM_ADVANCE_OK,d)
end
function sendAwakeArmUpgrade10Request(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_FORGE_UPGRADE_AWAKE10,
function(d,e)
a:onAwakeArmUpgrade10Response(d,e,b,c)
end,
{b.id})
end
function onAwakeArmUpgrade10Response(a,b,c,d,e)
local f=b["level"]
local h=0
for i=d.progress_level+1,f do
h=h+d["dbItem"]["progress_copper_cost"][i]
end
d:setProgressLevel(f)
g.mainData_TM.userdata:delCopper(h)
sendNotification(g.noteConst_TM.AWAKE_ARM_ADVANCE_OK,d)
end end end,true)
_R("game/game_TM/modules_TM/arm/ArmSelectAwakeItem",function(...) module(...,seeall("game.game_TM.modules_TM.arm.ArmSelectItem"),_PS)
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ctor",2672,"initLayout",7486,"setArmLabelLevel",2158)
function addArmHandler(a)
if(a.arm["dbItem"]==nil)then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=a.arm["id"]})
if(a.callback_close)then a.callback_close()end
return
end
local b=a.arm.type
if(b==1 or b==2 or b==3 or b==4)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3,true)==false)then
return
end
elseif(b==5 or b==6)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_56,true)==false)then
return
end
elseif(b==7)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55,true)==false)then
return
end
end
if(a.arm["formationPos"]==nil)then
a:_nextGuideStep()
a.proxy:sendAddArmingRequest(a.formationPos,a.arm.type,a.arm)
else
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return true end
a.proxy:sendTransferArmingRequset(a.arm["formationPos"],a.formationPos,a.arm.type)
end
end end)
_R("game/game_TM/modules_TM/arm/ArmSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")
FormationProxy=_RT"formation.FormationProxy"
ArmUtil=_RT"arm.ArmUtil"
arm=nil
formationPos=nil
callback_close=nil
_B(_M,"ctor",4943,"initLayout",7596,"createEventTable",4194,"createTabSound",1319)
_BT(_M,"onTouchIcon",4356)
function addArmHandler(a)
if(a.arm["dbItem"]==nil)then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=a.arm["id"]})
if(a.callback_close)then a.callback_close()end
return
end
local b=a.arm.type
if(b==1 or b==2 or b==3 or b==4)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3,true)==false)then
return
end
elseif(b==5 or b==6)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_56,true)==false)then
return
end
elseif(b==7)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55,true)==false)then
return
end
end
if(a.arm["formationPos"]==nil)then
a:_nextGuideStep()
a.proxy:sendAddArmingRequest(a.formationPos,a.arm.type,a.arm)
else
a.proxy:sendTransferArmingRequset(a.arm["formationPos"],a.formationPos,a.arm.type)
end
end
_B(_M,"setLinkData",7513,"setRecordLabelLevel",36,"setArmLabelLevel",4296,"setData",8117,"addIcon",5617,"addAttr",3627,"createAttribute",6882,"dispose",1546,"createInstance",239,"getGuideEquipBtn",78,"_nextGuideStep",1772,"regNextStep",561) _BT(_M,"createLabel",7671) end)
_R("game/game_TM/modules_TM/arm/BaoWuQuickStrengthPanel",function()return function(...) module(...,_SU"BasePanel",_PS)ArmProxy=_RT"arm.ArmProxy"FormationUtil=_RT"heroFormation.FormationUtil"SpiritItemIcon=require"game.game_TM.struct_TM.itemIcon.SpiritItemIcon"item=nil is_select_zi=nil is_select_cheng=nil select_num=nil select_material=nil
_B(_M,"ctor",6714)
_BT(_M,"initMateril",4424,"initLayout",8335)
_B(_M,"createEventTable",7286,"createTabSound",6466,"onButtonConfirm",5695,"onButtonCancel",143,"onButtonChgMax",1802,"onButtonChgMin",1902)
_BT(_M,"onButtonChg",7830)
_B(_M,"updateMaterilaNum",2764,"getNum",3259)
_BT(_M,"getName",367)
_B(_M,"calNum",4560)
_BT(_M,"calOnceExpLimit",6276)
_B(_M,"clear",2)
if not _patchedV1192_6_BaoWuQuickStrengthTM then _patchedV1192_6_BaoWuQuickStrengthTM=true local type,tonumber,tostring,pairs,ipairs,next,pcall=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall function updateSelectMaterial(a)local b,c=a:calNum(a.select_num or 0)a.label_num1:setText(string.format("%s/%s",b,a.itemMax1 or 0))a.label_num2:setText(string.format("%s/%s",c,a.itemMax2 or 0))local d={}if b~=0 then local e=g.mainData_TM.bagData:getItemByTempId(181001)or{}local f=b for h,i in ipairs(e)do if f<=i.num then d[i]=f break else d[i]=i.num f=f-i.num end end end if c~=0 then local j=g.mainData_TM.bagData:getItemByTempId(181002)or{}local k=c for l,m in ipairs(j)do if k<=m.num then d[m]=k break else d[m]=m.num k=k-m.num end end end a._add_level=0 local n=0 local o=0 for p,q in pairs(d)do for r=1,q do local s=p and p.dbItem or{}local t=tonumber(s.enhance_provide_cost_copper)or 0 n=n+t local u=tonumber(s.enhance_provide_exp)or 0 local v=tonumber(p.reinforce_exp)or 0 o=o+u+v end end a.label_cost:setText(tostring(n))a.label_exp:setText(o)if a._arm==nil then a.baoWuMatrialMap=d return end local w,x=a._arm:getReinforceExp()if o>0 then local y=a._arm:getReinforceMax()local z=a._arm.dbItem.en_id local A=w local B=(g.databaseManager_TM and g.databaseManager_TM.levelUpExpReader or g.databaseManager.levelUpExpReader)local C=o while C>0 do local D=tonumber(B:getNextLevelNeedExpById(z,A))or 0 if D<=0 then break end if x+C>=D then C=C+x-D if A>=y then A=y C=0 else A=A+1 end x=0 else C=0 end end a._add_level=A-w a.label_level2:setText(string.format("%d",A))else a.label_level2:setText(string.format("%d",w))end a.baoWuMatrialMap=d end end end end,true)
_R("game/game_TM/modules_TM/arm/component/ArmAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)ArmProxy=_RT"arm.ArmProxy"BaseItemIcon=require"game.game_TM.struct_TM.itemIcon.MaterialIcon"TemplateItem=require"game.game_TM.struct_TM.item.TemplateItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArmAttCell=_RT"arm.component.ArmAttCell"ArmAdvanceExpCell=_RT"arm.component.ArmAdvanceExpCell"LayerManager=require"game.manager.LayerManager"FormationTipUtil=_RT"heroFormation.FormationTipUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"UIEffectUtil=require"ui.UIEffectUtil"_time_last=nil _proxy=nil _arm=nil _is_touched=nil _marterial_items=nil _marterial_nums=nil _cur_material_id=nil _all_cost_material_ids=nil _cur_exp=nil _max_exp=nil _cur_level=nil _limit_level=nil _used_num=nil _add_level=nil _have_items=nil _is_play_effect=nil _cur_click_tag=nil _lst_exp_info=nil _bag_is_update=nil _lst_send_success=nil
_BT(_M,"addNoter",3448,"removeNoter",2372)
_B(_M,"dispose",6356)
function ctor(a)a._proxy=ArmProxy:ins()a._multimes_times=10 a._cur_click_tag=0 a._bag_is_update=true a._lst_send_success=true a:addNoter()a:initLayout()end
_B(_M,"initLayout",8337,"setArm",1227,"removeArm",6635,"addArm",5192,"setAttr",4084) _BT(_M,"updateBaseInfoLayer",8169,"getNeedAttData",7552)
_BT(_M,"refreshMaterial",6271,"initMaterialItems",8383)
_B(_M,"updateMaterialItems",7218,"onAdvanceOk",8305,"playProgressEffect",598,"getAdvanceExpByLevel",4529,"playAdvanceCostFlyEffect",1860,"bagUpdate",1644,"startSendServer",2934,"onAdvanceBtnHandler",5204,"onAdvanceTimesBtnHandler",4068,"createEventTable",4002,"createTabSound",3092,"playMaterialEffect",2,"playMaterialIconEffect",36,"playBlightAction",2,"playFlyExpEffect",1385,"showMultiClickTip",5697,"updateExp",7328,"updateAttr",4548)
_BT(_M,"timeUpdate",8366)
_B(_M,"endTimeUpdate",6057,"timeFinished",3194) end)
_R("game/game_TM/modules_TM/arm/component/ArmAttCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil _is_animation=nil
_BT(_M,"addNoter",3447,"removeNoter",2371)
_B(_M,"dispose",3146,"ctor",6939,"setData",3007,"setAddAttVisible",1847,"playAddAttAction",5998,"stopAddAttAnction",2565,"receiveVisibleNoter",1609,"receivePlayNoter",2997) _BT(_M,"updateCell",7308) end)
_R("game/game_TM/modules_TM/arm/component/ArmInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ArmProxy=_RT"arm.ArmProxy"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmDetailCell=_RU"itemsTipsUI.arm.components.ArmDetailCell"
ArmRuneInfoCell=_RU"itemsTipsUI.arm.components.ArmRuneInfoCell"
ArmRuneSuitCell=_RU"itemsTipsUI.arm.components.ArmRuneSuitCell"
ArmDetailSuitCell=require("game.game_TM.ui_TM.itemsTipsUI.arm.components.ArmDetailSuitCell")
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=require("game.game_TM.ui_TM.itemsTipsUI.arm.components.ArmJiBanPanel")
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
ArmWashInfoPanel=_RU"itemsTipsUI.arm.components.ArmWashInfoPanel"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
ArmMasterGongmingCell=_RU"itemsTipsUI.arm.components.ArmMasterGongmingCell"
ArmConst=_RC"ArmConst"
FormationProxy=_RT"formation.FormationProxy"
ArmGoldAttrItemGift=_RT"armGold.component.ArmGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RT"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmPurpleGoldAttrItemGift=_RT"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmPurpleGoldSuitTipsSkillItem=_RT"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RT"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RT"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RT"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
ArmTrayGoldSuitTipsSkillItem=_RT"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"
ArmTrayGoldSuitTipsAttrItem=_RT"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"
_arm=nil
_proxy=nil
_B(_M,"dispose",2193,"ctor",1394,"initLayout",2903,"setArm",1227,"removeArm",1301,"addArm",2526)
function updateListView(a)
local b,c
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
b=ArmConst.ARM_MASTER_TR
c=ArmConst.ARM_MASTER_TP
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
b=ArmConst.ARM_MASTER_AR
c=ArmConst.ARM_MASTER_AP
end
a._baseCell=ArmDetailCell:new()
local d=string.format("%s:",lang("strength_level"))
a._baseCell:setButtonStatus(true)
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE and a._arm.dbItem.en_id==nil then
a._baseCell:setData(a._arm["attrMap"],nil,d,0,a._arm:getArmInfo(),b)
else
local e=nil
if(a._is_other_view)then
e=string.format("%s/%s",a._arm.reinforce_level,FormationProxy:ins().heroFormationInfo:getArmReinforceMax(a._arm["type"]))
else
e=string.format("%s/%s",a._arm.reinforce_level,a._arm:getReinforceMax())
end
a._baseCell:setData(a._arm["attrMap"],nil,d,e,a._arm:getArmInfo(),b)
end
a._list_view:pushBackCustomItem(a._baseCell)
if(a._arm.dbItem.if_progress or 0)==1 then
local f=string.format("%s%s",lang("advance"),lang("hero_shuxing"))
local h=string.format("%s:",lang("advance_level"))
local i=ArmDetailCell:new()
i:setButtonStatus(true)
local j=nil
if(a._is_other_view)then
j=string.format("%s/%s",a._arm.progress_level,FormationProxy:ins().heroFormationInfo:getArmProgressMax(a._arm["type"]))
else
j=string.format("%s/%s",a._arm.progress_level,a._arm:getProgressMax())
end
i:setData(a._arm["progress_attrMap"],f,h,j,
a._arm:getArmInfo(),c)
a._list_view:pushBackCustomItem(i)
end
if(ArmConst.isArm(a._arm["type"])and a._arm["dbItem"]["quality"]>=6)then
local k=ArmStarMasterCell:new()
k:setData(a._arm:getArmInfo(),5)
a._list_view:pushBackCustomItem(k)
local l=ArmMasterGongmingCell:new()
l:setData(a._arm:getArmInfo(),9)
a._list_view:pushBackCustomItem(l)
if(a._arm["dbItem"]["quality"]>=7)then
local m=ArmMasterGongmingCell:new()
m:setData(a._arm:getArmInfo(),15)
a._list_view:pushBackCustomItem(m)
end
elseif(ArmConst.isTreasure(a._arm.dbItem["type"])and a._arm["dbItem"]["quality"]>=6)then
local n=ArmStarMasterCell:new()
n:setData(a._arm:getArmInfo(),6)
a._list_view:pushBackCustomItem(n)
local o=ArmMasterGongmingCell:new()
o:setData(a._arm:getArmInfo(),10)
a._list_view:pushBackCustomItem(o)
if(a._arm["dbItem"]["quality"]>=7)then
local p=ArmMasterGongmingCell:new()
p:setData(a._arm:getArmInfo(),14)
a._list_view:pushBackCustomItem(p)
end
end
if(ArmConst.isArm(a._arm["type"]))then
local q=ArmMasterGongmingCell:new()
q:setData(a._arm:getArmInfo(),8)
a._list_view:pushBackCustomItem(q)
elseif(ArmConst.isTreasure(a._arm.dbItem["type"]))then
local r=ArmMasterGongmingCell:new()
r:setData(a._arm:getArmInfo(),11)
a._list_view:pushBackCustomItem(r)
end
if(false)then
if(a._arm.dbItem["star_add"]and#a._arm.dbItem["star_add"]>0)then
local s=lang("armRed_3")
local t=lang("armRed_3")
local u=ArmDetailCell:new()
u:setButtonStatus(true)
local v=string.format("%s/%s",a._arm.star_level,#a._arm["dbItem"]["star_cost"])
u:setData(a._arm["star_attrMap"],s,t,v)
a._list_view:pushBackCustomItem(u)
end
end
if a._arm.currentWashId then
local w=ArmWashInfoPanel:new()
w:setData(a._arm.currentWashId,a._arm:canWash())
a._list_view:pushBackCustomItem(w)
end
if a._arm.dbItem.suit_id then
local x,y=a._arm:getCurSuit()
local z=ArmDetailSuitCell:new()
if g.armConst.ARMSUIT_COMPAT_ISOPEN then
local A,B,C=a._arm:getCurSuitOfCompat()
z:setDataOfCompat(A,B,C)
else
z:setData(a._arm:getSuitAttr(),a._arm.suit_record.suit_items,x,y)
end
a._list_view:pushBackCustomItem(z)
end
if#a._arm.dbItem.strength_gift>0 then
local D=TreasureGiftPanel:new()
D:setData(a._arm.dbItem.strength_gift,lang("arm_1"),a._arm.reinforce_level,lang("arm_3"))
a._list_view:pushBackCustomItem(D)
end
if#a._arm.dbItem.advanced_gift>0 then
local E=TreasureGiftPanel:new()
E:setData(a._arm.dbItem.advanced_gift,lang("arm_2"),a._arm.progress_level,lang("arm_3"))
a._list_view:pushBackCustomItem(E)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_89))then
if ArmConst.isArm(a._arm.dbItem["type"])then
if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0 then
local F=ArmStarGiftCell:new()
F:setData(a._arm.dbItem,a._arm.star_rank)
a._list_view:pushBackCustomItem(F)
end
end
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_91))then
if ArmConst.isTreasure(a._arm.dbItem["type"])then
if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0 then
local G=ArmStarGiftCell:new()
G:setDataByTreasure(a._arm.dbItem,a._arm.star_level,a._arm.progress_level)
a._list_view:pushBackCustomItem(G)
end
end
end
local H=a._arm.dbItem.gold_gift
if(H and#H>0)then
local I=ArmGoldAttrItemGift:new()
I:setData(H,a._arm.gold_rank)
a._list_view:pushBackCustomItem(I)
end
local J=a._arm.dbItem.darkGold_gift
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_143)and J and#J>0)then
local K=ArmDarkGoldAttrItemGift:new()
local L
K:setData(J,a._arm.darkGold_rank,L)
a._list_view:pushBackCustomItem(K)
end
if ArmConst.isArm(a._arm["type"])then
local M=a._arm.dbItem.purpleGold_gift
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_166)and M and#M>0)then
local N=ArmPurpleGoldAttrItemGift:new()
N:setData(M,a._arm.purpleGold_rank)
a._list_view:pushBackCustomItem(N)
end
elseif ArmConst.isTreasure(a._arm["type"])then
local O=a._arm.route
local P=a._arm.dbItem["purpleGold_gift"..O]
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_170)and P and#P>0)then
local Q=ArmPurpleGoldAttrItemGift:new()
Q:setData(P,a._arm.purpleGold_rank)
a._list_view:pushBackCustomItem(Q)
end
end
if false and g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_185)and a._arm.dbItem.after_purpleGold
and g.itemFactory_TM:getRecord(a._arm.dbItem.after_purpleGold).colorGoldsuit_skill_id then
a:addSuperSuit()
elseif g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_166)and a._arm.dbItem.after_purpleGold
and g.itemFactory_TM:getRecord(a._arm.dbItem.after_purpleGold).purpleGoldsuit_base_id then
a:addPurpleGoldSuit()
end
if a._arm:isTrayGoldMax()and a._arm.dbItem.trayGold_union1 and#a._arm.dbItem.trayGold_union1>0 then
local R=ArmJiBanPanel:new()
local S=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
S=string.format("%s%s",lang("treasure"),S)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
S=string.format("%s%s",lang("equip"),S)
end
R:setData(a._arm.dbItem.trayGold_union1,S)
a._list_view:pushBackCustomItem(R)
elseif a._arm:isColorGoldMax()and a._arm.dbItem.colorGold_union1 and#a._arm.dbItem.colorGold_union1>0 then
local T=ArmJiBanPanel:new()
local U=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
U=string.format("%s%s",lang("treasure"),U)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
U=string.format("%s%s",lang("equip"),U)
end
T:setData(a._arm.dbItem.colorGold_union1,U)
a._list_view:pushBackCustomItem(T)
elseif a._arm:isPurpleGoldMax()and a._arm.dbItem.purpleGold_union1 and#a._arm.dbItem.purpleGold_union1>0 then
local V=ArmJiBanPanel:new()
local W=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
W=string.format("%s%s",lang("treasure"),W)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
W=string.format("%s%s",lang("equip"),W)
end
V:setData(a._arm.dbItem.purpleGold_union1,W)
a._list_view:pushBackCustomItem(V)
elseif a._arm:isDarkGoldMax()and a._arm.dbItem.darkGold_union and#a._arm.dbItem.darkGold_union>0 then
local X=ArmJiBanPanel:new()
local Y=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
Y=string.format("%s%s",lang("treasure"),Y)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
Y=string.format("%s%s",lang("equip"),Y)
end
X:setData(a._arm.dbItem.darkGold_union,Y)
a._list_view:pushBackCustomItem(X)
elseif#a._arm.dbItem.union_hero>0 then
local Z=ArmJiBanPanel:new()
local aa=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
aa=string.format("%s%s",lang("treasure"),aa)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
aa=string.format("%s%s",lang("equip"),aa)
end
Z:setData(a._arm.dbItem.union_hero,aa)
a._list_view:pushBackCustomItem(Z)
end
local ab=ArmDetailInfoCell:new()
ab:setData(a._arm.dbItem.des or"")
a._list_view:pushBackCustomItem(ab)
end
function addPurpleGoldSuit(a)
local b=g.itemFactory_TM:getRecord(a._arm.dbItem.after_purpleGold or a._arm.dbItem.id)
local c={}
if a._arm.formationPos then
local d=g.mainData_TM.heroFormationData:getArmInfo(a._arm.formationPos)
for e=1,4 do
local f=d:getArm(e)
if f then
table.insert(c,{dbItem=f.dbItem})
end
end
end
local h=b.purpleGoldsuit_skill_id
local i=b.purpleGoldsuit_base_id
local j=0
local k=0
for l,m in ipairs(c)do
if m.dbItem.purpleGoldsuit_skill_id==h and m.dbItem.quality>=9 then
j=j+1
end
if m.dbItem.purpleGoldsuit_base_id==i and m.dbItem.quality>=9 then
k=k+1
end
end
local n=g.databaseManager.suitReader:getRowById(h)
local o=n.lock_num
local p=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a._list_view:pushBackCustomItem(p)
for q,r in ipairs(o)do
for s,t in ipairs(n["super_herogift"..q])do
local u=ArmPurpleGoldSuitTipsSkillItem:new()
u:setData({record=g.databaseManager.herogiftReader:getRowById(t),suitNum=r,isActivated=j>=r})
a._list_view:pushBackCustomItem(u)
end
end
local v=g.databaseManager.suitReader:getRowById(i)
local w=v.lock_num
local x={}
for y,z in ipairs(w)do
x[z]={v["astAttr"..y],v["super_astAttr"..y]}
end
p=ArmPurpleGoldSuitTipsAttrItem:new()
p:setDataInfo(x,k,i)
a._list_view:pushBackCustomItem(p)
end
function addSuperSuit(a)
local b=g.itemFactory_TM:getRecord(a._arm.dbItem.after_purpleGold or a._arm.dbItem.id)
local c={}
local d=g.mainData_TM.heroFormationData:getArmInfo(a._arm.formationPos)
local e=b.purpleGoldsuit_skill_id
local f=b.purpleGoldsuit_base_id
local h=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a._list_view:pushBackCustomItem(h)
local i=g.databaseManager.suitReader:getRowById(e)
local j=i.lock_num
for k,l in ipairs(j)do
for m,n in ipairs(i["super_herogift"..k])do
local o=ArmPurpleGoldSuitTipsSkillItem:new()
local p=d and d.superSuitSkillMap[l]and d.superSuitSkillMap[l][1]==e
o:setData({record=g.databaseManager.herogiftReader:getRowById(n),suitNum=l,isActivated=p==true})
a._list_view:pushBackCustomItem(o)
end
end
e=b.colorGoldsuit_skill_id
i=g.databaseManager.suitReader:getRowById(e)
j=i.lock_num
for q,r in ipairs(j)do
for s,t in ipairs(i["super_herogift"..q])do
local u=ArmColorGoldSuitTipsSkillItem:new()
local v=d and d.superSuitSkillMap[r]and d.superSuitSkillMap[r][1]==e
u:setData({record=g.databaseManager.herogiftReader:getRowById(t),suitNum=r,isActivated=v==true})
a._list_view:pushBackCustomItem(u)
end
end
if a._arm:isColorGoldMax()then
e=a._arm.dbItem.trayGoldsuit_skill_id
i=g.databaseManager.suitReader:getRowById(e)
j=i.lock_num
for w,x in ipairs(j)do
for y,z in ipairs(i["super_herogift"..w])do
local A=ArmTrayGoldSuitTipsSkillItem:new()
local B=d and d.superSuitSkillMap[x]and d.superSuitSkillMap[x][1]==e
A:setData({record=g.databaseManager.herogiftReader:getRowById(z),suitNum=x,isActivated=B==true})
a._list_view:pushBackCustomItem(A)
end
end
end
local C=g.databaseManager.suitReader:getRowById(f)
local D=C.lock_num
local E={}
for F,G in ipairs(D)do
E[G]={C["astAttr"..F],C["super_astAttr"..F]}
end
local H={}
if d then
for I=1,4 do
local J=false
for K,L in pairs(d.superSuitAttrMap)do
if L[I]and L[I][1]==f then
J=true
break
end
end
H[I]=J
end
end
h=ArmPurpleGoldSuitTipsAttrItem:new()
h:setDataInfo(E,H,f)
a._list_view:pushBackCustomItem(h)
f=b.colorGoldsuit_base_id
C=g.databaseManager.suitReader:getRowById(f)
D=C.lock_num
local M={}
for N,O in ipairs(D)do
M[O]={C["astAttr"..N],C["super_astAttr"..N]}
end
local P={}
if d then
for Q=1,4 do
local R=false
for S,T in pairs(d.superSuitAttrMap)do
if T[Q]and T[Q][1]==f then
R=true
break
end
end
P[Q]=R
end
end
h=ArmColorGoldSuitTipsAttrItem:new()
h:setDataInfo(M,P,f)
a._list_view:pushBackCustomItem(h)
if a._arm:isColorGoldMax()then
f=a._arm.dbItem.trayGoldsuit_base_id
C=g.databaseManager.suitReader:getRowById(f)
D=C.lock_num
local U={}
for V,W in ipairs(D)do
U[W]={C["astAttr"..V],C["super_astAttr"..V]}
end
local X={}
if d then
for Y=1,4 do
local Z=false
for aa,ab in pairs(d.superSuitAttrMap)do
if ab[Y]and ab[Y][1]==f then
Z=true
break
end
end
X[Y]=Z
end
end
h=ArmTrayGoldSuitTipsAttrItem:new()
h:setDataInfo(U,X,f)
a._list_view:pushBackCustomItem(h)
end
end end)
_R("game/game_TM/modules_TM/arm/component/AwakeAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BaseItemSlot=require"game.game_TM.ui_TM.slot.BaseItemSlot"ArmProxy=_RT"arm.ArmProxy"ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"UIEffectUtil=require"ui.UIEffectUtil"FormationTipUtil=_RT"heroFormation.FormationTipUtil"AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"baowujinglian_1="common/baowujinglian_1"baowujinglian_ui_1="common/baowujinglian_ui_1"arm=nil isBtnClickValid=nil armExtMainPanel=nil
_B(_M,"ctor",5287)
function setArm(a,b)a.arm=b a:update()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_armAndTreasure_awakeArm"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._button_auto=a.panel:getUIByName"Button_auto"a._button_auto:setVisible(true)a.label_level=a.panel:getUIByName"Label_level"a.label_next_level=a.panel:getUIByName"Label_next_level"a.label_talent=a.panel:getUIByName"Label_talent"a.image_frame1=a.panel:getUIByName"Image_frame1"a.image_frame2=a.panel:getUIByName"Image_frame2"a.label_name1=a.panel:getUIByName"Label_name1"a.label_name2=a.panel:getUIByName"Label_name2"a.label_num1=a.panel:getUIByName"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.label_cost=a.panel:getUIByName"Label_cost"a.label_attr_name1=a.panel:getUIByName"Label_att_name1"a.label_attr_value1=a.panel:getUIByName"Label_att_value1"a.label_attr_add1=a.panel:getUIByName"Label_att_add1"a.label_attr_name2=a.panel:getUIByName"Label_att_name2"a.label_attr_value2=a.panel:getUIByName"Label_att_value2"a.label_attr_add2=a.panel:getUIByName"Label_att_add2"a.panel:getUIByName"Button_progress":enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)for b=1,4 do a["label_attr_name"..b]=a.panel:getUIByName("Label_att_name"..b)a["label_attr_value"..b]=a.panel:getUIByName("Label_att_value"..b)a["label_attr_add"..b]=a.panel:getUIByName("Label_att_add"..b)end a.panel_talent=a.panel:getUIByName"Panel_talent"a.label_max=a.panel:getUIByName"Label_max"a.label_max:setVisible(false)a.slot1=BaseItemSlot:new()a.slot1:regUi(a.image_frame1)a.slot2=BaseItemSlot:new()a.slot2:regUi(a.image_frame2)end
_B(_M,"updateMax",2708,"update",4854) _BT(_M,"updateNormal",7555)
_BT(_M,"isProgressLimit",3601)
_B(_M,"clearAttr",4162,"updateCost",7812) _BT(_M,"updateAttr",7482)
_BT(_M,"updateItemCost",7965)
_B(_M,"updateLabelNum",7689)
function createEventTable(a)local b={}b.Button_progress=function()a:onButtonProgress()end b.Button_auto=function()a:onButtonProgressAuto()end b.Image_frame1=function()a:onTouchSlot(1)end b.Image_frame2=function()a:onTouchSlot(2)end b.Button_shuoming=function()a:onButtonShuoming()end return b end
function createTabSound(a)local b={}b.Button_progress=2 b.Button_auto=2 b.Image_frame1=58 b.Image_frame2=58 b.Button_shuoming=58 return b end
_BT(_M,"regNote",3452,"removeNote",2375,"onButtonShuoming",1417)
_B(_M,"updateButtonChange",2)
_BT(_M,"onButtonChange",7694)
function onAdvanceOK(a)a:update()local b=a.arm:getAdvancedGift(a.arm.progress_level)if b then g.moduleManager.open(g.panelNameConst_TM.awakeArmAdvanceOk,{arm=a.arm,type=1,oldLevel=a.oldLevel})a.isBtnClickValid=true elseif a.arm.progress_level==a.arm.dbItem.exclusive_level then g.moduleManager.open(g.panelNameConst_TM.awakeArmAdvanceOk,{arm=a.arm,type=2,oldLevel=a.oldLevel})a.isBtnClickValid=true else a:playBezier(a.oldLevel)end a.oldLevel=nil end
function playBezier(a,b)a:playEffect(b)end
_B(_M,"playEffect",4556)
_BT(_M,"onTouchSlot",5334)
_B(_M,"onBagChange",181)
_BT(_M,"dispose",2106,"onButtonProgress",8050)
function onButtonProgressAuto(a)if a.isBtnClickValid==false then return end if a.proxy:checkAwakeArmUpgradeRequest(a.arm,true)==false then return end if a.proxy.hide_awakeAdvanceTip==false then local b=a.arm.progress_level+1 local c=a.arm.dbItem.progress_item_cost[b]local d=a.arm.dbItem.progress_item_cost_number[b]if d[1]>0 then local e=c[1]local f=g.itemFactory_TM:getRecord(e)local h,i=a.proxy:getAwakeArmUpgradeMaterialNum(e,a.arm.dbItem)if i<d[1]then local j=(d[1]-i)*a.arm.dbItem.universal_awake_id[1][2]g.moduleManager.open(g.panelNameConst_TM.awakeAdvanceTip,{awake=a.arm.dbItem,item=f,num=j,callback=function()a.proxy:sendAwakeArmUpgrade10Request(a.arm,a.copper_cost)end})return end end end a.isBtnClickValid=false a.oldLevel=a.arm.progress_level a.proxy:sendAwakeArmUpgrade10Request(a.arm,a.copper_cost)end
if not _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_arm_component_AwakeAdvanceUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_arm_component_AwakeAdvanceUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/baowujinglian_1"g.assetManager:loadRes"common/baowujinglian_ui_1"end function removeRes(a)g.assetManager:removeRes"common/baowujinglian_1"g.assetManager:removeRes"common/baowujinglian_ui_1"end end end)
_R("game/game_TM/modules_TM/arm/component/AwakeArmAdvanceOkPanel",function()return function(...) module(...,_SM"arm.component.AwakeArmAdvanceOkPanel",_PS)
_M=getfenv(1)
local _HeroProgressOkTM=_RT"heroFormation.component.HeroProgressOkPanel"
for _,_fn in ipairs({"addArmature","addArmatureShadow","addLihuiSprite","addSound","clear","close","ctor","dispose","getGuideName","guideClear","guideProcess","initLayout","loadRes","onPlayVictoryFinish","playAction","playAction12","playEffect","playFcTip","playLabelRoll","removeRes"})do
if _HeroProgressOkTM[_fn]~=nil then _M[_fn]=_HeroProgressOkTM[_fn]end
end
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
function parseArgs(a,b)
a.arm=b["arm"]
a.type=b["type"]
a.oldLevel=b["oldLevel"]or a.arm["progress_level"]-1
end
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(a.arm["dbItem"]["quality"])
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=a.arm["progress_level"]
a.labelName1:setText(string.format(lang("arm_10"),a.oldLevel))
a.labelName2:setText(string.format(lang("arm_10"),e))
a.haveGift=true
if(a.type==TYPE_GIFT)then
local f=a.arm:getAdvancedGift(e)
local h=g.databaseManager.herogiftReader:getRowById(f)
a.des=h["des"]
a.label_unlock:setText(h["name"])
a.label_des:setText(" ")
elseif(a.type==TYPE_AWAKE)then
local i=math.min(5,#a.arm["dbItem"]["exclusive_ids"])
local j=""
for k=1,i do
local l=a.arm["dbItem"]["exclusive_ids"][k]
local m=g.databaseManager.heroReader:getRowById(l)
j=j..m["name"]
if(k<i)then j=j.."、"end
end
a.label_unlock:setText(lang("arm_11"))
a.des=j
a.label_des:setText(" ")
end
a.attr_add={}
for n=1,4 do
local o=a[string.format("label_attrName%s",n)]
local p=a[string.format("label_attrBefore%s",n)]
local q=a[string.format("label_attrAfter%s",n)]
local r=a[string.format("label_num%s",n)]
local s=a[string.format("image_point%s",n)]
local t=a[string.format("image_add%s",n)]
local u=a.arm["dbItem"]["progress_add"][n]
if(u)then
local v=u[1]
local w,x=g.databaseManager.affixReader:getShowValue(u[1],u[2]*(a.oldLevel)*a.arm["value_per"]),g.databaseManager.affixReader:getShowValue(u[1],u[2]*e*a.arm["value_per"])
local y=g.databaseManager.affixReader:getName(v)
o:setText(y)
p:setText(w)
q:setText(x)
r:setText(0)
a.attr_add[n]=x-w
else
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
r:setVisible(false)
s:setVisible(false)
t:setVisible(false)
end
end
end end end,true)
_R("game/game_TM/modules_TM/arm/component/AwakeInfoUIAdapter",function(...) module(...,seeall("game.game_TM.modules_TM.arm.component.ArmInfoUIAdapter"),_PS)
ArmJiBanPanel=require("game.game_TM.ui_TM.itemsTipsUI.arm.components.ArmJiBanPanel")
AwakeDetailProgressCell=_RU"itemsTipsUI.awake.components.AwakeDetailProgressCell"
AwakeDetailCell=_RU"itemsTipsUI.awake.components.AwakeDetailCell"
AwakeDetailInfoCell=_RU"itemsTipsUI.awake.components.AwakeDetailInfoCell"
AwakeArmPanel=require("game.game_TM.ui_TM.itemsTipsUI.awake.components.AwakeArmPanel")
AwakeGiftPanel=_RU"itemsTipsUI.awake.components.AwakeGiftPanel"
FormationProxy=_RT"formation.FormationProxy"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
ArmGoldAttrItemGift=_RT"armGold.component.ArmGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RT"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmPurpleGoldAttrItemGift=_RT"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
function updateListView(a)
a._baseCell=AwakeDetailCell:new()
a._baseCell:setData(a._arm["attrMap"])
a._list_view:pushBackCustomItem(a._baseCell)
local b=a._arm.dbItem.if_progress or 0
if b>0 then
local c=AwakeDetailProgressCell:new()
c:setCallback(function(b)a:onJump(b)end)
local d=nil
if(a._is_other_view)then
d=string.format("%s/%s",a._arm.progress_level,FormationProxy:ins().heroFormationInfo:getArmProgressMax(a._arm["type"]))
else
d=string.format("%s/%s",a._arm.progress_level,a._arm:getProgressMax())
end
c:setData(a._arm["progress_attrMap"],lang("arm_15"),d)
a._list_view:pushBackCustomItem(c)
c:setButtonStatus(true)
end
if#a._arm.dbItem.exclusive_ids>0 then
local e=AwakeArmPanel:new()
e:setData(a._arm.dbItem.exclusive_ids,a._arm.progress_level,a._arm:isEnableAwakeArm())
a._list_view:pushBackCustomItem(e)
end
if#a._arm.dbItem.advanced_gift>0 then
local f=AwakeGiftPanel:new()
f:setData(a._arm.dbItem.advanced_gift,lang("arm_16"),a._arm.progress_level)
a._list_view:pushBackCustomItem(f)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_92))then
if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0 then
local h=ArmStarGiftCell:new()
h:setDataByAwake(a._arm.dbItem,a._arm.star_level,a._arm.progress_level)
a._list_view:pushBackCustomItem(h)
end
end
if(a._arm["dbItem"]["quality"]==6)then
local i=ArmMasterGongmingCell:new()
i:setData(a._arm:getArmInfo(),12)
a._list_view:pushBackCustomItem(i)
end
local j=a._arm.dbItem.gold_gift
if(j and#j>0)then
local k=ArmGoldAttrItemGift:new()
k:setData(j,a._arm.gold_rank)
a._list_view:pushBackCustomItem(k)
end
local l=a._arm.dbItem.darkGold_gift
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_140)and
a._arm.dbItem.darkGold_open==1 and l and#l>0)then
local m=ArmDarkGoldAttrItemGift:new()
m:setData(l,a._arm.darkGold_rank)
a._list_view:pushBackCustomItem(m)
end
local n=a._arm.route
local o=a._arm.dbItem["purpleGold_gift"..n]
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_164)and o and#o>0)then
local p=ArmPurpleGoldAttrItemGift:new()
p:setData(o,a._arm.purpleGold_rank)
a._list_view:pushBackCustomItem(p)
end
if a._arm:isTrayGoldMax()and a._arm.dbItem.trayGold_union1 and#a._arm.dbItem.trayGold_union1>0 then
local q=ArmJiBanPanel:new()
q:setData(a._arm.dbItem.trayGold_union1,lang("arm_17"))
a._list_view:pushBackCustomItem(q)
elseif a._arm:isColorGoldMax()and a._arm.dbItem.colorGold_union1 and#a._arm.dbItem.colorGold_union1>0 then
local r=ArmJiBanPanel:new()
r:setData(a._arm.dbItem.colorGold_union1,lang("arm_17"))
a._list_view:pushBackCustomItem(r)
elseif a._arm:isPurpleGoldMax()and a._arm.dbItem.purpleGold_union1 and#a._arm.dbItem.purpleGold_union1>0 then
local s=ArmJiBanPanel:new()
s:setData(a._arm.dbItem.purpleGold_union1,lang("arm_17"))
a._list_view:pushBackCustomItem(s)
elseif a._arm:isDarkGoldMax()and a._arm.dbItem.darkGold_union and#a._arm.dbItem.darkGold_union>0 then
local t=ArmJiBanPanel:new()
t:setData(a._arm.dbItem.darkGold_union,lang("arm_17"))
a._list_view:pushBackCustomItem(t)
elseif#a._arm.dbItem.union_hero>0 then
local u=ArmJiBanPanel:new()
u:setData(a._arm.dbItem.union_hero,lang("arm_17"))
a._list_view:pushBackCustomItem(u)
end
local v=AwakeDetailInfoCell:new()
v:setData(a._arm.dbItem.des or"")
a._list_view:pushBackCustomItem(v)
end end)
_R("game/game_TM/modules_TM/arm/component/BaoWuAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)ArmProxy=_RT"arm.ArmProxy"BaseItemIcon=require"game.game_TM.struct_TM.itemIcon.MaterialIcon"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArmAttCell=_RT"arm.component.ArmAttCell"BaseItemIcon=require"game.game_TM.struct_TM.itemIcon.MaterialIcon"TemplateItem=require"game.game_TM.struct_TM.item.TemplateItem"FormationTipUtil=_RT"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"_proxy=nil _arm=nil _cost_item_nums=nil _forhead_item_nums=nil _cost_icons=nil _cost_icon_labels=nil _is_play_effect=nil _cur_level=nil _limit_level=nil _bag_is_update=nil _lst_send_success=nil
_BT(_M,"addNoter",3448,"removeNoter",2372)
_B(_M,"dispose",6771,"ctor",5289)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_armAndTreasure_treasureStrength_0"a.panel:addEvent(a:createEventTable())local b=a.panel:getUIByName"Button_advance"b:setTitleText(lang"advance")b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)local c=a.panel:getUIByName"Label_level_name"c:setText(lang"advance_level"..":")local d=a.panel:getUIByName"Label_levelMax"d:setText(lang"advance_limit_level")a.panel:getUIByName"Label_cost_name":setText(lang"consume")a._lb_level=a.panel:getUIByName"Label_level"a._lb_next_level=a.panel:getUIByName"Label_next_level"a._lb_cost=a.panel:getUIByName"Label_cost"a._img_cost_icon=a.panel:getUIByName"Image_cost"a._list_view=a.panel:getUIByName"ListView_att"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,ArmAttCell,45,5,1,200,0)a._img_arrow=a.panel:getUIByName"Image_point"a._button_auto=a.panel:getUIByName"Button_auto"a._button_auto:setVisible(true)a.panel:addTouchBeginSoundMap(a:createTabSound())a._img_gift=a.panel:getUIByName"Image_talent"a._lb_arm_gift=a.panel:getUIByName"Label_talent"end
_B(_M,"removeArm",5496,"cleanCostItems",5203,"setArm",1227,"addArm",5141) _BT(_M,"updateBaseInfoLayer",8102)
_BT(_M,"initCostItems",8405)
_B(_M,"bagUpdate",5785) _BT(_M,"setAttr",7711)
function onAdvanceOk(a,b)a._in_advance_req=nil a._is_play_effect=true for c,d in pairs(a._cost_item_nums)do local e=a._forhead_item_nums[c]a._forhead_item_nums[c]=e-d end a._arm=b.data a._proxy:setIsTreasureUpdate(true)local f={}for h,i in pairs(a._cost_icons)do table.insert(f,i)end local j if a.oldLevel then j=a._arm.progress_level-a.oldLevel end local k=function()if a.armExtMainPanel then local b=function()if a.armExtMainPanel then local b=a._arm:getProgressAdd(j or 1)a.armExtMainPanel:playAdvanceSucessEffect(j or 1,b,function()local b=function()a.armExtMainPanel:setIsPlayEffect()end a.armExtMainPanel:playShowGiftAndMaster(1,0,0,b)end)end end a.armExtMainPanel:playAdvanceEffect(b)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)end a:addArm()a._is_play_effect=nil end if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(true)end k()if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(false)end a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a.oldLevel=nil end
_B(_M,"playMaterialEffect",7089,"playAdvanceCostFlyEffect",7942,"playArrowEffect",6048)
function onButtonAdvanceAuto(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end a.oldLevel=a._arm.progress_level a._in_advance_req=true local b=a._proxy:sendTreasureAdvance5Request(a._arm)if b then a._lst_send_success=nil a._bag_is_update=nil else a._in_advance_req=nil a.oldLevel=nil end end
_B(_M,"onButtonAdvance",5634)
function createEventTable(a)local b={}b.Button_advance=function()a:onButtonAdvance()end b.Button_auto=function()a:onButtonAdvanceAuto()end return b end
function createTabSound(a)local b={}b.Button_advance=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_auto=g.soundConst.SOUND_UI_NORMAL_CLICK return b end end)
_R("game/game_TM/modules_TM/arm/component/BaoWuStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)ArmProxy=_RT"arm.ArmProxy"TreasureMaterialSlot=_RT"arm.component.TreasureMaterialSlot"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArmAttCell=_RT"arm.component.ArmAttCell"FormationTipUtil=_RT"heroFormation.FormationTipUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"UIEffectUtil=require"ui.UIEffectUtil"_arm=nil _proxy=nil _max_matrial_num=5 _matrial_temp=nil _is_animation=nil _add_level=nil _is_play_effect=nil _lst_exp_info=nil _lst_send_success=nil _bag_is_update=nil _cur_click_tag=nil
_BT(_M,"addNoter",3449,"removeNoter",2374)
_B(_M,"dispose",7271,"ctor",5946,"initLayout",8289,"getMaterialSlot",2178,"creatMaterialSlot",3629,"initMaterialSlot",4593,"removeArm",6230,"setArm",1227)
function addArm(a)a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:removeArm()if not a._arm then return end local b,c,d=a._arm:getReinforceExp()a._lst_exp_info={}a._lst_exp_info[1]=b a._lst_exp_info[2]=c a._lst_exp_info[3]=d a._lb_level:setText(string.format("%d",b))a._lb_cost:setText"0"local e=c.."/"..d a._progress_bar:setPercent(c/d*100)a._lb_exp:setText(e)a._progress_add_bar:setPercent(0)local f,h=a._arm:getNextStrengthGift()if f then a._img_gift:setVisible(true)local i=g.databaseManager.herogiftReader:getRowById(f)local j=string.format(lang"arm_gift_lock_level",h)local k=string.format("【%s】%s (%s)",i.name,i.des,j)a._lb_arm_gift:setText(k)else a._img_gift:setVisible(false)end a:playPlusAction(true)a:setAttr()sendNotification(g.noteConst_TM.ARM_ADD_ATT_VISIBLE,false)end
_B(_M,"addMateril",7333,"removeMateril",7016,"clearMaterial",4859) _BT(_M,"setAttr",7586)
_BT(_M,"calculateMaterilCost",8210)
_B(_M,"setMaterialCloseVisible",4137,"onReinforceOk",8256,"bagUpdate",104,"playProgressEffect",598,"getStrengthExpByLevel",4530,"onButtonStrengthHandler",4928)
_BT(_M,"quickLevelup",7751,"autoAddMaterial",7943,"mSlotHandler",7265)
_B(_M,"createEventTable",7275,"createTabSound",6468)
_BT(_M,"stopAnimation",6140,"startAnimation",3914)
_B(_M,"getAddAnimation",5457,"playPlusAction",36,"playMaterialEffect",2,"playAdvanceCostFlyEffect",746,"refreshStrengthButton",5100) end)
_R("game/game_TM/modules_TM/arm/component/ArmWashResultPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)ArmProxy=require("game.game_TM.modules_TM.arm.ArmProxy")
_data=nil function dispose(self)self._proxy=nil self._data=nil super.dispose(self)end
function ctor(self,options,args)super.ctor(self)self._proxy=ArmProxy:ins()self._data=args self:dataReady()
end function dataReady(self)self:initLayout()self:updateLayout()self:setOutSideClose(true)end
function initLayout(self)self._panel=g.baseJsonUI:new("UI_armAndTreasure_autowash_result")self:addWidget(self._panel)
local array={"Label_desc2","Label_desc4","Label_desc5","Label_cost1","Label_cost2","Label_attr",
"Label_name","Label_star"}for _,name in pairs(array)do local lb_des=self._panel:getUIByName(name)g.util.addLabelStroke(lb_des)
end self._lb_wash_times=self._panel:getUIByName("Label_desc4")self._img_cost_1=self._panel:getUIByName("Image_cost1")
self._img_cost_2=self._panel:getUIByName("Image_cost2")self._lb_cost_1=self._panel:getUIByName("Label_cost1")
self._lb_cost_2=self._panel:getUIByName("Label_cost2")self._lb_attr=self._panel:getUIByName("Label_name")
self._lb_star=self._panel:getUIByName("Label_star")end
function updateLayout(self)local wash_num=self._data.washNum self._lb_wash_times:setText(wash_num..lang("translate_440"))
local id=self._data.lastWashId local db_reader=g.databaseManager.armWashReader:getRowById(id)local value=""
if#db_reader["attr"]>0 then value=g.databaseManager.affixReader:getShowValue(db_reader["attr"][1][1],db_reader["attr"][1][2])
elseif#db_reader["per_attr"]>0 then value=string.format("%s%%",db_reader["per_attr"][1][2]/100)end local str=string.format("%s + %s",db_reader["name"],value)
self._lb_attr:setText(str)local starNum=db_reader["star"]self._lb_star:setText(starNum)local color=ccc3(g.qualityColourConst.getColourByQualityId(db_reader["quality"]))
self._lb_star:setColor(color)self._lb_attr:setColor(color)local cost=self._data["cost"]local img_array={self._img_cost_1,self._img_cost_2}
local label_array={self._lb_cost_1,self._lb_cost_2}local length=2 local index=1 for type,info in pairs(cost)do
local cost_type=tonumber(type)for key,value in pairs(info)do if index<=length then local label=label_array[index]
local img=img_array[index]img:setVisible(true)if cost_type==g.priceTypeConst.ITEM then local item_id=tonumber(key)
local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(item_id)if path then img:loadTexture(path)
end else img:loadTexture(g.priceIconFactory:getPriceIconPath(cost_type))end label:setText(value)index=index+1
end end end if index<=length then for i=index,length do local label=label_array[index]local img=img_array[index]
img:setVisible(false)label:setText(" ")end end end
function clickOutSideHandler(self)self:close()end
function createEventTable(self)local t={}return t end
function createTabSound(self)local t={}return t end
function getName(self)return g.panelNameConst_TM.armWashResultPanel end
end end,true)
