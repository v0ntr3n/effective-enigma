module(...,seeall("lib.Class"),package.seeall)
NONE_LOADING_TYPE=0
DATA_LOADING_TYPE=1
SWITCH_LOADING_TYPE=2
BLANK_LOADING_TYPE=3
MAIN_LOADING_TYPE=4
_ins=nil
function ins(a)
if _ins==nil then _ins=a:new()end
return _ins
end
_mainLoading=nil
_blankLoading=nil
_switchLoading=nil
_dataLoading=nil
_dataLoadingShowCount=nil
_dataLoadingKeyMap=nil
_curLoadingType=nil
function ctor(a)
a._mainLoading=nil
a._blankLoading=nil
a._switchLoading=nil
a._dataLoading=nil
a._dataLoadingShowCount=0
a._dataLoadingKeyMap={}
a:_resetLoadingType(NONE_LOADING_TYPE)
end
function _resetLoadingType(a,b)
a._curLoadingType=b
end
function _checkCanShowLoading(a,b)
return a._curLoadingType<b
end
function showMainLoading(a)
local b=MAIN_LOADING_TYPE
if a:_checkCanShowLoading(b)then
if not a._mainLoading then
a._mainLoading=a._mainLoading or require("game.modules.loading.MainLoading"):new()
a._mainLoading:show()
a:hideSwitchLoading(true)
a:hideBlankLoading()
a:_forceClearDataLoading()
a:_resetLoadingType(b)
end
end
end
function hideMainLoading(a)
if a._mainLoading then
a._mainLoading:hide()
end
a._mainLoading=nil
if a._curLoadingType==MAIN_LOADING_TYPE then
a:_resetLoadingType(NONE_LOADING_TYPE)
end
end
function showBlankLoading(a)
local b=BLANK_LOADING_TYPE
if a:_checkCanShowLoading(b)then
if a._blankLoading==nil then
a._blankLoading=require("game.modules.loading.BlankLoading"):new()
a._blankLoading:show()
a:hideSwitchLoading()
a:_forceClearDataLoading()
a:_resetLoadingType(b)
end
end
end
function hideBlankLoading(a)
if a._blankLoading then
a._blankLoading:hide()
end
a._blankLoading=nil
if a._curLoadingType==BLANK_LOADING_TYPE then
a:_resetLoadingType(NONE_LOADING_TYPE)
end
end
function showSwitchLoading(a,b)
local c=SWITCH_LOADING_TYPE
if a:_checkCanShowLoading(c)then
if a._switchLoading==nil then
a._switchLoading=require("game.modules.loading.SwitchLoading"):new()
a._switchLoading:show(b)
a:_forceClearDataLoading()
a:_resetLoadingType(c)
else
a._switchLoading:addHeCbFunc(b)
end
else
if a._switchLoading~=nil then
a._switchLoading:addHeCbFunc(b)
elseif b then b()end
end
end
function hideSwitchLoading(a,b)
if a._switchLoading then
a._switchLoading:hide(b)
a:_resetLoadingType(NONE_LOADING_TYPE)
end
a._switchLoading=nil
end
function showDataLoading(a,b)
local c=DATA_LOADING_TYPE
if a._curLoadingType~=c and(not a:_checkCanShowLoading(c))then
return
end
if b then
a:_addLoadingKey(b)
else
a._dataLoadingShowCount=a._dataLoadingShowCount+1
end
if not a._dataLoading then
a._dataLoading=require("game.modules.loading.DataLoading"):new()
a._dataLoading:show()
a:_resetLoadingType(c)
end
end
function hideDataLoading(a,b)
if a._curLoadingType~=DATA_LOADING_TYPE then return end
if b then
a:_delLoadingKey(b)
else
a._dataLoadingShowCount=a._dataLoadingShowCount-1
end
if a._dataLoadingShowCount<=0 and a:_checkHasLoadingKey()==false then
a:_forceClearDataLoading()
end
end
function _addLoadingKey(a,b)
local c=a._dataLoadingKeyMap[b]
if c then
a._dataLoadingKeyMap[b]=c+1
else
a._dataLoadingKeyMap[b]=1
end
end
function _delLoadingKey(a,b)
local c=a._dataLoadingKeyMap[b]
if c then
a._dataLoadingKeyMap[b]=c-1
if a._dataLoadingKeyMap[b]==0 then
a._dataLoadingKeyMap[b]=nil
end
end
end
function _checkHasLoadingKey(a)
if a._dataLoadingKeyMap==nil then return false end
for b,c in pairs(a._dataLoadingKeyMap)do
if c and c>0 then return true end
end
return false
end
function _forceClearDataLoading(a)
a._dataLoadingShowCount=0
a._dataLoadingKeyMap={}
if a._dataLoading then
if a._dataLoading and type(a._dataLoading.hide)=='function' then a._dataLoading:hide() end
end
a._dataLoading=nil
a:_resetLoadingType(NONE_LOADING_TYPE)
end
function showReconnectLoading(a)
if(a._reconnectLoading)then
return
end
if(a._curLoadingType==NONE_LOADING_TYPE)then
a._reconnectLoading=require("game.modules.loading.ReconnectLoading"):new()
a._reconnectLoading:show()
end
end
function hideReconnectLoading(a)
if a._reconnectLoading then
a._reconnectLoading:hide()
a._reconnectLoading=nil
end
end
function checkHasAnyLoading(a)
return a._curLoadingType and a._curLoadingType~=NONE_LOADING_TYPE
end
