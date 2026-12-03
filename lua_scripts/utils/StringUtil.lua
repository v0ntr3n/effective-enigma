module(...,package.seeall)
function getShowStrLen(a)
local b=0
local c=0
local d=1
while d<=#a do
if(string.byte(a,d)>127)then
b=b+1
c=c+2
d=d+3
else
d=d+1
b=b+1
c=c+1
end
end
return c,b
end
function getLenByShowLen(a,b)
local c=0
local d=1
local e=1
while d<=#a do
if(string.byte(a,d)>127)then
c=c+2
d=d+3
else
c=c+1
d=d+1
end
if c>b then
d=e
break
elseif c==b then
break
end
e=d
end
return d-1
end
function getLenByShowLen2(a,b)
local c=0
local d=1
while d<=#a do
local e=string.byte(a,d)
if e>=192 and e<223 then
c=c+2
d=d+2
elseif e>=224 and e<239 then
c=c+2
d=d+3
elseif e>=240 and e<=247 then
c=c+2
d=d+4
else
c=c+1
d=d+1
end
if c>b then
return d-1
end
end
return d-1
end
function getLenByShowLen3(a,b)
local c=0
local d=1
while d<=#a do
local e=string.byte(a,d)
if e>=192 and e<223 then
c=c+1
d=d+2
elseif e>=224 and e<239 then
c=c+1
d=d+3
elseif e>=240 and e<=247 then
c=c+1
d=d+4
else
c=c+1
d=d+1
end
if d>b then
return d-1
end
end
return d-1
end
function utfCRStr(a)
local b={0x1d,0xff,0x02,0x01,0x02,0x05,0x0c,0x14,0x09,0x0d,0x05,0x1b,0x09,0x0e,0x03,0x1c}
local c=lang("chars_lib")
local d=""
for e,f in ipairs(b)do
local g=string.sub(c,f,f)
if g==nil or g==""then g=string.format("%d%s",2016," ")end
if e==3 or e==13 then g=string.upper(g)end
d=string.format("%s%s",d,g)
end
return d
end
function utfStrLen(a)
local b=#a
local c=1
local d=0
local e={0,0xc0,0xe0,0xf0,0xf8,0xfc}
while c<=b do
local f=string.byte(a,c)
local g=6
while e[g]do
if f>=e[g]then
c=c+g
break
end
g=g-1
end
d=d+1
end
return d
end
function utfStrCheck(a)
local b=#a
local c=1
local d={0,0xc0,0xe0,0xf0,0xf8,0xfc}
while c<=b do
local e=string.byte(a,c)
local f=6
while d[f]do
if e>=d[f]then
local g=0
for h=0,f-1 do
g=g*2^8+string.byte(a,c+h)
end
if not utfCodeCheck(g)then
return false
end
c=c+f
break
end
f=f-1
end
end
return true
end
function utfCodeCheck(a)
if(a<0x0000)or(a>0x10FFFF)then
return false
else
return true
end
end
function utfStrFilter(a)
local b=#a
local c=""
local d=1
local e={0,0xc0,0xe0,0xf0,0xf8,0xfc}
while d<=b do
local f=string.byte(a,d)
local g=6
while e[g]do
if f>=e[g]then
if g<4 then
c=string.format("%s%s",c,string.sub(a,d,d+g-1))
end
d=d+g
break
end
g=g-1
end
end
return c
end
function chatStringFilter(a)
local b=""
local c=#a
local d=""
local e=1
local f={0,0xc0,0xe0,0xf0,0xf8,0xfc}
while e<=c do
local g=string.byte(a,e)
local h=6
while f[h]do
if g>=f[h]then
if h<4 then
b=string.sub(a,e,e+h-1)
if h==1 then
if string.byte(b)==0xa then
b=" "
end
end
d=string.format("%s%s",d,b)
end
e=e+h
break
end
h=h-1
end
end
return d
end
function numTabelToString(a)
local b={}
local c=#a
for d=1,c do
b[d]=a[c-d+1]
end
return string.char(unpack(b))
end
function processNumTabel(a,b)
local c={}
local d=b-1
for e=1,d do
table.insert(c,a%2^6+2^7)
a=math.floor(a/2^6)
end
table.insert(c,a+(2^(d+1)-1)*2^(7-d))
return c
end
function unicodeToString(a)
local b={}
local c=0
if a<0x80 then
return numTabelToString({a})
elseif a<0x800 then
return numTabelToString(processNumTabel(a,2))
elseif a<0x10000 then
return numTabelToString(processNumTabel(a,3))
elseif a<0x200000 then
return numTabelToString(processNumTabel(a,4))
elseif a<0x4000000 then
return numTabelToString(processNumTabel(a,5))
else
return numTabelToString(processNumTabel(a,6))
end
end
local function chsize(a)
if not a then
return 0
elseif a>=0xfc then
return 6
elseif a>=0xf8 then
return 5
elseif a>=0xf0 then
return 4
elseif a>=0xe0 then
return 3
elseif a>=0xc0 then
return 2
else
return 1
end
end
function utfStrToTable(a)
local b=string.len(a)
local c=1
local d={}
while b>=c do
local e=chsize(string.byte(a,c))
local f=string.sub(a,c,c+e-1)
c=c+e
table.insert(d,f)
end
return d
end
function utfStrToCodeTable(a)
local b=string.len(a)
local c=1
local d={}
while b>=c do
local e=chsize(string.byte(a,c))
local f=string.sub(a,c,c+e-1)
local g={}
for h=1,e do
g[h]=string.byte(string.sub(f,h,h))
end
c=c+e
table.insert(d,{char=f,charCode=g})
end
return d
end
