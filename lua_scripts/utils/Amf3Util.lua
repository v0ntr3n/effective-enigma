module(...,package.seeall)
function amf2hex(a,b)
local c=string.gsub(b,"(.)",function(a)return string.format("%02X",string.byte(a))end)
return c
end
function hex2Amf(a,b)
local c=string.gsub(b,"(..)",function(a)return string.char(tonumber(a,16))end)
return c
end
function object2hex(a,b)
local c=amf3 .encode(b)
return a:amf2hex(c)
end
function hex2Object(a,b)
local c=a:hex2Amf(b)
return amf3 .decode(c)
end
