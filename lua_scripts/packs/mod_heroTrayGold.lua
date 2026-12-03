local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroTrayGold/HeroTrayGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
HeroTrayGoldAttrItemAttr=_RM"heroTrayGold.component.HeroTrayGoldAttrItemAttr"
HeroTrayGoldAttrItemCost=_RM"heroTrayGold.component.HeroTrayGoldAttrItemCost"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_traygold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
end
function _onAttr(a)
a.listView:removeAllItems()
local b=HeroTrayGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
function _onCost(a)
a.listView:removeAllItems()
local b=HeroTrayGoldAttrItemCost:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.heroTrayGoldAttrPanel end end)
_R("game/modules/heroTrayGold/HeroTrayGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",5341,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)
function getName(a)return g.panelNameConst.heroTrayGoldChangeRoutePanel end
_B(_M,"dispose",224,"initDes",4872) end)
_R("game/modules/heroTrayGold/HeroTrayGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",5912)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_traygold_gift_skill")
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
local b,c=a.proxy:isCanAddTrayGoldGift(a.heroInfo,a.gift)
if b then
a.proxy:addTrayGoldGift(a.heroInfo,a.gift,function()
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
local c=g.databaseManager.heroTrayGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sheroTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.heroInfo.trayGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isCanAddTrayGoldGift(a.heroInfo,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.heroTrayGoldGiftReader:getRowById(a.gift)
local d=a.heroInfo.trayGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_hero_traygold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if a.gift==a.heroInfo.record.trayGold_gift[#a.heroInfo.record.trayGold_gift]then
l:setFontSize(20)
else
l:setFontSize(24)
end
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=a.giftItem[1]:getSize().height
local o=a.listView:getSize().height
local p=0
p=(d-1)*n/(n*i-o)*100
if p>100 then
p=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(p)
end)
else
a.listView:jumpToPercentVertical(p)
end
end
function updateLimit(a)
local b=g.databaseManager.heroTrayGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationTrayGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.heroTrayGoldGiftDetailPanel end end)
_R("game/modules/heroTrayGold/HeroTrayGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.heroInfo=c[1]
a.preview=c[2]
a.proxy=HeroProxy:ins()
a.indexTab=a.heroInfo.record.trayGold_gift
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_traygold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_hero_traygold_gift_cell")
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
_B(_M,"createEventTable1",5652,"createTabSound1",4368,"createEventTable2",4111,"createTabSound2",3610)
function resetGift(a)
if a.preview then return end
if not a.heroInfo:isAddTrayGoldGift()then
g.alertSuspend:showAlert(lang("translate_3163"))
return
end
g.moduleManager.open(g.panelNameConst.heroTrayGoldChangeRoutePanel,{a.heroInfo,function()
a.proxy:resetTrayGoldGift(a.heroInfo,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
if b==13 and a.heroInfo.record.hero_trayGold_open2==1 then
return
end
g.moduleManager.open(g.panelNameConst.heroTrayGoldGiftDetailPanel,{a.heroInfo,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.heroInfo._trayGoldGiftPoint-a.heroInfo._trayGoldGiftPointUsed))
for b=1,13 do
local c=g.databaseManager.heroTrayGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sheroTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.heroInfo.trayGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isCanAddTrayGoldGift(a.heroInfo,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.heroTrayGoldGiftPanel end end)
_R("game/modules/heroTrayGold/HeroTrayGoldNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroGoldAttrItemSkill=_RM"heroTrayGold.component.HeroTrayGoldAttrItemSkill"
HeroTrayGoldAttrItemGift=_RM"heroTrayGold.component.HeroTrayGoldAttrItemGift"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"dispose",3920,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_traygold_preview")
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
local c=HeroTrayGoldAttrItemGift:new()
c:setHeroInfo({record=a.heroInfo.record,trayGoldGifts={}})
a.listView:pushBackCustomItem(c)
local d=""
local e=nil
if a.heroInfo:isTrayGoldMax()then
d=a.heroInfo:getName()
e=a.heroInfo:getLihuiId()
else
local f=a.heroInfo["record"]["trayGold_id"]
local h=g.databaseManager.heroReader:getRowById(f)
d=h["name"]
e=h["lh_id"]
end
a.label_heroname:setText(d)
local i=ccc3(g.qualityColourConst.getColourByQualityId(11))
a.label_heroname:setColor(i)
a:addLihuiSprite(e)
end
_B(_M,"addLihuiSprite",5754)
function getName(a)return g.panelNameConst.heroTrayGoldNewHeroPanel end end)
_R("game/modules/heroTrayGold/HeroTrayGoldOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3227)
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zunhua"))
local b=a.heroInfo["trayGold_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_3726")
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
function getName(a)return g.panelNameConst.heroTrayGoldOkPanel end end)
_R("game/modules/heroTrayGold/HeroTrayGoldPanel",function(...) module(...,_SU"tierPromotion.BaseHeroTierGoldPanel",_PS)
heroInfo=nil
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroTrayGoldUtil=_RM"heroTrayGold.HeroTrayGoldUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProxy=_RM"hero.HeroProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
is_level_up=nil
select_level=nil
_heroMode="ctg"
_utilField="HeroTrayGoldUtil"
_argsIsTable=true
_invokeCallbackOnDispose=true
_bagChangeSyncOperate=true
_strokeAttrLabels=false
_floatPanelThree=false
_strokeQualityThreshold=9
_cost1BaseColor=ccc3(0xff,0xff,0xff)
_cost2BaseColor=ccc3(0xff,0xff,0xff)
_resList={
"common/hero_traygold_effect",
"common/zijin_xuanwoTX",
"common/zijinpingTX_yan",
"common/zijin_mowangTX1",
"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1",
"common/fushi_xin",
}
_giftChangeNoteKey="TRAY_GOLD_GIFT_CHANGE"
_open2RecordField="hero_trayGold_open2"
_open3RecordField="hero_trayGold_open3"
_rankEffectName="hero_traygold_effect"
_rankEffectPos=ccp(56,53)
_rankEffectScale=1
_configNumKey="hero_trayGold_number"
_rankField="trayGold_rank"
_levelField="trayGold_level"
_isMaxMethod="isTrayGoldMax"
_getRankLevelMethod="getTrayGoldRankAndLevel"
_getNextRankLevelMethod="getNextTrayGoldRankAndLevel"
_maxLevelLangKey="ui_5779"
_levelFmtLangKey="translate_3734"
_upReaderKey="heroTrayGoldUpReader"
_coinField="trayGold_cost_coin"
_giftPointField="trayGold_gift_point"
_allAttrsField="trayGold_all_atts"
_specialAttrLangKey="translate_3735"
_condMaxLangKey="translate_3736"
_condPrereqLangKey="translate_3737"
_giftRedPointMethod="isTrayGoldGiftRedPoint"
_setCanUpMethod="setCanTrayGoldUp"
_showOkMethod="showUpTrayGoldOkPanel"
_onButtonUpMethod="onButtonTrayGold"
_sendUpMethod="sendToTrayGold"
_okPanelNameKey="heroTrayGoldOkPanel"
_yulanPanelNameKey="heroTrayGoldNewHeroPanel"
_attrPanelNameKey="heroTrayGoldAttrPanel"
_giftPanelNameKey="heroTrayGoldGiftPanel"
function getJsonName(a)return"UI_hero_traygold_main"end
function getName(a)return g.panelNameConst.heroTrayGoldPanel end
_B(_M,"setCanTrayGoldUp",697,"showUpTrayGoldOkPanel",135,"onButtonTrayGold",131) end)
_R("game/modules/heroTrayGold/HeroTrayGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["record"]
local f={}
local h=g.mainData.userdata.currentConfig["hero_trayGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=g.databaseManager.heroTrayGoldUpReader:getRowById(j)
local l=k["trayGold_atts"]or{}
for m,n in pairs(l)do
a:_addValue(n[1],n[2],f)
end
local o=k["trayGold_all_atts"]or{}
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
_R("game/modules/heroTrayGold/component/HeroTrayGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroTrayGoldUtil=_RM"heroTrayGold.HeroTrayGoldUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_traygold_attr")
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
local d,e=HeroTrayGoldUtil:getAttr(b.heroInfo,b["rank"]-1,0)
local f=HeroTrayGoldUtil:getAttr(b.heroInfo,b["rank"],0)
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
p=lang("translate_3723")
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
_R("game/modules/heroTrayGold/component/HeroTrayGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_traygold_attr2")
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
f=g.databaseManager.heroTrayGoldUpReader:getRowById(a.rank*12+d)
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
_R("game/modules/heroTrayGold/component/HeroTrayGoldAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hero_gold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a.imageTitle=a.panel:getUIByName("Image_title")
a.imageTitle:loadTexture("jsonUI/publicSource/word/public_word_panjin_tianfu.png")
a._container=a.panel:getUIByName("Panel_container")
end
function setHeroInfo(a,b)
local c=0
local d=150
local e=b.record.trayGold_gift[#b.record.trayGold_gift]
local f=b.trayGoldGifts[e]and b.trayGoldGifts[e]>0
local h=g.databaseManager.heroTrayGoldGiftReader:getRowById(e)
local i=h.name
local j=string.format("%sheroTrayGold/%s.png",g.resPathConst.Icon,h.icon)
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
_R("game/modules/heroTrayGold/component/HeroTrayGoldAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d=nil
if c:isTrayGoldMax()then
d={com_atk=c["record"]["com_atk"],angry_atk=c["record"]["angry_atk"]}
else
local e=c["record"]["trayGold_id"]
local f=g.databaseManager.heroReader:getRowById(e)
d={com_atk=f["com_atk"],angry_atk=f["angry_atk"]}
end
a:_initSkill(d)
end end)
