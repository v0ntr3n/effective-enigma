local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/statue/StatueInfoItem",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StatueAttrCell=_RM"statue.component.StatueAttrCell"
StatueUnionInfoCell=_RM"statue.component.StatueUnionInfoCell"
StatueTitleInfoCell=_RM"statue.component.StatueTitleInfoCell"
StatueGiftInfoCell=_RM"statue.component.StatueGiftInfoCell"
function ctor(a,b)
super.ctor(a)
a.item=b
a:initPanel()
a:regNoter()
end
function setItem(a,b)
a.item=b
a.listView:removeAllItems()
a:updateItems()
end
function update(a)
if not a.listView then return end
a.listView:removeAllItems()
a:updateItems()
end
function updateItems(a)
local b=StatueTitleInfoCell:new()
b:setData(a.item)
a.listView:pushBackCustomItem(b)
local c=StatueAttrCell:new()
c:setData(a.item.attrShowMap)
a.listView:pushBackCustomItem(c)
local d=StatueGiftInfoCell:new()
d:setData(a.item.dbItem.star_gift,a.item.star)
a.listView:pushBackCustomItem(d)
local e=StatueUnionInfoCell:new()
e:setData(g.mainData.statueData.unionMapShow[a.item.dbItem.id])
a.listView:pushBackCustomItem(e)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_statue_info")
a:addChild(a.panel)
a.listView=a.panel:getUIByName("ListView_info")
a:updateItems()
end
_B(_M,"createInstance",239)
function regNoter(a)regNotification(g.noteConst.NOTE_STATUE_UPDATE,a.update,a)end
function unregNoter(a)removeNotification(g.noteConst.NOTE_STATUE_UPDATE,a)end
function dispose(a)a:unregNoter()super.dispose(a)end end)
_R("game/modules/statue/StatueItem",function(...) module(...,seeall("lib.Class"),_PS)
HalidomUtil=_RM"halidom.HalidomUtil"
StatueProxy=_RM"statue.StatueProxy"
MAX_LEVEL=3
MAX_STAR=3
level=nil
star=nil
attrMap=nil
system_attrMap=nil
attrShowMap=nil
function ctor(a,...)
super.ctor(a,...)
a.proxy=StatueProxy:ins()
a.level=0
a.star=0
a.baseAttr={}
a.attrShowMap={}
end
function getBaseAttrId(a)
if a.baseAttrIds then return a.baseAttrIds end
a.baseAttrIds={}
for b,c in ipairs(a.dbItem.wash_base)do
a.baseAttrIds[b]=c[1]
end
return a.baseAttrIds
end
function getBaseAttrIndex(a)
if a.baseAttrIndexs then return a.baseAttrIndexs end
a.baseAttrIndexs={}
for b,c in ipairs(a.dbItem.wash_base)do
a.baseAttrIndexs[c[1]]=b
end
return a.baseAttrIndexs
end
function initGiftMap(a)
a.giftMap_star={}
for b,c in ipairs(a["dbItem"]["star_gift"])do
local d,e=c[1],c[2]
a.giftMap_star[d]=e
end
end
function setDBItem(a,b)
a.dbItem=b
MAX_LEVEL=b.level_limit
MAX_STAR=#b.progress_need_lv
a.level=0
a.star=0
a.baseAttr={}
for c,d in ipairs(a.dbItem.wash_base)do
a.baseAttr[d[1]]=0
end
a.lastWashValues=clone(a.baseAttr)
a:initStarAttrs()
a:initGiftMap()
a:_calculateAttr()
end
function getMaxAttrById(a,b)
local c=a.level+1
if c>MAX_LEVEL then
return-1
end
local d=a.dbItem.wash_max_value[c]
return d[a:getBaseAttrIndex()[b]]
end
function isWashMax(a)
local b=a.level+1
if b>MAX_LEVEL then
b=MAX_LEVEL
end
local c=a.dbItem.wash_max_value[b]
for d,e in ipairs(c)do
if a.baseAttr[a:getBaseAttrId()[d]]<e then
return false
end
end
return true
end
function canWash(a)
if a.level>=MAX_LEVEL then
return false
end
return not a:isWashMax()
end
function canBreak(a)return a.level<MAX_LEVEL and a:isWashMax()end
function getLevelCost(a)
if a:canBreak()then
local b=a.dbItem.break_cost
local c=a.level+1
return b[c][1],b[c][2]
elseif a:canWash()then
local d=a.dbItem.level_cost
local e=a.level+1
return d[e][1],d[e][2]
else
return nil,nil
end
end
function saveCurrentWashValue(a)a.lastWashValues=clone(a.baseAttr)end
function clearWashHistoryRecord(a)a.lastWashValues={}end
function initStarAttrs(a)
local b={[0]={}}
for c=1,a:getMaxStar()do
b[c]=clone(b[c-1])
for d,e in ipairs(a.dbItem["star_attrs"..c])do
b[c][e[1]]=(b[c][e[1]]or 0)+e[2]
end
end
a.itemStarAttrs=b
end
function getStarAttrsByStar(a,b)return a.itemStarAttrs[b]end
function setData(a,b)
a.level=b["level"]or a.level
a.star=b["star"]or a.star
a.baseAttr=toarray(b["attr"])or{}
if not next(a.baseAttr)then
for c,d in ipairs(a.dbItem.wash_base)do
a.baseAttr[d[1]]=0
end
end
a:_calculateAttr()
g.mainData.statueData:setCalculateFlag()
end
function getMaxStar(a)
local b=0
for c,d in ipairs(a.dbItem.progress_need_lv)do
if b<d[1]then
b=d[1]
end
end
return b
end
function canStarUp(a,b)
if a.star>=a:getMaxStar()then
if b~=false then
g.alertSuspend:showAlert(lang("translate_2652"))
end
return false
end
local c=a.dbItem.progress_need_lv
for d,e in ipairs(c)do
if e[1]==a.star+1 then
if e[2]>a.level then
if b~=false then
g.alertSuspend:showAlert(lang("translate_2653"))
end
return false
else
return a:canAffordStarUp(b)
end
end
end
end
function canAffordStarUp(a,b)
local c,d=a.dbItem.fragment,a.dbItem.star_cost[a.star+1]
local e=g.mainData.bagData:getNumByTempId(c)
if e>=d then
return true
end
if b then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
else
if b==nil then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})
end
return false
end
end
function canAffordLevelUp(a,b)
local c,d=a:getLevelCost()
local e=g.mainData.bagData:getNumByTempId(c)
if e>=d then
return true
end
if b then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
else
if b==nil then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})
end
return false
end
end
function getLevelAttr(a)
local b={}
for c=1,a.level do
for d,e in ipairs(a.dbItem["wash_base"])do
local f=e[1]
local g=a.dbItem.wash_max_value[c][d]
local h={f,g}
table.insert(b,h)
end
end
return b
end
function _calculateAttr(a)
a.attrMap={}
a.attrMapStar={}
a.attrsStar={}
a.attrs=clone(a.baseAttr)
a:_calculateWashAttr()
a:_calculateBreakAttr()
a:_calculateStarAttr()
a:_calculateGiftAttr()
for b,c in pairs(a.attrs)do
table.insert(a.attrMap,{b,c})
end
for d,e in pairs(a.attrsStar)do
table.insert(a.attrMapStar,{d,e})
end
end
function _calculateWashAttr(a)
for b=1,a.level do
for c,d in ipairs(a:getBaseAttrId())do
g.attrUtil:addAttr(a.attrs,d,a.dbItem["wash_max_value"][b][c])
end
end
end
function _calculateBreakAttr(a)
for b=1,a.level do
g.attrUtil:addAttrs(a.attrs,a.dbItem["break_attrs"..b])
end
end
function _calculateStarAttr(a)
for b=1,a.star do
g.attrUtil:addAttrs(a.attrsStar,a.dbItem["star_attrs"..b])
end
end
function _calculateGiftAttr(a)
a.gift_attrMap={}
for b,c in ipairs(a.dbItem["star_gift"])do
local d,e=c[1],c[2]
if(a.star>=d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
g.attrUtil:addAttrs(a.gift_attrMap,f["attri_ids"])
end
end
end
function _setCalculateFlag(a)g.mainData.statueData:setCalculateFlag()end
function _calculateShowAttr(a)
a.attr_show_map={}
local b={}
for c,d in ipairs(a.attrMap)do
local e,f=d[1],d[2]
a.attr_show_map[c]={e,f}
b[e]=c
end
for g,h in pairs(a.gem_attrMap)do
h=h*(1+a.progress_gem_add/10000)
local i=b[g]
if(i)then
local j=a.attr_show_map[i]
j[2]=j[2]+h
else
table.insert(a.attr_show_map,{g,h})
b[g]=#a.attr_show_map
end
end
for k,l in pairs(a.gift_attrMap)do
local m=b[k]
if(m)then
local n=a.attr_show_map[m]
n[2]=n[2]+l
else
table.insert(a.attr_show_map,{k,l})
b[k]=#a.attr_show_map
end
end
end
function getRed(a)
local b=(a:canWash()or a:canBreak())and a:canAffordLevelUp(false)
local c=a:canStarUp(false)
local d=0
if b then d=d+1 end
if c then d=d+2 end
return d
end end)
_R("game/modules/statue/StatueLevelItem",function(...) module(...,_SU"BaseUI",_PS)
FragmentItemIcon=_RS"itemIcon.FragmentItemIcon"
StatueProxy=_RM"statue.StatueProxy"
StatueLevelAttrCell=_RM"statue.component.StatueLevelAttrCell"
function ctor(a,b)
a.item=b
super.ctor(a)
a.proxy=StatueProxy:ins()
a:initPanel()
a:initAttrs()
a:updateItem()
a:regNoter()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_statue_level")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.imageIcon=a.panel:getUIByName("Image_icon")
a.imageIconAll=a.panel:getUIByName("Image_icon_bg")
a.imageIconAll:setTouchEnabled(true)
a.labelNum=a.panel:getUIByName("Label_num")
a.icon=FragmentItemIcon:new()
a.imageIcon:addChild(a.icon)
a.icon:setAnchorPoint(ccp(0.5,0.5))
a.btn1=a.panel:getUIByName("Button_light")
a.btn2=a.panel:getUIByName("Button_light_tem")
a.btn3=a.panel:getUIByName("Button_break")
a.labelName=a.panel:getUIByName("Label_name")
a.labelLevel=a.panel:getUIByName("Label_level")
a.labelBtn3=a.panel:getUIByName("Label_58")
a.listView_attrs=a.panel:getUIByName("ListView_attrs")
end
function initAttrs(a)
a.attrItems={}
for b,c in ipairs(a.item:getBaseAttrId())do
local d=StatueLevelAttrCell:new()
a.attrItems[c]=d
a.listView_attrs:pushBackCustomItem(d)
end
a:updateAttrs()
end
function updateAttrs(a)
for b,c in pairs(a.item.baseAttr)do
a.attrItems[b]:setData({b,a.item.baseAttr[b],a.item:getMaxAttrById(b),a.item.baseAttr[b]-(a.item.lastWashValues[b]or a.item.baseAttr[b])})
end
if a.item:canBreak()then
a.btn1:setVisible(false)
a.btn2:setVisible(false)
a.btn3:setVisible(true)
else
a.btn1:setVisible(true)
a.btn2:setVisible(true)
a.btn3:setVisible(false)
end
if a.item:canWash()then
a.btn1:setVisible(true)
a.btn2:setVisible(true)
a.btn3:setVisible(false)
else
a.btn1:setVisible(false)
a.btn2:setVisible(false)
a.btn3:setVisible(true)
end
a.labelName:setText(a.item.dbItem.name)
a.labelLevel:setText(lang("ui_181")..a.item.level)
end
function updateItem(a)
local b,c=a.item:getLevelCost()
if b==nil then
a.imageIconAll:setVisible(false)
a.labelBtn3:setText(lang("translate_2654"))
return
else
a.labelBtn3:setText(lang("ui_1763"))
a.imageIconAll:setVisible(true)
end
local d=g.mainData.bagData:getNumByTempId(b)
a.icon:setTemplateId(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)
local e=g.itemFactory:getItemTypeByTid(b)==g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT
a.icon.fragmentIcon:setVisible(e)
if d<=0 then
g.util:shader(a.icon1,1,true)
else
g.util:shader(a.icon1,0,true)
end
a.labelNum:setText(d.."/"..c)
if d<c then
a.labelNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelNum:setColor(ccc3(0xce,0xba,0xad))
end
end
function setItem(a,b)
a.item=b
a.item:clearWashHistoryRecord()
a:updateAttrs()
a:updateItem()
end
function dispose(a)
for b,c in pairs(g.mainData.statueData.statueMap)do
c:clearWashHistoryRecord()
end
for d,e in pairs(a.attrItems)do
e:dispose()
end
a:unregNoter()
super.dispose(a)
end
_B(_M,"createInstance",239,"regNoter",1434,"unregNoter",841)
function _creatEventTb(a)
local b={}
b["Button_light"]=function()
a.proxy:levelUp(a.item,1,function()
a:updateAttrs()
a:updateItem()
end)
end
b["Button_light_tem"]=function()
a.proxy:levelUp(a.item,10,function()
a:updateAttrs()
a:updateItem()
end)
end
b["Button_break"]=function()
local b=clone(a.item.attrs)
a.proxy:levelUp(a.item,-999999999,function()
local c=a.item.attrs
local d=g.attrUtil:getAttrList(c)
table.sort(d,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
g.moduleManager.open(g.panelNameConst.statueLevelOKPanel,{arm=a.item,attr_before=b,attr_after=d})
a:updateAttrs()
a:updateItem()
end)
end
b["Image_icon_bg"]=function()
local b=a.item:getLevelCost()
if b then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
end
end
return b
end
function _creatEventSoundTb(a)
local b={}
b["Button_light"]=2
b["Button_light_tem"]=2
b["Button_break"]=2
b["Image_icon_bg"]=58
return b
end end)
_R("game/modules/statue/StatueLevelOkPanel",function()return function(...) module(...,_SM"armRed.ArmToRedOkPanel",_PS)
local BaseUpgradeOkPanel=_RM"uiModule.BaseUpgradeOkPanel"
ArmConst=_RC"ArmConst"
ArmRedProxy=_RM"armRed.ArmRedProxy"
jinengjiesuoTX="common/jinengjiesuoTX"
getSkillValue=BaseUpgradeOkPanel.getSkillValue
getSkillDes=BaseUpgradeOkPanel.getSkillDes
playSkillAction=BaseUpgradeOkPanel.playSkillAction
_B(_M,"loadRes",2723,"removeRes",2724)
function _creatImage(a,b)
return BaseUpgradeOkPanel.createStatueBigPicIcon(a.arm.dbItem,b or a.arm.level)
end
function addArmatureFirst(a)
BaseUpgradeOkPanel.runDelayedFirstArmature(a,a:_creatImage(a.arm.level-1),ccp(170,80),1.15)
end
function addArmature(a)BaseUpgradeOkPanel.runStatueSecondArmature(a)end
function parseArgs(a,b)
a.arm=b["arm"]
a.id_before=b["id_before"]
a.callback=b["callback"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))
if a.skill_id then
a.haveGift=true
a.isSkill=true
local b=g.databaseManager.skillPetReader:getRowById(a.skill_id)
BaseUpgradeOkPanel.buildSkillIconQuality(a,b)
a.label_unlock:setText(" ")
a.label_des:setText(" ")
a.des=BaseUpgradeOkPanel.buildGiftRecordDesc(a,b)
else
a.haveGift=false
a.panel_gift:setVisible(false)
end
local c=a.arm["level"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local d=lang("translate_2666")
a.labelName1:setText(string.format(d,c-1))
a.labelName2:setText(string.format(d,c))
BaseUpgradeOkPanel.fillAttrRows(a,function(b)
local c=a.attr_after[b]
local d=c[1]
return d,a.attr_before[d]or 0,c[2]
end,true)
end
function playEffect(a)super.playEffect(a)BaseUpgradeOkPanel.playStatueGiftEffect(a)end
function getName(a)return g.panelNameConst.statueLevelOKPanel end
_B(_M,"close",2271) end end,true)
_R("game/modules/statue/StatuePanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StatueProxy=_RM"statue.StatueProxy"
StatueHeadCell=_RM"statue.component.StatueHeadCell"
StatueInfoItem=_RM"statue.StatueInfoItem"
StatueLevelItem=_RM"statue.StatueLevelItem"
StatueStarItem=_RM"statue.StatueStarItem"
TAB_INFO=1
TAB_LEVEL=2
TAB_STAR=3
function getName(a)return g.panelNameConst.statuePanel end
function dispose(a)
for b,c in pairs(a.spriteMap)do
if c.dispose then
c:dispose()
c=nil
end
end
a.current=nil
a.spriteMap=nil
a:unregNoter()
super.dispose(a)
end
function regNoter(a)
regNotification(g.noteConst.NOTE_STATUE_BREAK,a.updateItem,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRed,a)
end
function unregNoter(a)
removeNotification(g.noteConst.NOTE_STATUE_BREAK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=StatueProxy:ins()
a._proxy:checkDataAvialable(function()
a:_initLayout()
a:_initButtons()
a.pos=c
a:_initPanel()
a:regNoter()
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_statue_main")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.btnInfo=a.panel:getUIByName("Button_info")
a.btnLevel=a.panel:getUIByName("Button_level")
a.btnStar=a.panel:getUIByName("Button_star")
a.panelBase=a.panel:getUIByName("Panel_base")
a.listView=a.panel:getUIByName("ListView_head")
a.panelStatue=a.panel:getUIByName("Panel_statue")
a.imageStatue=a.panel:getUIByName("Image_statue")
a.red1=a.panel:getUIByName("Image_level_red")
a.red2=a.panel:getUIByName("Image_star_red")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,StatueHeadCell,95,5,1,95,5)
a.listViewAdapter:regCellSelectedCallBack(a.onCellSelected,a)
a.spriteClasses={
[TAB_INFO]=StatueInfoItem,
[TAB_LEVEL]=StatueLevelItem,
[TAB_STAR]=StatueStarItem
}
a.spriteMap={}
end
function updateRed(a)
local b=g.mainData.statueData:getReds()
for c,d in pairs(b)do
a.listViewAdapter:getCellByIndex(c):setRed(d)
end
local e=b[a.chosenId]
a.red1:setVisible(e%2==1)
a.red2:setVisible(e>=2)
end
function onCellSelected(a,b)
if not b.mute then
AudioEngine.playEffectByID(58)
end
if a.chosenId then
if a.listViewAdapter:getCellByIndex(a.chosenId)then
a.listViewAdapter:getCellByIndex(a.chosenId):setChosen(false)
end
end
a.chosenId=b.dbItem.id
a.listViewAdapter:getCellByIndex(a.chosenId):setChosen(true)
a:setIndex(a.chosenId)
a:updateRed()
end
function updateItem(a)a:setIndex(a.chosenId)end
function setIndex(a,b)
local c=g.mainData.statueData:getStatueById(b)
a:showBigIcon(c)
for d,e in pairs(a.spriteMap)do
e:setItem(c)
end
end
function showBigIcon(a,b)
local c=b.dbItem.big_pic
local d
for e,f in ipairs(c)do
if f[1]==b.level+1 then
d=f[2]
end
end
a.imageStatue:loadTexture(string.format("%sstatue/%s.png",g.resPathConst.GameImage,d))
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a.btnInfo]=5,[a.btnLevel]=5,[a.btnStar]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a.btnInfo]=function()a:onTab(TAB_INFO)end
c[a.btnLevel]=function()a:onTab(TAB_LEVEL)end
c[a.btnStar]=function()a:onTab(TAB_STAR)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.btnInfo)
end
function _initPanel(a)
a.listViewAdapter:resetData(g.mainData.statueData:getStatues())
a:onCellSelected({dbItem={id=1},mute=true})
a:updateRed()
a:onTab(TAB_INFO)
end
function onTab(a,b,c)
if a.current and a.current==b then return end
a.current=b
for d,e in pairs(a.spriteMap)do
if d~=b then
e:setVisible(false)
end
end
if not a.spriteMap[b]then
local f=g.mainData.statueData:getStatueById(a.chosenId)
local h=a.spriteClasses[b]:new(f)
a.spriteMap[b]=h
a.panelBase:addChild(h)
end
a.spriteMap[b]:setVisible(true)
end
function _creatEventTb(a)
local b={}
b.Button_exit=function()a:close()end
b["Button_union"]=function()g.moduleManager.open(g.panelNameConst.statueUnionPanel)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_exit=4
b.Button_union=2
return b
end end)
_R("game/modules/statue/StatueProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function toString()return"StatueProxy"end
function _moduleRequestMethodName(a)return g.netConst.CS_STATUE_GETINFO end
function essentialData(a)return{g.mainData.statueData}end
function levelUp(a,b,c,d)
if b:canWash()and b:canAffordLevelUp()then
g.network:sendMsg(g.netConst.CS_STATUE_LIGHT,function(a)
b:saveCurrentWashValue()
b:setData(a)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_STATUE_UPDATE)
if d then d()end
end,{b.dbItem.id,c})
elseif b:canBreak()and b:canAffordLevelUp()then
g.network:sendMsg(g.netConst.CS_STATUE_BREAK,function(a)
b:setData(a)
b:clearWashHistoryRecord()
g.mainData.statueData:calculateUnionMap()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_STATUE_UPDATE)
sendNotification(g.noteConst.NOTE_STATUE_BREAK)
if d then d()end
end,{b.dbItem.id})
elseif b.level>=b.MAX_LEVEL then
g.alertSuspend:showAlert(lang("translate_2652"))
end
end
function starUp(a,b,c,d)
if b:canStarUp()then
g.network:sendMsg(g.netConst.CS_STATUE_UPGRADE,function(a)
b:setData(a)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_STATUE_UPDATE)
if d then d()end
end,{b.dbItem.id})
end
end end)
_R("game/modules/statue/StatueStarItem",function(...) module(...,_SU"BaseUI",_PS)
FragmentItemIcon=_RS"itemIcon.FragmentItemIcon"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StatueProxy=_RM"statue.StatueProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
StatueStarAttrCell=_RM"statue.component.StatueStarAttrCell"
function ctor(a,b)
a.item=b
super.ctor(a)
a.proxy=StatueProxy:ins()
a:initPanel()
a:updateAttrs()
a:updateItem()
a:regNoter()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_statue_star")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.imageIcon=a.panel:getUIByName("Image_icon")
a.imageIconAll=a.panel:getUIByName("Image_icon_bg")
a.imageIconAll:setTouchEnabled(true)
a.labelNum=a.panel:getUIByName("Label_num")
a.labelDes=a.panel:getUIByName("Label_3_0")
a.labelGift=a.panel:getUIByName("Label_3")
a.icon=FragmentItemIcon:new()
a.imageIcon:addChild(a.icon)
a.icon:setAnchorPoint(ccp(0.5,0.5))
a.btn=a.panel:getUIByName("Button_star")
a.labelName=a.panel:getUIByName("Label_name")
a.panelStar=a.panel:getUIByName("Panel_star")
a.star=PetAdvanceStarView:new()
a.star:regUI(a.panelStar,a.panelStar:getSize().width,2,10)
a.listView_attrs=a.panel:getUIByName("ListView_attrs")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView_attrs,StatueStarAttrCell,24,15,1,450,0)
end
function updateAttrs(a)
local b=a.item.star
local c=b+1
local d=true
if c>a.item:getMaxStar()then
c=a.item:getMaxStar()
d=false
end
local e={}
for f,g in pairs(a.item:getStarAttrsByStar(c))do
table.insert(e,{f,a.item:getStarAttrsByStar(b)[f]or 0,d and g})
end
table.sort(e,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
a.listViewAdapter:resetData(e)
a:updateGift()
a.labelName:setText(a.item.dbItem.name)
a.star:setStarNum(a.item.star)
end
function updateGift(a)
local b=a.item.star
local c=b+1
if c>a.item:getMaxStar()then
a.btn:setVisible(false)
c=a.item:getMaxStar()
else
a.btn:setVisible(true)
end
local d
for e,f in ipairs(a.item.dbItem.star_gift)do
if f[1]==c then
d=f[2]
end
end
if d then
local h=g.databaseManager.herogiftReader:getRowById(d)
a.labelDes:setText(h.des)
a.labelGift:setText(h.name)
else
a.labelDes:setText("")
a.labelGift:setText("")
end
end
function updateItem(a)
local b=a.item.dbItem.fragment
if a.item.star>=a.item:getMaxStar()then
a.imageIconAll:setVisible(false)
return
else
a.imageIconAll:setVisible(true)
end
local c=a.item.dbItem.star_cost[a.item.star+1]
local d=g.mainData.bagData:getNumByTempId(b)
a.icon:setTemplateId(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)
if d<=0 then
g.util:shader(a.icon1,1,true)
else
g.util:shader(a.icon1,0,true)
end
a.labelNum:setText(d.."/"..c)
if d<c then
a.labelNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelNum:setColor(ccc3(0xce,0xba,0xad))
end
end
function setItem(a,b)
a.item=b
a:updateAttrs()
a:updateItem()
end
function dispose(a)a:unregNoter()super.dispose(a)end
_B(_M,"createInstance",239,"regNoter",1434,"unregNoter",841)
function _creatEventTb(a)
local b={}
b["Button_star"]=function()
local b=clone(a.item.attrsStar)
a.proxy:starUp(a.item,1,function()
local c=a.item.attrsStar
local d=g.attrUtil:getAttrList(c)
table.sort(d,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
g.moduleManager.open(g.panelNameConst.statueStarOKPanel,{arm=a.item,attr_before=b,attr_after=d})
a:updateAttrs()
a:updateItem()
end)
end
b["Image_icon_bg"]=function()
local b=a.item.dbItem.fragment
if b then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
end
end
return b
end
function _creatEventSoundTb(a)
local b={}
b["Button_star"]=2
b["Image_icon_bg"]=58
return b
end end)
_R("game/modules/statue/StatueStarOkPanel",function()return function(...) module(...,_SM"brochure.ext.component.BrochureAdvanceOkPanel",_PS)
local BaseUpgradeOkPanel=_RM"uiModule.BaseUpgradeOkPanel"
ArmConst=_RC"ArmConst"
ArmRedProxy=_RM"armRed.ArmRedProxy"
jinengjiesuoTX="common/jinengjiesuoTX"
getSkillValue=BaseUpgradeOkPanel.getSkillValue
getSkillDes=BaseUpgradeOkPanel.getSkillDes
playSkillAction=BaseUpgradeOkPanel.playSkillAction
_B(_M,"loadRes",2723,"removeRes",2724)
function _creatImage(a,b)
return BaseUpgradeOkPanel.createStatueBigPicIcon(a.item.dbItem,b or a.item.star)
end
function addArmatureFirst(a)
BaseUpgradeOkPanel.runDelayedFirstArmature(a,a:_creatArmture(),ccp(170,80),1.15)
end
function addArmature(a)BaseUpgradeOkPanel.runStatueSecondArmature(a)end
function parseArgs(a,b)
a.item=b["arm"]
a.id_before=b["id_before"]
a.callback=b["callback"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
end
function updateValue(a)
local b=a.item["star"]
a.star1:setStarNum(b-1)
a.star2:setStarNum(b)
local c=nil
for d,e in ipairs(a.item.dbItem.star_gift)do
if e[1]==a.item.star then
c=e[2]
end
end
if c then
a.haveGift=true
local f=g.databaseManager.herogiftReader:getRowById(c)
a.label_unlock:setText(f["name"])
a.label_des:setText(" ")
a.des=f["des"]
else
a.haveGift=false
a.panel_gift:setVisible(false)
end
BaseUpgradeOkPanel.fillAttrRows(a,function(b)
local c=a.attr_after[b]
local d=c[1]
return d,a.attr_before[d]or 0,c[2]
end,true)
end
function playEffect(a)super.playEffect(a)BaseUpgradeOkPanel.playStatueGiftEffect(a)end
function getName(a)return g.panelNameConst.statueStarOKPanel end
_B(_M,"close",2271) end end,true)
_R("game/modules/statue/StatueUnionPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StatueUnionCell=_RM"statue.component.StatueUnionCell"
function ctor(a)
super.ctor(a)
a:initLayout()
a:setOutSideClose(true)
a:initData(a)
end
function getName(a)return g.panelNameConst.statueUnionPanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_statue_union")
a:addWidget(a._panel)
a._listView=a._panel:getUIByName("ListView_union")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,150,5,1,560,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
end
function _cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("StatueUnionCell")
if b~=nil then
return b
end
b=StatueUnionCell:new()
b:setCellType("StatueUnionCell")
return b
end
_B(_M,"dispose",224)
function initData(a)
local b=g.mainData.statueData.unionMapShowAll
a._listViewAdapter:resetData(b)
end end)
_R("game/modules/statue/component/StatueAttrCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_statue_info_attrs")
a.panelAttrs=a.panel:getUIByName("Panel_attrs")
a.imgTitle=a.panel:getUIByName("Image_2_0")
a:addChild(a.panel)
end
function setData(a,b,c)
if b==nil then return end
local d=#b
local e=d*_labelHeight+_titleHeight
local f=0
for h=d,1,-1 do
local i=b[h][1]
local j=b[h][2]
f=f+1
local k=Label:create()
k:setFontSize(22)
k:setColor(ccc3(0xce,0xba,0xad))
k:setAnchorPoint(ccp(0,0))
k:setText(g.databaseManager.affixReader:getRowById(i)["display_name"]..":")
local l=Label:create()
l:setFontSize(22)
l:setColor(ccc3(0xce,0xba,0xad))
l:setAnchorPoint(ccp(0,0))
l:setText(g.databaseManager.affixReader:getShowValue(i,j))
local m=Layout:create()
m:setSize(CCSizeMake(200,30))
m:addChild(k)
l:setPositionX(140)
m:setColor(ccc3(0,0,0))
m:addChild(l)
m:setPosition(ccp(100,_labelHeight*(f-1)+5))
a.panelAttrs:addChild(m)
end
a.imgTitle:setPositionY(30*d+30)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,e))
a:setSize(CCSizeMake(a.panel:getSize().width,e))
end end)
_R("game/modules/statue/component/StatueGiftInfoCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_statue_info_gift")
a:addChild(a.panel)
a.imgTitle=a.panel:getUIByName("Image_2_0_2")
a._container=a.panel:getUIByName("Panel_gift")
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239)
function setData(a,b,c)
local d=0
local e=150
c=c or 0
local f=nil
local h=nil
for i=#b,1,-1 do
local j=b[i]
local k,l=j[1],j[2]
if c==k then
f=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
h="42cd46"
else
f=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
h="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(l)
local n=a:_creatLabelName(f,m["name"])
a._container:addChild(n)
local o=m.des or lang("heroFormation_2")
local p
if c>=k then
p=string.format("<tp=1,c=%s,fs=22,>%s@|",h,o)
else
p=string.format(lang("translate_2655"),k,h,o)
end
local q=a:_creatLabelDes(p)
a._container:addChild(q)
d=d+q:getTextHeight()+7
n:setPosition(ccp(35,d))
q:setPosition(ccp(e,d))
end
d=d+3
a.imgTitle:setPositionY(d+30)
local r=10
a:setSize(CCSize(a.panel:getSize().width,d+50+r))
end end)
_R("game/modules/statue/component/StatueHeadCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1017)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_statue_head")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:setTouchEnabled(false)
a.imageHead=a.panel:getUIByName("Image_head")
a.imageChoose=a.panel:getUIByName("Image_choose")
a.imageRed=a.panel:getUIByName("Image_head_red")
a.imageChoose:setVisible(false)
end
function setData(a,b,c)
a.index=c
a.data=b
if not a.icon then
a.icon=ImageView:create()
a.imageHead:addChild(a.icon)
end
a.icon:loadTexture(string.format("res/%s%s.png",g.resPathConst.Icon,b.dbItem.small_pic))
a.icon:setScale(2/3)
end
function setChosen(a,b)a.imageChoose:setVisible(b)end
function setRed(a,b)a.imageRed:setVisible(b>0)end
_B(_M,"dispose",224) end)
_R("game/modules/statue/component/StatueLevelAttrCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_statue_level_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.labelName=a.panel:getUIByName("Label_attrs")
a.labelNum=a.panel:getUIByName("Label_num")
a.labelAdd=a.panel:getUIByName("Label_2")
a.labelAdd:setVisible(false)
a.bar=a.panel:getUIByName("ProgressBar_attrs")
end
function dispose(a)
if a.timer then
g.timerManager:removeMsTimer(a.timer)
a.timer=nil
end
super.dispose(a)
end
function setData(a,b)
a.data=b
a.labelName:setText(g.databaseManager.affixReader:getAffixNameById(b[1]))
local c=g.databaseManager.affixReader:getShowValue(b[1],b[2])
local d=g.databaseManager.affixReader:getShowValue(b[1],b[3])
a.labelAdd:setVisible(false)
if d<0 then
a.labelNum:setText("Max")
a.bar:setPercent(100)
return
end
a.labelNum:setText(c.."/"..d)
a.bar:setPercent(b[2]*100/b[3])
local e=g.databaseManager.affixReader:getShowValue(b[1],b[4])
if b[4]>0 then
a.labelAdd:setText("+"..e)
a.labelAdd:setVisible(true)
if a.timer then
g.timerManager:removeMsTimer(a.timer)
a.timer=nil
end
a.timer=g.timerManager:addMsTimer(nil,2000,function()
g.timerManager:removeMsTimer(a.timer)
a.timer=nil
a.labelAdd:setVisible(false)
end,1)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/statue/component/StatueStarAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1017)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_statue_star_cell")
a:addChild(a.panel)
a.labelName=a.panel:getUIByName("Label_attrs")
a.labelNum1=a.panel:getUIByName("Label_attrs_now")
a.labelNum2=a.panel:getUIByName("Label_attrs_next")
end
_B(_M,"setData",6728,"dispose",224) end)
_R("game/modules/statue/component/StatueTitleInfoCell",function(...) module(...,_SU"BaseUI",_PS)
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_statue_info_title")
a:addChild(a.panel)
a.labelName=a.panel:getUIByName("Label_17")
a.labelLevel=a.panel:getUIByName("Label_level")
a.panelStar=a.panel:getUIByName("Panel_star")
a.star=PetAdvanceStarView:new()
a.star:regUI(a.panelStar,a.panelStar:getSize().width,2,10)
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
end
function setData(a,b)
a.labelName:setText(b.dbItem.name)
a.labelLevel:setText(lang("ui_181")..b.level)
a.star:setStarNum(b.star)
end
_B(_M,"createInstance",239) end)
_R("game/modules/statue/component/StatueUnionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StatueUnionIconCell=_RM"statue.component.StatueUnionIconCell"
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_statue_union_cell")
a:addChild(a._panel)
a.lblUnion=a._panel:getUIByName("Label_union")
a.listView=a._panel:getUIByName("ListView_statue")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,StatueUnionIconCell,80,5,1,80,5)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a:_update()
end
function _update(a)
local b=a._data.reader.des
b=string.gsub(b,"%[name%]",a._data.reader.des_name)
a.lblUnion:setText(b)
if a._data.flag then
a.lblUnion:setColor(ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46)))
else
a.lblUnion:setColor(ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe)))
end
local c={}
for d,e in ipairs(a._data.reader.use_ids)do
table.insert(c,g.databaseManager.statueReader:getRowById(e[1]))
end
a.listViewAdapter:resetData(c)
end end)
_R("game/modules/statue/component/StatueUnionIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1017)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_statue_union_cell_icon")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.imageHead=a.panel:getUIByName("Image_1")
end
function setData(a,b,c)
a.index=c
a.data=b
if not a.icon then
a.icon=ImageView:create()
a.imageHead:addChild(a.icon)
end
a.icon:loadTexture(string.format("res/%s%s.png",g.resPathConst.Icon,b.small_pic))
a.icon:setScale(2/3)
end
_B(_M,"dispose",224) end)
_R("game/modules/statue/component/StatueUnionInfoCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_statue_info_union")
a:addChild(a.panel)
a.imgTitle=a.panel:getUIByName("Image_2_0_2")
a._container=a.panel:getUIByName("Panel_union")
end
function setData(a,b)
local c=0
local d=150
local e=nil
local f=nil
for h=#b,1,-1 do
local i=b[h]
if i.flag then
e=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
f="42cd46"
else
e=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
f="bebebe"
end
local j=i.reader
local k=a:_creatLabelName(e,j["name"])
a._container:addChild(k)
local l=j.des
l=string.gsub(l,"%[name%]",j.des_name)
local m=l
local n
n=string.format("<tp=1,c=%s,fs=22,>%s@|",f,m)
local o=a:_creatLabelDes(n)
a._container:addChild(o)
c=c+o:getTextHeight()+7
k:setPosition(ccp(0,c))
o:setPosition(ccp(d,c))
end
c=c+3
a.imgTitle:setPositionY(c+30)
local p=10
a:setSize(CCSize(a.panel:getSize().width,c+50+p))
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
