local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/spiritRefining/SpiritRefingChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
SpiritRefiningProxy=_RM"spiritRefining.SpiritRefiningProxy"
function ctor(a)
super.ctor(a)
a._proxy=SpiritRefiningProxy:ins()
a.panel=g.baseJsonUI:new("UI_spirit_refineSellChoosePanel")
a:addWidget(a.panel)
a.Image_choose1=a.panel:getUIByName("Image_choose1")
a.Image_choose2=a.panel:getUIByName("Image_choose2")
a.Image_choose3=a.panel:getUIByName("Image_choose3")
a.Image_choose4=a.panel:getUIByName("Image_choose4")
a._qualityBtn={
[1]=a.Image_choose1,
[2]=a.Image_choose2,
[3]=a.Image_choose3,
[4]=a.Image_choose4
}
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
end
_B(_M,"showFinished",1666)
function _initPanel(a)
for b,c in pairs(a._qualityBtn)do
c:setVisible(a._proxy:isSelectedByQuality(b))
end
end
function btnSelectHandler(a,b)
local c=a._qualityBtn[b]
if c:isVisible()then
c:setVisible(false)
else
c:setVisible(true)
end
end
function _sureBtnHandler(a)
for b,c in pairs(a._qualityBtn)do
if c:isVisible()then
a._proxy:addRefiningByQuality(b)
else
a._proxy:delRefiningByQuality(b)
end
end
sendNotification(g.noteConst.NOTE_SPIRITE_REFINING_SELECT)
a:close()
end
function _createTabEvent(a)
local b={}
b.Image_chooseBg1=function()a:btnSelectHandler(1)end
b.Image_chooseBg2=function()a:btnSelectHandler(2)end
b.Image_chooseBg3=function()a:btnSelectHandler(3)end
b.Image_chooseBg4=function()a:btnSelectHandler(4)end
b.Button_close=function()a:close()end
b.Button_confirm=function()a:_sureBtnHandler()end
return b
end
_B(_M,"_createTabSound",533)
function dispos(a)super.dispos(a)end
function getName(a)return g.panelNameConst.spiritRefingChoosePanel end end)
_R("game/modules/spiritRefining/SpiritRefiningCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SpiritRefiningProxy=_RM"spiritRefining.SpiritRefiningProxy"
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"
function ctor(a)
super.ctor(a)
a._proxy=SpiritRefiningProxy:ins()
a.panel=g.baseJsonUI:new("UI_spirit_refineSellCell")
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_priceNum=a.panel:getUIByName("Label_priceNum")
a.Image_choose=a.panel:getUIByName("Image_choose")
a.Image_choose:setVisible(false)
g.util.addLabelStroke(a.Label_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.Label_name:setText(b.dbItem.name)
a.Label_priceNum:setText(b:getMaterialExp())
a:addItemIcon(a._data)
a.Image_choose:setVisible(a._proxy:isSelectedByItem(b))
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=SpiritItemIcon:new()
a.itemIcon:setItemInfo(b)
a.itemIcon:showNewTip()
a.Image_icon:addChild(a.itemIcon)
a.itemIcon:setPosition(ccp(-10,-10))
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)
a:iconSelected(b,c)
end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
_B(_M,"iconSelected",4816)
function _selectHandler(a)
if a.Image_choose:isVisible()then
a.Image_choose:setVisible(false)
a._proxy:delRefiningByItem(a._data)
else
a.Image_choose:setVisible(true)
a._proxy:addRefiningByItem(a._data)
end
if a.selectCallBack then
a.selectCallBack()
end
end
function _createTabEvent(a)
local b={}
b.Image_chooseBg=function()a:_selectHandler()end
return b
end
_B(_M,"_createTabSound",533)
function dispose(a)a.itemIcon:dispose()super.dispose(a)end end)
_R("game/modules/spiritRefining/SpiritRefiningPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SpiritRefiningProxy=_RM"spiritRefining.SpiritRefiningProxy"
SpiritFiningCell=_RM"spiritRefining.SpiritRefiningCell"
function ctor(a)
super.ctor(a)
a._proxy=SpiritRefiningProxy:ins()
a.panel=g.baseJsonUI:new("UI_spirit_refineSellPanel")
a:addWidget(a.panel)
a.ListView_fragment=a.panel:getUIByName("ListView_fragment")
a.Label_price=a.panel:getUIByName("Label_price")
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_priceNum=a.panel:getUIByName("Label_priceNum")
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
Logger.showTrace("======张玉良说的不对")
end
function showFinished(a)
a:_initPanel()
a:setOutSideClose(true)
a:_addNote()
a:panelReady()
end
function _addNote(a)
regNotification(g.noteConst.NOTE_SPIRITE_REFINING_SELECT,a.freshPanel,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._bagChangeHandler,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_SPIRITE_REFINING_SELECT,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function _initPanel(a)
a._listAdapter=ListViewWithBaseCellAdapter:new()
a._listAdapter:regUI(a.ListView_fragment,nil,135,5,2,460,8)
a._listAdapter:regCellCreater(a._creatCell,a)
a._listData=a._proxy:getSpriteDataArr()
a:freshPanel()
end
function _creatCell(a)
local b=a._listAdapter:getCellByCellTypeFromPool("SpiritFiningCell")
if b~=nil then
return b
end
b=SpiritFiningCell:new()
b:setCellType("SpiritFiningCell")
b.selectCallBack=function()a:_freshRewardAndCount()end
return b
end
function freshPanel(a)a._listAdapter:resetData(a._listData)a:_freshRewardAndCount()end
function _freshRewardAndCount(a)
local b,c=a._proxy:getRefiningRewardAndCount()
a.Label_num:setText(c)
a.Label_priceNum:setText(b[3])
end
function _bagChangeHandler(a)
a._listData=a._proxy:getSpriteDataArr()
a._listAdapter:resetData(a._listData)
end
function _sellBtnHandler(a)
a._proxy:requireRefining(function()
a:_freshRewardAndCount()
end)
end
function _createTabEvent(a)
local b={}
b.Button_choose=function()
g.moduleManager.open(g.panelNameConst.spiritRefingChoosePanel,nil,true)
end
b.Button_sell=function()a:_sellBtnHandler()end
return b
end
_B(_M,"_createTabSound",533)
function dispose(a)
a:_removeNote()
a._listAdapter:dispose()
a._proxy:clearData()
super.dispose(a)
end
function getName(a)return g.panelNameConst.spiritRefiningPanel end end)
_R("game/modules/spiritRefining/SpiritRefiningProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getSpriteDataArr(a)
a._dataMap={}
local b={}
for c,d in pairs(g.mainData.bagData.bagItemsData[g.bagConsts.BAG_SPIRIT])do
if not d:isReinforced()and d.progress_level<=0 and d.dbItem.quality<5 then
table.insert(b,d)
if not a._dataMap[d.dbItem.quality]then
a._dataMap[d.dbItem.quality]={}
end
a._dataMap[d.dbItem.quality][d.id]=d
end
end
a:_sort(b)
return b
end
function _sort(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
return false
end)
end
function addRefiningByItem(a,b)
local c=a:_getRefiningDataMap()
if not c[b.dbItem.quality]then
c[b.dbItem.quality]={}
end
c[b.dbItem.quality][b.id]=b
end
function delRefiningByItem(a,b)
local c=a:_getRefiningDataMap()
c[b.dbItem.quality][b.id]=nil
if next(c[b.dbItem.quality])==nil then
c[b.dbItem.quality]=nil
end
end
function addRefiningByQuality(a,b)
if not a._dataMap[b]then
return
end
local c=a:_getRefiningDataMap()
c[b]={}
for d,e in pairs(a._dataMap[b])do
c[b][d]=e
end
end
function delRefiningByQuality(a,b)local c=a:_getRefiningDataMap()c[b]=nil end
function _getRefiningDataMap(a)
a._refiningDataMap=a._refiningDataMap or{}
return a._refiningDataMap
end
function getRefiningRewardAndCount(a)
local b=a:_getRefiningDataMap()
local c=0
local d=0
for e,f in pairs(b)do
for h,i in pairs(f)do
local j=i.num
d=d+j
c=c+i:getMaterialExp()*j
end
end
return{g.priceTypeConst.COIN,0,c},d
end
function isSelectedByItem(a,b)
local c=a:_getRefiningDataMap()
if not c[b.dbItem.quality]then return false end
if not c[b.dbItem.quality][b.id]then return false end
return true
end
function isSelectedByQuality(a,b)
local c=a:_getRefiningDataMap()
if not c[b]then return false end
if not a._dataMap[b]then return false end
local d=0
for e,f in pairs(c[b])do
d=d+1
end
local g=0
for h,i in pairs(a._dataMap[b])do
g=g+1
end
if d==g then
return true
else
return false
end
end
function clearData(a)a._refiningDataMap=nil a._dataMap=nil end
function requireRefining(a,b)
local c=a:_getRefiningDataMap()
local d,e=a:getRefiningRewardAndCount()
local f=lang("translate_2206")..e..lang("translate_2207")..d[3]..lang("translate_2208")
local h=nil
if c[4]and next(c[4])then
h=lang("translate_2209")
end
local i={
cancelCb=nil,
sureCb=function()a:_refining(d,e,b)end,
spendNum=0,title=lang("bag_tip"),
tip2=h,
tip1=f,
cancelBtnText=lang("bag_cancel"),
sureBtnText=lang("bag_confirm")
}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)
end
function _refining(a,b,c,d)
local e={}
local f=a:_getRefiningDataMap()
for h,i in pairs(f)do
for j,k in pairs(i)do
e[k.id]=k.num
end
end
g.network:sendMsg(g.netConst.SC_SPIRIT_REFINING,function(c,e)
if c=="ok"then
g.alertSuspend:showAlert(string.format(lang("translate_2210"),b[3]))
g.mainData.userdata:addSpiritCoin(b[3])
a._refiningDataMap=nil
if d then d()end
end
end,{e})
end end)
