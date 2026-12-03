local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroPurpleGold/HeroPurpleGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
HeroPurpleGoldAttrItemGift=_RM"heroPurpleGold.component.HeroPurpleGoldAttrItemGift"
HeroPurpleGoldAttrItemAttr=_RM"heroPurpleGold.component.HeroPurpleGoldAttrItemAttr"
HeroPurpleGoldAttrItemCost=_RM"heroPurpleGold.component.HeroPurpleGoldAttrItemCost"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_purplegold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
end
function _onAttr(a)
a.listView:removeAllItems()
local b=HeroPurpleGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
local c=HeroPurpleGoldAttrItemGift:new()
c:setData({a.args["gift_id"],rank=a.args.rank})
a.listView:pushBackCustomItem(c)
end
function _onCost(a)
a.listView:removeAllItems()
local b=HeroPurpleGoldAttrItemCost:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.heroPurpleGoldAttrPanel end end)
_R("game/modules/heroPurpleGold/HeroPurpleGoldJieItem",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_icon_armature=nil
_B(_M,"dispose",996)
function removeRes(a)
for b=1,8 do
g.assetManager:removeRes("common/fushi_"..b)
end
end
function loadRes(a)
for b=1,8 do
g.assetManager:loadRes("common/fushi_"..b)
end
end
function ctor(a,b,c)
super.ctor(a,b,c)
a:loadRes()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_hero_purplegold_eight_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panelEffect=a._panel:getUIByName("Panel_effectspecialized")
a._labelAttr={{},{},{},{},{},{},{},{}}
a._panelAttr={}
a._imageDark={}
a._imageLight={}
a.stoneH={}
a.stoneL={}
a.effect={}
for b=1,8 do
a._imageDark[b]=a._panel:getUIByName("Image_dark"..b)
a._imageLight[b]=a._panel:getUIByName("Image_light"..b)
a._imageLight[b]:setVisible(false)
a._panelAttr[b]=a._panel:getUIByName("Panel_attr"..b)
a._panelAttr[b]:setVisible(false)
a._labelAttr[b][1]=a._panel:getUIByName("Label_attr"..b)
a._labelAttr[b][2]=a._panel:getUIByName("Label_attr"..b..b)
a._labelAttr[b][3]=a._panel:getUIByName("Label_attr"..b..b..b)
a._labelAttr[b][4]=a._panel:getUIByName("Label_attr"..b..b..b..b)
g.util.addLabelStroke(a._labelAttr[b][1],ccc3(0,0,0))
g.util.addLabelStroke(a._labelAttr[b][2],ccc3(0,0,0))
g.util.addLabelStroke(a._labelAttr[b][3],ccc3(0,0,0))
g.util.addLabelStroke(a._labelAttr[b][4],ccc3(0,0,0))
a.stoneH[b]=UIEffectUtil:playArmature("fushi_"..b,"fushi_H_"..b,ccp(0,0),1,a._panelEffect,0,nil,nil,1.0)
a.stoneL[b]=UIEffectUtil:playArmature("fushi_"..b,"fushi_L_"..b,ccp(0,0),1,a._panelEffect,0,nil,nil,1.0)
a.effect[b]=UIEffectUtil:playArmature("fushi_"..b,"fushi_TX_"..b,ccp(0,0),1,a._panelEffect,0,nil,nil,1.0)
end
a._panel:getUIByName("Panel_dark"):setVisible(false)
a._panel:getUIByName("Panel_light"):setVisible(false)
end
_B(_M,"setData",4030)
function setHide(a)
for b=1,8 do
a.stone[b]:setVisible(false)
end
end
_B(_M,"updateLayout",7829)
function setImageBallGray(a,b,c)
a.stoneL[c]:setOpacity(not b and 255 or 0)
a.stoneH[c]:setOpacity(b and 255 or 0)
end
function setChosen(a,b,c)
if c then
a.effect[c]:setOpacity(b and 255 or 0)
else
for d=1,8 do
a.effect[d]:setOpacity(b and 255 or 0)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroPurpleGold/HeroPurpleGoldNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemGift=_RM"heroPurpleGold.component.HeroPurpleGoldAttrItemGift"
HeroGoldAttrItemSkill=_RM"heroPurpleGold.component.HeroPurpleGoldAttrItemSkill"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"dispose",3920,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_purplegold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a.label_heroname=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
if(not a.heroInfo["isProtagonist"])then
local b=HeroGoldAttrItemSkill:new()
b:setData(a.heroInfo)
a.listView:pushBackCustomItem(b)
end
local c=HeroGoldAttrItemGift:new()
local d={}
for e,f in ipairs(a.heroInfo["record"]["purpleGold_gift"])do
table.insert(d,f[2])
end
c:setData(d)
a.listView:pushBackCustomItem(c)
local h=""
local i=nil
if a.heroInfo:isPurpleGoldMax()then
h=a.heroInfo:getName()
i=a.heroInfo:getLihuiId()
else
local j=a.heroInfo["record"]["purpleGold_id"]
local k=g.databaseManager.heroReader:getRowById(j)
h=k["name"]
i=k["lh_id"]
end
a.label_heroname:setText(h)
local l=ccc3(g.qualityColourConst.getColourByQualityId(9))
a.label_heroname:setColor(l)
a:addLihuiSprite(i)
end
_B(_M,"addLihuiSprite",5754)
function getName(a)return g.panelNameConst.heroPurpleGoldNewHeroPanel end end)
_R("game/modules/heroPurpleGold/HeroPurpleGoldOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3227)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_zijin2"))
local b=a.heroInfo["purpleGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_2702")
a.labelName1:setText(string.format(c,b-1))
a.labelName2:setText(string.format(c,b))
local d=a.heroInfo:getPurpleGoldGift()
a.haveGift=true
local e=g.databaseManager.herogiftReader:getRowById(d)
a.label_unlock:setText(e["name"])
a.label_des:setText(" ")
a.des=e["des"]
a.attr_add={}
for f=1,4 do
local h=a[string.format("label_attrName%s",f)]
local i=a[string.format("label_attrBefore%s",f)]
local j=a[string.format("label_attrAfter%s",f)]
local k=a[string.format("label_num%s",f)]
local l=a[string.format("image_point%s",f)]
local m=a[string.format("image_add%s",f)]
local n=a.attr_after[f]
if n then
local o=n[1]
local p=g.databaseManager.affixReader:getName(o)
local q=a.attr_before[o]or 0
local r=n[2]
h:setText(p)
i:setText(q)
j:setText(r)
k:setText(0)
a.attr_add[f]=r-q
l:setVisible(true)
m:setVisible(true)
else
h:setText("")
i:setText("")
j:setText("")
k:setText("")
l:setVisible(false)
m:setVisible(false)
end
end
end
_B(_M,"getName",426) end)
_R("game/modules/heroPurpleGold/HeroPurpleGoldPanel",function(...) module(...,_SU"tierPromotion.BaseHeroTierGoldPanel",_PS)
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroPurpleGoldUtil=_RM"heroPurpleGold.HeroPurpleGoldUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RM"hero.HeroProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"
is_level_up=nil
select_level=nil
_heroMode="purple"
_utilField="HeroPurpleGoldUtil"
_hasBottle=true
_hasMoWang=true
_dimMusicVolume=true
_bagChangeSyncOperate=true
_jieItemScale=0.8
_strokeQualityThreshold=9
_resList={
"common/zijin_baoshiTX",
"common/zijin_xuanwoTX",
"common/zijinpingTX_yan",
"common/zijin_mowangTX1",
"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1",
"common/fushi_xin",
}
_configNumKey="hero_purpleGold_number"
_rankField="purpleGold_rank"
_levelField="purpleGold_level"
_isMaxMethod="isPurpleGoldMax"
_getRankLevelMethod="getPurpleGoldRankAndLevel"
_getNextRankLevelMethod="getNextPurpleGoldRankAndLevel"
_prereqMaxMethod="isGoldMax"
_getNextGiftMethod="getNextPurpleGoldGift"
_giftFmtLangKey="translate_2705"
_maxLevelLangKey="ui_4094"
_levelFmtLangKey="translate_2704"
_upBtnLangKey="ui_3399"
_upReaderKey="heroPurpleGoldUpReader"
_allAttrsField="gold_attrs_all"
_specialAttrLangKey="ui_3583"
_condMaxLangKey="translate_2699"
_condPrereqLangKey="translate_2706"
_setCanUpMethod="setCanPurpleGoldUp"
_showOkMethod="showUpPurpleGoldOkPanel"
_onButtonUpMethod="onButtonPurpleGold"
_sendUpMethod="sendUpPurpleGold"
_okPanelNameKey="heroPurpleGoldOkPanel"
_yulanPanelNameKey="heroPurpleGoldNewHeroPanel"
_attrPanelNameKey="heroPurpleGoldAttrPanel"
_attrGiftMapField="purpleGold_giftMap"
function getJsonName(a)return"UI_hero_purplegold_main"end
function getName(a)return g.panelNameConst.heroPurpleGoldPanel end
_B(_M,"setCanPurpleGoldUp",697,"showUpPurpleGoldOkPanel",135,"onButtonPurpleGold",131)
function _initModeExtraUI(a)
a.image_itemBg=a._panel:getUIByName("Image_item_bg")
a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")
a.label_bottle=a._panel:getUIByName("Label_exp")
g.util.addLabelStroke(a.label_bottle,ccc3(0x89,0x38,0x10))
a.panel_bottle=a._panel:getUIByName("Image_panel")
a.button_back=a._panel:getUIByName("Button_back")
for b=1,3 do
a._panel:getUIByName("Image_stone"..b):setVisible(false)
a["panel_rank"..b]=a._panel:getUIByName("Panel_effect"..b)
a["image_rankBg"..b]=a.UIEffectUtil:playArmature("zijin_xuanwoTX",nil,ccp(74,70),1,a["panel_rank"..b],0,nil,nil,0.8)
a["image_rankBg2"..b]=a._panel:getUIByName("Image_heartbg2_stone"..b)
a["image_rankBg3"..b]=a._panel:getUIByName("Image_heartbg3_stone"..b)
a["image_rank"..b]=a.UIEffectUtil:playArmature("fushi_xin",nil,ccp(74,70),1,a["panel_rank"..b],0,nil,nil,0.9)
end
for c=1,a.heroInfo["purpleGold_rank"]do
a.UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,a["panel_rank"..c],0,nil,nil,0.9)
end
end
function addMoWangTX(a)
a.UIEffectUtil:delayDoCallback(a._panel_hero,60*5,function()
local b=a.heroInfo:getPurpleGoldRankAndLevel()
local c=math.min(3,b+1)
a.UIEffectUtil:playArmature("zijin_mowangTX1","zijin_mowangTX"..c,ccp(0,200),1,a._panel_hero,1,function()
local function b()
a.UIEffectUtil:delayDoCallback(a._panel_hero,60*15,function()
local c=math.min(3,a.heroInfo:getPurpleGoldRankAndLevel()+1)
a.UIEffectUtil:playArmature("zijin_mowangTX1","zijin_mowangTX"..c,ccp(0,200),1,a._panel_hero,1,b)
AudioEngine.playEffectByID(563)
end)
a.UIEffectUtil:delayDoCallback(a._panel_hero,60*11,function()AudioEngine.playEffectByID(562)end)
a.UIEffectUtil:delayDoCallback(a._panel_hero,60*13,function()AudioEngine.playEffectByID(562)end)
end
b()
end)
AudioEngine.playEffectByID(563)
end)
a.UIEffectUtil:delayDoCallback(a._panel_hero,60*1,function()AudioEngine.playEffectByID(562)end)
a.UIEffectUtil:delayDoCallback(a._panel_hero,60*3,function()AudioEngine.playEffectByID(562)end)
end
function _updateNonCtgRankIcons(a,b)
for c=1,3 do
a["image_rank"..c]:setOpacity(b<c and 0 or 255)
a["item_jie"..c]:setVisible(b==c-1)
a["image_rankBg"..c]:setOpacity(b<c-1 and 255 or 0)
a["image_rankBg2"..c]:setVisible(b>=c)
a["image_rankBg3"..c]:setVisible(b==c-1)
end
end
function _formatExtraAllAttrSuffix(a,b,c,d)
local e=string.format(lang("translate_2885"),d.purpleGold_morale)
local f=(b==c[1]*c[2])and lang("translate_2844")or""
return e,f
end
function _checkEvolveLimit(a,b)
local c=g.databaseManager.heroPurpleGoldUpReader:getRowById(a.heroInfo.purpleGold_level_index+1).progress_level
if a.heroInfo.evolve_level<c then
b(false)
a.label_gold_condition:setText(string.format(lang("translate_2333"),c))
return false
end
return true
end
function _onRankEffectAfter45(a,b)
local c=a.heroInfo["purpleGold_rank"]
a["item_jie"..c]:setVisible(false)
a["image_rank"..c]:setOpacity(255)
a.UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,b,0,nil,nil,0.9)
end
function onBottle(a)
AudioEngine.playEffectByID(2)
a.bottleState=2
a:setCanOperate(false)
a.effect:playAnimation(a.doudongName,false)
if a.smokeScale*100>=20 then
a.smoke:setVisible(true)
a.smoke:playAnimation("zijinpingTX_yanwu"..a.smokeId.."_doudong",false)
else
a.smoke:setVisible(false)
end
a.UIEffectUtil:delayDoCallback(a.panel_bottle,30,function()
if a.smokeScale*100>=100 then
a.effect:playAnimation("pen",false)
a.UIEffectUtil:delayDoCallback(a.panel_bottle,30,function()
a.bottleState=1
a:updateSmoke()
AudioEngine.playEffectByID(561)
a.UIEffectUtil:playArmature("zijinpingTX_yan",nil,ccp(-360,230),1,a.panel_bottle,1,function()
a:onButtonPurpleGold()
end)
end)
a.bottleState=3
else
a:setCanOperate(true)
a.bottleState=1
a:onButtonPurpleGold()
a.effect:playAnimation("daiji",true)
if a.smokeScale*100<20 then
a.smoke:setVisible(false)
else
a.smoke:setVisible(true)
a.smoke:playAnimation("zijinpingTX_yanwu"..a.smokeId.."_changtai",true)
end
end
end)
end
function createEventTable(a)
local b=super.createEventTable(a)
b["Image_panel"]=function()a:onBottle()end
return b
end end)
_R("game/modules/heroPurpleGold/HeroPurpleGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData.userdata.currentConfig["hero_purpleGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=g.databaseManager.heroPurpleGoldUpReader:getRowById(j)
local l=k["gold_attrs"]or{}
for m,n in pairs(l)do
a:_addValue(n[1],n[2],f)
end
a:_addValue(9999999,k.purpleGold_morale,f)
local o=k["gold_attrs_all"]or{}
for p,q in pairs(o)do
a:_addValue(q[1],q[2],f)
end
end
local r={}
for s,t in pairs(f)do
f[s]=math.floor(t)
local u={}
u[1]=s
u[2]=math.floor(t)
table.insert(r,u)
end
local v=function(a,b)
return a[1]<=b[1]
end
table.sort(r,v)
return r,f
end
_B(_M,"_addValue",2891) end)
_R("game/modules/heroPurpleGold/component/HeroPurpleGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroGoldUtil=_RM"heroPurpleGold.HeroPurpleGoldUtil"
_B(_M,"ctor",152,"initLayout",3891)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d=b.heroInfo:getShowBaseAttr()
local e,f=HeroGoldUtil:getAttr(b.heroInfo,b["rank"]-1,0)
local h=HeroGoldUtil:getAttr(b.heroInfo,b["rank"],0)
for i=1,5 do
local j=h[i]
local k=a.panel:getUIByName("Image_jiantou"..i+2)
local l=a.panel:getUIByName("Label_attr_name"..i)
local m=a.panel:getUIByName("Label_attr_before"..i)
local n=a.panel:getUIByName("Label_attr_after"..i)
if j then
local o=j[1]
local p=j[2]
local q
if o==9999999 then
q=lang("ui_3583")
else
q=g.databaseManager.affixReader:getName(o)
end
l:setText(q)
m:setText(f[o]or 0)
n:setText(p)
k:setVisible(true)
else
l:setText("")
m:setText("")
n:setText("")
k:setVisible(false)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroPurpleGold/component/HeroPurpleGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_purplegold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)
end
a._lblItemName9=a.panel:getUIByName("Label_attr_before9")
a._lblNum9=a.panel:getUIByName("Label_attr_afte9")
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
for d=1,8 do
local e=g.databaseManager.heroPurpleGoldUpReader:getRowById(a.rank*8+d)
local f=a.rank
if d==8 then
f=f+1
end
a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d%8))
a["_lblItemName"..d]:setText(g.itemFactory:getRecord(e.cost1[1][2]).name)
a["_lblNum"..d]:setText("×"..e.cost1[1][3])
end
local h=g.databaseManager.heroPurpleGoldUpReader:getRowById(a.rank*8+8)
a["_lblItemName9"]:setText(g.itemFactory:getRecord(h.cost2[1][2]).name)
a["_lblNum9"]:setText("×"..h.cost2[1][3])
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroPurpleGold/component/HeroPurpleGoldAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_purplegold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
function setData(a,b)
local c=0
local d=150
local e=#b
for f=e,1,-1 do
local h=b[f]
local i,j="ecd7b7",ccc3(0xec,0xd7,0xb7)
local k=g.databaseManager.herogiftReader:getRowById(h)
local l=a:_creatLabelName(j,k["name"])
a._container:addChild(l)
local m=k.des or lang("heroFormation_2")
str1=string.format(lang("translate_2707"),b.rank or f,i,m)
local n=g.stringUtil.getShowStrLen(m)
local o=150
if n>o then
local p=string.sub(m,1,g.stringUtil.getLenByShowLen2(m,o))
local q=string.sub(m,g.stringUtil.getLenByShowLen2(m,o)+1)
str1=string.format(lang("translate_3047"),b.rank or f,i,p,i,q)
end
local r=a:_creatLabelDes(str1)
a._container:addChild(r)
c=c+r:getTextHeight()+7
l:setPosition(ccp(35,c))
r:setPosition(ccp(d,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local s=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+s))
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
_R("game/modules/heroPurpleGold/component/HeroPurpleGoldAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d=nil
if c:isPurpleGoldMax()then
d={com_atk=c["record"]["com_atk"],angry_atk=c["record"]["angry_atk"]}
else
local e=c["record"]["purpleGold_id"]
local f=g.databaseManager.heroReader:getRowById(e)
d={com_atk=f["com_atk"],angry_atk=f["angry_atk"]}
end
a:_initSkill(d)
end end)
