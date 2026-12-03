module(...,seeall("game.modules.superMap.MapChannelNetworkBase"),package.seeall)
_M=getfenv(1)
kETClosedEvent="SuperMapNetwork.onClosed"
_channelTag="SuperMapNetwork"
_debugDumpBody=true
_ins=nil
function ins(a)
if not rawget(_M,"_ins")then
rawset(_M,"_ins",(type(a)=="table"and a or _M):new())
end
return rawget(_M,"_ins")
end
function _getClosedNote()
return g.superMapConst.CC_NOTE_NETWORKCLOSED
end
