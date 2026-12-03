module(...,package.seeall)
function fix_removeAllNotification(a,b,...)
removeAllNotificationByKey("fightPauseViewBack")
removeAllNotificationByKey("showFightPauseView")
end
function fix_addLogicNotification(a,b,...)
b:_addBackKeyClickNote()
regNotification("fightPauseViewBack",b._addBackKeyClickNote,b)
regNotification("showFightPauseView",b._removeBackKeyClickNote,b)
end
function fix_removeLogicNotification(a,b,...)
b:_removeBackKeyClickNote()
removeNotification("fightPauseViewBack",b)
removeNotification("showFightPauseView",b)
end
function _removeBackKeyClickNote(a)
if hasNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)then removeNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)end
if hasNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)then removeNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)end
end
function _addBackKeyClickNote(a)
if not hasNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)then regNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a.keyBackHandler,a)end
if not hasNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)then regNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a.onBacktoGame,a)end
end
function addFun_addBackKeyClickNote(a,b,...)
b._addBackKeyClickNote=function(a)
if not hasNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)then regNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a.keyBackHandler,a)end
if not hasNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)then regNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a.onBacktoGame,a)end
end
end
function addFun_removeBackKeyClickNote(a,b,...)
b._removeBackKeyClickNote=function(a)
if hasNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)then removeNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)end
if hasNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)then removeNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)end
end
end
function add_keyBackHandler_fun(a,b,...)
b.keyBackHandler=function(a,b)
if b.data=="backClicked"then
if a.menulayer then
local c=a.menulayer.view
if c and c.pauseBtn:isVisible()==true then
a.menulayer:pauseHandler()
end
end
end
end
end
function addFun_onBacktoGame(a,b,...)
b.onBacktoGame=function(a,b)
if a.menulayer then
local c=a.menulayer.view
if c and c.pauseBtn:isVisible()==true then
a.menulayer:pauseHandler()
end
end
end
end
