module(...,package.seeall)
function getVauleInRange(a,b,c,d)
d=math.max(d,b)
d=math.min(d,c)
return d
end
function max(a,b,c)
b=b or 0
c=c or 0
return math.max(b,c)
end
function min(a,b,c)
b=b or 0
c=c or 0
return math.min(b,c)
end
function isInRange(a,b,c,d)
if(d<b)then
return-1
elseif(d>c)then
return 1
else
return 0
end
end
function getNextValueInSequence(a,b,c)
local d=nil
local e=false
for f,g in ipairs(b)do
if(g>c)then
d=g
break
end
end
if(d==nil)then
d=b[1]
e=true
end
return d,e
end
