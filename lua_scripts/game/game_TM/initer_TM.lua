local TMContext=require("core.TMContext")
local function initTMBaseLogic()
TMContext.installAllAliases()
end
local function initTMLogicAndStart()
require("game.game_TM.config_TM.ConstConfig")
require("game.game_TM.config_TM.DataConfig")
require("game.game_TM.config_TM.ManagerConfig")
require("game.game_TM.config_TM.UIConfig")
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
TMContext.enter()
end
