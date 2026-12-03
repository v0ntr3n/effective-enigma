module(...,seeall("lib.Class"),package.seeall)
local function _isTMActive(a)
if type(a)=="table"or type(a)=="userdata"then
if a._isTM~=nil then
return a._isTM==true
end
if a.isTM==true then
return true
end
end
local b=rawget(_G,"g")
if type(b)=="table"and b.isTM then
return true
end
if rawget(_G,"IS_IN_TM")then
return true
end
return false
end
local function _resolveTMService(a,b,c)
local d=rawget(_G,"g")
if type(d)~="table"then
return nil
end
if _isTMActive(a)then
local e=d[c]
if e~=nil then
return e
end
end
return d[b]
end
function new(a,...)
return super.new(a,...)
end
function ctor(a,...)
a:registerScriptHandler(function(b)
if b=="enter"then
a:onEnter()
elseif b=="exit"then
a:onExit()
end
end)
end
function onEnter(a)
end
function onExit(a)
end
function createInstance(a)
return CCNode:create()
end
function dispose(a)
a:clearUserData()
end
function initWidgetVariables(a,b)
a.rootPanel=b
local c=g.util:getNodeChildren(b)
for d,e in pairs(c)do
a[d]=b:getUIByName(d)
end
end
function getDbManager(a)
return _resolveTMService(a,"databaseManager","databaseManager_TM")
end
function getMainData(a)
return _resolveTMService(a,"mainData","mainData_TM")
end
function getPriceIconFactory(a)
return _resolveTMService(a,"priceIconFactory","priceIconFactory_TM")
end
function getFloatTipsManager(a)
return _resolveTMService(a,"floatTipsManager","floatTipsManager_TM")
end
function getFullScreenTipsManager(a)
return _resolveTMService(a,"fullScreenTipsManager","fullScreenTipsManager_TM")
end
function getNoteConst(a)
return _resolveTMService(a,"noteConst","noteConst_TM")
end
function getPanelNameConst(a)
return _resolveTMService(a,"panelNameConst","panelNameConst_TM")
end
