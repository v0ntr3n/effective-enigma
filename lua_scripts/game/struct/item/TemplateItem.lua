module(...,seeall("lib.Class"),package.seeall)
templateId=nil
tempItemType=nil
num=nil
dbItem=nil
function ctor(a,...)
super.ctor(a,...)
a.templateId=nil
a.tempItemType=nil
a.dbItem=nil
a.small_pic=nil
local b={...}
if b[1]~=nil then
a:initData(b[1],b[2])
end
end
function initData(a,b,c)
a.templateId=tonumber(b)
a.num=tonumber(c)or 1
a.dbItem=a:getDBTable() or {id=a.templateId,name="Item "..tostring(a.templateId),quality=1,type=a.tempItemType or 1}
if a.dbItem.small_pic then
a.small_pic=g.resPathConst.Icon..a.dbItem.small_pic..".png"
else
a.small_pic=nil
end
if a.dbItem.large_pic then
a.large_pic=g.resPathConst.Icon..a.dbItem.large_pic..".png"
else
a.large_pic=nil
end
end
function getDBTable(a)
a.tempItemType=g.itemFactory:getItemTypeByTid(a.templateId)
local b=g.itemFactory:getReadMap()[a.tempItemType]
local c=b:getRowById(a.templateId)
return c
end
