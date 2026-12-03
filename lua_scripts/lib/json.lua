local math=require('math')
local string=require("string")
local table=require("table")
local base=_G
module("json")
local decode_scanArray
local decode_scanComment
local decode_scanConstant
local decode_scanNumber
local decode_scanObject
local decode_scanString
local decode_scanWhitespace
local encodeString
local isArray
local isEncodable
function encode(a)
if a==nil then
return"null"
end
local b=base.type(a)
if b=='string'then
return'"'..encodeString(a)..'"'
end
if b=='number'or b=='boolean'then
return base.tostring(a)
end
if b=='table'then
local c={}
local d,e=isArray(a)
if d then
for f=1,e do
table.insert(c,encode(a[f]))
end
else
for g,h in base.pairs(a)do
if isEncodable(g)and isEncodable(h)then
table.insert(c,'"'..encodeString(g)..'":'..encode(h))
end
end
end
if d then
return'['..table.concat(c,',')..']'
else
return'{'..table.concat(c,',')..'}'
end
end
if b=='function'and a==null then
return'null'
end
base.assert(false,'encode attempt to encode unsupported type '..b..':'..base.tostring(a))
end
function decode(a,b)
b=b and b or 1
b=decode_scanWhitespace(a,b)
base.assert(b<=string.len(a),'Unterminated JSON encoded object found at position in ['..a..']')
local c=string.sub(a,b,b)
if c=='{'then
return decode_scanObject(a,b)
end
if c=='['then
return decode_scanArray(a,b)
end
if string.find("+-0123456789.e",c,1,true)then
return decode_scanNumber(a,b)
end
if c==[["]]or c==[[']]then
return decode_scanString(a,b)
end
if string.sub(a,b,b+1)=='/*'then
return decode(a,decode_scanComment(a,b))
end
return decode_scanConstant(a,b)
end
function null()
return null
end
function decode_scanArray(a,b)
local c={}
local d=string.len(a)
base.assert(string.sub(a,b,b)=='[','decode_scanArray called but array does not start at position '..b..' in string:\n'..a)
b=b+1
repeat
b=decode_scanWhitespace(a,b)
base.assert(b<=d,'JSON String ended unexpectedly scanning array.')
local e=string.sub(a,b,b)
if(e==']')then
return c,b+1
end
if(e==',')then
b=decode_scanWhitespace(a,b+1)
end
base.assert(b<=d,'JSON String ended unexpectedly scanning array.')
object,b=decode(a,b)
table.insert(c,object)
until false
end
function decode_scanComment(a,b)
base.assert(string.sub(a,b,b+1)=='/*',"decode_scanComment called but comment does not start at position "..b)
local c=string.find(a,'*/',b+2)
base.assert(c~=nil,"Unterminated comment in string at "..b)
return c+2
end
function decode_scanConstant(a,b)
local c={["true"]=true,["false"]=false,["null"]=nil}
local d={"true","false","null"}
for e,f in base.pairs(d)do
if string.sub(a,b,b+string.len(f)-1)==f then
return c[f],b+string.len(f)
end
end
base.assert(nil,'Failed to scan constant from string '..a..' at starting position '..b)
end
function decode_scanNumber(a,b)
local c=b+1
local d=string.len(a)
local e="+-0123456789.e"
while(string.find(e,string.sub(a,c,c),1,true)
and c<=d
)do
c=c+1
end
local f='return '..string.sub(a,b,c-1)
local g=base.loadstring(f)
base.assert(g,'Failed to scan number [ '..f..'] in JSON string at position '..b..' : '..c)
return g(),c
end
function decode_scanObject(a,b)
local c={}
local d=string.len(a)
local e,f
base.assert(string.sub(a,b,b)=='{','decode_scanObject called but object does not start at position '..b..' in string:\n'..a)
b=b+1
repeat
b=decode_scanWhitespace(a,b)
base.assert(b<=d,'JSON string ended unexpectedly while scanning object.')
local g=string.sub(a,b,b)
if(g=='}')then
return c,b+1
end
if(g==',')then
b=decode_scanWhitespace(a,b+1)
end
base.assert(b<=d,'JSON string ended unexpectedly scanning object.')
e,b=decode(a,b)
base.assert(b<=d,'JSON string ended unexpectedly searching for value of key '..e)
b=decode_scanWhitespace(a,b)
base.assert(b<=d,'JSON string ended unexpectedly searching for value of key '..e)
base.assert(string.sub(a,b,b)==':','JSON object key-value assignment mal-formed at '..b)
b=decode_scanWhitespace(a,b+1)
base.assert(b<=d,'JSON string ended unexpectedly searching for value of key '..e)
f,b=decode(a,b)
c[e]=f
until false
end
function decode_scanString(a,b)
base.assert(b,'decode_scanString(..) called without start position')
local c=string.sub(a,b,b)
base.assert(c==[[']]or c==[["]],'decode_scanString called for a non-string')
local d=false
local e=b+1
local f=false
local g=string.len(a)
repeat
local h=string.sub(a,e,e)
if not d then
if h==[[\]]then
d=true
else
f=h==c
end
else
d=false
end
e=e+1
base.assert(e<=g+1,"String decoding failed: unterminated string at position "..e)
until f
local i='return '..string.sub(a,b,e-1)
local j=base.loadstring(i)
base.assert(j,'Failed to load string [ '..i..'] in JSON4Lua.decode_scanString at position '..b..' : '..e)
return j(),e
end
function decode_scanWhitespace(a,b)
local c=" \n\r\t"
local d=string.len(a)
while(string.find(c,string.sub(a,b,b),1,true)and b<=d)do
b=b+1
end
return b
end
function encodeString(a)
a=string.gsub(a,'\\','\\\\')
a=string.gsub(a,'"','\\"')
a=string.gsub(a,"'","\\'")
a=string.gsub(a,'\n','\\n')
a=string.gsub(a,'\t','\\t')
return a
end
function isArray(a)
local b=0
for c,d in base.pairs(a)do
if(base.type(c)=='number'and math.floor(c)==c and 1<=c)then
if(not isEncodable(d))then return false end
b=math.max(b,c)
else
if(c=='n')then
if d~=table.getn(a)then return false end
else
if isEncodable(d)then return false end
end
end
end
return true,b
end
function isEncodable(a)
local b=base.type(a)
return(b=='string'or b=='boolean'or b=='number'or b=='nil'or b=='table')or(b=='function'and a==null)
end
