local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local
_SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/shop/BaseShopBuyPanel",
function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",1532,"initLayout",2,"_addNoter",3481,"_removeNoter",2824,
"_updateHasNum",2,"getBuyTimes",7219,"getBuyNums",7551,"getHasPrice",7825,"getPriceStatus",3869,"getPrice",6382,
"getVipPrice",5948,"shopBuyByNum",7665,"dispose",1554,"getName",207)end)_R("game/modules/shop/BaseShopPanel",function(
...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",944)function panelReady(a)super.panelReady(a)end function playShopSound(a)
local cfg=a.panel and a.panel.proxy and g.shopManager:findDBShopConfigById(a.panel.proxy.shopType)local b=cfg and cfg.sound_id
if(b)then a.soundId=AudioEngine.playEffectByID(b)end end _B(_M,"removeShopSound",2585)function dispose(a)a:removeShopSound()
super.dispose(a)end _B(_M,"getName",207)end)_R("game/modules/shop/BaseShopProxy",function()return function(...)module(
...,seeall("core.BaseProxy"),package.seeall)ShopCommonQuickItem=require(
"game.modules.shop.components.item.ShopCommonQuickItem")function ins(self)self._ins=self._ins or self:new()return self._ins
end function ctor(self)super.ctor(self)self.isShowTip=false self.isShowRewardTip=false self.isShowBuyTip=false self.select
=false self.selectedHerosMap={}self.selectedItemsMap={}self.selectedCommonItemsMap={}self.sort_id=0 regNotification(g.noteConst.NOYR_CLEAR_CHECK_DATA,
self.resetCommonQuickBuyData,self)end local function _udGet(k)local ud=CCUserDefault and CCUserDefault.sharedUserDefault and CCUserDefault:sharedUserDefault()if not ud or not ud.getStringForKey then return""end local ok,v=pcall(ud.getStringForKey,ud,k,"")return(ok and type(v)=="string")and v or""end local function _udSet(k,v)local ud=CCUserDefault and CCUserDefault.sharedUserDefault and CCUserDefault:sharedUserDefault()if not ud or not ud.setStringForKey then return end pcall(ud.setStringForKey,ud,k,tostring(v or""))if ud.flush then pcall(ud.flush,ud)end end function _getQuickUserKey(self,kind)local isTm=(self.bindableData and self.bindableData._isTM)or(g and g.isTM)or false local md=isTm and(g and g.mainData_TM)or(g and g.mainData)local uid=(md and md.userdata and md.userdata.uid)or(g and g.pid)or"0"return"omg3q_shop_"..tostring(kind).."_"..(isTm and"tm_" or"m_")..tostring(uid).."_"..tostring(self.shopType or 0)end function _findShopItem(self,gid,dbId)local m=self.bindableData and self.bindableData.shopItemsMap if type(m)~="table"then return nil end if dbId~=nil and m[dbId]then return m[dbId]end if gid~=nil and m[gid]then return m[gid]end for _,v in pairs(m)do if type(v)=="table"and((dbId~=nil and v.dbShopItemId==dbId)or(gid~=nil and v.gid==gid))then return v end end return nil end function resetCommonQuickBuyData(self)self.selectedCommonItemsMap={}self._commonQuickLoaded=false self._commonQuickMapRef=nil self:readCommonQuickBuyData()
end function saveCommonQuickBuyData(self)if not self.shopType then return end local tb=self:getCommonQuickTb()local gl=self:getNormalAutoBuyGoldLimit()if self.bindableData then self.bindableData.normal_auto_buy=tb self.bindableData.normal_auto_buy_gold_limit=gl end local parts={}for i=1,#tb do local e=tb[i]parts[i]=tostring(e[1]or 0)..":"..tostring(e[2]or 0)..":"..tostring(e[3]or 1)end _udSet(self:_getQuickUserKey("cq"),"v1|"..tostring(gl).."|"..table.concat(parts,","))end function ensureCommonQuickLoaded(self)local m=self.bindableData and self.bindableData.shopItemsMap if type(m)~="table"or next(m)==nil then return end if not self._commonQuickLoaded or self._commonQuickMapRef~=m then self:readCommonQuickBuyData()end end function readCommonQuickBuyData(self)if not self.bindableData then return end local m=self.bindableData.shopItemsMap if type(m)~="table"or next(m)==nil then return end self._commonQuickLoaded=true self._commonQuickMapRef=m self.selectedCommonItemsMap={}self.sort_id=0 local raw=_udGet(self:_getQuickUserKey("cq"))local buy_items=nil if string.sub(raw,1,3)=="v1|"then local glStr,listStr=string.match(raw,"^v1|([^|]*)|(.*)$")local gl=tonumber(glStr)if gl and gl>0 then self.bindableData.normal_auto_buy_gold_limit=gl end buy_items={}if listStr and listStr~=""then for tok in string.gmatch(listStr,"[^,]+")do local g1,d1,n1=string.match(tok,"^([^:]+):([^:]+):([^:]+)$")local gid,dbId,num=tonumber(g1),tonumber(d1),tonumber(n1)if dbId or gid then buy_items[#buy_items+1]={gid or dbId,dbId or gid,math.max(1,num or 1)}end end end self.bindableData.normal_auto_buy=buy_items else buy_items=self.bindableData.normal_auto_buy or{}end for index,info in ipairs(buy_items)do local gid,dbShopItemId,selecte_num=tonumber(info[1]),tonumber(info[2]),tonumber(info[3])or 1 local item_info=self:_findShopItem(gid,dbShopItemId)if(item_info)then local quick_item=self.ShopCommonQuickItem:new()self.sort_id=index local maxN=item_info.getCanBuyNum and item_info:getCanBuyNum()or-1 if maxN>0 and selecte_num>maxN then selecte_num=maxN end if selecte_num<1 then selecte_num=1 end quick_item:setData(item_info.dbShopItemId or dbShopItemId,selecte_num,self.sort_id,item_info)self.selectedCommonItemsMap[item_info["gid"]]=quick_item end end end function getNormalAutoBuyGoldLimit(self)local gold_limit=self.bindableData and
tonumber(self.bindableData.normal_auto_buy_gold_limit)or 0 if gold_limit>0 then return gold_limit else return 100 end
end function setNormalAutoBuyGoldLimit(self,value)if self.bindableData then self.bindableData.normal_auto_buy_gold_limit=value end self:saveCommonQuickBuyData()end function
pushCommonItemInMap(self,info)self.sort_id=self.sort_id+1 info.sort_id=self.sort_id self.selectedCommonItemsMap[info.gid]
=info self:saveCommonQuickBuyData()end function popCommonItemFromMap(self,info)self.selectedCommonItemsMap[info.gid]=nil self:saveCommonQuickBuyData()end function saveQuickBuySettings(self,s1,s2,s3,goldLimit)if not self.shopType then return end local p=self._quickBuyPrefs or{s1=true,s2=false,s3=false,goldLimit=0}if s1~=nil then p.s1=s1 and true or false end if s2~=nil then p.s2=s2 and true or false end if s3~=nil then p.s3=s3 and true or false end if goldLimit~=nil then p.goldLimit=tonumber(goldLimit)or 0 end self._quickBuyPrefs=p local items,heros={},{}for id in pairs(self.selectedItemsMap or{})do items[#items+1]=tonumber(id)or id end for id in pairs(self.selectedHerosMap or{})do heros[#heros+1]=tonumber(id)or id end table.sort(items)table.sort(heros)if self.bindableData then self.bindableData.quick_buy_item=items self.bindableData.quick_buy_hero=heros end local is1=p.s1 and"1"or"0"local is2=p.s2 and"1"or"0"local is3=p.s3 and"1"or"0"local iParts,hParts={},{}for i=1,#items do iParts[i]=tostring(items[i])end for i=1,#heros do hParts[i]=tostring(heros[i])end _udSet(self:_getQuickUserKey("qb"),"v1|"..is1..":"..is2..":"..is3..":"..tostring(p.goldLimit or 0).."|"..table.concat(iParts,",").."|"..table.concat(hParts,","))end function ensureQuickBuyLoaded(self)if not self._quickBuyLoaded then self:readQuickBuyData()end end function
readQuickBuyData(self)if not self.bindableData then return end local raw=_udGet(self:_getQuickUserKey("qb"))local isTm=(self.bindableData and self.bindableData._isTM)or(g and g.isTM)or false local itFac=isTm and(g and g.itemFactory_TM or g.itemFactory)or g.itemFactory local dbMgr=isTm and(g and g.databaseManager_TM or g.databaseManager)or g.databaseManager local quick_buy_item=nil local quick_buy_hero=nil if string.sub(raw,1,3)=="v1|"then local prefStr,iStr,hStr=string.match(raw,"^v1|([^|]*)|([^|]*)|(.*)$")if prefStr then local a1,a2,a3,gl=string.match(prefStr,"^([01]):([01]):([01]):(.*)$")if a1 then self._quickBuyPrefs={s1=(a1=="1"),s2=(a2=="1"),s3=(a3=="1"),goldLimit=tonumber(gl)or 0}end end quick_buy_item={}quick_buy_hero={}if iStr and iStr~=""then for tok in string.gmatch(iStr,"[^,]+")do local n=tonumber(tok)if n then quick_buy_item[#quick_buy_item+1]=n end end end if hStr and hStr~=""then for tok in string.gmatch(hStr,"[^,]+")do local n=tonumber(tok)if n then quick_buy_hero[#quick_buy_hero+1]=n end end end self._quickBuyLoaded=true else if not self.bindableData.isok and not self.bindableData.quick_buy_item and not self.bindableData.quick_buy_hero then return end self._quickBuyLoaded=true quick_buy_item=self.bindableData.quick_buy_item or{}quick_buy_hero=self.bindableData.quick_buy_hero or{}if self.bindableData.quick_buy_cost~=nil or self.bindableData.quick_buy_coin_type~=nil then local ct=tonumber(self.bindableData.quick_buy_coin_type)or 2 local gc=tonumber(self.bindableData.quick_buy_cost)or 0 self._quickBuyPrefs={s1=(ct~=1),s2=false,s3=(ct==1 or ct==3),goldLimit=gc}end end self.selectedItemsMap={}self.selectedHerosMap={}for _,id in ipairs(quick_buy_item)do local nid=tonumber(id)or id local info=itFac and itFac:getRecord(nid)if info then self.selectedItemsMap[nid]=info end end for _,
id in ipairs(quick_buy_hero)do local nid=tonumber(id)or id local info=dbMgr and dbMgr.heroReader and dbMgr.heroReader:getRowById(nid)if info then self.selectedHerosMap[nid]=info end end
end function essentialData(self)return{g.mainData.userdata,g.mainData.bagData,g.mainData.legionData,g.mainData.arenaData,
g.mainData.dotaData,g.mainData.rebelData,g.mainData.godArmCopyData,g.mainData.godArmRaffleData,g.mainData.heroLegendBookData,
self.bindableData}end function getItemsData(self)local _data={}local level=g.mainData.userdata.level for _,rewardData in
ipairs(self:getDataByMap(self.bindableData.shopItemsMap))do if level>=(rewardData.dbShopItem.client_show_limit or 0)then
table.insert(_data,rewardData)end end self:sortGoodData(_data)return _data end function getGidItemsMap(self)local map={}
local level=g.mainData.userdata.level for _,rewardData in ipairs(self:getDataByMap(self.bindableData.shopItemsMap))do if
level>=(rewardData.dbShopItem.client_show_limit or 0)then map[rewardData["gid"]]=rewardData end end return map end
function sortGoodData(self,arr)table.sort(arr,function(target1,target2)local isNeed1=target1:isNeed()local isNeed2=
target2:isNeed()if isNeed1==true and isNeed2==false then return true elseif isNeed1==false and isNeed2==true then return
false end if target1.dbShopItem.item_sort_id~=target2.dbShopItem.item_sort_id then return target1.dbShopItem.item_sort_id
<target2.dbShopItem.item_sort_id end end)end function getRewardData(self)local _data={}local level=g.mainData.userdata.level
for _,rewardData in ipairs(self:getDataByMap(self.bindableData.rewardItemsMap))do if level>=(rewardData.dbShopItem.show_limit
or 0)then table.insert(_data,rewardData)end end self:sortData(_data)for _,rewardItem in ipairs(_data)do if rewardItem:isCanReward()
==false then self.tipRewardItem=rewardItem break end end return _data end function sortData(self,arr)table.sort(arr,
function(target1,target2)local isCanBuy1=target1:IsCanBuy()local isCanBuy2=target2:IsCanBuy()if isCanBuy1==true and
isCanBuy2==false then return true elseif isCanBuy1==false and isCanBuy2==true then return false end local isCanReward1=
target1:isCanReward()local isCanReward2=target2:isCanReward()if isCanReward1==true and isCanReward2==false then return
true elseif isCanReward1==false and isCanReward2==true then return false end if target1.dbShopItem.item_sort_id~=target2.dbShopItem.item_sort_id
then return target1.dbShopItem.item_sort_id<target2.dbShopItem.item_sort_id end end)end function getDataByMap(self,map)
local data={}for id,item in ipairsByKey(toarray(map))do table.insert(data,item)end return data end function
checkFormationAndAwake(self)if self.bindableData.shopItemsMap==nil then return end for _,item in pairs(self.bindableData.shopItemsMap)
do local _flag,_type=self:checkOnFormation(item)if _flag==true then if item:IsCanBuy()==false then return end if item.item_type
==g.priceTypeConst.ITEM then if _type==g.itemConsts.ITEM_TYPE_PET_FRAGMENT or _type==g.itemConsts.ITEM_TYPE_PET then
return g.shopConst.TIP_TYPE3 elseif _type==g.itemConsts.ITEM_TYPE_GOD_ANIMAL or _type==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then return g.shopConst.TIP_TYPE4 elseif _type==g.itemConsts.ITEM_TYPE_BROCHURE or _type==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT
then return g.shopConst.TIP_TYPE5 elseif _type==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then return g.shopConst.TIP_TYPE1
end else return g.shopConst.TIP_TYPE1 end end if self:checkAwake(item)==true then if item:IsCanBuy()==false then return
end return g.shopConst.TIP_TYPE2 end end return nil end function checkOnFormation(self,data)local type=data.item_type
local id if type==g.priceTypeConst.ITEM then local tid=data.rewardFormat[2]if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then id=g.databaseManager.heroFragmentInfoReader:getRowById(tid).composit_hero_id return g.mainData.heroFormationData:isHaveHero(
id),g.itemConsts.ITEM_TYPE_HEROFRAGMENT elseif g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_PET then id=
tid return g.mainData.heroFormationData:isHaveItem(id),g.itemConsts.ITEM_TYPE_PET elseif g.itemFactory:getItemTypeByTid(
tid)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then id=g.databaseManager.petFragmentInfoReader:getRowById(tid).composit_id
return g.mainData.heroFormationData:isHaveItem(id),g.itemConsts.ITEM_TYPE_PET_FRAGMENT elseif g.itemFactory:getItemTypeByTid(
tid)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then id=tid local _godAnimal=g.mainData.heroFormationData:getGodAnimalData()if
_godAnimal and next(_godAnimal)then for k,v in pairs(_godAnimal)do if v["dbItem"]["id"]==id then return true,g.itemConsts.ITEM_TYPE_GOD_ANIMAL
end end end return false,g.itemConsts.ITEM_TYPE_GOD_ANIMAL elseif g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then id=g.databaseManager.godAnimalFragmentInfoReader:getRowById(tid).composit_id local _godAnimal=g.mainData.heroFormationData:getGodAnimalData()
if _godAnimal and next(_godAnimal)then for k,v in pairs(_godAnimal)do if v["dbItem"]["id"]==id then return true,g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
end end end return false,g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT elseif g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_BROCHURE
then id=tid return g.mainData.heroFormationData:isHaveBrochure(id),g.itemConsts.ITEM_TYPE_BROCHURE elseif g.itemFactory:getItemTypeByTid(
tid)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then id=g.databaseManager.brochureFragmentInfoReader:getRowById(tid).composit_id
return g.mainData.heroFormationData:isHaveBrochure(id),g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT else return false end
elseif type==g.priceTypeConst.HERO then id=data.rewardFormat[2]return g.mainData.heroFormationData:isHaveHero(id)end end
function checkAwake(self,data)local type=data.item_type local id if type==g.priceTypeConst.ITEM then local tid=data.rewardFormat[
2]if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then id=g.databaseManager.awakeFragmentInfoReader:getRowById(
tid).composit_id elseif g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_AWAKE then id=tid end return g.mainData.heroFormationData:isNeedAwake(
id)end return false end function multiRefresh(self,coin_type,cost)g.network:sendMsg("shop.multiRefresh",function(ret,
args)self:onMultiRefresh(ret,args,coin_type,cost)end,{self.shopType})end function onMultiRefresh(self,ret,args,coin_type,
cost)if ret["ret"]=="ok"then self.bindableData.is_multi=true for key,value in pairs(ret["cos_type"])do if key==g.shopConst.SHOP_REFRESH_TYPE_FREE
then self.bindableData.refresh_free_num=self.bindableData.refresh_free_num+value elseif key==g.shopConst.SHOP_REFRESH_TYPE_ITEM
then self.bindableData.refresh_item_num=self.bindableData.refresh_item_num+value elseif key==g.shopConst.SHOP_REFRESH_TYPE_MONEY
then self.bindableData.refresh_num=self.bindableData.refresh_num+value elseif key==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE
then self.bindableData:checkFreeTimer()self.bindableData.free_num=self.bindableData.free_num-value end end g.spendManager:spendByInfo(
coin_type,cost)self.bindableData:updateData(ret["va_shop"],ret["goods_key"])sendNotification(self:getNoteCommandRefresh(),{
refreshType="multi"})end end function refreshMethodName(self)return g.netConst.CS_SHOP_REFRESH end function
refreshShopList(self)g.network:sendMsg(self:refreshMethodName(),function(ret,args)self:onRefreshData(ret,args)end,{self.shopType})
end function onRefreshData(self,ret,args)if ret["ret"]=="time"then Logger.showTrace("自动刷新")self.bindableData:updateData(
ret["va_shop"],ret["goods_key"])sendNotification(self:getNoteCommandRefresh(),{refreshType="auto"})elseif ret["ret"]==
"ok"then self.bindableData.is_multi=false local tmp_type=ret["cos_type"]if tmp_type==g.shopConst.SHOP_REFRESH_TYPE_FREE
then self.bindableData.refresh_free_num=self.bindableData.refresh_free_num+1 elseif tmp_type==g.shopConst.SHOP_REFRESH_TYPE_ITEM
then self.bindableData.refresh_item_num=self.bindableData.refresh_item_num+1 elseif tmp_type==g.shopConst.SHOP_REFRESH_TYPE_MONEY
then self.bindableData.refresh_num=self.bindableData.refresh_num+1 elseif tmp_type==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE
then self.bindableData:checkFreeTimer()self.bindableData.free_num=self.bindableData.free_num-1 end self.bindableData:updateData(
ret["va_shop"],ret["goods_key"])sendNotification(self:getNoteCommandRefresh(),{refreshType="ok",type=tmp_type})end end
function getRefreshItemStatus(self)local shop=g.shopManager:findDBShopConfigById(self.shopType)local refreshTb=shop.refresh_item_id_num
local refreshItemId,refreshItemFlag,refreshItemNum,item_has_num if#refreshTb>0 then refreshItemId=refreshTb[1]
refreshItemNum=tonumber(refreshTb[2])item_has_num=g.mainData.bagData:getNumByTempId(refreshItemId)refreshItemFlag=(
item_has_num>=refreshItemNum)return refreshItemFlag,item_has_num end return false,0 end function getRefreshNum(self)
return self.bindableData:getRefreshMaxNum()-self.bindableData.refresh_item_num-self.bindableData.refresh_num end
function getRefreshMaxNum(self)return self.bindableData:getRefreshMaxNum()end function getConstFreeTimes(self)return
self.bindableData:getConstFreeTimes()end function getFreeTimes(self)return self.bindableData:getFreeTimes()end function
checkRefreshNum(self)return self.bindableData:checkRefreshNum()end function getFreeNum(self)return self.bindableData.free_num
or 0 end function buyMethodName(self)return g.netConst.CS_SHOP_BUY end function shopBuy(self,idx,id,buyNum,goods_key)if
not self.currentItem:checkMoney(buyNum)then return end local reward=self.currentItem.rewardFormat if g.mainData.bagData:bagIsFullByBagReward({{
reward[1],reward[2],reward[3]*buyNum}})then return end local goods_key=goods_key or self.bindableData.goods_key local
time=CCDirector:getCurrentTime()g.network:sendMsg(self:buyMethodName(),function(ret,args)self:onBuyData(ret,args)end,{
self.shopType,goods_key,idx,id,buyNum})end function onBuyData(self,ret,args)if ret["ret"]=="ok"then if self.getGuideName
then g.guideManager:register(self)end self.currentItem:updateStatus(args[5])self.bindableData:checkRedPoint()if ret[
"arr_del_hid"]then g.mainData.herosData:delHeroInfo(ret["arr_del_hid"])end sendNotification(self:getNoteCommandBuy(),{
buyNum=args[5]})elseif ret["ret"]=="time"then sendNotification(self:getNoteCommandBuy(),{buyNum=args[5],ret="auto"})self.bindableData:updateData(
ret["va_shop"],ret["goods_key"])sendNotification(self:getNoteCommandRefresh(),{refreshType="auto"})elseif ret["ret"]==
"check"then sendNotification(self:getNoteCommandBuy(),{buyNum=args[5],ret="check"})end end function useMethodName(self)
return g.netConst.CS_SHOP_USE end function shopUse(self,tid,num,cb)g.network:sendMsg(self:useMethodName(),function(ret,
args)self:onUseData(ret,args,cb)end,{tid,num})end function onUseData(self,ret,args,cb)for key,value in pairs(ret)do if
"item"==key or"treasure_fragment"==key then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.util:parseDropsToTable(
ret))break elseif"hero"==key then g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,g.util:parseDropsToTable(
ret))break else if"execution"==key or"energy"==key then AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)end g.rewardManager:addRewardsByFixTb(
g.util:parseDropsToTable(ret),true)break end end sendNotification(g.shopConst.NOTE_SHOP_USE)if cb then cb()end end local
SHOP_NOTE_SPECS={{"SHOP_TYPE_ARENA","NOTE_SHOP_ARENA_BUY","NOTE_SHOP_ARENA_REFRESH"},{"SHOP_TYPE_SOUL",
"NOTE_SHOP_SOUL_BUY","NOTE_SHOP_SOUL_REFRESH"},{"SHOP_TYPE_TOWER","NOTE_SHOP_TOWER_BUY","NOTE_SHOP_TOWER_REFRESH"},{
"SHOP_TYPE_GOLD","NOTE_SHOP_GOLD_BUY","NOTE_SHOP_GOLD_REFRESH"},{"SHOP_TYPE_CLAN","NOTE_SHOP_CLAN_BUY",
"NOTE_SHOP_CLAN_REFRESH"},{"SHOP_TYPE_CLAN_CROSS_SERVER","NOTE_SHOP_CLAN_CROSS_SERVER_BUY",
"NOTE_SHOP_CROSS_SERVER_CLAN_REFRESH"},{"SHOP_TYPE_WORLDBOSS","NOTE_SHOP_WORLDBOSS_BUY","NOTE_SHOP_WORLDBOSS_REFRESH"},{
"SHOP_TYPE_AWAKE","NOTE_SHOP_AWAKE_BUY","NOTE_SHOP_AWAKE_REFRESH"},{"SHOP_TYPE_STERY","NOTE_SHOP_STERY_BUY",
"NOTE_SHOP_STERY_REFRESH"},{"SHOP_TYPE_RENOWN","NOTE_SHOP_RENOWN_BUY","NOTE_SHOP_RENOWN_REFRESH"},{"SHOP_TYPE_PET",
"NOTE_SHOP_PET_BUY","NOTE_SHOP_PET_REFRESH"},{"SHOP_TYPE_HONOUR","NOTE_SHOP_HONOUR_BUY","NOTE_SHOP_HONOUR_REFRESH"},{
"SHOP_TYPE_SOLO","NOTE_SHOP_SOLO_BUY","NOTE_SHOP_SOLO_REFRESH"},{"SHOP_TYPE_CROSSBATTLE","NOTE_SHOP_CROSSBATTLE_BUY",
"NOTE_SHOP_CROSSBATTLE_REFRESH"},{"SHOP_TYPE_GOD","NOTE_SHOP_GOD_BUY","NOTE_SHOP_GOD_REFRESH"},{"SHOP_TYPE_GOD_ANIMAL",
"NOTE_SHOP_GOD_ANIMAL_BUY","NOTE_SHOP_GOD_ANIMAL_REFRESH"},{"SHOP_TYPE_HERO_LEGEND","NOTE_SHOP_HERO_LEGEND_BUY",
"NOTE_SHOP_HERO_LEGEND_REFRESH"},{"SHOP_TYPE_BROCHURE","NOTE_SHOP_BROCHURE_BUY","NOTE_SHOP_BROCHURE_REFRESH"},{
"SHOP_TYPE_BINGFU","NOTE_SHOP_BINGFU_BUY","NOTE_SHOP_BINGFU_REFRESH"},{"SHOP_TYPE_GEM","NOTE_SHOP_GEM_BUY",
"NOTE_SHOP_GEM_REFRESH"},{"SHOP_TYPE_CLASSICSWAR","NOTE_SHOP_CLASSICS_WAR_BUY",nil},{"SHOP_TYPE_DEVILCOPY",
"NOTE_SHOP_DEVILCOPY_BUY","NOTE_SHOP_DEVILCOPY_REFRESH"},{"SHOP_TYPE_NATIONALWAR","NOTE_SHOP_NATIONALWAR_BUY",
"NOTE_SHOP_NATIONALWAR_REFRESH"},{"SHOP_TYPE_EXCHANGE","NOTE_SHOP_EXCHANGE_BUY","NOTE_SHOP_EXCHANGE_REFRESH"},{
"SHOP_TYPE_UNIFYWORLD","NOTE_UNIFYWORLD_BUY","NOTE_UNIFYWORLD_REFRESH"},{"SHOP_TYPE_FIRSTRIDE","NOTE_FIRSTRIDE_BUY",
"NOTE_FIRSTRIDE_REFRESH"},{"SHOP_TYPE_SOARINGCOPY","NOTE_SHOP_SOARINGCOPY_BUY","NOTE_SHOP_SOARINGCOPY_REFRESH"},{
"SHOP_TYPE_IRON_GOLD","NOTE_SHOP_IRON_GOLD_BUY","NOTE_SHOP_IRON_GOLD_REFRESH"},}local function lookupShopNoteByCol(
shopType,colIdx)local sc=g.shopConst for i=1,#SHOP_NOTE_SPECS do local spec=SHOP_NOTE_SPECS[i]if shopType==sc[spec[1]]
then return spec[colIdx]and sc[spec[colIdx]]or nil end end return nil end function getNoteCommandBuy(self)return
lookupShopNoteByCol(self.shopType,2)end function getNoteCommandRefresh(self)return lookupShopNoteByCol(self.shopType,3)
end function getBagAutoGoods(self)return g.mainData.bagData:getGarbageGoods()end function clearShowTip(self)self.bindableData.isAutoRefresh
=false sendNotification(g.shopConst.NOTE_SHOP_NEW_TIP,{type=self.shopType,isShow=false})end function setFlag(self,flag)
self.bindableData.isFlag=flag end function getListGoods(self)local db=g.shopManager:getDBShopItems(self.shopType)local
hero_map={}local item_map={}for _,id in pairs(db:getAllIds())do local shopItem=db:getRowById(id)local item_type=shopItem[
"item_id_num"][1][1]local item_id=shopItem["item_id_num"][1][2]if item_type==g.priceTypeConst.ITEM then if item_map[
item_id]==nil then item_map[item_id]=true end elseif item_type==g.priceTypeConst.HERO then if hero_map[item_id]==nil
then hero_map[item_id]=true end end end return item_map,hero_map end function pushItemInMap(self,info,type)if type==1
then self.selectedHerosMap[info.id]=info elseif type==2 then self.selectedItemsMap[info.id]=info end self:saveQuickBuySettings()end function
popItemFromMap(self,info,type)if type==1 then self.selectedHerosMap[info.id]=nil elseif type==2 then self.selectedItemsMap[
info.id]=nil end self:saveQuickBuySettings()end function selectedDataByType(self,data,type)local map=nil local sortFunction=nil if type==1 then map
=self.selectedHerosMap sortFunction=function(data)self:sortShopHero(data)end elseif type==2 then map=self.selectedItemsMap
if g.itemFactory:getItemTypeByTid(data[1].data["id"])==g.itemConsts.ITEM_TYPE_HEROFRAGMENT or g.itemFactory:getItemTypeByTid(
data[1].data["id"])==g.itemConsts.ITEM_TYPE_AWAKE or g.itemFactory:getItemTypeByTid(data[1].data["id"])==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
or g.itemFactory:getItemTypeByTid(data[1].data["id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL or g.itemFactory:getItemTypeByTid(
data[1].data["id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then sortFunction=function(data)self:sortShopHeroFragment(
data)end elseif g.itemFactory:getItemTypeByTid(data[1].data["id"])==g.itemConsts.ITEM_TYPE_PET or g.itemFactory:getItemTypeByTid(
data[1].data["id"])==g.itemConsts.ITEM_TYPE_PET_FRAGMENT or g.itemFactory:getItemTypeByTid(data[1].data["id"])==g.itemConsts.ITEM_TYPE_BROCHURE
or g.itemFactory:getItemTypeByTid(data[1].data["id"])==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then sortFunction=
function(data)self:sortShopPet(data)end else sortFunction=function(data)self:sortShop(data)end end end sortFunction(data)
local _data={}local selectedData={}for i=#data,1,-1 do if map[data[i].data["id"]]then table.insert(selectedData,data[i])
table.remove(data,i)end end sortFunction(selectedData)for _,info in ipairs(selectedData)do table.insert(_data,info)end
for _,info in ipairs(data)do table.insert(_data,info)end return _data end function getCommonData(self,itemsData)local
map=self.selectedCommonItemsMap local selectedData={}local unselectedData={}for _,shopItem in ipairs(itemsData)do local
info=map[shopItem["gid"]]if info then if(shopItem:isActivate())then table.insert(selectedData,info)else map[shopItem[
"gid"]]=nil end else if(shopItem:isActivate())then local quick_item=self.ShopCommonQuickItem:new()quick_item:setData(
shopItem["dbShopItemId"],1,0,shopItem)table.insert(unselectedData,quick_item)end end end local sortFunction=function(
data)self:sortCommon(data)end sortFunction(selectedData)for _,info in ipairs(unselectedData)do table.insert(selectedData,
info)end return selectedData end function sortCommon(self,arr)table.sort(arr,function(target1,target2)if target1.sort_id
~=target2.sort_id then return target1.sort_id<target2.sort_id end end)end function getDataByTag(self,tag)local item_map,
hero_map=self:getListGoods()local data={}if self.shopType==g.shopConst.SHOP_TYPE_SOUL then if tag==1 then for htid,_ in
pairs(hero_map)do local hero=g.databaseManager.heroReader:getRowById(htid)local is_have=g.mainData.heroFormationData:isHaveHero(
htid)table.insert(data,{type=1,data=hero,is_have=is_have})end return self:selectedDataByType(data,1)elseif tag==2 then
for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then local htid=g.databaseManager.heroFragmentInfoReader:getRowById(tid).composit_hero_id local is_have=g.mainData.heroFormationData:isHaveHero(
htid)table.insert(data,{type=2,data=item,is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag==3
then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then table.insert(data,{type=2,data=item})end end return self:selectedDataByType(data,2)end elseif self.shopType==g.shopConst.SHOP_TYPE_AWAKE
then if tag==1 then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(
tid)==g.itemConsts.ITEM_TYPE_AWAKE then local is_have=g.mainData.heroFormationData:isNeedAwake(tid)table.insert(data,{
type=2,data=item,is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag==2 then for tid,_ in pairs(
item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
then local awake_tid=g.databaseManager.awakeFragmentInfoReader:getRowById(tid).composit_id local is_have=g.mainData.heroFormationData:isNeedAwake(
awake_tid)table.insert(data,{type=2,data=item,is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag
==3 then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_AWAKE
and g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then table.insert(data,{type=2,data=item})
end end return self:selectedDataByType(data,2)end elseif self.shopType==g.shopConst.SHOP_TYPE_PET then if tag==1 then
for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_PET
then local is_have=g.mainData.heroFormationData:isHaveItem(tid)table.insert(data,{type=2,data=item,is_have=is_have})end
end return self:selectedDataByType(data,2)elseif tag==2 then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(
tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then local pet_tid=g.databaseManager.petFragmentInfoReader:getRowById(
tid).composit_id local is_have=g.mainData.heroFormationData:isHaveItem(pet_tid)table.insert(data,{type=2,data=item,
is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag==3 then for tid,_ in pairs(item_map)do local
item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_PET and g.itemFactory:getItemTypeByTid(
tid)~=g.itemConsts.ITEM_TYPE_PET_FRAGMENT then table.insert(data,{type=2,data=item})end end return self:selectedDataByType(
data,2)end elseif self.shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then if tag==1 then for tid,_ in pairs(item_map)do
local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then local id=g.databaseManager.godAnimalFragmentInfoReader:getRowById(tid).composit_id local is_have=false local
_godAnimal=g.mainData.heroFormationData:getGodAnimalData()if _godAnimal and next(_godAnimal)then for k,v in pairs(
_godAnimal)do if v["dbItem"]["id"]==id then is_have=true end end end table.insert(data,{type=2,data=item,is_have=is_have})
end end return self:selectedDataByType(data,2)elseif tag==2 then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(
tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_GOD_ANIMAL and g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then table.insert(data,{type=2,data=item})end end return self:selectedDataByType(data,2)end elseif self.shopType==g.shopConst.SHOP_TYPE_BROCHURE
then if tag==1 then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(
tid)==g.itemConsts.ITEM_TYPE_BROCHURE then local is_have=g.mainData.heroFormationData:isHaveBrochure(tid)table.insert(
data,{type=2,data=item,is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag==2 then for tid,_ in
pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT
then local id=g.databaseManager.brochureFragmentInfoReader:getRowById(tid).composit_id local is_have=g.mainData.heroFormationData:isHaveBrochure(
id)table.insert(data,{type=2,data=item,is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag==3 then
for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_BROCHURE
and g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then table.insert(data,{type=2,data=
item})end end return self:selectedDataByType(data,2)end elseif self.shopType==g.shopConst.SHOP_TYPE_GEM then if tag==1
then for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT
then table.insert(data,{type=2,data=item})end end return self:selectedDataByType(data,2)elseif tag==2 then for tid,_ in
pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_GEM
then table.insert(data,{type=2,data=item})end end return self:selectedDataByType(data,2)elseif tag==3 then for tid,_ in
pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT
and g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_GEM then table.insert(data,{type=2,data=item})end end
return self:selectedDataByType(data,2)end elseif self.shopType==g.shopConst.SHOP_TYPE_BINGFU then if tag==1 then for tid,
_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT
then local id=g.databaseManager.bingFuFragmentInfoReader:getRowById(tid).composit_id local is_have=g.mainData.heroFormationData:isHaveBingFu(
id)table.insert(data,{type=2,data=item,is_have=is_have})end end return self:selectedDataByType(data,2)elseif tag==2 then
for tid,_ in pairs(item_map)do local item=g.itemFactory:getRecord(tid)if g.itemFactory:getItemTypeByTid(tid)~=g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT
then table.insert(data,{type=2,data=item})end end return self:selectedDataByType(data,2)end end return data end local
function sortShopTargets(arr,haveMode,qualityKey)table.sort(arr,function(target1,target2)if haveMode=="nil"then local h1,
h2=target1.is_have,target2.is_have if h1 and h2==nil then return true elseif h1==nil and h2 then return false end elseif
haveMode=="bool"then local h1,h2=target1.is_have,target2.is_have if h1 and h2==false then return true elseif h1==false
and h2 then return false end end local q1,q2=target1.data[qualityKey],target2.data[qualityKey]if q1~=q2 then return q1>
q2 end if target1.data.id~=target2.data.id then return target1.data.id<target2.data.id end end)end function sortShop(
self,arr)sortShopTargets(arr,nil,"quality")end function sortShopHero(self,arr)sortShopTargets(arr,"nil","init_quality")
end function sortShopHeroFragment(self,arr)sortShopTargets(arr,"nil","quality")end function sortShopPet(self,arr)
sortShopTargets(arr,"bool","quality")end function quickBuy(self,coin_type,cost,consume)self:saveQuickBuySettings(nil,nil,nil,cost)local item_arr={}local hero_arr={}
for id,item_info in pairs(self.selectedItemsMap)do table.insert(item_arr,id)end for id,hero_info in pairs(self.selectedHerosMap)
do table.insert(hero_arr,id)end g.network:sendMsg("shop.quickBuy",function(ret,args)self:onQuickBuy(ret,args)end,{self.shopType,
item_arr,hero_arr,coin_type,cost,consume})end function onQuickBuy(self,ret,args)if ret then local costTb={}local
refreshItemNum=0 for tmp_type,num in pairs(ret["costType"])do if tmp_type==g.shopConst.SHOP_REFRESH_TYPE_FREE then self.bindableData.refresh_free_num
=self.bindableData.refresh_free_num+num elseif tmp_type==g.shopConst.SHOP_REFRESH_TYPE_ITEM then refreshItemNum=num self.bindableData.refresh_item_num
=self.bindableData.refresh_item_num+num elseif tmp_type==g.shopConst.SHOP_REFRESH_TYPE_MONEY then self.bindableData.refresh_num
=self.bindableData.refresh_num+num elseif tmp_type==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE then self.bindableData:checkFreeTimer()
self.bindableData.free_num=self.bindableData.free_num-num end end local refreshNum=ret["refreshNum"]if refreshNum>0 then
self.bindableData.is_multi=false end self.bindableData:updateDataAll(ret["va_shop"],ret["goods_key"])local cost_resource
=ret["cost"]["resource"]if cost_resource then for k,v in pairs(cost_resource)do local tCost={tonumber(k),0,v}g.costManager:spend(
tCost)table.insert(costTb,tCost)end end local cost_gold=ret["cost"]["gold"]if cost_gold~=0 then local tCost={g.priceTypeConst.GOLD,
0,cost_gold}g.costManager:spend(tCost)table.insert(costTb,tCost)end if refreshItemNum~=0 then local refreshItem=g.shopManager:findDBShopConfigById(
self.shopType).refresh_item_id_num[1]table.insert(costTb,{g.priceTypeConst.ITEM,refreshItem,refreshItemNum})end local
reward={}for k,v in pairs(ret["reward"])do local priceType=tonumber(k)for tid,num in pairs(v)do if priceType==5 then for
i=1,num do table.insert(reward,{priceType,tonumber(tid),1})end else table.insert(reward,{priceType,tonumber(tid),num})
end end end sendNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,{refreshNum=refreshNum,costTb=costTb,reward=reward})
sendNotification(self:getNoteCommandRefresh(),{refreshType="auto"})end end function getCommonQuickTb(self)local tb={}for
gid,info in pairs(self.selectedCommonItemsMap)do table.insert(tb,info)end local sortFunction=function(data)self:sortCommon(
data)end sortFunction(tb)local send_info_tb={}for _,send_info in ipairs(tb)do table.insert(send_info_tb,{send_info["gid"],
send_info["dbShopItemId"],send_info["selecte_num"]})end return send_info_tb end function quickCommonBuy(self,callback)
self:saveCommonQuickBuyData()local items=self:getCommonQuickTb()local goldLimit=self:getNormalAutoBuyGoldLimit()g.network:sendMsg(
"shop.normalShopAutoBuy",function(ret,args)self:onQuickCommonBuy(ret,args,callback)end,{self.shopType,items,goldLimit})
end function onQuickCommonBuy(self,ret,args,callback)local reward={}local costRes={}local costItem={}local map=self:getGidItemsMap()
for _,info in ipairs(ret)do local gid,num=info[1],info[2]local shopItem=map[tonumber(gid)]local result=shopItem:updateStatus(
num)table.insert(costRes,result)table.insert(reward,{shopItem["rewardFormat"][1],shopItem["rewardFormat"][2],num*
shopItem["rewardFormat"][3]})local map=shopItem:getCostItemMap()for id,v in pairs(map)do costItem[id]=(costItem[id]or 0)
+v*num end end if callback then callback()end g.rewardManager:addRewardsByFixTb(reward,false)g.moduleManager.open(g.panelNameConst.shopCommonQuickResultPanel,{
costRes=costRes,reward=reward,costItem=costItem})end function getCommomQuickCost(self)local costRes={}local costItem={}
for gid,shopCommonQuickItem in pairs(self.selectedCommonItemsMap)do local shopItem=shopCommonQuickItem["shop_item"]if
shopItem:getCanBuyNum()~=0 then local num=shopCommonQuickItem["selecte_num"]local result=shopItem:getCostMoney(num)table.insert(
costRes,result)local map=shopItem:getCostItemMap()for id,v in pairs(map)do costItem[id]=(costItem[id]or 0)+v*num end end
end return{costRes=costRes,costItem=costItem}end end end,true)_R("game/modules/shop/BaseShopView",function()return
function(...)module(...,seeall("ui.BaseUI"),package.seeall)alert=require("ui.Alert")UserPriceDataInfoItem=require(
"ui.UserPriceDataInfoItem")ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")ShopItemUI=require(
"game.modules.shop.components.shopCell.ShopItemUI")TemplateItem=require("game.struct.item.TemplateItem")
ResourcesFreeCombineUI=require("game.modules.uiModule.ResourcesFreeCombineUI")LessTimeLabelAdapter=require(
"ui.LessTimeLabelAdapter")TabButtonList=require("ui.TabButtonList")ConsoleProxy=require(
"game.modules.console.ConsoleProxy"):ins()HEROHEADEFFECT="MagicEffect/touxiangkuang_up"function createInstance(options)
return Layout:create()end function ctor(self,options)super.ctor(self,options)self.shopFlag=true self.rewardFlag=true
self._close=options.closeCb self._flag=options.flag self.guideListViewTouch=true end function check(self)end function
init(self)self:loadEffect()self:_addNoter()self:_initTitle()self:_initTimer()self:_initListView()self:_initButtons()self:_initRefresh()
self:_initFree()self:_initBar()self:checkRedPoint()if self._flag then self:listViewDelay()end self.proxy:setFlag(true)
end function loadEffect(self)g.assetManager:loadRes(HEROHEADEFFECT)end function unloadEffect(self)g.assetManager:removeRes(
HEROHEADEFFECT)end function _initShopConfig(self)self._shopConfig=g.shopManager:findDBShopConfigById(self.proxy.shopType)
end function _initTimer(self)self.img_talk:setVisible(false)local sec=g.databaseManager.currentConfigReader:getConfig()[
"copy_interval"]local cbFn=nil cbFn=function()self:_onTimer()g.util:performWithDelay(self,cbFn,sec)end g.util:performWithDelay(
self,cbFn,sec)end function _onTimer(self)self.img_talk:setVisible(true)local cbFn=function()self.img_talk:setVisible(
false)end g.util:performWithDelay(self,cbFn,3)end function _initLayout(self)g.assetManager:addSpriteFrameByName("shop")
self.panel=g.baseJsonUI:new("UI_Shop_Panel")self.bt_refresh=self.panel:getUIByName("Button_refresh")self.bt_shop=self.panel:getUIByName(
"Button_shop")self.bt_reward=self.panel:getUIByName("Button_reward")self.img_mainBg=self.panel:getUIByName(
"Image_mainBg")self.img_title=self.panel:getUIByName("Image_word_title")self.lb_note=self.panel:getUIByName("Label_note")
self.lb_time=self.panel:getUIByName("Label_time")self.img_coin2=self.panel:getUIByName("Image_coin")self.lb_refreshCoinNum
=self.panel:getUIByName("Label_refresh_coin_num")self.panel_refresh=self.panel:getUIByName("Panel_refresh")self.panel_refresh_x
=self.panel_refresh:getPositionX()self.panel_refreshCost=self.panel:getUIByName("Panel_refreshCost")self.listview=self.panel:getUIByName(
"ListView_show")self.listview_reward=self.panel:getUIByName("ListView_reward")self.button_five=self.panel:getUIByName(
"Button_five")self.lb_max_times=self.panel:getUIByName("Label_remain_num")self.img_talk=self.panel:getUIByName(
"Image_talk")self.lb_talk=self.panel:getUIByName("Label_talk")self.img_pic=self.panel:getUIByName("Image_picture")self.panel_note
=self.panel:getUIByName("Panel_des")self.button_back=self.panel:getUIByName("Button_back")self.panel_free=self.panel:getUIByName(
"Panel_free")self.lb_autoDes=self.panel:getUIByName("Label_autoDes")self.lb_freeNum=self.panel:getUIByName(
"Label_freeNum")self.lb_lessTimer=self.panel:getUIByName("Label_count_down")self.panel_choose=self.panel:getUIByName(
"Panel_choose")self.img_bg_select=self.panel:getUIByName("Image_bgSelect")self.img_select=self.panel:getUIByName(
"Image_select")self.bt_shop:setTag(g.shopConst.BT_SHOP)self.bt_reward:setTag(g.shopConst.BT_REWARD)self:addChild(self.panel)
self:setSize(self.panel:getSize())self.bt_refresh:setTitleText("")self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(
self:createTabSound())self:_initButtonQuickBuy()end function _startMotion(self,listViewAdapter,time)if time==nil then
time=0.03 end listViewAdapter:setTouchMovedEnabled(false)local function endCb()listViewAdapter:setTouchMovedEnabled(true)
self:checkMovedEnabledOfGuide(listViewAdapter)end g.motionManager:showItemsByStep(listViewAdapter:getShowAllCell(),endCb,
time)end function setMovedEnabledOfGuide(self,flag)self.guideListViewTouch=flag end function checkMovedEnabledOfGuide(
self,listViewAdapter)listViewAdapter:setTouchMovedEnabled(self.guideListViewTouch)end function _initTitle(self)self.img_title:loadTexture(
string.format("%sword/%s.png",g.resPathConst.PublicSource,self._shopConfig.title_word))self.lb_talk:setText(self._shopConfig.talk)
local tmpTb=g.databaseManager.pictureOffsetReader:getPictureInfoById(self._shopConfig.picture_id)self.img_pic:loadTexture(
tmpTb.url)local tempSize=self.img_pic:getContentSize()self.img_pic:setTextureRect(CCRect(tmpTb.x,0,tempSize.width-tmpTb.x,
tempSize.height-tmpTb.y))self.img_pic:setScaleX(tmpTb.scaleX)self.img_pic:setScaleY(tmpTb.scaleY)end function
_initListView(self)self._listViewAdapter=ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.listview,nil,
121,5,2,472,0)self._listViewAdapter:regCellCreater(self.cellCreater1,self)self._listViewAdapterReward=
ListViewWithBaseCellAdapter:new()self._listViewAdapterReward:regUI(self.listview_reward,nil,121,5,2,472,0)self._listViewAdapterReward:regCellCreater(
self.cellCreater2,self)end function cellCreater1(self,index,data)local cell=self._listViewAdapter:getCellByCellTypeFromPool(
"ShopItemUI")if cell~=nil then return cell end cell=self.ShopItemUI:new()cell:setCellType("ShopItemUI")cell:setCallBack(
function(data)self:_shopSelect(data)end)return cell end function cellCreater2(self,index,data)local cell=self._listViewAdapterReward:getCellByCellTypeFromPool(
"ShopItemUI")if cell~=nil then return cell end cell=self.ShopItemUI:new()cell:setCellType("ShopItemUI")cell:setCallBack(
function(data)self:_shopSelect(data)end)return cell end function listViewDelay(self)local shopItemsData=self.proxy:getItemsData()
local rewardItemsData=self.proxy:getRewardData()if#shopItemsData>0 then self.shopFlag=false self._listViewAdapter:resetData(
shopItemsData)self:_startMotion(self._listViewAdapter,0.06)elseif#rewardItemsData>0 then self.rewardFlag=false self._listViewAdapterReward:resetData(
rewardItemsData)self:_startMotion(self._listViewAdapterReward,0.06)end end function _initButtons(self)self.tabButtons=
TabButtonList:new()local btnMap={}btnMap[self.bt_shop]=function()self:onBtnCallback(g.shopConst.BT_SHOP)end btnMap[self.bt_reward]
=function()self:onBtnCallback(g.shopConst.BT_REWARD)if self.redRewardIcon then self.redRewardIcon:removeFromParentAndCleanup(
true)self.redRewardIcon=nil end self.proxy.bindableData:ignoreRewardRed()self.proxy.bindableData:checkRedPoint()if self.nextGuide
then self:nextGuide()end end self.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(
0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))self.tabButtons:setAllDefaultSound()self.tabButtons:setButtons(btnMap)local
shopItemsData=self.proxy:getItemsData()local rewardItemsData=self.proxy:getRewardData()if#shopItemsData>0 then if#
rewardItemsData>0 then self.bt_reward:setVisible(true)self.bt_reward:setTouchEnabled(true)else self.bt_reward:setVisible(
false)self.bt_reward:setTouchEnabled(false)end self.tabButtons:setDefaultSelect(self.bt_shop)self.listview:setVisible(
true)self.listview_reward:setVisible(false)elseif#rewardItemsData>0 then self.bt_shop:setVisible(false)self.bt_shop:setTouchEnabled(
false)self.bt_reward:setPositionX(self.bt_shop:getPositionX())self.tabButtons:setDefaultSelect(self.bt_reward)self.listview:setVisible(
false)self.listview_reward:setVisible(true)end end function checkShowRefreshTime(self)local refresh_time=self._shopConfig.refresh_time
if#refresh_time>0 then if refresh_time[1]==-1 then return false end end return true end function _initFreeTime(self)if
self._freetimeLblAdapter then self._freetimeLblAdapter:setLessTime(self:getFreeLessTime())return end self._freetimeLblAdapter
=LessTimeLabelAdapter:new()self._freetimeLblAdapter:regInfo(self.lb_lessTimer,self._lessFreeTimerChangeFunc,self,self._lessFreeTimerComplete,
self)self._freetimeLblAdapter:setLessTime(self:getFreeLessTime())end function _lessFreeTimerChangeFunc(self,sec)return
string.format("(%s)",g.timeUtil:getTimeString(sec))end function _lessFreeTimerComplete(self)Logger.showTrace(
"剩余时间结束了 增加免费次数 ====")self._freetimeLblAdapter:setLessTime(self:getFreeLessTime())end function getFreeLessTime(self)
return self.proxy.bindableData:getAutoFreeLessTime()end function _initFree(self)if self._shopConfig.freeNum_upper_limit
then self.panel_free:setVisible(true)local free_num=self.proxy.bindableData.free_num local max_num=self._shopConfig.freeNum_upper_limit
self.lb_freeNum:setText(string.format("%s/%s",free_num,max_num))if free_num>=max_num then self.lb_lessTimer:setText(
string.format("(%s)",lang("zyl_shop_2")))else self:_initFreeTime()end else if not tolua.isnull(self.panel_free)then self.panel_free:setVisible(
false)end end end function _initRefresh(self)if self:checkShowRefreshTime()then if self:autoRefreshShow()then self:_initRefreshTime()
self.lb_time:setVisible(true)self.lb_note:setVisible(true)else self.lb_time:setVisible(false)self.lb_note:setVisible(
false)end else self.lb_time:setVisible(false)self.lb_note:setVisible(false)end if self:refreshByDataBase()then self:_initRefreshMoney()
self.panel_refresh:setVisible(true)if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getShopMultiRefreshLevel()
then self.button_five:setVisible(true)self.panel_choose:setVisible(true)self.img_select:setVisible(self.proxy.select)
else self.button_five:setVisible(false)self.panel_choose:setVisible(false)self.panel_refresh:setPositionX(self.panel_refresh_x
+100)end else self.panel_refresh:setVisible(false)self.button_five:setVisible(false)self.panel_choose:setVisible(false)
end self:_initRefreshButton()end function _initButtonQuickBuy(self)self.bt_quickBuy=self.panel:getUIByName(
"Button_shortcutBuy")self.bt_explain=self.panel:getUIByName("Button_explain")self.bt_quickBuy:enableTitleStroke(ccc3(
0x5c,0x33,0x20),1,true)self.bt_quickBuy:setVisible(false)self.bt_explain:setVisible(false)if g.mainData.userdata.vip>=g.databaseManager.currentConfigReader:getShopShortCutBuyVip()
or g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getShopShortCutBuyLevel()then self.bt_quickBuy:setVisible(
true)self.bt_explain:setVisible(true)end end function _initBar(self)self._resourcesUI=self.ResourcesFreeCombineUI:new()
self:addChild(self._resourcesUI)if self._shopConfig.id==g.shopConst.SHOP_TYPE_ARENA then self._resourcesUI:regInfo({g.priceTypeConst.COPPER,
g.priceTypeConst.GOLD,g.priceTypeConst.ARENA_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_SOUL then
self._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.HERO_SOUL},nil,true)elseif
self._shopConfig.id==g.shopConst.SHOP_TYPE_CLAN then self._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,
g.priceTypeConst.GUILD_CONTRIBUTION,g.priceTypeConst.GRAIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_TOWER
then self._resourcesUI:regInfo({g.priceTypeConst.TOWER_COIN,{g.priceTypeConst.ITEM,19002,1},{g.priceTypeConst.ITEM,19013,
1}},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_GOLD then self._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_WORLDBOSS then
self._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.REBEL_COIN},nil,true)elseif
self._shopConfig.id==g.shopConst.SHOP_TYPE_AWAKE then self._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,
g.priceTypeConst.REBEL_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_STERY then self._resourcesUI:regInfo({
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.HERO_SOUL},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_RENOWN
then self._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.FAME},nil,true)elseif
self._shopConfig.id==g.shopConst.SHOP_TYPE_PET then self._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,
g.priceTypeConst.PET_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_HONOUR then self._resourcesUI:regInfo({
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.TEAM_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_SOLO
then self._resourcesUI:regInfo({g.priceTypeConst.DARK_GOLD_COIN,g.priceTypeConst.GOLD,g.priceTypeConst.LORDWAR_COIN},nil,
true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_CROSSBATTLE then self._resourcesUI:regInfo({g.priceTypeConst.BINGSHU_YANBINGYU,
g.priceTypeConst.CROSS_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_GOD
then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.GODARM_COIN,{g.priceTypeConst.ITEM,
19012,1}},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_GOD_ANIMAL then self._resourcesUI:regInfo({g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN,
g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.GODANIMAL_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_HERO_LEGEND
then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.HERO_LEGEND_COIN},nil,
true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_BROCHURE then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,
g.priceTypeConst.BROCHURE_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_GEM then self._resourcesUI:regInfo({
g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.HUNT_DEER_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_BINGFU
then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.BINGFU_COIN},nil,true)
elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_CLASSICSWAR then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,
g.priceTypeConst.CLASSICWAR_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_DEVILCOPY then self._resourcesUI:regInfo({
g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.DEVIL_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_NATIONALWAR
then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.NATIONALWAR_COIN},nil,
true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_EXCHANGE then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{
g.priceTypeConst.ITEM,19081,1}},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_UNIFYWORLD then self._resourcesUI:regInfo({
g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.UNIFY_WORLD_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_FIRSTRIDE
then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.FIRST_RIDE_COIN},nil,true)
elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_SOARINGCOPY then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,
g.priceTypeConst.SOARING_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then self._resourcesUI:regInfo({
g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.CROSS_GUILD_COIN},nil,true)elseif self._shopConfig.id==g.shopConst.SHOP_TYPE_IRON_GOLD
then self._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.IRON_GOLD_COIN})end end
function createRedIcon(self)local iconPath=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"local icon=
ImageView:create()icon:setAnchorPoint(CCPoint(0,0));icon:loadTexture(iconPath)icon:setPosition(ccp(10,-5))return icon
end function checkRedPoint(self)self:checkRewardPoint()end function checkHasFree(self)local red=self.proxy.bindableData:checkHasFree()
if self.redFreeIcon==nil and red then self.redFreeIcon=self:createRedIcon()self.bt_shop:addChild(self.redFreeIcon)self.redFreeIcon:setPositionX(
self.redFreeIcon:getPositionX()+47)self.redFreeIcon:setPositionY(self.redFreeIcon:getPositionY()-25)elseif self.redFreeIcon
and red==false then self.redFreeIcon:removeFromParentAndCleanup(true)self.redFreeIcon=nil end end function
checkRewardPoint(self)local red=self.proxy.bindableData:checkReward()if self.redRewardIcon==nil and red then self.redRewardIcon
=self:createRedIcon()self.bt_reward:addChild(self.redRewardIcon)self.redRewardIcon:setPositionX(self.redRewardIcon:getPositionX()
+47)self.redRewardIcon:setPositionY(self.redRewardIcon:getPositionY()-25)elseif self.redRewardIcon and red==false then
self.redRewardIcon:removeFromParentAndCleanup(true)self.redRewardIcon=nil end end function fixedTimeRefreshView(self)
self:_initRefreshButton()end function _initRefreshTime(self)if self._timeLblAdapter then return end self._timeLblAdapter
=LessTimeLabelAdapter:new()self._timeLblAdapter:regInfo(self.lb_time,self._lessTimerChangeFunc,self,self._lessTimerComplete,
self)self._timeLblAdapter:setLessTime(self:getLessTime())end function _lessTimerChangeFunc(self,sec)return g.timeUtil:getTimeString(
sec)end function _lessTimerComplete(self)Logger.showTrace("剩余时间结束了 刷新商店 ====")self._timeLblAdapter:setLessTime(self:getLessTime())
end function getLessTime(self)return self.proxy.bindableData:getAutoRefreshLessTime()end function _initRefreshMoney(self)
local freeTimes=self.proxy:getFreeTimes()local refreshTb=self._shopConfig.refresh_item_id_num local refreshItemId,
refreshItemFlag,item_has_num if#refreshTb>0 then refreshItemId=refreshTb[1]self.refreshItemNum=refreshTb[2]item_has_num=
g.mainData.bagData:getNumByTempId(refreshItemId)refreshItemFlag=(item_has_num>=self.refreshItemNum)end if freeTimes>0
then else if refreshItemFlag then self.lb_refreshCoinNum:setText(string.format("%s",item_has_num))self.coin_type="item"
local itemInfo=TemplateItem:new(refreshItemId)self:addRefreshItemIcon(itemInfo)else if self.refreshItemIcon then self.refreshItemIcon:removeFromParentAndCleanup(
true)self.refreshItemIcon=nil end self.img_coin2:setVisible(true)self.coin_type=self._shopConfig.refresh_cost_id self.coin_txt
=g.priceIconFactory:getPriceNameByTypeAndID(self.coin_type)self.currentGold=self:getCurrentRefreshGold(self.proxy.bindableData.refresh_num)
self.lb_refreshCoinNum:setText(string.format("%s",self.currentGold))self.img_coin2:loadTexture(g.priceIconFactory:getPriceIconPath(
self.coin_type))end end end function addRefreshItemIcon(self,itemInfo)if self.refreshItemIcon==nil then local path=
require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(itemInfo.templateId,itemInfo.small_pic)if path then
self.img_coin2:loadTexture(path)end else end end function _initRefreshButton(self)local times=self.proxy:getRefreshNum()
local max_times=self.proxy:getRefreshMaxNum()self.lb_max_times:setText(string.format(lang("shop_base_view_less_times"),
times,max_times))end function _addNoter(self)regNotification(g.noteConst.BAG_DATA_CHANGE,self._updateHasNum,self)
regNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,self._updateFree,self)end function _removeNoter(self)if hasNotification(
g.noteConst.BAG_DATA_CHANGE,self)then removeNotification(g.noteConst.BAG_DATA_CHANGE,self)end if hasNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,
self)then removeNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,self)end end function createTabEvent(self)local tab={}tab[
"Button_back"]=function(...)if self.nextGuide then self:nextGuide()end sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)
self._close()end tab["Button_refresh"]=function(...)self:_refreshList()end tab["Button_five"]=function(...)self:_refreshFive()
end tab["Image_bgSelect"]=function(...)self:_select()end tab["Button_shortcutBuy"]=function(...)self:_quickBuy()end tab[
"Button_explain"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,45)end return tab end function
createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_five"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Image_bgSelect"]=g.soundConst.SOUND_SELECTED tab[
"Button_shortcutBuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK return
tab end function _quickBuy(self)if self:refreshByDataBase()then g.moduleManager.open(g.panelNameConst.shopQuickPanel,{
type=self._shopConfig.id,proxy=self.proxy,consume=self._shopConfig.consume_res_id})else g.moduleManager.open(g.panelNameConst.shopCommonQuickPanel,{
type=self._shopConfig.id,proxy=self.proxy,callback=function()self:onCommonQuickBuy()end})end end function
onCommonQuickBuy(self)local index=self.tabButtons.currentBtn:getTag()local data={}if index==g.shopConst.BT_SHOP then
data=self.proxy:getItemsData()self._listViewAdapter:resetData(data)elseif index==g.shopConst.BT_REWARD and self._listViewAdapterReward
then data=self.proxy:getRewardData()self._listViewAdapterReward:resetData(data)end end function _select(self)if self.proxy.select
==false then self.proxy.select=true self.img_select:setVisible(true)else self.proxy.select=false self.img_select:setVisible(
false)end end function onBtnCallback(self,type)if self.shopFlag==true and type==g.shopConst.BT_SHOP and self._listViewAdapter
then self.shopFlag=false self._listViewAdapter:resetData(self.proxy:getItemsData())self:_startMotion(self._listViewAdapter)
elseif self.rewardFlag==true and type==g.shopConst.BT_REWARD and self._listViewAdapterReward then self.rewardFlag=false
self._listViewAdapterReward:resetData(self.proxy:getRewardData())self:_startMotion(self._listViewAdapterReward)self:openRewardTip()
end if type==g.shopConst.BT_SHOP then self.listview:setVisible(true)self.listview_reward:setVisible(false)elseif type==g.shopConst.BT_REWARD
then self.listview:setVisible(false)self.listview_reward:setVisible(true)end end function openRewardTip(self,guide_flag)
if g.guideManager:getMainGuideRunningState()==false or guide_flag==true then local level_show=g.databaseManager.currentConfigReader:getShopRewardTipsLevel()
if g.mainData.userdata.level>=level_show then return end if self.proxy.isShowRewardTip==true and self.proxy.tipRewardItem
then g.moduleManager.open(g.panelNameConst.shopRewardTip,{cb=function(isSelect)if isSelect==true then self.proxy.isShowRewardTip
=false else self.proxy.isShowRewardTip=true end end,data=self.proxy.tipRewardItem})end end end function _shopSelect(self,
data)self.currentSelect=data self.proxy.currentItem=self.currentSelect self.buyPanel=g.shopManager.shopBuyPanel[self.proxy.shopType]
g.moduleManager.open(self.buyPanel,self.currentSelect)end function checkGoldMoney(self,shopItem,buyNum,cb)if not
shopItem:checkMoney(buyNum)then return end local reward=shopItem.rewardFormat if g.mainData.bagData:bagIsFullByBagReward({{
reward[1],reward[2],reward[3]*buyNum}})then return end if self.proxy.isShowBuyTip==true and shopItem.priceType1==g.priceTypeConst.GOLD
then local money=shopItem.price1*buyNum local num local item_name if shopItem.item_type==g.priceTypeConst.HERO then
item_name=shopItem.itemData.name num=buyNum*shopItem.itemData.num elseif shopItem.item_type==g.priceTypeConst.ITEM then
item_name=shopItem.itemData.dbItem.name num=buyNum*shopItem.itemData.num elseif shopItem.item_type==g.priceTypeConst.FASHION
then item_name=shopItem.itemData.name num=buyNum*shopItem.itemData.num else item_name=g.priceIconFactory:getPriceNameByTypeAndID(
shopItem.item_type,0)num=buyNum*shopItem.rewardFormat[3]end g.moduleManager.open(g.panelNameConst.shopBuyTip,{cb=
function(isSelect)if isSelect==true then self.proxy.isShowBuyTip=false end cb()end,item_money=money,item_name=item_name,
item_num=num})else cb()end end function _refreshList(self)local free=true if self._shopConfig.freeNum_upper_limit then
free=(self.proxy.bindableData.free_num<=0)end if(not self.proxy:checkRefreshNum())and free then if self.proxy.shopType==
g.shopConst.SHOP_TYPE_STERY then g.alertSuspend:showAlert(lang("shop_base_view_refresh_tip1"))return end if self.proxy.shopType
==g.shopConst.SHOP_TYPE_BROCHURE or self.proxy.shopType==g.shopConst.SHOP_TYPE_GEM then g.alertSuspend:showAlert(lang(
"translate_1425"))return end if g.mainData.userdata.vip<g.databaseManager.vipReader:getMaxVipLevel()then local tb={
cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=nil,tip2=lang(
"shop_base_view_refresh_tip3"),cancelBtnText=lang("shop_base_view_refresh_bt_tip1"),sureBtnText=lang(
"shop_base_view_refresh_bt_tip2"),isOutSideClose=true,outSideNotBlack=false}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,
tb)else g.alertSuspend:showAlert(lang("shop_base_view_refresh_tip2"))end return end local cb=function()if self.proxy.isShowTip
==true then local tipType=self.proxy:checkFormationAndAwake()if tipType then g.moduleManager.open(g.panelNameConst.shopRefreshTip,{
cb=function(isSelect)if isSelect==true then self.proxy.isShowTip=false else self.proxy.isShowTip=true end self.proxy:refreshShopList()
end,tipType=tipType})else self.proxy:refreshShopList()end else self.proxy:refreshShopList()end end if self.proxy:getFreeTimes()
>0 then cb()elseif self.proxy:getFreeNum()>0 then cb()elseif self.coin_type=="item"then cb()else if g.spendManager:checkIsEnoughByInfo(
self.coin_type,self.currentGold,true)then cb()end end end function _refreshFive(self)local cb=function(coin_type,cost)if
self.proxy.isShowTip==true then local tipType=self.proxy:checkFormationAndAwake()if tipType then g.moduleManager.open(g.panelNameConst.shopRefreshTip,{
cb=function(isSelect)if isSelect==true then self.proxy.isShowTip=false else self.proxy.isShowTip=true end self.proxy:multiRefresh(
coin_type,cost)end,tipType=tipType})else self.proxy:multiRefresh(coin_type,cost)end else self.proxy:multiRefresh(
coin_type,cost)end end local _refreshTimes=g.databaseManager.currentConfigReader:getShopMultiRefresh()if self.proxy.bindableData.free_num
>=_refreshTimes then cb(self._shopConfig.refresh_cost_id,0)return end if self.proxy.bindableData.free_num+self.proxy:getRefreshNum()
>=_refreshTimes then local refreshTb=self._shopConfig.refresh_item_id_num local refreshItemId,refreshItemNum,
item_has_num if#refreshTb>0 then refreshItemId=refreshTb[1]refreshItemNum=refreshTb[2]item_has_num=g.mainData.bagData:getNumByTempId(
refreshItemId)end local less_times=_refreshTimes-item_has_num-self.proxy.bindableData.free_num local coin_type=self._shopConfig.refresh_cost_id
local coin_cost=self._shopConfig.buy_refresh_price[1][2]if less_times<=0 then cb(coin_type,0)else local cost=less_times*
coin_cost if g.spendManager:checkIsEnoughByInfo(coin_type,cost,true)then cb(coin_type,cost)end end else if self.proxy.shopType
==g.shopConst.SHOP_TYPE_BROCHURE or self.proxy.shopType==g.shopConst.SHOP_TYPE_GEM then g.alertSuspend:showAlert(lang(
"translate_1425"))return end if g.mainData.userdata.vip<g.databaseManager.vipReader:getMaxVipLevel()then local tb={
cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=nil,tip2=lang(
"shop_base_view_refresh_tip3"),cancelBtnText=lang("shop_base_view_refresh_bt_tip1"),sureBtnText=lang(
"shop_base_view_refresh_bt_tip2"),isOutSideClose=true,outSideNotBlack=false}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,
tb)else g.alertSuspend:showAlert(lang("translate_1426"))end end end function checkShowTip(self)end function
_refreshByItem(self)self.proxy:refreshShopList()end function _refreshByMoney(self)if g.spendManager:checkIsEnoughByInfo(
self.coin_type,self.currentGold,true)then self.proxy:refreshShopList()end end function _updateHasNum(self)self:_initRefresh()
self:checkRedPoint()if self._isCheckItem then self:checkHasRefreshItem()end end function _updateFree(self,n)local type=n.data.type
if type==self.proxy.shopType then self:_initFree()end end function checkHasRefreshItem(self)local refreshTb=self._shopConfig.refresh_item_id_num
local refreshItemId=refreshTb[1]local item_has_num=g.mainData.bagData:getNumByTempId(refreshItemId)if item_has_num<
tonumber(refreshTb[2])then self._isCheckItem=false end end function _refresh(self,n)local refreshType=n.data.refreshType
local type=n.data.type if refreshType=="auto"then if self.buyPanel then g.moduleManager.close(self.buyPanel)end self:_initFree()
elseif refreshType=="ok"then if type==g.shopConst.SHOP_REFRESH_TYPE_MONEY then g.spendManager:spendByInfo(self.coin_type,
self.currentGold)elseif type==g.shopConst.SHOP_REFRESH_TYPE_ITEM then self._isCheckItem=true elseif type==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE
then self:_initFree()end elseif refreshType=="multi"then self._isCheckItem=true self:_initFree()end AudioEngine.playEffectByID(
g.soundConst.SOUND_CHANGE_PAGE_BTN)self._listViewAdapter:resetData(self.proxy:getItemsData())self:_startMotion(self._listViewAdapter)
self:_updateHasNum()end function _buy(self,n)if self.buyPanel then g.moduleManager.close(self.buyPanel)end if not self.currentSelect
then self._listViewAdapter:resetData(self.proxy:getItemsData())return end local ret=n.data.ret if ret=="auto"or ret==
"check"then g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))return end local buyNum=n.data.buyNum local
showdata={self.currentSelect.rewardFormat[1],self.currentSelect.rewardFormat[2],self.currentSelect.rewardFormat[3]*
buyNum}if self.currentSelect.dbShopItem.ware_type==1 then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif self.currentSelect.dbShopItem.ware_type==0 then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)end g.rewardListInfoManager:showInfo({
showdata},nil,g.rewardListInfoManager.xinxianying)g.rewardManager:addRewardByFixSingleData(showdata,false)local index=
self.tabButtons and self.tabButtons.currentBtn and self.tabButtons.currentBtn:getTag()if index==g.shopConst.BT_SHOP and
self._listViewAdapter then self._listViewAdapter:resetData(self.proxy:getItemsData())elseif index==g.shopConst.BT_REWARD
and self._listViewAdapterReward then self._listViewAdapterReward:resetData(self.proxy:getRewardData())end self:checkRedPoint()
end function _sell(self,n)g.mainData.userdata:addCopper(n.data)g.moduleManager.close(g.panelNameConst.shopAutoSellPanel)
end function getNextRefreshTime(self)local time_arr=self._shopConfig.refresh_time local nowTime=g.timeManager:getServerTime()
local zeroTimeStamp=g.timeUtil:getToday0AmTimeStamp(nowTime)local now_str=g.timeUtil:getStrBySecond(nowTime-
zeroTimeStamp)local nextRefreshTime,isnew=g.mathUtil:getNextValueInSequence(time_arr,tonumber(now_str))return
nextRefreshTime,isnew end function refreshByDataBase(self)local if_refresh=self._shopConfig.if_refresh if if_refresh==0
then return false else return true end end function autoRefreshShow(self)local if_auto_refresh=self._shopConfig.if_auto_refresh
if if_auto_refresh==0 then return false else return true end end function getCurrentRefreshGold(self,refresh_num)local
tb=self._shopConfig.buy_refresh_price for k,v in ipairs(tb)do if refresh_num<v[1]then return v[2]end end end function
checkAutoSell(self)local autoGoods=self.proxy:getBagAutoGoods()if#autoGoods>0 then g.moduleManager.open(g.panelNameConst.shopAutoSellPanel,
autoGoods)else Logger.showTrace("没有垃圾物品")end end function backPanel(self)super.backPanel(self)self._resourcesUI:backShow()
end function _link(self)local id=self._shopConfig.link_target_id local data=self._shopConfig.link_target_data if id then
g.linkTargetManager:linkById(id,data)self._close()else end end function getBuyTimes(self,iteminfo)local nums=self:getBuyNums(
iteminfo)local buyMax=g.databaseManager.currentConfigReader:getShopBuyLimit()local buyLimit=iteminfo:getCanBuyNum()if
buyLimit==-1 then if nums>buyMax then return buyMax else return nums end else if buyLimit<buyMax then if nums<buyLimit
then return nums else return buyLimit end else if nums<buyMax then return nums else return buyMax end end end end
function getBuyNums(self,iteminfo)local money1,money2=self:getHasPrice(iteminfo)local price1=iteminfo.price1 local
price2=iteminfo.price2 local hasPrice1=0 local hasPrice2=0 if iteminfo:hasIncreaseGold()then local totlePrice=0 local
hasNum=0 local lim=iteminfo:getCanBuyNum()while totlePrice<money1 do hasNum=hasNum+1 if lim~=-1 and hasNum>lim then return lim end if hasNum>100000 then return 100000 end local step=iteminfo.basePrice+iteminfo:getCurrentIncreaseGold(iteminfo.dbShopItem.increase_array,iteminfo.buyNum
+hasNum-1)if step<=0 then return lim~=-1 and lim or 100000 end totlePrice=totlePrice+step if totlePrice>money1 then return hasNum-1 end end return hasNum else hasPrice1=math.floor(money1/price1)if money2 then hasPrice2=math.floor(money2/price2)
return hasPrice1<hasPrice2 and hasPrice1 or hasPrice2 else return hasPrice1 end end end function getHasPrice(self,
iteminfo)local _,money1=g.spendManager:checkIsEnoughByInfo(iteminfo.priceType1,0,false)local __,money2 if iteminfo.priceType2
then if iteminfo.priceType2==g.priceTypeConst.ITEM then if g.itemFactory:getItemTypeByTid(iteminfo["price2Id"])==g.itemConsts.ITEM_TYPE_ARM
then money2=g.mainData.bagData:getArmNumByTempId(iteminfo["price2Id"])elseif g.itemFactory:getItemTypeByTid(iteminfo[
"price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then money2=g.mainData.bagData:getGodAnimalNumByTempId(iteminfo[
"price2Id"])else money2=g.mainData.bagData:getNumByTempId(iteminfo["price2Id"])end elseif iteminfo.priceType2==g.priceTypeConst.HERO
then money2=g.mainData.herosData:getProgressHeroNum(iteminfo["price2Id"])else __,money2=g.spendManager:checkIsEnoughByInfo(
iteminfo.priceType2,0,false)end end return money1,money2 end function dispose(self)self.proxy:clearShowTip()self:unloadEffect()
g.assetManager:removeSpriteFrameByName("shop")if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter
=nil end if self._freetimeLblAdapter then self._freetimeLblAdapter:dispose()self._freetimeLblAdapter=nil end if self._resourcesUI
then self._resourcesUI:dispose()self._resourcesUI=nil end if self._listViewAdapter then self._listViewAdapter:dispose()
self._listViewAdapter=nil end if self._listViewAdapterReward then self._listViewAdapterReward:dispose()self._listViewAdapterReward
=nil end self:_removeNoter()self.shopFlag=nil self.rewardFlag=nil self.refreshItemIcon=nil self.proxy:setFlag(false)self.proxy
=nil super.dispose(self)end end end,true)_R("game/modules/shop/EnShopProxy",function(...)module(...,_SC"BaseProxy",_PS)
_B(_M,"ins",1867,"ctor",223)function essentialData(a)return{g.mainData.legionData,g.mainData.arenaData,g.mainData.dotaData,
g.mainData.fiendData,g.mainData.shopArenaData,g.mainData.shopSoulData,g.mainData.shopTowerData,g.mainData.shopClanData,g.mainData.shopGoldData,
g.mainData.shopAwakeData,g.mainData.shopSteryData,g.mainData.shopRenownData,g.mainData.shopHonourData,g.mainData.shopPetData,
g.mainData.shopCrossBattleData,g.mainData.shopSoloData,g.mainData.shopGodData,g.mainData.shopDevilCopyData,g.mainData.shopExchangeData,
g.mainData.shopSoaringCopyData}end function checkRedPoint(a)g.mainData.shopGoldData:checkRedPoint()g.mainData.shopSoulData:checkRedPoint()
g.mainData.shopArenaData:checkRedPoint()g.mainData.shopTowerData:checkRedPoint()g.mainData.shopClanData:checkRedPoint()g.mainData.shopAwakeData:checkRedPoint()
g.mainData.shopRenownData:checkRedPoint()g.mainData.shopPetData:checkRedPoint()g.mainData.shopHonourData:checkRedPoint()
g.mainData.shopSoloData:checkRedPoint()g.mainData.shopCrossBattleData:checkRedPoint()g.mainData.shopGodData:checkRedPoint()
g.mainData.shopExchangeData:checkRedPoint()end _B(_M,"checkShopStery",671)end)_R("game/modules/shop/ShopTestPanel",
function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b)super.ctor(a,b)a:addContent()a:addButtons()end function
addContent(a)local b=ImageView:create()b:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,
"big/big_bg_main.png"))b:setAnchorPoint(ccp(0.5,0.5))b:setPosition(ccp(a:getContentSize().width*0.5,320))b:setScaleX(a:getContentSize().width
/b:getContentSize().width)b:setScaleY(a:getContentSize().height/b:getContentSize().height)a:addWidget(b)end _B(_M,
"showBtn",3415)function addButtons(a)local b=require("ui.Button")local c={
"jsonUI/publicSource/button/public_button_xuanqu.png","",""}a.closeBtn=b:new{title=lang("translate_83"),onClick=function()
a:close()end,bgs=c}a:showBtn(a.closeBtn,ccp(100,600))a.arenaShopBtn=b:new{title=lang("translate_429"),onClick=function()
a:arenaShop()end,bgs=c}a:showBtn(a.arenaShopBtn,ccp(100,400))a.towerShopBtn=b:new{title=lang("translate_430"),onClick=
function()a:towerShop()end,bgs=c}a:showBtn(a.towerShopBtn,ccp(100,300))a.soulShopBtn=b:new{title=lang("translate_431"),
onClick=function()a:soulShop()end,bgs=c}a:showBtn(a.soulShopBtn,ccp(100,100))a.goldShopBtn=b:new{title=lang(
"translate_432"),onClick=function()a:goldShop()end,bgs=c}a:showBtn(a.goldShopBtn,ccp(300,100))a.shopEnterBtn=b:new{title
=lang("translate_433"),onClick=function()a:shopEnter()end,bgs=c}a:showBtn(a.shopEnterBtn,ccp(300,300))a.itemIconBtn=b:new{
title=lang("translate_434"),onClick=function()a:itemIcon()end,bgs=c}a:showBtn(a.itemIconBtn,ccp(700,600))a.steryShopBtn=
b:new{title=lang("translate_435"),onClick=function()a:steryShop()end,bgs=c}a:showBtn(a.steryShopBtn,ccp(700,400))a.addVipBtn
=b:new{title=lang("translate_436"),onClick=function()a:batchUse()end,bgs=c}a:showBtn(a.addVipBtn,ccp(700,200))a.addRenownBtn
=b:new{title=lang("translate_750"),onClick=function()a:renownShop()end,bgs=c}a:showBtn(a.addRenownBtn,ccp(500,200))a.addGodBtn
=b:new{title=lang("ui_1821"),onClick=function()a:godShop()end,bgs=c}a:showBtn(a.addGodBtn,ccp(900,200))end function
godShop(a)g.moduleManager.open(g.panelNameConst.heroLegendShopPanel)end function batchUse(a)print("num is ",g.mainData.bagData:getNumByTempId(
22102))g.moduleManager.open(g.panelNameConst.buyItemBatchUsePanel,{id=22102,callback=function(a)print(
"call back function")print(g.mainData.bagData:getNumByTempId(22102))a()end})end function addVip(a)local b=require(
"game.modules.shop.steryShop.steryOpen.SteryShopOpenBtn"):new()a:addWidget(b)b:setPosition(ccp(900,200))end function
steryShop(a)g.moduleManager.open(g.panelNameConst.steryShopOpenPanel,{cb=function()print("end")end})end function
renownShop(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_RENOWN)end function shopEnter(a)g.moduleManager.open(g.panelNameConst.shopLinkPanel)
end function arenaShop(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_ARENA)print("=-=x-x=-x=x-=x-=    ",g.mainData.shopArenaData:checkHasBoughtGuideGood())
end function towerShop(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_TOWER)end function soulShop(a)g.shopManager:openShopById(
g.shopConst.SHOP_TYPE_SOUL)end function itemIcon(a)g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=22102})end
function goldShop(a)g.moduleManager.open(g.panelNameConst.goldShopPanel)end function dispose(a)a=nil end function
getName(a)return g.panelNameConst.testShopPanel end end)_R("game/modules/shop/arenaShop/ArenaShopBuyPanel",function(...)
module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)ArenaShopProxy=_RM"shop.arenaShop.ArenaShopProxy"function ctor(
a,b,...)super.ctor(a,b,...)a.proxy=ArenaShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)
end _B(_M,"dispose",1693)function showFinished(a)super.showFinished(a)a:regGuide()end function getName(a)return g.panelNameConst.arenaShopBuyPanel
end function getGuideName(a)return"ArenaShopBuyPanel"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)function
guideProcess(a,b)a._guideDto=b if b.subFlag==2 then local c=a.bt_confirm a:_guideLogic(c)end end _B(_M,"_guideLogic",
7382,"guideClear",108)end)_R("game/modules/shop/arenaShop/ArenaShopPanel",function(...)module(...,_SM
"shop.BaseShopPanel",_PS)ArenaShopView=_RM"shop.arenaShop.ArenaShopView"function ctor(a,b)super.ctor(a,b)a.panel=
ArenaShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()
end function showFinished(a)a.panel:showFinished()end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.arenaShopPanel
end end)_R("game/modules/shop/arenaShop/ArenaShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",
951)function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_ARENA a.bindableData=g.mainData.shopArenaData a.isShowRewardTip
=true a:readCommonQuickBuyData()end function getGuideName(a)return"ArenaShopProxy"end _B(_M,"guideProcess",1592,
"guideClear",2226)end)_R("game/modules/shop/arenaShop/ArenaShopView",function(...)module(...,_SM"shop.BaseShopView",_PS)
ArenaShopProxy=_RM"shop.arenaShop.ArenaShopProxy"function ctor(a,b)super.ctor(a,b)a.proxy=ArenaShopProxy:ins()a:_initShopConfig()
a:_initLayout()a:check()g.stat.sendStat(g.pointConst.POINT_SHOP_ARENA)a.proxy:checkDataAvialable(function(...)a:init();
end)end function showFinished(a)a:regGuide()end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_ARENA_BUY,
a._buy,a)regNotification(g.shopConst.NOTE_SHOP_ARENA_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(
a)removeNotification(g.shopConst.NOTE_SHOP_ARENA_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_ARENA_REFRESH,a)end _B(
_M,"dispose",1693)function getGuideName(a)return"ArenaShopView"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)a._guideDto=b if b.subFlag==2 then local function c()a:nextGuide()end g.guideUIManager:lockScreen(
ccp(0,0),0,0,c)return elseif b.subFlag==1 then local d=a.button_back a:_guideLogic(d,true)elseif b.subFlag==3 then local
e=a.bt_reward a:_guideLogic(e)elseif b.subFlag==5 then a:nextGuide()return elseif b.subFlag==6 then local f=g.databaseManager.currentConfigReader:getShopRewardTipsLevel()
if g.mainData.userdata.level>=f then g.guideManager:jump(a._guideDto)else a:openRewardTip(true)a:nextGuide()end return
elseif b.subFlag==4 then a:setMovedEnabledOfGuide(false)if g.mainData.shopArenaData:checkHasBoughtGuideGood()then g.guideManager:jump(
a._guideDto)a:setMovedEnabledOfGuide(true)return end g.guideUIManager:lockScreen(ccp(0,0),0,0)local h=CCDelayTime:create(
1/60)local i=CCCallFunc:create(function()g.guideUIManager:hideBlack()g.guideUIManager:unlockScreen()local b=a._listViewAdapterReward:getCellByIndex(
1)b:regNextGuideCb(function()a:nextGuide()end)a:_guideLogic(b:getGuideBtn())end)a:runAction(CCSequence:createWithTwoActions(
h,i))end end _B(_M,"_guideLogic",7915,"guideClear",4688)end)_R("game/modules/shop/awakeShop/AwakeShopBuyPanel",function(
...)module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)AwakeShopProxy=_RM"shop.awakeShop.AwakeShopProxy"function
ctor(a,b,...)super.ctor(a,b,...)a.proxy=AwakeShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)
end _B(_M,"dispose",1024)function getName(a)return g.panelNameConst.awakeShopBuyPanel end end)_A(
"game/modules/shop/awakeShop/AwakeShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")_R(
"game/modules/shop/awakeShop/AwakeShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)AwakeShopView=_RM
"shop.awakeShop.AwakeShopView"function ctor(a,b)super.ctor(a,b)a.panel=AwakeShopView:new({closeCb=function()a:close()end,
flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()end _B(_M,"dispose",2076)function getName(a)
return g.panelNameConst.awakeShopPanel end end)_R("game/modules/shop/awakeShop/AwakeShopProxy",function(...)module(...,
_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_AWAKE a.bindableData
=g.mainData.shopAwakeData a.isShowTip=true a.isShowBuyTip=true a.select=false a:readQuickBuyData()end end)_R(
"game/modules/shop/awakeShop/AwakeShopView",function(...)module(...,_SM"shop.BaseShopView",_PS)AwakeShopProxy=_RM
"shop.awakeShop.AwakeShopProxy"AwakeShopItemCell=_RM"shop.awakeShop.AwakeShopItemCell"function ctor(a,b)super.ctor(a,b)a.proxy
=AwakeShopProxy:ins()a:_initShopConfig()a:_initLayout()a:check()g.stat.sendStat(g.pointConst.POINT_SHOP_AWAKE)a.proxy:checkDataAvialable(
function(...)a:init()end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_AWAKE_BUY,a._buy,
a)regNotification(g.shopConst.NOTE_SHOP_AWAKE_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_AWAKE_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_AWAKE_REFRESH,a)end _B(_M,
"_initListView",4842)function cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("AwakeShopItemCell")
if d~=nil then return d end d=AwakeShopItemCell:new()d:setCellType("AwakeShopItemCell")d:setCallBack(function(b)a:_shopSelect(
b)end)return d end _B(_M,"_shopSelect",7914)function dispose(a)super.dispose(a)a.proxy=nil sendNotification(g.noteConst.NOTE_DISCOVER_START_MOVE)
end end)_R("game/modules/shop/checkPointManager/CheckPointManager",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,
"ins",951)function new(a,...)if _ins~=nil then Logger.showFatal("CheckPointManager 是一个单例，不能手动初始化")end return super.new(a,
...)end _B(_M,"ctor",950)function regShopRedPoint(a,b,c)a.checkRedPointTb=a.checkRedPointTb or{}a.checkRedPointTb[b]=c
local d=false for e,f in pairs(a.checkRedPointTb)do if f==true then d=true break end end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_SHANGDIAN,isShow=d,isAct=true})end end)_R(
"game/modules/shop/clanCrossServerShop/ClanCrossServerShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)ClanCrossServerShopProxy=_RM
"shop.clanCrossServerShop.ClanCrossServerShopProxy"function ctor(a,b,...)super.ctor(a,b,...)a.proxy=
ClanCrossServerShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)end _B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.clanCrossServerShopBuyPanel end end)_R(
"game/modules/shop/clanCrossServerShop/ClanCrossServerShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)
ClanCrossServerShopView=_RM"shop.clanCrossServerShop.ClanCrossServerShopView"function ctor(a,b)super.ctor(a,b)a.panel=
ClanCrossServerShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()
a:panelReady()end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.clanCrossServerShopPanel end end)_R(
"game/modules/shop/clanCrossServerShop/ClanCrossServerShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(
_M,"ins",951)function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER a.bindableData=g.mainData.shopClanCrossServerData
a.isShowRewardTip=true a:readCommonQuickBuyData()end end)_R(
"game/modules/shop/clanCrossServerShop/ClanCrossServerShopView",function(...)module(...,_SM"shop.BaseShopView",_PS)
ClanCrossServerShopProxy=_RM"shop.clanCrossServerShop.ClanCrossServerShopProxy"function ctor(a,b)super.ctor(a,b)a.proxy=
ClanCrossServerShopProxy:ins()a:_initShopConfig()a:_initLayout()a.bt_quickBuy:setVisible(false)a:check()a.proxy:checkDataAvialable(
function(...)a:init()end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_BUY,
a._buy,a)regNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(
a)removeNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH,
a)end _B(_M,"dispose",1024)end)_R("game/modules/shop/clanShop/ClanShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)ClanShopProxy=_RM"shop.clanShop.ClanShopProxy"function ctor(a,b,...)super.ctor(
a,b,...)a.proxy=ClanShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)end _B(_M,"dispose",
1024)function getName(a)return g.panelNameConst.clanShopBuyPanel end end)_R("game/modules/shop/clanShop/ClanShopPanel",
function(...)module(...,_SM"shop.BaseShopPanel",_PS)ClanShopView=_RM"shop.clanShop.ClanShopView"function ctor(a,b)super.ctor(
a,b)a.panel=ClanShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()
a:panelReady()end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.clanShopPanel end end)_R(
"game/modules/shop/clanShop/ClanShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)function
ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_CLAN a.bindableData=g.mainData.shopClanData a.isShowRewardTip=true
a:readCommonQuickBuyData()end end)_R("game/modules/shop/clanShop/ClanShopView",function(...)module(...,_SM
"shop.BaseShopView",_PS)ClanShopProxy=_RM"shop.clanShop.ClanShopProxy"function ctor(a,b)super.ctor(a,b)a.proxy=
ClanShopProxy:ins()a:_initShopConfig()a:_initLayout()a:check()g.stat.sendStat(g.pointConst.POINT_SHOP_CLAN)a.proxy:checkDataAvialable(
function(...)a:init()end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_CLAN_BUY,a._buy,
a)regNotification(g.shopConst.NOTE_SHOP_CLAN_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_CLAN_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_CLAN_REFRESH,a)end _B(_M,
"dispose",1024)end)_R("game/modules/shop/classicsWarShop/ClassicsWarShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)ClassicsWarShopProxy=_RM"shop.classicsWarShop.ClassicsWarShopProxy"function
ctor(a,b,...)super.ctor(a,b,...)a.proxy=ClassicsWarShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(
a.iteminfo)end _B(_M,"dispose",1024)function getName(a)return g.panelNameConst.classicsWarShopBuyPanel end end)_R(
"game/modules/shop/classicsWarShop/ClassicsWarShopCell",function(...)module(...,_SM"shop.components.shopCell.ShopItemUI",
_PS)function setBuyTimesStatus(a)a.lb_note:setVisible(false)a.lb_times:setVisible(true)a.panel_noMore:setVisible(false)a._goVip
=false if a._data:getCanBuyNum()==-1 then a.lb_times:setVisible(false)else local b if a._data.dbShopItem.ware_type==0
then b=""else local c=g.shopManager:findDBShopConfigById(a._data.dbShopId)if c["refresh_day"]then b=lang(
"shop_item_ui_status_tip3")else b=lang("shop_item_ui_status_tip2")end end a.lb_times:setText(string.format(lang(
"shop_item_ui_status_tip1"),b,a._data:getCanBuyNum()))if a._data:getCanBuyNum()==0 then if a._data.dbShopItem.vip_buy_increase
and#a._data.dbShopItem.vip_buy_increase>0 then if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()
then a.panel_noMore:setVisible(true)else a.panel_noMore:setVisible(false)a._goVip=true end else a.panel_noMore:setVisible(
true)if a.icon then a.icon:setTipsVisible(false)end end end end local d=a._data.dbShopItem.ware_limit if d then d=d[1]
else d={}end if d[1]==1 then local e=g.mainData.userdata.level local f=d[2]or 0 if e<f then a.lb_times:setText(string.format(
lang("translate_2551"),d[2]))end elseif d[1]==11 then local h=g.mainData.classicsWarData:getFightPoint()local i=d[2]or 0
if h<i then a.lb_times:setText(string.format(lang("translate_2552"),d[2]))end end end function checkBuy(a,b)local c=a._data.dbShopItem.ware_limit
local d=false if c then c=c[1]else c={}end if c[1]==1 then local e=g.mainData.userdata.level if e<c[2]then g.util:shader(
a.bt_buy,1,true)a.bt_buy:setTouchEnabled(false)d=true else a.bt_buy:setTouchEnabled(true)g.util:shader(a.bt_buy,0,true)
end elseif c[1]==11 then local f=g.mainData.classicsWarData:getFightPoint()if f<c[2]then g.util:shader(a.bt_buy,1,true)a.bt_buy:setTouchEnabled(
false)d=true else a.bt_buy:setTouchEnabled(true)g.util:shader(a.bt_buy,0,true)end end if not d and(((b:getCanBuyNum()==-
1 or b:getCanBuyNum()>0)and a.canBuy==true)or a._goVip)then a.bt_buy:setTouchEnabled(true)a.bt_exchange:setTouchEnabled(
true)g.util:shader(a.bt_buy,0,true)g.util:shader(a.bt_exchange,0,true)else a.bt_buy:setTouchEnabled(false)a.bt_exchange:setTouchEnabled(
false)g.util:shader(a.bt_buy,1,true)g.util:shader(a.bt_exchange,1,true)end end end)_R(
"game/modules/shop/classicsWarShop/ClassicsWarShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)
ClassicsWarShopView=_RM"shop.classicsWarShop.ClassicsWarShopView"function ctor(a,b)super.ctor(a,b)a.panel=
ClassicsWarShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()
end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.classicsWarShopPanel end end)_R(
"game/modules/shop/classicsWarShop/ClassicsWarShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",
951)function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_CLASSICSWAR a.bindableData=g.mainData.classicsWarShopData
end function getShopItemsByType(a,b)local c=1 if b==g.shopConst.BT_WEEK then c=2 end local d={}local e=g.mainData.userdata.level
for f,h in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do if e>=(h.dbShopItem.client_show_limit or 0)and h.dbShopItem.ware_tabs
==c then table.insert(d,h)end end a:sortGoodData(d)return d end function getQuikShopItems(a)local b={}local c=1 local d=
g.mainData.userdata.level for e,f in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do if d>=(f.dbShopItem.client_show_limit
or 0)and f.dbShopItem.ware_tabs==c and(not a:checkIsLock(f))and a:checkIsHasBuyNum(f)then table.insert(b,f)end end a:sortGoodData(
b)return b end function checkIsLock(a,b)if b==nil then return true end local c=b.dbShopItem.ware_limit if c then c=c[1]
else c={}end if c[1]==1 then local d=g.mainData.userdata.level if d<c[2]then return true else return false end elseif c[
1]==11 then local e=g.mainData.classicsWarData:getFightPoint()if e<c[2]then return true else return false end end return
false end function checkIsHasBuyNum(a,b)return(b:getCanBuyNum()==-1 or b:getCanBuyNum()>0)end end)_R(
"game/modules/shop/classicsWarShop/ClassicsWarShopView",function(...)module(...,_SM"shop.BaseShopView",_PS)
ClassicsWarShopProxy=_RM"shop.classicsWarShop.ClassicsWarShopProxy"ClassicsWarShopCell=_RM
"shop.classicsWarShop.ClassicsWarShopCell"function ctor(a,b)super.ctor(a,b)a.proxy=ClassicsWarShopProxy:ins()a:_initShopConfig()
a:_initLayout()a:check()a.weekFlag=true a.proxy:checkDataAvialable(function(...)a:init()a:_freshRed()end)end function
_freshRed(a)if a.Image_weekreward_red then g.classicsWarRedTree:freshUIState(a.Image_weekreward_red,g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK,
g.redDotNodeConst.REDDOT_TYPE_NORMAL)end end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_CLASSICS_WAR_BUY,
a._buy,a)regNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a._freshRed,a)end function _removeNoter(a)super._removeNoter(
a)removeNotification(g.shopConst.NOTE_SHOP_CLASSICS_WAR_BUY,a)removeNotification(g.shopConst.NOTE_CLASSICSWAR_RED_CHANGE,
a)end function _initLayout(a)g.assetManager:addSpriteFrameByName("shop")a.panel=g.baseJsonUI:new(
"UI_Shop_classicswar_Panel")a.bt_refresh=a.panel:getUIByName("Button_refresh")a.bt_shop=a.panel:getUIByName(
"Button_shop")a.bt_reward=a.panel:getUIByName("Button_reward")a.img_mainBg=a.panel:getUIByName("Image_mainBg")a.img_title
=a.panel:getUIByName("Image_word_title")a.lb_note=a.panel:getUIByName("Label_note")a.lb_time=a.panel:getUIByName(
"Label_time")a.img_coin2=a.panel:getUIByName("Image_coin")a.lb_refreshCoinNum=a.panel:getUIByName(
"Label_refresh_coin_num")a.panel_refresh=a.panel:getUIByName("Panel_refresh")a.panel_refresh_x=a.panel_refresh:getPositionX()
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")a.listview=a.panel:getUIByName("ListView_show")a.listview_reward
=a.panel:getUIByName("ListView_reward")a.ListView_week_reward=a.panel:getUIByName("ListView_week_reward")a.button_five=a.panel:getUIByName(
"Button_five")a.lb_max_times=a.panel:getUIByName("Label_remain_num")a.img_talk=a.panel:getUIByName("Image_talk")a.lb_talk
=a.panel:getUIByName("Label_talk")a.img_pic=a.panel:getUIByName("Image_picture")a.panel_note=a.panel:getUIByName(
"Panel_des")a.button_back=a.panel:getUIByName("Button_back")a.panel_free=a.panel:getUIByName("Panel_free")a.lb_autoDes=a.panel:getUIByName(
"Label_autoDes")a.lb_freeNum=a.panel:getUIByName("Label_freeNum")a.lb_lessTimer=a.panel:getUIByName("Label_count_down")a.panel_choose
=a.panel:getUIByName("Panel_choose")a.img_bg_select=a.panel:getUIByName("Image_bgSelect")a.img_select=a.panel:getUIByName(
"Image_select")a.Image_weekreward_red=a.panel:getUIByName("Image_weekreward_red")a.Button_week_reward=a.panel:getUIByName(
"Button_week_reward")a.bt_shop:setTag(g.shopConst.BT_SHOP)a.bt_reward:setTag(g.shopConst.BT_REWARD)a.Button_week_reward:setTag(
g.shopConst.BT_WEEK)a:addChild(a.panel)a:setSize(a.panel:getSize())a.bt_refresh:setTitleText("")a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:_initButtonQuickBuy()end _B(_M,"_initListView",6636)function
cellCreater1(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("ClassicsWarShopCell")if d~=nil then return d
end d=ClassicsWarShopCell:new()d:setCellType("ClassicsWarShopCell")d:setCallBack(function(b)a:_shopSelect(b)end)return d
end _B(_M,"_initButtons",8278)function onBtnCallback(a,b)if not a._listViewAdapter then return end if b==g.shopConst.BT_SHOP
then a.shopFlag=false a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_SHOP))a:_startMotion(a._listViewAdapter)
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD then a.rewardFlag=false a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)a:openRewardTip()elseif b==g.shopConst.BT_WEEK then a.weekFlag=false a._listViewAdapter:resetData(
a.proxy:getShopItemsByType(g.shopConst.BT_WEEK))a:_startMotion(a._listViewAdapter)g.classicsWarRedTree:cleanWeekShopRedState()
g.classicsWarRedTree:freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK)end if b==g.shopConst.BT_SHOP then a.listview:setVisible(
true)a.listview_reward:setVisible(false)a.ListView_week_reward:setVisible(false)elseif b==g.shopConst.BT_REWARD then a.listview:setVisible(
false)a.listview_reward:setVisible(true)a.ListView_week_reward:setVisible(false)elseif b==g.shopConst.BT_WEEK then a.listview:setVisible(
true)a.listview_reward:setVisible(false)a.ListView_week_reward:setVisible(false)end end _B(_M,"listViewDelay",815,"_buy",
7849,"_freshShopList",7046,"onCommonQuickBuy",5048,"_shopSelect",5065,"dispose",973)end)_R(
"game/modules/shop/components/buyItemBatchUse/BuyItemBatchUsePanel",function(...)module(...,_SM"shop.BaseShopBuyPanel",
_PS)GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"PageNavigator=_RU"PageNavigatorUI"_B(_M,"ctor",7352,"_addNoter",2386,
"_removeNoter",1749,"_updateHasNum",3474,"init",1551,"initlayout",8342)function initPanelData(a)if a.icon==nil then a.icon
=g.priceIconFactory:createIconByTable(a.currentItem.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,true)a.image_icon:addChild(
a.icon)else a.icon:removeFromParentAndCleanup(true)a.icon=nil a:initPanelData()return end if a.currentItem.item_type==g.priceTypeConst.ITEM
then a.label_name:setText(a.currentItem.itemData.dbItem.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
a.currentItem.itemData.dbItem.quality)))a.label_ownNum:setText(g.mainData.bagData:getNumByTempId(a.currentItem.itemData.templateId))
elseif a.currentItem.item_type==g.priceTypeConst.HERO then a.label_name:setText(a.currentItem.itemData.name)a.label_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.init_quality)))a.label_ownNum:setText(g.mainData.herosData:getHtidNum(
a.currentItem.itemData.id))else a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a.currentItem.item_type,
0))local b,c=g.spendManager:checkIsEnoughByInfo(a.currentItem.item_type,0,false)a.label_ownNum:setText(c)end local d=a:getBuyTimes(
a.currentItem)a._pageNavigator:regPageInfo(d,1)a._pageNavigator:setCurrentPage(1)a:setPriceStatus(a.currentItem,1)a:setTodayBuyLabel()
a.label_num:setText(a._pageNavigator:getCurrentPage())if a.isFlag then a:choose(true)else a:choose(false)end end _B(_M,
"setPriceStatus",6453,"setTodayBuyLabel",5449,"createTabEvent",7231,"createTabSound",6065,"min",2897,"max",3785,"addTen",
3877,"reduceTen",3879,"shopBuy",2434,"choose",4219)function _refresh(a,b)local c=b.data.buyNum local d=b.data.ret if d==
"auto"or d=="check"then g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))a:close()return end local e={a.currentItem.rewardFormat[
1],a.currentItem.rewardFormat[2],a.currentItem.rewardFormat[3]*c}local f if a.currentItem.rewardFormat[1]==g.priceTypeConst.ITEM
then f=g.itemFactory:getRecord(a.currentItem.rewardFormat[2]).name elseif a.currentItem.rewardFormat[1]==g.priceTypeConst.HERO
then f=g.databaseManager.heroReader:getRowById(a.currentItem.rewardFormat[2]).name end if not a._choose then AudioEngine.playEffectByID(
g.soundConst.SOUND_MISSION_GAIN)g.alertSuspend:showAlert(string.format(lang("shop_buy_tip"),f,a.currentItem.rewardFormat[
3]*c))else a._buyNum=a.currentItem.rewardFormat[3]*c end g.rewardManager:addRewardByFixSingleData(e,false)end _B(_M,
"dispose",4438,"getName",368)end)_R("game/modules/shop/components/buyItemPopup/BuyItemPopupPanel",function(...)module(
...,_SM"shop.BaseShopBuyPanel",_PS)GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"PageNavigator=_RU"PageNavigatorUI"_B(_M,
"ctor",7240,"_addNoter",2386,"_removeNoter",1749)function _updateHasNum(a)if a.currentItem.item_type==g.priceTypeConst.ITEM
then a.label_name:setText(a.currentItem.itemData.dbItem.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
a.currentItem.itemData.dbItem.quality)))a.label_ownNum:setText(g.mainData.bagData:getNumByTempId(a.currentItem.itemData.templateId))
elseif a.currentItem.item_type==g.priceTypeConst.HERO then a.label_name:setText(a.currentItem.itemData.name)a.label_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.init_quality)))a.label_ownNum:setText(g.mainData.herosData:getHtidNum(
a.currentItem.itemData.id))else a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a.currentItem.item_type,
0))local b,c=g.spendManager:checkIsEnoughByInfo(a.currentItem.item_type,0,false)a.label_ownNum:setText(c)end end _B(_M,
"init",1551,"initlayout",8319,"initPanelData",7427,"setPriceStatus",6453,"setTodayBuyLabel",5449,"createTabEvent",6866,
"createTabSound",6065,"min",2897,"max",3785,"addTen",3877,"reduceTen",3879,"shopBuy",2434)function _refresh(a,b)local c=
b.data.buyNum local d=b.data.ret if d=="auto"or d=="check"then g.alertSuspend:showAlert(lang(
"shop_base_view_goods_timeout"))a:close()return end local e={a.currentItem.rewardFormat[1],a.currentItem.rewardFormat[2],
a.currentItem.rewardFormat[3]*c}local f if a.currentItem.rewardFormat[1]==g.priceTypeConst.ITEM then f=g.itemFactory:getRecord(
a.currentItem.rewardFormat[2]).name elseif a.currentItem.rewardFormat[1]==g.priceTypeConst.HERO then f=g.databaseManager.heroReader:getRowById(
a.currentItem.rewardFormat[2]).name end AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.alertSuspend:showAlert(
string.format(lang("shop_buy_tip"),f,a.currentItem.rewardFormat[3]*c))g.rewardManager:addRewardByFixSingleData(e,false)a:close()
end _B(_M,"dispose",3469,"getName",369)end)_R("game/modules/shop/components/buyTip/ShopBuyTip",function(...)module(...,
_SU"BasePanel",_PS)_B(_M,"ctor",4890)function initlayout(a)a.panel=g.baseJsonUI:new("UI_Shop_BuyTips")a.label_tip1=a.panel:getUIByName(
"Label_tips1")a.label_tip2=a.panel:getUIByName("Label_tips2")a.img_choose=a.panel:getUIByName("Image_choose")a.bt_cancle
=a.panel:getUIByName("Button_back")a.bt_confirm=a.panel:getUIByName("Button_use")a.bt_confirm:enableTitleStroke(ccc3(
0x82,0x3d,0x0f),1,true)a.bt_cancle:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a:setOutSideClose(true)a:addWidget(a.panel)
a.img_choose:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._isSelect
=false a.label_tip1:setText(string.format(lang("translate_1619"),a._item_money,a._item_num,a._item_name))end _B(_M,
"selected",4170,"createTabEvent",5224,"createTabSound",4393,"setTipStatus",1268,"dispose",1764,"getName",467)end)_R(
"game/modules/shop/components/commonQuick/ShopCommonQuickChooseCell",function()return function(...)module(...,_SU
"BaseListViewCell",_PS)ShopItemIcon=_RS"itemIcon.ShopItemIcon"PageNavigator=require"ui.PageNavigatorUI"_B(_M,"ctor",1761)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_Shop_common_shortcutBuy_choose_cell"a.img_slot=a.panel:getUIByName
"Image_slot"a.lb_name=a.panel:getUIByName"Label_name"a.lb_own=a.panel:getUIByName"Label_own"a.img_select=a.panel:getUIByName
"Image_select1"a.lb_cost=a.panel:getUIByName"Label_costNum"a.label_buyNum=a.panel:getUIByName"Label_buyNum"a:addChild(a.panel)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))a.panel:addTouchEventListener(
function(b,c)a:selected(b,c)end)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"createTabEvent",5890,"createTabSound",3332,"onButtonAdd",5564,"onButtonReduce",5565,"_initNavigator",3543,
"getMaxPage",5510,"setProxy",583,"selected",6655,"setData",7277,"addIcon",5375)function setCellInfo(a)a:addIcon()a:_updateHasNum()
end _B(_M,"_updateHasNum",8244,"setSelected",2,"cancelSelected",2,"clearData",778,"dispose",2345)do function updatePage(
a)local b=a:getMaxPage()a._pageNavigator:regPageInfo((b and b>0)and b or 1,1)if a._info and a._info.selecte_num and a._info.selecte_num
>0 then a._pageNavigator:setCurrentPage(a._info.selecte_num)else a._pageNavigator:setCurrentPage(1)end if a._info then a._info.selecte_num
=a._pageNavigator:getCurrentPage()end a.lb_cost:setText(a._pageNavigator:getCurrentPage())end function initSelected(a)
local b=a._data and(a._data.gid or a._data.dbShopItemId)local c=(a.proxy and a.proxy.selectedCommonItemsMap)or{}if b~=
nil and(c[b]~=nil or(tonumber(b)and c[tonumber(b)]~=nil)or c[tostring(b)]~=nil)then a._isSelect=true else a._isSelect=
false end a.img_select:setVisible(a._isSelect)end local b=setData function setData(a,c,d)if c and c.shop_item then if c.shop_item.gid
==nil then c.shop_item.gid=c.shop_item.dbShopItemId end if c.gid==nil then c.gid=c.shop_item.gid or c.dbShopItemId end
end return b(a,c,d)end end end end,true)_R("game/modules/shop/components/commonQuick/ShopCommonQuickPanel",function()
return function(...)module(...,seeall("ui.BasePanel"),package.seeall)ListViewWithBaseCellAdapter=require(
"ui.ListViewWithBaseCellAdapter")TabButtonList=require("ui.TabButtonList")PageNavigator=require("ui.PageNavigatorUI")
ShopCommonQuickChooseCell=require("game.modules.shop.components.commonQuick.ShopCommonQuickChooseCell")BagConsts=require(
"game.modules.bag.BagConst.BagConsts")ShopCommonQuickResultCostCell=require(
"game.modules.shop.components.commonQuick.ShopCommonQuickResultCostCell")function ctor(self,options,args)super.ctor(self)
if type(args)~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self._shopType
=args.type self._proxy=args.proxy self._callback=args.callback self:_init()regNotification(g.noteConst.NOYR_CLEAR_CHECK_DATA,
self.resetCommonQuickPanel,self)end function _init(self)if self._proxy and self._proxy.ensureCommonQuickLoaded then self._proxy:ensureCommonQuickLoaded()end self:intButtonNameConfig()self:initGetItemsFunMap()self:_initlayout()
self:_initNavigator()self:_initListView()self:_setTagButtons()self:onBtnCallback(1)end function intButtonNameConfig(self)
self.buttonNameConfig={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_GOLD]={lang("ui_239")}self.buttonNameConfig[g.shopConst.SHOP_TYPE_TOWER]
={lang("ui_239"),lang("ui_179"),lang("ui_1154")}self.buttonNameConfig[g.shopConst.SHOP_TYPE_ARENA]={lang("ui_769")}self.buttonNameConfig[
g.shopConst.SHOP_TYPE_CLAN]={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_RENOWN]={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_HONOUR]
={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_SOLO]={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_CROSSBATTLE]={}self.buttonNameConfig[
g.shopConst.SHOP_TYPE_GOD]={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_HERO_LEGEND]={lang("ui_1081"),lang("ui_2358"),
lang("ui_2940")}self.buttonNameConfig[g.shopConst.SHOP_TYPE_CLASSICSWAR]={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_DEVILCOPY]
={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_NATIONALWAR]={}self.buttonNameConfig[g.shopConst.SHOP_TYPE_SOARINGCOPY]={}
end function initGetItemsFunMap(self)self.getItemsFunMap={}self.getItemsFunMap[g.shopConst.SHOP_TYPE_GOLD]=function()
return self._proxy:getItemsData()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_TOWER]=function(index)if index==1 then
return self._proxy:getGoodItemsByType(g.shopConst.GOODSITEM)elseif index==2 then return self._proxy:getGoodItemsByType(g.shopConst.PURPLEITEM)
elseif index==3 then return self._proxy:getGoodItemsByType(g.shopConst.ORANGEITEM)end end self.getItemsFunMap[g.shopConst.SHOP_TYPE_ARENA]
=function()return self._proxy:getItemsData()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_CLAN]=function()return self._proxy:getItemsData()
end self.getItemsFunMap[g.shopConst.SHOP_TYPE_RENOWN]=function()return self._proxy:getItemsData()end self.getItemsFunMap[
g.shopConst.SHOP_TYPE_HONOUR]=function()return self._proxy:getItemsData()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_SOLO]
=function()return self._proxy:getItemsData()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_CROSSBATTLE]=function()return
self._proxy:getItemsData()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_GOD]=function()return self._proxy:getItemsData()
end self.getItemsFunMap[g.shopConst.SHOP_TYPE_HERO_LEGEND]=function(index)if index==1 then return self._proxy:getGoodItemsByType(
g.shopConst.PURPLEITEM)elseif index==2 then return self._proxy:getGoodItemsByType(g.shopConst.ORANGEITEM)elseif index==3
then return self._proxy:getGoodItemsByType(g.shopConst.REDITEM)end end self.getItemsFunMap[g.shopConst.SHOP_TYPE_CLASSICSWAR]
=function()return self._proxy:getQuikShopItems()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_DEVILCOPY]=function()
return self._proxy:getItemsData()end self.getItemsFunMap[g.shopConst.SHOP_TYPE_SOARINGCOPY]=function()return self._proxy:getItemsData()
end self.getItemsFunMap[g.shopConst.SHOP_TYPE_NATIONALWAR]=function()return self._proxy:getItemsData()end end function
_initlayout(self)self.panel=g.baseJsonUI:new("UI_Shop_common_shortcutBuy_choose")self.bt_tag1=self.panel:getUIByName(
"Button_tag1")self.bt_tag2=self.panel:getUIByName("Button_tag2")self.bt_tag3=self.panel:getUIByName("Button_tag3")self.listview
=self.panel:getUIByName("ListView_show")self.lb_cost=self.panel:getUIByName("Label_costNum")self.img_bg=self.panel:getUIByName(
"Image_bg3")self.listView_price=self.panel:getUIByName("ListView_price")self:setOutSideClose(true)self:addWidget(self.panel)
self.bt_buy=self.panel:getUIByName("Button_buy")self.bt_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self:setButtonNames()end function
setButtonNames(self)local config=self.buttonNameConfig[self._shopType]if(config)then for index=1,3 do local name=config[
index]local button=self["bt_tag"..index]if(name)then button:setTitleText(name)else button:setVisible(false)end end end
end function checkBagIsFull(self)if self._shopType==g.shopConst.SHOP_TYPE_SOUL then if g.mainData.bagData:bagIsFullByBagType(
BagConsts.BAG_SOUL)then return true end if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return true
end elseif self._shopType==g.shopConst.SHOP_TYPE_AWAKE then if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)
then return true end elseif self._shopType==g.shopConst.SHOP_TYPE_PET then if g.mainData.bagData:bagIsFullByBagType(
BagConsts.BAG_PET)then return true end elseif self._shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then if g.mainData.bagData:bagIsFullByBagType(
BagConsts.BAG_GOD_ANIMAL)then return true end elseif self._shopType==g.shopConst.SHOP_TYPE_GEM then if g.mainData.bagData:bagIsFullByBagType(
BagConsts.BAG_GEM)then return true end end return false end function _initListView(self)self._listViewAdapter=
ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.listview,nil,122,5,2,466,10)self._listViewAdapter:regCellCreater(
self.cellCreater,self)end function _initNavigator(self)self._pageNavigator=PageNavigator:new()self._pageNavigator:regUI(
nil,nil,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)local has_gold=tonumber(g.mainData.userdata.gold)or 0 local saved_gl=self._proxy:getNormalAutoBuyGoldLimit()self._pageNavigator:regPageInfo(
math.max(has_gold,saved_gl,100),1)self._pageNavigator:setCurrentPage(saved_gl)self.lb_cost:setText(self._pageNavigator:getCurrentPage())
end function cellCreater(self,index,data)local cell=self._listViewAdapter:getCellByCellTypeFromPool(
"ShopCommonQuickChooseCell")if cell~=nil then return cell end cell=ShopCommonQuickChooseCell:new()cell:setCellType(
"ShopCommonQuickChooseCell")cell:setProxy(self._proxy)cell.onCellNumChangeCallback=function()self:onCellNumChange()end
return cell end function onCellNumChange(self)self:updateListViewPrice()end function updateListViewPrice(self)self.listView_price:removeAllItems()
local data=self._proxy:getCommomQuickCost()local resMap={}local itemMap=data["costItem"]for _,res in ipairs(data[
"costRes"])do for type,num in pairs(res)do resMap[type]=(resMap[type]or 0)+num end end for id,num in pairs(resMap)do
local cell=ShopCommonQuickResultCostCell:new()local path=g.priceIconFactory:getPriceIconPath(id)cell:setData(num,path)
self.listView_price:pushBackCustomItem(cell.panel)end for id,num in pairs(itemMap)do local cell=
ShopCommonQuickResultCostCell:new()local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(id)or""
cell:setData(num,path)self.listView_price:pushBackCustomItem(cell.panel)end end function _setTagButtons(self)self.tabButtons
=TabButtonList:new()local btnMap={}btnMap[self.bt_tag1]=function()self:onBtnCallback(1)end btnMap[self.bt_tag2]=function()
self:onBtnCallback(2)end btnMap[self.bt_tag3]=function()self:onBtnCallback(3)end self.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))self.tabButtons:setAllDefaultSound()
self.tabButtons:setButtons(btnMap)self.tabButtons:setDefaultSelect(self.bt_tag1)end function onBtnCallback(self,index)
local data={}local getItemsFun=self.getItemsFunMap[self._shopType]if(getItemsFun)then data=getItemsFun(index)end local
list={}for _,shopItem in ipairs(data)do table.insert(list,shopItem)end self._listViewAdapter:resetData(self._proxy:getCommonData(
list))self.img_bg:setVisible(self:isItemsCostGold(list))self:updateListViewPrice()end function isItemsCostGold(self,
items)for _,shopItem in ipairs(items)do if(shopItem["priceType1"]==g.priceTypeConst.GOLD and shopItem["price1"]>0)then
return true end if(shopItem["priceType2"]==g.priceTypeConst.GOLD and shopItem["price2"]>0)then return true end end
return false end function createTabEvent(self)local tab={}tab["Button_reduce500"]=function()self:reduce500()end tab[
"Button_add500"]=function()self:add500()end tab["Button_buy"]=function()self:quickBuy()end return tab end function
createTabSound(self)local tab={}tab["Button_reduce500"]=64 tab["Button_add500"]=64 tab["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function add500(self)self._pageNavigator:setCurrentPage(self._pageNavigator:getCurrentPage()+500)self.lb_cost:setText(
self._pageNavigator:getCurrentPage())self._proxy:setNormalAutoBuyGoldLimit(self._pageNavigator:getCurrentPage())end
function reduce500(self)local current_num=self._pageNavigator:getCurrentPage()local lower=100 if current_num-500>=lower
then self._pageNavigator:setCurrentPage(self._pageNavigator:getCurrentPage()-500)self.lb_cost:setText(self._pageNavigator:getCurrentPage())
else self._pageNavigator:setCurrentPage(lower)self.lb_cost:setText(lower)end self._proxy:setNormalAutoBuyGoldLimit(self._pageNavigator:getCurrentPage())
end function quickBuy(self)if self:checkBagIsFull()then return end if next(self._proxy.selectedCommonItemsMap)then local
cost=self._pageNavigator:getCurrentPage()self._proxy:quickCommonBuy(function()self:onQuickBuy()end)else g.alertSuspend:showAlert(
lang("ui_2664"))end end function onQuickBuy(self)if(self._callback)then self._callback()end self._callback=nil self:close()
end function resetCommonQuickPanel(self)self:onBtnCallback(1)end function dispose(self)super.dispose(self)
removeNotification(g.noteConst.NOYR_CLEAR_CHECK_DATA,self)self.panel=nil end function getName(self)return g.panelNameConst.shopCommonQuickPanel
end end end,true)_R("game/modules/shop/components/commonQuick/ShopCommonQuickResultCostCell",function()return function(
...)module(...,seeall("lib.Class"),package.seeall)function ctor(self)super.ctor(self)self:initPanel()end function
initPanel(self)self.panel=g.baseJsonUI:new("UI_Shop_common_shortcutBuy_show_cell")self.label_use1=self.panel:getUIByName(
"Label_use1")self.image_use_icon1=self.panel:getUIByName("Image_use_icon1")end function setData(self,num,path)self.label_use1:setText(
num)if type(path)=="string"and path~=""then self.image_use_icon1:loadTexture(path)end end end end,true)_R(
"game/modules/shop/components/commonQuick/ShopCommonQuickResultPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")ShopQuickResultCell=
require("game.modules.shop.components.quick.ShopQuickResultCell")TemplateItem=require("game.struct.item.TemplateItem")
ShopCommonQuickResultCostCell=require("game.modules.shop.components.commonQuick.ShopCommonQuickResultCostCell")function
ctor(self,options,args)super.ctor(self,options)if not args then if self.abortCtor then self:abortCtor()else self._closedDuringCtor
=true end return end self.data=args self:initPanel()self:showItems(args)self:showCost(args)end function clear(self)if
self.showLVA then self.showLVA:dispose()end super.clear(self)end function initPanel(self)self:setBlackBg()self.panel=g.baseJsonUI:new(
"UI_Shop_common_shortcutBuy_show")self:addWidget(self.panel)self:initComp()end function initComp(self)self.panel_no=self.panel:getUIByName(
"Panel_no")self.panel_no:setVisible(false)local showLV=self.panel:getUIByName("ListView_show")self.showLV=showLV showLV:setDirection(
1)showLV:setTouchEnabled(true)showLV:setBounceEnabled(true)self.showLVA=ListViewWithBaseCellAdapter:new()self.showLVA:regUI(
showLV,ShopQuickResultCell,120,5,6,90,5)self.listView_price=self.panel:getUIByName("ListView_price")self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.bt_confirm=self.panel:getUIByName(
"Button_confirm")self.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end function createTabEvent(self)local
tab={}tab["Button_confirm"]=function()self:close()end return tab end function createTabSound(self)local tab={}tab[
"Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function showCost(self,data)local resMap={}local
itemMap=data["costItem"]for _,res in ipairs(data["costRes"])do for type,num in pairs(res)do resMap[type]=(resMap[type]or
0)+num end end for id,num in pairs(resMap)do local cell=ShopCommonQuickResultCostCell:new()local path=g.priceIconFactory:getPriceIconPath(
id)cell:setData(num,path)self.listView_price:pushBackCustomItem(cell.panel)end for id,num in pairs(itemMap)do local cell
=ShopCommonQuickResultCostCell:new()local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(id)or""
cell:setData(num,path)self.listView_price:pushBackCustomItem(cell.panel)end end function showItems(self,data)if#data.reward
>0 then self.showLVA:resetData(data.reward)else self.showLV:setVisible(false)self.panel_no:setVisible(true)end
AudioEngine.playEffectByID(426)end function getName(self)return g.panelNameConst.shopCommonQuickResultPanel end end end,
true)_R("game/modules/shop/components/item/ShopCommonQuickItem",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,
"ctor",950)function setData(a,b,c,d,e)a.gid=e["gid"]a.dbShopItemId=b a.selecte_num=c a.sort_id=d a.shop_item=e end end)
_R("game/modules/shop/components/item/ShopItem",function()return function(...)module(...,seeall("lib.Class"),package.seeall)
TemplateItem=require("game.struct.item.TemplateItem")dbShopId=0 dbShopItemId=0 function ctor(self,...)self.dbShopItem=
nil self.dbShopId=0 self.dbShopItemId=0 self.is_multi=false super.ctor(self,...)end function initShopData(self,dbShopId,
item)self.ignoreRed=false if type(item)=="number"or type(item)=="string"then local n=tonumber(item)or 0 item={id=n,idx=n,
num=0}elseif type(item)~="table"then return false end self.dbShopId=dbShopId self.gid=item["idx"]or item["id"]self.dbShopItemId
=tonumber(item["id"]or item["idx"])or item["id"]self.buyNum=tonumber(item["num"])or 0 self.dbShopItem=g.shopManager and
g.shopManager:findDBShopItem(self.dbShopId,self.dbShopItemId)or nil if not self.dbShopItem then return false end self.rewardFormat
=self.dbShopItem.item_id_num[1]for index,item in ipairs(self.dbShopItem.item_price)do self["priceType"..index]=item[1]
self["price"..index]=item[2]self["goldTypeIconPath"..index]=g.priceIconFactory:getPriceIconPath(item[1])end if self.dbShopItem.need_item
and#self.dbShopItem.need_item>0 then self["priceType2"]=self.dbShopItem.need_item[1][1]self["price2"]=self.dbShopItem.need_item[
1][3]self["price2Id"]=self.dbShopItem.need_item[1][2]self["goldTypeIconPath2"]=require(
"game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(self["price2Id"])or""end self.basePrice=self.dbShopItem.item_price[
1][2]self:updateVipPrice()self.item_type=self.rewardFormat[1]if self.item_type==g.priceTypeConst.ITEM then self.itemData
=TemplateItem:new(self.rewardFormat[2],self.rewardFormat[3])if self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT
or self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
or self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then self.fragmentCount=self.itemData.dbItem.frag_count
elseif self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then if self.itemData.dbItem.composit_hero_id==
nil then self.fragmentCount=self.itemData.dbItem.frag_count or 80 else local hRow=g.databaseManager.heroReader:getRowById(
self.itemData.dbItem.composit_hero_id)self.fragmentCount=(hRow and hRow.frag_count)or self.itemData.dbItem.frag_count or
80 end end elseif self.item_type==g.priceTypeConst.HERO then self.itemData=g.databaseManager.heroReader:getRowById(self.rewardFormat[
2])self.itemData.num=self.rewardFormat[3]elseif self.item_type==g.priceTypeConst.FASHION then self.itemData=g.databaseManager.fashionReader:getRowById(
self.rewardFormat[2])self.itemData.num=self.rewardFormat[3]else print("其他资源")end end function getCostItemMap(self)local
itemMap={}if(self["price2"]and self["price2Id"])then itemMap[self["price2Id"]]=self["price2"]end return itemMap end
function hasIncreaseGold(self)if#self.dbShopItem.increase_array>0 then return true else return false end end function
hasTwoPrice(self)if#self.dbShopItem.item_price>1 then return true else return false end end function getCanBuyNum(self)
return-1 end function getCurrentBuyNum(self,tb,vip)for k,v in ipairs(tb)do if vip<=v[1]then return v[2]
end end end function updateVipPrice(self)if self:hasIncreaseGold()then self.price1=self:getCurrentIncreaseGold(self.dbShopItem.increase_array,
self.buyNum)+self.basePrice end end function getCurrentIncreaseGold(self,tb,buyNum)for k,v in ipairs(tb)do if buyNum<v[1]
then return v[2]end end return(tb and tb[#tb]and tb[#tb][2])or 0 end function updateStatus(self,buyNum)local resultMap=self:spendMoney(buyNum)self.buyNum=self.buyNum
+buyNum self:updateVipPrice()return resultMap end function getDiscount(self)return self:getCurrentDiscount(self.dbShopItem.sale_array,
self.buyNum)end function getCurrentDiscount(self,tb,buyNum)for k,v in ipairs(tb)do if buyNum<v[1]then return v[2]end end
end function getCostMoney(self,buyNum)local resultMap={}if self:hasIncreaseGold()then local totlePrice=0 for var=self.buyNum,
self.buyNum+buyNum-1 do totlePrice=totlePrice+self:getCurrentIncreaseGold(self.dbShopItem.increase_array,var)+self.basePrice
end resultMap[self.priceType1]=totlePrice else for key,var in ipairs(self.dbShopItem.item_price)do resultMap[var[1]]=(
resultMap[var[1]]or 0)+buyNum*var[2]end end return resultMap end function spendMoney(self,buyNum)local resultMap={}if
self:hasIncreaseGold()then local totlePrice=0 for var=self.buyNum,self.buyNum+buyNum-1 do totlePrice=totlePrice+self:getCurrentIncreaseGold(
self.dbShopItem.increase_array,var)+self.basePrice end g.spendManager:spendByInfo(self.priceType1,totlePrice)resultMap[
self.priceType1]=totlePrice else for key,var in ipairs(self.dbShopItem.item_price)do g.spendManager:spendByInfo(var[1],
buyNum*var[2])resultMap[var[1]]=(resultMap[var[1]]or 0)+buyNum*var[2]end end return resultMap end function checkMoney(
self,num)if self["priceType2"]and self["priceType2"]==g.priceTypeConst.ITEM then local itemNum=0 if g.itemFactory:getItemTypeByTid(
self["price2Id"])==g.itemConsts.ITEM_TYPE_ARM then itemNum=g.mainData.bagData:getArmNumByTempId(self["price2Id"])elseif
g.itemFactory:getItemTypeByTid(self["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then itemNum=g.mainData.bagData:getGodAnimalNumByTempId(
self["price2Id"])else itemNum=g.mainData.bagData:getNumByTempId(self["price2Id"])end if itemNum<num*self["price2"]then g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=self["price2Id"]})return false end elseif self["priceType2"]and self[
"priceType2"]==g.priceTypeConst.HERO then local heroNum=g.mainData.herosData:getProgressHeroNum(self["price2Id"])if
heroNum<num*self["price2"]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=self["price2Id"]})
return false end end if self:hasIncreaseGold()then local totlePrice=0 for var=self.buyNum,self.buyNum+num-1 do
totlePrice=totlePrice+self:getCurrentIncreaseGold(self.dbShopItem.increase_array,var)+self.basePrice end if not g.spendManager:checkIsEnoughByInfo(
self.priceType1,totlePrice,true)then return false end else for key,var in ipairs(self.dbShopItem.item_price)do if not g.spendManager:checkIsEnoughByInfo(
var[1],num*var[2],true)then return false end end end return true end function isActivate(self)local isActivate _,
isActivate=self:getRewardByTb(self.dbShopItem.ware_limit)return isActivate end function isNeed(self)local type=self.item_type
if type==g.priceTypeConst.ITEM then local tid=self.rewardFormat[2]if g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_HERO_LEGEND
then return g.mainData.heroLegendBookData:isDireNeedHeroLegend(tid)elseif g.itemFactory:getItemTypeByTid(tid)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT
then local id=g.itemFactory:getRecord(tid).composit_id return g.mainData.heroLegendBookData:isDireNeedHeroLegend(id)end
end return false end function IsCanBuy(self)if self:getCanBuyNum()==-1 or self:getCanBuyNum()>0 then return true else
return false end end function isCanReward(self)local _,canReward=self:getRewardByTb(self.dbShopItem.ware_limit)return
canReward end function getRewardByTb(self,tb)if tb==nil or#tb==0 then return lang("shop_item_reward_tip8"),true end
local type=tb[1][1]local value=tb[1][2]local value2=tb[1][3]if type==g.shopConst.SHOP_REWARD_PLAYER_LEVEL then return
lang("shop_item_reward_tip1"),value<=g.mainData.userdata.level elseif type==g.shopConst.SHOP_REWARD_ARENA_RANKING then
return lang("shop_item_reward_tip2"),g.mainData.arenaData:getBestPosition()<=value elseif type==g.shopConst.SHOP_REWARD_LEGION_LEVEL
then return lang("shop_item_reward_tip3"),value<=g.mainData.legionData:getGuildLevel()elseif type==g.shopConst.SHOP_REWARD_ITEM_USE_NUM
then return lang("shop_item_reward_tip4"),value<=g.mainData.rebelData:getItemUsedNum()elseif type==g.shopConst.SHOP_REWARD_REBEL_SINGLE_DAMAGE
then return lang("shop_item_reward_tip5"),value<=(g.mainData.rebelData.max_damage or 0),true elseif type==g.shopConst.SHOP_REWARD_TOWER_LEVEL
then return lang("shop_item_reward_tip6"),value<=(g.mainData.dotaData.normal_max_layer or 0)elseif type==g.shopConst.SHOP_REWARD_VIP_LEVEL
then return lang("shop_item_reward_tip7"),value<=g.mainData.userdata.vip elseif type==g.shopConst.SHOP_REWARD_GOD_ATTACK_NUM
then return lang("translate_898"),value<=(g.mainData.godArmCopyData:getTotalAttackCount()or 0)elseif type==g.shopConst.SHOP_REWARD_GOD_DRAW_NUM
then return lang("translate_899"),value<=(g.mainData.godArmRaffleData:getRealRaffleNumById()or 0)elseif type==g.shopConst.SHOP_REWARD_GOD_ATTACK_LAYER
then return lang("translate_900"),value<=(g.mainData.godArmCopyData:getMaxLayer()or 0)elseif type==g.shopConst.SHOP_UNIFYWORLD_MYCOUNTRYRANK
then local rank=(g.mainData.unifyWorldData:getUnifyWorldMyCountryRank()or 0)return lang("translate_3005"),(value>=rank
and rank~=0)and g.mainData.unifyWorldData:checkShopIsOpen()elseif type==g.shopConst.SHOP_UNIFYWORLD_MYSCORERANK then
local rank=(g.mainData.unifyWorldData:getUnifyWorldMyScoreRank()or 0)return lang("translate_3006"),(value>=rank and rank
~=0)and g.mainData.unifyWorldData:checkShopIsOpen()elseif type==g.shopConst.SHOP_UNIFYWORLD_MYSCORE then return lang(
"translate_3007"),(value<=(g.mainData.unifyWorldData:getUnifyWorldMyScore()or 0))and g.mainData.unifyWorldData:checkShopIsOpen()
elseif type==g.shopConst.SHOP_UNIFYWORLD_MYSCORE_AND_MYSCORERANK then local rank=(g.mainData.unifyWorldData:getUnifyWorldMyScoreRank()
or 0)return lang("translate_3050"),((value>=rank and rank~=0)and value2<=(g.mainData.unifyWorldData:getUnifyWorldMyScore()
or 0))and g.mainData.unifyWorldData:checkShopIsOpen()elseif type==g.shopConst.SHOP_UNIFYWORLD_SHOP_OPEN then return" ",g.mainData.unifyWorldData:checkShopIsOpen()
elseif type==g.shopConst.SHOP_FIRSTRIDE_CAMPRANK then local info=g.mainData.firstRideData:getInfo()local rank=info.my_camp_rank
or 0 return lang("translate_3005"),(value>=rank and rank~=0)and g.mainData.shopFirstRideData:checkShopIsOpen()elseif
type==g.shopConst.SHOP_FIRSTRIDE_SELFRANK then local info=g.mainData.firstRideData:getInfo()local rank=(info.my_final_all_rank
or 0)return lang("translate_3006"),(value>=rank and rank~=0)and g.mainData.shopFirstRideData:checkShopIsOpen()elseif
type==g.shopConst.SHOP_FIRSTRIDE_SELFSCORE then local info=g.mainData.firstRideData:getInfo()return lang(
"translate_3007"),(value<=(info.my_final_score or 0))and g.mainData.shopFirstRideData:checkShopIsOpen()elseif type==g.shopConst.SHOP_FIRSTRIDE_SELFRANK_SELFSCORE
then local info=g.mainData.firstRideData:getInfo()local rank=(info.my_final_all_rank or 0)return lang("translate_3050"),((
value>=rank and rank~=0)and value2<=(info.my_final_score or 0))and g.mainData.shopFirstRideData:checkShopIsOpen()elseif
type==g.shopConst.SHOP_FIRSTRIDE_TIME then return" ",g.mainData.shopFirstRideData:checkShopIsOpen()else return lang(
"shop_item_reward_tip8"),true end end function checkMoneyEnoughtToBuy(self,buyNum)local num=buyNum or 1 if self[
"priceType2"]and self["priceType2"]==g.priceTypeConst.ITEM then local itemNum=0 if g.itemFactory:getItemTypeByTid(self[
"price2Id"])==g.itemConsts.ITEM_TYPE_ARM then itemNum=g.mainData.bagData:getArmNumByTempId(self["price2Id"])elseif g.itemFactory:getItemTypeByTid(
self["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then itemNum=g.mainData.bagData:getGodAnimalNumByTempId(self[
"price2Id"])else itemNum=g.mainData.bagData:getNumByTempId(self["price2Id"])end if itemNum<num*self["price2"]then return
false end elseif self["priceType2"]and self["priceType2"]==g.priceTypeConst.HERO then local heroNum=g.mainData.herosData:getProgressHeroNum(
self["price2Id"])if heroNum<num*self["price2"]then return false end end if self:hasIncreaseGold()then local totlePrice=0
for var=self.buyNum,self.buyNum+num-1 do totlePrice=totlePrice+self:getCurrentIncreaseGold(self.dbShopItem.increase_array,
var)+self.basePrice end if not g.spendManager:checkIsEnoughByInfo(self.priceType1,totlePrice,false)then return false end
else for key,var in ipairs(self.dbShopItem.item_price)do if not g.spendManager:checkIsEnoughByInfo(var[1],num*var[2],
false)then return false end end end return true end end end,true)_R(
"game/modules/shop/components/quick/ShopQuickChooseCell",function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon=
_RS"itemIcon.BaseItemIcon"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"TipIconPathMap={[g.iconTipTypeConst.IconType_1]="",[g.iconTipTypeConst.IconType_2]
="gameImage/icon/shop/shop_tips2.png",[g.iconTipTypeConst.IconType_3]="gameImage/icon/shop/shop_tips3.png",[g.iconTipTypeConst.IconType_4]
="gameImage/icon/shop/shop_tips4.png",[g.iconTipTypeConst.IconType_5]="gameImage/icon/shop/shop_tips5.png",[g.iconTipTypeConst.IconType_6]
="gameImage/icon/shop/shop_tips6.png",[g.iconTipTypeConst.IconType_7]="gameImage/icon/shop/shop_tips7.png",[g.iconTipTypeConst.IconType_8]
="gameImage/icon/shop/shop_tips8.png"}_B(_M,"ctor",1015,"initLayout",7827,"setProxy",583,"selected",6588,"setData",5436,
"initTip",8164,"initSelected",6660,"addHeroIcon",5816,"addItemIcon",6164)function setCellInfo(a,b)a.lb_name:setText(b.name)
local c=g.mainData.bagData:getNumByTempId(b.id)if a._type==1 then a:addHeroIcon(b)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b.init_quality)))c=g.mainData.herosData:getHtidNum(b.id)a.lb_own:setText(c)elseif a._type==2 then a:addItemIcon(b)a.lb_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))if g.itemFactory:getItemTypeByTid(b.id)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then local d=g.databaseManager.heroReader:getRowById(b.composit_hero_id)local e=d.frag_count a.lb_own:setText(string.format(
"%s/%s",c,e))else a.lb_own:setText(c)end end end _B(_M,"setSelected",2,"cancelSelected",2,"clearData",778,"dispose",3026)
end)_R("game/modules/shop/components/quick/ShopQuickConfirmPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)function ctor(self,options,data)super.ctor(self,options)if type(data)~="table"then if
self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self.cost=data.cost self.coin_type=
data.coin_type self.consume=data.consume self.proxy=data.proxy self.isQuickBuyConfirm=true self:initPanel()self.chooseImg:setVisible(
false)end function initPanel(self)self:setBlackBg()self.panel=g.baseJsonUI:new("UI_Shop_BuyTips")self:addWidget(self.panel)
self:initComp()end function initComp(self)local textLab=self.panel:getUIByName("Label_tips1")self.chooseImg=self.panel:getUIByName(
"Image_choose")textLab:setText(lang("translate_1620"))self.bt_cancel=self.panel:getUIByName("Button_back")self.bt_cancel:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)self.bt_use=self.panel:getUIByName("Button_use")self.bt_use:enableTitleStroke(ccc3(0x5c,0x33,
0x20),1,true)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())end
function createTabEvent(self)local tab={}tab["Image_bg_choose"]=function()self:chooseHandler()end tab["Button_back"]=
function()self:close()end tab["Button_use"]=function()g.shopManager.isQuickBuyConfirm=self.isQuickBuyConfirm local proxy
=self.proxy local coin_type=self.coin_type local cost=self.cost local consume=self.consume self:close()g.moduleManager.open(
g.panelNameConst.shopQuickResultPanel)proxy:quickBuy(coin_type,cost,consume)end return tab end function createTabSound(
self)local tab={}tab["Image_bg_choose"]=65 tab["Button_back"]=2 tab["Button_use"]=2 return tab end function
chooseHandler(self)if self.isQuickBuyConfirm then self.isQuickBuyConfirm=false self.chooseImg:setVisible(true)else self.isQuickBuyConfirm
=true self.chooseImg:setVisible(false)end end function getName(self)return g.panelNameConst.shopQuickConfirmPanel end
function clear(self)super.clear(self)end end end,true)_R("game/modules/shop/components/quick/ShopQuickPanel",function(
...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TabButtonList=_RU
"TabButtonList"PageNavigator=_RU"PageNavigatorUI"ShopQuickChooseCell=_RM"shop.components.quick.ShopQuickChooseCell"
BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ctor",4727,"_init",3159,"_initlayout",8339,"setButtonNames",8245,
"checkBagIsFull",7708,"_initListView",4843,"_initNavigator",6854,"cellCreater",5083,"_setTagButtons",7443,
"onBtnCallback",2017,"createTabEvent",6836,"createTabSound",5703,"add500",3656,"reduce500",6419,"selected",7462,
"quickBuy",8215,"dispose",3182,"getName",470)end)_R("game/modules/shop/components/quick/ShopQuickResultCell",function(
...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a:setSize(CCSize(100,120))end function setData(a,b,
c)super.setData(a,b,c)a:createIcon(b,true)end function createIcon(a,b,c)if a._icon==nil then local d=c or false a._icon=
g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)a:addChild(a._icon)
a._icon:setPosition(ccp(0,5))else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b,c)end end _B(_M,
"dispose",3070)end)_R("game/modules/shop/components/quick/ShopQuickResultPanel",function()return function(...)module(...,
seeall("ui.BasePanel"),package.seeall)ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")
ShopQuickResultCell=require("game.modules.shop.components.quick.ShopQuickResultCell")TemplateItem=require(
"game.struct.item.TemplateItem")EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")function ctor(self,
options,data)super.ctor(self,options)self.spineSprite={}self:loadRes()self:initPanel()self:startArm()self:regNote()end
function initPanel(self)self:setBlackBg()self.panel=g.baseJsonUI:new("UI_Shop_shortcutBuy_show")self:addWidget(self.panel)
self:initComp()self:startArm()end function regNote(self)regNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,self.onQuickBuyOk,
self)end function removeNote(self)removeNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,self)end function initComp(self)
self.buyPnl=self.panel:getUIByName("Panel_buy")self.aniPnl=self.panel:getUIByName("Panel_animation")self.armPnl=self.panel:getUIByName(
"Panel_location")self.noPnl=self.panel:getUIByName("Panel_no")self.refreshLab=self.panel:getUIByName("Label_refurbish")
local resTb={}for i=1,3 do local tResTb={}tResTb.icon=self.panel:getUIByName("Image_use_icon"..i)tResTb.numLab=self.panel:getUIByName(
"Label_use"..i)resTb[i]=tResTb end self.resTb=resTb local showLV=self.panel:getUIByName("ListView_show")self.showLV=
showLV showLV:setDirection(1)showLV:setTouchEnabled(true)showLV:setBounceEnabled(true)self.showLVA=
ListViewWithBaseCellAdapter:new()self.showLVA:regUI(showLV,self.ShopQuickResultCell,120,5,6,90,5)self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.bt_confirm=self.panel:getUIByName(
"Button_confirm")self.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end function startArm(self)self.buyPnl:setVisible(
false)self.aniPnl:setVisible(true)self.bgArm=g.uiEffectUtil:playArmature("kuaijiegoumaibgTX",nil,ccp(0,60),0,self.armPnl)
local temp=EffectSpineSprite:new("haiwai_xiaoji","haiwai_xiaoji")temp:setPosition(ccp(0,-60))self.bgArm:addChild(temp)
temp:playAnimation("STAND",true)self.spineSprite[1]=temp self.icon=ImageView:create()self.icon:setAnchorPoint(CCPoint(
0.5,0.5))self.icon:loadTexture(g.resPathConst.PublicSource.."word/public_word_zhengzaishuaxin.png")self.icon:setPosition(
ccp(0,-180))self.bgArm:addChild(self.icon)end function onQuickBuyOk(self,note)local data=note.data self.buyPnl:setVisible(
true)self.aniPnl:setVisible(false)self.refreshLab:setText(data.refreshNum)for i=1,3 do local tCost=data.costTb[i]if
tCost then if tCost[1]==g.priceTypeConst.ITEM then local itemInfo=TemplateItem:new(tCost[2])local path=require(
"game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(itemInfo.templateId,itemInfo.small_pic)if type(path)=="string"
and path~=""then self.resTb[i].icon:loadTexture(path)end else self.resTb[i].icon:loadTexture(g.priceIconFactory:getPriceIconPath(
tCost[1],6))end self.resTb[i].numLab:setText(tCost[3])else self.resTb[i].numLab:setVisible(false)end end if next(data.reward)
then self.showLVA:resetData(data.reward)self.noPnl:setVisible(false)else self.showLV:setVisible(false)end if data.refreshNum
==0 then g.alertSuspend:showAlert(lang("translate_1621"))else if not next(data.reward)then g.alertSuspend:showAlert(lang(
"translate_1622"))end end AudioEngine.playEffectByID(426)end function createTabEvent(self)local tab={}tab[
"Button_confirm"]=function()self:close()end return tab end function createTabSound(self)local tab={}tab["Button_confirm"]
=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function loadRes(self)g.assetManager:loadRes(
"common/kuaijiegoumaibgTX")end function removeRes(self)g.assetManager:removeRes("common/kuaijiegoumaibgTX")end function
getName(self)return g.panelNameConst.shopQuickResultPanel end function clear(self)self:removeNote()self:removeRes()for k,
v in ipairs(self.spineSprite)do v:dispose()end if self.showLVA then self.showLVA:dispose()end super.clear(self)end end
end,true)_R("game/modules/shop/components/refreshTip/ShopRefreshTip",function(...)module(...,_SU"BasePanel",_PS)_B(_M,
"ctor",3634,"initlayout",7969,"getTip",6517,"selected",4170,"createTabEvent",5223,"createTabSound",4393,
"setRefreshTipStatus",1268,"dispose",1764,"getName",471)end)_R("game/modules/shop/components/rewardTip/ShopRewardTip",
function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",3632,"initlayout",7638,"showTip",7901,"createTipText",7968,
"_initPic",4155,"clearPic",3199,"addIcon",6464,"selected",4170,"createTabEvent",2654,"createTabSound",1985,"close",2914,
"dispose",5267,"getName",472)function getGuideName(a)return"ShopRewardTip"end _B(_M,"unregGuide",635,"nextGuide",833,
"regGuide",634,"guideProcess",556,"_guideLogic",7915,"guideClear",4688)end)_R("game/modules/shop/components/shopAutoSell/ShopAutoSellProxy",function(...)module(...,seeall("core.BaseProxy"),package.seeall)sellGoodsTb=nil sellGoodsTmpMap=nil sellGetAllMoney=nil _ins=nil function ins(self)_ins=_ins or self:new()return _ins end function ctor(self)super.ctor(self)self.sellGoodsTb={}self.sellGoodsTmpMap={}self.sellGetAllMoney=0 end function sellGoodsmethodName(self)return g.netConst.CS_BAG_SELL_ITEM end function parseDataToTmp(self,data)for key,var in ipairs(data or{})do if self.sellGoodsTmpMap[var.templateId]==nil then self.sellGoodsTmpMap[var.templateId]=var.num else self.sellGoodsTmpMap[var.templateId]=self.sellGoodsTmpMap[var.templateId]+var.num end self.sellGetAllMoney=self.sellGetAllMoney+var.dbItem.count*var.num end end function getSendCmdTb(self)local cmd_tb={}for key,value in ipairs(self.sellGoodsTb)do local args={}args[0]=value.gid args[1]=value.id args[2]=value.num table.insert(cmd_tb,args)end return cmd_tb end function sellGoods(self,cmd_args)g.network:sendMsg(self:sellGoodsmethodName(),function(ret,args)self:onSellGoods(ret,args)end,{cmd_args})end function onSellGoods(self,ret)Logger.showTrace("onSellGoods",ret)if ret=="ok"then sendNotification(g.shopConst.NOTE_SHOP_SELL,self.sellGetAllMoney)end end function getTmpItemNum(self)local ItemNum=0 for tmpid,num in pairs(self.sellGoodsTmpMap)do ItemNum=ItemNum+1 end return ItemNum end function resetData(self)self.sellGoodsTb={}self.sellGoodsTmpMap={}self.sellGetAllMoney=0 end end)_R(
"game/modules/shop/components/shopAutoSell/ShopAutoSellPanel",function(...)module(...,_SU"BasePanel",_PS)AutoSellIcon=
_RS"itemIcon.AutoSellIcon"TemplateItem=_RS"item.TemplateItem"ShopAutoSellProxy=_RM
"shop.components.shopAutoSell.ShopAutoSellProxy"function ctor(a,b,...)super.ctor(a,b,...)a.proxy=ShopAutoSellProxy:ins()
local c={...}if type(c[1])~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy.sellGoodsTb
=c[1]a.proxy:parseDataToTmp(a.proxy.sellGoodsTb)a:initLayout()end function initLayout(a)a._cocosPanel=g.baseJsonUI:new(
"UI_Shop_Auto_Sell")a._cocosPanel:setAnchorPoint(ccp(0,1))a._cocosPanel:setPositionY(a._cocosPanel:getPositionY()+a._cocosPanel:getSize().height)
a._showPanel=a._cocosPanel:getUIByName("Panel_show")a._showPanel:setAnchorPoint(ccp(0,1))a._showPanel:setPositionY(a._showPanel:getPositionY()
+a._showPanel:getSize().height)a._bg=a._cocosPanel:getUIByName("Image_bg")a._bg:setAnchorPoint(ccp(0,1))a._bg:setPosition(
ccp(a._bg:getPositionX()-a._bg:getSize().width/2,a._bg:getPositionY()+a._bg:getSize().height/2))a._lblNote=a._cocosPanel:getUIByName(
"Label_note")a._lblMoney=a._cocosPanel:getUIByName("Label_money")a._close_bt=a._cocosPanel:getUIByName("Button_close")a._ok_bt
=a._cocosPanel:getUIByName("Button_ok")a:addWidget(a._cocosPanel)a:setOutSideClose(true)a._cocosPanel:setPosition(ccp(
400,500))a:setSellData()a._cocosPanel:addEvent(a:createTabEvent())end function setSellData(a)a:setShowPanel()a._lblMoney:setText(
a.proxy.sellGetAllMoney)end function createTabEvent(a)local b={}b["Button_close"]=function(...)a:close()end b[
"Button_ok"]=function(...)a:_sell()end return b end function _sell(a)a.proxy:sellGoods(a.proxy:getSendCmdTb())end
function setShowPanel(a)local b=a.proxy:getTmpItemNum()local c=175 local d=75 local e=0 local f=2 local h=math.ceil(b/f)
print(b,h)a._showPanel:setSize(CCSizeMake((c+e)*f,(d+e)*h))local i=a._showPanel:getSize().height a._cocosPanel:setSize(
CCSizeMake(a._cocosPanel:getSize().width,a._cocosPanel:getSize().height+i))a._bg:setSize(CCSizeMake(a._bg:getSize().width,
a._bg:getSize().height+i))a._showPanel:setPositionY(a._showPanel:getPositionY()+i)a._bg:setPositionY(a._bg:getPositionY()
+i)a._close_bt:setPositionY(a._close_bt:getPositionY()+i)a._lblNote:setPositionY(a._lblNote:getPositionY()+i)local j=1
for k,l in pairs(a.proxy.sellGoodsTmpMap)do local m=TemplateItem:new()m:initData(k,l)local n=AutoSellIcon:new()n:setItemInfo(
m,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)local o=j%f local p=math.ceil(j/f)n:setPosition(ccp((c+e)*(1-o),a._showPanel:getSize().height
-(d+e)*p))a._showPanel:addChild(n)j=j+1 end end function dispose(a)super.dispose(a)a._cocosPanel=nil a.proxy:resetData()
a.proxy=nil end function getName(a)return g.panelNameConst.shopAutoSellPanel end end)_R(
"game/modules/shop/components/shopBuy/ShopBuyPanel",function(...)module(...,_SM"shop.BaseShopBuyPanel",_PS)PageNavigator
=_RU"PageNavigatorUI"_B(_M,"ctor",1532,"initLayout",8357)function setBuyInfo(a,b)if type(b)~="table"then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end a._data=b a.icon=g.priceIconFactory:createIconByTable(b.dbShopItem.item_id_num[
1],g.priceTypeConst.TYPE_5,true)a.image_icon:addChild(a.icon)if b.item_type==g.priceTypeConst.ITEM then a.label_name:setText(
b.itemData.dbItem.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.dbItem.quality)))
a.label_ownNum:setText(g.mainData.bagData:getNumByTempId(b.itemData.templateId))elseif b.item_type==g.priceTypeConst.HERO
then a.label_name:setText(b.itemData.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.init_quality)))
a.label_ownNum:setText(g.mainData.herosData:getHtidNum(b.itemData.id))elseif b.item_type==g.priceTypeConst.FASHION then
a.label_name:setText(b.itemData.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.quality)))
local c=0 if g.mainData.userdata.dress_info[b.itemData.id]then c=1 end a.label_ownNum:setText(c)else a.label_name:setText(
g.priceIconFactory:getPriceNameByTypeAndID(b.item_type,0))local d,e=g.spendManager:checkIsEnoughByInfo(b.item_type,0,
false)a.label_ownNum:setText(e)end if b:getCanBuyNum()==-1 then a.label_today:setVisible(false)else a.label_today:setVisible(
true)local f=" "if b.dbShopItem.ware_type==0 then f=""else local h=g.shopManager:findDBShopConfigById(b.dbShopId)if h~=
nil then if h["refresh_day"]==1 then f=lang("shop_item_ui_status_tip3")elseif h["refresh_day"]==2 then f=lang(
"translate_3051")else f=lang("shop_item_ui_status_tip2")end end end a.label_today:setText(string.format(lang(
"shop_item_ui_status_tip1"),f,b:getCanBuyNum()))end if not a._added1kBtns and a.panel then a._added1kBtns=true g.util:performWithDelay(a.panel,function()if not a.panel or tolua.isnull(a.panel)then return end local r10=a.panel:getUIByName("Button_reduce10")local a10=a.panel:getUIByName("Button_add10")local tex="jsonUI/publicSource/button/public_button_anniu5.png"if r10 then local rx,ry=r10:getPosition()local r1k=Button:create()r1k:loadTextures(tex,tex,tex)r1k:setScale(0.75)r1k:setName("Button_reduce1000")r1k:setPosition(ccp(rx,ry-56))r1k:setTitleText("-1000")r1k:setTitleFontSize(24)r1k:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)r1k:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._pageNavigator and a._data then a._pageNavigator:setCurrentPage(math.max(1,(a._pageNavigator:getCurrentPage()or 1)-1000))a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())end end)r10:getParent():addChild(r1k,10)end if a10 then local ax,ay=a10:getPosition()local a1k=Button:create()a1k:loadTextures(tex,tex,tex)a1k:setScale(0.75)a1k:setName("Button_add1000")a1k:setPosition(ccp(ax,ay-56))a1k:setTitleText("+1000")a1k:setTitleFontSize(24)a1k:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)a1k:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._pageNavigator and a._data then local mx=a:getBuyTimes(a._data)a._pageNavigator:setCurrentPage(math.min(mx,(a._pageNavigator:getCurrentPage()or 1)+1000))a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())end end)a10:getParent():addChild(a1k,10)end end,0)end a._pageNavigator:regPageInfo(a:getBuyTimes(b),1)a._pageNavigator:setCurrentPage(
1)local i=function(c)a:setPriceStatus(b,c)end a._pageNavigator:addPageChangeCb(i)a:setPriceStatus(b,1)end function
setPriceStatus(a,b,c)a.label_num:setText(c)local d,e,f,g=a:getPriceStatus(b,c)a.label_costNum1:setText(d)a.img_smallIcon1:loadTexture(
b.goldTypeIconPath1)if e then a.label_costNum1:setColor(ccc3(0xfe,0x1a,0x0e))else a.label_costNum1:setColor(ccc3(0xff,
0xff,0xff))end if f then a.panel_price2:setVisible(true)a.label_costNum2:setText(f)a.img_smallIcon2:loadTexture(b.goldTypeIconPath2)
if g then a.label_costNum2:setColor(ccc3(0xfe,0x1a,0x0e))else a.label_costNum2:setColor(ccc3(0xff,0xff,0xff))end else a.panel_price2:setVisible(
false)a.label_costNum1:setPositionY(a._labelposY-20)a.img_smallIcon1:setPositionY(a._labelposY-40)a.label_cost:setPositionY(
a._labelposY-20)end if d<=0 then a.label_costNum1:setVisible(false)a.img_smallIcon1:setVisible(false)a.label_costNum2:setPositionY(
a._labelposY2+15)a.img_smallIcon2:setPositionY(a._labelposY2-2)end end _B(_M,"createTabEvent",6866,"createTabSound",6065)
function min(a)a._pageNavigator:setCurrentPage(1)a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())end function
max(a)a._pageNavigator:setCurrentPage(a:getBuyTimes(a._data))a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())
end function shopBuy(a)if a.nextGuide then a:nextGuide()end local b=a._pageNavigator:getCurrentPage()a:shopBuyByNum(a._data,
b)a:close()end _B(_M,"addTen",3876,"reduceTen",3878)function dispose(a)a.panel=nil a._pageNavigator=nil super.dispose(a)
end _B(_M,"getName",207)end)_R("game/modules/shop/components/shopBuyUse/BuyItemUsePanel",function()return function(...)
module(...,_SM"shop.BaseShopBuyPanel",_PS)GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"PageNavigator=require
"ui.PageNavigatorUI"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a.itemId=c.id a.proxy=GoldShopProxy:ins()a.proxy:checkDataAvialable(function(...)local b=false for
c,d in pairs(g.mainData.shopGoldData.shopItemsMap)do if d.itemData and d.itemData.templateId==a.itemId then a.currentItem
=d b=true break end end if not b then end a.proxy.currentItem=a.currentItem a:init()end)end function _addNoter(a)if not
hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then regNotification(g.noteConst.BAG_DATA_CHANGE,a._update,a)end
regNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a._refresh,a)end function _removeNoter(a)if hasNotification(g.noteConst.BAG_DATA_CHANGE,
a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end removeNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a)end _B(
_M,"init",1550)function initLayout(a)a.panel=g.baseJsonUI:new"UI_Shop_use"a.label_title=a.panel:getUIByName"Label_title"
a.label_name=a.panel:getUIByName"Label_name"a.label_ownNum=a.panel:getUIByName"Label_ownNum"a.label_num=a.panel:getUIByName
"Label_num"a.image_icon=a.panel:getUIByName"Image_icon"a.label_today=a.panel:getUIByName"Label_todayNum"a.label_cost_num
=a.panel:getUIByName"Label_costNum"a.img_gold=a.panel:getUIByName"Image_gold"a.bt_use=a.panel:getUIByName"Button_use"a.bt_use:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName"Button_reduce",a.panel:getUIByName"Button_add",nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)a:setPriceStatus(b)end a._pageNavigator:addPageChangeCb(b)a:setOutSideClose(true)a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function initPanelData(a)if a.icon
==nil then a.icon=g.priceIconFactory:createIconByTable(a.currentItem.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,
true)a.image_icon:addChild(a.icon)else a.icon:removeFromParentAndCleanup(true)a.icon=nil a:initPanelData()return end a:_updateHasNum()
a._pageNavigator:regPageInfo(a:getBuyTimes(a.currentItem)+a:hasItemNum(),1)a:setPriceStatus(1)a:setTodayBuyLabel()a.label_num:setText(
a._pageNavigator:getCurrentPage())end function setTodayBuyLabel(a)if a.currentItem:getCanBuyNum()==-1 then a.label_today:setVisible(
false)else a.label_today:setVisible(true)a.label_today:setText(string.format(lang"world_team_15",a.currentItem:getCanBuyNum()))
end end _B(_M,"hasItemNum",2008,"_updateHasNum",6101,"createTabEvent",6392,"createTabSound",5388,"min",2338)function max(
a)a._pageNavigator:setCurrentPage(a._pageNavigator._totalNum or 1)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
_B(_M,"addTen",3432,"reduceTen",3433)function setPriceStatus(a,b)a.label_num:setText(b)a.img_gold:loadTexture(a.currentItem.goldTypeIconPath1)
if a:hasItemNum()>=b then a.label_cost_num:setText(0)a.label_num:setColor(ccc3(0xff,0xff,0xff))else local c,d=a:getPriceStatus(
a.currentItem,b-a:hasItemNum())a.label_cost_num:setText(c)a.label_num:setColor(ccc3(0xfe,0x1a,0x0e))end end _B(_M,
"bath_use",6709,"dispose",3470,"getName",370)function reOpen(a,b)if type(b)=="table"and b.id then a.itemId=b.id end a._isBuy
=false a._hasUsed=false a._targetUseNum=nil for c,d in pairs(g.mainData.shopGoldData.shopItemsMap or{})do if d.itemData
and d.itemData.templateId==a.itemId then a.currentItem=d break end end if a.currentItem then a.proxy.currentItem=a.currentItem
a:initPanelData()end end do local function e(a)if a.currentItem then return end local b=g.mainData and g.mainData.shopGoldData
and g.mainData.shopGoldData.shopItemsMap if b then for c,d in pairs(b)do if d.itemData and d.itemData.templateId==a.itemId
then a.currentItem=d break end end end if not a.currentItem and a.itemId then local e=g.itemFactory:getRecord(a.itemId)a.currentItem
={item_type=g.priceTypeConst.ITEM,goldTypeIconPath1=g.priceIconFactory:getPriceIconPath(g.priceTypeConst.GOLD),itemData={
templateId=a.itemId,dbItem=e or{name="",quality=1}},dbShopItem={item_id_num={{g.priceTypeConst.ITEM,a.itemId,1}},
ware_limit={}},rewardFormat={g.priceTypeConst.ITEM,a.itemId,1},getCanBuyNum=function()return 0 end,getRewardByTb=
function()return"",true end,checkMoney=function()return false end}end if a.proxy then a.proxy.currentItem=a.currentItem
end end local h=initPanelData function initPanelData(a)e(a)if not a.currentItem then return end return h(a)end function
use(a)e(a)if not a.currentItem then return end local b=tonumber(a._pageNavigator:getCurrentPage())or 1 if b<1 then b=1
end local c=tonumber(a:hasItemNum())or 0 if c>=b then a._isBuy=false a._hasUsed=true a:bath_use(b)else local d=b-c local
f,h=a.currentItem:getRewardByTb(a.currentItem.dbShopItem.ware_limit)if h==false then g.alertSuspend:showAlert(string.format(
f..lang"shop_buy_tip2",a.currentItem.dbShopItem.ware_limit[1][2],a.currentItem.dbShopItem.ware_limit[1][3]))return end
if not a.currentItem:checkMoney(d)then return end if a.currentItem:getCanBuyNum()~=-1 and a.currentItem:getCanBuyNum()<=
0 then g.alertSuspend:showAlert(lang"shop_buy_tip1")return end local i=a.currentItem.rewardFormat if i and g.mainData.bagData:bagIsFullByBagReward{{
i[1],i[2],(i[3]or 1)*d}}then return end a._isBuy=true a._hasUsed=false a._targetUseNum=b a:shopBuyByNum(a.currentItem,d)
end end function _update(a)a:_updateHasNum()if a._isBuy==true and not a._hasUsed then local b=a._targetUseNum or a._pageNavigator:getCurrentPage()
if a:hasItemNum()>=b then a._hasUsed=true a._isBuy=false a:bath_use(b)end end end function _refresh(a,b)local c=b and b.data
and b.data.ret if c=="auto"or c=="check"then a._isBuy=false a._hasUsed=false g.alertSuspend:showAlert(lang
"shop_base_view_goods_timeout")a:close()return end AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)a:_updateHasNum()
if a._isBuy and not a._hasUsed then local d=a._targetUseNum or a._pageNavigator:getCurrentPage()if a:hasItemNum()>=d
then a._hasUsed=true a._isBuy=false a:bath_use(d)end end end end end end,true)_R(
"game/modules/shop/components/shopCell/ShopItemUI",function(...)module(...,_SU"BaseListViewCell",_PS)ShopItemIcon=_RS
"itemIcon.ShopItemIcon"_B(_M,"createInstance",239,"ctor",8218,"createTabEvent",4186,"createTabSound",3339,"_addNoter",
3451,"_removeNoter",5037,"_updateCell",8135,"_updateHeroCell",4055,"_updateHasNum",8269)function selected(a)if a._goVip
then local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local c={cancelCb=nil,sureCb=b,tip1=nil,tip2=
lang("shop_item_ui_buy_tip"),cancelBtnText=lang("shop_item_ui_bt_tip1"),sureBtnText=lang("shop_item_ui_bt_tip2")}g.moduleManager.open(
g.panelNameConst.vipNotEnoughPanel,c)else if not a._data:checkMoney(1)then return end if g.mainData.bagData:bagIsFullByBagReward({
a._data.rewardFormat})then return end a:_nextGuideStep()a.callBack(a._data)end end _B(_M,"setCallBack",573,"setData",
3419,"clearData",779,"createArmature",5072,"addArmature",7434,"removeArmature",2235,"addIcon",6149,"getTip",7998,
"checkShopType",6746)function checkOnFormation(a)local b=a._data.item_type local c if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then c=g.databaseManager.heroFragmentInfoReader:getRowById(
d).composit_hero_id elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET then c=d return g.mainData.heroFormationData:isHaveItem(
c)elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then c=g.databaseManager.petFragmentInfoReader:getRowById(
d).composit_id return g.mainData.heroFormationData:isHaveItem(c)elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL
then c=d local e=g.mainData.heroFormationData:getGodAnimalData()if e and next(e)then for f,h in pairs(e)do if h["dbItem"][
"id"]==c then return true end end end return false elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then c=g.databaseManager.godAnimalFragmentInfoReader:getRowById(d).composit_id local i=g.mainData.heroFormationData:getGodAnimalData()
if i and next(i)then for j,k in pairs(i)do if k["dbItem"]["id"]==c then return true end end end return false elseif g.itemFactory:getItemTypeByTid(
d)==g.itemConsts.ITEM_TYPE_BROCHURE then c=d return g.mainData.heroFormationData:isHaveBrochure(c)elseif g.itemFactory:getItemTypeByTid(
d)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then c=g.databaseManager.brochureFragmentInfoReader:getRowById(d).composit_id
return g.mainData.heroFormationData:isHaveBrochure(c)else return false end elseif b==g.priceTypeConst.HERO then c=a._data.rewardFormat[
2]end return g.mainData.heroFormationData:isHaveHero(c)end function checkJiBan(a)local b=a._data.item_type local c if b
==g.priceTypeConst.ITEM then local d=a._data.rewardFormat[2]if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then c=g.databaseManager.heroFragmentInfoReader:getRowById(d).composit_hero_id return g.mainData.heroFormationData:isUnionNeedHero(
c)elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then c=g.databaseManager.treasureFragmentInfoReader:getRowById(
d).composit_id return g.mainData.heroFormationData:isUnionNeedArm(c)elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASURE
then return g.mainData.heroFormationData:isUnionNeedArm(c)else return false end elseif b==g.priceTypeConst.HERO then c=a._data.rewardFormat[
2]return g.mainData.heroFormationData:isUnionNeedHero(c)end end function checkNeed(a)local b=a._data.item_type if b==g.priceTypeConst.ITEM
then local c=a._data.rewardFormat[2]if g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND then return
g.mainData.heroLegendBookData:isDireNeedHeroLegend(c)elseif g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT
then local d=g.itemFactory:getRecord(c).composit_id return g.mainData.heroLegendBookData:isDireNeedHeroLegend(d)end end
return false end function checkProtected(a)local b=a._data.item_type if b==g.priceTypeConst.ITEM then local c=a._data.rewardFormat[
2]if g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then return g.mainData.heroFormationData:checkHasProtectionUnion(
c)elseif g.itemFactory:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then local d=g.databaseManager.godAnimalFragmentInfoReader:getRowById(
c).composit_id return g.mainData.heroFormationData:checkHasProtectionUnion(d)end end return false end function
checkAwake(a)local b=a._data.item_type local c if b==g.priceTypeConst.ITEM then local d=a._data.rewardFormat[2]if g.itemFactory:getItemTypeByTid(
d)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then c=g.databaseManager.awakeFragmentInfoReader:getRowById(d).composit_id
elseif g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_AWAKE then c=d end return g.mainData.heroFormationData:isNeedAwake(
c)end return false end _B(_M,"getDiscountNum",3868,"setCellInfo",8114)function setBuyTimesStatus(a)a.lb_note:setVisible(
false)a.lb_times:setVisible(true)a.panel_noMore:setVisible(false)a._goVip=false if a._data:getCanBuyNum()==-1 then a.lb_times:setVisible(
false)else local b if a._data.dbShopItem.ware_type==0 then b=""else local c=g.shopManager:findDBShopConfigById(a._data.dbShopId)
if c["refresh_day"]==1 then b=lang("shop_item_ui_status_tip3")elseif c["refresh_day"]==2 then b=lang("translate_3051")
else b=lang("shop_item_ui_status_tip2")end end a.lb_times:setText(string.format(lang("shop_item_ui_status_tip1"),b,a._data:getCanBuyNum()))
if a._data:getCanBuyNum()==0 then if a._data.dbShopItem.vip_buy_increase and#a._data.dbShopItem.vip_buy_increase>0 then
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then a.panel_noMore:setVisible(true)else a.panel_noMore:setVisible(
false)a._goVip=true end else a.panel_noMore:setVisible(true)if a.icon then a.icon:setTipsVisible(false)end end end end
end _B(_M,"setBuyLimitStatus",7534,"checkBuy",7363,"dispose",1655,"_nextGuideStep",2426,"regNextGuideCb",561,
"getGuideBtn",2573)end)_R("game/modules/shop/crossBattleShop/CrossBattleShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)CrossBattleShopProxy=_RM"shop.crossBattleShop.CrossBattleShopProxy"function
ctor(a,b,...)super.ctor(a,b,...)a.proxy=CrossBattleShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(
a.iteminfo)end _B(_M,"dispose",1024,"showFinished",229)function getName(a)return g.panelNameConst.crossBattleShopBuyPanel
end end)_R("game/modules/shop/crossBattleShop/CrossBattleShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)
CrossBattleShopView=_RM"shop.crossBattleShop.CrossBattleShopView"function ctor(a,b)super.ctor(a,b)a.panel=
CrossBattleShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()
end _B(_M,"showFinished",2,"dispose",2076)function getName(a)return g.panelNameConst.crossBattleShopPanel end end)_R(
"game/modules/shop/crossBattleShop/CrossBattleShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",
951)function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_CROSSBATTLE a.bindableData=g.mainData.shopCrossBattleData
a:readCommonQuickBuyData()end end)_R("game/modules/shop/crossBattleShop/CrossBattleShopView",function(...)module(...,_SM
"shop.BaseShopView",_PS)CrossBattleShopProxy=_RM"shop.crossBattleShop.CrossBattleShopProxy"function ctor(a,b)super.ctor(
a,b)a.proxy=CrossBattleShopProxy:ins()a:_initShopConfig()a:_initLayout()a:check()a.proxy:checkDataAvialable(function(...)
a:init();end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_CROSSBATTLE_REFRESH,
a)end _B(_M,"dispose",1024)end)_R("game/modules/shop/exchangeShop/ExchangeShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)ExchangeShopProxy=_RM"shop.exchangeShop.ExchangeShopProxy"function ctor(a,b,
...)super.ctor(a,b,...)a.proxy=ExchangeShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)
end function shopBuy(a)if a._data["priceType2"]and a._data["priceType2"]==g.priceTypeConst.ITEM then if g.itemFactory:getItemTypeByTid(
a._data["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then local b,c=g.mainData.bagData:getGodAnimaNumByTidToShop(a._data[
"price2Id"])local d=a._pageNavigator:getCurrentPage()if b+c==d then local e=function()super.shopBuy(a)end g.alertManager:showAlert(
lang("translate_2904"),e,lang("friend_18"))else super.shopBuy(a)end else super.shopBuy(a)end else super.shopBuy(a)end
end _B(_M,"dispose",1024)function getName(a)return g.panelNameConst.exchangeShopBuyPanel end end)_R(
"game/modules/shop/exchangeShop/ExchangeShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)ExchangeShopView=
_RM"shop.exchangeShop.ExchangeShopView"function ctor(a,b)super.ctor(a,b)a.panel=ExchangeShopView:new({closeCb=function()
a:close()sendNotification(g.noteConst.TOWER_SHOP_CLOSE)end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()
a:panelReady()end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.exchangeShopPanel end end)_R(
"game/modules/shop/exchangeShop/ExchangeShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_EXCHANGE a.bindableData=g.mainData.shopExchangeData a.isShowRewardTip
=true a:readCommonQuickBuyData()end _B(_M,"getItemsByType",4808)end)_R("game/modules/shop/exchangeShop/ExchangeShopView",
function(...)module(...,_SM"shop.BaseShopView",_PS)ExchangeShopProxy=_RM"shop.exchangeShop.ExchangeShopProxy"TAB_TYPE={
FAMOUSHERO=1,GODANIMAL=2,BINGFU=3,BINGSHU=4,GUANZHI=5}function ctor(a,b)super.ctor(a,b)a.proxy=ExchangeShopProxy:ins()a:_initShopConfig()
a:_initLayout()a:check()a.proxy:checkDataAvialable(function(...)a:init()end)end function _addNoter(a)super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_EXCHANGE_BUY,a._buy,a)regNotification(g.shopConst.NOTE_SHOP_EXCHANGE_REFRESH,a._refresh,
a)end function _removeNoter(a)super._removeNoter(a)removeNotification(g.shopConst.NOTE_SHOP_EXCHANGE_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_EXCHANGE_REFRESH,a)end function _initLayout(a)g.assetManager:addSpriteFrameByName(
"shop")a.panel=g.baseJsonUI:new("UI_Shop_exchange_Panel")a:addChild(a.panel)a.bt_refresh=a.panel:getUIByName(
"Button_refresh")a.button_famousHero=a.panel:getUIByName("Button_famousHero")a.button_godAnimal=a.panel:getUIByName(
"Button_godAnimal")a.button_bingfu=a.panel:getUIByName("Button_bingfu")a.button_bingshu=a.panel:getUIByName(
"Button_bingshu")a.button_guanzhi=a.panel:getUIByName("Button_guanzhi")a.img_mainBg=a.panel:getUIByName("Image_mainBg")a.img_title
=a.panel:getUIByName("Image_word_title")a.lb_note=a.panel:getUIByName("Label_note")a.lb_time=a.panel:getUIByName(
"Label_time")a.img_coin2=a.panel:getUIByName("Image_coin")a.lb_refreshCoinNum=a.panel:getUIByName(
"Label_refresh_coin_num")a.panel_refresh=a.panel:getUIByName("Panel_refresh")a.panel_refreshCost=a.panel:getUIByName(
"Panel_refreshCost")a.listview_famousHero=a.panel:getUIByName("ListView_famousHero")a.listView_godAnimal=a.panel:getUIByName(
"ListView_godAnimal")a.listView_bingfu=a.panel:getUIByName("ListView_bingfu")a.listView_bingshu=a.panel:getUIByName(
"ListView_bingshu")a.listView_guanzhi=a.panel:getUIByName("ListView_guanzhi")a.lb_max_times=a.panel:getUIByName(
"Label_remain_num")a.img_talk=a.panel:getUIByName("Image_talk")a.lb_talk=a.panel:getUIByName("Label_talk")a.img_pic=a.panel:getUIByName(
"Image_picture")a.panel_note=a.panel:getUIByName("Panel_des")a.button_back=a.panel:getUIByName("Button_back")a.button_famousHero:setTag(
TAB_TYPE.FAMOUSHERO)a.button_godAnimal:setTag(TAB_TYPE.GODANIMAL)a.button_bingfu:setTag(TAB_TYPE.BINGFU)a.button_bingshu:setTag(
TAB_TYPE.BINGSHU)a.button_guanzhi:setTag(TAB_TYPE.GUANZHI)a.label_desc=a.panel:getUIByName("Label_desc")a.bt_refresh:setTitleText(
"")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:_initButtonQuickBuy()end
function _initButtonQuickBuy(a)local b=a.panel:getUIByName("Button_shortcutBuy")b:setVisible(false)end _B(_M,
"_initRefresh",7102)function createTabEvent(a)local b={}b["Button_back"]=function(...)a._close()end b["Button_refresh"]=
function(...)a:_refreshList()end b["Button_shortcutBuy"]=function()a:_quickBuy()end b["Button_explain"]=function(...)g.moduleManager.open(
g.panelNameConst.introductionPanel,45)end return b end _B(_M,"createTabSound",5101)function _initButtons(a)a.tabButtons=
TabButtonList:new()local b={}b[a.button_famousHero]=function()a:onBtnCallback(TAB_TYPE.FAMOUSHERO)end b[a.button_godAnimal]
=function()a:onBtnCallback(TAB_TYPE.GODANIMAL)end b[a.button_bingfu]=function()a:onBtnCallback(TAB_TYPE.BINGFU)end b[a.button_bingshu]
=function()a:onBtnCallback(TAB_TYPE.BINGSHU)end b[a.button_guanzhi]=function()a:onBtnCallback(TAB_TYPE.GUANZHI)end a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(
b)a.tabButtons:setDefaultSelect(a.button_famousHero)a.listview_famousHero:setVisible(true)a.listView_godAnimal:setVisible(
false)a.listView_bingfu:setVisible(false)a.listView_bingshu:setVisible(false)a.listView_guanzhi:setVisible(false)a.label_desc:setText(
lang("translate_2865"))end function listViewDelay(a)a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))
a:_startMotion(a._listViewAdapter,0.06)end function onBtnCallback(a,b)a.listview_famousHero:setVisible(false)a.listView_godAnimal:setVisible(
false)a.listView_bingfu:setVisible(false)a.listView_bingshu:setVisible(false)a.listView_guanzhi:setVisible(false)if b==
TAB_TYPE.FAMOUSHERO then a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,
19081,1}},nil,true)a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))a:_startMotion(a._listViewAdapter)
a.listview_famousHero:setVisible(true)a.label_desc:setText(lang("translate_2865"))elseif b==TAB_TYPE.GODANIMAL then a._resourcesUI:regInfo({
g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19082,1}},nil,true)a._listViewGodAnimal:resetData(a.proxy:getItemsByType(
TAB_TYPE.GODANIMAL))a:_startMotion(a._listViewGodAnimal)a.listView_godAnimal:setVisible(true)a.label_desc:setText(lang(
"translate_2866"))elseif b==TAB_TYPE.BINGFU then a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{
g.priceTypeConst.ITEM,19093,1}},nil,true)a._listViewBinfu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGFU))a:_startMotion(
a._listViewBinfu)a.listView_bingfu:setVisible(true)a.label_desc:setText(lang("translate_3097"))elseif b==TAB_TYPE.BINGSHU
then a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19101,1}},nil,true)a._listViewBinshu:resetData(
a.proxy:getItemsByType(TAB_TYPE.BINGSHU))a:_startMotion(a._listViewBinshu)a.listView_bingshu:setVisible(true)a.label_desc:setText(
lang("translate_3114"))elseif b==TAB_TYPE.GUANZHI then a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,{
g.priceTypeConst.ITEM,19114,1}},nil,true)a._listViewGuanzhi:resetData(a.proxy:getItemsByType(TAB_TYPE.GUANZHI))a:_startMotion(
a._listViewGuanzhi)a.listView_guanzhi:setVisible(true)a.label_desc:setText(lang("translate_3358"))end end function
_initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview_famousHero,nil,
121,2,2,472,0)a._listViewAdapter:regCellCreater(a.cellCreater1,a)a._listViewGodAnimal=ListViewWithBaseCellAdapter:new()a._listViewGodAnimal:regUI(
a.listView_godAnimal,nil,121,2,2,472,0)a._listViewGodAnimal:regCellCreater(a.cellCreater2,a)a._listViewBinfu=
ListViewWithBaseCellAdapter:new()a._listViewBinfu:regUI(a.listView_bingfu,nil,121,2,2,472,0)a._listViewBinfu:regCellCreater(
a.cellCreater3,a)a._listViewBinshu=ListViewWithBaseCellAdapter:new()a._listViewBinshu:regUI(a.listView_bingshu,nil,121,2,
2,472,0)a._listViewBinshu:regCellCreater(a.cellCreater4,a)a._listViewGuanzhi=ListViewWithBaseCellAdapter:new()a._listViewGuanzhi:regUI(
a.listView_guanzhi,nil,121,2,2,472,0)a._listViewGuanzhi:regCellCreater(a.cellCreater5,a)end _B(_M,"cellCreater1",5484)
function cellCreater2(a,b,c)local d=a._listViewGodAnimal:getCellByCellTypeFromPool("ShopItemUI")if d~=nil then return d
end d=ShopItemUI:new()d:setCellType("ShopItemUI")d:setCallBack(function(b)a:_shopSelect(b)end)return d end function
cellCreater3(a,b,c)local d=a._listViewBinfu:getCellByCellTypeFromPool("ShopItemUI")if d~=nil then return d end d=
ShopItemUI:new()d:setCellType("ShopItemUI")d:setCallBack(function(b)a:_shopSelect(b)end)return d end function
cellCreater4(a,b,c)local d=a._listViewBinshu:getCellByCellTypeFromPool("ShopItemUI")if d~=nil then return d end d=
ShopItemUI:new()d:setCellType("ShopItemUI")d:setCallBack(function(b)a:_shopSelect(b)end)return d end function
cellCreater5(a,b,c)local d=a._listViewGuanzhi:getCellByCellTypeFromPool("ShopItemUI")if d~=nil then return d end d=
ShopItemUI:new()d:setCellType("ShopItemUI")d:setCallBack(function(b)a:_shopSelect(b)end)return d end function
listview_update(a)a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))a._listViewGodAnimal:resetData(
a.proxy:getItemsByType(TAB_TYPE.GODANIMAL))a._listViewBinfu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGFU))a._listViewBinshu:resetData(
a.proxy:getItemsByType(TAB_TYPE.BINGSHU))a._listViewGuanzhi:resetData(a.proxy:getItemsByType(TAB_TYPE.GUANZHI))local b=a.tabButtons.currentBtn:getTag()
if b==TAB_TYPE.FAMOUSHERO then a:_startMotion(a._listViewAdapter)elseif b==TAB_TYPE.GODANIMAL then a:_startMotion(a._listViewGodAnimal)
elseif b==TAB_TYPE.BINGFU then a:_startMotion(a._listViewBinfu)elseif b==TAB_TYPE.BINGSHU then a:_startMotion(a._listViewBinshu)
elseif b==TAB_TYPE.GUANZHI then a:_startMotion(a._listViewGuanzhi)end end _B(_M,"_refresh",7291)function _buy(a,b)if a.buyPanel
then g.moduleManager.close(a.buyPanel)end local c=b.data.buyNum local d=b.data.ret if d=="auto"or d=="check"then g.alertSuspend:showAlert(
lang("shop_base_view_goods_timeout"))return end local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],
a.currentSelect.rewardFormat[3]*c}if a.currentSelect.dbShopItem.ware_type==1 then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)end g.rewardListInfoManager:showInfo({
e},nil,g.rewardListInfoManager.xinxianying)g.rewardManager:addRewardByFixSingleData(e,false)local f=a.tabButtons.currentBtn:getTag()
if f==TAB_TYPE.FAMOUSHERO then a._listViewAdapter:resetData(a.proxy:getItemsByType(TAB_TYPE.FAMOUSHERO))elseif f==
TAB_TYPE.GODANIMAL then a._listViewGodAnimal:resetData(a.proxy:getItemsByType(TAB_TYPE.GODANIMAL))elseif f==TAB_TYPE.BINGFU
then a._listViewBinfu:resetData(a.proxy:getItemsByType(TAB_TYPE.BINGFU))elseif f==TAB_TYPE.BINGSHU then a._listViewBinshu:resetData(
a.proxy:getItemsByType(TAB_TYPE.BINGSHU))elseif f==TAB_TYPE.GUANZHI then a._listViewGuanzhi:resetData(a.proxy:getItemsByType(
TAB_TYPE.GUANZHI))end a:checkRedPoint()end function dispose(a)super.dispose(a)a.proxy=nil if a._listViewAdapter then
a._listViewAdapter:dispose()a._listViewAdapter=nil end if a._listViewGodAnimal then a._listViewGodAnimal:dispose()a._listViewGodAnimal
=nil end if a._listViewBinfu then a._listViewBinfu:dispose()a._listViewBinfu=nil end if a._listViewBinshu then a._listViewBinshu:dispose()
a._listViewBinshu=nil end if a._listViewGuanzhi then a._listViewGuanzhi:dispose()a._listViewGuanzhi=nil end end end)_R(
"game/modules/shop/firstRideShop/FirstRideShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)FirstRideShopProxy=_RM"shop.firstRideShop.FirstRideShopProxy"function ctor(a,
b,...)super.ctor(a,b,...)a.proxy=FirstRideShopProxy:ins()a:_addNoter()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(
a.iteminfo)end _B(_M,"_addNoter",2368,"_removeNoter",3596,"dispose",1024)function getName(a)return g.panelNameConst.firstRideShopBuyPanel
end end)_R("game/modules/shop/firstRideShop/FirstRideShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)
FirstRideShopProxy=_RM"shop.firstRideShop.FirstRideShopProxy"FirstRideShopView=_RM"shop.firstRideShop.FirstRideShopView"
function ctor(a,b)super.ctor(a,b)a.proxy=FirstRideShopProxy:ins()AudioEngine.playEffectByID(g.soundConst.SOUND_FIRST_RIDE_ENTER)
a.proxy:checkDataAvialable(function(...)a.panel=FirstRideShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(
a.panel)a:setBlackBg()a:playShopSound()a:panelReady()a:_addNoter()end)end _B(_M,"showFinished",3477)function _addNoter(a)
regNotification(g.shopConst.NOTE_FIRSTRIDE_CLOSE,a._closePanel,a)end function _removeNoter(a)if hasNotification(g.shopConst.NOTE_FIRSTRIDE_CLOSE,
a)then removeNotification(g.shopConst.NOTE_FIRSTRIDE_CLOSE,a)end end _B(_M,"_closePanel",143,"dispose",3442)function
getName(a)return g.panelNameConst.firstRideShopPanel end end)_R("game/modules/shop/firstRideShop/FirstRideShopProxy",
function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_FIRSTRIDE
a.isShowBuyTip=true a.bindableData=g.mainData.shopFirstRideData end _B(_M,"getGoodItemsByType",4808,"isForever",6,
"getOpenTimes",924,"randomItems",1585,"randomFun",5077)end)_R("game/modules/shop/firstRideShop/FirstRideShopView",
function(...)module(...,_SM"shop.BaseShopView",_PS)FirstRideShopProxy=_RM"shop.firstRideShop.FirstRideShopProxy"function
ctor(a,b)super.ctor(a,b)a.proxy=FirstRideShopProxy:ins()a:_initShopConfig()a:check()a.proxy:checkDataAvialable(function(
...)a:checkIsOpen()end)end _B(_M,"checkIsOpen",3987,"_initButtons",2,"checkRedPoint",2,"_initLastTimer",5380,
"_initCloseTime",4446,"_lessTimerCloseComplete",2801)function getCloseLessTime(a)local b=g.timeManager:getServerTime()
local c,d=g.mainData.shopFirstRideData:getShopOpenTime()if d-b>0 then return d-b end local e=g.mainData.shopFirstRideData:shopEndTime()
-b if e>0 then return e else return 0 end end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_FIRSTRIDE_BUY,
a._buy,a)regNotification(g.shopConst.NOTE_FIRSTRIDE_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(
a)if hasNotification(g.shopConst.NOTE_FIRSTRIDE_BUY,a)then removeNotification(g.shopConst.NOTE_FIRSTRIDE_BUY,a)end if
hasNotification(g.shopConst.NOTE_FIRSTRIDE_REFRESH,a)then removeNotification(g.shopConst.NOTE_FIRSTRIDE_REFRESH,a)end
end _B(_M,"_initLayout",7794,"_initRefresh",2)function _initRefreshTime(a)local b=g.timeManager:getServerTime()local c,d
=g.mainData.shopFirstRideData:getShopOpenTime()if d-b>0 then a.lb_note:setText(lang("translate_3052"))else a.lb_note:setText(
lang("ui_3986"))end a._timeCloseLblAdapter:setLessTime(a:getCloseLessTime())end _B(_M,"createTabEvent",5458,
"createTabSound",3337,"_initListView",4841,"cellCreater",5484,"_refresh",7370,"listview_update",3292,"_shopSelect",7457,
"_buy",7854,"dispose",5093)end)_R("game/modules/shop/gemShop/GemShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)GemShopProxy=_RM"shop.gemShop.GemShopProxy"function ctor(a,b,...)super.ctor(a,
b,...)a.proxy=GemShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)end _B(_M,"dispose",
1024)function getName(a)return g.panelNameConst.gemShopBuyPanel end end)_A("game/modules/shop/gemShop/GemShopItemCell",
"game/modules/bingfu/shop/BingFuShopItemCell")_R("game/modules/shop/gemShop/GemShopPanel",function(...)module(...,_SM
"shop.BaseShopPanel",_PS)GemShopView=_RM"shop.gemShop.GemShopView"function ctor(a,b)super.ctor(a,b)a.panel=GemShopView:new({
closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()end _B(_M,
"dispose",2076)function getName(a)return g.panelNameConst.gemShopPanel end end)_R(
"game/modules/shop/gemShop/GemShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)function
ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_GEM a.bindableData=g.mainData.shopGemData a.isShowTip=true a.isShowBuyTip
=true a.select=false a:readQuickBuyData()end end)_R("game/modules/shop/gemShop/GemShopView",function(...)module(...,_SM
"shop.BaseShopView",_PS)GemShopProxy=_RM"shop.gemShop.GemShopProxy"GemShopItemCell=_RM"shop.gemShop.GemShopItemCell"
function ctor(a,b)super.ctor(a,b)a.proxy=GemShopProxy:ins()a:_initShopConfig()a:_initLayout()a:check()a.proxy:checkDataAvialable(
function(...)a:init()end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_GEM_BUY,a._buy,
a)regNotification(g.shopConst.NOTE_SHOP_GEM_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_GEM_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_GEM_REFRESH,a)end _B(_M,
"_initListView",4842)function cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("GemShopItemCell")
if d~=nil then return d end d=GemShopItemCell:new()d:setCellType("GemShopItemCell")d:setCallBack(function(b)a:_shopSelect(
b)end)return d end _B(_M,"_shopSelect",7914,"dispose",1024)end)_R(
"game/modules/shop/godAnimalShop/GodAnimalShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)GodAnimalShopProxy=_RM"shop.godAnimalShop.GodAnimalShopProxy"function ctor(a,
b,...)super.ctor(a,b,...)a.proxy=GodAnimalShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)
end _B(_M,"dispose",1024)function getName(a)return g.panelNameConst.godAnimalShopBuyPanel end end)_A(
"game/modules/shop/godAnimalShop/GodAnimalShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")_R(
"game/modules/shop/godAnimalShop/GodAnimalShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)
GodAnimalShopView=_RM"shop.godAnimalShop.GodAnimalShopView"function ctor(a,b)super.ctor(a,b)a.panel=GodAnimalShopView:new({
closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()end _B(_M,
"dispose",2076)function getName(a)return g.panelNameConst.godAnimalShopPanel end end)_R(
"game/modules/shop/godAnimalShop/GodAnimalShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_GOD_ANIMAL a.bindableData=g.mainData.shopGodAnimalData a.isShowTip
=true a.isShowBuyTip=true a.select=false a:readQuickBuyData()end end)_R(
"game/modules/shop/godAnimalShop/GodAnimalShopView",function(...)module(...,_SM"shop.BaseShopView",_PS)
GodAnimalShopProxy=_RM"shop.godAnimalShop.GodAnimalShopProxy"GodAnimalShopItemCell=_RM
"shop.godAnimalShop.GodAnimalShopItemCell"function ctor(a,b)super.ctor(a,b)a.proxy=GodAnimalShopProxy:ins()a:_initShopConfig()
a:_initLayout()a:check()a.proxy:checkDataAvialable(function(...)a:init()end)end function _addNoter(a)super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_BUY,a._buy,a)regNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_REFRESH,a._refresh,
a)end function _removeNoter(a)super._removeNoter(a)removeNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_GOD_ANIMAL_REFRESH,a)end _B(_M,"_initListView",4842)function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("GodAnimalShopItemCell")if d~=nil then return d end d=
GodAnimalShopItemCell:new()d:setCellType("GodAnimalShopItemCell")d:setCallBack(function(b)a:_shopSelect(b)end)return d
end _B(_M,"_shopSelect",7914,"dispose",1024)end)_R("game/modules/shop/godShop/GodShopBuyPanel",function(...)module(...,
_SM"shop.components.shopBuy.ShopBuyPanel",_PS)GodShopProxy=_RM"shop.godShop.GodShopProxy"function ctor(a,b,...)super.ctor(
a,b,...)a.proxy=GodShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)end _B(_M,"dispose",
1024)function getName(a)return g.panelNameConst.godShopBuyPanel end end)_R("game/modules/shop/godShop/GodShopPanel",
function(...)module(...,_SM"shop.BaseShopPanel",_PS)GodShopView=_RM"shop.godShop.GodShopView"function ctor(a,b)super.ctor(
a,b)a.panel=GodShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()
a:panelReady()end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.godShopPanel end end)_R(
"game/modules/shop/godShop/GodShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)function
ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_GOD a.bindableData=g.mainData.shopGodData a.isShowRewardTip=false a:readCommonQuickBuyData()
end _B(_M,"getGoodItemsByType",4808)end)_R("game/modules/shop/godShop/GodShopView",function(...)module(...,_SM
"shop.BaseShopView",_PS)GodShopProxy=_RM"shop.godShop.GodShopProxy"function ctor(a,b)super.ctor(a,b)a.armFlag1=true a.armFlag2
=true a.proxy=GodShopProxy:ins()a:_initShopConfig()a:_initLayout()a:check()a.proxy:checkDataAvialable(function(...)a:init()
end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_GOD_BUY,a._buy,a)regNotification(g.shopConst.NOTE_SHOP_GOD_REFRESH,
a._refresh,a)end function _removeNoter(a)super._removeNoter(a)removeNotification(g.shopConst.NOTE_SHOP_GOD_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_GOD_REFRESH,a)end function _initLayout(a)g.assetManager:addSpriteFrameByName(
"shop")a.panel=g.baseJsonUI:new("UI_Shop_Panel_equip")a.bt_refresh=a.panel:getUIByName("Button_refresh")a.bt_shop=a.panel:getUIByName(
"Button_shop")a.bt_reward=a.panel:getUIByName("Button_reward")a.bt_arm1=a.panel:getUIByName("Button_purple")a.bt_arm2=a.panel:getUIByName(
"Button_orange")a.img_mainBg=a.panel:getUIByName("Image_mainBg")a.img_title=a.panel:getUIByName("Image_word_title")a.lb_note
=a.panel:getUIByName("Label_note")a.lb_time=a.panel:getUIByName("Label_time")a.img_coin2=a.panel:getUIByName(
"Image_coin")a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")a.panel_refresh=a.panel:getUIByName(
"Panel_refresh")a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")a.listview=a.panel:getUIByName(
"ListView_show")a.listview_reward=a.panel:getUIByName("ListView_reward")a.listview_purple=a.panel:getUIByName(
"ListView_purple")a.listview_orange=a.panel:getUIByName("ListView_orange")a.lb_max_times=a.panel:getUIByName(
"Label_remain_num")a.img_talk=a.panel:getUIByName("Image_talk")a.lb_talk=a.panel:getUIByName("Label_talk")a.img_pic=a.panel:getUIByName(
"Image_picture")a.panel_note=a.panel:getUIByName("Panel_des")a.button_back=a.panel:getUIByName("Button_back")a.bt_shop:setTag(
g.shopConst.BT_SHOP)a.bt_reward:setTag(g.shopConst.BT_REWARD)a.bt_arm1:setTag(g.shopConst.BT_ARM1)a.bt_arm2:setTag(g.shopConst.BT_ARM2)
a:addChild(a.panel)a.bt_refresh:setTitleText("")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bt_reward:setVisible(false)a.bt_arm1:setVisible(false)a.bt_arm2:setVisible(false)a:_initButtonQuickBuy()end _B(_M,
"_initRefresh",7102,"createTabEvent",6834,"createTabSound",5101)function _initButtons(a)a.tabButtons=TabButtonList:new()
local b={}b[a.bt_shop]=function()a:onBtnCallback(g.shopConst.BT_SHOP)end b[a.bt_reward]=function()a:onBtnCallback(g.shopConst.BT_REWARD)
if a.redRewardIcon then a.redRewardIcon:removeFromParentAndCleanup(true)a.redRewardIcon=nil end a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()end b[a.bt_arm1]=function()a:onBtnCallback(g.shopConst.BT_ARM1)end b[a.bt_arm2]=
function()a:onBtnCallback(g.shopConst.BT_ARM2)end a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(
0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(
a.bt_shop)a.listview:setVisible(true)a.listview_reward:setVisible(false)a.listview_purple:setVisible(false)a.listview_orange:setVisible(
false)end _B(_M,"listViewDelay",4035,"onBtnCallback",8219,"_initListView",7790,"cellCreater1",5484,"cellCreater2",5487,
"cellCreater3",5485,"cellCreater4",5486)function listview_update(a)a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(
g.shopConst.GOODSITEM))a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))a._listViewAdapterArm2:resetData(
a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))a._listViewAdapterReward:resetData(a.proxy:getRewardData())end _B(_M,
"_buy",8259)function dispose(a)super.dispose(a)a.proxy=nil a.armFlag1=nil a.armFlag2=nil if a._listViewAdapterArm1 then
a._listViewAdapterArm1:dispose()a._listViewAdapterArm1=nil end if a._listViewAdapterArm2 then a._listViewAdapterArm2:dispose()
a._listViewAdapterArm2=nil end end end)
