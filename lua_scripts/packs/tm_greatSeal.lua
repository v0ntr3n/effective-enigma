local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/greatSeal/GreatSealEquipPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
DragManager=require("game.manager.DragManager")
GreatSealProxy=_RT"greatSeal.GreatSealProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GreatSealDragSlot=_RT"greatSeal.component.GreatSealDragSlot"
GreatSealDragSlotItem=_RT"greatSeal.component.GreatSealDragSlotItem"
GreatSealBagCell=_RT"greatSeal.component.GreatSealBagCell"
GreatSealSlotItem=_RT"greatSeal.component.GreatSealSlotItem"
_B(_M,"dispose",7281,"ctor",7877,"run",4506,"addNoter",2,"removeNoter",2,"addBindable",2,"removeBindable",2,"resetItem",1517,"selectedTabIndex",593,"initLayout",8062,"_clearTimer",3075)
_BT(_M,"_onTimerHandler",6909)
_B(_M,"resetRewardList",6481,"resetPage",174)
_BT(_M,"resetBagList",6071)
_B(_M,"resetSlot",7603,"refreshPagePanel",2027,"refreshSlot",2110,"clearDragSlot",5043)
function _addSlotEventFunc(a,b)
local function c(c,d)
if d==TOUCH_EVENT_BEGAN then
a.slotTip=false
if not b.data and not a.slotTip then
a.slotTip=true
return
end
a.fix=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))
local e=a:creatDragTemp(b.data)
DragManager:ins():setSourceUI(b)
DragManager:ins():addItem(e)
DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
elseif d==TOUCH_EVENT_ENDED then
a:showAttrTips(b.data,b:convertToWorldSpace(ccp(0,0)))
if a.slotTip then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
elseif d==TOUCH_EVENT_MOVED then
if a.slotTip then return end
local f=c:getParent()
local g=tolua.cast(c:getTouchMovePos(),"CCPoint")
local h=ccp(g.x-a.fix.x,g.y-a.fix.y)
DragManager:ins():moveItem(h)
DragManager:ins():checkTouchOverSlot()
elseif d==TOUCH_EVENT_CANCELED then
if a.slotTip then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
end
end
b.panel_touch:addTouchEventListener(c)
end
_B(_M,"creatDragSlot",5408,"removeSlot",4177,"bagCellTouchCallBack",8242,"creatDragTemp",3628,"showAttrTips",2)
_BT(_M,"recvReward",5963)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_state"]=function()g.moduleManager.open(g.panelNameConst_TM.introductionPanel,173)end
b["CheckBox_tips_btn"]=function()
a.proxy.isHideEquip=not a.proxy.isHideEquip
a:resetBagList()
end
return b
end
_B(_M,"createTabSound",4370,"addArmature",3750)
_BT(_M,"getName",414) end)
_R("game/game_TM/modules_TM/greatSeal/GreatSealItem",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)isActivate=nil reinforce_exp=nil reinforce_level=nil
progress_level=nil attrMap=nil gift_attrMap=nil attr_show_map=nil formationPos=nil
function ctor(self,...)super.ctor(self,...)self.isActivate=false self.attrMap={}self.attrAllMap={}end
function initGiftMap1(self)self.giftMap_progress1={}end
function initGiftMap2(self)self.giftMap_progress2={}for _,info in ipairs(self["dbItem"]["greatSeal_gift_des"])do
local level,id=info[1],info[2]self.giftMap_progress2[level]=id end end
function setDBItem(self,data)self.dbItem=data self.reinforce_exp=0 self.reinforce_level=1 self.progress_level=0
self:initGiftMap1()self:initGiftMap2()self:_calculateAttr()end
function setActivate(self,bool)self.isActivate=bool self:_setCalculateFlag()end
function setData(self,data)self.isActivate=true self.reinforce_exp=data["exp"]self.reinforce_level=data["level"]
self.progress_level=data["star"]if data["pos"]and data["pos"]>0 then self:bindFormationPos(data["pos"])
end self:_calculateAttr()end function bindFormationPos(self,pos)if(self.formationPos~=nil)then Logger.showFatal("bindFormationPos 装备还没有解绑")
return end self.formationPos=pos end
function unbindFormationPos(self)if(self.formationPos==nil)then Logger.showFatal("unFormationPos 帅印还没有上阵")
return end self.formationPos=nil end
function getHeroInfo(self)return nil end
function getReinforceExp(self)local level=self.reinforce_level local currentLv_total_exp=g.databaseManager_TM.levelUpExpReader:getNextLevelNeedExpById(self["dbItem"]["greatSeal_levelUp_id"],level)
local currentLv_exp=self.reinforce_exp-g.databaseManager_TM.levelUpExpReader:getTotalExpByIdAndLevel(self["dbItem"]["greatSeal_levelUp_id"],level)
return level,currentLv_exp,currentLv_total_exp end
function getReinforceMax(self)return self["dbItem"]["level_limit"]end
function isReinforceLimit(self)return self.reinforce_level>=self:getReinforceMax()end
function getLevelTotalExp(self,level)local currentLv_total_exp=g.databaseManager_TM.levelUpExpReader:getNextLevelNeedExpById(self["dbItem"]["greatSeal_levelUp_id"],level)
return currentLv_total_exp end
function getReinforceAdd(self,levelAdd)local temp={}for _,v in ipairs(self.dbItem["grow_ids"])do local key=v[1]
local value=v[2]local t={key,value*levelAdd}table.insert(temp,t)end return temp end
function setReinforceLevel(self,level,exp)self.reinforce_level=level or 0 self.reinforce_exp=exp or 0
self:_calculateAttr()self:_setCalculateFlag()end
function getProgressMax(self)return self.dbItem["progress_level_limit"]end
function setProgressLevel(self,level)self.progress_level=level or 0 self:_calculateAttr()self:_setCalculateFlag()
end function getProgressAdd(self,levelAdd)levelAdd=levelAdd or 1 local temp={}for _,v in ipairs(self.dbItem["progress_add"])do
local key=v[1]local value=v[2]*levelAdd temp[key]=value end return temp end
function getNextProgressGift(self,progress_level)for _,info in ipairs(self:getAllGiftData())do if(info.level>progress_level)then
return info end end end function getGiftData(self)local _data={}return _data end
function getGiftData2(self)local _data={}for level,gift_id in pairs(self.giftMap_progress2)do table.insert(_data,{type=1,gift_id=gift_id,level=level})
end return _data end function getCurrentSkill(self)for _,skill_info in ipairs(self:getSkillData())do if self.progress_level>=skill_info.require_level then
return g.databaseManager.skillReader:getRowById(skill_info.gift_id)end end end
function getSkillData(self)local _data={}for index,info in ipairs(self.dbItem["greatSeal_skill"])do local require_level,id=info[1],info[2]
local skill_level=1 table.insert(_data,{type=2,gift_id=id,require_level=require_level,skill_level=skill_level})
end return _data end function getAllGiftData(self)local _data={}for level,gift_id in pairs(self.giftMap_progress1)do
table.insert(_data,{type=1,gift_id=gift_id,level=level})end for level,gift_id in pairs(self.giftMap_progress2)do
table.insert(_data,{type=1,gift_id=gift_id,level=level})end for _,info in ipairs(self.dbItem["greatSeal_skill"])do
local level,id=info[1],info[2]table.insert(_data,{type=2,gift_id=id,level=level})end table.sort(_data,function(target1,target2)
if target1 .level~=target2 .level then return target1 .level<target2 .level end end)return _data end
function _calculateAttr(self)self.attrMap={}self.attrAllMap={}self.attrMapShow={}local all={}for _,v in ipairs({{109},{111},{114},{115}})do
local key=v[1]local t={key,self:_calculateAttrBase(key,self.reinforce_level,self.progress_level)}table.insert(self.attrMap,t)
all[key]=(all[key]or 0)+t[2]end self.attrMapShow=g.attrUtil:getAttrList(all)table.sort(self.attrMapShow,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)end)self:_calculateGiftAttr()end
function _calculateAttrBase(self,key,reinforce_level,progress_level)local base=self.dbItem["attrBaseMap"][key]or 0
local grow=self.dbItem["attrGrowMap"][key]or 0 local grow_star=self.dbItem["attrProgressAddMap"][key]or 0
local value=(base+(reinforce_level-1)*grow+progress_level*grow_star)return value end
function _calculateGiftAttr(self)self.gift_attrMap={}for _,v in ipairs(self.dbItem["greatSeal_gift"])do
local level,id=v[1],v[2]if(self.progress_level==level)then local gift=g.databaseManager_TM.herogiftReader:getRowById(id)
g.attrUtil:addAttrs(self.gift_attrMap,gift["attri_ids"])end end end
function _setCalculateFlag(self)g.mainData_TM.greatSealData:setCalculateFlag()end
function _calculateShowAttr(self)self.attr_show_map={}local key_index_map={}for index,t in ipairs(self.attrMap)do
local k,v=t[1],t[2]self.attr_show_map[index]={k,v}key_index_map[k]=index end for k,v in pairs(self.gift_attrMap)do
local index=key_index_map[k]if(index)then local t=self.attr_show_map[index]t[2]=t[2]+v else table.insert(self.attr_show_map,{k,v})
key_index_map[k]=#self.attr_show_map end end end
function getStarRecord(self,level)local id=self.dbItem and self.dbItem.bingshu_data_id and self.dbItem.bingshu_data_id[level]
if id then local reader=(g.databaseManager_TM and g.databaseManager_TM.greatSealDataReader)or(g.databaseManager and g.databaseManager.greatSealDataReader)
if reader then return reader:getRowById(id)end end return nil end
function isCanProgressUp(self,isShowAlert)if(self.progress_level>=self:getProgressMax())then if(isShowAlert)then g.alertSuspend:showAlert(lang("translate_748"))end
return false end local nextLv=self.progress_level+1 local record=self.dbItem if record.progress_need_lv[nextLv]and self.reinforce_level<record.progress_need_lv[nextLv]then
if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_10"))end return false end if record["greatSeal_progress_cost"][nextLv]>g.mainData_TM.userdata.copper then
if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_11"))end return false end local cost=self.dbItem.progress_item_cost[nextLv]
local costNum=self.dbItem.progress_item_cost_number[nextLv]for k,v in ipairs(cost)do local id,num=v,costNum[k]
if num>g.mainData_TM.bagData:getNumByTempId(id)then if(isShowAlert)then g.alertSuspend:showAlert(lang("translate_749"))end
return false end end return true end
function checkCanActivate(self)local need_id=self.dbItem.fragment_id[1][1]local need_num=self.dbItem.fragment_id[1][2]
local has_num=g.mainData_TM.bagData:getNumByTempId(need_id)return has_num>=need_num end
function checkReinforceRedPoint(self)if self.isActivate then if self:isGreatSealCanLevelUpStatus()then
return true end if self:isCanProgressUp()then return true end return false else return false end end
function checkRedPoint(self)if self.isActivate then if self:isGreatSealCanLevelUpStatus()then return true
end if self:isCanProgressUp()then return true end return false else return self:checkCanActivate()end end
function reborn(self)self.reinforce_exp=0 self.reinforce_level=1 self.progress_level=0 self:_calculateAttr()
self:_setCalculateFlag()end function isGreatSealCanLevelUpStatus(self)local level,currentLv_exp,currentLv_total_exp=self:getReinforceExp()
if(level>=self:getReinforceMax())then return false end local bNoItem=true local exp_need=currentLv_total_exp-currentLv_exp
local exp_have=0 for i=1,#self.dbItem.goup_item do local id=self.dbItem.goup_item[i]local num=g.mainData_TM.bagData:getNumByTempId(id)
local record=g.itemFactory_TM:getRecord(id)exp_have=exp_have+record["enhance_provide_exp"]*num end if(exp_need<=exp_have)then
return true end return false end
function isGreatSealCanLevelUp(self)local level,currentLv_exp,currentLv_total_exp=self:getReinforceExp()
if(level>=self:getReinforceMax())then return false,"level_limit"end local bNoItem=true local exp_need=currentLv_total_exp-currentLv_exp
local exp_have=0 for i=1,#self.dbItem.goup_item do local id=self.dbItem.goup_item[i]local num=g.mainData_TM.bagData:getNumByTempId(id)
local record=g.itemFactory_TM:getRecord(id)exp_have=exp_have+record["enhance_provide_exp"]*num end if(1>exp_have)then
if bNoItem then return false,"no_item"else return true end end return true end
end end,true)
_R("game/game_TM/modules_TM/greatSeal/GreatSealPanel",function(...) module(...,_SU"BasePanel",_PS)GreatSealProxy=_RT"greatSeal.GreatSealProxy"GreatSealInfoUIAdapter=_RT"greatSeal.component.GreatSealInfoUIAdapter"GreatSealStrengthUIAdapter=_RT"greatSeal.component.GreatSealStrengthUIAdapter"GreatSealAdvanceUIAdapter=_RT"greatSeal.component.GreatSealAdvanceUIAdapter"GreatSealGuideUIAdapter=_RT"greatSeal.component.GreatSealGuideUIAdapter"GreatSealIconEffect=_RT"greatSeal.component.GreatSealIconEffect"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"FormationTipUtil=_RT"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"FormationUtil=_RT"heroFormation.FormationUtil"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"GreatSealLeftCell=_RT"greatSeal.component.GreatSealLeftCell"TYPE_DEFAULT=0 TYPE_FORMATION=1 PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4 page=nil currentAdapterClass=nil adapterInsMap=nil adapterMap={}adapterMap[PAGE_INFO]=GreatSealInfoUIAdapter adapterMap[PAGE_STRENGTH]=GreatSealStrengthUIAdapter adapterMap[PAGE_ADVANCE]=GreatSealAdvanceUIAdapter adapterMap[PAGE_GUIDE]=GreatSealGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER}
_B(_M,"clear",7324,"ctor",6653)
_BT(_M,"dataReady",5843)
_B(_M,"addResourceUI",4511)
_BT(_M,"addNoter",5545,"removeNoter",4610)
_B(_M,"initLayout",8196,"initQuickUI",5025,"createTabSound",6681)
function createEventTable(a)local b={}b.Button_exit=function()a:close()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end b.Button_awake=function()a:composeHandler()end b.Button_chongsheng=function()a:reborn()end b.Button_list=function()a.quickUIIsShow=not a.quickUIIsShow a.quickUI:setVisible(a.quickUIIsShow)end b.Button_equip=function()g.moduleManager.open(g.panelNameConst_TM.greatSealEquipPanel)end b.Button_fragment=function()g.moduleManager.open(g.panelNameConst_TM.bagGreatSealPanel)end b.Button_explain=function()g.moduleManager.open(g.panelNameConst_TM.introductionPanel,172)end return b end
_B(_M,"setItem",3044)
_BT(_M,"updateCompose",7325)
_B(_M,"update_name",6638,"_addGreatSealBg",7814,"setPage",2913,"initTabButtons",8172,"_tabBtnsHandler",3099,"setButtonColor",5772,"setTabBtnListVisible",6267,"showUIAdapter",5010,"getUIAdapter",6528,"bagUpdate",828)
_BT(_M,"updateRedPoint",7101)
_B(_M,"updateQuick",3431)
_BT(_M,"reborn",8029)
_B(_M,"closeHandler",1210,"initQueue",3950,"selectItem",5160,"composeHandler",3661,"leftHandler",3823,"rightHandler",3822,"touchChangeGreatSeal",6676,"onLevelUp",2785,"playLvUpEffect",774,"updateGreatSealAdvanceView",191)
_BT(_M,"getName",415)
if not _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_greatSeal_GreatSealPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_greatSeal_GreatSealPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes"common/shuaiyinTX_anniu_hecheng"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes"common/shuaiyinTX_anniu_hecheng"end end end)
_R("game/game_TM/modules_TM/greatSeal/GreatSealProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.greatSealData}end
function reinforceGreatSeal(a,b,c,d)
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_LEVEL_UP,function(c,e)
a:onReinforceGreatSeal(c,e,b,d)
end,{b.dbItem.id,c})
end
_BT(_M,"onReinforceGreatSeal",6178)
function progressGreatSeal(a,b,c,d)
local e=function(e,f)
a:onProgressGreatSeal(e,f,b,c,d)
end
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_UPGRADE,e,{b.dbItem.id})
end
_BT(_M,"onProgressGreatSeal",6512)
function sendAddGreatSeal(a,b,c,d)
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_EQUIP,
function(e,f)
a:onAddGreatSeal(e,f,b,c)
if d then d()end
end,
{c.dbItem["id"],b})
end
_BT(_M,"onAddGreatSeal",5832)
function sendTransferGreatSeal(a,b,c,d)
if b==c then
return
end
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_TRANSFER,
function(e,f)
a:onTransferGreatSeal(e,f,b,c)
if d then d()end
end,
{b,c})
end
_BT(_M,"onTransferGreatSeal",5982)
function sendRemoveGreatSeal(a,b,c)
local d=b["formationPos"]
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_UNLOAD,
function(d,e)
a:onRemoveGreatSeal(d,b)
if c then c()end
end,
{d})
end
_BT(_M,"onRemoveGreatSeal",4232)
function getGreatSealIconData(a,b)
local c=g.databaseManager_TM.greatSealInfoReader:getAllIds()
if b then
local d={}
for e,f in ipairs(c)do
for h,i in ipairs(b)do
local j=g.mainData_TM.greatSealData:getGreatSeals()[f]
if j.dbItem.quality==i then
table.insert(d,f)
end
end
end
a:sort(d)
return d
else
return c
end
end
_BT(_M,"getGreatSealDataById",1366)
_B(_M,"sort",7332)
function activate(a,b,c)
if g.mainData_TM.bagData:getNumByTempId(b.dbItem.fragment_id[1][1])<b.dbItem.fragment_id[1][2]then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_COMPOSE,function(d,e)
a:onActivate(d,e,c,b)
end,{b.dbItem.id})
end
_B(_M,"onActivate",4969,"getRebornReward",7960,"getGreatSealExpReward",6255)
_BT(_M,"getGreatSealExpGoods",6256)
_B(_M,"combineMap",4814)
function reborn(a,b,c,d)
g.network:sendMsg(g.netConst_TM.CS_GREATSEAL_REBORN,function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
_BT(_M,"onReborn",7060)
function getGreatSealIconData(a,b)
local c=g.databaseManager_TM.greatSealInfoReader:getAllIds()
return c
end end)
_R("game/game_TM/modules_TM/greatSeal/component/GreatSealAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"GreatSealProxy=_RT"greatSeal.GreatSealProxy"GreatSealAdvanceSlot=_RT"greatSeal.component.GreatSealAdvanceSlot"GreatSealAdvanceAttrs=_RT"greatSeal.component.GreatSealAdvanceAttrs"
_B(_M,"dispose",4433,"ctor",2199)
_BT(_M,"regNote",1430,"removeNote",841)
_B(_M,"initLayout",8297,"initSlot",5555,"createEventTable",5061,"createTabSound",3221)
_BT(_M,"onTouchSlot1",2928,"onTouchSlot2",2929,"onButtonProgress",7079)
_B(_M,"clearCellAttrs",4323,"createCellAttrs",6880,"setItem",1243,"update",1243,"updateCopper",5463,"updateValue",5414)
function updateValue_normal(a)a.lb_full:setVisible(a.isProgressMax)a.bt_progress:setVisible(not a.isProgressMax)a.lb_cost:setVisible(not a.isProgressMax)a.img_silver:setVisible(not a.isProgressMax)local b=a.item.progress_level+1 if b>=a.item:getProgressMax()then b=a.item:getProgressMax()end local c=a.item.progress_level+1 a.item_id_1,a.item_id_2=a.record.progress_item_cost[c][1],a.record.progress_item_cost[c][2]local d,e=a.record.progress_item_cost_number[c][1],a.record.progress_item_cost_number[c][2]a.slot_1:addContent(a.item_id_1)a.slot_1 ._ui:setVisible(true)a.lb_num1:setVisible(true)a.lb_name1:setText(g.priceIconFactory_TM:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory_TM:getPriceQualityByTypeAndID(4,a.item_id_1))))local f=g.mainData_TM.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",f,d))local h=f<d a.slot_1:setIconOpacity(h)if h then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if e>0 then a.slot_2 ._ui:setVisible(true)a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory_TM:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory_TM:getPriceQualityByTypeAndID(4,a.item_id_2))))local i=g.mainData_TM.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",i,e))local j=i<e a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(j)a.slot_2 ._ui:setVisible(true)if j then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_num2:setVisible(false)end a.star1:setStarNum(a.item.progress_level)a.star2:setStarNum(b)a:updateCopper(a.record.greatSeal_progress_cost[c]or 0)a.img_point:setVisible(true)local k=a.item:getProgressAdd(1)for l=1,#a.item.dbItem.base_ids do local m=a.cell_attrs["cell"..l].lb_attrName local n=a.cell_attrs["cell"..l].lb_attr local o=a.cell_attrs["cell"..l].lb_attrAfter local p=a.cell_attrs["cell"..l].img_point o:setVisible(true)p:setVisible(true)local q=a.item.attrMap[l]local r=k[q[1]]if q then local s=g.databaseManager.affixReader:getName(q[1])local t=q[2]+r m:setText(lang"translate_1060"..s)n:setText(q[2]or 0)o:setText(t or 0)else m:setText" "n:setText" "o:setText" "p:setVisible(false)end end if a.item.reinforce_level>=a.item.dbItem.progress_need_lv[a.item.progress_level+1]then a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))a.lb_require:setText""else a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))a.lb_require:setText(string.format(lang"pet_4",a.item.dbItem.progress_need_lv[a.item.progress_level+1]))end end
_BT(_M,"updateValue_max",8262)
_BT(_M,"onBagChange",8376)
function updateGift(a)if a.label_giftName==nil then a.label_giftName=Label:create()a.label_giftName:setFontSize(22)a.label_giftName:setAnchorPoint(ccp(0,0))a.label_giftName:setPosition(ccp(75,-12))a.img_gift2:addChild(a.label_giftName)end local b local c local d if a.isProgressMax then b=a.item.progress_level c=a.item:getNextProgressGift(a.item.progress_level-1)d=a.item.giftMap_progress2[a.item.progress_level]else b=a.item.progress_level+1 c=a.item:getNextProgressGift(a.item.progress_level)d=a.item.giftMap_progress2[a.item.progress_level+1]end d=d and{type=1,gift_id=d}local e=""local f=""if c then local h if c.type==1 then h=g.databaseManager_TM.herogiftReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.lb_herogift:setText(h.des)a.label_giftName:setText(h.name)else h=g.databaseManager.skillReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.lb_herogift:setText(h.short_des)end a.panel_herogift:setVisible(true)f=string.format(lang"translate_2104",h.name,b)a.label_giftName:setText""a.lb_skill_name:setText(h.name)a.lb_unlock_des:setText(string.format(lang"translate_4542",b))a.listViewSkill:removeAllItems()local i=g.baseJsonUI:new"UI_greatSeal_progress_skill_cell"i:getUIByName"Label_des":setText(h.desc)a.listViewSkill:pushBackCustomItem(i)else a.panel_herogift:setVisible(false)end if d then if d.type==1 then tb=g.databaseManager_TM.herogiftReader:getRowById(d.gift_id)a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.lb_herogift:setText(tb.des)a.label_giftName:setText(tb.name)else tb=g.databaseManager.skillReader:getRowById(d.gift_id)a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.lb_herogift:setText(tb.short_des)end a.panel_herogift:setVisible(true)a.label_giftName:setText(tb.name)else a.panel_herogift:setVisible(false)a.label_giftName:setText" "end end end)
_R("game/game_TM/modules_TM/greatSeal/component/GreatSealLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png"
}
_data=nil
_B(_M,"ctor",7377,"createTabEvent",2659,"createTabSound",1990)
_BT(_M,"setData",4028)
_B(_M,"setStatus",7503,"checkRedPoint",651)
_BT(_M,"setSelected",2343)
_B(_M,"cancelSelected",611,"dispose",954) end)
_R("game/game_TM/modules_TM/greatSeal/component/GreatSealSlotItem",function(...) module(...,_SU"BaseUI",_PS)
GreatSealDragSlotItem=_RT"greatSeal.component.GreatSealDragSlotItem"
UIEffectUtil=_RU"UIEffectUtil"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"getName",35,"ctor",2721)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_slot_cell")
a:addChild(a.panel)
a.panel_touch=a.panel:getUIByName("Panel_touch")
a.image_frame=a.panel:getUIByName("Image_slot")
a.image_frame1=a.panel:getUIByName("Image_slot1")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.Image_add=a.panel:getUIByName("Image_add")
a.label_num=a.panel:getUIByName("Label_num")
a.panel_star=a.panel:getUIByName("Panel_star_lv")
a.star=PetAdvanceStarView:new()
a.star:regUI(a.panel_star,145,nil,-1,nil,30,30)
end
_B(_M,"setRefreshFun",585,"addItem",5000,"changeItem",698,"removeItem",2584,"_creatItem",2176,"runRefreshFun",1512)
_BT(_M,"setData",6904)
_B(_M,"removeArmature",2236,"addArmature",5153,"setIndex",2023)
function chackQualityByData(a,b,c)return true end
_B(_M,"dispose",984,"createInstance",239) end)
_R("game/game_TM/modules_TM/greatSeal/component/GreatSealStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)GreatSealProxy=_RT"greatSeal.GreatSealProxy"BaseItemIcon=_RT"heroFormation.component.HeroLvUpItemIcon"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"GreatSealStrengthAttrs=_RT"greatSeal.component.GreatSealStrengthAttrs"UIEffectUtil=require"ui.UIEffectUtil"
_B(_M,"dispose",4686,"ctor",4579,"dataReady",2362,"initLayout",8187)
_BT(_M,"initItem",7997)
_B(_M,"createEventTable",6755,"createTabSound",4181)
_BT(_M,"regNote",1430,"removeNote",841,"onBagChange",6518,"checkGreatSealLevelUpRequest",5821)
_B(_M,"playEffect",1859,"onButtonLvUp",6509,"onLvUp",7567)
_BT(_M,"onTouchSlot",4017)
_B(_M,"setItem",4505,"clearCellAttrs",4323,"createCellAttrs",6833,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221,"getProgressExpMap",3966) _BT(_M,"updateValue",8317)
if not _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_greatSeal_component_GreatSealStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_greatSeal_component_GreatSealStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/game_TM/modules_TM/greatSeal/component/attr/GreatSealItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4910,"setItem",3727,"setItem2",3840,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6131)
function _initGift(a,b)
b=b or 1
a._container:removeAllChildrenWithCleanup(true)
local c=a.gift_data
local d=-1
for e,f in ipairs(c)do
if a.progress_level>=f.level and a.progress_level>d then
d=f.level
end
end
local h=0
local i=85
local j=a:_getGiftNum()
if(j==0)then
local k=Label:create()
k:setColor(ccc3(0xec,0xd7,0xb7))
k:setFontSize(22)
k:setAnchorPoint(ccp(0.5,1))
a._container:addChild(k)
k:setText(lang("translate_4544"))
h=h+35
k:setPosition(ccp(185,h))
h=h+20
a.titlePanel:setPositionY(h)
local l=10
local m,n=a.panel:getSize().width,h+a.titlePanel:getSize().height
a:setSize(CCSize(m,n+l))
return
end
for o=j,1,-1 do
local p=c[o]
local q,r,s=p.level,p.gift_id,p.type
local t
if b==1 then
t=q==d and a.isActivate
else
t=q<=d and a.isActivate
end
local u,v=a:_getColor(t)
local w
if s==1 then
w=g.databaseManager_TM.herogiftReader:getRowById(r)
elseif s==2 then
w=g.databaseManager.skillReader:getRowById(r)
end
local x=a:_creatLabelName(v,w["name"])
a._container:addChild(x)
local y=w.des or w["short_des"]
local z=string.format("<tp=1,c=%s,fs=22,>%s@|",u,y)
if(q>d)then
z=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2106").."@|",q)..z
elseif q==0 and(not a.isActivate)then
z=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2107").."@|")..z
end
z="<>"..z
local A=a:_creatLabelDes(z)
a._container:addChild(A)
h=h+A:getTextHeight()+7
x:setPosition(ccp(15,h))
A:setPosition(ccp(i,h))
if(image_gift)then
image_gift:setPosition(ccp(-7,h+5))
end
end
h=h+3
a.titlePanel:setPositionY(h)
local B=10
a:setSize(CCSize(a.panel:getSize().width,h+a.titlePanel:getSize().height+B))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/game_TM/modules_TM/greatSeal/component/GreatSealAdvanceRankAttrItemCost",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)
function ctor(self)self:initLayout()end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_bingshu_check_cost")self:addChild(self.panel)
self:setSize(self.panel:getSize())for i=1,8 do self["_lblLevel"..i]=self.panel:getUIByName("Label_attr_name"..i)
self["_lblItemName"..i]=self.panel:getUIByName("Label_attr_before"..i)self["_lblNum"..i]=self.panel:getUIByName("Label_attr_after"..i)
end self._lblItemName9=self.panel:getUIByName("Label_attr_before9")self._lblNum9=self.panel:getUIByName("Label_attr_afte9")
end function setData(self,data)local size=self.panel:getSize()self.data=data self.rank=data.rank-1 self.item=data.item
local maxRank,maxLevel=self.item:getProgressMax()local reader=(g.databaseManager_TM and g.databaseManager_TM.greatSealDataReader)
or(g.databaseManager and g.databaseManager.greatSealDataReader)for i=1,maxLevel do local index=self.item.dbItem.bingshu_data_id[self.rank*maxLevel+i]
local record=(reader and index)and reader:getRowById(index)or nil local rank=self.rank if i==maxLevel then
rank=rank+1 end self["_lblLevel"..i]:setText(string.format(lang("translate_2663"),rank,i%maxLevel))if type(record)=="table"and type(record.cost1)=="table"and type(record.cost1[1])=="table"then
local itemCfg=g.itemFactory_TM and g.itemFactory_TM:getRecord(record.cost1[1][2])self["_lblItemName"..i]:setText(itemCfg and itemCfg.name or"")
self["_lblNum"..i]:setText("×"..tostring(record.cost1[1][3]or 0))else self["_lblItemName"..i]:setText("")
self["_lblNum"..i]:setText("")end end local cost2Id=self.item.dbItem.fragment_id[1][1]local cost2Num=self.item.dbItem.progress_item_cost_number[self.rank+1]
self["_lblItemName9"]:setText(g.itemFactory_TM:getRecord(cost2Id).name)self["_lblNum9"]:setText("×"..cost2Num)
end function createInstance(options)return Layout:create()end
end end,true)
