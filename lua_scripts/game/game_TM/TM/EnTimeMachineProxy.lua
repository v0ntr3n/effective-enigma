module(...,seeall("lib.Class"),package.seeall)local TMContext=require("core.TMContext")TMContext.installAllAliases()
TimeMachineProxy=require("game.game_TM.TM.TimeMachineProxy")MainProxy=require("game.game_TM.modules_TM.main.MainProxy")
_ins=nil function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)super.ctor(self)self:loadTM()self.tmProxy=TimeMachineProxy:ins()end
function loadTM(self)require("game.game_TM.initer_TM")runTM()end
function unloadTM(self)TMContext.exit()end
function openTMMainScene(self)local enteredHere=not TMContext.isActive()if enteredHere then TMContext.enter()
end local mainDataRef=TMContext.getMain("mainData")or g.mainData local tmMetaData=mainDataRef and mainDataRef.timeMachineData or nil
local function hideLoadingSafe()if g.loadingManager and type(g.loadingManager.hideMainLoading)=="function"then
pcall(g.loadingManager.hideMainLoading,g.loadingManager)end end local function exitIfAborted()
hideLoadingSafe()if enteredHere and TMContext.isActive()then TMContext.exit()end end local cbFun=function(ret)
if type(ret)~="table"then exitIfAborted()return end if ret["ret"]=="not_open"then hideLoadingSafe()
TMContext.exit()g.alertSuspend:showAlert(lang("ui_1718"))elseif ret["ret"]=="err"or ret["ret"]=="error"then
exitIfAborted()elseif ret["ret"]=="no_user"then if tmMetaData and tmMetaData:isTmWorldChampionShowTime()then
hideLoadingSafe()TMContext.exit()g.alertSuspend:showAlert(lang("translate_4325"))return end local openOk,openRes=xpcall(function()
return g.moduleManager.open(g.panelNameConst_TM.selectHeroPanel)end,debug.traceback)if not openOk or openRes==false then
exitIfAborted()if not openOk and Logger and type(Logger.showError)=="function"then Logger.showError(openRes)
end end elseif ret["ret"]=="show_world_champion"then local ok,err=xpcall(function()g.mainData_TM.worldChampionData:setShowStage(true)
g.mainData_TM.userdata:parseData(ret)g.mainData_TM.userdata.isok=true if tmMetaData then tmMetaData.is_init_tm=true
end self:tmShowStage(exitIfAborted)end,debug.traceback)if not ok then exitIfAborted()if Logger and type(Logger.showError)=="function"then
Logger.showError(err)end end else local ok,err=xpcall(function()if ret["ret"]~="isok"then g.mainData_TM.userdata:parseData(ret)
g.mainData_TM.userdata.isok=true if tmMetaData then tmMetaData.is_init_tm=true end end if g.loadingManager and type(g.loadingManager.showMainLoading)=="function"then
g.loadingManager:showMainLoading()end self.tmProxy:checkDataAvialable(function(...)local openOk,openRes=xpcall(function()
local mainSceneTM=(g.sceneNameConst and g.sceneNameConst.mainScene_TM)or"game.game_TM.modules_TM.main.MainScene"
return g.moduleManager.open(mainSceneTM,{},true)end,debug.traceback)if not openOk or openRes==false then
exitIfAborted()if not openOk and Logger and type(Logger.showError)=="function"then Logger.showError(openRes)
end end end)end,debug.traceback)if not ok then exitIfAborted()if Logger and type(Logger.showError)=="function"then
Logger.showError(err)end end end end if tmMetaData and tmMetaData:isTmWorldChampionShowTime()then local ok,err=xpcall(function()self:enter(cbFun)end,debug.traceback)
if not ok then exitIfAborted()if Logger and type(Logger.showError)=="function"then Logger.showError(err)end
end elseif g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.isok then cbFun({ret="isok"})
else local ok,err=xpcall(function()self:enter(cbFun)end,debug.traceback)if not ok then exitIfAborted()if Logger and type(Logger.showError)=="function"then Logger.showError(err)end
end end end function tmShowStage(self,onAbort)self.tmProxy:checkDataAvialable(function(...)self.proxy=MainProxy:ins()
self.proxy:checkDataAvialable(function(...)local ok,err=xpcall(function()EnWorldChampionProxy=require("game.game_TM.modules_TM.worldChampion.EnWorldChampionProxy"):ins()
if not g.mainData_TM.worldChampionData:contestIsOpen()and g.mainData_TM.worldChampionData:getShowStage()then
EnWorldChampionProxy:enterEndPanel(true)else EnWorldChampionProxy:enterPanel(true)end end,debug.traceback)
if not ok then if type(onAbort)=="function"then onAbort()else if g.loadingManager and type(g.loadingManager.hideMainLoading)=="function"then
pcall(g.loadingManager.hideMainLoading,g.loadingManager)end if TMContext.isActive()then TMContext.exit()
end end if Logger and type(Logger.showError)=="function"then Logger.showError(err)end end end)end)end
function enter(self,cbFun)local callBackFun=function(ret,args)cbFun(ret,args)end local net=TMContext.get("network")or g.network
net:sendMsg(g.netConst_TM.CS_USER_ENTER,callBackFun)end
