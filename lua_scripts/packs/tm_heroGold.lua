local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _RT=_P.rt
_R("game/game_TM/modules_TM/heroGold/HeroGoldOkPanel",function(...) module(...,seeall("game.game_TM.modules_TM.heroFormation.component.HeroProgressOkPanel"),_PS)
_B(_M,"parseArgs",4116)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_tupochenggong"))
local b=a.heroInfo["gold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_1777")
a.labelName1:setText(string.format(c,a.rank_before or(b-1)))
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
_BT(_M,"getName",424) end)
_R("game/game_TM/modules_TM/heroGold/HeroGoldPanel",function(...) module(...,_SM"heroGold.HeroGoldPanel",_PS)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
HeroGoldUtil=_RT"heroGold.HeroGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RT"hero.HeroProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
HeroGoldJieItem=_RT"heroGold.HeroGoldJieItem"
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_hero_gold_main")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel_hero=a._panel:getUIByName("Panel_wujianglihui")
a._lb_heroname=a._panel:getUIByName("Label_heroname")
a._btn_auto=a._panel:getUIByName("Button_auto")
a._btn_auto:setVisible(false)
a._btn_accept=a._panel:getUIByName("Button_achievement")
a._btn_accept:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_complete=a._panel:getUIByName("Button_achievement_finish")
a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")
a.panel_item1=a._panel:getUIByName("Panel_item1")
a.panel_item2=a._panel:getUIByName("Panel_item2")
a.label_level_before=a._panel:getUIByName("Label_level_before")
a.label_level_after=a._panel:getUIByName("Label_level_after")
a.label_gold_condition=a._panel:getUIByName("Label_tipe")
a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")
a.label_gift_name=a._panel:getUIByName("Label_gift_name")
a.label_gift_des=a._panel:getUIByName("Label_gift_des")
a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")
a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")
a.label_attr_all=a._panel:getUIByName("Label_attrs_all")
a.label_condition=a._panel:getUIByName("Label_condition")
a.image_eight=a._panel:getUIByName("Image_eight")
for b=1,4 do
a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)
a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)
a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)
end
a.panel_jie=a._panel:getUIByName("Panel_eight")
for c=1,8 do
a["panel_up_jie"..c]=a._panel:getUIByName("Panel_eight"..c)
end
for d=1,3 do
a["image_rank"..d]=a._panel:getUIByName("Image_stone"..d)
a["panel_rank"..d]=a._panel:getUIByName("Panel_effect"..d)
end
local e=g.spineSpriteManager:getEffectSprite("shengjin_fushi","shengjin_fushi",1)
e:setAnchorPoint(ccp(0.5,0.5))
e:playAnimation("FUSHI",true)
a._panel:getUIByName("Panel_spine"):addChild(e)
a._spine_bg=e
for f=1,a.heroInfo["gold_rank"]do
local h=a["panel_rank"..f]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",ccp(100,120),1,h)
end
UIEffectUtil:playArmature("UI_renwushengjinTX_changjing",nil,ccp(0,0),1,a._panel:getUIByName("Panel_efect_bg"))
end
function addResourceUI(a,b)
if(a._resourcesUI==nil)then
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,18201}})
end
end
function updateMaterials(a)
if(a.heroInfo:isGoldMax())then
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
a.label_condition:setText("")
return
end
local b=function(a,b)
local c=g.itemFactory_TM:getRecord(a)
local d=c["link"]or{}
local e=""
if#d>0 then
e=lang("translate_1763")
for f,h in pairs(d)do
local i=g.databaseManager.linkConfigDBReader:getRowById(h)
e=e..i["name"]
if f<#d then
e=e.."、"
end
end
e=string.format(lang("translate_1764"),e,b,c["name"])
end
return e
end
local c=g.mainData_TM.userdata.currentConfig["hero_gold_number"]
local d=a.heroInfo.gold_rank*c[2]+a.select_level
local e=a.heroInfo["record"]["gold_data_id"][d]
local f=false
local h=false
local i=false
if e then
local j=g.databaseManager_TM.heroGoldUpReader:getRowById(e)
local k=j["cost1"]
if k and k[1]then
local l=ccc3(0xce,0xba,0xad)
if k[1][1]==g.priceTypeConst.ITEM then
local m,n=k[1][2],k[1][3]
a["slot_item1"]:addContent(m)
local o=g.mainData_TM.bagData:getNumByTempId(m)
if(o<n)then
l=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num1:setText(string.format("%s/%s",o,n))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
end
a.label_num1:setColor(l)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
local p=j["cost2"]
if p and p[1]then
local q=ccc3(0xce,0xba,0xad)
local r,s=p[1][2],p[1][3]
a["slot_item2"]:addContent(r)
local t=g.mainData_TM.bagData:getNumByTempId(r)
if(t<s)then
q=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num2:setText(string.format("%s/%s",t,s))
a["panel_item2"]:setVisible(true)
a.label_num2:setVisible(true)
a.label_num2:setColor(q)
local u=g.itemFactory_TM:getRecord(r)
local v=u["link"]or{}
if#v>0 then
local w=b(r,s)
a.label_condition:setText(w)
h=true
end
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
local x=j["achievement"]
local y=j["progress_level"]
local z=j["break_level"]
local A=j["jewel_star"]
local B=j["copy_id"]
local C=j["dota_id"]
local D=j["godarm_monster_id"]
local E=""
if x then
E=g.databaseManager.achievementReader:getRowById(x)["name"]
elseif B then
local F=g.databaseManager.copyChapterReader:getCopyChapterInfoById(B)
local G=F["chapterName"]
E=string.format(lang("translate_1765"),G)
elseif C then
E=string.format(lang("translate_1766"),C)
elseif D then
E=string.format(lang("translate_1767"),D)
elseif y then
E=string.format(lang("translate_1768"),y)
elseif z then
E=string.format(lang("translate_1769"),z)
elseif A then
E=string.format(lang("translate_1770"),A)
end
if string.len(E)>0 then
a.label_condition:setText(E)
elseif not(f or h)then
a.label_condition:setText("")
end
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
if a.select_level==a.heroInfo.gold_level+1 then
if i then
a._btn_complete:setTitleText(lang("ui_203"))
else
a._btn_complete:setTitleText(lang("ui_1763"))
end
end
end
function updateDes(a)
if(a.heroInfo:isGoldMax())then
a.label_gold_condition:setText(lang("translate_1747"))
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["hero_gold_limit"]
if(a.heroInfo.awake_rank>=b[1]and a.heroInfo.upgrade_level>=b[2])then
if a.select_level>a.heroInfo["gold_level"]+1 then
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
a._btn_auto:setVisible(false)
else
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(true)
a._btn_auto:setVisible(true)
end
a.label_gold_condition:setText("")
else
local c=string.format(lang("translate_1796"),b[1],b[2])
a.label_gold_condition:setText(c)
a._btn_accept:setVisible(false)
a._btn_complete:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
function showUpGoldOkPanelQuick(a,b)
local c={}
c["heroInfo"]=a.heroInfo
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=HeroGoldUtil:getAttr(a.heroInfo,a.heroInfo.gold_rank,a.heroInfo.gold_level)
c["rank_before"]=b
g.moduleManager.open(g.panelNameConst_TM.heroGoldOkPanel,c)
a:setCanOperate(true)
end
function onButtonGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.heroInfo.gold_rank
local b=function()
a:updateValue()
a:updateJieItem()
a:updateLihuiSprite()
end
local c=nil
c=function()
if(a.heroInfo.gold_level~=0)then
a.select_level=a.heroInfo["gold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.heroInfo["gold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",ccp(100,120),1,d)
end
else
a.select_level=a.heroInfo["gold_level"]+1
for e=a.rank_before+1,a.heroInfo["gold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",ccp(100,120),1,f)
end
a:playUpRankEffect(function()
a:showUpGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendUpGoldQuick(a.heroInfo,c)then
a:setCanOperate(false)
end
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_achievement"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch4"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch5"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch6"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch7"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch8"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_achievement"]=function()a:onButtonAccept()end
b["Button_achievement_finish"]=function()a:onButtonGold()end
b["Button_auto"]=function()a:onButtonGoldQuick()end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelItem1()end
b["Panel_item2"]=function()a:onPanelItem2()end
b["Panel_effect1"]=function()a:onPanelAttr(1)end
b["Panel_effect2"]=function()a:onPanelAttr(2)end
b["Panel_effect3"]=function()a:onPanelAttr(3)end
b["Panel_touch1"]=function()a:onPanelLevel(1)end
b["Panel_touch2"]=function()a:onPanelLevel(2)end
b["Panel_touch3"]=function()a:onPanelLevel(3)end
b["Panel_touch4"]=function()a:onPanelLevel(4)end
b["Panel_touch5"]=function()a:onPanelLevel(5)end
b["Panel_touch6"]=function()a:onPanelLevel(6)end
b["Panel_touch7"]=function()a:onPanelLevel(7)end
b["Panel_touch8"]=function()a:onPanelLevel(8)end
return b
end end)
