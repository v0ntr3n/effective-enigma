local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _RS=_P.rs local _RC=_P.rc
_R("game/struct/town/BaseBuildingDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
b_name=nil
upgradeId=nil
position=nil
description=nil
upDescription=nil
levelLimit=nil
mainBaseLevelLimit=nil
function ctor(a)
a.upgradeId=nil
a.description=nil
a.upDescription=nil
a.levelLimit=nil
a.mainBaseLevelLimit=nil
a.b_name=nil
a.isAbleDestory=nil
a.isAbleUpgrade=nil
a._buildingNumMap=nil
end
function setID(a,b,c)
a.id=b
a.b_name=c.name
a.description=c.brief
a.upgradeId=c.cost_id
a.buildCost=c.build_cost
a.isAbleDestory=c.is_able_destory
a.upDescription=c.upgrade_brief
a._buildingNumMap=c.building_number
a.levelLimit=c.lv_require or 0
a.mainBaseLevelLimit=c.hall_lv_require or 0
if c.is_able_upgrade==1 then
a.isAbleUpgrade=true
else
a.isAbleUpgrade=false
end
end
function getCanBuildNumByLevel(a,b)
local c=0
for d,e in ipairs(a._buildingNumMap)do
if b<e[1]then return c end
c=e[2]
end
return c
end
function getNextBuildLevel(a,b)
local c=nil
for d,e in ipairs(a._buildingNumMap)do
if b<e[1]then return e[1]end
end
return c
end end)
_R("game/struct/town/BaseTownDto",function(...) module(...,seeall("lib.Class"),_PS)
BuildingUpgradeDto=_RS"town.BuildingUpgradeDto"
BuildingUIDto=_RS"town.BuildingUIDto"
TownConst=_RC"TownConst"
MainBaseDto=_RS"town.MainBaseDto"
WorkShopDto=_RS"town.WorkShopDto"
TrainingSiteDto=_RS"town.TrainingSiteDto"
TownCommonBuildingDto=_RS"town.TownCommonBuildingDto"
MarketDto=_RS"town.MarketDto"
SmithyDto=_RS"town.SmithyDto"
BaseBuildingDto=_RS"town.BaseBuildingDto"
uid=nil
bid=nil
tid=nil
type=nil
id=nil
name=nil
baseInfo=nil
upgradeInfo=nil
uiInfo=nil
otherInfo=nil
_level=nil
nextCanUpgradeTime=nil
buildTime=nil
function new(a,b,c)
if b==nil then Logger.showFatal("buildingType不能为nil")end
c=c or 1
return super.new(a,b,c)
end
function ctor(a,b,c)
a.id=c or 1
a.uid=nil
a.buildTime=nil
a.type=b
a.baseInfo=nil
a.upgradeInfo=nil
a.uiInfo=nil
a.otherInfo=nil
a.tid=nil
a._level=nil
a.nextCanUpgradeTime=0
local d=a:_initBaseInfo()
a:_initUpgradeInfo()
a.upgradeInfo:setBuildSpend(d["build_cost"],d["build_time"],d["build_item"])
end
function getLessSpeedTime(a)
local b=a.nextCanUpgradeTime-g.timeManager:getServerTime()
if b<0 then b=0 end
return b
end
function getForceSpeedGold(a)
local b=a.nextCanUpgradeTime-g.timeManager:getServerTime()
if b<0 then return 0 end
return math.ceil(g.databaseManager.castleReader:getBuyUpgradeBase()+b*g.databaseManager.castleReader:getBuyUpgradeTimeFactor()/10000)
end
function _initBaseInfo(a)
local b={}
b[TownConst.BUILDING_TYPE_MAINBASE]={info=MainBaseDto:new(),tid=TownConst.BUILDING_FID_MAINBASE}
b[TownConst.BUILDING_TYPE_SMITHY]={info=SmithyDto:new(),tid=TownConst.BUILDING_FID_SMITHY}
b[TownConst.BUILDING_TYPE_REFINING]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_REFINING}
b[TownConst.BUILDING_TYPE_DEFENCE]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_DEFENCE}
b[TownConst.BUILDING_TYPE_TRAINNING_SITE]={info=TrainingSiteDto:new(),tid=TownConst.BUILDING_FID_TRAINNING_SITE}
b[TownConst.BUILDING_TYPE_WORKSHOP]={info=WorkShopDto:new(),tid=TownConst.BUILDING_FID_WORKSHOP}
b[TownConst.BUILDING_TYPE_MARKET]={info=MarketDto:new(),tid=TownConst.BUILDING_FID_MARKET}
b[TownConst.BUILDING_TYPE_INHABIT]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_INHABIT}
b[TownConst.BUILDING_TYPE_WALL]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_WALL}
b[TownConst.BUILDING_TYPE_TREE]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_TREE}
b[TownConst.BUILDING_TYPE_GRASS]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_GRASS}
b[TownConst.BUILDING_TYPE_FLOWER]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_FLOWER}
b[TownConst.BUILDING_TYPE_PEACH_ORCHARD]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_PEACH_ORCHARD}
b[TownConst.BUILDING_TYPE_CELEBRITY]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_CELEBRITY}
b[TownConst.BUILDING_TYPE_TAVERN]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_TAVERN}
b[TownConst.BUILDING_TYPE_ARENA]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_ARENA}
b[TownConst.BUILDING_TYPE_TRADE]={info=BaseBuildingDto:new(),tid=TownConst.BUILDING_FID_TRADE}
local c=b[a.type]
if c then
a.baseInfo=c.info
a.tid=c.tid
else
Logger.showFatal("没有找到匹配的建筑物Dto类型"..a.type)
end
local d=g.databaseManager.buildingReader:getRowById(a.tid)
a.baseInfo:setID(a.id,d)
a.uiInfo=BuildingUIDto:new()
a.uiInfo:setID(a.tid,d)
return d
end
function _initUpgradeInfo(a)
local b=a.baseInfo.upgradeId
a.upgradeInfo=BuildingUpgradeDto:new()
a.upgradeInfo:setID(b)
end
function getLevel(a)return a._level end
function _resetLastUpgradeTime(a,b)
if b==nil then
a.nextCanUpgradeTime=0
return
end
a.nextCanUpgradeTime=b+a.upgradeInfo.needTimeSecond
end
function setLevel(a,b,c,d)
if b~=nil and a._level~=b then
a._level=b
if a.baseInfo.isAbleUpgrade or b==0 then
a.upgradeInfo:setLevel(a._level)
end
a.uiInfo:setLevel(b)
end
if c~=nil then a:_resetLastUpgradeTime(c)end
if d~=nil then a.nextCanUpgradeTime=d end
end end)
_R("game/struct/town/BuildingUIDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
modName=nil
bigPic=nil
smallPic=nil
gridNum_x=nil
gridNum_y=nil
initGridPos=nil
picOffsetTb={}
_nameTb=nil
_smallPicTb=nil
_bigPicTb=nil
function setID(a,b,c)
if a.id==b then return end
a.id=b
a.initGridPos=c.initial_position or{1,1}
a.gridNum_x=c.area_x or 4
a.gridNum_y=c.area_y or 4
a.picOffsetTb=c.off_centering or{0,0}
a._nameTb=c.name_group
if#a._nameTb==0 then Logger.showFatal("building表中name_group接口的没有值，id:"..b)end
a._smallPicTb=c.icon_group
if#a._smallPicTb==0 then Logger.showFatal("building表中icon_group接口的没有值，id:"..b)end
a._bigPicTb=c.building_pic
if#a._bigPicTb==0 then Logger.showFatal("building表中building_pic接口的没有值，id:"..b)end
a.modName=c.name
a.name=nil
a.bigPic=nil
a.smallPic=nil
a:setLevel(0)
end
function setLevel(a,b)
local c=nil
local d=a._nameTb
c=d[1][2]
for e,f in ipairs(d)do
if f[1]>b then break end
c=f[2]
end
a.name=c
d=a._bigPicTb
c=d[1][2]
for g,h in ipairs(d)do
if h[1]>b then break end
c=h[2]
end
a.bigPic=c
d=a._smallPicTb
c=d[1][2]
for i,j in ipairs(d)do
if j[1]>b then break end
c=j[2]
end
a.smallPic=c
end end)
_R("game/struct/town/BuildingUpgradeDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
_needTimeSecondTb=nil
_spendCoinTb=nil
_spendGoldTb=nil
_spendStoneTb=nil
_spendTb=nil
_spendItemTb1=nil
_spendItemTb2=nil
_spendItemTb3=nil
_uiIdTb=nil
needTimeSecond=nil
spendCoin=nil
spendGold=nil
spendStone=nil
spendItem1=nil
spendItem2=nil
spendItem3=nil
uiId=nil
_curLv=nil
function setID(a,b)a.id=b return end
function setBuildSpend(a,b,c,d)
a._spendTb_0=b
a._time_0=c
a._item_0=d
end
function setLevel(a,b)
if a._curLv==b then return end
a._curLv=b
if a._curLv==0 then
a._spendTb=a._spendTb_0
a.needTimeSecond=a._time_0
a._spendItemTb=a._item_0
a.spendStone=a:getLevelUpStone()
return
end
if a.id==nil then return end
local c=g.databaseManager.buildingUpgradeReader:getRowById(a.id)
local d=string.format("cost_%d",a._curLv)
a._spendTb=c[d]
a.spendStone=a:getLevelUpStone()
d=string.format("time_%d",a._curLv+1)
a.needTimeSecond=c[d]
if a._curLv==1 then
a.needTimeSecond=a._time_0
end
d=string.format("item_%d",a._curLv)
a._spendItemTb=c[d]
end
function _getSpendPriceByType(a,b)
for c,d in ipairs(a._spendTb)do
if d[1]==b then
return d[2]
end
end
return 0
end
function getFirstPriceTb(a)return a._spendTb[1][1],a._spendTb[1][2]end
function getLevelUpCoin(a)return a:_getSpendPriceByType(g.priceTypeConst.COPPER)end
function getLevelUpStone(a)return a:_getSpendPriceByType(g.priceTypeConst.STONE)end
function getSpendPriceTb(a)return a._spendTb end
function getLevelUpSpendItems(a)return a._spendItemTb or{}end end)
_R("game/struct/town/DefenceDto",function(...) module(...,seeall("game.struct.town.BaseBuildingDto"),_PS)
_M=getfenv(1)
_readerName="defenceReader"
_assignName=true
function setID(a,b)
super.setID(a,b)
local c=g.databaseManager[a._readerName]:getRowById(b)
if a._assignName then
a.name=c.name
end
a.upgradeId=c.upgrade_cost_id
a.type=c.type
end end)
_R("game/struct/town/HandiworkDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
level=nil
icon=nil
produceLevelLimit=nil
isPushInBag=nil
increaseDegree=nil
produceCostTb=nil
produceCD=nil
itemId=nil
_sellPriceBase=nil
_sellPriceProduceLvBase=nil
_goldProducePriceTb=nil
_baseProduceTime=nil
_workshopLvProduceTimeReduce=nil
function ctor(a)
a.id=nil
a.name=nil
a.level=nil
a.icon=nil
a.produceLevelLimit=nil
a.isPushInBag=nil
a.increaseDegree=nil
a.produceCostTb=nil
a.produceCD=nil
a.itemId=nil
a._sellPriceBase=nil
a._sellPriceProduceLvBase=nil
a._goldProducePriceTb=nil
a._baseProduceTime=nil
a._workshopLvProduceTimeReduce=nil
end
function setID(a,b)
local c=g.databaseManager.handiworkReader:getRowById(b)
a.id=c.id
a.name=c.name
a.level=c.articfact_lv
a.icon=c.articfact_pic
a.produceLevelLimit=c.lv_require
a.isPushInBag=c.is_in_bag
a.increaseDegree=c.proficiency
a.produceCostTb=c.produce_cost
a.produceCD=c.commodity_produce_cd
a.itemId=c.item_id
a._sellPriceBase=c.sell_reward
a._sellPriceProduceLvBase=c.produce_lv_multi
a._goldProducePriceTb=c.gold_produce_price
a._baseProduceTime=c.produce_time
a._workshopLvProduceTimeReduce=c.workshop_lv_produce_time_release
end
_B(_M,"getGoldProducePrice",3845)
function caleProduceTime(a,b)
local c=0.5*a._baseProduceTime
local d=a._baseProduceTime-b*a._workshopLvProduceTimeReduce
if d<c then
d=c
end
return d
end
function caleSellPrice(a,b,c)return(a._sellPriceBase+a._sellPriceProduceLvBase*b)*c/10000 end end)
_R("game/struct/town/MainBaseDto",function(...) module(...,seeall("game.struct.town.BaseBuildingDto"),_PS)
levelLimit=nil
levyMaxNum=nil
levyForce_PriceTb=nil
levyCoinReward_base=nil
levyCoinReward_mainBaseLvMulti=nil
levyCoinReward_houseLvMulti=nil
levyCoinReward_multi=nil
levyCD=nil
levyForceMaxNum=nil
plunderMainbaseLvMulti=nil
affairMaxNum=nil
affairRenewTime=nil
affairReNum_levelUp=nil
affairReNum_copySucc=nil
affairReNum_workshopSucc=nil
affairReNum_levySucc=nil
_gainPerMinBase=nil
_gainPerMinMainbaseLvMulti=nil
_gainPerMinHabitantLvMulti=nil
_maxGainBase=nil
_maxGainMainbaseLvMulti=nil
_robLoseMulti=nil
_percentTb=nil
function setID(a,b,c)
super.setID(a,b,c)
local d=g.databaseManager.mainBaseReader:getRowById(1)
a.levyMaxNum=d.impose_limit
a.levyForce_PriceTb=d.force_impose_price
a.levyCoinReward_base=d.impose_base
a.levyCoinReward_mainBaseLvMulti=d.impose_hall_lv_multi
a.levyCoinReward_houseLvMulti=d.impose_grange_lv_multi
a.levyCoinReward_multi=d.impose_multi
a.levyCD=d.impose_cd
a.levyForceMaxNum=d.force_impose_limit
a.plunderMainbaseLvMulti=g.databaseManager.townPlunderReader:getPlunderMainbaseLvMulti()or 0
a.affairMaxNum=d.chore_limit
a.affairRenewTime=d.chore_time
a.affairReNum_levelUp=d.lv_up_chore
a.affairReNum_copySucc=d.copy_chore
a.affairReNum_workshopSucc=d.workshop_chore
a.affairReNum_levySucc=d.impose_chore
a._gainPerMinBase=d.gain_base
a._gainPerMinMainbaseLvMulti=d.gain_hall_lv_multi
a._gainPerMinHabitantLvMulti=d.gain_grange_lv_multi
a._maxGainBase=d.storage_base
a._maxGainMainbaseLvMulti=d.storage_hall_lv_multi
a._robLoseMulti=d.rob_lose/10000
a._percentTb=d.show_storage
end
function caleGainPerMin(a,b,c)
return a._gainPerMinBase+a._gainPerMinMainbaseLvMulti*b+a._gainPerMinHabitantLvMulti*c
end
_B(_M,"getInhabitUpGainNum",49)
function caleMaxGainNum(a,b)return a._maxGainBase+a._maxGainMainbaseLvMulti*b end
function getLevyCoinNum(a,b,c,d)
b=b or 0
c=c or 0
d=d or 0
return(a.levyCoinReward_base+b*(a.levyCoinReward_mainBaseLvMulti-c*a.plunderMainbaseLvMulti)+d*a.levyCoinReward_houseLvMulti)*a.levyCoinReward_multi/10000
end
function getForceLevyPrice(a,b)
local c=a.levyForce_PriceTb
for d,e in ipairs(c)do
if b<e[1]then return e[2]end
end
return 0
end
function getRobLosePercent(a)return a._robLoseMulti end
function getCanGainStonePercent(a)return a._percentTb[1]/100 end
_B(_M,"getStonePicIndexByPercent",4409) end)
_R("game/struct/town/MainBaseOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
AffairDto=_RS"town.AffairDto"
lastLevyTime=nil
levyNum=nil
forceLevyNum=nil
lessAffairNum=nil
lastAffairTime=nil
affairId=nil
curGainNum=nil
lastAccountTime=nil
lastCanGainPercent=nil
function ctor(a)
a.lastLevyTime=0
a.levyNum=0
a.forceLevyNum=0
a.lessAffairNum=0
a.lastAffairTime=0
a.affairDto=nil
a.curGainNum=0
a.lastAccountTime=0
a.lastCanGainPercent=0
end
function setAffairId(a,b)
if b==0 then a.affairDto=nil;return end
if a.affairDto and a.affairDto.id==b then return end
a.affairDto=AffairDto:new()
a.affairDto:setID(b)
end end)
_R("game/struct/town/MarketDto",function(...) module(...,seeall("game.struct.town.BaseBuildingDto"),_PS)
_gainPerMinBase=nil
_gainPerMinMarketLvMulti=nil
_gainPerMinHabitantLvMulti=nil
_maxGainBase=nil
_maxGainMaketLvMulti=nil
_robLoseMulti=nil
_percentTb=nil
function setID(a,b,c)
super.setID(a,b,c)
local d=g.databaseManager.marketReader:getRowById(1)
a._gainPerMinBase=d.gain_base
a._gainPerMinMarketLvMulti=d.gain_market_lv_multi
a._gainPerMinHabitantLvMulti=d.gain_grange_lv_multi
a._maxGainBase=d.storage_base
a._maxGainMaketLvMulti=d.storage_market_lv_multi
a._robLoseMulti=d.rob_lose/10000
a._percentTb=d.show_storage
end
function caleGainPerMin(a,b,c)
return a._gainPerMinBase+a._gainPerMinMarketLvMulti*b+a._gainPerMinHabitantLvMulti*c
end
_B(_M,"getInhabitUpGainNum",49)
function caleMaxGainNum(a,b)return a._maxGainBase+a._maxGainMaketLvMulti*b end
function getRobLosePercent(a)return a._robLoseMulti end
function getCanGainCopperPercent(a)return a._percentTb[1]/100 end
_B(_M,"getCopperPicIndexByPercent",4409) end)
_R("game/struct/town/MarketOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
lastAccountTime=nil
curGainNum=nil
lastCanGainPercent=nil
function ctor(a)
a.lastAccountTime=0
a.curGainNum=0
a.lastCanGainPercent=0
end end)
_R("game/struct/town/SmithyDto",function(...) module(...,seeall("game.struct.town.BaseBuildingDto"),_PS)
_baseForgeCD=nil
_smithyLvCdMulti=nil
_clearCdPriceTb=nil
function setID(a,b,c)
super.setID(a,b,c)
local d=g.databaseManager.smithyReader:getRowById(1)
a._levelUpExpConfigId=d.smithy_use_exp_id
a._baseForgeCD=d.forge_cd
a._smithyLvCdMulti=d.smithy_lv_release_cd
a._clearCdPriceTb=d.smithy_cd_buy_cost
end
_B(_M,"getNextLevelNeedExpById",2043)
function getForgeCdByLevel(a,b)
local c=a._baseForgeCD*(10000-b*a._smithyLvCdMulti)/10000
if c<0 then c=0 end
return c
end
function getClearCdPrice(a,b)
local c=a._clearCdPriceTb
local d=0
for e,f in ipairs(c)do
if f[1]>b then return f[2]end
d=f[2]
end
return d
end end)
_R("game/struct/town/SmithyOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
level=nil
degree=nil
clearCdNum=nil
lastForgeTime=nil
function ctor(a)
super.ctor(a)
a.level=1
a.degree=0
a.clearCdNum=0
a.lastForgeTime=0
end end)
_R("game/struct/town/TownCommonBuildingDto",function(...) module(...,seeall("game.struct.town.DefenceDto"),_PS)
_M=getfenv(1)
_readerName="townCommonReader" end)
_R("game/struct/town/TrainingSiteDto",function(...) module(...,seeall("game.struct.town.BaseBuildingDto"),_PS)
startPos=nil
_buyPosPriceTb=nil
_gainExpSpeedBase=nil
_gainExpSpeedBuildingLvBase=nil
_trainingPriceBase=nil
_trainingPriceHeroLvBase=nil
_gainExpBase=nil
_gainExpBuildingLvBase=nil
_gainExpMulti=nil
function setID(a,b,c)
super.setID(a,b,c)
local d=g.databaseManager.trainingSiteReader:getRowById(1)
a.startPos=d.seat_base
a._buyPosPriceTb=d.buy_seat_price
a._gainExpSpeedBase=d.exp_gain
a._gainExpSpeedBuildingLvBase=d.exp_gain_building_lv
a._trainingPriceBase=d.train_base_price
a._trainingPriceHeroLvBase=d.train_lv_price
a._gainExpBase=d.train_base_exp
a._gainExpBuildingLvBase=d.train_building_lv_exp
a._gainExpMulti=d.exp_multi/10000
end
function getGainExpByNum(a,b,c)
c=c or 1
local d=(a._gainExpBase+a._gainExpBuildingLvBase*b)*a._gainExpMulti
return d*c
end
function getTriningPriceByNum(a,b,c)
c=c or 1
local d=(a._trainingPriceBase+a._trainingPriceHeroLvBase*b)*a._gainExpMulti
return d*c
end
function getBuyPosPriceByNum(a,b)
for c,d in ipairs(a._buyPosPriceTb)do
if d[1]>b then
return d[2]
end
end
return 0
end end)
_R("game/struct/town/WorkShopDto",function(...) module(...,seeall("game.struct.town.BaseBuildingDto"),_PS)
produceMaxNum=nil
produceSellBase=nil
_levelUpExpConfigId=nil
_goldProducePriceTb=nil
freeProduceCd=nil
_baseMaxGain=nil
_maxGainWorkshopMulti=nil
_showNumTb=nil
function setID(a,b,c)
super.setID(a,b,c)
local d=g.databaseManager.workShopReader:getRowById(1)
a.produceMaxNum=d.daily_produce
a.produceSellBase=d.sale_factor
a._levelUpExpConfigId=d.produce_exp_label
a._goldProducePriceTb=d.gold_produce_price
a.freeProduceCd=d.commodity_produce_cd
a._baseMaxGain=d.storage_base
a._maxGainWorkshopMulti=d.storage_workshop_lv_multi
a._showNumTb=d.show_storage
end
_B(_M,"getGoldProducePrice",3845)
function getTotalExpByLevel(a,b)
return g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a._levelUpExpConfigId,b)
end
_B(_M,"getNextLevelNeedExpById",2043)
function getMaxGainNum(a,b)return a._baseMaxGain+b*a._maxGainWorkshopMulti end
function getCanGainItemNum(a,b)return a._showNumTb[1]/10000*a:getMaxGainNum(b)end
function getItemPicIndexByNum(a,b,c)
local d=0
b=b*10000/a:getMaxGainNum(c)
for e,f in ipairs(a._showNumTb)do
if f<=b then
d=e
else
break
end
end
return d
end end)
_R("game/struct/town/WorkShopOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
HandiworkDto=_RS"town.HandiworkDto"
level=nil
degree=nil
lessProduceNum=nil
forceProduceNum=nil
lastFreeProduceTime=nil
_currentProduceId=nil
curGainNum=nil
lastAccountTime=nil
lastCanGainNum=nil
function ctor(a)
a.level=1
a.degree=0
a.lessProduceNum=0
a.forceProduceNum=0
a.lastFreeProduceTime=0
a._currentProduceId=nil
a.curGainNum=0
a.lastAccountTime=0
a.lastCanGainNum=0
a._dto=HandiworkDto:new()
end
function setCurProduceId(a,b)a._currentProduceId=b a._dto:setID(b)end
function getCurProduceId(a)return a._currentProduceId end
function getProduceHandiDto(a)return a._dto end
function getItemId(a)return a._dto.itemId end end)
_R("game/struct/trialRoad/TrialRoadHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
pid=nil
serverId=nil
name=nil
level=nil
power=nil
heroId=nil
dressId=nil
roadId=nil
pos=nil
quality=nil
avatarId=nil
integral=nil
fightIntegral=nil
buffData=nil
_B(_M,"ctor",223)
function setData(a,b)
b=b or{}
a.heroId=b.utid or 2110
a.dressId=b.dress_id or 1
a.name=b.uname or lang("translate_2507")
a.level=b.level or 98
a.quality=b.quality
a.power=tonumber(b.fight_force)or 123456
a.serverId=b.server_id or 11111
a.avatarId=b.avatar_id
a.pid=b.pid or 11111
a.integral=b.score or 200
local c=b.va_buff
if c and next(c)then
a.buffData={num=c[1]}
end
end
function setPosInfo(a,b,c)a.roadId=b a.pos=c end
function setInfo(a,b)
a.fightIntegral=b.score or 0
a._formationinfo={}
local c=b.formation or{}
for d,e in pairs(c)do
if a.heroId~=e.htid then
local f={}
f.heroId=e.htid
f.level=e.evolve_level
f.pos=tonumber(d)
if e.dress_id and e.dress_id~=0 then f.dressId=e.dress_id end
a._formationinfo[f.pos]=f
end
end
end
function getMotionId(a)
local b=g.databaseManager.heroReader:getInfoById(a.heroId)
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["model"][b.sex]
return d
end
function getBattleDatas(a)return a._formationinfo end
_B(_M,"getHeadPicByHtid",7180)
function getCopyFormationInfo(a)
local b={}
if a._formationinfo==nil then return b end
for c,d in pairs(a._formationinfo)do
b[d.pos]={
htid=d.heroId,
evolve_level=d.level
}
end
return b
end end)
_R("game/struct/trialRoad/TrialRoadMapPosDto",function(...) module(...,seeall("lib.Class"),_PS)
TrialRoadHeroDto=_RS"trialRoad.TrialRoadHeroDto"
road=nil
pos=nil
heroDto=nil
extraHeroDto=nil
playState=nil
playerMovePos=nil
function ctor(a)super.ctor(a)a.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_NORMAL end
function setInfo(a,b,c,d)
a.road=b
a.pos=c
if d then
a.heroDto=a.heroDto or TrialRoadHeroDto:new()
a.heroDto:setData(d)
end
if a.heroDto then
a.heroDto:setPosInfo(a.road,a.pos)
end
end
function setExtraHeroDto(a,b)a.extraHeroDto=TrialRoadHeroDto:new()a.extraHeroDto:setData(b)end
function setPosInfo(a,b,c)
a.road=b
a.pos=c
if a.heroDto then
a.heroDto:setPosInfo(b,c)
end
end
function setPlayMovePos(a,b,c)a.playerMovePos={road=b,pos=c}end
function resetPlayState(a)
if a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_DEAD or a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVEDEAD then
return false
end
if a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_NORMAL then return true end
if a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE then
a.road=a.playerMovePos.road
a.pos=a.playerMovePos.pos
elseif a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_ADD then
a.heroDto=a.extraHeroDto
elseif a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_ADDMOVE then
a.heroDto=a.extraHeroDto
a.road=a.playerMovePos.road
a.pos=a.playerMovePos.pos
elseif a.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE_ADD then
end
a.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_NORMAL
a.playerMovePos=nil
a.extraHeroDto=nil
a.heroDto:setPosInfo(a.road,a.pos)
if a.pos==0 or a.road==0 then
return false
end
return true
end end)
_R("game/struct/trialRoad/TrialRoadRankDto",function(...) module(...,seeall("lib.Class"),_PS)
name=nil
power=nil
serverId=nil
avatarId=nil
rank=nil
dressId=nil
heroId=nil
level=nil
pid=nil
quality=nil
score=nil
function setData(a,b)
if b.server_id==g.mainData.userdata.server_id and b.pid==g.mainData.userdata.pid then
a.power=tonumber(g.mainData.userdata.fc)
a.dressId=g.mainData.userdata.dress_id
a.avatarId=g.mainData.avatar_id
a.heroId=g.mainData.userdata.utid
a.quality=g.databaseManager.heroReader:getRowById(a.heroId).init_quality
a.level=g.mainData.userdata.level
a.name=g.mainData.userdata.uname
else
a.power=tonumber(b.fight_force)
a.avatarId=b.avatar_id
a.dressId=b.dress_id
a.heroId=b.utid
a.level=b.level
a.quality=b.quality
a.name=b.uname
end
a.serverId=b.server_id
a.pid=b.pid
a.score=b.score
a.rank=b.rank
end
function getLiHuiId(a)
local b=g.databaseManager.heroReader:getInfoById(a.heroId)
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["lihui_id"][b.sex]
return d
end
function getDefaultSound(a)
local b=g.databaseManager.heroReader:getRowById(a.heroId)
if a.dressId and a.dressId~=0 then
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["default_sound"][b.sex]
if d then return d end
end
end end)
_R("game/struct/trialRoad/TrialRoadTaskDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
record=nil
kind=nil
isReward=nil
function initData(a,b,c)
a.id=b
a.record=g.databaseManager.trialRoadTaskReader:getRowById(a.id)
a.kind=a.record.task_type
a.isReward=false
end
function freshData(a,b)
local c=b or{}
a.finishTime=c.finishTime or 0
a.rewardTime=c.rewardTime or 0
end
function setGetReward(a,b)a.isReward=b end
function isGetReward(a)return a.isReward end
function getHasTargetNum(a)
local b=g.mainData.trialRoadData:getTaskProDataByType(a.kind)
return b.num
end
function isFinish(a)return a:getHasTargetNum()>=a.record.num end
function isCanGetReward(a)
if a:isFinish()and not a.isReward then return true end
return false
end
function getRewardDataList(a)
local b=g.mainData.userdata.level
local c=nil
for d,e in pairs(a.record.task_level)do
if b<=e[2]then
c=e[1]
break
end
end
if c then
return a.record["task_reward"..c]
else
return{}
end
end
function getShowIconDataLimitLevel(a)
local b=g.mainData.userdata.level
local c=nil
for d,e in pairs(a.record.task_level)do
if b<=e[2]then
c=e[1]
break
end
end
if c then
return a.record["icon"..c]
else
return nil
end
end end)
_R("game/struct/worldChampion/WorldChampionHeroDto",function(...) module(...,seeall("game.struct.contest.ContestHeroDto"),_PS)_M=getfenv(1)
function setData(a,b,c)a.grade=b.grade super.setData(a,b,c)end
function _setNpcData(a)
a.uid=0
a.serverId=0
a.npcRecord=g.databaseManager.worldChampionNpcReader:getRowById(a.npcId)
a.name=a.npcRecord.rand_name
a.sex=a.npcRecord.sex
a.dressId=0
a.htid=a.npcRecord.monster[1]
a.fightForce=a.npcRecord.power
a.level=a.npcRecord.npc_level
a.vip=a.npcRecord.vip_level
a.heroTitleId=a.npcRecord.title
end end)
_R("game/struct/worldChampion/WorldChampionPromotionHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
WorldChampionConst=_RC"WorldChampionConst"
isEmpty=nil
pos=nil
pid=nil
serverId=nil
name=nil
power=nil
utid=nil
dressId=nil
_resultLinkData=nil
function ctor(a)super.ctor(a)a.isEmpty=true end
function setPromotionData(a,b,c,d)
a.isEmpty=false
a.pos=b.pos
a.pid=b.pid
a.name=b.uname
a.serverId=b.server_id
a.power=b.fight_force
a.utid=b.utid
a.record=g.databaseManager.heroReader:getInfoById(a.utid)
a.dressId=b.dress_id
if d then
local e=2^c
local f=e*2
local h=false
if b.rank==e then
h=true
end
a:_setResultLinkData(c,h,b.win_num)
end
end
function _setResultLinkData(a,b,c,d)
a._resultLinkData=a._resultLinkData or{}
if not a._resultLinkData[b]then
a._resultLinkData[b]={}
end
a._resultLinkData[b]={state=b,isWiner=c,winNum=d}
end
_B(_M,"isMe",3697)
function isWinerByState(a,b)
if a._resultLinkData and a._resultLinkData[b]then
return a._resultLinkData[b].isWiner,1
end
return false,0
end
function isEnterState(a,b)
if a.isEmpty then return false end
local c=a:_getEntryCutoffState()
if b<c then
local d,e=a:isWinerByState(b+1)
if d or e==0 then
return true
else
return false
end
elseif b==c then
return true
end
end
function _getEntryCutoffState(a)return a.WorldChampionConst.CONTEST_TIME_STATE_GET16 end end)
_R("game/struct/worldChampion/WorldChampionStateDto",function(...) module(...,seeall("game.struct.contest.ContestStateDto"),_PS)
_M=getfenv(1)
WorldChampionConst=_RC"WorldChampionConst"
function printString(a)
Logger.showTrace("=====WorldChampionStateDto=***************state = %s == %s",a.state,(a.WorldChampionConst or WorldChampionConst).CONTEST_STATE_TOSTRING[a.state])
Logger.showTrace("====WorldChampionStateDto==*******startTime 	  = %s",a.startTime)
Logger.showTrace("=====WorldChampionStateDto=*******delayStartTime = %s",a.delayStartTime)
Logger.showTrace("=====WorldChampionStateDto=*******finishTime 	  = %s",a.finishTime)
Logger.showTrace("=====WorldChampionStateDto=*******delayFinishTime= %s",a.delayFinishTime)
end
function getLeastTime(a)
local b=g.timeManager:getServerTime()
if b>=a.startTime and b<a.delayStartTime then
if a.startTime~=a.delayStartTime then
return a.delayStartTime-b,(a.WorldChampionConst or WorldChampionConst).CONTEST_STATE_TIME1
end
end
if b>=a.delayStartTime and b<a.finishTime then
return a.finishTime-b,(a.WorldChampionConst or WorldChampionConst).CONTEST_STATE_TIME2
end
if b>=a.finishTime and b<=a.delayFinishTime then
return a.delayFinishTime-b,(a.WorldChampionConst or WorldChampionConst).CONTEST_STATE_TIME3
end
end
function _initTimeData(a)
a._timeData={}
local b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("ui_2501")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("ui_2501")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("ui_2501")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_NOTOPEN]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2363")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2364")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2365")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET32]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2366")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2367")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2368")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET16]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2369")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2370")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2371")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET8]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2372")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2373")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2374")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET4]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2375")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2376")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2377")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET2]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2377")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2378")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2379")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET1]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2380")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2380")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2380")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_END]=b
end
function _initTime(a)
if a._getMap then
local b=a._getMap[a.state]
if b then b()end
return
end
a._getMap={
[WorldChampionConst.CONTEST_TIME_STATE_NOTOPEN]=function()a:_setGetNotOpen()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET32]=function()a:_setGet32()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET16]=function()a:_setGet16()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET8]=function()a:_setGet8()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET4]=function()a:_setGet4()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET2]=function()a:_setGet2()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET1]=function()a:_setGet1()end,
[WorldChampionConst.CONTEST_TIME_STATE_END]=function()a:_setGetEnd()end,
}
local c=a._getMap[a.state]
if c then c()end
end
function _setGetNotOpen(a)
a.startTime=0
a.delayStartTime=0
a.finishTime=0
a.delayFinishTime=a._begainTime
a.linkNextState=(a.WorldChampionConst or WorldChampionConst).CONTEST_TIME_STATE_GET32
end
function _setGet32(a)
a.startTime=a._begainTime
a.delayStartTime=a.startTime
a.finishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("preliminaries_last_time")
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET16
end
function _setGet16(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time1")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time2")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET8
end
function _setGet8(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time2")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time2")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time3")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET4
end
function _setGet4(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time3")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time3")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time4")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET2
end
function _setGet2(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time4")
a.delayStartTime=a.startTime
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time5")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET1
end
function _setGet1(a)
a._begainTime=tonumber(a._begainTime)or 0
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time5")
a.delayStartTime=a.startTime+g.databaseManager.worldChampionConfigReader:getDbByKey("cheer_last_time")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_last_time")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_END
end
function _setGetEnd(a)
a._begainTime=tonumber(a._begainTime)or 0
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_last_time")
a.delayStartTime=a.startTime
local b,c=a:getGameStartTimeAndNextTime()
a.finishTime=c
a.delayFinishTime=c
a.linkNextState=(a.WorldChampionConst or WorldChampionConst).CONTEST_TIME_STATE_GET32
end
function getGameStartTimeAndNextTime(a)
local b=g.timeUtil:getDateByTime(g.timeManager:getServerTime())
local c=g.databaseManager.worldChampionConfigReader:getDbByKey("startTime")
c=string.format("%08d",c)
local d=os.date("%d",g.timeManager:getServerTime())
local e=tonumber(string.sub(c,1,2))
local f=tonumber(string.sub(c,3,4))
local h=tonumber(string.sub(c,5,6))
local i=tonumber(string.sub(c,7,8))
local j=g.timeUtil:getTimeByDate({year=b.year,month=b.month,day=e,hour=f,min=h,sec=i})
local k=g.timeUtil:getTimeByDate({year=b.year,month=b.month+1,day=e,hour=f,min=h,sec=i})
return j,k
end end)
