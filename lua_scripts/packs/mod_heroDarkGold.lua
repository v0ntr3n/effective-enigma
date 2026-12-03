local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroDarkGold/HeroDarkGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
HeroDarkGoldAttrItemGift=_RM"heroDarkGold.component.HeroDarkGoldAttrItemGift"
HeroDarkGoldAttrItemAttr=_RM"heroDarkGold.component.HeroDarkGoldAttrItemAttr"
HeroDarkGoldAttrItemCost=_RM"heroDarkGold.component.HeroDarkGoldAttrItemCost"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_darkGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
end
function _onAttr(a)
a.listView:removeAllItems()
local b=HeroDarkGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
local c=HeroDarkGoldAttrItemGift:new()
c:setData({a.args["gift_id"],rank=a.args.rank})
a.listView:pushBackCustomItem(c)
end
function _onCost(a)
a.listView:removeAllItems()
local b=HeroDarkGoldAttrItemCost:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.heroDarkGoldAttrPanel end end)
_R("game/modules/heroDarkGold/HeroDarkGoldJieItem",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_icon_armature=nil
_B(_M,"dispose",224,"ctor",2323)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_hero_darkGold_eight_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._labelAttr={{},{},{},{},{},{},{},{}}
a._panelAttr={}
a._imageDark={}
a._imageLight={}
for b=1,8 do
a._imageDark[b]=a._panel:getUIByName("Image_dark"..b)
a._imageLight[b]=a._panel:getUIByName("Image_light"..b)
a._imageLight[b]:setVisible(false)
a._panelAttr[b]=a._panel:getUIByName("Panel_attr"..b)
a._panelAttr[b]:setVisible(false)
a._labelAttr[b][1]=a._panel:getUIByName("Label_attr"..b)
a._labelAttr[b][2]=a._panel:getUIByName("Label_attr"..b..b)
g.util.addLabelStroke(a._labelAttr[b][1],ccc3(0,0,0))
g.util.addLabelStroke(a._labelAttr[b][2],ccc3(0,0,0))
end
end
_B(_M,"setData",4030)
function updateLayout(a,b)
if a._icon_armature then
a._icon_armature:removeFromParentAndCleanup(true)
end
a._icon_armature=nil
if not a._data then
if b then
a._panelAttr[b]:setVisible(false)
end
return
end
local c=false
for d=1,2 do
local e=a._data[d]
local f=a._labelAttr[a.index][d]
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
a._panelAttr[a.index]:setVisible(c)
end
_B(_M,"setImageBallGray",3414,"createInstance",239) end)
_R("game/modules/heroDarkGold/HeroDarkGoldNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemGift=_RM"heroDarkGold.component.HeroDarkGoldAttrItemGift"
HeroGoldAttrItemSkill=_RM"heroDarkGold.component.HeroDarkGoldAttrItemSkill"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"dispose",3920,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_darkGold_preview")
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
for e,f in ipairs(a.heroInfo["record"]["darkGold_gift"])do
table.insert(d,f[2])
end
c:setData(d)
a.listView:pushBackCustomItem(c)
local h=""
local i=nil
if a.heroInfo:isDarkGoldMax()then
h=a.heroInfo:getName()
i=a.heroInfo:getLihuiId()
else
local j=a.heroInfo["record"]["darkGold_id"]
local k=g.databaseManager.heroReader:getRowById(j)
h=k["name"]
i=k["lh_id"]
end
a.label_heroname:setText(h)
local l=ccc3(g.qualityColourConst.getColourByQualityId(8))
a.label_heroname:setColor(l)
a:addLihuiSprite(i)
end
_B(_M,"addLihuiSprite",5754)
function getName(a)return g.panelNameConst.heroDarkGoldNewHeroPanel end end)
_R("game/modules/heroDarkGold/HeroDarkGoldOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3227)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_anjin2"))
local b=a.heroInfo["darkGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_2303")
a.labelName1:setText(string.format(c,b-1))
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
_B(_M,"getName",421) end)
_R("game/modules/heroDarkGold/HeroDarkGoldPanel",function(...) module(...,_SU"tierPromotion.BaseHeroTierGoldPanel",_PS)
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroDarkGoldUtil=_RM"heroDarkGold.HeroDarkGoldUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RM"hero.HeroProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
HeroGoldJieItem=_RM"heroDarkGold.HeroDarkGoldJieItem"
_showDarkGoldMoraleAndMaxTip=true
is_level_up=nil
select_level=nil
POSITION_BURST8=POSITION_BURST8_DARK
_heroMode="dark_gold"
_utilField="HeroDarkGoldUtil"
_simpleOperate=true
_useDarkBurst=true
_jieHintEffectName="anjinTX_dianliangtishi"
_resList={
"common/anjinTX_fazhen",
"common/anjinTX_dianliangxunhuan",
"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1",
"common/anjinTX_dianliangtishi",
}
_configNumKey="hero_darkGold_number"
_rankField="darkGold_rank"
_levelField="darkGold_level"
_isMaxMethod="isDarkGoldMax"
_getRankLevelMethod="getDarkGoldRankAndLevel"
_getNextRankLevelMethod="getNextDarkGoldRankAndLevel"
_prereqMaxMethod="isGoldMax"
_getNextGiftMethod="getNextDarkGoldGift"
_giftFmtLangKey="translate_2332"
_maxLevelLangKey="ui_3892"
_levelFmtLangKey="translate_2307"
_upBtnLangKey="translate_2329"
_allAttrsField="gold_attrs_all"
_specialAttrLangKey="translate_2327"
_condMaxLangKey="translate_2324"
_condPrereqLangKey="translate_2334"
_showOkMethod="showUpDarkGoldOkPanel"
_onButtonUpMethod="onButtonDarkGold"
_sendUpMethod="sendUpDarkGold"
_okPanelNameKey="heroDarkGoldOkPanel"
_yulanPanelNameKey="heroDarkGoldNewHeroPanel"
_attrPanelNameKey="heroDarkGoldAttrPanel"
_attrGiftMapField="darkGold_giftMap"
function getJsonName(a)return"UI_hero_darkGold_main"end
function getName(a)return g.panelNameConst.heroDarkGoldPanel end
_B(_M,"showUpDarkGoldOkPanel",135,"onButtonDarkGold",131)
function _getUpReader(a)
if a.heroInfo.isProtagonist then
return g.databaseManager.protagonistDarkGoldUpReader
end
return g.databaseManager.heroDarkGoldUpReader
end
function _initModeExtraUI(a)
for b=1,3 do
a["image_rank"..b]=a._panel:getUIByName("Image_stone"..b)
a["panel_rank"..b]=a._panel:getUIByName("Panel_effect"..b)
end
for c=1,a.heroInfo["darkGold_rank"]do
a.UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,a["panel_rank"..c])
end
a.UIEffectUtil:playArmature("anjinTX_fazhen",nil,ccp(0,0),1,a._panel:getUIByName("Panel_spine"))
end
function _updateNonCtgRankIcons(a,b)
for c=1,3 do
local d=b>=c
a["image_rank"..c]:setVisible(d)
a["item_jie"..c]:setVisible(not d)
end
end
function _formatExtraAllAttrSuffix(a,b,c,d)
local e=a._showDarkGoldMoraleAndMaxTip and string.format(lang("translate_2331"),d.morale)or""
local f=(a._showDarkGoldMoraleAndMaxTip and b==c[1]*c[2])and lang("translate_2843")or""
return e,f
end
function _checkEvolveLimit(a,b)
local c=a:_getUpReader():getRowById(a.heroInfo.darkGold_level_index+1).progress_level
if a.heroInfo.evolve_level<c then
b(false)
a.label_gold_condition:setText(string.format(lang("translate_2333"),c))
return false
end
return true
end
function _onRankEffectAfter45(a,b)
local c=a.heroInfo["darkGold_rank"]
a["item_jie"..c]:setVisible(false)
a["image_rank"..c]:setVisible(true)
a.UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,b)
end end)
_R("game/modules/heroDarkGold/HeroDarkGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData.userdata.currentConfig["hero_darkGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k
if b.record.isProtagonist==1 then
k=g.databaseManager.protagonistDarkGoldUpReader:getRowById(j)
else
k=g.databaseManager.heroDarkGoldUpReader:getRowById(j)
end
local l=k["gold_attrs"]or{}
for m,n in pairs(l)do
a:_addValue(n[1],n[2],f)
end
a:_addValue(9999999,k.morale,f)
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
_R("game/modules/heroDarkGold/component/HeroDarkGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroGoldUtil=_RM"heroDarkGold.HeroDarkGoldUtil"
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
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroDarkGold/component/HeroDarkGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_darkGold_attr2")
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
local e
if a.data.heroInfo.isProtagonist then
e=g.databaseManager.protagonistDarkGoldUpReader:getRowById(a.rank*8+d)
else
e=g.databaseManager.heroDarkGoldUpReader:getRowById(a.rank*8+d)
end
local f=a.rank
if d==8 then
f=f+1
end
a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d%8))
a["_lblItemName"..d]:setText(g.itemFactory:getRecord(e.cost1[1][2]).name)
a["_lblNum"..d]:setText("×"..e.cost1[1][3])
end
local h=g.databaseManager.heroDarkGoldUpReader:getRowById(a.rank*8+8)
a["_lblItemName9"]:setText(g.itemFactory:getRecord(h.cost2[1][2]).name)
a["_lblNum9"]:setText("×"..h.cost2[1][3])
end
_B(_M,"createInstance",239) end)
_A("game/modules/heroDarkGold/component/HeroDarkGoldAttrItemGift","game/modules/bingShu/component/BingShuAdvanceRankAttrItemGift")
_R("game/modules/heroDarkGold/component/HeroDarkGoldAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d=nil
if c:isDarkGoldMax()then
d={com_atk=c["record"]["com_atk"],angry_atk=c["record"]["angry_atk"]}
else
local e=c["record"]["darkGold_id"]
local f=g.databaseManager.heroReader:getRowById(e)
d={com_atk=f["com_atk"],angry_atk=f["angry_atk"]}
end
a:_initSkill(d)
end end)
