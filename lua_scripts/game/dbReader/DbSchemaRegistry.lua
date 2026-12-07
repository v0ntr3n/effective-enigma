local DbSchemaRegistry=rawget(_G,"DbSchemaRegistry")if type(DbSchemaRegistry)~="table"then DbSchemaRegistry={}end local
rawget,rawset,type,pairs,ipairs,setmetatable,getmetatable=rawget,rawset,type,pairs,ipairs,setmetatable,getmetatable
DbSchemaRegistry.SCHEMAS={AchievementPlayerTitleReader={db="player_title",table="achievement_playerTitle",cache=true},
ActLanternRiddlesDBReader={db="activity",table="activity_lanternriddles_question",aliases={"getLanternRiddlesById"}},
ActMonsterNianCopyChapterReader={db="actMonsterNian",table="copy_monster_nian",base=
"game.dbReader.CopyChapterBaseReader",cache=true,dtoField="ActMonsterNianCopyChapterDto",dtoMod=
"game.modules.actMonsterNian.ActMonsterNianCopyChapterDto"},ActivityStarCodeReader={db="starPlay",table="starPlay_gift",
aliases={"getInfoById"}},ActivityStarLevelReader={db="starPlay",table="starPlay_sign",cache=false,aliases={"getInfoById"
},starNodeGetters=true},ActivityStarRainReader={db="starPlay",table="activity_red_packet",aliases={"getInfoById"}},
ActivityStarReader={db="starPlay",table="starPlay_config",cache=false,aliases={"getInfoById"},starNodeGetters=true},
AnimalConfigReader={db="animal_config",table="animal_config"},AnimalReader={db="animal",table="animal"},ArenaCsReader={
db="arenaCs",table="world_arena"},ArenaGradationReader={db="arena",table="arena_gradation",cache=true},ArenaRewardReader
={db="arena",table="arena_reward",cache=true},ArenaWareReader={db="shop",table="arena_ware",cache=true},ArmInfoReader={
db="item",table="item_arm",base="game.dbReader.AttrMapBaseReader",aliases={"getArmInfoById"},attrMaps={{"attrBaseMap",
"base_ids",false},{"attrGrowMap","grow_ids",false}},emptyMaps={"attrProgressBaseMap","attrProgressGrowMap"}},
ArmWashReader={db="euquipment_wash",table="euquipment_wash"},AwakeCopyReader={db="awakeCopy",table="awakeCopy"},
AwakeFragmentInfoReader={db="item",table="item_jewel_fragment",base="game.dbReader.FragmentBaseReader"},BagDBReader={db=
"bag",table="bag",aliases={"getBagById"},allMapMethod="getAllBagConfig"},BattleConfigReader={db="fightBaseData",table=
"battle_config",encrypt=true,aliases={"getInfoById"}},BingFuBookReader={db="common",table="bingfu_book",base=
"game.dbReader.BookBaseReader",cache=true},BingFuInfoReader={db="bingfu",table="bingfu",base=
"game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false},{
"attrProgressAddMap","progress_add",false}}},BrochureCopyConfigReader={db="brochure",table="brochureCopy_config"},
BrochureCopyEventReader={db="brochure",table="brochureCopy_event"},BrochureCopyGiftReader={db="brochure",table=
"brochureCopy_gift"},BrochureCopyMainReader={db="brochure",table="brochureCopy_main"},BrochureCopyRankListReader={db=
"brochure",table="brochureCopy_rankList"},BrochureFragmentInfoReader={db="item",table="item_brochure_fragment",base=
"game.dbReader.FragmentBaseReader"},BrochureInfoReader={db="item",table="item_brochure",base=
"game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false}}},
Buff_conditionReader={db="fightBaseData",table="buff_condition",aliases={"getInfoById"}},ChessConfigReader={db="chess",
table="chess_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},ChickenConfigerReader={db=
"chicken_city",table="chicken_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},
ClanCopyRewardReader={db="clan",table="clan_copy_reward",guardedAliases={"getRewardById"}},ClanCrossServerBuildReader={
db="clanCrossServer",table="cross_server_clan_build",base="game.dbReader.ClanBuildReader"},
ClanCrossServerPrivilegeReader={db="clanCrossServer",table="cross_server_clan_privilege",base=
"game.dbReader.ClanPrivilegeReader",fields={_eldersCol="appointerpost_4",_viceLeaderCol="appointerpost_2"}},
ClanCrossServerReader={db="clanCrossServer",table="cross_server_clan",base="game.dbReader.ClanReader"},ClanStronghReader
={db="clan",table="clan_strongh",guardedAliases={"getStronghById"}},ContestConfigReader={db="contest",table=
"contest_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},CultivateReader={db="develop",table=
"develop",cache=false,aliases={"getInfoById"}},DarkGoldCopyChapterReader={db="darkGold",table="copy_darkGold",base=
"game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="DarkGoldCopyChapterDto",dtoMod=
"game.modules.darkGoldCopy.struct.DarkGoldCopyChapterDto"},DestinyReader={db="new_destiny",table="new_destiny"},
DirectInfoReader={db="item",table="item_direct",aliases={"getDirectInfoById"}},DiscoverEliteReader={db="discover",table=
"discover_elite",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDiscoverEliteDataByMaxNum"},
DiscoverEnemyReader={db="discover",table="discover_enemy",aliases={"getDiscoverEnemyById"}},DotaEliteReader={db="dota",
table="dota_elite",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDotaEliteDataByMaxNum"},
DotaPurgatoryReader={db="dota",table="dota_purgatory",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod=
"getDotaPurgatoryDataByMaxNum"},DrinkReader={db="drink",table="drink",cache=true,aliases={"getTaskInfoById"}},
ExpeditionReader={db="expedition",table="expedition",cache=false,aliases={"getInfoById"}},FightDialogReader={db=
"fightBaseData",table="battle_dialog",aliases={"getInfoById"}},FormationRecoReader={db="formation_recommend",table=
"formation_recommend",cache=true},GemInfoReader={db="item",table="item_gem"},GoFoodConfigReader={db="smallGame",table=
"smallgame_config",base="game.dbReader.AllDbDataBaseReader"},GoFoodReader={db="go_food",table="gofood",base=
"game.dbReader.AllDbDataBaseReader"},GodAnimalBookReader={db="common",table="godAnimal_book",base=
"game.dbReader.BookBaseReader",cache=true},GodAnimalFragmentInfoReader={db="item",table="item_godAnimal_fragment",base=
"game.dbReader.FragmentBaseReader"},GodAnimalInfoReader={db="item",table="item_godAnimal",base=
"game.dbReader.AttrMapBaseReader",spiritExpGoods=true,attrMaps={{"attrBaseMap","base_ids",false},{"attrReinforceMap",
"grow_ids",false},{"attrStarMap","star_ids",false},{"attrProgressMap","progress_ids",false}}},GodArmBookGiftReader={db=
"godarm_book",table="godarm_book_talentGift",cache=true},GodArmBookReader={db="godarm_book",table="godarm_book",base=
"game.dbReader.BookBaseReader",cache=true,fields={_bookAllowNil=true}},GodArmBookStarReader={db="godarm_book",table=
"godarm_book_star",cache=true},GodFragmentInfoReader={db="item",table="item_godarm_fragment",base=
"game.dbReader.FragmentBaseReader",aliases={"getFragmentInfoById"}},GodInfoReader={db="item",table="item_godarm",base=
"game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false}},emptyMaps={"attrGrowMap",
"attrProgressBaseMap","attrProgressGrowMap"}},HalidomInfoReader={db="item",table="item_halidom_fragment"},
HalidomSysReader={db="halidom",table="halidom",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap",
"base_ids",false},{"attrGrowMap","grow_ids",false},{"attrProgressAddMap","progress_add",false}}},HalidomSystemGiftReader
={db="halidom",table="halidom_system"},HandiworkReader={db="castle",table="commodity",base="game.dbReader.ForgeReader"},
HeroCultivateReader={db="develop",table="develop",aliases={"getRecodeById"}},HeroDressBookReader={db="dress_hero",table=
"dress_herobook",base="game.dbReader.BookBaseReader",cache=true},HeroDressReader={db="dress_hero",table="dress_hero",
cache=true},HeroLegendBookReader={db="heroLegend",table="heroLegend",cache=true},HeroLegendChapterReader={db=
"heroLegend",table="heroLegend_main",cache=true},HeroLegendCopyChapterReader={db="heroLegend",table="copy_heroLegend",
base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="HeroLegendCopyChapterDto",
dtoMod="game.struct.heroLegend.HeroLegendCopyChapterDto"},HeroLegendFragmentInfoReader={db="item",table=
"item_heroLegend_fragment",base="game.dbReader.FragmentBaseReader"},HeroLegendInfoReader={db="item",table=
"item_heroLegend"},HeroLegendRaffleReader={db="heroLegend",table="heroLegend_raffle",cache=true},
HeroStoryDressBookReader={db="dress_hero",table="dress_heroStory_book",base="game.dbReader.BookBaseReader",cache=true},
HeroTitleReader={db="player_title",table="hero_title",cache=true},HerogiftReader={db="herogift",table="herogift"},
HunYuInfoReader={db="hunyu",table="item_hunyu",base="game.dbReader.HunShiInfoReader"},IllustrationReader={db=
"formation_recommend",table="illustration",cache=true},ImageIntroductionReader={db="common",table="image_introduction",
cache=true},IntroductionReader={db="common",table="introduction",cache=true},JointSkillCopyChapterReader={db=
"jointSkill",table="copy_jointSkill",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,
dtoField="JointSkillCopyChapterDto",dtoMod="game.modules.jointSkillCopy.struct.JointSkillCopyChapterDto"},
JointSkillInfoReader={db="jointSkill",table="jointSkill",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap"
,"base_ids",false},{"attrGrowMap","grow_ids",false}}},KingRoadCopyChapterReader={db="copy_dungeon",table="copy_dungeon",
base="game.dbReader.CopyChapterBaseReader",cache=true,dtoField="KingRoadCopyChapterDto",dtoMod=
"game.modules.kingRoad.KingRoadCopyChapterDto"},LevelLimitReader={db="level_limit",table="level_limit",base=
"game.dbReader.SingletonConfigBaseReader"},LinkConfigDBReader={db="link_config",table="link_config"},
MillionQuizRewardReader={db="millionQuiz",table="millionQuiz_reward"},MineConfigReader={db="mine",table="mine_config",
cache=true},MineCsConfigReader={db="mineCs",table="mineCs_config",cache=true},MineCsPageReader={db="mineCs",table=
"mineCs_page",cache=true},MineCsPropReader={db="mineCs",table="mineCs_prop",cache=true},MineCsTechReader={db="mineCs",
table="mineCs_tech",cache=true},MinePageReader={db="mine",table="mine_page",cache=true},MinePropReader={db="mine",table=
"mine_prop",cache=true},MineTechReader={db="mine",table="mine_tech",cache=true},MissileReader={db="fightBaseData",table=
"missile",aliases={"getInfoById"}},MonsterTmplReader={db="monster",table="monster_tmpl"},PetBookGiftReader={db=
"pet_book",table="pet_book_talentGift",cache=true},PetBookReader={db="pet_book",table="pet_book",base=
"game.dbReader.BookBaseReader",cache=true},PetBookStarReader={db="pet_book",table="pet_book_star",cache=true},
PetFragmentInfoReader={db="item",table="item_pet_fragment",base="game.dbReader.FragmentBaseReader"},PetInfoReader={db=
"item",table="item_pet",base="game.dbReader.AttrMapBaseReader",spiritExpGoods=true,attrMaps={{"attrBaseMap","base_ids",
false},{"attrGrowMap","grow_ids",false},{"attrProgressAddMap","progress_add",false},{"attrBreakMap","break_attrs",true}}
},PillCopyChapterReader={db="pillCopy",table="copy_pill",base="game.dbReader.CopyChapterBaseReader",cache=true,
hasNotRequiredChapter=true,dtoField="PillCopyChapterDto",dtoMod="game.modules.pillCopy.struct.PillCopyChapterDto"},
RagePicReader={db="fightBaseData",table="rage_pic",aliases={"getInfoById"}},RandGiftInfoReader={db="item",table=
"item_randgift",aliases={"getRandGiftInfoById"}},RebelRankRewardReader={db="rebel",table="rebel_rank_reward",cache=true}
,RebelReader={db="rebel",table="rebel",cache=true},RobGrainCartReader={db="clan",table="clan_robGrainCart",cache=true},
RobGrainConfigReader={db="clan",table="clan_robGrainConfig",cache=true},RobGrainRankRewardReader={db="clan",table=
"clan_robGrain_rankReward",cache=true},RobTreasureReader={db="rob_treasure",table="rob_treasure",cache=true},
ShopConfigReader={db="shop",table="shop_config",aliases={"getShopConfigById"},allMapMethod="getAllShopConfig"},
ShopSoulWareReader={db="shop",table="soul_ware"},ShopUnifyWorldReader={db="shop",table="unifyworldshop_ware",aliases={
"getShopItemById"}},ShopWareArenaReader={db="shop",table="arena_ware",aliases={"getShopWareItemById"}},
ShopWareCrossBattleReader={db="shop",table="cross_battle_ware",aliases={"getShopWareItemById"}},ShopWareDevilCopyReader=
{db="devil",table="devil_copy_ware",aliases={"getShopWareItemById"}},ShopWareFirstRideReader={db="shop",table=
"first_ride_ware",aliases={"getShopItemById"}},ShopWareGodAnimalReader={db="shop",table="godAnimal_ware",aliases={
"getShopWareItemById"}},ShopWareGodReader={db="shop",table="godarm_ware",aliases={"getShopWareItemById"}},
ShopWareHonourReader={db="shop",table="honour_ware",aliases={"getShopWareItemById"}},ShopWarePetReader={db="shop",table=
"pet_ware",aliases={"getShopWareItemById"}},ShopWareReader={db="shop",table="ware",aliases={"getShopItemById"}},
ShopWareRenownReader={db="shop",table="renown_ware",aliases={"getShopWareItemById"}},ShopWareSoaringCopyReader={db=
"soaring",table="soaring_copy_ware",aliases={"getShopWareItemById"}},ShopWareSoloReader={db="shop",table="legend_ware",
aliases={"getShopWareItemById"}},ShopWareSteryReader={db="shop",table="mystery_ware",aliases={"getShopItemById"}},
ShopWareTowerReader={db="shop",table="tower_ware",aliases={"getShopWareItemById"}},ShopWareUnifyWorldReader={db="shop",
table="unifyworldshop_ware",aliases={"getShopItemById"}},SkillGodAnimalReader={db="godAnimal",table="skill_godAnimal",
cache=true},SmallGameConfigReader={db="smallGame",table="smallgame_config",base="game.dbReader.AllDbDataBaseReader"},
SmallGameReader={db="smallGame",table="smallgame",base="game.dbReader.AllDbDataBaseReader"},SpiritBookReader={db=
"spirit_book",table="spirit_book",base="game.dbReader.BookBaseReader",cache=true},SpiritBookStarReader={db="spirit_book"
,table="spirit_book_star",cache=true},StarSoulConfigInfoReader={db="starSoul",table="starsoul_config",base=
"game.dbReader.SingletonConfigBaseReader"},StarSoulInfoReader={db="starSoul",table="starSoul"},StarSoulPageInfoReader={
db="starSoul",table="starSoul_page"},StarSoulSkillInfoReader={db="starSoul",table="starSoul_skill"},StatueCopyReader={db
="statueCopy",table="copy_statue",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,
dtoField="StatueCopyChapterDto",dtoMod="game.modules.statueCopy.struct.StatueCopyChapterDto"},SuperMapCopyBuilderReader=
{db="clanContendCopy",table="crossServerCopy_build",base="game.dbReader.SuperMapBuilderReader"},
SuperMapFodderBuilderReader={db="fodderBattle",table="fodderBattle_build",base="game.dbReader.SuperMapBuilderReader"},
SuperMapRobBuilderReader={db="clanContendRob",table="clanContendRob_build",base="game.dbReader.SuperMapBuilderReader"},
TargetReader={db="fightBaseData",table="target",aliases={"getInfoById"}},TaskReader={db="mission",table="mission",cache=
false,aliases={"getTaskInfoById"}},TeamReader={db="team",table="team"},TopAnimalFragmentInfoReader={db="topAnimal",table
="item_topAnimal_fragment",base="game.dbReader.FragmentBaseReader"},TopAnimalInfoReader={db="topAnimal",table=
"item_topAnimal",base="game.dbReader.AttrMapBaseReader",spiritExpGoods=true,attrMaps={{"attrBaseMap","base_ids",false},{
"attrReinforceMap","grow_ids",false},{"attrStarMap","star_ids",false}},emptyMaps={"attrProgressMap"}},TopkingTaskReader=
{db="topKing",table="topKing_task"},TownNpcReader={db="town_npc",table="town_npc",cache=false,aliases={"getInfoById"}},
TownReader={db="town",table="town",cache=false,aliases={"getTownInfoById"}},TradeBusinessReader={db="trade",table=
"business",cache=true},TradeMerchantReader={db="trade",table="merchant",cache=true},TreasureFragmentInfoReader={db=
"item",table="item_treasure_fragment",base="game.dbReader.FragmentBaseReader",aliases={"getBluePrintInfoById"}},
WorldChampionConfigReader={db="world_champion",table="world_champion_config",base=
"game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},YanWuFragmentInfoReader={db="item",table=
"item_yanwu_fragment",base="game.dbReader.FragmentBaseReader"},YanWuSoulReader={db="item",table="item_yanwu_soul"},
YanWuSuitReader={db="item",table="item_yanwu_suit"},}DbSchemaRegistry.TM_SCHEMAS={ArmInfoReader={db=
"timeMachine_item_arm",table="timeMachine_item_arm",base="game.dbReader.ArmInfoReader"},AstrolabePageReader={db=
"timeMachine_destiny",table="timeMachine_destiny_page",base="game.dbReader.AstrolabePageReader"},AstrolabeReader={db=
"timeMachine_destiny",table="timeMachine_destiny",base="game.dbReader.AstrolabeReader"},AwakeFragmentInfoReader={db=
"timeMachine_item_arm",table="timeMachine_item_jewel_fragment",base="game.dbReader.FragmentBaseReader"},AwakeInfoReader=
{db="timeMachine_item_arm",table="timeMachine_item_jewel",base="game.dbReader.AwakeInfoReader"},BagDBReader={db=
"timeMachine_bag",table="timeMachine_bag",base="game.dbReader.BagDBReader"},ClanCrossServerBuildReader={db=
"timeMachine_clanCrossServer",table="timeMachine_cross_server_clan_build",base="game.dbReader.ClanBuildReader"},
ClanCrossServerPrivilegeReader={db="timeMachine_clanCrossServer",table="timeMachine_cross_server_clan_privilege",base=
"game.dbReader.ClanPrivilegeReader",fields={_eldersCol="appointerpost_4",_viceLeaderCol="appointerpost_2"}},
ClanCrossServerReader={db="timeMachine_clanCrossServer",table="timeMachine_cross_server_clan",base=
"game.dbReader.ClanReader"},CopyDefeatLinkReader={db="timeMachine_copy_small",table="timeMachine_defeat",base=
"game.dbReader.CopyDefeatLinkReader"},CopyStarConditionReader={db="copy_small",table="get_star",base=
"game.dbReader.CopyStarConditionReader"},DirectInfoReader={db="timeMachine_item",table="timeMachine_item_direct",aliases
={"getDirectInfoById"}},DotaConfigReader={db="timeMachine_dota",table="timeMachine_dota_config",base=
"game.dbReader.DotaConfigReader"},DotaEliteReader={db="timeMachine_dota",table="timeMachine_dota_elite",base=
"game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDotaEliteDataByMaxNum"},DotaMonsterReader={db="timeMachine_dota",
table="timeMachine_dota_monster",base="game.dbReader.DotaMonsterReader"},DotaPurgatoryReader={db="timeMachine_dota",
table="timeMachine_dota_purgatory",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDotaPurgatoryDataByMaxNum"
},FragmentInfoReader={db="timeMachine_item_arm",table="timeMachine_item_fragment",base=
"game.dbReader.FragmentInfoReader"},GodFragmentInfoReader={db="timeMachine_item_arm",table=
"timeMachine_item_godarm_fragment",base="game.dbReader.FragmentBaseReader",aliases={"getFragmentInfoById"}},
GodInfoReader={db="timeMachine_item_arm",table="timeMachine_item_godarm",base="game.dbReader.GodInfoReader"},
GreatSealInfoReader={db="timeMachine_great_seal",table="timeMachine_great_seal",base="game.dbReader.GreatSealInfoReader"
},HeroFragmentInfoReader={db="timeMachine_hero",table="timeMachine_item_soul",base=
"game.dbReader.HeroFragmentInfoReader"},HeroReader={db="timeMachine_hero",table="timeMachine_hero",base=
"game.dbReader.HeroReader"},HerogiftReader={db="herogift",table="herogift"},LevelLimitReader={db=
"timeMachine_level_limit",table="timeMachine_level_limit",base="game.dbReader.SingletonConfigBaseReader"},
NormalInfoReader={db="timeMachine_item",table="timeMachine_item_normal",base="game.dbReader.NormalInfoReader"},
OpenSwitchReader={db="timeMachine_function_node",table="timeMachine_function_node",base="game.dbReader.OpenSwitchReader"
},PlayerTitleReader={db="timeMachine_player_title",table="timeMachine_player_title",base=
"game.dbReader.PlayerTitleReader"},PriceIconReader={db="timeMachine_priceicon",table="timeMachine_resource_des",base=
"game.dbReader.PriceIconReader"},RandGiftInfoReader={db="timeMachine_item",table="timeMachine_item_randgift",aliases={
"getRandGiftInfoById"}},ShopConfigReader={db="timeMachine_shop",table="timeMachine_shop_config",base=
"game.dbReader.ShopConfigReader"},ShopTimeMachineTreasureReader={db="timeMachine_shop",table="timeMachine_treasure_ware"
,aliases={"getShopWareItemById"}},ShopWareTowerReader={db="timeMachine_shop",table="timeMachine_tower_ware",aliases={
"getShopWareItemById"}},SuperMapBuilderReader={db="timeMachine_clanContend",table="timeMachine_clanContend_build",base=
"game.dbReader.SuperMapBuilderReader"},TownReader={db="town",table="town",cache=false,aliases={"getTownInfoById"}},
TreasureFragmentInfoReader={db="timeMachine_item_arm",table="timeMachine_item_treasure_fragment",base=
"game.dbReader.FragmentBaseReader",aliases={"getBluePrintInfoById"}},TreasureInfoReader={db="timeMachine_item_arm",table
="timeMachine_item_treasure",base="game.dbReader.TreasureInfoReader"},WorldChampionConfigReader={db=
"timeMachine_world_champion",table="timeMachine_worldChampionConfig",base="game.dbReader.WorldChampionConfigReader"},}
local function _normalizeReaderMod(modName)local s=tostring(modName or"")local short=string.match(s,"([^%.%/]+)$")or s
if string.find(s,"dbReader_TM",1,true)or string.find(string.lower(s),"dbreader_tm",1,true)then return short,
"game.game_TM.dbReader_TM."..short,"game/game_TM/dbReader_TM/"..short,true end return short,"game.dbReader."..short,
"game/dbReader/"..short,false end local function _ensureGlobalSlot(short,cls,isTM)local gGame=rawget(_G,"game")if type(
gGame)~="table"then gGame={};rawset(_G,"game",gGame)end local parent=gGame if isTM then local gTM=rawget(gGame,"game_TM"
)if type(gTM)~="table"then gTM={};rawset(gGame,"game_TM",gTM)end;parent=gTM end local subKey=isTM and"dbReader_TM"or
"dbReader"local gDb=rawget(parent,subKey)if type(gDb)~="table"then gDb={};rawset(parent,subKey,gDb)end if cls~=nil then
rawset(gDb,short,cls)rawset(_G,(isTM and"game/game_TM/dbReader_TM/"or"game/dbReader/")..short,cls)end return rawget(gDb,
short)end local function _attachStarNodeGetters(cls)function cls.getNodeNameById(self,id)return self:getInfoById(id)[
"name"]end function cls.getNodeIconById(self,id)return self:getInfoById(id)["icon"]end function cls.getNodePriorityById(
self,id)return self:getInfoById(id)["arrange_priority"]end end function DbSchemaRegistry.createReaderClass(modName,spec)
local short,dotName,slashName,isTM=_normalizeReaderMod(modName)spec=spec or(isTM and DbSchemaRegistry.TM_SCHEMAS[short]
or DbSchemaRegistry.SCHEMAS[short])if type(spec)~="table"then error(
"DbSchemaRegistry.createReaderClass: unknown schema "..tostring(modName),2)end local existing=_ensureGlobalSlot(short,
nil,isTM)local cls=(type(existing)=="table"and existing)or{}local baseCls=require(spec.base or
"game.dbReader.BaseDBReader")baseCls:extend_table(dotName,cls)cls._M=cls cls._NAME=dotName cls._PACKAGE=isTM and
"game.game_TM.dbReader_TM."or"game.dbReader."if type(package)=="table"and type(package.seeall)=="function"then package.
seeall(cls)end local dbCfg={databaseName=spec.db,tableName=spec.table}cls._dbConfig=dbCfg function cls.getDBNameConfig(
self)return self._dBNameConfig or self._dbConfig or dbCfg end if spec.cache~=nil then local cacheFlag=spec.cache
function cls.isCacheData(self)if self._isCache~=nil then return self._isCache end return cacheFlag end end if spec.
encrypt~=nil then local encFlag=spec.encrypt function cls.isEncryptNumber(_self)return encFlag end end if spec.aliases
then for i=1,#spec.aliases do local fnName=spec.aliases[i]cls[fnName]=function(self,id)return self:getRowById(id)end end
end if spec.guardedAliases then for i=1,#spec.guardedAliases do local fnName=spec.guardedAliases[i]cls[fnName]=function(
self,id)if id then return self:getRowById(id)end end end end if spec.fields then for k,v in pairs(spec.fields)do cls[k]=
v end end if spec.attrMaps then cls._attrMaps=spec.attrMaps end if spec.emptyMaps then cls._emptyMaps=spec.emptyMaps end
if spec.spiritExpGoods then cls.getSpiritExpGoodsTb=baseCls._getSpiritExpGoodsTbImpl end if spec.hasDbByKey then cls.
getDbByKey=baseCls._getDbByKeyImpl end if spec.dtoMod then cls._dtoMod=spec.dtoMod if spec.dtoField then local dtoField,
dtoMod=spec.dtoField,spec.dtoMod local mt=getmetatable(cls)local prevIdx=mt and mt.__index if type(mt)=="table"then mt.
__index=function(t,k)if k==dtoField then local d=require(dtoMod)rawset(cls,dtoField,d)cls._dtoCls=d return d end if
type(prevIdx)=="function"then return prevIdx(t,k)end if type(prevIdx)=="table"then return prevIdx[k]end return _G[k]end
end end end if spec.hasNotRequiredChapter then cls.getNotRequiredChapter=baseCls._getNotRequiredChapterImpl end if spec.
maxFloorMethod then cls[spec.maxFloorMethod]=baseCls._getDataByMaxNum end if spec.allMapMethod then cls[spec.
allMapMethod]=function(self)local ids=self:getAllIds()local out={}for _,id in pairs(ids)do out[id]=self:getRowById(id)
end return out end end if spec.starNodeGetters then _attachStarNodeGetters(cls)end rawset(cls,"_ins",nil)function cls.
ins(self)local target=(type(self)=="table"and rawget(self,"__type")=="class")and self or cls if rawget(target,"_ins")==
nil then rawset(target,"_ins",target:new())end return rawget(target,"_ins")end _ensureGlobalSlot(short,cls,isTM)package.
loaded[dotName]=cls package.loaded[slashName]=cls local gTbl=rawget(_G,"g")if type(gTbl)=="table"and type(gTbl.__loaded)
=="table"then gTbl.__loaded[slashName]=gTbl.__loaded[slashName]or 0 gTbl.__loaded[dotName]=gTbl.__loaded[dotName]or 0
end return cls end local function _regGroup(preload,pk,tbl,isTM)local c=0 local dotPfx=isTM and
"game.game_TM.dbReader_TM."or"game.dbReader."local slashPfx=isTM and"game/game_TM/dbReader_TM/"or"game/dbReader/"for
short,spec in pairs(tbl)do local dotName,slashName=dotPfx..short,slashPfx..short local function loader(_name)local
loaded=package.loaded[dotName]if type(loaded)~="table"then loaded=package.loaded[slashName]end if type(loaded)=="table"
then package.loaded[dotName]=loaded package.loaded[slashName]=loaded _ensureGlobalSlot(short,loaded,isTM)return loaded
end return DbSchemaRegistry.createReaderClass(dotName,spec)end preload[dotName]=loader preload[slashName]=loader if pk
then pk._loaders[dotName]=loader pk._loaders[slashName]=loader pk._ciLoaders[string.lower(slashName)]=loader end c=c+1
end return c end function DbSchemaRegistry.installPreloads()local preload=package and package.preload if type(preload)~=
"table"then return 0 end local pk=rawget(_G,"__KESTREL_PACKS_CACHE__")if type(pk)~="table"or type(pk._loaders)~="table"
then pk=nil end local count=_regGroup(preload,pk,DbSchemaRegistry.SCHEMAS,false)+_regGroup(preload,pk,DbSchemaRegistry.
TM_SCHEMAS,true)local function emptyStubLoader()package.loaded["game.dbReader.DevelopReader"]=true package.loaded[
"game/dbReader/DevelopReader"]=true return true end preload["game.dbReader.DevelopReader"]=preload[
"game.dbReader.DevelopReader"]or emptyStubLoader preload["game/dbReader/DevelopReader"]=preload[
"game/dbReader/DevelopReader"]or emptyStubLoader return count end function DbSchemaRegistry.get(modName)DbSchemaRegistry
.installPreloads()local short,dotName,_,isTM=_normalizeReaderMod(modName)if type(package.loaded[dotName])=="table"then
return package.loaded[dotName]end return DbSchemaRegistry.createReaderClass(dotName,isTM and DbSchemaRegistry.TM_SCHEMAS
[short]or DbSchemaRegistry.SCHEMAS[short])end rawset(_G,"DbSchemaRegistry",DbSchemaRegistry)_ensureGlobalSlot(
"DbSchemaRegistry",DbSchemaRegistry,false)package.loaded["game.dbReader.DbSchemaRegistry"]=DbSchemaRegistry package.
loaded["game/dbReader/DbSchemaRegistry"]=DbSchemaRegistry return DbSchemaRegistry
