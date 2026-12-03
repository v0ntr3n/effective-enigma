local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/chess/chessBag/ChessBagPanel",function(...) module(...,_SU"BasePanel",_PS)
ChessBagEquipCompnent=_RM"chess.chessBag.chessBagEquip.ChessBagEquipCompnent"
function getName(a)return g.panelNameConst.chessBagPanel end
function dispose(a)a._equipCompnent:dispose()super.dispose(a)end
function ctor(a)
super.ctor(a)
a:_initLayout()
a:_freshPanel()
a:setOutSideClose(true,true,true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_check_equip")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_check_equip=a.panel:getUIByName("Panel_check_equip")
a._equipCompnent=ChessBagEquipCompnent:new({isShowHeroList=true})
a.Panel_check_equip:addChild(a._equipCompnent)
end
function _freshPanel(a)a._equipCompnent:freshCompnent()end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/chess/chessBag/chessBagEquip/ChessBagEquipCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ChessEquipIcon=_RS"chess.chessIcon.ChessEquipIcon"
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_equip_bag_cell")
a:addChild(a.panel)
a.Image_equip=a.panel:getUIByName("Image_equip")
a:setSize(a.panel:getSize())
a.Image_chose=a.panel:getUIByName("Image_chose")
a.Image_chose:setVisible(false)
a.Image_equip_red=a.panel:getUIByName("Image_equip_red")
a.Panel_head=a.panel:getUIByName("Panel_head")
end
function setData(a,b,c)
super.setData(a,b,c)
a._equipDto=b
a._index=c
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=ChessEquipIcon:new()
a.Image_equip:addChild(a._icon)
a._icon:setPosition(ccp(-30,-30))
a._icon:setData(a._equipDto.id,nil,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_60)
if a._heroIcon then
a._heroIcon:removeFromParentAndCleanup(true)
a._heroIcon=nil
end
local d=a._equipDto:getBindHeroDto()
if d then
Logger.showTrace("=========这里没有么-----")
a._heroIcon=BaseMonsterIcon:new()
a.Panel_head:addChild(a._heroIcon)
a._heroIcon:setTid(d:getLevelId(),20)
a._heroIcon:setQuality(d.record.quality)
else
Logger.showTrace("=========这里没有么---22222--")
end
a:freshRed()
end
function freshRed(a)a.Image_equip_red:setVisible(a._equipDto.isNew)end
function setSelected(a,b)
a.Image_chose:setVisible(true)
a._equipDto.isNew=false
a:freshRed()
g.chessRedTree:freshNodeState(g.redDotNodeConst.RED_CHESS_BAG_NEWITEM)
end
_B(_M,"cancelSelected",600) end)
_R("game/modules/chess/chessBag/chessBagEquip/ChessBagEquipCompnent",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessBagEquipCell=_RM"chess.chessBag.chessBagEquip.ChessBagEquipCell"
ChessEquipIcon=_RS"chess.chessIcon.ChessEquipIcon"
ChessBagEquipProxy=_RM"chess.chessBag.chessBagEquip.ChessBagEquipProxy"
ChessBagEquipHeroList=_RM"chess.chessBag.chessBagEquip.ChessBagEquipHeroList"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
if a._heroList then
a._heroList:dispose()
end
a._cellSelectCallBack=nil
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHESS_BAG_CHANGE,a._noteEquipSuccessHandler,a)
regNotification(g.noteConst.NOTE_CHESS_EQUIP_SUCCESS,a._noteEquipSuccessHandler,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CHESS_BAG_CHANGE,a)
removeNotification(g.noteConst.NOTE_CHESS_EQUIP_SUCCESS,a)
end
function ctor(a,b)
super.ctor(a,b)
local c=b or{}
a._isShowHeroList=c.isShowHeroList
a._proxy=ChessBagEquipProxy:ins()
a:_initLayout()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_equip")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_equip=a.panel:getUIByName("Image_equip")
a.Label_message=a.panel:getUIByName("Label_message")
a.ListView_equip_bag=a.panel:getUIByName("ListView_equip_bag")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_equip_bag,ChessBagEquipCell,60,2,3,60,0)
a._listView:regCellSelectedCallBack(a._equipCellSelectHandler,a)
a.Panel_hero_list=a.panel:getUIByName("Panel_hero_list")
a.Label_message:setText("")
end
function freshCompnent(a,b)
if b then
a._aimHeroDto=b
end
local c=a._proxy:getEquipDataTb(a._aimHeroDto)
a._listView:resetData(c)
a._listView:selectedIndex(1)
end
function _noteEquipSuccessHandler(a,b)a:freshCompnent()end
function _equipCellSelectHandler(a,b)
a._selectEquipDto=b
a.Label_message:setText(a._selectEquipDto.record.state)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=ChessEquipIcon:new()
a.Image_equip:addChild(a._icon)
a._icon:setPosition(ccp(-50,-50))
a._icon:setData(a._selectEquipDto.id,nil,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
if a._isShowHeroList then
a:_showHeroList()
end
end
function _showHeroList(a)
if a._heroList==nil then
a._heroList=ChessBagEquipHeroList:new()
a.Panel_hero_list:addChild(a._heroList)
a._heroList:regItemSelectCallBack(function(b)a:_heroSelectHandler(b)end)
a._heroList:freshDataView()
end
local b={}
local c=a._selectEquipDto.record.recommend or{}
for d,e in pairs(c)do
b[e]=true
end
a._heroList:freshTuijian(b)
end
function _heroSelectHandler(a,b)a:freshCompnent(b)end
function _btnEquipHandler(a)
if a._selectEquipDto==nil then
g.alertSuspend:showAlert(lang("translate_2487"))
return
end
a._proxy:csDresssEquip(a._selectEquipDto)
a._selectEquipDto=nil
end
function _creatEventTb(a)
local b={}
b.Button_equip=function()a:_btnEquipHandler()end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/chess/chessBag/chessBagEquip/ChessBagEquipHeroList",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessBagEquipProxy=_RM"chess.chessBag.chessBagEquip.ChessBagEquipProxy"
ChessBagEquipHeroListCell=_RM"chess.chessBag.chessBagEquip.ChessBagEquipHeroListCell"
_B(_M,"createInstance",239)
function dispose(a)
a:removeNote()
a._proxy:cleanEquipData()
super.dispose(a)
end
_B(_M,"addNote",1445,"removeNote",849,"ctor",3048)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_hero_list")
a:addChild(a.panel)
a.ListView_hero=a.panel:getUIByName("ListView_hero")
a._listView=a.ListView_hero
end
function freshDataView(a)
a._selectCell=nil
a:_cleanCell()
local b=g.mainData.chessData:getFormationHeroData()
local c=g.mainData.chessData:getHasHeroData()
local d=function(b,c)
a:_cellTouchHandler(b,c)
end
if next(b)then
a._fromationCell=ChessBagEquipHeroListCell:new()
a._fromationCell:setData(lang("translate_637"),b,d)
local e=a._fromationCell:getAnchorPoint()
Logger.showTrace("getAnchorPoint=======%s, == %s",e.x,e.y)
a._listView:pushBackCustomItem(a._fromationCell)
Logger.showTrace("getAnchorPoint=======%s, == %s",e.x,e.y)
end
if c and next(c)then
a._poolCell=ChessBagEquipHeroListCell:new()
a._poolCell:setData(lang("translate_938"),c,d)
a._listView:pushBackCustomItem(a._poolCell)
end
end
function freshTuijian(a,b)
if not b then return end
if a._fromationCell then
a._fromationCell:freshTuijian(b)
end
if a._poolCell then
a._poolCell:freshTuijian(b)
end
end
function _cleanCell(a)
if a._fromationCell then a._fromationCell:dispose()end
if a._poolCell then a._poolCell:dispose()end
a._listView:removeAllItems()
a._fromationCell=nil
a._poolCell=nil
end
function _cellTouchHandler(a,b,c)
local d=c:hasEmptyEquipPos()
if d then
a._proxy:setOperateData(c,d)
if a._selectCell then
a._selectCell:cancleSelected()
end
a._selectCell=b
a._selectCell:setSelected()
a._selectHeroDto=c
if a._itemSelectCallBack then a._itemSelectCallBack(a._selectHeroDto)end
else
g.alertSuspend:showAlert(lang("translate_2485"))
end
end
function regItemSelectCallBack(a,b)a._itemSelectCallBack=b end
function _noteEquipSuccessHandler(a)
if a._selectHeroDto==nil then return end
a._proxy:cleanEquipData()
local b=a._selectHeroDto:hasEmptyEquipPos()
if b then
a._proxy:setOperateData(a._selectHeroDto,b)
else
a._selectCell:cancleSelected()
end
end end)
_R("game/modules/chess/chessBag/chessBagEquip/ChessBagEquipHeroListCell",function(...) module(...,_SU"BaseUI",_PS)
ChessBagEquipHeroListItem=_RM"chess.chessBag.chessBagEquip.ChessBagEquipHeroListItem"
_B(_M,"createInstance",239)
function dispose(a)a:_cleanItmes()super.dispose(a)end
_B(_M,"ctor",1012)
function _initLayout(a)
a._titleLayout=Layout:create()
a:addChild(a._titleLayout)
a.panel=g.baseJsonUI:new("UI_chess_hero_equip_cell_state")
a._titleLayout:addChild(a.panel)
a.Label_state=a.panel:getUIByName("Label_state")
local b=a.panel:getSize()
a._w=b.width
a._h=b.height
a._heroLayout=Layout:create()
a:addChild(a._heroLayout)
end
function setData(a,b,c,d)
a:_cleanItmes()
a._items={}
a.Label_state:setText(b)
local e=2
local f=15
local g=5
local h=0
local i=60
local j=80
local k=math.ceil(a:_getNumOfMap(c)/e)
local l=k*(j+g)-g
a._heroLayout:setSize(CCSizeMake(a._w,l))
a._x=15
a._y=l-j
for m,n in pairs(c)do
local o=ChessBagEquipHeroListItem:new()
o:setData(n)
a._heroLayout:addChild(o)
o:setPosition(ccp(a._x,a._y))
table.insert(a._items,o)
h=h+1
if h%e==0 then
a._x=15
a._y=a._y-g-j
else
a._x=a._x+f+i
end
o:setTouchCallBack(d)
end
a._titleLayout:setPosition(ccp(0,l))
a._h=a._h+l
a:setSize(CCSize(a._w,a._h))
end
function freshTuijian(a,b)
for c,d in pairs(a._items)do
if b[d._heroDto.id]then
d:setTuijian(true)
else
d:setTuijian(false)
end
end
end
_B(_M,"_getNumOfMap",3523)
function _cleanItmes(a)
if a._items then
for b,c in pairs(a._items)do
c:dispose()
end
end
a._items=nil
end end)
_R("game/modules/chess/chessBag/chessBagEquip/ChessBagEquipHeroListItem",function(...) module(...,_SU"BaseUI",_PS)
ChessBagEquipProxy=_RM"chess.chessBag.chessBagEquip.ChessBagEquipProxy"
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
ChessStarItem=_RM"chess.chessMain.compnent.ChessStarItem"
_B(_M,"createInstance",239)
function dispose(a)
a:removeNote()
a._touchCallBack=nil
super.dispose(a)
end
_B(_M,"addNote",1445,"removeNote",849,"ctor",3048)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_hero_equip_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_head=a.panel:getUIByName("Image_head")
a.Label_num=a.panel:getUIByName("Label_num")
a.Panel_star=a.panel:getUIByName("Panel_star")
a.Image_tuijian=a.panel:getUIByName("Image_tuijian")
a.Image_tuijian:setVisible(false)
a.Image_chose=a.panel:getUIByName("Image_chose")
a.Image_chose:setVisible(false)
a:setSize(a.panel:getSize())
end
function setData(a,b)
a._heroDto=b
a._heroIcon=BaseMonsterIcon:new()
a.Image_head:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-30,-30))
a._heroIcon:setTid(a._heroDto:getLevelId(),60)
a._heroIcon:setQuality(a._heroDto.record.quality)
a.Label_num:setText(a._heroDto:getHasEquipNum().."/"..a._heroDto.maxEquipNum)
a._starItem=ChessStarItem:new()
a.Panel_star:addChild(a._starItem)
a._starItem:setData({lightNum=a._heroDto.level})
end
function setTuijian(a,b)a.Image_tuijian:setVisible(b)end
function _noteEquipSuccessHandler(a)
if a._heroDto then
a.Label_num:setText(a._heroDto:getHasEquipNum().."/"..a._heroDto.maxEquipNum)
if a._heroDto:hasEmptyEquipPos()==nil then
a:cancleSelected()
end
end
end
function setTouchCallBack(a,b)a._touchCallBack=b end
function _clickHandler(a)if a._touchCallBack then a._touchCallBack(a,a._heroDto)end end
function setSelected(a)a.Image_chose:setVisible(true)end
_B(_M,"cancleSelected",600)
function _creatEventTb(a)
local b={}
b.Panel_11=function()a:_clickHandler()end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/chess/chessBag/chessBagEquip/ChessBagEquipProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getEquipDataTb(a,b)
local c=g.mainData.chessBagData:getEquipDataTb()
local d=g.mainData.chessData:getFormationHeroData()
local e=g.mainData.chessData:getHasHeroData()
a:_getData(c,d,b)
a:_getData(c,e,b)
table.sort(c,function(a,b)
if a:isBeDressed()and not(b:isBeDressed())then return false end
if not(a:isBeDressed())and b:isBeDressed()then return true end
if a.record.quality>b.record.quality then return true end
if a.record.quality<b.record.quality then return false end
if a.record.id<b.record.id then return true end
return false
end)
return c
end
function _getData(a,b,c,d)
for e,f in pairs(c)do
if not(d and f.isBindFormation==d.isBindFormation and f.pos==d.pos)then
for g,h in pairs(f.equipDataMap)do
table.insert(b,h)
end
end
end
return b
end
function setOperateData(a,b,c)
a._operateData={}
a._operateData.heroDto=b
a._operateData.equipPos=c
end
function cleanEquipData(a)a._operateData=nil end
function csDresssEquip(a,b)
if a._operateData==nil then g.alertSuspend:showAlert(lang("translate_2486"))return end
local c=a._operateData.heroDto
local d=a._operateData.equipPos
local e=b
local f=nil
local h=nil
if e:isBeDressed()then
local i=e.bindData.heroPos
local j=nil
if e.bindData.kind==g.chessConst.CHESS_KIND_POOL then
j=g.mainData.chessData:getHasHeroData()
elseif e.bindData.kind==g.chessConst.CHESS_KIND_FORMATION then
j=g.mainData.chessData:getFormationHeroData()
end
f=j[i]
h=e.bindData.equipPos
end
if f then
end
local k=g.chessConst.CHESS_KIND_POOL
if c.isBindFormation then
k=g.chessConst.CHESS_KIND_FORMATION
end
g.network:sendMsg(g.netConst.CS_CHESS_DRESSON_EQUIP,function(a,b)
if f then
f:takeOffEquip(h)
local i=c:getEquipDtoByPos(d)
if i then
c:takeOffEquip(d)
f:dressOnEquip(i,h)
end
end
c:dressOnEquip(e,d)
sendNotification(g.noteConst.NOTE_CHESS_EQUIP_SUCCESS)
end,{k,c.pos,d,e.sId})
end
_B(_M,"csTakeOffEquip",2) end)
_R("game/modules/chess/chessHero/ChessHeroInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
ChessUnionItem2=_RM"chess.chessMain.compnent.ChessUnionItem2"
ChessHeroProxy=_RM"chess.chessHero.ChessHeroProxy"
BaseSkillIcon=_RS"icon.BaseSkillIcon"
ChessHeroinfoGiftCell=_RM"chess.chessHero.compnent.ChessHeroinfoGiftCell"
ChessHeroinfoEquipCell=_RM"chess.chessHero.compnent.ChessHeroinfoEquipCell"
ChessBagEquipProxy=_RM"chess.chessBag.chessBagEquip.ChessBagEquipProxy"
ChessBagEquipCompnent=_RM"chess.chessBag.chessBagEquip.ChessBagEquipCompnent"
function getName(a)return g.panelNameConst.chessHeroInfoPanel end
function dispose(a)
a:removeNote()
if a._equipListView then
a._equipListView:dispose()
a._equipListView=nil
end
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._equipBagCompnent then
a._equipBagCompnent:dispose()
end
a._equipProxy:cleanEquipData()
super.dispose(a)
end
_B(_M,"addNote",1445,"removeNote",849)
function ctor(a,b,c)
super.ctor(a)
a._proxy=ChessHeroProxy:ins()
a._equipProxy=ChessBagEquipProxy:ins()
a._heroDto=c.heroDto
a:_initLayout()
a:_initPanel()
a:addNote()
a:setOutSideClose(true,true,true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_check_hero")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_head=a.panel:getUIByName("Image_head")
a.Panel_union=a.panel:getUIByName("Panel_union")
a.ListView_equip=a.panel:getUIByName("ListView_equip")
a.Label_hero_name=a.panel:getUIByName("Label_hero_name")
a.Image_skill=a.panel:getUIByName("Image_skill")
a.ListView_hero_gift=a.panel:getUIByName("ListView_hero_gift")
a.Panel_check_equip=a.panel:getUIByName("Panel_check_equip")
a._heroIcon=BaseMonsterIcon:new()
a.Image_head:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-50,-50))
a.label_coin=a.panel:getUIByName("Label_coin")
a.ListView_equip:setVisible(g.chessConst.CHESS_PVE_SWITCH)
end
function _initPanel(a)
a._heroIcon:setTid(a._heroDto:getLevelId(),100)
a._heroIcon:setQuality(a._heroDto.record.quality)
a.Label_hero_name:setText(a._heroDto.record.name)
a.Label_hero_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.quality)))
a.label_coin:setText(a._heroDto.record.price[a._heroDto.level][2])
a:_freshUnion()
a:_freshAttr()
a:_freshSkill()
a:_freshGift()
a:_freshEquip()
end
function _freshUnion(a)
a._unionItemMap={}
local b=a._heroDto:getUnionDataList()
local c=0
local d=0
local e=50
local f=40
local g=5
local h=0
for i,j in pairs(b)do
local k=ChessUnionItem2:new()
k:setData(j)
a.Panel_union:addChild(k)
k:setPosition(ccp(c,d))
table.insert(a._unionItemMap,k)
c=c+g+f
h=h+1
end
end
function _freshAttr(a)
local b=a._heroDto.dbRecord.base_attrs
for c=1,4 do
local d=b[c]
a.panel:getUIByName("Label_attr"..c):setText(g.databaseManager.affixReader:getAffixNameById(d[1])..":")
a.panel:getUIByName("Label_attr_num"..c):setText(g.databaseManager.affixReader:getShowValue(d[1],d[2]))
end
end
function _freshSkill(a)
local b=a._heroDto.dbRecord["prototype_id"]
local c=g.databaseManager.monsterTmplReader:getRowById(b)
local d=BaseSkillIcon:new()
d:setSkillId(c.angry_atk,60)
a.Image_skill:addChild(d)
end
function _freshGift(a)
local b=a._heroDto.dbRecord.gift_ids
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_hero_gift,ChessHeroinfoGiftCell,50,1,1,230,10)
a._listViewAdapter:resetData(b)
end
function _freshEquip(a)
if not g.chessConst.CHESS_PVE_SWITCH then return end
if a._equipListView==nil then
a._equipListView=ListViewWithBaseCellAdapter:new()
a._equipListView:regUI(a.ListView_equip,nil,60,1,1,60,10)
a._equipListView:regCellCreater(a._createEquipCell,a)
end
local b=nil
if a._selectEquipCell then
b=a._selectEquipCell.index
end
a._equipDatalist=a._heroDto:getEquipDataTb()
a._equipListView:resetData(a._equipDatalist)
if b then
a._equipListView:selectedIndex(b)
end
end
function _createEquipCell(a)
local b=a._equipListView:getCellByCellTypeFromPool("ChessHeroinfoEquipCell")
if b then
return b
end
b=ChessHeroinfoEquipCell:new()
b:setCellType("ChessHeroinfoEquipCell")
b.touchCallBack=function(b)a:_equipCellToucheCallBack(b)end
return b
end
function _equipCellToucheCallBack(a,b)
if a._selectEquipCell then
a._selectEquipCell:cancelSelected()
end
b:setSelected()
a._selectEquipCell=b
local c=b.index
a._equipProxy:setOperateData(a._heroDto,c)
if a._equipBagCompnent==nil then
a._equipBagCompnent=ChessBagEquipCompnent:new()
a.Panel_check_equip:addChild(a._equipBagCompnent)
a._equipBagCompnent:freshCompnent(a._heroDto)
end
a._equipBagCompnent:setVisible(true)
end
function _noteEquipSuccessHandler(a)
local b=nil
if a._selectEquipCell then
b=a._selectEquipCell.index
a._selectEquipCell:cancelSelected()
end
a._equipDatalist=a._heroDto:getEquipDataTb()
a._equipListView:resetData(a._equipDatalist)
if b then
a._selectEquipCell=a._equipListView:getCellByIndex(b)
a._selectEquipCell:setSelected()
end
end
function clickOutSideHandler(a)
if a._equipBagCompnent==nil then
a:close()
return
end
if a._equipBagCompnent:isVisible()then
a._equipBagCompnent:setVisible(false)
return
end
a:close()
end
function _btnSellHandler(a)
a._proxy:csSellHero(a._heroDto,function()
a:close()
end)
end
function _creatEventTb(a)
local b={}
b.Button_sell=function()a:_btnSellHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_sell=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/chess/chessHero/ChessHeroProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChessConst=_RC"ChessConst"
_ins=nil
_B(_M,"ins",951,"ctor",1889)
function csSellHero(a,b,c)
local d=2
if b.isBindFormation then
d=1
end
g.network:sendMsg(g.netConst.CS_CHESS_SELL_HERO,function(a,d)
Logger.showTrace("======出售伙伴 = %s",a)
if a.ret=="no_hero"then
return
elseif a.ret=="ok"then
local e=b.record.price[b.level]
g.mainData.chessData:alertGoldCoin(e[2])
g.mainData.chessData:sellHeroSuccess(a)
if c then c()end
sendNotification(g.noteConst.NOTE_CHESS_SELL_HERO_SUCCESS)
end
end,{d,b.pos})
end end)
_R("game/modules/chess/chessHero/compnent/ChessHeroinfoEquipCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ChessEquipIcon=_RS"chess.chessIcon.ChessEquipIcon"
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_equip_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_equip=a.panel:getUIByName("Image_equip")
a.Image_add=a.panel:getUIByName("Image_add")
a.Image_chose=a.panel:getUIByName("Image_chose")
a.Image_chose:setVisible(false)
end
function setData(a,b,c)
a._equipDto=b
a.index=c
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if next(a._equipDto)==nil then
a.Image_add:setVisible(true)
return
end
a.Image_add:setVisible(false)
a._icon=ChessEquipIcon:new()
a.Image_equip:addChild(a._icon)
a._icon:setPosition(ccp(-30,-30))
a._icon:setData(a._equipDto.id,nil,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_60)
end
function _btnAddHandler(a)if a.touchCallBack then a.touchCallBack(a)end end
function setSelected(a,b)a.Image_chose:setVisible(true)end
_B(_M,"cancelSelected",600)
function _creatEventTb(a)
local b={}
b.Panel_11=function()a:_btnAddHandler()end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/chess/chessHero/compnent/ChessHeroinfoGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_check_hero_gift_cell")
a:addChild(a.panel)
a.Label_desc=a.panel:getUIByName("Label_hero_gift")
end
function setData(a,b,c)
a._giftId=b
a._index=c
local d=g.databaseManager.herogiftReader:getRowById(a._giftId[2])
a.Label_desc:setText(d.des)
end end)
_R("game/modules/chess/chessMain/ChessProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChessConst=_RC"ChessConst"
ChessCopyDto=_RS"chess.ChessCopyDto"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.chessData,g.mainData.chessBagData}end
function checkDataAvialable(a,b,c)
if c then
g.mainData.chessData.isok=false
g.mainData.chessBagData.isok=false
end
super.checkDataAvialable(a,b)
end
function regSCPush(a)
g.network:regPushCallback(g.netConst.SC_CHESS_BATTLE_DONE,function(b)a:_scRoundFightHandler(b)end)
end
function removeSCPush(a)g.network:removePushCallback(g.netConst.SC_CHESS_BATTLE_DONE)end
function getMatchLeastTime(a)
local b=g.mainData.chessData:getMatchStartTime()or 0
return b+g.databaseManager.chessConfigReader:getDbByKey("match_time")-g.timeManager:getServerTime()
end
function getReadyLeastTime(a)
local b=g.mainData.chessData:getRedayStartTime()
return b+g.databaseManager.chessConfigReader:getDbByKey("ready_time")-g.timeManager:getServerTime()
end
function getFightLeastTime(a)
local b=a._fightStartTime
return b+g.databaseManager.chessConfigReader:getDbByKey("fight_time")-g.timeManager:getServerTime()
end
function getUnionData(a)return g.mainData.chessData:getUnionData()end
function isHasGame(a)
if g.mainData.chessData.gameIdState==1 then
return false
else
return true
end
end
function isInFighting(a)
if g.mainData.chessData.timeState==ChessConst.CHESS_STATE_FIGHT then
return true
end
return false
end
function isDead(a)return g.mainData.chessData.hp<=0 end
function _goFightReady(a)
g.moduleManager.close(g.panelNameConst.chessHeroShopPanel)
g.moduleManager.close(g.panelNameConst.chessHeroInfoPanel)
g.moduleManager.close(g.panelNameConst.chessUnionInfoPanel)
g.moduleManager.close(g.panelNameConst.chessBagPanel)
sendNotification(g.noteConst.NOTE_CHESS_CANCLE_DRAGITEM)
end
function enterFight(a)
a:_goFightReady()
if a:isDead()then a:viewFith()return end
if a._fightTag then return end
local b=g.mainData.chessData:getCurFightData()
if b then
a._fightStartTime=g.mainData.chessData:getFightStartTime()
local c=a:getFightLeastTime()
if c<=5 then a:viewFith()return end
g.tipsManager:showWaitLayer()
local d=g.mainData.chessData.gameId
a:csGetRecordById(d,b.recordId,function(b)
a:_goToFight(b)
end)
else
g.tipsManager:showWaitLayer()
Logger.showTrace("===========等待推送")
end
end
function _scRoundFightHandler(a,b)
Logger.showTrace("===========拿到战报推送！")
if a:isDead()then a:viewFith()return end
a:_goToFight(b)
end
function _goToFight(a,b)
a:_goFightReady()
g.tipsManager:hideWaitLayer()
Logger.showTrace("===========self._fightTag = %s",a._fightTag)
if a._fightTag then return end
a._fightTag=true
a._fightStartTime=b.start_time
local c=a:getFightLeastTime()
if c<=5 then a:viewFith()return end
local d=g.mainData.chessData:getMyDto()
local e=function()a:_checkFightOver(b)end
local f={
fightReport=b.record,
endCallBack=e,
lesatTime=c,
myName=d.name
}
g.battleManager:creatFight(g.fightConst.CHESS_FIGHT,f)
end
function _checkFightOver(a,b)
local c=a:getFightLeastTime()+1
if c>0 then
local d={}
d.lesatTime=c
d.endCallBack=function()a:_fightOver(b)end
g.moduleManager.open(g.panelNameConst.chessFightTimerPanel,d)
else
a:_fightOver(b)
end
end
function _fightOver(a,b)
local c=b.result or 3
a._fightTag=false
Logger.showTrace("=======战斗结束")
local d=nil
if b.is_over==1 then
Logger.showTrace("======打开排名信息面板")
g.moduleManager.open(g.panelNameConst.chessRankPanel,{rank=b.final_rank})
return
elseif b.is_dead==1 then
Logger.showTrace("========玩家死亡")
d=function()g.moduleManager.open(g.panelNameConst.chessEndPanel,{rank=b.final_rank})end
else
d=function()g.moduleManager.open(g.panelNameConst.chessCopyPanel,args)end
local e=ChessCopyDto:new()
e.copyType=c
if g.chessConst.CHESS_PVE_SWITCH then
if b.drop and next(b.drop)then
local f={}
for h,i in pairs(b.drop)do
table.insert(f,{i.item_template_id,1})
end
e.dropEquipData=f
end
end
local j=g.databaseManager.chessConfigReader:getDbByKey("streak_coin")
local k=0
if b.repeat_times then k=math.abs(b.repeat_times)end
for l,m in pairs(j)do
if m[1]==k then
e.repeatTimes=k
break
end
end
e.goldReward=b.goldReward
e.subHp=b.hp
e.exp=b.exp_add_num
d=function()g.moduleManager.open(g.panelNameConst.chessCopyPanel,e)end
end
a:csGetInfo(function()
if d then d()end
sendNotification(g.noteConst.NOTE_CHESS_ROUND_FIGHT_OVER)
end)
end
function viewFith(a)
Logger.showTrace("==========观战 viewFith")
a._fightStartTime=g.mainData.chessData:getFightStartTime()
local b=a:getFightLeastTime()+1
local c={}
c.lesatTime=b
c.endCallBack=function()
a:csGetInfo(function()
if g.mainData.chessData:isOverGame()then
g.moduleManager.open(g.panelNameConst.chessRankPanel)
end
sendNotification(g.noteConst.NOTE_CHESS_ROUND_FIGHT_OVER)
end)
end
g.moduleManager.open(g.panelNameConst.chessFightTimerPanel,c)
end
function csTestFormGame(a,b)
g.network:sendMsg("chess.formGame",function(a,c)
if b then b()end
end,{})
end
function csGetInfo(a,b)
g.network:sendMsg(g.netConst.CS_CHESS_GETINGO,function(a,c)
Logger.showTrace("===自走棋getInfo=======%s",a)
g.mainData.chessData:freshInfo(a)
if b then b()end
end,{})
end
function csMatch(a,b)
g.network:sendMsg(g.netConst.CS_CHESS_MATCH,function(a,c)
Logger.showTrace("===自走棋匹配=======%s",a)
if a.ret=="not_in_match_time"then
g.alertSuspend:showAlert(lang("translate_2454"))
elseif a.ret=="ok"then
g.mainData.chessData:matchSuccess(a)
if b then b()end
end
end,{})
end
function csReady(a,b)
g.network:sendMsg(g.netConst.CS_CHESS_READY,function(a,c)
Logger.showTrace("===自走棋准备=======%s",a)
if a.ret=="ok"then
if b then b()end
end
end,{})
end
function csGetRecordById(a,b,c,d)
g.network:sendMsg(g.netConst.CS_CHESS_FETCH_BATTLEINFO,function(a,b)
Logger.showTrace("===自走棋战报=======%s",a)
if d then d(a)end
end,{b,c})
end
function csBuyExp(a,b)
local c=g.databaseManager.chessConfigReader:getDbByKey("exp_cost")
if g.mainData.chessData.goldCoin<c then
g.alertSuspend:showAlert(lang("translate_2444"))
return
end
g.network:sendMsg(g.netConst.CS_CHESS_BUY_EXP,function(a,d)
Logger.showTrace("===购买经验=======%s",a)
if a.ret=="status_wrong"then
g.alertSuspend:showAlert(lang("translate_2446"))
return
elseif a.ret=="max_level"then
g.alertSuspend:showAlert(lang("translate_2455"))
return
elseif a.ret=="ok"then
local e=g.databaseManager.chessConfigReader:getDbByKey("get_exp")
g.mainData.chessData:buyExpSuccess(c*-1,e)
if b then b(a)end
end
end,{})
end
function csGetRank(a,b)
g.network:sendMsg(g.netConst.CS_CHESS_GETRANK,function(a,c)
Logger.showTrace("===排名=======%s",a)
g.mainData.chessData:setRankData(a)
if b then b()end
end,{})
end
function csGetPointRank(a,b)
g.network:sendMsg(g.netConst.CS_CHESS_POINT_RANKLIST,function(a,c)
Logger.showTrace("===积分排名=======%s",a)
g.mainData.chessData:setPointRankData(a)
if b then b()end
end,{})
end
function getPointRankData(a)return g.mainData.chessData:getPointRankData()end
function getRewardData(a)
if a._rankRewardDatalist then return a._rankRewardDatalist end
a._rankRewardDatalist={}
local b=g.databaseManager.chessIntegralReader:getAllIds()
for c,d in pairs(b)do
local e={}
e.id=d
e.record=g.databaseManager.chessIntegralReader:getRowById(d)
table.insert(a._rankRewardDatalist,e)
end
return a._rankRewardDatalist
end end)
_R("game/modules/chess/chessMain/ChessScene",function(...) module(...,_SU"BaseScene",_PS)
ChessProxy=_RM"chess.chessMain.ChessProxy"
function getName(a)return g.sceneNameConst.chessScene end
function dispose(a)
a:_removeTrriger()
a:removeNote()
super.dispose(a)
end
_B(_M,"ctor",1570)
function addNote(a)
regNotification(g.noteConst.NOTE_CHESS_MATCH_SUCCESS,a._noteMatchSuccessHandler,a)
regNotification(g.noteConst.NOTE_CHESS_MATCH_FAILD,a._noteMatchFaildHandler,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_CHESS_MATCH_SUCCESS,a)
removeNotification(g.noteConst.NOTE_CHESS_MATCH_FAILD,a)
end
function enterShow(a)
a._proxy:csGetInfo(function()
g.chessRedTree:dataReady()
a:_initLayout()
a:_initScene()
a:addNote()
a:sceneReady()
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_base")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_match_time")
a.Button_begin=a.panel:getUIByName("Button_begin")
a.Panel_Time=a.panel:getUIByName("Image_match_time")
a.Panel_Time:setVisible(false)
end
function _initScene(a)
if g.mainData.userdata.chess_isClose==true then return end
if a._proxy:isHasGame()and not a._proxy:isDead()then
g.moduleManager.open(g.panelNameConst.chessMainPanel)
else
end
end
function _csMatchCallBack(a)
local b=a._proxy:getMatchLeastTime()
if b<=0 then return end
a.Panel_Time:setVisible(true)
a.Button_begin:setTouchEnabled(false)
g.util:shader(a.Button_begin,1,true)
a.Label_time:setText(b)
local c=function()
a.Label_time:setText(b)
b=b-1
end
local d=function()a:_trrigeTimeEndCb()end
a._trrigeTimer=g.timerManager:addTimer(1,c,d,b,nil,nil,0)
end
function _trrigeTimeEndCb(a)a:_removeTrriger()a.Label_time:setText(0)end
_B(_M,"_removeTrriger",2572)
function _noteMatchSuccessHandler(a)
a:_removeTrriger()
g.util:shader(a.Button_begin,0,true)
a.Button_begin:setTouchEnabled(true)
a.Panel_Time:setVisible(false)
g.moduleManager.open(g.panelNameConst.chessReadyPanel)
end
function _noteMatchFaildHandler(a)
g.util:shader(a.Button_begin,0,true)
a.Button_begin:setTouchEnabled(true)
a.Panel_Time:setVisible(false)
g.alertSuspend:showAlert(lang("translate_2451"))
end
function _btnBegainHandler(a)a._proxy:csMatch(function()a:_csMatchCallBack()end)end
_B(_M,"_btnBackHandler",531)
function _btnRankListHandler(a)
if g.mainData.userdata.chess_isClose==true then
g.alertSuspend:showAlert(lang("translate_2454"))
return
end
g.moduleManager.open(g.panelNameConst.chessPointRankPanel)
end
function _creatEventTb(a)
local b={}
b.Button_begin=function()a:_btnBegainHandler()end
b.Button_back=function()a:_btnBackHandler()end
b.Button_state=function()g.moduleManager.open(g.panelNameConst.introductionPanel,65)end
b.Button_rank_list=function()a:_btnRankListHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_begin=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_state=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end end)
_R("game/modules/chess/chessMain/compnent/ChessPlayerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_player_list_cell")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_level=a.panel:getUIByName("Label_level_left")
a.Label_hp=a.panel:getUIByName("Label_hp")
a.Label_coin=a.panel:getUIByName("Label_coin")
a._hpPro=a.panel:getUIByName("ProgressBar_hp")
a._hpPro:setDirection(1)
end
function setData(a,b,c)
a._playerDto=b
a._index=c
a.Label_name:setText(a._playerDto.name)
a.Label_level:setText(a._playerDto.level)
a.Label_hp:setText(a._playerDto.hp)
a._hpPro:setPercent(a._playerDto.hp/a._playerDto.hpMax*100)
a.Label_coin:setText(a._playerDto.goldCoin)
end end)
_R("game/modules/chess/chessMain/compnent/ChessPlayerCompnent",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessPlayerCell=_RM"chess.chessMain.compnent.ChessPlayerCell"
ChessProxy=_RM"chess.chessMain.ChessProxy"
_B(_M,"createInstance",239,"dispose",224,"ctor",2390)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_players")
a:addChild(a.panel)
a.ListView_players=a.panel:getUIByName("ListView_players")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_players,ChessPlayerCell,50,1,1,100,5)
end
function freshUI(a)local b=g.mainData.chessData:getPlayers()a._listViewAdapter:resetData(b)end end)
_R("game/modules/chess/chessMain/compnent/ChessReadyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function dispose(a)
a:_removeNote()
a._heroIcon:dispose()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHESS_READY_STATE_CHANGE,a._freshReadyState,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CHESS_READY_STATE_CHANGE,a)end
_B(_M,"ctor",1756)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_match_head")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_head=a.panel:getUIByName("Image_head")
a._heroIcon=BaseHeroIcon:new()
a.Image_head:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-40,-40))
g.util:shader(a,1,true)
end
function setData(a,b,c)
a._palyerDto=b
a._index=c
a._heroIcon:setHtid(a._palyerDto.utid,80,a._palyerDto:getHeadPicByHtid(a._palyerDto.utid,nil,a._palyerDto.dressId))
a.Label_name:setText(a._palyerDto.name)
a:_freshReadyState()
end
function _freshReadyState(a)
if a._palyerDto.isReady then
g.util:shader(a,0,true)
else
g.util:shader(a,1,true)
end
end end)
_R("game/modules/chess/chessMain/compnent/ChessStarItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_star_cell")
a:addChild(a.panel)
a._starImages={
a.panel:getUIByName("Image_star1"),
a.panel:getUIByName("Image_star2"),
a.panel:getUIByName("Image_star3"),
}
end
function setData(a,b)
local c=b.lightNum or 0
if c==0 then a.panel:setVisible(false)end
a.panel:setVisible(true)
for d=1,#a._starImages do
if d<=c then
a._starImages[d]:setVisible(true)
else
a._starImages[d]:setVisible(false)
end
end
end end)
_R("game/modules/chess/chessMain/compnent/ChessUnionCompnent",function(...) module(...,_SU"BaseUI",_PS)
ChessUnionItem=_RM"chess.chessMain.compnent.ChessUnionItem"
ChessProxy=_RM"chess.chessMain.ChessProxy"
LINE_NUM=4
_B(_M,"createInstance",239,"dispose",224,"ctor",2390)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_union")
a:addChild(a.panel)
a.Panel_union=a.panel:getUIByName("Panel_union")
end
function freshUnion(a)
a:_cleanUnion()
local b=a._proxy:getUnionData()
a._x=0
a._y=200-60
a._width=50
local c=0
a._unionItemMap={}
for d,e in pairs(b)do
local f=ChessUnionItem:new()
f:setData(e)
f:setPosition(ccp(a._x,a._y))
a.Panel_union:addChild(f)
a._unionItemMap[e.id]=f
a._x=a._x+a._width
c=c+1
if c%4==0 then
a._y=a._y-60
a._x=0
end
end
end
function _cleanUnion(a)
if a._unionItemMap then
for b,c in pairs(a._unionItemMap)do
c:dispose()
end
end
a.Panel_union:removeAllChildrenWithCleanup(true)
end end)
_R("game/modules/chess/chessMain/compnent/ChessUnionIcon",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_formain_head_cell")
a:addChild(a.panel)
a.Image_union=a.panel:getUIByName("Image_union")
end
function setDataById(a,b)
a._unionId=b
local c=g.databaseManager.chessUnionReader:getRowById(a._unionId)
a.Image_union:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,c.union_icon))
end end)
_R("game/modules/chess/chessMain/compnent/ChessUnionItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_union_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_union=a.panel:getUIByName("Image_union")
a.ImageActives={
a.panel:getUIByName("Image_union_active1"),
a.panel:getUIByName("Image_union_active2"),
a.panel:getUIByName("Image_union_active3"),
}
a.Label_union_level=a.panel:getUIByName("Label_union_level")
a.Label_union_name=a.panel:getUIByName("Label_union_name")
end
function setData(a,b,c)
a._unionDto=b
a._isShowInfo=c
a.Label_union_name:setText(a._unionDto.record.name)
a.Label_union_level:setText(a._unionDto.level)
for d=1,#a.ImageActives do
if d<=a._unionDto.level then
a.ImageActives[d]:setVisible(true)
else
a.ImageActives[d]:setVisible(false)
end
end
a.Image_union:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,a._unionDto.record.union_icon))
if a._unionDto.level>0 then
a.Label_union_level:setVisible(true)
a:setOpacity(255)
else
a:setOpacity(255/2)
a.Label_union_level:setVisible(false)
end
end
function _btnClickHandler(a)
Logger.showTrace("==============hehehhehehe")
local b={}
b.unionDto=a._unionDto
g.moduleManager.open(g.panelNameConst.chessUnionInfoPanel,b)
end
function _creatEventTb(a)
local b={}
b.Panel_50=function()a:_btnClickHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Panel_50=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end end)
_R("game/modules/chess/chessMain/compnent/ChessUnionItem2",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_shop_union_cell")
a:addChild(a.panel)
a.Image_union=a.panel:getUIByName("Image_union")
a.Label_union_name=a.panel:getUIByName("Label_union_name")
end
function setData(a,b)
a._unionDto=b
a.Label_union_name:setText(a._unionDto.record.name)
a.Image_union:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,a._unionDto.record.union_icon))
end end)
_R("game/modules/chess/chessMain/compnent/ChessUnionSmallItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_union_cell_small")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_union=a.panel:getUIByName("Image_union")
a.ImageActives={
a.panel:getUIByName("Image_union_active1"),
a.panel:getUIByName("Image_union_active2"),
a.panel:getUIByName("Image_union_active3"),
}
a.Label_union_level=a.panel:getUIByName("Label_union_level")
end
function setData(a,b,c)
a._unionDto=b
a._isShowInfo=c
a.Label_union_level:setText(a._unionDto.level)
for d=1,#a.ImageActives do
if d<=a._unionDto.level then
a.ImageActives[d]:setVisible(true)
else
a.ImageActives[d]:setVisible(false)
end
end
a.Image_union:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,a._unionDto.record.union_icon))
end
function _btnClickHandler(a)
local b={}
b.unionDto=a._unionDto
g.moduleManager.open(g.panelNameConst.chessUnionInfoPanel,b)
end
function _creatEventTb(a)
local b={}
b.Panel_50=function()
end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/chess/chessMain/compnent/ChessVsPlayerCompnent",function(...) module(...,_SU"BaseUI",_PS)
ChessProxy=_RM"chess.chessMain.ChessProxy"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeHeroView(a._myArma)
a:_removeHeroView(a._enemyArma)
a:_clearHeroRes()
super.dispose(a)
end
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_vs_player")
a:addChild(a.panel)
a.Panel_right_leader=a.panel:getUIByName("Panel_right_leader")
a.Panel_left_leader=a.panel:getUIByName("Panel_left_leader")
end
function _startMotionReady(a)
if a._myArma==nil then
local b=g.mainData.chessData:getMyDto()
a._myArma=a:_createArmature(b,a.Panel_left_leader)
end
a:_removeHeroView(a._enemyArma)
local c=g.mainData.chessData:getCruEnemyDto()
a._enemyArma=nil
if c==nil then return false end
a._enemyArma=a:_createArmature(c,a.Panel_right_leader)
a._enemyArma:setDirection(-1)
return true
end
function startMotion(a,b)
if not a:_startMotionReady()then return end
a.Panel_right_leader:setVisible(true)
a.Panel_left_leader:setVisible(true)
end
function stopMontion(a)
a.Panel_right_leader:setVisible(false)
a.Panel_left_leader:setVisible(false)
end
function _createArmature(a,b,c)
local d=b:getMotionId()
a:_loadHeroRes(d)
local e={type=g.modelConst.MT_USERSPRITE,motion_id=d}
local f=g.actionDisplayManager:creatActionSprite(e)
c:addNode(f)
return f
end
function _removeHeroView(a,b)
if(b)then
if b.class_name=="LihuiSprite"then
b:dispose()
end
if b:getParent()then
b:removeFromParentAndCleanup(true)
end
b=nil
end
end
_B(_M,"_loadHeroRes",4710,"_clearHeroRes",3784) end)
_R("game/modules/chess/chessMain/data/ChessFightData",function(...) module(...,_SC"BindableData",_PS)
ChessPlayerDto=_RS"chess.ChessPlayerDto"
ChessHeroDto=_RS"chess.ChessHeroDto"
ChessConst=_RC"ChessConst"
_players=nil
_formationHeroMap=nil
_hasHeroMap=nil
_enemyDto=nil
_roundReadyStartTime=nil
_fightRecordMap=nil
_ins=nil
_B(_M,"ins",951)
function clearData(a)
a._players=nil
a._fightRecordMap=nil
a._enemyDto=nil
a._formationHeroMap=nil
a._hasHeroMap=nil
end
_B(_M,"ctor",223)
function setPlayerData(a,b)
a._players={}
local c=b or{}
for d,e in pairs(c)do
local f=ChessPlayerDto:new()
f:setData(e)
table.insert(a._players,f)
end
end
function getPlayerData(a)
table.sort(a._players,function(a,b)
return a.hp>b.hp
end)
return a._players
end
function freshFormationData(a,b)
a._formationHeroMap={}
b=b or{}
for c,d in pairs(b)do
local e=ChessHeroDto:new()
local f=tonumber(c)
e:setData(d,f)
e:setBindFormation(true)
a._formationHeroMap[f]=e
end
end
function freshEnemyDto(a,b)
Logger.showTrace("========敌人数据 = %s",b)
a._enemyDto=nil
if g.chessConst.CHESS_PVE_SWITCH then
if b.isNpc==1 then
local c=ChessPlayerDto:new()
c:setDataByNpc(b)
a._enemyDto=c
elseif b.isNpc==0 then
for d,e in pairs(a._players)do
if b.pid==e.pid and b.server_id==e.serverId and b.uuid==e.uuid then
a._enemyDto=e
break
end
end
end
else
for f,h in pairs(a._players)do
if b.pid==h.pid and b.server_id==h.serverId and b.uuid==h.uuid then
a._enemyDto=h
break
end
end
end
end
function freshHasHeroData(a,b)
a._hasHeroMap={}
b=b or{}
for c,d in pairs(b)do
local e=ChessHeroDto:new()
local f=tonumber(c)
e:setData(d,f)
e:setBindFormation(false)
a._hasHeroMap[f]=e
end
end
function setFightData(a,b)
local c=b or{}
a._fightRecordMap={}
for d,e in pairs(b)do
a._fightRecordMap[tonumber(d)]={recordId=e}
end
a._fightFinishTime=c.fightTinishTime
end
function getFightDataByRound(a,b)return a._fightRecordMap[b]end
function freshReadyState(a,b)
Logger.showTrace("======== 准备推送数据 = %s",b)
for c,d in pairs(a._players)do
if b.uuid==d.uuid then
d.isReady=true
break
end
end
end
function getHasReadyNum(a)
local b=0
for c,d in pairs(a._players)do
if d.isReady then
b=b+1
end
end
return b
end
function isAllReady(a)
if not a._players then return false end
for b,c in pairs(a._players)do
if not c.isReady then return false end
end
return true
end
function getEnemyDto(a)return a._enemyDto end
function getMyDto(a)
for b,c in pairs(a._players)do
if c:isMe()then
return c
end
end
end
function getHasNumByHid(a,b)
local c=0
for d,e in pairs(a._formationHeroMap)do
if e.hid==b then
c=c+3^(e.level-1)
end
end
for f,g in pairs(a._hasHeroMap)do
if g.hid==b then
c=c+3^(g.level-1)
end
end
return c
end
function getFormationHeroData(a)return a._formationHeroMap end
function getHasHeroData(a)return a._hasHeroMap end
function changeSlot(a,b,c,d)
local e,f
if b==ChessConst.CHESS_CHANGE_FORMATION_KIND1 then
e=a._formationHeroMap[c]
f=a._formationHeroMap[d]
a._formationHeroMap[c]=f
a._formationHeroMap[d]=e
a:_freshPos(f,c,e,d)
elseif b==ChessConst.CHESS_CHANGE_FORMATION_KIND2 then
a:_freshPos(a._formationHeroMap[d],c,a._hasHeroMap[c],d)
a._formationHeroMap[d],a._hasHeroMap[c]=a._hasHeroMap[c],a._formationHeroMap[d]
if a._formationHeroMap[d]then
a._formationHeroMap[d]:setBindFormation(true)
end
if a._hasHeroMap[c]then
a._hasHeroMap[c]:setBindFormation(false)
end
elseif b==ChessConst.CHESS_CHANGE_FORMATION_KIND3 then
e=a._hasHeroMap[c]
f=a._hasHeroMap[d]
a._hasHeroMap[c]=f
a._hasHeroMap[d]=e
a:_freshPos(f,c,e,d)
end
if e then
e:freshEquipBindInfo()
end
if f then
f:freshEquipBindInfo()
end
end
function _freshPos(a,b,c,d,e)
if b then
b.pos=c
end
if d then
d.pos=e
end
end end)
_R("game/modules/chess/chessMain/panel/ChessMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ChessFormationCompnent=_RM"chess.formation.ChessFormationCompnent"
ChessUnionCompnent=_RM"chess.chessMain.compnent.ChessUnionCompnent"
ChessPlayerCompnent=_RM"chess.chessMain.compnent.ChessPlayerCompnent"
ChessVsPlayerCompnent=_RM"chess.chessMain.compnent.ChessVsPlayerCompnent"
ChessFormationProxy=_RM"chess.formation.ChessFormationProxy"
ChessProxy=_RM"chess.chessMain.ChessProxy"
ChessConst=_RC"ChessConst"
function getName(a)return g.panelNameConst.chessMainPanel end
function dispose(a)
a:_removeNote()
a:_removeTrriger()
a._formationUI:dispose()
a._unionCompnent:dispose()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHESS_CHANGE_SLOT_SUCCESS,a._noteSlotChangeHandler,a)
regNotification(g.noteConst.NOTE_CHESS_HERO_BUY_SUCCESS,a._buyHeroSuccessHandler,a)
regNotification(g.noteConst.NOTE_CHESS_ROUND_FIGHT_OVER,a._noteRundFightOverHandler,a)
regNotification(g.noteConst.NOTE_CHESS_COPY_PANEL_CLOSE,a._noteCopyPanelCloseHandler,a)
g.mainData.chessData:bindSetter("goldCoin",a._goldCoinChange,a)
regNotification(g.noteConst.NOTE_CHESS_SELL_HERO_SUCCESS,a._noteCellHeroSuccessHandler,a)
regNotification(g.noteConst.NOTE_CHESS_VIEW_FIGHT,a._noteViewFightHandler,a)
regNotification(g.noteConst.NOTE_CHESS_RED_CHANGE,a._freshRedDot,a)
a._proxy:regSCPush()
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CHESS_CHANGE_SLOT_SUCCESS,a)
removeNotification(g.noteConst.NOTE_CHESS_HERO_BUY_SUCCESS,a)
removeNotification(g.noteConst.NOTE_CHESS_ROUND_FIGHT_OVER,a)
removeNotification(g.noteConst.NOTE_CHESS_COPY_PANEL_CLOSE,a)
g.mainData.chessData:unbindSetter("goldCoin",a)
removeNotification(g.noteConst.NOTE_CHESS_SELL_HERO_SUCCESS,a)
removeNotification(g.noteConst.NOTE_CHESS_VIEW_FIGHT,a)
removeNotification(g.noteConst.NOTE_CHESS_RED_CHANGE,a)
a._proxy:removeSCPush()
end
function ctor(a)
super.ctor(a)
a._proxy=ChessProxy:ins()
a._formationProxy=ChessFormationProxy:ins()
end
function showFinished(a)
a._proxy:checkDataAvialable(function()
a:_initLayout()
a:_initPanel()
a:_addNote()
a:_freshRedDot()
a:panelReady()
end,true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_main")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_time")
a.Panel_player=a.panel:getUIByName("Panel_player")
a.Label_level_left=a.panel:getUIByName("Label_level_left")
a.Label_level_right=a.panel:getUIByName("Label_level_right")
a.Label_name_left=a.panel:getUIByName("Label_name_left")
a.Label_name_right=a.panel:getUIByName("Label_name_right")
a.Label_hp_left=a.panel:getUIByName("Label_hp_left")
a.Label_hp_right=a.panel:getUIByName("Label_hp_right")
a.Panel_round=a.panel:getUIByName("Panel_round")
a.Label_round=a.panel:getUIByName("Label_round")
a.Label_level_num=a.panel:getUIByName("Label_level_num")
a.Label_chess_limit=a.panel:getUIByName("Label_chess_limit")
a.Label_buy_exp_cost=a.panel:getUIByName("Label_buy_exp_cost")
a.Panel_formain=a.panel:getUIByName("Panel_formain")
a._vsPlayerCompnent=ChessVsPlayerCompnent:new()
a.Panel_formain:addChild(a._vsPlayerCompnent)
a._formationUI=ChessFormationCompnent:new()
a.Panel_formain:addChild(a._formationUI)
a._formationUI:regSlot()
a.Panel_union=a.panel:getUIByName("Panel_union")
a._leftPro=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_left"))
a._rightPro=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_right"))
a._rightPro:setDirection(1)
a._expPro=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_exp"))
a.Label_exp=a.panel:getUIByName("Label_exp")
a.Label_win=a.panel:getUIByName("Label_win")
a.Label_lose=a.panel:getUIByName("Label_lose")
a.Label_draw=a.panel:getUIByName("Label_draw")
a.Panel_players=a.panel:getUIByName("Panel_players")
a._playerCompnent=ChessPlayerCompnent:new()
a.Panel_players:addChild(a._playerCompnent)
a.Label_coin=a.panel:getUIByName("Label_coin")
a.Panel_mask=a.panel:getUIByName("Panel_mask")
a.Button_back=a.panel:getUIByName("Button_back")
a.Panel_mask:setVisible(false)
a.Button_back:setVisible(false)
a.Panel_round:setVisible(true)
a.Panel_player:setVisible(false)
a.Label_time:setText(0)
a.Button_bag=a.panel:getUIByName("Button_bag")
a.Image_bag_red=a.panel:getUIByName("Image_bag_red")
a.Button_bag:setVisible(g.chessConst.CHESS_PVE_SWITCH)
end
function _initPanel(a)
if a._proxy:isInFighting()then
a:_freshPlayersInfo()
a:_freshUnion()
a._formationUI:freshInfo()
a._playerCompnent:freshUI()
a._proxy:enterFight()
else
a:_freshReady()
a:_btnShopHandler()
end
end
function _freshReady(a)
a:_addTriggerTimer()
a:_freshPlayersInfo()
a:_freshUnion()
a._formationUI:freshInfo()
a._playerCompnent:freshUI()
end
function _addTriggerTimer(a)
a:_removeTrriger()
a._leastTime=a._proxy:getReadyLeastTime()
Logger.showTrace("==========准备剩余时间 = %s",a._leastTime)
if a._leastTime<=0 then
a._leastTime=2
end
local b=function()a:_triggerTimePerCb()end
local c=function()a:_triggerTimeEndCb()end
a._triggerTimer=g.timerManager:addTimer(1,b,c,a._leastTime,nil,nil,0)
b()
end
function _triggerTimePerCb(a)
if a._leastTime>10 and(not a._proxy:isDead())then
a.Panel_round:setVisible(true)
a.Panel_player:setVisible(false)
else
a.Panel_round:setVisible(false)
a.Panel_player:setVisible(true)
end
if a._leastTime==10 and(not a._proxy:isDead())then
a._vsPlayerCompnent:startMotion()
end
a.Label_time:setText(a._leastTime)
a._leastTime=a._leastTime-1
end
function _triggerTimeEndCb(a)
a:_removeTrriger()
a._proxy:csGetInfo(function()
if a._proxy:isInFighting()then
Logger.showTrace("============准备计时结束后，顺利进入战斗")
a._proxy:enterFight()
else
Logger.showTrace("============准备计时结束后，依然准备")
a:_freshReady()
end
end)
end
_B(_M,"_removeTrriger",2571)
function _freshPlayersInfo(a)
a._myDto=g.mainData.chessData:getMyDto()
a.Label_name_left:setText(a._myDto.name)
a.Label_level_left:setText(a._myDto.level)
a.Label_hp_left:setText(a._myDto.hp)
local b=g.mainData.chessData:getRound()
a.Label_round:setText(string.format(lang("translate_2441"),b))
a._leftPro:setPercent(a._myDto.hp/a._myDto.hpMax*100)
local c=g.mainData.chessData:getFightRecordNum()
a.Label_win:setText(c[1])
a.Label_lose:setText(c[2])
a.Label_draw:setText(c[3])
a.Label_level_num:setText(a._myDto.level)
if a._myDto:getNextLevelExp()==0 then
a._expPro:setPercent(100)
a.Label_exp:setText(a._myDto.exp)
else
a._expPro:setPercent(a._myDto:getCurLevelExp()/a._myDto:getNextLevelExp()*100)
a.Label_exp:setText(a._myDto:getCurLevelExp().."/"..a._myDto:getNextLevelExp())
end
a.Label_coin:setText(g.mainData.chessData.goldCoin)
a:_freshFormationNum()
local d=g.databaseManager.chessConfigReader:getDbByKey("exp_cost")
a.Label_buy_exp_cost:setText("x"..d)
a:_freshEnmey()
end
function _freshEnmey(a)
a._enemyDto=g.mainData.chessData:getCruEnemyDto()
if a._enemyDto==nil then return end
a.Label_name_right:setText(a._enemyDto.name)
a.Label_level_right:setText(a._enemyDto.level)
a.Label_hp_right:setText(a._enemyDto.hp)
a._rightPro:setPercent(a._enemyDto.hp/a._enemyDto.hpMax*100)
end
function _freshFormationNum(a)
local b=a._formationProxy:getNumOfFormation()
local c=a._formationProxy:getMaxNumOfFormation()
a.Label_chess_limit:setText(b.."/"..c)
end
function _freshUnion(a)
if a._unionCompnent==nil then
a._unionCompnent=ChessUnionCompnent:new()
a.Panel_union:addChild(a._unionCompnent)
end
a._unionCompnent:freshUnion()
end
function _goldCoinChange(a)a.Label_coin:setText(g.mainData.chessData.goldCoin)end
function _noteSlotChangeHandler(a,b)
local c=b.data
if c.kind==ChessConst.CHESS_CHANGE_FORMATION_KIND2 then
a:_freshUnion()
end
a:_freshFormationNum()
a._formationUI:freshInfo()
end
function _buyHeroSuccessHandler(a)a._formationUI:freshInfo()a:_freshFormationNum()end
function _noteRundFightOverHandler(a)
a._vsPlayerCompnent:stopMontion()
if g.mainData.chessData:isOverGame()then
a.Panel_mask:setVisible(true)
a._playerCompnent:freshUI()
elseif a._proxy:isDead()then
Logger.showTrace("================观战 观战 观战 刷新显示")
a.Panel_mask:setVisible(true)
a:_freshReady()
else
a._openShopTag=true
if a._proxy:isInFighting()then
a._proxy:viewFith()
else
a:_freshReady()
end
end
end
function _noteViewFightHandler(a)a.Button_back:setVisible(true)end
function _noteCopyPanelCloseHandler(a)
if a._openShopTag then
a._openShopTag=false
g.moduleManager.open(g.panelNameConst.chessHeroShopPanel)
end
end
function _noteCellHeroSuccessHandler(a)
Logger.showTrace("===============出售伙伴成功")
a._formationUI:freshInfo()
a:_freshUnion()
a:_freshFormationNum()
a:_freshPlayersInfo()
a._playerCompnent:freshUI()
end
function _freshRedDot(a)
g.chessRedTree:freshUIState(a.Image_bag_red,g.redDotNodeConst.RED_CHESS_BAG_NEWITEM,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end
function _btnShopHandler(a)g.moduleManager.open(g.panelNameConst.chessHeroShopPanel)end
function _btnBagHandler(a)g.moduleManager.open(g.panelNameConst.chessBagPanel)end
function _btnBuyExpHandler(a)
a._proxy:csBuyExp(function()
a:_freshPlayersInfo()
end)
end
_B(_M,"_btnBackHandler",143)
function _creatEventTb(a)
local b={}
b.Button_buy_exp=function()a:_btnBuyExpHandler()end
b.Button_shop=function()a:_btnShopHandler()end
b.Button_bag=function()a:_btnBagHandler()end
b.Button_back=function()a:_btnBackHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_buy_exp=g.soundConst.SOUND_CHESS_BUY_EXP
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_back=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/chess/chessMain/panel/ChessReadyPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessReadyCell=_RM"chess.chessMain.compnent.ChessReadyCell"
ChessProxy=_RM"chess.chessMain.ChessProxy"
function getName(a)return g.panelNameConst.chessReadyPanel end
function dispose(a)
a:_removeTrriger()
a:_removeNote()
a._listViewAdapter:dispose()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHESS_READY_STATE_CHANGE,a._readyChangeHandler,a)
regNotification(g.noteConst.NOTE_CHESS_READY_TIMEOUT,a._noteReadyTimeoutHandler,a)
regNotification(g.noteConst.NOTE_CHESS_ALL_READY_SUCCESS,a._noteAllReadyHandler,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CHESS_READY_STATE_CHANGE,a)
removeNotification(g.noteConst.NOTE_CHESS_READY_TIMEOUT,a)
removeNotification(g.noteConst.NOTE_CHESS_ALL_READY_SUCCESS,a)
end
_B(_M,"ctor",1570)
function showFinished(a)
a:_initLayout()
a:_initPanel()
a:_addNote()
a:panelReady()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_match")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_now=a.panel:getUIByName("Label_now")
a.List_view=a.panel:getUIByName("ListView_head")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.List_view,ChessReadyCell,100,1,1,100,10)
a.Button_ready=a.panel:getUIByName("Button_ready")
end
function _initPanel(a)
a.Label_now:setText(string.format(lang("translate_2452"),g.mainData.chessData:getHasReadyNum()))
a._playerList=g.mainData.chessData:getPlayers()
a._listViewAdapter:resetData(a._playerList)
a:_addTrigerTimer()
end
function _addTrigerTimer(a)
local b=g.databaseManager.chessConfigReader:getDbByKey("load_time")
if b<=0 then return end
a.Label_time:setText(b)
local c=function()
a.Label_time:setText(b)
b=b-1
end
local d=function()a:_trrigeTimeEndCb()end
a._trrigeTimer=g.timerManager:addTimer(1,c,d,b,nil,nil,0)
end
function _trrigeTimeEndCb(a)
a:_removeTrriger()
a.Label_time:setText(0)
a:_noteAllReadyHandler()
end
_B(_M,"_removeTrriger",2572)
function _noteReadyTimeoutHandler(a)
a:_removeTrriger()
g.alertSuspend:showAlert(lang("translate_2453"))
a:close()
end
function _readyChangeHandler(a)
a.Label_now:setText(string.format(lang("translate_2452"),g.mainData.chessData:getHasReadyNum()))
end
function _noteAllReadyHandler(a)
g.moduleManager.open(g.panelNameConst.chessMainPanel)
a:close()
end
function _btnReadyHandler(a)
a._proxy:csReady(function()
g.util:shader(a.Button_ready,1,true)
a.Button_ready:setTouchEnabled(false)
end)
end
function _creatEventTb(a)
local b={}
b.Button_ready=function()a:_btnReadyHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_ready=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/chess/chessRed/node/RedDotBaseTree",function(...) module(...,seeall("lib.Class"),_PS)
RedDotNodeConst=_RM"chess.chessRed.node.RedDotNodeConst"
RedDotNode=_RM"chess.chessRed.node.RedDotNode"
_root=nil
_nodes=nil
_parasiticTree=nil
function ctor(a)
super.ctor(a)
a._parasiticTree={}
a:_initTree()
a:_initInfo()
a:_addNotes()
end
_B(_M,"_addNotes",2,"_initInfo",2)
function _initTree(a)
a._nodes={}
local b=a:getNodeTreeData()
if next(b)==nil then
Logger.showFatal("getRpNodeTreeData接口返回的数据为空")
end
a._root=a:_createNode(a:getRootNodeKey(),b)
end
function _createNode(a,b,c,d)
local e=RedDotNode:new(b,d,c.checkCall,c.param,c.priority)
a:_addNodeByKey(b,e)
if c.children then
for f,g in pairs(c.children)do
local h=a:_createNode(f,g,e)
e:addChildNode(h)
end
end
e:regRedChangeListener(a._stateChangeHandler,a)
return e
end
function _addNodeByKey(a,b,c)
if a._nodes[b]then
Logger.showFatal("重复添加的红点节点："..b)
end
a._nodes[b]=c
end
function _stateChangeHandler(a,b)table.insert(a._stateChangeNodes,b)end
function freshNodeState(a,b)
if not a._freshAll then return end
local c=a:getNodeByKey(b)
a._stateChangeNodes={}
c:freeFreshState()
if next(a._stateChangeNodes)~=nil then
a:_onDataChangeHandler(a._stateChangeNodes)
end
end
function freshState(a)
if a._root==nil then Logger.showFatal("没有根节点")end
local b=a._freshAll
a._freshAll=true
a._stateChangeNodes={}
a._root:freshRedDotState()
if next(a._stateChangeNodes)~=nil then
a:_onDataChangeHandler(a._stateChangeNodes)
end
if not b then
a:_treeStateReady()
end
end
_B(_M,"_treeStateReady",2)
function _freshParasiticTrees(a,b)
local c=a._parasiticTree[b]
if c then
for d,e in pairs(c)do
e:freshNodeState(b)
end
end
end
function addParasiticTree(a,b,c)
if a._parasiticTree[b]==nil then
a._parasiticTree[b]={}
end
table.insert(a._parasiticTree[b],c)
end
_B(_M,"getNodeTreeData",37)
function getRootNodeKey(a)return Logger.showFatal("you need override getRootRpNodeKey")end
_B(_M,"_onDataChangeHandler",36)
function getNodeByKey(a,b)
if b==nil then Logger.showFatal("节点不能为nil")end
local c=a._nodes[b]
if c==nil then Logger.showFatal(b.."节点不存在")end
return a._nodes[b]
end
function getState(a,b)local c=a:getNodeByKey(b)return c:getStateInfo()end
function freshUIState(a,b,c,d)
local e=a:getState(c)
Logger.showTrace("============state = %s",e)
Logger.showTrace("========nodeName = %s",c)
b:setVisible(e==d)
end end)
_R("game/modules/chess/chessRed/node/RedDotNode",function(...) module(...,seeall("lib.Class"),_PS)
RedDotNodeConst=_RM"chess.chessRed.node.RedDotNodeConst"
_childNodes=nil
_parentNode=nil
_nodeName=nil
_redState=nil
_redData=nil
_checkDotCall=nil
_callParam=nil
_priority=nil
function ctor(a,b,c,d,e,f)
a._nodeName=b
a._parentNode=c
a._checkDotCall=d
a._callParam=e
a._priority=f
end
function addChildNode(a,b)
if a._childNodes==nil then a._childNodes={}end
table.insert(a._childNodes,b)
end
function getStateInfo(a)return a._redState,a._redData end
function freeFreshState(a)
local b=nil
local c=nil
if a._checkDotCall then
b,c=a._checkDotCall(a._callParam,a._nodeName)
end
if a._childNodes then
for d,e in pairs(a._childNodes)do
local f,g=e:getStateInfo()
if a:_checkStatePriority(b,f)then
b=f
c=g
end
end
end
a:_updateInfo(b,c)
if a._parentNode then
a._parentNode:freeFreshState()
end
end
function freshRedDotState(a)
if a._childNodes==nil then
a:_leafNodeFreshState()
return a._redState,a._redData
end
a:_branchNodeFreshState()
return a._redState,a._redData
end
function _leafNodeFreshState(a)
local b,c=a._checkDotCall(a._callParam,a._nodeName)
a:_updateInfo(b,c)
end
function _branchNodeFreshState(a)
local b=nil
local c=nil
if a._checkDotCall then
b,c=a._checkDotCall(a._param,a._name)
end
for d,e in pairs(a._childNodes)do
local f,g=e:freshRedDotState()
if a:_checkStatePriority(b,f)then
b=f
c=g
end
end
a:_updateInfo(b,c)
end
function _checkStatePriority(a,b,c)
if a._priority==nil then
return b==nil or c>b
end
return b==nil or a._priority[c]>a._priority[b]
end
function _updateInfo(a,b,c)
if b==nil then b=RedDotNodeConst.REDDOT_TYPE_NIL end
if a._redState~=b or a._data~=c then
a._redState=b
a._redData=c
local d={name=a._name,state=b,data=a._data}
if a._redDotChangeCallBack then
a._redDotChangeCallBack(a._redDotChangeCallBackInstance,d)
end
end
end
function regRedChangeListener(a,b,c)
a._redDotChangeCallBack=b
a._redDotChangeCallBackInstance=c
end end)
_R("game/modules/chess/chessRed/node/RedDotNodeConst",function(...) module(...,const,_PS)
REDDOT_TYPE_NIL=1
REDDOT_TYPE_NORMAL=2
REDDOT_TYPE_NUM=3
REDDOT_TYPE_FULL=4
REDDOT_TYPE_NEW=5
RED_CHESS="red_chess"
RED_CHESS_BAG_NEWITEM="red_chess_bag_newitem" end)
_R("game/modules/chess/chessUnion/ChessUnionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
ChessUnionInfoCell=_RM"chess.chessUnion.compnent.ChessUnionInfoCell"
ChessHeroCell=_RM"chess.chessUnion.compnent.ChessHeroCell"
function getName(a)return g.panelNameConst.chessUnionInfoPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._unionDto=c.unionDto
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true,true,true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_check_union")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_union=a.panel:getUIByName("Panel_union")
a.Image_union_icon=a.panel:getUIByName("Image_union_icon")
a.Label_name=a.panel:getUIByName("Label_union_name")
a.ListView_hero=a.panel:getUIByName("ListView_hero")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_hero,ChessHeroCell,60,1,3,60,5)
end
function _initPanel(a)
a.Label_name:setText(a._unionDto.record.name)
a.Image_union_icon:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,a._unionDto.record.union_icon))
a:_freshLevelDesc()
local b=a._unionDto:getHeroList()
a._listViewAdapter:resetData(b)
end
function _freshLevelDesc(a)
local b=0
local c=160
local d=5
local e=78
local f=190
for g=1,a._unionDto.record.union_level_num do
local h=ChessUnionInfoCell:new()
local i={num=a._unionDto.record["num"..g],desc=a._unionDto.record["state"..g]}
h:setData(i,g)
a.Panel_union:addChild(h)
h:setPosition(ccp(b,c))
c=c-e-d
end
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/chess/chessUnion/compnent/ChessHeroCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_check_union_hero")
a:addChild(a.panel)
a.Image_head=a.panel:getUIByName("Image_head")
a.heroIcon=BaseMonsterIcon:new()
a.Image_head:addChild(a.heroIcon)
a.heroIcon:setPosition(ccp(-30,-30))
end
function setData(a,b,c)
a._heroDto=b
a._index=c
a.heroIcon:setTid(a._heroDto:getLevelId(),60)
a.heroIcon:setQuality(a._heroDto.record.quality)
end end)
_R("game/modules/chess/chessUnion/compnent/ChessUnionInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_check_union_message_cell")
a:addChild(a.panel)
a.Label_message=a.panel:getUIByName("Label_message")
end
function setData(a,b,c)
a._data=b
a._index=c
a.Label_message:setText(b.desc)
end end)
_R("game/modules/chess/copy/ChessCopyPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessCopyGoldRewardCell=_RM"chess.copy.compnent.ChessCopyGoldRewardCell"
ChessCopyDropEquipCell=_RM"chess.copy.compnent.ChessCopyDropEquipCell"
function getName(a)return g.panelNameConst.chessCopyPanel end
function dispose(a)
a:_removeTrriger()
super.dispose(a)
sendNotification(g.noteConst.NOTE_CHESS_COPY_PANEL_CLOSE)
end
function ctor(a,b,c)
super.ctor(a,b)
a._copyDto=c
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_result")
a:addWidget(a.panel)
a.Panel_win=a.panel:getUIByName("Panel_win")
a.Panel_lose=a.panel:getUIByName("Panel_lose")
a.Panel_win_continuous=a.panel:getUIByName("Panel_win_continuous")
a.Panel_win_once=a.panel:getUIByName("Panel_win_once")
a.Panel_lose_continuous=a.panel:getUIByName("Panel_lose_continuous")
a.Panel_lose_once=a.panel:getUIByName("Panel_lose_once")
a.Panel_peace=a.panel:getUIByName("Panel_peace")
a.Panel_coin=a.panel:getUIByName("Panel_coin")
a.Panel_win_num=a.panel:getUIByName("Panel_win_num")
a._winNumLabel=g.baseNumberImage:new(g.numberImageConst.CHESS_WIN_NUM,0)
a._winNumLabel:setPosition(ccp(1,0))
a._winNumLabel:setAnchorPoint(CCPoint(0,0));
a.Panel_win_num:addChild(a._winNumLabel)
a.Panel_lose_num=a.panel:getUIByName("Panel_lose_num")
a._loseNumLabel=g.baseNumberImage:new(g.numberImageConst.CHESS_LOSE_NUM,0)
a._loseNumLabel:setPosition(ccp(1,0))
a._loseNumLabel:setAnchorPoint(CCPoint(0,0));
a.Panel_lose_num:addChild(a._loseNumLabel)
a.ListView_drop=a.panel:getUIByName("ListView_drop")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_drop,ChessCopyDropEquipCell,60,1,1,60,10)
a.Image_drop_bg=a.panel:getUIByName("Image_drop_bg")
end
function showFinished(a)
a:_initPanel()
a:_addTriggerTimer()
a:setOutSideClose(true,true,true)
end
function _initPanel(a)
Logger.showTrace("========self._copyDto = %s",a._copyDto)
a.Panel_win:setVisible(false)
a.Panel_lose:setVisible(false)
a.Panel_peace:setVisible(false)
if a._copyDto.copyType==a._copyDto.COPY_TYPE_SUCCESS then
a.Panel_win:setVisible(true)
a.Panel_win_once:setVisible(false)
a.Panel_win_continuous:setVisible(false)
if a._copyDto.repeatTimes and a._copyDto.repeatTimes>0 then
a.Panel_win_continuous:setVisible(true)
a._winNumLabel:setText(a._copyDto.repeatTimes)
else
a.Panel_win_once:setVisible(true)
end
elseif a._copyDto.copyType==a._copyDto.COPY_TYPE_LOSE then
a.Panel_lose:setVisible(true)
a.Panel_lose_once:setVisible(false)
a.Panel_lose_continuous:setVisible(false)
if a._copyDto.repeatTimes and a._copyDto.repeatTimes>0 then
a.Panel_lose_continuous:setVisible(true)
a._loseNumLabel:setText(a._copyDto.repeatTimes)
else
a.Panel_lose_once:setVisible(true)
end
else
a.Panel_peace:setVisible(true)
end
a:_setGoldReward()
a:_setEquipDrop()
end
function _setGoldReward(a)
local b=a._copyDto.goldReward or{}
local c=0
local d=80
local e=10
local f=126
local g=40
for h,i in pairs(b)do
local j=ChessCopyGoldRewardCell:new()
j:setData(a._copyDto,i)
a.Panel_coin:addChild(j)
j:setPosition(ccp(c,d))
c=c+e+f
if h%2==0 then
c=0
d=d-e-g
end
end
end
function _setEquipDrop(a)
if a._copyDto.dropEquipData==nil then
a.Image_drop_bg:setVisible(false)
return
end
a.Image_drop_bg:setVisible(true)
a._listViewAdapter:resetData(a._copyDto.dropEquipData)
end
function _addTriggerTimer(a)
local b=function()a:_triggerTimeEndCb()end
a._triggerTimer=g.timerManager:addTimer(1,nil,b,2,nil,nil,0)
end
_B(_M,"_triggerTimeEndCb",143,"_removeTrriger",2571) end)
_R("game/modules/chess/copy/ChessEndPanel",function(...) module(...,_SU"BasePanel",_PS)
function getName(a)return g.panelNameConst.chessEndPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a.rank=c.rank or 1
a:_initLayout()
a:_initPanel()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_end")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_win=a.panel:getUIByName("Panel_win")
a.Panel_lose=a.panel:getUIByName("Panel_lose")
a.Button_yes=a.panel:getUIByName("Button_yes")
a.Button_no=a.panel:getUIByName("Button_no")
a.Image_win_rank_num=a.panel:getUIByName("Panel_win_rank_num")
a.Image_lose_rank_num=a.panel:getUIByName("Panel_lose_rank_num")
a._winNumLabel=g.baseNumberImage:new(g.numberImageConst.CHESS_WIN_NUM,0)
a._winNumLabel:setPosition(ccp(1,0))
a._winNumLabel:setAnchorPoint(CCPoint(0,0));
a.Image_win_rank_num:addChild(a._winNumLabel)
a._loseNumLabel=g.baseNumberImage:new(g.numberImageConst.CHESS_LOSE_NUM,0)
a._loseNumLabel:setPosition(ccp(1,0))
a._loseNumLabel:setAnchorPoint(CCPoint(0,0));
a.Image_lose_rank_num:addChild(a._loseNumLabel)
end
function _initPanel(a)
if a.rank==1 then
a.Panel_win:setVisible(true)
a.Panel_lose:setVisible(false)
a._winNumLabel:setText(a.rank)
else
a.Panel_win:setVisible(false)
a.Panel_lose:setVisible(true)
a._loseNumLabel:setText(a.rank)
end
end
_B(_M,"_btnYesHandler",1879)
function _btnNoHandler(a)a:close()sendNotification(g.noteConst.NOTE_CHESS_VIEW_FIGHT)end
function _creatEventTb(a)
local b={}
b.Button_yes=function()a:_btnYesHandler()end
b.Button_no=function()a:_btnNoHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_yes=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_no=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end end)
_R("game/modules/chess/copy/ChessFightTimerPanel",function(...) module(...,_SU"BasePanel",_PS)
function getName(a)return g.panelNameConst.chessFightTimerPanel end
function dispose(a)a:_removeTrriger()super.dispose(a)end
function ctor(a,b,c)
super.ctor(a,b)
a._endCallBack=c.endCallBack
a._leastTime=c.lesatTime
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_count_down")
a:addWidget(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
end
function showFinished(a)a:_addTriggerTimer()end
function _addTriggerTimer(a)
if a._leastTime<=0 then a:_triggerTimeEndCb()return end
local b=function()
a.Label_time:setText(a._leastTime)
a._leastTime=a._leastTime-1
end
local c=function()a:_triggerTimeEndCb()end
a._triggerTimer=g.timerManager:addTimer(1,b,c,a._leastTime,nil,nil,0)
b()
end
function _triggerTimeEndCb(a)
a:_removeTrriger()
if a._endCallBack then
a._endCallBack()
end
a:close()
end
_B(_M,"_removeTrriger",2571) end)
_R("game/modules/chess/copy/ChessPointRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessPointRankCell=_RM"chess.copy.compnent.ChessPointRankCell"
ChessPointRewardCell=_RM"chess.copy.compnent.ChessPointRewardCell"
ChessProxy=_RM"chess.chessMain.ChessProxy"
function getName(a)return g.panelNameConst.chessPointRankPanel end
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._proxy=ChessProxy:ins()
a._proxy:csGetPointRank(function()
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true)
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_rank_list")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_list=a.panel:getUIByName("ListView_list")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_list,nil,160,0,1,460,0)
a._listView:regCellCreater(a._creatCell,a)
a._btnMap={a.panel:getUIByName("Button_rank_list"),
a.panel:getUIByName("Button_reward"),
}
a.Label_integral=a.panel:getUIByName("Label_integral")
end
function _initPanel(a)
a:_btnClinkHandler(1)
local b=g.mainData.chessData:getRankPointDto()
a.Label_integral:setText(b.point)
end
function _creatCell(a)
local b
if a._btnIndex==1 then
b=a._listView:getCellByCellTypeFromPool("Button_rank_list")
elseif a._btnIndex==2 then
b=a._listView:getCellByCellTypeFromPool("Button_reward")
end
if b~=nil then
return b
end
if a._btnIndex==1 then
b=ChessPointRankCell:new()
b:setCellType("Button_rank_list")
elseif a._btnIndex==2 then
b=ChessPointRewardCell:new()
b:setCellType("Button_reward")
end
return b
end
function _btnClinkHandler(a,b)
if a._btnIndex then
a._btnMap[a._btnIndex]:setBright(true)
a._btnMap[a._btnIndex]:setTouchEnabled(true)
end
a._btnIndex=b
a._btnMap[a._btnIndex]:setBright(false)
a._btnMap[a._btnIndex]:setTouchEnabled(false)
local c={}
if a._btnIndex==1 then
c=a._proxy:getPointRankData()
elseif a._btnIndex==2 then
c=a._proxy:getRewardData()
end
a._listView:resetData(c)
end
function _creatEventTb(a)
local b={}
b.Button_rank_list=function()a:_btnClinkHandler(1)end
b.Button_reward=function()a:_btnClinkHandler(2)end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/chess/copy/ChessRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessRankCell=_RM"chess.copy.compnent.ChessRankCell"
ChessProxy=_RM"chess.chessMain.ChessProxy"
function getName(a)return g.panelNameConst.chessRankPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ChessProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_list")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_list=a.panel:getUIByName("ListView_list")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ChessRankCell,170,1,1,900,10)
end
function showFinished(a)
a._proxy:csGetRank(function()
a:_initPanel()
end)
end
function _initPanel(a)
a._dataList=g.mainData.chessData:getRankData()
a._listViewAdapter:resetData(a._dataList)
end
_B(_M,"_btnBackHandler",1879)
function _creatEventTb(a)
local b={}
b.Button_back=function()a:_btnBackHandler()end
return b
end
_B(_M,"_creatEventSoundTb",1817) end)
_R("game/modules/chess/copy/compnent/ChessCopyDropEquipCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ChessEquipIcon=_RS"chess.chessIcon.ChessEquipIcon"
function dispose(a)
if a._equipIcon then
a._equipIcon:dispose()
end
super.dispose(a)
end
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_drop_equip_cell")
a:addChild(a.panel)
a.Image_equip=a.panel:getUIByName("Image_equip")
end
function setData(a,b,c)
a._data=b
a._index=c
if a._equipIcon then
a._equipIcon:removeFromParentAndCleanup(true)
a._equipIcon=nil
end
a._equipIcon=ChessEquipIcon:new()
a.Image_equip:addChild(a._equipIcon)
a._equipIcon:setPosition(ccp(-30,-30))
a._equipIcon:setData(a._data[1],a._data[2],g.itemIconSizeTypeConst.ITEM_ICON_TYPE_60)
end end)
_R("game/modules/chess/copy/compnent/ChessCopyGoldRewardCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_result_coin")
a:addChild(a.panel)
a.Label_coin=a.panel:getUIByName("Label_coin")
a.Label_type=a.panel:getUIByName("Label_type")
end
function setData(a,b,c)
a._copyDto=b
a._data=c
a.Label_coin:setText(c[2])
a.Label_type:setText(a._copyDto.GOLD_REWARD_DESC[c[1]]..":")
end end)
_R("game/modules/chess/copy/compnent/ChessPointRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_rank_list_ranking_cell")
a:addChild(a.panel)
a.Image_head=a.panel:getUIByName("Image_head")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_point=a.panel:getUIByName("Label_integral")
a.Image_rank_1=a.panel:getUIByName("Image_rank_1")
a.Image_rank_2=a.panel:getUIByName("Image_rank_2")
a.Image_rank_3=a.panel:getUIByName("Image_rank_3")
a.Image_rank_4=a.panel:getUIByName("Image_rank_4")
a.Label_rank_4=a.panel:getUIByName("Label_rank_4")
a._heroIcon=BaseHeroIcon:new()
a.Image_head:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-50,-50))
end
function setData(a,b,c)
a._data=b
a._index=c
local d=a._data.rank
a.Image_rank_4:setVisible(d>3)
a.Image_rank_3:setVisible(d==3)
a.Image_rank_2:setVisible(d==2)
a.Image_rank_1:setVisible(d==1)
a.Label_rank_4:setText(d)
local e=a._data.playerDto
a.Label_name:setText(e.name)
a.Label_point:setText(e.point)
a._heroIcon:setHtid(e.utid,100,e:getHeadPicByHtid(e.utid,nil,e.dressId))
end end)
_R("game/modules/chess/copy/compnent/ChessPointRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChessPointRewardIconCell=_RM"chess.copy.compnent.ChessPointRewardIconCell"
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_rank_list_reward_cell")
a:addChild(a.panel)
a.Label_rank=a.panel:getUIByName("Label_ranking")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ChessPointRewardIconCell,80,5,1,540,0)
end
function setData(a,b,c)
a._data=b
a._index=c
local d=a._data.record.rank
if a._data.record.rank2 then
if a._data.record.rank2~=a._data.record.rank then
d=d.."-"..a._data.record.rank2
end
end
a.Label_rank:setText(string.format(lang("armRecuit_5"),d))
a._listViewAdapter:resetData(a._data.record.reward)
end end)
_R("game/modules/chess/copy/compnent/ChessPointRewardIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end end)
_R("game/modules/chess/copy/compnent/ChessRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
ChessUnionItem=_RM"chess.chessMain.compnent.ChessUnionItem"
ChessRankHeroCell=_RM"chess.copy.compnent.ChessRankHeroCell"
_B(_M,"dispose",1269,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_list_cell")
a:addChild(a.panel)
a.Image_head=a.panel:getUIByName("Image_head")
a.Imag_rank_num=a.panel:getUIByName("Panel_num")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_level=a.panel:getUIByName("Label_level")
a.Panel_heros=a.panel:getUIByName("Panel_heros")
a.Panel_union=a.panel:getUIByName("Panel_union")
a.Label_integral=a.panel:getUIByName("Label_integral")
a._heroIcon=BaseHeroIcon:new()
a.Image_head:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-50,-50))
a._winNumLabel=g.baseNumberImage:new(g.numberImageConst.CHESS_WIN_NUM,0)
a._winNumLabel:setPosition(ccp(1,0))
a._winNumLabel:setAnchorPoint(CCPoint(0,0));
a.Imag_rank_num:addChild(a._winNumLabel)
end
function setData(a,b,c)
a._data=b
a._index=c
a._winNumLabel:setText(a._data.rank)
local d=a._data.playerDto
a.Label_name:setText(d.name)
a.Label_level:setText(d.level)
a._heroIcon:setHtid(d.utid,100,d:getHeadPicByHtid(d.utid,nil,d.dressId))
a.Label_integral:setText(d.point)
a:_setFormationHeros()
a:_setUnions()
end
function _setFormationHeros(a)
a.Panel_heros:removeAllChildrenWithCleanup(true)
local b,c,d,e,f=0,160-85,10,60,60
local g=0
for h,i in pairs(a._data.heros)do
local j=ChessRankHeroCell:new()
j:setPosition(ccp(b,c))
j:setData(i)
a.Panel_heros:addChild(j)
b=b+d+e
g=g+1
if g%3==0 then
c=c-d-f
b=0
end
end
end
function _setUnions(a)
a.Panel_union:removeAllChildrenWithCleanup(true)
local b=0
local c,d,e,f,g=0,160-83,10,50,70
for h,i in pairs(a._data.unions)do
local j=ChessUnionItem:new()
j:setData(i)
j:setPosition(ccp(c,d))
a.Panel_union:addChild(j)
c=c+f
b=b+1
if b%4==0 then
d=d-e-g
c=0
end
end
end end)
_R("game/modules/chess/copy/compnent/ChessRankHeroCell",function(...) module(...,_SU"BaseUI",_PS)
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
ChessStarItem=_RM"chess.chessMain.compnent.ChessStarItem"
_B(_M,"createInstance",239)
function dispose(a)
a._starItem:dispose()
a.heroIcon:dispose()
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a:_initLayout()
a:setSize(CCSize(60,60))
end
function _initLayout(a)
a.heroIcon=BaseMonsterIcon:new()
a:addChild(a.heroIcon)
a._starItem=ChessStarItem:new()
a:addChild(a._starItem)
a._starItem:setPosition(ccp(0,50))
end
function setData(a,b)
a.heroDto=b
a.heroIcon:setTid(a.heroDto:getLevelId(),60)
a.heroIcon:setQuality(a.heroDto.record.quality)
a._starItem:setData({lightNum=a.heroDto.level})
end end)
_R("game/modules/chess/formation/ChessFormationCompnent",function(...) module(...,_SU"BaseUI",_PS)
DragManager=require("game.manager.DragManager")
ChessFormationProxy=_RM"chess.formation.ChessFormationProxy"
ChessFormationSlot=_RM"chess.formation.ChessFormationSlot"
ChessPoolSlot=_RM"chess.formation.ChessPoolSlot"
FORMATION_POS_TO=6
POOL_POS_To=8
_B(_M,"createInstance",239)
function dispose(a)
a:_cleanSlotMap(a._slotMap)
a:_cleanSlotMap(a._poolSlotMap)
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=ChessFormationProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_formain")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
end
function regSlot(a)a:_initSlot()a:freshInfo()end
function freshInfo(a)a:_freshFromationHero()a:_freshHero()end
function _initSlot(a)
DragManager:ins():clearSlotList()
a:_initFormationSlot()
a:_initHasHeroSlot()
end
function _initFormationSlot(a)
a:_cleanSlotMap(a._slotMap)
a._slotMap={}
for b=1,FORMATION_POS_TO do
local c="solt"..b
local d="Panel_left"..b
a._slotMap[c]=a:_creatFormationSlot(a.panel:getUIByName(d),b)
end
end
function _creatFormationSlot(a,b,c)
local d=ChessFormationSlot:new()
d:regUI(b)
d:setIndex(c)
return d
end
function _cleanSlotMap(a,b)
if b then
for c,d in pairs(b)do
d:dispose()
end
end
end
function _initHasHeroSlot(a)
a:_cleanSlotMap(a._poolSlotMap)
a._poolSlotMap={}
for b=1,POOL_POS_To do
local c="solt"..(b+FORMATION_POS_TO)
local d=a.panel:getUIByName("Panel_hero"..b)
a._poolSlotMap[c]=a:_creatPoolSlot(d,b)
end
end
function _creatPoolSlot(a,b,c)
local d=ChessPoolSlot:new()
d:regUI(b)
d:setIndex(c)
return d
end
function _freshFromationHero(a)
local b=a._proxy:getFormationHeroData()or{}
for c=1,FORMATION_POS_TO do
local d="solt"..c
local e=a._slotMap[d]
local f=b[c]
if f then
e:addItem(f)
else
e:removeItem()
end
end
end
function _freshHero(a)
local b=a._proxy:getHasHeroData()
for c=1,POOL_POS_To do
local d="solt"..(c+FORMATION_POS_TO)
local e=a._poolSlotMap[d]
local f=b[c]
if f then
e:addItem(f)
else
e:removeItem()
end
end
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/chess/formation/ChessFormationHeroItem",function(...) module(...,_SU"BaseUI",_PS)
ChessFormationProxy=_RM"chess.formation.ChessFormationProxy"
ChessStarItem=_RM"chess.chessMain.compnent.ChessStarItem"
item=nil
heroDto=nil
status=nil
function dispose(a)a._heroDto=nil super.dispose(a)end
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(100,100))
a:setTouchEnabled(true)
a:setStatus(false)
a:_initLayout()
a._proxy=ChessFormationProxy:ins()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_hero_cell")
a:addChild(a.panel)
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Panel_star=a.panel:getUIByName("Panel_star")
a._starItem=ChessStarItem:new()
a.Panel_star:addChild(a._starItem)
end
_B(_M,"setStatus",586)
function setData(a,b)
a.heroDto=b
a:addArmature()
a._starItem:setData({lightNum=a.heroDto.level})
end
function addArmature(a)
local b=a.heroDto:getMotionId()
g.assetManager:loadRoleRes(b)
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroDto["dbRecord"]["is_scale"]}
a.armature=g.actionDisplayManager:creatActionSprite(c)
a.armature:setPosition(ccp(0,0))
a.armature:setScale(0.7)
a.Panel_hero:addNode(a.armature)
end
_B(_M,"showTempEffect",1653,"createInstance",239) end)
_R("game/modules/chess/formation/ChessFormationProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1889)
function getFormationHeroData(a)return a._chessFightDataIns:getFormationHeroData()end
function getHasHeroData(a)return a._chessFightDataIns:getHasHeroData()end
function getNumOfFormation(a)
local b=0
local c=a:getFormationHeroData()
if c then
for d,e in pairs(c)do
if next(e)then
b=b+1
end
end
end
return b
end
function getMaxNumOfFormation(a)
local b=g.databaseManager.chessConfigReader:getDbByKey("hero_limit")
local c=g.mainData.chessData:getLevel()
local d=nil
for e,f in pairs(b)do
if c<f[1]then
d=e-1
break
end
end
if not d then d=#b end
local h=1
if d>0 then
h=b[d][2]
end
return h
end
function isCanOnFormation(a)return a:getNumOfFormation()<a:getMaxNumOfFormation()end
function csChangeFormation(a,b,c,d,e)
g.network:sendMsg(g.netConst.CS_CHESS_CHANGE_FORMATION,function(f,h)
if f.ret=="status_wrong"then
g.alertSuspend:showAlert(lang("translate_2450"))
elseif f.ret=="ok"then
a._chessFightDataIns:changeSlot(b,c,d)
g.mainData.chessData:freshUnion()
if e then e()end
end
sendNotification(g.noteConst.NOTE_CHESS_CHANGE_SLOT_SUCCESS,{kind=b})
end,{b,c,d})
end end)
_R("game/modules/chess/formation/ChessFormationSlot",function(...) module(...,_SU"DragSlot",_PS)
DragChessHeroItem=_RM"chess.formation.DragChessHeroItem"
DragManager=require("game.manager.DragManager")
FormationSlotLock=_RM"formation.FormationSlotLock"
ChessFormationProxy=_RM"chess.formation.ChessFormationProxy"
ChessConst=_RC"ChessConst"
index=nil
heroInfo=nil
openLevel=nil
lock=nil
_proxy=nil
_B(_M,"dispose",987,"ctor",1569,"regUI",7480,"_addLock",4743,"setIndex",578,"getIndex",85,"onTouchOver",36)
function onTouchOverEnd(a,b,c)
local d=b["heroDto"]
if c:getSlotType()==ChessConst.CHESS_SLOT_FORMATION then
if(a.item)then
if(d==a.item["heroDto"])then
return
end
c:addItem(a.item["heroDto"])
a:addItem(d)
else
a:addItem(d)
c:removeItem()
end
a._proxy:csChangeFormation(ChessConst.CHESS_CHANGE_FORMATION_KIND1,c:getIndex(),a.index)
elseif c:getSlotType()==ChessConst.CHESS_SLOT_POOL then
if a.item then
c:addItem(a.item["heroDto"])
a:addItem(d)
else
if not a._proxy:isCanOnFormation()then
g.alertSuspend:showAlert(lang("translate_2449"))
return
end
a:addItem(d)
c:removeItem()
end
a._proxy:csChangeFormation(ChessConst.CHESS_CHANGE_FORMATION_KIND2,c:getIndex(),a.index)
end
end
function addItem(a,b)
a:removeItem()
a._heroDto=b
a.item=a:_creatItem(b)
a.item:setPosition(ccp(20,10))
a.ui:addChild(a.item)
end
_B(_M,"removeItem",3969)
function _creatItem(a,b)
local c=DragChessHeroItem:new()
c:setData(b)
c:setSourceUI(a)
return c
end
function getSlotType(a)return ChessConst.CHESS_SLOT_FORMATION end end)
_R("game/modules/chess/formation/ChessPoolSlot",function(...) module(...,_SU"DragSlot",_PS)
ChessFormationProxy=_RM"chess.formation.ChessFormationProxy"
DragChessPoolHeroItem=_RM"chess.formation.DragChessPoolHeroItem"
ChessConst=_RC"ChessConst"
_B(_M,"dispose",987,"ctor",1569,"regUI",7480,"setIndex",578,"getIndex",85,"onTouchOver",36)
function onTouchOverEnd(a,b,c)
Logger.showTrace("=========来源位置类型 = %s = index = %s",c:getSlotType(),c:getIndex())
Logger.showTrace("=========目标位置类型 = %s = index = %s",a:getSlotType(),a:getIndex())
local d=b["heroDto"]
if c:getSlotType()==ChessConst.CHESS_SLOT_POOL then
if(a.item)then
if(d==a.item["heroDto"])then
return
end
c:addItem(a.item["heroDto"])
a:addItem(d)
else
c:removeItem()
a:addItem(d)
end
a._proxy:csChangeFormation(ChessConst.CHESS_CHANGE_FORMATION_KIND3,a.index,c:getIndex())
elseif c:getSlotType()==ChessConst.CHESS_SLOT_FORMATION then
if a.item then
c:addItem(a.item["heroDto"])
a:addItem(d)
else
c:removeItem()
a:addItem(d)
end
a._proxy:csChangeFormation(ChessConst.CHESS_CHANGE_FORMATION_KIND2,a.index,c:getIndex())
end
end
function addItem(a,b)
a:removeItem()
a._heroDto=b
a.item=a:_creatItem(b)
a.item:setPosition(ccp(6,6))
a.ui:addChild(a.item)
end
_B(_M,"removeItem",3969)
function _creatItem(a,b)
local c=DragChessPoolHeroItem:new()
c:setData(b)
c:setSourceUI(a)
return c
end
function getSlotType(a)return ChessConst.CHESS_SLOT_POOL end end)
_R("game/modules/chess/formation/DragChessHeroItem",function(...) module(...,_SM"chess.formation.ChessFormationHeroItem",_PS)
DragManager=require("game.manager.DragManager")
ChessFormationHeroItem=_RM"chess.formation.ChessFormationHeroItem"
_sourceUI=nil
function dispose(a)
a:_removeTimer()
a:_removeNote()
super.dispose(a)
end
_B(_M,"_addNote",1444,"_removeNote",848)
function ctor(a,b)
super.ctor(a,b)
a:regDrag()
a:_addNote()
end
_B(_M,"setSourceUI",567)
function regDrag(a)
local b=nil
a._isLongTag=false
a:addTouchEventListener(function(c,d)
if(a.status)then
return
end
if d==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
Logger.showTrace("============ 开始 =======")
a._timerId=g.timerManager:addMsTimer(nil,300,function()
Logger.showTrace("============ 长开始 =======")
a:_removeTimer()
a._isLongTag=true
b=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))
local d=a:_creatDragTemp()
DragManager:ins():setSourceUI(a._sourceUI)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a:hide(true)
end,1)
elseif d==TOUCH_EVENT_MOVED then
Logger.showTrace("============ 移动  =======%s",a._isLongTag)
if a._isLongTag then
Logger.showTrace("============ 移动  =======")
local e=c:getParent()
local f=tolua.cast(c:getTouchMovePos(),"CCPoint")
local h=ccp(f.x-b.x,f.y-b.y)
DragManager:ins():moveItem(h)
DragManager:ins():checkTouchOverSlot()
end
elseif d==TOUCH_EVENT_CANCELED then
AudioEngine.playEffectByID(61)
a:_removeTimer()
if a._isLongTag then
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
end
a._isLongTag=false
elseif d==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(61)
a:_removeTimer()
if a._isLongTag then
Logger.showTrace("============ 结束 =======")
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
else
Logger.showTrace("==========点击事件 打开伙伴详情")
local i={}
i.heroDto=a.heroDto
g.moduleManager.open(g.panelNameConst.chessHeroInfoPanel,i)
end
a._isLongTag=false
end
end)
end
_B(_M,"_removeTimer",2569,"hide",745,"_creatDragTemp",2840,"_boteCancleDragHandler",3035) end)
_R("game/modules/chess/formation/DragChessPoolHeroItem",function(...) module(...,_SM"chess.formation.ChessFormationHeroItem",_PS)
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
DragManager=require("game.manager.DragManager")
ChessFormationHeroItem=_RM"chess.formation.ChessFormationHeroItem"
ChessStarItem=_RM"chess.chessMain.compnent.ChessStarItem"
ChessUnionIcon=_RM"chess.chessMain.compnent.ChessUnionIcon"
_sourceUI=nil
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
a._starItem:dispose()
a.heroIcon:dispose()
a:_removeTimer()
super.dispose(a)
end
_B(_M,"_addNote",1444,"_removeNote",848)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(80,80))
a:regDrag()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_formain_head")
a:addChild(a.panel)
a.Image_head=a.panel:getUIByName("Image_head")
a.Panel_union=a.panel:getUIByName("Panel_union")
a.heroIcon=BaseMonsterIcon:new()
a.Image_head:addChild(a.heroIcon)
a.heroIcon:setPosition(ccp(-40,-40))
a._starItem=ChessStarItem:new()
a:addChild(a._starItem)
a._starItem:setPosition(ccp(0,60))
end
function setData(a,b)
a.heroDto=b
a.heroIcon:setTid(a.heroDto:getLevelId(),80)
a.heroIcon:setQuality(a.heroDto.record.quality)
a._starItem:setData({lightNum=a.heroDto.level})
a:_freshUnion()
end
function _freshUnion(a)
a.Panel_union:removeAllChildrenWithCleanup(true)
local b=a.heroDto.record.hero_union
local c=0
local d=0
local e=2
local f=22
for g,h in pairs(b)do
local i=ChessUnionIcon:new()
i:setDataById(h)
i:setPosition(ccp(c,d))
c=c+e+f
a.Panel_union:addChild(i)
end
end
_B(_M,"setSourceUI",567)
function regDrag(a)
local b=nil
a._isLongTag=false
a:addTouchEventListener(function(c,d)
if(a.status)then
return
end
if d==TOUCH_EVENT_BEGAN then
Logger.showTrace("========== 开始 = =======")
AudioEngine.playEffectByID(60)
a._timerId=g.timerManager:addMsTimer(nil,300,function()
a._isLongTag=true
b=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))
local d=a:_creatDragTemp()
DragManager:ins():setSourceUI(a._sourceUI)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a:hide(true)
end,1)
elseif d==TOUCH_EVENT_MOVED then
Logger.showTrace("========== 移动 = =======")
if a._isLongTag then
local e=c:getParent()
local f=tolua.cast(c:getTouchMovePos(),"CCPoint")
local h=ccp(f.x-b.x,f.y-b.y)
DragManager:ins():moveItem(h)
DragManager:ins():checkTouchOverSlot()
end
elseif d==TOUCH_EVENT_CANCELED then
Logger.showTrace("========== 取消 = =======")
AudioEngine.playEffectByID(61)
a:_removeTimer()
if a._isLongTag then
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
end
a._isLongTag=false
elseif d==TOUCH_EVENT_ENDED then
Logger.showTrace("========== 结束 = =======")
AudioEngine.playEffectByID(61)
a:_removeTimer()
if a._isLongTag then
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
else
Logger.showTrace("==========池子点击事件 打开伙伴详情")
local i={}
i.heroDto=a.heroDto
g.moduleManager.open(g.panelNameConst.chessHeroInfoPanel,i)
end
a._isLongTag=false
end
end)
end
_B(_M,"_removeTimer",2569,"_boteCancleDragHandler",3035)
function hide(a,b)
if b then
a:setOpacity(170)
else
a:setOpacity(255)
end
end
_B(_M,"_creatDragTemp",2840) end)
_R("game/modules/chess/heroShop/ChessHeroShopData",function(...) module(...,_SC"BindableData",_PS)
ChessGoodsDto=_RS"chess.ChessGoodsDto"
ChessConst=_RC"ChessConst"
_goodsListMap=nil
_lockState=nil
_ins=nil
_B(_M,"ins",951,"ctor",223)
function freshInfo(a,b)a:_setGoodsList(b.goodList)a._lockState=b.lockState end
function freshGoodsList(a,b)a:_setGoodsList(b)end
function _setGoodsList(a,b)
a._goodsListMap={}
for c,d in pairs(b)do
if d~=0 then
local e=ChessGoodsDto:new()
local f={pos=tonumber(c),hid=d}
e:setData(f)
a._goodsListMap[f.pos]=e
end
end
end
function getGoodsList(a)return a._goodsListMap or{}end
function isLocked(a)
Logger.showTrace("============self._lockState = %s",a._lockState)
return a._lockState==ChessConst.CHESS_SHOP_LOCK
end
function setLockState(a,b)a._lockState=b end
function buySuccessByDto(a,b)a._goodsListMap[pos]=nil end end)
_R("game/modules/chess/heroShop/ChessHeroShopItem",function(...) module(...,_SU"BaseUI",_PS)
ChessHeroShopProxy=_RM"chess.heroShop.ChessHeroShopProxy"
ChessUnionItem2=_RM"chess.chessMain.compnent.ChessUnionItem2"
ChessUnionItem=_RM"chess.chessMain.compnent.ChessUnionSmallItem"
_B(_M,"createInstance",239,"dispose",1667)
function ctor(a)
super.ctor(a)
a._proxy=ChessHeroShopProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_shop_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_cost=a.panel:getUIByName("Label_cost")
a.Panel_star=a.panel:getUIByName("Panel_star")
a.Label_have=a.panel:getUIByName("Label_have")
a.Image_have=a.panel:getUIByName("Image_have")
a.Panel_union=a.panel:getUIByName("Panel_union")
a.Panel_shop_union=a.panel:getUIByName("Panel_shop_union")
a.Image_quality=a.panel:getUIByName("Image_quality")
end
function setData(a,b,c)
a._goodsDto=b
a._index=c
if a._goodsDto==nil then
a.panel:setVisible(false)
return
end
a.panel:setVisible(true)
a.Label_name:setText(a._goodsDto.record.name)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._goodsDto.record.quality)))
a.Label_cost:setText(a._goodsDto.record.cost)
local d=a._proxy:getHasNumByHid(a._goodsDto.hid)
if d>0 then
a.Image_have:setVisible(true)
a.Label_have:setText(string.format(lang("translate_2440"),d))
else
a.Image_have:setVisible(false)
end
a:_addArmature()
a:_freshUnion()
a:_freshActiveUnion()
a.Image_quality:loadTexture(string.format("%sbg/public_bg_chess_hero_quality%s.png",g.resPathConst.PublicSource,a._goodsDto.record.quality))
end
function _addArmature(a)
local b=a._goodsDto:getMotionId()
if a._showMontionId and a._showMontionId==b then return end
a._showMontionId=b
a:_removeHeroView()
a:_loadHeroRes(b)
local c={type=g.modelConst.MT_NPC,
motion_id=b,
npcData={}
}
a.armature=g.actionDisplayManager:creatActionSprite(c)
a.armature:setScale(0.6)
a.Panel_hero:addNode(a.armature)
end
_B(_M,"_removeHeroView",5156,"_loadHeroRes",4710,"_clearHeroRes",3784)
function _freshUnion(a)
a:_cleanUnionItem(a._unionItemMap,a.Panel_union)
a._unionItemMap={}
local b=a._goodsDto:getUnionDataList()
local c=0
local d=0
local e=50
local f=40
local g=0
local h=0
local i=a:_getMapNum(b)
if i<3 then
local j=(3-i)
c=j*f+(j-1)*g
c=c/2
end
for k,l in pairs(b)do
local m=ChessUnionItem2:new()
m:setData(l)
a.Panel_union:addChild(m)
m:setPosition(ccp(c,d))
table.insert(a._unionItemMap,m)
c=c+g+f
h=h+1
if h%3==0 then
c=0
d=d-g-e
end
end
end
function _freshActiveUnion(a)
a:_cleanUnionItem(a._activeUnionMap,a.Panel_shop_union)
a._activeUnionMap={}
local b=a._proxy:getActiveUnionListByDto(a._goodsDto)
local c=0
local d=0
local e=36
local f=46
local g=5
local h=a:_getMapNum(b)
if h<3 then
local i=(3-h)
c=i*f+(i-1)*g
c=c/2
end
local j=0
for k,l in pairs(b)do
local m=ChessUnionItem:new()
m:setData(l)
a.Panel_shop_union:addChild(m)
m:setPosition(ccp(c,d))
table.insert(a._activeUnionMap,m)
c=c+g+f
j=j+1
if j%3==0 then
c=0
d=d-g-e
end
end
end
function _cleanUnionItem(a,b,c)
if b then
for d,e in pairs(b)do
e:dispose()
end
end
c:removeAllChildrenWithCleanup(true)
end
_B(_M,"_getMapNum",3523)
function _btnBuyHandler(a)a._proxy:csBuy(a._goodsDto)end
function _creatEventTb(a)
local b={}
b.Panel_touch=function()a:_btnBuyHandler()end
return b
end
_B(_M,"_creatEventSoundTb",1826) end)
_R("game/modules/chess/heroShop/ChessHeroShopPanel",function(...) module(...,_SU"BasePanel",_PS)
ChessHeroShopProxy=_RM"chess.heroShop.ChessHeroShopProxy"
ChessHeroShopItem=_RM"chess.heroShop.ChessHeroShopItem"
GOODS_NUM=5
function getName(a)return g.panelNameConst.chessHeroShopPanel end
_B(_M,"dispose",972)
function _addNote(a)
regNotification(g.noteConst.NOTE_CHESS_HERO_BUY_SUCCESS,a._buySuccessHandler,a)
regNotification(g.noteConst.NOTE_CHESS_FRESH_HERO_SHOP,a._noteFreshHandler,a)
regNotification(g.noteConst.NOTE_CHESS_FRESH_HEROSHOP_LOCK,a._noteFreshLockedHandler,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CHESS_HERO_BUY_SUCCESS,a)
removeNotification(g.noteConst.NOTE_CHESS_FRESH_HERO_SHOP,a)
removeNotification(g.noteConst.NOTE_CHESS_FRESH_HEROSHOP_LOCK,a)
end
function ctor(a)super.ctor(a)a._proxy=ChessHeroShopProxy:ins()end
function showFinished(a)
a:_initLayout()
a:_initPanel()
a:_addNote()
a:setOutSideClose(true)
a:panelReady()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chess_shop")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_cost=a.panel:getUIByName("Label_cost")
a.Label_level=a.panel:getUIByName("Label_level")
a._percentLabelTb={}
for b=1,5 do
table.insert(a._percentLabelTb,a.panel:getUIByName("Label_percent"..b))
end
a.Label_round=a.panel:getUIByName("Label_round")
a.Label_enemy_name=a.panel:getUIByName("Label_enemy_name")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Image_unlock=a.panel:getUIByName("Image_unlock")
a.Image_lock=a.panel:getUIByName("Image_lock")
end
function _initPanel(a)
local b,c=g.mainData.chessData:getRound()
a.Label_round:setText(string.format(lang("translate_2441"),b))
a._enemyDto=g.mainData.chessData:getCruEnemyDto()
a._myDto=g.mainData.chessData:getMyDto()
a.Label_level:setText("LV."..a._myDto.level)
a.Label_enemy_name:setText(a._enemyDto.name)
local d=g.databaseManager.chessShopReader:getRowById(a._myDto.level)
for e,f in pairs(a._percentLabelTb)do
f:setText(d["cost"..e]/100 .."%")
end
a.Label_cost:setText("X "..g.databaseManager.chessConfigReader:getDbByKey("refresh_cost"))
a:_freshLocked()
a:_initGoodsItem()
a:_freshGoods()
end
function _initGoodsItem(a)
a._googsItemMap={}
local b=0
local c=0
local d=10
local e=150
for f=1,GOODS_NUM do
local g=ChessHeroShopItem:new()
a._googsItemMap[f]=g
a.Panel_hero:addChild(g)
g:setPosition(ccp(b,c))
b=b+e+d
end
end
function _freshGoods(a)
local b=a._proxy:getGoodsList()
for c,d in pairs(a._googsItemMap)do
d:setData(b[c],c)
end
end
function _freshLocked(a)
if a._proxy:shopIsLocked()then
a.Image_unlock:setVisible(false)
a.Image_lock:setVisible(true)
else
a.Image_unlock:setVisible(true)
a.Image_lock:setVisible(false)
end
end
function _buySuccessHandler(a)a:_freshGoods()end
function _noteFreshHandler(a)a:_freshGoods()end
function _noteFreshLockedHandler(a)a:_freshLocked()a._tag=false end
function _btnLockHandler(a)
if a._tag then return end
a._tag=true
a._proxy:csHeroShopLocked()
end
function _btnFresh12Handler(a)a._proxy:csFeshHeroShop()end
function _creatEventTb(a)
local b={}
b.Image_lock=function()a:_btnLockHandler()end
b.Image_unlock=function()a:_btnLockHandler()end
b.Button_12=function()a:_btnFresh12Handler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Image_lock=g.soundConst.SOUND_CHESS_SHOP_LOCK
b.Image_unlock=g.soundConst.SOUND_CHESS_SHOP_UNLOCK
b.Button_12=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/chess/heroShop/ChessHeroShopProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChessConst=_RC"ChessConst"
ChessUnionDto=_RS"chess.ChessUnionDto"
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._chessHeroShopData=g.mainData.chessData.chessHeroShopData end
function getGoodsList(a)return a._chessHeroShopData:getGoodsList()end
function shopIsLocked(a)
Logger.showTrace("========商店锁的状态 = %s",a._chessHeroShopData:isLocked())
return a._chessHeroShopData:isLocked()
end
function getHasNumByHid(a,b)return g.mainData.chessData:getHasNumByHid(b)end
function getActiveUnionListByDto(a,b)
local c=g.mainData.chessData:getUnionData()
temp={}
local d=g.mainData.chessData:getFormationHeroData()
local e={}
local f={}
for h,i in pairs(d)do
for j,k in pairs(i.record.hero_union)do
if not e[k]then
e[k]=1
else
if f[i.hid]==nil then
e[k]=e[k]+1
end
end
end
f[i.hid]=true
end
if f[b.hid]==nil then
for l,m in pairs(b.record.hero_union)do
if not e[m]then
e[m]=1
else
e[m]=e[m]+1
end
end
end
for n,o in pairs(e)do
local p=ChessUnionDto:new()
p:setData({id=n,num=o})
if p.level>0 then
if c[n]==nil then
temp[n]=p
elseif p.level>c[n].level then
temp[n]=p
end
end
end
return temp
end
function csBuy(a,b)
g.network:sendMsg(g.netConst.CS_CHESS_BUYHERO,function(a,c)
Logger.showTrace("===购买商店=======%s",a)
if a.ret=="no_space"then
g.alertSuspend:showAlert(lang("translate_2442"))
elseif a.ret=="hid_max"then
g.alertSuspend:showAlert(lang("translate_2443"))
elseif a.ret=="gold_not_enough"then
g.alertSuspend:showAlert(lang("translate_2444"))
elseif a.ret=="illegal_foramtion"then
g.alertSuspend:showAlert(lang("translate_2445"))
elseif a.ret=="status_wrong"then
g.alertSuspend:showAlert(lang("translate_2446"))
elseif a.ret=="ok"then
g.mainData.chessData:alertGoldCoin(b.record.cost*-1)
g.mainData.chessData:buyHeroSuccess(a)
sendNotification(g.noteConst.NOTE_CHESS_HERO_BUY_SUCCESS)
end
end,{b.pos})
end
function csFeshHeroShop(a,b)
if g.mainData.chessData.timeState==ChessConst.CHESS_STATE_FIGHT then return end
if a:shopIsLocked()then
g.alertSuspend:showAlert(lang("translate_2447"))
return
end
g.network:sendMsg(g.netConst.CS_CHESS_FRESH_SHOP,function(c,d)
Logger.showTrace("===刷新商店=======%s",c)
if c.ret=="gold_not_enough"then
g.alertSuspend:showAlert(lang("translate_2444"))
return
else
local e=g.databaseManager.chessConfigReader:getDbByKey("refresh_cost")
g.mainData.chessData:alertGoldCoin(e*-1)
a._chessHeroShopData:freshGoodsList(c)
if b then b()end
sendNotification(g.noteConst.NOTE_CHESS_FRESH_HERO_SHOP)
end
end,{})
end
function csHeroShopLocked(a,b)
local c=ChessConst.CHESS_SHOP_LOCK
if a:shopIsLocked()then
c=ChessConst.CHESS_SHOP_RELEASE
end
g.network:sendMsg(g.netConst.CS_CHESS_SHOP_LOCKED,function(d,e)
Logger.showTrace("===好办商店上锁解锁=======%s",d)
if d.ret=="status_wrong"then
g.alertSuspend:showAlert(lang("translate_2448"))
elseif d.ret=="ok"then
a._chessHeroShopData:setLockState(c)
if b then b()end
sendNotification(g.noteConst.NOTE_CHESS_FRESH_HEROSHOP_LOCK)
end
end,{c})
end end)
