local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/armDarkGold/ArmDarkGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmDarkGoldAttrItemGift=_RT"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmGoldAttrItemGift=_RT"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=require("game.game_TM.ui_TM.itemsTipsUI.arm.components.ArmJiBanPanel")
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmConst=_RC"ArmConst"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=require("game.game_TM.ui_TM.itemsTipsUI.arm.components.ArmJiBanPanel")
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RT"armDarkGold.component.PetDarkGoldItemSkill"
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
_B(_M,"dispose",3912,"ctor",3758)
_BT(_M,"initLayout",8426)
_B(_M,"addArmIcon",6581)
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
local u=c.darkGold_gift
if(u and#u>0)then
local v=u[#u][1]
local w=ArmDarkGoldAttrItemGift:new()
w:setData(u,v)
a.listView:pushBackCustomItem(w)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local x=ArmStarMasterCell:new()
x:setData(nil,5)
a.listView:pushBackCustomItem(x)
end
local y=ArmDetailInfoCell:new()
y:setData(c.des or"")
a.listView:pushBackCustomItem(y)
end
_BT(_M,"getSuitAttr",7222)
_BT(_M,"getName",339) end)
_R("game/game_TM/modules_TM/armDarkGold/ArmDarkGoldOkPanel",function(...) module(...,seeall"game.game_TM.modules_TM.armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RT"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",5326)
function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))else a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_anjin2"))end local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else local k=a.arm:getDarkGoldGift()if k then a.haveGift=true local l=g.databaseManager_TM.herogiftReader:getRowById(k)a.label_unlock:setText(l.name)a.label_des:setText" "a.des=l.des else a.haveGift=false a.panel_gift:setVisible(false)end end local m=a.arm.darkGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local n=lang"translate_2303"a.labelName1:setText(string.format(n,a.rank_before or(m-1)))a.labelName2:setText(string.format(n,m))a.attr_add={}for o=1,4 do local p=a[string.format("label_attrName%s",o)]local q=a[string.format("label_attrBefore%s",o)]local r=a[string.format("label_attrAfter%s",o)]local s=a[string.format("label_num%s",o)]local t=a[string.format("image_point%s",o)]local u=a[string.format("image_add%s",o)]local v=a.attr_after[o]if v and v[1]<9999999 then local w=v[1]local x=g.databaseManager.affixReader:getName(w)local y=a.attr_before[w]or 0 local z=v[2]p:setText(x)q:setText(y)r:setText(z)s:setText(0)a.attr_add[o]=z-y t:setVisible(true)u:setVisible(true)else p:setText""q:setText""r:setText""s:setText""t:setVisible(false)u:setVisible(false)end end end
_B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938)
_BT(_M,"getName",340)
_B(_M,"close",2271) end)
_R("game/game_TM/modules_TM/armDarkGold/ArmDarkGoldPanel",function(...) module(...,_SM"armDarkGold.ArmDarkGoldPanel",_PS)
_M=getfenv(1)
ArmDarkGoldProxy=_RT"armDarkGold.ArmDarkGoldProxy"
HeroDarkGoldJieItem=_RT"heroDarkGold.HeroDarkGoldJieItem"
ArmJiBanCell=require("game.game_TM.ui_TM.itemsTipsUI.arm.components.ArmJiBanCell")
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
ArmDarkGoldUtil=_RT"armDarkGold.ArmDarkGoldUtil"
_B(_M,"initLayout",3183)
function updateCondition(a)
if(a.arm:isDarkGoldMax())then
a._lb_gold_condition:setText(lang("translate_2394"))
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
elseif a.arm.dbItem["gold_id_upgread"]then
a._lb_gold_condition:setText(lang("translate_2556"))
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
else
a._lb_gold_condition:setText("")
a._btn_darkGold:setVisible(true)
a._btn_auto:setVisible(true)
end
end
function updateMaterialsArm(a)
if(a.arm:isDarkGoldMax())then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b,c=a:getDarkGoldRankMax()
local d=a.arm.darkGold_rank*c+a.select_level
local e=a.arm.dbItem
local f=e["darkGold_cost_item"][1][1]
local h=e["darkGold_cost_num"]
local i=false
if f and h[d][1]and h[d][1]>0 then
local j=ccc3(0xce,0xba,0xad)
if true then
local k,l=f,h[d][1]
a["slot_item1"]:addContent(k)
local m=g.mainData_TM.bagData:getNumByTempId(k)
if(m<l)then
j=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num1:setText(string.format("%s/%s",m,l))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
end
a.label_num1:setColor(j)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
local n=e["darkGold_cost_item"][1][2]
local o=e["darkGold_cost_num"]
if n and o[d][2]and o[d][2]>0 then
local p=ccc3(0xce,0xba,0xad)
local q,r=n,o[d][2]
a["slot_item2"]:addContent(q)
local s=g.mainData_TM.bagData:getNumByTempId(q)
if(s<r)then
p=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num2:setText(string.format("%s/%s",s,r))
a["panel_item2"]:setVisible(true)
a.label_num2:setVisible(true)
a.label_num2:setColor(p)
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
local t=e["darkGold_cost_coin"]
if t and t>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(t)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
if a.can_up_darkGold then
if a.select_level>a.arm["darkGold_level"]+1 then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
else
a._btn_darkGold:setVisible(true)
a._btn_auto:setVisible(true)
end
end
if i then
a._btn_darkGold:setTitleText(lang("ui_203"))
else
a._btn_darkGold:setTitleText(lang("ui_1763"))
end
end
function updateJieItem(a)
if(a.arm:isDarkGoldMax())then
if a._amature then
a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)
a._amature=nil
end
return
end
local b=a:getDarkGoldUpReader()
local c,d=a:getDarkGoldRankMax()
local e=(a.arm["darkGold_rank"])*d
for f=1,d do
local g=a["item_jie"..a.arm["darkGold_rank"]+1]
local h=e+f
local i=b:getRowById(h)
if f<=a.arm["darkGold_level"]then
g:setImageBallGray(false,f)
g:setData({},f)
else
if f==a.select_level then
local j=i["darkGold_attrs"]
local k=false
if#j<=0 then
j=i["darkGold_attrs_all"]
k=true
end
g:setData(j,f,k)
g:setImageBallGray(true,f)
if a._amature then
a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)
a._amature=nil
end
a._amature=UIEffectUtil:playArmature("anjinTX_dianliangtishi",nil,POSITION8[f],1,a["panel_rank"..a.arm["darkGold_rank"]+1],5)
a._amature:setAnchorPoint(ccp(1,1))
a._amature:setRotation(f*45+90)
else
g:setData({},f)
g:setImageBallGray(true,f)
end
end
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
local s,t=ArmDarkGoldUtil:getAttr(a.arm,q,r)
a.attrMap_before=t
local u,v=a.arm:getNextDarkGoldRankAndLevel()
local w=ArmDarkGoldUtil:getAttr(a.arm,u,v)
a.attrMap_after=w
else
a:updateAttrLayer()
end
end
end
function showUpDarkGoldOkPanelQuick(a,b)
local c={}
c["arm"]=a.arm
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=ArmDarkGoldUtil:getAttr(a.arm,a.arm.darkGold_rank,a.arm.darkGold_level)
c["id_before"]=a.arm["dbItem"]["before_darkGold"]or a.arm["dbItem"]["id"]
c["rank_before"]=b
c["callback"]=function()
if not a.arm:isDarkGoldMax()then
a:setCanOperate(true)
end
end
g.moduleManager.open(g.panelNameConst_TM.armDarkGoldOkPanel,c)
end
function onButtonToDarkGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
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
if a._proxy:sendArmToDarkGold(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToDarkGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.darkGold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=function()
if a.arm.darkGold_level~=0 then
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["darkGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,d)
end
else
a.select_level=a.arm["darkGold_level"]+1
for e=a.rank_before+1,a.arm["darkGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,f)
end
for h=1,3 do
if a.arm.darkGold_rank-1<h then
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
local i=g.mainData_TM.userdata.currentConfig["arm_dark_gold_num"]
a.arm:setDarkGoldRankAndLevel(a.arm["darkGold_rank"]-1,i[2]-1)
a:updateJieItem()
a.arm:setDarkGoldRankAndLevel(a.arm["darkGold_rank"]+1,0)
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendArmToDarkGoldQuick(a.arm,c)then
a:setCanOperate(false)
end
end
function createEventTable(a)
local b={}
b["Button_achievement_finish"]=function()a:onButtonToDarkGold()end
b["Button_auto"]=function()a:onButtonToDarkGoldQuick()end
b["Button_back"]=function()a:onButtonExit()end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelIcon(1)end
b["Panel_item2"]=function()a:onPanelIcon(2)end
local c,d=a:getDarkGoldRankMax()
for e=1,c do
b["Panel_effect"..e]=function()a:onPanelAttr(e)end
end
return b
end
function createTabSound(a)
local b={}
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
local c,d=a:getDarkGoldRankMax()
for e=1,c do
b["Panel_effect"..e]=g.soundConst.SOUND_CHAT_SEND_BTN
end
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end end)
_R("game/game_TM/modules_TM/armDarkGold/ArmDarkGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951)
_BT(_M,"ctor",4935,"isArmCanToGold",8369)
_B(_M,"sendArmToGold",5579)
function sendArmToDarkGold(a,b,c)
if(a:isArmCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toDarkGoldArm",function(d,e)
a:onToDarkGold(d,e,b,c)
end,{b.id})
return true
end
function sendArmToDarkGoldQuick(a,b,c)
if(a:isArmCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToDarkGoldArm",function(d,e)
a:onToDarkGoldQuick(d,e,b,c)
end,{b.id})
return true
end
_BT(_M,"isArmCanToDarkGold",8290,"isTreasureCanToGold",8368)
_B(_M,"sendToGoldTreasure",5583)
_BT(_M,"isPetCanToGold",8326,"isPetCanToDarkGold",8318)
_B(_M,"sendToGoldPet",5581)
_BT(_M,"isAwakeCanToDarkGold",8350,"isTreasureCanToDarkGold",8397)
function sendAwakeToDarkGold(a,b,c)
if(a:isAwakeCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toDarkGoldAwake",function(d,e)
a:onToDarkGold(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToDarkGoldQuick(a,b,c)
if(a:isAwakeCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToDarkGoldAwake",function(d,e)
a:onToDarkGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToDarkGold(a,b,c)
if(a:isTreasureCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toDarkGoldTreasure",function(d,e)
a:onToDarkGold(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToDarkGoldQuick(a,b,c)
if(a:isTreasureCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToDarkGoldTreasure",function(d,e)
a:onToDarkGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function sendPetToDarkGold(a,b,c)
if(a:isPetCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toDarkGoldPet",function(d,e)
a:onToDarkGold(d,e,b,c)
end,{b.id})
return true
end
function sendPetToDarkGoldQuick(a,b,c)
if(a:isPetCanToDarkGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToDarkGoldPet",function(d,e)
a:onToDarkGoldQuick(d,e,b,c)
end,{b.id})
return true
end
_BT(_M,"onToDarkGold",8158)
function onToDarkGoldQuick(a,b,c,d,e)
if(b)then
if(ArmConst.isArm(d.type))then
local f=d.darkGold_level_attr_index
d:darkGoldLevelUpQuick(b.arm_dark_gold_rank,b.arm_dark_gold_level)
local h=d["dbItem"]["darkGold_cost_coin"]
local i=d.darkGold_level_attr_index
local j=i-f
g.mainData_TM.userdata:delCopper(h*j)
elseif(ArmConst.isAwake(d.type))then
local k=d.darkGold_level_attr_index+1
d:darkGoldLevelUpQuick(b.awake_dark_gold_rank,b.awake_dark_gold_level)
local l=d.darkGold_level_attr_index
local m=0
for n=k,l do
m=m+g.databaseManager_TM.awakeDarkGoldUpReader:getRowById(n).coin
end
g.mainData_TM.userdata:delCopper(m)
elseif(ArmConst.isTreasure(d.type))then
local o=d.darkGold_level_attr_index+1
d:darkGoldLevelUpQuick(b.treasure_dark_gold_rank,b.treasure_dark_gold_level)
local p=d.darkGold_level_attr_index
local q=0
for r=o,p do
q=q+g.databaseManager_TM.treasureDarkGoldUpReader:getRowById(r).coin
end
g.mainData_TM.userdata:delCopper(q)
elseif(ArmConst.isPet(d.type))then
local s=d.darkGold_level_attr_index
d:darkGoldLevelUpQuick(b.pet_dark_gold_rank,b.pet_dark_gold_level)
local t=d["dbItem"]["darkGold_cost_coin"]
local u=new_darkGold_level_attr_index-s
g.mainData_TM.userdata:delCopper(t*u)
end
if(d:isDarkGoldMax())then
if d.formationPos then
local v=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=v,["gap"]=-50})
end
sendNotification(g.noteConst_TM.ARM_TO_GOLD_OK,d)
d:initSuit()
end
if(e)then
e()
end
end
end end)
_R("game/game_TM/modules_TM/armDarkGold/ArmDarkGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
if ArmConst.isAwake(h)then
local i=g.mainData_TM.userdata.currentConfig["jewel_darkGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager_TM.awakeDarkGoldUpReader:getRowById(l)
local n=m["darkGold_attrs"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["darkGold_attrs_all"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
elseif ArmConst.isTreasure(h)then
local t=g.mainData_TM.userdata.currentConfig["treasure_darkGold_number"]
if c==t[1]then
d=0
end
local u=c*(t[2])+d
for v=1,u do
local w=v
local x=g.databaseManager_TM.treasureDarkGoldUpReader:getRowById(w)
local y=x["darkGold_attrs"]or{}
for z,A in pairs(y)do
a:_addValue(A[1],A[2],f)
end
local B=x["darkGold_attrs_all"]or{}
for C,D in pairs(B)do
a:_addValue(D[1],D[2],f)
end
end
elseif ArmConst.isPet(h)then
local E=g.mainData_TM.userdata.currentConfig["pet_darkGold_number"]
if c==E[1]then
d=0
end
local F=c*(E[2])+d
for G=1,F do
local H=e.darkGold_attrs[G]
local I=g.databaseManager_TM.petDarkGoldUpReader:getRowById(H)
local J=I["darkGold_attrs"]or{}
for K,L in pairs(J)do
a:_addValue(L[1],L[2],f)
end
local M=I["darkGold_attrs_all"]or{}
for N,O in pairs(M)do
a:_addValue(O[1],O[2],f)
end
end
elseif ArmConst.isArm(h)then
local P=g.mainData_TM.userdata.currentConfig["arm_dark_gold_num"]
if c==P[1]then
d=0
end
local Q=c*(P[2])+d
for R=1,Q do
local S=e.darkGold_attrs[R]
local T=g.databaseManager_TM.armDarkGoldUpReader:getRowById(S)
local U=T["darkGold_attrs"]or{}
for V,W in pairs(U)do
a:_addValue(W[1],W[2],f)
end
local X=T["darkGold_attrs_all"]or{}
for Y,Z in pairs(X)do
a:_addValue(Z[1],Z[2],f)
end
end
elseif ArmConst.isGodArm(h)then
local aa=g.mainData_TM.userdata.currentConfig["god_arm_darkGold_number"]
if c==aa[1]then
d=0
end
local ab=c*(aa[2])+d
for ac=1,ab do
local ad=e.darkGold_attrs[ac]
local ae=g.databaseManager_TM.godArmDarkGoldUpReader:getRowById(ad)
local af=ae["darkGold_attrs"]or{}
for ag,ah in pairs(af)do
a:_addValue(ah[1],ah[2],f)
end
local ai=ae["darkGold_attrs_all"]or{}
for aj,ak in pairs(ai)do
a:_addValue(ak[1],ak[2],f)
end
end
end
local al={}
for am,an in pairs(f)do
f[am]=math.floor(an)
local ao={}
ao[1]=am
ao[2]=math.floor(an)
table.insert(al,ao)
end
local ap=function(a,b)
return a[1]<=b[1]
end
table.sort(al,ap)
return al,f
end
_B(_M,"_addValue",2891) end)
_R("game/game_TM/modules_TM/armDarkGold/AwakeDarkGoldPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armDarkGold.ArmDarkGoldPanel"),_PS)
arm=nil
function getJsonName(a)return"UI_jewel_darkGold_main"end
_BT(_M,"getDarkGoldRankMax",2845,"getDarkGoldUpReader",271)
_B(_M,"getEffectPos",543)
function updateCondition(a)
if(a.arm:isDarkGoldMax())then
a._lb_gold_condition:setText(lang("translate_2396"))
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["jewel_darkGold_limit"]
if(a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_GOLD and a.arm.progress_level>=b)then
a.can_up_gold=true
a._btn_darkGold:setVisible(true)
a._btn_auto:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=string.format(lang("translate_2397"),b)
a._lb_gold_condition:setText(c)
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
_BT(_M,"onPanelAttr",5013)
function onButtonToDarkGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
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
if a._proxy:sendAwakeToDarkGold(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToDarkGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.darkGold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=function()
if a.arm.darkGold_level~=0 then
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["darkGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,d)
end
else
a.select_level=a.arm["darkGold_level"]+1
for e=a.rank_before+1,a.arm["darkGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,f)
end
for h=1,3 do
if a.arm.darkGold_rank-1<h then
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
local i=g.mainData_TM.userdata.currentConfig["jewel_darkGold_number"]
a.arm:setDarkGoldRankAndLevel(a.arm["darkGold_rank"]-1,i[2]-1)
a:updateJieItem()
a.arm:setDarkGoldRankAndLevel(a.arm["darkGold_rank"]+1,0)
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendAwakeToDarkGoldQuick(a.arm,c)then
a:setCanOperate(false)
end
end
_BT(_M,"getName",351) end)
_R("game/game_TM/modules_TM/armDarkGold/PetDarkGoldPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armDarkGold.ArmDarkGoldPanel"),_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
PetDarkGoldJieItem=_RT"armDarkGold.PetDarkGoldJieItem"
arm=nil
function getJsonName(a)return"UI_pet_darkGold_main"end
_BT(_M,"getDarkGoldRankMax",2847,"getDarkGoldUpReader",273)
_B(_M,"getEffectPos",543,"addArmBg",5949)
_BT(_M,"updateCondition",7675,"onPanelAttr",7342)
_B(_M,"onButtonToDarkGold",8034)
_BT(_M,"getName",456,"updateMaterials",8394,"onPanelIcon",6847)
_B(_M,"initJieItem",6722,"updateJieItem",8241) _BT(_M,"updateAttrValue",8280)
function updateGift(a)
if(a.arm:isDarkGoldMax())then
a.panel_gold_gift:setVisible(false)
return
end
local b=g.mainData_TM.userdata.currentConfig["pet_darkGold_number"]
if a.arm.darkGold_rank==b[1]-1 then
a.giftUnlockImg:loadTexture(g.resPathConst.PublicSource.."word/".."public_word_jinengjiesuo.png")
local c=a.arm["dbItem"].darkGold_skill
local d=g.databaseManager.skillPetReader:getRowById(c)
a.panel_gold_gift:setVisible(true)
a.label_gift_name:setText(string.format(lang("translate_2332"),d["name"],b[1]))
a.label_gift_des:setText(d["des"])
else
local e,f=a.arm:getNextDarkGoldGift()
if(e)then
local h=g.databaseManager_TM.herogiftReader:getRowById(e)
a.panel_gold_gift:setVisible(true)
a.label_gift_name:setText(string.format(lang("translate_2332"),h["name"],f))
a.label_gift_des:setText(h["des"])
else
a.panel_gold_gift:setVisible(false)
end
end
end
_BT(_M,"showUpDarkGoldOkPanel",7456) end)
_R("game/game_TM/modules_TM/armDarkGold/TreasureDarkGoldPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armDarkGold.ArmDarkGoldPanel"),_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
arm=nil
function getJsonName(a)return"UI_treasure_darkGold_main"end
_BT(_M,"getDarkGoldRankMax",2848,"getDarkGoldUpReader",275)
_B(_M,"getEffectPos",543,"addArmBg",5949)
function updateCondition(a)
if a.arm:isDarkGoldMax()then
a._lb_gold_condition:setText(lang("translate_2396"))
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
elseif a.arm.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
a._lb_gold_condition:setText(lang("translate_2476"))
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
else
local b=g.mainData_TM.userdata.currentConfig["treasure_darkGold_limit"]
if a.arm.reinforce_level>=b[1]and a.arm.progress_level>=b[2]then
a.can_up_gold=true
a._btn_darkGold:setVisible(true)
a._btn_auto:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=lang("translate_2477")
if a.arm.reinforce_level<b[1]then
c=string.format(lang("translate_2478"),c,b[1])
end
if a.arm.progress_level<b[2]then
c=string.format(lang("translate_2479"),c,b[2])
end
a._lb_gold_condition:setText(c)
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
end
end
end
_BT(_M,"onPanelAttr",7343,"onPanelAttrTest",7174)
function onButtonToDarkGold(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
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
if a._proxy:sendTreasureToDarkGold(a.arm,c)then
a:setCanOperate(false)
end
end
function onButtonToDarkGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.darkGold_rank
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._btn_auto:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=function()
if a.arm.darkGold_level~=0 then
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["darkGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,d)
end
else
a.select_level=a.arm["darkGold_level"]+1
for e=a.rank_before+1,a.arm["darkGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,f)
end
for h=1,3 do
if a.arm.darkGold_rank-1<h then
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
local i=g.mainData_TM.userdata.currentConfig["treasure_darkGold_number"]
a.arm:setDarkGoldRankAndLevel(a.arm["darkGold_rank"]-1,i[2]-1)
a:updateJieItem()
a.arm:setDarkGoldRankAndLevel(a.arm["darkGold_rank"]+1,0)
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanelQuick(a.rank_before)
b()
end)
end
end
if a._proxy:sendTreasureToDarkGoldQuick(a.arm,c)then
a:setCanOperate(false)
end
end
_BT(_M,"getName",492,"updateMaterials",8391,"onPanelIcon",7401) end)
_R("game/game_TM/modules_TM/armDarkGold/component/ArmDarkGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
ArmDarkGoldUtil=_RT"armDarkGold.ArmDarkGoldUtil"
_B(_M,"ctor",152,"initLayout",3894)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=ArmDarkGoldUtil:getAttr(b.arm,b["rank"]-1,0)
local f=ArmDarkGoldUtil:getAttr(b.arm,b["rank"],0)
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
p=lang("translate_2327")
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
k:setPositionY(k:getPositionY()-15*h)
l:setPositionY(l:getPositionY()-15*h)
m:setPositionY(m:getPositionY()-15*h)
j:setPositionY(j:getPositionY()-15*h)
end
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a.panel:getUIByName("Image_title1"):setVisible(false)
end
_B(_M,"createInstance",239) end)
