local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/armEvolve/ArmEvolveOkPanel",function(...) module(...,_SM"arm.component.AwakeArmAdvanceOkPanel",_PS)
ArmConst=_RC"ArmConst"
ArmEvolveProxy=_RM"armEvolve.ArmEvolveProxy"
chongwushengxingTX_juanzhou="common/chongwushengxingTX_juanzhou"
hongzhuangTX_xishou="common/hongzhuangTX_xishou"
hongzhuangTX_fire="common/hongzhuangTX_fire"
_B(_M,"loadRes",3688,"removeRes",3689,"playEffect",8058,"addArmatureShadow",2,"addArmatureFirst",6827,"addArmature",7957,"_creatImage",2135)
function parseArgs(a,b)
a.arm=b["arm"]
a.id_before=b["id_before"]
a.callback=b["callback"]
a.record=g.itemFactory:getRecord(a.id_before)
end
function updateValue(a)
a.haveGift=false
a.panel_gift:setVisible(false)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_jinhuachenggong"))
local b=a.arm["star_level"]
a.labelName1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.record["quality"])))
a.labelName2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm["dbItem"]["quality"])))
a.labelName1:setText(a.record["name"])
a.labelName2:setText(a.arm["dbItem"]["name"])
a.attr_add={}
for c=1,4 do
local d=a[string.format("label_attrName%s",c)]
local e=a[string.format("label_attrBefore%s",c)]
local f=a[string.format("label_attrAfter%s",c)]
local h=a[string.format("label_num%s",c)]
local i=a[string.format("image_point%s",c)]
local j=a[string.format("image_add%s",c)]
if(c==1)then
d:setText(lang("armRed_7"))
e:setText(a.arm["reinforce_level"])
f:setText(a.arm["reinforce_level"])
h:setVisible(false)
i:setVisible(false)
j:setVisible(false)
else
local k=c-1
local l=a:getAttr(a.record,k)
if(l)then
d:setText(g.databaseManager.affixReader:getRowById(l[1])["display_name"]..":")
local m=l[2]
e:setText(g.databaseManager.affixReader:getShowValue(l[1],l[2]))
local n=a:getAttr(a.arm["dbItem"],k)
local o=n[2]
f:setText(g.databaseManager.affixReader:getShowValue(n[1],n[2]))
h:setText(0)
a.attr_add[c]=o-m
else
d:setVisible(false)
e:setVisible(false)
f:setVisible(false)
h:setVisible(false)
i:setVisible(false)
j:setVisible(false)
end
end
end
end
_B(_M,"getAttr",7528,"close",2271)
function getName(a)return g.panelNameConst.armEvolveOkPanel end end)
_R("game/modules/armEvolve/ArmEvolvePanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemSlot=_RU"slot.BaseItemSlot"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmEvolveProxy=_RM"armEvolve.ArmEvolveProxy"
UIEffectUtil=_RU"UIEffectUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_is_send=false
arm=nil
_B(_M,"clear",3161,"ctor",6133,"loadRes",1701,"removeRes",1708,"initLayout",8288)
function initData(a)
a.id_before=a.arm["dbItem"]["id"]
local b=a.arm["dbItem"]["id"]
local c=a.arm["dbItem"]["upgrade_arm_id"]
a:addArmBg(b,c)
a._lb_name1:setText(a.arm["dbItem"]["name"])
a._lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
local d=g.itemFactory:getRecord(c)
a._lb_name2:setText(d["name"])
a._lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a._lb_class1:setText(a.arm.dbItem["item_class"])
a._lb_class2:setText(d["item_class"])
local e=a.arm["dbItem"]["base_ids"]
local f=a.arm["dbItem"]["grow_ids"]
local h=a.arm["dbItem"]["progress_add"]
a["_lb_attr_name1"]:setText(g.databaseManager.affixReader:getRowById(e[1][1])["display_name"]..":")
a["_lb_attr1"]:setText(e[1][2]+f[1][2]*(a.arm["reinforce_level"]-1)+a.arm["progress_level"]*h[1][2])
a["_lb_attr_name2"]:setText(g.databaseManager.affixReader:getRowById(h[2][1])["display_name"]..":")
a["_lb_attr2"]:setText(g.databaseManager.affixReader:getShowValue(h[2][1],a.arm["progress_level"]*h[2][2]))
for i=3,4 do
if h[i]then
a["_lb_attr_name"..i]:setText(g.databaseManager.affixReader:getRowById(h[i][1])["display_name"]..":")
a["_lb_attr"..i]:setText(g.databaseManager.affixReader:getShowValue(h[i][1],a.arm["progress_level"]*h[i][2]))
else
a["_lb_attr_name"..i]:setVisible(false)
a["_lb_attr"..i]:setVisible(false)
end
end
local j=d["base_ids"]
local k=d["grow_ids"]
local l=d["progress_add"]
a["_lb_after_attr_name1"]:setText(g.databaseManager.affixReader:getRowById(j[1][1])["display_name"]..":")
a["_lb_after_attr1"]:setText(j[1][2]+k[1][2]*(a.arm["reinforce_level"]-1)+a.arm["progress_level"]*l[1][2])
a["_lb_after_attr_name2"]:setText(g.databaseManager.affixReader:getRowById(l[2][1])["display_name"]..":")
a["_lb_after_attr2"]:setText(g.databaseManager.affixReader:getShowValue(l[2][1],a.arm["progress_level"]*l[2][2]))
for m=3,4 do
if l[m]then
a["_lb_after_attr_name"..m]:setText(g.databaseManager.affixReader:getRowById(l[m][1])["display_name"]..":")
a["_lb_after_attr"..m]:setText(g.databaseManager.affixReader:getShowValue(l[m][1],a.arm["progress_level"]*l[m][2]))
else
a["_lb_after_attr_name"..m]:setVisible(false)
a["_lb_after_attr"..m]:setVisible(false)
end
end
a:addMaterial()
end
_B(_M,"addArmBg",6407,"addMaterial",8324,"bagUpdate",136,"evolveHandler",8323,"newArmHandler",3166,"closeHandler",3071,"checkHandler",5397,"createEventTable",6838,"createTabSound",4877,"getName",341) end)
_R("game/modules/armEvolve/ArmEvolveProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_cost_arm_tip_tag=nil
_B(_M,"ins",951,"ctor",4106)
function getCostArmTipTag(a)return a._cost_arm_tip_tag end
function setCostArmTipTag(a,b)a._cost_arm_tip_tag=b end
_B(_M,"checkArmFitEvolveCondition",7224,"isArmCanEvolve",8128)
function sendArmEvolve(a,b,c)
local d,e=a:isArmCanEvolve(b,true)
if(d==false)then
return
end
local f=nil
local h=function()
g.network:sendMsg("forge.armEvolve",
function(d,e)
a:onArmEvolve(d,e,b,c)
end,
{b.id,f})
end
if e then
f={e["id"],e["cost_num"]}
if not a._cost_arm_tip_tag then
local i={}
i["info"]=e
i["sure_call"]=h
g.moduleManager.open(g.panelNameConst.armEvolveUseItemTip,i)
end
else
h()
end
return true
end
_B(_M,"onArmEvolve",5588) end)
_R("game/modules/armEvolve/ArmEvolveUseItemTip",function(...) module(...,_SU"BasePanel",_PS)
ArmEvolveProxy=_RM"armEvolve.ArmEvolveProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=ArmEvolveProxy:ins()
a._info=c["info"]
a.callback=c["sure_call"]
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_armAndTreasure_Tips")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.panel:getUIByName("Label_tGmdj"):setText(lang("translate_1604"))
a.image_gou=a.panel:getUIByName("Image_gou")
a.image_gou:setVisible(a._proxy:getCostArmTipTag())
a.label_tip2=a.panel:getUIByName("Label_tips2")
a.label_tip3=a.panel:getUIByName("Label_tips3")
a.label_num=a.panel:getUIByName("Label_num")
a.label_tip2:setText(string.format(lang("translate_1605"),a._info["less_name"],a._info["cost_num"],a._info["name"]))
local b=Label:create()
b:setFontSize(22)
b:setColor(ccc3(0x2f,0xf1,0x35))
b:setAnchorPoint(ccp(0.5,0.5))
b:setText(lang("translate_1606"))
a.label_tip2:getParent():addChild(b)
if(a._info["rate"]>1)then
a.label_tip3:setVisible(true)
a.label_tip3:setText(string.format(lang("translate_1607"),a._info["rate"],a._info["less_name"],a._info["name"]))
a.label_num:setVisible(true)
a.label_num:setText(string.format("%s/%s",a._info["num"],a._info["cost_num"]))
b:setPosition(ccp(295,80))
else
a.label_tip3:setVisible(false)
a.label_num:setVisible(false)
b:setPosition(ccp(295,40))
end
a:setOutSideClose(true)
end
function onImage(a)
AudioEngine.playEffectByID(65)
a._proxy:setCostArmTipTag(not a._proxy:getCostArmTipTag())
a.image_gou:setVisible(a._proxy:getCostArmTipTag())
end
_B(_M,"createEventTable",5459,"createTabSound",2278)
function getName(a)return g.panelNameConst.armEvolveUseItemTip end end)
