local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/ploy/PloyBookPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PloyBookCell=_RM"ploy.component.PloyBookCell"
PloyProxy=_RM"ploy.PloyProxy"
PAGE_OF_QUALITY={[4]=1,[5]=2,[6]=3}
QUALITY_OF_PAGE={[1]=4,[2]=5,[3]=6}
_B(_M,"getName",461,"dispose",3430,"regNoter",3463,"unregNoter",2384,"ctor",5775,"_initLayout",7064,"createTabEvent",5894,"createTabSound",4376,"_initListView",3783,"_initButtons",7562)
function onPage(a,b)a.page=b a:update()end
_B(_M,"update",6598) end)
_R("game/modules/ploy/PloyDetailAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
PloyAttrViewSkillCell=_RM"ploy.component.PloyAttrViewSkillCell"
PloyAttrViewAttrTitle=_RM"ploy.component.PloyAttrViewAttrTitle"
PloyAttrViewSkillTitle=_RM"ploy.component.PloyAttrViewSkillTitle"
PloyAttrViewAttrCell=_RM"ploy.component.PloyAttrViewAttrCell"
_B(_M,"ctor",3529)
function getName(a)return g.panelNameConst.ployDetailAttrPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_book_allAtt")
a.panel:setTouchEnabled(false)
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_show")
end
function initData(a)
local b=PloyAttrViewAttrTitle:new()
a.listView:pushBackCustomItem(b)
local c=g.mainData.ployData.attrMapShow
for d=1,#c,2 do
local e=PloyAttrViewAttrCell:new()
e:setData({c[d],c[d+1]})
a.listView:pushBackCustomItem(e)
end
local f=PloyAttrViewSkillTitle:new()
a.listView:pushBackCustomItem(f)
local h=g.mainData.ployData.ployItemMap
for i,j in ipairs(h)do
if j.isActivate then
local k=PloyAttrViewSkillCell:new()
k:setData(j)
a.listView:pushBackCustomItem(k)
end
end
end
_B(_M,"dispose",224) end)
_R("game/modules/ploy/PloyDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
PloyProxy=_RM"ploy.PloyProxy"
PloyInfoUIAdapter=_RM"ploy.component.PloyInfoUIAdapter"
PloyIconEffect=_RM"ploy.component.PloyIconEffect"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
TabButtonList=_RU"TabButtonList"
FormationUtil=_RM"heroFormation.FormationUtil"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
TYPE_DEFAULT=0
TYPE_FORMATION=1
TYPE_PREVIEW=2
PAGE_INFO=1
currentAdapterClass=nil
adapterInsMap=nil
adapterMap={}
adapterMap[PAGE_INFO]=PloyInfoUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
_B(_M,"clear",7345,"ctor",6791,"dataReady",4154,"addSpine",8014,"addEffect",5724,"addResourceUI",4650,"addNoter",3464,"removeNoter",2380,"loadRes",2922,"removeRes",2924,"initLayout",8223,"createTabSound",6067,"createEventTable",6757,"onButtonGet",4495,"onButtonCompose",2908,"onButtonProgress",1721,"onButtonChange",7183,"onButtonTakeOff",2738,"setItem",1552,"update",8429,"updateChangeRedPoint",1214,"update_name",2,"_addPloyBg",5798)
function setPage(a)a:showUIAdapter(a.page)end
_B(_M,"initTabButtons",8003,"_tabBtnsHandler",1503,"setTabBtnListVisible",6433,"showUIAdapter",5126,"getUIAdapter",5974,"bagUpdate",1565,"updateRedPoint",4359,"closeHandler",1210,"initQueue",4117,"leftHandler",4070,"rightHandler",4069,"touchChangePloy",6637,"updatePloyAdvanceView",191,"getName",462) end)
_R("game/modules/ploy/PloyItem",function(...) module(...,seeall("lib.Class"),_PS)
progress_level=nil
attrMap=nil
attr_show_map=nil
isActivate=nil
formationPos=nil
_B(_M,"ctor",3426)
function setDbItem(a,b)a.dbItem=b a:initSkill()end
_B(_M,"initSkill",4151,"getCurrentSkill",4361,"getSkillDes",5381,"getLastSkillDes",5453,"getNextSkills",4640,"getUnlockSkillCurrentLevel",2816,"setLevel",1247,"getMaxLevel",536,"getNextLevel",2577,"getAttrAdd",5454,"getAttrAddCurrent",4699,"getNextCost",2972,"isProgressLimit",878,"_calculateAttr",7473,"bindFormationPos",2994,"unbindFormationPos",2737) end)
_R("game/modules/ploy/PloyMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PloySlotCell=_RM"ploy.component.PloySlotCell"
BeautyAttrCell=_RM"beauty.component.BeautyAttrCell"
PloyProxy=_RM"ploy.PloyProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
FormationUtil=_RM"heroFormation.FormationUtil"
PloyIconEffect=_RM"ploy.component.PloyIconEffect"
PloyDetailInfoCell=_RM"ploy.component.PloyDetailInfoCell"
PloyAttrDetailCell=_RM"ploy.component.PloyAttrDetailCell"
PloyInfoItemSkill=_RM"ploy.component.PloyInfoItemSkill"
function getName(a)return g.panelNameConst.ployMainPanel end
_B(_M,"dispose",2519)
function loadRes(a)
g.assetManager:loadRes("common/jm_effect_fazhen")
g.assetManager:loadRes("common/jm_effect_down")
g.assetManager:loadRes("common/jm_effect_up")
g.assetManager:loadRes("MagicEffect/ploy_fanshu_effect")
g.assetManager:loadRes("common/ploy_fanshu")
end
function removeRes(a)
g.assetManager:removeRes("common/jm_effect_fazhen")
g.assetManager:removeRes("common/jm_effect_down")
g.assetManager:removeRes("common/jm_effect_up")
g.assetManager:removeRes("MagicEffect/ploy_fanshu_effect")
g.assetManager:removeRes("common/ploy_fanshu")
end
function regNoter(a)
regNotification(g.noteConst.NOTE_PLOY_UPDATE,a.update,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.update,a)
regNotification(g.noteConst.NOTE_PLOY_SLOT_SELECTED,a.select_item,a)
regNotification(g.noteConst.NOTE_PLOY_FORMATION,a.update_formation,a)
end
function unregNoter(a)
removeNotification(g.noteConst.NOTE_PLOY_UPDATE,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_PLOY_SLOT_SELECTED,a)
removeNotification(g.noteConst.NOTE_PLOY_FORMATION,a)
end
function ctor(a,b,c)
super.ctor(a)
a.proxy=a.PloyProxy:ins()
a.index=c or 1
a.proxy:checkDataAvialable(function()
a:loadRes()
a:_initLayout()
a:regNoter()
a:update()
a:updatePloyBig()
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_main")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_bgRight")
a.listViewSlot=a.panel:getUIByName("ListView_slot_show")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listViewSlot,a.PloySlotCell,128,15,1,128,0)
a.panelIcon=a.panel:getUIByName("Panel_ploy_icon")
a.imageAdd=a.panel:getUIByName("Image_add")
a.labelDes=a.panel:getUIByName("Label_equipDes")
a.labelName=a.panel:getUIByName("Label_name")
a.imgRed=a.panel:getUIByName("Image_fragment_red")
a.imgNotUnLock=a.panel:getUIByName("Image_notLock")
a.lbUnlockDes=a.panel:getUIByName("Label_unlockDes")
a.btExit=a.panel:getUIByName("Button_exit")
a.btExplain=a.panel:getUIByName("Button_explain")
a.btFragment=a.panel:getUIByName("Button_fragment")
a.panelEffect=a.panel:getUIByName("Panel_effect")
a.panelEffectDown=a.panel:getUIByName("Panel_effect_down")
a.panelEffectUp=a.panel:getUIByName("Panel_effect_up")
a.bigIcon=a.PloyIconEffect:new()
a.bigIcon:setAnchorPoint(ccp(0.5,0.5))
a.bigIcon:setPosition(ccp(127,174))
a.panelIcon:addChild(a.bigIcon)
a.bigIcon.panel:setTouchEnabled(false)
a.spines={}
a.effects={}
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function select_item(a,b)
if a.index~=b.data then
if a.index and b.data then
a:playBook(a.index<b.data)
end
a:fadePloyBig(function()
a.index=b.data
a:update()
a:fadeInPloyBig(function()
a:updatePloyBig()
end)
end)
end
end
function update_formation(a)
a:setCanTouch(false)
a:fadePloyBig(function()
a:fadeInPloyBig(function()
a:updatePloyBig()
end)
end)
end
function fadePloyBig(a,b)
a.id=g.mainData.ployData.slots[a.index]
if true or a.id and a.id>0 then
a.item=g.mainData.ployData.ployItemMap[a.id]
if next(a.spines)then
if next(a.spines)then
for c,d in ipairs(a.spines)do
d:playAnimation("LIHUI_XIAOSHI",false)
if c==1 then
a:setCanTouch(false)
d:addEventListener(g.spineEventConst.END_EVENT,function(c)
a:setCanTouch(true)
for d,e in ipairs(a.spines)do
e:removeFromParentAndCleanup(true)
end
a.spines={}
a.effects={}
b()
end)
end
end
for e,f in pairs(a.effects)do
f:removeFromParentAndCleanup(true)
end
a.effects={}
else
b()
end
else
if a.effect then
a.effect:setVisible(false)
a.effectDown:setVisible(false)
a.effectUp:setVisible(false)
end
a:fadeOut(a.bigIcon,20,function()
g.uiEffectUtil:delayDoCallback(a.bigIcon,1,function()
b()
end)
end)
end
else
b()
end
end
function fadeInPloyBig(a,b)
a.id=g.mainData.ployData.slots[a.index]
if a.id and a.id>0 then
a.item=g.mainData.ployData.ployItemMap[a.id]
if next(a.item.dbItem.spine)then
a:addSpine(0,function()
b()
end)
else
a.item=g.mainData.ployData.ployItemMap[a.id]
a.bigIcon:setItem(a.item,true)
a:fadeIn(a.bigIcon,20,function()
g.uiEffectUtil:delayDoCallback(a.bigIcon,1,function()
b()
end)
end)
end
else
b()
end
end
function fadeOut(a,b,c,d)
FrameRate=60
b:setScale(1)
local e=CCArray:create()
e:addObject(CCSpawn:createWithTwoActions(CCFadeOut:create(c/FrameRate),CCScaleTo:create(c/FrameRate,0.5)))
e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))
end
function fadeIn(a,b,c,d)
FrameRate=60
b:setScale(0.5)
b:setVisible(true)
local e=CCArray:create()
e:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(c/FrameRate),CCScaleTo:create(c/FrameRate,1)))
e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))
end
function updatePloyBig(a)
a.id=g.mainData.ployData.slots[a.index]
if a.id==nil then
a.bigIcon:setVisible(false)
if a.effect then
a.effect:setVisible(false)
a.effectDown:setVisible(false)
a.effectUp:setVisible(false)
end
elseif a.id==0 then
a.bigIcon:setVisible(false)
if a.effect then
a.effect:setVisible(false)
a.effectDown:setVisible(false)
a.effectUp:setVisible(false)
end
else
a.item=g.mainData.ployData.ployItemMap[a.id]
if not next(a.item.dbItem.spine)then
a.bigIcon:setItem(a.item,true)
a.bigIcon:setVisible(true)
a.bigIcon:setOpacity(255)
a.bigIcon:setScale(1)
if not a.effect then
a.effect=UIEffectUtil:playArmature("jm_effect_fazhen",nil,ccp(220,155),1,a.panelEffect)
a.effectDown=UIEffectUtil:playArmature("jm_effect_down",nil,ccp(220,65),1,a.panelEffectDown)
a.effectUp=UIEffectUtil:playArmature("jm_effect_up",nil,ccp(220,65),1,a.panelEffectUp)
end
a.effect:setVisible(true)
a.effectDown:setVisible(true)
a.effectUp:setVisible(true)
else
a.bigIcon:setVisible(false)
if#a.spines<=0 then
a:addSpine(1)
else
for b,c in ipairs(a.spines)do
c:playAnimation("LIHUI")
end
end
for d,e in pairs(a.item.dbItem.spine)do
end
end
end
end
function addSpine(a,b,c)
b=b or 0
local d=ccp(215,-77)
local e=a.item.dbItem.spine
for f,h in ipairs(e)do
local i=h[1]
local j=h[2]
local k=g.databaseManager.spineReader:getRowById(i)
local l=string.format("%slihui/%s.json",g.resPathConst.SpineRes,k.json)
local m=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,k.atlas)
local n=g.spineSpriteManager:_getSpineSprite(l,m,1)
a.spines[f]=n
n:setPosition(d)
n:setZOrder(j)
a.panelEffect:addChild(n)
local o=b==1 and"LIHUI"or"LIHUI_CHUXIAN"
n:playAnimation(o,b==1)
if b==0 and f==1 then
a:setCanTouch(false)
n:addEventListener(g.spineEventConst.END_EVENT,function(b)
a:setCanTouch(true)
for d,e in ipairs(a.spines)do
e:removeFromParentAndCleanup(true)
end
for f,g in ipairs(a.effects)do
g:removeFromParentAndCleanup(true)
end
a.spines={}
a.effects={}
if c then c()end
end)
end
end
local p=a.item.dbItem.lh_effect
for q,r in ipairs(p)do
local s=a:addEffect(r[1],a.panelEffect,1,b)
s:setPosition(d)
s:setZOrder(r[2])
a.effects[q]=s
end
end
function playBook(a,b)
UIEffectUtil:playArmatureOnce("ploy_fanshu_effect","ploy_fanshu_effect",ccp(220,-70),0,a.panelEffect,10)
UIEffectUtil:playArmatureOnce("ploy_fanshu",b and"fan"or"dao",ccp(314,-180),0,a.panelEffect,-10)
end
_B(_M,"addEffect",5724)
function updateSlot(a)
local b=g.databaseManager.ploySlotReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f={selectId=a.index,index=e}
table.insert(c,f)
end
a.listViewAdapter:resetData(c)
end
function setCanTouch(a,b)
a.panelIcon:setTouchEnabled(b)
a.btExit:setTouchEnabled(b)
a.btExplain:setTouchEnabled(b)
a.btFragment:setTouchEnabled(b)
for c,d in pairs(a.listViewAdapter:getShowAllCell())do
d:setCanTouch(b)
end
end
function createTabEvent(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,151)end
b["Image_add"]=function()a:levelUp()end
b["Panel_ploy_icon"]=function()a:onAddPloy()end
b["Button_fragment"]=function()g.moduleManager.open(g.panelNameConst.ployBookPanel)end
return b
end
function onAddPloy(a)
local b=g.mainData.ployData.slots[a.index]
local c=g.mainData.ployData.ployItemMap[b]
if(c)then
g.moduleManager.open(g.panelNameConst.ployDetailPanel,{item=c,["type"]=1})
else
local d,e=a.FormationUtil:getToFitPloy(a.currentPosition)
local f={}
f["formationPos"]=a.index
f["pos"]=index
f["bagItems"]=d
f["heroItems"]=e
g.moduleManager.open(g.panelNameConst.ploySelectPanel,f)
end
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_ploy_icon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fragment"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"openBeautyToken",3722,"speak",3600)
function update(a)
a.id=g.mainData.ployData.slots[a.index]
slotRecord=g.databaseManager.ploySlotReader:getRowById(a.index)
if a.id==nil then
a.labelDes:setText(string.format(lang("translate_4401"),slotRecord.turn<10 and lang("number_"..slotRecord.turn)or slotRecord.turn))
a.labelName:setText("")
a.imageAdd:setVisible(false)
a.panelIcon:setVisible(false)
a.item=nil
a.imgNotUnLock:setVisible(true)
a.lbUnlockDes:setText(slotRecord.desc)
elseif a.id==0 then
a.labelName:setText("")
a.imageAdd:setVisible(true)
a.panelIcon:setVisible(true)
a.labelDes:setText(string.format(lang("translate_4401"),slotRecord.turn<10 and lang("number_"..slotRecord.turn)or slotRecord.turn))
a.item=nil
a.imgNotUnLock:setVisible(false)
else
a.item=g.mainData.ployData.ployItemMap[a.id]
a.labelName:setText(a.item.dbItem.name)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))
a.labelName:setColor(b)
a.imageAdd:setVisible(false)
a.panelIcon:setVisible(true)
a.labelDes:setText(string.format(lang("translate_4401"),slotRecord.turn<10 and lang("number_"..slotRecord.turn)or slotRecord.turn))
a.imgNotUnLock:setVisible(false)
end
a.listView:removeAllItems()
if a.item then
a.ployDetailInfo=a.PloyDetailInfoCell:new()
a.ployDetailInfo:setItem(a.item)
a.listView:pushBackCustomItem(a.ployDetailInfo)
a.item_attr=a.PloyAttrDetailCell:new()
a.item_attr:setData(a.item.attrMapShow)
a.listView:pushBackCustomItem(a.item_attr)
a.item_skill=a.PloyInfoItemSkill:new()
a.item_skill:setItem(a.item)
a.listView:pushBackCustomItem(a.item_skill)
end
a:updateRed()
a:updateSlot()
end
function updateRed(a)
for b,c in pairs(g.mainData.ployData.ployItemMap)do
local d=a.proxy:isPloyCanProgressUp(b)
local e=a.proxy:isPloyCanCompose(b)
if d or e then
a.imgRed:setVisible(true)
return
end
end
a.imgRed:setVisible(false)
end end)
_R("game/modules/ploy/PloyProgressOkPanel",function(...) module(...,_SM"uiModule.BaseUpgradeOkPanel",_PS)
PloyIconEffect=_RM"ploy.component.PloyIconEffect"
function addSpine(a,b)
local c=ccp(115,-77)
if next(a.item.dbItem.spine)then
b.panel:getUIByName("Image_icon"):setVisible(false)
else
return
end
for d,e in ipairs(a.item.dbItem.spine)do
local f=g.databaseManager.spineReader:getRowById(e[1])
local h=string.format("%slihui/%s.json",g.resPathConst.SpineRes,f.json)
local i=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,f.atlas)
local j=g.spineSpriteManager:_getSpineSprite(h,i,1)
j:setPosition(c)
j:setZOrder(e[2])
b:addChild(j)
j:playAnimation("LIHUI")
end
for k,l in ipairs(a.item.dbItem.lh_effect)do
local m=a:addEffect(l[1],b,1,1)
m:setPosition(c)
m:setZOrder(l[2])
end
end
function addEffect(a,b,c,d,e)
local f=g.actionDisplayManager:getActionSprite({
type=g.modelConst.MT_NORMALEFFECT,
motion_id=b,
path="MagicEffect/",
})
c:addNode(f,d)
f:playArmatureWithIndex(e)
return f
end
function initLayout(a)
a:_initCommonProgressWidgets("UI_heroDetail_progressItem")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName2,"000000")
end
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=a.item["progress_level"]
a.labelName1:setText((e-1)..lang("arm_26"))
a.labelName2:setText(e..lang("arm_26"))
local f=a.item:getUnlockSkillCurrentLevel(e)
if f then
a.haveGift=true
local h=g.databaseManager.skillReader:getRowById(f)
a.label_unlock:setText(h["name"])
a.label_des:setText(" ")
a.des=a:getSkillDes(h,1)
else
a.panel_gift:setVisible(false)
end
local i=a.item:getAttrAddCurrent()
a:fillAttrRows(function(b)
local c=a.item.attrMapShow[b]
if c then
return c[1],c[2]-i[c[1]],c[2]
end
return nil
end,false)
end
function addArmatureFirst(a)
local b=a:_creatArmture()
b:setAnchorPoint(ccp(0.5,0.5))
b.lbSkill:setText(a.item:getLastSkillDes())
runDelayedFirstArmature(a,b,ccp(40+127,-20+174),nil,ccp(40+127,-20+174))
end
function addArmature(a)
local b=a:_creatImage()
b:setPosition(ccp(40+127,-220+174))
b:setAnchorPoint(ccp(0.5,0.5))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=CCArray:create()
c:addObject(CCDelayTime:create(62/60))
c:addObject(CCCallFunc:create(function()
b:setVisible(true)
b:setScale(0.9)
end))
c:addObject(CCScaleTo:create(3/60,1))
c:addObject(CCSpawn:createWithTwoActions(CCScaleTo:create(43/60,1.3),CCMoveBy:create(43/60,ccp(-40,0))))
c:addObject(CCSpawn:createWithTwoActions(CCScaleTo:create(4/60,0.9),CCMoveBy:create(4/60,ccp(40,0))))
c:addObject(CCCallFunc:create(function()
b:setVisible(false)
a.armature.lbSkill:setText(a.item:getSkillDes())
a.armature:setVisible(true)
end))
b:runAction(CCSequence:create(c))
end
function _creatImage(a)
local b=PloyIconEffect:new()
b:setItem(a.item)
b:setScale(0.9)
a:addSpine(b)
return b
end
function playAction(a)
UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)
UIEffectUtil:playFadeIn(a.image_shadow,122,125)
if a.haveGift then
UIEffectUtil:playFadeIn(a.image_bg_des,316,321)
UIEffectUtil:playFadeIn(a.label_unlock,316,321)
UIEffectUtil:delayDoCallback(a.label_des,321,function()a._dialogLbl:setText(a.des)end)
end
UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)
UIEffectUtil:playFadeIn(a.labelName1,160,166)
UIEffectUtil:playFadeIn(a.labelName2,160,166)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,175,182,-40,nil,function()AudioEngine.playEffectByID(413)end)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr2,180,187,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr3,185,192,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,190,197,-40)
a.panel_add:setVisible(false)
local b,c=a.panel_add:getPosition()
a.panel_add:setPosition(ccp(b,c-40))
runPanelAddRollAction(a,206)
UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel)end)
end
function playSkillAction(a)buildSkillZoomSequence(a)end
function getName(a)return g.panelNameConst.ployProgressOkPanel end end)
_R("game/modules/ploy/PloyProgressPanel",function(...) module(...,_SU"BasePanel",_PS)
PloyProxy=_RM"ploy.PloyProxy"
PloyStrengthAttrs=_RM"ploy.component.PloyStrengthAttrs"
PloyProgressSkillItem=_RM"ploy.component.PloyProgressSkillItem"
_B(_M,"getName",463,"dispose",1694,"ctor",5134,"regNoter",1432,"unregNoter",841,"_initLayout",7647,"clearCellAttrs",3923,"createCellAttrs",4047,"update",7993,"updateSkill",6460,"updateAttr",7994,"_creatEventTb",5702,"_creatEventSoundTb",1216,"onUpdate",179) end)
_R("game/modules/ploy/PloyProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.ployData}end
function ployProgressUp(a,b,c)
if not a:isPloyCanProgressUp(b,true)then
return
end
g.network:sendMsg(g.netConst.CS_PLOY_LEVEL_UP,function()
a:onPloyProgressUp(b,c)
end,{b})
end
_B(_M,"onPloyProgressUp",5777,"isPloyCanProgressUp",7760,"isPloyCanCompose",7156)
function ployCompose(a,b,c)
if not a:isPloyCanCompose(b,true)then
return
end
g.network:sendMsg(g.netConst.CS_PLOY_COMPOSE,function()
local a=g.mainData.ployData.ployItemMap[b]
a.isActivate=true
g.alertSuspend:showAlert(lang("translate_2103"))
g.mainData.ployData:setCalculateFlag()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_PLOY_UPDATE)
if c then
c()
end
end,{b})
end
function sendAddPloy(a,b,c)
g.network:sendMsg(g.netConst.CS_PLOY_EQUIP,function(a,d)
g.mainData.ployData:setPloy(c,b)
sendNotification(g.noteConst.NOTE_PLOY_UPDATE)
sendNotification(g.noteConst.NOTE_PLOY_FORMATION)
FormationTipUtil:showFcTip()
end,{b,c})
end
function sendRemovePloy(a,b)
g.network:sendMsg(g.netConst.CS_PLOY_REMOVE,function(a,c)
g.mainData.ployData:setPloy(nil,b)
sendNotification(g.noteConst.NOTE_PLOY_UPDATE)
sendNotification(g.noteConst.NOTE_REMOVE_PLOY_OK)
sendNotification(g.noteConst.NOTE_PLOY_FORMATION)
FormationTipUtil:showFcTip()
end,{b})
end
function sendTransPloy(a,b,c)
g.network:sendMsg(g.netConst.CS_PLOY_TRANS,function(a,d)
local e=g.mainData.ployData.slots
local f=g.mainData.ployData.ployItemMap[e[b]]
local h=g.mainData.ployData.ployItemMap[e[c]]
g.mainData.ployData:setPloy(h and h.dbItem.id,b)
g.mainData.ployData:setPloy(f and f.dbItem.id,c)
sendNotification(g.noteConst.NOTE_PLOY_UPDATE)
sendNotification(g.noteConst.NOTE_PLOY_FORMATION)
FormationTipUtil:showFcTip()
end,{b,c})
end end)
_R("game/modules/ploy/PloySelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
PloyItemIcon=_RS"itemIcon.PloyItemIcon"
PloyProxy=_RM"ploy.PloyProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
_B(_M,"ctor",4212,"initLayout",7735,"createEventTable",4195,"createTabSound",2274,"onTouchIcon",3906,"addItemHandler",5854,"addProgressLevelStar",5602,"setData",7785,"addIcon",5467,"addAttr",3627,"createAttribute",6882,"createLabel",7671,"dispose",2,"createInstance",239) end)
_R("game/modules/ploy/PloySelectPanel",function(...) module(...,_SU"BasePanel",_PS)
PloySelectItem=_RM"ploy.PloySelectItem"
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
a.cb=c["cb"]
a.cellClass=PloySelectItem
a.cellHeight=160
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
_B(_M,"regNote",1439,"removeNote",845,"initLayout",7425)
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("PloySelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("PloySelectItem")
d.callback_close=function()if a.cb then a.cb()end a:close()end
d.formationPos=a.formationPos
d.pos=a.pos
return d
end
function getBagItems(a)
local b={}
local c=ListViewTitleDto:new()
c:setData(lang("hero_spirit_16"))
table.insert(b,c)
for d,e in pairs(a.bagItems)do
table.insert(b,e)
end
return b
end
_B(_M,"getItems",7736,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.ploySelectPanel end end)
_A("game/modules/ploy/bag/BagPloyCell","game/modules/bingShu/bag/BagBingShuCell")
_R("game/modules/ploy/bag/BagPloyPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagPloyProxy=_RM"ploy.bag.BagPloyProxy"
BagPloyCell=_RM"ploy.bag.BagPloyCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagPloyProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagPloyPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_fragment")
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
a._listViewAdapter:regUI(a.listview,BagPloyCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnBingFuFragment:setTitleText(lang("ui_4961"))
a.btnBingFuFragment:setTag(BagConsts.BUTTONPLOYFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnBingFuFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnBingFuFragment)
end
_B(_M,"onBtnCallback",1869,"update_Items",1063) end)
_A("game/modules/ploy/bag/BagPloyProxy","game/modules/bingShu/bag/BagBingShuProxy")
_R("game/modules/ploy/component/PloyAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=40
_B(_M,"createInstance",199,"ctor",1013,"init",3898,"setData",7623)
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
end
function createLabel(a,b,c)
local d=g.baseJsonUI:new("UI_ploy_main_attr")
local e=d:getUIByName("Label_attrName")
local f=d:getUIByName("Label_attr")
e:setText(lang("translate_1060")..g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
f:setText(g.databaseManager.affixReader:getShowValue(b,c))
return d
end end)
_R("game/modules/ploy/component/PloyAttrViewAttrCell",function(...) module(...,_SU"BaseUI",_PS)_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_ploy_book_allAtt_attr")
a.panel2=g.baseJsonUI:new("UI_ploy_book_allAtt_attr")
a.labelName1=a.panel:getUIByName("Label_attrName")
a.labelValue1=a.panel:getUIByName("Label_attr")
a.labelName2=a.panel2:getUIByName("Label_attrName")
a.labelValue2=a.panel2:getUIByName("Label_attr")
a:addChild(a.panel)
a:addChild(a.panel2)
a.panel2:setPosition(ccp(a.panel:getSize().width,0))
a:setSize(CCSize(a.panel:getSize().width*2,a.panel:getSize().height))
end
function setData(a,b)
a._data=b
a.attr1=b[1]
a.attr2=b[2]
local c=g.databaseManager.affixReader:getName(b[1][1])
local d=g.databaseManager.affixReader:getShowValue(b[1][1],b[1][2]or 0)
a.labelName1:setText(lang("translate_1060")..c)
a.labelValue1:setText(d)
if a.attr2 then
local e=g.databaseManager.affixReader:getName(b[2][1])
local f=g.databaseManager.affixReader:getShowValue(b[2][1],b[2][2]or 0)
a.labelName2:setText(lang("translate_1060")..e)
a.labelValue2:setText(f)
else
a.labelName2:setText("")
a.labelValue2:setText("")
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/ploy/component/PloyAttrViewAttrTitle",function(...) module(...,_SU"BaseUI",_PS)_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_ploy_book_allAtt_attr_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"createInstance",239) end)
_R("game/modules/ploy/component/PloyAttrViewSkillCell",function(...) module(...,_SU"BaseUI",_PS)
PloyItemIcon=_RS"itemIcon.PloyItemIcon"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_ploy_book_allAtt_skillItem")
a.labelName=a.panel:getUIByName("Label_name")
a.labelDes=a.panel:getUIByName("Label_des")
a.imageIcon=a.panel:getUIByName("Image_ploy_icon")
a.imageFrame=a.panel:getUIByName("Image_20")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
a.item=b
local c=a.item:getCurrentSkill()
local d=g.databaseManager.skillReader:getRowById(c)
a.labelName:setText(d.name)
a.labelDes:setText("")
a.icon=PloyItemIcon:new()
a.icon:setItemInfo(a.item,100)
a.imageIcon:addChild(a.icon)
a.icon:setPosition(ccp(-50,-50))
local e=d.desc
local f=string.format("<tp=1,c=%s,fs=18,>%s@|","ffcc00",e)
f="<>"..f
local h=a:_creatLabelDes(f)
a.panel:addChild(h)
local i=h:getTextHeight()
if i<130 then i=130 end
local j=i+15
a.labelName:setPositionY(j)
h:setPosition(ccp(118,i))
a.imageIcon:setPositionY(j-40)
a.imageFrame:setPositionY(j-40)
a:setSize(CCSize(a:getSize().width,j+25))
end
function _creatLabelDes(a,b)
local c=440
local d=15
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(440,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
_B(_M,"createInstance",239) end)
_R("game/modules/ploy/component/PloyAttrViewSkillTitle",function(...) module(...,_SU"BaseUI",_PS)_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_ploy_book_allAtt_skill_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"createInstance",239) end)
_R("game/modules/ploy/component/PloyBookCell",function(...) PloyProxy=_RM"ploy.PloyProxy"
module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jm1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jm2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jm3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jm4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jm5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jm6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jm7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jm8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jm9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jm10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jm11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jm12.png"
}
ColorMap2={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jmBg1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jmBg2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jmBg3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jmBg4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jmBg5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jmBg6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jmBg7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jmBg8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jmBg9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jmBg10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jmBg11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jmBg12.png"
}
_data=nil
_B(_M,"ctor",8032,"createTabEvent",2662,"createTabSound",1993,"setData",5136)
function addSkill(a,b)
if not a.uiSkill then
a.uiSkill=g.baseJsonUI:new("UI_ploy_icon_skillItem")
a.uiSkill:setSize(CCSize(220,360))
a.listView:pushBackCustomItem(a.uiSkill)
a.lbSkill=a.uiSkill:getUIByName("Label_2")
a.lbSkill:setPositionY(360)
end
a.lbSkill:setText(b)
end
function setStatus(a)
local b=a.item.dbItem.name
local c=a.item.dbItem.big_pic
a.imgFrame:loadTexture(ColorMap[a.item.dbItem.quality])
a.imgFrameBg:loadTexture(ColorMap2[a.item.dbItem.quality])
a.labelName:setText(b)
local d=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem["quality"]))
a.labelName:setColor(d)
local e=string.format("%s/%s.png",g.resPathConst.Icon,c)
a.imgBeauty:loadTexture(e)
if a.isActivate then
g.util:shader(a.imgBeauty,1,false)
else
g.util:shader(a.imgBeauty,0,false)
end
a.labelLv:setText(a.item.progress_level..lang("arm_26"))
if a.item.formationPos then
a.imgSlotBg:setVisible(true)
a.labelSlot:setText(string.format(lang("translate_4400"),a.item.formationPos))
else
a.imgSlotBg:setVisible(false)
a.labelSlot:setText("")
end
if not a.item.isActivate then
g.util:shader(a.panel,1)
a.imgLvBg:setVisible(false)
a.labelLv:setVisible(false)
a.imgLock:setVisible(true)
else
g.util:shader(a.panel,0)
a.imgLvBg:setVisible(true)
a.labelLv:setVisible(true)
a.imgLock:setVisible(false)
end
a:addSkill(a.item:getSkillDes())
a.labelDes:setText("")
local f=PloyProxy:ins():isPloyCanProgressUp(a.id)
local h=PloyProxy:ins():isPloyCanCompose(a.id)
a.imgRed:setVisible(h or f)
end
_B(_M,"onSelected",3563,"dispose",954) end)
_R("game/modules/ploy/component/PloyDetailInfoCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_ploy_main_des_cell")
a.panel_title=a.panel:getUIByName("Panel_4")
a.container=a.panel:getUIByName("Panel_container")
a.container:setVisible(true)
a.panel_title:setPositionY(123)
a.desPanel=a:createLabel()
a.container:addChild(a.desPanel)
a.desPanel:setPosition(ccp(0,0))
a:addChild(a.panel)
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height+80))
end
function createLabel(a)
local b=g.baseJsonUI:new("UI_ploy_main_des")
a.lb_desc=b:getUIByName("Label_2")
return b
end
_B(_M,"setItem",1499,"setDbItem",1244) end)
_R("game/modules/ploy/component/PloyIconEffect",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jm1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jm2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jm3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jm4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jm5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jm6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jm7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jm8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jm9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jm10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jm11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jm12.png"
}
ColorMap2={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_jmBg1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_jmBg2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_jmBg3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_jmBg4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_jmBg5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_jmBg6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_jmBg7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_jmBg8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_jmBg9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_jmBg10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_jmBg11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_jmBg12.png"
}
_B(_M,"createInstance",199,"ctor",2334,"initLayout",7203,"addSkill",5853,"setItem",7269,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295,"addEffectDown",6342,"addEffectUp",6343,"dispose",5957) end)
_R("game/modules/ploy/component/PloyInfoItemSkill",function(...) module(...,_SU"BaseUI",_PS)
PloyInfoItemSkillItem=_RM"ploy.component.PloyInfoItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_main_skill_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a._container:setVisible(true)
a.class=PloyInfoItemSkillItem
end
_B(_M,"createInstance",239)
function setItem(a,b)
a.item=b
local c={}
for d=#b.dbItem.progress_skill,1,-1 do
table.insert(c,b.dbItem.progress_skill[d])
end
a:addSkillItem(c)
end
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
for d,e in ipairs(b)do
local f=e[2]
local g=a.class:new()
local h=a.item.progress_level
if not a.item.isActivate then
h=-1
end
local i=e[1]
local j=1
g:setSkillId(f,i,j,h)
g:setPosition(ccp(0,c))
c=c+g:getSize().height
a._container:addChild(g)
end
a.titlePanel:setPositionY(c+40)
local k=0
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+k))
end
_B(_M,"update",2) end)
_R("game/modules/ploy/component/PloyInfoItemSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_main_skillItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
end
_B(_M,"creatStarLayer",7170)
function setSkillId(a,b,c,d,e)
a.record=g.databaseManager.skillReader:getRowById(b)
a.label_des:setText("")
if(e>=c)then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText("")
a.label_name:setColor(ccc3(0xff,0x97,0x08))
elseif c==0 then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText(string.format(lang("translate_4397")))
else
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText(string.format(lang("translate_4398"),c))
end
local f=a:getSkillDes(a.record,e)
local h=e>=c and"ffcc00"or"6d6d6d"
local i=string.format("<tp=1,c=%s,fs=18,>%s@|",h,f)
i="<>"..i
local j=a:_creatLabelDes(i)
a.panel:addChild(j)
local k=j:getTextHeight()+15
a.label_name:setPositionY(k)
a.label_name2:setPositionY(k)
j:setPosition(ccp(20,j:getTextHeight()))
a:setSize(CCSize(a:getSize().width,k+25))
end
function _creatLabelDes(a,b)
local c=340
local d=15
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(340,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
_B(_M,"createInstance",239,"getSkillValue",4143,"getSkillDes",6262) end)
_R("game/modules/ploy/component/PloyInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
PloyDetailInfoCell=_RM"ploy.component.PloyDetailInfoCell"
PloyAttrDetailCell=_RM"ploy.component.PloyAttrDetailCell"
PloyInfoItemSkill=_RM"ploy.component.PloyInfoItemSkill"
_B(_M,"ctor",152,"initLayout",2)
function setItem(a,b)
a.listView=a.ployPanel.listView
a:removeItem()
a.ployDetailInfo=PloyDetailInfoCell:new()
a.ployDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.ployDetailInfo)
a.item_attr=PloyAttrDetailCell:new()
a.item_attr:setData(b.attrMapShow)
a.listView:pushBackCustomItem(a.item_attr)
a.item_skill=PloyInfoItemSkill:new()
a.item_skill:setItem(b)
a.listView:pushBackCustomItem(a.item_skill)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",224) end)
_R("game/modules/ploy/component/PloyProgressSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_progress_skillItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
end
function setSkillId(a,b,c,d,e)
a.record=g.databaseManager.skillReader:getRowById(b)
if(e>=c)then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText("")
a.label_des:setColor(ccc3(0xec,0xd7,0xb7))
else
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText(string.format(lang("translate_4398"),c))
end
local f=a:getSkillDes(a.record,e)
if g.stringUtil.getShowStrLen(f)<=80 then
a.label_des:setVisible(true)
a.label_des:setText(f)
else
a.label_des:setText("")
local h=string.format("<tp=1,c=%s,fs=18,>%s@|","6d6d6d",f)
h=string.format("<tp=1,c=6d6d6d,fs=18,>"..lang(lang("translate_4399")).."@|",e)..h
h="<>"..h
local i=a:_creatLabelDes(h)
a.panel:addChild(i)
local j=i:getTextHeight()+15
a.label_name:setPositionY(j)
a.label_name2:setPositionY(j)
i:setPosition(ccp(14,i:getTextHeight()))
a:setSize(CCSize(a:getSize().width,j+25))
end
end
_B(_M,"createInstance",239,"getSkillValue",4143,"getSkillDes",6262)
function _creatLabelDes(a,b)
local c=541
local d=15
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(541,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end end)
_R("game/modules/ploy/component/PloySlotCell",function(...) module(...,_SU"BaseListViewCell",_PS)
PloyProxy=_RM"ploy.PloyProxy"
FormationUtil=_RM"heroFormation.FormationUtil"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="jsonUI/publicSource/bg/public_jm_slot0.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="jsonUI/publicSource/bg/public_jm_slot0.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="jsonUI/publicSource/bg/public_jm_slot0.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="jsonUI/publicSource/bg/public_jm_slot4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="jsonUI/publicSource/bg/public_jm_slot5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="jsonUI/publicSource/bg/public_jm_slot6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="jsonUI/publicSource/bg/public_jm_slot0.png"
}
_B(_M,"ctor",7781)
function setSelected(a,b)a.imgSelect:setVisible(true)end
function cancelSelected(a)a.imgSelect:setVisible(false)end
_B(_M,"setData",5914,"updateSlot",7542,"addIcon",5933)
function setCanTouch(a,b)
print("SSSSSS",a.index,b)
a.imageSlot1:setTouchEnabled(b)
a.buttonSwap:setTouchEnabled(b)
end
function _createEventTab(a)
local b={}
b["Image_slot_1"]=function()
sendNotification(g.noteConst.NOTE_PLOY_SLOT_SELECTED,a.index)
end
b["Button_swap"]=function()
local b,c=FormationUtil:getToFitPloy(a.index)
local d={}
d["formationPos"]=a.index
d["pos"]=1
d["bagItems"]=b
d["heroItems"]=c
d["cb"]=function()
print("ssssssssssss",a.index)
sendNotification(g.noteConst.NOTE_PLOY_SLOT_SELECTED,a.index)
end
g.moduleManager.open(g.panelNameConst.ploySelectPanel,d)
end
return b
end
_B(_M,"_createTabSound",3383,"_addIcon",7832) end)
_R("game/modules/ploy/component/PloyStrengthAttrs",function(...) module(...,_SU"BaseUI",_PS)
PloyStrengthAttrsCell=_RM"ploy.component.PloyStrengthAttrsCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=PloyStrengthAttrsCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/ploy/component/PloyStrengthAttrsCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_ploy_progress_attr_cell")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAdd=a.panel:getUIByName("Label_attrAfter")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
