local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/greatSeal/GreatSealAdvanceOkPanel",function(...) module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
GreatSealIconEffect=_RM"greatSeal.component.GreatSealIconEffect"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
jinengjiesuoTX="common/jinengjiesuoTX"
_extraRes={jinengjiesuoTX}
_uiJson="UI_bingfu_UpgradeSucess"
_starMode="bingfu"
_attrCount=6
_rollCount=7
_fixedAction12Frames=260
_giftEffectMode="bingfu_gift"
_iconEffectKey="GreatSealIconEffect"
_disposeStarsInDispose=true
_B(_M,"parseArgs",2157)
function updateValue(a)a:_updateBingfuStyleValue(a.item.progress_level-1,"desc",false)end
function getName(a)return g.panelNameConst.greatSealAdvanceOkPanel end end)
_R("game/modules/greatSeal/GreatSealEquipPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
DragManager=require("game.manager.DragManager")
GreatSealProxy=_RM"greatSeal.GreatSealProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GreatSealDragSlot=_RM"greatSeal.component.GreatSealDragSlot"
GreatSealDragSlotItem=_RM"greatSeal.component.GreatSealDragSlotItem"
GreatSealBagCell=_RM"greatSeal.component.GreatSealBagCell"
GreatSealSlotItem=_RM"greatSeal.component.GreatSealSlotItem"
_B(_M,"dispose",7281,"ctor",7877,"run",4506,"addNoter",2,"removeNoter",2,"addBindable",2,"removeBindable",2,"resetItem",1517,"selectedTabIndex",593,"initLayout",8062,"_clearTimer",3075,"_onTimerHandler",6909,"resetRewardList",6481,"resetPage",174,"resetBagList",6071,"resetSlot",7603,"refreshPagePanel",2027,"refreshSlot",2110,"clearDragSlot",5043)
function _addSlotEventFunc(a,b)
local function c(c,d)
if d==TOUCH_EVENT_BEGAN then
a.slotTip=false
if not b.data and not a.slotTip then
g.moduleManager.open(g.panelNameConst.greatSealSlotTipPanel,{tolua.cast(c:getTouchStartPos(),"CCPoint"),b.index})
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
local h=tolua.cast(c:getTouchMovePos(),"CCPoint")
local i=ccp(h.x-a.fix.x,h.y-a.fix.y)
DragManager:ins():moveItem(i)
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
_B(_M,"creatDragSlot",5408,"removeSlot",4177,"bagCellTouchCallBack",8242,"creatDragTemp",3628,"showAttrTips",2,"recvReward",5963)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_state"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,170)end
b["CheckBox_tips_btn"]=function()
a.proxy.isHideEquip=not a.proxy.isHideEquip
a:resetBagList()
end
return b
end
_B(_M,"createTabSound",4370,"addArmature",3750,"getName",414) end)
_R("game/modules/greatSeal/GreatSealItem",function()return function(...)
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
function getReinforceExp(self)local level=self.reinforce_level local currentLv_total_exp=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(self["dbItem"]["greatSeal_levelUp_id"],level)
local currentLv_exp=self.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(self["dbItem"]["greatSeal_levelUp_id"],level)
return level,currentLv_exp,currentLv_total_exp end
function getReinforceMax(self)return self["dbItem"]["level_limit"]end
function isReinforceLimit(self)return self.reinforce_level>=self:getReinforceMax()end
function getLevelTotalExp(self,level)local currentLv_total_exp=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(self["dbItem"]["greatSeal_levelUp_id"],level)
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
local level,id=v[1],v[2]if(self.progress_level==level)then local gift=g.databaseManager.herogiftReader:getRowById(id)
g.attrUtil:addAttrs(self.gift_attrMap,gift["attri_ids"])end end end
function _setCalculateFlag(self)g.mainData.greatSealData:setCalculateFlag()end
function _calculateShowAttr(self)self.attr_show_map={}local key_index_map={}for index,t in ipairs(self.attrMap)do
local k,v=t[1],t[2]self.attr_show_map[index]={k,v}key_index_map[k]=index end for k,v in pairs(self.gift_attrMap)do
local index=key_index_map[k]if(index)then local t=self.attr_show_map[index]t[2]=t[2]+v else table.insert(self.attr_show_map,{k,v})
key_index_map[k]=#self.attr_show_map end end end
function getStarRecord(self,level)local id=self.dbItem and self.dbItem.bingshu_data_id and self.dbItem.bingshu_data_id[level]
if id then local reader=g.databaseManager and g.databaseManager.greatSealDataReader if reader then return reader:getRowById(id)
end end return nil end function isCanProgressUp(self,isShowAlert)if(self.progress_level>=self:getProgressMax())then
if(isShowAlert)then g.alertSuspend:showAlert(lang("translate_748"))end return false end local nextLv=self.progress_level+1
local record=self.dbItem if record.progress_need_lv[nextLv]and self.reinforce_level<record.progress_need_lv[nextLv]then
if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_10"))end return false end if record["greatSeal_progress_cost"][nextLv]>g.mainData.userdata.copper then
if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_11"))end return false end local cost=self.dbItem.progress_item_cost[nextLv]
local costNum=self.dbItem.progress_item_cost_number[nextLv]for k,v in ipairs(cost)do local id,num=v,costNum[k]
if num>g.mainData.bagData:getNumByTempId(id)then if(isShowAlert)then g.alertSuspend:showAlert(lang("translate_749"))end
return false end end return true end
function checkCanActivate(self)local need_id=self.dbItem.fragment_id[1][1]local need_num=self.dbItem.fragment_id[1][2]
local has_num=g.mainData.bagData:getNumByTempId(need_id)return has_num>=need_num end
function checkReinforceRedPoint(self)if self.isActivate then if self:isGreatSealCanLevelUpStatus()then
return true end if self:isCanProgressUp()then return true end return false else return false end end
function checkRedPoint(self)if self.isActivate then if self:isGreatSealCanLevelUpStatus()then return true
end if self:isCanProgressUp()then return true end return false else return self:checkCanActivate()end end
function reborn(self)self.reinforce_exp=0 self.reinforce_level=1 self.progress_level=0 self:_calculateAttr()
self:_setCalculateFlag()end function isGreatSealCanLevelUpStatus(self)local level,currentLv_exp,currentLv_total_exp=self:getReinforceExp()
if(level>=self:getReinforceMax())then return false end local bNoItem=true local exp_need=currentLv_total_exp-currentLv_exp
local exp_have=0 for i=1,#self.dbItem.goup_item do local id=self.dbItem.goup_item[i]local num=g.mainData.bagData:getNumByTempId(id)
local record=g.itemFactory:getRecord(id)exp_have=exp_have+record["enhance_provide_exp"]*num end if(exp_need<=exp_have)then
return true end return false end
function isGreatSealCanLevelUp(self)local level,currentLv_exp,currentLv_total_exp=self:getReinforceExp()
if(level>=self:getReinforceMax())then return false,"level_limit"end local bNoItem=true local exp_need=currentLv_total_exp-currentLv_exp
local exp_have=0 for i=1,#self.dbItem.goup_item do local id=self.dbItem.goup_item[i]local num=g.mainData.bagData:getNumByTempId(id)
local record=g.itemFactory:getRecord(id)exp_have=exp_have+record["enhance_provide_exp"]*num end if(1>exp_have)then
if bNoItem then return false,"no_item"else return true end end return true end
end end,true)
_R("game/modules/greatSeal/GreatSealMainPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
DragManager=require("game.manager.DragManager")
GreatSealProxy=_RM"greatSeal.GreatSealProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GreatSealDragSlot=_RM"greatSeal.component.GreatSealDragSlot"
GreatSealDragSlotItem=_RM"greatSeal.component.GreatSealDragSlotItem"
GreatSealBagCell=_RM"greatSeal.component.GreatSealBagCell"
GreatSealSlotItem=_RM"greatSeal.component.GreatSealSlotItem"
function dispose(a)
a:_clearTimer()
for b,c in pairs(a.qualityEffectList)do
g.assetManager:removeRes("common/"..c)
end
g.assetManager:removeRes("common/halidom_idle_slot_effect")
g.assetManager:removeRes("common/frame_9")
g.assetManager:removeRes("common/frame_10")
g.assetManager:removeRes("common/frame_11")
g.assetManager:removeRes("common/frame_12")
a.proxy=nil
a:removeSlot()
a:removeNoter()
a:removeBindable()
a.bag_listViewAdapter:dispose()
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a.proxy=GreatSealProxy:ins()
a.qualityEffectList={}
a.qualityEffectList[5]="bright_book_cheng"
a.qualityEffectList[6]="bright_book_hong"
a.qualityEffectList[7]="bright_book_jin"
a.qualityEffectList[8]="bright_book_anjin"
a.qualityEffectList[9]="bright_book_zijin"
a.qualityEffectList[10]="bright_book_caijin_down"
a.qualityEffectList[11]="bright_book_panjin"
a.qualityEffectList[12]="bright_book_liujin"
for c,d in pairs(a.qualityEffectList)do
g.assetManager:loadRes("common/"..d)
end
g.assetManager:loadRes("common/halidom_idle_slot_effect")
g.assetManager:loadRes("common/frame_9")
g.assetManager:loadRes("common/frame_10")
g.assetManager:loadRes("common/frame_11")
g.assetManager:loadRes("common/frame_12")
local e=1
a.proxy:checkDataAvialable(function()a:run(e)end)
end
_B(_M,"run",4506,"addNoter",2,"removeNoter",2,"addBindable",2,"removeBindable",2,"resetItem",1517,"selectedTabIndex",593)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_equip")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_bag_show=a.panel:getUIByName("ListView_bag_show")
a.checkBox_btn=a.panel:getUIByName("CheckBox_tips_btn")
a.panel_bag=a.panel:getUIByName("Panel_bag_touch")
a.panel_page=a.panel:getUIByName("Panel_page")
for b=1,6 do
a["panel_slot"..b]=a.panel:getUIByName("Panel_slot"..b)
end
a.bag_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.bag_listViewAdapter:regUI(a.ListView_bag_show,GreatSealBagCell,80,15,2,80,15)
a.bag_listViewAdapter:regCellTouchCallBack(function(b,c)a:bagCellTouchCallBack(b,c)end)
end
_B(_M,"_clearTimer",3075,"_onTimerHandler",6909,"resetRewardList",6481,"resetPage",174)
function resetBagList(a)
local b={}
for c,d in ipairs(g.mainData.greatSealData:getGreatSeals())do
if d.isActivate then
table.insert(b,d)
end
end
a.bag_listViewAdapter:resetData(b)
end
_B(_M,"resetSlot",7603,"refreshPagePanel",2027,"refreshSlot",2110,"clearDragSlot",5043,"_addSlotEventFunc",8255,"creatDragSlot",5408,"removeSlot",4177)
function bagCellTouchCallBack(a,b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
a.isTips=false
if b.data.formationPos and b.data.formationPos>0 then
a.isTips=true
g.alertSuspend:showAlert(lang("translate_4508"))
return
end
a.fix=b:convertToNodeSpace(tolua.cast(b:getTouchStartPos(),"CCPoint"))
local d=a:creatDragTemp(b.data)
DragManager:ins():setSourceUI(b)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(b:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a.bag_listViewAdapter:setTouchMovedEnabled(false)
elseif c==TOUCH_EVENT_ENDED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
elseif c==TOUCH_EVENT_MOVED then
if a.isTips then return end
local e=tolua.cast(b:getTouchMovePos(),"CCPoint")
local f=ccp(e.x-a.fix.x,e.y-a.fix.y)
DragManager:ins():moveItem(f)
DragManager:ins():checkTouchOverSlot()
elseif c==TOUCH_EVENT_CANCELED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
end
end
_B(_M,"creatDragTemp",3628,"showAttrTips",2,"recvReward",5963)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_state"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,162)end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_state"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"addArmature",3750)
function getName(a)return g.panelNameConst.greatSealMainPanel end end)
_R("game/modules/greatSeal/GreatSealPanel",function(...) module(...,_SU"BasePanel",_PS)GreatSealProxy=_RM"greatSeal.GreatSealProxy"GreatSealInfoUIAdapter=_RM"greatSeal.component.GreatSealInfoUIAdapter"GreatSealStrengthUIAdapter=_RM"greatSeal.component.GreatSealStrengthUIAdapter"GreatSealAdvanceUIAdapter=_RM"greatSeal.component.GreatSealAdvanceUIAdapter"GreatSealGuideUIAdapter=_RM"greatSeal.component.GreatSealGuideUIAdapter"GreatSealIconEffect=_RM"greatSeal.component.GreatSealIconEffect"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"FormationUtil=_RM"heroFormation.FormationUtil"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"GreatSealLeftCell=_RM"greatSeal.component.GreatSealLeftCell"TYPE_DEFAULT=0 TYPE_FORMATION=1 PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4 page=nil currentAdapterClass=nil adapterInsMap=nil adapterMap={}adapterMap[PAGE_INFO]=GreatSealInfoUIAdapter adapterMap[PAGE_STRENGTH]=GreatSealStrengthUIAdapter adapterMap[PAGE_ADVANCE]=GreatSealAdvanceUIAdapter adapterMap[PAGE_GUIDE]=GreatSealGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
_B(_M,"clear",7324,"ctor",6653,"dataReady",5843,"addResourceUI",4511,"addNoter",5545,"removeNoter",4610,"initLayout",8196,"initQuickUI",5025,"createTabSound",6681)
function createEventTable(a)local b={}b.Button_exit=function()a:close()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end b.Button_awake=function()a:composeHandler()end b.Button_chongsheng=function()a:reborn()end b.Button_list=function()a.quickUIIsShow=not a.quickUIIsShow a.quickUI:setVisible(a.quickUIIsShow)end b.Button_equip=function()g.moduleManager.open(g.panelNameConst.greatSealEquipPanel)end b.Button_fragment=function()g.moduleManager.open(g.panelNameConst.bagGreatSealPanel)end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,169)end return b end
_B(_M,"setItem",3044,"updateCompose",7325,"update_name",6638,"_addGreatSealBg",7814,"setPage",2913,"initTabButtons",8172,"_tabBtnsHandler",3099,"setButtonColor",5772,"setTabBtnListVisible",6267,"showUIAdapter",5010,"getUIAdapter",6528,"bagUpdate",828,"updateRedPoint",7101,"updateQuick",3431,"reborn",8029,"closeHandler",1210,"initQueue",3950,"selectItem",5160,"composeHandler",3661,"leftHandler",3823,"rightHandler",3822,"touchChangeGreatSeal",6676,"onLevelUp",2785,"playLvUpEffect",774,"updateGreatSealAdvanceView",191,"getName",415)
if not _patchedRecheck4LoadRes_scripts_game_modules_greatSeal_GreatSealPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_greatSeal_GreatSealPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes"common/shuaiyinTX_anniu_hecheng"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes"common/shuaiyinTX_anniu_hecheng"end end end)
_R("game/modules/greatSeal/GreatSealProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.greatSealData}end
function reinforceGreatSeal(a,b,c,d)
g.network:sendMsg(g.netConst.CS_GREATSEAL_LEVEL_UP,function(c,e)
a:onReinforceGreatSeal(c,e,b,d)
end,{b.dbItem.id,c})
end
_B(_M,"onReinforceGreatSeal",6178)
function progressGreatSeal(a,b,c,d)
local e=function(e,f)
a:onProgressGreatSeal(e,f,b,c,d)
end
g.network:sendMsg(g.netConst.CS_GREATSEAL_UPGRADE,e,{b.dbItem.id})
end
_B(_M,"onProgressGreatSeal",6512)
function sendAddGreatSeal(a,b,c,d)
g.network:sendMsg(g.netConst.CS_GREATSEAL_EQUIP,
function(e,f)
a:onAddGreatSeal(e,f,b,c)
if d then d()end
end,
{c.dbItem["id"],b})
end
_B(_M,"onAddGreatSeal",5832)
function sendTransferGreatSeal(a,b,c,d)
if b==c then
return
end
g.network:sendMsg(g.netConst.CS_GREATSEAL_TRANSFER,
function(e,f)
a:onTransferGreatSeal(e,f,b,c)
if d then d()end
end,
{b,c})
end
_B(_M,"onTransferGreatSeal",5982)
function sendRemoveGreatSeal(a,b,c)
local d=b["formationPos"]
g.network:sendMsg(g.netConst.CS_GREATSEAL_UNLOAD,
function(d,e)
a:onRemoveGreatSeal(d,b)
if c then c()end
end,
{d})
end
_B(_M,"onRemoveGreatSeal",4232)
function getGreatSealIconData(a,b)
local c=g.databaseManager.greatSealInfoReader:getAllIds()
if b then
local d={}
for e,f in ipairs(c)do
for h,i in ipairs(b)do
local j=g.mainData.greatSealData:getGreatSeals()[f]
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
_B(_M,"getGreatSealDataById",1366,"sort",7332)
function activate(a,b,c)
if g.mainData.bagData:getNumByTempId(b.dbItem.fragment_id[1][1])<b.dbItem.fragment_id[1][2]then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg(g.netConst.CS_GREATSEAL_COMPOSE,function(d,e)
a:onActivate(d,e,c,b)
end,{b.dbItem.id})
end
_B(_M,"onActivate",4969,"getRebornReward",7960,"getGreatSealExpReward",6255,"getGreatSealExpGoods",6256,"combineMap",4814)
function reborn(a,b,c,d)
g.network:sendMsg(g.netConst.CS_GREATSEAL_REBORN,function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
_B(_M,"onReborn",7060)
function getGreatSealIconData(a,b)
local c=g.databaseManager.greatSealInfoReader:getAllIds()
return c
end end)
_R("game/modules/greatSeal/GreatSealRebornRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",5589)
function init(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_ConfirmPanel")
a.listview=a.panel:getUIByName("ListView_item")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des=a.panel:getUIByName("Label_des")
a.panel_show=a.panel:getUIByName("Panel_show")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_goldNum")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a.bt_confirm:setTitleText(lang("decompose_sure"))
a.bt_cancel:setTitleText(lang("decompose_cancel"))
a.lb_des:setText(lang("decompose_spend_tip"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setPanelData()
end
_B(_M,"setPanelData",6240,"setListViewPos",6295,"createTabEvent",4639,"createTabSound",3342,"dispose",2)
function getName(a)return g.panelNameConst.greatSealRebornRewardPanel end end)
_R("game/modules/greatSeal/GreatSealSlotTipPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b,c)
a.pos=c[1]or ccp(800,200)
a.index=c[2]or 1
a:initLayout()
a:setOutSideClose(true,true,true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_slot_tips")
a.panel:setTouchEnabled(false)
a:addWidget(a.panel)
a.panel:setAnchorPoint(ccp(0,0.5))
a.panel:setPosition(a.pos)
a.label=a.panel:getUIByName("Label_num")
a.label:setText(a.index..lang("translate_2605"))
end
function getName(a)return g.panelNameConst.greatSealSlotTipPanel end
_B(_M,"dispose",224) end)
_R("game/modules/greatSeal/bag/BagGreatSealCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_fragment_cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_des=a.panel:getUIByName("Label_des")
a.bt_go=a.panel:getUIByName("Button_go")
a.bt_go:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
_B(_M,"setData",6261,"addItemIcon",6475,"createTabEvent",2627,"createTabSound",1950,"selected",2927,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/greatSeal/bag/BagGreatSealPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagGreatSealProxy=_RM"greatSeal.bag.BagGreatSealProxy"
BagGreatSealCell=_RM"greatSeal.bag.BagGreatSealCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagGreatSealProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagGreatSealPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_fragment")
a.listview=a.panel:getUIByName("ListView_show")
a.btnBingFuFragment=a.panel:getUIByName("Button_halidom_fragment")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
_B(_M,"createTabEvent",2599,"createTabSound",1920)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagGreatSealCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnBingFuFragment:setTitleText(lang("ui_5152"))
a.btnBingFuFragment:setTag(BagConsts.BUTTONGREATSEALFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnBingFuFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnBingFuFragment)
end
_B(_M,"onBtnCallback",1869,"update_Items",1063) end)
_A("game/modules/greatSeal/bag/BagGreatSealProxy","game/modules/bingShu/bag/BagBingShuProxy")
_R("game/modules/greatSeal/component/GreatSealAdvanceAttrs",function(...) module(...,_SU"BaseUI",_PS)
GreatSealStrengthCell=_RM"greatSeal.component.GreatSealStrengthCell"
CELL_WIDTH=400
CELL_HEIGHT=45
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=GreatSealStrengthCell:new()
a["cell"..b].lb_attrAfter=a["cell"..b].lb_attrAdd
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_A("game/modules/greatSeal/component/GreatSealAdvanceSlot","game/modules/bingfu/ext/component/BingFuAdvanceSlot")
_R("game/modules/greatSeal/component/GreatSealAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"GreatSealProxy=_RM"greatSeal.GreatSealProxy"GreatSealAdvanceSlot=_RM"greatSeal.component.GreatSealAdvanceSlot"GreatSealAdvanceAttrs=_RM"greatSeal.component.GreatSealAdvanceAttrs"
_B(_M,"dispose",4433,"ctor",2199,"regNote",1430,"removeNote",841,"initLayout",8297,"initSlot",5555,"createEventTable",5061,"createTabSound",3221,"onTouchSlot1",2928,"onTouchSlot2",2929,"onButtonProgress",7079,"clearCellAttrs",4323,"createCellAttrs",6880,"setItem",1243,"update",1243,"updateCopper",5463,"updateValue",5414)
function updateValue_normal(a)a.lb_full:setVisible(a.isProgressMax)a.bt_progress:setVisible(not a.isProgressMax)a.lb_cost:setVisible(not a.isProgressMax)a.img_silver:setVisible(not a.isProgressMax)local b=a.item.progress_level+1 if b>=a.item:getProgressMax()then b=a.item:getProgressMax()end local c=a.item.progress_level+1 a.item_id_1,a.item_id_2=a.record.progress_item_cost[c][1],a.record.progress_item_cost[c][2]local d,e=a.record.progress_item_cost_number[c][1],a.record.progress_item_cost_number[c][2]a.slot_1:addContent(a.item_id_1)a.slot_1 ._ui:setVisible(true)a.lb_num1:setVisible(true)a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))local f=g.mainData.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",f,d))local h=f<d a.slot_1:setIconOpacity(h)if h then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if e>0 then a.slot_2 ._ui:setVisible(true)a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))local i=g.mainData.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",i,e))local j=i<e a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(j)a.slot_2 ._ui:setVisible(true)if j then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_num2:setVisible(false)end a.star1:setStarNum(a.item.progress_level)a.star2:setStarNum(b)a:updateCopper(a.record.greatSeal_progress_cost[c]or 0)a.img_point:setVisible(true)local k=a.item:getProgressAdd(1)for l=1,#a.item.dbItem.base_ids do local m=a.cell_attrs["cell"..l].lb_attrName local n=a.cell_attrs["cell"..l].lb_attr local o=a.cell_attrs["cell"..l].lb_attrAfter local p=a.cell_attrs["cell"..l].img_point o:setVisible(true)p:setVisible(true)local q=a.item.attrMap[l]local r=k[q[1]]if q then local s=g.databaseManager.affixReader:getName(q[1])local t=q[2]+r m:setText(lang"translate_1060"..s)n:setText(q[2]or 0)o:setText(t or 0)else m:setText" "n:setText" "o:setText" "p:setVisible(false)end end if a.item.reinforce_level>=a.item.dbItem.progress_need_lv[a.item.progress_level+1]then a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))a.lb_require:setText""else a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))a.lb_require:setText(string.format(lang"pet_4",a.item.dbItem.progress_need_lv[a.item.progress_level+1]))end end
_B(_M,"updateValue_max",8262,"onBagChange",8376)
function updateGift(a)if a.label_giftName==nil then a.label_giftName=Label:create()a.label_giftName:setFontSize(22)a.label_giftName:setAnchorPoint(ccp(0,0))a.label_giftName:setPosition(ccp(75,-12))a.img_gift2:addChild(a.label_giftName)end local b local c local d if a.isProgressMax then b=a.item.progress_level c=a.item:getNextProgressGift(a.item.progress_level-1)d=a.item.giftMap_progress2[a.item.progress_level]else b=a.item.progress_level+1 c=a.item:getNextProgressGift(a.item.progress_level)d=a.item.giftMap_progress2[a.item.progress_level+1]end d=d and{type=1,gift_id=d}local e=""local f=""if c then local h if c.type==1 then h=g.databaseManager.herogiftReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.lb_herogift:setText(h.des)a.label_giftName:setText(h.name)else h=g.databaseManager.skillReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.lb_herogift:setText(h.short_des)end a.panel_herogift:setVisible(true)f=string.format(lang"translate_2104",h.name,b)a.label_giftName:setText""a.lb_skill_name:setText(h.name)a.lb_unlock_des:setText(string.format(lang"translate_4542",b))a.listViewSkill:removeAllItems()local i=g.baseJsonUI:new"UI_greatSeal_progress_skill_cell"i:getUIByName"Label_des":setText(h.desc)a.listViewSkill:pushBackCustomItem(i)else a.panel_herogift:setVisible(false)end if d then if d.type==1 then tb=g.databaseManager.herogiftReader:getRowById(d.gift_id)a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.lb_herogift:setText(tb.des)a.label_giftName:setText(tb.name)else tb=g.databaseManager.skillReader:getRowById(d.gift_id)a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.lb_herogift:setText(tb.short_des)end a.panel_herogift:setVisible(true)a.label_giftName:setText(tb.name)else a.panel_herogift:setVisible(false)a.label_giftName:setText""end end end)
_R("game/modules/greatSeal/component/GreatSealBagCell",function(...) module(...,_SU"BaseListViewCell",_PS)
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"dispose",224,"getName",33)
function ctor(a)
super.ctor(a)
a:initLayout()
a:setSize(CCSize(90,90))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_equip_item")
a:addChild(a.panel)
a.image_equip_icon=a.panel:getUIByName("Image_equip_icon")
a.image_equip_icon:setVisible(false)
a.image_frame=a.panel:getUIByName("Image_frame")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.panel_star=a.panel:getUIByName("Panel_star_lv")
a.panel_star:setPositionX(-2)
a.star=PetAdvanceStarView:new()
a.star:regUI(a.panel_star,85,2,-1,nil,15,15)
a.image_frame:setTouchEnabled(false)
a.Panel_touch:setTouchEnabled(false)
a.image_equip_icon:setTouchEnabled(false)
a.panel:setTouchEnabled(false)
end
function setData(a,b,c)
super.setData(a,b,c)
a.image_equip_icon:setVisible(b.formationPos and b.formationPos>0)
a.star:setStarNum(b.progress_level)
a:createIcon()
end
function createIcon(a)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
if a.armature_tubiao then
a.armature_tubiao:removeFromParentAndCleanup(true)
a.armature_tubiao=nil
end
local b=a.data
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.dbItem.small_pic))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(88,88))
a.icon:setTouchEnabled(false)
a.image_frame:addChild(a.icon)
local c=g.resPathConst.Frame..string.format("frame_%s.png",a.data.dbItem.quality)
a.image_frame:loadTexture(c)
local d=90
local e=ccp(d/2,d/2)
if a.data.dbItem.quality>8 then
a.armature_tubiao=g.uiEffectUtil:playArmature("frame_"..a.data.dbItem.quality,nil,e,0,a.image_frame)
a.armature_tubiao:setScale(1)
end
end end)
_R("game/modules/greatSeal/component/GreatSealDragSlot",function(...) module(...,_SU"DragSlot",_PS)
GreatSealProxy=_RM"greatSeal.GreatSealProxy"
function ctor(a)super.ctor(a)a.proxy=GreatSealProxy:ins()end
function setIndex(a,b)a.slot_id=b end
_B(_M,"onTouchOver",36,"onTouchOverEnd",3645)
function DragToBag(a,b,c)
local d=b.data
if c:getName()=="bagItem"then
return
end
local e=function()c:runRefreshFun()end
a.proxy:sendRemoveGreatSeal(d,e)
end
function DragToSlot(a,b,c)
local d=g.mainData.greatSealData:getGreatSealByPos(a.slot_id)
local e=b.data
if c:getName()=="bagItem"then
local f=function()a.ui:runRefreshFun(true)end
a.proxy:sendAddGreatSeal(a.slot_id,e,f)
else
local h=function()a.ui:runRefreshFun(true)end
a.proxy:sendTransferGreatSeal(b.data.formationPos,a.slot_id,h)
end
end end)
_R("game/modules/greatSeal/component/GreatSealDragSlotItem",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"dispose",962,"ctor",1892,"initLayout",2)
function setData(a,b,c)
a.data=b
a.index=c
a:setRecord(b)
end
function setRecord(a,b)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.dbItem.equip_pic))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(true)
a.icon:setTouchEnabled(false)
a:addChild(a.icon)
end end)
_R("game/modules/greatSeal/component/GreatSealFragmentGuideCell",function(...) module(...,_SU"BaseGuideCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_heroGuideCell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_copyName=a.panel:getUIByName("Label_title")
a.lb_title=a.panel:getUIByName("Label_battleName")
a.img_lock=a.panel:getUIByName("Image_lock")
a.img_go=a.panel:getUIByName("Image_go")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end end)
_R("game/modules/greatSeal/component/GreatSealGuideUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GreatSealFragmentGuideCell=_RM"greatSeal.component.GreatSealFragmentGuideCell"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
_data=nil
_B(_M,"ctor",2800)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_heroGuidePanel")
a.listview=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,102,2,1,465,2)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
_B(_M,"regNote",2,"removeNote",2,"onNote",2,"onCopyNumChange",36,"setItem",3838,"setDbItem",2673,"update",706)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("HeroGuideCell")
if d~=nil then
return d
end
d=GreatSealFragmentGuideCell:new()
d:setCellType("HeroGuideCell")
d:setTouch(a._isNotOpenOtherModule)
return d
end
_B(_M,"checkStronghLink",5623,"dispose",3801) end)
_R("game/modules/greatSeal/component/GreatSealIconEffect",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1532)
function setDbInfo(a,b,c)
if b["effect_down"]then
a:addEffectDown(b["effect_down"])
end
if b["spine_id"]then
a.icon=g.spineSpriteManager:getLihuiSprite(b["spine_id"])
a:setSize(a.icon:getContentSize())
else
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%sgreatSeal/%s.png",g.resPathConst.Icon,b["big_pic"]))
a:setSize(a.icon:getSize())
end
a:addChild(a.icon)
if b["effect_up"]then
a:addEffectUp(b["effect_up"])
end
if b["spine_other"]then
local d=b["spine_other"]
a.spine_other=g.spineSpriteManager:getEffectSprite(d,d)
a:addChild(a.spine_other)
a.spine_other:playAnimation(d,true)
end
if c then
a:setOffect(b["move"][1],b["move"][2])
a:setScaleIcon(b["scale"])
else
a:setOffect(b["move_in"][1],b["move_in"][2])
a:setScaleIcon(b["scale_in"])
end
a.info=b
end
_B(_M,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295,"addEffectDown",5432,"addEffectUp",5433,"dispose",6642) end)
_R("game/modules/greatSeal/component/GreatSealInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
GreatSealItemGift=_RM"greatSeal.component.attr.GreatSealItemGift"
GreatSealDetailInfoCell=_RM"greatSeal.component.attr.GreatSealDetailInfoCell"
GreatSealAttrDetailCell=_RM"greatSeal.component.attr.GreatSealAttrDetailCell"
GreatSealInfoItemSkill=_RM"greatSeal.component.attr.GreatSealInfoItemSkill"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_DetailBg")
a.panel:setTouchEnabled(false)
a.listView=a.panel:getUIByName("ListView_2")
a.listView:setDirection(1)
end
function setItem(a,b)
a:removeItem()
a.item_attr=GreatSealAttrDetailCell:new()
local c={}
for d,e in ipairs(b.attrMapShow)do
if e[2]>0 then
table.insert(c,e)
end
end
a.item_attr:setData(c)
a.listView:pushBackCustomItem(a.item_attr)
a.item_skill=GreatSealInfoItemSkill:new()
a.item_skill:setItem(b)
a.listView:pushBackCustomItem(a.item_skill)
a.item_gift=GreatSealItemGift:new()
a.item_gift:setItem2(b)
a.listView:pushBackCustomItem(a.item_gift)
a.greatSealDetailInfo=GreatSealDetailInfoCell:new()
a.greatSealDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.greatSealDetailInfo)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/greatSeal/component/GreatSealLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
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
_B(_M,"ctor",7377,"createTabEvent",2659,"createTabSound",1990,"setData",4028,"setStatus",7503,"checkRedPoint",651,"setSelected",2343,"cancelSelected",611,"dispose",954) end)
_R("game/modules/greatSeal/component/GreatSealSlotItem",function(...) module(...,_SU"BaseUI",_PS)
GreatSealDragSlotItem=_RM"greatSeal.component.GreatSealDragSlotItem"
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
a.star:regUI(a.panel_star,145,nil,-8)
end
_B(_M,"setRefreshFun",585,"addItem",5000,"changeItem",698,"removeItem",2584,"_creatItem",2176,"runRefreshFun",1512,"setData",6904,"removeArmature",2236,"addArmature",5153,"setIndex",2023)
function chackQualityByData(a,b,c)return true end
_B(_M,"dispose",984,"createInstance",239) end)
_R("game/modules/greatSeal/component/GreatSealStrengthAttrs",function(...) module(...,_SU"BaseUI",_PS)
GreatSealStrengthCell=_RM"greatSeal.component.GreatSealStrengthCell"
CELL_WIDTH=400
CELL_HEIGHT=45
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=GreatSealStrengthCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/greatSeal/component/GreatSealStrengthCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_attrs_cell2")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAdd=a.panel:getUIByName("Label_attrAfter")
a.img_point=a.panel:getUIByName("Image_point")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/greatSeal/component/GreatSealStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)GreatSealProxy=_RM"greatSeal.GreatSealProxy"BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"GreatSealStrengthAttrs=_RM"greatSeal.component.GreatSealStrengthAttrs"UIEffectUtil=require"ui.UIEffectUtil"
_B(_M,"dispose",4686,"ctor",4579,"dataReady",2362,"initLayout",8187,"initItem",7997,"createEventTable",6755,"createTabSound",4181,"regNote",1430,"removeNote",841,"onBagChange",6518,"checkGreatSealLevelUpRequest",5821,"playEffect",1859,"onButtonLvUp",6509,"onLvUp",7567,"onTouchSlot",4017,"setItem",4505,"clearCellAttrs",4323,"createCellAttrs",6833,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221,"updateValue",8317,"getProgressExpMap",3966)
if not _patchedRecheck4LoadRes_scripts_game_modules_greatSeal_component_GreatSealStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_greatSeal_component_GreatSealStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/modules/greatSeal/component/attr/GreatSealAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=45
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_attr_in")
a.panel_title=a.panel:getUIByName("Panel_attr_title")
a:addChild(a.panel)
end
function setData(a,b)
if b==nil then return end
local c=#b+1
local d=#b*_labelHeight+_titleHeight
local e=0
for f=c-1,1,-1 do
e=e+1
local g=b[f][1]
local h=b[f][2]
local i=a:createLabel(g,h)
i:setPosition(ccp(80,_labelHeight*(e-1)))
a:addChild(i)
end
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
a.panel_title:setPositionY(_labelHeight*#b)
end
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
end end)
_R("game/modules/greatSeal/component/attr/GreatSealDetailInfoCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_BagDesCell")
a.panel_title=a.panel:getUIByName("Panel_show")
a.lb_desc=a.panel:getUIByName("Label_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setItem",1499,"setDbItem",1244) end)
_R("game/modules/greatSeal/component/attr/GreatSealInfoItemSkill",function(...) module(...,_SU"BaseUI",_PS)
GreatSealInfoItemSkillItem=_RM"greatSeal.component.attr.GreatSealInfoItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_show_skill_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.class=GreatSealInfoItemSkillItem
end
_B(_M,"createInstance",239,"setItem",2024)
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
local d={}
for e=#b,1,-1 do
table.insert(d,b[e])
end
for f,g in ipairs(d)do
local h=g["gift_id"]
local i=a.class:new()
local j=a.item.progress_level
if not a.item.isActivate then
j=-1
end
local k=g["require_level"]
local l=g["skill_level"]
i:setSkillId(h,k,l,j)
i:setPosition(ccp(0,c+5))
c=c+i:getSize().height+10
a._container:addChild(i)
end
a.titlePanel:setPositionY(c-10)
local m=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+m))
end
_B(_M,"update",2) end)
_R("game/modules/greatSeal/component/attr/GreatSealInfoItemSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_skillItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
end
_B(_M,"creatStarLayer",7170)
function setSkillId(a,b,c,d,e)
a.record=g.databaseManager.skillReader:getRowById(b)
local f=ImageView:create()
f:ignoreContentAdaptWithSize(false)
f:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
f:setSize(CCSize(80,80))
a.image_skill:addChild(f)
a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",a.record["quality"]or 1))
f:setAnchorPoint(ccp(0.5,0.5))
local h=nil
if(e>=c)then
h=ccc3(0x2f,0xf1,0x35)
else
h=ccc3(0xff,0xf8,0xd0)
end
a.label_name:setColor(h)
a.label_des:setColor(h)
a.label_name2:setColor(h)
for i=1,4 do
a["label_attr"..i]:setColor(h)
end
if(e>=c)then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText("")
else
a.label_name:setText(string.format("%s(",a.record["name"]))
a.label_name2:setText(lang("pet_2"))
local j=a.label_name:getSize().width
local k=a:creatStarLayer(c)
k:setPositionX(j)
a.label_name:addChild(k)
local l=k:getSize().width
if c==0 then
a.label_name2:setText(lang("translate_4543").." "..lang("pet_2"))
l=0
end
a.label_name2:setPositionX(j+l+a.label_name:getPositionX())
end
local m=a:getSkillDes(a.record,e)
if g.stringUtil.getShowStrLen(m)<=10 then
a.label_des:setVisible(true)
a.label_des:setText(m)
else
if not a._origLabelDesWidth or a._origLabelDesWidth<=40 then
local _w=a.label_des and a.label_des.getSize and a.label_des:getSize().width or 0
a._origLabelDesWidth=(_w and _w>40)and _w or 360
end
a.label_des:setText("")
local n=string.format("<tp=1,c=%s,fs=18,>%s@|",e>=c and"2ff135"or"fff8d0",m)
n="<>"..n
local o=a:_creatLabelDes(n)
a.panel:addChild(o)
local p=a.label_des:getPositionY()-a.label_des:getSize().height+o:getTextHeight()
a.label_name:setPositionY(p+5)
a.label_name2:setPositionY(p+5)
a.image_skill:setPositionY(p-23)
o:setPosition(ccp(a.label_des:getPositionX(),o:getTextHeight()))
a:setSize(CCSize(a:getSize().width,p+20))
end
a.panel_attr:setVisible(false)
end
_B(_M,"createInstance",239,"getSkillValue",4143,"getSkillDes",6262)
function _creatLabelDes(a,b)
local c=(a._origLabelDesWidth and a._origLabelDesWidth>40)and a._origLabelDesWidth or a.label_des:getSize().width
if not c or c<=60 then c=360 end
local d=20
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(math.max(40,c-d),0),f)
h:setAnchorPoint(ccp(0,0))
return h
end end)
_R("game/modules/greatSeal/component/attr/GreatSealItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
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
w=g.databaseManager.herogiftReader:getRowById(r)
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
_R("game/modules/greatSeal/component/GreatSealAdvanceRankAttrItemCost",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)
function ctor(self)self:initLayout()end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_bingshu_check_cost")self:addChild(self.panel)
self:setSize(self.panel:getSize())for i=1,8 do self["_lblLevel"..i]=self.panel:getUIByName("Label_attr_name"..i)
self["_lblItemName"..i]=self.panel:getUIByName("Label_attr_before"..i)self["_lblNum"..i]=self.panel:getUIByName("Label_attr_after"..i)
end self._lblItemName9=self.panel:getUIByName("Label_attr_before9")self._lblNum9=self.panel:getUIByName("Label_attr_afte9")
end function setData(self,data)local size=self.panel:getSize()self.data=data self.rank=data.rank-1 self.item=data.item
local maxRank,maxLevel=self.item:getProgressMax()local reader=g.databaseManager and g.databaseManager.greatSealDataReader
for i=1,maxLevel do local index=self.item.dbItem.bingshu_data_id[self.rank*maxLevel+i]local record=(reader and index)and reader:getRowById(index)or nil
local rank=self.rank if i==maxLevel then rank=rank+1 end self["_lblLevel"..i]:setText(string.format(lang("translate_2663"),rank,i%maxLevel))
if type(record)=="table"and type(record.cost1)=="table"and type(record.cost1[1])=="table"then local itemCfg=g.itemFactory and g.itemFactory:getRecord(record.cost1[1][2])
self["_lblItemName"..i]:setText(itemCfg and itemCfg.name or"")self["_lblNum"..i]:setText("×"..tostring(record.cost1[1][3]or 0))
else self["_lblItemName"..i]:setText("")self["_lblNum"..i]:setText("")end end local cost2Id=self.item.dbItem.fragment_id[1][1]
local cost2Num=self.item.dbItem.progress_item_cost_number[self.rank+1]self["_lblItemName9"]:setText(g.itemFactory:getRecord(cost2Id).name)
self["_lblNum9"]:setText("×"..cost2Num)end
function createInstance(options)return Layout:create()end
end end,true)
