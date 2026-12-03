local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt
_R("game/game_TM/modules_TM/heroPurpleGold/HeroPurpleGoldOkPanel",function(...) module(...,seeall("game.game_TM.modules_TM.heroFormation.component.HeroProgressOkPanel"),_PS)
_B(_M,"parseArgs",4116)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_zijin2"))
local b=a.heroInfo["purpleGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_2702")
a.labelName1:setText(string.format(c,a.rank_before or(b-1)))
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
_BT(_M,"getName",426) end)
_R("game/game_TM/modules_TM/heroPurpleGold/HeroPurpleGoldPanel",function(...) module(...,_SM"heroPurpleGold.HeroPurpleGoldPanel",_PS)
_M=getfenv(1)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
HeroPurpleGoldUtil=_RT"heroPurpleGold.HeroPurpleGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RT"hero.HeroProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
HeroPurpleGoldJieItem=_RT"heroPurpleGold.HeroPurpleGoldJieItem"
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_hero_purplegold_main")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel_hero=a._panel:getUIByName("Panel_wujianglihui")
a._lb_heroname=a._panel:getUIByName("Label_heroname")
a._btn_auto=a._panel:getUIByName("Button_auto")
a._btn_auto:setVisible(true)
a._btn_complete=a._panel:getUIByName("Button_achievement_finish")
a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_complete:setVisible(false)
a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")
a.panel_item1=a._panel:getUIByName("Panel_item1")
a.panel_item2=a._panel:getUIByName("Panel_item2")
a.image_itemBg=a._panel:getUIByName("Image_item_bg")
a.label_level_before=a._panel:getUIByName("Label_level_before")
a.label_level_after=a._panel:getUIByName("Label_level_after")
a.label_gold_condition=a._panel:getUIByName("Label_tipe")
a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")
a.label_gift_name=a._panel:getUIByName("Label_gift_name")
a.label_gift_des=a._panel:getUIByName("Label_gift_des")
a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")
a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")
a.label_attr_all=a._panel:getUIByName("Label_attrs_all")
a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")
a.label_bottle=a._panel:getUIByName("Label_exp")
g.util.addLabelStroke(a.label_bottle,ccc3(0x89,0x38,0x10))
a.panel_bottle=a._panel:getUIByName("Image_panel")
a.button_back=a._panel:getUIByName("Button_back")
for b=1,5 do
a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)
a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)
a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)
end
for c=1,3 do
a._panel:getUIByName("Image_stone"..c):setVisible(false)
a["panel_rank"..c]=a._panel:getUIByName("Panel_effect"..c)
a["image_rankBg"..c]=UIEffectUtil:playArmature("zijin_xuanwoTX",nil,ccp(74,70),1,a["panel_rank"..c],0,nil,nil,0.8)
a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)
a["image_rankBg3"..c]=a._panel:getUIByName("Image_heartbg3_stone"..c)
a["image_rank"..c]=UIEffectUtil:playArmature("fushi_xin",nil,ccp(74,70),1,a["panel_rank"..c],0,nil,nil,0.9)
end
for d=1,a.heroInfo["purpleGold_rank"]do
local e=a["panel_rank"..d]
UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,e,0,nil,nil,0.9)
end
end
function setCanPurpleGoldUp(a,b)
if b then
local c=g.mainData_TM.userdata.currentConfig["hero_purpleGold_number"]
local d=a.select_level==c[2]
a._btn_complete:setVisible(d)
a.panel_item1:setVisible(d)
a.panel_item2:setVisible(d)
a.image_itemBg:setVisible(d)
a.panel_bottle:setVisible(not d)
a.label_bottle:setVisible(not d)
a.img_bottleEnd:setVisible(not d)
a._btn_auto:setVisible(true)
else
a._btn_complete:setVisible(false)
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a.image_itemBg:setVisible(false)
a.panel_bottle:setVisible(false)
a.label_bottle:setVisible(false)
a.img_bottleEnd:setVisible(false)
a._btn_auto:setVisible(false)
end
end
function updateAttrValue(a)
if a.heroInfo:isPurpleGoldMax()then
a:updateAttrLayer()
a.label_attr_all:setText("")
else
local b,c=a.heroInfo:getNextPurpleGoldRankAndLevel()
if b>=g.mainData_TM.userdata.currentConfig["hero_purpleGold_number"][1]then
a.label_level_after:setText(lang("ui_4094"))
elseif a.select_level==8 then
a.label_level_after:setText(string.format(lang("translate_2704"),a.heroInfo["purpleGold_rank"]+1,0))
else
a.label_level_after:setText(string.format(lang("translate_2704"),b,a.select_level))
end
local d=g.mainData_TM.userdata.currentConfig["hero_purpleGold_number"]
local e=a.heroInfo.purpleGold_rank*d[2]+a.select_level
local f=g.databaseManager_TM.heroPurpleGoldUpReader:getRowById(e)
local h=f["gold_attrs_all"]or{}
if#h>0 then
a.panel_attr_before:setVisible(false)
a.panel_attr_after:setVisible(false)
local i=lang("translate_1773")
local j=#h
for k,l in pairs(h)do
local m=g.databaseManager.affixReader:getName(l[1])
i=i..m..": "..l[2]
if k<j then
i=i.."\n"
end
end
a.label_attr_all:setText(i)
local n,o=a.heroInfo:getPurpleGoldRankAndLevel()
local p,q=HeroPurpleGoldUtil:getAttr(a.heroInfo,n,o)
a.attrMap_before=q
local r,s=a.heroInfo:getNextPurpleGoldRankAndLevel()
local t=HeroPurpleGoldUtil:getAttr(a.heroInfo,r,s)
a.attrMap_after=t
else
a:updateAttrLayer()
end
end
end
function setCanOperate(a,b)
if b==nil then return end
a.isCanOperate=b
a._btn_complete:setTouchEnabled(b)
a.button_back:setTouchEnabled(b)
a.panel_bottle:setTouchEnabled(b)
a._btn_auto:setTouchEnabled(b)
end
function showUpPurpleGoldOkPanelQuick(a,b)
local c={}
c["heroInfo"]=a.heroInfo
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=HeroPurpleGoldUtil:getAttr(a.heroInfo,a.heroInfo.purpleGold_rank,a.heroInfo.purpleGold_level)
c["rank_before"]=b
g.moduleManager.open(g.panelNameConst_TM.heroPurpleGoldOkPanel,c)
a:setCanOperate(true)
end
function onButtonPurpleGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.heroInfo.purpleGold_rank
local b=function(b)
a:updateValue()
a:updateJieItem()
a:updateLihuiSprite()
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local c=function()
if a.heroInfo.purpleGold_level~=0 then
a.select_level=a.heroInfo["purpleGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.heroInfo["purpleGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,d,0,nil,nil,0.9)
end
else
a.select_level=a.heroInfo["purpleGold_level"]+1
for e=a.rank_before+1,a.heroInfo["purpleGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,f,0,nil,nil,0.9)
end
for g=1,3 do
local h=a.heroInfo.purpleGold_rank-1
if h<g then
a["image_rank"..g]:setOpacity(0)
else
a["image_rank"..g]:setOpacity(255)
end
a["item_jie"..g]:setVisible(h==g-1)
a["image_rankBg"..g]:setOpacity(h<g-1 and 255 or 0)
a["image_rankBg2"..g]:setVisible(h>=g)
a["image_rankBg3"..g]:setVisible(h==g-1)
end
a:playUpRankEffect(function()
a:showUpPurpleGoldOkPanelQuick(a.rank_before)
b(true)
end)
end
end
if a._proxy:sendUpPurpleGoldQuick(a.heroInfo,c)then
a:setCanOperate(false)
else
a:setCanOperate(true)
end
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_achievement_finish"]=function()a:onButtonPurpleGold()end
b["Button_auto"]=function()a:onButtonPurpleGoldQuick()end
b["Image_panel"]=function()a:onBottle()end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelItem1()end
b["Panel_item2"]=function()a:onPanelItem2()end
b["Panel_effect1"]=function()a:onPanelAttr(1)end
b["Panel_effect2"]=function()a:onPanelAttr(2)end
b["Panel_effect3"]=function()a:onPanelAttr(3)end
return b
end end)
_R("game/game_TM/modules_TM/heroPurpleGold/HeroPurpleGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData_TM.userdata.currentConfig["hero_purpleGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=g.databaseManager_TM.heroPurpleGoldUpReader:getRowById(j)
local l=k["gold_attrs"]or{}
for m,n in pairs(l)do
a:_addValue(n[1],n[2],f)
end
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
_R("game/game_TM/modules_TM/heroPurpleGold/component/HeroPurpleGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroGoldUtil=_RT"heroPurpleGold.HeroPurpleGoldUtil"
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
l:setPositionY(l:getPositionY()-15*i)
m:setPositionY(m:getPositionY()-15*i)
n:setPositionY(n:getPositionY()-15*i)
k:setPositionY(k:getPositionY()-15*i)
end
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a.panel:getUIByName("Image_title1"):setVisible(false)
end
_B(_M,"createInstance",239) end)
