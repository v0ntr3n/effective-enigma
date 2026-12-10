module(...,package.seeall)
RichTextConst=g.richTextConst
specialCharTb={
}
specialCharTb["\\>"]="≥≥ææ"
specialCharTb["\\<"]="≤≤ææ"
specialCharTb["\\@"]="™™ææ"
specialCharTb["\\|"]="««ææ"
function createExpressionByName(a,b,c)
local d
if not b then
Logger.showFatal("错误的表情名字")
else
d=g.expressionConst.getIdByName(b)
if not d then
Logger.showFatal(string.format("错误的表情名字%s",tostring(b)))
end
end
return a:createExpressionById(d,c)
end
function createExpressionById(a,b,c)
local d=CCSprite:create(string.format("%sexpression/%d.png",g.resPathConst.GameImage,b))
d:setContentSize(CCSizeMake(c,c))
d:setScale(c/64)
return d
end
function createADVLabel(a,b,c)
if not c then
c={}
end
local d=Label:create()
local e
local f
e=b.text or c.text
if e then
d:setText(e)
end
e=b.fontName or c.fontName
if e then
d:setFontName(e)
end
e=b.fontSize or c.fontSize
if e then
d:setFontSize(e)
end
e=b.color or c.color
if e then
d:setColor(e)
end
e=b.sizeArea or c.sizeArea
if e then
d:setTextAreaSize(e)
end
e=b.alignHorizontal or c.alignHorizontal
if e then
d:setTextHorizontalAlignment(e)
end
e=b.alignVertical or c.alignVertical
if e then
d:setTextVerticalAlignment(e)
end
e=b.StrokeColor or c.StrokeColor
f=b.StrokeSize or c.StrokeSize
if(b.isStroke==true or c.isStroke==true)then
g.util.addLabelStroke(d,e,f)
end
if b.func then
d:setTouchEnabled(true)
d:addTouchEventListener(
function(a,c)
b.func(a,c)
end
)
end
return d
end
function createRichTextFromTable(a,b,c,d)
local e=RichText:create()
local f
if not b then
b={}
end
if not d then
d={}
end
local g,h,i,j,k,l
for m,n in ipairs(b)do
if not n.type then
n.type=d.type or RichTextConst.TYPE_NORMAL_TEXT
end
if n.type==RichTextConst.TYPE_NORMAL_TEXT then
g=n.color or d.color or ccc3(0xff,0xff,0xff)
h=n.opacity or d.opacity or 255
i=n.text or d.text or""
j=n.fontName or d.fontName or"FZYHK--GBK1-0.ttf"
k=n.fontSize or d.fontSize or 20
f=RichElementText:create(0,g,h,i,j,k)
elseif n.type==RichTextConst.TYPE_ADV_TEXT then
f=RichElementCustomNode:create(0,n.color or d.color or ccc3(0xff,0xff,0xff),n.opacity or d.opacity or 255,a:createADVLabel(n,d))
elseif n.type==RichTextConst.TYPE_IMAGE then
elseif n.type==RichTextConst.TYPE_CUSTOM then
f=RichElementCustomNode:create(0,ccc3(0xff,0xff,0xff),255,n.node)
elseif n.type==RichTextConst.TYPE_EXPRESSION then
if not n.expSize then
n.expSize=30
end
f=RichElementCustomNode:create(0,ccc3(0xff,0xff,0xff),255,a:createExpressionByName(n.text,n.expSize))
end
e:pushBackElement(f)
end
local _autoHeight226=false
if(c)then
local _cw=tonumber(c.width)or 0
local _ch=tonumber(c.height)or 0
if _cw<40 then _cw=40 end
if _ch<=0 then _ch=0 _autoHeight226=true end
e:setSize(CCSize(_cw,_ch))
e:ignoreContentAdaptWithSize(false)
end
e:formatText()
if _autoHeight226 then
local _rawSetAnchor=e.setAnchorPoint
if _rawSetAnchor then
_rawSetAnchor(e,ccp(0.5,1))
e.setAnchorPoint=function(self,a1,a2)
if type(a1)=="number"then _rawSetAnchor(self,ccp(a1,1-(tonumber(a2)or 0)))elseif a1 then _rawSetAnchor(self,ccp(a1.x,1-a1.y))end
end
end
end
return e
end
function hypertextToTable(a,b)
local c=""
local d,e,f,g,h,i
local j,l=string.find(b,"<.->")
if j==1 then
h,i=string.find(b,"<.->",l+1)
if h==l+1 then
c=string.sub(b,j+1,l-1)
local m=string.sub(b,l+1)
b=m
end
end
for n,o in pairs(specialCharTb)do
b=string.gsub(b,n,o)
end
local p=#b
j,l=0,0
local q={}
while true do
if p==l then
break
end
h,i=string.find(
b,"<.->.-@|",l+1)
if not i then
local r={}
r.text=string.sub(b,l+1,p)
table.insert(q,r)
break
end
if l+1~=h then
local s={}
s.text=string.sub(b,l+1,h-1)
table.insert(q,s)
end
local t=string.sub(b,h,i)
local u={}
d,e=string.find(t,"<.->")
local w=string.sub(t,d+1,e-1)
u.text=string.sub(t,e+1,-3)
if u.text~=""then
for x in string.gmatch(w,".-=.-,")do
k,v=string.match(x,"(.-)=(.-),")
u[k]=v
end
a:formatTb(u)
table.insert(q,u)
end
j,l=h,i
end
for y,z in ipairs(q)do
for A,B in pairs(specialCharTb)do
z.text=string.gsub(z.text,A,B)
end
end
local C={}
for D in string.gmatch(c,".-=.-,")do
k,v=string.match(D,"(.-)=(.-),")
C[k]=v
end
local E=C
a:formatTb(E)
return q,E
end
function formatTb(a,b)
if b.tp then
b.type=tonumber(b.tp)
b.tp=nil
end
if b.fn then
b.fontName=b.fn
b.fn=nil
end
if b.fs then
b.fontSize=tonumber(b.fs)
b.fs=nil
end
if b.es then
b.expSize=tonumber(b.es)
b.es=nil
end
if b.c then
local c=tonumber(string.sub(b.c,1,2),16)
local d=tonumber(string.sub(b.c,3,4),16)
local e=tonumber(string.sub(b.c,5,6),16)
b.color=ccc3(c,d,e)
b.c=nil
end
end
function createFormatRichText(a,b,c,d)
end
function reviseRichTextString_f(a,b)
b=string.gsub(b,"\\>","≥≥≥ææ")
b=string.gsub(b,"\\<","≤≤ææ")
b=string.gsub(b,"\\@","™™ææ")
b=string.gsub(b,"\\|","««ææ")
local c=a:findStr_f(b,"<.->")
local d=a:findStr_f(b,"@|")
local e={}
local f={}
for g=#c-1,1,-2 do
local h=c[g]
local i=c[g+1]
local j=false
for k=1,#d,2 do
if d[k]>h then
local l=d[k]
local m=d[k+1]
table.remove(d,k+1)
table.remove(d,k)
e[#e+1]={h,i,l,m}
j=true
break
end
end
if not j then
f[#f+1]={h,i}
end
end
local n={}
local o=string.len(b)
local p=o
local q=1
for r=1,#e,1 do
local s=e[r]
q=s[4]+1
if q<p then
local t=a:groupRichText_f(b,q,p)
table.insert(n,1,t)
end
q=s[1]
p=s[4]
local u=a:groupRichText_f(b,q,p)
table.insert(n,1,u)
p=s[1]-1
end
q=1
if p<1 then p=1 end
local v="<>"
if q~=p then
local w=string.sub(b,q,p)
if string.sub(w,1,1)~="<"then
v=string.format("<><>%s@|",w)
else
v=w
end
end
for x,y in ipairs(n)do
v=string.format("%s%s",v,y)
end
v=string.gsub(v,"≥≥≥ææ",">")
v=string.gsub(v,"≤≤ææ","<")
v=string.gsub(v,"™™ææ","@")
v=string.gsub(v,"««ææ","|")
return v
end
function groupRichText_f(a,b,c,d)
local e=string.sub(b,c,d)
local f=string.find(e,"<.-@|")
if f==nil then
e=string.format("<>%s@|",e)
end
return e
end
function findStr_f(a,b,c)
local d={}
local e=0
local f=0
local g=0
while true do
e,f=string.find(b,c,f+1)
if e==nil then break end
d[g+1]=e
d[g+2]=f
g=g+2
end
return d
end
