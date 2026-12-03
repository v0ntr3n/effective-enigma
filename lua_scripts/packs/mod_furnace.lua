local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/furnace/FurnaceAdvanceOkPanel",function(...) module(...,_SM"armGold.ArmGoldOkPanel",_PS)
FurnaceIconEffect=_RM"furnace.component.FurnaceIconEffect"
jinengjiesuoTX="common/jinengjiesuoTX"
FurnaceAdvanceOkAttrItem=_RM"furnace.component.attr.FurnaceAdvanceOkAttrItem"
_B(_M,"loadRes",2723)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_UpgradeSucess")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.listView=a.panel:getUIByName("ListView_attr_list")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
end
_B(_M,"removeRes",2724)
function parseArgs(a,b)
a.arm=b["arm"]
a.callback=b["callback"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
a.skill_id=b["skill_id"]
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_jinjiesuccess"))
local b
a.haveGift=true
local c=a.arm.progress_rank
a.label_unlock:setText(string.format(lang("translate_3478"),lang("number_"..c)))
a.label_des:setText(" ")
a.des=a.arm.dbItem.furnaces_skill_des[1][c]
local d=a.arm["progress_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local e=lang("translate_3486")
a.labelName1:setText(string.format(e,d-1))
a.labelName2:setText(string.format(e,d))
a.attr_add={}
for f=1,#a.attr_after do
local h=FurnaceAdvanceOkAttrItem:new()
local i=a.attr_after[f]
local j=i[1]
local k=g.databaseManager.affixReader:getName(j)
local l=a.attr_before[j]or 0
local m=i[2]
h.label1:setText(k)
h.label2:setText(g.databaseManager.affixReader:getShowValue(j,l))
h.label3:setText(g.databaseManager.affixReader:getShowValue(j,m))
h.label4:setText(0)
a["labelNum"..f]=h.label4
a.attr_add[f]=m-l
a.listView:pushBackCustomItem(h)
end
end
function playLabelRoll(a)
for b=1,#a.attr_after do
if(a.attr_add and a.attr_add[b])then
local c=a["labelNum"..b]
local d={["label"]=c,["startNumber"]=0,["endNumber"]=a.attr_add[b],["motionTime"]=0.5
,["motionSection"]=10,["maxScale"]=1.3}
local e=a.attr_after[b]
local f=e[1]
local h=e[2]
local i=g.databaseManager.affixReader:getShowValue(f,h)
if string.find(i,"%%")then
d.endNumber=d.endNumber/100
d.strfmt="%d%%"
end
g.numberUtil:numberMotion(d)
end
end
end
_B(_M,"getSkillDes",6262,"getSkillValue",4143,"playEffect",7581,"playSkillAction",7939)
function getName(a)return g.panelNameConst.furnaceAdvanceOkPanel end
_B(_M,"close",2271)
function _creatImage(a)
local b=FurnaceIconEffect:new()
b:setDbInfo(a.arm.dbItem)
b:setScale(0.8)
return b
end
function addArmature(a)
local b=a:_creatImage()
b:setPosition(ccp(170,80))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52*0.8)
end
local d=function()
b:setVisible(false)
local c=FurnaceIconEffect:new()
c:setDbInfo(a.arm.dbItem,true)
c:setScale(1.15*0.8)
c:setPosition(ccp(160,100))
a.panel_hero:addChild(c)
end
local e=CCArray:create()
e:addObject(CCDelayTime:create(62/60))
e:addObject(CCCallFunc:create(c))
e:addObject(CCScaleTo:create(8/60,2))
e:addObject(CCScaleTo:create(33/60,2.5))
e:addObject(CCScaleTo:create(6/60,1))
e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))
end
function playAction(a)
UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)
UIEffectUtil:playFadeIn(a.image_shadow,122,125)
if(a.haveGift)then
UIEffectUtil:playFadeIn(a.image_bg_des,316,321)
UIEffectUtil:playFadeIn(a.label_unlock,316,321)
local b=function()
a._dialogLbl:setText(a.des)
end
UIEffectUtil:delayDoCallback(a.label_des,321,b)
end
UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)
UIEffectUtil:playFadeIn(a.labelName1,160,166)
UIEffectUtil:playFadeIn(a.labelName2,160,166)
a.panel_add:setVisible(false)
a.listView:setVisible(false)
local c,d=a.listView:getPosition()
a.listView:setPosition(ccp(c,d-40))
if a.attr_add then
local e=function()
a.listView:setVisible(true)
end
local f=CCArray:create()
f:addObject(CCDelayTime:create(206/60))
f:addObject(CCCallFunc:create(e))
f:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))
f:addObject(CCMoveBy:create(5/60,ccp(0,-22)))
f:addObject(CCMoveBy:create(3/60,ccp(0,7)))
f:addObject(CCCallFunc:create(function()a:playLabelRoll()end))
a.listView:runAction(CCSequence:create(f))
end
UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel:getParent(),2,1,2/60,1,nil)end)
end end)
_R("game/modules/furnace/FurnaceAdvancePanel",function(...) module(...,_SU"BasePanel",_PS)
FurnaceIconEffect=_RM"furnace.component.FurnaceIconEffect"
FurnaceProxy=_RM"furnace.FurnaceProxy"
UIEffectUtil=_RU"UIEffectUtil"
HeroGoldJieItem=_RM"heroGold.HeroGoldJieItem"
ArmJiBanCell=_RU"itemsTipsUI.arm.components.ArmJiBanCell"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
FurnaceAdvanceAttrItem=_RM"furnace.component.attr.FurnaceAdvanceAttrItem"
arm=nil
can_up_gold=nil
function clear(a)
a:removeNote()
a:removeRes()
if a.armBg then
a.armBg:dispose()
a.armBg:removeFromParentAndCleanup(true)
end
a.armBg=nil
if a._spine_bg then
a._spine_bg:dispose()
a._spine_bg:removeFromParentAndCleanup(true)
end
a._spine_bg=nil
a.is_level_up=nil
a.arm=nil
a.callback=nil
a.can_up_gold=nil
super.clear(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.callback=c[2]
a._proxy=FurnaceProxy:ins()
a:loadRes()
a:initLayout()
a:initData()
a:regNote()
end
function loadRes(a)
g.assetManager:loadRes("common/UI_renwushengjinTX_baoshi1")
g.assetManager:loadRes("common/UI_renwushengjinTX_baoshi2")
g.assetManager:loadRes("common/UI_renwushengjinTX_changjing")
g.assetManager:loadRes("common/UI_renwushengjinTX_xingxing")
g.assetManager:loadRes("heroStar/tishidianliang")
g.assetManager:loadRes("furnaces_treasures/furnaces_treasuresTX_level_strengthen")
end
function removeRes(a)
g.assetManager:removeRes("common/UI_renwushengjinTX_baoshi1")
g.assetManager:removeRes("common/UI_renwushengjinTX_baoshi2")
g.assetManager:removeRes("common/UI_renwushengjinTX_changjing")
g.assetManager:removeRes("common/UI_renwushengjinTX_xingxing")
g.assetManager:removeRes("heroStar/tishidianliang")
g.assetManager:removeRes("furnaces_treasures/furnaces_treasuresTX_level_strengthen")
end
_B(_M,"getStoneEffectName",100,"regNote",1430,"removeNote",841)
function getJsonName(a)return"UI_furnaces_treasures_level"end
_B(_M,"getGoldRankMax",2844,"getGoldUpReader",270)
function getEffectPos(a)return ccp(100,100)end
function initLayout(a)
a._panel=g.baseJsonUI:new(a:getJsonName())
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a.panel_arm=a._panel:getUIByName("Panel_ronglu")
a.panelEffect=a._panel:getUIByName("Panel_effect")
a._btn_gold=a._panel:getUIByName("Button_achievement_finish")
a._btn_gold:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")
a.panel_item1=a._panel:getUIByName("Panel_item1")
a.panel_item2=a._panel:getUIByName("Panel_item2")
a._lb_gold_condition=a._panel:getUIByName("Label_tipe")
a._lb_copper=a._panel:getUIByName("Label_cost_coin")
a._img_copper=a._panel:getUIByName("Image_cost_coin")
a.panel_gold_jiban=a._panel:getUIByName("Panel_awake_jiban")
a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")
a.label_level_before=a._panel:getUIByName("Label_level_before")
a.label_level_after=a._panel:getUIByName("Label_level_after")
a.giftUnlockImg=a._panel:getUIByName("Image_giftUnlock")
a.label_gift_name=a._panel:getUIByName("Label_gift_name")
a.label_gift_des=a._panel:getUIByName("Label_gift_des")
a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")
a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")
a.label_attr_all=a._panel:getUIByName("Label_attrs_all")
a.listViewAttrs=a._panel:getUIByName("ListView_bgRight_0")
a.labelCostDes=a._panel:getUIByName("Label_title")
g.util.addLabelStroke(a.labelCostDes,ccc3(0x42,0x1f,0x1b))
local b,c=3,9
for d=1,b do
a["image_rank"..d]=a._panel:getUIByName("Image_stone"..d)
a["image_rank_d"..d]=a._panel:getUIByName("Image_stone"..d.."_dark")
a["panel_rank"..d]=a._panel:getUIByName("Panel_effect"..d)
a["label_rank"..d]=a._panel:getUIByName("Label_class"..d)
g.util.addLabelStroke(a["label_rank"..d],ccc3(0x42,0x1f,0x1b))
end
a:initSlot()
a:addArmBg()
a.attrCells={}
end
_B(_M,"initSlot",4161)
function addArmBg(a)
a.armBg=FurnaceIconEffect:new()
a.armBg:setDbInfo(a.arm.dbItem)
a.panel_arm:addChild(a.armBg,1)
a.armBg:setScale(0.9)
a.armBg:playFloat()
end
function initData(a)a:updateDes()a:updateValue()end
function updateDes(a)a:updateCondition()end
function updateCondition(a)
if(a.arm.progress_rank>=a.arm:getProgressMax())then
a._lb_gold_condition:setText(lang("translate_2798"))
a._btn_gold:setVisible(false)
else
a._lb_gold_condition:setText("")
end
end
function updateValue(a)
local b=a.arm.dbItem.furnaces_leveldate[a.arm.progressLevelIndex+1]
local c=g.databaseManager.furnaceLevelReader:getRowById(b)
a.label_level_before:setText(c.name)
a.label_level_after:setText("")
local d,e=a.arm.progress_rank,a.arm.progress_level
local f=e+1
if a.arm.dbItem.level_limit[d+1]then
a.is_level_up=a.arm.dbItem.level_limit[d+1][2]<f
end
for h=1,3 do
if d>=h then
a["image_rank"..h]:setVisible(true)
a["image_rank_d"..h]:setVisible(false)
else
a["image_rank"..h]:setVisible(false)
a["image_rank_d"..h]:setVisible(true)
end
end
a:updateGift()
a:updateMaterials()
a:updateAttrValue()
end
function updateGift(a)
local b=a.arm.progress_rank+1
if b>a.arm:getProgressMax()then
b=a.arm.progress_rank
end
a.panel_gold_gift:setVisible(true)
a.label_gift_name:setText(string.format(lang("translate_3478"),lang("number_"..b)))
a.label_gift_des:setText(a.arm.dbItem.furnaces_skill_des[1][b])
end
function updateMaterials(a)
local b=a.arm.dbItem.furnaces_leveldate[a.arm.progressLevelIndex+1]
if a.arm.progress_rank>=a.arm:getProgressMax()or(not b)then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local c=g.databaseManager.furnaceLevelReader:getRowById(b)
local d=c.cost1
if d and next(d)then
local e=a.arm["dbItem"]["gold_cost_num"]
local f=1
for h,i in ipairs(d)do
local j=i[2]
local k=i[3]
if k>0 then
a["panel_item"..f]:setVisible(true)
a["slot_item"..f]:addContent(j)
local l=g.mainData.bagData:getNumByTempId(j)
local m=ccc3(0xce,0xba,0xad)
if(l<k)then
m=ccc3(0xdc,0x37,0x37)
end
a["label_num"..f]:setText(string.format("%s/%s",l,k))
a["label_num"..f]:setColor(m)
a["panel_item"..f]:setVisible(true)
f=f+1
end
end
for n=f,2 do
a["panel_item"..n]:setVisible(false)
end
else
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
end
local o
if o and o>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(o)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
end
function updateAttrValue(a)
local b=a.arm.dbItem.furnaces_leveldate[a.arm.progressLevelIndex+1]
local c=a.arm.dbItem.furnaces_leveldate[a.arm.progressLevelIndex+2]
local d=false
local e=g.databaseManager.furnaceLevelReader:getRowById(b)
if not c then
c=b
a.label_level_after:setText("Max")
d=true
else
e=g.databaseManager.furnaceLevelReader:getRowById(c)
a.label_level_after:setText(e.name)
end
local f={}
for h,i in pairs(a.arm.attrMap)do
f[h]=i
end
for j,k in pairs(a.arm.attrSuperMap)do
f[j]=k
end
local l=clone(f)
if not d then
for m,n in ipairs(e.level_attrs)do
l[n[1]]=(l[n[1]]or 0)+n[2]
end
for o,p in ipairs(e.level_attrs_super)do
l[p[1]]=(l[p[1]]or 0)+p[2]
end
end
local q=g.attrUtil:getAttrList(l)
table.sort(q,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
for r,s in ipairs(q)do
if not a.attrCells[r]then
a.attrCells[r]=FurnaceAdvanceAttrItem:new()
a.listViewAttrs:pushBackCustomItem(a.attrCells[r])
end
a.attrCells[r]:setData({s[1],f[s[1]],s[2]})
end
a.attrMap_before=f
a.attrMap_after=q
end
function setCanOperate(a,b)a._btn_gold:setTouchEnabled(b)end
function playUpLevelEffect(a,b)
local c=a.arm.gold_level
local d=a["panel_up_jie"..c]
local e="UI_renwushengjinTX_xingxing"
local f=8
if c==0 then
e="UI_renwushengjinTX_baoshi1"
f=6
d=a["panel_up_jie5"]
end
AudioEngine.playEffectByID(540)
local g=UIEffectUtil:playArmatureOnce(e,nil,ccp(0,0),1,d,1)
local h=function()
FormationTipUtil:showFcTip()
a:setCanOperate(true)
if b then
b()
end
end
UIEffectUtil:delayDoCallback(d,f,h)
end
function playUpRankEffect(a,b)
local c="furnaces_treasuresTX_level_strengthen"
local d="UI_renwushengjinTX_baoshi1"
local e=6
AudioEngine.playEffectByID(541)
UIEffectUtil:playArmatureOnce(c,nil,ccp(0,0),1,a.panelEffect,0,function()
local c=a.arm["progress_rank"]+1
if a.arm["progress_level"]==0 then
c=c-1
end
local e=a["panel_rank"..c]
local f=a:getEffectPos()
AudioEngine.playEffectByID(542)
UIEffectUtil:delayDoCallback(e,5,function()
UIEffectUtil:playArmature(d,d,f,1,e,0,function()
if b then
b()
end
end)
end)
end)
end
_B(_M,"onBagChange",187)
function showUpGoldOkPanel(a)
a:setCanOperate(true)
if a.arm.progress_level~=0 then return end
local b={}
b["arm"]=a.arm
b["attr_before"]=a.attrMap_before_temp
b["attr_after"]=a.attrMap_after_temp
b["callback"]=function()
end
g.moduleManager.open(g.panelNameConst.furnaceAdvanceOkPanel,b)
end
function onButtonToGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
if a.arm.progress_rank>=a.arm:getProgressMax()then
a._btn_gold:setVisible(false)
end
end
local c=nil
c=function()
a:playUpRankEffect(function()
a:showUpGoldOkPanel()
b()
end)
end
if a._proxy:progressUp(a.arm,c)then
a:setCanOperate(false)
end
end
function onPanelAttr(a,b)
g.moduleManager.open(g.panelNameConst.furnaceAttrPreviewPanel,{item=a.arm,rank=b})
end
function onPanelIcon(a,b)
local c=a.arm.dbItem.furnaces_leveldate[a.arm.progressLevelIndex+1]
local d=g.databaseManager.furnaceLevelReader:getRowById(c)
local e=d.cost1
if e and next(e)then
local f=e[b][2]
if f then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f})
end
end
end
_B(_M,"onButtonExit",1775)
function createEventTable(a)
local b={}
b["Button_achievement_finish"]=function()a:onButtonToGold()end
b["Button_back"]=function()a:onButtonExit()end
b["Panel_item1"]=function()a:onPanelIcon(1)end
b["Panel_item2"]=function()a:onPanelIcon(2)end
for c=1,3 do
b["Panel_effect"..c]=function()a:onPanelAttr(c)end
end
return b
end
function createTabSound(a)
local b={}
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
for c=1,3 do
b["Panel_effect"..c]=g.soundConst.SOUND_CHAT_SEND_BTN
end
return b
end
function getName(a)return g.panelNameConst.furnaceAdvancePanel end end)
_R("game/modules/furnace/FurnaceAttrPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
FurnaceMainItemGift=_RM"furnace.component.attr.FurnaceMainGift"
FurnaceMainAttrDetailCell=_RM"furnace.component.attr.FurnaceMainAttrDetailCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a.item=c.item
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_level_preview")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
local b=a.panel:getUIByName("Label_title")
local c=FurnaceMainAttrDetailCell:new()
if a.args.rank then
b:setText(lang("number_"..a.args.rank)..lang("translate_3483"))
local d=a.item.dbItem.level_limit
local e=0
for f=1,a.args.rank do
e=e+d[f][2]
end
c:setTitle(lang("number_"..a.args.rank)..lang("translate_3484"))
c:setData(a.item:getAttrAtLevel(e))
else
b:setText(lang("ui_1954"))
c:setTitle(lang("translate_3485"))
local h={}
local i={}
for j,k in pairs(g.mainData.furnaceData.furnaceMap)do
for l,m in pairs(k.attrMap)do
h[l]=(h[l]or 0)+m
end
for n,o in pairs(k.attrSuperMap)do
i[n]=(i[n]or 0)+o
end
end
local p=g.util:mergeTable(g.attrUtil:getAttrList(h),g.attrUtil:getAttrList(i))
table.sort(p,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
c:setData(p)
end
a.listView:pushBackCustomItem(c)
if a.args.rank then
local q=FurnaceMainItemGift:new()
q:setDes(a.item.dbItem.furnaces_skill_des[1][a.args.rank])
q:setTitle(string.format(lang("translate_3478"),lang("number_"..a.args.rank)))
a.listView:pushBackCustomItem(q)
end
end
function getName(a)return g.panelNameConst.furnaceAttrPreviewPanel end end)
_R("game/modules/furnace/FurnaceItem",function(...) module(...,seeall("lib.Class"),_PS)
isActivate=nil
reinforce_exp=nil
reinforce_level=nil
progress_rank=nil
progress_level=nil
attrMap=nil
gift_attrMap=nil
attr_show_map=nil
formationPos=nil
function ctor(a,...)
super.ctor(a,...)
a.isActivate=false
a.attrMap={}
a.attrSuperMap={}
end
function setDBItem(a,b)
a.dbItem=b
a.progress_rank=0
a.progress_level=0
a.progressLevelIndex=0
a:_calculateAttr()
end
function setActivate(a,b)
a.isActivate=b
a:_calculateAttr()
a:_setCalculateFlag()
a.productInfo={}
end
function setData(a,b)
a.isActivate=b.furnace_status==1
local c=b.furnace_level_idx
local d=0
for e,f in ipairs(a.dbItem.furnaces_leveldate)do
if c==f then
d=e-1
end
end
a:setProgressIndex(d)
a:_calculateAttr()
a.productInfo={}
for g,h in ipairs(b.items_info)do
a.productInfo[h.location]={
startTime=h.start_time,
needTime=h.need_time,
item=h.va_item_info
}
a:addTimer(a.productInfo[h.location])
end
end
function getCurrentProducts(a)
local b={}
for c,d in pairs(a.productInfo or{})do
table.insert(b,d.item)
end
return b
end
function addTimer(a,b)
if b.timer then
g.timerManager:removeTimer(b.timer)
b.timer=nil
end
local c=g.timeManager:getServerTime()
local d=b.startTime+b.needTime-c
if d<=0 then
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_FURNACE})
g.mainData.furnaceData:checkRedPoint()
else
local e=function()
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_FURNACE})
g.mainData.furnaceData:checkRedPoint()
end
b.timer=g.timerManager:addTimer(d+1,nil,e,1,nil,nil,0)
end
end
function getProgressMax(a)return a.dbItem.progress_level_limit end
function setProgressIndex(a,b)
a.progress_level=0
a.progress_rank=0
a.progressLevelIndex=b
for c=1,#a.dbItem.level_limit do
if b>=a.dbItem.level_limit[c][2]then
a.progress_rank=a.progress_rank+1
b=b-a.dbItem.level_limit[c][2]
else
break
end
end
a.progress_level=b
a:_calculateAttr()
a:_setCalculateFlag()
end
function progressUp(a)a:setProgressIndex(a.progressLevelIndex+1)end
function getProgressAdd(a,b)
local c={}
for d=1,b do
local e=g.databaseManager.furnaceDataReader:getRowById(a.progressLevelIndex+d)
for f,h in ipairs(e["level_attrs"])do
local i=h[1]
local j=h[2]
local k={i,j}
table.insert(c,k)
end
for l,m in ipairs(e["level_attrs_super"])do
local n=m[1]
local o=m[2]
local p={n,o}
table.insert(c,p)
end
end
return c
end
function _calculateAttr(a)
a.attrMap={}
a.attrSuperMap={}
a.attrMapShow={}
if not a.isActivate then
return
end
for b,c in ipairs(a.dbItem.base_ids)do
a.attrMap[c[1]]=(a.attrMap[c[1]]or 0)+c[2]
end
for d,e in ipairs(a.dbItem.super_ids)do
if e==0 then break end
a.attrSuperMap[e[1]]=(a.attrSuperMap[e[1]]or 0)+e[2]
end
for f=1,a.progressLevelIndex+1 do
local h=a.dbItem.furnaces_leveldate[f]
local i=g.databaseManager.furnaceLevelReader:getRowById(h)
local j=i.level_attrs
for k,l in ipairs(j)do
a.attrMap[l[1]]=(a.attrMap[l[1]]or 0)+l[2]
end
local m=i.level_attrs_super
for n,o in ipairs(m)do
a.attrSuperMap[o[1]]=(a.attrSuperMap[o[1]]or 0)+o[2]
end
end
a.attrMapShow=g.util:mergeTable(g.attrUtil:getAttrList(a.attrMap),g.attrUtil:getAttrList(a.attrSuperMap))
table.sort(a.attrMapShow,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
end
function getAttrAtLevel(a,b)
local c={}
local d={}
local e={}
for f,h in ipairs(a.dbItem.base_ids)do
c[h[1]]=(c[h[1]]or 0)+h[2]
end
for i,j in ipairs(a.dbItem.super_ids)do
if j==0 then break end
d[j[1]]=(d[j[1]]or 0)+j[2]
end
for k=1,b+1 do
local l=a.dbItem.furnaces_leveldate[k]
local m=g.databaseManager.furnaceLevelReader:getRowById(l)
local n=m.level_attrs
for o,p in ipairs(n)do
c[p[1]]=(c[p[1]]or 0)+p[2]
end
local q=m.level_attrs_super
for r,s in ipairs(q)do
d[s[1]]=(d[s[1]]or 0)+s[2]
end
end
e=g.util:mergeTable(g.attrUtil:getAttrList(c),g.attrUtil:getAttrList(d))
table.sort(e,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
return e
end
function _setCalculateFlag(a)
g.mainData.furnaceData:setCalculateFlag()
g.mainData.heroFormationData:calculateFurnaceAttrAddAll()
end
function isCanProgressUp(a,b)
local c,d=a:getProgressMax()
if a.progress_rank>=c then
if(b)then g.alertSuspend:showAlert(lang("translate_3489"))end
return false
end
local e=a.dbItem.furnaces_leveldate[a.progressLevelIndex+1]
local f=g.databaseManager.furnaceLevelReader:getRowById(e)
local h=f.cost1
for i,j in ipairs(h)do
local k,l=j[2],j[3]
if l>g.mainData.bagData:getNumByTempId(k)then
if(b)then g.alertSuspend:showAlert(lang("arm_advance_less_items"))end
return false
end
end
return true
end
function checkCanActivate(a)
if not a.dbItem or type(a.dbItem.furnaces_id)~="table"or type(a.dbItem.furnaces_id[1])~="table"then return false end
local b=a.dbItem.furnaces_id[1][2]
local c=a.dbItem.furnaces_id[1][3]
local d=g.mainData.bagData:getNumByTempId(b)
return d>=c
end
function checkReinforceRedPoint(a)
if a.isActivate then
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
if a:isCanProgressUp()then
return true
end
for b=1,a.dbItem.hole_number do
if a:isCanProduce(b)then
return true
end
if a:isFinished(b)then
return true
end
end
return false
else
return a:checkCanActivate()
end
end
function isOpenHole(a,b)
if not a.isActivate then
return false
end
return a.progress_rank>=a.dbItem.hole_open[b]
end
function isCanProduce(a,b)
if not a:isOpenHole(b)then
return false
end
if a.productInfo[b]then
return false
end
return true
end
function isFinished(a,b)
if not a:isOpenHole(b)then
return false
end
if not a.productInfo[b]then
return false
end
local c=g.timeManager:getServerTime()
if c-a.productInfo[b].startTime>a.productInfo[b].needTime then
return true
end
return false
end
function haveFinished(a)
for b=1,a.dbItem.hole_number do
if a:isFinished(b)then
return true
end
end
return false
end
function haveHoleToProduce(a)
for b=1,a.dbItem.hole_number do
if a:isCanProduce(b)then
return true,b
end
end
return false
end
function isWorking(a)
for b=1,a.dbItem.hole_number do
if a.productInfo[b]and not a:isFinished(b)then
return true
end
end
return false
end
function getGiftData(a)
local b={}
local c=a.dbItem.progress_add
b["level"]=0
b["des"]="100"
if a.isActivate then
for d,e in ipairs(c)do
if a.progress_rank>=e[1]then
b["level"]=e[1]
b["des"]=e[2]
end
end
end
return{b}
end end)
_R("game/modules/furnace/FurnaceItemChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FurnaceItemGroupChooseCell=_RM"furnace.component.FurnaceItemGroupChooseCell"
FurnaceItemGroupChooseFromCell=_RM"furnace.component.FurnaceItemGroupChooseFromCell"
function ctor(a,b,c)
super.ctor(a,b)
a.result=c.result and clone(c.result)or{}
a.rewards=c.rewards or{}
a.limits=c.limits or{}
a._cb=c.cb
a._chosenId=c.id or 1
a.item=c.item
a.des=c.des or lang("translate_3482")
a:initLayout()
a:setOutSideClose(true)
regNotification(g.noteConst.NOTE_ITEM_GROUP_CHOOSE_SELECT,a.onItemChosen,a)
end
function getName(a)return g.panelNameConst.furnaceItemChoosePanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_furnaces_treasures_ChooseItem")
a:addWidget(a._panel)
a._labelTitle=a._panel:getUIByName("Label_title")
a._labelDes=a._panel:getUIByName("Label_describe")
g.util.addLabelStroke(a._labelDes)
g.util.addLabelStroke(a._panel:getUIByName("Label_describe2"))
a._listView=a._panel:getUIByName("ListView_group")
a._listViewX=a._listView:getPositionX()
a._listViewLength=a._listView:getSize().width
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
local b=#a.rewards
local c=20
local d=(112+c)*b-c
if d<a._listViewLength then
a._listView:setPositionX(a._listViewX+(a._listViewLength-d)/2)
end
a._listViewAdapter:regUI(a._listView,nil,112,c,1,112,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a._listViewAdapter:regCellSelectedCallBack(a._onCellSelected,a)
a._listViewFrom=a._panel:getUIByName("ListView_show")
a._listViewFromX=a._listViewFrom:getPositionX()
a._listViewFromLength=a._listViewFrom:getSize().width
a._listViewAdapterFrom=ListViewWithBaseCellAdapter:new()
a._listViewAdapterFrom:regCellCreater(a._cellCreater2,a)
a:initListView()
a._listViewAdapter:jumpToIndex(a._chosenId)
a:updateListViewBelow()
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
function initListView(a)
local b={}
for c=1,#a.rewards do
local d=a.result[c]
local e
local f
if d then
e={a.rewards[c][d][2],a.rewards[c][d][3],a.rewards[c][d][4]}
f=a.rewards[c][d][1]/60
end
table.insert(b,{item=e,hrs=f,id=a._chosenId})
end
a._listViewAdapter:resetData(b)
end
_B(_M,"_onCellSelected",7051)
function updateListViewBelow(a)
local b=a._chosenId
local c=a.rewards[b]
local d=#c
local e=20
local f=(105+e)*d-e
if f<a._listViewFromLength then
a._listViewFrom:setPositionX(a._listViewFromX+(a._listViewFromLength-f)/2)
else
a._listViewFrom:setPositionX(a._listViewFromX)
end
e=20
a._listViewAdapterFrom:regUI(a._listViewFrom,nil,105,e,1,204,0)
local g=a.item:getCurrentProducts()
local h={}
for i=1,d do
local j=a.limits[b]
table.insert(h,{item=c[i],limit=j and j[i],id=a.result[b],limit2=g})
end
a._listViewAdapterFrom:resetData(h)
if a.result[b]and a.result[b]>1 then
a._listViewAdapterFrom:jumpToIndex(a.result[b]-1)
else
a._listViewAdapterFrom:jumpToIndex(1)
end
end
_B(_M,"_createEventTab",4193,"_createTabSound",1933)
function _cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("FurnaceItemGroupChooseCell")
if d~=nil then
return d
end
d=FurnaceItemGroupChooseCell:new()
d:setCellType("FurnaceItemGroupChooseCell")
return d
end
function _cellCreater2(a,b,c)
local d=a._listViewAdapterFrom:getCellByCellTypeFromPool("FurnaceItemGroupChooseFromCell")
if d~=nil then
return d
end
d=FurnaceItemGroupChooseFromCell:new()
d:setCellType("FurnaceItemGroupChooseFromCell")
return d
end
_B(_M,"onItemChosen",7194,"dispose",1748) end)
_R("game/modules/furnace/FurnaceMainPanel",function()return function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"BingShuIconEffect=_RM"bingShu.component.BingShuIconEffect"FurnaceLeftCell=_RM"furnace.component.FurnaceLeftCell"FurnaceHoleItem=_RM"furnace.component.FurnaceHoleItem"FurnaceProxy=_RM"furnace.FurnaceProxy"FurnaceMainItemGift=_RM"furnace.component.attr.FurnaceMainGift"FurnaceMainAttrDetailCell=_RM"furnace.component.attr.FurnaceMainAttrDetailCell"currentData=nil
function getName(a)return g.panelNameConst.furnaceMainPanel end
function dispose(a)if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.proxy=nil a.currentData=nil if a.holes then for b,c in pairs(a.holes)do c:removeTimer()c:removeFromParentAndCleanup(true)end end a.holes=nil a.coldDown=nil a:unregNoter()a._listViewLeftAdapter:dispose()a:removeRes()super.dispose(a)end
function regNoter(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a._update,a)regNotification(g.noteConst.NOTE_FURNACE_REFRESH,a._update,a)regNotification(g.noteConst.NOTE_FURNACE_ICON_SELECTED,a.select_item,a)end
function unregNoter(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.NOTE_FURNACE_REFRESH,a)removeNotification(g.noteConst.NOTE_FURNACE_ICON_SELECTED,a)end
function ctor(a,b,c)super.ctor(a)a.proxy=FurnaceProxy:ins()a.proxy:checkDataAvialable(function()a.select_index=1 a.pos=c a:loadRes()a:_initLayout()a:_initListView()a:regNoter()a:_update()end)end
_B(_M,"loadRes",192,"removeRes",192)
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_furnaces_treasures_main"a:addWidget(a.panel)a.panel_progress=a.panel:getUIByName"Panel_progress"a.panel_upgrade=a.panel:getUIByName"Panel_button"a.listview_left=a.panel:getUIByName"ListView_furnaces"a.img_up=a.panel:getUIByName"Image_up"a.img_down=a.panel:getUIByName"Image_down"a.bar=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_fragment")a.lb_exp=a.panel:getUIByName"Label_exp"g.util.addLabelStroke(a.lb_exp,ccc3(0x9e,0x29,0x1b))a.bt_get=a.panel:getUIByName"Button_get"a.bt_awake=a.panel:getUIByName"Button_awake"a.bt_reinforce=a.panel:getUIByName"Button_qianghua"a.lb_name=a.panel:getUIByName"Label_name"g.util.addLabelStroke(a.lb_name,ccc3(0x89,0x38,0x10))a.img_lianzhi_red=a.panel:getUIByName"Image_red2"a.img_lingqu_red=a.panel:getUIByName"Image_red3"a.img_qianghua_red=a.panel:getUIByName"Image_red1"a.panel_effect1=a.panel:getUIByName"Panel_effect_normal"a.panel_effect2=a.panel:getUIByName"Panel_effect_doing"a.listView=a.panel:getUIByName"ListView_bgRight"a.imageFurnace=a.panel:getUIByName"Image_furnaces_6"a.labelInfo=a.panel:getUIByName"Label_level_after"a.panelHole=a.panel:getUIByName"Panel_holeseat"a.labelNoActivate=a.panel:getUIByName"Label_explaindes"g.util.addLabelStroke(a.labelNoActivate)a.imageNoActivate=a.panel:getUIByName"Image_explain_bg"a.panelBgEffect=a.panel:getUIByName"Panel_bg_effect"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_get:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.addLabelStroke(a.panel:getUIByName"Label_level_before",ccc3(0x42,0x1f,0xfb))g.util.addLabelStroke(a.labelInfo,ccc3(0x42,0x1f,0xfb))a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
_B(_M,"activate",6109)
function _update(a)a._listViewLeftAdapter:resetData(a.proxy:getFurnaceIconData())local b=a.select_index a._listViewLeftAdapter:selectedIndex(b)if a.currentData.isActivate then a.labelInfo:setText(a.currentData.progress_rank..lang"arm_26"..a.currentData.progress_level..lang"ui_67")else a.labelInfo:setText(lang"ui_2028")end a:updateHole()a:updateRedStatus()end
function updateHole(a)if a.holes then for b,c in pairs(a.holes)do if c.removeTimer then c:removeTimer()end if c.removeFromParentAndCleanup then c:removeFromParentAndCleanup(true)end end end a.holes={}local d=a.currentData.dbItem local e=d.hole_number if not a.currentData.isActivate then e=0 end for f=1,e do local g=FurnaceHoleItem:new()g:setItem(a.currentData,f)a.panelHole:addChild(g)local h=g.panel:getSize()g:setPosition(ccp(d.coords[f][1]-h.width/2,d.coords[f][2]-h.height/2))table.insert(a.holes,g)end end
function select_item(a,b)a.select_index=a._listViewLeftAdapter:getSelectedIndex()a.currentData=b.data a.lb_name:setText(a.currentData.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentData.dbItem.quality)))a:checkStatus()a:showInfo(a.currentData)a:updateRedStatus()a:updateHole()end
function updateRedStatus(a)a.img_qianghua_red:setVisible(a.currentData:checkReinforceRedPoint())a.img_lianzhi_red:setVisible(a.currentData:haveHoleToProduce()==true)a.img_lingqu_red:setVisible(a.proxy:isCanGetAll())for b,c in ipairs(a._listViewLeftAdapter:getShowAllCell())do c:setStatus()end end
function createTabEvent(a)local b={}b.Button_exit=function()a:close()end b.Button_awake=function()a:activate()end b.Button_yijianlingqu=function()a:getAll()end b.Button_lianzhi=function()a:make()end b.Button_get=function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.currentData.dbItem.furnaces_id[1][2]})end b.Button_qianghua=function()g.moduleManager.open(g.panelNameConst.furnaceAdvancePanel,{a.currentData})end b.Button_shuxingyulan=function()g.moduleManager.open(g.panelNameConst.furnaceAttrPreviewPanel,{item=a.currentData})end return b end
function getAll(a)if a.proxy:isCanGetAll()then if not a.coldDown then a.coldDown=true a.proxy:receiveAll(function()a.coldDown=false end)end else g.alertSuspend:showAlert(lang"translate_3487")end end
function make(a)local b,c=a.currentData:haveHoleToProduce()if b then local d=function(b)if b and next(b)then a.proxy:produceItem(a.currentData,c,b[1])end end local e={}for f,h in ipairs(a.currentData.dbItem["furnace_gift"..a.currentData.progress_rank])do table.insert(e,h)end local i={cb=d,rewards={e},item=a.currentData}g.moduleManager.open(g.panelNameConst.furnaceItemChoosePanel,i)else g.alertSuspend:showAlert(lang"translate_3488")end end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_awake=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_qianghua=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shuxingyulan=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_lianzhi=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_yijianlingqu=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function showInfo(a,b)if a.listView then a.listView:removeAllItems()end a.item_attr=FurnaceMainAttrDetailCell:new()a.item_attr:setData(b.attrMapShow)a.listView:pushBackCustomItem(a.item_attr)a.item_gift=FurnaceMainItemGift:new()a.listView:pushBackCustomItem(a.item_gift)end
function checkStatus(a)a.imageNoActivate:setVisible(false)if a.currentData.isActivate then a.panel_progress:setVisible(false)a.panel_upgrade:setVisible(true)else a.panel_progress:setVisible(true)a.panel_upgrade:setVisible(false)local b=a:setBarStatus(a.currentData.dbItem)if b>=1 then a.imageNoActivate:setVisible(true)a.labelNoActivate:setText(lang"ui_4087")a.bt_get:setVisible(false)a.bt_awake:setVisible(true)else a.bt_get:setVisible(true)a.bt_awake:setVisible(false)end end if a.currentData.isActivate then a.labelInfo:setText(a.currentData.progress_rank..lang"arm_26"..a.currentData.progress_level..lang"ui_67")else a.labelInfo:setText(lang"ui_2028")end if not a.currentData.isActivate then a.imageFurnace:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,a.currentData.dbItem.big_pic_noactivate))g.util:shader(a.imageFurnace,1,true)if a.effect1 then a.effect1:removeFromParentAndCleanup(true)a.effect1=nil end if a.effect2 then a.effect2:removeFromParentAndCleanup(true)a.effect2=nil end if a.effect3 then a.effect3:removeFromParentAndCleanup(true)a.effect3=nil end else a.imageFurnace:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,a.currentData.dbItem.big_pic))g.util:shader(a.imageFurnace,0,true)if a.effect1 then a.effect1:removeFromParentAndCleanup(true)a.effect1=nil end if a.effect2 then a.effect2:removeFromParentAndCleanup(true)a.effect2=nil end if a.effect3 then a.effect3:removeFromParentAndCleanup(true)a.effect3=nil end end end
function setBarStatus(a,b)local c=b.furnaces_id[1][2]local d=b.furnaces_id[1][3]local e=g.mainData.bagData:getNumByTempId(c)local f=e/d if f>1 then a.bar:setPercent(100)else a.bar:setPercent(f*100)end a.lb_exp:setText(string.format("%s/%s",e,d))return f end
_B(_M,"bagUpdate",808)
function getItemList(a)local b={}for c,d in ipairs(g.databaseManager.furnaceInfoReader:getAllIds())do local e=a.proxy:getFurnaceDataById(d)table.insert(b,e)end return b end
function _initListView(a)a._listViewLeftAdapter=ListViewWithBaseCellAdapter:new()a._listViewLeftAdapter:regUI(a.listview_left,FurnaceLeftCell,120,0,0,125,0)end
_B(_M,"cellArrow",5557)
if not _patchedDeepAudit3V1_scripts_game_modules_furnace_FurnaceMainPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_furnace_FurnaceMainPanel_lua=true pcall(function()if FurnaceProxy and not FurnaceProxy._patchedAudit3FurnaceProxy then FurnaceProxy._patchedAudit3FurnaceProxy=true function FurnaceProxy:activate(a,b)if not a or not a.dbItem then return end if g.mainData.bagData:getNumByTempId(a.dbItem.furnaces_id[1][2])<a.dbItem.furnaces_id[1][3]then g.alertSuspend:showAlert(lang"ui_771")return end g.network:sendMsg("furnacesTreasures.upgrade",function(c)if c=="err"or c=="fail"or c==false then return end a:setActivate(true)if FurnaceProxy.FormationTipUtil then FurnaceProxy.FormationTipUtil:showFcTip()end sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)if b then b()end end,{a.dbItem.id})end function FurnaceProxy:onProduceItem(a,b)if type(b)~="table"or b.location==nil then return end a.productInfo[b.location]={startTime=b.start_time,needTime=b.need_time,item=b.va_item_info}a:addTimer(a.productInfo[b.location])sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)g.mainData.furnaceData:checkRedPoint()end function FurnaceProxy:receiveItem(a,b)if not a or not a:isFinished(b)then return end local c=a.productInfo and a.productInfo[b]if not c or not c.item then return end local d=c.item g.network:sendMsg("furnacesTreasures.receive",function(c)if c=="err"or c=="fail"or c==false then return end g.rewardManager:addRewardsByFixTb({d},false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{d})if a.productInfo then a.productInfo[b]=nil end sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_FURNACE})g.mainData.furnaceData:checkRedPoint()end,{a.dbItem.id,b,c.startTime})end function FurnaceProxy.receiveAll(a,b)local c={}local d=(g.mainData and g.mainData.furnaceData and g.mainData.furnaceData.furnaceMap)or{}for e,f in pairs(d)do for h=1,f.dbItem.hole_number do if f:isFinished(h)and f.productInfo and f.productInfo[h]and f.productInfo[h].item then table.insert(c,f.productInfo[h].item)end end end c=a:mergeItems(c)if#c==0 then if b then b()end return end g.network:sendMsg("furnacesTreasures.receiveAll",function(a)if a=="err"or a=="fail"or a==false then if b then b()end return end g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)for e,f in pairs(d)do for h=1,f.dbItem.hole_number do if f:isFinished(h)and f.productInfo then f.productInfo[h]=nil end end end sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_FURNACE})g.mainData.furnaceData:checkRedPoint()if b then b()end end)end end end)function getAll(a)if a.proxy:isCanGetAll()then local b=os.time()if a.coldDown and a._coldDownUntil and b<a._coldDownUntil then return end a.coldDown=true a._coldDownUntil=b+4 a.proxy:receiveAll(function()a.coldDown=false a._coldDownUntil=nil end)else g.alertSuspend:showAlert(lang"translate_3487")end end end if not _patchedRecheck4LoadRes_scripts_game_modules_furnace_FurnaceMainPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_furnace_FurnaceMainPanel_lua_V1=true function loadRes(a)local b=g.databaseManager.furnaceInfoReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.furnaceInfoReader:getRowById(d)g.assetManager:loadRes("furnaces_treasures/"..e.furnaces_effect[1])g.assetManager:loadRes("furnaces_treasures/"..e.furnaces_effect[2])if e.furnaces_self_effect then g.assetManager:loadRes("furnaces_treasures/"..e.furnaces_self_effect)end end g.assetManager:loadRes"furnaces_treasures/furnaces_treasuresTX_bg"end function removeRes(a)local b=g.databaseManager.furnaceInfoReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.furnaceInfoReader:getRowById(d)g.assetManager:removeRes("furnaces_treasures/"..e.furnaces_effect[1])g.assetManager:removeRes("furnaces_treasures/"..e.furnaces_effect[2])if e.furnaces_self_effect then g.assetManager:removeRes("furnaces_treasures/"..e.furnaces_self_effect)end end g.assetManager:removeRes"furnaces_treasures/furnaces_treasuresTX_bg"end end if not _patchedRecheck4FurnaceMainV1 then _patchedRecheck4FurnaceMainV1=true local d=_initLayout function _initLayout(a)if d then d(a)end if a.panelBgEffect and not tolua.isnull(a.panelBgEffect)and not a._bgFurnaceArmV4 then a._bgFurnaceArmV4=g.uiEffectUtil:playArmature("furnaces_treasuresTX_bg",nil,ccp(7,-2),0,a.panelBgEffect)end end function checkStatus(a)if not a.currentData or not a.imageNoActivate or tolua.isnull(a.imageNoActivate)then return end a.imageNoActivate:setVisible(false)if a.currentData.isActivate then a.panel_progress:setVisible(false)a.panel_upgrade:setVisible(true)a.labelInfo:setText(a.currentData.progress_rank..lang"arm_26"..a.currentData.progress_level..lang"ui_67")else a.panel_progress:setVisible(true)a.panel_upgrade:setVisible(false)local b=a:setBarStatus(a.currentData.dbItem)if b>=1 then a.imageNoActivate:setVisible(true)a.labelNoActivate:setText(lang"ui_4087")a.bt_get:setVisible(false)a.bt_awake:setVisible(true)else a.bt_get:setVisible(true)a.bt_awake:setVisible(false)end a.labelInfo:setText(lang"ui_2028")end if a.effect1 and not tolua.isnull(a.effect1)then a.effect1:removeFromParentAndCleanup(true)end a.effect1=nil if a.effect2 and not tolua.isnull(a.effect2)then a.effect2:removeFromParentAndCleanup(true)end a.effect2=nil if a.effect3 and not tolua.isnull(a.effect3)then a.effect3:removeFromParentAndCleanup(true)end a.effect3=nil if not a.currentData.isActivate then a.imageFurnace:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,a.currentData.dbItem.big_pic_noactivate))g.util:shader(a.imageFurnace,1,true)else a.imageFurnace:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,a.currentData.dbItem.big_pic))g.util:shader(a.imageFurnace,0,true)local c=a.currentData.dbItem.furnaces_effect local d=a.currentData.dbItem.furnaces_effect_pos if type(c)=="table"and type(d)=="table"then a.effect1=g.uiEffectUtil:playArmature(c[1],nil,ccp(d[1][1],d[1][2]),0,a.panel_effect1)a.effect2=g.uiEffectUtil:playArmature(c[2],nil,ccp(d[2][1],d[2][2]),0,a.panel_effect2)if a.currentData.dbItem.furnaces_self_effect then a.effect3=g.uiEffectUtil:playArmature(a.currentData.dbItem.furnaces_self_effect,nil,ccp(d[1][1],d[1][2]),0,a.imageFurnace)end local e=a.currentData:isWorking()if a.effect1 and not tolua.isnull(a.effect1)then a.effect1:setVisible(not e)end if a.effect2 and not tolua.isnull(a.effect2)then a.effect2:setVisible(e and true or false)end end end end end end end,true)
_R("game/modules/furnace/FurnaceProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function toString()return"FurnaceProxy"end
function essentialData(a)return{g.mainData.furnaceData}end
function progressUp(a,b,c)
if b:isCanProgressUp(true)then
g.network:sendMsg("furnacesTreasures.upgrade",function(a)
b:progressUp()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
if c then c()end
end,{b.dbItem.id})
return true
end
end
function activate(a,b,c)
if g.mainData.bagData:getNumByTempId(b.dbItem.furnaces_id[1][2])<b.dbItem.furnaces_id[1][3]then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg("furnacesTreasures.upgrade",function(a,c)
b:setActivate(true)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
end,{b.dbItem.id})
end
function produceItem(a,b,c,d)
if not b:isCanProduce(c)then
return
end
g.network:sendMsg("furnacesTreasures.produceItem",function(c,d)
a:onProduceItem(b,c)
end,{b.dbItem.id,c,d})
end
function onProduceItem(a,b,c)
b.productInfo[c.location]={
startTime=c.start_time,
needTime=c.need_time,
item=c.va_item_info
}
b:addTimer(b.productInfo[c.location])
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
g.mainData.furnaceData:checkRedPoint()
end
function receiveItem(a,b,c)
if not b:isFinished(c)then
return
end
g.network:sendMsg("furnacesTreasures.receive",function(a,d)
g.rewardManager:addRewardsByFixTb({b.productInfo[c].item},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{b.productInfo[c].item})
b.productInfo[c]=nil
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_FURNACE})
g.mainData.furnaceData:checkRedPoint()
end,{b.dbItem.id,c,b.productInfo[c].startTime})
end
function receiveAll(a,b)
local c={}
for d,e in pairs(g.mainData.furnaceData.furnaceMap)do
for f=1,e.dbItem.hole_number do
if e:isFinished(f)then
table.insert(c,e.productInfo[f].item)
end
end
end
c=a:mergeItems(c)
g.timerManager:addTimer(1,nil,function()
g.network:sendMsg("furnacesTreasures.receiveAll",function(a,d)
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
for e,f in pairs(g.mainData.furnaceData.furnaceMap)do
for h=1,f.dbItem.hole_number do
if f:isFinished(h)then
f.productInfo[h]=nil
end
end
end
sendNotification(g.noteConst.NOTE_FURNACE_REFRESH)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_FURNACE})
g.mainData.furnaceData:checkRedPoint()
if b then
b()
end
end)
end,1)
end
function mergeItems(a,b)
local c={}
local d={}
local e={}
for f,g in ipairs(b)do
if g[1]==4 then
e[g[2]]=(e[g[2]]or 0)+g[3]
else
d[g[1]]=(d[g[1]]or 0)+g[3]
end
end
for h,i in pairs(d)do
table.insert(c,{h,0,i})
end
for j,k in pairs(e)do
table.insert(c,{4,j,k})
end
return c
end
function getFurnaceIconData(a,b)
local c=g.databaseManager.furnaceInfoReader:getAllIds()
if b then
local d={}
for e,f in ipairs(c)do
for h,i in ipairs(b)do
local j=g.mainData.furnaceData:getFurnaces()[f]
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
function getFurnaceDataById(a,b)return g.mainData.furnaceData.furnaceMap[b]end
function isCanGetAll(a)
for b,c in pairs(g.mainData.furnaceData.furnaceMap)do
if c:haveFinished()then
return true
end
end
return false
end end)
_R("game/modules/furnace/component/FurnaceHoleItem",function(...) module(...,_SU"BaseUI",_PS)
FurnaceProxy=_RM"furnace.FurnaceProxy"
function ctor(a,b)
a.item=b
super.ctor(a)
a.proxy=FurnaceProxy:ins()
a:initPanel()
a:update()
a:regNoter()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_inlay")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.panelUnlock=a.panel:getUIByName("Panel_unlock")
a.panelReady=a.panel:getUIByName("Panel_kelianzhi")
a.imageReady=a.panel:getUIByName("Image_inlay")
a.panelBusy=a.panel:getUIByName("Panel_lianzhizhong")
a.labelTime=a.panel:getUIByName("Label_time")
a.panelFinish=a.panel:getUIByName("Panel_finish")
a.panelFinish2=a.panel:getUIByName("Panel_collection")
a.imageFinish2=a.panel:getUIByName("Image_explain_bg2")
a.panelFinish2:setTouchEnabled(false)
a.imageFinish2:setTouchEnabled(true)
a.panelItem=a.panel:getUIByName("Panel_item")
a.plus1=a.panel:getUIByName("Image_inlay")
a.plus2=a.panel:getUIByName("Button_start")
a.labelLock=a.panel:getUIByName("Label_lock")
g.util.addLabelStroke(a.labelLock,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.panel:getUIByName("Label_lianzhi_name"),ccc3(0x13,0x47,0x03))
g.util.addLabelStroke(a.panel:getUIByName("Label_collecting"),ccc3(0x13,0x47,0x03))
g.util.addLabelStroke(a.panel:getUIByName("Label_explain_start"),ccc3(0x89,0x38,0x10))
g.util.addLabelStroke(a.panel:getUIByName("Label_name"),ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTime,ccc3(0x13,0x47,0x03))
a.panelItem:setTouchEnabled(false)
a.proxy=FurnaceProxy:ins()
g.uiEffectUtil:playFadeOutAndFadeIn(a.plus2,1.5,1.5)
end
function hideUI(a)
a.panelUnlock:setVisible(false)
a.panelReady:setVisible(false)
a.imageReady:setVisible(false)
a.panelBusy:setVisible(false)
a.panelFinish:setVisible(false)
a.panelFinish2:setVisible(false)
end
function statusUnlock(a)
a.status=1
a:hideUI()
a.panelUnlock:setVisible(true)
a.labelLock:setText(lang("ui_153")..a.item.dbItem.hole_open[a.index]..lang("translate_3479"))
end
function statusReady(a)
a.status=2
a:hideUI()
a.panelReady:setVisible(true)
a.imageReady:setVisible(true)
end
function statusBusy(a)
a.status=3
a:hideUI()
a.panelBusy:setVisible(true)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a._icon=nil
end
local b=a.item.productInfo[a.index].item
a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true)
a.panelItem:addChild(a.icon)
a.icon:setAnchorPoint(ccp(0.5,0.5))
if a.timer then
g.timerManager:removeTimer(a.timer)
a.timer=nil
end
local c=g.timeManager:getServerTime()
local d=a.item.productInfo[a.index].startTime+a.item.productInfo[a.index].needTime-c
a.labelTime:setText(g.timeUtil:getTimeString(d))
local e=function()
d=d-1
a.labelTime:setText(g.timeUtil:getTimeString(d))
end
a.timer=g.timerManager:addTimer(1,e,nil,d,nil,nil,0)
end
function statusFinish(a)
a.status=4
a:hideUI()
a.panelFinish:setVisible(true)
a.panelFinish2:setVisible(true)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a._icon=nil
end
local b=a.item.productInfo[a.index].item
a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true)
a.panelItem:addChild(a.icon)
a.icon:setAnchorPoint(ccp(0.5,0.5))
end
function update(a)
if not a.item or not a.index then
return
end
if not a.item:isOpenHole(a.index)then
a:statusUnlock()
elseif a.item:isCanProduce(a.index)then
a:statusReady()
elseif a.item:isFinished(a.index)then
a:statusFinish()
else
a:statusBusy()
end
end
function setItem(a,b,c)
a.item=b
a.index=c
a:update()
end
_B(_M,"removeTimer",2579)
function dispose(a)
a:unregNoter()
if a.timer then
g.timerManager:removeTimer(a.timer)
a.timer=nil
end
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a._icon=nil
end
super.dispose(a)
end
_B(_M,"createInstance",239)
function regNoter(a)regNotification(g.noteConst.NOTE_FURNACE_REFRESH,a.update,a)end
function unregNoter(a)removeNotification(g.noteConst.NOTE_FURNACE_REFRESH,a)end
function _creatEventTb(a)
local b={}
b["Panel_2"]=function()if a.onClick then a:onClick()end end
b["Button_start"]=function()if a.onClick then a:onClick()end end
b["Image_explain_bg2"]=function()if a.onClick then a:onClick()end end
return b
end
function _creatEventSoundTb(a)
local b={}
b["Panel_2"]=2
b["Button_start"]=2
b["Image_explain_bg2"]=2
return b
end
function onClick(a)
if a.status==2 then
local b=function(b)
if b and next(b)then
a.proxy:produceItem(a.item,a.index,b[1])
end
end
local c={}
for d,e in ipairs(a.item.dbItem["furnace_gift"..a.item.progress_rank])do
table.insert(c,e)
end
local f={cb=b,rewards={c},item=a.item}
g.moduleManager.open(g.panelNameConst.furnaceItemChoosePanel,f)
elseif a.status==4 then
a.proxy:receiveItem(a.item,a.index)
end
end end)
_R("game/modules/furnace/component/FurnaceIconEffect",function(...) module(...,_SM"halidom.main.component.HalidomIconEffect",_PS)UIEffectUtil=require"ui.UIEffectUtil"
function setDbInfo(a,b,c)if b.furnaces_effect then local d=b.furnaces_effect_pos a:addEffectDown(b.furnaces_effect[2],ccp(d[2][1],d[2][2]))end if b.spine_id then a.icon=g.spineSpriteManager:getLihuiSprite(b.spine_id)a:setSize(a.icon:getContentSize())else a.icon=ImageView:create()a.icon:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,b.big_pic))a:setSize(a.icon:getSize())end a:addChild(a.icon)if b.furnaces_self_effect then local e=b.furnaces_effect_pos a:addEffectUp(b.furnaces_self_effect,ccp(e[2][1],e[2][2]))end if b.spine_other then local f=b.spine_other a.spine_other=g.spineSpriteManager:getEffectSprite(f,f)a:addChild(a.spine_other)a.spine_other:playAnimation(f,true)end a.info=b end
if not _patchedRecheck4FurnaceIconV1 then _patchedRecheck4FurnaceIconV1=true function addEffectUp(a,b,c)if not b then return end local d={type=g.modelConst.MT_NORMALEFFECT,motion_id=b,path="furnaces_treasures/"}a.effectSpriteUp=g.actionDisplayManager:getActionSprite(d)if a.effectSpriteUp then a:addNode(a.effectSpriteUp)if c then a.effectSpriteUp:setPosition(c)end a.effectSpriteUp:play()end end function addEffectDown(a,b,c)if not b then return end local d={type=g.modelConst.MT_NORMALEFFECT,motion_id=b,path="furnaces_treasures/"}a.effectSpriteDown=g.actionDisplayManager:getActionSprite(d)if a.effectSpriteDown then a:addNode(a.effectSpriteDown)if c then a.effectSpriteDown:setPosition(c)end a.effectSpriteDown:play()end end end end)
_R("game/modules/furnace/component/FurnaceItemGroupChooseCell",function(...) module(...,_SM"bag.components.itemGroupChoosePanel.ItemGroupChooseCell",_PS)
function ctor(a)
super.super.ctor(a)
a._panel=g.baseJsonUI:new("UI_furnaces_treasures_item_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:setTouchEnabled(false)
a.imageIcon=a._panel:getUIByName("Image_icon")
a._imageChoose=a._panel:getUIByName("Image_choose")
a.labelNum=a._panel:getUIByName("Label_num")
g.util.addLabelStroke(a.labelNum)
end
function setData(a,b,c)
super.super.setData(a,b,c)
a.data=b
a.data.index=c
a.index=c
a.id=b.id
a._item=b.item
a.hrs=b.hrs
a:_update()
end
function _update(a)
a._imageChoose:setVisible(a.id==a.index)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if a._item then
a._icon=g.priceIconFactory:createIconByTable(a._item,g.priceTypeConst.TYPE_5,false)
a.labelNum:setText(string.format("%s/%s%s",a._item[3],a.hrs,lang("hour")))
else
a._icon=a:_creatIconPlus()
a.labelNum:setText("")
end
a.imageIcon:addChild(a._icon)
end end)
_R("game/modules/furnace/component/FurnaceItemGroupChooseFromCell",function(...) module(...,_SM"bag.components.itemGroupChoosePanel.ItemGroupChooseFromCell",_PS)
function ctor(a)
super.super.ctor(a)
a._panel=g.baseJsonUI:new("UI_furnaces_treasures_ChooseItem_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:setTouchEnabled(false)
a._icon=a._panel:getUIByName("Image_icon")
a._imageChoose=a._panel:getUIByName("Image_choose")
a._imageChooseBg=a._panel:getUIByName("Image_chooseBg")
a._imageLock=a._panel:getUIByName("Image_chooseLock")
a._imageLock:setTouchEnabled(true)
a._labelName=a._panel:getUIByName("Label_item")
a._labelNum=a._panel:getUIByName("Label_num")
g.util.addLabelStroke(a._labelNum)
a._panel:addEvent({Image_chooseBg=function()
a:onClick()
end,Image_chooseLock=function()
if a.limit then g.alertSuspend:showAlert(a.limit..lang("translate_2491"))end
end})
a._panel:addTouchBeginSoundMap({Image_chooseBg=g.soundConst.SOUND_UI_NORMAL_CLICK,Image_chooseLock=g.soundConst.SOUND_UI_NORMAL_CLICK})
end
function checkUnique(a,b)
if a.limit2 and next(a.limit2)then
for c,d in pairs(a.limit2)do
if b[1]==d[1]and b[2]==d[2]then
return false
end
end
end
return true
end
function onClick(a)
if a:checkUnique(a._item)then
sendNotification(g.noteConst.NOTE_ITEM_GROUP_CHOOSE_SELECT,a.index)
else
g.alertSuspend:showAlert(lang("translate_3480"))
end
end
function setData(a,b,c)
super.super.setData(a,b,c)
a.data=b
a.index=c
a.limit=b.limit
a.limit2=b.limit2
a.id=b.id
a._item=b.item and{b.item[2],b.item[3],b.item[4]}
a._hrs=b.item and b.item[1]/60
a:_update()
end
function _update(a)
if a.limit and a.limit>g.mainData.userdata.level then
a._imageLock:setVisible(true)
a._imageChooseBg:setTouchEnabled(false)
a._imageChoose:setVisible(false)
else
a._imageLock:setVisible(false)
a._imageChooseBg:setTouchEnabled(true)
a._imageChoose:setVisible(a.id==a.index)
end
if a._item then
local b=g.priceIconFactory:createIconByTable(a._item,g.priceTypeConst.TYPE_5,false,2,false,true)
a._icon:addChild(b)
a._labelNum:setText(string.format("%s/%s%s",a._item[3],a._hrs,lang("hour")))
a._labelName:setText(g.priceIconFactory:getPriceNameByTypeAndID(a._item[1],a._item[2]))
a._labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(a._item[1],a._item[2]))))
if a:checkUnique(a._item)then
a._labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(a._item[1],a._item[2]))))
g.util:shader(a._panel,0,true)
else
a._labelName:setColor(ccc3(191,191,191))
g.util:shader(a._panel,1,true)
end
end
end end)
_R("game/modules/furnace/component/FurnaceLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_10.png"
}
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_list_cell")
a.img_red=a.panel:getUIByName("Image_red")
a.img_slot=a.panel:getUIByName("Image_slot")
a.img_choose=a.img_red
a.img_equip=a.panel:getUIByName("Image_explain_bg")
a.labelStatus=a.panel:getUIByName("Label_collecting")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.img_red:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
regNotification(g.noteConst.NOTE_FURNACE_REFRESH,a.setStatus,a)
end
_B(_M,"createTabEvent",2659,"createTabSound",1990)
function setData(a,b,c)
super.setData(a,b,c)
a._data=g.mainData.furnaceData.furnaceMap[b]
a:setStatus()
end
function setStatus(a)
a._iconSize=100
local b=ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality or 8))
a.img_slot:ignoreContentAdaptWithSize(false)
a.imageIndex=1
if a._data.isActivate==true then
else
a.imageIndex=a.imageIndex+2
end
a:updateIcon()
a.img_slot:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,a._data.dbItem.small_pic[a.imageIndex]))
a.img_equip:setVisible(true)
if not a._data.isActivate then
a.labelStatus:setText(lang("ui_2028"))
a.labelStatus:setColor(ccc3(0xff,0xff,0xff))
g.util.addLabelStroke(a.labelStatus,ccc3(0x9e,0x29,0x1b))
elseif a._data:haveFinished()then
a.labelStatus:setText(lang("armRecuit_3"))
a.labelStatus:setColor(ccc3(0x42,0xcd,0x46))
g.util.addLabelStroke(a.labelStatus,ccc3(0x13,0x47,0x03))
elseif a._data:haveHoleToProduce()then
a.labelStatus:setText(lang("ui_4089"))
a.labelStatus:setColor(ccc3(0xff,0xd8,0x20))
g.util.addLabelStroke(a.labelStatus,ccc3(0x89,0x38,0x10))
else
a.labelStatus:setText(lang("ui_4090"))
a.labelStatus:setColor(ccc3(0xff,0xc8,0x5c))
g.util.addLabelStroke(a.labelStatus,ccc3(0x9e,0x29,0x1b))
end
a.img_red:setVisible(a:checkRedPoint())
end
function updateIcon(a)
if a.selected then
a.imageIndex=a.imageIndex+(a.imageIndex%2)
else
a.imageIndex=a.imageIndex-((a.imageIndex+1)%2)
end
a.img_slot:loadTexture(string.format("%sfurnaces_treasures/%s.png",g.resPathConst.UiSource,a._data.dbItem.small_pic[a.imageIndex]))
end
_B(_M,"checkRedPoint",651)
function setSelected(a)
a.selected=true
a:updateIcon()
sendNotification(g.noteConst.NOTE_FURNACE_ICON_SELECTED,a._data)
end
function cancelSelected(a)a.selected=false a:updateIcon()end
function dispose(a)
removeNotification(g.noteConst.NOTE_FURNACE_REFRESH,a)
a._data=nil
super.dispose(a)
end end)
_R("game/modules/furnace/component/attr/FurnaceAdvanceAttrItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_attrs_cell2")
a.labelName=a.panel:getUIByName("Label_attrName")
a.labelAttr1=a.panel:getUIByName("Label_attr")
a.labelAttr2=a.panel:getUIByName("Label_attrAfter")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=b[1]
local d=b[2]or 0
local e=b[3]
a.labelAttr1:setText(g.databaseManager.affixReader:getShowValue(c,d))
if not e then
a.labelAttr2:setText("")
else
a.labelAttr2:setText(g.databaseManager.affixReader:getShowValue(c,e))
if e>d then
a.labelAttr2:setColor(ccc3(0x42,0xcd,0x46))
else
a.labelAttr2:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a.labelName:setText(g.databaseManager.affixReader:getName(c))
end
_B(_M,"createInstance",239) end)
_R("game/modules/furnace/component/attr/FurnaceAdvanceOkAttrItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_UpgradeSucess_cell")
a.label1=a.panel:getUIByName("Label_attrName1")
a.label2=a.panel:getUIByName("Label_attrBefore1")
a.label3=a.panel:getUIByName("Label_attrAfter1")
a.label4=a.panel:getUIByName("Label_num1")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"createInstance",239) end)
_R("game/modules/furnace/component/attr/FurnaceMainAttrDetailCell",function(...) module(...,_SM"bingfu.main.components.attr.BingFuMainAttrDetailCell",_PS)
function init(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_attr_in")
a.panel_title=a.panel:getUIByName("Panel_title")
a.label_title=a.panel:getUIByName("Label_skill")
g.util.addLabelStroke(a.label_title,ccc3(0x42,0x1f,0x1b))
a:addChild(a.panel)
end
function setTitle(a,b)a.label_title:setText(b)end
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xFF,0xF8,0xd0))
e:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(140)
f:addChild(e)
return f
end end)
_R("game/modules/furnace/component/attr/FurnaceMainGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_furnaces_treasures_skill_cell")
a:addChild(a.panel)
a.labelDes=a.panel:getUIByName("Label_skill_des")
a.labelTitle=a.panel:getUIByName("Label_skill")
g.util.addLabelStroke(a.labelTitle,ccc3(0x42,0x1f,0x1b))
a:setSize(a.panel:getSize())
end
function setDes(a,b)a.labelDes:setText(b)end
function setTitle(a,b)a.labelTitle:setText(b)end
_B(_M,"createInstance",239) end)
