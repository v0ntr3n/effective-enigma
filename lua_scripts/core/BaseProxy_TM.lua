module(...,seeall("core.BaseProxy"),package.seeall)
local TMContext=require("core.TMContext")
function toString()
return"BaseProxy_TM"
end
function _getMainData(a)
local b=rawget(_G,"g")
local c=type(b)=="table"and(b.mainData_TM or(TMContext.isActive()and b.mainData))or nil
return(type(c)=="table"or type(c)=="userdata")and c or nil
end
function _getDatabaseManager(a)
local b=rawget(_G,"g")
local c=type(b)=="table"and(b.databaseManager_TM or(TMContext.isActive()and b.databaseManager))or nil
return(type(c)=="table"or type(c)=="userdata")and c or nil
end
function _getNetwork(a)
if type(a.network)=="table"and type(a.network.sendMsg)=="function"then return a.network end
local b=TMContext.get("network")
return(type(b)=="table"and type(b.sendMsg)=="function")and b or nil
end
function _getOpenSwitchData(a)
local b=a:_getMainData()
local c=b and b.openSwitchData or nil
return((type(c)=="table"or type(c)=="userdata")and type(c.isAlreadyOpen)=="function")and c or nil
end
