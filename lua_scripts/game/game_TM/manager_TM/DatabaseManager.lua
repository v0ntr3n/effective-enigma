require("game.dbReader.DbSchemaRegistry").installPreloads()
module(...,seeall("lib.Class"),package.seeall)
local _M_CLS=getfenv(1)
local rawget=rawget
local rawset=rawset
local type=type
local pairs=pairs
local pcall=pcall
local setmetatable=setmetatable
local unpackFn=rawget(_G,"unpack")or table.unpack
READER_SPECS={
currentConfigReader=1,
mainMenuButtonReader={"timeMachine_function_button","timeMachine_function_button",true},
openSwitchReader=1,
treasureBoxReader={"timeMachine_treasureBox","timeMachine_treasureBox",true},
treasureBoxLevelReader={"timeMachine_treasureBox","timeMachine_treasureBox_level",true},
timeMachinehopFundReader={"timeMachine_shop","timeMachine_shop_fund",true},
timeMachineShopChargeReader={"timeMachine_shop","timeMachine_shop_charge",true},
townReader="TownReader",
heroReader=1,
fashionReader={"timeMachine_fashion","timeMachine_fashion",true},
herogiftReader="HerogiftReader",
levelLimitReader=1,
levelUpExpReader=1,
headFrameReader={"timeMachine_avatar_box","timeMachine_avatar_box",true},
mainTownSceneReader="MainTownSceneReader",
expeditionReader={"timeMachine_expedition","timeMachine_expedition",true},
dailyCopyReader=1,
copyStarConditionReader=1,
copyChapterReader=1,
copyReader=1,
copyDefeatLinkReader=1,
stronghPosReader={"timeMachine_copy","timeMachine_stronghPos",true},
dotaEliteReader=1,
dotaConfigReader=1,
dotaMonsterReader=1,
dotaPurgatoryReader=1,
dotaRankReader={"timeMachine_dota","timeMachine_dota_rank",true},
shopConfigReader=1,
shopWareTowerReader=1,
shopTimeMachineTreasureReader=1,
tmArenaConfigReader={"timeMachine_arena","timeMachine_challenge_config",true},
tmArenaRewardReader={"timeMachine_arena","timeMachine_challenge_reward",true},
worldChampionConfigReader=1,
worldChampionGradeReader={"timeMachine_world_champion","timeMachine_worldChampionGrade",true},
worldChampionNpcReader={"timeMachine_world_champion","timeMachine_worldChampionNpc",true},
worldChampionRewardReader={"timeMachine_world_champion","timeMachine_worldChampionReward",true},
playerTitleReader=1,
heroTitleReader={"timeMachine_player_title","timeMachine_hero_title",true},
achievementPlayerTitleReader={"timeMachine_player_title","timeMachine_achievement_playerTitle",true},
astrolabeReader=1,
astrolabePageReader=1,
armDarkGoldUpReader={"darkGold","arm_darkGold_data",true},
armGoldUpReader={"item_gold","arm_gold_data",true},
armInfoReader=1,
armPurpleGoldUpReader={"purpleGold","arm_purpleGold_data",true},
awakeFragmentInfoReader=1,
awakeGoldUpReader={"timeMachine_arm_up","timeMachine_jewel_gold_data",true},
awakeInfoReader=1,
awakeDarkGoldUpReader={"timeMachine_arm_up","timeMachine_jewel_darkGold_data",true},
awakePurpleGoldUpReader={"timeMachine_arm_up","timeMachine_jewel_purpleGold_data",true},
treasureGoldUpReader={"timeMachine_arm_up","timeMachine_treasure_gold_data",true},
treasureDarkGoldUpReader={"timeMachine_arm_up","timeMachine_treasure_darkGold_data",true},
treasurePurpleGoldUpReader={"timeMachine_arm_up","timeMachine_treasure_purpleGold_data",true},
babelTowerItemReader={"babelTower","babelTower_item",true},
bagDBReader=1,
directInfoReader=1,
fragmentInfoReader=1,
godAnimalFragmentInfoReader="GodAnimalFragmentInfoReader",
godAnimalInfoReader="GodAnimalInfoReader",
godArmDarkGoldUpReader={"timeMachine_arm_up","timeMachine_godarm_darkGold_data",true},
godArmPurpleGoldUpReader={"timeMachine_arm_up","timeMachine_godarm_purpleGold_data",true},
godFragmentInfoReader=1,
godInfoReader=1,
heroDestintyReader="HeroDestinyReader",
heroDressReader={"timeMachine_dress_hero","timeMachine_dress_hero",true},
heroFragmentInfoReader=1,
heroLegendFragmentInfoReader="HeroLegendFragmentInfoReader",
heroLegendInfoReader="HeroLegendInfoReader",
heroGoldUpReader={"timeMachine_hero_up","timeMachine_hero_gold_data",true},
heroDarkGoldUpReader={"timeMachine_hero_up","timeMachine_hero_darkGold_data",true},
protagonistDarkGoldUpReader={"timeMachine_hero_up","timeMachine_mainhero_darkGold_data",true},
heroPurpleGoldUpReader={"timeMachine_hero_up","timeMachine_hero_purpleGold_data",true},
heroUnionReader={"timeMachine_hero_union","timeMachine_hero_union",true},
itemGodarmGemReader={"timeMachine_item_arm","timeMachine_item_godarm_gem",true},
itemVirtualReader={"item","item_virtual",true},
monsterReader="MonsterReader",
normalInfoReader=1,
petDarkGoldUpReader={"darkGold","pet_darkGold_data",true},
petFragmentInfoReader="PetFragmentInfoReader",
petInfoReader="PetInfoReader",
petPurpleGoldUpReader={"purpleGold","pet_purpleGold_data",true},
priceIconReader=1,
randgiftInfoReader="game.game_TM.dbReader_TM.RandGiftInfoReader",
treasureFragmentInfoReader=1,
treasureInfoReader=1,
heroGildGoldUpReader={"gildGold","hero_gildGold_data",true},
heroGildGoldGiftReader={"gildGold","hero_gildGold_gift",true},
heroTrayGoldUpReader={"trayGold","hero_trayGold_data",true},
heroTrayGoldGiftReader={"trayGold","hero_trayGold_gift",true},
awakeTrayGoldUpReader={"trayGold","jewel_trayGold_data",true},
awakeTrayGoldGiftReader={"trayGold","jewel_trayGold_gift",true},
treasureTrayGoldUpReader={"trayGold","treasure_trayGold_data",true},
treasureTrayGoldGiftReader={"trayGold","treasure_trayGold_gift",true},
armTrayGoldUpReader={"trayGold","arm_trayGold_data",true},
armTrayGoldGiftReader={"trayGold","arm_trayGold_gift",true},
heroColorGoldUpReader={"timeMachine_colorGold","timeMachine_hero_colorGold_data",true},
heroColorGoldGiftReader={"timeMachine_colorGold","timeMachine_hero_colorGold_gift",true},
awakeColorGoldUpReader={"timeMachine_colorGold","timeMachine_jewel_colorGold_data",true},
awakeColorGoldGiftReader={"timeMachine_colorGold","timeMachine_jewel_colorGold_gift",true},
treasureColorGoldUpReader={"timeMachine_colorGold","timeMachine_treasure_colorGold_data",true},
treasureColorGoldGiftReader={"timeMachine_colorGold","timeMachine_treasure_colorGold_gift",true},
armColorGoldUpReader={"timeMachine_colorGold","timeMachine_arm_colorGold_data",true},
armColorGoldGiftReader={"timeMachine_colorGold","timeMachine_arm_colorGold_gift",true},
godArmColorGoldUpReader={"timeMachine_colorGold","timeMachine_godarm_colorGold_data",true},
godArmColorGoldGiftReader={"timeMachine_colorGold","timeMachine_godarm_colorGold_gift",true},
heroProgressReader={"timeMachine_hero_up","timeMachine_hero_progress",true},
heroUpgradeReader={"timeMachine_hero_up","timeMachine_hero_upgrade",true},
wareHouseInfoReader={"timeMachine_item","timeMachine_item_normal_main",true},
timeMachinelinkConfigDBReader={"timeMachine_link_config","timeMachine_link_config",true},
sexTransferReader={"timeMachine_transfer_sex","timeMachine_transfer_sex",true},
collectionConfigReader={"timeMachine_collection","timeMachine_collection_config",true},
collectionFashionReader={"timeMachine_collection","timeMachine_collection_fashion",true},
collectionFashionExReader={"timeMachine_collection","timeMachine_collection_fashionEx",true},
collectionPloyReader={"timeMachine_collection","timeMachine_collection_ploy",true},
formationBookReader={"timeMachine_formationBook","timeMachine_formationBook",true},
heroUnlockReader={"timeMachine_achievement_hero","timeMachine_achievement_hero",true},
heroEquipLinkReader=1,
clanCrossServerReader=1,
clanCrossServerBuildReader=1,
clanCrossServerPrivilegeReader=1,
clanCrossServerRenameReader={"timeMachine_clanCrossServer","timeMachine_cross_server_ClanRename",true},
treasureProgresRewardReader={"timeMachine_treasure","timeMachine_progress_reward",true},
clanContendReader={"CommonDbNewReader","timeMachine_clanContend","timeMachine_clanContend_config",true},
superMapBuilderReader={"game.game_TM.dbReader_TM.SuperMapBuilderReader","timeMachine_clanContend","timeMachine_clanContend_build",true},
superMapCityReader={"CommonDbNewReader","timeMachine_clanContend","timeMachine_clanContend_city",true},
superMapRewardReader={"timeMachine_clanContend","timeMachine_clanContend_reward",true},
superMapTaskReader={"timeMachine_clanContend","timeMachine_clanContend_task",true},
directRechargReader={"timeMachine_recharge_current","timeMachine_recharge_current",true},
clanBattleBossChallengeReader={"timeMachine_cleanBattleBoss","timeMachine_legion_BOSS",true},
clanBattleBossBuffReader={"timeMachine_cleanBattleBoss","timeMachine_legion_buffer",true},
clanBattleBossRankReader={"timeMachine_cleanBattleBoss","timeMachine_legion_rank",true},
timeMachineAdReader={"timeMachine_ad","timeMachine_ad",true},
timeMachinePloyGiftRechargeReader={"timeMachine_ad","timeMachine_ployGift_recharge",true},
ployReader={"timeMachine_ploy","timeMachine_ploy",true},
ployStarReader={"timeMachine_ploy","timeMachine_ploy_star",true},
ploySlotReader={"timeMachine_ploy","timeMachine_ploy_slot",true},
ployFragmentInfoReader={"timeMachine_ploy","timeMachine_item_ploy_fragment",true},
legionCrossFreightCartReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_robGrainCart",true},
legionCrossFreightConfigReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_robGrainConfig",true},
legionCrossFreightRechargeReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_recharge",true},
legionCrossFreightRobGrainRechargeReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_robGrainRecharge",true},
hunshiAltarTechReader={"timeMachine_hunshiAltar","timeMachine_hunshi_technology",true},
hunshiAltarTechGiftReader={"timeMachine_hunshiAltar","timeMachine_hunshi_technology_gift",true},
greatSealFragmentInfoReader={"timeMachine_great_seal","timeMachine_item_great_seal_fragment",true},
greatSealInfoReader=1,
}
local TM_COMMON_FALLBACKS={
ShopTimeMachineTreasureReader={"timeMachine_shop","timeMachine_shop_treasure",true},
}
local function _resolveReaderClass(a,b)
local c
if b==1 then
c="game.game_TM.dbReader_TM."..string.upper(string.sub(a,1,1))..string.sub(a,2)
elseif string.find(b,"%.")or string.find(b,"/")then
c=b
else
c="game.dbReader."..b
end
local d,e=pcall(require,c)
if d and type(e)=="table"and type(e.new)=="function"then
return e
end
local f=string.match(c,"^game%.game_TM%.dbReader_TM%.(.+)$")
if f then
local g,h=pcall(require,"game.dbReader."..f)
if g and type(h)=="table"and type(h.new)=="function"then
return h
end
local i=TM_COMMON_FALLBACKS[f]
if i then
return require("game.dbReader.CommonDbReader"),i
end
end
error("DatabaseManager_TM: failed to resolve reader module "..tostring(c),2)
end
local function _instantiateSpec(a,b)
if b==1 or type(b)=="string"then
local c,d=_resolveReaderClass(a,b)
if d then
return c:new(d[1],d[2],d[3])
end
return c:new()
elseif type(b)=="table"then
if#b==3 and type(b[3])=="boolean"then
return require("game.dbReader.CommonDbReader"):new(b[1],b[2],b[3])
end
local e=_resolveReaderClass(a,b[1])
return e:new(unpackFn(b,2))
end
return nil
end
local function _clearSingleReaderCache(a)
if type(a)~="table"then return end
if type(a.clearCacheData)=="function"then
pcall(a.clearCacheData,a)
end
rawset(a,"_config",nil)
rawset(a,"_tDBData",nil)
rawset(a,"recordMap",nil)
if rawget(a,"_normalChapterIds")~=nil then
rawset(a,"_normalChapterIds",nil)
rawset(a,"_normalChapterTb",nil)
rawset(a,"_dtoTb",nil)
end
end
local INSTANCE_MT={
__index=function(a,b)
local c=READER_SPECS[b]
if c~=nil then
local d=_instantiateSpec(b,c)
if d~=nil then
rawset(a,b,d)
local e=rawget(a,"_readers")
if e then e[b]=d end
end
return d
end
return _M_CLS[b]
end,
}
function ctor(a)
a._readers={}
setmetatable(a,INSTANCE_MT)
end
function new(a,...)
if _ins~=nil then
Logger.showFatal("DatabaseManager 是一个单例，不能手动初始化")
end
return super.new(a,...)
end
_ins=nil
function ins(a)
if _ins==nil then
local b=(type(a)=="table"and rawget(a,"__type")=="class")and a or _M_CLS
_ins=b:new()
end
return _ins
end
function clearCache(a)
local b=type(a)=="table"and rawget(a,"_readers")or nil
if b then
for c,d in pairs(b)do
_clearSingleReaderCache(d)
end
end
end
function dispose(a)
if type(a)=="table"then
a:clearCache()
local b=rawget(a,"_readers")
if b then
for c in pairs(b)do
rawset(a,c,nil)
b[c]=nil
end
end
end
if _ins==a or a==_M_CLS then
_ins=nil
end
end
