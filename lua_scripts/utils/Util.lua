module(...,package.seeall)
if(not IS_SERVER)then require("game.battle.fight.shaders").loadCustomShader()end
function octal2Decimal(a,b)
local c=tostring(b)
local d=string.byte('0',1)
local e=0
for f=1,c:len()do
local g=c:byte(f)
local h=g-d
if h>9 or h<0 then
Logger.showFatal("invalid octal data:%s",c)
return 0
end
e=e*8+h
end
return e
end
function px2pt(a,b)
return b*(72/GameUtil:getDPI())
end
function pt2px(a,b)
return b/(72/GameUtil:getDPI())
end
function px2dp(a,b)
return b*(160/GameUtil:getDPI())
end
function dp2px(a,b)
return b/(160/GameUtil:getDPI())
end
function digestFile(a,b,c,d)
local e=CCCrypto:createDigest(c)
if e==nil then
return""
end
local f=io.open(b,'rb')
if f==nil then
return""
end
while true do
local g=f:read(10240)
if g==nil then
break
end
e:addBytes(g,g:len())
end
f:close()
return e:getDigest(d)
end
function addLabelStroke(a,b,c)
local d=tolua.cast(a:getVirtualRenderer(),"CCLabelTTF")
local e=b or ccc3(0,0,0)
local f=c or 1
d:enableStroke(e,f,true)
end
function addLabelStrokeHex(a,b,c)
local d=tolua.cast(a:getVirtualRenderer(),"CCLabelTTF")
local e,f,g=tonumber(string.sub(b,1,2),16),tonumber(string.sub(b,3,4),16),tonumber(string.sub(b,5,6),16)
local h=ccc3(e,f,g)
local i=c or 1
d:enableStroke(h,i,true)
end
function getColorByString(a)
local b,c,d=tonumber(string.sub(a,1,2),16),tonumber(string.sub(a,3,4),16),tonumber(string.sub(a,5,6),16)
return ccc3(b,c,d)
end
function addLabelShadow(a,b,c,d)
local e=tolua.cast(a:getVirtualRenderer(),"CCLabelTTF")
local f=b or CCSize(2,-2)
local g=c or 0
local h=d or 0
e:enableShadow(f,g,h,true)
end
function dirname(a,b)
local c=b:reverse():find('/')
if c~=nil then
return b:sub(0,b:len()-c+1)
else
return b
end
end
function removeDir(a,b)
if not GameUtil:isDir(b)then
GameUtil:unlink(b)
else
local c=GameUtil:readdir(b)
for d=0,c:count()-1 do
a:removeDir(b..'/'..tolua.cast(c:objectAtIndex(d),"CCString"):getCString())
end
GameUtil:rmdir(b)
end
end
if g_produce then
function removeDir(a,b)
end
end
function copyDir(a,b,c,d)
if not GameUtil:isDir(b)then
if d then
local e=GameUtil:rename(b,c)
if e~=0 then
Logger.showWarning("rename file:%s to %s failed",b,c)
end
return e==0
else
local f=io.open(b,"rb")
local g=f and io.open(c,"wb")or nil
if f==nil or g==nil then
if f then f:close()end
if g then g:close()end
Logger.showWarning("open file:[%s, %s] failed",b,c)
return false
end
while true do
local h=f:read(10240)
if h==nil then
break
end
g:write(h)
end
f:close()
g:close()
return true
end
else
if 0~=GameUtil:access(c,GameUtil.EFOk)then
local i=GameUtil:mkdir(c,a:octal2Decimal("0700"))
if i~=0 then
Logger.showWarning("mkdir:%s failed",c)
return false
end
Logger.showTrace("create dir:%s ok",c)
end
local j=GameUtil:readdir(b)
for k=0,j:count()-1 do
local l=tolua.cast(j:objectAtIndex(k),"CCString"):getCString()
local m=c..'/'..l
local n=b..'/'..l
local o=a:copyDir(n,m,d)
if not o then
return o
end
end
return true
end
end
function mergeTable(a,b,c)
if next(b)==nil then
return c
end
if next(c)==nil then
return b
end
local d={}
for e,f in ipairs(b)do
table.insert(d,f)
end
for g,h in ipairs(c)do
table.insert(d,h)
end
return d
end
function listFiles(a,b)
local c={}
if not GameUtil:isDir(b)then
c[#c+1]=b
else
local d=GameUtil:readdir(b)
d=a:ccStringArrayToLua(d)
for e=1,#d do
local f=a:listFiles(b..'/'..d[e])
c=a:mergeTable(c,f)
end
end
return c
end
function isEmpty(a,b)
if b==nil or b==""or b==0 or b==false then
return true
end
if type(b)=="table"then
for c,d in pairs(b)do
return false
end
return true
end
return false
end
function ccStringArrayToLua(a,b)
local c={}
for d=0,b:count()-1 do
c[d+1]=tolua.cast(b:objectAtIndex(d),"CCString"):getCString()
end
return c
end
function tableToString(a,b,c)
if g.openTest and not c then
return""
end
local d={}
if type(b)=="userdata"then
b=tolua.getpeer(b)
end
if type(b)~="table"then
return tostring(b)
end
d[b]=0
local e=""
local f,h=string.rep(' ',2),0
local function i(a)
local b={}
for c,g in pairs(a)do
local j
if type(c)=="string"then
j=string.format("\"%s\"",c)
else
j=tostring(c)
end
if type(g)=="table"and not d[g]then
d[g]=0
h=h+2
e=e..string.format("%s[%s] => Table\n%s{\n",string.rep(f,h-1),j,string.rep(f,h))
i(g)
e=e..string.format("%s}\n",string.rep(f,h))
h=h-2
else
local k
if type(g)=="string"then
k=string.format("\"%s\"",g)
else
k=tostring(g)
end
e=e..string.format("%s[%s] => %s\n",string.rep(f,h+1),j,k)
end
end
end
e=e..(string.format("{\n"))
i(b)
e=e..(string.format("}\n"))
return e
end
function tableToStringType(a,b)
if g.openTest then
return""
end
local c={}
if type(b)=="userdata"then
b=tolua.getpeer(b)
end
if type(b)~="table"then
print(b)
return
end
c[b]=0
local d=""
local e,f=string.rep(' ',2),0
local function h(a)
local b={}
for g,i in pairs(a)do
local j=tostring(g)
local k
if type(i)=="table"and not c[i]then
c[i]=0
f=f+2
d=d..string.format("%s[%s %s] => Table\n%s{\n",string.rep(e,f-1),j,tolua.type(g),string.rep(e,f))
h(i)
d=d..string.format("%s}\n",string.rep(e,f))
f=f-2
else
k=tostring(i)
d=d..string.format("%s[%s %s] => %s [%s]\n",string.rep(e,f+1),j,tolua.type(g),k,tolua.type(i))
end
end
end
d=d..(string.format("Table\n{\n"))
h(b)
d=d..(string.format("}\n"))
return d
end
function string.split(a,b)
if a==nil or a==''or b==nil then
return nil
end
local c={}
for d in(a..b):gmatch("(.-)"..b)do
table.insert(c,d)
end
return c
end
function string.trim(a)
a=string.gsub(a,"^[ \t\n\r]+","")
return string.gsub(a,"[ \t\n\r]+$","")
end
local function dump_value_(a)
if type(a)=="string"then
a="\""..a.."\""
end
return tostring(a)
end
function dump(a,b,c)
if type(c)~="number"then c=30 end
if type(a)=="userdata"then
a=tolua.getpeer(a)
end
local d={}
local e={}
local f=string.split(debug.traceback("",2),"\n")
if IS_SERVER and not IS_CLIENTTEST then
log(2,"dump from: "..string.trim(f[3]))
else
print("dump from: "..string.trim(f[3]))
end
local function g(a,b,f,h,i)
b=b or"<var>"
local j=""
if type(i)=="number"then
j=string.rep(" ",i-string.len(dump_value_(b)))
end
if type(a)~="table"then
e[#e+1]=string.format("%s%s%s = %s",f,dump_value_(b),j,dump_value_(a))
elseif d[tostring(a)]then
e[#e+1]=string.format("%s%s%s = *REF*"..tostring(a),f,dump_value_(b),j)
else
d[tostring(a)]=true
if h>c then
e[#e+1]=string.format("%s%s = *MAX NESTING*",f,dump_value_(b))
else
e[#e+1]=string.format("%s%s = {",f,dump_value_(b))
local k=f.."    "
local l={}
local m=0
local n={}
for o,p in pairs(a)do
l[#l+1]=o
local q=dump_value_(o)
local r=string.len(q)
if r>m then m=r end
n[o]=p
end
table.sort(l,function(a,b)
if type(a)=="number"and type(b)=="number"then
return a<b
else
return tostring(a)<tostring(b)
end
end)
for s,t in ipairs(l)do
g(n[t],t,k,h+1,m)
end
e[#e+1]=string.format("%s}",f)
end
end
end
g(a,b,"- ",1)
for h,i in ipairs(e)do
if IS_SERVER and not IS_CLIENTTEST then
log(2,tostring(i))
else
print(i)
end
end
end
function myToString(a,b)
local c={}
if type(b)=="userdata"then
b=tolua.getpeer(b)
end
if type(b)~="table"then
return tostring(b)
end
c[b]=0
local d=""
local e,f=string.rep(' ',2),0
local function g(a)
local b={}
for h,i in pairs(a)do
local j=tostring(h)
if type(i)=="table"and not c[i]then
c[i]=0
f=f+2
d=d..string.format("%s[%s] => Table\n%s{\n",string.rep(e,f-1),j,string.rep(e,f))
g(i)
d=d..string.format("%s}\n",string.rep(e,f))
f=f-2
else
if type(i)~="string"then i=tostring(i)end
d=d..string.format("%s[%s] => %s\n",string.rep(e,f+1),j,i)
end
end
end
d=d..(string.format("{\n"))
g(b)
d=d..(string.format("}\n"))
return d
end
function splitBy(a,b,c)
local d={}
for e in string.gmatch(b,c)do
d[#d+1]=e
end
return d
end
function compareVersion(a,b,c)
b=a:splitBy(b,"[^%.]+")
c=a:splitBy(c,"[^%.]+")
if#b~=#c then
Logger.showFatal("version1:%s, version2:%s not same type",b,c)
return nil
end
for d=1,#b do
if tonumber(b[d])>tonumber(c[d])then
return true
end
end
return false
end
function saveVersion(a,b)
local c=g.writablePath
local d={
"Resources","/scripts","/app/"
}
for e=1,#d do
c=c..d[e]
if not GameUtil:isDir(c)then
if not GameUtil:mkdir(c,a:octal2Decimal("0700"))then
Logger.showWarning("mkdir:%s failed",c)
return
end
end
end
c=c..'version.lua'
local f=io.open(c,'w+')
f:write(string.format('gVersion="%s"',b))
f:close()
end
function schedule(a,b,c,d)
local e=CCDelayTime:create(d or 0)
local f=CCCallFunc:create(c)
local g=CCSequence:createWithTwoActions(e,f)
local h=CCRepeatForever:create(g)
b:runAction(h)
return h
end
function performWithDelay(a,b,c,d)
local e=CCDelayTime:create(d)
local f=CCCallFunc:create(c)
local g=CCSequence:createWithTwoActions(e,f)
b:runAction(g)
return g
end
function capitalize(a,b)
return string.upper(string.sub(b,1,1))..string.sub(b,2)
end
function getArmatureResPath(a,b)
return"ArmatureRes/"..b
end
function getResourceImagePath(a,b)
if not b then
return"images/"
end
return"images/"..b
end
function getNodeFromParentInSceneReader(a,b,c)
local d=nil
b=tolua.cast(b,"CCNode");
for e=0,b:getChildrenCount()-1 do
local f=tolua.cast(b:getChildren():objectAtIndex(e),"CCNode");
local g=f:getComponent(c)
if nil~=g then
d=g
return d;
end
if f:getChildrenCount()~=nil and f:getChildrenCount()>0 then
local h=a:getNodeFromParentInSceneReader(f,c);
if h then
return h;
end
end
end
return d;
end
function isTouchNode(a,b,c,d,e)
local f=nil;
local g=ccp(d,e);
for h=0,b:getChildrenCount()-1 do
local i=tolua.cast(b:getChildren():objectAtIndex(h),"CCNode");
if i~=nil then
local j=tolua.cast(i:getComponent(c),"CCComponent");
if j~=nil then
j=tolua.cast(j,"CCComRender");
local k=tolua.cast(j:getNode(),"CCNode");
local l=k:convertToNodeSpace(g);
local m=CCRectMake(0,0,k:getContentSize().width,k:getContentSize().height);
if m:containsPoint(l)then
f=i;
end
end
end
end
return f;
end
function copyObject(a,b,c)
for d,e in pairs(c)do
b[d]=e
end
end
function split(a,b,c)
local d=1
local e=1
local f={}
while true do
local g=string.find(b,c,d)
if not g then
f[e]=string.sub(b,d,string.len(b))
break
end
f[e]=string.sub(b,d,g-1)
d=g+string.len(c)
e=e+1
end
return f
end
function getVirtualRenderer(a,b)
if not b then return nil end
if b.getVirtualRenderer then
return b:getVirtualRenderer()or b
end
return b
end
function isCheckWidgetSupportScale(a,b)
if a._checkSubTab then return a._checkSubTab[b]end
local c={};
c["ImageView"]=true;
c["LoadingBar"]=true;
c["Button"]=true;
c["Slider"]=true;
a._checkSubTab=c;
return a._checkSubTab[b]
end
function isCheckLayoutChind(a,b)
if a._checkTab then return a._checkTab[b]end
local c={};
c["Layout"]=true;
c["PageView"]=true;
c["ScrollView"]=true;
c["ListView"]=true;
a._checkTab=c;
return a._checkTab[b]
end
function grayShaderWithNode(a,b,c,d)
if not b or(tolua and tolua.isnull and tolua.isnull(b))then return end
local e=_G.type
local f=e(b)
if f~="userdata"and f~="table"then return end
local g=require("game.battle.fight.shaders");
local h=nil
if 0==c then
h=g.DZJ_ShaderNormal_frag
elseif 1==c then
h=d and g.DZJ_lightShader_frag or g.DZJ_GrayShader_frag
end
if not h then return end
local i,j=pcall(function()return b.setShaderWithVertexShaderByteArray end)
if i and e(j)=="function"then
j(b,g.DZJ_Shader_vert,h)
elseif e(_G.__applyAxmolCompatShader)=="function"then
_G.__applyAxmolCompatShader(b,g.DZJ_Shader_vert,h)
end
end
function shader(a,b,c,d,e)
if nil==b or(tolua and tolua.isnull and tolua.isnull(b))then return end
local f=_G.type
local g=f(b)
if g~="userdata"and g~="table"then return end
if d and b.getChildren then
local h=b:getChildren();
if h then
if f(h)=="table"and f(h.objectAtIndex)~="function"then
for i=1,#h do
local j=h[i]
if j~=nil then
a:shader(j,c,d,e)
end
end
else
local k=tolua.cast(h,"CCArray")
local l=(k and f(k.count)=="function"and k:count())
or(b.getChildrenCount and b:getChildrenCount())or 0
for m=0,l-1 do
local n=k and k.objectAtIndex and k:objectAtIndex(m)or nil
if n~=nil then
local o=tolua.cast(n,"Widget")or n
local p=o.getDescription and o:getDescription()or nil
if f(p)=="string"and p~=""and string.sub(p,1,1)~="<"then
o=tolua.cast(o,p)or o
end
a:shader(o,c,d,e)
end
end
end
end
end
local q=b;
if(b.getDescription)then
q=a:getVirtualRenderer(b);
end
a:grayShaderWithNode(q,c,e);
end
function getChildrenForClassNameFromParent(a,b,c)
local d={}
local e=c:getChildrenCount();
if e then
local f=tolua.cast(c:getChildren(),"CCArray");
for g=0,e-1 do
local h=f:objectAtIndex(g);
local i=tolua.type(h);
if i==b then
h=tolua.cast(h,tolua.type(h));
table.insert(d,h);
end
end
end
return d;
end
function resetSortData(a,b)
if not a then return end
local c=a
local d={}
local e=b%(#c)
if e>0 then
for f=1,#c do
if(e+f)>#c then
d[f]=c[f+e-#c]
else
d[f]=c[e+f]
end
end
elseif e<0 then
for g=1,#c do
if(e+g)<=0 then
d[g]=c[g+e+#c]
else
d[g]=c[e+g]
end
end
else
return a
end
return d
end
function tableTopExchangeButton(a,b)
local c=b%(#a)
if"table"~=type(a)or not next(a)then return{}end
if 0<c then
for d=1,c do
local e=table.remove(a,1);
table.insert(a,e);
end
elseif 0>c then
for f=c,-1 do
local g=table.remove(a,#a);
table.insert(a,1,g);
end
else
end
return a
end
function getYByX(a,b)
for c,d in ipairs(a)do
if b<=d[1]then
return d
end
end
return nil
end
function getCostByTimes(a,b)
for c,d in ipairs(a)do
if b<d[1]then
return d[2]
end
end
return nil
end
function getCostByTimes2(a,b)
if b<#a then
return a[b+1]
else
return a[#a]
end
end
function cloneSpriteToTexture(a,b)
local c=b:getSize()
local d=CCRenderTexture:create(c.width,c.height);
d:begin()
b:visit()
d:endToLua()
if ax and ax.Director and ax.Director:getInstance():getRenderer()then ax.Director:getInstance():getRenderer():render()end
local e=CCSprite:createWithTexture(d:getSprite():getTexture())
e:setFlipY(true)
return e
end
function adapterNodePosition(a,b,c)
local d=g.config.designSize
local e=CCSize(g.config.fixSize.width,g.config.fixSize.height)
if c then
b:setPositionY(b:getPositionY()+(d.height-e.height)/2)
else
b:setPositionY(b:getPositionY()-(d.height-e.height)/2)
end
end
function adapterPosition(a,b,c)
local d=g.config.designSize
local e=CCSize(g.config.fixSize.width,g.config.fixSize.height)
local f=nil
if c then
f=ccp(b.x,(b.y+(d.height-e.height)/2))
else
f=ccp(b.x,(b.y-(d.height-e.height)/2))
end
return f
end
function adapterNodePosition2(a,b,c)
if g.layerManager.selfAdaptation_scaleX==1 then return end
a.safeAreaNum=50
if a.df==nil and g.isSDK then
a.df=g.SDKUtil:getDeviceFeature()
if a.df then
a.safeAreaNum=a.df.leftDangerWidth
if a.df.rightDangerWidth>a.df.leftDangerWidth then
a.safeAreaNum=a.df.rightDangerWidth
end
end
end
if c then
b:setPositionX(b:getPositionX()-g.layerManager.stage_layer_posX+a.safeAreaNum)
else
b:setPositionX(b:getPositionX()+g.layerManager.stage_layer_posX-a.safeAreaNum)
end
end
function setLabelWidth(a,b,c)
local d=b:getSize().width;
local e=b:getSize().height;
local f=math.ceil(d/c);
print("autoLine:",d,e,f)
e=f*(e+1);
d=c;
b:ignoreContentAdaptWithSize(false)
b:setSize(CCSizeMake(d,e));
end
function createScale9Sprite(a,b,c,d,e,f,g,h)
local i=g or 1
local j=h or 1
local k=CCSprite:create(b)
local l=k:getContentSize()
local m=CCRectMake(0,0,l.width,l.height)
local n=CCRectMake(c,d,e,f)
local o=CCSizeMake(l.width*i,l.height*j)
local p=CCScale9Sprite:create(b,m,n)
p:setContentSize(o);
return p
end
function splitCCC3(a,b)
local c={}
local d=1;
local e={"c","g","b"}
for f in string.gmatch(b,"%x%x")do
if d>3 then break;end
local g=string.format("%d","0x"..f);
local h=e[d];
c[h]=g
d=d+1;
end
return ccc3(c.c,c.g,c.b)
end
function screenShot(a,b,c,d)
local e=CCRenderTexture:create(c,d);
e:begin();
b:visit();
e:endToLua();
if ax and ax.Director and ax.Director:getInstance():getRenderer()then ax.Director:getInstance():getRenderer():render()end
local f=CCSprite:createWithTexture(e:getSprite():getTexture())
f:setFlipY(true)
return f
end
function screenShotAndSave(a)
local b=CCDirector:sharedDirector():getRunningScene()
local c=CCDirector:sharedDirector():getRunningScene():getContentSize()
sendNotification(g.noteConst.TOP_VIEW_VISIBLE)
local d=CCRenderTexture:create(c.width,c.height);
d:begin();
b:visit();
d:endToLua();
if d.saveToFile then
d:saveToFile("PictureScreenshots.png",true)
end
end
function getDelayTimeFromNowToTime(a,b)
local c=os.date("*t",os.time())
local d=clone(c)
d.hour,d.min,d.sec=string.match(b,"(%d+):(%d+):(%d+)")
local e=os.time(c)
local f=os.time(d)
local g=os.difftime(f,e);
g=g>=0 and g or 86400+g
return g
end
function saveFileToDir(a,b,c,d)
if not GameUtil:isDir(c)then
if 0~=GameUtil:mkdir(c,g.util:octal2Decimal("0700"))then
Logger.showWarning("create dir:%s failed",c)
return
end
end
local e=io.open(c..b,"wb")
if(e)then
e:write(d)
e:close()
else
Logger.showWarning("存储失败  %s",b)
return
end
end
function mergeRewards(a,b)
local c={}
local d=function(a)
for b,d in ipairs(c)do
if d[1]==a[1]then
d[3]=d[3]+a[3]
return
end
end
table.insert(c,clone(a,true))
end
for e,f in ipairs(b)do
local h=g.databaseManager.priceIconReader:getRowById(f[1])
if h and h["merge"]==1 then
d(f)
else
table.insert(c,clone(f,true))
end
end
return c
end
local _DROP_SPECS={
{"item","ITEM","id_map","item",false},
{"hero_skin","SKIN","id_map",nil,true},
{"dress_hero","HERO_DRESS","id_map",nil,false},
{"avatar","ITWM_HEAD_FRAME","id_map",nil,false},
{"dress","FASHION","id_map",nil,false},
{"hero","HERO","hero","heros",false},
{"treasure_fragment","ITEM","id_map","treasure_fragment",false},
{"copper","COPPER","scalar","money",false},
{"gold","GOLD","scalar","money",false},
{"energy","ENERGY","scalar","money",false},
{"master_exp","EXP","scalar",nil,false},
{"prestige","PRESTIGE","scalar","money",false},
{"destiny_star","DESTINY_STAR","scalar","money",false},
{"execution","EXECUTION","scalar",nil,false},
{"arena_coin","ARENA_COIN","scalar",nil,false},
{"tower_coin","TOWER_COIN","scalar",nil,false},
{"hero_soul","HERO_SOUL","scalar",nil,false},
{"awake_arm_coin","AWAKEARM_COIN","scalar",nil,false},
{"rebel_coin","REBEL_COIN","scalar",nil,false},
{"fame","FAME","scalar","money",false},
{"pet_coin","PET_COIN","scalar","money",false},
{"world_team_coin","TEAM_COIN","scalar","money",false},
{"world_person_score","CROSS_COIN","scalar","money",false},
{"lordwar_coin","LORDWAR_COIN","scalar","money",false},
{"godarm_coin","GODARM_COIN","scalar","money",false},
{"godanimal_coin","GODANIMAL_COIN","scalar","money",false},
{"star_soul","STAR_SOUL_COIN","scalar","money",false},
{"hero_legend_coin","HERO_LEGEND_COIN","scalar","money",false},
{"darkgold_coin","DARK_GOLD_COIN","scalar","money",false},
{"devil_coin","DEVIL_COIN","scalar",nil,false},
{"soaring_coin","SOARING_COIN","scalar",nil,false},
{"cross_guild_coin","CROSS_GUILD_COIN","scalar","money",false},
{"hero_title","HERO_TITLE","id_map",nil,false},
{"babel_tower","BABEL_TOWER_ITEM","id_map",nil,false},
{"voucher_coin","VOUCHER_COIN","zero_map",nil,false},
{"time_machine_voucher_coin","TIME_MACHINE_VOUCHER_COIN","zero_map",nil,false},
{"tm_treasure_shop_coin","TIME_MACHINE_TREASURE_COIN","zero_map",nil,false},
{"iron_gold_coin","IRON_GOLD_COIN","zero_map",nil,true},
}
function _parseDropsCore(a,b,c)
local d=g.priceTypeConst
local e=(c=="split")
local f
local h
if e then
f={
item={},
money={},
heros={},
treasure_fragment={},
}
else
h={}
end
for i=1,#_DROP_SPECS do
local j=_DROP_SPECS[i]
local k=j[4]
local l=j[5]
if(not e or k~=nil)and not(c=="zhenz"and l)then
local m=b[j[1]]
if m then
local n=e and f[k]or h
local o=d[j[2]]
local p=j[3]
if p=="scalar"then
table.insert(n,{o,0,tonumber(m)})
elseif p=="id_map"then
for q,r in pairs(m)do
table.insert(n,{o,tonumber(q),tonumber(r)})
end
elseif p=="zero_map"then
for s,t in pairs(m)do
table.insert(n,{o,0,tonumber(t)})
end
elseif p=="hero"then
for u,v in pairs(m)do
if c=="table"then
return{type=o,id=tonumber(u),num=tonumber(v)}
end
table.insert(n,{o,tonumber(u),tonumber(v)})
end
end
end
end
end
if e then
return f.item,f.money,f.heros,f.treasure_fragment
end
return h
end
function parseDrops(a,b)
return a:_parseDropsCore(b,"split")
end
function parseDropsToTable(a,b)
return a:_parseDropsCore(b,"table")
end
function parseDropsToTable_ZhenZ(a,b)
return a:_parseDropsCore(b,"zhenz")
end
function dealNumToWanStr(a)
if a==nil then return nil end
local b=a
local c=100000
if tonumber(a)>=c then
b=string.format(lang("shop_item_ui_wan"),math.floor(a/10000))
end
return b
end
function dealNumToQianStr(a)
if a==nil then return nil end
local b=a
if a>=10000 then
b=string.format(lang("shop_item_ui_wan"),math.floor(a/10000))
elseif a>=1000 then
b=string.format(lang("translate_2708"),math.floor(a/1000))
end
return b
end
function convertNumToShortStr(a)
if not a then return""end
a=tonumber(a)or 0
local b
if a>=100000000 then
b=string.format(lang("translate_804"),math.floor(a/100000000))
elseif a>=100000 then
b=string.format(lang("arenaCs_4"),math.floor(a/10000))
else
b=tostring(a)
end
return b
end
function convertNumToShortStr_2(a)
if not a then return""end
a=tonumber(a)or 0
local b
if a>=100000000 then
b=string.format(lang("translate_2887"),math.floor(a/1000000)/100)
elseif a>=100000 then
b=string.format(lang("arenaCs_4"),math.floor(a/10000))
else
b=tostring(a)
end
return b
end
function getChineseByNum(a,b)
local c={lang("number_1"),lang("number_2"),lang("number_3"),lang("number_4"),lang("number_5"),
lang("number_6"),lang("number_7"),lang("number_8"),lang("number_9"),lang("translate_1230"),lang("translate_1337"),lang("translate_1338"),lang("translate_1339"),lang("translate_1340"),lang("translate_1341"),lang("translate_1342"),lang("translate_1343"),lang("translate_1344"),lang("translate_1345"),lang("translate_1346")}
return c[b]
end
function checkBagsFullByRewards(a,b)
if b==nil then Logger.showFatal("-Util--checkBagsFullByRewards()--》》》reward不能为空 ")return false end
for c,d in pairs(b)do
if g.priceTypeConst.ITEM==d[1]then
if g.mainData.bagData:checkBagIsFullByTid(d[2])then
return true
end
elseif g.priceTypeConst.HERO==d[1]then
if g.mainData.herosData:isNumMax()then
g.alertSuspend:showAlert(lang("zyl_24"))
return true
end
end
end
return false
end
function createCareerImg(a,b)
local c="gameImage/fightImage/careerInfoIcon"
if(not CCTextureCache:sharedTextureCache():textureForKey(table.concat({c,".pvr.ccz"})))then
CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(table.concat({c,".plist"}))
end
local d=CCSprite:createWithSpriteFrameName("careerbg.png")
local e=CCSprite:createWithSpriteFrameName(string.format("career%d.png",b))
local f=d:getContentSize()
e:setPosition(f.width*0.5,f.height*0.5)
d:addChild(e)
return d
end
function createBigCareerImg(a,b)
local c=CCSprite:create(string.format("gameImage/career/career_%d.png",b))
return c
end
function armaturesPlayBackCall(a,b,c)
local d=#b
for e,f in ipairs(b)do
local g=f:getAnimation()
g:setMovementLoopByName(f.name,false)
g:play(f.name)
g:setMovementEventCallFunc(function(a,b,e)
if 1==b then
a:removeFromParentAndCleanup(true)
if d>1 then
d=d-1
else
c()
end
end
end)
end
end
function armatureNamesPlayBackCall(a,b,c,d)
local e=b:getAnimation()
e:setMovementEventCallFunc(function(a,b,f)
if 1==b then
e:pause()
table.remove(c,1)
if#c>=1 then
e:play(c[1][1])
if c[1][2]then
AudioEngine.playEffectByID(c[1][2])
end
else
d()
end
end
end)
e:play(c[1][1])
if c[1][2]then
AudioEngine.playEffectByID(c[1][2])
end
end
function getStringLength(a,b)
if b then
local c=#b
local d=0
for e=1,c do
local f=string.byte(b,e)
local g=1;
if f>0 and f<=127 then
g=1
elseif f>=192 and f<223 then
g=2
elseif f>=224 and f<239 then
g=3
elseif f>=240 and f<=247 then
g=4
end
local h=string.sub(b,e,e+g-1)
e=e+g-1
d=d+g
end
return d
end
end
function getRealStringLength(a,b)
if not b or type(b)~="string"or#b<=0 then
return nil
end
local c=0
local d=1
while true do
local e=string.byte(b,d)
local f=1
if e>239 then
f=4
elseif e>223 then
f=3
elseif e>128 then
f=2
else
f=1
end
d=d+f
c=c+1
if d>#b then
break
end
end
return c
end
function getColorBgPathByQuality(a,b)
local c=nil
local d=g.resPathConst.Frame.."frame_"
if b==g.itemQualityConst.ITEN_QUALITY_WHITE then
c=1
elseif b==g.itemQualityConst.ITEN_QUALITY_GREEN then
c=2
elseif b==g.itemQualityConst.ITEN_QUALITY_BLUE then
c=3
elseif b==g.itemQualityConst.ITEN_QUALITY_PURPLE then
c=4
elseif b==g.itemQualityConst.ITEN_QUALITY_ORANGE then
c=5
elseif b==g.itemQualityConst.ITEN_QUALITY_RED then
c=6
elseif b==g.itemQualityConst.ITEN_QUALITY_GOLD then
c=7
elseif b==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
c=8
elseif b==g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
c=9
elseif b==g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
c=10
elseif b==g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
c=11
elseif b==g.itemQualityConst.ITEN_QUALITY_GILD_GOLD then
c=12
elseif b==g.itemQualityConst.ITEN_QUALITY_IRON_GOLD then
c=13
end
return d..c..".png"
end
function eatMoney(a,b)
local c=#b
local d=b[1]
local e=2
local f=""
local g=nil
local h={}
g=function(c)
print(a:tableToString(c),"-------12-")
if not c then
print("eat:",f)
print("总和=",a:tableToString(h))
return
end
local i=function(a)
local b=0
if not a or#a==0 then return b end
for c,d in ipairs(a)do
b=b+d
end
return b
end
local j=0
local k=c["sub"]
for l,m in pairs(d)do
if i(c[m])>0 then
j=j+1
end
end
local n=k/j
for o,p in pairs(d)do
local q=i(c[p])
if q>0 then
local r=q-n
f=f..string.format("%s=> %s\n",p,r)
h[p]=(h[p]or 0)+r
h["sum"]=(h["sum"]or 0)+r
end
end
e=e+1
g(b[e])
end
g(b[e])
end
function upLoadLog(a,b)
print("上传数据")
local c=g.timeManager:getServerTime()
local d=table.concat({"id=",c,"_",(g.host or lang("translate_805")),"_",(g.pid or lang("translate_806")),"&content=",tostring(b)})
local e=LuaHttpRequest:newRequest()
e:setRequestType(CCHttpRequest.kHttpPost)
e:setUrl("192.168.52.4/saveLog.php")
e:setRequestData(d,string.len(d))
e:setResponseScriptFunc(function(a,b)
print(b:getResponseData())
end)
CCHttpClient:getInstance():send(e)
e:release()
if(file)then
file:close()
end
end
function getBagMapByType(a,b,c)
local d=g.mainData.bagData.bagItemsData[b]
if not d then
return
end
local e={}
local f=1
for h,i in pairs(d)do
e[f]=i
f=f+1
end
if c then
table.sort(e,c)
end
return e
end
function getQualityByHtid(a,b)
return g.databaseManager.heroReader:getRowById(b).init_quality
end
function isMeBySidAndPid(a,b,c)
local d=g and g.mainData and g.mainData.userdata
if not d or b==nil or c==nil or d.pid==nil or d.server_id==nil then return false end
local nb,ndp=tonumber(b),tonumber(d.pid)
local nc,nds=tonumber(c),tonumber(d.server_id)
if(nb~=nil and nb==0)or b==""then return false end
local pidOk=(b==d.pid)or(tostring(b)==tostring(d.pid))or(nb~=nil and ndp~=nil and nb==ndp)
local sidOk=(c==d.server_id)or(tostring(c)==tostring(d.server_id))or(nc~=nil and nds~=nil and nc==nds)
return pidOk and sidOk
end
function getRomeNumberByNumber(a,b)
local c={"Ⅰ","Ⅱ","Ⅲ","Ⅳ","Ⅴ","Ⅵ","Ⅶ","Ⅷ","Ⅸ","Ⅹ"}
return c[tonumber(b)]
end
function parseByteToBoolTb(a,b,c)
local d={}
for e=1,c do
if b%2==1 then
d[e]=true
else
d[e]=false
end
b=math.floor(b/2)
end
return d
end
function safeFloor(a,b)
return math.floor(b+0.0000001)
end
function getRankSection(a,b,c)
local d=b:getAllIds()
local e
for f,g in ipairs(d)do
if c<=b:getRowById(g).rank[2]then
e=g
break
end
end
return e
end
function modfiy_path(a,b,c)
local d={}
for e,f in ipairs(b)do
local g=string.sub(string.gsub(string.gsub(f,c,""),".lua",""),2)
d[g]=0
end
return d
end
function reload_scripts_dir(a,b,c)
if not g.isDebug or g.openTest then
return
end
local d=b..c
local e=a:modfiy_path(a:listFiles(d),b)
a:clearByPackageAndScripts(e)
end
function clearByPackageAndScripts(a,b)
local c=nil
c=function(a,b)
local d=string.find(b,"%.")
if d==nil and a then
a[b]=nil
else
return a and c(a[string.sub(b,0,d-1)],string.sub(b,d+1))
end
end
for d,e in pairs(b)do
package.loaded[d]=nil
c(_G,d)
end
end
function getTblLen(a,b)
if type(b)~="table"then
return
end
local c=0
for d,e in pairs(b)do
c=c+1
end
return c
end
function tableIsNil(a,b)
if type(b)=="table"then
return not next(b)
else
return true
end
end
function getPlatformNameByID(a,b)
if not a.platform then
a.platform={}
a.platform["9000"]=lang("translate_2340")
a.platform["9001"]=lang("translate_337")
a.platform["9002"]=lang("translate_2341")
a.platform["9003"]="360"
a.platform["9004"]="IOS"
a.platform["9005"]=lang("translate_2342")
end
local c=string.sub(tostring(b),1,4)
if a.platform[c]=="IOS"then
return string.format(".S%s",b%10000)
end
if a.platform[c]then
return string.format(".S%s(%s)",b%10000,a.platform[c])
end
return string.format(".S%s",b%10000)
end
function getServerNameById(a,b)
return string.format("s%s",b%10000)
end
function getPlatformNameByID_2(a,b,c)
if not a.platform then
a.platform={}
a.platform["9000"]=lang("translate_2340")
a.platform["9001"]=lang("translate_337")
a.platform["9002"]=lang("translate_2341")
a.platform["9003"]="360"
a.platform["9004"]="IOS"
a.platform["9005"]=lang("translate_2342")
end
local d=string.sub(tostring(b),1,4)
if a.platform[d]=="IOS"then
return string.format(".S%s(IOS)",b%10000),string.format("%sworld_champion/world_champion_ios.png",g.resPathConst.UiSource),string.format(".S%s",b%10000)
end
if a.platform[d]then
return string.format(lang("translate_2888"),b%10000),string.format("%sworld_champion/world_champion_android.png",g.resPathConst.UiSource),string.format(".S%s",b%10000)
end
return string.format(".S%s",b%10000),string.format("%sicon/public_icon_toumingtu.png",g.resPathConst.PublicSource),string.format(".S%s",b%10000)
end
function getNodeChildren(a,b,c)
if c==nil then
c=true
end
local d=1
local e={}
local f={}
local function h(a)
if a:getName()~=""and a:getName()~=nil then
if(g.isDebug)then
local b=a:getName()
if((tolua.type(a)=="ImageView"or tolua.type(a)=="ccui.ImageView"or tolua.type(a)=="axui.ImageView"))then
end
end
if(e[a:getName()])then
f[#f+1]=a:getName()
end
e[a:getName()]=a
elseif c==false then
e[d]=a
d=d+1
end
end
local function i(a)
local b=a:getChildrenCount()
if b<1 then
h(a)
else
for c=0,b-1 do
h(a)
local d=tolua.cast(a:getChildren():objectAtIndex(c),"Widget");
i(d)
end
end
end
local j=tolua.cast(b,"CCNode");
for k=0,j:getChildrenCount()-1 do
local l=j:getChildren():objectAtIndex(k)
local m=j:getChildren()[1]
local n=tolua.cast(j:getChildren():objectAtIndex(k),"Widget");
if n:getChildrenCount()<1 then
h(n)
else
i(n)
end
end
return e,f
end
