module(...,seeall("ui.BaseUI"),package.seeall)
function ctor(a)
super.ctor(a)
a.imageTitle=ImageView:create()
a.imageTitle:setAnchorPoint(CCPoint(0.5,0.5))
a.imageTitle:setVisible(false)
a:addChild(a.imageTitle)
a.labelTitle=Label:create()
a.labelTitle:setAnchorPoint(CCPoint(0.5,0.5))
a.labelTitle:setVisible(false)
g.util.addLabelStrokeHex(a.labelTitle,"000000",1)
a:addChild(a.labelTitle)
end
function createInstance(a)
return Layout:create()
end
function setData(a,b)
local c
if not b.size then
c=1
else
c=b.size
end
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
if not a._isTM and g.SDKUtil.getAppleReviewState()then
if b.id>1009938 then
b.id=0
elseif b.id>88 and b.id<1000000 then
b.id=(b.id-1)%88+1
end
end
if b.id and b.id~=0 then
local d=a:getDbManager()
local e
if b.id>1000000 then
e=d.playerTitleReader:getRowById(b.id)
else
e=d.heroTitleReader:getRowById(b.id)
end
if e.show_type==1 then
a.labelTitle:setVisible(true)
a.imageTitle:setVisible(false)
a.labelTitle:setText(e.name)
a.labelTitle:setColor(g.util.getColorByString(e.colour))
if c==1 then
a.labelTitle:setFontSize(20)
else
a.labelTitle:setFontSize(24)
end
elseif e.show_type==2 then
a.labelTitle:setVisible(false)
a.imageTitle:setVisible(true)
if c==1 then
a.imageTitle:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,e.small_pic))
else
a.imageTitle:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,e.large_pic))
end
elseif e.show_type==3 then
a.labelTitle:setVisible(false)
a.imageTitle:setVisible(false)
local f={}
f.type=g.modelConst.MT_NORMALEFFECT
f.motion_id=e.arma_file
f.path="common/"
local h
if c==1 then
h=e.small_pic
else
h=e.large_pic
end
a.armature=g.actionDisplayManager:getActionSprite(f)
a.armature:setScale(e.scale or 1)
a:addNode(a.armature)
a.armature:playArmature(h)
end
else
a.labelTitle:setVisible(false)
a.imageTitle:setVisible(false)
end
end
function dispose(a)
if a.armature then
a.armature:dispose()
a.armature=nil
end
super.dispose(a)
end
