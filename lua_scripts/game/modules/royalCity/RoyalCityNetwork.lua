module(...,seeall("game.modules.superMap.MapChannelNetworkBase"),package.seeall)
_M=getfenv(1)
RoyalCityConst=require("game.modules.royalCity.RoyalCityConst")
kETClosedEvent="RoyalCityNetwork.onClosed"
_channelTag="RoyalCityNetwork"
_ins=nil
function ins(a)
if not rawget(_M,"_ins")then
rawset(_M,"_ins",(type(a)=="table"and a or _M):new())
end
return rawget(_M,"_ins")
end
function _getClosedNote(a)
return a.RoyalCityConst.NOTE_NETWORKCLOSED
end
