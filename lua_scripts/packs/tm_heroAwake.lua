local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _RT=
_P.rt _R("game/game_TM/modules_TM/heroAwake/HeroAwakeOkPanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.heroFormation.component.HeroProgressOkPanel"),_PS)_B(_M,"parseArgs",3227)_BT(_M,"updateValue",8250
)_BT(_M,"getName",416)end)_R("game/game_TM/modules_TM/heroAwake/HeroAwakePanel",function(...)module(...,_SM
"heroAwake.HeroAwakePanel",_PS)HeroAwakeRotateItem=_RT"heroAwake.HeroAwakeRotateItem"ResourcesUI=_RT
"uiModule.ResourcesFreeCombineUI"HeroAwakeUtil=_RT"heroAwake.HeroAwakeUtil"HeroProgressItemSlot=_RT
"heroFormation.component.HeroProgressItemSlot"HeroProgressHeroSlot=_RT"heroFormation.component.HeroProgressHeroSlot"HeroProxy
=_RT"hero.HeroProxy"ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"FormationTipUtil=_RT"heroFormation.FormationTipUtil"
function getMainData(a)return g.mainData_TM end function getPanelConst(a)return g.panelNameConst_TM end function getNoteConst(a)return g.noteConst_TM end _BT(_M,"regNote",1430)_BT(_M,"removeNote",841)function addResourceUI(a,b)if(a._resourcesUI==nil)then a._resourcesUI=ResourcesUI:new()a:addChild(a._resourcesUI)a.
_resourcesUI:regInfo({g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,10031}})end end end)
