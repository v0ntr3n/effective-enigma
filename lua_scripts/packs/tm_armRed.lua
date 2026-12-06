local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/armRed/ArmRedProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951) _BT(_M,"ctor",4935)
_BT(_M,"isCanToRed",7819)
function sendToRed(a,b,c)
if(a:isCanToRed(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toRed",
function(d,e)
a:onToRed(d,e,b,c)
end,
{b.id})
end
function onToRed(a,b,c,d,e)
if(b=="ok")then
if(ArmConst.isAwake(d.type))then
else
g.mainData_TM.userdata:delCopper(d["dbItem"]["red_cost_coin"])
end
if(ArmConst.isAwake(d.type))then
if(d.progress_level>a.redJewel_progress_lv_init)then
local f=a.redJewel_progress_lv_init+1
local h=0
for i=f,d.progress_level do
local j=d["dbItem"]["progress_copper_cost"][i]
h=h+j
end
g.mainData_TM.userdata:addCopper(h)
d:setProgressLevel(a.redJewel_progress_lv_init,0)
end
end
d:changeToRed()
if(d.formationPos)then
local k=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=k,["gap"]=-50})
end
sendNotification(g.noteConst_TM.ARM_TO_RED_OK,d)
if(e)then
e()
end
end
end
_BT(_M,"isCanUpgradeStar",8163)
function sendUpgradeStar(a,b,c)
if(a:isCanUpgradeStar(b,true)==false)then
return
end
g.network:sendMsg("tmForge.upgradeStar",
function(d,e)
a:onUpgradeStar(d,e,b,c)
end,
{b.id})
end
_BT(_M,"onUpgradeStar",7403)
function sendUpgradeStarQuick(a,b,c)
if(a:isCanUpgradeStar(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyUpgradeStar",
function(d,e)
a:onUpgradeStarQuick(d,e,b,c)
end,
{b.id})
end
function onUpgradeStarQuick(a,b,c,d,e)
if(b)then
if(ArmConst.isArm(d.type))then
local f=b
for h=d["star_level_index"]+1,f do
local i=d["dbItem"]["star_cost_coin"][h]
g.mainData_TM.userdata:delCopper(i)
end
d:setStarLevel(f)
else
local j=d["dbItem"]["star_cost_coin"][d["star_level"]+1]
g.mainData_TM.userdata:delCopper(j)
d:setStarLevel(d["star_level"]+1)
end
sendNotification(g.noteConst_TM.ARM_UPGRADE_STAR_OK,d)
if(e)then
e()
end
end
end
_BT(_M,"isTreasureCanToRed",7820)
function sendToRedTreasure(a,b,c)
if(a:isTreasureCanToRed(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toRedTreasure",
function(d,e)
a:onToRed(d,e,b,c)
end,
{b.id})
end
_BT(_M,"isTreasureCanUpgradeStar",7884)
function sendUpgradeStarTreasure(a,b,c)
if(a:isTreasureCanUpgradeStar(b,true)==false)then
return
end
g.network:sendMsg("tmForge.upgradeStarTreasure",
function(d,e)
a:onUpgradeStar(d,e,b,c)
end,
{b.id})
end
function isAwakeCanToRed(a,b,c)
if(g.mainData_TM.userdata.level<a.redJewel_lv_limit)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4322"),a.redJewel_lv_limit))
end
return false
end
if(b.progress_level<a.redJewel_progress_lv_init)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_17"),a.redJewel_progress_lv_init))
end
return false
end
for d,e in ipairs(b["dbItem"]["red_cost"])do
local f=a:getAwakeToRedMaterialNum(e[1],b)
if(f<e[2])then
local h=g.itemFactory_TM:getRecord(e[1])
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),h["name"]))
end
return false
end
end
return true
end
_BT(_M,"getAwakeToRedMaterialNum",7856)
function sendToRedAwake(a,b,c)
if(a:isAwakeCanToRed(b,true)==false)then
return
end
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return end
g.network:sendMsg("tmForge.toRedAwake",
function(d,e)
a:onToRed(d,e,b,c)
end,
{b.id})
end
_BT(_M,"isAwakeCanUpgradeStar",8195)
function sendUpgradeStarAwake(a,b,c)
local d,e=a:isAwakeCanUpgradeStar(b,true)
if(d==false)then
return
end
local f=function()
Logger.showInfo("sendUpgradeStarAwake--")
g.network:sendMsg("tmForge.upgradeStarAwake",
function(d,e)
a:onUpgradeStar(d,e,b,c)
end,
{b.id})
end
local h=b["star_level"]+1
local i=b["dbItem"]["star_cost"][h]
local j=b["dbItem"]["star_cost_num"][h]
local k=b["dbItem"]["star_cost_coin"][h]
local l=false
if(i[1]>0)then
local m=i[1]
local n=g.itemFactory_TM:getRecord(m)
local o,p=a:getAwakeToRedMaterialNum(m,b)
if o>=j[1]then
local q=require("game.game_TM.modules_TM.arm.ArmProxy"):ins()
if p<j[1]and q.hide_awakeAdvanceTip~=true then
local r=g.itemFactory_TM:getRecord(i[1])
local s=(j[1]-p)*r["red_universal_awake_id"][1][2]
g.moduleManager.open(g.panelNameConst_TM.awakeAdvanceTip,{awake=b["dbItem"],item=r,num=s,callback=function()f()end})
else
f()
end
end
end
end end)
_R("game/game_TM/modules_TM/armRed/ArmRedUpgradeStarPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armRed.ArmToRedPanel"),_PS)
ArmRedStarView=_RT"armRed.ArmRedStarView"
ArmConst=_RC"ArmConst"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
function initLayout(a)
super.initLayout(a)
a.label_name_lv:setText(lang("armRed_3"))
a.label_name_lvAfter:setText(lang("armRed_3"))
a.button_toRed:setTitleText(lang("armRed_6"))
a.button_auto=a.panel:getUIByName("Button_auto")
a.label_awake=a.panel:getUIByName("Label_jewel")
a.label_awake:setVisible(false)
a._star1=ArmRedStarView:new()
a._star1:regUI(a.panel:getUIByName("Panel_star1"),260,nil,0)
a._star2=ArmRedStarView:new()
a._star2:regUI(a.panel:getUIByName("Panel_star2"),260,nil,0)
a.image_yulan:setVisible(false)
a["label_name_attr3"]:setVisible(false)
a["label_attr_num3"]:setVisible(false)
a["label_name_attrAfter3"]:setVisible(false)
a["label_attrAfter_num3"]:setVisible(false)
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
_BT(_M,"regNote",1430,"removeNote",841)
function ctor(a,b,c)
super.ctor(a,b,c)
local d=require("game.game_TM.modules_TM.arm.ArmProxy"):ins()
if(d.hide_awakeAdvanceTip==nil)then
d.hide_awakeAdvanceTip=false
end
if ArmConst.isArm(a.arm.type)and not a.arm:isStarMax()then
a.button_auto:setVisible(true)
end
end
_B(_M,"clear",4358,"onBagChange",2133,"initData",7510)
function update(a)
if(a.arm:isStarMax())then
a:updateMax()
a.button_toRed:setVisible(false)
a.button_auto:setVisible(false)
return
end
a:updateMaterial()
a:updateGift()
a:updateAttr()
a.master_level=a:getMasterLevel()
end
_BT(_M,"updateMax",8381)
_BT(_M,"onPanelIcon",5426,"updateMaterial",8177)
_B(_M,"getNextGift",5269,"onButtonToRed",5643) _BT(_M,"updateAttr",8425,"updateGift",6338)
function onButtonToRedQuick(a)
if(a.arm:isStarMax())then
return
end
a.value_add_temp=a.value_add
local b=a.arm.star_level_index
local c=function()
local c=a:getMasterFun()
a:update()
a:showGiftPanel(c,b)
end
a.proxy:sendUpgradeStarQuick(a.arm,c)
end
function showGiftPanel(a,b,c)
local d=nil
for e,f in ipairs(a.arm["dbItem"]["star_gift"])do
local h,i=f[1],f[2]
if(a.arm["star_rank"]==h)then
d=i
break
end
end
if(a.arm["star_level"]==0)then
g.moduleManager.open(g.panelNameConst_TM.armRedUpgradeStarUnlockGiftPanel,{arm=a.arm,gift_id=d,play_master_fun=b,level_index_before=c})
else
a._effect_util:playSucessEffect("shengji",1,a.value_add_temp or{})
end
end
_B(_M,"onPanelTouch",2)
function createTabSound(a)
local b={}
b["Button_auto"]=2
b["Button_toRed"]=2
b["Button_exit"]=2
b["Panel_icon1"]=58
b["Panel_icon2"]=58
return b
end
function createEventTable(a)
local b={}
b["Button_auto"]=function()a:onButtonToRedQuick()end
b["Button_toRed"]=function()a:onButtonToRed()end
b["Button_exit"]=function()a:onButtonExit()end
b["Panel_touch"]=function()a:onPanelTouch()end
b["Panel_icon1"]=function()a:onPanelIcon(1)end
b["Panel_icon2"]=function()a:onPanelIcon(2)end
return b
end
_BT(_M,"getName",346) end)
_R("game/game_TM/modules_TM/armRed/ArmRedUpgradeStarUnlockGiftPanel",function(...) module(...,seeall"game.game_TM.modules_TM.arm.component.AwakeArmAdvanceOkPanel",_PS)ArmRedStarView=_RT"armRed.ArmRedStarView"ArmConst=_RC"ArmConst"chongwushengxingTX_bomb="common/chongwushengxingTX_bomb"chongwushengxingTX_juanzhou="common/chongwushengxingTX_juanzhou"hongzhuangTX_xishou="common/hongzhuangTX_xishou"hongzhuangTX_fire="common/hongzhuangTX_fire"
_B(_M,"initLayout",8398,"loadRes",4439,"removeRes",4440,"playEffect",8058)
function parseArgs(a,b)a.arm=b.arm a.level_index_before=b.level_index_before or a.arm.star_level_index and a.arm.star_level_index-1 a.gift_id=b.gift_id a.play_master_fun=b.play_master_fun end
_BT(_M,"updateValue",7573)
function updateValueArm(a)local b,c=a.arm:getStarRankAndLevelWithLevelIndex(a.level_index_before)local d,e=a.arm.star_rank,a.arm.star_level local f=a.arm:getStarAttrMapTemp(b,a.level_index_before)local h=a.arm:getStarAttrMapTemp(a.arm.star_rank,a.arm.star_level_index)a.star1:setStarNum(b)a.star2:setStarNum(d)local i={1,4,5,9}local j=0 a.attr_add={}for k=1,4 do local l=i[k]local m,n=f[l],h[l]local o=g.databaseManager.affixReader:getName(l)if n>0 then j=j+1 local p=a[string.format("label_attrName%s",j)]local q=a[string.format("label_attrBefore%s",j)]local r=a[string.format("label_attrAfter%s",j)]local s=a[string.format("label_num%s",j)]local t=a[string.format("image_point%s",j)]local u=a[string.format("image_add%s",j)]p:setText(o)q:setText(m)r:setText(n)s:setText(0)a.attr_add[j]=n-m end end for v=j+1,4 do local w=a[string.format("label_attrName%s",v)]local x=a[string.format("label_attrBefore%s",v)]local y=a[string.format("label_attrAfter%s",v)]local z=a[string.format("label_num%s",v)]local A=a[string.format("image_point%s",v)]local B=a[string.format("image_add%s",v)]w:setVisible(false)x:setVisible(false)y:setVisible(false)z:setVisible(false)A:setVisible(false)B:setVisible(false)end end
_B(_M,"playAction",7996,"addArmatureFirst",6782,"addArmatureShadow",7802,"addArmature",7773) _BT(_M,"updateValueDefault",8127)
_BT(_M,"getName",347)
_B(_M,"clear",1897) end)
_R("game/game_TM/modules_TM/armRed/ArmToRedPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemSlot=require("game.game_TM.ui_TM.slot.BaseItemSlot")
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmRedProxy=_RT"armRed.ArmRedProxy"
UIEffectUtil=_RU"UIEffectUtil"
ArmConst=_RC"ArmConst"
arm=nil
_B(_M,"ctor",6134)
_BT(_M,"regNote",1430,"removeNote",841)
_B(_M,"onBagChange",136,"clear",1687,"loadRes",1701,"removeRes",1708,"initLayout",8428)
function initData(a)
a.id_before=a.arm["dbItem"]["id"]
a:addArmBg(a.arm["dbItem"]["id"],a.arm["dbItem"]["red_arm_id"])
a:addMaterial()
a.label_name1:setText(a.arm["dbItem"]["name"])
a.label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
local b=g.itemFactory_TM:getRecord(a.arm["dbItem"]["red_arm_id"])
a.label_name2:setText(b["name"])
a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.label_zizhi1:setText(a.arm.dbItem["item_class"])
a.label_zizhi2:setText(b["item_class"])
a.label_lv:setText(a.arm["reinforce_level"])
a.label_lvAfter2:setText(a.arm["reinforce_level"])
local c=a.arm["dbItem"]["base_ids"]
local d=a.arm["dbItem"]["grow_ids"]
local e=a.arm["dbItem"]["progress_add"]
a["label_name_attr1"]:setText(g.databaseManager.affixReader:getRowById(c[1][1])["display_name"]..":")
a["label_attr_num1"]:setText(c[1][2]+d[1][2]*(a.arm["reinforce_level"]-1)+a.arm["progress_level"]*e[1][2])
a["label_name_attr2"]:setText(g.databaseManager.affixReader:getRowById(e[2][1])["display_name"]..":")
a["label_attr_num2"]:setText(g.databaseManager.affixReader:getShowValue(e[2][1],a.arm["progress_level"]*e[2][2]))
if(e[3])then
a["label_name_attr3"]:setText(g.databaseManager.affixReader:getRowById(e[3][1])["display_name"]..":")
a["label_attr_num3"]:setText(g.databaseManager.affixReader:getShowValue(e[3][1],a.arm["progress_level"]*e[2][2]))
else
a["label_name_attr3"]:setVisible(false)
a["label_attr_num3"]:setVisible(false)
end
local f=b["base_ids"]
local h=b["grow_ids"]
local i=b["progress_add"]
a["label_name_attrAfter1"]:setText(g.databaseManager.affixReader:getRowById(f[1][1])["display_name"]..":")
a["label_attrAfter_num1"]:setText(f[1][2]+h[1][2]*(a.arm["reinforce_level"]-1)+a.arm["progress_level"]*i[1][2])
a["label_name_attrAfter2"]:setText(g.databaseManager.affixReader:getRowById(i[2][1])["display_name"]..":")
a["label_attrAfter_num2"]:setText(g.databaseManager.affixReader:getShowValue(i[2][1],a.arm["progress_level"]*i[2][2]))
if(i[3])then
a["label_name_attrAfter3"]:setText(g.databaseManager.affixReader:getRowById(i[3][1])["display_name"]..":")
a["label_attrAfter_num3"]:setText(g.databaseManager.affixReader:getShowValue(i[3][1],a.arm["progress_level"]*i[2][2]))
else
a["label_name_attrAfter3"]:setVisible(false)
a["label_attrAfter_num3"]:setVisible(false)
end
if ArmConst.isAwake(a.arm.type)then
a.label_awake:setVisible(true)
end
end
_B(_M,"createEventTable",6470,"createTabSound",4392)
_BT(_M,"onPanelIcon",5396,"onPanelTouch",3165)
_B(_M,"addArmBg",6408)
_BT(_M,"addMaterial",8137)
_B(_M,"onButtonExit",143)
_BT(_M,"onButtonToRed",6110,"getMasterFun",5650)
_B(_M,"getMasterLevel",3085)
_BT(_M,"getName",348) end)
_R("game/game_TM/modules_TM/armRed/AwakeRedUpgradeStarPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armRed.ArmRedUpgradeStarPanel"),_PS)
_B(_M,"initLayout",3063)
_BT(_M,"updateMaterial",8165)
_B(_M,"getNextGift",5692,"onButtonToRed",4488) _BT(_M,"updateGift",6437)
_BT(_M,"onPanelIcon",5940,"showGiftPanel",6832,"getName",355) end)
_R("game/game_TM/modules_TM/armRed/AwakeToRedPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armRed.ArmToRedPanel"),_PS)
_BT(_M,"regNote",1430,"removeNote",841)
_B(_M,"onBagChange",136)
function initLayout(a)
super.initLayout(a)
a.label_name_attr4:setVisible(true)
a.label_attr_num4:setVisible(true)
a.label_name_attrAfter4:setVisible(true)
a.label_attrAfter_num4:setVisible(true)
a.label_des_1:setText(lang("armRed_14"))
a.image_title:loadTexture("jsonUI/publicSource/word/public_word_title_zhenbao.png")
a.label_name_lv:setText(lang("arm_15"))
a.label_name_lvAfter:setText(lang("arm_15"))
local b=a.panel:getUIByName("Label_jewel")
b:setVisible(true)
g.util.addLabelStroke(b,ccc3(0,0,0))
end
function initData(a)
a.id_before=a.arm["dbItem"]["id"]
a:addArmBg(a.arm["dbItem"]["id"],a.arm["dbItem"]["red_arm_id"])
a:addMaterial()
a.label_name1:setText(a.arm["dbItem"]["name"])
a.label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
local b=g.itemFactory_TM:getRecord(a.arm["dbItem"]["red_arm_id"])
a.label_name2:setText(b["name"])
a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.label_zizhi1:setText(a.arm.dbItem["item_class"])
a.label_zizhi2:setText(b["item_class"])
a.label_lv:setText(a.arm["progress_level"])
local c=math.min(a.proxy.redJewel_progress_lv_init,a.arm["progress_level"])
a.label_lvAfter2:setText(c)
local d=a.arm["dbItem"]["base_ids"]
local e=a.arm["dbItem"]["progress_add"]
for f=1,4 do
a["label_name_attr"..f]:setText(g.databaseManager.affixReader:getRowById(d[f][1])["display_name"]..":")
a["label_attr_num"..f]:setText(g.databaseManager.affixReader:getShowValue(d[f][1],d[f][2]+a.arm["progress_level"]*e[f][2]))
end
local h=b["base_ids"]
local i=b["progress_add"]
for j=1,4 do
a["label_name_attrAfter"..j]:setText(g.databaseManager.affixReader:getRowById(h[j][1])["display_name"]..":")
a["label_attrAfter_num"..j]:setText(g.databaseManager.affixReader:getShowValue(h[j][1],h[j][2]+c*i[j][2]))
end
end
function addMaterial(a)
local b=a.arm["dbItem"]["red_cost"]
for c,d in ipairs(b)do
local e=g.itemFactory_TM:getRecord(d[1])
a["slot"..c]:addContent(d[1])
local f=a.proxy:getAwakeToRedMaterialNum(d[1],a.arm)
local h=d[2]
a[string.format("label_icon%s_name",c)]:setText(e["name"])
a[string.format("label_icon%s_num",c)]:setText(string.format("%s/%s",f,h))
local i=f<h
if(i)then
a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xdc,0x37,0x37))
else
a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a.label_cost_num:setText(0)
end
_BT(_M,"onPanelTouch",3167,"onButtonToRed",7263,"getName",356) end)
_R("game/game_TM/modules_TM/armRed/TreasureRedUpgradeStarPanel",function(...) module(...,seeall("game.game_TM.modules_TM.armRed.ArmRedUpgradeStarPanel"),_PS)
_B(_M,"initLayout",5268)
_BT(_M,"updateMaterial",8200)
_B(_M,"onButtonToRed",4489)
_BT(_M,"onPanelIcon",5574)
_B(_M,"getNextGift",5692,"getMasterLevel",3721) _BT(_M,"updateGift",6436)
_BT(_M,"getPlayMasterFun",6551,"showGiftPanel",7125,"getName",496) end)
