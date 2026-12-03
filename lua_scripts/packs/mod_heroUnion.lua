local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroUnion/HeroUnionEncourageInfo",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RM"formation.FormationProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
gradeLevels=nil
expItemList=nil
function init(a,b)
a.formationProxy=FormationProxy:ins()
a.expItemList=g.databaseManager.currentConfigReader:getExpItem()
a.unlockLevel=b or 0
local c=g.databaseManager.heroUnionEncourageReader
c:heroEncourageInit()
a.gradeLevels={}
for d=1,c.maxId do
table.insert(a.gradeLevels,c:getRowById(d).openlevel)
end
a:refreshUnionData()
end
_B(_M,"quickLevelUp",7545,"onQuickLevelUp",5909,"unlockNextGrade",7185,"onUnlockNextGrade",6697,"refreshUnionData",8133,"setDirty",116,"refreshAttrs",4010,"getAttr",2775,"getCanUnlock",7616,"getPartnerHeroInfo",1369) end)
_R("game/modules/heroUnion/HeroUnionEncourageItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FormationProxy=_RM"formation.FormationProxy"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
function ctor(a,b)
super.ctor(a,b)
a:initHeroInfo()
a.panel=g.baseJsonUI:new("UI_heroEncourage_item")
a:addChild(a.panel)
a.touchPnl=a.panel:getUIByName("Panel_touch")
a.heroInfoPnl=a.panel:getUIByName("Panel_heroInfo")
a.nameLab=a.panel:getUIByName("Label_name")
a.levelLab=a.panel:getUIByName("Label_level")
a.levelProg=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_level"))
a.heroPnl=a.panel:getUIByName("Panel_hero")
g.util.addLabelStrokeHex(a.levelLab,"000000",1)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Panel_touch"]=
function()
a:onTouch()
end
return b
end
_B(_M,"createTabSound",533)
function setData(a,b,c)
a.index=c
a.data=b
local d,e
local f=g.databaseManager.heroUnionEncourageReader
local h
if a.heroUnionEncourageInfo.heroUnlockLevel<a.heroUnionEncourageInfo.unlockLevel then
h=a.heroUnionEncourageInfo.heroUnlockLevel
else
h=a.heroUnionEncourageInfo.unlockLevel
end
if h==f.maxId then
d=f:getRowById(h)
a.levelLab:setText(string.format("%d/%d",b.level,d.openlevel))
a.levelProg:setPercent(b.level/d.openlevel*100)
else
e=f:getRowById(h+1)
a.levelLab:setText(string.format("%d/%d",b.level,e.openlevel))
a.levelProg:setPercent(b.level/e.openlevel*100)
end
a.nameLab:setText(b.record.name)
a:addArmature(b)
end
function onTouch(a)
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{a.data["hid"],0,nil,nil,a.index})
end
function addArmature(a,b)
local c={type=g.modelConst.MT_NPC,motion_id=b:getMotionId(),npcData={},is_scale=b.record.is_scale}
a.armature=g.actionDisplayManager:getActionSprite(c)
a.heroPnl:addNode(a.armature,1)
end
_B(_M,"clearData",3918,"dispose",2951,"initHeroInfo",963) end)
_R("game/modules/heroUnion/HeroUnionEncouragePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"
HeroUnionEncourageItem=_RM"heroUnion.HeroUnionEncourageItem"
UIEffectUtil=_RU"UIEffectUtil"
FormationProxy=_RM"formation.FormationProxy"
ARM_PATH="common/"
FRAME_FLASH_ARM="yaoqinahanTX_jiesuo"
_B(_M,"ctor",4314,"initPanel",4602,"initComp",8284)
function setDataToUI(a)
a:refreshUnionList()
local b,c
local d=g.databaseManager.heroUnionEncourageReader
local e=a.heroUnionEncourageInfo.trueUnlockLevel
local f=a.heroUnionEncourageInfo.heroUnlockLevel
local h=a.heroUnionEncourageInfo.unlockLevel
local i=g.mainData.userdata.union_open_num
if e==0 then
b=nil
c=d:getRowById(e+1)
elseif e==d.maxId then
b=d:getRowById(e)
c=nil
else
b=d:getRowById(e)
c=d:getRowById(e+1)
end
local j
if h==0 then
a.unlockLevel:setText(lang("translate_1039"))
else
a.unlockLevel:setText(string.format(lang("translate_1040"),d:getRowById(h).openlevel))
end
if b then
a.leftTitle:setText(string.format(lang("translate_1041"),i,b.openlevel))
for k=1,5 do
j=b.property[k]
if b.property[k]then
a.attrs[k]:setText(g.databaseManager.affixReader:getName(j[1]).."+"..g.databaseManager.affixReader:getShowValue(j[1],j[2]))
else
a.attrs[k]:setText("")
end
end
else
a.leftTitle:setText(lang("translate_1042"))
for l=1,5 do
a.attrs[l]:setText("")
end
end
if c then
a.rightTitle:setText(string.format(lang("translate_1041"),i,c.openlevel))
for m=1,5 do
j=c.property[m]
if c.property[m]then
a.nextAttrs[m]:setText(g.databaseManager.affixReader:getName(j[1]).."+"..g.databaseManager.affixReader:getShowValue(j[1],j[2]))
else
a.nextAttrs[m]:setText("")
end
end
if e<h then
a.unlockImg:setVisible(false)
else
a.unlockImg:setVisible(true)
end
else
a.rightTitle:setText(lang("translate_1043"))
for n=1,5 do
a.nextAttrs[n]:setText("")
end
a.unlockImg:setVisible(false)
end
if#a.heroUnionEncourageInfo.unionDatas~=i then
a.quickUpgradePnl:setVisible(true)
a.unlockPnl:setVisible(false)
g.util:shader(a.quickUpgradeBtn,1,true)
a.quickUpgradeBtn:setTouchEnabled(false)
elseif f<=h then
a.quickUpgradePnl:setVisible(true)
a.unlockPnl:setVisible(false)
if c then
g.util:shader(a.quickUpgradeBtn,0,true)
a.quickUpgradeBtn:setTouchEnabled(true)
else
g.util:shader(a.quickUpgradeBtn,1,true)
a.quickUpgradeBtn:setTouchEnabled(false)
end
else
a.tmpCost=c.consume
local o,p=c.consume[1][3],g.mainData.userdata.gold
a.goldLab:setText(string.format("%s/%s",o,p))
if p>=o then
a.goldLab:setColor(ccc3(0xFF,0xF8,0xD0))
else
a.goldLab:setColor(ccc3(0xFF,0x1E,0x1E))
end
o,p=c.consume[2][3],g.mainData.bagData:getNumByTempId(10010)
a.jinjieLab:setText(string.format("%s/%s",o,p))
if p>=o then
a.jinjieLab:setColor(ccc3(0xFF,0xF8,0xD0))
else
a.jinjieLab:setColor(ccc3(0xFF,0x1E,0x1E))
end
a.quickUpgradePnl:setVisible(false)
a.unlockPnl:setVisible(true)
end
end
_B(_M,"createTabEvent",7946,"createTabSound",5608,"getName",430,"clear",3595,"refreshUnionList",2195,"onUnlockGrade",3428,"regNote",6183,"removeNote",5259,"loadRes",1882,"removeRes",1884,"initItem",7494,"onTouchExpSlot",4017,"onBagChange",7970,"initHeroInfo",963) end)
_R("game/modules/heroUnion/HeroUnionView",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RM"formation.FormationProxy"
HeroSlot=_RM"heroUnion.component.HeroSlot"
HeroUnionItem=_RM"heroUnion.component.HeroUnionItem"
HeroUnionTitleItem=_RM"heroUnion.component.HeroUnionTitleItem"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
formationScene=nil
currentPosition=nil
isAttrMode=nil
cellHeight=180
titleCellHeight=40
_B(_M,"ctor",2909,"regNote",6182,"removeNote",5258,"sendPartnerOn",2683,"onPartnerOnOK",5008,"initLayout",8065,"cellCreater",4527)
function _creatHeroUnionItem(a)return HeroUnionItem:new()end
function onTouchAutoDown(a)a.proxy:sendSetPartnersDown()end
_B(_M,"createEventTable",5563,"createTabSound",3093,"onTouchButtonUnion",5024,"onTouchPos",8124)
function onOpenPartnerOk(a,b)
g.mainData.heroFormationData.rpNode_partner:clearState()
g.alertSuspend:showAlert(lang("heroUnion_11"))
local c=a[string.format("slot_%s",b)]
c:openSlot()
AudioEngine.playEffectByID(428)
end
_B(_M,"initHeroSlot",4638,"_creatSlot",6122)
function _creatHeroSlot(a)return HeroSlot:new()end
function updateListView(a)a.listView:resetData(a:getList())end
_B(_M,"getHeroInfo",1368,"getPartnerHeroInfo",1369,"getList",7289,"updateUnion",185,"updateHero",2975,"addHero",4884)
function update(a)a:updateListView()a:updateHero()end
_B(_M,"refreshEncourageRedP",2743,"dispose",2072) end)
_R("game/modules/heroUnion/component/HeroIcon",function(...) module(...,seeall("game.struct.heroIcon.BaseHeroIcon"),_PS)
_B(_M,"init",225)
function addLabelHave(a)
a.labelHave=Label:create()
a.labelHave:setFontSize(15)
a.labelHave:setColor(ccc3(0x52,0xf9,0x1e))
a.labelHave:setAnchorPoint(CCPoint(0,0))
a.labelHave:setPosition(ccp(5,55))
a:addChild(a.labelHave)
a.labelHave:setText(lang("heroUnion_1"))
a.labelHave:setVisible(false)
end
function setHtid(a,b,c)super.setHtid(a,b,c)a:addEvent()end
function addEvent(a)
local b=a.record["hero_fragment"]
local function c(c,d)
if d==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(58)
if(a.record["is_show"]==0)then
g.alertSuspend:showAlert(lang("heroUnion_2"))
return
end
if(b)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
else
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=a.record["id"]})
end
end
end
a:setTouchEnabled(true)
a:addTouchEventListener(c)
end end)
_R("game/modules/heroUnion/component/HeroSlot",function(...) module(...,seeall("lib.Class"),_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroSlotLock=_RM"heroUnion.component.HeroSlotLock"
FormationProxy=_RM"formation.FormationProxy"
UIEffectUtil=_RU"UIEffectUtil"
HeroSlotView=_RM"heroUnion.component.HeroSlotView"
_ui=nil
_icon=nil
_index=nil
function ctor(a,...)
super.ctor(a,...)
g.assetManager:loadRes("common/anjinwupinkuangTX_down")
g.assetManager:loadRes("common/anjinwupinkuangTX_up")
g.assetManager:loadRes("common/touxiangkuangTX_mohua")
g.assetManager:loadRes("common/touxiangkuangTX_caijin")
g.assetManager:loadRes("common/touxiangkuangTX_panjin")
g.assetManager:loadRes("common/touxiangkuangTX_liujin")
g.assetManager:loadRes("common/touxiangkuangTX_xuanjin")
g.assetManager:loadRes("common/touxiangkuangTX_xuanjin_liuguang")
a.proxy=a.FormationProxy:ins()
a:initSlotView()
end
function dispose(a,...)
g.assetManager:removeRes("common/anjinwupinkuangTX_down")
g.assetManager:removeRes("common/anjinwupinkuangTX_up")
g.assetManager:removeRes("common/touxiangkuangTX_mohua")
g.assetManager:removeRes("common/touxiangkuangTX_caijin")
g.assetManager:removeRes("common/touxiangkuangTX_panjin")
g.assetManager:removeRes("common/touxiangkuangTX_liujin")
g.assetManager:removeRes("common/touxiangkuangTX_xuanjin")
g.assetManager:removeRes("common/touxiangkuangTX_xuanjin_liuguang")
super.dispose(a,...)
end
function initSlotView(a)
a.heroSlotView=a.HeroSlotView:new()
a:regUi(a.heroSlotView.image_slot)
end
function regTouchCallback(a,b)a.heroSlotView.callback=b end
function _addLock(a)
a.lock=a.HeroSlotLock:new()
a.lock:banTouch()
a.lock:setOpenLevel(a.openLevel)
a._ui:addChild(a.lock)
end
function _addIconPlus(a)
local b=a:_creatIconPlus()
a.image_plus=b
a._ui:addChild(b)
UIEffectUtil:playFadeOutAndFadeIn(b,1.5,1.5)
end
_B(_M,"_creatIconPlus",4493)
function setIndex(a,b)
a.index=b
a.openLevel=g.mainData.userdata.hero_partner_map[b]
if(a:isOpen()==false)then
a:_addLock()
a.heroSlotView:showGold(b)
else
a:_addIconPlus()
a.heroSlotView:hideGold()
end
a.heroSlotView:checkRedpoint(b)
end
function isOpen(a)
local b=g.mainData.userdata.hero_partner_gold[a.index]
if(b==nil)then
return g.mainData.userdata.level>=a.openLevel
else
return(g.mainData.userdata.level>=a.openLevel)and(g.mainData.heroFormationData.partner[a.index]or false)
end
end
_B(_M,"regUi",569)
function _createIcon(a,b)
local c=a.BaseHeroIcon:new()
c:setHeroInfo(b)
return c
end
function addHero(a,b)
a:removeHero()
a._icon=a:_createIcon(b)
a._ui:addChild(a._icon)
if b:isIronGoldMax()then
local c=a._ui:getSize()
a.texiao2=UIEffectUtil:playArmature("touxiangkuangTX_xuanjin",nil,ccp(0,0),0,a._icon.iconTop,-10,nil,nil,0.83)
a.texiao1=UIEffectUtil:playArmature("touxiangkuangTX_xuanjin_liuguang",nil,ccp(c.width/2,c.height/2),0,a._ui,20,nil,nil,0.75)
elseif b:isGildGoldMax()then
local d=a._ui:getSize()
a.texiao2=UIEffectUtil:playArmature("touxiangkuangTX_liujin",nil,ccp(d.width/2,d.height/2),0,a._ui,10,nil,nil,0.85)
elseif b:isTrayGoldMax()then
local e=a._ui:getSize()
a.texiao2=UIEffectUtil:playArmature("touxiangkuangTX_panjin",nil,ccp(e.width/2,e.height/2),0,a._ui,10,nil,nil,0.85)
elseif b:isColorGoldMax()then
local f=a._ui:getSize()
a.texiao2=UIEffectUtil:playArmature("touxiangkuangTX_caijin",nil,ccp(f.width/2,f.height/2),0,a._ui,10,nil,nil,0.85)
elseif b:isPurpleGoldMax()then
local g=a._ui:getSize()
a.texiao2=UIEffectUtil:playArmature("touxiangkuangTX_mohua",nil,ccp(g.width/2,g.height/2),0,a._ui,10,nil,nil)
elseif b:isDarkGoldMax()then
local h=a._ui:getSize()
a.texiao1=UIEffectUtil:playArmature("anjinwupinkuangTX_down",nil,ccp(h.width/2,h.height/2),0,a._ui,-10,nil,nil,0.85)
a.texiao2=UIEffectUtil:playArmature("anjinwupinkuangTX_up",nil,ccp(h.width/2,h.height/2),0,a._ui,10,nil,nil,0.8)
end
end
function removeHero(a)
if a.texiao1 then
a.texiao1:removeFromParentAndCleanup(true)
a.texiao1=nil
end
if a.texiao2 then
a.texiao2:removeFromParentAndCleanup(true)
a.texiao2=nil
end
if(a._icon)then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
end
function openSlot(a)
if(a.image_plus)then
a.image_plus:removeFromParentAndCleanup(true)
a.image_plus=nil
end
if(a.lock)then
a.lock:removeFromParentAndCleanup(true)
a.lock=nil
end
a:setIndex(a.index)
end end)
_R("game/modules/heroUnion/component/HeroSlotLock",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)
super.ctor(a,b)
local c=g.baseJsonUI:new("UI_heroFormation_unionLock")
a.panel=c
a:addChild(c)
a.label_des=c:getUIByName("Label_level")
end
function setOpenLevel(a,b)a.label_des:setText(string.format(lang("heroUnion_3"),b))end
function banTouch(a)a.panel:getUIByName("Panel_2"):setTouchEnabled(false)end
_B(_M,"createInstance",239) end)
_R("game/modules/heroUnion/component/HeroSlotView",function(...) module(...,seeall("lib.Class"),_PS)
FormationUtil=_RM"heroFormation.FormationUtil"
ui=nil
image_slot=nil
callback=nil
_B(_M,"ctor",152)
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_union_slot")
a.image_slot=a.ui:getUIByName("Image_slot")
a.image_goldItem=a.ui:getUIByName("Image_goldItem")
a.label_gold=a.ui:getUIByName("Label_gold")
a.image_slot_red=a.ui:getUIByName("Image_slot_red")
g.util.addLabelStrokeHex(a.label_gold,"000000")
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
a.image_goldItem:setVisible(false)
a.label_gold:setVisible(false)
a.image_slot_red:setVisible(false)
end
function createEventTable(a)
local b={}
b["Image_slot"]=function()a:onTouchPos()end
return b
end
function createTabSound(a)
local b={}
b["Image_slot"]=64
return b
end
function onTouchPos(a)
if(a.callback)then
a.callback()
end
end
function showGold(a,b)
local c=g.mainData.userdata.hero_partner_gold[b]
if(c)then
a.image_goldItem:setVisible(true)
a.label_gold:setVisible(true)
a.label_gold:setText(c)
end
end
function hideGold(a)a.image_goldItem:setVisible(false)a.label_gold:setVisible(false)end
function checkRedpoint(a,b)
local c=FormationUtil:isCanOpenUnionByIndex(b)
a.image_slot_red:setVisible(c)
end end)
_R("game/modules/heroUnion/component/HeroUnionItem",function(...) module(...,_SU"BaseListViewCell",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
HeroIcon=_RM"heroUnion.component.HeroIcon"
AttrConst=_RC"AttrConst"
HeroUtil=_RM"hero.HeroUtil"
icon_list=nil
_B(_M,"ctor",152,"initLayout",7593,"showPanelAttr",5116,"setAttrs",7484,"setId",6623,"getAttrList",6296,"setData",5179,"initAddAttrs",4238,"_createIcon",3516,"_createConditionIcon",5412,"addIconEvnet",6698,"addHero",7837,"updateUnion",7274,"setState",6932,"clearIcon",2344,"dispose",141) end)
_R("game/modules/heroUnion/component/HeroUnionTitleItem",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_heroFormation_unionTitle")
a:addChild(a._panel)
a._label=a._panel:getUIByName("Label_name")
g.util.addLabelStrokeHex(a._label,"421f1b",1)
end
_B(_M,"setData",1849,"updateCell",2425) end)
