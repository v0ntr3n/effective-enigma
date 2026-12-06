local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt
_R("game/game_TM/modules_TM/heroColorGold/HeroColorGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",5341,"initLayout",6490,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)
_BT(_M,"getName",417)
_B(_M,"dispose",224)
_BT(_M,"initDes",4872) end)
_R("game/game_TM/modules_TM/heroColorGold/HeroColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RT"hero.HeroProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",5912,"initLayout",8077,"createEventTable",7105,"createTabSound",1979) _BT(_M,"updateUI",7696,"updateGift",8273,"updateLimit",7086)
_BT(_M,"getName",418) end)
_R("game/game_TM/modules_TM/heroColorGold/HeroColorGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RT"hero.HeroProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",5526,"initLayout",8008)
_BT(_M,"createEventTable1",5655)
_B(_M,"createTabSound1",4368,"createEventTable2",4111,"createTabSound2",3610)
_BT(_M,"resetGift",6858,"onIcon",5658)
_BT(_M,"updateUI",7657)
_BT(_M,"getName",419) end)
_R("game/game_TM/modules_TM/heroColorGold/HeroColorGoldOkPanel",function(...) module(...,seeall("game.game_TM.modules_TM.heroFormation.component.HeroProgressOkPanel"),_PS)
_B(_M,"parseArgs",4116)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))
local b=a.heroInfo["colorGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_3131")
a.labelName1:setText(string.format(c,a.rank_before or(b-1)))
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
_BT(_M,"getName",420) end)
_R("game/game_TM/modules_TM/heroColorGold/HeroColorGoldPanel",function(...) module(...,_SM"heroColorGold.HeroColorGoldPanel",_PS)
_M=getfenv(1)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
HeroColorGoldUtil=_RT"heroColorGold.HeroColorGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RT"hero.HeroProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"initLayout",3184)
function setCanColorGoldUp(a,b)
if b then
local c=g.mainData_TM.userdata.currentConfig["hero_colorGold_number"]
local d=true
a.panel_item1:setVisible(d)
a.image_itemBg:setVisible(d)
a.label_num3:setVisible(not d)
else
a._btn_complete:setVisible(false)
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a.image_itemBg:setVisible(false)
a.panel_bottle:setVisible(false)
a.buttonAuto:setVisible(false)
a.label_num3:setVisible(false)
end
end
_B(_M,"setCanOperate",4512)
function showUpColorGoldOkPanelQuick(a,b)
local c={}
c["heroInfo"]=a.heroInfo
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=HeroColorGoldUtil:getAttr(a.heroInfo,a.heroInfo.colorGold_rank,a.heroInfo.colorGold_level)
c["rank_before"]=b
g.moduleManager.open(g.panelNameConst_TM.heroColorGoldOkPanel,c)
a:setCanOperate(true)
end
function onButtonColorGoldQuick(a)
local b=g.mainData_TM.userdata.currentConfig["hero_colorGold_number"]
local c=a.heroInfo.colorGold_rank*b[2]+a.select_level
if a.heroInfo.record.hero_colorGold_open2==1 and a.heroInfo.record.hero_colorGold_open3<c then
g.alertSuspend:showAlert(lang("ui_666"))
return
end
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.heroInfo.colorGold_rank
local d=function(b)
a:updateValue()
a:updateLihuiSprite(b)
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local e=function()
if a.heroInfo.colorGold_level~=0 then
a.select_level=a.heroInfo["colorGold_level"]+1
a:playUpLevelEffect(d)
for b=a.rank_before+1,a.heroInfo["colorGold_rank"]do
local c=a["panel_rank"..b]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,c,0,nil,nil,1.1)
end
else
for e=a.rank_before+1,a.heroInfo["colorGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,f,0,nil,nil,1.1)
end
for g=1,6 do
if a.heroInfo["colorGold_rank"]<g-1 then
a["image_rankBg3"..g]:setOpacity(255)
elseif a.heroInfo["colorGold_rank"]==g-1 then
a["image_rankBg3"..g]:setOpacity(255*(1-a.heroInfo["colorGold_level"]/12))
else
a["image_rankBg3"..g]:setOpacity(0)
end
end
a.select_level=a.heroInfo["colorGold_level"]+1
d(true)
a:playUpRankEffect(function()
a:showUpColorGoldOkPanelQuick(a.rank_before)
end)
end
end
if a._proxy:sendToColorGoldQuick(a.heroInfo,e)then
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
b["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect4"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect5"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect6"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_level"]=function()a:onButtonColorGold()end
b["Button_auto"]=function()a:onButtonColorGoldQuick()end
b["Button_gift"]=function()
g.moduleManager.open(g.panelNameConst_TM.heroColorGoldGiftPanel,{a.heroInfo})
end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelItem1()end
b["Panel_item2"]=function()a:onPanelItem2()end
b["Panel_effect1"]=function()a:onPanelAttr(1)end
b["Panel_effect2"]=function()a:onPanelAttr(2)end
b["Panel_effect3"]=function()a:onPanelAttr(3)end
b["Panel_effect4"]=function()a:onPanelAttr(4)end
b["Panel_effect5"]=function()a:onPanelAttr(5)end
b["Panel_effect6"]=function()a:onPanelAttr(6)end
return b
end end)
_R("game/game_TM/modules_TM/heroColorGold/HeroColorGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData_TM.userdata.currentConfig["hero_colorGold_number"]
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
_R("game/game_TM/modules_TM/heroColorGold/component/HeroColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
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
a["_lblItemName"..d]:setText(g.itemFactory_TM:getRecord(f.cost1[1][2]).name)
a["_lblNum"..d]:setText("×"..f.cost1[1][3])
if d%6==0 then
a["_lblItemName"..(12+d/6)]:setText(g.itemFactory_TM:getRecord(f.cost2[1][2]).name)
a["_lblNum"..(12+d/6)]:setText("×"..f.cost2[1][3])
end
end
end
_B(_M,"createInstance",239) end)
