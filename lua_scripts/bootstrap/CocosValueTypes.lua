local existing=rawget(_G,"__KESTREL_COCOS_VALUE_TYPES__")
if type(existing)=="table"then
return existing
end
local CocosValueTypes={}
rawset(_G,"__KESTREL_COCOS_VALUE_TYPES__",CocosValueTypes)
package.loaded["bootstrap.CocosValueTypes"]=CocosValueTypes
package.loaded["bootstrap/CocosValueTypes"]=CocosValueTypes
package.loaded["CocosValueTypes"]=CocosValueTypes
local rawget,rawset=rawget,rawset
local type,tonumber,tostring=type,tonumber,tostring
local setmetatable,getmetatable=setmetatable,getmetatable
local math,string,table=math,string,table
function CocosValueTypes.installStdCompat()
_G.unpack=rawget(_G,"unpack")or table.unpack
_G.loadstring=rawget(_G,"loadstring")or load
math.mod=math.mod or math.fmod
math.atan2=math.atan2 or math.atan
string.gfind=string.gfind or string.gmatch
table.getn=table.getn or function(t)return#t end
if not rawget(_G,"setfenv")and debug and debug.upvaluejoin then
_G.setfenv=function(fn,env)
if type(fn)=="number"then
local info=debug.getinfo(fn+1,"f")
fn=info and info.func or nil
end
if type(fn)~="function"then return fn end
local i=1
while true do
local name=debug.getupvalue(fn,i)
if name=="_ENV"then
debug.upvaluejoin(fn,i,function()return env end,1)
break
elseif not name then
break
end
i=i+1
end
return fn
end
end
if not rawget(_G,"getfenv")and debug and debug.getupvalue then
_G.getfenv=function(fn)
if fn==nil or fn==0 then return _G end
if type(fn)=="number"then
local info=debug.getinfo(fn+1,"f")
fn=info and info.func or nil
end
if type(fn)~="function"then return _G end
local i=1
while true do
local name,val=debug.getupvalue(fn,i)
if name=="_ENV"then return val or _G end
if not name then break end
i=i+1
end
return _G
end
end
if not string.split then
function string.split(input,delimiter)
input=tostring(input or"")
delimiter=tostring(delimiter or"")
if delimiter==""then return{input}end
local pos,arr,n=1,{},0
while true do
local st,sp=string.find(input,delimiter,pos,true)
if not st then break end
n=n+1
arr[n]=string.sub(input,pos,st-1)
pos=sp+1
end
arr[n+1]=string.sub(input,pos)
return arr
end
end
if not string.trim then
function string.trim(input)
return(string.gsub(tostring(input or""),"^%s*(.-)%s*$","%1"))
end
end
end
local pointMt
local function makePoint(x,y)
if type(x)=="table"and y==nil then
return setmetatable({x=tonumber(x.x or x[1])or 0,y=tonumber(x.y or x[2])or 0},pointMt)
end
return setmetatable({x=tonumber(x)or 0,y=tonumber(y)or 0},pointMt)
end
pointMt={
__index=function(p,k)
if k==1 then return rawget(p,"x")or 0 end
if k==2 then return rawget(p,"y")or 0 end
return nil
end,
__add=function(a,b)return makePoint(a.x+b.x,a.y+b.y)end,
__sub=function(a,b)return makePoint(a.x-b.x,a.y-b.y)end,
__unm=function(a)return makePoint(-a.x,-a.y)end,
__eq=function(a,b)return type(a)=="table"and type(b)=="table"and a.x==b.x and a.y==b.y end,
__mul=function(a,b)
if type(b)=="number"then return makePoint(a.x*b,a.y*b)end
if type(a)=="number"then return makePoint(a*b.x,a*b.y)end
return makePoint(a.x*b.x,a.y*b.y)
end,
}
local sizeMt
local function makeSize(w,h)
if type(w)=="table"and h==nil then
return setmetatable({width=tonumber(w.width or w[1])or 0,height=tonumber(w.height or w[2])or 0},sizeMt)
end
return setmetatable({width=tonumber(w)or 0,height=tonumber(h)or 0},sizeMt)
end
sizeMt={
__index=function(s,k)
if k==1 then return rawget(s,"width")or 0 end
if k==2 then return rawget(s,"height")or 0 end
return nil
end,
__eq=function(a,b)return type(a)=="table"and type(b)=="table"and a.width==b.width and a.height==b.height end,
__sub=function(a,b)return makeSize(a.width-b.width,a.height-b.height)end,
__mul=function(a,s)return makeSize(a.width*s,a.height*s)end,
__div=function(a,s)return makeSize(a.width/s,a.height/s)end,
}
local function rectCoords(r)
local o=rawget(r,"origin")
local s=rawget(r,"size")
local rx=(type(o)=="table"and o.x)or rawget(r,"x")or 0
local ry=(type(o)=="table"and o.y)or rawget(r,"y")or 0
local rw=(type(s)=="table"and s.width)or rawget(r,"width")or 0
local rh=(type(s)=="table"and s.height)or rawget(r,"height")or 0
return rx,ry,rw,rh
end
local rectMethods={
containsPoint=function(r,pt)
if not pt then return false end
local rx,ry,rw,rh=rectCoords(r)
return pt.x>=rx and pt.x<=(rx+rw)and pt.y>=ry and pt.y<=(ry+rh)
end,
intersectsRect=function(a,b)
if not b then return false end
local ax,ay,aw,ah=rectCoords(a)
local bx,by,bw,bh=rectCoords(b)
return not(ax>bx+bw or ax+aw<bx or ay>by+bh or ay+ah<by)
end,
getMinX=function(r)local rx=rectCoords(r);return rx end,
getMidX=function(r)local rx,_,rw=rectCoords(r);return rx+rw*0.5 end,
getMaxX=function(r)local rx,_,rw=rectCoords(r);return rx+rw end,
getMinY=function(r)local _,ry=rectCoords(r);return ry end,
getMidY=function(r)local _,ry,_,rh=rectCoords(r);return ry+rh*0.5 end,
getMaxY=function(r)local _,ry,_,rh=rectCoords(r);return ry+rh end,
}
local rectMt={
__index=function(r,k)
if k=="origin"then
local o=makePoint(rawget(r,"x")or 0,rawget(r,"y")or 0)
rawset(r,"origin",o)
return o
elseif k=="size"then
local s=makeSize(rawget(r,"width")or 0,rawget(r,"height")or 0)
rawset(r,"size",s)
return s
elseif k==1 then return(rawget(r,"origin")and r.origin.x)or rawget(r,"x")or 0
elseif k==2 then return(rawget(r,"origin")and r.origin.y)or rawget(r,"y")or 0
elseif k==3 then return(rawget(r,"size")and r.size.width)or rawget(r,"width")or 0
elseif k==4 then return(rawget(r,"size")and r.size.height)or rawget(r,"height")or 0
end
return rectMethods[k]
end,
}
local function enrichRect(r)
if type(r)=="table"then
return setmetatable(r,rectMt)
end
return r
end
local function makeRect(x,y,w,h)
if type(x)=="table"and y==nil then
local rx,ry,rw,rh=rectCoords(x)
return enrichRect({x=tonumber(rx)or 0,y=tonumber(ry)or 0,width=tonumber(rw)or 0,height=tonumber(rh)or 0})
end
return enrichRect({x=tonumber(x)or 0,y=tonumber(y)or 0,width=tonumber(w)or 0,height=tonumber(h)or 0})
end
local bezierMt={
__newindex=function(t,k,v)
rawset(t,k,v)
if k=="controlPoint_1"then rawset(t,1,v)
elseif k=="controlPoint_2"then rawset(t,2,v)
elseif k=="endPosition"then rawset(t,3,v)
end
end,
}
local function makeBezierConfig()
local p0=makePoint(0,0)
return setmetatable({p0,p0,p0,controlPoint_1=p0,controlPoint_2=p0,endPosition=p0},bezierMt)
end
local function makeBlendFunc(src,dst)
return{src=src or rawget(_G,"GL_ONE")or 1,dst=dst or rawget(_G,"GL_ZERO")or 0}
end
local function makeCcc3(r,g,b)return{r=tonumber(r)or 0,g=tonumber(g)or 0,b=tonumber(b)or 0}end
local function makeCcc4(r,g,b,a)
return{r=tonumber(r)or 0,g=tonumber(g)or 0,b=tonumber(b)or 0,a=(a~=nil)and tonumber(a)or 255}
end
local function makeCcc4f(r,g,b,a)
return{r=tonumber(r)or 0,g=tonumber(g)or 0,b=tonumber(b)or 0,a=(a~=nil)and tonumber(a)or 1}
end
CocosValueTypes.makePoint=makePoint
CocosValueTypes.makeSize=makeSize
CocosValueTypes.makeRect=makeRect
CocosValueTypes.enrichRect=enrichRect
CocosValueTypes.makeCcc3=makeCcc3
CocosValueTypes.makeCcc4=makeCcc4
CocosValueTypes.makeCcc4f=makeCcc4f
CocosValueTypes.makeBlendFunc=makeBlendFunc
CocosValueTypes.makeBezierConfig=makeBezierConfig
function CocosValueTypes.installValueTypes(opts)
opts=opts or{}
local forceVT=opts.forceValueTypes and true or false
_G.CCPoint=(not forceVT and rawget(_G,"CCPoint"))or makePoint
_G.ccp=(not forceVT and rawget(_G,"ccp"))or makePoint
_G.CCPointMake=(not forceVT and rawget(_G,"CCPointMake"))or makePoint
_G.CCPointZero=(not forceVT and rawget(_G,"CCPointZero"))or makePoint(0,0)
_G.ccpAdd=rawget(_G,"ccpAdd")or function(a,b)return makePoint(a.x+b.x,a.y+b.y)end
_G.ccpSub=rawget(_G,"ccpSub")or function(a,b)return makePoint(a.x-b.x,a.y-b.y)end
_G.ccpMult=rawget(_G,"ccpMult")or function(a,s)return makePoint(a.x*s,a.y*s)end
_G.ccpMidpoint=rawget(_G,"ccpMidpoint")or function(a,b)return makePoint((a.x+b.x)*0.5,(a.y+b.y)*0.5)end
_G.ccpDot=rawget(_G,"ccpDot")or function(a,b)return a.x*b.x+a.y*b.y end
_G.ccpLength=rawget(_G,"ccpLength")or function(a)return math.sqrt(a.x*a.x+a.y*a.y)end
_G.ccpDistance=rawget(_G,"ccpDistance")or function(a,b)
local dx,dy=a.x-b.x,a.y-b.y
return math.sqrt(dx*dx+dy*dy)
end
_G.CCSize=(not forceVT and rawget(_G,"CCSize"))or makeSize
_G.CCSizeMake=(not forceVT and rawget(_G,"CCSizeMake"))or makeSize
_G.CCSizeZero=(not forceVT and rawget(_G,"CCSizeZero"))or makeSize(0,0)
if forceVT or opts.forceRect or rawget(_G,"CCRect")==nil then
_G.CCRect=makeRect
end
if forceVT or opts.forceRect or rawget(_G,"CCRectMake")==nil then
_G.CCRectMake=_G.CCRect
end
_G.CCRectZero=(not forceVT and rawget(_G,"CCRectZero"))or makeRect(0,0,0,0)
_G.ccc3=(not forceVT and rawget(_G,"ccc3"))or makeCcc3
_G.ccc4=(not forceVT and rawget(_G,"ccc4"))or makeCcc4
_G.ccc4f=(not forceVT and rawget(_G,"ccc4f"))or makeCcc4f
_G.ccBlendFunc=rawget(_G,"ccBlendFunc")or makeBlendFunc
_G.ccBezierConfig=rawget(_G,"ccBezierConfig")or makeBezierConfig
end
local GLOBAL_CONSTANTS={
TargetIOS="ios",TargetAndroid="android",
kEditBoxInputModeAny=0,kEditBoxInputModeEmailAddr=1,kEditBoxInputModeNumeric=2,
kEditBoxInputModePhoneNumber=3,kEditBoxInputModeUrl=4,kEditBoxInputModeDecimal=5,
kEditBoxInputModeSingleLine=6,
kEditBoxInputFlagPassword=0,kEditBoxInputFlagSensitive=1,kEditBoxInputFlagInitialCapsWord=2,
kEditBoxInputFlagInitialCapsSentence=3,kEditBoxInputFlagInitialCapsAllCharacters=4,
kEditBoxInputFlagLowercaseAllCharacters=5,
kKeyboardReturnTypeDefault=0,kKeyboardReturnTypeDone=1,kKeyboardReturnTypeSend=2,
kKeyboardReturnTypeSearch=3,kKeyboardReturnTypeGo=4,
kCCProgressTimerTypeRadial=0,kCCProgressTimerTypeBar=1,
kCCTextAlignmentLeft=0,kCCTextAlignmentCenter=1,kCCTextAlignmentRight=2,
kCCVerticalTextAlignmentTop=0,kCCVerticalTextAlignmentCenter=1,kCCVerticalTextAlignmentBottom=2,
GL_ZERO=0,GL_ONE=1,GL_SRC_COLOR=2,GL_ONE_MINUS_SRC_COLOR=3,
GL_SRC_ALPHA=4,GL_ONE_MINUS_SRC_ALPHA=5,GL_DST_COLOR=6,
GL_ONE_MINUS_DST_COLOR=7,GL_DST_ALPHA=8,GL_ONE_MINUS_DST_ALPHA=9,
kCCTexture2DPixelFormat_RGBA8888=26,kCCTexture2DPixelFormat_RGB888=25,
kCCTexture2DPixelFormat_RGB565=29,kCCTexture2DPixelFormat_A8=23,
kCCTexture2DPixelFormat_RGBA4444=30,kCCTexture2DPixelFormat_RGB5A1=31,
kCCTexture2DPixelFormat_Default=26,
kCCScrollViewDirectionNone=-1,kCCScrollViewDirectionHorizontal=0,
kCCScrollViewDirectionVertical=1,kCCScrollViewDirectionBoth=2,
kCCDirectorProjection2D=0,kCCDirectorProjection3D=1,
BRIGHT_NONE=-1,BRIGHT_NORMAL=0,BRIGHT_HIGHLIGHT=1,
UI_TEX_TYPE_LOCAL=0,UI_TEX_TYPE_PLIST=1,
TOUCH_EVENT_BEGAN=0,TOUCH_EVENT_MOVED=1,TOUCH_EVENT_ENDED=2,TOUCH_EVENT_CANCELED=3,
LAYOUT_COLOR_NONE=0,LAYOUT_COLOR_SOLID=1,LAYOUT_COLOR_GRADIENT=2,
LAYOUT_ABSOLUTE=0,LAYOUT_LINEAR_VERTICAL=1,LAYOUT_LINEAR_HORIZONTAL=2,LAYOUT_RELATIVE=3,
LoadingBarTypeLeft=0,LoadingBarTypeRight=1,
SLIDER_PERCENTCHANGED=0,
CHECKBOX_STATE_EVENT_SELECTED=0,CHECKBOX_STATE_EVENT_UNSELECTED=1,
SCROLLVIEW_DIR_NONE=0,SCROLLVIEW_DIR_VERTICAL=1,SCROLLVIEW_DIR_HORIZONTAL=2,SCROLLVIEW_DIR_BOTH=3,
SCROLLVIEW_EVENT_SCROLL_TO_TOP=0,SCROLLVIEW_EVENT_SCROLL_TO_BOTTOM=1,
SCROLLVIEW_EVENT_SCROLL_TO_LEFT=2,SCROLLVIEW_EVENT_SCROLL_TO_RIGHT=3,
SCROLLVIEW_EVENT_SCROLLING=4,SCROLLVIEW_EVENT_BOUNCE_TOP=5,
SCROLLVIEW_EVENT_BOUNCE_BOTTOM=6,SCROLLVIEW_EVENT_BOUNCE_LEFT=7,
SCROLLVIEW_EVENT_BOUNCE_RIGHT=8,SCROLLVIEW_EVENT_SCROLL_END=9,
SCROLLVIEW_TOUCH_EVENT_BEGAN=0,SCROLLVIEW_TOUCH_EVENT_MOVED=1,SCROLLVIEW_TOUCH_EVENT_ENDED=2,
LISTVIEW_ONSELECTEDITEM_START=0,LISTVIEW_ONSELECTEDITEM_END=1,
PAGEVIEW_EVENT_TURNING=0,PAGEVIEW_TOUCHLEFT=0,PAGEVIEW_TOUCHRIGHT=1,
TEXTFIELD_EVENT_ATTACH_WITH_IME=0,TEXTFIELD_EVENT_DETACH_WITH_IME=1,
TEXTFIELD_EVENT_INSERT_TEXT=2,TEXTFIELD_EVENT_DELETE_BACKWARD=3,
}
local ENUM_TABLES={
TouchEventType={began=0,moved=1,ended=2,canceled=3,BEGAN=0,MOVED=1,ENDED=2,CANCELED=3},
LayoutType={absolute=0,linearVertical=1,linearHorizontal=2,relative=3,ABSOLUTE=0,VERTICAL=1,HORIZONTAL=2,RELATIVE=3},
LayoutBackGroundColorType={none=0,solid=1,gradient=2,NONE=0,SOLID=1,GRADIENT=2},
TextureResType={localType=0,plistType=1,LOCAL=0,PLIST=1,UI_TEX_TYPE_LOCAL=0,UI_TEX_TYPE_PLIST=1},
LoadingBarType={left=0,right=1,LEFT=0,RIGHT=1},
SliderEventType={percentChanged=0,percent_changed=0},
CheckBoxEventType={selected=0,unselected=1},
ScrollviewEventType={
scrollToTop=0,scrollToBottom=1,scrollToLeft=2,scrollToRight=3,
scrolling=4,bounceTop=5,bounceBottom=6,bounceLeft=7,bounceRight=8,scrollEnd=9,
},
ListViewEventType={onSelectedItemStart=0,onSelectedItemEnd=1},
PageViewEventType={turning=0},
TextFiledEventType={attachWithIme=0,detachWithIme=1,insertText=2,deleteBackward=3},
}
function CocosValueTypes.installConstants(engineNs)
engineNs=engineNs or(type(rawget(_G,"ax"))=="table"and rawget(_G,"ax"))or(type(rawget(_G,"cc"))=="table"and rawget(_G,"cc"))or nil
local plat=engineNs and((engineNs.ApplicationBase and engineNs.ApplicationBase.Platform)
or(engineNs.ApplicationProtocol and engineNs.ApplicationProtocol.Platform))or nil
if rawget(_G,"kTargetWindows")==nil then _G.kTargetWindows=(plat and(plat.OS_WINDOWS or plat.WINDOWS or plat.Win32))or 1 end
if rawget(_G,"kTargetLinux")==nil then _G.kTargetLinux=(plat and(plat.OS_LINUX or plat.LINUX or plat.Linux))or 3 end
if rawget(_G,"kTargetMacOS")==nil then _G.kTargetMacOS=(plat and(plat.OS_MAC or plat.MACOS or plat.OSX))or 4 end
if rawget(_G,"kTargetAndroid")==nil then _G.kTargetAndroid=(plat and(plat.OS_ANDROID or plat.ANDROID or plat.Android))or 5 end
if rawget(_G,"kTargetIphone")==nil then _G.kTargetIphone=(plat and(plat.OS_IPHONE or plat.IOS or plat.iOS))or 6 end
if rawget(_G,"kTargetIpad")==nil then _G.kTargetIpad=(plat and(plat.OS_IPAD or plat.IOS or plat.iOS))or 6 end
for k,v in pairs(GLOBAL_CONSTANTS)do
if rawget(_G,k)==nil then rawset(_G,k,v)end
end
for k,tbl in pairs(ENUM_TABLES)do
if rawget(_G,k)==nil then rawset(_G,k,tbl)end
end
if rawget(_G,"ccWHITE")==nil then _G.ccWHITE=makeCcc3(255,255,255)end
if rawget(_G,"ccYELLOW")==nil then _G.ccYELLOW=makeCcc3(255,255,0)end
if rawget(_G,"ccBLUE")==nil then _G.ccBLUE=makeCcc3(0,0,255)end
if rawget(_G,"ccGREEN")==nil then _G.ccGREEN=makeCcc3(0,255,0)end
if rawget(_G,"ccRED")==nil then _G.ccRED=makeCcc3(255,0,0)end
if rawget(_G,"ccMAGENTA")==nil then _G.ccMAGENTA=makeCcc3(255,0,255)end
if rawget(_G,"ccBLACK")==nil then _G.ccBLACK=makeCcc3(0,0,0)end
if rawget(_G,"ccORANGE")==nil then _G.ccORANGE=makeCcc3(255,127,0)end
if rawget(_G,"ccGRAY")==nil then _G.ccGRAY=makeCcc3(166,166,166)end
end
local function makeCCString(val)
if type(val)=="table"and type(val.getCString)=="function"then return val end
local s=tostring(val~=nil and val or"")
return{getCString=function()return s end,length=function()return#s end,_val=s}
end
local ccArrayMethods={
count=function(t)return#t end,
addObject=function(t,obj)t[#t+1]=obj end,
insertObject=function(t,obj,idx)table.insert(t,(tonumber(idx)or 0)+1,obj)end,
removeLastObject=function(t)t[#t]=nil end,
removeObjectAtIndex=function(t,idx)table.remove(t,(tonumber(idx)or 0)+1)end,
removeAllObjects=function(t)for i=#t,1,-1 do t[i]=nil end end,
objectAtIndex=function(t,idx)return t[(tonumber(idx)or 0)+1]end,
lastObject=function(t)return t[#t]end,
containsObject=function(t,obj)
for i=1,#t do if t[i]==obj then return true end end
return false
end,
indexOfObject=function(t,obj)
for i=1,#t do if t[i]==obj then return i-1 end end
return nil
end,
}
local ccArrayMt={__index=ccArrayMethods}
local ccDictMt={
__index={
objectForKey=function(t,k)
local v=rawget(t,k)
if v==nil then return nil end
if type(v)=="table"then return v end
return makeCCString(v)
end,
setObject=function(t,v,k)rawset(t,k,v)end,
removeObjectForKey=function(t,k)rawset(t,k,nil)end,
removeAllObjects=function(t)for k in pairs(t)do rawset(t,k,nil)end end,
allKeys=function(t)
local keys=setmetatable({},ccArrayMt)
for k in pairs(t)do keys[#keys+1]=makeCCString(k)end
return keys
end,
},
}
local function wrapArrayTable(tbl)
if type(tbl)=="table"and getmetatable(tbl)==nil then
for i=1,#tbl do
if type(tbl[i])=="table"and getmetatable(tbl[i])==nil then
setmetatable(tbl[i],ccDictMt)
end
end
setmetatable(tbl,ccArrayMt)
end
return tbl
end
local function makeCCArray(items)
local arr={}
if type(items)=="table"then
for i=1,#items do arr[i]=items[i]end
end
return setmetatable(arr,ccArrayMt)
end
local function makeCCDictionary(map)
local d={}
if type(map)=="table"then
for k,v in pairs(map)do d[k]=v end
end
return setmetatable(d,ccDictMt)
end
CocosValueTypes.makeCCString=makeCCString
CocosValueTypes.makeCCArray=makeCCArray
CocosValueTypes.makeCCDictionary=makeCCDictionary
CocosValueTypes.wrapArrayTable=wrapArrayTable
local LEGACY_TOLUA_TYPES={
["axui.Widget"]="Widget",["ccui.Widget"]="Widget",
["axui.Layout"]="Layout",["ccui.Layout"]="Layout",
["axui.Button"]="Button",["ccui.Button"]="Button",
["axui.CheckBox"]="CheckBox",["ccui.CheckBox"]="CheckBox",
["axui.ImageView"]="ImageView",["ccui.ImageView"]="ImageView",
["axui.Text"]="Label",["ccui.Text"]="Label",
["axui.TextAtlas"]="LabelAtlas",["ccui.TextAtlas"]="LabelAtlas",
["axui.TextBMFont"]="LabelBMFont",["ccui.TextBMFont"]="LabelBMFont",
["axui.LoadingBar"]="LoadingBar",["ccui.LoadingBar"]="LoadingBar",
["axui.Slider"]="Slider",["ccui.Slider"]="Slider",
["axui.TextField"]="TextField",["ccui.TextField"]="TextField",
["axui.ScrollView"]="ScrollView",["ccui.ScrollView"]="ScrollView",
["axui.ListView"]="ListView",["ccui.ListView"]="ListView",
["axui.PageView"]="PageView",["ccui.PageView"]="PageView",
["ccs.ComRender"]="CCComRender",
}
CocosValueTypes.LEGACY_TOLUA_TYPES=LEGACY_TOLUA_TYPES
function CocosValueTypes.normalizeToluaType(rawType)
return LEGACY_TOLUA_TYPES[rawType]or rawType
end
function CocosValueTypes.installToluaCompat()
local tl=rawget(_G,"tolua")
local peers=setmetatable({},{__mode="k"})
if type(tl)~="table"then
tl={}
rawset(_G,"tolua",tl)
end
local AXMOL_CAST_TARGETS={
Widget="axui.Widget",UIWidget="axui.Widget",
Layout="axui.Layout",UILayout="axui.Layout",Panel="axui.Layout",UIPanel="axui.Layout",
Button="axui.Button",UIButton="axui.Button",TextButton="axui.Button",
CheckBox="axui.CheckBox",UICheckBox="axui.CheckBox",
ImageView="axui.ImageView",UIImageView="axui.ImageView",
LoadingBar="axui.LoadingBar",UILoadingBar="axui.LoadingBar",
Slider="axui.Slider",UISlider="axui.Slider",
TextField="axui.TextField",UITextField="axui.TextField",
ScrollView="axui.ScrollView",UIScrollView="axui.ScrollView",DragPanel="axui.ScrollView",
ListView="axui.ListView",UIListView="axui.ListView",
PageView="axui.PageView",UIPageView="axui.PageView",
Label="axui.Text",UILabel="axui.Text",Text="axui.Text",TextArea="axui.Text",
LabelAtlas="axui.TextAtlas",UILabelAtlas="axui.TextAtlas",TextAtlas="axui.TextAtlas",
LabelBMFont="axui.TextBMFont",UILabelBMFont="axui.TextBMFont",TextBMFont="axui.TextBMFont",
RichText="axui.RichText",UIRichText="axui.RichText",
CCScale9Sprite="axui.Scale9Sprite",Scale9Sprite="axui.Scale9Sprite",
CCEditBox="axui.EditBox",EditBox="axui.EditBox",
CCLabelTTF="ax.Label",CCLabelBMFont="ax.Label",
CCNode="ax.Node",Node="ax.Node",CCNodeRGBA="ax.Node",
CCLayer="ax.Layer",Layer="ax.Layer",CCLayerRGBA="ax.Layer",
CCScene="ax.Scene",Scene="ax.Scene",
CCSprite="ax.Sprite",Sprite="ax.Sprite",
CCSpriteBatchNode="ax.SpriteBatchNode",SpriteBatchNode="ax.SpriteBatchNode",
CCProgressTimer="ax.ProgressTimer",CCClippingNode="ax.ClippingNode",
CCArmature="ccs.Armature",Armature="ccs.Armature",
CCBone="ccs.Bone",Bone="ccs.Bone",CCSkin="ccs.Skin",Skin="ccs.Skin",
CCComRender="ccs.ComRender",ComRender="ccs.ComRender",
CCTMXTiledMap="ax.FastTMXTiledMap",CCTMXLayer="ax.FastTMXLayer",
UILayer="TouchGroup",
}
if not rawget(tl,"__kestrel_tolua_compat__")or tl.cast~=rawget(tl,"__kestrel_cast_fn__")then
rawset(tl,"__kestrel_tolua_compat__",true)
local origType=tl.rawtype or tl.type
local origCast=(tl.cast~=rawget(tl,"__kestrel_cast_fn__"))and tl.cast or rawget(tl,"__kestrel_orig_cast__")
rawset(tl,"__kestrel_orig_cast__",origCast)
local origIsNull=tl.isnull
local origGetPeer=tl.getpeer
local origSetPeer=tl.setpeer
tl.rawtype=origType or function(obj)return type(obj)end
tl.type=function(obj)
if type(obj)=="table"then
local explicit=obj.__tolua_type or obj.__cname
if type(explicit)=="string"then
return LEGACY_TOLUA_TYPES[explicit]or explicit
end
end
local rt=origType and origType(obj)or type(obj)
return LEGACY_TOLUA_TYPES[rt]or rt
end
tl.isnull=function(obj)
if obj==nil then return true end
if type(obj)=="table"then return rawget(obj,"__isnull")==true end
if origIsNull then return origIsNull(obj)end
return false
end
tl.getpeer=function(obj)
if type(obj)=="table"then return peers[obj]or obj end
if origGetPeer then return origGetPeer(obj)end
return peers[obj]
end
tl.setpeer=function(obj,p)
if obj==nil then return end
if type(obj)~="table"and origSetPeer then
origSetPeer(obj,p)
else
peers[obj]=p
end
end
tl.cast=function(obj,typeName)
if obj==nil then return nil end
if type(obj)=="userdata"and tl.isnull(obj)then return nil end
if type(typeName)~="string"or typeName==""or string.sub(typeName,1,1)=="<"then
return obj
end
if typeName=="CCString"and type(obj)~="userdata"then
return makeCCString(obj)
elseif typeName=="CCArray"and type(obj)=="table"then
if type(obj.count)~="function"then setmetatable(obj,ccArrayMt)end
return obj
elseif typeName=="CCDictionary"and type(obj)=="table"then
if type(obj.objectForKey)~="function"then setmetatable(obj,ccDictMt)end
return obj
end
if type(obj)=="table"then return obj end
if typeName=="CCSpriteBatchNode"or typeName=="ax.SpriteBatchNode"then
local rt=tl.rawtype and tl.rawtype(obj)or""
if string.find(tostring(rt),"Scale9Sprite",1,true)then
return obj
end
end
if typeName=="Widget"or typeName=="UIWidget"or typeName=="axui.Widget"then
local bt=rawget(_G,"BTUtil")
if bt and type(bt.checkType)=="function"then
local okChk,isW=pcall(bt.checkType,bt,obj,"Widget")
if okChk and not isW then return obj end
else
local rt=tostring((tl.rawtype and tl.rawtype(obj))or"")
if rt~=""and rt~="userdata"and rt~="ax.Node"and rt~="ax.Object"and rt~="CCNode"
and not string.find(rt,"^axui%.")and not string.find(rt,"^ccui%.")and rt~="TouchGroup"then
return obj
end
end
end
if origCast then
local mapped=AXMOL_CAST_TARGETS[typeName]or typeName
local ok1,c1=pcall(origCast,obj,mapped)
if ok1 and type(c1)=="userdata"then return c1 end
if mapped~=typeName then
local ok2,c2=pcall(origCast,obj,typeName)
if ok2 and type(c2)=="userdata"then return c2 end
end
end
return obj
end
rawset(tl,"__kestrel_cast_fn__",tl.cast)
end
_G.CCString=rawget(_G,"CCString")or{create=function(_,s)return makeCCString(s)end}
_G.CCArray=rawget(_G,"CCArray")or{create=function()return makeCCArray()end,createWithCapacity=function()return makeCCArray()end}
_G.CCDictionary=rawget(_G,"CCDictionary")or{create=function()return makeCCDictionary()end}
end
function CocosValueTypes.installAll(opts)
CocosValueTypes.installStdCompat()
CocosValueTypes.installConstants(opts and opts.engineNs)
CocosValueTypes.installValueTypes(opts)
CocosValueTypes.installToluaCompat()
return CocosValueTypes
end
return CocosValueTypes
