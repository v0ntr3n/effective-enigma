module(...,seeall("ui.BaseUI"),package.seeall)
class_name="LihuiSprite"
PlayerTitleIcon=require("ui.PlayerTitleIcon")
function ctor(a)
a._bgImg=ImageView:create()
a:addChild(a._bgImg)
a._bgImg:setAnchorPoint(ccp(0.5,0.5))
super.ctor(a)
end
function setGray(a,b)
if b==nil then b=1 end
if a._bgImg then
g.util:shader(a._bgImg,b,true)
end
if a._spine then
a._spine:getSprite():setGray(b)
end
end
function getSprite(a)
return a._spine and a._spine:getSprite()or nil
end
function setColor(a,b)
if a._spine then a._spine:setColor(b)end
a._bgImg:setColor(b)
end
function setFlipX(a,b)
if a._spine then a._spine:setFlipX(b)end
a._bgImg:setFlipX(b)
end
function setAnchorPoint(a,b)
if not a._spine then return end
a._spine:setAnchorPoint(b)
local c,d=a._spine:getAnimation():getPosition()
a._bgImg:setPosition(ccp(c+a._bgImgPos.x,d+a._bgImgPos.y))
end
function getSize(a)
if not a._spine then return CCSizeMake(0,0)end
return a._spine:getSize()
end
function getContentSize(a)
if not a._spine then return CCSizeMake(0,0)end
return a._spine:getContentSize()
end
function setId(a,b)
if a._id==b then return end
a._id=b
a:_clearSpine()
a._info=g.databaseManager.spineLihuiReader:getRowById(a._id)
if not a._info then a._bgImg:setVisible(false)return end
a._spine=g.spineSpriteManager:getLihuiSpineSprite(a._info["spine_id"])
a:addChild(a._spine)
if a._info["png_name"]and a._info["png_name"]~=""then
a._bgImg:setVisible(true)
a._bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.Lihui,a._info["png_name"]))
local c=ccp(0,0)
if a._info["png_pos"]then
c=ccp(a._info["png_pos"][1]or 0,a._info["png_pos"][2]or 0)
end
a._bgImgPos=c
a._bgImg:setPosition(c)
else
a._bgImg:setVisible(false)
a._bgImgPos=ccp(0,0)
end
local d=g.databaseManager.spineReader:getRowById(a._id)
if d and d["reversal"]then
a:setFlipX(true)
end
end
function setBgVisible(a,b)
if a._bgImg then a._bgImg:setVisible(b or false)end
end
function _clearSpine(a)
if a._spine then
a._spine:dispose()
if a._spine:getParent()then
a._spine:removeFromParentAndCleanup(true)
end
a._spine=nil
end
end
function dispose(a)
a._id=nil
a:_clearSpine()
a:clearFazhen()
a:removeTitle()
if a._bgImg then
if a._bgImg:getParent()then
a._bgImg:removeFromParentAndCleanup(true)
end
a._bgImg=nil
end
super.dispose(a)
end
function addFazhen(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="zhujiemian_renwufazhenTX"
b.path="main/"
a.fazhen=g.actionDisplayManager:getActionSprite(b)
a.fazhen:setAnchorPoint(ccp(0.5,0.5))
a:addNode(a.fazhen,-5)
a.fazhen:play()
end
function clearFazhen(a)
if(a.fazhen)then
a.fazhen:dispose()
a.fazhen:removeFromParentAndCleanup(true)
a.fazhen=nil
end
end
function addTitle(a,b)
a.playerTitle=PlayerTitleIcon:new()
a:addChild(a.playerTitle,1)
local c={id=b,size=2}
a.playerTitle:setData(c)
a.playerTitle:setPosition(ccp(0,380))
end
function removeTitle(a)
if a.playerTitle then
a.playerTitle:dispose()
a.playerTitle:removeFromParentAndCleanup(true)
a.playerTitle=nil
end
end
function createInstance(a)
return Layout:create()
end
