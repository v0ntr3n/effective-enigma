local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc
_R("game/modules/formation/DragFormationItem",function(...) module(...,_SM"formation.FormationItem",_PS)
DragManager=require("game.manager.DragManager")
FormationItem=_RM"formation.FormationItem"
_sourceUI=nil
function ctor(a,b)super.ctor(a,b)a:regDrag()end
_B(_M,"setSourceUI",567,"regDrag",8141,"hide",745,"creatDragTemp",2841) end)
_R("game/modules/formation/FormationItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FormationProxy=_RM"formation.FormationProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
item=nil
heroInfo=nil
status=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(100,150))
a:setTouchEnabled(true)
a:setStatus(false)
a.proxy=FormationProxy:ins()
end
_B(_M,"setStatus",586,"setData",705,"setHeroInfo",1240,"addArmature",7083,"showTempEffect",2068,"createInstance",239)
function dispose(a)a.heroInfo=nil end end)
_R("game/modules/formation/FormationPanel",function(...) module(...,_SU"BasePanel",_PS)
DragManager=require("game.manager.DragManager")
DragFormationItem=_RM"formation.DragFormationItem"
FormationSlot=_RM"formation.FormationSlot"
HeroListSlot=_RM"formation.HeroListSlot"
FormationProxy=_RM"formation.FormationProxy"
FormationBookItemGroup=_RM"formationBook.FormationBookItemGroup"
FormationBookAttrCell=_RM"formationBook.FormationBookAttrCell"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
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
a.label_open_level_limit:setVisible(false)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_110))then
a.label_open_level:setVisible(false)
a.image_bg:setVisible(false)
a.panel_book:setVisible(true)
a:initFormationBook()
else
local b=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_110)
a.label_open_level:setText(string.format(lang("translate_1245"),b["require_lv"]))
a.panel_book:setVisible(false)
end
end
function addResourceUI(a,b)
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,18101},{g.priceTypeConst.ITEM,18225}})
end
_B(_M,"loadRes",4514,"removeRes",4444,"initEffectUtil",2896,"clearEffectUtil",2111,"initFormationBook",7432,"initListView",6179,"initFormationBookAttrCell",3789,"addBookEffect",5872,"addFootEffect",5873)
function onSelectBook(a,b,c)
local d=g.databaseManager.formationBookReader:getRowById(b)
local e=g.mainData.heroFormationData.formationBookInfo:getLevel(b)
local f=g.mainData.heroFormationData.formationBookInfo:getMasterPerAdd()/10000+1
a.label_formation_name:setText(d["name"])
local h=string.format("Lv.%s",e)
a.label_formation_level:setText(h)
a.image_formation_icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d["icon"]))
a.formationBookAttrCell:setId(b,e,f)
a.select_book_id=b
a.select_book_index=c
local i=a.proxy:isFormationBookOpen(b)
if(i)then
a.button_equip:setVisible(true)
a.button_levelUp:setVisible(true)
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
if(a.select_book_id==g.mainData.heroFormationData.formationBookInfo.cur_use)then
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
_B(_M,"onOpenFormationBookLevelUp",5276,"onOpenFormationMasterPanel",1143,"onButtonEquip",6524)
function refreshFormation(a)
local b=a.proxy.listTemp
for c,d in ipairs(pos_list)do
local e=b[d]
local f="solt"..d
local h=a[f]
if(e and e~=0)then
local i=g.mainData.herosData:getHeroInfo(e)
if i then h:addItem(i)else h:removeItem()end
else
h:removeItem()
end
end
end
_B(_M,"initFormationSlot",5350,"initHeroListSlot",2901,"creatFormationSlot",5185,"close",6191,"createEventTable",6643,"createTabSound",4371,"getName",404)
attack_sep_list={3,6,9,2,5,8}
attack_sep_str={lang("formation_1"),lang("formation_2"),lang("formation_3"),lang("formation_4"),lang("formation_5"),lang("formation_6")}
_B(_M,"regNote",2,"removeNote",2) end)
_R("game/modules/formation/FormationProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmUtil=_RM"arm.ArmUtil"
slot2Arm=_RC"HeroConst".slot2Arm
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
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
_B(_M,"initAttrConfig",5456,"essentialData",1490,"isbattleNumOpen",2688,"isFormationMax",3493)
function sendGetRequset(a,b)
g.network:sendMsg(g.netConst.CS_FORMATION_GET,
function(c,d)
a:onGetResponse(c,d,b)
end,
{})
end
_B(_M,"onGetResponse",6675)
function sendSetRequest(a,b)
g.network:sendMsg(g.netConst.CS_FORMATION_SET,
function(c,d)
a:onSetResponse(c,d,b)
end,
{totable(a.listTemp)})
end
_B(_M,"onSetResponse",3422,"updateListTemp",5133)
function sendGetOtherPositionInfo(a,b,c)
g.network:sendMsg("formation.getOtherPositionInfo",
function(b,d)
a:onGetOtherPositionInfo(b,d,c)
end,
{b})
end
_B(_M,"onGetOtherPositionInfo",4735,"sendGetOtherPositionInfoByMethod",3752)
function sendGetHerosRequest(a,b,c)
g.network:sendMsg(g.netConst.CS_FORMATION_GET_HEROS,
function(b,d)
a:onGetHerosRespose(b,d,c)
end,
{b})
end
function onGetHerosRespose(a,b,c,d)d(b)end
function sendUnsetHeroFromPositionRequest(a,b)
local c=g.databaseManager.currentConfigReader:getConfig()
if(g.mainData.userdata.level<c["discharge_level_limit"])then
g.alertSuspend:showAlert(string.format(lang("formation_7"),c["discharge_level_limit"]))
return
end
local d=b:getArmInfo()
for e=1,9 do
local f=d:getArm(e)
if(f)then
if(g.mainData.bagData:checkBagIsFullByTid(f["dbItem"]["id"]))then
return
end
end
end
local h=b:getSpiritInfo()
for i=1,6 do
local j=h:getItem(i)
if(j)then
if(g.mainData.bagData:checkBagIsFullByTid(j["dbItem"]["id"]))then
return
end
end
end
local k=b:getBrochureInfo()
for l,m in pairs(k.brochureDetail)do
if(g.mainData.bagData:checkBagIsFullByTid(m["dbItem"]["id"]))then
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
local u=b:getSkinInfo()
for v=1,4 do
local w=r:getItem(v)
if(w)then
if(g.mainData.bagData:checkBagIsFullByTid(w["dbItem"]["id"]))then
return
end
if w:haveYanWuSouls()and g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return
end
end
end
g.network:sendMsg("formation.unsetHeroFromPosition",
function(b,c)
a:onUnsetHeroFromPositionResponse(b,c,d,h,k,o,n,p,q,r,s,t,u)
end,
{b["formationPos"]})
end
function onUnsetHeroFromPositionResponse(a,b,c,d,e,f,h,i,j,k,l,m,n,o)
if(b==true)then
if o and o:getItem()and o:getItem().formationPos then
g.mainData.heroSkinData:clearNewSkinInfo(o.id)
o:removeAllItem()
end
g.mainData.heroFormationData:setHero2Position(c[1],c[2])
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
g.mainData.heroFormationData:updateArmUnionMap(c[1])
sendNotification(g.noteConst.FORMATION_HERO_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
g.mainData.heroSkinData:checkRedPoint()
end
end
function transHeroPos(a,b,c)
g.network:sendMsg("formation.transHero",
function(b,c)
a:onTransHeroPos(b,c)
end,
{b,c})
end
function onTransHeroPos(a,b,c)
if(b==true)then
local d,e=c[1],c[2]
local f=g.mainData.heroFormationData:getHeroInfo(d)
local h=g.mainData.heroFormationData:getHeroInfo(e)
local i,j=f["hid"],h["hid"]
function unSkin(a)
if a and a:getItem()and a:getItem().formationPos then
g.mainData.heroSkinData:clearNewSkinInfo(a.id)
a:removeAllItem()
end
end
if f then
local k=f:getSkinInfo()
unSkin(k)
end
if h then
local l=h:getSkinInfo()
unSkin(l)
end
local m,n=AttrCalculateUtil:getTotalFc()
local o=g.mainData.heroFormationData:swapHeroPosition(d,e)
local p,q=AttrCalculateUtil:getTotalFc()
local r=AttrCalculateUtil:getAttrMapDis(n,q,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=r,["union"]=o,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.FORMATION_HERO_ON_OK,{e,i})
sendNotification(g.noteConst.FORMATION_HERO_ON_OK,{d,j})
g.mainData.jointSkillData:updateJointSkillState()
g.mainData.heroSkinData:checkRedPoint()
end
end
_B(_M,"checkNewHeroCanAddSoulStone",5291)
function sendSetHero2PositionRequest(a,b,c)
local d=g.mainData.herosData:getHeroInfo(c)
local e=g.mainData.heroFormationData:getHeroInfo(b)
a:checkNewHeroCanAddSoulStone(e,d)
if(g.mainData.heroFormationData:isformationHaveHtid(d["record"]["prototype"]))then
if(e==nil or d["record"]["prototype"]~=e["record"]["prototype"])then
local f=string.format(lang("formation_8"),d.record["name"])
g.alertSuspend:showAlert(f)
return
end
end
g.network:sendMsg(g.netConst.CS_FORMATION_SET_HERO_TO_POSITION,
function(b,c)
a:recevieSetHero2PositionResponse(b,c)
end,
{b,c})
end
function recevieSetHero2PositionResponse(a,b,c)
if(b==true)then
g.guideManager:register(a)
if c[1]then
local d=g.mainData.heroFormationData:getSkinInfo(c[1])
if d and d:getItem()and d:getItem().formationPos then
g.mainData.heroSkinData:clearNewSkinInfo(d.id)
d:removeAllItem()
end
end
local e,f=AttrCalculateUtil:getTotalFc()
g.mainData.herosData:clearNewHeroInfo(c[2])
local h=g.mainData.heroFormationData:updateAuraState()
local i=function()
local a=g.mainData.heroFormationData:setHero2Position(c[1],c[2])
local b=g.mainData.herosData:getHeroInfo(c[2])
local d,e=AttrCalculateUtil:getTotalFc()
local i=AttrCalculateUtil:getAttrMapDis(f,e,{1,9,4,5})
local j=g.mainData.heroFormationData:updateAuraState()
local k={}
for l,m in ipairs(j)do
local n=true
for o,p in ipairs(h)do
if m==p then
n=false
break
end
end
if n then
local q=g.databaseManager.heroAuraReader:getRowById(m)
local r=g.mainData.heroFormationData:getHeroInfoByPrototype(q["group_user_id"])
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
sendNotification(g.noteConst.FORMATION_HERO_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
g.mainData.heroSkinData:checkRedPoint()
end
a:sendGetRequset(i)
end
end
_B(_M,"getCurrentArms",5670)
function sendAddArmingRequest(a,b,c,d)
if(d["if_exp"]==1)then return end
if(d["dbItem"]["if_not_equip"]==1)then return end
a:getCurrentArms(b)
g.network:sendMsg(g.netConst.CS_FORMATION_ADD_ARM,
function(c,e)
a:onAddArmingResponse(c,e,b,{d})
end,
{b,c,d["id"]})
end
function onAddArmingResponse(a,b,c,d,e)
g.guideManager:register(a)
local f=g.mainData.heroFormationData:getArmInfo(d)
local h=g.mainData.heroFormationData:getHeroInfo(d)
local i=AttrCalculateUtil:getShowAttrMap(h)
local j={}
local k=nil
local l=#e
local m=false
local n=false
local o=false
local p=false
for q,r in ipairs(e)do
f:addArm(r)
local s,t,u=f:checkEnableArmMaster(r.type)
local v,w,x=f:checkEnableTreasureMaster(r.type)
if(s)then
table.insert(j,{1,s})
table.insert(j,{2,t})
table.insert(j,{5,u})
end
if(v)then
table.insert(j,{3,v})
table.insert(j,{4,w})
table.insert(j,{6,x})
end
if r:isGildGoldMax()and r["dbItem"]["gildGoldsuit_base_id"]then
p=true
elseif r:isTrayGoldMax()and r["dbItem"]["trayGoldsuit_base_id"]then
o=true
elseif r:isColorGoldMax()and r["dbItem"]["colorGoldsuit_base_id"]then
n=true
elseif r:isPurpleGoldMax()and r["dbItem"]["purpleGoldsuit_base_id"]then
m=true
end
local y=r["dbItem"]["suit_id"]
if(l==1 and y)then
local z,A=r:getCurSuit()
k={y,A}
end
end
local B=g.mainData.heroFormationData:updateArmUnionState(d)
local C=FormationTipUtil:getHeroAttrChange(i,h)
if p then
local D=a.currentArms
a:getCurrentArms(d)
local E,F=a:getGildGoldSuitAdd(D,a.currentArms)
g.moduleManager.open(g.panelNameConst.armGildGoldSuitTipsPanel,{attrAdd=E,skillAdd=F,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=B,["attr"]=C,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end})
elseif o then
local G=a.currentArms
a:getCurrentArms(d)
local H,I=a:getTrayGoldSuitAdd(G,a.currentArms)
g.moduleManager.open(g.panelNameConst.armTrayGoldSuitTipsPanel,{attrAdd=H,skillAdd=I,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=B,["attr"]=C,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end})
elseif n then
local J=a.currentArms
a:getCurrentArms(d)
local K,L=a:getColorGoldSuitAdd(J,a.currentArms)
g.moduleManager.open(g.panelNameConst.armColorGoldSuitTipsPanel,{attrAdd=K,skillAdd=L,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=B,["attr"]=C,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end})
elseif m then
local M=a.currentArms
a:getCurrentArms(d)
local N,O=a:getPurpleGoldSuitAdd(M,a.currentArms)
g.moduleManager.open(g.panelNameConst.armPurpleGoldSuitTipsPanel,{attrAdd=N,skillAdd=O,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=B,["attr"]=C,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end})
else
g.tipsManager:showAttributeChangeTips({["union"]=B,["attr"]=C,["armMaster"]=j,["suit"]=k,["gap"]=-50})
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.HERO_ADD_ARMING_OK,e)
end
_B(_M,"getPurpleGoldSuitAdd",8417,"getColorGoldSuitAdd",8422)
function getTrayGoldSuitAdd(a,b,c)
local d={}
local e={}
local f={}
local h={}
local i={}
local j={}
local k={}
local l={}
for m=1,4 do
if b[m]then
local n=b[m].dbItem
if n.quality>=11 and n.trayGoldsuit_base_id then
e[n.trayGoldsuit_base_id]=(e[n.trayGoldsuit_base_id]or 0)+1
end
if n.quality>=11 and n.trayGoldsuit_skill_id then
h[n.trayGoldsuit_skill_id]=(h[n.trayGoldsuit_skill_id]or 0)+1
end
end
if c[m]then
local o=c[m].dbItem
if o.quality>=11 and o.trayGoldsuit_base_id then
j[o.trayGoldsuit_base_id]=(j[o.trayGoldsuit_base_id]or 0)+1
end
if o.quality>=11 and o.trayGoldsuit_skill_id then
l[o.trayGoldsuit_skill_id]=(l[o.trayGoldsuit_skill_id]or 0)+1
end
end
end
for p,q in pairs(e)do
local r=g.databaseManager.suitReader:getRowById(p)
for s,t in ipairs(r.lock_num)do
if q>=t then
d[p]=d[p]or{}
d[p][t]={r["astAttr"..s],r["super_astAttr"..s]}
end
end
end
for u,v in pairs(j)do
local w=g.databaseManager.suitReader:getRowById(u)
for x,y in ipairs(w.lock_num)do
if v>=y then
i[u]=i[u]or{}
i[u][y]={w["astAttr"..x],w["super_astAttr"..x]}
end
end
end
for z,A in pairs(h)do
local B=g.databaseManager.suitReader:getRowById(z)
for C,D in ipairs(B.lock_num)do
if A>=D then
f[z]=f[z]or{}
f[z][D]=B["super_herogift"..C]
end
end
end
for E,F in pairs(l)do
local G=g.databaseManager.suitReader:getRowById(E)
for H,I in ipairs(G.lock_num)do
if F>=I then
k[E]=k[E]or{}
k[E][I]=G["super_herogift"..H]
end
end
end
local J={}
for K,L in pairs(i)do
if not d[K]then
J[K]=L
else
for M,N in ipairsByKey(L)do
J[K]=J[K]or{}
if not d[K][M]then
J[K][M]=N
end
end
end
end
local O={}
for P,Q in pairs(k)do
if not f[P]then
O[P]=Q
else
for R,S in ipairsByKey(Q)do
O[P]=O[P]or{}
if not f[P][R]then
O[P][R]=S
end
end
end
end
return J,O
end
function getGildGoldSuitAdd(a,b,c)
local d={}
local e={}
local f={}
local h={}
local i={}
local j={}
local k={}
local l={}
for m=1,4 do
if b[m]then
local n=b[m].dbItem
if n.quality>=12 and n.gildGoldsuit_base_id then
e[n.gildGoldsuit_base_id]=(e[n.gildGoldsuit_base_id]or 0)+1
end
if n.quality>=12 and n.gildGoldsuit_skill_id then
h[n.gildGoldsuit_skill_id]=(h[n.gildGoldsuit_skill_id]or 0)+1
end
end
if c[m]then
local o=c[m].dbItem
if o.quality>=12 and o.gildGoldsuit_base_id then
j[o.gildGoldsuit_base_id]=(j[o.gildGoldsuit_base_id]or 0)+1
end
if o.quality>=12 and o.gildGoldsuit_skill_id then
l[o.gildGoldsuit_skill_id]=(l[o.gildGoldsuit_skill_id]or 0)+1
end
end
end
for p,q in pairs(e)do
local r=g.databaseManager.suitReader:getRowById(p)
for s,t in ipairs(r.lock_num)do
if q>=t then
d[p]=d[p]or{}
d[p][t]={r["astAttr"..s],r["super_astAttr"..s]}
end
end
end
for u,v in pairs(j)do
local w=g.databaseManager.suitReader:getRowById(u)
for x,y in ipairs(w.lock_num)do
if v>=y then
i[u]=i[u]or{}
i[u][y]={w["astAttr"..x],w["super_astAttr"..x]}
end
end
end
for z,A in pairs(h)do
local B=g.databaseManager.suitReader:getRowById(z)
for C,D in ipairs(B.lock_num)do
if A>=D then
f[z]=f[z]or{}
f[z][D]=B["super_herogift"..C]
end
end
end
for E,F in pairs(l)do
local G=g.databaseManager.suitReader:getRowById(E)
for H,I in ipairs(G.lock_num)do
if F>=I then
k[E]=k[E]or{}
k[E][I]=G["super_herogift"..H]
end
end
end
local J={}
for K,L in pairs(i)do
if not d[K]then
J[K]=L
else
for M,N in ipairsByKey(L)do
J[K]=J[K]or{}
if not d[K][M]then
J[K][M]=N
end
end
end
end
local O={}
for P,Q in pairs(k)do
if not f[P]then
O[P]=Q
else
for R,S in ipairsByKey(Q)do
O[P]=O[P]or{}
if not f[P][R]then
O[P][R]=S
end
end
end
end
return J,O
end
function sendRemoveArmingRequest(a,b)
if(g.mainData.bagData:checkBagIsFullByTid(b["dbItem"]["id"]))then
return
end
local c=b["formationPos"]
local d=b["type"]
g.network:sendMsg(g.netConst.CS_FORMATION_REMOVE_ARM,
function(b,e)
a:onRemoveArmingResponse(b,e,c,d)
end,
{c,d})
end
_B(_M,"onRemoveArmingResponse",7159)
function sendAddGodAnimal(a,b,c,d)
local e=function()
g.network:sendMsg(g.netConst.CS_FORMATION_GOD_ANIMAL_ADD,
function(e,f)
a:onSendAddGodAnimal(e,b,c,d)
end,
{b.id,c})
end
local f=g.mainData.heroFormationData:getGodAnimalData()
if f and f[c]then
local h=g.mainData.heroFormationData:getHaveDownProtecionChange(f,b,c)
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
g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)
return
end
end
e()
end
_B(_M,"onSendAddGodAnimal",7715)
function sendRemoveGodAnimal(a,b,c,d)
if not g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then
local e=function()
g.network:sendMsg(g.netConst.CS_FORMATION_GOD_ANIMAL_REMOVE,
function(b,e)
a:onSendRemoveGodAnimal(b,c,d)
end,
{c})
end
local f=g.mainData.heroFormationData:getGodAnimalData()
if c~=1 and f and f[c]then
local h=g.mainData.heroFormationData:getHaveDownProtecionChange(f,nil,c)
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
g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)
return
end
end
e()
end
end
_B(_M,"onSendRemoveGodAnimal",6934)
function sendAddMultiArmingRequest(a,b)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3,true)==false)then
return
end
local c=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_56)
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55)
local e=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_74)
local f=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)
local h=g.mainData.heroFormationData:getArmInfo(b)
local i=g.mainData.heroFormationData:getHeroInfo(b)
local j=g.mainData.bagData:getMultiArms(h,ArmUtil.sortArmAndUnion,i)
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
g.network:sendMsg(g.netConst.CS_FORMATION_ADD_MULTI_ARM,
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
g.network:sendMsg(g.netConst.CS_FORMATION_TRANSFER_ARM,
function(e,f)
a:onTransferArmingResponse(e,f,b,c,d)
end,
{b,c,d})
end
_B(_M,"onTransferArmingResponse",8239)
function sendSetPartnerRequest(a,b,c)
if(c==0 and g.mainData.herosData:isNumMax())then
g.alertSuspend:showAlert(lang("formation_11"))
return
end
local d=g.mainData.herosData:getHeroInfo(c)
if(d)then
if(g.mainData.heroFormationData:isformationHaveHtid(d["record"]["prototype"]))then
local e=string.format(lang("formation_8"),d.record["name"])
g.alertSuspend:showAlert(e)
return
end
end
g.network:sendMsg(g.netConst.CS_FORMATION_SET_PARTNER,
function(d,e)
a:onSetPartnerResponse(d,e,b,c)
end,
{b,c})
end
function onSetPartnerResponse(a,b,c)
if(b==true)then
g.mainData.herosData:clearNewHeroInfo(c[2])
local d,e=AttrCalculateUtil:getTotalFc()
local f=g.mainData.heroFormationData:setPartner2Position(c[1],c[2])
local h,i=AttrCalculateUtil:getTotalFc()
local j=AttrCalculateUtil:getAttrMapDis(e,i,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=j,["union"]=f,["gap"]=-50})
sendNotification(g.noteConst.FORMATION_PARTNER_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function sendSetPartnersDown(a)
local b=g.mainData.heroFormationData:getPartnerNum()
local c=g.mainData.herosData:getNum()
local d=g.mainData.herosData:getMaxNum()
if b<=0 then
return
end
if c+b>=d then
g.alertSuspend:showAlert(lang("formation_11"))
return
end
g.network:sendMsg(g.netConst.CS_FORMATION_REMOVE_ALL_PARTNERS,
function(b,c)
a:successSetPartnersDown(b)
end,
{})
end
function successSetPartnersDown(a,b)
if(b==true)then
local c,d=AttrCalculateUtil:getTotalFc()
local e=g.mainData.heroFormationData:clearAllPareters()
local f,h=AttrCalculateUtil:getTotalFc()
local i=AttrCalculateUtil:getAttrMapDis(d,h,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=i,["union"]=e,["gap"]=-50})
sendNotification(g.noteConst.FORMATION_PARTNERS_DOWN)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function sendOpenPartner(a,b,c)
local d=g.mainData.userdata.hero_partner_map[b]
if(g.mainData.userdata.level<d)then
g.alertSuspend:showAlert(lang("formation_12"))
return
end
local e=g.mainData.userdata.hero_partner_gold[b]
local f=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,e,true)
if(not f)then
return
end
g.network:sendMsg("formation.openPartner",
function(d,f)
a:onOpenPartner(d,f,b,e,c)
end,
{b})
end
_B(_M,"onOpenPartner",5833)
function sendSetBuddyRequest(a,b,c)
if(c==0 and g.mainData.herosData:isNumMax())then
g.alertSuspend:showAlert(lang("formation_11"))
return
end
local d=g.mainData.herosData:getHeroInfo(c)
local e=g.mainData.heroFormationData:getBuddyHeroInfo(b)
if(d and not(e and d["record"]["prototype"]==e["record"]["prototype"]))then
if(g.mainData.heroFormationData:isformationHaveHtid(d["record"]["prototype"]))then
local f=string.format(lang("formation_8"),d.record["name"])
g.alertSuspend:showAlert(f)
return
end
end
g.network:sendMsg("formation.setBuddy",
function(d,e)
a:onSetBuddyResponse(d,e,b,c)
end,
{b,c})
end
function onSetBuddyResponse(a,b,c,d,e)
if(b==true)then
g.mainData.herosData:clearNewHeroInfo(c[2])
local f,h=AttrCalculateUtil:getTotalFc()
local i=g.mainData.heroFormationData:setBuddy2Position(c[1],c[2])
local j,k=AttrCalculateUtil:getTotalFc()
local l=AttrCalculateUtil:getAttrMapDis(h,k,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=l,["union"]=i,["gap"]=-50})
sendNotification(g.noteConst.FORMATION_BUDDY_ON_OK,c)
g.mainData.jointSkillData:updateJointSkillState()
FormationTipUtil:showFcTip()
end
end
function checkCanOpenBuddy(a,b,c)
local d=g.databaseManager.buddyReader:getRowById(b)
local e=d["open_level"]
if(g.mainData.userdata.level<e)then
if not c then
g.alertSuspend:showAlert(lang("formation_12"))
end
return false
end
local f=d["open_cost"]
for h,i in ipairs(f)do
local j,k,l=i[1],i[2],i[3]
if(j==g.priceTypeConst.ITEM)then
local m=g.spendManager:checkItemIsEnoughByInfo(k,l,not c)
if(not m)then
return false
end
else
local n=g.spendManager:checkIsEnoughByInfo(j,l,not c)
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
g.network:sendMsg("formation.openBuddy",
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
g.spendManager:spendByInfo(k,m)
end
end
g.mainData.heroFormationData.buddy[d]=0
if(e)then
e()
end
sendNotification(g.noteConst.OPEN_BUDDY_OK)
end
end
function buddyUpgrade(a,b,c)
g.network:sendMsg("formation.buddyLvUp",
function(d,e)
a:onBuddyUpgrade(d,e,b,c)
end,
{b})
end
_B(_M,"onBuddyUpgrade",7314)
function sendFormationBookLevelUp(a,b,c,d)
if(not a:isFormationBookOpen(b,true))then
return
end
local e=g.databaseManager.formationBookReader:getRowById(b)
local f=g.mainData.heroFormationData.formationBookInfo:getLevel(b)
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
local m=g.spendManager:checkItemIsEnoughByInfo(j,k)
if(not m)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})
return
end
end
g.network:sendMsg("formationBook.levelUp",
function(e,f)
a:onFormationBookLevelUp(e,f,b,c,d)
end,
{b,c})
end
_B(_M,"onFormationBookLevelUp",5087)
function sendUseFormationBook(a,b,c)
if(not a:isFormationBookOpen(b,true))then
return
end
g.network:sendMsg("formationBook.useFormationBook",
function(d,e)
a:onUseFormationBook(d,e,b,c)
end,
{b})
end
_B(_M,"onUseFormationBook",4828)
function sendFormationBookReset(a,b,c)
if(not a:isFormationBookOpen(b,true))then
return
end
g.network:sendMsg("formationBook.reset",
function(d,e)
a:onFormationBookReset(d,e,b,c)
end,
{b})
end
_B(_M,"onFormationBookReset",6355,"isFormationBookOpen",4732)
function getGuideName(a)return"FormationProxy"end
_B(_M,"guideProcess",1592,"guideClear",2226)
function buddyReset(a,b,c)
local d=b.id
g.network:sendMsg("formation.rebornBuddy",
function(e,f)
a:onBuddyReset(e,f,d,c,b)
end,
{d})
end
_B(_M,"onBuddyReset",7454)
function sendAddTopAnimal(a,b,c,d)
local e=function()
g.network:sendMsg(g.netConst.CS_FORMATION_TOP_ANIMAL_ADD,
function(e,f)
a:onSendAddTopAnimal(e,b,c,d)
end,
{b.id,c})
end
local f=g.mainData.heroFormationData:getTopAnimalData()
e()
end
function onSendAddTopAnimal(a,b,c,d,e)
local f=g.mainData.heroFormationData.topAnimalData[d]
if f then
f:unbindFormation()
end
c:bindFormation(true)
c:unbindFormation()
c:bindFormation()
c:setIndex(d)
g.mainData.heroFormationData:setTopAnimalData(c,d)
g.mainData.heroFormationData.topAnimalData[d].isNew=false
if e then
e()
end
g.tipsManager:showAttributeChangeTips({["union"]=union,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,b)
AudioEngine.playEffectByID(c["dbItem"].default_sound)
end
function sendRemoveTopAnimal(a,b,c,d)
if not g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TOP_ANIMAL)then
local e=function()
g.network:sendMsg(g.netConst.CS_FORMATION_TOP_ANIMAL_REMOVE,
function(b,e)
a:onSendRemoveTopAnimal(b,c,d)
end,
{c})
end
e()
end
end
function onSendRemoveTopAnimal(a,b,c,d)
g.mainData.heroFormationData:setTopAnimalData(nil,c)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,b)
if d then
d()
end
end end)
_R("game/modules/formation/FormationSlot",function(...) module(...,_SU"DragSlot",_PS)
DragFormationItem=_RM"formation.DragFormationItem"
DragManager=require("game.manager.DragManager")
FormationSlotLock=_RM"formation.FormationSlotLock"
FormationProxy=_RM"formation.FormationProxy"
proxy=nil
index=nil
heroInfo=nil
openLevel=nil
lock=nil
function ctor(a)a.proxy=FormationProxy:ins()end
_B(_M,"_addLock",4743)
function setIndex(a,b)
a.index=b
a.openLevel=a.proxy.formationOpenMap[b]
if(a:isOpen()==false)then
a:_addLock()
end
end
function onTouchOver(a,b)
if(a:isOpen()==false)then
return
end
a.image_frame:setVisible(b)
end
function onTouchOverEnd(a,b,c)
a.image_frame:setVisible(false)
if(a:isOpen()==false)then
return
end
local d=b["heroInfo"]
if(c)then
if(a.item)then
if(d==a.item["heroInfo"])then
return
end
local e=a.item
c:addItem(a.item["heroInfo"])
a.proxy:updateListTemp(c.index,a.item["heroInfo"]["hid"])
a:addItem(d)
a.proxy:updateListTemp(a.index,d["hid"])
else
a:addItem(d)
a.proxy:updateListTemp(a.index,d["hid"])
c:removeItem()
a.proxy:updateListTemp(c.index,nil)
end
else
if(a.heroInfo==nil)then
if(a.proxy:isFormationMax())then
return
end
end
if(a.heroInfo and a.heroInfo["isProtagonist"])then return end
a:addItem(d)
a.proxy:updateListTemp(a.index,d["hid"])
end
sendNotification(g.noteConst.HERO_UPDATE_FORMATION_OK)
end
_B(_M,"isOpen",1222,"addItem",5001,"removeItem",3155,"_creatItem",2995) end)
_R("game/modules/formation/FormationSlotLock",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)
super.ctor(a,b)
local c=g.baseJsonUI:new("UI_lineUp_lock")
a:addChild(c)
a.label_des=c:getUIByName("Label_level")
end
function setOpenLevel(a,b)a.label_des:setText(string.format(lang("formation_13"),b))end
_B(_M,"createInstance",239) end)
_R("game/modules/formation/FormationView",function(...) module(...,seeall("lib.Class"),_PS)
DragManager=require("game.manager.DragManager")
DragFormationItem=_RM"formation.DragFormationItem"
FormationSlot=_RM"formation.FormationSlot"
HeroListSlot=_RM"formation.HeroListSlot"
FormationProxy=_RM"formation.FormationProxy"
proxy=nil
pos_list={2,3,5,6,8,9}
_B(_M,"initLayout",6461,"dispose",2364,"ctor",5003,"dataReady",818,"refreshFormation",6197,"initFormationSlot",5350,"creatFormationSlot",3281)
attack_sep_list={3,6,9,2,5,8}
attack_sep_str={lang("formation_1"),lang("formation_2"),lang("formation_3"),lang("formation_4"),lang("formation_5"),lang("formation_6")}
_B(_M,"updateAttackSep",6015,"regNote",1438,"removeNote",844) end)
_R("game/modules/formation/HeroListSlot",function(...) module(...,_SU"DragSlot",_PS)
FormationProxy=_RM"formation.FormationProxy"
function ctor(a)a.proxy=FormationProxy:ins()end
function onTouchOver(a,b,c)
if(true)then return end
local d=b["heroInfo"]
if(d["isProtagonist"])then return end
if(c)then
c:removeItem()
a.proxy:updateListTemp(c.index,nil)
sendNotification(g.noteConst.HERO_UPDATE_FORMATION_OK)
end
end end)
