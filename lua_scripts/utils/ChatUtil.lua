module(...,package.seeall)
function t_toMultiTxtTable(a,b)
local c={}
local d=#b
local e=1
local f,h
local i
if string.sub(b,1,1)==string.char(2)then
local j=string.sub(b,2)
f=string.find(j,string.char(2))
i={type=3,time=tonumber(string.sub(j,1,f-1)),cont=string.sub(j,f+1)}
table.insert(c,i)
else
while e<=d do
f=string.find(b,"#",e)
if f then
if f<=d-3 then
local k=string.sub(b,f+1,f+3)
local l=g.expressionConst.getIdByName(k)
if l then
if e<f then
i={type=1,cont=string.sub(b,e,f-1)}
table.insert(c,i)
end
i={type=2,cont=l}
table.insert(c,i)
e=f+4
else
i={type=1,cont=string.sub(b,e,f)}
table.insert(c,i)
e=f+1
end
else
i={type=1,cont=string.sub(b,e,f)}
table.insert(c,i)
e=f+1
end
else
i={type=1,cont=string.sub(b,e,d)}
table.insert(c,i)
break
end
end
end
return c
end
function getFixedLengthTextTb(a,b,c)
local d={}
local e=0
local f=0
for h,i in ipairs(b)do
if i.type==1 then
e=e+g.stringUtil.getShowStrLen(i.cont)
elseif i.type==2 then
e=e+2
else
end
if e>c then
if i.type==1 then
local j=g.stringUtil.getLenByShowLen(i.cont,c-f)
i.cont=string.sub(i.cont,1,j)
table.insert(d,i)
end
table.insert(d,{type=g.richTextConst.TYPE_NORMAL_TEXT,cont=".."})
break
elseif e==c then
table.insert(d,i)
break
end
table.insert(d,i)
f=e
end
return d
end
