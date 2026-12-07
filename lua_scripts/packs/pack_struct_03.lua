local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/struct/item/SpiritItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
reinforce_level=nil
reinforce_exp=nil
reinforce_cost=nil
attrMap=nil
progressAttrMap=nil
formationPos=nil
spiritPos=nil
type=nil
affix_type=nil
progress_level=nil
total_exp=nil
gold_rank=nil
darkGold_rank=nil
purpleGold_rank=nil
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
a:_init()
a.reinforce_level=a.text["reinforce_level"]or 1
a.reinforce_exp=a.text["reinforce_exp"]or 0
a.progress_level=a.text["progress_level"]or 0
a.total_exp=a.text["total_exp"]or 0
a.gold_rank=a.text["gold_rank"]or 0
a.darkGold_rank=a.text["dark_gold_rank"]or 0
if a:_tmHasPurpleGold()then
a.purpleGold_rank=a.text["purple_gold_rank"]or 0
end
a._histroyExpInfo={}
a:_saveHistroyExpInfo()
a:_calculateAttr()
end
function _init(a)
a.type=a.dbItem["type"]
a.affix_type=a.dbItem["affix_type"]
a.attrMap={}
a.progressAttrMap={}
a.progressAttrMap_per_show={}
a.progressAttrMap_per={}
a.goldAttrMap={}
a.goldAttrPerMap={}
a.darkGoldAttrMap={}
a.darkGoldAttrPerMap={}
if a:_tmHasPurpleGold()then
a.purpleGoldAttrMap={}
a.purpleGoldAttrPerMap={}
end
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
a:_clearAttrMap(a.progressAttrMap)
a:_clearAttrMap(a.progressAttrMap_per_show)
a:_clearAttrMap(a.goldAttrMap)
a:_clearAttrMap(a.goldAttrPerMap)
a:_clearAttrMap(a.darkGoldAttrMap)
a:_clearAttrMap(a.darkGoldAttrPerMap)
if a:_tmHasPurpleGold()then
a:_clearAttrMap(a.purpleGoldAttrMap)
a:_clearAttrMap(a.purpleGoldAttrPerMap)
end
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
local function k(b)
local c={}
for d=1,b do
local e=a.dbItem["progress_per_add"][d]
if e then
local f=e[1]
local g=e[2]
c[f]=c[f]or 0
c[f]=c[f]+g
end
local h=a.dbItem["progress_per_add1"][d]
if h then
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
return c
end
a.progressAttrMap_per=k(a.progress_level)
local l=k(a.progress_level+1)
for m,n in pairs(a.progressAttrMap_per)do
local o={m,n,l[m]or 0}
table.insert(a.progressAttrMap_per_show,o)
end
for p,q in pairs(l)do
if not a.progressAttrMap_per[p]then
local r={p,0,q}
table.insert(a.progressAttrMap_per_show,r)
end
end
local function s(b)
local c={}
local d={}
for e=1,b do
local f=a.dbItem["gold_add"..e]
if f then
for g,h in pairs(f)do
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
f=a.dbItem["gold_per_add"..e]
if f then
for k,l in pairs(f)do
local m=l[1]
local n=l[2]
d[m]=d[m]or 0
d[m]=d[m]+n
end
end
end
return c,d
end
a.goldAttrMap,a.goldAttrPerMap=s(a.gold_rank)
local function t(b)
local c={}
local d={}
for e=1,b do
local f=a.dbItem["darkgold_add"..e]
if f then
for g,h in pairs(f)do
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
f=a.dbItem["darkgold_per_add"..e]
if f then
for k,l in pairs(f)do
local m=l[1]
local n=l[2]
d[m]=d[m]or 0
d[m]=d[m]+n
end
end
end
return c,d
end
a.darkGoldAttrMap,a.darkGoldAttrPerMap=t(a.darkGold_rank)
local function u(b)
local c={}
local d={}
for e=1,b do
local f=a.dbItem["purpleGold_add"..e]
if f then
for g,h in pairs(f)do
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
f=a.dbItem["purpleGold_per_add"..e]
if f then
for k,l in pairs(f)do
local m=l[1]
local n=l[2]
d[m]=d[m]or 0
d[m]=d[m]+n
end
end
end
return c,d
end
if a:_tmHasPurpleGold()then
a.purpleGoldAttrMap,a.purpleGoldAttrPerMap=u(a.purpleGold_rank)
end
end
function getProgressPerAdd(a,b)
if(a.progressAttrMap_per[b])then
return a.progressAttrMap_per[b]/10000
end
return 0
end
function getGoldPerAdd(a,b)
if(a.goldAttrPerMap[b])then
return a.goldAttrPerMap[b]/10000
end
return 0
end
function getDarkGoldPerAdd(a,b)
if(a.darkGoldAttrPerMap[b])then
return a.darkGoldAttrPerMap[b]/10000
end
return 0
end
function getPurpleGoldPerAdd(a,b)
if(a.purpleGoldAttrPerMap[b])then
return a.purpleGoldAttrPerMap[b]/10000
end
return 0
end
_B(_M,"_calculateAttrBase",5186,"_clearAttrMap",2687)
function bindFormationPos(a,b,c)
if(a.formationPos~=nil)then
Logger.showFatal("bindFormationPos 战魂还没有解绑")
return
end
a.formationPos=b
a.spiritPos=c
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
Logger.showFatal("unFormationPos 战魂还没有绑定")
return
end
a.formationPos=nil
a.spiritPos=nil
end
_B(_M,"getHeroInfo",2839)
function getMaterialExp(a)
local b=a.dbItem["enhance_provide_exp"]
b=b+a.reinforce_exp+a.total_exp
return b
end
function getReinforceMax(a)
return g.mainData.userdata.reinforceMax_spirit+g.mainData.spiritBookData:getBonusLvLimit()+a.dbItem["lv_limit"]
end
_B(_M,"getReinforceExp",5647)
function setReinforceLevel(a,b,c)
a:_saveHistroyExpInfo()
a.reinforce_level=b or 0
a.reinforce_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
function reborn(a)
a.reinforce_level=1
a.reinforce_exp=0
a.progress_level=0
a:_calculateAttr()
end
_B(_M,"rebornRedSpirit",4866,"rebornGoldSpirit",5207)
function rebornDarkGoldSpirit(a)
local b=a.dbItem.before_darkgold or a.dbItem.id
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a.darkGold_rank=0
a:_calculateAttr()
end
function rebornPurpleGoldSpirit(a)
local b=a.dbItem.before_purpleGold or a.dbItem.id
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a.purpleGold_rank=0
a:_calculateAttr()
end
function _setCalculateFlag(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData:getSpiritInfo(a.formationPos)
b:setCalculateFlag()
g.mainData.heroFormationData:calculateSpiritAttrGiftAddAll()
end
end
_B(_M,"isReinforced",1220,"getLevelTotalReinforceExp",3630)
function _saveHistroyExpInfo(a)
if(a["dbItem"]["en_id"])then
local b=a._histroyExpInfo
b[1],b[2],b[3]=a:getReinforceExp()
end
end
_B(_M,"getHistoryExpInfo",2586,"isReinforceLimit",880,"setProgressLevel",2291,"getProgressMax",882,"isProgressed",258)
function getProgressCost(a)
if(a:isProgressLimit()or a["dbItem"]["if_progress"]~=1)then
return 0
end
local b=a["dbItem"]["progress_copper_cost"][a.progress_level+1]
return b
end
_B(_M,"getProgressAdd",5622)
function getSpiritBookPerAdd(a,b)
local c=0
if(a.formationPos)then
c=c+g.mainData.spiritBookData:getSpiritAttr(b)/10000
end
return c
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
a:_setCalculateFlag()
end
end
function changeToGold(a)
if(a.dbItem["gold_open"]==1 and a.dbItem["after_gold"])then
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_gold"],a)
end
a:resetDataByTid(a.dbItem["after_gold"])
a:_init()
a:_calculateAttr()
a:_setCalculateFlag()
end
end
function changeToDarkGold(a)
if(a.dbItem["darkgold_open"]==1 and a.dbItem["after_darkgold"])then
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_darkgold"],a)
end
a:resetDataByTid(a.dbItem["after_darkgold"])
a:_init()
a:_calculateAttr()
a:_setCalculateFlag()
end
end
function changeToPurpleGold(a)
if(a.dbItem["purpleGold_open"]==1 and a.dbItem["after_purpleGold"])then
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_purpleGold"],a)
end
a:resetDataByTid(a.dbItem["after_purpleGold"])
a:_init()
a:_calculateAttr()
a:_setCalculateFlag()
end
end
_B(_M,"_tmHasPurpleGold",8) end)
_A("game/struct/item/StatueFragmentItem","game/struct/item/BingShuFragmentItem")
_R("game/struct/item/TieredProgressionMixin",function()return function(...) local TieredProgressionMixin={}
function TieredProgressionMixin.defRankGetters(a,b,c)
local d=c.."_rank"
local e=c.."_level"
local f="is_"..c.."Max"
a["get"..b.."RankAndLevel"]=function(a)
return a[d],a[e]
end
a["is"..b.."Max"]=function(a)
return a[f]
end
end
function TieredProgressionMixin.defGetRankOnly(a,b,c)
local d=c.."_rank"
local e=c.."_level"
a["get"..b.."RankAndLevel"]=function(a)
return a[d],a[e]
end
end
function TieredProgressionMixin.defIsMaxOnly(a,b,c)
local d="is_"..c.."Max"
a["is"..b.."Max"]=function(a)
return a[d]
end
end
function TieredProgressionMixin.defNextRankAndLevel(a,b,c,d)
local e=c.."_rank"
local f=c.."_level"
a["getNext"..b.."RankAndLevel"]=function(a)
local b=g.mainData and g.mainData.userdata and g.mainData.userdata.currentConfig or nil
local c=(type(b)=="table"and type(b[d])=="table")and b[d]or{999,10}
local h=a[f]+1
local i=a[e]
if h>=c[2]then
h=0
i=a[e]+1
end
return i,h
end
end
function TieredProgressionMixin.defIsUp(a,b,c,d)
local e=c.."_rank"
local f=c.."_level"
local g=c.."Route"
if d then
a["isUp"..b]=function(a)
return a[f]>0 or a[e]>0 or a[g]>0
end
else
a["isUp"..b]=function(a)
return a[f]>0 or a[e]>0
end
end
end
function TieredProgressionMixin.defIsAddGift(a,b,c)
local d=c.."Gifts"
a["isAdd"..b.."Gift"]=function(a)
for b,c in pairs(a[d])do
if c>0 then
return true
end
end
return false
end
end
local _TIER_MIN_QUALITY={Gold=6,DarkGold=7,PurpleGold=8,ColorGold=9,TrayGold=10,GildGold=11,IronGold=12}
function TieredProgressionMixin.defIsCanUp(a,b,c,d,e)
local minQ=_TIER_MIN_QUALITY[b]or 6
a["isCanUp"..b]=function(a)
local osd=(TMContext and TMContext.isActive and TMContext.isActive()and g.mainData_TM and g.mainData_TM.openSwitchData)or(g.mainData and g.mainData.openSwitchData)
local osc=(TMContext and TMContext.isActive and TMContext.isActive()and g.openSwitchConst_TM)or g.openSwitchConst
if osd and osc and osc[c]and not osd:isAlreadyOpen(osc[c])then
return false
end
local tbl=a[d]
if type(tbl)~="table"or tbl[e]~=1 then
return false
end
local q=tonumber(a.quality or(tbl and tbl.quality))or 0
if q>0 then
if q<6 then return false end
if b=="DarkGold"then
local hasGold=(tbl.gold_open==1 or tbl.if_gold==1 or tbl.hero_gold_open==1)
if hasGold and q<7 then return false end
elseif q<minQ then
return false
end
end
return true
end
end
function TieredProgressionMixin.defSetItemRankAndLevel(a,b,c,d,e)
local f=c.."_rank"
local h=c.."_level"
local i="is_"..c.."Max"
local j=c.."_level_attr_index"
a["set"..b.."RankAndLevel"]=function(a,b,c)
a[f]=b
a[h]=c
local k=g.mainData and g.mainData.userdata and g.mainData.userdata.currentConfig or nil
local l=(type(k)=="table"and type(k[d])=="table")and k[d]or{999,10}
a[i]=a[f]>=l[1]
a[j]=b*(l[2])+c
if e and a.formationPos then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
end
end
function TieredProgressionMixin.defSetHeroRankAndLevel(a,b,c,d)
local e=c.."_rank"
local f=c.."_level"
local h="is_"..c.."Max"
local i=c.."_level_index"
local j=c.."_level_attr_index"
a["set"..b.."RankAndLevel"]=function(a,b,c)
a[e]=b
a[f]=c
local k=g.mainData and g.mainData.userdata and g.mainData.userdata.currentConfig or nil
local l=(type(k)=="table"and type(k[d])=="table")and k[d]or{999,10}
a[h]=a[e]>=l[1]
a[i]=b*l[2]+c
a[j]=b*(l[2])+c
end
end
function TieredProgressionMixin.defSetGifts(a,b,c,d)
local e=c.."Gifts"
local f="_"..c.."GiftPointUsed"
a["set"..b.."Gifts"]=function(a,b)
local c=0
a[e]=toarray(b)
for h,i in pairs(a[e])do
local j=g.databaseManager[d]:getRowById(h)
for k=1,i do
c=c+j.cost[k]
end
end
a[f]=c
end
end
function TieredProgressionMixin.defUpdateItemGiftMap(a,b,c,d,e,f)
local h=c.."Route"
local i=c.."Gifts"
local j="giftMap_"..c
a["update"..b.."GiftMap"]=function(a)
local b={}
if a[d](a)and a[h]and a[h]>0 then
for c,k in ipairs(a.dbItem[e][a[h]])do
local l=a[i][k]
if l and l>0 then
local m=g.databaseManager[f]:getRowById(k)
table.insert(b,m.giftid[l])
end
end
end
a[j]=b
end
end
function TieredProgressionMixin.defItemLevelUp(a,b,c,d,e,f,h)
local i="getNext"..b.."RankAndLevel"
local j="set"..b.."RankAndLevel"
local k="is_"..c.."Max"
local l="to_"..c.."_tid"
a[c.."LevelUp"]=function(a)
local b,c=a[i](a)
a[j](a,b,c)
if a[k]then
a[l]=a.dbItem["id"]
if a.formationPos==nil then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem[d],a)
end
if f then
a:changeTid(a.dbItem[d])
h._init(a)
else
a:resetDataByTid(a.dbItem[d])
a:_init()
end
end
a:_calculateAttr()
a:_setCalculateFlag()
if e and a.formationPos then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
end
function TieredProgressionMixin.defItemReborn(a,b,c,d,e,f,h,i,j)
local k="set"..b.."RankAndLevel"
local l="is_"..c.."Max"
local m="to_"..c.."_tid"
local n=c.."Gifts"
a[c.."Reborn"]=function(a)
if a[l]then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem[d],a)
if h then
a:changeTid(a.dbItem[d])
else
a:resetDataByTid(a.dbItem[d])
end
a[m]=nil
end
a[k](a,0,0)
if e then
a[e]=0
end
if f then
a[n]={}
end
if h then
i._init(a)
else
a:_init()
end
a:_calculateAttr()
if j then
a:_setCalculateFlag()
end
end
end
function TieredProgressionMixin.defCalcHighGoldAttrMap(a,b,c,d,e)
local f="_"..c.."Morale"
local h="_"..c.."GiftPoint"
local i=c.."_attrMap"
local j=c.."_attrAllMap"
local k=c.."_level_attr_index"
local l=c.."_atts"
local m=c.."_all_atts"
local n=c.."_morale"
local o=c.."_gift_point"
a["_caculate"..b.."AttrMap"]=function(a)
if e then
a[f]=0
end
a[h]=0
a[i]={}
a[j]={}
local b={}
local c={}
for p=1,a[k]do
local q=g.databaseManager[d]:getRowById(p)
local r=q[l]or{}
for s,t in pairs(r)do
local u=b[t[1]]or 0
b[t[1]]=u+t[2]
end
local v=q[m]or{}
for w,x in pairs(v)do
local y=c[x[1]]or 0
c[x[1]]=y+x[2]
end
if e then
local z=q[n]
a[f]=a[f]+z
end
local A=q[o]
a[h]=a[h]+A
end
for B,C in pairs(b)do
table.insert(a[i],{B,C})
end
for D,E in pairs(c)do
table.insert(a[j],{D,E})
end
end
end
function TieredProgressionMixin.defCalcItemTierGiftAttr(a,b,c)
local d=c.."Route"
local e="giftMap_"..c
a["_calculate"..b.."GiftAttr"]=function(a)
if a[d]and a[d]>0 then
for b,c in ipairs(a[e])do
local f=g.databaseManager.herogiftReader:getRowById(c)
for h,i in ipairs(f["attri_ids"])do
local j=i[1]
local k=i[2]
table.insert(a.gift_attrMap,{j,k})
end
end
end
end
end
function TieredProgressionMixin.defCalcBrochureGiftAttrMap(a,b,c)
local d=c.."Route"
local e="giftMap_"..c
local f=c.."GiftAttrMap"
local h=c.."GiftAllAttrMap"
a["_calculate"..b.."GiftAttrMap"]=function(a)
a[f]={}
a[h]={}
if a[d]and a[d]>0 then
for b,c in ipairs(a[e])do
local i=g.databaseManager.herogiftReader:getRowById(c)
g.attrUtil:addAttrs(a[f],i["attri_ids"])
g.attrUtil:addAttrs(a[h],i["add_all_attri"])
end
end
end
end
function TieredProgressionMixin.defMaxMorale(a,b,c,d,e,f,h)
a[b]=function(a)
local b=0
if d then
if not a[c](a)then
return b
end
else
if a["dbItem"][c]~=1 then
return b
end
end
local i=g.mainData.userdata.currentConfig[e]
local j=i[1]*i[2]
for k=1,j do
local l=g.databaseManager[f]:getRowById(k)
b=b+l[h]
end
return b
end
end
function TieredProgressionMixin.defHeroChangeHtid(a,b)
a[b.."ChangeHtid"]=function(a,b)
g.mainData.herosData:updateHtidMap(b,1)
g.mainData.herosData:updateHtidMap(a.htid,-1)
a:_setHtid(b)
a:initAttrInfo()
a:initUnionInfo()
a:unionInfoInitState()
if a.isProtagonist then
g.mainData.userdata:setUtid(b)
end
end
end
function TieredProgressionMixin.defHeroLevelUp(a,b,c,d,e,f,h,i)
local j="getNext"..b.."RankAndLevel"
local k="set"..b.."RankAndLevel"
local l="is_"..c.."Max"
local m=c.."ChangeHtid"
a[c.."LevelUp"]=function(a)
local b,c=a[j](a)
a[k](a,b,c)
if f then
a:_markWashDirty()
end
a.heroAttrInfo:setCalculateFlag()
if a.formationPos then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData[e](g.mainData.heroFormationData)
if i then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
if h then
a.gold_status=0
end
if a[l]then
a[m](a,a["record"][d])
a:_syncJointSkillState()
end
end
end
function TieredProgressionMixin.defHeroReborn(a,b,c,d,e,f)
f=f or{}
local h="set"..b.."RankAndLevel"
local i=c.."Gifts"
local j="_"..c.."GiftPointUsed"
local k="update"..b.."GiftMap"
local l="_caculate"..b.."AttrAllMap"
a[c.."Reborn"]=function(a,b)
if f.resetGoldStatus then
a.gold_status=0
end
a[h](a,0,0)
if f.clearGifts then
a[i]={}
a[j]=0
end
if a.record[d]then
g.mainData.herosData:updateHtidMap(a.record[d],1)
g.mainData.herosData:updateHtidMap(a.htid,-1)
a:_setHtid(a.record[d])
end
if b then
a.evolve_level=b
end
a:initUnionInfo()
a:unionInfoInitState()
if f.markWash then
a:_markWashDirty()
end
if f.updateGiftMap then
a.heroAttrInfo[k](a.heroAttrInfo)
end
a.heroAttrInfo:setCalculateFlag()
if a.formationPos then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData[e](g.mainData.heroFormationData)
if f.markMorale then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
if a.isProtagonist then
g.mainData.userdata:updateFc()
g.mainData.userdata:setUtid(a.htid)
if f.notifyHeroChange then
sendNotification(g.noteConst.NOTE_USER_HERO_CHANGE)
end
if f.updateUnionMap then
g.mainData.heroFormationData:updateUnionMap()
end
end
if f.recalcAllMap then
a.heroAttrInfo[l](a.heroAttrInfo)
end
end
end
function TieredProgressionMixin.defHeroGiftGetters(a,b,c)
local d=c.."_giftMap"
local e=c.."_rank"
a["getNext"..b.."Gift"]=function(a)
return a.heroAttrInfo[d][a[e]+1],a[e]+1
end
a["get"..b.."Gift"]=function(a)
return a.heroAttrInfo[d][a[e]],a[e]
end
end
function TieredProgressionMixin.defHeroAttrTierMethods(a,b,c,d,e,f,h,i,j,k)
local l=c.."_attrs_map"
local m=c.."_attrAllMap"
local n=c.."_level_attr_index"
local o=c.."_giftMap"
local p=c.."Gifts"
local q="_"..c.."GiftPoint"
local r=c.."_gift_point"
a["_calculate"..b.."AttrsMap"]=function(a)
a[l]={}
for b=1,a.heroInfo[n]do
local c=g.databaseManager[d]:getRowById(b)
local f=c[e]or{}
for h,i in pairs(f)do
local j,k=i[1],i[2]
a[l][j]=(a[l][j]or 0)+k
end
end
end
a["_caculate"..b.."AttrAllMap"]=function(a)
a[m]={}
if k then
a.heroInfo[q]=0
end
for b=1,a.heroInfo[n]do
local c=g.databaseManager[d]:getRowById(b)
local e=c[f]or{}
for h,i in pairs(e)do
local j=a[m][i[1]]or 0
a[m][i[1]]=j+i[2]
if k then
local l=c[r]
a.heroInfo[q]=a.heroInfo[q]+(l or 0)
end
end
end
end
a["get"..b.."AttrAllMap"]=function(a)
a:_calculateAttr()
return a[m]
end
if h and i and j then
a["update"..b.."GiftMap"]=function(a)
local b={}
if a.heroInfo[j](a.heroInfo)then
for c,d in ipairs(a.heroInfo.record[h])do
local e=a.heroInfo[p][d]
if e and e>0 then
local f=g.databaseManager[i]:getRowById(d)
table.insert(b,f.giftid[e])
end
end
end
a[o]=b
end
end
end
return TieredProgressionMixin end end,true)
_R("game/struct/item/TopAnimalFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="topAnimalData"
_checkReaderName="topAnimalInfoReader"
_missingEntityLabel="玄兽"
isComposeTopAnimal=isComposeArm end)
_R("game/struct/item/TopAnimalItem",function(...) module(...,seeall("game.struct.item.BaseCompanionAnimalItem"),_PS)
_M=getfenv(1)
TopAnimalUnionInfo=_RS"topAnimal.TopAnimalUnionInfo"
_unionInfoClass=TopAnimalUnionInfo
_companionPrefix="topAnimal"
_companionLabel="玄兽"
_defaultAttrRate=1
_redRankKey="topAnimal_red_rank"
_redLevelKey="topAnimal_red_level"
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
a:initUnionInfo()
a:_calculateAttr()
a:_calculateProgressAttr()
a:_calculateUnionAttr()
end
function _calculateAttr(a)
a.attrMap={}
a.reinforce_attr={}
a.giftAttrMap={}
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level,a.star_level)}
table.insert(a.attrMap,e)
local f={d,a:_calculateAttrBase(d,a.reinforce_level,0)}
table.insert(a.reinforce_attr,f)
end
if a.giftMap_star[a.star_level]then
local h=g.databaseManager.herogiftReader:getRowById(a.giftMap_star[a.star_level])
g.attrUtil:addAttrs(a.giftAttrMap,h["attri_ids"])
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
local h=(e+(c-1)*(f))+d*g
return h
end
function _calculateProgressAttr(a)
a.progressAttrMap={}
local b=a.progress_level
a.progressAttrMap={{111,0},{109,0},{114,0},{115,0}}
a.real_progressAttrMap=g.attrUtil:getAttrMap(a.progressAttrMap)
local c=a.unlockGiftMap
local d=0
a.attrRate=1
end
function initUnlockGiftMap(a)
a.unlockGiftMap={}
local b
for c,d in ipairs(a.dbItem["gift_id"])do
a.giftMap_star[d[1]]=d[2]
end
end
function getUnlockSkill(a,b)return a.giftMap_star[b]end
_B(_M,"isProgressed",6)
function getReinforceRate(a)
local b={}
for c,d in ipairs(a.dbItem["base_ids"])do
local e=d[1]
local f=a.dbItem["attrBaseMap"][e]or 0
local g=a.dbItem["attrReinforceMap"][e]or 0
local h=0
local i={e,g+a.star_level*h}
table.insert(b,i)
end
return b
end
function initGiftMap(a)
a.giftMap_strength={}
a.giftMap_star={}
a.gift_attrMap={}
a.giftMap_colorGold={}
a.giftMap_trayGold={}
if(a["dbItem"]["topanimal_herogift"])then
for b,c in ipairs(a["dbItem"]["topanimal_herogift"])do
local d,e=c[1],c[2]
a.giftMap_star[d]=e
end
end
end
_B(_M,"_caculateDarkGoldAttrMap",2,"_caculatePurpleGoldAttrMap",2,"_caculateColorGoldAttrMap",2,"_caculateTrayGoldAttrMap",2)
function setRedRankAndLevel(a,b,c)
a.red_rank=b
a.red_level=c
a.is_redMax=true
a.red_level_attr_index=0
if a.formationBind then
a:_caculateRedAttrMap()
a:_caculateRedGiftAttrMap()
a:_setCalculateFlag()
end
end
function setGoldRankAndLevel(a,b,c)
a.gold_rank=b
a.gold_level=c
a.is_goldMax=true
a.gold_level_attr_index=0
if a.formationBind or a.protectionPos then
a:_caculateGoldAttrMap()
a:_caculateGoldGiftAttrMap()
a:_setCalculateFlag()
end
end
function setDarkGoldRankAndLevel(a,b,c)
a.darkGold_rank=b
a.darkGold_level=c
a.is_darkGoldMax=true
a.darkGold_level_attr_index=0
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
a.is_purpleGoldMax=true
a.purpleGold_level_attr_index=0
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
_B(_M,"isDarkGoldMax",8,"isPurpleGoldMax",8,"getMorale",9,"getPurpleGoldMorale",9)
function getMaxMorale(a)local b=0 return b end
function getMaxPurpleGoldMorale(a)local b=0 return b end
_B(_M,"isCanUpDarkGold",6,"isCanUpPurpleGold",6,"isCanUpColorGold",6)
function setColorGoldRankAndLevel(a,b,c)
a.colorGold_rank=b
a.colorGold_level=c
a.is_colorGoldMax=true
a.colorGold_level_attr_index=0
end
function initOriginQuality(a)a.origin_quality=a.dbItem["quality"]end
_B(_M,"isCanUpTrayGold",6,"isTrayGoldMax",8)
function setTrayGoldRankAndLevel(a,b,c)
a.trayGold_rank=b
a.trayGold_level=c
a.is_trayGoldMax=true
a.trayGold_level_attr_index=0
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
end end)
_R("game/struct/item/TreasureFragmentItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)treasureData=nil
_B(_M,"ctor",950)
function initData(a,b,c,d)
super.initData(a,b,c,d)
a.treasureData=g.itemFactory:getRecord(a.dbItem.composit_id)
end
_B(_M,"isComposeTreasure",877)
function resetDataByTid(a,b)
super.resetDataByTid(a,b)
a.treasureData=g.itemFactory:getRecord(a.dbItem.composit_id)
end end)
_R("game/struct/item/TreasureItem",function()return function(...) module(...,seeall("game.struct.item.ArmItem"),_PS)
local _TierMixin=_RS"item.TieredProgressionMixin"
function initStarLevel(a,b)a.star_level=b or 0 end
_B(_M,"setStarLevel",2293)
function isStarMax(a)return a.star_level>=#a["dbItem"]["star_cost"]end
function _calculateStarAttr(a)
a:_clearAttrMap(a.star_attrMap)
if(a.dbItem["star_add"])then
for b,c in ipairs(a.dbItem["star_add"])do
local d=c[1]
local e=c[2]
local f={d,e*a.star_level}
table.insert(a.star_attrMap,f)
end
end
end
_B(_M,"isTreasure",8)
function isExpTreasure(a)return a.dbItem["if_exp"]==1 end
_B(_M,"getReinforceExp",5647,"getLevelTotalReinforceExp",3630)
function getReinforceMax(a)
if(a["dbItem"]["quality"]>=6)then
return g.mainData.userdata.reinforceMax_treasure_red
end
return g.mainData.userdata.reinforceMax_treasure
end
function getProgressMax(a)
if(a["dbItem"]["quality"]>=6)then
return g.mainData.userdata.progressMax_treasure_red
end
return g.mainData.userdata.progressMax_treasure
end
_B(_M,"isReinforced",1220,"isProgressed",258)
function reborn(a)
if(a.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED)then
a.star_level=0
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["orange_arm_id"],a)
a:resetDataByTid(a.dbItem["orange_arm_id"])
a:_init()
a:_calculateAttr()
a:initSuit()
else
a.progress_level=0
a.progress_exp=0
a.reinforce_level=1
a.reinforce_exp=0
a.reinforce_cost=0
a:_calculateAttr()
a:initSuit()
end
end
function _calculateStarGiftAttr(a)
if(a.dbItem["star_gift"])then
for b,c in ipairs(a.dbItem["star_gift"])do
local d,e,f=c[1],c[2],c[3]
if(a.star_level>=d and a.progress_level>=e)then
local h=g.databaseManager.herogiftReader:getRowById(f)
for i,j in ipairs(h["attri_ids"])do
local k=j[1]
local l=j[2]
table.insert(a.gift_attrMap,{k,l})
end
end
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
local f=g.databaseManager.treasureGoldUpReader:getRowById(e)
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
local f=g.databaseManager.treasureDarkGoldUpReader:getRowById(e)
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
_TierMixin.defMaxMorale(_M,"getMaxMorale","darkGold_open",false,"treasure_darkGold_number","treasureDarkGoldUpReader","morale")
_TierMixin.defMaxMorale(_M,"getMaxPurpleGoldMorale","purpleGold_open",false,"treasure_darkGold_number","treasurePurpleGoldUpReader","purpleGold_morale")
function swapToAnotherTreasure(a,b)
if not b then
return
end
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a:_init()
a:_calculateAttr()
a:initSuit()
end
_B(_M,"goldReborn",5928)
_TierMixin.defSetItemRankAndLevel(_M,"Gold","gold","treasure_gold_number",true)
_TierMixin.defSetItemRankAndLevel(_M,"DarkGold","darkGold","treasure_darkGold_number",true)
_TierMixin.defSetItemRankAndLevel(_M,"PurpleGold","purpleGold","treasure_purpleGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"Gold","gold","treasure_gold_number")
_TierMixin.defNextRankAndLevel(_M,"DarkGold","darkGold","treasure_darkGold_number")
_TierMixin.defNextRankAndLevel(_M,"PurpleGold","purpleGold","treasure_purpleGold_number")
function isCanUpGold(a)
local b=g.mainData.userdata.currentConfig["treasure_gold_limit"]
if g.mainData.userdata.level<b[1]then
return false
end
local c=a["dbItem"]["gold_open"]
if c and c==1 then
return true
end
return false
end
_TierMixin.defIsCanUp(_M,"DarkGold","NODE_143","dbItem","darkGold_open")
_TierMixin.defIsCanUp(_M,"PurpleGold","NODE_170","dbItem","purpleGold_open")
function bindFormationPos(a,b)
super.bindFormationPos(a,b)
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
end
function unbindFormationPos(a)
super.unbindFormationPos(a)
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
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
a:_caculateRuneAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
a:_caculateGildGoldAttrMap()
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
local f=g.databaseManager.treasurePurpleGoldUpReader:getRowById(e)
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
_TierMixin.defCalcHighGoldAttrMap(_M,"ColorGold","colorGold","treasureColorGoldUpReader",true)
_TierMixin.defCalcHighGoldAttrMap(_M,"TrayGold","trayGold","treasureTrayGoldUpReader",true)
function isUpPurpleGold(a)return a.route>0 or a.purpleGold_level>0 or a.purpleGold_rank>0 end
function initGiftMap(a)
a.giftMap_strength={}
a.giftMap_advanced={}
a.giftMap_gold={}
a.giftMap_darkGold={}
a.giftMap_purpleGold={}
a.giftMap_colorGold={}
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
a:updateGildGoldGiftMap()
end
_TierMixin.defSetGifts(_M,"ColorGold","colorGold","treasureColorGoldGiftReader")
_TierMixin.defSetGifts(_M,"TrayGold","trayGold","treasureTrayGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"ColorGold","colorGold","isPurpleGoldMax","colorgift","treasureColorGoldGiftReader")
_TierMixin.defUpdateItemGiftMap(_M,"TrayGold","trayGold","isPurpleGoldMax","traygift","treasureTrayGoldGiftReader")
_TierMixin.defIsCanUp(_M,"ColorGold","NODE_192","dbItem","colorGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"ColorGold","colorGold","treasure_colorGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"ColorGold","colorGold","treasure_colorGold_number")
_TierMixin.defIsCanUp(_M,"TrayGold","NODE_236","dbItem","trayGold_open")
_TierMixin.defSetItemRankAndLevel(_M,"TrayGold","trayGold","treasure_trayGold_number",true)
_TierMixin.defNextRankAndLevel(_M,"TrayGold","trayGold","treasure_trayGold_number")
_TierMixin.defNextRankAndLevel(_M,"GildGold","gildGold","treasure_gildGold_number")
_TierMixin.defSetItemRankAndLevel(_M,"GildGold","gildGold","treasure_gildGold_number",true)
_TierMixin.defSetGifts(_M,"GildGold","gildGold","treasureGildGoldGiftReader")
_TierMixin.defCalcHighGoldAttrMap(_M,"GildGold","gildGold","treasureGildGoldUpReader",true)
_TierMixin.defUpdateItemGiftMap(_M,"GildGold","gildGold","isTrayGoldMax","gildGoldgift","treasureGildGoldGiftReader")
_TierMixin.defIsUp(_M,"GildGold","gildGold",true)
_TierMixin.defIsCanUp(_M,"GildGold","NODE_255","dbItem","gildGold_open") end end,true)
_R("game/struct/item/YanWuFragmentItem",function(...) module(...,seeall("game.struct.item.FragmentItem"),_PS)
_M=getfenv(1)
_dataField="yanWuData"
_checkReaderName="yanWuInfoReader"
_missingEntityLabel="神兽"
isComposeYanWu=isComposeArm end)
_R("game/struct/item/YanWuItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
YanWuProxy=_RM"heroYanWu.YanWuProxy"
reinforce_level=nil
reinforce_cost=nil
progress_level=nil
attrMap=nil
progressGiftAttrMap=nil
progressAttrMap=nil
yanWuSoulAttrMap=nil
formationPos=nil
yanWuPos=nil
yanwu_soul_slot_map=nil
function ctor(a,...)super.ctor(a,...)a.proxy=YanWuProxy:ins()end
function initData(a,b,c,d)
super.initData(a,b,c,d)
a:_init()
a.reinforce_level=a.text["reinforce_level"]or 0
a.progress_level=a.text["progress_level"]or 1
a:_initYanWuSoulSlot(a.text["yanwu_soul"]or{})
a:_calculateAttr()
end
function _init(a,b)
a.attrMap={}
a.progressAttrMap={}
a.progressGiftAttrMap={}
if b~="isProgressed"then
a.yanWuSoulAttrMap={}
a.yanwu_soul_slot_map={}
end
end
function _initYanWuSoulSlot(a,b)
a.yanwu_soul_slot_map={}
for c,d in pairs(b)do
local e=tonumber(c)
local f=g.itemFactory:creatItem(d)
f:setYanWuIdAndSoulPos(a.id,e)
a.yanwu_soul_slot_map[e]=f
end
end
function setYanWuFormationPosAndPosForSoul(a)
for b,c in pairs(a.yanwu_soul_slot_map)do
c:setYanWuFormationPosAndPos(a.formationPos,a.yanWuPos)
end
end
function haveYanWuSouls(a)
if a.yanwu_soul_slot_map and next(a.yanwu_soul_slot_map)then
return true
end
return false
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
a:_clearAttrMap(a.progressAttrMap)
a:_clearAttrMap(a.progressGiftAttrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level),a:_calculateAttrBase(d,a.reinforce_level+1)}
table.insert(a.attrMap,e)
end
a.attrMap=a:sortAttrBase(a.attrMap)
g.util.dump(a.attrMap,"attrMapattrMapattrMapattrMap")
local f=a.progress_level
if next(a.dbItem["attrProgressMap"])then
for h,i in ipairs(a.dbItem["attrProgressMap"][f])do
local j=i[1]
local k=i[2]
local l=nil
local m=a.dbItem["attrProgressMap"][f+1]
if not m then
l=k
else
l=a.dbItem["attrProgressMap"][f+1][h][2]
end
local n={j,k,l}
table.insert(a.progressAttrMap,n)
end
end
a.progressAttrMap=a:sortAttrBase(a.progressAttrMap)
if next(a.dbItem["attrProgressGiftMap"])then
for o,p in ipairs(a.dbItem["attrProgressGiftMap"][f])do
local q=p[1]
local r=p[2]
local s=nil
local t=a.dbItem["attrProgressGiftMap"][f+1]
if not t then
s=r
else
s=a.dbItem["attrProgressGiftMap"][f+1][o][2]
end
local u={q,r,s}
table.insert(a.progressGiftAttrMap,u)
end
end
a.progressGiftAttrMap=a:sortAttrBase(a.progressGiftAttrMap)
a:_calculateYanWuSoulAttr()
end
function _calculateYanWuSoulAttr(a)
a:_clearAttrMap(a.yanWuSoulAttrMap)
for b,c in pairs(a.yanwu_soul_slot_map)do
g.attrUtil:addAttrs(a.yanWuSoulAttrMap,c["dbItem"]["attr"])
end
g.util.dump(a.yanWuSoulAttrMap,"yanWuSoulAttrMapyanWuSoulAttrMapyanWuSoulAttrMap1")
a.yanWuSoulAttrMap=a:sortAttrSoul(a.yanWuSoulAttrMap)
g.util.dump(a.yanWuSoulAttrMap,"yanWuSoulAttrMapyanWuSoulAttrMapyanWuSoulAttrMap2")
end
function sortAttrSoul(a,b)
local c={
[111]=1,
[109]=2,
[114]=3,
[115]=4,
[11]=5,
[19]=6,
[14]=7,
[15]=8,
}
local d={}
local e={}
local f={}
for g,h in pairs(b)do
if c[g]then
table.insert(e,{g,h})
else
table.insert(f,{g,h})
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
function sortAttrBase(a,b)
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
function _calculateAttrBase(a,b,c)
local d=a.dbItem["attrBaseMap"][b]or 0
local e=a.dbItem["attrGrowMap"][b]or 0
local f=(d+c*e)
return f
end
_B(_M,"_clearAttrMap",2687)
function getProgressLevelMax(a)
if not next(a["dbItem"]["next_quality"])then
return"max"
end
return a["dbItem"]["next_quality"][1][1]or 0
end
_B(_M,"getLevelMax",882,"setReinforceLevel",2292,"setProgressLevel",7171,"isReinforceLimit",879)
function bindFormationPos(a,b,c)
if(a.formationPos~=nil)then
Logger.showFatal("bindFormationPos 演武还没有解绑")
return
end
a.formationPos=b
a.yanWuPos=c
a:setYanWuFormationPosAndPosForSoul()
end
function unbindFormationPos(a)
if(a.formationPos==nil)then
Logger.showFatal("unFormationPos 演武还没有绑定")
return
end
a.formationPos=nil
a.yanWuPos=nil
a:setYanWuFormationPosAndPosForSoul()
end
_B(_M,"getHeroInfo",2839)
function _setCalculateFlag(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData:getYanWuInfo(a.formationPos)
b:setCalculateFlag()
g.mainData.heroFormationData:calculateYanWuAttrGiftAddAll()
end
end
function checkRedByPos(a,b)
local c=a.dbItem.quality
local d=a.dbItem.soul_unlock_type[b][1]
local e=a:getYanWuSoulByPos(b)
local f=a.yanwu_soul_slot_map
local h=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)["require_lv"]
if g.mainData.userdata.level>=h and c>=d and(not e)then
for i,j in ipairs(a:getYanWuSouls())do
local k=false
for l,m in pairs(f)do
if m.dbItem.soul_type==j.dbItem.soul_type then
k=true
end
end
if not k then
return true
end
end
end
return false
end
function getYanWuSouls(a)
local b={}
for c,d in ipairs(a.proxy:getBagYanWuSouls())do
table.insert(b,d)
end
for e,f in ipairs(a.proxy:getEquipYanWuSouls(a.id))do
table.insert(b,f)
end
return b
end
function addYanWuSoul(a,b,c)
a.yanwu_soul_slot_map[c]=b
a:_calculateYanWuSoulAttr()
a:_setCalculateFlag()
end
function removeYanWuSoulByPos(a,b)
a.yanwu_soul_slot_map[b]=nil
a:_calculateYanWuSoulAttr()
a:_setCalculateFlag()
end
function getYanWuSoulByPos(a,b)return a.yanwu_soul_slot_map[b]end end)
_R("game/struct/item/YanWuSoulItem",function(...) module(...,seeall("game.struct.item.BaseItem"),_PS)
_B(_M,"ctor",950,"initData",2188)
function setYanWuIdAndSoulPos(a,b,c)a.yanWu_id=b a.position=c end
function setYanWuFormationPosAndPos(a,b,c)a.yanWu_formationPos=b a.yanWu_yanWuPos=c end
function getYanWuInfo(a)
if a.yanWu_formationPos and a.yanWu_yanWuPos then
local b=g.mainData.heroFormationData:getYanWuInfo(a.yanWu_formationPos)
return b:getItem(a.yanWu_yanWuPos)
end
end end)
_R("game/struct/itemIcon/AutoSellIcon",function(...) module(...,seeall('game.struct.itemIcon.BaseItemIcon'),_PS)
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a.lblIconName=Label:create()
a.lblIconName:setFontSize(20)
a.lblIconName:setAnchorPoint(CCPoint(0,0))
a.lblIconName:setPosition(ccp(70,30))
a.lblIconNums=Label:create()
a.lblIconNums:setFontSize(20)
a.lblIconNums:setAnchorPoint(CCPoint(0,0))
a.lblIconNums:setPosition(ccp(180,30))
a:addChild(a.lblIconName)
a:addChild(a.lblIconNums)
end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
a.lblIconNum:setVisible(false)
a.lblIconName:setText(b.dbItem.name)
a.lblIconNums:setText("X"..b.num)
a:setSize(CCSize(180,80))
end end)
_R("game/struct/itemIcon/BaseItemIcon",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)TemplateItem=require("game.struct.item.TemplateItem")
ColorMap={[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_9.png",[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_10.png",
[g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD]="gameImage/frame/frame_11.png",[g.itemQualityConst.ITEN_QUALITY_GILD_GOLD]="gameImage/frame/frame_12.png",
[g.itemQualityConst.ITEN_QUALITY_IRON_GOLD]="gameImage/frame/frame_13.png",}DISCOUNT_ICON="jsonUI/publicSource/icon/public_icon_tehui.png"
itemInfo=nil _iconSize=nil function createInstance()return Layout:create()end
function ctor(self,options,...)super.ctor(self,options,...)self.iconQuality=ImageView:create()self.iconQuality:ignoreContentAdaptWithSize(false)
self:addChild(self.iconQuality)self.icon=ImageView:create()self.icon:ignoreContentAdaptWithSize(false)
self:addChild(self.icon)self.lblIconNum=Label:create()self.lblIconNum:setFontSize(20)self.lblIconNum:setColor(ccc3(0xff,0xff,0xff))
self.lblIconNum:setAnchorPoint(CCPoint(1,0))self.lblIconNum:setTextHorizontalAlignment(1)self.lblIconNum:setText(" ")
self:addChild(self.lblIconNum)self.discount_icon=ImageView:create()self.discount_icon:ignoreContentAdaptWithSize(false)
self:addChild(self.discount_icon)g.util.addLabelStroke(self.lblIconNum,ccc3(0,0,0))self._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80
end function setTemplateId(self,id,type,num)local item=(self.TemplateItem or TemplateItem):new()item:initData(id,num)
self:setItemInfo(item,type)end local function _isTMActive()local okTm,tmCtx=pcall(require,"core.TMContext")
if okTm and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"and tmCtx.isActive()then return true
end local gTbl=rawget(_G,"g")if type(gTbl)=="table"and gTbl.isTM==true then return true end return rawget(_G,"IS_IN_TM")==true
end local function _getSmallIconReader(readerOverride)if readerOverride~=nil then return readerOverride
end local gTbl=rawget(_G,"g")local dbMgr=type(gTbl)=="table"and(gTbl.databaseManager or gTbl.databaseManager_TM)or nil
return type(dbMgr)=="table"and dbMgr.smallIconReader or nil end local function _hasSmallIconId(reader,tid,fallbackSmallPic)
if type(reader)~="table"or tid==nil or tonumber(tid)==0 then return false end if type(reader.getAllIds)=="function"then
local idSet=reader._smallIconIdSet if idSet==nil then local ok,allIds=pcall(reader.getAllIds,reader)if ok and type(allIds)=="table"then
idSet={}for i=1,#allIds do local v=allIds[i]idSet[v]=true local nv=tonumber(v)if nv~=nil then idSet[nv]=true
end end reader._smallIconIdSet=idSet end end if type(idSet)=="table"then local nTid=tonumber(tid)return idSet[tid]==true or(nTid~=nil and idSet[nTid]==true)
end end if _isTMActive()and type(fallbackSmallPic)=="string"and fallbackSmallPic~=""and type(reader.checkHasId)=="function"then
return false end if type(reader.checkHasId)=="function"then local ok,has=pcall(reader.checkHasId,reader,tid)
return ok and has==true end return nil end
function resolveSmallIconPath(itemId,fallbackSmallPic,readerOverride)local gTbl=rawget(_G,"g")local gameImage=type(gTbl)=="table"and type(gTbl.resPathConst)=="table"and gTbl.resPathConst.GameImage or""
local reader=_getSmallIconReader(readerOverride)local hasId=_hasSmallIconId(reader,itemId,fallbackSmallPic)
if(hasId==true or(hasId==nil and type(reader)=="table"and type(reader.getRowById)=="function"))and itemId~=nil and tonumber(itemId)~=0 then
local ok,smallIcon=pcall(reader.getRowById,reader,itemId)if ok and type(smallIcon)=="table"and type(smallIcon.path)=="string"and smallIcon.path~=""then
return string.format("%s%s.png",gameImage,smallIcon.path)end end if type(fallbackSmallPic)=="string"and fallbackSmallPic~=""then
return fallbackSmallPic end if itemId~=nil and tonumber(itemId)~=0 then local ok,item=pcall(function()
local tItem=(TemplateItem or require("game.struct.item.TemplateItem")):new()tItem:initData(itemId,1)
return tItem end)if ok and type(item)=="table"and type(item.small_pic)=="string"and item.small_pic~=""then
return item.small_pic end end return nil end
function setItemInfo(self,itemInfo,type)self.itemInfo=itemInfo self.iconQuality:loadTexture(ColorMap[self.itemInfo.dbItem.quality])
self:updateNums(self.itemInfo.num)if type==nil then type=self._iconSize else self._iconSize=type end if type==g.itemIconSizeTypeConst.SMALL_ICON then
local path=resolveSmallIconPath(self.itemInfo.templateId,self.itemInfo.small_pic)if path then self.icon:loadTexture(path)
end else self.icon:loadTexture(self.itemInfo.small_pic)end if self.itemInfo.dbItem.discount_show then
self.discount_icon:loadTexture(DISCOUNT_ICON)self.discount_icon:setSize(CCSize(self._iconSize-2,self._iconSize-2))
self.discount_icon:setPosition(ccp(self._iconSize/2,self._iconSize/2))end self:setSize(CCSize(self._iconSize,self._iconSize))
self.iconQuality:setSize(CCSize(self._iconSize,self._iconSize))self.icon:setSize(CCSize(self._iconSize-2,self._iconSize-2))
self.icon:setPosition(ccp(self._iconSize/2,self._iconSize/2))self.iconQuality:setPosition(ccp(self._iconSize/2,self._iconSize/2))
self.lblIconNum:setPosition(ccp(self._iconSize-5,5))end
function showNewTip(self)if self.itemInfo.isNew then self:addNewTip()end end
function addNewTip(self)if self.tip==nil then self.tip=self:newTip()self:addNode(self.tip)self.tip:setPosition(ccp(-5,self:getSize().height-self.tip:getContentSize().height+5))
else self:clearNewTip()self:addNewTip()end end
function newTip(self)local tmpa=CCArmature:create("newziUI")local anima=tmpa:getAnimation()anima:play("newziUI")
tmpa:setAnchorPoint(ccp(0,0))return tmpa end
function clearNewTip(self)self.tip:removeFromParentAndCleanup(true)self.tip=nil end
function setBgVisible(self,bool)if bool==nil then bool=false end self.iconQuality:setVisible(bool)end
function getItemInfo(self)return self.itemInfo end
function changeLabelNumColorAndStroke(self,color,stroke)self.lblIconNum:setColor(color)g.util.addLabelStroke(self.lblIconNum,stroke)
end function updateNums(self,num)if num>1 then self.lblIconNum:setText(num)self.lblIconNum:setVisible(true)
else self.lblIconNum:setVisible(false)end end
function setNumFontSize(self,size)self.lblIconNum:setFontSize(size)end
function setOpacity(self,value)self.iconQuality:setOpacity(value)self.icon:setOpacity(value)end
function getColor(self)return ccc3(g.qualityColourConst.getColourByQualityId(self.itemInfo.dbItem.quality))
end function getIconQuality(self)return self.iconQuality end
function dispose(self)end
end end,true)
_R("game/struct/itemIcon/BaseItemWithNameIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)_M=getfenv(1)
function _initNameLabel(a)
a.lbName=Label:create()
a.lbName:setFontSize(20)
a.lbName:setColor(ccc3(0xff,0xff,0xff))
a.lbName:setAnchorPoint(CCPoint(0.5,0))
a.lbName:setText(" ")
a:addChild(a.lbName)
g.util.addLabelStrokeHex(a.lbName,"000000")
end
function _applyNameLabel(a,b,c,d,e,f,g,h,i)
a.lbName:setText(b)
local j=c/d
local k=a.lbName:getStringLength()
if k<15 then
a.lbName:setFontSize(20*j)
elseif k>=15 and k<18 then
a.lbName:setFontSize(18*j)
elseif k>=18 and k<21 then
a.lbName:setFontSize(16*j)
elseif k>=21 then
a.lbName:setFontSize(14*j)
end
a.lbName:setPosition(ccp(e:getSize().width/2,-3))
a.lbName:setColor(i or a:getColor())
if g~=0 then
a.icon:setPositionX(a.icon:getPositionX()+g)
end
for l=1,#f do
local m=a[f[l]]
m:setPositionY(m:getPositionY()+20)
end
a:setSize(CCSize(a:getSize().width,a:getSize().height+h))
end
function ctor(a,b,...)super.ctor(a,b,...)_initNameLabel(a)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
_applyNameLabel(a,b.dbItem.name,c,100,a.icon,{"icon","iconQuality","lblIconNum","discount_icon"},0,20)
end end)
_R("game/struct/itemIcon/BingFuItemIcon",function(...) module(...,_SU"BaseUI",_PS)
_M=getfenv(1)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",
}
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_readerName="bingFuInfoReader"
_starField="progress_level"
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a._star=a.PetAdvanceStarView:new()
a._star:setStarNum(0)
end
function setTempId(a,b,c)
local d={}
d.dbItem=g.databaseManager[a._readerName]:getRowById(b)
a:setItemInfo(d,c)
end
function setItemInfo(a,b,c)
a.itemInfo=b
a.iconQuality:loadTexture(a.ColorMap[a.itemInfo.dbItem.quality])
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.itemInfo.dbItem.small_pic))
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize-2,a._iconSize-2))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
end
function showStar(a)
a._star:regUI(a,a:getSize().width,2)
a._star:setStarNum(a.itemInfo[a._starField])
end
_B(_M,"dispose",3685) end)
_R("game/struct/itemIcon/BingShuItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BingFuItemIcon"),_PS)
_M=getfenv(1)
_starField="progress_rank" end)
_R("game/struct/itemIcon/BrochureItemIcon",function(...) module(...,seeall("game.struct.itemIcon.PetItemIcon"),_PS)_M=getfenv(1) end)
_R("game/struct/itemIcon/CounsellorArmItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
_B(_M,"ctor",1532)
function showStar(a)
if a._star then
a._star:setStarNum(a.itemInfo.advance_level)
else
a._star=CounsellorAdvanceStarView:new()
a._star:regUI(a,a:getSize().width,2)
a._star:setStarNum(a.itemInfo.advance_level)
end
end
function showLevel(a,b)
local c=b or 1
if a.label then
a.label:removeFromParentAndCleanup(true)
a.label=nil
a.imageLevel:removeFromParentAndCleanup(true)
a.imageLevel=nil
end
a.imageLevel=ImageView:create()
a.imageLevel:setAnchorPoint(CCPoint(0,0))
a.imageLevel:setPosition(ccp(5,a:getSize().height-30))
a:addChild(a.imageLevel)
local d=g.resPathConst.ItemFrame.."item_strength_"..a.itemInfo.dbItem.quality..".png"
a.imageLevel:loadTexture(d)
a.label=Label:create()
a.label:setAnchorPoint(CCPoint(0,0))
a.label:setFontSize(22)
a.label:setColor(ccc3(255,255,255))
a.label:setText(c)
a.label:setAnchorPoint(CCPoint(0.5,0))
a.label:setPosition(ccp(20,a:getSize().height-30))
g.util.addLabelStrokeHex(a.label,"000000")
a:addChild(a.label)
end
function showEffect(a)
a:setTemplateId(a.itemInfo.dbItem.id)
if a.armature_taozhuang then
a.armature_taozhuang:removeFromParentAndCleanup(true)
end
if a.armature_tubiao then
a.armature_tubiao:removeFromParentAndCleanup(true)
end
if a.armature_lizi then
a.armature_lizi:removeFromParentAndCleanup(true)
end
a.armature_tubiao=nil
a.armature_taozhuang=nil
a.armature_lizi=nil
local b=ccp(a:getSize().width/2,a:getSize().width/2)
local c=a.itemInfo.dbItem.quality or 1
if(c==3)then
a.armature_taozhuang=UIEffectUtil:playArmature("zhuangbeiTX_lan_taozhuang",nil,b,0,a)
elseif(c==4)then
a.armature_tubiao=UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("zhuangbeiTX_zi_taozhuang",nil,b,0,a)
elseif(c==5)then
a.armature_tubiao=UIEffectUtil:playArmature("zhuangbeiTX_cheng_tubiao",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,b,0,a)
elseif(c==6)then
a.armature_tubiao=UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("zhuangbeiTX_hong_taozhuang",nil,b,0,a)
elseif(c==7)then
a.armature_tubiao=UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,b,0,a)
elseif(c==8)then
a.armature_tubiao=UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("anjinzhuangbeiTX_kuang",nil,b,0,a)
elseif(c==9)then
a.armature_tubiao=UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("zhuangbeiTX_zijin_taozhuang",nil,b,0,a)
elseif(c==10)then
a.armature_tubiao=UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,b,0,a)
a.armature_taozhuang=UIEffectUtil:playArmature("touxiangkuangTX_caijin",nil,b,0,a,nil,nil,nil,a:getSize().width/120)
end
a.armature_lizi=UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,a)
end
_B(_M,"dispose",3685) end)
_R("game/struct/itemIcon/CounsellorItemIcon",function(...) module(...,seeall("game.struct.heroIcon.BaseHeroIcon"),_PS)
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
_B(_M,"ctor",1532)
function showStar(a)
a._star=CounsellorAdvanceStarView:new()
a._star:regUI(a,a:getSize().width,2)
a._star:setStarNum(a._heroInfo.advance_level)
end
_B(_M,"dispose",3685)
function getColor(a)
return ccc3(g.qualityColourConst.getColourByQualityId(a._heroInfo.dbItem.quality))
end
function showName(a,b)
a.labelName:setVisible(b)
a.labelName:setText(a.dbItem["name"])
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.dbItem["quality"])))
if(b)then
g.util.addLabelStrokeHex(a.labelName,"000000",1)
end
end
function setRecord(a,b,c,d)
a.record=b
a.iconQuality:loadTexture(ColorMap[a["record"]["quality"]])
a.iconTop:loadTexture("gameImage/frame/frame_9Accessories.png")
d=d or b["small_pic"]
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d))
if a["record"]["quality"]==9 then
a.showIconTop=true
elseif a["record"]["quality"]==10 then
a.showIconTop=true
a.iconTop:loadTexture("gameImage/frame/frame_treasure_10.png")
else
a.showIconTop=false
end
a:setType(c)
end
function setType(a,b)
if b then
a._iconSize=b
end
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
if a.record and a.record.quality==10 then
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
function setItem(a,b,c)
a._heroInfo=b
a:setRecord(b["dbItem"],c)
a.labelName:setColor(a:getColor())
a:showStar()
end
function setTid(a,b,c)
local d=g.databaseManager.counsellorInfoReader:getRowById(b)
local e=g.databaseManager.heroReader:getRowById(d.hero_id)
a:setRecord(e,c)
end end)
_R("game/struct/itemIcon/FragmentItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
function ctor(a,b,...)
super.ctor(a,b,...)
a.fragmentIcon=ImageView:create()
a.fragmentIcon:ignoreContentAdaptWithSize(false)
a:addChild(a.fragmentIcon)
end
function setOpacity(a,b)super.setOpacity(a,b)a.fragmentIcon:setOpacity(b)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
a.fragmentIcon:loadTexture(a:getFragmentIconPath())
local d=a._iconSize/100
a.fragmentIcon:setSize(CCSize(28*d,29*d))
a.fragmentIcon:setPosition(ccp(a.fragmentIcon:getSize().width/2+5,a.fragmentIcon:getSize().height/2+5))
end
function getFragmentIconPath(a)return g.resPathConst.ItemFrame.."item_fragment.png"end end)
_R("game/struct/itemIcon/FragmentItemWithNameIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.FragmentItemIcon"),_PS)
_M=getfenv(1)
local _WithName=_RS"itemIcon.BaseItemWithNameIcon"
function ctor(a,b,...)super.ctor(a,b,...)_WithName._initNameLabel(a)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
_WithName._applyNameLabel(a,b.dbItem.name,c,100,a.icon,{"icon","iconQuality","lblIconNum","fragmentIcon"},0,20)
end end end,true)
_R("game/struct/itemIcon/GodAnimalItemIcon",function(...) module(...,seeall("game.struct.itemIcon.PetItemIcon"),_PS)_M=getfenv(1)
function showStar(a,b)
a._star=PetAdvanceStarView:new()
a._star:regUI(a,a:getSize().width,2)
a._star:setStarNum(a.itemInfo.star_level or b)
end end)
_R("game/struct/itemIcon/HeroLegendFragmentIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.FragmentItemIcon"),_PS)
_M=getfenv(1)
local _HeroLegendIcon=_RS"itemIcon.HeroLegendIcon"
frameMap=_HeroLegendIcon.frameMap
function ctor(a,b,...)super.ctor(a,b,...)_HeroLegendIcon._initLegendFrame(a)end
function setItemInfo(a,b,c)super.setItemInfo(a,b,c)_HeroLegendIcon._applyLegendFrame(a,c)end end end,true)
_R("game/struct/itemIcon/HeroLegendFragmentWithNameIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.HeroLegendFragmentIcon"),_PS)
_M=getfenv(1)
local _WithName=_RS"itemIcon.BaseItemWithNameIcon"
function ctor(a,b,...)super.ctor(a,b,...)_WithName._initNameLabel(a)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
_WithName._applyNameLabel(a,b.dbItem.name,c,100,a.icon_frame,{"icon","iconQuality","lblIconNum","fragmentIcon"},0,20)
end end end,true)
_R("game/struct/itemIcon/HeroLegendIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
_M=getfenv(1)
frameMap={
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/icon/heroLegendFrame/heroLegendFrame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/icon/heroLegendFrame/heroLegendFrame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/icon/heroLegendFrame/heroLegendFrame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/icon/heroLegendFrame/heroLegendFrame_7.png",
}
function _initLegendFrame(a)
a.icon_frame=ImageView:create()
a.icon_frame:ignoreContentAdaptWithSize(false)
a.icon_frame:setAnchorPoint(CCPoint(0.5,0.5))
a.icon:addChild(a.icon_frame)
a.iconQuality:setVisible(false)
end
function _applyLegendFrame(a,b)
a.icon_frame:loadTexture(frameMap[a.itemInfo.dbItem.quality])
a.icon:setSize(CCSize(0.8*b,0.8*b))
a.icon_frame:setSize(CCSize(b,b))
end
function ctor(a,b,...)super.ctor(a,b,...)_initLegendFrame(a)end
function setItemInfo(a,b,c)super.setItemInfo(a,b,c)_applyLegendFrame(a,c)end end)
_R("game/struct/itemIcon/HeroLegendIconWithNameIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.HeroLegendIcon"),_PS)
_M=getfenv(1)
local _WithName=_RS"itemIcon.BaseItemWithNameIcon"
function ctor(a,b,...)super.ctor(a,b,...)_WithName._initNameLabel(a)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
_WithName._applyNameLabel(a,b.dbItem.name,c,100,a.icon_frame,{"icon","lblIconNum"},0,20)
end
_B(_M,"setNameLabelOffsetPosY",2160) end end,true)
_R("game/struct/itemIcon/JobSkillItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BingFuItemIcon"),_PS)
_M=getfenv(1)
_readerName="jobSkillReader"
_starField="progress_rank"
ColorMap=clone(super.ColorMap)
ColorMap[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png"
ColorMap[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_9.png"
ColorMap[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_10.png" end)
_R("game/struct/itemIcon/MaterialIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
function setLabel(a,b)a.lblIconNum:setText(b)a.lblIconNum:setVisible(true)end end)
_R("game/struct/itemIcon/PetItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"ctor",1532)
function showStar(a)
a._star=PetAdvanceStarView:new()
a._star:regUI(a,a:getSize().width,2)
a._star:setStarNum(a.itemInfo.progress_level)
end
_B(_M,"dispose",3685) end)
_R("game/struct/itemIcon/PloyItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BingFuItemIcon"),_PS)
_M=getfenv(1)
_readerName="ployReader"
_starField="progress_rank" end)
_R("game/struct/itemIcon/ShopItemIcon",function(...) module(...,_SU"BaseUI",_PS)
TemplateItem=_RS"item.TemplateItem"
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
FragmentMap={
[g.itemConsts.ITEM_TYPE_HEROFRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_PET_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_GOD_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_PLOY_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT]=true,
[g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT]=true,
}
TipIconPathMap={
[g.iconTipTypeConst.IconType_1]="",
[g.iconTipTypeConst.IconType_2]="gameImage/icon/shop/shop_tips2.png",
[g.iconTipTypeConst.IconType_3]="gameImage/icon/shop/shop_tips3.png",
[g.iconTipTypeConst.IconType_4]="gameImage/icon/shop/shop_tips4.png",
[g.iconTipTypeConst.IconType_5]="gameImage/icon/shop/shop_tips5.png",
[g.iconTipTypeConst.IconType_6]="gameImage/icon/shop/shop_tips6.png",
[g.iconTipTypeConst.IconType_7]="gameImage/icon/shop/shop_tips7.png",
[g.iconTipTypeConst.IconType_8]="gameImage/icon/shop/shop_tips8.png"
}
DiscountPathMap={
"gameImage/icon/shop/shop_discount1.png",
"gameImage/icon/shop/shop_discount2.png",
"gameImage/icon/shop/shop_discount3.png",
"gameImage/icon/shop/shop_discount4.png",
"gameImage/icon/shop/shop_discount5.png",
"gameImage/icon/shop/shop_discount6.png",
"gameImage/icon/shop/shop_discount7.png",
"gameImage/icon/shop/shop_discount8.png",
"gameImage/icon/shop/shop_discount9.png"
}
itemInfo=nil
_iconSize=nil
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a.fragmentIcon=ImageView:create()
a.fragmentIcon:ignoreContentAdaptWithSize(false)
a:addChild(a.fragmentIcon)
a.fragmentIcon:loadTexture("gameImage/frame/item/item_fragment.png")
local c=a._iconSize/100
a.fragmentIcon:setSize(CCSize(28*c,29*c))
a.fragmentIcon:setPosition(ccp(a.fragmentIcon:getSize().width/2+5,a.fragmentIcon:getSize().height/2+5))
a.fragmentIcon:setVisible(false)
a.lblIconNum=Label:create()
a.lblIconNum:setFontSize(20)
a.lblIconNum:setColor(ccc3(0xff,0xff,0xff))
a.lblIconNum:setAnchorPoint(CCPoint(1,0))
a.lblIconNum:setTextHorizontalAlignment(1)
a.lblIconNum:setText(" ")
a:addChild(a.lblIconNum)
a.lblIconNum:setVisible(false)
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize-2,a._iconSize-2))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-5,5))
a.tip_bg=ImageView:create()
a:addChild(a.tip_bg)
a.tip_bg:setPosition(ccp(10,95))
a.lb_tipName=Label:create()
a.lb_tipName:setFontSize(22)
a.lb_tipName:setColor(ccc3(0xff,0xff,0xff))
a.tip_bg:addChild(a.lb_tipName)
a.lb_tipName:setRotation(-25)
a.lb_tipName:setVisible(false)
g.util.addLabelStroke(a.lblIconNum,ccc3(0,0,0))
end
function setTipsVisible(a,b)a.tip_bg:setVisible(b)end
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
if a.itemInfo.type==g.priceTypeConst.ITEM or a.itemInfo.type==g.priceTypeConst.ITEM_11 then
elseif a.itemInfo.type==g.priceTypeConst.HERO then
else
end
end
end
function setIconInfoByTb(a,b,c,d)
a:setTemplateId(b[1],b[2],b[3],c,d)
a:_update()
a:_setFullScreenTips()
end
function _setFullScreenTips(a)
if a.itemInfo.type==g.priceTypeConst.ITEM or a.itemInfo.type==g.priceTypeConst.ITEM_11 then
local b=(a.TemplateItem or TemplateItem):new()
b:initData(a.itemInfo.id,a.itemInfo.num)
g.fullScreenTipsManager:regNode(a,g.fullScreenTipsManager.ITEM_TYPE,{item=b,isShowInfoTips=true,isNotOpenOtherModule=false},g.soundConst.SOUND_CHAT_SEND_BTN)
elseif a.itemInfo.type==g.priceTypeConst.HERO then
g.fullScreenTipsManager:regNode(a,g.fullScreenTipsManager.HERO_TYPE,{hid=a.itemInfo.id,isShowInfoTips=true,isNotOpenOtherModule=false},g.soundConst.SOUND_CHAT_SEND_BTN)
elseif a.itemInfo.type==g.priceTypeConst.FASHION then
g.fullScreenTipsManager:regNode(a,g.fullScreenTipsManager.ITEM_TYPE,{fashionId=a.itemInfo.id,num=a.itemInfo.num},g.soundConst.SOUND_CHAT_SEND_BTN)
else
g.fullScreenTipsManager:regNode(a,g.fullScreenTipsManager.NORMAL_TYPE,{rewardType=a.itemInfo.type,num=a.itemInfo.num},g.soundConst.SOUND_CHAT_SEND_BTN)
end
end
function getPriceNameByTypeAndID(a,b,c)
if b==g.priceTypeConst.ITEM then
local d=(a.TemplateItem or TemplateItem):new()
d:initData(c,1)
return d.dbItem.name
end
if b==g.priceTypeConst.HERO then return end
return g.databaseManager.priceIconReader:getName(b)
end
function setTemplateId(a,b,c,d,e,f)
a.itemInfo={}
if b==g.priceTypeConst.ITEM or b==g.priceTypeConst.ITEM_11 then
local h=g.itemFactory:getRecord(c)
a.itemInfo.quality=h["quality"]
a.itemInfo.pic=string.format("%s%s.png",g.resPathConst.Icon,h["small_pic"])
elseif b==g.priceTypeConst.HERO then
local i=g.databaseManager.heroReader:getInfoById(c)
a.itemInfo.quality=i["init_quality"]
a.itemInfo.pic=string.format("%s%s.png",g.resPathConst.Icon,i["head_pic"])
elseif b==g.priceTypeConst.FASHION then
local j=g.databaseManager.fashionReader:getRowById(c)
local k=g.mainData.userdata.sex
a.itemInfo.quality=j["quality"]
a.itemInfo.pic=string.format("%s%s.png",g.resPathConst.Icon,j["icon"][k])
else
a.itemInfo.quality=g.priceIconFactory:getPriceQualityByTypeAndID(b,0)or 1
a.itemInfo.pic=g.priceIconFactory:getPriceIconPath(b,g.priceTypeConst.TYPE_5)
end
a.itemInfo.type=b
a.itemInfo.id=c
a.itemInfo.num=d
a.itemInfo.tip_type=e
a.itemInfo.discount=f
end
function _update(a)
a:updateNums(a.itemInfo.num)
if a._spiritIcon then
a._spiritIcon:removeFromParentAndCleanup(true)
a._spiritIcon=nil
end
if a.itemInfo.type==g.priceTypeConst.ITEM then
if g.itemFactory:getItemTypeByTid(a.itemInfo.id)==g.itemConsts.ITEM_TYPE_SPIRIT or
g.itemFactory:getItemTypeByTid(a.itemInfo.id)==g.itemConsts.ITEM_TYPE_HERO_LEGEND or
g.itemFactory:getItemTypeByTid(a.itemInfo.id)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
if a._spiritIcon==nil then
a._spiritIcon=g.priceIconFactory:createIconById(a.itemInfo.type,a.itemInfo.id,a.itemInfo.num,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK)
a.icon:getParent():addChild(a._spiritIcon)
a.icon:setVisible(false)
a.iconQuality:setVisible(false)
end
else
a.icon:setVisible(true)
a.iconQuality:setVisible(true)
a.icon:loadTexture(a.itemInfo.pic)
a.iconQuality:loadTexture(ColorMap[a.itemInfo.quality])
end
else
a.icon:setVisible(true)
a.iconQuality:setVisible(true)
a.icon:loadTexture(a.itemInfo.pic)
a.iconQuality:loadTexture(ColorMap[a.itemInfo.quality])
end
if a.itemInfo.type==g.priceTypeConst.ITEM or a.itemInfo.type==g.priceTypeConst.ITEM_11 then
a.fragmentIcon:setVisible((a.FragmentMap or FragmentMap)[g.itemFactory:getItemTypeByTid(a.itemInfo.id)]or false)
else
a.fragmentIcon:setVisible(false)
end
if a.itemInfo.tip_type then
a.tip_bg:setVisible(true)
if a.itemInfo.tip_type==g.iconTipTypeConst.IconType_1 then
a.tip_bg:loadTexture(DiscountPathMap[a.itemInfo.discount])
else
a.tip_bg:loadTexture(TipIconPathMap[a.itemInfo.tip_type])
end
if a.itemInfo.tip_type==g.iconTipTypeConst.IconType_3 then
a.tip_bg:setPositionX(15)
else
a.tip_bg:setPositionX(10)
end
else
a.tip_bg:setVisible(false)
end
a.tip_bg:setZOrder(999)
end
function updateNums(a,b)
if b>1 then
if a.itemInfo.type~=g.priceTypeConst.HERO or a.itemInfo.type~=g.priceTypeConst.ITEM or a.itemInfo.type~=g.priceTypeConst.ITEM_11 then
a.lblIconNum:setText(g.util.dealNumToWanStr(b))
else
a.lblIconNum:setText(b)
end
a.lblIconNum:setVisible(true)
else
a.lblIconNum:setVisible(false)
end
end
_B(_M,"dispose",2) end)
_R("game/struct/itemIcon/SoulJadeItemIcon",function(...) module(...,_SU"BaseUI",_PS)
TemplateItem=_RS"item.TemplateItem"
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
itemInfo=nil
_iconSize=nil
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a.lblIconNum=Label:create()
a.lblIconNum:setFontSize(20)
a.lblIconNum:setColor(ccc3(0xff,0xff,0xff))
a.lblIconNum:setAnchorPoint(CCPoint(1,0))
a.lblIconNum:setTextHorizontalAlignment(1)
a.lblIconNum:setText(" ")
a:addChild(a.lblIconNum)
g.util.addLabelStroke(a.lblIconNum,ccc3(0,0,0))
a._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_SPIRIT_TYPE_120
end
function setTemplateId(a,b,c,d)
local e=TemplateItem:new()
e:initData(b,d)
a:setItemInfo(e,c)
end
function setItemInfo(a,b,c,d)
a.itemInfo=b
a.iconQuality:loadTexture(ColorMap[a.itemInfo.dbItem.quality])
a:updateNums(a.itemInfo.num)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
local e=d and 0.5 or 0.30
a.icon:loadTexture(d and a.itemInfo.large_pic or a.itemInfo.small_pic)
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-20,20))
if d then
a.icon:setSize(CCSize(441*0.5,340*0.5))
else
a.icon:setSize(CCSize(a._iconSize*0.95,a._iconSize*0.95))
end
end
function hideFrame(a)a.iconQuality:setVisible(false)end
function addEffect(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.icon:addNode(a.effectSprite)
a.effectSprite:setPositionX(a.effectSprite:getPositionX()+3)
a.effectSprite:delayTime(function()
a.effectSprite:play()
end,1/60)
end
function stopEffect(a)
if not tolua.isnull(a.effectSprite)then
a.effectSprite:stopAllActions()
a.effectSprite:stop()
end
end
_B(_M,"showNewTip",1304,"addNewTip",6104,"newTip",4284,"clearNewTip",1285,"setBgVisible",2303)
function setOffsetPosY(a,b)a:setPositionY(a:getPositionY()+b)end
function setIconOffsetPosY(a,b)
a.iconQuality:setPositionY(a.iconQuality:getPositionY()+b)
a.icon:setPositionY(a.icon:getPositionY()+b)
a.lblIconNum:setPositionY(a.lblIconNum:getPositionY()+b)
end
_B(_M,"getItemInfo",90,"changeLabelNumColorAndStroke",2999,"updateNums",4015,"setOpacity",2154,"getColor",2147,"getIconQuality",84)
function setBgIsBlack(a)
a.iconQuality:loadTexture("jsonUI/publicSource/icon/public_icon_zhanhunbag2.png")
end
function dispose(a)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
super.dispose(a)
end end)
_R("game/struct/itemIcon/SoulSkillItemIcon",function(...) module(...,_SU"BaseUI",_PS)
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
}
CircleMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_souleSkill_lan.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_souleSkill_zi.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_souleSkill_cheng.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_souleSkill_hong.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_souleSkill_jin.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_souleSkill_anjin.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD]="gameImage/frame/frame_souleSkill_zijin.png",
[g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD]="gameImage/frame/frame_souleSkill_caijin.png",
}
Rot={180,270,90,0}
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"getColor",2147,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a.iconSquare=ImageView:create()
a.iconSquare:ignoreContentAdaptWithSize(false)
a:addChild(a.iconSquare)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a.lblIconNum=Label:create()
a.lblIconNum:setFontSize(20)
a.lblIconNum:setColor(ccc3(0xff,0xff,0xff))
a.lblIconNum:setAnchorPoint(CCPoint(1,0))
a.lblIconNum:setTextHorizontalAlignment(1)
a.lblIconNum:setText(" ")
a:addChild(a.lblIconNum)
g.util.addLabelStroke(a.lblIconNum,ccc3(0,0,0))
a._star=PetAdvanceStarView:new()
a._star:setStarNum(0)
end
function setTempId(a,b,c)
local d={}
d.dbItem=g.databaseManager.soulSkillInfoReader:getRowById(b)
a:setItemInfo(d,c)
end
_B(_M,"getItemInfo",90)
function setItemInfo(a,b,c)
a.itemInfo=b
a.iconSquare:loadTexture(ColorMap[a.itemInfo.dbItem.quality])
a.iconQuality:loadTexture(CircleMap[a.itemInfo.dbItem.quality])
a.iconQuality:setVisible(true)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
local d=b.dbItem.field
a.iconQuality:setRotation(Rot[d])
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.itemInfo.dbItem.small_pic))
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize*0.9,a._iconSize*0.9))
a.iconSquare:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize*0.8,a._iconSize*0.8))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconSquare:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-5,5))
if b.num then
a:updateNums(b.num)
end
end
function addLevel(a)
if not a.imageLevel then
a.imageLevel=ImageView:create()
a:addChild(a.imageLevel)
a.labelLevel=Label:create()
a:addChild(a.labelLevel)
end
a.imageLevel:setAnchorPoint(CCPoint(0.5,1))
a.imageLevel:setPosition(ccp(a._iconSize/2,a._iconSize*0.95))
local b=g.resPathConst.ItemFrame.."item_strength_"..a.itemInfo.dbItem.quality..".png"
a.imageLevel:loadTexture(b)
a.labelLevel:setFontSize(16)
a.labelLevel:setAnchorPoint(CCPoint(0.5,1))
a.labelLevel:setPosition(ccp(a._iconSize/2,a._iconSize*0.95))
a.labelLevel:setText(a.itemInfo["reinforce_level"])
g.util.addLabelStrokeHex(a.labelLevel,"424242")
a.imageLevel:setScale(a._iconSize/100)
end
function addAwake(a)
local b=a.itemInfo["awake_level"]
if b<=0 then
local c=a.imageAwake and a.imageAwake:setVisible(false)
local d=a.labelAwake and a.labelAwake:setVisible(false)
return
end
if not a.imageAwake then
a.imageAwake=ImageView:create()
a:addChild(a.imageAwake)
a.labelAwake=Label:create()
a:addChild(a.labelAwake)
end
a.imageAwake:setAnchorPoint(CCPoint(0.5,0))
a.imageAwake:setPosition(ccp(a._iconSize/2,a._iconSize*0.1))
local e=g.resPathConst.ItemFrame.."item_strength_"..a.itemInfo.dbItem.quality..".png"
a.imageAwake:loadTexture(e)
a.imageAwake:setVisible(true)
a.labelAwake:setVisible(true)
a.labelAwake:setFontSize(16)
a.labelAwake:setAnchorPoint(CCPoint(0.5,0))
a.labelAwake:setPosition(ccp(a._iconSize/2,a._iconSize*0.15))
a.labelAwake:setText("+"..b)
g.util.addLabelStrokeHex(a.labelAwake,"424242")
a.imageAwake:setScale(a._iconSize/100)
end
function setToken(a,b,c)
a.itemInfo={}
a.iconSquare:loadTexture(ColorMap[b])
a.iconQuality:setVisible(false)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_soulSkill_wenhao"))
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconSquare:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize*0.8,a._iconSize*0.8))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconSquare:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-5,5))
end
function showLevelStarAwake(a)
a:addAwake()
a:addLevel()
a:showStar()
end
function showStar(a)
if not a.imageAwake then
a.imageAwake=ImageView:create()
a:addChild(a.imageAwake)
a.imageAwake:setVisible(false)
a.labelAwake=Label:create()
a:addChild(a.labelAwake)
a.labelAwake:setVisible(false)
end
a._star:regUI(a,a:getSize().width,2,nil,-5)
a._star:setStarNum(a.itemInfo.progress_level)
end
function hideSquare(a,b)b=b or true a.iconSquare:setVisible(not b)end
_B(_M,"dispose",3685)
function setLableText(a,b,c)
if b then
a.lblIconNum:setText(b)
a.lblIconNum:setVisible(true)
else
a.lblIconNum:setVisible(false)
end
if c then a.lblIconNum:setColor(c)end
end
function setLableColor(a,b)a.lblIconNum:setColor(b)end
_B(_M,"changeLabelNumColorAndStroke",2999,"updateNums",4015) end)
_R("game/struct/itemIcon/SoulSkillItemWithNameIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.SoulSkillItemIcon"),_PS)
_M=getfenv(1)
local _WithName=_RS"itemIcon.BaseItemWithNameIcon"
function ctor(a,b,...)super.ctor(a,b,...)_WithName._initNameLabel(a)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
_WithName._applyNameLabel(a,b.dbItem.name,c,100,a.icon,{"icon","iconQuality","iconSquare","lblIconNum"},0,20)
end
function setTokenNamed(a,b,c,d)
a:setToken(b,d)
a:updateNums(c)
local e=string.format(lang("translate_2622"),lang("quality_"..b))
local f=ccc3(g.qualityColourConst.getColourByQualityId(b))
_WithName._applyNameLabel(a,e,d,100,a.icon,{"icon","iconQuality","iconSquare","lblIconNum"},0,20,f)
end end end,true)
_R("game/struct/itemIcon/SoulStoneItemIcon",function(...) module(...,seeall("game.struct.itemIcon.SoulJadeItemIcon"),_PS) end)
_R("game/struct/itemIcon/SpiritItemIcon",function(...) module(...,seeall("game.struct.itemIcon.SoulJadeItemIcon"),_PS)_M=getfenv(1)
function setItemInfo(a,b,c)
a.itemInfo=b
a.iconQuality:loadTexture("jsonUI/publicSource/icon/public_icon_zhanhunbag.png")
a:updateNums(a.itemInfo.num)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
local d=0
if a._iconSize==g.itemIconSizeTypeConst.ITEM_ICON_SPIRIT_TYPE_120 then
d=0.55
else
d=0.55*a._iconSize/120
end
if b.dbItem.effect_name then
if tolua.isnull(a.effectSprite)then
a:addEffect(b.dbItem.effect_name)
a.effectSprite:setScale(d)
end
else
a.icon:loadTexture(a.itemInfo.small_pic)
end
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-20,20))
end
function addEffect(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="spirit/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.icon:addNode(a.effectSprite)
a.effectSprite:delayTime(function()
a.effectSprite:play()
end,1/60)
end end)
_R("game/struct/itemIcon/SpiritItemWithNameIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.SpiritItemIcon"),_PS)
_M=getfenv(1)
local _WithName=_RS"itemIcon.BaseItemWithNameIcon"
function ctor(a,b,...)super.ctor(a,b,...)_WithName._initNameLabel(a)end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
_WithName._applyNameLabel(a,b.dbItem.name,c,100,a.icon,{},0,20)
end
_B(_M,"setNameLabelOffsetPosY",2160) end end,true)
_R("game/struct/itemIcon/TopAnimalItemIcon",function(...) module(...,seeall("game.struct.itemIcon.GodAnimalItemIcon"),_PS)_M=getfenv(1) end)
_R("game/struct/itemIcon/TwinsBattleItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemWithNameIcon"),_PS) end)
_A("game/struct/itemIcon/TwinsBattleItemWithNameIcon","game/struct/itemIcon/TwinsBattleItemIcon")
_R("game/struct/itemIcon/YanWuItemIcon",function(...) module(...,seeall("game.struct.itemIcon.SoulJadeItemIcon"),_PS)_M=getfenv(1)
function setItemInfo(a,b,c,d)
a.itemInfo=b
a.iconQuality:setVisible(false)
a:updateNums(a.itemInfo.num)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
local e=d and 0.5 or 0.30
a.icon:loadTexture(d and a.itemInfo.large_pic or a.itemInfo.small_pic)
if b.dbItem.effect_name then
if tolua.isnull(a.effectSprite)then
a:addEffect(b.dbItem.effect_name)
a.effectSprite:setScale(e)
end
end
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-20,20))
if d then
a.icon:setSize(CCSize(441*0.5,340*0.5))
else
a.icon:setSize(CCSize(a._iconSize*0.95,a._iconSize*0.95))
end
end end)
_R("game/struct/itemIcon/YanWuItemWithNameIcon",function()return function(...) module(...,seeall("game.struct.itemIcon.YanWuItemIcon"),_PS)
_M=getfenv(1)
local _WithName=_RS"itemIcon.BaseItemWithNameIcon"
function ctor(a,b,...)super.ctor(a,b,...)_WithName._initNameLabel(a)end
function setItemInfo(a,b,c,d)
super.setItemInfo(a,b,c,d)
_WithName._applyNameLabel(a,b.dbItem.name,c,150,a.icon,{"icon"},20,0)
end
_B(_M,"setNameLabelOffsetPosY",2160) end end,true)
_R("game/struct/link/LinkDto",function(...) module(...,seeall("lib.Class"),_PS)
enShopProxy=_RM("shop.EnShopProxy"):ins()
HeroLegendCopyProxy=_RM("heroLegend.copy.HeroLegendCopyProxy"):ins()
PillCopyProxy=_RM("pillCopy.PillCopyProxy"):ins()
linkType=nil
id=nil
isOpen=nil
hasCopyNum=nil
copyData=nil
linkDb=nil
function ctor(a,b)
super.ctor(a,b)
a.linkType=b.linkType
a.id=b.id
a.isOpen=false
a.linkDb={}
a.copyData={}
a.copyHeroLegendData={}
a.hasCopyNum=0
a:initSpecialFun()
a:_initData()
end
function initSpecialFun(a)
a.specialFun={}
a.specialFun[g.openSwitchConst.NODE_120]=function()return g.mainData.huntDeerData:checkCanShow()end
end
function _initData(a)
if a.linkType==g.linkGuideConst.LINK_TYPE2 then
a:setCopy(a.id)
a.linkDb.link_type=g.linkGuideConst.LINK_COPY
elseif a.linkType==g.linkGuideConst.LINK_TYPE1 then
a.linkDb=a:_getLinkConfigReader():getRowById(a.id)
if a.linkDb.link_type==g.linkGuideConst.LINK_SHOP then
a:setShop(a.linkDb.link_id[1])
elseif a.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION then
a:setFunction(a.linkDb.link_id[1])
elseif a.linkDb.link_type==g.linkGuideConst.LINK_NOT_OPEN then
a:setOpen(false)
elseif a.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP then
a:setOpen(true)
end
elseif a.linkType==g.linkGuideConst.LINK_TYPE3 then
a:setHeroLegendCopy(a.id)
a.linkDb.link_type=g.linkGuideConst.LINK_HERO_LEGEND
elseif a.linkType==g.linkGuideConst.LINK_TYPE4 then
a:setHeroPillCopy(a.id)
a.linkDb.link_type=g.linkGuideConst.LINK_HERO_PILL
end
end
function setCopy(a,b)
a.isOpen=g.mainData.copyData:checkCopyHasOpen(b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)
local d=g.databaseManager.copyChapterReader:getCopyChapterInfoById(c.chapterId)
local e=g.mainData.copyData:getCopyCanDefeatNum(b)
local f=g.mainData.copyData:getCopyMaxNum(b)
a.copyData={
copyInfo=c,
pageInfo=d,
current=e,
max=f
}
a.hasCopyNum=e
end
function setHeroLegendCopy(a,b)
a.isOpen=HeroLegendCopyProxy:checkStronghCanAttack(b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)
local d=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(c.chapterId)
a.copyHeroLegendData={
copyInfo=c,
pageInfo=d
}
end
function setHeroPillCopy(a,b)
a.isOpen=PillCopyProxy:checkStronghCanAttack(b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)
local d=g.databaseManager.pillCopyChapterReader:getCopyChapterInfoById(c.chapterId)
a.copyHeroPillData={
copyInfo=c,
pageInfo=d
}
end
function setShop(a,b)
local c=g.shopManager:findDBShopConfigById(b)
if c==nil then
Logger.showFatal(string.format("商店id不存在 id为 %s",b))
end
local d=c.function_node_id
if d then
if g.mainData.openSwitchData:isAlreadyOpen(d)==false then
a.isOpen=false
return
end
end
if b==g.shopConst.SHOP_TYPE_STERY then
a.enShopProxy:checkDataAvialable(function(...)
if a.enShopProxy:checkShopStery()==false then
a.isOpen=false
else
a.isOpen=true
end
end)
else
a.isOpen=true
end
end
function setFunction(a)
local b=a.linkDb.function_node
if b==nil or g.mainData.openSwitchData:isAlreadyOpen(b)then
a.isOpen=true
else
a.isOpen=false
end
a:setSpecialFunction(b)
end
function setSpecialFunction(a,b)
if a.specialFun[b]then
a.isOpen=a.specialFun[b]()
end
end
function setOpen(a,b)a.isOpen=b end
function _getLinkConfigReader(a)return g.databaseManager.linkConfigDBReader end end)
_R("game/struct/monsterIcon/BaseMonsterIcon",function(...) module(...,seeall("game.struct.heroIcon.BaseHeroIcon"),_PS)
function setTid(a,b,c)
local d=g.databaseManager.monsterReader:getRowById(b)
local e=d["prototype_id"]
local f=g.databaseManager.monsterTmplReader:getRowById(e)
a.iconQuality:loadTexture(ColorMap[f["init_quality"]or 1])
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,f["head_pic"]))
a:setType(c)
end
function setTmpTid(a,b,c)
local d=g.databaseManager.monsterTmplReader:getRowById(b)
a.iconQuality:loadTexture(ColorMap[d["init_quality"]or 1])
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d["head_pic"]))
a:setType(c)
end
function setQuality(a,b)a.iconQuality:loadTexture(ColorMap[b or 1])end end)
_R("game/struct/monsterIcon/BaseMonsterSingleQualityIcon",function(...) module(...,seeall("game.struct.heroIcon.BaseHeroIcon"),_PS)
function setPath(a,b,c,d)
local e=ColorMap[c or 1]
a.iconQuality:loadTexture(e)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b))
a:setType(d)
end end)
_R("game/struct/monsterIcon/BaseMonsterWithNameIcon",function(...) module(...,seeall("game.struct.monsterIcon.BaseMonsterIcon"),_PS)
function showName(a,b)
super.showName(a,b)
a.labelName:setPositionY(0)
g.util.addLabelStrokeHex(a.labelName,"000000")
local c=a.labelName:getSize().height
a.icon:setPositionY(a.icon:getPositionY()+c)
a.iconQuality:setPositionY(a.iconQuality:getPositionY()+c)
a:setSize(CCSize(a:getSize().width,a:getSize().height+c))
end end)
_R("game/struct/passCity/PassCityHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
HeroInfo=_RS"heroOther.HeroViewInfo"
function ctor(a)
a.hid=nil
a.heroInfo=nil
a.hpPercent=nil
a.maxHp=nil
a.curRage=nil
a.maxRage=nil
a.isProtagonist=nil
a.htid=nil
a.curHp=nil
a.is_dead=false
a.is_choosed=false
end
function resetData(a,b,c)
a.hid=b.hid
a.hero_fight_force=b.hero_fight_force
a.heroInfo=HeroInfo:new()
a.heroInfo:init(b)
a.heroInfo.userInfo=c
a.hpPercent=b.hpPercent
a.maxHp=b.maxHp
a.curHp=b.curHp or 0
if a.curHp<=0 then
a.is_dead=true
a.is_choosed=false
else
a.is_dead=false
end
a.curRage=b.curRage
a.maxRage=b.maxRage
a.htid=b.htid
a.isProtagonist=a.heroInfo.isProtagonist
end end)
_R("game/struct/preySpirit/PreySpiritDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
spineId=nil
fightId=nil
costArr=nil
canAttackTimeLimit=nil
heroId=nil
des=nil
name=nil
spiritAnimation=nil
effectName=nil
spineScale=nil
recommendFc=nil
failRestoreCost=nil
function ctor(a)
super.ctor(a)
a.id=nil
a.spineId=nil
a.fightId=nil
a.costArr=nil
a.canAttackTimeLimit=nil
a.heroId=nil
a.des=nil
a.name=nil
a.spiritAnimation=nil
a.effectName=nil
a.spineScale=nil
a.recommendFc=nil
a.failRestoreCost=nil
end
function parseDbTable(a,b)
a.id=b.id
a.spineId=b.spine_id
a.fightId=b.fighting_id
a.costArr=b.cost
a.canAttackTimeLimit=b.exit_time
a.heroId=b.hero_pic
a.des=b.des
a.name=b.name
a.spiritAnimation=b.spirit_animation
a.effectName=b.effect_name
a.spineScale=b.hero_zoom or 1
a.recommendFc=b.recommend_fighting or 0
a.failRestoreCost=b.return_copper
end end)
_R("game/struct/ranklist/RanklistListItemDto",function(...) module(...,seeall("lib.Class"),_PS)
function ctor(a)
a.index=nil
a.rank=nil
a.uid=nil
a.pid=nil
a.uname=nil
a.legion_id=nil
a.legion_name=nil
a.tabIndex=nil
a.utid=nil
a.level=nil
a.fighting=nil
a.legion_fighting=nil
a.legion_level=nil
a.star_number=nil
a.copy_id=nil
a.copy_name=nil
a.fortress_id=nil
a.fortress_name=nil
a.atk_hp=nil
a.plat=nil
end
function parseData(a,b,c,d,e)
a.index=c
a.rank=d
a.uid=b.uid
a.pid=b.pid
a.uname=b.uname
a.plat=b.plat
a.quality=tonumber(b.quality or 1)
a.vip=b.vip
a.dress_id=b.dress_id
a.avatar_id=b.avatar_id or 0
a.title_id=b.title_id or 0
a.htid=b.htid
a.utid=b.utid
a.level=b.level
a.fight_force_max=b.fight_force
a.fighting=b.fight_force
a.praised_num=b.praised_num or 0
a.legion_id=b.guild_id
a.legion_name=b.guild_name
a.legion_level=b.guild_level
a.legion_fighting=b.guild_fight_force
a.legion_grain=b.grain_num
a.legion_icon=b.guild_icon
a.legion_week_exp=b.week_exp or 0
a.star_number=b.star_normal
a.copy_id=b.normal
a.fortress_id=b.normal_id
if a.fortress_id and a.fortress_id~=0 then
local f=g.databaseManager.copyReader:getRowById(a.fortress_id)
if f["at_copy_id"]then
local h=g.databaseManager.copyChapterReader:getRowById(f["at_copy_id"])
a.fortress_name=lang("ui_71")..h.copy_count..lang("translate_986").." "..f.name
else
a.fortress_name=f.name
end
else
a.fortress_name=lang("nothing")
end
if a.copy_id and a.copy_id~=0 then
local i=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a.copy_id)
a.copy_name=i.name
else
a.copy_name=lang("nothing")
end
a.normal_layer=b.normal_layer
a.atk_damage=g.util.dealNumToWanStr(tonumber(b.atk_damage or 0))
a.copy_far_id=b.copy_far_id
a.fight_force=g.util.dealNumToWanStr(tonumber(b.fight_force or 0))
a.atk_hp=g.util.dealNumToWanStr(tonumber(b.atk_hp or 0))
a.rebel_damage=g.util.dealNumToWanStr(tonumber(b.damage or 0))
a.rebel_max_damage=g.util.dealNumToWanStr(tonumber(b.max_damage or 0))
a.server_name=b.server_name
a.server_id=b.server_id
a.kill_num=b.kill_num
a.max_conti_num=b.max_conti_num
a.pass_city_layer=b.max_layer
a.score=b.score
if a.server_id then
a.serverName=string.format(".s%s",b.server_id%10000)
else
a.serverName=""
end
a.king_road_star_num=b.star_num or 0
local j=b.current_strongh
if j and j~=0 then
local k=g.databaseManager.copyReader:getRowById(j)
if k["at_copy_id"]then
local l=g.databaseManager.kingRoadCopyChapterReader:getRowById(k["at_copy_id"])
a.king_road_copy_name=l["chapter"].." "..k["name"]
else
a.king_road_copy_name=k.name
end
else
a.king_road_copy_name=lang("nothing")
end
a.score=tonumber(b.score or 0)
a.tabIndex=e
end end)
_R("game/struct/redDot/ChessRedTree",function(...) module(...,_SM"chess.chessRed.node.RedDotBaseTree",_PS)_ins=nil
_B(_M,"ins",951)
function _addNotes(a)regNotification(g.noteConst.NOTE_CHESS_BAG_CHANGE,a.freshState,a)end
function dataReady(a)a:freshState()end
function getRootNodeKey(a)return g.redDotNodeConst.RED_CHESS end
function _onDataChangeHandler(a,b)sendNotification(g.noteConst.NOTE_CHESS_RED_CHANGE)end
function _isHasNewEquip(a)
local b=g.mainData.chessBagData:getEquipDataMap()
for c,d in pairs(b)do
if d.isNew then return g.redDotNodeConst.REDDOT_TYPE_NORMAL end
end
return g.redDotNodeConst.REDDOT_TYPE_NIL
end
function getNodeTreeData(a)
local b=function(b)
return a:_isHasNewEquip()
end
local c={
children={
[g.redDotNodeConst.RED_CHESS_BAG_NEWITEM]={checkCall=b,param="chess_equip",priority=nil}
}
}
return c
end end)
_R("game/struct/redDot/ClassicsWarRedTree",function(...) module(...,_SM"chess.chessRed.node.RedDotBaseTree",_PS)
ClassicsWarShopProxy=_RM"shop.classicsWarShop.ClassicsWarShopProxy"
_ins=nil
_B(_M,"ins",951)
function _addNotes(a)
g.mainData.classicsWarData:bindSetter("rewardTimes",a._rewardTimesChangeHandler,a)
g.mainData.classicsWarData:bindSetter("fightRecord",a._fightRecordChangeHandler,a)
end
function weekShopDataReady(a)
if a._weekShopGoodsMap==nil then
a._weekShopGoodsMap={}
local b=ClassicsWarShopProxy:ins():getShopItemsByType(g.shopConst.BT_WEEK)or{}
for c,d in pairs(b)do
if a:_checkReleaseByGoodsInfo(d)then
a._weekShopGoodsMap[d.dbShopItemId]={goodsDto=d,state=1}
else
a._weekShopGoodsMap[d.dbShopItemId]={goodsDto=d,state=0}
end
end
end
a:freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK)
end
function dataReady(a)a:freshState()end
function getRootNodeKey(a)return g.redDotNodeConst.RED_CLASSICSWAR end
function _onDataChangeHandler(a,b)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE)
Logger.showTrace("+====================某些节点状态发生变化")
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_MENU_CLASSICS_WAR})
end
function _rewardTimesChangeHandler(a)
a:freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_REWARD_NUM)
end
function _fightRecordChangeHandler(a)
if a._weekShopGoodsMap==nil then return end
for b,c in pairs(a._weekShopGoodsMap)do
if a:_checkReleaseByGoodsInfo(c.goodsDto)and c.state==0 then
c.state=2
end
end
a:freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK)
end
function cleanWeekShopRedState(a)
for b,c in pairs(a._weekShopGoodsMap)do
if c.state==2 then
c.state=1
end
end
end
function _checkHasNewInvite(a)
return(g.mainData.classicsWarData.newInviteTeam and not g.mainData.classicsWarData:isInAccountTime())
end
function _checkReleaseByGoodsInfo(a,b)
local c=b.dbShopItem.ware_limit
local d=false
if c then c=c[1]else c={}end
if c[1]==1 then
local e=g.mainData.userdata.level
if e<c[2]then
d=true
end
elseif c[1]==11 then
local f=g.mainData.classicsWarData:getFightPoint()
if f<c[2]then
d=true
end
end
if d then return false end
return true
end
function _checkWeekShopRed(a)
if a._weekShopGoodsMap==nil then return g.redDotNodeConst.REDDOT_TYPE_NIL end
for b,c in pairs(a._weekShopGoodsMap)do
if c.state==2 then
return g.redDotNodeConst.REDDOT_TYPE_NORMAL
end
end
return g.redDotNodeConst.REDDOT_TYPE_NIL
end
function getNodeTreeData(a)
local b=function()
if a:_checkHasNewInvite()then
return g.redDotNodeConst.REDDOT_TYPE_NORMAL
else
return g.redDotNodeConst.REDDOT_TYPE_NIL
end
end
local c=function()
if g.mainData.classicsWarData.rewardTimes>0 and not g.mainData.classicsWarData:isInAccountTime()then
return g.redDotNodeConst.REDDOT_TYPE_NORMAL
else
return g.redDotNodeConst.REDDOT_TYPE_NIL
end
end
local d=function()return a:_checkWeekShopRed()end
local e={
children={
[g.redDotNodeConst.RED_CLASSICSWAR_NEW_INVITE]={checkCall=b},
[g.redDotNodeConst.RED_CLASSICSWAR_REWARD_NUM]={checkCall=c},
[g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK]={checkCall=d}
}
}
return e
end end)
_R("game/struct/redDot/TrialRoadRedTree",function(...) module(...,_SM"chess.chessRed.node.RedDotBaseTree",_PS)_ins=nil
_B(_M,"ins",951,"_addNotes",2)
function dataReady(a)a:freshState()a:_sentToMainMenuBtn()end
function getRootNodeKey(a)return g.redDotNodeConst.RED_TRIALROAD end
function _onDataChangeHandler(a,b)
sendNotification(g.noteConst.NOTE_TRIALROAD_RED_CHANGE)
a:_sentToMainMenuBtn()
end
function _sentToMainMenuBtn(a)
local b=a:getState(g.redDotNodeConst.RED_TRIALROAD)
if b==g.redDotNodeConst.REDDOT_TYPE_NIL then
b=false
else
b=true
end
local c=g.mainData.trialRoadData:trialRoadIsOpen()
if c then
local d=g.mainData.trialRoadData:getTrialRoadState()
if d~=g.trialRoadConst.TRIALROAD_GOING then
c=false
end
end
Logger.showTrace("============hehehehehehehhehehe = %s",c)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TRIAL_ROAD,isShow=b,isAct=true,isOpen=c})
end
function _isCanGetReward(a,b)
local c=g.mainData.trialRoadData:trialRoadIsOpen()
if not c then return false end
local d=g.mainData.trialRoadData:getTrialRoadState()
if d~=g.trialRoadConst.TRIALROAD_GOING then
return false
end
local e=g.mainData.trialRoadData:getTaskData()
e=e or{}
for f,h in pairs(e)do
if h:isCanGetReward()then
if b then
if b==h.kind then return true end
else
return true
end
end
end
return false
end
function _isDayFirstLogin(a)
local b=g.mainData.trialRoadData:trialRoadIsOpen()
if not b then return false end
local c=g.mainData.trialRoadData:getTrialRoadState()
if c==g.trialRoadConst.TRIALROAD_REST then return false end
local d=g.mainData.configData:getConfig(g.trialRoadConst.TRIALROAD_ENTER_TIME)
if d==nil then return true end
local e=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())
if d>e then
return false
end
return true
end
function getNodeTreeData(a)
local b=function(b)
if a:_isCanGetReward(b)then
return g.redDotNodeConst.REDDOT_TYPE_NORMAL
else
return g.redDotNodeConst.REDDOT_TYPE_NIL
end
end
function checkFirstLogin()
if a:_isDayFirstLogin()then
return g.redDotNodeConst.REDDOT_TYPE_NORMAL
else
return g.redDotNodeConst.REDDOT_TYPE_NIL
end
end
local c={
children={
[g.redDotNodeConst.RED_TRIALROAD_REWARD]={checkCall=b},
[g.redDotNodeConst.RED_TRIALROAD_DAY_REWARD]={checkCall=b,param=g.trialRoadConst.TRIALROAD_TASK_TYPE1},
[g.redDotNodeConst.RED_TRIALROAD_SAIJI_REWARD]={checkCall=b,param=g.trialRoadConst.TRIALROAD_TASK_TYPE2},
[g.redDotNodeConst.RED_TRIALROAD_DAN_REWARD]={checkCall=b,param=g.trialRoadConst.TRIALROAD_TASK_TYPE3},
[g.redDotNodeConst.RED_TRIALROAD_SAIJI_DAYFIRST]={checkCall=checkFirstLogin}
}
}
return c
end end)
_R("game/struct/redDot/node/RedDotNodeConst",function(...) module(...,const,_PS)
REDDOT_TYPE_NIL=1
REDDOT_TYPE_NORMAL=2
REDDOT_TYPE_NUM=3
REDDOT_TYPE_FULL=4
REDDOT_TYPE_NEW=5
RED_CHESS="red_chess"
RED_CHESS_BAG_NEWITEM="red_chess_bag_newitem"
RED_TRIALROAD="red_trialroad"
RED_TRIALROAD_REWARD="red_trialRoad_reward"
RED_TRIALROAD_DAY_REWARD="red_trialroad_day_reward"
RED_TRIALROAD_SAIJI_REWARD="red_trialroad_saiji_reward"
RED_TRIALROAD_DAN_REWARD="red_trialroad_dan_reward"
RED_TRIALROAD_SAIJI_DAYFIRST="red_trialroad_saiji_dayfirst"
RED_CLASSICSWAR="red_classicsWar"
RED_CLASSICSWAR_NEW_INVITE="red_classicswar_new_inivite"
RED_CLASSICSWAR_REWARD_NUM="red_classicswar_reward_num"
RED_CLASSICSWAR_SHOP_WEEK="red_classicswar_shop_week" end)
_R("game/struct/redPoint/AdRpNode",function(...) module(...,seeall("game.struct.redPoint.RpNode"),_PS)_M=getfenv(1)
function setChangeCallback(a,b)a.changeCallback=b end
function getState(a)
if(a._state~=nil)then
return a._state
end
local b=#a.childrenList
if(b==0)then
a:_checkState()
return a._state
else
for c,d in ipairs(a.childrenList)do
if(d:getState()==true)then
a:_setState(true)
return true
end
end
a:_setState(false)
return false
end
end
function _setState(a,b)a._state=b a:_doChangeCallback()end
function refreshState(a)
a._state=nil
a:getState()
if(a.parent)then
a.parent:refreshState()
end
end
function _doChangeCallback(a)
if(a.changeCallback)then
a.changeCallback(a._state)
end
end
function _checkState(a)
local b
if(a.checkCallback==nil)then
b=false
else
b=a.checkCallback()
end
a:_setState(b)
end end)
_R("game/struct/redPoint/RpNode",function(...) module(...,seeall("lib.Class"),_PS)
parent=nil
childrenList=nil
checkCallback=nil
rootChangeCallback=nil
_state=nil
_B(_M,"ctor",1013)
function init(a)a.childrenList={}end
function addChild(a,b)table.insert(a.childrenList,b)b["parent"]=a end
function setRootChangeCallback(a,b)a.rootChangeCallback=b end
function setLeafCheckCallback(a,b)a.checkCallback=b end
function getState(a)
if(a._state)then
return a._state
end
local b=#a.childrenList
if(b==0)then
a:checkState()
return a._state
else
for c,d in ipairs(a.childrenList)do
if(d:getState()==true)then
a:setState(true)
return true
end
end
a:setState(false)
return false
end
end
function setState(a,b)
a._state=b
if(b==true)then
if(a.parent)then
a.parent:setState(true)
else
a:rootDoCallback()
end
end
end
function clearState(a)
a._state=nil
if(a.parent)then
a.parent:clearState()
else
a:getState()
a:rootDoCallback()
end
end
function updateState(a)a:clearState()return a:getState()end
function rootDoCallback(a)
if(a.parent==nil and a.rootChangeCallback)then
a.rootChangeCallback(a._state)
end
end
function checkState(a)
if(a.checkCallback==nil)then
Logger.showFatal("RpNode叶节点没有设置检测callback")
end
local b=a.checkCallback()
a:setState(b)
end end)
_R("game/struct/soulSkill/SoulSkilSuitTypeDto",function(...) module(...,seeall("game.struct.soulSkill.SoulSkillSuitTypeDto"),_PS)
_M=getfenv(1)
_suitReaderName="soulSkillSuitReader" end)
_R("game/struct/soulSkill/SoulSkillSuitDto",function(...) module(...,seeall("lib.Class"),_PS)
SoulSkilSuitTypeDto=_RS"soulSkill.SoulSkilSuitTypeDto"
suitId=nil
record=nil
suitTypedMap=nil
function setDataById(a,b)
a.suitId=b
a.record=g.databaseManager.soulSkillSuitBaseReader:getRowById(a.suitId)
end
function getSuitTypeMap(a)
if a.suitTypedMap then return a.suitTypedMap end
a.suitTypedMap={}
local b=a.record.quality or{}
for c,d in pairs(b)do
local e=d[1]
local f=d[2]
local g=SoulSkilSuitTypeDto:new()
g:setDataById(f)
a.suitTypedMap[e]=g
end
return a.suitTypedMap
end end)
_R("game/struct/soulSkill/SoulSkillSuitTypeDto",function(...) module(...,seeall("lib.Class"),_PS)
_M=getfenv(1)
id=nil
record=nil
_suitReaderName="soulSkillSuitBaseReader"
function setDataById(a,b)
a.id=b
a.record=g.databaseManager[a._suitReaderName]:getRowById(a.id)
end end)
_R("game/struct/story/StoryDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
bg=nil
npcs=nil
events=nil
copyId=nil
function ctor(a)
a.id=nil
a.name=nil
a.bg=nil
a.npcs=nil
a.events=nil
a.copyId=nil
end
function setID(a,b)
local c=g.databaseManager.storyReader:getRowById(b)
a.id=c.id
a.name=c.name
a.bg=c.backgroud_pic
a.npcs=c.npc_ids
a.events=c.event_ids
a.copyId=c.strongh_id
end end)
_R("game/struct/story/StoryEventDto",function(...) module(...,seeall("lib.Class"),_PS)
StoryConsts=_RC"StoryConsts"
SpecialEventDto=_RS"story.storyEvents.SpecialEventDto"
SpecialTextEventDto=_RS"story.storyEvents.SpecialTextEventDto"
SelectEventDto=_RS"story.storyEvents.SelectEventDto"
PlayMotionEventDto=_RS"story.storyEvents.PlayMotionEventDto"
NpcFaceEventDto=_RS"story.storyEvents.NpcFaceEventDto"
MoveNpcEventDto=_RS"story.storyEvents.MoveNpcEventDto"
DialogEventDto=_RS"story.storyEvents.DialogEventDto"
DeleteNpcEventDto=_RS"story.storyEvents.DeleteNpcEventDto"
CreateNpcEventDto=_RS"story.storyEvents.CreateNpcEventDto"
ChangeSceneEventDto=_RS"story.storyEvents.ChangeSceneEventDto"
ChangeNpcActionEventDto=_RS"story.storyEvents.ChangeNpcActionEventDto"
PopDialogEventDto=_RS"story.storyEvents.PopDialogEventDto"
id=nil
specialEventDto=nil
specialTextEventDto=nil
selectEventDto=nil
playMotionEventDto=nil
npcFaceEventDto=nil
moveNpcEventDto=nil
dialogEventDto=nil
deleteNpcEventDto=nil
createNpcEventDto=nil
changeSceneEventDto=nil
changeNpcActionEventDto=nil
popDialogEventDto=nil
npcFaceArr=nil
function ctor(a)
a.specialEventDto=nil
a.specialTextEventDto=nil
a.selectEventDto=nil
a.playMotionEventDto=nil
a.moveNpcEventDto=nil
a.dialogEventDto=nil
a.deleteNpcEventDto=nil
a.createNpcEventDto=nil
a.changeSceneEventDto=nil
a.changeNpcActionEventDto=nil
a.popDialogEventDto=nil
a.npcFaceArr=nil
end
function setID(a,b)
a.id=b
local c=g.databaseManager.storyEventsReader:getRowById(b)
if c.icon then
a.specialEventDto=SpecialEventDto:new()
a.specialEventDto.icon=c.icon
a.specialEventDto.iconPos=c.icon_location
a.specialEventDto.touchRadiusArr=c.press_icon_radius
end
if#c.expression>0 then
a.npcFaceArr={}
for d,e in ipairs(c.expression)do
local f=NpcFaceEventDto:new()
f.npcId=e[1]
f.faceId=e[2]
a.npcFaceArr[d]=f
end
end
if c.dialog and c.dialog~=""then
a.dialogEventDto=DialogEventDto:new()
a.dialogEventDto.dialogId=c.dialog
a.dialogEventDto.text=c.dialog
a.dialogEventDto.head=c.head
a.dialogEventDto.direction=c.head_location
a.dialogEventDto.name=c.name
end
if#c.npc_state>0 then
a.changeNpcActionEventDto=ChangeNpcActionEventDto:new()
a.changeNpcActionEventDto.npcId=c.npc_state[1][1]
a.changeNpcActionEventDto.actionId=c.npc_state[1][2]
if c.is_keep==1 then
a.changeNpcActionEventDto.isLoop=true
else
a.changeNpcActionEventDto.isLoop=false
end
end
if c.create_npc_ids then
a.createNpcEventDto=CreateNpcEventDto:new()
a.createNpcEventDto.npcId=c.create_npc_ids
a.createNpcEventDto.npcCreatePos=c.create_location
a.createNpcEventDto.npcTargetPos=c.stay_location
if#a.createNpcEventDto.npcTargetPos==0 then
a.createNpcEventDto.npcTargetPos=c.create_location
end
end
if c.move_npc_ids then
a.moveNpcEventDto=MoveNpcEventDto:new()
a.moveNpcEventDto.npcId=c.move_npc_ids
a.moveNpcEventDto.targetPos=c.move_to_location
end
if c.delete_npc_ids then
a.deleteNpcEventDto=DeleteNpcEventDto:new()
a.deleteNpcEventDto.npcId=c.delete_npc_ids
a.deleteNpcEventDto.targetPos=c.delete_location
end
if c.choose_dialog_1 then
a.selectEventDto=SelectEventDto:new()
a.selectEventDto.des=c.choose_dialog
a.selectEventDto.text1=c.choose_dialog_1
a.selectEventDto.event1=c.choose_event_1
a.selectEventDto.text2=c.choose_dialog_2
a.selectEventDto.event2=c.choose_event_2
end
if c.special_text then
a.specialTextEventDto=SpecialTextEventDto:new()
a.specialTextEventDto.text=c.special_text
a.specialTextEventDto.bg=c.special_pic
a.specialTextEventDto.endDelay=c.special_text_delay
end
if c.anime_id then
a.playMotionEventDto=PlayMotionEventDto:new()
a.playMotionEventDto.motionId=c.anime_id
end
if c.change_plot_id then
a.changeSceneEventDto=ChangeSceneEventDto:new()
a.changeSceneEventDto.changeId=c.change_plot_id
end
if c.pop_dialog_id then
a.popDialogEventDto=PopDialogEventDto:new()
a.popDialogEventDto:setDialogId(c.pop_dialog_id)
a.popDialogEventDto.pos=c.pop_dialog_location
end
end end)
_R("game/struct/story/StoryNpcDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
npcId=nil
name=nil
pos=nil
actionId=nil
direction=nil
function ctor(a)
a.id=nil
a.npcId=nil
a.name=nil
a.pos=nil
a.actionId=nil
a.direction=nil
end
function setID(a,b)
local c=g.databaseManager.storyNpcReader:getRowById(b)
a.id=c.id
a.npcId=c.npc_id
if a.npcId and string.upper(a.npcId)=="[HERO]"then
a.npcId=g.mainData.userdata.utid
end
a.name=c.npc_name
if a.name and string.upper(a.name)=="[HERO]"then
a.name=g.mainData.userdata.uname
end
a.pos=c.npc_xy1
a.actionId=c.npc_action
a.direction=tonumber(c.npc_action_direction)
end end)
_R("game/struct/story/storyEvents/ChangeNpcActionEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/ChangeSceneEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/CreateNpcEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/DeleteNpcEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/DialogEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/MoveNpcEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/NpcFaceEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/PlayMotionEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/PopDialogEventDto",function(...) module(...,seeall("lib.Class"),_PS)
function ctor(a)
a.dialogId=nil
a.pos=nil
a.text=nil
a.type=nil
a.duration=nil
a.direction=nil
end
function setDialogId(a,b)
a.dialogId=b
local c=g.databaseManager.popDialogReader:getRowById(b)
a.text=c.pop_dialog_1_text
a.type=c.pop_type or 1
a.duration=c.pop_dialog_1_duration
a.direction=c.direction
end end)
_R("game/struct/story/storyEvents/SelectEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/SpecialEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/story/storyEvents/SpecialTextEventDto",function(...) module(...,seeall("lib.Class"),_PS)_M=getfenv(1) end)
_R("game/struct/task/TaskDto",function(...) module(...,seeall("lib.Class"),_PS)
NROMAL_TASK=1
DAILY_TASK=2
id=nil
type=nil
name=nil
description=nil
icon=nil
levelLimit=nil
priority=nil
openCopyChapters=nil
openDialogId=nil
targetType=nil
targetNum=nil
targetId=nil
rewards=nil
status=nil
completeNum=nil
openTime=nil
closeTime=nil
acceptNpc=nil
acceptDialogId=nil
completeNpc=nil
completeDialogId=nil
targetNpc=nil
nextTaskId=nil
_B(_M,"new",2693)
function ctor(a,b,c)
a.id=b
local d=nil
if c==NROMAL_TASK then d=g.databaseManager.taskReader:getTaskInfoById(b)
else d=g.databaseManager.dayTaskReader:getTaskInfoById(b)end
a.name=d.name
a.description=d.description or lang("translate_42")
a.icon=d.icon or"gameImage/icon/item/100001.png"
a.levelLimit=d.lv_require or 0
a.priority=d.arrange_priority or 0
a.openCopyChapters=nil
a.openDialogId=d.open_dialog_id
a.targetType=d.mission_complete_type or d.type
a.targetNum=d.mission_complete_data or 0
a.targetId=d.mission_complete_id or d.mission_complete_strongh
a.linkId=d.link_target_id
a.linkData=d.link_target_data
a.rewards=d.mission_reward
a.score=d.mission_active_point
a.superCheckInScore=d.superCheckInScore
a.openTime=d.time_open
a.closeTime=d.time_close
a.acceptNpc=d.accept_npc_id
a.acceptDialogId=d.accept_dialog_id
a.completeNpc=d.complete_npc_id
a.completeDialogId=d.complete_dialog_id
a.targetNpc=d.mission_complete_npc
a.nextTaskId=d.open_mission_id
a.expReward=d.exp_reward or{}
if a.openTime then
a.openTime,a.closeTime=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),a.openTime,a.closeTime)
end
if a.targetType==0 then a.status=3
else a.status=2 end
a.completeNum=0
super.ctor(a)
end
function getExpRewardByLevel(a,b)
local c=a.expReward[1]or 0
local d=a.expReward[2]or 0
return c+b*d
end
function updateStatusByServerObj(a,b)
if b==nil then return end
a:updateStatus(tonumber(b.task_status))
local c=nil
c=tonumber(b["num"])
if c~=nil then a.completeNum=tonumber(c)end
end
function updateMainTaskStatusByServerObj(a,b)
if b==nil then return end
a:updateStatus(tonumber(b.status))
local c=nil
if a.targetId==nil or a.targetId==""then
c=tonumber(b.va_task[tostring(a.targetType)])
else
c=tonumber(b.va_task[string.format("%d_%d",a.targetType,a.targetId)])
end
end
function updateStatus(a,b)if b~=nil then a.status=tonumber(b)end end end)
_R("game/struct/topAnimal/TopAnimalUnionInfo",function(...) module(...,seeall("game.struct.godAnimal.GodAnimalUnionInfo"),_PS) end)
_R("game/struct/town/AffairDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
description=nil
discription_1=nil
pic_1=nil
expend_1=nil
reward_1=nil
discription_2=nil
pic_2=nil
expend_2=nil
reward_2=nil
function ctor(a)
a.id=nil
a.name=nil
a.description=nil
a.discription_1=nil
a.pic_1=nil
a.expend_1=nil
a.reward_1=nil
a.discription_2=nil
a.pic_2=nil
a.expend_2=nil
a.reward_2=nil
end
function setID(a,b)
local c=g.databaseManager.affairReader:getRowById(b)
a.id=c.id
a.name=c.name
a.description=c.text_0
a.discription_1=c.text_1
a.pic_1=c.pic_1
a.expend_1=c.expend_1
a.reward_1=c.reward_1
a.discription_2=c.text_2
a.pic_2=c.pic_2
a.expend_2=c.expend_2
a.reward_2=c.reward_2
end
function getSpendByIndex(a,b)return a[string.format("expend_%d",b)]end end)
