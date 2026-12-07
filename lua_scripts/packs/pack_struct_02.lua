local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/struct/fashionIcon/FashionIcon",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199)
function ctor(a,b,...)super.ctor(a,b,...)a:initlayout()end
function initlayout(a)a:addImage()a:addLabelName()end
function setData(a,b,c)
a.record=g.databaseManager.fashionReader:getRowById(b)
a._frame=g.util:getColorBgPathByQuality(a.record["quality"])
a.iconQuality:loadTexture(a._frame)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"][g.mainData.userdata.sex]))
a:setType(c)
end
function addImage(a)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a:setSize(CCSize(g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100))
a._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100
end
_B(_M,"addLabelName",6142)
function showName(a,b)
a.labelName:setVisible(b)
a.labelName:setText(a.record["name"])
if(b)then
g.util.addLabelStrokeHex(a.labelName,"000000",1)
a.labelName:setPositionY(0)
local c=a.labelName:getSize().height
a.icon:setPositionY(a.icon:getPositionY()+c)
a.iconQuality:setPositionY(a.iconQuality:getPositionY()+c)
a:setSize(CCSize(a:getSize().width,a:getSize().height+c))
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.record["quality"])))
end
end
function setLabelName(a,b)a.labelName:setText(b)end
_B(_M,"setOpacity",2154)
function setType(a,b)
if b then
a._iconSize=b
end
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
a.labelName:setPosition(ccp(a.icon:getSize().width/2,-20))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
end
function setBgVisible(a,b)a.iconQuality:setVisible(b)end
_B(_M,"getContentSize",266)
function getColor(a)
return ccc3(g.qualityColourConst.getColourByQualityId(a.record["quality"]))
end
_B(_M,"getIconQuality",84,"dispose",224) end)
_R("game/struct/fashionIcon/HeroDressIcon",function(...) module(...,seeall("game.struct.fashionIcon.FashionIcon"),_PS)_M=getfenv(1)
function initlayout(a)
a:addImage()
a:addLabelName()
a:addLabelNum()
end
function setData(a,b,c)
a.record=g.databaseManager.heroDressReader:getRowById(b)
a._frame=g.util:getColorBgPathByQuality(a.record["quality"])
if a.record.dress_type==4 then
a._frame=string.format("%sframe_98.png",g.resPathConst.Frame)
end
a.iconQuality:loadTexture(a._frame)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["head_pic"]))
a:setType(c)
end
function addLabelNum(a)
a.lblIconNum=Label:create()
a.lblIconNum:setFontSize(20)
a.lblIconNum:setColor(ccc3(0xff,0xff,0xff))
a.lblIconNum:setAnchorPoint(CCPoint(1,0))
a.lblIconNum:setTextHorizontalAlignment(1)
a.lblIconNum:setText(" ")
g.util.addLabelStroke(a.lblIconNum,ccc3(0,0,0))
a.lblIconNum:setPosition(ccp(a._iconSize-5,25))
a:addChild(a.lblIconNum)
end
function showNum(a,b,c)a.lblIconNum:setVisible(b)a.lblIconNum:setText(c)end end)
_R("game/struct/godAnimal/GodAnimalUnionInfo",function(...) module(...,seeall("lib.Class"),_PS)
HeroUtil=_RM"hero.HeroUtil"
record=nil
itemName=nil
union_list=nil
union_map=nil
bindFormation=nil
function init(a,b,c)
a.record=b
a.itemName=c
a.union_list={}
a.union_map={}
for d,e in ipairs(b["union_godanimal_id"])do
table.insert(a.union_list,a:creatUnionData(e))
end
end
function creatUnionData(a,b)
local c={}
c["record"]=g.databaseManager.godAnimalUnionReader:getRowById(b)
c["state"]=false
for d,e in ipairs(c["record"]["use_ids"])do
a.union_map[e]=true
end
return c
end
function initState(a,b,c)
a.bindFormation=b
local d=a.bindFormation
if c then
d=false
end
for e,f in ipairs(a.union_list)do
local g=HeroUtil:getGodAnimalUnionState(f["record"],d)
f["state"]=g
end
end
function updateUnionState(a)
local b={}
for c,d in ipairs(a.union_list)do
local e=d["state"]
d["state"]=HeroUtil:getGodAnimalUnionState(d["record"],a.bindFormation)
a:checkEnableUnion(e,d["state"],d,b)
end
return b
end
function checkEnableUnion(a,b,c,d,e)
if(b==false and(c==true))then
if(a.bindFormation)then
table.insert(e,{a.itemName,d["record"]["name"],a:getAttrDes(d["record"]["base_ids_per"])})
end
elseif(b==true and(c==false))then
if(a.bindFormation)then
table.insert(e,{a.itemName,d["record"]["name"],a:getAttrDes(d["record"]["base_ids_per"])})
end
end
end
function getAttrDes(a,b,c)
local d=""
for e,f in ipairs(b)do
local h=g.databaseManager.affixReader:getName(f[1])
local i=f[2]/100 .."%"
if(e>1)then
d=d..","
end
if c then
d=d..string.format("%s-%s",h,i)
else
d=d..string.format("%s+%s",h,i)
end
end
return d
end
function clearState(a)
a.bindFormation=nil
for _,f in ipairs(a.union_list or a.unionList or{})do
f["state"]=false
end
end end)
_R("game/struct/guide/GuideDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
nextId=nil
nextId2=nil
type=nil
name=nil
subFlag=nil
isLock2Next=nil
isLock=nil
isBlackBg=nil
saveId=nil
nextLeadId=nil
extraConditonFunc=nil
dialogId=nil
dialogAdaptType=nil
jump=nil
isOnceType=false
openSwitch=nil
stat=nil
isLockStat=nil
extraConditonFuncOnce=nil
isBreakOut=nil
isOnceBreakOut=nil
isShowCircle=nil end)
_R("game/struct/hero/ArmInfo",function(...) module(...,seeall("lib.Class"),_PS)
ItemFactory=_RS("item.ItemFactory"):ins()
ArmTypeArr=_RC"HeroConst".ArmTypeArr
ArmConst=_RC"ArmConst"
armingDetail=nil
position=nil
attrMap=nil
attrMap_suit=nil
attrMap_master=nil
attrMap_runeSuit=nil
calculateFlag=nil
calculateFlag_suit=nil
calculateFlag_runeSuit=nil
calculateFlag_master=nil
replaceFlagMap=nil
function init(a,b,c)
a.position=c
a:_parseArming(b)
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:setCalculateFlagRuneSuit()
a:setCalculateFlagMaster()
a.replaceFlagMap={}
end
_B(_M,"setCalculateFlag",799)
function setCalculateFlagSuit(a)
a.calculateFlag_suit=true
a.attrMap_suit=nil
a.attrAllMap_purpleGoldSuit=nil
end
function setCalculateFlagRuneSuit(a)a.calculateFlag_runeSuit=true a.attrMap_runeSuit=nil end
function setCalculateFlagMaster(a)
a.calculateFlag_master=true
a.attrMap_master=nil
if g.mainData and g.mainData.heroFormationData and g.mainData.heroFormationData.masterInfo then
g.mainData.heroFormationData.masterInfo:setCalculateFlagAllId()
end
end
function setAttrPetGiftAddAllCalculateFlag(a,b)
if(tonumber(b)==8)then
g.mainData.heroFormationData:setAttrPetGiftAddAllCalculateFlag()
end
end
function setAttrArmGiftAddAllCalculateFlag(a)
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
_B(_M,"getAttr",1838,"getAttrMap",718,"getGoldAttrAllMap",720,"getDarkGoldAttrAllMap",719)
function getPurpleGoldAttrAllMap(a)a:_calculateAttr()return a.purpleGold_attrAllMap end
function getPurpleGoldSuitAttrAllMap(a)a:_calculateAttr()return a.attrAllMap_purpleGoldSuit end
function getColorGoldAttrAllMap(a)a:_calculateAttr()return a.colorGold_attrAllMap end
function getTrayGoldAttrAllMap(a)a:_calculateAttr()return a.trayGold_attrAllMap end
function getGildGoldAttrAllMap(a)a:_calculateAttr()return a.gildGold_attrAllMap end
function getIronGoldAttrAllMap(a)a:_calculateAttr()return a.ironGold_attrAllMap end
function _parseArming(a,b)
a.armingDetail={}
local c=a.armingDetail
for d,e in pairs(b)do
if(e["item_id"])then
local f=(a.ItemFactory or ItemFactory):creatItem(e)
if f then
f["formationPos"]=a.position
c[tostring(d)]=f
end
end
end
end
function setReinforceMap(a,b)
local c={}
b=toarray(b)
for d,e in ipairs(ArmTypeArr)do
local f=tostring(e)
local g=a.armingDetail[f]
if(g)then
local h=b[tonumber(g["id"])]
if(h)then
local i=g:setReinforceLevel(h["level"])
if(i)then
table.insert(c,i)
end
end
end
end
return c
end
function getArmById(a,b)
b=tonumber(b)
for c,d in ipairs(ArmTypeArr)do
local e=tostring(d)
local f=a.armingDetail[e]
if(f and(tonumber(f["id"])==b))then
return f
end
end
Logger.showError("ArmInfo.getArmById获取arm失败，ID为："..b)
end
_B(_M,"_isHigherGoldAndHalidomEnabled",8)
function _clearHigherGoldArmAttrAddAll(a)
if a:_isHigherGoldAndHalidomEnabled()then
g.mainData.heroFormationData:clearArmGildGoldAttrAddAll()
g.mainData.heroFormationData:clearArmIronGoldAttrAddAll()
end
end
function removeArm(a,b)
b=tostring(b)
local c=a.armingDetail[b]
if(c)then
c:unbindFormationPos()
end
a.armingDetail[b]=nil
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:setCalculateFlagRuneSuit()
a:setCalculateFlagMaster()
a:setAttrPetGiftAddAllCalculateFlag(b)
a:setAttrArmGiftAddAllCalculateFlag()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
g.mainData.heroFormationData:getMoraleCalculateData():refreshData()
g.mainData.heroFormationData:clearArmGoldAttrAddAll()
g.mainData.heroFormationData:clearArmDarkGoldAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldAttrAddAll()
g.mainData.heroFormationData:clearArmColorGoldAttrAddAll()
g.mainData.heroFormationData:clearArmTrayGoldAttrAddAll()
a:_clearHigherGoldArmAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldSuitAttrAddAll()
end
function getArm(a,b)return a.armingDetail[tostring(b)]end
function addArm(a,b)
b.isNew=nil
local c=tostring(b.type)
local d=a.armingDetail[c]
if(d)then
d:unbindFormationPos()
end
a.armingDetail[c]=b
b:bindFormationPos(a.position)
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:setCalculateFlagRuneSuit()
a:setCalculateFlagMaster()
a:setAttrPetGiftAddAllCalculateFlag(c)
a:setAttrArmGiftAddAllCalculateFlag()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
g.mainData.heroFormationData:getMoraleCalculateData():refreshData()
g.mainData.heroFormationData:clearArmGoldAttrAddAll()
g.mainData.heroFormationData:clearArmDarkGoldAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldAttrAddAll()
g.mainData.heroFormationData:clearArmColorGoldAttrAddAll()
g.mainData.heroFormationData:clearArmTrayGoldAttrAddAll()
a:_clearHigherGoldArmAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldSuitAttrAddAll()
end
function getTidMap(a)
local b={}
for c=1,7 do
local d=tostring(c)
local e=a.armingDetail[d]
if(e)then
b[e["templateId"]]=true
end
end
return b
end
function getTidArmMap(a)
local b={}
for c=1,9 do
local d=tostring(c)
local e=a.armingDetail[d]
if(e)then
b[e["templateId"]]=e
end
end
return b
end
function getSuitArm(a,b)
local c={}
local d=0
for e=1,4 do
local f=tostring(e)
local g=a.armingDetail[f]
if(g and g["dbItem"]["suit_id"]==b)then
c[g["templateId"]]=true
d=d+1
end
end
return c,d
end
function getSuitArmOfCompat(a,b)
local c=a:_getSortArmOfCompat()
local d={[1]=true,[2]=true,[3]=true,[4]=true}
local e=4
local f={}
local h=0
local i=nil
local j=nil
local k=nil
local l=0
local m=function(a,b)
if f[a]==nil and d[a]then
f[a]=b
end
if a>h then h=a end
if h==e then return true end
end
local n=1
for o,p in pairs(c)do
n=o
if i==nil then
i=p.dbItem.suit_id
l=p.dbItem.crossover_level
j={}
end
if p.dbItem.suit_id==i then
table.insert(j,p)
else
if j and next(j)then
local q=#j
local r=a:_getCanCompatNum(c,n-1-q,l)
for s=1,(r+q)do
k=m(s,i)
if k then break end
end
end
if k then
break
end
i=p.dbItem.suit_id
l=p.dbItem.crossover_level
j={}
table.insert(j,p)
end
end
if not k and i then
local t=#j
local u=j[t]
local v=a:_getCanCompatNum(c,n-t,u.dbItem.crossover_level)
for w=1,(v+t)do
k=m(w,i)
if k then break end
end
end
local x={}
local y={}
for z,A in pairs(c)do
for B,C in pairs(f)do
if A["dbItem"]["suit_id"]==C then
y[A["templateId"]]=true
table.insert(x,A.dbItem.type)
end
end
end
if h>0 and h<4 then
local D=h
local E=a:checkNoHasArmType(x)
local F=f[h]
local G=g.databaseManager.suitReader:getRowById(F)
for H,I in pairs(G.suit_items)do
local J=g.databaseManager.armInfoReader:getRowById(I)
if E[J.type]then
y[J.id]=false
D=D+1
f[D]=F
E[J.type]=false
end
end
end
return f,h,y
end
function checkNoHasArmType(a,b)
local c={[g.armConst.ARM_MASTER_AR]=true,[g.armConst.ARM_MASTER_AP]=true,[g.armConst.ARM_MASTER_TR]=true,[g.armConst.ARM_MASTER_TP]=true}
for d,e in pairs(b)do
c[e]=false
end
local f={}
for h,i in pairs(c)do
if i then
f[h]=true
end
end
return f
end
function _getSortArmOfCompat(a)
local b={}
for c=1,4 do
local d=tostring(c)
local e=a.armingDetail[d]
if(e and e["dbItem"]["crossover_level"])then
table.insert(b,e)
end
end
table.sort(b,function(a,b)
if a.dbItem.crossover_level>b.dbItem.crossover_level then return true end
if a.dbItem.crossover_level<b.dbItem.crossover_level then return false end
if a.dbItem.item_class>b.dbItem.item_class then return true end
if a.dbItem.item_class<b.dbItem.item_class then return false end
if a.dbItem.quality>b.dbItem.quality then return true end
return false
end)
return b
end
function _getCanCompatNum(a,b,c,d)
if c<1 then return 0 end
local e=0
for f=1,c do
local g=b[f]
if g.dbItem.crossover_level and g.dbItem.crossover_level>d then
e=e+1
end
end
return e
end
function _calculateAttr(a)
if(a.calculateFlag==true)then
a.attrMap={}
a.gold_attrAllMap={}
a.darkGold_attrAllMap={}
a.purpleGold_attrAllMap={}
a.colorGold_attrAllMap={}
a.trayGold_attrAllMap={}
if a:_isHigherGoldAndHalidomEnabled()then
a.gildGold_attrAllMap={}
a.ironGold_attrAllMap={}
end
a:_calculateArmsAttr()
a:_calculateSuitAttr()
a:_calculateMasterAttr()
if a:_isHigherGoldAndHalidomEnabled()then
a:_calculateRuneSuitAttr()
end
for b,c in pairs(a.attrMap_suit)do
a:_addAttr(b,c,a.attrMap)
end
if a:_isHigherGoldAndHalidomEnabled()then
for d,e in pairs(a.attrMap_runeSuit)do
a:_addAttr(d,e,a.attrMap)
end
end
for f,g in pairs(a.attrMap_master)do
a:_addAttr(f,g,a.attrMap)
end
a.calculateFlag=false
end
end
_B(_M,"_addAttrs",4582,"_addAttr",2891)
function setReplaceFlag(a,b,c)a.replaceFlagMap[b]=c end
function getArmNum(a)
local b=0
for c=1,4 do
local d=tostring(c)
local e=a.armingDetail[d]
if(e)then
b=b+1
end
end
return b
end
function isReinforceLimit(a)
for b=1,4 do
local c=tostring(b)
local d=a.armingDetail[c]
if(d)then
if(d:isReinforceLimit()==false)then
return false
end
end
end
return true
end
function _calculateArmsAttr(a)
local b=a:_isHigherGoldAndHalidomEnabled()
local c=b and(g.mainData.halidomData:getSystemAttr(6)/10000)or 0
local d=b and(g.mainData.halidomData:getSystemAttr(8)/10000)or 0
local e=b and(g.mainData.halidomData:getSystemAttr(15)/10000)or 0
local f=b and(g.mainData.halidomData:getSystemAttr(16)/10000)or 0
for h,i in pairs(a.armingDetail)do
if(i)then
for j,k in ipairs(i.attrMap)do
local l=b and(i:getWashPerAdd(k[1])+g.mainData.jossData:getAttrMasterPer(i.type,k[1],i["dbItem"]["quality"]))or 0
a:_addAttr(k[1],k[2]*(1+l),a.attrMap)
if(d>0 and ArmConst.isArm(i["type"]))then
a:_addAttr(k[1],k[2]*d,a.attrMap)
elseif(e>0 and ArmConst.isGodArm(i["type"]))then
a:_addAttr(k[1],k[2]*e,a.attrMap)
elseif(f>0 and ArmConst.isPet(i["type"]))then
a:_addAttr(k[1],k[2]*f,a.attrMap)
end
end
for m,n in ipairs(i.progress_attrMap)do
local o=b and(i:getWashPerAdd(n[1])+g.mainData.jossData:getAttrMasterPer(i.type,n[1],i["dbItem"]["quality"]))or 0
a:_addAttr(n[1],n[2]*(1+o),a.attrMap)
end
for p,q in ipairs(i.wash_attrMap)do
local r=b and(i:getWashPerAdd(q[1])+g.mainData.jossData:getAttrMasterPer(i.type,q[1],i["dbItem"]["quality"]))or 0
a:_addAttr(q[1],q[2]*(1+r),a.attrMap)
end
if(i.gift_attrMap)then
for s,t in ipairs(i.gift_attrMap)do
a:_addAttr(t[1],t[2],a.attrMap)
end
end
if(i.star_attrMap)then
for u,v in ipairs(i.star_attrMap)do
a:_addAttr(v[1],v[2],a.attrMap)
end
end
if(i.rune_attrMap)then
for w,x in ipairs(i.rune_attrMap)do
a:_addAttr(x[1],x[2],a.attrMap)
end
end
local y=b and g.mainData.jossData:getAttr(i.type,i["dbItem"]["quality"])or nil
if(y)then
a:_addAttr(y[1],y[2]*(1+c),a.attrMap)
end
if(i.gold_attrMap)then
for z,A in ipairs(i.gold_attrMap)do
a:_addAttr(A[1],A[2],a.attrMap)
end
end
if(i.gold_attrAllMap)then
for B,C in ipairs(i.gold_attrAllMap)do
a:_addAttr(C[1],C[2],a.gold_attrAllMap)
end
end
if(i.darkGold_attrMap)then
for D,E in ipairs(i.darkGold_attrMap)do
a:_addAttr(E[1],E[2],a.attrMap)
end
end
if(i.darkGold_attrAllMap)then
for F,G in ipairs(i.darkGold_attrAllMap)do
a:_addAttr(G[1],G[2],a.darkGold_attrAllMap)
end
end
if(i.purpleGold_attrMap)then
for H,I in ipairs(i.purpleGold_attrMap)do
a:_addAttr(I[1],I[2],a.attrMap)
end
end
if(i.purpleGold_attrAllMap)then
for J,K in ipairs(i.purpleGold_attrAllMap)do
a:_addAttr(K[1],K[2],a.purpleGold_attrAllMap)
end
end
if(i.colorGold_attrMap)then
for L,M in ipairs(i.colorGold_attrMap)do
a:_addAttr(M[1],M[2],a.attrMap)
end
end
if(i.colorGold_attrAllMap)then
for N,O in ipairs(i.colorGold_attrAllMap)do
a:_addAttr(O[1],O[2],a.colorGold_attrAllMap)
end
end
if(i.trayGold_attrMap)then
for P,Q in ipairs(i.trayGold_attrMap)do
a:_addAttr(Q[1],Q[2],a.attrMap)
end
end
if(i.trayGold_attrAllMap)then
for R,S in ipairs(i.trayGold_attrAllMap)do
a:_addAttr(S[1],S[2],a.trayGold_attrAllMap)
end
end
if b then
if(i.gildGold_attrMap)then
for T,U in ipairs(i.gildGold_attrMap)do
a:_addAttr(U[1],U[2],a.attrMap)
end
end
if(i.gildGold_attrAllMap)then
for V,W in ipairs(i.gildGold_attrAllMap)do
a:_addAttr(W[1],W[2],a.gildGold_attrAllMap)
end
end
if(i.ironGold_attrMap)then
for X,Y in ipairs(i.ironGold_attrMap)do
a:_addAttr(Y[1],Y[2],a.attrMap)
end
end
if(i.ironGold_attrAllMap)then
for Z,aa in ipairs(i.ironGold_attrAllMap)do
a:_addAttr(aa[1],aa[2],a.ironGold_attrAllMap)
end
end
end
end
end
end
function _calculateRuneSuitAttr(a)
if(a.calculateFlag_runeSuit==true)then
local b={}
a.attrMap_runeSuit={}
local c=g.databaseManager.runeArmSuitReader
for d=1,4 do
local e=a:getArm(d)
if(e and e.runeId>0)then
local f=e.runeId
for h=1,f do
if(b[h]==nil)then b[h]=0 end
b[h]=b[h]+1
end
end
end
local i={}
for j=1,#b do
if b[j]then
for k=1,b[j]do
i[k]=j
end
end
end
for l=2,4 do
if i[l]then
local m=c:getRowById(i[l])
local n=m["rune_suit"..l]
a:_addAttrs(n,a.attrMap_runeSuit)
end
end
a.runeSuitMap=b
a.runeSuitMap2=i
a.calculateFlag_runeSuit=false
end
end
function _calculatePurpleGoldSuitAttr(a)
local b={}
local c={}
a.attrAllMap_purpleGoldSuit={}
for d=1,4 do
local e=a:getArm(d)
local f
if a:_isHigherGoldAndHalidomEnabled()and e and e.dbItem.quality==12 and e["dbItem"]["gildGoldsuit_base_id"]then
local h=e["dbItem"]["gildGoldsuit_base_id"]
local i=e.dbItem.suit_confort
if not b[i[1]]then b[i[1]]={}end
local j=b[i[1]]
if(j[h]==nil)then j[h]={0,i[2]}end
j[h][1]=j[h][1]+1
local k=e["dbItem"]["gildGoldsuit_skill_id"]
if(c[k]==nil)then c[k]={0,e.dbItem.suitskill_confort}end
c[k][1]=c[k][1]+1
elseif e and e.dbItem.quality==11 and e["dbItem"]["trayGoldsuit_base_id"]then
local l=e["dbItem"]["trayGoldsuit_base_id"]
local m=e.dbItem.suit_confort
if not b[m[1]]then b[m[1]]={}end
local n=b[m[1]]
if(n[l]==nil)then n[l]={0,m[2]}end
n[l][1]=n[l][1]+1
local o=e["dbItem"]["trayGoldsuit_skill_id"]
if(c[o]==nil)then c[o]={0,e.dbItem.suitskill_confort}end
c[o][1]=c[o][1]+1
elseif e and e.dbItem.quality==10 and e["dbItem"]["colorGoldsuit_base_id"]then
local p=e["dbItem"]["colorGoldsuit_base_id"]
local q=e.dbItem.suit_confort
if not b[q[1]]then b[q[1]]={}end
local r=b[q[1]]
if(r[p]==nil)then r[p]={0,q[2]}end
r[p][1]=r[p][1]+1
local s=e["dbItem"]["colorGoldsuit_skill_id"]
if(c[s]==nil)then c[s]={0,e.dbItem.suitskill_confort}end
c[s][1]=c[s][1]+1
elseif(e and e.dbItem.quality==9 and e["dbItem"]["purpleGoldsuit_base_id"])then
local t=e["dbItem"]["purpleGoldsuit_base_id"]
local u=e.dbItem.suit_confort
if not b[u[1]]then b[u[1]]={}end
local v=b[u[1]]
if(v[t]==nil)then v[t]={0,u[2]}end
v[t][1]=v[t][1]+1
local w=e["dbItem"]["purpleGoldsuit_skill_id"]
if(c[w]==nil)then c[w]={0,e.dbItem.suitskill_confort}end
c[w][1]=c[w][1]+1
end
end
local x={}
local y={}
for z,A in pairs(c)do
local B=A[1]
local C=A[2]
for D,E in pairs(c)do
if E[2]>C then
B=B+E[1]
end
end
if not y[B]or(y[B]and y[B][2]<C)then
y[B]={z,C}
end
end
for F=3,1,-1 do
if not y[F]then
y[F]=y[F+1]
end
end
a.superSuitSkillMap=y
for G,H in ipairsByKey(b)do
x[G]={}
for I,J in pairs(H)do
local K=J[1]
local L=J[2]
for M,N in pairs(H)do
if N[2]>L then
K=K+N[1]
end
end
if not x[G][K]or(x[G][K]and x[G][K][2]<L)then
x[G][K]={I,L}
end
end
end
for O,P in ipairsByKey(x)do
for Q=3,1,-1 do
if not P[Q]then
P[Q]=P[Q+1]
end
end
end
a.superSuitAttrMap=x
for R,S in ipairsByKey(x)do
for T,U in pairs(S)do
local V=g.databaseManager.suitReader:getAttrPurpleGoldSuit(U[1],T)
a:_addAttrs(V,a.attrMap_suit)
local W=g.databaseManager.suitReader:getAttrPurpleGoldSuitAddAll(U[1],T)
a:_addAttrs(W,a.attrAllMap_purpleGoldSuit)
end
end
end
function _calculateSuitAttr(a)
if(a.calculateFlag_suit==true)then
if g.armConst.ARMSUIT_COMPAT_ISOPEN then
a:_calculateSuitAttrOfCompat()
else
local b={}
a.attrMap_suit={}
for c=1,4 do
local d=a:getArm(c)
if(d and d["dbItem"]["suit_id"])then
local e=d["dbItem"]["suit_id"]
if(b[e]==nil)then b[e]=0 end
b[e]=b[e]+1
end
end
for f,h in pairs(b)do
local i=g.databaseManager.suitReader:getAttr(f,h)
a:_addAttrs(i,a.attrMap_suit)
end
end
a:_calculatePurpleGoldSuitAttr()
a.calculateFlag_suit=false
end
end
function _calculateSuitAttrOfCompat(a)
a.attrMap_suit={}
local b,c,d=a:getSuitArmOfCompat()
for e,f in pairs(b)do
if e<=c then
local h=g.databaseManager.suitReader:getAttrByNum(f,e)
a:_addAttrs(h,a.attrMap_suit)
end
end
end
function checkEnableArmMaster(a,b)
if(b==1 or b==2 or b==3 or b==4)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_44)and a:isArmFull())then
local c=a:getMasterLevelArmReinforce()
local d=a:getMasterLevelArmProgress()
local e=a:getMasterLevelArmStar()
return c,d,e
end
end
end
function checkEnableTreasureMaster(a,b)
if(b==5 or b==6)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_44)and a:isTreasureFull())then
local c=a:getMasterLevelTreasureReinforce()
local d=a:getMasterLevelTreasureProgress()
local e=a:getMasterLevelTreasureStar()
return c,d,e
end
end
end
function _calculateMasterAttr(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_44)==false)then
a.attrMap_master={}
return
end
if(a.calculateFlag_master==true)then
a.attrMap_master={}
a:_addArmMasterAttr()
a:_addTreasureMasterAttr()
a.calculateFlag_master=false
end
end
function _addArmMasterAttr(a)
if(a:isArmFull()==false)then
return
end
local b=a:getMasterLevelArmReinforce()
local c=a:getMasterLevelArmProgress()
local d=a:getMasterLevelArmStar()
local e=g.databaseManager.lvUpMasterReader:getAttr(1,b)
local f=g.databaseManager.lvUpMasterReader:getAttr(2,c)
local h=g.databaseManager.lvUpMasterReader:getAttr(5,d)
a:_addAttrs(e,a.attrMap_master)
a:_addAttrs(f,a.attrMap_master)
a:_addAttrs(h,a.attrMap_master)
end
function _addTreasureMasterAttr(a)
if(a:isTreasureFull()==false)then
return
end
local b=a:getMasterLevelTreasureReinforce()
local c=a:getMasterLevelTreasureProgress()
local d=a:getMasterLevelTreasureStar()
local e=g.databaseManager.lvUpMasterReader:getAttr(3,b)
local f=g.databaseManager.lvUpMasterReader:getAttr(4,c)
local h=g.databaseManager.lvUpMasterReader:getAttr(6,d)
a:_addAttrs(e,a.attrMap_master)
a:_addAttrs(f,a.attrMap_master)
a:_addAttrs(h,a.attrMap_master)
end
function getMasterLevelArmReinforce(a)
local b={}
for c=1,4 do
local d=a:getArm(c)
table.insert(b,d)
end
table.sort(b,a.sortReinforceLevel)
local e=b[1]["reinforce_level"]
local f=g.databaseManager.lvUpMasterReader:getMasterLevel(1,e)
return f
end
function getMasterLevelArmProgress(a)
local b={}
for c=1,4 do
local d=a:getArm(c)
table.insert(b,d)
end
table.sort(b,a.sortProgressLevel)
local e=b[1]["progress_level"]
local f=g.databaseManager.lvUpMasterReader:getMasterLevel(2,e)
return f
end
function getMasterLevelTreasureReinforce(a)
local b={}
for c=5,6 do
local d=a:getArm(c)
table.insert(b,d)
end
table.sort(b,a.sortReinforceLevel)
local e=b[1]["reinforce_level"]
local f=g.databaseManager.lvUpMasterReader:getMasterLevel(3,e)
return f
end
function getMasterLevelTreasureProgress(a)
local b={}
for c=5,6 do
local d=a:getArm(c)
table.insert(b,d)
end
table.sort(b,a.sortProgressLevel)
local e=b[1]["progress_level"]
local f=g.databaseManager.lvUpMasterReader:getMasterLevel(4,tonumber(e))
return f
end
function getMasterLevelArmStar(a)
local b={}
for c=1,4 do
local d=a:getArm(c)
table.insert(b,d)
end
for e,f in ipairs(b)do
if(f["dbItem"]["quality"]<6)then
return 0
end
end
table.sort(b,a.sortStarRank)
local h=b[1]["star_rank"]
local i=g.databaseManager.lvUpMasterReader:getMasterLevel(5,h)
return i
end
function getMasterLevelTreasureStar(a)
local b={}
for c=5,6 do
local d=a:getArm(c)
table.insert(b,d)
end
for e,f in ipairs(b)do
if(f["dbItem"]["quality"]<6)then
return 0
end
end
table.sort(b,a.sortStarLevel)
local h=b[1]["star_level"]
local i=g.databaseManager.lvUpMasterReader:getMasterLevel(6,h)
return i
end
function getArmsTemp(a)
local b={}
for c=1,4 do
local d=a:getArm(c)
table.insert(b,d)
end
return b
end
function getTreasureTemp(a)
local b={}
for c=5,6 do
local d=a:getArm(c)
table.insert(b,d)
end
return b
end
function getMasterRedPoint(a)
for b=1,4 do
local c=a:getMasterAlert(b)
if(c)then return c end
end
return false
end
function getMasterAlert(a,b)
local c=nil
local d=nil
if(b==1)then
if(a:isArmFull())then c,d=a:getMasterAlertAR()end
elseif(b==2)then
if(a:isArmFull())then c,d=a:getMasterAlertAP()end
elseif(b==3)then
if(a:isTreasureFull())then c,d=a:getMasterAlertTR()end
elseif(b==4)then
if(a:isTreasureFull())then c,d=a:getMasterAlertTP()end
end
return c,d
end
function getMasterAlertAR(a)
local b=a:getArmsTemp()
table.sort(b,a.sortReinforceLevel)
local c=b[1]["reinforce_level"]
local d=g.databaseManager.lvUpMasterReader:getMasterLevel(1,c)
local e=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(1)
if(d==e)then
return false
end
local f=g.databaseManager.lvUpMasterReader:getMinLevel(1,d)
local h=g.databaseManager.lvUpMasterReader:getMinLevel(1,d+1)
for i=2,4 do
local j=b[i]
if(j["reinforce_level"]<h)then return false end
end
return true,b[1]
end
function getMasterAlertAP(a)
local b=a:getArmsTemp()
table.sort(b,a.sortProgressLevel)
local c=b[1]["progress_level"]
local d=g.databaseManager.lvUpMasterReader:getMasterLevel(2,c)
local e=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(2)
if(d==e)then
return false
end
local f=g.databaseManager.lvUpMasterReader:getMinLevel(2,d)
local h=g.databaseManager.lvUpMasterReader:getMinLevel(2,d+1)
for i=2,4 do
local j=b[i]
if(j["progress_level"]<h)then return false end
end
return true,b[1]
end
function getMasterAlertTR(a)
local b=a:getTreasureTemp()
table.sort(b,a.sortReinforceLevel)
local c=b[1]["reinforce_level"]
local d=g.databaseManager.lvUpMasterReader:getMasterLevel(3,c)
local e=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(3)
if(d==e)then
return false
end
local f=g.databaseManager.lvUpMasterReader:getMinLevel(3,d)
local h=g.databaseManager.lvUpMasterReader:getMinLevel(3,d+1)
local i=b[2]
if(i["reinforce_level"]<h)then return false end
return true,b[1]
end
function getMasterAlertTP(a)
local b=a:getTreasureTemp()
table.sort(b,a.sortProgressLevel)
local c=b[1]["progress_level"]
local d=g.databaseManager.lvUpMasterReader:getMasterLevel(4,tonumber(c))
local e=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(4)
if(d==e)then
return false
end
local f=g.databaseManager.lvUpMasterReader:getMinLevel(4,d)
local h=g.databaseManager.lvUpMasterReader:getMinLevel(4,d+1)
local i=b[2]
if(i["progress_level"]<h)then return false end
return true,b[1]
end
function getMasterLevel(a,b)
local c=0
if(b==1)then
if(a:isArmFull())then c=a:getMasterLevelArmReinforce()end
elseif(b==2)then
if(a:isArmFull())then c=a:getMasterLevelArmProgress()end
elseif(b==3)then
if(a:isTreasureFull())then c=a:getMasterLevelTreasureReinforce()end
elseif(b==4)then
if(a:isTreasureFull())then c=a:getMasterLevelTreasureProgress()end
elseif(b==5)then
if(a:isArmFull())then c=a:getMasterLevelArmStar()end
elseif(b==6)then
if(a:isTreasureFull())then c=a:getMasterLevelTreasureStar()end
end
return c
end
function getMasterLevelAPForJoss(a)
local b=0
for c=1,4 do
local d=a:getArm(c)
if(d==nil or d["dbItem"]["quality"]<5)then
return b
end
end
b=a:getMasterLevelArmProgress()
return b
end
function isArmFull(a)
local b=0
for c=1,4 do
local d=a:getArm(c)
if(d)then b=b+1 end
end
return b==4
end
function isTreasureFull(a)
local b=0
for c=5,6 do
local d=a:getArm(c)
if(d)then b=b+1 end
end
return b==2
end
function sortReinforceLevel(a,b)
if(a["reinforce_level"]<b["reinforce_level"])then
return true
elseif(a["reinforce_level"]>b["reinforce_level"])then
return false
else
return a["type"]<b["type"]
end
end
function sortProgressLevel(a,b)
if(a["progress_level"]<b["progress_level"])then
return true
elseif(a["progress_level"]>b["progress_level"])then
return false
else
return a["type"]<b["type"]
end
end
function sortStarRank(a,b)
if(a["star_rank"]<b["star_rank"])then
return true
elseif(a["star_rank"]>b["star_rank"])then
return false
else
return a["type"]<b["type"]
end
end
function sortStarLevel(a,b)
if(a["star_level"]<b["star_level"])then
return true
elseif(a["star_level"]>b["star_level"])then
return false
else
return a["type"]<b["type"]
end
end
function getArmReinforceTotalLevel(a)
local b=0
local c=g.mainData.userdata.reinforceMax_arm*4
for d=1,4 do
local e=a:getArm(d)
if(e)then b=b+e["reinforce_level"]end
end
return b,c
end
function getArmProgressTotalLevel(a)
local b=0
local c=g.mainData.userdata.progressMax_arm*4
for d=1,4 do
local e=a:getArm(d)
if(e)then b=b+e["progress_level"]end
end
return b,c
end
function getTreasureReinforceTotalLevel(a)
local b=0
local c=g.mainData.userdata.reinforceMax_treasure*2
for d=5,6 do
local e=a:getArm(d)
if(e)then b=b+e["reinforce_level"]end
end
return b,c
end
function getTreasureProgressTotalLevel(a)
local b=0
local c=g.mainData.userdata.progressMax_treasure*2
for d=5,6 do
local e=a:getArm(d)
if(e)then b=b+e["progress_level"]end
end
return b,c
end
function getAwakeProgressTotalLevel(a)
local b=0
local c=g.mainData.userdata.progressMax_awake
local d=a:getArm(7)
if(d)then b=b+d["progress_level"]end
return b,c
end
function removeAllArm(a)
for b=1,9 do
b=tostring(b)
local c=a.armingDetail[b]
if(c)then
c:unbindFormationPos()
end
a.armingDetail[b]=nil
end
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:setCalculateFlagRuneSuit()
a:setCalculateFlagMaster()
a:setAttrPetGiftAddAllCalculateFlag(8)
a:setAttrArmGiftAddAllCalculateFlag()
g.mainData.heroFormationData:clearArmGoldAttrAddAll()
g.mainData.heroFormationData:clearArmDarkGoldAttrAddAll()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
g.mainData.heroFormationData:clearArmPurpleGoldAttrAddAll()
g.mainData.heroFormationData:clearArmColorGoldAttrAddAll()
g.mainData.heroFormationData:clearArmTrayGoldAttrAddAll()
a:_clearHigherGoldArmAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldSuitAttrAddAll()
end end)
_R("game/struct/hero/BingFuInfo",function(...) module(...,seeall("lib.Class"),_PS)
ItemFactory=_RS("item.ItemFactory"):ins()
BingFuItem=_RM"bingfu.main.item.BingFuItem"
position=nil
bingfu=nil
calculateFlag=nil
function init(a,b,c)
a.position=c
if b>0 then
a.bingfu=g.mainData.bingFuData.bingFuMap[b]
end
a:setCalculateFlag()
end
function initTemp(a,b,c)
local d=BingFuItem:new()
local e=g.databaseManager.bingFuInfoReader:getRowById(b)
d:setDBItem(e)
d.progress_level=c
a.bingfu=d
end
_B(_M,"setCalculateFlag",799,"getAttr",1838,"getAttrMap",718,"_calculateAttr",3210)
function _calculateBaseAttr(a)
local b=a.bingfu
if b then
for c,d in pairs(b.gift_attrMap)do
a:_addAttr(c,d,a.attrMap)
end
end
end
function getItem(a,b)return a.bingfu end
_B(_M,"_addAttr",2891)
function addItem(a,b)
local c=a.bingfu
if(c)then
c:unbindFormationPos()
end
a.bingfu=b
b:bindFormationPos(a.position)
a:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
function removeItem(a)
local b=a.bingfu
if(b)then
b:unbindFormationPos()
end
a.bingfu=nil
a:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
function removeAllItem(a)
local b=a.bingfu
if b then
b:unbindFormationPos()
a.bingfu=nil
a:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
end
function isHaveTid(a,b)
local c=a.bingfu
if(c and c["dbItem"]["id"]==b)then
return true
end
return false
end end)
_R("game/struct/hero/BingShuInfo",function(...) module(...,seeall("lib.Class"),_PS)
AttrConst=_RC"AttrConst"
ItemFactory=_RS("item.ItemFactory"):ins()
BingShuItem=_RM"bingShu.BingShuItem"
item=nil
position=nil
attrMap=nil
attrMap_suit=nil
attrMapBase=nil
attrMapProgress=nil
attrMapStarSpecial=nil
attrMapStarSpecial2=nil
calculateFlag=nil
calculateFlag_suit=nil
_B(_M,"init",2501,"setCalculateFlag",799,"setCalculateFlagSuit",800,"getAttr",1838,"getAttrMap",2125,"_parseData",2031,"_calculateAttr",6306,"_addAttrs",4582,"_addAttr",2891,"_setAttrWeighted",6047,"_calculateBaseAttr",7556,"_calculateNoneReinforceAttr",6878,"_calculateStarSpecialAttr",7549,"removeItem",5125)
function getItem(a,b)
if a.fake then
return a.fakeBingShu
end
if a.id then
return g.mainData.bingShuData.bingShuMap[a.id]
end
end
function initTemp(a,b,c)
local d=BingShuItem:new()
local e=g.databaseManager.bingShuInfoReader:getRowById(b)
d:setDBItem(e)
d.progress_rank=c/e.progress_level_limit[2]
a.fakeBingShu=d
a.fake=true
end
function addItem(a,b)
local c=a:getItem()
if(c)then
c:unbindFormationPos()
end
if b.formationPos then
g.mainData.heroFormationData:getBingShuInfo(b.formationPos):removeItem()
end
b:bindFormationPos(a.position)
a.id=b.dbItem.id
a:setCalculateFlag()
a:_calculateAttr()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
_B(_M,"removeAllItem",165,"getProgressAttrAllMap",2124)
function _calculateSuitAttr(a)
if(true or a.calculateFlag_suit==true)then
local b={}
a.attrMap_suit={}
for c=1,4 do
local d=a:getItem(c)
if(d and d["dbItem"]["realSuitId"])then
local e=d["dbItem"]["compatibleSuitIds"]
for f,h in ipairs(e)do
b[h]=(b[h]or 0)+1
end
end
end
local i=0
local j=0
local k={}
local l={}
a.skill=nil
a.skillStar=nil
a.skillQuality=nil
for m,n in pairs(b)do
if n>=2 then
local o=g.databaseManager.soulSkillSuitReader:getRowById(m)
if o.quality>i then
i=o.quality
k=o.suit_attrs1
end
if n>=4 then
if o.quality>j then
j=o.quality
l=o.suit_attrs2
local p=o.suit_skill
local q=100
for r=1,4 do
local s=a:getItem(r).progress_level
if s<q then
q=s
end
end
a.skill=p[q+1]and p[q+1][1]
a.skillStar=q
end
a.skillQuality=j
end
end
end
a.suitNumMap=b
a:_addAttrs(k,a.attrMap_suit)
a:_addAttrs(l,a.attrMap_suit)
a._suit2=k
a._suit4=l
a.calculateFlag_suit=false
end
end end)
_R("game/struct/hero/BrochureInfo",function(...) module(...,seeall("lib.Class"),_PS)
ItemFactory=_RS("item.ItemFactory"):ins()
position=nil
brochureDetail=nil
calculateFlag=nil
_B(_M,"init",2501)
function _parseData(a,b)
a.brochureDetail={}
for c,d in pairs(b)do
if(d["item_id"])then
local e=ItemFactory:creatItem(d)
e["formationPos"]=a.position
e["brochurePos"]=tonumber(c)
a.brochureDetail[tonumber(c)]=e
end
end
end
function setCalculateFlagMaster(a)
local b=g.mainData and g.mainData.heroFormationData or nil
if b and b.masterInfo then
b.masterInfo:setCalculateFlagById(13)
end
end
function setCalculateFlag(a)
a.calculateFlag=true
a.attrMap=nil
a.attrAllMap=nil
a:setCalculateFlagMaster()
g.mainData.heroFormationData:setAttrBrochureGiftAddAllCalculateFlag()
end
_B(_M,"getAttr",1838,"getAttrMap",718,"getAttrAllMap",717,"_calculateAttr",4357)
function _calculateBaseAttr(a)
local b=g.mainData.halidomData:getSystemAttr(14)/10000
for c,d in pairs(a.brochureDetail)do
for e,f in ipairs(d.attrMap)do
a:_addAttr(f[1],f[2]*(1+d:getProgressPerAdd()+b),a.attrMap)
end
for h,i in ipairs(d.progressAttrMap)do
a:_addAttr(i[1],i[2]*(1+d:getProgressPerAdd()+b),a.attrMap)
end
for j,k in ipairs(d.gift_attrMap)do
a:_addAttr(k[1],k[2],a.attrMap)
end
for l,m in ipairs(d.red_attrMap)do
a:_addAttr(m[1],m[2],a.attrMap)
end
for n,o in ipairs(d.gold_attrMap)do
a:_addAttr(o[1],o[2],a.attrMap)
end
for p,q in ipairs(d.darkGold_attrMap)do
a:_addAttr(q[1],q[2],a.attrMap)
end
for r,s in ipairs(d.purpleGold_attrMap)do
a:_addAttr(s[1],s[2],a.attrMap)
end
for t,u in ipairs(d.colorGold_attrMap)do
a:_addAttr(u[1],u[2],a.attrMap)
end
for v,w in ipairs(d.trayGold_attrMap)do
a:_addAttr(w[1],w[2],a.attrMap)
end
for x,y in ipairs(d.gildGold_attrMap)do
a:_addAttr(y[1],y[2],a.attrMap)
end
for z,A in pairs(d.redGiftAttrMap)do
a:_addAttr(z,A,a.attrMap)
end
for B,C in pairs(d.goldGiftAttrMap)do
a:_addAttr(B,C,a.attrMap)
end
for D,E in pairs(d.darkGoldGiftAttrMap)do
a:_addAttr(D,E,a.attrMap)
end
for F,G in pairs(d.purpleGoldGiftAttrMap)do
a:_addAttr(F,G,a.attrMap)
end
for H,I in pairs(d.colorGoldGiftAttrMap)do
a:_addAttr(H,I,a.attrMap)
end
for J,K in pairs(d.trayGoldGiftAttrMap)do
a:_addAttr(J,K,a.attrMap)
end
for L,M in pairs(d.gildGoldGiftAttrMap)do
a:_addAttr(L,M,a.attrMap)
end
end
end
function _calculateAllAttr(a)
for b,c in pairs(a.brochureDetail)do
for d,e in ipairs(c.red_attrAllMap)do
a:_addAttr(e[1],e[2],a.attrAllMap)
end
for f,g in ipairs(c.gold_attrAllMap)do
a:_addAttr(g[1],g[2],a.attrAllMap)
end
for h,i in ipairs(c.darkGold_attrAllMap)do
a:_addAttr(i[1],i[2],a.attrAllMap)
end
for j,k in ipairs(c.purpleGold_attrAllMap)do
a:_addAttr(k[1],k[2],a.attrAllMap)
end
for l,m in ipairs(c.colorGold_attrAllMap)do
a:_addAttr(m[1],m[2],a.attrAllMap)
end
for n,o in ipairs(c.trayGold_attrAllMap)do
a:_addAttr(o[1],o[2],a.attrAllMap)
end
for p,q in ipairs(c.gildGold_attrAllMap)do
a:_addAttr(q[1],q[2],a.attrAllMap)
end
for r,s in pairs(c.redGiftAllAttrMap)do
a:_addAttr(r,s,a.attrAllMap)
end
for t,u in pairs(c.goldGiftAllAttrMap)do
a:_addAttr(t,u,a.attrAllMap)
end
for v,w in pairs(c.darkGoldGiftAllAttrMap)do
a:_addAttr(v,w,a.attrAllMap)
end
for x,y in pairs(c.purpleGoldGiftAllAttrMap)do
a:_addAttr(x,y,a.attrAllMap)
end
for z,A in pairs(c.colorGoldGiftAllAttrMap)do
a:_addAttr(z,A,a.attrAllMap)
end
for B,C in pairs(c.trayGoldGiftAllAttrMap)do
a:_addAttr(B,C,a.attrAllMap)
end
for D,E in pairs(c.gildGoldGiftAllAttrMap)do
a:_addAttr(D,E,a.attrAllMap)
end
end
end
_B(_M,"_addAttr",2891)
function removeItem(a,b)
local c=a.brochureDetail[b]
if(c)then
c:unbindFormationPos()
end
a.brochureDetail[b]=nil
a:setCalculateFlag()
end
function getItem(a,b)return a.brochureDetail[b]end
function addItem(a,b,c)
local d=a.brochureDetail[c]
if(d)then
d:unbindFormationPos()
end
a.brochureDetail[c]=b
b:bindFormationPos(a.position,c)
a:setCalculateFlag()
end
function removeAllItem(a)
for b,c in pairs(a.brochureDetail)do
c:unbindFormationPos()
end
a.brochureDetail={}
a:setCalculateFlag()
end
function isHaveTid(a,b)
local c=g.databaseManager.brochureInfoReader:getRowById(b).base_id
for d,e in pairs(a.brochureDetail)do
if(e["dbItem"]["base_id"]==b)then
return true
end
end
return false
end end)
_R("game/struct/hero/CounsellorInfo",function(...) module(...,seeall("lib.Class"),_PS)
ItemFactory=_RS("item.ItemFactory"):ins()
typeMap=nil
position=nil
attrMap=nil
calculateFlag=nil
function ctor(a)super.ctor(a)a.arms={}end
function init(a,b,c)
a.position=c
a:_parseData(b)
a:setCalculateFlag()
a:_calculateAttr()
end
_B(_M,"setCalculateFlag",799,"getAttr",1838,"getAttrMap",718)
function _parseData(a,b)
local c=g.itemFactory:creatItem(b)
c.isNew=false
c:bindFormationPos(a.position)
a.counsellorItem=c
local d=b.va_item_text
a.arms={}
local e=a.arms
for f,h in pairs(d.counsellor_equip_items)do
if(h["item_id"])then
local i=ItemFactory:creatItem(h)
i["formationPos"]=a.position
e[tonumber(f)]=i
end
end
end
function _calculateResonAttrGift(a)
local b=a:getArmNum()or 0
local c=a:getMinStarOfArms()
if c==0 or b<4 then
a.resonAttrMap={}
return a.resonAttrMap
end
local d=g.databaseManager.counsellorArmResonReader:getCurLv(c)
local e=g.databaseManager.counsellorArmResonReader:getGiftByLevel(d,d)
a.resonAttrMap={}
for f,h in ipairs(e)do
local i=h.giftId
local j=g.databaseManager.herogiftReader:getRowById(i)
if(j["gift_type"]==1 and j["attri_ids"])then
for k,l in ipairs(j["attri_ids"])do
a.resonAttrMap[l[1]]=(a.resonAttrMap[l[1]]or 0)+l[2]
end
end
end
end
function _calculateAttr(a)
if(a.calculateFlag==true)then
a.attrMap={}
if not a.counsellorItem then
a.calculateFlag=false
return
end
a.attrMap=clone(a.counsellorItem.attrMap)
for b,c in pairs(a.counsellorItem.attrMapGift)do
a:_addAttr(b,c,a.attrMap)
end
for d,e in pairs(a.counsellorItem.attrMapWash)do
a:_addAttr(d,e,a.attrMap)
end
for f,g in pairs(a.arms)do
for h,i in pairs(g.attrMap)do
a:_addAttr(h,i,a.attrMap)
end
for j,k in pairs(g.attrMapGift)do
a:_addAttr(j,k,a.attrMap)
end
end
a:_calculateResonAttrGift()
for l,m in pairs(a.resonAttrMap)do
a:_addAttr(l,m,a.attrMap)
end
a.calculateFlag=false
end
end
_B(_M,"_addAttrs",4582,"_addAttr",2891)
function addCounsellor(a,b)
local c=a.counsellorItem
if(c)then
c:unbindFormationPos()
end
a.counsellorItem=b
b:bindFormationPos(a.position)
a:setCalculateFlag()
a:_calculateAttr()
end
function removeCounsellor(a)
local b=a.counsellorItem
if(b)then
b:unbindFormationPos()
end
a.counsellorItem=nil
a:setCalculateFlag()
a:_calculateAttr()
end
function removeArm(a,b)
local c=a.arms[b]
if(c)then
c:unbindFormationPos()
end
a.arms[b]=nil
a:setCalculateFlag()
a:_calculateAttr()
end
function getArm(a,b)return a.arms[b]end
function getArms(a)return a.arms end
function getArmNum(a)
local b=0
a.arms=a.arms or{}
for c in pairs(a.arms)do
b=b+1
end
return b
end
function getMinStarOfArms(a)
if not next(a.arms)then
return 0
end
local b=100000
for c,d in pairs(a.arms)do
local e=a.arms[c]
if e.advance_level<b then
b=e.advance_level
end
end
return b
end
function getCounsellorItem(a)return a.counsellorItem end
function addArm(a,b)
local c=a.arms[b.type]
if(c)then
c:unbindFormationPos()
end
a.arms[b.type]=b
b:bindFormationPos(a.position)
a:setCalculateFlag()
a:_calculateAttr()
end
function removeAllArms(a)
for b,c in pairs(a.arms)do
local d=a.arms[b]
if(d)then
d:unbindFormationPos()
end
a.arms[b]=nil
end
a:setCalculateFlag()
a:_calculateAttr()
end end)
_R("game/struct/hero/FormationBookInfo",function(...) module(...,seeall("lib.Class"),_PS)cur_use=nil level_map=nil master_ids_map=nil
function init(a,b)
a:initMasterPerAddIdMap()
if(b==nil)then
b={["cur_use"]=0,["lv_info"]={}}
end
a.ids=g.databaseManager.formationBookReader:getAllIds()
a:_parseData(b)
a:_calculateOpenMap()
a:_calculateAttr()
end
function initMasterPerAddIdMap(a)
a.master_ids_map={}
local b=g.mainData.userdata.currentConfig["formationBook_master_ids"]
for c,d in ipairs(b)do
a.master_ids_map[d]=true
end
end
function _parseData(a,b)
a.cur_use=b["cur_use"]
a.level_map=toarray(b["lv_info"])
a.reset_num=b["reset_num"]or 0
end
function setCurUseId(a,b)a.cur_use=b a:_calculateAttr()end
function getCurIdIndex(a)
for b,c in ipairs(a.ids)do
if(a.cur_use==c)then
return b
end
end
end
function getLevel(a,b)return a.level_map[b]or 0 end
function setLevelup(a,b,c)
local d=a.level_map[b]or 0
a.level_map[b]=d+c
a:_calculateOpenMap()
a:_calculateAttr()
end
function resetLevel(a,b)
a.level_map[b]=0
a:_calculateOpenMap()
a:_calculateAttr()
a.reset_num=a.reset_num+1
end
function resetResetNum(a)a.reset_num=0 end
function getMinLevel(a)
local b=nil
for c,d in ipairs(a.ids)do
local e=a.level_map[d]or 0
if(b==nil)then
b=e
else
b=math.min(e,b)
end
end
return b
end
function getMasterIndex(a)
local b=a:getMinLevel()
local c=g.databaseManager.formationBookMasterReader:getRowById(1)
for d=#c["level_need"],1,-1 do
local e=c["level_need"][d]
if(b>=e)then
return d
end
end
return 0
end
function getMasterPerAdd(a)
local b=0
local c=g.databaseManager.formationBookMasterReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.formationBookMasterReader:getRowById(e)
local h=a:getMinLevelByList(f["formation_id"])
for i=#f["level_need"],1,-1 do
local j=f["level_need"][i]
if(h>=j)then
b=b+f["attrs_per"][i]
end
end
end
return b
end
function _calculateAttr(a)
a.attrMap={}
for b=1,6 do
a.attrMap[b]={}
end
if(a.cur_use and a.cur_use>0 and a.openMap[a.cur_use])then
local c=g.databaseManager.formationBookReader:getRowById(a.cur_use)
local d=a:getLevel(a.cur_use)
local e=a:_getAttrBonusMultiplier()
for f=1,6 do
for h,i in ipairs(c["base_attr"..f])do
local j=1
if(a.master_ids_map[i[1]])then j=e end
a:_addAttr(i[1],i[2]*j,a.attrMap[f])
end
for k,l in ipairs(c["grow_attr"..f])do
local m=1
if(a.master_ids_map[l[1]])then m=e end
a:_addAttr(l[1],l[2]*d*m,a.attrMap[f])
end
end
end
end
_B(_M,"_addAttr",2891)
function getAttr(a,b,c)
local d=g.mainData.formationData.hid_index_map[b]
if(d)then
return a.attrMap[d][c]or 0
end
return 0
end
function clearHalidomAddAttr(a)a:_calculateAttr()end
function isIdOpen(a,b)return a.openMap[b]end
function _calculateOpenMap(a)
a.openMap={}
for b,c in ipairs(a.ids)do
a.openMap[c]=a:_checkIdOpen(c)
end
end
function _checkIdOpen(a,b)
local c=g.databaseManager.formationBookReader:getRowById(b)
local d=c["open_level_limit"]
if(#d==0)then
return true
end
local e=d[1]
local f=0
for h,i in ipairs(a.ids)do
if(i~=b)then
local j=a.level_map[i]or 0
if(j>=e[2])then
f=f+1
end
end
end
return f>=e[1]
end
function getMinLevelByList(a,b)
local c=nil
for d,e in ipairs(b)do
local f=a.openMap[e]
if(not f)then return 0 end
local g=a.level_map[e]or 0
if(c==nil)then
c=g
else
c=math.min(g,c)
end
end
return c
end
function _getAttrBonusMultiplier(a)
return 1+a:getMasterPerAdd()/10000+g.mainData.halidomData:getSystemAttr(5)/10000
end end)
_R("game/struct/hero/HeroAttrInfo",function()return function(...) module(...,seeall("lib.Class"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
_TierMixin.defHeroAttrTierMethods(_M,"PurpleGold","purpleGold","heroPurpleGoldUpReader","gold_attrs","gold_attrs_all",nil,nil,nil,false)
_TierMixin.defHeroAttrTierMethods(_M,"ColorGold","colorGold","heroColorGoldUpReader","colorGold_atts","colorGold_all_atts","colorGold_gift","heroColorGoldGiftReader","isPurpleGoldMax",true)
_TierMixin.defHeroAttrTierMethods(_M,"TrayGold","trayGold","heroTrayGoldUpReader","trayGold_atts","trayGold_all_atts","trayGold_gift","heroTrayGoldGiftReader","isColorGoldMax",true)
_TierMixin.defHeroAttrTierMethods(_M,"GildGold","gildGold","heroGildGoldUpReader","gildGold_atts","gildGold_all_atts","gildGold_gift","heroGildGoldGiftReader","isColorGoldMax",true)
_TierMixin.defHeroAttrTierMethods(_M,"IronGold","ironGold","heroIronGoldUpReader","ironGold_atts","ironGold_all_atts","ironGold_gift","heroIronGoldGiftReader","isColorGoldMax",true)
_B(_M,"getGoldAttrAllMap",720,"getDarkGoldAttrAllMap",719)
AttrConst=_RC"AttrConst"
heroInfo=nil
calculateFlag=nil
attrMap=nil
replace_common_skill=nil
replace_anger_skill=nil
giftMap=nil
awake_giftMap=nil
upgrade_giftMap=nil
gold_giftMap=nil
gold_attrAllMap=nil
darkGold_giftMap=nil
darkGold_attrAllMap=nil
purpleGold_giftMap=nil
purpleGold_attrAllMap=nil
colorGold_giftMap=nil
colorGold_attrAllMap=nil
trayGold_giftMap=nil
trayGold_attrAllMap=nil
gildGold_giftMap=nil
gildGold_attrAllMap=nil
ironGold_giftMap=nil
ironGold_attrAllMap=nil
aura_attrAllMap=nil
pill_giftMap=nil
function init(a,b)
a.heroInfo=b
a:initGiftMap()
a:setCalculateFlag()
end
function initGiftMap(a)
a.giftMap={}
for b,c in ipairs(a.heroInfo["record"]["gift_ids"])do
local d,e=c[1],c[2]
a.giftMap[d]=e
end
a.awake_giftMap={}
for f,g in ipairs(a.heroInfo["record"]["awake_gift_ids"])do
local h,i=g[1],g[2]
a.awake_giftMap[h]=i
end
a.gold_giftMap={}
for j,k in ipairs(a.heroInfo["record"]["gold_gift"])do
local l,m=k[1],k[2]
a.gold_giftMap[l]=m
end
a.darkGold_giftMap={}
for n,o in ipairs(a.heroInfo["record"]["darkGold_gift"])do
local p,q=o[1],o[2]
a.darkGold_giftMap[p]=q
end
a.purpleGold_giftMap={}
for r,s in ipairs(a.heroInfo["record"]["purpleGold_gift"])do
local t,u=s[1],s[2]
a.purpleGold_giftMap[t]=u
end
a.upgrade_giftMap={}
for v,w in ipairs(a.heroInfo["record"]["upgrade_gift"])do
local x,y=w[1],w[2]
a.upgrade_giftMap[x]=y
end
a.pill_giftMap={}
for z,A in ipairs(a.heroInfo["record"]["pill_gift"])do
a.pill_giftMap[z]=A
end
a:updateColorGoldGiftMap()
a:updateTrayGoldGiftMap()
a:updateGildGoldGiftMap()
if not a:_isTMMode()then
a:updateIronGoldGiftMap()
end
end
function setCalculateFlag(a)
a.calculateFlag=true
a:setAttrBuddyAddAllCalculateFlag()
a.gold_attrAllMap=nil
a.darkGold_attrAllMap=nil
a.purpleGold_attrAllMap=nil
a.colorGold_attrAllMap=nil
a.trayGold_attrAllMap=nil
a.gildGold_attrAllMap=nil
if not a:_isTMMode()then
a.ironGold_attrAllMap=nil
end
a.aura_attrAllMap=nil
end
function setAttrBuddyAddAllCalculateFlag(a)
if(a.heroInfo["buddyPos"])then
g.mainData.heroFormationData:setAttrBuddyAddAllCalculateFlag()
end
end
function _calculateAttr(a)
if(a.calculateFlag==true)then
a.attrMap={}
a.replace_anger_skill=nil
a.morale=0
a.purpleGoldMorale=0
a:_calculateStarAttr()
a:_calculateBaseAttr()
a:_calculateGiftAttr()
a:_calculateUnionAttr()
a:_calculateAwakeAttr()
a:_calculateWashAttr()
a:_caculateGoldAttrAllMap()
a:_caculateDarkGoldAttrAllMap()
a:_caculatePurpleGoldAttrAllMap()
a:_caculateColorGoldAttrAllMap()
a:_caculateTrayGoldAttrAllMap()
a:_caculateGildGoldAttrAllMap()
if not a:_isTMMode()then
a:_caculateIronGoldAttrAllMap()
end
a:_caculatePillAttr()
a:_calculateGoldAttrsMap()
a:_calculateDarkGoldAttrsMap()
a:_calculatePurpleGoldAttrsMap()
a:_calculateColorGoldAttrsMap()
a:_calculateTrayGoldAttrsMap()
a:_calculateGildGoldAttrsMap()
if not a:_isTMMode()then
a:_calculateIronGoldAttrsMap()
end
a:_calculateSoulSkillStarSpecialAttr()
a:_calculateHeroStoryDressAttr()
a:_calculateAuraAttr()
a.calculateFlag=false
end
end
function _calculateBaseAttr(a)
local b=a.heroInfo["record"]
for c,d in pairs(b["base_attrs_map"])do
a:_addValue(c,d*a:getHeroBasicPerAdd(c))
end
for e,f in pairs(b["grow_attrs_map"])do
f=f*(a.heroInfo["level"]-1)
a:_addValue(e,f*a:getHeroBasicPerAdd(e))
end
for h,i in pairs(b["progress_attrs_map"])do
i=i*a.heroInfo["evolve_level"]
a:_addValue(h,i*a:getHeroBasicPerAdd(h))
end
for j,k in pairs(b["upgrade_base_attrs_map"])do
a:_addValue(j,k*a:getHeroBasicPerAdd(j))
end
for l,m in pairs(b["upgrade_grow_attrs_map"])do
m=m*a.heroInfo["upgrade_level"]
a:_addValue(l,m*a:getHeroBasicPerAdd(l))
end
for n,o in ipairs(b["awake_rank_up"])do
local p=o[1]
local q=o[2]*a.heroInfo["awake_rank"]
a:_addValue(p,q)
end
for r=1,(a.heroInfo["awake_level_attr_index"]or 0)do
local s=(b["awake_level_up"]or{})[r]
if type(s)=="table"then
local t,u=s[1],s[2]
a:_addValue(t,u)
end
end
for v=1,(a.heroInfo["gold_level_attr_index"]or 0)do
local w=(b["gold_data_id"]or{})[v]
local x=w and g.databaseManager.heroGoldUpReader:getRowById(w)
local y=(x and x["gold_attrs"])or{}
for z,A in pairs(y)do
a:_addValue(A[1],A[2])
end
end
for B=1,a.heroInfo["darkGold_level_attr_index"]do
local C=B
local D
if a.heroInfo.isProtagonist then
D=g.databaseManager.protagonistDarkGoldUpReader:getRowById(C)
else
D=g.databaseManager.heroDarkGoldUpReader:getRowById(C)
end
local E=D["gold_attrs"]or{}
for F,G in pairs(E)do
a:_addValue(G[1],G[2])
end
if not a:_isTMMode()then
a.morale=a.morale+D.morale
end
end
for H=1,a.heroInfo["purpleGold_level_attr_index"]do
local I=H
local J=g.databaseManager.heroPurpleGoldUpReader:getRowById(I)
local K=J["gold_attrs"]or{}
for L,M in pairs(K)do
a:_addValue(M[1],M[2])
end
if not a:_isTMMode()then
a.purpleGoldMorale=a.purpleGoldMorale+J.purpleGold_morale
end
end
for N=1,a.heroInfo["colorGold_level_attr_index"]do
local O=N
local P=g.databaseManager.heroColorGoldUpReader:getRowById(O)
local Q=P["colorGold_atts"]or{}
for R,S in pairs(Q)do
a:_addValue(S[1],S[2])
end
end
for T=1,a.heroInfo["trayGold_level_attr_index"]do
local U=T
local V=g.databaseManager.heroTrayGoldUpReader:getRowById(U)
local W=V["trayGold_atts"]or{}
for X,Y in pairs(W)do
a:_addValue(Y[1],Y[2])
end
end
for Z=1,a.heroInfo["gildGold_level_attr_index"]do
local aa=Z
local ab=g.databaseManager.heroGildGoldUpReader:getRowById(aa)
local ac=ab["gildGold_atts"]or{}
for ad,ae in pairs(ac)do
a:_addValue(ae[1],ae[2])
end
end
if not a:_isTMMode()then
for af=1,a.heroInfo["ironGold_level_attr_index"]do
local ag=af
local ah=g.databaseManager.heroIronGoldUpReader:getRowById(ag)
local ai=ah["ironGold_atts"]or{}
for aj,ak in pairs(ai)do
a:_addValue(ak[1],ak[2])
end
end
end
end
function _calculateGoldAttrsMap(a)
local b=a.heroInfo["record"]
a.gold_attrs_map={}
for c=1,(a.heroInfo["gold_level_attr_index"]or 0)do
local d=(b["gold_data_id"]or{})[c]
local e=d and g.databaseManager.heroGoldUpReader:getRowById(d)
local f=(e and e["gold_attrs"])or{}
for h,i in pairs(f)do
local j,k=i[1],i[2]
a.gold_attrs_map[j]=(a.gold_attrs_map[j]or 0)+k
end
end
end
function _calculateDarkGoldAttrsMap(a)
local b=a.heroInfo["record"]
a.darkGold_attrs_map={}
for c=1,a.heroInfo["darkGold_level_attr_index"]do
local d=c
local e
if a.heroInfo.isProtagonist then
e=g.databaseManager.protagonistDarkGoldUpReader:getRowById(d)
else
e=g.databaseManager.heroDarkGoldUpReader:getRowById(d)
end
local f=e["gold_attrs"]or{}
for h,i in pairs(f)do
local j,k=i[1],i[2]
a.darkGold_attrs_map[j]=(a.darkGold_attrs_map[j]or 0)+k
end
end
end
function getHeroBasicPerAdd(a,b)
return 1+a.heroInfo["starInfo"]:getBasicPerAdd(b)+a.heroInfo["heroWashInfo"]:getBasicPerAdd(b)
end
function _calculateGiftAttr(a)
for b,c in ipairsByKey(a.giftMap)do
if(a.heroInfo["evolve_level"]>=b)then
local d=g.databaseManager.herogiftReader:getRowById(c)
a:_giftChangeSkill(d)
for e,f in ipairs(d["attri_ids"])do
a:_addValue(f[1],f[2])
end
end
end
for h,i in ipairs(a.awake_giftMap)do
if(a.heroInfo["awake_rank"]>=h)then
local j=g.databaseManager.herogiftReader:getRowById(i)
a:_giftChangeSkill(j)
for k,l in ipairs(j["attri_ids"])do
a:_addValue(l[1],l[2])
end
end
end
for m,n in ipairs(a.upgrade_giftMap)do
if(a.heroInfo["upgrade_level"]>=m)then
local o=g.databaseManager.herogiftReader:getRowById(n)
a:_giftChangeSkill(o)
for p,q in ipairs(o["attri_ids"])do
a:_addValue(q[1],q[2])
end
end
end
for r,s in ipairs(a.gold_giftMap)do
if(a.heroInfo["gold_rank"]>=r)then
local t=g.databaseManager.herogiftReader:getRowById(s)
a:_giftChangeSkill(t)
for u,v in ipairs(t["attri_ids"])do
a:_addValue(v[1],v[2])
end
end
end
for w,x in ipairs(a.darkGold_giftMap)do
if(a.heroInfo["darkGold_rank"]>=w)then
local y=g.databaseManager.herogiftReader:getRowById(x)
a:_giftChangeSkill(y)
for z,A in ipairs(y["attri_ids"])do
a:_addValue(A[1],A[2])
end
end
end
for B,C in ipairs(a.purpleGold_giftMap)do
if(a.heroInfo["purpleGold_rank"]>=B)then
local D=g.databaseManager.herogiftReader:getRowById(C)
a:_giftChangeSkill(D)
for E,F in ipairs(D["attri_ids"])do
a:_addValue(F[1],F[2])
end
end
end
for G,H in ipairs(a.colorGold_giftMap)do
local I=g.databaseManager.herogiftReader:getRowById(H)
a:_giftChangeSkill(I)
for J,K in ipairs(I["attri_ids"])do
a:_addValue(K[1],K[2])
end
end
for L,M in ipairs(a.trayGold_giftMap)do
local N=g.databaseManager.herogiftReader:getRowById(M)
a:_giftChangeSkill(N)
for O,P in ipairs(N["attri_ids"])do
a:_addValue(P[1],P[2])
end
end
for Q,R in ipairs(a.gildGold_giftMap)do
local S=g.databaseManager.herogiftReader:getRowById(R)
a:_giftChangeSkill(S)
for T,U in ipairs(S["attri_ids"])do
a:_addValue(U[1],U[2])
end
end
if not a:_isTMMode()then
for V,W in ipairs(a.ironGold_giftMap)do
local X=g.databaseManager.herogiftReader:getRowById(W)
a:_giftChangeSkill(X)
for Y,Z in ipairs(X["attri_ids"])do
a:_addValue(Z[1],Z[2])
end
end
end
for aa,ab in ipairs(a.pill_giftMap)do
if(a.heroInfo["pill_rank"]>=aa)then
local ac=g.databaseManager.herogiftReader:getRowById(ab)
a:_giftChangeSkill(ac)
for ad,ae in ipairs(ac["attri_ids"])do
a:_addValue(ae[1],ae[2])
end
end
end
if a.heroInfo:isTrayGoldMax()then
local af=a.heroInfo.record.trayGold_gift1
local ag=g.databaseManager.herogiftReader:getRowById(af)
a:_giftChangeSkill(ag)
elseif a.heroInfo:isColorGoldMax()then
local ah=a.heroInfo.record.colorGold_gift1
local ai=g.databaseManager.herogiftReader:getRowById(ah)
a:_giftChangeSkill(ai)
end
if a.heroInfo:isGildGoldMax()then
local aj=a.heroInfo.record.gildGold_gift1
local ak=g.databaseManager.herogiftReader:getRowById(aj)
a:_giftChangeSkill(ak)
end
if not a:_isTMMode()and a.heroInfo:isIronGoldMax()then
local al=a.heroInfo.record.ironGold_gift1
local am=g.databaseManager.herogiftReader:getRowById(al)
a:_giftChangeSkill(am)
end
end
function _giftChangeSkill(a,b)
if(b["replace_common_skill"])then
a.replace_common_skill=b["replace_common_skill"]
end
if(b["replace_anger_skill"])then
a.replace_anger_skill=b["replace_anger_skill"]
end
end
function _calculateUnionAttr(a)
if(a.heroInfo.formationPos or a.heroInfo.buddyPos)then
local b=a.heroInfo:getUnionInfo()["union_arm_list"]
for c,d in ipairs(b)do
if(d["state"]==true)then
for e,f in ipairs(d["record"]["attributes"])do
a:_addValue(f[1],f[2])
end
end
end
b=a.heroInfo:getUnionInfo()["union_hero_list"]
for g,h in ipairs(b)do
if(h["state"]==true)then
for i,j in ipairs(h["record"]["attributes"])do
a:_addValue(j[1],j[2])
end
end
end
end
end
function _calculateWashAttr(a)
local b=a.heroInfo["heroWashInfo"]:getAttrMap()
for c,d in pairs(b)do
a:_addValue(c,d)
end
end
function _calculateSoulSkillStarSpecialAttr(a)
local b=a.heroInfo:getSoulSkillInfo()
if b then
local c=b.attrMapStarSpecial2 or{}
for d,e in pairs(c)do
a:_addValue(d,e)
end
end
end
function _calculateStarAttr(a)
local b=a.heroInfo["starInfo"]
if(b)then
local c=b:getAttrMap()
for d,e in pairs(c)do
a:_addValue(d,e)
end
end
end
function _calculateHeroStoryDressAttr(a)
if a.heroInfo["formationPos"]then
if a.heroInfo["record"].heroStory_dress_open==1 then
for b,c in ipairs(a.heroInfo["record"].heroStory_dress_id)do
local d=g.mainData.heroDressData._heroDressData[c].isHave
if(d)then
local e=g.databaseManager.heroDressReader:getRowById(c)
for f,h in pairs(e["dress_per_attr"])do
a:_addValue(h[1],h[2])
end
end
end
end
end
end
function _calculateEquipmentStoreAttr(a)if a.heroInfo["formationPos"]then end end
function _calculateAwakeAttr(a)
local b,c=a.heroInfo:isEnableAwakeArm()
if(b)then
local d=g.databaseManager.herogiftReader:getRowById(c)
for e,f in ipairs(d["attri_ids"])do
a:_addValue(f[1],f[2])
end
a:_giftChangeSkill(d)
end
end
function _caculateGoldAttrAllMap(a)
a.gold_attrAllMap={}
local b=a.heroInfo["record"]
for c=1,a.heroInfo["gold_level_attr_index"]do
local d=b["gold_data_id"][c]
local e=g.databaseManager.heroGoldUpReader:getRowById(d)
local f=e["gold_attrs_all"]or{}
for h,i in pairs(f)do
local j=a.gold_attrAllMap[i[1]]or 0
a.gold_attrAllMap[i[1]]=j+i[2]
end
end
end
function _caculateDarkGoldAttrAllMap(a)
a.darkGold_attrAllMap={}
local b=a.heroInfo["record"]
for c=1,a.heroInfo["darkGold_level_attr_index"]do
local d=c
local e
if a.heroInfo.isProtagonist then
e=g.databaseManager.protagonistDarkGoldUpReader:getRowById(d)
else
e=g.databaseManager.heroDarkGoldUpReader:getRowById(d)
end
local f=e["gold_attrs_all"]or{}
for h,i in pairs(f)do
local j=a.darkGold_attrAllMap[i[1]]or 0
a.darkGold_attrAllMap[i[1]]=j+i[2]
end
end
end
function _caculatePillAttr(a)
local b=a.heroInfo["record"]
for c=1,a.heroInfo["pill_level_index"]do
local d=b["pill_cost_id"][c]
local e=g.databaseManager.heroPillUpReader:getRowById(d)
for f,h in ipairs(e["cost_item"])do
local i=h[1]
local j=h[2]
local k=g.itemFactory:getRecord(i)
for l,m in ipairs(k["attr"])do
a:_addValue(m[1],m[2]*j)
end
end
for n,o in ipairs(e["level_attr"])do
local p=o[1]
local q=o[2]
a:_addValue(p,q)
end
end
for r,s in ipairs(a.heroInfo.addPills)do
local t=b["pill_cost_id"][a.heroInfo["pill_level_index"]+1]
local u=g.databaseManager.heroPillUpReader:getRowById(t)
local v=u["cost_item"][s]
local w=v[1]
local x=v[2]
local y=g.itemFactory:getRecord(w)
for z,A in ipairs(y["attr"])do
a:_addValue(A[1],A[2]*x)
end
end
end
function _calculateAuraAttr(a)
a.aura_attrAllMap={}
if a.heroInfo.formationPos then
local b=a.heroInfo:getAuraInfo()
for c,d in ipairs(b)do
local e=g.databaseManager.heroAuraReader:getRowById(d)
for f,h in ipairs(e["attributes"])do
local i=a.aura_attrAllMap[h[1]]or 0
a.aura_attrAllMap[h[1]]=i+h[2]
end
end
end
end
function getAuraAttrAllMap(a)
if(a.aura_attrAllMap==nil)then
a:_calculateAuraAttr()
end
return a.aura_attrAllMap
end
function _addValue(a,b,c)local d=a:_getValue(b)a.attrMap[b]=d+c end
_B(_M,"_getValue",1045)
function getAttr(a,b)
if(a.calculateFlag==true)then
a:_calculateAttr()
end
local c=a:_getValue(b)
return c
end
_B(_M,"_isTMMode",6) end end,true)
_R("game/struct/hero/HeroInfo",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)local _TierMixin=require("game.struct.item.TieredProgressionMixin")
UnionInfo=require("game.struct.hero.UnionInfo")StarInfo=require("game.struct.hero.StarInfo")HeroAttrInfo=require("game.struct.hero.HeroAttrInfo")
HeroWashInfo=require("game.struct.hero.HeroWashInfo")AttrCalculateUtil=require("game.modules.heroFormation.AttrCalculateUtil")
htid_old=nil record_old=nil record=nil hid=nil htid=nil level=nil exp=nil evolve_level=nil quality=nil
hero_star_pos=nil hero_star_level=nil star_pos=nil star_level=nil isProtagonist=nil _histroyExpInfo=nil
formationPos=nil partnerPos=nil buddyPos=nil isNew=nil attrList_add_all=nil va_fail_reward=nil
upgrade_level=nil va_use_wash=nil va_last_wash=nil is_lock=nil awake_rank=nil awake_level=nil
awake_level_index=nil awake_level_attr_index=nil is_awakeMax=nil gold_rank=nil gold_level=nil is_goldMax=nil
gold_level_index=nil gold_level_attr_index=nil gold_status=nil darkGold_rank=nil darkGold_level=nil
is_darkGoldMax=nil darkGold_level_index=nil darkGold_level_attr_index=nil purpleGold_rank=nil
purpleGold_level=nil is_purpleGoldMax=nil purpleGold_level_index=nil purpleGold_level_attr_index=nil
colorGold_rank=nil colorGold_level=nil is_colorGoldMax=nil colorGold_level_index=nil
colorGold_level_attr_index=nil trayGold_rank=nil trayGold_level=nil is_trayGoldMax=nil
trayGold_level_index=nil trayGold_level_attr_index=nil gildGold_rank=nil gildGold_level=nil
is_gildGoldMax=nil gildGold_level_index=nil gildGold_level_attr_index=nil ironGold_rank=nil
ironGold_level=nil is_ironGoldMax=nil ironGold_level_index=nil ironGold_level_attr_index=nil pill_rank=nil
pill_level=nil is_pillMax=nil pill_level_index=nil addPills=nil
function init(self,data)self.hid=data["hid"]self:_setHtid(data["htid"])self.dress_id=data["dress_id"]or 0
self.level=data["level"]self.exp=data["exp"]self.evolve_level=data["evolve_level"]self.va_fail_reward=self:cloneTable(data["va_fail_reward"])
self.upgrade_level=data["upgrade_level"]or 0 self.va_use_wash=data["va_use_wash"]or{}self.va_last_wash=data["va_last_wash"]or{}
self.va_wash_count=data["va_wash_count"]or{}self.is_lock=data["is_lock"]or 0 self:setAwakeRankAndLevel(data["awake_rank"]or 0,data["awake_level"]or 0)
self:setGoldRankAndLevel(data["gold_rank"]or 0,data["gold_level"]or 0)self.gold_status=data["gold_status"]or 0
self:setDarkGoldRankAndLevel(data["dark_gold_rank"]or 0,data["dark_gold_level"]or 0)self:setPurpleGoldRankAndLevel(data["purple_gold_rank"]or 0,data["purple_gold_level"]or 0)
self:setColorGoldRankAndLevel(data["color_gold_rank"]or 0,data["color_gold_level"]or 0)self:setColorGoldGifts(data["va_color_gold_gift"]or{})
self:setTrayGoldRankAndLevel(data["nirvana_gold_rank"]or 0,data["nirvana_gold_level"]or 0)self:setTrayGoldGifts(data["va_nirvana_gold_gift"]or{})
self:setGildGoldRankAndLevel(data["gild_gold_rank"]or 0,data["gild_gold_level"]or 0)self:setGildGoldGifts(data["va_gild_gold_gift"]or{})
self:setIronGoldRankAndLevel(data["iron_gold_rank"]or 0,data["iron_gold_level"]or 0)self:setIronGoldGifts(data["va_iron_gold_gift"]or{})
self:setPillRankAndLevel(data["hero_pill_rank"]or 0,data["hero_pill_level"]or 0)self.addPills=data["va_inlay"]or{}
self._histroyExpInfo={}self:_initProtagonist()self:_saveHistroyExpInfo()self:initStarInfo()self:setStarLevel(data["hero_star_pos"]or 0,data["hero_star_level"]or 1)
self:initHeroWashInfo()self:initAttrInfo()self:initUnionInfo()self:updateRecommendFc()end
function cloneTable(self,t)local temp={}if type(t)~="table"then return temp end for k,v in pairs(t)do
temp[k]=v end return temp end
function initHeroWashInfo(self)self.heroWashInfo=(self.HeroWashInfo or HeroWashInfo):new()self.heroWashInfo:init(self)
end function initAttrInfo(self)self.heroAttrInfo=(self.HeroAttrInfo or HeroAttrInfo):new()self.heroAttrInfo:init(self)
end function initStarInfo(self)if(self.record["hero_destiny_ids"])then self.starInfo=(self.StarInfo or StarInfo):new()
self.starInfo:init(self)end end
function initUnionInfo(self)self.unionInfo=(self.UnionInfo or UnionInfo):new()self.unionInfo:init(self.record,self:getName())
end function unionInfoInitState(self)self.unionInfo:initState(self.formationPos)end
function getUnionInfo(self)return self.unionInfo end
function getUnionNum(self)local num=#self.record["union_hero_id"]+#self.record["union_arm_id"]return num
end function _setHtid(self,htid)self.htid_old=self.htid self.record_old=self.record self.htid=htid self.record=g.databaseManager.heroReader:getRowById(self.htid)
self.quality=self.record["init_quality"]end
function getQuality(self)local max=g.databaseManager.currentConfigReader:getConfig()["current_quality_max"]
return math.min(self.quality,max)end
function getName(self)if(self.isProtagonist)then return g.mainData.userdata.uname elseif(self.is_darkGoldMax)then
return self.record["name"]elseif(self.is_goldMax)then return self.record["name"]elseif(self.is_awakeChange)then
return self.record["awake_name"]else return self.record["name"]end end
function getLihuiId(self)if(self.isProtagonist and g.mainData.userdata.dress_id)then local record=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
if record and record["lihui_id"]then return record["lihui_id"][self.record.sex]end end if(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
if record then return record["lh_id"]end end if(self.is_darkGoldMax)then return self.record["lh_id"]elseif(self.is_goldMax)then return self.record["lh_id"]elseif(self.is_awakeChange)then return self.record["awake_lh_id"]else return self.record["lh_id"]
end end function getMotionId(self)if(self.isProtagonist and g.mainData.userdata.dress_id)then local record=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
if record and record["model"]then return record["model"][self.record.sex]end end if(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
if record then return record["motion_id"]end end if self.is_darkGoldMax then return self.record["motion_id"]elseif self.is_goldMax then return self.record["motion_id"]elseif(self.is_awakeChange)then return self.record["awake_motion_id"]else
return self.record["motion_id"]end end
function getIsDress(self)if(self.isProtagonist and g.mainData.userdata.dress_id)then return true elseif(self.dress_id>0)then
return true end return false end
function getPictureOffsetId(self)if(self.isProtagonist and g.mainData.userdata.dress_id)then local record=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
if record and record["picture_offset_id"]then return record["picture_offset_id"][self.record.sex]end end return self.record["picture_offset_id"]end
function getHeadPic(self)if(self.isProtagonist and g.mainData.userdata.dress_id)then local record=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
if record and record["head_pic"]then return record["head_pic"][self.record.sex]end end if(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
if record then return record["head_pic"]end end if self.is_darkGoldMax then return self.record["head_pic"]elseif self.is_goldMax then
return self.record["head_pic"]elseif(self.is_awakeChange)then return self.record["awake_head_pic"]else
return self.record["head_pic"]end end
function getNameWitheEvolveLevel(self)local level=" "if(self.evolve_level>0)then level=string.format("+%s",self.evolve_level)
end return string.format("%s %s",self:getName(),level)end
function _initProtagonist(self)self.isProtagonist=(self.record["isProtagonist"]==1)if(self.isProtagonist)then
local levelMax=g.mainData.userdata.levelMax g.mainData.userdata.levelMax_exp=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(self.record["exp_id"],levelMax)
end end function getSkillLevel(self,id)return 1 end
function getCommonSkill(self)local com_atk=self.record["com_atk"]if self.is_darkGoldMax then com_atk=self.record["com_atk"]
elseif self.is_goldMax then com_atk=self.record["com_atk"]elseif self.is_awakeChange and self.record["awake_com_atk"]then
com_atk=self.record["awake_com_atk"]end local id=self.heroAttrInfo["replace_common_skill"]or com_atk
local level=1 return id,level end
function getAngrySkill(self)local angry_atk=self.record["angry_atk"]if self.is_darkGoldMax then angry_atk=self.record["angry_atk"]
elseif self.is_goldMax then angry_atk=self.record["angry_atk"]elseif self.is_awakeChange and self.record["awake_angry_atk"]then
angry_atk=self.record["awake_angry_atk"]end local id=self.heroAttrInfo["replace_anger_skill"]or angry_atk
local level=1 if(self.isProtagonist)then local angrySkill=g.mainData.starSoulData:getAngrySkillId()id=angrySkill or id
end local jointSkillItem=g.mainData.jointSkillData:getJointSkillItem(self.htid)if jointSkillItem and not self.is_darkGoldMax then
local skill_id=jointSkillItem:getCurrentSkillId()if skill_id then id=skill_id end end return id,level end
function _getValue(self,map,key)return map[key]or 0 end
function getAttr(self,key)return self.heroAttrInfo:getAttr(key)end
function getAttr_nextLv(self,key)local add=self:_getValue(self["record"]["grow_attrs_map"],key)return self:getAttr(key)+add
end function getAttr_nextEvolve(self,key)local add=self:_getValue(self["record"]["progress_attrs_map"],key)
return self:getAttr(key)+add end
function getAttr_newHero(self,key,record)local attr_hero=self:_getValue(record["base_attrs_map"],key)+self:_getValue(record["grow_attrs_map"],key)*(self.level-1)
+self:_getValue(record["progress_attrs_map"],key)*self.evolve_level local value=attr_hero local add=self:_getValue(record["grow_attrs_map"],key)
return math.floor(value+add)end
function setDressId(self,id)self.dress_id=id end
function setStarLevel(self,pos,level)self.hero_star_pos=pos self.hero_star_level=level self.star_pos=pos
self.star_level=level-1 if(self.star_pos==8)then self.star_pos=0 self.star_level=self.star_level+1 end if(self.starInfo)then
self.starInfo:setCalculateFlag()end if(self.heroAttrInfo)then self.heroAttrInfo:setCalculateFlag()end end
function astrolabeChangeHtid(self,data)if(self.isProtagonist==false)then Logger.showFatal("astrolabeChangeHtid,不是主角")
end local temp={}for _,info in ipairs(data)do temp[info[1]]=info[2]end local htid=temp[self.htid]if(htid==nil)then
Logger.showFatal("astrolabeChangeHtid,更改id错误")end self:_setHtid(htid)g.mainData.userdata:setUtid(htid)
self:initAttrInfo()self:initUnionInfo()self:unionInfoInitState()if(self.formationPos)then g.mainData.heroFormationData:updateUnionMap()
end end function transferSexChangeHtid(self,htid)if(self.isProtagonist==false)then Logger.showFatal("transferSexChangeHtid,不是主角")
end self:_setHtid(htid)g.mainData.userdata:setUtid(htid)self:setColorGoldGifts({})self.heroAttrInfo:updateColorGoldGiftMap()
self:setTrayGoldGifts({})self.heroAttrInfo:updateTrayGoldGiftMap()self:setGildGoldGifts({})self.heroAttrInfo:updateGildGoldGiftMap()
self:setIronGoldGifts({})self.heroAttrInfo:updateIronGoldGiftMap()self.heroAttrInfo:setCalculateFlag()
self:initUnionInfo()self:unionInfoInitState()if(self.formationPos)then g.mainData.heroFormationData:updateUnionMap()
end self.heroAttrInfo:setCalculateFlag()g.mainData.userdata:updateFc()end
function swapChangeHtid(self,htid)if(self.isProtagonist)then Logger.showFatal("swapChangeHtid,不能为主角")end
self.dress_id=0 self:_setHtid(htid)self:initAttrInfo()self:initUnionInfo()self:unionInfoInitState()end
function setEvolveLevel(self,value,htid)self.evolve_level=value if(htid)then self:_setHtid(htid)end self.heroAttrInfo:setCalculateFlag()
if(self.formationPos)then g.mainData.heroFormationData:calculateAttrGiftAddAll()end end
function updateLevel(self,level,exp_add)self:_saveHistroyExpInfo()self.level=level self.exp=self.exp+exp_add
self.heroAttrInfo:setCalculateFlag()self:updateRecommendFc()if(self.partnerPos)then g.mainData.heroFormationData:setEncourageInfoCalculateFlag()
end if(self.formationPos)then sendNotification(g.noteConst.FORMATION_HERO_LEVEL_UP)end end
function addExp(self,exp)if(self.level==g.mainData.userdata.levelMax)then return end self:_saveHistroyExpInfo()
self.exp=self.exp+exp self:_calculateNewLevel(self.exp)self.heroAttrInfo:setCalculateFlag()self:updateRecommendFc()
if(self.partnerPos)then g.mainData.heroFormationData:setEncourageInfoCalculateFlag()end end
function _calculateNewLevel(self,totalExp)local newLevel=g.databaseManager.levelUpExpReader:getLevelByTotalExp(totalExp,self.level,self.record["exp_id"])
if(newLevel>=g.mainData.userdata.levelMax)then newLevel=g.mainData.userdata.levelMax self.exp=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(self.record["exp_id"],newLevel)
end if(self.isProtagonist)then g.mainData.userdata:setExp(self.exp)end if(newLevel>self.level)then self.level=newLevel
if(self.isProtagonist)then g.mainData.userdata:setLevel(newLevel)end if(self.formationPos)then
sendNotification(g.noteConst.FORMATION_HERO_LEVEL_UP)end end end
function getExpInfo(self)local id=self.record["exp_id"]local level=self.level local currentLv_total_exp=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(id,level)
local currentLv_exp=math.max(0,(self.exp or 0)-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(id,level))
return level,currentLv_exp,currentLv_total_exp end
function getLevelTotalExp(self,level)return g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(self.record["exp_id"],level)
end function _saveHistroyExpInfo(self)local info=self._histroyExpInfo info[1],info[2],info[3]=self:getExpInfo()
end function getHistoryExpInfo(self)local info=self._histroyExpInfo return info[1],info[2],info[3]end
function isCanProgress(self)return#self.record["progress_id"]>0 end
function getProgressId(self)local index=self.evolve_level+1 return self.record["progress_id"][index]end
function getNextGift(self)return self.heroAttrInfo.giftMap[self.evolve_level+1]end
function isLvUpOpenProgress(self)if(self:isProgressMax())then return false end local progress_record=g.databaseManager.heroProgressReader:getRowById(self:getProgressId())
if(self["level"]<progress_record["require_hero_lv"])then return false end return true end
function levelLimit(self)return g.mainData.userdata.hero_levelMax end
function isProgressMax(self)return self["evolve_level"]>=#self.record["progress_id"]end
function isProgressCost(self)if(self:isHaveStar())then return false end if(self:isHaveProgress())then return false end
if(self:isHaveStrength())then return false end if(self.formationPos)then return false end if(self.partnerPos)then return false end
if(self.buddyPos)then return false end if(self:isHaveWash())then return false end return true end
function isOnFormation(self)if(self.formationPos)then return true end if(self.partnerPos)then return true end
if(self.buddyPos)then return true end return false end
function getShowBaseAttr(self)return self.record["show_base_attr"]end
function bindFormationPos(self,pos)if(self.formationPos~=nil)then Logger.showFatal("bindFormationPos 武将还没有解绑")
return end g.mainData.heroFormationData:getMoraleCalculateData():setDirty()self.formationPos=pos self:unionInfoInitState()
end function unbindFormationPos(self)if(self.formationPos==nil)then Logger.showFatal("unFormationPos 武将还没有绑定")
return end g.mainData.heroFormationData:getMoraleCalculateData():setDirty()self.formationPos=nil end
function bindPartnerPos(self,pos)if(self.partnerPos~=nil)then Logger.showFatal("bindPartnerPos 武将还没有解绑")
return end self.partnerPos=pos self:unionInfoInitState()end
function unbindPartnerPos(self)if(self.partnerPos==nil)then Logger.showFatal("unbindPartnerPos 武将还没有绑定")
return end self.partnerPos=nil end
function bindBuddyPos(self,pos)if(self.buddyPos~=nil)then Logger.showFatal("bindBuddyPos 武将还没有解绑")return
end self.buddyPos=pos self:unionInfoInitState()end
function unbindBuddyPos(self)if(self.buddyPos==nil)then Logger.showFatal("unbindBuddyPos 武将还没有绑定")return
end self.buddyPos=nil end function getArmInfo(self)local armInfo=nil if(self.formationPos)then armInfo=g.mainData.heroFormationData:getArmInfo(self.formationPos)
end return armInfo end function getSpiritInfo(self)local spiritInfo=nil if(self.formationPos)then
spiritInfo=g.mainData.heroFormationData:getSpiritInfo(self.formationPos)end return spiritInfo end
function getYanWuInfo(self)local yanWuInfo=nil if(self.formationPos)then yanWuInfo=g.mainData.heroFormationData:getYanWuInfo(self.formationPos)
end return yanWuInfo end function getSoulStoneInfo(self)local soulStone=nil if(self.formationPos)then
soulStone=g.mainData.heroFormationData:getSoulStoneInfo(self.formationPos)end return soulStone end
function getSoulJadeInfo(self)local soulJade=nil if(self.formationPos)then soulJade=g.mainData.heroFormationData:getSoulJadeInfo(self.formationPos)
end return soulJade end function getSkinInfo(self)local skinInfo=nil if(self.formationPos)then skinInfo=g.mainData.heroFormationData:getSkinInfo(self.formationPos)
end return skinInfo end function getBingFuInfo(self)if(self.formationPos)then return g.mainData.heroFormationData:getBingFuInfo(self.formationPos)
end end function getBingShuInfo(self)if(self.formationPos)then return g.mainData.heroFormationData:getBingShuInfo(self.formationPos)
end end function getJobSkillInfo(self)if(self.formationPos)then return g.mainData.heroFormationData:getJobSkillInfo(self.formationPos)
end end function getBrochureInfo(self)if(self.formationPos)then return g.mainData.heroFormationData:getBrochureInfo(self.formationPos)
end end function getSoulSkillInfo(self)local soulSkillInfo=nil if(self.formationPos)then soulSkillInfo=g.mainData.heroFormationData:getSoulSkillInfo(self.formationPos)
end return soulSkillInfo end function isEnableAwakeArm(self)local armInfo=self:getArmInfo()if(armInfo==nil)then
return false end local arm=armInfo:getArm(7)if(arm==nil)then return false end local arm_id=self.record["awake_arm"][1]
local gift=self:getAwakeArmGift()local id,level=gift[1],gift[2]local result=false for k,v in ipairs(self.record["awake_arm"])do
if v==arm["dbItem"]["id"]then result=true end end return(result and arm["progress_level"]>=level),id end
function getAwakeArmGift(self)if(self.is_awakeChange and next(self.record["awake_awake_gift"]))then
return self.record["awake_awake_gift"]end return self.record["awake_gift"]end
function isHaveStrength(self)return self.level>1 or self.exp>0 end
function isHaveProgress(self)return self.evolve_level>0 end
function isHaveStar(self)return self.star_pos>0 or self.star_level>0 end
function isHaveWash(self)for _,id in pairs(self.va_use_wash)do if(id>0)then return true end end return false
end function reborn(self)self.level=1 self.exp=0 self.evolve_level=0 self:setStarLevel(0,1)self["va_fail_reward"]={}
end function getDefaultSound(self)if(self.isProtagonist and g.mainData.userdata.dress_id)then local record=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
local id=record["default_sound"][self.record.sex]if(id)then return id end elseif(self.dress_id>0)then
local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)return self:_getRandomId(record["default_sound"])
end return self:_getRandomId(self.record["default_sound"])end
function _getRandomId(self,list)local len=#list if(len>0)then local index=math.random(1,len)return list[index]
end end function updateRecommendFc(self)local level,fc=nil for _,info in ipairs(self.record["recommend_fightNum"])do
level,fc=info[1],info[2]if(level>self.level)then break end end self.recommendFc=fc end
function getRecommendFc(self)return self.recommendFc end
function getFc(self)return math.floor((self.AttrCalculateUtil or AttrCalculateUtil):getFc(self)/10000)end
function addStarFailReward(self,list)for _,data in ipairs(list)do local info=nil for _,v in ipairs(self.va_fail_reward)do
if(v[1]==data[1]and v[2]==data[2])then info=v break end end if(info)then info[3]=info[3]+data[3]else info={}
for k,v in pairs(data)do info[k]=v end table.insert(self.va_fail_reward,info)end end end
function getPetItem(self)local item=nil if(self.formationPos)then local armInfo=g.mainData.heroFormationData:getArmInfo(self.formationPos)
item=armInfo:getArm(8)end return item end
function isUpgradeMax(self)return self.upgrade_level>=#self["record"]["hero_upgrade_ids"]end
function getNextUpgradeGift(self)return self.heroAttrInfo.upgrade_giftMap[self.upgrade_level+1],self.upgrade_level+1
end function _markWashDirty(self)self.heroWashInfo:setCalculateFlag()end
function _syncJointSkillState(self)g.mainData.jointSkillData:updateJointSkillState()end
function setUpgradeLevel(self,level)self.upgrade_level=level self:_markWashDirty()self.heroAttrInfo:setCalculateFlag()
if(self.formationPos)then g.mainData.heroFormationData:calculateAttrGiftAddAll()end end
function upgradeChangeHtid(self,htid)g.mainData.herosData:updateHtidMap(htid,1)g.mainData.herosData:updateHtidMap(self.htid,-1)
self.upgrade_level=0 self:_setHtid(htid)self:initAttrInfo()self:initUnionInfo()self:unionInfoInitState()
end function getUnUpgradeHtid(self)return self.record["unupgrade_hero_id"]end
function upgradeReborn(self,no_hero_destiny,evolve_level)self.upgrade_level=0 self:setAwakeRankAndLevel(0,0)
self:setGoldRankAndLevel(0,0)self:setPillRankAndLevel(0,0)self:clearPills()if not no_hero_destiny then
self:setStarLevel(0,1)self["va_fail_reward"]={}end self:_markWashDirty()self.heroAttrInfo:setCalculateFlag()
self:initUnionInfo()self:unionInfoInitState()if(evolve_level)then self.evolve_level=evolve_level end if(self.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()end if(self.isProtagonist)then g.mainData.userdata:updateFc()
end end function resetHeroPill(self)self:setPillRankAndLevel(0,0)self:clearPills()self:_markWashDirty()
self.heroAttrInfo:setCalculateFlag()self:initUnionInfo()self:unionInfoInitState()if(self.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()end end
function isUpgrade(self)local isUpgradeFlag=false if self.record["unupgrade_hero_id"]then isUpgradeFlag=true
end if self.upgrade_level>0 then isUpgradeFlag=true end return isUpgradeFlag end
function setWashId(self,index,id)self.va_use_wash[index]=id self:_markWashDirty()self.heroAttrInfo:setCalculateFlag()
end function getWashId(self,index)if(self.va_use_wash[index]and self.va_use_wash[index]>0)then return self.va_use_wash[index]
end end function saveWashId(self,index)local id=self.va_last_wash[index]self.va_use_wash[index]=id self.va_last_wash[index]=nil
self:_markWashDirty()self.heroAttrInfo:setCalculateFlag()end
function getLastWashId(self,index)if(self.va_last_wash[index]and self.va_last_wash[index]>0)then return self.va_last_wash[index]
end end function setLastWashId(self,index,id)self.va_last_wash[index]=id end
function isWashAttrOpen(self,index)if index<=2 then return self.quality>=6 and(self.upgrade_level>=g.mainData.userdata.hero_wash_open[index])
elseif index==3 then return self.quality>=8 elseif index==4 then return self.quality>=9 else return false
end end function getIsLock(self)return self.is_lock==1 end
function getWashCount(self,index)return self.va_wash_count[index]or 0 end
function addWashCount(self,index)local count=self.va_wash_count[index]or 0 self.va_wash_count[index]=count+1
end function getArmUnionIndex(self,union_id)return self.unionInfo.union_arm_index_map[union_id]end
function setAwakeRankAndLevel(self,rank,level)rank=tonumber(rank)or 0 level=tonumber(level)or 0 self.awake_rank=rank
self.awake_level=level local curCfg=(g.mainData and g.mainData.userdata and g.mainData.userdata.currentConfig)
or(g.databaseManager and g.databaseManager.currentConfigReader and g.databaseManager.currentConfigReader:getConfig())
or{}local awake_rank_level=type(curCfg["awake_rank_level"])=="table"and curCfg["awake_rank_level"]or{5,10}
local awake_change_level=tonumber(curCfg["awake_change_level"])or 5 self.awake_level_index=rank*awake_rank_level[2]+level
self.is_awakeMax=self.awake_rank>=awake_rank_level[1]self.awake_level_attr_index=rank*(awake_rank_level[2]-1)+level
self.is_awakeChange=self.awake_rank>=awake_change_level end
function awakeLevelUp(self)local rank,level=self:getNextAwakeRankAndLevel()self:setAwakeRankAndLevel(rank,level)
self.heroAttrInfo:setCalculateFlag()if(self.formationPos)then g.mainData.heroFormationData:calculateAttrGiftAddAll()
end end function getAwakeRankAndLevel(self)return self.awake_rank,self.awake_level end
function getNextAwakeRankAndLevel(self)local awake_rank_level=g.mainData.userdata.currentConfig["awake_rank_level"]
local level_new=self.awake_level+1 local rank_new=self.awake_rank if(level_new>=awake_rank_level[2])then
level_new=0 rank_new=self.awake_rank+1 end return rank_new,level_new end
function getAwakeLimit(self)local index=self.awake_level_index+1 return self.record["awake_limit"][index]
end function isAwakeLimit(self)local awakeLimit=self:getAwakeLimit()if(awakeLimit)then return awakeLimit[1]>self.evolve_level or awakeLimit[2]>self.level
end return false end function getNextAwakeGift(self)return self.heroAttrInfo.awake_giftMap[self.awake_rank+1],self.awake_rank+1
end function getAwakeGift(self)return self.heroAttrInfo.awake_giftMap[self.awake_rank],self.awake_rank
end function isAwakeMax(self)return self.is_awakeMax end
function isAwaked(self)return self.awake_level>0 or self.awake_rank>0 end
function isCanAwake(self)return g.mainData.userdata:isOpenHeroAwake()and self["record"]["hero_awake_open"]==1 and self["quality"]>=6
end function getTitle(self)if(self.isProtagonist)then return g.mainData.playerTitleData:getMyTitle(1)else
return g.mainData.heroTitleData:getEquipData(1,self["record"]["prototype"])end end
function getUnGoldHtid(self)return self["record"]["awake_id"]end _TierMixin.defSetHeroRankAndLevel(_M,"Gold","gold","hero_gold_number")
_TierMixin.defSetHeroRankAndLevel(_M,"DarkGold","darkGold","hero_darkGold_number")_TierMixin.defSetHeroRankAndLevel(_M,"PurpleGold","purpleGold","hero_purpleGold_number")
_TierMixin.defSetHeroRankAndLevel(_M,"ColorGold","colorGold","hero_colorGold_number")_TierMixin.defSetHeroRankAndLevel(_M,"TrayGold","trayGold","hero_trayGold_number")
_TierMixin.defSetHeroRankAndLevel(_M,"GildGold","gildGold","hero_gildGold_number")_TierMixin.defSetHeroRankAndLevel(_M,"IronGold","ironGold","hero_ironGold_number")
function setPillRankAndLevel(self,rank,level)self.pill_rank=rank or 0 self.pill_level=level or 0 local pill_rank_level=g.mainData.userdata and g.mainData.userdata.currentConfig and g.mainData.userdata.currentConfig["pill_number"]
if type(pill_rank_level)=="table"and pill_rank_level[1]and pill_rank_level[2]then self.is_pillMax=self.pill_rank>=pill_rank_level[1]self.pill_level_index=self.pill_rank*pill_rank_level[2]+self.pill_level else self.is_pillMax=false self.pill_level_index=0 end end
_TierMixin.defHeroReborn(_M,"Gold","gold","awake_id","clearHeroGoldAttrAddAll",{resetGoldStatus=true,notifyHeroChange=true})
_TierMixin.defHeroReborn(_M,"DarkGold","darkGold","darkGold_beforeId","clearHeroDarkGoldAttrAddAll",{markWash=true,markMorale=true,notifyHeroChange=true,updateUnionMap=true})
_TierMixin.defHeroReborn(_M,"PurpleGold","purpleGold","hero_purpleGold_beforeId","clearHeroPurpleGoldAttrAddAll",{markWash=true,updateUnionMap=true})
_TierMixin.defHeroReborn(_M,"ColorGold","colorGold","hero_colorGold_beforeId","clearHeroColorGoldAttrAddAll",{clearGifts=true,markWash=true,updateGiftMap=true,updateUnionMap=true})
_TierMixin.defHeroReborn(_M,"TrayGold","trayGold","hero_trayGold_beforeId","clearHeroTrayGoldAttrAddAll",{clearGifts=true,markWash=true,updateGiftMap=true,updateUnionMap=true,recalcAllMap=true})
_TierMixin.defHeroReborn(_M,"GildGold","gildGold","hero_gildGold_beforeId","clearHeroGildGoldAttrAddAll",{clearGifts=true,markWash=true,updateGiftMap=true,updateUnionMap=true,recalcAllMap=true})
_TierMixin.defHeroReborn(_M,"IronGold","ironGold","hero_ironGold_beforeId","clearHeroIronGoldAttrAddAll",{clearGifts=true,markWash=true,updateGiftMap=true,updateUnionMap=true,recalcAllMap=true})
_TierMixin.defHeroChangeHtid(_M,"gold")_TierMixin.defHeroChangeHtid(_M,"darkGold")_TierMixin.defHeroChangeHtid(_M,"purpleGold")
_TierMixin.defHeroChangeHtid(_M,"colorGold")_TierMixin.defHeroChangeHtid(_M,"trayGold")_TierMixin.defHeroChangeHtid(_M,"gildGold")
_TierMixin.defHeroChangeHtid(_M,"ironGold")_TierMixin.defHeroLevelUp(_M,"Gold","gold","gold_id","clearHeroGoldAttrAddAll",false,true,false)
_TierMixin.defHeroLevelUp(_M,"DarkGold","darkGold","darkGold_id","clearHeroDarkGoldAttrAddAll",true,false,true)
_TierMixin.defHeroLevelUp(_M,"PurpleGold","purpleGold","purpleGold_id","clearHeroPurpleGoldAttrAddAll",true,false,true)
_TierMixin.defHeroLevelUp(_M,"ColorGold","colorGold","colorGold_id","clearHeroColorGoldAttrAddAll",true,false,false)
_TierMixin.defHeroLevelUp(_M,"TrayGold","trayGold","trayGold_id","clearHeroTrayGoldAttrAddAll",true,false,false)
_TierMixin.defHeroLevelUp(_M,"GildGold","gildGold","gildGold_id","clearHeroGildGoldAttrAddAll",true,false,false)
_TierMixin.defHeroLevelUp(_M,"IronGold","ironGold","ironGold_id","clearHeroIronGoldAttrAddAll",true,false,false)
_TierMixin.defGetRankOnly(_M,"Gold","gold")_TierMixin.defGetRankOnly(_M,"DarkGold","darkGold")_TierMixin.defGetRankOnly(_M,"PurpleGold","purpleGold")
_TierMixin.defGetRankOnly(_M,"ColorGold","colorGold")_TierMixin.defGetRankOnly(_M,"TrayGold","trayGold")
_TierMixin.defGetRankOnly(_M,"GildGold","gildGold")_TierMixin.defGetRankOnly(_M,"IronGold","ironGold")
_TierMixin.defNextRankAndLevel(_M,"Gold","gold","hero_gold_number")_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","hero_darkGold_number")
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","hero_purpleGold_number")_TierMixin.defNextRankAndLevel(_M,"ColorGold","colorGold","hero_colorGold_number")
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","hero_trayGold_number")_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","hero_gildGold_number")
_TierMixin.defNextRankAndLevel(_M,"IronGold","ironGold","hero_ironGold_number")
function getNextDarkGoldGift(self)return self.heroAttrInfo.darkGold_giftMap[self.darkGold_rank+1],self.darkGold_rank+1
end function getNextPurpleGoldGift(self)return self.heroAttrInfo.purpleGold_giftMap[self.purpleGold_rank+1],self.purpleGold_rank+1
end function getDarkGoldGift(self)return self.heroAttrInfo.darkGold_giftMap[self.darkGold_rank],self.darkGold_rank
end function getPurpleGoldGift(self)return self.heroAttrInfo.purpleGold_giftMap[self.purpleGold_rank],self.purpleGold_rank
end _TierMixin.defIsMaxOnly(_M,"Gold","gold")_TierMixin.defIsMaxOnly(_M,"DarkGold","darkGold")_TierMixin.defIsMaxOnly(_M,"PurpleGold","purpleGold")
_TierMixin.defIsMaxOnly(_M,"ColorGold","colorGold")_TierMixin.defIsMaxOnly(_M,"TrayGold","trayGold")
_TierMixin.defIsMaxOnly(_M,"GildGold","gildGold")_TierMixin.defIsMaxOnly(_M,"IronGold","ironGold")
_TierMixin.defIsUp(_M,"Gold","gold",false)_TierMixin.defIsUp(_M,"DarkGold","darkGold",false)_TierMixin.defIsUp(_M,"PurpleGold","purpleGold",false)
_TierMixin.defIsUp(_M,"ColorGold","colorGold",false)_TierMixin.defIsAddGift(_M,"ColorGold","colorGold")
_TierMixin.defIsUp(_M,"TrayGold","trayGold",false)_TierMixin.defIsUp(_M,"GildGold","gildGold",false)
_TierMixin.defIsUp(_M,"IronGold","ironGold",false)_TierMixin.defIsAddGift(_M,"TrayGold","trayGold")
_TierMixin.defIsAddGift(_M,"GildGold","gildGold")_TierMixin.defIsAddGift(_M,"IronGold","ironGold")
_TierMixin.defIsCanUp(_M,"Gold","NODE_121","record","hero_gold_open")_TierMixin.defIsCanUp(_M,"DarkGold","NODE_136","record","hero_darkGold_open")
_TierMixin.defIsCanUp(_M,"PurpleGold","NODE_156","record","hero_purpleGold_open")_TierMixin.defIsCanUp(_M,"ColorGold","NODE_187","record","hero_colorGold_open")
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_217","record","hero_trayGold_open")_TierMixin.defIsCanUp(_M,"GildGold","NODE_245","record","hero_gildGold_open")
_TierMixin.defIsCanUp(_M,"IronGold","NODE_275","record","hero_ironGold_open")
function getNextGoldGift(self)return self.heroAttrInfo.gold_giftMap[self.gold_rank+1],self.gold_rank+1
end function getGoldGift(self)return self.heroAttrInfo.gold_giftMap[self.gold_rank],self.gold_rank end
function getMorale(self)self.heroAttrInfo:_calculateAttr()return self.heroAttrInfo.morale or-9999999 end
function getPurpleGoldMorale(self)self.heroAttrInfo:_calculateAttr()return self.heroAttrInfo.purpleGoldMorale or-9999999
end function getMaxMorale(self)local result=0 local hero_darkGold_open=self["record"]["hero_darkGold_open"]
if hero_darkGold_open and hero_darkGold_open==1 then local darkGoldNum=g.mainData.userdata.currentConfig.hero_darkGold_number
local reader if self.isProtagonist then reader=g.databaseManager.protagonistDarkGoldUpReader else reader=g.databaseManager.heroDarkGoldUpReader
end local darkGoldMorale=0 for i=1,darkGoldNum[1]*darkGoldNum[2]do darkGoldMorale=darkGoldMorale+reader:getRowById(i).morale
end result=result+darkGoldMorale end return result end
function getMaxPurpleGoldMorale(self)local result=0 local hero_purpleGold_open=self["record"]["hero_purpleGold_open"]
if hero_purpleGold_open and hero_purpleGold_open==1 then local purpleGoldNum=g.mainData.userdata.currentConfig.hero_purpleGold_number
local reader=g.databaseManager.heroPurpleGoldUpReader local purpleGoldMorale=0 for i=1,purpleGoldNum[1]*purpleGoldNum[2]do
purpleGoldMorale=purpleGoldMorale+reader:getRowById(i).purpleGold_morale end result=result+purpleGoldMorale
end return result end function getPillRankAndLevel(self)return self.pill_rank,self.pill_level end
function isCanUpPill(self)if#self.record["pill_cost_id"]==0 then return false end if self.level>=g.databaseManager.currentConfigReader:getPillOpenLevel()then
return true else return false end end
function isPillMax(self)return self.is_pillMax end
function getPillGift(self)return self.heroAttrInfo.pill_giftMap[self.pill_rank],self.pill_rank end
function getNextPillGift(self)return self.heroAttrInfo.pill_giftMap[self.pill_rank+1],self.pill_rank+1
end function checkPillByPos(self,pos)for _,has_pos in ipairs(self.addPills)do if pos==has_pos then return true
end end return false end function addPill(self,pos)table.insert(self.addPills,pos)self.heroAttrInfo:setCalculateFlag()
end function clearPills(self)self.addPills={}end
function isPillRankUpState(self)if self:isPillMax()then return false else local pill_rank_level=g.mainData.userdata.currentConfig["pill_number"]
return(self.pill_level+1)>=pill_rank_level[2]end end
function getNextPillRankAndLevel(self)local pill_rank_level=g.mainData.userdata.currentConfig["pill_number"]
local level_new=self.pill_level+1 local rank_new=self.pill_rank if(level_new>=pill_rank_level[2])then
level_new=0 rank_new=self.pill_rank+1 end return rank_new,level_new end
function heroPillUp(self,isRankUp)self:setPillRankAndLevel(self:getNextPillRankAndLevel())self:clearPills()
self.heroAttrInfo:setCalculateFlag()if(isRankUp and self.formationPos)then g.mainData.heroFormationData:calculateAttrGiftAddAll()
end end function isUpPill(self)return self.pill_level>0 or self.pill_rank>0 or#self.addPills>0 end
function getCurrentPillImagePath(self)local pill_cost_id=self.record["pill_cost_id"][self.pill_level_index]
local dbTable=g.databaseManager.heroPillUpReader:getRowById(pill_cost_id)return dbTable["icon"]..".png"
end function getPillNameByIndex(self,select_level)if self:isPillMax()then select_level=0 end local pill_rank_level=g.mainData.userdata.currentConfig["pill_number"]
local pill_level_index=self.pill_rank*pill_rank_level[2]+select_level if pill_level_index==0 then local pill_cost_id=self.record["pill_cost_id"][1]
local dbTable=g.databaseManager.heroPillUpReader:getRowById(pill_cost_id)return string.format(lang("translate_2063"),dbTable["name"],0)
else local pill_cost_id=self.record["pill_cost_id"][pill_level_index]if select_level==pill_rank_level[2]then
pill_cost_id=pill_cost_id-1 end local dbTable=g.databaseManager.heroPillUpReader:getRowById(pill_cost_id)
if(self:isPillMax())then return dbTable["name"]end return string.format(lang("translate_2063"),dbTable["name"],select_level)
end end function getMotionEffect(self)if self.dress_id>0 then local record_dress=g.databaseManager.heroDressReader:getRowById(self.dress_id)
local record_model=g.databaseManager.heroModelReader:getRowById(record_dress["motion_id"])return record_model["motion_effect"]
else return self.record["motion_effect"]end end
function getAuraInfo(self)if self.formationPos then local aura_list={}for _,aura_id in ipairs(self.record["aura_id"])do
local record_aura=g.databaseManager.heroAuraReader:getRowById(aura_id)local has_num=0 for index,hero_tid in ipairs(record_aura["condition_ids"])do
if g.mainData.heroFormationData:isHtidOnFormation(hero_tid)then has_num=has_num+1 end if has_num>=record_aura["condition_num"]then
table.insert(aura_list,aura_id)break end end end return aura_list end return{}end _TierMixin.defSetGifts(_M,"ColorGold","colorGold","heroColorGoldGiftReader")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","heroTrayGoldGiftReader")_TierMixin.defSetGifts(_M,"GildGold","gildGold","heroGildGoldGiftReader")
_TierMixin.defSetGifts(_M,"IronGold","ironGold","heroIronGoldGiftReader")
end end,true)
_R("game/struct/hero/HeroSkinInfo",function(...) module(...,seeall("lib.Class"),_PS)
AttrConst=_RC"AttrConst"
ItemFactory=_RS("item.ItemFactory"):ins()
HeroSkinItem=_RS"item.HeroSkinItem"
item=nil
oriItem=nil
position=nil
attrMap=nil
calculateFlag=nil
_B(_M,"init",2501)
function setCalculateFlag(a)
a.calculateFlag=true
a.attrMap=nil
g.mainData.heroFormationData:calculateSkinAttrGiftAddAll()
end
_B(_M,"getAttr",1838,"getAttrMap",2125)
function _parseData(a,b)
if b and tonumber(b)>0 then
a.id=b
a.item=g.mainData.heroSkinData.skinMap[a.id]
a.item:bindFormationPos(a.position)
else
a.id=nil
a.item=nil
end
end
function _calculateAttr(a)
if(a.calculateFlag==true)then
a.attrMap={}
for b,c in pairs(a:getAttrMap())do
a.attrMap[b]=(a.attrMap[b]or 0)+c
end
a.calculateFlag=false
end
end
_B(_M,"_addAttrs",4582,"_addAttr",2891,"_setAttrWeighted",6047)
function removeItem(a,b)
local c=a:getItem()
if(a.id)then
c:unbindFormationPos()
a.id=nil
a.item=nil
end
a:setCalculateFlag()
a:_calculateAttr()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
function getItem(a,b)return a.item end
function initTemp(a,b,c)
local d=HeroSkinItem:new()
local e=g.databaseManager.heroDressReader:getRowById(b)
d:setDBItem(e)
a.fakeHeroSkin=d
a.fake=true
end
function addItem(a,b)
local c=a:getItem()
if(c)then
c:unbindFormationPos()
end
if b.formationPos then
g.mainData.heroFormationData:getSkinInfo(b.formationPos):removeItem()
end
b:bindFormationPos(a.position)
a.item=b
a.id=b.dbItem.id
a:setCalculateFlag()
a:_calculateAttr()
g.mainData.heroFormationData:calculateSkinAttrGiftAddAll()
end
_B(_M,"removeAllItem",165,"getProgressAttrAllMap",2124) end)
_R("game/struct/hero/HeroWashInfo",function(...) module(...,seeall("lib.Class"),_PS)heroInfo=nil attrMap=nil attrMap_per=nil
function init(a,b)a.heroInfo=b a:setCalculateFlag()end
_B(_M,"setCalculateFlag",114,"getAttrMap",718,"getAttr",1838)
function getBasicPerAdd(a,b)
a:_calculateAttr()
if(a.attrMap_per[b])then
return a.attrMap_per[b]/10000
end
return 0
end
function _calculateAttr(a)
if(a.calculateFlag==true)then
a.attrMap={}
a.attrMap_per={}
for b,c in pairs(a.heroInfo["va_use_wash"])do
if(c and c>0 and a.heroInfo:isWashAttrOpen(b))then
local d=g.databaseManager.heroWashReader:getRowById(c)
for e,f in ipairs(d["attr"])do
a:_addAttr(f[1],f[2],a.attrMap)
end
for h,i in ipairs(d["per_attr"])do
a:_addAttr(i[1],i[2],a.attrMap_per)
end
end
end
a.calculateFlag=false
end
end
_B(_M,"_addAttr",2891) end)
_R("game/struct/hero/JobSkillInfo",function(...) module(...,seeall("lib.Class"),_PS)
AttrConst=_RC"AttrConst"
ItemFactory=_RS("item.ItemFactory"):ins()
JobSkillItem=_RM"job.JobSkillItem"
item=nil
position=nil
attrMap=nil
attrMap_suit=nil
attrMapBase=nil
attrMapProgress=nil
calculateFlag=nil
calculateFlag_suit=nil
_B(_M,"init",2501,"setCalculateFlag",799,"getAttr",1838,"getAttrMap",2125,"_parseData",2031,"_calculateAttr",6306,"removeItem",5125)
function getItem(a,b)
if a.fake then
return a.fakeJobSkill
end
if a.id then
return g.mainData.jobData.jobSkillMap[a.id]
end
end
function initTemp(a,b,c)
local d=JobSkillItem:new()
local e=g.databaseManager.jobSkillReader:getRowById(b)
d:setDBItem(e)
d.reinforce_level=1
a.fakeJobSkill=d
a.fake=true
end
function addItem(a,b)
local c=a:getItem()
if(c)then
c:unbindFormationPos()
end
if b.formationPos then
g.mainData.heroFormationData:getJobSkillInfo(b.formationPos):removeItem()
end
b:bindFormationPos(a.position)
a.id=b.dbItem.id
a:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
_B(_M,"removeAllItem",165,"getProgressAttrAllMap",2124) end)
_R("game/struct/hero/MasterInfo",function(...) module(...,seeall("lib.Class"),_PS)
attrList_map=nil
getMasterLevelFun_map=nil
heroFormationData=nil
master_id_list={8,9,10,11,12,13,14,15}
function init(a,b)
a.heroFormationData=b
a.attrList_map={}
a:initGetMasterFunMap()
end
function initGetMasterFunMap(a)
a.getMasterLevelFun_map={}
a.getMasterLevelFun_map[8]=function()return a:getMasterLevelAllArmProgress()end
a.getMasterLevelFun_map[9]=function()return a:getMasterLevelAllArmStar()end
a.getMasterLevelFun_map[10]=function()return a:getMasterLevelAllTreasureStar()end
a.getMasterLevelFun_map[11]=function()return a:getMasterLevelAllTreasureProgress()end
a.getMasterLevelFun_map[12]=function()return a:getMasterLevelAllAwakeStar()end
a.getMasterLevelFun_map[13]=function()return a:getMasterLevelAllBrochureProgress()end
a.getMasterLevelFun_map[14]=function()return a:getMasterLevelAllTreasureGold()end
a.getMasterLevelFun_map[15]=function()return a:getMasterLevelAllArmGold()end
end
function getMasterLevel(a,b)return a.getMasterLevelFun_map[b]()end
function getMasterLevelAllArmProgress(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
for e=1,4 do
local f=d:getArm(e)
if(f==nil)then
return 0
else
if(b==nil)then
b=f["progress_level"]
else
b=math.min(b,f["progress_level"])
end
end
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(8,b)
return h
end
function getMasterLevelAllArmStar(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
for e=1,4 do
local f=d:getArm(e)
if(f==nil or f["dbItem"]["quality"]<6)then
return 0
else
if(b==nil)then
b=f["star_rank"]
else
b=math.min(b,f["star_rank"])
end
end
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(9,b)
return h
end
function getMasterLevelAllTreasureStar(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
for e=5,6 do
local f=d:getArm(e)
if(f==nil or f["dbItem"]["quality"]<6)then
return 0
else
if(b==nil)then
b=f["star_level"]
else
b=math.min(b,f["star_level"])
end
end
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(10,b)
return h
end
function getMasterLevelAllTreasureProgress(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
for e=5,6 do
local f=d:getArm(e)
if(f==nil)then
return 0
else
if(b==nil)then
b=f["progress_level"]
else
b=math.min(b,f["progress_level"])
end
end
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(11,b)
return h
end
function getMasterLevelAllAwakeStar(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
local e=d:getArm(7)
if(e==nil or e["dbItem"]["quality"]<6)then
return 0
else
if(b==nil)then
b=e["star_level"]
else
b=math.min(b,e["star_level"])
end
end
end
local f=g.databaseManager.lvUpMasterReader:getMasterLevel(12,b)
return f
end
function getMasterLevelAllBrochureProgress(a)
local b=0
for c,d in ipairs(a.heroFormationData["brochure"])do
for e,f in pairs(d["brochureDetail"])do
b=b+f["progress_level"]
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(13,b)
return h
end
function getMasterLevelAllTreasureGold(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
for e=5,6 do
local f=d:getArm(e)
if(f==nil)then
return 0
else
if(b==nil)then
b=f["gold_rank"]
else
b=math.min(b,f["gold_rank"])
end
end
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(14,b)
return h
end
function getMasterLevelAllArmGold(a)
local b=nil
for c,d in ipairs(a.heroFormationData["arming"])do
for e=1,4 do
local f=d:getArm(e)
if(f==nil)then
return 0
else
if(b==nil)then
b=f["gold_rank"]
else
b=math.min(b,f["gold_rank"])
end
end
end
end
local h=g.databaseManager.lvUpMasterReader:getMasterLevel(15,b)
return h
end
function setCalculateFlagById(a,b)a.attrList_map[b]=nil end
function setCalculateFlagAllId(a)a.attrList_map={}end
function getAttr(a,b)
for c,d in ipairs(master_id_list)do
if(a.attrList_map[d]==nil)then
a.attrMap=nil
local e=a:getMasterLevel(d)
a.attrList_map[d]=a:_getMasterAttr(d,e)
end
end
if(a.attrMap==nil)then
a.attrMap={}
for f,g in ipairs(master_id_list)do
a:_addAttrs(a.attrList_map[g],a.attrMap)
end
end
return a.attrMap[b]
end
function _getMasterAttr(a,b,c)
if(b==13)then
local d={}
for e=0,c do
local f=g.databaseManager.lvUpMasterReader:getAttr(b,e)
for h,i in ipairs(f)do
table.insert(d,i)
end
end
return d
else
return g.databaseManager.lvUpMasterReader:getAttr(b,c)
end
end
_B(_M,"_addAttrs",4582,"_addAttr",2891) end)
_R("game/struct/hero/SoulJadeInfo",function(...) module(...,seeall("lib.Class"),_PS)
_M=getfenv(1)
_powerField="soul_jade_qi"
_calPowMethod="calSoulJadePow"
_calcAllMethod="calculateSoulJadeAttrAddAll"
_infoReaderKey="hunyuInfoReader"
ItemFactory=_RS("item.ItemFactory"):ins()
position=nil
soulStone=nil
calculateFlag=nil
_B(_M,"init",2501)
function _parseData(a,b)
a.soulStone={}
if b and b["item_id"]then
local c=ItemFactory:creatItem(b)
c["formationPos"]=a.position
a.soulStone[1]=c
end
end
function setCalculateFlagMaster(a)
g.mainData.heroFormationData.masterInfo:setCalculateFlagById(13)
end
function setCalculateFlag(a)
a.calculateFlag=true
a.attrMap=nil
a.attrAllMap=nil
g.mainData.heroFormationData[a._calcAllMethod](g.mainData.heroFormationData)
end
_B(_M,"getAttr",1838,"getAttrMap",718,"getAttrAllMap",717,"_calculateAttr",4357)
function _calculateBaseAttr(a)
for b,c in pairs(a.soulStone)do
for d,e in ipairs(g.attrUtil:getAttrList(c.attrSigleMap))do
a:_addAttr(e[1],e[2],a.attrMap)
end
end
end
function _calculateAllAttr(a)for b,c in pairs(a.soulStone)do end end
_B(_M,"_addAttr",2891)
function removeItem(a,b)
local c=a.soulStone[b]
if(c)then
g.mainData.heroFormationData[a._calPowMethod](g.mainData.heroFormationData,0,-c[a._powerField])
c:unbindFormationPos()
end
a.soulStone[b]=nil
a:setCalculateFlag()
end
function getItem(a,b)return a.soulStone[b]end
function addItem(a,b,c)
local d=a.soulStone[c]
if(d)then
g.mainData.heroFormationData[a._calPowMethod](g.mainData.heroFormationData,0,-d[a._powerField])
d:unbindFormationPos()
end
a.soulStone[c]=b
b:bindFormationPos(a.position,c)
g.mainData.heroFormationData[a._calPowMethod](g.mainData.heroFormationData,0,b[a._powerField])
a:setCalculateFlag()
end
function removeAllItem(a)
for b,c in pairs(a.soulStone)do
g.mainData.heroFormationData[a._calPowMethod](g.mainData.heroFormationData,0,-c[a._powerField])
c:unbindFormationPos()
end
a.soulStone={}
a:setCalculateFlag()
end
function isHaveTid(a,b)
local c=g.databaseManager[a._infoReaderKey]:getRowById(b).base_id
for d,e in pairs(a.soulStone)do
if(e["dbItem"]["base_id"]==b)then
return true
end
end
return false
end end)
_R("game/struct/hero/SoulSkillInfo",function(...) module(...,seeall("lib.Class"),_PS)
AttrConst=_RC"AttrConst"
ItemFactory=_RS("item.ItemFactory"):ins()
typeMap=nil
soulSkillDetail=nil
position=nil
attrMap=nil
attrMap_suit=nil
attrMapBase=nil
attrMapProgress=nil
attrMapStarSpecial=nil
attrMapStarSpecial2=nil
calculateFlag=nil
calculateFlag_suit=nil
function init(a,b,c)
a.position=c
a:_parseData(b)
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:_calculateAttr()
end
_B(_M,"setCalculateFlag",799,"setCalculateFlagSuit",800,"getAttr",1838,"getAttrMap",718)
function _parseData(a,b)
a.soulSkillDetail={}
for c,d in pairs(b)do
if(d["item_id"])then
local e=ItemFactory:creatItem(d)
e["formationPos"]=a.position
a.soulSkillDetail[tonumber(c)]=e
end
end
end
function _calculateAttr(a)
if(a.calculateFlag==true)then
a.attrMap={}
a.attrMapBase={}
a.attrMapProgress={}
a.attrMapAwake={}
a.attrMapAwakePercent={}
a.attrMapStarSpecial={}
a.attrMapStarSpecial2={}
a:_calculateBaseAttr()
a:_calculateNoneReinforceAttr()
a:_calculateSuitAttr()
a:_calculateStarSpecialAttr()
for b,c in pairs(a.attrMapBase)do
a:_addAttr(b,c,a.attrMap)
end
for d,e in pairs(a.attrMapProgress)do
a:_addAttr(d,e,a.attrMap)
end
for f,g in pairs(a.attrMapAwake)do
a:_addAttr(f,g,a.attrMap)
end
for h,i in pairs(a.attrMapAwakePercent)do
a:_setAttrWeighted(h,i,a.attrMap)
end
for j,k in pairs(a.attrMapStarSpecial)do
a:_addAttr(j,k,a.attrMap)
end
a.attrMapShow=clone(a.attrMap)
for l,m in pairs(a.attrMap_suit)do
a:_addAttr(l,m,a.attrMap)
end
a.calculateFlag=false
end
end
_B(_M,"_addAttrs",4582,"_addAttr",2891,"_setAttrWeighted",6047,"_calculateBaseAttr",7556,"_calculateNoneReinforceAttr",6878,"_calculateStarSpecialAttr",7549)
function removeItem(a,b)
local c=a.soulSkillDetail[b]
if(c)then
c:unbindFormationPos()
end
a.soulSkillDetail[b]=nil
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:_calculateAttr()
end
function getItem(a,b)return a.soulSkillDetail[b]end
function addItem(a,b)
local c=a.soulSkillDetail[b.type]
if(c)then
c:unbindFormationPos()
end
a.soulSkillDetail[b.type]=b
b:bindFormationPos(a.position,b.type)
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:_calculateAttr()
end
function removeAllItem(a)
for b=1,g.soulSkillConst.SOUL_SKIL_POS_NUM do
local c=a.soulSkillDetail[b]
if(c)then
c:unbindFormationPos()
end
a.soulSkillDetail[b]=nil
end
a:setCalculateFlag()
a:setCalculateFlagSuit()
a:_calculateAttr()
end
function _calculateSuitAttr(a)
if(true or a.calculateFlag_suit==true)then
local b={}
a.attrMap_suit={}
for c=1,4 do
local d=a:getItem(c)
if(d and d["dbItem"]["realSuitId"])then
local e=d["dbItem"]["compatibleSuitIds"]
for f,h in ipairs(e)do
b[h]=(b[h]or 0)+1
end
end
end
local i=0
local j=0
local k={}
local l={}
a.skill=nil
a.skillStar=nil
a.skillQuality=nil
for m,n in pairs(b)do
if n>=2 then
local o=g.databaseManager.soulSkillSuitReader:getRowById(m)
if o.quality>i then
i=o.quality
k=o.suit_attrs1
end
if n>=4 then
if o.quality>j then
j=o.quality
l=o.suit_attrs2
local p=o.suit_skill
local q=100
for r=1,4 do
local s=a:getItem(r).progress_level
if s<q then
q=s
end
end
a.skill=p[q+1]and p[q+1][1]
a.skillStar=q
end
a.skillQuality=j
end
end
end
a.suitNumMap=b
a:_addAttrs(k,a.attrMap_suit)
a:_addAttrs(l,a.attrMap_suit)
a._suit2=k
a._suit4=l
a.attrAllMap={}
if a.skill then
local t=g.databaseManager.herogiftReader:getRowById(a.skill)
if t.add_all_attri_type==1 then
a:_addAttrs(t.add_all_attri,a.attrAllMap)
end
end
a.calculateFlag_suit=false
end
end
function getAttrAllMap(a)
if not a.attrAllMap then
a:_calculateSuitAttr()
end
return a.attrAllMap
end end)
_R("game/struct/hero/SoulStoneInfo",function(...) module(...,seeall("game.struct.hero.SoulJadeInfo"),_PS)
_M=getfenv(1)
_powerField="soul_stone_power"
_calPowMethod="calSoulPow"
_calcAllMethod="calculateSoulStoneAttrAddAll"
_infoReaderKey="HunShiInfoReader" end)
_R("game/struct/hero/SpiritInfo",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)ItemFactory=require("game.struct.item.ItemFactory"):ins()
typeMap=nil spiritDetail=nil position=nil attrMap=nil calculateFlag=nil
function init(self,data,position)self.position=position self:_parseData(data)self:setCalculateFlag()local curCfg=g.mainData and g.mainData.userdata and g.mainData.userdata.currentConfig or nil
self.spirit_open_num=type(curCfg)=="table"and curCfg["spirit_open_num"]or 0 end
function setCalculateFlag(self)self.calculateFlag=true self.attrMap=nil if g.mainData and g.mainData.heroFormationData then
g.mainData.heroFormationData:calculateSpiritAttrGiftAddAll()end end
function getAttr(self,key)self:_calculateAttr()return self.attrMap[key]or 0 end
function getAttrMap(self)self:_calculateAttr()return self.attrMap end
function _parseData(self,data)self.spiritDetail={}self.typeMap={}for pos,v in pairs(data)do if(v["item_id"])then
local item=ItemFactory:creatItem(v)item["formationPos"]=self.position item["spiritPos"]=tonumber(pos)self.spiritDetail[tonumber(pos)]=item
self.typeMap[item["type"]]=true end end end
function _calculateAttr(self)if(self.calculateFlag==true)then self.attrMap={}self:_calculateBaseAttr()
self.calculateFlag=false end end
function _addAttrs(self,list,map)for index,attr in ipairs(list)do local key,value=attr[1],attr[2]self:_addAttr(key,value,map)
end end function _addAttr(self,key,value,map)local value_old=map[key]or 0 map[key]=value_old+value end
function _calculateBaseAttr(self)local spirit_halidom_perAdd=(g.mainData and g.mainData.halidomData and g.mainData.halidomData:getSystemAttr(11)or 0)/10000
for _,item in pairs(self.spiritDetail)do if(item)then for _,v in ipairs(item.attrMap)do self:_addAttr(v[1],v[2]*(1+item:getProgressPerAdd(v[1])+item:getSpiritBookPerAdd(v[1])+item:getGoldPerAdd(v[1])+item:getDarkGoldPerAdd(v[1])+item:getPurpleGoldPerAdd(v[1])+spirit_halidom_perAdd),self.attrMap)
end for _,v in ipairs(item.progressAttrMap)do self:_addAttr(v[1],v[2]*(1+item:getProgressPerAdd(v[1])+item:getSpiritBookPerAdd(v[1])+item:getGoldPerAdd(v[1])+item:getDarkGoldPerAdd(v[1])+item:getPurpleGoldPerAdd(v[1])+spirit_halidom_perAdd),self.attrMap)
end for k,v in pairs(item.goldAttrMap)do self:_addAttr(k,v*(1+item:getProgressPerAdd(k)+item:getSpiritBookPerAdd(k)+item:getGoldPerAdd(k)+item:getDarkGoldPerAdd(k)+item:getPurpleGoldPerAdd(k)+spirit_halidom_perAdd),self.attrMap)
end for k,v in pairs(item.darkGoldAttrMap)do self:_addAttr(k,v*(1+item:getProgressPerAdd(k)+item:getSpiritBookPerAdd(k)+item:getGoldPerAdd(k)+item:getDarkGoldPerAdd(k)+item:getPurpleGoldPerAdd(k)+spirit_halidom_perAdd),self.attrMap)
end for k,v in pairs(item.purpleGoldAttrMap)do self:_addAttr(k,v*(1+item:getProgressPerAdd(k)+item:getSpiritBookPerAdd(k)+item:getGoldPerAdd(k)+item:getDarkGoldPerAdd(k)+item:getPurpleGoldPerAdd(k)+spirit_halidom_perAdd),self.attrMap)
end end end end function removeItem(self,pos)local oldItem=self.spiritDetail[pos]if(oldItem)then oldItem:unbindFormationPos()
self.typeMap[oldItem["type"]]=nil end self.spiritDetail[pos]=nil self:setCalculateFlag()end
function getItem(self,pos)return self.spiritDetail[pos]end
function addItem(self,item,pos)local oldItem=self.spiritDetail[pos]if(oldItem)then oldItem:unbindFormationPos()
self.typeMap[oldItem["type"]]=nil end self.spiritDetail[pos]=item self.typeMap[item["type"]]=true item:bindFormationPos(self.position,pos)
self:setCalculateFlag()end function isHaveType(self,type)return self.typeMap[type]or false end
function removeAllItem(self)for pos=1,self.spirit_open_num do local oldItem=self.spiritDetail[pos]if(oldItem)then
oldItem:unbindFormationPos()self.typeMap[oldItem["type"]]=nil end self.spiritDetail[pos]=nil end self:setCalculateFlag()
end
end end,true)
_R("game/struct/hero/StarInfo",function(...) module(...,seeall("lib.Class"),_PS)
heroInfo=nil
star_record_list=nil
attr_show_list=nil
attrMap=nil
grow_skill=nil
attrMap_grow_basis_attrs=nil
attrMap_grow_attrs=nil
function init(a,b)
a.heroInfo=b
local c=g.databaseManager and(g.databaseManager.heroDestintyReader or g.databaseManager.heroDestinyReader)or nil
local d=b and b["record"]and b["record"]["hero_destiny_ids"]or nil
a.star_record_list=(c and type(c.getHeroDestinyDataByIds)=="function"and d)and c:getHeroDestinyDataByIds(d)or{}
a:setCalculateFlag()
end
_B(_M,"setCalculateFlag",114)
function _calculateAttr(a)
local b=a:_getHalidomGrowPerAdd()
if(a.calculateFlag==true)then
a.attr_show_list={}
a.attrMap={}
a.grow_skill=0
a.attrMap_grow_basis_attrs={}
a.attrMap_grow_attrs={}
for c,d in ipairs(a.star_record_list)do
local e=d["id"]
local f=d["position"]
local g=a.heroInfo["hero_star_level"]
if(f>a.heroInfo["hero_star_pos"])then
g=math.max(g-1,0)
end
local h=0
if g>100 then
h=g-100
g=100
end
local i={}
for j,k in ipairs(d["grow_attrs"])do
local l={}
local m,n=k[1],k[2]*g*(1+b)
l[m]=n
i[j]=l
a:_addAttr(m,n,a.attrMap_grow_attrs)
end
if h>0 then
for o,p in ipairs(d["grow_attrs2"])do
local q={}
local r,s=p[1],p[2]*h*(1+b)
q[r]=s
local t=-1
for u,v in ipairs(i)do
local w
for x,y in pairs(v)do
w=x
end
if w==r then t=u end
end
if t==-1 then
table.insert(i,q)
else
i[t][r]=i[t][r]+s
end
a:_addAttr(r,s,a.attrMap_grow_attrs)
end
end
a.attr_show_list[f]=i
for z,A in ipairs(d["grow_basis_attrs"])do
local B,C=A[1],A[2]*(g+h)
a:_addAttr(B,C,a.attrMap_grow_basis_attrs)
end
end
a:_calculateStarAttr()
a:_calculateGiftAttr()
a.calculateFlag=false
end
end
function _calculateStarAttr(a)
for b,c in pairs(a.attrMap_grow_attrs)do
a:_addAttr(b,c,a.attrMap)
end
end
function getBasicPerAdd(a,b)
if(a.attrMap_grow_basis_attrs[b])then
return a.attrMap_grow_basis_attrs[b]/10000
end
return 0
end
function _calculateGiftAttr(a)
for b,c in ipairs(a.heroInfo["record"]["hero_destiny_gift"])do
local d,e=c[1],c[2]
if(a.heroInfo["star_level"]<d)then break end
local f=g.databaseManager.herogiftReader:getRowById(e)
for h,i in ipairs(f["attri_ids"])do
a:_addAttr(i[1],i[2],a.attrMap)
end
a:_addGrowSkill(f["grow_angerSkill"]or 0)
end
end
function getNextGift(a)
for b,c in ipairs(a.heroInfo["record"]["hero_destiny_gift"])do
local d,e=c[1],c[2]
if(a.heroInfo["star_level"]<d)then
return c
end
end
end
function getLevelUpAddAttrs(a)
local b={}
for c,d in ipairs(a.star_record_list)do
local e=d["id"]
local f=d["position"]
if(f==a.heroInfo["hero_star_pos"])then
local g=a.heroInfo["hero_star_level"]
local h=d["grow_attrs"]
if g>100 then
h=d["grow_attrs2"]
end
for i,j in ipairs(h)do
table.insert(b,j)
end
return b
end
end
end
function getLevelUpAddBasisAttrs(a)
local b={}
for c,d in ipairs(a.star_record_list)do
local e=d["id"]
local f=d["position"]
if(f==a.heroInfo["hero_star_pos"])then
for g,h in ipairs(d["grow_basis_attrs"])do
table.insert(b,h)
end
return b
end
end
end
function getLevelUpAddAttrsByPos(a,b)
local c={}
for d,e in ipairs(a.star_record_list)do
local f=e["id"]
local g=e["position"]
if(g==b)then
local h=a.heroInfo["hero_star_level"]
local i=e["grow_attrs"]
if h>100 then
i=e["grow_attrs2"]
end
for j,k in ipairs(i)do
table.insert(c,k)
end
return c
end
end
end
function getLevelUpAddBasisAttrsByPos(a,b)
local c={}
for d,e in ipairs(a.star_record_list)do
local f=e["id"]
local g=e["position"]
if(g==b)then
for h,i in ipairs(e["grow_basis_attrs"])do
table.insert(c,i)
end
return c
end
end
end
function getAttrByPosition(a,b,c)
if not b or not c then
return
end
local d={}
for e,f in ipairs(a.star_record_list)do
local g=f["position"]
if b==g then
local h={}
local i=0
if c>100 then
i=c-100
c=100
end
for j,k in ipairs(f["grow_attrs"])do
local l={}
local m,n=k[1],k[2]*c
l[m]=n
h[j]=l
end
if i>0 then
for o,p in ipairs(f["grow_attrs2"])do
local q={}
local r,s=p[1],p[2]*c
q[r]=s
local t=-1
for u,v in ipairs(h)do
local w
for x,y in pairs(v)do
w=x
end
if w==r then
t=u
break
end
end
if t==-1 then
table.insert(h,q)
else
h[t][r]=h[t][r]+s
end
end
end
return h
end
end
end
function getAttrList(a)a:_calculateAttr()return a.attr_show_list end
_B(_M,"getAttr",1838,"getAttrMap",718,"_addAttr",2891)
function _addGrowSkill(a,b)b=b or 0 a.grow_skill=a.grow_skill+b end
function getGrowSkill(a)a:_calculateAttr()return a.grow_skill end
function _getHalidomGrowPerAdd(a)return g.mainData.halidomData:getSystemAttr(3)/10000 end end)
_R("game/struct/hero/UnionInfo",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)HeroUtil=require("game.modules.hero.HeroUtil")record=nil
heroName=nil union_hero_list=nil union_arm_list=nil union_arm_list_type=nil union_arm_index_map=nil
union_hero_map=nil union_arm_map=nil
function init(self,record,name)self.record=record self.heroName=name self.union_hero_list={}self.union_arm_list={}
self.union_arm_list_type={}self.union_arm_index_map={}self.union_hero_map={}self.union_arm_map={}for index,id in ipairs(record["union_hero_id"])do
table.insert(self.union_hero_list,self:_creatHeroUnionData(id))end for index,list in ipairs(record["union_arm_id"])do
local type=list[1]for i=2,#list do local id=list[i]local data=self:_creatArmUnionData(id)table.insert(self.union_arm_list,data)
self.union_arm_list_type[type]=self.union_arm_list_type[type]or{}table.insert(self.union_arm_list_type[type],data)
self.union_arm_index_map[id]=i-1 end end if not g.mainData.userdata.godArm_close then if(record["union_godarm_id"])then
for index,list in ipairs(record["union_godarm_id"])do local type=list[1]for i=2,#list do local id=list[i]
local data=self:_creatArmUnionData(id)table.insert(self.union_arm_list,data)self.union_arm_list_type[type]=self.union_arm_list_type[type]or{}
table.insert(self.union_arm_list_type[type],data)self.union_arm_index_map[id]=i-1 end end end end end
function getShowArmUnion(self)local t={}local index=0 for type,list in pairs(self.union_arm_list_type)do
local is_have_active=nil for i=1,#list do if(list[i]["state"]==true)then table.insert(t,list[i])
is_have_active=true end end if(is_have_active==nil)then table.insert(t,list[#list])end end return t end
function _creatHeroUnionData(self,id)local data={}data["record"]=g.databaseManager.heroUnionReader:getRowById(id)
data["state"]=false for _,tid in ipairs((data["record"]and type(data["record"]["use_ids"])=="table")and data["record"]["use_ids"]or{})do
self.union_hero_map[tid]=true end if data["record"]["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
for _,tid in ipairs(data["record"]["condition_ids"])do self.union_hero_map[tid]=true end end return data
end function _creatArmUnionData(self,id)local data={}data["record"]=g.databaseManager.heroUnionReader:getRowById(id)
data["state"]=false for _,tid in ipairs((data["record"]and type(data["record"]["use_ids"])=="table")and data["record"]["use_ids"]or{})do
self.union_arm_map[tid]=true end return data end
function _creatUnionData(self,id)local data={}data["record"]=g.databaseManager.heroUnionReader:getRowById(id)
data["state"]=false return data end
function _getHeroUtil(self)local ok,TMContext=pcall(require,"core.TMContext")if ok and type(TMContext)=="table"and type(TMContext.isActive)=="function"and TMContext.isActive()then
return require("game.game_TM.modules_TM.hero.HeroUtil")end return HeroUtil end
function initState(self,pos)self.formationPos=pos local heroUtil=self:_getHeroUtil()for index,data in ipairs(self.union_hero_list)do
data["state"]=heroUtil:getHeroUnionState(data["record"])end for index,data in ipairs(self.union_arm_list)do
data["state"]=heroUtil:getArmUnionState(data["record"],self.formationPos)end end
function updateHeroUnionState(self)local list={}local heroUtil=self:_getHeroUtil()for index,data in ipairs(self.union_hero_list)do
local state_old=data["state"]data["state"]=heroUtil:getHeroUnionState(data["record"])self:_checkEnableHeroUnion(state_old,data["state"],data,list)
end return list end function _checkEnableHeroUnion(self,state_old,state_new,data,list)if(state_old==false and(state_new==true))then
if(self.formationPos)then table.insert(list,{self.heroName,data["record"]["name"],self:getAttrDes(data["record"]["attributes"])})
end end end function updateArmUnionState(self)local list={}local heroUtil=self:_getHeroUtil()for index,data in ipairs(self.union_arm_list)do
local state_old=data["state"]data["state"]=heroUtil:getArmUnionState(data["record"],self.formationPos)
local t=self:_checkEnableArmUnion(state_old,data["state"],data,list)end return list end
function _checkEnableArmUnion(self,state_old,state_new,data,list)if(state_old==false and(state_new==true))then
table.insert(list,{self.heroName,data["record"]["name"],self:getAttrDes(data["record"]["attributes"])})
end end function getAttrDes(self,attrs)local des=""for k,v in ipairs(attrs)do local name=g.databaseManager.affixReader:getName(v[1])
local value=g.databaseManager.affixReader:getShowValue(v[1],v[2])if(k>1)then des=des..","end des=des..string.format("%s+%s",name,value)
end return des end
end end,true)
_R("game/struct/hero/YanWuInfo",function(...) module(...,seeall("lib.Class"),_PS)
ItemFactory=_RS("item.ItemFactory"):ins()
typeMap=nil
yanWuDetail=nil
position=nil
attrMap=nil
calculateFlag=nil
function init(a,b,c)
a.position=c
a:_parseData(b)
a:setCalculateFlag()
a.yanwu_num=g.mainData.userdata.currentConfig["yanwu_num"]
end
function setCalculateFlag(a)
a.calculateFlag=true
a.attrMap=nil
g.mainData.heroFormationData:calculateYanWuAttrGiftAddAll()
end
_B(_M,"getAttr",1838,"getAttrMap",718)
function _parseData(a,b)
a.yanWuDetail={}
a.typeMap={}
for c,d in pairs(b)do
if(d["item_id"])then
local e=ItemFactory:creatItem(d)
e["formationPos"]=a.position
e["yanWuPos"]=tonumber(c)
e:setYanWuFormationPosAndPosForSoul()
a.yanWuDetail[tonumber(c)]=e
a.typeMap[e["type"]]=true
end
end
end
_B(_M,"_calculateAttr",3210,"_addAttrs",4582,"_addAttr",2891)
function _calculateBaseAttr(a)
for b,c in pairs(a.yanWuDetail)do
if(c)then
for d,e in ipairs(c.attrMap)do
a:_addAttr(e[1],e[2],a.attrMap)
end
for f,g in ipairs(c.progressAttrMap)do
a:_addAttr(g[1],g[2],a.attrMap)
end
for h,i in ipairs(c.progressGiftAttrMap)do
a:_addAttr(i[1],i[2],a.attrMap)
end
for j,k in ipairs(c.yanWuSoulAttrMap)do
a:_addAttr(k[1],k[2],a.attrMap)
end
end
end
a:_calculateSuitAttr()
end
function _calculateSuitAttr(a)
local b=a:getYanWuSuitIds()
for c,d in pairs(b)do
if d>=a.yanwu_num then
local e=g.databaseManager.yanWuSuitReader:getRowById(c)
local f=e.affix[1]
local h=e.affix_num[1]
for i,j in ipairs(f)do
a:_addAttr(j,h[i],a.attrMap)
end
end
end
end
function getYanWuSuitIds(a)
local b={}
if#(a.yanWuDetail)<a.yanwu_num then
return b
end
local c=g.databaseManager.yanWuSuitReader:getAllIds()
for d,e in ipairs(c)do
b[e]=0
local f=g.databaseManager.yanWuSuitReader:getRowById(e)
local h=f.type
for i,j in pairs(a.yanWuDetail)do
if h==1 and j.reinforce_level>=f.type_num[1]then
b[e]=b[e]+1
end
if h==2 and j.dbItem.quality>=f.type_num[1][1]and j.progress_level>=f.type_num[1][2]then
b[e]=b[e]+1
end
end
end
return b
end
function removeItem(a,b)
local c=a.yanWuDetail[b]
if(c)then
c:unbindFormationPos()
a.typeMap[c["type"]]=nil
end
a.yanWuDetail[b]=nil
a:setCalculateFlag()
end
function getItem(a,b)return a.yanWuDetail[b]end
function addItem(a,b,c)
local d=a.yanWuDetail[c]
if(d)then
d:unbindFormationPos()
a.typeMap[d["type"]]=nil
end
a.yanWuDetail[c]=b
a.typeMap[b["type"]]=true
g.util.dump(a.position,"positionpositionpositionposition")
g.util.dump(c,"pospospospospospos")
b:bindFormationPos(a.position,c)
a:setCalculateFlag()
end
function isHaveType(a,b)return a.typeMap[b]or false end
function removeAllItem(a)
for b=1,a.yanwu_num do
local c=a.yanWuDetail[b]
if(c)then
c:unbindFormationPos()
a.typeMap[c["type"]]=nil
end
a.yanWuDetail[b]=nil
end
a:setCalculateFlag()
end end)
_R("game/struct/heroIcon/BaseHeroIcon",function(...) module(...,_SU"BaseUI",_PS)
PlayerTitleIcon=_RU"PlayerTitleIcon"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_9.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_11.png",
[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_12.png",
[g.itemQualityConst.ITEN_QUALITY_IRON_GOLD]="gameImage/frame/frame_13.png",
}
_B(_M,"createInstance",199,"ctor",2333)
function init(a)
a:addImage()
a:addLabelName()
a:addTitleComp()
end
function addImage(a)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a.iconTop=ImageView:create()
a.iconTop:ignoreContentAdaptWithSize(false)
a:addChild(a.iconTop)
a.iconTag=ImageView:create()
a.iconTag:setScale(0.8)
a:addChild(a.iconTag)
a:setSize(CCSize(g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100))
a._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100
end
function addLabelName(a)
a.labelName=Label:create()
a.labelName:setFontSize(18)
a.labelName:setColor(ccc3(0xff,0xff,0xff))
a.labelName:setAnchorPoint(CCPoint(0.5,0))
a:addChild(a.labelName)
a.labelName:setText(lang("translate_615"))
a.labelName:setVisible(false)
end
function addTitleComp(a)a.playerTitle=PlayerTitleIcon:new()a:addChild(a.playerTitle)end
function refreshPlayerTitle(a)
local b={id=a.title_id,size=1}
a.playerTitle:setData(b)
a.playerTitle:setPosition(ccp(a._iconSize/2,a._iconSize+10))
end
function showNewTip(a)
if a:getHeroInfo().isNew then
a:addNewTip()
end
end
_B(_M,"addNewTip",6104,"newTip",4284,"clearNewTip",1285)
function showName(a,b)
a.labelName:setVisible(b)
a.labelName:setText(a.record["name"])
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.record["init_quality"])))
if(b)then
g.util.addLabelStrokeHex(a.labelName,"000000",1)
end
end
function setLabelName(a,b)a.labelName:setText(b)end
function setOpacity(a,b)
a.iconQuality:setOpacity(b)
a.icon:setOpacity(b)
a.iconTag:setOpacity(b)
if a.showIconTop then
a.iconTop:setOpacity(b)
end
end
function setSelect(a,b)
if(a.isSelect==b)then
return
end
a.isSelect=b
if a.isSelect==true then
a.iconSelected:setVisible(true)
else
a.iconSelected:setVisible(false)
end
end
function setTitleId(a,b)a.title_id=b end
function setHid(a,b,c)local d=g.mainData.herosData:getHeroInfo(b)a:setHeroInfo(d,c)end
function setHeroInfo(a,b,c)
a._heroInfo=b
a:setRecord(b["record"],c,b:getHeadPic())
a.labelName:setColor(a:getColor())
a.title_id=b:getTitle()
end
function getColor(a)
return ccc3(g.qualityColourConst.getColourByQualityId(a._heroInfo.record.init_quality))
end
function setHtid(a,b,c,d)
local e=g.databaseManager.heroReader:getRowById(b)
a:setRecord(e,c,d)
end
function setRecord(a,b,c,d)
a.record=b
a.iconQuality:loadTexture(ColorMap[a["record"]["init_quality"]])
a.iconTop:loadTexture("gameImage/frame/frame_9Accessories.png")
d=d or b["head_pic"]
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d))
if a["record"]["init_quality"]==9 then
a.showIconTop=true
elseif a["record"]["init_quality"]==10 then
a.showIconTop=true
a.iconTop:loadTexture("gameImage/frame/frame_treasure_10.png")
elseif a["record"]["init_quality"]==11 then
a.showIconTop=true
a.iconTop:loadTexture("gameImage/frame/frame_treasure_11.png")
elseif a["record"]["init_quality"]==12 then
a.showIconTop=true
a.iconTop:loadTexture("gameImage/frame/frame_treasure_12.png")
elseif a["record"]["init_quality"]==13 then
a.showIconTop=true
a.iconTop:loadTexture("gameImage/frame/frame_treasure_13.png")
else
a.showIconTop=false
end
a:setType(c)
end
function setIconHeadPic(a,b)
if not b then
return
end
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
end
function setNamePosition(a,b)a.labelName:setPosition(b)end
function setType(a,b)
if b then
a._iconSize=b
end
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
if a.record and a.record.init_quality==10 then
a.iconTop:setSize(CCSize(a._iconSize*1.2,a._iconSize*1.2))
else
a.iconTop:setSize(CCSize(a._iconSize*1.19,a._iconSize*1.17))
end
a.labelName:setPosition(ccp(a.icon:getSize().width/2,-20))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconTop:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconTop:setVisible(a.showIconTop)
a.iconTag:setPosition(ccp(a._iconSize-15,15))
end
function setBgVisible(a,b)
a.iconQuality:setVisible(b)
a.iconTop:setVisible(b and a.showIconTop)
end
function getHeroInfo(a)return a._heroInfo end
_B(_M,"getContentSize",266,"getIconQuality",84)
function setIconQuality(a,b)a.iconQuality:loadTexture(ColorMap[b])end
function addIconTag(a,b)
if b~=0 and b~="0"then
a.iconTag:setVisible(true)
a.iconTag:loadTexture(string.format("%s%s.png",g.resPathConst.HeadIcon,b))
else
a.iconTag:setVisible(false)
end
end end)
_R("game/struct/heroIcon/BaseHeroWithNameIcon",function(...) module(...,seeall("game.struct.heroIcon.BaseHeroIcon"),_PS)
function showName(a,b)
super.showName(a,b)
a.labelName:setPositionY(0)
g.util.addLabelStrokeHex(a.labelName,"000000")
local c=a.labelName:getSize().height
a.icon:setPositionY(a.icon:getPositionY()+c)
a.iconQuality:setPositionY(a.iconQuality:getPositionY()+c)
a.iconTop:setPositionY(a.iconTop:getPositionY()+c)
a:setSize(CCSize(a:getSize().width,a:getSize().height+c))
end end)
_R("game/struct/heroIcon/HeroIconInfo",function(...) module(...,seeall("game.struct.heroOther.HeroInfo"),_PS)
function init(a,b)
a.hid=b["hid"]
a:_setHtid(b["htid"])
a.dress_id=b["dress_id"]or 0
a.title_id=b["title_id"]
a.level=b["level"]
a.exp=b["exp"]
a.evolve_level=b["evolve_level"]
a.upgrade_level=b["upgrade_level"]or 0
a.va_use_wash=b["va_use_wash"]or{}
a.va_last_wash=b["va_last_wash"]or{}
a.va_wash_count=b["va_wash_count"]or{}
a.is_lock=b["is_lock"]or 0
a:initSkill(b["arrSkill"])
a:setStarLevel(0,1)
a:_initProtagonist()
if a.isProtagonist then
a.userInfo={}
a.userInfo.dress_id=b.dress_id or 1
a.userInfo.title_id=0
end
a:setAwakeRankAndLevel(b["awake_rank"]or 0,b["awake_level"]or 0)
a:setGoldRankAndLevel(b["gold_rank"]or 0,b["gold_level"]or 0)
end end)
_R("game/struct/heroLegend/HeroLegendChapterInfoDto",function(...) module(...,seeall("lib.Class"),_PS)BitArray=require("lib.BitArray")
_B(_M,"ctor",4417)
function setData(a,b,c)
if b then
local d={}
local e=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(b)
a.map_strongh_ids=e.copyIds
a.chapter_id=b
a.is_pass=false
a.box_num=#e.scores
a.box_reward_tag=BitArray:new()
a.star_num=0
local f=0
if c then
a.star_num=c.star or 0
f=c.prize or 0
if c.is_pass and c.is_pass==1 then
a.is_pass=true
end
end
a.box_reward_tag:setDecimal2BitArray(f)
end
end
_B(_M,"setStronghInfo",6986,"getStronghInfo",96,"checkIsPassed",89)
function checkIsFinished(a)
if a:checkIsPassed()then
local b=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(a.chapter_id)
local c=b:getMaxStarNum()
if a.star_num>=c then
return true
end
end
end
function checkHasBoxReward(a)
local b=g.databaseManager.heroLegendCopyChapterReader:getRowById(a.chapter_id)
local c=b["score_require"]
for d,e in pairs(c)do
local f=a.box_reward_tag:getBitValueByIndex(d)
if a.star_num>=e and f==0 then
return true
end
end
end
function checkCanGetBoxByIndex(a,b)
local c=g.databaseManager.heroLegendCopyChapterReader:getRowById(a.chapter_id)
local d=c["score_require"]
if b<=a.box_num then
local e=d[b]
local f=a.box_reward_tag:getBitValueByIndex(b)
if f==0 and a.star_num>=e then
return true
end
end
end
_B(_M,"getAllShowStronghIds",7213,"getStronghStarNumById",6349,"checkStronghIsFinished",4565,"checkStronghStarIsReach",4584,"checkStronghIsPass",3400,"retsetStarNum",6383,"calculateIsPass",6452,"changeStarNumByStrongh",6536,"getStronghStarChangeIndex",6533,"checkCanGetStronghBox",4721,"getStronghBoxIsGot",3254,"setStronghBoxIsGot",2882) end)
_R("game/struct/heroLegend/HeroLegendCopyChapterDto",function(...) module(...,seeall("game.struct.copy.CopyChapterDto"),_PS)_M=getfenv(1)
function parseDB2Dto(a,b)
if b==nil then return end
a.id=b.id
a.name=b.name
a.description=b.description
a.isShow=b.is_show
a.firstDialogId=b.copy_first_dialog_id
a.strong_pic=b.strong_pic
a.country=b.country
a.first_pass_reward=b.first_pass_reward
local c=g.databaseManager.copyBgReader:getAllIds()
local d=false
for e,f in ipairs(c)do
if a.id==f then d=true break end
end
if d then
a.background_pic=g.databaseManager.copyBgReader:getRowById(a.id).bg
else
a.background_pic="sceneBg1.jpg"
end
a.background_music=b.background_music
a.background_EffectSound=b.background_sound
a.level_limit=b.level_require
a.nextChapterId=b.next_copy
a.preChapterId=b.pre_copy
a.openChapters=b.open_copy_id
a.requireChapters=b.require_copy_id or{}
a.sceneEffect=b.effect or{}
a.hasTransferEffect=b.if_effect or 0
a.transferEffects=b.transEffect
a.transferDialogId=b.trans_dialoggroup or 0
a.beforeTransferEffects=b.trans_backEffect
a.copyIds={}
local h=1
while true do
local i=b["strongh_"..h]
if i==nil then break end
table.insert(a.copyIds,i)
h=h+1
end
if#a.copyIds~=b.strongh_number then
Logger.showFatal(string.format("副本章节的据点数量填写不匹配，章节ID为:%d",a.id))
end
a.copyIdsIndex={}
for j=1,999 do
local k=b["strongh_"..j]
if k~=nil and k~=0 and k~=""then
a.copyIdsIndex[k]=j
else
break
end
end
a.rewards={}
if b.reward_1~=nil and#b.reward_1>0 then
table.insert(a.rewards,b.reward_1)
if b.reward_2~=nil and#b.reward_2>0 then
table.insert(a.rewards,b.reward_2)
if b.reward_3~=nil and#b.reward_3>0 then
table.insert(a.rewards,b.reward_3)
end
end
end
a.scores=b.score_require or{}
if#a.rewards~=#a.scores then
Logger.showFatal(string.format("副本章节的奖励数量填写不匹配，字段名称为score_require和reward_x，章节ID为:%d",a.id))
end
end end)
_R("game/struct/heroOther/ArmInfo",function(...) module(...,seeall("game.struct.hero.ArmInfo"),_PS) end)
_R("game/struct/heroOther/HeroFormationInfo",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)HeroInfo=require("game.struct.heroOther.HeroInfo")ArmInfo=require("game.struct.hero.ArmInfo")
BingFuInfo=require("game.struct.hero.BingFuInfo")BingShuInfo=require("game.struct.hero.BingShuInfo")
JobSkillInfo=require("game.struct.hero.JobSkillInfo")SpiritInfo=require("game.struct.hero.SpiritInfo")
CounsellorInfo=require("game.struct.hero.CounsellorInfo")YanWuInfo=require("game.struct.hero.YanWuInfo")
SoulStoneInfo=require("game.struct.hero.SoulStoneInfo")SoulJadeInfo=require("game.struct.hero.SoulJadeInfo")
BrochureInfo=require("game.struct.hero.BrochureInfo")ArmConst=require("game.consts.ArmConst")
HeroUnionEncourageInfo=require("game.modules.heroUnionOther.HeroUnionEncourageInfo")PropertyKey=require("game.battle.unit.PropertyKey")
data_original=nil position=nil partner=nil userInfo=nil heroInfoMap=nil unionMap=nil armUnionMap=nil
function init(self,data)data=data or{}self.data_original=data self.position=toarray(data["position"]or{})
self.partner=toarray(data["partner"]or{})self.buddy=toarray(data["buddy"]or{})self["godAnimal"]=toarray(data["godanimal"]or{})
if not self:_isTMFormation()then self["topAnimal"]=toarray(data["topanimal"]or{})end self["morale"]=data["morale"]
self["job"]=data["job"]or{}self.spiritBookPerAttr=toarray(data["spiritBookPerAttr"]or{})self.userInfo={}
for uid,udata in pairs(data["userInfo"]or{})do self.userInfo=udata end self.heroInfoMap={}for hid,hdata in pairs(self.data_original["allHeros"]or{})do
if tostring(hid)~="0"and type(hdata)=="table"then local heroInfo=self.HeroInfo:new()heroInfo:init(hdata)
self.heroInfoMap[tonumber(hid)]=heroInfo heroInfo["userInfo"]=self.userInfo if(heroInfo.isProtagonist==true)then
self:setMajorHeroInfo(heroInfo)end end end self.htidMap_pos={}self.arming={}self.spirit={}self.yanWu={}
self.brochure={}self.bingfu={}self.bingShu={}self.jobSkill={}self.counsellor={}self.soulStone={}self.soulJade={}
for pos,hid in pairs(self.position)do local hidStr=tostring(hid)if hidStr~="0"then local heroData=self.data_original["allHeros"]and self.data_original["allHeros"][hidStr]
if type(heroData)=="table"then local arms=heroData["equip"]or{}self:addArming(arms,pos)if not self:_isTMFormation()then
self:addSpirit(heroData["spirit"],pos)self:addYanWu(heroData["yanWu"],pos)self:addBrochure(heroData["brochure"],pos)
self:addBingFu(tonumber(pos))self:addBingShu(tonumber(pos))self:addJobSkill(tonumber(pos))self:addSoulStone(self.data_original["soulStone"]or{},pos)
self:addSoulJade(self.data_original["soulJade"]or{},pos)end end end end if not self:_isTMFormation()then
for pos,info in pairs(data["bingfu"]or{})do local _pos=tonumber(pos)if _pos and self["bingfu"][_pos]and type(info)=="table"then
local _tid=tonumber(info["tid"])local progress_level=tonumber(info["star"])self["bingfu"][_pos]:initTemp(_tid,progress_level)
end end end for pos,hid in pairs(self["position"])do if tostring(hid)~="0"then local heroInfo=self:getHeroInfo(hid)
if heroInfo then if heroInfo["htid"]~=nil then self.htidMap_pos[heroInfo["htid"]]=true end if heroInfo["record"]and heroInfo["record"]["prototype"]~=nil then
self.htidMap_pos[heroInfo["record"]["prototype"]]=true end heroInfo.formationPos=pos end end end if not self:_isTMFormation()then
for index,item in pairs(data["arrCounsellor"]or{})do local counsellorInfo=CounsellorInfo:new()
counsellorInfo:init(item,tonumber(index))self["counsellor"][tonumber(index)]=counsellorInfo end for pos,info in pairs(data["bingshu"]or{})do
local _pos=tonumber(pos)if _pos and self["bingShu"][_pos]and type(info)=="table"then local _tid=tonumber(info["tid"])
local progress_level=tonumber(info["star"])self["bingShu"][_pos]:initTemp(_tid,progress_level)end end for pos,info in pairs(data["jobSkill"]or{})do
local _pos=tonumber(pos)if _pos and self["jobSkill"][_pos]and type(info)=="table"then local _tid=tonumber(info["id"])
local progress_level=tonumber(info["level"])self["jobSkill"][_pos]:initTemp(_tid,progress_level)end end
self.heroUnionEncourageInfo=self.HeroUnionEncourageInfo:new()self.heroUnionEncourageInfo:init(data["morePowerOpenCount"],self)
self:initGodAnimalData()self:initTopAnimalData()end self:initUnionMap()self:initLevelLimit()end
function initCounsellor(self,data)for index,item in pairs(data)do local counsellorItem=g.itemFactory:creatItem(item)
counsellorItem.isNew=false counsellorItem:bindFormationPos(index)self["counsellor"][index]=counsellorItem
end end function initGodAnimalData(self)self.godAnimalData={}if self["godAnimal"]then for i,_ in pairs(self["godAnimal"])do
if next(self["godAnimal"][i])then self.godAnimalData[i]=g.itemFactory:creatItem(self["godAnimal"][i])self.godAnimalData[i]:bindFormation()
self.godAnimalData[i]:setIndex(i)local map={}for k,v in pairs(self["godAnimal"][i])do if(PropertyKey.map_config[k])then
map[PropertyKey.map_config[k]]=v end end self.godAnimalData[i].server_attr_map=map end end end end
function initTopAnimalData(self)self.topAnimalData={}if self["topAnimal"]then for i,_ in pairs(self["topAnimal"])do
if next(self["topAnimal"][i])then self.topAnimalData[i]=g.itemFactory:creatItem(self["topAnimal"][i])self.topAnimalData[i]:bindFormation()
self.topAnimalData[i]:setIndex(i)local map={}for k,v in pairs(self["topAnimal"][i])do if(PropertyKey.map_config[k])then
map[PropertyKey.map_config[k]]=v end end self.topAnimalData[i].server_attr_map=map end end end end
function getGodAnimalData(self)return self.godAnimalData or{}end
function getTopAnimalData(self)return self.topAnimalData or{}end
function initUnionMap(self)self.unionMap={}local heroInfo=nil for _,hid in pairs(self.position)do
heroInfo=self:getHeroInfo(hid)if(heroInfo)then self.unionMap[heroInfo["record"]["prototype"]]=true end
end for _,hid in pairs(self.partner)do heroInfo=self:getHeroInfo(hid)if(heroInfo)then self.unionMap[heroInfo["record"]["prototype"]]=true
end end for _,hid in pairs(self.buddy)do heroInfo=self:getHeroInfo(hid)if(heroInfo)then self.unionMap[heroInfo["record"]["prototype"]]=true
end end end function unionInfoInitState(self)for pos,hid in pairs(self["position"]or{})do if tostring(hid)~="0"then
local heroInfo=self:getHeroInfo(hid)if heroInfo then heroInfo:unionInfoInitState()end end end end
function addSpirit(self,spirit,index)local spiritInfo=SpiritInfo:new()spiritInfo:init(spirit or{},index)
self.spirit[index]=spiritInfo end
function addYanWu(self,yanWu,index)local yanWuInfo=YanWuInfo:new()yanWuInfo:init(yanWu or{},index)self.yanWu[index]=yanWuInfo
end function addSoulStone(self,soulStone,index)local soulStoneInfo=SoulStoneInfo:new()soulStoneInfo:init(soulStone[index..""]or{},index)
self.soulStone[index]=soulStoneInfo end
function addSoulJade(self,soulJade,index)local soulJadeInfo=SoulJadeInfo:new()soulJadeInfo:init(soulJade[index..""]or{},index)
self.soulJade[index]=soulJadeInfo end
function addArming(self,arms,index)local armInfo=self.ArmInfo:new()armInfo:init(arms,index)self["arming"][index]=armInfo
if(self.armUnionMap==nil)then self.armUnionMap={}end self.armUnionMap[index]=armInfo:getTidArmMap()end
function addBrochure(self,brochure,index)local brochureInfo=BrochureInfo:new()brochureInfo:init(brochure or{},index)
self.brochure[index]=brochureInfo end
function addBingFu(self,index)local bingFuInfo=BingFuInfo:new()bingFuInfo:init(0,index)self.bingfu[index]=bingFuInfo
end function addBingShu(self,index)local bingShuInfo=BingShuInfo:new()bingShuInfo:init(0,index)self.bingShu[index]=bingShuInfo
end function addJobSkill(self,index)local jobSkillInfo=JobSkillInfo:new()jobSkillInfo:init(0,index)self.jobSkill[index]=jobSkillInfo
end function getSpiritInfo(self,pos)return self.spirit[pos]end
function getYanWuInfo(self,pos)return self.yanWu[pos]end
function getSoulStoneInfo(self,pos)return self.soulStone[pos]end
function getSoulJadeInfo(self,pos)return self.soulJade[pos]end
function getArmInfo(self,pos)return self.arming[pos]end
function getBrochureInfo(self,pos)return self.brochure[pos]end
function getBingFuInfo(self,index)return self.bingfu[index]end
function getBingShuInfo(self,index)return self.bingShu[index]end
function getJobSkillInfo(self,index)return self.jobSkill[index]end
function getHeroInfo(self,hid)if not self.heroInfoMap or hid==nil then return nil end return self.heroInfoMap[hid]or(tonumber(hid)and self.heroInfoMap[tonumber(hid)])or nil
end function getHeroInfoByPos(self,pos)local hid=self["position"][pos]return self:getHeroInfo(hid)end
function getBuddyHeroInfo(self,pos)local hid=self["buddy"][pos]return self:getHeroInfo(hid)end
function getArmReinforceMax(self,type)if(ArmConst.isTreasure(type))then return self.reinforceMax_treasure
elseif(ArmConst.isArm(type))then return self.reinforceMax_arm end end
function getArmProgressMax(self,type)if(ArmConst.isAwake(type))then return self.progressMax_awake elseif(ArmConst.isTreasure(type))then
return self.progressMax_treasure elseif(ArmConst.isArm(type))then return self.progressMax_arm end end
function initLevelLimit(self)local config=g.databaseManager.levelLimitReader:getConfig()self.reinforceMax_arm=self:getLevelLimit(config["item_enhance_lv_factor"])
self.reinforceMax_treasure=self:getLevelLimit(config["treasure_enhance_lv_factor"])self.progressMax_arm=self:getLevelLimit(config["item_progress_lv_factor"])
self.progressMax_treasure=self:getLevelLimit(config["treasure_progress_lv_factor"])self.progressMax_awake=self:getLevelLimit(config["jewel_progress_lv_factor"])
self.reinforceMax_spirit=self:getLevelLimit(config["spirit_enhance_lv_factor"])end
function getLevelLimit(self,args)local lvl=(self.userInfo and tonumber(self.userInfo["level"]))or 1
return math.min(math.floor(args[1]/10000*lvl+args[2]),args[3])end
function setMajorHeroInfo(self,heroInfo)self.majorHeroInfo=heroInfo end
function getMajorHeroInfo(self)return self.majorHeroInfo end
function isHtidOnFormation(self,htid)return self.htidMap_pos[htid]end
function _isTMFormation(self)return false end
end end,true)
_R("game/struct/heroOther/HeroInfo",function()return function(...)
module(...,seeall("game.struct.hero.HeroInfo"),package.seeall)PropertyKey=require("game.battle.unit.PropertyKey")
userInfo=nil function init(self,data)self.hid=data["hid"]self:_setHtid(data["htid"])self.dress_id=data["dress_id"]or 0
self.title_id=data["title_id"]self.level=data["level"]self.exp=data["exp"]self.evolve_level=data["evolve_level"]
self.upgrade_level=data["upgrade_level"]or 0 self.va_use_wash=data["va_use_wash"]or{}self.va_last_wash=data["va_last_wash"]or{}
self.va_wash_count=data["va_wash_count"]or{}self.is_lock=data["is_lock"]or 0 self:initSkill(data["arrSkill"])
self:setStarLevel(0,1)self.attrMap={}for k,v in pairs(data["heroAttr"]or{})do local propKey=PropertyKey.map_config[k]or tonumber(k)
if propKey then self.attrMap[propKey]=v end end self:_initProtagonist()self:initUnionInfo()self:setStarLevel(data["hero_star_pos"]or 0,data["hero_star_level"]or 1)
self:setAwakeRankAndLevel(data["awake_rank"]or 0,data["awake_level"]or 0)self:setGoldRankAndLevel(data["gold_rank"]or 0,data["gold_level"]or 0)
self:setDarkGoldRankAndLevel(data["dark_gold_rank"]or 0,data["dark_gold_level"]or 0)self:setPillRankAndLevel(data["hero_pill_rank"]or 0,data["hero_pill_level"]or 0)
self:setPurpleGoldRankAndLevel(data["purple_gold_rank"]or 0,data["purple_gold_level"]or 0)self:setColorGoldRankAndLevel(data["color_gold_rank"]or 0,data["color_gold_level"]or 0)
self:setTrayGoldRankAndLevel(data["nirvana_gold_rank"]or 0,data["nirvana_gold_level"]or 0)self:setGildGoldRankAndLevel(data["gild_gold_rank"]or 0,data["gild_gold_level"]or 0)
if self:_supportsIronGold()then self:setIronGoldRankAndLevel(data["iron_gold_rank"]or 0,data["iron_gold_level"]or 0)
end end function initSkill(self,skill)self.skill=toarray(skill or{})self.skillLevelMap={}for id,level in pairs(self.skill)do
local record=g.databaseManager.skillReader:getRecord(id)if record then self.skillLevelMap[record["type"]]=level
if(record["type"]==1)then self.angry_atk_record=record elseif(record["type"]==2)then self.com_atk_record=record
end end end end function getAttr(self,key)return self.attrMap[key]end
function _initProtagonist(self)self.isProtagonist=(self.record["isProtagonist"]==1)end
function getName(self)if(self.isProtagonist)then return(self.userInfo and self.userInfo["uname"])or(self.record and self.record["name"])or""
elseif(self.is_darkGoldMax)then return self.record["name"]elseif(self.is_goldMax)then return self.record["name"]
elseif(self.is_awakeChange)then return self.record["awake_name"]else return self.record["name"]end end
function getCommonSkill(self)local id=(self.com_atk_record and self.com_atk_record["id"])or(self.record and self.record["com_atk"])
local level=(self.skillLevelMap and self.skillLevelMap[2])or 1 return id,level end
function getAngrySkill(self)local id=(self.angry_atk_record and self.angry_atk_record["id"])or(self.record and self.record["angry_atk"])
local level=(self.skillLevelMap and self.skillLevelMap[1])or 1 return id,level end
function getSkillLevel(self,id)id=tonumber(id)local level=self.skill and self.skill[id]return level or 1
end function initUnionInfo(self)local UnionInfo=self:_getUnionInfoClass()self.unionInfo=UnionInfo:new()
self.unionInfo:init(self.record)end
function getLihuiId(self)if(self.isProtagonist and self.userInfo and self.userInfo.dress_id)then local record=g.databaseManager.fashionReader:getRowById(self.userInfo.dress_id)
return record["lihui_id"][self.record.sex]elseif(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
return record["lh_id"]elseif(self.is_darkGoldMax)then return self.record["lh_id"]elseif(self.is_goldMax)then
return self.record["lh_id"]elseif(self.is_awakeChange)then return self.record["awake_lh_id"]else return self.record["lh_id"]
end end function getMotionId(self)if(self.isProtagonist and self.userInfo and self.userInfo.dress_id)then
local record=g.databaseManager.fashionReader:getRowById(self.userInfo.dress_id)return record["model"][self.record.sex]
elseif(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
return record["motion_id"]elseif(self.is_darkGoldMax)then return self.record["motion_id"]elseif(self.is_goldMax)then
return self.record["motion_id"]elseif(self.is_awakeChange)then return self.record["awake_motion_id"]else
return self.record["motion_id"]end end
function getHeadPic(self)if(self.isProtagonist and self.userInfo and self.userInfo.dress_id)then local record=g.databaseManager.fashionReader:getRowById(self.userInfo.dress_id)
return record["head_pic"][self.record.sex]elseif(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
return record["head_pic"]elseif(self.is_darkGoldMax)then return self.record["head_pic"]elseif(self.is_goldMax)then
return self.record["head_pic"]elseif(self.is_awakeChange)then return self.record["awake_head_pic"]else
return self.record["head_pic"]end end
function getArmInfo(self)local armInfo=nil if(self.formationPos)then local proxy=self:_getFormationProxy()
if proxy and proxy.heroFormationInfo then armInfo=proxy.heroFormationInfo:getArmInfo(self.formationPos)
end end return armInfo end function getDefaultSound(self)if(self.isProtagonist and self.userInfo and self.userInfo.dress_id)then
local record=g.databaseManager.fashionReader:getRowById(self.userInfo.dress_id)local id=record["default_sound"][self.record.sex]
if(id)then return id end elseif(self.dress_id>0)then local record=g.databaseManager.heroDressReader:getRowById(self.dress_id)
return self:_getRandomId(record["default_sound"])end return self:_getRandomId(self.record["default_sound"])
end function getPetItem(self)local item=nil if(self.formationPos)then local proxy=self:_getFormationProxy()
local armInfo=proxy and proxy.heroFormationInfo and proxy.heroFormationInfo:getArmInfo(self.formationPos)
if armInfo then item=armInfo:getArm(8)end end return item end
function getTitle(self)if self.isProtagonist then return self.userInfo and self.userInfo.title_id else
return self.title_id end end function getAuraInfo(self)if self.formationPos then local proxy=self:_getFormationProxy()
if not(proxy and proxy.heroFormationInfo)then return{}end local aura_list={}for _,aura_id in ipairs(self.record["aura_id"])do
local record_aura=g.databaseManager.heroAuraReader:getRowById(aura_id)local has_num=0 for index,hero_tid in ipairs(record_aura["condition_ids"])do
if proxy.heroFormationInfo:isHtidOnFormation(hero_tid)then has_num=has_num+1 end if has_num>=record_aura["condition_num"]then
table.insert(aura_list,aura_id)break end end end return aura_list end return{}end
function _supportsIronGold(self)return true end
function _getUnionInfoClass(self)local ok,TMContext=pcall(require,"core.TMContext")if ok and type(TMContext)=="table"and type(TMContext.isActive)=="function"and TMContext.isActive()then
return require("game.game_TM.struct_TM.heroOther.UnionInfo")end return require("game.struct.heroOther.UnionInfo")
end function _getFormationProxy(self)local ok,TMContext=pcall(require,"core.TMContext")if ok and type(TMContext)=="table"and type(TMContext.isActive)=="function"and TMContext.isActive()then
return require("game.game_TM.modules_TM.formation.FormationProxy"):ins()end return require("game.modules.formation.FormationProxy"):ins()
end
end end,true)
_R("game/struct/heroOther/HeroViewInfo",function(...) module(...,seeall("game.struct.heroOther.HeroInfo"),_PS)
function init(a,b)
a.hid=b["hid"]
a:_setHtid(b["htid"])
a.dress_id=b["dress_id"]or 0
a.title_id=b["title_id"]
a.level=b["level"]
a.exp=b["exp"]
a.evolve_level=b["evolve_level"]
a.upgrade_level=b["upgrade_level"]or 0
a.va_use_wash=b["va_use_wash"]or{}
a.va_last_wash=b["va_last_wash"]or{}
a.va_wash_count=b["va_wash_count"]or{}
a:_initProtagonist()
a:setAwakeRankAndLevel(b["awake_rank"]or 0,b["awake_level"]or 0)
a:setGoldRankAndLevel(b["gold_rank"]or 0,b["gold_level"]or 0)
a:setDarkGoldRankAndLevel(b["darkGold_rank"]or 0,b["darkGold_level"]or 0)
a.userInfo={}
end end)
_R("game/struct/heroOther/UnionInfo",function()return function(...)
module(...,seeall("game.struct.hero.UnionInfo"),package.seeall)
function _getFormationProxy(self)local ok,TMContext=pcall(require,"core.TMContext")if ok and type(TMContext)=="table"and type(TMContext.isActive)=="function"and TMContext.isActive()then
return require("game.game_TM.modules_TM.formation.FormationProxy"):ins()end return require("game.modules.formation.FormationProxy"):ins()
end function initState(self,pos)self.formationPos=pos self.proxy=self:_getFormationProxy()for index,data in ipairs(self.union_hero_list)do
data["state"]=self:getHeroUnionState(data["record"])end for index,data in ipairs(self.union_arm_list)do
data["state"]=self:getArmUnionState(data["record"],self.formationPos)end end
function getHeroUnionState(self,record_union)local proxy=self:_getFormationProxy()local info=proxy and proxy.heroFormationInfo
local htidMap=info and info.unionMap if not htidMap or type(record_union)~="table"then return false end
for index,id in ipairs(record_union["use_ids"]or{})do local b=htidMap[id]or false if(b==false)then return false
end end return true end function getArmUnionState(self,record_union,formationPos)local proxy=self:_getFormationProxy()
local info=proxy and proxy.heroFormationInfo local armMap=info and info.armUnionMap and formationPos and info.armUnionMap[formationPos]
if not armMap or type(record_union)~="table"then return false end for index,id in ipairs(record_union["use_ids"]or{})do
local arm=armMap[id]if(arm)then if(arm["type"]==9)then local heroInfo=info:getHeroInfoByPos(formationPos)
if heroInfo then local index=heroInfo:getArmUnionIndex(record_union["id"])if(arm:isCanActivateUnion(index))then
return true end end else return true end end end return false end
end end,true)
_R("game/struct/icon/BaseCareerIcon",function(...) module(...,_SU"BaseUI",_PS)
icon_map={}
icon_map[1]="career_1"
icon_map[2]="career_2"
icon_map[3]="career_3"
icon_map[4]="career_4"
function createInstance()return ImageView:create()end
_B(_M,"ctor",2333,"init",2)
function setId(a,b)
local c=icon_map[b]
a:setVisible(c~=nil)
if(c)then
local d=string.format("%scareer/%s.png",g.resPathConst.GameImage,c)
a:loadTexture(d)
end
end end)
_R("game/struct/icon/HeroTitleIcon",function(...) module(...,seeall("game.struct.fashionIcon.FashionIcon"),_PS)_M=getfenv(1)
function setData(a,b,c)
a.record=g.databaseManager.heroTitleReader:getRowById(b)
a._frame=g.util:getColorBgPathByQuality(a.record["quality"])
a.iconQuality:loadTexture(a._frame)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["item_pic"]))
a:setType(c)
end end)
_R("game/struct/item/ArmItem",function()return function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
ArmUtil=_RM"arm.ArmUtil"
progress_level=nil
progress_exp=nil
reinforce_level=nil
reinforce_exp=nil
reinforce_cost=nil
attrMap=nil
progress_attrMap=nil
type=nil
formationPos=nil
suit_record=nil
toAddUnionNum=nil
to_red_tid=nil
currentWashId=nil
refreshWashId=nil
star_rank=nil
star_level=nil
star_level_index=nil
star_level_attr_index=nil
is_starMax=nil
gold_rank=nil
gold_level=nil
gold_level_attr_index=nil
is_goldMax=nil
darkGold_rank=nil
darkGold_level=nil
darkGold_level_attr_index=nil
is_darkGoldMax=nil
to_evolve_tid=nil
to_gold_tid=nil
function initData(a,b,c,d)
super.initData(a,b,c,d)
a:_init()
a:initBaseData(false)
a:initGiftMap()
a:_calculateAttr()
a:initSuit()
end
function initDataByTid(a,b)
super.initData(a,0,{},g.itemFactory:getRecord(b))
a:_init()
a:initBaseData(true)
a:_calculateAttr()
a:initSuit()
end
function initBaseData(a,b)
if b then
a.progress_level=0
a.progress_exp=0
a.reinforce_level=0
a.reinforce_exp=0
a.currentWashId=nil
a.refreshWashId=nil
a.washNum=0
a.runeId=0
a.route=0
a:initStarLevel(0)
a:setGoldRankAndLevel(0,0)
a:setDarkGoldRankAndLevel(0,0)
a:setPurpleGoldRankAndLevel(0,0)
a:setColorGoldRankAndLevel(0,0)
a:setColorGoldGifts({})
a:setTrayGoldRankAndLevel(0,0)
a:setTrayGoldGifts({})
if not a:_tmSkipGildAndIronGold()then
a:setGildGoldRankAndLevel(0,0)
a:setIronGoldRankAndLevel(0,0)
a:setGildGoldGifts({})
a:setIronGoldGifts({})
end
else
a.progress_level=a.text["progress_level"]or 0
a.progress_exp=a.text["progress_exp"]or 0
a.reinforce_level=a.text["reinforce_level"]or 0
a.reinforce_exp=a.text["reinforce_exp"]or 0
a.reinforce_cost=a.text["reinforce_cost"]or 0
a.runeId=a.text["rune_id"]or 0
a.refineryLock=a.text["refineryLock"]or false
if a.text["wash"]then
a.currentWashId=a.text["wash"]["currWashId"]
a.refreshWashId=a.text["wash"]["refreshWashId"]
a.washNum=a.text["wash"]["washNum"]or 0
else
a.currentWashId=nil
a.refreshWashId=nil
a.washNum=0
end
a:initStarLevel(a.text["star_level"]or 0)
a.to_red_tid=a.text["to_red_tid"]
if a.text["to_evolve"]and a.text["to_evolve"]>0 then
a.to_evolve_tid=a.text["to_evolve"]
end
a:setGoldRankAndLevel(a.text["gold_rank"]or 0,a.text["gold_level"]or 0)
a:setDarkGoldRankAndLevel(a.text["dark_gold_rank"]or 0,a.text["dark_gold_level"]or 0)
a:setPurpleGoldRankAndLevel(a.text["purple_gold_rank"]or 0,a.text["purple_gold_level"]or 0)
a:setColorGoldRankAndLevel(a.text["color_gold_rank"]or 0,a.text["color_gold_level"]or 0)
a:setColorGoldGifts(a.text["color_gold_gift_arr"]or{})
a:setTrayGoldRankAndLevel(a.text["nirvana_gold_rank"]or 0,a.text["nirvana_gold_level"]or 0)
a:setTrayGoldGifts(a.text["nirvana_gold_gift_arr"]or{})
if not a:_tmSkipGildAndIronGold()then
a:setGildGoldRankAndLevel(a.text["gild_gold_rank"]or 0,a.text["gild_gold_level"]or 0)
a:setGildGoldGifts(a.text["gild_gold_gift_arr"]or{})
a:setIronGoldRankAndLevel(a.text["iron_gold_rank"]or 0,a.text["iron_gold_level"]or 0)
a:setIronGoldGifts(a.text["iron_gold_gift_arr"]or{})
end
a.route=a.text["purple_gold_route"]or 0
a.colorGoldRoute=a.text["color_gold_route"]or 0
a.trayGoldRoute=a.text["nirvana_gold_route"]or 0
if not a:_tmSkipGildAndIronGold()then
a.gildGoldRoute=a.text["gild_gold_route"]or 0
a.ironGoldRoute=a.text["iron_gold_route"]or 0
end
if a.is_goldMax then
a.to_gold_tid=a.dbItem["before_gold"]
end
if a.is_darkGoldMax then
a.to_darkGold_tid=a.dbItem["before_darkGold"]
end
if a.is_purpleGoldMax then
a.to_purpleGold_tid=a.dbItem["before_purpleGold"]
end
if a.is_colorGoldMax then
a.to_colorGold_tid=a.dbItem["before_colorGold"]
end
if a.is_trayGoldMax then
a.to_trayGold_tid=a.dbItem["before_trayGold"]
end
if not a:_tmSkipGildAndIronGold()then
if a.is_gildGoldMax then
a.to_gildGold_tid=a.dbItem["before_gildGold"]
end
if a.is_ironGoldMax then
a.to_ironGold_tid=a.dbItem["before_ironGold"]
end
end
end
end
function getDecomposeId(a)
local b=a.to_evolve_tid
local c=a.to_gold_tid
local d=g.itemFactory:getRecord(b)
local e=g.itemFactory:getRecord(c)
if d["quality"]==e["quality"]then
return b
else
local f=a.dbItem["before_gold_upgread"]
local h=g.itemFactory:getRecord(f)
return h.before_gold
end
end
function _init(a)
a.type=a.dbItem["type"]
a.attrMap={}
a.progress_attrMap={}
a.wash_attrMap={}
a.wash_per_attrMap={}
a.star_attrMap={}
a.gold_attrMap={}
a.gold_attrAllMap={}
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
a.colorGold_attrMap={}
a.colorGold_attrAllMap={}
a.trayGold_attrMap={}
a.trayGold_attrAllMap={}
a.rune_attrMap={}
a._morale=0
a._purpleGoldMorale=0
a._colorGoldMorale=0
a._trayGoldMorale=0
a._colorGoldGiftPoint=0
a._colorGoldGiftPointUsed=0
a._trayGoldGiftPoint=0
a._trayGoldGiftPointUsed=0
a:setColorGoldGifts(a.colorGoldGifts or{})
a:setTrayGoldGifts(a.trayGoldGifts or{})
if not a:_tmSkipGildAndIronGold()then
a.gildGold_attrMap={}
a.gildGold_attrAllMap={}
a.ironGold_attrMap={}
a.ironGold_attrAllMap={}
a._gildGoldGiftPoint=0
a._gildGoldGiftPointUsed=0
a._ironGoldGiftPoint=0
a._ironGoldGiftPointUsed=0
a:setGildGoldGifts(a.gildGoldGifts or{})
a:setIronGoldGifts(a.ironGoldGifts or{})
end
a:initGiftMap()
end
function initSuit(a)
local b=a["dbItem"]["suit_id"]
if(b)then
a.suit_record=g.databaseManager.suitReader:getRowById(b)
end
end
_B(_M,"_clearAttrMap",2687)
function _setCalculateFlag(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData:getArmInfo(a.formationPos)
b:setCalculateFlag()
b:setCalculateFlagMaster()
b:setCalculateFlagSuit()
b:setCalculateFlagRuneSuit()
g.mainData.heroFormationData:clearArmGoldAttrAddAll()
g.mainData.heroFormationData:clearArmDarkGoldAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldAttrAddAll()
g.mainData.heroFormationData:clearArmPurpleGoldSuitAttrAddAll()
g.mainData.heroFormationData:clearArmColorGoldAttrAddAll()
g.mainData.heroFormationData:clearArmColorGoldSuitAttrAddAll()
g.mainData.heroFormationData:clearArmTrayGoldAttrAddAll()
g.mainData.heroFormationData:clearArmTrayGoldSuitAttrAddAll()
if not a:_tmSkipGildAndIronGold()then
g.mainData.heroFormationData:clearArmGildGoldAttrAddAll()
g.mainData.heroFormationData:clearArmIronGoldAttrAddAll()
end
end
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
a:_clearAttrMap(a.progress_attrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level),a:_calculateAttrBase(d,a.reinforce_level+1)}
table.insert(a.attrMap,e)
end
for f,g in ipairs(a.dbItem["progress_add"])do
local h=g[1]
local i=g[2]
local j={h,i*a.progress_level,i*(a.progress_level+1)}
table.insert(a.progress_attrMap,j)
end
a:_calculateGiftAttr()
a:_calculateWashAttr()
a:_calculateStarAttr()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
if not a:_tmSkipGildAndIronGold()then
a:_caculateGildGoldAttrMap()
a:_caculateIronGoldAttrMap()
end
a:_caculateRuneAttrMap()
end
function _caculateRuneAttrMap(a)
a:_clearAttrMap(a.rune_attrMap)
if a.runeId<=0 then
return
end
for b=a.runeId,a.runeId do
local c=g.databaseManager.runeArmReader:getRowById(b)
for d,e in ipairs(c["rune_attr_"..a.type])do
local f=e[1]
local h=e[2]
local i={f,h}
table.insert(a.rune_attrMap,i)
end
end
end
function _calculateStarAttr(a)
a:_clearAttrMap(a.star_attrMap)
local starLvAdd=a.dbItem["star_lv_add"]or{}
for b=1,(a.star_level_attr_index or 0)do
local c=starLvAdd[b]
if type(c)=="table"then
table.insert(a.star_attrMap,{c[1],c[2]})
end
end
for g,h in ipairs(a.dbItem["star_rank_add"]or{})do
if type(h)=="table"then
table.insert(a.star_attrMap,{h[1],h[2]*(a.star_rank or 0)})
end
end
end
function _calculateWashAttr(a)
a.wash_attrMap={}
a.wash_per_attrMap={}
local b=g.databaseManager.armWashConfigReader:getLevelRequire()
if(a.progress_level<b)then
return
end
if(a.currentWashId)then
local c=g.databaseManager.armWashReader:getRowById(a.currentWashId)
for d,e in ipairs(c["attr"])do
local f=e[1]
local h=e[2]
table.insert(a.wash_attrMap,{f,h})
end
for i,j in ipairs(c["per_attr"])do
local k=j[1]
local l=j[2]
a.wash_per_attrMap[k]=l
end
end
end
function _caculateGoldAttrMap(a)
a.gold_attrMap={}
a.gold_attrAllMap={}
local b={}
local c={}
for d=1,a["gold_level_attr_index"]do
local e=a["dbItem"]["gold_attr"][d]
local f=g.databaseManager.armGoldUpReader:getRowById(e)
local h=f["attr"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
end
for p,q in pairs(b)do
table.insert(a.gold_attrMap,{p,q})
end
for r,s in pairs(c)do
table.insert(a.gold_attrAllMap,{r,s})
end
end
function _caculateDarkGoldAttrMap(a)
a._morale=0
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
local b={}
local c={}
for d=1,a["darkGold_level_attr_index"]do
local e=d
local f=g.databaseManager.armDarkGoldUpReader:getRowById(e)
local h=f["darkGold_attrs"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["darkGold_attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
local p=f.morale
a._morale=a._morale+p
end
for q,r in pairs(b)do
table.insert(a.darkGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.darkGold_attrAllMap,{s,t})
end
end
function _caculatePurpleGoldAttrMap(a)
a._purpleGoldMorale=0
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
local b={}
local c={}
for d=1,a["purpleGold_level_attr_index"]do
local e=d
local f=g.databaseManager.armPurpleGoldUpReader:getRowById(e)
local h=f["purpleGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["purpleGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
local p=f.purpleGold_morale
a._purpleGoldMorale=a._purpleGoldMorale+p
end
for q,r in pairs(b)do
table.insert(a.purpleGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.purpleGold_attrAllMap,{s,t})
end
end
_TierMixin.defCalcHighGoldAttrMap(_M,"ColorGold","colorGold","armColorGoldUpReader",true)
_TierMixin.defCalcHighGoldAttrMap(_M,"TrayGold","trayGold","armTrayGoldUpReader",true)
function isWashAttrOpen(a)
local b=g.databaseManager.armWashConfigReader:getLevelRequire()
return a.progress_level>=b
end
function getWashPerAdd(a,b)
if(a.wash_per_attrMap[b])then
return a.wash_per_attrMap[b]/10000
end
return 0
end
_B(_M,"_calculateAttrBase",5186)
function initStarLevel(a,b)
local c=g.mainData.userdata.currentConfig["star_rank_level"]
a.star_level_index=b
a.star_level=a.star_level_index%c[2]
a.star_rank=(a.star_level_index-a.star_level)/c[2]
a.star_level_attr_index=a.star_level_index-a.star_rank
a.is_starMax=a.star_rank>=c[1]
end
function setStarLevel(a,b)
a:initStarLevel(b)
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
end
function isStarMax(a)return a.is_starMax end
function setReinforceLevel(a,b,c)
local d=a:getReinforceOpenGift(a.reinforce_level,b)
a.reinforce_level=b or 0
a.reinforce_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
return d
end
function getReinforceOpenGift(a,b,c)
local d=nil
for e,f in ipairsByKey(a.giftMap_strength)do
if(b<e and e<=c)then
d={["id"]=a.dbItem["id"],["gift_id"]=f}
end
end
return d
end
_B(_M,"addReinforceCost",1040)
function setProgressLevel(a,b,c)
a.progress_level=b or 0
a.progress_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
function isReinforced(a)return a.reinforce_level>1 end
function isProgressed(a)return a.progress_level>0 or a.progress_exp>0 end
function getProgressAttrMapTemp(a,b)
local c={}
for d,e in ipairs(a.dbItem["progress_add"])do
local f=e[1]
local g=e[2]
local h={f,g*b,g*(b+1)}
table.insert(c,h)
end
return c
end
function getProgressExp(a)
local b=a["dbItem"]["progress_exp_id"]
local c=a.progress_level
local d=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(b,c)
local e=a.progress_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(b,c)
return c,e,d
end
function getLevelTotalProgressExp(a,b)
if not b then
return
end
local c=a["dbItem"]["progress_exp_id"]
local d=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(c,b)
return d
end
_B(_M,"getReinforceAdd",5621,"getProgressAdd",5622,"getProgressCost",4696,"isProgressLimit",878)
function getProgressMax(a)
if(a["dbItem"]["quality"]>=6)then
return g.mainData.userdata.progressMax_arm_red
end
return g.mainData.userdata.progressMax_arm
end
_B(_M,"isReinforceLimit",880)
function getReinforceMax(a)return g.mainData.userdata.reinforceMax_arm end
_B(_M,"isTreasure",6)
function getSuitAttr(a)
local b={}
if(a.suit_record)then
for c,d in ipairs(a.suit_record["lock_num"])do
local e="astAttr"..c
table.insert(b,{num=d,attr=a.suit_record[e]})
end
end
return b
end
function getSuitAttrOfCompat(a)
local b={}
local c=a:getCurSuitOfCompat()
for d,e in pairs(c)do
local f=g.databaseManager.suitReader:getRowById(e)
local h="astAttr"..index
table.insert(b,{num=d,attr=f[h],suitId=e})
end
return b
end
_B(_M,"getCurSuit",4695)
function getCurSuitOfCompat(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData:getArmInfo(a.formationPos)
return b:getSuitArmOfCompat(a["dbItem"]["suit_id"])
end
return{},0,{}
end
_B(_M,"bindFormationPos",2994,"unbindFormationPos",2737,"getHeroInfo",2839)
function getArmInfo(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getArmInfo(a.formationPos)
end
return nil
end
function setToAddUnionNum(a,b)a.toAddUnionNum=ArmUtil:getArmUnionNum(a,b)end
function initGiftMap(a)
a.giftMap_strength={}
a.giftMap_advanced={}
a.giftMap_gold={}
a.giftMap_darkGold={}
a.giftMap_purpleGold={}
a.giftMap_colorGold={}
a.giftMap_trayGold={}
if not a:_tmSkipGildAndIronGold()then
a.giftMap_gildGold={}
a.giftMap_ironGold={}
end
a.giftMap_star={}
a.gift_attrMap={}
if(a["dbItem"]["strength_gift"])then
for b,c in ipairs(a["dbItem"]["strength_gift"])do
local d,e=c[1],c[2]
a.giftMap_strength[d]=e
end
end
if(a["dbItem"]["advanced_gift"])then
for f,g in ipairs(a["dbItem"]["advanced_gift"])do
local h,i=g[1],g[2]
a.giftMap_advanced[h]=i
end
end
if(a["dbItem"]["gold_gift"])then
for j,k in ipairs(a["dbItem"]["gold_gift"])do
local l,m=k[1],k[2]
a.giftMap_gold[l]=m
end
end
if(a["dbItem"]["darkGold_gift"])then
for n,o in ipairs(a["dbItem"]["darkGold_gift"])do
local p,q=o[1],o[2]
a.giftMap_darkGold[p]=q
end
end
if(a["dbItem"]["purpleGold_gift"])then
for r,s in ipairs(a["dbItem"]["purpleGold_gift"])do
local t,u=s[1],s[2]
a.giftMap_purpleGold[t]=u
end
end
if(a["dbItem"]["star_gift"])then
for v,w in ipairs(a["dbItem"]["star_gift"])do
local x,y=w[1],w[2]
a.giftMap_star[x]=y
end
end
a:updateColorGoldGiftMap()
a:updateTrayGoldGiftMap()
if not a:_tmSkipGildAndIronGold()then
a:updateGildGoldGiftMap()
a:updateIronGoldGiftMap()
end
end
_B(_M,"getNextStrengthGift",3308)
function getNextAdvancedGift(a)
for b,c in ipairsByKey(a.giftMap_advanced)do
if(b>a.progress_level)then
return c,b
end
end
end
_B(_M,"getNextGoldGift",3305,"getNextDarkGoldGift",3304,"getNextPurpleGoldGift",3306,"getCurStrengthGiftByLevel",4020)
function getCurAdvancedGiftByLevel(a,b)
local c=nil
for d,e in ipairsByKey(a.giftMap_advanced)do
if b>=d then
c=e
else
return c
end
end
return c
end
function getStrengthGift(a,b)return a.giftMap_strength[b]end
function getAdvancedGift(a,b)return a.giftMap_advanced[b]end
_B(_M,"getGoldGift",725,"getDarkGoldGift",724,"getPurpleGoldGift",726)
function _calculateGiftAttr(a)
a:_clearAttrMap(a.gift_attrMap)
for b,c in ipairsByKey(a.giftMap_strength)do
if(a.reinforce_level>=b)then
local d=g.databaseManager.herogiftReader:getRowById(c)
for e,f in ipairs(d["attri_ids"])do
local h=f[1]
local i=f[2]
table.insert(a.gift_attrMap,{h,i})
end
end
end
for j,k in ipairsByKey(a.giftMap_advanced)do
if(a.progress_level>=j)then
local l=g.databaseManager.herogiftReader:getRowById(k)
for m,n in ipairs(l["attri_ids"])do
local o=n[1]
local p=n[2]
table.insert(a.gift_attrMap,{o,p})
end
end
end
a:_calculateStarGiftAttr()
a:_calculateGoldGiftAttr()
a:_calculateColorGoldGiftAttr()
a:_calculateTrayGoldGiftAttr()
if not a:_tmSkipGildAndIronGold()then
a:_calculateGildGoldGiftAttr()
a:_calculateIronGoldGiftAttr()
end
end
function _calculateStarGiftAttr(a)
if(a.dbItem["star_gift"])then
for b,c in ipairs(a.dbItem["star_gift"])do
local d,e=c[1],c[2]
if(a.star_rank>=d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
for h,i in ipairs(f["attri_ids"])do
local j=i[1]
local k=i[2]
table.insert(a.gift_attrMap,{j,k})
end
end
end
end
end
function _calculateGoldGiftAttr(a)
if(a.dbItem["gold_gift"])then
for b,c in ipairs(a.dbItem["gold_gift"])do
local d,e=c[1],c[2]
if(a.gold_rank>=d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
for h,i in ipairs(f["attri_ids"])do
local j=i[1]
local k=i[2]
table.insert(a.gift_attrMap,{j,k})
end
end
end
end
end
_TierMixin.defCalcItemTierGiftAttr(_M,"ColorGold","colorGold")
_TierMixin.defCalcItemTierGiftAttr(_M,"TrayGold","trayGold")
_B(_M,"getNameWithProgressLevel",4779)
function setRefreshWashId(a,b)a.refreshWashId=b end
function addRefreshWashCost(a)a.washNum=a.washNum+1 end
function setCurrentWashId(a,b)
a.currentWashId=b
a:_calculateWashAttr()
a:_setCalculateFlag()
end
function isWashed(a)return a.currentWashId end
function exchangeArmWashAttr(a,b,c)
a.currentWashId=b
a.washNum=c
a:_calculateWashAttr()
a:_setCalculateFlag()
end
function canWash(a)
return a.progress_level>=g.databaseManager.armWashConfigReader:getLevelRequire()
end
function changeToRed(a)
if(a.dbItem["if_red"]==1 and a.dbItem["red_arm_id"])then
a.to_red_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["red_arm_id"],a)
end
a:resetDataByTid(a.dbItem["red_arm_id"])
a:_init()
a:_calculateAttr()
a:initSuit()
a:_setCalculateFlag()
end
end
function armEvolve(a)
if(a.dbItem["if_upgrade"]==1 and a.dbItem["upgrade_arm_id"])then
a.to_evolve_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["upgrade_arm_id"],a)
end
a:resetDataByTid(a.dbItem["upgrade_arm_id"])
a:_init()
a:_calculateAttr()
a:initSuit()
a:_setCalculateFlag()
end
end
function rebornEvolve(a)
local b=a.to_evolve_tid
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a.to_evolve_tid=nil
a:_init()
a:_calculateAttr()
a:initSuit()
end
function reborn(a)
if(a.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED)then
a.to_evolve_tid=nil
a:initStarLevel(0)
local b=a.to_red_tid or a.dbItem["orange_arm_id"]
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a:rebornCheckRuneId(b)
a:_init()
a:_calculateAttr()
a:initSuit()
end
end
_B(_M,"isCanActivateUnion",8,"getStarAttrMapTemp",7492)
function getStarRankAndLevelWithLevelIndex(a,b)
local c=g.mainData.userdata.currentConfig["star_rank_level"]
local d=b%c[2]
local e=(b-d)/c[2]
return e,d
end
_TierMixin.defItemLevelUp(_M,"Gold","gold","gold_id",false,false,nil)
_TierMixin.defSetItemRankAndLevel(_M,"DarkGold","darkGold","arm_dark_gold_num",true)
_TierMixin.defSetItemRankAndLevel(_M,"Gold","gold","arm_gold_number",true)
_TierMixin.defNextRankAndLevel(_M,"Gold","gold","arm_gold_number")
_TierMixin.defIsMaxOnly(_M,"Gold","gold")
_TierMixin.defIsMaxOnly(_M,"DarkGold","darkGold")
_TierMixin.defIsMaxOnly(_M,"PurpleGold","purpleGold")
_TierMixin.defIsMaxOnly(_M,"ColorGold","colorGold")
_TierMixin.defIsMaxOnly(_M,"TrayGold","trayGold")
_TierMixin.defGetRankOnly(_M,"Gold","gold")
_TierMixin.defGetRankOnly(_M,"DarkGold","darkGold")
_TierMixin.defGetRankOnly(_M,"PurpleGold","purpleGold")
_TierMixin.defGetRankOnly(_M,"ColorGold","colorGold")
_TierMixin.defGetRankOnly(_M,"TrayGold","trayGold")
function isCanUpGold(a)
local b=g.mainData.userdata.currentConfig["arm_gold_limit"]
if g.mainData.userdata.level<b[1]then
return false
end
local c=a["dbItem"]["gold_open"]
if c and c==1 then
return true
end
return false
end
_TierMixin.defIsUp(_M,"Gold","gold",false)
_TierMixin.defIsUp(_M,"DarkGold","darkGold",false)
_TierMixin.defIsUp(_M,"PurpleGold","purpleGold",false)
_TierMixin.defIsUp(_M,"ColorGold","colorGold",true)
_TierMixin.defIsUp(_M,"TrayGold","trayGold",true)
function goldReborn(a)
if a.is_goldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_gold"],a)
a:rebornCheckRuneId(a.dbItem["before_gold"])
a:resetDataByTid(a.dbItem["before_gold"])
end
a:setGoldRankAndLevel(0,0)
a:_init()
a:initSuit()
a:_calculateAttr()
end
function darkGoldReborn(a)
if a.is_darkGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_darkGold"],a)
a:resetDataByTid(a.dbItem["before_darkGold"])
a.to_darkGold_tid=nil
end
a:setDarkGoldRankAndLevel(0,0)
a:_init()
a:initSuit()
a:_calculateAttr()
end
function rebornGoldAndEvolve(a)
local b=a:getDecomposeId()
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a:setGoldRankAndLevel(0,0)
a:rebornCheckRuneId(b)
a.to_evolve_tid=nil
a.to_gold_tid=nil
a:_init()
a:_calculateAttr()
a:initSuit()
end
function rebornCheckRuneId(a,b)
local c=g.itemFactory:getRecord(b)
local d=g.mainData.userdata.currentConfig.rune_arm_limit
local e={}
for f,h in ipairs(d)do
e[h[1]]=h[2]
end
local i=e[c.quality]or 0
if a.runeId>i then
a.runeId=i
end
end
function getIsLock(a)return a.refineryLock end
_B(_M,"getMorale",63)
function getPurpleGoldMorale(a)return a._purpleGoldMorale end
_TierMixin.defMaxMorale(_M,"getMaxMorale","darkGold_open",false,"arm_dark_gold_num","armDarkGoldUpReader","morale")
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","purpleGold_open",false,"arm_purpleGold_number","armPurpleGoldUpReader","purpleGold_morale")
_TierMixin.defItemLevelUp(_M,"DarkGold","darkGold","darkGold_id",true,false,nil)
_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","arm_dark_gold_num")
_B(_M,"isCanUpDarkGold",2742)
_TierMixin.defIsCanUp(_M,"PurpleGold","NODE_166","dbItem","purpleGold_open")
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_185","dbItem","colorGold_open")
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_226","dbItem","trayGold_open")
_TierMixin.defItemLevelUp(_M,"PurpleGold","purpleGold","after_purpleGold",true,false,nil)
_TierMixin.defItemLevelUp(_M,"ColorGold","colorGold","after_colorGold",true,false,nil)
_TierMixin.defItemLevelUp(_M,"TrayGold","trayGold","after_trayGold",true,false,nil)
_TierMixin.defItemReborn(_M,"PurpleGold","purpleGold","before_purpleGold","route",false,false,nil,false)
_TierMixin.defItemReborn(_M,"ColorGold","colorGold","before_colorGold","colorGoldRoute",true,false,nil,false)
_TierMixin.defItemReborn(_M,"TrayGold","trayGold","before_trayGold","trayGoldRoute",true,false,nil,false)
_TierMixin.defSetItemRankAndLevel(_M,"PurpleGold","purpleGold","arm_purpleGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","arm_purpleGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"ColorGold","colorGold","arm_colorGold_number",true)
_TierMixin.defSetItemRankAndLevel(_M,"TrayGold","trayGold","jewel_trayGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"ColorGold","colorGold","jewel_colorGold_number")
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","arm_trayGold_number")
_TierMixin.defSetGifts(_M,"ColorGold","colorGold","armColorGoldGiftReader")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","armTrayGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"ColorGold","colorGold","isPurpleGoldMax","colorgift","armColorGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"TrayGold","trayGold","isPurpleGoldMax","trayGoldgift","armTrayGoldGiftReader")
_B(_M,"getSuitOfCrossOver",4695)
_TierMixin.defItemLevelUp(_M,"GildGold","gildGold","after_gildGold",true,false,nil)
_TierMixin.defGetRankOnly(_M,"GildGold","gildGold")
_TierMixin.defIsMaxOnly(_M,"GildGold","gildGold")
_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","arm_gildGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"GildGold","gildGold","arm_gildGold_number",true)
_TierMixin.defItemReborn(_M,"GildGold","gildGold","before_gildGold","gildGoldRoute",true,false,nil,false)
_TierMixin.defSetGifts(_M,"GildGold","gildGold","armGildGoldGiftReader")
_TierMixin.defCalcHighGoldAttrMap(_M,"GildGold","gildGold","armGildGoldUpReader",true)
_TierMixin.defUpdateItemGiftMap(_M,"GildGold","gildGold","isTrayGoldMax","gildGoldgift","armGildGoldGiftReader")
_TierMixin.defCalcItemTierGiftAttr(_M,"GildGold","gildGold")
_TierMixin.defIsUp(_M,"GildGold","gildGold",true)
_TierMixin.defIsCanUp(_M,"GildGold","NODE_259","dbItem","gildGold_open")
_TierMixin.defItemLevelUp(_M,"IronGold","ironGold","after_ironGold",true,false,nil)
_TierMixin.defGetRankOnly(_M,"IronGold","ironGold")
_TierMixin.defIsMaxOnly(_M,"IronGold","ironGold")
_TierMixin.defNextRankAndLevel(_M,"IronGold","ironGold","jewel_ironGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"IronGold","ironGold","jewel_ironGold_number",true)
_B(_M,"ironGoldReborn",6364)
_TierMixin.defSetGifts(_M,"IronGold","ironGold","armIronGoldGiftReader")
_TierMixin.defCalcHighGoldAttrMap(_M,"IronGold","ironGold","armIronGoldUpReader",true)
_TierMixin.defUpdateItemGiftMap(_M,"IronGold","ironGold","isTrayGoldMax","ironGoldgift","armIronGoldGiftReader")
_TierMixin.defCalcItemTierGiftAttr(_M,"IronGold","ironGold")
_TierMixin.defIsUp(_M,"IronGold","ironGold",false)
_B(_M,"isCanUpIronGold",6)
_TierMixin.defIsAddGift(_M,"IronGold","ironGold")
_B(_M,"_tmSkipGildAndIronGold",6) end end,true)
_R("game/struct/item/AwakeFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="awakeData"
_checkReaderName="awakeInfoReader"
_missingEntityLabel="觉醒装备" end)
_R("game/struct/item/AwakeItem",function()return function(...) module(...,seeall("game.struct.item.TreasureItem"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
value_per=nil
unlock_map=nil
function _init(a)super._init(a)a:initUnlockMap()end
function getNameWithProgressLevel(a)
local b=a.dbItem["name"]
if(a.progress_level>=1)then
b=string.format("%s+%s",b,a.progress_level)
end
return b
end
function initUnlockMap(a)
a.unlock_map={}
for b,c in ipairs(a["dbItem"]["advanced_gift"])do
local d,e=c[1],c[2]
a.unlock_map[d]={"gift",e}
end
for f,g in ipairs(a["dbItem"]["progress_per_add"])do
local h,i=g[1],g[2]
a.unlock_map[h]={"per",i}
end
end
function getNextUnlock(a)
for b,c in ipairsByKey(a.unlock_map)do
if(b>a.progress_level)then
return c,b
end
end
end
function isEnableAwakeArm(a)
local b=a:getHeroInfo()
if(b==nil)then
return false
end
local c=b.record["awake_arm"][1]
local d=b.record["awake_gift"]
local e,f=d[1],d[2]
return((a["dbItem"]["id"]==c or a["dbItem"]["id"]==b.record["awake_arm"][2]or a["dbItem"]["id"]==b.record["awake_arm"][3])
and a["progress_level"]>=f)
end
function _calculateAttr(a)
a:_calculateGiftAttr()
a:_calculateFinalPerAdd()
a:_clearAttrMap(a.attrMap)
a:_clearAttrMap(a.progress_attrMap)
a:_clearAttrMap(a.star_attrMap)
a:_clearAttrMap(a.gold_attrMap)
a:_clearAttrMap(a.gold_attrAllMap)
a:_clearAttrMap(a.darkGold_attrMap)
a:_clearAttrMap(a.darkGold_attrAllMap)
a:_clearAttrMap(a.purpleGold_attrMap)
a:_clearAttrMap(a.purpleGold_attrAllMap)
a:_clearAttrMap(a.colorGold_attrMap)
a:_clearAttrMap(a.colorGold_attrAllMap)
a:_clearAttrMap(a.trayGold_attrMap)
a:_clearAttrMap(a.trayGold_attrAllMap)
if not a:_tmIsAwakeTM()then
a:_clearAttrMap(a.gildGold_attrMap)
a:_clearAttrMap(a.gildGold_attrAllMap)
a:_clearAttrMap(a.ironGold_attrMap)
a:_clearAttrMap(a.ironGold_attrAllMap)
end
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level)*a.value_per,a:_calculateAttrBase(d,a.reinforce_level+1)*a.value_per}
table.insert(a.attrMap,e)
end
for f,g in ipairs(a.dbItem["progress_add"])do
local h=g[1]
local i=g[2]
local j={h,i*a.progress_level*a.value_per,i*(a.progress_level+1)*a.value_per}
table.insert(a.progress_attrMap,j)
end
if(a.dbItem["star_add"])then
for k,l in ipairs(a.dbItem["star_add"])do
local m=l[1]
local n=l[2]
local o={m,n*a.star_level}
table.insert(a.star_attrMap,o)
end
end
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
if not a:_tmIsAwakeTM()then
a:_caculateGildGoldAttrMap()
a:_caculateIronGoldAttrMap()
end
end
function _calculateFinalPerAdd(a)
a.value_per=1
local b=a["dbItem"]["progress_per_add"]
for c,d in ipairs(b)do
local e,f=d[1],d[2]
if(a.progress_level>=e)then
a.value_per=a.value_per+f/10000
end
end
end
function _caculateGoldAttrMap(a)
a.gold_attrMap={}
a.gold_attrAllMap={}
local b={}
local c={}
for d=1,a["gold_level_attr_index"]do
local e=a["dbItem"]["gold_attr"][d]
local f=g.databaseManager.awakeGoldUpReader:getRowById(e)
local h=f["attr"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
end
for p,q in pairs(b)do
table.insert(a.gold_attrMap,{p,q})
end
for r,s in pairs(c)do
table.insert(a.gold_attrAllMap,{r,s})
end
end
function _caculateDarkGoldAttrMap(a)
a._morale=0
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
local b={}
local c={}
for d=1,a["darkGold_level_attr_index"]do
local e=d
local f=g.databaseManager.awakeDarkGoldUpReader:getRowById(e)
local h=f["darkGold_attrs"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["darkGold_attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsAwakeTM()then
local p=f.morale
a._morale=a._morale+p
end
end
for q,r in pairs(b)do
table.insert(a.darkGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.darkGold_attrAllMap,{s,t})
end
end
function _caculatePurpleGoldAttrMap(a)
a._purpleGoldMorale=0
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
if a.route<=0 then return end
local b={}
local c={}
for d=1,a["purpleGold_level_attr_index"]do
local e=d
local f=g.databaseManager.awakePurpleGoldUpReader:getRowById(e)
local h=f["purpleGold_atts"..a.route]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["purpleGold_all_atts"..a.route]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsAwakeTM()then
local p=f.purpleGold_morale
a._purpleGoldMorale=a._purpleGoldMorale+p
end
end
for q,r in pairs(b)do
table.insert(a.purpleGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.purpleGold_attrAllMap,{s,t})
end
end
function _caculateColorGoldAttrMap(a)
a._colorGoldMorale=0
a._colorGoldGiftPoint=0
a.colorGold_attrMap={}
a.colorGold_attrAllMap={}
local b={}
local c={}
for d=1,a["colorGold_level_attr_index"]do
local e=d
local f=g.databaseManager.awakeColorGoldUpReader:getRowById(e)
local h=f["colorGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["colorGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsAwakeTM()then
local p=f.colorGold_morale
a._colorGoldMorale=a._colorGoldMorale+p
end
local q=f.colorGold_gift_point
a._colorGoldGiftPoint=a._colorGoldGiftPoint+q
end
for r,s in pairs(b)do
table.insert(a.colorGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.colorGold_attrAllMap,{t,u})
end
end
function _caculateTrayGoldAttrMap(a)
a._trayGoldMorale=0
a._trayGoldGiftPoint=0
a.trayGold_attrMap={}
a.trayGold_attrAllMap={}
local b={}
local c={}
for d=1,a["trayGold_level_attr_index"]do
local e=d
local f=g.databaseManager.awakeTrayGoldUpReader:getRowById(e)
local h=f["trayGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["trayGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsAwakeTM()then
local p=f.trayGold_morale
a._trayGoldMorale=a._trayGoldMorale+p
end
local q=f.trayGold_gift_point
a._trayGoldGiftPoint=a._trayGoldGiftPoint+q
end
for r,s in pairs(b)do
table.insert(a.trayGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.trayGold_attrAllMap,{t,u})
end
end
_TierMixin.defMaxMorale(_M,"getMaxMorale","darkGold_open",false,"jewel_darkGold_number","awakeDarkGoldUpReader","morale")
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","purpleGold_open",false,"jewel_darkGold_number","awakePurpleGoldUpReader","purpleGold_morale")
function setProgressLevel(a,b,c)
super.setProgressLevel(a,b,c)
a:setCalculateAwakeFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
end
function darkGoldLevelUp(a)
local b,c=a:getNextDarkGoldRankAndLevel()
a:setDarkGoldRankAndLevel(b,c)
if a.is_darkGoldMax then
a.to_darkGold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["darkGold_id"],a)
end
a:resetDataByTid(a.dbItem["darkGold_id"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if a.formationPos and not a:_tmIsAwakeTM()then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function purpleGoldLevelUp(a)
local b,c=a:getNextPurpleGoldRankAndLevel()
a:setPurpleGoldRankAndLevel(b,c)
if a.is_purpleGoldMax then
a.to_purpleGold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_purpleGold"],a)
end
a:resetDataByTid(a.dbItem["after_purpleGold"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if a.formationPos and not a:_tmIsAwakeTM()then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function bindFormationPos(a,b)
super.bindFormationPos(a,b)
if not a:_tmIsAwakeTM()then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
end
a:setCalculateAwakeFlag()
end
function unbindFormationPos(a)
super.unbindFormationPos(a)
if not a:_tmIsAwakeTM()then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
end
a:setCalculateAwakeFlag()
end
function setCalculateAwakeFlag(a)
local b=a:getHeroInfo()
if(b)then
b.heroAttrInfo:setCalculateFlag()
end
end
function getProgressMax(a)
if(a["dbItem"]["quality"]>=6)then
return g.mainData.userdata.progressMax_awake_red
end
return g.mainData.userdata.progressMax_awake
end
function changeTid(a,b)
a:resetDataByTid(b)
a:_init()
a:_calculateAttr()
if a.to_red_tid and a.to_red_tid>0 then
a.to_red_tid=a.dbItem["orange_arm_id"]
end
if a.is_goldMax then
a.to_gold_tid=a.dbItem["before_gold"]
end
if a.is_darkGoldMax then
a.to_darkGold_tid=a.dbItem["before_darkGold"]
end
if a.is_purpleGoldMax then
a.to_purpleGold_tid=a.dbItem["before_purpleGold"]
end
end
function reborn(a)
if(a.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED)then
a.star_level=0
a:_init()
a:_calculateAttr()
end
end
_B(_M,"darkGoldReborn",5927)
_TierMixin.defSetItemRankAndLevel(_M,"Gold","gold","jewel_gold_number",true)
_TierMixin.defSetItemRankAndLevel(_M,"DarkGold","darkGold","jewel_darkGold_number",true)
_TierMixin.defSetItemRankAndLevel(_M,"PurpleGold","purpleGold","jewel_purpleGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"Gold","gold","jewel_gold_number")
_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","jewel_darkGold_number")
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","jewel_purpleGold_number")
function isCanUpGold(a)
local b=g.mainData.userdata.currentConfig["jewel_gold_limit"]
if g.mainData.userdata.level<b[1]then
return false
end
local c=a["dbItem"]["gold_open"]
if c and c==1 then
return true
end
return false
end
_TierMixin.defIsCanUp(_M,"DarkGold","NODE_140","dbItem","darkGold_open")
_TierMixin.defIsCanUp(_M,"PurpleGold","NODE_164","dbItem","purpleGold_open")
function initGiftMap(a)
a.giftMap_strength={}
a.giftMap_advanced={}
a.giftMap_gold={}
a.giftMap_darkGold={}
a.giftMap_purpleGold={}
a.giftMap_colorGold={}
a.giftMap_trayGold={}
if not a:_tmIsAwakeTM()then
a.giftMap_gildGold={}
a.giftMap_ironGold={}
end
a.giftMap_star={}
a.gift_attrMap={}
if(a["dbItem"]["strength_gift"])then
for b,c in ipairs(a["dbItem"]["strength_gift"])do
local d,e=c[1],c[2]
a.giftMap_strength[d]=e
end
end
if(a["dbItem"]["advanced_gift"])then
for f,g in ipairs(a["dbItem"]["advanced_gift"])do
local h,i=g[1],g[2]
a.giftMap_advanced[h]=i
end
end
if(a["dbItem"]["gold_gift"])then
for j,k in ipairs(a["dbItem"]["gold_gift"])do
local l,m=k[1],k[2]
a.giftMap_gold[l]=m
end
end
if(a["dbItem"]["darkGold_gift"])then
for n,o in ipairs(a["dbItem"]["darkGold_gift"])do
local p,q=o[1],o[2]
a.giftMap_darkGold[p]=q
end
end
if(a.route and a.route>0 and a["dbItem"]["purpleGold_gift"..a.route])then
for r,s in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local t,u=s[1],s[2]
a.giftMap_purpleGold[t]=u
end
end
if(a["dbItem"]["star_gift"])then
for v,w in ipairs(a["dbItem"]["star_gift"])do
local x,y=w[1],w[2]
a.giftMap_star[x]=y
end
end
a:updateColorGoldGiftMap()
a:updateTrayGoldGiftMap()
if not a:_tmIsAwakeTM()then
a:updateGildGoldGiftMap()
a:updateIronGoldGiftMap()
end
end
_TierMixin.defSetGifts(_M,"ColorGold","colorGold","awakeColorGoldGiftReader")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","awakeTrayGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"ColorGold","colorGold","isPurpleGoldMax","colorgift","awakeColorGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"TrayGold","trayGold","isPurpleGoldMax","trayGoldgift","awakeTrayGoldGiftReader")
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_188","dbItem","colorGold_open")
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_226","dbItem","trayGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"TrayGold","trayGold","jewel_trayGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","jewel_trayGold_number")
_B(_M,"gildGoldLevelUp",7477)
_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","jewel_gildGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"GildGold","gildGold","jewel_gildGold_number",true)
_TierMixin.defSetGifts(_M,"GildGold","gildGold","awakeGildGoldGiftReader")
function _caculateGildGoldAttrMap(a)
a._gildGoldMorale=0
a._gildGoldGiftPoint=0
a.gildGold_attrMap={}
a.gildGold_attrAllMap={}
local b={}
local c={}
print("gildGold_level_attr_index===",a["gildGold_level_attr_index"])
for d=1,a["gildGold_level_attr_index"]do
local e=d
local f=g.databaseManager.awakeGildGoldUpReader:getRowById(e)
local h=f["gildGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["gildGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
local p=f.gildGold_morale
a._gildGoldMorale=a._gildGoldMorale+p
local q=f.gildGold_gift_point
a._gildGoldGiftPoint=a._gildGoldGiftPoint+q
end
for r,s in pairs(b)do
table.insert(a.gildGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.gildGold_attrAllMap,{t,u})
end
end
_TierMixin.defUpdateItemGiftMap(_M,"GildGold","gildGold","isTrayGoldMax","gildGoldgift","awakeGildGoldGiftReader")
_TierMixin.defIsCanUp(_M,"GildGold","NODE_248","dbItem","gildGold_open")
function ironGoldLevelUp(a)
local b,c=a:getNextIronGoldRankAndLevel()
print("======",b,c)
a:setIronGoldRankAndLevel(b,c)
if a.is_ironGoldMax then
a.to_ironGold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_ironGold"],a)
end
a:resetDataByTid(a.dbItem["after_ironGold"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
_TierMixin.defGetRankOnly(_M,"IronGold","ironGold")
_TierMixin.defIsMaxOnly(_M,"IronGold","ironGold")
_TierMixin.defNextRankAndLevel(_M,"IronGold","ironGold","jewel_ironGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"IronGold","ironGold","jewel_ironGold_number",true)
_B(_M,"ironGoldReborn",6364)
_TierMixin.defSetGifts(_M,"IronGold","ironGold","awakeIronGoldGiftReader")
function _caculateIronGoldAttrMap(a)
a._ironGoldMorale=0
a._ironGoldGiftPoint=0
a.ironGold_attrMap={}
a.ironGold_attrAllMap={}
local b={}
local c={}
print("ironGold_level_attr_index===",a["ironGold_level_attr_index"])
for d=1,a["ironGold_level_attr_index"]do
local e=d
local f=g.databaseManager.awakeIronGoldUpReader:getRowById(e)
local h=f["ironGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["ironGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
local p=f.ironGold_morale or 0
a._ironGoldMorale=a._ironGoldMorale+p
local q=f.ironGold_gift_point
a._ironGoldGiftPoint=a._ironGoldGiftPoint+q
end
for r,s in pairs(b)do
table.insert(a.ironGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.ironGold_attrAllMap,{t,u})
end
end
function updateIronGoldGiftMap(a)
local b={}
a.ironGoldRoute=1
if a:isTrayGoldMax()and a.ironGoldRoute and a.ironGoldRoute>0 then
for c,d in ipairs(a.dbItem.ironGoldgift[a.ironGoldRoute])do
local e=a.ironGoldGifts[d]
if e and e>0 then
local f=g.databaseManager.awakeIronGoldGiftReader:getRowById(d)
table.insert(b,f.giftid[e])
end
end
end
a.giftMap_ironGold=b
end
_TierMixin.defCalcItemTierGiftAttr(_M,"IronGold","ironGold")
_TierMixin.defIsCanUp(_M,"IronGold","NODE_272","dbItem","ironGold_open")
_B(_M,"_tmIsAwakeTM",6) end end,true)
_R("game/struct/item/BaseCompanionAnimalItem",function()return function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_M=getfenv(1)
local _TierMixin=_RS"item.TieredProgressionMixin"
_companionPrefix="godAnimal"
_companionLabel="神兽"
_defaultAttrRate=0
_redRankKey="godAnimal_red_rank"
_redLevelKey="godAnimal_red_level"
function initData(a,b,c,d)
super.initData(a,b,c,d)
a.reinforce_level=a.text["reinforce_level"]or 1
a.reinforce_exp=a.text["reinforce_exp"]or 0
a.reinforce_cost=a.text["reinforce_cost"]or 0
a.star_level=a.text["star_level"]or 0
a.progress_level=a.text["progress_level"]or 0
a.progress_exp=a.text["progress_exp"]or 0
a.attrRate=a._defaultAttrRate
a.formationBind=nil
a.protectionPos=nil
a:setRedRankAndLevel(a.text[a._redRankKey]or 0,a.text[a._redLevelKey]or 0)
a:setGoldRankAndLevel(a.text["gold_rank"]or 0,a.text["gold_level"]or 0)
a:setDarkGoldRankAndLevel(a.text["dark_gold_rank"]or 0,a.text["dark_gold_level"]or 0)
a:setPurpleGoldRankAndLevel(a.text["purple_gold_rank"]or 0,a.text["purple_gold_level"]or 0,a.text["purple_gold_route"]or 0)
a:setColorGoldRankAndLevel(a.text["color_gold_rank"]or 0,a.text["color_gold_level"]or 0)
a:setColorGoldGifts(a.text["color_gold_gift_arr"]or{})
a.colorGoldRoute=a.text["color_gold_route"]or 0
if a.is_colorGoldMax then
a.to_colorGold_tid=a.dbItem["before_colorGold"]
end
a:setTrayGoldRankAndLevel(a.text["nirvana_gold_rank"]or 0,a.text["nirvana_gold_level"]or 0)
a:setTrayGoldGifts(a.text["nirvana_gold_gift_arr"]or{})
a.trayGoldRoute=a.text["nirvana_gold_route"]or 0
if a.is_trayGoldMax then
a.to_trayGold_tid=a.dbItem["before_trayGold"]
end
a:_init()
a:_calculateAttr()
a:_calculateProgressAttr()
end
function initDataByTid(a,b)
super.initDataByTid(a,b)
a.reinforce_level=1
a.reinforce_exp=0
a.reinforce_cost=0
a.star_level=0
a.progress_level=0
a.progress_exp=0
a.attrRate=a._defaultAttrRate
a:setRedRankAndLevel(0,0)
a:setGoldRankAndLevel(0,0)
a:setDarkGoldRankAndLevel(0,0)
a:setPurpleGoldRankAndLevel(0,0,0)
a:setColorGoldRankAndLevel(0,0)
a:setColorGoldGifts({})
a.colorGoldRoute=0
a:setTrayGoldRankAndLevel(0,0)
a:setTrayGoldGifts({})
a.trayGoldRoute=0
a:_init()
a:_calculateAttr()
a:_calculateProgressAttr()
end
function _calculateUnionAttr(a)
a.unionAttrMap={}
if a.formationBind then
for b,c in ipairs(a.unionInfo["union_list"])do
if c["state"]==true then
for d,e in ipairs(c["record"]["attributes"])do
local f,g=e[1],e[2]
a.unionAttrMap[f]=(a.unionAttrMap[f]or 0)+g
end
end
end
end
end
function bindFormation(a)
if a.formationBind~=nil then
Logger.showFatal("bindFormation "..a._companionLabel.."还没有解绑")
return
end
if a.protectionPos~=nil then
a.protectionPos=nil
end
a.formationBind=true
a.unionInfo:initState()
a:_calculateUnionAttr()
a:_setCalculateFlag()
end
function unbindFormation(a)
if a.formationBind==nil then
Logger.showFatal("unbindFormation "..a._companionLabel.."还没有绑定")
return
end
a.formationBind=nil
a.unionInfo:clearState()
a:_calculateUnionAttr()
a:_setCalculateFlag()
end
function initUnionInfo(a)
a.unionInfo=a._unionInfoClass:new()
a.unionInfo:init(a.dbItem,a.dbItem["name"])
end
function getReinforceMax(a)return g.mainData.userdata.reinforceMax_godAnimal end
function getStarMax(a)return g.mainData.userdata.starMax_godAnimal end
function getProgressMax(a)return g.mainData.userdata.progressMax_godAnimal end
function _caculateRedAttrMap(a)
a.red_attrMap={}
a.red_attrAllMap={}
a.red_get_attr_Map={}
a.red_get_attr_allMap={}
for b=1,a["red_level_attr_index"]do
local c=a["dbItem"]["red_attr"][b]
local d=g.databaseManager[a._companionPrefix.."GoldUpReader"]:getRowById(c)
local e=d["attr"]or{}
for f,h in pairs(e)do
local i=a.red_get_attr_Map[h[1]]or 0
a.red_get_attr_Map[h[1]]=i+h[2]
end
local j=d["attrs_all"]or{}
for k,l in pairs(j)do
local m=a.red_get_attr_allMap[l[1]]or 0
a.red_get_attr_allMap[l[1]]=m+l[2]
end
end
for n,o in pairs(a.red_get_attr_Map)do
table.insert(a.red_attrMap,{n,o})
end
for p,q in pairs(a.red_get_attr_allMap)do
table.insert(a.red_attrAllMap,{p,q})
end
end
function _caculateGoldAttrMap(a)
a.gold_attrMap={}
a.gold_attrAllMap={}
a.gold_get_attr_Map={}
a.gold_get_attr_allMap={}
for b=1,a["gold_level_attr_index"]do
local c=a["dbItem"]["gold_attr"][b]
local d=g.databaseManager[a._companionPrefix.."GoldUpReader"]:getRowById(c)
local e=d["attr"]or{}
for f,h in pairs(e)do
local i=a.gold_get_attr_Map[h[1]]or 0
a.gold_get_attr_Map[h[1]]=i+h[2]
end
local j=d["attrs_all"]or{}
for k,l in pairs(j)do
local m=a.gold_get_attr_allMap[l[1]]or 0
a.gold_get_attr_allMap[l[1]]=m+l[2]
end
end
for n,o in pairs(a.gold_get_attr_Map)do
table.insert(a.gold_attrMap,{n,o})
end
for p,q in pairs(a.gold_get_attr_allMap)do
table.insert(a.gold_attrAllMap,{p,q})
end
end
function getNextRedRankAndLevel(a)
local b=g.mainData.userdata.currentConfig[a._companionPrefix.."_red_number"]
local c=a.red_level+1
local d=a.red_rank
if(c>=b[2])then
c=0
d=a.red_rank+1
end
return d,c
end
function getNextGoldRankAndLevel(a)
local b=g.mainData.userdata.currentConfig[a._companionPrefix.."_gold_number"]
local c=a.gold_level+1
local d=a.gold_rank
if(c>=b[2])then
c=0
d=a.gold_rank+1
end
return d,c
end
function getNextDarkGoldRankAndLevel(a)
local b=g.mainData.userdata.currentConfig[a._companionPrefix.."_darkGold_number"]
local c=a.darkGold_level+1
local d=a.darkGold_rank
if(c>=b[2])then
c=0
d=a.darkGold_rank+1
end
return d,c
end
function getNextColorGoldRankAndLevel(a)
local b=g.mainData.userdata.currentConfig[a._companionPrefix.."_colorGold_number"]
local c=a.colorGold_level+1
local d=a.colorGold_rank
if(c>=b[2])then
c=0
d=a.colorGold_rank+1
end
return d,c
end
function setColorGoldGifts(a,b)
local c=0
a.colorGoldGifts=toarray(b)
for d,e in pairs(a.colorGoldGifts)do
local f=g.databaseManager[a._companionPrefix.."ColorGoldGiftReader"]:getRowById(d)
for h=1,e do
c=c+f.cost[h]
end
end
a._colorGoldGiftPointUsed=c
end
function updateColorGoldGiftMap(a)
local b={}
if a:isPurpleGoldMax()and a.colorGoldRoute and a.colorGoldRoute>0 then
for c,d in ipairs(a.dbItem.colorgift[a.colorGoldRoute])do
local e=a.colorGoldGifts[d]
if e and e>0 then
local f=g.databaseManager[a._companionPrefix.."ColorGoldGiftReader"]:getRowById(d)
table.insert(b,f["giftid"..a.origin_quality][e])
end
end
end
a.giftMap_colorGold=b
end
function getNextTrayGoldRankAndLevel(a)
local b=g.mainData.userdata.currentConfig[a._companionPrefix.."_trayGold_number"]
local c=a.trayGold_level+1
local d=a.trayGold_rank
if(c>=b[2])then
c=0
d=a.trayGold_rank+1
end
return d,c
end
function setTrayGoldGifts(a,b)
local c=0
a.trayGoldGifts=toarray(b)
for d,e in pairs(a.trayGoldGifts)do
local f=g.databaseManager[a._companionPrefix.."TrayGoldGiftReader"]:getRowById(d)
for h=1,e do
c=c+f.cost[h]
end
end
a._trayGoldGiftPointUsed=c
end
function updateTrayGoldGiftMap(a)
local b={}
if a:isPurpleGoldMax()and a.trayGoldRoute and a.trayGoldRoute>0 then
for c,d in ipairs(a.dbItem.colorgift[a.trayGoldRoute])do
local e=a.trayGoldGifts[d]
if e and e>0 then
local f=g.databaseManager[a._companionPrefix.."TrayGoldGiftReader"]:getRowById(d)
table.insert(b,f["giftid"..a.origin_quality][e])
end
end
end
a.giftMap_trayGold=b
end
_B(_M,"_setCalculateFlag",2)
function unionInfoInitState(a,b)a.unionInfo:initState(a.bindFormation,b)end
function getUnionInfo(a)return a.unionInfo end
function _calculateUnionAttr(a)
a.unionAttrMap={}
if a.formationBind then
for b,c in ipairs(a.unionInfo["union_list"])do
if(c["state"]==true)then
for d,e in ipairs(c["record"]["base_ids_per"])do
local f=a.unionAttrMap[e[1]]or 0
a.unionAttrMap[e[1]]=f+e[2]
end
end
end
end
end
_B(_M,"setIndex",578,"getReinforceExp",5647)
function getProgressExp(a)
local b=a.progress_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["progress_en_id"],b)
local d=a.progress_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["progress_en_id"],b)
return b,d,c
end
function getLevelTotalProgressExp(a,b)
if not b then
return
end
local c=a["dbItem"]["progress_en_id"]
local d=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(c,b)
return d
end
_B(_M,"setReinforceLevel",3526,"addReinforceCost",1040,"setStarLevel",2293)
function setProgressLevel(a,b,c)
a.progress_level=b or 0
a.progress_exp=c or 0
a:_calculateProgressAttr()
a:_setCalculateFlag()
end
function isReinforced(a)return a.reinforce_exp>0 end
function getReinforceAdd(a,b)
local c={}
local d=a:getReinforceRate()
for e,f in ipairs(d)do
local g=f[1]
local h=f[2]
local i={g,h*b}
table.insert(c,i)
end
return c
end
function getStarAdd(a,b)
local c={}
for d,e in ipairs(a.dbItem["star_ids"])do
local f=e[1]
local g=e[2]
local h={f,g*b}
table.insert(c,h)
end
return c
end
function getProgressAdd(a,b)
local c={}
for d,e in ipairs(a.dbItem["progress_ids"])do
local f=e[1]
local g=e[2]
local h={f,g*b}
table.insert(c,h)
end
return c
end
_B(_M,"getProgressCost",4696,"isReinforceLimit",880)
function isStarLimit(a)return a.star_level>=a:getStarMax()end
_B(_M,"isProgressLimit",878,"isTreasure",6)
function setProtectionPos(a,b)
a.protectionPos=b
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_caculateColorGoldAttrMap()
a:_calculateColorGoldGiftAttrMap()
a:_caculateTrayGoldAttrMap()
a:_calculateTrayGoldGiftAttrMap()
end
_B(_M,"getNameWithProgressLevel",4779,"getIsLock",6)
function getIsBindFormation(a)return a.formationBind end
function getAttr(a,b)
local c=a.attrGetMap[b]or 0
local d=1+(a.unionAttrMap[b]or 0)/10000
return c*d
end
_B(_M,"isRedOrGold",3696)
function _caculateRedGiftAttrMap(a)
a.redGiftAttrMap={}
for b=1,a.red_rank do
if a.giftMap_red[b]then
local c=g.databaseManager.herogiftReader:getRowById(a.giftMap_red[b])
g.attrUtil:addAttrs(a.redGiftAttrMap,c["attri_ids"])
end
end
end
function _caculateGoldGiftAttrMap(a)
a.goldGiftAttrMap={}
for b=1,a.gold_rank do
if a.giftMap_gold[b]then
local c=g.databaseManager.herogiftReader:getRowById(a.giftMap_gold[b])
g.attrUtil:addAttrs(a.goldGiftAttrMap,c["attri_ids"])
end
end
end
function _caculateDarkGoldGiftAttrMap(a)
a.darkGoldGiftAttrMap={}
a.darkGoldGiftAllAttrMap={}
for b=1,a.darkGold_rank do
if a.giftMap_darkGold[b]and b>a.purpleGold_rank then
local c=g.databaseManager.herogiftReader:getRowById(a.giftMap_darkGold[b])
g.attrUtil:addAttrs(a.darkGoldGiftAttrMap,c["attri_ids"])
g.attrUtil:addAttrs(a.darkGoldGiftAllAttrMap,c["add_all_attri"])
end
end
end
_B(_M,"_caculatePurpleGoldGiftAttrMap",6462)
_TierMixin.defIsMaxOnly(_M,"Red","red")_TierMixin.defIsMaxOnly(_M,"Gold","gold")
_B(_M,"initRedGiftMap",5594,"initGodGiftMap",5593,"initDarkGoldGiftMap",5592)
function initPurpleGoldGiftMap(a)
a.giftMap_purpleGold={}
if(a.route and a.route>0 and a["dbItem"]["purpleGold_gift"..a.route])then
for b,c in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local d,e=c[1],c[2]
a.giftMap_purpleGold[d]=e
end
end
end
function getRedGift(a)return a.giftMap_red[a.red_rank]end
_B(_M,"getRedGoldGift",3827)
function getQualityState(a)
if a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_ORANGE then
return 1
elseif a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_RED then
return 2
elseif a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_GOLD then
return 3
end
end
_B(_M,"getNextRedGift",3307,"getGoldGift",725,"getNextGoldGift",3305)
function redLevelUp(a)
local b,c=a:getNextRedRankAndLevel()
a:setRedRankAndLevel(b,c)
if a.is_redMax then
local d=a.dbItem["after_red"]
local e=a.dbItem["id"]
a:resetDataByTid(d)
a:_init()
if(a.formationBind==nil and a.protectionPos==nil)then
g.mainData.bagData:rebornTempNumChange(e,d,a)
else
a:unionInfoInitState()
a:_calculateUnionAttr()
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
end
function goldLevelUp(a)
local b,c=a:getNextGoldRankAndLevel()
a:setGoldRankAndLevel(b,c)
if a.is_goldMax then
local d=a.dbItem["gold_id"]
local e=a.dbItem["id"]
a:resetDataByTid(d)
a:_init()
if(a.formationBind==nil and a.protectionPos==nil)then
g.mainData.bagData:rebornTempNumChange(e,d,a)
else
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:unionInfoInitState()
a:_calculateUnionAttr()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"rebornRedGold",7572)
function getPrototypeTid(a)return a.dbItem["prototype"]end
function getGoldAllAttr(a)
local b=g.attrUtil:getAttrMap(a.gold_attrMap)
local c=g.attrUtil:getAttrMap(a.gold_attrAllMap)
local d=a.goldGiftAttrMap
local e={}
g.attrUtil:combineAttrs(e,b)
g.attrUtil:combineAttrs(e,c)
g.attrUtil:combineAttrs(e,d)
return e
end
function getDarkGoldAllAttr(a)
local b=g.attrUtil:getAttrMap(a.darkGold_attrMap)
local c=g.attrUtil:getAttrMap(a.darkGold_attrAllMap)
local d=a.darkGoldGiftAttrMap
local e=a.darkGoldGiftAllAttrMap
local f={}
g.attrUtil:combineAttrs(f,b)
g.attrUtil:combineAttrs(f,c)
g.attrUtil:combineAttrs(f,d)
g.attrUtil:combineAttrs(f,e)
return f
end
function getPurpleGoldAllAttr(a)
local b=g.attrUtil:getAttrMap(a.purpleGold_attrMap)
local c=g.attrUtil:getAttrMap(a.purpleGold_attrAllMap)
local d=a.purpleGoldGiftAttrMap
local e=a.purpleGoldGiftAllAttrMap
local f={}
g.attrUtil:combineAttrs(f,b)
g.attrUtil:combineAttrs(f,c)
g.attrUtil:combineAttrs(f,d)
g.attrUtil:combineAttrs(f,e)
return f
end
function getColorGoldAllAttr(a)
local b=g.attrUtil:getAttrMap(a.colorGold_attrMap)
local c=g.attrUtil:getAttrMap(a.colorGold_attrAllMap)
local d=a.colorGoldGiftAttrMap
local e=a.colorGoldGiftAllAttrMap
local f={}
g.attrUtil:combineAttrs(f,b)
g.attrUtil:combineAttrs(f,c)
g.attrUtil:combineAttrs(f,d)
g.attrUtil:combineAttrs(f,e)
return f
end
function getTrayGoldAllAttr(a)
local b=g.attrUtil:getAttrMap(a.trayGold_attrMap)
local c=g.attrUtil:getAttrMap(a.trayGold_attrAllMap)
local d=a.trayGoldGiftAttrMap
local e=a.trayGoldGiftAllAttrMap
local f={}
g.attrUtil:combineAttrs(f,b)
g.attrUtil:combineAttrs(f,c)
g.attrUtil:combineAttrs(f,d)
g.attrUtil:combineAttrs(f,e)
return f
end
_B(_M,"rebornDarkGold",5927)
function rebornPurpleGold(a)
a.route=0
if a.is_purpleGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_purpleGold"],a)
a:resetDataByTid(a.dbItem["before_purpleGold"])
a.to_purpleGold_tid=nil
end
a:setPurpleGoldRankAndLevel(0,0)
a:_init()
a:_calculateAttr()
end
_TierMixin.defGetRankOnly(_M,"DarkGold","darkGold")
_TierMixin.defGetRankOnly(_M,"PurpleGold","purpleGold")
_B(_M,"getNextDarkGoldGift",3304)
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","godanimal_purpleGold_number")
_B(_M,"getNextPurpleGoldGift",3306)
function darkGoldLevelUp(a)
local b,c=a:getNextDarkGoldRankAndLevel()
a:setDarkGoldRankAndLevel(b,c)
if a.is_darkGoldMax then
a.to_darkGold_tid=a.dbItem["id"]
if(a.formationBind==nil and a.protectionPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["darkGold_id"],a)
a:resetDataByTid(a.dbItem["darkGold_id"])
a:_init()
else
a:resetDataByTid(a.dbItem["darkGold_id"])
a:_init()
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:unionInfoInitState()
a:_calculateUnionAttr()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function purpleGoldLevelUp(a)
local b,c=a:getNextPurpleGoldRankAndLevel()
a:setPurpleGoldRankAndLevel(b,c)
if a.is_purpleGoldMax then
a.to_purpleGold_tid=a.dbItem["id"]
if(a.formationBind==nil and a.protectionPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_purpleGold"],a)
a:resetDataByTid(a.dbItem["after_purpleGold"])
a:_init()
else
a:resetDataByTid(a.dbItem["after_purpleGold"])
a:_init()
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:unionInfoInitState()
a:_calculateUnionAttr()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function colorGoldLevelUp(a)
local b,c=a:getNextColorGoldRankAndLevel()
a:setColorGoldRankAndLevel(b,c)
if a.is_colorGoldMax then
a.to_colorGold_tid=a.dbItem["id"]
if(a.formationBind==nil and a.protectionPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_colorGold"],a)
a:resetDataByTid(a.dbItem["after_colorGold"])
a:_init()
else
a:resetDataByTid(a.dbItem["after_colorGold"])
a:_init()
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_caculateColorGoldAttrMap()
a:_calculateColorGoldGiftAttrMap()
a:unionInfoInitState()
a:_calculateUnionAttr()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function trayGoldLevelUp(a)
local b,c=a:getNextTrayGoldRankAndLevel()
a:setTrayGoldRankAndLevel(b,c)
if a.is_trayGoldMax then
a.to_trayGold_tid=a.dbItem["id"]
if(a.formationBind==nil and a.protectionPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_trayGold"],a)
a:resetDataByTid(a.dbItem["after_trayGold"])
a:_init()
else
a:resetDataByTid(a.dbItem["after_trayGold"])
a:_init()
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_caculateTrayGoldAttrMap()
a:_calculateTrayGoldGiftAttrMap()
a:unionInfoInitState()
a:_calculateUnionAttr()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
_B(_M,"getDarkGoldGift",724,"getPurpleGoldGift",726)
function getColorGoldGift(a)return a.giftMap_colorGold[a.colorGold_rank]end
function getTrayGoldGift(a)return a.giftMap_trayGold[a.trayGold_rank]end
_TierMixin.defIsUp(_M,"DarkGold","darkGold",false)
_B(_M,"isUpPurpleGold",2145)
_TierMixin.defIsUp(_M,"ColorGold","colorGold",true)
_TierMixin.defIsMaxOnly(_M,"ColorGold","colorGold")
_TierMixin.defGetRankOnly(_M,"ColorGold","colorGold")
_TierMixin.defCalcBrochureGiftAttrMap(_M,"ColorGold","colorGold")
_TierMixin.defItemReborn(_M,"ColorGold","colorGold","before_colorGold","colorGoldRoute",true,false,nil,false)
_TierMixin.defIsUp(_M,"TrayGold","trayGold",true)
_TierMixin.defGetRankOnly(_M,"TrayGold","trayGold")
_TierMixin.defCalcBrochureGiftAttrMap(_M,"TrayGold","trayGold")
_TierMixin.defItemReborn(_M,"TrayGold","trayGold","before_trayGold","trayGoldRoute",true,false,nil,false) end end,true)
_R("game/struct/item/BaseItem",function(...) module(...,seeall("lib.Class"),_PS)
gid=nil
templateId=nil
num=nil
id=nil
bind=nil
time=nil
text=nil
dbItem=nil
isNew=nil
gindex=nil
tempItemType=nil
_B(_M,"ctor",950)
function initData(a,b,c,d)
a.gid=b
a.templateId=c["item_template_id"]or d["id"]
a.num=c["item_num"]
a.id=c["item_id"]
a.bind=c["item_bind"]
a.time=c["item_time"]
a.text=c["va_item_text"]
a.dbItem=d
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
a.isNew=false
a.tempItemType=g.itemFactory:getItemTypeByTid(a.templateId)
end
function resetDataByTid(a,b)
a.templateId=b
a.tempItemType=g.itemFactory:getItemTypeByTid(a.templateId)
a.dbItem=g.itemFactory:getRecord(b)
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
_B(_M,"isComposeItem",6) end)
_R("game/struct/item/BaseSoulGemItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_M=getfenv(1)
_powerField="soul_jade_qi"
_infoReaderName="hunyuInfoReader"
_xilianReaderName="hunyuXilianInfoReader"
_ningReaderName=nil
_accumulateSingleAttr=true
_formationGetterName="getSoulJadeInfo"
_formationCalcAllName="calculateSoulJadeAttrAddAll"
SoulStoneProxy=_RM"heroSoulStone.SoulStoneProxy"
reinforce_level=nil
reinforce_cost=nil
progress_level=nil
wash_num=nil
attrMap=nil
progressGiftAttrMap=nil
formationPos=nil
function ctor(a,...)super.ctor(a,...)a.proxy=SoulStoneProxy:ins()end
function initData(a,b,c,d)
super.initData(a,b,c,d)
a:_init()
a.reinforce_level=a.text["upgrade_level"]or 0
a.progress_level=a.text["star_level"]or 0
a.wash_num=a.text["wash_num"]or 0
a.item_unlock=a.text["item_unlock"]or{}
a.washAttr=a:convertWashAttr(a.text["wash_attr"]or{})
a.halo_arr=a.text["halo_attr"]or{}
a[a._powerField]=a.text[a._powerField]or 0
a:_calculateAttr()
a:setWashData()
end
function initDataByTid(a,b)super.initData(a,0,{},g.itemFactory:getRecord(b))a:_init()end
function initBaseData(a,b)
if b then
a.reinforce_level=1
a.progress_level=0
else
a.reinforce_level=a.text["upgrade_level"]or 0
a.progress_level=a.text["star_level"]or 0
a.wash_num=a.text["wash_num"]or 0
a.item_unlock=a.text["item_unlock"]or{}
a.washAttr=a:convertWashAttr(a.text["wash_attr"]or{})
a.halo_arr=a.text["halo_attr"]or{}
end
end
function _init(a,b)
a.attrMap={}
a.washAttrMap={}
a.washAllAttrMap={}
a.washSpecialAttr={}
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
a.attrSigleMap={}
a.attrAllMap={}
a.washSpecialAttr={}
a.washAttrMap={}
a.ninghunAttr={}
a.ningAttr={}
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level),a:_calculateAttrBase(d,a.reinforce_level+1)}
table.insert(a.attrMap,e)
a.attrAllMap[d]=a:_calculateAttrBase(d,a.reinforce_level)
end
a.attrMap=a:sortAttrBase(a.attrMap)
local f=g.databaseManager[a._xilianReaderName]
local h=g.databaseManager.affixReader
for i,j in ipairsByKey(a.washAttr)do
if j.attr_id then
local k=f:getRowById(j.attr_id)
local l={k.affix_id,j.attr_num}
if k.buff_type==1 then
a.attrAllMap[k.affix_id]=(a.attrAllMap[k.affix_id]or 0)+j.attr_num
elseif k.buff_type==2 then
a.attrSigleMap[k.affix_id]=j.attr_num
end
local m={k.affix_id,j.attr_num,j.attr_id}
table.insert(a.washAttrMap,m)
a.ninghunAttr[j.attr_id]={
attr_value=j.attr_num,
attr_id=k.affix_id
}
end
end
for n,o in ipairs(a.halo_arr)do
a.attrAllMap[o[1]]=(a.attrAllMap[o[1]]or 0)+o[2]
end
local p=a.progress_level+1
if next(a.dbItem["attrProgressGiftMap"])then
for q,r in ipairs(a.dbItem["attrProgressGiftMap"][p])do
local s=r[1]
local t=r[2]
local u=nil
local v=a.dbItem["attrProgressGiftMap"][p+1]
if not v then
u=t
else
if g.util:tableIsNil(a.dbItem["attrProgressGiftMap"][p+1])then
u=t
else
u=a.dbItem["attrProgressGiftMap"][p+1][q][2]
end
end
a.attrSigleMap[s]=a._accumulateSingleAttr and((a.attrSigleMap[s]or 0)+t)or t
end
end
a.progressAttrMap=a:sortAttrBase(a.progressAttrMap)
if a._ningReaderName then
local w=a.dbItem["ninghun_affix"]
local x={}
if w then
for y,z in pairs(w)do
if z~=0 and a.progress_level+1>=y then
local A=g.databaseManager[a._ningReaderName]:getRowById(z)
local B=a.ninghunAttr[A.xilian_id[1]]
if B and B.attr_value>0 then
a.ningAttr[A.xilian_id[1]]=a.ningAttr[A.xilian_id[1]]or{}
for C,D in pairs(A.add_value)do
x[A.xilian_id[1]]=x[A.xilian_id[1]]or{}
x[A.xilian_id[1]][D[1]]=(x[A.xilian_id[1]][D[1]]or 0)+A.add_value_max[C][2]
local E=math.floor(B.attr_value/A.xilian_pro[1])*D[2]
E=math.max(0,E)
E=math.min(E,A.add_value_max[C][2])
a.attrAllMap[D[1]]=(a.attrAllMap[D[1]]or 0)+E
a.ningAttr[A.xilian_id[1]][D[1]]={
addValue=(a.ningAttr[A.xilian_id[1]][D[1]]and a.ningAttr[A.xilian_id[1]][D[1]].addValue or 0)+E,
addMaxValue=x[A.xilian_id[1]][D[1]]
}
end
end
elseif a.progress_level+1<y then
break
end
end
end
end
a:_calculateAttrGift()
end
function convertWashAttr(a,b)
a.washAttr={}
a.washAttrIndex={}
local c=#a.dbItem.xilian_num_unlock
local d=0
local e=function(b)
for c,d in pairs(a.item_unlock)do
if d==b then
return c
end
end
end
for f,g in ipairs(b)do
local h=e(f)
if h then
a.washAttr[h+c]=g
a.washAttrIndex[h+c]=f
d=d-1
else
a.washAttr[f+d]=g
a.washAttrIndex[f+d]=f
end
end
return a.washAttr
end
function getWashIndex(a,b)return a.washAttrIndex[b]end
function _calculateAttrGift(a)
local b=a.dbItem["yanghun_affix"][a.progress_level+1]
local c=g.databaseManager.herogiftReader:getRowById(b)
if(c["add_all_attri_type"]and c["add_all_attri"])then
for d,e in ipairs(c["add_all_attri"])do
a.attrAllMap[e[1]]=(a.attrAllMap[e[1]]or 0)+e[2]
end
end
end
function sortAttrBase(a,b)
if not b then
return
end
local c={
[111]=1,
[109]=2,
[114]=3,
[115]=4,
}
local d={}
local e={}
local f={}
for g,h in ipairs(b)do
if h[1]==109 or h[1]==115 or h[1]==114 or h[1]==111 then
table.insert(e,h)
else
table.insert(f,h)
end
end
table.sort(e,function(a,b)
return c[a[1]]<c[b[1]]
end)
for i,j in ipairs(e)do
table.insert(d,j)
end
for k,l in ipairs(f)do
table.insert(d,l)
end
return d
end
_B(_M,"_calculateAttrBase",5186,"_clearAttrMap",2687)
function getProgressLevelMax(a)
if a.progress_level==a["dbItem"]["yanghun_num"]then
return"max"
end
return a["dbItem"]["progress_limit"]or 0
end
_B(_M,"getLevelMax",882)
function getReinforceLeveMax(a)
if a.progress_level==a["dbItem"]["progress_limit"]then
return"max"
end
return a["dbItem"]["yanghun_num"]or 0
end
_B(_M,"setReinforceLevel",2292,"setProgressLevel",7171)
function addWashNum(a)a.wash_num=a.wash_num+1 end
_B(_M,"setWashAttr",2860)
function setHaloAttr(a,b)
a.halo_arr=b
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"setWashLockState",2320)
function setWashData(a)
local b=a:getWashData()
a._washQualityData=b
a:setSoulPow()
end
function getWashData(a)
local b={}
local c,d=g.databaseManager[a._infoReaderName]:getMaxFieldAndLockArr(a["templateId"])
for e=1,c do
local f=a.washAttr[e]
local h={}
if f then
if not g.util:tableIsNil(f)then
h.isOpen=true
h.attr_id=f.attr_id
h.attr_num=f.attr_num
h.attr_type=f.attr_type
h.att_quality,h.att_per=a:getItemQualityAndPer(h.attr_id,h.attr_num)
h.attr_lock=f.attr_lock
h.curWashNum=a.wash_num
h.unlockNum=d[e]
h.item=a._item
else
h.isOpen=true
end
else
h.isOpen=false
h.curWashNum=a.wash_num
h.unlockNum=d[e]
h.itemSlotInfo=e>#d and e-#d
h.item=a._item
end
b[e]=h
end
return b
end
function getItemQualityAndPer(a,b,c)
local d=1
local e=1
local f=g.databaseManager[a._xilianReaderName]:getRowById(b)
local h=g.databaseManager[a._infoReaderName]:getXiLianValue(a["templateId"])
for i,j in ipairs(h)do
local k=f["value_"..j]
if k then
if c>=k[1]and c<=k[2]then
d=i
break
end
end
end
e=c/f.max_value*100
return d,e
end
function setSoulPow(a)
local b=0
local c=g.databaseManager[a._infoReaderName]:getRowById(a["templateId"]).xilian_value
local d=g.databaseManager[a._infoReaderName]:getRowById(a["templateId"]).xilian_point
local e={}
for f,h in pairs(c)do
e[h]=d[f]
end
if a.washAttr then
for i,j in pairs(a._washQualityData)do
if j then
if not g.util:tableIsNil(j)then
if j.att_quality and j.att_quality~=0 then
b=b+e[j.att_quality]
end
end
end
end
end
a._soulPow=b
end
function setSoulPowGift(a,b)a:_calculateAttr()end
function setReinforce_level(a,b)
a.progress_level=b
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"isReinforceLimit",879)
function bindFormationPos(a,b)
if(a.formationPos~=nil)then
Logger.showFatal("bindFormationPos 演武还没有解绑")
return
end
a.formationPos=b
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
Logger.showFatal("unFormationPos 演武还没有绑定")
return
end
a.formationPos=nil
end
_B(_M,"getHeroInfo",2839)
function _setCalculateFlag(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData
local c=b[a._formationGetterName](b,a.formationPos)
c:setCalculateFlag()
b[a._formationCalcAllName](b)
end
end
function checkRedByPos(a,b)
local c=a.dbItem.quality
local d=a.dbItem.soul_unlock_type[b][1]
local e=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)["require_lv"]
return false
end
_B(_M,"getIsLock",6)
function reborn(a)
a.reinforce_level=1
a.progress_level=0
a:_init()
a:_calculateAttr()
end end)
_R("game/struct/item/BingFuFragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS) end)
_R("game/struct/item/BingShuFragmentItem",function(...) module(...,seeall("game.struct.item.BingFuFragmentItem"),_PS) end)
_R("game/struct/item/BrochureFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="brochureData"
_checkReaderName="brochureInfoReader"
_missingEntityLabel="锦囊装备"
isComposeBrochure=isComposeArm end)
_R("game/struct/item/BrochureItem",function()return function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
brochure_lock=nil
progress_level=nil
reinforce_exp=nil
reinforce_level=nil
godArm_red_rank=nil
godArm_gold_rank=nil
darkGold_level=nil
darkGold_rank=nil
purpleGold_level=nil
purpleGold_rank=nil
route=0
formationPos=nil
brochurePos=nil
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
a:_init()
if a.text["brochure_lock"]then
if a.text["brochure_lock"]==0 then
a.refineryLock=false
elseif a.text["brochure_lock"]==1 then
a.refineryLock=true
end
else
a.refineryLock=false
end
a.reinforce_level=a.text["reinforce_level"]or 0
a.reinforce_exp=a.text["reinforce_exp"]or 0
a.progress_level=a.text["progress_level"]or 0
a:setRedRankAndLevel(a.text["red_rank"]or 0,a.text["red_level"]or 0)
a:setGoldRankAndLevel(a.text["gold_rank"]or 0,a.text["gold_level"]or 0)
a:setDarkGoldRankAndLevel(a.text["dark_gold_rank"]or 0,a.text["dark_gold_level"]or 0)
a:setPurpleGoldRankAndLevel(a.text["purple_gold_rank"]or 0,a.text["purple_gold_level"]or 0,a.text["purple_gold_route"]or 0)
a:setColorGoldRankAndLevel(a.text["color_gold_rank"]or 0,a.text["color_gold_level"]or 0)
a:setColorGoldGifts(a.text["color_gold_gift_arr"]or{})
a.colorGoldRoute=a.text["color_gold_route"]or 0
if a.is_colorGoldMax then
a.to_colorGold_tid=a.dbItem["before_colorGold"]
end
a:setTrayGoldRankAndLevel(a.text["nirvana_gold_rank"]or 0,a.text["nirvana_gold_level"]or 0)
a:setTrayGoldGifts(a.text["nirvana_gold_gift_arr"]or{})
a:setGildGoldRankAndLevel(a.text["gild_gold_rank"]or 0,a.text["gild_gold_level"]or 0)
a:setGildGoldGifts(a.text["gild_gold_gift_arr"]or{})
a.trayGoldRoute=a.text["nirvana_gold_route"]or 0
if a.is_trayGoldMax then
a.to_trayGold_tid=a.dbItem["before_trayGold"]
end
a.gildGoldRoute=a.text["gild_gold_route"]or 0
if a.is_gildGoldMax then
a.to_gildGold_tid=a.dbItem["before_gildGold"]
end
a:initGiftMap()
a:_calculateAttr()
end
function _init(a)
a.attrMap={}
a.progressAttrMap={}
a.progress_per_add=0
a.redGiftAttrMap={}
a.redGiftAllAttrMap={}
a.goldGiftAttrMap={}
a.goldGiftAllAttrMap={}
a.red_attrMap={}
a.red_attrAllMap={}
a.gold_attrMap={}
a.gold_attrAllMap={}
a.red_get_attr_Map={}
a.red_get_attr_allMap={}
a.gold_get_attr_Map={}
a.gold_get_attr_allMap={}
a._colorGoldGiftPoint=0
a._colorGoldGiftPointUsed=0
a.colorGold_attrMap={}
a.colorGold_attrAllMap={}
a._trayGoldGiftPoint=0
a._trayGoldGiftPointUsed=0
a.trayGold_attrMap={}
a.trayGold_attrAllMap={}
a._gildGoldGiftPoint=0
a._gildGoldGiftPointUsed=0
a.gildGold_attrMap={}
a.gildGold_attrAllMap={}
a:setColorGoldGifts(a.colorGoldGifts or{})
a:setTrayGoldGifts(a.trayGoldGifts or{})
a:setGildGoldGifts(a.gildGoldGifts or{})
a:initGiftMap()
end
function initGiftMap(a)
a.giftMap_strength={}
a.giftMap_progress={}
a.giftMap_colorGold={}
a.giftMap_trayGold={}
a.giftMap_gildGold={}
a.gift_attrMap={}
for b,c in ipairs(a["dbItem"]["strength_gift"])do
local d,e=c[1],c[2]
a.giftMap_strength[d]=e
end
for f,g in ipairs(a["dbItem"]["progress_gift"])do
local h,i=g[1],g[2]
a.giftMap_progress[h]=i
end
a:initRedGiftMap()
a:initGoldGiftMap()
a:initDarkGoldGiftMap()
a:initPurpleGoldGiftMap()
a:updateColorGoldGiftMap()
a:updateTrayGoldGiftMap()
a:updateGildGoldGiftMap()
end
function _setCalculateFlag(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData:getBrochureInfo(a.formationPos)
b:setCalculateFlag()
end
end
function _calculateAttr(a)
a.attrMap={}
a.progressAttrMap={}
a.progress_per_add=0
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level),a:_calculateAttrBase(d,a.reinforce_level+1)}
table.insert(a.attrMap,e)
end
for f,g in ipairs(a.dbItem["progress_add"])do
local h=g[1]
local i=g[2]
local j={h,i*a.progress_level,i*(a.progress_level+1)}
table.insert(a.progressAttrMap,j)
end
for k,l in ipairs(a.dbItem["progress_per_add"])do
if(a.progress_level>=k)then
a.progress_per_add=a.progress_per_add+l
end
end
a:_caculateRedAttrMap()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
a:_caculateGildGoldAttrMap()
a:_caculateRedGiftAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_calculateColorGoldGiftAttrMap()
a:_calculateTrayGoldGiftAttrMap()
a:_calculateGildGoldGiftAttrMap()
a:_calculateGiftAttr()
if a.formationPos then
a:_setCalculateFlag()
end
end
function getPerAddByLevel(a,b)
local c=0
for d,e in ipairs(a.dbItem["progress_per_add"])do
if(b>=d)then
c=c+e
end
end
return c/10000
end
_B(_M,"_calculateAttrBase",5186)
function _calculateGiftAttr(a)
a.gift_attrMap={}
for b,c in ipairsByKey(a.giftMap_strength)do
if(a.reinforce_level>=b)then
local d=g.databaseManager.herogiftReader:getRowById(c)
for e,f in ipairs(d["attri_ids"])do
local h=f[1]
local i=f[2]
table.insert(a.gift_attrMap,{h,i})
end
end
end
if not a.is_goldMax then
local j=nil
for k,l in ipairsByKey(a.giftMap_progress)do
if(a.progress_level>=k)then
j=l
end
end
if(j)then
local m=g.databaseManager.herogiftReader:getRowById(j)
for n,o in ipairs(m["attri_ids"])do
local p=o[1]
local q=o[2]
table.insert(a.gift_attrMap,{p,q})
end
end
end
end
function getProgressPerAdd(a)return a.progress_per_add/10000 end
_B(_M,"setReinforceLevel",3526)
function isReinforced(a)return a.reinforce_level>1 or a.reinforce_exp>0 end
function isExp(a)return a.dbItem["if_exp"]and a.dbItem["if_exp"]>0 end
_B(_M,"getReinforceExp",5647)
function getReinforceMax(a)return g.mainData.userdata.reinforceMax_brochure end
_B(_M,"isReinforceLimit",880,"getLevelTotalReinforceExp",3630,"setProgressLevel",2291,"getProgressMax",882,"getReinforceAdd",5621,"getNextStrengthGift",3308)
function getNextProgressGift(a)
for b,c in ipairsByKey(a.giftMap_progress)do
if(b>a.progress_level)then
return c,b
end
end
end
function getStrengthGift(a,b)return a.giftMap_strength[b]end
function getProgressGift(a,b)return a.giftMap_progress[b]end
_B(_M,"getCurStrengthGiftByLevel",4020)
function getCurProgressGiftByLevel(a,b)
local c=nil
for d,e in ipairsByKey(a.giftMap_progress)do
if b>=d then
c=e
else
return c
end
end
return c
end
_B(_M,"getReinforceRate",533,"getProgressAdd",5622,"isProgressed",258)
function bindFormationPos(a,b,c)
if(a.formationPos~=nil)then
Logger.showFatal("bindFormationPos 战魂还没有解绑")
return
end
a.formationPos=b
a.brochurePos=c
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
Logger.showFatal("unFormationPos 战魂还没有绑定")
return
end
a.formationPos=nil
a.brochurePos=nil
end
_B(_M,"getHeroInfo",2839)
function getIsLock(a)return a.refineryLock end
function _caculateRedAttrMap(a)
a.red_attrMap={}
a.red_attrAllMap={}
a.red_get_attr_Map={}
a.red_get_attr_allMap={}
for b=1,a["red_level_attr_index"]do
local c=a["dbItem"]["red_attr"][b]
local d=g.databaseManager.brochureGoldUpReader:getRowById(c)
local e=d["attr"]or{}
for f,h in pairs(e)do
local i=a.red_get_attr_Map[h[1]]or 0
a.red_get_attr_Map[h[1]]=i+h[2]
end
local j=d["attrs_all"]or{}
for k,l in pairs(j)do
local m=a.red_get_attr_allMap[l[1]]or 0
a.red_get_attr_allMap[l[1]]=m+l[2]
end
end
for n,o in pairs(a.red_get_attr_Map)do
table.insert(a.red_attrMap,{n,o})
end
for p,q in pairs(a.red_get_attr_allMap)do
table.insert(a.red_attrAllMap,{p,q})
end
end
function _caculateGoldAttrMap(a)
a.gold_attrMap={}
a.gold_attrAllMap={}
a.gold_get_attr_Map={}
a.gold_get_attr_allMap={}
for b=1,a["gold_level_attr_index"]do
local c=a["dbItem"]["gold_attr"][b]
local d=g.databaseManager.brochureGoldUpReader:getRowById(c)
local e=d["attr"]or{}
for f,h in pairs(e)do
local i=a.gold_get_attr_Map[h[1]]or 0
a.gold_get_attr_Map[h[1]]=i+h[2]
end
local j=d["attrs_all"]or{}
for k,l in pairs(j)do
local m=a.gold_get_attr_allMap[l[1]]or 0
a.gold_get_attr_allMap[l[1]]=m+l[2]
end
end
for n,o in pairs(a.gold_get_attr_Map)do
table.insert(a.gold_attrMap,{n,o})
end
for p,q in pairs(a.gold_get_attr_allMap)do
table.insert(a.gold_attrAllMap,{p,q})
end
end
function _caculateDarkGoldAttrMap(a)
a._morale=0
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
a.darkGold_get_attr_Map={}
a.darkGold_get_attr_allMap={}
for b=1,a["darkGold_level_attr_index"]do
local c=b
local d=g.databaseManager.brochureDarkGoldUpReader:getRowById(c)
local e=d["darkGold_attrs"]or{}
for f,h in pairs(e)do
local i=a.darkGold_get_attr_Map[h[1]]or 0
a.darkGold_get_attr_Map[h[1]]=i+h[2]
end
local j=d["darkGold_attrs_all"]or{}
for k,l in pairs(j)do
local m=a.darkGold_get_attr_allMap[l[1]]or 0
a.darkGold_get_attr_allMap[l[1]]=m+l[2]
end
local n=d.morale
a._morale=a._morale+n
end
for o,p in pairs(a.darkGold_get_attr_Map)do
table.insert(a.darkGold_attrMap,{o,p})
end
for q,r in pairs(a.darkGold_get_attr_allMap)do
table.insert(a.darkGold_attrAllMap,{q,r})
end
end
function _caculatePurpleGoldAttrMap(a)
a.purple_morale=0
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
a.purpleGold_get_attr_Map={}
a.purpleGold_get_attr_allMap={}
for b=1,a["purpleGold_level_attr_index"]do
local c=b
local d=g.databaseManager.brochurePurpleGoldUpReader:getRowById(c)
local e=d["purpleGold_atts"..a.route]or{}
for f,h in pairs(e)do
local i=a.purpleGold_get_attr_Map[h[1]]or 0
a.purpleGold_get_attr_Map[h[1]]=i+h[2]
end
local j=d["purpleGold_all_atts"..a.route]or{}
for k,l in pairs(j)do
local m=a.purpleGold_get_attr_allMap[l[1]]or 0
a.purpleGold_get_attr_allMap[l[1]]=m+l[2]
end
local n=d.purpleGold_morale
a.purple_morale=a.purple_morale+n
end
for o,p in pairs(a.purpleGold_get_attr_Map)do
table.insert(a.purpleGold_attrMap,{o,p})
end
for q,r in pairs(a.purpleGold_get_attr_allMap)do
table.insert(a.purpleGold_attrAllMap,{q,r})
end
end
_B(_M,"isRedOrGold",3696)
function setRedRankAndLevel(a,b,c)
a.red_rank=b
a.red_level=c
local d=g.mainData.userdata.currentConfig["brochure_red_number"]
a.is_redMax=a.red_rank>=d[1]
a.red_level_attr_index=b*(d[2])+c
end
function _caculateRedGiftAttrMap(a)
a.redGiftAttrMap={}
a.redGiftAllAttrMap={}
for b=1,a.red_rank do
if a.giftMap_red[b]then
local c=g.databaseManager.herogiftReader:getRowById(a.giftMap_red[b])
g.attrUtil:addAttrs(a.redGiftAttrMap,c["attri_ids"])
g.attrUtil:addAttrs(a.redGiftAllAttrMap,c["add_all_attri"])
end
end
end
_TierMixin.defNextRankAndLevel(_M,"Red","red","brochure_red_number")
function setGoldRankAndLevel(a,b,c)
a.gold_rank=b
a.gold_level=c
local d=g.mainData.userdata.currentConfig["brochure_gold_number"]
a.is_goldMax=a.gold_rank>=d[1]
a.gold_level_attr_index=b*(d[2])+c
end
function setDarkGoldRankAndLevel(a,b,c)
a.darkGold_rank=b
a.darkGold_level=c
local d=g.mainData.userdata.currentConfig["brochure_darkGold_num"]
a.is_darkGoldMax=a.darkGold_rank>=d[1]
a.darkGold_level_attr_index=b*(d[2])+c
end
function setPurpleGoldRankAndLevel(a,b,c,d)
a.purpleGold_rank=b
a.purpleGold_level=c
if d then
a.route=d
end
local e=g.mainData.userdata.currentConfig["brochure_purpleGold_number"]
a.is_purpleGoldMax=a.purpleGold_rank>=e[1]
a.purpleGold_level_attr_index=b*(e[2])+c
end
function _caculateGoldGiftAttrMap(a)
a.goldGiftAttrMap={}
a.goldGiftAllAttrMap={}
local b=a.gold_rank
if a.is_goldMax and a.is_darkGoldMax then
b=a.gold_rank-1
end
for c=1,b do
if a.giftMap_gold[c]then
local d=g.databaseManager.herogiftReader:getRowById(a.giftMap_gold[c])
g.attrUtil:addAttrs(a.goldGiftAttrMap,d["attri_ids"])
g.attrUtil:addAttrs(a.goldGiftAllAttrMap,d["add_all_attri"])
end
end
end
function _caculateDarkGoldGiftAttrMap(a)
a.darkGoldGiftAttrMap={}
a.darkGoldGiftAllAttrMap={}
local b=a.darkGold_rank
if a.is_darkGoldMax and a.is_purpleGoldMax then
b=a.darkGold_rank-1
end
for c=1,b do
if a.giftMap_darkGold[c]then
local d=g.databaseManager.herogiftReader:getRowById(a.giftMap_darkGold[c])
g.attrUtil:addAttrs(a.darkGoldGiftAttrMap,d["attri_ids"])
g.attrUtil:addAttrs(a.darkGoldGiftAllAttrMap,d["add_all_attri"])
end
end
end
_B(_M,"_caculatePurpleGoldGiftAttrMap",6462)
_TierMixin.defGetRankOnly(_M,"Red","red")
_TierMixin.defGetRankOnly(_M,"Gold","gold")
_TierMixin.defNextRankAndLevel(_M,"Gold","gold","brochure_gold_number")
_TierMixin.defIsMaxOnly(_M,"Red","red")
_TierMixin.defIsMaxOnly(_M,"Gold","gold")
_B(_M,"initRedGiftMap",5594,"initGoldGiftMap",5593,"initDarkGoldGiftMap",5592)
function initPurpleGoldGiftMap(a)
a.giftMap_purpleGold={}
if not a.route then return end
if(a["dbItem"]["purpleGold_gift"..a.route])then
for b,c in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local d,e=c[1],c[2]
a.giftMap_purpleGold[d]=e
end
end
end
function getRedGift(a)return a.giftMap_red[a.red_rank]end
_B(_M,"getRedGoldGift",3827)
function getQualityState(a)
if a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_ORANGE then
return 1
elseif a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_RED then
return 2
elseif a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_GOLD then
return 3
elseif a["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
return 4
end
end
_B(_M,"getNextRedGift",3307,"getGoldGift",725,"getNextGoldGift",3305)
function redLevelUp(a)
local b,c=a:getNextRedRankAndLevel()
a:setRedRankAndLevel(b,c)
if a.is_redMax then
local d=a.dbItem["after_red"]
local e=a.dbItem["id"]
a:resetDataByTid(d)
a:_init()
if a.formationPos==nil then
g.mainData.bagData:rebornTempNumChange(e,d,a)
end
end
a:_calculateAttr()
a:_setCalculateFlag()
end
function goldLevelUp(a)
local b,c=a:getNextGoldRankAndLevel()
a:setGoldRankAndLevel(b,c)
if a.is_goldMax then
local d=a.dbItem["gold_id"]
local e=a.dbItem["id"]
a:resetDataByTid(d)
a:_init()
if a.formationPos==nil then
g.mainData.bagData:rebornTempNumChange(e,d,a)
end
end
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"rebornRedGold",7572,"rebornDarkGold",5927)
function rebornPurpleGold(a)
if a.is_purpleGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_purpleGold"],a)
a:resetDataByTid(a.dbItem["before_purpleGold"])
a.to_purpleGold_tid=nil
end
a:setPurpleGoldRankAndLevel(0,0,0)
a:_init()
a:_calculateAttr()
end
_TierMixin.defItemReborn(_M,"ColorGold","colorGold","before_colorGold","colorGoldRoute",true,false,nil,false)
_TierMixin.defItemReborn(_M,"TrayGold","trayGold","before_trayGold","trayGoldRoute",true,false,nil,false)
function getPrototypeTid(a)return a.dbItem["prototype"]end
_TierMixin.defIsMaxOnly(_M,"DarkGold","darkGold")
_TierMixin.defIsMaxOnly(_M,"PurpleGold","purpleGold")
_TierMixin.defGetRankOnly(_M,"DarkGold","darkGold")
_TierMixin.defGetRankOnly(_M,"PurpleGold","purpleGold")
_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","brochure_darkGold_num")
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","brochure_purpleGold_number")
_B(_M,"getNextDarkGoldGift",3304,"getNextPurpleGoldGift",3306)
_TierMixin.defItemLevelUp(_M,"DarkGold","darkGold","darkGold_id",true,false,nil)
function purpleGoldLevelUp(a)
local b,c=a:getNextPurpleGoldRankAndLevel()
a:setPurpleGoldRankAndLevel(b,c,a.route)
if a.is_purpleGoldMax then
a.to_purpleGold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_purpleGold"],a)
end
a:resetDataByTid(a.dbItem["after_purpleGold"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
_B(_M,"getDarkGoldGift",724,"getPurpleGoldGift",726,"getMorale",63)
function getPurpleGoldMorale(a)return a.purple_morale end
_TierMixin.defMaxMorale(_M,"getMaxMorale","darkGold_open",false,"brochure_darkGold_num","brochureDarkGoldUpReader","morale")
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","purpleGold_open",false,"brochure_purpleGold_number","brochurePurpleGoldUpReader","purpleGold_morale")
_TierMixin.defIsUp(_M,"DarkGold","darkGold",false)
_TierMixin.defIsUp(_M,"PurpleGold","purpleGold",false)
_B(_M,"isCanUpDarkGold",2742)
function isCanUpPurpleGold(a)
local b=a["dbItem"]["purpleGold_open"]
if b and b==1 then
return true
end
return false
end
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_206","dbItem","colorGold_open")
_TierMixin.defIsMaxOnly(_M,"ColorGold","colorGold")
_TierMixin.defGetRankOnly(_M,"ColorGold","colorGold")
_TierMixin.defCalcHighGoldAttrMap(_M,"ColorGold","colorGold","brochureColorGoldUpReader",false)
_TierMixin.defCalcBrochureGiftAttrMap(_M,"ColorGold","colorGold")
_TierMixin.defSetGifts(_M,"ColorGold","colorGold","brochureColorGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"ColorGold","colorGold","isPurpleGoldMax","colorgift","brochureColorGoldGiftReader")
_TierMixin.defSetItemRankAndLevel(_M,"ColorGold","colorGold","treasure_colorGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"ColorGold","colorGold","treasure_colorGold_number")
_TierMixin.defItemLevelUp(_M,"ColorGold","colorGold","after_colorGold",true,false,nil)
_TierMixin.defIsUp(_M,"ColorGold","colorGold",true)
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_240","dbItem","trayGold_open")
_TierMixin.defIsMaxOnly(_M,"TrayGold","trayGold")
_TierMixin.defGetRankOnly(_M,"TrayGold","trayGold")
_TierMixin.defCalcHighGoldAttrMap(_M,"TrayGold","trayGold","brochureTrayGoldUpReader",false)
_TierMixin.defCalcBrochureGiftAttrMap(_M,"TrayGold","trayGold")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","brochureTrayGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"TrayGold","trayGold","isColorGoldMax","traygift","brochureTrayGoldGiftReader")
_TierMixin.defSetItemRankAndLevel(_M,"TrayGold","trayGold","brochure_trayGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","brochure_trayGold_number")
_TierMixin.defItemLevelUp(_M,"TrayGold","trayGold","after_trayGold",true,false,nil)
_TierMixin.defIsUp(_M,"TrayGold","trayGold",true)
_TierMixin.defItemLevelUp(_M,"GildGold","gildGold","after_gildGold",true,false,nil)
_TierMixin.defGetRankOnly(_M,"GildGold","gildGold")
_TierMixin.defIsMaxOnly(_M,"GildGold","gildGold")
_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","brochure_gildGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"GildGold","gildGold","brochure_gildGold_number",true)
_TierMixin.defItemReborn(_M,"GildGold","gildGold","before_gildGold","gildGoldRoute",true,false,nil,false)
_TierMixin.defSetGifts(_M,"GildGold","gildGold","brochureGildGoldGiftReader")
_TierMixin.defCalcHighGoldAttrMap(_M,"GildGold","gildGold","brochureGildGoldUpReader",true)
_TierMixin.defUpdateItemGiftMap(_M,"GildGold","gildGold","isTrayGoldMax","gildGoldgift","brochureGildGoldGiftReader")
_TierMixin.defCalcItemTierGiftAttr(_M,"GildGold","gildGold")
_TierMixin.defIsCanUp(_M,"GildGold","NODE_266","dbItem","gildGold_open")
_TierMixin.defIsUp(_M,"GildGold","gildGold",true)
_TierMixin.defCalcBrochureGiftAttrMap(_M,"GildGold","gildGold") end end,true)
_R("game/struct/item/CounsellorArmFragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
a.counsellorArmDbItem=g.databaseManager.counsellorArmInfoReader:getRowById(a.dbItem.composit_id)
a.frag_count=a.dbItem.frag_count
end end)
_R("game/struct/item/CounsellorArmItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
ArmUtil=_RM"arm.ArmUtil"
progress_level=nil
progress_exp=nil
reinforce_level=nil
reinforce_exp=nil
reinforce_cost=nil
attrMap=nil
progress_attrMap=nil
type=nil
formationPos=nil
currentWashId=nil
refreshWashId=nil
star_rank=nil
star_level=nil
star_level_index=nil
star_level_attr_index=nil
is_starMax=nil
gold_rank=nil
gold_level=nil
gold_level_attr_index=nil
is_goldMax=nil
darkGold_rank=nil
darkGold_level=nil
darkGold_level_attr_index=nil
is_darkGoldMax=nil
to_evolve_tid=nil
to_gold_tid=nil
_B(_M,"initData",4139)
function initDataByTid(a,b)
super.initData(a,0,{},g.itemFactory:getRecord(b))
a:_init()
a:initBaseData(true)
a:_calculateAttr()
end
function initBaseData(a,b)
if b then
a.reinforce_level=1
a.advance_level=0
else
a.reinforce_level=a.text["progress_level"]or 0
a.advance_level=a.text["star_level"]or 0
end
end
function _init(a)a.type=a.dbItem["type"]a.attrMap={}end
function _calculateAttr(a)
a.attrMap={}
a.attrMapLevel=nil
a.attrMapStar={}
for b,c in ipairs(a.dbItem["base_ids"])do
a.attrMap[c[1]]=c[2]
end
local d=a.dbItem.lv_up_att
for e,f in pairs(g.databaseManager.counsellorArmInfoReader:getLevelAttr(d,a.reinforce_level))do
a.attrMap[e]=(a.attrMap[e]or 0)+f
end
a.attrMapLevel=clone(a.attrMap)
local h=a.dbItem.star_att
for i,j in pairs(g.databaseManager.counsellorArmInfoReader:getStarAttr(h,a.advance_level))do
a.attrMap[i]=(a.attrMap[i]or 0)+j
a.attrMapStar[i]=(a.attrMapStar[i]or 0)+j
end
a:_calculateGiftAttr()
local k=function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end
a.attrList=g.attrUtil:getAttrList(a.attrMap)
a.attrListLevel=g.attrUtil:getAttrList(a.attrMapLevel)
a.attrListStar=g.attrUtil:getAttrList(a.attrMapStar)
table.sort(a.attrList,k)
table.sort(a.attrListLevel,k)
table.sort(a.attrListStar,k)
end
function isAdvanced(a)return a.advance_level>=1 end
function isReinforced(a)return a.reinforce_level>=1 end
_B(_M,"setReinforceLevel",1248)
function getReinforceAdd(a,b)
local c={}
local d=a.dbItem.lv_up_att
local e=g.databaseManager.counsellorArmInfoReader:getLevelAttr(d,a.reinforce_level-b)
local f=g.databaseManager.counsellorArmInfoReader:getLevelAttr(d,a.reinforce_level)
if not(f)then return{}end
for h,i in pairs(f)do
c[h]=i-(e[h]or 0)
end
local j=g.attrUtil:getAttrList(c)
table.sort(j,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
return j
end
function getNextLevelAttr(a,b)
if a.reinforce_level>=a:levelLimit()then return end
local c=a.dbItem.lv_up_att
local d=g.databaseManager.counsellorArmInfoReader:getLevelAttr(c,a.reinforce_level)
local e=g.databaseManager.counsellorArmInfoReader:getLevelAttr(c,a.reinforce_level+1)
if not(e and e[b])then return end
return e[b]-(d[b]or 0)
end
function getNextStarAttr(a,b)
if a.advance_level>=a:starLimit()then return end
local c=a.dbItem.star_att
local d=g.databaseManager.counsellorArmInfoReader:getStarAttr(c,a.advance_level)
local e=g.databaseManager.counsellorArmInfoReader:getStarAttr(c,a.advance_level+1)
if not e[b]then return end
return e[b]-(d[b]or 0)
end
function isAdvanceLimit(a)return a.advance_level>=a:starLimit()end
function starLimit(a)return g.mainData.userdata.counsellor_arm_starMax end
function isReinforceLimit(a)return a.reinforce_level>=a:levelLimit()end
function levelLimit(a)return g.mainData.userdata.counsellor_arm_levelMax end
_B(_M,"setAdvanceLevel",1498)
function isCanUpStar(a,b)
if a:starLimit()<=a.advance_level then
if b then
g.alertSuspend:showAlert(lang("translate_3530"))
end
return false
end
local c=a.dbItem.star_need_level
if c[a.advance_level+1]and c[a.advance_level+1]>a.reinforce_level then
if b then
g.alertSuspend:showAlert(string.format(lang("pet_10")))
end
return false
end
local d=a.dbItem.star_cost[a.advance_level+1]
local e=g.mainData.bagData:getNumByTempId(d[1])
if d[2]>e then
if b then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})
end
return false
end
return true
end
function reinforceReborn(a)
a.reinforce_level=0
a.advance_level=0
a:_calculateAttr()
end
function isCanUpLevel(a,b)
if a:levelLimit()<=a.reinforce_level then
if b then
g.alertSuspend:showAlert(lang("translate_3532"))
end
return false
end
local c=g.databaseManager.counsellorArmLevelCostReader:getRowById(a.reinforce_level+1)
local d=c["cost_"..a.dbItem.lv_up_cost][1]
local e=g.mainData.bagData:getNumByTempId(d[1])
if d[2]>e then
if b then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})
end
return false
end
return true
end
_B(_M,"getIsLock",6,"bindFormationPos",2994,"unbindFormationPos",2737)
function getCounsellorItem(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getCounsellorInfo(a.formationPos):getCounsellorItem()
end
return nil
end
function getCounsellorInfo(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getCounsellorInfo(a.formationPos)
end
return nil
end
_B(_M,"getNextStrengthGift",3)
function getNextAdvancedGift(a)return a.dbItem.star_gift[a.advance_level+1]end
function getCurAdvancedGiftByLevel(a,b)return a.dbItem.star_gift[b]end
function getAdvancedGift(a,b)return a.dbItem.star_gift[b]end
function _calculateGiftAttr(a)
a.attrMapGift={}
for b=1,a.advance_level+1 do
local c=a.dbItem.star_gift_new[b]
if c>0 then
local d=g.databaseManager.herogiftReader:getRowById(c)
for e,f in ipairs(d.attri_ids)do
a.attrMapGift[f[1]]=f[2]
end
end
end
end
function getNameWithProgressLevel(a)
local b=" "
if(a.reinforce_level>0)then
b=string.format("+%s",a.reinforce_level)
end
return string.format("%s%s",a.dbItem["name"],b)
end
_B(_M,"getStarAttrMapTemp",7492) end)
_R("game/struct/item/CounsellorFragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
a.counsellorDbItem=g.databaseManager.counsellorInfoReader:getRowById(a.dbItem.composit_id)
a.heroDbItem=g.databaseManager.heroReader:getRowById(a.counsellorDbItem.hero_id)
a.frag_count=a.dbItem.frag_count
end end)
_R("game/struct/item/CounsellorItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
progress_level=nil
awake_level=nil
reinforce_level=nil
reinforce_exp=nil
reinforce_cost=nil
attrMap=nil
attrMapGift=nil
progressAttrMap=nil
attrSpecial=nil
formationPos=nil
type=nil
_B(_M,"initData",4139)
function initDataByTid(a,b)
super.initData(a,0,{},g.databaseManager.counsellorInfoReader:getRowById(b))
a:_init()
a:initBaseData(true)
a:_calculateAttr()
end
function initBaseData(a,b)
if b then
a.isFake=true
a.reinforce_level=1
a.reinforce_exp=0
a.advance_level=0
a.counsellor_awake=0
a.washMap={}
for c=1,a.dbItem.xilian_num do
a.washMap[c]={}
end
a.washTmp={}
a.washReturn={}
else
a.reinforce_level=a.text["progress_level"]or 1
a.reinforce_exp=a.text["total_exp"]or 0
a.advance_level=a.text["star_level"]or 0
a.counsellor_awake=a.text["counsellor_awake"]or 0
a.washMap=toarray(a.text["counsellor_wash"]or{})
a.washTmp=clone(a.text["wash_tmp"]or{})
a.washReturn=clone(a.text["counsellor_wash_return"]or{})
end
end
_B(_M,"getDecomposeId",2)
function _init(a)
a.record=g.databaseManager.heroReader:getRowById(a.dbItem.hero_id)
a.attrMap={}
a.attrMapGift={}
a.attrMapWash={}
end
_B(_M,"ctor",950,"getAttr",1045)
function _calculateAttr(a)
a.attrMap={}
a.attrMapGift={}
for b,c in ipairs(a.dbItem["base_ids"])do
a.attrMap[c[1]]=c[2]
end
local d=a.dbItem.base_grow_type
for e,f in pairs(g.databaseManager.counsellorInfoReader:getLevelAttr(d,a.reinforce_level))do
a.attrMap[e]=(a.attrMap[e]or 0)+f
end
local h=a.dbItem.star_grow_type
for i,j in pairs(g.databaseManager.counsellorInfoReader:getStarAttr(h,a.advance_level))do
a.attrMap[i]=(a.attrMap[i]or 0)+j
end
local k=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.dbItem.id,a.dbItem.awake_level_up[1]-1)
local l=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.dbItem.id,a.counsellor_awake)
if l then
for m,n in pairs(l)do
a.attrMap[m]=(a.attrMap[m]or 0)+(l[m]or 0)-(k[m]or 0)
end
end
a.attrList=g.attrUtil:getAttrList(a.attrMap)
table.sort(a.attrList,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
a:_calculateAttrGift()
a:_calculateAttrWash()
end
function _calculateAttrGift(a)
for b=1,a.advance_level do
local c=a.dbItem.star_gift_new[b]
if c~=0 then
local d=g.databaseManager.herogiftReader:getRowById(c)
if(d["gift_type"]==1 and d["attri_ids"])then
for e,f in ipairs(d["attri_ids"])do
a.attrMapGift[f[1]]=(a.attrMapGift[f[1]]or 0)+f[2]
end
end
end
end
local h=a.dbItem.awake_level_up[1]
local i=a.dbItem.awake_level_up[#a.dbItem.awake_level_up]
for j=h,math.min(i,a.counsellor_awake)do
local k=g.databaseManager.counsellorAwakeReader:getRowById(j)
local l=k.level_gift1 or k.level_gift2
if l and l~=0 then
local m=g.databaseManager.herogiftReader:getRowById(l)
if(m["gift_type"]==1 and m["attri_ids"])then
for n,o in ipairs(m["attri_ids"])do
a.attrMapGift[o[1]]=(a.attrMapGift[o[1]]or 0)+o[2]
end
end
end
end
end
function _calculateAttrWash(a)
a.attrMapWash={}
for b,c in pairs(a.washMap)do
if c.attr_id then
local d=g.databaseManager.counsellorWashReader:getRowById(c.attr_id)
local e=d.affix_id
a.attrMapWash[e]=c.attr_num
end
end
end
function getNextLevelAttr(a,b)
if a.reinforce_level>=a:levelLimit()then return end
local c=a.dbItem.base_grow_type
local d=g.databaseManager.counsellorInfoReader:getLevelAttr(c,a.reinforce_level)
local e=g.databaseManager.counsellorInfoReader:getLevelAttr(c,a.reinforce_level+1)
if not(e and e[b])then return end
return e[b]-(d[b]or 0)
end
function getNextStarAttr(a,b)
if a.advance_level>=a:starLimit()then return end
local c=a.dbItem.base_grow_type
local d=g.databaseManager.counsellorInfoReader:getStarAttr(c,a.advance_level)
local e=g.databaseManager.counsellorInfoReader:getStarAttr(c,a.advance_level+1)
if not e[b]then return end
return e[b]-(d[b]or 0)
end
function levelLimit(a)return g.mainData.userdata.counsellor_levelMax end
function starLimit(a)return#a.dbItem.star_need_level end
function getDefaultSound(a)return a:_getRandomId(a.dbItem["default_sound"])end
_B(_M,"_getRandomId",3862)
function getLihuiId(a)return a.dbItem["lh_id"]end
function getMotionId(a)return a.dbItem["motion_id"]end
function getMotionEffect(a)return a.record["motion_effect"]end
function getName(a)return a.dbItem["name"]end
function getDefaultSound(a)return a:_getRandomId(a.dbItem["default_sound"])end
function getQuality(a)return a.dbItem.quality end
function bindFormationPos(a,b)
if(a.formationPos~=nil)then
Logger.showFatal("bindFormationPos 军师能还没有解绑")
return
end
a.formationPos=b
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
Logger.showFatal("unFormationPos 军师还没有绑定")
return
end
a.formationPos=nil
end
function getHeroInfo(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getHeroInfo(a.formationPos)
end
return nil
end
function getHeroInfo(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getHeroInfo(a.formationPos)
end
return nil
end
_B(_M,"getReinforceMax",257,"getReinforceExp",5648,"getLevelTotalExp",3124,"setReinforceLevel",2879)
function isAdvanced(a)return a.advance_level>=1 end
_B(_M,"isReinforced",1220,"getLevelTotalReinforceExp",3630,"setAdvanceLevel",1498)
function isCanUpStar(a,b)
if a:starLimit()<=a.advance_level then
if b then
g.alertSuspend:showAlert(lang("translate_3530"))
end
return false
end
local c=a.dbItem.star_need_level
if c[a.advance_level+1]and c[a.advance_level+1]>a.reinforce_level then
if b then
g.alertSuspend:showAlert(string.format(lang("pet_10")))
end
return false
end
local d=a.dbItem.star_cost[a.advance_level+1]
local e=require("game.modules.counsellor.CounsellorProxy"):ins()
local f=e:getCounsellorItemMaterialNum(d[1],a)
if d[2]>f then
if b then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})
end
return false
end
return true
end
function isCanUpLevel(a,b)
if a:levelLimit()<=a.reinforce_level then
if b then
g.alertSuspend:showAlert(lang("translate_3532"))
end
return false
end
local c=a.dbItem.exp_cost
local d=g.mainData.bagData:getNumByTempId(c)
if 1>d then
if b then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})
end
return false
end
return true
end
function getReinforceAdd(a,b)
local c={}
local d=a.dbItem.base_grow_type
local e=g.databaseManager.counsellorInfoReader:getLevelAttr(d,a.reinforce_level-b)
local f=g.databaseManager.counsellorInfoReader:getLevelAttr(d,a.reinforce_level)
if not(f)then return{}end
for h,i in pairs(f)do
c[h]=i-(e[h]or 0)
end
local j=g.attrUtil:getAttrList(c)
table.sort(j,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
return j
end
_B(_M,"isCanReborn",6)
function awakeLevelUp(a,b)a.counsellor_awake=b a:_calculateAttr()end
function isMaxAwake(a)
local b=false
local c=a.dbItem.awake_level_up
if a.counsellor_awake>=c[#c]then
b=true
end
return b
end
function getAwakeAdd(a,b)
local c={}
local d=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.dbItem.id,a.counsellor_awake-1)
local e=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.dbItem.id,a.counsellor_awake)
if not(e)then return{}end
for f,h in pairs(e)do
c[f]=h-(d[f]or 0)
end
local i=g.attrUtil:getAttrList(c)
table.sort(i,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
return i
end end)
_R("game/struct/item/DirectItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950,"initData",2188,"isComposeItem",6) end)
_R("game/struct/item/FragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_M=getfenv(1)
armData=nil
_dataField="armData"
_checkReaderName=nil
_missingEntityLabel=nil
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
if not a.dbItem or a.dbItem.composit_id==nil then
return
end
if a._checkReaderName then
if not g.databaseManager[a._checkReaderName]:checkHasId(a.dbItem.composit_id)then
Logger.showFatal(string.format("不存在的%sid %s  对应碎片id %s",a._missingEntityLabel or"",a.dbItem.composit_id,a.dbItem.id))
return
end
end
a[a._dataField]=g.itemFactory:getRecord(a.dbItem.composit_id)
end
_B(_M,"isComposeArm",877)
function getItemClass(a)return a[a._dataField].item_class end
function resetDataByTid(a,b)
super.resetDataByTid(a,b)
a[a._dataField]=g.itemFactory:getRecord(a.dbItem.composit_id)
end end)
_R("game/struct/item/GemItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950,"initData",2188)
function setHalidomIdAndPos(a,b,c)a.position=c a.halidom_id=b end
function getHalidomInfo(a)
if a.halidom_id then
return g.mainData.halidomData.halidomMap[a.halidom_id]
end
end end)
_R("game/struct/item/GodAnimalFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="godAnimalData"
_checkReaderName="godAnimalInfoReader"
_missingEntityLabel="神兽"
isComposeGodAnimal=isComposeArm end)
_R("game/struct/item/GodAnimalItem",function()return function(...) module(...,seeall("game.struct.item.BaseCompanionAnimalItem"),_PS)
_M=getfenv(1)
local _TierMixin=_RS"item.TieredProgressionMixin"
GodAnimalUnionInfo=_RS"godAnimal.GodAnimalUnionInfo"
_unionInfoClass=GodAnimalUnionInfo
_companionPrefix="godAnimal"
_companionLabel="神兽"
_defaultAttrRate=0
_redRankKey="godAnimal_red_rank"
_redLevelKey="godAnimal_red_level"
function _init(a)
a.attrMap={}
a.attrGetMap={}
a.progressAttrMap={}
a.real_progressAttrMap={}
a.giftAttrMap={}
a.redGiftAttrMap={}
a.goldGiftAttrMap={}
a.red_attrMap={}
a.red_attrAllMap={}
a.gold_attrMap={}
a.gold_attrAllMap={}
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
a.red_get_attr_Map={}
a.red_get_attr_allMap={}
a.gold_get_attr_Map={}
a.gold_get_attr_allMap={}
a.colorGold_attrMap={}
a.colorGold_attrAllMap={}
a._colorGoldMorale=0
a._colorGoldGiftPoint=0
a._colorGoldGiftPointUsed=0
a.trayGold_attrMap={}
a.trayGold_attrAllMap={}
a._trayGoldMorale=0
a._trayGoldGiftPoint=0
a._trayGoldGiftPointUsed=0
a:setColorGoldGifts(a.colorGoldGifts or{})
a:setTrayGoldGifts(a.trayGoldGifts or{})
a:initGiftMap()
a:initUnlockGiftMap()
a:initUnionInfo()
a:_calculateAttr()
a:_calculateProgressAttr()
a:_calculateUnionAttr()
end
function _calculateAttr(a)
a.attrMap={}
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level,a.star_level)}
table.insert(a.attrMap,e)
end
a:_caculateRedAttrMap()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
a.attrGetMap=g.attrUtil:getAttrMap(a.attrMap)
end
function _calculateAttrBase(a,b,c,d)
local e=a.dbItem["attrBaseMap"][b]or 0
local f=a.dbItem["attrReinforceMap"][b]or 0
local g=a.dbItem["attrStarMap"][b]or 0
local h=(e+(c-1)*(f+d*g))
return h
end
function _calculateProgressAttr(a)
a.giftAttrMap={}
a.progressAttrMap={}
local b=a.progress_level
for c,d in ipairs(a.dbItem["progress_ids"])do
local e=d[1]
local f={e,a.dbItem["attrProgressMap"][e]*b}
table.insert(a.progressAttrMap,f)
end
a.real_progressAttrMap=g.attrUtil:getAttrMap(a.progressAttrMap)
local h=a.unlockGiftMap
for i=0,b do
if h[i]then
local j=g.databaseManager.herogiftReader:getRowById(h[i])
g.attrUtil:addAttrs(a.giftAttrMap,j["attri_ids"])
end
end
local k=0
for l,m in ipairs(a.dbItem["add_attr_rate"])do
if b<m[1]then
break
end
k=k+m[2]
end
a.attrRate=k/10000
end
function initUnlockGiftMap(a)
a.unlockGiftMap={}
local b
for c,d in ipairs(a.dbItem["gift_id"])do
a.unlockGiftMap[d[1]]=d[2]
end
end
function getUnlockSkill(a,b)return a.unlockGiftMap[b]end
function isProgressed(a)return a.progress_exp>0 end
function getReinforceRate(a)
local b={}
for c,d in ipairs(a.dbItem["base_ids"])do
local e=d[1]
local f=a.dbItem["attrBaseMap"][e]or 0
local g=a.dbItem["attrReinforceMap"][e]or 0
local h=a.dbItem["attrStarMap"][e]or 0
local i={e,g+a.star_level*h}
table.insert(b,i)
end
return b
end
function initGiftMap(a)
a.giftMap_strength={}
a.gift_attrMap={}
a.giftMap_colorGold={}
a.giftMap_trayGold={}
if(a["dbItem"]["strength_gift"])then
for b,c in ipairs(a["dbItem"]["strength_gift"])do
local d,e=c[1],c[2]
a.giftMap_strength[d]=e
end
end
a:initRedGiftMap()
a:initGodGiftMap()
a:initDarkGoldGiftMap()
a:initPurpleGoldGiftMap()
a:updateColorGoldGiftMap()
a:updateTrayGoldGiftMap()
end
function _caculateDarkGoldAttrMap(a)
local b=g.itemFactory:getRecord(a:getPrototypeTid())["quality"]
local c="darkGold_attrs_all"
if b==5 then
c="OdarkGold_attrs_all"
elseif b==6 then
c="RdarkGold_attrs_all"
elseif b==7 then
c="GdarkGold_attrs_all"
end
a._morale=0
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
a.darkGold_get_attr_Map={}
a.darkGold_get_attr_allMap={}
for d=1,a["darkGold_level_attr_index"]do
local e=d
local f=g.databaseManager.godAnimalDarkGoldUpReader:getRowById(e)
local h=f[c]or{}
for i,j in pairs(h)do
local k=a.darkGold_get_attr_allMap[j[1]]or 0
a.darkGold_get_attr_allMap[j[1]]=k+j[2]
end
local l=f.morale
a._morale=a._morale+l
end
for m,n in pairs(a.darkGold_get_attr_Map)do
table.insert(a.darkGold_attrMap,{m,n})
end
for o,p in pairs(a.darkGold_get_attr_allMap)do
table.insert(a.darkGold_attrAllMap,{o,p})
end
end
function _caculatePurpleGoldAttrMap(a)
local b=g.itemFactory:getRecord(a:getPrototypeTid())["quality"]
local c=a.route or 0
local d
if b==5 then
d="OpurpleGold_attrs_all"
elseif b==6 then
d="RpurpleGold_attrs_all"
elseif b==7 then
d="GpurpleGold_attrs_all"
end
a._purpleGoldMorale=0
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
a.purpleGold_get_attr_Map={}
a.purpleGold_get_attr_allMap={}
for e=1,a["purpleGold_level_attr_index"]do
local f=e
local h=g.databaseManager.godAnimalPurpleGoldUpReader:getRowById(f)
local i=h[d]or{}
for j,k in pairs(i)do
local l=a.purpleGold_get_attr_allMap[k[1]]or 0
a.purpleGold_get_attr_allMap[k[1]]=l+k[2]
end
local m=h.purpleGold_morale
a._purpleGoldMorale=a._purpleGoldMorale+m
end
for n,o in pairs(a.purpleGold_get_attr_Map)do
table.insert(a.purpleGold_attrMap,{n,o})
end
for p,q in pairs(a.purpleGold_get_attr_allMap)do
table.insert(a.purpleGold_attrAllMap,{p,q})
end
end
function _caculateColorGoldAttrMap(a)
a._colorGoldMorale=0
a._colorGoldGiftPoint=0
a.colorGold_attrMap={}
a.colorGold_attrAllMap={}
a.colorGold_get_attr_Map={}
a.colorGold_get_attr_allMap={}
for b=1,a["colorGold_level_attr_index"]do
local c=b
local d=g.databaseManager.godAnimalColorGoldUpReader:getRowById(c)
local e=d["colorGold_atts"]or{}
for f,h in pairs(e)do
local i=a.colorGold_get_attr_Map[h[1]]or 0
a.colorGold_get_attr_Map[h[1]]=i+h[2]
end
local j=d["attrs"..a.origin_quality]or{}
for k,l in pairs(j)do
local m=a.colorGold_get_attr_allMap[l[1]]or 0
a.colorGold_get_attr_allMap[l[1]]=m+l[2]
end
local n=d.colorGold_morale or 0
a._colorGoldMorale=a._colorGoldMorale+n
local o=d.colorGold_gift_point
a._colorGoldGiftPoint=a._colorGoldGiftPoint+o
end
for p,q in pairs(a.colorGold_get_attr_Map)do
table.insert(a.colorGold_attrMap,{p,q})
end
for r,s in pairs(a.colorGold_get_attr_allMap)do
table.insert(a.colorGold_attrAllMap,{r,s})
end
end
function _caculateTrayGoldAttrMap(a)
a._trayGoldMorale=0
a._trayGoldGiftPoint=0
a.trayGold_attrMap={}
a.trayGold_attrAllMap={}
a.trayGold_get_attr_Map={}
a.trayGold_get_attr_allMap={}
for b=1,a["trayGold_level_attr_index"]do
local c=b
local d=g.databaseManager.godAnimalTrayGoldUpReader:getRowById(c)
local e=d["trayGold_atts"]or{}
for f,h in pairs(e)do
local i=a.trayGold_get_attr_Map[h[1]]or 0
a.trayGold_get_attr_Map[h[1]]=i+h[2]
end
local j=d["attrs"..a.origin_quality]or{}
for k,l in pairs(j)do
local m=a.trayGold_get_attr_allMap[l[1]]or 0
a.trayGold_get_attr_allMap[l[1]]=m+l[2]
end
local n=d.trayGold_morale or 0
a._trayGoldMorale=a._trayGoldMorale+n
local o=d.trayGold_gift_point
a._trayGoldGiftPoint=a._trayGoldGiftPoint+o
end
for p,q in pairs(a.trayGold_get_attr_Map)do
table.insert(a.trayGold_attrMap,{p,q})
end
for r,s in pairs(a.trayGold_get_attr_allMap)do
table.insert(a.trayGold_attrAllMap,{r,s})
end
end
function setRedRankAndLevel(a,b,c)
a.red_rank=b
a.red_level=c
local d=g.mainData.userdata.currentConfig["godAnimal_red_number"]
a.is_redMax=a.red_rank>=d[1]
a.red_level_attr_index=b*(d[2])+c
if a.formationBind then
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_setCalculateFlag()
end
end
function setGoldRankAndLevel(a,b,c)
a.gold_rank=b
a.gold_level=c
local d=g.mainData.userdata.currentConfig["godAnimal_gold_number"]
a.is_goldMax=a.gold_rank>=d[1]
a.gold_level_attr_index=b*(d[2])+c
if a.formationBind or a.protectionPos then
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_setCalculateFlag()
end
end
function setDarkGoldRankAndLevel(a,b,c)
a.darkGold_rank=b
a.darkGold_level=c
local d=g.mainData.userdata.currentConfig["godAnimal_darkGold_number"]
a.is_darkGoldMax=a.darkGold_rank>=d[1]
a.darkGold_level_attr_index=b*(d[2])+c
if a.formationBind or a.protectionPos then
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_setCalculateFlag()
end
end
function setPurpleGoldRankAndLevel(a,b,c)
a.purpleGold_rank=b
a.purpleGold_level=c
local d=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]
a.is_purpleGoldMax=a.purpleGold_rank>=d[1]
a.purpleGold_level_attr_index=b*(d[2])+c
if a.formationBind or a.protectionPos then
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_setCalculateFlag()
end
end
_TierMixin.defIsMaxOnly(_M,"DarkGold","darkGold")
_TierMixin.defIsMaxOnly(_M,"PurpleGold","purpleGold")
_B(_M,"getMorale",63)
function getPurpleGoldMorale(a)return a._purpleGoldMorale end
_TierMixin.defMaxMorale(_M,"getMaxMorale","isCanUpDarkGold",true,"godAnimal_darkGold_number","godAnimalDarkGoldUpReader","morale")
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","isCanUpPurpleGold",true,"godanimal_purpleGold_number","godAnimalPurpleGoldUpReader","purpleGold_morale")
function isCanUpDarkGold(a)return a.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_GOLD end
function isCanUpPurpleGold(a)
return a.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_DARK_GOLD
end
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_208","dbItem","colorGold_open")
function setColorGoldRankAndLevel(a,b,c)
a.colorGold_rank=b
a.colorGold_level=c
local d=g.mainData.userdata.currentConfig["godAnimal_colorGold_number"]
a.is_colorGoldMax=a.colorGold_rank>=d[1]
a.colorGold_level_attr_index=b*(d[2])+c
if a.formationBind or a.protectionPos then
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_calculateColorGoldGiftAttrMap()
a:_setCalculateFlag()
end
end
function initOriginQuality(a)
a.origin_quality=a.dbItem["quality"]
if(a.dbItem["quality"]==7 and a.dbItem["before_gold"])then
local b=g.databaseManager.godAnimalInfoReader:getRowById(a.dbItem["before_gold"])
if(b["before_red"])then
local c=g.databaseManager.godAnimalInfoReader:getRowById(b["before_red"])
a.origin_quality=c["quality"]
else
a.origin_quality=b["quality"]
end
end
if(a.dbItem["quality"]==6 and a.dbItem["before_red"])then
local d=g.databaseManager.godAnimalInfoReader:getRowById(a.dbItem["before_red"])
a.origin_quality=d["quality"]
end
if a.dbItem["quality"]>=8 then
local e=g.databaseManager.godAnimalInfoReader:getRowById(a.dbItem["prototype"])
a.origin_quality=e["quality"]
end
end
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_241","dbItem","trayGold_open")
_TierMixin.defIsMaxOnly(_M,"TrayGold","trayGold")
function setTrayGoldRankAndLevel(a,b,c)
a.trayGold_rank=b
a.trayGold_level=c
local d=g.mainData.userdata.currentConfig["godAnimal_trayGold_number"]
a.is_trayGoldMax=a.trayGold_rank>=d[1]
a.trayGold_level_attr_index=b*(d[2])+c
if a.formationBind or a.protectionPos then
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateTrayGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_caculateDarkGoldGiftAttrMap()
a:_caculatePurpleGoldGiftAttrMap()
a:_calculateTrayGoldGiftAttrMap()
a:_setCalculateFlag()
end
end end end,true)
_R("game/struct/item/GodArmGemItem",function(...) module(...,seeall("game.struct.item.GemItem"),_PS)_M=getfenv(1)
_B(_M,"getHalidomInfo",2) end)
_R("game/struct/item/GodFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="godData"
_checkReaderName="godInfoReader"
_missingEntityLabel="神兵"
isComposeGod=isComposeArm end)
_R("game/struct/item/GodItem",function()return function(...) module(...,seeall("game.struct.item.ArmItem"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
godArm_last_wash=nil
godArm_wash=nil
upgrade_level=nil
attrMap=nil
progress_attrMap=nil
wash_attrMap=nil
wash_max_value_map=nil
keyIndexMap=nil
godArm_real_wash=nil
godArm_real_wash_last_info=nil
godArm_real_wash_count=nil
godArm_lock=nil
wash_group_attrMap=nil
godArm_gold_rank=nil
godArm_red_rank=nil
godArm_va_gem=nil
giftMap_gold=nil
giftMap_red=nil
origin_quality=nil
function _init(a)
super._init(a)
a:initOriginQuality()
a:initKeyIndexMap()
a.godArm_last_wash=a.text["godArm_last_wash"]or{}
a.godArm_wash=a.text["godArm_wash"]or{}
a.upgrade_level=a.text["upgrade_level"]or 0
a.text["progress_level"]=a.upgrade_level
a.godArm_wash_cost=a.text["godArm_wash_cost"]or{}
a.godArm_real_wash=a.text["godArm_real_wash"]or{}
a.godArm_real_wash_count=a.text["godArm_real_wash_count"]or{}
a.godArm_real_wash_last_info=a.text["godArm_real_wash_last_info"]or{}
a.godArm_wash_cost=a:cloneTable(a.godArm_wash_cost)
a.godArm_last_wash=a:cloneTable(a.godArm_last_wash)
a.godArm_real_wash=a:cloneTable(a.godArm_real_wash)
a.godArm_real_wash_count=a:cloneTable(a.godArm_real_wash_count)
a.godArm_real_wash_last_info=a:cloneTable(a.godArm_real_wash_last_info)
a.godArm_wash=a:cloneTable(a.godArm_wash)
a.wash_max_value_map={}
a.godArm_lock=a.text["godArm_lock"]or 0
a.godArm_realwash_map=g.mainData.userdata.godArm_realwash_map or{}
a.realwash_attr_num=#(a.godArm_realwash_map[a.origin_quality]or{})
a.godArm_red_rank=a.text["godArm_red_rank"]or 0
a.godArm_gold_rank=a.text["godArm_gold_rank"]or 0
a:setDarkGoldRankAndLevel(a.text["dark_gold_rank"]or 0,a.text["dark_gold_level"]or 0)
a:setPurpleGoldRankAndLevel(a.text["purple_gold_rank"]or 0,a.text["purple_gold_level"]or 0)
a:setColorGoldRankAndLevel(a.text["color_gold_rank"]or 0,a.text["color_gold_level"]or 0)
a:setTrayGoldRankAndLevel(a.text["nirvana_gold_rank"]or 0,a.text["nirvana_gold_level"]or 0)
if not a:_tmIsGodTM()then
a:setGildGoldRankAndLevel(a.text["gild_gold_rank"]or 0,a.text["gild_gold_level"]or 0)
end
a:initRedGiftMap()
a:initGodGiftMap()
a:initGodGemMap(a.text["godArm_va_gem"]or{})
end
_B(_M,"cloneTable",3261)
function initKeyIndexMap(a)
a.keyIndexMap={}
for b,c in ipairs(a.dbItem["wash_base"])do
local d=nil
if(type(c)=="number")then
d=c
a.keyIndexMap[d]=b
elseif(type(c)=="table")then
for e,f in ipairs(c)do
d=f
a.keyIndexMap[d]=b
end
end
end
end
function initOriginQuality(a)
a.origin_quality=a.dbItem["quality"]
if(a.dbItem["quality"]==7 and a.dbItem["before_gold"])then
local b=g.databaseManager.godInfoReader:getRowById(a.dbItem["before_gold"])
if(b["before_red"])then
local c=g.databaseManager.godInfoReader:getRowById(b["before_red"])
a.origin_quality=c["quality"]
else
a.origin_quality=b["quality"]
end
end
if(a.dbItem["quality"]==6 and a.dbItem["before_red"])then
local d=g.databaseManager.godInfoReader:getRowById(a.dbItem["before_red"])
a.origin_quality=d["quality"]
end
if a.dbItem["quality"]>=8 then
local e=g.databaseManager.godInfoReader:getRowById(a.dbItem["prototype"])
a.origin_quality=e["quality"]
end
end
function isHasWashed(a)
for b,c in pairs(a.godArm_wash_cost)do
return true
end
return false
end
function isHaveRealWashed(a)
for b,c in pairs(a.godArm_real_wash)do
if(c>0)then return true end
end
for d,e in pairs(a.godArm_real_wash_last_info)do
if(e>0)then return true end
end
return false
end
function setUpgradeLevel(a,b)
a.upgrade_level=b
a:_calculateAttr()
a:_setCalculateFlag()
a:checkUnionState()
a.progress_level=a.upgrade_level
end
function checkUnionState(a)
if(a:isCanActivateUnion()and a.formationPos)then
local b=g.mainData.heroFormationData:updateArmUnionState(a.formationPos)
end
end
function getUpgradeLevel(a)return a.upgrade_level end
function setWash(a,b)
a.godArm_wash=b
a:_calculateAttr()
a:_setCalculateFlag()
end
function setLastWash(a,b)a.godArm_last_wash=b end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e=c[2]
table.insert(a.attrMap,{d,e})
end
a:_calculateUpgradeAttr()
for f,g in pairs(a.keyIndexMap)do
table.insert(a.attrMap,{f,a:getTotalWashAttrByIndex(g)})
end
a:_calculateWashAttr()
a:_calculateGiftAttr()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
if not a:_tmIsGodTM()then
a:_caculateGildGoldAttrMap()
end
end
function getTotalAttr(a)
local b={}
for c,d in ipairs(a.dbItem["base_ids"])do
local e=d[1]
local f=d[2]
table.insert(b,{e,f})
end
for g,h in ipairs(a.dbItem["upgrade_add"])do
local i=h[1]
local j=h[2]
local k=false
for l,m in pairs(b)do
if m[1]==i then
m[2]=m[2]+j*a.upgrade_level
k=true
end
end
if k==false then
table.insert(b,{i,j})
end
end
local n={}
for o,p in ipairs(a.dbItem["wash_base"])do
if(type(p)=="number")then
table.insert(n,p)
elseif(type(p)=="table")then
for q,r in ipairs(p)do
table.insert(n,r)
end
end
end
for s,t in ipairs(n)do
local u=a:getTotalWashAttrByKey(t)
local v=false
for w,x in pairs(b)do
if x[1]==t then
x[2]=x[2]+u
v=true
end
end
if v==false then
table.insert(b,{t,u})
end
end
return b
end
function _calculateUpgradeAttr(a)
a:_clearAttrMap(a.progress_attrMap)
for b,c in ipairs(a.dbItem["upgrade_add"])do
local d=c[1]
local e=c[2]
local f={d,e*a.upgrade_level}
table.insert(a.progress_attrMap,f)
end
a:_clearAttrMap(a.wash_max_value_map)
local wmv=a.dbItem["wash_max_value"]or{}
for g=1,math.min(a.upgrade_level or 0,#wmv)do
local h=wmv[g]
if type(h)=="table"then
for i,j in ipairs(h)do
a.wash_max_value_map[i]=(a.wash_max_value_map[i]or 0)+j
end
end
end
end
function isOpenRealWashAttr(a,b)
local c=a.godArm_realwash_map[a.origin_quality][b]or 0
return a.upgrade_level>=c
end
function _calculateWashAttr(a)
a.wash_attrMap={}
a.wash_group_attrMap={}
for b,c in pairs(a.godArm_real_wash)do
if(c>0 and a:isOpenRealWashAttr(b))then
local d=g.databaseManager.godArmRealwashReader:getRowById(c)
if(d["group_attr"]==1)then
for e,f in ipairs(d["attr"])do
local h=f[1]
local i=f[2]
a.wash_group_attrMap[h]=(a.wash_group_attrMap[h]or 0)+i
end
else
for j,k in ipairs(d["attr"])do
local l=k[1]
local m=k[2]
table.insert(a.wash_attrMap,{l,m})
end
end
end
end
end
function _calculateGiftAttr(a)
a:_clearAttrMap(a.gift_attrMap)
for b,c in ipairsByKey(a.giftMap_strength)do
if(a.upgrade_level>=b)then
local d=g.databaseManager.herogiftReader:getRowById(c)
for e,f in ipairs(d["attri_ids"])do
local h=f[1]
local i=f[2]
table.insert(a.gift_attrMap,{h,i})
end
end
end
for j,k in ipairsByKey(a.giftMap_red)do
if(a.godArm_red_rank>=j)then
local l=g.databaseManager.herogiftReader:getRowById(k)
for m,n in ipairs(l["attri_ids"])do
local o=n[1]
local p=n[2]
table.insert(a.gift_attrMap,{o,p})
end
end
end
for q,r in ipairsByKey(a.giftMap_gold)do
if(a.godArm_gold_rank>=q)then
local s=g.databaseManager.herogiftReader:getRowById(r)
for t,u in ipairs(s["attri_ids"])do
local v=u[1]
local w=u[2]
table.insert(a.gift_attrMap,{v,w})
end
end
end
for x,y in ipairsByKey(a.giftMap_darkGold)do
if(a.darkGold_rank>=x)then
local z=g.databaseManager.herogiftReader:getRowById(y)
for A,B in ipairs(z["attri_ids"])do
local C=B[1]
local D=B[2]
table.insert(a.gift_attrMap,{C,D})
end
end
end
for E,F in ipairsByKey(a.giftMap_purpleGold)do
if(a.purpleGold_rank>=E)then
local G=g.databaseManager.herogiftReader:getRowById(F)
for H,I in ipairs(G["attri_ids"])do
local J=I[1]
local K=I[2]
table.insert(a.gift_attrMap,{J,K})
end
end
end
if(a.colorGoldRoute and a.colorGoldRoute>0)then
for L,M in ipairs(a.giftMap_colorGold)do
local N=g.databaseManager.herogiftReader:getRowById(M)
for O,P in ipairs(N["attri_ids"])do
local Q=P[1]
local R=P[2]
table.insert(a.gift_attrMap,{Q,R})
end
end
end
if(a.trayGoldRoute and a.trayGoldRoute>0)then
for S,T in ipairs(a.giftMap_trayGold)do
local U=g.databaseManager.herogiftReader:getRowById(T)
for V,W in ipairs(U["attri_ids"])do
local X=W[1]
local Y=W[2]
table.insert(a.gift_attrMap,{X,Y})
end
end
end
if not a:_tmIsGodTM()and(a.gildGoldRoute and a.gildGoldRoute>0)then
for Z,aa in ipairs(a.giftMap_gildGold)do
local ab=g.databaseManager.herogiftReader:getRowById(aa)
for ac,ad in ipairs(ab["attri_ids"])do
local ae=ad[1]
local af=ad[2]
table.insert(a.gift_attrMap,{ae,af})
end
end
end
end
function getLastWashAttrByIndex(a,b)return a.godArm_last_wash[b]or 0 end
function getLastWashAttrByKey(a,b)local c=a.keyIndexMap[b]return a:getLastWashAttrByIndex(c)end
function getWashAttrByIndex(a,b)return a.godArm_wash[b]or 0 end
function getWashAttrByKey(a,b)local c=a.keyIndexMap[b]return a:getWashAttrByIndex(c)end
function getTotalWashAttrByIndex(a,b)
return a:getWashAttrByIndex(b)+(a.wash_max_value_map[b]or 0)
end
function getTotalWashAttrByKey(a,b)
local c=a.keyIndexMap[b]
local d=a.wash_max_value_map[c]or 0
return a:getWashAttrByKey(b)+d
end
function isCanActivateUnion(a,b)
return a.upgrade_level>=(g.mainData.userdata.currentConfig["godarm_union_limit"][b]or 0)
end
function getUpgradeAttrList(a,b)
local c={}
for d,e in ipairs(a.dbItem["upgrade_add"])do
local f=e[1]
local g=e[2]
local h={f,g*b}
table.insert(c,h)
end
return c
end
function addWashConsumeItem(a,b,c)
if a.godArm_wash_cost[tostring(b)]==nil then
a.godArm_wash_cost[tostring(b)]=0
end
a.godArm_wash_cost[tostring(b)]=a.godArm_wash_cost[tostring(b)]+c
end
function getWashConsumeItem(a)return a.godArm_wash_cost end
function getUpgradeName(a,b)
if b~=nil then
return a.dbItem.name.."+"..b
end
if a.upgrade_level==0 then
return a.dbItem.name
else
return a.dbItem.name.."+"..a.upgrade_level
end
end
function getAdvancedGift(a,b)
for c,d in pairs(a.dbItem.strength_gift)do
if d[1]==b then
return d[2]
end
end
return nil
end
function getMaxUpgradeLv(a)
return#(a.dbItem["upgrade_item_cost_num"]),#(a.dbItem["upgrade_item_cost_num"])<=a.upgrade_level
end
function isHasGift(a)
if a.dbItem["strength_gift"]==nil or next(a.dbItem["strength_gift"])==nil then
return false
else
return true
end
end
function isHasUnion(a)
if a.dbItem["union_hero"]==nil or next(a.dbItem["union_hero"])==nil then
return false
else
return true
end
end
function getWashCostItem(a)
local wc=a.dbItem.wash_cost or{}
local entry=wc[(a.upgrade_level or 0)+1]or wc[#wc]
if type(entry)~="table"then
return{10015,1}
end
return{entry[1],entry[2]}
end
function getSoundId(a)return a.dbItem["sound"]end
function swapSetCalculateFlag(a)a:_calculateAttr()a:_setCalculateFlag()end
function setRealWashId(a,b,c)
if(b>a.realwash_attr_num)then
return
end
a.godArm_real_wash[b]=c
end
function getRealWashId(a,b)
if(a.godArm_real_wash[b]and a.godArm_real_wash[b]>0)then
return a.godArm_real_wash[b]
end
end
function saveRealWashId(a,b)
local c=a.godArm_real_wash_last_info[b]
a.godArm_real_wash[b]=c
a.godArm_real_wash_last_info[b]=nil
a:_calculateAttr()
a:_setCalculateFlag()
end
function getLastRealWashId(a,b)
if(a.godArm_real_wash_last_info[b]and a.godArm_real_wash_last_info[b]>0)then
return a.godArm_real_wash_last_info[b]
end
end
function setLastRealWashId(a,b,c)a.godArm_real_wash_last_info[b]=c end
function getRealWashCount(a,b)return a.godArm_real_wash_count[b]or 0 end
function addRealWashCount(a,b)
local c=a.godArm_real_wash_count[b]or 0
a.godArm_real_wash_count[b]=c+1
end
function isHaveRealWash(a)
for b,c in pairs(a.godArm_real_wash)do
if(c>0)then
return true
end
end
end
function getNameWithUpgradeLevel(a)
if(a.upgrade_level>0)then
return string.format("%s+%s",a.dbItem["name"],a.upgrade_level)
end
return a.dbItem["name"]
end
function getIsLock(a)return a.godArm_lock==1 end
_B(_M,"initRedGiftMap",5594,"initGodGiftMap",5593)
function initGodGemMap(a,b)
b=toarray(b)
a.godArm_va_gem={}
local c=nil
local d=function(c)
if(c)then
for d,e in ipairs(c)do
a.godArm_va_gem[d]={
db_id=e,
id=b[d]
}
end
end
end
if(a["dbItem"]["quality"]>=6)then
c=a["dbItem"]["gem_cost_gold"][a.godArm_gold_rank+1]
else
c=a["dbItem"]["gem_cost_red"][a.godArm_red_rank+1]
end
d(c)
end
function getOpenGold(a)return a.dbItem["gold_open"]end
function getOpenRed(a)return a.dbItem["red_open"]end
function getIsCanGold(a)
local b=g.mainData.userdata.currentConfig["godarm_gold_limit"]
if g.mainData.userdata.level<b[1]then
return false
elseif a.dbItem["quality"]>=7 then
return false
elseif a:getUpgradeLevel()<b[2]then
return false
end
return true
end
function getNextGoldGift(a)
for b,c in ipairsByKey(a.giftMap_gold)do
if(b>a.godArm_gold_rank)then
return c,b
end
end
end
function getGoldRank(a)return a.godArm_gold_rank or 0 end
function setGoldRank(a,b)
local c=false
local d=g.mainData.userdata.currentConfig["godarm_gold_number"]
if b>=d[2]and a.dbItem["gold_id"]then
a:changeTid(a.dbItem["gold_id"])
c=true
end
a.godArm_gold_rank=b
a:_clearGem()
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
return c
end
function getNextRedGift(a)
for b,c in ipairsByKey(a.giftMap_red)do
if(b>a.godArm_red_rank)then
return c,b
end
end
end
function getRedRank(a)return a.godArm_red_rank or 0 end
function setRedRank(a,b)
local c=false
local d=g.mainData.userdata.currentConfig["godarm_gold_number"]
if b>=d[1]and a.dbItem["red_id"]then
a:changeTid(a.dbItem["red_id"])
c=true
end
a.godArm_red_rank=b
a:_clearGem()
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
return c
end
function isGoldMax(a,b)return a.dbItem["quality"]>=7 end
function getRedId(a,b)return a.dbItem["red_id"]end
function getGoldGem(a,b)return a.godArm_va_gem end
function getIsHaveGem(a)
for b,c in ipairs(a.godArm_va_gem)do
if c.id then
return true
end
end
return false
end
function setGoldGem(a,b,c)
a.godArm_va_gem[b].id=c
a:_caculateGoldAttrMap()
a:_setCalculateFlag()
end
function _clearGem(a)a.text["godArm_va_gem"]={}a:initGodGemMap(a.text["godArm_va_gem"])end
function _caculateGoldAttrMap(a)
a.gold_attrMap={}
if(a.godArm_red_rank>0)then
for b=1,a.godArm_red_rank do
local c=a.dbItem["gem_cost_red"][b]
a:_addGemAttr(c)
end
end
if(a.godArm_gold_rank>0)then
for d=1,a.godArm_gold_rank do
local e=a.dbItem["gem_cost_gold"][d]
a:_addGemAttr(e)
end
end
local f={}
for g,h in pairs(a.godArm_va_gem)do
if(h["id"])then
table.insert(f,h["db_id"])
end
end
a:_addGemAttr(f)
end
function _caculateDarkGoldAttrMap(a)
a._morale=0
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
local b={}
local c={}
for d=1,a["darkGold_level_attr_index"]do
local e=a.dbItem.darkGold_attrs[d]
local f=g.databaseManager.godArmDarkGoldUpReader:getRowById(e)
local h=f["darkGold_attrs"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["darkGold_attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsGodTM()then
local p=f.morale
a._morale=a._morale+p
end
end
for q,r in pairs(b)do
table.insert(a.darkGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.darkGold_attrAllMap,{s,t})
end
end
function _caculatePurpleGoldAttrMap(a)
a._purpleGoldMorale=0
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
local b={}
local c={}
for d=1,a["purpleGold_level_attr_index"]do
local e=a.dbItem.purpleGold_attrs[d]
local f=g.databaseManager.godArmPurpleGoldUpReader:getRowById(e)
local h=f["purpleGold_attr"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["purpleGold_all_attr"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsGodTM()then
local p=f.purpleGold_morale
a._purpleGoldMorale=a._purpleGoldMorale+p
end
end
for q,r in pairs(b)do
table.insert(a.purpleGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.purpleGold_attrAllMap,{s,t})
end
end
function _caculateColorGoldAttrMap(a)
a._colorGoldMorale=0
a._colorGoldGiftPoint=0
a.colorGold_attrMap={}
a.colorGold_attrAllMap={}
local b={}
local c={}
for d=1,a["colorGold_level_attr_index"]do
local e=d
local f=g.databaseManager.godArmColorGoldUpReader:getRowById(e)
local h=f["colorGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["colorGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsGodTM()then
local p=f.colorGold_morale
a._colorGoldMorale=a._colorGoldMorale+p
end
local q=f.colorGold_gift_point
a._colorGoldGiftPoint=a._colorGoldGiftPoint+q
end
for r,s in pairs(b)do
table.insert(a.colorGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.colorGold_attrAllMap,{t,u})
end
end
function _caculateTrayGoldAttrMap(a)
a._trayGoldMorale=0
a._trayGoldGiftPoint=0
a.trayGold_attrMap={}
a.trayGold_attrAllMap={}
local b={}
local c={}
for d=1,a["trayGold_level_attr_index"]do
local e=d
local f=g.databaseManager.godArmTrayGoldUpReader:getRowById(e)
local h=f["trayGold_atts"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["trayGold_all_atts"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
if not a:_tmIsGodTM()then
local p=f.trayGold_morale
a._trayGoldMorale=a._trayGoldMorale+p
end
local q=f.trayGold_gift_point
a._trayGoldGiftPoint=a._trayGoldGiftPoint+q
end
for r,s in pairs(b)do
table.insert(a.trayGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.trayGold_attrAllMap,{t,u})
end
end
_TierMixin.defCalcHighGoldAttrMap(_M,"GildGold","gildGold","godArmGildGoldUpReader",true)
function _addGemAttr(a,b)
for c,d in ipairs(b)do
local e=g.databaseManager.itemGodarmGemReader:getRowById(d)
for f,h in ipairs(e["attr"])do
table.insert(a.gold_attrMap,h)
end
end
end
function isUpRedGold(a)
return a.godArm_red_rank>0 or a.godArm_gold_rank>0 or a:getIsHaveGem()
end
function rebornRedGold(a)
if(a.dbItem["quality"]==7 and a.dbItem["before_gold"])then
local b=g.databaseManager.godInfoReader:getRowById(a.dbItem["before_gold"])
a:changeTid(b["before_red"]or a.dbItem["before_gold"])
end
if(a.dbItem["quality"]==6 and a.dbItem["before_red"])then
a:changeTid(a.dbItem["before_red"])
end
a.godArm_red_rank=0
a.godArm_gold_rank=0
a:_clearGem()
a:_calculateAttr()
a:_setCalculateFlag()
end
function changeTid(a,b)
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a:initOriginQuality()
a.realwash_attr_num=#(a.godArm_realwash_map[a.origin_quality]or{})
a:initKeyIndexMap()
a:initRedGiftMap()
a:initGodGiftMap()
a:checkUnionState()
end
_TierMixin.defSetItemRankAndLevel(_M,"DarkGold","darkGold","god_arm_darkGold_number",true)
_TierMixin.defIsCanUp(_M,"DarkGold","NODE_145","dbItem","darkGold_open")
function darkGoldReborn(a)
if a.is_darkGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_darkGold"],a)
a:changeTid(a.dbItem["before_darkGold"])
a.to_darkGold_tid=nil
end
a:setDarkGoldRankAndLevel(0,0)
a:_calculateAttr()
a:_setCalculateFlag()
end
function purpleGoldReborn(a)
if a.is_purpleGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_purpleGold"],a)
a:changeTid(a.dbItem["before_purpleGold"])
a.to_purpleGold_tid=nil
end
a:setPurpleGoldRankAndLevel(0,0)
a:_calculateAttr()
a:_setCalculateFlag()
end
_TierMixin.defItemReborn(_M,"ColorGold","colorGold","before_colorGold","colorGoldRoute",true,true,super,true)
_TierMixin.defItemReborn(_M,"TrayGold","trayGold","before_trayGold","trayGoldRoute",true,true,super,true)
_TierMixin.defItemReborn(_M,"GildGold","gildGold","before_gildGold","gildGoldRoute",true,true,super,true)
_TierMixin.defItemLevelUp(_M,"DarkGold","darkGold","darkGold_id",true,true,super)
_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","god_arm_darkGold_number")
_TierMixin.defMaxMorale(_M,"getMaxMorale","darkGold_open",false,"god_arm_darkGold_number","godArmDarkGoldUpReader","morale")
_TierMixin.defIsCanUp(_M,"PurpleGold","NODE_173","dbItem","purpleGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"PurpleGold","purpleGold","godarm_purpleGold_number",true)
_TierMixin.defItemLevelUp(_M,"PurpleGold","purpleGold","after_purpleGold",true,true,super)
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","purpleGold_open",false,"godarm_purpleGold_number","godArmPurpleGoldUpReader","purpleGold_morale")
_TierMixin.defSetItemRankAndLevel(_M,"ColorGold","colorGold","godarm_colorGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"ColorGold","colorGold","godarm_colorGold_number")
_TierMixin.defSetGifts(_M,"ColorGold","colorGold","godArmColorGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"ColorGold","colorGold","isPurpleGoldMax","colorgift","godArmColorGoldGiftReader")
_TierMixin.defItemLevelUp(_M,"ColorGold","colorGold","after_colorGold",false,true,super)
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_198","dbItem","colorGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"TrayGold","trayGold","godarm_trayGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","godarm_trayGold_number")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","godArmTrayGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"TrayGold","trayGold","isPurpleGoldMax","colorgift","godArmTrayGoldGiftReader")
_TierMixin.defItemLevelUp(_M,"TrayGold","trayGold","after_trayGold",false,true,super)
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_232","dbItem","trayGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"GildGold","gildGold","godarm_gildGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","godarm_gildGold_number")
_TierMixin.defSetGifts(_M,"GildGold","gildGold","godArmGildGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"GildGold","gildGold","isPurpleGoldMax","colorgift","godArmGildGoldGiftReader")
_TierMixin.defItemLevelUp(_M,"GildGold","gildGold","after_gildGold",false,true,super)
_TierMixin.defIsCanUp(_M,"GildGold","NODE_261","dbItem","gildGold_open")
_B(_M,"_tmIsGodTM",6) end end,true)
_A("game/struct/item/GreatSealFragmentItem","game/struct/item/BingShuFragmentItem")
_A("game/struct/item/HalidomFragmentItem","game/struct/item/BingShuFragmentItem")
_R("game/struct/item/HeroFragment",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
frag_count=nil
heroDbItem=nil
formationPos=nil
partnerPos=nil
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
a.heroDbItem=g.databaseManager.heroReader:getRowById(a.dbItem.composit_hero_id)
a.frag_count=a.heroDbItem.frag_count
end
function isComposeHero(a)return a.num>=a.frag_count end
function getFormationPos(a)
return g.mainData.heroFormationData:isHtidOnFormation(a.dbItem.composit_hero_id)
end
function getPartnerPos(a)
return g.mainData.heroFormationData:isHtidOnPartner(a.dbItem.composit_hero_id)
end
function getJiBan(a)
return g.mainData.heroFormationData:isUnionNeedHero(a.dbItem.composit_hero_id)
end
function resetDataByTid(a,b)
super.resetDataByTid(a,b)
a.heroDbItem=g.databaseManager.heroReader:getRowById(a.dbItem.composit_hero_id)
a.frag_count=a.heroDbItem.frag_count
end end)
_R("game/struct/item/HeroLegendFragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)composit_record=nil
function initData(a,b,c,d)
super.initData(a,b,c,d)
if not g.databaseManager.heroLegendInfoReader:checkHasId(a.dbItem.composit_id)then
Logger.showFatal(string.format("不存在的神兽id %s  对应碎片id %s",a.dbItem.composit_id,a.dbItem.id))
return
end
a.composit_record=g.itemFactory:getRecord(a.dbItem.composit_id)
end
_B(_M,"isComposeHeroLegend",877) end)
_R("game/struct/item/HeroLegendItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950)
function getBookOpenNum(a)
local b=0
for c,d in ipairs(a.dbItem["activate_heroLegend"])do
local e=g.mainData.heroLegendBookData:isBookOpen(d)
if(e)then
b=b+1
end
end
return b
end end)
_R("game/struct/item/HeroSkinItem",function(...) module(...,seeall("lib.Class"),_PS)
isActivate=nil
reinforce_exp=nil
reinforce_level=nil
formationPos=nil
attrMap=nil
gift_attrMap=nil
attr_show_map=nil
start_level=nil
star_materials=nil
_B(_M,"ctor",2700)
function setDBItem(a,b)
a.dbItem=b
a.reinforce_exp=0
a.reinforce_level=0
a.progress_rank=0
a.progress_level=0
a.start_level=0
a.star_materials=0
a.starAttrList=a:_dealStarData(a.dbItem.star_attr)
a.starAllAttrList=a:_dealStarData(a.dbItem.star_attr2)
a:_calculateAttr()
end
function setActivate(a,b)a.isActivate=b end
function setData(a,b)
a.isActivate=true
a.reinforce_exp=b.cur_exp
a.reinforce_level=b.lv
a.start_level=b.start_lv
a.star_materials=b.num
if b.pos and b.pos>0 then
a:bindFormationPos(b.pos)
end
a:_calculateAttr()
end
function bindFormationPos(a,b)
if(a.formationPos~=nil)then
Logger.showFatal("skinbindFormationPos 臻品皮肤还没有解绑")
return
end
a.formationPos=b
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
return
end
a.formationPos=nil
end
_B(_M,"getHeroInfo",2839)
function getReinforceExp(a)
local b=a.reinforce_level
local c=a:getNeedExpByLevel(b)
local d=a.reinforce_exp
return b,d,c
end
function getNeedExpByLevel(a,b)
if b<a.dbItem.level_limit then
return a.dbItem.strength_item_use[b+1]
end
return 0
end
function getReinforceMax(a)return a.dbItem.level_limit end
_B(_M,"isReinforceLimit",880)
function getLevelTotalExp(a,b)local c=a.dbItem.strength_item_use[b]return c end
_B(_M,"getReinforceAdd",5576,"setReinforceLevel",3526)
function getNextProgressGift(a)
for b,c in ipairs(a:getAllGiftData())do
if c.level>a.reinforce_level then
return c.giftId,c.level
end
end
end
function getAllGiftData(a)
local b={}
for c,d in ipairs(a.dbItem.strength_gift)do
table.insert(b,{type=1,giftId=d[2],level=d[1]})
end
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end)
return b
end
function _calculateAttr(a)
a.attrMap={}
a.gift_attrMap={}
a.attrMapShow={}
local b=a.dbItem
local c=a.reinforce_level
for d,e in ipairs(b.base_attr)do
local f,h=e[1],e[2]
a.attrMap[f]=a.attrMap[f]or 0
a.attrMap[f]=a.attrMap[f]+h
end
for i,j in ipairs(b.grow_attr)do
local k,l=j[1],j[2]
a.attrMap[k]=a.attrMap[k]or 0
a.attrMap[k]=a.attrMap[k]+l*c
end
if a.start_level>0 then
for m,n in ipairs(a.starAttrList[a.start_level]or{})do
local o,p=n[1],n[2]
a.attrMap[o]=a.attrMap[o]or 0
a.attrMap[o]=a.attrMap[o]+p
end
end
for q,r in ipairs(b.strength_gift)do
if(c>=r[1])then
local s=g.databaseManager.herogiftReader:getRowById(r[2])
for t,u in ipairs(s.attri_ids)do
local v=u[1]
local w=u[2]
a.attrMap[v]=a.attrMap[v]or 0
a.attrMap[v]=a.attrMap[v]+w
end
if(s.add_all_attri_type and s.add_all_attri)then
local x={}
for y,z in ipairs(s.add_all_attri)do
x[z[1]]=z[2]
end
local A={["type"]=s.add_all_attri_type,["attrs"]=x}
table.insert(a.gift_attrMap,A)
end
end
end
a.attrMapShow=g.attrUtil:getAttrList(a.attrMap)
table.sort(a.attrMapShow,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
end
function _calculateAttrBase(a,b,c)
local d=a.dbItem.base_attr[b]or 0
local e=a.dbItem.grow_attr[b]or 0
local f=d+c*e
return f
end
function _setCalculateFlag(a)
if a.formationPos then
local b=g.mainData.heroFormationData:getSkinInfo(a.formationPos)
b:setCalculateFlag()
g.mainData.heroFormationData:calculateSkinAttrGiftAddAll()
end
end
_B(_M,"_calculateShowAttr",7373)
function checkReinforceRedPoint(a)
if a.isActivate then
return a:isSkinCanLevelUp()
end
end
function checkRedPoint(a)
if a.isActivate then
if a:isSkinCanLevelUp()then
return true
end
end
return false
end
function reborn(a)
a.reinforce_exp=0
a.reinforce_level=0
a.start_level=0
a:_calculateAttr()
a:_setCalculateFlag()
end
function isSkinCanLevelUp(a)
if a.formationPos==nil then
return false
end
local b,c,d=a:getReinforceExp()
if(b>=a:getReinforceMax())then
return false
end
local e=g.databaseManager.heroSkinConfigReader:getRowById(1)
local f=true
local h=d-c
local i=0
for j=1,#e.item_order do
local k=e.item_order[j][1]
local l=g.mainData.bagData:getNumByTempId(k)
i=i+e.item_order[j][2]*l
end
if h>i then
if f then
return false
else
return true
end
end
return true
end
function getNextStrengthGift(a)
for b,c in ipairs(a.dbItem.strength_gift)do
if c[1]>a.reinforce_level then
return c[2],c[1]
end
end
end
function getCurStrengthGiftByLevel(a,b)
local c=nil
for d,e in ipairs(a.dbItem.strength_gift)do
if b>=e[1]then
c=e[2]
end
end
return c
end
function getLihuiId(a)return a.dbItem.lh_id end
function getMotionId(a)return a.dbItem.motion_id end
function calOnceExpLimit(a)
local b=0
for c,d in ipairs(a.dbItem.strength_item_use)do
if c>a.reinforce_level then
b=b+d
break
end
end
return b-a.reinforce_exp
end
function calThirtyExpLimit(a)
local b=0
local c=a:getReinforceMax()
local d=a.reinforce_level
if d+50>=c then
d=c
else
d=d+50
end
for e=a.reinforce_level,d-1 do
b=b+a:getNeedExpByLevel(e)
end
return b-a.reinforce_exp
end
function calMaxExpLimit(a)
local b=0
for c,d in ipairs(a.dbItem.strength_item_use)do
if c>a.reinforce_level then
b=b+d
end
end
return b-a.reinforce_exp
end
function calStarColorAndNum(a,b)
local c=b or a.start_level
if c<5 then
return 1,c,1,c+1
end
if c==5 then
return 1,c,2,1
end
if c>5 and c<10 then
return 2,c-5,2,c-4
end
if c==10 then
return 2,c-5,3,1
end
if c>10 and c<15 then
return 3,c-10,3,c-9
end
if c==15 then
return 3,c-10,4,1
end
if c>15 and c<=20 then
return 4,c-15,4,c-14
end
return 1,1,1,1
end
function getStarLevelAndNext(a,b)
local c=b or a.start_level
local d=c
if c<a.dbItem.star_limit then
d=c+1
end
return c,d
end
function getStarAttrData(a,b)
local c={}
local d=b or a.start_level
local e,f=a:getStarLevelAndNext(d)
local g={}
local h={}
for i,j in ipairs(a.starAttrList[d]or{})do
g[j[1]]=1
local k=a:getNextStarAttrValue(j[1],f,j[2])
if e==a.dbItem.star_limit then
table.insert(c,{j[1],j[2],j[2]})
else
table.insert(c,{j[1],j[2],k})
end
end
for l,m in ipairs(a.starAttrList[f]or{})do
if g[m[1]]~=1 then
g[m[1]]=1
table.insert(c,{m[1],0,m[2]})
end
end
for n,o in ipairs(a.starAllAttrList[d]or{})do
h[o[1]]=1
local p=a:getNextStarAttrValue(o[1],f,o[2],a.starAllAttrList)
if e==a.dbItem.star_limit then
table.insert(c,{o[1],o[2],o[2],1})
else
table.insert(c,{o[1],o[2],p,1})
end
end
for q,r in ipairs(a.starAllAttrList[f]or{})do
if h[r[1]]~=1 then
g[r[1]]=1
table.insert(c,{r[1],0,r[2],1})
end
end
return c
end
function getStarAttrList(a,b)
local c={}
for d,e in ipairs(a.starAttrList[b]or{})do
table.insert(c,{e[1],e[2]})
end
for f,g in ipairs(a.starAllAttrList[b]or{})do
table.insert(c,{g[1],g[2],1})
end
return c
end
function _dealStarData(a,b)
local c={}
for d=1,a.dbItem.star_limit do
c[d]={}
end
for e,f in ipairs(b)do
if c[f[1]]then
table.insert(c[f[1]],{f[2],f[3]})
else
g.alertSuspend:showAlert(lang("translate_4492"))
end
end
return c
end
function getNextStarAttrValue(a,b,c,d,e)
local f=e or a.starAttrList
for g,h in ipairs(f[c]or{})do
if h[1]==b then
return h[2]
end
end
return d
end
function setStarLevel(a,b)
a.start_level=b or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"getStarAttrAdd",5576)
function setStarNum(a,b)a.star_materials=b end
function isSkinCanStarUp(a)
if not a.dbItem.heroSkin_dressStar_open then
return false
end
local b,c=a:getStarLevelAndNext()
if b>=a.dbItem.star_limit then
return false
end
local d=a.star_materials
local e=a.dbItem.star_expend[c]
if d>=e then
return true
end
return false
end end)
_R("game/struct/item/HunShiFragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)yanWuData=nil
_B(_M,"ctor",950,"initData",2188,"isComposeYanWu",6)
function resetDataByTid(a,b)super.resetDataByTid(a,b)end end)
_R("game/struct/item/HunyuFragmentItem",function(...) module(...,seeall("game.struct.item.HunShiFragmentItem"),_PS)_M=getfenv(1) end)
_R("game/struct/item/ItemFactory",function(...) module(...,seeall("lib.Class"),_PS)
BaseItem=_RS"item.BaseItem"
NormalItem=_RS"item.NormalItem"
DirectItem=_RS"item.DirectItem"
ArmItem=_RS"item.ArmItem"
RandGiftItem=_RS"item.RandGiftItem"
FragmentItem=_RS"item.FragmentItem"
TreasureFragmentItem=_RS"item.TreasureFragmentItem"
HeroFragment=_RS"item.HeroFragment"
TreasureItem=_RS"item.TreasureItem"
AwakeItem=_RS"item.AwakeItem"
AwakeFragmentItem=_RS"item.AwakeFragmentItem"
SpiritItem=_RS"item.SpiritItem"
PetItem=_RS"item.PetItem"
PetFragmentItem=_RS"item.PetFragmentItem"
GodItem=_RS"item.GodItem"
GodFragmentItem=_RS"item.GodFragmentItem"
YanWuItem=_RS"item.YanWuItem"
YanWuFragmentItem=_RS"item.YanWuFragmentItem"
YanWuSoulItem=_RS"item.YanWuSoulItem"
GodAnimalItem=_RS"item.GodAnimalItem"
GodAnimalFragmentItem=_RS"item.GodAnimalFragmentItem"
TopAnimalItem=_RS"item.TopAnimalItem"
TopAnimalFragmentItem=_RS"item.TopAnimalFragmentItem"
HeroLegendItem=_RS"item.HeroLegendItem"
HeroLegendFragmentItem=_RS"item.HeroLegendFragmentItem"
BrochureItem=_RS"item.BrochureItem"
BrochureFragmentItem=_RS"item.BrochureFragmentItem"
GemItem=_RS"item.GemItem"
HalidomFragmentItem=_RS"item.HalidomFragmentItem"
GodArmGemItem=_RS"item.GodArmGemItem"
PillItem=_RS"item.PillItem"
BingFuFragmentItem=_RS"item.BingFuFragmentItem"
BingShuFragmentItem=_RS"item.BingShuFragmentItem"
JobSkillFragmentItem=_RS"item.JobSkillFragmentItem"
SoulSkillItem=_RS"item.SoulSkillItem"
StatueFragmentItem=_RS"item.StatueFragmentItem"
CounsellorItem=_RS"item.CounsellorItem"
CounsellorFragmentItem=_RS"item.CounsellorFragmentItem"
CounsellorArmItem=_RS"item.CounsellorArmItem"
CounsellorArmFragmentItem=_RS"item.CounsellorArmFragmentItem"
SoulStoneItem=_RS"item.SoulStoneItem"
HunShiFragmentItem=_RS"item.HunShiFragmentItem"
SoulJadeItem=_RS"item.SoulJadeItem"
HunyuFragmentItem=_RS"item.HunyuFragmentItem"
GreatSealFragmentItem=_RS"item.GreatSealFragmentItem"
typeMap=nil
readerMap=nil
classMap=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.typeMap={}end
function getRecord(a,b)
b=tonumber(b)
if not b then return nil end
local c=a:getItemTypeByTid(b)
if not c then return nil end
local d=a:getReadMap()[c]
if d and a:hasTemplateId(d,b)then
return d:getRowById(b)
end
local ok,tmCtx=pcall(require,"core.TMContext")
if ok and type(tmCtx)=="table"and type(tmCtx.getMain)=="function"then
local mf=tmCtx.getMain("itemFactory")
if mf and mf~=a then
local mc=mf:getItemTypeByTid(b)
local md=mc and mf:getReadMap()[mc]or nil
if md and mf:hasTemplateId(md,b)then
return md:getRowById(b)
end
end
end
if not d then return nil end
return d:getRowById(b)
end
function hasTemplateId(a,b,c)
if not b or c==nil then return false end
if not b._validTidSet then
local d={}
local e=b:getAllIds()
if type(e)=="table"then
for f=1,#e do
local g=e[f]
d[tostring(g)]=true
local h=tonumber(g)
if h then d[h]=true end
end
end
b._validTidSet=d
end
return(b._validTidSet[c]or b._validTidSet[tostring(c)]or b._validTidSet[tonumber(c)or-1])and true or false
end
function creatItem(a,b,c)
if type(b)~="table"then return nil end
local d=tonumber(b["item_template_id"])
if not d then return nil end
local e=a:getItemTypeByTid(d)
if not e then return nil end
local f=a:getReadMap()[e]
if not f or not a:hasTemplateId(f,d)then
return nil
end
local g=f:getRowById(d)
if not g then return nil end
local h=a:getClassMap()[e]
if not h then return nil end
local i=h:new()
i:initData(c,b,g)
return i
end
function getReadMap(a)
if(a.readerMap==nil)then
local b=a:_getDatabaseManager()
a.readerMap={}
a.readerMap[g.itemConsts.ITEM_TYPE_NORMAL]=b.normalInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_DIRECT]=b.directInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_RANDGIFT]=b.randgiftInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_HEROFRAGMENT]=b.heroFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_ARM]=b.armInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT]=b.treasureFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_FRAGMENT]=b.fragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_TREASURE]=b.treasureInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_AWAKE]=b.awakeInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT]=b.awakeFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_SPIRIT]=b.spiritInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_YANWU]=b.yanWuInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT]=b.yanWuFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_YANWU_SOUL]=b.yanWuSoulReader
a.readerMap[g.itemConsts.ITEM_TYPE_PET]=b.petInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_PET_FRAGMENT]=b.petFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GOD]=b.godInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GOD_FRAGMENT]=b.godFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GOD_ANIMAL]=b.godAnimalInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT]=b.godAnimalFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_HERO_LEGEND]=b.heroLegendInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT]=b.heroLegendFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_BROCHURE]=b.brochureInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT]=b.brochureFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GEM]=b.gemInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT]=b.halidomInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GODARM_GEM]=b.itemGodarmGemReader
a.readerMap[g.itemConsts.ITEM_TYPE_PILL]=b.itemPillReader
a.readerMap[g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT]=b.bingFuFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_SOUL_SKILL]=b.soulSkillInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_VIRTUAL]=b.itemVirtualReader
a.readerMap[g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT]=b.statueFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_BINGSHU_FRAGMENT]=b.bingShuFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT]=b.jobSkillFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT]=b.counsellorFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_COUNSELLOR]=b.counsellorInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM]=b.counsellorArmInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT]=b.counsellorArmFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_SOUL_STONE]=b.hunshiInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT]=b.hunshiFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_SOUL_JADE]=b.hunyuInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT]=b.hunyuFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_PLOY_FRAGMENT]=b.ployFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_TOP_ANIMAL]=b.topAnimalInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT]=b.topAnimalFragmentInfoReader
a.readerMap[g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT]=b.greatSealFragmentInfoReader
a:_applyModeReaderMapOverrides(a.readerMap,b)
end
return a.readerMap
end
function getTopLimitByTempId(a,b)
local c=a:getItemTypeByTid(b)
local d=a:getReadMap()[c]
local e=d:getRowById(b)
return e.top_limit
end
function getClassMap(a)
if(a.classMap==nil)then
a.classMap={}
a.classMap[g.itemConsts.ITEM_TYPE_NORMAL]=a.NormalItem
a.classMap[g.itemConsts.ITEM_TYPE_DIRECT]=a.DirectItem
a.classMap[g.itemConsts.ITEM_TYPE_RANDGIFT]=a.RandGiftItem
a.classMap[g.itemConsts.ITEM_TYPE_HEROFRAGMENT]=a.HeroFragment
a.classMap[g.itemConsts.ITEM_TYPE_ARM]=a.ArmItem
a.classMap[g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT]=a.TreasureFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_FRAGMENT]=a.FragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_TREASURE]=a.TreasureItem
a.classMap[g.itemConsts.ITEM_TYPE_AWAKE]=a.AwakeItem
a.classMap[g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT]=a.AwakeFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_SPIRIT]=a.SpiritItem
a.classMap[g.itemConsts.ITEM_TYPE_YANWU]=a.YanWuItem
a.classMap[g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT]=a.YanWuFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_YANWU_SOUL]=a.YanWuSoulItem
a.classMap[g.itemConsts.ITEM_TYPE_PET]=a.PetItem
a.classMap[g.itemConsts.ITEM_TYPE_PET_FRAGMENT]=a.PetFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_GOD]=a.GodItem
a.classMap[g.itemConsts.ITEM_TYPE_GOD_FRAGMENT]=a.GodFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_GOD_ANIMAL]=a.GodAnimalItem
a.classMap[g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT]=a.GodAnimalFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_HERO_LEGEND]=a.HeroLegendItem
a.classMap[g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT]=a.HeroLegendFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_BROCHURE]=a.BrochureItem
a.classMap[g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT]=a.BrochureFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_GEM]=a.GemItem
a.classMap[g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT]=a.HalidomFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT]=a.BingFuFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_GODARM_GEM]=a.GodArmGemItem
a.classMap[g.itemConsts.ITEM_TYPE_PILL]=a.PillItem
a.classMap[g.itemConsts.ITEM_TYPE_SOUL_SKILL]=a.SoulSkillItem
a.classMap[g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT]=a.StatueFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_BINGSHU_FRAGMENT]=a.BingShuFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_COUNSELLOR]=a.CounsellorItem
a.classMap[g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT]=a.CounsellorFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM]=a.CounsellorArmItem
a.classMap[g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT]=a.CounsellorArmFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_SOUL_STONE]=a.SoulStoneItem
a.classMap[g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT]=a.HunShiFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_SOUL_JADE]=a.SoulJadeItem
a.classMap[g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT]=a.HunyuFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT]=a.JobSkillFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_PLOY_FRAGMENT]=a.BaseItem
a.classMap[g.itemConsts.ITEM_TYPE_TOP_ANIMAL]=a.TopAnimalItem
a.classMap[g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT]=a.TopAnimalFragmentItem
a.classMap[g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT]=a.GreatSealFragmentItem
a:_applyModeClassMapOverrides(a.classMap)
end
return a.classMap
end
function getItemTypeByTid(a,b)
b=tonumber(b)
if b==nil then
return nil
end
local c=nil
c=a.typeMap[b]
if c then return c end
if b>10000 and b<=20000 then
c=g.itemConsts.ITEM_TYPE_NORMAL
elseif b>20000 and b<=30000 then
c=g.itemConsts.ITEM_TYPE_DIRECT
elseif b>30000 and b<=40000 then
c=g.itemConsts.ITEM_TYPE_RANDGIFT
elseif b>50000 and b<=60000 then
c=g.itemConsts.ITEM_TYPE_HEROFRAGMENT
elseif b>100000 and b<=180000 then
c=g.itemConsts.ITEM_TYPE_ARM
elseif b>180000 and b<=200000 then
c=g.itemConsts.ITEM_TYPE_TREASURE
elseif b>200000 and b<=300000 then
c=g.itemConsts.ITEM_TYPE_SPIRIT
elseif b>300000 and b<=400000 then
c=g.itemConsts.ITEM_TYPE_AWAKE
elseif b>400000 and b<=500000 then
c=g.itemConsts.ITEM_TYPE_PET
elseif b>500000 and b<=600000 then
c=g.itemConsts.ITEM_TYPE_GOD
elseif b>600000 and b<=700000 then
c=g.itemConsts.ITEM_TYPE_GOD_ANIMAL
elseif b>700000 and b<=800000 then
c=g.itemConsts.ITEM_TYPE_HERO_LEGEND
elseif b>800000 and b<=900000 then
c=g.itemConsts.ITEM_TYPE_BROCHURE
elseif b>900000 and b<=1000000 then
c=g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT
elseif b>1000000 and b<=1100000 then
c=g.itemConsts.ITEM_TYPE_GEM
elseif b>1100000 and b<=1200000 then
c=g.itemConsts.ITEM_TYPE_GODARM_GEM
elseif b>1200000 and b<=1300000 then
c=g.itemConsts.ITEM_TYPE_PILL
elseif b>1300000 and b<=1400000 then
c=g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT
elseif b>1400000 and b<1500001 then
c=g.itemConsts.ITEM_TYPE_SOUL_SKILL
elseif b>1500000 and b<=1600000 then
c=g.itemConsts.ITEM_TYPE_VIRTUAL
elseif b>1600000 and b<=1700000 then
c=g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT
elseif b>1700000 and b<=1800000 then
c=g.itemConsts.ITEM_TYPE_BINGSHU_FRAGMENT
elseif b>1800000 and b<=1850000 then
c=g.itemConsts.ITEM_TYPE_JOB_SKILL
elseif b>1850000 and b<=1900000 then
c=g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT
elseif b>3100000 and b<=3200000 then
c=g.itemConsts.ITEM_TYPE_FRAGMENT
elseif b>3300000 and b<=3400000 then
c=g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
elseif b>3400000 and b<=3500000 then
c=g.itemConsts.ITEM_TYPE_PET_FRAGMENT
elseif b>3500000 and b<=3600000 then
c=g.itemConsts.ITEM_TYPE_GOD_FRAGMENT
elseif b>3600000 and b<=3700000 then
c=g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
elseif b>3700000 and b<=3800000 then
c=g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT
elseif b>3800000 and b<=3900000 then
c=g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT
elseif b>3900000 and b<=4000000 then
c=g.itemConsts.ITEM_TYPE_YANWU
elseif b>4000000 and b<=4100000 then
c=g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT
elseif b>4100000 and b<=4200000 then
c=g.itemConsts.ITEM_TYPE_YANWU_SOUL
elseif b>4200000 and b<=4300000 then
c=g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT
elseif b>4300000 and b<=4400000 then
c=g.itemConsts.ITEM_TYPE_COUNSELLOR
elseif b>4400000 and b<=4500000 then
c=g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM
elseif b>4500000 and b<=4600000 then
c=g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT
elseif b>4600000 and b<=4700000 then
c=g.itemConsts.ITEM_TYPE_SOUL_STONE
elseif b>4700000 and b<=4800000 then
c=g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT
elseif b>4800000 and b<=4900000 then
c=g.itemConsts.ITEM_TYPE_SOUL_JADE
elseif b>4900000 and b<=5000000 then
c=g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT
elseif b>5000000 and b<=5200000 then
c=g.itemConsts.ITEM_TYPE_PET
elseif a:_getModeItemTypeByTid(b)~=nil then
c=a:_getModeItemTypeByTid(b)
elseif b>5300000 and b<=5400000 then
c=g.itemConsts.ITEM_TYPE_PLOY_FRAGMENT
elseif a:_supportsTopAnimalTid()and b>5400000 and b<=5500000 then
c=g.itemConsts.ITEM_TYPE_TOP_ANIMAL
elseif a:_supportsTopAnimalTid()and b>5500000 and b<=5600000 then
c=g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT
elseif b>5600000 and b<=5700000 then
c=g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT
elseif b>400000000 and b<=500000000 then
c=g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT
else
return nil
end
a.typeMap[b]=c
return c
end
function _getDatabaseManager(a)
local ok,tmCtx=pcall(require,"core.TMContext")
if ok and type(tmCtx)=="table"and type(tmCtx.getMain)=="function"then
local m=tmCtx.getMain("databaseManager")
if m~=nil then return m end
end
return g.databaseManager
end
_B(_M,"_applyModeReaderMapOverrides",103,"_applyModeClassMapOverrides",36)
function _getModeItemTypeByTid(a,b)return nil end
_B(_M,"_supportsTopAnimalTid",8) end)
_A("game/struct/item/JobSkillFragmentItem","game/struct/item/BingShuFragmentItem")
_R("game/struct/item/NormalItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
isAbleProvide=nil
provideExp=nil
provideCost=nil
type=nil
function initData(a,b,c,d)super.initData(a,b,c,d)a:_init()end
function _init(a)
a.isAbleProvide=a.dbItem["is_able_provide"]
a.provideExp=a.dbItem["enhance_provide_exp"]
a.provideCost=a.dbItem["enhance_provide_cost_copper"]
a.type=a.dbItem["type"]
end
function isComposeItem(a)
if a.dbItem.type==g.itemConsts.NORMAL_FRAGMENT then
return a.num>=a.dbItem.composite_number
end
return false
end end)
_R("game/struct/item/PetFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="petData"
_checkReaderName="petInfoReader"
_missingEntityLabel="宠物"
isComposePet=isComposeArm end)
_R("game/struct/item/PetItem",function()return function(...) module(...,seeall("game.struct.item.ArmItem"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
ArmUtil=_RM"arm.ArmUtil"
AttrUtil=g.attrUtil
reinforce_level=nil
reinforce_exp=nil
reinforce_cost=nil
progress_level=nil
progress_exp=nil
break_level=nil
attrMap=nil
gift_attrMap=nil
all_attrMap=nil
ATTR_PARSE={}
ATTR_PARSE[9]=1
ATTR_PARSE[4]=2
ATTR_PARSE[5]=3
ATTR_PARSE[1]=4
function initBaseData(a,b)
super.initBaseData(a,b)
if b then
a.break_level=0
else
a.break_level=a.text["break_level"]or 0
end
end
function _init(a)
super._init(a)
a.all_attrMap={}
a:initUnlockSkillMap()
a:initBreakUnlockMap()
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level,a.progress_level,a.break_level)}
table.insert(a.attrMap,e)
end
a:_calculateSkills()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
a:_caculateGildGoldAttrMap()
end
function initGiftMap(a)
super.initGiftMap(a)
if(a.route and a.route>0 and a["dbItem"]["purpleGold_gift"..a.route])then
for b,c in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local d,e=c[1],c[2]
a.giftMap_purpleGold[d]=e
end
end
end
_TierMixin.defSetGifts(_M,"ColorGold","colorGold","petColorGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"ColorGold","colorGold","isPurpleGoldMax","colorgift","petColorGoldGiftReader")
function _calculateAttrBase(a,b,c,d,e)
local f=a.dbItem["attrBaseMap"][b]or 0
local g
if a.dbItem["quality"]==5 and e~=0 then
g=a.dbItem["break_grow_add"][e][ATTR_PARSE[b]]or 0
else
g=a.dbItem["attrGrowMap"][b]or 0
end
local h=a.dbItem["attrProgressAddMap"][b]or 0
local i=(f+(c-1)*g+(d-1)*h)
if a.dbItem["quality"]>=6 and e~=0 then
i=i+e*a.dbItem["attrBreakMap"][b]
end
return i
end
function _calculateSkills(a)
a:_clearAttrMap(a.gift_attrMap)
a.all_attrMap={}
a.skills={}
for b,c in ipairs(a.dbItem["skills"])do
a.skills[c]=a:_calculateSkillLevel(c,a.progress_level)
end
for d,e in ipairs(a.dbItem["break_skills"])do
a.skills[e]=a:_calculateSkillLevel(e,a.break_level)
end
if a.dbItem["quality"]>=7 then
a:_calculateSkillLevel(a.dbItem["gold_skill"],a.break_level)
end
a:_calculateGoldGiftAttr()
if a.dbItem["quality"]>=8 then
a:_calculateSkillLevel(a.dbItem["darkGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=9 then
a:_calculateSkillLevel(a.dbItem["purpleGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=10 then
a:_calculateSkillLevel(a.dbItem["colorGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=11 then
a:_calculateSkillLevel(a.dbItem["trayGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=12 then
a:_calculateSkillLevel(a.dbItem["gildGold_skill"],a.break_level)
end
a:_calculateColorGoldGiftAttr()
a:_calculateTrayGoldGiftAttr()
a:_calculateGildGoldGiftAttr()
end
function _calculateSkillLevel(a,b,c)
local d=g.databaseManager.skillPetReader:getRowById(b)
local e=0
for f,h in ipairs(d["skill_level_up_require"])do
if(c<h[2])then
break
else
e=h[1]
end
end
if(e>0)then
for i,j in ipairs(d["attri_ids"])do
local k=j[1]
local l=j[2]
table.insert(a.gift_attrMap,{k,l})
end
AttrUtil:addAttrs(a.all_attrMap,d["all_attri_ids"])
end
return e
end
_B(_M,"getProgressMax",536)
function getReinforceMax(a)return g.mainData.userdata.reinforceMax_pet end
_B(_M,"getReinforceExp",5647)
function getLevelTotalExp(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["en_id"],b)
return c
end
function getBreakMax(a)return a.dbItem["break_level"]end
function setProgressLevel(a,b,c)
a.progress_level=b or 1
a.progress_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
function isProgressed(a)return a.progress_level>1 or a.progress_exp>0 end
function setBreakLevel(a,b)
a.break_level=b or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
function breakRed(a,b)
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
end
a:resetDataByTid(b)
a:_init()
a.break_level=0
a:_calculateAttr()
a:_setCalculateFlag()
end
function initUnlockSkillMap(a)
a.unlockSkillMap={}
for b,c in ipairs(a.dbItem["skills"])do
local d=g.databaseManager.skillPetReader:getRowById(c)
for e,f in ipairs(d["skill_level_up_require"])do
if(f[1]==1)then
a.unlockSkillMap[f[2]]=c
end
end
end
end
function getUnlockSkill(a,b)return a.unlockSkillMap[b]end
function isHaveUnlockSkill(a)
for b,c in pairs(a.unlockSkillMap)do
if(a.progress_level>=b)then
return true
end
end
return false
end
function initBreakUnlockMap(a)
a.breakUnlockSkillMap={}
for b,c in ipairs(a.dbItem["break_skills"])do
local d=g.databaseManager.skillPetReader:getRowById(c)
for e,f in ipairs(d["skill_level_up_require"])do
if(f[1]==1)then
a.breakUnlockSkillMap[f[2]]=c
end
end
end
end
function getBreakUnlockSkill(a,b)return a.breakUnlockSkillMap[b]end
function getShowBaseAttr(a)return{1,9,4,5}end
function reborn(a)
a.break_level=0
if a.dbItem.befor_id then
local b=g.databaseManager.currentConfigReader:getConfig()
local c=b["pet_upgrade_limit1"][3][1]
local d=b["pet_upgrade_limit1"][3][2]
if a.reinforce_level>c then
local e=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["en_id"],c)
a.reinforce_exp=e
end
a.reinforce_level=c
a.progress_level=d
end
a:_init()
a:_calculateAttr()
a:initSuit()
end
function _caculateGoldAttrMap(a)
a.gold_attrMap={}
a.gold_attrAllMap={}
local b={}
local c={}
for d=1,a["gold_level_attr_index"]do
local e=a["dbItem"]["gold_attr"][d]
local f=g.databaseManager.petGoldUpReader:getRowById(e)
local h=f["attr"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
end
for p,q in pairs(b)do
table.insert(a.gold_attrMap,{p,q})
end
for r,s in pairs(c)do
table.insert(a.gold_attrAllMap,{r,s})
end
end
_B(_M,"goldReborn",5928)
_TierMixin.defSetItemRankAndLevel(_M,"Gold","gold","pet_gold_number",true)
_TierMixin.defNextRankAndLevel(_M,"Gold","gold","pet_gold_number")
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","pet_purpleGold_number")
function isCanUpGold(a)
local b=g.mainData.userdata.currentConfig["pet_gold_limit"]
if g.mainData.userdata.level<b[1]then
return false
end
local c=a["dbItem"]["gold_open"]
if c and c==1 then
return true
end
return false
end
_TierMixin.defSetItemRankAndLevel(_M,"DarkGold","darkGold","pet_darkGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","pet_darkGold_number")
_TierMixin.defIsCanUp(_M,"DarkGold","NODE_147","dbItem","darkGold_open")
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_202","dbItem","colorGold_open")
function _caculateDarkGoldAttrMap(a)
a._morale=0
a.darkGold_attrMap={}
a.darkGold_attrAllMap={}
local b={}
local c={}
for d=1,a["darkGold_level_attr_index"]do
local e=d
local f=g.databaseManager.petDarkGoldUpReader:getRowById(e)
local h=f["darkGold_attrs"]or{}
for i,j in pairs(h)do
local k=b[j[1]]or 0
b[j[1]]=k+j[2]
end
local l=f["darkGold_attrs_all"]or{}
for m,n in pairs(l)do
local o=c[n[1]]or 0
c[n[1]]=o+n[2]
end
local p=f.morale
a._morale=a._morale+p
end
for q,r in pairs(b)do
table.insert(a.darkGold_attrMap,{q,r})
end
for s,t in pairs(c)do
table.insert(a.darkGold_attrAllMap,{s,t})
end
end
function _caculatePurpleGoldAttrMap(a)
a._purpleGoldMorale=0
a.purpleGold_attrMap={}
a.purpleGold_attrAllMap={}
if a.route<=0 then return end
local b={}
local c={}
local d=a["purpleGold_level_attr_index"]
for e=1,d do
local f=e
local h=g.databaseManager.petPurpleGoldUpReader:getRowById(f)
local i=h["purpleGold_atts"..a.route]or{}
for j,k in pairs(i)do
local l=b[k[1]]or 0
b[k[1]]=l+k[2]
end
local m=h["purpleGold_all_atts"..a.route]or{}
for n,o in pairs(m)do
local p=c[o[1]]or 0
c[o[1]]=p+o[2]
end
local q=h.purpleGold_morale
a._purpleGoldMorale=a._purpleGoldMorale+q
end
for r,s in pairs(b)do
table.insert(a.purpleGold_attrMap,{r,s})
end
for t,u in pairs(c)do
table.insert(a.purpleGold_attrAllMap,{t,u})
end
end
_TierMixin.defCalcHighGoldAttrMap(_M,"ColorGold","colorGold","petColorGoldUpReader",true)
_B(_M,"isUpPurpleGold",2145)
_TierMixin.defMaxMorale(_M,"getMaxMorale","darkGold_open",false,"pet_darkGold_number","petDarkGoldUpReader","morale")
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","purpleGold_open",false,"pet_purpleGold_number","petPurpleGoldUpReader","purpleGold_morale")
_B(_M,"darkGoldReborn",5927)
_TierMixin.defIsCanUp(_M,"PurpleGold","NODE_177","dbItem","purpleGold_open")
function getNextPurpleGoldGift(a)
local b={}
if(a["dbItem"]["purpleGold_gift"..a.route])then
for c,d in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local e,f=d[1],d[2]
b[e]=f
end
end
for g,h in ipairsByKey(b)do
if(g>a.purpleGold_rank)then
return h,g
end
end
end
_TierMixin.defSetItemRankAndLevel(_M,"ColorGold","colorGold","pet_colorGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"ColorGold","colorGold","pet_colorGold_number")
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_228","dbItem","trayGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"TrayGold","trayGold","pet_trayGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","pet_trayGold_number")
_TierMixin.defUpdateItemGiftMap(_M,"TrayGold","trayGold","isColorGoldMax","trayGoldgift","petTrayGoldGiftReader")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","petTrayGoldGiftReader")
_TierMixin.defCalcHighGoldAttrMap(_M,"TrayGold","trayGold","petTrayGoldUpReader",true)
_B(_M,"gildGoldLevelUp",7477)
_TierMixin.defIsCanUp(_M,"GildGold","NODE_252","dbItem","gildGold_open")
_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","pet_gildGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"GildGold","gildGold","pet_gildGold_number",true)
_TierMixin.defSetGifts(_M,"GildGold","gildGold","petGildGoldGiftReader")
_TierMixin.defCalcHighGoldAttrMap(_M,"GildGold","gildGold","petGildGoldUpReader",true)
_TierMixin.defUpdateItemGiftMap(_M,"GildGold","gildGold","isTrayGoldMax","gildGoldgift","petGildGoldGiftReader")
_TierMixin.defIsUp(_M,"GildGold","gildGold",true) end end,true)
_R("game/struct/item/PillItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950,"initData",2188) end)
_R("game/struct/item/RandGiftItem",function(...) module(...,seeall("game.struct.item.DirectItem"),_PS)_M=getfenv(1) end)
_R("game/struct/item/SoulJadeItem",function(...) module(...,seeall("game.struct.item.BaseSoulGemItem"),_PS)
_M=getfenv(1)
_powerField="soul_jade_qi"
_infoReaderName="hunyuInfoReader"
_xilianReaderName="hunyuXilianInfoReader"
_ningReaderName=nil
_accumulateSingleAttr=true
_formationGetterName="getSoulJadeInfo"
_formationCalcAllName="calculateSoulJadeAttrAddAll" end)
_R("game/struct/item/SoulSkillItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
progress_level=nil
awake_level=nil
reinforce_level=nil
reinforce_exp=nil
reinforce_cost=nil
attrMap=nil
progressAttrMap=nil
attrSpecial=nil
formationPos=nil
type=nil
_B(_M,"initData",4139)
function initBaseData(a)
a.reinforce_level=a.text["reinforce_level"]or 1
a.reinforce_exp=a.text["reinforce_exp"]or 0
a.reinforce_cost=a.text["reinforce_cost"]or 0
a.progress_level=a.text["star_level"]or 0
a.awake_level=a.text["progress_level"]or 0
end
_B(_M,"getDecomposeId",2)
function _init(a)
a.type=a.dbItem["field"]
a.attrMap={}
a.progressAttrMap={}
end
function initSuit(a)
local b=a["dbItem"]["suit_id"]
if(b)then
a.suit_record=g.databaseManager.soulSkillSuitReader:getRowById(b)
end
end
_B(_M,"ctor",950)
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level),a:_calculateAttrBase(d,a.reinforce_level+1)}
if a:isReinforceLimit()then e[3]=nil end
table.insert(a.attrMap,e)
end
a.progressAttrMap={}
local f=clone(a.dbItem["attrStarBaseMap"][a.progress_level])
for h,i in pairs(a.dbItem["attrStarGrowMap"][a.progress_level])do
f[h]=(f[h]or 0)+i*(a.reinforce_level-1)
end
for j,k in pairs(f)do
table.insert(a.progressAttrMap,{j,k})
end
a.attrSpecial={}
for l,m in pairs(a.dbItem.star_attrs or{})do
if m[1]<=a.progress_level then
local n=g.databaseManager.soulSkillStarReader:getRowById(m[2])
if n.star_attrs and next(n.star_attrs)then
for o,p in ipairs(n.star_attrs)do
a.attrSpecial[n.star_attrs[o][1]]=(a.attrSpecial[n.star_attrs[o][1]]or 0)+n.star_attrs[o][2]
end
end
end
end
a.awakeAttrMap={}
a.awakeAttrPercentMap={}
local q=clone(a.dbItem["attrAwakeBaseMap"][a.awake_level])
local r=clone(a.dbItem["attrAwakePercentMap"][a.awake_level])
for s,t in pairs(q)do
table.insert(a.awakeAttrMap,{s,t})
end
for u,v in pairs(r)do
table.insert(a.awakeAttrPercentMap,{u,v})
end
end
function getStarAttrVeryStar(a,b)
local c={}
local d=clone(a.dbItem["attrStarBaseMapPerStar"][b])
for e,f in pairs(a.dbItem["attrStarGrowMapPerStar"][b])do
d[f[1]]=(d[f[1]]or 0)+f[2]*(a.reinforce_level-1)
end
for g,h in pairs(d)do
table.insert(c,{g,h})
end
return c[1]
end
_B(_M,"_calculateAttrBase",5186,"_clearAttrMap",2687)
function bindFormationPos(a,b)
if(a.formationPos~=nil)then
Logger.showFatal("bindFormationPos 魂技能还没有解绑")
return
end
a.formationPos=b
local c=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
if c and c.heroAttrInfo then
c.heroAttrInfo:setCalculateFlag()
end
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
Logger.showFatal("unFormationPos 战魂还没有绑定")
return
end
local b=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
if b and b.heroAttrInfo then
b.heroAttrInfo:setCalculateFlag()
end
a.formationPos=nil
end
function getHeroInfo(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getHeroInfo(a.formationPos)
end
return nil
end
function getHeroInfo(a)
if(a.formationPos)then
return g.mainData.heroFormationData:getHeroInfo(a.formationPos)
end
return nil
end
_B(_M,"getReinforceMax",257,"getReinforceExp",5648)
function setReinforceLevel(a,b,c)
a.reinforce_level=b or 1
a.reinforce_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
function reborn(a)
a.reinforce_level=1
a.reinforce_exp=0
a.progress_level=0
a.awake_level=0
a:_calculateAttr()
end
_B(_M,"rebornRedSpirit",4866,"rebornGoldSpirit",5207)
function _setCalculateFlag(a)
if(a.formationPos)then
local b=a:getSoulSkillInfo()
b:setCalculateFlag()
end
end
function getSoulSkillInfo(a)
if a.formationPos then
return g.mainData.heroFormationData:getSoulSkillInfo(a.formationPos)
end
end
_B(_M,"isReinforced",1220,"getLevelTotalReinforceExp",3630,"isReinforceLimit",880)
function setProgressLevel(a,b)
a.progress_level=b or 0
a:_calculateAttr()
a:_setCalculateFlag()
local c=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
if c and c.heroAttrInfo then
c.heroAttrInfo:setCalculateFlag()
end
end
function setAwakeLevel(a,b)
a.awake_level=b or 0
a:_calculateAttr()
a:_setCalculateFlag()
local c=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
if c and c.heroAttrInfo then
c.heroAttrInfo:setCalculateFlag()
end
end
function getProgressMax(a)return a["dbItem"]["star_limit"]or 0 end
function getAwakeMax(a)return a["dbItem"]["awake_limit"]or 0 end
function isCanProgressUp(a,b)
local c={}
for d,e in ipairs(g.mainData.userdata.currentConfig["soul_skill_star_limit"])do
c[e[1]]=e[2]
end
if a:getProgressMax()<=a.progress_level then
if b then
g.alertSuspend:showAlert(lang("translate_2594"))
end
return false
end
if c[a.progress_level+1]and c[a.progress_level+1]>a.reinforce_level then
if b then
g.alertSuspend:showAlert(lang("translate_2595"))
end
return false
end
return true
end
function isCanAwakeUp(a,b)
if a:getAwakeMax()<=a.awake_level then
if b then
g.alertSuspend:showAlert(lang("translate_2623"))
end
return false
end
if a.awake_level>=a.progress_level then
if b then
g.alertSuspend:showAlert(lang("translate_2624"))
end
return false
end
return true
end
function isCanReborn(a)
if a.progress_level~=0 or a.reinforce_level~=1 or a.awake_level>0 then
return true
end
return false
end end)
_R("game/struct/item/SoulStoneItem",function(...) module(...,seeall("game.struct.item.BaseSoulGemItem"),_PS)
_M=getfenv(1)
_powerField="soul_stone_power"
_infoReaderName="hunshiInfoReader"
_xilianReaderName="hunshiXilianInfoReader"
_ningReaderName="hunshiNingReader"
_accumulateSingleAttr=false
_formationGetterName="getSoulStoneInfo"
_formationCalcAllName="calculateSoulStoneAttrAddAll" end)
