local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _RT=_P.rt
_R("game/game_TM/modules_TM/heroUpgrade/HeroUpgradeOkPanel",function(...) module(...,seeall("game.game_TM.modules_TM.heroFormation.component.HeroProgressOkPanel"),_PS)
_B(_M,"parseArgs",5066) _BT(_M,"updateValue",8233)
_BT(_M,"getName",432) end)
_R("game/game_TM/modules_TM/heroUpgrade/HeroUpgradePanel",function(...) module(...,_SM"heroUpgrade.HeroUpgradePanel",_PS)
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
HeroProgressHeroSlot=_RT"heroFormation.component.HeroProgressHeroSlot"
HeroProxy=_RT"hero.HeroProxy"
HeroUpgradeRotateItem=_RT"heroUpgrade.HeroUpgradeRotateItem"
HeroUpgradeUtil=_RT"heroUpgrade.HeroUpgradeUtil"
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
function addResourceUI(a,b)
if(a._resourcesUI==nil)then
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,10029}})
end
end
function updateDes(a)
if(a.heroInfo["quality"]==5)then
a.label_tupojiedian:setText(lang("translate_870"))
a.label_jiediandesc:setText(lang("translate_871"))
elseif(a.heroInfo["quality"]>=6)then
a.label_tupojiedian:setText("")
a.label_jiediandesc:setText("")
end
end end)
