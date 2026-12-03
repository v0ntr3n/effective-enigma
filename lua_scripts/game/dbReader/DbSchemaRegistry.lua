local DbSchemaRegistry=rawget(_G,"DbSchemaRegistry")
if type(DbSchemaRegistry)~="table"then
DbSchemaRegistry={}
end
local rawget=rawget
local rawset=rawset
local type=type
local pairs=pairs
local ipairs=ipairs
local setmetatable=setmetatable
local getmetatable=getmetatable
DbSchemaRegistry.SCHEMAS={
AchievementPlayerTitleReader={db="player_title",table="achievement_playerTitle",cache=true},
ActLanternRiddlesDBReader={db="activity_lanternriddles_question",table="activity_lanternriddles_questio",aliases={"getLanternRiddlesById"}},
ActMonsterNianCopyChapterReader={db="actMonsterNian",table="copy_monster_nian",base="game.dbReader.CopyChapterBaseReader",cache=true,dtoField="ActMonsterNianCopyChapterDto",dtoMod="game.modules.actMonsterNian.ActMonsterNianCopyChapterDto"},
ActivityStarCodeReader={db="starPlay",table="starPlay_gift",aliases={"getInfoById"}},
ActivityStarLevelReader={db="starPlay",table="starPlay_sign",cache=false,aliases={"getInfoById"},starNodeGetters=true},
ActivityStarRainReader={db="starPlay",table="activity_red_packet",aliases={"getInfoById"}},
ActivityStarReader={db="starPlay",table="starPlay_config",cache=false,aliases={"getInfoById"},starNodeGetters=true},
AnimalConfigReader={db="animal_config",table="animal_config"},
AnimalReader={db="animal",table="animal"},
ArenaCsReader={db="arenaCs",table="world_arena"},
ArenaGradationReader={db="arena",table="arena_gradation",cache=true},
ArenaRewardReader={db="arena",table="arena_reward",cache=true},
ArenaWareReader={db="arena",table="arena_ware",cache=true},
ArmInfoReader={db="item",table="item_arm",base="game.dbReader.AttrMapBaseReader",aliases={"getArmInfoById"},attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false}},emptyMaps={"attrProgressBaseMap","attrProgressGrowMap"}},
ArmWashReader={db="euquipment_wash",table="euquipment_wash"},
AwakeCopyReader={db="awakeCopy",table="awakeCopy"},
AwakeFragmentInfoReader={db="item",table="item_jewel_fragment",base="game.dbReader.FragmentBaseReader"},
BagDBReader={db="bag",table="bag",aliases={"getBagById"},allMapMethod="getAllBagConfig"},
BattleConfigReader={db="fightBaseData",table="battle_config",encrypt=true,aliases={"getInfoById"}},
BingFuBookReader={db="common",table="bingfu_book",base="game.dbReader.BookBaseReader",cache=true},
BingFuInfoReader={db="bingfu",table="bingfu",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false},{"attrProgressAddMap","progress_add",false}}},
BrochureCopyConfigReader={db="brochure",table="brochureCopy_config"},
BrochureCopyEventReader={db="brochure",table="brochureCopy_event"},
BrochureCopyGiftReader={db="brochure",table="brochureCopy_gift"},
BrochureCopyMainReader={db="brochure",table="brochureCopy_main"},
BrochureCopyRankListReader={db="brochure",table="brochureCopy_rankList"},
BrochureFragmentInfoReader={db="item",table="item_brochure_fragment",base="game.dbReader.FragmentBaseReader"},
BrochureInfoReader={db="item",table="item_brochure",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false}}},
Buff_conditionReader={db="fightBaseData",table="buff_condition",aliases={"getInfoById"}},
ChessConfigReader={db="chess",table="chess_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},
ChickenConfigerReader={db="chicken_city",table="chicken_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},
ClanCopyRewardReader={db="clan",table="clan_copy_reward",guardedAliases={"getRewardById"}},
ClanCrossServerBuildReader={db="clanCrossServer",table="cross_server_clan_build",base="game.dbReader.ClanBuildReader"},
ClanCrossServerPrivilegeReader={db="clanCrossServer",table="cross_server_clan_privilege",base="game.dbReader.ClanPrivilegeReader",fields={_eldersCol="appointerpost_4",_viceLeaderCol="appointerpost_2"}},
ClanCrossServerReader={db="clanCrossServer",table="cross_server_clan",base="game.dbReader.ClanReader"},
ClanStronghReader={db="clan",table="clan_strongh",guardedAliases={"getStronghById"}},
ContestConfigReader={db="contest",table="contest_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},
CultivateReader={db="develop",table="develop",cache=false,aliases={"getInfoById"}},
DarkGoldCopyChapterReader={db="darkGold",table="copy_darkGold",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="DarkGoldCopyChapterDto",dtoMod="game.modules.darkGoldCopy.struct.DarkGoldCopyChapterDto"},
DestinyReader={db="new_destiny",table="new_destiny"},
DirectInfoReader={db="item",table="item_direct",aliases={"getDirectInfoById"}},
DiscoverEliteReader={db="discover",table="discover_elite",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDiscoverEliteDataByMaxNum"},
DiscoverEnemyReader={db="discover",table="discover_enemy",aliases={"getDiscoverEnemyById"}},
DotaEliteReader={db="dota",table="dota_elite",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDotaEliteDataByMaxNum"},
DotaPurgatoryReader={db="dota",table="dota_purgatory",base="game.dbReader.MaxFloorBaseReader",maxFloorMethod="getDotaPurgatoryDataByMaxNum"},
DrinkReader={db="drink",table="drink",cache=true,aliases={"getTaskInfoById"}},
ExpeditionReader={db="expedition",table="expedition",cache=false,aliases={"getInfoById"}},
FightDialogReader={db="fightBaseData",table="battle_dialog",aliases={"getInfoById"}},
FormationRecoReader={db="formation_recommend",table="formation_recommend",cache=true},
GemInfoReader={db="item",table="item_gem"},
GoFoodConfigReader={db="go_food",table="gofood_config",base="game.dbReader.AllDbDataBaseReader"},
GoFoodReader={db="go_food",table="gofood",base="game.dbReader.AllDbDataBaseReader"},
GodAnimalBookReader={db="common",table="godAnimal_book",base="game.dbReader.BookBaseReader",cache=true},
GodAnimalFragmentInfoReader={db="item",table="item_godAnimal_fragment",base="game.dbReader.FragmentBaseReader"},
GodAnimalInfoReader={db="item",table="item_godAnimal",base="game.dbReader.AttrMapBaseReader",spiritExpGoods=true,attrMaps={{"attrBaseMap","base_ids",false},{"attrReinforceMap","grow_ids",false},{"attrStarMap","star_ids",false},{"attrProgressMap","progress_ids",false}}},
GodArmBookGiftReader={db="godarm_book",table="godarm_book_talentGift",cache=true},
GodArmBookReader={db="godarm_book",table="godarm_book",base="game.dbReader.BookBaseReader",cache=true,fields={_bookAllowNil=true}},
GodArmBookStarReader={db="godarm_book",table="godarm_book_star",cache=true},
GodFragmentInfoReader={db="item",table="item_godarm_fragment",base="game.dbReader.FragmentBaseReader",aliases={"getFragmentInfoById"}},
GodInfoReader={db="item",table="item_godarm",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false}},emptyMaps={"attrGrowMap","attrProgressBaseMap","attrProgressGrowMap"}},
HalidomInfoReader={db="item",table="item_halidom_fragment"},
HalidomSysReader={db="halidom",table="halidom",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false},{"attrProgressAddMap","progress_add",false}}},
HalidomSystemGiftReader={db="halidom",table="halidom_system"},
HandiworkReader={db="castle",table="commodity",base="game.dbReader.ForgeReader"},
HeroCultivateReader={db="develop",table="develop",aliases={"getRecodeById"}},
HeroDressBookReader={db="dress_hero",table="dress_herobook",base="game.dbReader.BookBaseReader",cache=true},
HeroDressReader={db="dress_hero",table="dress_hero",cache=true},
HeroLegendBookReader={db="heroLegend",table="heroLegend",cache=true},
HeroLegendChapterReader={db="heroLegend",table="heroLegend_main",cache=true},
HeroLegendCopyChapterReader={db="heroLegend",table="copy_heroLegend",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="HeroLegendCopyChapterDto",dtoMod="game.struct.heroLegend.HeroLegendCopyChapterDto"},
HeroLegendFragmentInfoReader={db="item",table="item_heroLegend_fragment",base="game.dbReader.FragmentBaseReader"},
HeroLegendInfoReader={db="item",table="item_heroLegend"},
HeroLegendRaffleReader={db="heroLegend",table="heroLegend_raffle",cache=true},
HeroStoryDressBookReader={db="dress_hero",table="dress_heroStory_book",base="game.dbReader.BookBaseReader",cache=true},
HeroTitleReader={db="player_title",table="hero_title",cache=true},
HerogiftReader={db="herogift",table="herogift"},
HunYuInfoReader={db="hunyu",table="item_hunyu",base="game.dbReader.HunShiInfoReader"},
IllustrationReader={db="formation_recommend",table="illustration",cache=true},
ImageIntroductionReader={db="common",table="image_introduction",cache=true},
IntroductionReader={db="common",table="introduction",cache=true},
JointSkillCopyChapterReader={db="jointSkill",table="copy_jointSkill",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="JointSkillCopyChapterDto",dtoMod="game.modules.jointSkillCopy.struct.JointSkillCopyChapterDto"},
JointSkillInfoReader={db="jointSkill",table="jointSkill",base="game.dbReader.AttrMapBaseReader",attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false}}},
KingRoadCopyChapterReader={db="copy_dungeon",table="copy_dungeon",base="game.dbReader.CopyChapterBaseReader",cache=true,dtoField="KingRoadCopyChapterDto",dtoMod="game.modules.kingRoad.KingRoadCopyChapterDto"},
LevelLimitReader={db="level_limit",table="level_limit",base="game.dbReader.SingletonConfigBaseReader"},
LinkConfigDBReader={db="link_config",table="link_config"},
MillionQuizRewardReader={db="millionQuiz",table="millionQuiz_reward"},
MineConfigReader={db="mine",table="mine_config",cache=true},
MineCsConfigReader={db="mineCs",table="mineCs_config",cache=true},
MineCsPageReader={db="mineCs",table="mineCs_page",cache=true},
MineCsPropReader={db="mineCs",table="mineCs_prop",cache=true},
MineCsTechReader={db="mineCs",table="mineCs_tech",cache=true},
MinePageReader={db="mine",table="mine_page",cache=true},
MinePropReader={db="mine",table="mine_prop",cache=true},
MineTechReader={db="mine",table="mine_tech",cache=true},
MissileReader={db="fightBaseData",table="missile",aliases={"getInfoById"}},
MonsterTmplReader={db="monster",table="monster_tmpl"},
PetBookGiftReader={db="pet_book",table="pet_book_talentGift",cache=true},
PetBookReader={db="pet_book",table="pet_book",base="game.dbReader.BookBaseReader",cache=true},
PetBookStarReader={db="pet_book",table="pet_book_star",cache=true},
PetFragmentInfoReader={db="item",table="item_pet_fragment",base="game.dbReader.FragmentBaseReader"},
PetInfoReader={db="item",table="item_pet",base="game.dbReader.AttrMapBaseReader",spiritExpGoods=true,attrMaps={{"attrBaseMap","base_ids",false},{"attrGrowMap","grow_ids",false},{"attrProgressAddMap","progress_add",false},{"attrBreakMap","break_attrs",true}}},
PillCopyChapterReader={db="pillCopy",table="copy_pill",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="PillCopyChapterDto",dtoMod="game.modules.pillCopy.struct.PillCopyChapterDto"},
RagePicReader={db="fightBaseData",table="rage_pic",aliases={"getInfoById"}},
RandGiftInfoReader={db="item",table="item_randgift",aliases={"getRandGiftInfoById"}},
RebelRankRewardReader={db="rebel",table="rebel_rank_reward",cache=true},
RebelReader={db="rebel",table="rebel",cache=true},
RobGrainCartReader={db="clan",table="clan_robGrainCart",cache=true},
RobGrainConfigReader={db="clan",table="clan_robGrainConfig",cache=true},
RobGrainRankRewardReader={db="clan",table="clan_robGrain_rankReward",cache=true},
RobTreasureReader={db="rob_treasure",table="rob_treasure",cache=true},
ShopConfigReader={db="shop",table="shop_config",aliases={"getShopConfigById"},allMapMethod="getAllShopConfig"},
ShopSoulWareReader={db="shop",table="soul_ware"},
ShopUnifyWorldReader={db="shop",table="unifyworldshop_ware",aliases={"getShopItemById"}},
ShopWareArenaReader={db="shop",table="arena_ware",aliases={"getShopWareItemById"}},
ShopWareCrossBattleReader={db="shop",table="cross_battle_ware",aliases={"getShopWareItemById"}},
ShopWareDevilCopyReader={db="devil",table="devil_copy_ware",aliases={"getShopWareItemById"}},
ShopWareFirstRideReader={db="shop",table="first_ride_ware",aliases={"getShopItemById"}},
ShopWareGodAnimalReader={db="shop",table="godAnimal_ware",aliases={"getShopWareItemById"}},
ShopWareGodReader={db="shop",table="godarm_ware",aliases={"getShopWareItemById"}},
ShopWareHonourReader={db="shop",table="honour_ware",aliases={"getShopWareItemById"}},
ShopWarePetReader={db="shop",table="pet_ware",aliases={"getShopWareItemById"}},
ShopWareReader={db="shop",table="ware",aliases={"getShopItemById"}},
ShopWareRenownReader={db="shop",table="renown_ware",aliases={"getShopWareItemById"}},
ShopWareSoaringCopyReader={db="soaring",table="soaring_copy_ware",aliases={"getShopWareItemById"}},
ShopWareSoloReader={db="shop",table="legend_ware",aliases={"getShopWareItemById"}},
ShopWareSteryReader={db="shop",table="mystery_ware",aliases={"getShopItemById"}},
ShopWareTowerReader={db="shop",table="tower_ware",aliases={"getShopWareItemById"}},
ShopWareUnifyWorldReader={db="shop",table="unifyworldshop_ware",aliases={"getShopItemById"}},
SkillGodAnimalReader={db="godAnimal",table="skill_godAnimal",cache=true},
SmallGameConfigReader={db="smallGame",table="smallgame_config",base="game.dbReader.AllDbDataBaseReader"},
SmallGameReader={db="smallGame",table="smallgame",base="game.dbReader.AllDbDataBaseReader"},
SpiritBookReader={db="spirit_book",table="spirit_book",base="game.dbReader.BookBaseReader",cache=true},
SpiritBookStarReader={db="spirit_book",table="spirit_book_star",cache=true},
StarSoulConfigInfoReader={db="starSoul",table="starsoul_config",base="game.dbReader.SingletonConfigBaseReader"},
StarSoulInfoReader={db="starSoul",table="starSoul"},
StarSoulPageInfoReader={db="starSoul",table="starSoul_page"},
StarSoulSkillInfoReader={db="starSoul",table="starSoul_skill"},
StatueCopyReader={db="statueCopy",table="copy_statue",base="game.dbReader.CopyChapterBaseReader",cache=true,hasNotRequiredChapter=true,dtoField="StatueCopyChapterDto",dtoMod="game.modules.statueCopy.struct.StatueCopyChapterDto"},
SuperMapCopyBuilderReader={db="clanContendCopy",table="crossServerCopy_build",base="game.dbReader.SuperMapBuilderReader"},
SuperMapFodderBuilderReader={db="fodderBattle",table="fodderBattle_build",base="game.dbReader.SuperMapBuilderReader"},
SuperMapRobBuilderReader={db="clanContendRob",table="clanContendRob_build",base="game.dbReader.SuperMapBuilderReader"},
TargetReader={db="fightBaseData",table="target",aliases={"getInfoById"}},
TaskReader={db="mission",table="mission",cache=false,aliases={"getTaskInfoById"}},
TeamReader={db="team",table="team"},
TopAnimalFragmentInfoReader={db="topAnimal",table="item_topAnimal_fragment",base="game.dbReader.FragmentBaseReader"},
TopAnimalInfoReader={db="topAnimal",table="item_topAnimal",base="game.dbReader.AttrMapBaseReader",spiritExpGoods=true,attrMaps={{"attrBaseMap","base_ids",false},{"attrReinforceMap","grow_ids",false},{"attrStarMap","star_ids",false}},emptyMaps={"attrProgressMap"}},
TopkingTaskReader={db="topKing",table="topKing_task"},
TownNpcReader={db="town_npc",table="town_npc",cache=false,aliases={"getInfoById"}},
TownReader={db="town",table="town",cache=false,aliases={"getTownInfoById"}},
TradeBusinessReader={db="trade",table="business",cache=true},
TradeMerchantReader={db="trade",table="merchant",cache=true},
TreasureFragmentInfoReader={db="item",table="item_treasure_fragment",base="game.dbReader.FragmentBaseReader",aliases={"getBluePrintInfoById"}},
WorldChampionConfigReader={db="world_champion",table="world_champion_config",base="game.dbReader.SingletonConfigBaseReader",hasDbByKey=true},
YanWuFragmentInfoReader={db="item",table="item_yanwu_fragment",base="game.dbReader.FragmentBaseReader"},
YanWuSoulReader={db="item",table="item_yanwu_soul"},
YanWuSuitReader={db="item",table="item_yanwu_suit"},
}
local function _normalizeReaderMod(a)
local b=string.match(a,"([^%.%/]+)$")or a
local c="game.dbReader."..b
local d="game/dbReader/"..b
return b,c,d
end
local function _ensureGlobalSlot(a,b)
local c=rawget(_G,"game")
if type(c)~="table"then
c={}
rawset(_G,"game",c)
end
local d=rawget(c,"dbReader")
if type(d)~="table"then
d={}
rawset(c,"dbReader",d)
end
if b~=nil then
rawset(d,a,b)
end
return rawget(d,a)
end
local function _attachStarNodeGetters(a)
function a.getNodeNameById(a,b)
return a:getInfoById(b)["name"]
end
function a.getNodeIconById(a,b)
return a:getInfoById(b)["icon"]
end
function a.getNodePriorityById(a,b)
return a:getInfoById(b)["arrange_priority"]
end
end
function DbSchemaRegistry.createReaderClass(a,b)
local c,d,e=_normalizeReaderMod(a)
b=b or DbSchemaRegistry.SCHEMAS[c]
if type(b)~="table"then
error("DbSchemaRegistry.createReaderClass: unknown schema "..tostring(a),2)
end
local f=_ensureGlobalSlot(c,nil)
local g=(type(f)=="table"and f)or{}
local h=require(b.base or"game.dbReader.BaseDBReader")
h:extend_table(d,g)
g._M=g
g._NAME=d
g._PACKAGE="game.dbReader."
if type(package)=="table"and type(package.seeall)=="function"then
package.seeall(g)
end
local i={databaseName=b.db,tableName=b.table}
g._dbConfig=i
function g.getDBNameConfig(a)
return a._dBNameConfig or a._dbConfig or i
end
if b.cache~=nil then
local j=b.cache
function g.isCacheData(a)
if a._isCache~=nil then return a._isCache end
return j
end
end
if b.encrypt~=nil then
local k=b.encrypt
function g.isEncryptNumber(a)
return k
end
end
if b.aliases then
for l=1,#b.aliases do
local m=b.aliases[l]
g[m]=function(a,b)
return a:getRowById(b)
end
end
end
if b.guardedAliases then
for n=1,#b.guardedAliases do
local o=b.guardedAliases[n]
g[o]=function(a,b)
if b then return a:getRowById(b)end
end
end
end
if b.fields then
for p,q in pairs(b.fields)do
g[p]=q
end
end
if b.attrMaps then g._attrMaps=b.attrMaps end
if b.emptyMaps then g._emptyMaps=b.emptyMaps end
if b.spiritExpGoods then
g.getSpiritExpGoodsTb=h._getSpiritExpGoodsTbImpl
end
if b.hasDbByKey then
g.getDbByKey=h._getDbByKeyImpl
end
if b.dtoMod then
g._dtoMod=b.dtoMod
if b.dtoField then
local r,s=b.dtoField,b.dtoMod
local t=getmetatable(g)
local u=t and t.__index
if type(t)=="table"then
t.__index=function(a,b)
if b==r then
local c=require(s)
rawset(g,r,c)
g._dtoCls=c
return c
end
if type(u)=="function"then return u(a,b)end
if type(u)=="table"then return u[b]end
return _G[b]
end
end
end
end
if b.hasNotRequiredChapter then
g.getNotRequiredChapter=h._getNotRequiredChapterImpl
end
if b.maxFloorMethod then
g[b.maxFloorMethod]=h._getDataByMaxNum
end
if b.allMapMethod then
g[b.allMapMethod]=function(a)
local b=a:getAllIds()
local c={}
for d,e in pairs(b)do
c[e]=a:getRowById(e)
end
return c
end
end
if b.starNodeGetters then
_attachStarNodeGetters(g)
end
rawset(g,"_ins",nil)
function g.ins(a)
local b=(type(a)=="table"and rawget(a,"__type")=="class")and a or g
if rawget(b,"_ins")==nil then
rawset(b,"_ins",b:new())
end
return rawget(b,"_ins")
end
_ensureGlobalSlot(c,g)
package.loaded[d]=g
package.loaded[e]=g
local v=rawget(_G,"g")
if type(v)=="table"and type(v.__loaded)=="table"then
v.__loaded[e]=v.__loaded[e]or 0
v.__loaded[d]=v.__loaded[d]or 0
end
return g
end
function DbSchemaRegistry.installPreloads()
local a=package and package.preload
if type(a)~="table"then return 0 end
local b=0
for c,d in pairs(DbSchemaRegistry.SCHEMAS)do
local e="game.dbReader."..c
local f="game/dbReader/"..c
local function g(a)
local b=package.loaded[e]
if type(b)~="table"then
b=package.loaded[f]
end
if type(b)=="table"then
package.loaded[e]=b
package.loaded[f]=b
_ensureGlobalSlot(c,b)
return b
end
return DbSchemaRegistry.createReaderClass(e,d)
end
a[e]=g
a[f]=g
b=b+1
end
local function h()
package.loaded["game.dbReader.DevelopReader"]=true
package.loaded["game/dbReader/DevelopReader"]=true
return true
end
a["game.dbReader.DevelopReader"]=a["game.dbReader.DevelopReader"]or h
a["game/dbReader/DevelopReader"]=a["game/dbReader/DevelopReader"]or h
return b
end
function DbSchemaRegistry.get(a)
DbSchemaRegistry.installPreloads()
local b,c,d=_normalizeReaderMod(a)
if type(package.loaded[c])=="table"then
return package.loaded[c]
end
local e=string.match(c,"([^%.]+)$")
return DbSchemaRegistry.createReaderClass(c,DbSchemaRegistry.SCHEMAS[e])
end
rawset(_G,"DbSchemaRegistry",DbSchemaRegistry)
_ensureGlobalSlot("DbSchemaRegistry",DbSchemaRegistry)
package.loaded["game.dbReader.DbSchemaRegistry"]=DbSchemaRegistry
package.loaded["game/dbReader/DbSchemaRegistry"]=DbSchemaRegistry
return DbSchemaRegistry
