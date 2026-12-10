module(...,package.seeall)
function getTimeTbBySecond(a,b)
local c=tonumber(b)or 0
local d={}
local e=math.floor(c/3600)
c=c-e*3600
local f=math.floor(c/60)
c=c-f*60
d[1]=e
d[2]=f
d[3]=c
return d
end
function getTimeStringLongTime(a,b,c)
local d=""
local e=tonumber(b)or 0
local f=0
f=math.floor(e/(24*3600))
if c then
if f>0 then
d=d..f..lang("ui_72").." "
end
else
d=d..f..lang("ui_72").." "
end
e=e-f*24*3600
d=d..a:getTimeString(e)
return d
end
function getTimeString(a,b,c)
b=tonumber(b)or 0
if(b<=0)then
if c==true then return"00"end
return"00:00:00"
else
if c==true then
if b<3600 and b>=60 then return string.format("%02d:%02d",math.floor((b/60)%60),b%60)
elseif b<60 and b>0 then return string.format("%02d",b%60)
else return string.format("%02d:%02d:%02d",math.floor(b/(60*60)),math.floor((b/60)%60),b%60)
end
else
return string.format("%02d:%02d:%02d",math.floor(b/(60*60)),math.floor((b/60)%60),b%60)
end
end
end
function getTimeMinuteString(a,b)
b=tonumber(b)or 0
if(b<=0)then
return"00:00"
else
return string.format("%02d:%02d",math.floor(b/60),b%60)
end
end
function getTimeHourString(a,b)
b=tonumber(b)or 0
if(b<=0)then
return"0"
else
return string.format("%d",math.floor(b/(60*60)))
end
end
function getSecondByStr(a,b)
b=string.format("%06d",tonumber(b)or 0)
local c=tonumber(string.sub(b,1,2))or 0
local d=tonumber(string.sub(b,3,4))or 0
local e=tonumber(string.sub(b,5,6))or 0
return c*3600+d*60+e
end
function expandTimeStr(a,b)
local c=tostring(b or 0)
local d=#c
local e=""
for f=1,6-d do
e=e.."0"
end
return e..c
end
function getSecondByString(a,b,c)
if type(b)~="string"then return 0 end
local digits=string.gsub(b,"%D","")
if#digits>=14 then
return a:getSecondByString2(digits,c)
end
if#digits<12 then return 0 end
local d=tonumber(string.sub(digits,1,2))
local e=tonumber(string.sub(digits,3,4))
local f=tonumber(string.sub(digits,5,6))
local g=tonumber(string.sub(digits,7,8))
local h=tonumber(string.sub(digits,9,10))
local i=tonumber(string.sub(digits,11,12))
if not(d and e and f and g and h and i)then return 0 end
local j="20"..string.format("%02d",d)
local k={year=tonumber(j),month=e,day=f,hour=g,min=h,sec=i}
return os.time(k)or 0
end
function getSecondByString2(a,b,c)
if type(b)~="string"then return 0 end
local digits=string.gsub(b,"%D","")
if#digits<14 then return 0 end
local d=tonumber(string.sub(digits,1,4))
local e=tonumber(string.sub(digits,5,6))
local f=tonumber(string.sub(digits,7,8))
local g=tonumber(string.sub(digits,9,10))
local h=tonumber(string.sub(digits,11,12))
local i=tonumber(string.sub(digits,13,14))
if not(d and e and f and g and h and i)then return 0 end
local k={year=d,month=e,day=f,hour=g,min=h,sec=i}
return os.time(k)or 0
end
function getSecondByString3(a,b,c)
if type(b)~="string"then return 0 end
local digits=string.gsub(b,"%D","")
if#digits<8 then return 0 end
local d=tonumber(string.sub(digits,1,4))
local e=tonumber(string.sub(digits,5,6))
local f=tonumber(string.sub(digits,7,8))
if not(d and e and f)then return 0 end
local h={year=d,month=e,day=f,hour=0,min=0,sec=0}
return os.time(h)or 0
end
function getStrBySecond(a,b)
b=tonumber(b)or 0
local c=math.floor(b/3600)
local d=math.floor(b/60%60)
local e=math.floor(b%60)
return string.format("%06d",c*10000+d*100+e)
end
function getDateByTime(a,b)
local ts=tonumber(b)
if ts==nil or ts<0 then ts=0 end
return os.date("*t",ts)or{year=1970,month=1,day=1,hour=0,min=0,sec=0}
end
function getToday0AmTimeStamp(a,b)
if b==nil then return nil end
local ts=tonumber(b)or 0
if ts<=0 then return 0 end
local c=a:getDateByTime(ts)
if type(c)~="table"then return 0 end
return a:getTimeByDate({year=c.year,month=c.month,day=c.day,hour=0,min=0,sec=0})or 0
end
function caleStartAndEndTimeByStamp(a,b,c,d)
if b==nil or c==nil or d==nil then return nil,nil end
local ts=tonumber(b)or 0
local e=g.timeUtil:getToday0AmTimeStamp(ts)or 0
local f=a:getSecondByStr(c)
local h=a:getSecondByStr(d)
if h<=f then
local i=ts-e
if i<h then
e=e-24*3600
end
h=h+24*3600
end
f=f+e
h=h+e
return f,h
end
function getTimeByDate(a,b)
if type(b)~="table"then return 0 end
return os.time(b)or 0
end
function getTimeStringBySecond(a,b,c)
b=tonumber(b)or 0
local d="%02d"..lang("hour").."%02d"..lang("minute").."%02d"..lang("second")
if(b<=0)then
if c==true then return"00"..lang("second")end
return string.format(d,00,00,00)
else
if c==true then
if b<3600 and b>=60 then
d="%02d"..lang("minute").."%02d"..lang("second")
return string.format(d,math.floor((b/60)%60),b%60)
elseif b<60 and b>0 then
d="%02d"..lang("second")
return string.format(d,b%60)
else return string.format(d,math.floor(b/(60*60)),math.floor((b/60)%60),b%60)
end
else
return string.format(d,math.floor(b/(60*60)),math.floor((b/60)%60),b%60)
end
end
end
function getDayTimeStringBySecond(a,b,c)
b=tonumber(b)or 0
local d="%02d"..lang("day").." %02d"..lang("hour").."%02d"..lang("minute").."%02d"..lang("second")
if(b<=0)then
if c==true then return"00"..lang("second")end
return string.format(d,00,00,00,00)
else
if c==true then
if b<3600 and b>=60 then
d="%02d"..lang("minute").."%02d"..lang("second")
return string.format(d,math.floor((b/60)%60),b%60)
elseif b<60 and b>0 then
d="%02d"..lang("second")
return string.format(d,b%60)
elseif b<60*60*24 and b>=3600 then
d="%02d"..lang("hour").."%02d"..lang("minute").."%02d"..lang("second")
return string.format(d,math.floor(b/(60*60)%24),math.floor((b/60)%60),b%60)
else
return string.format(d,math.floor(b/(24*60*60)),math.floor(b/(60*60)%24),math.floor((b/60)%60),b%60)
end
else
return string.format(d,math.floor(b/(24*60*60)),math.floor(b/(60*60)%24),math.floor((b/60)%60),b%60)
end
end
end
function getDayTimeStringBySecond2(a,b,c)
b=tonumber(b)or 0
local d="%02d"..lang("day").." %02d"..lang("hour").."%02d"..lang("minute")
if(b<=0)then
if c==true then return"00"..lang("second")end
return string.format(d,00,00,00)
else
if c==true then
if b<3600 and b>=60 then
d="%02d"..lang("minute")
return string.format(d,math.floor((b/60)%60))
elseif b<60 and b>0 then
d="%02d"..lang("second")
return string.format(d,b%60)
elseif b<60*60*24 and b>=3600 then
d="%02d"..lang("hour").."%02d"..lang("minute")
return string.format(d,math.floor(b/(60*60)%24),math.floor((b/60)%60))
else
return string.format(d,math.floor(b/(24*60*60)),math.floor(b/(60*60)%24),math.floor((b/60)%60))
end
else
return string.format(d,math.floor(b/(24*60*60)),math.floor(b/(60*60)%24),math.floor((b/60)%60))
end
end
end
function getFormatPassTime(a,b)
b=tonumber(b)or 0
if b<60 then
return lang("timeUtil_timeJust")
elseif b<3600 then
return string.format(lang("timeUtil_timeMin"),math.floor((b/60)%60))
elseif b<3600*24 then
return string.format(lang("timeUtil_timeHour"),math.floor((b/3600)%3600))
elseif b<3600*24*2 then
return lang("timeUtil_timeOneDay")
elseif b<3600*24*3 then
return lang("timeUtil_timeTwoDay")
else
return lang("timeUtil_timeThreeDay")
end
end
function getFormatPassDay(a,b)
b=tonumber(b)or 0
if b<=0 then return 0
else
return math.ceil(b/3600/24)
end
end
function checkTimeIsToday(a,b)
local n=tonumber(b)
if not n or n<=0 then return false end
local startSec=(g and g.config and g.config.startSecondPerDay)or 0
local c=n-startSec
local refreshTs=a:_getServerRefreshTime()
if refreshTs<0 then refreshTs=0 end
local d=os.date("*t",refreshTs)
if type(d)~="table"then return false end
local e=os.time({day=d.day,month=d.month,year=d.year,hour=0,min=0,sec=0})or 0
if c>=e and c<e+24*60*60 then
return true
else
return false
end
end
function _getServerRefreshTime(a)
return g.timeManager:getServerTime()-g.config.startSecondPerDay
end
function getStartAndEndTime(a,b,c)
return string.format(lang("translate_801"),os.date(lang("translate_802"),b),os.date(lang("translate_802"),c))
end
function getSendTime(a,b)
return string.format("%s",os.date(lang("translate_803"),b))
end
function getSendTime1(a,b)
return string.format("%s",os.date("%Y/%m/%d/%H:%M",b))
end
function getSendTimeOnlyDay(a,b)
return string.format("%s",os.date("%Y/%m/%d",b))
end
function format6CharTime(a,b,c)
if c==2 then
return string.format("%s:%s",string.sub(b,1,2),string.sub(b,3,4))
else
return string.format("%s:%s:%s",string.sub(b,1,2),string.sub(b,3,4),string.sub(b,5,6))
end
end
function getDayTimeStringBySecond3(a,b,c)
b=tonumber(b)or 0
local d="%02d"..":".."%02d"..":".."%02d"..":".."%02d"
if(b<=0)then
if c==true then return"00"end
return string.format(d,00,00,00,00)
else
if c==true then
if b<3600 and b>=60 then
d="%02d"..":".."%02d"
return string.format(d,math.floor((b/60)%60),b%60)
elseif b<60 and b>0 then
d="00:%02d"
return string.format(d,b%60)
elseif b<60*60*24 and b>=3600 then
d="%02d"..":".."%02d"..":".."%02d"
return string.format(d,math.floor(b/(60*60)%24),math.floor((b/60)%60),b%60)
else
return string.format(d,math.floor(b/(24*60*60)),math.floor(b/(60*60)%24),math.floor((b/60)%60),b%60)
end
else
return string.format(d,math.floor(b/(24*60*60)),math.floor(b/(60*60)%24),math.floor((b/60)%60),b%60)
end
end
end
