if rawget(_G,"__KESTREL_AXMOL_RUNTIME_SHIM__")then
return package.loaded["compat_axmol_runtime"]or true
end
ax=rawget(_G,"ax")or rawget(_G,"cc")or{}
cc=ax
axui=rawget(_G,"axui")or rawget(_G,"ccui")or{}
ccui=axui
ccs=rawget(_G,"ccs")or{}
sp=rawget(_G,"sp")or{}
axb=rawget(_G,"axb")
local function _resolveCocosValueTypes()
if type(package)=="table"and type(package.loaded)=="table"then
local a=package.loaded["bootstrap.CocosValueTypes"]
or package.loaded["bootstrap/CocosValueTypes"]
or package.loaded["scripts/bootstrap/CocosValueTypes"]
if type(a)=="table"and type(a.installAll)=="function"then
return a
end
end
local b=debug and debug.getinfo and debug.getinfo(1,"S")
local c=b and b.source or""
local d=string.gsub(string.gsub(c,"^@",""),"\\","/")
local e=string.match(d,"^(.+)/[^/]+$")
local f={}
if e and e~=""then
f[#f+1]=e.."/bootstrap/CocosValueTypes.lua"
end
f[#f+1]="scripts/bootstrap/CocosValueTypes.lua"
f[#f+1]="bootstrap/CocosValueTypes.lua"
f[#f+1]="Resources/scripts/bootstrap/CocosValueTypes.lua"
f[#f+1]="lua_scripts/bootstrap/CocosValueTypes.lua"
if ax and ax.FileUtils and type(ax.FileUtils.getInstance)=="function"then
local g,h=pcall(ax.FileUtils.getInstance,ax.FileUtils)
if g and h and type(h.isFileExist)=="function"and type(h.getStringFromFile)=="function"then
for i=1,#f do
local j=f[i]
local k,l=pcall(h.isFileExist,h,j)
if k and l then
local m,n=pcall(h.getStringFromFile,h,j)
if m and type(n)=="string"and#n>0 then
local o=(loadstring or load)(n,"@"..j)
if o then
local p,q=pcall(o)
if p and type(q)=="table"and type(q.installAll)=="function"then
if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["bootstrap.CocosValueTypes"]=q
package.loaded["bootstrap/CocosValueTypes"]=q
end
return q
end
end
end
end
end
end
end
local r=rawget(_G,"ori_require")or require
for s,t in ipairs({
"bootstrap.CocosValueTypes",
"bootstrap/CocosValueTypes",
"scripts/bootstrap/CocosValueTypes",
})do
local u,v=pcall(r,t)
if u and type(v)=="table"and type(v.installAll)=="function"then
if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["bootstrap.CocosValueTypes"]=v
package.loaded["bootstrap/CocosValueTypes"]=v
end
return v
end
end
if type(loadfile)=="function"then
for w=1,#f do
local x=loadfile(f[w])
if x then
local y,z=pcall(x)
if y and type(z)=="table"and type(z.installAll)=="function"then
if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["bootstrap.CocosValueTypes"]=z
package.loaded["bootstrap/CocosValueTypes"]=z
end
return z
end
end
end
end
return nil
end
local CocosValueTypes=_resolveCocosValueTypes()
if not CocosValueTypes then
error("compat_axmol_runtime: unable to resolve bootstrap/CocosValueTypes.lua")
end
CocosValueTypes.installAll({engineNs=ax,forceRect=true,forceValueTypes=true})
_G.kEditBoxInputModeDecimal=5
_G.kEditBoxInputModeSingleLine=6
_G.GL_ZERO=0
_G.GL_ONE=1
_G.GL_SRC_COLOR=2
_G.GL_ONE_MINUS_SRC_COLOR=3
_G.GL_SRC_ALPHA=4
_G.GL_ONE_MINUS_SRC_ALPHA=5
_G.GL_DST_ALPHA=6
_G.GL_ONE_MINUS_DST_ALPHA=7
_G.GL_DST_COLOR=8
_G.GL_ONE_MINUS_DST_COLOR=9
_G.kCCTexture2DPixelFormat_RGBA8888=26
_G.kCCTexture2DPixelFormat_Default=26
_G.kCCScrollViewDirectionHorizontal=0
_G.kCCScrollViewDirectionVertical=1
_G.kCCScrollViewDirectionBoth=2
if rawget(_G,"kCCTouchesAllAtOnce")==nil then _G.kCCTouchesAllAtOnce=0 end
if rawget(_G,"kCCTouchesOneByOne")==nil then _G.kCCTouchesOneByOne=1 end
if type(rawget(_G,"EventDispatcher"))~="table"and type(rawget(_G,"EventDispatcher"))~="userdata"then
local EventDispatcher={}
EventDispatcher.__index=EventDispatcher
function EventDispatcher:__construct()
self._listeners=self._listeners or{}
end
function EventDispatcher.create()
local a=setmetatable({},EventDispatcher)
a:__construct()
return a
end
function EventDispatcher:addListener(a)
if a==nil then return end
self._listeners=self._listeners or{}
for b=1,#self._listeners do
if self._listeners[b]==a then return end
end
self._listeners[#self._listeners+1]=a
end
function EventDispatcher:removeListener(a)
if not self._listeners or a==nil then return end
for b=#self._listeners,1,-1 do
if self._listeners[b]==a then
table.remove(self._listeners,b)
end
end
end
function EventDispatcher:removeAllListeners()
self._listeners={}
end
function EventDispatcher:dispatch(a)
if not self._listeners then return end
local b={}
for c=1,#self._listeners do b[c]=self._listeners[c]end
for d=1,#b do
local e=b[d]
if type(self.dispatchEvent)=="function"then
self:dispatchEvent(e,a)
elseif type(e)=="function"then
e(a)
end
end
end
_G.EventDispatcher=EventDispatcher
end
if type(rawget(_G,"class"))~="function"then
local function _noopCtor()end
_G.class=function(a,b)
local c=type(b)
local d
if c~="function"and c~="table"then
c=nil
b=nil
end
if c=="function"or(b and b.__ctype==1)then
d={}
if c=="table"then
for e,f in pairs(b)do d[e]=f end
d.__create=b.__create
d.super=b
else
d.__create=b
d.ctor=_noopCtor
end
d.__cname=a
d.__ctype=1
function d.new(...)
local a=d.__create(...)
for b,c in pairs(d)do a[b]=c end
a.class=d
if rawget(d,"ctor")~=_noopCtor and type(a.ctor)=="function"then
a:ctor(...)
elseif type(a.__construct)=="function"then
a:__construct(...)
elseif type(a.ctor)=="function"then
a:ctor(...)
end
return a
end
else
if b then
d={}
setmetatable(d,{__index=b})
d.super=b
else
d={ctor=_noopCtor}
end
d.__cname=a
d.__ctype=2
d.__index=d
function d.new(...)
local a=setmetatable({},d)
a.class=d
if rawget(d,"ctor")~=_noopCtor and(b==nil or a.ctor~=_noopCtor)and type(a.ctor)=="function"then
a:ctor(...)
elseif type(a.__construct)=="function"then
a:__construct(...)
elseif type(a.ctor)=="function"then
a:ctor(...)
end
return a
end
end
return d
end
end
local _enrichRect=CocosValueTypes.enrichRect
local _wrapArrayTable=CocosValueTypes.wrapArrayTable
local nativeTouchGroup=rawget(_G,"TouchGroup")or ccs.TouchGroup or axui.TouchGroup
if nativeTouchGroup then
_G.TouchGroup=nativeTouchGroup
_G.UILayer=rawget(_G,"UILayer")or nativeTouchGroup
end
local function _applySingleProgramState(a,b)
if not a or(tolua and tolua.isnull(a))then return false end
if type(a.setState)=="function"then
pcall(function()a:setState(b and 1 or 0)end)
return true
end
local c=(type(a.getDescription)=="function"and a:getDescription())or""
if not b and string.find(tostring(c),"Label",1,true)then
return true
end
if axb and axb.Program and axb.ProgramState and axb.ProgramType and type(a.setProgramState)=="function"then
local d=b and axb.ProgramType.GRAY_SCALE or axb.ProgramType.POSITION_TEXTURE_COLOR
if d~=nil then
local e,f=pcall(function()return axb.Program:getBuiltinProgram(d)end)
if e and f then
local g,h=pcall(function()return axb.ProgramState:new(f)end)
if g and h then
pcall(function()a:setProgramState(h)end)
if h.release then pcall(function()h:release()end)end
return true
end
end
end
end
return false
end
local function _applyAxmolCompatShader(a,b,c)
if not a or(tolua and tolua.isnull(a))then return false end
local d=tostring(c or"")
local e=(string.find(d,"0.2126",1,true)~=nil)
or(string.find(d,"0.7152",1,true)~=nil)
or(string.find(d,"0.299",1,true)~=nil)
or(string.find(d,"0.189",1,true)~=nil)
or(d=="GRAY")
if type(a.getRendererNormal)=="function"then
for f,g in ipairs({"getRendererNormal","getRendererClicked","getRendererDisabled","getTitleRenderer"})do
local h=a[g]
if type(h)=="function"then
local i,j=pcall(h,a)
if i and j then _applySingleProgramState(j,e)end
end
end
return true
end
if type(a.getBoneDic)=="function"and type(a.getChildren)=="function"then
local k=a:getChildren()
if type(k)=="table"then
for l=1,#k do
_applyAxmolCompatShader(k[l],b,c)
end
end
end
if type(a.getDisplayRenderNode)=="function"then
local m,n=pcall(a.getDisplayRenderNode,a)
if m and n and n~=a then _applyAxmolCompatShader(n,b,c)end
end
local o=a
if type(a.getVirtualRenderer)=="function"then
local p,q=pcall(a.getVirtualRenderer,a)
if p and q then o=q end
end
_applySingleProgramState(o,e)
return true
end
local function _clsTarget(a)
if type(a)~="table"then return nil end
if rawget(a,".isclass")then
local b=getmetatable(a)
if type(b)=="table"then return b end
end
return a
end
local function _setClsMethod(a,b,c)
if type(a)~="table"or b==nil or c==nil then return end
local d=_clsTarget(a)
rawset(d,b,c)
if d~=a and rawget(a,b)~=nil then
rawset(a,b,c)
end
end
local function _hasMtMethod(a,b)
local c=a
while type(c)=="table"do
if rawget(c,b)~=nil then return true end
c=getmetatable(c)
end
return false
end
local function _installDefaults(a,b)
if type(a)~="table"then return end
local c=_clsTarget(a)
for d,e in pairs(b)do
if c~=a then
if not _hasMtMethod(c,d)then
rawset(c,d,rawget(a,d)or e)
end
elseif a[d]==nil then
rawset(a,d,e)
end
end
end
local function _wrapGetter(a,b,c,d)
if type(a)~="table"or type(a[b])~="function"then return end
local e=a[b]
local f=function(a,...)return c(e(a,...))end
_setClsMethod(a,b,f)
if d then _setClsMethod(a,d,f)end
end
rawset(_G,"__applyAxmolCompatShader",_applyAxmolCompatShader)
local _shaderTargets={
ax.Object,
ax.Node,
ax.Sprite,
axui.Widget,
axui.Scale9Sprite,
ccs.Armature,
ccs.Bone,
ccs.Skin,
(rawget(_G,"spine")and spine.SpineLuaAnimation)or rawget(_G,"SpineLuaAnimation")or nil,
}
for i=1,9 do
local shaderCls=_shaderTargets[i]
if type(shaderCls)=="table"then
_installDefaults(shaderCls,{
setShaderWithVertexShaderByteArray=_applyAxmolCompatShader,
})
end
end
do
local _reg=(type(debug)=="table"and type(debug.getregistry)=="function")and debug.getregistry()or nil
if type(_reg)=="table"then
for _,_rk in ipairs({"tolua_commonclass","ax.Object","CCObject","ax.Node","SpineLuaAnimation"})do
local _rmt=_reg[_rk]
if type(_rmt)=="table"and not _hasMtMethod(_rmt,"setShaderWithVertexShaderByteArray")then
rawset(_rmt,"setShaderWithVertexShaderByteArray",_applyAxmolCompatShader)
end
end
end
end
local function _delegateSetSize(a,b,c)
if c~=nil then return a:setContentSize(b,c)end
return a:setContentSize(b)
end
local function _delegateGetSize(a)
return a:getContentSize()
end
if ax.Node then
_wrapGetter(ax.Node,"getChildren",_wrapArrayTable)
_wrapGetter(ax.Node,"getBoundingBox",_enrichRect,"boundingBox")
for methodName,keys in pairs({
setAnchorPoint={"x","y"},
setContentSize={"width","height"},
})do
local origSetter=ax.Node[methodName]
if type(origSetter)=="function"then
local k1,k2=keys[1],keys[2]
_setClsMethod(ax.Node,methodName,function(a,b,c)
if type(b)=="number"then
return origSetter(a,{[k1]=b,[k2]=tonumber(c)or 0})
end
return origSetter(a,b)
end)
end
end
_installDefaults(ax.Node,{
setSize=_delegateSetSize,
getSize=_delegateGetSize,
addNode=function(a,b,c,d)
if d~=nil then return a:addChild(b,c,d)end
if c~=nil then return a:addChild(b,c)end
return a:addChild(b)
end,
removeNode=function(a,b,c)
return a:removeChild(b,c~=false)
end,
removeNodeByTag=function(a,b,c)
return a:removeChildByTag(b,c~=false)
end,
removeAllNodes=function(a)return a:removeAllChildren()end,
getNodeByTag=function(a,b)return a:getChildByTag(b)end,
ignoreAnchorPointForPosition=ax.Node.setIgnoreAnchorPointForPosition or function(a,b)
if a.setIgnoreAnchorPointForPosition then return a:setIgnoreAnchorPointForPosition(b)end
end,
isIgnoreAnchorPointForPosition=ax.Node.isIgnoreAnchorPointForPosition or function()return false end,
})
end
do
local _layerCompatState=setmetatable({},{__mode="k"})
local function _lst(a)
local b=_layerCompatState[a]
if not b then
b={
touchMode=_G.kCCTouchesOneByOne or 1,
touchPriority=0,
swallows=false,
touchEnabled=false,
keypadEnabled=false,
keypadHandler=nil,
kbListener=nil,
accelEnabled=false,
}
_layerCompatState[a]=b
end
return b
end
local function _rebuildKeypad(a)
local b=_lst(a)
if not ax.Director or type(ax.Director.getInstance)~="function"then return end
local c,d=pcall(ax.Director.getInstance,ax.Director)
local e=c and d and type(d.getEventDispatcher)=="function"and d:getEventDispatcher()or nil
if not e then return end
if b.kbListener then
pcall(e.removeEventListener,e,b.kbListener)
b.kbListener=nil
end
if not b.keypadEnabled or type(b.keypadHandler)~="function"then return end
if ax.EventListenerKeyboard and type(ax.EventListenerKeyboard.create)=="function"and ax.Handler then
local f,g=pcall(ax.EventListenerKeyboard.create,ax.EventListenerKeyboard)
if f and g and type(g.registerScriptHandler)=="function"then
local h=(ax.KeyCode and(ax.KeyCode.KEY_ESCAPE or ax.KeyCode.KEY_BACK))or 6
local i=(ax.KeyCode and ax.KeyCode.KEY_MENU)or 18
pcall(function()
g:registerScriptHandler(function(a)
if type(b.keypadHandler)~="function"then return end
if a==h or a==6 then
b.keypadHandler("backClicked")
elseif a==i then
b.keypadHandler("menuClicked")
end
end,ax.Handler.EVENT_KEYBOARD_RELEASED)
e:addEventListenerWithSceneGraphPriority(g,a)
b.kbListener=g
end)
end
end
end
local _layerDefaults={
setSize=_delegateSetSize,
getSize=_delegateGetSize,
setTouchMode=function(a,b)_lst(a).touchMode=tonumber(b)or 1 end,
getTouchMode=function(a)return _lst(a).touchMode end,
setTouchPriority=function(a,b)_lst(a).touchPriority=tonumber(b)or 0 end,
getTouchPriority=function(a)return _lst(a).touchPriority end,
setSwallowsTouches=function(a,b)_lst(a).swallows=(b and true or false)end,
isSwallowsTouches=function(a)return _lst(a).swallows end,
setTouchEnabled=function(a,b)_lst(a).touchEnabled=(b and true or false)end,
isTouchEnabled=function(a)return _lst(a).touchEnabled end,
registerScriptTouchHandler=function()end,
unregisterScriptTouchHandler=function()end,
setKeypadEnabled=function(a,b)
_lst(a).keypadEnabled=(b and true or false)
_rebuildKeypad(a)
end,
isKeypadEnabled=function(a)return _lst(a).keypadEnabled end,
registerScriptKeypadHandler=function(a,b)
_lst(a).keypadHandler=b
_rebuildKeypad(a)
end,
unregisterScriptKeypadHandler=function(a)
_lst(a).keypadHandler=nil
_rebuildKeypad(a)
end,
setKeyboardEnabled=function(a,b)
_lst(a).keypadEnabled=(b and true or false)
_rebuildKeypad(a)
end,
isKeyboardEnabled=function(a)return _lst(a).keypadEnabled end,
setAccelerometerEnabled=function(a,b)_lst(a).accelEnabled=(b and true or false)end,
isAccelerometerEnabled=function(a)return _lst(a).accelEnabled end,
}
local _layerClasses={ax.Layer,ax.LayerColor,ax.LayerGradient,nativeTouchGroup}
for i=1,4 do
_installDefaults(_layerClasses[i],_layerDefaults)
end
end
_installDefaults(ax.FileUtils,{
removeSearchPath=function()end,
})
local function _resolveConvertedTex(a)
if type(a)~="string"then return a end
local b=(string.sub(a,-8)==".pvr.ccz"and string.sub(a,1,-9))
or(string.sub(a,-4)==".pkm"and string.sub(a,1,-5))
if b then
local c=b..".png"
if ax.FileUtils and ax.FileUtils:getInstance():isFileExist(c)then
return c
end
end
return a
end
if ax.TextureCache then
local tcInst=(ax.Director and type(ax.Director.getInstance)=="function"and ax.Director:getInstance()and type(ax.Director:getInstance().getTextureCache)=="function")
and ax.Director:getInstance():getTextureCache()or nil
local tcInstMt=tcInst and getmetatable(tcInst)or nil
local origGetTex=ax.TextureCache.getTextureForKey or ax.TextureCache.textureForKey or(tcInst and(tcInst.getTextureForKey or tcInst.textureForKey))
if origGetTex then
local function wrappedTexForKey(a,b)
local c=origGetTex(a,b)
if not c and type(b)=="string"then
local d=_resolveConvertedTex(b)
if d~=b then c=origGetTex(a,d)end
end
return c
end
_setClsMethod(ax.TextureCache,'getTextureForKey',wrappedTexForKey)
_setClsMethod(ax.TextureCache,'textureForKey',wrappedTexForKey)
if type(tcInstMt)=="table"then
rawset(tcInstMt,'getTextureForKey',wrappedTexForKey)
rawset(tcInstMt,'textureForKey',wrappedTexForKey)
end
end
local origAddImg=ax.TextureCache.addImage or(tcInst and tcInst.addImage)
if origAddImg then
_installDefaults(ax.TextureCache,{addUIImage=origAddImg})
if type(tcInstMt)=="table"and rawget(tcInstMt,'addUIImage')==nil then
rawset(tcInstMt,'addUIImage',origAddImg)
end
end
end
if ax.Sprite then
_installDefaults(ax.Sprite,{
setFlipX=ax.Sprite.setFlippedX or function()end,
setFlipY=ax.Sprite.setFlippedY or function()end,
isFlipX=ax.Sprite.isFlippedX or function()return false end,
isFlipY=ax.Sprite.isFlippedY or function()return false end,
})
if rawget(ax.Sprite,"createWithSpriteFrameName")==nil and ax.SpriteFrameCache then
rawset(ax.Sprite,"createWithSpriteFrameName",function(a,b)
local c=string.gsub(tostring(b or""),"^#","")
local d=ax.SpriteFrameCache:getInstance()
local e=d and(d.getSpriteFrameByName and d:getSpriteFrameByName(c)or(d.spriteFrameByName and d:spriteFrameByName(c)))or nil
if e and a.createWithSpriteFrame then return a:createWithSpriteFrame(e)end
return a:create()
end)
end
end
if ax.SpriteBatchNode and ax.SpriteBatchNode.create then
local origBatchCreate=ax.SpriteBatchNode.create
_setClsMethod(ax.SpriteBatchNode,'create',function(a,b,c)
local d=_resolveConvertedTex(b)
if c~=nil then return origBatchCreate(a,d,c)end
return origBatchCreate(a,d)
end)
end
if ax.RenderTexture then
if ax.RenderTexture.create then
local origRtCreate=ax.RenderTexture.create
_setClsMethod(ax.RenderTexture,"create",function(a,b,c,d,e)
local f=math.max(1,math.floor(tonumber(b)or 1))
local g=math.max(1,math.floor(tonumber(c)or 1))
if e~=nil then return origRtCreate(a,f,g,d,e)end
if d~=nil then return origRtCreate(a,f,g,d)end
return origRtCreate(a,f,g)
end)
end
if ax.RenderTexture.endToLua then
local origEndToLua=ax.RenderTexture.endToLua
_setClsMethod(ax.RenderTexture,"endToLua",function(a)
local b=origEndToLua(a)
local c=ax.Director and ax.Director:getInstance()
local d=c and c.getRenderer and c:getRenderer()
if d and d.render then pcall(d.render,d)end
return b
end)
end
end
_wrapGetter(ax.TMXObjectGroup,"getObjects",_wrapArrayTable)
if axui.Widget then
_setClsMethod(axui.Widget,'setSize',_delegateSetSize)
_setClsMethod(axui.Widget,'getSize',_delegateGetSize)
_installDefaults(axui.Widget,{
getTouchStartPos=axui.Widget.getTouchBeganPosition,
getTouchMovePos=axui.Widget.getTouchMovePosition,
getTouchEndPos=axui.Widget.getTouchEndPosition,
getNodes=function(a)return a:getChildren()end,
setTouchMode=function()end,
setTouchPriority=function()end,
setKeypadEnabled=function()end,
registerScriptKeypadHandler=function()end,
unregisterScriptKeypadHandler=function()end,
clippingParentAreaContainPoint=axui.Widget.isClippingParentContainsPoint or function()return true end,
setFlipX=axui.Widget.setFlippedX or function()end,
setFlipY=axui.Widget.setFlippedY or function()end,
isFlipX=axui.Widget.isFlippedX or function()return false end,
isFlipY=axui.Widget.isFlippedY or function()return false end,
})
if axui.Widget.hitTest then
local origHitTest=axui.Widget.hitTest
_setClsMethod(axui.Widget,'hitTest',function(a,b,c,d)
if c==nil and ax.Camera then
local e=ax.Director:getInstance():getRunningScene()
c=ax.Camera:getVisitingCamera()or(e and e:getDefaultCamera())or nil
end
if c then return origHitTest(a,b,c,d)end
return true
end)
end
end
for _,clsName in ipairs({
"Layout","ImageView","LoadingBar","Button","CheckBox",
"Slider","Text","TextAtlas","TextBMFont","TextField",
"ScrollView","ListView","PageView","RichText",
})do
local cls=axui[clsName]
if type(cls)=="table"then
_setClsMethod(cls,'setSize',_delegateSetSize)
_setClsMethod(cls,'getSize',_delegateGetSize)
end
end
for _,clsName in ipairs({"ImageView","LoadingBar","Button","Slider"})do
local cls=axui[clsName]
if cls then
_installDefaults(cls,{
getScale9Image=function(a)return a:getVirtualRenderer()end,
getTexture=cls.getRenderFile and function(a)
local b=a:getRenderFile()
return(type(b)=="table"and b.file)or""
end or nil,
})
_wrapGetter(cls,"getCapInsets",_enrichRect)
end
end
_installDefaults(axui.Scale9Sprite,{
setSize=_delegateSetSize,
getSize=_delegateGetSize,
getScale9Image=function(a)return a end,
})
_installDefaults(axui.Layout,{
getBackGroundImage=function()return nil end,
isBackGroundImageScale9Enabled=function()return false end,
setTouchMode=function()end,
setTouchPriority=function()end,
})
if rawget(_G,"RichText")then
_setClsMethod(rawget(_G,"RichText"),"setSize",_delegateSetSize)
_setClsMethod(rawget(_G,"RichText"),"getSize",_delegateGetSize)
end
if axui.CheckBox then
_setClsMethod(axui.CheckBox,"setSelectedState",function(a,b)
return a:setSelected(b and true or false)
end)
_setClsMethod(axui.CheckBox,"getSelectedState",function(a)
return a:isSelected()
end)
_installDefaults(axui.CheckBox,{
addEventListenerCheckBox=function(a,b,c)
if a.addEventListener then
return a:addEventListener(function(a,d)
_invokeLegacyWidgetCb(b,c,a,tonumber(d)or 0)
end)
end
end,
})
end
_installDefaults(axui.Button,{
setTitleFontName=function(a,b)
local c=a.getTitleRenderer and a:getTitleRenderer()
if c and c.setSystemFontName then pcall(c.setSystemFontName,c,tostring(b or""))end
end,
getTitleFontName=function(a)
local b=a.getTitleRenderer and a:getTitleRenderer()
return(b and b.getSystemFontName and b:getSystemFontName())or""
end,
enableTitleStroke=function(a,b,c)
local d=a.getTitleRenderer and a:getTitleRenderer()
if d and d.enableOutline then
local e=type(b)=="table"and ccc4(b.r or 0,b.g or 0,b.b or 0,b.a or 255)or ccc4(0,0,0,255)
return d:enableOutline(e,tonumber(c)or 1)
elseif d and d.enableStroke then
return d:enableStroke(b,c)
end
end,
disableTitleStroke=function(a)
local b=a.getTitleRenderer and a:getTitleRenderer()
if b and b.disableEffect then return b:disableEffect()end
end,
setTitleOffsetPosition=function(a,b,c)
local d=a.getTitleRenderer and a:getTitleRenderer()
if d then
local e=d.getPositionX and d:getPositionX()or 0
local f=d.getPositionY and d:getPositionY()or 0
local g=type(b)=="table"and(tonumber(b.x or b[1])or 0)or(tonumber(b)or 0)
local h=type(b)=="table"and(tonumber(b.y or b[2])or 0)or(tonumber(c)or 0)
d:setPosition(e+g,f+h)
end
end,
setTitleOffsetY=function(a,b)
local c=a.getTitleRenderer and a:getTitleRenderer()
if c then
local d=c.getPositionX and c:getPositionX()or 0
local e=c.getPositionY and c:getPositionY()or 0
c:setPosition(d,e+(tonumber(b)or 0))
end
end,
})
do
local function _enableStroke(a,b,c)
if a and a.enableOutline then
local d=type(b)=="table"and ccc4(b.r or 0,b.g or 0,b.b or 0,b.a or 255)or ccc4(0,0,0,255)
return a:enableOutline(d,tonumber(c)or 1)
end
end
local function _disableStroke(a)
if a and a.disableEffect then return a:disableEffect()end
end
for _,_lblCls in ipairs({ax and ax.Label,axui and axui.Text,axui and axui.TextBMFont})do
if _lblCls then
_installDefaults(_lblCls,{
enableStroke=_enableStroke,
disableStroke=_disableStroke,
getVirtualRenderer=function(a)return a end,
})
if _lblCls.enableShadow then
local _origShadow=_lblCls.enableShadow
_setClsMethod(_lblCls,"enableShadow",function(a,b,c,d)
if type(b)=="table"and b.r==nil and(b.width~=nil or b.x~=nil)then
local e=tonumber(c)or 255
if e>0 and e<=1 then e=math.floor(e*255+0.5)end
local f={x=tonumber(b.width or b.x)or 2,y=tonumber(b.height or b.y)or-2}
return _origShadow(a,ccc4(0,0,0,e),f,math.floor(tonumber(d)or 0))
end
return _origShadow(a,b,c,d)
end)
end
end
end
end
do
for _,_rn in ipairs({"RichText","RichElement","RichElementText","RichElementImage","RichElementCustomNode","RichElementNewLine"})do
if axui and axui[_rn]and _G[_rn]==nil then
_G[_rn]=axui[_rn]
end
end
end
if axui.TextAtlas then
local itemGaps=setmetatable({},{__mode="k"})
_installDefaults(axui.TextAtlas,{
setItemGap=function(a,b)itemGaps[a]=tonumber(b)or 0 end,
getItemGap=function(a)return itemGaps[a]or 0 end,
})
end
if axui.EditBox then
if axui.EditBox.registerScriptEditBoxHandler then
local origRegEb=axui.EditBox.registerScriptEditBoxHandler
_setClsMethod(axui.EditBox,"registerScriptEditBoxHandler",function(a,b,c)
local d=(type(b)=="function"and b)or(type(c)=="function"and c)or nil
if d then return origRegEb(a,d)end
end)
end
_installDefaults(axui.EditBox,{
setSize=_delegateSetSize,
getSize=_delegateGetSize,
setTouchPriority=function()end,
setPlaceholderFontColor=axui.EditBox.setPlaceholderFontColor or function()end,
setPlaceholderFontName=axui.EditBox.setPlaceholderFontName or function()end,
setPlaceholderFontSize=axui.EditBox.setPlaceholderFontSize or function()end,
setPlaceholderFont=axui.EditBox.setPlaceholderFont or function()end,
setFontColor=axui.EditBox.setFontColor or function()end,
setFontName=axui.EditBox.setFontName or function()end,
setFontSize=axui.EditBox.setFontSize or function()end,
setFont=axui.EditBox.setFont or function()end,
})
end
local function _invokeLegacyWidgetCb(a,b,c,d)
if type(b)=="function"then
return b(a,c,d)
elseif type(a)=="function"then
return a(c,d)
end
end
local function _mapAxmolScrollEvent(a)
local b=tonumber(a)or 0
if b==9 or b==10 then return 4 end
if b==11 or b==12 then return 9 end
return b
end
local _svMoveState=setmetatable({},{__mode="k"})
local function _svStateOf(a)
local b=_svMoveState[a]
if not b then b={moveEnabled=true,savedDir=nil};_svMoveState[a]=b end
return b
end
local _rawScrollViewSetDir=axui.ScrollView and axui.ScrollView.setDirection
if axui.ScrollView then
local origSetDir=_rawScrollViewSetDir
local origGetDir=axui.ScrollView.getDirection
if origSetDir then
_setClsMethod(axui.ScrollView,"setDirection",function(a,b)
local c=_svStateOf(a)
c.savedDir=b
if not c.moveEnabled then
return origSetDir(a,0)
end
return origSetDir(a,b)
end)
end
if origGetDir then
_setClsMethod(axui.ScrollView,"getDirection",function(a)
local b=_svStateOf(a)
if not b.moveEnabled and b.savedDir~=nil then
return b.savedDir
end
return origGetDir(a)
end)
end
_setClsMethod(axui.ScrollView,"setTouchMovedEnabled",function(a,b)
local c=_svStateOf(a)
local d=(b~=false)
if c.moveEnabled==d then return end
c.moveEnabled=d
if origSetDir and origGetDir then
if not d then
local e=origGetDir(a)
if e~=0 then c.savedDir=e end
origSetDir(a,0)
else
if c.savedDir~=nil and c.savedDir~=0 then
origSetDir(a,c.savedDir)
end
end
elseif a.setTouchEnabled then
a:setTouchEnabled(d)
end
end)
_setClsMethod(axui.ScrollView,"isTouchMovedEnabled",function(a)
return _svStateOf(a).moveEnabled
end)
_installDefaults(axui.ScrollView,{
setTouchEndSmoothMove=function(a,b)
if a.setInertiaScrollEnabled then a:setInertiaScrollEnabled(b~=false)end
end,
getScrollToPercentVertical=function(a)
return a.getScrolledPercentVertical and a:getScrolledPercentVertical()or 0
end,
getScrollToPercentHorizontal=function(a)
return a.getScrolledPercentHorizontal and a:getScrolledPercentHorizontal()or 0
end,
getScrollViewTouchStartPos=function(a)return a:getTouchBeganPosition()end,
getScrollViewTouchMovePos=function(a)return a:getTouchMovePosition()end,
getScrollViewTouchEndPos=function(a)return a:getTouchEndPosition()end,
addTouchEventListenerScrollView=function(a,b,c)
if a.addTouchEventListener then return a:addTouchEventListener(b,c)end
end,
addEventListenerScrollView=function(a,b,c)
local d=a.addEventListener or a.addScrollViewEventListener
if d then
return d(a,function(a,d)
_invokeLegacyWidgetCb(b,c,a,_mapAxmolScrollEvent(d))
end)
end
end,
getDirection=axui.ScrollView.getDirection or function()return 1 end,
})
end
if axui.ListView then
local origSetDir=_rawScrollViewSetDir
local function _withSavedListViewDir(a,b,...)
local c=_svMoveState[a]
if c and not c.moveEnabled and c.savedDir~=nil and c.savedDir~=0 and origSetDir then
origSetDir(a,c.savedDir)
local d,e,f=pcall(b,a,...)
origSetDir(a,0)
if not d then error(e,2)end
return e,f
end
return b(a,...)
end
for _,mName in ipairs({"forceDoLayout","doLayout","pushBackCustomItem","insertCustomItem","removeItem","removeAllItems"})do
local origM=axui.ListView[mName]
if origM then
_setClsMethod(axui.ListView,mName,function(a,...)
return _withSavedListViewDir(a,origM,...)
end)
end
end
if axui.ScrollView and axui.ScrollView.setTouchMovedEnabled then
_setClsMethod(axui.ListView,"setTouchMovedEnabled",axui.ScrollView.setTouchMovedEnabled)
_setClsMethod(axui.ListView,"isTouchMovedEnabled",axui.ScrollView.isTouchMovedEnabled)
end
_installDefaults(axui.ListView,{
refreshView=function(a)
if a.forceDoLayout then a:forceDoLayout()
elseif a.requestDoLayout then a:requestDoLayout()end
end,
getDirection=(axui.ScrollView and axui.ScrollView.getDirection)or function()return 1 end,
addEventListenerListView=function(a,b,c)
if a.addEventListener then
return a:addEventListener(function(a,d)
_invokeLegacyWidgetCb(b,c,a,tonumber(d)or 0)
end)
end
end,
addEventListenerScrollView=function(a,b,c)
local d=a.addScrollViewEventListener or(axui.ScrollView and axui.ScrollView.addEventListener)
if d then
return d(a,function(a,d)
_invokeLegacyWidgetCb(b,c,a,_mapAxmolScrollEvent(d))
end)
end
end,
})
end
if axui.PageView then
_installDefaults(axui.PageView,{
addEventListenerPageView=function(a,b,c)
if a.addEventListener then
return a:addEventListener(function(a,d)
_invokeLegacyWidgetCb(b,c,a,tonumber(d)or 0)
end)
end
end,
})
end
if axui.Slider then
_installDefaults(axui.Slider,{
addEventListenerSlider=function(a,b,c)
if a.addEventListener then
return a:addEventListener(function(a,d)
_invokeLegacyWidgetCb(b,c,a,tonumber(d)or 0)
end)
end
end,
})
end
if axui.TextField then
_installDefaults(axui.TextField,{
addEventListenerTextField=function(a,b,c)
if a.addEventListener then
return a:addEventListener(function(a,d)
_invokeLegacyWidgetCb(b,c,a,tonumber(d)or 0)
end)
end
end,
})
end
do
local _ccAliases={
CCNode="Node",CCLayer="Layer",CCLayerColor="LayerColor",CCLayerGradient="LayerGradient",
CCScene="Scene",CCSprite="Sprite",CCSpriteFrame="SpriteFrame",CCSpriteBatchNode="SpriteBatchNode",
CCLabelTTF="Label",CCLabelBMFont="Label",CCLabelAtlas="LabelAtlas",
CCProgressTimer="ProgressTimer",CCClippingNode="ClippingNode",CCDrawNode="DrawNode",
CCRenderTexture="RenderTexture",CCMenu="Menu",CCMenuItem="MenuItem",
CCMenuItemLabel="MenuItemLabel",CCMenuItemSprite="MenuItemSprite",CCMenuItemImage="MenuItemImage",
CCTMXTiledMap="FastTMXTiledMap",CCParticleSystemQuad="ParticleSystemQuad",
CCAction="Action",CCFiniteTimeAction="FiniteTimeAction",CCActionInterval="ActionInterval",
CCSpeed="Speed",CCRepeat="Repeat",CCRepeatForever="RepeatForever",
CCSequence="Sequence",CCSpawn="Spawn",CCDelayTime="DelayTime",
CCMoveBy="MoveBy",CCMoveTo="MoveTo",CCScaleBy="ScaleBy",CCScaleTo="ScaleTo",
CCRotateBy="RotateBy",CCRotateTo="RotateTo",CCSkewBy="SkewBy",CCSkewTo="SkewTo",
CCJumpBy="JumpBy",CCJumpTo="JumpTo",CCBezierBy="BezierBy",CCBezierTo="BezierTo",
CCBlink="Blink",CCFadeIn="FadeIn",CCFadeOut="FadeOut",CCFadeTo="FadeTo",
CCTintBy="TintBy",CCTintTo="TintTo",CCOrbitCamera="OrbitCamera",
CCProgressTo="ProgressTo",CCProgressFromTo="ProgressFromTo",
CCShow="Show",CCHide="Hide",CCPlace="Place",CCToggleVisibility="ToggleVisibility",
CCRemoveSelf="RemoveSelf",CCCallFunc="CallFunc",CCCallFuncN="CallFunc",
CCEaseIn="EaseIn",CCEaseOut="EaseOut",CCEaseInOut="EaseInOut",
CCEaseSineIn="EaseSineIn",CCEaseSineOut="EaseSineOut",CCEaseSineInOut="EaseSineInOut",
CCEaseBackIn="EaseBackIn",CCEaseBackOut="EaseBackOut",CCEaseBackInOut="EaseBackInOut",
CCEaseBounceIn="EaseBounceIn",CCEaseBounceOut="EaseBounceOut",CCEaseBounceInOut="EaseBounceInOut",
CCEaseElasticIn="EaseElasticIn",CCEaseElasticOut="EaseElasticOut",CCEaseElasticInOut="EaseElasticInOut",
CCEaseExponentialIn="EaseExponentialIn",CCEaseExponentialOut="EaseExponentialOut",CCEaseExponentialInOut="EaseExponentialInOut",
}
for ccName,axName in pairs(_ccAliases)do
if rawget(_G,ccName)==nil and ax and ax[axName]~=nil then
rawset(_G,ccName,ax[axName])
end
end
end
if ccs.ArmatureAnimation and ccs.ArmatureAnimation.play then
local origArmPlay=ccs.ArmatureAnimation.play
_setClsMethod(ccs.ArmatureAnimation,"play",function(a,b,c,d,e)
if e~=nil then return origArmPlay(a,b,c or-1,e)end
if d~=nil then return origArmPlay(a,b,c or-1,d)end
if c~=nil then return origArmPlay(a,b,c)end
return origArmPlay(a,b)
end)
end
rawset(_G,"__KESTREL_AXMOL_RUNTIME_SHIM__",true)
if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["compat_axmol_runtime"]=true
end
do
local _texRectFn=function(a,b,c,d)
if a.isScale9Enabled and a:isScale9Enabled()and a.setScale9Enabled then
a:setScale9Enabled(false)
end
local e=a.getVirtualRenderer and a:getVirtualRenderer()or nil
if e and e.setTextureRect then
if d~=nil then
e:setTextureRect(b,c or false,d)
else
e:setTextureRect(b)
end
end
end
if axui and axui.ImageView then
_installDefaults(axui.ImageView,{setTextureRect=_texRectFn})
end
if ccui and ccui.ImageView and axui.ImageView~=ccui.ImageView then
_installDefaults(ccui.ImageView,{setTextureRect=_texRectFn})
end
end
return true
