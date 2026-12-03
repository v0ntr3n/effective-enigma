local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/equipmentStore/EquipmentStoreAllAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
EquipmentStoreConst=_RM"equipmentStore.EquipmentStoreConst"
EquipmentStoreAllAttrCell=_RM"equipmentStore.cell.EquipmentStoreAllAttrCell"
EquipmentStoreGiftCell=_RM"equipmentStore.cell.EquipmentStoreGiftCell"
EquipmentStoreAttrTitleCell=_RM"equipmentStore.cell.EquipmentStoreAttrTitleCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function getName(a)return g.panelNameConst.equipmentStoreAllAttrPanel end
_B(_M,"dispose",1684,"regNoter",2,"removeNoter",2)
function ctor(a,b,c)
super.ctor(a)
a.proxy=EquipmentStoreProxy:ins()
a:dataReady()
end
function dataReady(a)
a:loadRes()
a:_initLayout()
a:regNoter()
a:panelReady()
end
_B(_M,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_attrs_look")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
a:refreshPanel()
a:setOutSideClose(true)
end
_B(_M,"createTabEvent",533,"createTabSound",533,"initPanel",2)
function _creatCell(a,b,c)
local d=c
local e=c.dataType
if e==EquipmentStoreConst.ATTR_DATA_TYPE.ATTR_DATA then
local f=EquipmentStoreAllAttrCell:new()
f:setData(c,b)
return f
elseif e==EquipmentStoreConst.ATTR_DATA_TYPE.GIFT_DATA then
local g=EquipmentStoreGiftCell:new()
g:setContentSize(CCSize(g:getContentSize().width,80))
g:setData(c,b)
return g
elseif e==EquipmentStoreConst.ATTR_DATA_TYPE.ATTR_TITLE
or e==EquipmentStoreConst.ATTR_DATA_TYPE.GIFT_TITLE then
local h=EquipmentStoreAttrTitleCell:new()
h:setData(c,b)
return h
end
end
function refreshPanel(a)
local b=a.proxy:getTotalAttrList()
for c,d in ipairs(b)do
local e=a:_creatCell(c,d)
a.ListView_tupodesc:pushBackCustomItem(e)
end
end end)
_R("game/modules/equipmentStore/EquipmentStoreConst",function(...) module(...,const,_PS)
ATTR_DATA_TYPE={
ATTR_DATA=1,
GIFT_DATA=2,
ATTR_TITLE=3,
GIFT_TITLE=4,
}
ONE_KEY_CODE={
SUCCESS=0,
UN_USEFUL=1,
TODAY_EXP_MAX=2,
}
GET_ITEM_CODE={
SUCCESS=0,
UN_USEFUL=1,
} end)
_R("game/modules/equipmentStore/EquipmentStoreMainPanel",function(...) module(...,_SU"BasePanel",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
EquipmentStoreAttrCell=_RM"equipmentStore.cell.EquipmentStoreAttrCell"
EquipmentStoreGiftCell=_RM"equipmentStore.cell.EquipmentStoreGiftCell"
EquipmentStoreMateriaCell=_RM"equipmentStore.cell.EquipmentStoreMateriaCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
PageNavigator=_RU"PageNavigatorUI"
UIEffectUtil=_RU"UIEffectUtil"
function getName(a)return g.panelNameConst.equipmentStoreMainPanel end
function dispose(a)
a:removeNoter()
a:removeRes()
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
super.dispose(a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_EQUIPMENT_ITEM_SELECTED,a.select_item,a)
regNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL,a.refreshPanel,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.regBagDataChange,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_EQUIPMENT_ITEM_SELECTED,a)then
removeNotification(g.noteConst.NOTE_EQUIPMENT_ITEM_SELECTED,a)
end
if hasNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL,a)then
removeNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL,a)
end
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
end
function ctor(a,b,c)
super.ctor(a)
a.proxy=EquipmentStoreProxy:ins()
g.mainData.equipmentStoreData:resetState()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:loadRes()
a:addNoter()
a:_initLayout()
a:panelReady()
g.mainData.equipmentStoreData:setFirstFlag()
end
_B(_M,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addEffect()
a:initPanel()
a:refreshPanel()
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_help"]=function()a:helpHandler()end
b["Button_attrs_look"]=function()a:attrsLookHandler()end
b["Button_automelting"]=function()a:levelStageHandler()end
b["Button_melting"]=function()a:levelUpHandler()end
b["Button_onekey_level"]=function()a:autolevelUpHandler()end
b["Image_select_item_1"]=function()a:onTouchSlot()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_help"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_attrs_look"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_automelting"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_melting"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_onekey_level"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Image_select_item_1"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function initPanel(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_att_show,nil,80,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.Button_material_left,a.Button_material_right,a.lb_material_tips,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewPageAdapter=ListViewWithPageNavigatorAdapter:new()
a._listViewPageAdapter:regInfo(a.ListView_material,a._pageNavigator,1,EquipmentStoreMateriaCell,390)
a._listViewPageAdapter:setTouchMovedEnabled(false)
a._listViewPageAdapter:regCb(function()
if a.proxy.currentSelectItem then
a.proxy.currentSelectItem=nil
a:refreshSelectItem()
end
end)
a.Label_select_tips_1:setText("0/0")
g.util.addLabelStroke(a.Label_arsenal_lv_num,ccc3(0x42,0x1f,0x1b))
end
function addEffect(a,b)
local c=g.mainData.equipmentStoreData:getDbDataById(g.mainData.equipmentStoreData.curDbId)
local d=ImageView:create()
d:loadTexture(string.format("res/gameImage/arms_lh/%s.png",c.arms_lh))
a.Panel_arsenal_list:addChild(d)
end
function cellCreaterFunc(a)
local b=g.mainData.equipmentStoreData
if b:isNextAdavance()then
local c=EquipmentStoreGiftCell:new()
c:setCellType("EquipmentStoreGiftCell")
return c
else
local d=EquipmentStoreAttrCell:new()
d:setCellType("EquipmentStoreAttrCell")
return d
end
end
function refreshPanel(a)
a:refreshBtn()
a:addEffect()
a:refreshExp()
a:refreshLabel()
a:refreshAttrList()
a:refreshCostItemList()
end
function refreshAttrList(a)
if not g.mainData.equipmentStoreData:isCurMax()then
local b=g.mainData.equipmentStoreData
if b:isNextAdavance()then
local c=a.proxy:getCurIdGiftList()
a._listViewAdapter:resetData(c)
else
local d=a.proxy:getCurIdAttList()
a._listViewAdapter:resetData(d)
end
else
a.ListView_att_show:setVisible(false)
end
end
function regBagDataChange(a)a:refreshCostItemList()a.proxy.defaultSelectItemData=nil end
function refreshCostItemList(a)
a.proxy.currentSelectItem=nil
if not g.mainData.equipmentStoreData:isCurMax()then
a:refreshMaterial()
a:refreshSelectItem()
a.Image_level_max:setVisible(false)
else
a.Image_material_bg:setVisible(false)
a.Panel_select_bg:setVisible(false)
a.Button_onekey_level:setVisible(false)
a.Button_automelting:setVisible(false)
a.Button_melting:setVisible(false)
a.Image_getway:setVisible(false)
a.Image_level_max:setVisible(true)
end
end
function refreshBtn(a)
local b=g.mainData.equipmentStoreData
a.Button_automelting:setVisible(b:isNextAdavance())
a.Button_melting:setVisible(not b:isNextAdavance())
a.Button_onekey_level:setVisible(not b:isNextAdavance())
end
function refreshLabel(a)
local b=g.mainData.equipmentStoreData
a.Label_arsenal_lv_num:setText(b:getDbDataById(b.curDbId).name)
a.Label_joss_name:setText(b:getDbDataById(b.curDbId).arms_name)
a.Label_level_now:setText(b:getDbDataById(b.curDbId).name)
if not g.mainData.equipmentStoreData:isCurMax()then
a.Label_level_next:setText(b:getDbDataById(b.nextDbId).name)
else
a.Label_level_next:setVisible(false)
a.Image_level_line:setVisible(false)
end
end
function refreshExp(a)
local b=g.mainData.equipmentStoreData
if not g.mainData.equipmentStoreData:isCurMax()then
local c,d=b:getCurLevelTotalExp()
local e=b:getNextLevelNeedExp()
if b:isNextAdavance()then
a.Label_arsenal_exp_name_1:setText("")
a.Label_arsenal_exp_name:setText("MAX")
a.ProgressBar_arsenal_exp:setPercent(100)
else
a.Label_arsenal_exp_name_1:setText(d)
a.Label_arsenal_exp_name:setText(string.format("/%d",e))
a.ProgressBar_arsenal_exp:setPercent(d/e*100)
end
else
a.Label_arsenal_exp_name_1:setText("")
a.Label_arsenal_exp_name:setText("MAX")
a.ProgressBar_arsenal_exp:setPercent(100)
end
end
function refreshMaterial(a)
local b=a.proxy:getPageData()
a.material_num=#b
a._listViewPageAdapter:refreshData(b)
end
function defaultSelect(a,b)
local c=1
local d=1
if b then
local e=a.proxy:getPageData()
for f,g in ipairs(e)do
for h,i in ipairs(g.items)do
if i.tid==b.tid then
c=h
d=f
return c,d
end
end
end
end
return c,d
end
function refreshSelectItem(a)
if a.proxy.currentSelectItem then
a.Image_getway:setVisible(false)
else
a.Image_getway:setVisible(true)
end
if not a.proxy.currentSelectItem then
a.Image_select_item_1:removeAllChildrenWithCleanup(true)
if not g.mainData.equipmentStoreData:isCurMax()and g.mainData.equipmentStoreData:isNextAdavance()then
a.Label_select_tips_1:setColor(ccc3(252,57,10))
local b=a.proxy:getNeedNumForUpStage()
a.Label_select_tips_1:setText(string.format("0/%d",b))
else
if g.mainData.equipmentStoreData:isTodayMaxExp()then
a.Label_select_tips_1:setColor(ccc3(255,248,208))
a.Label_select_tips_1:setText(lang("translate_3035"))
else
a.Label_select_tips_1:setColor(ccc3(255,248,208))
a.Label_select_tips_1:setText("0/0")
end
end
end
end
function select_item(a,b)local c=b.data a:addCostItem(c)end
function addCostItem(a,b)
local c=b.data
if a.Image_select_item_1 then
a.Image_select_item_1:removeAllChildrenWithCleanup(true)
end
if a.proxy.currentSelectItem then
a.Image_getway:setVisible(false)
else
a.Image_getway:setVisible(true)
end
local d=g.priceIconFactory:createIconById(c.resType,c.tid,c.num,g.priceTypeConst.TYPE_4,true,nil,false)
a.Image_select_item_1:addChild(d)
d:setAnchorPoint(ccp(0.5,0.5))
if not g.mainData.equipmentStoreData:isCurMax()then
local e=0
local f=b.curPageNum
if not g.mainData.equipmentStoreData:isNextAdavance()then
f=c.num
end
if g.mainData.equipmentStoreData:isNextAdavance()then
e=a.proxy:getNeedNumForUpStage()
if e>f then
a.Label_select_tips_1:setColor(ccc3(252,57,10))
else
a.Label_select_tips_1:setColor(ccc3(255,248,208))
end
else
e=a.proxy:getNeedNumByItemTplId(c.tid)
a.Label_select_tips_1:setColor(ccc3(255,248,208))
end
local h=b.curPageNum
if b.curPageNum>e then
h=e
end
a.Label_select_tips_1:setText(string.format("%d/%d",h,e))
if g.mainData.equipmentStoreData:isTodayMaxExp()then
a.Label_select_tips_1:setColor(ccc3(255,248,208))
a.Label_select_tips_1:setText(lang("translate_3035"))
end
end
end
function onTouchSlot(a)
local b=a.proxy:getCurSelectItemData()
if b then
if b.resType==4 then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b.tid})
end
end
end
function helpHandler(a)g.moduleManager.open(g.panelNameConst.introductionPanel,85)end
function attrsLookHandler(a)
g.moduleManager.open(g.panelNameConst.equipmentStoreAllAttrPanel)
end
function levelUpHandler(a)
if not a.proxy.currentSelectItem then
g.tipsManager:showTextTips(lang("translate_3036"))
return
end
local b=a.proxy.currentSelectItem.data
a.proxy.defaultSelectItemData=b
local c=a.proxy:getNeedNumByItemTplId(b.tid)
if b.num<=0 then
g.tipsManager:showTextTips(lang("translate_3037"))
return
end
if g.mainData.equipmentStoreData:isTodayMaxExp()then
g.tipsManager:showTextTips(lang("translate_3038"))
return
end
if a.proxy:isForceUpLv()then
a.proxy:openForceUpLevel(false)
else
local d=function()
a.proxy:sendUpLevel()
end
a.proxy:checkUseful(b,a.proxy.currentSelectItem.curPageNum,d)
end
end
function levelStageHandler(a)
if not a.proxy.currentSelectItem then
g.tipsManager:showTextTips(lang("translate_3039"))
return
end
local b=a.proxy.currentSelectItem.data
local c=a.proxy:getNeedNumForUpStage()
if c>b.num then
g.tipsManager:showTextTips(lang("translate_3040"))
return
end
a.proxy:sendUpStage()
end
function autolevelUpHandler(a)
if#g.mainData.equipmentStoreData:getBagItems()<1 then
g.tipsManager:showTextTips(lang("translate_3041"))
return
end
if g.mainData.equipmentStoreData:isTodayMaxExp()then
g.tipsManager:showTextTips(lang("translate_3038"))
return
end
if a.proxy:isForceUpLv(true)then
a.proxy:openForceUpLevel(true)
else
a.proxy:sendGetOneKeyItem()
end
end end)
_R("game/modules/equipmentStore/EquipmentStoreProxy",function(...) module(...,_SC"BaseProxy",_PS)
EquipmentStoreMateriaItem=_RM"equipmentStore.struct.EquipmentStoreMateriaItem"
EquipmentStoreConst=_RM"equipmentStore.EquipmentStoreConst"
currentSelectItem=nil
defaultSelectItemData=nil
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.equipmentStoreData,g.mainData.bagData}end
function checkUseful(a,b,c,d)
g.network:sendMsg(
g.netConst.CS_EQUIPMENTSTORE_CHECKUSEFUL,
function(e,f)
a:onCheckUseful(e,{{name=b.dbItem.name,num=c}},d)
end,
{b.tid}
)
end
function onCheckUseful(a,b,c,d)
local e={isUseful=b,callback=d}
if b then
local f=""
for h,i in ipairs(c)do
f=string.format("%s%s*%d",f,i.name,i.num)
if h~=#c then
f=f..","
end
end
e["tips"]=string.format(lang("translate_3042"),f)
else
e["tips"]=lang("translate_3043")
end
g.moduleManager.open(g.panelNameConst.equipmentStoreConfirmPanel,e)
end
function openForceUpLevel(a,b)
local c
if b then
c=a:getMinUpLvExpItem()
else
c=a.currentSelectItem.data
end
local d={}
d["tips"]=string.format(lang("translate_3044"),c.dbItem.name,1)
d["callBack"]=function()a:sendForceUpLevel(b)end
g.moduleManager.open(g.panelNameConst.equipmentStoreForceLvPanel,d)
end
function sendForceUpLevel(a,b)
local c
if b then
c=a:getMinUpLvExpItem()
else
c=a.currentSelectItem.data
end
local d=a:getIndexByItemId(c.tid)
local e={d}
g.network:sendMsg(
g.netConst.CS_EQUIPMENTSTORE_FORCELVUP,
function(b,d)
local e=a:getItemArrByItemTplId(c.tid)
local f=1*e[3]
if g.mainData.equipmentStoreData:isTodayMaxExp(f)then
f=g.mainData.equipmentStoreData:getTodayDisMaxExp()
end
g.mainData.equipmentStoreData:fixData(f)
sendNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL)
end,
e
)
end
function sendUpLevel(a,b,c)
local d=a.currentSelectItem.data
local e=a.currentSelectItem.curPageNum
local f=a:getIndexByItemId(d.tid)
local h={f,e}
g.network:sendMsg(
g.netConst.CS_EQUIPMENTSTORE_LEVELUP,
function(b,c)
if b=="ok"then
local f=a:getItemArrByItemTplId(d.tid)
local h=e*f[3]
g.mainData.equipmentStoreData:addExp(h)
if g.mainData.equipmentStoreData:isUpLevel()then
g.moduleManager.open(g.panelNameConst.equipmentStoreLevelUpPanel)
end
sendNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL)
end
end,
h
)
end
function sendUpStage(a)
local b=a.currentSelectItem.data
local c=a:getNeedNumForUpStage()
local d={}
g.network:sendMsg(
g.netConst.CS_EQUIPMENTSTORE_RANKUP,
function(b,c)
if b=="ok"then
local d=a:getNeedTypeForUpStage()
g.mainData.equipmentStoreData.cur_stage=g.mainData.equipmentStoreData.cur_stage+1
g.mainData.equipmentStoreData:fixData()
g.moduleManager.open(g.panelNameConst.equipmentStoreStageUpPanel)
sendNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL)
end
end,
d
)
end
function sendGetOneKeyItem(a)
local b={}
g.network:sendMsg(
g.netConst.CS_EQUIPMENTSTORE_GETONEKEYLVUPITEM,
function(b,c)
if b.ret==EquipmentStoreConst.GET_ITEM_CODE.SUCCESS then
local d=b.useItem
local e={}
for f,h in pairs(d)do
local i=g.itemFactory:getRecord(tonumber(f))
local j={}
j["name"]=i.name
j["num"]=h
table.insert(e,j)
end
a:onCheckUseful(true,e,function()a:sendOneKeyLvUp()end)
elseif b.ret==EquipmentStoreConst.GET_ITEM_CODE.UN_USEFUL then
a:onCheckUseful(false)
end
end,
b
)
end
function sendOneKeyLvUp(a)
local b={}
g.network:sendMsg(
g.netConst.CS_EQUIPMENTSTORE_ONEKEYLVUP,
function(b,c)
if b.ret==EquipmentStoreConst.ONE_KEY_CODE.SUCCESS then
g.mainData.equipmentStoreData:addExp(b.expAdd)
if g.mainData.equipmentStoreData:isUpLevel()then
g.moduleManager.open(g.panelNameConst.equipmentStoreLevelUpPanel)
end
sendNotification(g.noteConst.NOTE_EQUIPMENT_REFRESH_PANEL)
elseif b.ret==EquipmentStoreConst.ONE_KEY_CODE.UN_USEFUL then
a:onCheckUseful(false)
end
end,
b
)
end
_B(_M,"getAttrValue",4230)
function getTotalNumByAttrId(a,b)
local c=g.mainData.equipmentStoreData
local d=c:getAllDbData()
local e=0
for f,h in ipairs(d)do
if h.id<=c.curDbId then
local i=h.level_all_atts
if i~=0 then
for j,k in ipairs(i)do
if k~=0 then
if k[1]==b then
local l=a:getAttrValue(k[1],k[2])
e=e+l
end
end
end
end
end
end
return e
end
function getTotalAttrList(a)
local b=g.mainData.equipmentStoreData
local c=b:getAllDbData()
local d={}
for e,f in ipairs(c)do
local h=f.level_all_atts
if h~=0 then
for i,j in ipairs(h)do
if j~=0 and j[1]then
d[j[1]]=1
end
end
end
end
local k={}
table.insert(k,{image="public_word_shuxing",dataType=EquipmentStoreConst.ATTR_DATA_TYPE.ATTR_TITLE})
for l,m in pairs(d)do
local n=a:getTotalNumByAttrId(l)
local o=g.databaseManager.affixReader:getName(l)
if(g.databaseManager.affixReader:getRowById(l)["type"]==2)then
n=n.."%"
end
table.insert(k,{name=o,totalValue=n,dataType=EquipmentStoreConst.ATTR_DATA_TYPE.ATTR_DATA})
end
table.insert(k,{image="public_word_tianfu",dataType=EquipmentStoreConst.ATTR_DATA_TYPE.GIFT_TITLE})
for p,q in ipairs(c)do
if q.id<=b.curDbId then
if q.advanced_gift then
table.insert(k,{gift_id=q.advanced_gift,dataType=EquipmentStoreConst.ATTR_DATA_TYPE.GIFT_DATA})
end
end
end
return k
end
function getCurIdAttList(a)
local b=g.mainData.equipmentStoreData
local c=b:getDbDataById(b.curDbId)
local d=b:getDbDataById(b.nextDbId)
local e=c.level_all_atts
local f=d.level_all_atts
local h={}
for i,j in ipairs(f)do
if j~=0 and j[1]then
local k=a:getTotalNumByAttrId(j[1])
local l=g.databaseManager.affixReader:getName(j[1])
local m=g.databaseManager.affixReader:getShowValue(j[1],j[2])
local n=EquipmentStoreConst.ATTR_DATA_TYPE.ATTR_DATA
if(g.databaseManager.affixReader:getRowById(j[1])["type"]==2)then
k=k.."%"
end
table.insert(h,{name=l,totalValue=k,addValue=m})
end
end
return h
end
function getCurIdGiftList(a)
local b=g.mainData.equipmentStoreData
local c=b:getDbDataById(b.nextDbId)
local d=c.advanced_gift
local e={gift_id=d,dataType=EquipmentStoreConst.ATTR_DATA_TYPE.GIFT_DATA}
return{e}
end
function getAttrNumByDbId(a,b,c,d)
local e=g.mainData.equipmentStoreData
local f=e:getAllDbData()
local h=0
for i,j in ipairs(f)do
if j.id>c and j.id<=d then
local k=j.level_all_atts
if k~=0 then
for l,m in ipairs(k)do
if m~=0 then
if m[1]==b then
local n=a:getAttrValue(m[1],m[2])
h=h+n
end
end
end
end
end
end
return h
end
function getUpgradeAttrList(a)
local b=g.mainData.equipmentStoreData
local c={}
if b:isUpLevel()then
local d=b:getAllDbData()
local e=b:upLevelChangeIds()
local f={}
for h,i in ipairs(d)do
if i.id>e[1]and i.id<=e[2]then
local j=i.level_all_atts
if j~=0 then
for k,l in ipairs(j)do
if l[1]then
f[l[1]]=1
end
end
end
end
end
for m,n in pairs(f)do
local o=a:getAttrNumByDbId(m,1,e[1])
local p=a:getAttrNumByDbId(m,1,e[2])
local q=g.databaseManager.affixReader:getName(m)
local r=p-o
local s=g.databaseManager.affixReader:getShowValue(m,r)
if(g.databaseManager.affixReader:getRowById(m)["type"]==2)then
o=o.."%"
p=p.."%"
end
table.insert(c,{name=q,beforeTotal=o,afterTotal=p,addValue=s})
end
end
return c
end
function getCurSelectItemId(a)
local b=nil
if a.currentSelectItem then
b=a.currentSelectItem.data.tid
else
b=(g.mainData.equipmentStoreData:isNextAdavance()and{19091}or{19090})[1]
end
return b
end
function getCurSelectItemData(a)
local b=nil
if a.currentSelectItem then
b=a.currentSelectItem.data
end
return b
end
function getPageData(a)
local b=g.mainData.equipmentStoreData
local c=b:getDbDataById(b.curDbId)
local d=b:getDbDataById(b.nextDbId)
local e={}
local f={}
local h=b:getBagItems()
for i,j in ipairs(h)do
table.insert(f,j)
if#f==4 then
table.insert(e,{items=f})
f={}
end
end
if#f>0 then
table.insert(e,{items=f})
f=nil
end
return e
end
function getNeedNumByItemTplId(a,b)
local c=g.mainData.equipmentStoreData
local d=c.cur_config
local e=c:getDbDataById(c.nextDbId)
local f=a:getItemArrByItemTplId(b)
local h,i=c:getCurLevelTotalExp()
local j=d.arms_exp_limit-c.todayExp
local k=c:getNextAdvancedExp()
local l=((j>=k)and{k}or{j})[1]
local m=0
if j>=k then
m=math.ceil(l/f[3])
else
m=math.ceil(l/f[3])
end
return m
end
function getItemArrByItemTplId(a,b)
local c=g.mainData.equipmentStoreData
local d=c.cur_config
local e=d.level_cost
local f={}
for h,i in ipairs(e)do
if i[2]==b then
f=i
end
end
return f
end
function getNeedNumForUpStage(a)
local b=g.mainData.equipmentStoreData
local c=b:getDbDataById(b.nextDbId)
local d=c.advanced_cost
return d[1][3]
end
function getNeedTypeForUpStage(a)
local b=g.mainData.equipmentStoreData
local c=b:getDbDataById(b.nextDbId)
local d=c.advanced_cost
return d[1][1]
end
function getIndexByItemId(a,b)
local c=g.mainData.equipmentStoreData
local d=c.cur_config
local e=d.level_cost
local f=1
for h,i in ipairs(e)do
if i[2]==b then
f=h
end
end
return f
end
_B(_M,"getMinUpLvExp",2)
function getMinUpLvExpItem(a)
local b=g.mainData.equipmentStoreData:getBagItems()
local c=nil
if#b>0 then
c=b[1]
for d,e in ipairs(b)do
if c.exp>e.exp then
c=e
end
end
end
return c
end
function isForceUpLv(a,b)
local c=false
if b then
local d=a:getMinUpLvExpItem()
local e=g.mainData.equipmentStoreData:isTodayMaxExp(d.exp)
c=(not g.mainData.equipmentStoreData:isTodayMaxExp())and e
else
local f=a.currentSelectItem.data
local h=a:getNeedNumByItemTplId(f.tid)
c=(not g.mainData.equipmentStoreData:isTodayMaxExp())and h==0
end
return c
end end)
_R("game/modules/equipmentStore/cell/EquipmentStoreAllAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
_B(_M,"ctor",1757,"_initProxy",714)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_attrs_look_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
a.Label_attrs_num:setText(string.format("%s:        %d",b.name,b.totalValue))
a:setSize(CCSize(a.Label_attrs_num:getSize().width,a.Label_attrs_num:getSize().height+10))
end
_B(_M,"createInstance",239) end)
_R("game/modules/equipmentStore/cell/EquipmentStoreAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
_B(_M,"ctor",1757,"_initProxy",714)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
a.Label_attrName_1:setText(b.name)
a.Label_attrBefore_2:setText(b.totalValue)
a.Label_num_3:setText(b.addValue)
end end)
_R("game/modules/equipmentStore/cell/EquipmentStoreAttrTitleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
_B(_M,"ctor",1757,"_initProxy",714)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_attrs_title_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
a.Image_title:loadTexture(g.resPathConst.PublicWordSource..b.image..".png")
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height+10))
end
_B(_M,"createInstance",239) end)
_R("game/modules/equipmentStore/cell/EquipmentStoreGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
_B(_M,"ctor",1757,"_initProxy",714)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_cell_gift")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function setData(a,b,c)
super.setData(a,b)
local d=g.databaseManager.herogiftReader:getRowById(b.gift_id)
a.Label_title:setText(d.name)
a.Label_tips:setText(d.des)
local e=a.Label_title:getSize()
local f=a.Label_tips:getSize()
local h=((e.width>f.width)and{e.width}or{f.width})[1]
local i=e.height+f.height
a:setSize(CCSize(h,i+10))
end
_B(_M,"createInstance",239) end)
_R("game/modules/equipmentStore/cell/EquipmentStoreMateriaCell",function(...) module(...,_SU"BaseListViewCell",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
_B(_M,"ctor",1757)
function _initProxy(a)a.proxy=EquipmentStoreProxy:ins()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_material_item")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
for b=1,5 do
a["img_material"..b]=a.panel:getUIByName("Image_material"..b)
a["img_material_on"..b]=a.panel:getUIByName("Image_material_on"..b)
end
if a.effectSprite==nil then
a.effectSprite=a:createEffect("zhuangbeiTX_cheng_taozhuang","formation/")
a.effectSprite:play()
a.effectSprite:setScale(0.9)
end
a:addNode(a.effectSprite)
end
function setData(a,b,c)
super.setData(a,b)
a._data=b
a._items=b.items
a._page_index=c
a:_clear()
a:_initData(b.items)
end
function clearData(a)a.data=nil a._index=nil end
_B(_M,"_clear",5633)
function _initData(a,b)
for c,d in ipairs(b)do
a["img_material"..c]:setVisible(true)
a:addItemIcon(d,c)
end
a.effectSprite:setVisible(false)
end
function checkSelect(a)
if a.proxy.currentSelectItem then
return a.proxy.currentSelectItem.index
else
return nil
end
end
function addItemIcon(a,b,c)
if a["itemIcon"..c]then
a["itemIcon"..c]:removeFromParentAndCleanup(true)
a["itemIcon"..c]=nil
end
a["itemIcon"..c]=g.priceIconFactory:createIconById(b.resType,b.tid,b.num,g.priceTypeConst.TYPE_4,true,nil,false)
a["img_material"..c]:addChild(a["itemIcon"..c])
a["itemIcon"..c]:setAnchorPoint(ccp(0.5,0.5))
a["itemIcon"..c]:setTouchEnabled(true)
a["itemIcon"..c]:addTouchEventListener(function(b,d)a:iconSelected(b,d,c)end)
end
function iconSelected(a,b,c,d)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
a._index=d
if a.proxy.currentSelectItem==a._items[d]then return end
a.effectSprite:setVisible(true)
a.effectSprite:setPosition(ccp(a["img_material_on"..d]:getPosition()))
for e=1,5 do
if e==d then
a["img_material_on"..e]:setVisible(true)
else
a["img_material_on"..e]:setVisible(false)
end
end
local f=g.mainData.equipmentStoreData
if not f:isNextAdavance()then
if a._items[d].num>0 then
local h=a.proxy:getNeedNumByItemTplId(a._items[d].tid)
if h<=0 then
a.proxy.currentSelectItem={index=d,page_index=a._page_index,data=a._items[d],curPageNum=0}
sendNotification(g.noteConst.NOTE_EQUIPMENT_ITEM_SELECTED,{index=d,page_index=a._page_index,data=a._items[d],curPageNum=0})
return
end
g.moduleManager.open(g.panelNameConst.baseItemBatchUsePanel,{
data=a._items[d].tid,use_max=h,
cb=function(b)
a.proxy.currentSelectItem={index=d,page_index=a._page_index,data=a._items[d],curPageNum=b}
sendNotification(g.noteConst.NOTE_EQUIPMENT_ITEM_SELECTED,{index=d,page_index=a._page_index,data=a._items[d],curPageNum=b})
g.moduleManager.close(g.panelNameConst.baseItemBatchUsePanel)
end})
end
end
local i=((a._items[d].num<=0)and{0}or{1})[1]
a.proxy.currentSelectItem={index=d,page_index=a._page_index,data=a._items[d],curPageNum=i}
sendNotification(g.noteConst.NOTE_EQUIPMENT_ITEM_SELECTED,{index=d,page_index=a._page_index,data=a._items[d],curPageNum=i})
end
end
_B(_M,"createEffect",4733,"dispose",4917) end)
_R("game/modules/equipmentStore/panel/EquipmentStoreConfirmPanel",function(...) module(...,_SU"BasePanel",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
EquipmentStoreConst=_RM"equipmentStore.EquipmentStoreConst"
function getName(a)return g.panelNameConst.equipmentStoreConfirmPanel end
_B(_M,"dispose",1684,"regNoter",2,"removeNoter",2,"ctor",3866,"dataReady",2361,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_tips1")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
a:setOutSideClose(true)
end
function createTabEvent(a)
local b={}
b["Button_qvxiao"]=function()a:close()end
b["Button_queding"]=function()a:sureHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_qvxiao"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_queding"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function initPanel(a)
a.Label_tips_tex:setText(a.data.tips)
if a.data.isUseful then
a.Button_qvxiao:setVisible(true)
else
a.Button_qvxiao:setVisible(false)
local b=a.Image_tips_bg:getContentSize()
a.Button_queding:setPositionX(0)
end
end
_B(_M,"cancelHandler",143)
function sureHandler(a)
if a.data.isUseful then
if a.data.callback then a.data.callback()end
a:close()
else
a:close()
end
end end)
_R("game/modules/equipmentStore/panel/EquipmentStoreForceLvPanel",function(...) module(...,_SU"BasePanel",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
EquipmentStoreConst=_RM"equipmentStore.EquipmentStoreConst"
function getName(a)return g.panelNameConst.equipmentStoreForceLvPanel end
_B(_M,"dispose",1684,"regNoter",2,"removeNoter",2,"ctor",3866,"dataReady",2361,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_arsenal_tips2")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
a:setOutSideClose(true)
end
function createTabEvent(a)
local b={}
b["Button_qvxiao_1"]=function()a:close()end
b["Button_queding_1"]=function()a:sureHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_qvxiao_1"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_queding_1"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function initPanel(a)a.Label_tips_tex_1:setText(a.data.tips)end
_B(_M,"cancelHandler",143)
function sureHandler(a)if a.data.callBack then a.data.callBack()end a:close()end end)
_R("game/modules/equipmentStore/panel/EquipmentStoreLevelUpPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
function parseArgs(a,b)a.proxy=EquipmentStoreProxy:ins()end
_B(_M,"initLayout",3303)
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(6)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=g.mainData.equipmentStoreData:getCurLevel()
local f=a.proxy:getUpgradeAttrList()
a.labelName1:setText(string.format(lang("translate_3045"),e-1))
a.labelName2:setText(string.format(lang("translate_3045"),e))
a.panel_gift:setVisible(false)
a.attr_add={}
for h=1,4 do
local i=a[string.format("label_attrName%s",h)]
local j=a[string.format("label_attrBefore%s",h)]
local k=a[string.format("label_attrAfter%s",h)]
local l=a[string.format("label_num%s",h)]
local m=a[string.format("image_point%s",h)]
local n=a[string.format("image_add%s",h)]
local o=f[h]
if(o)then
i:setText(o.name)
j:setText(o.beforeTotal)
k:setText(o.afterTotal)
l:setText(o.addValue)
a.attr_add[h]=o.addValue
else
i:setVisible(false)
j:setVisible(false)
k:setVisible(false)
l:setVisible(false)
m:setVisible(false)
n:setVisible(false)
end
end
end
_B(_M,"addArmatureFirst",6784,"addArmatureShadow",2,"addArmature",2,"clear",3300,"close",2268)
function getName(a)return g.panelNameConst.equipmentStoreLevelUpPanel end end)
_R("game/modules/equipmentStore/panel/EquipmentStoreStageUpPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",36,"initLayout",3303)
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(6)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=g.mainData.equipmentStoreData.cur_stage
a.labelName1:setText(string.format(lang("translate_3046"),e-1))
a.labelName2:setText(string.format(lang("translate_3046"),e))
local f=g.mainData.equipmentStoreData:getDbDataById(g.mainData.equipmentStoreData.curDbId)
if f then
local h=f.advanced_gift
if(h)then
a.haveGift=true
local i=g.databaseManager.herogiftReader:getRowById(h)
a.label_unlock:setText(i["name"])
a.label_des:setText(" ")
a.des=i["des"]or"des"
else
a.panel_gift:setVisible(false)
end
else
a.panel_gift:setVisible(false)
end
a.attr_add={}
for j=1,4 do
local k=a[string.format("label_attrName%s",j)]
local l=a[string.format("label_attrBefore%s",j)]
local m=a[string.format("label_attrAfter%s",j)]
local n=a[string.format("label_num%s",j)]
local o=a[string.format("image_point%s",j)]
local p=a[string.format("image_add%s",j)]
k:setVisible(false)
l:setVisible(false)
m:setVisible(false)
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
end
end
_B(_M,"addArmatureFirst",6784,"addArmatureShadow",2,"addArmature",2,"clear",3300,"close",2268)
function getName(a)return g.panelNameConst.equipmentStoreStageUpPanel end end)
_R("game/modules/equipmentStore/struct/EquipmentStoreMateriaItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b,c,d,e)
a.tid=b
a.resType=e
if a.resType==4 then
a.dbItem=g.itemFactory:getRecord(a.tid)
elseif a.resType==1 then
a.dbItem={name=""}
if a.tid==0 then
a.dbItem.name=lang("copper")
end
end
a.exp=d
a.num=c
end end)
