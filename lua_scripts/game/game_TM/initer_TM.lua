local TMContext=require("core.TMContext")
local function initTMBaseLogic()
TMContext.installAllAliases()
end
local function initTMLogicAndStart()
local wasActive=TMContext.isActive()
local ok,err=xpcall(function()
require("game.game_TM.config_TM.ConstConfig")
TMContext.enter()
require("game.game_TM.config_TM.ManagerConfig")
TMContext.enter()
TMContext.withProtectedMainlinePushes(function()
require("game.game_TM.config_TM.DataConfig")
end)
TMContext.enter()
require("game.game_TM.config_TM.UIConfig")
TMContext.enter()
end,debug.traceback)
if not wasActive then
TMContext.exit()
end
if not ok then
error(err,2)
end
end
function exitTimeMachine()
clearTMCache()
end
function clearTMCache()
TMContext.exit()
end
function runTM()
initTMBaseLogic()
initTMLogicAndStart()
end
