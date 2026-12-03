local notificationDic={}
function regNotification(command,callback,instance)
if callback==nil or type(callback)~="function"then
Logger.showFatal("regNotification callback为nil 或者不为类型不为function")
return
end
if(instance==nil)then
Logger.showFatal("regNotification instance为nil")
return
end
local callbackMap=notificationDic[command]
if callbackMap==nil then
callbackMap={arr={},map={}}
notificationDic[command]=callbackMap
end
if callbackMap["map"][instance]==nil then
callbackMap["map"][instance]=callback
table.insert(callbackMap["arr"],1,instance)
else
callbackMap["map"][instance]=callback
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning(string.format("注册了重复的回调,command:%s",tostring(command)))
end
end
end
local function _ensureLazyListeners(command)
local lba=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"]
if lba and lba.ensureNotificationTargets then
lba.ensureNotificationTargets(command)
end
end
function sendNotification(command,data)
_ensureLazyListeners(command)
if notificationDic[command]==nil then return end
local noter={command=command,data=data}
local arr=notificationDic[command]["arr"]
local map=notificationDic[command]["map"]
local temp={}
for key,var in pairs(arr)do
temp[key]=var
end
for i=#temp,1,-1 do
local instance=temp[i]
local cb=map[instance]
if cb then
cb(instance,noter)
end
end
end
function removeNotification(command,instance)
local callbackMap=notificationDic[command]
if callbackMap==nil then return end
local arr=callbackMap["arr"]
local map=callbackMap["map"]
if(map[instance]==nil)then
Logger.showTrace(string.format("移除一个没有注册过的回调,command:%s",command))
return
end
map[instance]=nil
local pos=0
for index,ins in pairs(arr)do
if(ins==instance)then
pos=index
break
end
end
table.remove(arr,pos)
end
function removeAllNotificationByKey(key)
notificationDic[key]=nil
end
function hasNotification(command,instance)
_ensureLazyListeners(command)
if notificationDic[command]==nil then
return false
else
local arr=notificationDic[command]["arr"]
for index,ins in pairs(arr)do
if(ins==instance)then
return true
end
end
end
return false
end
function hasNotificationNumber(command)
_ensureLazyListeners(command)
local callbackMap=notificationDic[command]
if callbackMap==nil then return 0 end
return#callbackMap["arr"]
end
