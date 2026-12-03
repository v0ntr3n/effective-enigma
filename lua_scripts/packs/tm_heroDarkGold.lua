local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt
_R("game/game_TM/modules_TM/heroDarkGold/HeroDarkGoldOkPanel",function(...) module(...,seeall("game.game_TM.modules_TM.heroFormation.component.HeroProgressOkPanel"),_PS)
_B(_M,"parseArgs",4116)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_anjin2"))
local b=a.heroInfo["darkGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_2303")
a.labelName1:setText(string.format(c,a.rank_before or(b-1)))
a.labelName2:setText(string.format(c,b))
local d=a.heroInfo:getDarkGoldGift()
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
_BT(_M,"getName",421) end)
_R("game/game_TM/modules_TM/heroDarkGold/HeroDarkGoldPanel",function(...) module(...,_SM"heroDarkGold.HeroDarkGoldPanel",_PS)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
HeroDarkGoldUtil=_RT"heroDarkGold.HeroDarkGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RT"hero.HeroProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
HeroGoldJieItem=_RT"heroDarkGold.HeroDarkGoldJieItem"
_showDarkGoldMoraleAndMaxTip=false
function initLayout(a)
super.initLayout(a)
a._btn_auto=a._panel:getUIByName("Button_auto")
a._btn_auto:setVisible(false)
end
function updateDes(a)super.updateDes(a)a._btn_auto:setVisible(a._btn_complete:isVisible())end
_B(_M,"createTabSound",2588)
function createEventTable(a)
local b=super.createEventTable(a)
b["Button_auto"]=function()a:onButtonDarkGoldQuick()end
return b
end
function showUpDarkGoldOkPanelQuick(a,b)
local c={}
c["heroInfo"]=a.heroInfo
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=HeroDarkGoldUtil:getAttr(a.heroInfo,a.heroInfo.darkGold_rank,a.heroInfo.darkGold_level)
c["rank_before"]=b
g.moduleManager.open(g.panelNameConst.heroDarkGoldOkPanel,c)
a:setCanOperate(true)
end
function onButtonDarkGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.heroInfo.darkGold_rank
local b=function()
a:updateValue()
a:updateJieItem()
a:updateLihuiSprite()
a:updateMaterials()
end
local c=function()
if a.heroInfo.darkGold_level~=0 then
a.select_level=a.heroInfo["darkGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.heroInfo["darkGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,d)
end
else
a.select_level=a.heroInfo["darkGold_level"]+1
for e=a.rank_before+1,a.heroInfo["darkGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,f)
end
for h=1,3 do
if a.heroInfo.darkGold_rank-1<h then
a["image_rank"..h]:setVisible(false)
a["item_jie"..h]:setVisible(true)
else
a["image_rank"..h]:setVisible(true)
a["item_jie"..h]:setVisible(false)
end
end
if a._amature then
a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)
a._amature=nil
end
local i=g.mainData.userdata.currentConfig["hero_darkGold_number"]
a.heroInfo:setDarkGoldRankAndLevel(a.heroInfo["darkGold_rank"]-1,i[2]-1)
a:updateJieItem()
a.heroInfo:setDarkGoldRankAndLevel(a.heroInfo["darkGold_rank"]+1,0)
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendUpDarkGoldQuick(a.heroInfo,c)then
a:setCanOperate(false)
end
end end)
_R("game/game_TM/modules_TM/heroDarkGold/HeroDarkGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData_TM.userdata.currentConfig["hero_darkGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k
if b.record.isProtagonist==1 then
k=g.databaseManager_TM.protagonistDarkGoldUpReader:getRowById(j)
else
k=g.databaseManager_TM.heroDarkGoldUpReader:getRowById(j)
end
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
_R("game/game_TM/modules_TM/heroDarkGold/component/HeroDarkGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroGoldUtil=_RT"heroDarkGold.HeroDarkGoldUtil"
_B(_M,"ctor",152,"initLayout",3890)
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
q=lang("translate_2327")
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
