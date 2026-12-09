local P = rawget(_G, "__KESTREL_PACKS_CACHE__")
if type(P) ~= "table" then
  P = {
    S = {},
    _bc = {},
    _loaders = {},
    _ciLoaders = {},
    _tmEnvs = setmetatable({}, { __mode = "k" }),
    _onceMap = setmetatable({}, { __mode = "k" }),
    _loadedShards = {},
    _loadedDomains = {},
    _loadedAll = false,
  }
  rawset(_G, "__KESTREL_PACKS_CACHE__", P)
end

local loadstringFn = loadstring or load
local dumpFn = string.dump
local setfenvFn = setfenv
local floorFn = math.floor

local SHARDS = {"shared_methods_01","shared_methods_02","shared_methods_03","shared_methods_04","shared_methods_05","shared_methods_06","shared_methods_07","shared_methods_08","shared_methods_09","shared_methods_10","shared_methods_11","shared_methods_12"}
local PACKS = {"mod_achievement","mod_actBattlePass","mod_actFirstGift","mod_actHappyLottery","mod_actHolidayCard","mod_actKingContend","mod_actLimitArmRecuit","mod_actMonsterNian","mod_actNewYear","mod_actNineYears","mod_actPowerWheel","mod_actRemove","mod_actSevenDayTwo","mod_actSignInFestival","mod_actThirtyDay","mod_actTopAnimalRecharge","mod_activity_01","mod_activity_02","mod_activity_03","mod_activity_04","mod_activity_05","mod_activity_06","mod_activity_07","mod_activity3KCelebration","mod_activityBack","mod_activityBonfire","mod_activityCake","mod_activityDoubleGift","mod_activityFirework","mod_activityMergeServer","mod_activityNotify","mod_activityReturn","mod_activityReturnServer","mod_activitySaveGold","mod_activitySevenDay","mod_activityStar","mod_activityValentine","mod_activityYuanXiao","mod_advConsole","mod_arena","mod_arenaCs","mod_arm","mod_armColorGold","mod_armDarkGold","mod_armEvolve","mod_armGildGold","mod_armGold","mod_armIronGold","mod_armMaster","mod_armPurpleGold","mod_armRed","mod_armTrayGold","mod_astrolabe","mod_aventure","mod_avoidAddiction","mod_awakeCopy","mod_babelTower","mod_bag","mod_barrage","mod_beauty","mod_beautyToken","mod_bingShu","mod_bingfu","mod_boss","mod_brochure_01","mod_brochure_02","mod_buyCoin","mod_caiShen","mod_campaign","mod_celebrity","mod_chat","mod_chess","mod_chickenCity","mod_clanBattle","mod_classicsWar","mod_collection","mod_console","mod_contest","mod_copy_01","mod_copy_02","mod_counsellor","mod_counsellorArm","mod_createUser","mod_crossBattle","mod_crossServicediv","mod_darkGoldCopy","mod_decompose","mod_destiny","mod_devilCopy","mod_dialog","mod_discover","mod_dota","mod_envelope","mod_equipmentStore","mod_famousHeroBook","mod_fashion","mod_fashionBrightBook","mod_fcStrengthen","mod_festivalActivity","mod_festivalRedBag","mod_fiend","mod_fight","mod_findBack","mod_firstRide","mod_fodderBattle_01","mod_fodderBattle_02","mod_formation","mod_formationBook","mod_formationReco","mod_friend","mod_furnace","mod_gameAssistant","mod_gameMaster","mod_generalBook","mod_godAnimal_01","mod_godAnimal_02","mod_godAnimalExplore","mod_godAnimalTower","mod_godArm","mod_godArmCopy","mod_godArmEnter","mod_godArmRaffle","mod_greatSeal","mod_guide","mod_guideManager","mod_halidom","mod_halidomIdle","mod_headFrame","mod_hero","mod_heroAwake","mod_heroBuddy","mod_heroColorGold","mod_heroDarkGold","mod_heroDress","mod_heroFormation_01","mod_heroFormation_02","mod_heroFormationOther","mod_heroGildGold","mod_heroGold","mod_heroGoldTask","mod_heroIronGold","mod_heroLegend","mod_heroPill","mod_heroPurpleGold","mod_heroSkin","mod_heroSoulJade","mod_heroSoulStone","mod_heroSpirit","mod_heroTrayGold","mod_heroUnion","mod_heroUnionOther","mod_heroUpgrade","mod_heroYanWu","mod_hunshiAltar","mod_huntDeer","mod_job","mod_jointSkill","mod_jointSkillCopy","mod_joss","mod_kingRoad","mod_legion","mod_legionBattle","mod_legionCross","mod_legionCrossFreight","mod_legionCrossServer","mod_levelReward","mod_limitLvGift","mod_littleAssistant","mod_login","mod_loginSpecial","mod_mail","mod_main","mod_mainHandBook","mod_millionQuiz","mod_mine","mod_mineCs","mod_monster","mod_moraleGift","mod_nationalWar","mod_offLegion","mod_onlineReward","mod_openBox","mod_openFunc","mod_passCity","mod_pet","mod_pillCopy","mod_playerTitle","mod_ploy","mod_preySpirit","mod_quicken","mod_raffle","mod_ranklist","mod_rebel","mod_reconnect","mod_reward","mod_rewardPreviewActivity","mod_robGrain","mod_royalCity","mod_safetyRadar","mod_shop_01","mod_shop_02","mod_smallGame","mod_soaringCopy","mod_soulGeneral","mod_soulSkill","mod_spiritRefining","mod_starSoul","mod_statue","mod_statueCopy","mod_story","mod_strengthenPower","mod_superCheckIn","mod_superMap_01","mod_superMap_02","mod_superMapBrawl_01","mod_superMapBrawl_02","mod_superMapCopy","mod_superMapEmper","mod_superMapScuffle_01","mod_superMapScuffle_02","mod_swap","mod_swapCountry","mod_swapRed","mod_task","mod_teamBattleCS","mod_test","mod_testSpine","mod_topAnimal","mod_topKing","mod_topPanel","mod_trialRoad","mod_turnCard","mod_twinsBattle","mod_uiModule","mod_unifyWorld","mod_userInfo","mod_vip","mod_vipVisitant","mod_worldChampion","mod_worldSolo","mod_worldTeam","pack_battle","pack_consts_01","pack_consts_02","pack_db_readers_01","pack_db_readers_02","pack_db_readers_03","pack_gamedata_01","pack_gamedata_02","pack_gamedata_03","pack_gamedata_04","pack_gamedata_05","pack_manager_01","pack_manager_02","pack_struct_01","pack_struct_02","pack_struct_03","pack_struct_04","pack_ui_01","pack_ui_02","pack_ui_03","tm_arm","tm_armColorGold","tm_armDarkGold","tm_armEvolve","tm_armGold","tm_armMaster","tm_armPurpleGold","tm_armRed","tm_armTrayGold","tm_astrolabe","tm_bag","tm_campaign","tm_clanBattleBoss","tm_collection","tm_contest","tm_copy","tm_decompose","tm_dota","tm_fashion","tm_fight","tm_formation","tm_formationBook","tm_friend","tm_godArm","tm_greatSeal","tm_hero","tm_heroAwake","tm_heroColorGold","tm_heroDarkGold","tm_heroDress","tm_heroFormation","tm_heroFormationOther","tm_heroGold","tm_heroPurpleGold","tm_heroUnion","tm_heroUnionOther","tm_heroUpgrade","tm_hunshiAltar","tm_legionBattle","tm_legionCrossFreight","tm_legionCrossServer","tm_main","tm_playerTitle","tm_ploy","tm_ployGiftRecharge","tm_ranklist","tm_selectHero","tm_shop","tm_superMap","tm_tmArena","tm_traderShop","tm_treasure","tm_treasureBox","tm_uiModule","tm_userInfo","tm_worldChampion"}
local DOMAIN_MAP = {["mod_achievement"]={"mod_achievement"},["mod_actbattlepass"]={"mod_actBattlePass"},["mod_actfirstgift"]={"mod_actFirstGift"},["mod_acthappylottery"]={"mod_actHappyLottery"},["mod_actholidaycard"]={"mod_actHolidayCard"},["mod_actkingcontend"]={"mod_actKingContend"},["mod_actlimitarmrecuit"]={"mod_actLimitArmRecuit"},["mod_actmonsternian"]={"mod_actMonsterNian"},["mod_actnewyear"]={"mod_actNewYear"},["mod_actnineyears"]={"mod_actNineYears"},["mod_actpowerwheel"]={"mod_actPowerWheel"},["mod_actremove"]={"mod_actRemove"},["mod_actsevendaytwo"]={"mod_actSevenDayTwo"},["mod_actsigninfestival"]={"mod_actSignInFestival"},["mod_actthirtyday"]={"mod_actThirtyDay"},["mod_acttopanimalrecharge"]={"mod_actTopAnimalRecharge"},["mod_activity"]={"mod_activity_01","mod_activity_02","mod_activity_03","mod_activity_04","mod_activity_05","mod_activity_06","mod_activity_07"},["mod_activity3kcelebration"]={"mod_activity3KCelebration"},["mod_activityback"]={"mod_activityBack"},["mod_activitybonfire"]={"mod_activityBonfire"},["mod_activitycake"]={"mod_activityCake"},["mod_activitydoublegift"]={"mod_activityDoubleGift"},["mod_activityfirework"]={"mod_activityFirework"},["mod_activitymergeserver"]={"mod_activityMergeServer"},["mod_activitynotify"]={"mod_activityNotify"},["mod_activityreturn"]={"mod_activityReturn"},["mod_activityreturnserver"]={"mod_activityReturnServer"},["mod_activitysavegold"]={"mod_activitySaveGold"},["mod_activitysevenday"]={"mod_activitySevenDay"},["mod_activitystar"]={"mod_activityStar"},["mod_activityvalentine"]={"mod_activityValentine"},["mod_activityyuanxiao"]={"mod_activityYuanXiao"},["mod_advconsole"]={"mod_advConsole"},["mod_arena"]={"mod_arena"},["mod_arenacs"]={"mod_arenaCs"},["mod_arm"]={"mod_arm"},["mod_armcolorgold"]={"mod_armColorGold"},["mod_armdarkgold"]={"mod_armDarkGold"},["mod_armevolve"]={"mod_armEvolve"},["mod_armgildgold"]={"mod_armGildGold"},["mod_armgold"]={"mod_armGold"},["mod_armirongold"]={"mod_armIronGold"},["mod_armmaster"]={"mod_armMaster"},["mod_armpurplegold"]={"mod_armPurpleGold"},["mod_armred"]={"mod_armRed"},["mod_armtraygold"]={"mod_armTrayGold"},["mod_astrolabe"]={"mod_astrolabe"},["mod_aventure"]={"mod_aventure"},["mod_avoidaddiction"]={"mod_avoidAddiction"},["mod_awakecopy"]={"mod_awakeCopy"},["mod_babeltower"]={"mod_babelTower"},["mod_bag"]={"mod_bag"},["mod_barrage"]={"mod_barrage"},["mod_beauty"]={"mod_beauty"},["mod_beautytoken"]={"mod_beautyToken"},["mod_bingshu"]={"mod_bingShu"},["mod_bingfu"]={"mod_bingfu"},["mod_boss"]={"mod_boss"},["mod_brochure"]={"mod_brochure_01","mod_brochure_02"},["mod_buycoin"]={"mod_buyCoin"},["mod_caishen"]={"mod_caiShen"},["mod_campaign"]={"mod_campaign"},["mod_celebrity"]={"mod_celebrity"},["mod_chat"]={"mod_chat"},["mod_chess"]={"mod_chess"},["mod_chickencity"]={"mod_chickenCity"},["mod_clanbattle"]={"mod_clanBattle"},["mod_classicswar"]={"mod_classicsWar"},["mod_collection"]={"mod_collection"},["mod_console"]={"mod_console"},["mod_contest"]={"mod_contest"},["mod_copy"]={"mod_copy_01","mod_copy_02"},["mod_counsellor"]={"mod_counsellor"},["mod_counsellorarm"]={"mod_counsellorArm"},["mod_createuser"]={"mod_createUser"},["mod_crossbattle"]={"mod_crossBattle"},["mod_crossservicediv"]={"mod_crossServicediv"},["mod_darkgoldcopy"]={"mod_darkGoldCopy"},["mod_decompose"]={"mod_decompose"},["mod_destiny"]={"mod_destiny"},["mod_devilcopy"]={"mod_devilCopy"},["mod_dialog"]={"mod_dialog"},["mod_discover"]={"mod_discover"},["mod_dota"]={"mod_dota"},["mod_envelope"]={"mod_envelope"},["mod_equipmentstore"]={"mod_equipmentStore"},["mod_famousherobook"]={"mod_famousHeroBook"},["mod_fashion"]={"mod_fashion"},["mod_fashionbrightbook"]={"mod_fashionBrightBook"},["mod_fcstrengthen"]={"mod_fcStrengthen"},["mod_festivalactivity"]={"mod_festivalActivity"},["mod_festivalredbag"]={"mod_festivalRedBag"},["mod_fiend"]={"mod_fiend"},["mod_fight"]={"mod_fight"},["mod_findback"]={"mod_findBack"},["mod_firstride"]={"mod_firstRide"},["mod_fodderbattle"]={"mod_fodderBattle_01","mod_fodderBattle_02"},["mod_formation"]={"mod_formation"},["mod_formationbook"]={"mod_formationBook"},["mod_formationreco"]={"mod_formationReco"},["mod_friend"]={"mod_friend"},["mod_furnace"]={"mod_furnace"},["mod_gameassistant"]={"mod_gameAssistant"},["mod_gamemaster"]={"mod_gameMaster"},["mod_generalbook"]={"mod_generalBook"},["mod_godanimal"]={"mod_godAnimal_01","mod_godAnimal_02"},["mod_godanimalexplore"]={"mod_godAnimalExplore"},["mod_godanimaltower"]={"mod_godAnimalTower"},["mod_godarm"]={"mod_godArm"},["mod_godarmcopy"]={"mod_godArmCopy"},["mod_godarmenter"]={"mod_godArmEnter"},["mod_godarmraffle"]={"mod_godArmRaffle"},["mod_greatseal"]={"mod_greatSeal"},["mod_guide"]={"mod_guide"},["mod_guidemanager"]={"mod_guideManager"},["mod_halidom"]={"mod_halidom"},["mod_halidomidle"]={"mod_halidomIdle"},["mod_headframe"]={"mod_headFrame"},["mod_hero"]={"mod_hero"},["mod_heroawake"]={"mod_heroAwake"},["mod_herobuddy"]={"mod_heroBuddy"},["mod_herocolorgold"]={"mod_heroColorGold"},["mod_herodarkgold"]={"mod_heroDarkGold"},["mod_herodress"]={"mod_heroDress"},["mod_heroformation"]={"mod_heroFormation_01","mod_heroFormation_02"},["mod_heroformationother"]={"mod_heroFormationOther"},["mod_herogildgold"]={"mod_heroGildGold"},["mod_herogold"]={"mod_heroGold"},["mod_herogoldtask"]={"mod_heroGoldTask"},["mod_heroirongold"]={"mod_heroIronGold"},["mod_herolegend"]={"mod_heroLegend"},["mod_heropill"]={"mod_heroPill"},["mod_heropurplegold"]={"mod_heroPurpleGold"},["mod_heroskin"]={"mod_heroSkin"},["mod_herosouljade"]={"mod_heroSoulJade"},["mod_herosoulstone"]={"mod_heroSoulStone"},["mod_herospirit"]={"mod_heroSpirit"},["mod_herotraygold"]={"mod_heroTrayGold"},["mod_herounion"]={"mod_heroUnion"},["mod_herounionother"]={"mod_heroUnionOther"},["mod_heroupgrade"]={"mod_heroUpgrade"},["mod_heroyanwu"]={"mod_heroYanWu"},["mod_hunshialtar"]={"mod_hunshiAltar"},["mod_huntdeer"]={"mod_huntDeer"},["mod_job"]={"mod_job"},["mod_jointskill"]={"mod_jointSkill"},["mod_jointskillcopy"]={"mod_jointSkillCopy"},["mod_joss"]={"mod_joss"},["mod_kingroad"]={"mod_kingRoad"},["mod_legion"]={"mod_legion"},["mod_legionbattle"]={"mod_legionBattle"},["mod_legioncross"]={"mod_legionCross"},["mod_legioncrossfreight"]={"mod_legionCrossFreight"},["mod_legioncrossserver"]={"mod_legionCrossServer"},["mod_levelreward"]={"mod_levelReward"},["mod_limitlvgift"]={"mod_limitLvGift"},["mod_littleassistant"]={"mod_littleAssistant"},["mod_login"]={"mod_login"},["mod_loginspecial"]={"mod_loginSpecial"},["mod_mail"]={"mod_mail"},["mod_main"]={"mod_main"},["mod_mainhandbook"]={"mod_mainHandBook"},["mod_millionquiz"]={"mod_millionQuiz"},["mod_mine"]={"mod_mine"},["mod_minecs"]={"mod_mineCs"},["mod_monster"]={"mod_monster"},["mod_moralegift"]={"mod_moraleGift"},["mod_nationalwar"]={"mod_nationalWar"},["mod_offlegion"]={"mod_offLegion"},["mod_onlinereward"]={"mod_onlineReward"},["mod_openbox"]={"mod_openBox"},["mod_openfunc"]={"mod_openFunc"},["mod_passcity"]={"mod_passCity"},["mod_pet"]={"mod_pet"},["mod_pillcopy"]={"mod_pillCopy"},["mod_playertitle"]={"mod_playerTitle"},["mod_ploy"]={"mod_ploy"},["mod_preyspirit"]={"mod_preySpirit"},["mod_quicken"]={"mod_quicken"},["mod_raffle"]={"mod_raffle"},["mod_ranklist"]={"mod_ranklist"},["mod_rebel"]={"mod_rebel"},["mod_reconnect"]={"mod_reconnect"},["mod_reward"]={"mod_reward"},["mod_rewardpreviewactivity"]={"mod_rewardPreviewActivity"},["mod_robgrain"]={"mod_robGrain"},["mod_royalcity"]={"mod_royalCity"},["mod_safetyradar"]={"mod_safetyRadar"},["mod_shop"]={"mod_shop_01","mod_shop_02"},["mod_smallgame"]={"mod_smallGame"},["mod_soaringcopy"]={"mod_soaringCopy"},["mod_soulgeneral"]={"mod_soulGeneral"},["mod_soulskill"]={"mod_soulSkill"},["mod_spiritrefining"]={"mod_spiritRefining"},["mod_starsoul"]={"mod_starSoul"},["mod_statue"]={"mod_statue"},["mod_statuecopy"]={"mod_statueCopy"},["mod_story"]={"mod_story"},["mod_strengthenpower"]={"mod_strengthenPower"},["mod_supercheckin"]={"mod_superCheckIn"},["mod_supermap"]={"mod_superMap_01","mod_superMap_02"},["mod_supermapbrawl"]={"mod_superMapBrawl_01","mod_superMapBrawl_02"},["mod_supermapcopy"]={"mod_superMapCopy"},["mod_supermapemper"]={"mod_superMapEmper"},["mod_supermapscuffle"]={"mod_superMapScuffle_01","mod_superMapScuffle_02"},["mod_swap"]={"mod_swap"},["mod_swapcountry"]={"mod_swapCountry"},["mod_swapred"]={"mod_swapRed"},["mod_task"]={"mod_task"},["mod_teambattlecs"]={"mod_teamBattleCS"},["mod_test"]={"mod_test"},["mod_testspine"]={"mod_testSpine"},["mod_topanimal"]={"mod_topAnimal"},["mod_topking"]={"mod_topKing"},["mod_toppanel"]={"mod_topPanel"},["mod_trialroad"]={"mod_trialRoad"},["mod_turncard"]={"mod_turnCard"},["mod_twinsbattle"]={"mod_twinsBattle"},["mod_uimodule"]={"mod_uiModule"},["mod_unifyworld"]={"mod_unifyWorld"},["mod_userinfo"]={"mod_userInfo"},["mod_vip"]={"mod_vip"},["mod_vipvisitant"]={"mod_vipVisitant"},["mod_worldchampion"]={"mod_worldChampion"},["mod_worldsolo"]={"mod_worldSolo"},["mod_worldteam"]={"mod_worldTeam"},["pack_battle"]={"pack_battle"},["pack_consts"]={"pack_consts_01","pack_consts_02"},["pack_db_readers"]={"pack_db_readers_01","pack_db_readers_02","pack_db_readers_03"},["pack_gamedata"]={"pack_gamedata_01","pack_gamedata_02","pack_gamedata_03","pack_gamedata_04","pack_gamedata_05"},["pack_manager"]={"pack_manager_01","pack_manager_02"},["pack_struct"]={"pack_struct_01","pack_struct_02","pack_struct_03","pack_struct_04"},["pack_ui"]={"pack_ui_01","pack_ui_02","pack_ui_03"},["tm_arm"]={"tm_arm"},["tm_armcolorgold"]={"tm_armColorGold"},["tm_armdarkgold"]={"tm_armDarkGold"},["tm_armevolve"]={"tm_armEvolve"},["tm_armgold"]={"tm_armGold"},["tm_armmaster"]={"tm_armMaster"},["tm_armpurplegold"]={"tm_armPurpleGold"},["tm_armred"]={"tm_armRed"},["tm_armtraygold"]={"tm_armTrayGold"},["tm_astrolabe"]={"tm_astrolabe"},["tm_bag"]={"tm_bag"},["tm_campaign"]={"tm_campaign"},["tm_clanbattleboss"]={"tm_clanBattleBoss"},["tm_collection"]={"tm_collection"},["tm_contest"]={"tm_contest"},["tm_copy"]={"tm_copy"},["tm_decompose"]={"tm_decompose"},["tm_dota"]={"tm_dota"},["tm_fashion"]={"tm_fashion"},["tm_fight"]={"tm_fight"},["tm_formation"]={"tm_formation"},["tm_formationbook"]={"tm_formationBook"},["tm_friend"]={"tm_friend"},["tm_godarm"]={"tm_godArm"},["tm_greatseal"]={"tm_greatSeal"},["tm_hero"]={"tm_hero"},["tm_heroawake"]={"tm_heroAwake"},["tm_herocolorgold"]={"tm_heroColorGold"},["tm_herodarkgold"]={"tm_heroDarkGold"},["tm_herodress"]={"tm_heroDress"},["tm_heroformation"]={"tm_heroFormation"},["tm_heroformationother"]={"tm_heroFormationOther"},["tm_herogold"]={"tm_heroGold"},["tm_heropurplegold"]={"tm_heroPurpleGold"},["tm_herounion"]={"tm_heroUnion"},["tm_herounionother"]={"tm_heroUnionOther"},["tm_heroupgrade"]={"tm_heroUpgrade"},["tm_hunshialtar"]={"tm_hunshiAltar"},["tm_legionbattle"]={"tm_legionBattle"},["tm_legioncrossfreight"]={"tm_legionCrossFreight"},["tm_legioncrossserver"]={"tm_legionCrossServer"},["tm_main"]={"tm_main"},["tm_playertitle"]={"tm_playerTitle"},["tm_ploy"]={"tm_ploy"},["tm_ploygiftrecharge"]={"tm_ployGiftRecharge"},["tm_ranklist"]={"tm_ranklist"},["tm_selecthero"]={"tm_selectHero"},["tm_shop"]={"tm_shop"},["tm_supermap"]={"tm_superMap"},["tm_tmarena"]={"tm_tmArena"},["tm_tradershop"]={"tm_traderShop"},["tm_treasure"]={"tm_treasure"},["tm_treasurebox"]={"tm_treasureBox"},["tm_uimodule"]={"tm_uiModule"},["tm_userinfo"]={"tm_userInfo"},["tm_worldchampion"]={"tm_worldChampion"},["tm_heroskin"]={"tm_main"}}

