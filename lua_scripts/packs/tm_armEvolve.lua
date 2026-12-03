local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/armEvolve/ArmEvolvePanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemSlot=require("game.game_TM.ui_TM.slot.BaseItemSlot")
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmEvolveProxy=_RT"armEvolve.ArmEvolveProxy"
UIEffectUtil=_RU"UIEffectUtil"
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_is_send=false
arm=nil
_BT(_M,"clear",3161,"ctor",6133)
_B(_M,"loadRes",1701,"removeRes",1708,"initLayout",8288)
function initData(a)
a.id_before=a.arm["dbItem"]["id"]
local b=a.arm["dbItem"]["id"]
local c=a.arm["dbItem"]["upgrade_arm_id"]
a:addArmBg(b,c)
a._lb_name1:setText(a.arm["dbItem"]["name"])
a._lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
local d=g.itemFactory_TM:getRecord(c)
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
_B(_M,"addArmBg",6407)
_BT(_M,"addMaterial",8324)
_B(_M,"bagUpdate",136)
_BT(_M,"evolveHandler",8323,"newArmHandler",3166)
_B(_M,"closeHandler",3071)
_BT(_M,"checkHandler",5397)
_B(_M,"createEventTable",6838,"createTabSound",4877)
_BT(_M,"getName",341) end)
_R("game/game_TM/modules_TM/armEvolve/ArmEvolveProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_cost_arm_tip_tag=nil
_B(_M,"ins",951)
_BT(_M,"ctor",4106)
function getCostArmTipTag(a)return a._cost_arm_tip_tag end
function setCostArmTipTag(a,b)a._cost_arm_tip_tag=b end
_BT(_M,"checkArmFitEvolveCondition",7224,"isArmCanEvolve",8128)
function sendArmEvolve(a,b,c)
local d,e=a:isArmCanEvolve(b,true)
if(d==false)then
return
end
local f=nil
local h=function()
g.network:sendMsg("tmForge.armEvolve",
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
g.moduleManager.open(g.panelNameConst_TM.armEvolveUseItemTip,i)
end
else
h()
end
return true
end
_BT(_M,"onArmEvolve",5588) end)
