do local lba=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"];if not(lba and lba.isEnabled and lba.isEnabled())then pcall(function()require("game.gamedata.ShopRegistry").installPreloads()end)end end
local GameDataRegistry={INACTIVE_FIELDS={"hunshiTreasuryData"}}
local _RAW_MAIN={
{"userdata","game.gamedata.UserData"},{"bagData","game.gamedata.BagData",clearBehavior="resetAndClose"},"destinyData","herosData",
"heroFormationData","copyData","eliteCopyData","dailyCopyData",
"friendData","formationData","taskData","dayTaskData",
"superCheckInData","achievementData","townData","cityData",
"signInData","openSwitchData","mailData","rewardData",
"celebrityData","configData","activityData","activityLoginRewardReData",
"actLoginRewardData","actGrowUpData","actOnlineData","actConsumeData",
"actPowerImproveData","actWeekFundData","actChickenData","actVipBenefitData",
"actShareData","actShareInviteData","arenaData","arenaCsData",
"mineData","mineCsData","envelopeData","tradeData",
"plunderData","drinkData","guideData","legionData",
"legionMemberData","legionCopyData","legionBattleData","legionBattleSignData",
"legionBattleFightData",{"legionBattleReporteData","game.gamedata.LegionBattleReportData"},"ranklistData","astrolabeData",
"redPointData",{"shopArenaData","@shop.ShopArenaData"},{"shopGoldData","@shop.ShopGoldData"},{"shopSteryData","@shop.ShopSteryData"},
{"shopSoulData","@shop.ShopSoulData"},{"shopTowerData","@shop.ShopTowerData"},{"shopClanData","@shop.ShopClanData"},{"shopClanCrossServerData","@shop.ShopClanCrossServerData"},
{"shopWorldBossData","@shop.ShopWorldBossData"},{"shopAwakeData","@shop.ShopAwakeData"},{"shopBrochureData","@shop.ShopBrochureData"},{"shopBingFuData","@shop.ShopBingFuData"},
{"shopRenownData","@shop.ShopRenownData"},{"shopPetData","@shop.ShopPetData"},{"shopGemData","@shop.ShopGemData"},{"shopGodAnimalData","@shop.ShopGodAnimalData"},
{"shopHonourData","@shop.ShopHonourData"},{"shopExchangeData","@shop.ShopExchangeData"},"raffleData","dotaData",
"discoverData","aventureData","vipData","activityDiscountData",
"activityMergeDiscountData","limitLvGiftData","gameMasterData","rebelData",
"fiendData","praiseData","actGrowthData","actBindingData",
{"actYuanxiaoData","game.gamedata.ActivityYuanxiaoData"},"monthCardData",{"starLevelData","game.gamedata.ActStarLevelData"},{"starRainData","game.gamedata.ActStarRainData"},
{"starCodeData","game.gamedata.ActStarCodeData"},"activityMoreThanData","activitySignInJoyData","activityBusinessmanData",
"bossData","preySpiritData","fashionData","petBookData",
"spiritBookData","godAnimalBookData","mapManData","passCityData",
"crossBattleData","msgBoardData",{"shopSoloData","@shop.ShopSoloData"},{"shopGodData","@shop.ShopGodData"},
"actReturnData","findBackData","actValentineData","worldSoloData",
"worldMainBattleData",{"shopCrossBattleData","@shop.ShopCrossBattleData"},"godArmRaffleData","activityDayRebateData",
"actSevenStarData","activityBackData","godArmBookData","godArmCopyData",
"heroBookData","awakeCopyData","awakeCopyTeamData","awakeCopyFightData",
"topKingTaskData","topKingData","topKingServerData","topKingReportData",
"jossData","godAnimalTowerData","kingRoadData","actMonsterNianData",
"heroDressData","playerTitleData","heroTitleData","userSexTransferData",
"actIntegralExchangeData","starSoulData","robGrainData","actPowerWheelData",
"actHeroGiftData","heroLegendRaffleData","heroLegendBookData",{"shopHeroLegendData","@shop.ShopHeroLegendData"},
"heroLegendCopyData","legionCrossData","actHappyLotteryData","brochureCopyData",
"legionCrossBattleReportData","millionQuizData","brochureUpgradeData","brochureBookData",
"halidomData","bingFuData","jointSkillData","statueData",
"huntDeerData","huntDeerTaskData","soulGeneralData","heroGoldTaskData",
"babelTowerData","babelTowerBagData","activity3KCelebrationData","teamBattleCSData",
"pillCopyData","darkGoldCopyData","jointSkillCopyData","twinsBattleData",
"activityFestivalCeremonyData","bingFuBookData","activityTKCeremonyData","activityFireworkData",
"activityCakeData","gameAssistantData","activityJigsawData","chickenCityData",
"actRechargeFundData","contestData","activityCoupletsData","chessData",
"chessBagData","activitySaveGoldData","actLanternRiddlesData","actLimitSingleRechargeData",
"actTreasureBowlData","actQuarterData","actTimeLimitGiftData","actRechargeCustomizeData",
"trialRoadData","actWeekGiftData",{"classicsFormationData","game.modules.classicsWar.data.ClassicsFormationData"},"classicsWarData",
{"classicsWarShopData","@shop.ClassicsWarShopData"},"actSingleRechargeNewData","actPhotoData","activityBonfireData",
"act4YearMissionData","statueCopyData","bingShuData","actForwardPurchaseData",
{"actFamousraffleData","game.gamedata.ActivityFamousraffleData"},"activityNewTKCeremonyData","godAnimalExploreData","nationalWarData",
"nationalWarTaskData",{"shopNationalWarData","@shop.ShopNationalWarData"},{"shopDevilCopyData","@shop.ShopDevilCopyData"},"devilCopyData",
{"shopSoaringCopyData","@shop.ShopSoaringCopyData"},"soaringCopyData","jobData","heroWashData",
"worldChampionData","collectionData","unifyWorldBaseData","unifyWorldData",
"actFirstGiftData","actWeeklyData","actMonthlyData",{"shopUnifyWorldData","@shop.ShopUnifyWorldData"},
{"shopFirstRideData","@shop.ShopFirstRideData"},"beautyData","beautyTokenData","actBingoData",
"actDoubleGiftData","actKingContendData","equipmentStoreData","actBaguaData",
"actDailyData","firstRideData","firstRideBaseData","firstRideTaskData",
"fashionBrightBookData","actHeroesTreasureData","actActiveCelebrationData","actSixYearData",
{"sixYearBossData","game.gamedata.ActSixYearBossData"},{"sixYearSignData","game.gamedata.ActSixYearSignData"},"actSixYearFundData","actSixYearVipData",
"shopActSixYearData","rankPassServerData","furnaceData","actRareTreasureData",
{"enterViewData","game.gamedata.smallGameData.EnterViewData"},{"goFoodData","game.gamedata.smallGameData.GoFoodData"},{"webActivityData","game.gamedata.ActWebActivityData"},"superMapData",
{"superMapMapData","game.modules.superMap.mapView.mapData.SuperMapMapData"},"superMapFodderData",{"superMapMapFodderData","game.modules.fodderBattle.mapView.mapData.SuperMapMapData"},"superMapFodderTaskData",
"superMapBrawlData",{"superMapBrawlMapData","game.modules.superMapBrawl.mapView.mapData.SuperMapMapData"},"superMapScuffleData",{"superMapScuffleMapData","game.modules.superMapScuffle.mapView.mapData.SuperMapMapData"},
{"superMapCopyMapData","game.modules.superMapCopy.mapView.mapData.SuperMapMapData"},{"superMapCopyData","game.modules.superMapCopy.mapView.mapData.SuperMapCopyData"},"legionCrossServerAdapterData","legionCrossServerData",
"legionCrossServerMemberData","activityHunshiRaffleData","superMapTaskData","superMapBrawlTaskData",
"superMapScuffleTaskData","actDailyGiftBagData","actDailyFundDrawData","actDailyFundDrawSaleData",
"actDailyFundDrawChargeData",{"hunshiTechData","game.gamedata.hunshiTechData.HunshiTechData"},"activeTaskShopTaskData","activeTaskShopData",
{"activtyRechargeGiftDrawData","game.gamedata.ActivityRechargeGiftDrawData"},"activityHunshixilianActData","actBeautyData","cleanBattleData",
"cleanBattleBossData","generalBookData","legionCrossFreightData","activitySecretPassData",
"actEightYearsData","activityFantasyTreasureData",{"timeMachineData","game.gamedata.timeMachineData.TimeMachineData"},"heroSkinData",
"activityCounsellorxilianActData","ployData","actNineYearsData","actAllServerGiftData",
"actBattlePassData","halidomIdleData","activityTopAnimalRaffleData","greatSealData",
{"shopIronGoldData","@shop.ShopIronGoldData"},
}
local _RAW_TM={
{"userdata","@tm.UserData"},{"openSwitchData","@tm.OpenSwitchData"},
{"configData","@tm.ConfigData"},{"timeMachineTraderShopData","@tm.TimeMachineTraderShopData",tmOnly=true},
{"tmArenaData","@tm.tm.tmArenaData.TmArenaData",tmOnly=true},{"copyData","@tm.CopyData"},
{"dailyCopyData","@tm.DailyCopyData"},{"dotaData","@tm.DotaData"},
{"shopTowerData","@tm.shopData.ShopTowerData"},{"worldChampionData","@tm.WorldChampionData"},
{"heroTitleData","@tm.HeroTitleData"},{"playerTitleData","@tm.PlayerTitleData"},
{"astrolabeData","@tm.AstrolabeData"},{"treasureBoxData","@tm.TreasureBoxData",tmOnly=true},
{"bagData","@tm.BagData",clearBehavior="resetAndClose"},{"herosData","@tm.HerosData"},
{"heroFormationData","@tm.HeroFormationData"},{"formationData","@tm.FormationData"},
{"fashionData","@tm.FashionData"},{"heroDressData","@tm.HeroDressData"},
{"userSexTransferData","@tm.UserSexTransferData"},{"collectionData","@tm.CollectionData"},
{"superMapData","@tm.SuperMapData"},{"superMapMapData","game.game_TM.modules_TM.superMap.mapView.mapData.SuperMapMapData"},
{"superMapTaskData","@tm.SuperMapTaskData"},{"legionCrossServerAdapterData","@tm.LegionCrossServerAdapterData"},
{"legionCrossServerData","@tm.LegionCrossServerData"},{"legionCrossServerMemberData","@tm.LegionCrossServerMemberData"},
{"legionCrossServerRenameData","@tm.LegionCrossServerRenameData.LegionCrossServerRenameData",tmOnly=true},{"hunshiTechData","@tm.hunshiTechData.HunshiTechData"},
{"legionCrossFreightData","@tm.LegionCrossFreightData"},{"heroSkinData","@tm.HeroSkinData"},
{"heroUnlockData","@tm.HeroUnlockData",tmOnly=true},{"treasureData","@tm.treasureData.TreasureData",tmOnly=true},
{"shopTreasureData","@tm.shopData.ShopTreasureData",tmOnly=true},{"cleanBattleBossData","@tm.CleanBattleBossData"},
{"ployData","@tm.PloyData"},{"greatSealData","@tm.GreatSealData"},
"legionBattleData","legionBattleSignData","legionBattleFightData",
{"legionBattleReporteData","game.gamedata.LegionBattleReportData"},"mapManData",
}
local function _expandMod(a,b)
if b==nil then
return"game.gamedata."..string.upper(string.sub(a,1,1))..string.sub(a,2)
end
b=string.gsub(b,"^@shop%.","game.gamedata.shopData.")
b=string.gsub(b,"^@tm%.","game.game_TM.gamedata_TM.")
return b
end
local function _resolveEagerFlag(a,b,c,d)
if not b and c.eager==false then
return false
end
local e=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"]
if not e then
local f,g=pcall(require,"bootstrap.LazyBootAccelerator")
if f and type(g)=="table"then e=g end
end
local h=e and e.getMode and e.getMode()or"auto_router"
if h=="off"then
return b or(c.eager~=false)
elseif h=="eager_allowlist"then
local i=d and(e and e.EAGER_LISTENER_TM_SLOTS)or(e and e.EAGER_LISTENER_MAIN_SLOTS)
return(i and i[a]==true)or false
end
return false
end
local function _normalize(a,b)
local c,d={},{}
for e=1,#a do
local f=a[e]
local g=(type(f)=="string")
local h=g and f or(f.fieldName or f[1])
local i={
index=e,
fieldName=h,
getterName=(not g and f.getterName)or("get"..string.upper(string.sub(h,1,1))..string.sub(h,2)),
modulePath=_expandMod(h,not g and(f.modulePath or f[2])or nil),
eager=_resolveEagerFlag(h,g,f,b),
clearBehavior=(not g and f.clearBehavior)or"reset",
tmOnly=(not g and f.tmOnly==true)or false,
}
c[e],d[h]=i,i
end
return c,d
end
GameDataRegistry.MAIN_SLOTS,GameDataRegistry._mainMap=_normalize(_RAW_MAIN,false)
GameDataRegistry.TM_SLOTS,GameDataRegistry._tmMap=_normalize(_RAW_TM,true)
GameDataRegistry.TM_DELTA={overrides={},tmOnly={},disabled={}}
for i=1,#GameDataRegistry.TM_SLOTS do
local d=GameDataRegistry.TM_SLOTS[i]
if GameDataRegistry._mainMap[d.fieldName]then GameDataRegistry.TM_DELTA.overrides[d.fieldName]=d.modulePath
else GameDataRegistry.TM_DELTA.tmOnly[d.fieldName]=d.modulePath end
end
for i=1,#GameDataRegistry.MAIN_SLOTS do
local f=GameDataRegistry.MAIN_SLOTS[i].fieldName
if not GameDataRegistry._tmMap[f]then GameDataRegistry.TM_DELTA.disabled[f]=true end
end
function GameDataRegistry.getSlots(a)return a and GameDataRegistry.TM_SLOTS or GameDataRegistry.MAIN_SLOTS end
function GameDataRegistry.getSlotMap(a)return a and GameDataRegistry._tmMap or GameDataRegistry._mainMap end
function GameDataRegistry.getSlotDescriptor(a,b)return(b and GameDataRegistry._tmMap or GameDataRegistry._mainMap)[a]end
function GameDataRegistry.attachGetters(a)
local function b(b,c)
if rawget(a,c)==nil then a[c]=function(a)return a[b]end end
end
for c,d in ipairs(GameDataRegistry.MAIN_SLOTS)do b(d.fieldName,d.getterName)end
for e,f in ipairs(GameDataRegistry.TM_SLOTS)do b(f.fieldName,f.getterName)end
b("userdata","getUserData")
return a
end
do
local cur=_G
for seg in string.gmatch("game.gamedata","[^%.]+")do
if type(rawget(cur,seg))~="table"then rawset(cur,seg,{})end
cur=rawget(cur,seg)
end
rawset(cur,"GameDataRegistry",GameDataRegistry)
package.loaded["game.gamedata.GameDataRegistry"]=GameDataRegistry
package.loaded["game/gamedata/GameDataRegistry"]=GameDataRegistry
end
return GameDataRegistry