local function _reqSub(name)
  local rawReq = rawget(_G, "ori_require") or require
  local ok, mod = pcall(rawReq, "packs/" .. name)
  if ok then return mod end
  ok, mod = pcall(rawReq, "packs." .. name)
  if ok then return mod end
  ok, mod = pcall(rawReq, "scripts/packs/" .. name)
  if ok then return mod end
  ok, mod = pcall(require, "packs." .. name)
  if ok then return mod end
  error("Failed to load pack shard: " .. tostring(name) .. " (" .. tostring(mod) .. ")")
end

local function _ensureShardForPid(pid)
  local S = P.S
  local fnProto = S[pid]
  if fnProto then return fnProto end
  local sIdx = floorFn((pid - 1) / 750) + 1
  local sName = SHARDS[sIdx]
  if sName and not P._loadedShards[sIdx] then
    P._loadedShards[sIdx] = true
    _reqSub(sName)
  end
  return S[pid]
end

local function _domainForLowerSlash(lc)
  if string.sub(lc, 1, 6) == "packs/" then return nil end
  if string.sub(lc, 1, 12) == "game/battle/" then return "pack_battle" end
  if string.sub(lc, 1, 13) == "game/manager/" or string.sub(lc, 1, 24) == "game/game_tm/manager_tm/" then return "pack_manager" end
  if string.sub(lc, 1, 12) == "game/consts/" or string.sub(lc, 1, 23) == "game/game_tm/consts_tm/" then return "pack_consts" end
  if string.sub(lc, 1, 14) == "game/dbreader/" or string.sub(lc, 1, 25) == "game/game_tm/dbreader_tm/" then return "pack_db_readers" end
  if string.sub(lc, 1, 14) == "game/gamedata/" or string.sub(lc, 1, 25) == "game/game_tm/gamedata_tm/" then return "pack_gamedata" end
  if string.sub(lc, 1, 12) == "game/struct/" or string.sub(lc, 1, 12) == "game/sprite/" or string.sub(lc, 1, 23) == "game/game_tm/struct_tm/" then return "pack_struct" end
  if string.sub(lc, 1, 3) == "ui/" or string.sub(lc, 1, 19) == "game/game_tm/ui_tm/" then return "pack_ui" end
  local subMod = string.match(lc, "^game/modules/([^/]+)/")
  if subMod then return "mod_" .. subMod end
  local subTm = string.match(lc, "^game/game_tm/modules_tm/([^/]+)/")
  if subTm then return "tm_" .. subTm end
  return "pack_misc"
