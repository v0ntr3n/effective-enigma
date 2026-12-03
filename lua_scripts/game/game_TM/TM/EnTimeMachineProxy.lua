module(...,seeall("lib.Class"),package.seeall)
local TMContext=require("core.TMContext")
TMContext.installAllAliases()
TimeMachineProxy=require("game.game_TM.TM.TimeMachineProxy")
MainProxy=require("game.game_TM.modules_TM.main.MainProxy")
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
super.ctor(a)
a:loadTM()
a.tmProxy=TimeMachineProxy:ins()
end
function loadTM(a)
require("game.game_TM.initer_TM")
runTM()
end
function unloadTM(a)
TMContext.exit()
end
function openTMMainScene(a)
if not TMContext.isActive()then
TMContext.enter()
end
local b=TMContext.getMain("mainData")or g.mainData
local c=b and b.timeMachineData or nil
local d=function(b)
if b["ret"]=="not_open"then
TMContext.exit()
g.alertSuspend:showAlert(lang("ui_1718"))
elseif b["ret"]=="no_user"then
if c and c:isTmWorldChampionShowTime()then
TMContext.exit()
g.alertSuspend:showAlert(lang("translate_4325"))
return
end
g.moduleManager.open(g.panelNameConst_TM.selectHeroPanel)
elseif b["ret"]=="show_world_champion"then
g.mainData_TM.worldChampionData:setShowStage(true)
g.mainData_TM.userdata:parseData(b)
g.mainData_TM.userdata.isok=true
if c then
c.is_init_tm=true
end
a:tmShowStage()
else
if b["ret"]~="isok"then
g.mainData_TM.userdata:parseData(b)
g.mainData_TM.userdata.isok=true
if c then
c.is_init_tm=true
end
end
g.loadingManager:showMainLoading()
a.tmProxy:checkDataAvialable(function(...)
local a=(g.sceneNameConst and g.sceneNameConst.mainScene_TM)
or"game.game_TM.modules_TM.main.MainScene"
g.moduleManager.open(a,{},true)
end)
end
end
if c and c:isTmWorldChampionShowTime()then
a:enter(d)
elseif g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.isok then
d({ret="isok"})
else
a:enter(d)
end
end
function tmShowStage(a)
a.tmProxy:checkDataAvialable(function(...)
a.proxy=MainProxy:ins()
a.proxy:checkDataAvialable(function(...)
EnWorldChampionProxy=require("game.game_TM.modules_TM.worldChampion.EnWorldChampionProxy"):ins()
if not g.mainData_TM.worldChampionData:contestIsOpen()and g.mainData_TM.worldChampionData:getShowStage()then
EnWorldChampionProxy:enterEndPanel(true)
else
EnWorldChampionProxy:enterPanel(true)
end
end)
end)
end
function enter(a,b)
local c=function(a,c)b(a,c)end
local d=TMContext.get("network")or g.network
d:sendMsg(g.netConst_TM.CS_USER_ENTER,c)
end
