module(...,seeall("lib.Class"),package.seeall)
_M=getfenv(1)
_isTM=false
do local lba=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"];if not(lba and lba.isEnabled and lba.isEnabled())then pcall(function()require("game.gamedata.ShopRegistry").installPreloads()end)end end
GameDataRegistry=require("game.gamedata.GameDataRegistry")
function new(self,opts)
local cls=self
local instance=setmetatable({__type="object",list={},_slotByObj={}},{
__index=function(t,k)
local cv=cls[k]
if cv~=nil then return cv end
local lba=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"]
local creating=rawget(t,"_creating")
if type(k)=="string"and not rawget(t,"_constructing")and not rawget(t,"_disposed")
and not(creating and creating[k])
and not(lba and lba.isSuppressed and lba.isSuppressed())then
local desc=GameDataRegistry.getSlotDescriptor(k,cls._isTM==true)
if desc then
if not creating then creating={};rawset(t,"_creating",creating)end
creating[k]=true
local okCr,created=xpcall(function()return t:creatData(desc.modulePath,k)end,debug.traceback)
creating[k]=nil
if not okCr then error(created,2)end
rawset(t,k,created)
return created
elseif cls._isTM==true and GameDataRegistry.getSlotDescriptor(k,false)then
local tc=package.loaded["core.TMContext"]or package.loaded["core/TMContext"]or rawget(_G,"TMContext")
local mainMd=tc and tc.getMain and tc.getMain("mainData")or nil
if type(mainMd)=="table"and mainMd~=t then
if type(tc.withMainGlobals)=="function"then return tc.withMainGlobals(function()return mainMd[k]end)end
return mainMd[k]
end
end
end
return nil
end,
})
instance:ctor(opts)
return instance
end
function ctor(self,opts)
self.list=self.list or{}
self._slotByObj=self._slotByObj or{}
local isLazy=(type(opts)=="table"and opts.lazy==true)
local slots=GameDataRegistry.getSlots(self._isTM==true)
local gTbl=rawget(_G,"g")
local restoreTM,prevTM,tempKey=false,nil,nil
if type(gTbl)=="table"then
if self._isTM==true then
if not gTbl.isTM then prevTM,gTbl.isTM,restoreTM=gTbl.isTM,true,true end
if gTbl.mainData_TM==nil then gTbl.mainData_TM,tempKey=self,"mainData_TM"end
elseif gTbl.mainData==nil then
gTbl.mainData,tempKey=self,"mainData"
end
end
rawset(self,"_constructing",true)
local ok,err=pcall(function()
if not isLazy then
for i=1,#slots do
local d=slots[i]
if d.eager and rawget(self,d.fieldName)==nil then
rawset(self,d.fieldName,self:creatData(d.modulePath,d.fieldName))
end
end
end
end)
rawset(self,"_constructing",nil)
if restoreTM and type(gTbl)=="table"then gTbl.isTM=prevTM end
if not ok then
if tempKey and type(gTbl)=="table"and gTbl[tempKey]==self then gTbl[tempKey]=nil end
error(err,2)
end
end
function creatData(self,path,fieldName)
local data=require(path):new()
if self._isTM==true and type(data)=="table"and rawget(data,"_isTM")==nil then
local target=data
if getmetatable(data)then
for k,v in pairs(data)do
if type(k)=="table"and type(v)=="table"and v.__type=="object"then target=v;break end
end
end
if target._isTM==nil then rawset(target,"_isTM",true)end
end
table.insert(self.list,data)
if fieldName then self._slotByObj[data]=fieldName end
return data
end
function resetDatas(self)
for _,data in ipairs(self.list)do
if type(data.resetState)=="function"then data:resetState()end
end
end
reset=resetDatas
function networkCloseResetDatas(self)
for _,d in ipairs(GameDataRegistry.getSlots(self._isTM==true))do
if d.clearBehavior=="resetAndClose"then
local inst=rawget(self,d.fieldName)
if inst and type(inst.resetState)=="function"then inst:resetState()end
end
end
end
function clear(self)
self:resetDatas()
for _,d in ipairs(GameDataRegistry.getSlots(self._isTM==true))do rawset(self,d.fieldName,nil)end
self.list,self._slotByObj={},{}
end
function dispose(self)
for _,data in ipairs(self.list)do
if type(data.unregFixedTimeRefreshData)=="function"then pcall(data.unregFixedTimeRefreshData,data)end
if type(data.dispose)=="function"then pcall(data.dispose,data)end
end
for _,d in ipairs(GameDataRegistry.getSlots(self._isTM==true))do rawset(self,d.fieldName,nil)end
self.list,self._slotByObj={},{}
rawset(self,"_disposed",true)
end
GameDataRegistry.attachGetters(_M)