end

local function _ensureDomainLoaded(dom)
  if not dom or P._loadedDomains[dom] then return end
  local list = DOMAIN_MAP[dom]
  if not list then return end
  P._loadedDomains[dom] = true
  for i = 1, #list do
    _reqSub(list[i])
  end
end

local function _popNested(dotName, tbl)
  local cur = _G
  local prev, lastSeg = nil, nil
  for seg in string.gmatch(dotName, "[^%.]+") do
    if prev ~= nil then
      local nxt = rawget(prev, lastSeg)
      if type(nxt) ~= "table" then
        nxt = {}
        rawset(prev, lastSeg, nxt)
      end
      cur = nxt
    end
    prev, lastSeg = cur, seg
  end
  if prev ~= nil and lastSeg ~= nil then
    rawset(prev, lastSeg, tbl)
  end
end

local function _getTMContext()
  local loaded = package.loaded["core.TMContext"] or package.loaded["core/TMContext"] or rawget(_G, "TMContext")
  if type(loaded) == "table" then
    return loaded
  end
  local ok, ctx = pcall(require, "core.TMContext")
  if ok and type(ctx) == "table" then
    return ctx
  end
  return nil
end

local function _isTmModuleName(modName)
  if type(modName) ~= "string" then return false end
  return string.find(modName, "game.game_TM.", 1, true) ~= nil
    or string.find(modName, "game/game_TM/", 1, true) ~= nil
