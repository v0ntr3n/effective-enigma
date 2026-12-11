local LazyBootAccelerator={}
local _lazyRegistry={}
local _materializing={}
local _suppressCount=0
local _preloadInstalled={tm=false,db=false,shop=false}
LazyBootAccelerator.PUSH_TO_MAIN_SLOTS={
["ActivityHeroesTreasure.pushNormalPay"]={"actHeroesTreasureData"},
["CrossGuildClanBattleBoss.buy"]={"cleanBattleBossData"},
["activity8Years.pushNormalPay"]={"actEightYearsData"},
["activity9Years.pushNormalPay"]={"actNineYearsData"},
["activity9Years.updateResource"]={"actNineYearsData"},
["activity9Years.updateTask"]={"actNineYearsData"},
["activityActiveCelebration.update"]={"actActiveCelebrationData"},
["activityActiveTaskShop.pushNormalPay"]={"activeTaskShopData"},
["activityBattlePass.pushNormalPay"]={"actBattlePassData"},
["activityBeauty.update"]={"actBeautyData"},
["activityClanBattle.buy"]={"cleanBattleData"},
["activityClanBattle.updateScore"]={"cleanBattleData"},
["activityCounsellorXiLian.activityFundPay"]={"activityCounsellorxilianActData"},
["activityCounsellorXiLian.pushNormalPay"]={"activityCounsellorxilianActData"},
["activityCsrank.pushTask"]={"actKingContendData"},
["activityDailyFundDraw.pushNormalPay"]={"actDailyFundDrawChargeData"},
["activityDailyRecharge2.update"]={"actDailyGiftBagData"},
["activityDoubleGift.pushNormalPay"]={"actDoubleGiftData"},
["activityDream.update"]={"activityFantasyTreasureData"},
["activityForwardPurchase.updateForwardPurchase"]={"actForwardPurchaseData"},
["activityHunShiXiLianAct.pushNormalPay"]={"activityHunshixilianActData"},
["activityMonthly.update"]={"actMonthlyData"},
["activityQuarter.update"]={"actQuarterData"},
["activitySecretEdict.pushNormalPay"]={"activitySecretPassData"},
["activitySecretEdict.updateTask"]={"activitySecretPassData"},
["activitySoulStoneRecruit.pushNormalPay"]={"activityHunshiRaffleData"},
["activityTopAnimalRecruit.pushNormalPay"]={"activityTopAnimalRaffleData"},
["activityWeekly.update"]={"actWeeklyData"},
["crossGuildCopy.PushUserMapAllData"]={"superMapCopyMapData"},
["crossServerRobGrain.autoDepartTreasureCart"]={"legionCrossFreightData"},
["crossServerRobGrain.fastCartArriveToFront"]={"legionCrossFreightData"},
["crossServerRobGrain.groupCartArriveToFront"]={"legionCrossFreightData"},
["crossServerRobGrain.pushNormalPay"]={"legionCrossFreightData"},
["crossServerRobGrain.refreshHelpLootNum"]={"legionCrossFreightData"},
["crossServerRobGrain.selfCartArriveToFront"]={"legionCrossFreightData"},
["crossServerRobGrain.treasureCartArriveToFront"]={"legionCrossFreightData"},
["dailyDiscount.normalUpdate"]={"actDailyData"},
["dailyDiscount.preBuyUpdate"]={"actDailyData"},
["halidomCollection.autoRecvReward"]={"halidomIdleData"},
["halidomCollection.pushNormalPay"]={"halidomIdleData"},
["push.classicwar.adjust"]={"classicsFormationData"},
["push.classicwar.changeLeader"]={"classicsFormationData"},
["push.classicwar.chat"]={"classicsFormationData"},
["push.classicwar.dismiss"]={"classicsFormationData"},
["push.classicwar.invite"]={"classicsWarData"},
["push.classicwar.join"]={"classicsFormationData"},
["push.classicwar.kick"]={"classicsFormationData"},
["push.classicwar.overtimeDismiss"]={"classicsFormationData"},
["push.classicwar.quit"]={"classicsFormationData"},
["push.classicwar.ready"]={"classicsFormationData"},
["push.classicwar.startMatch"]={"classicsFormationData"},
["push.classicwar.stopMatch"]={"classicsFormationData"},
["re.activityAllServerGift.buyGift"]={"actAllServerGiftData"},
["re.activityHeroesTreasure.completeTask"]={"actHeroesTreasureData"},
["re.activity_power_wheel_log"]={"actPowerWheelData"},
["re.awakeCopy.battleError"]={"awakeCopyFightData"},
["re.awakeCopy.beInvited"]={"awakeCopyTeamData"},
["re.awakeCopy.donebattle"]={"awakeCopyFightData"},
["re.awakeCopy.multiError"]={"awakeCopyFightData"},
["re.chess.createTeam"]={"chessData"},
["re.chess.matchDone"]={"chessData"},
["re.chess.matchFail"]={"chessData"},
["re.chess.ready"]={"chessData"},
["re.chess.readyTimeOut"]={"chessData"},
["re.countrywar.city"]={"nationalWarData"},
["re.countrywar.reward"]={"nationalWarData"},
["re.crossGuild.CGWScoreEnough"]={"legionCrossServerData"},
["re.crossGuild.boxProgress"]={"legionCrossServerData"},
["re.crossGuild.contribute"]={"legionCrossServerData"},
["re.crossGuild.impeach"]={"legionCrossServerData"},
["re.crossGuild.refresh_member"]={"legionCrossServerData"},
["re.crossGuild.sign"]={"legionCrossServerData"},
["re.crossGuildWar.buyGuildGift"]={"superMapData","superMapMapData"},
["re.crossGuildWar.buyUpdate"]={"superMapData"},
["re.fiend.FiendOver"]={"fiendData"},
["re.fiend.openFiend"]={"fiendData"},
["re.firstRide.autoEnroll"]={"firstRideData"},
["re.firstRide.changeReady"]={"firstRideData"},
["re.firstRide.chat"]={"firstRideData"},
["re.firstRide.dismiss"]={"firstRideData"},
["re.firstRide.enroll"]={"firstRideData"},
["re.firstRide.enter"]={"firstRideData"},
["re.firstRide.invite"]={"firstRideData"},
["re.firstRide.kick"]={"firstRideData"},
["re.firstRide.leave"]={"firstRideData"},
["re.firstRide.rank"]={"firstRideData"},
["re.firstRide.task"]={"firstRideData"},
["re.guild.contribute"]={"legionData"},
["re.guild.impeach"]={"legionData"},
["re.guildCopy.allFight"]={"legionCopyData"},
["re.guildCopy.pass"]={"legionCopyData"},
["re.guildCopy.refreshHp"]={"legionCopyData"},
["re.guildCopy.reset"]={"legionCopyData"},
["re.guildCopy.rewardBox"]={"legionCopyData"},
["re.guildCopy.rewardBoxOld"]={"legionCopyData"},
["re.guildWar.battleQueue"]={"legionBattleFightData"},
["re.guildWar.battleResult"]={"legionBattleFightData"},
["re.guildWar.clearCity"]={"legionBattleData"},
["re.guildWar.enter"]={"legionBattleFightData"},
["re.guildWar.hallNumAdd"]={"legionBattleData"},
["re.guildWar.hallNumSub"]={"legionBattleData"},
["re.guildWar.leave"]={"legionBattleFightData"},
["re.guildWar.playRecord"]={"legionBattleFightData"},
["re.heroSkin.addSkin"]={"heroSkinData"},
["re.heroTitle.getNewHeroTitle"]={"heroTitleData"},
["re.monthCard.updateCardInfo"]={"monthCardData"},
["re.ploy.pushUnlockSlot"]={"ployData"},
["re.refresh_member"]={"legionData"},
["re.unify.attack"]={"unifyWorldData"},
["re.unify.buy"]={"unifyWorldData"},
["re.unify.map"]={"unifyWorldData"},
["team.update"]={"awakeCopyTeamData"},
}
LazyBootAccelerator.PUSH_TO_TM_SLOTS={
["tmBag.update"]={"bagData"},
["re.tmHero.new"]={"herosData"},
["tmUser.updateUser"]={"userdata"},
["re.timeMachineArena.newWinner"]={"tmArenaData"},
["re.tmCrossGuild.apply"]={"legionCrossServerMemberData"},
["re.tmCrossGuild.contribute"]={"legionCrossServerData"},
["re.tmCrossGuild.impeach"]={"legionCrossServerData"},
["re.tmCrossGuild.refresh_member"]={"legionCrossServerData"},
["re.tmCrossGuild.sign"]={"legionCrossServerData"},
["re.tmCrossGuildNameActivity.numChange"]={"legionCrossServerRenameData"},
["re.tmCrossGuildWar.buyGuildGift"]={"superMapData","superMapMapData"},
["re.tmCrossGuildWar.buyUpdate"]={"superMapData"},
["re.tmHeroBook.notify"]={"heroUnlockData"},
["re.tmHeroSkin.addSkin"]={"heroSkinData"},
["re.tmHeroTitle.getNewHeroTitle"]={"heroTitleData"},
["re.tmPloy.pushUnlockSlot"]={"ployData"},
["re.tmProgress.dataChange"]={"treasureData"},
["timeMachine.pushNormalPay"]={"timeMachineTraderShopData"},
["tmCrossGuildClanBattleBoss.buy"]={"cleanBattleBossData"},
["tmCrossServerRobGrain.autoDepartTreasureCart"]={"legionCrossFreightData"},
["tmCrossServerRobGrain.fastCartArriveToFront"]={"legionCrossFreightData"},
["tmCrossServerRobGrain.groupCartArriveToFront"]={"legionCrossFreightData"},
["tmCrossServerRobGrain.pushNormalPay"]={"legionCrossFreightData"},
["tmCrossServerRobGrain.refreshHelpLootNum"]={"legionCrossFreightData"},
["tmCrossServerRobGrain.selfCartArriveToFront"]={"legionCrossFreightData"},
["tmCrossServerRobGrain.treasureCartArriveToFront"]={"legionCrossFreightData"},
["tmRe.crossGuild.CGWScoreEnough"]={"legionCrossServerData"},
["tmRe.crossGuild.boxProgress"]={"legionCrossServerData"},
}
LazyBootAccelerator.NOTE_TO_MAIN_SLOTS={
["bag.bag_data_change"]={"heroFormationData","astrolabeData","brochureBookData","equipmentStoreData","shopActSixYearData","actDailyFundDrawData","actDailyFundDrawSaleData"},
["copy_change_note"]={"openSwitchData"},
["level_change_note"]={"dailyCopyData"},
["note_shop_red_point"]={"fiendData"},
["openswitch_open_note"]={"dailyCopyData","chickenCityData","contestData","trialRoadData","actFamousraffleData","activityHunshiRaffleData","activeTaskShopTaskData","activityTopAnimalRaffleData"},
["task_change_note"]={"openSwitchData"},
}
LazyBootAccelerator.NOTE_TO_TM_SLOTS={
["tm_bag.bag_data_change"]={"astrolabeData","heroFormationData"},
["tm_copy_change_note"]={"openSwitchData"},
["tm_level_change_note"]={"dailyCopyData"},
["tm_openswitch_open_note"]={"dailyCopyData"},
["tm_task_change_note"]={"openSwitchData"},
}
LazyBootAccelerator.PUSH_TO_MANAGERS={
["activityLimit.addNum"]={"actRedPointManager"},
["re.activity.newConf"]={"festivalManager"},
["re.barrage.sendmessage"]={"systemNotificationManager"},
["sc.recruitment.addnum"]={"actRedPointManager"},
}
LazyBootAccelerator.NOTE_TO_MANAGERS={
["act_six_year_refresh_redpoint"]={"actSixYearRedPointManager"},
["background_music_switch"]={"moduleManager"},
["bag.bag_data_change"]={"mainRedPointManager"},
["copyProxy_dispose"]={"spineSpriteManager"},
["fixed_time_reach"]={"moduleManager"},
["levelReward.closePanel"]={"floatTipsManager"},
["menu_show_red_point"]={"mainRedPointManager"},
["msgboard_worldsolo_redp"]={"worldSoloRedManager"},
["note.activity_csv_need_update"]={"actRedPointManager"},
["note_back_key_click"]={"backKeyManager"},
["note_chess_bag_change"]={"chessRedTree"},
["note_herolegend_book_red_point"]={"heroLegendRedManager"},
["note_herolegend_copy_red"]={"heroLegendRedManager"},
["note_herolegend_raffle_red_point"]={"heroLegendRedManager"},
["note_legion_battle_box_reward"]={"legionBattleRedManager"},
["note_legion_battle_man_num"]={"legionBattleRedManager"},
["note_legion_battle_score_reward"]={"legionBattleRedManager"},
["note_legion_build_red"]={"legionRedManager"},
["note_legion_cross_server_build_red"]={"legionCrossServerRedManager"},
["note_legion_cross_server_legion_copy_red"]={"legionCrossServerRedManager"},
["note_legion_cross_server_member_red"]={"legionCrossServerRedManager"},
["note_legion_cross_server_tower_red"]={"legionCrossServerRedManager"},
["note_legion_legion_copy_red"]={"legionRedManager"},
["note_legion_member_red"]={"legionRedManager"},
["note_legion_tower_red"]={"legionRedManager"},
["note_royal_builds_stage_change"]={"royalCityStateManager"},
["note_source_complete"]={"spineSpriteManager"},
["note_source_init"]={"spineSpriteManager"},
["note_spine_get_source"]={"spineSpriteManager"},
["solo_cheer_success"]={"worldSoloRedManager"},
["solo_mobai_success"]={"worldSoloRedManager"},
["solo_sign_success"]={"worldSoloRedManager"},
["solo_status_battle_round_change"]={"worldSoloRedManager"},
["solo_status_change"]={"worldSoloRedManager"},
["user.dataChange"]={"actRedPointManager"},
}
LazyBootAccelerator.EAGER_LISTENER_MAIN_SLOTS={
["heroFormationData"]=true,
["dailyCopyData"]=true,
["openSwitchData"]=true,
["legionData"]=true,
["legionCopyData"]=true,
["legionBattleData"]=true,
["legionBattleFightData"]=true,
["astrolabeData"]=true,
["fiendData"]=true,
["monthCardData"]=true,
["awakeCopyTeamData"]=true,
["awakeCopyFightData"]=true,
["actPowerWheelData"]=true,
["brochureBookData"]=true,
["chickenCityData"]=true,
["contestData"]=true,
["chessData"]=true,
["actQuarterData"]=true,
["trialRoadData"]=true,
["classicsFormationData"]=true,
["classicsWarData"]=true,
["actForwardPurchaseData"]=true,
["actFamousraffleData"]=true,
["nationalWarData"]=true,
["unifyWorldData"]=true,
["actWeeklyData"]=true,
["actMonthlyData"]=true,
["actDoubleGiftData"]=true,
["actKingContendData"]=true,
["equipmentStoreData"]=true,
["actDailyData"]=true,
["firstRideData"]=true,
["actHeroesTreasureData"]=true,
["actActiveCelebrationData"]=true,
["shopActSixYearData"]=true,
["superMapData"]=true,
["superMapCopyMapData"]=true,
["legionCrossServerData"]=true,
["activityHunshiRaffleData"]=true,
["actDailyGiftBagData"]=true,
["actDailyFundDrawData"]=true,
["actDailyFundDrawSaleData"]=true,
["actDailyFundDrawChargeData"]=true,
["activeTaskShopTaskData"]=true,
["activeTaskShopData"]=true,
["activityHunshixilianActData"]=true,
["actBeautyData"]=true,
["cleanBattleData"]=true,
["cleanBattleBossData"]=true,
["legionCrossFreightData"]=true,
["activitySecretPassData"]=true,
["activityFantasyTreasureData"]=true,
["ployData"]=true,
["actNineYearsData"]=true,
["actAllServerGiftData"]=true,
["actBattlePassData"]=true,
["halidomIdleData"]=true,
["activityTopAnimalRaffleData"]=true,
["actEightYearsData"]=true,
["activityCounsellorxilianActData"]=true,
}
LazyBootAccelerator.EAGER_LISTENER_TM_SLOTS={
["openSwitchData"]=true,
["timeMachineTraderShopData"]=true,
["tmArenaData"]=true,
["dailyCopyData"]=true,
["astrolabeData"]=true,
["heroFormationData"]=true,
["superMapData"]=true,
["legionCrossServerData"]=true,
["legionCrossServerMemberData"]=true,
["legionCrossServerRenameData"]=true,
["legionCrossFreightData"]=true,
["heroUnlockData"]=true,
["treasureData"]=true,
["ployData"]=true,
["cleanBattleBossData"]=true,
["monthCardData"]=true,
}
local function _getTMContextLoaded()
local ctx=package.loaded["core.TMContext"]or package.loaded["core/TMContext"]or rawget(_G,"TMContext")
if type(ctx)=="table"then return ctx end
return nil
end
local function _runWithMainGlobals(fn)
local ctx=_getTMContextLoaded()
if ctx and type(ctx.withMainGlobals)=="function"then
return ctx.withMainGlobals(fn)
end
return fn()
end
local function _runInProtectedTMContext(fn)
local ctx=_getTMContextLoaded()
if not ctx then
return fn()
end
local wasActive=ctx.isActive()
if not wasActive then
ctx.enter()
end
local ok,res=xpcall(function()
if type(ctx.withProtectedMainlinePushes)=="function"then
return ctx.withProtectedMainlinePushes(fn)
end
return fn()
end,debug.traceback)
if not wasActive then
ctx.exit()
end
if not ok then
error(res,2)
end
return res
end
local function _resolveMainDataMain(gTbl)
local ctx=_getTMContextLoaded()
local mdMain=ctx and ctx.getMain and ctx.getMain("mainData")or nil
if type(mdMain)~="table"and type(gTbl)=="table"then
local cand=rawget(gTbl,"mainData")
if type(cand)=="table"and cand._isTM~=true then
mdMain=cand
end
end
if type(mdMain)=="table"and mdMain._isTM~=true then
return mdMain
end
return nil
end
local function _resolveMainDataTM(gTbl)
if type(gTbl)~="table"then
return nil
end
local mdTM=rawget(gTbl,"mainData_TM")
if type(mdTM)=="table"and mdTM._isTM==true then
return mdTM
end
local cur=rawget(gTbl,"mainData")
if type(cur)=="table"and cur._isTM==true then
return cur
end
return nil
end
function LazyBootAccelerator.getMode()
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"then
local m=rawget(gTbl,"lazyBootMode")
if type(m)=="string"and m~=""then
return m
end
end
local envMode=rawget(_G,"__KESTREL_LAZY_BOOT_MODE__")
if type(envMode)=="string"and envMode~=""then
return envMode
end
return"auto_router"
end
function LazyBootAccelerator.isEnabled()
return LazyBootAccelerator.getMode()~="off"
end
function LazyBootAccelerator.isSuppressed()
return _suppressCount>0
end
function LazyBootAccelerator.pushSuppress()
_suppressCount=_suppressCount+1
end
function LazyBootAccelerator.popSuppress()
if _suppressCount>0 then
_suppressCount=_suppressCount-1
end
end
function LazyBootAccelerator.installLazyPreloadHooks()
if not LazyBootAccelerator.isEnabled()then
pcall(function()require("core.TMContext").installAllAliases()end)
pcall(function()require("game.dbReader.DbSchemaRegistry").installPreloads()end)
pcall(function()require("game.gamedata.ShopRegistry").installPreloads()end)
return
end
_preloadInstalled={tm=false,db=false,shop=false}
local preload=package.preload
local mt=getmetatable(preload)or{}
mt.__index=function(t,k)
if type(k)~="string"then return nil end
if not _preloadInstalled.db and(string.find(k,"dbReader",1,true)~=nil or string.find(string.lower(k),"dbreader",1,true)~=nil)then
_preloadInstalled.db=true
pcall(function()require("game.dbReader.DbSchemaRegistry").installPreloads()end)
local v=rawget(t,k)
if v~=nil then return v end
end
if not _preloadInstalled.shop and(string.find(k,"shopData",1,true)~=nil)then
_preloadInstalled.shop=true
pcall(function()require("game.gamedata.ShopRegistry").installPreloads()end)
local v=rawget(t,k)
if v~=nil then return v end
end
if not _preloadInstalled.tm and(string.find(k,"_TM",1,true)~=nil)then
_preloadInstalled.tm=true
pcall(function()require("core.TMContext").installAllAliases()end)
local v=rawget(t,k)
if v~=nil then return v end
end
return nil
end
setmetatable(preload,mt)
end
local function _materializeGKey(gTbl,key)
local spec=_lazyRegistry[key]
if spec==nil or _materializing[key]then
return nil
end
_materializing[key]=true
local prevSuppress=_suppressCount
_suppressCount=0
local isTMKey=(type(key)=="string"and string.sub(key,-3)=="_TM")
local ok,val=xpcall(function()
local function buildVal()
local mod=require(spec.mod)
if spec.kind=="ins"then
return mod:ins()
end
return mod
end
if isTMKey then
return _runInProtectedTMContext(buildVal)
end
return _runWithMainGlobals(function()
local created=buildVal()
_lazyRegistry[key]=nil
rawset(gTbl,key,created)
return created
end)
end,debug.traceback)
_suppressCount=prevSuppress
_materializing[key]=nil
if not ok then
error(val,2)
end
if isTMKey then
_lazyRegistry[key]=nil
rawset(gTbl,key,val)
end
return val
end
function LazyBootAccelerator.installOnG(gTbl)
if type(gTbl)~="table"then
return gTbl
end
if not rawget(gTbl,"__lazyInstalled")then
_lazyRegistry={}
_materializing={}
end
local mt=getmetatable(gTbl)
if type(mt)~="table"then
mt={}
end
local prevIndex=rawget(gTbl,"__lazyInstalled")and mt._prevIndex or mt.__index
mt._prevIndex=prevIndex
mt.__index=function(t,k)
if _suppressCount==0 and type(k)=="string"and _lazyRegistry[k]~=nil then
return _materializeGKey(t,k)
end
if type(prevIndex)=="function"then
return prevIndex(t,k)
elseif type(prevIndex)=="table"then
return prevIndex[k]
end
return nil
end
rawset(gTbl,"__lazyInstalled",true)
setmetatable(gTbl,mt)
return gTbl
end
function LazyBootAccelerator.registerBatch(entries)
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then
return
end
if not LazyBootAccelerator.isEnabled()then
for i=1,#entries do
local e=entries[i]
local kind,key,modPath=e[1],e[2],e[3]
if kind=="nil"then
rawset(gTbl,key,nil)
elseif kind=="ins"then
rawset(gTbl,key,require(modPath):ins())
else
rawset(gTbl,key,require(modPath))
end
end
return
end
if not rawget(gTbl,"__lazyInstalled")then
LazyBootAccelerator.installOnG(gTbl)
end
for i=1,#entries do
local e=entries[i]
local kind,key,modPath=e[1],e[2],e[3]
if kind=="nil"then
_lazyRegistry[key]=nil
rawset(gTbl,key,nil)
elseif e[4]==true then
_lazyRegistry[key]={kind=kind,mod=modPath}
local okE,valE=pcall(function()
return _materializeGKey(gTbl,key)
end)
if okE and valE~=nil then
_lazyRegistry[key]=nil
end
else
_lazyRegistry[key]={kind=kind,mod=modPath}
end
end
end
local function _ensureMainDataSlots(md,slotNames)
if type(md)~="table"or type(slotNames)~="table"then
return
end
local prevSuppress=_suppressCount
_suppressCount=0
for i=1,#slotNames do
local sName=slotNames[i]
if rawget(md,sName)==nil then
local _=md[sName]
end
end
_suppressCount=prevSuppress
end
local function _ensureManagers(gTbl,mgrKeys)
if type(gTbl)~="table"or type(mgrKeys)~="table"then
return
end
local prevSuppress=_suppressCount
_suppressCount=0
for i=1,#mgrKeys do
local k=mgrKeys[i]
if rawget(gTbl,k)==nil and _lazyRegistry[k]~=nil then
_materializeGKey(gTbl,k)
end
end
_suppressCount=prevSuppress
end
function LazyBootAccelerator.ensurePushTargets(callbackName)
if type(callbackName)~="string"or callbackName==""or not LazyBootAccelerator.isEnabled()then
return
end
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then
return
end
local mgrTargets=LazyBootAccelerator.PUSH_TO_MANAGERS[callbackName]
if mgrTargets then
_runWithMainGlobals(function()
_ensureManagers(gTbl,mgrTargets)
end)
end
local tmSlots=LazyBootAccelerator.PUSH_TO_TM_SLOTS[callbackName]
if tmSlots then
local mdTM=_resolveMainDataTM(gTbl)
if mdTM then
_runInProtectedTMContext(function()
_ensureMainDataSlots(mdTM,tmSlots)
end)
end
end
local mainSlots=LazyBootAccelerator.PUSH_TO_MAIN_SLOTS[callbackName]
if mainSlots then
local mdMain=_resolveMainDataMain(gTbl)
if mdMain then
_runWithMainGlobals(function()
_ensureMainDataSlots(mdMain,mainSlots)
end)
end
end
end
function LazyBootAccelerator.ensureNotificationTargets(command)
if type(command)~="string"or command==""or not LazyBootAccelerator.isEnabled()then
return
end
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then
return
end
local mgrTargets=LazyBootAccelerator.NOTE_TO_MANAGERS[command]
if mgrTargets then
_runWithMainGlobals(function()
_ensureManagers(gTbl,mgrTargets)
end)
end
local tmSlots=LazyBootAccelerator.NOTE_TO_TM_SLOTS[command]
if tmSlots and rawget(gTbl,"isTM")==true then
local mdTM=_resolveMainDataTM(gTbl)
if mdTM then
_runInProtectedTMContext(function()
_ensureMainDataSlots(mdTM,tmSlots)
end)
end
end
local mainSlots=LazyBootAccelerator.NOTE_TO_MAIN_SLOTS[command]
if mainSlots then
local mdMain=_resolveMainDataMain(gTbl)
if mdMain then
_runWithMainGlobals(function()
_ensureMainDataSlots(mdMain,mainSlots)
end)
end
end
end
function LazyBootAccelerator.loadLocale(localeName)
local vfsGet=rawget(_G,"__kestrel_vfs_i18n_get")
if type(vfsGet)=="function"and LazyBootAccelerator.isEnabled()then
local probe=vfsGet(localeName,"ok")
if probe~=nil then
local dotMod=string.format("i18n.%s.Properties",localeName)
local slashMod=string.format("i18n/%s/Properties",localeName)
if type(package.loaded[dotMod])=="table"then
return package.loaded[dotMod]
end
local mProxy=setmetatable({},{
__index=function(_,k)
if type(k)~="string"then return nil end
return vfsGet(localeName,k)
end,
})
local propMod={
_NAME=dotMod,
_PACKAGE=string.format("i18n.%s.",localeName),
m=mProxy,
}
propMod._M=propMod
propMod.get=function(name)
if type(name)~="string"then return nil end
local ov=rawget(mProxy,name)
if ov~=nil then return ov end
return vfsGet(localeName,name)
end
if type(package.seeall)=="function"then
package.seeall(propMod)
end
local i18nTbl=rawget(_G,"i18n")
if type(i18nTbl)~="table"then
i18nTbl={}
rawset(_G,"i18n",i18nTbl)
end
local locTbl=rawget(i18nTbl,localeName)
if type(locTbl)~="table"then
locTbl={}
rawset(i18nTbl,localeName,locTbl)
end
rawset(locTbl,"Properties",propMod)
package.loaded[dotMod]=propMod
package.loaded[slashMod]=propMod
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"and type(gTbl.__loaded)=="table"then
gTbl.__loaded[slashMod]=0
end
return propMod
end
end
return require(string.format("i18n.%s.Properties",localeName))
end
package.loaded["bootstrap.LazyBootAccelerator"]=LazyBootAccelerator
package.loaded["bootstrap/LazyBootAccelerator"]=LazyBootAccelerator
return LazyBootAccelerator
