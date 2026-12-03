module(...,seeall("lib.Class"),package.seeall)
time_enterBackground=nil
init_finish=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function init(a)
if(a.init_finish==nil)then
regNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a.onEnterBackground,a)
regNotification(g.noteConst.NOTE_BACKTO_GAME,a.onEnterForeground,a)
a.init_finish=true
end
end
function onEnterBackground(a)
print("ForegroundBackgroundUtil onEnterBackground")
a.time_enterBackground=os.time()
end
function onEnterForeground(a)
print("ForegroundBackgroundUtil onEnterForeground")
if(a.time_enterBackground)then
local b=os.time()
if(g.openTest==false)then
g.alertSuspend:showAlert(string.format(lang("translate_752"),b-a.time_enterBackground))
end
if(b-a.time_enterBackground>3600)then
local c=require(g.panelNameConst.reconnectPanel):new()
c:setTouchPriority(-99999)
g.layerManager.loadingLayer:addChild(c)
end
end
end
