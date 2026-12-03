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
_R("game/game_TM/modules_TM/formation/FormationProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)ArmUtil=require("game.game_TM.modules_TM.arm.ArmUtil")
slot2Arm=require("game.consts.HeroConst").slot2Arm HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
AttrCalculateUtil=require("game.game_TM.modules_TM.heroFormation.AttrCalculateUtil")FormationTipUtil=require("game.game_TM.modules_TM.heroFormation.FormationTipUtil")
BagConsts=require("game.modules.bag.BagConst.BagConsts")max=nil formationOpenMap=nil listTemp=nil mapTemp=nil
heroFormationInfo=nil armSelectPanel_formationPos=nil _ins=nil
function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)super.ctor(self)self:initAttrConfig()end
function initAttrConfig(self)local config=g.databaseManager_TM.currentConfigReader:getConfig()self.formationOpenMap={}
for _,v in ipairs(config["arrangement"])do self.formationOpenMap[v[2]]=v[1]end self.max=config["max_hero"]
end function essentialData(self)return{g.mainData_TM.heroFormationData,g.mainData_TM.bagData}end
function isbattleNumOpen(self,index)return g.mainData_TM.userdata.level>=g.mainData_TM.userdata.hero_position_map[index]
end function isFormationMax(self)local num=0 for k,v in pairs(self.listTemp)do num=num+1 end return num>=self.max
end function sendGetRequset(self,callback)g.network:sendMsg(g.netConst_TM.CS_FORMATION_GET,
function(ret,args)self:onGetResponse(ret,args,callback)end,{})end
function onGetResponse(self,ret,args,callback)g.mainData_TM.formationData:parseData(ret)self.listTemp={}
for k,v in pairs(g.mainData_TM.formationData.list)do self.listTemp[k]=v end self.mapTemp={}for k,v in pairs(g.mainData_TM.formationData.map)do
self.mapTemp[k]=v end if(callback)then callback()end end
function sendSetRequest(self,callback)g.network:sendMsg(g.netConst_TM.CS_FORMATION_SET,
function(ret,args)self:onSetResponse(ret,args,callback)end,{totable(self.listTemp)})end
function onSetResponse(self,ret,args,callback)g.mainData_TM.formationData:setList(self.listTemp)if(callback)then
callback()end end function updateListTemp(self,index,hid)self.listTemp[index]=hid self.mapTemp={}for index,hid in pairs(self.listTemp)do
self.mapTemp[hid]=true end sendNotification(g.noteConst_TM.FORMATION_SET_ATTACK_SEQ)end
function sendGetOtherPositionInfo(self,uid,callback)g.network:sendMsg("tmFormation.getOtherPositionInfo",
function(ret,args)self:onGetOtherPositionInfo(ret,args,callback)end,{uid})end
function onGetOtherPositionInfo(self,ret,args,callback)local heroFormationInfo=HeroFormationInfo:new()
heroFormationInfo:init(ret)self.heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,nil,true)
end function sendGetOtherPositionInfoByMethod(self,method,data)g.network:sendMsg(method,
function(ret,args)self:onGetOtherPositionInfo(ret,args)end,data)end
function sendGetHerosRequest(self,uid,callback)g.network:sendMsg(g.netConst_TM.CS_FORMATION_GET_HEROS,
function(ret,args)self:onGetHerosRespose(ret,args,callback)end,{uid})end
function onGetHerosRespose(self,ret,args,callback)callback(ret)end
function sendUnsetHeroFromPositionRequest(self,heroInfo)local config=g.databaseManager_TM.currentConfigReader:getConfig()
if(g.mainData_TM.userdata.level<config["discharge_level_limit"])then g.alertSuspend:showAlert(string.format(lang("formation_7"),config["discharge_level_limit"]))
return end local armInfo=heroInfo:getArmInfo()for type=1,9 do local arm=armInfo:getArm(type)if(arm)then
if(g.mainData_TM.bagData:checkBagIsFullByTid(arm["dbItem"]["id"]))then return end end end local spiritInfo=heroInfo:getSpiritInfo()
for pos=1,6 do local item=spiritInfo:getItem(pos)if(item)then if(g.mainData_TM.bagData:checkBagIsFullByTid(item["dbItem"]["id"]))then
return end end end local brochureInfo=heroInfo:getBrochureInfo()for _,item in pairs(brochureInfo.brochureDetail)do
if(g.mainData_TM.bagData:checkBagIsFullByTid(item["dbItem"]["id"]))then return end end local soulSkillInfo=heroInfo.getSoulSkillInfo and heroInfo:getSoulSkillInfo()
local bingfuInfo=heroInfo:getBingFuInfo()local bingShuInfo=heroInfo:getBingShuInfo()local jobSkillInfo=heroInfo:getJobSkillInfo()
local yanWuInfo=heroInfo:getYanWuInfo()local soulStoneInfo=heroInfo:getSoulStoneInfo()local soulJadeInfo=heroInfo:getSoulJadeInfo()
for pos=1,4 do local item=yanWuInfo:getItem(pos)if(item)then if(g.mainData_TM.bagData:checkBagIsFullByTid(item["dbItem"]["id"]))then
return end if item:haveYanWuSouls()and g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return end end end g.network:sendMsg("tmFormation.unsetHeroFromPosition",
function(ret,args)self:onUnsetHeroFromPositionResponse(ret,args,armInfo,spiritInfo,brochureInfo,bingfuInfo,soulSkillInfo,bingShuInfo,jobSkillInfo,yanWuInfo,soulStoneInfo,soulJadeInfo)
end,{heroInfo["formationPos"]})end
function onUnsetHeroFromPositionResponse(self,ret,args,armInfo,spiritInfo,brochureInfo,bingfuInfo,soulSkillInfo,bingShuInfo,jobSkillInfo,yanWuInfo,soulStoneInfo,soulJadeInfo)
if(ret==true)then g.mainData_TM.heroFormationData:setHero2Position(args[1],args[2])armInfo:removeAllArm()
spiritInfo:removeAllItem()brochureInfo:removeAllItem()bingfuInfo:removeAllItem()if yanWuInfo then yanWuInfo:removeAllItem()end
if soulSkillInfo then soulSkillInfo:removeAllItem()end if bingShuInfo then bingShuInfo:removeAllItem()end
if jobSkillInfo then jobSkillInfo:removeAllItem()end if soulStoneInfo then soulStoneInfo:removeAllItem()end
if soulJadeInfo then soulJadeInfo:removeAllItem()end g.mainData_TM.heroFormationData:updateArmUnionMap(args[1])
sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,args)if g.mainData and g.mainData.jointSkillData then g.mainData.jointSkillData:updateJointSkillState()end
FormationTipUtil:showFcTip()end end
function transHeroPos(self,pos1,pos2)g.network:sendMsg("tmFormation.transHero",
function(ret,args)self:onTransHeroPos(ret,args)end,{pos1,pos2})end
function onTransHeroPos(self,ret,args)if(ret==true)then local pos1,pos2=args[1],args[2]local heroInfo1=g.mainData_TM.heroFormationData:getHeroInfo(pos1)
local heroInfo2=g.mainData_TM.heroFormationData:getHeroInfo(pos2)local hid1,hid2=heroInfo1["hid"],heroInfo2["hid"]
local _,attr_before=AttrCalculateUtil:getTotalFc()local union_list=g.mainData_TM.heroFormationData:swapHeroPosition(pos1,pos2)
local _,attr_after=AttrCalculateUtil:getTotalFc()local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=attr,["union"]=union_list,["gap"]=-50})FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,{pos2,hid1})sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,{pos1,hid2})
if g.mainData and g.mainData.jointSkillData then g.mainData.jointSkillData:updateJointSkillState()end end
end function checkNewHeroCanAddSoulStone(self,heroInfo1,heroInfo2)if heroInfo1 then local canAdd=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(heroInfo2 .htid)or false
if not canAdd then local soulStoneInfo=heroInfo1:getSoulStoneInfo()if soulStoneInfo then soulStoneInfo:removeAllItem()
end end end end function sendSetHero2PositionRequest(self,pos,hid)local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)
local heroInfo_old=g.mainData_TM.heroFormationData:getHeroInfo(pos)self:checkNewHeroCanAddSoulStone(heroInfo_old,heroInfo)
if(g.mainData_TM.heroFormationData:isformationHaveHtid(heroInfo["record"]["prototype"]))then if(heroInfo_old==nil or heroInfo["record"]["prototype"]~=heroInfo_old["record"]["prototype"])then
local text=string.format(lang("formation_8"),heroInfo.record["name"])g.alertSuspend:showAlert(text)return
end end g.network:sendMsg(g.netConst_TM.CS_FORMATION_SET_HERO_TO_POSITION,
function(ret,args)self:recevieSetHero2PositionResponse(ret,args)end,{pos,hid})end
function recevieSetHero2PositionResponse(self,ret,args)if(ret==true)then g.guideManager:register(self)
local _,attr_before=AttrCalculateUtil:getTotalFc()g.mainData_TM.herosData:clearNewHeroInfo(args[2])local aura_list_old=g.mainData_TM.heroFormationData:updateAuraState()
local fun=function()local union_list=g.mainData_TM.heroFormationData:setHero2Position(args[1],args[2])
local heroInfo=g.mainData_TM.herosData:getHeroInfo(args[2])local _,attr_after=AttrCalculateUtil:getTotalFc()
local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})local aura_list_new=g.mainData_TM.heroFormationData:updateAuraState()
local add_aura={}for _,aura_id1 in ipairs(aura_list_new)do local is_new=true for _,aura_id2 in ipairs(aura_list_old)do
if aura_id1==aura_id2 then is_new=false break end end if is_new then local record_aura=g.databaseManager.heroAuraReader:getRowById(aura_id1)
local aura_hero=g.mainData_TM.heroFormationData:getHeroInfoByPrototype(record_aura["group_user_id"])local des=""
for k,v in ipairs(record_aura["attributes"])do local name=g.databaseManager.affixReader:getName(v[1])
local value=g.databaseManager.affixReader:getShowValue(v[1],v[2])if(k>1)then des=des..","end des=des..string.format(lang("translate_2873"),name,value)
end table.insert(add_aura,{aura_hero["record"]["name"],record_aura["name"],des})end end g.tipsManager:showAttributeChangeTips({["attr"]=attr,["union"]=union_list,["add_aura"]=add_aura,["gap"]=-50})
FormationTipUtil:showFcTip()sendNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,args)if g.mainData and g.mainData.jointSkillData then g.mainData.jointSkillData:updateJointSkillState()end
end self:sendGetRequset(fun)end end
function getCurrentArms(self,position)local armInfo=g.mainData_TM.heroFormationData:getArmInfo(position)
local tab={}for i=1,4 do local arm=armInfo:getArm(i)if arm then tab[i]={dbItem=arm.dbItem}end end self.currentArms=tab
end function sendAddArmingRequest(self,postion,type,arm)if(arm["if_exp"]==1)then return end if(arm["dbItem"]["if_not_equip"]==1)then return end
self:getCurrentArms(postion)g.network:sendMsg(g.netConst_TM.CS_FORMATION_ADD_ARM,
function(ret,args)self:onAddArmingResponse(ret,args,postion,{arm})end,{postion,type,arm["id"]})end
function onAddArmingResponse(self,ret,args,position,arms)g.guideManager:register(self)local armInfo=g.mainData_TM.heroFormationData:getArmInfo(position)
local heroInfo=g.mainData_TM.heroFormationData:getHeroInfo(position)local attrMap_before=AttrCalculateUtil:getShowAttrMap(heroInfo)
local armMaster={}local suit=nil local num_arms=#arms local purpleGoldSuitFlag=false local colorGoldSuitFlag=false
for k,arm in ipairs(arms)do armInfo:addArm(arm)local lv1,lv2,lv5=armInfo:checkEnableArmMaster(arm.type)
local lv3,lv4,lv6=armInfo:checkEnableTreasureMaster(arm.type)if(lv1)then table.insert(armMaster,{1,lv1})
table.insert(armMaster,{2,lv2})table.insert(armMaster,{5,lv5})end if(lv3)then table.insert(armMaster,{3,lv3})
table.insert(armMaster,{4,lv4})table.insert(armMaster,{6,lv6})end if arm:isColorGoldMax()and arm["dbItem"]["colorGoldsuit_base_id"]then
colorGoldSuitFlag=true elseif arm:isPurpleGoldMax()and arm["dbItem"]["purpleGoldsuit_base_id"]then
purpleGoldSuitFlag=true end local suit_id=arm["dbItem"]["suit_id"]if(num_arms==1 and suit_id)then local _,num=arm:getCurSuit()
suit={suit_id,num}end end local union=g.mainData_TM.heroFormationData:updateArmUnionState(position)local attr=FormationTipUtil:getHeroAttrChange(attrMap_before,heroInfo)
if colorGoldSuitFlag then local lastArms=self.currentArms self:getCurrentArms(position)local colorGoldSuitAttrAdd,colorGoldSuitSkillAdd=self:getColorGoldSuitAdd(lastArms,self.currentArms)
g.moduleManager.open(g.panelNameConst_TM.armColorGoldSuitTipsPanel,{attrAdd=colorGoldSuitAttrAdd,skillAdd=colorGoldSuitSkillAdd,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=union,["attr"]=attr,["armMaster"]=armMaster,["suit"]=suit,["gap"]=-50})
end})elseif purpleGoldSuitFlag then local lastArms=self.currentArms self:getCurrentArms(position)local purpleGoldSuitAttrAdd,purpleGoldSuitSkillAdd=self:getPurpleGoldSuitAdd(lastArms,self.currentArms)
g.moduleManager.open(g.panelNameConst_TM.armPurpleGoldSuitTipsPanel,{attrAdd=purpleGoldSuitAttrAdd,skillAdd=purpleGoldSuitSkillAdd,cb=function()
g.tipsManager:showAttributeChangeTips({["union"]=union,["attr"]=attr,["armMaster"]=armMaster,["suit"]=suit,["gap"]=-50})
end})else g.tipsManager:showAttributeChangeTips({["union"]=union,["attr"]=attr,["armMaster"]=armMaster,["suit"]=suit,["gap"]=-50})
end FormationTipUtil:showFcTip()sendNotification(g.noteConst_TM.HERO_ADD_ARMING_OK,arms)end
function getPurpleGoldSuitAdd(self,beforeTab,nowTab)local suitBaseBefore={}local suitBaseBeforeNum={}
local suitSkillBefore={}local suitSkillBeforeNum={}local suitBaseNow={}local suitBaseNowNum={}local suitSkillNow={}
local suitSkillNowNum={}for i=1,4 do if beforeTab[i]then local record=beforeTab[i].dbItem if record.purpleGoldsuit_base_id then
suitBaseBeforeNum[record.purpleGoldsuit_base_id]=(suitBaseBeforeNum[record.purpleGoldsuit_base_id]or 0)+1
end if record.purpleGoldsuit_skill_id then suitSkillBeforeNum[record.purpleGoldsuit_skill_id]=(suitSkillBeforeNum[record.purpleGoldsuit_skill_id]or 0)+1
end end if nowTab[i]then local record=nowTab[i].dbItem if record.purpleGoldsuit_base_id then
suitBaseNowNum[record.purpleGoldsuit_base_id]=(suitBaseNowNum[record.purpleGoldsuit_base_id]or 0)+1 end
if record.purpleGoldsuit_skill_id then suitSkillNowNum[record.purpleGoldsuit_skill_id]=(suitSkillNowNum[record.purpleGoldsuit_skill_id]or 0)+1
end end end for suitId,suitNum in pairs(suitBaseBeforeNum)do local record=g.databaseManager.suitReader:getRowById(suitId)
for k,v in ipairs(record.lock_num)do if suitNum>=v then suitBaseBefore[suitId]=suitBaseBefore[suitId]or{}
suitBaseBefore[suitId][v]={record["astAttr"..k],record["super_astAttr"..k]}end end end for suitId,suitNum in pairs(suitBaseNowNum)do
local record=g.databaseManager.suitReader:getRowById(suitId)for k,v in ipairs(record.lock_num)do if suitNum>=v then
suitBaseNow[suitId]=suitBaseNow[suitId]or{}suitBaseNow[suitId][v]={record["astAttr"..k],record["super_astAttr"..k]}
end end end for suitId,suitNum in pairs(suitSkillBeforeNum)do local record=g.databaseManager.suitReader:getRowById(suitId)
for k,v in ipairs(record.lock_num)do if suitNum>=v then suitSkillBefore[suitId]=suitSkillBefore[suitId]or{}
suitSkillBefore[suitId][v]=record["super_herogift"..k]end end end for suitId,suitNum in pairs(suitSkillNowNum)do
local record=g.databaseManager.suitReader:getRowById(suitId)for k,v in ipairs(record.lock_num)do if suitNum>=v then
suitSkillNow[suitId]=suitSkillNow[suitId]or{}suitSkillNow[suitId][v]=record["super_herogift"..k]end end
end local attrAdd={}for k,v in pairs(suitBaseNow)do if not suitBaseBefore[k]then attrAdd[k]=v else for kk,vv in ipairsByKey(v)do
attrAdd[k]=attrAdd[k]or{}if not suitBaseBefore[k][kk]then attrAdd[k][kk]=vv end end end end local skillAdd={}
for k,v in pairs(suitSkillNow)do if not suitSkillBefore[k]then skillAdd[k]=v else for kk,vv in ipairsByKey(v)do
skillAdd[k]=skillAdd[k]or{}if not suitSkillBefore[k][kk]then skillAdd[k][kk]=vv end end end end return attrAdd,skillAdd
end function getColorGoldSuitAdd(self,beforeTab,nowTab)local suitBaseBefore={}local suitBaseBeforeNum={}
local suitSkillBefore={}local suitSkillBeforeNum={}local suitBaseNow={}local suitBaseNowNum={}local suitSkillNow={}
local suitSkillNowNum={}for i=1,4 do if beforeTab[i]then local record=beforeTab[i].dbItem if record.quality>=10 and record.colorGoldsuit_base_id then
suitBaseBeforeNum[record.colorGoldsuit_base_id]=(suitBaseBeforeNum[record.colorGoldsuit_base_id]or 0)+1
end if record.quality>=10 and record.colorGoldsuit_skill_id then suitSkillBeforeNum[record.colorGoldsuit_skill_id]=(suitSkillBeforeNum[record.colorGoldsuit_skill_id]or 0)+1
end end if nowTab[i]then local record=nowTab[i].dbItem if record.quality>=10 and record.colorGoldsuit_base_id then
suitBaseNowNum[record.colorGoldsuit_base_id]=(suitBaseNowNum[record.colorGoldsuit_base_id]or 0)+1 end if record.quality>=10 and record.colorGoldsuit_skill_id then
suitSkillNowNum[record.colorGoldsuit_skill_id]=(suitSkillNowNum[record.colorGoldsuit_skill_id]or 0)+1 end
end end for suitId,suitNum in pairs(suitBaseBeforeNum)do local record=g.databaseManager.suitReader:getRowById(suitId)
for k,v in ipairs(record.lock_num)do if suitNum>=v then suitBaseBefore[suitId]=suitBaseBefore[suitId]or{}
suitBaseBefore[suitId][v]={record["astAttr"..k],record["super_astAttr"..k]}end end end for suitId,suitNum in pairs(suitBaseNowNum)do
local record=g.databaseManager.suitReader:getRowById(suitId)for k,v in ipairs(record.lock_num)do if suitNum>=v then
suitBaseNow[suitId]=suitBaseNow[suitId]or{}suitBaseNow[suitId][v]={record["astAttr"..k],record["super_astAttr"..k]}
end end end for suitId,suitNum in pairs(suitSkillBeforeNum)do local record=g.databaseManager.suitReader:getRowById(suitId)
for k,v in ipairs(record.lock_num)do if suitNum>=v then suitSkillBefore[suitId]=suitSkillBefore[suitId]or{}
suitSkillBefore[suitId][v]=record["super_herogift"..k]end end end for suitId,suitNum in pairs(suitSkillNowNum)do
local record=g.databaseManager.suitReader:getRowById(suitId)for k,v in ipairs(record.lock_num)do if suitNum>=v then
suitSkillNow[suitId]=suitSkillNow[suitId]or{}suitSkillNow[suitId][v]=record["super_herogift"..k]end end
end local attrAdd={}for k,v in pairs(suitBaseNow)do if not suitBaseBefore[k]then attrAdd[k]=v else for kk,vv in ipairsByKey(v)do
attrAdd[k]=attrAdd[k]or{}if not suitBaseBefore[k][kk]then attrAdd[k][kk]=vv end end end end local skillAdd={}
for k,v in pairs(suitSkillNow)do if not suitSkillBefore[k]then skillAdd[k]=v else for kk,vv in ipairsByKey(v)do
skillAdd[k]=skillAdd[k]or{}if not suitSkillBefore[k][kk]then skillAdd[k][kk]=vv end end end end return attrAdd,skillAdd
end function sendRemoveArmingRequest(self,arm)if(g.mainData_TM.bagData:checkBagIsFullByTid(arm["dbItem"]["id"]))then
return end local position=arm["formationPos"]local type=arm["type"]g.network:sendMsg(g.netConst_TM.CS_FORMATION_REMOVE_ARM,
function(ret,args)self:onRemoveArmingResponse(ret,args,position,type)end,{position,type})end
function onRemoveArmingResponse(self,ret,args,position,type)local armInfo=g.mainData_TM.heroFormationData:getArmInfo(position)
local heroInfo=g.mainData_TM.heroFormationData:getHeroInfo(position)local attrMap_before=AttrCalculateUtil:getShowAttrMap(heroInfo)
armInfo:removeArm(type)local union=g.mainData_TM.heroFormationData:updateArmUnionState(position)local attr=FormationTipUtil:getHeroAttrChange(attrMap_before,heroInfo)
g.tipsManager:showAttributeChangeTips({["attr"]=attr,["gap"]=-50})FormationTipUtil:showFcTip()
sendNotification(g.noteConst_TM.HERO_REMOVE_ARMING_OK,type)end
function sendAddGodAnimal(self,item,index,cbFunc)local callback=function()g.network:sendMsg(g.netConst_TM.CS_FORMATION_GOD_ANIMAL_ADD,
function(ret,args)self:onSendAddGodAnimal(ret,item,index,cbFunc)end,{item.id,index})end local old_items=g.mainData_TM.heroFormationData:getGodAnimalData()
if old_items and old_items[index]then local have_down=g.mainData_TM.heroFormationData:getHaveDownProtecionChange(old_items,item,index)
if have_down then local data={cancelCb=nil,sureCb=callback,tip1=lang("translate_1248"),tip2=nil,spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),sureBtnText=lang("friend_18")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,data)
return end end callback()end function onSendAddGodAnimal(self,ret,item,index,cbFunc)local oldItem=g.mainData_TM.heroFormationData.godAnimalData[index]
if oldItem then oldItem:unbindFormation()end item:bindFormation(true)local union=item.unionInfo:updateUnionState()
item:unbindFormation()item:bindFormation()item:setIndex(index)local have_down=g.mainData_TM.heroFormationData:setGodAnimalData(item,index)
g.mainData_TM.heroFormationData.godAnimalData[index].isNew=false if cbFunc then cbFunc()end g.tipsManager:showAttributeChangeTips({["union"]=union,["gap"]=-50})
FormationTipUtil:showFcTip()sendNotification(g.noteConst_TM.FORMATION_GODANIMAL_CHG_OK,ret)AudioEngine.playEffectByID(item["dbItem"].default_sound)
if have_down then g.alertSuspend:showAlert(lang("translate_1249"))end end
function sendRemoveGodAnimal(self,item,index,callback)if not g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then
local cb=function()g.network:sendMsg(g.netConst_TM.CS_FORMATION_GOD_ANIMAL_REMOVE,
function(ret,args)self:onSendRemoveGodAnimal(ret,index,callback)end,{index})end local old_items=g.mainData_TM.heroFormationData:getGodAnimalData()
if index~=1 and old_items and old_items[index]then local have_down=g.mainData_TM.heroFormationData:getHaveDownProtecionChange(old_items,nil,index)
if have_down then local data={cancelCb=nil,sureCb=cb,tip1=lang("translate_1248"),tip2=nil,spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),sureBtnText=lang("friend_18")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,data)
return end end cb()end end function onSendRemoveGodAnimal(self,ret,index,callback)local have_down if index==1 then
for k,v in pairs(g.mainData_TM.heroFormationData:getGodAnimalData())do g.mainData_TM.heroFormationData:setGodAnimalData(nil,k)
end FormationTipUtil:showFcTip()else have_down=g.mainData_TM.heroFormationData:setGodAnimalData(nil,index)
end sendNotification(g.noteConst_TM.FORMATION_GODANIMAL_CHG_OK,ret)if callback then callback()end if have_down then
g.alertSuspend:showAlert(lang("translate_1249"))end end
function sendAddMultiArmingRequest(self,position)if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_3,true)==false)then
return end local is_open_treasure=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_56)
local is_open_awake=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_55)local is_open_pet=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_74)
local is_open_god=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_94)local armInfo=g.mainData_TM.heroFormationData:getArmInfo(position)
local heroInfo=g.mainData_TM.heroFormationData:getHeroInfo(position)local arms=g.mainData_TM.bagData:getMultiArms(armInfo,ArmUtil.sortArmAndUnion,heroInfo)
local arms_temp={}for _,arm in ipairs(arms)do if(arm.type==9)then if(is_open_god)then table.insert(arms_temp,arm)
end elseif(arm.type==8)then if(is_open_pet)then table.insert(arms_temp,arm)end elseif(arm.type==7)then if(is_open_awake)then
table.insert(arms_temp,arm)end elseif(arm.type==5 or arm.type==6)then if(is_open_treasure)then table.insert(arms_temp,arm)
end else table.insert(arms_temp,arm)end end arms=arms_temp if(#arms==0)then g.alertSuspend:showAlert(lang("formation_9"))
return end local t={}for k,arm in ipairs(arms)do table.insert(t,{position,arm.type,arm.id})end self:getCurrentArms(position)
g.network:sendMsg(g.netConst_TM.CS_FORMATION_ADD_MULTI_ARM,
function(ret,args)self:onAddArmingResponse(ret,args,position,arms)end,{t})end
function sendTransferArmingRequset(self,position,toPosition,type)if(position==toPosition)then g.alertSuspend:showAlert(lang("formation_10"))
return end g.network:sendMsg(g.netConst_TM.CS_FORMATION_TRANSFER_ARM,
function(ret,args)self:onTransferArmingResponse(ret,args,position,toPosition,type)end,{position,toPosition,type})
end function onTransferArmingResponse(self,ret,args,position,toPosition,type)local armInfo=g.mainData_TM.heroFormationData:getArmInfo(position)
local toArmInfo=g.mainData_TM.heroFormationData:getArmInfo(toPosition)local heroInfo=g.mainData_TM.heroFormationData:getHeroInfo(toPosition)
local attrMap_before=AttrCalculateUtil:getShowAttrMap(heroInfo)local arm=armInfo["armingDetail"][tostring(type)]
armInfo:removeArm(type)toArmInfo:addArm(arm)g.mainData_TM.heroFormationData:updateArmUnionState(position)
local armMaster={}local lv1,lv2=toArmInfo:checkEnableArmMaster(arm.type)local lv3,lv4=toArmInfo:checkEnableTreasureMaster(arm.type)
if(lv1)then table.insert(armMaster,{1,lv1})table.insert(armMaster,{2,lv2})end if(lv3)then table.insert(armMaster,{3,lv3})
table.insert(armMaster,{4,lv4})end local suit=nil local suit_id=arm["dbItem"]["suit_id"]if(suit_id)then
local _,num=arm:getCurSuit()suit={suit_id,num}end local union=g.mainData_TM.heroFormationData:updateArmUnionState(toPosition)
local attr=FormationTipUtil:getHeroAttrChange(attrMap_before,heroInfo)g.tipsManager:showAttributeChangeTips({["union"]=union,["attr"]=attr,["armMaster"]=armMaster,["suit"]=suit,["gap"]=-50})
FormationTipUtil:showFcTip()sendNotification(g.noteConst_TM.HERO_TRANSFER_ARMING_OK,{arm})end
function sendSetPartnerRequest(self,pos,hid)if(hid==0 and g.mainData_TM.herosData:isNumMax())then g.alertSuspend:showAlert(lang("formation_11"))
return end local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then if(g.mainData_TM.heroFormationData:isformationHaveHtid(heroInfo["record"]["prototype"]))then
local text=string.format(lang("formation_8"),heroInfo.record["name"])g.alertSuspend:showAlert(text)return
end end g.network:sendMsg(g.netConst_TM.CS_FORMATION_SET_PARTNER,
function(ret,args)self:onSetPartnerResponse(ret,args,pos,hid)end,{pos,hid})end
function onSetPartnerResponse(self,ret,args)if(ret==true)then g.mainData_TM.herosData:clearNewHeroInfo(args[2])
local _,attr_before=AttrCalculateUtil:getTotalFc()local union_list=g.mainData_TM.heroFormationData:setPartner2Position(args[1],args[2])
local _,attr_after=AttrCalculateUtil:getTotalFc()local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=attr,["union"]=union_list,["gap"]=-50})sendNotification(g.noteConst_TM.FORMATION_PARTNER_ON_OK,args)
if g.mainData and g.mainData.jointSkillData then g.mainData.jointSkillData:updateJointSkillState()end
FormationTipUtil:showFcTip()end end
function sendSetPartnersDown(self)local partner_num=g.mainData_TM.heroFormationData:getPartnerNum()local have_num=g.mainData_TM.herosData:getNum()
local max_num=g.mainData_TM.herosData:getMaxNum()if partner_num<=0 then return end if have_num+partner_num>=max_num then
g.alertSuspend:showAlert(lang("formation_11"))return end g.network:sendMsg(g.netConst_TM.CS_FORMATION_REMOVE_ALL_PARTNERS,
function(ret,args)self:successSetPartnersDown(ret)end,{})end
function successSetPartnersDown(self,ret)if(ret==true)then local _,attr_before=AttrCalculateUtil:getTotalFc()
local union_list=g.mainData_TM.heroFormationData:clearAllPareters()local _,attr_after=AttrCalculateUtil:getTotalFc()
local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})g.tipsManager:showAttributeChangeTips({["attr"]=attr,["union"]=union_list,["gap"]=-50})
sendNotification(g.noteConst_TM.FORMATION_PARTNERS_DOWN)if g.mainData and g.mainData.jointSkillData then g.mainData.jointSkillData:updateJointSkillState()end
FormationTipUtil:showFcTip()end end
function sendOpenPartner(self,pos,callback)local openLevel=g.mainData_TM.userdata.hero_partner_map[pos]if(g.mainData_TM.userdata.level<openLevel)then
g.alertSuspend:showAlert(lang("formation_12"))return end local gold=g.mainData_TM.userdata.hero_partner_gold[pos]
local enough=g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,gold,true)if(not enough)then
return end g.network:sendMsg("tmFormation.openPartner",
function(ret,args)self:onOpenPartner(ret,args,pos,gold,callback)end,{pos})end
function onOpenPartner(self,ret,args,pos,gold,callback)if(ret=="ok")then g.spendManager_TM:spendByInfo(g.priceTypeConst.GOLD,gold)
g.mainData_TM.heroFormationData.partner[pos]=0 if(callback)then callback()end sendNotification(g.noteConst_TM.OPEN_PARTNER_OK)
end end function sendSetBuddyRequest(self,pos,hid)if(hid==0 and g.mainData_TM.herosData:isNumMax())then g.alertSuspend:showAlert(lang("formation_11"))
return end local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)local oldHeroInfo=g.mainData_TM.heroFormationData:getBuddyHeroInfo(pos)
if(heroInfo and not(oldHeroInfo and heroInfo["record"]["prototype"]==oldHeroInfo["record"]["prototype"]))then
if(g.mainData_TM.heroFormationData:isformationHaveHtid(heroInfo["record"]["prototype"]))then local text=string.format(lang("formation_8"),heroInfo.record["name"])
g.alertSuspend:showAlert(text)return end end g.network:sendMsg("tmFormation.setBuddy",
function(ret,args)self:onSetBuddyResponse(ret,args,pos,hid)end,{pos,hid})end
function onSetBuddyResponse(self,ret,args,pos,hid)if(ret==true)then g.mainData_TM.herosData:clearNewHeroInfo(args[2])
local _,attr_before=AttrCalculateUtil:getTotalFc()local union_list=g.mainData_TM.heroFormationData:setBuddy2Position(args[1],args[2])
local _,attr_after=AttrCalculateUtil:getTotalFc()local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=attr,["union"]=union_list,["gap"]=-50})sendNotification(g.noteConst_TM.FORMATION_BUDDY_ON_OK,args)
if g.mainData and g.mainData.jointSkillData then g.mainData.jointSkillData:updateJointSkillState()end
FormationTipUtil:showFcTip()end end
function checkCanOpenBuddy(self,pos,noAlert)local record=g.databaseManager.buddyReader:getRowById(pos)
local openLevel=record["open_level"]if(g.mainData_TM.userdata.level<openLevel)then if not noAlert then g.alertSuspend:showAlert(lang("formation_12"))
end return false end local open_cost=record["open_cost"]for _,info in ipairs(open_cost)do local type,id,num=info[1],info[2],info[3]
if(type==g.priceTypeConst.ITEM)then local enough=g.spendManager_TM:checkItemIsEnoughByInfo(id,num,not noAlert)
if(not enough)then return false end else local enough=g.spendManager_TM:checkIsEnoughByInfo(type,num,not noAlert)
if(not enough)then return false end end end return true end
function sendOpenBuddy(self,pos,callback)local b=self:checkCanOpenBuddy(pos)if(b==false)then return end g.network:sendMsg("tmFormation.openBuddy",
function(ret,args)self:onOpenBuddy(ret,args,pos,callback)end,{pos})end
function onOpenBuddy(self,ret,args,pos,callback)if(ret=="ok")then local record=g.databaseManager.buddyReader:getRowById(pos)
local open_cost=record["open_cost"]for _,info in ipairs(open_cost)do local type,id,num=info[1],info[2],info[3]
if(type~=g.priceTypeConst.ITEM)then g.spendManager_TM:spendByInfo(type,num)end end g.mainData_TM.heroFormationData.buddy[pos]=0
if(callback)then callback()end sendNotification(g.noteConst_TM.OPEN_BUDDY_OK)end end
function buddyUpgrade(self,pos,callback)g.network:sendMsg("tmFormation.buddyLvUp",
function(ret,args)self:onBuddyUpgrade(ret,args,pos,callback)end,{pos})end
function onBuddyUpgrade(self,ret,args,pos,callback)if(ret=="ok")then local level=g.mainData_TM.heroFormationData:getBuddyLevel(pos)
local _,attr_before=AttrCalculateUtil:getTotalFc()g.mainData_TM.heroFormationData:setBuddyLevel(pos,level+1)
local _,attr_after=AttrCalculateUtil:getTotalFc()local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=attr,["gap"]=-50})FormationTipUtil:showFcTip()if(callback)then
callback()end end end function sendFormationBookLevelUp(self,id,add_level,callback)if(not self:isFormationBookOpen(id,true))then
return end local record=g.databaseManager.formationBookReader:getRowById(id)local level=g.mainData_TM.heroFormationData.formationBookInfo:getLevel(id)
if(level>=record["max_level"])then g.alertSuspend:showAlert(lang("translate_1250"))return end local record_lv=g.databaseManager.formationBookLvUpReader:getRowById(record["level_cost_ID"])
for index,item_id in ipairs(record_lv["item_id"])do local cost=0 for i=level+1,level+add_level do cost=cost+record_lv["en_lv_"..i][index]
end local enough=g.spendManager_TM:checkItemIsEnoughByInfo(item_id,cost)if(not enough)then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})
return end end g.network:sendMsg("tmFormationBook.levelUp",
function(ret,args)self:onFormationBookLevelUp(ret,args,id,add_level,callback)end,{id,add_level})end
function onFormationBookLevelUp(self,ret,args,id,add_level,callback)if(ret=="ok")then g.mainData_TM.heroFormationData.formationBookInfo:setLevelup(id,add_level)
if(callback)then callback()end FormationTipUtil:showFcTip()end end
function sendUseFormationBook(self,id,callback)if(not self:isFormationBookOpen(id,true))then return end g.network:sendMsg("tmFormationBook.useFormationBook",
function(ret,args)self:onUseFormationBook(ret,args,id,callback)end,{id})end
function onUseFormationBook(self,ret,args,id,callback)if(ret=="ok")then g.mainData_TM.heroFormationData.formationBookInfo:setCurUseId(id)
if(callback)then callback()end FormationTipUtil:showFcTip()end end
function sendFormationBookReset(self,id,callback)if(not self:isFormationBookOpen(id,true))then return end
g.network:sendMsg("tmFormationBook.reset",
function(ret,args)self:onFormationBookReset(ret,args,id,callback)end,{id})end
function onFormationBookReset(self,ret,args,id,callback)if(ret=="ok")then g.mainData_TM.heroFormationData.formationBookInfo:resetLevel(id)
local cost=g.mainData_TM.userdata.currentConfig["formationBook_reset_cost"][1]g.spendManager_TM:spendByInfo(cost[1],cost[3])
if(callback)then callback()end FormationTipUtil:showFcTip()end end
function isFormationBookOpen(self,id,showAlert)local b=g.mainData_TM.heroFormationData.formationBookInfo:isIdOpen(id)
if(showAlert and not b)then g.alertSuspend:showAlert(lang("translate_2057"))end return b end
function getGuideName(self)return"FormationProxy"end
function guideProcess(self,guideDto)self._guideDto=guideDto g.guideManager:nextStep(guideDto)end
function guideClear(self)if self._guideDto then self._guideDto=nil g.guideManager:unregister(self)end end
function buddyReset(self,info,callback)local pos=info.id g.network:sendMsg("tmFormation.rebornBuddy",
function(ret,args)self:onBuddyReset(ret,args,pos,callback,info)end,{pos})end
function onBuddyReset(self,ret,args,pos,callback,info)if(ret=="ok")then local level=g.mainData_TM.heroFormationData:getBuddyLevel(pos)
local _,attr_before=AttrCalculateUtil:getTotalFc()g.mainData_TM.heroFormationData:setBuddyLevel(pos,0)
local _,attr_after=AttrCalculateUtil:getTotalFc()local attr=AttrCalculateUtil:getAttrMapDis(attr_before,attr_after,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=attr,["gap"]=-50})FormationTipUtil:showFcTip()g.costManager_TM:spend(info.reset_cost[1])
if(callback)then callback()end end end
end end,true)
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
