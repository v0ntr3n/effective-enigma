local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/armGold/ArmGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmGoldAttrItemGift=_RT"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RT"armGold.component.PetGoldItemSkill"
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
_B(_M,"dispose",3912,"ctor",3758)
_BT(_M,"initLayout",8386)
_B(_M,"addArmIcon",6213)
function initArmAttr(a,b)
local c=g.itemFactory_TM:getRecord(b)
local d=ArmFragmentDetailCell:new()
d:setData(c["base_ids"])
a.listView:pushBackCustomItem(d)
local e=ArmFragmentDetailCell:new()
e:setData(c["grow_ids"],lang("zyl_bag_33"))
a.listView:pushBackCustomItem(e)
if c.suit_id then
local f=c["suit_id"]
local h=g.databaseManager.suitReader:getRowById(f)
local i=ArmDetailSuitCell:new()
local j,k=a:getSuitAttr(b)
i:setData(j,h.suit_items,k,4)
a.listView:pushBackCustomItem(i)
end
if#c.strength_gift>0 then
local l=TreasureGiftPanel:new()
local m=c.strength_gift[#c.strength_gift][1]
l:setData(c.strength_gift,lang("zyl_bag_34"),m,lang("zyl_bag_40"))
a.listView:pushBackCustomItem(l)
end
if#c.advanced_gift>0 then
local n=TreasureGiftPanel:new()
local o=c.advanced_gift[#c.advanced_gift][1]
n:setData(c.advanced_gift,lang("zyl_bag_35"),o,lang("zyl_bag_38"))
a.listView:pushBackCustomItem(n)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local p=c.star_gift[#c.star_gift][1]
local q=ArmStarGiftCell:new()
q:setData(c,p)
a.listView:pushBackCustomItem(q)
end
local r=c.gold_gift
if(r and#r>0)then
local s=r[#r][1]
local t=ArmGoldAttrItemGift:new()
t:setData(r,s)
a.listView:pushBackCustomItem(t)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local u=ArmStarMasterCell:new()
u:setData(nil,5)
a.listView:pushBackCustomItem(u)
end
local v=ArmDetailInfoCell:new()
v:setData(c.des or"")
a.listView:pushBackCustomItem(v)
end
_BT(_M,"getSuitAttr",7222)
_BT(_M,"getName",342) end)
_R("game/game_TM/modules_TM/armGold/ArmGoldOkPanel",function(...) module(...,seeall"game.game_TM.modules_TM.armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RT"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",5326)
function updateValue(a)a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else local k=a.arm:getGoldGift()if k then a.haveGift=true local l=g.databaseManager.herogiftReader:getRowById(k)a.label_unlock:setText(l.name)a.label_des:setText" "a.des=l.des else a.haveGift=false a.panel_gift:setVisible(false)end end local m=a.arm.gold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local n=lang"translate_1777"a.labelName1:setText(string.format(n,a.rank_before or(m-1)))a.labelName2:setText(string.format(n,m))a.attr_add={}for o=1,4 do local p=a[string.format("label_attrName%s",o)]local q=a[string.format("label_attrBefore%s",o)]local r=a[string.format("label_attrAfter%s",o)]local s=a[string.format("label_num%s",o)]local t=a[string.format("image_point%s",o)]local u=a[string.format("image_add%s",o)]local v=a.attr_after[o]if v then local w=v[1]local x=g.databaseManager.affixReader:getName(w)local y=a.attr_before[w]or 0 local z=v[2]p:setText(x)q:setText(y)r:setText(z)s:setText(0)a.attr_add[o]=z-y t:setVisible(true)u:setVisible(true)else p:setText""q:setText""r:setText""s:setText""t:setVisible(false)u:setVisible(false)end end end
_B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938)
_BT(_M,"getName",343)
_B(_M,"close",2271) end)
_R("game/game_TM/modules_TM/armGold/ArmGoldPanel",function(...) module(...,_SM"armGold.ArmGoldPanel",_PS)
_M=getfenv(1)
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmGoldProxy=_RT"armGold.ArmGoldProxy"
HeroGoldJieItem=_RT"heroGold.HeroGoldJieItem"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
ArmGoldUtil=_RT"armGold.ArmGoldUtil"
function initLayout(a)
a._panel=g.baseJsonUI:new(a:getJsonName())
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a.panel_arm=a._panel:getUIByName("Panel_jewel")
a._lb_quality=a._panel:getUIByName("Label_rank")
a._lb_class=a._panel:getUIByName("Label_pinji")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_owner=a._panel:getUIByName("Label_equip")
g.util.addLabelStroke(a._lb_quality)
g.util.addLabelStroke(a._lb_class)
g.util.addLabelStroke(a._lb_owner)
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._panel:getUIByName("Label_pinji_title"))
a._btn_auto=a._panel:getUIByName("Button_auto")
a._btn_auto:setVisible(true)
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
a.image_five=a._panel:getUIByName("Image_gold_five")
for b=1,4 do
a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)
a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)
a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)
end
local c,d=a:getGoldRankMax()
a.panel_jie=a._panel:getUIByName("Panel_gold")
for e=1,d do
a["panel_up_jie"..e]=a._panel:getUIByName("Panel_gold"..e)
end
for f=1,c do
a["image_rank"..f]=a._panel:getUIByName("Image_stone"..f)
a["panel_rank"..f]=a._panel:getUIByName("Panel_effect"..f)
end
a._star=ArmRedStarView:new()
a._star:regUI(a._panel:getUIByName("Panel_star"),260)
local h=a:getEffectPos()
for i=1,a.arm["gold_rank"]do
local j=a["panel_rank"..i]
local k,l=a:getStoneEffectName()
UIEffectUtil:playArmature(k,l,h,1,j)
end
UIEffectUtil:playArmature("UI_renwushengjinTX_changjing",nil,ccp(0,0),1,a._panel:getUIByName("Panel_efect_bg"))
local m=g.spineSpriteManager:getEffectSprite("shengjin_fushi","shengjin_fushi",1)
m:setAnchorPoint(ccp(0.5,0.5))
m:playAnimation("FUSHI",true)
a._panel:getUIByName("Panel_spine"):addChild(m)
a._spine_bg=m
a:initJieItem()
a:initSlot()
a:addArmBg()
end
function updateCondition(a)
if(a.arm:isGoldMax())then
a._lb_gold_condition:setText(lang("translate_1797"))
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["arm_gold_limit"]
if(a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED and a.arm.reinforce_level>=b[2]
and a.arm.progress_level>=b[3]and a.arm.star_rank>=b[4])then
a.can_up_gold=true
a._btn_gold:setVisible(true)
a._btn_auto:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=lang("translate_2050")
if b[2]>0 then
c=string.format(lang("translate_1870"),c,b[2])
end
if b[3]>0 then
c=string.format(lang("translate_1871"),c,b[3])
end
if b[4]>0 then
c=string.format(lang("translate_1872"),c,b[4])
end
c=string.format(lang("translate_1873"),c)
a._lb_gold_condition:setText(c)
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
function updateMaterials(a)
if(a.arm:isGoldMax())then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b=a.arm["dbItem"]["gold_cost"]
local c,d=a:getGoldRankMax()
local e=a.arm.gold_rank*d+a.select_level
if b and b[e]then
local f=a.arm["dbItem"]["gold_cost_num"]
local h=1
for i,j in ipairs(b[e])do
local k=f[e][i]
if k>0 then
a["panel_item"..h]:setVisible(true)
a["slot_item"..h]:addContent(j)
local l=g.mainData_TM.bagData:getNumByTempId(j)
local m=ccc3(0xce,0xba,0xad)
if(l<k)then
m=ccc3(0xdc,0x37,0x37)
end
a["label_num"..h]:setText(string.format("%s/%s",l,k))
a["label_num"..h]:setColor(m)
a["panel_item"..h]:setVisible(true)
h=h+1
end
end
for n=h,2 do
a["panel_item"..n]:setVisible(false)
end
else
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
end
local o=a.arm["dbItem"]["gold_cost_coin_num"]
if o and o>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(o)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
if a.can_up_gold then
if a.select_level>a.arm["gold_level"]+1 then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
else
a._btn_gold:setVisible(true)
a._btn_auto:setVisible(true)
end
end
end
function showUpGoldOkPanelQuick(a,b)
local c={}
c["arm"]=a.arm
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=ArmGoldUtil:getAttr(a.arm,a.arm.gold_rank,a.arm.gold_level)
c["id_before"]=a.arm["dbItem"]["before_gold"]or a.arm["dbItem"]["id"]
c["rank_before"]=b
c["callback"]=function()
if not a.arm:isGoldMax()then
a:setCanOperate(true)
end
end
g.moduleManager.open(g.panelNameConst_TM.armGoldOkPanel,c)
end
function onButtonToGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
a._lb_quality:setText(string.format(lang("arm_19"),c))
a._lb_quality:setColor(b)
end
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.arm["gold_level"]+1
a:playUpRankEffect(function()
a:showUpGoldOkPanel()
b()
end)
end
end
if a._proxy:sendArmToGold(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.gold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
a._lb_quality:setText(string.format(lang("arm_19"),c))
a._lb_quality:setColor(b)
end
end
local c=function()
if a.arm.gold_level~=0 then
a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["gold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",a:getEffectPos(),1,d)
end
else
a.select_level=a.arm["gold_level"]+1
for e=a.rank_before+1,a.arm["gold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",a:getEffectPos(),1,f)
end
a:playUpRankEffect(function()
a:showUpGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendArmToGoldQuick(a.arm,c)then
a:setCanOperate(false)
end
end
function createEventTable(a)
local b={}
b["Button_achievement_finish"]=function()a:onButtonToGold()end
b["Button_auto"]=function()a:onButtonToGoldQuick()end
b["Button_back"]=function()a:onButtonExit()end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelIcon(1)end
b["Panel_item2"]=function()a:onPanelIcon(2)end
local c,d=a:getGoldRankMax()
for e=1,c do
b["Panel_effect"..e]=function()a:onPanelAttr(e)end
end
for f=1,d do
b["Panel_touch"..f]=function()a:onPanelLevel(f)end
end
return b
end
function createTabSound(a)
local b={}
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
local c,d=a:getGoldRankMax()
for e=1,c do
b["Panel_effect"..e]=g.soundConst.SOUND_CHAT_SEND_BTN
end
for f=1,d do
b["Panel_touch"..f]=g.soundConst.SOUND_CHAT_SEND_BTN
end
return b
end end)
_R("game/game_TM/modules_TM/armGold/ArmGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951) _BT(_M,"ctor",4935)
_BT(_M,"isArmCanToGold",8369)
_B(_M,"sendArmToGold",5579)
function sendArmToGoldQuick(a,b,c)
if(a:isArmCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToGoldArm",function(d,e)
a:onToGoldQuick(d,e,b,c)
end,{b.id})
return true
end
_BT(_M,"isTreasureCanToGold",8368)
_B(_M,"sendToGoldTreasure",5583)
function sendToGoldTreasureQuick(a,b,c)
if(a:isTreasureCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToGoldTreasure",function(d,e)
a:onToGoldQuick(d,e,b,c)
end,{b.id})
return true
end
_BT(_M,"isPetCanToGold",8326)
_B(_M,"sendToGoldPet",5581)
function sendToGoldPetQuick(a,b,c)a:onToGold(ret,args,b,c)return true end
_BT(_M,"isAwakeCanToGold",8334)
function sendAwakeToGold(a,b,c)
if(a:isAwakeCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toGoldAwake",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToGoldQuick(a,b,c)
if(a:isAwakeCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToGoldAwake",function(d,e)
a:onToGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function onToGoldQuick(a,b,c,d,e)
if(b)then
if(ArmConst.isArm(d.type))then
local f=d.gold_level_attr_index
d:goldLevelUpQuick(b.arm_gold_rank,b.arm_gold_level)
local h=d.gold_level_attr_index
local i=d["dbItem"]["gold_cost_coin_num"]
local j=h-f
g.mainData_TM.userdata:delCopper(i*j)
elseif(ArmConst.isAwake(d.type))then
local k=d.gold_level_attr_index
d:goldLevelUpQuick(b.awake_gold_rank,b.awake_gold_level)
local l=d.gold_level_attr_index
local m=d["dbItem"]["gold_cost_coin_num"]
local n=l-k
g.mainData_TM.userdata:delCopper(m*n)
elseif(ArmConst.isTreasure(d.type))then
local o=d.gold_level_attr_index
d:goldLevelUpQuick(b.treasure_gold_rank,b.treasure_gold_level)
local p=d.gold_level_attr_index
local q=d["dbItem"]["gold_cost_coin_num"]
local r=p-o
g.mainData_TM.userdata:delCopper(q*r)
elseif(ArmConst.isPet(d.type))then
local s=d.gold_level_attr_index
d:goldLevelUpQuick(b.pet_gold_rank,b.pet_gold_level)
local t=d.gold_level_attr_index
local u=d["dbItem"]["gold_cost_coin_num"]
local v=t-s
g.mainData_TM.userdata:delCopper(u*v)
end
if(d:isGoldMax())then
if d.formationPos then
local w=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=w,["gap"]=-50})
end
sendNotification(g.noteConst_TM.ARM_TO_GOLD_OK,d)
d:initSuit()
end
if(e)then
e()
end
end
end
_BT(_M,"onToGold",8084) end)
_R("game/game_TM/modules_TM/armGold/ArmGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
if ArmConst.isAwake(h)then
local i=g.mainData_TM.userdata.currentConfig["jewel_gold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=e["gold_attr"][k]
local m=g.databaseManager.awakeGoldUpReader:getRowById(l)
local n=m["attr"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["attrs_all"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
elseif ArmConst.isTreasure(h)then
local t=g.mainData_TM.userdata.currentConfig["treasure_gold_number"]
if c==t[1]then
d=0
end
local u=c*(t[2])+d
for v=1,u do
local w=e["gold_attr"][v]
local x=g.databaseManager.treasureGoldUpReader:getRowById(w)
local y=x["attr"]or{}
for z,A in pairs(y)do
a:_addValue(A[1],A[2],f)
end
local B=x["attrs_all"]or{}
for C,D in pairs(B)do
a:_addValue(D[1],D[2],f)
end
end
elseif ArmConst.isPet(h)then
local E=g.mainData_TM.userdata.currentConfig["pet_gold_number"]
if c==E[1]then
d=0
end
local F=c*(E[2])+d
for G=1,F do
local H=e["gold_attr"][G]
local I=g.databaseManager.petGoldUpReader:getRowById(H)
local J=I["attr"]or{}
for K,L in pairs(J)do
a:_addValue(L[1],L[2],f)
end
local M=I["attrs_all"]or{}
for N,O in pairs(M)do
a:_addValue(O[1],O[2],f)
end
end
elseif ArmConst.isArm(h)then
local P=g.mainData_TM.userdata.currentConfig["arm_gold_number"]
if c==P[1]then
d=0
end
local Q=c*(P[2])+d
for R=1,Q do
local S=e["gold_attr"][R]
local T=g.databaseManager.armGoldUpReader:getRowById(S)
local U=T["attr"]or{}
for V,W in pairs(U)do
a:_addValue(W[1],W[2],f)
end
local X=T["attrs_all"]or{}
for Y,Z in pairs(X)do
a:_addValue(Z[1],Z[2],f)
end
end
end
local aa={}
for ab,ac in pairs(f)do
f[ab]=math.floor(ac)
local ad={}
ad[1]=ab
ad[2]=math.floor(ac)
table.insert(aa,ad)
end
local ae=function(a,b)
return a[1]<=b[1]
end
table.sort(aa,ae)
return aa,f
end
_B(_M,"_addValue",2891) end)
_R("game/game_TM/modules_TM/armGold/AwakeGoldPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armGold.ArmGoldPanel"),_PS)arm=nil
function getJsonName(a)return"UI_jewel_gold_main"end
_BT(_M,"getGoldRankMax",2846)
_B(_M,"getEffectPos",542) _BT(_M,"getGoldUpReader",272)
function updateCondition(a)
if(a.arm:isGoldMax())then
a._lb_gold_condition:setText(lang("translate_1797"))
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["jewel_gold_limit"]
if(a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED and a.arm.star_level>=b[2]and a.arm.progress_level>=b[3])then
a.can_up_gold=true
a._btn_gold:setVisible(true)
a._btn_auto:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=string.format(lang("translate_1798"),b[3])
a._lb_gold_condition:setText(c)
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
_BT(_M,"updateJiBan",7532,"onPanelAttr",6652)
function onButtonToGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
a._lb_quality:setText(string.format(lang("arm_19"),c))
a._lb_quality:setColor(b)
end
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.arm["gold_level"]+1
a:playUpRankEffect(function()
a:showUpGoldOkPanel()
b()
end)
end
end
if a._proxy:sendAwakeToGold(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.gold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
a._lb_quality:setText(string.format(lang("arm_19"),c))
a._lb_quality:setColor(b)
end
end
local c=function()
if a.arm.gold_level~=0 then
a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["gold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",a:getEffectPos(),1,d)
end
else
a.select_level=a.arm["gold_level"]+1
for e=a.rank_before+1,a.arm["gold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",a:getEffectPos(),1,f)
end
a:playUpRankEffect(function()
a:showUpGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendAwakeToGoldQuick(a.arm,c)then
a:setCanOperate(false)
end
end
_BT(_M,"getName",352) end)
_R("game/game_TM/modules_TM/armGold/PetGoldPanel",function(...) module(...,seeall"game.game_TM.modules_TM.armGold.ArmGoldPanel",_PS)arm=nil
function getJsonName(a)return"UI_pet_gold_main"end
_BT(_M,"getGoldRankMax",2745)
_B(_M,"loadRes",3671,"removeRes",3674,"getStoneEffectName",99,"getEffectPos",542) _BT(_M,"getGoldUpReader",274)
_BT(_M,"updateCondition",8071)
_B(_M,"updateValue",7524)
_BT(_M,"updateMaterials",8303)
_B(_M,"updateJieItem",7956,"playUpRankEffect",4216,"updateJiBan",2) _BT(_M,"updateAttrValue",8271)
_BT(_M,"onPanelAttr",7402,"showUpGoldOkPanel",7317)
_B(_M,"onButtonToGold",8101)
_BT(_M,"getName",457)
function updateGift(a)local b=g.mainData_TM.userdata.currentConfig.pet_gold_number if a.arm:isGoldMax()then a.panel_gold_gift:setVisible(false)else if a.arm.gold_rank==b[1]-1 then a.giftUnlockImg:loadTexture(g.resPathConst.PublicSource.."word/".."public_word_jinengjiesuo.png")local c=a.arm.dbItem.gold_skill local d=g.databaseManager.skillPetReader:getRowById(c)a.panel_gold_gift:setVisible(true)a.label_gift_name:setText(string.format(lang"translate_1774",d.name,b[1]))a.label_gift_des:setText(d.des)else local e,f=a.arm:getNextGoldGift()if e then local h=g.databaseManager.herogiftReader:getRowById(e)a.panel_gold_gift:setVisible(true)a.label_gift_name:setText(string.format(lang"translate_1774",h.name,f))a.label_gift_des:setText(h.des)else a.panel_gold_gift:setVisible(false)end end end end
_B(_M,"updateDes",7888) end)
_R("game/game_TM/modules_TM/armGold/TreasureGoldPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armGold.ArmGoldPanel"),_PS)arm=nil
function getJsonName(a)return"UI_treasure_gold_main"end
_BT(_M,"getGoldRankMax",2849)
_B(_M,"getEffectPos",542) _BT(_M,"getGoldUpReader",276)
function updateCondition(a)
if(a.arm:isGoldMax())then
a._lb_gold_condition:setText(lang("translate_1797"))
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["treasure_gold_limit"]
if(a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED and a.arm.star_level>=b[2]and
a.arm.progress_level>=b[3]and a.arm.reinforce_level>=b[4])then
a.can_up_gold=true
a._btn_gold:setVisible(true)
a._btn_auto:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=lang("translate_1869")
if b[4]>0 then
c=string.format(lang("translate_1870"),c,b[4])
end
if b[3]>0 then
c=string.format(lang("translate_1871"),c,b[3])
end
if b[2]>0 then
c=string.format(lang("translate_1872"),c,b[2])
end
c=string.format(lang("translate_1873"),c)
a._lb_gold_condition:setText(c)
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
function updateJiBan(a)
if a.arm:isGoldMax()then
a.panel_gold_jiban:setVisible(false)
return
end
a.panel_gold_jiban:setVisible(false)
local b,c=a.arm:getNextGoldGift()
if b then
return
end
local d=g.mainData_TM.userdata.currentConfig["jewel_gold_number"]
if a.arm.gold_rank==(d[1]-1)and a.select_level==(d[2])then
local e=a.arm["dbItem"]["gold_id"]
local f=g.itemFactory_TM:getRecord(e)
local h=f["union_hero"]
a.panel_gold_jiban:setVisible(true)
local i=ArmJiBanCell:new()
i:setData(h[1][1],h[1][2])
a.panel_gold_jiban:addChild(i)
if i.itemIcon then
i.itemIcon:removeFromParentAndCleanup(true)
i.itemIcon=nil
i.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a.arm["dbItem"]["id"],1,
g.priceTypeConst.TYPE_4,false)
i.img_icon:addChild(i.itemIcon)
end
if i.lb_name then
i.lb_name:setText(a.arm["dbItem"]["name"])
end
end
end
_BT(_M,"onPanelAttr",7341)
function onButtonToGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
a._lb_quality:setText(string.format(lang("arm_19"),c))
a._lb_quality:setColor(b)
end
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.arm["gold_level"]+1
a:playUpRankEffect(function()
a:showUpGoldOkPanel()
b()
end)
end
end
if a._proxy:sendToGoldTreasure(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.gold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isGoldMax()then
a._btn_gold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
a._lb_quality:setText(string.format(lang("arm_19"),c))
a._lb_quality:setColor(b)
end
end
local c=function()
if a.arm.gold_level~=0 then
a.select_level=a.arm["gold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["gold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",a:getEffectPos(),1,d)
end
else
a.select_level=a.arm["gold_level"]+1
for e=a.rank_before+1,a.arm["gold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("UI_renwushengjinTX_baoshi2","xunhuan",a:getEffectPos(),1,f)
end
a:playUpRankEffect(function()
a:showUpGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendToGoldTreasureQuick(a.arm,c)then
a:setCanOperate(false)
end
end
_BT(_M,"getName",493) end)
