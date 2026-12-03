local ShopRegistry={
NAMESPACE_DOT="game.gamedata.shopData",
NAMESPACE_SLASH="game/gamedata/shopData",
_classCache={},
}
ShopRegistry.SPECS={
ClassicsWarShopData={shopTypeKey="SHOP_TYPE_CLASSICSWAR",shopTypeId=24,dbReader="militaryExploitsWareReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_CLASSICS_WAR_BUY",bindBase=false,pureSpec=false},
ShopArenaData={shopTypeKey="SHOP_TYPE_ARENA",shopTypeId=2,dbReader="shopWareArenaReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_ARENA_BUY",refreshNoteKey="NOTE_SHOP_ARENA_REFRESH",bindBase=true,pureSpec=false,extraBinds={{"arenaData","history_min_position"}}},
ShopAwakeData={shopTypeKey="SHOP_TYPE_AWAKE",shopTypeId=10,dbReader="shopWareAwakeReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_AWAKE_BUY",refreshNoteKey="NOTE_SHOP_AWAKE_REFRESH",bindBase=false,pureSpec=true},
ShopBingFuData={shopTypeKey="SHOP_TYPE_BINGFU",shopTypeId=23,dbReader="shopWareBingFuReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_BINGFU_BUY",refreshNoteKey="NOTE_SHOP_BINGFU_REFRESH",bindBase=false,pureSpec=true},
ShopBrochureData={shopTypeKey="SHOP_TYPE_BROCHURE",shopTypeId=21,dbReader="shopWareBrochureReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_BROCHURE_BUY",refreshNoteKey="NOTE_SHOP_BROCHURE_REFRESH",bindBase=false,pureSpec=true},
ShopClanCrossServerData={shopTypeKey="SHOP_TYPE_CLAN_CROSS_SERVER",shopTypeId=31,dbReader="shopCrossServerWareClanReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_CLAN_CROSS_SERVER_BUY",refreshNoteKey="NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH",bindBase=true,pureSpec=true,extraBinds={{"legionCrossServerData","_guild_level"}}},
ShopClanData={shopTypeKey="SHOP_TYPE_CLAN",shopTypeId=5,dbReader="shopWareClanReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_CLAN_BUY",refreshNoteKey="NOTE_SHOP_CLAN_REFRESH",bindBase=true,pureSpec=true,extraBinds={{"legionData","_guild_level"}}},
ShopCrossBattleData={shopTypeKey="SHOP_TYPE_CROSSBATTLE",shopTypeId=17,dbReader="shopWareCrossBattleReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_CROSSBATTLE_BUY",refreshNoteKey="NOTE_SHOP_CROSSBATTLE_REFRESH",bindBase=false,pureSpec=true},
ShopDevilCopyData={shopTypeKey="SHOP_TYPE_DEVILCOPY",shopTypeId=25,dbReader="devilCopyWareReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_DEVILCOPY_BUY",refreshNoteKey="NOTE_SHOP_DEVILCOPY_REFRESH",bindBase=false,pureSpec=true},
ShopExchangeData={shopTypeKey="SHOP_TYPE_EXCHANGE",shopTypeId=27,dbReader="shopExchangeReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_EXCHANGE_BUY",refreshNoteKey="NOTE_SHOP_EXCHANGE_REFRESH",bindBase=false,pureSpec=true},
ShopFirstRideData={shopTypeKey="SHOP_TYPE_FIRSTRIDE",shopTypeId=29,dbReader="shopWareFirstRideReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_FIRSTRIDE_BUY",refreshNoteKey="NOTE_FIRSTRIDE_REFRESH",bindBase=false,pureSpec=false,isTimedShop=true,toStringName="ShopFiristRideData"},
ShopGemData={shopTypeKey="SHOP_TYPE_GEM",shopTypeId=22,dbReader="shopWareGemReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_GEM_BUY",refreshNoteKey="NOTE_SHOP_GEM_REFRESH",bindBase=false,pureSpec=true},
ShopGodAnimalData={shopTypeKey="SHOP_TYPE_GOD_ANIMAL",shopTypeId=19,dbReader="shopWareGodAnimalReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_GOD_ANIMAL_BUY",refreshNoteKey="NOTE_SHOP_GOD_ANIMAL_REFRESH",bindBase=false,pureSpec=true},
ShopGodData={shopTypeKey="SHOP_TYPE_GOD",shopTypeId=18,dbReader="shopWareGodReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_GOD_BUY",refreshNoteKey="NOTE_SHOP_GOD_REFRESH",bindBase=true,pureSpec=true,extraBinds={{"godArmCopyData","isLessNumChange"},{"godArmRaffleData","raffle_num_change"}}},
ShopGoldData={shopTypeKey="SHOP_TYPE_GOLD",shopTypeId=8,dbReader="shopWareGoldReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_GOLD_BUY",refreshNoteKey="NOTE_SHOP_GOLD_REFRESH",bindBase=false,pureSpec=true},
ShopHeroLegendData={shopTypeKey="SHOP_TYPE_HERO_LEGEND",shopTypeId=20,dbReader="shopWareHeroLegendReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_HERO_LEGEND_BUY",refreshNoteKey="NOTE_SHOP_HERO_LEGEND_REFRESH",bindBase=true,pureSpec=true},
ShopHonourData={shopTypeKey="SHOP_TYPE_HONOUR",shopTypeId=15,dbReader="shopWareHonourReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_HONOUR_BUY",refreshNoteKey="NOTE_SHOP_HONOUR_REFRESH",bindBase=false,pureSpec=true},
ShopIronGoldData={shopTypeKey="SHOP_TYPE_IRON_GOLD",shopTypeId=35,dbReader="shopWareIronGoldReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_IRON_GOLD_BUY",refreshNoteKey="NOTE_SHOP_IRON_GOLD_REFRESH",bindBase=true,pureSpec=true},
ShopNationalWarData={shopTypeKey="SHOP_TYPE_NATIONALWAR",shopTypeId=26,dbReader="nationalWarWareReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_NATIONALWAR_BUY",refreshNoteKey="NOTE_SHOP_NATIONALWAR_REFRESH",bindBase=false,pureSpec=true},
ShopPetData={shopTypeKey="SHOP_TYPE_PET",shopTypeId=14,dbReader="shopWarePetReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_PET_BUY",refreshNoteKey="NOTE_SHOP_PET_REFRESH",bindBase=false,pureSpec=true},
ShopRenownData={shopTypeKey="SHOP_TYPE_RENOWN",shopTypeId=13,dbReader="shopWareRenownReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_RENOWN_BUY",refreshNoteKey="NOTE_SHOP_RENOWN_REFRESH",bindBase=false,pureSpec=true},
ShopSoaringCopyData={shopTypeKey="SHOP_TYPE_SOARINGCOPY",shopTypeId=30,dbReader="soaringCopyWareReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_SOARINGCOPY_BUY",refreshNoteKey="NOTE_SHOP_SOARINGCOPY_REFRESH",bindBase=false,pureSpec=true},
ShopSoloData={shopTypeKey="SHOP_TYPE_SOLO",shopTypeId=16,dbReader="shopWareSoloReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_SOLO_BUY",refreshNoteKey="NOTE_SHOP_SOLO_REFRESH",bindBase=false,pureSpec=true},
ShopSoulData={shopTypeKey="SHOP_TYPE_SOUL",shopTypeId=3,dbReader="shopSoulWareReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_SOUL_BUY",refreshNoteKey="NOTE_SHOP_SOUL_REFRESH",bindBase=false,pureSpec=true},
ShopSteryData={shopTypeKey="SHOP_TYPE_STERY",shopTypeId=12,dbReader="shopWareSteryReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_STERY_BUY",refreshNoteKey="NOTE_SHOP_STERY_REFRESH",bindBase=false,pureSpec=false,isTimedShop=true},
ShopTowerData={shopTypeKey="SHOP_TYPE_TOWER",shopTypeId=7,dbReader="shopWareTowerReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_SHOP_TOWER_BUY",refreshNoteKey="NOTE_SHOP_TOWER_REFRESH",bindBase=true,pureSpec=true,extraBinds={{"dotaData","normal_max_layer"}}},
ShopUnifyWorldData={shopTypeKey="SHOP_TYPE_UNIFYWORLD",shopTypeId=28,dbReader="shopWareUnifyWorldReader",rpc="CS_SHOP_GETINFO",buyNoteKey="NOTE_UNIFYWORLD_BUY",refreshNoteKey="NOTE_UNIFYWORLD_REFRESH",bindBase=false,pureSpec=false,isTimedShop=true},
ShopWorldBossData={shopTypeKey="SHOP_TYPE_WORLDBOSS",shopTypeId=9,dbReader="shopWareWorldBossReader",rpc=false,buyNoteKey="NOTE_SHOP_WORLDBOSS_BUY",refreshNoteKey="NOTE_SHOP_WORLDBOSS_REFRESH",bindBase=false,pureSpec=true,openSwitchEnums={},checkResult=false},
}
local function _ensureNs(a)
local b=_G
for c in string.gmatch(a,"[^%.]+")do
local d=rawget(b,c)
if type(d)~="table"then d={};rawset(b,c,d)end
b=d
end
return b
end
function ShopRegistry.getSpec(a)
return ShopRegistry.SPECS[a]
end
function ShopRegistry.applySpec(a,b)
local c=assert(ShopRegistry.SPECS[b],"Unknown shop spec: "..tostring(b))
a._shopSpec=c
local d=c.toStringName or b
a.toString=function()return d end
a.getShopType=function(a)
local b=rawget(_G,"g")
local d=type(b)=="table"and((a and a._isTM and b.shopConst_TM)or b.shopConst)or nil
return(type(d)=="table"and d[c.shopTypeKey]~=nil)and d[c.shopTypeKey]or c.shopTypeId
end
if c.bindBase then
local e=c.extraBinds
a.setShopBind=function(b)
if a.super and type(a.super.setShopBind)=="function"then a.super.setShopBind(b)end
if e then
local c=b:_mainData()
for d=1,#e do
local f=c and c[e[d][1]]or nil
if f and type(f.bindSetter)=="function"then f:bindSetter(e[d][2],b.shopRed,b)end
end
end
end
else
a.setShopBind=function()end
end
if c.rpc==false then
a.methodName=function()return nil end
a.methodArgs=function()return{}end
end
if type(c.openSwitchEnums)=="table"then
a.getOpenSwitchEnums=function()
local a={}
for b=1,#c.openSwitchEnums do a[b]=c.openSwitchEnums[b]end
return a
end
end
if c.checkResult~=nil then
local f=c.checkResult
a.check=function()return f end
end
return a
end
function ShopRegistry.applyTimedShopMixin(a,b)
b=b or{}
local c,d,e=b.closeNoteKey,b.openNoteKey,b.resetOnExpire==true
if rawget(a,"isForever")==nil then a.isForever=function()return false end end
local function f(a,b,c)
if type(b)~="table"then
a.open=false
return false
end
if a.shopConfig==nil or c then
a.shopConfig=a:_shopMgr()and a:_shopMgr():findDBShopConfigById(a:getShopType())or nil
end
a.open=b["open"]
if a.open==false then
if c then a:setShopBind()end
return false
end
a.open_time=tonumber(b["open_time"])or 0
a.refresh_time=tonumber(b["refresh_time"])or 0
a.refresh_free_num=tonumber(b["refresh_free_num"])or 0
a.refresh_num=tonumber(b["refresh_num"])or 0
a.refresh_item_num=tonumber(b["refresh_item_num"])or 0
a.goods_key=tonumber(b["goods_key"])or 0
a.shopData=b["va_shop"]
if c then a.free_num=b["free_num"]or 0 end
a.rewardItemsMap=a:getRewardInfo()
a:getShopData()
a:addTimer()
return true
end
a.parseData=function(a,b)f(a,b,true)end
a.addTimer=function(a)if a.open then a:_initCdTimer()end end
a._initCdTimer=function(a)
a:_removeCdTimer()
a._cd_timer=g.timerManager:addTimer(a:getLessTime(),nil,function()a:cdTimeFinished()end,1,nil,nil,0)
end
a.cdTimeFinished=function(a)
a.open=false
if e then a:resetState()end
if c then sendNotification(g.shopConst[c])end
sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)
end
a._removeCdTimer=function(a)
if a._cd_timer then g.timerManager:removeTimer(a._cd_timer);a._cd_timer=nil end
end
a.getSteryData=function(a,b)
if a.open then if b then b()end;return end
g.network:sendMsg(a:methodName(),function(c,d)
a:onSteryData(c,d)
if b then b()end
end,{a:getShopType()})
end
a.onSteryData=function(a,b)
if f(a,b,false)and d then
sendNotification(g.shopConst[d])
end
end
return a
end
function ShopRegistry.buildClass(a)
local b=ShopRegistry.SPECS[a]
if not b then return nil end
local c=ShopRegistry.NAMESPACE_DOT.."."..a
local d=ShopRegistry.NAMESPACE_SLASH.."/"..a
local e=_ensureNs(ShopRegistry.NAMESPACE_DOT)
local f=ShopRegistry._classCache[a]
if f~=nil and(package.loaded["game.gamedata.shopData.BaseShopData"]~=nil or package.loaded["game/gamedata/shopData/BaseShopData"]~=nil)then
package.loaded[c],package.loaded[d]=f,f
rawset(e,a,f)
return f
end
local g=(type(rawget(e,a))=="table"and rawget(e,a))or{}
g._M,g._NAME,g._PACKAGE=g,c,ShopRegistry.NAMESPACE_DOT.."."
ShopRegistry._classCache[a]=g
package.loaded[c],package.loaded[d]=g,g
rawset(e,a,g)
local h=rawget(_G,"g")
if type(h)=="table"and type(h.__loaded)=="table"then
h.__loaded[d]=h.__loaded[d]or 0
h.__loaded[c]=h.__loaded[c]or 0
end
local i=require("game.gamedata.shopData.BaseShopData")
local j=rawget(_G,"seeall")
if type(j)=="function"and type(i.extend_table)=="function"then
j("game.gamedata.shopData.BaseShopData")(g)
elseif type(i.extend_table)=="function"then
i:extend_table(c,g)
end
g._M,g._NAME,g._PACKAGE=g,c,ShopRegistry.NAMESPACE_DOT.."."
ShopRegistry.applySpec(g,a)
if type(package)=="table"and type(package.seeall)=="function"then package.seeall(g)end
return g
end
function ShopRegistry.installPreloads()
local a=_ensureNs(ShopRegistry.NAMESPACE_DOT)
local b=0
for c,d in pairs(ShopRegistry.SPECS)do
if d.pureSpec then
local e=function()return ShopRegistry.buildClass(c)end
package.preload[ShopRegistry.NAMESPACE_DOT.."."..c]=e
package.preload[ShopRegistry.NAMESPACE_SLASH.."/"..c]=e
b=b+1
end
end
local f=getmetatable(a)
if f==nil then
setmetatable(a,{
__index=function(a,b)
return(type(b)=="string"and ShopRegistry.SPECS[b])and require(ShopRegistry.NAMESPACE_DOT.."."..b)or nil
end,
})
elseif not f._shopRegistryInstalled then
local g=f.__index
f._shopRegistryInstalled=true
f.__index=function(a,b)
local c=(type(g)=="function"and g(a,b))or(type(g)=="table"and g[b])or nil
if c~=nil then return c end
return(type(b)=="string"and ShopRegistry.SPECS[b])and require(ShopRegistry.NAMESPACE_DOT.."."..b)or nil
end
setmetatable(a,f)
end
return b
end
rawset(_ensureNs("game.gamedata"),"ShopRegistry",ShopRegistry)
package.loaded["game.gamedata.ShopRegistry"]=ShopRegistry
package.loaded["game/gamedata/ShopRegistry"]=ShopRegistry
return ShopRegistry
