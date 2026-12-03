module(...,seeall("ui.BaseUI"),package.seeall)
country_map={}
country_map[1]="country_1"
country_map[2]="country_2"
country_map[3]="country_3"
country_map[4]="country_4"
country_map[5]="country_5"
country_small_map={}
country_small_map[1]="public_icon_wei"
country_small_map[2]="public_icon_shu"
country_small_map[3]="public_icon_wu"
country_small_map[4]="public_icon_qun"
country_3_map={}
country_3_map[1]="public_icon_wei3"
country_3_map[2]="public_icon_shu3"
country_3_map[3]="public_icon_wu3"
country_3_map[4]="public_icon_qun3"
function createInstance()
return ImageView:create()
end
function ctor(a,b,...)
super.ctor(a,b,...)
a:init()
end
function init(a)
end
function setId(a,b)
local c=country_map[b]
a:setVisible(c~=nil)
if(c)then
local d=string.format("%scountry/%s.png",g.resPathConst.GameImage,c)
a:loadTexture(d)
end
end
function setIdOfSmallIcon(a,b)
local c=country_small_map[b]
a:setVisible(c~=nil)
if(c)then
local d=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,c)
a:loadTexture(d)
end
end
function setIdOf3Icon(a,b)
local c=country_map[b]
a:setVisible(c~=nil)
if(c)then
local d=string.format("%scountry/%s.png",g.resPathConst.GameImage,c)
a:loadTexture(d)
end
end
