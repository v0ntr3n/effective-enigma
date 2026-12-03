local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc
_R("game/game_TM/modules_TM/formation/FormationPanel",function(...) module(...,_SU"BasePanel",_PS)
DragManager=require("game.manager.DragManager")
DragFormationItem=_RT"formation.DragFormationItem"
FormationSlot=_RT"formation.FormationSlot"
HeroListSlot=_RT"formation.HeroListSlot"
FormationProxy=_RT"formation.FormationProxy"
FormationBookItemGroup=_RT"formationBook.FormationBookItemGroup"
FormationBookAttrCell=_RT"formationBook.FormationBookAttrCell"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
proxy=nil
pos_list={2,3,5,6,8,9}
select_book_id=nil
select_book_index=nil
effect_name_map=nil
effect_foot=nil
_B(_M,"ctor",5329)
function dataReady(a)a:refreshFormation()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_main")
a:addWidget(a.panel)
a:initFormationSlot()
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_bg=a.panel:getUIByName("Image_bg")
a.panel_book=a.panel:getUIByName("Panel_book")
a.button_equip=a.panel:getUIByName("Button_equip")
a.button_levelUp=a.panel:getUIByName("Button_levelUp")
a.panel_effect_down=a.panel:getUIByName("Panel_effect_down")
a.label_open_level=a.panel:getUIByName("Label_open_level")
a.label_open_level_limit=a.panel:getUIByName("Label_open_level_limit")
a.panel:getUIByName("Button_formationMaster"):setVisible(false)
a.panel:getUIByName("Image_12"):setVisible(false)
a.button_equip:setPosition(ccp(-600,45))
a.panel:getUIByName("Button_help"):setVisible(false)
a.label_open_level_limit:setVisible(false)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_110))then
a.label_open_level:setVisible(false)
a.image_bg:setVisible(false)
a.panel_book:setVisible(true)
a:initFormationBook()
else
local b=g.databaseManager_TM.openSwitchReader:getRowById(g.openSwitchConst_TM.NODE_110)
a.label_open_level:setText(string.format(lang("translate_1245"),b["require_lv"]))
a.panel_book:setVisible(false)
end
end
function addResourceUI(a,b)
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER})
end
_B(_M,"loadRes",4514,"removeRes",4444,"initEffectUtil",2896,"clearEffectUtil",2111,"initFormationBook",7432)
_BT(_M,"initListView",6179)
_B(_M,"initFormationBookAttrCell",3789,"addBookEffect",5872,"addFootEffect",5873)
function onSelectBook(a,b,c)
local d=g.databaseManager.formationBookReader:getRowById(b)
local e=g.mainData_TM.heroFormationData.formationBookInfo:getLevel(b)
local f=g.mainData_TM.heroFormationData.formationBookInfo:getMasterPerAdd()/10000+1
a.label_formation_name:setText(d["name"])
local h=string.format("Lv.%s",e)
a.label_formation_level:setText(" ")
a.image_formation_icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d["icon"]))
a.formationBookAttrCell:setId(b,e,f)
a.select_book_id=b
a.select_book_index=c
local i=a.proxy:isFormationBookOpen(b)
if(i)then
a.button_equip:setVisible(true)
a.button_levelUp:setVisible(false)
a.label_open_level_limit:setVisible(false)
else
a.button_equip:setVisible(false)
a.button_levelUp:setVisible(false)
a.label_open_level_limit:setVisible(true)
a.label_open_level_limit:setText(d["open_des"])
return
end
a:updateButtonEquip()
end
function updateButtonEquip(a)
local b=g.databaseManager.formationBookReader:getRowById(a.select_book_id)
if(a.select_book_id==g.mainData_TM.heroFormationData.formationBookInfo.cur_use)then
a.button_equip:setTouchEnabled(false)
a.button_equip:setTitleText(lang("translate_1246"))
a:addFootEffect(b["effect"][2],b["effect"][2].."_jihuo")
a:addBookEffect(b["effect"][1],b["effect"][1].."_jihuo")
else
a.button_equip:setTouchEnabled(true)
a.button_equip:setTitleText(lang("ui_2248"))
a:addFootEffect(b["effect"][2],b["effect"][2])
a:addBookEffect(b["effect"][1],b["effect"][1])
end
end
_BT(_M,"onOpenFormationBookLevelUp",5276,"onOpenFormationMasterPanel",1143)
_B(_M,"onButtonEquip",6524)
_BT(_M,"refreshFormation",6197)
_B(_M,"initFormationSlot",5350,"initHeroListSlot",2901,"creatFormationSlot",5185)
_BT(_M,"close",6191,"createEventTable",6643)
_B(_M,"createTabSound",4371)
_BT(_M,"getName",404)
attack_sep_list={3,6,9,2,5,8}
attack_sep_str={lang("formation_1"),lang("formation_2"),lang("formation_3"),lang("formation_4"),lang("formation_5"),lang("formation_6")}
_B(_M,"regNote",2,"removeNote",2) end)
_R("game/game_TM/modules_TM/formation/FormationProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmUtil=_RT"arm.ArmUtil"
slot2Arm=_RC"HeroConst".slot2Arm
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
BagConsts=_RM"bag.BagConst.BagConsts"
max=nil
formationOpenMap=nil
listTemp=nil
mapTemp=nil
heroFormationInfo=nil
armSelectPanel_formationPos=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a:initAttrConfig()end
_BT(_M,"initAttrConfig",5456,"essentialData",1490,"isbattleNumOpen",2688)
_B(_M,"isFormationMax",3493)
function sendGetRequset(a,b)
g.network:sendMsg(g.netConst_TM.CS_FORMATION_GET,
function(c,d)
a:onGetResponse(c,d,b)
end,
{})
end
_BT(_M,"onGetResponse",6675)
function sendSetRequest(a,b)
g.network:sendMsg(g.netConst_TM.CS_FORMATION_SET,
function(c,d)
a:onSetResponse(c,d,b)
end,
{totable(a.listTemp)})
end
_BT(_M,"onSetResponse",3422,"updateListTemp",5133)
function sendGetOtherPositionInfo(a,b,c)
g.network:sendMsg("tmFormation.getOtherPositionInfo",
function(b,d)
a:onGetOtherPositionInfo(b,d,c)
end,
{b})
end
_BT(_M,"onGetOtherPositionInfo",4735)
_B(_M,"sendGetOtherPositionInfoByMethod",3752)
function sendGetHerosRequest(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_FORMATION_GET_HEROS,
function(b,d)
a:onGetHerosRespose(b,d,c)
end,
{b})
end
function onGetHerosRespose(a,b,c,d)d(b)end
function sendUnsetHeroFromPositionRequest(a,b)
local c=g.databaseManager_TM.currentConfigReader:getConfig()
if(g.mainData_TM.userdata.level<c["discharge_level_limit"])then
g.alertSuspend:showAlert(string.format(lang("formation_7"),c["discharge_level_limit"]))
return
end
local d=b:getArmInfo()
for e=1,9 do
local f=d:getArm(e)
if(f)then
if(g.mainData_TM.bagData:checkBagIsFullByTid(f["dbItem"]["id"]))then
return
end
end
end
local h=b:getSpiritInfo()
for i=1,6 do
local j=h:getItem(i)
if(j)then
if(g.mainData_TM.bagData:checkBagIsFullByTid(j["dbItem"]["id"]))then
return
end
end
end
local k=b:getBrochureInfo()
for l,m in pairs(k.brochureDetail)do
if(g.mainData_TM.bagData:checkBagIsFullByTid(m["dbItem"]["id"]))then
return
end
end
local n=b.getSoulSkillInfo and b:getSoulSkillInfo()
local o=b:getBingFuInfo()
local p=b:getBingShuInfo()
local q=b:getJobSkillInfo()
local r=b:getYanWuInfo()
local s=b:getSoulStoneInfo()
local t=b:getSoulJadeInfo()
for u=1,4 do
local v=r:getItem(u)
if(v)then
if(g.mainData_TM.bagData:checkBagIsFullByTid(v["dbItem"]["id"]))then
return
end
if v:haveYanWuSouls()and g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
end
end
g.network:sendMsg("tmFormation.unsetHeroFromPosition",
function(b,c)
a:onUnsetHeroFromPositionResponse(b,c,d,h,k,o,n,p,q,r,s,t)
end,
{b["formationPos"]})
end
function onUnsetHeroFromPositionResponse(a,b,c,d,e,f,h,i,j,k,l,m,n)
if(b==true)then
g.mainData_TM.heroFormationData:setHero2Position(c[1],c[2])
d:removeAllArm()
e:removeAllItem()
f:removeAllItem()
h:removeAllItem()
if l then l:removeAllItem()end
if i then i:removeAllItem()end
if j then j:removeAllItem()end
if k then k:removeAllItem()end
if m then m:removeAllItem()end
if n then n:removeAllItem()end
g.mainData_TM.heroFormationData:updateArmUnionMap(c[1])
sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function transHeroPos(a,b,c)
g.network:sendMsg("tmFormation.transHero",
function(b,c)
a:onTransHeroPos(b,c)
end,
{b,c})
end
function onTransHeroPos(a,b,c)
if(b==true)then
local d,e=c[1],c[2]
local f=g.mainData_TM.heroFormationData:getHeroInfo(d)
local h=g.mainData_TM.heroFormationData:getHeroInfo(e)
local i,j=f["hid"],h["hid"]
local k,l=AttrCalculateUtil:getTotalFc()
local m=g.mainData_TM.heroFormationData:swapHeroPosition(d,e)
local n,o=AttrCalculateUtil:getTotalFc()
local p=AttrCalculateUtil:getAttrMapDis(l,o,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=p,["union"]=m,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,{e,i})
sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,{d,j})
g.mainData.jointSkillData:updateJointSkillState()
end
end
_B(_M,"checkNewHeroCanAddSoulStone",5291)
function sendSetHero2PositionRequest(a,b,c)
local d=g.mainData_TM.herosData:getHeroInfo(c)
local e=g.mainData_TM.heroFormationData:getHeroInfo(b)
a:checkNewHeroCanAddSoulStone(e,d)
if(g.mainData_TM.heroFormationData:isformationHaveHtid(d["record"]["prototype"]))then
if(e==nil or d["record"]["prototype"]~=e["record"]["prototype"])then
local f=string.format(lang("formation_8"),d.record["name"])
g.alertSuspend:showAlert(f)
return
end
end
g.network:sendMsg(g.netConst_TM.CS_FORMATION_SET_HERO_TO_POSITION,
function(b,c)
a:recevieSetHero2PositionResponse(b,c)
end,
{b,c})
end
function recevieSetHero2PositionResponse(a,b,c)
if(b==true)then
g.guideManager:register(a)
local d,e=AttrCalculateUtil:getTotalFc()
g.mainData_TM.herosData:clearNewHeroInfo(c[2])
local f=g.mainData_TM.heroFormationData:updateAuraState()
local h=function()
local a=g.mainData_TM.heroFormationData:setHero2Position(c[1],c[2])
local b=g.mainData_TM.herosData:getHeroInfo(c[2])
local d,h=AttrCalculateUtil:getTotalFc()
local i=AttrCalculateUtil:getAttrMapDis(e,h,{1,9,4,5})
local j=g.mainData_TM.heroFormationData:updateAuraState()
local k={}
for l,m in ipairs(j)do
local n=true
for o,p in ipairs(f)do
if m==p then
n=false
break
end
end
if n then
local q=g.databaseManager.heroAuraReader:getRowById(m)
local r=g.mainData_TM.heroFormationData:getHeroInfoByPrototype(q["group_user_id"])
local s=""
for t,u in ipairs(q["attributes"])do
local v=g.databaseManager.affixReader:getName(u[1])
local w=g.databaseManager.affixReader:getShowValue(u[1],u[2])
if(t>1)then
s=s..","
end
s=s..string.format(lang("translate_2873"),v,w)
end
table.insert(k,{r["record"]["name"],q["name"],s})
end
end
g.tipsManager:showAttributeChangeTips({["attr"]=i,["union"]=a,["add_aura"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
end
a:sendGetRequset(h)
end
end
_BT(_M,"getCurrentArms",5670)
function sendAddArmingRequest(a,b,c,d)
if(d["if_exp"]==1)then return end
if(d["dbItem"]["if_not_equip"]==1)then return end
a:getCurrentArms(b)
g.network:sendMsg(g.netConst_TM.CS_FORMATION_ADD_ARM,
function(c,e)
a:onAddArmingResponse(c,e,b,{d})
end,
{b,c,d["id"]})
end
function onAddArmingResponse(a,b,c,d,e)
g.guideManager:register(a)
local f=g.mainData_TM.heroFormationData:getArmInfo(d)
local h=g.mainData_TM.heroFormationData:getHeroInfo(d)
local i=AttrCalculateUtil:getShowAttrMap(h)
local j={}
local k=nil
local l=#e
local m=false
local n=false
for o,p in ipairs(e)do
f:addArm(p)
local q,r,s=f:checkEnableArmMaster(p.type)
local t,u,v=f:checkEnableTreasureMaster(p.type)
if(q)then
table.insert(j,{1,q})
table.insert(j,{2,r})
table.insert(j,{5,s})
end
if(t)then
table.insert(j,{3,t})
table.insert(j,{4,u})
table.insert(j,{6,v})
end
if p:isColorGoldMax()and p["dbItem"]["colorGoldsuit_base_id"]then
n=true
elseif p:isPurpleGoldMax()and p["dbItem"]["purpleGoldsuit_base_id"]then
m=true
end
local w=p["dbItem"]["suit_id"]
if(l==1 and w)then
local x,y=p:getCurSuit()
k={w,y}
end
end
local z=g.mainData_TM.heroFormationData:updateArmUnionState(d)
local A=FormationTipUtil:getHeroAttrChange(i,h)
if n then
local B=a.currentArms
a:getCurrentArms(d)
local C,D=a:getColorGoldSuitAdd(B,a.currentArms)
g.moduleManager.open(g.panelNameConst_TM.armColorGoldSuitTipsPanel,{attrAdd=C,skillAdd=D,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=z,["attr"]=A,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end})
elseif m then
local E=a.currentArms
a:getCurrentArms(d)
local F,G=a:getPurpleGoldSuitAdd(E,a.currentArms)
g.moduleManager.open(g.panelNameConst_TM.armPurpleGoldSuitTipsPanel,{attrAdd=F,skillAdd=G,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=z,["attr"]=A,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end})
else
g.tipsManager:showAttributeChangeTips({["union"]=z,["attr"]=A,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.HERO_ADD_ARMING_OK,e)
end
_B(_M,"getPurpleGoldSuitAdd",8417,"getColorGoldSuitAdd",8422)
function sendRemoveArmingRequest(a,b)
if(g.mainData_TM.bagData:checkBagIsFullByTid(b["dbItem"]["id"]))then
return
end
local c=b["formationPos"]
local d=b["type"]
g.network:sendMsg(g.netConst_TM.CS_FORMATION_REMOVE_ARM,
function(b,e)
a:onRemoveArmingResponse(b,e,c,d)
end,
{c,d})
end
_BT(_M,"onRemoveArmingResponse",7159)
function sendAddGodAnimal(a,b,c,d)
local e=function()
g.network:sendMsg(g.netConst_TM.CS_FORMATION_GOD_ANIMAL_ADD,
function(e,f)
a:onSendAddGodAnimal(e,b,c,d)
end,
{b.id,c})
end
local f=g.mainData_TM.heroFormationData:getGodAnimalData()
if f and f[c]then
local h=g.mainData_TM.heroFormationData:getHaveDownProtecionChange(f,b,c)
if h then
local i={
cancelCb=nil,
sureCb=e,
tip1=lang("translate_1248"),
tip2=nil,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")
}
g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,i)
return
end
end
e()
end
_BT(_M,"onSendAddGodAnimal",7715)
function sendRemoveGodAnimal(a,b,c,d)
if not g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then
local e=function()
g.network:sendMsg(g.netConst_TM.CS_FORMATION_GOD_ANIMAL_REMOVE,
function(b,e)
a:onSendRemoveGodAnimal(b,c,d)
end,
{c})
end
local f=g.mainData_TM.heroFormationData:getGodAnimalData()
if c~=1 and f and f[c]then
local h=g.mainData_TM.heroFormationData:getHaveDownProtecionChange(f,nil,c)
if h then
local i={
cancelCb=nil,
sureCb=e,
tip1=lang("translate_1248"),
tip2=nil,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")
}
g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,i)
return
end
end
e()
end
end
_BT(_M,"onSendRemoveGodAnimal",6934)
function sendAddMultiArmingRequest(a,b)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_3,true)==false)then
return
end
local c=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_56)
local d=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_55)
local e=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_74)
local f=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_94)
local h=g.mainData_TM.heroFormationData:getArmInfo(b)
local i=g.mainData_TM.heroFormationData:getHeroInfo(b)
local j=g.mainData_TM.bagData:getMultiArms(h,ArmUtil.sortArmAndUnion,i)
local k={}
for l,m in ipairs(j)do
if(m.type==9)then
if(f)then
table.insert(k,m)
end
elseif(m.type==8)then
if(e)then
table.insert(k,m)
end
elseif(m.type==7)then
if(d)then
table.insert(k,m)
end
elseif(m.type==5 or m.type==6)then
if(c)then
table.insert(k,m)
end
else
table.insert(k,m)
end
end
j=k
if(#j==0)then
g.alertSuspend:showAlert(lang("formation_9"))
return
end
local n={}
for o,p in ipairs(j)do
table.insert(n,{b,p.type,p.id})
end
a:getCurrentArms(b)
g.network:sendMsg(g.netConst_TM.CS_FORMATION_ADD_MULTI_ARM,
function(c,d)
a:onAddArmingResponse(c,d,b,j)
end,
{n})
end
function sendTransferArmingRequset(a,b,c,d)
if(b==c)then
g.alertSuspend:showAlert(lang("formation_10"))
return
end
g.network:sendMsg(g.netConst_TM.CS_FORMATION_TRANSFER_ARM,
function(e,f)
a:onTransferArmingResponse(e,f,b,c,d)
end,
{b,c,d})
end
_BT(_M,"onTransferArmingResponse",8239)
function sendSetPartnerRequest(a,b,c)
if(c==0 and g.mainData_TM.herosData:isNumMax())then
g.alertSuspend:showAlert(lang("formation_11"))
return
end
local d=g.mainData_TM.herosData:getHeroInfo(c)
if(d)then
if(g.mainData_TM.heroFormationData:isformationHaveHtid(d["record"]["prototype"]))then
local e=string.format(lang("formation_8"),d.record["name"])
g.alertSuspend:showAlert(e)
return
end
end
g.network:sendMsg(g.netConst_TM.CS_FORMATION_SET_PARTNER,
function(d,e)
a:onSetPartnerResponse(d,e,b,c)
end,
{b,c})
end
function onSetPartnerResponse(a,b,c)
if(b==true)then
g.mainData_TM.herosData:clearNewHeroInfo(c[2])
local d,e=AttrCalculateUtil:getTotalFc()
local f=g.mainData_TM.heroFormationData:setPartner2Position(c[1],c[2])
local h,i=AttrCalculateUtil:getTotalFc()
local j=AttrCalculateUtil:getAttrMapDis(e,i,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=j,["union"]=f,["gap"]=-50})
sendNotification(g.noteConst_TM.FORMATION_PARTNER_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function sendSetPartnersDown(a)
local b=g.mainData_TM.heroFormationData:getPartnerNum()
local c=g.mainData_TM.herosData:getNum()
local d=g.mainData_TM.herosData:getMaxNum()
if b<=0 then
return
end
if c+b>=d then
g.alertSuspend:showAlert(lang("formation_11"))
return
end
g.network:sendMsg(g.netConst_TM.CS_FORMATION_REMOVE_ALL_PARTNERS,
function(b,c)
a:successSetPartnersDown(b)
end,
{})
end
function successSetPartnersDown(a,b)
if(b==true)then
local c,d=AttrCalculateUtil:getTotalFc()
local e=g.mainData_TM.heroFormationData:clearAllPareters()
local f,h=AttrCalculateUtil:getTotalFc()
local i=AttrCalculateUtil:getAttrMapDis(d,h,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=i,["union"]=e,["gap"]=-50})
sendNotification(g.noteConst_TM.FORMATION_PARTNERS_DOWN)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function sendOpenPartner(a,b,c)
local d=g.mainData_TM.userdata.hero_partner_map[b]
if(g.mainData_TM.userdata.level<d)then
g.alertSuspend:showAlert(lang("formation_12"))
return
end
local e=g.mainData_TM.userdata.hero_partner_gold[b]
local f=g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,e,true)
if(not f)then
return
end
g.network:sendMsg("tmFormation.openPartner",
function(d,f)
a:onOpenPartner(d,f,b,e,c)
end,
{b})
end
_BT(_M,"onOpenPartner",5833)
function sendSetBuddyRequest(a,b,c)
if(c==0 and g.mainData_TM.herosData:isNumMax())then
g.alertSuspend:showAlert(lang("formation_11"))
return
end
local d=g.mainData_TM.herosData:getHeroInfo(c)
local e=g.mainData_TM.heroFormationData:getBuddyHeroInfo(b)
if(d and not(e and d["record"]["prototype"]==e["record"]["prototype"]))then
if(g.mainData_TM.heroFormationData:isformationHaveHtid(d["record"]["prototype"]))then
local f=string.format(lang("formation_8"),d.record["name"])
g.alertSuspend:showAlert(f)
return
end
end
g.network:sendMsg("tmFormation.setBuddy",
function(d,e)
a:onSetBuddyResponse(d,e,b,c)
end,
{b,c})
end
function onSetBuddyResponse(a,b,c,d,e)
if(b==true)then
g.mainData_TM.herosData:clearNewHeroInfo(c[2])
local f,h=AttrCalculateUtil:getTotalFc()
local i=g.mainData_TM.heroFormationData:setBuddy2Position(c[1],c[2])
local j,k=AttrCalculateUtil:getTotalFc()
local l=AttrCalculateUtil:getAttrMapDis(h,k,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=l,["union"]=i,["gap"]=-50})
sendNotification(g.noteConst_TM.FORMATION_BUDDY_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function checkCanOpenBuddy(a,b,c)
local d=g.databaseManager.buddyReader:getRowById(b)
local e=d["open_level"]
if(g.mainData_TM.userdata.level<e)then
if not c then
g.alertSuspend:showAlert(lang("formation_12"))
end
return false
end
local f=d["open_cost"]
for h,i in ipairs(f)do
local j,k,l=i[1],i[2],i[3]
if(j==g.priceTypeConst.ITEM)then
local m=g.spendManager_TM:checkItemIsEnoughByInfo(k,l,not c)
if(not m)then
return false
end
else
local n=g.spendManager_TM:checkIsEnoughByInfo(j,l,not c)
if(not n)then
return false
end
end
end
return true
end
function sendOpenBuddy(a,b,c)
local d=a:checkCanOpenBuddy(b)
if(d==false)then
return
end
g.network:sendMsg("tmFormation.openBuddy",
function(d,e)
a:onOpenBuddy(d,e,b,c)
end,
{b})
end
function onOpenBuddy(a,b,c,d,e)
if(b=="ok")then
local f=g.databaseManager.buddyReader:getRowById(d)
local h=f["open_cost"]
for i,j in ipairs(h)do
local k,l,m=j[1],j[2],j[3]
if(k~=g.priceTypeConst.ITEM)then
g.spendManager_TM:spendByInfo(k,m)
end
end
g.mainData_TM.heroFormationData.buddy[d]=0
if(e)then
e()
end
sendNotification(g.noteConst_TM.OPEN_BUDDY_OK)
end
end
function buddyUpgrade(a,b,c)
g.network:sendMsg("tmFormation.buddyLvUp",
function(d,e)
a:onBuddyUpgrade(d,e,b,c)
end,
{b})
end
_BT(_M,"onBuddyUpgrade",7314)
function sendFormationBookLevelUp(a,b,c,d)
if(not a:isFormationBookOpen(b,true))then
return
end
local e=g.databaseManager.formationBookReader:getRowById(b)
local f=g.mainData_TM.heroFormationData.formationBookInfo:getLevel(b)
if(f>=e["max_level"])then
g.alertSuspend:showAlert(lang("translate_1250"))
return
end
local h=g.databaseManager.formationBookLvUpReader:getRowById(e["level_cost_ID"])
for i,j in ipairs(h["item_id"])do
local k=0
for l=f+1,f+c do
k=k+h["en_lv_"..l][i]
end
local m=g.spendManager_TM:checkItemIsEnoughByInfo(j,k)
if(not m)then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=j})
return
end
end
g.network:sendMsg("tmFormationBook.levelUp",
function(e,f)
a:onFormationBookLevelUp(e,f,b,c,d)
end,
{b,c})
end
_BT(_M,"onFormationBookLevelUp",5087)
function sendUseFormationBook(a,b,c)
if(not a:isFormationBookOpen(b,true))then
return
end
g.network:sendMsg("tmFormationBook.useFormationBook",
function(d,e)
a:onUseFormationBook(d,e,b,c)
end,
{b})
end
_BT(_M,"onUseFormationBook",4828)
function sendFormationBookReset(a,b,c)
if(not a:isFormationBookOpen(b,true))then
return
end
g.network:sendMsg("tmFormationBook.reset",
function(d,e)
a:onFormationBookReset(d,e,b,c)
end,
{b})
end
_BT(_M,"onFormationBookReset",6355,"isFormationBookOpen",4732)
function getGuideName(a)return"FormationProxy"end
_B(_M,"guideProcess",1592,"guideClear",2226)
function buddyReset(a,b,c)
local d=b.id
g.network:sendMsg("tmFormation.rebornBuddy",
function(e,f)
a:onBuddyReset(e,f,d,c,b)
end,
{d})
end
_BT(_M,"onBuddyReset",7454) end)
_R("game/game_TM/modules_TM/formation/FormationView",function(...) module(...,seeall("lib.Class"),_PS)
DragManager=require("game.manager.DragManager")
DragFormationItem=_RT"formation.DragFormationItem"
FormationSlot=_RT"formation.FormationSlot"
HeroListSlot=_RT"formation.HeroListSlot"
FormationProxy=_RT"formation.FormationProxy"
proxy=nil
pos_list={2,3,5,6,8,9}
_BT(_M,"initLayout",6461)
_B(_M,"dispose",2364,"ctor",5003,"dataReady",818)
_BT(_M,"refreshFormation",6197)
_B(_M,"initFormationSlot",5350,"creatFormationSlot",3281)
attack_sep_list={3,6,9,2,5,8}
attack_sep_str={lang("formation_1"),lang("formation_2"),lang("formation_3"),lang("formation_4"),lang("formation_5"),lang("formation_6")}
_B(_M,"updateAttackSep",6015)
_BT(_M,"regNote",1438,"removeNote",844) end)
