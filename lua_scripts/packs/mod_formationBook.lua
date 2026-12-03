local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/formationBook/FormationBookAttrCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",2334,"initLayout",6389,"createInstance",199)
function setId(a,b,c,d)
c=c or 0
d=d or 1
local e=g.databaseManager.formationBookReader:getRowById(b)
for f=1,6 do
for h=1,2 do
local i=e["base_attr"..f][h]
local j=" "
if(i)then
local k=e["grow_attr"..f][h]
local l=1
if g.mainData.heroFormationData.formationBookInfo.master_ids_map[i[1]]then l=d end
local m,n=i[1],(i[2]+k[2]*c)*l
n=math.floor(n)
j=string.format("%s:%s",g.databaseManager.affixReader:getName(m),g.databaseManager.affixReader:getShowValue(m,n))
end
a["label_attr"..f..h]:setText(j)
end
end
end end)
_R("game/modules/formationBook/FormationBookItem",function(...) module(...,_SU"BaseUI",_PS)touchCallback=nil proxy=nil
_B(_M,"createInstance",199,"ctor",2334)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_cell")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_formationName")
a.image_slot=a.panel:getUIByName("Image_formationIcon")
a.image_choose=a.panel:getUIByName("Image_formationChose")
a.image_equip=a.panel:getUIByName("Image_equip")
a:setSize(a.panel:getSize())
a.icon=ImageView:create()
a.icon:setScale(0.8)
a.image_slot:addChild(a.icon)
a:playSelectImage(a.image_choose)
end
function createEventTable(a)
local b={}
b["Image_formationIcon"]=function()a:onTouch()end
return b
end
function createTabSound(a)
local b={}
b["Image_formationIcon"]=58
return b
end
function onTouch(a)
if(a.touchCallback)then
a.touchCallback()
end
end
_B(_M,"playSelectImage",5761)
function showSelectImage(a,b)a.image_choose:setVisible(b)end
function setId(a,b)
a.id=b
local c=g.databaseManager.formationBookReader:getRowById(b)
a.label_name:setText(c["name"])
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c["icon"]))
a.image_slot:loadTexture(string.format("gameImage/frame/frame_%s.png",c["quality"]))
end
function showEquipImage(a)
local b=a.id==g.mainData.heroFormationData.formationBookInfo.cur_use
a.image_equip:setVisible(b)
end
function refreshOpenState(a)
local b=a.proxy:isFormationBookOpen(a.id)
if(b)then
a.icon:setOpacity(255)
else
a.icon:setOpacity(150)
end
end end)
_R("game/modules/formationBook/FormationBookItemGroup",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RM"formation.FormationProxy"
FormationBookItem=_RM"formationBook.FormationBookItem"
selectBookCallback=nil
function init(a,b)
a.proxy=FormationProxy:ins()
a.listView=b
a.item_list={}
local c=g.databaseManager.formationBookReader:getAllIds()
for d,e in ipairs(c)do
local f=FormationBookItem:new()
b:pushBackCustomItem(f)
f.proxy=a.proxy
f:setId(e)
f.touchCallback=function()a:onSelectItem(d,e)end
a.item_list[d]=f
end
a:showEquipImage()
a:refreshOpenState()
end
function selectDefaultItem(a,b)
b=b or 1
local c=a.item_list[b]
c.touchCallback()
local d=function()
local c=0
if(b==1)then
c=0
elseif(b==#a.item_list)then
c=100
else
c=100*b/#a.item_list
end
a.listView:jumpToPercentVertical(c)
end
g.uiEffectUtil:delayDoCallback(a.listView,0,d)
end
function onSelectItem(a,b,c)
a:showSelectImage(b)
if(a.selectBookCallback)then
a.selectBookCallback(c,b)
end
end
function showSelectImage(a,b)
for c,d in ipairs(a.item_list)do
d:showSelectImage(c==b)
end
end
function showEquipImage(a)
for b,c in ipairs(a.item_list)do
c:showEquipImage()
end
end
function refreshOpenState(a)
for b,c in ipairs(a.item_list)do
c:refreshOpenState()
end
end end)
_R("game/modules/formationBook/FormationBookLevelUpPanel",function(...) module(...,_SU"BasePanel",_PS)
FormationBookItemGroup=_RM"formationBook.FormationBookItemGroup"
FormationBookAttrCell=_RM"formationBook.FormationBookAttrCell"
FormationProxy=_RM"formation.FormationProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
select_book_id=nil
function ctor(a,b,c)
super.ctor(a,b)
a.default_index=c["index"]
a.callback=c["callback"]
a.proxy=FormationProxy:ins()
a:addNoter()
a:initLayout()
a:updateMaster()
end
_B(_M,"addNoter",1429,"removeNoter",841,"bagUpdate",181)
function clear(a)
a:removeNoter()
if(a.callback)then
a.callback()
end
a:clearEffectUtil()
super.clear(a)
end
function initEffectUtil(a)
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
_B(_M,"clearEffectUtil",2111)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_levelUp")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name_now=a.panel:getUIByName("Label_formationName_now")
a.label_level_now=a.panel:getUIByName("Label_formationLevel_Now")
a.label_name_next=a.panel:getUIByName("Label_formationName_Next")
a.label_level_next=a.panel:getUIByName("Label_formationLevel_Next")
a.label_cost_num1=a.panel:getUIByName("Label_cost_num1")
a.label_cost_num2=a.panel:getUIByName("Label_cost_num2")
a.image_cost_icon1=a.panel:getUIByName("Image_cost_icon1")
a.image_cost_icon1:loadTexture(string.format("%s.png","gameImage/itemSmall/zhenfajinghua"))
a.image_cost_icon2=a.panel:getUIByName("Image_cost_icon2")
a.image_cost_icon2:loadTexture(string.format("%s.png","gameImage/itemSmall/gaojizhenfabaozhu"))
a.label_cost_goldNum=a.panel:getUIByName("Label_cost_goldNum")
a.label_resetNum=a.panel:getUIByName("Label_resetNum")
a.button_levleUp=a.panel:getUIByName("Button_levleUp")
a.button_reset=a.panel:getUIByName("Button_reset")
a.button_levleUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.button_reset:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_open_level_limit=a.panel:getUIByName("Label_open_level_limit")
a.panel_button=a.panel:getUIByName("Panel_button")
a:initFormationBookAttrCell()
a:initListView()
a:initEffectUtil()
a:updateResetCost()
a:setOutSideClose(true)
end
function initListView(a)
a.listView=a.panel:getUIByName("ListView_formationIcon")
a.formationBookItemGroup=FormationBookItemGroup:new()
a.formationBookItemGroup:init(a.listView)
a.formationBookItemGroup.selectBookCallback=function(b)a:onSelectBook(b)end
a.formationBookItemGroup:selectDefaultItem(a.default_index)
end
function initFormationBookAttrCell(a)
a.formationBookAttrCell_now=FormationBookAttrCell:new()
a.panel_formationAttrs_now=a.panel:getUIByName("Panel_formationAttrs_now")
a.panel_formationAttrs_now:addChild(a.formationBookAttrCell_now)
a.formationBookAttrCell_next=FormationBookAttrCell:new()
a.panel_formationAttrs_next=a.panel:getUIByName("Panel_formationAttrs_next")
a.panel_formationAttrs_next:addChild(a.formationBookAttrCell_next)
end
function onSelectBook(a,b)
a.select_book_id=b
local c=g.databaseManager.formationBookReader:getRowById(b)
local d=g.mainData.heroFormationData.formationBookInfo:getLevel(b)
a.label_name_now:setText(c["name"])
a.label_name_next:setText(c["name"])
a.label_level_now:setText(string.format("Lv.%s",d))
a.label_level_next:setText(string.format("Lv.%s",d+1))
a.formationBookAttrCell_now:setId(b,d)
a.formationBookAttrCell_next:setId(b,d+1)
if(d>=c["max_level"])then
a.label_name_next:setVisible(false)
a.label_level_next:setVisible(false)
a.formationBookAttrCell_next:setVisible(false)
else
a.label_name_next:setVisible(true)
a.label_level_next:setVisible(true)
a.formationBookAttrCell_next:setVisible(true)
end
local e=a.proxy:isFormationBookOpen(b)
if(e)then
a.label_open_level_limit:setVisible(false)
a.panel_button:setVisible(true)
else
a.label_open_level_limit:setVisible(true)
a.label_open_level_limit:setText(c["open_des"])
a.panel_button:setVisible(false)
return
end
a:updateCost()
end
function updateCost(a)
local b=a.select_book_id
local c=g.databaseManager.formationBookReader:getRowById(b)
local d=g.mainData.heroFormationData.formationBookInfo:getLevel(b)
local e=g.databaseManager.formationBookLvUpReader:getRowById(c["level_cost_ID"])
for f=1,2 do
local h=e["en_lv_"..(d+1)][f]
local i=e["item_id"][f]
local j=a["label_cost_num"..f]
local k=a["image_cost_icon"..f]
if(i)then
j:setVisible(true)
k:setVisible(true)
j:setText(h)
if(g.mainData.bagData:getNumByTempId(i)<h)then
j:setColor(ccc3(0xdc,0x37,0x37))
else
j:setColor(ccc3(0xce,0xba,0xad))
end
else
j:setVisible(false)
k:setVisible(false)
end
end
end
function updateResetCost(a)
local b=g.mainData.userdata.currentConfig["formationBook_reset_cost"]
local c=g.mainData.userdata.currentConfig["formationBook_week_reset_num"]
a.label_cost_goldNum:setText(b[1][3])
if(g.spendManager:checkIsEnoughByInfo(b[1][1],b[1][3]))then
a.label_cost_goldNum:setColor(ccc3(0xce,0xba,0xad))
else
a.label_cost_goldNum:setColor(ccc3(0xdc,0x37,0x37))
end
a.label_resetNum:setText(string.format("%s/%s",c-g.mainData.heroFormationData.formationBookInfo["reset_num"],c))
end
function updateMaster(a)
local b=g.mainData.heroFormationData.formationBookInfo:getMasterIndex()
local c=g.databaseManager.formationBookMasterReader:getRowById(1)
local d=math.min(b+1,#c["level_need"])
end
function createEventTable(a)
local b={}
b["Button_levleUp"]=function()a:onButtonLvUp()end
b["Button_reset"]=function()a:onButtonReset()end
return b
end
function createTabSound(a)
local b={}
b["Button_levleUp"]=4
b["Button_reset"]=4
return b
end
function onButtonReset(a)
local b=g.mainData.heroFormationData.formationBookInfo:getLevel(a.select_book_id)
if(b<=0)then
g.alertSuspend:showAlert(lang("translate_1373"))
return
end
local c=g.mainData.userdata.currentConfig["formationBook_reset_cost"]
local d=g.mainData.userdata.currentConfig["formationBook_week_reset_num"]
if(not g.spendManager:checkIsEnoughByInfo(c[1][1],c[1][3],true))then
return
end
if(g.mainData.heroFormationData.formationBookInfo["reset_num"]>=d)then
g.alertSuspend:showAlert(lang("boss_33"))
return
end
local e=function()
a:onSelectBook(a.select_book_id)
a:updateMaster()
a:updateResetCost()
a.formationBookItemGroup:refreshOpenState()
end
g.moduleManager.open(g.panelNameConst.formationBookResetPanel,{id=a.select_book_id,callback=e})
end
function onButtonLvUp(a)
local b=g.databaseManager.formationBookReader:getRowById(a.select_book_id)
local c=g.mainData.heroFormationData.formationBookInfo:getLevel(a.select_book_id)
if(c>=b["max_level"])then
g.alertSuspend:showAlert(lang("translate_1250"))
return
end
local d=function(b)
a:onSelectBook(a.select_book_id)
a:updateMaster()
a.formationBookItemGroup:refreshOpenState()
a._effect_util:playSucessEffect("shengji",b)
end
g.moduleManager.open(g.panelNameConst.formationBookOneKeyLevelUpPanel,{id=a.select_book_id,callback=d})
end
function getName(a)return g.panelNameConst.formationBookLevelUpPanel end end)
_R("game/modules/formationBook/FormationBookMasterItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(570,160))
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_master_cell")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.label_attrs=a.panel:getUIByName("Label_attrs")
a.label_name=a.panel:getUIByName("Label_name")
a.image_icon=a.panel:getUIByName("Image_icon")
a.icon=ImageView:create()
a.icon:setScale(0.8)
a.image_icon:addChild(a.icon)
end
function setData(a,b)
local c=""
local d=#b["record"]["formation_id"]
a.label_title:setText(string.format(lang("translate_2051"),b["level"]))
a.label_attrs:setText(string.format(lang("translate_2052"),b["attr"]/100))
for e,f in ipairs(b["record"]["formation_id"])do
local h=g.databaseManager.formationBookReader:getRowById(f)
c=c..h["name"]
if(e<d)then
c=c..","
end
end
a.label_name:setText(c)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b["icon"]))
a.image_icon:loadTexture(string.format("gameImage/frame/frame_%s.png",b["record"]["quality"]))
if(b["level_min"]>=b["level"])then
a.label_attrs:setColor(ccc3(0x2f,0xf1,0x35))
else
a.label_attrs:setColor(ccc3(0xff,0xf8,0xd0))
end
end end)
_R("game/modules/formationBook/FormationBookMasterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FormationBookMasterItem=_RM"formationBook.FormationBookMasterItem"
_B(_M,"ctor",1599)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_master")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.panel:getUIByName("ListView_4"),nil,160,10)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a._listViewAdapter:resetData(a:getData())
end
function getData(a)
local b=g.databaseManager.formationBookMasterReader:getAllIds()
local c={}
local d=0
for e,f in ipairs(b)do
local h=g.databaseManager.formationBookMasterReader:getRowById(f)
local i=g.mainData.heroFormationData.formationBookInfo:getMinLevelByList(h["formation_id"])
local j=h["icon_config"]
for k,l in ipairs(h["level_need"])do
d=d+1
local m={}
m["level_min"]=i
m["level"]=l
m["attr"]=h["attrs_per"][k]
m["icon"]=h["icon_config"][h["icon"][k]]
m["record"]=h
c[d]=m
end
end
return c
end
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("FormationBookMasterItem")
if d==nil then
d=FormationBookMasterItem:new()
d:setCellType("FormationBookMasterItem")
end
return d
end
function getName(a)return g.panelNameConst.formationBookMasterPanel end end)
_R("game/modules/formationBook/FormationBookOneKeyLevelUpPanel",function(...) module(...,_SU"BasePanel",_PS)
FormationProxy=_RM"formation.FormationProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.select_book_id=c["id"]
a.callback=c["callback"]
a.record=g.databaseManager.formationBookReader:getRowById(a.select_book_id)
a.record_lv=g.databaseManager.formationBookLvUpReader:getRowById(a.record["level_cost_ID"])
a.level=g.mainData.heroFormationData.formationBookInfo:getLevel(a.select_book_id)
a.proxy=FormationProxy:ins()
a:initLayout()
a.add_level=1
a:updateAddLevel()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_BatchChoice")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name:setText(a.record["name"])
a.image_item_icon1=a.panel:getUIByName("Image_item_icon1")
a.image_item_icon1:loadTexture(string.format("%s.png","gameImage/itemSmall/zhenfajinghua"))
a.image_item_icon2=a.panel:getUIByName("Image_item_icon2")
a.image_item_icon2:loadTexture(string.format("%s.png","gameImage/itemSmall/gaojizhenfabaozhu"))
a.label_level1=a.panel:getUIByName("Label_level1")
a.label_level2=a.panel:getUIByName("Label_level2")
a.label_num=a.panel:getUIByName("Label_num")
a.image_icon=a.panel:getUIByName("Image_icon")
a.label_item_num1=a.panel:getUIByName("Label_item_num1")
a.label_item_num2=a.panel:getUIByName("Label_item_num2")
a.icon=ImageView:create()
a.icon:setScale(0.8)
a.icon:setAnchorPoint(ccp(0,0))
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
a.image_icon:addChild(a.icon)
end
function updateAddLevel(a)
a:fix_add_level()
a.label_num:setText(a.add_level)
a.label_level1:setText(a.level)
a.label_level2:setText(a.level+a.add_level)
for b=1,2 do
local c=a.record_lv["item_id"][b]
local d=a["label_item_num"..b]
local e=a["image_item_icon"..b]
if(c)then
d:setVisible(true)
e:setVisible(true)
local f=0
for h=a.level+1,a.level+a.add_level do
f=f+a.record_lv["en_lv_"..h][b]
end
d:setText(f)
if(g.mainData.bagData:getNumByTempId(c)<f)then
d:setColor(ccc3(0xdc,0x37,0x37))
else
d:setColor(ccc3(0xce,0xba,0xad))
end
else
d:setVisible(false)
e:setVisible(false)
end
end
end
function fix_add_level(a)
if(a.add_level<=1)then
a.add_level=1
end
if(a.level+a.add_level>=a.record["max_level"])then
a.add_level=a.record["max_level"]-a.level
end
end
function checkAddLevelCost(a,b)
local c=a.level+b
c=math.min(c,a.record["max_level"])
for d,e in ipairs(a.record_lv["item_id"])do
local f=0
for h=a.level+1,c do
f=f+a.record_lv["en_lv_"..h][d]
end
if(g.mainData.bagData:getNumByTempId(e)<f)then
return false
end
end
return true
end
function createEventTable(a)
local b={}
b["Button_reduce10"]=function()a:onButtonReduce(10)end
b["Button_reduce"]=function()a:onButtonReduce(1)end
b["Button_add10"]=function()a:onButtonAdd(10)end
b["Button_add"]=function()a:onButtonAdd(1)end
b["Button_cancel"]=function()a:close()end
b["Button_confirm"]=function()a:onButtonConfirm()end
return b
end
function createTabSound(a)
local b={}
b["Button_reduce10"]=4
b["Button_reduce"]=4
b["Button_add10"]=4
b["Button_add"]=4
b["Button_cancel"]=4
b["Button_confirm"]=4
return b
end
function onButtonReduce(a,b)a.add_level=a.add_level-b a:updateAddLevel()end
function onButtonAdd(a,b)
local c=a.add_level+b
if(b>1)then
for d=b,1,-1 do
if(a:checkAddLevelCost(a.add_level+d))then
c=a.add_level+d
break
end
end
end
if(a:checkAddLevelCost(c)==false)then
return
end
a.add_level=c
a:updateAddLevel()
end
function onButtonConfirm(a)
local b=function()
a.callback(a.add_level)
a:close()
end
a.proxy:sendFormationBookLevelUp(a.select_book_id,a.add_level,b)
end
function getName(a)return g.panelNameConst.formationBookOneKeyLevelUpPanel end end)
_R("game/modules/formationBook/FormationBookResetPanel",function(...) module(...,_SU"BasePanel",_PS)
TemplateItem=_RS"item.TemplateItem"
FormationProxy=_RM"formation.FormationProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=FormationProxy:ins()
a.select_book_id=c["id"]
a.callback=c["callback"]
a.record=g.databaseManager.formationBookReader:getRowById(a.select_book_id)
a.level=g.mainData.heroFormationData.formationBookInfo:getLevel(a.select_book_id)
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_lineUp_confirm")
a:addWidget(a.panel)
a.label_tips=a.panel:getUIByName("Label_tips2")
a.label_goldNum=a.panel:getUIByName("Label_goldNum")
a.panel_item1=a.panel:getUIByName("Panel_item1")
a.panel_item2=a.panel:getUIByName("Panel_item2")
a.panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local b=g.mainData.userdata.currentConfig["formationBook_reset_return_materials"]/100
local c=g.mainData.userdata.currentConfig["formationBook_reset_cost"]
a.label_tips:setText(string.format(lang("translate_2053"),a.record["name"],b))
a.label_goldNum:setText(c[1][3])
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initItem()
end
function initItem(a)
local b=g.databaseManager.formationBookLvUpReader:getRowById(a.record["level_cost_ID"])
local c=g.mainData.userdata.currentConfig["formationBook_reset_return_materials"]/10000
a.gain_item={}
for d,e in ipairs(b["item_id"])do
local f=0
for h=1,a.level do
f=f+b["en_lv_"..h][d]
end
f=math.ceil(f*c)
table.insert(a.gain_item,{g.priceTypeConst.ITEM,e,f})
local i=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,e,f,g.priceTypeConst.TYPE_5)
i:updateNums(f)
a["panel_item"..d]:addChild(i)
local j=TemplateItem:new()
j:initData(e)
g.fullScreenTipsManager:regNode(i,g.fullScreenTipsManager.ITEM_TYPE,{item=j,isShowInfoTips=true,isNotOpenOtherModule=false},g.soundConst.SOUND_CHAT_SEND_BTN)
end
end
function createEventTable(a)
local b={}
b["Button_confirm"]=function()a:onButtonConfirm()end
b["Button_cancel"]=function()a:onButtonCancel()end
return b
end
function createTabSound(a)
local b={}
b["Button_confirm"]=4
b["Button_cancel"]=4
return b
end
function onButtonConfirm(a)
local b=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_DECOMPOSE)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.gain_item)
a.callback()
a:close()
end
a.proxy:sendFormationBookReset(a.select_book_id,b)
end
_B(_M,"onButtonCancel",143)
function getName(a)return g.panelNameConst.formationBookResetPanel end end)
