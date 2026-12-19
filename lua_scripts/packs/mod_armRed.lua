local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/armRed/ArmRedProxy",function(...
)module(...,_SC"BaseProxy",_PS)ArmConst=_RC"ArmConst"BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",4935,
"isCanToRed",7819)function sendToRed(a,b,c)if(a:isCanToRed(b,true)==false)then return end g.network:sendMsg("forge.toRed",
function(d,e)a:onToRed(d,e,b,c)end,{b.id})end function onToRed(a,b,c,d,e)if(b=="ok")then if(ArmConst.isAwake(d.type))then g.
mainData.userdata:delGoldRecharge(d["dbItem"]["red_cost_coin"])else g.mainData.userdata:delCopper(d["dbItem"]["red_cost_coin"
])end if(ArmConst.isAwake(d.type))then if(d.progress_level>a.redJewel_progress_lv_init)then local f=a.
redJewel_progress_lv_init+1 local h=0 for i=f,d.progress_level do local j=d["dbItem"]["progress_copper_cost"][i]h=h+j end g.
mainData.userdata:addCopper(h)d:setProgressLevel(a.redJewel_progress_lv_init,0)end end d:changeToRed()if(d.formationPos)then
local k=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)g.tipsManager:showAttributeChangeTips({["union"]=k,[
"gap"]=-50})end sendNotification(g.noteConst.ARM_TO_RED_OK,d)if(e)then e()end end end _B(_M,"isCanUpgradeStar",8163)function
sendUpgradeStar(a,b,c)if(a:isCanUpgradeStar(b,true)==false)then return end g.network:sendMsg("forge.upgradeStar",function(d,e
)a:onUpgradeStar(d,e,b,c)end,{b.id})end _B(_M,"onUpgradeStar",7403,"isTreasureCanToRed",7820)function sendToRedTreasure(a,b,c
)if(a:isTreasureCanToRed(b,true)==false)then return end g.network:sendMsg("forge.toRedTreasure",function(d,e)a:onToRed(d,e,b,
c)end,{b.id})end _B(_M,"isTreasureCanUpgradeStar",7884)function sendUpgradeStarTreasure(a,b,c)if(a:isTreasureCanUpgradeStar(b
,true)==false)then return end g.network:sendMsg("forge.upgradeStarTreasure",function(d,e)a:onUpgradeStar(d,e,b,c)end,{b.id})
end function isAwakeCanToRed(a,b,c)if(g.mainData.userdata.level<a.redJewel_lv_limit)then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_4322"),a.redJewel_lv_limit))end return false end if(b.progress_level<a.
redJewel_progress_lv_init)then if(c)then g.alertSuspend:showAlert(string.format(lang("armRed_17"),a.redJewel_progress_lv_init
))end return false end if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b["dbItem"]["red_cost_coin"],c)then
return false end for d,e in ipairs(b["dbItem"]["red_cost"])do local f=a:getAwakeToRedMaterialNum(e[1],b)if(f<e[2])then local
h=g.itemFactory:getRecord(e[1])if(c)then g.alertSuspend:showAlert(string.format(lang("armRed_2"),h["name"]))end return false
end end return true end _B(_M,"getAwakeToRedMaterialNum",7856)function sendToRedAwake(a,b,c)if(a:isAwakeCanToRed(b,true)==
false)then return end if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return end g.network:sendMsg(
"forge.toRedAwake",function(d,e)a:onToRed(d,e,b,c)end,{b.id})end _B(_M,"isAwakeCanUpgradeStar",8195)function
sendUpgradeStarAwake(a,b,c)local d,e=a:isAwakeCanUpgradeStar(b,true)if(d==false)then return end local f=function()Logger.
showInfo("sendUpgradeStarAwake--")g.network:sendMsg("forge.upgradeStarAwake",function(d,e)a:onUpgradeStar(d,e,b,c)end,{b.id})
end local h=b["star_level"]+1 local i=b["dbItem"]["star_cost"][h]local j=b["dbItem"]["star_cost_num"][h]local k=b["dbItem"][
"star_cost_coin"][h]local l=false if(i[1]>0)then local m=i[1]local n=g.itemFactory:getRecord(m)local o,p=a:
getAwakeToRedMaterialNum(m,b)if o>=j[1]then local q=require("game.modules.arm.ArmProxy"):ins()if p<j[1]and q.
hide_awakeAdvanceTip~=true then local r=g.itemFactory:getRecord(i[1])local s=(j[1]-p)*r["red_universal_awake_id"][1][2]g.
moduleManager.open(g.panelNameConst.awakeAdvanceTip,{awake=b["dbItem"],item=r,num=s,callback=function()f()end})else f()end
end end end end)_R("game/modules/armRed/ArmRedStarView",function(...)module(...,_SM"pet.component.PetAdvanceStarView",_PS)
function _createStar(a)local b=string.format("%s%s.png",g.resPathConst.PublicSource,"icon/public_icon_hongzhuangxing")local c
=ImageView:create()c:setAnchorPoint(CCPoint(0,0))c:loadTexture(b)if a.iconW and a.iconH then c:setSize(CCSizeMake(a.iconW,a.
iconH))end return c end _B(_M,"playScaleTo",1514)end)_R("game/modules/armRed/ArmRedUpgradeStarPanel",function(...)module(...,
_SM"armRed.ArmToRedPanel",_PS)ArmRedStarView=_RM"armRed.ArmRedStarView"ArmConst=_RC"ArmConst"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"function initLayout(a)super.initLayout(a)a.label_name_lv:setText(lang("armRed_3"))a.
label_name_lvAfter:setText(lang("armRed_3"))a.button_toRed:setTitleText(lang("armRed_6"))if a.button_toRed and a.button_toRed.clone then local qb=a.button_toRed:clone()local px,py=a.button_toRed:getPosition()a.button_toRed:setPosition(ccp(px-95,py))qb:setName("Button_quickStar")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickStar()end end)a.button_toRed:getParent():addChild(qb,10)a.btn_quickStar=qb end a._star1=ArmRedStarView:new()a.
_star1:regUI(a.panel:getUIByName("Panel_star1"),260,nil,0)a._star2=ArmRedStarView:new()a._star2:regUI(a.panel:getUIByName(
"Panel_star2"),260,nil,0)a.image_yulan:setVisible(false)a["label_name_attr3"]:setVisible(false)a["label_attr_num3"]:
setVisible(false)a["label_name_attrAfter3"]:setVisible(false)a["label_attrAfter_num3"]:setVisible(false)a._effect_util=
ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end _B(_M,"regNote",1430,"removeNote",841)function ctor(a,b,c)super.
ctor(a,b,c)local d=require("game.modules.arm.ArmProxy"):ins()if(d.hide_awakeAdvanceTip==nil)then d.hide_awakeAdvanceTip=false
end end _B(_M,"clear",4358,"onBagChange",2133,"initData",7510)function update(a)if(a.arm:isStarMax())then a:updateMax()a.
button_toRed:setVisible(false)if a.btn_quickStar then a.btn_quickStar:setVisible(false)end return end if a.btn_quickStar then a.btn_quickStar:setVisible(true)end a:updateMaterial()a:updateGift()a:updateAttr()a.master_level=a:getMasterLevel()end
_B(_M,"updateMax",8381,"onPanelIcon",5426,"updateMaterial",8177,"updateAttr",8425,"updateGift",6338,"getNextGift",5269,
"onButtonToRed",5643)function showGiftPanel(a,b)local c=nil for d,e in ipairs(a.arm["dbItem"]["star_gift"])do local f,h=e[1],
e[2]if(a.arm["star_rank"]==f)then c=h break end end if(a.arm["star_level"]==0)then g.moduleManager.open(g.panelNameConst.
armRedUpgradeStarUnlockGiftPanel,{arm=a.arm,gift_id=c,play_master_fun=b})else a._effect_util:playSucessEffect("shengji",1,a.
value_add_temp or{})end end function _canQuickStar(a,b)return a.proxy:isCanUpgradeStar(a.arm,b)end function _sendQuickStar(a,b)a.proxy:sendUpgradeStar(a.arm,b)end function onQuickStar(a)if a._quickStar then return end if not a.arm or a.arm:isStarMax()then return end if not a:_canQuickStar(true)then return end a._quickStar=true a._quickStarSteps=0 local function step()if tolua.isnull(a.panel)or not a.arm or a.arm:isStarMax()or a._quickStarSteps>=50 or not a:_canQuickStar(false)then local n=a._quickStarSteps or 0 a._quickStar=false if n>0 then g.alertSuspend:showAlert("Đã tăng sao nhanh +"..n.." bậc!")end return end a:_sendQuickStar(function()a._quickStarSteps=(a._quickStarSteps or 0)+1 if not tolua.isnull(a.panel)then a:update()end step()end)end step()end _B(_M,"onPanelTouch",2)function createTabSound(a)local b={}b["Button_toRed"]=2 b["Button_exit"]=2
b["Panel_icon1"]=58 b["Panel_icon2"]=58 return b end _B(_M,"getName",346)end)_R(
"game/modules/armRed/ArmRedUpgradeStarUnlockGiftPanel",function(...)module(...,_SM"arm.component.AwakeArmAdvanceOkPanel",_PS)
ArmRedStarView=_RM"armRed.ArmRedStarView"ArmConst=_RC"ArmConst"chongwushengxingTX_bomb="common/chongwushengxingTX_bomb"
chongwushengxingTX_juanzhou="common/chongwushengxingTX_juanzhou"hongzhuangTX_xishou="common/hongzhuangTX_xishou"
hongzhuangTX_fire="common/hongzhuangTX_fire"_B(_M,"initLayout",8398,"loadRes",4439,"removeRes",4440,"playEffect",8058)
function parseArgs(a,b)a.arm=b.arm a.gift_id=b.gift_id a.play_master_fun=b.play_master_fun end _B(_M,"updateValue",7573)
function updateValueArm(a)local b,c=a.arm:getStarRankAndLevelWithLevelIndex(a.arm.star_level_index-1)local d,e=a.arm.
star_rank,a.arm.star_level local f=a.arm:getStarAttrMapTemp(b,a.arm.star_level_index-1)local h=a.arm:getStarAttrMapTemp(a.arm
.star_rank,a.arm.star_level_index)a.star1:setStarNum(b)a.star2:setStarNum(d)local i={1,4,5,9}local j=0 a.attr_add={}for k=1,4
do local l=i[k]local m,n=f[l],h[l]local o=g.databaseManager.affixReader:getName(l)if n>0 then j=j+1 local p=a[string.format(
"label_attrName%s",j)]local q=a[string.format("label_attrBefore%s",j)]local r=a[string.format("label_attrAfter%s",j)]local s=
a[string.format("label_num%s",j)]local t=a[string.format("image_point%s",j)]local u=a[string.format("image_add%s",j)]p:
setText(o)q:setText(m)r:setText(n)s:setText(0)a.attr_add[j]=n-m end end for v=j+1,4 do local w=a[string.format(
"label_attrName%s",v)]local x=a[string.format("label_attrBefore%s",v)]local y=a[string.format("label_attrAfter%s",v)]local z=
a[string.format("label_num%s",v)]local A=a[string.format("image_point%s",v)]local B=a[string.format("image_add%s",v)]w:
setVisible(false)x:setVisible(false)y:setVisible(false)z:setVisible(false)A:setVisible(false)B:setVisible(false)end end _B(_M
,"updateValueDefault",8127,"playAction",7996,"addArmatureFirst",6782,"addArmatureShadow",7802,"addArmature",7773,"getName",
347,"clear",1897)end)_R("game/modules/armRed/ArmToRedOkPanel",function(...)module(...,_SM
"arm.component.AwakeArmAdvanceOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RM"armRed.ArmRedProxy"
chongwushengxingTX_juanzhou="common/chongwushengxingTX_juanzhou"hongzhuangTX_xishou="common/hongzhuangTX_xishou"
hongzhuangTX_fire="common/hongzhuangTX_fire"_B(_M,"loadRes",3688,"removeRes",3689,"playEffect",8058,"addArmatureShadow",2,
"addArmatureFirst",6827,"addArmature",7957,"_creatImage",2135)function parseArgs(a,b)a.arm=b["arm"]a.id_before=b["id_before"]
a.callback=b["callback"]a.record=g.itemFactory:getRecord(a.id_before)a.proxy=ArmRedProxy:ins()end function updateValue(a)a.
haveGift=false a.panel_gift:setVisible(false)a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,
"word/public_word_shenghongchenggong"))local b=a.arm["star_level"]a.labelName1:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a.record["quality"])))a.labelName2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm[
"dbItem"]["quality"])))a.labelName1:setText(a.record["name"])a.labelName2:setText(a.arm["dbItem"]["name"])a.attr_add={}for c=
1,4 do local d=a[string.format("label_attrName%s",c)]local e=a[string.format("label_attrBefore%s",c)]local f=a[string.format(
"label_attrAfter%s",c)]local h=a[string.format("label_num%s",c)]local i=a[string.format("image_point%s",c)]local j=a[string.
format("image_add%s",c)]if(c==1)then if(ArmConst.isAwake(a.arm["type"]))then d:setText(lang("arm_15"))e:setText(a.arm[
"progress_level"])local k=math.min(a.proxy.redJewel_progress_lv_init,a.arm["progress_level"])f:setText(k)else d:setText(lang(
"armRed_7"))e:setText(a.arm["reinforce_level"])f:setText(a.arm["reinforce_level"])end h:setVisible(false)i:setVisible(false)j
:setVisible(false)else local l=c-1 local m=a:getAttr(a.record,l)if(m)then d:setText(g.databaseManager.affixReader:getRowById(
m[1])["display_name"]..":")local n=m[2]e:setText(g.databaseManager.affixReader:getShowValue(m[1],m[2]))local o=a:getAttr(a.
arm["dbItem"],l)local p=o[2]f:setText(g.databaseManager.affixReader:getShowValue(o[1],o[2]))h:setText(0)a.attr_add[c]=p-n
else d:setVisible(false)e:setVisible(false)f:setVisible(false)h:setVisible(false)i:setVisible(false)j:setVisible(false)end
end end end _B(_M,"getAttr",7528,"close",2268)function getName(a)return g.panelNameConst.armToRedOkPanel end end)_R(
"game/modules/armRed/ArmToRedPanel",function(...)module(...,_SU"BasePanel",_PS)BaseItemSlot=_RU"slot.BaseItemSlot"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmRedProxy=_RM"armRed.ArmRedProxy"UIEffectUtil=_RU"UIEffectUtil"ArmConst=_RC
"ArmConst"_B(_M,"ctor",6134,"regNote",1430,"removeNote",841,"onBagChange",136,"clear",1687,"loadRes",1701,"removeRes",1708,
"initLayout",8428)function initData(a)a.id_before=a.arm["dbItem"]["id"]a:addArmBg(a.arm["dbItem"]["id"],a.arm["dbItem"][
"red_arm_id"])a:addMaterial()a.label_name1:setText(a.arm["dbItem"]["name"])a.label_name1:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a.arm.dbItem.quality)))local b=g.itemFactory:getRecord(a.arm["dbItem"]["red_arm_id"])a.label_name2:
setText(b["name"])a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.label_zizhi1:setText(a.
arm.dbItem["item_class"])a.label_zizhi2:setText(b["item_class"])a.label_lv:setText(a.arm["reinforce_level"])a.label_lvAfter2:
setText(a.arm["reinforce_level"])local c=a.arm["dbItem"]["base_ids"]local d=a.arm["dbItem"]["grow_ids"]local e=a.arm["dbItem"
]["progress_add"]a["label_name_attr1"]:setText(g.databaseManager.affixReader:getRowById(c[1][1])["display_name"]..":")a[
"label_attr_num1"]:setText(c[1][2]+d[1][2]*(a.arm["reinforce_level"]-1)+a.arm["progress_level"]*e[1][2])a["label_name_attr2"]
:setText(g.databaseManager.affixReader:getRowById(e[2][1])["display_name"]..":")a["label_attr_num2"]:setText(g.
databaseManager.affixReader:getShowValue(e[2][1],a.arm["progress_level"]*e[2][2]))if(e[3])then a["label_name_attr3"]:setText(
g.databaseManager.affixReader:getRowById(e[3][1])["display_name"]..":")a["label_attr_num3"]:setText(g.databaseManager.
affixReader:getShowValue(e[3][1],a.arm["progress_level"]*e[2][2]))else a["label_name_attr3"]:setVisible(false)a[
"label_attr_num3"]:setVisible(false)end local f=b["base_ids"]local h=b["grow_ids"]local i=b["progress_add"]a[
"label_name_attrAfter1"]:setText(g.databaseManager.affixReader:getRowById(f[1][1])["display_name"]..":")a[
"label_attrAfter_num1"]:setText(f[1][2]+h[1][2]*(a.arm["reinforce_level"]-1)+a.arm["progress_level"]*i[1][2])a[
"label_name_attrAfter2"]:setText(g.databaseManager.affixReader:getRowById(i[2][1])["display_name"]..":")a[
"label_attrAfter_num2"]:setText(g.databaseManager.affixReader:getShowValue(i[2][1],a.arm["progress_level"]*i[2][2]))if(i[3])
then a["label_name_attrAfter3"]:setText(g.databaseManager.affixReader:getRowById(i[3][1])["display_name"]..":")a[
"label_attrAfter_num3"]:setText(g.databaseManager.affixReader:getShowValue(i[3][1],a.arm["progress_level"]*i[2][2]))else a[
"label_name_attrAfter3"]:setVisible(false)a["label_attrAfter_num3"]:setVisible(false)end if ArmConst.isAwake(a.arm.type)then
a.label_awake:setVisible(true)end end _B(_M,"createEventTable",6470,"createTabSound",4392,"onPanelIcon",5396,"onPanelTouch",
3165,"addArmBg",6408,"addMaterial",8137,"onButtonExit",143,"onButtonToRed",6110,"getMasterFun",5650,"getMasterLevel",3085,
"getName",348)end)_R("game/modules/armRed/AwakeRedUpgradeStarPanel",function(...)module(...,_SM
"armRed.ArmRedUpgradeStarPanel",_PS)_B(_M,"initLayout",3063,"updateMaterial",8165,"updateGift",6437,"getNextGift",5692,
"onButtonToRed",4488,"onPanelIcon",5940,"showGiftPanel",6832,"getName",355)function _canQuickStar(a,b)local c=a.proxy:isAwakeCanUpgradeStar(a.arm,b)return c end function _sendQuickStar(a,b)local q=require("game.modules.arm.ArmProxy"):ins()local ph=q.hide_awakeAdvanceTip q.hide_awakeAdvanceTip=true a.proxy:sendUpgradeStarAwake(a.arm,b)q.hide_awakeAdvanceTip=ph end end)_R("game/modules/armRed/AwakeToRedPanel",
function(...)module(...,_SM"armRed.ArmToRedPanel",_PS)_B(_M,"regNote",1430,"removeNote",841,"onBagChange",136)function
initLayout(a)super.initLayout(a)a.label_name_attr4:setVisible(true)a.label_attr_num4:setVisible(true)a.label_name_attrAfter4:
setVisible(true)a.label_attrAfter_num4:setVisible(true)a.label_des_1:setText(lang("armRed_14"))a.image_title:loadTexture(
"jsonUI/publicSource/word/public_word_title_zhenbao.png")a.label_name_lv:setText(lang("arm_15"))a.label_name_lvAfter:setText(
lang("arm_15"))local b=a.panel:getUIByName("Label_jewel")b:setVisible(true)g.util.addLabelStroke(b,ccc3(0,0,0))a.panel:
getUIByName("Image_silver"):loadTexture("jsonUI/publicSource/icon/public_icon_gold.png")end function initData(a)a.id_before=a
.arm["dbItem"]["id"]a:addArmBg(a.arm["dbItem"]["id"],a.arm["dbItem"]["red_arm_id"])a:addMaterial()a.label_name1:setText(a.arm
["dbItem"]["name"])a.label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))local b=g.
itemFactory:getRecord(a.arm["dbItem"]["red_arm_id"])a.label_name2:setText(b["name"])a.label_name2:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(b.quality)))a.label_zizhi1:setText(a.arm.dbItem["item_class"])a.label_zizhi2:setText(
b["item_class"])a.label_lv:setText(a.arm["progress_level"])local c=math.min(a.proxy.redJewel_progress_lv_init,a.arm[
"progress_level"])a.label_lvAfter2:setText(c)local d=a.arm["dbItem"]["base_ids"]local e=a.arm["dbItem"]["progress_add"]for f=
1,4 do a["label_name_attr"..f]:setText(g.databaseManager.affixReader:getRowById(d[f][1])["display_name"]..":")a[
"label_attr_num"..f]:setText(g.databaseManager.affixReader:getShowValue(d[f][1],d[f][2]+a.arm["progress_level"]*e[f][2]))end
local h=b["base_ids"]local i=b["progress_add"]for j=1,4 do a["label_name_attrAfter"..j]:setText(g.databaseManager.affixReader
:getRowById(h[j][1])["display_name"]..":")a["label_attrAfter_num"..j]:setText(g.databaseManager.affixReader:getShowValue(h[j]
[1],h[j][2]+c*i[j][2]))end end function addMaterial(a)local b=a.arm["dbItem"]["red_cost"]for c,d in ipairs(b)do local e=g.
itemFactory:getRecord(d[1])a["slot"..c]:addContent(d[1])local f=a.proxy:getAwakeToRedMaterialNum(d[1],a.arm)local h=d[2]a[
string.format("label_icon%s_name",c)]:setText(e["name"])a[string.format("label_icon%s_num",c)]:setText(string.format("%s/%s",
f,h))local i=f<h if(i)then a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xdc,0x37,0x37))else a[string.format(
"label_icon%s_num",c)]:setColor(ccc3(0xff,0xf8,0xd0))end end a.label_cost_num:setText(a.arm["dbItem"]["red_cost_coin"])local
j=g.mainData.userdata.copper<a.arm["dbItem"]["red_cost_coin"]if(j)then a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))else a.
label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))end end _B(_M,"onPanelTouch",3167,"onButtonToRed",7263,"getName",356)end)_R(
"game/modules/armRed/AwakeToRedRecoveryItem",function(...)module(...,_SU"BaseListViewCell",_PS)function setData(a,b)local c=g
.priceIconFactory:createIconById(b[1],b[2],b[3],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a:
addChild(c)c:setPositionX(10)super.setData(a,b)end end)_R("game/modules/armRed/AwakeToRedRecoveryPanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"AwakeToRedRecoveryItem=_RM
"armRed.AwakeToRedRecoveryItem"function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c["arm"]a.redJewel_progress_lv_init=c[
"redJewel_progress_lv_init"]a.callback=c["callback"]a:init()end function init(a)a.panel=g.baseJsonUI:new("UI_redArm_recover")
a:addWidget(a.panel)a.listview=a.panel:getUIByName("ListView_item")a.bt_cancel=a.panel:getUIByName("Button_cancel")a.
bt_confirm=a.panel:getUIByName("Button_confirm")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20
),1,true)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.listview:setDirection(1)a.
_listViewAdapter:regUI(a.listview,AwakeToRedRecoveryItem,130,0,4,110,20)local b=a.redJewel_progress_lv_init+1 local c={}local
d=0 for e=b,a.arm["progress_level"]do local f=a.arm["dbItem"]["progress_item_cost"][e]local h=a.arm["dbItem"][
"progress_item_cost_number"][e]local i,j=f[1],f[2]local k,l=h[1],h[2]c[i]=(c[i]or 0)+k c[j]=(c[j]or 0)+l local m=a.arm[
"dbItem"]["progress_copper_cost"][e]d=d+m end local n={}for o,p in pairs(c)do local q={g.priceTypeConst.ITEM,o,p}table.
insert(n,q)end table.insert(n,{g.priceTypeConst.COPPER,0,d})a:setListViewPos(n)a._listViewAdapter:resetData(n)end _B(_M,
"setListViewPos",6295)function createTabEvent(a)local b={}b["Button_cancel"]=function()a:close()end b["Button_confirm"]=
function()a.callback()a:close()end return b end _B(_M,"createTabSound",3342)function getName(a)return g.panelNameConst.
awakeToRedRecoveryPanel end end)_R("game/modules/armRed/SpiritToRedOkPanel",function(...)module(...,_SM
"armEvolve.ArmEvolveOkPanel",_PS)ArmRedProxy=_RM"armRed.ArmRedProxy"_B(_M,"addArmature",7957,"_creatImage",2135)function
parseArgs(a,b)a.arm=b["arm"]a.id_before=b["id_before"]a.callback=b["callback"]a.attrs=b["attrs"]a.gift_id=b["gift"]a.record=g
.itemFactory:getRecord(a.id_before)a.proxy=ArmRedProxy:ins()end function updateValue(a)a.haveGift=a.gift_id~=nil a.panel_gift
:setVisible(a.haveGift)if a.haveGift then local b=g.databaseManager.herogiftReader:getRowById(a.gift_id)a.label_unlock:
setText(b["name"])a.label_des:setText(" ")a.des=b["des"]end a.title:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicSource,"word/public_word_tupochenggong"))local c=a.arm["star_level"]a.labelName1:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a.record["quality"])))a.labelName2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm[
"dbItem"]["quality"])))a.labelName1:setText(a.record["name"])a.labelName2:setText(a.arm["dbItem"]["name"])local d=a.attrs.
before local e=a.attrs.after a.attr_add={}for f=1,4 do local h=a[string.format("label_attrName%s",f)]local i=a[string.format(
"label_attrBefore%s",f)]local j=a[string.format("label_attrAfter%s",f)]local k=a[string.format("label_num%s",f)]local l=a[
string.format("image_point%s",f)]local m=a[string.format("image_add%s",f)]if(f==1)then h:setText(lang("armRed_7"))i:setText(a
.arm["reinforce_level"])j:setText(a.arm["reinforce_level"])k:setVisible(false)l:setVisible(false)m:setVisible(false)else
local n=f-1 local o=d[n]if(o)then h:setText(g.databaseManager.affixReader:getRowById(o[1])["display_name"]..":")local p=o[2]i
:setText(g.databaseManager.affixReader:getShowValue(o[1],o[2]))local q=e[n]local r=q[2]j:setText(g.databaseManager.
affixReader:getShowValue(q[1],q[2]))k:setText(0)a.attr_add[f]=r-p else h:setVisible(false)i:setVisible(false)j:setVisible(
false)k:setVisible(false)l:setVisible(false)m:setVisible(false)end end end end function getName(a)return g.panelNameConst.
spiritToRedOkPanel end _B(_M,"playEffect",7581)end)_R("game/modules/armRed/SpiritToRedPanel",function(...)module(...,_SU
"BasePanel",_PS)BaseItemSlot=_RU"slot.BaseItemSlot"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"SpiritProxy=_RM
"heroSpirit.SpiritProxy"UIEffectUtil=_RU"UIEffectUtil"SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"SpiritUtil=_RM
"heroSpirit.SpiritUtil"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.beforeAttr={}a.afterAttr={}a.arm=c[1]a.callback=c[2]a.proxy=
SpiritProxy:ins()a:loadRes()a:initLayout()a:initData()end _B(_M,"clear",995,"loadRes",1701,"removeRes",1708)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_spirit_toRed")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a
:createTabSound())a:addWidget(a.panel)a.panel_arm1=a.panel:getUIByName("Panel_arm1")a.panel_arm2=a.panel:getUIByName(
"Panel_arm2")a.label_name1=a.panel:getUIByName("Label_name1")a.label_name2=a.panel:getUIByName("Label_name2")a.label_zizhi1=a
.panel:getUIByName("Label_zizhi1")a.label_zizhi2=a.panel:getUIByName("Label_zizhi2")a.panel_icon1=a.panel:getUIByName(
"Panel_icon1")a.panel_icon2=a.panel:getUIByName("Panel_icon2")a.label_icon1_name=a.panel:getUIByName("Label_icon1_name")a.
label_icon2_name=a.panel:getUIByName("Label_icon2_name")a.label_icon1_num=a.panel:getUIByName("Label_icon1_num")a.
label_icon2_num=a.panel:getUIByName("Label_icon2_num")a.label_lv=a.panel:getUIByName("Label_lv")a.label_lvAfter2=a.panel:
getUIByName("Label_lvAfter2")a.label_name_lv=a.panel:getUIByName("Label_name_lv")a.label_name_lvAfter=a.panel:getUIByName(
"Label_name_lvAfter")a.label_name_attr1=a.panel:getUIByName("Label_name_attr1")a.label_attr_num1=a.panel:getUIByName(
"Label_attr_num1")a.label_name_attr2=a.panel:getUIByName("Label_name_attr2")a.label_attr_num2=a.panel:getUIByName(
"Label_attr_num2")a.label_name_attr3=a.panel:getUIByName("Label_name_attr3")a.label_attr_num3=a.panel:getUIByName(
"Label_attr_num3")a.label_name_attr4=a.panel:getUIByName("Label_name_attr4")a.label_attr_num4=a.panel:getUIByName(
"Label_attr_num4")a.label_name_attrAfter1=a.panel:getUIByName("Label_name_attrAfter1")a.label_attrAfter_num1=a.panel:
getUIByName("Label_attrAfter_num1")a.label_name_attrAfter2=a.panel:getUIByName("Label_name_attrAfter2")a.label_attrAfter_num2
=a.panel:getUIByName("Label_attrAfter_num2")a.label_name_attrAfter3=a.panel:getUIByName("Label_name_attrAfter3")a.
label_attrAfter_num3=a.panel:getUIByName("Label_attrAfter_num3")a.label_name_attrAfter4=a.panel:getUIByName(
"Label_name_attrAfter4")a.label_attrAfter_num4=a.panel:getUIByName("Label_attrAfter_num4")a.label_cost_num=a.panel:
getUIByName("Label_cost_num")a.panel_cost=a.panel:getUIByName("Panel_cost")a.button_toRed=a.panel:getUIByName("Button_toRed")
a.button_toRed:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.image_yulan=a.panel:getUIByName("Image_yulan")a.image_title=a.
panel:getUIByName("Image_title")a.slot1=BaseItemSlot:new()a.slot1:regUi(a.panel_icon1)a.slot2=BaseItemSlot:new()a.slot2:
regUi(a.panel_icon2)UIEffectUtil:playArmature("shenghongTX_bg_down",nil,ccp(0,0),0,a.panel:getUIByName("Panel_effect"))
UIEffectUtil:playArmature("shenghongTX_bg_up",nil,ccp(0,0),0,a.panel:getUIByName("Panel_effect"))a.panel:getUIByName(
"Image_zizhi1"):setVisible(false)a.panel:getUIByName("Image_zizhi2"):setVisible(false)a.label_name_attr4:setVisible(false)a.
label_attr_num4:setVisible(false)a.label_name_attrAfter4:setVisible(false)a.label_attrAfter_num4:setVisible(false)end
function initData(a)a.id_before=a.arm["dbItem"]["id"]a:addArmBg(a.arm["dbItem"]["id"],a.arm["dbItem"]["red_arm_id"])a:
addMaterial()a.label_name1:setText(a.arm["dbItem"]["name"])a.label_name1:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a.arm.dbItem.quality)))local b=g.itemFactory:getRecord(a.arm["dbItem"]["red_arm_id"])a.label_name2:
setText(b["name"])a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.label_zizhi1:setText(a.
arm.dbItem["quality"])a.label_zizhi2:setText(b["quality"])a.label_lv:setText(a.arm["reinforce_level"])a.label_lvAfter2:
setText(a.arm["reinforce_level"])local c=SpiritUtil.calculateAttr(a.arm["dbItem"],a.arm.reinforce_level,a.arm.progress_level)
a.beforeAttr=c for d=1,3 do if c[d]then a["label_name_attr"..d]:setText(g.databaseManager.affixReader:getRowById(c[d][1])[
"display_name"]..":")a["label_attr_num"..d]:setText(c[d][2])else a["label_name_attr"..d]:setVisible(false)a["label_attr_num"
..d]:setVisible(false)end end local e=SpiritUtil.calculateAttr(g.itemFactory:getRecord(a.arm["dbItem"]["red_arm_id"]),a.arm.
reinforce_level,a.arm.progress_level)a.afterAttr=e for f=1,3 do if e[f]then a["label_name_attrAfter"..f]:setText(g.
databaseManager.affixReader:getRowById(e[f][1])["display_name"]..":")a["label_attrAfter_num"..f]:setText(e[f][2])else a[
"label_name_attrAfter"..f]:setVisible(false)a["label_attrAfter_num"..f]:setVisible(false)end end end function
createEventTable(a)local b={}b["Button_toRed"]=function()a:onButtonToRed()end b["Button_exit"]=function()a:onButtonExit()end
b["Panel_touch"]=function()a:onPanelTouch()end return b end function createTabSound(a)local b={}b["Button_toRed"]=2 b[
"Button_exit"]=2 b["Panel_touch"]=58 return b end function onPanelIcon(a,b)local c=SpiritUtil.calculateCostByRedLevel(1,a.arm
["dbItem"])local d=c[b]if(d)then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})end end function
onPanelTouch(a)g.moduleManager.open(g.panelNameConst.spiritPopPanel,{tid=a.arm["dbItem"]["red_arm_id"]})end _B(_M,"addArmBg",
6408)function addMaterial(a)local b=SpiritUtil.calculateCostByRedLevel(1,a.arm["dbItem"])for c=1,2 do local d=b[c]if d then
local e=g.itemFactory:getRecord(d[1])a["slot"..c]:addContent(d[1])local f local h=g.itemFactory:getItemTypeByTid(d[1])if g.
itemConsts.ITEM_TYPE_SPIRIT==h then f=a.proxy:getSpiritMaterialNum(d[1],a.arm,true)else f=g.mainData.bagData:getNumByTempId(d
[1])end a[string.format("label_icon%s_name",c)]:setText(e["name"])a[string.format("label_icon%s_num",c)]:setText(string.
format("%s/%s",f,d[2]))local i=f<d[2]if(i)then a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xdc,0x37,0x37))else a[
string.format("label_icon%s_num",c)]:setColor(ccc3(0xff,0xf8,0xd0))end else a["panel_icon"..c]:setVisible(false)end end a.
label_cost_num:setText(a.arm["dbItem"]["red_cost_coin"])local j=g.mainData.userdata.copper<a.arm["dbItem"]["red_cost_coin"]if
(j)then a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))else a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))end end _B(_M,
"onButtonExit",143)function onButtonToRed(a)local b=function()g.moduleManager.open(g.panelNameConst.spiritToRedOkPanel,{arm=a
.arm,id_before=a.id_before,attrs={before=a.beforeAttr,after=a.afterAttr},callback=function(...)end})end a.proxy:sendToRed(a.
arm,function()a:close()b()end)end function getName(a)return g.panelNameConst.spiritToRedPanel end end)_R(
"game/modules/armRed/TreasureRedUpgradeStarPanel",function(...)module(...,_SM"armRed.ArmRedUpgradeStarPanel",_PS)_B(_M,
"initLayout",5268,"updateMaterial",8200,"onButtonToRed",4489,"onPanelIcon",5574,"updateGift",6436,"getNextGift",5692,
"getMasterLevel",3721,"getPlayMasterFun",6551,"showGiftPanel",7125,"getName",496)function _canQuickStar(a,b)return a.proxy:isTreasureCanUpgradeStar(a.arm,b)end function _sendQuickStar(a,b)a.proxy:sendUpgradeStarTreasure(a.arm,b)end end)_R(
"game/modules/armRed/TreasureToRedPanel",function(...)module(...,_SM"armRed.ArmToRedPanel",_PS)function initLayout(a)super.
initLayout(a)a.panel_icon2:setVisible(false)a.panel_icon1:setPositionX(55)a.label_des_1:setText(lang("armRed_10"))a.
image_title:loadTexture("jsonUI/publicSource/word/public_word_title_baowu.png")end function onButtonToRed(a)local b=function(
)g.moduleManager.open(g.panelNameConst.armToRedOkPanel,{arm=a.arm,id_before=a.id_before})end a.proxy:sendToRedTreasure(a.arm,
function()b()a:close()end)end _B(_M,"regNote",1430,"removeNote",841,"onBagChange",136)function getName(a)return g.
panelNameConst.treasureToRedPanel end end)
