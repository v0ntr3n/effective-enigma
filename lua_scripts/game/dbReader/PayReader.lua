module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function isCacheData(a)
return true
end
function getDBNameConfig(a)
return{databaseName="pay",tableName="pay"}
end
function getPayByPlatform(a,b,c)
if not b then
Logger.showFatal("通过平台读取pay表时 platform不能为空")
end
local d=nil
if nil==c then
d=true
else
d=c
end
local e=a:getAllIds()
local f={}
local g={}
for h,i in ipairs(e)do
local j=a:getRowById(i)
local k=j.platform
if k and b==k and j.recharge_type~=5 and j.recharge_type~=6 then
local l=j["days"]
local m=false
if l and l>0 then
m=true
end
if d then
if a:getIsOpenById(i)then
if m then
table.insert(g,j)
else
table.insert(f,j)
end
end
else
if m then
table.insert(g,j)
else
table.insert(f,j)
end
end
end
end
local n=function(a,b)
local c=a["days"]
local d=b["days"]
return c>d
end
table.sort(g,n)
for o,p in pairs(g,n)do
table.insert(f,o,p)
end
return f
end
function getIsOpenById(a,b)
if not b then
Logger.showFatal("读取pay表时 id不能为空")
end
local c=a:getRowById(b)
if c then
local d=c["is_open"]
if d and 1==d then
return true
end
else
Logger.showFatal(string.format("在pay表中，没有找到id为%s的记录",b))
end
end
function getBuyLimitById(a,b)
if not b then
Logger.showFatal("读取pay表时 id不能为空")
end
local c=a:getRowById(b)
if c then
local d=c["daily_buy_limit"]
return tonumber(d or 0)
else
Logger.showFatal(string.format("在pay表中，没有找到id为%s的记录",b))
end
end
function getConsumeMoneyByID(a,b)
if not b then
Logger.showFatal("读取pay表时 id不能为空")
end
local c=a:getRowById(b)
if c then
local d=c["consume_money"]
return tonumber(d or 0)
else
Logger.showFatal(string.format("在pay表中，没有找到id为%s的记录",b))
end
end
function getIconIDByID(a,b)
if not b then
Logger.showFatal("读取pay表时 id不能为空")
end
local c=a:getRowById(b)
if c then
local d=c["icon"]
return tonumber(d or 0)
else
Logger.showFatal(string.format("在pay表中，没有找到id为%s的记录",b))
end
end
function getDailyReward(a,b)
if not b then
Logger.showFatal("读取pay表时 id不能为空")
end
local c=a:getRowById(b)
if c then
local d=c["daily_reward"]
return tonumber(d or 0)
else
Logger.showFatal(string.format("在pay表中，没有找到id为%s的记录",b))
end
end
function getRewardDays(a,b)
if not b then
Logger.showFatal("读取pay表时 id不能为空")
end
local c=a:getRowById(b)
if c then
local d=c["days"]
return tonumber(d or 0)
else
Logger.showFatal(string.format("在pay表中，没有找到id为%s的记录",b))
end
end
function getMonthCardId(a,b)
if not b then
Logger.showFatal("通过平台读取pay表时 platform不能为空")
end
local c=a:getAllIds()
for d,e in pairs(c)do
local f=a:getRowById(e)
local g=f["platform"]
local h=f["is_open"]
local i=f["recharge_type"]
if g==b and h and h==1 and i==2 then
return e
end
end
end
function getLongCardId(a,b)
if not b then
Logger.showFatal("通过平台读取pay表时 platform不能为空")
end
local c=a:getAllIds()
for d,e in pairs(c)do
local f=a:getRowById(e)
local g=f["platform"]
local h=f["is_open"]
local i=f["recharge_type"]
if g==b and h and h==1 and i==4 then
return e
end
end
end
function getStallById(a,b)
local c=a:getRowById(b)
return c["Stall"]
end
function getCurIdIsMonthCard(a,b)
local c=a:getAllIds()
local d={}
for e,f in pairs(c)do
local g=a:getRowById(f)
local h=g["is_open"]
local i=g["recharge_type"]
if h and h==1 and i==2 then
table.insert(d,f)
end
end
for j,k in pairs(d)do
if b==k then
return true
end
end
end
function getCurIdIsLongCard(a,b)
local c=a:getAllIds()
local d={}
for e,f in pairs(c)do
local g=a:getRowById(f)
local h=g["is_open"]
local i=g["recharge_type"]
if h and h==1 and i==4 then
table.insert(d,f)
end
end
for j,k in pairs(d)do
if b==k then
return true
end
end
end
