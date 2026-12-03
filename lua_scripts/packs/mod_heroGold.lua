local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroGold/HeroGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemGift=_RM"heroGold.component.HeroGoldAttrItemGift"
HeroGoldAttrItemAttr=_RM"heroGold.component.HeroGoldAttrItemAttr"
_B(_M,"ctor",3757)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
local b=HeroGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
local c=HeroGoldAttrItemGift:new()
c:setData({a.args["gift_id"]})
a.listView:pushBackCustomItem(c)
end
function getName(a)return g.panelNameConst.heroGoldAttrPanel end end)
_R("game/modules/heroGold/HeroGoldJieItem",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_icon_armature=nil
_B(_M,"dispose",224,"ctor",2323)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_hero_gold_eight_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_ball=a._panel:getUIByName("Image_one")
a._img_line=a._panel:getUIByName("Image_11")
a._lb_att1=a._panel:getUIByName("Label_attr1")
a._lb_att2=a._panel:getUIByName("Label_attr2")
g.util.addLabelStroke(a._lb_att1,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_att2,ccc3(0,0,0))
end
_B(_M,"setData",3283)
function updateLayout(a)
if a._icon_armature then
a._icon_armature:removeFromParentAndCleanup(true)
end
a._icon_armature=nil
if not a._data then
a._img_line:setVisible(false)
return
end
local b=false
local c=false
for d=1,2 do
local e=a._data[d]
local f=a["_lb_att"..d]
if e then
c=true
local h=g.databaseManager.affixReader:getAffixNameById(e[1])
local i=g.databaseManager.affixReader:getShowValue(e[1],e[2])
local j=h.."  "..i
if a._is_add_all then
j=string.format("%s%s",lang("translate_1060"),j)
end
f:setText(j)
else
f:setText(" ")
end
end
b=c
if a.index==8 then
a._img_ball:setVisible(false)
b=nil
else
a._img_ball:setVisible(true)
end
a._img_line:setVisible(c)
if b then
local k=ccp(a._img_ball:getPosition())
a._icon_armature=CCArmature:create("tishidianliang")
a._icon_armature:setPosition(k)
a._panel:addNode(a._icon_armature)
local l=a._icon_armature:getAnimation()
l:setSpeedScale(0.5)
l:playWithIndex(0,-1,-1,1)
end
end
_B(_M,"setImageBallGray",4218,"createInstance",239) end)
_R("game/modules/heroGold/HeroGoldNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemGift=_RM"heroGold.component.HeroGoldAttrItemGift"
HeroGoldAttrItemSkill=_RM"heroGold.component.HeroGoldAttrItemSkill"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"dispose",3920,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a.label_heroname=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
if(true or not a.heroInfo["isProtagonist"])then
local b=HeroGoldAttrItemSkill:new()
b:setData(a.heroInfo)
a.listView:pushBackCustomItem(b)
end
local c=HeroGoldAttrItemGift:new()
local d={}
for e,f in ipairs(a.heroInfo["record"]["gold_gift"])do
table.insert(d,f[2])
end
c:setData(d)
a.listView:pushBackCustomItem(c)
local h=""
local i=nil
if a.heroInfo:isGoldMax()then
h=a.heroInfo:getName()
i=a.heroInfo:getLihuiId()
else
local j=a.heroInfo["record"]["gold_id"]
local k=g.databaseManager.heroReader:getRowById(j)
h=k["name"]
if a.heroInfo.isProtagonist then
h=a.heroInfo:getName()
end
i=k["lh_id"]
end
a.label_heroname:setText(h)
local l=ccc3(g.qualityColourConst.getColourByQualityId(7))
a.label_heroname:setColor(l)
a:addLihuiSprite(i)
end
_B(_M,"addLihuiSprite",5754)
function getName(a)return g.panelNameConst.heroGoldNewHeroPanel end end)
_R("game/modules/heroGold/HeroGoldOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3227)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_tupochenggong"))
local b=a.heroInfo["gold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_1777")
a.labelName1:setText(string.format(c,b-1))
a.labelName2:setText(string.format(c,b))
local d=a.heroInfo:getGoldGift()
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
_B(_M,"getName",424) end)
_R("game/modules/heroGold/HeroGoldPanel",function(...) module(...,_SU"tierPromotion.BaseHeroTierGoldPanel",_PS)
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroGoldUtil=_RM"heroGold.HeroGoldUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RM"hero.HeroProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
HeroGoldJieItem=_RM"heroGold.HeroGoldJieItem"
is_level_up=nil
select_level=nil
_heroMode="gold"
_utilField="HeroGoldUtil"
_hasAcceptBtn=true
_hasResourceUI=true
_callPanelReady=false
_simpleOperate=true
_refreshMaterialsAfterUp=false
_attrRowCount=4
_lihuiFixedScale=0.8
_resList={
"common/UI_renwushengjinTX_baoshi1",
"common/UI_renwushengjinTX_baoshi2",
"common/UI_renwushengjinTX_changjing",
"common/UI_renwushengjinTX_xingxing",
"heroStar/tishidianliang",
}
_configNumKey="hero_gold_number"
_rankField="gold_rank"
_levelField="gold_level"
_isMaxMethod="isGoldMax"
_getRankLevelMethod="getGoldRankAndLevel"
_getNextRankLevelMethod="getNextGoldRankAndLevel"
_getNextGiftMethod="getNextGoldGift"
_giftFmtLangKey="translate_1774"
_maxLevelLangKey="translate_1771"
_levelFmtLangKey="translate_1772"
_upBtnLangKey="ui_1763"
_upReaderKey="heroGoldUpReader"
_allAttrsField="gold_attrs_all"
_showOkMethod="showUpGoldOkPanel"
_onButtonUpMethod="onButtonGold"
_sendUpMethod="sendUpGold"
_okPanelNameKey="heroGoldOkPanel"
_yulanPanelNameKey="heroGoldNewHeroPanel"
_attrPanelNameKey="heroGoldAttrPanel"
_attrGiftMapField="gold_giftMap"
function getJsonName(a)return"UI_hero_gold_main"end
function getName(a)return g.panelNameConst.heroGoldPanel end
_B(_M,"showUpGoldOkPanel",135,"onButtonGold",131)
function _getCurReaderId(a)
local b=g.mainData.userdata.currentConfig["hero_gold_number"]
local c=a.heroInfo.gold_rank*b[2]+a.select_level
return a.heroInfo["record"]["gold_data_id"][c]
end
function _initModeExtraUI(a)
a.label_condition=a._panel:getUIByName("Label_condition")
a.image_eight=a._panel:getUIByName("Image_eight")
a.panel_jie=a._panel:getUIByName("Panel_eight")
for b=1,8 do
a["panel_up_jie"..b]=a._panel:getUIByName("Panel_eight"..b)
end
for c=1,3 do
a["image_rank"..c]=a._panel:getUIByName("Image_stone"..c)
a["panel_rank"..c]=a._panel:getUIByName("Panel_effect"..c)
end
local d=g.spineSpriteManager:getEffectSprite("shengjin_fushi","shengjin_fushi",1)
d:setAnchorPoint(ccp(0.5,0.5))
d:playAnimation("FUSHI",true)
a._panel:getUIByName("Panel_spine"):addChild(d)
a._spine_bg=d
for e=1,a.heroInfo["gold_rank"]do
a.UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",ccp(100,120),1,a["panel_rank"..e])
end
a.UIEffectUtil:playArmature("UI_renwushengjinTX_changjing",nil,ccp(0,0),1,a._panel:getUIByName("Panel_efect_bg"))
end
function initJieItem(a)
for b=1,8 do
local c=a.HeroGoldJieItem:new()
a["panel_up_jie"..b]:addChild(c,0)
a["item_jie"..b]=c
end
end
function addResourceUI(a,b)
if a._resourcesUI==nil then
a._resourcesUI=a.ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,18201}})
end
end
function _updateNonCtgRankIcons(a,b)
for c=1,3 do
a["image_rank"..c]:setVisible(b<c)
end
end
function updateMaterials(a)
if a.heroInfo:isGoldMax()then
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
a.label_condition:setText("")
return
end
local b=function(a,b)
local c=g.itemFactory:getRecord(a)
local d=c["link"]or{}
local e=""
if#d>0 then
e=lang("translate_1763")
for f,h in pairs(d)do
e=e..g.databaseManager.linkConfigDBReader:getRowById(h)["name"]
if f<#d then e=e.."、"end
end
e=string.format(lang("translate_1764"),e,b,c["name"])
end
return e
end
super.updateMaterials(a)
local c=a:_getCurReaderId()
if not c then return end
local d=g.databaseManager.heroGoldUpReader:getRowById(c)
local e=false
local f,h=d["cost1"],d["cost2"]
if f and f[1]and f[1][1]==g.priceTypeConst.ITEM and a.heroInfo["gold_level"]==7 then
a.label_condition:setText(b(f[1][2],f[1][3]))
e=true
end
if h and h[1]then
local i=g.itemFactory:getRecord(h[1][2])
if#(i["link"]or{})>0 then
a.label_condition:setText(b(h[1][2],h[1][3]))
e=true
end
end
local j=""
if d["achievement"]then
j=g.databaseManager.achievementReader:getRowById(d["achievement"])["name"]
elseif d["copy_id"]then
j=string.format(lang("translate_1765"),g.databaseManager.copyChapterReader:getCopyChapterInfoById(d["copy_id"])["chapterName"])
elseif d["dota_id"]then
j=string.format(lang("translate_1766"),d["dota_id"])
elseif d["godarm_monster_id"]then
j=string.format(lang("translate_1767"),d["godarm_monster_id"])
elseif d["progress_level"]then
j=string.format(lang("translate_1768"),d["progress_level"])
elseif d["break_level"]then
j=string.format(lang("translate_1769"),d["break_level"])
elseif d["jewel_star"]then
j=string.format(lang("translate_1770"),d["jewel_star"])
end
if string.len(j)>0 then
a.label_condition:setText(j)
elseif not e then
a.label_condition:setText("")
end
end
function updateDes(a)
if a.heroInfo:isGoldMax()then
a.label_gold_condition:setText(lang("translate_1747"))
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
else
local b=g.mainData.userdata.currentConfig["hero_gold_limit"]
if a.heroInfo.awake_rank>=b[1]and a.heroInfo.upgrade_level>=b[2]then
if a.select_level>a.heroInfo["gold_level"]+1 then
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
else
local c=a.heroInfo["gold_status"]==0
a._btn_accept:setVisible(c)
a._btn_complete:setVisible(not c)
end
a.label_gold_condition:setText("")
else
a.label_gold_condition:setText(string.format(lang("translate_1796"),b[1],b[2]))
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
end
end
end
function updateJieItem(a)
if a.heroInfo:isGoldMax()then
a.panel_jie:setVisible(false)
return
end
local b=g.mainData.userdata.currentConfig["hero_gold_number"]
local c=a.heroInfo["record"]["gold_data_id"]
local d=a.heroInfo["gold_rank"]*b[2]
for e=1,8 do
local f=a["item_jie"..e]
local h=g.databaseManager.heroGoldUpReader:getRowById(c[d+e])
if e<=a.heroInfo["gold_level"]then
f:setImageBallGray(false)
f:setData({},e)
elseif e==a.select_level then
local i=h["gold_attrs"]
local j=false
if#i<=0 then
i=h["gold_attrs_all"]
j=true
end
f:setData(i,e,j)
f:setImageBallGray(true)
else
f:setData({},e)
f:setImageBallGray(true)
end
end
a.image_eight:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi.png")
end
function playUpLevelEffect(a,b)
local c=a.heroInfo.gold_level
local d=a["panel_up_jie"..c]
local e="UI_renwushengjinTX_xingxing"
local f=8
if c==0 then
e="UI_renwushengjinTX_baoshi1"
f=6
d=a["panel_up_jie8"]
end
AudioEngine.playEffectByID(540)
a.UIEffectUtil:playArmatureOnce(e,nil,ccp(0,0),1,d,1)
a.UIEffectUtil:delayDoCallback(d,f,function()
a.FormationTipUtil:showFcTip()
a:setCanOperate(true)
if b then b()end
end)
end
function playUpRankEffect(a,b)
local c=a["panel_up_jie8"]
AudioEngine.playEffectByID(541)
a.UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_baoshi1",nil,ccp(0,0),1,c,0,function()
local d=a["panel_rank"..a.heroInfo["gold_rank"]]
AudioEngine.playEffectByID(542)
a.UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_baoshi2","UI_renwushengjinTX_baoshi2_juqi",ccp(100,120),1,d,0,function()
if b then b()end
end)
a.UIEffectUtil:delayDoCallback(c,43,function()
a.UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",ccp(100,120),1,d)
end)
end)
a.UIEffectUtil:delayDoCallback(c,6,function()
a.image_eight:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi2.png")
end)
end
function onButtonAccept(a)
a._proxy:onAcceptUpGold(a.heroInfo,function()
a:updateDes()
end)
end
function onPanelLevel(a,b)
if a.heroInfo["gold_level"]>=b then return end
a.select_level=b
a:updateMaterials()
a:updateAttrValue()
a:updateJieItem()
a:updateDes()
end
function createTabSound(a)
local b=super.createTabSound(a)
b["Button_achievement"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,8 do
b["Panel_touch"..c]=g.soundConst.SOUND_CHAT_SEND_BTN
end
return b
end
function createEventTable(a)
local b=super.createEventTable(a)
b["Button_achievement"]=function()a:onButtonAccept()end
for c=1,8 do
b["Panel_touch"..c]=function()a:onPanelLevel(c)end
end
return b
end end)
_R("game/modules/heroGold/HeroGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData.userdata.currentConfig["hero_gold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=e["gold_data_id"][j]
local l=g.databaseManager.heroGoldUpReader:getRowById(k)
local m=l["gold_attrs"]or{}
for n,o in pairs(m)do
a:_addValue(o[1],o[2],f)
end
local p=l["gold_attrs_all"]or{}
for q,r in pairs(p)do
a:_addValue(r[1],r[2],f)
end
end
local s={}
for t,u in pairs(f)do
f[t]=math.floor(u)
local v={}
v[1]=t
v[2]=math.floor(u)
table.insert(s,v)
end
local w=function(a,b)
return a[1]<=b[1]
end
table.sort(s,w)
return s,f
end
_B(_M,"_addValue",2891) end)
_R("game/modules/heroGold/component/HeroGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroGoldUtil=_RM"heroGold.HeroGoldUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d=b.heroInfo:getShowBaseAttr()
local e,f=HeroGoldUtil:getAttr(b.heroInfo,b["rank"]-1,0)
local h=HeroGoldUtil:getAttr(b.heroInfo,b["rank"],0)
for i=1,4 do
local j=h[i]
local k=a.panel:getUIByName("Image_jiantou"..i+2)
local l=a.panel:getUIByName("Label_attr_name"..i)
local m=a.panel:getUIByName("Label_attr_before"..i)
local n=a.panel:getUIByName("Label_attr_after"..i)
if j then
local o=j[1]
local p=j[2]
local q=g.databaseManager.affixReader:getName(o)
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
_R("game/modules/heroGold/component/HeroGoldAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_gift")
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
str1=string.format(lang("translate_2152"),f,i,m)
local n=a:_creatLabelDes(str1)
a._container:addChild(n)
c=c+n:getTextHeight()+7
l:setPosition(ccp(35,c))
n:setPosition(ccp(d,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local o=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+o))
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
_R("game/modules/heroGold/component/HeroGoldAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d=nil
if c:isGoldMax()then
d={com_atk=c["record"]["com_atk"],angry_atk=c["record"]["angry_atk"]}
else
local e=c["record"]["gold_id"]
local f=g.databaseManager.heroReader:getRowById(e)
d={com_atk=f["com_atk"],angry_atk=f["angry_atk"]}
end
a:_initSkill(d)
end end)