end

local function _requireMain(modPath)
  local slashPath = string.gsub(modPath, "%.", "/")
  local loaded = package.loaded[modPath] or package.loaded[slashPath]
  if loaded ~= nil then
    return loaded
  end
  local ctx = _getTMContext()
  if ctx and type(ctx.withMainGlobals) == "function" then
    return ctx.withMainGlobals(require, modPath)
  end
  return require(modPath)
end

local function _makeMainBaseExtender(baseModPath)
  local baseInit = seeall(baseModPath)
  return function(modTbl)
    local preExisting = {}
    if type(modTbl) == "table" then
      for k, v in pairs(modTbl) do
        if k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" then
          preExisting[k] = v
        end
      end
    end
    local ctx = _getTMContext()
    if ctx and type(ctx.withMainGlobals) == "function" then
      ctx.withMainGlobals(baseInit, modTbl)
    else
      baseInit(modTbl)
    end
    local sup = type(modTbl) == "table" and rawget(modTbl, "super") or nil
    if type(sup) == "table" and ctx then
      if _isTmModuleName(rawget(modTbl, "_NAME")) then
        if type(ctx.gProxy) == "table" and rawget(modTbl, "g") == nil then
          rawset(modTbl, "g", ctx.gProxy)
        end
        if type(ctx._bindInheritedChain) == "function" then
          ctx._bindInheritedChain(modTbl, sup, {
            useGProxy = true,
            remapFields = true,
            clearRemovedFromSuper = false,
            directSuper = sup,
            preExisting = preExisting,
          })
        end
      end
      if type(ctx._isolateSingleton) == "function" then
        ctx._isolateSingleton(modTbl, sup)
      else
        rawset(modTbl, "_ins", nil)
      end
    elseif type(modTbl) == "table" then
      rawset(modTbl, "_ins", nil)
    end
  end
