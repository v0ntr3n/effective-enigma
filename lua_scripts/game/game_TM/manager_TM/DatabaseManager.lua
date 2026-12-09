require("game.dbReader.DbSchemaRegistry").installPreloads()module(...,seeall("lib.Class"),package.seeall)
local _M_CLS=getfenv(1)local rawget=rawget local rawset=rawset local type=type local pairs=pairs local pcall=pcall
local setmetatable=setmetatable local unpackFn=rawget(_G,"unpack")or table.unpack READER_SPECS={
currentConfigReader=1,mainMenuButtonReader={"timeMachine_function_button","timeMachine_function_button",true},
openSwitchReader=1,treasureBoxReader={"timeMachine_treasureBox","timeMachine_treasureBox",true},
treasureBoxLevelReader={"timeMachine_treasureBox","timeMachine_treasureBox_level",true},
timeMachinehopFundReader={"timeMachine_shop","timeMachine_shop_fund",true},timeMachineShopChargeReader={"timeMachine_shop","timeMachine_shop_charge",true},
townReader=1,heroReader=1,fashionReader={"timeMachine_fashion","timeMachine_fashion",true},
herogiftReader=1,levelLimitReader=1,levelUpExpReader=1,headFrameReader={"avatar_box","avatar_box",true},
mainTownSceneReader="MainTownSceneReader",expeditionReader={"timeMachine_expedition","timeMachine_expedition",true},
dailyCopyReader=1,copyStarConditionReader=1,copyChapterReader=1,copyReader=1,copyDefeatLinkReader=1,
stronghPosReader={"timeMachine_copy","timeMachine_stronghPos",true},dotaEliteReader=1,dotaConfigReader=1,
dotaMonsterReader=1,dotaPurgatoryReader=1,dotaRankReader={"timeMachine_dota","timeMachine_dota_rank",true},
shopConfigReader=1,shopWareTowerReader=1,shopTimeMachineTreasureReader=1,tmArenaConfigReader={"timeMachine_arena","timeMachine_challenge_config",true},
tmArenaRewardReader={"timeMachine_arena","timeMachine_challenge_reward",true},worldChampionConfigReader=1,
worldChampionGradeReader={"timeMachine_world_champion","timeMachine_worldChampionGrade",true},
worldChampionNpcReader={"timeMachine_world_champion","timeMachine_worldChampionNpc",true},
worldChampionRewardReader={"timeMachine_world_champion","timeMachine_worldChampionReward",true},
playerTitleReader=1,heroTitleReader={"timeMachine_player_title","timeMachine_hero_title",true},
achievementPlayerTitleReader={"timeMachine_player_title","timeMachine_achievement_playerTitle",true},
astrolabeReader=1,astrolabePageReader=1,armDarkGoldUpReader={"darkGold","arm_darkGold_data",true},
armGoldUpReader={"item_gold","arm_gold_data",true},armInfoReader=1,armPurpleGoldUpReader={"purpleGold","arm_purpleGold_data",true},
awakeFragmentInfoReader=1,awakeGoldUpReader={"timeMachine_arm_up","timeMachine_jewel_gold_data",true},
awakeInfoReader=1,awakeDarkGoldUpReader={"timeMachine_arm_up","timeMachine_jewel_darkGold_data",true},
awakePurpleGoldUpReader={"timeMachine_arm_up","timeMachine_jewel_purpleGold_data",true},
treasureGoldUpReader={"timeMachine_arm_up","timeMachine_treasure_gold_data",true},
treasureDarkGoldUpReader={"timeMachine_arm_up","timeMachine_treasure_darkGold_data",true},
treasurePurpleGoldUpReader={"timeMachine_arm_up","timeMachine_treasure_purpleGold_data",true},
babelTowerItemReader={"babelTower","babelTower_item",true},bagDBReader=1,directInfoReader=1,
fragmentInfoReader=1,godAnimalFragmentInfoReader="GodAnimalFragmentInfoReader",godAnimalInfoReader="GodAnimalInfoReader",
godArmDarkGoldUpReader={"timeMachine_arm_up","timeMachine_godarm_darkGold_data",true},
godArmPurpleGoldUpReader={"timeMachine_arm_up","timeMachine_godarm_purpleGold_data",true},
godFragmentInfoReader=1,godInfoReader=1,heroDestintyReader="HeroDestinyReader",heroDressReader={"timeMachine_dress_hero","timeMachine_dress_hero",true},
heroFragmentInfoReader=1,heroLegendFragmentInfoReader="HeroLegendFragmentInfoReader",heroLegendInfoReader="HeroLegendInfoReader",
heroGoldUpReader={"timeMachine_hero_up","timeMachine_hero_gold_data",true},heroDarkGoldUpReader={"timeMachine_hero_up","timeMachine_hero_darkGold_data",true},
protagonistDarkGoldUpReader={"timeMachine_hero_up","timeMachine_mainhero_darkGold_data",true},
heroPurpleGoldUpReader={"timeMachine_hero_up","timeMachine_hero_purpleGold_data",true},heroUnionReader={"timeMachine_hero_union","timeMachine_hero_union",true},
itemGodarmGemReader={"timeMachine_item_arm","timeMachine_item_godarm_gem",true},itemVirtualReader={"item","item_virtual",true},
monsterReader="MonsterReader",normalInfoReader=1,petDarkGoldUpReader={"darkGold","pet_darkGold_data",true},
petFragmentInfoReader="PetFragmentInfoReader",petInfoReader="PetInfoReader",petPurpleGoldUpReader={"purpleGold","pet_purpleGold_data",true},
priceIconReader=1,randgiftInfoReader="game.game_TM.dbReader_TM.RandGiftInfoReader",
treasureFragmentInfoReader=1,treasureInfoReader=1,heroGildGoldUpReader={"gildGold","hero_gildGold_data",true},
heroGildGoldGiftReader={"gildGold","hero_gildGold_gift",true},heroTrayGoldUpReader={"trayGold","hero_trayGold_data",true},
heroTrayGoldGiftReader={"trayGold","hero_trayGold_gift",true},awakeTrayGoldUpReader={"trayGold","jewel_trayGold_data",true},
awakeTrayGoldGiftReader={"trayGold","jewel_trayGold_gift",true},treasureTrayGoldUpReader={"trayGold","treasure_trayGold_data",true},
treasureTrayGoldGiftReader={"trayGold","treasure_trayGold_gift",true},armTrayGoldUpReader={"trayGold","arm_trayGold_data",true},
armTrayGoldGiftReader={"trayGold","arm_trayGold_gift",true},heroColorGoldUpReader={"timeMachine_colorGold","timeMachine_hero_colorGold_data",true},
heroColorGoldGiftReader={"timeMachine_colorGold","timeMachine_hero_colorGold_gift",true},
awakeColorGoldUpReader={"timeMachine_colorGold","timeMachine_jewel_colorGold_data",true},
awakeColorGoldGiftReader={"timeMachine_colorGold","timeMachine_jewel_colorGold_gift",true},
treasureColorGoldUpReader={"timeMachine_colorGold","timeMachine_treasure_colorGold_data",true},
treasureColorGoldGiftReader={"timeMachine_colorGold","timeMachine_treasure_colorGold_gift",true},
armColorGoldUpReader={"timeMachine_colorGold","timeMachine_arm_colorGold_data",true},
armColorGoldGiftReader={"timeMachine_colorGold","timeMachine_arm_colorGold_gift",true},
godArmColorGoldUpReader={"timeMachine_colorGold","timeMachine_godarm_colorGold_data",true},
godArmColorGoldGiftReader={"timeMachine_colorGold","timeMachine_godarm_colorGold_gift",true},
heroProgressReader={"timeMachine_hero_up","timeMachine_hero_progress",true},heroUpgradeReader={"timeMachine_hero_up","timeMachine_hero_upgrade",true},
wareHouseInfoReader={"timeMachine_item","timeMachine_item_normal_main",true},
timeMachinelinkConfigDBReader={"timeMachine_link_config","timeMachine_link_config",true},
sexTransferReader={"timeMachine_transfer_sex","timeMachine_transfer_sex",true},collectionConfigReader={"timeMachine_collection","timeMachine_collection_config",true},
collectionFashionReader={"timeMachine_collection","timeMachine_collection_fashion",true},
collectionFashionExReader={"timeMachine_collection","timeMachine_collection_fashionEx",true},
collectionPloyReader={"timeMachine_collection","timeMachine_collection_ploy",true},formationBookReader={"timeMachine_formationBook","timeMachine_formationBook",true},
heroUnlockReader={"timeMachine_achievement_hero","timeMachine_achievement_hero",true},heroEquipLinkReader=1,
clanCrossServerReader=1,clanCrossServerBuildReader=1,clanCrossServerPrivilegeReader=1,
clanCrossServerRenameReader={"timeMachine_clanCrossServer","timeMachine_cross_server_ClanRename",true},
treasureProgresRewardReader={"timeMachine_treasure","timeMachine_progress_reward",true},clanContendReader={"CommonDbNewReader","timeMachine_clanContend","timeMachine_clanContend_config",true},
superMapBuilderReader={"game.game_TM.dbReader_TM.SuperMapBuilderReader","timeMachine_clanContend","timeMachine_clanContend_build",true},
superMapCityReader={"CommonDbNewReader","timeMachine_clanContend","timeMachine_clanContend_city",true},
superMapRewardReader={"timeMachine_clanContend","timeMachine_clanContend_reward",true},superMapTaskReader={"timeMachine_clanContend","timeMachine_clanContend_task",true},
directRechargReader={"timeMachine_recharge_current","timeMachine_recharge_current",true},
clanBattleBossChallengeReader={"timeMachine_cleanBattleBoss","timeMachine_legion_BOSS",true},
clanBattleBossBuffReader={"timeMachine_cleanBattleBoss","timeMachine_legion_buffer",true},
clanBattleBossRankReader={"timeMachine_cleanBattleBoss","timeMachine_legion_rank",true},
timeMachineAdReader={"timeMachine_ad","timeMachine_ad",true},timeMachinePloyGiftRechargeReader={"timeMachine_ad","timeMachine_ployGift_recharge",true},
ployReader={"timeMachine_ploy","timeMachine_ploy",true},ployStarReader={"timeMachine_ploy","timeMachine_ploy_star",true},
ploySlotReader={"timeMachine_ploy","timeMachine_ploy_slot",true},ployFragmentInfoReader={"timeMachine_ploy","timeMachine_item_ploy_fragment",true},
legionCrossFreightCartReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_robGrainCart",true},
legionCrossFreightConfigReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_robGrainConfig",true},
legionCrossFreightRechargeReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_recharge",true},
legionCrossFreightRobGrainRechargeReader={"timeMachine_crossServerRobGrain","timeMachine_crossServer_robGrainRecharge",true},
hunshiAltarTechReader={"timeMachine_hunshiAltar","timeMachine_hunshi_technology",true},
hunshiAltarTechGiftReader={"timeMachine_hunshiAltar","timeMachine_hunshi_technology_gift",true},
greatSealFragmentInfoReader={"timeMachine_great_seal","timeMachine_item_great_seal_fragment",true},
greatSealInfoReader=1,}local TM_COMMON_FALLBACKS={ShopTimeMachineTreasureReader={"timeMachine_shop","timeMachine_treasure_ware",true},
}local _instantiating=rawget(_G,"__KESTREL_DB_INSTANTIATING__")if type(_instantiating)~="table"then
_instantiating={__loadingDepth=0}rawset(_G,"__KESTREL_DB_INSTANTIATING__",_instantiating)end local function _resolveReaderClass(field,modSpec)
local primary if modSpec==1 then primary="game.game_TM.dbReader_TM."..string.upper(string.sub(field,1,1))..string.sub(field,2)
elseif string.find(modSpec,"%.")or string.find(modSpec,"/")then primary=modSpec else primary="game.dbReader."..modSpec
end _instantiating.__loadingDepth=(_instantiating.__loadingDepth or 0)+1 local ok,cls=pcall(require,primary)
_instantiating.__loadingDepth=(_instantiating.__loadingDepth or 1)-1 if ok and type(cls)=="table"and type(cls.new)=="function"then
return cls end local tmShort=string.match(primary,"^game%.game_TM%.dbReader_TM%.(.+)$")if tmShort then
_instantiating.__loadingDepth=(_instantiating.__loadingDepth or 0)+1 local okMain,mainCls=pcall(require,"game.dbReader."..tmShort)
_instantiating.__loadingDepth=(_instantiating.__loadingDepth or 1)-1 if okMain and type(mainCls)=="table"and type(mainCls.new)=="function"then
return mainCls end local fb=TM_COMMON_FALLBACKS[tmShort]if fb then _instantiating.__loadingDepth=(_instantiating.__loadingDepth or 0)+1
local okCommon,commonCls=pcall(require,"game.dbReader.CommonDbReader")_instantiating.__loadingDepth=(_instantiating.__loadingDepth or 1)-1
if okCommon and type(commonCls)=="table"then return commonCls,fb end end end error("DatabaseManager_TM: failed to resolve reader module "..tostring(primary),2)
end local function _instantiateSpec(field,spec)if spec==1 or type(spec)=="string"then local cls,fbArgs=_resolveReaderClass(field,spec)
if fbArgs then return cls:new(fbArgs[1],fbArgs[2],fbArgs[3])end return cls:new()elseif type(spec)=="table"then
if#spec==3 and type(spec[3])=="boolean"then _instantiating.__loadingDepth=(_instantiating.__loadingDepth or 0)+1
local okCommon,commonCls=pcall(require,"game.dbReader.CommonDbReader")_instantiating.__loadingDepth=(_instantiating.__loadingDepth or 1)-1
if not okCommon then error(commonCls,2)end return commonCls:new(spec[1],spec[2],spec[3])end local cls=_resolveReaderClass(field,spec[1])
return cls:new(unpackFn(spec,2))end return nil end local function _clearSingleReaderCache(reader)if type(reader)~="table"then return end
if type(reader.clearCacheData)=="function"then pcall(reader.clearCacheData,reader)end rawset(reader,"_config",nil)
rawset(reader,"_tDBData",nil)rawset(reader,"recordMap",nil)if rawget(reader,"_normalChapterIds")~=nil then
rawset(reader,"_normalChapterIds",nil)rawset(reader,"_normalChapterTb",nil)rawset(reader,"_dtoTb",nil)end
end local function _getMainDatabaseManager(self)local okTm,tmCtx=pcall(require,"core.TMContext")local mainDb=(okTm and type(tmCtx)=="table"and type(tmCtx.getMain)=="function")
and tmCtx.getMain("databaseManager")or nil if mainDb==nil and type(rawget(_G,"g"))=="table"then mainDb=rawget(_G,"g").databaseManager
end if mainDb==nil or mainDb==self then local ok,mainCls=pcall(require,"game.manager.DatabaseManager")if ok and type(mainCls)=="table"and type(mainCls.ins)=="function"then
local okIns,insObj=pcall(mainCls.ins,mainCls)if okIns then mainDb=insObj end end end if mainDb==self then
return nil end return mainDb end local INSTANCE_MT={__index=function(tbl,key)local spec=READER_SPECS[key]
if spec~=nil then local guardKey="tm:"..tostring(key)if _instantiating[guardKey]or(_instantiating.__loadingDepth or 0)>0 then
return nil end _instantiating[guardKey]=true local ok,reader=pcall(_instantiateSpec,key,spec)
_instantiating[guardKey]=nil if not ok then error(reader,2)end if reader~=nil then rawset(tbl,key,reader)
local map=rawget(tbl,"_readers")if map then map[key]=reader end end return reader end local clsVal=_M_CLS[key]
if clsVal~=nil then return clsVal end local mainDb=_getMainDatabaseManager(tbl)if mainDb~=nil then return mainDb[key]
end return nil end,}function _wrapCrossRealmReader(tmReader,mainKey,dbSelf)if type(tmReader)~="table"or tmReader._crossRealmWrapped then return tmReader end tmReader._crossRealmWrapped=true local function _mainRdr(r)local mainDb=_getMainDatabaseManager(dbSelf)local mr=mainDb and mainDb[mainKey]if mr==nil and g and g.databaseManager then mr=g.databaseManager[mainKey]end if mr==r then return nil end return mr end local origGet=tmReader.getRowById tmReader.getRowById=function(r,id,notLog)local row=origGet(r,id,true)if row==nil then local mr=_mainRdr(r)if mr then row=mr:getRowById(id,notLog)end end return row end local origHas=tmReader.checkHasId if type(origHas)=="function"then tmReader.checkHasId=function(r,id)if origHas(r,id)then return true end local mr=_mainRdr(r)if mr and mr.checkHasId then return mr:checkHasId(id)end return false end end return tmReader end function ctor(self)self._readers={}setmetatable(self,INSTANCE_MT)self.fashionReader=_wrapCrossRealmReader(self.fashionReader,"fashionReader",self)self.heroDressReader=_wrapCrossRealmReader(self.heroDressReader,"heroDressReader",self)self.heroTitleReader=_wrapCrossRealmReader(self.heroTitleReader,"heroTitleReader",self)end
function new(self,...)if _ins~=nil then Logger.showFatal("DatabaseManager 是一个单例，不能手动初始化")end return super.new(self,...)
end _ins=nil function ins(self)if _ins==nil then local cls=(type(self)=="table"and rawget(self,"__type")=="class")and self or _M_CLS
_ins=cls:new()end return _ins end
function clearCache(self)local map=type(self)=="table"and rawget(self,"_readers")or nil if map then for _,reader in pairs(map)do
_clearSingleReaderCache(reader)end end end
function dispose(self)if type(self)=="table"then self:clearCache()local map=rawget(self,"_readers")if map then
for k in pairs(map)do rawset(self,k,nil)map[k]=nil end end end if _ins==self or self==_M_CLS then _ins=nil
end end
