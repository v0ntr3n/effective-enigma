local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroColorGold/HeroColorGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
HeroColorGoldAttrItemAttr=_RM"heroColorGold.component.HeroColorGoldAttrItemAttr"
HeroColorGoldAttrItemCost=_RM"heroColorGold.component.HeroColorGoldAttrItemCost"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_colorGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
end
function _onAttr(a)
a.listView:removeAllItems()
local b=HeroColorGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
function _onCost(a)
a.listView:removeAllItems()
local b=HeroColorGoldAttrItemCost:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.heroColorGoldAttrPanel end end)
_R("game/modules/heroColorGold/HeroColorGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",5341,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341,"getName",417,"dispose",224,"initDes",4872) end)
_R("game/modules/heroColorGold/HeroColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",5912,"initLayout",8077,"createEventTable",7105,"createTabSound",1979,"updateUI",7696,"updateGift",8273,"updateLimit",7086,"getName",418) end)
_R("game/modules/heroColorGold/HeroColorGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",5526,"initLayout",8008,"createEventTable1",5655,"createTabSound1",4368,"createEventTable2",4111,"createTabSound2",3610,"resetGift",6858,"onIcon",5658,"updateUI",7657,"getName",419) end)
_R("game/modules/heroColorGold/HeroColorGoldNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemSkill=_RM"heroColorGold.component.HeroColorGoldAttrItemSkill"
HeroColorGoldAttrItemGift=_RM"heroColorGold.component.HeroColorGoldAttrItemGift"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"dispose",3920,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_colorGold_preview")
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
local c=HeroColorGoldAttrItemGift:new()
c:setHeroInfo({record=a.heroInfo.record,colorGoldGifts={}})
a.listView:pushBackCustomItem(c)
local d=""
local e=nil
if a.heroInfo:isColorGoldMax()then
d=a.heroInfo:getName()
e=a.heroInfo:getLihuiId()
else
local f=a.heroInfo["record"]["colorGold_id"]
local h=g.databaseManager.heroReader:getRowById(f)
d=h["name"]
e=h["lh_id"]
end
a.label_heroname:setText(d)
local i=ccc3(g.qualityColourConst.getColourByQualityId(10))
a.label_heroname:setColor(i)
a:addLihuiSprite(e)
end
_B(_M,"addLihuiSprite",5754)
function getName(a)return g.panelNameConst.heroColorGoldNewHeroPanel end end)
_R("game/modules/heroColorGold/HeroColorGoldOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3227)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))
local b=a.heroInfo["colorGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_3131")
a.labelName1:setText(string.format(c,b-1))
a.labelName2:setText(string.format(c,b))
a.panel_gift:setVisible(false)
a.attr_add={}
for d=1,4 do
local e=a[string.format("label_attrName%s",d)]
local f=a[string.format("label_attrBefore%s",d)]
local h=a[string.format("label_attrAfter%s",d)]
local i=a[string.format("label_num%s",d)]
local j=a[string.format("image_point%s",d)]
local k=a[string.format("image_add%s",d)]
local l=a.attr_after[d]
if l then
local m=l[1]
local n=g.databaseManager.affixReader:getName(m)
local o=a.attr_before[m]or 0
local p=l[2]
e:setText(n)
f:setText(o)
h:setText(p)
i:setText(0)
a.attr_add[d]=p-o
j:setVisible(true)
k:setVisible(true)
else
e:setText("")
f:setText("")
h:setText("")
i:setText("")
j:setVisible(false)
k:setVisible(false)
end
end
end
_B(_M,"getName",420) end)
_R("game/modules/heroColorGold/HeroColorGoldPanel",function(...) module(...,_SU"tierPromotion.BaseHeroTierGoldPanel",_PS)
heroInfo=nil
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroColorGoldUtil=_RM"heroColorGold.HeroColorGoldUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RM"hero.HeroProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
is_level_up=nil
select_level=nil
_heroMode="ctg"
_utilField="HeroColorGoldUtil"
_argsIsTable=true
_invokeCallbackOnDispose=true
_bagChangeSyncOperate=true
_strokeAttrLabels=true
_floatPanelThree=true
_strokeQualityThreshold=9
_cost1BaseColor=ccc3(0xff,0xff,0xff)
_resList={
"common/hero_colorgold_effect",
"common/zijin_xuanwoTX",
"common/zijinpingTX_yan",
"common/zijin_mowangTX1",
"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1",
"common/fushi_xin",
}
_giftChangeNoteKey="COLOR_GOLD_GIFT_CHANGE"
_open2RecordField="hero_colorGold_open2"
_open3RecordField="hero_colorGold_open3"
_rankEffectName="hero_colorgold_effect"
_rankEffectPos=ccp(75,76)
_rankEffectScale=1.1
_configNumKey="hero_colorGold_number"
_rankField="colorGold_rank"
_levelField="colorGold_level"
_isMaxMethod="isColorGoldMax"
_getRankLevelMethod="getColorGoldRankAndLevel"
_getNextRankLevelMethod="getNextColorGoldRankAndLevel"
_maxLevelLangKey="ui_4383"
_levelFmtLangKey="translate_3133"
_upReaderKey="heroColorGoldUpReader"
_coinField="colorGold_cost_coin"
_giftPointField="colorGold_gift_point"
_allAttrsField="colorGold_all_atts"
_specialAttrLangKey="translate_3134"
_condMaxLangKey="translate_3135"
_condPrereqLangKey="translate_3165"
_giftRedPointMethod="isColorGoldGiftRedPoint"
_setCanUpMethod="setCanColorGoldUp"
_showOkMethod="showUpColorGoldOkPanel"
_onButtonUpMethod="onButtonColorGold"
_sendUpMethod="sendToColorGold"
_okPanelNameKey="heroColorGoldOkPanel"
_yulanPanelNameKey="heroColorGoldNewHeroPanel"
_attrPanelNameKey="heroColorGoldAttrPanel"
_giftPanelNameKey="heroColorGoldGiftPanel"
function getJsonName(a)return"UI_hero_colorGold_main"end
function getName(a)return g.panelNameConst.heroColorGoldPanel end
_B(_M,"setCanColorGoldUp",697,"showUpColorGoldOkPanel",135,"onButtonColorGold",131) end)
_R("game/modules/heroColorGold/HeroColorGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData.userdata.currentConfig["hero_colorGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=g.databaseManager.heroColorGoldUpReader:getRowById(j)
local l=k["colorGold_atts"]or{}
for m,n in pairs(l)do
a:_addValue(n[1],n[2],f)
end
local o=k["colorGold_all_atts"]or{}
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
_R("game/modules/heroColorGold/component/HeroColorGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroColorGoldUtil=_RM"heroColorGold.HeroColorGoldUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_colorGold_attr")
a.panel:getUIByName("Image_title1"):setVisible(false)
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=HeroColorGoldUtil:getAttr(b.heroInfo,b["rank"]-1,0)
local f=HeroColorGoldUtil:getAttr(b.heroInfo,b["rank"],0)
for h=1,5 do
local i=f[h]
local j=a.panel:getUIByName("Image_jiantou"..h+2)
local k=a.panel:getUIByName("Label_attr_name"..h)
local l=a.panel:getUIByName("Label_attr_before"..h)
local m=a.panel:getUIByName("Label_attr_after"..h)
if i then
local n=i[1]
local o=i[2]
local p
if n==9999999 then
p=lang("translate_3134")
a.panel:getUIByName("Image_title1"):setVisible(true)
a.panel:getUIByName("Image_deco3"):setVisible(true)
a.panel:getUIByName("Image_deco4"):setVisible(true)
else
p=g.databaseManager.affixReader:getName(n)
end
k:setText(p)
l:setText(e[n]or 0)
m:setText(o)
j:setVisible(true)
else
k:setText("")
l:setText("")
m:setText("")
j:setVisible(false)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroColorGold/component/HeroColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",7690)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.heroInfo=b.heroInfo
for d=1,12 do
local e=a.rank
local f
f=g.databaseManager.heroColorGoldUpReader:getRowById(a.rank*12+d)
if d==12 then
e=e+1
end
a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),e,d%12))
a["_lblItemName"..d]:setText(g.itemFactory:getRecord(f.cost1[1][2]).name)
a["_lblNum"..d]:setText("×"..f.cost1[1][3])
if d%6==0 then
a["_lblItemName"..(12+d/6)]:setText(g.itemFactory:getRecord(f.cost2[1][2]).name)
a["_lblNum"..(12+d/6)]:setText("×"..f.cost2[1][3])
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroColorGold/component/HeroColorGoldAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a.imageTitle=a.panel:getUIByName("Image_title")
a.imageTitle:loadTexture("jsonUI/publicSource/word/public_word_caijin_tianfu.png")
a._container=a.panel:getUIByName("Panel_container")
end
function setHeroInfo(a,b)
local c=0
local d=150
local e=b.record.colorGold_gift[#b.record.colorGold_gift]
local f=b.colorGoldGifts[e]and b.colorGoldGifts[e]>0
local h=g.databaseManager.heroColorGoldGiftReader:getRowById(e)
local i=h.name
local j=string.format("%sheroColorGold/%s.png",g.resPathConst.Icon,h.icon)
local k=g.databaseManager.herogiftReader:getRowById(h.giftid[1]).des
local l,m=a:_getColor(f)
local n=a:_creatLabelName(m,i)
a._container:addChild(n)
str1=string.format("<><tp=1,c=%s,fs=22,>%s@|",l,k)
local o=a:_creatLabelDes(str1)
a._container:addChild(o)
c=c+o:getTextHeight()+7
n:setPosition(ccp(35,c))
o:setPosition(ccp(d,c))
c=c+3
a.titlePanel:setPositionY(c)
local p=a:_createIcon(j,c-100)
local q=10
local r=c+a.titlePanel:getSize().height+q
if r<200 then r=200 end
a:setSize(CCSize(a.panel:getSize().width,r))
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"_createIcon",5243,"createInstance",239,"_getColor",4515) end)
_R("game/modules/heroColorGold/component/HeroColorGoldAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d=nil
if c:isColorGoldMax()then
d={com_atk=c["record"]["com_atk"],angry_atk=c["record"]["angry_atk"]}
else
local e=c["record"]["colorGold_id"]
local f=g.databaseManager.heroReader:getRowById(e)
d={com_atk=f["com_atk"],angry_atk=f["angry_atk"]}
end
a:_initSkill(d)
end end)