end

local function _makeIsolatedInsFn(modTbl)
  return function(self, ...)
    local target = (type(self) == "table" and self) or modTbl
    local inst = rawget(target, "_ins")
    if inst == nil or (type(inst) == "table" and rawget(inst, "_isDisposed") == true) then
      if type(target.new) == "function" then
        inst = target:new(...)
      elseif type(modTbl.new) == "function" then
        inst = modTbl:new(...)
      end
      rawset(target, "_ins", inst)
    end
    return inst
  end
end


function P.once(tbl, tag, fn)
  if type(tbl) ~= "table" or type(fn) ~= "function" then return end
  if type(P._onceMap) ~= "table" then
    P._onceMap = setmetatable({}, { __mode = "k" })
  end
  local tags = P._onceMap[tbl]
  if not tags then
    tags = {}
    P._onceMap[tbl] = tags
  end
  if tags[tag] then return end
  tags[tag] = true
  fn(tbl)
end

function P.sm(s) return _makeMainBaseExtender("game.modules." .. s) end
function P.su(s) return _makeMainBaseExtender("ui." .. s) end
function P.sc(s) return _makeMainBaseExtender("core." .. s) end
function P.rm(s) return _requireMain("game.modules." .. s) end
function P.rt(s) return require("game.game_TM.modules_TM." .. s) end
function P.rs(s) return _requireMain("game.struct." .. s) end
function P.rc(s) return _requireMain("game.consts." .. s) end
function P.rd(s) return _requireMain("game.gamedata." .. s) end
function P.rb(s) return _requireMain("game.dbReader." .. s) end
function P.ru(s) return _requireMain("ui." .. s) end

