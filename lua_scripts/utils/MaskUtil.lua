module(...,package.seeall)
function clearTextureByPath(a,b)
CCTextureCache:sharedTextureCache():removeTextureForKey(b)
end
function getMaskRTBySp_ZERO(a,b,c)
return a:_getMaskRTBySp(b,c,GL_ZERO)
end
function getMaskSpriteBySp_ZERO(a,b,c)
return a:_getMaskSpriteBySp(b,c,GL_ZERO)
end
function getMaskRTByPath_ZERO(a,b,c)
return a:_getMaskRTByPath(b,c,GL_ZERO)
end
function getMaskSpriteByPath_ZERO(a,b,c)
return a:_getMaskSpriteByPath(b,c,GL_ZERO)
end
function getMaskRTBySp_ONE_MINUS_SRC_ALPHA(a,b,c)
return a:_getMaskRTBySp(b,c,GL_ONE_MINUS_SRC_ALPHA)
end
function getMaskSpriteBySp_ONE_MINUS_SRC_ALPHA(a,b,c)
return a:_getMaskSpriteBySp(b,c,GL_ONE_MINUS_SRC_ALPHA)
end
function getMaskRTByPath_ONE_MINUS_SRC_ALPHA(a,b,c)
return a:_getMaskRTByPath(b,c,GL_ONE_MINUS_SRC_ALPHA)
end
function getMaskSpriteByPath_ONE_MINUS_SRC_ALPHA(a,b,c)
return a:_getMaskSpriteByPath(b,c,GL_ONE_MINUS_SRC_ALPHA)
end
function _getMaskRTBySp(a,b,c,d)
return a:_getMaskRenderTexture(b,c,d)
end
function _getMaskSpriteBySp(a,b,c,d)
return a:_getMaskSprite(b,c,d)
end
function _getMaskRTByPath(a,b,c,d)
local e=CCSprite:create(b)
local f=CCSprite:create(c)
local g=a:_getMaskRenderTexture(e,f,d)
e=nil
f=nil
a:clearTextureByPath(b)
a:clearTextureByPath(c)
return g
end
function _getMaskSpriteByPath(a,b,c,d)
local e=CCSprite:create(b)
local f=CCSprite:create(c)
local g=a:_getMaskSprite(e,f,d)
e=nil
f=nil
a:clearTextureByPath(b)
a:clearTextureByPath(c)
return g
end
function _getMaskRenderTexture(a,b,c,d)
if b==nil or c==nil then Logger.showFatal("源不能为nil")end
local e=c:getContentSize()
local f=CCRenderTexture:create(e.width,e.height)
c:setPosition(e.width/2,e.height/2)
b:setPosition(e.width/2,e.height/2)
local g=ccBlendFunc()
g.src=GL_ONE
g.dst=GL_ZERO
local h=ccBlendFunc()
h.src=GL_DST_ALPHA
h.dst=d
c:setBlendFunc(g)
b:setBlendFunc(h)
a:refreshTextureMask(f,b,c)
return f
end
function _getMaskSprite(a,b,c,d)
local e=a:_getMaskRenderTexture(b,c,d)
local f=CCSprite:createWithTexture(e:getSprite():getTexture())
f:setFlipY(true)
f:setAnchorPoint(CCPoint(0,0))
return f
end
function refreshTextureMask(a,b,c,d)
if b==nil or c==nil or d==nil then Logger.showFatal("源不能为nil")end
b:begin()
d:visit()
c:visit()
b:endToLua();if ax and ax.Director and ax.Director:getInstance():getRenderer()then ax.Director:getInstance():getRenderer():render()end
end
