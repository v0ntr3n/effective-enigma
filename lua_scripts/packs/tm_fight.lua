local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/fight/scene/ClanBattleBossFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",4504,"showFightBeginIcon",6534,"removeFightBeginUI",4270)
function closeHandler(a)super.closeHandler(a)a:settlement()end
function fightSuccess(a,b)a:settlement(b,1)end
function fightFailed(a,b)a:settlement(b,2)end
function fightDraw(a,b)a:settlement(b,3)end
function fightTimeout(a,b)a:settlement(b,4)end
function settlement(a,b,c)
if a.fightType==1 then
local d=b.fightReport
a._proxy:challengeFightEndCallback(c,d)
else
a._proxy.tBattleCB(c)
end
end
function settlement(a,b,c)
if a.fightType==1 then
local d=b.fightReport
a._proxy:challengeFightEndCallback(c,d)
else
a._proxy.tBattleCB(c)
end
end
function closeHandler(a)super.closeHandler(a)g.moduleManager.backScene()end
_BT(_M,"getName",505) end)