function P.b(modTbl, ...)
  local bcCache = P._bc
  for i = 1, select("#", ...), 2 do
    local name = select(i, ...)
    local id = select(i + 1, ...)
    if name == "ins" and (id == 951 or id == 3539) then
      rawset(modTbl, "_ins", nil)
      modTbl[name] = _makeIsolatedInsFn(modTbl)
    else
      local bc = bcCache[id]
      if not bc then
        bc = dumpFn(_ensureShardForPid(id))
        bcCache[id] = bc
      end
      local fn = loadstringFn(bc)
      setfenvFn(fn, modTbl)
      modTbl[name] = fn
    end
  end
end

function P.bt(modTbl, ...)
  local env = P._tmEnvs[modTbl]
  if not env then
    local TMContext = require("core.TMContext")
    env = setmetatable({ g = TMContext.gProxy }, { __index = modTbl, __newindex = modTbl })
    P._tmEnvs[modTbl] = env
  end
  local bcCache = P._bc
  for i = 1, select("#", ...), 2 do
    local name = select(i, ...)
    local id = select(i + 1, ...)
    if name == "ins" and (id == 951 or id == 3539) then
      rawset(modTbl, "_ins", nil)
      modTbl[name] = _makeIsolatedInsFn(modTbl)
    else
      local bc = bcCache[id]
      if not bc then
        bc = dumpFn(_ensureShardForPid(id))
        bcCache[id] = bc
      end
      local fn = loadstringFn(bc)
      setfenvFn(fn, env)
      modTbl[name] = fn
    end
  end
