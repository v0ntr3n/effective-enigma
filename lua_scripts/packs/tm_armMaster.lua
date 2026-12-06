local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/armMaster/ArmMasterPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmItem=_RT"armMaster.component.ArmItem"
ArmConst=_RC"ArmConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
slot2Arm=_RC"HeroConst".slot2Arm
heroInfo=nil
master_id=nil
next_minLevel=nil
des={lang("armMaster_9"),
lang("armMaster_10"),
lang("armMaster_11"),
lang("armMaster_12")}
_B(_M,"ctor",4959)
_BT(_M,"regNote",3450,"removeNote",2373)
_B(_M,"update",1903,"initLayout",8283,"updateRp",6097,"_creatRedPoint",6027,"clear",166,"cellCreater",5682,"_getMasterId",661)
function _onTouch(a,b)
local c=nil
if(a.master_id==5)then
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_89))then
if(ArmConst.isArm(b["type"])and b["dbItem"]["quality"]==6)then
local d=function()a:update()end
end
end
return
elseif(a.master_id==1 or a.master_id==3)then
c=ArmConst.OP_STRENGTH
g.moduleManager.open(g.panelNameConst_TM.armExtMain,{b,c,["show_page_armMaster"]=true})
elseif(a.master_id==2 or a.master_id==4 or a.master_id==8 or a.master_id==11)then
c=ArmConst.OP_PROGRESS
g.moduleManager.open(g.panelNameConst_TM.armExtMain,{b,c,["show_page_armMaster"]=true})
end
end
_B(_M,"initTabButtons",8420)
_BT(_M,"isAllArmFull",5094,"isAllStarAllFull",5598,"isAllTreasureFull",5095,"isAllStarTreasureFull",5599,"isAllAwakeFull",4542)
_B(_M,"setTabBtnListVisible",2306,"onButtonBan",2)
title_str={lang("armMaster_30"),lang("armMaster_31"),lang("armMaster_32"),lang("armMaster_33"),lang("armMaster_34"),lang("armMaster_55"),
nil,lang("armMaster_33"),lang("translate_1099"),lang("translate_1099"),lang("armMaster_33"),lang("translate_1099"),nil,lang("translate_1823"),lang("translate_1823")}
tip_str={lang("armMaster_35"),lang("armMaster_36"),lang("armMaster_37"),lang("armMaster_38"),lang("armMaster_39"),lang("armMaster_56"),
nil,lang("armMaster_36"),nil,nil,lang("armMaster_38")}
level_str={lang("armMaster_40"),lang("armMaster_41"),lang("armMaster_42"),lang("armMaster_43"),lang("armMaster_44"),lang("armMaster_57"),
nil,lang("translate_1100"),lang("translate_1101"),lang("translate_1102"),lang("translate_1103"),lang("translate_1104"),nil,lang("translate_1824"),lang("translate_2020")}
notice_str={lang("armMaster_45"),lang("armMaster_46"),lang("armMaster_47"),lang("armMaster_48"),lang("armMaster_49"),lang("armMaster_58")}
levelRequire_str={lang("armMaster_50"),lang("armMaster_51"),lang("armMaster_52"),lang("armMaster_53"),lang("armMaster_54"),lang("armMaster_59"),
nil,lang("translate_1105"),lang("translate_1106"),lang("translate_1108"),lang("translate_1107"),lang("translate_1109"),nil,lang("translate_1825"),lang("translate_2021")}
_BT(_M,"onButtonHandler",8120)
_BT(_M,"getArmsByMasterId",7776,"getMasterLevel",7132)
_B(_M,"createEventTable",533)
function setArms(a,b)a.listView:resetData(b)end
_BT(_M,"setAttr",8213)
function getName(a)return g.panelNameConst_TM.armMaster end end)
