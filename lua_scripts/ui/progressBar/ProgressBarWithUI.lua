module(...,seeall("ui.progressBar.BaseProgressBar"),package.seeall)
function ctor(a,b,c)
local d,e,f,g,h=a:_groupImgInfo(b)
super.ctor(a,d,e,f,g,h)
a:setDotWidget(c)
local i=b:getParent()
local j=b:getZOrder()
if i then
local k,l=b:getPosition()
k=k-b:getSize().width/2
l=l-b:getSize().height/2
a:setBarWidthAndHeight(b:getSize().width,b:getSize().height)
a:setPercent(0)
a:setPosition(ccp(k,l))
b:removeFromParentAndCleanup(true)
i:addChild(a,j)
end
end
function _groupImgInfo(a,b)
local c=b:getTexture()
local d=b:getCapInsets()
return c,d.origin.x,d.origin.y,d.size.width,d.size.height
end
function _splitScale9(a,b)
local c="x%d+y%d+w%d+h%d+"
local d=string.match(b,c)
if d==nil then
Logger.showTrace("ProgressBar中的参数pathName中没有找到九宫格，pathName为"..b)
return 1,1,1,1
end
d=string.gsub(d,"x","")
d=string.gsub(d,"[%a.]","/")
local e=a:_split(d,"/")
return e[1],e[2],e[3],e[4]
end
function _split(a,b,c)
local d={}
local e=1
local f=string.len(c)
while(true)do
local g=string.find(b,c,e)
if(not g)then
local h=table.getn(d)
table.insert(d,h+1,string.sub(b,e))
break
end
local i=string.sub(b,e,g-1)
local j=table.getn(d)
table.insert(d,j+1,i)
e=g+f
end
return d
end