end

function P.r(slashKey, fnOrFactory, isFactory)
  local dotKey = string.gsub(slashKey, "/", ".")
  local function loader(modName)
    local reqName = (type(modName) == "string" and modName ~= "") and modName or dotKey
    local chunkFn = isFactory and fnOrFactory() or fnOrFactory
    setfenvFn(chunkFn, _G)
    local ret = chunkFn(reqName)
    local res = ret
    if res == nil then
      res = package.loaded[reqName] or package.loaded[dotKey] or package.loaded[slashKey]
    end
    if res ~= nil then
      package.loaded[reqName] = res
      package.loaded[dotKey] = res
      package.loaded[slashKey] = res
      if type(res) == "table" and rawget(res, "_M") == res then
        _popNested(dotKey, res)
        rawset(_G, slashKey, res)
      end
    end
    local gTbl = rawget(_G, "g")
    if type(gTbl) == "table" and type(gTbl.__loaded) == "table" then
      if gTbl.__loaded[slashKey] == nil then gTbl.__loaded[slashKey] = 0 end
    end
    return res
  end
  P._loaders[dotKey] = loader
  P._loaders[slashKey] = loader
  P._ciLoaders[string.lower(slashKey)] = loader
  package.preload[dotKey] = loader
  package.preload[slashKey] = loader
