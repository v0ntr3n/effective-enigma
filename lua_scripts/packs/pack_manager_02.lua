local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall
_R("game/manager/TouchEffectManager",function(...) module(...,seeall("lib.Class"),_PS)
TOUCH_EFFECT_ARMATURE="common/dianjixiaoguoTX"
WINSIZE=CCDirector:sharedDirector():getWinSize()
_ins=nil
_B(_M,"ins",951)
function ctor(a,...)
a._clickEventControllerLayer=CCLayer:create()
g.layerManager.touchEffectLayer:addChild(a._clickEventControllerLayer,999)
local b=false
local function c(c,d,e)
if c=="began"then
b=true
if d<50 and e<50 then
_isConsoleStart=true
else
_isConsoleStart=false
end
g.assetManager:loadRes(TOUCH_EFFECT_ARMATURE)
local f=CCArmature:create("dianjixiaoguoTX")
f:setScale(1)
local h=f:getAnimation()
h:play("dianjixiaoguoTX",-1,-1,0)
a._clickEventControllerLayer:addChild(f)
f:setPosition(ccp(d,e))
h:setMovementEventCallFunc(
function(a,c)
if tonumber(c)==1 then
f:setVisible(false)
f:removeFromParentAndCleanup(true)
b=false
end
end
)
return true
elseif c=="moved"then
elseif c=="ended"then
local i=g.config.designSize
if _isConsoleStart==true and g.isControl then
if d<100 and e>(i.height-100)then
g.moduleManager.open(g.panelNameConst.advConsolePanel)
elseif d>(i.width-100)and e<100 then
restartGame()
end
end
end
end
a._clickEventControllerLayer:setTouchEnabled(true)
a._clickEventControllerLayer:setContentSize(g.config.designSize)
local d=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.TOUCHEFFECTLAYER)
a._clickEventControllerLayer:registerScriptTouchHandler(c,false,d,false)
a._clickEventControllerLayer:setTouchMode(kCCTouchesOneByOne)
a._clickEventControllerLayer:setTouchPriority(d)
end end)
_R("game/manager/TouchPriorityManager",function(...) module(...,seeall("lib.Class"),_PS)
STAGE="STAGE"
SCENELAYER="SCENELAYER"
PANELLAYER="PANELLAYER"
COINBARLAYER="COINBARLAYER"
ALERTLAYER="ALERTLAYER"
TIPSLAYER="TIPSLAYER"
GUIDELAYER="GUIDELAYER"
VIPVISITANTLAYER="VIPVISITANTLAYER"
LOADINGLAYER="LOADINGLAYER"
ADSLAYER="ADSLAYER"
ENVELOPERAINLAYER="ENVELOPERAINLAYER"
TOUCHEFFECTLAYER="TOUCHEFFECTLAYER"
function new(a)
if _ins~=nil then Logger.showFatal("TouchPriorityManager 是一个单例，不能手动初始化")end
return super.new(a)
end
function getPriorityByType(a,b)
local c={}
c[STAGE]=-1
c[SCENELAYER]=-2
c[COINBARLAYER]=-25
c[PANELLAYER]=-27
c[ALERTLAYER]=-108
c[TIPSLAYER]=-112
c[GUIDELAYER]=-116
c[VIPVISITANTLAYER]=-119
c[LOADINGLAYER]=-120
c[ADSLAYER]=-121
c[ENVELOPERAINLAYER]=-122
c[TOUCHEFFECTLAYER]=-123
return c[b]
end
_ins=nil
_B(_M,"ins",951) end)
_R("game/manager/UserHeadManager",function(...) module(...,seeall("lib.Class"),_PS)
serverKey=30009
signKey="9c98948d313ccdAE962e@#@_Sec"
normalHead_W=120
normalHead_H=120
_ins=nil
_B(_M,"ins",951)
function ctor(a)a.userHeadMap={}end
function setHeadMapByKey(a,b,c)
a.indexTab=a.indexTab or{}
local d=#a.indexTab
if d==500 then
local e=a.indexTab[1]
table.remove(a.indexTab,1)
table.insert(a.indexTab,b)
a.userHeadMap[e]=nil
a.userHeadMap[b]=c
else
table.insert(a.indexTab,b)
a.userHeadMap[b]=c
end
end
function getHeadMapByKay(a,b)local c=a.userHeadMap[b]return c end
function up(a,b,c)
local d={}
d.action="up"
d.pid=g.pid
d.server_key=serverKey
d.time=g.timeManager:getServerTime()
d.img=b
local e=string.format("action=upgn=%simg=%sos=%spid=%spl=%sserver_key=%stime=%s%s",g.platformConfig.gn,b,g.platformConfig.os,g.pid,g.platformConfig.pl,serverKey,g.timeManager:getServerTime(),signKey)
d.sign=CCCrypto:md5(e,string.len(e),false)
d.pl=g.platformConfig.pl
d.os=g.platformConfig.os
d.gn=g.platformConfig.gn
local f=function(b)a:onUp(b,c,d)end
local h=function(b,c,d)a:failed(b,c,d)end
g.http:post("http://mapisg2.staging.zuiyouxi.com/phone/icon",d,f,h)
end
function failed(a,b,c,d)
if b==413 then
Logger.showFatal("-----》》》上传图片失败,图片过大"..b)
elseif b==404 then
Logger.showFatal("-----》》》页面错误，网页不存在"..b)
else
Logger.showFatal("-----》》》页面错误"..b)
end
end
function onUp(a,b,c,d)
if b=="OK"then
local e=function()
sendNotification(g.noteConst.USER_HEAD_CHANGE)
end
a:get(d.pid,d.server_key,normalHead_W,normalHead_H,e,g.mainData.userdata.utid)
if c then c()end
end
end
function get(a,b,c,d,e,f,h)
local i={}
i.pid=b
i.action="get"
i.time=g.timeManager:getServerTime()
i.width=d
i.height=e
i.server_key=c
local j=string.format("action=getgn=%sheight=%sos=%spid=%spl=%sserver_key=%stime=%swidth=%s%s",g.platformConfig.gn,e,g.platformConfig.os,b,g.platformConfig.pl,c,g.timeManager:getServerTime(),d,signKey)
i.sign=CCCrypto:md5(j,string.len(j),false)
i.pl=g.platformConfig.pl
i.os=g.platformConfig.os
i.gn=g.platformConfig.gn
local k=function(b)a:onGet(b,f,i,h)end
local l=function(c,d,e)
if c==404 then
Logger.showFatal("-----》》》页面错误"..c.."pid:"..b)
end
local g=string.format("%s%s",i.pid,i.server_key)
a:setHeadMapByKey(g,"FAIL")
if f then f()end
end
g.http:get("http://mapisg2.staging.zuiyouxi.com/phone/icon",i,k,l)
end
function onGet(a,b,c,d,e)
local f=string.format("%s%s",d.pid,d.server_key)
a:setHeadMapByKey(f,b)
if c then c(b)end
end
function getUserHead(a,b,c,d,e,f,g,h,i)
if true then return a:failedGet(f,d,e,h,i)end
c=c or serverKey
local j=string.format("%s%s",b,c)
local k=a:getHeadMapByKay(j)
if k then
if type(k)=="string"and k~="FAIL"then
return a:newImageBydata(j,k,d,e,h)
end
else
local l=function(b)
a:sendUserImage(f,d,e,j,b,g,h)
end
a:get(b,c,normalHead_W,normalHead_H,l,f)
end
return a:failedGet(f,d,e,h,i)
end
function failedGet(a,b,c,d,e,f)
f=(f and f~=0)and f or 1
a.record=g.databaseManager.fashionReader:getRowById(f)
e=g.databaseManager.heroReader:getRowById(b).init_quality
local h=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b)
local _hrow=g.databaseManager.heroReader:getRowById(b)
local i=(a.record and a.record["head_pic"] and a.record["head_pic"][h]) or (_hrow and _hrow.head_pic) or "100001"
local j=string.format("%s%s.png",g.resPathConst.Icon,i)
local k=CCSprite:create(j) or CCSprite:create()
k:addChild(a:getBgByQuality(e),-1)
k:setScale(c/normalHead_W)
return k
end
function getBgByQuality(a,b)
local c=b or 1
local d=g.util:getColorBgPathByQuality(c)
local e=ImageView:create()
e:setAnchorPoint(CCPoint(0,0))
e:loadTexture(d)
e:setScale(1.2)
e:setPosition(ccp(0,0))
return e
end
function sendUserImage(a,b,c,d,e,f,g,h)
local i=nil
if type(f)~="string"or f=="FAIL"then
else
i=a:newImageBydata(e,f,c,d,h)
end
if g and i then sendNotification(g,i)end
end
function newImageBydata(a,b,c,d,e,f)
local h=CCImage:new()
h:initWithImageData(c,string.len(c))
local i=CCTextureCache:sharedTextureCache():addUIImage(h,b)
local j=CCSprite:createWithTexture(i)
CCTextureCache:sharedTextureCache():removeTextureForKey(b)
local k=a:getMask(isMainHead)
local l=g.maskUtil:getMaskSpriteBySp_ZERO(j,k)
l:addChild(a:getBgByQuality(f),-1)
return l
end
function getMask(a,b)
local c="mask_itemMask"
local d=string.format("%s%s.png",g.resPathConst.Mask,c)
local e=CCSprite:create(d)
return e
end end)
