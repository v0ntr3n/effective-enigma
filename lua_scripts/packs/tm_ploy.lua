local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/ploy/PloyBookPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PloyBookCell=_RT"ploy.component.PloyBookCell"
PloyProxy=_RT"ploy.PloyProxy"
PAGE_OF_QUALITY={[4]=1,[5]=2,[6]=3}
QUALITY_OF_PAGE={[1]=4,[2]=5,[3]=6}
_BT(_M,"getName",461)
_B(_M,"dispose",3430)
_BT(_M,"regNoter",3463,"unregNoter",2384)
_B(_M,"ctor",5775,"_initLayout",7064)
_BT(_M,"createTabEvent",5894)
_B(_M,"createTabSound",4376,"_initListView",3783,"_initButtons",7562)
function onPage(a,b)a.page=b a:update()end
_BT(_M,"update",6598) end)
_R("game/game_TM/modules_TM/ploy/PloyDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
PloyProxy=_RT"ploy.PloyProxy"
PloyInfoUIAdapter=_RT"ploy.component.PloyInfoUIAdapter"
PloyIconEffect=_RT"ploy.component.PloyIconEffect"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
TabButtonList=_RU"TabButtonList"
FormationUtil=_RT"heroFormation.FormationUtil"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
TYPE_DEFAULT=0
TYPE_FORMATION=1
TYPE_PREVIEW=2
PAGE_INFO=1
currentAdapterClass=nil
adapterInsMap=nil
adapterMap={}
adapterMap[PAGE_INFO]=PloyInfoUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
_B(_M,"clear",7345,"ctor",6791,"dataReady",4154,"addEffect",5724,"addResourceUI",4650) _BT(_M,"addSpine",8014)
_BT(_M,"addNoter",3464,"removeNoter",2380)
_B(_M,"loadRes",2922,"removeRes",2924,"initLayout",8223,"createTabSound",6067,"createEventTable",6757)
_BT(_M,"onButtonGet",4495)
_B(_M,"onButtonCompose",2908)
_BT(_M,"onButtonProgress",1721,"onButtonChange",7183)
_B(_M,"onButtonTakeOff",2738,"setItem",1552)
_BT(_M,"update",8429)
_B(_M,"updateChangeRedPoint",1214,"update_name",2,"_addPloyBg",5798)
function setPage(a)a:showUIAdapter(a.page)end
_B(_M,"initTabButtons",8003,"_tabBtnsHandler",1503,"setTabBtnListVisible",6433,"showUIAdapter",5126,"getUIAdapter",5974,"bagUpdate",1565,"updateRedPoint",4359,"closeHandler",1210,"initQueue",4117,"leftHandler",4070,"rightHandler",4069,"touchChangePloy",6637,"updatePloyAdvanceView",191)
_BT(_M,"getName",462) end)
_R("game/game_TM/modules_TM/ploy/PloyItem",function(...) module(...,seeall("lib.Class"),_PS)
progress_level=nil
attrMap=nil
attr_show_map=nil
isActivate=nil
formationPos=nil
_B(_M,"ctor",3426)
function setDbItem(a,b)a.dbItem=b a:initSkill()end
_B(_M,"initSkill",4151,"getCurrentSkill",4361,"getNextSkills",4640,"getUnlockSkillCurrentLevel",2816,"setLevel",1247,"getMaxLevel",536,"getNextLevel",2577) _BT(_M,"getSkillDes",5381,"getLastSkillDes",5453)
_BT(_M,"getAttrAdd",5454,"getAttrAddCurrent",4699)
_B(_M,"getNextCost",2972,"isProgressLimit",878)
_BT(_M,"_calculateAttr",7473)
_B(_M,"bindFormationPos",2994,"unbindFormationPos",2737) end)
_R("game/game_TM/modules_TM/ploy/PloyMainPanel",function(...) module(...,_SM"ploy.PloyMainPanel",_PS)
PloySlotCell=_RT"ploy.component.PloySlotCell"
PloyProxy=_RT"ploy.PloyProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
FormationUtil=_RT"heroFormation.FormationUtil"
PloyIconEffect=_RT"ploy.component.PloyIconEffect"
PloyDetailInfoCell=_RT"ploy.component.PloyDetailInfoCell"
PloyAttrDetailCell=_RT"ploy.component.PloyAttrDetailCell"
PloyInfoItemSkill=_RT"ploy.component.PloyInfoItemSkill" end)
_R("game/game_TM/modules_TM/ploy/PloyProgressPanel",function(...) module(...,_SU"BasePanel",_PS)
PloyProxy=_RT"ploy.PloyProxy"
PloyStrengthAttrs=_RT"ploy.component.PloyStrengthAttrs"
PloyProgressSkillItem=_RT"ploy.component.PloyProgressSkillItem"
_BT(_M,"getName",463)
_B(_M,"dispose",1694,"ctor",5134)
_BT(_M,"regNoter",1432,"unregNoter",841)
_B(_M,"_initLayout",7647,"clearCellAttrs",3923,"createCellAttrs",4047)
_BT(_M,"update",7993)
_B(_M,"updateSkill",6460) _BT(_M,"updateAttr",7994)
_BT(_M,"_creatEventTb",5702)
_B(_M,"_creatEventSoundTb",1216,"onUpdate",179) end)
_R("game/game_TM/modules_TM/ploy/PloyProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.ployData}end
function ployProgressUp(a,b,c)
if not a:isPloyCanProgressUp(b,true)then
return
end
g.network:sendMsg(g.netConst_TM.CS_PLOY_LEVEL_UP,function()
a:onPloyProgressUp(b,c)
end,{b})
end
_BT(_M,"onPloyProgressUp",5777,"isPloyCanProgressUp",7760,"isPloyCanCompose",7156)
function ployCompose(a,b,c)
if not a:isPloyCanCompose(b,true)then
return
end
g.network:sendMsg(g.netConst_TM.CS_PLOY_COMPOSE,function()
local a=g.mainData_TM.ployData.ployItemMap[b]
a.isActivate=true
g.alertSuspend:showAlert(lang("translate_2103"))
g.mainData_TM.ployData:setCalculateFlag()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.NOTE_PLOY_UPDATE)
if c then
c()
end
end,{b})
end
function sendAddPloy(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_PLOY_EQUIP,function(a,d)
g.mainData_TM.ployData:setPloy(c,b)
sendNotification(g.noteConst_TM.NOTE_PLOY_UPDATE)
sendNotification(g.noteConst_TM.NOTE_PLOY_FORMATION)
FormationTipUtil:showFcTip()
end,{b,c})
end
function sendRemovePloy(a,b)
g.network:sendMsg(g.netConst_TM.CS_PLOY_REMOVE,function(a,c)
g.mainData_TM.ployData:setPloy(nil,b)
sendNotification(g.noteConst_TM.NOTE_PLOY_UPDATE)
sendNotification(g.noteConst_TM.NOTE_REMOVE_PLOY_OK)
sendNotification(g.noteConst_TM.NOTE_PLOY_FORMATION)
FormationTipUtil:showFcTip()
end,{b})
end
function sendTransPloy(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_PLOY_TRANS,function(a,d)
local e=g.mainData_TM.ployData.slots
local f=g.mainData_TM.ployData.ployItemMap[e[b]]
local h=g.mainData_TM.ployData.ployItemMap[e[c]]
g.mainData_TM.ployData:setPloy(h and h.dbItem.id,b)
g.mainData_TM.ployData:setPloy(f and f.dbItem.id,c)
sendNotification(g.noteConst_TM.NOTE_PLOY_UPDATE)
sendNotification(g.noteConst_TM.NOTE_PLOY_FORMATION)
FormationTipUtil:showFcTip()
end,{b,c})
end end)
_R("game/game_TM/modules_TM/ploy/PloySelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
PloyItemIcon=require("game.game_TM.struct_TM.itemIcon.PloyItemIcon")
PloyProxy=_RT"ploy.PloyProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
_B(_M,"ctor",4212,"initLayout",7735,"createEventTable",4195,"createTabSound",2274)
_BT(_M,"onTouchIcon",3906)
_B(_M,"addItemHandler",5854,"addProgressLevelStar",5602,"setData",7785,"addIcon",5467,"addAttr",3627,"createAttribute",6882,"dispose",2,"createInstance",239) _BT(_M,"createLabel",7671) end)
_R("game/game_TM/modules_TM/ploy/component/PloyAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=40
_B(_M,"createInstance",199,"ctor",1013,"init",3898,"setData",7623)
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
d:setText(lang("translate_1060")..g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(140)
f:addChild(e)
return f
end
function createLabel(a,b,c)
local d=g.baseJsonUI:new("UI_ploy_main_attr")
local e=d:getUIByName("Label_attrName")
local f=d:getUIByName("Label_attr")
e:setText(lang("translate_1060")..g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
f:setText(g.databaseManager.affixReader:getShowValue(b,c))
return d
end end)
_R("game/game_TM/modules_TM/ploy/component/PloyBookCell",function(...) _PloyProxy=_RT"ploy.PloyProxy"
module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jm1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jm2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jm3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jm4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jm5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jm6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jm7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jm8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jm9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jm10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jm11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jm12.png"
}
ColorMap2={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jmBg1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jmBg2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jmBg3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jmBg4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jmBg5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jmBg6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jmBg7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jmBg8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jmBg9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jmBg10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jmBg11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jmBg12.png"
}
_data=nil
_B(_M,"ctor",8032,"createTabEvent",2662,"createTabSound",1993)
_BT(_M,"setData",5136)
function addSkill(a,b)
if not a.uiSkill then
a.uiSkill=g.baseJsonUI:new("UI_ploy_icon_skillItem")
a.uiSkill:setSize(CCSize(220,400))
a.listView:pushBackCustomItem(a.uiSkill)
a.lbSkill=a.uiSkill:getUIByName("Label_2")
a.lbSkill:setPositionY(400)
end
a.lbSkill:setText(b)
end
function setStatus(a)
local b=a.item.dbItem.name
local c=a.item.dbItem.big_pic
a.imgFrame:loadTexture(ColorMap[a.item.dbItem.quality])
a.imgFrameBg:loadTexture(ColorMap2[a.item.dbItem.quality])
a.labelName:setText(b)
local d=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem["quality"]))
a.labelName:setColor(d)
local e=string.format("%s/%s.png",g.resPathConst.Icon,c)
a.imgBeauty:loadTexture(e)
if a.isActivate then
g.util:shader(a.imgBeauty,1,false)
else
g.util:shader(a.imgBeauty,0,false)
end
a.labelLv:setText(a.item.progress_level..lang("arm_26"))
if a.item.formationPos then
a.imgSlotBg:setVisible(true)
a.labelSlot:setText(string.format(lang("translate_4400"),a.item.formationPos))
else
a.imgSlotBg:setVisible(false)
a.labelSlot:setText("")
end
if not a.item.isActivate then
g.util:shader(a.panel,1)
a.imgLvBg:setVisible(false)
a.labelLv:setVisible(false)
a.imgLock:setVisible(true)
else
g.util:shader(a.panel,0)
a.imgLvBg:setVisible(true)
a.labelLv:setVisible(true)
a.imgLock:setVisible(false)
end
a:addSkill(a.item:getSkillDes())
a.labelDes:setText("")
local f=_PloyProxy:ins():isPloyCanProgressUp(a.id)
local h=_PloyProxy:ins():isPloyCanCompose(a.id)
a.imgRed:setVisible(h or f)
end
_BT(_M,"onSelected",3563)
_B(_M,"dispose",954) end)
_R("game/game_TM/modules_TM/ploy/component/PloyIconEffect",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jm1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jm2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jm3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jm4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jm5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jm6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jm7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jm8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jm9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jm10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jm11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jm12.png"
}
ColorMap2={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jmBg1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jmBg2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jmBg3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jmBg4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jmBg5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jmBg6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jmBg7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jmBg8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jmBg9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jmBg10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jmBg11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jmBg12.png"
}
_B(_M,"createInstance",199,"ctor",2334,"initLayout",7203,"addSkill",5853,"setItem",7269,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295,"addEffectDown",6342,"addEffectUp",6343,"dispose",5957) end)
_R("game/game_TM/modules_TM/ploy/component/PloySlotCell",function(...) module(...,_SU"BaseListViewCell",_PS)
PloyProxy=_RT"ploy.PloyProxy"
FormationUtil=_RT"heroFormation.FormationUtil"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="jsonUI/publicSource/bg/public_jm_slot0.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="jsonUI/publicSource/bg/public_jm_slot0.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="jsonUI/publicSource/bg/public_jm_slot0.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="jsonUI/publicSource/bg/public_jm_slot4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="jsonUI/publicSource/bg/public_jm_slot5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="jsonUI/publicSource/bg/public_jm_slot6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="jsonUI/publicSource/bg/public_jm_slot0.png"
}
_B(_M,"ctor",7781)
function setSelected(a,b)a.imgSelect:setVisible(true)end
function cancelSelected(a)a.imgSelect:setVisible(false)end
_BT(_M,"setData",5914,"updateSlot",7542,"addIcon",5933)
function setCanTouch(a,b)a.imageSlot1:setTouchEnabled(b)a.buttonSwap:setTouchEnabled(b)end
function _createEventTab(a)
local b={}
b["Image_slot_1"]=function()
sendNotification(g.noteConst_TM.NOTE_PLOY_SLOT_SELECTED,a.index)
end
b["Button_swap"]=function()
sendNotification(g.noteConst_TM.NOTE_PLOY_SLOT_SELECTED,a.index)
local b,c=FormationUtil:getToFitPloy(a.index)
local d={}
d["formationPos"]=a.index
d["pos"]=1
d["bagItems"]=b
d["heroItems"]=c
d["cb"]=function()
sendNotification(g.noteConst_TM.NOTE_PLOY_SLOT_SELECTED,a.index)
end
g.moduleManager.open(g.panelNameConst_TM.ploySelectPanel,d)
end
return b
end
_B(_M,"_createTabSound",3383)
_BT(_M,"_addIcon",7832) end)
