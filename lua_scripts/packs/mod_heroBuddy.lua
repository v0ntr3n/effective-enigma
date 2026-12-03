local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroBuddy/HeroBuddyView",function(...) module(...,seeall("lib.Class"),_PS)
AttrConst=_RC"AttrConst"
FormationProxy=_RM"formation.FormationProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PageNavigator=_RU"PageNavigatorUI"
HeroBuddyCell=_RM"heroBuddy.component.HeroBuddyCell"
EFFECT_HONG="common/zhuzhenjunTX_hong"
EFFECT_LAN="common/zhuzhenjunTX_lan"
EFFECT_LV="common/zhuzhenjunTX_lv"
EFFECT_JIN="common/zhuzhenjunTX_jin"
function ctor(a)
a.proxy=FormationProxy:ins()
a:regNote()
a:loadEffect()
a:initLayout()
end
function loadEffect(a)
g.assetManager:loadRes(EFFECT_HONG)
g.assetManager:loadRes(EFFECT_LAN)
g.assetManager:loadRes(EFFECT_LV)
g.assetManager:loadRes(EFFECT_JIN)
end
function unloadEffect(a)
g.assetManager:removeRes(EFFECT_HONG)
g.assetManager:removeRes(EFFECT_LAN)
g.assetManager:removeRes(EFFECT_LV)
g.assetManager:removeRes(EFFECT_JIN)
end
function regNote(a)
regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.update,a)
regNotification(g.noteConst.FORMATION_BUDDY_UPGRADE_OK,a.upgrade,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)
removeNotification(g.noteConst.FORMATION_BUDDY_UPGRADE_OK,a)
end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_buddy_first")
a.bt_left=a.ui:getUIByName("Button_left")
a.bt_right=a.ui:getUIByName("Button_right")
a.listview=a.ui:getUIByName("ListView_main")
a.lb_num1=a.ui:getUIByName("Label_number1")
a.lb_num2=a.ui:getUIByName("Label_number2")
a.lb_num3=a.ui:getUIByName("Label_number3")
a.lb_num4=a.ui:getUIByName("Label_number4")
a.panel_allAttr=a.ui:getUIByName("Panel_zongshuxing")
a.panel_des=a.ui:getUIByName("Panel_des")
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
a.panel_des:setVisible(false)
a:_initListView()
a:update()
end
function setAttrShow(a)
local b={1,9,4,5}
local c=g.mainData.heroFormationData:getAttrBuddyAddAll()
for d,e in ipairs(b)do
local f=AttrConst.per_final_map[e]
local h=0
if(f)then
h=c[f]or 0
end
a["lb_num"..d]:setText(math.floor((c[e]or 0)+h))
end
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,HeroBuddyCell,1060,0,1,640)
a._listViewAdapter:resetData(a:getPageData())
end
function getPageData(a)
local b={}
local c={}
for d,e in ipairs(g.mainData.heroFormationData.buddyRecordList)do
table.insert(c,e)
if#c==4 then
table.insert(b,{records=c,isShow=false})
c={}
end
end
return b
end
_B(_M,"createEventTable",533,"createTabSound",533)
function update(a)a._listViewAdapter:resetData(a:getPageData())a:setAttrShow()end
function upgrade(a)a:setAttrShow()end
function dispose(a)
a:removeNote()
a:unloadEffect()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
a.ui:removeFromParentAndCleanup(true)
end end)
_R("game/modules/heroBuddy/component/BuddyHeroCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_second_cell4")
a.panel_lh=a.panel:getUIByName("Panel_lh")
a.lb_des1=a.panel:getUIByName("Label_des1")
a.lb_des2=a.panel:getUIByName("Label_des2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
g.util.addLabelStroke(a.lb_des1,ccc3(0,0,0))
end
function setData(a,b,c)
a._data=b
a._isShow=c
local d=a:getHeroInfo()
if not d then
a.panel:setVisible(false)
return
else
a.panel:setVisible(true)
end
a.lb_des1:setText(string.format("LV.%s",d.level))
if d.evolve_level and d.evolve_level>0 then
a.lb_des2:setText(string.format("%s+%s",d.record.name,d.evolve_level))
else
a.lb_des2:setText(string.format("%s",d.record.name))
end
a.lb_des2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a:addHeroPic(d)
end
function getHeroInfo(a)
if a._isShow then
local b=require("game.modules.formation.FormationProxy"):ins()
return b.heroFormationInfo:getBuddyHeroInfo(a._data["id"])
else
return g.mainData.heroFormationData:getBuddyHeroInfo(a._data["id"])
end
end
function addHeroPic(a,b)
if a.heroArmature then
a.heroArmature:dispose()
a.heroArmature:removeFromParentAndCleanup(true)
a.heroArmature=nil
end
if b:getLihuiId()then
a.heroArmature=g.spineSpriteManager:getLihuiSprite(b:getLihuiId())
a.heroArmature:setScale(0.75*0.7)
a.panel_lh:addChild(a.heroArmature)
end
end
function dispose(a)
super.dispose(a)
a._isShow=nil
a._data=nil
a.panel=nil
end end)
_R("game/modules/heroBuddy/component/BuddyLockCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_second_cell3")
a.lb_top=a.panel:getUIByName("Label_des_top")
a.lb_num1=a.panel:getUIByName("Label_number1")
a.lb_num2=a.panel:getUIByName("Label_number2")
a.panel_icon1=a.panel:getUIByName("Panel_icon1")
a.panel_icon2=a.panel:getUIByName("Panel_icon2")
a.lb_des=a.panel:getUIByName("Label_des_bottom")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
g.util.addLabelStroke(a.lb_des,ccc3(0,0,0))
a.panel:setTouchEnabled(false)
end
function setData(a,b)
a._data=b
a.lb_top:setText(string.format(lang("translate_1035"),b["open_level"]))
for c,d in ipairs(b["open_cost"])do
if a["coin"..c]then
a["coin"..c]:removeFromParentAndCleanup(true)
a["coin"..c]=nil
end
a["coin"..c]=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_6,false,nil,false)
a["coin"..c]:setBgVisible(false)
a["panel_icon"..c]:addChild(a["coin"..c])
a["lb_num"..c]:setText(d[3])
end
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function dispose(a)
super.dispose(a)
a._data=nil
a.initStatus=nil
a.panel=nil
end end)
_R("game/modules/heroBuddy/component/BuddyNoteCell1",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_second_cell1")
a.lb_des=a.panel:getUIByName("Label_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)a.lb_des:setText(b["un_lock_des"])end
_B(_M,"dispose",1023) end)
_R("game/modules/heroBuddy/component/BuddyNoteCell2",function(...) module(...,_SU"BaseUI",_PS)AttrConst=_RC"AttrConst"
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_second_cell2")
a.lb_des1=a.panel:getUIByName("Label_des1")
a.lb_des2=a.panel:getUIByName("Label_des2")
a.lb_des3=a.panel:getUIByName("Label_des3")
a.lb_des4=a.panel:getUIByName("Label_des4")
a.lb_des5=a.panel:getUIByName("Label_des5")
a.lb_des6=a.panel:getUIByName("Label_des6")
a.lb_des7=a.panel:getUIByName("Label_des7")
a.lb_des8=a.panel:getUIByName("Label_des8")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
if c then return end
a._data=b
a.lb_des3:setVisible(false)
a.lb_des4:setVisible(false)
a.lb_des5:setVisible(false)
a.lb_des6:setVisible(false)
a.lb_des7:setVisible(false)
a.lb_des8:setVisible(false)
local d=g.mainData.heroFormationData:getBuddyAttrMap()[a._data["id"]]
for e,f in ipairs(b["attr_plus_pencent"])do
local h=f[1]
local i=AttrConst.per_final_map[h]
local j=0
if(i)then
j=d[i]or 0
end
local k=math.floor((d[h]or 0)+j)
local l=g.databaseManager.affixReader:getName(h)
if e==1 then
a.lb_des1:setText(string.format(lang("translate_1034"),l))
a.lb_des2:setText(k)
else
a["lb_des"..(e*2-1)]:setVisible(true)
a["lb_des"..(e*2)]:setVisible(true)
a["lb_des"..(e*2-1)]:setText(string.format(lang("translate_1034"),l))
a["lb_des"..(e*2)]:setText(k)
end
end
end
function dispose(a)
super.dispose(a)
a._data=nil
a.panel=nil
end end)
_R("game/modules/heroBuddy/component/BuddyUpgradeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_upgrade_message_title")
a.lb_lv=a.panel:getUIByName("Label_lv")
a.lb_des=a.panel:getUIByName("Label_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b.upgrade_info
a._lv=b.level
a.lb_des:setText(a._data["upgrade_des"])
a.lb_lv:setText(string.format("Lv.%s",a._data["lv"]))
if a._lv>=a._data["lv"]then
a.lb_des:setColor(ccc3(0x2f,0xf1,0x35))
a.lb_lv:setColor(ccc3(0x2f,0xf1,0x35))
else
a.lb_des:setColor(ccc3(0xff,0xcb,0x5c))
a.lb_lv:setColor(ccc3(0xff,0xcb,0x5c))
end
end end)
_R("game/modules/heroBuddy/component/BuddyUpgradeInfo",function(...) BuddyUpgradeCell=_RM"heroBuddy.component.BuddyUpgradeCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b,c)
a.record=c and c.record
a:_initLayout()
a:_initListview()
a:setData()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_upgrade_message")
a.listview=a.panel:getUIByName("ListView_attr")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_buddy_title=a.panel:getUIByName("Label_buddy_title")
a.lb_buddy_attr=a.panel:getUIByName("Label_buddy_attr")
a:addWidget(a.panel)
a:setOutSideClose(true)
a:panelReady()
g.util.addLabelStroke(a.lb_title,ccc3(0x82,0x24,0x0f))
end
function _initListview(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BuddyUpgradeCell,40,0,1,480,0)
end
function setData(a)
a.lb_buddy_title:setText(a.record["title_des"])
a._listViewAdapter:resetData(a:getPageData())
a.lb_buddy_attr:setText(a:getShowAttr())
end
function getShowAttr(a)
local b={}
local c=g.mainData.heroFormationData:getBuddyLevel(a.record["id"])
for d,e in ipairs(a.record["buddy_upgrade_consume"])do
local f=g.databaseManager.buddyUpgradeReader:getRowById(e)
if c>=f["lv"]then
for h,i in ipairs(f["attr_plus_pencent"])do
if b[i[1]]==nil then
b[i[1]]=i[2]
else
b[i[1]]=b[i[1]]+i[2]
end
end
end
end
local j={9,1,4,5}
local k=""
local l=1
for m,n in ipairs(j)do
key=n
var=b[n]
if var then
if l==1 then
k=string.format("%s:%s%%",g.databaseManager.affixReader:getName(key),var/100)
l=l+1
else
k=string.format("%s     %s:%s%%",k,g.databaseManager.affixReader:getName(key),var/100)
l=l+1
end
end
end
return k
end
function getPageData(a)
local b={}
local c=g.mainData.heroFormationData:getBuddyLevel(a.record["id"])
for d,e in ipairs(a.record["buddy_upgrade_consume"])do
local f=g.databaseManager.buddyUpgradeReader:getRowById(e)
table.insert(b,{upgrade_info=f,level=c})
end
return b
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.buddyUpgradeInfo end end)
_R("game/modules/heroBuddy/component/HeroBuddyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BuddyNoteCell1=_RM"heroBuddy.component.BuddyNoteCell1"
BuddyNoteCell2=_RM"heroBuddy.component.BuddyNoteCell2"
BuddyLockCell=_RM"heroBuddy.component.BuddyLockCell"
BuddyHeroCell=_RM"heroBuddy.component.BuddyHeroCell"
FormationProxy=_RM"formation.FormationProxy"
function ctor(a)
super.ctor(a)
a.proxy=FormationProxy:ins()
a:_initLayout()
a:_createNotes()
a:_addNoter()
a:_resetStatus()
end
function _addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._updateHasNum,a)
regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.refreshRed,a)
end
function _removeNoter(a)
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
if hasNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)then
removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_second")
a:addChild(a.panel)
a.img_bg1=a.panel:getUIByName("Image_bg1")
a.img_bg2=a.panel:getUIByName("Image_bg2")
a.img_bg3=a.panel:getUIByName("Image_bg3")
a.img_bg4=a.panel:getUIByName("Image_bg4")
a.panel_effect1=a.panel:getUIByName("Panel_effect1")
a.panel_effect2=a.panel:getUIByName("Panel_effect2")
a.panel_effect3=a.panel:getUIByName("Panel_effect3")
a.panel_effect4=a.panel:getUIByName("Panel_effect4")
a.panel_touch1=a.panel:getUIByName("Panel_touch1")
a.panel_touch2=a.panel:getUIByName("Panel_touch2")
a.panel_touch3=a.panel:getUIByName("Panel_touch3")
a.panel_touch4=a.panel:getUIByName("Panel_touch4")
a.red_1=a.panel:getUIByName("Image_red1")
a.red_2=a.panel:getUIByName("Image_red2")
a.red_3=a.panel:getUIByName("Image_red3")
a.red_4=a.panel:getUIByName("Image_red4")
a.img_defense=a.panel:getUIByName("Image_defense_top")
a.img_life=a.panel:getUIByName("Image_life_top")
a.img_attack=a.panel:getUIByName("Image_attack_top")
a.img_almighty=a.panel:getUIByName("Image_almighty_top")
a.bt_add1=a.panel:getUIByName("Button_add1")
a.bt_add2=a.panel:getUIByName("Button_add2")
a.bt_add3=a.panel:getUIByName("Button_add3")
a.bt_add4=a.panel:getUIByName("Button_add4")
a.lb_des1=a.panel:getUIByName("Label_des1")
a.lb_des2=a.panel:getUIByName("Label_des2")
a.lb_des3=a.panel:getUIByName("Label_des3")
a.lb_des4=a.panel:getUIByName("Label_des4")
a.panel_lh1=a.panel:getUIByName("Panel_lh1")
a.panel_lh2=a.panel:getUIByName("Panel_lh2")
a.panel_lh3=a.panel:getUIByName("Panel_lh3")
a.panel_lh4=a.panel:getUIByName("Panel_lh4")
a.img_1=a.panel:getUIByName("Image_defense")
a.img_2=a.panel:getUIByName("Image_life")
a.img_3=a.panel:getUIByName("Image_attack")
a.img_4=a.panel:getUIByName("Image_almighty")
a.panel_hero1=a.panel:getUIByName("Panel_hero1")
a.bt_upgrade1=a.panel:getUIByName("Button_upgrade1")
a.panel_upgrade1=a.panel:getUIByName("Panel_upgrade1")
a.lb_full1=a.panel:getUIByName("Label_full1")
a.lb_num1=a.panel:getUIByName("Label_num1")
a.lb_lv1=a.panel:getUIByName("Label_lv1")
a.lb_hero_des1=a.panel:getUIByName("Label_hero_des1")
a.panel_hero2=a.panel:getUIByName("Panel_hero2")
a.bt_upgrade2=a.panel:getUIByName("Button_upgrade2")
a.panel_upgrade2=a.panel:getUIByName("Panel_upgrade2")
a.lb_full2=a.panel:getUIByName("Label_full2")
a.lb_num2=a.panel:getUIByName("Label_num2")
a.lb_lv2=a.panel:getUIByName("Label_lv2")
a.lb_hero_des2=a.panel:getUIByName("Label_hero_des2")
a.panel_hero3=a.panel:getUIByName("Panel_hero3")
a.bt_upgrade3=a.panel:getUIByName("Button_upgrade3")
a.panel_upgrade3=a.panel:getUIByName("Panel_upgrade3")
a.lb_full3=a.panel:getUIByName("Label_full3")
a.lb_num3=a.panel:getUIByName("Label_num3")
a.lb_lv3=a.panel:getUIByName("Label_lv3")
a.lb_hero_des3=a.panel:getUIByName("Label_hero_des3")
a.panel_hero4=a.panel:getUIByName("Panel_hero4")
a.bt_upgrade4=a.panel:getUIByName("Button_upgrade4")
a.panel_upgrade4=a.panel:getUIByName("Panel_upgrade4")
a.lb_full4=a.panel:getUIByName("Label_full4")
a.lb_num4=a.panel:getUIByName("Label_num4")
a.lb_lv4=a.panel:getUIByName("Label_lv4")
a.lb_hero_des4=a.panel:getUIByName("Label_hero_des4")
a.bt_check1=a.panel:getUIByName("Button_check1")
a.bt_check2=a.panel:getUIByName("Button_check2")
a.bt_check3=a.panel:getUIByName("Button_check3")
a.bt_check4=a.panel:getUIByName("Button_check4")
g.util.addLabelStroke(a.lb_des1,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_des2,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_des3,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_des4,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_full1,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_num1,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_lv1,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_full2,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_num2,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_lv2,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_full3,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_num3,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_lv3,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_full4,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_num4,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_lv4,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_hero_des1,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_hero_des2,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_hero_des3,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_hero_des4,ccc3(0,0,0))
a.panel_hero1:setVisible(false)
a.panel_hero2:setVisible(false)
a.panel_hero3:setVisible(false)
a.panel_hero4:setVisible(false)
a.red_1:setVisible(false)
a.red_2:setVisible(false)
a.red_3:setVisible(false)
a.red_4:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _createNotes(a)
a.note1=BuddyNoteCell1:new()
a.note2=BuddyNoteCell1:new()
a.note3=BuddyNoteCell1:new()
a.note4=BuddyNoteCell1:new()
a.panel:addChild(a.note1)
a.panel:addChild(a.note2)
a.panel:addChild(a.note3)
a.panel:addChild(a.note4)
a.note1:setAnchorPoint(ccp(0.5,1))
a.note2:setAnchorPoint(ccp(0.5,1))
a.note3:setAnchorPoint(ccp(0.5,1))
a.note4:setAnchorPoint(ccp(0.5,1))
a.note1:setPosition(ccp(a.img_defense:getPositionX(),a.img_defense:getPositionY()-15))
a.note2:setPosition(ccp(a.img_life:getPositionX(),a.img_life:getPositionY()-15))
a.note3:setPosition(ccp(a.img_attack:getPositionX(),a.img_attack:getPositionY()-15))
a.note4:setPosition(ccp(a.img_almighty:getPositionX(),a.img_almighty:getPositionY()-15))
a.note_unlock1=BuddyNoteCell2:new()
a.note_unlock2=BuddyNoteCell2:new()
a.note_unlock3=BuddyNoteCell2:new()
a.note_unlock4=BuddyNoteCell2:new()
a.panel:addChild(a.note_unlock1)
a.panel:addChild(a.note_unlock2)
a.panel:addChild(a.note_unlock3)
a.panel:addChild(a.note_unlock4)
a.note_unlock1:setAnchorPoint(ccp(0.5,1))
a.note_unlock2:setAnchorPoint(ccp(0.5,1))
a.note_unlock3:setAnchorPoint(ccp(0.5,1))
a.note_unlock4:setAnchorPoint(ccp(0.5,1))
a.note_unlock1:setPosition(ccp(a.img_defense:getPositionX(),a.img_defense:getPositionY()+5))
a.note_unlock2:setPosition(ccp(a.img_life:getPositionX(),a.img_life:getPositionY()+5))
a.note_unlock3:setPosition(ccp(a.img_attack:getPositionX(),a.img_attack:getPositionY()+5))
a.note_unlock4:setPosition(ccp(a.img_almighty:getPositionX(),a.img_almighty:getPositionY()+5))
a.lock1=BuddyLockCell:new()
a.lock2=BuddyLockCell:new()
a.lock3=BuddyLockCell:new()
a.lock4=BuddyLockCell:new()
a.lock1:setAnchorPoint(ccp(0.5,0.5))
a.lock2:setAnchorPoint(ccp(0.5,0.5))
a.lock3:setAnchorPoint(ccp(0.5,0.5))
a.lock4:setAnchorPoint(ccp(0.5,0.5))
a.panel:addChild(a.lock1)
a.panel:addChild(a.lock2)
a.panel:addChild(a.lock3)
a.panel:addChild(a.lock4)
a.lock1:setPosition(ccp(a.bt_add1:getPosition()))
a.lock2:setPosition(ccp(a.bt_add2:getPosition()))
a.lock3:setPosition(ccp(a.bt_add3:getPosition()))
a.lock4:setPosition(ccp(a.bt_add4:getPosition()))
a.buddyHero1=BuddyHeroCell:new()
a.buddyHero2=BuddyHeroCell:new()
a.buddyHero3=BuddyHeroCell:new()
a.buddyHero4=BuddyHeroCell:new()
a.panel_lh1:addChild(a.buddyHero1)
a.panel_lh2:addChild(a.buddyHero2)
a.panel_lh3:addChild(a.buddyHero3)
a.panel_lh4:addChild(a.buddyHero4)
a:creteEffects()
end
function creteEffects(a)
local b="zhuzhenjunTX_hong"
local c="zhuzhenjunTX_lan"
local d="zhuzhenjunTX_lv"
local e="zhuzhenjunTX_jin"
a.effect_1=g.uiEffectUtil:playArmature(c,c,ccp(0,0),1,a.panel_effect1)
a.effect_2=g.uiEffectUtil:playArmature(d,d,ccp(0,0),1,a.panel_effect2)
a.effect_3=g.uiEffectUtil:playArmature(b,b,ccp(0,0),1,a.panel_effect3)
a.effect_4=g.uiEffectUtil:playArmature(e,e,ccp(0,0),1,a.panel_effect4)
end
function _resetStatus(a)
a.img_1:setVisible(true)
a.img_2:setVisible(true)
a.img_3:setVisible(true)
a.img_4:setVisible(true)
a.bt_add1:setVisible(true)
a.bt_add2:setVisible(true)
a.bt_add3:setVisible(true)
a.bt_add4:setVisible(true)
a.lb_des1:setVisible(true)
a.lb_des2:setVisible(true)
a.lb_des3:setVisible(true)
a.lb_des4:setVisible(true)
a.lock1:setVisible(false)
a.lock2:setVisible(false)
a.lock3:setVisible(false)
a.lock4:setVisible(false)
a.note1:setVisible(false)
a.note2:setVisible(false)
a.note3:setVisible(false)
a.note4:setVisible(false)
a.note_unlock1:setVisible(false)
a.note_unlock2:setVisible(false)
a.note_unlock3:setVisible(false)
a.note_unlock4:setVisible(false)
a.panel_lh1:setVisible(false)
a.panel_lh2:setVisible(false)
a.panel_lh3:setVisible(false)
a.panel_lh4:setVisible(false)
a.panel_hero1:setVisible(false)
a.panel_hero2:setVisible(false)
a.panel_hero3:setVisible(false)
a.panel_hero4:setVisible(false)
a.red_1:setVisible(false)
a.red_2:setVisible(false)
a.red_3:setVisible(false)
a.red_4:setVisible(false)
end
function setData(a,b,c)
super.setData(a,b)
a:_resetStatus()
a._data=b["records"]
a._isShow=b["isShow"]
a:_initStatus()
a:setButtonStatus()
a:refreshRed()
end
function setButtonStatus(a)
if a._isShow then
for b=1,4 do
a["panel_touch"..b]:setTouchEnabled(false)
a["note"..b]:setVisible(false)
a["note_unlock"..b]:setVisible(false)
end
a.img_bg1:setVisible(false)
a.img_bg2:setVisible(false)
a.img_bg3:setVisible(false)
a.img_bg4:setVisible(false)
a.img_defense:setVisible(false)
a.img_life:setVisible(false)
a.img_attack:setVisible(false)
a.img_almighty:setVisible(false)
end
end
function _initStatus(a)
for b,c in ipairs(a._data)do
a["note"..b]:setVisible(true)
a["lock"..b]:setVisible(true)
a["note_unlock"..b]:setVisible(false)
a["panel_lh"..b]:setVisible(false)
a["note"..b]:setData(c)
local d=a:getBuddy()[c["id"]]
if d then
if not a._isShow then
a["panel_hero"..b]:setVisible(true)
a:setUpgradeStatus(b,c)
end
a["bt_add"..b]:setVisible(true)
a["lb_des"..b]:setVisible(true)
a["lock"..b]:setVisible(false)
a["img_"..b]:setVisible(true)
if d>0 then
a["note"..b]:setVisible(false)
a["note_unlock"..b]:setVisible(true)
a["note_unlock"..b]:setData(c,a._isShow)
a["panel_lh"..b]:setVisible(true)
a["buddyHero"..b]:setData(c,a._isShow)
a["bt_add"..b]:setVisible(false)
a["lb_des"..b]:setVisible(false)
a["img_"..b]:setVisible(false)
end
else
a["bt_add"..b]:setVisible(false)
a["lb_des"..b]:setVisible(false)
a["lock"..b]:setData(c)
end
end
end
function _updateHasNum(a)
if a._isShow then return end
for b,c in ipairs(a._data)do
local d=a:getBuddy()[c["id"]]
if d then
a:setUpgradeStatus(b,c)
a["note_unlock"..b]:setData(c,a._isShow)
end
end
end
function setUpgradeStatus(a,b,c)
local d=g.mainData.heroFormationData:getBuddyLevel(c["id"])
a["lb_lv"..b]:setText(d)
if d>=c["upgrade_limit"]then
a["panel_upgrade"..b]:setVisible(false)
a["lb_full"..b]:setVisible(true)
else
a["panel_upgrade"..b]:setVisible(true)
a["lb_full"..b]:setVisible(false)
a["lb_num"..b]:setText(a:getCostNumById(c["buddy_upgrade_consume"][d+1]))
if a:checkCanUpgrade(c)then
a["lb_num"..b]:setColor(ccc3(0xff,0xf8,0xd0))
else
a["lb_num"..b]:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
function checkCanUpgrade(a,b)
local c=g.mainData.heroFormationData:getBuddyLevel(b["id"])
local d=b["buddy_upgrade_consume"][c+1]
local e=g.databaseManager.buddyUpgradeReader:getRowById(d)
return g.costManager:isCostEnoughByList(e["upgrade_cost"])
end
function getCostNumById(a,b)
local c=g.databaseManager.buddyUpgradeReader:getRowById(b)
return c["upgrade_cost"][1][3]
end
function createTabEvent(a)
local b={}
b["Panel_touch1"]=function()a:openChoose(1)end
b["Panel_touch2"]=function()a:openChoose(2)end
b["Panel_touch3"]=function()a:openChoose(3)end
b["Panel_touch4"]=function()a:openChoose(4)end
b["Button_upgrade1"]=function()a:upgrade(1)end
b["Button_upgrade2"]=function()a:upgrade(2)end
b["Button_upgrade3"]=function()a:upgrade(3)end
b["Button_upgrade4"]=function()a:upgrade(4)end
b["Button_check1"]=function()a:check(1)end
b["Button_check2"]=function()a:check(2)end
b["Button_check3"]=function()a:check(3)end
b["Button_check4"]=function()a:check(4)end
b["Button_reset1"]=function()a:reset(1)end
b["Button_reset2"]=function()a:reset(2)end
b["Button_reset3"]=function()a:reset(3)end
b["Button_reset4"]=function()a:reset(4)end
return b
end
function openBuddy(a,b)
if a._isShow then return end
local c=a:getBuddy()[a._data[b]["pre_id"]]or(a._data[b]["pre_id"]==nil)
if c then
local d=function()
a.proxy:sendOpenBuddy(a._data[b]["id"],function()
a:_initStatus()
a:refreshRed()
g.alertSuspend:showAlert(lang("zyl_4"))
AudioEngine.playEffectByID(428)
sendNotification(g.noteConst.FORMATION_BUDDY_OPEN_OK)
end)
end
local e=a._data[b]["open_cost"]
local f={
cancelCb=nil,
sureCb=d,
richText=string.format(lang("translate_1032"),e[1][3],g.priceIconFactory:getNameByTable(e[1]),e[2][3],g.priceIconFactory:getNameByTable(e[2])),
tip1=nil,
tip2=nil,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)
else
g.alertSuspend:showAlert(lang("translate_1033"))
end
end
function openChoose(a,b)
local c=a:getBuddy()[a._data[b]["id"]]
if c then
if(c>0)then
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{c,3})
else
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{3,a._data[b]["id"]})
end
else
a:openBuddy(b)
end
end
function getBuddy(a)
if a._isShow then
local b=require("game.modules.formation.FormationProxy"):ins()
return b.heroFormationInfo.buddy
else
return g.mainData.heroFormationData.buddy
end
end
function reset(a,b)
local c=a._data[b]
local d=g.mainData.heroFormationData:getBuddyLevel(c["id"])
if d==0 then
g.alertSuspend:showAlert(lang("translate_2058"))
return
end
if not g.costManager:isCostEnoughByList(c.reset_cost)then
g.alertSuspend:showAlert(lang("translate_2059"))
return
end
g.moduleManager.open(g.panelNameConst.heroBuddyResetPanel,a._data[b])
end
function upgrade(a,b)
local c=a._data[b]
local d=g.mainData.heroFormationData:getBuddyLevel(c["id"])
local e=c["upgrade_level"]
if g.mainData.userdata.level<e then
g.alertSuspend:showAlert(string.format(lang("translate_1444"),e))
return
end
if d>=c["upgrade_limit"]then
g.alertSuspend:showAlert(lang("translate_745"))
return
end
local f=c["buddy_upgrade_consume"][d+1]
local h=g.databaseManager.buddyUpgradeReader:getRowById(f)
local i=h["upgrade_cost"][1]
if not a:checkCanUpgrade(c)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=i[2]})
return
end
a.proxy:buddyUpgrade(c["id"],function()
g.alertSuspend:showAlert(lang("translate_1445"))
sendNotification(g.noteConst.FORMATION_BUDDY_UPGRADE_OK)
end)
end
function check(a,b)
g.moduleManager.open(g.panelNameConst.buddyUpgradeInfo,{record=a._data[b]})
end
function createTabSound(a)
local b={}
b["Panel_touch1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)
a.panel=nil
a.proxy=nil
a._isShow=nil
a._data=nil
a:_removeNoter()
super.dispose(a)
end
function refreshRed(a)
if a._isShow then return end
local b={}
for c,d in ipairs(a._data)do
local e=a:getBuddy()[c]
local f=a:getBuddy()[d["pre_id"]]or(d["pre_id"]==nil)
if e==0 and g.mainData.heroFormationData:isHaveBuddyToOn()then
b[c]=true
elseif e==nil and f and a.proxy:checkCanOpenBuddy(c,true)then
b[c]=true
else
b[c]=false
end
end
for h,i in ipairs(b)do
a["red_"..h]:setVisible(b[h])
end
end end)
_R("game/modules/heroBuddy/reset/HeroBuddyResetPanel",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FormationProxy=_RM"formation.FormationProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=FormationProxy:ins()
a.buddyInfo=c
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_buddy_reset")
a.listview=a.panel:getUIByName("ListView_reset")
a.costLab=a.panel:getUIByName("Label_cost")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a.confirmBtn=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listview:setDirection(1)
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setDataToUI()
end
function setDataToUI(a)
a.costLab:setText(a.buddyInfo.reset_cost[1][3])
a._listViewAdapter:resetData(a:getRewardData())
end
function getRewardData(a)
local b=g.mainData.heroFormationData:getBuddyLevel(a.buddyInfo["id"])
local c={}
for d=1,b do
local e=a.buddyInfo["buddy_upgrade_consume"][d]
local f=g.databaseManager.buddyUpgradeReader:getRowById(e)
local h=f["upgrade_cost"][1]
table.insert(c,h)
end
a.reward=a:mergeRewards(c)
return a.reward
end
function mergeRewards(a,b)
local c={}
for d,e in ipairs(b)do
if e[1]==4 then
if c[e[2]]then
c[e[2]]=e[3]+c[e[2]]
else
c[e[2]]=e[3]
end
end
end
local f={}
for g,h in pairs(c)do
table.insert(f,{4,g,h})
end
return f
end
function createTabEvent(a)
local b={}
b["Button_cancel"]=function()a:close()end
b["Button_confirm"]=function()
local b=function()
sendNotification(g.noteConst.FORMATION_BUDDY_UPGRADE_OK)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
a:close()
end
a.proxy:buddyReset(a.buddyInfo,b)
end
return b
end
_B(_M,"createTabSound",3342)
function dispose(a)a.reward=nil end
function getName(a)return g.panelNameConst.heroBuddyResetPanel end end)
