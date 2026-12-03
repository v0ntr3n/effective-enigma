local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/shop/BaseShopBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",1532,"initLayout",2,"_addNoter",3481,"_removeNoter",2824,"_updateHasNum",2,"getBuyTimes",7219,"getBuyNums",7551,"getHasPrice",7825,"getPriceStatus",3869,"getPrice",6382,"getVipPrice",5948,"shopBuyByNum",7665,"dispose",1554,"getName",207) end)
_R("game/modules/shop/BaseShopPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",944)
function panelReady(a)super.panelReady(a)end
function playShopSound(a)
local b=g.shopManager:findDBShopConfigById(a.panel.proxy.shopType).sound_id
if(b)then
a.soundId=AudioEngine.playEffectByID(b)
end
end
_B(_M,"removeShopSound",2585)
function dispose(a)a:removeShopSound()super.dispose(a)end
_B(_M,"getName",207) end)
_R("game/modules/shop/BaseShopProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)
ShopCommonQuickItem=_RM"shop.components.item.ShopCommonQuickItem"
shopType=nil
bindableData=nil
currentItem=nil
tipRewardItem=nil
isShowTip=nil
isShowRewardTip=nil
_ins=nil
select=nil
_B(_M,"ins",1867)
function ctor(a)
super.ctor(a)
a.isShowTip=false
a.isShowRewardTip=false
a.isShowBuyTip=false
a.select=false
a.selectedHerosMap={}
a.selectedItemsMap={}
a.selectedCommonItemsMap={}
a.sort_id=0
regNotification(g.noteConst.NOYR_CLEAR_CHECK_DATA,a.resetCommonQuickBuyData,a)
end
function resetCommonQuickBuyData(a)a.selectedCommonItemsMap={}a:readCommonQuickBuyData()end
function readCommonQuickBuyData(a)
local b=a.bindableData.normal_auto_buy or{}
for c,d in ipairs(b)do
local e,f,g=d[1],d[2],d[3]
local h=a.ShopCommonQuickItem:new()
a.sort_id=c
local i=a.bindableData.shopItemsMap[f]
if(i)then
h:setData(f,g,a.sort_id,i)
a.selectedCommonItemsMap[i["gid"]]=h
end
end
end
function getNormalAutoBuyGoldLimit(a)
local b=a.bindableData.normal_auto_buy_gold_limit
if b>0 then
return b
else
return 100
end
end
function setNormalAutoBuyGoldLimit(a,b)a.bindableData.normal_auto_buy_gold_limit=b end
function pushCommonItemInMap(a,b)
a.sort_id=a.sort_id+1
b.sort_id=a.sort_id
a.selectedCommonItemsMap[b.gid]=b
end
function popCommonItemFromMap(a,b)a.selectedCommonItemsMap[b.gid]=nil end
function readQuickBuyData(a)
local b=a.bindableData.quick_buy_item or{}
local c=a.bindableData.quick_buy_hero or{}
for d,e in ipairs(b)do
local f=g.itemFactory:getRecord(e)
a.selectedItemsMap[e]=f
end
for h,i in ipairs(c)do
local j=g.databaseManager.heroReader:getRowById(i)
a.selectedHerosMap[i]=j
end
end
function essentialData(a)
return{g.mainData.userdata,g.mainData.bagData,g.mainData.legionData,g.mainData.arenaData,g.mainData.dotaData,g.mainData.rebelData,
g.mainData.godArmCopyData,g.mainData.godArmRaffleData,g.mainData.heroLegendBookData,a.bindableData}
end
function getItemsData(a)
local b={}
local c=g.mainData.userdata.level
for d,e in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do
if c>=(e.dbShopItem.client_show_limit or 0)then
table.insert(b,e)
end
end
a:sortGoodData(b)
return b
end
function getGidItemsMap(a)
local b={}
local c=g.mainData.userdata.level
for d,e in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do
if c>=(e.dbShopItem.client_show_limit or 0)then
b[e["gid"]]=e
end
end
return b
end
function sortGoodData(a,b)
table.sort(b,function(a,b)
local c=a:isNeed()
local d=b:isNeed()
if c==true and d==false then
return true
elseif c==false and d==true then
return false
end
if a.dbShopItem.item_sort_id~=b.dbShopItem.item_sort_id then
return a.dbShopItem.item_sort_id<b.dbShopItem.item_sort_id
end
end
)
end
function getRewardData(a)
local b={}
local c=g.mainData.userdata.level
for d,e in ipairs(a:getDataByMap(a.bindableData.rewardItemsMap))do
if c>=(e.dbShopItem.show_limit or 0)then
table.insert(b,e)
end
end
a:sortData(b)
for f,h in ipairs(b)do
if h:isCanReward()==false then
a.tipRewardItem=h
break
end
end
return b
end
function sortData(a,b)
table.sort(b,function(a,b)
local c=a:IsCanBuy()
local d=b:IsCanBuy()
if c==true and d==false then
return true
elseif c==false and d==true then
return false
end
local e=a:isCanReward()
local f=b:isCanReward()
if e==true and f==false then
return true
elseif e==false and f==true then
return false
end
if a.dbShopItem.item_sort_id~=b.dbShopItem.item_sort_id then
return a.dbShopItem.item_sort_id<b.dbShopItem.item_sort_id
end
end
)
end
function getDataByMap(a,b)
local c={}
for d,e in ipairsByKey(toarray(b))do
table.insert(c,e)
end
return c
end
function checkFormationAndAwake(a)
if a.bindableData.shopItemsMap==nil then return end
for b,c in pairs(a.bindableData.shopItemsMap)do
local d,e=a:checkOnFormation(c)
if d==true then
if c:IsCanBuy()==false then return end
if c.item_type==g.priceTypeConst.ITEM then
if e==g.itemConsts.ITEM_TYPE_PET_FRAGMENT or e==g.itemConsts.ITEM_TYPE_PET then
return g.shopConst.TIP_TYPE3
elseif e==g.itemConsts.ITEM_TYPE_GOD_ANIMAL or e==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
return g.shopConst.TIP_TYPE4
elseif e==g.itemConsts.ITEM_TYPE_BROCHURE or e==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
return g.shopConst.TIP_TYPE5
elseif e==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
return g.shopConst.TIP_TYPE1
end
else
return g.shopConst.TIP_TYPE1
end
end
if a:checkAwake(c)==true then
if c:IsCanBuy()==false then return end
return g.shopConst.TIP_TYPE2
end
end
return nil
end
function checkOnFormation(a,b)
local c=b.item_type
local d
if c==g.priceTypeConst.ITEM then
local e=b.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
d=g.databaseManager.heroFragmentInfoReader:getRowById(e).composit_hero_id
return g.mainData.heroFormationData:isHaveHero(d),g.itemConsts.ITEM_TYPE_HEROFRAGMENT
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_PET then
d=e
return g.mainData.heroFormationData:isHaveItem(d),g.itemConsts.ITEM_TYPE_PET
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
d=g.databaseManager.petFragmentInfoReader:getRowById(e).composit_id
return g.mainData.heroFormationData:isHaveItem(d),g.itemConsts.ITEM_TYPE_PET_FRAGMENT
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
d=e
local f=g.mainData.heroFormationData:getGodAnimalData()
if f and next(f)then
for h,i in pairs(f)do
if i["dbItem"]["id"]==d then
return true,g.itemConsts.ITEM_TYPE_GOD_ANIMAL
end
end
end
return false,g.itemConsts.ITEM_TYPE_GOD_ANIMAL
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
d=g.databaseManager.godAnimalFragmentInfoReader:getRowById(e).composit_id
local j=g.mainData.heroFormationData:getGodAnimalData()
if j and next(j)then
for k,l in pairs(j)do
if l["dbItem"]["id"]==d then
return true,g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
end
end
end
return false,g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_BROCHURE then
d=e
return g.mainData.heroFormationData:isHaveBrochure(d),g.itemConsts.ITEM_TYPE_BROCHURE
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
d=g.databaseManager.brochureFragmentInfoReader:getRowById(e).composit_id
return g.mainData.heroFormationData:isHaveBrochure(d),g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT
else
return false
end
elseif c==g.priceTypeConst.HERO then
d=b.rewardFormat[2]
return g.mainData.heroFormationData:isHaveHero(d)
end
end
function checkAwake(a,b)
local c=b.item_type
local d
if c==g.priceTypeConst.ITEM then
local e=b.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
d=g.databaseManager.awakeFragmentInfoReader:getRowById(e).composit_id
elseif g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_AWAKE then
d=e
end
return g.mainData.heroFormationData:isNeedAwake(d)
end
return false
end
function multiRefresh(a,b,c)
g.network:sendMsg("shop.multiRefresh",function(d,e)a:onMultiRefresh(d,e,b,c)end,{a.shopType})
end
function onMultiRefresh(a,b,c,d,e)
if b["ret"]=="ok"then
a.bindableData.is_multi=true
for f,h in pairs(b["cos_type"])do
if f==g.shopConst.SHOP_REFRESH_TYPE_FREE then
a.bindableData.refresh_free_num=a.bindableData.refresh_free_num+h
elseif f==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
a.bindableData.refresh_item_num=a.bindableData.refresh_item_num+h
elseif f==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
a.bindableData.refresh_num=a.bindableData.refresh_num+h
elseif f==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE then
a.bindableData:checkFreeTimer()
a.bindableData.free_num=a.bindableData.free_num-h
end
end
g.spendManager:spendByInfo(d,e)
a.bindableData:updateData(b["va_shop"],b["goods_key"])
sendNotification(a:getNoteCommandRefresh(),{refreshType="multi"})
end
end
function refreshMethodName(a)return g.netConst.CS_SHOP_REFRESH end
function refreshShopList(a)
g.network:sendMsg(a:refreshMethodName(),function(b,c)a:onRefreshData(b,c)end,{a.shopType})
end
function onRefreshData(a,b,c)
if b["ret"]=="time"then
Logger.showTrace("自动刷新")
a.bindableData:updateData(b["va_shop"],b["goods_key"])
sendNotification(a:getNoteCommandRefresh(),{refreshType="auto"})
elseif b["ret"]=="ok"then
a.bindableData.is_multi=false
local d=b["cos_type"]
if d==g.shopConst.SHOP_REFRESH_TYPE_FREE then
a.bindableData.refresh_free_num=a.bindableData.refresh_free_num+1
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
a.bindableData.refresh_item_num=a.bindableData.refresh_item_num+1
elseif d==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
a.bindableData.refresh_num=a.bindableData.refresh_num+1
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE then
a.bindableData:checkFreeTimer()
a.bindableData.free_num=a.bindableData.free_num-1
end
a.bindableData:updateData(b["va_shop"],b["goods_key"])
sendNotification(a:getNoteCommandRefresh(),{refreshType="ok",type=d})
end
end
function getRefreshItemStatus(a)
local b=g.shopManager:findDBShopConfigById(a.shopType)
local c=b.refresh_item_id_num
local d,e,f,h
if#c>0 then
d=c[1]
f=tonumber(c[2])
h=g.mainData.bagData:getNumByTempId(d)
e=(h>=f)
return e,h
end
return false,0
end
function getRefreshNum(a)
return a.bindableData:getRefreshMaxNum()-a.bindableData.refresh_item_num-a.bindableData.refresh_num
end
function getRefreshMaxNum(a)return a.bindableData:getRefreshMaxNum()end
function getConstFreeTimes(a)return a.bindableData:getConstFreeTimes()end
function getFreeTimes(a)return a.bindableData:getFreeTimes()end
function checkRefreshNum(a)return a.bindableData:checkRefreshNum()end
function getFreeNum(a)return a.bindableData.free_num or 0 end
function buyMethodName(a)return g.netConst.CS_SHOP_BUY end
function shopBuy(a,b,c,d,e)
if not a.currentItem:checkMoney(d)then return end
local f=a.currentItem.rewardFormat
if g.mainData.bagData:bagIsFullByBagReward({{f[1],f[2],f[3]*d}})then return end
local h=e or a.bindableData.goods_key
local i=CCDirector:getCurrentTime()
g.network:sendMsg(a:buyMethodName(),function(b,c)
a:onBuyData(b,c)end,{a.shopType,h,b,c,d})
end
function onBuyData(a,b,c)
if b["ret"]=="ok"then
if a.getGuideName then g.guideManager:register(a)end
a.currentItem:updateStatus(c[5])
a.bindableData:checkRedPoint()
if b["arr_del_hid"]then
g.mainData.herosData:delHeroInfo(b["arr_del_hid"])
end
sendNotification(a:getNoteCommandBuy(),{buyNum=c[5]})
elseif b["ret"]=="time"then
sendNotification(a:getNoteCommandBuy(),{buyNum=c[5],ret="auto"})
a.bindableData:updateData(b["va_shop"],b["goods_key"])
sendNotification(a:getNoteCommandRefresh(),{refreshType="auto"})
elseif b["ret"]=="check"then
sendNotification(a:getNoteCommandBuy(),{buyNum=c[5],ret="check"})
end
end
function useMethodName(a)return g.netConst.CS_SHOP_USE end
function shopUse(a,b,c,d)
g.network:sendMsg(a:useMethodName(),function(b,c)a:onUseData(b,c,d)end,{b,c})
end
function onUseData(a,b,c,d)
for e,f in pairs(b)do
if"item"==e or"treasure_fragment"==e then
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.util:parseDropsToTable(b))
break
elseif"hero"==e then
g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,g.util:parseDropsToTable(b))
break
else
if"execution"==e or"energy"==e then
AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
end
g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(b),true)
break
end
end
sendNotification(g.shopConst.NOTE_SHOP_USE)
if d then d()end
end
local SHOP_NOTE_SPECS={
{"SHOP_TYPE_ARENA","NOTE_SHOP_ARENA_BUY","NOTE_SHOP_ARENA_REFRESH"},
{"SHOP_TYPE_SOUL","NOTE_SHOP_SOUL_BUY","NOTE_SHOP_SOUL_REFRESH"},
{"SHOP_TYPE_TOWER","NOTE_SHOP_TOWER_BUY","NOTE_SHOP_TOWER_REFRESH"},
{"SHOP_TYPE_GOLD","NOTE_SHOP_GOLD_BUY","NOTE_SHOP_GOLD_REFRESH"},
{"SHOP_TYPE_CLAN","NOTE_SHOP_CLAN_BUY","NOTE_SHOP_CLAN_REFRESH"},
{"SHOP_TYPE_CLAN_CROSS_SERVER","NOTE_SHOP_CLAN_CROSS_SERVER_BUY","NOTE_SHOP_CROSS_SERVER_CLAN_REFRESH"},
{"SHOP_TYPE_WORLDBOSS","NOTE_SHOP_WORLDBOSS_BUY","NOTE_SHOP_WORLDBOSS_REFRESH"},
{"SHOP_TYPE_AWAKE","NOTE_SHOP_AWAKE_BUY","NOTE_SHOP_AWAKE_REFRESH"},
{"SHOP_TYPE_STERY","NOTE_SHOP_STERY_BUY","NOTE_SHOP_STERY_REFRESH"},
{"SHOP_TYPE_RENOWN","NOTE_SHOP_RENOWN_BUY","NOTE_SHOP_RENOWN_REFRESH"},
{"SHOP_TYPE_PET","NOTE_SHOP_PET_BUY","NOTE_SHOP_PET_REFRESH"},
{"SHOP_TYPE_HONOUR","NOTE_SHOP_HONOUR_BUY","NOTE_SHOP_HONOUR_REFRESH"},
{"SHOP_TYPE_SOLO","NOTE_SHOP_SOLO_BUY","NOTE_SHOP_SOLO_REFRESH"},
{"SHOP_TYPE_CROSSBATTLE","NOTE_SHOP_CROSSBATTLE_BUY","NOTE_SHOP_CROSSBATTLE_REFRESH"},
{"SHOP_TYPE_GOD","NOTE_SHOP_GOD_BUY","NOTE_SHOP_GOD_REFRESH"},
{"SHOP_TYPE_GOD_ANIMAL","NOTE_SHOP_GOD_ANIMAL_BUY","NOTE_SHOP_GOD_ANIMAL_REFRESH"},
{"SHOP_TYPE_HERO_LEGEND","NOTE_SHOP_HERO_LEGEND_BUY","NOTE_SHOP_HERO_LEGEND_REFRESH"},
{"SHOP_TYPE_BROCHURE","NOTE_SHOP_BROCHURE_BUY","NOTE_SHOP_BROCHURE_REFRESH"},
{"SHOP_TYPE_BINGFU","NOTE_SHOP_BINGFU_BUY","NOTE_SHOP_BINGFU_REFRESH"},
{"SHOP_TYPE_GEM","NOTE_SHOP_GEM_BUY","NOTE_SHOP_GEM_REFRESH"},
{"SHOP_TYPE_CLASSICSWAR","NOTE_SHOP_CLASSICS_WAR_BUY",nil},
{"SHOP_TYPE_DEVILCOPY","NOTE_SHOP_DEVILCOPY_BUY","NOTE_SHOP_DEVILCOPY_REFRESH"},
{"SHOP_TYPE_NATIONALWAR","NOTE_SHOP_NATIONALWAR_BUY","NOTE_SHOP_NATIONALWAR_REFRESH"},
{"SHOP_TYPE_EXCHANGE","NOTE_SHOP_EXCHANGE_BUY","NOTE_SHOP_EXCHANGE_REFRESH"},
{"SHOP_TYPE_UNIFYWORLD","NOTE_UNIFYWORLD_BUY","NOTE_UNIFYWORLD_REFRESH"},
{"SHOP_TYPE_FIRSTRIDE","NOTE_FIRSTRIDE_BUY","NOTE_FIRSTRIDE_REFRESH"},
{"SHOP_TYPE_SOARINGCOPY","NOTE_SHOP_SOARINGCOPY_BUY","NOTE_SHOP_SOARINGCOPY_REFRESH"},
{"SHOP_TYPE_IRON_GOLD","NOTE_SHOP_IRON_GOLD_BUY","NOTE_SHOP_IRON_GOLD_REFRESH"},
}
local function lookupShopNoteByCol(a,b)
local c=g.shopConst
for d=1,#SHOP_NOTE_SPECS do
local e=SHOP_NOTE_SPECS[d]
if a==c[e[1]]then
return e[b]and c[e[b]]or nil
end
end
return nil
end
function getNoteCommandBuy(a)return lookupShopNoteByCol(a.shopType,2)end
function getNoteCommandRefresh(a)return lookupShopNoteByCol(a.shopType,3)end
function getBagAutoGoods(a)return g.mainData.bagData:getGarbageGoods()end
function clearShowTip(a)
a.bindableData.isAutoRefresh=false
sendNotification(g.shopConst.NOTE_SHOP_NEW_TIP,{type=a.shopType,isShow=false})
end
function setFlag(a,b)a.bindableData.isFlag=b end
function getListGoods(a)
local b=g.shopManager:getDBShopItems(a.shopType)
local c={}
local d={}
for e,f in pairs(b:getAllIds())do
local h=b:getRowById(f)
local i=h["item_id_num"][1][1]
local j=h["item_id_num"][1][2]
if i==g.priceTypeConst.ITEM then
if d[j]==nil then d[j]=true end
elseif i==g.priceTypeConst.HERO then
if c[j]==nil then c[j]=true end
end
end
return d,c
end
function pushItemInMap(a,b,c)
if c==1 then
a.selectedHerosMap[b.id]=b
elseif c==2 then
a.selectedItemsMap[b.id]=b
end
end
function popItemFromMap(a,b,c)
if c==1 then
a.selectedHerosMap[b.id]=nil
elseif c==2 then
a.selectedItemsMap[b.id]=nil
end
end
function selectedDataByType(a,b,c)
local d=nil
local e=nil
if c==1 then
d=a.selectedHerosMap
e=function(b)a:sortShopHero(b)end
elseif c==2 then
d=a.selectedItemsMap
if g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_AWAKE
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then
e=function(b)a:sortShopHeroFragment(b)end
elseif g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_PET
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_PET_FRAGMENT
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_BROCHURE
or g.itemFactory:getItemTypeByTid(b[1].data["id"])==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT
then
e=function(b)a:sortShopPet(b)end
else
e=function(b)a:sortShop(b)end
end
end
e(b)
local f={}
local h={}
for i=#b,1,-1 do
if d[b[i].data["id"]]then
table.insert(h,b[i])
table.remove(b,i)
end
end
e(h)
for j,k in ipairs(h)do
table.insert(f,k)
end
for l,m in ipairs(b)do
table.insert(f,m)
end
return f
end
function getCommonData(a,b)
local c=a.selectedCommonItemsMap
local d={}
local e={}
for f,g in ipairs(b)do
local h=c[g["gid"]]
if h then
if(g:isActivate())then
table.insert(d,h)
else
c[g["gid"]]=nil
end
else
if(g:isActivate())then
local i=a.ShopCommonQuickItem:new()
i:setData(g["dbShopItemId"],1,0,g)
table.insert(e,i)
end
end
end
local j=function(b)a:sortCommon(b)end
j(d)
for k,l in ipairs(e)do
table.insert(d,l)
end
return d
end
function sortCommon(a,b)
table.sort(b,function(a,b)
if a.sort_id~=b.sort_id then
return a.sort_id<b.sort_id
end
end)
end
function getDataByTag(a,b)
local c,d=a:getListGoods()
local e={}
if a.shopType==g.shopConst.SHOP_TYPE_SOUL then
if b==1 then
for f,h in pairs(d)do
local i=g.databaseManager.heroReader:getRowById(f)
local j=g.mainData.heroFormationData:isHaveHero(f)
table.insert(e,{type=1,data=i,is_have=j})
end
return a:selectedDataByType(e,1)
elseif b==2 then
for k,l in pairs(c)do
local m=g.itemFactory:getRecord(k)
if g.itemFactory:getItemTypeByTid(k)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
local n=g.databaseManager.heroFragmentInfoReader:getRowById(k).composit_hero_id
local o=g.mainData.heroFormationData:isHaveHero(n)
table.insert(e,{type=2,data=m,is_have=o})
end
end
return a:selectedDataByType(e,2)
elseif b==3 then
for p,q in pairs(c)do
local r=g.itemFactory:getRecord(p)
if g.itemFactory:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
table.insert(e,{type=2,data=r})
end
end
return a:selectedDataByType(e,2)
end
elseif a.shopType==g.shopConst.SHOP_TYPE_AWAKE then
if b==1 then
for s,t in pairs(c)do
local u=g.itemFactory:getRecord(s)
if g.itemFactory:getItemTypeByTid(s)==g.itemConsts.ITEM_TYPE_AWAKE then
local v=g.mainData.heroFormationData:isNeedAwake(s)
table.insert(e,{type=2,data=u,is_have=v})
end
end
return a:selectedDataByType(e,2)
elseif b==2 then
for w,x in pairs(c)do
local y=g.itemFactory:getRecord(w)
if g.itemFactory:getItemTypeByTid(w)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
local z=g.databaseManager.awakeFragmentInfoReader:getRowById(w).composit_id
local A=g.mainData.heroFormationData:isNeedAwake(z)
table.insert(e,{type=2,data=y,is_have=A})
end
end
return a:selectedDataByType(e,2)
elseif b==3 then
for B,C in pairs(c)do
local D=g.itemFactory:getRecord(B)
if g.itemFactory:getItemTypeByTid(B)~=g.itemConsts.ITEM_TYPE_AWAKE and
g.itemFactory:getItemTypeByTid(B)~=g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
table.insert(e,{type=2,data=D})
end
end
return a:selectedDataByType(e,2)
end
elseif a.shopType==g.shopConst.SHOP_TYPE_PET then
if b==1 then
for E,F in pairs(c)do
local G=g.itemFactory:getRecord(E)
if g.itemFactory:getItemTypeByTid(E)==g.itemConsts.ITEM_TYPE_PET then
local H=g.mainData.heroFormationData:isHaveItem(E)
table.insert(e,{type=2,data=G,is_have=H})
end
end
return a:selectedDataByType(e,2)
elseif b==2 then
for I,J in pairs(c)do
local K=g.itemFactory:getRecord(I)
if g.itemFactory:getItemTypeByTid(I)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
local L=g.databaseManager.petFragmentInfoReader:getRowById(I).composit_id
local M=g.mainData.heroFormationData:isHaveItem(L)
table.insert(e,{type=2,data=K,is_have=M})
end
end
return a:selectedDataByType(e,2)
elseif b==3 then
for N,O in pairs(c)do
local P=g.itemFactory:getRecord(N)
if g.itemFactory:getItemTypeByTid(N)~=g.itemConsts.ITEM_TYPE_PET and
g.itemFactory:getItemTypeByTid(N)~=g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
table.insert(e,{type=2,data=P})
end
end
return a:selectedDataByType(e,2)
end
elseif a.shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
if b==1 then
for Q,R in pairs(c)do
local S=g.itemFactory:getRecord(Q)
if g.itemFactory:getItemTypeByTid(Q)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
local T=g.databaseManager.godAnimalFragmentInfoReader:getRowById(Q).composit_id
local U=false
local V=g.mainData.heroFormationData:getGodAnimalData()
if V and next(V)then
for W,X in pairs(V)do
if X["dbItem"]["id"]==T then
U=true
end
end
end
table.insert(e,{type=2,data=S,is_have=U})
end
end
return a:selectedDataByType(e,2)
elseif b==2 then
for Y,Z in pairs(c)do
local aa=g.itemFactory:getRecord(Y)
if g.itemFactory:getItemTypeByTid(Y)~=g.itemConsts.ITEM_TYPE_GOD_ANIMAL and
g.itemFactory:getItemTypeByTid(Y)~=g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
table.insert(e,{type=2,data=aa})
end
end
return a:selectedDataByType(e,2)
end
elseif a.shopType==g.shopConst.SHOP_TYPE_BROCHURE then
if b==1 then
for ab,ac in pairs(c)do
local ad=g.itemFactory:getRecord(ab)
if g.itemFactory:getItemTypeByTid(ab)==g.itemConsts.ITEM_TYPE_BROCHURE then
local ae=g.mainData.heroFormationData:isHaveBrochure(ab)
table.insert(e,{type=2,data=ad,is_have=ae})
end
end
return a:selectedDataByType(e,2)
elseif b==2 then
for af,ag in pairs(c)do
local ah=g.itemFactory:getRecord(af)
if g.itemFactory:getItemTypeByTid(af)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local ai=g.databaseManager.brochureFragmentInfoReader:getRowById(af).composit_id
local aj=g.mainData.heroFormationData:isHaveBrochure(ai)
table.insert(e,{type=2,data=ah,is_have=aj})
end
end
return a:selectedDataByType(e,2)
elseif b==3 then
for ak,al in pairs(c)do
local am=g.itemFactory:getRecord(ak)
if g.itemFactory:getItemTypeByTid(ak)~=g.itemConsts.ITEM_TYPE_BROCHURE and
g.itemFactory:getItemTypeByTid(ak)~=g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
table.insert(e,{type=2,data=am})
end
end
return a:selectedDataByType(e,2)
end
elseif a.shopType==g.shopConst.SHOP_TYPE_GEM then
if b==1 then
for an,ao in pairs(c)do
local ap=g.itemFactory:getRecord(an)
if g.itemFactory:getItemTypeByTid(an)==g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT then
table.insert(e,{type=2,data=ap})
end
end
return a:selectedDataByType(e,2)
elseif b==2 then
for aq,ar in pairs(c)do
local as=g.itemFactory:getRecord(aq)
if g.itemFactory:getItemTypeByTid(aq)==g.itemConsts.ITEM_TYPE_GEM then
table.insert(e,{type=2,data=as})
end
end
return a:selectedDataByType(e,2)
elseif b==3 then
for at,au in pairs(c)do
local av=g.itemFactory:getRecord(at)
if g.itemFactory:getItemTypeByTid(at)~=g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT and
g.itemFactory:getItemTypeByTid(at)~=g.itemConsts.ITEM_TYPE_GEM then
table.insert(e,{type=2,data=av})
end
end
return a:selectedDataByType(e,2)
end
elseif a.shopType==g.shopConst.SHOP_TYPE_BINGFU then
if b==1 then
for aw,ax in pairs(c)do
local ay=g.itemFactory:getRecord(aw)
if g.itemFactory:getItemTypeByTid(aw)==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT then
local az=g.databaseManager.bingFuFragmentInfoReader:getRowById(aw).composit_id
local aA=g.mainData.heroFormationData:isHaveBingFu(az)
table.insert(e,{type=2,data=ay,is_have=aA})
end
end
return a:selectedDataByType(e,2)
elseif b==2 then
for aB,aC in pairs(c)do
local aD=g.itemFactory:getRecord(aB)
if g.itemFactory:getItemTypeByTid(aB)~=g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT then
table.insert(e,{type=2,data=aD})
end
end
return a:selectedDataByType(e,2)
end
end
end
local function sortShopTargets(a,b,c)
table.sort(a,function(a,d)
if b=="nil"then
local e,f=a.is_have,d.is_have
if e and f==nil then return true elseif e==nil and f then return false end
elseif b=="bool"then
local g,h=a.is_have,d.is_have
if g and h==false then return true elseif g==false and h then return false end
end
local i,j=a.data[c],d.data[c]
if i~=j then
return i>j
end
if a.data.id~=d.data.id then
return a.data.id<d.data.id
end
end)
end
function sortShop(a,b)sortShopTargets(b,nil,"quality")end
function sortShopHero(a,b)sortShopTargets(b,"nil","init_quality")end
function sortShopHeroFragment(a,b)sortShopTargets(b,"nil","quality")end
function sortShopPet(a,b)sortShopTargets(b,"bool","quality")end
function quickBuy(a,b,c,d)
local e={}
local f={}
for h,i in pairs(a.selectedItemsMap)do
table.insert(e,h)
end
for j,k in pairs(a.selectedHerosMap)do
table.insert(f,j)
end
g.network:sendMsg("shop.quickBuy",function(b,c)a:onQuickBuy(b,c)end,{
a.shopType,e,f,b,c,d})
end
function onQuickBuy(a,b,c)
if b then
local d={}
local e=0
for f,h in pairs(b["costType"])do
if f==g.shopConst.SHOP_REFRESH_TYPE_FREE then
a.bindableData.refresh_free_num=a.bindableData.refresh_free_num+h
elseif f==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
e=h
a.bindableData.refresh_item_num=a.bindableData.refresh_item_num+h
elseif f==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
a.bindableData.refresh_num=a.bindableData.refresh_num+h
elseif f==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE then
a.bindableData:checkFreeTimer()
a.bindableData.free_num=a.bindableData.free_num-h
end
end
local i=b["refreshNum"]
if i>0 then
a.bindableData.is_multi=false
end
a.bindableData:updateDataAll(b["va_shop"],b["goods_key"])
local j=b["cost"]["resource"]
if j then
for k,l in pairs(j)do
local m={tonumber(k),0,l}
g.costManager:spend(m)
table.insert(d,m)
end
end
local n=b["cost"]["gold"]
if n~=0 then
local o={g.priceTypeConst.GOLD,0,n}
g.costManager:spend(o)
table.insert(d,o)
end
if e~=0 then
local p=g.shopManager:findDBShopConfigById(a.shopType).refresh_item_id_num[1]
table.insert(d,{g.priceTypeConst.ITEM,p,e})
end
local q={}
for r,s in pairs(b["reward"])do
local t=tonumber(r)
for u,v in pairs(s)do
if t==5 then
for w=1,v do
table.insert(q,{t,tonumber(u),1})
end
else
table.insert(q,{t,tonumber(u),v})
end
end
end
sendNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,{refreshNum=i,costTb=d,reward=q})
sendNotification(a:getNoteCommandRefresh(),{refreshType="auto"})
end
end
function getCommonQuickTb(a)
local b={}
for c,d in pairs(a.selectedCommonItemsMap)do
table.insert(b,d)
end
local e=function(b)a:sortCommon(b)end
e(b)
local f={}
for g,h in ipairs(b)do
table.insert(f,{h["gid"],h["dbShopItemId"],h["selecte_num"]})
end
return f
end
function quickCommonBuy(a,b)
local c=a:getCommonQuickTb()
local d=a:getNormalAutoBuyGoldLimit()
g.network:sendMsg("shop.normalShopAutoBuy",function(c,d)a:onQuickCommonBuy(c,d,b)end,
{a.shopType,c,d})
end
function onQuickCommonBuy(a,b,c,d)
local e={}
local f={}
local h={}
local i=a:getGidItemsMap()
for j,k in ipairs(b)do
local l,m=k[1],k[2]
local n=i[tonumber(l)]
local o=n:updateStatus(m)
table.insert(f,o)
table.insert(e,{n["rewardFormat"][1],n["rewardFormat"][2],m*n["rewardFormat"][3]})
local p=n:getCostItemMap()
for q,r in pairs(p)do
h[q]=(h[q]or 0)+r*m
end
end
if d then
d()
end
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.shopCommonQuickResultPanel,{costRes=f,reward=e,costItem=h})
end
function getCommomQuickCost(a)
local b={}
local c={}
for d,e in pairs(a.selectedCommonItemsMap)do
local f=e["shop_item"]
if f:getCanBuyNum()~=0 then
local g=e["selecte_num"]
local h=f:getCostMoney(g)
table.insert(b,h)
local i=f:getCostItemMap()
for j,k in pairs(i)do
c[j]=(c[j]or 0)+k*g
end
end
end
return{costRes=b,costItem=c}
end end end,true)
_R("game/modules/shop/BaseShopView",function(...) module(...,_SU"BaseUI",_PS)
alert=_RU"Alert"
UserPriceDataInfoItem=_RU"UserPriceDataInfoItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopItemUI=_RM"shop.components.shopCell.ShopItemUI"
TemplateItem=_RS"item.TemplateItem"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TabButtonList=_RU"TabButtonList"
ConsoleProxy=_RM("console.ConsoleProxy"):ins()
HEROHEADEFFECT="MagicEffect/touxiangkuang_up"
shopFlag=nil
rewardFlag=nil
_shopConfig=nil
currentSelect=nil
currentGold=nil
coin_type=nil
coin_txt=nil
proxy=nil
guideListViewTouch=nil
_B(_M,"createInstance",239)
function ctor(a,b)
super.ctor(a,b)
a.shopFlag=true
a.rewardFlag=true
a._close=b.closeCb
a._flag=b.flag
a.guideListViewTouch=true
end
_B(_M,"check",2)
function init(a)
a:loadEffect()
a:_addNoter()
a:_initTitle()
a:_initTimer()
a:_initListView()
a:_initButtons()
a:_initRefresh()
a:_initFree()
a:_initBar()
a:checkRedPoint()
if a._flag then
a:listViewDelay()
end
a.proxy:setFlag(true)
end
function loadEffect(a)g.assetManager:loadRes(HEROHEADEFFECT)end
function unloadEffect(a)g.assetManager:removeRes(HEROHEADEFFECT)end
function _initShopConfig(a)
a._shopConfig=g.shopManager:findDBShopConfigById(a.proxy.shopType)
end
function _initTimer(a)
a.img_talk:setVisible(false)
local b=g.databaseManager.currentConfigReader:getConfig()["copy_interval"]
local c=nil
c=function()a:_onTimer()g.util:performWithDelay(a,c,b)end
g.util:performWithDelay(a,c,b)
end
function _onTimer(a)
a.img_talk:setVisible(true)
local b=function()a.img_talk:setVisible(false)end
g.util:performWithDelay(a,b,3)
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_Panel")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refresh_x=a.panel_refresh:getPositionX()
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_reward=a.panel:getUIByName("ListView_reward")
a.button_five=a.panel:getUIByName("Button_five")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.panel_free=a.panel:getUIByName("Panel_free")
a.lb_autoDes=a.panel:getUIByName("Label_autoDes")
a.lb_freeNum=a.panel:getUIByName("Label_freeNum")
a.lb_lessTimer=a.panel:getUIByName("Label_count_down")
a.panel_choose=a.panel:getUIByName("Panel_choose")
a.img_bg_select=a.panel:getUIByName("Image_bgSelect")
a.img_select=a.panel:getUIByName("Image_select")
a.bt_shop:setTag(g.shopConst.BT_SHOP)
a.bt_reward:setTag(g.shopConst.BT_REWARD)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
function _startMotion(a,b,c)
if c==nil then c=0.03 end
b:setTouchMovedEnabled(false)
local function d()
b:setTouchMovedEnabled(true)
a:checkMovedEnabledOfGuide(b)
end
g.motionManager:showItemsByStep(b:getShowAllCell(),d,c)
end
function setMovedEnabledOfGuide(a,b)a.guideListViewTouch=b end
function checkMovedEnabledOfGuide(a,b)b:setTouchMovedEnabled(a.guideListViewTouch)end
function _initTitle(a)
a.img_title:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,a._shopConfig.title_word))
a.lb_talk:setText(a._shopConfig.talk)
local b=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._shopConfig.picture_id)
a.img_pic:loadTexture(b.url)
local c=a.img_pic:getContentSize()
a.img_pic:setTextureRect(CCRect(b.x,0,c.width-b.x,c.height-b.y))
a.img_pic:setScaleX(b.scaleX)
a.img_pic:setScaleY(b.scaleY)
end
_B(_M,"_initListView",6636)
function cellCreater1(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=a.ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater2(a,b,c)
local d=a._listViewAdapterReward:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=a.ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function listViewDelay(a)
local b=a.proxy:getItemsData()
local c=a.proxy:getRewardData()
if#b>0 then
a.shopFlag=false
a._listViewAdapter:resetData(b)
a:_startMotion(a._listViewAdapter,0.06)
elseif#c>0 then
a.rewardFlag=false
a._listViewAdapterReward:resetData(c)
a:_startMotion(a._listViewAdapterReward,0.06)
end
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_shop]=function()a:onBtnCallback(g.shopConst.BT_SHOP)end
b[a.bt_reward]=function()
a:onBtnCallback(g.shopConst.BT_REWARD)
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()
if a.nextGuide then a:nextGuide()end
end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
local c=a.proxy:getItemsData()
local d=a.proxy:getRewardData()
if#c>0 then
if#d>0 then
a.bt_reward:setVisible(true)
a.bt_reward:setTouchEnabled(true)
else
a.bt_reward:setVisible(false)
a.bt_reward:setTouchEnabled(false)
end
a.tabButtons:setDefaultSelect(a.bt_shop)
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
elseif#d>0 then
a.bt_shop:setVisible(false)
a.bt_shop:setTouchEnabled(false)
a.bt_reward:setPositionX(a.bt_shop:getPositionX())
a.tabButtons:setDefaultSelect(a.bt_reward)
a.listview:setVisible(false)
a.listview_reward:setVisible(true)
end
end
function checkShowRefreshTime(a)
local b=a._shopConfig.refresh_time
if#b>0 then
if b[1]==-1 then
return false
end
end
return true
end
function _initFreeTime(a)
if a._freetimeLblAdapter then a._freetimeLblAdapter:setLessTime(a:getFreeLessTime())return end
a._freetimeLblAdapter=LessTimeLabelAdapter:new()
a._freetimeLblAdapter:regInfo(a.lb_lessTimer,a._lessFreeTimerChangeFunc,a,a._lessFreeTimerComplete,a)
a._freetimeLblAdapter:setLessTime(a:getFreeLessTime())
end
function _lessFreeTimerChangeFunc(a,b)
return string.format("(%s)",g.timeUtil:getTimeString(b))
end
function _lessFreeTimerComplete(a)
Logger.showTrace("剩余时间结束了 增加免费次数 ====")
a._freetimeLblAdapter:setLessTime(a:getFreeLessTime())
end
function getFreeLessTime(a)return a.proxy.bindableData:getAutoFreeLessTime()end
function _initFree(a)
if a._shopConfig.freeNum_upper_limit then
a.panel_free:setVisible(true)
local b=a.proxy.bindableData.free_num
local c=a._shopConfig.freeNum_upper_limit
a.lb_freeNum:setText(string.format("%s/%s",b,c))
if b>=c then
a.lb_lessTimer:setText(string.format("(%s)",lang("zyl_shop_2")))
else
a:_initFreeTime()
end
else
if not tolua.isnull(a.panel_free)then
a.panel_free:setVisible(false)
end
end
end
function _initRefresh(a)
if a:checkShowRefreshTime()then
if a:autoRefreshShow()then
a:_initRefreshTime()
a.lb_time:setVisible(true)
a.lb_note:setVisible(true)
else
a.lb_time:setVisible(false)
a.lb_note:setVisible(false)
end
else
a.lb_time:setVisible(false)
a.lb_note:setVisible(false)
end
if a:refreshByDataBase()then
a:_initRefreshMoney()
a.panel_refresh:setVisible(true)
if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getShopMultiRefreshLevel()then
a.button_five:setVisible(true)
a.panel_choose:setVisible(true)
a.img_select:setVisible(a.proxy.select)
else
a.button_five:setVisible(false)
a.panel_choose:setVisible(false)
a.panel_refresh:setPositionX(a.panel_refresh_x+100)
end
else
a.panel_refresh:setVisible(false)
a.button_five:setVisible(false)
a.panel_choose:setVisible(false)
end
a:_initRefreshButton()
end
function _initButtonQuickBuy(a)
a.bt_quickBuy=a.panel:getUIByName("Button_shortcutBuy")
a.bt_explain=a.panel:getUIByName("Button_explain")
a.bt_quickBuy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_quickBuy:setVisible(false)
a.bt_explain:setVisible(false)
if g.mainData.userdata.vip>=g.databaseManager.currentConfigReader:getShopShortCutBuyVip()
or g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getShopShortCutBuyLevel()then
a.bt_quickBuy:setVisible(true)
a.bt_explain:setVisible(true)
end
end
function _initBar(a)
a._resourcesUI=a.ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
if a._shopConfig.id==g.shopConst.SHOP_TYPE_ARENA then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.ARENA_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_SOUL then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.HERO_SOUL},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_CLAN then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.GUILD_CONTRIBUTION,g.priceTypeConst.GRAIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_TOWER then
a._resourcesUI:regInfo({g.priceTypeConst.TOWER_COIN,{g.priceTypeConst.ITEM,19002,1},{g.priceTypeConst.ITEM,19013,1}},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_GOLD then
a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_WORLDBOSS then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.REBEL_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_AWAKE then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.REBEL_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_STERY then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.HERO_SOUL},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_RENOWN then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.FAME},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_PET then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.PET_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_HONOUR then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.TEAM_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_SOLO then
a._resourcesUI:regInfo({g.priceTypeConst.DARK_GOLD_COIN,g.priceTypeConst.GOLD,g.priceTypeConst.LORDWAR_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_CROSSBATTLE then
a._resourcesUI:regInfo({g.priceTypeConst.BINGSHU_YANBINGYU,g.priceTypeConst.CROSS_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_GOD then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.GODARM_COIN,{g.priceTypeConst.ITEM,19012,1}},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
a._resourcesUI:regInfo({g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN,g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.GODANIMAL_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_HERO_LEGEND then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.HERO_LEGEND_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_BROCHURE then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.BROCHURE_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_GEM then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.HUNT_DEER_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_BINGFU then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.BINGFU_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_CLASSICSWAR then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.CLASSICWAR_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_DEVILCOPY then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.DEVIL_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_NATIONALWAR then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.NATIONALWAR_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_EXCHANGE then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19081,1}},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_UNIFYWORLD then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.UNIFY_WORLD_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_FIRSTRIDE then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.FIRST_RIDE_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_SOARINGCOPY then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.SOARING_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.CROSS_GUILD_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_IRON_GOLD then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.IRON_GOLD_COIN})
end
end
_B(_M,"createRedIcon",5275)
function checkRedPoint(a)a:checkRewardPoint()end
function checkHasFree(a)
local b=a.proxy.bindableData:checkHasFree()
if a.redFreeIcon==nil and b then
a.redFreeIcon=a:createRedIcon()
a.bt_shop:addChild(a.redFreeIcon)
a.redFreeIcon:setPositionX(a.redFreeIcon:getPositionX()+47)
a.redFreeIcon:setPositionY(a.redFreeIcon:getPositionY()-25)
elseif a.redFreeIcon and b==false then
a.redFreeIcon:removeFromParentAndCleanup(true)
a.redFreeIcon=nil
end
end
function checkRewardPoint(a)
local b=a.proxy.bindableData:checkReward()
if a.redRewardIcon==nil and b then
a.redRewardIcon=a:createRedIcon()
a.bt_reward:addChild(a.redRewardIcon)
a.redRewardIcon:setPositionX(a.redRewardIcon:getPositionX()+47)
a.redRewardIcon:setPositionY(a.redRewardIcon:getPositionY()-25)
elseif a.redRewardIcon and b==false then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
end
function fixedTimeRefreshView(a)a:_initRefreshButton()end
function _initRefreshTime(a)
if a._timeLblAdapter then return end
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
end
_B(_M,"_lessTimerChangeFunc",1051)
function _lessTimerComplete(a)
Logger.showTrace("剩余时间结束了 刷新商店 ====")
a._timeLblAdapter:setLessTime(a:getLessTime())
end
function getLessTime(a)return a.proxy.bindableData:getAutoRefreshLessTime()end
function _initRefreshMoney(a)
local b=a.proxy:getFreeTimes()
local c=a._shopConfig.refresh_item_id_num
local d,e,f
if#c>0 then
d=c[1]
a.refreshItemNum=c[2]
f=g.mainData.bagData:getNumByTempId(d)
e=(f>=a.refreshItemNum)
end
if b>0 then
else
if e then
a.lb_refreshCoinNum:setText(string.format("%s",f))
a.coin_type="item"
local h=TemplateItem:new(d)
a:addRefreshItemIcon(h)
else
if a.refreshItemIcon then
a.refreshItemIcon:removeFromParentAndCleanup(true)
a.refreshItemIcon=nil
end
a.img_coin2:setVisible(true)
a.coin_type=a._shopConfig.refresh_cost_id
a.coin_txt=g.priceIconFactory:getPriceNameByTypeAndID(a.coin_type)
a.currentGold=a:getCurrentRefreshGold(a.proxy.bindableData.refresh_num)
a.lb_refreshCoinNum:setText(string.format("%s",a.currentGold))
a.img_coin2:loadTexture(g.priceIconFactory:getPriceIconPath(a.coin_type))
end
end
end
function addRefreshItemIcon(a,b)
if a.refreshItemIcon==nil then
local c=g.databaseManager.smallIconReader:getRowById(b.templateId)
a.img_coin2:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,c.path))
else
end
end
function _initRefreshButton(a)
local b=a.proxy:getRefreshNum()
local c=a.proxy:getRefreshMaxNum()
a.lb_max_times:setText(string.format(lang("shop_base_view_less_times"),b,c))
end
function _addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._updateHasNum,a)
regNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,a._updateFree,a)
end
function _removeNoter(a)
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
if hasNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,a)then
removeNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,a)
end
end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)
if a.nextGuide then a:nextGuide()end
sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)
a._close()
end
b["Button_refresh"]=function(...)a:_refreshList()end
b["Button_five"]=function(...)a:_refreshFive()end
b["Image_bgSelect"]=function(...)a:_select()end
b["Button_shortcutBuy"]=function(...)a:_quickBuy()end
b["Button_explain"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,45)
end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_five"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_bgSelect"]=g.soundConst.SOUND_SELECTED
b["Button_shortcutBuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _quickBuy(a)
if a:refreshByDataBase()then
g.moduleManager.open(g.panelNameConst.shopQuickPanel,{type=a._shopConfig.id,proxy=a.proxy,consume=a._shopConfig.consume_res_id})
else
g.moduleManager.open(g.panelNameConst.shopCommonQuickPanel,{type=a._shopConfig.id,proxy=a.proxy,callback=function()a:onCommonQuickBuy()end})
end
end
function onCommonQuickBuy(a)
local b=a.tabButtons.currentBtn:getTag()
local c={}
if b==g.shopConst.BT_SHOP then
c=a.proxy:getItemsData()
a._listViewAdapter:resetData(c)
end
end
function _select(a)
if a.proxy.select==false then
a.proxy.select=true
a.img_select:setVisible(true)
else
a.proxy.select=false
a.img_select:setVisible(false)
end
end
function onBtnCallback(a,b)
if a.shopFlag==true and b==g.shopConst.BT_SHOP and a._listViewAdapter then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getItemsData())
a:_startMotion(a._listViewAdapter)
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD and a._listViewAdapterReward then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
a:openRewardTip()
end
if b==g.shopConst.BT_SHOP then
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
elseif b==g.shopConst.BT_REWARD then
a.listview:setVisible(false)
a.listview_reward:setVisible(true)
end
end
function openRewardTip(a,b)
if g.guideManager:getMainGuideRunningState()==false or b==true then
local c=g.databaseManager.currentConfigReader:getShopRewardTipsLevel()
if g.mainData.userdata.level>=c then return end
if a.proxy.isShowRewardTip==true and a.proxy.tipRewardItem then
g.moduleManager.open(g.panelNameConst.shopRewardTip,{
cb=function(b)
if b==true then
a.proxy.isShowRewardTip=false
else
a.proxy.isShowRewardTip=true
end
end,data=a.proxy.tipRewardItem})
end
end
end
_B(_M,"_shopSelect",5065)
function checkGoldMoney(a,b,c,d)
if not b:checkMoney(c)then return end
local e=b.rewardFormat
if g.mainData.bagData:bagIsFullByBagReward({{e[1],e[2],e[3]*c}})then return end
if a.proxy.isShowBuyTip==true and b.priceType1==g.priceTypeConst.GOLD then
local f=b.price1*c
local h
local i
if b.item_type==g.priceTypeConst.HERO then
i=b.itemData.name
h=c*b.itemData.num
elseif b.item_type==g.priceTypeConst.ITEM then
i=b.itemData.dbItem.name
h=c*b.itemData.num
elseif b.item_type==g.priceTypeConst.FASHION then
i=b.itemData.name
h=c*b.itemData.num
else
i=g.priceIconFactory:getPriceNameByTypeAndID(b.item_type,0)
h=c*b.rewardFormat[3]
end
g.moduleManager.open(g.panelNameConst.shopBuyTip,{cb=function(b)
if b==true then
a.proxy.isShowBuyTip=false
end
d()
end,item_money=f,item_name=i,item_num=h})
else
d()
end
end
function _refreshList(a)
local b=true
if a._shopConfig.freeNum_upper_limit then
b=(a.proxy.bindableData.free_num<=0)
end
if(not a.proxy:checkRefreshNum())and b then
if a.proxy.shopType==g.shopConst.SHOP_TYPE_STERY then
g.alertSuspend:showAlert(lang("shop_base_view_refresh_tip1"))
return
end
if a.proxy.shopType==g.shopConst.SHOP_TYPE_BROCHURE or a.proxy.shopType==g.shopConst.SHOP_TYPE_GEM then
g.alertSuspend:showAlert(lang("translate_1425"))
return
end
if g.mainData.userdata.vip<g.databaseManager.vipReader:getMaxVipLevel()then
local c={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=nil,
tip2=lang("shop_base_view_refresh_tip3"),
cancelBtnText=lang("shop_base_view_refresh_bt_tip1"),
sureBtnText=lang("shop_base_view_refresh_bt_tip2"),
isOutSideClose=true,
outSideNotBlack=false
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)
else
g.alertSuspend:showAlert(lang("shop_base_view_refresh_tip2"))
end
return
end
local d=function()
if a.proxy.isShowTip==true then
local b=a.proxy:checkFormationAndAwake()
if b then
g.moduleManager.open(g.panelNameConst.shopRefreshTip,{cb=function(b)
if b==true then
a.proxy.isShowTip=false
else
a.proxy.isShowTip=true
end
a.proxy:refreshShopList()
end,tipType=b})
else
a.proxy:refreshShopList()
end
else
a.proxy:refreshShopList()
end
end
if a.proxy:getFreeTimes()>0 then
d()
elseif a.proxy:getFreeNum()>0 then
d()
elseif a.coin_type=="item"then
d()
else
if g.spendManager:checkIsEnoughByInfo(a.coin_type,a.currentGold,true)then
d()
end
end
end
function _refreshFive(a)
local b=function(b,c)
if a.proxy.isShowTip==true then
local d=a.proxy:checkFormationAndAwake()
if d then
g.moduleManager.open(g.panelNameConst.shopRefreshTip,{cb=function(d)
if d==true then
a.proxy.isShowTip=false
else
a.proxy.isShowTip=true
end
a.proxy:multiRefresh(b,c)
end,tipType=d})
else
a.proxy:multiRefresh(b,c)
end
else
a.proxy:multiRefresh(b,c)
end
end
local c=g.databaseManager.currentConfigReader:getShopMultiRefresh()
if a.proxy.bindableData.free_num>=c then
b(a._shopConfig.refresh_cost_id,0)
return
end
if a.proxy.bindableData.free_num+a.proxy:getRefreshNum()>=c then
local d=a._shopConfig.refresh_item_id_num
local e,f,h
if#d>0 then
e=d[1]
f=d[2]
h=g.mainData.bagData:getNumByTempId(e)
end
local i=c-h-a.proxy.bindableData.free_num
local j=a._shopConfig.refresh_cost_id
local k=a._shopConfig.buy_refresh_price[1][2]
if i<=0 then
b(j,0)
else
local l=i*k
if g.spendManager:checkIsEnoughByInfo(j,l,true)then
b(j,l)
end
end
else
if a.proxy.shopType==g.shopConst.SHOP_TYPE_BROCHURE or a.proxy.shopType==g.shopConst.SHOP_TYPE_GEM then
g.alertSuspend:showAlert(lang("translate_1425"))
return
end
if g.mainData.userdata.vip<g.databaseManager.vipReader:getMaxVipLevel()then
local m={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=nil,
tip2=lang("shop_base_view_refresh_tip3"),
cancelBtnText=lang("shop_base_view_refresh_bt_tip1"),
sureBtnText=lang("shop_base_view_refresh_bt_tip2"),
isOutSideClose=true,
outSideNotBlack=false
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,m)
else
g.alertSuspend:showAlert(lang("translate_1426"))
end
end
end
_B(_M,"checkShowTip",2)
function _refreshByItem(a)a.proxy:refreshShopList()end
function _refreshByMoney(a)
if g.spendManager:checkIsEnoughByInfo(a.coin_type,a.currentGold,true)then
a.proxy:refreshShopList()
end
end
function _updateHasNum(a)
a:_initRefresh()
a:checkRedPoint()
if a._isCheckItem then
a:checkHasRefreshItem()
end
end
function _updateFree(a,b)
local c=b.data.type
if c==a.proxy.shopType then
a:_initFree()
end
end
function checkHasRefreshItem(a)
local b=a._shopConfig.refresh_item_id_num
local c=b[1]
local d=g.mainData.bagData:getNumByTempId(c)
if d<tonumber(b[2])then
a._isCheckItem=false
end
end
function _refresh(a,b)
local c=b.data.refreshType
local d=b.data.type
if c=="auto"then
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
a:_initFree()
elseif c=="ok"then
if d==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
g.spendManager:spendByInfo(a.coin_type,a.currentGold)
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
a._isCheckItem=true
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE then
a:_initFree()
end
elseif c=="multi"then
a._isCheckItem=true
a:_initFree()
end
AudioEngine.playEffectByID(g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewAdapter:resetData(a.proxy:getItemsData())
a:_startMotion(a._listViewAdapter)
a:_updateHasNum()
end
function _buy(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
if not a.currentSelect then a._listViewAdapter:resetData(a.proxy:getItemsData())return end
local c=b.data.ret
if c=="auto"or c=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local d=b.data.buyNum
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*d}
if a.currentSelect.dbShopItem.ware_type==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
if a.currentSelect.rewardFormat[1]~=g.priceTypeConst.ITEM and a.currentSelect.rewardFormat[1]~=g.priceTypeConst.HERO then
local f=a.tabButtons.currentBtn:getTag()
local h={}
if f==g.shopConst.BT_SHOP then
h=a.proxy:getItemsData()
a._listViewAdapter:resetData(h)
elseif f==g.shopConst.BT_REWARD then
h=a.proxy:getRewardData()
a._listViewAdapterReward:resetData(h)
end
end
a:checkRedPoint()
end
function _sell(a,b)
g.mainData.userdata:addCopper(b.data)
g.moduleManager.close(g.panelNameConst.shopAutoSellPanel)
end
function getNextRefreshTime(a)
local b=a._shopConfig.refresh_time
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=g.timeUtil:getStrBySecond(c-d)
local f,h=g.mathUtil:getNextValueInSequence(b,tonumber(e))
return f,h
end
function refreshByDataBase(a)
local b=a._shopConfig.if_refresh
if b==0 then
return false
else
return true
end
end
function autoRefreshShow(a)
local b=a._shopConfig.if_auto_refresh
if b==0 then
return false
else
return true
end
end
function getCurrentRefreshGold(a,b)
local c=a._shopConfig.buy_refresh_price
for d,e in ipairs(c)do
if b<e[1]then
return e[2]
end
end
end
function checkAutoSell(a)
local b=a.proxy:getBagAutoGoods()
if#b>0 then
g.moduleManager.open(g.panelNameConst.shopAutoSellPanel,b)
else
Logger.showTrace("没有垃圾物品")
end
end
_B(_M,"backPanel",1293)
function _link(a)
local b=a._shopConfig.link_target_id
local c=a._shopConfig.link_target_data
if b then
g.linkTargetManager:linkById(b,c)
a._close()
else
end
end
function getBuyTimes(a,b)
local c=a:getBuyNums(b)
local d=g.databaseManager.currentConfigReader:getShopBuyLimit()
local e=b:getCanBuyNum()
if e==-1 then
if c>d then return d else return c end
else
if e<d then
if c<e then
return c
else
return e
end
else
if c<d then
return c
else
return d
end
end
end
end
function getBuyNums(a,b)
local c,d=a:getHasPrice(b)
local e=b.price1
local f=b.price2
local g=0
local h=0
if b:hasIncreaseGold()then
local i=0
local j=0
while i<c do
j=j+1
if j>b:getCanBuyNum()then return b:getCanBuyNum()end
i=i+b.basePrice+b:getCurrentIncreaseGold(b.dbShopItem.increase_array,b.buyNum+j)
end
return j-1
else
g=math.floor(c/e)
if d then
h=math.floor(d/f)
return g<h and g or h
else
return g
end
end
end
_B(_M,"getHasPrice",7825)
function dispose(a)
a.proxy:clearShowTip()
a:unloadEffect()
g.assetManager:removeSpriteFrameByName("shop")
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
if a._freetimeLblAdapter then
a._freetimeLblAdapter:dispose()
a._freetimeLblAdapter=nil
end
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._listViewAdapterReward then
a._listViewAdapterReward:dispose()
a._listViewAdapterReward=nil
end
a:_removeNoter()
a.shopFlag=nil
a.rewardFlag=nil
a.refreshItemIcon=nil
a.proxy:setFlag(false)
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/shop/EnShopProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",1867,"ctor",223)
function essentialData(a)
return{
g.mainData.legionData,g.mainData.arenaData,g.mainData.dotaData,g.mainData.fiendData,
g.mainData.shopArenaData,g.mainData.shopSoulData,g.mainData.shopTowerData,g.mainData.shopClanData,
g.mainData.shopGoldData,g.mainData.shopAwakeData,g.mainData.shopSteryData,
g.mainData.shopRenownData,g.mainData.shopHonourData,g.mainData.shopPetData,g.mainData.shopCrossBattleData,g.mainData.shopSoloData,
g.mainData.shopGodData,g.mainData.shopDevilCopyData,g.mainData.shopExchangeData,g.mainData.shopSoaringCopyData
}
end
function checkRedPoint(a)
g.mainData.shopGoldData:checkRedPoint()
g.mainData.shopSoulData:checkRedPoint()
g.mainData.shopArenaData:checkRedPoint()
g.mainData.shopTowerData:checkRedPoint()
g.mainData.shopClanData:checkRedPoint()
g.mainData.shopAwakeData:checkRedPoint()
g.mainData.shopRenownData:checkRedPoint()
g.mainData.shopPetData:checkRedPoint()
g.mainData.shopHonourData:checkRedPoint()
g.mainData.shopSoloData:checkRedPoint()
g.mainData.shopCrossBattleData:checkRedPoint()
g.mainData.shopGodData:checkRedPoint()
g.mainData.shopExchangeData:checkRedPoint()
end
_B(_M,"checkShopStery",671) end)
_R("game/modules/shop/ShopTestPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b)
super.ctor(a,b)
a:addContent()
a:addButtons()
end
function addContent(a)
local b=ImageView:create()
b:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,"big/big_bg_main.jpg"))
b:setAnchorPoint(ccp(0.5,0.5))
b:setPosition(ccp(a:getContentSize().width*0.5,320))
b:setScaleX(a:getContentSize().width/b:getContentSize().width)
b:setScaleY(a:getContentSize().height/b:getContentSize().height)
a:addWidget(b)
end
_B(_M,"showBtn",3415)
function addButtons(a)
local b=require("ui.Button")
local c={"jsonUI/publicSource/button/public_button_xuanqu.png","",""}
a.closeBtn=b:new{title=lang("translate_83"),onClick=function()a:close()end,bgs=c}
a:showBtn(a.closeBtn,ccp(100,600))
a.arenaShopBtn=b:new{title=lang("translate_429"),onClick=function()a:arenaShop()end,bgs=c}
a:showBtn(a.arenaShopBtn,ccp(100,400))
a.towerShopBtn=b:new{title=lang("translate_430"),onClick=function()a:towerShop()end,bgs=c}
a:showBtn(a.towerShopBtn,ccp(100,300))
a.soulShopBtn=b:new{title=lang("translate_431"),onClick=function()a:soulShop()end,bgs=c}
a:showBtn(a.soulShopBtn,ccp(100,100))
a.goldShopBtn=b:new{title=lang("translate_432"),onClick=function()a:goldShop()end,bgs=c}
a:showBtn(a.goldShopBtn,ccp(300,100))
a.shopEnterBtn=b:new{title=lang("translate_433"),onClick=function()a:shopEnter()end,bgs=c}
a:showBtn(a.shopEnterBtn,ccp(300,300))
a.itemIconBtn=b:new{title=lang("translate_434"),onClick=function()a:itemIcon()end,bgs=c}
a:showBtn(a.itemIconBtn,ccp(700,600))
a.steryShopBtn=b:new{title=lang("translate_435"),onClick=function()a:steryShop()end,bgs=c}
a:showBtn(a.steryShopBtn,ccp(700,400))
a.addVipBtn=b:new{title=lang("translate_436"),onClick=function()a:batchUse()end,bgs=c}
a:showBtn(a.addVipBtn,ccp(700,200))
a.addRenownBtn=b:new{title=lang("translate_750"),onClick=function()a:renownShop()end,bgs=c}
a:showBtn(a.addRenownBtn,ccp(500,200))
a.addGodBtn=b:new{title=lang("ui_1821"),onClick=function()a:godShop()end,bgs=c}
a:showBtn(a.addGodBtn,ccp(900,200))
end
function godShop(a)g.moduleManager.open(g.panelNameConst.heroLegendShopPanel)end
function batchUse(a)
print("num is ",g.mainData.bagData:getNumByTempId(22102))
g.moduleManager.open(g.panelNameConst.buyItemBatchUsePanel,{id=22102,callback=function(a)print("call back function")print(g.mainData.bagData:getNumByTempId(22102))a()end})
end
function addVip(a)
local b=require("game.modules.shop.steryShop.steryOpen.SteryShopOpenBtn"):new()
a:addWidget(b)
b:setPosition(ccp(900,200))
end
function steryShop(a)
g.moduleManager.open(g.panelNameConst.steryShopOpenPanel,{cb=function()print("end")end})
end
function renownShop(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_RENOWN)end
function shopEnter(a)g.moduleManager.open(g.panelNameConst.shopLinkPanel)end
function arenaShop(a)
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_ARENA)
print("=-=x-x=-x=x-=x-=    ",g.mainData.shopArenaData:checkHasBoughtGuideGood())
end
function towerShop(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_TOWER)end
function soulShop(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_SOUL)end
function itemIcon(a)g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=22102})end
function goldShop(a)g.moduleManager.open(g.panelNameConst.goldShopPanel)end
function dispose(a)a=nil end
function getName(a)return g.panelNameConst.testShopPanel end end)
_R("game/modules/shop/arenaShop/ArenaShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
ArenaShopProxy=_RM"shop.arenaShop.ArenaShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=ArenaShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1693)
function showFinished(a)super.showFinished(a)a:regGuide()end
function getName(a)return g.panelNameConst.arenaShopBuyPanel end
function getGuideName(a)return"ArenaShopBuyPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a.bt_confirm
a:_guideLogic(c)
end
end
_B(_M,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/shop/arenaShop/ArenaShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
ArenaShopView=_RM"shop.arenaShop.ArenaShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=ArenaShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
function showFinished(a)a.panel:showFinished()end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.arenaShopPanel end end)
_R("game/modules/shop/arenaShop/ArenaShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_ARENA
a.bindableData=g.mainData.shopArenaData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end
function getGuideName(a)return"ArenaShopProxy"end
_B(_M,"guideProcess",1592,"guideClear",2226) end)
_R("game/modules/shop/arenaShop/ArenaShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
ArenaShopProxy=_RM"shop.arenaShop.ArenaShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ArenaShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
g.stat.sendStat(g.pointConst.POINT_SHOP_ARENA)
a.proxy:checkDataAvialable(function(...)a:init();end)
end
function showFinished(a)a:regGuide()end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_ARENA_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_ARENA_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_ARENA_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_ARENA_REFRESH,a)
end
_B(_M,"dispose",1693)
function getGuideName(a)return"ArenaShopView"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local function c()
a:nextGuide()
end
g.guideUIManager:lockScreen(ccp(0,0),0,0,c)
return
elseif b.subFlag==1 then
local d=a.button_back
a:_guideLogic(d,true)
elseif b.subFlag==3 then
local e=a.bt_reward
a:_guideLogic(e)
elseif b.subFlag==5 then
a:nextGuide()
return
elseif b.subFlag==6 then
local f=g.databaseManager.currentConfigReader:getShopRewardTipsLevel()
if g.mainData.userdata.level>=f then
g.guideManager:jump(a._guideDto)
else
a:openRewardTip(true)
a:nextGuide()
end
return
elseif b.subFlag==4 then
a:setMovedEnabledOfGuide(false)
if g.mainData.shopArenaData:checkHasBoughtGuideGood()then
g.guideManager:jump(a._guideDto)
a:setMovedEnabledOfGuide(true)
return
end
g.guideUIManager:lockScreen(ccp(0,0),0,0)
local h=CCDelayTime:create(1/60)
local i=CCCallFunc:create(function()
g.guideUIManager:hideBlack()
g.guideUIManager:unlockScreen()
local b=a._listViewAdapterReward:getCellByIndex(1)
b:regNextGuideCb(function()a:nextGuide()end)
a:_guideLogic(b:getGuideBtn())
end)
a:runAction(CCSequence:createWithTwoActions(h,i))
end
end
_B(_M,"_guideLogic",7915,"guideClear",4688) end)
_R("game/modules/shop/awakeShop/AwakeShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
AwakeShopProxy=_RM"shop.awakeShop.AwakeShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=AwakeShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.awakeShopBuyPanel end end)
_A("game/modules/shop/awakeShop/AwakeShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")
_R("game/modules/shop/awakeShop/AwakeShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
AwakeShopView=_RM"shop.awakeShop.AwakeShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=AwakeShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.awakeShopPanel end end)
_R("game/modules/shop/awakeShop/AwakeShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_AWAKE
a.bindableData=g.mainData.shopAwakeData
a.isShowTip=true
a.isShowBuyTip=true
a.select=true
a:readQuickBuyData()
end end)
_R("game/modules/shop/awakeShop/AwakeShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
AwakeShopProxy=_RM"shop.awakeShop.AwakeShopProxy"
AwakeShopItemCell=_RM"shop.awakeShop.AwakeShopItemCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=AwakeShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
g.stat.sendStat(g.pointConst.POINT_SHOP_AWAKE)
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_AWAKE_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_AWAKE_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_AWAKE_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_AWAKE_REFRESH,a)
end
_B(_M,"_initListView",4842)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("AwakeShopItemCell")
if d~=nil then
return d
end
d=AwakeShopItemCell:new()
d:setCellType("AwakeShopItemCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_shopSelect",7914)
function dispose(a)
super.dispose(a)
a.proxy=nil
sendNotification(g.noteConst.NOTE_DISCOVER_START_MOVE)
end end)
_R("game/modules/shop/checkPointManager/CheckPointManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil
_B(_M,"ins",951)
function new(a,...)
if _ins~=nil then Logger.showFatal("CheckPointManager 是一个单例，不能手动初始化")end
return super.new(a,...)
end
_B(_M,"ctor",950)
function regShopRedPoint(a,b,c)
a.checkRedPointTb=a.checkRedPointTb or{}
a.checkRedPointTb[b]=c
local d=false
for e,f in pairs(a.checkRedPointTb)do
if f==true then d=true break end
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SHANGDIAN,isShow=d,isAct=true})
end end)
_R("game/modules/shop/clanCrossServerShop/ClanCrossServerShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
ClanCrossServerShopProxy=_RM"shop.clanCrossServerShop.ClanCrossServerShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=ClanCrossServerShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.clanCrossServerShopBuyPanel end end)
_R("game/modules/shop/clanCrossServerShop/ClanCrossServerShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
ClanCrossServerShopView=_RM"shop.clanCrossServerShop.ClanCrossServerShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=ClanCrossServerShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.clanCrossServerShopPanel end end)
_R("game/modules/shop/clanCrossServerShop/ClanCrossServerShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER
a.bindableData=g.mainData.shopClanCrossServerData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/clanCrossServerShop/ClanCrossServerShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
ClanCrossServerShopProxy=_RM"shop.clanCrossServerShop.ClanCrossServerShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ClanCrossServerShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a.bt_quickBuy:setVisible(false)
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/clanShop/ClanShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
ClanShopProxy=_RM"shop.clanShop.ClanShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=ClanShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.clanShopBuyPanel end end)
_R("game/modules/shop/clanShop/ClanShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
ClanShopView=_RM"shop.clanShop.ClanShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=ClanShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.clanShopPanel end end)
_R("game/modules/shop/clanShop/ClanShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_CLAN
a.bindableData=g.mainData.shopClanData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/clanShop/ClanShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
ClanShopProxy=_RM"shop.clanShop.ClanShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ClanShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
g.stat.sendStat(g.pointConst.POINT_SHOP_CLAN)
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_CLAN_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_CLAN_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_CLAN_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_CLAN_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/classicsWarShop/ClassicsWarShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
ClassicsWarShopProxy=_RM"shop.classicsWarShop.ClassicsWarShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=ClassicsWarShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.classicsWarShopBuyPanel end end)
_R("game/modules/shop/classicsWarShop/ClassicsWarShopCell",function(...) module(...,_SM"shop.components.shopCell.ShopItemUI",_PS)
function setBuyTimesStatus(a)
a.lb_note:setVisible(false)
a.lb_times:setVisible(true)
a.panel_noMore:setVisible(false)
a._goVip=false
if a._data:getCanBuyNum()==-1 then
a.lb_times:setVisible(false)
else
local b
if a._data.dbShopItem.ware_type==0 then
b=""
else
local c=g.shopManager:findDBShopConfigById(a._data.dbShopId)
if c["refresh_day"]then
b=lang("shop_item_ui_status_tip3")
else
b=lang("shop_item_ui_status_tip2")
end
end
a.lb_times:setText(string.format(lang("shop_item_ui_status_tip1"),b,a._data:getCanBuyNum()))
if a._data:getCanBuyNum()==0 then
if a._data.dbShopItem.vip_buy_increase and#a._data.dbShopItem.vip_buy_increase>0 then
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then
a.panel_noMore:setVisible(true)
else
a.panel_noMore:setVisible(false)
a._goVip=true
end
else
a.panel_noMore:setVisible(true)
if a.icon then
a.icon:setTipsVisible(false)
end
end
end
end
local d=a._data.dbShopItem.ware_limit
if d then d=d[1]else d={}end
if d[1]==1 then
local e=g.mainData.userdata.level
local f=d[2]or 0
if e<f then
a.lb_times:setText(string.format(lang("translate_2551"),d[2]))
end
elseif d[1]==11 then
local h=g.mainData.classicsWarData:getFightPoint()
local i=d[2]or 0
if h<i then
a.lb_times:setText(string.format(lang("translate_2552"),d[2]))
end
end
end
function checkBuy(a,b)
local c=a._data.dbShopItem.ware_limit
local d=false
if c then c=c[1]else c={}end
if c[1]==1 then
local e=g.mainData.userdata.level
if e<c[2]then
g.util:shader(a.bt_buy,1,true)
a.bt_buy:setTouchEnabled(false)
d=true
else
a.bt_buy:setTouchEnabled(true)
g.util:shader(a.bt_buy,0,true)
end
elseif c[1]==11 then
local f=g.mainData.classicsWarData:getFightPoint()
if f<c[2]then
g.util:shader(a.bt_buy,1,true)
a.bt_buy:setTouchEnabled(false)
d=true
else
a.bt_buy:setTouchEnabled(true)
g.util:shader(a.bt_buy,0,true)
end
end
if not d and(((b:getCanBuyNum()==-1 or b:getCanBuyNum()>0)and a.canBuy==true)or a._goVip)then
a.bt_buy:setTouchEnabled(true)
a.bt_exchange:setTouchEnabled(true)
g.util:shader(a.bt_buy,0,true)
g.util:shader(a.bt_exchange,0,true)
else
a.bt_buy:setTouchEnabled(false)
a.bt_exchange:setTouchEnabled(false)
g.util:shader(a.bt_buy,1,true)
g.util:shader(a.bt_exchange,1,true)
end
end end)
_R("game/modules/shop/classicsWarShop/ClassicsWarShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
ClassicsWarShopView=_RM"shop.classicsWarShop.ClassicsWarShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=ClassicsWarShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.classicsWarShopPanel end end)
_R("game/modules/shop/classicsWarShop/ClassicsWarShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_CLASSICSWAR
a.bindableData=g.mainData.classicsWarShopData
end
function getShopItemsByType(a,b)
local c=1
if b==g.shopConst.BT_WEEK then
c=2
end
local d={}
local e=g.mainData.userdata.level
for f,h in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do
if e>=(h.dbShopItem.client_show_limit or 0)and h.dbShopItem.ware_tabs==c then
table.insert(d,h)
end
end
a:sortGoodData(d)
return d
end
function getQuikShopItems(a)
local b={}
local c=1
local d=g.mainData.userdata.level
for e,f in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do
if d>=(f.dbShopItem.client_show_limit or 0)and f.dbShopItem.ware_tabs==c and(not a:checkIsLock(f))and a:checkIsHasBuyNum(f)then
table.insert(b,f)
end
end
a:sortGoodData(b)
return b
end
function checkIsLock(a,b)
if b==nil then return true end
local c=b.dbShopItem.ware_limit
if c then c=c[1]else c={}end
if c[1]==1 then
local d=g.mainData.userdata.level
if d<c[2]then
return true
else
return false
end
elseif c[1]==11 then
local e=g.mainData.classicsWarData:getFightPoint()
if e<c[2]then
return true
else
return false
end
end
return false
end
function checkIsHasBuyNum(a,b)return(b:getCanBuyNum()==-1 or b:getCanBuyNum()>0)end end)
_R("game/modules/shop/classicsWarShop/ClassicsWarShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
ClassicsWarShopProxy=_RM"shop.classicsWarShop.ClassicsWarShopProxy"
ClassicsWarShopCell=_RM"shop.classicsWarShop.ClassicsWarShopCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ClassicsWarShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.weekFlag=true
a.proxy:checkDataAvialable(function(...)a:init()a:_freshRed()end)
end
function _freshRed(a)
if a.Image_weekreward_red then
g.classicsWarRedTree:freshUIState(a.Image_weekreward_red,g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_CLASSICS_WAR_BUY,a._buy,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a._freshRed,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_CLASSICS_WAR_BUY,a)
removeNotification(g.shopConst.NOTE_CLASSICSWAR_RED_CHANGE,a)
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_classicswar_Panel")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refresh_x=a.panel_refresh:getPositionX()
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_reward=a.panel:getUIByName("ListView_reward")
a.ListView_week_reward=a.panel:getUIByName("ListView_week_reward")
a.button_five=a.panel:getUIByName("Button_five")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.panel_free=a.panel:getUIByName("Panel_free")
a.lb_autoDes=a.panel:getUIByName("Label_autoDes")
a.lb_freeNum=a.panel:getUIByName("Label_freeNum")
a.lb_lessTimer=a.panel:getUIByName("Label_count_down")
a.panel_choose=a.panel:getUIByName("Panel_choose")
a.img_bg_select=a.panel:getUIByName("Image_bgSelect")
a.img_select=a.panel:getUIByName("Image_select")
a.Image_weekreward_red=a.panel:getUIByName("Image_weekreward_red")
a.Button_week_reward=a.panel:getUIByName("Button_week_reward")
a.bt_shop:setTag(g.shopConst.BT_SHOP)
a.bt_reward:setTag(g.shopConst.BT_REWARD)
a.Button_week_reward:setTag(g.shopConst.BT_WEEK)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initListView",6636)
function cellCreater1(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ClassicsWarShopCell")
if d~=nil then return d end
d=ClassicsWarShopCell:new()
d:setCellType("ClassicsWarShopCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_initButtons",8278)
function onBtnCallback(a,b)
if b==g.shopConst.BT_SHOP then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_SHOP))
a:_startMotion(a._listViewAdapter)
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
a:openRewardTip()
elseif b==g.shopConst.BT_WEEK then
a.weekFlag=false
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_WEEK))
a:_startMotion(a._listViewAdapter)
g.classicsWarRedTree:cleanWeekShopRedState()
g.classicsWarRedTree:freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK)
end
if b==g.shopConst.BT_SHOP then
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.ListView_week_reward:setVisible(false)
elseif b==g.shopConst.BT_REWARD then
a.listview:setVisible(false)
a.listview_reward:setVisible(true)
a.ListView_week_reward:setVisible(false)
elseif b==g.shopConst.BT_WEEK then
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.ListView_week_reward:setVisible(false)
end
end
_B(_M,"listViewDelay",815,"_buy",7849,"_freshShopList",7046,"onCommonQuickBuy",5048,"_shopSelect",5065,"dispose",973) end)
_R("game/modules/shop/components/buyItemBatchUse/BuyItemBatchUsePanel",function(...) module(...,_SM"shop.BaseShopBuyPanel",_PS)
GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"
PageNavigator=_RU"PageNavigatorUI"
currentItem=nil
_B(_M,"ctor",7352,"_addNoter",2386,"_removeNoter",1749,"_updateHasNum",3474,"init",1551,"initlayout",8342)
function initPanelData(a)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconByTable(a.currentItem.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,true)
a.image_icon:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:initPanelData()
return
end
if a.currentItem.item_type==g.priceTypeConst.ITEM then
a.label_name:setText(a.currentItem.itemData.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.dbItem.quality)))
a.label_ownNum:setText(g.mainData.bagData:getNumByTempId(a.currentItem.itemData.templateId))
elseif a.currentItem.item_type==g.priceTypeConst.HERO then
a.label_name:setText(a.currentItem.itemData.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.init_quality)))
a.label_ownNum:setText(g.mainData.herosData:getHtidNum(a.currentItem.itemData.id))
else
a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a.currentItem.item_type,0))
local b,c=g.spendManager:checkIsEnoughByInfo(a.currentItem.item_type,0,false)
a.label_ownNum:setText(c)
end
local d=a:getBuyTimes(a.currentItem)
a._pageNavigator:regPageInfo(d,1)
a._pageNavigator:setCurrentPage(1)
a:setPriceStatus(a.currentItem,1)
a:setTodayBuyLabel()
a.label_num:setText(a._pageNavigator:getCurrentPage())
if a.isFlag then
a:choose(true)
else
a:choose(false)
end
end
_B(_M,"setPriceStatus",6453,"setTodayBuyLabel",5449,"createTabEvent",7231,"createTabSound",6065,"min",2897,"max",3785,"addTen",3877,"reduceTen",3879,"shopBuy",2434,"choose",4219)
function _refresh(a,b)
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
a:close()
return
end
local e={a.currentItem.rewardFormat[1],a.currentItem.rewardFormat[2],a.currentItem.rewardFormat[3]*c}
local f
if a.currentItem.rewardFormat[1]==g.priceTypeConst.ITEM then
f=g.itemFactory:getRecord(a.currentItem.rewardFormat[2]).name
elseif a.currentItem.rewardFormat[1]==g.priceTypeConst.HERO then
f=g.databaseManager.heroReader:getRowById(a.currentItem.rewardFormat[2]).name
end
if not a._choose then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.alertSuspend:showAlert(string.format(lang("shop_buy_tip"),f,a.currentItem.rewardFormat[3]*c))
else
a._buyNum=a.currentItem.rewardFormat[3]*c
end
g.rewardManager:addRewardByFixSingleData(e,false)
end
_B(_M,"dispose",4438,"getName",368) end)
_R("game/modules/shop/components/buyItemPopup/BuyItemPopupPanel",function(...) module(...,_SM"shop.BaseShopBuyPanel",_PS)
GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"
PageNavigator=_RU"PageNavigatorUI"
currentItem=nil
_B(_M,"ctor",7240,"_addNoter",2386,"_removeNoter",1749)
function _updateHasNum(a)
if a.currentItem.item_type==g.priceTypeConst.ITEM then
a.label_name:setText(a.currentItem.itemData.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.dbItem.quality)))
a.label_ownNum:setText(g.mainData.bagData:getNumByTempId(a.currentItem.itemData.templateId))
elseif a.currentItem.item_type==g.priceTypeConst.HERO then
a.label_name:setText(a.currentItem.itemData.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.init_quality)))
a.label_ownNum:setText(g.mainData.herosData:getHtidNum(a.currentItem.itemData.id))
else
a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a.currentItem.item_type,0))
local b,c=g.spendManager:checkIsEnoughByInfo(a.currentItem.item_type,0,false)
a.label_ownNum:setText(c)
end
end
_B(_M,"init",1551,"initlayout",8319,"initPanelData",7427,"setPriceStatus",6453,"setTodayBuyLabel",5449,"createTabEvent",6866,"createTabSound",6065,"min",2897,"max",3785,"addTen",3877,"reduceTen",3879,"shopBuy",2434)
function _refresh(a,b)
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
a:close()
return
end
local e={a.currentItem.rewardFormat[1],a.currentItem.rewardFormat[2],a.currentItem.rewardFormat[3]*c}
local f
if a.currentItem.rewardFormat[1]==g.priceTypeConst.ITEM then
f=g.itemFactory:getRecord(a.currentItem.rewardFormat[2]).name
elseif a.currentItem.rewardFormat[1]==g.priceTypeConst.HERO then
f=g.databaseManager.heroReader:getRowById(a.currentItem.rewardFormat[2]).name
end
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.alertSuspend:showAlert(string.format(lang("shop_buy_tip"),f,a.currentItem.rewardFormat[3]*c))
g.rewardManager:addRewardByFixSingleData(e,false)
a:close()
end
_B(_M,"dispose",3469,"getName",369) end)
_R("game/modules/shop/components/buyTip/ShopBuyTip",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",4890)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_BuyTips")
a.label_tip1=a.panel:getUIByName("Label_tips1")
a.label_tip2=a.panel:getUIByName("Label_tips2")
a.img_choose=a.panel:getUIByName("Image_choose")
a.bt_cancle=a.panel:getUIByName("Button_back")
a.bt_confirm=a.panel:getUIByName("Button_use")
a.bt_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.bt_cancle:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._isSelect=false
a.label_tip1:setText(string.format(lang("translate_1619"),a._item_money,a._item_num,a._item_name))
end
_B(_M,"selected",4170,"createTabEvent",5224,"createTabSound",4393,"setTipStatus",1268,"dispose",1764,"getName",467) end)
_R("game/modules/shop/components/commonQuick/ShopCommonQuickChooseCell",function()return function(...) module(...,_SU"BaseListViewCell",_PS)ShopItemIcon=_RS"itemIcon.ShopItemIcon"PageNavigator=require"ui.PageNavigatorUI"_isSelect=nil _data=nil _type=nil onCellNumChangeCallback=nil
_B(_M,"ctor",1761)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_Shop_common_shortcutBuy_choose_cell"a.img_slot=a.panel:getUIByName"Image_slot"a.lb_name=a.panel:getUIByName"Label_name"a.lb_own=a.panel:getUIByName"Label_own"a.img_select=a.panel:getUIByName"Image_select1"a.lb_cost=a.panel:getUIByName"Label_costNum"a.label_buyNum=a.panel:getUIByName"Label_buyNum"a:addChild(a.panel)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"createTabEvent",5890,"createTabSound",3332,"onButtonAdd",5564,"onButtonReduce",5565,"_initNavigator",3543,"getMaxPage",5510,"setProxy",583,"selected",6655,"setData",7277,"addIcon",5375)
function setCellInfo(a)a:addIcon()a:_updateHasNum()end
_B(_M,"_updateHasNum",8244,"setSelected",2,"cancelSelected",2,"clearData",778,"dispose",2345)
if not _patchedDeepAudit3V1_scripts_game_modules_shop_components_commonQuick_ShopCommonQuickChooseCell_lua then _patchedDeepAudit3V1_scripts_game_modules_shop_components_commonQuick_ShopCommonQuickChooseCell_lua=true function updatePage(a)local b=a:getMaxPage()a._pageNavigator:regPageInfo((b and b>0)and b or 1,1)if a._info and a._info.selecte_num and a._info.selecte_num>0 then a._pageNavigator:setCurrentPage(a._info.selecte_num)else a._pageNavigator:setCurrentPage(1)end if a._info then a._info.selecte_num=a._pageNavigator:getCurrentPage()end a.lb_cost:setText(a._pageNavigator:getCurrentPage())end function initSelected(a)local b=a._data and(a._data.gid or a._data.dbShopItemId)local c=(a.proxy and a.proxy.selectedCommonItemsMap)or{}if b~=nil and(c[b]~=nil or(tonumber(b)and c[tonumber(b)]~=nil)or c[tostring(b)]~=nil)then a._isSelect=true else a._isSelect=false end a.img_select:setVisible(a._isSelect)end local b=setData function setData(a,c,d)if c and c.shop_item then if c.shop_item.gid==nil then c.shop_item.gid=c.shop_item.dbShopItemId end if c.gid==nil then c.gid=c.shop_item.gid or c.dbShopItemId end end return b(a,c,d)end end end end,true)
_R("game/modules/shop/components/commonQuick/ShopCommonQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PageNavigator=_RU"PageNavigatorUI"
ShopCommonQuickChooseCell=_RM"shop.components.commonQuick.ShopCommonQuickChooseCell"
BagConsts=_RM"bag.BagConst.BagConsts"
ShopCommonQuickResultCostCell=_RM"shop.components.commonQuick.ShopCommonQuickResultCostCell"
_B(_M,"ctor",5288,"_init",4246)
function intButtonNameConfig(a)
a.buttonNameConfig={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_GOLD]={lang("ui_239")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_TOWER]={lang("ui_239"),lang("ui_179"),lang("ui_1154")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_ARENA]={lang("ui_769")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_CLAN]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_RENOWN]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_HONOUR]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_SOLO]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_CROSSBATTLE]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_GOD]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_HERO_LEGEND]={lang("ui_1081"),lang("ui_2358"),lang("ui_2940")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_CLASSICSWAR]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_DEVILCOPY]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_NATIONALWAR]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_SOARINGCOPY]={}
end
function initGetItemsFunMap(a)
a.getItemsFunMap={}
a.getItemsFunMap[g.shopConst.SHOP_TYPE_GOLD]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_TOWER]=function(b)
if b==1 then
return a._proxy:getGoodItemsByType(g.shopConst.GOODSITEM)
elseif b==2 then
return a._proxy:getGoodItemsByType(g.shopConst.PURPLEITEM)
elseif b==3 then
return a._proxy:getGoodItemsByType(g.shopConst.ORANGEITEM)
end
end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_ARENA]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_CLAN]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_RENOWN]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_HONOUR]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_SOLO]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_CROSSBATTLE]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_GOD]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_HERO_LEGEND]=function(b)
if b==1 then
return a._proxy:getGoodItemsByType(g.shopConst.PURPLEITEM)
elseif b==2 then
return a._proxy:getGoodItemsByType(g.shopConst.ORANGEITEM)
elseif b==3 then
return a._proxy:getGoodItemsByType(g.shopConst.REDITEM)
end
end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_CLASSICSWAR]=function()return a._proxy:getQuikShopItems()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_DEVILCOPY]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_SOARINGCOPY]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_NATIONALWAR]=function()return a._proxy:getItemsData()end
end
function _initlayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_common_shortcutBuy_choose")
a.bt_tag1=a.panel:getUIByName("Button_tag1")
a.bt_tag2=a.panel:getUIByName("Button_tag2")
a.bt_tag3=a.panel:getUIByName("Button_tag3")
a.listview=a.panel:getUIByName("ListView_show")
a.lb_cost=a.panel:getUIByName("Label_costNum")
a.img_bg=a.panel:getUIByName("Image_bg3")
a.listView_price=a.panel:getUIByName("ListView_price")
a:setOutSideClose(true)
a:addWidget(a.panel)
a.bt_buy=a.panel:getUIByName("Button_buy")
a.bt_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setButtonNames()
end
_B(_M,"setButtonNames",5745,"checkBagIsFull",7708,"_initListView",4843,"_initNavigator",6413,"cellCreater",5719,"onCellNumChange",186,"updateListViewPrice",7864,"_setTagButtons",7443,"onBtnCallback",6670,"isItemsCostGold",5906,"createTabEvent",5219,"createTabSound",3608,"add500",4902,"reduce500",6577,"quickBuy",5640,"onQuickBuy",2838,"resetCommonQuickPanel",211,"dispose",2551,"getName",468) end)
_R("game/modules/shop/components/commonQuick/ShopCommonQuickResultCostCell",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1017)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_Shop_common_shortcutBuy_show_cell")
a.label_use1=a.panel:getUIByName("Label_use1")
a.image_use_icon1=a.panel:getUIByName("Image_use_icon1")
end
function setData(a,b,c)a.label_use1:setText(b)a.image_use_icon1:loadTexture(c)end end)
_R("game/modules/shop/components/commonQuick/ShopCommonQuickResultPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopQuickResultCell=_RM"shop.components.quick.ShopQuickResultCell"
TemplateItem=_RS"item.TemplateItem"
ShopCommonQuickResultCostCell=_RM"shop.components.commonQuick.ShopCommonQuickResultCostCell"
_B(_M,"ctor",4135,"clear",2255)
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_Shop_common_shortcutBuy_show")
a:addWidget(a.panel)
a:initComp()
end
_B(_M,"initComp",7621,"createTabEvent",2613,"createTabSound",1933)
function showCost(a,b)
local c={}
local d=b["costItem"]
for e,f in ipairs(b["costRes"])do
for h,i in pairs(f)do
c[h]=(c[h]or 0)+i
end
end
for j,k in pairs(c)do
local l=ShopCommonQuickResultCostCell:new()
local m=g.priceIconFactory:getPriceIconPath(j)
l:setData(k,m)
a.listView_price:pushBackCustomItem(l.panel)
end
for n,o in pairs(d)do
local p=ShopCommonQuickResultCostCell:new()
local q=g.databaseManager.smallIconReader:getRowById(n)
local r=string.format("%s%s.png",g.resPathConst.GameImage,q.path)
p:setData(o,r)
a.listView_price:pushBackCustomItem(p.panel)
end
end
_B(_M,"showItems",4947,"getName",469) end)
_R("game/modules/shop/components/item/ShopCommonQuickItem",function(...) module(...,seeall("lib.Class"),_PS)
gid=nil
selecte_num=nil
dbShopItemId=nil
sort_id=nil
shop_item=nil
_B(_M,"ctor",950)
function setData(a,b,c,d,e)
a.gid=e["gid"]
a.dbShopItemId=b
a.selecte_num=c
a.sort_id=d
a.shop_item=e
end end)
_R("game/modules/shop/components/item/ShopItem",function(...) module(...,seeall("lib.Class"),_PS)
TemplateItem=_RS"item.TemplateItem"
dbShopItem=nil
dbShopId=0
dbShopItemId=0
gid=nil
buyNum=nil
price=nil
priceType=nil
goldTypeIconPath=nil
canBuyNum=nil
item_type=nil
itemData=nil
fragmentCount=nil
rewardFormat=nil
basePrice=nil
ignoreRed=nil
is_multi=nil
_B(_M,"ctor",3773)
function initShopData(a,b,c)
a.ignoreRed=false
if type(c)=="number"or type(c)=="string"then
local d=tonumber(c)or 0
c={id=d,idx=d,num=0}
elseif type(c)~="table"then
return false
end
a.dbShopId=b
a.gid=c["idx"]or c["id"]
a.dbShopItemId=tonumber(c["id"]or c["idx"])or c["id"]
a.buyNum=tonumber(c["num"])or 0
a.dbShopItem=g.shopManager and g.shopManager:findDBShopItem(a.dbShopId,a.dbShopItemId)or nil
if not a.dbShopItem then
return false
end
a.rewardFormat=a.dbShopItem.item_id_num[1]
for e,f in ipairs(a.dbShopItem.item_price)do
a["priceType"..e]=f[1]
a["price"..e]=f[2]
a["goldTypeIconPath"..e]=g.priceIconFactory:getPriceIconPath(f[1])
end
if a.dbShopItem.need_item and#a.dbShopItem.need_item>0 then
a["priceType2"]=a.dbShopItem.need_item[1][1]
a["price2"]=a.dbShopItem.need_item[1][3]
a["price2Id"]=a.dbShopItem.need_item[1][2]
local h=g.databaseManager.smallIconReader:getRowById(a["price2Id"])
a["goldTypeIconPath2"]=string.format("%s%s.png",g.resPathConst.GameImage,h.path)
end
a.basePrice=a.dbShopItem.item_price[1][2]
a:updateVipPrice()
a.item_type=a.rewardFormat[1]
if a.item_type==g.priceTypeConst.ITEM then
a.itemData=TemplateItem:new(a.rewardFormat[2],a.rewardFormat[3])
if a.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or a.itemData.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or a.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT or
a.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
a.fragmentCount=a.itemData.dbItem.frag_count
elseif a.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
if a.itemData.dbItem.composit_hero_id==nil then
a.fragmentCount=a.itemData.dbItem.frag_count or 80
else
local i=g.databaseManager.heroReader:getRowById(a.itemData.dbItem.composit_hero_id)
a.fragmentCount=(i and i.frag_count)or a.itemData.dbItem.frag_count or 80
end
end
elseif a.item_type==g.priceTypeConst.HERO then
a.itemData=g.databaseManager.heroReader:getRowById(a.rewardFormat[2])
a.itemData.num=a.rewardFormat[3]
elseif a.item_type==g.priceTypeConst.FASHION then
a.itemData=g.databaseManager.fashionReader:getRowById(a.rewardFormat[2])
a.itemData.num=a.rewardFormat[3]
else
print("其他资源")
end
end
_B(_M,"getCostItemMap",4005,"hasIncreaseGold",1787,"hasTwoPrice",1788)
function getCanBuyNum(a)
local b=a.dbShopItem.ware_buy_limit
if a.is_multi then
local c=g.databaseManager.currentConfigReader:getShopMultiRefresh()
b=b*c
end
if a.dbShopItem.vip_buy_increase and#a.dbShopItem.vip_buy_increase>0 then
local d=b+a:getCurrentBuyNum(a.dbShopItem.vip_buy_increase,g.mainData.userdata.vip)-a.buyNum
if d<0 then d=0 end
return d
elseif a.dbShopItem.ware_buy_limit==-1 then
return-1
else
local e=b-a.buyNum
if e<0 then e=0 end
return e
end
end
_B(_M,"getCurrentBuyNum",3642,"updateVipPrice",3700,"getCurrentIncreaseGold",3641,"updateStatus",3409,"getDiscount",1590,"getCurrentDiscount",3641,"getCostMoney",7134,"spendMoney",7491)
function checkMoney(a,b)
if a["priceType2"]and a["priceType2"]==g.priceTypeConst.ITEM then
local c=0
if g.itemFactory:getItemTypeByTid(a["price2Id"])==g.itemConsts.ITEM_TYPE_ARM then
c=g.mainData.bagData:getArmNumByTempId(a["price2Id"])
elseif g.itemFactory:getItemTypeByTid(a["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
c=g.mainData.bagData:getGodAnimalNumByTempId(a["price2Id"])
else
c=g.mainData.bagData:getNumByTempId(a["price2Id"])
end
if c<b*a["price2"]then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a["price2Id"]})
return false end
elseif a["priceType2"]and a["priceType2"]==g.priceTypeConst.HERO then
local d=g.mainData.herosData:getProgressHeroNum(a["price2Id"])
if d<b*a["price2"]then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=a["price2Id"]})
return false end
end
if a:hasIncreaseGold()then
local e=0
for f=a.buyNum,a.buyNum+b-1 do
e=e+a:getCurrentIncreaseGold(a.dbShopItem.increase_array,f)+a.basePrice
end
if not g.spendManager:checkIsEnoughByInfo(a.priceType1,e,true)then return false end
else
for h,i in ipairs(a.dbShopItem.item_price)do
if not g.spendManager:checkIsEnoughByInfo(i[1],b*i[2],true)then return false end
end
end
return true
end
_B(_M,"isActivate",2134)
function isNeed(a)
local b=a.item_type
if b==g.priceTypeConst.ITEM then
local c=a.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND then
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(c)
elseif g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
local d=g.itemFactory:getRecord(c).composit_id
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(d)
end
end
return false
end
_B(_M,"IsCanBuy",2966,"isCanReward",1899)
function getRewardByTb(a,b)
if b==nil or#b==0 then return lang("shop_item_reward_tip8"),true end
local c=b[1][1]
local d=b[1][2]
local e=b[1][3]
if c==g.shopConst.SHOP_REWARD_PLAYER_LEVEL then
return lang("shop_item_reward_tip1"),d<=g.mainData.userdata.level
elseif c==g.shopConst.SHOP_REWARD_ARENA_RANKING then
return lang("shop_item_reward_tip2"),g.mainData.arenaData:getBestPosition()<=d
elseif c==g.shopConst.SHOP_REWARD_LEGION_LEVEL then
return lang("shop_item_reward_tip3"),d<=g.mainData.legionData:getGuildLevel()
elseif c==g.shopConst.SHOP_REWARD_ITEM_USE_NUM then
return lang("shop_item_reward_tip4"),d<=g.mainData.rebelData:getItemUsedNum()
elseif c==g.shopConst.SHOP_REWARD_REBEL_SINGLE_DAMAGE then
return lang("shop_item_reward_tip5"),d<=(g.mainData.rebelData.max_damage or 0),true
elseif c==g.shopConst.SHOP_REWARD_TOWER_LEVEL then
return lang("shop_item_reward_tip6"),d<=(g.mainData.dotaData.normal_max_layer or 0)
elseif c==g.shopConst.SHOP_REWARD_VIP_LEVEL then
return lang("shop_item_reward_tip7"),d<=g.mainData.userdata.vip
elseif c==g.shopConst.SHOP_REWARD_GOD_ATTACK_NUM then
return lang("translate_898"),d<=(g.mainData.godArmCopyData:getTotalAttackCount()or 0)
elseif c==g.shopConst.SHOP_REWARD_GOD_DRAW_NUM then
return lang("translate_899"),d<=(g.mainData.godArmRaffleData:getRealRaffleNumById()or 0)
elseif c==g.shopConst.SHOP_REWARD_GOD_ATTACK_LAYER then
return lang("translate_900"),d<=(g.mainData.godArmCopyData:getMaxLayer()or 0)
elseif c==g.shopConst.SHOP_UNIFYWORLD_MYCOUNTRYRANK then
local f=(g.mainData.unifyWorldData:getUnifyWorldMyCountryRank()or 0)
return lang("translate_3005"),(d>=f and f~=0)and g.mainData.unifyWorldData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_UNIFYWORLD_MYSCORERANK then
local h=(g.mainData.unifyWorldData:getUnifyWorldMyScoreRank()or 0)
return lang("translate_3006"),(d>=h and h~=0)and g.mainData.unifyWorldData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_UNIFYWORLD_MYSCORE then
return lang("translate_3007"),(d<=(g.mainData.unifyWorldData:getUnifyWorldMyScore()or 0))and g.mainData.unifyWorldData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_UNIFYWORLD_MYSCORE_AND_MYSCORERANK then
local i=(g.mainData.unifyWorldData:getUnifyWorldMyScoreRank()or 0)
return lang("translate_3050"),((d>=i and i~=0)and e<=(g.mainData.unifyWorldData:getUnifyWorldMyScore()or 0))and g.mainData.unifyWorldData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_UNIFYWORLD_SHOP_OPEN then
return" ",g.mainData.unifyWorldData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_FIRSTRIDE_CAMPRANK then
local j=g.mainData.firstRideData:getInfo()
local k=j.my_camp_rank or 0
return lang("translate_3005"),(d>=k and k~=0)and g.mainData.shopFirstRideData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_FIRSTRIDE_SELFRANK then
local l=g.mainData.firstRideData:getInfo()
local m=(l.my_final_all_rank or 0)
return lang("translate_3006"),(d>=m and m~=0)and g.mainData.shopFirstRideData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_FIRSTRIDE_SELFSCORE then
local n=g.mainData.firstRideData:getInfo()
return lang("translate_3007"),(d<=(n.my_final_score or 0))and g.mainData.shopFirstRideData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_FIRSTRIDE_SELFRANK_SELFSCORE then
local o=g.mainData.firstRideData:getInfo()
local p=(o.my_final_all_rank or 0)
return lang("translate_3050"),((d>=p and p~=0)and e<=(o.my_final_score or 0))and g.mainData.shopFirstRideData:checkShopIsOpen()
elseif c==g.shopConst.SHOP_FIRSTRIDE_TIME then
return" ",g.mainData.shopFirstRideData:checkShopIsOpen()
else
return lang("shop_item_reward_tip8"),true
end
end
_B(_M,"checkMoneyEnoughtToBuy",8208) end)
_R("game/modules/shop/components/quick/ShopQuickChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_isSelect=nil
_data=nil
_type=nil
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
_B(_M,"ctor",1015,"initLayout",7827,"setProxy",583,"selected",6588,"setData",5436,"initTip",8164,"initSelected",6660,"addHeroIcon",5816,"addItemIcon",6164)
function setCellInfo(a,b)
a.lb_name:setText(b.name)
local c=g.mainData.bagData:getNumByTempId(b.id)
if a._type==1 then
a:addHeroIcon(b)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.init_quality)))
c=g.mainData.herosData:getHtidNum(b.id)
a.lb_own:setText(c)
elseif a._type==2 then
a:addItemIcon(b)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
if g.itemFactory:getItemTypeByTid(b.id)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
local d=g.databaseManager.heroReader:getRowById(b.composit_hero_id)
local e=d.frag_count
a.lb_own:setText(string.format("%s/%s",c,e))
else
a.lb_own:setText(c)
end
end
end
_B(_M,"setSelected",2,"cancelSelected",2,"clearData",778,"dispose",3026) end)
_R("game/modules/shop/components/quick/ShopQuickConfirmPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a.cost=c.cost
a.coin_type=c.coin_type
a.consume=c.consume
a.proxy=c.proxy
a.isQuickBuyConfirm=true
a:initPanel()
a.chooseImg:setVisible(false)
end
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_Shop_BuyTips")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=a.panel:getUIByName("Label_tips1")
a.chooseImg=a.panel:getUIByName("Image_choose")
b:setText(lang("translate_1620"))
a.bt_cancel=a.panel:getUIByName("Button_back")
a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_use=a.panel:getUIByName("Button_use")
a.bt_use:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Image_bg_choose"]=
function()
a:chooseHandler()
end
b["Button_back"]=
function()
a:close()
end
b["Button_use"]=
function()
g.shopManager.isQuickBuyConfirm=a.isQuickBuyConfirm
a:close()
g.moduleManager.open(g.panelNameConst.shopQuickResultPanel)
a.proxy:quickBuy(a.coin_type,a.cost,a.consume)
end
return b
end
function createTabSound(a)
local b={}
b["Image_bg_choose"]=65
b["Button_back"]=2
b["Button_use"]=2
return b
end
function chooseHandler(a)
if a.isQuickBuyConfirm then
a.isQuickBuyConfirm=false
a.chooseImg:setVisible(true)
else
a.isQuickBuyConfirm=true
a.chooseImg:setVisible(false)
end
end
function getName(a)return g.panelNameConst.shopQuickConfirmPanel end
_B(_M,"clear",221) end)
_R("game/modules/shop/components/quick/ShopQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PageNavigator=_RU"PageNavigatorUI"
ShopQuickChooseCell=_RM"shop.components.quick.ShopQuickChooseCell"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ctor",4727,"_init",3159,"_initlayout",8339,"setButtonNames",8245,"checkBagIsFull",7708,"_initListView",4843,"_initNavigator",6854,"cellCreater",5083,"_setTagButtons",7443,"onBtnCallback",2017,"createTabEvent",6836,"createTabSound",5703,"add500",3656,"reduce500",6419,"selected",7462,"quickBuy",8215,"dispose",3182,"getName",470) end)
_R("game/modules/shop/components/quick/ShopQuickResultCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a:setSize(CCSize(100,120))end
function setData(a,b,c)super.setData(a,b,c)a:createIcon(b,true)end
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(0,5))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b,c)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/shop/components/quick/ShopQuickResultPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopQuickResultCell=_RM"shop.components.quick.ShopQuickResultCell"
TemplateItem=_RS"item.TemplateItem"
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")
function ctor(a,b,c)
super.ctor(a,b)
a.spineSprite={}
a:loadRes()
a:initPanel()
a:startArm()
a:regNote()
end
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_Shop_shortcutBuy_show")
a:addWidget(a.panel)
a:initComp()
a:startArm()
end
function regNote(a)regNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,a.onQuickBuyOk,a)end
function removeNote(a)removeNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,a)end
function initComp(a)
a.buyPnl=a.panel:getUIByName("Panel_buy")
a.aniPnl=a.panel:getUIByName("Panel_animation")
a.armPnl=a.panel:getUIByName("Panel_location")
a.noPnl=a.panel:getUIByName("Panel_no")
a.refreshLab=a.panel:getUIByName("Label_refurbish")
local b={}
for c=1,3 do
local d={}
d.icon=a.panel:getUIByName("Image_use_icon"..c)
d.numLab=a.panel:getUIByName("Label_use"..c)
b[c]=d
end
a.resTb=b
local e=a.panel:getUIByName("ListView_show")
a.showLV=e
e:setDirection(1)
e:setTouchEnabled(true)
e:setBounceEnabled(true)
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLVA:regUI(e,a.ShopQuickResultCell,120,5,6,90,5)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
function startArm(a)
a.buyPnl:setVisible(false)
a.aniPnl:setVisible(true)
a.bgArm=g.uiEffectUtil:playArmature("kuaijiegoumaibgTX",nil,ccp(0,60),0,a.armPnl)
local b=EffectSpineSprite:new("haiwai_xiaoji","haiwai_xiaoji")
b:setPosition(ccp(0,-60))
a.bgArm:addChild(b)
b:playAnimation("STAND",true)
a.spineSprite[1]=b
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5))
a.icon:loadTexture(g.resPathConst.PublicSource.."word/public_word_zhengzaishuaxin.png")
a.icon:setPosition(ccp(0,-180))
a.bgArm:addChild(a.icon)
end
function onQuickBuyOk(a,b)
local c=b.data
a.buyPnl:setVisible(true)
a.aniPnl:setVisible(false)
a.refreshLab:setText(c.refreshNum)
for d=1,3 do
local e=c.costTb[d]
if e then
if e[1]==g.priceTypeConst.ITEM then
local f=TemplateItem:new(e[2])
local h=g.databaseManager.smallIconReader:getRowById(f.templateId)
a.resTb[d].icon:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,h.path))
else
a.resTb[d].icon:loadTexture(g.priceIconFactory:getPriceIconPath(e[1],6))
end
a.resTb[d].numLab:setText(e[3])
else
a.resTb[d].numLab:setVisible(false)
end
end
if next(c.reward)then
a.showLVA:resetData(c.reward)
a.noPnl:setVisible(false)
else
a.showLV:setVisible(false)
end
if c.refreshNum==0 then
g.alertSuspend:showAlert(lang("translate_1621"))
else
if not next(c.reward)then
g.alertSuspend:showAlert(lang("translate_1622"))
end
end
AudioEngine.playEffectByID(426)
end
_B(_M,"createTabEvent",2613,"createTabSound",1933)
function loadRes(a)g.assetManager:loadRes("common/kuaijiegoumaibgTX")end
function removeRes(a)g.assetManager:removeRes("common/kuaijiegoumaibgTX")end
function getName(a)return g.panelNameConst.shopQuickResultPanel end
function clear(a)
a:removeNote()
a:removeRes()
for b,c in ipairs(a.spineSprite)do
c:dispose()
end
if a.showLVA then
a.showLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/shop/components/refreshTip/ShopRefreshTip",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",3634,"initlayout",7969,"getTip",6517,"selected",4170,"createTabEvent",5223,"createTabSound",4393,"setRefreshTipStatus",1268,"dispose",1764,"getName",471) end)
_R("game/modules/shop/components/rewardTip/ShopRewardTip",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",3632,"initlayout",7638,"showTip",7901,"createTipText",7968,"_initPic",4155,"clearPic",3199,"addIcon",6464,"selected",4170,"createTabEvent",2654,"createTabSound",1985,"close",2914,"dispose",5267,"getName",472)
function getGuideName(a)return"ShopRewardTip"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",556,"_guideLogic",7915,"guideClear",4688) end)
_R("game/modules/shop/components/shopAutoSell/ShopAutoSellPanel",function(...) module(...,_SU"BasePanel",_PS)
AutoSellIcon=_RS"itemIcon.AutoSellIcon"
TemplateItem=_RS"item.TemplateItem"
ShopAutoSellProxy=_RM"shop.shopAutoSell.ShopAutoSellProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=ShopAutoSellProxy:ins()
local c={...}
a.proxy.sellGoodsTb=c[1]
a.proxy:parseDataToTmp(a.proxy.sellGoodsTb)
a:initLayout()
end
function initLayout(a)
a._cocosPanel=g.baseJsonUI:new("UI_Shop_Auto_Sell")
a._cocosPanel:setAnchorPoint(ccp(0,1))
a._cocosPanel:setPositionY(a._cocosPanel:getPositionY()+a._cocosPanel:getSize().height)
a._showPanel=a._cocosPanel:getUIByName("Panel_show")
a._showPanel:setAnchorPoint(ccp(0,1))
a._showPanel:setPositionY(a._showPanel:getPositionY()+a._showPanel:getSize().height)
a._bg=a._cocosPanel:getUIByName("Image_bg")
a._bg:setAnchorPoint(ccp(0,1))
a._bg:setPosition(ccp(a._bg:getPositionX()-a._bg:getSize().width/2,a._bg:getPositionY()+a._bg:getSize().height/2))
a._lblNote=a._cocosPanel:getUIByName("Label_note")
a._lblMoney=a._cocosPanel:getUIByName("Label_money")
a._close_bt=a._cocosPanel:getUIByName("Button_close")
a._ok_bt=a._cocosPanel:getUIByName("Button_ok")
a:addWidget(a._cocosPanel)
a:setOutSideClose(true)
a._cocosPanel:setPosition(ccp(400,500))
a:setSellData()
a._cocosPanel:addEvent(a:createTabEvent())
end
function setSellData(a)a:setShowPanel()a._lblMoney:setText(a.proxy.sellGetAllMoney)end
function createTabEvent(a)
local b={}
b["Button_close"]=function(...)a:close()end
b["Button_ok"]=function(...)a:_sell()end
return b
end
function _sell(a)a.proxy:sellGoods(a.proxy:getSendCmdTb())end
function setShowPanel(a)
local b=a.proxy:getTmpItemNum()
local c=175
local d=75
local e=0
local f=2
local h=math.ceil(b/f)
print(b,h)
a._showPanel:setSize(CCSizeMake((c+e)*f,(d+e)*h))
local i=a._showPanel:getSize().height
a._cocosPanel:setSize(CCSizeMake(a._cocosPanel:getSize().width,a._cocosPanel:getSize().height+i))
a._bg:setSize(CCSizeMake(a._bg:getSize().width,a._bg:getSize().height+i))
a._showPanel:setPositionY(a._showPanel:getPositionY()+i)
a._bg:setPositionY(a._bg:getPositionY()+i)
a._close_bt:setPositionY(a._close_bt:getPositionY()+i)
a._lblNote:setPositionY(a._lblNote:getPositionY()+i)
local j=1
for k,l in pairs(a.proxy.sellGoodsTmpMap)do
local m=TemplateItem:new()
m:initData(k,l)
local n=AutoSellIcon:new()
n:setItemInfo(m,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)
local o=j%f
local p=math.ceil(j/f)
n:setPosition(ccp((c+e)*(1-o),a._showPanel:getSize().height-(d+e)*p))
a._showPanel:addChild(n)
j=j+1
end
end
function dispose(a)
super.dispose(a)
a._cocosPanel=nil
a.proxy:resetData()
a.proxy=nil
end
function getName(a)return g.panelNameConst.shopAutoSellPanel end end)
_R("game/modules/shop/components/shopBuy/ShopBuyPanel",function(...) module(...,_SM"shop.BaseShopBuyPanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
_B(_M,"ctor",1532,"initLayout",8357)
function setBuyInfo(a,b)
a._data=b
a.icon=g.priceIconFactory:createIconByTable(b.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,true)
a.image_icon:addChild(a.icon)
if b.item_type==g.priceTypeConst.ITEM then
a.label_name:setText(b.itemData.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.dbItem.quality)))
a.label_ownNum:setText(g.mainData.bagData:getNumByTempId(b.itemData.templateId))
elseif b.item_type==g.priceTypeConst.HERO then
a.label_name:setText(b.itemData.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.init_quality)))
a.label_ownNum:setText(g.mainData.herosData:getHtidNum(b.itemData.id))
elseif b.item_type==g.priceTypeConst.FASHION then
a.label_name:setText(b.itemData.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.quality)))
local c=0
if g.mainData.userdata.dress_info[b.itemData.id]then
c=1
end
a.label_ownNum:setText(c)
else
a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(b.item_type,0))
local d,e=g.spendManager:checkIsEnoughByInfo(b.item_type,0,false)
a.label_ownNum:setText(e)
end
if b:getCanBuyNum()==-1 then
a.label_today:setVisible(false)
else
a.label_today:setVisible(true)
local f=" "
if b.dbShopItem.ware_type==0 then
f=""
else
local h=g.shopManager:findDBShopConfigById(b.dbShopId)
if h~=nil then
if h["refresh_day"]==1 then
f=lang("shop_item_ui_status_tip3")
elseif h["refresh_day"]==2 then
f=lang("translate_3051")
else
f=lang("shop_item_ui_status_tip2")
end
end
end
a.label_today:setText(string.format(lang("shop_item_ui_status_tip1"),f,b:getCanBuyNum()))
end
a._pageNavigator:regPageInfo(a:getBuyTimes(b),1)
a._pageNavigator:setCurrentPage(1)
local i=function(c)
a:setPriceStatus(b,c)
end
a._pageNavigator:addPageChangeCb(i)
a:setPriceStatus(b,1)
end
function setPriceStatus(a,b,c)
a.label_num:setText(c)
local d,e,f,g=a:getPriceStatus(b,c)
a.label_costNum1:setText(d)
a.img_smallIcon1:loadTexture(b.goldTypeIconPath1)
if e then a.label_costNum1:setColor(ccc3(0xfe,0x1a,0x0e))else a.label_costNum1:setColor(ccc3(0xff,0xff,0xff))end
if f then
a.panel_price2:setVisible(true)
a.label_costNum2:setText(f)
a.img_smallIcon2:loadTexture(b.goldTypeIconPath2)
if g then a.label_costNum2:setColor(ccc3(0xfe,0x1a,0x0e))else a.label_costNum2:setColor(ccc3(0xff,0xff,0xff))end
else
a.panel_price2:setVisible(false)
a.label_costNum1:setPositionY(a._labelposY-20)
a.img_smallIcon1:setPositionY(a._labelposY-40)
a.label_cost:setPositionY(a._labelposY-20)
end
if d<=0 then
a.label_costNum1:setVisible(false)
a.img_smallIcon1:setVisible(false)
a.label_costNum2:setPositionY(a._labelposY2+15)
a.img_smallIcon2:setPositionY(a._labelposY2-2)
end
end
_B(_M,"createTabEvent",6866,"createTabSound",6065)
function min(a)
a._pageNavigator:setCurrentPage(1)
a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())
end
function max(a)
a._pageNavigator:setCurrentPage(a:getBuyTimes(a._data))
a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())
end
function shopBuy(a)
if a.nextGuide then a:nextGuide()end
local b=a._pageNavigator:getCurrentPage()
a:shopBuyByNum(a._data,b)
a:close()
end
_B(_M,"addTen",3876,"reduceTen",3878)
function dispose(a)
a.panel=nil
a._pageNavigator=nil
super.dispose(a)
end
_B(_M,"getName",207) end)
_R("game/modules/shop/components/shopBuyUse/BuyItemUsePanel",function()return function(...) module(...,_SM"shop.BaseShopBuyPanel",_PS)GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"PageNavigator=require"ui.PageNavigatorUI"currentItem=nil
function ctor(a,b,c)super.ctor(a,b,c)a.itemId=c.id a.proxy=GoldShopProxy:ins()a.proxy:checkDataAvialable(function(...)local b=false for c,d in pairs(g.mainData.shopGoldData.shopItemsMap)do if d.itemData and d.itemData.templateId==a.itemId then a.currentItem=d b=true break end end if not b then end a.proxy.currentItem=a.currentItem a:init()end)end
function _addNoter(a)if not hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then regNotification(g.noteConst.BAG_DATA_CHANGE,a._update,a)end regNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a._refresh,a)end
function _removeNoter(a)if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end removeNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a)end
_B(_M,"init",1550)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_Shop_use"a.label_title=a.panel:getUIByName"Label_title"a.label_name=a.panel:getUIByName"Label_name"a.label_ownNum=a.panel:getUIByName"Label_ownNum"a.label_num=a.panel:getUIByName"Label_num"a.image_icon=a.panel:getUIByName"Image_icon"a.label_today=a.panel:getUIByName"Label_todayNum"a.label_cost_num=a.panel:getUIByName"Label_costNum"a.img_gold=a.panel:getUIByName"Image_gold"a.bt_use=a.panel:getUIByName"Button_use"a.bt_use:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(a.panel:getUIByName"Button_reduce",a.panel:getUIByName"Button_add",nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)local b=function(b)a:setPriceStatus(b)end a._pageNavigator:addPageChangeCb(b)a:setOutSideClose(true)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function initPanelData(a)if a.icon==nil then a.icon=g.priceIconFactory:createIconByTable(a.currentItem.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,true)a.image_icon:addChild(a.icon)else a.icon:removeFromParentAndCleanup(true)a.icon=nil a:initPanelData()return end a:_updateHasNum()a._pageNavigator:regPageInfo(a:getBuyTimes(a.currentItem)+a:hasItemNum(),1)a:setPriceStatus(1)a:setTodayBuyLabel()a.label_num:setText(a._pageNavigator:getCurrentPage())end
function setTodayBuyLabel(a)if a.currentItem:getCanBuyNum()==-1 then a.label_today:setVisible(false)else a.label_today:setVisible(true)a.label_today:setText(string.format(lang"world_team_15",a.currentItem:getCanBuyNum()))end end
_B(_M,"hasItemNum",2008,"_updateHasNum",6101,"createTabEvent",6392,"createTabSound",5388,"min",2338)
function max(a)a._pageNavigator:setCurrentPage(a._pageNavigator._totalNum or 1)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
_B(_M,"addTen",3432,"reduceTen",3433)
function setPriceStatus(a,b)a.label_num:setText(b)a.img_gold:loadTexture(a.currentItem.goldTypeIconPath1)if a:hasItemNum()>=b then a.label_cost_num:setText(0)a.label_num:setColor(ccc3(0xff,0xff,0xff))else local c,d=a:getPriceStatus(a.currentItem,b-a:hasItemNum())a.label_cost_num:setText(c)a.label_num:setColor(ccc3(0xfe,0x1a,0x0e))end end
_B(_M,"bath_use",6709,"dispose",3470,"getName",370)
function reOpen(a,b)if type(b)=="table"and b.id then a.itemId=b.id end a._isBuy=false a._hasUsed=false a._targetUseNum=nil for c,d in pairs(g.mainData.shopGoldData.shopItemsMap or{})do if d.itemData and d.itemData.templateId==a.itemId then a.currentItem=d break end end if a.currentItem then a.proxy.currentItem=a.currentItem a:initPanelData()end end
if not _patchedDeepAudit3V1_scripts_game_modules_shop_components_shopBuyUse_BuyItemUsePanel_lua then _patchedDeepAudit3V1_scripts_game_modules_shop_components_shopBuyUse_BuyItemUsePanel_lua=true local function e(a)if a.currentItem then return end local b=g.mainData and g.mainData.shopGoldData and g.mainData.shopGoldData.shopItemsMap if b then for c,d in pairs(b)do if d.itemData and d.itemData.templateId==a.itemId then a.currentItem=d break end end end if not a.currentItem and a.itemId then local e=g.itemFactory:getRecord(a.itemId)a.currentItem={item_type=g.priceTypeConst.ITEM,goldTypeIconPath1=g.priceIconFactory:getPriceIconPath(g.priceTypeConst.GOLD),itemData={templateId=a.itemId,dbItem=e or{name="",quality=1}},dbShopItem={item_id_num={{g.priceTypeConst.ITEM,a.itemId,1}},ware_limit={}},rewardFormat={g.priceTypeConst.ITEM,a.itemId,1},getCanBuyNum=function()return 0 end,getRewardByTb=function()return"",true end,checkMoney=function()return false end}end if a.proxy then a.proxy.currentItem=a.currentItem end end local h=initPanelData function initPanelData(a)e(a)if not a.currentItem then return end return h(a)end function use(a)e(a)if not a.currentItem then return end local b=tonumber(a._pageNavigator:getCurrentPage())or 1 if b<1 then b=1 end local c=tonumber(a:hasItemNum())or 0 if c>=b then a._isBuy=false a._hasUsed=true a:bath_use(b)else local d=b-c local f,h=a.currentItem:getRewardByTb(a.currentItem.dbShopItem.ware_limit)if h==false then g.alertSuspend:showAlert(string.format(f..lang"shop_buy_tip2",a.currentItem.dbShopItem.ware_limit[1][2],a.currentItem.dbShopItem.ware_limit[1][3]))return end if not a.currentItem:checkMoney(d)then return end if a.currentItem:getCanBuyNum()~=-1 and a.currentItem:getCanBuyNum()<=0 then g.alertSuspend:showAlert(lang"shop_buy_tip1")return end local i=a.currentItem.rewardFormat if i and g.mainData.bagData:bagIsFullByBagReward{{i[1],i[2],(i[3]or 1)*d}}then return end a._isBuy=true a._hasUsed=false a._targetUseNum=b a:shopBuyByNum(a.currentItem,d)end end function _update(a)a:_updateHasNum()if a._isBuy==true and not a._hasUsed then local b=a._targetUseNum or a._pageNavigator:getCurrentPage()if a:hasItemNum()>=b then a._hasUsed=true a._isBuy=false a:bath_use(b)end end end function _refresh(a,b)local c=b and b.data and b.data.ret if c=="auto"or c=="check"then a._isBuy=false a._hasUsed=false g.alertSuspend:showAlert(lang"shop_base_view_goods_timeout")a:close()return end AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)a:_updateHasNum()if a._isBuy and not a._hasUsed then local d=a._targetUseNum or a._pageNavigator:getCurrentPage()if a:hasItemNum()>=d then a._hasUsed=true a._isBuy=false a:bath_use(d)end end end end end end,true)
_R("game/modules/shop/components/shopCell/ShopItemUI",function(...) module(...,_SU"BaseListViewCell",_PS)
ShopItemIcon=_RS"itemIcon.ShopItemIcon"
_B(_M,"createInstance",239,"ctor",8218,"createTabEvent",4186,"createTabSound",3339,"_addNoter",3451,"_removeNoter",5037,"_updateCell",8135,"_updateHeroCell",4055,"_updateHasNum",8269)
function selected(a)
if a._goVip then
local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local c={
cancelCb=nil,
sureCb=b,
tip1=nil,
tip2=lang("shop_item_ui_buy_tip"),
cancelBtnText=lang("shop_item_ui_bt_tip1"),
sureBtnText=lang("shop_item_ui_bt_tip2")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)
else
if not a._data:checkMoney(1)then return end
if g.mainData.bagData:bagIsFullByBagReward({a._data.rewardFormat})then return end
a:_nextGuideStep()
a.callBack(a._data)
end
end
_B(_M,"setCallBack",573,"setData",3419,"clearData",779,"createArmature",5072,"addArmature",7434,"removeArmature",2235,"addIcon",6149,"getTip",7998,"checkShopType",6746)
function checkOnFormation(a)
local b=a._data.item_type
local c
if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
c=g.databaseManager.heroFragmentInfoReader:getRowById(d).composit_hero_id
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET then
c=d
return g.mainData.heroFormationData:isHaveItem(c)
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
c=g.databaseManager.petFragmentInfoReader:getRowById(d).composit_id
return g.mainData.heroFormationData:isHaveItem(c)
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
c=d
local e=g.mainData.heroFormationData:getGodAnimalData()
if e and next(e)then
for f,h in pairs(e)do
if h["dbItem"]["id"]==c then
return true
end
end
end
return false
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
c=g.databaseManager.godAnimalFragmentInfoReader:getRowById(d).composit_id
local i=g.mainData.heroFormationData:getGodAnimalData()
if i and next(i)then
for j,k in pairs(i)do
if k["dbItem"]["id"]==c then
return true
end
end
end
return false
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_BROCHURE then
c=d
return g.mainData.heroFormationData:isHaveBrochure(c)
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
c=g.databaseManager.brochureFragmentInfoReader:getRowById(d).composit_id
return g.mainData.heroFormationData:isHaveBrochure(c)
else
return false
end
elseif b==g.priceTypeConst.HERO then
c=a._data.rewardFormat[2]
end
return g.mainData.heroFormationData:isHaveHero(c)
end
function checkJiBan(a)
local b=a._data.item_type
local c
if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
c=g.databaseManager.heroFragmentInfoReader:getRowById(d).composit_hero_id
return g.mainData.heroFormationData:isUnionNeedHero(c)
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
c=g.databaseManager.treasureFragmentInfoReader:getRowById(d).composit_id
return g.mainData.heroFormationData:isUnionNeedArm(c)
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASURE then
return g.mainData.heroFormationData:isUnionNeedArm(c)
else
return false
end
elseif b==g.priceTypeConst.HERO then
c=a._data.rewardFormat[2]
return g.mainData.heroFormationData:isUnionNeedHero(c)
end
end
function checkNeed(a)
local b=a._data.item_type
if b==g.priceTypeConst.ITEM then
local c=a._data.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND then
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(c)
elseif g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
local d=g.itemFactory:getRecord(c).composit_id
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(d)
end
end
return false
end
function checkProtected(a)
local b=a._data.item_type
if b==g.priceTypeConst.ITEM then
local c=a._data.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
return g.mainData.heroFormationData:checkHasProtectionUnion(c)
elseif g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
local d=g.databaseManager.godAnimalFragmentInfoReader:getRowById(c).composit_id
return g.mainData.heroFormationData:checkHasProtectionUnion(d)
end
end
return false
end
function checkAwake(a)
local b=a._data.item_type
local c
if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
c=g.databaseManager.awakeFragmentInfoReader:getRowById(d).composit_id
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_AWAKE then
c=d
end
return g.mainData.heroFormationData:isNeedAwake(c)
end
return false
end
_B(_M,"getDiscountNum",3868,"setCellInfo",8114)
function setBuyTimesStatus(a)
a.lb_note:setVisible(false)
a.lb_times:setVisible(true)
a.panel_noMore:setVisible(false)
a._goVip=false
if a._data:getCanBuyNum()==-1 then
a.lb_times:setVisible(false)
else
local b
if a._data.dbShopItem.ware_type==0 then
b=""
else
local c=g.shopManager:findDBShopConfigById(a._data.dbShopId)
if c["refresh_day"]==1 then
b=lang("shop_item_ui_status_tip3")
elseif c["refresh_day"]==2 then
b=lang("translate_3051")
else
b=lang("shop_item_ui_status_tip2")
end
end
a.lb_times:setText(string.format(lang("shop_item_ui_status_tip1"),b,a._data:getCanBuyNum()))
if a._data:getCanBuyNum()==0 then
if a._data.dbShopItem.vip_buy_increase and#a._data.dbShopItem.vip_buy_increase>0 then
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then
a.panel_noMore:setVisible(true)
else
a.panel_noMore:setVisible(false)
a._goVip=true
end
else
a.panel_noMore:setVisible(true)
if a.icon then
a.icon:setTipsVisible(false)
end
end
end
end
end
_B(_M,"setBuyLimitStatus",7534,"checkBuy",7363,"dispose",1655,"_nextGuideStep",2426,"regNextGuideCb",561,"getGuideBtn",2573) end)
_R("game/modules/shop/crossBattleShop/CrossBattleShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
CrossBattleShopProxy=_RM"shop.crossBattleShop.CrossBattleShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=CrossBattleShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024,"showFinished",229)
function getName(a)return g.panelNameConst.crossBattleShopBuyPanel end end)
_R("game/modules/shop/crossBattleShop/CrossBattleShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
CrossBattleShopView=_RM"shop.crossBattleShop.CrossBattleShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=CrossBattleShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"showFinished",2,"dispose",2076)
function getName(a)return g.panelNameConst.crossBattleShopPanel end end)
_R("game/modules/shop/crossBattleShop/CrossBattleShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_CROSSBATTLE
a.bindableData=g.mainData.shopCrossBattleData
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/crossBattleShop/CrossBattleShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
CrossBattleShopProxy=_RM"shop.crossBattleShop.CrossBattleShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=CrossBattleShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init();end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/exchangeShop/ExchangeShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
ExchangeShopProxy=_RM"shop.exchangeShop.ExchangeShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=ExchangeShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
function shopBuy(a)
if a._data["priceType2"]and a._data["priceType2"]==g.priceTypeConst.ITEM then
if g.itemFactory:getItemTypeByTid(a._data["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
local b,c=g.mainData.bagData:getGodAnimaNumByTidToShop(a._data["price2Id"])
local d=a._pageNavigator:getCurrentPage()
if b+c==d then
local e=function()
super.shopBuy(a)
end
g.alertManager:showAlert(lang("translate_2904"),e,lang("friend_18"))
else
super.shopBuy(a)
end
else
super.shopBuy(a)
end
else
super.shopBuy(a)
end
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.exchangeShopBuyPanel end end)
_R("game/modules/shop/exchangeShop/ExchangeShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
ExchangeShopView=_RM"shop.exchangeShop.ExchangeShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=ExchangeShopView:new({closeCb=function()a:close()sendNotification(g.noteConst.TOWER_SHOP_CLOSE)end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.exchangeShopPanel end end)
_R("game/modules/shop/exchangeShop/ExchangeShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_EXCHANGE
a.bindableData=g.mainData.shopExchangeData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end
_B(_M,"getItemsByType",4808) end)
_R("game/modules/shop/exchangeShop/ExchangeShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
ExchangeShopProxy=_RM"shop.exchangeShop.ExchangeShopProxy"
TAB_TYPE={
FAMOUSHERO=1,
GODANIMAL=2,
BINGFU=3,
BINGSHU=4,
GUANZHI=5
}
function ctor(a,b)
super.ctor(a,b)
a.proxy=ExchangeShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)
a:init()
end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_EXCHANGE_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_EXCHANGE_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_EXCHANGE_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_EXCHANGE_REFRESH,a)
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_exchange_Panel")
a:addChild(a.panel)
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.button_famousHero=a.panel:getUIByName("Button_famousHero")
a.button_godAnimal=a.panel:getUIByName("Button_godAnimal")
a.button_bingfu=a.panel:getUIByName("Button_bingfu")
a.button_bingshu=a.panel:getUIByName("Button_bingshu")
a.button_guanzhi=a.panel:getUIByName("Button_guanzhi")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview_famousHero=a.panel:getUIByName("ListView_famousHero")
a.listView_godAnimal=a.panel:getUIByName("ListView_godAnimal")
a.listView_bingfu=a.panel:getUIByName("ListView_bingfu")
a.listView_bingshu=a.panel:getUIByName("ListView_bingshu")
a.listView_guanzhi=a.panel:getUIByName("ListView_guanzhi")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.button_famousHero:setTag(TAB_TYPE.FAMOUSHERO)
a.button_godAnimal:setTag(TAB_TYPE.GODANIMAL)
a.button_bingfu:setTag(TAB_TYPE.BINGFU)
a.button_bingshu:setTag(TAB_TYPE.BINGSHU)
a.button_guanzhi:setTag(TAB_TYPE.GUANZHI)
a.label_desc=a.panel:getUIByName("Label_desc")
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
function _initButtonQuickBuy(a)
local b=a.panel:getUIByName("Button_shortcutBuy")
b:setVisible(false)
end
_B(_M,"_initRefresh",7102)
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)
a._close()
end
b["Button_refresh"]=function(...)a:_refreshList()end
b["Button_shortcutBuy"]=function()a:_quickBuy()end
b["Button_explain"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,45)
end
return b
end
_B(_M,"createTabSound",5101)
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.button_famousHero]=function()a:onBtnCallback(TAB_TYPE.FAMOUSHERO)end
b[a.button_godAnimal]=function()a:onBtnCallback(TAB_TYPE.GODANIMAL)end
b[a.button_bingfu]=function()a:onBtnCallback(TAB_TYPE.BINGFU)end
b[a.button_bingshu]=function()a:onBtnCallback(TAB_TYPE.BINGSHU)end
b[a.button_guanzhi]=function()a:onBtnCallback(TAB_TYPE.GUANZHI)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.button_famousHero)
a.listview_famousHero:setVisible(true)
a.listView_godAnimal:setVisible(false)
a.listView_bingfu:setVisible(false)
a.listView_bingshu:setVisible(false)
a.listView_guanzhi:setVisible(false)
a.label_desc:setText(lang("translate_2865"))
end
function listViewDelay(a)
a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))
a:_startMotion(a._listViewAdapter,0.06)
end
function onBtnCallback(a,b)
a.listview_famousHero:setVisible(false)
a.listView_godAnimal:setVisible(false)
a.listView_bingfu:setVisible(false)
a.listView_bingshu:setVisible(false)
a.listView_guanzhi:setVisible(false)
if b==TAB_TYPE.FAMOUSHERO then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19081,1}},nil,true)
a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))
a:_startMotion(a._listViewAdapter)
a.listview_famousHero:setVisible(true)
a.label_desc:setText(lang("translate_2865"))
elseif b==TAB_TYPE.GODANIMAL then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19082,1}},nil,true)
a._listViewGodAnimal:resetData(a.proxy:getItemsByType(TAB_TYPE.GODANIMAL))
a:_startMotion(a._listViewGodAnimal)
a.listView_godAnimal:setVisible(true)
a.label_desc:setText(lang("translate_2866"))
elseif b==TAB_TYPE.BINGFU then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19093,1}},nil,true)
a._listViewBinfu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGFU))
a:_startMotion(a._listViewBinfu)
a.listView_bingfu:setVisible(true)
a.label_desc:setText(lang("translate_3097"))
elseif b==TAB_TYPE.BINGSHU then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19101,1}},nil,true)
a._listViewBinshu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGSHU))
a:_startMotion(a._listViewBinshu)
a.listView_bingshu:setVisible(true)
a.label_desc:setText(lang("translate_3114"))
elseif b==TAB_TYPE.GUANZHI then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19114,1}},nil,true)
a._listViewGuanzhi:resetData(a.proxy:getItemsByType(TAB_TYPE.GUANZHI))
a:_startMotion(a._listViewGuanzhi)
a.listView_guanzhi:setVisible(true)
a.label_desc:setText(lang("translate_3358"))
end
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview_famousHero,nil,121,2,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater1,a)
a._listViewGodAnimal=ListViewWithBaseCellAdapter:new()
a._listViewGodAnimal:regUI(a.listView_godAnimal,nil,121,2,2,472,0)
a._listViewGodAnimal:regCellCreater(a.cellCreater2,a)
a._listViewBinfu=ListViewWithBaseCellAdapter:new()
a._listViewBinfu:regUI(a.listView_bingfu,nil,121,2,2,472,0)
a._listViewBinfu:regCellCreater(a.cellCreater3,a)
a._listViewBinshu=ListViewWithBaseCellAdapter:new()
a._listViewBinshu:regUI(a.listView_bingshu,nil,121,2,2,472,0)
a._listViewBinshu:regCellCreater(a.cellCreater4,a)
a._listViewGuanzhi=ListViewWithBaseCellAdapter:new()
a._listViewGuanzhi:regUI(a.listView_guanzhi,nil,121,2,2,472,0)
a._listViewGuanzhi:regCellCreater(a.cellCreater5,a)
end
_B(_M,"cellCreater1",5484)
function cellCreater2(a,b,c)
local d=a._listViewGodAnimal:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater3(a,b,c)
local d=a._listViewBinfu:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater4(a,b,c)
local d=a._listViewBinshu:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater5(a,b,c)
local d=a._listViewGuanzhi:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function listview_update(a)
a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))
a._listViewGodAnimal:resetData(a.proxy:getItemsByType(TAB_TYPE.GODANIMAL))
a._listViewBinfu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGFU))
a._listViewBinshu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGSHU))
a._listViewGuanzhi:resetData(a.proxy:getItemsByType(TAB_TYPE.GUANZHI))
local b=a.tabButtons.currentBtn:getTag()
if b==TAB_TYPE.FAMOUSHERO then
a:_startMotion(a._listViewAdapter)
elseif b==TAB_TYPE.GODANIMAL then
a:_startMotion(a._listViewGodAnimal)
elseif b==TAB_TYPE.BINGFU then
a:_startMotion(a._listViewBinfu)
elseif b==TAB_TYPE.BINGSHU then
a:_startMotion(a._listViewBinshu)
elseif b==TAB_TYPE.GUANZHI then
a:_startMotion(a._listViewGuanzhi)
end
end
_B(_M,"_refresh",7291)
function _buy(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*c}
if a.currentSelect.dbShopItem.ware_type==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
if a.currentSelect.rewardFormat[1]~=g.priceTypeConst.ITEM and a.currentSelect.rewardFormat[1]~=g.priceTypeConst.HERO then
local f=a.tabButtons.currentBtn:getTag()
if f==TAB_TYPE.FAMOUSHERO then
a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))
elseif f==TAB_TYPE.GODANIMAL then
a._listViewGodAnimal:resetData(a.proxy:getItemsByType(TAB_TYPE.GODANIMAL))
elseif f==TAB_TYPE.BINGFU then
a._listViewBinfu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGFU))
elseif f==TAB_TYPE.BINGSHU then
a._listViewBinshu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGSHU))
elseif f==TAB_TYPE.GUANZHI then
a._listViewGuanzhi:resetData(a.proxy:getItemsByType(TAB_TYPE.GUANZHI))
end
end
a:checkRedPoint()
end
function dispose(a)
super.dispose(a)
a.proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._listViewGodAnimal then
a._listViewGodAnimal:dispose()
a._listViewGodAnimal=nil
end
if a._listViewBinfu then
a._listViewBinfu:dispose()
a._listViewBinfu=nil
end
if a._listViewBinshu then
a._listViewBinshu:dispose()
a._listViewBinshu=nil
end
if a._listViewGuanzhi then
a._listViewGuanzhi:dispose()
a._listViewGuanzhi=nil
end
end end)
_R("game/modules/shop/firstRideShop/FirstRideShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
FirstRideShopProxy=_RM"shop.firstRideShop.FirstRideShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=FirstRideShopProxy:ins()
a:_addNoter()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"_addNoter",2368,"_removeNoter",3596,"dispose",1024)
function getName(a)return g.panelNameConst.firstRideShopBuyPanel end end)
_R("game/modules/shop/firstRideShop/FirstRideShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
FirstRideShopProxy=_RM"shop.firstRideShop.FirstRideShopProxy"
FirstRideShopView=_RM"shop.firstRideShop.FirstRideShopView"
function ctor(a,b)
super.ctor(a,b)
a.proxy=FirstRideShopProxy:ins()
AudioEngine.playEffectByID(g.soundConst.SOUND_FIRST_RIDE_ENTER)
a.proxy:checkDataAvialable(function(...)
a.panel=FirstRideShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
a:_addNoter()
end)
end
_B(_M,"showFinished",3477)
function _addNoter(a)regNotification(g.shopConst.NOTE_FIRSTRIDE_CLOSE,a._closePanel,a)end
function _removeNoter(a)
if hasNotification(g.shopConst.NOTE_FIRSTRIDE_CLOSE,a)then
removeNotification(g.shopConst.NOTE_FIRSTRIDE_CLOSE,a)
end
end
_B(_M,"_closePanel",143,"dispose",3442)
function getName(a)return g.panelNameConst.firstRideShopPanel end end)
_R("game/modules/shop/firstRideShop/FirstRideShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_FIRSTRIDE
a.isShowBuyTip=true
a.bindableData=g.mainData.shopFirstRideData
end
_B(_M,"getGoodItemsByType",4808,"isForever",6,"getOpenTimes",924,"randomItems",1585,"randomFun",5077) end)
_R("game/modules/shop/firstRideShop/FirstRideShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
FirstRideShopProxy=_RM"shop.firstRideShop.FirstRideShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=FirstRideShopProxy:ins()
a:_initShopConfig()
a:check()
a.proxy:checkDataAvialable(function(...)
a:checkIsOpen()
end)
end
_B(_M,"checkIsOpen",3987,"_initButtons",2,"checkRedPoint",2,"_initLastTimer",5380,"_initCloseTime",4446,"_lessTimerCloseComplete",2801)
function getCloseLessTime(a)
local b=g.timeManager:getServerTime()
local c,d=g.mainData.shopFirstRideData:getShopOpenTime()
if d-b>0 then
return d-b
end
local e=g.mainData.shopFirstRideData:shopEndTime()-b
if e>0 then
return e
else
return 0
end
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_FIRSTRIDE_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_FIRSTRIDE_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
if hasNotification(g.shopConst.NOTE_FIRSTRIDE_BUY,a)then
removeNotification(g.shopConst.NOTE_FIRSTRIDE_BUY,a)
end
if hasNotification(g.shopConst.NOTE_FIRSTRIDE_REFRESH,a)then
removeNotification(g.shopConst.NOTE_FIRSTRIDE_REFRESH,a)
end
end
_B(_M,"_initLayout",7794,"_initRefresh",2)
function _initRefreshTime(a)
local b=g.timeManager:getServerTime()
local c,d=g.mainData.shopFirstRideData:getShopOpenTime()
if d-b>0 then
a.lb_note:setText(lang("translate_3052"))
else
a.lb_note:setText(lang("ui_3986"))
end
a._timeCloseLblAdapter:setLessTime(a:getCloseLessTime())
end
_B(_M,"createTabEvent",5458,"createTabSound",3337,"_initListView",4841,"cellCreater",5484,"_refresh",7370,"listview_update",3292,"_shopSelect",7457,"_buy",7854,"dispose",5093) end)
_R("game/modules/shop/gemShop/GemShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
GemShopProxy=_RM"shop.gemShop.GemShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=GemShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.gemShopBuyPanel end end)
_A("game/modules/shop/gemShop/GemShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")
_R("game/modules/shop/gemShop/GemShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
GemShopView=_RM"shop.gemShop.GemShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=GemShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.gemShopPanel end end)
_R("game/modules/shop/gemShop/GemShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_GEM
a.bindableData=g.mainData.shopGemData
a.isShowTip=true
a.isShowBuyTip=true
a.select=true
a:readQuickBuyData()
end end)
_R("game/modules/shop/gemShop/GemShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
GemShopProxy=_RM"shop.gemShop.GemShopProxy"
GemShopItemCell=_RM"shop.gemShop.GemShopItemCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=GemShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_GEM_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_GEM_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_GEM_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_GEM_REFRESH,a)
end
_B(_M,"_initListView",4842)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("GemShopItemCell")
if d~=nil then
return d
end
d=GemShopItemCell:new()
d:setCellType("GemShopItemCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_shopSelect",7914,"dispose",1024) end)
_R("game/modules/shop/godAnimalShop/GodAnimalShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
GodAnimalShopProxy=_RM"shop.godAnimalShop.GodAnimalShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=GodAnimalShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.godAnimalShopBuyPanel end end)
_A("game/modules/shop/godAnimalShop/GodAnimalShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")
_R("game/modules/shop/godAnimalShop/GodAnimalShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
GodAnimalShopView=_RM"shop.godAnimalShop.GodAnimalShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=GodAnimalShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.godAnimalShopPanel end end)
_R("game/modules/shop/godAnimalShop/GodAnimalShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_GOD_ANIMAL
a.bindableData=g.mainData.shopGodAnimalData
a.isShowTip=true
a.isShowBuyTip=true
a.select=true
a:readQuickBuyData()
end end)
_R("game/modules/shop/godAnimalShop/GodAnimalShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
GodAnimalShopProxy=_RM"shop.godAnimalShop.GodAnimalShopProxy"
GodAnimalShopItemCell=_RM"shop.godAnimalShop.GodAnimalShopItemCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=GodAnimalShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_REFRESH,a)
end
_B(_M,"_initListView",4842)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("GodAnimalShopItemCell")
if d~=nil then
return d
end
d=GodAnimalShopItemCell:new()
d:setCellType("GodAnimalShopItemCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_shopSelect",7914,"dispose",1024) end)
_R("game/modules/shop/godShop/GodShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
GodShopProxy=_RM"shop.godShop.GodShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=GodShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.godShopBuyPanel end end)
_R("game/modules/shop/godShop/GodShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
GodShopView=_RM"shop.godShop.GodShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=GodShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.godShopPanel end end)
_R("game/modules/shop/godShop/GodShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_GOD
a.bindableData=g.mainData.shopGodData
a.isShowRewardTip=false
a:readCommonQuickBuyData()
end
_B(_M,"getGoodItemsByType",4808) end)
_R("game/modules/shop/godShop/GodShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
GodShopProxy=_RM"shop.godShop.GodShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.armFlag1=true
a.armFlag2=true
a.proxy=GodShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)
a:init()
end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_GOD_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_GOD_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_GOD_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_GOD_REFRESH,a)
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_Panel_equip")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.bt_arm1=a.panel:getUIByName("Button_purple")
a.bt_arm2=a.panel:getUIByName("Button_orange")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_reward=a.panel:getUIByName("ListView_reward")
a.listview_purple=a.panel:getUIByName("ListView_purple")
a.listview_orange=a.panel:getUIByName("ListView_orange")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.bt_shop:setTag(g.shopConst.BT_SHOP)
a.bt_reward:setTag(g.shopConst.BT_REWARD)
a.bt_arm1:setTag(g.shopConst.BT_ARM1)
a.bt_arm2:setTag(g.shopConst.BT_ARM2)
a:addChild(a.panel)
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bt_reward:setVisible(false)
a.bt_arm1:setVisible(false)
a.bt_arm2:setVisible(false)
a:_initButtonQuickBuy()
end
_B(_M,"_initRefresh",7102,"createTabEvent",6834,"createTabSound",5101)
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_shop]=function()a:onBtnCallback(g.shopConst.BT_SHOP)end
b[a.bt_reward]=function()
a:onBtnCallback(g.shopConst.BT_REWARD)
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()
end
b[a.bt_arm1]=function()a:onBtnCallback(g.shopConst.BT_ARM1)end
b[a.bt_arm2]=function()a:onBtnCallback(g.shopConst.BT_ARM2)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_shop)
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.listview_purple:setVisible(false)
a.listview_orange:setVisible(false)
end
_B(_M,"listViewDelay",4035,"onBtnCallback",8219,"_initListView",7790,"cellCreater1",5484,"cellCreater2",5487,"cellCreater3",5485,"cellCreater4",5486)
function listview_update(a)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.GOODSITEM))
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
end
_B(_M,"_buy",8259)
function dispose(a)
super.dispose(a)
a.proxy=nil
a.armFlag1=nil
a.armFlag2=nil
if a._listViewAdapterArm1 then
a._listViewAdapterArm1:dispose()
a._listViewAdapterArm1=nil
end
if a._listViewAdapterArm2 then
a._listViewAdapterArm2:dispose()
a._listViewAdapterArm2=nil
end
end end)
