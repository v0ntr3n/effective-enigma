module(...,seeall("ui.BaseUI"),package.seeall)
function createInstance()
return Layout:create()
end
function ctor(a,b,...)
super.ctor(a,b,...)
a:init()
end
function init(a)
a:addImage()
end
function addImage(a)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
end
function setSkillId(a,b,c)
c=c or 100
a.record=g.databaseManager.skillReader:getRowById(b)
local d=string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"])
a.icon:loadTexture(d)
a.icon:setSize(CCSize(c,c))
a:setSize(CCSize(c,c))
end
