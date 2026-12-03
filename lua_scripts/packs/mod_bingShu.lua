local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/bingShu/BingShuAdvanceOkPanel",function(...) module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BingShuIconEffect=_RM"bingShu.component.BingShuIconEffect"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
jinengjiesuoTX="common/jinengjiesuoTX"
_extraRes={jinengjiesuoTX}
_uiJson="UI_bingfu_UpgradeSucess"
_starMode="bingfu"
_attrCount=6
_rollCount=7
_fixedAction12Frames=260
_giftEffectMode="bingfu_gift"
_iconEffectKey="BingShuIconEffect"
_disposeStarsInDispose=true
_B(_M,"parseArgs",2157)
function updateValue(a)a:_updateBingfuStyleValue(a.item.progress_rank-1,"short_des",false)end
function getName(a)return g.panelNameConst.bingShuAdvanceOkPanel end end)
_R("game/modules/bingShu/BingShuAdvanceRankAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
BingShuAdvanceRankAttrItemGift=_RM"bingShu.component.BingShuAdvanceRankAttrItemGift"
BingShuAdvanceRankAttrItemAttr=_RM"bingShu.component.BingShuAdvanceRankAttrItemAttr"
BingShuAdvanceRankAttrItemCost=_RM"bingShu.component.BingShuAdvanceRankAttrItemCost"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_check")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
end
function _onAttr(a)
a.listView:removeAllItems()
local b=BingShuAdvanceRankAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
function _onCost(a)
a.listView:removeAllItems()
local b=BingShuAdvanceRankAttrItemCost:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.bingShuAdvanceRankAttrPanel end end)
_R("game/modules/bingShu/BingShuItem",function(...) module(...,seeall("lib.Class"),_PS)
isActivate=nil
reinforce_exp=nil
reinforce_level=nil
progress_rank=nil
progress_level=nil
attrMap=nil
gift_attrMap=nil
attr_show_map=nil
formationPos=nil
_B(_M,"ctor",3427)
function initGiftMap1(a)
a.giftMap_progress1={}
for b,c in ipairs(a["dbItem"]["bingshu_gift_3"])do
local d,e=c[1],c[2]
a.giftMap_progress1[d]=e
end
end
function initGiftMap2(a)
a.giftMap_progress2={}
for b,c in ipairs(a["dbItem"]["bingshu_gift_2"])do
local d,e=c[1],c[2]
a.giftMap_progress2[d]=e
end
end
function setDBItem(a,b)
a.dbItem=b
a.reinforce_exp=0
a.reinforce_level=1
a.progress_rank=0
a.progress_level=0
a:initGiftMap1()
a:initGiftMap2()
a:_calculateAttr()
end
_B(_M,"setActivate",1241)
function setData(a,b)
a.isActivate=true
a.reinforce_exp=b["exp"]
a.reinforce_level=b["level"]
local c,d=a:getProgressMax()
a.progress_level=b["star"]%d
a.progress_rank=math.floor(b["star"]/d)
if b["pos"]>0 then
a:bindFormationPos(b["pos"])
end
a:_calculateAttr()
end
_B(_M,"bindFormationPos",2994,"unbindFormationPos",2737,"getHeroInfo",2839)
function getReinforceExp(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["bingshu_levelUp_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["bingshu_levelUp_id"],b)
return b,d,c
end
_B(_M,"getReinforceMax",663,"isReinforceLimit",880)
function getLevelTotalExp(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["bingshu_levelUp_id"],b)
return c
end
_B(_M,"getReinforceAdd",5621,"setReinforceLevel",3526)
function getProgressMax(a)
return a.dbItem["progress_level_limit"][1],a.dbItem["progress_level_limit"][2]
end
_B(_M,"setProgressLevel",3525)
function getProgressAdd(a,b)
local c={}
local d,e=a:getProgressMax()
local f=a.progress_rank*e+a.progress_level+b
local h=a.dbItem.bingshu_data_id[f]
local i=g.databaseManager.bingShuDataReader:getRowById(h)
for j,k in ipairs(i["bingshu_attrs"])do
local l=k[1]
local m=k[2]
local n={l,m}
table.insert(c,n)
end
for o,p in ipairs(i["bingshu_attrs_all"])do
local q=p[1]
local r=p[2]
local s={q,r,true}
table.insert(c,s)
end
return c
end
_B(_M,"getNextProgressGift",3619)
function getGiftData(a)
local b={}
for c,d in pairs(a.giftMap_progress1)do
table.insert(b,{type=1,gift_id=d,level=c})
end
return b
end
_B(_M,"getGiftData2",4641,"getCurrentSkill",4443,"getSkillData",533)
function getAllGiftData(a)
local b={}
for c,d in pairs(a.giftMap_progress1)do
table.insert(b,{type=1,gift_id=d,level=c})
end
for e,f in pairs(a.giftMap_progress2)do
table.insert(b,{type=1,gift_id=f,level=e})
end
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end
)
return b
end
function _calculateAttr(a)
a.attrMap={}
a.attrAllMap={}
a.attrMapShow={}
local b={}
for c,d in ipairs({{109},{111},{114},{115}})do
local e=d[1]
local f={e,a:_calculateAttrBase(e,a.reinforce_level,a.progress_level)}
table.insert(a.attrMap,f)
b[e]=(b[e]or 0)+f[2]
local h,i=a:getProgressMax()
local j=a.progress_level+a.progress_rank*i
f={e,a.dbItem["attrProgressAddAllMap"][j][e]or 0}
table.insert(a.attrAllMap,f)
b[e]=(b[e]or 0)+f[2]
end
a.attrMapShow=g.attrUtil:getAttrList(b)
table.sort(a.attrMapShow,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
end
_B(_M,"_calculateAttrBase",6770,"_calculateGiftAttr",6328)
function _setCalculateFlag(a)
g.mainData.bingShuData:setCalculateFlag()
if(a.formationPos)then
local b=g.mainData.heroFormationData:getBingShuInfo(a.formationPos)
b:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
g.mainData.heroFormationData:calculateBingShuProgressAttrAddAll()
end
end
_B(_M,"_calculateShowAttr",7373)
function getStarRecord(a,b)
local c=a.dbItem.bingshu_data_id[b]
if c then
return g.databaseManager.bingShuDataReader:getRowById(c)
end
end
function isCanProgressUp(a,b)
if(a.progress_rank>=a:getProgressMax())then
if(b)then g.alertSuspend:showAlert(lang("translate_748"))end
return false
end
local c,d=a:getProgressMax()
local e=a:getStarRecord(a.progress_rank*d+a.progress_level+1)
if e.progress_level and a.reinforce_level<e.progress_level then
if(b)then g.alertSuspend:showAlert(lang("pet_10"))end
return false
end
if e["coin"]>g.mainData.userdata.copper then
if(b)then g.alertSuspend:showAlert(lang("pet_11"))end
return false
end
local f=e.cost1
for h,i in ipairs(f)do
local j,k=i[2],i[3]
if k>g.mainData.bagData:getNumByTempId(j)then
if(b)then g.alertSuspend:showAlert(lang("translate_749"))end
return false
end
end
local l,m=a:getProgressMax()
if a.progress_level+1==m then
local n=a.progress_rank+1
local o,p=a.dbItem.progress_item_cost_item[n],a.dbItem.progress_item_cost_number[n]
if p>g.mainData.bagData:getNumByTempId(o)then
if(b)then g.alertSuspend:showAlert(lang("translate_749"))end
return false
end
end
return true
end
_B(_M,"checkCanActivate",4992)
function checkReinforceRedPoint(a)
if a.isActivate then
if a:isBingShuCanLevelUp()then
return true
end
if a:isCanProgressUp()then
return true
end
return false
else
return false
end
end
function checkRedPoint(a)
if a.isActivate then
if a:isBingShuCanLevelUp()then
return true
end
if a:isCanProgressUp()then
return true
end
return false
else
return a:checkCanActivate()
end
end
function reborn(a)
a.reinforce_exp=0
a.reinforce_level=1
a.progress_level=0
a.progress_rank=0
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"isBingShuCanLevelUpStatus",7167)
function isBingShuCanLevelUp(a)
local b,c,d=a:getReinforceExp()
if(b>=a:getReinforceMax())then
return false,"level_limit"
end
local e=true
local f=d-c
local h=0
for i=1,#a.dbItem.goup_item do
local j=a.dbItem.goup_item[i]
local k=g.mainData.bagData:getNumByTempId(j)
local l=g.itemFactory:getRecord(j)
h=h+l["enhance_provide_exp"]*k
end
if(f>h)then
if e then
return false,"no_item"
else
return true
end
end
return true
end
function isCanProgress(a,b)
if(a.progress_rank>=a:getProgressMax())then
if(b)then g.alertSuspend:showAlert(lang("translate_748"))end
return false
end
local c,d=a:getProgressMax()
local e=a.progress_rank*d+a.progress_level+1
local f=a.dbItem.bingshu_data_id[e]
local h=g.databaseManager.bingShuDataReader:getRowById(f)
if a.reinforce_level<h.progress_level then
if(b)then g.alertSuspend:showAlert(lang("pet_10"))end
return false
end
if h["coin"]>g.mainData.userdata.copper then
if(b)then g.alertSuspend:showAlert(lang("pet_11"))end
return false
end
local i,j=h["cost1"][1][2],nil
local k=h["cost1"][1][3]
local l=0
if e%d==0 then
j=a.dbItem["progress_item_cost_item"][e/d]
l=a.dbItem["progress_item_cost_number"][e/d]
end
local m=g.mainData.bagData:getNumByTempId(i)
local n=j and g.mainData.bagData:getNumByTempId(j)or 0
local o=k<=m and l<=n
if(b)and not o then g.alertSuspend:showAlert(lang("translate_749"))end
return o
end end)
_R("game/modules/bingShu/BingShuMainPanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"BingShuIconEffect=_RM"bingShu.component.BingShuIconEffect"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"BingShuLeftCell=_RM"bingShu.component.BingShuLeftCell"BingShuProxy=_RM"bingShu.BingShuProxy"BingShuMainItemGift=_RM"bingShu.component.attr.BingShuMainItemGift"BingFuMainDetailInfoCell=_RM"bingfu.main.components.attr.BingFuMainDetailInfoCell"BingFuMainAttrDetailCell=_RM"bingfu.main.components.attr.BingFuMainAttrDetailCell"currentData=nil
function getName(a)return g.panelNameConst.bingShuMainPanel end
_B(_M,"dispose",4543)
function regNoter(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a._update,a)regNotification(g.noteConst.NOTE_BINGSHU_ICON_SELECTED,a.select_item,a)end
function unregNoter(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.NOTE_BINGSHU_ICON_SELECTED,a)end
function ctor(a,b,c)super.ctor(a)a.proxy=BingShuProxy:ins()a.proxy:checkDataAvialable(function()a.select_index=1 a.pos=c a:_initLayout()a:_initListView()a:regNoter()a:_update()end)end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_bingshu_main"a:addWidget(a.panel)a.panel_progress=a.panel:getUIByName"Panel_progress"a.panel_upgrade=a.panel:getUIByName"Panel_peiyang"a.listview_left=a.panel:getUIByName"ListView_halidom"a.img_up=a.panel:getUIByName"Image_up"a.img_down=a.panel:getUIByName"Image_down"a.bar=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_fragment")a.lb_exp=a.panel:getUIByName"Label_fragmentNum"a.bt_get=a.panel:getUIByName"Button_get"a.bt_awake=a.panel:getUIByName"Button_awake"a.bt_reinforce=a.panel:getUIByName"Button_qianghua"a.bt_fragment=a.panel:getUIByName"Button_fragment"a.lb_name=a.panel:getUIByName"Label_name"a.lb_equip_des=a.panel:getUIByName"Label_equipDes"a.lb_all_num=a.panel:getUIByName"Label_allNum"a.lb_fragment_des=a.panel:getUIByName"Label_suipianDes"a.img_red=a.panel:getUIByName"Image_red"a.img_qianghua_red=a.panel:getUIByName"Image_qiangha_red"a.panelStar=a.panel:getUIByName"Panel_star"a.panel_bingShu_effect=a.panel:getUIByName"Panel_halidom_effect"a.listView=a.panel:getUIByName"ListView_bgRight"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_get:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.addLabelStroke(a.lb_all_num,ccc3(0x42,0x1f,0x1b))g.util.addLabelStroke(a.lb_fragment_des,ccc3(0x42,0x1f,0x1b))a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a.star=PetAdvanceStarView:new()a.star:setStarNum(0)a.star:regUI(a.panelStar,a.panelStar:getSize().width)end
_B(_M,"activate",6109)
function _update(a)a._listViewLeftAdapter:resetData(a.proxy:getBingShuIconData(a.filterData))local b=a.select_index a._listViewLeftAdapter:selectedIndex(b)end
function select_item(a,b)a.select_index=a._listViewLeftAdapter:getSelectedIndex()a.currentData=b.data a.lb_name:setText(a.currentData.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentData.dbItem.quality)))a.star:setStarNum(a.currentData.progress_rank)a.lb_all_num:setText(g.mainData.bagData:getNumByTempId(a.currentData.dbItem.fragment_id[1][1]))local c=a.currentData:getHeroInfo()local d if c then d=string.format(lang"hero_spirit_13",c:getName())else d=" "end a.lb_equip_des:setText(d)if not tolua.isnull(a.bigIcon)then a.bigIcon:dispose()a.bigIcon:removeFromParentAndCleanup(true)a.bigIcon=nil end a.bigIcon=BingShuIconEffect:new()a.bigIcon:setDbInfo(a.currentData.dbItem,true)a.panel_bingShu_effect:addChild(a.bigIcon)a:checkStatus()a:showInfo(a.currentData)a:updateRedStatus()end
_B(_M,"updateRedStatus",4239)
function createTabEvent(a)local b={}b.Button_exit=function()a:close()end b.Button_fragment=function()g.moduleManager.open(g.panelNameConst.bagBingShuPanel)end b.Button_awake=function()a:activate()end b.Button_get=function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.currentData.dbItem.fragment_id[1][1]})end b.Button_qianghua=function()g.moduleManager.open(g.panelNameConst.bingShuPanel,{item=a.currentData,itemList=a:getItemList()})end b.Button_chongsheng=function()a:reborn()end b.Button_heroFormation=function()g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)a:close()end b.Panel_halidom_touch=function()g.moduleManager.open(g.panelNameConst.bingShuPanel,{item=a.currentData,itemList=a:getItemList()})end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,74)end return b end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_awake=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fragment=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_qianghua=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chongsheng=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fragment=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_halidom_touch=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_heroFormation=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function showInfo(a,b)if a.listView then a.listView:removeAllItems()end a.item_des=BingFuMainDetailInfoCell:new()a.item_des:setItem(b)a.listView:pushBackCustomItem(a.item_des)a.item_attr=BingFuMainAttrDetailCell:new()a.item_attr:setData(b.attrMapShow)a.listView:pushBackCustomItem(a.item_attr)a.item_gift=BingShuMainItemGift:new()a.item_gift:setItem(b)a.listView:pushBackCustomItem(a.item_gift)a.item_gift=BingShuMainItemGift:new()a.item_gift:setItem2(b)a.listView:pushBackCustomItem(a.item_gift)end
_B(_M,"checkStatus",7116,"setBarStatus",6710,"bagUpdate",808)
function getItemList(a)local b={}for c,d in ipairs(g.databaseManager.bingShuInfoReader:getAllIds())do local e=a.proxy:getBingShuDataById(d)table.insert(b,e)end return b end
function _initListView(a)a._listViewLeftAdapter=ListViewWithBaseCellAdapter:new()a._listViewLeftAdapter:regUI(a.listview_left,BingShuLeftCell,140,0,0,125,0)a._listViewLeftAdapter:regScorllViewEventCb(a.cellArrow,a)end
_B(_M,"cellArrow",5557)
function reborn(a)if not a.currentData.isActivate then g.alertSuspend:showAlert(lang"translate_1740")return end if not(a.currentData.reinforce_exp>0)then g.alertSuspend:showAlert(lang"translate_1741")return end if a.currentData:getHeroInfo()then g.alertSuspend:showAlert(lang"translate_2110")return end local b=a.proxy:getRebornReward(a.currentData)local c=a.currentData.dbItem.bingshu_renascence_cost[1][1]local d=a.currentData.dbItem.bingshu_renascence_cost[1][3]local e=function()local e=function()a:_update()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)end if not g.spendManager:checkIsEnoughByInfo(c,d,true)then return end a.proxy:reborn(a.currentData,e,b)end local f={hasMoney={type=c,price=d}}g.moduleManager.open(g.panelNameConst.getBingFuRewardTip,{b,e,f})end end)
_R("game/modules/bingShu/BingShuPanel",function(...) module(...,_SU"BasePanel",_PS)BingShuProxy=_RM"bingShu.BingShuProxy"BingShuInfoUIAdapter=_RM"bingShu.component.BingShuInfoUIAdapter"BingShuStrengthUIAdapter=_RM"bingShu.component.BingShuStrengthUIAdapter"BingShuAdvanceUIAdapter=_RM"bingShu.component.BingShuAdvanceUIAdapter"BingShuGuideUIAdapter=_RM"bingShu.component.BingShuGuideUIAdapter"BingShuIconEffect=_RM"bingShu.component.BingShuIconEffect"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"FormationUtil=_RM"heroFormation.FormationUtil"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"TYPE_DEFAULT=0 TYPE_FORMATION=1 PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4 page=nil currentAdapterClass=nil adapterInsMap=nil adapterMap={}adapterMap[PAGE_INFO]=BingShuInfoUIAdapter adapterMap[PAGE_STRENGTH]=BingShuStrengthUIAdapter adapterMap[PAGE_ADVANCE]=BingShuAdvanceUIAdapter adapterMap[PAGE_GUIDE]=BingShuGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
function clear(a)a._is_play_effect=nil if not tolua.isnull(a.bingShuBg)then a.bingShuBg:dispose()a.bingShuBg:removeFromParentAndCleanup(true)a.bingShuBg=nil end a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.proxy=nil a._star:dispose()end
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.page=1 a.item=c.item a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a:initQueue(c.itemList)a.proxy=BingShuProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"dataReady",3664,"addResourceUI",4511)
function addNoter(a)regNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_bingshu_main_in"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.panel_bingShu=a.panel:getUIByName"Panel_halidom"a.image_level_redpoint=a.panel:getUIByName"Image_level_redpoint"a.image_jinjie_redpoint=a.panel:getUIByName"Image_jinjie_redpoint"a.image_red=a.panel:getUIByName"Image_red"a.bt_left=a.panel:getUIByName"Button_left"a.bt_right=a.panel:getUIByName"Button_right"a.button_change=a.panel:getUIByName"Button_change"a.button_takeOff=a.panel:getUIByName"Button_takeOff"a.panel_star=a.panel:getUIByName"Panel_star"a.lb_equipDes=a.panel:getUIByName"Label_equipDes"a._star=PetAdvanceStarView:new()a._star:regUI(a.panel_star,0)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
_B(_M,"createTabSound",5386,"createEventTable",6282)
function onButtonChange(a)if a.type==TYPE_FORMATION then local b=a.item:getHeroInfo()if b then local c,d=FormationUtil:getToFitBingShu(a.item.formationPos)if#c>0 or#d then local e={}e.formationPos=a.item.formationPos e.pos=1 e.bagItems=c e.heroItems=d g.moduleManager.open(g.panelNameConst.bingShuSelectPanel,e)a:closeHandler()else g.alertSuspend:showAlert(lang"translate_2662")end end end end
function onButtonTakeOff(a)if a.type==TYPE_FORMATION then a.proxy:sendRemoveBingShu(a.item)end end
function setItem(a)if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_takeOff:setVisible(false)else a.button_change:setVisible(true)a.button_takeOff:setVisible(true)end a:update_name()a:_addBingShuBg()a:updateRedPoint()a:updateChangeRedPoint()end
_B(_M,"updateChangeRedPoint",1214)
function update_name(a)a.label_name:setText(a.item.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(b)local c=a.item:getHeroInfo()local d if c then d=string.format(lang"hero_spirit_13",c:getName())else d=" "end a.lb_equipDes:setText(d)a._star:setStarNum(a.item.progress_rank)end
function _addBingShuBg(a)local b=a.item and a.item.dbItem and a.item.dbItem.id or nil if not tolua.isnull(a.bingShuBg)then if a._lastBgTemplateId==b then a.bingShuBg:setDbInfo(a.item.dbItem)return end a.bingShuBg:dispose()a.bingShuBg:removeFromParentAndCleanup(true)a.bingShuBg=nil end a._lastBgTemplateId=b a.bingShuBg=BingShuIconEffect:new()a.bingShuBg:setDbInfo(a.item.dbItem)a.panel_bingShu:addChild(a.bingShuBg)end
_B(_M,"setPage",2913,"initTabButtons",7975,"_tabBtnsHandler",1503,"setTabBtnListVisible",6267,"showUIAdapter",5010)
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c:setItem(a.item)c.bingShuPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
_B(_M,"bagUpdate",188)
function updateRedPoint(a)a.image_level_redpoint:setVisible(false)a.image_jinjie_redpoint:setVisible(false)if not a.item.isActivate then return end local b=a.item:isBingShuCanLevelUpStatus()a.image_level_redpoint:setVisible(b)local c=a.item:isCanProgressUp()a.image_jinjie_redpoint:setVisible(c)end
_B(_M,"closeHandler",1210,"initQueue",3950)
function leftHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangeBingShu()end end
function rightHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.next a:touchChangeBingShu()end end
_B(_M,"touchChangeBingShu",6676,"onLevelUp",2785,"playLvUpEffect",774,"updateBingShuAdvanceView",191)
function getName(a)return g.panelNameConst.bingShuPanel end
if not _patchedRecheck4LoadRes_scripts_game_modules_bingShu_BingShuPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_bingShu_BingShuPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"end end end)
_R("game/modules/bingShu/BingShuProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.bingShuData}end
function reinforceBingShu(a,b,c,d)
g.network:sendMsg(g.netConst.CS_BINGSHU_LEVEL_UP,function(c,e)a:onReinforceBingShu(c,e,b,d)end,{b.dbItem.id,c})
end
function onReinforceBingShu(a,b,c,d,e)
local f=b["info"]["exp"]
local h=b["info"]["level"]
d:setReinforceLevel(h,f)
if e then
e(b)
end
sendNotification(g.noteConst.BINGSHU_REINFORCE_OK,d)
end
function progressBingShu(a,b,c,d)
local e=function(e,f)a:onProgressBingShu(e,f,b,c,d)end
g.network:sendMsg(g.netConst.CS_BINGSHU_UPGRADE,e,{b.dbItem.id})
end
function onProgressBingShu(a,b,c,d,e,f)
if b then
local h,i=d:getProgressMax()
local j=d.progress_rank*i+d.progress_level+1
d:setProgressLevel(math.floor(j/i),j%i)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)
if e then
e()
end
sendNotification(g.noteConst.BINGSHU_PROGRESS_OK,d)
end
end
function sendAddBingShu(a,b,c)
g.network:sendMsg(g.netConst.CS_BINGSHU_EQUIP,
function(d,e)
a:onAddBingShu(d,e,b,c)
end,
{c.dbItem["id"],b})
end
function onAddBingShu(a,b,c,d,e)
local f=g.mainData.heroFormationData:getHeroInfo(d)
local h=AttrCalculateUtil:getShowAttrMap(f)
local i=g.mainData.heroFormationData:getBingShuInfo(d)
i:addItem(e)
sendNotification(g.noteConst.HERO_ADD_BINGSHU_OK,{e})
local j=FormationTipUtil:getHeroAttrChange(h,f)
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function sendRemoveBingShu(a,b)
local c=b["formationPos"]
g.network:sendMsg(g.netConst.CS_BINGSHU_UNLOAD,
function(b,d)
a:onRemoveBingShu(b,d,c)
end,
{b.dbItem.id})
end
function onRemoveBingShu(a,b,c,d)
local e=g.mainData.heroFormationData:getHeroInfo(d)
local f=AttrCalculateUtil:getShowAttrMap(e)
local h=g.mainData.heroFormationData:getBingShuInfo(d)
h:removeItem()
sendNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,1)
local i=FormationTipUtil:getHeroAttrChange(f,e)
g.tipsManager:showAttributeChangeTips({["attr"]=i,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function getBingShuIconData(a,b)
local c=g.databaseManager.bingShuInfoReader:getAllIds()
if b then
local d={}
for e,f in ipairs(c)do
for h,i in ipairs(b)do
local j=g.mainData.bingShuData:getBingShus()[f]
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
function getBingShuDataById(a,b)return g.mainData.bingShuData.bingShuMap[b]end
function sort(a,b)
table.sort(b,function(b,c)
local d=a:getBingShuDataById(b)
local e=a:getBingShuDataById(c)
local f=d:getHeroInfo()
local g=e:getHeroInfo()
if f and g==nil then
return true
elseif f==nil and g then
return false
end
if d.dbItem.quality~=e.dbItem.quality then
return d.dbItem.quality>e.dbItem.quality
end
if d.dbItem.id~=e.dbItem.id then
return d.dbItem.id<e.dbItem.id
end
end
)
end
function activate(a,b,c)
if g.mainData.bagData:getNumByTempId(b.dbItem.fragment_id[1][1])<b.dbItem.fragment_id[1][2]then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg(g.netConst.CS_BINGSHU_COMPOSE,function(d,e)
a:onActivate(d,e,c,b)
end,{b.dbItem.id})
end
function onActivate(a,b,c,d,e)
if b then
e:setData(b)
if d then d()end
end
end
function getRebornReward(a,b)
local c={}
local d=a:getBingShuExpReward(b)
c=a:combineMap(d,c)
local e={}
local f=0
local h,i=b:getProgressMax()
local j=b.progress_rank*i+b.progress_level
for k=1,j do
local l=b.dbItem.bingshu_data_id[k]
local m=g.databaseManager.bingShuDataReader:getRowById(l)
local n=m.cost1
for o,p in ipairs(n)do
if e[p[2]]==nil then
e[p[2]]=p[3]
else
e[p[2]]=e[p[2]]+p[3]
end
end
if k%i==0 then
local q=b.dbItem.progress_item_cost_item[k/i]
local r=b.dbItem.progress_item_cost_number[k/i]
e[q]=(e[q]or 0)+r
end
f=f+m.coin
end
c=a:combineMap(e,c)
local s={}
for t,u in pairs(c)do
table.insert(s,{g.priceTypeConst.ITEM,t,u})
end
if f>0 then
table.insert(s,{g.priceTypeConst.COPPER,0,f})
end
return s
end
function getBingShuExpReward(a,b)
local c=a:getBingShuExpGoods(b)
local d={}
local e=b.reinforce_exp
for f,g in ipairs(c)do
local h=math.floor(e/g["enhance_provide_exp"])
e=e%g["enhance_provide_exp"]
if h>0 then
d[g.id]=h
end
end
return d
end
_B(_M,"getBingShuExpGoods",6256,"combineMap",4814)
function reborn(a,b,c,d)
g.network:sendMsg(g.netConst.CS_BINGSHU_REBORN,function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
function onReborn(a,b,c,d,e,f)
if next(b)then
local h=e.dbItem.bingshu_renascence_cost[1][1]
local i=e.dbItem.bingshu_renascence_cost[1][3]
g.spendManager:spendByInfo(h,i)
g.rewardManager:addRewardsByFixTb(f,false)
e:reborn()
FormationTipUtil:showFcTip()
if d then d()end
end
end end)
_R("game/modules/bingShu/BingShuSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BingShuItemIcon=_RS"itemIcon.BingShuItemIcon"
BingShuProxy=_RM"bingShu.BingShuProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=BingShuProxy:ins()
a:setSize(CCSize(457,160))
a:initLayout()
end
_B(_M,"initLayout",7461,"createEventTable",4196,"createTabSound",1319)
function onTouchIcon(a)
g.moduleManager.open(g.panelNameConst.bingShuPanel,{item=a.item,["type"]=0,["is_other_view"]=true})
end
function addItemHandler(a)a.proxy:sendAddBingShu(a.formationPos,a.item)end
_B(_M,"addProgressLevelStar",5602,"setData",7859,"getSkillDes",1211)
function addIcon(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=BingShuItemIcon:new()
c:setItemInfo(a.item,100)
a._itemIcon=c
a.image_frame:addChild(c)
a:addProgressLevelStar()
end
_B(_M,"addAttr",3627,"createAttribute",6882,"createLabel",7671,"dispose",2,"createInstance",239) end)
_R("game/modules/bingShu/BingShuSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
BingFuUtil=_RM"bingfu.BingFuUtil"
BingShuSelectItem=_RM"bingShu.BingShuSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.pos=c["pos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
a.cellClass=BingShuSelectItem
a.cellHeight=160
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
_B(_M,"regNote",1439,"removeNote",845,"initLayout",7425)
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("BingShuSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("BingShuSelectItem")
d.callback_close=function()a:close()end
d.formationPos=a.formationPos
d.pos=a.pos
return d
end
_B(_M,"getBagItems",3499,"getItems",7736,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.bingShuSelectPanel end end)
_R("game/modules/bingShu/bag/BagBingShuCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_bingfu_fragment_cell")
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
_R("game/modules/bingShu/bag/BagBingShuPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagBingShuProxy=_RM"bingShu.bag.BagBingShuProxy"
BagBingShuCell=_RM"bingShu.bag.BagBingShuCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagBingShuProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagBingShuPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_fragment")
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
a._listViewAdapter:regUI(a.listview,BagBingShuCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnBingFuFragment:setTitleText(lang("ui_3375"))
a.btnBingFuFragment:setTag(BagConsts.BUTTONBINGSHUFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnBingFuFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnBingFuFragment)
end
_B(_M,"onBtnCallback",1869,"update_Items",1063) end)
_R("game/modules/bingShu/bag/BagBingShuProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"getItemTbByBagType",4567,"sortBingFuFragmentBagData",6450) end)
_R("game/modules/bingShu/component/BingShuAdvanceRankAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_check_attr")
a.labelGift=a.panel:getUIByName("Label_gift")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_name"):setText(lang("ui_1858"))
a.panel:getUIByName("Label_layer_before"):setText(b["rank"]-1)
a.panel:getUIByName("Label_layer_after"):setText(b["rank"])
local d=b.rank
local e=b.item
local f,h=e:getProgressMax()
local i=clone(e.dbItem.attrProgressAddMap[h*(d-1)])
for j,k in pairs(e.dbItem.attrProgressAddAllMap[h*(d-1)])do
i[j]=(i[j]or 0)+k
end
local l=clone(e.dbItem.attrProgressAddMap[h*d])
for m,n in pairs(e.dbItem.attrProgressAddAllMap[h*d])do
l[m]=(l[m]or 0)+n
end
local o=g.attrUtil:getAttrList(l)
table.sort(o,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
for p=1,4 do
local q=o[p]
local r=a.panel:getUIByName("Image_jiantou"..p+2)
local s=a.panel:getUIByName("Label_attr_name"..p)
local t=a.panel:getUIByName("Label_attr_before"..p)
local u=a.panel:getUIByName("Label_attr_after"..p)
if q then
local v=q[1]
local w=q[2]
local x=g.databaseManager.affixReader:getName(v)
s:setText(x)
t:setText(i[v]or 0)
u:setText(w)
r:setVisible(true)
else
s:setText("")
t:setText("")
u:setText("")
r:setVisible(false)
end
end
local y=""
for z,A in ipairs(e:getAllGiftData())do
if A.level==d then
local B=g.databaseManager.herogiftReader:getRowById(A.gift_id)
y=B.name..": "..B.des
end
end
a.labelGift:setText(y)
end
_B(_M,"createInstance",239) end)
_R("game/modules/bingShu/component/BingShuAdvanceRankAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_check_cost")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)
end
a._lblItemName9=a.panel:getUIByName("Label_attr_before9")
a._lblNum9=a.panel:getUIByName("Label_attr_afte9")
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.item=b.item
local d,e=a.item:getProgressMax()
for f=1,e do
local h=a.item.dbItem.bingshu_data_id[a.rank*e+f]
local i=g.databaseManager.bingShuDataReader:getRowById(h)
local j=a.rank
if f==e then
j=j+1
end
a["_lblLevel"..f]:setText(string.format(lang("translate_2663"),j,f%e))
a["_lblItemName"..f]:setText(g.itemFactory:getRecord(i.cost1[1][2]).name)
a["_lblNum"..f]:setText("×"..i.cost1[1][3])
end
local k=a.item.dbItem.fragment_id[1][1]
local l=a.item.dbItem.progress_item_cost_number[a.rank+1]
a["_lblItemName9"]:setText(g.itemFactory:getRecord(k).name)
a["_lblNum9"]:setText("×"..l)
end
_B(_M,"createInstance",239) end)
_R("game/modules/bingShu/component/BingShuAdvanceRankAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_darkGold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
function setData(a,b)
local c=0
local d=150
local e=#b
for f=e,1,-1 do
local h=b[f]
local i,j="ecd7b7",ccc3(0xec,0xd7,0xb7)
local k=g.databaseManager.herogiftReader:getRowById(h)
local l=a:_creatLabelName(j,k["name"])
a._container:addChild(l)
local m=k.des or lang("heroFormation_2")
str1=string.format(lang("translate_2328"),b.rank or f,i,m)
local n=a:_creatLabelDes(str1)
a._container:addChild(n)
c=c+n:getTextHeight()+7
l:setPosition(ccp(35,c))
n:setPosition(ccp(d,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local o=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+o))
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
_R("game/modules/bingShu/component/BingShuAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"BingShuProxy=_RM"bingShu.BingShuProxy"BingFuAdvanceSlot=_RM"bingfu.ext.component.BingFuAdvanceSlot"BingFuAdvanceAttrs=_RM"bingfu.ext.component.BingFuAdvanceAttrs"BingShuStarCell=_RM"bingShu.component.BingShuStarCell"BingShuStarLevelCell=_RM"bingShu.component.BingShuStarLevelCell"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
function dispose(a)a:removeNote()g.assetManager:removeRes"heroStar/tishidianliang"a.panel:removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end
function ctor(a)a.proxy=BingShuProxy:ins()g.assetManager:loadRes"heroStar/tishidianliang"a:initLayout()a:regNote()end
_B(_M,"regNote",1430,"removeNote",841)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_bingshu_star"a.lb_name1=a.panel:getUIByName"Label_name1"a.lb_name2=a.panel:getUIByName"Label_name2"a.lb_num1=a.panel:getUIByName"Label_num1"a.lb_num2=a.panel:getUIByName"Label_num2"a.lb_full=a.panel:getUIByName"Label_full"a.img_gift=a.panel:getUIByName"Image_giftUnlock"a.img_gift2=a.panel:getUIByName"Image_giftUnlock2"a.lb_cost=a.panel:getUIByName"Label_wasteValue"a.lb_waste=a.panel:getUIByName"Label_waste"a.img_silver=a.panel:getUIByName"Image_silver"a.lb_require=a.panel:getUIByName"Label_condition"a.imageLevels=a.panel:getUIByName"Image_star_small"local b,c=7,7 for d=1,b do a["panelStar"..d]=a.panel:getUIByName("Panel_star"..d)a["panelStarTouch"..d]=a.panel:getUIByName("Panel_star_small_touch"..d)a["iconStar"..d]=BingShuStarCell:new()a["panelStar"..d]:addChild(a["iconStar"..d])a["iconStar"..d]:setPosition(ccp(-25,-23))end for e=1,c do a["panelLevel"..e]=a.panel:getUIByName("Panel_star_small"..e)a["panelLevelTouch"..e]=a.panel:getUIByName("Panel_star_touch"..e)a["iconLevel"..e]=BingShuStarLevelCell:new()a["iconLevel"..e]:setChosen(false)a["panelLevel"..e]:addChild(a["iconLevel"..e])a["iconLevel"..e]:setPosition(ccp(-25,-21))end a.lb_name1:setText" "a.lb_num1:setText" "a.lb_name2:setText" "a.lb_num2:setText" "g.util.addLabelStrokeHex(a.lb_waste,"5c3320")g.util.addLabelStrokeHex(a.lb_cost,"5c3320")a.bt_progress=a.panel:getUIByName"Button_progress"a.panel_herogift=a.panel:getUIByName"Panel_herogift"a.lb_herogift=a.panel:getUIByName"Label_herogift"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initSlot()end
_B(_M,"initSlot",5554)
function onLevelPanel(a,b)if b<=a.item.progress_level then return end a.selectLevel=b a:updateValue()end
function onStarPanel(a,b)g.moduleManager.open(g.panelNameConst.bingShuAdvanceRankAttrPanel,{item=a.item,rank=b})end
function createEventTable(a)local b={}b.Button_progress=function()a:onButtonProgress()end b.Image_frame1=function()a:onTouchSlot1()end b.Image_frame2=function()a:onTouchSlot2()end b.Panel_star_small_touch1=function()a:onLevelPanel(1)end b.Panel_star_small_touch2=function()a:onLevelPanel(2)end b.Panel_star_small_touch3=function()a:onLevelPanel(3)end b.Panel_star_small_touch4=function()a:onLevelPanel(4)end b.Panel_star_small_touch5=function()a:onLevelPanel(5)end b.Panel_star_small_touch6=function()a:onLevelPanel(6)end b.Panel_star_small_touch7=function()a:onLevelPanel(7)end b.Panel_star_touch1=function()a:onStarPanel(1)end b.Panel_star_touch2=function()a:onStarPanel(2)end b.Panel_star_touch3=function()a:onStarPanel(3)end b.Panel_star_touch4=function()a:onStarPanel(4)end b.Panel_star_touch5=function()a:onStarPanel(5)end b.Panel_star_touch6=function()a:onStarPanel(6)end b.Panel_star_touch7=function()a:onStarPanel(7)end return b end
_B(_M,"createTabSound",3221,"onTouchSlot1",2928,"onTouchSlot2",2929)
function onButtonProgress(a)if a.item:isCanProgress(true)==false then return end local b={}for c,d in ipairs(a.item.attrMapShow)do b[d[1]]=d[2]end local e=function()a.selectLevel=a.selectLevel+1 if a.item.progress_level==0 then a.selectLevel=1 g.moduleManager.open(g.panelNameConst.bingShuAdvanceOkPanel,{item=a.item,attr_before=b})end a:updateValue()a.bingShuPanel:updateBingShuAdvanceView()FormationTipUtil:showFcTip()end a.proxy:progressBingShu(a.item,e,a.cost_copper)end
_B(_M,"clearCellAttrs",3923)
function createCellAttrs(a)a:clearCellAttrs()a.cell_attrs=BingFuAdvanceAttrs:new(4)local b=a["panelLevel"..a.item.progress_rank+1]b:addChild(a.cell_attrs)end
_B(_M,"setItem",2668,"update",2668,"updateCopper",5463)
function updateValue(a)a.record=a.item.dbItem a.isProgressMax=a.item.progress_rank>=a.item:getProgressMax()if a.isProgressMax then a:updateValue_max()else a:updateValue_normal()end a:updateGift()end
function updateValue_normal(a)a.imageLevels:setVisible(true)local b,c=a.item:getProgressMax()a.lb_full:setVisible(a.isProgressMax)a.lb_cost:setVisible(not a.isProgressMax)a.img_silver:setVisible(not a.isProgressMax)local d=a.item.progress_rank*c+a.selectLevel a.bt_progress:setVisible(d==a.item.progress_rank*c+a.item.progress_level+1)local e=a.item.dbItem.bingshu_data_id[d]local f=g.databaseManager.bingShuDataReader:getRowById(e)a.item_id_1,a.item_id_2=f.cost1[1][2],nil local h=f.cost1[1][3]local i=0 if d%c==0 then a.item_id_2=a.record.progress_item_cost_item[d/c]i=a.record.progress_item_cost_number[d/c]end a.slot_1:addContent(a.item_id_1)a.slot_1 ._ui:setVisible(true)a.lb_num1:setVisible(true)a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))local j=g.mainData.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",j,h))local k=j<h a.slot_1:setIconOpacity(k)if k then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if i>0 then a.slot_2 ._ui:setVisible(true)a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))a.lb_name2:setVisible(true)local l=g.mainData.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",l,i))local m=l<i a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(m)a.slot_2 ._ui:setVisible(true)if m then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_name2:setVisible(false)a.lb_num2:setVisible(false)end local n=a.item:getProgressAdd(a.selectLevel-a.item.progress_level)a["iconLevel"..a.selectLevel]:setAttr(n)for o=1,b do a["iconStar"..o]:setVisible(o<=a.item.progress_rank)end for p=1,c do a["iconLevel"..p]:setLit(p<=a.item.progress_level)a["iconLevel"..p]:setChosen(p==a.selectLevel)end a:updateCopper(f.coin or 0)if a.item.reinforce_level>=f.progress_level then a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))a.lb_require:setText""else a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))a.lb_require:setText(string.format(lang"pet_4",f.progress_level))end end
function updateValue_max(a)local b=a.item.progress_rank if a.item:getProgressMax()>=b then a.lb_num1:setVisible(false)a.lb_num2:setVisible(false)a.slot_1 ._ui:setVisible(false)a.slot_2 ._ui:setVisible(false)end a.imageLevels:setVisible(false)a.lb_full:setVisible(a.isProgressMax)a.lb_cost:setVisible(not a.isProgressMax)a.img_silver:setVisible(not a.isProgressMax)local c,d=a.item:getProgressMax()for e=1,c do a["iconStar"..e]:setVisible(true)end a.lb_name1:setText" "a.lb_name2:setText" "a:updateCopper(0)a.lb_require:setText""end
function onBagChange(a)if a.panel and not a.panel:isVisible()then return end local b,c=a.item:getProgressMax()local d=a.item.progress_rank*c+a.selectLevel a.bt_progress:setVisible(d==a.item.progress_rank*c+a.item.progress_level+1)if d>=b*c then d=b*c end local e=a.item.dbItem.bingshu_data_id[d]local f=g.databaseManager.bingShuDataReader:getRowById(e)a.item_id_1,a.item_id_2=f.cost1[1][2],nil local h=f.cost1[1][3]local i=0 if d%c==0 then a.item_id_2=a.record.progress_item_cost_item[d/c]i=a.record.progress_item_cost_number[d/c]end local j=a.item.progress_rank+1 if a.item:getProgressMax()==a.item.progress_rank then a.lb_num1:setVisible(false)a.slot_1 ._ui:setVisible(false)a.lb_num2:setVisible(false)a.slot_2 ._ui:setVisible(false)return end a.slot_1:addContent(a.item_id_1)a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))local k=g.mainData.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",k,h))local l=k<h a.slot_1:setIconOpacity(l)if l then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if i>0 then a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))a.lb_name2:setVisible(true)a.slot_2 ._ui:setVisible(true)local m=g.mainData.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",m,i))local n=m<i a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(n)a.slot_2 ._ui:setVisible(true)if n then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_num2:setVisible(false)a.lb_name2:setVisible(false)end end
function updateGift(a)if a.label_giftName==nil then a.label_giftName=Label:create()a.label_giftName:setFontSize(22)a.label_giftName:setAnchorPoint(ccp(0,0))a.label_giftName:setPosition(ccp(75,-12))a.img_gift:addChild(a.label_giftName)end if a.isProgressMax then a.label_giftName:setText" "a.panel_herogift:setVisible(false)return end local b=a.item.progress_rank+1 local c=a.item:getNextProgressGift(a.item.progress_rank)local d=""local e=""if c then local f if c.type==1 then f=g.databaseManager.herogiftReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.lb_herogift:setText(f.des)else f=g.databaseManager.skillReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.lb_herogift:setText(f.short_des)end e=string.format(lang"translate_2104",f.name,b)a.label_giftName:setText(e)a.panel_herogift:setVisible(true)else a.label_giftName:setText" "a.panel_herogift:setVisible(false)end end end)
_R("game/modules/bingShu/component/BingShuGuideUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroFragmentGuideCell=_RU"itemsTipsUI.soul.components.HeroFragmentGuideCell"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
_data=nil
_B(_M,"ctor",2800,"initLayout",6053,"regNote",2,"removeNote",2,"onNote",2,"onCopyNumChange",36,"setItem",3838,"setDbItem",2673,"update",706,"cellCreater",5082,"checkStronghLink",5623,"dispose",3801) end)
_R("game/modules/bingShu/component/BingShuIconEffect",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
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
a.icon:loadTexture(string.format("%sbingshu_bigPic/%s.png",g.resPathConst.GameImage,b["big_pic"]))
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
_R("game/modules/bingShu/component/BingShuInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
BingShuItemGift=_RM"bingShu.component.attr.BingShuItemGift"
BingShuDetailInfoCell=_RM"bingShu.component.attr.BingShuDetailInfoCell"
BingShuAttrDetailCell=_RM"bingShu.component.attr.BingShuAttrDetailCell"
_B(_M,"ctor",152,"initLayout",3885)
function setItem(a,b)
a:removeItem()
a.item_attr=BingShuAttrDetailCell:new()
a.item_attr:setData(b.attrMapShow)
a.listView:pushBackCustomItem(a.item_attr)
a.item_gift=BingShuItemGift:new()
a.item_gift:setItem(b)
a.listView:pushBackCustomItem(a.item_gift)
a.item_gift=BingShuItemGift:new()
a.item_gift:setItem2(b)
a.listView:pushBackCustomItem(a.item_gift)
a.bingShuDetailInfo=BingShuDetailInfoCell:new()
a.bingShuDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.bingShuDetailInfo)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/bingShu/component/BingShuLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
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
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_bingshu_icon")
a.img_choose=a.panel:getUIByName("Image_select")
a.img_red=a.panel:getUIByName("Image_red")
a.img_slot=a.panel:getUIByName("Image_slot")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_equip=a.panel:getUIByName("Image_2")
a:addChild(a.panel)
a.frame=ImageView:create()
a.frame:ignoreContentAdaptWithSize(false)
a.img_slot:addChild(a.frame)
a.frame:setSize(CCSize(138,136))
a.frame:setPosition(ccp(50,50))
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a.img_slot:addChild(a.icon)
a.icon:setSize(CCSize(138,136))
a.icon:setPosition(ccp(50,50))
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
a.img_red:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",2659,"createTabSound",1990)
function setData(a,b,c)
super.setData(a,b,c)
a._data=g.mainData.bingShuData.bingShuMap[b]
a:setStatus()
end
_B(_M,"setStatus",7911,"checkRedPoint",651)
function setSelected(a)
a.img_choose:setVisible(true)
sendNotification(g.noteConst.NOTE_BINGSHU_ICON_SELECTED,a._data)
end
_B(_M,"cancelSelected",611,"dispose",954) end)
_R("game/modules/bingShu/component/BingShuStarCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_star_cell")
a.star=a.panel:getUIByName("Image_star")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/bingShu/component/BingShuStarLevelCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a:_initLayout()
a.attrs={}
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_star_small_cell")
a.star=a.panel:getUIByName("Image_star_small")
a.panelChoose=a.panel:getUIByName("Panel_choose")
a.line=a.panel:getUIByName("Image_1")
a.attr1=a.panel:getUIByName("Label_attr1")
a.attr2=a.panel:getUIByName("Label_attr2")
g.util.addLabelStroke(a.attr1,ccc3(0,0,0))
g.util.addLabelStroke(a.attr2,ccc3(0,0,0))
a._icon_armature=CCArmature:create("tishidianliang")
a.panelChoose:addNode(a._icon_armature)
local b=a._icon_armature:getAnimation()
b:setSpeedScale(0.5)
b:playWithIndex(0,-1,-1,1)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2)
function setAttr(a,b)a.attrs=b end
function setLit(a,b)
if b then
g.util:shader(a.star,0,true)
else
g.util:shader(a.star,1,true)
end
end
function setChosen(a,b)
a.line:setVisible(b)
a.panelChoose:setVisible(b)
if b then
a:showAttr()
else
a.attr1:setVisible(false)
a.attr2:setVisible(false)
end
end
function showAttr(a)
for b=1,2 do
if a.attrs[b]then
a["attr"..b]:setVisible(true)
local c=a.attrs[b]
local d=c[1]
local e=g.databaseManager.affixReader:getName(d)
if c[3]then e=lang("translate_1060")..e end
local f=c[2]
a["attr"..b]:setText(e..": "..f)
else
a["attr"..b]:setVisible(false)
end
end
end end)
_R("game/modules/bingShu/component/BingShuStrengthAttrs",function(...) module(...,_SU"BaseUI",_PS)
BingShuStrengthCell=_RM"bingShu.component.BingShuStrengthCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=BingShuStrengthCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/bingShu/component/BingShuStrengthCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingshu_attr_cell")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAdd=a.panel:getUIByName("Label_attrAfter")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/bingShu/component/BingShuStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BingShuProxy=_RM"bingShu.BingShuProxy"BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"BingShuStrengthAttrs=_RM"bingShu.component.BingShuStrengthAttrs"UIEffectUtil=require"ui.UIEffectUtil"
_B(_M,"dispose",4686)
function ctor(a,b,c)super.ctor(a,b,c)a.proxy=BingShuProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"dataReady",2362)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_bingshu_level"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"a.bar=a.panel:getUIByName"ProgressBar_7"a.panel_attrs=a.panel:getUIByName"Panel_attrs"a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}local b=function(b)if b and a.item:isReinforceLimit()then a.label_exp:setText(lang"ui_4147")end end a.progressBarAdapter.callback=b end
function initItem(a)if a.itemIcon and next(a.itemIcon)~=nil then for b,c in pairs(a.itemIcon)do local d=g.mainData.bagData:getNumByTempId(b)c:updateNums(d)end return end a.itemIcon={}a.itemSlot={}for e=1,2 do local f="Image_exp"..e local h=a.panel:getUIByName(f)local i=BaseItemIcon:new()local j=a.itemList[e]i:setTemplateId(j,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)local k=g.mainData.bagData:getNumByTempId(j)i:updateNums(k)h:addChild(i)a.itemIcon[j]=i a.itemSlot[j]=h end end
function createEventTable(a)local b={}b.Button_levelUpFive=function()a:onButtonLvUp(5)end b.Button_levelUp=function()a:onButtonLvUp(1)end b.Image_exp1=function()a:onTouchSlot(1)end b.Image_exp2=function()a:onTouchSlot(2)end return b end
_B(_M,"createTabSound",4181,"regNote",1430,"removeNote",841)
function onBagChange(a)if a.panel and not a.panel:isVisible()then return end if not a.itemIcon then return end for b,c in pairs(a.itemIcon)do local d=g.mainData.bagData:getNumByTempId(b)c:updateNums(d)end end
function checkBingShuLevelUpRequest(a,b)local c,d=b:isBingShuCanLevelUp()if d=="level_limit"then g.alertSuspend:showAlert(lang"translate_745")elseif d=="no_item"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
_B(_M,"playEffect",1859)
function onButtonLvUp(a,b)if a.isBtnAvailable==true then if a:checkBingShuLevelUpRequest(a.item)==false then return end local c,d,e=a.item:getReinforceExp()if d>=e then b=0 end local f=function(b)a:onLvUp(b)end a.isBtnAvailable=false a.proxy:reinforceBingShu(a.item,b,f)end end
function onLvUp(a,b)a.isBtnAvailable=true local c=b.info.level-a.v1 local d=b.item local e={}local f=a.item:getReinforceExp()local g=a.item:getReinforceAdd(f)local h=a.item:getReinforceAdd(f-c)for i,j in ipairs(a.item.dbItem.base_ids)do g[i][2]=g[i][2]-h[i][2]table.insert(e,g[i])end local k=function()a.bingShuPanel:onLevelUp(c,e)end a:playEffect(k,d)a:updateValue(true)end
_B(_M,"onTouchSlot",4017,"setItem",4505,"clearCellAttrs",4323)
function createCellAttrs(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=BingShuStrengthAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)end
_B(_M,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221)
function updateValue(a,b)a:createCellAttrs()if false and b then local c,d,e=a:getHistoryExpInfo()local f,h,i=a.item:getReinforceExp()local j=a:getProgressExpMap(c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(string.format("%s/%s",h,i))a:setHistoryExpInfo()else local m,n,o=a.item:getReinforceExp()a:setHistoryExpInfo()a.label_level:setText(m)a.label_exp:setText(string.format("%s/%s",n,o))a.bar:setPercent(n/o*100)end local p if not a.item:isReinforceLimit()then p=a.item:getReinforceAdd(1)else a.label_exp:setText(lang"ui_4147")end for q,r in ipairs(a.item.dbItem.base_ids)do local s=a.cell_attrs["cell"..q].lb_attrName local t=a.cell_attrs["cell"..q].lb_attr local u=a.cell_attrs["cell"..q].lb_attrAdd local v=g.databaseManager.affixReader:getName(r[1])s:setText(string.format("%s:",v))for w,x in pairs(a.item.attrMapShow)do if x[1]==r[1]then t:setText(x[2])end end if p then u:setText(string.format("+%s",p[q][2]))else u:setText" "end end end
_B(_M,"getProgressExpMap",3966)
if not _patchedRecheck4LoadRes_scripts_game_modules_bingShu_component_BingShuStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_bingShu_component_BingShuStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/modules/bingShu/component/attr/BingShuAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=45
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_bingfu_attr_in")
a.panel_title=a.panel:getUIByName("Panel_attr_title")
a:addChild(a.panel)
end
_B(_M,"setData",7642,"createLabel",7732) end)
_R("game/modules/bingShu/component/attr/BingShuDetailInfoCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_BagDesCell")
a.panel_title=a.panel:getUIByName("Panel_show")
a.lb_desc=a.panel:getUIByName("Label_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setItem",1499,"setDbItem",1244) end)
_R("game/modules/bingShu/component/attr/BingShuItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",6798)
function setItem(a,b)
a.gift_data=b:getGiftData()
a.progress_rank=b.progress_rank
a.isActivate=b.isActivate
a:_initGift()
end
function setItem2(a,b)
a.gift_data=b:getGiftData2()
a.progress_rank=b.progress_rank
a.isActivate=b.isActivate
a:_initGift(2)
end
_B(_M,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6129)
function _initGift(a,b)
b=b or 1
a._container:removeAllChildrenWithCleanup(true)
local c=a.gift_data
local d=-1
for e,f in ipairs(c)do
if a.progress_rank>=f.level and a.progress_rank>d then
d=f.level
end
end
local h=0
local i=150
local j=a:_getGiftNum()
if(j==0)then
local k=Label:create()
k:setColor(ccc3(0xec,0xd7,0xb7))
k:setFontSize(22)
k:setAnchorPoint(ccp(0.5,1))
a._container:addChild(k)
k:setText(lang("translate_2664"))
h=h+35
k:setPosition(ccp(225,h))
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
x:setPosition(ccp(35,h))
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
_R("game/modules/bingShu/component/attr/BingShuMainItemGift",function(...) module(...,_SM"bingShu.component.attr.BingShuItemGift",_PS)
_B(_M,"initLayout",6797) end)
