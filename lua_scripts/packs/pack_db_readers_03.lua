local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall _R(
"game/game_TM/dbReader_TM/LevelUpExpReader",function(...)module(...,seeall"game.dbReader.BaseDBReader",_PS)
HERO_CONFIG_ID=1 PLAYER_CONFIG_ID=2 _B(_M,"_getConfigById",4013)function getTotalExpByIdAndLevel(a,b,c)c=tonumber(c)if
not c or c<=0 then return 0 end local d=tonumber(b)or b if not d then return 0 end if a._totalExpCache==nil then a.
_totalExpCache={}end local e=a._totalExpCache[d]if e==nil then local f=a:_getConfigById(b)local g=(f and tonumber(f.
exp_0))or 0 e={[0]=g,_maxBuilt=0}a._totalExpCache[d]=e end local h=c-1 if e[h]==nil then local i=a:_getConfigById(b)
local j=e._maxBuilt or 0 local k=e[j]or 0 for l=j+1,h do local m=(i and tonumber(i["exp_"..l]))or 0 k=k+m e[l]=k end if
h>j then e._maxBuilt=h end end return e[h]or 0 end _B(_M,"getNextLevelNeedExpById",4569)function getLevelByTotalExp(a,b,
c,d)c=tonumber(c)c=c or 1 local e=c+1 local f=c while b>=a:getTotalExpByIdAndLevel(d,e)do if a:checkLevelCanUp(d,f)==
false then break end f=f+1 e=e+1 end return f end function checkLevelCanUp(a,b,c)c=tonumber(c)local d=c local e="exp_"..
d local f=tonumber(a:_getConfigById(b)[e])if f==nil then return false end return true end function getDBNameConfig(a)
return{databaseName="timeMachine_level_up_exp",tableName="timeMachine_level_up_exp"}end end)_R(
"game/dbReader/CastleReader",function()return function(...)module(...,seeall("game.dbReader.BaseDBReader"),package.
seeall)function isCacheData(self)return true end function getDBNameConfig(self)return{databaseName="castle",tableName=
"fortress"}end function _getInfo(self)return self:getRowById(1)end function getBuyUpgradeBase(self)local tb=self:
_getInfo()return tb and tb["buy_upgrade_base"]or 0 end function getBuyUpgradeTimeFactor(self)local tb=self:_getInfo()
return tb and tb["buy_upgrade_time_count"]or 0 end function getQueueBaseNum(self)local tb=self:_getInfo()return tb and
tb["workers_base"]or 0 end function getBuyQueueNumPriceByAlreadyCount(self,count)local tb=self:_getInfo()if not tb or
not tb["workers_price"]then return 0 end tb=tb["workers_price"]count=tonumber(count)+1 local price=tb[count]if price
then return price end return tb[#tb]end function getHeroMoveRectByIndex(self,index)local tb=self:_getInfo()if not tb
then return{x=0,y=0,width=0,height=0}end local rect=tb[string.format("hero_%d_move_rect",index)]if not rect then return{
x=0,y=0,width=0,height=0}end return{x=rect[1],y=rect[2],width=rect[3],height=rect[4]}end end end,true)_R(
"game/dbReader/DialogReader",function()return function(...)module(...,seeall("game.dbReader.BaseDBReader"),package.
seeall)function isCacheData(self)return false end function getDBNameConfig(self)return{databaseName="talk",tableName=
"talk"}end function getDialogInfoById(self,id)local t=self:getRowById(id)if not t or not t.content then return{}end
local str=string.format('return %s',t.content)local fn=assert(loadstring(str))local tb=fn()return tb end end end,true)
_R("game/dbReader/PotentialReader",function()return function(...)module(...,seeall("game.dbReader.BaseDBReader"),package
.seeall)recordMap=nil function getRecord(self,id)if(self.recordMap==nil)then self.recordMap={}end local record=self.
recordMap[id]if(record==nil)then record=self:getRowById(id)if not record then return nil end local baseAttrMap={}local
growAttrMap={}for _,v in ipairs(record["base_attribute_ids"])do baseAttrMap[v[1]]=v[2]end for _,v in ipairs(record[
"grow_attribute_ids"])do growAttrMap[v[1]]=v[2]end record["baseAttrMap"]=baseAttrMap record["growAttrMap"]=growAttrMap
self.recordMap[id]=record end return record end function getDBNameConfig(self)return{databaseName="potential",tableName=
"potential"}end end end,true)_R("game/dbReader/PubConfigReader",function()return function(...)module(...,seeall(
"game.dbReader.BaseDBReader"),package.seeall)function getInfoById(self,id)local t=self:getRowById(id)return t end
function isCacheData(self)return false end function getDBNameConfig(self)return{databaseName="tavern_config",tableName=
"tavern_config"}end function getFreeChatLimit(self)local t=self:getInfoById(1)return t and t["free_chat_limit"]or nil
end function getAutoRefreshTime(self)local t=self:getInfoById(1)return t and t["auto_refresh_time"]or{}end function
getChickenTime(self)local t=self:getInfoById(1)return t and t["get_chicken_time"]or{}end function getBuyChatLimitCost(
self)local t=self:getInfoById(1)return t and t["buy_chat_limit_cost"]or nil end end end,true)
