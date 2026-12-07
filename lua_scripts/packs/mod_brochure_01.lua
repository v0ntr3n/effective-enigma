local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/brochure/BrochureBookComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
BrochureBookItem=_RM"brochure.BrochureBookItem"
BrochureBookTitleItem=_RM"brochure.BrochureBookTitleItem"
ListViewTitleDto=_RS"ListViewTitleDto"
function dispose(a)
a.datalist=nil
a._book_adapter:dispose()
super.dispose(a)
end
_B(_M,"ctor",2504)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_illustrated_handbook_brochure")
a:addChild(a.panel)
a._list_view=a.panel:getUIByName("ListView_7")
end
function init(a)
a._book_adapter=ListViewWithTitleLineAdapter:new()
a._book_adapter:regUI(a._list_view,BrochureBookItem,110,BrochureBookTitleItem,30,30,7,10,115)
local b={}
local c=g.databaseManager.brochureBookReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.brochureBookReader:getRowById(e)
local h=ListViewTitleDto:new()
h:setData(f["brochure_quality"])
table.insert(b,h)
for i,j in pairs(f["brochure_id"])do
local k=g.itemFactory:getRecord(j)
table.insert(b,k)
end
end
a._book_adapter:resetData(b)
end
_B(_M,"createInstance",239) end)
_R("game/modules/brochure/BrochureBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",2513,"ctor",3682)
function setData(a,b)
if b then
a._dbItem=b
a:updateCell()
end
end
function updateCell(a)
if a._dbItem then
if a._item then
a._item:removeFromParentAndCleanup(true)
a._item=nil
end
a._item=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._dbItem.id,1,g.priceTypeConst.TYPE_5,false,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a._dbItem.quality))
if a._item.labelName then
a._item.labelName:setColor(b)
end
a:addChild(a._item)
local c=a._item:getContentSize()
local d=g.mainData.bagData:getNumByTempId(a._dbItem.id)
local e=g.mainData.brochureBookData:checkIsInBook(a._dbItem.id)
if d>0 or e then
g.util:shader(a._item,0,true)
g.util:shader(a._item.labelName,0,true)
else
g.util:shader(a._item,1,true)
g.util:shader(a._item.labelName,1,true)
end
end
end end)
_R("game/modules/brochure/BrochureBookTitleItem",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_recruit_scanItem")
a._panel:setPositionX(45)
a:addChild(a._panel)
a._label=a._panel:getUIByName("Image_hero")
end
_B(_M,"setData",1849)
function updateCell(a)
if a._data then
local b=a._data:getData()
local c="public_word_brochure"..b..".png"
a._label:loadTexture(g.resPathConst.PublicWordSource..c)
end
end end)
_R("game/modules/brochure/BrochureGoldAttrPanel",function(...) module(...,_SM"armGold.ArmGoldAttrPanel",_PS)
BrochureGoldAttrItemAttr=_RM"brochure.component.BrochureGoldAttrItemAttr"
BrochureGoldAttrItemGift=_RM"brochure.component.BrochureGoldAttrItemGift"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gold_check")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
local b=a.panel:getUIByName("Label_title")
b:setText(lang("translate_2228"))
local c=a.args.arm
local d=BrochureGoldAttrItemAttr:new()
d:setData(a.args)
a.listView:pushBackCustomItem(d)
if a.args["gifts"]and a.args["gifts"][2]then
local e=BrochureGoldAttrItemGift:new()
e:setData({a.args["gifts"]},a.args.type)
a.listView:pushBackCustomItem(e)
end
end
function getName(a)return g.panelNameConst.brochureGoldAttrPanel end end)
_R("game/modules/brochure/BrochureGoldOkPanel",function(...) module(...,_SM"armGold.ArmGoldOkPanel",_PS)
function parseArgs(a,b)
a.arm=b["arm"]
a.type=b["type"]
a.id_before=b["id_before"]
a.callback=b["callback"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))
local b=a.arm:getRedGoldGift()
if b then
a.haveGift=true
local c=g.databaseManager.herogiftReader:getRowById(b)
a.label_unlock:setText(c["name"])
a.label_des:setText(" ")
a.des=c["des"]
else
a.haveGift=false
a.panel_gift:setVisible(false)
end
local d,e,f
if a.type==1 then
d=a.arm["red_rank"]
e=lang("ui_4943")
f=ccc3(0xFD,0x6C,0x1D)
else
d=a.arm["gold_rank"]
e=lang("translate_28")
f=ccc3(0xF1,0x2f,0x0E)
end
a.labelName1:setColor(f)
a.labelName2:setColor(f)
a.labelName1:setText(string.format(lang("translate_2225"),e,d-1))
a.labelName2:setText(string.format(lang("translate_2225"),e,d))
a.attr_add={}
for h=1,4 do
local i=a[string.format("label_attrName%s",h)]
local j=a[string.format("label_attrBefore%s",h)]
local k=a[string.format("label_attrAfter%s",h)]
local l=a[string.format("label_num%s",h)]
local m=a[string.format("image_point%s",h)]
local n=a[string.format("image_add%s",h)]
local o=a.attr_after[h]
if o then
local p=o[1]
local q=g.databaseManager.affixReader:getName(p)
local r=a.attr_before[p]or 0
local s=o[2]
i:setText(q)
j:setText(r)
k:setText(s)
l:setText(0)
a.attr_add[h]=s-r
m:setVisible(true)
n:setVisible(true)
else
i:setText("")
j:setText("")
k:setText("")
l:setText("")
m:setVisible(false)
n:setVisible(false)
end
end
end
_B(_M,"playEffect",7581)
function getName(a)return g.panelNameConst.brochureGoldOkPanel end end)
_R("game/modules/brochure/BrochureGoldPanel",function(...) module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
BrochureProxy=_RM"brochure.ext.BrochureProxy"
UIEffectUtil=_RU"UIEffectUtil"
ArmRedStarView=_RM"pet.component.PetAdvanceStarView"
HeroGoldJieItem=_RM"heroGold.HeroGoldJieItem"
ArmJiBanCell=_RU"itemsTipsUI.arm.components.ArmJiBanCell"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
ArmConst=_RC"ArmConst"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
BrochureUtil=_RM"brochure.BrochureUtil"
arm=nil
can_up=nil
_tierMode="dark_gold"
_proxyField="BrochureProxy"
_canUpField="can_up"
_callPanelReady=false
_armBgUseTemplateId=true
_slotCount=2
_attrRowCount=4
_isMaxMethod="isGoldMax"
_yulanPanelNameKey="armGoldNewArmPanel"
_resList={
"common/UI_renwushengjinTX_baoshi1",
"common/UI_renwushengjinTX_baoshi2",
"common/UI_renwushengjinTX_changjing",
"common/UI_renwushengjinTX_xingxing",
"heroStar/tishidianliang",
}
function _preInitState(a)
a.state_rank_data={}
if a.arm.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
a.state_rank_data.flag=1
a.select_level=a.arm["red_level"]+1
else
a.state_rank_data.flag=2
a.select_level=a.arm["gold_level"]+1
end
end
_B(_M,"getStoneEffectName",100)
function getJsonName(a)return"UI_brochure_gold_main"end
function getRankMax(a,b)
local c=(b==1)and"brochure_red_number"or"brochure_gold_number"
local d=g.mainData.userdata.currentConfig[c]
return d[1],d[2]
end
function getGoldUpReader(a)return g.databaseManager.brochureGoldUpReader end
_B(_M,"getEffectPos",542)
function getName(a)return g.panelNameConst.brochureGoldPanel end
function _getCurRankLevel(a)
if a.state_rank_data.flag==1 then return a.arm:getRedRankAndLevel()end
return a.arm:getGoldRankAndLevel()
end
function _getNextCurRankLevel(a)
if a.state_rank_data.flag==1 then return a.arm:getNextRedRankAndLevel()end
return a.arm:getNextGoldRankAndLevel()
end
function _getTierAttr(a,b,c)return a.BrochureUtil:getAttr(a.arm,b,c,a.state_rank_data.flag)end
function _initDarkGoldLayout(a)
a.panel_arm=a._panel:getUIByName("Panel_wujianglihui")
a._lb_quality=a._panel:getUIByName("Label_rank")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_owner=a._panel:getUIByName("Label_equip")
g.util.addLabelStroke(a._lb_quality)
g.util.addLabelStroke(a._lb_owner)
g.util.addLabelStroke(a._lb_name)
a._btn_gold=a._panel:getUIByName("Button_achievement_finish")
a._btn_gold:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")
a.panel_item1=a._panel:getUIByName("Panel_item1")
a.panel_item2=a._panel:getUIByName("Panel_item2")
a._lb_gold_condition=a._panel:getUIByName("Label_tipe")
a._lb_copper=a._panel:getUIByName("Label_cost_coin")
a._img_copper=a._panel:getUIByName("Image_cost_coin")
a.panel_gold_jiban=a._panel:getUIByName("Panel_awake_jiban")
a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")
a.label_level_before=a._panel:getUIByName("Label_level_before")
a.label_level_after=a._panel:getUIByName("Label_level_after")
a.giftUnlockImg=a._panel:getUIByName("Image_giftUnlock")
a.label_gift_name=a._panel:getUIByName("Label_gift_name")
a.label_gift_des=a._panel:getUIByName("Label_gift_des")
a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")
a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")
a.label_attr_all=a._panel:getUIByName("Label_attrs_all")
a.image_five={
[1]=a._panel:getUIByName("Image_red_five"),
[2]=a._panel:getUIByName("Image_gold_five"),
}
for b=1,4 do
a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)
a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)
a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)
end
a.panel_jie={
[1]=a._panel:getUIByName("Panel_red"),
[2]=a._panel:getUIByName("Panel_gold"),
}
a.panel_up_jie={{},{}}
local c,d=a:getRankMax(1)
for e=1,d do
a.panel_up_jie[1][e]=a._panel:getUIByName("Panel_red"..e)
end
for f=1,c do
a["image_rank"..f]=a._panel:getUIByName("Image_stone"..f)
a["panel_rank"..f]=a._panel:getUIByName("Panel_effect"..f)
end
local h,i=a:getRankMax(2)
for j=1,i do
a.panel_up_jie[2][j]=a._panel:getUIByName("Panel_gold"..j)
end
a._star=a.ArmRedStarView:new()
a._star:regUI(a._panel:getUIByName("Panel_star"),260)
a.rankEffect={}
local k=a:getEffectPos()
local l=g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi.png"
for m=1,h do
local n,o=a:getStoneEffectName()
a.rankEffect[m]=a.UIEffectUtil:playArmature(n,o,k,0,a["panel_rank"..m])
a["image_rank"..m]:loadTexture(l)
end
a.UIEffectUtil:playArmature("UI_renwushengjinTX_changjing",nil,ccp(0,0),1,a._panel:getUIByName("Panel_efect_bg"))
local p=g.spineSpriteManager:getEffectSprite("shengjin_fushi","shengjin_fushi",1)
p:setAnchorPoint(ccp(0.5,0.5))
p:playAnimation("FUSHI",true)
a._panel:getUIByName("Panel_spine"):addChild(p)
a._spine_bg=p
a:initJieItem()
a:initSlot()
a:addArmBg()
end
function initJieItem(a)
a.item_jie={{},{}}
for b=1,2 do
local c,d=a:getRankMax(b)
for e=1,d do
local f=a.HeroGoldJieItem:new()
a.panel_up_jie[b][e]:addChild(f,0)
a.item_jie[b][e]=f
end
end
end
function initData(a)a:updateValue()a:updateDes()end
function updateDes(a)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
a._lb_quality:setText(string.format(lang("arm_19"),g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)))
a._lb_quality:setColor(b)
local c=a.arm:getHeroInfo()
a._lb_owner:setText(c and string.format(lang("arm_equiped_hero"),c:getName())or" ")
a._star:setStarNum(a.arm["progress_level"])
a:updateCondition()
end
function updateCondition(a)
if a.arm:isGoldMax()then
a._lb_gold_condition:setText(lang("translate_2229"))
a._btn_gold:setVisible(false)
else
local b=a.state_rank_data.flag
local c=(b==1)
and g.mainData.userdata.currentConfig["brochure_red_limit"][a.arm.red_rank+1]
or g.mainData.userdata.currentConfig["brochure_gold_limit"][a.arm.gold_rank+1]
if a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE and a.arm.progress_level>=c then
a.can_up=true
a._btn_gold:setVisible(true)
a._lb_gold_condition:setText("")
else
a.can_up=false
a._lb_gold_condition:setText(string.format(lang("translate_2230"),c))
a._btn_gold:setVisible(false)
end
end
end
function updateValue(a)
local b=a.state_rank_data.flag
local c
if a.arm:isGoldMax()then
a.label_level_before:setText(lang("translate_2231"))
c=ccc3(0xff,0xf6,0x0c)
elseif b==1 then
a.label_level_before:setText(string.format(lang("translate_2163"),a.arm.red_rank,a.arm.red_level))
c=ccc3(0xFD,0x6C,0x1D)
else
a.label_level_before:setText(string.format(lang("translate_1772"),a.arm.gold_rank,a.arm.gold_level))
c=ccc3(0xF1,0x2f,0x0E)
end
a.label_level_before:setColor(c)
a.label_level_after:setColor(c)
local d,e=a:_getCurRankLevel()
local f,h=a:_getNextCurRankLevel()
local i=a:getRankMax(b)
local j=g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi2.png"
local k=g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi.png"
for l=1,d do
a.rankEffect[l]:setVisible(true)
a["image_rank"..l]:loadTexture(j)
end
for m=d+1,i do
a.rankEffect[m]:setVisible(false)
a["image_rank"..m]:loadTexture(k)
end
a.label_level_after:setText("")
a.is_level_up=h>e
for n=1,3 do
a["image_rank"..n]:setVisible(d<n)
end
a:updateMidLayer()
a:updateJieItem()
a:updateMaterials()
a:updateAttrValue()
end
function updateMidLayer(a)a:updateGift()a:updateJiBan()end
function updateGift(a)
if a.arm:isGoldMax()then
a.panel_gold_gift:setVisible(false)
return
end
local b=a.state_rank_data.flag
local c,d
if b==1 then
c,d=a.arm:getNextRedGift()
else
c,d=a.arm:getNextGoldGift()
end
if c then
local e=(b==1)and lang("translate_2164")or lang("ui_2842")
local f=g.databaseManager.herogiftReader:getRowById(c)
a.panel_gold_gift:setVisible(true)
a.label_gift_name:setText(string.format(lang("translate_2232"),f["name"],e,d))
a.label_gift_des:setText(f["des"])
else
a.panel_gold_gift:setVisible(false)
end
end
_B(_M,"updateJiBan",612)
function updateMaterials(a)
if a.arm:isGoldMax()then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b=a.state_rank_data.flag
local c=(b==1)and"red"or"gold"
local d=a.arm["dbItem"][c.."_cost"]
local e=a.arm["dbItem"][c.."_cost_num"]
local f,g=a.arm[c.."_rank"],a.arm[c.."_level"]
local h=a.arm["dbItem"][c.."_cost_coin_num"][f+1]
local i,j=a:getRankMax(b)
local k=f*j+a.select_level
if d and d[k]then
local l=1
for m,n in ipairs(d[k])do
local o=e[k][m]
if o>0 then
a["panel_item"..l]:setVisible(true)
a["slot_item"..l]:addContent(n)
local p=a._proxy:getMaterialNum(n,a.arm)
local q=(p<o)and ccc3(0xdc,0x37,0x37)or ccc3(0xce,0xba,0xad)
a["label_num"..l]:setText(string.format("%s/%s",p,o))
a["label_num"..l]:setColor(q)
l=l+1
end
end
for r=l,2 do
a["panel_item"..r]:setVisible(false)
end
else
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
end
if h and h>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(h)
a.state_rank_data.cost_coin_num=h
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
a.state_rank_data.cost_coin_num=0
end
if a.can_up then
a._btn_gold:setVisible(a.select_level<=g+1)
end
end
function updateJieItem(a)
if a.arm:isGoldMax()then
a.panel_jie[1]:setVisible(false)
a.panel_jie[2]:setVisible(false)
return
end
local b=a.state_rank_data.flag
local c=(b==1)and"red"or"gold"
a.panel_jie[1]:setVisible(b==1)
a.panel_jie[2]:setVisible(b==2)
local d=a:getGoldUpReader()
local e,f=a:getRankMax(b)
local h=a.arm["dbItem"][c.."_attr"]
local i,j=a.arm[c.."_rank"],a.arm[c.."_level"]
local k=i*f
for l=1,f do
local m=a.item_jie[b][l]
local n=d:getRowById(h[k+l])
if l<=j then
m:setImageBallGray(false)
m:setData({},l)
elseif l==a.select_level then
local o=n["attr"]
local p=false
if#o<=0 then
o=n["attrs_all"]
p=true
end
m:setData(o,l,p)
m:setImageBallGray(true)
else
m:setData({},l)
m:setImageBallGray(true)
end
end
a.image_five[b]:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi.png")
end
function updateAttrValue(a)
if a.arm:isGoldMax()then
a:updateAttrLayer()
a.label_attr_all:setText("")
return
end
local b=a.state_rank_data.flag
local c=(b==1)and"red"or"gold"
local d=(b==1)and lang("ui_4943")or lang("translate_28")
local e=a:_getNextCurRankLevel()
local f=a.arm[c.."_rank"]
local h=a.arm["dbItem"][c.."_attr"]
local i=a:getGoldUpReader()
local j,k=a:getRankMax(b)
if e>=j then
a.label_level_after:setText(d..lang("ui_2492"))
elseif a.select_level==k then
a.label_level_after:setText(string.format(lang("translate_2166"),d,f+1,0))
else
a.label_level_after:setText(string.format(lang("translate_2166"),d,e,a.select_level))
end
local l=i:getRowById(h[f*k+a.select_level])
local m=l["attrs_all"]or{}
if#m>0 then
a.panel_attr_before:setVisible(false)
a.panel_attr_after:setVisible(false)
local n=lang("translate_1773")
local o=#m
for p,q in pairs(m)do
local r=g.databaseManager.affixReader:getName(q[1])
n=n..r..": "..q[2]
if p<o then n=n.."\n"end
end
a.label_attr_all:setText(n)
local s,t=a:_getCurRankLevel()
local u,v=a:_getTierAttr(s,t)
a.attrMap_before=v
local w,x=a:_getNextCurRankLevel()
a.attrMap_after=a:_getTierAttr(w,x)
else
a:updateAttrLayer()
end
end
function updateAttrLayer(a)
local b=a.state_rank_data.flag
local c,d=a:_getCurRankLevel()
a.panel_attr_before:setVisible(true)
a.label_attr_all:setText("")
local e,f=a:_getTierAttr(c,d)
a.attrMap_before=f
if(b==1 and a.arm:isRedMax())or(b==2 and a.arm:isGoldMax())then
a.label_level_after:setText(" ")
a.panel_attr_after:setVisible(false)
a._panel:getUIByName("Image_jiantou1"):setVisible(false)
for h=1,4 do
local i=e[h]
if i then
a["label_attr_name"..h]:setText(g.databaseManager.affixReader:getName(i[1]))
a["label_attr_before"..h]:setText(g.databaseManager.affixReader:getShowValue(i[1],i[2]))
else
a["label_attr_name"..h]:setText("")
a["label_attr_before"..h]:setText("")
end
end
return
end
a.panel_attr_after:setVisible(true)
local j=a:_getTierAttr(c,a.select_level)
a.attrMap_after=j
for k=1,4 do
local l=j[k]
local m=a._panel:getUIByName("Image_jiantou2_"..k)
if l then
local n,o=l[1],l[2]
a["label_attr_after"..k]:setText(g.databaseManager.affixReader:getShowValue(n,o))
a["label_attr_name"..k]:setText(g.databaseManager.affixReader:getName(n))
local p=f[n]
a["label_attr_before"..k]:setText(p and g.databaseManager.affixReader:getShowValue(n,p)or"0")
m:setVisible(true)
else
a["label_attr_name"..k]:setText("")
a["label_attr_before"..k]:setText("")
a["label_attr_after"..k]:setText("")
m:setVisible(false)
end
end
end
function onPanelAttr(a,b)
local c=a.state_rank_data.flag
local d=(c==1)and a.arm.giftMap_red or a.arm.giftMap_gold
g.moduleManager.open(g.panelNameConst.brochureGoldAttrPanel,{rank=b,arm=a.arm,gifts={b,d[b]},type=c})
end
function playUpLevelEffect(a,b)
local c=a.state_rank_data.flag
local d=(c==1)and a.arm.red_level or a.arm.gold_level
local e=a.panel_up_jie[c][d]
local f="UI_renwushengjinTX_xingxing"
local g=8
if d==0 then
f="UI_renwushengjinTX_baoshi1"
g=6
e=a.panel_up_jie[c][5]
end
AudioEngine.playEffectByID(540)
a.UIEffectUtil:playArmatureOnce(f,nil,ccp(0,0),1,e,1)
a.UIEffectUtil:delayDoCallback(e,g,function()
a.FormationTipUtil:showFcTip()
a:setCanOperate(true)
if b then b()end
end)
end
function playUpRankEffect(a,b)
local c=a.state_rank_data.flag
local d,e=a:getRankMax(c)
local f=a.panel_up_jie[c][e]
local h=(c==1)and a.arm["red_rank"]or a.arm["gold_rank"]
AudioEngine.playEffectByID(541)
a.UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_baoshi1",nil,ccp(0,0),1,f,0,function()
local c=a["panel_rank"..h]
local d=a:getEffectPos()
AudioEngine.playEffectByID(542)
a.UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_baoshi2","UI_renwushengjinTX_baoshi2_juqi",d,1,c,0,function()
if b then b()end
end)
a.UIEffectUtil:delayDoCallback(f,43,function()
a.rankEffect[h]:setVisible(true)
a["image_rank"..h]:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi2.png")
end)
end)
a.UIEffectUtil:delayDoCallback(f,6,function()
a.image_five[c]:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi2.png")
end)
end
function showUpGoldOkPanel(a)
local b=a.state_rank_data.flag
local c=(b==1)and"before_red"or"before_gold"
local d={
type=b,
arm=a.arm,
attr_before=a.attrMap_before_temp,
attr_after=a.attrMap_after_temp,
id_before=a.arm["dbItem"][c]or a.arm["dbItem"]["id"],
callback=function()
if not a.arm:isGoldMax()then
a:setCanOperate(true)
end
end,
}
g.moduleManager.open(g.panelNameConst.brochureGoldOkPanel,d)
end
function onButtonToGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateDes()
a:updateArmBg()
end
local c
if a.is_level_up then
c=function()
local c=(a.state_rank_data.flag==1)and a.arm["red_level"]or a.arm["gold_level"]
a.select_level=c+1
a:playUpLevelEffect(b)
end
else
c=function()
a:playUpRankEffect(function()
a:showUpGoldOkPanel()
if a.arm:isRedMax()and a.arm.gold_rank==0 and a.arm.gold_level==0 then
a.state_rank_data.flag=2
a.select_level=1
else
local c=(a.state_rank_data.flag==1)and a.arm["red_level"]or a.arm["gold_level"]
a.select_level=c+1
end
b()
end)
end
end
if a._proxy:sendBrochureToRedGold(a.arm,a.state_rank_data,c)then
a:setCanOperate(false)
end
end
function onPanelLevel(a,b)
local c=(a.state_rank_data.flag==1)and a.arm["red_level"]or a.arm["gold_level"]
if c>=b then return end
a.select_level=b
a:updateMaterials()
a:updateAttrValue()
a:updateJieItem()
a:updateMidLayer()
end
function onPanelIcon(a,b)
local c=a.state_rank_data.flag
local d=(c==1)and"red"or"gold"
local e,f=a:getRankMax(c)
local h=a.arm["dbItem"][d.."_cost"]
local i=a.arm[d.."_rank"]*f+a.select_level
if h and h[i]and h[i][b]then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=h[i][b]})
end
end
function createEventTable(a)
local b={
Button_achievement_finish=function()a:onButtonToGold()end,
Button_back=function()a:onButtonExit()end,
Button_yulan=function()a:onButtonYulan()end,
Panel_item1=function()a:onPanelIcon(1)end,
Panel_item2=function()a:onPanelIcon(2)end,
}
local c,d=a:getRankMax(1)
for e=1,c do
b["Panel_effect"..e]=function()a:onPanelAttr(e)end
end
for f=1,d do
b["Panel_touchRed"..f]=function()a:onPanelLevel(f,1)end
end
local g,h=a:getRankMax(2)
for i=1,h do
b["Panel_touchGold"..i]=function()a:onPanelLevel(i,2)end
end
return b
end
function createTabSound(a)
local b={
Button_achievement_finish=g.soundConst.SOUND_UI_NORMAL_CLICK,
Button_back=g.soundConst.SOUND_UI_NORMAL_BACK,
Button_yulan=g.soundConst.SOUND_UI_NORMAL_CLICK,
}
local c,d=a:getRankMax(1)
for e=1,c do
b["Panel_effect"..e]=g.soundConst.SOUND_CHAT_SEND_BTN
end
for f=1,d do
b["Panel_touchRed"..f]=g.soundConst.SOUND_CHAT_SEND_BTN
end
local h,i=a:getRankMax(2)
for j=1,i do
b["Panel_touchGold"..j]=g.soundConst.SOUND_CHAT_SEND_BTN
end
return b
end end)
_R("game/modules/brochure/BrochureSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
BrochureProxy=_RM"brochure.ext.BrochureProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=BrochureProxy:ins()
a:setSize(CCSize(457,160))
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_brochure_chooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_hero=b:getUIByName("Label_hero")
a.image_bg=b:getUIByName("Image_bg")
a.image_frame=b:getUIByName("Image_frame")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_frame:setTouchEnabled(true)
end
_B(_M,"createEventTable",4196,"createTabSound",1319)
function onTouchIcon(a)
g.moduleManager.open(g.panelNameConst.brochureExtMainPanel,{item=a.item,["type"]=0,["is_other_view"]=true})
end
function addItemHandler(a)
if(a.item["formationPos"]==nil)then
a.proxy:sendAddBrochure(a.formationPos,a.pos,a.item)
else
a.proxy:sendTransferBrochure(a.item["formationPos"],a.formationPos,a.item["brochurePos"],a.pos)
end
end
_B(_M,"addProgressLevelStar",5601,"setData",7852,"addIcon",5707,"addAttr",3627,"createAttribute",6882)
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(100,24))
f:addChild(d)
e:setPositionX(d:getSize().width+3)
f:addChild(e)
return f
end
_B(_M,"dispose",2,"createInstance",239) end)
_R("game/modules/brochure/BrochureSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureUtil=_RM"brochure.BrochureUtil"
BrochureSelectItem=_RM"brochure.BrochureSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.pos=c["pos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
a.cellClass=BrochureSelectItem
a.cellHeight=160
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
function regNote(a)
regNotification(g.noteConst.HERO_ADD_BROCHURE_OK,a.close,a)
regNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.HERO_ADD_BROCHURE_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),a.cellClass,a.cellHeight,ArmSelectTitleItem,titleCellHeight,0,2,468)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getItems())
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("BrochureSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("BrochureSelectItem")
d.callback_close=function()a:close()end
d.formationPos=a.formationPos
d.pos=a.pos
return d
end
_B(_M,"getBagItems",3499)
function getItems(a)
local b={}
local c={}
local d={}
if(a.heroItems)then
for e,f in pairs(a.heroItems)do
table.insert(c,f)
end
end
if(a.bagItems)then
for g,h in pairs(a.bagItems)do
table.insert(d,h)
end
end
table.sort(c,BrochureUtil.sortItem)
table.sort(d,BrochureUtil.sortItem)
local i=ListViewTitleDto:new()
i:setData(lang("hero_spirit_16"))
table.insert(b,i)
for j,k in ipairs(d)do
table.insert(b,k)
end
local l=ListViewTitleDto:new()
l:setData(lang("hero_spirit_17"))
table.insert(b,l)
for m,n in ipairs(c)do
table.insert(b,n)
end
return b
end
_B(_M,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.brochureSelectPanel end end)
_R("game/modules/brochure/BrochureUtil",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"sortItem",7618,"sortItem2",7131,"isBrochureCanToGoldRedP",2181)
function getStateRankData(a,b)
local c={}
if b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_ORANGE then
c["rank_limit"]=g.mainData.userdata.currentConfig["brochure_red_number"]
c["cost_item"]=b["dbItem"]["red_cost"]
c["cost_num"]=b["dbItem"]["red_cost_num"]
c["cost_coin_num"]=b["dbItem"]["red_cost_coin_num"][b.red_rank+1]
c["rank"]=b.red_rank
c["rank_index"]=b.red_rank*c["rank_limit"][2]
c["level"]=b.red_level
c["flag"]=1
elseif b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_RED then
c["rank_limit"]=g.mainData.userdata.currentConfig["brochure_gold_number"]
c["cost_item"]=b["dbItem"]["gold_cost"]
c["cost_num"]=b["dbItem"]["gold_cost_num"]
c["cost_coin_num"]=b["dbItem"]["gold_cost_coin_num"][b.gold_rank+1]
c["rank"]=b.gold_rank
c["rank_index"]=b.gold_rank*c["rank_limit"][2]
c["level"]=b.gold_level
c["flag"]=2
elseif b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_GOLD then
c["level"]=0
c["rank"]=0
c["flag"]=3
elseif b["dbItem"]["quality"]>=g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
c["level"]=b.darkGold_level
c["rank"]=b.darkGold_rank
c["flag"]=4
end
return c
end
_B(_M,"getIsCanUpgrade",7387,"isBrochureCanToRedGold",8320,"getAttr",8198,"getColorGoldAttr",8100)
function getTrayGoldAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=g.mainData.userdata.currentConfig["brochure_trayGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=j
local l=g.databaseManager.brochureTrayGoldUpReader:getRowById(k)
local m=l["trayGold_atts"]or{}
for n,o in pairs(m)do
a:_addValue(o[1],o[2],f)
end
local p=l["trayGold_all_atts"]or{}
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
return a[1]<b[1]
end
table.sort(s,w)
return s,f
end
function getGildGoldAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=g.mainData.userdata.currentConfig["brochure_gildGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=j
local l=g.databaseManager.brochureGildGoldUpReader:getRowById(k)
local m=l["gildGold_atts"]or{}
for n,o in pairs(m)do
a:_addValue(o[1],o[2],f)
end
local p=l["gildGold_all_atts"]or{}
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
return a[1]<b[1]
end
table.sort(s,w)
return s,f
end
_B(_M,"_addValue",2891) end)
_R("game/modules/brochure/bag/BagBrochureCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ArmConst=_RC"ArmConst"
BrochureItemIcon=_RS"itemIcon.BrochureItemIcon"
BagBrochureProxy=_RM"brochure.bag.BagBrochureProxy"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BagBrochureProxy:ins()
a.panel=g.baseJsonUI:new("UI_brochure_BagCell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_owner=a.panel:getUIByName("Label_tips")
a.lb_breakLevel=a.panel:getUIByName("Label_breakLevel")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
if b:isExp()then
a.lb_breakLevel:setVisible(false)
a.lb_level:setVisible(false)
else
a.lb_breakLevel:setVisible(true)
a.lb_level:setVisible(true)
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
a.lb_breakLevel:setText(ArmConst.BROCHURE_TYPE_NAMES[b["dbItem"]["affix_type"]])
a.lb_breakLevel:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
end
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
_B(_M,"addAttrPanel",3691)
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=BrochureItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()
a.itemIcon:showStar()
a:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.brochureExtMainPanel,{item=a._data})
end
end
_B(_M,"clearAttrPanel",1548,"createAttribute",7910,"createLabel",7788,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/brochure/bag/BagBrochureFragmentCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BagBrochureProxy=_RM"brochure.bag.BagBrochureProxy"
BagConsts=_RM"bag.BagConst.BagConsts"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BagBrochureProxy:ins()
a.panel=g.baseJsonUI:new("UI_brochure_BagFragmentCell")
a.img_icon=a.panel:getUIByName("Image_item")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_notenough=a.panel:getUIByName("Label_tips")
a.lb_num=a.panel:getUIByName("Label_num")
a.bt_show=a.panel:getUIByName("Button_show")
a.lb_count=a.panel:getUIByName("Label_count")
a.bt_show:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.lb_num:setColor(ccc3(0xff,0xff,0xff))
a.lb_count:setColor(ccc3(0xbf,0xa2,0x75))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",6587,"addArmature",3318,"removeArmature",2235,"createArmature",4933,"composeStatus",7692,"createEvent",2640,"createTabSound",1971)
function btCallBack(a)
if a.bt_show:getTitleText()==lang("zyl_bag_8")then
a:compose(1)
elseif a.bt_show:getTitleText()==lang("zyl_bag_9")then
a:go()
elseif a.bt_show:getTitleText()==lang("zyl_bag_7")then
g.moduleManager.open(g.panelNameConst.bagFragmentCompose,{data=a._data,composeData=a._data.brochureData,cb=function(b)a:compose(b)end})
end
end
function compose(a,b)
a.proxy:composeBrochure(a._data.templateId,b,a._data.dbItem.composit_id)
end
_B(_M,"go",2927,"addItemIcon",7191,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/brochure/bag/BagBrochurePanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagBrochureProxy=_RM"brochure.bag.BagBrochureProxy"
BagBrochureCell=_RM"brochure.bag.BagBrochureCell"
BagBrochureFragmentCell=_RM"brochure.bag.BagBrochureFragmentCell"
brochureFlag=nil
brochureFragmentFlag=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagBrochureProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.brochureFlag=true
a.brochureFragmentFlag=true
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_BagPanel")
a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")
a.btnEquipment=a.panel:getUIByName("Button_arm")
a.btnFragment=a.panel:getUIByName("Button_armFragment")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_cell=a.panel:getUIByName("Button_sell")
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a:addWidget(a.panel)
a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
function createTabEvent(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_refinery"]=function()a:refinery()end
b["Button_sell"]=function()a:refinery()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_REFINERY_BTN
return b
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagBrochureCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagBrochureFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
_B(_M,"regNote",2421,"removeNote",1767)
function initBtnInfo(a)
a.btnEquipment:setTitleText(lang("ui_2492"))
a.btnEquipment:setTag(BagConsts.BUTTONBROCHURE)
a.btnFragment:setTitleText(lang("ui_2540"))
a.btnFragment:setTag(BagConsts.BUTTONBROCHUREFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnEquipment]=function()a:onBtnCallback()end
b[a.btnFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnEquipment)
a:updateGridStatus()
end
_B(_M,"changeSelectedBt",4165)
function updateRedPoint(a)
local b=g.mainData.bagData:checkBrochureFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
function onBtnCallback(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONBROCHUREFRAGMENT then
a.bt_refinery:setVisible(false)
a.bt_cell:setVisible(true)
a.listview:setVisible(false)
a.listview2:setVisible(true)
else
a.bt_cell:setVisible(false)
a.bt_refinery:setVisible(true)
a.listview:setVisible(true)
a.listview2:setVisible(false)
end
a:updateRedPoint()
if b==BagConsts.BUTTONBROCHURE and a.brochureFlag then
a._listViewAdapter:resetData(a:updateData())
a.brochureFlag=false
a:_startMotion()
elseif b==BagConsts.BUTTONBROCHUREFRAGMENT and a.brochureFragmentFlag then
a._listViewAdapter2:resetData(a:updateData())
a.brochureFragmentFlag=false
a:_startMotion()
else
a:updateData()
end
end
function initOthers(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.BROCHURE_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
function update_Items(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONBROCHUREFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("brochure"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("brochure_fragment"))
end
a:updateGridStatus()
end
function dispose(a)
a.proxy:clearIsNew(10)
a.brochureFlag=nil
a.brochureFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.bagBrochurePanel end end)
_R("game/modules/brochure/bag/BagBrochureProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function composeBrochure(a,b,c,d)
g.network:sendMsg(a:composeBrochureMethodName(),function(b,c)a:onComposeBrochure(b,c,d)end,{b,c})
end
_B(_M,"onComposeBrochure",5586)
function composeBrochureMethodName(a)return"exchange.composeBrochure"end end)
_R("game/modules/brochure/colorGold/BrochureColorGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
BrochureUtil=_RM"brochure.BrochureUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_attr")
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
local d,e=BrochureUtil:getColorGoldAttr(b.arm,b["rank"]-1,0)
local f=BrochureUtil:getColorGoldAttr(b.arm,b["rank"],0)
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
_R("game/modules/brochure/colorGold/BrochureColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureColorGoldAttrItemCostCell=_RM"brochure.colorGold.BrochureColorGoldAttrItemCostCell"
_B(_M,"ctor",152,"initLayout",4906)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["colorGold_cost_item"]
local e=a.arm.dbItem["colorGold_cost_num"]
local f=a.arm.dbItem["colorGold_cost_item2"]
local g=a.arm.dbItem["colorGold_cost_num2"]
for h=1,8 do
local i=a.rank
if h==8 then
i=i+1
end
local j=BrochureColorGoldAttrItemCostCell:new()
j:setData({index=h,cost_type=1,self_rank=a.rank,rank=i,item1Id=d,item1Num=e,item2Id=f,item2Num=g})
a.list:pushBackCustomItem(j)
if f and g and g[a.rank*8+h]and g[a.rank*8+h]>0 then
local k=BrochureColorGoldAttrItemCostCell:new()
k:setData({index=h,cost_type=2,self_rank=a.rank,rank=i,item1Id=d,item1Num=e,item2Id=f,item2Num=g})
a.list:pushBackCustomItem(k)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/brochure/colorGold/BrochureColorGoldAttrItemCostCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_attr2_cell")
a["_lblLevel"]=a.panel:getUIByName("Label_attr_name1")
a["_lblItemName"]=a.panel:getUIByName("Label_attr_before1")
a["_lblNum"]=a.panel:getUIByName("Label_attr_after1")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
a._data=b
local c=a._data.index
local d=a._data.cost_type
local e=a._data.rank
local f=a._data.self_rank
local h=a._data.item1Id
local i=a._data.item1Num
local j=a._data.item2Id
local k=a._data.item2Num
if d==1 then
a["_lblLevel"]:setVisible(true)
a["_lblLevel"]:setText(string.format(lang("translate_2457"),e,c%8))
a["_lblItemName"]:setText(g.itemFactory:getRecord(h).name)
a["_lblNum"]:setText("×"..i[f*8+c])
else
a["_lblLevel"]:setVisible(false)
a["_lblItemName"]:setText(g.itemFactory:getRecord(j).name)
a["_lblNum"]:setText("×"..k[f*8+c])
end
end
_B(_M,"createInstance",199) end)
_R("game/modules/brochure/colorGold/BrochureColorGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureColorGoldAttrItemAttr=_RM"brochure.colorGold.BrochureColorGoldAttrItemAttr"
BrochureColorGoldAttrItemCost=_RM"brochure.colorGold.BrochureColorGoldAttrItemCost"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
local c=a.args.arm
a.title=lang("ui_226")
b:setText(lang("translate_2228"))
end
function _onAttr(a)
a.listView:removeAllItems()
local b
b=BrochureColorGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
function _onCost(a)
a.listView:removeAllItems()
local b=a.args.arm
local c=BrochureColorGoldAttrItemCost:new()
c:setData(a.args)
a.listView:pushBackCustomItem(c)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.brochureColorGoldAttrPanel end end)
_R("game/modules/brochure/colorGold/BrochureColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureProxy=_RM"brochure.ext.BrochureProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6037)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorgold_gift_skill")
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
local b,c=a.proxy:isBrochureCanAddGift(a.arm,a.gift)
if b then
a.proxy:brochureAddGift(a.arm,a.gift,function()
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
local c=g.databaseManager.brochureColorGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sbrochureColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isBrochureCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.brochureColorGoldGiftReader:getRowById(a.gift)
local d=a.arm.colorGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_brochure_colorgold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=0
if d==2 then
n=55
elseif d>2 then
n=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(n)
end)
else
a.listView:jumpToPercentVertical(n)
end
end
function updateLimit(a)
local b=g.databaseManager.brochureColorGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.brochureColorGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.brochureColorGoldGiftDetailPanel end end)
_R("game/modules/brochure/colorGold/BrochureColorGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureProxy=_RM"brochure.ext.BrochureProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.preview=c[2]
a.proxy=BrochureProxy:ins()
a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.colorGoldRoute]
a:initLayout()
end
_B(_M,"initLayout",8007,"createEventTable1",5656,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:brochureResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._colorGoldGiftPoint-a.arm._colorGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.brochureColorGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sbrochureColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isBrochureCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.brochureColorGoldGiftPanel end end)
_R("game/modules/brochure/colorGold/BrochureColorGoldNewArmCell",function(...) module(...,_SU"BaseUI",_PS)
BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"
HalidomConst=_RC"HalidomConst"
BrochureProxy=_RM"brochure.ext.BrochureProxy"
_B(_M,"createInstance",199,"ctor",3537,"_initLayout",7991)
function setData(a,b,c,d)
a.item=b
a.gift_id=d
local e=g.databaseManager.brochureColorGoldGiftReader:getRowById(d)
a.img_gem:loadTexture(string.format("%sbrochureColorGold/%s.png",g.resPathConst.Icon,e.icon))
a.lbName:setText(e.name)
a:addAttr()
end
_B(_M,"addAttr",3208,"createAttribute",6807)
function createLabel(a)
local b={}
local c=a.item.colorGoldGifts[a.gift_id]or 0
local d=g.databaseManager.brochureColorGoldGiftReader:getRowById(a.gift_id)
if c<=0 and a.proxy:isBrochureCanAddGift(a.item,a.gift_id)==false then
local e=d.groupid
local f=d.limit
local h={
[1]=lang("ui_1016"),
[2]=lang("ui_791"),
[3]=lang("translate_3123"),
}
local i=h[e]
local j={}
j.text=string.format(lang("translate_3536"),f,i)
j.color=ccc3(0xff,0xc8,0x5c)
table.insert(b,j)
end
local k={}
k.text=g.databaseManager.herogiftReader:getRowById(d.giftid[1]).des
k.color=ccc3(0xff,0xff8,0xd0)
table.insert(b,k)
local l={["type"]=1,["fontSize"]=22}
local m=g.richTextUtil:createRichTextFromTable(b,CCSize(300,100),l)
m:setAnchorPoint(ccp(0,0))
return m
end
_B(_M,"dispose",224) end)
_R("game/modules/brochure/colorGold/BrochureColorGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RM"armColorGold.component.PetColorGoldItemSkill"
TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RM"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RM"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
BrochureColorGoldNewArmCell=_RM"brochure.colorGold.BrochureColorGoldNewArmCell"
BrochureColorGoldNewArmTitle=_RM"brochure.colorGold.BrochureColorGoldNewArmTitle"
_B(_M,"dispose",3912,"ctor",3758)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a._panel_arm=a.panel:getUIByName("Panel_hero")
local b=lang("ui_3858")
local c=a.panel:getUIByName("Label_title")
c:setText(b)
local d=""
local e=0
local f=nil
if a.arm:isColorGoldMax()then
d=a.arm["dbItem"]["name"]
f=a.arm["dbItem"]["id"]
e=a.arm["dbItem"].item_class
else
local h=a.arm["dbItem"]["after_colorGold"]
local i=g.itemFactory:getRecord(h)
d=i["name"]
f=i["id"]
e=i.item_class
end
a._lb_name:setText(d)
local j=ccc3(g.qualityColourConst.getColourByQualityId(10))
a._lb_name:setColor(j)
a:addArmIcon(f)
local k={
[1]=16,
[2]=23,
[3]=30,
}
local l=BrochureColorGoldNewArmTitle:new()
a.listView:pushBackCustomItem(l)
for m,n in ipairs(k)do
local o=BrochureColorGoldNewArmCell:new()
o:setData(a.arm,m,n)
a.listView:pushBackCustomItem(o)
end
end
_B(_M,"addArmIcon",6581,"addPurpleGoldSuit",8332,"initArmAttr",8402,"getSuitAttr",7221)
function getName(a)return g.panelNameConst.brochureColorGoldNewArmPanel end end)
_R("game/modules/brochure/colorGold/BrochureColorGoldNewArmTitle",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_colorgold_tianfu_title")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",36,"dispose",224) end)
_R("game/modules/brochure/colorGold/BrochureColorGoldPanel",function(...) module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)
arm=nil
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
BrochureProxy=_RM"brochure.ext.BrochureProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
is_level_up=nil
select_level=nil
_tierMode="ctg"
_proxyField="BrochureProxy"
_proxyAttrMethod="getAttr"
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
_closeFormationNoteKey="HERO_ARM_PANEL_CLOSE"
_lihuiOkNoteKey="BROCHURE_PROGRESS_OK"
_typeBtnName="Button_yulan"
_bottleWidgetName="Button_level"
_strokeAttrLabels=true
_floatPanelThree=true
_rankEffectName="hero_colorgold_effect"
_rankEffectPos=ccp(75,76)
_rankEffectScale=1.1
_playRankEffectOnUp=true
_slotCount=2
_armBgPosY=150
_cost1BaseColor=ccc3(0xff,0xff,0xff)
_cost2BaseColor=ccc3(0xff,0xff,0xff)
_upBtnLangKey="translate_3164"
_configNumKey="brochure_colorGold_number"
_rankField="colorGold_rank"
_levelField="colorGold_level"
_isMaxMethod="isColorGoldMax"
_getRankLevelMethod="getColorGoldRankAndLevel"
_getNextRankLevelMethod="getNextColorGoldRankAndLevel"
_maxLevelLangKey="ui_4383"
_levelFmtLangKey="translate_3133"
_upReaderKey="brochureColorGoldUpReader"
_giftPointField="colorGold_gift_point"
_allAttrsField="colorGold_all_atts"
_singleAttrsField="colorGold_atts"
_specialAttrLangKey="translate_3134"
_condMaxLangKey="translate_3135"
_condPrereqLangKey="translate_3136"
_giftRedPointMethod="isGiftRedPoint"
_setCanUpMethod="setCanColorGoldUp"
_showOkMethod="showUpColorGoldOkPanel"
_onButtonUpMethod="onButtonColorGold"
_sendUpMethod="sendBrochureToColorGold"
_beforeIdField="before_colorGold"
_okPanelNameKey="armColorGoldOkPanel"
_yulanPanelNameKey="brochureColorGoldNewArmPanel"
_attrPanelNameKey="brochureColorGoldAttrPanel"
_routeValField="colorGoldRoute"
_routePanelNameKey="brochureColorGoldRoutePanel"
_giftPanelNameKey="brochureColorGoldGiftPanel"
_suitAfterField="after_colorGold"
_suitSkillIdField="colorGoldsuit_skill_id"
function getJsonName(a)return"UI_brochure_colorGold_main"end
function getName(a)return g.panelNameConst.brochureColorGoldPanel end
_B(_M,"setCanColorGoldUp",697,"showUpColorGoldOkPanel",135,"onButtonColorGold",131,"initJieItem",6639,"_getBagNumSlot2",1611)
function _resolveMaterialsSpec(a,b)
local c=a.arm.dbItem
return c["colorGold_cost_item"],c.colorGold_cost_num[b],c["colorGold_cost_item2"],c.colorGold_cost_num2[b],c["colorGold_cost_coin"]
end end)
_R("game/modules/brochure/colorGold/BrochureColorGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureProxy=_RM"brochure.ext.BrochureProxy"
_B(_M,"dispose",224,"ctor",4575)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:brochureColorGoldChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:brochureColorGoldChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:brochureColorGoldChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.brochureColorGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.brochureColorGoldRoutePanel end end)
_R("game/modules/brochure/component/BrochureGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
BrochureUtil=_RM"brochure.BrochureUtil"
_B(_M,"ctor",152,"initLayout",3895)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d
if b.arm.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
d=1
else
d=2
end
local e,f=BrochureUtil:getAttr(b.arm,b["rank"]-1,0,d)
local h=BrochureUtil:getAttr(b.arm,b["rank"],0,d)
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
_R("game/modules/brochure/component/BrochureGoldAttrItemGift",function(...) module(...,_SM"armGold.component.ArmGoldAttrItemGift",_PS)
_B(_M,"ctor",152,"initLayout",4913)
function setData(a,b,c)
local d=0
local e=150
local f=gold_rank or 0
local h=nil
local i=nil
for j=#b,1,-1 do
local k=b[j]
local l,m=k[1],k[2]
if f>=l then
h=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
i="42cd46"
else
h=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
i="bebebe"
end
local n=g.databaseManager.herogiftReader:getRowById(m)
local o=a:_creatLabelName(h,n["name"])
a._container:addChild(o)
local p=n.des or lang("heroFormation_2")
local q
local r
if c==1 then
r=lang("ui_4943")
else
r=lang("translate_28")
end
if f>=l then
q=string.format("<tp=1,c=%s,fs=22,>%s@|",i,p)
else
q=string.format(lang("translate_2160"),r,l,i,p)
end
local s=a:_creatLabelDes(q)
a._container:addChild(s)
d=d+s:getTextHeight()+7
o:setPosition(ccp(35,d))
s:setPosition(ccp(e,d))
end
d=d+3
a.titlePanel:setPositionY(d)
local t=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+t))
end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
_R("game/modules/brochure/copy/BrochureCopyAddBrochureHeroItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_event3_hero_cell")
a:addChild(a.panel)
a:setSize(CCSize(120,180))
a.slotImg=a.panel:getUIByName("Image_slot")
a.nameLab=a.panel:getUIByName("Label_name")
a.selectImg=a.panel:getUIByName("Image_select")
a.brochure1=a.panel:getUIByName("Label_brochure1")
a.brochure2=a.panel:getUIByName("Label_brochure2")
local b=BaseHeroIcon:new()
b:setAnchorPoint(ccp(0.5,0.5))
b:setType(90)
a.slotImg:addChild(b)
a.headIcon=b
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b.heroInfo
a.headIcon:setHeroInfo(d)
a.nameLab:setText(string.format("%s +%d",d:getName(),d.evolve_level))
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a.selectImg:setVisible(false)
for e=1,2 do
if b.gift[e]then
local f=g.databaseManager.brochureCopyGiftReader:getRowById(b.gift[e])
a["brochure"..e]:setText(f.name)
else
a["brochure"..e]:setText("")
end
end
end
_B(_M,"clearData",222,"dispose",224)
function setSelected(a,b)
a.selectImg:setVisible(true)
AudioEngine.playEffectByID(58)
Logger.showTrace("select=================")
end
function cancelSelected(a)
a.selectImg:setVisible(false)
Logger.showTrace("cancel select=-==============")
end end)
_R("game/modules/brochure/copy/BrochureCopyAddBrochureItem",function(...) module(...,_SU"BaseUI",_PS)
brochureCopyData=g.mainData.brochureCopyData
UIEffectUtil=_RU"UIEffectUtil"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_event3_cell1")
a:addChild(a.panel)
a:initData()
a.nameLab=a.panel:getUIByName("Label_name")
a.desLab=a.panel:getUIByName("Label_des")
a.selectImg=a.panel:getUIByName("Image_select")
a.canSelectImg=a.panel:getUIByName("Image_can_select")
a.showPnl=a.panel:getUIByName("Panel_show")
a.iconImg=a.panel:getUIByName("Image_icon")
a.starNum=a.panel:getUIByName("Label_starNum")
a.heroName=a.panel:getUIByName("Label_heroName")
a.iconImg:setScale(0.5)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
UIEffectUtil:playFloat(a.canSelectImg,ccp(0,20),ccp(0,-20),0.7)
end
function initData(a)a.bSelect=false end
function setData(a,b,c,d)
local e=g.databaseManager.brochureCopyGiftReader:getRowById(b.id)
a.data=b
a.index=c
a.parent=d
a.nameLab:setText(e.name)
a.desLab:setText(e.des)
a.starNum:setText(e.starCost)
a.giftArm=BaseItemBigIcon:new()
a.giftArm:addEffect(e.show,"Brochure/")
a.showPnl:addChild(a.giftArm)
a.iconImg:loadTexture(string.format("%sBrochureBig/%s.png",g.resPathConst.Icon,e.show_icon))
a.giftArm:setScale(0.5)
if b.bind then
a.selectImg:setVisible(true)
a.canSelectImg:setVisible(false)
a.heroName:setText(b.bind:getName())
else
a.selectImg:setVisible(false)
a.canSelectImg:setVisible(true)
a.heroName:setText(lang("translate_1417"))
end
end
function createTabEvent(a)
local b={}
b["Panel_touch"]=
function()
local b=g.databaseManager.brochureCopyGiftReader:getRowById(a.data.id)
if a.data.bind then
g.alertSuspend:showAlert(lang("translate_1418"))
elseif b.starCost>brochureCopyData.star_coin then
g.alertSuspend:showAlert(lang("translate_1419"))
else
a.parent:showChooseHeroPanel(a.index)
end
end
return b
end
_B(_M,"createTabSound",2006)
function dispose(a)a.giftArm:dispose()super.dispose(a)end
_B(_M,"createInstance",199) end)
_R("game/modules/brochure/copy/BrochureCopyAddBrochurePanel",function(...) module(...,_SU"BasePanel",_PS)
brochureCopyData=g.mainData.brochureCopyData
brochureCopyProxy=_RM("brochure.copy.BrochureCopyProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureCopyAddBrochureItem=_RM"brochure.copy.BrochureCopyAddBrochureItem"
BrochureCopyAddBrochureHeroItem=_RM"brochure.copy.BrochureCopyAddBrochureHeroItem"
function ctor(a,b,c)
super.ctor(a,b)
a.args=c.data
a.cb=c.cb
a.progress=c.progress
a:initPanel()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_event3")
a:addWidget(a.panel)
a:initData()
a:initComp()
a:regNote()
a:setDataToUI()
end
function initData(a)
a.star_coin=brochureCopyData.star_coin
local b=g.mainData.heroFormationData
local c=clone(brochureCopyData.hero_gift,true)
a.send_hero_gift={}
local d={}
for e=1,6 do
local f=b:getHeroInfo(e)
if f then
local h={}
h.heroInfo=f
if not c[f.hid]then
c[f.hid]={}
end
h.gift=c[f.hid]
table.insert(d,h)
end
end
a.hero_gift=c
a.heroData=d
local i=function(b,c)
return a:giftSort(b,c)
end
table.sort(a.args,i)
local j={}
for k=1,3 do
local l={id=a.args[k]}
j[k]=l
end
a.giftData=j
end
function giftSort(a,b,c)
local d=g.databaseManager.brochureCopyGiftReader:getRowById(b)
local e=g.databaseManager.brochureCopyGiftReader:getRowById(c)
return d.starCost<e.starCost
end
function initComp(a)
a.starNum=a.panel:getUIByName("Label_starNum")
a.progressLab=a.panel:getUIByName("Label_progress")
a.brochureList={}
a.brochureArrowList={}
for b=1,3 do
local c=a.panel:getUIByName("Panel_brochure"..b)
a.brochureList[b]=BrochureCopyAddBrochureItem:new()
c:addChild(a.brochureList[b])
a.brochureArrowList[b]=a.panel:getUIByName("Image_arrows"..b)
a.brochureArrowList[b]:setVisible(false)
end
a.chooseHeroPnl=a.panel:getUIByName("Panel_chooseHero")
a.chooseHeroPnl:setVisible(false)
a.panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.panel:getUIByName("Button_heroConfirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.progressLab:setText(string.format(lang("qw_38"),a.progress))
local d=a.panel:getUIByName("ListView_hero")
d:setTouchEnabled(true)
a.heroLVA=ListViewWithBaseCellAdapter:new()
a.heroLVA:regUI(d,BrochureCopyAddBrochureHeroItem,120,0,1,180,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=
function()
brochureCopyProxy:getBrochureEvent(a.send_hero_gift,a.star_coin,a.progress,a.cb)
end
b["Panel_chooseHero"]=
function()
a.chooseHeroPnl:setVisible(false)
a.brochureArrowList[a.giftIndex]:setVisible(false)
end
b["Button_heroConfirm"]=
function()
local b=a.heroLVA:getSelectedIndex()
local c=a.giftIndex
if b~=nil then
local d=a.heroData[b]
local e=a.giftData[c].id
local f=g.databaseManager.brochureCopyGiftReader:getRowById(e)
local h=f.starCost
if#d.gift>=2 then
g.alertSuspend:showAlert(lang("translate_1408"))
elseif d.gift[1]and d.gift[1]==e then
g.alertSuspend:showAlert(lang("translate_1409"))
elseif a.star_coin<h then
g.alertSuspend:showAlert(lang("translate_1410"))
else
table.insert(d.gift,e)
a.giftData[c].bind=d.heroInfo
a:insertSendHeroGift(d,e)
a.star_coin=a.star_coin-h
a.brochureList[c]:setData(a.giftData[c],c,a)
a.chooseHeroPnl:setVisible(false)
a.brochureArrowList[a.giftIndex]:setVisible(false)
a.starNum:setText(a.star_coin)
g.alertSuspend:showAlert(string.format(lang("translate_1411"),d.heroInfo:getName(),f.name))
AudioEngine.playEffectByID(428)
end
else
g.alertSuspend:showAlert(lang("translate_1412"))
end
end
return b
end
function insertSendHeroGift(a,b,c)
local d=b.heroInfo.hid
if a.send_hero_gift[d]then
table.insert(a.send_hero_gift[d],c)
else
a.send_hero_gift[d]={c}
end
end
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_chooseHero"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_heroConfirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function showChooseHeroPanel(a,b)
a.giftIndex=b
a.heroLVA:resetData(a.heroData)
a.chooseHeroPnl:setVisible(true)
a.brochureArrowList[b]:setVisible(true)
end
function setDataToUI(a)
for b=1,3 do
a.brochureList[b]:setData(a.giftData[b],b,a)
end
a.starNum:setText(a.star_coin)
end
function getName(a)return g.panelNameConst.brochureCopyAddBrochurePanel end
function clear(a)
a:removeNote()
if a.heroLVA then
a.heroLVA:dispose()
end
for b=1,3 do
a.brochureList[b]:dispose()
end
super.clear(a)
end
_B(_M,"regNote",2,"removeNote",2) end)
_R("game/modules/brochure/copy/BrochureCopyBuyConfirmPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a.isSelect=false
a:_initLayout()
if not c then
a._tips1:setText(lang("translate_607"))
a._tips2:setText(lang("translate_607"))
else
a._cancleCb=c.cancelCb
a._sureCb=c.sureCb
a._spendNum=c.spendNum or 0
a._tips1:setText(c.tip1 or"")
a._tips2:setText(c.tip2 or"")
a.goldNum:setText(c.rest or"")
if c.cancelBtnText then
a._cancelBtn:setTitleText(c.cancelBtnText)
end
if c.sureBtnText then
a._sureBtn:setTitleText(c.sureBtnText)
end
if c.isBlackBg==true then
a:setBlackBg(not c.isBlackBg)
end
if(c.richText)then
a:addRichText(c.richText)
end
end
a:setOutSideClose(true)
end
_B(_M,"addRichText",6222)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_buyNum")
a:addWidget(a.panel)
a.panel:addEvent(a:_createEvents())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tips1=a.panel:getUIByName("Label_content1")
a._tips2=a.panel:getUIByName("Label_content2")
a.goldNum=a.panel:getUIByName("Label_goldNum")
a._cancelBtn=a.panel:getUIByName("Button_cancel")
a._cancelBtn:setTitleText(lang("friend_19"))
a._sureBtn=a.panel:getUIByName("Button_confirm")
a._sureBtn:setTitleText(lang("friend_18"))
a._sureBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local b=nil
b=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
end
_B(_M,"setSelect",36,"_selectHandler",2,"_createEvents",4187,"createTabSound",3342,"_cancelHandler",1769,"_sureBtnHandler",6012,"clear",2,"dispose",224)
function getName(a)return g.panelNameConst.brochureCopyBuyConfirmPanel end end)
_R("game/modules/brochure/copy/BrochureCopyChestPanel",function(...) module(...,_SU"BasePanel",_PS)brochureCopyProxy=_RM("brochure.copy.BrochureCopyProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate
function ctor(a,b,c)super.ctor(a,b)a.sData=c.sData a.cb=c.cb a.buyNum=0 a:initPanel()end
function initPanel(a)a.panel=g.baseJsonUI:new"UI_brochureCopy_event2"a:addWidget(a.panel)a:loadRes()a:initComp()a:regNote()a:setDataToUI()a:setBlackBg(false)end
function initComp(a)a.rewardLV=a.panel:getUIByName"ListView_show"a.boxPnl=a.panel:getUIByName"Panel_box"a.boxTagImg=a.panel:getUIByName"Image_box_tag"a.goldLab=a.panel:getUIByName"Label_gold"a.freeLab=a.panel:getUIByName"Label_free"a.closeBtn=a.panel:getUIByName"Button_close"a.closeBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addArmature()UIEffectUtil:playFloat(a.boxTagImg,ccp(0,20),ccp(0,-20),.7)end
function setDataToUI(a)local b=a.sData for c,d in ipairs(b.event2_reward_scan)do rewardIcon=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local e=g.priceIconFactory:getNameByTable(d)local f=g.priceIconFactory:getPriceQualityByTypeAndID(d[1],d[2])a.rewardLV:pushBackCustomItem(rewardIcon)end a:onOpenChest()a.closeBtn:setVisible(false)end
function onOpenChest(a)local b=g.util.getCostByTimes(a.sData.event2_reward_price,a.buyNum)if a.buyNum>=a.sData.event2_box_num then a.boxTagImg:setVisible(false)end if a.buyNum==0 then a.goldLab:setVisible(false)a.freeLab:setVisible(true)else a.goldLab:setVisible(true)a.freeLab:setVisible(false)a.goldLab:setText(b or lang"ui_627")end end
function addArmature(a)local b=CCArmature:create"xingyunbx_changtai_huang_up"b:setPosition(ccp(165,150))a.boxPnl:addNode(b)local c=b:getAnimation()c:play"xingyunbx_changtai_huang_up"a.armature=b end
function loadRes(a)g.assetManager:loadRes"common/xingyunbx_changtai_huang_up"end
function removeRes(a)g.assetManager:removeRes"common/xingyunbx_changtai_huang_up"end
_B(_M,"regNote",2,"removeNote",2)
function createTabEvent(a)local b={}b.Button_close=function()if a.buyNum==0 then g.alertSuspend:showAlert(lang"translate_1404")else a:close()end end b.Panel_box=function()local b=a.sData.event2_box_num-a.buyNum if b<=0 then g.alertSuspend:showAlert(lang"translate_264")else local c={cost_arr=a.sData.event2_reward_price,sureCb=function(b,c)if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then brochureCopyProxy:getChestEvent(b,function(d)a:playOpenMotion(d,b,c)a:refreshCloseBtn()end)end end,use_buy_num=a.buyNum,totle_num=a.sData.event2_box_num,title=lang"translate_1405",content=lang"translate_1406",num_str=lang"translate_1407"}g.moduleManager.open(g.panelNameConst.quickOpenBoxBuyPanel,c)end end return b end
function playOpenMotion(a,b,c,d)local e=g.util:parseDropsToTable(b.reward)g.mainData.userdata:delGoldRecharge(d)a.buyNum=a.buyNum+c a:onOpenChest()AudioEngine.playEffectByID(g.soundConst.SOUND_TX_XINGONGNENGKAIQI)if a.armature then a.armature:setVisible(true)end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)end
function refreshCloseBtn(a)if a.buyNum==0 then a.closeBtn:setVisible(false)else a.closeBtn:setVisible(true)end end
function createTabSound(a)local b={}b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK b.Panel_box=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.brochureCopyChestPanel end
function clear(a)a:removeNote()super.clear(a)if a.cb then a.cb()end end end)
_R("game/modules/brochure/copy/BrochureCopyCompleteRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_complete_challenge")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
end
function initComp(a)
a.lihuiPnl=a.panel:getUIByName("Panel_lihui")
a.showLV=a.panel:getUIByName("ListView_show")
a.showLV:setItemsMargin(10)
end
function setDataToUI(a)
local b=g.databaseManager.brochureCopyConfigReader:getRowById(1).pass_reward
for c,d in ipairs(b)do
local e=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.showLV:pushBackCustomItem(e)
end
local f=g.mainData.herosData:getMajorHeroInfo()
if tonumber(f["record"]["lihui_background"])==1 then
a.lihuiNode=g.spineSpriteManager:getLihuiSprite(f:getLihuiId())
else
a.lihuiNode=g.spineSpriteManager:getLihuiSpineSprite(f:getLihuiId())
end
a.lihuiPnl:addChild(a.lihuiNode)
local h=f["record"]["lihui_offset"]
a.lihuiNode:setPosition(ccp(h[1],h[2]))
end
function getName(a)return g.panelNameConst.brochureCopyCompleteRewardPanel end
function clear(a)a.lihuiNode:dispose()super.clear(a)end end)
_R("game/modules/brochure/copy/BrochureCopyFetchRewardPanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"HeroLegendBookChapterItem=_RM"heroLegend.handbook.HeroLegendBookChapterItem"heroLegendBookData=g.mainData.heroLegendBookData UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate
_B(_M,"ctor",2049,"initPanel",4855)
function initComp(a)local b=a.panel:getUIByName"ListView_show"a.bagRedP=a.panel:getUIByName"Image_bagRedP"a.expandBtn=a.panel:getUIByName"Button_expand"g.util.addLabelStroke(a.panel:getUIByName"Label_title",ccc3(0x4f,0x24,0x00))b:setTouchEnabled(true)b:setBounceEnabled(true)a.chapterLVA=ListViewWithBaseCellAdapter:new()a.chapterLVA:regUI(b,HeroLegendBookChapterItem,348,10,1,404,0)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:createAttrPanel()end
function setDataToUI(a)a.chapterLVA:resetData(heroLegendBookData.chapterTable)local b=g.databaseManager.affixReader local c=g.attrUtil:getAttrList(heroLegendBookData.attrMap)local d=g.attrUtil:getAttrList(heroLegendBookData.bonusAttrMap)local e=#c for f=1,12 do if f<=e then local h=c[f]if h then a.attrComp[f].attr:setVisible(true)a.attrComp[f].attr:setText(b:getShowValue(h[1],math.ceil(h[2]*(1+(heroLegendBookData:getPercentAttr(h[1])+heroLegendBookData:getMasterAttr(h[1]))/10000))))a.attrComp[f].attrName:setText(b:getAffixNameById(h[1]))else a.attrComp[f].attr:setVisible(false)end else a.attrComp[f].attr:setVisible(false)end end a.bagRedP:setVisible(g.mainData.bagData:checkHeroLegendFragmentPoint())end
_B(_M,"loadRes",2814,"removeRes",2815,"regNote",4751,"removeNote",3676,"createTabEvent",6865,"createTabSound",5384)
function expandInfoHandler(a)if a.expandFlag then a.expandFlag=false a.attrImg:runAction(CCMoveBy:create(20/FrameRate,ccp(0,-189)))a.expandBtn:setFlipY(true)else a.expandFlag=true a.attrImg:runAction(CCMoveBy:create(20/FrameRate,ccp(0,189)))a.expandBtn:setFlipY(false)local b=Layout:create()b:setSize(CCSize(1136,768))b:setTouchEnabled(true)local c=g.alertSuspend:showTouchWidgetAlert(b,0,ccp(0,-64))local d=function(...)local function d(b,d)if d==TOUCH_EVENT_ENDED then a:expandInfoHandler()if _G.__deferRemoveNodeSafe then _G.__deferRemoveNodeSafe(c)end end end b:addTouchEventListener(d)end UIEffectUtil:delayDoCallback(b,20,d)end end
function createAttrPanel(a)local b=a.panel:getUIByName"Image_attr"a.attrImg=b a.attrComp={}for c=1,12 do local d if c%2==0 then d=1 else d=-1 end local e=Label:create()e:setFontSize(22)e:setColor(ccc3(0xbf,0xa2,0x75))e:setPosition(ccp(-170,0))local f=Label:create()f:setFontSize(22)f:setColor(ccc3(0xff,0xf8,0xd0))f:setPosition(ccp(d*241+90,264-math.ceil(c/2)*44+44))f:addChild(e)b:addChild(f)a.attrComp[c]={}a.attrComp[c].attrName=e a.attrComp[c].attr=f end end
_B(_M,"onBagRedChg",36,"getName",425,"clear",2952) end)
_R("game/modules/brochure/copy/BrochureCopyGiftCheckGiftItem",function(...) module(...,_SU"BaseListViewCell",_PS)
brochureCopyData=g.mainData.brochureCopyData
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_gift_check_gift")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.desLab=a.panel:getUIByName("Label_des")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.brochureCopyGiftReader:getRowById(b)
a.nameLab:setText(d.name)
a.desLab:setText(d.des)
end
_B(_M,"clearData",222,"dispose",224) end)
_R("game/modules/brochure/copy/BrochureCopyGiftCheckHeroItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_hero_cell")
a:addChild(a.panel)
a:setSize(CCSize(120,130))
a.slotImg=a.panel:getUIByName("Image_slot")
a.nameLab=a.panel:getUIByName("Label_name")
a.selectImg=a.panel:getUIByName("Image_select")
local b=BaseHeroIcon:new()
b:setAnchorPoint(ccp(0.5,0.5))
b:setType(90)
a.slotImg:addChild(b)
a.headIcon=b
end
function setData(a,b,c)
super.setData(a,b,c)
a.headIcon:setHeroInfo(b)
a.nameLab:setText(string.format("%s +%d",b:getName(),b.evolve_level))
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.selectImg:setVisible(false)
end
_B(_M,"clearData",222,"dispose",224)
function setSelected(a,b)
a.selectImg:setVisible(true)
AudioEngine.playEffectByID(58)
sendNotification(g.noteConst.BROCHURECOPY_CHECKGIFT_CHOOSE,a.data.hid)
end
function cancelSelected(a)a.selectImg:setVisible(false)end end)
_R("game/modules/brochure/copy/BrochureCopyGiftCheckPanel",function(...) module(...,_SU"BasePanel",_PS)
brochureCopyData=g.mainData.brochureCopyData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureCopyGiftCheckGiftItem=_RM"brochure.copy.BrochureCopyGiftCheckGiftItem"
BrochureCopyGiftCheckHeroItem=_RM"brochure.copy.BrochureCopyGiftCheckHeroItem"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_gift_check")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
a:regNote()
a:setDataToUI()
end
function initComp(a)
local b=a.panel:getUIByName("ListView_hero")
b:setTouchEnabled(true)
a.heroLVA=ListViewWithBaseCellAdapter:new()
a.heroLVA:regUI(b,BrochureCopyGiftCheckHeroItem,120,0,1,130,0)
local c=a.panel:getUIByName("ListView_gift")
c:setTouchEnabled(true)
a.giftLVA=ListViewWithBaseCellAdapter:new()
a.giftLVA:regUI(c,BrochureCopyGiftCheckGiftItem,60,0,1,680,0)
end
function setDataToUI(a)
local b=g.mainData.heroFormationData
local c={}
for d=1,6 do
local e=b:getHeroInfo(d)
if e then
table.insert(c,e)
end
end
a.heroList=c
a.heroLVA:resetData(c)
a.heroLVA:selectedIndex(1)
end
function onSelectHero(a,b)
local c=b.data
local d=brochureCopyData.hero_gift[c]
if d then
a.giftLVA:resetData(d)
else
a.giftLVA:resetData({})
end
end
function getName(a)return g.panelNameConst.brochureCopyGiftCheckPanel end
function clear(a)
a:removeNote()
if a.heroLVA then
a.heroLVA:dispose()
end
if a.giftLVA then
a.giftLVA:dispose()
end
super.clear(a)
end
function regNote(a)
regNotification(g.noteConst.BROCHURECOPY_CHECKGIFT_CHOOSE,a.onSelectHero,a)
end
function removeNote(a)removeNotification(g.noteConst.BROCHURECOPY_CHECKGIFT_CHOOSE,a)end end)
_R("game/modules/brochure/copy/BrochureCopyPanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"brochureCopyData=g.mainData.brochureCopyData brochureCopyProxy=_RM("brochure.copy.BrochureCopyProxy"):ins()BrochureCopyPlayerItem=_RM"brochure.copy.BrochureCopyPlayerItem"UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate
function ctor(a,b,c)super.ctor(a,b)a.playerTb={}a.extendInfo=true brochureCopyProxy:checkDataAvialable(function(...)a:initPanel()end)end
function initPanel(a)a.panel=g.baseJsonUI:new"UI_brochureCopy_main"a:addWidget(a.panel)a:loadRes()a:initComp()a:regNote()a:setDataToUI()a:processState()brochureCopyData.isEnter=true brochureCopyData:setRedPoint(false)end
function initComp(a)a.chapterLab=a.panel:getUIByName"Label_chapter"a.chapterName=a.panel:getUIByName"Label_chapter_name"a.challengeNum=a.panel:getUIByName"Label_challengeNum"a.scoreLab=a.panel:getUIByName"Label_score"a.jingshiCoin=a.panel:getUIByName"Label_jingshiCoin"a.starCoin=a.panel:getUIByName"Label_starCoin"a.leftInfoPnl=a.panel:getUIByName"Panel_leftInfo"a.allPnl=a.panel:getUIByName"Panel_all"a.startPnl=a.panel:getUIByName"Panel_start"a.notOpenImg=a.panel:getUIByName"Image_notOpen"a.openBtn=a.panel:getUIByName"Button_open"a.sweepBtn=a.panel:getUIByName"Button_sweep"a.numDataImg=a.panel:getUIByName"Image_numDataBg"a.playerPnl=a.panel:getUIByName"Panel_player"a.titleImg=a.panel:getUIByName"Image_titleBg"a.bgImg1=a.panel:getUIByName"Image_bg1"for b=1,3 do local c=BrochureCopyPlayerItem:new()c:setPosition(ccp(-140,0))a.panel:getUIByName("Panel_player"..b):addChild(c)a.playerTb[b]=c end a.openBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.sweepBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)local d=g.spineSpriteManager:getEffectSprite("rukou_xia","rukou_xia")a.bgImg1:addChild(d)local e=g.spineSpriteManager:getEffectSprite("rukou_shang","rukou_shang")a.bgImg1:addChild(e)local f=g.spineSpriteManager:getEffectSprite("tiaozhan_zuo","tiaozhan_zuo")a.startPnl:addChild(f)f:setPosition(ccp(568,384))local h=g.spineSpriteManager:getEffectSprite("tiaozhan_you","tiaozhan_you")a.startPnl:addChild(h)h:setPosition(ccp(568,384))local i=g.spineSpriteManager:getEffectSprite("tiaozhan_shang","tiaozhan_shang")a.startPnl:addChild(i)i:setPosition(ccp(568,384))d:playAnimation("rukou_xia",true)e:playAnimation("rukou_shang",true)e:pause()f:playAnimation("tiaozhan_zuo",true)f:pause()h:playAnimation("tiaozhan_you",true)h:pause()i:playAnimation("tiaozhan_shang",true)i:pause()a.openSpineFlag=d a.openSpineGate=e a.walkSpine1=f a.walkSpine2=h a.walkSpine3=i a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function setDataToUI(a)if brochureCopyData.isOpen then local b=g.mainData.userdata a.jingshiCoin:setText(b.brochure_coin)a:refreshResData()a:refreshProcessData()end end
function processState(a)if brochureCopyData.isOpen then a.notOpenImg:setVisible(false)local b=brochureCopyData.progress if b==1 or b>brochureCopyData.copyLen then a.playerPnl:setVisible(false)a.sweepBtn:setVisible(false)a.titleImg:setVisible(false)else a.bgImg1:setVisible(false)a:showSweepBtn()a.openBtn:setVisible(false)end else a.playerPnl:setVisible(false)a.sweepBtn:setVisible(false)a.titleImg:setVisible(false)a.numDataImg:setVisible(false)a.openBtn:setVisible(false)end end
function refreshResData(a)a.challengeNum:setText(brochureCopyData.challenge_num)a.scoreLab:setText(brochureCopyData.score)a.starCoin:setText(brochureCopyData.star_coin)end
function refreshProcessData(a)local b=brochureCopyData.progress if b>brochureCopyData.copyLen then else local c=g.databaseManager.brochureCopyMainReader:getRowById(b)a.chapterLab:setText(string.format(lang"qw_19",g.util:getChineseByNum(b)))a.chapterName:setText(c.strongh_name)a:refreshEnemy()end end
function refreshEnemy(a)for b=1,3 do a.playerTb[b]:setData(brochureCopyProxy.enemy[b],b,a)end end
function loadRes(a)g.assetManager:loadRes"common/gongchengluediTX_kaimen"g.assetManager:loadRes"common/xingyunbx_dakai_D"g.assetManager:loadRes"MagicEffect/wujiangchuzhangB_1"g.assetManager:loadRes"MagicEffect/wujiangchuzhangB_2"end
function removeRes(a)g.assetManager:removeRes"common/gongchengluediTX_kaimen"g.assetManager:removeRes"common/xingyunbx_dakai_D"g.assetManager:removeRes"MagicEffect/wujiangchuzhangB_1"g.assetManager:removeRes"MagicEffect/wujiangchuzhangB_2"end
function onBrochureCoinChg(a)a.jingshiCoin:setText(g.mainData.userdata.brochure_coin)end
function regNote(a)regNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG,a.refreshResData,a)regNotification(g.noteConst.BROCHURECOPY_ON_PROGRESS,a.onProgress,a)regNotification(g.noteConst.BROCHURECOPY_PLAY_PROGRESS,a.onPlayProgress,a)g.mainData.userdata:bindSetter("brochure_coin",a.onBrochureCoinChg,a)end
function removeNote(a)removeNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG,a)removeNotification(g.noteConst.BROCHURECOPY_ON_PROGRESS,a)removeNotification(g.noteConst.BROCHURECOPY_PLAY_PROGRESS,a)g.mainData.userdata:unbindSetter("brochure_coin",a)end
function onProgress(a)a:refreshProcessData()a:prepareUIForMotion()end
function onPlayProgress(a)local b=brochureCopyData.progress if b<=brochureCopyData.copyLen then a:startProgressMotion()end end
function createTabEvent(a)local b={}b.Button_back=function()a:close()end b.Button_plus=function()local b=g.databaseManager.brochureCopyConfigReader:getRowById(1)local c=b.price[#b.price][1]-brochureCopyData.buy_num if c<=0 then g.alertSuspend:showAlert(lang"translate_246")else local d=g.util.getCostByTimes(b.price,brochureCopyData.buy_num)local e=function()brochureCopyProxy:buyChallengeNum(function(...)g.alertSuspend:showAlert(lang"qw_33")AudioEngine.playEffectByID(428)a:refreshResData()end)end local f={sureCb=e,tip1=string.format(lang"translate_1413",d),tip2=string.format(lang"arena_22",c),rest=g.mainData.userdata:getAllGold(),spendNum=d}g.moduleManager.open(g.panelNameConst.brochureCopyBuyConfirmPanel,f)end end b.Button_rank=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.BROCHURE_COPY,g.ranklistConst.BROCHURE_COPY_SCORE})end b.Button_formation=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,40)end b.Button_gift=function()g.moduleManager.open(g.panelNameConst.brochureCopyGiftCheckPanel)end b.Button_open=function()local b=brochureCopyData.progress if b>brochureCopyData.copyLen then g.alertSuspend:showAlert(lang"translate_1414")else a:startOpenMotion()end end b.Button_shop=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_BROCHURE)end b.Button_sweep=function()if brochureCopyData.progress==1 then g.moduleManager.open(g.panelNameConst.brochureCopySweepPanel)else g.alertSuspend:showAlert(lang"translate_2024")end end return b end
function showSweepBtn(a)a.sweepBtn:setVisible(true)end
function setExtendCompState(a,b)a.extendInfo=b if a.extendInfo then a.arrowBtn:setPosition(ccp(222,356))a.leftInfoPnl:setScaleX(1)a.arrowBtn:setScaleY(1)else a.arrowBtn:setPosition(ccp(15,356))a.leftInfoPnl:setScaleX(0)a.arrowBtn:setScaleY(-1)end end
function extendInfoHandler(a)if a.extendInfo then a.leftInfoPnl:runAction(CCScaleTo:create(20/FrameRate,0,1))a.arrowBtn:runAction(CCMoveBy:create(20/FrameRate,ccp(-207,0)))a.arrowBtn:setTouchEnabled(true)a.arrowBtn:setScaleY(-1)local b=function(...)a.arrowBtn:setTouchEnabled(true)end UIEffectUtil:delayDoCallback(a.arrowBtn,20,b)a.extendInfo=false else a.leftInfoPnl:runAction(CCScaleTo:create(20/FrameRate,1,1))a.arrowBtn:runAction(CCMoveBy:create(20/FrameRate,ccp(207,0)))a.arrowBtn:setTouchEnabled(true)a.arrowBtn:setScaleY(1)local c=function(...)a.arrowBtn:setTouchEnabled(true)end UIEffectUtil:delayDoCallback(a.arrowBtn,20,c)a.extendInfo=true end end
function startOpenMotion(a)AudioEngine.playEffectByID(535)a.openBtn:setVisible(false)if a.openSpineGate then a.openSpineGate:pause()end a.bgImg1:setVisible(false)a:startProgressMotion()end
function startProgressMotion(a)if a.walkSpine1 then a.walkSpine1:playAnimation("tiaozhan_zuo",true)a.walkSpine1:pause()end if a.walkSpine2 then a.walkSpine2:playAnimation("tiaozhan_you",true)a.walkSpine2:pause()end if a.walkSpine3 then a.walkSpine3:playAnimation("tiaozhan_shang",true)a.walkSpine3:pause()end a.bgImg1:setVisible(false)a.openBtn:setVisible(false)a.allPnl:setVisible(true)a.playerPnl:setVisible(true)a.titleImg:setVisible(true)for b=1,3 do a.playerTb[b]:playEnter()end a:showSweepBtn()end
function prepareUIForMotion(a)local b=brochureCopyData.progress if b>brochureCopyData.copyLen then a.playerPnl:setVisible(false)a.sweepBtn:setVisible(false)a.titleImg:setVisible(false)a.openBtn:setVisible(true)a.bgImg1:setVisible(true)else a:startProgressMotion()end end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_plus=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_rank=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gift=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_open=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.brochureCopyPanel end
function clear(a)a:removeNote()if a.openSpineGate then a.openSpineGate:dispose()end if a.walkSpine1 then a.walkSpine1:dispose()end if a.walkSpine2 then a.walkSpine2:dispose()end if a.walkSpine3 then a.walkSpine3:dispose()end for b=1,3 do a.playerTb[b]:dispose()end brochureCopyData.isEnter=false a:removeRes()super.clear(a)end end)
_R("game/modules/brochure/copy/BrochureCopyPlayerItem",function(...) module(...,_SU"BaseUI",_PS)brochureCopyData=g.mainData.brochureCopyData brochureCopyProxy=_RM("brochure.copy.BrochureCopyProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"HeroInfo=_RS"heroOther.HeroInfo"DIFFICULT_IMG_CONST={"jiandan","putong","kunnan"}
function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new"UI_brochureCopy_challenge_npc"a:addChild(a.panel)a.lvLab=a.panel:getUIByName"Label_lv"a.nameLab=a.panel:getUIByName"Label_name"a.difficultImg=a.panel:getUIByName"Image_difficult"a.starMultiple=a.panel:getUIByName"Label_starMultiple"a.baseScore=a.panel:getUIByName"Label_baseScore"a.percentLab=a.panel:getUIByName"Label_percent"a.playerPnl=a.panel:getUIByName"Panel_player"a.rewardLV=a.panel:getUIByName"ListView_rewards"a.allPnl=a.panel:getUIByName"Panel_all"a.shaderPnl=a.panel:getUIByName"Panel_shader"a.armBg=a.panel:getUIByName"Panel_armBg"a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)a.panel:getUIByName"Panel_fc":addChild(a.fcLab)a.panel:getUIByName"Button_challenge":enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function setData(a,b,c,d)a.data=b a.index=c a.parent=d local e=g.databaseManager.brochureCopyMainReader:getRowById(brochureCopyData.progress)a.rewardLV:removeAllItems()if a.playerLihui then a.playerLihui:dispose()a.playerLihui:removeFromParentAndCleanup(true)a.playerLihui=nil end a:addLihuiSprite(b)a.fcLab:setText(b.fight_force)a.lvLab:setText(string.format("LV.%d",b.level))a.nameLab:setText(string.format("%s.S%d",b.uname,b.server_id%10000))a.percentLab:setText(string.format("%s%%",e.up_percent[c]/100))a.difficultImg:loadTexture(string.format("%spublic_word_%s.png",g.resPathConst.PublicWordSource,DIFFICULT_IMG_CONST[c]))a.starMultiple:setText(e.star_multiple[c])a.baseScore:setText(e.basics_integral[c])local f=e["strongh_reward"..c]if g.mainData.userdata.level>=g.mainData.userdata.currentConfig.brochure_darkgold_open then f=e["strongh_darkgold_reward"..c]elseif g.mainData.userdata.level>=g.mainData.userdata.currentConfig.brochure_gold_open then f=e["strongh_level_reward"..c]end for h,i in ipairs(f)do local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a.rewardLV:pushBackCustomItem(j)end end
function addLihuiSprite(a)local b=a.data local c=g.databaseManager.heroReader:getRowById(b.utid)local d=1 if b.dress_id>0 then local e=g.databaseManager.fashionReader:getRowById(b.dress_id)d=e.lihui_id[c.sex]else d=c.lh_id end if tonumber(c.lihui_background)==1 then a.playerLihui=g.spineSpriteManager:getLihuiSprite(d)else a.playerLihui=g.spineSpriteManager:getLihuiSpineSprite(d)end a.playerPnl:addChild(a.playerLihui)local f=c.lihui_offset a.playerLihui:setPosition(ccp(f[1],f[2]))a.playerLihui:setScale(.7)end
function createTabEvent(a)local b={}b.Button_check=function()brochureCopyProxy:getPlayerFormation(a.index)end b.Button_challenge=function()brochureCopyProxy:attack(a.index)end return b end
function playEnter(a)a.allPnl:setVisible(true)a.shaderPnl:setTouchEnabled(false)if true then return end end
function createTabSound(a)local b={}b.Button_check=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_challenge=50 return b end
_B(_M,"createInstance",199)
function dispose(a)if a.playerLihui then a.playerLihui:dispose()a.playerLihui:removeFromParentAndCleanup(true)a.playerLihui=nil end super.dispose(a)end end)
_R("game/modules/brochure/copy/BrochureCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil FightProxy=require"game.battle.fight.FightProxy":ins()FormationProxy=_RM("formation.FormationProxy"):ins()EVENT_TB={g.panelNameConst.brochureCopyFetchRewardPanel,g.panelNameConst.brochureCopyChestPanel,g.panelNameConst.brochureCopyAddBrochurePanel}brochureCopyData=g.mainData.brochureCopyData HeroFormationInfo=_RS"heroOther.HeroFormationInfo"CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.tmpData={}end
function _moduleRequestMethodName(a)return g.netConst.CS_BROCHURECOPY_GETINFO_ENTER end
_B(_M,"_moduleRequestArgs",37)
function parseData(a,b)a.enemy={}if brochureCopyData.isOpen and brochureCopyData.progress<=brochureCopyData.copyLen then a:processEnemy(b.enemy)end end
function essentialData(a)return{g.mainData.brochureCopyData}end
function buyChallengeNum(a,b)if not brochureCopyData.isok then g.alertSuspend:showAlert(lang"translate_1415")return end local c=g.databaseManager.brochureCopyConfigReader:getRowById(1)local d=g.util.getCostByTimes(c.price,brochureCopyData.buy_num)local e=g.mainData.userdata if e.gold<d then g.alertSuspend:showAlert(lang"world_team_23")else g.network:sendMsg(g.netConst.CS_BROCHURECOPY_BUYCHALLENGENUM,function(c,e)a:onBuyChallengeNum(c,b,d)end,{1})end end
function onBuyChallengeNum(a,b,c,d)local e=g.mainData.userdata g.mainData.userdata:delGoldRecharge(d)brochureCopyData.challenge_num=brochureCopyData.challenge_num+1 brochureCopyData.buy_num=brochureCopyData.buy_num+1 if c then c()end end
function attack(a,b)if not brochureCopyData.isok then g.alertSuspend:showAlert(lang"translate_1415")return end if brochureCopyData.challenge_num<=0 then local c=g.databaseManager.brochureCopyConfigReader:getRowById(1)local d=c.price[#c.price][1]-brochureCopyData.buy_num if d<=0 then g.alertSuspend:showAlert(lang"translate_246")else local e=g.util.getCostByTimes(c.price,brochureCopyData.buy_num)local f=function()a:buyChallengeNum(function(...)g.alertSuspend:showAlert(lang"qw_33")AudioEngine.playEffectByID(428)sendNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG)end)end local h={sureCb=f,tip1=string.format(lang"translate_1413",e),tip2=string.format(lang"arena_22",d),rest=g.mainData.userdata:getAllGold(),spendNum=e}g.moduleManager.open(g.panelNameConst.brochureCopyBuyConfirmPanel,h)end else g.network:sendMsg(g.netConst.CS_BROCHURECOPY_ATTACK,function(c,d)a:onAttack(c,b)end,{b})end end
function onAttack(a,b,c)local d=a.enemy[c]local e=g.mainData.userdata FightProxy:decodeFightReport(b.battleRecord)FightProxy:setFightOperateType{1}local f={myInfo={name=e.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=e.utid},oppoInfo={name=d.name,quality=d.quality,fc=d.fight_force,htid=d.utid}}local h=g.databaseManager.brochureCopyConfigReader:getRowById(1).copy_jump local i={}i.isJump=true if e.vip>=h[2]or e.level>=h[1]then else i.jumpConditionStr=string.format(lang"translate_1416",h[1],h[2])end i.jumpRound=1 FightProxy:setFightBaseData(i)a.battleCB=function()a:fightEndProcess(b,c,f)end g.battleManager:creatFight(g.fightConst.BROCHURE_COPY,f)end
function fightEndProcess(a,b,c,d)local e=CopyAccountDto:new()e.myInfo=d.myInfo e.friendInfo=d.oppoInfo e.type=CopyAccountDto.TYPE_BROCHURE_COPY e.htid=e.myInfo.htid e.fightReport=b.battleRecord e.fightReportId=b.brid if b.result==1 then local f=g.databaseManager.brochureCopyMainReader:getRowById(brochureCopyData.progress)if brochureCopyData.progress<brochureCopyData.copyLen then a.enemy={}a:processEnemy(b.enemy)end e.starStatus=b.starStatus local h=b.star local i=h*f.star_multiple[c]local j=h*f.basics_integral[c]brochureCopyData.star_coin=brochureCopyData.star_coin+i brochureCopyData.score=brochureCopyData.score+j local k=f["strongh_reward"..c]if g.mainData.userdata.level>=g.mainData.userdata.currentConfig.brochure_darkgold_open then k=f["strongh_darkgold_reward"..c]elseif g.mainData.userdata.level>=g.mainData.userdata.currentConfig.brochure_gold_open then k=f["strongh_level_reward"..c]end g.rewardManager:addRewardsByFixTb(k,false)brochureCopyData.progress=brochureCopyData.progress+1 e.resource={{47,0,j},{48,0,i}}e.starNum=h e.drop=k e.backCb=function()g.moduleManager.backScene()a:openEventPanel(f.event_id,b.eventData)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=e})sendNotification(g.noteConst.BROCHURECOPY_ON_PROGRESS)else e.backCb=function()g.moduleManager.backScene()end brochureCopyData.challenge_num=brochureCopyData.challenge_num-1 g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=e})end sendNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG)end
function getPlayerFormation(a,b)if not brochureCopyData.isok then g.alertSuspend:showAlert(lang"translate_1415")return end g.network:sendMsg(g.netConst.CS_BROCHURECOPY_CHECK_FORMATION,function(c,d)a:onGetPlayerFormation(c,b)end,{b})end
_B(_M,"onGetPlayerFormation",4587)
function getRewardEvent(a,b)if not brochureCopyData.isok then g.alertSuspend:showAlert(lang"translate_1415")return end g.network:sendMsg(g.netConst.CS_BROCHURECOPY_REWARD_EVENT,function(c,d)a:onGetRewardEvent(c,b)end,{})end
_B(_M,"onGetRewardEvent",103)
function getChestEvent(a,b,c)if not brochureCopyData.isok then g.alertSuspend:showAlert(lang"translate_1415")return end g.network:sendMsg(g.netConst.CS_BROCHURECOPY_CHEST_EVENT,function(d,e)a:onGetChestEvent(d,b,c)end,{b})end
function onGetChestEvent(a,b,c,d)local e=g.util:parseDropsToTable(b.reward)g.rewardManager:addRewardsByFixTb(e,false)if d then d(b)end end
function getBrochureEvent(a,b,c,d,e)if not brochureCopyData.isok then g.moduleManager.close(g.panelNameConst.brochureCopyAddBrochurePanel)g.alertSuspend:showAlert(lang"translate_1415")return end local f=false if next(b)==nil then f=true end if f then g.moduleManager.close(g.panelNameConst.brochureCopyAddBrochurePanel)sendNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG)if e then e()end else g.network:sendMsg(g.netConst.CS_BROCHURECOPY_BROCHURE_EVENT,function(d,f)a:onGetBrochureEvent(d,b,c,e)end,{b,d})end end
function onGetBrochureEvent(a,b,c,d,e)brochureCopyData.star_coin=d local f=brochureCopyData.hero_gift for h,i in pairs(c)do if f[h]then for j,k in ipairs(i)do table.insert(f[h],k)end else f[h]=i end end g.moduleManager.close(g.panelNameConst.brochureCopyAddBrochurePanel)sendNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG)if e then e()end end
function sweep(a,b,c)if not brochureCopyData.isok then g.moduleManager.close(g.panelNameConst.brochureCopyAddBrochurePanel)g.alertSuspend:showAlert(lang"translate_1415")return end if g.mainData.userdata:getAllGold()<c then g.alertSuspend:showAlert(lang"world_team_23")else local d=g.databaseManager.brochureCopyConfigReader and g.databaseManager.brochureCopyConfigReader:getRowById(1)if d and tonumber(g.mainData.userdata.vip or 0)<(d.brochureCopy_sweep_vip or 0)and tonumber(g.mainData.userdata.level or 0)<(d.brochureCopy_sweep_lv or 0)then g.moduleManager.close(g.panelNameConst.brochureCopyAddBrochurePanel)a:attack(3)return end g.network:sendMsg(g.netConst.CS_BROCHURECOPY_SWEEP,function(b,d)a:onSweep(b,c)end,{b})end end
function onSweep(a,b,c)if brochureCopyData.progress<brochureCopyData.copyLen then a.enemy={}a:processEnemy(b.enemy)end g.mainData.userdata:delGoldRecharge(c)brochureCopyData.progress=brochureCopyData.progress+#brochureCopyData.sweep_data brochureCopyData.star_coin=brochureCopyData.star_coin+b.star brochureCopyData.score=brochureCopyData.score+b.score g.moduleManager.close(g.panelNameConst.brochureCopySweepPanel)a.tmpData.brochure=b.eventData.brochure if#a.tmpData.brochure>0 then a.tmpData.sweepIndex=1 a:sweepAddBrochure()else sendNotification(g.noteConst.BROCHURECOPY_PLAY_PROGRESS)if brochureCopyData.progress>brochureCopyData.copyLen then g.moduleManager.open(g.panelNameConst.brochureCopyCompleteRewardPanel)end end g.alertSuspend:showAlert(lang"translate_2025")local d=g.util:mergeRewards(g.util:mergeTable(b.reward,g.util:parseDropsToTable(b.drop)))g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)sendNotification(g.noteConst.BROCHURECOPY_ON_RESOURCE_CHG)sendNotification(g.noteConst.BROCHURECOPY_ON_PROGRESS)end
function sweepAddBrochure(a)local b=a.tmpData.brochure local c=a.tmpData.sweepIndex if c<=#b then local d=b[c]g.moduleManager.open(g.panelNameConst.brochureCopyAddBrochurePanel,{data=d.brochure,cb=function()a:sweepAddBrochure()end,progress=d.progress})c=c+1 a.tmpData.sweepIndex=c else sendNotification(g.noteConst.BROCHURECOPY_PLAY_PROGRESS)if brochureCopyData.progress>brochureCopyData.copyLen then g.moduleManager.open(g.panelNameConst.brochureCopyCompleteRewardPanel)end end end
function openEventPanel(a,b,c)local d=g.databaseManager.brochureCopyEventReader:getRowById(b)callback=function()sendNotification(g.noteConst.BROCHURECOPY_PLAY_PROGRESS)if brochureCopyData.progress>brochureCopyData.copyLen then g.moduleManager.open(g.panelNameConst.brochureCopyCompleteRewardPanel)end end g.moduleManager.open(EVENT_TB[d.type],{sData=d,data=c,cb=callback,progress=brochureCopyData.progress-1})end
function processEnemy(a,b)local c=g.databaseManager.brochureCopyMainReader:getRowById(brochureCopyData.progress)for d,e in pairs(type(b)=="table"and b or{})do local f=tonumber(d)a.enemy[f]=e end end end)
_R("game/modules/brochure/copy/BrochureCopyRankListRewardComp",function(...) module(...,_SM"ranklist.components.RanklistSelfNormalItem",_PS)
function initLayout(a)
super.initLayout(a)
a.panel2=g.baseJsonUI:new("UI_brochureCopy_reward_preview_title")
a:addChild(a.panel2)
end
function updateView(a)
if g.ranklistConst.BROCHURE_COPY_REWARD==a._type then
a._panel:setVisible(false)
a.panel2:setVisible(true)
else
a._panel:setVisible(true)
a.panel2:setVisible(false)
super.updateView(a)
end
end end)
_R("game/modules/brochure/copy/BrochureCopyRankListRewardItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
function ctor(a,b)
super.ctor(a)
a.rankLab=a.contentPanel:getUIByName("Label_rewardRank")
a.rewardLV=a.contentPanel:getUIByName("ListView_reward")
end
function getContentPanel(a)return g.baseJsonUI:new("UI_brochureCopy_reward_preview_cell")end
function refreshContent(a)
if a.contentIndex<4 then
a.rankLab:setVisible(false)
else
a.rankLab:setVisible(true)
a.rankBgIcon:setVisible(false)
end
a.rankLabel:setText("")
a.rankLab:setText(string.format("%d~%d",a.data.rank[1],a.data.rank[2]))
local b=a.data.rank_reward
if g.mainData.userdata.level>=g.mainData.userdata.currentConfig["brochure_darkgold_open"]then
b=a.data.rank_darkgold_reward
end
for c,d in ipairs(b)do
rewardIcon=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local e=g.priceIconFactory:getNameByTable(d)
local f=g.priceIconFactory:getPriceQualityByTypeAndID(d[1],d[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
end
_B(_M,"clearData",1284) end)
_R("game/modules/brochure/copy/BrochureCopySweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)
brochureCopyData=g.mainData.brochureCopyData
DIFFICULT_CONST={
{lang("translate_2026"),{0xcd,0xa2,0x8d}},
{lang("ui_314"),{0x1b,0xa2,0x1b}},
{lang("translate_2027"),{0x1f,0x7b,0xd1}},
}
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_sweep_cell")
a:addChild(a.panel)
a.des1=a.panel:getUIByName("Label_des1")
a.des2=a.panel:getUIByName("Label_des2")
end
function setData(a,b,c)
local d=DIFFICULT_CONST[b]
a.des1:setText(string.format(lang("qw_38"),c))
a.des2:setText(d[1])
a.des1:setColor(ccc3(unpack(d[2])))
a.des2:setColor(ccc3(unpack(d[2])))
end
_B(_M,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/brochure/copy/BrochureCopySweepPanel",function(...) module(...,_SU"BasePanel",_PS)
brochureCopyData=g.mainData.brochureCopyData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureCopySweepItem=_RM"brochure.copy.BrochureCopySweepItem"
brochureCopyProxy=_RM("brochure.copy.BrochureCopyProxy"):ins()
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_brochureCopy_sweep")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
a:regNote()
a:setDataToUI()
end
function initComp(a)
a.targetLab=a.panel:getUIByName("Label_target")
a.openNumLab=a.panel:getUIByName("Label_num")
a.costLab=a.panel:getUIByName("Label_cost")
local b=a.panel:getUIByName("ListView_main")
b:setTouchEnabled(true)
a.mainLVA=ListViewWithBaseCellAdapter:new()
a.mainLVA:regUI(b,BrochureCopySweepItem,80,0,5,80,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
a.mainLVA:resetData(brochureCopyData.sweep_data)
a.targetLab:setText(string.format(lang("translate_2028"),#brochureCopyData.sweep_data))
local b=g.databaseManager.brochureCopyMainReader
local c=g.databaseManager.brochureCopyEventReader
local d
local e=0
for f=1,#brochureCopyData.sweep_data do
local h=b:getRowById(f).event_id
local i=c:getRowById(h)
if i.type==2 then
d=i
e=e+1
end
end
if e>0 then
a.min=1
a.max=d.event2_box_num
else
a.min=0
a.max=0
end
a.boxNum=e
a.boxSData=d
a:setOpenNum(a.min)
end
function createTabEvent(a)
local b={}
b["Button_add"]=
function()
a:setOpenNum(a.openNum+1)
end
b["Button_reduce"]=
function()
a:setOpenNum(a.openNum-1)
end
b["Button_confirm"]=
function()
if#brochureCopyData.sweep_data==0 then
g.alertSuspend:showAlert(lang("translate_2029"))
else
brochureCopyProxy:sweep(a.openNum,a.cost)
end
end
b["Button_cancel"]=
function()
a:close()
end
return b
end
function createTabSound(a)
local b={}
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reduce"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setOpenNum(a,b)
if b>=a.min and b<=a.max then
local c=0
local d=a.boxSData
for e=1,b do
c=c+g.util.getCostByTimes(d.event2_reward_price,e-1)
end
a.cost=c*a.boxNum
a.costLab:setText(a.cost)
a.openNum=b
a.openNumLab:setText(b)
end
end
function getName(a)return g.panelNameConst.brochureCopySweepPanel end
function clear(a)
a:removeNote()
if a.mainLVA then
a.mainLVA:dispose()
end
super.clear(a)
end
_B(_M,"regNote",2,"removeNote",2) end)
_R("game/modules/brochure/darkGold/BrochureDarkGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
BrochureDarkGoldUtil=_RM"brochure.darkGold.BrochureDarkGoldUtil"
_B(_M,"ctor",152,"initLayout",3894,"setData",8191,"createInstance",239) end)
_R("game/modules/brochure/darkGold/BrochureDarkGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",7259)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.arm=b.arm
a.rank=b.rank-1
for d=1,8 do
local e=g.databaseManager.brochureDarkGoldUpReader:getRowById(a.rank*8+d)
local f=a.rank
if d==8 then
f=f+1
end
a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d%8))
if e.cost1 and e.cost1[1]then
a["_lblItemName"..d]:setText(g.itemFactory:getRecord(e.cost1[1][2]).name)
a["_lblNum"..d]:setText("×"..e.cost1[1][3])
end
end
a["_lblItemName8"]:setText(g.itemFactory:getRecord(a.arm.dbItem.darkGold_cost_id).name)
a["_lblNum8"]:setText("×"..a.arm.dbItem.darkGold_cost_num[a.rank+1])
local h=g.databaseManager.brochureDarkGoldUpReader:getRowById(a.rank*8+8)
a["_lblItemName9"]:setText(g.itemFactory:getRecord(h.cost2[1][2]).name)
a["_lblNum9"]:setText("×"..h.cost2[1][3])
end
_B(_M,"createInstance",239) end)
_R("game/modules/brochure/darkGold/BrochureDarkGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
BrochureDarkGoldAttrItemAttr=_RM"brochure.darkGold.BrochureDarkGoldAttrItemAttr"
BrochureDarkGoldAttrItemCost=_RM"brochure.darkGold.BrochureDarkGoldAttrItemCost"
ArmConst=_RC"ArmConst"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_darkGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
b:setText(lang("translate_2228"))
end
function _onAttr(a)
a.listView:removeAllItems()
local b=BrochureDarkGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
if a.args["darkGold_gift"]and a.args["darkGold_gift"][2]then
local c=ArmDarkGoldAttrItemGift:new()
c:setData({a.args["darkGold_gift"]})
a.listView:pushBackCustomItem(c)
end
end
function _onCost(a)
a.listView:removeAllItems()
local b=a.args.arm
local c=BrochureDarkGoldAttrItemCost:new()
c:setData(a.args)
a.listView:pushBackCustomItem(c)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.brochureDarkGoldAttrPanel end end)
_R("game/modules/brochure/darkGold/BrochureDarkGoldGiftPanel",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_jewel_darkGold_gift")
a.panel_title=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a:addChild(a.panel)
end
function setDbItem(a,b)local c=b["darkGold_gift"]a:setData(c,0)end
function setItem(a,b)
local c=b["dbItem"]["darkGold_gift"]
local d=b.darkGold_rank
local e=d
if b:isDarkGoldMax()and b:isPurpleGoldMax()then
e=d-1
end
a:setData(c,e)
end
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
if b==nil then return end
for f=#b,1,-1 do
local h=b[f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i<=c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
l="42cd46"
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("zyl_bag_46")
local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)
if(i>c)then
p=string.format(lang("translate_2631"),i)..p
end
p="<>"..p
local q,r=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(q,CCSize(a._container:getSize().width-e-20,0),r)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.panel_title:setPositionY(d)
local s=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+s))
end end)
_R("game/modules/brochure/darkGold/BrochureDarkGoldPanel",function(...) module(...,_SM"armDarkGold.ArmDarkGoldPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
BrochureProxy=_RM"brochure.ext.BrochureProxy"
BrochureDarkGoldUtil=_RM"brochure.darkGold.BrochureDarkGoldUtil"
arm=nil
function ctor(a,b,c)
super.super.ctor(a,b,c)
a.arm=c[1]
a.callback=c[2]
a._proxy=BrochureProxy:ins()
a:loadRes()
a:initLayout()
a:initData()
a:regNote()
a:panelReady()
end
function getJsonName(a)return"UI_brochure_darkGold_1"end
function getDarkGoldRankMax(a)
local b=g.mainData.userdata.currentConfig["brochure_darkGold_num"]
return b[1],b[2]
end
function getDarkGoldUpReader(a)return g.databaseManager.brochureDarkGoldUpReader end
_B(_M,"getEffectPos",543,"addArmBg",5949)
function updateCondition(a)
if a.arm:isDarkGoldMax()then
a._lb_gold_condition:setText(lang("translate_2396"))
a._btn_darkGold:setVisible(false)
elseif a.arm.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
a._lb_gold_condition:setText(lang("translate_2629"))
a._btn_darkGold:setVisible(false)
elseif a.arm.progress_level<a:getDarkGoldUpReader():getRowById(a.arm.darkGold_level_attr_index+1).star_level then
a._lb_gold_condition:setText(string.format(lang("translate_2630"),a:getDarkGoldUpReader():getRowById(a.arm.darkGold_level_attr_index+1).star_level))
a._btn_darkGold:setVisible(false)
else
a._btn_darkGold:setVisible(true)
a._lb_gold_condition:setText("")
end
end
function updateAttrValue(a)
if a.arm:isDarkGoldMax()then
a:updateAttrLayer()
a.label_attr_all:setText("")
else
local b,c=a.arm:getNextDarkGoldRankAndLevel()
local d=a:getDarkGoldUpReader()
local e,f=a:getDarkGoldRankMax()
if b>=e then
a.label_level_after:setText(lang("ui_3892"))
elseif a.select_level==f then
a.label_level_after:setText(string.format(lang("translate_2307"),a.arm["darkGold_rank"]+1,0))
else
a.label_level_after:setText(string.format(lang("translate_2307"),b,a.select_level))
end
local h=a.arm.darkGold_rank*f+a.select_level
local i=h
local j=d:getRowById(i)
local k=j["darkGold_attrs_all"]or{}
if#k>0 then
a.panel_attr_before:setVisible(false)
a.panel_attr_after:setVisible(false)
local l=lang("translate_1773")
l=string.format(lang("translate_2395"),j.morale)..l
local m=#k
for n,o in pairs(k)do
local p=g.databaseManager.affixReader:getName(o[1])
l=l..p..": "..o[2]
if n<m then
l=l.."\n"
end
end
a.label_attr_all:setText(l)
local q,r=a.arm:getDarkGoldRankAndLevel()
local s,t=BrochureDarkGoldUtil:getAttr(a.arm,q,r)
a.attrMap_before=t
local u,v=a.arm:getNextDarkGoldRankAndLevel()
local w=BrochureDarkGoldUtil:getAttr(a.arm,u,v)
a.attrMap_after=w
else
a:updateAttrLayer()
end
end
end
function updateAttrLayer(a)
a.panel_attr_before:setVisible(true)
a.label_attr_all:setText("")
local b,c=a.arm:getDarkGoldRankAndLevel()
local d,e=BrochureDarkGoldUtil:getAttr(a.arm,b,c)
a.attrMap_before=e
if(a.arm:isDarkGoldMax())then
a.label_level_after:setText(" ")
a.panel_attr_after:setVisible(false)
a._panel:getUIByName("Image_jiantou1"):setVisible(false)
for f=1,5 do
local h=d[f]
if h then
local i=h[1]
local j=h[2]
local k
local l
if i~=9999999 then
k=g.databaseManager.affixReader:getName(i)
l=g.databaseManager.affixReader:getShowValue(i,j)
else
k=lang("translate_2327")
l=j
end
a["label_attr_name"..f]:setText(k)
a["label_attr_before"..f]:setText(l)
else
a["label_attr_name"..f]:setText("")
a["label_attr_before"..f]:setText("")
end
end
return
end
a.panel_attr_after:setVisible(true)
local m=BrochureDarkGoldUtil:getAttr(a.arm,b,a.select_level)
a.attrMap_after=m
for n=1,5 do
local o=m[n]
local p=a._panel:getUIByName("Image_jiantou2_"..n)
if o then
local q=o[1]
local r=o[2]
local s
if q==9999999 then
a["label_attr_after"..n]:setText(r)
a["label_attr_name"..n]:setText(lang("translate_2327"))
local t=e[q]
if t then
a["label_attr_before"..n]:setText(t)
else
a["label_attr_before"..n]:setText("0")
end
else
s=g.databaseManager.affixReader:getShowValue(q,r)
a["label_attr_after"..n]:setText(s)
local u=g.databaseManager.affixReader:getName(q)
a["label_attr_name"..n]:setText(u)
local v=e[q]
if v then
local w=g.databaseManager.affixReader:getShowValue(q,v)
a["label_attr_before"..n]:setText(w)
else
a["label_attr_before"..n]:setText("0")
end
end
p:setVisible(true)
else
a["label_attr_name"..n]:setText("")
a["label_attr_before"..n]:setText("")
a["label_attr_after"..n]:setText("")
p:setVisible(false)
end
end
end
function onPanelAttr(a,b)
local c=g.mainData.userdata.currentConfig["brochure_darkGold_num"]
local d=nil
if c[1]==b then
if a.arm:isDarkGoldMax()then
d=a.arm["dbItem"]["darkGold_union"]
else
local e=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
d=e["darkGold_union"]
end
end
local f={b,a.arm.giftMap_darkGold[b]}
g.moduleManager.open(g.panelNameConst.armDarkGoldAttrPanel,{rank=b,arm=a.arm,darkGold_gift=f,darkGold_union=d})
end
function onPanelAttrTest(a,b)
local c=g.mainData.userdata.currentConfig["brochure_darkGold_num"]
local d=nil
if c[1]==b then
if a.arm:isDarkGoldMax()then
d=a.arm["dbItem"]["darkGold_union"]
else
local e=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
d=e["darkGold_union"]
end
end
local f={b,a.arm.giftMap_darkGold[b]}
return{rank=b,arm=a.arm,darkGold_gift=f,darkGold_union=d}
end
function onButtonToDarkGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
a:updateCondition()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.arm["darkGold_level"]+1
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanel()
b()
end)
end
end
if a._proxy:sendBrochureToDarkGold(a.arm,c)then
a:setCanOperate(false)
end
end
function getName(a)return g.panelNameConst.brochureDarkGoldPanel end
function updateMaterials(a)
if(a.arm:isDarkGoldMax())then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b=a.arm["dbItem"]["darkGold_cost"]
local c,d=a:getDarkGoldRankMax()
local e=a.arm.darkGold_rank*d+a.select_level
local f=a:getDarkGoldUpReader():getRowById(e)
local h=false
if a.select_level==d then
local i=a.arm["dbItem"]["darkGold_cost_id"]
local j=a.arm["dbItem"]["darkGold_cost_num"][a.arm.darkGold_rank+1]
if i then
local k=ccc3(0xce,0xba,0xad)
a["slot_item1"]:addContent(i)
local l=a._proxy:getBrochureItemMaterialNum(i,a.arm)
if(l<j)then
k=ccc3(0xdc,0x37,0x37)
h=true
end
a.label_num1:setText(string.format("%s/%s",l,j))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
a.label_num1:setColor(k)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
else
local m=f["cost1"]
if m and m[1]then
local n=ccc3(0xce,0xba,0xad)
if m[1][1]==g.priceTypeConst.ITEM then
local o,p=m[1][2],m[1][3]
a["slot_item1"]:addContent(o)
local q=g.mainData.bagData:getNumByTempId(o)
if(q<p)then
n=ccc3(0xdc,0x37,0x37)
h=true
end
a.label_num1:setText(string.format("%s/%s",q,p))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
end
a.label_num1:setColor(n)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
end
local r=f["cost2"]
if r and r[1]then
local s=ccc3(0xce,0xba,0xad)
local t,u=r[1][2],r[1][3]
a["slot_item2"]:addContent(t)
local v=g.mainData.bagData:getNumByTempId(t)
if(v<u)then
s=ccc3(0xdc,0x37,0x37)
h=true
end
a.label_num2:setText(string.format("%s/%s",v,u))
a["panel_item2"]:setVisible(true)
a.label_num2:setVisible(true)
a.label_num2:setColor(s)
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
local w=f["coin"]
if w and w>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(w)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
if h then
a._btn_darkGold:setTitleText(lang("ui_203"))
else
a._btn_darkGold:setTitleText(lang("ui_1763"))
end
end
function onPanelIcon(a,b)
local c,d=a:getDarkGoldRankMax()
local e=a.arm.darkGold_rank*d+a.select_level
local f=a:getDarkGoldUpReader():getRowById(e)
if b==1 and a.select_level==d then
local h=a.arm["dbItem"]["darkGold_cost_id"]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=h})
elseif f then
local i
i=f["cost"..b][1]
if i and i[2]then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=i[2]})
end
end
end
_B(_M,"getMasterLevel",9)
function onPanelAttr(a,b)
local c={b,a.arm.giftMap_darkGold[b]}
g.moduleManager.open(g.panelNameConst.brochureDarkGoldAttrPanel,{rank=b,arm=a.arm,darkGold_gift=c})
end end)
_R("game/modules/brochure/darkGold/BrochureDarkGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=g.mainData.userdata.currentConfig["brochure_darkGold_num"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=j
local l=g.databaseManager.brochureDarkGoldUpReader:getRowById(k)
local m=l["darkGold_attrs"]or{}
for n,o in pairs(m)do
a:_addValue(o[1],o[2],f)
end
a:_addValue(9999999,l.morale,f)
local p=l["darkGold_attrs_all"]or{}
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
return a[1]<b[1]
end
table.sort(s,w)
return s,f
end
_B(_M,"_addValue",2891) end)
_R("game/modules/brochure/ext/BrochureExtMainPanel",function(...) module(...,_SU"BasePanel",_PS)BrochureInfoUIAdapter=_RM"brochure.ext.component.BrochureInfoUIAdapter"BrochureStrengthUIAdapter=_RM"brochure.ext.component.BrochureStrengthUIAdapter"BrochureAdvanceUIAdapter=_RM"brochure.ext.component.BrochureAdvanceUIAdapter"BrochureGuideUIAdapter=_RM"brochure.tip.component.BrochureGuideUIAdapter"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"ArmConst=_RC"ArmConst"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"FormationProxy=_RM"formation.FormationProxy"BrochureProxy=_RM"brochure.ext.BrochureProxy"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationUtil=_RM"heroFormation.FormationUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"BrochureUtil=_RM"brochure.BrochureUtil"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4 page=nil TYPE_DEFAULT=0 TYPE_FORMATION=1 type=nil adapterMap={}adapterMap[PAGE_INFO]=BrochureInfoUIAdapter adapterMap[PAGE_STRENGTH]=BrochureStrengthUIAdapter adapterMap[PAGE_ADVANCE]=BrochureAdvanceUIAdapter adapterMap[PAGE_GUIDE]=BrochureGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.BROCHURE_POINT,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.BROCHURE_POINT,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.BROCHURE_POINT,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.BROCHURE_POINT,g.priceTypeConst.GOLD}currentAdapterClass=nil adapterInsMap=nil
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a:initQueue(c.itemList)a.formationProxy=FormationProxy:ins()a.brochureProxy=BrochureProxy:ins()a:dataReady()end
_B(_M,"dataReady",3664)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_brochure_DetailMain"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.label_pinzhi=a.panel:getUIByName"Label_pinzhi"a.label_equip=a.panel:getUIByName"Label_equip"a.button_change=a.panel:getUIByName"Button_change"a.button_takeOff=a.panel:getUIByName"Button_takeOff"a.button_lock=a.panel:getUIByName"Button_lock"a.panel_pet=a.panel:getUIByName"Panel_pet"a.panel_star=a.panel:getUIByName"Panel_star"a.panel_cover=a.panel:getUIByName"Panel_cover"a.img_pinzhiBg=a.panel:getUIByName"Image_pinzhiBg"a.image_level_redpoint=a.panel:getUIByName"Image_level_redpoint"a.image_jinjie_redpoint=a.panel:getUIByName"Image_jinjie_redpoint"a.image_change_redpoint=a.panel:getUIByName"Image_change_redpoint"a.goldBtn=a.panel:getUIByName"Button_gold"a.goldRedP=a.panel:getUIByName"Image_goldRedP"a.darkGoldBtn=a.panel:getUIByName"Button_darkGold"a.purpleGoldBtn=a.panel:getUIByName"Button_purplegold"a.purpleGoldRedP=a.panel:getUIByName"Image_goldRedP3"a.darkGoldRedP=a.panel:getUIByName"Image_darkGoldRedP"a.colorGoldBtn=a.panel:getUIByName"Button_colorgold"a.colorGoldRedP=a.panel:getUIByName"Image_goldRedP4"a.trayGoldBtn=a.panel:getUIByName"Button_traygold"a.trayGoldRedP=a.panel:getUIByName"Image_goldRedP5"a.gildGoldBtn=a.panel:getUIByName"Button_gildgold"a.gildGoldRedP=a.panel:getUIByName"Image_goldRedP6"a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a._star=PetAdvanceStarView:new()a._star:regUI(a.panel_star,260)a._star:setStarNum(a.item.progress_level)if a.queue==nil then a.panel:getUIByName"Button_left":setVisible(false)a.panel:getUIByName"Button_right":setVisible(false)end a.panel_cover:setVisible(false)end
function _addBrochureBg(a)local b=a.item and a.item.templateId or nil if tolua.isnull(a.brochureBg)then a._lastBgTemplateId=b a.brochureBg=BaseItemBigIcon:new()a.brochureBg:setItemInfo(a.item)a.brochureBg:playFloat()a.panel_pet:addChild(a.brochureBg)elseif a._lastBgTemplateId~=b then a._lastBgTemplateId=b a.brochureBg:setItemInfo(a.item)end end
_B(_M,"initQueue",3950)
function touchChangeBrochure(a)a.item=a.queue.currentItem.value a:setItem()if a.currentAdapterPage==PAGE_ADVANCE and(not(a.item.dbItem.if_progress and a.item.dbItem.if_progress==1))then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end a:setTabBtnListVisible()end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_takeOff=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_lock=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_gold=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_darkGold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_colorgold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_traygold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gildgold=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_change=function()a:onButtonChange()end b.Button_takeOff=function()a:onButtonTakeOff()end b.Button_lock=function()a:onButtonLock()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end local c=function(...)a:setItem()if a.currentAdapterPage==PAGE_ADVANCE and(not(a.item.dbItem.if_progress and a.item.dbItem.if_progress==1))then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end end b.Button_darkGold=function()g.moduleManager.open(g.panelNameConst.brochureDarkGoldPanel,{a.item,c})end b.Button_gold=function()g.moduleManager.open(g.panelNameConst.brochureGoldPanel,{a.item,c})end b.Button_purplegold=function()a:onButtonPurpl(c)end b.Button_colorgold=function()a:onButtonColorGold(c)end b.Button_traygold=function()a:onButtonTrayGold(c)end b.Button_gildgold=function()a:onButtonGildGold(c)end return b end
function onButtonGildGold(a,b)if a.brochureProxy:isBrochureCanEnterGildGold(a.item,true)then g.moduleManager.open(g.panelNameConst.brochureGildGoldPanel,{a.item,b})end end
function onButtonColorGold(a,b)if a.brochureProxy:isBrochureCanEnterColorGold(a.item,true)then g.moduleManager.open(g.panelNameConst.brochureColorGoldPanel,{a.item,b})end end
function onButtonTrayGold(a,b)if a.brochureProxy:isBrochureCanEnterTrayGold(a.item,true)then g.moduleManager.open(g.panelNameConst.brochureTrayGoldPanel,{a.item,b})end end
function addNoter(a)regNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
_B(_M,"bagUpdate",188)
function leftHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangeBrochure()end end
function rightHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.next a:touchChangeBrochure()end end
function onButtonChange(a)if a.type==TYPE_FORMATION then local b=a.item:getHeroInfo()if b then local c,d=FormationUtil:getToFitBrochure(a.item.formationPos,a.item.brochurePos)if#c>0 or#d then local e={}e.formationPos=a.item.formationPos e.pos=a.item.brochurePos e.bagItems=c e.heroItems=d g.moduleManager.open(g.panelNameConst.brochureSelectPanel,e)a:closeHandler()else g.alertSuspend:showAlert(lang"translate_1398")end end end end
function onButtonTakeOff(a)if a.type==TYPE_FORMATION then a.brochureProxy:sendRemoveBrochure(a.item)end end
function onButtonLock(a)a:brochureLock()end
function onButtonPurpl(a,b)if a.item.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then g.alertSuspend:showAlert(lang"translate_3023")return end if a.item.route>0 then g.moduleManager.open(g.panelNameConst.brochurePurpleGoldPanel,{a.item,b})else g.moduleManager.open(g.panelNameConst.brochurePurpleGoldRoutePanel,{a.item,b})end end
function setItem(a)local b=a.item.dbItem if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_takeOff:setVisible(false)else a.button_change:setVisible(true)a.button_takeOff:setVisible(true)end a.label_name:setText(a.item.dbItem.name)local c=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(c)a.label_pinzhi:setText(ArmConst.BROCHURE_TYPE_NAMES[a.item.dbItem.affix_type])a.label_pinzhi:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))local d=a.item:getHeroInfo()if d then a.label_equip:setText(string.format(lang"pet_8",d:getName()))else a.label_equip:setText" "end if a.item.dbItem.if_exp==1 then a.button_lock:setVisible(false)a.img_pinzhiBg:setVisible(false)else a.button_lock:setVisible(true)a.img_pinzhiBg:setVisible(true)end if a.is_other_view then a.label_equip:setText" "a.button_lock:setVisible(false)end if g.mainData.userdata.level>=g.mainData.userdata.currentConfig.brochure_gold_open and(b.red_open==1 or b.gold_open==1)then a.goldBtn:setVisible(true)else a.goldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_153)and b.darkGold_open==1 then a.darkGoldBtn:setVisible(true)else a.darkGoldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_179)and b.purpleGold_open==1 then a.purpleGoldBtn:setVisible(true)else a.purpleGoldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_206)and b.colorGold_open==1 then a.colorGoldBtn:setVisible(true)else a.colorGoldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_240)and b.trayGold_open==1 then a.trayGoldBtn:setVisible(true)else a.trayGoldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_266)and b.gildGold_open==1 then a.gildGoldBtn:setVisible(true)else a.gildGoldBtn:setVisible(false)end a:_addBrochureBg()a:updateRedPoint()a:updateChangeRedPoint()a:updatePetAdvanceStarView()a:resetLastGiftNeedLevel()a:_setLockButtonStatus()end
_B(_M,"setPage",2913,"initTabButtons",7975,"_tabBtnsHandler",1503)
function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if a.type==TYPE_DEFAULT then end if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true b[PAGE_GUIDE]=true end if a.item.dbItem.if_exp==1 then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true end if not(a.item.dbItem.if_progress and a.item.dbItem.if_progress==1)then b[PAGE_ADVANCE]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
_B(_M,"showUIAdapter",5010)
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view c:setItem(a.item)c.brochureExtMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
_B(_M,"addResourceUI",4511)
function updateRedPoint(a)a.image_level_redpoint:setVisible(false)a.image_jinjie_redpoint:setVisible(false)a.goldRedP:setVisible(false)if a.item.dbItem.if_exp and a.item.dbItem.if_exp>0 then return end if a.item.dbItem.en_id and a.item.dbItem.en_id>0 then local b=a.brochureProxy:isBrochureCanLevelUp(a.item)a.image_level_redpoint:setVisible(b)end if a.item.dbItem.if_progress and a.item.dbItem.if_progress>0 then local c=a.brochureProxy:isBrochureCanProgress(a.item)a.image_jinjie_redpoint:setVisible(c)end if a.item.dbItem.red_open or a.item.dbItem.gold_open then a.goldRedP:setVisible(BrochureUtil:isBrochureCanToGoldRedP(a.item))end if a.item.dbItem.darkGold_open and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_153)then a.darkGoldRedP:setVisible(a.brochureProxy:isBrochureCanToDarkGold(a.item))end if a.item.dbItem.purpleGold_open and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_179)then a.purpleGoldRedP:setVisible(a.brochureProxy:isBrochureCanToPurpleGold(a.item))end if a.item:isCanUpColorGold()then a.colorGoldRedP:setVisible(a.brochureProxy:isBrochureCanToColorGold(a.item)or a.brochureProxy:isGiftRedPoint(a.item))end if a.item:isCanUpTrayGold()then a.trayGoldRedP:setVisible(a.brochureProxy:isBrochureCanToTrayGold(a.item)or a.brochureProxy:isTrayGoldGiftRedPoint(a.item))end if a.item:isCanUpGildGold()then a.gildGoldRedP:setVisible(a.brochureProxy:isBrochureCanToGildGold(a.item)or a.brochureProxy:isGildGoldGiftRedPoint(a.item))end end
function updateChangeRedPoint(a)local b=false if a.type==TYPE_FORMATION then b=FormationUtil:isHaveBetterBrochure(a.item.formationPos,a.item.brochurePos)end a.image_change_redpoint:setVisible(b)end
_B(_M,"createArmature",3142)
function setIsPlayEffect(a,b)b=false if a and not tolua.isnull(a)then a._is_play_effect=false if a.panel_cover then a.panel_cover:setVisible(false)end end if true then return end end
_B(_M,"playStrengthEffect",2050)
function playStrengthSucessEffect(a,b,c,d,e)if d then d()end if true then return end end
_B(_M,"resetLastGiftNeedLevel",2431)
function getCurGiftNeedLevel(a)local b local c b,c=a.item:getNextStrengthGift()return b,c end
function checkIsOpenNewGift(a)local b local c=a.item.reinforce_level b=a.item:getCurStrengthGiftByLevel(c)if a._last_gift_need_level and c>=a._last_gift_need_level then return b end end
function playShowGift(a,b,c,d,e)local f=a:checkIsOpenNewGift()if f then local h=function()if c and d and c==d then local b={}b.item=a.item b.gift_id=f b.call_back=e g.moduleManager.open(g.panelNameConst.brochureStrengthOkPanel,b)a:resetLastGiftNeedLevel()end end h()else e()end end
_B(_M,"updatePetAdvanceStarView",1068)
function brochureLock(a)if a.item.refineryLock==false then local b=function()a.item.refineryLock=true a:_setLockButtonStatus()g.alertSuspend:showAlert(lang"zyl_3")end a.brochureProxy:brochureLock(a.item.id,b)else local c=function()a.item.refineryLock=false a:_setLockButtonStatus()g.alertSuspend:showAlert(lang"zyl_4")end a.brochureProxy:brochureUnLock(a.item.id,c)end end
function _setLockButtonStatus(a)if a.item.refineryLock==false then a.button_lock:loadTextures("jsonUI/publicSource/button/public_button_jinnangjiasuo1.png",nil,nil)else a.button_lock:loadTextures("jsonUI/publicSource/button/public_button_jinnangjiasuo2.png",nil,nil)end end
function getName(a)return g.panelNameConst.brochureExtMainPanel end
_B(_M,"closeHandler",1210)
function clear(a)a._is_play_effect=nil if a.brochureBg then a.brochureBg:dispose()a.brochureBg=nil end a._star:dispose()a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end end
if not _patchedRecheck4LoadRes_scripts_game_modules_brochure_ext_BrochureExtMainPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_brochure_ext_BrochureExtMainPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes"common/wjlihuisjTX_renwu"g.assetManager:loadRes"common/baowujinglian_ui_1"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes"common/wjlihuisjTX_renwu"g.assetManager:removeRes"common/baowujinglian_ui_1"end end end)
_R("game/modules/brochure/ext/BrochureProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
ItemFactory=_RS("item.ItemFactory"):ins()
BrochureUtil=_RM"brochure.BrochureUtil"
_ins=nil
_B(_M,"ins",951)
baoWuMatrialMap=nil baoWuMatrialIndex=nil
_B(_M,"ctor",223)
function getBrochureStrengthMatrialsItems(a,b,c)
local d=nil
if b then
d=b["id"]
end
local e={}
local f={}
local h=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BROCHURE)
local i=g.itemQualityConst.ITEN_QUALITY_GREEN
for j,k in pairs(h)do
local l=true
local m=false
local n=k["id"]
if d and d==n then
l=false
end
local o=k.dbItem.if_exp
if o and o>0 then
m=true
end
if k["dbItem"]["quality"]>g.itemQualityConst.ITEN_QUALITY_PURPLE and(not m)then
l=false
end
if k.refineryLock==true then
l=false
end
if l then
local p=k:isReinforced()
local q=k:isProgressed()
if q then
l=false
end
if l and c then
if p then
l=false
end
local r=k.dbItem.quality
local s=k.dbItem.if_exp
if not m then
if r and r>i then
l=false
end
end
end
end
if l then
if m then
local t=k["num"]
for u=1,t do
table.insert(f,k)
end
else
table.insert(e,k)
end
end
end
local v={}
local w=5
local x=0
table.sort(f,a.sortBrochures)
for y,z in pairs(f)do
if c and x>=w then
break
end
table.insert(v,z)
x=x+1
end
if c and x>=w then
return v
else
table.sort(e,a.sortBrochures)
for A,B in pairs(e)do
if c and x>=w then
break
end
table.insert(v,B)
x=x+1
end
return v
end
end
_B(_M,"sortBrochures",6848)
function checkBrochureReinforceRequest(a,b)
if b.dbItem.if_exp==1 or b.dbItem.en_id==nil then
g.alertSuspend:showAlert(lang("cannot_strength"))
return
end
if(b:isReinforceLimit())then
g.alertSuspend:showAlert(lang("arm_strength_limit_level_tip"))
return false
end
local c=0
local d=0
for e,f in pairs(a.baoWuMatrialMap)do
for h=1,f do
c=c+1
d=d+0
end
end
if(c==0)then
g.alertSuspend:showAlert(lang("arm_empty_items_tip"))
return false
end
local i=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d,true)
if not i then
return false
end
return true
end
function sendBrochureReinforceRequest(a,b)
if(b==nil)then return end
if(a:checkBrochureReinforceRequest(b)==false)then
return
end
local c={}
local d=0
for e,f in pairs(a.baoWuMatrialMap)do
c[e["id"]]=f
end
g.network:sendMsg("forge.reinforceBrochure",
function(c,e)
a:onBrochureReinforceResponse(c,e,b,d)
end,{b.id,c})
return true
end
function onBrochureReinforceResponse(a,b,c,d,e)
local f,h=b["level"],b["exp"]
d:setReinforceLevel(f,h)
local i=e or 0
g.mainData.userdata:delCopper(i)
local j=b["upLevel"]
a.baoWuMatrialMap={}
a.baoWuMatrialIndex={}
local k={}
k["arm"]=d
k["up_level"]=j
sendNotification(g.noteConst.BROCHURE_REINFORCE_OK,k)
end
function getMaterialNum(a,b,c)
if g.itemFactory:getItemTypeByTid(b)==g.itemConsts.ITEM_TYPE_BROCHURE then
return a:getBrochureItemMaterialNum(b,c)
else
return g.mainData.bagData:getNumByTempId(b)
end
end
function getBrochureItemMaterialNum(a,b,c)
local d=g.mainData.bagData:getItemByTempId(b)
if not d then
return 0
end
local e=0
for f,h in pairs(d)do
local i=h["progress_level"]
local j=h["reinforce_level"]
local k=true
if c and c["id"]==h["id"]then
k=false
end
if h["refineryLock"]==true then
k=false
end
if k then
local l=h:isReinforced()
local m=h:isProgressed()
if l or m then
k=false
end
end
if k then
e=e+1
end
end
return e
end
function isBrochureCanLevelUp(a,b)
local c,d,e=b:getReinforceExp()
if(c>=b:getReinforceMax())then
return false
end
local f=e-d
local h=0
local i={800001,800002,800003}
for j=1,3 do
local k=i[j]
local l=g.mainData.bagData:getNumByTempId(k)
local m=ItemFactory:getRecord(k)
h=h+m["enhance_provide_exp"]*l
end
if(f>h)then
return false
end
return true
end
function isBrochureCanProgress(a,b,c)
if(b.progress_level>=b:getProgressMax())then
if(c)then g.alertSuspend:showAlert(lang("translate_748"))end
return false
end
if b.reinforce_level<b["dbItem"]["progress_need_lv"][b.progress_level+1]then
if(c)then g.alertSuspend:showAlert(lang("pet_10"))end
return false
end
local d=b.dbItem
local e=b.progress_level+1
if d["progress_copper_cost"][e]>g.mainData.userdata.copper then
if(c)then g.alertSuspend:showAlert(lang("pet_11"))end
return false
end
local f,h=d["progress_item_cost"][e][1],d["progress_item_cost"][e][2]
local i,j=d["progress_item_cost_number"][e][1],d["progress_item_cost_number"][e][2]
local k=g.mainData.bagData:getNumByTempId(h)
local l=a:getBrochureItemMaterialNum(f,b)
local m=j<=k and i<=l
if(c)and not m then g.alertSuspend:showAlert(lang("translate_749"))end
return m
end
function upgradeBrochure(a,b,c,d)
local e=function(e,f)a:onUpgradeBrochure(e,f,b,c,d)end
g.network:sendMsg("forge.upgradeBrochure",e,{b.id})
end
function onUpgradeBrochure(a,b,c,d,e,f)
d:setProgressLevel(d.progress_level+1)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)
if e then
e(b)
end
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
end
function sendAddBrochure(a,b,c,d)
g.network:sendMsg("brochure.addBrochure",
function(e,f)
a:onAddBrochure(e,f,b,c,d)
end,
{b,c,d["id"]})
end
function onAddBrochure(a,b,c,d,e,f)
local h=g.mainData.heroFormationData:getHeroInfo(d)
local i=AttrCalculateUtil:getShowAttrMap(h)
local j=g.mainData.heroFormationData:getBrochureInfo(d)
j:addItem(f,e)
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.HERO_ADD_BROCHURE_OK,{f})
local k=FormationTipUtil:getHeroAttrChange(i,h)
g.tipsManager:showAttributeChangeTips({["attr"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function sendRemoveBrochure(a,b)
local c,d=b["formationPos"],b["brochurePos"]
g.network:sendMsg("brochure.removeBrochure",
function(b,e)
a:onRemoveBrochure(b,e,c,d)
end,
{c,d})
end
function onRemoveBrochure(a,b,c,d,e)
local f=g.mainData.heroFormationData:getHeroInfo(d)
local h=AttrCalculateUtil:getShowAttrMap(f)
local i=g.mainData.heroFormationData:getBrochureInfo(d)
i:removeItem(e)
sendNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,e)
local j=FormationTipUtil:getHeroAttrChange(h,f)
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function sendTransferBrochure(a,b,c,d,e)
local f=g.mainData.heroFormationData:getBrochureInfo(c)
local h=f:getItem(e)
if(h)then
if(g.mainData.bagData:checkBagIsFullByTid(h["dbItem"]["id"]))then
return
end
end
g.network:sendMsg("brochure.transferBrochure",
function(f,g)
a:onTransferBrochure(f,g,b,c,d,e)
end,
{b,c,d,e})
end
function onTransferBrochure(a,b,c,d,e,f,h)
local i=g.mainData.heroFormationData:getHeroInfo(e)
local j=AttrCalculateUtil:getShowAttrMap(i)
local k=g.mainData.heroFormationData:getBrochureInfo(d)
local l=g.mainData.heroFormationData:getBrochureInfo(e)
local m=k:getItem(f)
k:removeItem(f)
l:addItem(m,h)
local n={}
n[h]=m
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,n)
local o=FormationTipUtil:getHeroAttrChange(j,i)
g.tipsManager:showAttributeChangeTips({["attr"]=o,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function brochureLock(a,b,c)
g.network:sendMsg("forge.brochureLock",function(b,d)a:onBrochureLock(b,d,c)end,{b})
end
_B(_M,"onBrochureLock",1616)
function brochureUnLock(a,b,c)
g.network:sendMsg("forge.brochureUnLock",function(b,d)a:onBrochureUnLock(b,d,c)end,{b})
end
_B(_M,"onBrochureUnLock",1616)
function getNoOperationBrochure(a,b)
local c=g.mainData.bagData:getBrochures()
local d={}
for e,f in ipairs(c)do
if(b==f["templateId"])and(not f:isReinforced())and(not f:isProgressed())and(f.star_level==0)then
table.insert(d,f)
end
end
return d
end
function sendBrochureToRedGold(a,b,c,d)
if BrochureUtil:isBrochureCanToRedGold(b,BrochureUtil:getStateRankData(b),true)==false then
return false
end
local e
local f=c.flag
if f==1 then
e="forge.toRedBrochure"
else
e="forge.toGoldBrochure"
end
g.network:sendMsg(e,function(e,f)
a:onToRedGold(e,f,b,c,d)
end,{b.id})
return true
end
function sendBrochureToDarkGold(a,b,c)
if(a:isBrochureCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toDarkGoldBrochure",function(d,e)
a:onToDarkGold(d,e,b,c)
end,{b.id})
return true
end
function onToRedGold(a,b,c,d,e,f)
if(b=="ok")then
local h=e.cost_coin_num
g.mainData.userdata:delCopper(h)
if e.flag==1 then
d:redLevelUp()
else
d:goldLevelUp()
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
if(f)then
f()
end
end
end
function isBrochureCanToDarkGold(a,b,c)
local d=b["dbItem"]["darkGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2625"))
end
return false
end
if b:isDarkGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2626"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2627")))
end
return false
end
local e=b.darkGold_level_attr_index+1
local f=g.databaseManager.brochureDarkGoldUpReader:getRowById(e).coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=g.databaseManager.brochureDarkGoldUpReader:getRowById(e)
local i=h.star_level
if(b.progress_level<i)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2628"),i))
end
return false
end
if h.cost1 and h.cost1[1]then
local j=h.cost1[1][2]
local k=h.cost1[1][3]
if k>0 and k>g.mainData.bagData:getNumByTempId(j)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})
end
return false
end
end
if h.cost2 and h.cost2[1]then
local l=h.cost2[1][2]
local m=h.cost2[1][3]
if m>g.mainData.bagData:getNumByTempId(l)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l})
end
return false
end
end
local n=g.mainData.userdata.currentConfig["brochure_darkGold_num"][2]
if b.darkGold_level==n-1 then
if b.dbItem.darkGold_cost_id then
local o=b.dbItem.darkGold_cost_num[b.darkGold_rank+1]
if o>a:getBrochureItemMaterialNum(b.dbItem.darkGold_cost_id,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b.dbItem.darkGold_cost_id})
end
return false
end
end
end
return true
end
function onToDarkGold(a,b,c,d,e)
if(b=="ok")then
local f=d.darkGold_level_attr_index+1
local h=g.databaseManager.awakeDarkGoldUpReader:getRowById(f).coin
g.mainData.userdata:delCopper(h)
d:darkGoldLevelUp()
if(d:isDarkGoldMax())then
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
end
if(e)then
e()
end
end
end
function sendBrochureToPurpleGold(a,b,c)
if(a:isBrochureCanToPurpleGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toPurpleGoldBrochure",function(d,e)
a:onToPurpleGold(d,e,b,c)
end,{b.id})
return true
end
function isBrochureCanToPurpleGold(a,b,c)
local d=b["dbItem"]["purpleGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3024"))
end
return false
end
if b:isPurpleGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3025"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3026")))
end
return false
end
local e=b.purpleGold_level_attr_index+1
local f=b.dbItem.purpleGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=g.databaseManager.brochurePurpleGoldUpReader:getRowById(e)
local i=h.star_level
if(b.progress_level<i)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3027"),i))
end
return false
end
local j=h.up_level
if(b.reinforce_level<j)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3028"),j))
end
return false
end
if b["dbItem"].purpleGold_cost_item1 then
local k=b["dbItem"].purpleGold_cost_item1
local l=b["dbItem"].purpleGold_cost_num1[e]
if l>0 and l>g.mainData.bagData:getNumByTempId(k)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})
end
return false
end
end
local m=g.mainData.userdata.currentConfig["brochure_purpleGold_number"][2]
if e%m==0 then
local n=b["dbItem"].purpleGold_cost_item2
local o=b["dbItem"].purpleGold_cost_num2[e/m]
if o>a:getBrochureItemMaterialNum(n,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})
end
return false
end
end
return true
end
function onToPurpleGold(a,b,c,d,e)
if(b=="ok")then
local f=d.purpleGold_level_attr_index+1
local h=g.databaseManager.awakePurpleGoldUpReader:getRowById(f).coin
g.mainData.userdata:delCopper(h)
d:purpleGoldLevelUp()
if(d:isPurpleGoldMax())then
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
end
if(e)then
e()
end
end
end
function brochureChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changePurpleGoldBrochureRoute",function(e,f)
a:onBrochureChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function onBrochureChangeRoute(a,b,c,d,e,f)
d.route=e
local h=d.dbItem.item_transfer_cost[1]
g.spendManager:spendByInfo(h[1],h[2])
d:_init()
d:_calculateAttr()
g.alertSuspend:showAlert(lang("translate_2835"))
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
if f then
f()
end
end
function brochureChooseRoute(a,b,c,d)
g.network:sendMsg("forge.choosePurpleGoldBrochureRoute",function(e,f)
a:onBrochureChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function onBrochureChooseRoute(a,b,c,d,e,f)
d.route=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
if f then
f()
end
end
function isBrochureCanToColorGold(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3533"))
end
return false
end
if b:isColorGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3534"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3535")))
end
return false
end
local e=b.colorGold_level_attr_index+1
local f=b.dbItem.colorGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.colorGold_cost_item
local j=h.colorGold_cost_num
local k=h.colorGold_cost_item2
local l=h.colorGold_cost_num2
if i then
local m=i
local n=j[e]
if n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e]
if p>a:getBrochureItemMaterialNum(o,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
function isBrochureCanToTrayGold(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4219"))
end
return false
end
if b:isTrayGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_4220"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4221")))
end
return false
end
local e=b.trayGold_level_attr_index+1
local f=b.dbItem.trayGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.trayGold_cost_item
local j=h.trayGold_cost_num
local k=h.trayGold_cost_item2
local l=h.trayGold_cost_num2
if i then
local m=i
local n=j[e]
if n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e]
if p>a:getBrochureItemMaterialNum(o,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
function isGiftRedPoint(a,b)
if b.colorGoldRoute==0 then
return b:isUpColorGold()
end
for c,d in ipairs(b.dbItem.colorgift[b.colorGoldRoute])do
if a:isBrochureCanAddGift(b,d)then
return true
end
end
return false
end
function isTrayGoldGiftRedPoint(a,b)
if b.trayGoldRoute==0 then
return b:isUpTrayGold()
end
for c,d in ipairs(b.dbItem.traygift[b.trayGoldRoute])do
if a:isBrochureCanAddTrayGoldGift(b,d)then
return true
end
end
return false
end
function isBrochureCanAddGift(a,b,c,d)
local e=g.databaseManager.brochureColorGoldGiftReader:getRowById(c)
if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.colorGold_rank<e.limit then
return false,lang("translate_3141")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._colorGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.colorGoldGifts[k]and b.colorGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.colorGoldGifts[c]or 0)+1]
if l+b._colorGoldGiftPointUsed>b._colorGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
function isBrochureCanAddTrayGoldGift(a,b,c,d)
local e=g.databaseManager.brochureTrayGoldGiftReader:getRowById(c)
if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.trayGold_rank<e.limit then
return false,lang("translate_3749")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.trayGoldGifts[c]or 0)+1]
if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
local i=g.mainData.userdata.currentConfig["brochure_colorGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager.brochureColorGoldUpReader:getRowById(l)
local n=m["colorGold_atts"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["colorGold_all_atts"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
local t={}
for u,v in pairs(f)do
f[u]=math.floor(v)
local w={}
w[1]=u
w[2]=math.floor(v)
table.insert(t,w)
end
local x=function(a,b)
return a[1]<=b[1]
end
table.sort(t,x)
return t,f
end
function getTrayGoldAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
local i=g.mainData.userdata.currentConfig["brochure_trayGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager.brochureTrayGoldUpReader:getRowById(l)
local n=m["trayGold_atts"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["trayGold_all_atts"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
local t={}
for u,v in pairs(f)do
f[u]=math.floor(v)
local w={}
w[1]=u
w[2]=math.floor(v)
table.insert(t,w)
end
local x=function(a,b)
return a[1]<=b[1]
end
table.sort(t,x)
return t,f
end
_B(_M,"_addValue",2891)
function isBrochureCanEnterColorGold(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3533"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3535")))
end
return false
end
return true
end
function sendBrochureToColorGold(a,b,c)
if(a:isBrochureCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toColorGoldBrochure",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function onToColorGold(a,b,c,d,e)
if(b=="ok")then
local f=d["dbItem"]["colorGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:colorGoldLevelUp()
if(d:isColorGoldMax())then
if d.formationPos then
local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
end
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
d:setColorGoldGifts(d.colorGoldGifts)
end
if(e)then
e()
end
end
end
function brochureResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.colorgold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetColorGoldBrochureGift",function(d,e)
a:onBrochureResetGift(b,c)
end,{b.id})
end
function onBrochureResetGift(a,b,c)
local d=g.mainData.userdata.currentConfig.colorgold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.colorGoldRoute=0
b.colorGoldGifts={}
b._colorGoldGiftPointUsed=0
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK)
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,b)
if c then
c()
end
end
function brochureAddGift(a,b,c,d)
if(a:isBrochureCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addColorGoldBrochureGift",function(e,f)
a:onBrochureAddGift(b,c,d)
end,{b.id,c})
end
function onBrochureAddGift(a,b,c,d)
b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1
local e=g.databaseManager.brochureColorGoldGiftReader:getRowById(c)
b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK)
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,b)
if d then
d()
end
end
function getFormationColorGoldGiftNum(a,b)
local c=g.mainData.heroFormationData:getAllBrochures()
local d=0
for e,f in ipairs(c)do
if f.colorGoldGifts and f.colorGoldGifts[b]and f.colorGoldGifts[b]>0 then
d=d+1
end
end
return d
end
function getPositionColorGoldGiftNum(a,b,c)
if not b.formationPos then return 0 end
local d=0
if b and b.colorGoldGifts and b.colorGoldGifts[c]and b.colorGoldGifts[c]>0 then
d=d+1
end
return d
end
function brochureColorGoldChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseColorGoldBrochureRoute",function(e,f)
a:onBrochureColorGoldChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function onBrochureColorGoldChooseRoute(a,b,c,d,e,f)
d.colorGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,d)
if f then
f()
end
end
function isBrochureCanEnterTrayGold(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4219"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4221")))
end
return false
end
return true
end
function sendBrochureToTrayGold(a,b,c)
if(a:isBrochureCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toNirvanaGoldBrochure",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function onToTrayGold(a,b,c,d,e)
if(b=="ok")then
local f=d["dbItem"]["trayGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:trayGoldLevelUp()
if(d:isTrayGoldMax())then
if d.formationPos then
local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
end
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
d:setTrayGoldGifts(d.trayGoldGifts)
end
if(e)then
e()
end
end
end
function brochureResetTrayGoldGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=b.dbItem.item_transfer_cost3[1]
if not g.spendManager:checkIsEnoughByInfo(d[1]or g.priceTypeConst.GOLD,d[2]or 0,true)then
return false
end
g.network:sendMsg("forge.resetNirvanaGoldBrochureGift",function(d,e)
a:onBrochureResetTrayGoldGift(b,c)
end,{b.id})
end
function onBrochureResetTrayGoldGift(a,b,c)
local d=b.dbItem.item_transfer_cost3[1]
g.spendManager:spendByInfo(d[1]or g.priceTypeConst.GOLD,d[2]or 0)
b.trayGoldRoute=0
b.trayGoldGifts={}
b._trayGoldGiftPointUsed=0
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK)
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,b)
if c then
c()
end
end
function brochureAddTrayGoldGift(a,b,c,d)
if(a:isBrochureCanAddTrayGoldGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addNirvanaGoldBrochureGift",function(e,f)
a:onBrochureAddTrayGoldGift(b,c,d)
end,{b.id,c})
end
function onBrochureAddTrayGoldGift(a,b,c,d)
b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1
local e=g.databaseManager.brochureTrayGoldGiftReader:getRowById(c)
b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK)
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,b)
if d then
d()
end
end
function getFormationTrayGoldGiftNum(a,b)
local c=g.mainData.heroFormationData:getAllBrochures()
local d=0
for e,f in ipairs(c)do
if f.trayGoldGifts and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then
d=d+1
end
end
return d
end
function getPositionTrayGoldGiftNum(a,b,c)
if not b.formationPos then return 0 end
local d=0
if b and b.trayGoldGifts and b.trayGoldGifts[c]and b.trayGoldGifts[c]>0 then
d=d+1
end
return d
end
function brochureTrayGoldChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseNirvanaGoldBrochureRoute",function(e,f)
a:onBrochureTrayGoldChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function onBrochureTrayGoldChooseRoute(a,b,c,d,e,f)
d.trayGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,d)
if f then
f()
end
end
function isBrochureCanEnterGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4526"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4527")))
end
return false
end
return true
end
function isBrochureCanToGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4526"))
end
return false
end
if b:isGildGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_4528"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4527")))
end
return false
end
local e=b.gildGold_level_attr_index+1
local f=b.dbItem.gildGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.gildGold_cost_item
local j=h.gildGold_cost_num
local k=h.gildGold_cost_item2
local l=h.gildGold_cost_num2
if i then
local m=i
local n=j[e]
if n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e]
if p>a:getBrochureItemMaterialNum(o,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
function getGildGoldAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
local i=g.mainData.userdata.currentConfig["brochure_gildGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager.brochureGildGoldUpReader:getRowById(l)
local n=m["gildGold_atts"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["gildGold_all_atts"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
local t={}
for u,v in pairs(f)do
f[u]=math.floor(v)
local w={}
w[1]=u
w[2]=math.floor(v)
table.insert(t,w)
end
local x=function(a,b)
return a[1]<=b[1]
end
table.sort(t,x)
return t,f
end
function isGildGoldGiftRedPoint(a,b)
if b.gildGoldRoute==0 then
return b:isUpGildGold()
end
for c,d in ipairs(b.dbItem.gildGoldgift[b.gildGoldRoute])do
if a:isBrochureCanAddGildGoldGift(b,d)then
return true
end
end
return false
end
function isBrochureCanAddGildGoldGift(a,b,c,d)
local e=g.databaseManager.brochureGildGoldGiftReader:getRowById(c)
if b.gildGoldGifts[c]and b.gildGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.gildGold_rank<e.limit then
return false,lang("translate_4258")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.gildGoldGifts[i]and b.gildGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._gildGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.gildGoldGifts[k]and b.gildGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.gildGoldGifts[c]or 0)+1]
if l+b._gildGoldGiftPointUsed>b._gildGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
function sendBrochureToGildGold(a,b,c)
if(a:isBrochureCanToGildGold(b,true)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_TOGILDGOLDBROCHURE,function(d,e)
a:onToGildGold(d,e,b,c)
end,{b.id})
return true
end
function onToGildGold(a,b,c,d,e)
if(b=="ok")then
local f=d["dbItem"]["gildGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:gildGoldLevelUp()
if(d:isGildGoldMax())then
if d.formationPos then
local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
end
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
d:setGildGoldGifts(d.gildGoldGifts)
end
if(e)then
e()
end
end
end
function getFormationGildGoldGiftNum(a,b)
local c=g.mainData.heroFormationData:getAllBrochures()
local d=0
for e,f in ipairs(c)do
if f.gildGoldGifts and f.gildGoldGifts[b]and f.gildGoldGifts[b]>0 then
d=d+1
end
end
return d
end
function brochureGildChooseRoute(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FORGE_CHOOSEROUTEROCHURE,function(e,f)
a:onBrochureGildChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function onBrochureGildChooseRoute(a,b,c,d,e,f)
if(b=="ok")then
d.gildGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE,d)
if f then
f()
end
end
end
function brochureResetGildGoldGift(a,b,c)
if(not b.gildGoldRoute or b.gildGoldRoute==0)then
return
end
local d=b.dbItem.item_transfer_cost3[1]
if not g.spendManager:checkIsEnoughByInfo(d[1]or g.priceTypeConst.GOLD,d[2]or 0,true)then
return false
end
g.network:sendMsg(g.netConst.CS_FORGE_RESETGIFTROCHURE,function(d,e)
a:onBrochureResetGildGoldGift(b,c)
end,{b.id})
end
function onBrochureResetGildGoldGift(a,b,c)
local d=b.dbItem.item_transfer_cost3[1]
g.spendManager:spendByInfo(d[1]or g.priceTypeConst.GOLD,d[2]or 0)
b.gildGoldRoute=0
b.gildGoldGifts={}
b._gildGoldGiftPointUsed=0
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK)
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE,b)
if c then
c()
end
end
function brochureAddGildGoldGift(a,b,c,d)
if(a:isBrochureCanAddGildGoldGift(b,c)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_GIFTROCHURE,function(e,f)
a:onBrochureAddGildGoldGift(b,c,d)
end,{b.id,c})
end
function onBrochureAddGildGoldGift(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.brochureGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK)
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE,b)
if d then
d()
end
end
function getPositionGildGoldGiftNum(a,b,c)
if not b.formationPos then return 0 end
local d=0
if b and b.gildGoldGifts and b.gildGoldGifts[c]and b.gildGoldGifts[c]>0 then
d=d+1
end
return d
end end)
_R("game/modules/brochure/ext/component/BrochureAdvanceOkPanel",function(...) module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
chongwushengxingTX_bomb="common/chongwushengxingTX_bomb"
chongwushengxingTX_juanzhou="common/chongwushengxingTX_juanzhou"
jinengjiesuoTX="common/jinengjiesuoTX"
_extraRes={chongwushengxingTX_bomb,chongwushengxingTX_juanzhou,jinengjiesuoTX,"raffle/Bossxz_jinengming"}
_uiJson="UI_petDetail_progressItem"
_starMode="pet"
_attrCount=4
_titlePublicSource="word/public_word_shengxingchenggong"
_bigIconField="item"
_brochureArmatureMode=true
_disposeStarsInClose=true
function parseArgs(a,b)
a.item=b["item"]
a.gift_id=a.item:getProgressGift(a.item.progress_level)
end
function updateValue(a)
local b=a.item["progress_level"]
a.star1:setStarNum(b-1)
a.star2:setStarNum(b)
a:_applyHeroGift(a.gift_id,"des")
local c=a.item.attrMap
local d=g.databaseManager.affixReader
local e=a.item:getPerAddByLevel(b-1)
local f=a.item:getPerAddByLevel(b)
a.attr_add={}
for h=1,4 do
local i=c[h]
if i then
a:_setAttrRow(h,d:getName(i[1]),math.floor(i[2]*e),math.floor(i[2]*f))
else
a:_setAttrRow(h,nil)
end
end
end
function getName(a)return g.panelNameConst.brochureAdvanceOkPanel end end)
_R("game/modules/brochure/ext/component/BrochureAdvanceUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
BrochureProxy=_RM"brochure.ext.BrochureProxy"
PetProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
function ctor(a)
a.proxy=BrochureProxy:ins()
a:initLayout()
a:regNote()
end
_B(_M,"regNote",1430,"removeNote",841)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_StarUpMain")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.pl_star=a.panel:getUIByName("Panel_star")
a.pl_starNext=a.panel:getUIByName("Panel_starNext")
a.label_name1=a.panel:getUIByName("Label_name1")
a.label_num1=a.panel:getUIByName("Label_num1")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_num2=a.panel:getUIByName("Label_num2")
a.label_des=a.panel:getUIByName("Label_max")
a.label_cost=a.panel:getUIByName("Label_cost")
a.image_silver=a.panel:getUIByName("Image_cost")
a.image_talent=a.panel:getUIByName("Image_talent")
a.label_talent=a.panel:getUIByName("Label_talent")
a.image_point=a.panel:getUIByName("Image_point")
a.panel_cost=a.panel:getUIByName("Panel_cost")
a.label_levelRequire=a.panel:getUIByName("Label_levelRequire")
a.label_name1:setText(" ")
a.label_name2:setText(" ")
a.label_num1:setText(" ")
a.label_num2:setText(" ")
g.util.addLabelStrokeHex(a.label_cost,"5c3320")
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_att_name%s",b))
a[string.format("label_att_old%s",b)]=a.panel:getUIByName(string.format("Label_att_old%s",b))
a[string.format("label_att_new%s",b)]=a.panel:getUIByName(string.format("Label_att_new%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("image_attr_bg%s",b)]=a.panel:getUIByName(string.format("Image_attr%s_bg",b))
end
a.button_starUp=a.panel:getUIByName("Button_progress")
a.button_starUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:initSlot()
a.star1=PetAdvanceStarView:new()
a.star2=PetAdvanceStarView:new()
a.star1:regUI(a.pl_star,180,nil,-12,nil,30,30)
a.star2:regUI(a.pl_starNext,180,nil,-12,nil,30,30)
end
_B(_M,"createEventTable",5218,"createTabSound",3607,"setItem",1243,"update",1243)
function onBagChange(a)
local b=a.item.progress_level+1
if a.item:getProgressMax()==a.item.progress_level then
a.label_num1:setVisible(false)
a.label_num2:setVisible(false)
a["slot_1"]._ui:setVisible(false)
a["slot_2"]._ui:setVisible(false)
return
end
a.item_id_2,a.item_id_1=a.record["progress_item_cost"][b][1],a.record["progress_item_cost"][b][2]
local c,d=a.record["progress_item_cost_number"][b][1],a.record["progress_item_cost_number"][b][2]
a["slot_1"]:addContent(a.item_id_1)
a.label_name1:setText(" ")
local e=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.label_num1:setText(string.format("%s/%s",e,d))
local f=e<d
a["slot_1"]:setIconOpacity(f)
if(f)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
if(c>0)then
a["slot_2"]:addContent(a.item_id_2)
a.label_name2:setText(" ")
a["slot_2"]._ui:setVisible(true)
local h=a.proxy:getBrochureItemMaterialNum(a.item_id_2,a.item)
a.label_num2:setText(string.format("%s/%s",h,c))
local i=h<c
a.label_num2:setVisible(true)
a["slot_2"]:setIconOpacity(i)
a["slot_2"]._ui:setVisible(true)
if(i)then
a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.label_num2:setVisible(false)
end
end
_B(_M,"updateValue",5143)
function updateGift(a)
local b,c=a.item:getNextProgressGift()
if b then
a.image_talent:setVisible(true)
local d=g.databaseManager.herogiftReader:getRowById(b)
local e=string.format(lang("translate_1149"),c)
local f=string.format("【%s】%s (%s)",d["name"],d["des"],e)
a.label_talent:setText(f)
else
a.image_talent:setVisible(false)
end
end
function updateValue_max(a)
local b=a.item.progress_level
if a.item:getProgressMax()==b then
a.label_num1:setVisible(false)
a.label_num2:setVisible(false)
a["slot_1"]._ui:setVisible(false)
a["slot_2"]._ui:setVisible(false)
end
a.star1:setStarNum(a.item.progress_level)
a.label_des:setVisible(a.isProgressMax)
a:updateCopper(0)
a.image_point:setVisible(false)
a.pl_starNext:setVisible(false)
for c=1,4 do
local d=a[string.format("label_attrName%s",c)]
local e=a[string.format("label_att_old%s",c)]
local f=a[string.format("label_att_new%s",c)]
local h=a[string.format("image_point%s",c)]
local i=a[string.format("image_attr_bg%s",c)]
local j=a.item:getProgressMax()>b
f:setVisible(j)
h:setVisible(j)
i:setVisible(j)
local k=a.item.attrMap[c]
if k then
local l=g.databaseManager.affixReader:getName(k[1])
local m=math.floor(k[2]*(1+a.item:getPerAddByLevel(a.item.progress_level+1)))
d:setText(l)
e:setText(math.floor(k[2]*(1+a.item:getPerAddByLevel(a.item.progress_level))or 0))
f:setText(m or 0)
else
d:setText(" ")
e:setText(" ")
f:setText(" ")
h:setVisible(false)
i:setVisible(false)
end
end
a.label_levelRequire:setText("")
end
function updateValue_normal(a)
a.label_des:setVisible(a.isProgressMax)
a.label_cost:setVisible(not a.isProgressMax)
a.image_silver:setVisible(not a.isProgressMax)
local b=a.item.progress_level+1
if b>=a.item:getProgressMax()then
b=a.item:getProgressMax()
end
local c=a.item.progress_level+1
a.item_id_2,a.item_id_1=a.record["progress_item_cost"][c][1],a.record["progress_item_cost"][c][2]
local d,e=a.record["progress_item_cost_number"][c][1],a.record["progress_item_cost_number"][c][2]
a["slot_1"]:addContent(a.item_id_1)
a["slot_1"]._ui:setVisible(true)
a.label_num1:setVisible(true)
a.label_name1:setText(" ")
local f=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.label_num1:setText(string.format("%s/%s",f,e))
local h=f<e
a["slot_1"]:setIconOpacity(h)
if(h)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
if(d>0)then
a["slot_2"]._ui:setVisible(true)
a["slot_2"]:addContent(a.item_id_2)
a.label_name2:setText(" ")
local i=a.proxy:getBrochureItemMaterialNum(a.item_id_2,a.item)
a.label_num2:setText(string.format("%s/%s",i,d))
local j=i<d
a.label_num2:setVisible(true)
a["slot_2"]:setIconOpacity(j)
a["slot_2"]._ui:setVisible(true)
if(j)then
a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.label_num2:setVisible(false)
end
a.star1:setStarNum(a.item.progress_level)
a.star2:setStarNum(b)
a:updateCopper(a.record["progress_copper_cost"][c]or 0)
a.image_point:setVisible(true)
a.pl_starNext:setVisible(true)
for k=1,4 do
local l=a[string.format("label_attrName%s",k)]
local m=a[string.format("label_att_old%s",k)]
local n=a[string.format("label_att_new%s",k)]
local o=a[string.format("image_point%s",k)]
local p=a[string.format("image_attr_bg%s",k)]
n:setVisible(true)
o:setVisible(true)
p:setVisible(true)
local q=a.item.attrMap[k]
if q then
local r=g.databaseManager.affixReader:getName(q[1])
local s=math.floor(q[2]*(a.item:getPerAddByLevel(a.item.progress_level+1)))
l:setText(r)
m:setText(math.floor(q[2]*(a.item:getPerAddByLevel(a.item.progress_level))or 0))
n:setText(s or 0)
else
l:setText(" ")
m:setText(" ")
n:setText(" ")
o:setVisible(false)
p:setVisible(false)
end
end
if a.item.reinforce_level>=a.item["dbItem"]["progress_need_lv"][a.item.progress_level+1]then
a.label_levelRequire:setColor(ccc3(0x2f,0xf1,0x35))
a.panel_cost:setVisible(true)
a.label_levelRequire:setText("")
else
a.label_levelRequire:setColor(ccc3(0xff,0x1e,0x1e))
a.panel_cost:setVisible(false)
a.label_levelRequire:setText(string.format(lang("pet_4"),a.item["dbItem"]["progress_need_lv"][a.item.progress_level+1]))
end
end
_B(_M,"updateCopper",5567,"onTouchSlot1",2928,"onTouchSlot2",2929,"initSlot",5858)
function onButtonProgress(a)
if(a.proxy:isBrochureCanProgress(a.item,true)==false)then
return
end
local b=function(b)
a:updateValue()
a.brochureExtMainPanel:updatePetAdvanceStarView()
g.moduleManager.open(g.panelNameConst.brochureAdvanceOkPanel,{item=a.item})
end
a.proxy:upgradeBrochure(a.item,b,a.cost_copper)
end
_B(_M,"dispose",4428) end)
_R("game/modules/brochure/ext/component/BrochureInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
BrochureDetailInfoCell=_RM"brochure.ext.component.attr.BrochureDetailInfoCell"
BrochureStrengthGiftPanel=_RM"brochure.ext.component.attr.BrochureStrengthGiftPanel"
BrochureAdvanceGiftPanel=_RM"brochure.ext.component.attr.BrochureAdvanceGiftPanel"
BrochureRedGiftPanel=_RM"brochure.ext.component.attr.BrochureRedGiftPanel"
BrochureGoldGiftPanel=_RM"brochure.ext.component.attr.BrochureGoldGiftPanel"
BrochureDarkGoldGiftPanel=_RM"brochure.darkGold.BrochureDarkGoldGiftPanel"
BrochurePurpleGoldGiftPanel=_RM"brochure.purpleGold.BrochurePurpleGoldGiftPanel"
BrochureDetailCell=_RM"brochure.ext.component.attr.BrochureDetailCell"
BrochureFragmentDetailCell=_RM"brochure.ext.component.attr.BrochureFragmentDetailCell"
BrochureProgressMasterCell=_RM"brochure.ext.component.attr.BrochureProgressMasterCell"
_B(_M,"ctor",152,"initLayout",3885)
function setItem(a,b)
a:removeItem()
if not(b["dbItem"]["if_exp"]and b["dbItem"]["if_exp"]>0)then
a.brochureDetailCell1=BrochureDetailCell:new()
a.brochureDetailCell1:setItem(b,1)
a.listView:pushBackCustomItem(a.brochureDetailCell1)
if#b["dbItem"].progress_gift>0 then
a.brochureAdvanceGift=BrochureAdvanceGiftPanel:new()
a.brochureAdvanceGift:setItem(b)
a.listView:pushBackCustomItem(a.brochureAdvanceGift)
end
if#b["dbItem"].strength_gift>0 then
a.brochureStrengthGift=BrochureStrengthGiftPanel:new()
a.brochureStrengthGift:setItem(b)
a.listView:pushBackCustomItem(a.brochureStrengthGift)
end
if(a.is_other_view==false)then
a.brochureProgressMasterCell=BrochureProgressMasterCell:new()
a.brochureProgressMasterCell:setItem(b)
a.listView:pushBackCustomItem(a.brochureProgressMasterCell)
end
if#b["dbItem"].red_gift>0 then
a.brochureRedGift=BrochureRedGiftPanel:new()
a.brochureRedGift:setItem(b)
a.listView:pushBackCustomItem(a.brochureRedGift)
end
if#b["dbItem"].gold_gift>0 then
a.brochureGoldGift=BrochureGoldGiftPanel:new()
a.brochureGoldGift:setItem(b)
a.listView:pushBackCustomItem(a.brochureGoldGift)
end
if#b["dbItem"].darkGold_gift>0 then
a.brochureDarkGoldGift=BrochureDarkGoldGiftPanel:new()
a.brochureDarkGoldGift:setItem(b)
a.listView:pushBackCustomItem(a.brochureDarkGoldGift)
end
local c=b.route and b.route>0 and b.dbItem["purpleGold_gift"..b.route]
if(c and#c>0)then
a.brochurePurpleGoldGift=BrochurePurpleGoldGiftPanel:new()
a.brochurePurpleGoldGift:setItem(b)
a.listView:pushBackCustomItem(a.brochurePurpleGoldGift)
end
end
a.brochureDetailInfo=BrochureDetailInfoCell:new()
a.brochureDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.brochureDetailInfo)
end
function setDbItem(a,b)
a:removeItem()
if not(b["if_exp"]and b["if_exp"]>0)then
a.brochureFragmentDetailCell1=BrochureFragmentDetailCell:new()
a.brochureFragmentDetailCell1:setDbItem(b,2)
a.listView:pushBackCustomItem(a.brochureFragmentDetailCell1)
if#b.progress_gift>0 then
a.brochureAdvanceGift=BrochureAdvanceGiftPanel:new()
a.brochureAdvanceGift:setDbItem(b)
a.listView:pushBackCustomItem(a.brochureAdvanceGift)
end
if#b.strength_gift>0 then
a.brochureStrengthGift=BrochureStrengthGiftPanel:new()
a.brochureStrengthGift:setDbItem(b)
a.listView:pushBackCustomItem(a.brochureStrengthGift)
end
if#b.red_gift>0 then
a.brochureRedGift=BrochureRedGiftPanel:new()
a.brochureRedGift:setDbItem(b)
a.listView:pushBackCustomItem(a.brochureRedGift)
end
if#b.gold_gift>0 then
a.brochureGoldGift=BrochureGoldGiftPanel:new()
a.brochureGoldGift:setDbItem(b)
a.listView:pushBackCustomItem(a.brochureGoldGift)
end
if#b.darkGold_gift>0 then
a.brochureDarkGoldGift=BrochureDarkGoldGiftPanel:new()
a.brochureDarkGoldGift:setDbItem(b)
a.listView:pushBackCustomItem(a.brochureDarkGoldGift)
end
end
a.brochureDetailInfo=BrochureDetailInfoCell:new()
a.brochureDetailInfo:setDbItem(b)
a.listView:pushBackCustomItem(a.brochureDetailInfo)
end
_B(_M,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/brochure/ext/component/BrochureMaterialItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_item=nil
_callback=nil
_att_num=3
_B(_M,"createInstance",239)
function dispose(a)
a._callback=nil
a._att_num=nil
a.item=nil
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
super.dispose(a)
end
_B(_M,"ctor",3232,"initLayout",7003,"regCallback",550)
function regMapItem(a,b,c)a._map_item=b a._index_map=c end
_B(_M,"setData",3001,"updateCell",8362,"clearData",6325,"onclickbgHandler",5887,"createEventTable",2652,"createTabSound",1983) end)
_R("game/modules/brochure/ext/component/BrochureMaterialPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureMaterialItem=_RM"brochure.ext.component.BrochureMaterialItem"
BrochureProxy=_RM"brochure.ext.BrochureProxy"
_addMaterialCallback=nil
_selectCellNum=nil
_selectCellMax=5
_itemTemp=nil
_indexTemp=nil
_arm=nil
_proxy=nil
_B(_M,"dispose",3544)
function ctor(a,b,c)
super.ctor(a,b,c)
a._arm=c[1]
a._addMaterialCallback=c[2]
a._proxy=BrochureProxy:ins()
a._itemTemp={}
for d,e in pairs(a._proxy.baoWuMatrialMap)do
a._itemTemp[d]=e
end
a._indexTemp={}
for f,g in pairs(a._proxy.baoWuMatrialIndex)do
a._indexTemp[f]=g
end
a:initLayout()
end
_B(_M,"initLayout",8263)
function refreshItems(a)
local b=a._proxy:getBrochureStrengthMatrialsItems(a._arm)or{}
print("1===============")
print(g.util.dump(b))
a._list_adapter:resetData(b)
end
function cellCreater(a,b,c)
local d="item"
local e=a._list_adapter:getCellByCellTypeFromPool(d)
if e then
return e
end
local f=BrochureMaterialItem:new()
f:setCellType(d)
local g=function(b,c,d)
if(b)then
a._selectCellNum=a._selectCellNum+1
else
a._selectCellNum=a._selectCellNum-1
end
local e=a._selectCellNum<=a._selectCellMax
if(e)then
a:fixItemMap(b,c,d)
end
a:_fixSelectCellNum()
a:updateExp()
return e
end
f:regCallback(g)
f:regMapItem(a._itemTemp,a._indexTemp)
return f
end
_B(_M,"updateExp",6416,"fixItemMap",7714,"_fixSelectCellNum",2263,"onButtonConfirm",2806,"close",952,"createEventTable",4183,"createTabSound",3336)
function getName(a)return g.panelNameConst.brochureMaterialPanel end end)
_R("game/modules/brochure/ext/component/BrochureProgressMasterDesCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(720,30))
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_brochure_resonnateDes")
a:addChild(b)
a.label_level=b:getUIByName("Label_level")
a.label_attr=b:getUIByName("Label_attr")
end
function setData(a,b)
local c=b[1]
local d=b[2]
local e=g.databaseManager.lvUpMasterReader:getMinLevel(13,c)
a.label_level:setText(string.format(lang("translate_1399"),c))
a.label_attr:setText(a:getAttr(13,c)..string.format(lang("translate_1400"),e))
if(d>=c)then
a.label_level:setColor(ccc3(0x42,0xcd,0x46))
a.label_attr:setColor(ccc3(0x42,0xcd,0x46))
else
a.label_level:setColor(ccc3(0xce,0xba,0xad))
a.label_attr:setColor(ccc3(0xce,0xba,0xad))
end
end
_B(_M,"getAttr",6739) end)
_R("game/modules/brochure/ext/component/BrochureProgressMasterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureProgressMasterDesCell=_RM"brochure.ext.component.BrochureProgressMasterDesCell"
_B(_M,"ctor",2323)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_resonateMain")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:getUIByName("Image_bg"):setTouchEnabled(true)
a.panel:getUIByName("Panel_3"):setTouchEnabled(false)
a.listView_resonate=a.panel:getUIByName("ListView_resonate")
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.listView_resonate,BrochureProgressMasterDesCell,30,0,1)
local b=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(13)
local c=g.mainData.heroFormationData.masterInfo:getMasterLevel(13)
local d={}
for e=1,b do
table.insert(d,{e,c})
end
a.listView:resetData(d)
end
function getName(a)return g.panelNameConst.brochureProgressMasterPanel end end)
_R("game/modules/brochure/ext/component/BrochureQuickStrengthPanel",function(...) module(...,_SU"BasePanel",_PS)BrochureProxy=_RM"brochure.ext.BrochureProxy"FormationUtil=_RM"heroFormation.FormationUtil"item=nil is_select_zi=nil is_select_cheng=nil select_num=nil select_material=nil
function ctor(a,b,c)super.ctor(a,b,c)a.baoWuMatrialMap={}a._arm=c.arm a.cb=c.cb a.proxy=BrochureProxy:ins()a:calOnceExpLimit()a:initMateril()a:initLayout()a:setOutSideClose(true)if(a.itemMax1 or 0)+(a.itemMax2 or 0)+(a.itemMax3 or 0)>0 then a:onButtonChgMax()end end
function initMateril(a)a.itemMax1=g.mainData.bagData:getNumByTempId(800001)a.itemMax2=g.mainData.bagData:getNumByTempId(800002)a.itemMax3=g.mainData.bagData:getNumByTempId(800003)a._add_level=0 a.select_num=0 end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_brochure_quickLevelupPanel"a:addWidget(a.panel)a.image_icon=a.panel:getUIByName"Image_icon"a.label_level1=a.panel:getUIByName"Label_level1"a.label_level2=a.panel:getUIByName"Label_level2"a.label_num1=a.panel:getUIByName"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.label_num3=a.panel:getUIByName"Label_num3"a.materialBg1=a.panel:getUIByName"Image_materialBg1"a.materialBg2=a.panel:getUIByName"Image_materialBg2"a.materialBg3=a.panel:getUIByName"Image_materialBg3"a.label_name=a.panel:getUIByName"Label_name"a.label_exp=a.panel:getUIByName"Label_exp"a.label_num=a.panel:getUIByName"Label_num"a.label_name:setText(a._arm.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a._arm.dbItem.quality))a.label_name:setColor(b)a.label_level1:setText(a._arm.reinforce_level)a.label_level2:setText(a._arm.reinforce_level)a.label_exp:setText(0)a.label_num:setText(0)a.label_num1:setText(string.format("%s/%s",0,a.itemMax1))a.label_num2:setText(string.format("%s/%s",0,a.itemMax2))a.label_num3:setText(string.format("%s/%s",0,a.itemMax3))local c=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._arm.templateId,1,g.priceTypeConst.TYPE_5,false,nil,false)a.image_icon:addChild(c)local d=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,800001,1,g.priceTypeConst.TYPE_2,false,nil,false)a.materialBg1:addChild(d)local e=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,800002,1,g.priceTypeConst.TYPE_2,false,nil,false)a.materialBg2:addChild(e)local f=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,800003,1,g.priceTypeConst.TYPE_2,false,nil,false)a.materialBg3:addChild(f)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"createEventTable",7286,"createTabSound",6466)
function onButtonConfirm(a)if a.select_num==0 then g.alertSuspend:showAlert(lang"translate_1052")return end a.proxy.baoWuMatrialMap=a.baoWuMatrialMap if a.proxy:sendBrochureReinforceRequest(a._arm)then a.cb()end a:close()end
_B(_M,"onButtonCancel",143)
function onButtonChgMax(a)local b=a.itemMax1+a.itemMax2+a.itemMax3 a:onButtonChg(b)end
function onButtonChgMin(a)local b=a.itemMax1+a.itemMax2+a.itemMax3 a:onButtonChg(-b)end
function onButtonChg(a,b)local c=a.select_num+b local d=a.itemMax1+a.itemMax2+a.itemMax3 if c>d then c=d elseif c<0 then c=0 end if(c-a.select_num)>0 then local e=g.itemFactory:getRecord(800001).enhance_provide_exp or 1 local f=g.itemFactory:getRecord(800002).enhance_provide_exp or 1 local h=g.itemFactory:getRecord(800003).enhance_provide_exp or 1 local i=a.onceExpLimit or 0 local j=a.itemMax1*e local k=a.itemMax2*f local l=d if i<=j then l=math.ceil(i/math.max(1,e))elseif i<=j+k then l=a.itemMax1+math.ceil((i-j)/math.max(1,f))else l=a.itemMax1+a.itemMax2+math.ceil((i-j-k)/math.max(1,h))end if l<a.select_num then l=a.select_num end if c>l then c=l end end a:updateMaterilaNum(c)end
_B(_M,"updateMaterilaNum",2764,"getNum",3259)
function updateSelectMaterial(a)local b,c,d=a:calNum(a.select_num)a.label_num1:setText(string.format("%s/%s",b,a.itemMax1))a.label_num2:setText(string.format("%s/%s",c,a.itemMax2))a.label_num3:setText(string.format("%s/%s",d,a.itemMax3))local e={}if b~=0 then local f=g.mainData.bagData:getItemByTempId(800001)local h=b for i,j in ipairs(f)do if h<=j.num then e[j]=h break else e[j]=j.num h=h-j.num end end end if c~=0 then local k=g.mainData.bagData:getItemByTempId(800002)local l=c for m,n in ipairs(k)do if l<=n.num then e[n]=l break else e[n]=n.num l=l-n.num end end end if d~=0 then local o=g.mainData.bagData:getItemByTempId(800003)local p=d for q,r in ipairs(o)do if p<=r.num then e[r]=p break else e[r]=r.num p=p-r.num end end end a._add_level=0 local s=0 for t,u in pairs(e)do local v=t.dbItem.enhance_provide_exp or 0 local w=t.reinforce_exp or 0 s=s+(v+w)*u end local x,y,z=a._arm:getReinforceExp()a.label_exp:setText(s)if s>0 then local A=a._arm:getReinforceMax()local B=a._arm.dbItem.en_id local C=x while s>0 do local D=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(B,C)if not D or D<=0 then break end if y+s>=D then s=s+y-D if C>=A then C=A s=0 else C=C+1 end y=0 else s=0 end end a._add_level=C-x a.label_level2:setText(string.format("%d",C))else a.label_level2:setText(string.format("%d",x))end a.baoWuMatrialMap=e end
function calNum(a,b)if b>a.itemMax1 then if b-a.itemMax1>a.itemMax2 then if b-a.itemMax1-a.itemMax2>a.itemMax3 then return a.itemMax1,a.itemMax2,a.itemMax3 else return a.itemMax1,a.itemMax2,b-a.itemMax1-a.itemMax2 end else return a.itemMax1,b-a.itemMax1,0 end else return b,0,0 end end
_B(_M,"calOnceExpLimit",6276,"clear",2)
function dispose(a)a.baoWuMatrialMap=nil a._arm=nil a.cb=nil a.proxy=nil a.onceExpLimit=nil end
function getName(a)return g.panelNameConst.brochureQuickStrengthPanel end end)
_R("game/modules/brochure/ext/component/BrochureStrengthOkPanel",function(...) module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
_bigIconField="item"
_brochureArmatureMode=true
_closeCallbackField="call_back"
function parseArgs(a,b)
a.item=b["item"]
a.gift_id=b["gift_id"]
a.call_back=b["call_back"]
end
function updateValue(a)
a.title:loadTexture("jsonUI/publicSource/word/public_word_qianghua.png")
local b=a.item.reinforce_level
local c=a.item.dbItem
local d=g.databaseManager.affixReader
a:_applyNameColors(c.quality)
a.labelName1:setText(string.format("%s+%d",c.name,b-1))
a.labelName2:setText(string.format("%s+%d",c.name,b))
a:_applyHeroGift(a.gift_id,"des")
local e=a.item.attrMap
a.attr_add={}
for f=1,4 do
local h=e[f]
if h then
a:_setAttrRow(f,d:getName(h[1]),math.floor(h[2]),math.floor(h[3]))
else
a:_setAttrRow(f,nil)
end
end
end
function getName(a)return g.panelNameConst.brochureStrengthOkPanel end end)
_R("game/modules/brochure/ext/component/BrochureStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BrochureProxy=_RM"brochure.ext.BrochureProxy"TreasureMaterialSlot=_RM"arm.component.TreasureMaterialSlot"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FormationTipUtil=_RM"heroFormation.FormationTipUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"UIEffectUtil=require"ui.UIEffectUtil"ArmAttCell=_RM"arm.component.ArmAttCell"_arm=nil _proxy=nil _max_matrial_num=5 _matrial_temp=nil _is_animation=nil _add_level=nil _is_play_effect=nil _lst_exp_info=nil _lst_send_success=nil _bag_is_update=nil _cur_click_tag=nil
function addNoter(a)regNotification(g.noteConst.BROCHURE_REINFORCE_OK,a.onReinforceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.BROCHURE_REINFORCE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
_B(_M,"dispose",7271)
function ctor(a,b,c)super.ctor(a,b,c)a._proxy=BrochureProxy:ins()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a._lst_send_success=true a._bag_is_update=true a._cur_click_tag=0 a:initLayout()a:addNoter()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_brochure_StrengthMain"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initMaterialSlot()a.btn_strength=a.panel:getUIByName"Button_strength"a.btn_strength:setTitleText(lang"strength")a.btn_strength:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_autoAdd=a.panel:getUIByName"Button_autoAdd"a.btn_autoAdd:setTitleText(lang"auto_add")a.btn_autoAdd:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_levelUp=a.panel:getUIByName"Button_quickLevelup"a.btn_levelUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._lb_lv_name=a.panel:getUIByName"Label_lv"a._lb_level=a.panel:getUIByName"Label_level"a._progress_bar=a.panel:getUIByName"ProgressBar_exp"a._lb_exp=a.panel:getUIByName"Label_exp"g.util.addLabelStroke(a._lb_exp,ccc3(0,0,0))a._progress_adapter=ProgressBarAdapter:new()local b={}b.label_level=a._lb_level b.bar=a._progress_bar b.label_per=a._lb_exp a._progress_adapter:regUI(b)a._progress_add_bar=a.panel:getUIByName"ProgressBar_addexp"a._list_view=a.panel:getUIByName"ListView_att"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,ArmAttCell,45,5,1,200,0)a._img_gift=a.panel:getUIByName"Image_talent"a._lb_arm_gift=a.panel:getUIByName"Label_talent"end
_B(_M,"getMaterialSlot",2178,"creatMaterialSlot",3629,"initMaterialSlot",4593)
function removeArm(a)a._lb_level:setText" "a._progress_bar:setPercent(0)a._lb_exp:setText" "a:clearMaterial()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a._matrial_temp={}a._add_level=nil if a._progress_adapter then a._progress_adapter:removeTimer()end end
_B(_M,"setItem",1227,"update",1227)
function addArm(a)a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:removeArm()if not a._arm then return end local b,c,d=a._arm:getReinforceExp()a._lst_exp_info={b,c,d}a._lb_level:setText(string.format("%d",b))local e=c.."/"..d a._progress_bar:setPercent(c/d*100)a._lb_exp:setText(e)a._progress_add_bar:setPercent(0)local f=a._arm:getReinforceMax()if b>=f then a._lb_exp:setText(lang"ui_2457")end local h,i=a._arm:getNextStrengthGift()if h then a._img_gift:setVisible(true)local j=g.databaseManager.herogiftReader:getRowById(h)local k=string.format(lang"arm_gift_lock_level",i)local l=string.format("【%s】%s (%s)",j.name,j.des,k)a._lb_arm_gift:setText(l)else a._img_gift:setVisible(false)end a:playPlusAction(true)a:setAttr()sendNotification(g.noteConst.ARM_ADD_ATT_VISIBLE,false)end
_B(_M,"setAttr",7586)
function addMateril(a,b,c)if c then a._matrial_temp=b or{}else a._matrial_temp={}for d,e in pairs(a._proxy.baoWuMatrialMap)do for f=1,e do table.insert(a._matrial_temp,d)end end table.sort(a._matrial_temp,a._proxy.sortBrochures)end for g,h in pairs(a._matrial_temp)do local i=a:getMaterialSlot(g)i:addContent(h)a:setMaterialCloseVisible(g,true)end a:calculateMaterilCost()a:setAttr()a:refreshStrengthButton()end
_B(_M,"removeMateril",7016,"clearMaterial",4859)
function calculateMaterilCost(a)a._add_level=0 local b=0 local c=0 for d,e in pairs(a._proxy.baoWuMatrialMap)do for f=1,e do local h=0 b=b+h or 0 local i=d.dbItem.enhance_provide_exp local j=d.reinforce_exp or 0 local k=i+j c=c+k or 0 end end local l,m,n=a._arm:getReinforceExp()local o=(m+c).."/"..n a._progress_add_bar:setPercent((m+c)/n*100)a._lb_exp:setText(o)if c>0 then local p=a._arm:getReinforceMax()local q=a._arm.dbItem.en_id local r=l while c>0 do local s=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(q,r)if m+c>=s then c=c+m-s if r>=p then r=p c=0 else r=r+1 end m=0 else c=0 end end a._add_level=r-l a._lb_level:setText(string.format("%d",r))if a._add_level>0 then a:startAnimation()end else a._lb_level:setText(string.format("%d",l))a:stopAnimation()end end
_B(_M,"setMaterialCloseVisible",4137)
function onReinforceOk(a,b)local c=b.data local d=c.arm local e=c.up_level a._item=d a._cur_click_tag=a._cur_click_tag+1 a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:addArm()a:refreshStrengthButton()if a.brochureExtMainPanel then local f=function()a._is_play_effect=nil a.brochureExtMainPanel:setIsPlayEffect()a:refreshStrengthButton()end local g=function()a.brochureExtMainPanel:playShowGift(e,a._cur_click_tag,a._cur_click_tag,f)end local h=a._item:getReinforceAdd(e)local i=false if e<=0 then i=true local j=string.format("%s + %d",lang"exp",a._lst_add_exp or 0)h={}h[1]=j end a.brochureExtMainPanel:playStrengthSucessEffect(e,h,g,i)end end
_B(_M,"bagUpdate",104,"playProgressEffect",598,"getStrengthExpByLevel",4530)
function onButtonStrengthHandler(a)if a._is_play_effect then return end if a._lst_send_success and a._bag_is_update then local b=a._proxy:sendBrochureReinforceRequest(a._arm)if b then a._lst_send_success=nil a._bag_is_update=nil end end end
function quickLevelup(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a._arm:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local b=g.mainData.bagData:getNumByTempId(800001)+g.mainData.bagData:getNumByTempId(800002)+g.mainData.bagData:getNumByTempId(800003)if b>0 then a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a:clearMaterial()a:refreshStrengthButton()g.moduleManager.open(g.panelNameConst.brochureQuickStrengthPanel,{arm=a._arm,cb=function(...)a._lst_send_success=nil a._bag_is_update=nil a._quick_levelup=true end})else local c=800001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})end end
function autoAddMaterial(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a._arm:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local b=a._proxy:getBrochureStrengthMatrialsItems(a._arm,true)if b and#b>0 then a:clearMaterial()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}for c=1,a._max_matrial_num do local d=b[c]if d then a._proxy.baoWuMatrialMap[d]=(a._proxy.baoWuMatrialMap[d]or 0)+1 if not a._proxy.baoWuMatrialIndex[d]then a._proxy.baoWuMatrialIndex[d]={}end table.insert(a._proxy.baoWuMatrialIndex[d],c)end end a:addMateril(b,true)else local e=800001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})end end
function mSlotHandler(a,b)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a._arm:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local c=a:getMaterialSlot(b)if c._data then a:removeMateril(c._data,b)c:removeContent()a:refreshStrengthButton()else a:clearMaterial()local d=function()a:addMateril()end g.moduleManager.open(g.panelNameConst.brochureMaterialPanel,{a._arm,d})end end
_B(_M,"createEventTable",7275,"createTabSound",6468,"stopAnimation",6140,"startAnimation",3914,"getAddAnimation",5457,"playPlusAction",598,"playMaterialEffect",192,"playAdvanceCostFlyEffect",1514,"refreshStrengthButton",5100) end)
_R("game/modules/brochure/ext/component/attr/BrochureAdvanceGiftPanel",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_StrengthTalentCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a._container=a.panel:getUIByName("Panel_3")
a.img_title=a.panel:getUIByName("Image_title")
a.img_title:loadTexture("jsonUI/publicSource/word/public_word_shengxingtianfu.png")
a:addChild(a.panel)
end
function setDbItem(a,b)
a.gold_gift=b.gold_gift
local c=b["progress_gift"]
a:setData(c,0)
end
function setItem(a,b)
a.gold_gift=b["dbItem"].gold_gift
a.gold_rank=b.gold_rank
local c=b["dbItem"]["progress_gift"]
local d=b.progress_level
a:setData(c,d)
end
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
if b==nil then return end
for f=#b,1,-1 do
local h=b[f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i==c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
l="42cd46"
local m=a.gold_gift
if f>=#b and
#m>0 and
m[#m]and
a.gold_rank>=m[#m][1]then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local n=g.databaseManager.herogiftReader:getRowById(j)
local o=Label:create()
o:setColor(k)
o:setFontSize(22)
o:setAnchorPoint(ccp(0,1))
o:setPositionX(15)
a._container:addChild(o)
o:setText(n.name)
local p=n.des or lang("zyl_bag_46")
local q=string.format("<tp=1,c=%s,fs=22,>%s@|",l,p)
if(i>c)then
q=string.format(lang("armRed_12"),i)..q
end
q="<>"..q
local r,s=g.richTextUtil:hypertextToTable(q)
a._descLbl=g.richTextUtil:createRichTextFromTable(r,CCSize(a._container:getSize().width-e-20,0),s)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
o:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.panel_title:setPositionY(d)
local t=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+t))
end end)
_R("game/modules/brochure/ext/component/attr/BrochureDetailCell",function(...) module(...,_SU"BaseUI",_PS)
_labelHeight=30
_titleHeight=50
_noteHeight=nil
ImageArr={"publicSource/word/public_word_jichushuxing.png","publicSource/word/public_word_shengxingshuxing.png"}
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_BasicAttrCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a.bt=a.panel:getUIByName("Button_strength")
a:addChild(a.panel)
a.bt:setVisible(false)
end
function setItem(a,b,c)
a.item=b
local d
local e=c
local f,g
if e==1 then
g=lang("ui_1609")
f=string.format("%s/%s",b.reinforce_level,b:getReinforceMax())
d=b["attrMap"]
elseif e==2 then
g=lang("translate_1402")
f=string.format("%s/%s",b.progress_level,b:getProgressMax())
d=b["progressAttrMap"]
end
a:setData(d,e,g,f)
end
function setData(a,b,c,d,e)
if b==nil then return end
if c==1 then
a.img_title:loadTexture(ImageArr[1])
elseif c==2 then
a.img_title:loadTexture(ImageArr[2])
end
local f=#b+1
local g=f*_labelHeight+_titleHeight+a._noteHeight
local h=0
for i=f-1,1,-1 do
h=h+1
local j=b[i][1]
local k=b[i][2]*(1+a.item:getProgressPerAdd())
local l=a:createLabel(j,k)
l:setPosition(ccp(60,_labelHeight*(h-1)+5+a._noteHeight))
a:addChild(l)
end
local m=a:createLabel(d,e,true)
m:setPosition(ccp(60,_labelHeight*(f-1)+5+a._noteHeight))
a:addChild(m)
a.panel_title:setPositionY(_labelHeight*f+5+a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,g))
a:setSize(CCSizeMake(a.panel:getSize().width,g))
end
function createLabel(a,b,c,d)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xce,0xba,0xad))
e:setAnchorPoint(ccp(0,0))
e:setPositionX(0)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xFF,0xFF,0xFF))
f:setAnchorPoint(ccp(0,0))
if d==true then
e:setText(b)
f:setText(c)
else
e:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
f:setText(g.databaseManager.affixReader:getShowValue(b,c))
end
local h=Layout:create()
h:setSize(CCSizeMake(200,30))
h:addChild(e)
f:setPositionX(180)
h:addChild(f)
return h
end end)
_A("game/modules/brochure/ext/component/attr/BrochureDetailInfoCell","game/modules/bingShu/component/attr/BingShuDetailInfoCell")
_R("game/modules/brochure/ext/component/attr/BrochureFragmentDetailCell",function(...) module(...,_SU"BaseUI",_PS)
_labelHeight=30
_titleHeight=50
ImageArr={"publicSource/word/public_word_meijizengjia.png","publicSource/word/public_word_jichushuxing.png"}
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_AttrFragmentCell")
a.panel_title=a.panel:getUIByName("Panel_show")
a.img_title=a.panel:getUIByName("Image_title")
a:addChild(a.panel)
end
function setDbItem(a,b,c)
local d
if c==1 then
d=b["grow_ids"]
else
d=b["base_ids"]
end
a:setData(d,c)
end
function setData(a,b,c)
if b==nil then return end
if c==1 then
a.img_title:loadTexture(ImageArr[1])
else
a.img_title:loadTexture(ImageArr[2])
end
local d=#b
local e=d*_labelHeight+_titleHeight
local f=0
for h=d,1,-1 do
local i=b[h][1]
local j=b[h][2]
f=f+1
local k=Label:create()
k:setFontSize(22)
k:setColor(ccc3(0xce,0xba,0xad))
k:setAnchorPoint(ccp(0,0))
k:setText(g.databaseManager.affixReader:getRowById(i)["display_name"]..":")
local l=Label:create()
l:setFontSize(22)
l:setColor(ccc3(0xce,0xba,0xad))
l:setAnchorPoint(ccp(0,0))
l:setText(g.databaseManager.affixReader:getShowValue(i,j))
local m=Layout:create()
m:setSize(CCSizeMake(200,30))
m:addChild(k)
l:setPositionX(140)
m:setColor(ccc3(0,0,0))
m:addChild(l)
m:setPosition(ccp(100,_labelHeight*(f-1)+5))
a:addChild(m)
end
a.panel_title:setPositionY(30*d+5)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,e))
a:setSize(CCSizeMake(a.panel:getSize().width,e))
end end)
_R("game/modules/brochure/ext/component/attr/BrochureGoldGiftPanel",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_StrengthTalentCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a._container=a.panel:getUIByName("Panel_3")
a.img_title=a.panel:getUIByName("Image_title")
a.img_title:loadTexture("jsonUI/publicSource/word/public_word_shengjintianfu.png")
a:addChild(a.panel)
end
function setDbItem(a,b)local c=b["gold_gift"]a:setData(c,0)end
function setItem(a,b)
local c=b["dbItem"]["gold_gift"]
local d=b.gold_rank
local e=d
if b:isGoldMax()and b:isDarkGoldMax()then
e=d-1
end
a:setData(c,e)
end
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
if b==nil then return end
for f=#b,1,-1 do
local h=b[f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i<=c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
l="42cd46"
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("zyl_bag_46")
local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)
if(i>c)then
p=string.format(lang("translate_2226"),i)..p
end
p="<>"..p
local q,r=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(q,CCSize(a._container:getSize().width-e-20,0),r)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.panel_title:setPositionY(d)
local s=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+s))
end end)
_R("game/modules/brochure/ext/component/attr/BrochureProgressMasterCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_resonateCell")
a.panel_title=a.panel:getUIByName("Panel_show")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_help"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function createEventTable(a)
local b={}
b["Button_help"]=function()a:onButtonHelp()end
return b
end
function onButtonHelp(a)g.moduleManager.open(g.panelNameConst.brochureProgressMasterPanel)end
function setItem(a,b)
a._noteHeight=0
a:setMaster(b)
local c=_titleHeight+a._noteHeight
a.panel_title:setPositionY(a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,c))
a:setSize(CCSizeMake(a.panel:getSize().width,c))
end
function setMaster(a,b)
local c,d=0," "
if(b.formationPos)then
c=g.mainData.heroFormationData.masterInfo:getMasterLevel(13)
end
local e=lang("translate_1401")
if c>0 then
local f=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(13)
if c==f then
for h=f,1,-1 do
local i=g.databaseManager.lvUpMasterReader:getMinLevel(13,h)
local j={
{["type"]=1,["text"]=string.format(lang("translate_1077"),h,a:getAttr(13,h))
,["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=22}
}
local k=g.richTextUtil:createRichTextFromTable(j,CCSize(370,0))
k:setAnchorPoint(ccp(0,0))
a:addChild(k)
a._noteHeight=a._noteHeight+k:getTextHeight()+5
k:setPosition(ccp(30,a._noteHeight))
end
else
local l=g.databaseManager.lvUpMasterReader:getMinLevel(13,c+1)
local m={
{["type"]=1,["text"]=string.format(lang("translate_1077"),c+1,a:getAttr(13,c+1))..string.format(e,l)
,["color"]=ccc3(0xce,0xba,0xad),["fontSize"]=22}
}
local n=g.richTextUtil:createRichTextFromTable(m,CCSize(370,0))
n:setAnchorPoint(ccp(0,0))
a:addChild(n)
a._noteHeight=a._noteHeight+n:getTextHeight()+5
n:setPosition(ccp(30,a._noteHeight))
for o=c,1,-1 do
local p=g.databaseManager.lvUpMasterReader:getMinLevel(13,o)
local q={
{["type"]=1,["text"]=string.format(lang("translate_1077"),o,a:getAttr(13,o))
,["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=22}
}
local r=g.richTextUtil:createRichTextFromTable(q,CCSize(370,0))
a:addChild(r)
a._noteHeight=a._noteHeight+r:getTextHeight()+5
r:setAnchorPoint(ccp(0,0))
r:setPosition(ccp(30,a._noteHeight))
end
end
else
local s=g.databaseManager.lvUpMasterReader:getMinLevel(13,1)
local t={
{["type"]=1,["text"]=string.format(lang("translate_1077"),1,a:getAttr(13,1))..string.format(e,s)
,["color"]=ccc3(0xce,0xba,0xad),["fontSize"]=22}
}
local u=g.richTextUtil:createRichTextFromTable(t,CCSize(370,0))
u:setAnchorPoint(ccp(0,0))
a:addChild(u)
a._noteHeight=u:getTextHeight()+5
u:setPosition(ccp(30,a._noteHeight))
end
end
_B(_M,"getAttr",6739) end)
_R("game/modules/brochure/ext/component/attr/BrochureRedGiftPanel",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_StrengthTalentCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a._container=a.panel:getUIByName("Panel_3")
a.img_title=a.panel:getUIByName("Image_title")
a.img_title:loadTexture("jsonUI/publicSource/word/public_word_shenghongtianfu.png")
a:addChild(a.panel)
end
function setDbItem(a,b)local c=b["red_gift"]a:setData(c,0)end
function setItem(a,b)
local c=b["dbItem"]["red_gift"]
local d=b.red_rank
a:setData(c,d)
end
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
if b==nil then return end
for f=#b,1,-1 do
local h=b[f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i<=c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
l="42cd46"
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("zyl_bag_46")
local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)
if(i>c)then
p=string.format(lang("translate_2227"),i)..p
end
p="<>"..p
local q,r=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(q,CCSize(a._container:getSize().width-e-20,0),r)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.panel_title:setPositionY(d)
local s=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+s))
end end)
_R("game/modules/brochure/ext/component/attr/BrochureStrengthGiftPanel",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_brochure_StrengthTalentCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a._container=a.panel:getUIByName("Panel_3")
a.img_title=a.panel:getUIByName("Image_title")
a.img_title:loadTexture("jsonUI/publicSource/word/public_word_qianghuatianfu.png")
a:addChild(a.panel)
end
function setDbItem(a,b)local c=b["strength_gift"]a:setData(c,0)end
function setItem(a,b)
local c=b["dbItem"]["strength_gift"]
local d=b.reinforce_level
a:setData(c,d)
end
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
if b==nil then return end
for f=#b,1,-1 do
local h=b[f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i<=c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
l="42cd46"
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("zyl_bag_46")
local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)
if(i>c)then
p=string.format(lang("translate_1403"),i)..p
end
p="<>"..p
local q,r=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(q,CCSize(a._container:getSize().width-e-20,0),r)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.panel_title:setPositionY(d)
local s=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+s))
end end)
_R("game/modules/brochure/gildGold/BrochureGildGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
BrochureUtil=_RM"brochure.BrochureUtil"
_B(_M,"ctor",152,"initLayout",6234)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=BrochureUtil:getGildGoldAttr(b.arm,b["rank"]-1,0)
local f=BrochureUtil:getGildGoldAttr(b.arm,b["rank"],0)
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
_R("game/modules/brochure/gildGold/BrochureGildGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureGildGoldAttrItemCostCell=_RM"brochure.gildGold.BrochureGildGoldAttrItemCostCell"
_B(_M,"ctor",152,"initLayout",4906)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["gildGold_cost_item"]
local e=a.arm.dbItem["gildGold_cost_num"]
local f=a.arm.dbItem["gildGold_cost_item2"]
local g=a.arm.dbItem["gildGold_cost_num2"]
for h=1,8 do
local i=a.rank
if h==8 then
i=i+1
end
local j=BrochureGildGoldAttrItemCostCell:new()
j:setData({index=h,cost_type=1,self_rank=a.rank,rank=i,item1Id=d,item1Num=e,item2Id=f,item2Num=g})
a.list:pushBackCustomItem(j)
if f and g and g[a.rank*8+h]and g[a.rank*8+h]>0 then
local k=BrochureGildGoldAttrItemCostCell:new()
k:setData({index=h,cost_type=2,self_rank=a.rank,rank=i,item1Id=d,item1Num=e,item2Id=f,item2Num=g})
a.list:pushBackCustomItem(k)
end
end
end
_B(_M,"createInstance",239) end)
_A("game/modules/brochure/gildGold/BrochureGildGoldAttrItemCostCell","game/modules/brochure/colorGold/BrochureColorGoldAttrItemCostCell")
_R("game/modules/brochure/gildGold/BrochureGildGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureGildGoldAttrItemAttr=_RM"brochure.gildGold.BrochureGildGoldAttrItemAttr"
BrochureGildGoldAttrItemCost=_RM"brochure.gildGold.BrochureGildGoldAttrItemCost"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_gildGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
local c=a.args.arm
a.title=lang("ui_226")
b:setText(lang("translate_2228"))
end
function _onAttr(a)
a.listView:removeAllItems()
local b
b=BrochureGildGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
end
function _onCost(a)
a.listView:removeAllItems()
local b=a.args.arm
local c=BrochureGildGoldAttrItemCost:new()
c:setData(a.args)
a.listView:pushBackCustomItem(c)
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.brochureGildGoldAttrPanel end end)
_R("game/modules/brochure/gildGold/BrochureGildGoldChangeRoutePanel",function(...) module(...,_SM"armTrayGold.ArmTrayGoldChangeRoutePanel",_PS)
function initDes(a)
if a.arm.gildGoldRoute>0 then
local b=lang("translate_4525")
local c=NAME[a.arm.gildGoldRoute]
a.labelDes:setText(string.format(b,c))
local d=a.arm.dbItem.item_transfer_cost4[1][2]
a.labelGold:setText(d)
a.panelCost:setVisible(true)
elseif a.trayGoldRoute then
local e=lang("translate_2822")
local f=NAME[a.trayGoldRoute]
a.labelDes:setText(string.format(e,f))
a.panelCost:setVisible(false)
end
end
_B(_M,"ctor",1528)
function getName(a)return g.panelNameConst.brochureGildGoldChangeRoutePanel end
_B(_M,"dispose",224) end)
_R("game/modules/brochure/gildGold/BrochureGildGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
BrochureProxy=_RM"brochure.ext.BrochureProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6037)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_brochure_gildGold_gift_skill")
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
local b,c=a.proxy:isBrochureCanAddGildGoldGift(a.arm,a.gift)
if b then
a.proxy:brochureAddGildGoldGift(a.arm,a.gift,function()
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
local c=g.databaseManager.brochureGildGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sbrochureGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isBrochureCanAddGildGoldGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.brochureGildGoldGiftReader:getRowById(a.gift)
local d=a.arm.gildGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_brochure_gildGold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=0
if d==2 then
n=55
elseif d>2 then
n=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(n)
end)
else
a.listView:jumpToPercentVertical(n)
end
end
function updateLimit(a)
local b=g.databaseManager.brochureGildGoldGiftReader:getRowById(a.gift)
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
function updateLimit1(a)
local b=g.databaseManager.brochureGildGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionGildGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.brochureGildGoldGiftDetailPanel end end)
