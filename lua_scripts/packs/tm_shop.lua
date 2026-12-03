local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/shop/BaseShopBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",1532,"initLayout",2)
_BT(_M,"_addNoter",3481,"_removeNoter",2824)
_B(_M,"_updateHasNum",2)
_BT(_M,"getBuyTimes",7219)
_B(_M,"getBuyNums",7551)
function getHasPrice(a,b)
local c,d=g.spendManager_TM:checkIsEnoughByInfo(b.priceType1,0,false)
local e,f
if b.priceType2 then
if b.priceType2==g.priceTypeConst.ITEM then
if g.itemFactory_TM:getItemTypeByTid(b["price2Id"])==g.itemConsts.ITEM_TYPE_ARM then
f=g.mainData_TM.bagData:getArmNumByTempId(b["price2Id"])
elseif g.itemFactory_TM:getItemTypeByTid(b["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
f=g.mainData_TM.bagData:getGodAnimalNumByTempId(b["price2Id"])
else
f=g.mainData_TM.bagData:getNumByTempId(b["price2Id"])
end
elseif b.priceType2==g.priceTypeConst.HERO then
f=g.mainData_TM.herosData:getProgressHeroNum(b["price2Id"])
else
e,f=g.spendManager_TM:checkIsEnoughByInfo(b.priceType2,0,false)
end
end
return d or 0,f
end
_B(_M,"getPriceStatus",3869,"getPrice",6382,"getVipPrice",5948,"shopBuyByNum",7665,"dispose",1554,"getName",207) end)
_R("game/game_TM/modules_TM/shop/BaseShopProxy",function()return function(...) module(...,_SM"shop.BaseShopProxy",_PS)
_M=getfenv(1)
local _BaseProxy_TM=require("core.BaseProxy_TM")
_getMainData=_BaseProxy_TM._getMainData
_getDatabaseManager=_BaseProxy_TM._getDatabaseManager
_getNetwork=_BaseProxy_TM._getNetwork
_getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData
_ins=nil
local _insByCls=setmetatable({},{__mode="k"})
function ins(a)
local b=(type(a)=="table"and a)or _M
local c=rawget(b,"_ins")
if not c or _insByCls[b]~=c then
c=b:new()
_insByCls[b]=c
rawset(b,"_ins",c)
end
return c
end
ShopCommonQuickItem=_RT"shop.components.item.ShopCommonQuickItem"
function essentialData(a)
return{g.mainData_TM.userdata,g.mainData_TM.bagData,g.mainData_TM.dotaData,a.bindableData}
end
function multiRefresh(a,b,c)
g.network:sendMsg("tmShop.multiRefresh",function(d,e)a:onMultiRefresh(d,e,b,c)end,{a.shopType})
end
function getNoteCommandBuy(a)
if a.shopType==g.shopConst.SHOP_TYPE_ARENA then
return g.shopConst.NOTE_SHOP_ARENA_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_SOUL then
return g.shopConst.NOTE_SHOP_SOUL_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_TOWER then
return g.shopConst.NOTE_SHOP_TOWER_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_GOLD then
return g.shopConst.NOTE_SHOP_GOLD_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_CLAN then
return g.shopConst.NOTE_SHOP_CLAN_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then
return g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_WORLDBOSS then
return g.shopConst.NOTE_SHOP_WORLDBOSS_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_AWAKE then
return g.shopConst.NOTE_SHOP_AWAKE_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_STERY then
return g.shopConst.NOTE_SHOP_STERY_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_RENOWN then
return g.shopConst.NOTE_SHOP_RENOWN_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_PET then
return g.shopConst.NOTE_SHOP_PET_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_HONOUR then
return g.shopConst.NOTE_SHOP_HONOUR_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_SOLO then
return g.shopConst.NOTE_SHOP_SOLO_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_CROSSBATTLE then
return g.shopConst.NOTE_SHOP_CROSSBATTLE_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_GOD then
return g.shopConst.NOTE_SHOP_GOD_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
return g.shopConst.NOTE_SHOP_GOD_ANIMAL_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_HERO_LEGEND then
return g.shopConst.NOTE_SHOP_HERO_LEGEND_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_BROCHURE then
return g.shopConst.NOTE_SHOP_BROCHURE_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_BINGFU then
return g.shopConst.NOTE_SHOP_BINGFU_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_GEM then
return g.shopConst.NOTE_SHOP_GEM_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_CLASSICSWAR then
return g.shopConst.NOTE_SHOP_CLASSICS_WAR_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_DEVILCOPY then
return g.shopConst.NOTE_SHOP_DEVILCOPY_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_NATIONALWAR then
return g.shopConst.NOTE_SHOP_NATIONALWAR_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_EXCHANGE then
return g.shopConst.NOTE_SHOP_EXCHANGE_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_UNIFYWORLD then
return g.shopConst.NOTE_UNIFYWORLD_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_FIRSTRIDE then
return g.shopConst.NOTE_FIRSTRIDE_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_SOARINGCOPY then
return g.shopConst.NOTE_SHOP_SOARINGCOPY_BUY
elseif a.shopType==g.shopConst.SHOP_TYPE_QUSHUIYAN then
return g.shopConst.NOTE_QUSHUIYAN_BUY
elseif a.shopType==g.shopConst_TM.SHOP_TYPE_TREASURE then
return g.shopConst_TM.NOTE_SHOP_TREASURE_BUY
end
end
function getNoteCommandRefresh(a)
if a.shopType==g.shopConst.SHOP_TYPE_ARENA then
return g.shopConst.NOTE_SHOP_ARENA_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_SOUL then
return g.shopConst.NOTE_SHOP_SOUL_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_TOWER then
return g.shopConst.NOTE_SHOP_TOWER_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_GOLD then
return g.shopConst.NOTE_SHOP_GOLD_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_CLAN then
return g.shopConst.NOTE_SHOP_CLAN_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then
return g.shopConst.NOTE_SHOP_CROSS_SERVER_CLAN_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_WORLDBOSS then
return g.shopConst.NOTE_SHOP_WORLDBOSS_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_AWAKE then
return g.shopConst.NOTE_SHOP_AWAKE_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_STERY then
return g.shopConst.NOTE_SHOP_STERY_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_RENOWN then
return g.shopConst.NOTE_SHOP_RENOWN_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_PET then
return g.shopConst.NOTE_SHOP_PET_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_HONOUR then
return g.shopConst.NOTE_SHOP_HONOUR_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_SOLO then
return g.shopConst.NOTE_SHOP_SOLO_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_CROSSBATTLE then
return g.shopConst.NOTE_SHOP_CROSSBATTLE_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_GOD then
return g.shopConst.NOTE_SHOP_GOD_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
return g.shopConst.NOTE_SHOP_GOD_ANIMAL_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_HERO_LEGEND then
return g.shopConst.NOTE_SHOP_HERO_LEGEND_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_BROCHURE then
return g.shopConst.NOTE_SHOP_BROCHURE_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_BINGFU then
return g.shopConst.NOTE_SHOP_BINGFU_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_GEM then
return g.shopConst.NOTE_SHOP_GEM_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_DEVILCOPY then
return g.shopConst.NOTE_SHOP_DEVILCOPY_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_NATIONALWAR then
return g.shopConst.NOTE_SHOP_NATIONALWAR_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_EXCHANGE then
return g.shopConst.NOTE_SHOP_EXCHANGE_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_UNIFYWORLD then
return g.shopConst.NOTE_UNIFYWORLD_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_FIRSTRIDE then
return g.shopConst.NOTE_FIRSTRIDE_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_SOARINGCOPY then
return g.shopConst.NOTE_SHOP_SOARINGCOPY_REFRESH
elseif a.shopType==g.shopConst.SHOP_TYPE_QUSHUIYAN then
return g.shopConst.NOTE_SHOP_QUSHUIYAN_REFRESH
elseif a.shopType==g.shopConst_TM.SHOP_TYPE_TREASURE then
return g.shopConst_TM.NOTE_SHOP_TREASURE_REFRESH
end
end
function quickBuy(a,b,c,d,e)
local f={}
local h={}
for i,j in pairs(a.selectedItemsMap)do
table.insert(f,i)
end
for k,l in pairs(a.selectedHerosMap)do
table.insert(h,k)
end
g.network:sendMsg("tmShop.quickBuy",function(b,c)a:onQuickBuy(b,c)if e then e()end end,{
a.shopType,f,h,b,c,d})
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
g.costManager_TM:spend(m)
table.insert(d,m)
end
end
local n=b["cost"]["gold"]
if n~=0 then
local o={g.priceTypeConst.GOLD,0,n}
g.costManager_TM:spend(o)
table.insert(d,o)
end
if e~=0 then
local p=g.shopManager_TM:findDBShopConfigById(a.shopType).refresh_item_id_num[1]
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
sendNotification(g.noteConst_TM.NOTE_SHOP_QUICK_BUY_OK,{refreshNum=i,costTb=d,reward=q,shop=a.shopType})
sendNotification(a:getNoteCommandRefresh(),{refreshType="auto"})
end
end
function quickCommonBuy(a,b)
local c=a:getCommonQuickTb()
local d=a:getNormalAutoBuyGoldLimit()
g.network:sendMsg("tmShop.normalShopAutoBuy",function(c,d)a:onQuickCommonBuy(c,d,b)end,
{a.shopType,c,d})
end
function quickCommonBuyAssistant(a,b)
local c=a:getCommonQuickTb()
local d=a:getNormalAutoBuyGoldLimit()
g.network:sendMsg("tmShop.normalShopAutoBuy",function(c,d)a:onQuickCommonBuyAssistant(c,d,b)end,
{a.shopType,c,d})
end
function onQuickCommonBuyAssistant(a,b,c,d)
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
g.rewardManager_TM:addRewardsByFixTb(e,false)
sendNotification(g.noteConst_TM.ASSISTANT_SHOP_COMMON_QUICK_BUY,{shop=a.shopType,costRes=f,reward=e,costItem=h})
end end end,true)
_R("game/game_TM/modules_TM/shop/BaseShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
_M=getfenv(1)
ShopItemUI=_RT"shop.components.shopCell.ShopItemUI"
ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"
function _initButtonQuickBuy(a)
a.bt_quickBuy=a.panel:getUIByName("Button_shortcutBuy")
a.bt_explain=a.panel:getUIByName("Button_explain")
a.bt_quickBuy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_quickBuy:setVisible(false)
a.bt_explain:setVisible(false)
if g.mainData_TM.userdata.level>=g.databaseManager.currentConfigReader:getShopShortCutBuyLevel()then
a.bt_quickBuy:setVisible(true)
a.bt_explain:setVisible(true)
end
end
function _initBar(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
if a._shopConfig.id==g.shopConst.SHOP_TYPE_ARENA then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.ARENA_COIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_SOUL then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.HERO_SOUL},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_CLAN then
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.GUILD_CONTRIBUTION,g.priceTypeConst.GRAIN},nil,true)
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_TOWER then
a._resourcesUI:regInfo({g.priceTypeConst.TOWER_COIN},nil,true)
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
elseif a._shopConfig.id==g.shopConst.SHOP_TYPE_QUSHUIYAN then
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.QUSHUIYAN_SCORE})
elseif a._shopConfig.id==g.shopConst_TM.SHOP_TYPE_TREASURE then
a._resourcesUI:regInfo({g.priceTypeConst.TIME_MACHINE_TREASURE_COIN},nil,true)
end
end
function checkRewardPoint(a)
local b=a.proxy.bindableData:checkReward()
if a.redRewardIcon==nil and b then
a.redRewardIcon=a:createRedIcon()
a.bt_reward:addChild(a.redRewardIcon)
a.redRewardIcon:setPositionX(a.redRewardIcon:getPositionX()+30)
a.redRewardIcon:setPositionY(a.redRewardIcon:getPositionY()-13)
elseif a.redRewardIcon and b==false then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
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
g.alertSuspend:showAlert(lang("shop_base_view_refresh_tip2"))
return
end
local c=function()
if a.proxy.isShowTip==true then
local b=a.proxy:checkFormationAndAwake()
if b then
g.moduleManager.open(g.panelNameConst_TM.shopRefreshTip,{cb=function(b)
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
c()
elseif a.proxy:getFreeNum()>0 then
c()
elseif a.coin_type=="item"then
c()
else
if g.spendManager_TM:checkIsEnoughByInfo(a.coin_type,a.currentGold,true)then
c()
end
end
end
function _refreshFive(a)
local b=function(b,c)
if a.proxy.isShowTip==true then
local d=a.proxy:checkFormationAndAwake()
if d then
g.moduleManager.open(g.panelNameConst_TM.shopRefreshTip,{cb=function(d)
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
h=g.mainData_TM.bagData:getNumByTempId(e)
end
local i=c-h-a.proxy.bindableData.free_num
local j=a._shopConfig.refresh_cost_id
local k=a._shopConfig.buy_refresh_price[1][2]
if i<=0 then
b(j,0)
else
local l=i*k
if g.spendManager_TM:checkIsEnoughByInfo(j,l,true)then
b(j,l)
end
end
else
if a.proxy.shopType==g.shopConst.SHOP_TYPE_BROCHURE or a.proxy.shopType==g.shopConst.SHOP_TYPE_GEM then
g.alertSuspend:showAlert(lang("translate_1425"))
return
end
g.alertSuspend:showAlert(lang("translate_1426"))
end
end end)
_R("game/game_TM/modules_TM/shop/components/buyItemBatchUse/BuyItemBatchUsePanel",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopBuyPanel"),_PS)
GoldShopProxy=_RT"shop.goldShop.GoldShopProxy"
PageNavigator=_RU"PageNavigatorUI"
currentItem=nil
_BT(_M,"ctor",7352)
_B(_M,"_addNoter",2386,"_removeNoter",1749,"_updateHasNum",3474,"init",1551,"initlayout",8342)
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
a.label_ownNum:setText(g.mainData_TM.bagData:getNumByTempId(a.currentItem.itemData.templateId))
elseif a.currentItem.item_type==g.priceTypeConst.HERO then
a.label_name:setText(a.currentItem.itemData.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.init_quality)))
a.label_ownNum:setText(g.mainData_TM.herosData:getHtidNum(a.currentItem.itemData.id))
else
a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a.currentItem.item_type,0))
local b,c=g.spendManager_TM:checkIsEnoughByInfo(a.currentItem.item_type,0,false)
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
f=g.itemFactory_TM:getRecord(a.currentItem.rewardFormat[2]).name
elseif a.currentItem.rewardFormat[1]==g.priceTypeConst.HERO then
f=g.databaseManager_TM.heroReader:getRowById(a.currentItem.rewardFormat[2]).name
end
if not a._choose then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.alertSuspend:showAlert(string.format(lang("shop_buy_tip"),f,a.currentItem.rewardFormat[3]*c))
else
a._buyNum=a.currentItem.rewardFormat[3]*c
end
g.rewardManager:addRewardByFixSingleData(e,false)
end
_B(_M,"dispose",4438)
_BT(_M,"getName",368) end)
_R("game/game_TM/modules_TM/shop/components/buyItemPopup/BuyItemPopupPanel",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopBuyPanel"),_PS)
GoldShopProxy=_RT"shop.goldShop.GoldShopProxy"
PageNavigator=_RU"PageNavigatorUI"
currentItem=nil
_BT(_M,"ctor",7240)
_B(_M,"_addNoter",2386,"_removeNoter",1749)
function _updateHasNum(a)
if a.currentItem.item_type==g.priceTypeConst.ITEM then
a.label_name:setText(a.currentItem.itemData.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.dbItem.quality)))
a.label_ownNum:setText(g.mainData_TM.bagData:getNumByTempId(a.currentItem.itemData.templateId))
elseif a.currentItem.item_type==g.priceTypeConst.HERO then
a.label_name:setText(a.currentItem.itemData.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.init_quality)))
a.label_ownNum:setText(g.mainData_TM.herosData:getHtidNum(a.currentItem.itemData.id))
else
a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a.currentItem.item_type,0))
local b,c=g.spendManager_TM:checkIsEnoughByInfo(a.currentItem.item_type,0,false)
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
f=g.itemFactory_TM:getRecord(a.currentItem.rewardFormat[2]).name
elseif a.currentItem.rewardFormat[1]==g.priceTypeConst.HERO then
f=g.databaseManager_TM.heroReader:getRowById(a.currentItem.rewardFormat[2]).name
end
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.alertSuspend:showAlert(string.format(lang("shop_buy_tip"),f,a.currentItem.rewardFormat[3]*c))
g.rewardManager:addRewardByFixSingleData(e,false)
a:close()
end
_B(_M,"dispose",3469)
_BT(_M,"getName",369) end)
_R("game/game_TM/modules_TM/shop/components/commonQuick/ShopCommonQuickChooseCell",function()return function(...) module(...,_SU"BaseListViewCell",_PS)ShopItemIcon=require"game.game_TM.struct_TM.itemIcon.ShopItemIcon"PageNavigator=require"ui.PageNavigatorUI"_isSelect=nil _data=nil _type=nil onCellNumChangeCallback=nil
_B(_M,"ctor",1761)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_Shop_common_shortcutBuy_choose_cell_tm"a.img_slot=a.panel:getUIByName"Image_slot"a.lb_name=a.panel:getUIByName"Label_name"a.lb_own=a.panel:getUIByName"Label_own"a.lb_des=a.panel:getUIByName"Label_des"a.img_select=a.panel:getUIByName"Image_select1"a.lb_cost=a.panel:getUIByName"Label_costNum"a.label_buyNum=a.panel:getUIByName"Label_buyNum"a:addChild(a.panel)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"createTabEvent",5890,"createTabSound",3332,"onButtonAdd",5564,"onButtonReduce",5565,"_initNavigator",3543)
_BT(_M,"getMaxPage",5510)
_B(_M,"setProxy",583,"selected",6655,"setData",7277,"addIcon",5375)
function setCellInfo(a)a:addIcon()a:_updateHasNum()end
_BT(_M,"_updateHasNum",8244)
_B(_M,"setSelected",2,"cancelSelected",2,"clearData",778,"dispose",2345)
if not _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_shop_components_commonQuick_ShopCommonQuickChooseCell_lua then _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_shop_components_commonQuick_ShopCommonQuickChooseCell_lua=true function updatePage(a)local b=a:getMaxPage()a._pageNavigator:regPageInfo((b and b>0)and b or 1,1)if a._info and a._info.selecte_num and a._info.selecte_num>0 then a._pageNavigator:setCurrentPage(a._info.selecte_num)else a._pageNavigator:setCurrentPage(1)end if a._info then a._info.selecte_num=a._pageNavigator:getCurrentPage()end a.lb_cost:setText(a._pageNavigator:getCurrentPage())end function initSelected(a)local b=a._data and(a._data.gid or a._data.dbShopItemId)local c=(a.proxy and a.proxy.selectedCommonItemsMap)or{}if b~=nil and(c[b]~=nil or(tonumber(b)and c[tonumber(b)]~=nil)or c[tostring(b)]~=nil)then a._isSelect=true else a._isSelect=false end a.img_select:setVisible(a._isSelect)end local b=setData function setData(a,c,d)if c and c.shop_item then if c.shop_item.gid==nil then c.shop_item.gid=c.shop_item.dbShopItemId end if c.gid==nil then c.gid=c.shop_item.gid or c.dbShopItemId end end return b(a,c,d)end end end end,true)
_R("game/game_TM/modules_TM/shop/components/commonQuick/ShopCommonQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PageNavigator=_RU"PageNavigatorUI"
ShopCommonQuickChooseCell=_RT"shop.components.commonQuick.ShopCommonQuickChooseCell"
BagConsts=_RM"bag.BagConst.BagConsts"
ShopCommonQuickResultCostCell=_RT"shop.components.commonQuick.ShopCommonQuickResultCostCell"
_BT(_M,"ctor",5288)
_B(_M,"_init",4246)
function intButtonNameConfig(a)
a.buttonNameConfig={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_GOLD]={lang("ui_239")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_TOWER]={lang("ui_4814"),lang("ui_4815"),lang("ui_205"),lang("ui_4816"),lang("ui_244"),lang("ui_1794")}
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
a.buttonNameConfig[g.shopConst_TM.SHOP_TYPE_TREASURE]={lang("ui_4814"),lang("translate_4342"),lang("translate_4343")}
end
function initGetItemsFunMap(a)
a.getItemsFunMap={}
a.getItemsFunMap[g.shopConst.SHOP_TYPE_GOLD]=function()return a._proxy:getShopItemsByType(g.shopConst.BT_SHOP)end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_TOWER]=function(b)
if b==1 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM)
elseif b==2 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENGPIN)
elseif b==3 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_EQUIP)
elseif b==4 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_PEISHI)
elseif b==5 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_BAOWU)
elseif b==6 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENBIN)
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
a.getItemsFunMap[g.shopConst_TM.SHOP_TYPE_TREASURE]=function(b)
if b==1 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM)
elseif b==2 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHIZHUANG)
elseif b==3 then
return a._proxy:getGoodItemsByType(g.shopConst_TM.BTN_GAOJI)
end
end
end
function _initlayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_Shop_common_shortcutBuy_choose")
a.bt_tag1=a.panel:getUIByName("Button_tag1")
a.bt_tag2=a.panel:getUIByName("Button_tag2")
a.bt_tag3=a.panel:getUIByName("Button_tag3")
a.bt_tag4=a.panel:getUIByName("Button_tag4")
a.bt_tag5=a.panel:getUIByName("Button_tag5")
a.bt_tag6=a.panel:getUIByName("Button_tag6")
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
function setButtonNames(a)
local b=a.buttonNameConfig[a._shopType]
if(b)then
for c=1,6 do
local d=b[c]
local e=a["bt_tag"..c]
if(d)then
e:setTitleText(d)
else
e:setVisible(false)
end
end
end
end
_B(_M,"checkBagIsFull",7709,"_initListView",4843)
_BT(_M,"_initNavigator",6413)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ShopCommonQuickChooseCell")
if d~=nil then
return d
end
d=ShopCommonQuickChooseCell:new()
d:setCellType("ShopCommonQuickChooseCell")
d:setProxy(a._proxy)
d.onCellNumChangeCallback=function()a:onCellNumChange()end
if a._shopType==g.shopConst_TM.SHOP_TYPE_TREASURE then
d.lb_des:setPositionX(333)
d.lb_own:setPositionX(383)
else
d.lb_des:setPositionX(308)
d.lb_own:setPositionX(358)
end
return d
end
_B(_M,"onCellNumChange",186)
function updateListViewPrice(a)
a.listView_price:removeAllItems()
local b=a._proxy:getCommomQuickCost()
local c={}
local d=b["costItem"]
for e,f in ipairs(b["costRes"])do
for h,i in pairs(f)do
c[h]=(c[h]or 0)+i
end
end
for j,k in pairs(c)do
local l=ShopCommonQuickResultCostCell:new()
local m=g.priceIconFactory_TM:getPriceIconPath(j)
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
function _setTagButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_tag1]=function()a:onBtnCallback(1)end
b[a.bt_tag2]=function()a:onBtnCallback(2)end
b[a.bt_tag3]=function()a:onBtnCallback(3)end
b[a.bt_tag4]=function()a:onBtnCallback(4)end
b[a.bt_tag5]=function()a:onBtnCallback(5)end
b[a.bt_tag6]=function()a:onBtnCallback(6)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_tag1)
end
_B(_M,"onBtnCallback",6670,"isItemsCostGold",5906,"createTabEvent",5219,"createTabSound",3608,"add500",4902,"reduce500",6577,"quickBuy",5640,"onQuickBuy",2838,"resetCommonQuickPanel",211)
_BT(_M,"dispose",2551,"getName",468) end)
_R("game/game_TM/modules_TM/shop/components/commonQuick/ShopCommonQuickResultPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopQuickResultCell=_RT"shop.components.quick.ShopQuickResultCell"
TemplateItem=_RS"item.TemplateItem"
ShopCommonQuickResultCostCell=_RT"shop.components.commonQuick.ShopCommonQuickResultCostCell"
_B(_M,"ctor",4135,"clear",2255)
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_timeMachine_shortcutBuy_show")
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
local m=g.priceIconFactory_TM:getPriceIconPath(j)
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
_B(_M,"showItems",4947)
_BT(_M,"getName",469) end)
_R("game/game_TM/modules_TM/shop/components/item/ShopItem",function(...) module(...,seeall("lib.Class"),_PS)
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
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
local e=g.shopManager_TM or g.shopManager
a.dbShopItem=e and e:findDBShopItem(a.dbShopId,a.dbShopItemId)or nil
if not a.dbShopItem then
return false
end
a.rewardFormat=a.dbShopItem.item_id_num[1]
for f,h in ipairs(a.dbShopItem.item_price)do
a["priceType"..f]=h[1]
a["price"..f]=h[2]
a["goldTypeIconPath"..f]=g.priceIconFactory_TM:getPriceIconPath(h[1])
end
if a.dbShopItem.need_item and#a.dbShopItem.need_item>0 then
a["priceType2"]=a.dbShopItem.need_item[1][1]
a["price2"]=a.dbShopItem.need_item[1][3]
a["price2Id"]=a.dbShopItem.need_item[1][2]
local i=g.databaseManager.smallIconReader:getRowById(a["price2Id"])
a["goldTypeIconPath2"]=string.format("%s%s.png",g.resPathConst.GameImage,i.path)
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
if a.itemData.dbItem.composit_hero_id==nil then Logger.showFatal(string.format("英雄碎片没有对应合成的英雄 碎片id %s",a.itemData.dbItem.id))end
a.fragmentCount=g.databaseManager.heroReader:getRowById(a.itemData.dbItem.composit_hero_id).frag_count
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
local c=g.databaseManager_TM.currentConfigReader:getShopMultiRefresh()
b=b*c
end
if a.dbShopItem.ware_buy_limit==-1 then
return-1
else
local d=b-a.buyNum
if d<0 then d=0 end
return d
end
end
_B(_M,"getCurrentBuyNum",3642,"updateVipPrice",3700,"getCurrentIncreaseGold",3641,"updateStatus",3409,"getDiscount",1590,"getCurrentDiscount",3641,"getCostMoney",7134)
_BT(_M,"spendMoney",7491)
function checkMoney(a,b)
if a["priceType2"]and a["priceType2"]==g.priceTypeConst.ITEM then
local c=0
if g.itemFactory_TM:getItemTypeByTid(a["price2Id"])==g.itemConsts.ITEM_TYPE_ARM then
c=g.mainData_TM.bagData:getArmNumByTempId(a["price2Id"])
elseif g.itemFactory_TM:getItemTypeByTid(a["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
c=g.mainData_TM.bagData:getGodAnimalNumByTempId(a["price2Id"])
else
c=g.mainData_TM.bagData:getNumByTempId(a["price2Id"])
end
if c<b*a["price2"]then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=a["price2Id"]})
return false end
elseif a["priceType2"]and a["priceType2"]==g.priceTypeConst.HERO then
local d=g.mainData_TM.herosData:getProgressHeroNum(a["price2Id"])
if d<b*a["price2"]then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="hero",data=a["price2Id"]})
return false end
end
if a:hasIncreaseGold()then
local e=0
for f=a.buyNum,a.buyNum+b-1 do
e=e+a:getCurrentIncreaseGold(a.dbShopItem.increase_array,f)+a.basePrice
end
if not g.spendManager_TM:checkIsEnoughByInfo(a.priceType1,e,true)then return false end
else
local h=true
if a.dbShopId==g.shopConst.SHOP_TYPE_QUSHUIYAN then
h=false
end
for i,j in ipairs(a.dbShopItem.item_price)do
if not g.spendManager_TM:checkIsEnoughByInfo(j[1],b*j[2],h)then return false end
end
end
return true
end
_B(_M,"isActivate",2134)
function isNeed(a)
local b=a.item_type
if b==g.priceTypeConst.ITEM then
local c=a.rewardFormat[2]
if g.itemFactory_TM:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND then
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(c)
elseif g.itemFactory_TM:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
local d=g.itemFactory_TM:getRecord(c).composit_id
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
return lang("shop_item_reward_tip1"),d<=g.mainData_TM.userdata.level
elseif c==g.shopConst.SHOP_REWARD_ARENA_RANKING then
return lang("shop_item_reward_tip2"),g.mainData.arenaData:getBestPosition()<=d
elseif c==g.shopConst.SHOP_REWARD_LEGION_LEVEL then
return lang("shop_item_reward_tip3"),d<=g.mainData.legionData:getGuildLevel()
elseif c==g.shopConst.SHOP_REWARD_ITEM_USE_NUM then
return lang("shop_item_reward_tip4"),d<=g.mainData.rebelData:getItemUsedNum()
elseif c==g.shopConst.SHOP_REWARD_REBEL_SINGLE_DAMAGE then
return lang("shop_item_reward_tip5"),d<=(g.mainData.rebelData.max_damage or 0),true
elseif c==g.shopConst.SHOP_REWARD_TOWER_LEVEL then
return lang("shop_item_reward_tip6"),d<=(g.mainData_TM.dotaData.normal_max_layer or 0)
elseif c==g.shopConst.SHOP_REWARD_VIP_LEVEL then
return lang("shop_item_reward_tip7"),d<=g.mainData_TM.userdata.vip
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
_BT(_M,"checkMoneyEnoughtToBuy",8208) end)
_R("game/game_TM/modules_TM/shop/components/quick/ShopQuickChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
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
_B(_M,"ctor",1015,"initLayout",7827,"setProxy",583,"selected",6588,"setData",5436)
_BT(_M,"initTip",8164)
_B(_M,"initSelected",6660,"addHeroIcon",5816)
_BT(_M,"addItemIcon",6164)
function setCellInfo(a,b)
a.lb_name:setText(b.name)
local c=g.mainData_TM.bagData:getNumByTempId(b.id)
if a._type==1 then
a:addHeroIcon(b)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.init_quality)))
c=g.mainData_TM.herosData:getHtidNum(b.id)
a.lb_own:setText(c)
elseif a._type==2 then
a:addItemIcon(b)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
if g.itemFactory_TM:getItemTypeByTid(b.id)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
local d=g.databaseManager.heroReader:getRowById(b.composit_hero_id)
local e=d.frag_count
a.lb_own:setText(string.format("%s/%s",c,e))
else
a.lb_own:setText(c)
end
end
end
_B(_M,"setSelected",2,"cancelSelected",2,"clearData",778,"dispose",3026) end)
_R("game/game_TM/modules_TM/shop/components/quick/ShopQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PageNavigator=_RU"PageNavigatorUI"
ShopQuickChooseCell=_RT"shop.components.quick.ShopQuickChooseCell"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ctor",4727,"_init",3159)
_BT(_M,"_initlayout",8339)
_B(_M,"setButtonNames",8245,"checkBagIsFull",7709,"_initListView",4843)
_BT(_M,"_initNavigator",6854)
_B(_M,"cellCreater",5083,"_setTagButtons",7443,"onBtnCallback",2017,"createTabEvent",6836,"createTabSound",5703,"add500",3656)
_BT(_M,"reduce500",6419,"selected",7462,"quickBuy",8215)
_B(_M,"dispose",3182)
_BT(_M,"getName",470) end)
_R("game/game_TM/modules_TM/shop/components/quick/ShopQuickResultPanel",function(...) module(...,_SM"shop.components.quick.ShopQuickResultPanel",_PS)
ShopQuickResultCell=_RT"shop.components.quick.ShopQuickResultCell"
function startArm(a)
a.buyPnl:setVisible(false)
a.aniPnl:setVisible(true)
a.bgArm=g.uiEffectUtil:playArmature("kuaijiegoumaibgTX",nil,ccp(0,60),0,a.armPnl)
local b=EffectSpineSprite:new("haiwai_xiaoji","haiwai_xiaoji")
b:setPosition(ccp(0,-60))
a.bgArm:addChild(b)
b:playAnimation("STAND",true)
a.spineSprite[1]=b
local c=EffectSpineSprite:new("kuaijiegoumai","kuaijiegoumai")
c:setPosition(ccp(0,-180))
a.bgArm:addChild(c)
c:playAnimation("kuaijiegoumai",true)
a.spineSprite[2]=c
end end)
_R("game/game_TM/modules_TM/shop/components/refreshTip/ShopRefreshTip",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",3634,"initlayout",7969,"getTip",6517,"selected",4170,"createTabEvent",5223,"createTabSound",4393,"setRefreshTipStatus",1268,"dispose",1764)
_BT(_M,"getName",471) end)
_R("game/game_TM/modules_TM/shop/components/rewardTip/ShopRewardTip",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",3632,"initlayout",7638,"showTip",7901,"createTipText",7968,"_initPic",4155,"clearPic",3199)
_BT(_M,"addIcon",6464)
_B(_M,"selected",4170,"createTabEvent",2654,"createTabSound",1985,"close",2914,"dispose",5267)
_BT(_M,"getName",472)
function getGuideName(a)return"ShopRewardTip"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",556,"_guideLogic",7915,"guideClear",4688) end)
_R("game/game_TM/modules_TM/shop/components/shopBuyUse/BuyItemUsePanel",function()return function(...) module(...,seeall"game.game_TM.modules_TM.shop.BaseShopBuyPanel",_PS)GoldShopProxy=_RT"shop.goldShop.GoldShopProxy"PageNavigator=require"ui.PageNavigatorUI"currentItem=nil
function ctor(a,b,c)super.ctor(a,b,c)a.itemId=c and c.id or 22102 a.proxy=GoldShopProxy:ins()local function d()local b=(g.mainData_TM and g.mainData_TM.shopGoldData and g.mainData_TM.shopGoldData.shopItemsMap)or(g.mainData and g.mainData.shopGoldData and g.mainData.shopGoldData.shopItemsMap)if b then for c,d in pairs(b)do if d.itemData and d.itemData.templateId==a.itemId then a.currentItem=d break end end end if not a.currentItem then local e=g.itemFactory_TM:getRecord(a.itemId)a.currentItem={item_type=g.priceTypeConst.ITEM,itemData={templateId=a.itemId,dbItem=e},dbShopItem={item_id_num={{g.priceTypeConst.ITEM,a.itemId,1}},ware_limit={}},rewardFormat={g.priceTypeConst.ITEM,a.itemId,1},getCanBuyNum=function()return 0 end}end a.proxy.currentItem=a.currentItem a:init()end if g.mainData and g.mainData.shopGoldData and g.mainData.shopGoldData.shopItemsMap and next(g.mainData.shopGoldData.shopItemsMap)~=nil then d()else a.proxy:checkDataAvialable(function(...)d()end)end end
function _addNoter(a)if not hasNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)then regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a._update,a)end regNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a._refresh,a)end
function _removeNoter(a)if hasNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)then removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)end removeNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a)end
_B(_M,"init",1550)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_Shop_use"a.label_title=a.panel:getUIByName"Label_title"a.label_name=a.panel:getUIByName"Label_name"a.label_ownNum=a.panel:getUIByName"Label_ownNum"a.label_num=a.panel:getUIByName"Label_num"a.image_icon=a.panel:getUIByName"Image_icon"a.label_today=a.panel:getUIByName"Label_todayNum"a.label_cost_num=a.panel:getUIByName"Label_costNum"a.img_gold=a.panel:getUIByName"Image_gold"a.bt_use=a.panel:getUIByName"Button_use"a.bt_use:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))a.lab_cost=a.panel:getUIByName"Label_cost"a.lab_cost:setVisible(false)a.label_today:setVisible(false)a.img_gold:setVisible(false)a.label_cost_num:setVisible(false)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(a.panel:getUIByName"Button_reduce",a.panel:getUIByName"Button_add",nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)local b=function(b)a:setPriceStatus(b)end a._pageNavigator:addPageChangeCb(b)a:setOutSideClose(true)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function initPanelData(a)if a.icon==nil then a.icon=g.priceIconFactory_TM:createIconByTable(a.currentItem.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,true)a.image_icon:addChild(a.icon)else a.icon:removeFromParentAndCleanup(true)a.icon=nil a:initPanelData()return end a:_updateHasNum()local b=a:hasItemNum()a._pageNavigator:regPageInfo(b>0 and b or 1,1)a._pageNavigator:setCurrentPage(1)a:setPriceStatus(1)end
_BT(_M,"hasItemNum",2008)
_B(_M,"_updateHasNum",6101,"createTabEvent",6392,"createTabSound",5388,"min",2338)
function max(a)local b=a:hasItemNum()a._pageNavigator:setCurrentPage(b>0 and b or 1)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
function addTen(a)local b=a._pageNavigator:getCurrentPage()+10 if b>=a:hasItemNum()then b=a:hasItemNum()end a._pageNavigator:setCurrentPage(b)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
function reduceTen(a)local b=a._pageNavigator:getCurrentPage()-10 if b<=1 then b=1 end a._pageNavigator:setCurrentPage(b)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
function setPriceStatus(a,b)if b>=a:hasItemNum()then b=a:hasItemNum()end a.label_num:setText(b)end
function use(a)local b=tonumber(a:hasItemNum())or 0 if b<=0 then g.alertSuspend:showAlert(lang"arm_advance_less_items")return end local c=tonumber(a._pageNavigator:getCurrentPage())or 1 if c>b then c=b end if c<1 then c=1 end a:bath_use(c)end
_BT(_M,"bath_use",6709)
_B(_M,"dispose",3470)
_BT(_M,"getName",370)
function reOpen(a,b)if type(b)=="table"and b.id then a.itemId=b.id end local c=(g.mainData_TM and g.mainData_TM.shopGoldData and g.mainData_TM.shopGoldData.shopItemsMap)or(g.mainData and g.mainData.shopGoldData and g.mainData.shopGoldData.shopItemsMap)a.currentItem=nil if c then for d,e in pairs(c)do if e.itemData and e.itemData.templateId==a.itemId then a.currentItem=e break end end end if not a.currentItem then local f=g.itemFactory_TM:getRecord(a.itemId)a.currentItem={item_type=g.priceTypeConst.ITEM,itemData={templateId=a.itemId,dbItem=f},dbShopItem={item_id_num={{g.priceTypeConst.ITEM,a.itemId,1}},ware_limit={}},rewardFormat={g.priceTypeConst.ITEM,a.itemId,1},getCanBuyNum=function()return 0 end}end a.proxy.currentItem=a.currentItem a:initPanelData()end
if not _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_shop_components_shopBuyUse_BuyItemUsePanel_lua then _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_shop_components_shopBuyUse_BuyItemUsePanel_lua=true function _update(a)a:_updateHasNum()if a._isBuy==true and not a._hasUsed then local b=a._targetUseNum or a._pageNavigator:getCurrentPage()if a:hasItemNum()>=b and b>0 then a._hasUsed=true a._isBuy=false a:bath_use(b)end end end function _refresh(a,b)local c=b and b.data and b.data.ret if c=="auto"or c=="check"then a._isBuy=false a._hasUsed=false g.alertSuspend:showAlert(lang"shop_base_view_goods_timeout")a:close()return end AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)a:_updateHasNum()if a._isBuy and not a._hasUsed then local d=a._targetUseNum or a._pageNavigator:getCurrentPage()if a:hasItemNum()>=d and d>0 then a._hasUsed=true a._isBuy=false a:bath_use(d)end end end local b=reOpen function reOpen(a,c)a._isBuy=false a._hasUsed=false a._targetUseNum=nil return b(a,c)end end end end,true)
_R("game/game_TM/modules_TM/shop/components/shopCell/ShopItemUI",function(...) module(...,_SU"BaseListViewCell",_PS)
ShopItemIcon=require("game.game_TM.struct_TM.itemIcon.ShopItemIcon")
_B(_M,"createInstance",239,"ctor",8218,"createTabEvent",4186,"createTabSound",3339)
_BT(_M,"_addNoter",3451,"_removeNoter",5037,"_updateCell",8135)
_B(_M,"_updateHeroCell",4055)
_BT(_M,"_updateHasNum",8269)
function selected(a)
if not a._data:checkMoney(1)then
if a._data.dbShopId==g.shopConst.SHOP_TYPE_QUSHUIYAN then
g.alertSuspend:showAlert(lang("translate_1013"))
return
end
return
end
if g.mainData_TM.bagData:bagIsFullByBagReward({a._data.rewardFormat})then return end
a:_nextGuideStep()
a.callBack(a._data)
end
_B(_M,"setCallBack",573,"setData",3419,"clearData",779,"createArmature",5072,"addArmature",7434,"removeArmature",2235,"addIcon",6149)
_BT(_M,"getTip",7998)
_B(_M,"checkShopType",6746)
function checkOnFormation(a)
local b=a._data.item_type
local c
if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]
if g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
c=g.databaseManager_TM.heroFragmentInfoReader:getRowById(d).composit_hero_id
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET then
c=d
return g.mainData_TM.heroFormationData:isHaveItem(c)
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
c=g.databaseManager.petFragmentInfoReader:getRowById(d).composit_id
return g.mainData_TM.heroFormationData:isHaveItem(c)
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
c=d
local e=g.mainData_TM.heroFormationData:getGodAnimalData()
if e and next(e)then
for f,h in pairs(e)do
if h["dbItem"]["id"]==c then
return true
end
end
end
return false
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
c=g.databaseManager.godAnimalFragmentInfoReader:getRowById(d).composit_id
local i=g.mainData_TM.heroFormationData:getGodAnimalData()
if i and next(i)then
for j,k in pairs(i)do
if k["dbItem"]["id"]==c then
return true
end
end
end
return false
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_BROCHURE then
c=d
return g.mainData_TM.heroFormationData:isHaveBrochure(c)
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
c=g.databaseManager.brochureFragmentInfoReader:getRowById(d).composit_id
return g.mainData_TM.heroFormationData:isHaveBrochure(c)
else
return false
end
elseif b==g.priceTypeConst.HERO then
c=a._data.rewardFormat[2]
end
return g.mainData_TM.heroFormationData:isHaveHero(c)
end
function checkJiBan(a)
local b=a._data.item_type
local c
if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]
if g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
c=g.databaseManager.heroFragmentInfoReader:getRowById(d).composit_hero_id
return g.mainData_TM.heroFormationData:isUnionNeedHero(c)
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
c=g.databaseManager.treasureFragmentInfoReader:getRowById(d).composit_id
return g.mainData_TM.heroFormationData:isUnionNeedArm(c)
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASURE then
return g.mainData_TM.heroFormationData:isUnionNeedArm(c)
else
return false
end
elseif b==g.priceTypeConst.HERO then
c=a._data.rewardFormat[2]
return g.mainData_TM.heroFormationData:isUnionNeedHero(c)
end
end
function checkNeed(a)
local b=a._data.item_type
if b==g.priceTypeConst.ITEM then
local c=a._data.rewardFormat[2]
if g.itemFactory_TM:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND then
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(c)
elseif g.itemFactory_TM:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
local d=g.itemFactory_TM:getRecord(c).composit_id
return g.mainData.heroLegendBookData:isDireNeedHeroLegend(d)
end
end
return false
end
function checkProtected(a)
local b=a._data.item_type
if b==g.priceTypeConst.ITEM then
local c=a._data.rewardFormat[2]
if g.itemFactory_TM:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
return g.mainData_TM.heroFormationData:checkHasProtectionUnion(c)
elseif g.itemFactory_TM:getItemTypeByTid(c)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
local d=g.databaseManager.godAnimalFragmentInfoReader:getRowById(c).composit_id
return g.mainData_TM.heroFormationData:checkHasProtectionUnion(d)
end
end
return false
end
function checkAwake(a)
local b=a._data.item_type
local c
if b==g.priceTypeConst.ITEM then
local d=a._data.rewardFormat[2]
if g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
c=g.databaseManager.awakeFragmentInfoReader:getRowById(d).composit_id
elseif g.itemFactory_TM:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_AWAKE then
c=d
end
return g.mainData_TM.heroFormationData:isNeedAwake(c)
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
local c=g.shopManager_TM:findDBShopConfigById(a._data.dbShopId)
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
a.panel_noMore:setVisible(true)
if a.icon then
a.icon:setTipsVisible(false)
end
end
end
end
_B(_M,"setBuyLimitStatus",7534,"checkBuy",7363,"dispose",1655,"_nextGuideStep",2426,"regNextGuideCb",561,"getGuideBtn",2573) end)
_R("game/game_TM/modules_TM/shop/goldShop/GoldShopView",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopView"),_PS)
GoldShopProxy=_RT"shop.goldShop.GoldShopProxy"
_B(_M,"ctor",6113,"_addNoter",4058,"_removeNoter",3169)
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
a.Image_weekreward_red:setVisible(false)
a.Button_week_reward=a.panel:getUIByName("Button_week_reward")
a.bt_shop:setTag(g.shopConst.BT_SHOP)
a.bt_reward:setTag(g.shopConst.BT_REWARD)
a.Button_week_reward:setTag(g.shopConst.BT_WEEK)
a.Button_week_reward:setTitleText(lang("translate_2867"))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initButtons",8278)
function onBtnCallback(a,b)
a.img_talk:setVisible(false)
if b==g.shopConst.BT_SHOP then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_SHOP))
a:_startMotion(a._listViewAdapter)
a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},nil,true)
a.lb_talk:setText(a._shopConfig.talk)
a.img_title:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,a._shopConfig.title_word))
a:_initButtonQuickBuy()
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
a:openRewardTip()
elseif b==g.shopConst.BT_WEEK then
a.weekFlag=false
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_WEEK))
a:_startMotion(a._listViewAdapter)
a.bt_quickBuy:setVisible(false)
a.lb_talk:setText(lang("translate_2868"))
a.img_title:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,"public_word_shizhuangshangdian"))
a._resourcesUI:regInfo({g.priceTypeConst.SKINCOIN_PURPLE,g.priceTypeConst.SKINCOIN_ORANGE,g.priceTypeConst.SKINCOIN_RED,g.priceTypeConst.SKINCOIN_GOLD,g.priceTypeConst.SKINCOIN_DARKGOLD},nil,true)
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
_B(_M,"listViewDelay",815,"_buy",7849,"_freshShopList",7046,"onCommonQuickBuy",5048)
_BT(_M,"_shopSelect",5065)
_B(_M,"dispose",1024) end)
_R("game/game_TM/modules_TM/shop/towerShop/TowerShopProxy",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopProxy"),_PS)_ins=nil
_B(_M,"ins",951,"getOpenSwitchEnums",37)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_TOWER
a.bindableData=g.mainData_TM.shopTowerData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end
_B(_M,"getGoodItemsByType",4808) end)
_R("game/game_TM/modules_TM/shop/towerShop/TowerShopView",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopView"),_PS)
TowerShopProxy=_RT"shop.towerShop.TowerShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.shengpin=true
a.equip=true
a.peishi=true
a.baowu=true
a.shenbing=true
a.proxy=TowerShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)
a:init()
end)
end
_BT(_M,"_addNoter",4059,"_removeNoter",3170)
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_timeMachine_Shop_Panel_equip")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.bt_shengpin=a.panel:getUIByName("Button_shengpin")
a.bt_equip=a.panel:getUIByName("Button_equip")
a.bt_peishi=a.panel:getUIByName("Button_peishi")
a.bt_baowu=a.panel:getUIByName("Button_baowu")
a.bt_shenbing=a.panel:getUIByName("Button_shenbing")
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
a.listview_shengpin=a.panel:getUIByName("ListView_shengpin")
a.listview_equip=a.panel:getUIByName("ListView_equip")
a.listview_peishi=a.panel:getUIByName("ListView_peishi")
a.listview_baowu=a.panel:getUIByName("ListView_baowu")
a.listview_shenbing=a.panel:getUIByName("ListView_shenbing")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.bt_shop:setTag(g.shopConst_TM.BT_SHOP)
a.bt_reward:setTag(g.shopConst_TM.BT_REWARD)
a.bt_shengpin:setTag(g.shopConst_TM.BT_REWARD)
a.bt_equip:setTag(g.shopConst_TM.BT_REWARD)
a.bt_peishi:setTag(g.shopConst_TM.BT_REWARD)
a.bt_baowu:setTag(g.shopConst_TM.BT_REWARD)
a.bt_shenbing:setTag(g.shopConst_TM.BT_REWARD)
a:addChild(a.panel)
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initRefresh",7102,"createTabEvent",6579,"createTabSound",5101)
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_shop]=function()a:onBtnCallback(g.shopConst_TM.BT_SHOP)end
b[a.bt_reward]=function()
a:onBtnCallback(g.shopConst_TM.BT_REWARD)
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()
end
b[a.bt_shengpin]=function()a:onBtnCallback(g.shopConst_TM.BTN_SHENGPIN)end
b[a.bt_equip]=function()a:onBtnCallback(g.shopConst_TM.BTN_EQUIP)end
b[a.bt_peishi]=function()a:onBtnCallback(g.shopConst_TM.BTN_PEISHI)end
b[a.bt_baowu]=function()a:onBtnCallback(g.shopConst_TM.BTN_BAOWU)end
b[a.bt_shenbing]=function()a:onBtnCallback(g.shopConst_TM.BTN_SHENBIN)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_shop)
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.listview_shengpin:setVisible(false)
a.listview_equip:setVisible(false)
a.listview_peishi:setVisible(false)
a.listview_baowu:setVisible(false)
a.listview_shenbing:setVisible(false)
end
_BT(_M,"listViewDelay",4035)
function onBtnCallback(a,b)
if a.shopFlag==true and b==g.shopConst_TM.BT_SHOP then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
a:_startMotion(a._listViewAdapter)
elseif a.rewardFlag==true and b==g.shopConst_TM.BT_REWARD then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
elseif a.shengpin==true and b==g.shopConst_TM.BTN_SHENGPIN then
a.shengpin=false
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENGPIN))
a:_startMotion(a._listViewAdapterShengpin)
elseif a.equip==true and b==g.shopConst_TM.BTN_EQUIP then
a.equip=false
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_EQUIP))
a:_startMotion(a._listViewAdapterEquip)
elseif a.peishi==true and b==g.shopConst_TM.BTN_PEISHI then
a.peishi=false
a._listViewAdapterPeishi:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_PEISHI))
a:_startMotion(a._listViewAdapterPeishi)
elseif a.baowu==true and b==g.shopConst_TM.BTN_BAOWU then
a.baowu=false
a._listViewAdapterBaowu:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_BAOWU))
a:_startMotion(a._listViewAdapterBaowu)
elseif a.shenbing==true and b==g.shopConst_TM.BTN_SHENBIN then
a.shenbing=false
a._listViewAdapterShenbin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENBIN))
a:_startMotion(a._listViewAdapterShenbin)
end
a.listview:setVisible(false)
a.listview_reward:setVisible(false)
a.listview_shengpin:setVisible(false)
a.listview_equip:setVisible(false)
a.listview_peishi:setVisible(false)
a.listview_baowu:setVisible(false)
a.listview_shenbing:setVisible(false)
if b==g.shopConst_TM.BT_SHOP then
a.listview:setVisible(true)
elseif b==g.shopConst_TM.BT_REWARD then
a.listview_reward:setVisible(true)
elseif b==g.shopConst_TM.BTN_SHENGPIN then
a.listview_shengpin:setVisible(true)
elseif b==g.shopConst_TM.BTN_EQUIP then
a.listview_equip:setVisible(true)
elseif b==g.shopConst_TM.BTN_PEISHI then
a.listview_peishi:setVisible(true)
elseif b==g.shopConst_TM.BTN_BAOWU then
a.listview_baowu:setVisible(true)
elseif b==g.shopConst_TM.BTN_SHENBIN then
a.listview_shenbing:setVisible(true)
end
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,121,2,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater1,a)
a._listViewAdapterReward=ListViewWithBaseCellAdapter:new()
a._listViewAdapterReward:regUI(a.listview_reward,nil,121,2,2,472,0)
a._listViewAdapterReward:regCellCreater(a.cellCreater2,a)
a._listViewAdapterShengpin=ListViewWithBaseCellAdapter:new()
a._listViewAdapterShengpin:regUI(a.listview_shengpin,nil,121,2,2,472,0)
a._listViewAdapterShengpin:regCellCreater(a.cellCreater3,a)
a._listViewAdapterEquip=ListViewWithBaseCellAdapter:new()
a._listViewAdapterEquip:regUI(a.listview_equip,nil,121,2,2,472,0)
a._listViewAdapterEquip:regCellCreater(a.cellCreater4,a)
a._listViewAdapterPeishi=ListViewWithBaseCellAdapter:new()
a._listViewAdapterPeishi:regUI(a.listview_peishi,nil,121,2,2,472,0)
a._listViewAdapterPeishi:regCellCreater(a.cellCreater5,a)
a._listViewAdapterBaowu=ListViewWithBaseCellAdapter:new()
a._listViewAdapterBaowu:regUI(a.listview_baowu,nil,121,2,2,472,0)
a._listViewAdapterBaowu:regCellCreater(a.cellCreater6,a)
a._listViewAdapterShenbin=ListViewWithBaseCellAdapter:new()
a._listViewAdapterShenbin:regUI(a.listview_shenbing,nil,121,2,2,472,0)
a._listViewAdapterShenbin:regCellCreater(a.cellCreater7,a)
end
_B(_M,"cellCreater1",5484,"cellCreater2",5487)
function cellCreater3(a,b,c)
local d=a._listViewAdapterShengpin:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater4(a,b,c)
local d=a._listViewAdapterEquip:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater5(a,b,c)
local d=a._listViewAdapterPeishi:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater6(a,b,c)
local d=a._listViewAdapterBaowu:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater7(a,b,c)
local d=a._listViewAdapterShenbin:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function listview_update(a)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENGPIN))
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_EQUIP))
a._listViewAdapterPeishi:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_PEISHI))
a._listViewAdapterBaowu:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_BAOWU))
a._listViewAdapterShenbin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENBIN))
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
local b=a.tabButtons.currentBtn:getTag()
if b==g.shopConst_TM.BT_SHOP then
a:_startMotion(a._listViewAdapter)
elseif b==g.shopConst_TM.BT_REWARD then
a:_startMotion(a._listViewAdapterReward)
elseif b==g.shopConst_TM.BTN_SHENGPIN then
a:_startMotion(a._listViewAdapterShengpin)
elseif b==g.shopConst_TM.BTN_EQUIP then
a:_startMotion(a._listViewAdapterEquip)
elseif b==g.shopConst_TM.BTN_PEISHI then
a:_startMotion(a._listViewAdapterPeishi)
elseif b==g.shopConst_TM.BTN_BAOWU then
a:_startMotion(a._listViewAdapterBaowu)
elseif b==g.shopConst_TM.BTN_SHENBIN then
a:_startMotion(a._listViewAdapterShenbin)
end
end
_BT(_M,"_refresh",7291)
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
g.rewardManager_TM:addRewardByFixSingleData(e,false)
if a.currentSelect.rewardFormat[1]~=g.priceTypeConst.ITEM and a.currentSelect.rewardFormat[1]~=g.priceTypeConst.HERO then
local f=a.tabButtons.currentBtn:getTag()
if f==g.shopConst_TM.BT_SHOP then
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
elseif f==g.shopConst_TM.BT_REWARD then
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
elseif f==g.shopConst_TM.BTN_SHENGPIN then
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENGPIN))
elseif f==g.shopConst_TM.BTN_EQUIP then
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_EQUIP))
elseif f==g.shopConst_TM.BTN_PEISHI then
a._listViewAdapterPeishi:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_PEISHI))
elseif f==g.shopConst_TM.BTN_BAOWU then
a._listViewAdapterBaowu:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_BAOWU))
elseif f==g.shopConst_TM.BTN_SHENBIN then
a._listViewAdapterShenbin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHENBIN))
end
end
a:checkRedPoint()
end
_B(_M,"dispose",7379) end)
_R("game/game_TM/modules_TM/shop/treasureShop/TreasureShopBuyPanel",function(...) module(...,seeall("game.game_TM.modules_TM.shop.components.shopBuy.ShopBuyPanel"),_PS)
TreasureShopProxy=_RT"shop.treasureShop.TreasureShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=TreasureShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst_TM.treasureShopBuyPanel end end)
_R("game/game_TM/modules_TM/shop/treasureShop/TreasureShopPanel",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopPanel"),_PS)
TreasureShopView=_RT"shop.treasureShop.TreasureShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=TreasureShopView:new({closeCb=function()a:close()sendNotification(g.noteConst_TM.TOWER_SHOP_CLOSE)end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst_TM.treasureShopPanel end end)
_R("game/game_TM/modules_TM/shop/treasureShop/TreasureShopProxy",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopProxy"),_PS)_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData_TM.userdata,g.mainData_TM.shopTreasureData}end
_B(_M,"getOpenSwitchEnums",37)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst_TM.SHOP_TYPE_TREASURE
a.bindableData=g.mainData_TM.shopTreasureData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end
_B(_M,"getGoodItemsByType",4808) end)
_R("game/game_TM/modules_TM/shop/treasureShop/TreasureShopView",function(...) module(...,seeall("game.game_TM.modules_TM.shop.BaseShopView"),_PS)
TreasureShopProxy=_RT"shop.treasureShop.TreasureShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.shengpin=true
a.equip=true
a.peishi=true
a.baowu=true
a.shenbing=true
a.proxy=TreasureShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)
a:init()
end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst_TM.NOTE_SHOP_TREASURE_BUY,a._buy,a)
regNotification(g.shopConst_TM.NOTE_SHOP_TREASURE_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst_TM.NOTE_SHOP_TREASURE_BUY,a)
removeNotification(g.shopConst_TM.NOTE_SHOP_TREASURE_REFRESH,a)
end
addIcon=function(a)
local b=a._data.rewardFormat
local c=clone(b)
if b[1]==g.priceTypeConst.ITEM and g.itemFactory_TM:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE then
local d=g.databaseManager_TM.wareHouseInfoReader:getRowById(b[2])
c[2]=d.meaning_id[1][2]
end
if a.icon==nil then
a.icon=_RS("itemIcon.ShopItemIcon"):new()
a.icon:setIconInfoByTb(c,a:getTip())
a.img_slot:addChild(a.icon)
else
a.icon:setIconInfoByTb(c,a:getTip())
end
a:addArmature()
end
_updateCell=function(a,b)
local c=b.data.send_data
if a._data.itemData==nil then return end
local d=c["modfiy"][a._data.itemData.tempItemType]
local e=c["add"][a._data.itemData.tempItemType]
if e then
if e[a._data.itemData.templateId]==nil then
return
end
elseif d then
if d[a._data.itemData.templateId]==nil then
return
end
else
return
end
if a.icon then
local f=a._data.rewardFormat
local h=clone(f)
if f[1]==g.priceTypeConst.ITEM and g.itemFactory_TM:getItemTypeByTid(f[2])==g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE then
local i=g.databaseManager_TM.wareHouseInfoReader:getRowById(f[2])
h[2]=i.meaning_id[1][2]
end
a.icon:setIconInfoByTb(h,a:getTip())
end
a:setBuyTimesStatus()
a:setBuyLimitStatus()
if a._data.item_type==g.priceTypeConst.ITEM then
if a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
a.lb_own:setVisible(true)
a.lb_own:setText(string.format("(%s/%s)",g.mainData_TM.bagData:getNumByTempId(a._data.itemData.templateId),a._data.fragmentCount))
end
end
a.lb_coinNum:setText(a._data.price1)
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_timeMachine_Shop_Panel_equip")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.bt_shengpin=a.panel:getUIByName("Button_shengpin")
a.bt_shengpin:setTitleText(lang("translate_4342"))
a.bt_equip=a.panel:getUIByName("Button_equip")
a.bt_equip:setTitleText(lang("translate_4343"))
a.bt_peishi=a.panel:getUIByName("Button_peishi")
a.bt_baowu=a.panel:getUIByName("Button_baowu")
a.bt_shenbing=a.panel:getUIByName("Button_shenbing")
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
a.listview_shengpin=a.panel:getUIByName("ListView_shengpin")
a.listview_equip=a.panel:getUIByName("ListView_equip")
a.listview_peishi=a.panel:getUIByName("ListView_peishi")
a.listview_baowu=a.panel:getUIByName("ListView_baowu")
a.listview_shenbing=a.panel:getUIByName("ListView_shenbing")
a.imgTips=a.panel:getUIByName("Image_tips")
a.imgTips:setVisible(true)
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.bt_shop:setTag(g.shopConst_TM.BT_SHOP)
a.bt_reward:setTag(g.shopConst_TM.BT_REWARD)
a.bt_shengpin:setTag(g.shopConst_TM.BTN_SHIZHUANG)
a.bt_equip:setTag(g.shopConst_TM.BTN_GAOJI)
a:addChild(a.panel)
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initRefresh",7102,"createTabEvent",6579,"createTabSound",5101)
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_shop]=function()a:onBtnCallback(g.shopConst_TM.BT_SHOP)end
b[a.bt_reward]=function()
a:onBtnCallback(g.shopConst_TM.BT_REWARD)
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()
end
b[a.bt_shengpin]=function()a:onBtnCallback(g.shopConst_TM.BTN_SHIZHUANG)end
b[a.bt_equip]=function()a:onBtnCallback(g.shopConst_TM.BTN_GAOJI)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setBtnList({a.bt_shop,a.bt_shengpin,a.bt_equip,a.bt_peishi,a.bt_baowu,a.bt_shenbing,a.bt_reward})
a.tabButtons:setBtnVisible({false,false,false,true,true,true,true})
a.tabButtons:setDefaultSelect(a.bt_shop)
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.listview_shengpin:setVisible(false)
a.listview_equip:setVisible(false)
a.listview_peishi:setVisible(false)
a.listview_baowu:setVisible(false)
a.listview_shenbing:setVisible(false)
end
_BT(_M,"listViewDelay",4035)
function onBtnCallback(a,b)
if a.shopFlag==true and b==g.shopConst_TM.BT_SHOP then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
a:_startMotion(a._listViewAdapter)
elseif a.rewardFlag==true and b==g.shopConst_TM.BT_REWARD then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
elseif a.shengpin==true and b==g.shopConst_TM.BTN_SHIZHUANG then
a.shengpin=false
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHIZHUANG))
a:_startMotion(a._listViewAdapterShengpin)
elseif a.equip==true and b==g.shopConst_TM.BTN_GAOJI then
a.equip=false
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_GAOJI))
a:_startMotion(a._listViewAdapterEquip)
end
a.listview:setVisible(false)
a.listview_reward:setVisible(false)
a.listview_shengpin:setVisible(false)
a.listview_equip:setVisible(false)
a.listview_peishi:setVisible(false)
a.listview_baowu:setVisible(false)
a.listview_shenbing:setVisible(false)
if b==g.shopConst_TM.BT_SHOP then
a.listview:setVisible(true)
elseif b==g.shopConst_TM.BT_REWARD then
a.listview_reward:setVisible(true)
elseif b==g.shopConst_TM.BTN_SHIZHUANG then
a.listview_shengpin:setVisible(true)
elseif b==g.shopConst_TM.BTN_GAOJI then
a.listview_equip:setVisible(true)
end
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,121,2,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater1,a)
a._listViewAdapterReward=ListViewWithBaseCellAdapter:new()
a._listViewAdapterReward:regUI(a.listview_reward,nil,121,2,2,472,0)
a._listViewAdapterReward:regCellCreater(a.cellCreater2,a)
a._listViewAdapterShengpin=ListViewWithBaseCellAdapter:new()
a._listViewAdapterShengpin:regUI(a.listview_shengpin,nil,121,2,2,472,0)
a._listViewAdapterShengpin:regCellCreater(a.cellCreater3,a)
a._listViewAdapterEquip=ListViewWithBaseCellAdapter:new()
a._listViewAdapterEquip:regUI(a.listview_equip,nil,121,2,2,472,0)
a._listViewAdapterEquip:regCellCreater(a.cellCreater4,a)
end
function cellCreater1(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater2(a,b,c)
local d=a._listViewAdapterReward:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater3(a,b,c)
local d=a._listViewAdapterShengpin:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater4(a,b,c)
local d=a._listViewAdapterEquip:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater5(a,b,c)
local d=a._listViewAdapterPeishi:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater6(a,b,c)
local d=a._listViewAdapterBaowu:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater7(a,b,c)
local d=a._listViewAdapterShenbin:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d.addIcon=a.addIcon
d._updateCell=a._updateCell
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function listview_update(a)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHIZHUANG))
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_GAOJI))
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
local b=a.tabButtons.currentBtn:getTag()
if b==g.shopConst_TM.BT_SHOP then
a:_startMotion(a._listViewAdapter)
elseif b==g.shopConst_TM.BT_REWARD then
a:_startMotion(a._listViewAdapterReward)
elseif b==g.shopConst_TM.BTN_SHIZHUANG then
a:_startMotion(a._listViewAdapterShengpin)
elseif b==g.shopConst_TM.BTN_GAOJI then
a:_startMotion(a._listViewAdapterEquip)
end
end
_BT(_M,"_refresh",7291)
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
g.rewardListInfoManager_TM:showInfo({e},nil,g.rewardListInfoManager_TM.xinxianying)
g.rewardManager_TM:addRewardByFixSingleData(e,false)
if a.currentSelect.rewardFormat[1]~=g.priceTypeConst.ITEM and a.currentSelect.rewardFormat[1]~=g.priceTypeConst.HERO then
local f=a.tabButtons.currentBtn:getTag()
if f==g.shopConst_TM.BT_SHOP then
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
elseif f==g.shopConst_TM.BT_REWARD then
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
elseif f==g.shopConst_TM.BTN_SHIZHUANG then
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHIZHUANG))
elseif f==g.shopConst_TM.BTN_GAOJI then
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_GAOJI))
end
end
a:checkRedPoint()
end
_B(_M,"dispose",7379)
function onCommonQuickBuy(a)
local b=a.tabButtons.currentBtn:getTag()
if b==g.shopConst_TM.BT_SHOP then
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.GOODSITEM))
elseif b==g.shopConst_TM.BT_REWARD then
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
elseif b==g.shopConst_TM.BTN_SHIZHUANG then
a._listViewAdapterShengpin:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_SHIZHUANG))
elseif b==g.shopConst_TM.BTN_GAOJI then
a._listViewAdapterEquip:resetData(a.proxy:getGoodItemsByType(g.shopConst_TM.BTN_GAOJI))
end
end end)
