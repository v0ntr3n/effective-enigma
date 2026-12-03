local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroGildGold/HeroGildGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
HeroGildGoldAttrItemAttr=_RM"heroGildGold.component.HeroGildGoldAttrItemAttr"
HeroGildGoldAttrItemCost=_RM"heroGildGold.component.HeroGildGoldAttrItemCost"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gildGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
end
function _onAttr(a)
a.listView:removeAllItems()
local b=HeroGildGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
function _onCost(a)
a.listView:removeAllItems()
local b=HeroGildGoldAttrItemCost:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.heroGildGoldAttrPanel end end)
_R("game/modules/heroGildGold/HeroGildGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",5341,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)
function getName(a)return g.panelNameConst.heroGildGoldChangeRoutePanel end
_B(_M,"dispose",224,"initDes",4872) end)
_R("game/modules/heroGildGold/HeroGildGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",5912)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gildGold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
function createEventTable(a)
local b={}
b["Button_upgrade"]=function()
if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))
return
end
local b,c=a.proxy:isCanAddGildGoldGift(a.heroInfo,a.gift)
if b then
a.proxy:addGildGoldGift(a.heroInfo,a.gift,function()
FormationTipUtil:showFcTip()
a:updateUI()
if a.cb then
a.cb()
end
end)
else
g.alertSuspend:showAlert(c)
end
end
return b
end
_B(_M,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.heroGildGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sheroGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.heroInfo.gildGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isCanAddGildGoldGift(a.heroInfo,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.heroGildGoldGiftReader:getRowById(a.gift)
local d=a.heroInfo.gildGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_hero_gildGold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if a.gift==a.heroInfo.record.gildGold_gift[#a.heroInfo.record.gildGold_gift]then
l:setFontSize(18)
if b then
local n=a.giftItem[j]:getSize()
l:setPositionY(l:getPositionY()+n.height*2)
a.giftItem[j]:setSize(CCSize(n.width,n.height*3))
i=3
end
else
l:setFontSize(24)
end
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local o=a.giftItem[1]:getSize().height
local p=a.listView:getSize().height
local q=0
q=(d-1)*o/(o*i-p)*100
if q>100 then
q=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(q)
end)
else
a.listView:jumpToPercentVertical(q)
end
end
function updateLimit(a)
local b=g.databaseManager.heroGildGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationGildGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.heroGildGoldGiftDetailPanel end end)
_R("game/modules/heroGildGold/HeroGildGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.heroInfo=c[1]
a.preview=c[2]
a.proxy=HeroProxy:ins()
a.indexTab=a.heroInfo.record.gildGold_gift
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gildGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_hero_gildGold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,13 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
function createEventTable1(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,134)end
return b
end
_B(_M,"createTabSound1",4368,"createEventTable2",4111,"createTabSound2",3610)
function resetGift(a)
if a.preview then return end
if not a.heroInfo:isAddGildGoldGift()then
g.alertSuspend:showAlert(lang("translate_3163"))
return
end
g.moduleManager.open(g.panelNameConst.heroGildGoldChangeRoutePanel,{a.heroInfo,function()
a.proxy:resetGildGoldGift(a.heroInfo,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
if b==13 and a.heroInfo.record.hero_gildGold_open2==1 then
return
end
g.moduleManager.open(g.panelNameConst.heroGildGoldGiftDetailPanel,{a.heroInfo,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.heroInfo._gildGoldGiftPoint-a.heroInfo._gildGoldGiftPointUsed))
for b=1,13 do
local c=g.databaseManager.heroGildGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sheroGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.heroInfo.gildGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isCanAddGildGoldGift(a.heroInfo,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.heroGildGoldGiftPanel end end)
_R("game/modules/heroGildGold/HeroGildGoldNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemSkill=_RM"heroGildGold.component.HeroGildGoldAttrItemSkill"
HeroGildGoldAttrItemGift=_RM"heroGildGold.component.HeroGildGoldAttrItemGift"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"dispose",3920,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gildGold_preview")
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
local c=HeroGildGoldAttrItemGift:new()
c:setHeroInfo({record=a.heroInfo.record,gildGoldGifts={}})
a.listView:pushBackCustomItem(c)
local d=""
local e=nil
if a.heroInfo:isGildGoldMax()then
d=a.heroInfo:getName()
e=a.heroInfo:getLihuiId()
else
local f=a.heroInfo["record"]["gildGold_id"]
local h=g.databaseManager.heroReader:getRowById(f)
d=h["name"]
e=h["lh_id"]
end
a.label_heroname:setText(d)
local i=ccc3(g.qualityColourConst.getColourByQualityId(12))
a.label_heroname:setColor(i)
g.util.addLabelStroke(a.label_heroname,ccc3(0x83,0x1c,0x78),2)
a:addLihuiSprite(e)
end
_B(_M,"addLihuiSprite",5754)
function getName(a)return g.panelNameConst.heroGildGoldNewHeroPanel end end)
_R("game/modules/heroGildGold/HeroGildGoldOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3227)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_yuhuachenggong"))
local b=a.heroInfo["gildGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_4246")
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
function getName(a)return g.panelNameConst.heroGildGoldOkPanel end end)
_R("game/modules/heroGildGold/HeroGildGoldPanel",function(...) module(...,_SU"tierPromotion.BaseHeroTierGoldPanel",_PS)
heroInfo=nil
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroGildGoldUtil=_RM"heroGildGold.HeroGildGoldUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RM"hero.HeroProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
is_level_up=nil
select_level=nil
_heroMode="ctg"
_utilField="HeroGildGoldUtil"
_argsIsTable=true
_invokeCallbackOnDispose=true
_bagChangeSyncOperate=true
_strokeAttrLabels=true
_floatPanelThree=false
_strokeQualityThreshold=12
_strokeQualityColor=ccc3(0x83,0x1c,0x78)
_cost1BaseColor=ccc3(0xff,0xff,0xff)
_cost2BaseColor=ccc3(0xff,0xff,0xff)
_resList={
"common/hero_gildGold_effect",
"common/zijin_xuanwoTX",
"common/zijinpingTX_yan",
"common/zijin_mowangTX1",
"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1",
"common/fushi_xin",
"common/liujinUI_bg_effect",
}
_giftChangeNoteKey="GILD_GOLD_GIFT_CHANGE"
_open2RecordField="hero_gildGold_open2"
_open3RecordField="hero_gildGold_open3"
_rankEffectName="hero_gildGold_effect"
_rankEffectPos=ccp(70,70)
_rankEffectScale=1
_configNumKey="hero_gildGold_number"
_rankField="gildGold_rank"
_levelField="gildGold_level"
_isMaxMethod="isGildGoldMax"
_getRankLevelMethod="getGildGoldRankAndLevel"
_getNextRankLevelMethod="getNextGildGoldRankAndLevel"
_maxLevelLangKey="translate_4241"
_levelFmtLangKey="translate_4242"
_upReaderKey="heroGildGoldUpReader"
_coinField="gildGold_cost_coin"
_giftPointField="gildGold_gift_point"
_allAttrsField="gildGold_all_atts"
_specialAttrLangKey="translate_4243"
_condMaxLangKey="translate_4244"
_condPrereqLangKey="translate_4246"
_giftRedPointMethod="isGildGoldGiftRedPoint"
_setCanUpMethod="setCanGildGoldUp"
_showOkMethod="showUpGildGoldOkPanel"
_onButtonUpMethod="onButtonGildGold"
_sendUpMethod="sendToGildGold"
_okPanelNameKey="heroGildGoldOkPanel"
_yulanPanelNameKey="heroGildGoldNewHeroPanel"
_attrPanelNameKey="heroGildGoldAttrPanel"
_giftPanelNameKey="heroGildGoldGiftPanel"
function getJsonName(a)return"UI_hero_gildGold_main"end
function getName(a)return g.panelNameConst.heroGildGoldPanel end
function _initModeExtraUI(a)
a.panelBgEffect=a._panel:getUIByName("Panel_3_effect")
a.UIEffectUtil:playArmature("liujinUI_bg_effect",nil,ccp(362,247),1,a.panelBgEffect)
end
_B(_M,"setCanGildGoldUp",697,"showUpGildGoldOkPanel",135,"onButtonGildGold",131) end)
_R("game/modules/heroGildGold/HeroGildGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData.userdata.currentConfig["hero_gildGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=g.databaseManager.heroGildGoldUpReader:getRowById(j)
local l=k["gildGold_atts"]or{}
for m,n in pairs(l)do
a:_addValue(n[1],n[2],f)
end
local o=k["gildGold_all_atts"]or{}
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
_R("game/modules/heroGildGold/component/HeroGildGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroGildGoldUtil=_RM"heroGildGold.HeroGildGoldUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gildGold_attr")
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
local d,e=HeroGildGoldUtil:getAttr(b.heroInfo,b["rank"]-1,0)
local f=HeroGildGoldUtil:getAttr(b.heroInfo,b["rank"],0)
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
p=lang("translate_4243")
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
_R("game/modules/heroGildGold/component/HeroGildGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gildGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,12 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..(b>6 and b+1 or b))
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..(b>6 and b+1 or b))
end
a._lblItemName13=a.panel:getUIByName("Label_attr_before7")
a._lblNum13=a.panel:getUIByName("Label_attr_after7")
a._lblItemName14=a.panel:getUIByName("Label_attr_before14")
a._lblNum14=a.panel:getUIByName("Label_attr_after14")
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.heroInfo=b.heroInfo
for d=1,12 do
local e=a.rank
local f
f=g.databaseManager.heroGildGoldUpReader:getRowById(a.rank*12+d)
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
_R("game/modules/heroGildGold/component/HeroGildGoldAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a.imageTitle=a.panel:getUIByName("Image_title")
a.imageTitle:loadTexture("jsonUI/publicSource/word/public_word_liujin_tianfu.png")
a._container=a.panel:getUIByName("Panel_container")
end
function setHeroInfo(a,b)
local c=0
local d=150
local e=b.record.gildGold_gift[#b.record.gildGold_gift]
local f=b.gildGoldGifts[e]and b.gildGoldGifts[e]>0
local h=g.databaseManager.heroGildGoldGiftReader:getRowById(e)
local i=h.name
local j=string.format("%sheroGildGold/%s.png",g.resPathConst.Icon,h.icon)
local k=g.databaseManager.herogiftReader:getRowById(h.giftid[1]).des
local l,m=a:_getColor(f)
local n=a:_creatLabelName(m,i)
a._container:addChild(n)
str1=string.format("<><tp=1,c=%s,fs=20,>%s@|",l,k)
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
_R("game/modules/heroGildGold/component/HeroGildGoldAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d=nil
if c:isGildGoldMax()then
d={com_atk=c["record"]["com_atk"],angry_atk=c["record"]["angry_atk"]}
else
local e=c["record"]["gildGold_id"]
local f=g.databaseManager.heroReader:getRowById(e)
d={com_atk=f["com_atk"],angry_atk=f["angry_atk"]}
end
a:_initSkill(d)
end end)
