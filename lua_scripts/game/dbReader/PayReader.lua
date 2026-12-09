module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function isCacheData(a)
return true
end
function getDBNameConfig(a)
return{databaseName="pay",tableName="pay"}
end
local function _normalizePayRow(a,b)
if type(a)=="table"then
if rawget(a,"currency_name")==nil and a.currency_name==nil then
a.currency_name=a.currency or"VND"
end
if rawget(a,"moneytransferticket")==nil and a.moneytransferticket==nil then
a.moneytransferticket=0
end
if rawget(a,"moneytransferticket2")==nil and a.moneytransferticket2==nil then
a.moneytransferticket2=0
end
return a
end
return{
id=b,
is_open=1,
recharge_type=5,
consume_money=0,
currency="VND",
currency_name="VND",
title="Gift",
des="",
vip_exp=0,
base_reward=0,
first_reward=0,
general_reward=0,
daily_reward=0,
days=0,
Stall=0,
moneytransferticket=0,
moneytransferticket2=0,
}
end
local function _pairCandidates(a)
if a>=1600 and a<=1699 then
return{a+100}
elseif a>=1700 and a<=1799 then
return{a-100}
elseif a>=1800 and a<=1899 then
return{a+100}
elseif a>=1900 and a<=1999 then
return{a-100}
elseif a>=1001 and a<=1099 then
return{a+100,a+200}
elseif a>=1101 and a<=1199 then
return{a-100,a+100}
elseif a>=1201 and a<=1299 then
return{a-100,a-200}
end
return{}
end
function getRowById(a,b)
if b==nil or b==""then
return nil
end
local c=tonumber(b)
if c==nil then
return nil
end
local d,e=pcall(super.getRowById,a,c)
if d and type(e)=="table"then
return _normalizePayRow(e,c)
end
for _,f in ipairs(_pairCandidates(c))do
local h,i=pcall(super.getRowById,a,f)
if h and type(i)=="table"then
return _normalizePayRow(i,f)
end
end
return _normalizePayRow(nil,c)
end
function getPayByPlatform(a,b,c)
local pl=b
if not pl or pl==""then
pl="vngandroid"
end
local d=(nil==c)and true or c
local e=a:getAllIds()
local f={}
local h={}
for _,i in ipairs(e)do
local j=a:getRowById(i)
local k=j and j.platform
if k and pl==k and j.recharge_type~=5 and j.recharge_type~=6 then
local l=tonumber(j["days"])or 0
local m=(l>0)
if d then
if a:getIsOpenById(i)then
if m then
table.insert(h,j)
else
table.insert(f,j)
end
end
else
if m then
table.insert(h,j)
else
table.insert(f,j)
end
end
end
end
table.sort(h,function(x,y)
return(tonumber(x["days"])or 0)>(tonumber(y["days"])or 0)
end)
for o,p in pairs(h)do
table.insert(f,o,p)
end
return f
end
function getIsOpenById(a,b)
if not b then
return false
end
local c=a:getRowById(b)
if c then
local d=tonumber(c["is_open"])
if d==1 then
return true
end
end
return false
end
function getBuyLimitById(a,b)
if not b then
return 0
end
local c=a:getRowById(b)
if c then
return tonumber(c["daily_buy_limit"]or 0)or 0
end
return 0
end
function getConsumeMoneyByID(a,b)
if not b then
return 0
end
local c=a:getRowById(b)
if c then
return tonumber(c["consume_money"]or 0)or 0
end
return 0
end
function getIconIDByID(a,b)
if not b then
return 0
end
local c=a:getRowById(b)
if c then
return tonumber(c["icon"]or 0)or 0
end
return 0
end
function getDailyReward(a,b)
if not b then
return 0
end
local c=a:getRowById(b)
if c then
return tonumber(c["daily_reward"]or 0)or 0
end
return 0
end
function getRewardDays(a,b)
if not b then
return 0
end
local c=a:getRowById(b)
if c then
return tonumber(c["days"]or 0)or 0
end
return 0
end
function getMonthCardId(a,b)
local pl=(type(b)=="string"and b~="")and b or"vngandroid"
local c=a:getAllIds()
local fallbackId=nil
for _,e in pairs(c)do
local f=a:getRowById(e)
if type(f)=="table"and tonumber(f["is_open"])==1 and tonumber(f["recharge_type"])==2 then
if f["platform"]==pl then
return e
end
if fallbackId==nil and f["platform"]=="vngandroid"then
fallbackId=e
end
end
end
return fallbackId or 1210
end
function getLongCardId(a,b)
local pl=(type(b)=="string"and b~="")and b or"vngandroid"
local c=a:getAllIds()
local fallbackId=nil
for _,e in pairs(c)do
local f=a:getRowById(e)
if type(f)=="table"and tonumber(f["is_open"])==1 and tonumber(f["recharge_type"])==4 then
if f["platform"]==pl then
return e
end
if fallbackId==nil and f["platform"]=="vngandroid"then
fallbackId=e
end
end
end
return fallbackId or 1213
end
function getStallById(a,b)
local c=a:getRowById(b)
return c and c["Stall"]or 0
end
function getCurIdIsMonthCard(a,b)
local numB=tonumber(b)
if numB==1 then
return true
end
local c=a:getAllIds()
for _,f in pairs(c)do
local h=a:getRowById(f)
if type(h)=="table"and tonumber(h["is_open"])==1 and tonumber(h["recharge_type"])==2 then
if numB==tonumber(f)then
return true
end
end
end
return false
end
function getCurIdIsLongCard(a,b)
local numB=tonumber(b)
if numB==2 then
return true
end
local c=a:getAllIds()
for _,f in pairs(c)do
local h=a:getRowById(f)
if type(h)=="table"and tonumber(h["is_open"])==1 and tonumber(h["recharge_type"])==4 then
if numB==tonumber(f)then
return true
end
end
end
return false
end
