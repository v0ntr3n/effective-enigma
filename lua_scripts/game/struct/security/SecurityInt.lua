module(...,seeall("lib.Class"),package.seeall)
_a_max=2^31-1
_b_max=2^16-1
_a=nil
_b=nil
_v=nil
_value=nil
function ctor(a)
a._a=math.random(1,_a_max)
a._b=math.random(1,_b_max)
a:setValue(0)
end
function setValue(a,b)
a._value=b
if not IS_SERVER and type(b)=="number"and b%1==0 and b>=-2147400000 and b<=2147400000 then
a._isXor=true
a._v=xorBit((b+a._b),a._a)
else
a._isXor=false
a._v=b
end
end
function getValue(a)
if IS_SERVER or not a._isXor then return a._value end
local b=xorBit(a._v,a._a)-a._b
if b~=a._value then
Logger.showFatal(string.format("_v:%s,_a:%s,_b:%s,v:%s,value:%s",a._v,a._a,a._b,b,a._value))
end
return b
end