end

function P.a(slashKey, baseSlashKey)
  require("core.TMContext").registerAliasMap({ [slashKey] = baseSlashKey })
  local dotKey = string.gsub(slashKey, "/", ".")
  local ld = package.preload[slashKey]
  if ld then
    P._loaders[dotKey] = ld
    P._loaders[slashKey] = ld
    P._ciLoaders[string.lower(slashKey)] = ld
  end
end

local function _installCiSearcher()
  local searchers = package.loaders or package.searchers
  if type(searchers) ~= "table" then return end
  for i = 1, #searchers do
    if searchers[i] == P._ciSearcherFn then return end
  end
  P._ciSearcherFn = function(modName)
    if type(modName) ~= "string" then return nil end
    local clean = string.gsub(modName, [[\]], "/")
    while string.find(clean, "^%./") do clean = string.gsub(clean, "^%./", "") end
    clean = string.gsub(clean, "^scripts/", "")
    clean = string.gsub(clean, "%.lua$", "")
    clean = string.gsub(clean, "%.", "/")
    clean = string.gsub(clean, "/+", "/")
    clean = string.gsub(clean, "^/+", "")
    local hit = P._loaders[clean]
    if hit then return hit end
    local lc = string.lower(clean)
    hit = P._ciLoaders[lc]
    if hit then return hit end
    local dom = _domainForLowerSlash(lc)
    if dom then
      _ensureDomainLoaded(dom)
      return P._loaders[clean] or P._ciLoaders[lc]
    end
    return nil
  end
  table.insert(searchers, 2, P._ciSearcherFn)
end

function P.loadAllPacks()
  if not P._loadedAll then
    for i = 1, #SHARDS do
      if not P._loadedShards[i] then
        P._loadedShards[i] = true
        _reqSub(SHARDS[i])
      end
    end
    for dom, _ in pairs(DOMAIN_MAP) do
      _ensureDomainLoaded(dom)
    end
    P._loadedAll = true
  end
  return P
end

function P.installAll()
  for k, fn in pairs(P._loaders) do
    if package.preload[k] == nil then
      package.preload[k] = fn
    end
  end
  _installCiSearcher()
  return P
end

package.loaded["packs.init"] = P
package.loaded["packs/init"] = P
return P
