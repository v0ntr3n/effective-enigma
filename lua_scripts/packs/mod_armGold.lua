local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/armGold/ArmGoldAttrPanel",function(...
)module(...,_SU"BasePanel",_PS)ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmGoldAttrItemAttr=_RM
"armGold.component.ArmGoldAttrItemAttr"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=_RC"ArmConst"_B(_M
,"ctor",3757)function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_gold_check")a:addWidget(a.panel)a.listView=a.panel:
getUIByName("ListView_tupodesc")local b=a.panel:getUIByName("Label_title")local c=a.args.arm local d=lang("ui_226")if
ArmConst.isTreasure(c.type)then b:setText(lang("ui_2942"))d=lang("translate_642")elseif ArmConst.isAwake(c.type)then b:
setText(lang("ui_2737"))d=lang("arm_17")elseif ArmConst.isArm(c.type)then b:setText(lang("translate_2041"))end local e=
ArmGoldAttrItemAttr:new()e:setData(a.args)a.listView:pushBackCustomItem(e)if a.args["gold_gift"]and a.args["gold_gift"][2]
then local f=ArmGoldAttrItemGift:new()f:setData({a.args["gold_gift"]})a.listView:pushBackCustomItem(f)end if a.args[
"gold_union"]then local h=ArmJiBanPanel:new()h:setData(a.args["gold_union"],d)a.listView:pushBackCustomItem(h)end end
function getName(a)return g.panelNameConst.armGoldAttrPanel end end)_R("game/modules/armGold/ArmGoldNewArmPanel",function(...
)module(...,_SU"BasePanel",_PS)ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU
"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"PetGoldItemSkill=_RM"armGold.component.PetGoldItemSkill"
TemplateItem=_RS"item.TemplateItem"_B(_M,"dispose",3912,"ctor",3758,"initLayout",8386,"addArmIcon",6213)function initArmAttr(
a,b)local c=g.itemFactory:getRecord(b)local d=ArmFragmentDetailCell:new()d:setData(c["base_ids"])a.listView:
pushBackCustomItem(d)local e=ArmFragmentDetailCell:new()e:setData(c["grow_ids"],lang("zyl_bag_33"))a.listView:
pushBackCustomItem(e)if c.suit_id then local f=c["suit_id"]local h=g.databaseManager.suitReader:getRowById(f)local i=
ArmDetailSuitCell:new()local j,k=a:getSuitAttr(b)i:setData(j,h.suit_items,k,4)a.listView:pushBackCustomItem(i)end if#c.
strength_gift>0 then local l=TreasureGiftPanel:new()local m=c.strength_gift[#c.strength_gift][1]l:setData(c.strength_gift,
lang("zyl_bag_34"),m,lang("zyl_bag_40"))a.listView:pushBackCustomItem(l)end if#c.advanced_gift>0 then local n=
TreasureGiftPanel:new()local o=c.advanced_gift[#c.advanced_gift][1]n:setData(c.advanced_gift,lang("zyl_bag_35"),o,lang(
"zyl_bag_38"))a.listView:pushBackCustomItem(n)end if(ArmConst.isArm(c["type"])and c["quality"]>=6)then local p=c.star_gift[#c
.star_gift][1]local q=ArmStarGiftCell:new()q:setData(c,p)a.listView:pushBackCustomItem(q)end local r=c.gold_gift if(r and#r>0
)then local s=r[#r][1]local t=ArmGoldAttrItemGift:new()t:setData(r,s)a.listView:pushBackCustomItem(t)end if(ArmConst.isArm(c[
"type"])and c["quality"]>=6)then local u=ArmStarMasterCell:new()u:setData(nil,5)a.listView:pushBackCustomItem(u)end local v=
ArmDetailInfoCell:new()v:setData(c.des or"")a.listView:pushBackCustomItem(v)end _B(_M,"getSuitAttr",7221,"getName",342)end
)_R("game/modules/armGold/ArmGoldOkPanel",function(...)module(...,_SM"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"
ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",
4940)function updateValue(a)a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,
"word/public_word_tupochenggong"))local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.
databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(
false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a.
_frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=
ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.
Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.
label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:
getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.
databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=
string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else local k=a.arm:getGoldGift()if k
then a.haveGift=true local l=g.databaseManager.herogiftReader:getRowById(k)a.label_unlock:setText(l.name)a.label_des:setText
" "a.des=l.des else a.haveGift=false a.panel_gift:setVisible(false)end end local m=a.arm.gold_rank a.labelName1:setColor(
ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local n=lang"translate_1777"a.labelName1:setText(string.
format(n,m-1))a.labelName2:setText(string.format(n,m))a.attr_add={}for o=1,4 do local p=a[string.format("label_attrName%s",o)
]local q=a[string.format("label_attrBefore%s",o)]local r=a[string.format("label_attrAfter%s",o)]local s=a[string.format(
"label_num%s",o)]local t=a[string.format("image_point%s",o)]local u=a[string.format("image_add%s",o)]local v=a.attr_after[o]
if v then local w=v[1]local x=g.databaseManager.affixReader:getName(w)local y=a.attr_before[w]or 0 local z=v[2]p:setText(x)q:
setText(y)r:setText(z)s:setText(0)a.attr_add[o]=z-y t:setVisible(true)u:setVisible(true)else p:setText""q:setText""r:setText
""s:setText""t:setVisible(false)u:setVisible(false)end end end _B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",
7469,"playSkillAction",7938,"getName",343,"close",2271)end)_R("game/modules/armGold/ArmGoldPanel",function(...)module(...,_SU
"tierPromotion.BasePurpleDarkGoldPanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmGoldProxy=_RM
"armGold.ArmGoldProxy"UIEffectUtil=_RU"UIEffectUtil"ArmRedStarView=_RM"pet.component.PetAdvanceStarView"HeroGoldJieItem=_RM
"heroGold.HeroGoldJieItem"ArmJiBanCell=_RU"itemsTipsUI.arm.components.ArmJiBanCell"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"ArmConst=_RC"ArmConst"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
ArmGoldUtil=_RM"armGold.ArmGoldUtil"arm=nil can_up_gold=nil _tierMode="dark_gold"_proxyField="ArmGoldProxy"_utilField=
"ArmGoldUtil"_canUpField="can_up_gold"_useMasterLevel=true _callPanelReady=false _armBgUseTemplateId=true _slotCount=2
_attrRowCount=4 _resList={"common/UI_renwushengjinTX_baoshi1","common/UI_renwushengjinTX_baoshi2",
"common/UI_renwushengjinTX_changjing","common/UI_renwushengjinTX_xingxing","heroStar/tishidianliang",}_rankField="gold_rank"
_levelField="gold_level"_isMaxMethod="isGoldMax"_getRankLevelMethod="getGoldRankAndLevel"_getNextRankLevelMethod=
"getNextGoldRankAndLevel"_getNextGiftMethod="getNextGoldGift"_giftFmtLangKey="translate_1774"_beforeIdField="before_gold"
_okPanelNameKey="armGoldOkPanel"_okPanelCallbackMode=true _yulanPanelNameKey="armGoldNewArmPanel"_B(_M,"getStoneEffectName",
100)function getJsonName(a)return"UI_arm_gold_main"end _B(_M,"getGoldRankMax",2844,"getGoldUpReader",270)function
getEffectPos(a)return ccp(50,80)end function getName(a)return g.panelNameConst.armGoldPanel end function _initDarkGoldLayout(
a)a.panel_arm=UIHelper:seekWidgetByName(a._panel,"Panel_wujianglihui")or UIHelper:seekWidgetByName(a._panel,"Panel_arm")or
UIHelper:seekWidgetByName(a._panel,"Panel_peishi")or UIHelper:seekWidgetByName(a._panel,"Panel_icon")or UIHelper:
seekWidgetByName(a._panel,"Panel_treasure")a._lb_quality=a._panel:getUIByName("Label_rank")a._lb_class=a._panel:getUIByName(
"Label_pinji")a._lb_name=a._panel:getUIByName("Label_name")a._lb_owner=a._panel:getUIByName("Label_equip")g.util.
addLabelStroke(a._lb_quality)g.util.addLabelStroke(a._lb_class)g.util.addLabelStroke(a._lb_owner)g.util.addLabelStroke(a.
_lb_name)g.util.addLabelStroke(a._panel:getUIByName("Label_pinji_title"))a._btn_gold=a._panel:getUIByName(
"Button_achievement_finish")a._btn_gold:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if a._btn_gold and a._btn_gold.clone then local qb=a._btn_gold:clone()local px,py=a._btn_gold:getPosition()a._btn_gold:setPosition(ccp(px-95,py))qb:setName("Button_quickGold")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickGold()end end)a._btn_gold:getParent():addChild(qb,10)a.btn_quickGold=qb end a.label_num1=a._panel:getUIByName(
"Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName("Panel_item1")a.panel_item2=a.
_panel:getUIByName("Panel_item2")a._lb_gold_condition=a._panel:getUIByName("Label_tipe")a._lb_copper=a._panel:getUIByName(
"Label_cost_coin")a._img_copper=a._panel:getUIByName("Image_cost_coin")a.panel_gold_jiban=a._panel:getUIByName(
"Panel_awake_jiban")a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")a.label_level_before=a._panel:getUIByName(
"Label_level_before")a.label_level_after=a._panel:getUIByName("Label_level_after")a.giftUnlockImg=a._panel:getUIByName(
"Image_giftUnlock")a.label_gift_name=a._panel:getUIByName("Label_gift_name")a.label_gift_des=a._panel:getUIByName(
"Label_gift_des")a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")a.panel_attr_before=a._panel:getUIByName(
"Panel_attr_befor")a.label_attr_all=a._panel:getUIByName("Label_attrs_all")a.image_five=a._panel:getUIByName(
"Image_gold_five")for b=1,4 do a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a.
_panel:getUIByName("Label_attr_before"..b)a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)end local c,d=a
:getGoldRankMax()a.panel_jie=a._panel:getUIByName("Panel_gold")for e=1,d do a["panel_up_jie"..e]=a._panel:getUIByName(
"Panel_gold"..e)end for f=1,c do a["image_rank"..f]=a._panel:getUIByName("Image_stone"..f)a["panel_rank"..f]=a._panel:
getUIByName("Panel_effect"..f)end a._star=a.ArmRedStarView:new()a._star:regUI(a._panel:getUIByName("Panel_star"),260)local h=
a:getEffectPos()for i=1,a.arm["gold_rank"]do local j,k=a:getStoneEffectName()a.UIEffectUtil:playArmature(j,k,h,1,a[
"panel_rank"..i])end a.UIEffectUtil:playArmature("UI_renwushengjinTX_changjing",nil,ccp(0,0),1,a._panel:getUIByName(
"Panel_efect_bg"))local l=g.spineSpriteManager:getEffectSprite("shengjin_fushi","shengjin_fushi",1)l:setAnchorPoint(ccp(0.5,
0.5))l:playAnimation("FUSHI",true)a._panel:getUIByName("Panel_spine"):addChild(l)a._spine_bg=l a:initJieItem()a:initSlot()a:
addArmBg()end function initJieItem(a)local b,c=a:getGoldRankMax()for d=1,c do local e=a.HeroGoldJieItem:new()a["panel_up_jie"
..d]:addChild(e,0)a["item_jie"..d]=e end end function initData(a)a.select_level=a.arm["gold_level"]+1 a:updateDes()a:
updateValue()end function updateDes(a)a._lb_name:setText(a.arm["dbItem"]["name"])local b=ccc3(g.qualityColourConst.
getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)a._lb_class:setText(string.format("%s",a.arm["dbItem"][
"item_class"]))a._lb_quality:setText(string.format(lang("arm_19"),g.qualityColourConst.getQualityNameById(a.arm.dbItem.
quality)))a._lb_quality:setColor(b)local c=a.arm:getHeroInfo()a._lb_owner:setText(c and string.format(lang("arm_equiped_hero"
),c:getName())or" ")if a.ArmConst.isArm(a.arm.type)then a._star:setStarNum(a.arm["star_rank"])else a._star:setStarNum(a.arm[
"star_level"])end a:updateCondition()if a.btn_quickGold then a.btn_quickGold:setVisible(a._btn_gold:isVisible())end end function updateCondition(a)if a.arm:isGoldMax()then a._lb_gold_condition:setText(
lang("translate_1797"))a._btn_gold:setVisible(false)else local b=g.mainData.userdata.currentConfig["arm_gold_limit"]if a.arm.
dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED and a.arm.reinforce_level>=b[2]and a.arm.progress_level>=b[3]and a.arm.
star_rank>=b[4]then a.can_up_gold=true a._btn_gold:setVisible(true)a._lb_gold_condition:setText("")else local c=lang(
"translate_2050")if b[2]>0 then c=string.format(lang("translate_1870"),c,b[2])end if b[3]>0 then c=string.format(lang(
"translate_1871"),c,b[3])end if b[4]>0 then c=string.format(lang("translate_1872"),c,b[4])end a._lb_gold_condition:setText(
string.format(lang("translate_1873"),c))a._btn_gold:setVisible(false)end end end function updateValue(a)if a.arm:isGoldMax()
then a.label_level_before:setText(lang("translate_1799"))else a.label_level_before:setText(string.format(lang(
"translate_1772"),a.arm.gold_rank,a.arm.gold_level))end a.label_level_after:setText("")local b,c=a.arm:getGoldRankAndLevel()
local d,e=a.arm:getNextGoldRankAndLevel()a.is_level_up=e>c for f=1,3 do a["image_rank"..f]:setVisible(b<f)end a:
updateMidLayer()a:updateJieItem()a:updateMaterials()a:updateAttrValue()end function updateMidLayer(a)a:updateGift()a:
updateJiBan()end _B(_M,"updateJiBan",612)function updateMaterials(a)if a.arm:isGoldMax()then a.panel_item1:setVisible(false)a
.panel_item2:setVisible(false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)return end local b=a.arm["dbItem"]
["gold_cost"]local c,d=a:getGoldRankMax()local e=a.arm.gold_rank*d+a.select_level if b and b[e]then local f=a.arm["dbItem"][
"gold_cost_num"]local h=1 for i,j in ipairs(b[e])do local k=f[e][i]if k>0 then a["panel_item"..h]:setVisible(true)a[
"slot_item"..h]:addContent(j)local l=g.mainData.bagData:getNumByTempId(j)local m=(l<k)and ccc3(0xdc,0x37,0x37)or ccc3(0xce,
0xba,0xad)a["label_num"..h]:setText(string.format("%s/%s",l,k))a["label_num"..h]:setColor(m)h=h+1 end end for n=h,2 do a[
"panel_item"..n]:setVisible(false)end else a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)end local o=a.arm[
"dbItem"]["gold_cost_coin_num"]if o and o>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:
setText(o)else a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end if a.can_up_gold then a._btn_gold:setVisible(
a.select_level<=a.arm["gold_level"]+1)end if a.btn_quickGold then a.btn_quickGold:setVisible(a._btn_gold:isVisible())end end function updateJieItem(a)if a.arm:isGoldMax()then a.panel_jie:setVisible(false)
return end local b=a:getGoldUpReader()local c,d=a:getGoldRankMax()local e=a.arm["dbItem"]["gold_attr"]local f=a.arm[
"gold_rank"]*d for h=1,d do local i=a["item_jie"..h]local j=b:getRowById(e[f+h])if h<=a.arm["gold_level"]then i:
setImageBallGray(false)i:setData({},h)elseif h==a.select_level then local k=j["attr"]local l=false if#k<=0 then k=j[
"attrs_all"]l=true end i:setData(k,h,l)i:setImageBallGray(true)else i:setData({},h)i:setImageBallGray(true)end end a.
image_five:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_jinjiangshi.png")end function updateAttrValue(a)if a.arm:
isGoldMax()then a:updateAttrLayer()a.label_attr_all:setText("")return end local b=a.arm:getNextGoldRankAndLevel()local c=a:
getGoldUpReader()local d,e=a:getGoldRankMax()if b>=d then a.label_level_after:setText(lang("translate_1799"))elseif a.
select_level==e then a.label_level_after:setText(string.format(lang("translate_1772"),a.arm["gold_rank"]+1,0))else a.
label_level_after:setText(string.format(lang("translate_1772"),b,a.select_level))end local f=a.arm.gold_rank*e+a.select_level
local h=c:getRowById(a.arm["dbItem"]["gold_attr"][f])local i=h["attrs_all"]or{}if#i>0 then a.panel_attr_before:setVisible(
false)a.panel_attr_after:setVisible(false)local j=lang("translate_1773")local k=#i for l,m in pairs(i)do local n=g.
databaseManager.affixReader:getName(m[1])j=j..n..": "..m[2]if l<k then j=j.."\n"end end a.label_attr_all:setText(j)local o,p=
a.arm:getGoldRankAndLevel()local q,r=a.ArmGoldUtil:getAttr(a.arm,o,p)a.attrMap_before=r local s,t=a.arm:
getNextGoldRankAndLevel()a.attrMap_after=a.ArmGoldUtil:getAttr(a.arm,s,t)else a:updateAttrLayer()end end function
playUpLevelEffect(a,b)local c=a.arm.gold_level local d=a["panel_up_jie"..c]local e="UI_renwushengjinTX_xingxing"local f=8 if
c==0 then e="UI_renwushengjinTX_baoshi1"f=6 d=a["panel_up_jie5"]end AudioEngine.playEffectByID(540)a.UIEffectUtil:
playArmatureOnce(e,nil,ccp(0,0),1,d,1)a.UIEffectUtil:delayDoCallback(d,f,function()a.FormationTipUtil:showFcTip()a:
setCanOperate(true)if b then b()end end)end function playUpRankEffect(a,b)local c,d=a:getGoldRankMax()local e=a[
"panel_up_jie"..d]AudioEngine.playEffectByID(541)a.UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_baoshi1",nil,ccp(0,0),1,
e,0,function()local c=a["panel_rank"..a.arm["gold_rank"]]local d=a:getEffectPos()AudioEngine.playEffectByID(542)a.
UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_baoshi2","UI_renwushengjinTX_baoshi2_juqi",d,1,c,0,function()if b then b()
end end)a.UIEffectUtil:delayDoCallback(e,43,function()local b,e=a:getStoneEffectName()a.UIEffectUtil:playArmature(b,e,d,1,c)
end)end)a.UIEffectUtil:delayDoCallback(e,6,function()a.image_five:loadTexture(g.resPathConst.PublicSource..
"bg/public_bg_jinjiangshi2.png")end)end _B(_M,"showUpGoldOkPanel",135)function onButtonToGold(a)a.attrMap_before_temp=a.
attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function()a:updateValue()a:updateArmBg()if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)a._lb_name:setText(a.arm["dbItem"]["name"])local b=ccc3(g.qualityColourConst.
getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem
.quality)a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))a._lb_quality:setText(string.format(lang(
"arm_19"),c))a._lb_quality:setColor(b)end end local c if a.is_level_up then c=function()a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm["gold_level"]+1 a:playUpRankEffect(function()a:
showUpGoldOkPanel()b()end)end end if a._proxy:sendArmToGold(a.arm,c)then a:setCanOperate(false)end end function _sendQuickGoldRpc(a,b)return a._proxy:sendArmToGold(a.arm,b)end function onQuickGold(a)if a._quickGold then return end if not a.arm or a.arm:isGoldMax()then return end a._quickGold=true a._quickGoldSteps=0 a:setCanOperate(false)local function done()local n=a._quickGoldSteps or 0 a._quickGold=false if not tolua.isnull(a._panel)then a:setCanOperate(true)a:updateValue()a:updateArmBg()if a.btn_quickGold then a.btn_quickGold:setVisible(a._btn_gold:isVisible())end if a.arm:isGoldMax()then a._btn_gold:setVisible(false)if a.btn_quickGold then a.btn_quickGold:setVisible(false)end a._lb_name:setText(a.arm["dbItem"]["name"])local c=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(c)local d=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))a._lb_quality:setText(string.format(lang("arm_19"),d))a._lb_quality:setColor(c)end end if n>0 then g.alertSuspend:showAlert("Đã tăng Kim nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a._panel)or not a.arm or a.arm:isGoldMax()or a._quickGoldSteps>=50 then done()return end a.select_level=a.arm["gold_level"]+1 local ok=a:_sendQuickGoldRpc(function()a._quickGoldSteps=(a._quickGoldSteps or 0)+1 if not tolua.isnull(a._panel)then a.select_level=a.arm["gold_level"]+1 a:updateValue()a:updateArmBg()end step()end)if not ok then done()end end step()end function onPanelAttr(a
,b)local c={b,a.arm.giftMap_gold[b]}g.moduleManager.open(g.panelNameConst.armGoldAttrPanel,{rank=b,arm=a.arm,gold_gift=c})end
function onPanelLevel(a,b)if a.arm["gold_level"]>=b then return end a.select_level=b a:updateMaterials()a:updateAttrValue()a:
updateJieItem()a:updateMidLayer()end function onPanelIcon(a,b)local c=a.arm["dbItem"]["gold_cost"]local d,e=a:getGoldRankMax(
)local f=a.arm.gold_rank*e+a.select_level if c and c[f]and c[f][b]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=c[f][b]})end end function createEventTable(a)local b={Button_achievement_finish=function()a:onButtonToGold()
end,Button_back=function()a:onButtonExit()end,Button_yulan=function()a:onButtonYulan()end,Panel_item1=function()a:
onPanelIcon(1)end,Panel_item2=function()a:onPanelIcon(2)end,}local c,d=a:getGoldRankMax()for e=1,c do b["Panel_effect"..e]=
function()a:onPanelAttr(e)end end for f=1,d do b["Panel_touch"..f]=function()a:onPanelLevel(f)end end return b end function
createTabSound(a)local b={Button_achievement_finish=g.soundConst.SOUND_UI_NORMAL_CLICK,Button_back=g.soundConst.
SOUND_UI_NORMAL_BACK,Button_yulan=g.soundConst.SOUND_UI_NORMAL_CLICK,}local c,d=a:getGoldRankMax()for e=1,c do b[
"Panel_effect"..e]=g.soundConst.SOUND_CHAT_SEND_BTN end for f=1,d do b["Panel_touch"..f]=g.soundConst.SOUND_CHAT_SEND_BTN end
return b end end)_R("game/modules/armGold/ArmGoldProxy",function(...)module(...,_SC"BaseProxy",_PS)ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",4935,"isArmCanToGold",8369,"sendArmToGold",5578,
"isTreasureCanToGold",8368,"sendToGoldTreasure",5582,"isPetCanToGold",8326,"sendToGoldPet",5580,"isAwakeCanToGold",8334)
function sendAwakeToGold(a,b,c)if(a:isAwakeCanToGold(b,true)==false)then return end g.network:sendMsg("forge.toGoldAwake",
function(d,e)a:onToGold(d,e,b,c)end,{b.id})return true end _B(_M,"onToGold",8084)end)_R("game/modules/armGold/ArmGoldUtil",
function(...)module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"function getAttr(a,b,c,d)local e=b["dbItem"]local f={}
local h=b["type"]if ArmConst.isAwake(h)then local i=g.mainData.userdata.currentConfig["jewel_gold_number"]if c==i[1]then d=0
end local j=c*(i[2])+d for k=1,j do local l=e["gold_attr"][k]local m=g.databaseManager.awakeGoldUpReader:getRowById(l)local n
=m["attr"]or{}for o,p in pairs(n)do a:_addValue(p[1],p[2],f)end local q=m["attrs_all"]or{}for r,s in pairs(q)do a:_addValue(s
[1],s[2],f)end end elseif ArmConst.isTreasure(h)then local t=g.mainData.userdata.currentConfig["treasure_gold_number"]if c==t
[1]then d=0 end local u=c*(t[2])+d for v=1,u do local w=e["gold_attr"][v]local x=g.databaseManager.treasureGoldUpReader:
getRowById(w)local y=x["attr"]or{}for z,A in pairs(y)do a:_addValue(A[1],A[2],f)end local B=x["attrs_all"]or{}for C,D in
pairs(B)do a:_addValue(D[1],D[2],f)end end elseif ArmConst.isPet(h)then local E=g.mainData.userdata.currentConfig[
"pet_gold_number"]if c==E[1]then d=0 end local F=c*(E[2])+d for G=1,F do local H=e["gold_attr"][G]local I=g.databaseManager.
petGoldUpReader:getRowById(H)local J=I["attr"]or{}for K,L in pairs(J)do a:_addValue(L[1],L[2],f)end local M=I["attrs_all"]or{
}for N,O in pairs(M)do a:_addValue(O[1],O[2],f)end end elseif ArmConst.isArm(h)then local P=g.mainData.userdata.currentConfig
["arm_gold_number"]if c==P[1]then d=0 end local Q=c*(P[2])+d for R=1,Q do local S=e["gold_attr"][R]local T=g.databaseManager.
armGoldUpReader:getRowById(S)local U=T["attr"]or{}for V,W in pairs(U)do a:_addValue(W[1],W[2],f)end local X=T["attrs_all"]or{
}for Y,Z in pairs(X)do a:_addValue(Z[1],Z[2],f)end end end local aa={}for ab,ac in pairs(f)do f[ab]=math.floor(ac)local ad={}
ad[1]=ab ad[2]=math.floor(ac)table.insert(aa,ad)end local ae=function(a,b)return a[1]<=b[1]end table.sort(aa,ae)return aa,f
end _B(_M,"_addValue",2891)end)_R("game/modules/armGold/AwakeGoldPanel",function(...)module(...,_SM"armGold.ArmGoldPanel",_PS
)arm=nil function getJsonName(a)return"UI_jewel_gold_main"end _B(_M,"getGoldRankMax",2846,"getGoldUpReader",272,
"getEffectPos",542)function updateCondition(a)if(a.arm:isGoldMax())then a._lb_gold_condition:setText(lang("translate_1797"))a
._btn_gold:setVisible(false)else local b=g.mainData.userdata.currentConfig["jewel_gold_limit"]if(a.arm.dbItem.quality>=g.
itemQualityConst.ITEN_QUALITY_RED and a.arm.star_level>=b[2]and a.arm.progress_level>=b[3])then a.can_up_gold=true a.
_btn_gold:setVisible(true)a._lb_gold_condition:setText("")else local c=string.format(lang("translate_1798"),b[3])a.
_lb_gold_condition:setText(c)a._btn_gold:setVisible(false)end end end _B(_M,"updateJiBan",7532,"onPanelAttr",6652)function
onButtonToGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function()a:updateValue(
)a:updateArmBg()if a.arm:isGoldMax()then a._btn_gold:setVisible(false)a._lb_name:setText(a.arm["dbItem"]["name"])local b=
ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)local c=g.qualityColourConst.
getQualityNameById(a.arm.dbItem.quality)a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))a._lb_quality:
setText(string.format(lang("arm_19"),c))a._lb_quality:setColor(b)end end local c=nil if(a.is_level_up)then c=function()a.
select_level=a.arm["gold_level"]+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm["gold_level"]+1 a:
playUpRankEffect(function()a:showUpGoldOkPanel()b()end)end end if a._proxy:sendAwakeToGold(a.arm,c)then a:setCanOperate(false
)end end function _sendQuickGoldRpc(a,b)return a._proxy:sendAwakeToGold(a.arm,b)end _B(_M,"getName",352)end)_R("game/modules/armGold/PetGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmGoldAttrItemAttr=_RM"armGold.component.ArmGoldAttrItemAttr"
PetGoldItemSkill=_RM"armGold.component.PetGoldItemSkill"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=
_RC"ArmConst"_B(_M,"ctor",3757)function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_gold_check")a:addWidget(a.panel)a.
listView=a.panel:getUIByName("ListView_tupodesc")local b=a.panel:getUIByName("Label_title")local c=a.args.arm local d=lang(
"ui_226")b:setText(lang("translate_2090"))local e=ArmGoldAttrItemAttr:new()e:setData(a.args)a.listView:pushBackCustomItem(e)
if a.args["gold_gift"]and a.args["gold_gift"][2]then local f=ArmGoldAttrItemGift:new()f:setData({a.args["gold_gift"]})a.
listView:pushBackCustomItem(f)end if a.args["gold_union"]then local h=ArmJiBanPanel:new()h:setData(a.args["gold_union"],d)a.
listView:pushBackCustomItem(h)end if a.args["gold_skill"]then local i=PetGoldItemSkill:new()i:setData({a.args["gold_skill"]},
{0})a.listView:pushBackCustomItem(i)end end function getName(a)return g.panelNameConst.petGoldAttrPanel end end)_R(
"game/modules/armGold/PetGoldPanel",function(...)module(...,_SM"armGold.ArmGoldPanel",_PS)arm=nil function getJsonName(a)
return"UI_pet_gold_main"end _B(_M,"getGoldRankMax",2745,"loadRes",3671,"removeRes",3674,"getStoneEffectName",99,
"getGoldUpReader",274,"getEffectPos",542,"updateCondition",8071,"updateValue",7524,"updateMaterials",8303,"updateJieItem",
7956,"playUpRankEffect",4216,"updateAttrValue",8271,"updateJiBan",2,"onPanelAttr",7402,"showUpGoldOkPanel",7317,
"onButtonToGold",8101,"getName",457)function updateGift(a)local b=g.mainData.userdata.currentConfig.pet_gold_number if a.arm:
isGoldMax()then a.panel_gold_gift:setVisible(false)else if a.arm.gold_rank==b[1]-1 then a.giftUnlockImg:loadTexture(g.
resPathConst.PublicSource.."word/".."public_word_jinengjiesuo.png")local c=a.arm.dbItem.gold_skill local d=g.databaseManager.
skillPetReader:getRowById(c)a.panel_gold_gift:setVisible(true)a.label_gift_name:setText(string.format(lang"translate_1774",d.
name,b[1]))a.label_gift_des:setText(d.des)else local e,f=a.arm:getNextGoldGift()if e then local h=g.databaseManager.
herogiftReader:getRowById(e)a.panel_gold_gift:setVisible(true)a.label_gift_name:setText(string.format(lang"translate_1774",h.
name,f))a.label_gift_des:setText(h.des)else a.panel_gold_gift:setVisible(false)end end end end function _sendQuickGoldRpc(a,b)return a._proxy:sendToGoldPet(a.arm,b)end _B(_M,"updateDes",7888)end)_R(
"game/modules/armGold/SpiritGoldPanel",function(...)module(...,_SU"BasePanel",_PS)BaseItemSlot=_RU"slot.BaseItemSlot"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"SpiritProxy=_RM"heroSpirit.SpiritProxy"UIEffectUtil=_RU"UIEffectUtil"
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"SpiritUtil=_RM"heroSpirit.SpiritUtil"_B(_M,"ctor",6260,"clear",1679)function
loadRes(a)g.assetManager:loadRes("common/shengjinTX_bg_down")g.assetManager:loadRes("common/shengjinTX_bg_up")end function
removeRes(a)g.assetManager:removeRes("common/shengjinTX_bg_down")g.assetManager:removeRes("common/shengjinTX_bg_up")end _B(_M
,"regNote",1428,"removeNote",841)function initLayout(a)a.panel=g.baseJsonUI:new("UI_spirit_gold")a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.panel)a.panel_arm1=a.panel:getUIByName(
"Panel_arm1")a.panel_arm2=a.panel:getUIByName("Panel_arm2")a.label_name1=a.panel:getUIByName("Label_name1")a.label_name2=a.
panel:getUIByName("Label_name2")a.label_zizhi1=a.panel:getUIByName("Label_zizhi1")a.label_zizhi2=a.panel:getUIByName(
"Label_zizhi2")a.panel_icon1=a.panel:getUIByName("Panel_icon1")a.panel_icon2=a.panel:getUIByName("Panel_icon2")a.panel_icon3=
a.panel:getUIByName("Panel_icon3")a.panel_icon4=a.panel:getUIByName("Panel_icon4")a.label_icon1_name=a.panel:getUIByName(
"Label_icon1_name")a.label_icon2_name=a.panel:getUIByName("Label_icon2_name")a.label_icon3_name=a.panel:getUIByName(
"Label_icon3_name")a.label_icon4_name=a.panel:getUIByName("Label_icon4_name")a.label_icon1_num=a.panel:getUIByName(
"Label_icon1_num")a.label_icon2_num=a.panel:getUIByName("Label_icon2_num")a.label_icon3_num=a.panel:getUIByName(
"Label_icon3_num")a.label_icon4_num=a.panel:getUIByName("Label_icon4_num")a.label_lv=a.panel:getUIByName("Label_lv")a.
label_lvAfter2=a.panel:getUIByName("Label_lvAfter2")a.label_name_lv=a.panel:getUIByName("Label_name_lv")a.label_name_lvAfter=
a.panel:getUIByName("Label_name_lvAfter")a.image_level1=a.panel:getUIByName("Image_level1")a.image_level2=a.panel:
getUIByName("Image_level2")a.image_level3=a.panel:getUIByName("Image_level3")a.label_name_attr1=a.panel:getUIByName(
"Label_name_attr1")a.label_attr_num1=a.panel:getUIByName("Label_attr_num1")a.label_name_attr2=a.panel:getUIByName(
"Label_name_attr2")a.label_attr_num2=a.panel:getUIByName("Label_attr_num2")a.label_name_attr3=a.panel:getUIByName(
"Label_name_attr3")a.label_attr_num3=a.panel:getUIByName("Label_attr_num3")a.label_name_attr4=a.panel:getUIByName(
"Label_name_attr4")a.label_attr_num4=a.panel:getUIByName("Label_attr_num4")a.label_name_attrAfter1=a.panel:getUIByName(
"Label_name_attrAfter1")a.label_attrAfter_num1=a.panel:getUIByName("Label_attrAfter_num1")a.label_name_attrAfter2=a.panel:
getUIByName("Label_name_attrAfter2")a.label_attrAfter_num2=a.panel:getUIByName("Label_attrAfter_num2")a.label_name_attrAfter3
=a.panel:getUIByName("Label_name_attrAfter3")a.label_attrAfter_num3=a.panel:getUIByName("Label_attrAfter_num3")a.
label_name_attrAfter4=a.panel:getUIByName("Label_name_attrAfter4")a.label_attrAfter_num4=a.panel:getUIByName(
"Label_attrAfter_num4")a.label_cost_num=a.panel:getUIByName("Label_cost_num")a.panel_cost=a.panel:getUIByName("Panel_cost")a.
button_toRed=a.panel:getUIByName("Button_toRed")a.button_toRed:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.image_yulan=a.
panel:getUIByName("Image_yulan")a.image_title=a.panel:getUIByName("Image_title")a.imageGiftTitle1=a.panel:getUIByName(
"Image_37")a.labelGiftName1=a.panel:getUIByName("Label_38")a.labelGiftDes1=a.panel:getUIByName("Label_38_0")a.imageGiftTitle2
=a.panel:getUIByName("Image_37_0")a.labelGiftName2=a.panel:getUIByName("Label_38_1")a.labelGiftDes2=a.panel:getUIByName(
"Label_38_0_1")a.slot1=BaseItemSlot:new()a.slot1:regUi(a.panel_icon1)a.slot2=BaseItemSlot:new()a.slot2:regUi(a.panel_icon2)a.
slot3=BaseItemSlot:new()a.slot3:regUi(a.panel_icon3)a.slot4=BaseItemSlot:new()a.slot4:regUi(a.panel_icon4)a.panel:
getUIByName("Image_zizhi1"):setVisible(false)a.panel:getUIByName("Image_zizhi2"):setVisible(false)a.label_name_attr4:
setVisible(false)a.label_attr_num4:setVisible(false)a.label_name_attrAfter4:setVisible(false)a.label_attrAfter_num4:
setVisible(false)end function initData(a)a.id_before=a.arm["dbItem"]["id"]local b=a.arm["dbItem"]["id"]if a.arm.gold_rank==g.
mainData.userdata.currentConfig["spirit_gold_num"]-1 then b=a.arm["dbItem"]["after_gold"]end a:addArmBg(a.arm["dbItem"]["id"]
,b)a:addArmature(a.arm["dbItem"]["id"],b)a:addMaterial()a.label_name1:setText(a.arm["dbItem"]["name"])a.label_name1:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))local c=SpiritUtil.calculateAttr(a.arm["dbItem"],a.arm.
reinforce_level,a.arm.progress_level,a.arm.gold_rank)a.beforeAttr=c for d=1,4 do if c[d]then a["label_name_attr"..d]:setText(
g.databaseManager.affixReader:getRowById(c[d][1])["display_name"]..":")a["label_attr_num"..d]:setText(c[d][2])else a[
"label_name_attr"..d]:setVisible(false)a["label_attr_num"..d]:setVisible(false)end end for e=1,g.mainData.userdata.
currentConfig["spirit_gold_num"]do a["image_level"..e]:setVisible(a.arm.gold_rank>=e)end local f=g.itemFactory:getRecord(b)a.
label_name2:setText(f["name"])a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.quality)))if a.arm.
gold_rank>=g.mainData.userdata.currentConfig["spirit_gold_num"]then for h=1,4 do a["label_name_attrAfter"..h]:setVisible(
false)a["label_attrAfter_num"..h]:setVisible(false)end a.imageGiftTitle1:setVisible(true)a.labelGiftName1:setVisible(true)a.
labelGiftDes1:setVisible(true)a.imageGiftTitle2:setVisible(false)a.labelGiftName2:setVisible(false)a.labelGiftDes2:
setVisible(false)a:setGift(a.labelGiftName1,a.labelGiftDes1,a.arm.dbItem.gold_gift)a.label_lv:setText(a.arm["reinforce_level"
])a.label_lvAfter2:setText("")a.label_name_lvAfter:setText(lang("translate_3094"))a.label_name_lvAfter:setAnchorPoint(ccp(0.5
,0.5))return else a.imageGiftTitle1:setVisible(false)a.labelGiftName1:setVisible(false)a.labelGiftDes1:setVisible(false)end a
.label_zizhi1:setText(a.arm.dbItem["quality"])a.label_zizhi2:setText(f["quality"])a.label_lv:setText(a.arm["reinforce_level"]
)a.label_lvAfter2:setText(a.arm["reinforce_level"])local i if a.arm.gold_rank+1>=g.mainData.userdata.currentConfig[
"spirit_gold_num"]then a.imageGiftTitle2:setVisible(true)a.labelGiftName2:setVisible(true)a.labelGiftDes2:setVisible(true)a:
setGift(a.labelGiftName2,a.labelGiftDes2,a.arm.dbItem.gold_gift)i=SpiritUtil.calculateAttr(g.itemFactory:getRecord(a.arm[
"dbItem"]["after_gold"]),a.arm.reinforce_level,a.arm.progress_level,g.mainData.userdata.currentConfig["spirit_gold_num"])else
a.imageGiftTitle2:setVisible(false)a.labelGiftName2:setVisible(false)a.labelGiftDes2:setVisible(false)i=SpiritUtil.
calculateAttr(g.itemFactory:getRecord(a.arm["dbItem"]["id"]),a.arm.reinforce_level,a.arm.progress_level,a.arm.gold_rank+1)end
a.afterAttr=i for j=1,4 do if i[j]then a["label_name_attrAfter"..j]:setText(g.databaseManager.affixReader:getRowById(i[j][1])
["display_name"]..":")a["label_attrAfter_num"..j]:setText(i[j][2])else a["label_name_attrAfter"..j]:setVisible(false)a[
"label_attrAfter_num"..j]:setVisible(false)end end end function createEventTable(a)local b={}b["Button_toRed"]=function()a:
onButtonToGold()end b["Button_exit"]=function()a:onButtonExit()end b["Panel_touch"]=function()a:onPanelTouch()end b[
"Panel_icon1"]=function()a:onPanelIcon(1)end b["Panel_icon2"]=function()a:onPanelIcon(2)end b["Panel_icon3"]=function()a:
onPanelIcon(3)end b["Panel_icon4"]=function()a:onPanelIcon(4)end return b end _B(_M,"createTabSound",5221)function
onPanelIcon(a,b)local c=SpiritUtil.calculateCostByGoldRank(a.arm.gold_rank+1,a.arm["dbItem"])local d=c[b]if(d)then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})end end function onPanelTouch(a)g.moduleManager.
open(g.panelNameConst.spiritPopPanel,{tid=a.arm["dbItem"]["after_gold"]or a.arm["dbItem"]["id"]})end _B(_M,"addArmBg",6736)
function addArmature(a,b,c)UIEffectUtil:playArmature("shengjinTX_bg_down",nil,ccp(0,0),0,a.panel:getUIByName("Panel_effect"))
UIEffectUtil:playArmature("shengjinTX_bg_up",nil,ccp(0,0),0,a.panel:getUIByName("Panel_effect"))end _B(_M,"setGift",4416)
function addMaterial(a)local b=SpiritUtil.calculateCostByGoldRank(a.arm.gold_rank+1,a.arm["dbItem"])for c=1,4 do local d=b[c]
if d then a["panel_icon"..c]:setVisible(true)local e=g.itemFactory:getRecord(d[1])a["slot"..c]:addContent(d[1])local f local
h=g.itemFactory:getItemTypeByTid(d[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a.proxy:getSpiritMaterialNum(d[1],a.arm,true
)else f=g.mainData.bagData:getNumByTempId(d[1])end a[string.format("label_icon%s_name",c)]:setText(e["name"])a[string.format(
"label_icon%s_num",c)]:setText(string.format("%s/%s",f,d[2]))local i=f<d[2]if(i)then a[string.format("label_icon%s_num",c)]:
setColor(ccc3(0xdc,0x37,0x37))else a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xff,0xf8,0xd0))end else a[
"panel_icon"..c]:setVisible(false)end end if a.arm.gold_rank>=g.mainData.userdata.currentConfig["spirit_gold_num"]then a.
button_toRed:setVisible(false)a.label_cost_num:setVisible(false)return end a.label_cost_num:setText(a.arm["dbItem"][
"gold_cost_coin"])local j=g.mainData.userdata.copper<a.arm["dbItem"]["gold_cost_coin"]if(j)then a.label_cost_num:setColor(
ccc3(0xdc,0x37,0x37))else a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))end end _B(_M,"onButtonExit",143)function
onButtonToGold(a)local b=function()local b if a.arm.dbItem.quality==7 then b=a.arm.dbItem.gold_gift end g.moduleManager.open(
g.panelNameConst.spiritToRedOkPanel,{arm=a.arm,id_before=a.id_before,attrs={before=a.beforeAttr,after=a.afterAttr},gift=b,
callback=function(...)end})a:initData()end a.proxy:sendToGold(a.arm,b)end function getName(a)return g.panelNameConst.
spiritGoldPanel end end)_R("game/modules/armGold/TreasureGoldPanel",function(...)module(...,_SM"armGold.ArmGoldPanel",_PS)arm
=nil function getJsonName(a)return"UI_treasure_gold_main"end _B(_M,"getGoldRankMax",2849,"getGoldUpReader",276,"getEffectPos"
,542)function updateCondition(a)if(a.arm:isGoldMax())then a._lb_gold_condition:setText(lang("translate_1797"))a._btn_gold:
setVisible(false)else local b=g.mainData.userdata.currentConfig["treasure_gold_limit"]if(a.arm.dbItem.quality>=g.
itemQualityConst.ITEN_QUALITY_RED and a.arm.star_level>=b[2]and a.arm.progress_level>=b[3]and a.arm.reinforce_level>=b[4])
then a.can_up_gold=true a._btn_gold:setVisible(true)a._lb_gold_condition:setText("")else local c=lang("translate_1869")if b[4
]>0 then c=string.format(lang("translate_1870"),c,b[4])end if b[3]>0 then c=string.format(lang("translate_1871"),c,b[3])end
if b[2]>0 then c=string.format(lang("translate_1872"),c,b[2])end c=string.format(lang("translate_1873"),c)a.
_lb_gold_condition:setText(c)a._btn_gold:setVisible(false)end end end function updateJiBan(a)if a.arm:isGoldMax()then a.
panel_gold_jiban:setVisible(false)return end a.panel_gold_jiban:setVisible(false)local b,c=a.arm:getNextGoldGift()if b then
return end local d=g.mainData.userdata.currentConfig["jewel_gold_number"]if a.arm.gold_rank==(d[1]-1)and a.select_level==(d[2
])then local e=a.arm["dbItem"]["gold_id"]local f=g.itemFactory:getRecord(e)local h=f["union_hero"]a.panel_gold_jiban:
setVisible(true)local i=ArmJiBanCell:new()i:setData(h[1][1],h[1][2])a.panel_gold_jiban:addChild(i)if i.itemIcon then i.
itemIcon:removeFromParentAndCleanup(true)i.itemIcon=nil i.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a.
arm["dbItem"]["id"],1,g.priceTypeConst.TYPE_4,false)i.img_icon:addChild(i.itemIcon)end if i.lb_name then i.lb_name:setText(a.
arm["dbItem"]["name"])end end end _B(_M,"onPanelAttr",7341)function onButtonToGold(a)a.attrMap_before_temp=a.attrMap_before a
.attrMap_after_temp=a.attrMap_after local b=function()a:updateValue()a:updateArmBg()if a.arm:isGoldMax()then a._btn_gold:
setVisible(false)a._lb_name:setText(a.arm["dbItem"]["name"])local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.
dbItem.quality))a._lb_name:setColor(b)local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)a._lb_class:
setText(string.format("%s",a.arm["dbItem"]["item_class"]))a._lb_quality:setText(string.format(lang("arm_19"),c))a._lb_quality
:setColor(b)end end local c=nil if(a.is_level_up)then c=function()a.select_level=a.arm["gold_level"]+1 a:playUpLevelEffect(b)
end else c=function()a.select_level=a.arm["gold_level"]+1 a:playUpRankEffect(function()a:showUpGoldOkPanel()b()end)end end if
a._proxy:sendToGoldTreasure(a.arm,c)then a:setCanOperate(false)end end function _sendQuickGoldRpc(a,b)return a._proxy:sendToGoldTreasure(a.arm,b)end _B(_M,"getName",493)end)_R(
"game/modules/armGold/component/ArmGoldAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)ArmGoldUtil=_RM
"armGold.ArmGoldUtil"_B(_M,"ctor",152,"initLayout",3895)function setData(a,b)local c=a.panel:getSize()a.data=b a.panel:
getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))a.panel:getUIByName(
"Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))local d,e=ArmGoldUtil:getAttr(b.arm,b["rank"]-1,
0)local f=ArmGoldUtil:getAttr(b.arm,b["rank"],0)for h=1,4 do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)
local k=a.panel:getUIByName("Label_attr_name"..h)local l=a.panel:getUIByName("Label_attr_before"..h)local m=a.panel:
getUIByName("Label_attr_after"..h)if i then local n=i[1]local o=i[2]local p=g.databaseManager.affixReader:getName(n)k:
setText(p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)else k:setText("")l:setText("")m:setText("")j:setVisible(false)end
end end _B(_M,"createInstance",239)end)_R("game/modules/armGold/component/ArmGoldAttrItemGift",function(...)module(...,_SU
"BaseUI",_PS)_B(_M,"ctor",152,"initLayout",4913)function setData(a,b,c)local d=0 local e=150 c=c or 0 local f=nil local h=nil
for i=#b,1,-1 do local j=b[i]local k,l=j[1],j[2]if c>=k then f=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))h="42cd46"
else f=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))h="bebebe"end local m=g.databaseManager.herogiftReader:getRowById(
l)local n=a:_creatLabelName(f,m["name"])a._container:addChild(n)local o=m.des or lang("heroFormation_2")local p if c>=k then
p=string.format("<tp=1,c=%s,fs=22,>%s@|",h,o)else p=string.format(lang("translate_2152"),k,h,o)end local q=a:_creatLabelDes(p
)a._container:addChild(q)d=d+q:getTextHeight()+7 n:setPosition(ccp(35,d))q:setPosition(ccp(e,d))end d=d+3 a.titlePanel:
setPositionY(d)local r=10 a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+r))end _B(_M,
"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239)end)_R("game/modules/armGold/component/PetGoldItemSkill",
function(...)module(...,_SU"BaseUI",_PS)PetGoldItemSkillItem=_RM"armGold.component.PetGoldItemSkillItem"_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_gold_skill")a:addChild(a.panel)a:setSize(a.panel:getSize())a.
titlePanel=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239,
"setData",1265)function addSkillItem(a,b,c)a._container:removeAllChildrenWithCleanup(true)local d=#b local e=0 for f=d,1,-1
do local g=b[f]local h=PetGoldItemSkillItem:new()local i=0 if(c)then i=c[f]end h:setSkillId(g,i)h:setPosition(ccp(0,e+100))e=
e+240 a._container:addChild(h)end a.titlePanel:setPositionY(e)local j=10 a:setSize(CCSize(a.panel:getSize().width,e+a.
titlePanel:getSize().height+j))end _B(_M,"update",2)end)_R("game/modules/armGold/component/PetGoldItemSkillItem",function(...
)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_petDetail_skillItem")a:
addChild(a.panel)a:setSize(a.panel:getSize())a.label_name=a.panel:getUIByName("Label_name")a.label_name2=a.panel:getUIByName(
"Label_name2")a.label_des=a.panel:getUIByName("Label_des")a.panel_attr=a.panel:getUIByName("Panel_attr")a.image_skill=a.panel
:getUIByName("Image_skill")for b=1,4 do a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["label_attr"..b]:setText(" "
)end end _B(_M,"creatStarLayer",7170,"setSkillId",8330,"getSkillValue",4143,"getSkillDes",6262,"getSkillNextLevelRequire",
3846,"createInstance",239)end)_R("game/modules/armGold/component/SpiritGoldAttrItem",function(...)module(...,_SU"BaseUI",_PS
)_B(_M,"ctor",152,"initLayout",4913)function setData(a,b,c)local d=0 local e=30 local f=g.mainData.userdata.currentConfig[
"spirit_gold_num"]local h=nil local i=nil local j=b.dbItem local k={}for l=1,f do local m=function(a)return g.databaseManager
.affixReader:getRowById(a)["display_name"]end if j["gold_add"..l]and j["gold_per_add"..l]then local n=""for o=1,#j["gold_add"
..l]do n=n..string.format("%s+%s，%s+%s%%。",m(j["gold_add"..l][o][1]),j["gold_add"..l][o][2],m(j["gold_per_add"..l][o][1])
,j["gold_per_add"..l][o][2]/100)end table.insert(k,{l,n})end end table.insert(k,{f,lang("translate_2550")..g.databaseManager.
herogiftReader:getRowById(j.gold_gift).des})for p=c or f,1,-1 do local q=k[p]local r,s=q[1],q[2]if c and c>=r then h=ccc3(g.
colorConst.getRGB(g.colorConst.color_42cd46))i="42cd46"else h=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))i="bebebe"
end local t if c and c>=r then t=string.format("<tp=1,c=%s,fs=22,>%s@|",i,s)else t=string.format(lang("translate_2152"),r,i,s
)end if c==nil or c>=r then local u=a:_creatLabelDes(t)a._container:addChild(u)d=d+u:getTextHeight()+7 u:setPosition(ccp(e,d)
)end end d=d+3 a.titlePanel:setPositionY(d)local v=10 a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().
height+v))end _B(_M,"_creatLabelName",4894,"_creatLabelDes",6130,"createInstance",239)end)
