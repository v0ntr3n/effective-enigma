if rawget(_G,"__KESTREL_AXMOL_RUNTIME_SHIM__")then return package.loaded["compat_axmol_runtime"]or true
end ax=rawget(_G,"ax")or rawget(_G,"cc")or{}cc=ax axui=rawget(_G,"axui")or rawget(_G,"ccui")or{}ccui=axui
ccs=rawget(_G,"ccs")or{}sp=rawget(_G,"sp")or{}axb=rawget(_G,"axb")local function _resolveCocosValueTypes()
if type(package)=="table"and type(package.loaded)=="table"then local cached=package.loaded["bootstrap.CocosValueTypes"]
or package.loaded["bootstrap/CocosValueTypes"]or package.loaded["scripts/bootstrap/CocosValueTypes"]if type(cached)=="table"and type(cached.installAll)=="function"then
return cached end end local info=debug and debug.getinfo and debug.getinfo(1,"S")local rawSrc=info and info.source or""
local normSrc=string.gsub(string.gsub(rawSrc,"^@",""),"\\","/")local srcDir=string.match(normSrc,"^(.+)/[^/]+$")
local fileCandidates={}if srcDir and srcDir~=""then fileCandidates[#fileCandidates+1]=srcDir.."/bootstrap/CocosValueTypes.lua"
end fileCandidates[#fileCandidates+1]="scripts/bootstrap/CocosValueTypes.lua"fileCandidates[#fileCandidates+1]="bootstrap/CocosValueTypes.lua"
fileCandidates[#fileCandidates+1]="Resources/scripts/bootstrap/CocosValueTypes.lua"fileCandidates[#fileCandidates+1]="lua_scripts/bootstrap/CocosValueTypes.lua"
if ax and ax.FileUtils and type(ax.FileUtils.getInstance)=="function"then local okFu,fu=pcall(ax.FileUtils.getInstance,ax.FileUtils)
if okFu and fu and type(fu.isFileExist)=="function"and type(fu.getStringFromFile)=="function"then for i=1,#fileCandidates do
local p=fileCandidates[i]local okEx,ex=pcall(fu.isFileExist,fu,p)if okEx and ex then local okStr,code=pcall(fu.getStringFromFile,fu,p)
if okStr and type(code)=="string"and#code>0 then local loader=(loadstring or load)(code,"@"..p)if loader then
local okMod,mod=pcall(loader)if okMod and type(mod)=="table"and type(mod.installAll)=="function"then if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["bootstrap.CocosValueTypes"]=mod package.loaded["bootstrap/CocosValueTypes"]=mod end
return mod end end end end end end end local rawReq=rawget(_G,"ori_require")or require for _,cand in ipairs({
"bootstrap.CocosValueTypes","bootstrap/CocosValueTypes","scripts/bootstrap/CocosValueTypes",})do local ok,mod=pcall(rawReq,cand)
if ok and type(mod)=="table"and type(mod.installAll)=="function"then if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["bootstrap.CocosValueTypes"]=mod package.loaded["bootstrap/CocosValueTypes"]=mod end
return mod end end if type(loadfile)=="function"then for i=1,#fileCandidates do local chunk=loadfile(fileCandidates[i])
if chunk then local okMod,mod=pcall(chunk)if okMod and type(mod)=="table"and type(mod.installAll)=="function"then
if type(package)=="table"and type(package.loaded)=="table"then package.loaded["bootstrap.CocosValueTypes"]=mod
package.loaded["bootstrap/CocosValueTypes"]=mod end return mod end end end end return nil end local CocosValueTypes=_resolveCocosValueTypes()
if not CocosValueTypes then error("compat_axmol_runtime: unable to resolve bootstrap/CocosValueTypes.lua")
end CocosValueTypes.installAll({engineNs=ax,forceRect=true,forceValueTypes=true})_G.kEditBoxInputModeDecimal=5
_G.kEditBoxInputModeSingleLine=6 _G.GL_ZERO=0 _G.GL_ONE=1 _G.GL_SRC_COLOR=2 _G.GL_ONE_MINUS_SRC_COLOR=3
_G.GL_SRC_ALPHA=4 _G.GL_ONE_MINUS_SRC_ALPHA=5 _G.GL_DST_COLOR=6 _G.GL_ONE_MINUS_DST_COLOR=7 _G.GL_DST_ALPHA=8
_G.GL_ONE_MINUS_DST_ALPHA=9 _G.kCCTexture2DPixelFormat_RGBA8888=26 _G.kCCTexture2DPixelFormat_Default=26
_G.kCCScrollViewDirectionHorizontal=0 _G.kCCScrollViewDirectionVertical=1 _G.kCCScrollViewDirectionBoth=2
if rawget(_G,"kCCTouchesAllAtOnce")==nil then _G.kCCTouchesAllAtOnce=0 end if rawget(_G,"kCCTouchesOneByOne")==nil then _G.kCCTouchesOneByOne=1 end
if type(rawget(_G,"EventDispatcher"))~="table"and type(rawget(_G,"EventDispatcher"))~="userdata"then
local EventDispatcher={}EventDispatcher.__index=EventDispatcher
function EventDispatcher:__construct()self._listeners=self._listeners or{}end
function EventDispatcher.create()local inst=setmetatable({},EventDispatcher)inst:__construct()return inst
end function EventDispatcher:addListener(listener)if listener==nil then return end self._listeners=self._listeners or{}
for i=1,#self._listeners do if self._listeners[i]==listener then return end end self._listeners[#self._listeners+1]=listener
end function EventDispatcher:removeListener(listener)if not self._listeners or listener==nil then return end
for i=#self._listeners,1,-1 do if self._listeners[i]==listener then table.remove(self._listeners,i)end
end end function EventDispatcher:removeAllListeners()self._listeners={}end
function EventDispatcher:dispatch(event)if not self._listeners then return end local snap={}for i=1,#self._listeners do snap[i]=self._listeners[i]end
for i=1,#snap do local l=snap[i]if type(self.dispatchEvent)=="function"then self:dispatchEvent(l,event)
elseif type(l)=="function"then l(event)end end end _G.EventDispatcher=EventDispatcher end if type(rawget(_G,"class"))~="function"then
local function _noopCtor()end _G.class=function(classname,super)local superType=type(super)local cls if superType~="function"and superType~="table"then
superType=nil super=nil end if superType=="function"or(super and super.__ctype==1)then cls={}if superType=="table"then
for k,v in pairs(super)do cls[k]=v end cls.__create=super.__create cls.super=super else cls.__create=super
cls.ctor=_noopCtor end cls.__cname=classname cls.__ctype=1
function cls.new(...)local instance=cls.__create(...)for k,v in pairs(cls)do instance[k]=v end instance.class=cls
if rawget(cls,"ctor")~=_noopCtor and type(instance.ctor)=="function"then instance:ctor(...)elseif type(instance.__construct)=="function"then
instance:__construct(...)elseif type(instance.ctor)=="function"then instance:ctor(...)end return instance
end else if super then cls={}setmetatable(cls,{__index=super})cls.super=super else cls={ctor=_noopCtor}
end cls.__cname=classname cls.__ctype=2 cls.__index=cls
function cls.new(...)local instance=setmetatable({},cls)instance.class=cls if rawget(cls,"ctor")~=_noopCtor and(super==nil or instance.ctor~=_noopCtor)and type(instance.ctor)=="function"then
instance:ctor(...)elseif type(instance.__construct)=="function"then instance:__construct(...)elseif type(instance.ctor)=="function"then
instance:ctor(...)end return instance end end return cls end end local _enrichRect=CocosValueTypes.enrichRect
local _wrapArrayTable=CocosValueTypes.wrapArrayTable local nativeTouchGroup=rawget(_G,"TouchGroup")or ccs.TouchGroup or axui.TouchGroup
if nativeTouchGroup then _G.TouchGroup=nativeTouchGroup _G.UILayer=rawget(_G,"UILayer")or nativeTouchGroup
end local function _applySingleProgramState(target,isGray)if not target or(tolua and tolua.isnull(target))then return false end
if type(target.setState)=="function"then pcall(function()target:setState(isGray and 1 or 0)end)return true
end local desc=(type(target.getDescription)=="function"and target:getDescription())or""if not isGray and string.find(tostring(desc),"Label",1,true)then
return true end if axb and axb.Program and axb.ProgramState and axb.ProgramType and type(target.setProgramState)=="function"then
local progType=isGray and axb.ProgramType.GRAY_SCALE or axb.ProgramType.POSITION_TEXTURE_COLOR if progType~=nil then
local ok,prog=pcall(function()return axb.Program:getBuiltinProgram(progType)end)if ok and prog then local ok2,state=pcall(function()return axb.ProgramState:new(prog)end)
if ok2 and state then pcall(function()target:setProgramState(state)end)if state.release then pcall(function()state:release()end)end
return true end end end end return false end local function _applyAxmolCompatShader(node,_vsh,fsh)if not node or(tolua and tolua.isnull(node))then return false end
local fsrc=tostring(fsh or"")local isGray=(string.find(fsrc,"0.2126",1,true)~=nil)or(string.find(fsrc,"0.7152",1,true)~=nil)
or(string.find(fsrc,"0.299",1,true)~=nil)or(string.find(fsrc,"0.189",1,true)~=nil)or(fsrc=="GRAY")if type(node.getRendererNormal)=="function"then
for _,getter in ipairs({"getRendererNormal","getRendererClicked","getRendererDisabled","getTitleRenderer"})do
local fn=node[getter]if type(fn)=="function"then local okR,r=pcall(fn,node)if okR and r then _applySingleProgramState(r,isGray)end
end end return node end if type(node.getBoneDic)=="function"and type(node.getChildren)=="function"then
local kids=node:getChildren()if type(kids)=="table"then for i=1,#kids do _applyAxmolCompatShader(kids[i],_vsh,fsh)
end end end if type(node.getDisplayRenderNode)=="function"then local okDn,dn=pcall(node.getDisplayRenderNode,node)
if okDn and dn and dn~=node then _applyAxmolCompatShader(dn,_vsh,fsh)end end local target=node if type(node.getVirtualRenderer)=="function"then
local okVr,vr=pcall(node.getVirtualRenderer,node)if okVr and vr then target=vr end end
_applySingleProgramState(target,isGray)return node end local function _clsTarget(cls)if type(cls)~="table"then return nil end
if rawget(cls,".isclass")then local mt=getmetatable(cls)if type(mt)=="table"then return mt end end return cls
end local function _setClsMethod(cls,name,fn)if type(cls)~="table"or name==nil or fn==nil then return end
local dst=_clsTarget(cls)rawset(dst,name,fn)if dst~=cls and rawget(cls,name)~=nil then rawset(cls,name,fn)
end end local function _hasMtMethod(mt,k)local cur=mt while type(cur)=="table"do if rawget(cur,k)~=nil then return true end
cur=getmetatable(cur)end return false end local function _installDefaults(cls,methods)if type(cls)~="table"then return end
local dst=_clsTarget(cls)for name,fn in pairs(methods)do if dst~=cls then if not _hasMtMethod(dst,name)then
rawset(dst,name,rawget(cls,name)or fn)end elseif cls[name]==nil then rawset(cls,name,fn)end end end local function _wrapGetter(cls,methodName,wrapperFn,aliasName)
if type(cls)~="table"or type(cls[methodName])~="function"then return end local orig=cls[methodName]local wrapped=function(self,...)return wrapperFn(orig(self,...))end
_setClsMethod(cls,methodName,wrapped)if aliasName then _setClsMethod(cls,aliasName,wrapped)end end rawset(_G,"__applyAxmolCompatShader",_applyAxmolCompatShader)
do local _NON_LAYOUT_TYPES={["axui.ImageView"]=true,ImageView=true,["axui.Button"]=true,Button=true,["axui.Text"]=true,Label=true,UILabel=true,["axui.LoadingBar"]=true,LoadingBar=true,["axui.CheckBox"]=true,CheckBox=true,["axui.Slider"]=true,Slider=true,["axui.TextAtlas"]=true,TextAtlas=true,["axui.TextBMFont"]=true,TextBMFont=true,["axui.TextField"]=true,TextField=true}
local _originWrappedNodes=setmetatable({},{__mode="k"})
rawset(_G,"__gclientPlaceSiblingAt",function(ref,child,dx,dy)if not ref or not child then return end local parent=ref.getParent and ref:getParent()if not parent then return end local rx,ry=ref:getPosition()rx=(tonumber(rx)or 0)+(tonumber(dx)or 0)ry=(tonumber(ry)or 0)+(tonumber(dy)or 0)local pt=tolua and tolua.type and tolua.type(parent)or""if _NON_LAYOUT_TYPES[pt]and not _originWrappedNodes[ref]and parent.getSize and parent.getAnchorPoint then local ps=parent:getSize()local pa=parent:getAnchorPoint()if ps and pa then rx=rx-(tonumber(ps.width)or 0)*(tonumber(pa.x)or 0)ry=ry-(tonumber(ps.height)or 0)*(tonumber(pa.y)or 0)end end child:setPosition(ccp(rx,ry))parent:addChild(child)if _NON_LAYOUT_TYPES[pt]then _originWrappedNodes[child]=true end end)end
local _shaderTargets={ax.Object,ax.Node,ax.Sprite,axui.Widget,axui.Scale9Sprite,ccs.Armature,ccs.Bone,ccs.Skin,
(rawget(_G,"spine")and spine.SpineLuaAnimation)or rawget(_G,"SpineLuaAnimation")or nil,}for i=1,9 do
local shaderCls=_shaderTargets[i]if type(shaderCls)=="table"then _installDefaults(shaderCls,{
setShaderWithVertexShaderByteArray=_applyAxmolCompatShader,})end end do local _reg=(type(debug)=="table"and type(debug.getregistry)=="function")and debug.getregistry()or nil
if type(_reg)=="table"then for _,_rk in ipairs({"tolua_commonclass","ax.Object","CCObject","ax.Node","SpineLuaAnimation"})do
local _rmt=_reg[_rk]if type(_rmt)=="table"and not _hasMtMethod(_rmt,"setShaderWithVertexShaderByteArray")then
rawset(_rmt,"setShaderWithVertexShaderByteArray",_applyAxmolCompatShader)end end end end local function _delegateSetSize(self,a,b)
local fn=ax and ax.Node and ax.Node.setContentSize if type(fn)=="function"then if b~=nil then return fn(self,a,b)end
return fn(self,a)end if b~=nil then return self:setContentSize(a,b)end return self:setContentSize(a)end
local function _delegateGetSize(self)local fn=ax and ax.Node and ax.Node.getContentSize if type(fn)=="function"then
return fn(self)end return self:getContentSize()end if ax.Node then _wrapGetter(ax.Node,"getChildren",_wrapArrayTable)
_wrapGetter(ax.Node,"getBoundingBox",_enrichRect,"boundingBox")for methodName,keys in pairs({
setAnchorPoint={"x","y"},setContentSize={"width","height"},})do local origSetter=ax.Node[methodName]if type(origSetter)=="function"then
local k1,k2=keys[1],keys[2]_setClsMethod(ax.Node,methodName,function(self,a,b)if type(a)=="number"then
return origSetter(self,{[k1]=a,[k2]=tonumber(b)or 0})end return origSetter(self,a)end)end end
_installDefaults(ax.Node,{setSize=_delegateSetSize,getSize=_delegateGetSize,addNode=function(self,child,z,tag)
if tag~=nil then return self:addChild(child,z,tag)end if z~=nil then return self:addChild(child,z)end
return self:addChild(child)end,removeNode=function(self,child,cleanup)return self:removeChild(child,cleanup~=false)
end,removeNodeByTag=function(self,tag,cleanup)return self:removeChildByTag(tag,cleanup~=false)end,
removeAllNodes=function(self)return self:removeAllChildren()end,getNodeByTag=function(self,tag)return self:getChildByTag(tag)end,
ignoreAnchorPointForPosition=ax.Node.setIgnoreAnchorPointForPosition or function(self,b)if self.setIgnoreAnchorPointForPosition then return self:setIgnoreAnchorPointForPosition(b)end
end,isIgnoreAnchorPointForPosition=ax.Node.isIgnoreAnchorPointForPosition or function()return false end,})
end do local _layerCompatState=setmetatable({},{__mode="k"})local function _lst(self)local s=_layerCompatState[self]
if not s then s={touchMode=_G.kCCTouchesOneByOne or 1,touchPriority=0,swallows=false,touchEnabled=false,
keypadEnabled=false,keypadHandler=nil,kbListener=nil,accelEnabled=false,}_layerCompatState[self]=s end
return s end local function _rebuildKeypad(self)local s=_lst(self)if not ax.Director or type(ax.Director.getInstance)~="function"then return end
local okDir,dir=pcall(ax.Director.getInstance,ax.Director)local disp=okDir and dir and type(dir.getEventDispatcher)=="function"and dir:getEventDispatcher()or nil
if not disp then return end if s.kbListener then pcall(disp.removeEventListener,disp,s.kbListener)s.kbListener=nil
end if not s.keypadEnabled or type(s.keypadHandler)~="function"then return end if ax.EventListenerKeyboard and type(ax.EventListenerKeyboard.create)=="function"and ax.Handler then
local okKb,kb=pcall(ax.EventListenerKeyboard.create,ax.EventListenerKeyboard)if okKb and kb and type(kb.registerScriptHandler)=="function"then
local escCode=(ax.KeyCode and(ax.KeyCode.KEY_ESCAPE or ax.KeyCode.KEY_BACK))or 6 local menuCode=(ax.KeyCode and ax.KeyCode.KEY_MENU)or 18
pcall(function()kb:registerScriptHandler(function(keyCode)if type(s.keypadHandler)~="function"then return end
if keyCode==escCode or keyCode==6 then s.keypadHandler("backClicked")elseif keyCode==menuCode then s.keypadHandler("menuClicked")
end end,ax.Handler.EVENT_KEYBOARD_RELEASED)disp:addEventListenerWithSceneGraphPriority(kb,self)s.kbListener=kb
end)end end end local _layerDefaults={setSize=_delegateSetSize,getSize=_delegateGetSize,setTouchMode=function(self,mode)_lst(self).touchMode=tonumber(mode)or 1 end,
getTouchMode=function(self)return _lst(self).touchMode end,setTouchPriority=function(self,p)_lst(self).touchPriority=tonumber(p)or 0 end,
getTouchPriority=function(self)return _lst(self).touchPriority end,setSwallowsTouches=function(self,b)_lst(self).swallows=(b and true or false)end,
isSwallowsTouches=function(self)return _lst(self).swallows end,setTouchEnabled=function(self,en)_lst(self).touchEnabled=(en and true or false)end,
isTouchEnabled=function(self)return _lst(self).touchEnabled end,registerScriptTouchHandler=function()end,
unregisterScriptTouchHandler=function()end,setKeypadEnabled=function(self,en)_lst(self).keypadEnabled=(en and true or false)
_rebuildKeypad(self)end,isKeypadEnabled=function(self)return _lst(self).keypadEnabled end,
registerScriptKeypadHandler=function(self,fn)_lst(self).keypadHandler=fn _rebuildKeypad(self)end,
unregisterScriptKeypadHandler=function(self)_lst(self).keypadHandler=nil _rebuildKeypad(self)end,
setKeyboardEnabled=function(self,en)_lst(self).keypadEnabled=(en and true or false)_rebuildKeypad(self)
end,isKeyboardEnabled=function(self)return _lst(self).keypadEnabled end,setAccelerometerEnabled=function(self,en)_lst(self).accelEnabled=(en and true or false)end,
isAccelerometerEnabled=function(self)return _lst(self).accelEnabled end,}local _layerClasses={ax.Layer,ax.LayerColor,ax.LayerGradient,nativeTouchGroup}
for i=1,4 do _installDefaults(_layerClasses[i],_layerDefaults)end end _installDefaults(ax.FileUtils,{
removeSearchPath=function()end,})local function _resolveConvertedTex(path)if type(path)~="string"then return path end
local stem=(string.sub(path,-8)==".pvr.ccz"and string.sub(path,1,-9))or(string.sub(path,-4)==".pkm"and string.sub(path,1,-5))
if stem then local png=stem..".png"if ax.FileUtils and ax.FileUtils:getInstance():isFileExist(png)then
return png end end return path end if ax.TextureCache then local tcInst=(ax.Director and type(ax.Director.getInstance)=="function"and ax.Director:getInstance()and type(ax.Director:getInstance().getTextureCache)=="function")
and ax.Director:getInstance():getTextureCache()or nil local tcInstMt=tcInst and getmetatable(tcInst)or nil
local origGetTex=ax.TextureCache.getTextureForKey or ax.TextureCache.textureForKey or(tcInst and(tcInst.getTextureForKey or tcInst.textureForKey))
if origGetTex then local function wrappedTexForKey(self,key)local tex=origGetTex(self,key)if not tex and type(key)=="string"then
local alt=_resolveConvertedTex(key)if alt~=key then tex=origGetTex(self,alt)end end return tex end
_setClsMethod(ax.TextureCache,'getTextureForKey',wrappedTexForKey)_setClsMethod(ax.TextureCache,'textureForKey',wrappedTexForKey)
if type(tcInstMt)=="table"then rawset(tcInstMt,'getTextureForKey',wrappedTexForKey)rawset(tcInstMt,'textureForKey',wrappedTexForKey)
end end local origAddImg=ax.TextureCache.addImage or(tcInst and tcInst.addImage)if origAddImg then
_installDefaults(ax.TextureCache,{addUIImage=origAddImg})if type(tcInstMt)=="table"and rawget(tcInstMt,'addUIImage')==nil then
rawset(tcInstMt,'addUIImage',origAddImg)end end end if ax.Sprite then _installDefaults(ax.Sprite,{
setFlipX=ax.Sprite.setFlippedX or function()end,setFlipY=ax.Sprite.setFlippedY or function()end,isFlipX=ax.Sprite.isFlippedX or function()return false end,
isFlipY=ax.Sprite.isFlippedY or function()return false end,})if ax.Sprite.createWithSpriteFrameName==nil and ax.SpriteFrameCache then
rawset(ax.Sprite,"createWithSpriteFrameName",function(cls,frameName)local clean=string.gsub(tostring(frameName or""),"^#","")
local fc=ax.SpriteFrameCache:getInstance()local sf=fc and(fc.getSpriteFrameByName and fc:getSpriteFrameByName(clean)or(fc.spriteFrameByName and fc:spriteFrameByName(clean)))or nil
if sf and cls.createWithSpriteFrame then return cls:createWithSpriteFrame(sf)end return cls:create()end)
end end if ax.SpriteBatchNode and ax.SpriteBatchNode.create then local origBatchCreate=ax.SpriteBatchNode.create
_setClsMethod(ax.SpriteBatchNode,'create',function(cls,fileImage,capacity)local resolved=_resolveConvertedTex(fileImage)
if capacity~=nil then return origBatchCreate(cls,resolved,capacity)end return origBatchCreate(cls,resolved)
end)end if ax.RenderTexture then if ax.RenderTexture.create then local origRtCreate=ax.RenderTexture.create
_setClsMethod(ax.RenderTexture,"create",function(cls,w,h,fmt,depthStencil)local iw=math.max(1,math.floor(tonumber(w)or 1))
local ih=math.max(1,math.floor(tonumber(h)or 1))if depthStencil~=nil then return origRtCreate(cls,iw,ih,fmt,depthStencil)end
if fmt~=nil then return origRtCreate(cls,iw,ih,fmt)end return origRtCreate(cls,iw,ih)end)end if ax.RenderTexture.endToLua then
local origEndToLua=ax.RenderTexture.endToLua _setClsMethod(ax.RenderTexture,"endToLua",function(self)
local ret=origEndToLua(self)local dir=ax.Director and ax.Director:getInstance()local renderer=dir and dir.getRenderer and dir:getRenderer()
if renderer and renderer.render then pcall(renderer.render,renderer)end return ret end)end end
_wrapGetter(ax.TMXObjectGroup,"getObjects",_wrapArrayTable)if axui.Widget then _setClsMethod(axui.Widget,'setSize',_delegateSetSize)
_setClsMethod(axui.Widget,'getSize',_delegateGetSize)_installDefaults(axui.Widget,{getTouchStartPos=axui.Widget.getTouchBeganPosition,
getTouchMovePos=axui.Widget.getTouchMovePosition,getTouchEndPos=axui.Widget.getTouchEndPosition,getNodes=function(self)return self:getChildren()end,
setTouchMode=function()end,setTouchPriority=function()end,setKeypadEnabled=function()end,
registerScriptKeypadHandler=function()end,unregisterScriptKeypadHandler=function()end,
clippingParentAreaContainPoint=axui.Widget.isClippingParentContainsPoint or function()return true end,
setFlipX=axui.Widget.setFlippedX or function()end,setFlipY=axui.Widget.setFlippedY or function()end,
isFlipX=axui.Widget.isFlippedX or function()return false end,isFlipY=axui.Widget.isFlippedY or function()return false end,
})if axui.Widget.hitTest then local origHitTest=axui.Widget.hitTest _setClsMethod(axui.Widget,'hitTest',function(self,pt,cam,outPt)
if cam==nil and ax.Camera then local scene=ax.Director:getInstance():getRunningScene()cam=ax.Camera:getVisitingCamera()or(scene and scene:getDefaultCamera())or nil
end if cam then return origHitTest(self,pt,cam,outPt)end return false end)end end for _,clsName in ipairs({
"Layout","ImageView","LoadingBar","Button","CheckBox","Slider","Text","TextAtlas","TextBMFont","TextField",
"ScrollView","ListView","PageView","RichText",})do local cls=axui[clsName]if type(cls)=="table"then
_setClsMethod(cls,'setSize',_delegateSetSize)_setClsMethod(cls,'getSize',_delegateGetSize)end end for _,clsName in ipairs({"ImageView","LoadingBar","Button","Slider"})do
local cls=axui[clsName]if cls then _installDefaults(cls,{getScale9Image=function(self)return self:getVirtualRenderer()end,
getTexture=cls.getRenderFile and function(self)local rf=self:getRenderFile()return(type(rf)=="table"and rf.file)or""
end or nil,})_wrapGetter(cls,"getCapInsets",_enrichRect)end end _installDefaults(axui.Scale9Sprite,{
setSize=_delegateSetSize,getSize=_delegateGetSize,getScale9Image=function(self)return self end,})
_installDefaults(axui.Layout,{getBackGroundImage=function()return nil end,isBackGroundImageScale9Enabled=function()return false end,
setTouchMode=function()end,setTouchPriority=function()end,})if rawget(_G,"RichText")then _setClsMethod(rawget(_G,"RichText"),"setSize",_delegateSetSize)
_setClsMethod(rawget(_G,"RichText"),"getSize",_delegateGetSize)end local function _invokeLegacyWidgetCb(target,selector,sender,evCode)
if type(selector)=="function"then return selector(target,sender,evCode)elseif type(target)=="function"then
return target(sender,evCode)end end if axui.CheckBox then _setClsMethod(axui.CheckBox,"setSelectedState",function(self,b)
return self:setSelected(b and true or false)end)_setClsMethod(axui.CheckBox,"getSelectedState",function(self)
return self:isSelected()end)_installDefaults(axui.CheckBox,{addEventListenerCheckBox=function(self,target,selector)
local cb=function(sender,ev)_invokeLegacyWidgetCb(target,selector,sender,tonumber(ev)or 0)end
if rawget(_G,"__KESTREL_UI_AUTOTEST_ENABLED__")then local cs=rawget(_G,"__KESTREL_UI_CHECK_CBS__");if type(cs)=="table"then cs[self]=cb end local pf=rawget(_G,"__GCLIENT_OBJ_PTR__")local pcs=rawget(_G,"__KESTREL_UI_PTR_CHECK_CBS__")if type(pf)=="function"and type(pcs)=="table"then local ph=pf(self)if ph then pcs[ph]={box=setmetatable({w=self},{__mode="v"}),cb=cb}end end end
if self.addEventListener then return self:addEventListener(cb)end end,})end _installDefaults(axui.Button,{setTitleFontName=function(self,f)local r=self.getTitleRenderer and self:getTitleRenderer()
if r and r.setSystemFontName then pcall(r.setSystemFontName,r,tostring(f or""))end end,getTitleFontName=function(self)
local r=self.getTitleRenderer and self:getTitleRenderer()return(r and r.getSystemFontName and r:getSystemFontName())or""
end,enableTitleStroke=function(self,c3,size)local r=self.getTitleRenderer and self:getTitleRenderer()if r and r.enableOutline then
local c=type(c3)=="table"and ccc4(c3 .r or 0,c3 .g or 0,c3 .b or 0,c3 .a or 255)or ccc4(0,0,0,255)return r:enableOutline(c,tonumber(size)or 1)
elseif r and r.enableStroke then return r:enableStroke(c3,size)end end,disableTitleStroke=function(self)
local r=self.getTitleRenderer and self:getTitleRenderer()if r and r.disableEffect then return r:disableEffect()end
end,})
do local _bOff=setmetatable({},{__mode="k"})
local function _applyBOff(self,dx,dy)local r=self.getTitleRenderer and self:getTitleRenderer()if r and r.setPosition then
local prev=_bOff[self]or{x=0,y=0}local px=(r.getPositionX and r:getPositionX()or 0)-prev.x local py=(r.getPositionY and r:getPositionY()or 0)-prev.y
_bOff[self]={x=dx,y=dy}r:setPosition(px+dx,py+dy)end end
_setClsMethod(axui.Button,"setTitleOffsetPosition",function(self,x,y)
local dx=type(x)=="table"and(tonumber(x.x or x[1])or 0)or(tonumber(x)or 0)
local dy=type(x)=="table"and(tonumber(x.y or x[2])or 0)or(tonumber(y)or 0)
_applyBOff(self,dx,dy)end)
_setClsMethod(axui.Button,"setTitleOffsetY",function(self,y)local prev=_bOff[self]or{x=0,y=0}_applyBOff(self,prev.x,tonumber(y)or 0)end)
if axui.Button.setTitleText then local _origSetTT=axui.Button.setTitleText _setClsMethod(axui.Button,"setTitleText",function(self,txt)
local ret=_origSetTT(self,txt)local o=_bOff[self]if o and(o.x~=0 or o.y~=0)then _bOff[self]={x=0,y=0}_applyBOff(self,o.x,o.y)end return ret end)end end do local function _enableStroke(self,c3,size)if self and self.enableOutline then local c=type(c3)=="table"and ccc4(c3 .r or 0,c3 .g or 0,c3 .b or 0,c3 .a or 255)or ccc4(0,0,0,255)
return self:enableOutline(c,tonumber(size)or 1)end end local function _disableStroke(self)if self and self.disableEffect then return self:disableEffect()end
end for _,_lblCls in ipairs({ax and ax.Label,axui and axui.Text,axui and axui.TextBMFont})do if _lblCls then
_installDefaults(_lblCls,{enableStroke=_enableStroke,disableStroke=_disableStroke,getVirtualRenderer=function(self)return self end,
})if _lblCls.enableShadow then local _origShadow=_lblCls.enableShadow _setClsMethod(_lblCls,"enableShadow",function(self,a1,a2,a3)
if type(a1)=="table"and a1 .r==nil and(a1 .width~=nil or a1 .x~=nil)then local op=tonumber(a2)or 255 if op>0 and op<=1 then op=math.floor(op*255+0.5)end
local off={x=tonumber(a1 .width or a1 .x)or 2,y=tonumber(a1 .height or a1 .y)or-2}return _origShadow(self,ccc4(0,0,0,op),off,math.floor(tonumber(a3)or 0))
end return _origShadow(self,a1,a2,a3)end)end end end end do for _,_rn in ipairs({"RichText","RichElement","RichElementText","RichElementImage","RichElementCustomNode","RichElementNewLine"})do
if axui and axui[_rn]and _G[_rn]==nil then _G[_rn]=axui[_rn]end end end if axui.TextAtlas then local itemGaps=setmetatable({},{__mode="k"})
_installDefaults(axui.TextAtlas,{setItemGap=function(self,gap)itemGaps[self]=tonumber(gap)or 0 end,
getItemGap=function(self)return itemGaps[self]or 0 end,})end if axui.EditBox then if axui.EditBox.registerScriptEditBoxHandler then
local origRegEb=axui.EditBox.registerScriptEditBoxHandler _setClsMethod(axui.EditBox,"registerScriptEditBoxHandler",function(self,a1,a2)
local fn=(type(a1)=="function"and a1)or(type(a2)=="function"and a2)or nil if fn then if rawget(_G,"__KESTREL_UI_AUTOTEST_ENABLED__")then local es=rawget(_G,"__KESTREL_UI_EDIT_CBS__")or setmetatable({},{__mode="k"});rawset(_G,"__KESTREL_UI_EDIT_CBS__",es);es[self]=fn end return origRegEb(self,fn)end
end)end _installDefaults(axui.EditBox,{setSize=_delegateSetSize,getSize=_delegateGetSize,setTouchPriority=function()end,
setPlaceholderFontColor=axui.EditBox.setPlaceholderFontColor or function()end,setPlaceholderFontName=axui.EditBox.setPlaceholderFontName or function()end,
setPlaceholderFontSize=axui.EditBox.setPlaceholderFontSize or function()end,setPlaceholderFont=axui.EditBox.setPlaceholderFont or function()end,
setFontColor=axui.EditBox.setFontColor or function()end,setFontName=axui.EditBox.setFontName or function()end,
setFontSize=axui.EditBox.setFontSize or function()end,setFont=axui.EditBox.setFont or function()end,})end
local function _mapAxmolScrollEvent(ev)local n=tonumber(ev)or 0 if n==9 or n==10 then return 4 end if n==11 or n==12 then return 9 end
return n end local _svMoveState=setmetatable({},{__mode="k"})local function _svStateOf(sv)local s=_svMoveState[sv]
if not s then s={moveEnabled=true,savedDir=nil};_svMoveState[sv]=s end return s end
local _rawScrollViewSetDir=axui.ScrollView and axui.ScrollView.setDirection
local _rawScrollViewGetDir=axui.ScrollView and axui.ScrollView.getDirection
local function _setDirKeepPos(self,dir)if _rawScrollViewGetDir and _rawScrollViewGetDir(self)==dir then return end
local ic=self.getInnerContainer and self:getInnerContainer()
local px=ic and ic.getPositionX and ic:getPositionX()local py=ic and ic.getPositionY and ic:getPositionY()
_rawScrollViewSetDir(self,dir)if ic and px~=nil and py~=nil and ic.setPosition then ic:setPosition(px,py)end end
local function _withSavedScrollDir(self,fn,...)
local s=_svMoveState[self]if s and not s.moveEnabled and not s._inSavedDir and s.savedDir~=nil and s.savedDir~=0 and _rawScrollViewSetDir then
s._inSavedDir=true _setDirKeepPos(self,s.savedDir)local ok,r1,r2=pcall(fn,self,...)s._inSavedDir=false
if not s.moveEnabled and not s._autoScrolling then _setDirKeepPos(self,0)end if not ok then error(r1,2)end
return r1,r2 end return fn(self,...)end
local function _wrapAnimatedScroll(origFn,jumpName,timeArgIdx,defaultDur)
return function(self,...)
local s=_svMoveState[self]if s and not s.moveEnabled and s.savedDir~=nil and s.savedDir~=0 and _rawScrollViewSetDir then
local args={...}local dur=tonumber(args[timeArgIdx])or defaultDur or 0
local seqCls=ax and ax.Sequence local seqFn=seqCls and(seqCls.createWithTwoActions or seqCls.create)
if dur<=0 or not(self.runAction and seqFn and ax.DelayTime and ax.CallFunc)then
local jumpFn=jumpName and self[jumpName]if type(jumpFn)=="function"then
if timeArgIdx==2 then return _withSavedScrollDir(self,jumpFn,args[1])
elseif timeArgIdx==4 then return _withSavedScrollDir(self,jumpFn,args[1],args[2],args[3])
else return _withSavedScrollDir(self,jumpFn)end end return _withSavedScrollDir(self,origFn,...)end
s._autoScrolling=true s._autoScrollTok=(s._autoScrollTok or 0)+1 local tok=s._autoScrollTok
_setDirKeepPos(self,s.savedDir)local ok,r1,r2=pcall(origFn,self,...)
if not ok then s._autoScrolling=false if not s.moveEnabled then _setDirKeepPos(self,0)end error(r1,2)end
if self.stopActionByTag then pcall(self.stopActionByTag,self,0x53564452)end
local okAct,act=pcall(function()return seqFn(seqCls,ax.DelayTime:create(dur+0.05),ax.CallFunc:create(function()
if s._autoScrollTok==tok then s._autoScrolling=false if not s.moveEnabled then _setDirKeepPos(self,0)end end end))end)
if okAct and act then if act.setTag then act:setTag(0x53564452)end self:runAction(act)
else s._autoScrolling=false if not s.moveEnabled then _setDirKeepPos(self,0)end end return r1,r2 end
return origFn(self,...)end end
local _svSyncDirMethods={"jumpToPercentHorizontal","jumpToPercentVertical","jumpToPercentBothDirection","jumpToLeft","jumpToRight","jumpToTop","jumpToBottom","jumpToTopLeft","jumpToTopRight","jumpToBottomLeft","jumpToBottomRight","jumpToDestination","getScrolledPercentHorizontal","getScrolledPercentVertical","getScrolledPercentBothDirection","setInnerContainerSize","setInnerContainerPosition"}
local _svAnimDirMethods={{"scrollToPercentHorizontal","jumpToPercentHorizontal",2,0},{"scrollToPercentVertical","jumpToPercentVertical",2,0},{"scrollToPercentBothDirection","jumpToPercentBothDirection",2,0},{"scrollToLeft","jumpToLeft",1,0},{"scrollToRight","jumpToRight",1,0},{"scrollToTop","jumpToTop",1,0},{"scrollToBottom","jumpToBottom",1,0},{"scrollToTopLeft","jumpToTopLeft",1,0},{"scrollToTopRight","jumpToTopRight",1,0},{"scrollToBottomLeft","jumpToBottomLeft",1,0},{"scrollToBottomRight","jumpToBottomRight",1,0}}
if axui.ScrollView then
local origSetDir=_rawScrollViewSetDir
local origGetDir=axui.ScrollView.getDirection if origSetDir then _setClsMethod(axui.ScrollView,"setDirection",function(self,dir)
local s=_svStateOf(self)if s.useTouchToggle then return _setDirKeepPos(self,dir)end s.savedDir=dir if not s.moveEnabled and not s._autoScrolling then return _setDirKeepPos(self,0)end return _setDirKeepPos(self,dir)
end)end if origGetDir then _setClsMethod(axui.ScrollView,"getDirection",function(self)local s=_svStateOf(self)
if not s.moveEnabled and not s.useTouchToggle and s.savedDir~=nil then return s.savedDir end return origGetDir(self)end)end
_setClsMethod(axui.ScrollView,"setTouchMovedEnabled",function(self,b)local s=_svStateOf(self)local en=(b~=false)
local wasAuto=s._autoScrolling s._autoScrolling=false s._autoScrollTok=(s._autoScrollTok or 0)+1
if s.moveEnabled==en and not wasAuto then return end s.moveEnabled=en if origSetDir and origGetDir then if not en then
local cur=origGetDir(self)if cur~=0 then s.savedDir=cur end _setDirKeepPos(self,0)else if s.savedDir~=nil and s.savedDir~=0 then
_setDirKeepPos(self,s.savedDir)end end elseif self.setTouchEnabled then self:setTouchEnabled(en)end end)
_setClsMethod(axui.ScrollView,"isTouchMovedEnabled",function(self)return _svStateOf(self).moveEnabled end)
for _,mName in ipairs(_svSyncDirMethods)do local origM=axui.ScrollView[mName]if origM then
_setClsMethod(axui.ScrollView,mName,function(self,...)return _withSavedScrollDir(self,origM,...)end)end end
for _,spec in ipairs(_svAnimDirMethods)do local origM=axui.ScrollView[spec[1]]if origM then
_setClsMethod(axui.ScrollView,spec[1],_wrapAnimatedScroll(origM,spec[2],spec[3],spec[4]))end end
_installDefaults(axui.ScrollView,{setTouchEndSmoothMove=function(self,b)if self.setInertiaScrollEnabled then self:setInertiaScrollEnabled(b~=false)end
end,getScrollToPercentVertical=function(self)return self.getScrolledPercentVertical and self:getScrolledPercentVertical()or 0
end,getScrollToPercentHorizontal=function(self)return self.getScrolledPercentHorizontal and self:getScrolledPercentHorizontal()or 0
end,getScrollViewTouchStartPos=function(self)return self:getTouchBeganPosition()end,
getScrollViewTouchMovePos=function(self)return self:getTouchMovePosition()end,getScrollViewTouchEndPos=function(self)return self:getTouchEndPosition()end,
addTouchEventListenerScrollView=function(self,target,selector)if self.addTouchEventListener then return self:addTouchEventListener(target,selector)end
end,addEventListenerScrollView=function(self,target,selector)local reg=self.addScrollViewEventListener or self.addEventListener
if reg then return reg(self,function(sender,ev)if not sender or(tolua and tolua.isnull and tolua.isnull(sender))then return end _invokeLegacyWidgetCb(target,selector,sender,_mapAxmolScrollEvent(ev))
end)end end,})end if axui.ListView then
for _,mName in ipairs({"forceDoLayout","doLayout","pushBackCustomItem","insertCustomItem","removeItem","removeAllItems","jumpToItem"})do
local origM=axui.ListView[mName]if origM then _setClsMethod(axui.ListView,mName,function(self,...)return _withSavedScrollDir(self,origM,...)
end)end end
for _,mName in ipairs(_svSyncDirMethods)do local origM=axui.ListView[mName]
if origM and origM~=(axui.ScrollView and axui.ScrollView[mName])then
_setClsMethod(axui.ListView,mName,function(self,...)return _withSavedScrollDir(self,origM,...)end)end end
for _,spec in ipairs(_svAnimDirMethods)do local origM=axui.ListView[spec[1]]
if origM and origM~=(axui.ScrollView and axui.ScrollView[spec[1]])then
_setClsMethod(axui.ListView,spec[1],_wrapAnimatedScroll(origM,spec[2],spec[3],spec[4]))end end
if axui.ListView.scrollToItem then local origSTI=axui.ListView.scrollToItem
_setClsMethod(axui.ListView,"scrollToItem",_wrapAnimatedScroll(origSTI,"jumpToItem",4,1))end
_setClsMethod(axui.ListView,"setTouchMovedEnabled",function(self,b)local s=_svStateOf(self)local en=(b~=false)
s.useTouchToggle=true s.moveEnabled=en s.savedDir=nil s._autoScrolling=false if self.setTouchEnabled then self:setTouchEnabled(en)end end)
if axui.ScrollView and axui.ScrollView.isTouchMovedEnabled then _setClsMethod(axui.ListView,"isTouchMovedEnabled",axui.ScrollView.isTouchMovedEnabled)end
_installDefaults(axui.ListView,{refreshView=function(self)if self.forceDoLayout then self:forceDoLayout()
elseif self.requestDoLayout then self:requestDoLayout()end end,getDirection=(axui.ScrollView and axui.ScrollView.getDirection)or function()return 1 end,
addEventListenerListView=function(self,target,selector)if self.addEventListener then return self:addEventListener(function(sender,ev)
_invokeLegacyWidgetCb(target,selector,sender,tonumber(ev)or 0)end)end end,})
_setClsMethod(axui.ListView,"addEventListenerScrollView",function(self,target,selector)
local reg=self.addScrollViewEventListener or(axui.ScrollView and axui.ScrollView.addEventListener)if reg then
return reg(self,function(sender,ev)if not sender or(tolua and tolua.isnull and tolua.isnull(sender))then return end _invokeLegacyWidgetCb(target,selector,sender,_mapAxmolScrollEvent(ev))
end)end end)
if axui.ScrollView and axui.ScrollView.setDirection then _setClsMethod(axui.ListView,"setDirection",axui.ScrollView.setDirection)end end if axui.PageView then _installDefaults(axui.PageView,{addEventListenerPageView=function(self,target,selector)
if self.addEventListener then return self:addEventListener(function(sender,ev)_invokeLegacyWidgetCb(target,selector,sender,tonumber(ev)or 0)
end)end end,})end if axui.Slider then _installDefaults(axui.Slider,{addEventListenerSlider=function(self,target,selector)
if self.addEventListener then return self:addEventListener(function(sender,ev)_invokeLegacyWidgetCb(target,selector,sender,tonumber(ev)or 0)
end)end end,})end if axui.TextField then _installDefaults(axui.TextField,{addEventListenerTextField=function(self,target,selector)
if self.addEventListener then return self:addEventListener(function(sender,ev)_invokeLegacyWidgetCb(target,selector,sender,tonumber(ev)or 0)
end)end end,})end do local _ccAliases={CCNode="Node",CCLayer="Layer",CCLayerColor="LayerColor",CCLayerGradient="LayerGradient",
CCScene="Scene",CCSprite="Sprite",CCSpriteFrame="SpriteFrame",CCSpriteBatchNode="SpriteBatchNode",CCBatchNode="SpriteBatchNode",
CCLabelTTF="Label",CCLabelBMFont="Label",CCLabelAtlas="LabelAtlas",CCProgressTimer="ProgressTimer",CCClippingNode="ClippingNode",CCDrawNode="DrawNode",
CCRenderTexture="RenderTexture",CCMenu="Menu",CCMenuItem="MenuItem",CCMenuItemLabel="MenuItemLabel",CCMenuItemSprite="MenuItemSprite",CCMenuItemImage="MenuItemImage",
CCTMXTiledMap="FastTMXTiledMap",CCParticleSystemQuad="ParticleSystemQuad",CCAction="Action",CCFiniteTimeAction="FiniteTimeAction",CCActionInterval="ActionInterval",
CCSpeed="Speed",CCRepeat="Repeat",CCRepeatForever="RepeatForever",CCSequence="Sequence",CCSpawn="Spawn",CCDelayTime="DelayTime",
CCMoveBy="MoveBy",CCMoveTo="MoveTo",CCScaleBy="ScaleBy",CCScaleTo="ScaleTo",CCRotateBy="RotateBy",CCRotateTo="RotateTo",CCSkewBy="SkewBy",CCSkewTo="SkewTo",
CCJumpBy="JumpBy",CCJumpTo="JumpTo",CCBezierBy="BezierBy",CCBezierTo="BezierTo",CCBlink="Blink",CCFadeIn="FadeIn",CCFadeOut="FadeOut",CCFadeTo="FadeTo",
CCTintBy="TintBy",CCTintTo="TintTo",CCOrbitCamera="OrbitCamera",CCProgressTo="ProgressTo",CCProgressFromTo="ProgressFromTo",
CCShow="Show",CCHide="Hide",CCPlace="Place",CCToggleVisibility="ToggleVisibility",CCRemoveSelf="RemoveSelf",CCCallFunc="CallFunc",CCCallFuncN="CallFunc",
CCEaseIn="EaseIn",CCEaseOut="EaseOut",CCEaseInOut="EaseInOut",CCEaseSineIn="EaseSineIn",CCEaseSineOut="EaseSineOut",CCEaseSineInOut="EaseSineInOut",
CCEaseBackIn="EaseBackIn",CCEaseBackOut="EaseBackOut",CCEaseBackInOut="EaseBackInOut",CCEaseBounceIn="EaseBounceIn",CCEaseBounceOut="EaseBounceOut",CCEaseBounceInOut="EaseBounceInOut",
CCEaseElasticIn="EaseElasticIn",CCEaseElasticOut="EaseElasticOut",CCEaseElasticInOut="EaseElasticInOut",
CCEaseExponentialIn="EaseExponentialIn",CCEaseExponentialOut="EaseExponentialOut",CCEaseExponentialInOut="EaseExponentialInOut",
}for ccName,axName in pairs(_ccAliases)do if rawget(_G,ccName)==nil and ax and ax[axName]~=nil then
rawset(_G,ccName,ax[axName])end end if rawget(_G,"CCBatchNode")==nil then rawset(_G,"CCBatchNode",rawget(_G,"CCSpriteBatchNode"))end end if ccs.ArmatureAnimation and ccs.ArmatureAnimation.play then
local origArmPlay=ccs.ArmatureAnimation.play _setClsMethod(ccs.ArmatureAnimation,"play",function(self,name,durationTo,arg3,arg4)
if arg4~=nil then return origArmPlay(self,name,durationTo or-1,arg4)end if arg3~=nil then return origArmPlay(self,name,durationTo or-1,arg3)end
if durationTo~=nil then return origArmPlay(self,name,durationTo)end return origArmPlay(self,name)end)end
if ccs and ccs.ArmatureAnimation then local _animStop=function(self)if self.getCurrentMovementID and self.gotoAndPause then
local okId,movId=pcall(self.getCurrentMovementID,self)if okId and type(movId)=="string"and movId~=""then
pcall(self.gotoAndPause,self,0)end end end _installDefaults(ccs.ArmatureAnimation,{stop=_animStop,pause=_animStop,
resume=function(self)if self.getCurrentMovementID and self.play then local okId,movId=pcall(self.getCurrentMovementID,self)
if okId and type(movId)=="string"and movId~=""then pcall(self.play,self,movId)end end end,})end
do local function _disableScrollBarsTree(node)if not node then return end if type(node.setScrollBarEnabled)=="function"then
pcall(node.setScrollBarEnabled,node,false)end if type(node.getChildren)=="function"then local okC,children=pcall(node.getChildren,node)
if okC and type(children)=="table"then for i=1,#children do _disableScrollBarsTree(children[i])end end end end
for _,svCls in ipairs({axui.ScrollView,axui.ListView,axui.PageView})do if type(svCls)=="table"and type(svCls.create)=="function"then
local origCreate=svCls.create _setClsMethod(svCls,"create",function(...)local w=origCreate(...)if w and type(w.setScrollBarEnabled)=="function"then
pcall(w.setScrollBarEnabled,w,false)end return w end)end end
local grCls=rawget(_G,"GUIReader")or(ccs and ccs.GUIReader)if type(grCls)=="table"then
for _,mName in ipairs({"widgetFromJsonFile","widgetFromPbFile"})do if type(grCls[mName])=="function"then
local origLoad=grCls[mName]grCls[mName]=function(...)local root=origLoad(...)_disableScrollBarsTree(root)return root end end end end end
rawset(_G,"__KESTREL_AXMOL_RUNTIME_SHIM__",true)
if type(package)=="table"and type(package.loaded)=="table"then package.loaded["compat_axmol_runtime"]=true
end return true
