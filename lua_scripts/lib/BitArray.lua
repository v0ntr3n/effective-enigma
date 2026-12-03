module(...,seeall("lib.Class"),package.seeall)
local _bitArr=nil
local _decimal=nil
local _bitString=nil
function ctor(a)
a._bitArr={0}
a._decimal=0
a._bitString="0"
super.ctor(a)
end
function getDecimalValue(a)
return a._decimal
end
function addDecimal(a,b)
if not a:_isDecimal(b)then return end
a:setDecimal2BitArray(tonumber(b)+a:getDecimalValue())
end
function subDecimal(a,b)
if not a:_isDecimal(b)then return end
a:setDecimal2BitArray(a:getDecimalValue()-tonumber(b))
end
local function _bitOpAnd(a,b)
return a==1 and b==1
end
local function _bitOpOr(a,b)
return a==1 or b==1
end
local function _bitOpXor(a,b)
return a~=b
end
function _combineBitString(a,b,c)
local d=a:_convertBitString2Arr(b)
if d==nil then return end
local e=#d
local f=#a._bitArr
if e<f then
e=f
end
local g={}
for h=e,1,-1 do
local i=c(d[h]or 0,a._bitArr[h]or 0)
if i==true or i==1 or i=="1"then
g[#g+1]="1"
else
g[#g+1]="0"
end
end
return a:_createByBitString(table.concat(g))
end
function andBitString(a,b)
return a:_combineBitString(b,_bitOpAnd)
end
function orBitString(a,b)
return a:_combineBitString(b,_bitOpOr)
end
function xorBitString(a,b)
return a:_combineBitString(b,_bitOpXor)
end
function getBitValueByIndex(a,b)
return a._bitArr[b]or 0
end
function subBitString(a,b,c)
b=tonumber(b)or 1
c=tonumber(c)or#a._bitArr
if c>#a._bitArr then c=#a._bitArr end
local d=""
for e=c,b,-1 do
d=d..tostring(a._bitArr[e])
end
return d
end
function getBitString(a,b)
b=tonumber(b)or 0
local c=b-#a._bitArr
local d=""
for e=1,c do
d=d.."0"
end
return d..a._bitString
end
function getBitCount(a)
return#a._bitArr
end
function setDecimal2BitArray(a,b)
if not a:_isDecimal(b)then return end
b=math.floor(b)
if a._decimal==b then return end
a._decimal=b
a._bitArr=a:_decimal2Binary(a._decimal)
a._bitString=a:_caleBitString(a._bitArr)
end
function setBitString2BitArray(a,b)
local c=a:_convertBitString2Arr(b)
if c==nil then return end
a._bitArr=c
a._decimal=a:_caleDecimalByBitArr(a._bitArr)
a._bitString=a:_caleBitString(a._bitArr)
end
function clone(a)
return a:_createByBitString(a:getBitString())
end
function _createByBitString(a,b)
local c=require("lib.BitArray"):new()
c:setBitString2BitArray(b)
return c
end
function _caleDecimalByBitArr(a,b)
local c=0
local d=#b
for e=1,d do
c=c+(2^(e-1))*b[e]
end
return c
end
function _convertBitString2Arr(a,b)
local c={}
for d=string.len(b),1,-1 do
local e=tonumber(string.sub(b,d,d))
if e~=0 and e~=1 then return nil end
table.insert(c,e)
end
for f=#c,1,-1 do
if c[f]==0 then
table.remove(c,f)
else
break
end
end
if#c==0 then c={0}end
return c
end
function _decimal2Binary(a,b)
local c={}
local d,e=b,0
while true do
d,e=a:_caleQuotAndRemainder(d,2)
table.insert(c,e)
if d==0 then break end
end
return c
end
function _caleQuotAndRemainder(a,b,c)
return math.floor(b/c),b%c
end
function _caleBitString(a,b)
local c=""
for d=#b,1,-1 do
c=c..tostring(b[d])
end
return c
end
function _isDecimal(a,b)
local c=tonumber(b)
if c==nil or c<0 then return false end
return true
end
