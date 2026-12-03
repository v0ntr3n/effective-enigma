module(...,seeall("lib.Class"),package.seeall)
currentItem=nil
function init(a,b,c)
local d=#b
for e,f in ipairs(b)do
a[e]=a:_creatItem(f)
if(f==c)then
a.currentItem=a[e]
end
end
for g=1,d do
local h=a[g]
if(g==1)then
h["pre"]=a[d]
else
h["pre"]=a[g-1]
end
if(g==d)then
h["next"]=a[1]
else
h["next"]=a[g+1]
end
end
end
function _creatItem(a,b)
local c={}
c["value"]=b
return c
end
