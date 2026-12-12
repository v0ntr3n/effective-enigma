local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _RC=_P.rc _R(
"game/consts/PointConst",function(...)module(...,const)POINT_COPYSELECT=1 POINT_HERO_FORMATION=3 POINT_BAG_HERO=4
POINT_BAG_ARM=6 POINT_BAG_TREASURE=7 POINT_BAG_AWAKE=8 POINT_BAG_ITEM=9 POINT_DECOMPOSE=10 POINT_LEGION=11 POINT_RAFFLE=
12 POINT_DISCOVER=13 POINT_RANKLIST=16 POINT_ASTROLABE=17 CHAT_ENTER=18 POINT_TASK=20 POINT_SHOP_ENTER=21
POINT_SHOP_ARENA=22 POINT_SHOP_SOUL=23 POINT_SHOP_CLAN=24 POINT_SHOP_TOWER=25 POINT_SHOP_GOLD=26 POINT_SHOP_WORLDBOSS=27
POINT_SHOP_AWAKE=28 POINT_TIAOGUOJUQING=11000 POINT_TIAOGUODONGHUA=27000 POINT_ENTERGAME=29000 POINT_GUANBITIANMING=
160000 POINT_CAMPAIGN=2 POINT_FRIEND=14 POINT_MAIL=15 POINT_OPENBOX=28 POINT_LOGIN_1=29 POINT_GROW_UP=30 POINT_LOGIN_2=
31 POINT_ACT_VIP=33 POINT_ACT_CHIKEN=34 POINT_ACT_SIGNIN=35 POINT_ACT_CODE=36 POINT_REWARD=37 POINT_OPEN_ACTIVITY=39
POINT_MAIN_ADD_GOLD=41 POINT_MAIN_ADD_COPPER=42 POINT_MAIN_ADD_TILI=43 POINT_MAIN_HEAD=44 POINT_RAFFLE_TRO_ONE=45
POINT_RAFFLE_TRO_TEN=46 POINT_RAFFLE_TRO_AGAIN=47 POINT_RAFFLE_GOD_ONE=48 POINT_RAFFLE_GOD_TEN=49 POINT_RAFFLE_GOD_AGAIN
=50 POINT_RAFFLE_LIMIT_ONE=51 end)_R("game/consts/PriceTypeConst",function(...)module(...,const)TYPE_1=1 TYPE_2=2 TYPE_3
=3 TYPE_4=4 TYPE_5=5 TYPE_6=6 TYPE_7=7 TYPE_8=8 TYPE_9=9 _WIDTH_MAP={}_WIDTH_MAP[TYPE_1]=50 _WIDTH_MAP[TYPE_2]=60
_WIDTH_MAP[TYPE_3]=70 _WIDTH_MAP[TYPE_4]=80 _WIDTH_MAP[TYPE_5]=100 _WIDTH_MAP[TYPE_6]=38 _WIDTH_MAP[TYPE_7]=90
_WIDTH_MAP[TYPE_8]=120 _WIDTH_MAP[TYPE_9]=110 function getIconWidthByType(a)if _WIDTH_MAP[a]then return _WIDTH_MAP[a],
_WIDTH_MAP[a]end return 100,100 end TIPS_TYPE_NONE=0 TIPS_TYPE_FLOAT=1 TIPS_TYPE_CLICK=2 COPPER=1 GOLD=2 GOLD_BIND=3
ITEM=4 HERO=5 COPPER_LEVEL=6 PRESTIGE=7 PRESTIGE_LEVEL=8 ARENA_COIN=9 TOWER_COIN=10 ITEM_11=11 DESTINY_STAR=12 STONE=13
EXECUTION=14 HERO_SOUL=15 TRADE_COIN=16 GUILD_CONTRIBUTION=17 ENERGY=18 WORLDBOSS=19 AWAKEARM_COIN=20 VIP_EXP=21
RECHARGE_ACCUM=22 REBEL_COIN=23 INTEGRAL=24 ACHIEVEMENT=25 FASHION=26 FAME=27 PET_COIN=28 TEAM_COIN=29 CROSS_COIN=31
LORDWAR_COIN=32 GODARM_COIN=33 GODANIMAL_COIN=34 ITWM_HEAD_FRAME=35 GRAIN=38 HERO_LEGEND_COIN=39 LEGEND_BOOK_COIN=40
LUCKY_COIN=41 HAPPY_LOTTERY_COIN=42 GOLDEN_CUP=43 COPPER_COIN=44 POTTERY_COIN=45 BROCHURE_COIN=46 BROCHURE_SCORE=47
BROCHURE_STAR=48 BROCHURE_POINT=49 BABEL_TOWER_ITEM=100 ITEM_DESTINY_STAR=19004 ITEM_TROOPERS_ID=16011 ITEM_GOD_ID=16012
ITEM_STAR_ID=15005 ITEM_PREY_SPIRIT_GUANYU_ID=15008 FC=997 MONSTER=998 MONSTER_TMP=996 ACTION=14 EXP=999 HEAD_FRAME=995
EXECUTION_REITEM=22102 ENERGY_ITEM=22202 HERO_DRESS=36 STAR_SOUL_COIN=37 HUNT_DEER_COIN=50 SUPER_CHECK_IN_SCORE=51
HERO_TITLE=52 BINGFU_COIN=53 TWINS_BATTLE_ITEM=54 TK_CEREMONY_EXP=55 SPIRIT_COIN=56 DARK_GOLD_COIN=57 SAVE_GOLD_COIN=58
SAVE_GOLD_TICKET=59 CLASSICWAR_COIN=61 CLASSICWAR_POINT=62 BINGSHU_YANBINGYU=63 DEVIL_COIN=64 GOD_ANIMAL_EXPLORE_COIN=65
NATIONALWAR_COIN=66 SKINCOIN_PURPLE=67 SKINCOIN_ORANGE=68 SKINCOIN_RED=69 SKINCOIN_GOLD=70 SKINCOIN_DARKGOLD=71
UNIFY_WORLD_COIN=72 WEELY_COIN=73 MONTHLY_COIN=74 BINGO_STAR=75 BINGO_DOUBLESTAR=76 FIRST_RIDE_COIN=77 SOARING_COIN=78
RARE_TREASURE_COIN=79 KING_CONTEND_SCORE=80 CROSS_GUILD_COIN=81 QUSHUIYAN_SCORE=82 VOUCHER_COIN=87 HUNSHIXILIAN_COIN=89
BEAUTY_COIN=90 CLEANBATTLE_COIN=91 CROSSTECH_COIN=92 SECRETPASS_SCORE=93 EIGHT_YEARS_SCORE=94 LUCKY_EGG_TICKET=95
EIGHT_YEARS_EXCHANGE=96 EIGHT_YEARS_TICKET=97 SKIN=98 TIME_MACHINE_VOUCHER_COIN=99 NINE_YEARS_COIN1=101 NINE_YEARS_COIN2
=102 NINE_LUCKY_EGG_TICKET=103 NINE_EDICT_COIN=104 NINE_CAKE_COIN=105 IRON_GOLD_COIN=106 TIME_MACHINE_TREASURE_COIN=201
end)_R("game/consts/QualityColourConst",function()return function(...)local tonumber,tostring=_G.tonumber,_G.tostring
module(...,const,_PS)QUALITY_COLOUR_WHITE={0xFF,0xFF,0xFF}QUALITY_COLOUR_GREEN={0x42,0xCD,0x46}QUALITY_COLOUR_BLUE={0x25,
0xa5,0xEF}QUALITY_COLOUR_PURPLE={0xD7,0x38,0xEE}QUALITY_COLOUR_ORANGE={0xFD,0x6C,0x1D}QUALITY_COLOUR_RED={0xF1,0x2f,0x0E}
QUALITY_COLOUR_GOLD={0xff,0xf6,0x0c}QUALITY_COLOUR_DARK_GOLD={0xec,0x9a,0x61}QUALITY_COLOUR_PURPLE_GOLD={0xe7,0x9b,0xcd}
QUALITY_COLOUR_COLOR_GOLD={0xff,0xdd,0x69}QUALITY_COLOUR_TRAY_GOLD={0xe4,0xee,0xd0}QUALITY_COLOUR_GILD_GOLD={0xfc,0xee,
0x6d}QUALITY_COLOUR_IRON_GOLD={0xff,0xd8,0x00}colourTable={}colourTable[0]=QUALITY_COLOUR_WHITE colourTable[1]=
QUALITY_COLOUR_WHITE colourTable[2]=QUALITY_COLOUR_GREEN colourTable[3]=QUALITY_COLOUR_BLUE colourTable[4]=
QUALITY_COLOUR_PURPLE colourTable[5]=QUALITY_COLOUR_ORANGE colourTable[6]=QUALITY_COLOUR_RED colourTable[7]=
QUALITY_COLOUR_GOLD colourTable[8]=QUALITY_COLOUR_DARK_GOLD colourTable[9]=QUALITY_COLOUR_PURPLE_GOLD colourTable[10]=
QUALITY_COLOUR_COLOR_GOLD colourTable[11]=QUALITY_COLOUR_TRAY_GOLD colourTable[12]=QUALITY_COLOUR_GILD_GOLD colourTable[
13]=QUALITY_COLOUR_IRON_GOLD colorStringTable={}colorStringTable[0]="FFFFFF"colorStringTable[1]="FFFFFF"colorStringTable[
2]="42CD46"colorStringTable[3]="25A5EF"colorStringTable[4]="D738EE"colorStringTable[5]="FD6C1D"colorStringTable[6]=
"F12F0E"colorStringTable[7]="FFF60C"colorStringTable[8]="EC9A61"colorStringTable[9]="E79BCD"colorStringTable[10]=
"FFDD69"colorStringTable[11]="E4EED0"colorStringTable[12]="FCEE6D"colorStringTable[13]="FFD800"colorNameTable={}
colorNameTable[0]="quality_1"colorNameTable[1]="quality_1"colorNameTable[2]="quality_2"colorNameTable[3]="quality_3"
colorNameTable[4]="quality_4"colorNameTable[5]="quality_5"colorNameTable[6]="quality_6"colorNameTable[7]="quality_7"
colorNameTable[8]="quality_8"colorNameTable[9]="quality_9"colorNameTable[10]="quality_10"colorNameTable[11]="quality_11"
colorNameTable[12]="quality_12"colorNameTable[13]="quality_13"colorQualityNameTable={lang("white"),lang("green"),lang(
"blue"),lang("purple"),lang("orange"),lang("red"),lang("golden"),lang("darkGold"),lang("purpleGold"),lang("ui_4383"),
lang("translate_3721"),lang("translate_4241"),lang("translate_4519")}function getColourByQualityId(id)local c=
colourTable[id]or colourTable[tonumber(id)]or colourTable[1]return c[1],c[2],c[3]end function getColorStrByQid(id)return
colorStringTable[id]or colorStringTable[tonumber(id)]or colorStringTable[1]end function getColorNameById(id)return
colorNameTable[id]or colorNameTable[tonumber(id)]or colorNameTable[1]end function getQualityNameById(id)return
colorQualityNameTable[id]or colorQualityNameTable[tonumber(id)]or colorQualityNameTable[1]end end end,true)_R(
"game/consts/RanklistConst",function(...)module(...,const)NORMAL=1 LEGION_COPY=2 FIEND=3 REBEL=4 LEGION_BATTLE=5 ARENACS
=6 TOP_KING=7 ROB_GRAIN=8 KING_ROAD=9 BROCHURE_COPY=10 WORLD_CHAMPION=11 TM_WORLD_CHAMPION=1001 ALL_PLATFORM=1 FIGHTING=
2 LEVEL=3 LEGION_FIGHTING=4 COPY=5 ARENA=6 TOWER=7 PASS_CITY=8 TOTAL=8 LEGION_MEMBER_ATTACK=9 LEGION_ATTACK=10
LEGION_COPY_COPY=11 LEGION_TOTAL=3 FIEND_RANK=12 FIEND_SUM_RANK=13 FIEND_REWARD=14 FIEND_SUM_REWARD=15 FIEND_TOTAL=4
REBEL_MAX_DAMAGE=16 REBEL_DAMAGE=17 REBEL_TOTAL=2 LEGION_BATTLE_GONGXIAN=18 LEGION_BATTLE_TOTAL=1 ARENACS_PK=19
ARENACS_KILL=20 ARENACS_STREAK=21 ARENACS_TOTAL=3 KING_BENFU=22 KING_FIGHTFU=23 KING_ALLFU=24 KING_TOTAL=3
ROB_GRAIN_GUILD_GRAIN=25 ROB_GRAIN_TOTAL=1 KING_ROAD_STAR=26 KING_ROAD_TOTAL=1 BROCHURE_COPY_SCORE=27
BROCHURE_COPY_REWARD=28 BROCHURE_COPY_TOTAL=2 WORLD_CHAMPION_1=29 WORLD_CHAMPION_2=30 WORLD_CHAMPION_3=31
WORLD_CHAMPION_4=32 WORLD_CHAMPION_5=33 WORLD_CHAMPION_6=34 WORLD_CHAMPION_TOTAL=6 WORLD_CHAMPION_TM=37 NET_RANK_ARRAY={}
NET_RANK_ARRAY[1]={"fight_force_max","level","guild_fight_force","star_normal","arena","tower","passCity"}NET_RANK_ARRAY[
2]={1,2,3}NET_RANK_ARRAY[4]={2,1}NET_RANK_ARRAY[5]={}NET_RANK_ARRAY[6]={"pos","kill","conti"}NET_RANK_ARRAY[7]={1,2,3}
NET_RANK_ARRAY[8]={}NET_RANK_ARRAY[9]={}NET_RANK_ARRAY[10]={}NET_RANK_ARRAY[11]={1,2,3,4,5,6}NET_RANK_ARRAY[1001]={1}
RANK_1=1 RANK_2=2 RANK_3=3 PAGE_ONCE_NUM=50 PAGE_TOTAL_NUM=50 end)_R("game/consts/RechargeTypeConst",function(...)module(
...,const)ACT_ACTIVE_CELEBRATION_RECHARGE_TYPE=7 ACT_QUARTER_RECHARGE_TYPE=8 end)_R("game/consts/ResPathConst",function(
...)module(...,const)UiSource="jsonUI/uiSource/"PublicSource="jsonUI/publicSource/"PublicWordSource=
"jsonUI/publicSource/word/"PublicSourceBox="jsonUI/publicSource/box/"PublicSourceIcon="jsonUI/publicSource/icon/"
CommonSource="jsonUI/commonSource/"CommonSourceIcon="jsonUI/commonSource/icon/"CommonSourceBox=
"jsonUI/commonSource/box/"GameImage="gameImage/"Lihui="gameImage/lihui/"Mask="gameImage/mask/"Icon="gameImage/icon/"
IconTip="gameImage/iconTip/"ItemFrame="gameImage/frame/item/"Frame="gameImage/frame/"Destiny="gameImage/destiny/"
ItemIcon="gameImage/icon/item/"HeadIcon="gameImage/icon/hero/"PriceIcon="gameImage/priceIcon/"MonsterIcon=
"gameImage/icon/monster/"SkillIcon="gameImage/icon/skill/"GiftIcon="gameImage/icon/gift/"BuildingIcon=
"gameImage/icon/building/"TownIcon="gameImage/icon/town/"UI_MainCity="jsonUI/uiSource/UI_MainCity/"HeroWhole=
"gameImage/whole/"CopyBg="gameImage/copyBg/"CountryIcon="gameImage/country/"townMapImg="jsonUI/uiSource/town/"townBg=
"gameImage/townBg/"Discover="gameImage/icon/discover/"UI_COPY="jsonUI/uiSource/cuplicate/"UI_TASK=
"jsonUI/uiSource/task/"UI_RANKLIST="jsonUI/uiSource/ranklist/"UI_ROBTREASURE="jsonUI/uiSource/robTreasure/"UI_RECUIT=
"jsonUI/uiSource/recuit/"UI_TURNCARD="jsonUI/uiSource/turnCard/"UI_REFINERY="jsonUI/uiSource/refinery/"UI_BAG_HERO=
"gameImage/heroBag/"UI_ASTROLABE="jsonUI/uiSource/destiny/"UI_CHAT="jsonUI/uiSource/chat/"UI_CLAN=
"jsonUI/uiSource/clan/"UI_GUIDE="jsonUI/uiSource/guide/"SpineRes="spineRes/"Fashion="gameImage/Fashion/"trialRoad=
"gameImage/TrialRoad/"superMapPath="tiledMap/"superMapBuildPath="tiledMap/build/"superMapSmallPath="tiledMap/smallmap/"
superMapColorPath="tiledMap/tileColor/"superMapFodderBuildPath="tiledMap/buildFodder/"fodderPropPath=
"tiledMap/fodderRes/"end)_R("game/consts/RichTextConst",function(...)module(...,const)TYPE_NORMAL_TEXT=1 TYPE_ADV_TEXT=2
TYPE_CUSTOM=4 TYPE_EXPRESSION=5 end)_R("game/consts/SceneNameConst",function(...)module(...,const)mainTestScene=
"game.modules.main.MainTestScene"mainScene="game.modules.main.MainScene"arenaScene="game.modules.arena.ArenaScene"
arenaCsApplyScene="game.modules.arenaCs.ArenaCsApplyScene"arenaCsMainScene="game.modules.arenaCs.ArenaCsMainScene"
arenaCsCheckScene="game.modules.arenaCs.ArenaCsCheckScene"copyScene="game.modules.copy.CopyScene"townScene=
"game.modules.town.TownScene"cityScene="game.modules.city.CityScene"formationScene=
"game.modules.heroFormation.FormationScene"formationSceneOther="game.modules.heroFormationOther.FormationScene"
createUserScene="game.modules.createUser.CreateUserScene"fightPrepareScene="game.battle.fight.FightPrepareScene"
testFightScene="game.modules.fight.scene.TestFightScene"testMainFightScene="game.battle.test.TestMainFightScene"
normalFightScene="game.modules.fight.scene.NormalFightScene"arenaFightScene="game.modules.fight.scene.ArenaFightScene"
firstRideFightScene="game.modules.fight.scene.FirstRideFightScene"tmArenaFightScene=
"game.modules.fight.scene.TmArenaFightScene"tmFriendFightScene="game.modules.fight.scene.TmFriendFightScene"
unifyWorldFightScene="game.modules.fight.scene.UnifyWorldFightScene"robTreasureFightScene=
"game.modules.fight.scene.RobTreasureFightScene"plunderFightScene="game.modules.fight.scene.PlunderFightScene"
tradeFightScene="game.modules.fight.scene.TradeFightScene"mineFightScene="game.modules.fight.scene.MineFightScene"
robGrainFightScene="game.modules.fight.scene.RobGrainFightScene"mineCsFightScene=
"game.modules.fight.scene.MineCsFightScene"copyDailyFightScene="game.modules.fight.scene.CopyDailyFightScene"
preySpiritFightScene="game.modules.fight.scene.PreySpiritFightScene"arenaCsFightScene=
"game.modules.fight.scene.ArenaCsFightScene"mailFightScene="game.modules.mail.MailFightScene"startupLogoScene=
"game.modules.startup.StartupLogoScene"startupLoadingScene="game.modules.startup.StartupLoadingScene"tradeScene=
"game.modules.trade.TradeScene"discoverScene="game.modules.discover.DiscoverScene"discoverAttackScene=
"game.modules.discover.attack.DiscoverAttackScene"discoverBossFightScene=
"game.modules.fight.scene.DiscoverBossFightScene"discoverEliteFightScene=
"game.modules.fight.scene.DiscoverEliteFightScene"fightReportScene="game.modules.fight.scene.FightReportScene"
celebrityScene="game.modules.celebrity.CelebrityScene"dotaScene="game.modules.dota.DotaScene"dotaFightScene=
"game.modules.fight.scene.DotaFightScene"dotaEliteFightScene="game.modules.fight.scene.DotaEliteFightScene"
dotaPurgatoryFightScene="game.modules.fight.scene.DotaPurgatoryFightScene"robTreasureScene=
"game.modules.robTreasure.RobTreasureScene"loginServerScene="game.modules.login.LoginServerScene"loginBackgroundScene=
"game.modules.login.LoginBackgroundScene"loginSuperScene="game.modules.login.LoginSuperScene"loginDownloadScene=
"game.modules.login.LoginDownloadScene"mineScene="game.modules.mine.MineScene"mineCsScene=
"game.modules.mineCs.MineCsScene"rebelScene="game.modules.rebel.RebelScene"rebelFightScene=
"game.modules.fight.scene.RebelFightScene"friendFightScene="game.modules.fight.scene.FriendFightScene"legionScene=
"game.modules.legion.LegionScene"legionBattleMapScene="game.modules.legionBattle.LegionBattleMapScene"
legionBattleReadyScene="game.modules.legionBattle.fight.LegionBattleReadyScene"legionBattleFightScene=
"game.modules.legionBattle.fight.LegionBattleFightScene"legionBattleReportScene=
"game.modules.legionBattle.fight.report.LegionBattleReportScene"aventureFightScene=
"game.modules.fight.scene.AventureFightScene"legionCopyFightScene="game.modules.fight.scene.LegionCopyFightScene"
TestSpineScene="game.modules.testSpine.TestSpineScene"fiendFightScene="game.modules.fight.scene.FiendFightScene"
crossBattleFightScene="game.modules.fight.scene.CrossBattleFightScene"normalFightReportScene=
"game.modules.fight.scene.NormalFightReportScene"bossScene="game.modules.boss.BossScene"legionManFightScene=
"game.modules.fight.scene.LegionManFightScene"godAnimalFightScene="game.modules.fight.scene.GodAnimalFightScene"
babelTowerFightScene="game.modules.fight.scene.BabelTowerFightScene"passCityScene="game.modules.passCity.PassCityScene"
passCityFightScene="game.modules.fight.scene.PassCityFightScene"passCityEliteFightScene=
"game.modules.fight.scene.PassCityEliteFightScene"worldTeamScene="game.modules.worldTeam.WorldTeamScene"
worldTeamBattleReportScene="game.modules.worldTeam.fight.WorldTeamBattleReportScene"crossBattleScene=
"game.modules.crossBattle.CrossBattleScene"worldSoloScene="game.modules.worldSolo.WorldSoloScene"worldMainBattleScene=
"game.modules.worldSolo.components.worldMainBattle.WorldMainBattleScene"worldMainBattleScene2=
"game.modules.worldSolo.components.worldMainBattle.WorldMainBattleScene2"worldMainBattleScene3=
"game.modules.worldSolo.components.worldMainBattle.WorldMainBattleScene3"godArmEnterScene=
"game.modules.godArmEnter.GodArmEnterScene"godArmCopyFightScene="game.modules.fight.scene.GodArmCopyFightScene"
awakeCopyScene="game.modules.awakeCopy.AwakeCopyScene"awakeCopyFightScene=
"game.modules.awakeCopy.fight.AwakeCopyFightScene"topKingScene="game.modules.topKing.TopKingScene"topKingFightScene=
"game.modules.fight.scene.TopKingFightScene"jossScene="game.modules.joss.JossScene"godAnimalTowerScene=
"game.modules.godAnimalTower.GodAnimalTowerScene"starSoulScene="game.modules.starSoul.StarSoulScene"
kingRoadCopyFightScene="game.modules.fight.scene.KingRoadCopyFightScene"kingRoadScene=
"game.modules.kingRoad.KingRoadScene"kingRoadCopyScene="game.modules.kingRoad.kingRoadCopyPanel.KingRoadCopyScene"
actMonsterNianCopyFightScene="game.modules.fight.scene.ActMonsterNianCopyFightScene"actMonsterNianScene=
"game.modules.actMonsterNian.ActMonsterNianScene"actMonsterNianCopyScene=
"game.modules.actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyScene"robGrainScene=
"game.modules.robGrain.RobGrainScene"heroLegendCopyScene="game.modules.heroLegend.copy.HeroLegendCopyScene"
heroLegendStronghScene="game.modules.heroLegend.copy.strongh.HeroLegendStronghScene"heroLegendCopyFightScene=
"game.modules.fight.scene.HeroLegendCopyFightScene"heroLegendScene="game.modules.heroLegend.HeroLegendScene"
legionCrossScene="game.modules.legionCross.LegionCrossScene"legionCrossBattleScene=
"game.modules.legionCross.battle.LegionCrossBattleScene"legionCrossBattleReviewScene=
"game.modules.legionCross.review.LegionCrossBattleReviewScene"legionCrossBattleReportScene=
"game.modules.legionCross.battle.report.LegionCrossBattleReportScene"brochureCopyFightScene=
"game.modules.fight.scene.BrochureCopyFightScene"brochureUpgradeScene=
"game.modules.brochure.upgrade.BrochureUpgradeScene"halidomMainScene="game.modules.halidom.main.HalidomMainScene"
huntDeerMapScene="game.modules.huntDeer.HuntDeerMapScene"huntDeerCityScene=
"game.modules.huntDeer.city.HuntDeerCityScene"huntDeerEndScene="game.modules.huntDeer.HuntDeerEndScene"
huntDeerFightScene="game.modules.fight.scene.HuntDeerFightScene"babelTowerScene=
"game.modules.babelTower.BabelTowerScene"teamBattleCSReportScene=
"game.modules.teamBattleCS.fight.TeamBattleCSReportScene"pillCopyScene="game.modules.pillCopy.PillCopyScene"
pillCopyStronghScene="game.modules.pillCopy.strongh.PillCopyStronghScene"pillCopyFightScene=
"game.modules.fight.scene.PillCopyFightScene"darkGoldCopyScene="game.modules.darkGoldCopy.DarkGoldCopyScene"
darkGoldCopyStronghScene="game.modules.darkGoldCopy.strongh.DarkGoldCopyStronghScene"darkGoldCopyFightScene=
"game.modules.fight.scene.DarkGoldCopyFightScene"jointSkillCopyScene="game.modules.jointSkillCopy.JointSkillCopyScene"
jointSkillCopyStronghScene="game.modules.jointSkillCopy.strongh.JointSkillCopyStronghScene"jointSkillCopyFightScene=
"game.modules.fight.scene.JointSkillCopyFightScene"twinsBattleFightScene=
"game.modules.fight.scene.TwinsBattleFightScene"bingFuMainScene="game.modules.bingfu.main.BingFuMainScene"
jointSkillScene="game.modules.jointSkill.JointSkillScene"royalCityScene="game.modules.royalCity.RoyalCityScene"
royalCityMainScene="game.modules.royalCity.RoyalCityMainScene"royalCityFightScene=
"game.modules.fight.scene.RoyalCityFightScene"chickenCityScene="game.modules.chickenCity.ChickenCityScene"
chickenCityFightScene="game.modules.fight.scene.ChickenCityFightScene"chessScene=
"game.modules.chess.chessMain.ChessScene"chessFightScene="game.modules.fight.scene.ChessFightScene"trialRoadScene=
"game.modules.trialRoad.TrialRoadScene"trialRoadFightScene="game.modules.fight.scene.TrialRoadFightScene"
classicsWarScene="game.modules.classicsWar.panel.ClassicsWarScene"classicsWarFightScene=
"game.modules.classicsWar.fight.ClassicsWarFightSceneNew"statueCopyScene="game.modules.statueCopy.StatueCopyScene"
statueCopyStronghScene="game.modules.statueCopy.strongh.StatueCopyStronghScene"statueCopyFightScene=
"game.modules.fight.scene.StatueCopyFightScene"devilCopyScene="game.modules.devilCopy.DevilCopyScene"devilCopyFightScene
="game.modules.fight.scene.DevilCopyFightScene"soaringCopyScene="game.modules.soaringCopy.SoaringCopyScene"
soaringCopyFightScene="game.modules.fight.scene.SoaringCopyFightScene"nationalWarMapScene=
"game.modules.nationalWar.NationalWarMapScene"nationalWarCityInfoScene=
"game.modules.nationalWar.cityInfo.NationalWarCityInfoScene"nationalWarBattleReportScene=
"game.modules.nationalWar.fight.NationalWarBattleReportScene"unifyWorldMainScene=
"game.modules.unifyWorld.UnifyWorldMainScene"unifyWorldMapScene="game.modules.unifyWorld.map.UnifyWorldMapScene"
unifyWorldMemberInfoScene="game.modules.unifyWorld.member.UnifyWorldMemberInfoScene"sixYearBossCopyScene=
"game.modules.activity.actSixyear.actSixYearBoss.ActSixYearBossMainScene"sixYearBossCopyFightScene=
"game.modules.fight.scene.SixYearBossCopyFightScene"superMapScene="game.modules.superMap.SuperMapScene"
superMapFodderBattleScene="game.modules.fodderBattle.SuperMapScene"superMapBrawlScene=
"game.modules.superMapBrawl.SuperMapScene"superMapScuffleScene="game.modules.superMapScuffle.SuperMapScene"
legionCrossServerScene="game.modules.legionCrossServer.LegionCrossServerScene"superMapCopyScene=
"game.modules.superMapCopy.SuperMapCopyScene"legionCrossFreightScene=
"game.modules.legionCrossFreight.LegionCrossFreightScene"legionCrossFreightPersonalRobFightScene=
"game.modules.fight.scene.LegionCrossFreightPersonalRobFightScene"legionCrossFreightTeamRobReportScene=
"game.modules.legionCrossFreight.rob.TeamRobReportScene"clanBattleBossFightScene=
"game.modules.fight.scene.ClanBattleBossFightScene"mainScene_TM="game.game_TM.modules_TM.main.MainScene"end)_R(
"game/consts/ShareConst",function(...)module(...,const)SHARE_TYPE_TAOYUAN=1 SHARE_TYPE_GIFT=2 SHARE_TYPE_DAILY=3 end)_R(
"game/consts/ShopConst",function(...)module(...,const)SHOP_TYPE_1=1 SHOP_TYPE_2=2 TIP_TYPE1=1 TIP_TYPE2=2 TIP_TYPE3=3
TIP_TYPE4=4 TIP_TYPE5=5 SHOP_TYPE_ARENA=2 SHOP_TYPE_SOUL=3 SHOP_TYPE_BUSINESS=4 SHOP_TYPE_CLAN=5 SHOP_TYPE_TOWER=7
SHOP_TYPE_GOLD=8 SHOP_TYPE_WORLDBOSS=9 SHOP_TYPE_AWAKE=10 SHOP_TYPE_BOX=11 SHOP_TYPE_STERY=12 SHOP_TYPE_RENOWN=13
SHOP_TYPE_PET=14 SHOP_TYPE_HONOUR=15 SHOP_TYPE_SOLO=16 SHOP_TYPE_CROSSBATTLE=17 SHOP_TYPE_GOD=18 SHOP_TYPE_GOD_ANIMAL=19
SHOP_TYPE_HERO_LEGEND=20 SHOP_TYPE_BROCHURE=21 SHOP_TYPE_GEM=22 SHOP_TYPE_BINGFU=23 SHOP_TYPE_CLASSICSWAR=24
SHOP_TYPE_DEVILCOPY=25 SHOP_TYPE_NATIONALWAR=26 SHOP_TYPE_EXCHANGE=27 SHOP_TYPE_UNIFYWORLD=28 SHOP_TYPE_FIRSTRIDE=29
SHOP_TYPE_SOARINGCOPY=30 SHOP_TYPE_CLAN_CROSS_SERVER=31 SHOP_TYPE_IRON_GOLD=35 NOTE_SHOP_ARENA_BUY="note_shop_arena_buy"
NOTE_SHOP_AWAKE_BUY="note_shop_awake_buy"NOTE_SHOP_CLAN_BUY="note_shop_clan_buy"NOTE_SHOP_CLAN_CROSS_SERVER_BUY=
"note_shop_clan_cross_server_buy"NOTE_SHOP_GOLD_BUY="note_shop_gold_buy"NOTE_SHOP_SOUL_BUY="note_shop_soul_buy"
NOTE_SHOP_TOWER_BUY="note_shop_tower_buy"NOTE_SHOP_WORLDBOSS_BUY="note_shop_worldboss_buy"NOTE_SHOP_STERY_BUY=
"note_shop_stery_buy"NOTE_SHOP_RENOWN_BUY="note_shop_renown_buy"NOTE_SHOP_SOLO_BUY="note_shop_solo_buy"NOTE_SHOP_PET_BUY
="note_shop_pet_buy"NOTE_SHOP_HONOUR_BUY="note_shop_honour_buy"NOTE_SHOP_CROSSBATTLE_BUY="note_shop_crossbattle_buy"
NOTE_SHOP_GOD_BUY="note_shop_god_buy"NOTE_SHOP_GOD_ANIMAL_BUY="note_shop_god_animal_buy"NOTE_SHOP_HERO_LEGEND_BUY=
"note_shop_hero_legend_buy"NOTE_SHOP_BROCHURE_BUY="note_shop_brochure_buy"NOTE_SHOP_GEM_BUY="note_shop_gem_buy"
NOTE_SHOP_BINGFU_BUY="note_shop_bingfu_buy"NOTE_SHOP_CLASSICS_WAR_BUY="note_shop_classics_war_buy"
NOTE_SHOP_DEVILCOPY_BUY="note_shop_devilcopy_buy"NOTE_SHOP_SOARINGCOPY_BUY="note_shop_soaringcopy_buy"
NOTE_SHOP_NATIONALWAR_BUY="note_shop_nationalwar_buy"NOTE_SHOP_EXCHANGE_BUY="note_shop_exchange_buy"NOTE_UNIFYWORLD_BUY=
"note_unifyWorld_buy"NOTE_FIRSTRIDE_BUY="note_firstRide_buy"NOTE_SHOP_IRON_GOLD_BUY="note_shop_iron_gold_buy"
NOTE_SHOP_ARENA_REFRESH="note_shop_arena_refresh"NOTE_SHOP_AWAKE_REFRESH="note_shop_awake_refresh"NOTE_SHOP_CLAN_REFRESH
="note_shop_clan_refresh"NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH="note_shop_clan_cross_server_refresh"NOTE_SHOP_GOLD_REFRESH
="note_shop_gold_refresh"NOTE_SHOP_SOUL_REFRESH="note_shop_soul_refresh"NOTE_SHOP_TOWER_REFRESH=
"note_shop_tower_refresh"NOTE_SHOP_WORLDBOSS_REFRESH="note_shop_worldboss_refresh"NOTE_SHOP_STERY_REFRESH=
"note_shop_stery_refresh"NOTE_SHOP_RENOWN_REFRESH="note_shop_renown_refresh"NOTE_SHOP_SOLO_REFRESH=
"note_shop_solo_refresh"NOTE_SHOP_PET_REFRESH="note_shop_pet_refresh"NOTE_SHOP_HONOUR_REFRESH="note_shop_honour_refresh"
NOTE_SHOP_CROSSBATTLE_REFRESH="note_shop_crossbattle_refresh"NOTE_SHOP_GOD_REFRESH="note_shop_god_refresh"
NOTE_SHOP_GOD_ANIMAL_REFRESH="note_shop_god_animal_refresh"NOTE_SHOP_HERO_LEGEND_REFRESH="note_shop_hero_legend_refresh"
NOTE_SHOP_BROCHURE_REFRESH="note_shop_brochure_refresh"NOTE_SHOP_GEM_REFRESH="note_shop_gem_refresh"
NOTE_SHOP_BINGFU_REFRESH="note_shop_bingfu_refresh"NOTE_SHOP_NEW_TIP="note_shop_new_tip"NOTE_SHOP_FREE_SHOW=
"note_shop_free_show"NOTE_SHOP_DEVILCOPY_REFRESH="note_shop_devilcopy_refresh"NOTE_SHOP_SOARINGCOPY_REFRESH=
"note_shop_soaringcopy_refresh"NOTE_SHOP_NATIONALWAR_REFRESH="note_shop_nationalwar_refresh"NOTE_SHOP_EXCHANGE_REFRESH=
"note_shop_exchange_refresh"NOTE_UNIFYWORLD_REFRESH="note_unifyWorld_refresh"NOTE_FIRSTRIDE_REFRESH=
"note_firstRide_refresh"NOTE_SHOP_IRON_GOLD_REFRESH="note_shop_iron_gold_refresh"NOTE_SHOP_SELECT="note_shop_select"
NOTE_SHOP_USE="note_shop_use"NOTE_SHOP_RED_POINT="note_shop_red_point"NOTE_SHOP_REFRESH_RED_POINT=
"note_shop_refresh_red_point"NOTE_SHOP_PAGE_CLOSE="note_shop_page_close"NOTE_SHOP_SELL="note_shop_auto_sell"
NOTE_STERY_CLOSE="note_stery_close"NOTE_STERY_OPEN="note_stery_open"NOTE_UNIFYWORLD_CLOSE="note_unifyWorld_close"
NOTE_UNIFYWORLD_OPEN="note_unifyWorld_open"NOTE_FIRSTRIDE_CLOSE="note_firstRide_close"NOTE_FIRSTRIDE_OPEN=
"note_firstRide_open"BT_SHOP=101 BT_REWARD=102 BT_ARM1=103 BT_ARM2=104 BT_ARM3=105 BT_WEEK=106 SHOP_REWARD_PLAYER_LEVEL=
1 SHOP_REWARD_ARENA_RANKING=2 SHOP_REWARD_LEGION_LEVEL=3 SHOP_REWARD_ITEM_USE_NUM=4 SHOP_REWARD_REBEL_SINGLE_DAMAGE=5
SHOP_REWARD_TOWER_LEVEL=6 SHOP_REWARD_VIP_LEVEL=7 SHOP_REWARD_GOD_ATTACK_NUM=8 SHOP_REWARD_GOD_DRAW_NUM=9
SHOP_REWARD_GOD_ATTACK_LAYER=10 SHOP_UNIFYWORLD_MYCOUNTRYRANK=13 SHOP_UNIFYWORLD_MYSCORERANK=14 SHOP_UNIFYWORLD_MYSCORE=
15 SHOP_UNIFYWORLD_MYSCORE_AND_MYSCORERANK=16 SHOP_UNIFYWORLD_SHOP_OPEN=17 SHOP_FIRSTRIDE_CAMPRANK=18
SHOP_FIRSTRIDE_SELFRANK=19 SHOP_FIRSTRIDE_SELFSCORE=20 SHOP_FIRSTRIDE_SELFRANK_SELFSCORE=21 SHOP_FIRSTRIDE_TIME=22
GOODSITEM=1 PURPLEITEM=2 ORANGEITEM=3 REDITEM=4 COUNTRY_1=1 COUNTRY_2=2 COUNTRY_3=3 COUNTRY_4=4 SHOP_REFRESH_TYPE_ITEM=
"item"SHOP_REFRESH_TYPE_MONEY="money"SHOP_REFRESH_TYPE_FREE="free"SHOP_REFRESH_TYPE_ADD_FREE="add_free"end)_R(
"game/consts/SmallGameConst",function(...)module(...,const)IS_PLAY_CARTOON="GoFoodMainPanel_isPlayCarToon"IS_PLAY_GUIDE=
"GoFoodMainPanel_isPlayGuide"SMALL_GAME_GOFOOD=1 end)_R("game/consts/SoloConst",function(...)module(...,const)
SOLO_STATUS_0=0 SOLO_STATUS_1=1 SOLO_STATUS_2=2 SOLO_STATUS_3=3 SOLO_STATUS_4=4 SOLO_STATUS_5=5 SOLO_STATUS_6=6
SOLO_STATUS_7=7 SOLO_STATUS_8=8 SOLO_STATUS_9=9 SOLO_STATUS_10=10 SOLO_STATUS_11=11 SOLO_STATUS_12=12 SOLO_STATUS_13=13
SOLO_STATUS_14=14 SOLO_STATUS_15=15 NO=0 PREPARE=10 WAIT_TIME_END=11 FIGHTING=20 FIGHTEND=30 REWARDEND=40 DONE=100 WIN=1
LOSE=2 end)_R("game/consts/SoulSkillConst",function(...)module(...,const,_PS)SOUL_SKIL_POS_NUM=4 REINFORCE_ITEM1=19044
REINFORCE_ITEM2=19045 SOULSKILL_QUALITY_DELEGATE={[3]=1500001,[4]=1500002,[5]=1500003,[6]=1500004,[7]=1500005,[8]=
1500006}end)_R("game/consts/SoundConst",function(...)module(...,const)SOUND_UI_NORMAL_OPEN=1 SOUND_UI_NORMAL_CLICK=2
SOUND_UI_NORMAL_CLOSE=3 SOUND_UI_NORMAL_BACK=4 SOUND_UI_NORMAL_TABBUTTON=5 SOUND_USER_LV_UP=6 SOUND_TX_GET_HERO=8
SOUND_HERO_LV_UP=9 SOUND_HERO_PROGRESS=10 SOUND_REFINERY_HERO_1=11 SOUND_REFINERY_HERO_2=12 SOUND_REBORN=13
SOUND_TX_ARM_STRENGTH=14 SOUND_TX_ARM_ADVANCE_ICON=15 SOUND_ARENA_REFRESH_PLAYER=19 SOUND_ARENA_BREAKOUT=20
SOUND_REFINERY_ARM_1=21 SOUND_TX_BAOWU_STRENGTH_ICON=22 SOUND_TX_BAOWU_STRENGTH=23 SOUND_REFINERY_ARM_2=24 SOUND_GODARM2
=25 SOUND_SWAP_EFFECT_1=26 SOUND_CREATEUSER_DICE=27 SOUND_CREATEUSER_GENDER=28 SOUND_LOGIN_LOGIN=29 SOUND_SHOP=37
SOUND_JIAOFEI=38 SOUND_TX_GENGDUO_BTN=39 SOUND_TASK=42 SOUND_REBEL_DAMAGEREWARD_BTN=44 SOUND_TX_HEROINFO_BTN=45
SOUND_MEMBER=46 SOUND_BATTLE_RECORD=47 SOUND_UI_PAIHANGBANG=48 SOUND_UI_STAR_SOUL=49 SOUND_DAILY_COPY_FIGHT_BTN=50
SOUND_TX_UI_FUBEN=51 SOUND_CHAT=54 SOUND_TX_UI_BUZHEN=56 SOUND_CHAT_SEND_BTN=58 SOUND_REFINERY_BTN=63
SOUND_BAG_OPEN_GRID_BTN=64 SOUND_SELECTED=65 SOUND_SUIPIAN_HECHENG=67 SOUND_CHANGE_PAGE_BTN=72 SOUND_UI_DIANJIBAOXIANG=
73 SOUND_CHICKKEN_BTN=74 SOUND_CLICK_BUILD=77 SOUND_TX_WUJIANGLIANHUA_CL=78 SOUND_TX_BAOWUJINGLIAN=79
SOUND_TX_HERO_STAR_SKILL=80 SOUND_TX_HERO_STAR=81 SOUND_TX_HERO_STAR_TEN=461 SOUND_TX_XINGONGNENGKAIQI=82
SOUND_TX_HUODEJIANGLI=83 SOUND_TX_JIANGLITUBAO=84 SOUND_RAFFLE_TEN_LIGHT=87 SOUND_TX_SL_SHENGLIMIANBAN=88
SOUND_LIMIT_ROUND=97 PASS_CITY_READY=99 SOUND_MINE_BACKGROUND=112 SOUND_RAFFLE_TEN=200 SOUND_ENVELOPE_OPEN_FLASH=201
SOUND_TX_DECOMPOSE=402 SOUND_TX_COPY_END_GET_STAR=403 SOUND_RAFFLE_OUT=401 SOUND_MATERIAL_COST_ICON=404
SOUND_RAFFLE_JUANZHOU=406 SOUND_BOSS_WARNING=407 SOUND_FIGHT_START_UI=408 SOUND_TURN_CARD=409 SOUND_RAFFLE_SKILL=411
SOUND_LEVELUP_EFFECT=412 SOUND_BOSS_BOSS_SHOW=415 SOUND_ITEM_HECHENG=417 SOUND_FIGHT_RAFFLE_UI=418 SOUND_BUY_SUCCESS=428
SOUND_RAFFLE_GAOJI_JUANZHOU=460 SOUND_FIGHT_RAFFLE_LINE_UI=451 SOUND_RANKLIST_PRAISE=422 SOUND_DOTA_CELL_SHOW=425
SOUND_DOTA_BOX_OPEN=427 SOUND_MISSION_GAIN=428 SOUND_FIGHT_SHAKE=430 SOUND_FIGHT_BLADE_LIGHT=431 SOUND_GAIN=432
SOUND_LEGION_BUILD_SUCCESS=434 SOUND_LEGION_IS_BUILD=435 SOUND_ARENA_DEFEATED=436 SOUND_RAFFLE_YELLOW=437
SOUND_LEGION_STRONGH_ITEM=439 SOUND_COPY_NEW_CHAPTER=440 SOUND_ENVELOPE_EXTEND=441 SOUND_TURN_CARD_SHOW_INFO=445
SOUND_SWAP_EFFECT_2=447 SOUND_HERO_STAR_FAILED=453 SOUND_GOLD_FLY=449 SOUND_RAFFLE_VIP=455 SOUND_SIDE_CLOSE_PANEL=458
SOUND_ITEM_SHOW=462 SOUND_RAFFLE_FLOAT=474 SOUND_RAFFLE_BIGGER=473 SOUND_PASSCITY_BOX=485 SOUND_PASSCITY_GAME_OVER=486
SOUND_PASSCITY_OPEN_BOX=489 SOUND_REBEL_RANK_UP=491 SOUND_PASS_CITY_RUN_BLACK=493 SOUND_PASS_CITY_RUN=494
SOUND_SEVENSTAR_STAR=496 SOUND_SEVENSTAR_GODARM1=498 SOUND_BOSS_WORD_SHOW=501 SOUND_RAFFLE_HERE=505 SOUND_RAFFLE_RED1=
506 SOUND_RAFFLE_RED2=507 SOUND_SEVENSTAR_BAO=517 SOUND_ARENA_MAN_FIRST=1008 SOUND_ARENA_WOMAN_FIRST=1010
SOUND_ARENA_MAN_POSUP=1000018 SOUND_ARENA_WOMAN_POSUP=1000019 SOUND_CROSS_BATTLE_REFRESH=1000026 SOUND_BOSS_ATTACK_TIPS=
1000034 SOUND_LEGION_BATTLE_BLUE_FIRE=700 SOUND_LEGION_BATTLE_RED_FIRE=701 SOUND_LEGION_BATTLE_KILL_2=702
SOUND_LEGION_BATTLE_KILL_3=703 SOUND_LEGION_BATTLE_KILL_4=704 SOUND_LEGION_BATTLE_KILL_5=715 SOUND_LEGION_BATTLE_KILL_6=
716 SOUND_LEGION_BATTLE_FIGHT_1=705 SOUND_LEGION_BATTLE_FIGHT_2=706 SOUND_LEGION_BATTLE_FIGHT_3=707
SOUND_LEGION_BATTLE_ENTER=708 SOUND_LEGION_BATTLE_MIAOSHA=709 SOUND_LEGION_BATTLE_ZHONGJIE=710 SOUND_LEGION_BATTLE_VS=
711 SOUND_LEGION_BATTLE_VSFIRE=712 SOUND_LEGION_BATTLE_DEATH=713 SOUND_LEGION_BATTLE_LOCK=717 SOUND_ARENACS_ENTER_APPLY=
718 SOUND_ARENACS_EXCHANGE_STATE=719 SOUND_ARENACS_SIGNUP=720 SOUND_FIGHT_JIESUAN=476 SOUND_LEGION_BATTLE_USER_1=309
SOUND_LEGION_BATTLE_USER_2=310 SOUND_LEGION_BATTLE_USER_3=311 SOUND_LEGION_BATTLE_USER_4=312 SOUND_LEGION_BATTLE_USER_5=
313 SOUND_LEGION_BATTLE_USER_6=314 SOUND_LEGION_BATTLE_USER_7=321 SOUND_LEGION_BATTLE_USER_8=322 SOUND_VALENTINE_BAN=511
SOUND_VALENTINE_FEI=512 SOUND_VALENTINE_BIXIN=513 SOUND_VALENTINE_BOX=514 SOUND_CHESS_SHOP_LOCK=550
SOUND_CHESS_SHOP_UNLOCK=551 SOUND_CHESS_BUY_EXP=552 SOUND_FIRST_RIDE_ENTER=356 SOUND_ACT_SIX_SHOP_ENTER=357
SOUND_ACT_HOLIDAY_APPEAR=573 SOUND_ACT_HOLIDAY_OPEN=574 SOUND_ACT_HOLIDAY_CLOSE=575 end)_R("game/consts/SpineConst",
function(...)module(...,const)SKILL_ANGRY="SKILL_ANGRY"SKILL_ATTACK="SKILL_ATTACK"SKILL_ADD1="SKILL_ADD1"SKILL_ADD2=
"SKILL_ADD2"HURT="HURT"STAND="STAND"MOVE="MOVE"FALL="FALL"VICTORY="VICTORY"FLY="FLY"RISE="RISE"ENTRY="ENTRY"BANDIT_JUMP=
"BANDIT_JUMP"SKILL_BANDIT1="SKILL_BANDIT1"SKILL_BANDIT2="SKILL_BANDIT2"SKILL_BANDIT3="SKILL_BANDIT3"SKILL_BANDIT4=
"SKILL_BANDIT4"SURPRISE="SURPRISE"ANGER="ANGER"SAD="SAD"HAPPY="HAPPY"LIHUI="LIHUI"NORMAL="NORMAL"SHIHUA="SHIHUA"HEIHUALH
="HEIHUALIHUI"end)_R("game/consts/SpineEventConst",function(...)module(...,const)START_EVENT=1 END_EVENT=2
COMPLETE_EVENT=3 FRAME_EVENT=4 end)_R("game/consts/StoryConsts",function(...)module(...,const)EVENT_TYPE_SPECIAL=
"StoryConsts.event_type_special"EVENT_TYPE_NPC_FACE="StoryConsts.event_type_npc_face"EVENT_TYPE_DIALOG=
"StoryConsts.event_type_dialog"EVENT_TYPE_CHANGE_NPC_ACTION="StoryConsts.event_type_change_npc_action"
EVENT_TYPE_CREATE_NPC="StoryConsts.event_type_create_npc"EVENT_TYPE_MOVE_NPC="StoryConsts.event_type_move_npc"
EVENT_TYPE_DELETE_NPC="StoryConsts.event_type_delete_npc"EVENT_TYPE_SELECT="StoryConsts.event_type_select"
EVENT_TYPE_SPECIAL_TEXT="StoryConsts.event_type_special_text"EVENT_TYPE_PLAY_MOTION="StoryConsts.event_type_play_motion"
EVENT_TYPE_CHANGE_SCENE="StoryConsts.event_type_change_scene"EVENT_TYPE_POP_DIALOG="StoryConsts.event_type_pop_dialog"
DIALOG_DIRECTION_LEFT=1 DIALOG_DIRECTION_RIGHT=2 end)_R("game/consts/SuperMapBrawlConst",function(...)module(...,const,
_PS)COMPETITION={MATC_CLOSE=-1,WEEK_1=1,WEEK_2=2,WEEK_3=3,WEEK_4=4,MONTHLY=5}COMPETITION_DES={[COMPETITION.WEEK_1]=lang(
"translate_3703"),[COMPETITION.WEEK_2]=lang("translate_3704"),[COMPETITION.WEEK_3]=lang("translate_3705"),[COMPETITION.WEEK_4]
=lang("translate_3706"),[COMPETITION.MONTHLY]=lang("translate_3707")}COMPETITION_PHASE={PREPARATION_PHASE=1,
REGISTRATION_PHASE=2,REGISTRATION_DISPLAY_PHASE=3,COMPETITION_PREPARE=4,PROTECT_PHASE=5,CONFUSED_PHASE=6,
COMPETITION_BRAWL_PHASE=9,COMPETITION_DISPLAY_PHASE=7,NONE_PHASE=8}COMPETITION_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]
={title=lang("ui_3226"),dec=lang("translate_3708")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),
dec=lang("translate_3709")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3711")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3711")},[
COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_3713"),dec=lang("translate_3714")},[COMPETITION_PHASE.CONFUSED_PHASE]
={title=lang("translate_3715"),dec=lang("translate_3714")},[COMPETITION_PHASE.COMPETITION_BRAWL_PHASE]={title=lang(
"translate_3825"),dec=lang("translate_3714")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]={title=lang("translate_3716"),
dec=lang("translate_3717")},}COMPETITION_QUICK_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={title=lang("ui_3226"),
dec=lang("translate_3718")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),dec=lang(
"translate_2753")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3719")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3719")},[
COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_3713"),dec=lang("translate_2757")},[COMPETITION_PHASE.CONFUSED_PHASE]
={title=lang("translate_3715"),dec=lang("translate_2757")},[COMPETITION_PHASE.COMPETITION_BRAWL_PHASE]={title=lang(
"translate_3825"),dec=lang("translate_2757")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]={title=lang("translate_3716"),
dec=lang("translate_3720")},}CC_ITEM_TYPE={barrier=1,normal_buider=2,base_camp=3}CC_ITEM_SPE_TYPE={big_item=1}
ITEM_ZORDR_LV={mark=1,barrier=10001,builder=10001,builder_effect=10101,route=20001}MGRAPH_WEIGHT={NO_WAY=0,NORMAL=1}
EGuildWarUserState={GWUS_WATCH=0,GWUS_MARCH=1,GWUS_DEAD=2,GWUS_DEF_ATK=3,GWUS_GAME_OVER=4}MAP_ACT_INFO={NORMAL_TYPE=0,
ENEMYATTACK_TYPE=1,REVIVING_TYPE=2,BATTLE_TYPE=3,MARCH_TYPE=4,STATIONED_TYPE=5,}CC_ERR_CODE={ErrGuildWarSelfInBattle=1,
ErrGuildWarTargetInBattle=2,ErrGuildWarInProtectTime=3,ErrGuildWarCanNotFindPath=4,ErrGuildWarSameGuild=5,
ErrGuildWarCanPVP=6,ErrGuildWarBuildHPLimit=7,ErrGuildWarMarchSpeedUpCD=8,ErrGuildWarMarchMinWalkLimit=9,
ErrGuildWarTargetInMarch=10,ErrGuildWarTargetGameOver=11,ErrGuildWarSelfGameOver=12,ErrGuildWarTargetChgPos=13,
ErrGuildWarInTransitionTime=14,ErrGuildWarInCrazyTime=15}CC_NOTI_PUSH_ALLDATA="cc_noti_push_alldata"CC_NOTI_PHASE_CHANGE
="cc_noti_phase_change"CC_NOTI_TOUCH_MAP="cc_noti_touch_type"CC_NOTI_WORLD_MAP_ADD_ITEM="cc_noti_world_map_add_item"
CC_HIDE_MAP_ITEMS="cc_hide_map_items"CC_NOTI_GAME_OVER="cc_noti_game_over"CC_PUSH_USER_INFO_CHANGE=
"cc_push_user_info_change"CC_PUSH_USER_STATE_CHANGE="cc_push_user_state_change"CC_PUSH_USER_POS_CHANGE=
"cc_push_user_pos_change"CC_PUSH_USER_ENERGY_CHANGE="cc_push_user_energy_change"CC_PUSH_USER_POWER_CHANGE=
"cc_push_user_power_change"CC_PUSH_USER_REVIVE_CHANGE="cc_push_user_revive_change"CC_PUSH_BUILD_GUILD_CHANGE=
"cc_push_build_guild_change"CC_PUSH_BUILD_HP_CHANGE="cc_push_build_hp_change"CC_PUSH_ENTER_MAP="cc_push_enter_map"
CC_PUSH_BUILD_BATTLE_BEGIN="cc_push_build_battle_begin"CC_PUSH_BUILD_BATTLE_END="cc_push_build_battle_end"
CC_PUSH_MARCH_CHANGE="cc_push_march_change"CC_SET_LOCALIZATION="cc_set_localization"CC_NOTE_NETWORKCLOSED=
"cc_note_networkclosed"CC_PUSH_USER_MARCH_SPEED_UP="cc_push_user_march_speed_up"CC_PUSH_BATTLE_RESULT=
"cc_push_battle_result"CC_NOTE_GOTO_BATTLE_LIST="cc_note_goto_battle_list"CC_NOTE_MAP_SCALE="cc_note_map_scale"
CC_NOTE_MAP_TASK_RP="cc_note_map_task_rp"CC_NOTE_REFRESH_ONHOOK_REWARD="cc_note_refresh_onhook_reward"
CC_NOTE_REFRESH_ONHOOK_RED="cc_note_refresh_onhook_red"CC_NOTE_STAY_SOCKET="cc_note_stay_socket"CC_NOTE_ENTER_BRAWL=
"cc_note_enter_brawl"end)_R("game/consts/SuperMapConst",function(...)module(...,const,_PS)COMPETITION={MATC_CLOSE=-1,
WEEK_1=1,WEEK_2=2,WEEK_3=3,WEEK_4=4,MONTHLY=5}COMPETITION_DES={[COMPETITION.WEEK_1]=lang("translate_3703"),[COMPETITION.WEEK_2]
=lang("translate_3704"),[COMPETITION.WEEK_3]=lang("translate_3705"),[COMPETITION.WEEK_4]=lang("translate_3706"),[
COMPETITION.MONTHLY]=lang("translate_3707")}COMPETITION_PHASE={PREPARATION_PHASE=1,REGISTRATION_PHASE=2,
REGISTRATION_DISPLAY_PHASE=3,COMPETITION_PREPARE=4,PROTECT_PHASE=5,CONFUSED_PHASE=6,COMPETITION_DISPLAY_PHASE=7,
NONE_PHASE=8}COMPETITION_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={title=lang("ui_3226"),dec=lang(
"translate_3708")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),dec=lang("translate_3709")},[
COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang("translate_3711")},[
COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3711")},[COMPETITION_PHASE.PROTECT_PHASE]
={title=lang("translate_3713"),dec=lang("translate_3714")},[COMPETITION_PHASE.CONFUSED_PHASE]={title=lang(
"translate_3715"),dec=lang("translate_3714")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]={title=lang("translate_3716"),
dec=lang("translate_3717")},}COMPETITION_QUICK_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={title=lang("ui_3226"),
dec=lang("translate_3718")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),dec=lang(
"translate_2753")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3719")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3719")},[
COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_3713"),dec=lang("translate_2757")},[COMPETITION_PHASE.CONFUSED_PHASE]
={title=lang("translate_3715"),dec=lang("translate_2757")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]={title=lang(
"translate_3716"),dec=lang("translate_3720")},}CC_NOTE_REFRESH_ONHOOK_REWARD="cc_note_refresh_onhook_reward"
CC_NOTE_REFRESH_ONHOOK_RED="cc_note_refresh_onhook_red"CC_ITEM_TYPE={barrier=1,normal_buider=2,base_camp=3,random_buider
=4}CC_ITEM_SPE_TYPE={big_item=1}ITEM_ZORDR_LV={mark=1,barrier=10001,builder=10001,builder_effect=10101,route=20001}
MGRAPH_WEIGHT={NO_WAY=0,NORMAL=1}EGuildWarUserState={GWUS_WATCH=0,GWUS_MARCH=1,GWUS_DEAD=2,GWUS_DEF_ATK=3,GWUS_GAME_OVER
=4}MAP_ACT_INFO={NORMAL_TYPE=0,ENEMYATTACK_TYPE=1,REVIVING_TYPE=2,BATTLE_TYPE=3,MARCH_TYPE=4,STATIONED_TYPE=5,}
CC_ERR_CODE={ErrGuildWarSelfInBattle=1,ErrGuildWarTargetInBattle=2,ErrGuildWarInProtectTime=3,ErrGuildWarCanNotFindPath=
4,ErrGuildWarSameGuild=5,ErrGuildWarCanPVP=6,ErrGuildWarBuildHPLimit=7,ErrGuildWarMarchSpeedUpCD=8,
ErrGuildWarMarchMinWalkLimit=9,ErrGuildWarTargetInMarch=10,ErrGuildWarTargetGameOver=11,ErrGuildWarSelfGameOver=12,
ErrGuildWarTargetChgPos=13}CC_NOTI_PUSH_ALLDATA="cc_noti_push_alldata"CC_NOTI_PHASE_CHANGE="cc_noti_phase_change"
CC_NOTI_TOUCH_MAP="cc_noti_touch_type"CC_NOTI_WORLD_MAP_ADD_ITEM="cc_noti_world_map_add_item"CC_HIDE_MAP_ITEMS=
"cc_hide_map_items"CC_NOTI_GAME_OVER="cc_noti_game_over"CC_PUSH_USER_INFO_CHANGE="cc_push_user_info_change"
CC_PUSH_USER_STATE_CHANGE="cc_push_user_state_change"CC_PUSH_USER_POS_CHANGE="cc_push_user_pos_change"
CC_PUSH_USER_ENERGY_CHANGE="cc_push_user_energy_change"CC_PUSH_USER_POWER_CHANGE="cc_push_user_power_change"
CC_PUSH_USER_REVIVE_CHANGE="cc_push_user_revive_change"CC_PUSH_BUILD_GUILD_CHANGE="cc_push_build_guild_change"
CC_PUSH_BUILD_HP_CHANGE="cc_push_build_hp_change"CC_PUSH_ENTER_MAP="cc_push_enter_map"CC_PUSH_BUILD_BATTLE_BEGIN=
"cc_push_build_battle_begin"CC_PUSH_BUILD_BATTLE_END="cc_push_build_battle_end"CC_PUSH_MARCH_CHANGE=
"cc_push_march_change"CC_SET_LOCALIZATION="cc_set_localization"CC_NOTE_NETWORKCLOSED="cc_note_networkclosed"
CC_PUSH_USER_MARCH_SPEED_UP="cc_push_user_march_speed_up"CC_PUSH_BATTLE_RESULT="cc_push_battle_result"
CC_NOTE_GOTO_BATTLE_LIST="cc_note_goto_battle_list"CC_NOTE_MAP_SCALE="cc_note_map_scale"CC_NOTE_MAP_TASK_RP=
"cc_note_map_task_rp"end)_R("game/consts/SuperMapCopyConst",function(...)module(...,const,_PS)module(...,const,_PS)
COMPETITION={MATC_CLOSE=-1,WEEK_1=1,WEEK_2=2,WEEK_3=3,WEEK_4=4,MONTHLY=5}COMPETITION_DES={[COMPETITION.WEEK_1]=lang(
"translate_3703"),[COMPETITION.WEEK_2]=lang("translate_3704"),[COMPETITION.WEEK_3]=lang("translate_3705"),[COMPETITION.WEEK_4]
=lang("translate_3706"),[COMPETITION.MONTHLY]=lang("translate_3707")}COMPETITION_PHASE={PREPARATION_PHASE=1,
REGISTRATION_PHASE=2,REGISTRATION_DISPLAY_PHASE=3,COMPETITION_PREPARE=4,PROTECT_PHASE=5,CONFUSED_PHASE=6,
COMPETITION_DISPLAY_PHASE=7,NONE_PHASE=8}COMPETITION_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={title=lang(
"ui_3226"),dec=lang("translate_3708")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),dec=lang(
"translate_3709")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3711")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3711")},[
COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_3713"),dec=lang("translate_3714")},[COMPETITION_PHASE.CONFUSED_PHASE]
={title=lang("translate_3715"),dec=lang("translate_3714")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]={title=lang(
"translate_3716"),dec=lang("translate_3717")},}COMPETITION_QUICK_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={title
=lang("ui_3226"),dec=lang("translate_3718")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),dec=
lang("translate_2753")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3719")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3719")},[
COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_3713"),dec=lang("translate_2757")},[COMPETITION_PHASE.CONFUSED_PHASE]
={title=lang("translate_3715"),dec=lang("translate_2757")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]={title=lang(
"translate_3716"),dec=lang("translate_3720")},}CC_ITEM_TYPE={barrier=1,normal_buider=2,base_camp=3}CC_ITEM_SPE_TYPE={
big_item=1}ITEM_ZORDR_LV={mark=1,barrier=10001,builder=10001,builder_effect=10101,route=20001}MGRAPH_WEIGHT={NO_WAY=0,
NORMAL=1}EGuildWarUserState={GWUS_WATCH=0,GWUS_MARCH=1,GWUS_DEAD=2,GWUS_DEF_ATK=3,GWUS_GAME_OVER=4}MAP_ACT_INFO={
NORMAL_TYPE=0,ENEMYATTACK_TYPE=1,REVIVING_TYPE=2,BATTLE_TYPE=3,MARCH_TYPE=4,STATIONED_TYPE=5,}CC_ERR_CODE={
ErrGuildWarSelfInBattle=1,ErrGuildWarTargetInBattle=2,ErrGuildWarInProtectTime=3,ErrGuildWarCanNotFindPath=4,
ErrGuildWarSameGuild=5,ErrGuildWarCanPVP=6,ErrGuildWarBuildHPLimit=7,ErrGuildWarMarchSpeedUpCD=8,
ErrGuildWarMarchMinWalkLimit=9,ErrGuildWarTargetInMarch=10,ErrGuildWarTargetGameOver=12,ErrGuildWarSelfGameOver=13,
ErrGuildWarTargetChgPos=14,ErrGuildWarReset=15}CC_NOTI_PUSH_ALLDATA="cc_copy_noti_push_alldata"CC_NOTI_PHASE_CHANGE=
"cc_copy_noti_phase_change"CC_NOTI_TOUCH_MAP="cc_copy_noti_touch_type"CC_NOTI_WORLD_MAP_ADD_ITEM=
"cc_copy_noti_world_map_add_item"CC_HIDE_MAP_ITEMS="cc_copy_hide_map_items"CC_NOTI_GAME_OVER="cc_copy_noti_game_over"
CC_PUSH_USER_INFO_CHANGE="cc_copy_push_user_info_change"CC_PUSH_USER_STATE_CHANGE="cc_copy_push_user_state_change"
CC_PUSH_USER_POS_CHANGE="cc_copy_push_user_pos_change"CC_PUSH_USER_ENERGY_CHANGE="cc_copy_push_user_energy_change"
CC_PUSH_USER_POWER_CHANGE="cc_copy_push_user_power_change"CC_PUSH_USER_REVIVE_CHANGE="cc_copy_push_user_revive_change"
CC_PUSH_BUILD_GUILD_CHANGE="cc_copy_push_build_guild_change"CC_PUSH_BUILD_HP_CHANGE="cc_copy_push_build_hp_change"
CC_PUSH_BUILD_MONSTER_CHANGE="cc_copy_push_build_monster_change"CC_PUSH_REFRESH_USER_INFO_CHANGE=
"cc_copy_push_refresh_user_info_change"CC_PUSH_ENTER_MAP="cc_copy_push_enter_map"CC_PUSH_BUILD_BATTLE_BEGIN=
"cc_copy_push_build_battle_begin"CC_PUSH_BUILD_BATTLE_END="cc_copy_push_build_battle_end"CC_PUSH_MARCH_CHANGE=
"cc_copy_push_march_change"CC_PUSH_BUILD_RECERVE_REWARD="cc_copy_push_build_receive_Reward"CC_PUSH_MEMBER_LEAVE_GUILD=
"cc_copy_push_member_leave_guild"CC_SET_LOCALIZATION="cc_copy_set_localization"CC_NOTE_NETWORKCLOSED=
"cc_copy_note_networkclosed"CC_PUSH_USER_MARCH_SPEED_UP="cc_copy_push_user_march_speed_up"CC_PUSH_BATTLE_RESULT=
"cc_copy_push_battle_result"CC_NOTE_GOTO_BATTLE_LIST="cc_copy_note_goto_battle_list"CC_NOTE_MAP_SCALE=
"cc_copy_note_map_scale"CC_NOTE_MAP_TASK_RP="cc_copy_note_map_task_rp"CC_NOTE_REFRESH_ONHOOK_REWARD=
"cc_copy_note_refresh_onhook_reward"CC_NOTE_REFRESH_ONHOOK_RED="cc_copy_note_refresh_onhook_red"end)_R(
"game/consts/SuperMapEmperConst",function(...)module(...,const,_PS)PAGEID={DAILY=1,DETAIL=2,RANK=3,BOSS=4,RUSH=5,}
COMPETITION={MATC_CLOSE=-1,WEEK_1=1,WEEK_2=2,WEEK_3=3,WEEK_4=4,MONTHLY=5}COMPETITION_DES={[COMPETITION.WEEK_1]=lang(
"translate_3703"),[COMPETITION.WEEK_2]=lang("translate_3704"),[COMPETITION.WEEK_3]=lang("translate_3705"),[COMPETITION.WEEK_4]
=lang("translate_3706"),[COMPETITION.MONTHLY]=lang("translate_3707")}COMPETITION_PHASE={PREPARATION_PHASE=1,
REGISTRATION_PHASE=2,REGISTRATION_DISPLAY_PHASE=3,COMPETITION_PREPARE=4,COMPETITION_BRAWL_PHASE=9,
COMPETITION_DISPLAY_PHASE=7,NONE_PHASE=8}CLANBATTLE_PHASE={PREPARATION_PHASE=1,MATCHING_PHASE=2,ACTIVITY1_PHASE=3,
ACTIVITY2_PHASE=4,ACTIVITY3_PHASE=5,ACTIVITY4_PHASE=6,ACTIVITY5_PHASE=7,ACTIVITY6_PHASE=8,COMPETITION_PREPARE=9,
COMPETITION_BRAWL_PHASE=10,COMPETITION_SECOND=11,COMPETITION_ROB1=12,COMPETITION_ROB2=13,COMPETITION_ROB3=14,
COMPETITION_ROB4=15,COMPETITION_ROB5=16,COMPETITION_ROB6=17,COMPETITION_REWARD=18,COMPETITION_BRAWL_DISPLAY_PHASE=19,
COMPETITION_DISPLAY_PHASE=20,COMPETITION_CLOSE_PHASE=21,}COMPETITION_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={
title=lang("ui_3226"),dec=lang("translate_3708")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),
dec=lang("translate_3709")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3711")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3711")},[
COMPETITION_PHASE.COMPETITION_BRAWL_PHASE]={title=lang("translate_3825"),dec=lang("translate_3714")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]
={title=lang("translate_3716"),dec=lang("translate_3717")},}COMPETITION_QUICK_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]
={title=lang("ui_3226"),dec=lang("translate_3718")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),
dec=lang("translate_2753")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3719")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3719")},[
COMPETITION_PHASE.COMPETITION_BRAWL_PHASE]={title=lang("translate_3825"),dec=lang("translate_2757")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]
={title=lang("translate_3716"),dec=lang("translate_3720")},}CC_ITEM_TYPE={barrier=1,normal_buider=2,base_camp=3}
CC_ITEM_SPE_TYPE={big_item=1}ITEM_ZORDR_LV={mark=1,barrier=10001,builder=10001,builder_effect=10101,route=20001}
MGRAPH_WEIGHT={NO_WAY=0,NORMAL=1}EGuildWarUserState={GWUS_WATCH=0,GWUS_MARCH=1,GWUS_DEAD=2,GWUS_DEF_ATK=3,GWUS_GAME_OVER
=4}MAP_ACT_INFO={NORMAL_TYPE=0,ENEMYATTACK_TYPE=1,REVIVING_TYPE=2,BATTLE_TYPE=3,MARCH_TYPE=4,STATIONED_TYPE=5,
RANDOM_TYPE=6}CC_ERR_CODE={ErrGuildWarSelfInBattle=1,ErrGuildWarTargetInBattle=2,ErrGuildWarInProtectTime=3,
ErrGuildWarCanNotFindPath=4,ErrGuildWarSameGuild=5,ErrGuildWarCanPVP=6,ErrGuildWarBuildHPLimit=7,
ErrGuildWarMarchSpeedUpCD=8,ErrGuildWarMarchMinWalkLimit=9,ErrGuildWarTargetInMarch=10,ErrGuildWarTargetGameOver=11,
ErrGuildWarSelfGameOver=12,ErrGuildWarTargetChgPos=13,ErrGuildWarInTransitionTime=14,ErrGuildWarInCrazyTime=15}
CC_NOTI_PUSH_ALLDATA="cc_noti_push_alldata"CC_NOTI_PHASE_CHANGE="cc_noti_phase_change"CC_NOTI_TOUCH_MAP=
"cc_noti_touch_type"CC_NOTI_WORLD_MAP_ADD_ITEM="cc_noti_world_map_add_item"CC_HIDE_MAP_ITEMS="cc_hide_map_items"
CC_NOTI_GAME_OVER="cc_noti_game_over"CC_PUSH_USER_INFO_CHANGE="cc_push_user_info_change"CC_PUSH_USER_STATE_CHANGE=
"cc_push_user_state_change"CC_PUSH_USER_POS_CHANGE="cc_push_user_pos_change"CC_PUSH_USER_ENERGY_CHANGE=
"cc_push_user_energy_change"CC_PUSH_USER_POWER_CHANGE="cc_push_user_power_change"CC_PUSH_USER_GEMNUM_CHANGE=
"cc_push_user_gem_num_change"CC_PUSH_USER_REVIVE_CHANGE="cc_push_user_revive_change"CC_PUSH_BUILD_GUILD_CHANGE=
"cc_push_build_guild_change"CC_PUSH_BUILD_HP_CHANGE="cc_push_build_hp_change"CC_PUSH_NPC_CHANGE_BUILD=
"cc_push_npc_change_build"CC_PUSH_NPC_LIST_CHANGE="cc_push_npc_list_change"CC_PUSH_NPC_REMOVE="cc_push_npc_remove"
CC_PUSH_ENTER_MAP="cc_push_enter_map"CC_PUSH_BUILD_BATTLE_BEGIN="cc_push_build_battle_begin"CC_PUSH_BUILD_BATTLE_END=
"cc_push_build_battle_end"CC_PUSH_MARCH_CHANGE="cc_push_march_change"CC_SET_LOCALIZATION="cc_set_localization"
CC_NOTE_NETWORKCLOSED="cc_note_networkclosed"CC_PUSH_USER_MARCH_SPEED_UP="cc_push_user_march_speed_up"
CC_PUSH_BATTLE_RESULT="cc_push_battle_result"CC_NOTE_GOTO_BATTLE_LIST="cc_note_goto_battle_list"CC_NOTE_MAP_SCALE=
"cc_note_map_scale"CC_NOTE_MAP_TASK_RP="cc_note_map_task_rp"CC_NOTE_REFRESH_ONHOOK_REWARD=
"cc_note_refresh_onhook_reward"CC_NOTE_REFRESH_ONHOOK_RED="cc_note_refresh_onhook_red"CC_NOTE_STAY_SOCKET=
"cc_note_stay_socket"CC_NOTE_ENTER_BRAWL="cc_note_enter_brawl"CC_NOTE_ROUND_CHANGE="cc_note_round_change"
CC_NOTE_OPEN_RANDOM_BUILD="cc_note_open_random_build"CC_NOTE_CLOSE_RANDOM_BUILD="cc_note_close_random_build"
CC_NOTE_CLOSE_RANDOM_BUILD_USER_RETURN="cc_note_close_random_build_user_return"end)_R("game/consts/SuperMapFodderConst",
function(...)module(...,const,_PS)COMPETITION={MATC_CLOSE=-1,WEEK_1=1,WEEK_2=2,WEEK_3=3,WEEK_4=4,MONTHLY=5}
COMPETITION_DES={[COMPETITION.WEEK_1]=lang("translate_4625"),[COMPETITION.WEEK_2]=lang("translate_4626"),[COMPETITION.WEEK_3]
=lang("translate_4627"),[COMPETITION.WEEK_4]=lang("translate_4628"),[COMPETITION.MONTHLY]=lang("translate_4629")}
COMPETITION_PHASE={PREPARATION_PHASE=1,REGISTRATION_PHASE=2,REGISTRATION_DISPLAY_PHASE=3,COMPETITION_PREPARE=4,
PROTECT_PHASE=5,CONFUSED_PHASE=6,COMPETITION_DISPLAY_PHASE=7,NONE_PHASE=8}COMPETITION_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]
={title=lang("translate_4630"),dec=lang("translate_4631")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang(
"translate_4632"),dec=lang("translate_4633")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang(
"translate_4634"),dec=lang("translate_4635")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_4636"),dec=
lang("translate_4635")},[COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_4637"),dec=lang("translate_4638")},[
COMPETITION_PHASE.CONFUSED_PHASE]={title=lang("translate_4639"),dec=lang("translate_4638")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]
={title=lang("translate_4640"),dec=lang("translate_4641")},}COMPETITION_QUICK_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]
={title=lang("translate_4630"),dec=lang("translate_4642")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang(
"translate_4632"),dec=lang("translate_4643")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang(
"translate_4634"),dec=lang("translate_4644")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_4636"),dec=
lang("translate_4644")},[COMPETITION_PHASE.PROTECT_PHASE]={title=lang("translate_4637"),dec=lang("translate_4645")},[
COMPETITION_PHASE.CONFUSED_PHASE]={title=lang("translate_4639"),dec=lang("translate_4645")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]
={title=lang("translate_4640"),dec=lang("translate_4646")},}COMPETITIONFB={NOT_START=-1,APPLY=0,ATK64=1,ATK32=2,ATK16=3,
ATK8=4,ATK4=5,ATK2=6,ATK1=7,}COMPETITIONFB_RESULT_DES={[COMPETITIONFB.ATK64]=lang("ui_5217"),[COMPETITIONFB.ATK32]=lang(
"ui_2448"),[COMPETITIONFB.ATK16]=lang("ui_1619"),[COMPETITIONFB.ATK8]=lang("ui_4856"),[COMPETITIONFB.ATK4]=lang(
"ui_5199"),[COMPETITIONFB.ATK2]=""}COMPETITIONFB_RESULT_LOSE_DES={[COMPETITIONFB.ATK64]=lang("ui_5193"),[COMPETITIONFB.ATK32]
=lang("ui_5217"),[COMPETITIONFB.ATK16]=lang("ui_2448"),[COMPETITIONFB.ATK8]=lang("ui_1619"),[COMPETITIONFB.ATK4]=lang(
"ui_4856"),[COMPETITIONFB.ATK2]=lang("ui_5199")}COMPETITIONFB_DES={[COMPETITIONFB.APPLY]=lang("translate_3188"),[
COMPETITIONFB.ATK64]=lang("ui_5193"),[COMPETITIONFB.ATK32]=lang("ui_5217"),[COMPETITIONFB.ATK16]=lang("ui_2448"),[
COMPETITIONFB.ATK8]=lang("ui_1619"),[COMPETITIONFB.ATK4]=lang("ui_4856"),[COMPETITIONFB.ATK2]=lang("ui_5199"),[
COMPETITIONFB.ATK1]=lang("translate_4647"),}COMPETITIONFB_DES_NOTIFY={[COMPETITIONFB.NOT_START]=lang("translate_4648"),[
COMPETITIONFB.APPLY]=lang("translate_3188"),[COMPETITIONFB.ATK64]=lang("ui_5217"),[COMPETITIONFB.ATK32]=lang("ui_2448"),[
COMPETITIONFB.ATK16]=lang("ui_1619"),[COMPETITIONFB.ATK8]=lang("translate_123"),[COMPETITIONFB.ATK4]=lang("ui_4856"),[
COMPETITIONFB.ATK2]=lang("ui_5199"),[COMPETITIONFB.ATK1]=lang("translate_4647"),}COMPETITIONFB_RANK={[COMPETITIONFB.ATK64]
=64,[COMPETITIONFB.ATK32]=32,[COMPETITIONFB.ATK16]=16,[COMPETITIONFB.ATK8]=8,[COMPETITIONFB.ATK4]=4,[COMPETITIONFB.ATK2]
=2,[COMPETITIONFB.ATK1]=1,}COMPETITIONFB_STATE={NOT_START=0,ON_SIGNING=1,ON_MATCH=2,GAP=3,SPECTATE=4,FIGHT=5,END=6}
COMPETITIONFB_PHASE_DES={[COMPETITIONFB_STATE.NOT_START]={title=lang("ui_3226"),dec=lang("translate_4649")},[
COMPETITIONFB_STATE.ON_SIGNING]={title=lang("translate_3188"),dec=lang("ui_1245")},[COMPETITIONFB_STATE.ON_MATCH]={title
=lang("translate_3188"),dec=lang("translate_4650")},[COMPETITIONFB_STATE.GAP]={title=lang("translate_4651"),dec=lang(
"translate_4649")},[COMPETITIONFB_STATE.SPECTATE]={title=lang("translate_4652"),dec=lang("translate_4653")},[
COMPETITIONFB_STATE.FIGHT]={title=lang("translate_4654"),dec=lang("translate_2964")},[COMPETITIONFB_STATE.END]={title=
lang("translate_4655"),dec=lang("translate_4656")},}COMPETITIONFB_PHASE_DES_NOTIFY={[COMPETITIONFB_STATE.NOT_START]={
title=lang("ui_3226"),dec=lang("translate_2752")},[COMPETITIONFB_STATE.ON_SIGNING]={title=lang("translate_3188"),dec=
lang("ui_1245")},[COMPETITIONFB_STATE.ON_MATCH]={title=lang("translate_4657"),dec=lang("translate_4650")},[
COMPETITIONFB_STATE.GAP]={title=lang("translate_4658"),dec=lang("translate_4649")},[COMPETITIONFB_STATE.SPECTATE]={title
=lang("translate_3560"),dec=lang("translate_4653")},[COMPETITIONFB_STATE.FIGHT]={title=lang("translate_4659"),dec=lang(
"translate_2964")},[COMPETITIONFB_STATE.END]={title=lang("translate_4660"),dec=lang("translate_4656")},}CC_ITEM_TYPE={
barrier=1,normal_buider=2,base_camp=3,start_point=4,end_point=5,fix_point=6,item_point=7,}CC_ITEM_SPE_TYPE={big_item=1}
ITEM_ZORDR_LV={mark=1,route_color=1001,barrier=10001,builder=10001,builder_effect=10101,vision=11001,route=20001,
route_fodder=20010,route_user=20011,prop=20021,}MGRAPH_WEIGHT={NO_WAY=0,NORMAL=1}EGuildWarUserState={GWUS_WATCH=0,
GWUS_MARCH=1,GWUS_DEAD=2,GWUS_DEF_ATK=3,GWUS_GAME_OVER=4}FODDERSTATE={FBCART_MARCH=0,FBCART_ARRIVE=1,FBCART_SETTLE=2,}
FODDERBATTLESTATE={FBCART_BATTLE_ING=0,FBCART_BATTLE_NONE=1}FODDER_ANI_STATE={MARCH=0,BATTLE=1,DEAD=2,}MAP_ACT_INFO={
NORMAL_TYPE=0,ENEMYATTACK_TYPE=1,REVIVING_TYPE=2,BATTLE_TYPE=3,MARCH_TYPE=4,STATIONED_TYPE=5,}CC_ERR_CODE={
ErrGuildWarSelfInBattle=1,ErrGuildWarTargetInBattle=2,ErrGuildWarInProtectTime=3,ErrGuildWarCanNotFindPath=4,
ErrGuildWarSameGuild=5,ErrGuildWarCanPVP=6,ErrGuildWarBuildHPLimit=7,ErrGuildWarMarchSpeedUpCD=8,
ErrGuildWarMarchMinWalkLimit=9,ErrGuildWarTargetInMarch=10,ErrGuildWarTargetGameOver=11,ErrGuildWarSelfGameOver=12,
ErrGuildWarTargetChgPos=13,ErrFodderBattleBranchHaveEnemys=20,ErrGuildWarUseItemLimit=21,ErrFodderBattleBranchIsPicking=
22,ErrFodderBattleCancelMarcStateWrong=23,ErrFodderBattleIsPickingItem=24,ErrFodderBattleCartPathHaveChanged=25,
ErrFodderBattleItemStateWrong=26,ErrFodderBattleOverSwitchPoint=27,ErrFodderBattleOverChallengeDistance=28}
CC_NOTI_PUSH_ALLDATA="fodder_cc_noti_push_alldata"CC_NOTI_PHASE_CHANGE="fodder_cc_noti_phase_change"CC_NOTI_TOUCH_MAP=
"fodder_cc_noti_touch_type"CC_NOTI_WORLD_MAP_ADD_ITEM="fodder_cc_noti_world_map_add_item"CC_HIDE_MAP_ITEMS=
"fodder_cc_hide_map_items"CC_NOTI_GAME_OVER="fodder_cc_noti_game_over"CC_PUSH_USER_INFO_CHANGE=
"fodder_cc_push_user_info_change"CC_PUSH_USER_STATE_CHANGE="fodder_cc_push_user_state_change"CC_PUSH_USER_POS_CHANGE=
"fodder_cc_push_user_pos_change"CC_PUSH_USER_POS_CHANGE_FOR_CARTTOTILE="fodder_cc_push_user_pos_change_for_carttotile"
CC_PUSH_USER_POS_CHANGE_FOR_TILETOCART="fodder_cc_push_user_pos_change_for_tiletocart"CC_PUSH_USER_ENERGY_CHANGE=
"fodder_cc_push_user_energy_change"CC_PUSH_USER_POWER_CHANGE="fodder_cc_push_user_power_change"
CC_PUSH_USER_REVIVE_CHANGE="fodder_cc_push_user_revive_change"CC_PUSH_BUILD_GUILD_CHANGE=
"fodder_cc_push_build_guild_change"CC_PUSH_BUILD_HP_CHANGE="fodder_cc_push_build_hp_change"CC_PUSH_ENTER_MAP=
"fodder_fodder_cc_push_enter_map"CC_PUSH_BUILD_BATTLE_BEGIN="fodder_cc_push_build_battle_begin"CC_PUSH_BUILD_BATTLE_END=
"fodder_cc_push_build_battle_end"CC_SET_LOCALIZATION="fodder_cc_set_localization"CC_NOTE_NETWORKCLOSED=
"fodder_cc_note_networkclosed"CC_PUSH_USER_MARCH_SPEED_UP="fodder_cc_push_user_march_speed_up"CC_PUSH_BATTLE_RESULT=
"fodder_cc_push_battle_result"CC_NOTE_GOTO_BATTLE_LIST="fodder_cc_note_goto_battle_list"CC_NOTE_MAP_SCALE=
"fodder_cc_note_map_scale"CC_NOTE_MAP_TASK_RP="fodder_cc_note_map_task_rp"CC_NOTE_REFRESH_ONHOOK_REWARD=
"fodder_cc_note_refresh_onhook_reward"CC_NOTE_REFRESH_ONHOOK_RED="fodder_cc_note_refresh_onhook_red"
CC_PUSH_USER_COORID_CHANGE="fodder_cc_push_user_coorid_change"CC_PUSH_CART_COORID_CHANGE=
"fodder_cc_push_cart_coorid_change"CC_PUSH_USER_MARCH_CHANGE="fodder_cc_push_user_march_change"CC_PUSH_USER_MARCH_STOP=
"fodder_cc_push_user_march_stop"CC_PUSH_MARCH_RATE_CHANGE="fodder_cc_push_march_rate_change"
CC_PUSH_CART_MARCH_RATE_CHANGE="fodder_cc_push_cart_march_rate_change"CC_PUSH_USER_MARCH_CANCEL=
"fodder_cc_push_user_march_cancel"CC_PUSH_ENTER_MAP_EVENT="fodder_cc_push_fodder_enter_event"CC_PUSH_CART_MARCH_CHANGE=
"fodder_cc_push_cart_march_change"CC_PUSH_NEW_CART="fodder_cc_push_new_cart"CC_PUSH_CART_PATH_CHANGE=
"fodder_cc_push_cart_path_change"CC_PUSH_CAR_ACCOUNT="fodder_cc_push_car_account"CC_PUSH_CART_ARRIVE=
"fodder_cc_push_cart_arrive"CC_PUSH_CART_OCCUPYINFO="fodder_cc_push_cart_OccupyInfo"CC_NOTE_MESSAGE_ITEM_LIMIT=
"fodder_cc_note_message_item_limit"CC_NOTE_MESSAGE_ITEM_CAR_SELECT="fodder_cc_note_message_item_car_select"
CC_PUSH_ITEM_APPEAR_EVENT="fodder_cc_push_item_appear_event"CC_PUSH_ITEM_PICK_SUCCESS_EVENT=
"fodder_cc_push_item_pick_success_event"CC_PUSH_ITEM_DROP_SUCCESS_EVENT="fodder_cc_push_item_drop_success_event"
CC_PUSH_ITEM_USE_SUCCESS_EVENT="fodder_cc_push_item_use_success_event"CC_PUSH_ITEM_START_PICK_EVENT=
"fodder_cc_push_start_pick_event"CC_PUSH_ITEM_USE_SHOW_EVENT="fodder_cc_push_item_use_show_event"
CC_NOTE_ONINTERFACE_NORMAL="fodder_cc_note_oninterface_normal"CC_NOTE_MARCH_CART="fodder_cc_note_march_cart"
CC_NOTE_REFRESH_PREVIEW="fodder_cc_note_refresh_preview"CC_NOTE_BRANCH_CHANGE="fodder_cc_note_branch_change"
CC_NOTE_REFRESH_VISION="fodder_cc_note_refresh_vision"CC_NOTE_REFRESH_ENEMY_VISION="fodder_cc_note_refresh_enemy_vision"
CC_NOTE_REFRESH_ALLQUENE="fodder_cc_note_refresh_allquene"end)_R("game/consts/SuperMapScuffleConst",function(...)module(
...,const,_PS)COMPETITION={MATC_CLOSE=-1,WEEK_1=1,WEEK_2=2,WEEK_3=3,WEEK_4=4,MONTHLY=5}COMPETITION_DES={[COMPETITION.WEEK_1]
=lang("translate_3703"),[COMPETITION.WEEK_2]=lang("translate_3704"),[COMPETITION.WEEK_3]=lang("translate_3705"),[
COMPETITION.WEEK_4]=lang("translate_3706"),[COMPETITION.MONTHLY]=lang("translate_3707")}COMPETITION_PHASE={
PREPARATION_PHASE=1,REGISTRATION_PHASE=2,REGISTRATION_DISPLAY_PHASE=3,COMPETITION_PREPARE=4,COMPETITION_BRAWL_PHASE=9,
COMPETITION_DISPLAY_PHASE=7,NONE_PHASE=8}COMPETITION_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]={title=lang(
"ui_3226"),dec=lang("translate_3708")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),dec=lang(
"translate_3709")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3711")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3711")},[
COMPETITION_PHASE.COMPETITION_BRAWL_PHASE]={title=lang("translate_3825"),dec=lang("translate_3714")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]
={title=lang("translate_3716"),dec=lang("translate_3717")},}COMPETITION_QUICK_PHASE_DES={[COMPETITION_PHASE.PREPARATION_PHASE]
={title=lang("ui_3226"),dec=lang("translate_3718")},[COMPETITION_PHASE.REGISTRATION_PHASE]={title=lang("translate_3188"),
dec=lang("translate_2753")},[COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE]={title=lang("translate_3710"),dec=lang(
"translate_3719")},[COMPETITION_PHASE.COMPETITION_PREPARE]={title=lang("translate_3712"),dec=lang("translate_3719")},[
COMPETITION_PHASE.COMPETITION_BRAWL_PHASE]={title=lang("translate_3825"),dec=lang("translate_2757")},[COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE]
={title=lang("translate_3716"),dec=lang("translate_3720")},}CC_ITEM_TYPE={barrier=1,normal_buider=2,base_camp=3}
CC_ITEM_SPE_TYPE={big_item=1}ITEM_ZORDR_LV={mark=1,barrier=10001,builder=10001,builder_effect=10101,route=20001}
MGRAPH_WEIGHT={NO_WAY=0,NORMAL=1}EGuildWarUserState={GWUS_WATCH=0,GWUS_MARCH=1,GWUS_DEAD=2,GWUS_DEF_ATK=3,GWUS_GAME_OVER
=4}MAP_ACT_INFO={NORMAL_TYPE=0,ENEMYATTACK_TYPE=1,REVIVING_TYPE=2,BATTLE_TYPE=3,MARCH_TYPE=4,STATIONED_TYPE=5,
RANDOM_TYPE=6}CC_ERR_CODE={ErrGuildWarSelfInBattle=1,ErrGuildWarTargetInBattle=2,ErrGuildWarInProtectTime=3,
ErrGuildWarCanNotFindPath=4,ErrGuildWarSameGuild=5,ErrGuildWarCanPVP=6,ErrGuildWarBuildHPLimit=7,
ErrGuildWarMarchSpeedUpCD=8,ErrGuildWarMarchMinWalkLimit=9,ErrGuildWarTargetInMarch=10,ErrGuildWarTargetGameOver=11,
ErrGuildWarSelfGameOver=12,ErrGuildWarTargetChgPos=13,ErrGuildWarInTransitionTime=14,ErrGuildWarInCrazyTime=15}
CC_NOTI_PUSH_ALLDATA="cc_noti_push_alldata"CC_NOTI_PHASE_CHANGE="cc_noti_phase_change"CC_NOTI_TOUCH_MAP=
"cc_noti_touch_type"CC_NOTI_WORLD_MAP_ADD_ITEM="cc_noti_world_map_add_item"CC_HIDE_MAP_ITEMS="cc_hide_map_items"
CC_NOTI_GAME_OVER="cc_noti_game_over"CC_PUSH_USER_INFO_CHANGE="cc_push_user_info_change"CC_PUSH_USER_STATE_CHANGE=
"cc_push_user_state_change"CC_PUSH_USER_POS_CHANGE="cc_push_user_pos_change"CC_PUSH_USER_ENERGY_CHANGE=
"cc_push_user_energy_change"CC_PUSH_USER_POWER_CHANGE="cc_push_user_power_change"CC_PUSH_USER_REVIVE_CHANGE=
"cc_push_user_revive_change"CC_PUSH_BUILD_GUILD_CHANGE="cc_push_build_guild_change"CC_PUSH_BUILD_HP_CHANGE=
"cc_push_build_hp_change"CC_PUSH_ENTER_MAP="cc_push_enter_map"CC_PUSH_BUILD_BATTLE_BEGIN="cc_push_build_battle_begin"
CC_PUSH_BUILD_BATTLE_END="cc_push_build_battle_end"CC_PUSH_MARCH_CHANGE="cc_push_march_change"CC_SET_LOCALIZATION=
"cc_set_localization"CC_NOTE_NETWORKCLOSED="cc_note_networkclosed"CC_PUSH_USER_MARCH_SPEED_UP=
"cc_push_user_march_speed_up"CC_PUSH_BATTLE_RESULT="cc_push_battle_result"CC_NOTE_GOTO_BATTLE_LIST=
"cc_note_goto_battle_list"CC_NOTE_MAP_SCALE="cc_note_map_scale"CC_NOTE_MAP_TASK_RP="cc_note_map_task_rp"
CC_NOTE_REFRESH_ONHOOK_REWARD="cc_note_refresh_onhook_reward"CC_NOTE_REFRESH_ONHOOK_RED="cc_note_refresh_onhook_red"
CC_NOTE_STAY_SOCKET="cc_note_stay_socket"CC_NOTE_ENTER_BRAWL="cc_note_enter_brawl"CC_NOTE_ROUND_CHANGE=
"cc_note_round_change"CC_NOTE_OPEN_RANDOM_BUILD="cc_note_open_random_build"CC_NOTE_CLOSE_RANDOM_BUILD=
"cc_note_close_random_build"CC_NOTE_CLOSE_RANDOM_BUILD_USER_RETURN="cc_note_close_random_build_user_return"end)_R(
"game/consts/SwapConst",function(...)module(...,const)OP_TREASURE=1 OP_AWAKEARM=2 OP_HERO=3 OP_GODARM=4 OP_GODANIMAL=5
OP_BROCHURE=6 USE_ADD="add"USE_SELECT="select"BUTTON_SCAN="button_scan"BUTTON_SWAP="button_swap"end)_R(
"game/consts/SwapRedConst",function(...)module(...,const)OP_AWAKEARM=1 OP_HERO=2 OP_GODARM=3 USE_ADD="add"USE_SELECT=
"select"BUTTON_SCAN="button_scan"BUTTON_SWAP="button_swap"end)_R("game/consts/TaskNote",function(...)module(...,const)
TASK_UPDATE_NOTE="task_update_note"ACHIEVEMENT_UPDATE_NOTE="achievement_update_note"MAIN_TASK_UPDATE_NOTE=
"main_task_update_note"RED_POINT_UPDATE_NOTE="task.red_point_update_note"end)_R("game/consts/TopKingConst",function(...)
module(...,const)TASK_TYPE_1=1 TASK_TYPE_2=2 TASK_TYPE_3=3 STATUS_START=1 STATUS_COMPLETE=4 POINT_COST_TYPE=1
GOLD_COST_TYPE=2 JIFEN_ID=1 REPORT_ZHANQU=1 REPORT_ALLFU=2 TOP_ZHANQU=1 TOP_ALLFU=2 end)_R("game/consts/TownConst",
function(...)module(...,const)BUILDING_TYPE_MAINBASE="mainbase"BUILDING_TYPE_SMITHY="smithy"BUILDING_TYPE_REFINING=
"refining"BUILDING_TYPE_DEFENCE="defence"BUILDING_TYPE_TRAINNING_SITE="trainningsite"BUILDING_TYPE_WORKSHOP="workshop"
BUILDING_TYPE_MARKET="market"BUILDING_TYPE_INHABIT="inhabit"BUILDING_TYPE_WALL="wall"BUILDING_TYPE_TREE="tree"
BUILDING_TYPE_GRASS="grass"BUILDING_TYPE_FLOWER="flower"BUILDING_TYPE_PEACH_ORCHARD="peachOrchard"
BUILDING_TYPE_CELEBRITY="celebrity"BUILDING_TYPE_TAVERN="tavern"BUILDING_TYPE_ARENA="arena"BUILDING_TYPE_TRADE="trade"
BUILDING_TYPE_COMMON="commonBuilding"FID_BASE=10000000 BUILDING_FID_MAINBASE=1 BUILDING_FID_SMITHY=2
BUILDING_FID_REFINING=3 BUILDING_FID_DEFENCE=4 BUILDING_FID_TRAINNING_SITE=5 BUILDING_FID_WORKSHOP=6 BUILDING_FID_MARKET
=7 BUILDING_FID_INHABIT=8 BUILDING_FID_WALL=9 BUILDING_FID_TREE=10 BUILDING_FID_GRASS=11 BUILDING_FID_FLOWER=12
BUILDING_FID_PEACH_ORCHARD=13 BUILDING_FID_CELEBRITY=14 BUILDING_FID_TAVERN=15 BUILDING_FID_ARENA=16 BUILDING_FID_TRADE=
17 BUILD_TYPE_FID_MAP={BUILDING_TYPE_MAINBASE,BUILDING_TYPE_SMITHY,BUILDING_TYPE_REFINING,BUILDING_TYPE_DEFENCE,
BUILDING_TYPE_TRAINNING_SITE,BUILDING_TYPE_WORKSHOP,BUILDING_TYPE_MARKET,BUILDING_TYPE_INHABIT,BUILDING_TYPE_WALL,
BUILDING_TYPE_TREE,BUILDING_TYPE_GRASS,BUILDING_TYPE_FLOWER,BUILDING_TYPE_PEACH_ORCHARD,BUILDING_TYPE_CELEBRITY,
BUILDING_TYPE_TAVERN,BUILDING_TYPE_ARENA,BUILDING_TYPE_TRADE}FUNC_LEVY="func_levy"FUNC_AFFAIR="func_affair"
FUNC_PRODUCTION="func_production"FUNC_TRAINING="func_training"FUNC_PLUNDER="func_plunder"FUNC_PLUNDER_REPORT=
"func_plunder_report"HIDE_BUILDING_BUTTONGS="town.hide_building_buttongs"MARKET_GAIN_CHANGE="town.market_gain_change"
MAINBASE_GAIN_CHANGE="town.mainbase_gain_change"WORKSHOP_GAIN_CHANGE="town.workshop_gain_change"HABITANT_LEVEL_CHANGE=
"town.habitant_level_change"MAINBASE_LEVEL_CHANGE="town.mainbase_level_change"BUILDING_LEVEL_CHANGE=
"town.building_level_change"WORKSHOP_PRODUCE_ITEM_CHANGE="town.workshop_produce_item_change"BUILD_BUTTON_UPGRADE=
"town.build_button_upgrade"BUILD_BUTTON_LEVY="town.build_button_levy"BUILD_BUTTON_AFFAIR="town.build_button_affair"
BUILD_BUTTON_TRAINING="town.build_button_training"TOWN_PAGE_INFO=1 TOWN_PAGE_UPGRADE=2 TOWN_PAGE_OTHER_1=3
TOWN_PAGE_OTHER_2=4 TOWN_MAP_LOCK_MOVE="town.town_map_lock_move"TOWN_MAP_UNLOCK_MOVE="town.town_map_unlock_move"
TOWN_MAP_BUILD_BUTTON_SHOW="town.town_map_build_button_show"TOWN_MAP_BUILD_BUTTON_HIDE="town.town_map_build_button_hide"
TOWN_MAP_CANCEL_SELECTED_BUILD="town.town_map_cancel_selected_build"TOWN_MAP_PRE_ADD_BUILDING=
"town.town_map_pre_add_building"TOWN_MAP_CANCEL_ADD_BUILDING="town.town_map_cancel_add_building"TOWN_MAP_ADD_BUILDING=
"town.town_map_add_building"TOWN_MAP_DESTORY_BUILDING="town.town_map_destory_building"TOWN_BUILD_LIST_TYPE_1=1
TOWN_BUILD_LIST_TYPE_2=2 TOWN_BUILD_LIST_TYPE_3=3 TOWN_BUILD_SAVE_BUILD_POS_BACK="town.town_build_save_build_pos_back"
end)_R("game/consts/TrialRoadConst",function(...)module(...,const,_PS)TRIALROAD_NUM=4 TRIALROAD_POSNUM=3 TRIALROAD_GOING
=1 TRIALROAD_REST=2 TRIALROAD_ENEMY_STATE_NORMAL=1 TRIALROAD_ENEMY_STATE_MOVE=2 TRIALROAD_ENEMY_STATE_ADD=3
TRIALROAD_ENEMY_STATE_MOVE_ADD=4 TRIALROAD_ENEMY_STATE_ADDMOVE=5 TRIALROAD_ENEMY_STATE_DEAD=6
TRIALROAD_ENEMY_STATE_MOVEDEAD=7 function getTotalNum()return TRIALROAD_NUM*TRIALROAD_POSNUM end TRIALROAD_TASK_TYPE1=1
TRIALROAD_TASK_TYPE2=2 TRIALROAD_TASK_TYPE3=3 TRIALROAD_TASK_TYPES={TRIALROAD_TASK_TYPE1,TRIALROAD_TASK_TYPE2,
TRIALROAD_TASK_TYPE3}TRIALROAD_REWARD_LOCAL="reward_local"TRIALROAD_REWARD_FIGHT="reward_fight"TRIALROAD_ENTER_TIME=
"trialRoad_enter_time"TRIALROAD_PASS_FIGHT="trialRoad_pass_fight"TRIALROAD_RANK_LOCAL="inner"TRIALROAD_RANK_FIGHT=
"cross"function isMaxDistanceByRoadPos(a,b)return b==TRIALROAD_POSNUM end function getMaxPosByRoad(a)return
TRIALROAD_POSNUM end end)_R("game/consts/UnifyWorldConst",function(...)module(...,const)UNIFY_WORLD_PERIOD_STOPPED=
"unify_world_period_stopped"UNIFY_WORLD_PERIOD_NORMAL="unify_world_period_normal"UNIFY_WORLD_PERIOD_FIGHT=
"unify_world_period_fight"UNIFY_WORLD_PERIOD_CLOSE="unify_world_period_close"UNIFY_WORLD_PERIOD_LIKE=
"unify_world_period_like"UNIFY_WORLD_SCORE_CHANGE="unify_world_score_change"UNIFY_WORLD_GRAIN_CHANGE=
"unify_world_grain_change"UNIFY_WORLD_ORDER_CHANGE="unify_world_order_change"UNIFY_WORLD_POWER_CHANGE=
"unify_world_power_change"UNIFY_WORLD_ATTACK_OTHER="unify_world_attack_other"UNIFY_WORLD_PAGE_CHOOSE=
"unify_world_page_choose"UNIFY_WORLD_SINGLE_ROUND="unify_world_single_round"UNIFY_WORLD_REFRESH_BUY_TIMES=
"unify_world_refresh_buy_times"UNIFY_WORLD_REFRESH_QUICKLY="unify_world_refresh_quickly"UNIFY_WORLD_ITEM_USE={
unify_world_liangcao_use="unify_world_liangcao_use",unify_world_junling_use="unify_world_junling_use",
unify_world_add_bingli="unify_world_add_bingli",}UNIFY_WORLD_CITY_MAPPING={[1]="npc_id",[2]="serverId",[3]="pid",[4]=
"country_id",[5]="fight_force",[6]="occupy_time",[7]="power",[8]="name",[9]="level",[10]="utid",[11]="dress_id",[12]=
"avatar_id",}NOTE_UNIFY_WORLD_MSG_CHANGE="note_unify_world_chat_msg_change"NOTE_CHAT_RECEIVE_MAIN_MSG=
"note_chat_receive_unify_world__msg"NOTE_UNIFY_WORLD_MSG_CHANGE_RP="note_unify_world_chat_msg_change_rp"end)_R(
"game/consts/WorldChampionConst",function()return function(...)local ContestConst=_RC"ContestConst"local _base=
setmetatable(clone(ContestConst,true),nil)local _mt=getmetatable(ContestConst)if _mt then if type(_mt.__index)=="table"
then for k,v in pairs(clone(_mt.__index,true))do _base[k]=v end elseif type(_mt.__newindex)=="function"and debug and
type(debug.getupvalue)=="function"then for i=1,4 do local name,upv=debug.getupvalue(_mt.__newindex,i)if not name then
break end if name=="_t"and type(upv)=="table"then for k,v in pairs(clone(upv,true))do _base[k]=v end break end end end
end module(...,const,_PS)for k,v in pairs(_base)do if k~="_M"and k~="_NAME"and k~="_PACKAGE"and k~="lang"and k~=
"isSupportState"then _M[k]=v end end function isSupportState(state)for k,v in pairs(CONTEST_CAN_ZHUWEI)do if state==v
then return true end end return false end end end,true)_R("game/game_TM/consts_TM/CopyNote",function()return function(
...)local TMContext=require("core.TMContext")local getfenv=getfenv module(...,seeall("lib.Class"),_PS)TMContext.deriveConst(
getfenv(1),"game.consts.CopyNote",{overrides={COPY_TM_COPY_CHAPTER_CHANGE="copy_tm_copy_chapter_change",
COPY_TM_COPY_ONEKEY_PASS="copy_tm_copy_onekey_pass",},})end end,true)_R("game/game_TM/consts_TM/LegionCrossServerConst",
function()return function(...)local TMContext=require("core.TMContext")module(...,const)TMContext.deriveConst(_M,
"game.consts.LegionCrossServerConst",{overrides={LEGION_CROSS_SERVER_BUILD_BOSS_ID=4,LEGION_CROSS_SERVER_BUILD_JITAN_ID=
5,LEGION_CROSS_SERVER_BUILD_RENAME_ID=1001,},})end end,true)_R("game/game_TM/consts_TM/LinkTargetTypeConst",function()
return function(...)local TMContext=require("core.TMContext")local type,ipairs=type,ipairs module(...,const)TMContext.deriveConst(
_M,"game.consts.LinkTargetTypeConst",{deleted={"TARGET_TYPE_ACTIVITY_COUNSELLORXILIAN",
"TARGET_TYPE_ACTIVITY_TIMEMACHINE","TARGET_TYPE_ACTIVITY_TOP_ANIMAL_RECHARGE","TARGET_TYPE_ALL_SERVER_GIFT",
"TARGET_TYPE_BATTLEPASS_OPTIONAL","TARGET_TYPE_HALIDOM_IDLE","TARGET_TYPE_NINE_YEARS","TARGET_TYPE_NINE_YEARS_CAKE",
"TARGET_TYPE_NINE_YEARS_MEMORYBOOK","TARGET_TYPE_SUPERMAP_FODDER_NETER","TARGET_TYPE_TOPANIMAL_RECUIT",
"TARGET_TYPE_TOPANIMAL_RECUIT_GIFT","TARGET_TYPE_TOP_ANIMAL_BAG",},transform=function(a,b)if a=="TARGET_TYPE_IDS"and
type(b)=="table"then for c,d in ipairs({260,271,272,273,274,275,276,277,278,279,280,282,284})do b[d]=nil end b[234]=
"linkTargetType.target_type_activity_qushuiyan"b[245]="linkTargetType.superMapEmper"b[256]="linkTargetType.beastTemple"b[
259]="linkTargetType.tm_kaibaoxiang"b[261]="linkTargetType.tm_shop"b[262]="linkTargetType.tm_tradershop"b[263]=
"linkTargetType.tm_treasure"b[264]="linkTargetType.tm_treasure_shop"b[266]="linkTargetType.tm_legion_boss"b[267]=
"linkTargetType.tm_supermap"b[269]="linkTargetType.tm_ploygift"b[270]="linkTargetType.tm_ad"b[283]=
"linkTargetType.tm_greatSeal"b[1002]="linkTargetType.tm_arena"end return b end,overrides={TARGET_GREAT_SEAL=
"linkTargetType.tm_greatSeal",TARGET_TYPE_ACTIVITY_QUSHUIYAN="linkTargetType.target_type_activity_qushuiyan",
TARGET_TYPE_BEAST_TEMPLE="linkTargetType.beastTemple",TARGET_TYPE_SUPERMAP_EMPER="linkTargetType.superMapEmper",
TARGET_TYPE_TIMEMACHINE_SHOP="linkTargetType.tm_shop",TARGET_TYPE_TM_AD="linkTargetType.tm_ad",TARGET_TYPE_TM_ARENA=
"linkTargetType.tm_arena",TARGET_TYPE_TM_KAIBAOXIANG="linkTargetType.tm_kaibaoxiang",TARGET_TYPE_TM_LEGION_BOSS=
"linkTargetType.tm_legion_boss",TARGET_TYPE_TM_PLOYGIFT="linkTargetType.tm_ploygift",TARGET_TYPE_TM_SUPERMAP=
"linkTargetType.tm_supermap",TARGET_TYPE_TM_TRADERSHOP="linkTargetType.tm_tradershop",TARGET_TYPE_TM_TREASURE=
"linkTargetType.tm_treasure",TARGET_TYPE_TM_TREASURE_SHOP="linkTargetType.tm_treasure_shop",},})end end,true)_R(
"game/game_TM/consts_TM/MenuConst",function(...)module(...,const)NOTE_MAIN_MENU_OPEN="tm_main_menu_open"
MAIN_MENU_JIANGLIZHONGXIN="tm_jianglizhongxin"NOTE_MAIN_ACTIVITY_BUTTON_RESET="tm_main_activity_button_reset"
MAIN_MENU_ZHENRONG="tm_zhenrong"MAIN_MENU_WUJIANG="tm_wujiang"MAIN_MENU_BIG_BAG="tm_bigbeibao"MAIN_MENU_KAIBAOXIANG=
"tm_kaibaoxiang"MAIN_MENU_JUNCANG="tm_juncang"MAIN_MENU_SHANGDIAN="tm_shangdian"MAIN_MENU_XINGSHANG="tm_xingshang"
MAIN_MENU_GENGDUO="tm_gengduo"MAIN_MENU_PLAYERTITLE="tm_chenghao"MAIN_MENU_TIANMING="tm_tianming"MAIN_MENU_COLLECTION=
"tm_collection"NOTE_PLOY_UPGRADE_STATE="tm_jimou"MAIN_MENU_FUBEN="tm_fuben"MAIN_MENU_ZHENGZHAN="tm_zhengzhan"
MAIN_MENU_SHIGUANGDUIJUE="tm_shiguangduijue"MAIN_MENU_BAG="tm_beibao"MAIN_MENU_ZHUANGBEI="tm_zhuangbeibeibao"
MAIN_MENU_BAOWUBEIBAO="tm_baowubeibao"MAIN_MENU_ZHUANSHUBAOWU="tm_zhuanshubaowu"MAIN_MENU_GODARM_BAG="tm_godarm"
NOTE_MAIN_MENU_SHOW_RED_POINT="tm_menu_show_red_point"NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT=
"tm_town_main_menu_show_red_point"CAMPAIGN_ARENA="tm_campaign.arena"CAMPAIGN_BOSS="tm_campaign.boss"CAMPAIGN_MINE=
"tm_campaign.mine"CAMPAIGN_DAY="tm_campaign.day"CAMPAIGN_TOWER="tm_campaign.tower"CAMPAIGN_PANJUN="tm_campaign.panjun"
CAMPAIGN_NEWBOSS="tm_campaign.newBoss"CAMPAIGN_PASS_CITY="tm_campaign.passCity"CAMPAIGN_CROSSBATTLE=
"tm_campaign.crossBattle"CAMPAIGN_GODARMENTER="tm_campaign.godArmEnter"CAMPAIGN_GODANIMAL="tm_campaign.godAnimal"
CAMPAIGN_BROCHURECOPY="tm_campaign.brochureCopy"CAMPAIGN_TWINSBATTLE="tm_campaign.twinsBattle"CAMPAIGN_DEVILCOPY=
"tm_campaign.devilCopy"CAMPAIGN_SOARINGCOPY="tm_campaign.soaringCopy"NOTE_CAMPAIGN_CLEAR_STATE=
"tm_town_campaign_clearState"NOTE_MAIN_MENU_BUTTON_RESET="tm_main_menu_button_reset"MAIN_MENU_TIME_MACHINE=
"tm_activity_time_machine"CAMPAIGN_TM_ARENA="tm_campaign.tm_arena"MAIN_MENU_TM_WORLD_CHAMPION="tm_shiguangduijue"
MAIN_MENU_TM_DAILY_COPY="tm_dailycopy"MAIN_MENU_LEGION_CROSS_SERVER="tm_kuafujuntuan"MAIN_MENU_TM_TREASURE="tm_baozang"
MAIN_MENU_GREAT_SEAL="tm_shuaiyin"end)_R("game/game_TM/consts_TM/NetConst",function()return function(...)local TMContext
=require("core.TMContext")local type,string=type,string module(...,const)TMContext.deriveConst(_M,"game.consts.NetConst",{
deleted={"CS_ACTIVITYCOUNSELLORXILIAN_ACT_FREEFIFT","CS_ACTIVITYCOUNSELLORXILIAN_ACT_GETINFO",
"CS_ACTIVITYCOUNSELLORXILIAN_ACT_GET_RANKLIST","CS_ACTIVITYCOUNSELLORXILIAN_ACT_RECVFUNREWARD",
"CS_ACTIVITYCOUNSELLORXILIAN_ACT_REC_CHARGEREWARD","CS_ACTIVITYCOUNSELLORXILIAN_ACT_REC_SCOREBOX",
"CS_ACTIVITYCOUNSELLORXILIAN_ACT_REC_TASKREWARD","CS_ACTIVITYCOUNSELLORXILIAN_ACT_TASHANDACH",
"CS_ACTIVITYCOUNSELLORXILIAN_ACT_USEVOUCHER","CS_ACTIVITY_9YEARS_BUYFREEGIFT","CS_ACTIVITY_9YEARS_CAKEEXCHANGE",
"CS_ACTIVITY_9YEARS_EXCHANGESHOP","CS_ACTIVITY_9YEARS_GETCAKEBAGSTATUS","CS_ACTIVITY_9YEARS_GETCAKESCOREINFO",
"CS_ACTIVITY_9YEARS_GETINFO","CS_ACTIVITY_9YEARS_GETRANKLIST","CS_ACTIVITY_9YEARS_LUCKYLOTTERY",
"CS_ACTIVITY_9YEARS_MAKECAKE","CS_ACTIVITY_9YEARS_OPENCAKEBAG","CS_ACTIVITY_9YEARS_RECVEDICTREWARD",
"CS_ACTIVITY_9YEARS_RECVLOGINREWARD","CS_ACTIVITY_9YEARS_RECVLUCKYSCOREREWARD","CS_ACTIVITY_9YEARS_RECVTARGETREWARD",
"CS_ACTIVITY_9YEARS_RECVTOTALRECHARGEREWARD","CS_ACTIVITY_9YEARS_RECVUNLIMITBOXREWARD","CS_ACTIVITY_9YEARS_RRECVBOOK",
"CS_ACTIVITY_9YEARS_RRECVCARD","CS_ACTIVITY_9YEARS_RRECVTASKREWARD","CS_ACTIVITY_9YEARS_USEVOUCHER",
"CS_ACTIVITY_ALLSERVERGIFT_ALLBUYLIMITREWARD","CS_ACTIVITY_ALLSERVERGIFT_ALLBUYREWARD",
"CS_ACTIVITY_ALLSERVERGIFT_ALLTASKREWARD","CS_ACTIVITY_ALLSERVERGIFT_FREEREWARD","CS_ACTIVITY_ALLSERVERGIFT_GETINFO",
"CS_ACTIVITY_ALLSERVERGIFT_TASKREWARD","CS_ACTIVITY_ALLSERVERGIFT_USERVOUCHER","CS_ACTIVITY_BATTLE_PASS_GETINFO",
"CS_ACTIVITY_BATTLE_PASS_RECVREWARD","CS_ACTIVITY_BATTLE_PASS_USEVOUCHER","CS_ACTIVITY_RECHARGEREWARD_GETINFO_2",
"CS_ACTIVITY_RECHARGEREWARD_RECIEVEREWARD_2","CS_ACTIVITY_RECHARGE_GETINFO_2","CS_ACTIVITY_RECHARGE_GET_REWARD_2",
"CS_ACTIVITY_SHAREINVITE_GETINFO","CS_ACTIVITY_SHAREINVITE_INVITE_RECEIVE","CS_ACTIVITY_SHAREINVITE_SHARE_RECEIVE",
"CS_ACTIVITY_TOPANIMAL_RAFFLE_GETINFO","CS_ACTIVITY_TOPANIMAL_RAFFLE_OPENBOX","CS_ACTIVITY_TOPANIMAL_RAFFLE_RAFFLE",
"CS_ACTIVITY_TOPANIMAL_RAFFLE_TASK","CS_ACTIVITY_TOPANIMAL_RAFFLE_VOUCHER","CS_ACTIVITY_TOP_ANIMAL_RECHARGE_GETINFO",
"CS_ACTIVITY_TOP_ANIMAL_RECHARGE_USEVOUCHER","CS_BAG_COMPOSE_TOP_ANIMAL","CS_CC_CHALLENGE_FODDER",
"CS_CC_GETHOSTINFO_FODDER","CS_CC_GET_BATTLE_LOG_FODDER","CS_CC_GET_BATTLE_LOG_FODDER_OTHER",
"CS_CC_GET_MARCH_TIME_FODDER","CS_CC_LOGININ_FODDER","CS_CC_MARCH_CANCEL_FODDER","CS_CC_MARCH_FODDER",
"CS_CC_MARCH_SPEEDUP_FODDER","CS_CC_REBORN_FODDER","CS_CC_RECEIVE_PORCEED_FODDER","CS_CC_USER_ENTER_FODDER",
"CS_CC_USER_LEAVE_FODDER","CS_CC_USER_REGISTER_FODDER","CS_CHANGE_BRANCH_FODDER","CS_CHAT_FODDER_BATTLE_GET",
"CS_CHAT_FODDER_BATTLE_SEND","CS_CHAT_TIMEMACHINE_GET","CS_CHAT_TIMEMACHINE_SEND","CS_COUNSELLOR_DIRECT_WASH",
"CS_COUNSELLOR_RECEIVERETURN","CS_CROSSGUILDWAR_GETTASKINFO_FODDER","CS_CROSSGUILDWAR_GET_BASEINFO_FODDER",
"CS_CROSSGUILDWAR_GRTPROMOTED_FODDER","CS_CROSSGUILDWAR_GUILDRANK_FODDER","CS_CROSSGUILDWAR_JOINMEMBERLIST_FODDER",
"CS_CROSSGUILDWAR_RECVTASKREWARD_ALL_FODDER","CS_CROSSGUILDWAR_RECVTASKREWARD_FODDER","CS_CROSSGUILDWAR_REGISTER_FODDER",
"CS_DECOMPOSE_REBORNTOPANIMAL","CS_DECOMPOSE_REFINERYTOPANIMAL","CS_FODDERBATTLE_GETINFO","CS_FODDERBATTLE_GET_SCHEDULE",
"CS_FODDERBATTLE_GET_SCHEDULE_GUILDINFO","CS_FORGE_CHOOSEIRONROUTEAWAKE","CS_FORGE_CHOOSEIRONROUTEPET",
"CS_FORGE_CHOOSEROUTEARM","CS_FORGE_CHOOSEROUTEAWAKE","CS_FORGE_CHOOSEROUTEPET","CS_FORGE_CHOOSEROUTEROCHURE",
"CS_FORGE_CHOOSEROUTETREASURE","CS_FORGE_EQUIPATTRTOCOUNSELLOR","CS_FORGE_GIFTARM","CS_FORGE_GIFTAWAKE",
"CS_FORGE_GIFTPETE","CS_FORGE_GIFTROCHURE","CS_FORGE_GIFTTREASURE","CS_FORGE_IRONGIFTAWAKE","CS_FORGE_IRONGIFTPETE",
"CS_FORGE_RESETGIFTARM","CS_FORGE_RESETGIFTAWAKE","CS_FORGE_RESETGIFTPET","CS_FORGE_RESETGIFTROCHURE",
"CS_FORGE_RESETGIFTTREASURE","CS_FORGE_RESETIRONGIFTAWAKE","CS_FORGE_RESETIRONGIFTPET","CS_FORGE_TOGILDGOLDARM",
"CS_FORGE_TOGILDGOLDAWAKE","CS_FORGE_TOGILDGOLDBROCHURE","CS_FORGE_TOGILDGOLDPET","CS_FORGE_TOGILDGOLDTREASURE",
"CS_FORGE_TOIRONGOLDAWAKE","CS_FORGE_TOIRONGOLDPET","CS_FORGE_UNLOCKCOUNSELLORWASHPOS","CS_FORGE_WASHCOUNSELLOR",
"CS_FORMATION_TOP_ANIMAL_ADD","CS_FORMATION_TOP_ANIMAL_REMOVE","CS_GET_BATTLE_INFO","CS_HALIDOMCOLLECTION_EQUIPHALIDOM",
"CS_HALIDOMCOLLECTION_GETINFO","CS_HALIDOMCOLLECTION_QUICKRECVREWARD","CS_HALIDOMCOLLECTION_RECVCARDDAILYREWARD",
"CS_HALIDOMCOLLECTION_RECVREWARD","CS_HALIDOMCOLLECTION_UNLOADHALIDOM","CS_HALIDOMCOLLECTION_USEVOUCHER",
"CS_HEROSKIN_GETALLHEROSKIN","CS_HEROSKIN_REBORN","CS_HEROSKIN_REBORN_SHOW","CS_HEROSKIN_REMOVE_ALL",
"CS_HEROSKIN_SETHEROSKIN","CS_HEROSKIN_UPGRADE","CS_HEROSKIN_UPSTAR","CS_ITEM_PICK_FODDER","CS_ITEM_USE_FODDER",
"CS_LEGION_CROSS_SERVER_COPY_ALL_FIGHT","CS_LEGION_CROSS_SERVER_COPY_AUTO_RESET",
"CS_LEGION_CROSS_SERVER_COPY_BUY_ATK_NUM","CS_LEGION_CROSS_SERVER_COPY_CHOICE_COPY","CS_LEGION_CROSS_SERVER_COPY_FIGHT",
"CS_LEGION_CROSS_SERVER_COPY_GET_ATK_RANK","CS_LEGION_CROSS_SERVER_COPY_GET_BASE_REWARD",
"CS_LEGION_CROSS_SERVER_COPY_GET_BOX_REWARD","CS_LEGION_CROSS_SERVER_COPY_GET_LST_BOX_REWARD",
"CS_LEGION_CROSS_SERVER_COPY_INFO","CS_LEGION_CROSS_SERVER_COPY_PASS","CS_LEGION_CROSS_SERVER_COPY_PUSH_ALL_FIGHT",
"CS_LEGION_CROSS_SERVER_COPY_PUSH_HP","CS_LEGION_CROSS_SERVER_COPY_PUSH_LST_BOX",
"CS_LEGION_CROSS_SERVER_COPY_PUSH_OPEN_BOX","CS_LEGION_CROSS_SERVER_COPY_PUSH_RESET","CS_LEGION_CROSS_SERVER_COPY_RESET",
"CS_LEGION_CROSS_SERVER_COPY_STRONGINFO","CS_TM_GETINFO","CS_TOP_ANIMAL_REINFORCE","CS_TOP_ANIMAL_STAR",
"CS_GET_USER_BEFRO_LOGIN","CS_USER_LOGIN","CS_USER_USERLOGIN","RE_TM_CHAT_MSG_PUSH","SC_ACT8YEARS_TICKET_REFRESH",
"SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY","SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY",
"SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA","SC_ACTIVITY_9YEARS_PUSHNORMALPAY","SC_ACTIVITY_9YEARS_UPDATERESOURCE",
"SC_ACTIVITY_9YEARS_UPDATETASK","SC_ACTIVITY_ALLSERVERGIFT_BUYGIFT","SC_ACTIVITY_BATTLE_PASS_PUSHNORMALPAY",
"SC_ACTIVITY_TOPANIMAL_RAFFLE_PAY_PUSH","SC_ACTIVITY_TOP_ANIMAL_RECHARGE_UPDATE","SC_CC_BATTLE_RESULT_FODDER",
"SC_CC_BUILD_LIST_CHANGE_FODDER","SC_CC_CAR_ARRIVE_FODDER","SC_CC_CAR_BATTLE_BRANCH_CHANGE_FODDER",
"SC_CC_CAR_BATTLE_PATH_CHANGE_FODDER","SC_CC_CAR_BATTLE_RESULT_FODDER","SC_CC_CAR_BATTLE_SET_FODDER",
"SC_CC_CAR_MARCH_RATE_FODDER","SC_CC_CAR_NEW_OPEN_FODDER","SC_CC_CAR_OCCUPY_INFO","SC_CC_CAR_POS_CHANGE_FODDER",
"SC_CC_DOBATTLE_BEGIN_FODDER","SC_CC_DOBATTLE_END_FODDER","SC_CC_ITEM_DROP_FODDER","SC_CC_ITEM_GET_FODDER",
"SC_CC_ITEM_NEW_FODDER","SC_CC_ITEM_PICK_FODDER","SC_CC_ITEM_USE_FODDER","SC_CC_USER_ALLDATA_FODDER",
"SC_CC_USER_CHANGE_POS_FODDER","SC_CC_USER_ENERGY_CHANGE_FODDER","SC_CC_USER_ENTER_MAP_FODDER",
"SC_CC_USER_MARCH_CANCEL_FODDER","SC_CC_USER_MARCH_FODDER","SC_CC_USER_MARCH_RATE_CHANGE_FODDER",
"SC_CC_USER_POINTS_CHANGE_FODDER","SC_CC_USER_POWER_CHANGE_FODDER","SC_CC_USER_REVIVE_FODDER",
"SC_CC_USER_STATE_CHANGE_FODDER","SC_CROSSGUILDWAR_TASKCHANGE_FODDER","SC_HALIDOMCOLLECTION_AUTORECVREWARD",
"SC_HALIDOMCOLLECTION_PUSH_PAY","SC_HEROSKIN_PUSH_ADD","SC_VOUCHER_RECHARGE",},transform=function(_,v)if type(v)~=
"string"then return v end if string.sub(v,1,5)=="copy."then return"timeMachineCopy."..string.sub(v,6)elseif string.sub(v,
1,11)=="copy_daily."then return"tmCopyDaily."..string.sub(v,12)elseif string.sub(v,1,3)=="sc."then return"sc.tm"..string.upper(
string.sub(v,4,4))..string.sub(v,5)end return"tm"..string.upper(string.sub(v,1,1))..string.sub(v,2)end,overrides={
CE_DESTINY_ADD_NODE="newDestiny.addNode",CE_DESTINY_GET_INFO="newDestiny.getDestinyInfo",CS_ACTIVITY_JIGSAW_GETINFO=
"activityJigsaw.getInfo",CS_ACTIVITY_JIGSAW_GIVELOVE="activityJigsaw.giveLove",CS_ACTIVITY_JIGSAW_OPENlETTER=
"activityJigsaw.openLetter",CS_ACTIVITY_JIGSAW_RECIVEREWARD="activityJigsaw.recieveReward",
CS_ALLPLATFORM_COLLECTION_GET_OTHER_INFO="tmTop.getOtherCollectionInfo",CS_ASTROLABE_ADD_NODE_QUICK=
"tmDestiny.oneKeyAddNode",CS_BABELTOWER_SHOP_BUYGOODS="babeltowerShop.buyGoods",CS_BABELTOWER_SHOP_GETINFO=
"babeltowerShop.getShopInfo",CS_BATTLE_GETRECORD="battle.getRecord",CS_BATTLE_GET_ARENACS_RECORD=
"battle.getWorldArenaRecord",CS_BEASTTEMPLE_ACTIVE="tmBeastTemple.active",CS_BEASTTEMPLE_GETINFO="tmBeastTemple.getInfo",
CS_BEASTTEMPLE_GIFT_LEVELUP="tmBeastTemple.giftLevelUp",CS_BEASTTEMPLE_LEVELUP="tmBeastTemple.levelUp",
CS_BEASTTEMPLE_STARUP="tmBeastTemple.starUp",CS_CC_CHALLENGE_EMPER="tmCrossCrazyWar.challenge",
CS_CC_GET_BATTLE_LOG_EMPER="tmCrossCrazyWar.GetGuildBattleLog",CS_CC_GET_MARCH_TIME_EMPER="tmCrossCrazyWar.preMarch",
CS_CC_GET_ONHOOK_INFO_EMPER="tmCrossCrazyWar.getProceedInfo",CS_CC_MARCH_EMPER="tmCrossCrazyWar.march",
CS_CC_MARCH_SPEEDUP_EMPER="tmCrossCrazyWar.marchSpeedUp",CS_CC_REBORN_EMPER="tmCrossCrazyWar.reborn",
CS_CC_RECEIVE_PORCEED_EMPER="tmCrossCrazyWar.receivePorceed",CS_CC_REVIVE_EMPER="tmCrossCrazyWar.revive",
CS_CC_USER_ENTER_EMPER="tmCrossCrazyWar.userEnter",CS_CC_USER_LEAVE_EMPER="tmCrossCrazyWar.userLeave",
CS_CC_USER_REGISTER_EMPER="tmCrossCrazyWar.justPlay",CS_CELEBRITY_PASSTIMES="tmCopy.getFamousPassTimes",
CS_CHESS_POINT_RANKLIST="chess.getRankList",CS_CHESS_SELL_HERO="chess.sell",CS_CLASSICSWAR_STOP="classicWar.stop",
CS_COMPOSE_TREASURE="tmExchange.composeTreasure",CS_CONTERT_GETRECORDBYID="contest.getBattleRecordByRecordId",
CS_COPY_ONEKEYPASS="timeMachineCopy.oneKeySweepCopy",CS_CROSSGUILDWAR_COPY_GET_BASEINFO="crossGuildCopy.getBaseInfo",
CS_CROSSGUILDWAR_DEV_GET_BASEINFO="crossGuildWarDev.getBaseInfo",CS_CROSSGUILDWAR_EMPER_GETTASKINFO=
"tmCrossCrazyWar.getTaskInfo",CS_CROSSGUILDWAR_EMPER_GET_BASEINFO="crossCrazyWar.getBaseInfo",
CS_CROSSGUILDWAR_EMPER_GRTPROMOTED="tmCrossCrazyWar.getPromoted",CS_CROSSGUILDWAR_EMPER_GUILDRANK=
"tmCrossCrazyWar.getGuildRankList",CS_CROSSGUILDWAR_EMPER_JOINMEMBERLIST="tmCrossCrazyWar.getJointMemberList",
CS_CROSSGUILDWAR_EMPER_RECVBOXREWARD="tmCrossCrazyWar.recvBoxReward",CS_CROSSGUILDWAR_EMPER_RECVTASKREWARD=
"tmCrossCrazyWar.recvTaskReward",CS_CROSSGUILDWAR_EMPER_REGISTER="tmCrossCrazyWar.register",
CS_CROSSGUILDWAR_SCUFFLE_GET_BASEINFO="crossCrazyWar.getBaseInfo",CS_DAILY_COPY_BUY_NUM="timeMachineCopy_daily.addNum",
CS_DOTA_ONEKEY_PASS="tmDota.oneKeySweepNormalTower",CS_EVOLVE_DOEVOLVE_QUICK="tmEvolve.oneKeyEvolve",
CS_FIRST_RIDE_RECEIVE_RANDOM_REWARD="tmFirstRide.receiveRandomReward",CS_FORGE_UPGRADE_AWAKE10=
"tmForge.oneKeyUpgradeAwake",CS_FORGE_UPGRADE_TREASURE5="tmForge.oneKeyUpgradeTreasure",CS_GET_BATTLEINFO=
"battle.testGetBattleInfo",CS_GET_USER="user.getUser",CS_HEROES_TREASURE_RECEIVERECHARGE=
"activityHeroesTreasure.receiveRechargeRewards",CS_HEROES_TREASURE_RECEIVETASK=
"activityHeroesTreasure.receiveTaskRewards",CS_LEGIONCROSS_SERVER_RENAME_GETINFO="tmCrossGuildNameActivity.getInfo",
CS_LEGIONCROSS_SERVER_RENAME_RECV_REWARD="tmCrossGuildNameActivity.recReward",CS_LEGION_CROSS_SERVER_REFUSH_GUILD=
"re.tmCrossGuild.refresh_member",CS_LEGION_CROSS_SERVER_REFUSH_GUILD_BUILD="re.tmRefresh_guild",
CS_LEGION_CROSS_SERVER_REFUSH_GUILD_IMPEACH="re.tmCrossGuild.impeach",CS_LEGION_CROSS_SERVER_REFUSH_PROGRESS=
"re.tmCrossGuild.contribute",CS_MULTIPLEFUNDS_GETINFO="tmMultipleFunds.getInfo",CS_MULTIPLEFUNDS_HAVEREWARD=
"tmMultipleFunds.getRedDoc",CS_MULTIPLEFUNDS_RECEIVE="tmMultipleFunds.receiveReward",CS_MULTIPLEFUNDS_RECEIVEALL=
"tmMultipleFunds.receiveAllReward",CS_MULTIPLEFUNDS_USEVOUCHER="tmMultipleFunds.useVoucher",CS_OPENSWITCH_GETSWITCH=
"tmSwitchFunc.getSwitch",CS_QUSHUIYAN_EXCHAGEMORAL="tmActivityQushuiyan.exchangeMoral",CS_QUSHUIYAN_GETINFO=
"tmActivityQushuiyan.getInfo",CS_QUSHUIYAN_MORALIST="tmActivityQushuiyan.getMoralList",CS_QUSHUIYAN_MULTIRAFFLE=
"tmActivityQushuiyan.multiRaffle",CS_QUSHUIYAN_RANKLIST="tmActivityQushuiyan.getRankList",CS_QUSHUIYAN_RECHARGELIST=
"tmActivityQushuiyan.getRechargeList",CS_QUSHUIYAN_RECHARGEREWARD="tmActivityQushuiyan.receiveRechargeReward",
CS_QUSHUIYAN_SINGLERAFFLE="tmActivityQushuiyan.singleRaffle",CS_QUSHUIYAN_TASKINFO="tmActivityQushuiyan.getTaskInfo",
CS_QUSHUIYAN_TASKRECEIVE="tmActivityQushuiyan.receiveTask",CS_QUSHUIYAN_TASKRECEIVEALL=
"tmActivityQushuiyan.receiveAllTask",CS_RANKLIST_FULL_FORMATION="tmTop.getFormation",CS_TIME_MACHINE_PLOY_GIFT_GETINFO=
"tmPloyGift.getInfo",CS_TIME_MACHINE_TOWER_GETHISTORYRANK="timeMachineDotaTop.getRankHistory",
CS_TIME_MACHINE_TOWER_GETLAYERRANK="timeMachineDotaTop.getLayerRank",CS_TIME_MACHINE_TOWER_GETTDREWARD=
"timeMachineDotaTop.recTodayReward",CS_TIME_MACHINE_TOWER_RECRANKREWARD="timeMachineDotaTop.recRankReward",
CS_TIME_MACHINE_TRADER_BUYFREEGIFT="timeMachineTrader.buyFreeGift",CS_TIME_MACHINE_TRADER_GETINFO=
"timeMachineTrader.getInfo",CS_TIME_MACHINE_TRADER_RECVFUNDREWARD="timeMachineTrader.recvFundReward",CS_USER_LEAVE="tmUser.leave",
CS_TIME_MACHINE_TREASUREBOX_BOXLEVELUP="timeMachineTreasureBox.boxLevelUp",CS_TIME_MACHINE_TREASUREBOX_GETINFO=
"timeMachineTreasureBox.getInfo",CS_TIME_MACHINE_TREASUREBOX_OPENBOX="timeMachineTreasureBox.openBox",
CS_TM_ARENA_ATTACKMATCHPLAYER="timeMachineArena.attackMatchPlayer",CS_TM_ARENA_CHALLENGEREWARD=
"timeMachineArena.recChallengeReward",CS_TM_ARENA_CHALLENGEWINNER="timeMachineArena.challengeWinner",CS_TM_ARENA_ENTER=
"timeMachineArena.enter",CS_TM_ARENA_GETDEFENDRANK="timeMachineArena.getDefendRank",CS_TM_ARENA_GETFORMATION=
"timeMachineArena.getFormation",CS_TM_ARENA_GETINFO="timeMachineArena.getInfo",CS_TM_ARENA_GETMATCHPLAYER=
"timeMachineArena.refreshMatchPlayer",CS_TM_ARENA_LEAVE="timeMachineArena.leave",CS_TM_ARENA_MATCH=
"timeMachineArena.match",CS_TM_ARENA_RECRANKREWARD="timeMachineArena.recRankReward",CS_TM_ARENA_RECTODAYREWARD=
"timeMachineArena.recTodayReward",CS_TM_ARENA_RESULTRANK="timeMachineArena.getRankHistory",CS_TM_DOTA_GETFORMATION=
"timeMachineDotaTop.getFormation",CS_TM_DOTA_GETRANKINFO="timeMachineDotaTop.getInfo",CS_TM_WORLD_CHAMPION_CHALLENGE=
"tmWorldChampion.challenge",CS_TM_WORLD_CHAMPION_DOPRAISE="tmWorldChampion.doPraise",
CS_TM_WORLD_CHAMPION_GETAUDITIONRECORD="tmWorldChampion.getAuditionRecord",CS_TM_WORLD_CHAMPION_GETBATTLEDATAOFUSER=
"tmWorldChampion.getBattleDataOfUser",CS_TM_WORLD_CHAMPION_GETBATTLERECORDBYRECORDID=
"tmWorldChampion.getBattleRecordByRecordId",CS_TM_WORLD_CHAMPION_GETFORCERANK="tmWorldChampion.getFightForceRank",
CS_TM_WORLD_CHAMPION_GETINFO="tmWorldChampion.getInfo",CS_TM_WORLD_CHAMPION_GETPAGEINFO="tmWorldChampion.getPageInfo",
CS_TM_WORLD_CHAMPION_GETPROMOTIONINFO="tmWorldChampion.getPromotionInfo",CS_TM_WORLD_CHAMPION_GETPROMOTIONREPORT=
"tmWorldChampion.getPromotionReport",CS_TM_WORLD_CHAMPION_GETTEMPLEINFO="tmWorldChampion.getTempleInfo",
CS_TM_WORLD_CHAMPION_SUPPORT="tmWorldChampion.support",CS_TM_WORLD_CHAMPION_UPDATEFIGHTINFO=
"tmWorldChampion.updateFightInfo",CS_TM_WORLD_CHAMPION_USERATTACK="tmWorldChampion.userAttack",CS_TREASURE_GETINFO=
"tmProgress.getInfo",CS_TREASURE_RECREWARD="tmProgress.receiveReward",CS_TRIALROAD_OPENFORMATION=
"trialRoad.getRankEnemyInfo",CS_USER_ENTER="tmUser.enter",CS_USER_GET_VA_CONFIG="user.getVaConfig",CS_USER_SET_VA_CONFIG
="user.setVaConfig",RE_CHAT_MSG_PUSH="re.chat.getMsg",SC_ACTIVITY_JIGSAW_RECIVELOVE="re.activityJigsaw.reciveLove",
SC_CC_BATTLE_RESULT_EMPER="tmCrazyWar.PushCrazyWarBattleResult",SC_CC_BOX_ADD_EMPER="tmCrazyWar.PushBoxAdd",
SC_CC_BOX_REMOVE_EMPER="tmCrazyWar.PushBoxRemove",SC_CC_BUILD_LIST_CHANGE_EMPER="tmCrazyWar.PushBuildListChange",
SC_CC_DOBATTLE_BEGIN_EMPER="tmCrazyWar.PushDoBattleBegin",SC_CC_DOBATTLE_END_EMPER="tmCrazyWar.PushDoBattleEnd",
SC_CC_NPC_LIST_CHANGE_EMPER="tmCrazyWar.PushNpcInfoChange",SC_CC_USER_ALLDATA_EMPER="tmCrazyWar.PushUserMapAllData",
SC_CC_USER_CHANGE_POS_EMPER="tmCrazyWar.PushUserChangePos",SC_CC_USER_ENERGY_CHANGE_EMPER=
"tmCrazyWar.PushUserEnergyChange",SC_CC_USER_ENTER_MAP_EMPER="tmCrazyWar.PushUserEnterMap",
SC_CC_USER_GEMNUM_CHANGE_EMPER="tmCrazyWar.PushUserBaoZhuChange",SC_CC_USER_MARCH_EMPER="tmCrazyWar.PushUserMarch",
SC_CC_USER_POINTS_CHANGE_EMPER="tmCrazyWar.PushUserPointsChange",SC_CC_USER_POWER_CHANGE_EMPER=
"tmCrazyWar.PushUserPowerChange",SC_CC_USER_REVIVE_EMPER="tmCrazyWar.PushUserRevive",SC_CC_USER_STATE_CHANGE_EMPER=
"tmCrazyWar.PushUserStateChange",SC_CLASSICSWAR_OVERTIMEDISMISS="push.classicwar.overtimeDismiss",
SC_CROSSGUILDWAR_BUYUGUILDGIFT="re.tmCrossGuildWar.buyGuildGift",SC_CROSSGUILDWAR_BUYUPDATA=
"re.tmCrossGuildWar.buyUpdate",SC_CROSSGUILDWAR_DEV_BUYUPDATA="re.tmCrossGuildWarDev.buyUpdate",
SC_CROSSGUILDWAR_DEV_TASKNOTIFY="re.tmCrossGuildWarDev.taskNotify",SC_CROSSGUILDWAR_EMPER_TASKNOTIFY=
"tmRe.crossCrazyWar.taskNotify",SC_CROSSGUILDWAR_TASKNOTIFY="re.tmCrossGuildWar.taskNotify",SC_HERO_NEW="re.tmHero.new",
SC_HERO_TITLE_ACHIEVEMENT_CHG="re.tmHeroTitle.getNewHeroTitle",SC_LEGIONCROSS_SERVER_RENAME_USEVOUCHER=
"re.tmCrossGuildNameActivity.numChange",SC_LEGION_CROSS_SERVER_APPLY="re.tmCrossGuild.apply",SC_LEGION_CROSS_SERVER_SIGN
="re.tmCrossGuild.sign",SC_MULTIPLEFUNDS_BUY="tmMultipleFunds.buy",SC_PLOY_UNLOCK="re.tmPloy.pushUnlockSlot",
SC_QUSHUIYAN_TASK_PUSH="tmActivityQushuiyan.updateTask",SC_RECRUITMENT_ADDNUM="tmSc.recruitment.addnum",SC_REWARD_NEW=
"re.tmReward.new",SC_SAVE_GOLD_ON_TASK_COMPLETE="re.tmActivitySaveGoldExchange.completeTask",SC_TIME_MACHINE_PLOY_GIFT=
"re.TMPloyGift.pushNormalPay",SC_TIME_MACHINE_PUSH_NORMAL_PAY="timeMachine.pushNormalPay",SC_TM_ARENA_REFRESHWINNER=
"re.timeMachineArena.newWinner",SC_TREASURE_DATACHANGE="re.tmProgress.dataChange",SC_USER_UPDATEUSER="tmUser.updateUser",SV_CLASSICSWAR_ADJUST=
"push.classicwar.adjust",},})end end,true)_R("game/game_TM/consts_TM/NoteConst",function()return function(...)local
TMContext=require("core.TMContext")local type=type module(...,const)TMContext.deriveConst(_M,"game.consts.NoteConst",{
deleted={"CHAT_TIMEMACHINE_GUILD_CROSS_SERVER_MSG","CHAT_TIMEMACHINE_GUILD_CROSS_SERVER_SEND",
"FORMATION_TOPANIMAL_CHG_OK","FRIEND_FACEBOOK_INVITE","HALIDOM_AUTOWASH_STOP","HALIDOM_WASH_UPDATE",
"HALIDOM_WEEKLY_REFRESH","NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE",
"NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RANK","NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE",
"NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL","NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_WASH",
"NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_STATE_SHOW","NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_SWITCH_RECHARGEPRICE",
"NOTE_ALL_SERVER_GIFT_RECHARGE_REFRESH","NOTE_ALL_SERVER_GIFT_REFRESH","NOTE_BACK_KEY_CLICK",
"NOTE_BATTLE_PASS_CHOOSE_REFRESH","NOTE_COUNSELLOR_WASH_EQUIP","NOTE_COUNSELLOR_WASH_UNLOCK","NOTE_FIGHT_PASS_SUCCESS",
"NOTE_HALIDOMIDLE_REFRESH_ITEM","NOTE_HALIDOMIDLE_REFRESH_RED_POINT","NOTE_HALIDOMIDLE_REFRESH_TABICON",
"NOTE_HEROSKIN_BAG_SELECT","NOTE_HEROSKIN_STAR_UP_SECCESS","NOTE_NINE_YERAS_CARD_CLOSE","NOTE_NINE_YERAS_GIFT_REFRESH",
"NOTE_NINE_YERAS_ITEM_REFRESH","NOTE_NINE_YERAS_PAGE_CHANGE","NOTE_NINE_YERAS_RED_POINT_REFRESH",
"NOTE_NINE_YERAS_ZERO_REFRESH","NOTE_TOPANIMAL_CHOOSE","NOTE_TOPANIMAL_RAFFLE_BOX_REFRESH",
"NOTE_TOPANIMAL_RAFFLE_CHANGE_REWARD","NOTE_TOPANIMAL_RAFFLE_CHANGE_TYPE","NOTE_TOPANIMAL_RAFFLE_REFRESH",
"NOTE_TOPANIMAL_RAFFLE_REWARD_REC","NOTE_TOPANIMAL_RAFFLE_SUCCESS","NOTE_TOPANIMAL_RAFFLE_TASK_DAILY",
"NOTE_TOPANIMAL_RAFFLE_TASK_RECHARGE","NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT","NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH",
"NOTE_TOUCH_FODDER_MAP","TOPANIMAL_BACK_UPDATE","TOPANIMAL_REINFORCE_OK","TOPANIMAL_STARUP_OK",},transform=function(a,b)
if type(b)=="string"then return"tm_"..b end return b end,overrides={DAILY_COPY_LEVEL_PANEL="tm_dailycopy_level_panel",
DOTA_STATE_REFRESH="tm_dota_state_refresh",NOTE_BEAST_TEMPLE_ACTIVE="tm_note_beast_temple_active",
NOTE_BEAST_TEMPLE_GIRT_UPGRADE_REFRESH="tm_note_beast_temple_gift_upgrade_refresh",NOTE_BEAST_TEMPLE_REFRESH_ALL_PANEL=
"tm_note_beast_temple_refresh_all_panel",NOTE_BEAST_TEMPLE_SELECT_REFRESH="tm_note_beast_temple_select_refresh",
NOTE_BEAST_TEMPLE_STAR_REFRESH="tm_note_beast_temple_star_refresh",NOTE_BEAST_TEMPLE_UPGRADE_REFRESH=
"tm_note_beast_temple_upgrade_refresh",NOTE_CLEANBATTLE_BOSS_REFRESH_ALL="tm_note_clanBattle_boss_refresh_all",
NOTE_CONTEST_CHANGE_POS_SC="note_contest_change_pos_sc",NOTE_DOTA_TIME_UPDATE_STATE="tm_note_dota_time_update",
NOTE_FASHION_CHANGE="note_fashion_change",NOTE_LEGION_CROSS_FREIGHT_FILTER_CHOOSE_CHECK=
"note_legion_cross_freight_filter_choose_check",NOTE_LEGION_CROSS_FREIGHT_RETURN_SCENE=
"note_legion_cross_freight_back_scene",NOTE_LEGION_CROSS_SERVER_RENAME_GET_REWARD=
"tm_note_legion_cross_server_rename_get_reward",NOTE_LEGION_CROSS_SERVER_RENAME_RED=
"tm_note_legion_cross_server_rename_red",NOTE_LEGION_CROSS_SERVER_RENAME_UPDATE_NAMELIST=
"tm_note_legion_cross_server_rename_update_namelist",NOTE_TIME_MACHINE_PAY_CHANGE="tm_note_time_machine_pay_change",
NOTE_TIME_MACHINE_PLOY_GIFT_CHANGE="tm_note_time_machine_ploy_gift_change",NOTE_TM_ARENA_CLOSE="tm_note_tm_arena_close",
NOTE_TM_ARENA_REFRESHCHALLENGE="tm_note_tm_arena_refreshchallenge",NOTE_TM_ARENA_REFRESHFREE=
"tm_note_tm_arena_refreshfree",NOTE_TM_ARENA_REFRESHFREE_CHALLENGE="tm_note_tm_arena_refreshfree_challenge",
NOTE_TM_ARENA_REFRESHWINNER="tm_note_tm_arena_refreshwinner",NOTE_TM_ARENA_REFRESH_RANKREWARD=
"tm_note_tm_arena_refresh_rankreward",NOTE_TM_DOTA_REFRESHFREE="tm_note_tm_dita_refreshfree",
NOTE_TM_DOTA_REFRESH_RANKREWARD="tm_note_tm_dota_refresh_rankreward",NOTE_TM_HERO_BAG_UNLOCK=
"tm_note_tm_hero_bag_unlock",NOTE_TM_TREASURE_REFRESHFREE="tm_note_tm_treasure_refreshfree",
NOTE_TM_TREASURE_REFRESH_REDPOINT="tm_note_tm_treasure_refresh_redpoint",},})end end,true)_R(
"game/game_TM/consts_TM/OpenSwitchConst",function()return function(...)local TMContext=require("core.TMContext")module(
...,const)TMContext.deriveConst(_M,"game.consts.OpenSwitchConst",{deleted={"NODE_246","NODE_248","NODE_252","NODE_253",
"NODE_255","NODE_259","NODE_260","NODE_261","NODE_262","NODE_263","NODE_264","NODE_265","NODE_266","NODE_267","NODE_268",
"NODE_271","NODE_272","NODE_275",},overrides={NODE_1001=249,NODE_1002=250,NODE_1003=251,NODE_1004=252,NODE_1005=253,
NODE_1006=254,NODE_1007=256,NODE_169=169,},})end end,true)_R("game/game_TM/consts_TM/PanelNameConst",function()return
function(...)local TMContext=require("core.TMContext")local type,string=type,string module(...,const)local TM_PANEL_KEYS
={armColorGoldAttrPanel=true,armColorGoldChangeRoutePanel=true,armColorGoldGiftDetailPanel=true,armColorGoldGiftPanel=
true,armColorGoldNewArmPanel=true,armColorGoldOkPanel=true,armColorGoldPanel=true,armColorGoldRoutePanel=true,
armColorGoldSuitTipsPanel=true,armDarkGoldAttrPanel=true,armDarkGoldNewArmPanel=true,armDarkGoldOkPanel=true,
armDarkGoldPanel=true,armDetail=true,armEvolveOkPanel=true,armEvolvePanel=true,armEvolveUseItemTip=true,armExtMain=true,
armGoldAttrPanel=true,armGoldNewArmPanel=true,armGoldOkPanel=true,armGoldPanel=true,armInfoPopPanel=true,armMaster=true,
armMasterOk=true,armOpenMasterOkPanel=true,armPurpleGoldAttrPanel=true,armPurpleGoldNewArmPanel=true,
armPurpleGoldOkPanel=true,armPurpleGoldPanel=true,armPurpleGoldSuitPreviewPanel=true,armPurpleGoldSuitTipsPanel=true,
armRedUpgradeStarPanel=true,armRedUpgradeStarUnlockGiftPanel=true,armSelect=true,armToRedOkPanel=true,armToRedPanel=true,
armTranslateAttrPanel=true,armTranslateSelectPanel=true,armUnlockGiftOkPanel=true,armWashNotePanel=true,
armWashResultPanel=true,armWashTipsPanel=true,astrolabeAllStarLightenPanel=true,astrolabeHelpPanel=true,
astrolabeHeroAdvanceOkPanel=true,astrolabeOkPanel=true,astrolabePanel=true,awakeAdvanceTip=true,awakeAdvanceTip2=true,
awakeArmAdvance=true,awakeArmAdvanceOk=true,awakeColorGoldGiftDetailPanel=true,awakeColorGoldGiftPanel=true,
awakeColorGoldPanel=true,awakeColorGoldRoutePanel=true,awakeDarkGoldPanel=true,awakeExchange=true,awakeGoldPanel=true,
awakePopPanel=true,awakePurpleGoldChangeRoutePanel=true,awakePurpleGoldGiftDesPanel=true,awakePurpleGoldPanel=true,
awakePurpleGoldRoutePanel=true,awakeRedUpgradeStarPanel=true,awakeToRedPanel=true,awakeToRedRecoveryPanel=true,
bagArmPanel=true,bagArmTipPanel=true,bagAwakePanel=true,bagAwakeTipPanel=true,bagFragmentCompose=true,
bagFragmentSellPanel=true,bagFullTip=true,bagGodPanel=true,bagGreatSealPanel=true,bagGuidePanel=true,
bagItemBatchUsePanel=true,bagItemChoosePanel=true,bagItemPanel=true,bagPetPanel=true,bagPloyPanel=true,
bagSellChoosePanel=true,bagSellChoosePanel2=true,bagSoulFragmentSweepConfirmPanel=true,bagSoulFragmentSweepPanel=true,
bagSoulPanel=true,bagTreasurePanel=true,baoWuMaterial=true,baoWuQuickStrengthPanel=true,baseItemBatchUsePanel=true,
baseItemBatchUsePanel2=true,buyItemBatchUsePanel=true,buyItemPopupPanel=true,buyItemUsePanel=true,campaignPanel=true,
collectionAttrDetailPanel=true,collectionDetail2=true,collectionDetailPanel=true,collectionFashionExPanel=true,
collectionFashionPanel=true,collectionGodAnimalPanel=true,collectionGodArmPanel=true,collectionHalidomPanel=true,
collectionMainOtherPanel=true,collectionMainPanel=true,collectionPierrePanel=true,collectionPloyPanel=true,
contestReportPanel=true,copyBoxRewardPanel=true,copyChangeSceneEffectPanel=true,copyChapterFirstInPanel=true,
copyEndGetFragmentPanel=true,copyEndGetStarPanel=true,copyEndTest=true,copyEnterPanel=true,copyFailPanel=true,
copyFresherRewardPanel=true,copyInfo=true,copyPanel=true,copyPassPanel=true,copyPointBoxRewardPanel=true,copySelectPanel
=true,copyStarRewardPanel=true,copySuccessPanel=true,copySweepPanel=true,crossServerFriendInfoPanel=true,dailyCopyPanel=
true,dailyCopySelectPanel=true,dailyCopySweepPanel=true,dailyCopyUnlockPanel=true,decomposePanel=true,dotaBoxPanel=true,
dotaBoxRewardPanel=true,dotaEliteFirstRewardPanel=true,dotaElitePanel=true,dotaEliteQuickBuyPanel=true,
dotaEliteSweepChooseNumPanel=true,dotaEliteSweepPanel=true,dotaPurgatoryPanel=true,dotaPurgatoryQuickBuyPanel=true,
dotaPurgatorySweepChooseNumPanel=true,dotaPurgatorySweepPanel=true,dotaQuickSweepPanel=true,dotaSweepPanel=true,
dotaSweepTestPanel=true,fashionBookAttrPanel=true,fashionBookPanel=true,fashionBookPointGiftPanel=true,fashionGiftPanel=
true,fashionInfoPanel=true,fashionPanel=true,fashionStrengthPanel=true,fashionUnlockGiftOkPanel=true,
formationBookLevelUpPanel=true,formationBookMasterPanel=true,formationBookOneKeyLevelUpPanel=true,
formationBookResetPanel=true,formationDetailViewEquipPanel=true,formationDetailViewTrainPanel=true,formationHeroCareer=
true,formationHeroChoose=true,formationHeroDetail=true,formationHeroDetailAttr=true,formationHeroUnion=true,
formationOtherHeroDetail=true,formationPanel=true,friendMessagePanel=true,friendMorePanel=true,friendPanel=true,
friendRecommendItem=true,friendSeekPanel=true,gainItemListInfoPanel=true,gainItemListInfoSpecialPanel=true,
gainSignalItemShowPanel=true,getRewardTip=true,godAnimalChoosePanel=true,godArmAttrTranslateChoosePanel=true,
godArmAttrTranslatePanel=true,godArmBookAttrPanel=true,godArmBookResetPanel=true,godArmBookStarPreviewPanel=true,
godArmBookStarUpPanel=true,godArmBookStarUpSuccessPanel=true,godArmBookUnlockGiftPanel=true,
godArmColorGoldGiftDetailPanel=true,godArmColorGoldGiftPanel=true,godArmColorGoldPanel=true,godArmColorGoldRoutePanel=
true,godArmDarkGoldPanel=true,godArmGoldOkPanel=true,godArmGoldPreviewPanel=true,godArmGoldStoneComposePanel=true,
godArmGoldStonePanel=true,godArmMainPanel=true,godArmPurpleGoldPanel=true,godArmRealWashAutoAlertPanel=true,
godArmRealWashAutoResultPanel=true,godArmTrayGoldGiftDetailPanel=true,godArmTrayGoldGiftPanel=true,godArmTrayGoldPanel=
true,godArmTrayGoldRoutePanel=true,godArmUpgradeOkPanel=true,godArmWashAttrResultPanel=true,godArmWashNotePanel=true,
godFragmentPopPanel=true,godPopPanel=true,goldShopBuyPanel=true,goldShopPanel=true,greatSealAdvanceOkPanel=true,
greatSealEquipPanel=true,greatSealMainPanel=true,greatSealPanel=true,greatSealRebornRewardPanel=true,
greatSealSlotTipPanel=true,halidomAndGemTip=true,heroAttrTranslateChoosePanel=true,heroAttrTranslatePanel=true,
heroAwakeAttrPanel=true,heroAwakeNewHeroPanel=true,heroAwakeOkPanel=true,heroAwakePanel=true,heroColorGoldAttrPanel=true,
heroColorGoldChangeRoutePanel=true,heroColorGoldGiftDetailPanel=true,heroColorGoldGiftPanel=true,
heroColorGoldNewHeroPanel=true,heroColorGoldOkPanel=true,heroColorGoldPanel=true,heroConditionUnionPanel=true,
heroDarkGoldAttrPanel=true,heroDarkGoldNewHeroPanel=true,heroDarkGoldOkPanel=true,heroDarkGoldPanel=true,
heroDressBookAttrPanel=true,heroDressBookGiftPanel=true,heroDressInfoPanel=true,heroDressPanel=true,heroEvaluate=true,
heroEvaluateInput=true,heroFragmentTips=true,heroGoldAttrPanel=true,heroGoldNewHeroPanel=true,heroGoldOkPanel=true,
heroGoldPanel=true,heroInfoTips=true,heroProgressOk=true,heroPurpleGoldAttrPanel=true,heroPurpleGoldNewHeroPanel=true,
heroPurpleGoldOkPanel=true,heroPurpleGoldPanel=true,heroStarAttrPanel=true,heroStoryDressInfoPanel=true,
heroStoryDressPanel=true,heroTitleFilterPanel=true,heroTitleGetPanel=true,heroTitleInfoPanel=true,
heroUnionEncouragePanel=true,heroUnionOtherEncouragePanel=true,heroUpgradeAttrPanel=true,heroUpgradeOkPanel=true,
heroUpgradePanel=true,heroWashAutoAlertPanel=true,heroWashAutoResultPanel=true,heroWashLuckyRewardTipsPanel=true,
heroWashNotePanel=true,hunshiAltarPanel=true,hunshiAltarPopPanel=true,hunshiAltarRewardPanel=true,
hunshiAltarTreasuryMemberPanel=true,hunshiTechUpgradePanel=true,inputPanelCrossServer=true,introductionPanel=true,
itemChooseTips=true,legionBattleBoxRewardPanel=true,legionBattleCountryInfoPanel=true,legionBattleEndPanel=true,
legionBattleGuwuPanel=true,legionBattleInvitePanel=true,legionBattleKillPanel=true,legionBattleLogPanel=true,
legionBattleSelectCityPanel=true,legionBattleSignConfirm=true,legionBattleSignedLegionsPanel=true,
legionCrossFreightBuyPanel=true,legionCrossFreightCartDetailPanel=true,legionCrossFreightCartFilterPanel=true,
legionCrossFreightChooseCartPanel=true,legionCrossFreightInvitePanel=true,legionCrossFreightLegionCartPanel=true,
legionCrossFreightMyCartPanel=true,legionCrossFreightPersonalCartPanel=true,legionCrossFreightRefreshBuyTip=true,
legionCrossFreightReportPanel=true,legionCrossFreightRobChoosePanel=true,legionCrossFreightRobDetailPanel=true,
legionCrossFreightRobFormationPanel=true,legionCrossFreightRobResultPanel=true,legionCrossFreightSuccessPanel=true,
legionCrossFreightTestTipPanel=true,legionCrossFreightTreasureCartInvitePanel=true,legionCrossFreightTreasureCartPanel=
true,legionCrossFreightWeeklyCardPanel=true,legionCrossServerAnnouncementPanel=true,legionCrossServerAppointPanel=true,
legionCrossServerBasePanel=true,legionCrossServerBuildPopPanel=true,legionCrossServerCheckMemberPanel=true,
legionCrossServerCreatePanel=true,legionCrossServerIconChoosePanel=true,legionCrossServerJoinPanel=true,
legionCrossServerMemberPanel=true,legionCrossServerPasswordPanel=true,legionCrossServerRenamePanel=true,
legionCrossServerResetPasswordPanel=true,legionCrossServerSettingPanel=true,legionCrossServerSettingQQPanel=true,
legionCrossServerSignPopPanel=true,manPVPEnemyListPanel=true,manPVPPanel=true,manPVPScorePanel=true,manPVPTrucePanel=
true,manQuickSweepPanel=true,manSweepPanel=true,petDarkGoldPanel=true,petGoldAttrPanel=true,petGoldPanel=true,
playerTitleFilterPanel=true,playerTitleGetPanel=true,playerTitleGuidePanel=true,playerTitlePanel=true,ployBookPanel=true,
ployDetailAttrPanel=true,ployDetailPanel=true,ployMainPanel=true,ployProgressOkPanel=true,ployProgressPanel=true,
ploySelectPanel=true,ranklistFiendInfoPanel=true,ranklistPanel=true,rebornSelectPanel=true,refineryCollectPanel=true,
refinerySelectPanel=true,shopAutoSellPanel=true,shopBuyTip=true,shopCommonQuickPanel=true,shopCommonQuickResultPanel=
true,shopQuickConfirmPanel=true,shopQuickPanel=true,shopQuickResultPanel=true,shopRefreshTip=true,shopRewardTip=true,
spendGoldNewPanel=true,spendGoldPanel=true,statisticsPanel=true,superMapClickBuildingInfoPanel=true,
superMapClickBuildingPanel=true,superMapClickBuildingPanel_2=true,superMapEnemyAttackPanel=true,superMapEnterPanel=true,
superMapEnterSelectPanel=true,superMapFightReportPersonPanel=true,superMapFightReportTeamPanel=true,
superMapGameOverPanel=true,superMapLegionInfoPanel=true,superMapMapViewPanel=true,superMapOnHookPanel=true,
superMapRankPanel=true,superMapRanklistInfoPanel=true,superMapRewardViewPanel=true,superMapSchedulePanel=true,
superMapTaskPanel=true,testShopPanel=true,towerShopBuyPanel=true,towerShopPanel=true,treasureColorGoldGiftDetailPanel=
true,treasureColorGoldGiftPanel=true,treasureColorGoldPanel=true,treasureColorGoldRoutePanel=true,treasureDarkGoldPanel=
true,treasureGoldPanel=true,treasurePurpleGoldChangeRoutePanel=true,treasurePurpleGoldGiftDesPanel=true,
treasurePurpleGoldPanel=true,treasurePurpleGoldRoutePanel=true,treasureRedUpgradeStarPanel=true,treasureToRedPanel=true,
userChangeNamePanel=true,userInfoPanel=true,worldChampionEndPanel=true,worldChampionFightBasePanel=true,
worldChampionGet32Panel=true,worldChampionGetMainPanel=true,worldChampionHuiGuPanel=true,worldChampionPlayerInfoPanel=
true,worldChampionZhanjiPanel=true,worldChampionZhuWeiPanel=true,}TMContext.deriveConst(_M,"game.consts.PanelNameConst",{
deleted={"GameAssistantFiltrateEmPanel","GameAssistantFiltrateJfPanel","GameAssistantFiltrateLyPanel",
"GameAssistantLogPanel","GameAssistantPanel","GameAssistantSweepConfirmPanel","HalidomWashPanel",
"TimeMachineNotifyPanel","accountUpgradePanel","act4YearMainBoxRewardPanel","act4YearMainPanel",
"act4YearMissionBoxRewardPanel","act4YearMissionPanel","act4YearMissionShopPanel","actActiveCelebrationMainPanel",
"actActiveCelebrationRechargeRewardPanel","actAllServerGiftPanel","actAllServerGiftRewardPanel","actBaguaBoxRewardPanel",
"actBaguaPanel","actBaguaRewardPanel","actBattlePassChoosePanel","actBattlePassPanel","actBattlePassRemindPanel",
"actBingoPanel","actDailyFundDrawBatchBuyPanel","actDailyFundDrawPanel","actDailyFundDrawSelectPanel",
"actDoubleGiftPanel","actDoubleGiftScorePanel","actEightYearsLuckEggBatchBuyPanel","actEightYearsMultiExchangePanel",
"actEightYearsPanel","actEightYearsRechargeConfirmPanel","actForwardPurchasePanel","actFundBuyBoxPanel",
"actHeroesTreasureChoosePanel","actHeroesTreasureCostSurePanel","actHeroesTreasureOneKeySurePanel",
"actHeroesTreasurePanel","actHeroesTreasurePrePanel","actHeroesTreasureSurePanel","actHeroesTreasureTaskPanel",
"actHolidayCardPanel","actKingContendPanel","actLanternRiddlesPanel","actNewWeekFundPreviewPanel",
"actNineYearsBattleBoxPanel","actNineYearsBattlePrivilegePanel","actNineYearsCakeExchangePanel",
"actNineYearsCakeFastUsePanel","actNineYearsCakeMakePanel","actNineYearsCakeRankPanel",
"actNineYearsCakeRewardPreviewPanel","actNineYearsCakeTargetRewardPanel","actNineYearsExchangeBuyPanel",
"actNineYearsLoginBuyPanel","actNineYearsLuckEggBatchBuyPanel","actNineYearsLuckEggGiftPanel",
"actNineYearsLuckEggPointRewardPanel","actNineYearsLuckEggSettlementPanel","actNineYearsMemoryBookPanel",
"actNineYearsMemoryCardPanel","actNineYearsPanel","actPhotoPanel","actPhotoRewardPanel","actPhotoShowPanel",
"actPhotoWallPanel","actRareTreasureAddCoinPanel","actRechargeFundRewardPanel","actSixYearBossBuyNumPanel",
"actSixYearBossChallageBOSS","actSixYearBuyTips","actSixYearFundBuyBoxPanel","actSixYearFundMainPanel",
"actSixYearFundPreviewPanel","actSixYearMainPanel","actSixYearShopBuyPanel","actSixYearShopMainPanel",
"actSixYearSignMainPanel","actSixYearVipMainPanel","actTimeLimitGiftPanel","actTopAnimalRechargePanel",
"activeTaskShopBuyPanel","activeTaskShopMainPanel","activeTaskShopNextRoundTipPanel","activeTaskShopShopPanel",
"activity3KCelebrationChestPanel","activity3KCelebrationPanel","activityBonfireAccessPanel","activityBonfireDrumPanel",
"activityBonfirePanel","activityBonfireWorldRewardPanel","activityCakeMakePanel","activityCakePanel",
"activityCakeRewardPreviewPanel","activityCakeWoldRewardNewPanel","activityCakeWoldRewardPanel",
"activityCounsellorxilianActBoxDetailPanel","activityCounsellorxilianActLinkPanel",
"activityCounsellorxilianActMainPanel","activityCounsellorxilianActRankDetailPanel",
"activityCounsellorxilianBoxPreviewPanel","activityCounsellorxilianFunRewardPreviewPanel",
"activityFantasyTreasureMainPanel","activityFestivalCeremonyPanel","activityFireworkChoosePanel","activityFireworkPanel",
"activityFireworkPreviewPanel","activityFireworkRecordPanel","activityFireworkRewardGivenPanel",
"activityFireworkRewardPanel","activityHunshiRaffleAchievePanel","activityHunshiRafflePanel",
"activityHunshiRaffleRewardPanel","activityHunshiRewardPanel","activityHunshixilianActBoxDetailPanel",
"activityHunshixilianActLinkPanel","activityHunshixilianActMainPanel","activityHunshixilianActRankDetailPanel",
"activityJigsawFriendPanel","activityJigsawRewardPanel","activityNewTKCeremonyBuyExpPanel",
"activityNewTKCeremonyBuyPanel","activityNewTKCeremonyPanel","activityNewTKCeremonyTaskPanel",
"activityRechargeGiftDrawMainPanel","activityRechargeGiftDrawNumberrPanel","activityRechargeGiftDrawServerList",
"activityRewardPreviewPanel","activitySaveGoldPanel","activitySecretPassMainPanel",
"activitySecretPassRechargeConfirmPanel","activitySecretPassRechargeRewardPreviewPanel","activityTKCeremonyBuyExpPanel",
"activityTKCeremonyBuyPanel","activityTKCeremonyPanel","activityTKCeremonyTaskPanel",
"activityTopAnimalRaffleAchievePanel","activityTopAnimalRafflePanel","activityTopAnimalRaffleRewardPanel",
"activityTopAnimalRewardPanel","alertBuyPointPanel","alertBuyPointPanelNew","alertTimeTipsPanel","alertTipsPanel",
"armGildGoldGiftDetailPanel","armGildGoldGiftPanel","armGildGoldPanel","armGildGoldRoutePanel",
"armGildGoldSuitTipsPanel","armIronGoldAttrPanel","armIronGoldChangeRoutePanel","armIronGoldNewArmPanel",
"armIronGoldOkPanel","armIronGoldSuitTipsPanel","armRunePreviewPanel","armTrayGoldAttrPanel",
"armTrayGoldChangeRoutePanel","armTrayGoldGiftDetailPanel","armTrayGoldGiftPanel","armTrayGoldNewArmPanel",
"armTrayGoldOkPanel","armTrayGoldPanel","armTrayGoldRoutePanel","armTrayGoldSuitTipsPanel",
"assistantShopCommonQuickPanel","assistantShopQuickPanel","awakeGildGoldAttrPanel","awakeGildGoldChangeRoutePanel",
"awakeGildGoldGiftDetailPanel","awakeGildGoldGiftPanel","awakeGildGoldNewArmPanel","awakeGildGoldOkPanel",
"awakeGildGoldPanel","awakeGildGoldRoutePanel","awakeIronGoldGiftDetailPanel","awakeIronGoldGiftPanel",
"awakeIronGoldPanel","awakeIronGoldRoutePanel","awakeTrayGoldGiftDetailPanel","awakeTrayGoldGiftPanel",
"awakeTrayGoldPanel","awakeTrayGoldRoutePanel","babelTowerAddBuff","babelTowerAnswerPanel","babelTowerAttackBuyPanel",
"babelTowerAttackBuyPanelNew","babelTowerBag","babelTowerBuffPanel","babelTowerEnd","babelTowerHelpPanel",
"babelTowerMainPanel","babelTowerNpcGuide","babelTowerPVEPanel","babelTowerPVPPanel","babelTowerPVPPanel2",
"babelTowerPass","babelTowerRankPanel","babelTowerScorePanel","babelTowerShopBuy","babelTowerShopPanel",
"babelTowerSweepShopPanel","bagBingFuPanel","bagBingShuPanel","bagCounsellorArmPanel","bagCounsellorPanel",
"bagJobSkillPanel","bagSoulJadePanel","bagSoulStonePanel","bagTopAnimalPanel","bagTowerItemTip","bagYanWuPanel",
"batchBuyAndUsePanel","beastTempleBeastPanel","beastTempleComtBasePanel","beastTempleComtUpgradePanel",
"beastTempleMainPanel","beastTempleSelectPanel","beastTempleStarOkPanel","beastTempleUpSelectPanel",
"beautyDetailAttrPanel","beautyMainPanel","beautyPanel","beautyResetPanel","beautySkillPreviewPanel",
"beautyTokenAllAttrPanel","beautyTokenForgeOkPanel","beautyTokenListPanel","beautyTokenMainPanel",
"beautyTokenQualityOkPanel","beautyTokenStarOkPanel","bingFuAdvanceOkPanel","bingFuBookAttrPanel","bingFuExtPanel",
"bingFuFilterPanel","bingFuSelectPanel","bingFuShopBuyPanel","bingFuShopPanel","bingShuAdvanceOkPanel",
"bingShuAdvanceRankAttrPanel","bingShuMainPanel","bingShuPanel","bingShuSelectPanel","brochureGildGoldAttrPanel",
"brochureGildGoldChangeRoutePanel","brochureGildGoldGiftDetailPanel","brochureGildGoldGiftPanel",
"brochureGildGoldNewArmPanel","brochureGildGoldPanel","brochureGildGoldRoutePanel","brochurePurpleGoldAttrPanel",
"brochurePurpleGoldChangeRoutePanel","brochurePurpleGoldGiftDesPanel","brochurePurpleGoldPanel",
"brochurePurpleGoldRoutePanel","chatCheckQuestionPanel","chatFacePanel","chatPanel","chatPlayerDetail","chessBagPanel",
"chessCopyPanel","chessEndPanel","chessFightTimerPanel","chessHeroInfoPanel","chessHeroShopPanel","chessMainPanel",
"chessPointRankPanel","chessRankPanel","chessReadyPanel","chessUnionInfoPanel","chickenCityAreaPanel",
"chickenCityHeroinfoPanel","chickenCityPanel","chickenCityRankPanel","chickenCityRewardPanel",
"clanCrossServerShopBuyPanel","clanCrossServerShopPanel","classicWarChatPanel","classicWarRankPanel",
"classicWarResPanel","classicWarTeamAddPanel","classicsWarFightOverPanel","classicsWarFightTipsPanel",
"classicsWarFormationPanel","classicsWarHeroTipsPanel","classicsWarInvitePanel","classicsWarMatchTeamInfoPanel",
"classicsWarShopBuyPanel","classicsWarShopPanel","classicsWarfightMatchPanel","cleanBattleAllRankPanel",
"cleanBattleBoxPreviewPanel","cleanBattleDailyGiftPanel","cleanBattleLegionInfoPanel","cleanBattlePanel",
"cleanBattlePopupPanel","cleanBattleRankPanel","cleanBattleRewardPanel","cleanBattleTaskPanel",
"collectionTopAnimalPanel","commonQuickBuyPanel","contestEndPanel","contestGet32Panel","contestGetMainPanel",
"contestHuiGuPanel","contestZhanjiPanel","contestZhuWeiPanel","counsellorArmFragmentPanel","counsellorArmInfoPanel",
"counsellorArmMainPanel","counsellorArmSelectPanel","counsellorArmStarOkPanel","counsellorAwakeAttrPanel",
"counsellorAwakeNewHeroPanel","counsellorAwakeOkPanel","counsellorAwakePanel","counsellorChoosePanel",
"counsellorDetailPanel","counsellorResonDonePanel","counsellorResonancePanel","counsellorSkillInfoPanel",
"counsellorStarOkPanel","counsellorStarPreviewPanel","counsellorWashDirectPanel","counsellorWashEquipPanel",
"counsellorWashRewardPanel","counsellorWashUnlockPanel","crossServicedivPanel","darkGoldCopyPassRewardPanel",
"darkGoldCopyStarRewardPanel","darkGoldCopyStronghAttackPanel","darkGoldCopyStronghBoxPanel",
"darkGoldCopyStronghBoxRewardPanel","darkGoldCopySweepPanel","devilCopyBuyNumPanel","devilCopyChallageBOSS",
"devilCopyChallagePVE","devilCopyChallagePVP","devilCopyShopBuyPanel","devilCopyShopPanel","directRechargePanel",
"enterViewChoosePanel","enterViewFailedPanel","enterViewGuideFinalPanel","enterViewMainPanel","enterViewRewardPanel",
"enterViewSuccessPanel","equipmentStoreAllAttrPanel","equipmentStoreConfirmPanel","equipmentStoreForceLvPanel",
"equipmentStoreLevelUpPanel","equipmentStoreMainPanel","equipmentStoreStageUpPanel","famousHeroBookAttrPanel",
"fashionBrightBookPanel","fashionBrightBookPreviewPanel","fashionBrightUnlockGiftPanel","fightNumberPanel",
"firstRideAfterBattlePanel","firstRideAllbrowsingBuyRecordPanel","firstRideAllbrowsingPanel","firstRideBattleSetPanel",
"firstRideChatPanel","firstRideCheerPanel","firstRideEncouragePanel","firstRideFightPanel","firstRideGetRewardPanel",
"firstRideGroupPanel","firstRideInviteListPanel","firstRideInvitePanel","firstRideLikePanel","firstRidePlayerInfoPanel",
"firstRideRankPanel","firstRideReportPanel","firstRideRewardPreviewPanel","firstRideRoomListPanel",
"firstRideServerChoosePanel","firstRideSignPanel","firstRideTaskPanel","firstRideTaskTipsPopPanel",
"furnaceAdvanceOkPanel","furnaceAdvancePanel","furnaceAttrPreviewPanel","furnaceItemChoosePanel","furnaceMainPanel",
"gainJobSkillShowPanel","generalBookMainPanel","generalBookPanel","generalBookUnlockGiftOkPanel","generalBookUpPanel",
"generalBookUpSelectPanel","generalBookViewPanel","getBingFuRewardTip","getJobSkillRewardTip","getJointSkillRewardTip",
"goFoodFightMenuPanel","goFoodFightPanel","godAnimalDarkGoldAttrPanel","godAnimalDarkGoldNewPanel",
"godAnimalDarkGoldOkPanel","godAnimalDarkGoldPanel","godAnimalExploreChoosePanel","godAnimalExploreEventPanel",
"godAnimalExploreMainPanel","godAnimalExploreMapChoosePanel","godAnimalExploreQuickBuyPanel","godAnimalGoldAttrPanel",
"godAnimalGoldPreviewPanel","godAnimalPurpleGoldAttrPanel","godAnimalPurpleGoldChangeRoutePanel",
"godAnimalPurpleGoldNewPanel","godAnimalPurpleGoldOkPanel","godAnimalPurpleGoldPanel","godAnimalPurpleGoldRoutePanel",
"godAnimalRedAndGoldOkPanel","godAnimalRedAndGoldPanel","godArmGildGoldGiftDetailPanel","godArmGildGoldGiftPanel",
"godArmGildGoldPanel","godArmGildGoldRoutePanel","halidomIdlePanel","halidomIdleWeekCradPanel","heroAuraDetailPanel",
"heroAuraPanel","heroGildGoldAttrPanel","heroGildGoldChangeRoutePanel","heroGildGoldGiftDetailPanel",
"heroGildGoldGiftPanel","heroGildGoldNewHeroPanel","heroGildGoldOkPanel","heroGildGoldPanel","heroIronGoldAttrPanel",
"heroIronGoldChangeRoutePanel","heroIronGoldGiftDetailPanel","heroIronGoldGiftPanel","heroIronGoldNewHeroPanel",
"heroIronGoldOkPanel","heroIronGoldPanel","heroSkinDetailPanel","heroSkinPanel","heroSkinPreviewPanel",
"heroSkinStarNewAttrPanel","heroSkinStarPreviwPanel","heroSkinStarUpOkPanel","heroSkinStrengthOkPanel",
"heroSkinUpMaterialPanle","heroSkinUpQuickPanel","heroTrayGoldAttrPanel","heroTrayGoldChangeRoutePanel",
"heroTrayGoldGiftDetailPanel","heroTrayGoldGiftPanel","heroTrayGoldNewHeroPanel","heroTrayGoldOkPanel",
"heroTrayGoldPanel","ironGoldShopBuyPanel","ironGoldShopPanel","itemGroupChoosePanel","jobMainPanel","jobPreviewPanel",
"jobPreviewRankPanel","jobSkillPanel","jobSkillSelectPanel","jobUpPanel","jointSkillCopyPassRewardPanel",
"jointSkillCopyStarRewardPanel","jointSkillCopyStronghAttackPanel","jointSkillCopyStronghBoxPanel",
"jointSkillCopyStronghBoxRewardPanel","jointSkillCopySweepPanel","jointSkillExtPanel","jointSkillProgressOkPanel",
"littleAssistantLogPanel","littleAssistantPanel","littleAssistantSweepPanel","moraleGiftPanel","multipleFundsGainPanel",
"multipleFundsPanel","nationalSelectCountryPanel","nationalSelectCountryShowPanel","nationalWarBattleHurtRankPanel",
"nationalWarBattleKillRankPanel","nationalWarBattleListPanel","nationalWarChatPanel","nationalWarCityInfoPopPanel",
"nationalWarMapInfoPanel","nationalWarMapRecordPanel","nationalWarPlayerInfoPanel","nationalWarRankListPanel",
"nationalWarRewardPreviewPanel","nationalWarShopBuyPanel","nationalWarShopPanel","nationalWarTaskPanel",
"petColorGoldGiftDetailPanel","petColorGoldGiftPanel","petColorGoldPanel","petColorGoldRoutePanel",
"petGildGoldGiftDetailPanel","petGildGoldGiftPanel","petGildGoldPanel","petGildGoldRoutePanel",
"petPurpleGoldChangeRoutePanel","petPurpleGoldGiftDesPanel","petPurpleGoldPanel","petPurpleGoldRoutePanel",
"petTrayGoldGiftDetailPanel","petTrayGoldGiftPanel","petTrayGoldPanel","petTrayGoldRoutePanel","pillCopyPassRewardPanel",
"pillCopyStarRewardPanel","pillCopyStronghAttackPanel","pillCopyStronghBoxPanel","pillCopyStronghBoxRewardPanel",
"pillCopySweepPanel","pointVoucherPanel","raffleGongShiPanel","royalCityBattlePanel","royalCityChatPanel",
"royalCityFilterPanel","royalCityPlayerInfoPanel","royalCitySearchPanel","royalCitySelectAndServerPanel",
"royalCitySelectServerPanel","safetyRadarPanel","safetyRaderSecondPanel","soaringCopyBuyNumPanel",
"soaringCopyChallageBOSS","soaringCopyChallagePVE","soaringCopyChallagePVP","soaringCopyShopBuyPanel",
"soaringCopyShopPanel","soulJadeChoosePanel","soulJadeMainPanel","soulJadeNurseSuccessPanel","soulJadePreviewPanel",
"soulJadeSelectPanel","soulJadeSoulPowSuccessPanel","soulJadeWashDirectPanel","soulJadeWashOpenItemSlotPanel",
"soulJadeWashPanel","soulJadeWashTips","soulSkillAttrDetailPanel","soulSkillBagAlertPanel","soulSkillCheckPanel",
"soulSkillPanel","soulSkillPreviewPanel","soulSkillSelectPanel","soulSkillSuitDetailPanel","soulStoneChoosePanel",
"soulStoneMainPanel","soulStoneNurseSuccessPanel","soulStonePreviewPanel","soulStoneSelectPanel",
"soulStoneSoulPowSuccessPanel","soulStoneWashDirectPanel","soulStoneWashOpenItemSlotPanel","soulStoneWashPanel",
"soulStoneWashTips","spiritDarkGoldPanel","spiritGoldPanel","spiritPurpleGoldPanel","spiritRefingChoosePanel",
"spiritRefiningPanel","spiritToRedOkPanel","spiritToRedPanel","statueCopyPassRewardPanel","statueCopyStarRewardPanel",
"statueCopyStronghAttackPanel","statueCopyStronghBoxPanel","statueCopyStronghBoxRewardPanel","statueCopySweepPanel",
"statueLevelOKPanel","statuePanel","statueStarOKPanel","statueUnionPanel","superCheckInPanel",
"superMapBrawlClickBuildingInfoPanel","superMapBrawlClickBuildingPanel","superMapBrawlClickBuildingPanel_2",
"superMapBrawlDirectRechargePanel","superMapBrawlEnemyAttackPanel","superMapBrawlEnterPanel",
"superMapBrawlFightReportPersonPanel","superMapBrawlFightReportTeamPanel","superMapBrawlGameOverPanel",
"superMapBrawlGuidePanel","superMapBrawlLegionInfoPanel","superMapBrawlMapViewPanel","superMapBrawlOnHookPanel",
"superMapBrawlRankPanel","superMapBrawlRanklistInfoPanel","superMapBrawlRewardViewPanel","superMapBrawlSchedulePanel",
"superMapBrawlTaskPanel","superMapCopyClickBuildingInfoPanel","superMapCopyClickBuildingPanel",
"superMapCopyFightReportPersonPanel","superMapCopyFightReportTeamPanel","superMapCopyPassRewardPanel",
"superMapCopyRanklistInfoPanel","superMapCopyRewardViewPanel","superMapEmperClickBuildingInfoPanel",
"superMapEmperClickBuildingPanel","superMapEmperClickBuildingPanel_2","superMapEmperEnemyAttackPanel",
"superMapEmperEnterPanel","superMapEmperFightReportPersonPanel","superMapEmperFightReportTeamPanel",
"superMapEmperGameOverPanel","superMapEmperGuidePanel","superMapEmperLegionInfoPanel","superMapEmperMapViewPanel",
"superMapEmperOnHookPanel","superMapEmperPopRewardPanel","superMapEmperRandomBuildingPanel","superMapEmperRankPanel",
"superMapEmperRanklistInfoPanel","superMapEmperRewardViewPanel","superMapEmperSchedulePanel","superMapEmperTaskPanel",
"superMapFodderBattleClickBuildingInfoPanel","superMapFodderBattleClickBuildingInfoRangeMapPanel",
"superMapFodderBattleClickBuildingPanel","superMapFodderBattleClickBuildingPanel_2",
"superMapFodderBattleDirectRechargePanel","superMapFodderBattleEnemyAttackPanel","superMapFodderBattleEnterPanel",
"superMapFodderBattleEnterReportPersonPanel","superMapFodderBattleEnterReportTeamPanel",
"superMapFodderBattleEnterSelectPanel","superMapFodderBattleFightReportPersonPanel",
"superMapFodderBattleFightReportTeamPanel","superMapFodderBattleGameOverPanel","superMapFodderBattleLegionInfoPanel",
"superMapFodderBattleMapViewPanel","superMapFodderBattleOnHookPanel","superMapFodderBattleRankPanel",
"superMapFodderBattleRanklistInfoPanel","superMapFodderBattleRewardViewPanel","superMapFodderBattleSchedulePanel",
"superMapFodderBattleSchedulePanel64","superMapFodderBattleTaskPanel","superMapFodderReportPanel",
"superMapFormationInfoPanel","superMapMapCopyViewPanel","superMapScuffleClickBuildingInfoPanel",
"superMapScuffleClickBuildingPanel","superMapScuffleClickBuildingPanel_2","superMapScuffleEnemyAttackPanel",
"superMapScuffleEnterPanel","superMapScuffleFightReportPersonPanel","superMapScuffleFightReportTeamPanel",
"superMapScuffleGameOverPanel","superMapScuffleGuidePanel","superMapScuffleLegionInfoPanel",
"superMapScuffleMapViewPanel","superMapScuffleOnHookPanel","superMapScuffleRandomBuildingPanel",
"superMapScuffleRankPanel","superMapScuffleRanklistInfoPanel","superMapScuffleRewardViewPanel",
"superMapScuffleSchedulePanel","superMapScuffleTaskPanel","superMapTransPanel","sweepGetRewardPanel",
"teamBattleCSBattleListPanel","teamBattleCSBetweenPanel","teamBattleCSCheckFormationPanel","teamBattleCSEndPanel",
"teamBattleCSFormaionPanel","teamBattleCSFormationPanel","teamBattleCSInvitePanel","teamBattleCSNamePanel",
"teamBattleCSPanel","teamBattleCSPreFightPanel","teamBattleCSPromotionPanel","teamBattleCSPromotionShowPanel",
"teamBattleCSPromotionWinerShowPanel","teamBattleCSRankListPanel","teamBattleCSReportPanel","teamBattleCSSendMsgPanel",
"teamBattleCSSupportListPanel","teamBattleCSSupportPanel","teamBattleCSTeamListPanel","teamBattleCSZhuWeiListPanel",
"teamBattleCSZhuWeiPanel","testFightPanel","testModelPanel","testPanel","topAnimalChoosePanel","topAnimalFragmentPanel",
"topAnimalMainPanel","topAnimalPanel","topAnimalSkillPreviewPanel","topAnimalStarOkPanel",
"treasureGildGoldGiftDetailPanel","treasureGildGoldGiftPanel","treasureGildGoldPanel","treasureGildGoldRoutePanel",
"treasureTrayGoldGiftDetailPanel","treasureTrayGoldGiftPanel","treasureTrayGoldPanel","treasureTrayGoldRoutePanel",
"trialRoadDanChangePanel","trialRoadEndPanel","trialRoadFunctionCompnent","trialRoadHeroInfoPanel","trialRoadLogPanel",
"trialRoadRankPanel","trialRoadRewardPreviewPanel","trialRoadTaskPanel","twinsBattleComepletePanel",
"twinsBattleFormationPanel","twinsBattleInvitePanel","twinsBattleInvitedPanel","twinsBattleItemHeroChoosePanel",
"twinsBattleItemPanel","twinsBattleItemTipsInfoPanel","twinsBattleMatchPanel","twinsBattlePanel",
"twinsBattleRankListPanel","twinsBattleReportPanel","twinsBattleSendMsgPanel","twinsBattleTaskPanel",
"unifyWorldAllbrowsingBuyRecordPanel","unifyWorldAllbrowsingPanel","unifyWorldChatPanel","unifyWorldEndPanel",
"unifyWorldFailedPanel","unifyWorldFightConfirmPanel","unifyWorldPlayerInfoPanel","unifyWorldRankPanel",
"unifyWorldRecordPanel","unifyWorldRewardPanel","unifyWorldSelectCountryShowPanel","unifyWorldSingleCombatMsgPanel",
"unifyWorldSingleCombatPanel","unifyWorldUsePanel","webActivityPanel","webActivityTip","worldChampionEnterPanel",
"worldChampionPreRewardViewPanel","worldChampionRankViewPanel","yanWuMainPanel","yanWuPrePanel","yanWuProgressOkPanel",
"yanWuSelectPanel","yanWuSoulChangePanel","yanWuSoulComposePanel","yanWuSoulSelectPanel",},transform=function(k,v)if
TM_PANEL_KEYS[k]and type(v)=="string"then if string.find(v,"^game%.modules%.clanBattle%.clanBattleBoss%.")then return(
string.gsub(v,"^game%.modules%.clanBattle%.","game.game_TM.modules_TM."))elseif string.find(v,"^game%.modules%.")then
return(string.gsub(v,"^game%.modules%.","game.game_TM.modules_TM."))elseif string.find(v,"^ui%.")then return(string.gsub(
v,"^ui%.","game.game_TM.ui_TM."))end end return v end,overrides={bagWareHousePanel=
"game.game_TM.modules_TM.bag.bagWareHouse.BagWareHousePanel",copyOneKeyPassPanel=
"game.game_TM.modules_TM.copy.copyPanel.CopyOneKeyPassPanel",dotaRankPanel=
"game.game_TM.modules_TM.dota.dotaRank.DotaRankPanel",dotaRegroupTips="game.game_TM.modules_TM.dota.DotaRegroupTips",
heroStoryGuidePanel="game.game_TM.modules_TM.heroDress.HeroStoryGuidePanel",legionCrossServerRenameActPanel=
"game.game_TM.modules_TM.legionCrossServer.rename.panel.LegionCrossServerRenamePanel",ployGiftRechargePanel=
"game.game_TM.modules_TM.ployGiftRecharge.PloyGiftRechargePanel",selectHeroInfoTips=
"game.game_TM.modules_TM.selectHero.SelectHeroInfoTips",selectHeroPanel=
"game.game_TM.modules_TM.selectHero.SelectHeroPanel",superMapDirectRechargePanel=
"ui.directRecharge.SuperMapDirectRecharge2Panel_TM",superMapPreviewPanel=
"game.game_TM.modules_TM.superMap.enterView.SuperMapPreviewPanel",timeMachineAdPanel=
"game.game_TM.modules_TM.main.TimeMachineAdPanel",tmArenaChallengePanel=
"game.game_TM.modules_TM.tmArena.TmArenaChallengePanel",tmArenaExitPanel=
"game.game_TM.modules_TM.tmArena.TmArenaExitPanel",tmArenaPanel="game.game_TM.modules_TM.tmArena.TmArenaPanel",
tmArenaPracticePanel="game.game_TM.modules_TM.tmArena.TmArenaPracticePanel",tmArenaRankPanel=
"game.game_TM.modules_TM.tmArena.TmArenaRankPanel",traderShopBuyTipsPanel=
"game.game_TM.modules_TM.traderShop.TraderShopBuyTipsPanel",traderShopPanel=
"game.game_TM.modules_TM.traderShop.TraderShopPanel",treasureBoxPanel=
"game.game_TM.modules_TM.treasureBox.TreasureBoxPanel",treasurePanel="game.game_TM.modules_TM.treasure.TreasurePanel",
treasureShopBuyPanel="game.game_TM.modules_TM.shop.treasureShop.TreasureShopBuyPanel",treasureShopPanel=
"game.game_TM.modules_TM.shop.treasureShop.TreasureShopPanel",worldChampionEndPanel_Show=
"game.game_TM.modules_TM.worldChampion.WorldChampionEndPanel_Show",worldChampionPreRewardTMViewPanel=
"game.game_TM.modules_TM.worldChampion.WorldChampionPreRewardTMViewPanel",worldChampionPreViewFashionBeforePanel=
"game.game_TM.modules_TM.worldChampion.WorldChampionPreViewFashionBeforePanel",worldChampionPreViewFashionPanel=
"game.game_TM.modules_TM.worldChampion.WorldChampionPreViewFashionPanel",worldChampionZhuWeiPreRewardPanel=
"game.game_TM.modules_TM.worldChampion.WorldChampionZhuWeiPreRewardPanel",},})end end,true)_R(
"game/game_TM/consts_TM/SceneNameConst",function()return function(...)local TMContext=require("core.TMContext")module(
...,const)TMContext.deriveConst(_M,"game.consts.SceneNameConst",{deleted={},overrides={mainScene=
"game.game_TM.modules_TM.main.MainScene",clanBattleBossFightScene=
"game.game_TM.modules_TM.fight.scene.ClanBattleBossFightScene",copyDailyFightScene=
"game.modules.fight.scene.CopyDailyTimeFightScene",dotaEliteFightScene=
"game.modules.fight.scene.DotaEliteFightTimeScene",dotaFightScene="game.modules.fight.scene.DotaFightTimeScene",
dotaPurgatoryFightScene="game.modules.fight.scene.DotaPurgatoryFightTimeScene",dotaScene=
"game.game_TM.modules_TM.dota.DotaScene",fightReportScene="game.modules.fight.scene.FightTimeReportScene",formationScene
="game.game_TM.modules_TM.heroFormation.FormationScene",formationSceneOther=
"game.game_TM.modules_TM.heroFormationOther.FormationScene",friendFightScene=
"game.modules.fight.scene.FriendFightTimeScene",legionBattleReportScene=
"game.game_TM.modules_TM.legionBattle.fight.report.LegionBattleReportScene",legionCrossFreightPersonalRobFightScene=
"game.game_TM.modules_TM.fight.scene.LegionCrossFreightPersonalRobFightScene",legionCrossFreightScene=
"game.game_TM.modules_TM.legionCrossFreight.LegionCrossFreightScene",legionCrossFreightTeamRobReportScene=
"game.game_TM.modules_TM.legionCrossFreight.rob.TeamRobReportScene",legionCrossServerScene=
"game.game_TM.modules_TM.legionCrossServer.LegionCrossServerScene",normalFightReportScene=
"game.modules.fight.scene.NormalFightTimeReportScene",normalFightScene="game.modules.fight.scene.NormalTimeFightScene",
superMapScene="game.game_TM.modules_TM.superMap.SuperMapScene",},})end end,true)_R("game/game_TM/consts_TM/ShopConst",
function()return function(...)local TMContext=require("core.TMContext")module(...,const)TMContext.deriveConst(_M,
"game.consts.ShopConst",{deleted={"NOTE_SHOP_IRON_GOLD_BUY","NOTE_SHOP_IRON_GOLD_REFRESH","SHOP_TYPE_IRON_GOLD",},
overrides={BTN_BAOWU=110,BTN_EQUIP=108,BTN_GAOJI=113,BTN_PEISHI=109,BTN_SHENBIN=111,BTN_SHENGPIN=107,BTN_SHIZHUANG=112,
NOTE_QUSHUIYAN_BUY="note_qushuiyan_buy",NOTE_SHOP_QUSHUIYAN_REFRESH="note_qushuiyan_refresh",NOTE_SHOP_TREASURE_BUY=
"note_shop_treasure_buy",NOTE_SHOP_TREASURE_REFRESH="note_shop_treasure_refresh",SHOP_TYPE_QUSHUIYAN=32,
SHOP_TYPE_TREASURE=34,},})end end,true)_R("game/game_TM/consts_TM/SuperMapConst",function()return function(...)local
TMContext=require("core.TMContext")local type,string=type,string module(...,const,_PS)TMContext.deriveConst(_M,
"game.consts.SuperMapConst",{transform=function(a,b)if type(b)=="string"then return(string.gsub(b,"^cc_","tm_cc_"))end
return b end,overrides={CC_NOTE_SELECT_TAB="tm_cc_note_select_tab",},})end end,true)_R(
"game/game_TM/consts_TM/WorldChampionConst",function()return function(...)local TMContext=require("core.TMContext")
module(...,const,_PS)TMContext.deriveConst(_M,"game.consts.WorldChampionConst",{deleted={"isSupportState"},overrides={
CONTEST_TOTAL_NUM=64,CONTEST_TIME_STATE_NOTOPEN=8,CONTEST_TIME_STATE_END=7,CONTEST_TIME_STATE_GET32=6,
CONTEST_TIME_STATE_GET32_1=5,CONTEST_TIME_GETSTATES={8,0,1,2,3,4,5,6,7},CONTEST_TIME_STATES={6,5,4,3,2,1,0,7},PAGE_NUM=8,
CONTEST_STATE_TOSTRING={[8]=lang("translate_2414"),[7]=lang("translate_2415"),[6]=lang("translate_2416"),[5]=lang(
"translate_4311"),[4]=lang("translate_2417"),[3]=lang("translate_2418"),[2]=lang("translate_2419"),[1]=lang(
"translate_2420"),[0]=lang("translate_2421"),},},})_B(_M,"isSupportState",2554)end end,true)
