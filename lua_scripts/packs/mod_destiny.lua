local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall
_R("game/modules/destiny/components/DestinyItem",function(...) module(...,seeall("lib.Class"),_PS)status=nil data=nil
_B(_M,"ctor",950)
function setData(a,b,c)a.status=b a.data=c end
_B(_M,"setStatus",586) end)
_R("game/modules/destiny/destinyConst/DestinyConst",function(...) module(...,const)
STAR_CLOSE=1
STAR_OPEN=0
REWARD_TYPE_1=1
REWARD_TYPE_2=2
REWARD_TYPE_3=3
REWARD_TYPE_4=4 end)
