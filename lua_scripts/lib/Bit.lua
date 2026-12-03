module(...,seeall("lib.Class"),package.seeall)
data32={}
for i=1,32 do
data32[i]=2^(32-i)
end
function d2b(a,b)
local c={}
for d=1,32 do
if b>=a.data32[d]then
c[d]=1
b=b-a.data32[d]
else
c[d]=0
end
end
return c
end
function b2d(a,b)
local c=0
for d=1,32 do
if b[d]==1 then
c=c+2^(32-d)
end
end
return c
end
function b_xor(a,b,c)
local d=a:d2b(b)
local e=a:d2b(c)
local f={}
for g=1,32 do
if d[g]==e[g]then
f[g]=0
else
f[g]=1
end
end
return a:b2d(f)
end
function b_and(a,b,c)
local d=a:d2b(b)
local e=a:d2b(c)
local f={}
for g=1,32 do
if d[g]==1 and e[g]==1 then
f[g]=1
else
f[g]=0
end
end
return a:b2d(f)
end
function b_or(a,b,c)
local d=a:d2b(b)
local e=a:d2b(c)
local f={}
for g=1,32 do
if d[g]==1 or e[g]==1 then
f[g]=1
else
f[g]=0
end
end
return a:b2d(f)
end
function b_not(a,b)
local c=a:d2b(b)
local d={}
for e=1,32 do
if c[e]==1 then
d[e]=0
else
d[e]=1
end
end
return a:b2d(d)
end
function b_rshift(a,b,c)
local d=a:d2b(b)
local e=a:d2b(0)
if c<32 and c>0 then
for f=1,c do
for g=31,1,-1 do
d[g+1]=d[g]
end
d[1]=0
end
e=d
end
return a:b2d(e)
end
function b_lshift(a,b,c)
local d=a:d2b(b)
local e=a:d2b(0)
if c<32 and c>0 then
for f=1,c do
for g=1,31 do
d[g]=d[g+1]
end
d[32]=0
end
e=d
end
return a:b2d(e)
end
