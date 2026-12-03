local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RC=_P.rc local _RU=_P.ru
_R("game/modules/joss/JossAutoAlertPanel",function(...) module(...,_SU"BasePanel",_PS)
JossProxy=_RM"joss.JossProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=JossProxy:ins()
a.callback=c
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_joss_automelting_des")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_choose=a.panel:getUIByName("Image_choose")
a.image_choose:setVisible(false)
end
_B(_M,"createEventTable",5222)
function onImageBgChoose(a)
a.proxy.is_close_jossAutoAlert=not(a.proxy.is_close_jossAutoAlert or false)
a.image_choose:setVisible(a.proxy.is_close_jossAutoAlert)
end
_B(_M,"onButtonUse",801,"createTabSound",533)
function getName(a)return g.panelNameConst.jossAutoAlertPanel end end)
_R("game/modules/joss/JossInfo",function(...) module(...,seeall("lib.Class"),_PS)
level_max=nil
record=nil
totalExp=nil
level=nil
currentLv_exp=nil
currentLv_total_exp=nil
function init(a,b,c)
a.record=type(b)=="table"and b or{}
a.level_max=type(a.record["joss_level_exp"])=="table"and#a.record["joss_level_exp"]or 0
a.totalExp=c
a:calculateExpInfo()
end
function calculateExpInfo(a)
a.level,a.currentLv_exp,a.currentLv_total_exp=a:getExpInfo(a.totalExp)
a:calculateAttr()
end
function addExp(a,b)
local c=a.level
a.totalExp=a.totalExp+b
a:calculateExpInfo()
if(a.level>c)then
g.mainData.jossData:setCalculateFlag()
return true
end
end
function getExpInfo(a,b)
local c=nil
local d=nil
local e=nil
b=tonumber(b)or 0
for f,g in ipairs(type(a.record["joss_level_exp"])=="table"and a.record["joss_level_exp"]or{})do
if(b>=g)then
b=b-g
else
c=f-1
e=b
d=g
break
end
end
if(c==nil)then
c=a.level_max
e=0
d=0
end
return c,e,d
end
function getLevelLimit(a)return a.record["joss_level_limit"][a.level+1]end
function calculateAttr(a)
a.attrMap={}
for b=1,a.level do
local c=a.record["joss_level_up_attr"][b]
a:_addAttr(a.record["attr_key"],c)
end
a:_addAttr(a.record["attr_key"],a.totalExp*g.mainData.jossData:getJossAttrPercent(a.record["attr_key"]))
end
function _addAttr(a,b,c)a.attrMap[b]=(a.attrMap[b]or 0)+c end
_B(_M,"getAttr",1045)
function isLevelMax(a)return a.level>=a.level_max end end)
_R("game/modules/joss/JossLevelUpPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)
a.id=b["id"]
a.callback=b["callback"]
a.jossInfo=g.mainData.jossData:getJossInfo(a.id)
end
_B(_M,"initLayout",3303)
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(6)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=a.jossInfo["level"]
a.labelName1:setText(string.format(lang("translate_1061"),e-1))
a.labelName2:setText(string.format(lang("translate_1061"),e))
a.panel_gift:setVisible(false)
a.attr_add={}
for f=1,4 do
local h=a[string.format("label_attrName%s",f)]
local i=a[string.format("label_attrBefore%s",f)]
local j=a[string.format("label_attrAfter%s",f)]
local k=a[string.format("label_num%s",f)]
local l=a[string.format("image_point%s",f)]
local m=a[string.format("image_add%s",f)]
local n=nil
if(f==1)then
local o=a.jossInfo.record["arm_type"]
local p=a.jossInfo.record["attr_key"]
local q=0
local r=0
for s=1,a.jossInfo.level-1 do
q=q+a.jossInfo.record["joss_level_up_attr"][s]
end
for t=1,a.jossInfo.level do
r=r+a.jossInfo.record["joss_level_up_attr"][t]
end
n={o,p,q,r}
end
if(n)then
local u=n[2]
local v,w=n[3],n[4]
local x=g.databaseManager.affixReader:getName(u)
h:setText(x)
i:setText(v)
j:setText(w)
k:setText(0)
a.attr_add[f]=w-v
else
h:setVisible(false)
i:setVisible(false)
j:setVisible(false)
k:setVisible(false)
l:setVisible(false)
m:setVisible(false)
end
end
end
function addArmatureFirst(a)
local b=a:_creatArmture()
a.armature=b
b:setPosition(ccp(160,120))
b:setScale(1.15)
a.panel_hero:addChild(b)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
end
function _creatImage(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id=a.jossInfo.record["joss_effect"]
b.path="common/"
local c=g.actionDisplayManager:getActionSprite(b)
c:play()
c:setScale(0.8)
local d=Layout:create()
d:addNode(c)
return d
end
_B(_M,"_creatArmture",261,"close",2268)
function getName(a)return g.panelNameConst.jossLevelUpPanel end end)
_R("game/modules/joss/JossMasterOkPanel",function(...) module(...,_SM"armMaster.ArmMasterOkPanel",_PS)
ArmConst=_RC"ArmConst"
function ctor(a,b,c)c["id"]=7 super.ctor(a,b,c)end
function initLayout(a)
super.initLayout(a)
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture("jsonUI/publicSource/word/public_word_jihuogongming.png")
a.image_hammer1:loadTexture("jsonUI/publicSource/icon/public_icon_jihuogongming.png")
a.image_hammer2:loadTexture("jsonUI/publicSource/icon/public_icon_jihuogongming.png")
for b=1,4 do
a[string.format("label_attrName%s",b)]:setAnchorPoint(CCPoint(1,0.5))
end
end
function updateValue(a)
a.label_condition:setText(string.format(lang("translate_1056"),g.databaseManager.lvUpMasterReader:getMinLevel(a.id,a.level+1)))
a.label_beforeName:setText(string.format(lang("translate_1057"),a.level))
a.label_afterName:setText(string.format(lang("translate_1057"),a.level+1))
local b=nil
if(a.level>0)then
b=g.databaseManager.lvUpMasterReader:getAttr(a.id,a.level)
else
b={{0,0,0},{0,0,0},{0,0,0},{0,0,0}}
end
local c=g.databaseManager.lvUpMasterReader:getAttr(a.id,a.level+1)
a.attr_length=#c
for d=1,4 do
local e=b[d]
local f=c[d]
if(f)then
a[string.format("label_attrName%s",d)]:setText(string.format(lang("translate_1058"),ArmConst.ARM_TYPE_NAMES[f[1]],g.databaseManager.affixReader:getName(f[2])))
a[string.format("label_attrBefore%s",d)]:setText(string.format("%s%%",e[3]/100))
a[string.format("label_attrAfter%s",d)]:setText(string.format("%s%%",f[3]/100))
a[string.format("label_num%s",d)]:setText(string.format("%s%%",(f[3]-e[3])/100))
else
a[string.format("label_attrName%s",d)]:setVisible(false)
a[string.format("label_attrBefore%s",d)]:setVisible(false)
a[string.format("label_attrAfter%s",d)]:setVisible(false)
a[string.format("image_point%s",d)]:setVisible(false)
a[string.format("label_num%s",d)]:setVisible(false)
a[string.format("image_add%s",d)]:setVisible(false)
end
end
end
function getName(a)return g.panelNameConst.jossMasterOk end end)
_R("game/modules/joss/JossProxy",function(...) module(...,_SC"BaseProxy",_PS)
JossMateriaItem=_RM"joss.component.JossMateriaItem"
currentSelectItem=nil
currentSelectJossIndex=nil
_ins=nil
_B(_M,"ins",951,"ctor",223)
function sendOneKeyJoss(a,b,c)
if(a:checkAddExp(b,true)==false)then
return
end
g.network:sendMsg("joss.OneKeyJoss",
function(b,d)
a:onOneKeyJoss(b,d,c)
end,
{b})
end
function onOneKeyJoss(a,b,c,d)a:onAddExpResponse(b,c,d)end
function addExp(a,b,c,d)
local e=a:getRequireNum()
local f={}
local g=0
for h,i in ipairs(b.id_num_tb)do
g=i[2]
if g==e then
table.insert(f,{i[1],g})
break
elseif g>e then
table.insert(f,{i[1],e})
break
elseif g<e then
table.insert(f,{i[1],g})
e=e-g
end
end
a:sendAddExpRequest(c,f,d)
end
function getRequireNum(a)
local b=0
if a.currentSelectItem then
local c=a.currentSelectItem.tempItemType
if c==g.itemConsts.ITEM_TYPE_ARM then
b=g.databaseManager.currentConfigReader:getJossArmNum()
elseif c==g.itemConsts.ITEM_TYPE_FRAGMENT then
b=g.databaseManager.currentConfigReader:getJossFragmentNum()
elseif c==g.itemConsts.ITEM_TYPE_NORMAL then
b=g.databaseManager.currentConfigReader:getJossItemsNum()
end
end
return b
end
function checkAddExp(a,b,c)
local d=g.mainData.jossData:getJossInfo(b)
if(d:isLevelMax())then
if(c)then g.alertSuspend:showAlert(lang("ui_1343"))end
return false
end
local e=g.mainData.heroFormationData:getMinMasterLevelArmProgress()
if(e<d:getLevelLimit())then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1068"),d:getLevelLimit()))
end
return false
end
return true
end
function sendAddExpRequest(a,b,c,d)
if(a:checkAddExp(b,true)==false)then
return
end
g.network:sendMsg("joss.addExp",
function(b,c)
a:onAddExpResponse(b,c,d)
end,
{b,c})
end
function onAddExpResponse(a,b,c,d)
local e=b["addExp"]
local f=b["critNum"]
local h=g.mainData.jossData:getJossInfo(c[1])
local i=g.mainData.jossData:getMasterLevel()
local j=nil
local k=0
local l=h:addExp(e)
if(l)then
k=1
local m=g.mainData.jossData:getMasterLevel()
if(m>i)then j=m end
end
g.mainData.heroFormationData:jossSetAllArmInfoCalculateFlag()
if(d)then
d(f,j,k,e,b["costItemTids"])
end
end
function essentialData(a)return{g.mainData.userdata,g.mainData.bagData,g.mainData.jossData}end
function getBagArmsAndFragments(a)
local b=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_ARM)
local c=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_FRAGMENT)
local d=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_NORMAL)
local e=g.databaseManager.currentConfigReader:getJossQualityLimit()
local f=g.databaseManager.currentConfigReader:getJossFragmentNum()
local h=g.databaseManager.currentConfigReader:getJossArmNum()
local i=g.databaseManager.currentConfigReader:getJossItemsNum()
local j=g.databaseManager.currentConfigReader:getJossItemClassLimit()
local k={}
local l=g.databaseManager.currentConfigReader:getJossExpItems()
for m,n in pairs(d)do
for o,p in ipairs(l)do
if p==n.templateId then
if k[n.templateId]==nil then
k[n.templateId]={}
end
table.insert(k[n.templateId],n)
end
end
end
local q={}
for r,s in pairs(k)do
local t=JossMateriaItem:new()
t:initData(r,s)
if t.num>=i then
table.insert(q,t)
end
end
a:sortJossItems(q)
local u={}
for v,w in pairs(b)do
if not(w:isReinforced()or w:isProgressed()or w.currentWashId or(w.runeId and w.runeId>0))then
for x,y in ipairs(e)do
if y==w.dbItem.quality then
if u[w.templateId]==nil then
u[w.templateId]={}
end
table.insert(u[w.templateId],w)
end
end
end
end
local z={}
for A,B in pairs(u)do
local C=JossMateriaItem:new()
C:initData(A,B)
if C.num>=h and C.item_class<j then
table.insert(z,C)
end
end
a:sortJossItems(z)
local D={}
for E,F in pairs(c)do
for G,H in ipairs(e)do
if H==F.dbItem.quality then
if D[F.templateId]==nil then
D[F.templateId]={}
end
table.insert(D[F.templateId],F)
end
end
end
local I={}
for J,K in pairs(D)do
local L=JossMateriaItem:new()
L:initData(J,K)
if L.num>=f and L.item_class<j then
table.insert(I,L)
end
end
a:sortJossItems(I)
local M={}
for N,O in ipairs(q)do
table.insert(M,O)
end
for P,Q in ipairs(I)do
table.insert(M,Q)
end
for R,S in ipairs(z)do
table.insert(M,S)
end
return M
end
function sortJossItems(a,b)
table.sort(b,function(a,b)
if a.dbItem.joss_exp~=b.dbItem.joss_exp then
return a.dbItem.joss_exp<b.dbItem.joss_exp
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id<b.dbItem.id
end
end)
end
function composeItemNum(a,b)
local c={}
for d,e in pairs(b)do
if c[e.templateId]==nil then
c[e.templateId]=e
else
c[e.templateId].num=c[e.templateId].num+e.num
end
end
return c
end
function getJossData(a)return g.mainData.jossData.infoMap end
function getJossDataById(a,b)return g.mainData.jossData:getJossInfo(b)end
function getAttrNameAndValue(a,b,c)
local d=g.mainData.jossData:getJossAttrPercent(b)
local e=g.databaseManager.affixReader:getRowById(b)["display_name"]
return e,c*d
end end)
_R("game/modules/joss/JossScene",function(...) module(...,_SU"BaseScene",_PS)
JossProxy=_RM"joss.JossProxy"
JossMateriaCell=_RM"joss.component.JossMateriaCell"
JossItemCell=_RM"joss.component.JossItemCell"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
PageNavigator=_RU"PageNavigatorUI"
BaseRotateList=_RU"rotateList.BaseRotateList"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
ArmConst=_RC"ArmConst"
JOSS_NUM=4
BG_EFFECT="common/BG_gongfengTX"
EXP_EFFECT="common/gongfengTX_xuetiao"
FLY_BALL_EFFECT="common/gongfengTX_guangqiu"
ITEM_EFFECT="common/gongfengTX_1"
JOSS_EFFECT="common/gongfengTX_2"
MASK_EFFECT="common/BG_gongfengTX_mengban"
Degree={30,12,0,-14,-30}
function dispose(a)
a:removeNoter()
a:unloadEffect()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._astrolabeListItemAdapter then
a._astrolabeListItemAdapter:dispose()
a._astrolabeListItemAdapter=nil
end
a.proxy.currentSelectJossIndex=nil
a.proxy.currentSelectItem=nil
a.proxy=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.material_num=0
a.proxy=JossProxy:ins()
end
_B(_M,"enterShow",2989)
function addNoter(a)
regNotification(g.noteConst.NOTE_JOSS_ITEM_SELECTED,a.select_item,a)
regNotification(g.noteConst.TOWER_SHOP_CLOSE,a._update,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_JOSS_ITEM_SELECTED,a)then
removeNotification(g.noteConst.NOTE_JOSS_ITEM_SELECTED,a)
end
if hasNotification(g.noteConst.TOWER_SHOP_CLOSE,a)then
removeNotification(g.noteConst.TOWER_SHOP_CLOSE,a)
end
end
function loadEffect(a)
g.assetManager:loadRes(BG_EFFECT)
g.assetManager:loadRes(EXP_EFFECT)
g.assetManager:loadRes(FLY_BALL_EFFECT)
g.assetManager:loadRes(ITEM_EFFECT)
g.assetManager:loadRes(JOSS_EFFECT)
g.assetManager:loadRes(MASK_EFFECT)
end
function unloadEffect(a)
g.assetManager:removeRes(BG_EFFECT)
g.assetManager:removeRes(EXP_EFFECT)
g.assetManager:removeRes(FLY_BALL_EFFECT)
g.assetManager:removeRes(ITEM_EFFECT)
g.assetManager:removeRes(JOSS_EFFECT)
g.assetManager:removeRes(MASK_EFFECT)
end
function dataReady(a)
a:addNoter()
a:loadEffect()
a:_initLayout()
a:_initListView()
a:_initRotateList()
a:_effectShow()
a:_update()
a:sceneReady()
AudioEngine.playEffectByID(700)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_joss")
a.panel_cover=a.panel:getUIByName("Panel_cover")
a.img_bg=a.panel:getUIByName("Image_bg")
a.panel_bg_mengban=a.panel:getUIByName("Panel_bg_mengban")
a.bt_material_left=a.panel:getUIByName("Button_material_left")
a.bt_material_right=a.panel:getUIByName("Button_material_right")
a.bt_melting=a.panel:getUIByName("Button_melting")
a.button_automelting=a.panel:getUIByName("Button_automelting")
a.listview=a.panel:getUIByName("ListView_material")
a.panel_joss_list=a.panel:getUIByName("Panel_joss_list")
a.panel_material_have=a.panel:getUIByName("Panel_material_have")
a.lb_material_tips=a.panel:getUIByName("Label_material_tips")
a.panel_material_no=a.panel:getUIByName("Panel_material_no")
a.lb_joss_lv_num=a.panel:getUIByName("Label_joss_lv_num")
a.progressBar_exp=a.panel:getUIByName("ProgressBar_joss_exp")
a.bar=ProgressBarWithUI:new(a.progressBar_exp)
a.panel_joss_exp_num=a.panel:getUIByName("Panel_joss_exp_num")
a.lb_joss_name=a.panel:getUIByName("Label_joss_name")
a.panel_joss_attrup=a.panel:getUIByName("Panel_joss_attrup")
a.lb_joss_attrup_num=a.panel:getUIByName("Label_joss_attrup_num")
a.lb_joss_attrup_name=a.panel:getUIByName("Label_joss_attr_name")
a.panel_levelup_attr=a.panel:getUIByName("Panel_levelup_attr")
a.lb_levelup_detail=a.panel:getUIByName("Label_levelup_detail")
a.lb_joss_attr_num=a.panel:getUIByName("Label_joss_attr_num")
a.img_joss_namebg=a.panel:getUIByName("Image_joss_namebg")
a.panel_melting_cost=a.panel:getUIByName("Panel_melting_cost")
a:addWidget(a.panel)
a.bt_melting:enableTitleStroke(ccc3(0x83,0x3d,0x0c),1,true)
a.button_automelting:enableTitleStroke(ccc3(0x83,0x3d,0x0c),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
function _initListView(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.bt_material_left,a.bt_material_right,a.lb_material_tips,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewAdapter=ListViewWithPageNavigatorAdapter:new()
a._listViewAdapter:regInfo(a.listview,a._pageNavigator,1,JossMateriaCell,470)
a._listViewAdapter:setTouchMovedEnabled(false)
end
function _initRotateList(a)
a._astrolabeListItemAdapter=BaseRotateList:new(a:getTouchPriority()-1,{240,200,450,450})
a.panel_joss_list:addChild(a._astrolabeListItemAdapter)
a._astrolabeListItemAdapter:setScrollingScale(0.4,1)
a._astrolabeListItemAdapter:setScrollingReSpeed(10)
a._astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)
a._astrolabeListItemAdapter:setIsCirculation(true)
a._astrolabeListItemAdapter:regUI(JossItemCell,360/JOSS_NUM,340,10)
a._astrolabeListItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)
a._astrolabeListItemAdapter:resetData(a.proxy:getJossData())
end
function _moveEndCb(a)
a.img_joss_namebg:setVisible(true)
local b=a._astrolabeListItemAdapter:getSelectedIndex()
if b==a.proxy.currentSelectJossIndex then return end
a:_updateStatus()
local c=a.proxy:getJossDataById(b)
AudioEngine.playEffectByID(522)
AudioEngine.playEffectByID(c.record.joss_sound_effect)
end
function _moveCb(a)a.img_joss_namebg:setVisible(false)end
function _barStatus(a,b,c)
local d=b/c
if d>1 then
a.bar:setPercent(100)
else
a.bar:setPercent(d*100)
end
end
function _update(a)a:_updateMaterial()a:_updateStatus()end
function select_item(a,b)
local c=b.data
a.select_index=c.index
a:_updateStatus()
end
function _updateStatus(a)
a.proxy.currentSelectJossIndex=a._astrolabeListItemAdapter:getSelectedIndex()
local b=a.proxy:getJossDataById(a.proxy.currentSelectJossIndex)
a:_barStatus(b.currentLv_exp,b.currentLv_total_exp)
a.lb_joss_lv_num:setText(b.level)
a.lb_joss_name:setText(b.record.joss_name)
a.panel_levelup_attr:setVisible(not b:isLevelMax())
local c
if a.proxy.currentSelectItem then
local d=a.proxy.currentSelectItem
c=d.dbItem.joss_exp
local e=d.dbItem.quality
local f=d.dbItem.name
local h=d.tempItemType
a.panel_melting_cost:setVisible(true)
if not tolua.isnull(a.melting_cost)then
a.melting_cost:removeFromParentAndCleanup(true)
a.melting_cost=nil
end
a.melting_cost=a:createCostTip(e,f)
a.panel_melting_cost:addChild(a.melting_cost)
a.panel_joss_attrup:setVisible(true)
local i,j=a.proxy:getAttrNameAndValue(b.record.attr_key,c*a.proxy:getRequireNum())
a.lb_joss_attrup_num:setText(string.format("+%s",j))
else
a.panel_melting_cost:setVisible(false)
a.panel_joss_attrup:setVisible(false)
end
a.lb_joss_attrup_name:setText(string.format(lang("translate_1058"),ArmConst.ARM_TYPE_NAMES[b.record["arm_type"]],g.databaseManager.affixReader:getName(b.record.attr_key)))
a.lb_joss_attr_num:setText(string.format("+%s",b:getAttr(b.record.attr_key)))
a.lb_levelup_detail:setText(string.format(lang("translate_1062"),ArmConst.ARM_TYPE_NAMES[b.record["arm_type"]],
g.databaseManager.affixReader:getRowById(b.record.attr_key)["display_name"],b.record["joss_level_up_attr"][b.level+1]))
if not tolua.isnull(a.lb_exp)then
a.lb_exp:removeFromParentAndCleanup(true)
a.lb_exp=nil
end
a.lb_exp=a:createExpTip(b:isLevelMax(),b.currentLv_exp,c,b.currentLv_total_exp)
a.panel_joss_exp_num:addChild(a.lb_exp)
end
function _effectShow(a)
local b="BG_gongfengTX"
g.uiEffectUtil:playArmature(b,b,ccp(0,0),1,a.img_bg)
local c="BG_gongfengTX_mengban"
g.uiEffectUtil:playArmature(b,b,ccp(0,0),1,a.panel_bg_mengban)
end
function _updateMaterial(a)
local b=a:getPageData()
a.material_num=#b
if#b>0 then
a.panel_material_have:setVisible(true)
a.panel_material_no:setVisible(false)
a._listViewAdapter:refreshData(b)
else
a.panel_material_have:setVisible(false)
a.panel_material_no:setVisible(true)
a.proxy.currentSelectItem=nil
end
end
function createCostTip(a,b,c)
local d=g.richTextConst
local e={}
local f={}
f.text=lang("ui_157")
table.insert(e,f)
local h={}
h.text=c
h.color=ccc3(g.qualityColourConst.getColourByQualityId(b))
table.insert(e,h)
local i={}
i.text=string.format(lang("translate_1063"),a.proxy:getRequireNum())
table.insert(e,i)
local j={["type"]=2,["fontSize"]=24,["color"]=ccc3(0xfe,0xf9,0xd1),["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local k=g.richTextUtil:createRichTextFromTable(e,nil,j)
k:setAnchorPoint(ccp(1,0.5))
return k
end
function createExpTip(a,b,c,d,e,f)
local h=g.richTextConst
local i={}
if not b then
local j={}
j.text=c
table.insert(i,j)
if d then
local k={}
k.text=string.format("+%s",d*a.proxy:getRequireNum())
k.color=ccc3(0x2f,0xf1,0x35)
table.insert(i,k)
end
local l={}
l.text=string.format("/%s",e)
table.insert(i,l)
else
local m={}
m.text="MAX"
table.insert(i,m)
end
local n={["type"]=2,["fontSize"]=20,["color"]=ccc3(0xfe,0xf9,0xd1),["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local o=g.richTextUtil:createRichTextFromTable(i,nil,n)
return o
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()g.moduleManager.backScene()end
b["Button_joss_group"]=function()g.moduleManager.open(g.panelNameConst.jossMasterPanel)end
b["Button_attrs_look"]=function()g.moduleManager.open(g.panelNameConst.jossAttrPanel)end
b["Button_melting"]=function()a:addExp()end
b["Button_get_material1"]=function()g.linkTargetManager:linkById(1)end
b["Button_get_material2"]=function()g.linkTargetManager:linkById(41,7)end
b["Button_help"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,24)end
b["Button_automelting"]=function()a:onButtonAuto()end
return b
end
function onButtonAuto(a)
if(a.material_num==0)then
g.alertSuspend:showAlert(lang("translate_1165"))
return
end
local b=function(b,c,d,e,f)
local h=function()
local f=a.proxy:getJossDataById(a.proxy.currentSelectJossIndex)
if d>0 then
local h=function()
if c then
g.moduleManager.open(g.panelNameConst.jossMasterOk,{["level"]=c-1})
end
end
g.moduleManager.open(g.panelNameConst.jossLevelUpPanel,{id=f.record.id,callback=h})
else
if b>0 then
local i=string.format(lang("translate_1064"),b)
a._effect_util:playSucessEffect("lianlingbaoji",d,{i,string.format(lang("translate_1065"),e),
string.format(lang("translate_1062"),ArmConst.ARM_TYPE_NAMES[f.record["arm_type"]],g.databaseManager.affixReader:getName(f.record.attr_key),
g.mainData.jossData:getJossAttrPercent(f.record.attr_key)*e)},nil,true,nil)
else
a._effect_util:playSucessEffect("lianlingchenggong",d,{string.format(lang("translate_1065"),e),
string.format(lang("translate_1062"),ArmConst.ARM_TYPE_NAMES[f.record["arm_type"]],g.databaseManager.affixReader:getName(f.record.attr_key),
g.mainData.jossData:getJossAttrPercent(f.record.attr_key)*e)
},nil,true,nil)
end
FormationTipUtil:showFcTip()
end
a:_update()
a.panel_cover:setTouchEnabled(false)
a.panel_cover:setVisible(false)
end
local i=0
for j,k in pairs(f)do
if(i>=5)then
break
end
i=i+1
end
a:showMultiEffects(h,i)
end
local c=function()
a._pageNavigator:setCurrentPage(1)
a.proxy:sendOneKeyJoss(a.proxy.currentSelectJossIndex,b)
end
if(a.proxy.is_close_jossAutoAlert)then
c()
else
g.moduleManager.open(g.panelNameConst.jossAutoAlertPanel,c)
end
end
function addExp(a)
local b=function(b,c,d,e)
local f=function()
local f=a.proxy:getJossDataById(a.proxy.currentSelectJossIndex)
if d>0 then
local h=function()
if c then
g.moduleManager.open(g.panelNameConst.jossMasterOk,{["level"]=c-1})
end
end
g.moduleManager.open(g.panelNameConst.jossLevelUpPanel,{id=f.record.id,callback=h})
else
if b>0 then
local i=string.format(lang("translate_1064"),b)
a._effect_util:playSucessEffect("lianlingbaoji",d,{i,string.format(lang("translate_1065"),e),
string.format(lang("translate_1062"),ArmConst.ARM_TYPE_NAMES[f.record["arm_type"]],g.databaseManager.affixReader:getName(f.record.attr_key),
g.mainData.jossData:getJossAttrPercent(f.record.attr_key)*e)},nil,true,nil)
else
a._effect_util:playSucessEffect("lianlingchenggong",d,{string.format(lang("translate_1065"),e),
string.format(lang("translate_1062"),ArmConst.ARM_TYPE_NAMES[f.record["arm_type"]],g.databaseManager.affixReader:getName(f.record.attr_key),
g.mainData.jossData:getJossAttrPercent(f.record.attr_key)*e)
},nil,true,nil)
end
FormationTipUtil:showFcTip()
end
a:_update()
a.panel_cover:setTouchEnabled(false)
a.panel_cover:setVisible(false)
end
a:showEffects(f)
end
if a.proxy.currentSelectItem and a.proxy.currentSelectJossIndex then
local c=a.proxy:getJossDataById(a.proxy.currentSelectJossIndex)
if(a.proxy:checkAddExp(c.record.id,true)==false)then
return
end
local d=function()
a.proxy:addExp(a.proxy.currentSelectItem,a.proxy.currentSelectJossIndex,b)
a.panel_cover:setTouchEnabled(true)
a.panel_cover:setVisible(true)
end
local e=a.proxy.currentSelectItem.tempItemType
local f=0
if e==g.itemConsts.ITEM_TYPE_ARM then
f=a.proxy.currentSelectItem.dbItem.item_class
elseif e==g.itemConsts.ITEM_TYPE_FRAGMENT then
local h=g.itemFactory:getRecord(a.proxy.currentSelectItem.dbItem.composit_id)
f=h.item_class
end
if f>=g.databaseManager.currentConfigReader:getJossItemClassLimit()then
local i=g.qualityColourConst.getColorStrByQid(a.proxy.currentSelectItem.dbItem.quality)
local j=a.proxy.currentSelectItem.dbItem.name
local k={
cancelCb=nil,
sureCb=d,
richText=string.format(lang("translate_1066"),i,j),
tip1=nil,
tip2=nil,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,k)
else
d()
end
else
g.alertSuspend:showAlert(lang("translate_1067"))
end
end
function playSound(a,b,c)
local d=CCArray:create()
d:addObject(CCDelayTime:create(b/60))
local e=CCCallFunc:create(function()
AudioEngine.playEffectByID(c)
end)
d:addObject(e)
a:runAction(CCSequence:create(d))
end
function showMultiEffects(a,b,c)
a:playSound(2,511)
a:playSound(5,15)
a:playSound(19,403)
for d=1,c do
local e="gongfengTX_1"
g.uiEffectUtil:playArmatureOnce(e,e,ccp(380+(d-1)*94,137),2,a.panel)
local f="gongfengTX_guangqiu"
local h=g.uiEffectUtil:playArmatureOnce(f,f,ccp(380+(d-1)*94,140),5,a.panel,nil,
function()
if b then
b()
b=nil
end
end
)
h:setRotation(Degree[d])
end
local i="gongfengTX_2"
g.uiEffectUtil:playArmatureOnce(i,i,ccp(0,0),19,a.panel_joss_list,nil)
end
function showEffects(a,b)
a:playSound(2,511)
a:playSound(5,15)
a:playSound(19,403)
local c="gongfengTX_1"
g.uiEffectUtil:playArmatureOnce(c,c,ccp(380+(a.select_index-1)*94,137),2,a.panel)
local d="gongfengTX_guangqiu"
local e=g.uiEffectUtil:playArmatureOnce(d,d,ccp(380+(a.select_index-1)*94,140),5,a.panel,nil,
function()
if b then
b()
end
end
)
e:setRotation(Degree[a.select_index])
local f="gongfengTX_2"
g.uiEffectUtil:playArmatureOnce(f,f,ccp(0,0),19,a.panel_joss_list,nil)
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_joss_group"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_attrs_look"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get_material1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get_material2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_help"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_melting"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getPageData(a)
local b={}
local c={}
for d,e in ipairs(a.proxy:getBagArmsAndFragments())do
table.insert(c,e)
if#c==5 then
table.insert(b,{items=c})
c={}
end
end
if#c>0 then
table.insert(b,{items=c})
c=nil
end
return b
end
function backScene(a)super.backScene(a)a:_update()end
function getName(a)return g.sceneNameConst.jossScene end end)
_R("game/modules/joss/component/JossAttrPanel",function(...) module(...,_SU"BasePanel",_PS)ArmConst=_RC"ArmConst"
function ctor(a,b,...)super.ctor(a,b,...)a:dataReady()end
function dataReady(a)a:initLayout()a:panelReady()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_joss_attrs_look")
a.listview=a.panel:getUIByName("ListView_tupodesc")
a:addWidget(a.panel)
a:setOutSideClose(true)
local b,c=g.mainData.jossData:getAllAttrInfo()
for d,e in ipairs(b)do
local f,h,i=e[1],e[2],e[3]
local j=string.format("%s%s",ArmConst.ARM_TYPE_NAMES[f],g.databaseManager.affixReader:getName(h))
local k=a:createAttrTip(true,j,string.format("+%s",i))
a.listview:pushBackCustomItem(k)
end
for l,m in ipairs(c)do
local n,o,p=m[1],m[2],m[3]
local q=string.format("%s%s",ArmConst.ARM_TYPE_NAMES[n],g.databaseManager.affixReader:getName(o))
local r=a:createAttrTip(nil,q,string.format("+%s%%",p/100))
a.listview:pushBackCustomItem(r)
end
end
function createAttrTip(a,b,c,d)
local e=g.richTextConst
local f={}
if b then
local h={}
h.text=lang("translate_1060")
table.insert(f,h)
end
local i={}
i.text=c
table.insert(f,i)
local j={}
j.text=d
table.insert(f,j)
local k={["type"]=2,["fontSize"]=22,["color"]=ccc3(0xfe,0xf9,0xd1),["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local l=g.richTextUtil:createRichTextFromTable(f,nil,k)
l:setAnchorPoint(ccp(0.5,0.5))
local m=Layout:create()
m:setSize(CCSizeMake(455,30))
l:setPosition(ccp(455/2,15))
m:addChild(l)
return m
end
function getName(a)return g.panelNameConst.jossAttrPanel end end)
_R("game/modules/joss/component/JossItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012,"_initLayout",2)
function setData(a,b,c)
super.setData(a,b)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
a:addEffect(b.record.joss_effect)
end
function addEffect(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectSprite)
a.effectSprite:play()
a:setSize(a.effectSprite:getContentSize())
end
function dispose(a)
a.panel=nil
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
super.dispose(a)
end end)
_R("game/modules/joss/component/JossMasterPanel",function(...) module(...,_SU"BasePanel",_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
JossProxy=_RM"joss.JossProxy"
ArmConst=_RC"ArmConst"
function ctor(a,b,...)
super.ctor(a,b,...)
a.effectTb={}
a.proxy=JossProxy:ins()
a:initLayout()
a:panelReady()
a:setData()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_joss_resonate")
for b=1,4 do
a["panel_joss_bg_"..b]=a.panel:getUIByName("Panel_joss"..b.."_bg")
a["bar"..b]=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_joss"..b.."_lvnow"))
a["lb_joss_lv_num"..b]=a.panel:getUIByName("Label_joss"..b.."_lv_num")
end
a.lb_resonate_title=a.panel:getUIByName("Label_resonate_title")
a.lb_resonate_before_lv=a.panel:getUIByName("Label_resonate_before_lv")
a.panel_resonate_before=a.panel:getUIByName("Panel_resonate_before")
for c=1,4 do
a["lb_resonate_before_attr"..c]=a.panel:getUIByName("Label_resonate_before_attr"..c)
a["lb_resonate_after_attr"..c]=a.panel:getUIByName("Label_resonate_after_attr"..c)
end
a.img_resonate_afterbg=a.panel:getUIByName("Image_resonate_afterbg")
a.lb_resonate_after_lv=a.panel:getUIByName("Label_resonate_after_lv")
a.lb_resonate_need=a.panel:getUIByName("Label_resonate_need")
a.img_resonate_afterbg=a.panel:getUIByName("Image_resonate_afterbg")
a.lb_resonate_lvup_need=a.panel:getUIByName("Label_resonate_lvup_need")
a:addWidget(a.panel)
a:setOutSideClose(true)
end
function _clear(a)
if#a.effectTb>0 then
for b,c in ipairs(a.effectTb)do
c:dispose()
c=nil
end
end
end
function setData(a)
a:_clear()
local b=g.mainData.jossData:getMasterLevel()
a.lb_resonate_title:setText(string.format(lang("translate_1057"),b))
for c,d in ipairs(a.proxy:getJossData())do
a:_addEffect(d.record.joss_effect,a["panel_joss_bg_"..c],a.effectTb)
a:_barStatus(d.level,g.databaseManager.lvUpMasterReader:getMinLevel(7,b+1),c)
end
a.lb_resonate_before_lv:setText(string.format(lang("translate_1057"),b))
a.lb_resonate_after_lv:setText(string.format(lang("translate_1057"),b+1))
local e=a:getShowMap(b)
if next(e)then
a.panel_resonate_before:setVisible(true)
local f=1
for h,i in pairs(e)do
a["lb_resonate_before_attr"..f]:setText(string.format("%s%s+%s%%",ArmConst.ARM_TYPE_NAMES[h],
g.databaseManager.affixReader:getRowById(i[1])["display_name"],i[2]/100))
f=f+1
end
a.lb_resonate_need:setVisible(false)
else
a.panel_resonate_before:setVisible(false)
a.lb_resonate_need:setVisible(true)
end
if b<g.mainData.jossData.masterLevel_Max then
a.img_resonate_afterbg:setVisible(true)
local j=1
for k,l in pairs(a:getShowMap(b+1))do
a["lb_resonate_after_attr"..j]:setText(string.format("%s%s+%s%%",ArmConst.ARM_TYPE_NAMES[k],
g.databaseManager.affixReader:getRowById(l[1])["display_name"],l[2]/100))
j=j+1
end
else
a.img_resonate_afterbg:setVisible(false)
end
a.lb_resonate_lvup_need:setText(string.format(lang("translate_1059"),g.databaseManager.lvUpMasterReader:getMinLevel(7,b+1)))
end
function getShowMap(a,b)
local c=g.databaseManager.lvUpMasterReader:getAttr(7,b)
local d={}
for e,f in ipairs(c)do
local h,i,j=f[1],f[2],f[3]
d[h]={i,j}
end
return d
end
function _addEffect(a,b,c,d)
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=b
e.path="common/"
local f=g.actionDisplayManager:getActionSprite(e)
c:addNode(f)
f:play()
f:setScale(0.7)
table.insert(d,f)
end
function _barStatus(a,b,c,d)
local e=b/c
if e>1 then
a["bar"..d]:setPercent(100)
else
a["bar"..d]:setPercent(e*100)
end
a["lb_joss_lv_num"..d]:setText(string.format("%s/%s",b,c))
end
function getName(a)return g.panelNameConst.jossMasterPanel end
function dispose(a)a:_clear()super.dispose(a)end end)
_R("game/modules/joss/component/JossMateriaCell",function(...) module(...,_SU"BaseListViewCell",_PS)
JossProxy=_RM"joss.JossProxy"
function ctor(a)
super.ctor(a)
a.proxy=JossProxy:ins()
a:_initLayout()
if a.effectSprite==nil then
a.effectSprite=a:createEffect("zhuangbeiTX_cheng_taozhuang","formation/")
a.effectSprite:play()
a.effectSprite:setScale(0.9)
end
a:addNode(a.effectSprite)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_joss_material_item")
a:addChild(a.panel)
for b=1,5 do
a["img_material"..b]=a.panel:getUIByName("Image_material"..b)
a["img_material_on"..b]=a.panel:getUIByName("Image_material_on"..b)
end
end
function setData(a,b,c)
super.setData(a,b)
a._items=b.items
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
if a:checkSelect()then
a:iconSelected(nil,TOUCH_EVENT_ENDED,a:checkSelect())
else
a:iconSelected(nil,TOUCH_EVENT_ENDED,1)
end
end
function checkSelect(a)
if a.proxy.currentSelectItem then
local b=a.proxy.currentSelectItem.tid
for c,d in ipairs(a._items)do
if d.tid==b then
return c
end
end
else
return nil
end
end
function addItemIcon(a,b,c)
if a["itemIcon"..c]then
a["itemIcon"..c]:removeFromParentAndCleanup(true)
a["itemIcon"..c]=nil
end
a["itemIcon"..c]=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.tid,b.num,g.priceTypeConst.TYPE_4,true,nil,false)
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
a.effectSprite:setPosition(ccp(a["img_material_on"..d]:getPosition()))
for e=1,5 do
if e==d then
a["img_material_on"..e]:setVisible(true)
else
a["img_material_on"..e]:setVisible(false)
end
end
a.proxy.currentSelectItem=a._items[d]
sendNotification(g.noteConst.NOTE_JOSS_ITEM_SELECTED,{index=d})
end
end
_B(_M,"createEffect",4733,"dispose",4917) end)
_R("game/modules/joss/component/JossMateriaItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b,c)
a.tid=b
a.dbItem=g.itemFactory:getRecord(a.tid)
a.tempItemType=g.itemFactory:getItemTypeByTid(a.tid)
a.id_num_tb={}
for d,e in ipairs(c)do
local f={e.id,e.num}
table.insert(a.id_num_tb,f)
end
a:sortItems(a.id_num_tb)
a.num=a:getNum()
a.item_class=a:getItemClass()
end
function sortItems(a,b)
table.sort(b,function(a,b)
if a[2]~=b[2]then
return a[2]<b[2]
end
end)
end
function getNum(a)
local b=a.tempItemType
if b==g.itemConsts.ITEM_TYPE_ARM then
return#a.id_num_tb
elseif b==g.itemConsts.ITEM_TYPE_FRAGMENT or b==g.itemConsts.ITEM_TYPE_NORMAL then
local c=0
for d,e in ipairs(a.id_num_tb)do
c=c+e[2]
end
return c
end
end
function getItemClass(a)
local b=a.tempItemType
if b==g.itemConsts.ITEM_TYPE_ARM then
return a.dbItem.item_class
elseif b==g.itemConsts.ITEM_TYPE_FRAGMENT then
local c=g.itemFactory:getRecord(a.dbItem.composit_id)
return c.item_class
else
return 0
end
end end)
