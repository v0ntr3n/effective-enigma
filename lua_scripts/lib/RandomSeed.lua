module(...,seeall("lib.Class"),package.seeall)
m=math.pow(2,32)
a=1664525
c=1013904223
temp=nil
num=nil
randomSeed_list=nil
function setSeed(a,b)
a.temp=b
a.num=0
a.randomSeed_list={}
end
function next(b,d,e,f)
f=f or"default"
b:_doNext()
b.temp=(b.temp*a+c)%m
local g=d+b.temp%(e-d+1)
table.insert(b.randomSeed_list,{des=f,temp=b.temp,num=b.num,value=g})
return g
end
function _doNext(a)
a.num=a.num+1
end
function getNum(a)
return a.num
end
