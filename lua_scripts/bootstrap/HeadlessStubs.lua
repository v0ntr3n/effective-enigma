local HeadlessStubs={}
local rawget,rawset=rawget,rawset
local type,tostring,tonumber=type,tostring,tonumber
local pairs,ipairs,select,pcall=pairs,ipairs,select,pcall
local setmetatable,getmetatable=setmetatable,getmetatable
local function loadCocosValueTypes()
local a=rawget(_G,"__KESTREL_COCOS_VALUE_TYPES__")
if type(a)=="table"then return a end
local b,c=pcall(require,"bootstrap.CocosValueTypes")
if b and type(c)=="table"then return c end
local d=rawget(_G,"ori_require")or require
for e,f in ipairs({"bootstrap/CocosValueTypes","scripts/bootstrap/CocosValueTypes"})do
b,c=pcall(d,f)
if b and type(c)=="table"then return c end
end
local g=debug and debug.getinfo and debug.getinfo(1,"S")
local h=g and g.source and string.match(g.source,"^@(.+)/[^/]+$")
if h then
local i=loadfile(h.."/CocosValueTypes.lua")
if i then return i()end
end
error("HeadlessStubs: unable to load bootstrap.CocosValueTypes")
end
local CocosValueTypes=loadCocosValueTypes()
function HeadlessStubs.installStdCompat()
CocosValueTypes.installStdCompat()
end
local LEVEL_NAMES={[0]="DEBUG",[1]="TRACE",[2]="INFO",[3]="WARN",[4]="ERROR",[5]="FATAL"}
function HeadlessStubs.installLogger()
if type(rawget(_G,"log"))=="function"then return end
local a=tonumber(os and os.getenv and os.getenv("KESTREL_LOG_LEVEL")or nil)
_G.SERVER_LOG_LEVEL=rawget(_G,"SERVER_LOG_LEVEL")or a or 2
_G.log=function(a,...)
local b=tonumber(a)or 2
if rawget(_G,"SERVER_LOG_SILENT")and b<4 then return end
if b<(tonumber(rawget(_G,"SERVER_LOG_LEVEL"))or 2)then return end
local c={}
for d=1,select("#",...)do c[d]=tostring(select(d,...))end
local e=string.gsub(table.concat(c," "),"\n+$","")
local f=string.format("[%s] %s",LEVEL_NAMES[b]or("L"..tostring(b)),e)
local g=(b>=4)and io.stderr or io.stdout
if g and g.write then g:write(f.."\n");g:flush()else print(f)end
end
end
function HeadlessStubs.installBitOps(a)
local b,c=pcall(a or require,"bit")
if not b or type(c)~="table"then return end
local d,e,f,g,h,i=
c.band,c.bor,c.bxor,c.bnot,c.lshift,c.rshift
local function j(a)return(a<0)and(a+4294967296)or a end
_G.andBit=rawget(_G,"andBit")or function(a,b)return j(d(tonumber(a)or 0,tonumber(b)or 0))end
_G.orBit=rawget(_G,"orBit")or function(a,b)return j(e(tonumber(a)or 0,tonumber(b)or 0))end
_G.xorBit=rawget(_G,"xorBit")or function(a,b)return j(f(tonumber(a)or 0,tonumber(b)or 0))end
_G.notBit=rawget(_G,"notBit")or function(a)return j(g(tonumber(a)or 0))end
_G.lShiftBit=rawget(_G,"lShiftBit")or function(a,b)
local c=tonumber(b)or 0
return(c<=0 or c>=32)and 0 or j(h(tonumber(a)or 0,c))
end
_G.rShiftBit=rawget(_G,"rShiftBit")or function(a,b)
local c=tonumber(b)or 0
return(c<=0 or c>=32)and 0 or j(i(tonumber(a)or 0,c))
end
end
local function buildPureLuaJson()
local a={}
local b=setmetatable({},{__tostring=function()return"null"end})
a.null=b
local c={['"']='\\"',['\\']='\\\\',['\b']='\\b',['\f']='\\f',['\n']='\\n',['\r']='\\r',['\t']='\\t'}
local d={['"']='"',['\\']='\\',['/']='/',b='\b',f='\f',n='\n',r='\r',t='\t'}
local function e(a)
return'"'..string.gsub(a,'[%z\1-\31\\"]',function(a)
return c[a]or string.format("\\u%04x",string.byte(a))
end)..'"'
end
local function f(a)
local b,c=0,0
for d in pairs(a)do
if type(d)~="number"or d<1 or math.floor(d)~=d then return false,0 end
if d>c then c=d end
b=b+1
end
if c>b*2 and c>16 then return false,0 end
return true,c
end
local function g(a,c)
if a==nil or a==b then return"null"end
local d=type(a)
if d=="boolean"then return a and"true"or"false"end
if d=="number"then
return(a~=a or a==math.huge or a==-math.huge)and"null"or string.format("%.14g",a)
end
if d=="string"then return e(a)end
if d=="table"then
if c[a]then error("cjson.encode: circular table reference")end
c[a]=true
local h,i=f(a)
local j={}
if h then
for k=1,i do j[k]=g(a[k],c)end
c[a]=nil
return"["..table.concat(j,",").."]"
end
for l,m in pairs(a)do
if m~=nil then j[#j+1]=e(tostring(l))..":"..g(m,c)end
end
c[a]=nil
return"{"..table.concat(j,",").."}"
end
return e(tostring(a))
end
local function h(a,b)
local c,d=string.find(a,"^[ \t\r\n]*",b)
return(d or(b-1))+1
end
local i
local function j(a,b)
local c,e,f={},b+1,#a
while e<=f do
local g=string.sub(a,e,e)
if g=='"'then return table.concat(c),e+1
elseif g=='\\'then
local h=string.sub(a,e+1,e+1)
if h=='u'then
local i=tonumber(string.sub(a,e+2,e+5),16)or 0
if i<0x80 then c[#c+1]=string.char(i)
elseif i<0x800 then c[#c+1]=string.char(0xC0+math.floor(i/64),0x80+(i%64))
else c[#c+1]=string.char(0xE0+math.floor(i/4096),0x80+(math.floor(i/64)%64),0x80+(i%64))end
e=e+6
else
c[#c+1]=d[h]or h
e=e+2
end
else
local j=string.find(a,'["\\]',e)
if not j then error("cjson.decode: unterminated string at "..tostring(b))end
c[#c+1]=string.sub(a,e,j-1)
e=j
end
end
error("cjson.decode: unterminated string at "..tostring(b))
end
i=function(a,c)
c=h(a,c)
local d=string.sub(a,c,c)
if d=='"'then return j(a,c)
elseif d=='{'then
local e={}
c=h(a,c+1)
if string.sub(a,c,c)=='}'then return e,c+1 end
while true do
c=h(a,c)
if string.sub(a,c,c)~='"'then error("cjson.decode: expected string key at "..tostring(c))end
local f,g
f,c=j(a,c)
c=h(a,c)
if string.sub(a,c,c)~=':'then error("cjson.decode: expected ':' at "..tostring(c))end
g,c=i(a,c+1)
if g~=b then e[f]=g end
c=h(a,c)
local k=string.sub(a,c,c)
if k=='}'then return e,c+1 end
if k~=','then error("cjson.decode: expected ',' or '}' at "..tostring(c))end
c=c+1
end
elseif d=='['then
local l,m={},0
c=h(a,c+1)
if string.sub(a,c,c)==']'then return l,c+1 end
while true do
local n
n,c=i(a,c)
m=m+1
if n==b then l[m]=nil else l[m]=n end
c=h(a,c)
local o=string.sub(a,c,c)
if o==']'then return l,c+1 end
if o~=','then error("cjson.decode: expected ',' or ']' at "..tostring(c))end
c=c+1
end
elseif string.sub(a,c,c+3)=="true"then return true,c+4
elseif string.sub(a,c,c+4)=="false"then return false,c+5
elseif string.sub(a,c,c+3)=="null"then return b,c+4
else
local p,q,r=string.find(a,"^(-?%d+%.?%d*[eE]?[+-]?%d*)",c)
local s=r and tonumber(r)
if not s then error("cjson.decode: invalid token at position "..tostring(c))end
return s,q+1
end
end
function a.encode(a)return g(a,{})end
function a.decode(a)
if type(a)~="string"then error("cjson.decode: expected string")end
local c,d=i(a,1)
if h(a,d)<=#a then error("cjson.decode: trailing characters")end
if c==b then return nil end
return c
end
return a
end
local function buildPureLuaAmf3(a)
local b,c=pcall(a or require,"ffi")
local d=(b and c)and c.new("union { double d; uint8_t b[8]; }")or nil
local function e(a)
if d then
d.d=a
if c.abi("le")then
return string.char(d.b[7],d.b[6],d.b[5],d.b[4],
d.b[3],d.b[2],d.b[1],d.b[0])
end
return c.string(d.b,8)
end
if a==0 then return"\0\0\0\0\0\0\0\0"end
local b=0
if a<0 then b=0x80;a=-a end
local e,f=math.frexp(a)
f,e=f+1022,(e*2-1)*(2^52)
local g,h=math.floor(e/(2^32)),e%(2^32)
return string.char(
b+math.floor(f/16),(f%16)*16+math.floor(g/65536),
math.floor(g/256)%256,g%256,
math.floor(h/16777216)%256,math.floor(h/65536)%256,
math.floor(h/256)%256,math.floor(h)%256
)
end
local function f(a,b)
local e,f,g,h,i,j,k,l=string.byte(a,b,b+7)
if d then
if c.abi("le")then
d.b[7],d.b[6],d.b[5],d.b[4]=e,f,g,h
d.b[3],d.b[2],d.b[1],d.b[0]=i,j,k,l
else
d.b[0],d.b[1],d.b[2],d.b[3]=e,f,g,h
d.b[4],d.b[5],d.b[6],d.b[7]=i,j,k,l
end
return d.d,b+8
end
if e==0 and f==0 and g==0 and h==0 and i==0 and j==0 and k==0 and l==0 then
return 0,b+8
end
local m=(e>=128)and-1 or 1
local n=(e%128)*16+math.floor(f/16)
local o=(f%16)*65536+g*256+h
local p=i*16777216+j*65536+k*256+l
return m*math.ldexp(1+(o*(2^32)+p)/(2^52),n-1023),b+8
end
local function g(a,b)
if b<0x80 then a[#a+1]=string.char(b)
elseif b<0x4000 then a[#a+1]=string.char(0x80+math.floor(b/128),b%128)
elseif b<0x200000 then
a[#a+1]=string.char(0x80+math.floor(b/16384),0x80+(math.floor(b/128)%128),b%128)
else
a[#a+1]=string.char(0x80+(math.floor(b/4194304)%128),0x80+(math.floor(b/32768)%128),
0x80+(math.floor(b/256)%128),b%256)
end
end
local function h(a,b)
local c=string.byte(a,b)
if not c then error("amf3.decode: unexpected EOF reading U29")end
if c<0x80 then return c,b+1 end
local d=string.byte(a,b+1)
if d<0x80 then return(c-0x80)*128+d,b+2 end
local e=string.byte(a,b+2)
if e<0x80 then return(c-0x80)*16384+(d-0x80)*128+e,b+3 end
local f=string.byte(a,b+3)
return(c-0x80)*4194304+(d-0x80)*32768+(e-0x80)*256+f,b+4
end
local function i(a,b,c)
if b==""then g(a,1);return end
local d=c[b]
if d then g(a,d*2);return end
c[#c+1]=b
c[b]=#c-1
g(a,(#b*2)+1)
a[#a+1]=b
end
local function j(a,b,c)
local d;d,b=h(a,b)
if(d%2)==0 then return c[math.floor(d/2)+1]or"",b end
local e=math.floor(d/2)
if e==0 then return"",b end
local f=string.sub(a,b,b+e-1)
c[#c+1]=f
return f,b+e
end
local function k(a,b,c,d)
if b==nil then a[#a+1]="\1";return end
local f=type(b)
if f=="boolean"then a[#a+1]=b and"\3"or"\2"
elseif f=="number"then
if b%1==0 and b>=-268435456 and b<=268435455 then
a[#a+1]="\4"
g(a,(b<0)and(b+0x20000000)or b)
else
a[#a+1]="\5";a[#a+1]=e(b)
end
elseif f=="string"then a[#a+1]="\6";i(a,b,c)
elseif f=="table"then
local h=d[b]
if h then a[#a+1]="\9";g(a,h*2);return end
d[#d+1]=b;d[b]=#d-1
local j=0
while rawget(b,j+1)~=nil do j=j+1 end
a[#a+1]="\9";g(a,(j*2)+1)
for l,m in pairs(b)do
if not(type(l)=="number"and l>=1 and l<=j and l%1==0)then
local n=tostring(l)
if n~=""then i(a,n,c);k(a,m,c,d)end
end
end
i(a,"",c)
for o=1,j do k(a,rawget(b,o),c,d)end
else
a[#a+1]="\6";i(a,tostring(b),c)
end
end
local function l(a,b,c,d)
local e=string.byte(a,b)
if not e then error("amf3.decode: unexpected EOF")end
b=b+1
if e==0x00 or e==0x01 then return nil,b
elseif e==0x02 then return false,b
elseif e==0x03 then return true,b
elseif e==0x04 then
local g;g,b=h(a,b)
return(g>=0x10000000)and(g-0x20000000)or g,b
elseif e==0x05 then return f(a,b)
elseif e==0x06 then return j(a,b,c)
elseif e==0x09 then
local i;i,b=h(a,b)
if(i%2)==0 then return d[math.floor(i/2)+1],b end
local k,m=math.floor(i/2),{}
d[#d+1]=m
while true do
local n,o
n,b=j(a,b,c)
if n==""then break end
o,b=l(a,b,c,d)
local p=tonumber(n)
m[(p and tostring(p)==n and p>k)and p or n]=o
end
for q=1,k do m[q],b=l(a,b,c,d)end
return m,b
elseif e==0x0A then
local r;r,b=h(a,b)
if(r%2)==0 then return d[math.floor(r/2)+1],b end
local s={}
d[#d+1]=s
if(math.floor(r/2)%2)==1 then
local t;t,b=j(a,b,c)
local u=(math.floor(r/8)%2)==1
local v,w=math.floor(r/16),{}
for x=1,v do w[x],b=j(a,b,c)end
for y=1,v do s[w[y]],b=l(a,b,c,d)end
if u then
while true do
local z;z,b=j(a,b,c)
if z==""then break end
s[z],b=l(a,b,c,d)
end
end
end
return s,b
elseif e==0x0C then
local A;A,b=h(a,b)
if(A%2)==0 then return d[math.floor(A/2)+1],b end
local B=math.floor(A/2)
local C=string.sub(a,b,b+B-1)
d[#d+1]=C
return C,b+B
end
error(string.format("amf3.decode: unsupported AMF3 marker 0x%02X at %d",e,b-1))
end
return{
encode=function(a)local b={};k(b,a,{},{});return table.concat(b)end,
decode=function(a)if type(a)~="string"or#a==0 then return nil end;local b=l(a,1,{},{});return b end,
}
end
local function buildZlibGameUtil(a)
local b,c=pcall(a or require,"ffi")
local d=nil
if b and c then
pcall(c.cdef,[[
      unsigned long compressBound(unsigned long sourceLen);
      int compress2(uint8_t *dest, unsigned long *destLen, const uint8_t *source, unsigned long sourceLen, int level);
      int uncompress(uint8_t *dest, unsigned long *destLen, const uint8_t *source, unsigned long sourceLen);
    ]])
for e,f in ipairs({"z","libz.so.1","libz.so","libz.dylib","zlib1"})do
local g,h=pcall(c.load,f)
if g and h then d=h;break end
end
end
local i=rawget(_G,"GameUtil")or{}
function i:getDPI()return 160 end
function i:getMicroSeconds()return math.floor((os.clock()%1)*1000000)end
function i:isDir(a)return false end
function i:unlink(a)if os and os.remove then pcall(os.remove,a)end end
function i:rmdir(a)if os and os.remove then pcall(os.remove,a)end end
function i:readdir(a)return CocosValueTypes.makeCCArray()end
function i:zipData(a)
if type(a)~="string"or#a==0 then return""end
if d and c then
local b=#a
local e=tonumber(d.compressBound(b))
local f,g=c.new("uint8_t[?]",e),c.new("unsigned long[1]",e)
if d.compress2(f,g,c.cast("const uint8_t*",a),b,6)==0 then
return c.string(f,g[0])
end
end
return"KZRAW:"..a
end
function i:unzipData(a)
if type(a)~="string"or#a==0 then return""end
if string.sub(a,1,6)=="KZRAW:"then return string.sub(a,7)end
if d and c then
local b,e=#a,math.max(#a*4,4096)
for f=1,8 do
local g,h=c.new("uint8_t[?]",e),c.new("unsigned long[1]",e)
local i=d.uncompress(g,h,c.cast("const uint8_t*",a),b)
if i==0 then return c.string(g,h[0])
elseif i==-5 then e=e*4
else break end
end
end
return a
end
_G.GameUtil=i
return i
end
function HeadlessStubs.installCodecs(a,b)
local c,d=a or require,b or require
if not rawget(_G,"cjson")then
local e,f=pcall(c,"cjson")
if e and type(f)=="table"then
_G.cjson=f
else
local g,h=pcall(d,"lib.json")
if g and type(h)=="table"and h.encode and h.decode then
h.null=h.null or setmetatable({},{__tostring=function()return"null"end})
_G.cjson=h
else
_G.cjson=buildPureLuaJson()
end
end
end
package.preload["cjson"]=package.preload["cjson"]or function()return _G.cjson end
package.loaded["cjson"]=package.loaded["cjson"]or _G.cjson
if not rawget(_G,"amf3")then
local i,j=pcall(c,"amf3")
_G.amf3=(i and type(j)=="table")and j or buildPureLuaAmf3(c)
end
package.preload["amf3"]=package.preload["amf3"]or function()return _G.amf3 end
package.loaded["amf3"]=package.loaded["amf3"]or _G.amf3
buildZlibGameUtil(c)
end
local function bindNoops(a,b)
local c=function()end
for d=1,#b do a[b[d]]=c end
end
local function bindConstReturns(a,b,c)
local d=function()return c end
for e=1,#b do a[b[e]]=d end
end
function HeadlessStubs.installCocosStubs(a)
CocosValueTypes.installAll()
local b,c,d=CocosValueTypes.makePoint,CocosValueTypes.makeSize,CocosValueTypes.makeRect
local e=CocosValueTypes.makeCCArray
local f={}
f.__index=f
bindNoops(f,{
"removeAllChildren","removeAllChildrenWithCleanup","removeChild","removeChildByTag",
"removeFromParent","removeFromParentAndCleanup","stopAllActions","stopAction","stopActionByTag",
"runAction","setOpacity","setColor","setCascadeOpacityEnabled","setCascadeColorEnabled",
"setFlipX","setFlipY","setFlippedX","setFlippedY","setRotation","setSkewX","setSkewY",
"setTouchEnabled","setTouchPriority","setTouchMode","setSwallowsTouches",
"registerScriptTouchHandler","unregisterScriptTouchHandler","registerScriptHandler","unregisterScriptHandler",
"scheduleUpdateWithPriorityLua","unscheduleUpdate","retain","release","autorelease",
"setShaderProgram","setShaderWithVertexShaderByteArray","setBlendFunc","setDisplayFrame",
"setTexture","setTextureRect","setCapInsets","setPreferredSize","setStencil","setInverted",
"setAlphaThreshold","setPercentage","setType","setMidpoint","setBarChangeRate","setReverseDirection",
"setString","setFontName","setFontSize","setDimensions","setHorizontalAlignment","setVerticalAlignment",
})
bindConstReturns(f,{"getOpacity"},255)
bindConstReturns(f,{"getRotation","getPercentage"},0)
bindConstReturns(f,{"getActionByTag","getParent","getTexture"},nil)
function f:getPosition()return self._pos.x,self._pos.y end
function f:getPositionX()return self._pos.x end
function f:getPositionY()return self._pos.y end
function f:setPosition(a,b)
if type(a)=="table"then self._pos.x,self._pos.y=tonumber(a.x or a[1])or 0,tonumber(a.y or a[2])or 0
else self._pos.x,self._pos.y=tonumber(a)or 0,tonumber(b)or 0 end
end
function f:setPositionX(a)self._pos.x=tonumber(a)or 0 end
function f:setPositionY(a)self._pos.y=tonumber(a)or 0 end
function f:getContentSize()return self._size end
function f:setContentSize(a,b)
self._size=(type(a)=="table")and c(a.width,a.height)or c(a,b)
end
function f:getAnchorPoint()return self._anchor end
function f:setAnchorPoint(a,c)
self._anchor=(type(a)=="table")and b(a.x,a.y)or b(a,c)
end
function f:getBoundingBox()return d(self._pos.x,self._pos.y,self._size.width,self._size.height)end
f.boundingBox=f.getBoundingBox
function f:convertToWorldSpace(a)return b(a)end
function f:convertToNodeSpace(a)return b(a)end
function f:setScale(a,b)self._scaleX=a or 1;self._scaleY=(b~=nil)and b or self._scaleX end
function f:setScaleX(a)self._scaleX=a or 1 end
function f:setScaleY(a)self._scaleY=a or 1 end
function f:getScale()return self._scaleX end
function f:getScaleX()return self._scaleX end
function f:getScaleY()return self._scaleY end
function f:setZOrder(a)self._z=tonumber(a)or 0 end
function f:getZOrder()return self._z end
function f:setTag(a)self._tag=tonumber(a)or-1 end
function f:getTag()return self._tag end
function f:setName(a)self._name=tostring(a or"")end
function f:getName()return self._name end
function f:setVisible(a)self._vis=(a~=false)end
function f:isVisible()return self._vis end
function f:addChild(a,b,c)
if a then
if b~=nil then a._z=tonumber(b)or 0 end
if c~=nil then a._tag=tonumber(c)or a._tag end
self._children[#self._children+1]=a
end
end
function f:getChildren()return e(self._children)end
function f:getChildrenCount()return#self._children end
function f:getChildByTag(a)
for b=1,#self._children do if self._children[b]._tag==a then return self._children[b]end end
return nil
end
function f:getChildByName(a)
for b=1,#self._children do if self._children[b]._name==a then return self._children[b]end end
return nil
end
local function g(a,d)
return setmetatable({
__tolua_type=d,
_pos=b(0,0),_size=c(1136,640),_anchor=b(0.5,0.5),
_scaleX=1,_scaleY=1,_z=0,_tag=-1,_name="",_vis=true,_enabled=true,_children={},
},a)
end
local function h(a)
local b=a.parent or f
local c=setmetatable({},{__index=b})
c.__index=c
if a.noops then bindNoops(c,a.noops)end
if a.zeros then bindConstReturns(c,a.zeros,0)end
if a.trues then bindConstReturns(c,a.trues,true)end
if a.falses then bindConstReturns(c,a.falses,false)end
if a.emptystrs then bindConstReturns(c,a.emptystrs,"")end
if a.methods then for d,e in pairs(a.methods)do c[d]=e end end
local h=a.typeName or a.name
local i=function()return g(c,h)end
local j={__proto=c,new=i,create=i}
if a.factories then
for k=1,#a.factories do j[a.factories[k]]=i end
end
if a.statics then
for l,m in pairs(a.statics)do j[l]=m end
end
return j,c
end
local i={
{name="CCObject"},
{name="CCNode"},
{name="CCScene"},
{name="CCLayer"},
{name="CCLayerColor"},
{name="CCLayerRGBA"},
{name="CCSprite",factories={"createWithTexture","createWithSpriteFrame","createWithSpriteFrameName"}},
{name="CCSpriteBatchNode",factories={"createWithTexture"}},
{name="CCBatchNode"},
{name="CCScale9Sprite",factories={"createWithSpriteFrame","createWithSpriteFrameName"},
methods={getScale9Image=function(a)return a end,getCapInsets=function()return d(0,0,0,0)end}},
{name="CCClippingNode"},
{name="CCDrawNode",noops={"drawDot","drawSegment","drawPolygon","clear"}},
{name="CCRenderTexture",noops={"begin","beginWithClear","endToLua","saveToFile"},
methods={getSprite=function()return g(f,"CCSprite")end}},
{name="CCProgressTimer"},
{name="CCLabelTTF",emptystrs={"getString"}},
{name="CCMenu",factories={"createWithItem","createWithArray"}},
{name="CCMenuItemSprite",noops={"registerScriptTapHandler","setEnabled"}},
{name="CCMenuItemLabel",noops={"registerScriptTapHandler","setEnabled"}},
{name="CCMenuItemFont",noops={"registerScriptTapHandler","setEnabled"}},
{name="CCTMXTiledMap",methods={layerNamed=function()return nil end,objectGroupNamed=function()return nil end,getMapSize=function()return c(0,0)end,getTileSize=function()return c(0,0)end}},
{name="CCScrollView",noops={"setDirection","setViewSize","setContainer","setContentOffset","setBounceable","setDelegate"},
methods={getContentOffset=function()return b(0,0)end,getViewSize=function(a)return a._size end}},
{name="CCEditBox",noops={"setText","setPlaceHolder","setPlaceholderFontColor","setFontColor","setMaxLength","setInputMode","setInputFlag","setReturnType","registerScriptEditBoxHandler"},
emptystrs={"getText"}},
}
for j=1,#i do
local k=i[j]
if rawget(_G,k.name)==nil then
rawset(_G,k.name,(h(k)))
end
end
local l,m=h({
name="Widget",
noops={
"setEnabled","setBright","setBrightStyle","setTouchEnabled","setSize","setSizePercent",
"setSizeType","setPositionType","setPositionPercent","setLayoutParameter","addTouchEventListener",
"ignoreContentAdaptWithSize","setFocused","setActionTag",
},
trues={"isEnabled","isBright","isTouchEnabled","hitTest","clippingParentAreaContainPoint"},
zeros={"getActionTag"},
methods={
getSize=function(a)return a._size end,
getCustomSize=function(a)return a._size end,
getLayoutSize=function(a)return a._size end,
getWorldPosition=function(a)return a._pos end,
getTouchStartPos=function()return b(0,0)end,
getTouchMovePos=function()return b(0,0)end,
getTouchEndPos=function()return b(0,0)end,
getVirtualRenderer=function(a)return a end,
getNodes=function(a)return a:getChildren()end,
clone=function(a)return g(getmetatable(a),a.__tolua_type)end,
},
})
local n={
{name="Widget",parent=m},
{name="Layout",aliases={"CCPanel"},parent=m,
noops={"setBackGroundImage","setBackGroundImageCapInsets","setBackGroundColor","setBackGroundColorType",
"setBackGroundColorOpacity","setBackGroundImageScale9Enabled","setClippingEnabled","setClippingType",
"setLayoutType","requestDoLayout","doLayout"},
falses={"isClippingEnabled","isBackGroundImageScale9Enabled"},
methods={getBackGroundImage=function()return nil end}},
{name="Button",parent=m,
noops={"loadTextures","loadTextureNormal","loadTexturePressed","loadTextureDisabled","setScale9Enabled",
"setTitleText","setTitleFontSize","setTitleFontName","setTitleColor","setTitleOffsetPosition",
"setTitleOffsetY","setPressedActionEnabled","setZoomScale"},
emptystrs={"getTitleText","getTexture"},
methods={getScale9Image=function(a)return a end,getTitleRenderer=function(a)return a end,getCapInsets=function()return d(0,0,0,0)end}},
{name="ImageView",parent=m,
noops={"loadTexture","setScale9Enabled"},emptystrs={"getTexture"},
methods={getScale9Image=function(a)return a end,getCapInsets=function()return d(0,0,0,0)end}},
{name="CheckBox",parent=m,
noops={"loadTextures","setSelectedState","addEventListenerCheckBox","addEventListener"},
falses={"getSelectedState","isSelected"}},
{name="Slider",parent=m,
noops={"loadBarTexture","loadSlidBallTextures","loadProgressBarTexture","setPercent","setScale9Enabled","addEventListenerSlider"},
zeros={"getPercent"},
methods={getScale9Image=function(a)return a end,getCapInsets=function()return d(0,0,0,0)end}},
{name="LoadingBar",parent=m,
noops={"loadTexture","setPercent","setDirection","setScale9Enabled"},
zeros={"getPercent"},
methods={getScale9Image=function(a)return a end,getCapInsets=function()return d(0,0,0,0)end}},
{name="Label",aliases={"Text"},typeName="Label",parent=m,
noops={"setText","setString","setFontSize","setFontName","setTextAreaSize","setTextHorizontalAlignment",
"setTextVerticalAlignment","enableShadow","enableOutline","setTouchScaleChangeEnabled"},
emptystrs={"getStringValue","getString"},zeros={"getStringLength","getFontSize"}},
{name="LabelAtlas",aliases={"TextAtlas"},typeName="LabelAtlas",parent=m,
noops={"setProperty","setStringValue","setString","setItemGap"},
emptystrs={"getStringValue","getString"},zeros={"getItemGap"}},
{name="LabelBMFont",aliases={"TextBMFont"},typeName="LabelBMFont",parent=m,
noops={"setFntFile","setText","setString"},emptystrs={"getStringValue","getString"}},
{name="TextField",parent=m,
noops={"setText","setPlaceHolder","setMaxLengthEnabled","setMaxLength","setPasswordEnabled",
"setPasswordStyleText","addEventListenerTextField","attachWithIME","detachWithIME"},
emptystrs={"getStringValue","getPlaceHolder"}},
{name="ScrollView",parent=m,
noops={"setDirection","setInnerContainerSize","scrollToTop","scrollToBottom","scrollToLeft","scrollToRight",
"scrollToPercentVertical","scrollToPercentHorizontal","jumpToTop","jumpToBottom","jumpToLeft",
"jumpToRight","jumpToPercentVertical","jumpToPercentHorizontal","setBounceEnabled",
"setInertiaScrollEnabled","setTouchMovedEnabled","setTouchEndSmoothMove","addEventListenerScrollView",
"addTouchEventListenerScrollView"},
trues={"isTouchMovedEnabled","isBounceEnabled"},
zeros={"getScrollToPercentVertical","getScrollToPercentHorizontal"},
methods={
getInnerContainer=function(a)return a end,
getInnerContainerSize=function(a)return a._size end,
getScrollViewTouchStartPos=function()return b(0,0)end,
getScrollViewTouchMovePos=function()return b(0,0)end,
getScrollViewTouchEndPos=function()return b(0,0)end,
}},
{name="ListView",parent=m,
noops={"setItemModel","pushBackDefaultItem","insertDefaultItem","pushBackCustomItem","insertCustomItem",
"removeItem","removeLastItem","removeAllItems","setItemsMargin","setGravity",
"refreshView","addEventListenerListView"},
zeros={"getCurSelectedIndex"},
methods={getItems=function()return e()end,getItem=function()return nil end}},
{name="PageView",parent=m,
noops={"addPage","insertPage","removePage","removePageAtIndex","removeAllPages","scrollToPage","addEventListenerPageView"},
zeros={"getCurPageIndex"},
methods={getPages=function()return e()end,getPage=function()return nil end}},
{name="TouchGroup",aliases={"UILayer"},parent=f,
noops={"removeWidget","clear","clearTouchStat"},
methods={
addWidget=function(a,b)a:addChild(b)end,
getWidgetByName=function(a,b)return a:getChildByName(b)end,
getWidgetByTag=function(a,b)return a:getChildByTag(b)end,
}},
}
_G.axui=rawget(_G,"axui")or{}
_G.ccui=rawget(_G,"ccui")or _G.axui
_G.ccs=rawget(_G,"ccs")or{}
for o=1,#n do
local p=n[o]
local q=h(p)
if rawget(_G,p.name)==nil then rawset(_G,p.name,q)end
_G.axui[p.name]=_G.axui[p.name]or q
_G.ccs[p.name]=_G.ccs[p.name]or q
if p.aliases then
for r=1,#p.aliases do
local s=p.aliases[r]
if rawget(_G,s)==nil then rawset(_G,s,q)end
_G.axui[s]=_G.axui[s]or q
end
end
end
local t={play=function()end,playWithIndex=function()end,stop=function()end,pause=function()end,resume=function()end,setSpeedScale=function()end,setMovementEventCallFunc=function()end,setFrameEventCallFunc=function()end}
local u=h({
name="CCArmature",
noops={"init","setBone"},
methods={getAnimation=function()return t end,getBone=function()return g(f,"CCBone")end},
})
_G.CCArmature=rawget(_G,"CCArmature")or u
_G.ccs.Armature=_G.ccs.Armature or u
_G.CCMovementData=rawget(_G,"CCMovementData")or h({name="CCMovementData"})
_G.CCTween=rawget(_G,"CCTween")or h({name="CCTween"})
_G.spine=rawget(_G,"spine")or{
SpineLuaAnimation=h({
name="SpineLuaAnimation",
noops={"setAnimation","addAnimation","clearTracks","setToSetupPose","setSkin","setTimeScale","registerSpineEventHandler","unregisterSpineEventHandler"},
statics={removeSkeletonData=function()end,removeAllSkeletonData=function()end},
}),
}
local v={create=function()return{reverse=function(a)return a end,copy=function(a)return a end}end,createWithTwoActions=function()return{}end}
for w,x in ipairs({
"CCMoveTo","CCMoveBy","CCScaleTo","CCScaleBy","CCRotateTo","CCRotateBy",
"CCFadeIn","CCFadeOut","CCFadeTo","CCTintTo","CCDelayTime","CCJumpTo",
"CCBezierTo","CCBezierBy","CCProgressTo","CCProgressFromTo","CCOrbitCamera",
"CCCardinalSplineTo","CCRipple3D","CCCallFunc","CCCallFuncN","CCSequence",
"CCSpawn","CCRepeat","CCRepeatForever","CCSpeed","CCEaseIn","CCEaseOut",
"CCEaseInOut","CCEaseSineIn","CCEaseBackOut","CCEaseBounceOut",
"CCEaseElasticOut","CCEaseExponentialOut","CCEaseExponentialInOut",
})do
if rawget(_G,x)==nil then rawset(_G,x,v)end
end
local function y(a,b,c,d)
if rawget(_G,a)~=nil then return end
local e=c or{}
local f=function()return e end
local g={getInstance=f,[b]=f}
if d then for h,i in pairs(d)do g[h]=i end end
rawset(_G,a,g)
end
local z={_timeScale=1}
function z:getTimeScale()return self._timeScale end
function z:setTimeScale(a)self._timeScale=tonumber(a)or 1 end
function z:scheduleScriptFunc()return 1 end
function z:unscheduleScriptEntry()end
local A=g(f,"CCScene")
y("CCDirector","sharedDirector",{
getScheduler=function()return z end,
getRunningScene=function()return A end,
getVisibleSize=function()return c(1136,640)end,
getWinSize=function()return c(1136,640)end,
getCurrentTime=function()return os.clock()end,
replaceScene=function()end,runWithScene=function()end,pushScene=function()end,popScene=function()end,
},{getCurrentTime=function()return os.clock()end})
y("CCEGLView","sharedOpenGLView",{
getFrameSize=function()return c(1136,640)end,
getDesignResolutionSize=function()return c(1136,640)end,
setDesignResolutionSize=function()end,
})
y("CCApplication","sharedApplication",{
getTargetPlatform=function()return _G.kTargetLinux end,
})
local B=(a and(a.."/"))or"./"
y("CCFileUtils","sharedFileUtils",{
getWritablePath=function()return B end,
fullPathForFilename=function(a,b)return tostring(b or"")end,
isFileExist=function(a,b)
if type(b)~="string"or b==""then return false end
local c=io.open(b,"rb")
if c then c:close();return true end
return false
end,
isDirectoryExist=function()return false end,
getSearchPaths=function()return{}end,
setSearchPaths=function()end,
addSearchPath=function()end,removeSearchPath=function()end,
removeAllPaths=function()end,purgeCachedEntries=function()end,
})
local C={}
y("CCUserDefault","sharedUserDefault",{
getBoolForKey=function(a,b,c)if C[b]==nil then return c and true or false end;return C[b]and true or false end,
setBoolForKey=function(a,b,c)C[b]=c and true or false end,
getIntegerForKey=function(a,b,c)return tonumber(C[b])or c or 0 end,
setIntegerForKey=function(a,b,c)C[b]=tonumber(c)or 0 end,
getStringForKey=function(a,b,c)return C[b]or c or""end,
setStringForKey=function(a,b,c)C[b]=tostring(c or"")end,
flush=function()end,
})
y("CCTextureCache","sharedTextureCache",{
textureForKey=function()return nil end,getTextureForKey=function()return nil end,
addImage=function()return nil end,removeUnusedTextures=function()end,
removeAllTextures=function()end,dumpCachedTextureInfo=function()end,
})
y("CCSpriteFrameCache","sharedSpriteFrameCache",{
addSpriteFramesWithFile=function()end,removeSpriteFramesFromFile=function()end,
spriteFrameByName=function()return nil end,
},{purgeSharedSpriteFrameCache=function()end})
y("CCAnimationCache","sharedAnimationCache",{},{purgeSharedAnimationCache=function()end})
y("CCArmatureDataManager","sharedArmatureDataManager",{
addArmatureFileInfo=function()end,removeArmatureFileInfo=function()end,
},{purge=function()end})
y("CCNotificationCenter","sharedNotificationCenter",{
registerScriptObserver=function()end,unregisterScriptObserver=function()end,
unregisterAllScriptObservers=function()end,postNotification=function()end,
})
y("GUIReader","shareReader",{
widgetFromJsonFile=function()return g(m,"Layout")end,
},{purge=function()end})
y("SceneReader","sharedSceneReader",{
createNodeWithSceneFile=function()return g(f,"CCNode")end,
},{purge=function()end})
y("ActionManager","shareManager",{
playActionByName=function()end,stopAllActions=function()end,releaseActions=function()end,
},{purge=function()end})
local D={}
bindNoops(D,{
"playBackgroundMusic","stopBackgroundMusic","pauseBackgroundMusic","resumeBackgroundMusic",
"rewindBackgroundMusic","preloadBackgroundMusic","setBackgroundMusicVolume",
"playEffect","stopEffect","stopAllEffects","pauseEffect","pauseAllEffects",
"resumeEffect","resumeAllEffects","preloadEffect","unloadEffect","setEffectsVolume",
"playEffectByID","playMusic","stopMusic","kill",
})
bindConstReturns(D,{"getBackgroundMusicVolume","getEffectsVolume"},1.0)
bindConstReturns(D,{"isBackgroundMusicPlaying"},false)
y("SimpleAudioEngine","sharedEngine",D,{purgeSharedEngine=function()end})
_G.AudioEngine=rawget(_G,"AudioEngine")or D
_G.CCMessageBox=rawget(_G,"CCMessageBox")or function(a,b)_G.log(4,tostring(b or"CCMessageBox")..": "..tostring(a))end
_G.CCLuaLog=rawget(_G,"CCLuaLog")or function(a)_G.log(2,tostring(a))end
_G.sendNotification=rawget(_G,"sendNotification")or function()end
end
local BT_KEYS={
[0]={32,{0x70,0x96,0xB2,0x9D,0xD0,0x52,0x19,0x9A,0x79,0xC6,0xD9,0x6C,0x6B,0xBD,0xDC,0x4C,0x51,0x52,0xAC,0xFA,0x99,0x5C,0x65,0x71,0x9B,0x06,0x80,0x4A,0x02,0x6E,0x20,0x02}},
[1]={32,{0x57,0xAE,0x6D,0x16,0x45,0x2E,0x43,0x74,0x61,0x76,0xF0,0xA4,0x7F,0x8C,0x91,0x79,0xBF,0x6E,0x3D,0x76,0xA6,0x88,0x8E,0x07,0x2C,0x12,0xED,0x22,0x86,0xCE,0x98,0xF7}},
[2]={32,{0x96,0x9D,0x52,0x9A,0xC6,0x6C,0xBD,0x4C,0x52,0xFA,0x5C,0x71,0x06,0x4A,0x6E,0x02,0x10,0x80,0x08,0x40,0x72,0x4C,0x56,0x29,0x97,0x4A,0x5B,0xE0,0x58,0x53,0x4D,0x38}},
[3]={32,{0x70,0xB2,0xD0,0x19,0x79,0xD9,0x6B,0xDC,0x51,0xAC,0x99,0x65,0x9B,0x80,0x02,0x20,0x40,0x04,0x04,0x01,0x99,0x05,0x10,0x9E,0xF0,0x70,0x04,0x87,0x27,0xB2,0x53,0xAF}},
[4]={10,{0x96,0xB2,0x9D,0x52,0x79,0xBD,0x5C,0x04,0xE0,0xCA}},
[5]={32,{0xB2,0x9D,0x52,0x9A,0x6C,0xBD,0x52,0xFA,0x71,0x6E,0x02,0x08,0x72,0x4C,0x29,0x5B,0x53,0x4D,0x3F,0x2F,0x33,0xF9,0xB6,0xCA,0x63,0x6D,0x43,0x61,0x7F,0x91,0x3D,0x2C}},
[6]={32,{0x9D,0x19,0x79,0xD9,0x6B,0xBD,0x51,0x99,0x65,0x71,0x9B,0x01,0x99,0x05,0x29,0x97,0x5B,0x87,0x27,0x53,0x53,0x4D,0xAF,0xCB,0x3F,0xAD,0x2F,0xB3,0x33,0x43,0x89,0x1B}},
[7]={32,{0x70,0x96,0xB2,0xD0,0x52,0x9A,0xC6,0x6C,0xDC,0x4C,0x52,0xAC,0xFA,0x5C,0x06,0x80,0x4A,0x02,0x6E,0x20,0x02,0x40,0x10,0x04,0x80,0x04,0x08,0x40,0x72,0x4C,0x10,0x56}},
[8]={32,{0x74,0x98,0x86,0xED,0x2C,0x8E,0xA6,0x3D,0xBF,0x91,0x7F,0xF0,0x61,0x43,0x45,0x6D,0x57,0x63,0x76,0xCA,0x5F,0x4B,0xB6,0x5D,0xF9,0x1B,0x43,0x33,0x2F,0x40,0x3F,0xCB}},
[9]={32,{0xF7,0xCE,0x22,0x12,0x07,0x88,0x76,0x6E,0x79,0x8C,0xA4,0x76,0x74,0x2E,0x16,0xAE,0xAF,0x18,0xB3,0xA3,0x98,0x38,0x44,0x33,0xEC,0x89,0x7C,0xB3,0xAD,0x16,0x3E,0xBE}},
[10]={32,{0xF7,0xED,0x07,0x3D,0xBF,0x79,0x91,0x7F,0x61,0x43,0x45,0x6D,0x57,0xAF,0x63,0xB3,0xA3,0x5F,0x4B,0x5D,0x33,0xF9,0x1B,0x89,0x43,0x33,0xB3,0x2F,0xAD,0x3F,0xCB,0xAF}},
[11]={32,{0x74,0x98,0xCE,0x86,0x22,0x12,0x2C,0x8E,0x88,0xA6,0x76,0x6E,0x8C,0xA4,0xF0,0x76,0x74,0x2E,0x16,0xAE,0x18,0x76,0xCA,0x98,0x38,0xB6,0x44,0xEC,0x7C,0x40,0x16,0x3E}},
[12]={32,{0xDA,0x15,0x7E,0x7F,0xB3,0x6D,0xAE,0x90,0xFF,0xB2,0x3D,0xF4,0x95,0x36,0x94,0x1E,0x30,0x84,0xFC,0xC1,0x27,0xB9,0xBA,0x75,0x59,0x26,0xA9,0xA7,0xCF,0x5F,0x06,0x77}},
[13]={32,{0xE4,0xCD,0x39,0x21,0xED,0x01,0xE1,0xFB,0xA6,0x61,0xF7,0xD6,0x86,0x48,0x4E,0xC2,0x0C,0x7C,0x07,0xA7,0x6D,0x3C,0xB8,0x39,0x27,0x46,0xD4,0xB9,0xA6,0x00,0x9E,0x7A}},
[14]={32,{0x06,0x4F,0x22,0xB3,0x3F,0x45,0x28,0x28,0xA3,0xA6,0xF5,0xD6,0xA1,0xCA,0x70,0x22,0x50,0x84,0x0C,0x41,0x0B,0x51,0x66,0xC7,0x87,0xBA,0x5F,0x67,0x7F,0x05,0xA0,0xE7}},
[15]={32,{0x48,0x6D,0x6B,0x13,0x9F,0xD7,0x99,0x9D,0xFE,0x93,0xC1,0x0C,0x86,0x4C,0x8E,0x42,0x14,0x84,0x09,0xD9,0x77,0x5C,0xF4,0x19,0x07,0x4E,0xE2,0x07,0x0A,0xA6,0xFC,0xF6}},
}
local function maybeDecryptBtHexCell(a,b)
if type(a)~="string"or#a<64 or(#a%2)~=0 then return a end
local c=string.sub(a,1,8)
if c~="FEFEFEFE"and c~="fefefefe"then return a end
local d,e=#a/2,{}
for f=1,d do
local g=tonumber(string.sub(a,f*2-1,f*2),16)
if not g then return a end
e[f]=g
end
local h=e[5]+e[6]*256+e[7]*65536+e[8]*16777216
local i,j=e[9],BT_KEYS[e[10]]
if h~=(d-32)or(i~=0 and i~=1)or not j then return a end
local k,l=j[1],j[2]
local m,n=h%k,{}
for o=0,h-1 do
local p=e[33+o]
if(o%2)==0 then p=b(p,l[((o+m)%k)+1])end
n[o+1]=string.char(p)
end
return table.concat(n)
end
local function splitPlain(a,b)
local c,d,e={},1,#b
while true do
local f=string.find(a,b,d,true)
if not f then c[#c+1]=string.sub(a,d);break end
c[#c+1]=string.sub(a,d,f-1)
d=f+e
end
return c
end
local function convertCell(a)
if a==nil or a==""then return nil end
if type(a)=="table"then
local b={}
for c,d in ipairs(a)do
local e=convertCell(d)
if e~=nil then b[#b+1]=e end
end
return b
end
return tonumber(a)or a
end
local DEAL_PARSERS={}
DEAL_PARSERS.attr_map=function(a)
local b={}
for c in string.gmatch(a or"","[^~]+")do
for d,e in string.gmatch(c,"(%w+)|(%w+)")do b[tonumber(d)]=tonumber(e)end
end
return b
end
DEAL_PARSERS.array_1=function(a)
local b={}
for c in string.gmatch(a or"","[^~]+")do
local d=tonumber(c)
if d~=nil then b[#b+1]=d end
end
return b
end
DEAL_PARSERS.array_2=function(a)
local b={}
for c in string.gmatch(a or"","[^,]+")do
local d={}
for e in string.gmatch(c,"[^|]+")do d[#d+1]=e end
if#d==1 then
local f=convertCell(d[1])
if f~=nil then b[#b+1]=f end
else
b[#b+1]=convertCell(d)
end
end
return b
end
DEAL_PARSERS.array=function(a)
local b={}
for c,d in ipairs(splitPlain(a or"",","))do
local e=splitPlain(d,"|")
if#e==1 then
local f=convertCell(d)
if f~=nil then b[#b+1]=f end
else
b[#b+1]=convertCell(e)
end
end
return b
end
DEAL_PARSERS.array2=function(a)
local b={}
for c,d in ipairs(splitPlain(a or"",","))do
local e=convertCell(splitPlain(d,"|"))
if e and#e>0 then b[#b+1]=e end
end
return b
end
DEAL_PARSERS.array3=function(a)
if a==nil or a==""then return nil end
local b={}
for c,d in ipairs(splitPlain(a,";"))do b[#b+1]=DEAL_PARSERS.array(d)end
return b
end
local DEFAULT_BATTLE_CONFIG={
key_index={
id=1,speed=2,attack_speed=3,round_limit=4,kill_rage_get=5,
undamage_arg1=6,undamage_arg2=7,shatter_defense=8,floating_damage=9,
hit_arg1=10,hit_arg2=11,dodge_arg1=12,dodge_arg2=13,
hit_min=14,hit_max=15,critical_arg1=16,critical_arg2=17,
anticritical_arg1=18,anticritical_arg2=19,crtical_min=20,crtical_max=21,
parry_arg1=22,parry_arg2=23,antiparry_arg1=24,antiparry_arg2=25,
parry_min=26,parry_max=27,show_hp_time=28,end_delay=29,
base_up_run=30,base_up_rate=31,show_delay=32,position=33,
force_melee_arg=34,intellect_magic_arg=35,lead_melee_arg=36,lead_magic_arg=37,
rage_max=38,default_rage=39,strikeskill_borrow_key=40,
strikeskill_borrow_fight_key=41,PVPEfloat=42,arr_limit_attr=43,
Absolute_Damage_pugong=44,Absolute_Damage_nugong=45,
},
type={},
cfg={
[1]={
1,600,5000,20,300,50,500,2000,200,0,10000,0,10000,
1500,10000,0,10000,0,10000,0,10000,0,10000,0,10000,
0,5000,1500,500,80,100,138,
{
{-50,100},{576,376},{541,254},{506,132},{471,10},{421,498},{446,376},{411,254},{376,132},{281,10},
{231,498},{266,376},{231,264},{196,132},{91,10},{41,498},{115,376},{80,274},{45,132},{-99,10},
{-149,498},{-184,376},{-219,254},{-254,132},{-289,10},
},
30,30,20,20,200,50,
{"phase_coef","fore_cast_move","tps","target_move","motion_id","alternatively","target_motion_id","EFFECT",
"PROCESS","hit_effect","missile_ids","missile_id_types","shock","shock_type","zoom_type","zoom_focus",
"zoom_scale","zoom_delay","rage_pic_id"},
{"channel","skip_dodge","skip_crit","skip_parry","attribute_init","attribute_grow","child_skill_id",
"exit_when_act_failed","pre_add_buffers","final_add_buffers","del_buffers_type","revive_type","target_id"},
2500,{109},{440,230,160,120,100,90},{880,460,320,240,200,180},
},
},
}
local TABLE_TO_DB_HINTS={
battle_config="fightBaseData",buff_condition="fightBaseData",buffer="fightBaseData",
target="fightBaseData",effect="fightBaseData",missile="fightBaseData",
battle_background="fightBaseData",battle_dialog="fightBaseData",battle_event="fightBaseData",
rage_pic="fightBaseData",hero="hero",monster="monster",monster_tmpl="monster",
skill="skill",item_godAnimal="godAnimal",item_topAnimal="topAnimal",
counsellor_hero="counsellor",ploy="ploy",
}
local function createSqliteCsvBridge(a,b,c)
local d=a or require
local e,f=pcall(d,"ffi")
if not e or not f then return nil end
pcall(f.cdef,[[
    typedef struct sqlite3 sqlite3;
    typedef struct sqlite3_stmt sqlite3_stmt;
    int sqlite3_open_v2(const char *filename, sqlite3 **ppDb, int flags, const char *zVfs);
    int sqlite3_close(sqlite3 *db);
    int sqlite3_prepare_v2(sqlite3 *db, const char *zSql, int nByte, sqlite3_stmt **ppStmt, const char **pzTail);
    int sqlite3_step(sqlite3_stmt *pStmt);
    int sqlite3_reset(sqlite3_stmt *pStmt);
    int sqlite3_finalize(sqlite3_stmt *pStmt);
    int sqlite3_bind_int64(sqlite3_stmt *pStmt, int idx, int64_t val);
    int sqlite3_bind_text(sqlite3_stmt *pStmt, int idx, const char *val, int n, void(*xDel)(void*));
    int sqlite3_column_count(sqlite3_stmt *pStmt);
    const char *sqlite3_column_name(sqlite3_stmt *pStmt, int N);
    const uint8_t *sqlite3_column_text(sqlite3_stmt *pStmt, int iCol);
    int sqlite3_column_bytes(sqlite3_stmt *pStmt, int iCol);
  ]])
local g=nil
for h,i in ipairs({"sqlite3","libsqlite3.so.0","libsqlite3.so","libsqlite3.dylib","sqlite3.dll"})do
local j,k=pcall(f.load,i)
if j and k then g=k;break end
end
if not g then return nil end
local l,m=pcall(d,"bit")
local n=(l and m and m.bxor)or _G.xorBit
local o={}
local p=os and os.getenv and os.getenv("KESTREL_DB_DIR")
if p and p~=""then o[#o+1]=p end
if b then
o[#o+1]=b.."/res/database"
o[#o+1]=b.."/Resources/res/database"
o[#o+1]=b.."/database"
end
if c then
o[#o+1]=c.."/../res/database"
o[#o+1]=c.."/database"
end
local q,r={},{}
local function s(a)
if q[a]~=nil then return q[a]end
local b=io.open(a,"rb")
if not b then q[a]=false;return nil end
b:close()
local c=f.new("sqlite3*[1]")
if g.sqlite3_open_v2(a,c,1,nil)~=0 or c[0]==nil then
q[a]=false
return nil
end
q[a]=c[0]
return c[0]
end
local function t(a,b)
local c=f.new("sqlite3_stmt*[1]")
local d="SELECT 1 FROM sqlite_master WHERE type='table' AND name=? LIMIT 1"
if g.sqlite3_prepare_v2(a,d,#d,c,nil)~=0 then return false end
local e=c[0]
g.sqlite3_bind_text(e,1,b,#b,nil)
local h=(g.sqlite3_step(e)==100)
g.sqlite3_finalize(e)
return h
end
local function u(a,b)
local c=(b or"")..":"..a
if r[c]then return s(r[c])end
local d={}
if b then d[#d+1]=b end
if TABLE_TO_DB_HINTS[a]then d[#d+1]=TABLE_TO_DB_HINTS[a]end
d[#d+1]=a
d[#d+1]="fightBaseData"
d[#d+1]="item"
for e,f in ipairs(o)do
for g,h in ipairs(d)do
local i=f.."/"..h..".db"
local j=s(i)
if j and t(j,a)then
r[c]=i
return j
end
end
end
return nil
end
local function v(a,b)
local c=g.sqlite3_column_text(a,b)
if c==nil then return""end
local d=f.string(c,g.sqlite3_column_bytes(a,b))
return n and maybeDecryptBtHexCell(d,n)or d
end
local function w(a,b)
g.sqlite3_reset(a)
local c=tonumber(b)
if c and tostring(c)==tostring(b)then
g.sqlite3_bind_int64(a,1,c)
else
local d=tostring(b)
g.sqlite3_bind_text(a,1,d,#d,nil)
end
if g.sqlite3_step(a)==100 then return true end
g.sqlite3_reset(a)
local e=tostring(b)
g.sqlite3_bind_text(a,1,e,#e,nil)
return g.sqlite3_step(a)==100
end
local x={order_="order",index_="index",limit_="limit"}
local function y(a,b)
local c=u(a,b)
if not c then return nil end
local d=f.new("sqlite3_stmt*[1]")
local e=string.format('SELECT * FROM "%s" WHERE id = 0 OR id = \'0\' LIMIT 1',a)
if g.sqlite3_prepare_v2(c,e,#e,d,nil)~=0 then return nil end
local h=d[0]
if g.sqlite3_step(h)~=100 then g.sqlite3_finalize(h);return nil end
local i=g.sqlite3_column_count(h)
local j,k,l={},{},0
for m=0,i-1 do
local n=x[f.string(g.sqlite3_column_name(h,m))]or f.string(g.sqlite3_column_name(h,m))
if n~="babeltime"then
l=l+1
j[n]=l
k[l]=(m==0)and""or v(h,m)
end
end
local o=v(h,i-1)
g.sqlite3_finalize(h)
local p=splitPlain(o,"\\~")
local q,r=splitPlain(p[1]or"",","),splitPlain(p[2]or"",",")
for s=1,#q do
local t=x[q[s]]or q[s]
if t~=""then
l=l+1
j[t]=l
k[l]=r[s]or""
end
end
local y=f.new("sqlite3_stmt*[1]")
local z=string.format('SELECT * FROM "%s" WHERE id = ? LIMIT 1',a)
if g.sqlite3_prepare_v2(c,z,#z,y,nil)~=0 then return nil end
local A=y[0]
local B,C={},{}
local function D(a,b)
local c=string.gsub(b or"","\\~",",")
local d=k[a]
if d=="script"then return c end
if d and d~=""and d~="0"and DEAL_PARSERS[d]then
local e=DEAL_PARSERS[d](c)
return(e==nil)and""or e
end
local f=convertCell(c)
return(f==nil)and""or f
end
local function E(a)
local b=C[a]
if b~=nil then return(b~=B)and b or nil end
if not w(A,a)then C[a]=B;return nil end
local c,d={},0
for e=0,i-2 do
d=d+1
c[d]=D(d,v(A,e))
end
local f=splitPlain(v(A,i-1),",")
for g=1,#q do
d=d+1
c[d]=D(d,f[g]or"")
end
local h=tonumber(a)
C[a]=c
if h then C[h]=c end
C[tostring(a)]=c
return c
end
local F=nil
local function G()
if F then return F end
F={}
local b=f.new("sqlite3_stmt*[1]")
local d=string.format('SELECT id FROM "%s" WHERE id != 0 AND id != \'0\'',a)
if g.sqlite3_prepare_v2(c,d,#d,b,nil)==0 then
local e=b[0]
while g.sqlite3_step(e)==100 do
local h=v(e,0)
F[#F+1]=tonumber(h)or h
end
g.sqlite3_finalize(e)
table.sort(F,function(a,b)
if type(a)=="number"and type(b)=="number"then return a<b end
return tostring(a)<tostring(b)
end)
end
return F
end
return{
key_index=j,
type=k,
cfg=setmetatable({},{
__index=function(a,b)return(b~=nil and b~=0 and b~="0")and E(b)or nil end,
}),
_getAllIds=G,
}
end
local function z(a,b)
local c=u(b,a)
if not c then return nil end
local d=f.new("sqlite3_stmt*[1]")
local e=string.format('SELECT * FROM "%s" WHERE id = ? LIMIT 1',b)
if g.sqlite3_prepare_v2(c,e,#e,d,nil)~=0 then return nil end
local h=d[0]
local i=g.sqlite3_column_count(h)
local j=CocosValueTypes.makeCCArray()
for k=0,i-1 do
j:addObject(CocosValueTypes.makeCCString(f.string(g.sqlite3_column_name(h,k))))
end
return{
__tolua_type="CTable",
getColumnName=function()return j end,
getRowById=function(a,b)
if b==nil or not w(h,b)then return nil end
local c=CocosValueTypes.makeCCArray()
for d=0,i-1 do
c:addObject(CocosValueTypes.makeCCString(v(h,d)))
end
return c
end,
getIdsByConditionStr=function(a,d)
local e=f.new("sqlite3_stmt*[1]")
local h=string.format('SELECT id FROM "%s" WHERE %s',b,tostring(d or"1=1"))
if g.sqlite3_prepare_v2(c,h,#h,e,nil)~=0 then return nil end
local i=e[0]
local j=CocosValueTypes.makeCCArray()
while g.sqlite3_step(i)==100 do
j:addObject(CocosValueTypes.makeCCString(v(i,0)))
end
g.sqlite3_finalize(i)
return j
end,
}
end
return{loadTable=y,loadCTable=z}
end
function HeadlessStubs.installDataFallbacks(a,b,c,d)
local e=createSqliteCsvBridge(a,c,d)
HeadlessStubs._sqliteBridge=e
if rawget(_G,"CConfigurationManager")==nil then
local f={}
local g={
getTable=function(a,b,c)
if not e then return nil end
local d=string.match(tostring(b or""),"([^/\\]+)%.db$")or tostring(b or"")
local g=d..":"..tostring(c or"")
if not f[g]then
f[g]=e.loadCTable(d,c)
end
return f[g]
end,
}
_G.CTable=rawget(_G,"CTable")or{}
_G.CConfigurationManager={
sharedConfigurationManager=function(a,b)
if b then f={}end
return g
end,
}
end
local h=package.loaders or package.searchers
if h and not HeadlessStubs._loaderInstalled then
HeadlessStubs._loaderInstalled=true
h[#h+1]=function(a)
local c=string.gsub(string.gsub(tostring(a or""),"^%./",""),"^scripts/","")
if c=="svnversion"then
return function()
local a,c=pcall(b,"version")
local d=(a and type(c)=="table"and c.svn)or 0
local e=(a and type(c)=="table"and c.csvSvn)or 0
if _G.g then
_G.g.svnVersion=_G.g.svnVersion or d
_G.g.csvSvnVersion=_G.g.csvSvnVersion or e
_G.g.svnversion=_G.g.svnversion or{scripts=d,csv=e}
end
return(_G.g and _G.g.svnversion)or{scripts=d,csv=e}
end
end
local d=string.match(c,"^csv[%.%/]([%w_]+)$")
if d then
return function()
if e then
local a=e.loadTable(d,HeadlessStubs._pendingDbHint)
if a then return a end
end
return(d=="battle_config")and DEFAULT_BATTLE_CONFIG or{key_index={id=1},type={},cfg={}}
end
end
return nil
end
end
end
function HeadlessStubs.enhanceServerCsvReader(a)
local b,c=pcall(a,"game.dbReader.serverCsvLuaReader.ServerCsvLuaReader")
if b and type(c)=="table"and not c._kestrelPatched then
c._kestrelPatched=true
local d,e=c.ctor,c.getAllIds
c.ctor=function(a,b)
HeadlessStubs._pendingDbHint=b and b.databaseName or nil
local c,e=pcall(d,a,b)
HeadlessStubs._pendingDbHint=nil
if not c then error(e,2)end
end
c.getAllIds=function(a)
if a._csvTb and a._csvTb._getAllIds then return a._csvTb._getAllIds()end
return e(a)
end
end
end
local CORE_READER_RECIPES={
battleConfigReader={mod="game.dbReader.BattleConfigReader",args={}},
buff_conditionReader={mod="game.dbReader.Buff_conditionReader",args={}},
bufferReader={mod="game.dbReader.BufferReader",args={}},
heroReader={mod="game.dbReader.HeroReader",args={}},
monsterReader={mod="game.dbReader.MonsterReader",args={}},
monsterTmplReader={mod="game.dbReader.MonsterTmplReader",args={}},
skillReader={mod="game.dbReader.SkillReader",args={}},
targetReader={mod="game.dbReader.TargetReader",args={}},
godAnimalInfoReader={mod="game.dbReader.GodAnimalInfoReader",args={}},
topAnimalInfoReader={mod="game.dbReader.TopAnimalInfoReader",args={}},
counsellorInfoReader={mod="game.dbReader.CounsellorInfoReader",args={}},
currentConfigReader={mod="game.dbReader.CurrentConfigReader",args={}},
openSwitchReader={mod="game.dbReader.OpenSwitchReader",args={}},
vipReader={mod="game.dbReader.VipReader",args={}},
}
local function parseArgsList(a)
if not a or string.match(a,"^%s*$")then return{}end
local b=(_G.loadstring or load)("return {"..a.."}")
if b then
local c,d=pcall(b)
if c and type(d)=="table"then return d end
end
return{}
end
function HeadlessStubs.createLazyDatabaseManager(a,b)
local c=b or require
HeadlessStubs.enhanceServerCsvReader(c)
local d={}
for e,f in pairs(CORE_READER_RECIPES)do d[e]=f end
if a then
local g=io.open(a.."/game/manager/DatabaseManager.lua","rb")
if g then
for h in g:lines()do
local i=string.gsub(h,"%-%-.*$","")
local j,k,l=string.match(
i,"^%s*([%w_]+)%s*=.-require%s*%(%s*[\"']([^\"']+)[\"']%s*%)%s*:%s*new%s*%((.-)%)"
)
if j and k then d[j]={mod=k,args=parseArgsList(l)}end
end
g:close()
end
end
local m=_G.unpack or table.unpack
local n,o=pcall(c,"game.manager.DatabaseManager")
local p=(n and type(o)=="table"and type(o.ins)=="function")and o:ins()or nil
local q=c("lib.Class"):extend("game.manager.DatabaseManager")
local r=nil
local function s(a)
local b=d[a]
if b then
local e,f=pcall(c,b.mod)
if e and type(f)=="table"and f.new then return f:new(m(b.args))end
end
if p and type(o.READER_SPECS)=="table"and o.READER_SPECS[a]~=nil then
local g,h=pcall(function()return p[a]end)
if g and h~=nil then return h end
end
local i=string.match(a,"^(.+)Reader$")
if i then
local j=string.upper(string.sub(i,1,1))..string.sub(i,2).."Reader"
local k,l=pcall(c,"game.dbReader."..j)
if k and type(l)=="table"and l.new then return l:new()end
local n,q=pcall(c,"game.dbReader.CommonDbReader")
if n and type(q)=="table"and q.new then return q:new(i,i,true)end
end
return nil
end
function q:ins()
if not r then
r=setmetatable({__type="object",_NAME=q._NAME},{
__index=function(a,b)
local c=rawget(q,b)
if c~=nil then return c end
if type(b)=="string"then
local d=s(b)
if d~=nil then rawset(a,b,d);return d end
end
return nil
end,
})
end
return r
end
package.loaded["game/manager/DatabaseManager"]=q
package.loaded["game.manager.DatabaseManager"]=q
return q:ins()
end
return HeadlessStubs
