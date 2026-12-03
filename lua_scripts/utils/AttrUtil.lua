module(...,package.seeall)
function addAttrs(a,b,c)
if type(b)~="table"or type(c)~="table"then return end
for d,e in ipairs(c)do
if type(e)=="table"and e[1]~=nil then
local f,g=e[1],e[2]
a:addAttr(b,f,g)
end
end
end
function combineAttrs(a,b,c)
if type(b)~="table"or type(c)~="table"then return end
for d,e in pairs(c)do
a:addAttr(b,d,e)
end
end
function addAttr(a,b,c,d)
if type(b)~="table"or c==nil then return end
local e=tonumber(b[c])or 0
b[c]=e+(tonumber(d)or 0)
end
function getAttrList(a,b)
local c={}
if type(b)~="table"then return c end
for d,e in pairs(b)do
table.insert(c,{d,e})
end
return c
end
function getAttrMap(a,b)
local c={}
for d,e in ipairs(b)do
c[e[1]]=e[2]
end
return c
end
