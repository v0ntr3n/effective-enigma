local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _RM=_P.rm local
_RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru local function _isTMActive()local ok,tmc=pcall(require,
"core.TMContext")if ok and type(tmc)=="table"then if type(tmc.isInTM)=="function"and tmc.isInTM()then return true end if
type(tmc.isActive)=="function"and tmc.isActive()then return true end end local gTbl=rawget(_G,"g")return(type(gTbl)==
"table"and gTbl.isTM==true)or rawget(_G,"IS_IN_TM")==true end local function _exitTMBeforeMain()if not _isTMActive()then
return end local okP,mp=pcall(require,"game.game_TM.modules_TM.main.MainProxy")if okP and type(mp)=="table"and type(mp.ins)
=="function"then local okI,insObj=pcall(mp.ins,mp)if okI and insObj and type(insObj.exitTimeMachine)=="function"then
pcall(insObj.exitTimeMachine,insObj)end end if _isTMActive()then if type(_G.exitTimeMachine)=="function"then pcall(_G.exitTimeMachine)
end local ok,tmc=pcall(require,"core.TMContext")if ok and type(tmc)=="table"and type(tmc.exit)=="function"then tmc.exit()
end end end local function _isMainlineRootScene(sc)return sc=="game.modules.main.MainScene"or sc==
"game.modules.login.LoginServerScene"or sc=="game.modules.login.LoginBackgroundScene"or sc==
"game.modules.login.LoginSuperScene"end _R("game/game_TM/manager_TM/BagManager",function(...)module(...,seeall(
"lib.Class"),_PS)BagConsts=_RM"bag.BagConst.BagConsts"dbBagConfig=nil _ins=nil _B(_M,"ins",951,"new",2893)function ctor(
a,...)super.ctor(a,...)a.dbBagConfig=g.databaseManager_TM.bagDBReader:getAllBagConfig()a.bagPanels={}a.bagPanels[
BagConsts.DB_BAG_ITEM]={g.panelNameConst_TM.bagItemPanel,1}a.bagPanels[BagConsts.DB_BAG_ARM]={g.panelNameConst_TM.bagArmPanel,
1}a.bagPanels[BagConsts.DB_BAG_FRAGMENT]={g.panelNameConst_TM.bagArmPanel,2}a.bagPanels[BagConsts.DB_BAG_TREASURE]={g.panelNameConst_TM.bagTreasurePanel,
1}a.bagPanels[BagConsts.DB_BAG_TREASURE_FRAGMENT]={g.panelNameConst_TM.bagTreasurePanel,2}a.bagPanels[BagConsts.DB_BAG_HERO]
={g.panelNameConst_TM.bagSoulPanel,1}a.bagPanels[BagConsts.DB_BAG_SOUL]={g.panelNameConst_TM.bagSoulPanel,2}a.bagPanels[
BagConsts.DB_BAG_AWAKE]={g.panelNameConst_TM.bagAwakePanel,1}a.bagPanels[BagConsts.DB_BAG_AWAKE_FRAGMENT]={g.panelNameConst_TM.bagAwakePanel,
2}a.bagPanels[BagConsts.DB_BAG_SPIRIT]={g.panelNameConst_TM.bagSpiritPanel,1}a.bagPanels[BagConsts.DB_BAG_PET]={g.panelNameConst_TM.bagPetPanel,
1}a.bagPanels[BagConsts.DB_BAG_PET_FRAGMENT]={g.panelNameConst_TM.bagPetPanel,2}a.bagPanels[BagConsts.DB_BAG_GOD]={g.panelNameConst_TM.bagGodPanel,
1}a.bagPanels[BagConsts.DB_BAG_GOD_FRAGMENT]={g.panelNameConst_TM.bagGodPanel,2}a.bagPanels[BagConsts.DB_BAG_GOD_ANIMAL]
={g.panelNameConst_TM.bagGodAnimalPanel,1}a.bagPanels[BagConsts.DB_BAG_GOD_ANIMAL_FRAGMENT]={g.panelNameConst_TM.bagGodAnimalPanel,
2}a.bagPanels[BagConsts.DB_BAG_HERO_LEGEND]={g.panelNameConst_TM.bagHeroLegendPanel,1}a.bagPanels[BagConsts.DB_BAG_HERO_LEGEND_FRAGMENT]
={g.panelNameConst_TM.bagHeroLegendPanel,2}a.bagPanels[BagConsts.DB_BAG_GEM]={g.panelNameConst_TM.bagGemPanel,1}a.openSwitchTb
={}a.openSwitchTb[BagConsts.DB_BAG_PET]=g.openSwitchConst.NODE_74 a.openSwitchTb[BagConsts.DB_BAG_GOD]=g.openSwitchConst.NODE_94
end function findDbBagConfigById(a,b)return a.dbBagConfig[b]end function openBagById(a,b)if a.openSwitchTb[b]then if not
g.mainData_TM.openSwitchData:isAlreadyOpen(a.openSwitchTb[b],true)then return false end end if b==nil then b=BagConsts.DB_BAG_ITEM
end local entry=a.bagPanels[b]if not entry or not entry[1]then if g and g.alertSuspend then g.alertSuspend:showAlert(
lang("openfunc_1"))end return false end g.moduleManager.open(entry[1],{index=entry[2]})return true end end)_R(
"game/game_TM/manager_TM/BattleManager",function(...)module(...,seeall("game.manager.BattleManager"),_PS)_isTM=true _ins
=nil _M=getfenv(1)_B(_M,"ins",4937)function createCopyJumpData(a)local b=g.mainData_TM.userdata local c=b.currentConfig[
"copy_jump1"]local d=b.currentConfig["copy_jump2"]local e=b.currentConfig["copy_jump_lv"]local f=nil if b.level>=c[2]
then f={}f["isJump"]=true f["jumpRound"]=c[1]-1 if f["jumpRound"]>0 then f["jumpConditionStr"]=string.format(lang(
"translate_1185"),g.util:getChineseByNum(f["jumpRound"]))end elseif b.level>=d[2]then f={}f["isJump"]=true f["jumpRound"]
=d[1]-1 if f["jumpRound"]>0 then f["jumpConditionStr"]=string.format(lang("translate_4299"),g.util:getChineseByNum(f[
"jumpRound"]))end elseif b.level>=e[2]then f={}f["isJump"]=true f["jumpRound"]=e[1]-1 f["jumpConditionStr"]=string.format(
lang("translate_4300"),d[2],g.util:getChineseByNum(d[1]))end return f end function _createTmFriendFight(a,b)a:_openFriendFight(
b,g.sceneNameConst.tmFriendFightScene)end end)_R("game/game_TM/manager_TM/CostManager",function()return function(...)
module(...,seeall("lib.Class"),_PS)local PriceCurrencySpec_TM=require("game.game_TM.manager_TM.PriceCurrencySpec_TM")
numFunMap,alertFunMap,dealFunMap=PriceCurrencySpec_TM.buildCostMaps()_ins=nil _B(_M,"ins",1573)function
isCostEnoughByList(a,b,c)for d,e in ipairs(b)do local f=a:isCostEnough(e,c)if f==false then return f,e end end return
true end function isCostEnough(a,b,c)local d,e,f=b[1],b[2],b[3]local g=numFunMap[d]if g then local h=g(e)>=f if not h
and c then a:showGuidePanel(b)end return h else Logger.showFatal("CostManager.isCostEnough没有实现类型"..d)end end function
showGuidePanel(a,b)local c,d=b[1],b[2]local e=alertFunMap[c]if e then e(d)else g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{
type="res",data=c})end end _B(_M,"spendByList",2297)function spend(a,b)local c,d=b[1],b[3]local e=dealFunMap[c]if e then
e(d)else Logger.showFatal("spend没有实现"..c)end end function showAlert(a,b)local c=b[1]if c==g.priceTypeConst.ITEM then g.alertSuspend:showAlert(
lang("arm_advance_less_items"))return end local d=g.priceIconFactory_TM:getPriceNameByTypeAndID(c)g.alertSuspend:showAlert(
string.format(lang("translate_1347"),d))end function getNumByType(a,b)return numFunMap[b]()end _B(_M,
"getMultiRewardTable",4414)end end,true)_R("game/game_TM/manager_TM/DecomposeManager",function(...)module(...,seeall(
"lib.Class"),_PS)DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"_ins=nil _B(_M,"ins",951,"new",2893)function
ctor(a,...)super.ctor(a,...)a.function_nodeTb={}a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_HERO]=g.openSwitchConst.NODE_49
a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_ARM]=g.openSwitchConst.NODE_48 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_AWAKE]
=g.openSwitchConst.NODE_50 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_ARM]=g.openSwitchConst.NODE_48 a.function_nodeTb[
DecomposeConst.BUTTON_REBORN_HERO]=g.openSwitchConst.NODE_49 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_AWAKE]=g.openSwitchConst.NODE_50
a.function_nodeTb[DecomposeConst.BUTTON_REBORN_TREASURE]=g.openSwitchConst.NODE_51 a.function_nodeTb[DecomposeConst.BUTTON_COMPOSE_TREASURE]
=g.openSwitchConst.NODE_51 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_SPIRIT]=g.openSwitchConst.NODE_68 a.function_nodeTb[
DecomposeConst.BUTTON_REFINERY_PET]=g.openSwitchConst.NODE_74 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_PET]=g.openSwitchConst.NODE_74
a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_SPIRIT]=g.openSwitchConst.NODE_68 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_GOD]
=g.openSwitchConst.NODE_94 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_GOD]=g.openSwitchConst.NODE_94 a.function_nodeTb[
DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL]=g.openSwitchConst.NODE_102 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_GOD_ANIMAL]
=g.openSwitchConst.NODE_102 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_BROCHURE]=g.openSwitchConst.NODE_117 a.function_nodeTb[
DecomposeConst.BUTTON_REBORN_BROCHURE]=g.openSwitchConst.NODE_117 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_YANWU]
=g.openSwitchConst.NODE_197 end function openLinkById(a,b)if b==nil then b=3 elseif b>20 then b=3 end local c=g.mainData_TM.openSwitchData:isAlreadyOpen(
a.function_nodeTb[b])if c then g.moduleManager.open(g.panelNameConst_TM.decomposePanel,{index=b})else g.alertSuspend:showAlert(
g.databaseManager.openSwitchReader:preOpenDes(a.function_nodeTb[b]))end end end)_R(
"game/game_TM/manager_TM/FloatTipsManager",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"new",2892,"ctor",3145)
_ins=nil _B(_M,"ins",951,"regNode",7592,"hide",3325)function initData(a)a.tb={}a.tb[g.floatTipsTypeConst.GEM_TYPE]=
require("ui.floatTips.TemplateGemFloatTip")a.tb[g.floatTipsTypeConst.NORMAL_TYPE]=require("ui.floatTips.NormalFloatTip")
a.tb[g.floatTipsTypeConst.ITEM_TYPE]=require("game.game_TM.ui_TM.floatTips.TemplateItemFloatTip")a.tb[g.floatTipsTypeConst.HERO_TYPE]
=require("game.game_TM.ui_TM.floatTips.TemplateHeroFloatTip")a.tb[g.floatTipsTypeConst.SKILL_TYPE]=require(
"game.game_TM.ui_TM.floatTips.TemplateSkillFloatTip")a.tb[g.floatTipsTypeConst.MONSTER_TYPE]=require(
"game.game_TM.ui_TM.floatTips.TemplateMonsterFloatTip")a.tb[g.floatTipsTypeConst.AWAKE_TYPE]=require(
"game.game_TM.ui_TM.floatTips.TemplateAwakeFloatTip")a.tb[g.floatTipsTypeConst.GODANIMAL_SKILL_TYPE]=require(
"ui.floatTips.TemplateGodAnimalSkillFloatTip")end end)_R("game/game_TM/manager_TM/FullScreenTipsManager",function(...)
module(...,seeall("game.manager.FullScreenTipsManager"),_PS)_isTM=true _ins=nil _M=getfenv(1)_B(_M,"ins",4937)function
_initData(a)a.tb={}a.tb[NORMAL_TYPE]=require("game.game_TM.ui_TM.fullScreenTips.TemplateNormalFullScreenTips")a.tb[
ITEM_TYPE]=require("game.game_TM.ui_TM.fullScreenTips.TemplateItemFullScreenTips")a.tb[HERO_TYPE]=require(
"game.game_TM.ui_TM.fullScreenTips.TemplateHeroFullScreenTips")a.tb[MONSTER_TYPE]=require(
"game.game_TM.ui_TM.fullScreenTips.TemplateMonsterFullScreenTips")a.tb[HERO_LEGEND_ITEM]=require(
"ui.fullScreenTips.TemplateHeroLegendFullScreenTips")end end)_R("game/game_TM/manager_TM/HeroDressStoryManager",function(
...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951,"ctor",2)function getDressAngerBuff(a,b)local c=0 for d,
e in ipairs(b)do local f=g.mainData_TM.heroDressData._heroDressData[e].isHave if f then local h=g.databaseManager.heroDressReader:getRowById(
e).dress_anger_init for i,j in ipairs(h)do c=c+j[2]end end end return c/100 end function getDressAttackBuff(a,b)local c=
0 for d,e in ipairs(b)do local f=g.mainData_TM.heroDressData._heroDressData[e].isHave if f then local h=g.databaseManager.heroDressReader:getRowById(
e).dress_attack_init for i,j in ipairs(h)do c=c+j[2]end end end return c/100 end end)_R(
"game/game_TM/manager_TM/LinkTargetManager",function(...)module(...,seeall("lib.Class"),_PS)LinkTargetTypeConst=require(
"game.game_TM.consts_TM.LinkTargetTypeConst")TownConst=_RC"TownConst"CopyConsts=_RM"copy.CopyConsts"_linkMap=nil _ins=
nil _B(_M,"ins",951)function ctor(a)super.ctor(a)a:_initData()end _BT(_M,"_linkType5",1840,"_linkType6",1840,
"_linkTypeCopy",1136,"_linkTypeCopyChapter",2474,"_linkTypeCopyId",2475,"_linkTypeCopyFirstNotFullStar",2095)function
_linkTypeEliteCopyChapterSelect(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_21,true)then g.moduleManager.open(
g.panelNameConst_TM.copySelectPanel,{copyKind=CopyConsts.COPY_KIND_ELITE,openChapterId=b})end end function
_linkTypeEliteCopyId(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_21,true)then a:_linkTypeCopyId(
b)end end function _linkTypeArena(a)return a:_blockMainlineTarget()end _B(_M,"_linkTypeWorldBoss",2)_BT(_M,
"_linkTypeMonster",1162,"_linkTypeTower",4353)function _linkDotaPurgatory(a)if not g.mainData_TM.dotaData:isOpen()then
local b=g.databaseManager_TM.dotaConfigReader:getPurgatoryOpenLv()g.alertSuspend:showAlert(string.format(lang(
"translate_357"),b))return end g.moduleManager.open(g.sceneNameConst_TM.dotaScene,nil,true)g.moduleManager.open(g.panelNameConst_TM.dotaPurgatoryPanel,
nil,true)end function _linkTypeTrade(a)return a:_blockMainlineTarget()end _BT(_M,"_linkTypeHero",1152)_B(_M,
"_linkTypeHeroStrongth",203)_BT(_M,"_linkTypeHeroProgress",1119)_B(_M,"_linkTypeHeroDevelop",202,"_linkTypeHeroSworn",
204)_BT(_M,"_linkTypeDaytask",1121,"_linkTypeAchievement",2104)function _linkTypeCelebrity(a)return a:_blockMainlineTarget()
end _BT(_M,"_linkTypeHandbook",1151)_B(_M,"_linkTypeHandbookId",201)function _linkTypeBag(a,b)g.bagManager_TM:openBagById(
b)end _BT(_M,"_linkTypeItemBag",1116,"_linkTypeBagEnd",2210)_B(_M,"_linkTypePlunder",205)_BT(_M,"_linkTypeDrink",1137,
"_linkTypePosition",1168,"_linkTypeRefinery",942,"_linkTypeReborn",2218)function _linkTypeSmithyForge(a)return a:_blockMainlineTarget()
end _BT(_M,"_linkTypeBuildingList",1182)_B(_M,"_linkTypeTown",206)function _linkTypeMainbaseLevy(a)return a:_blockMainlineTarget()
end function _linkTypeMainbaseAffair(a)return a:_blockMainlineTarget()end function _linkTypeWorkshopMake(a)return a:_blockMainlineTarget()
end function _linkTypeLevy(a)return a:_blockMainlineTarget()end function _linkTypeAffaire(a)return a:_blockMainlineTarget()
end function _linkTypeLegionJoin(a)return a:_blockMainlineTarget()end function _linkTypeLegionCrossServer(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst_TM.NODE_210,true)then return end if g.mainData_TM.legionCrossServerData:getGuildID()then g.moduleManager.open(
g.sceneNameConst_TM.legionCrossServerScene,nil,true)else g.moduleManager.open(g.panelNameConst_TM.legionCrossServerJoinPanel)
end end _B(_M,"_linkTypeFindNpc",1850)function _linkTypeShop(a,b)(g.shopManager_TM or g.shopManager):openShopById(b)end
_B(_M,"_linkTypeEquipStrong",693,"_linkTypeEquipAdvance",692)function _linkTypeRaffle(a)return a:_blockMainlineTarget()
end _BT(_M,"_linkTypeCampaign",1125,"_linkTypeFormation",1728)_B(_M,"_linkTypeShopSelect",36)function _linkTypeRecharge(
a)return a:_blockMainlineTarget()end _BT(_M,"_linkTypeFriend",1145,"_linkTypeEquipBag",1111,"_linkTypeHeroBag",1119)_B(
_M,"_linkTypeActivity",2)function _linkTypeReward(a)return a:_blockMainlineTarget()end function _linkTypeAstrolabe(a)if
g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_20,true)then g.moduleManager.open(g.panelNameConst_TM.astrolabePanel)
end end function _linkType7dayActivity(a)return a:_blockMainlineTarget()end function _linkType7dayActivity2(a)return a:_blockMainlineTarget()
end function _linkTypeRobTreasure(a)return a:_blockMainlineTarget()end function _linkTypeActivityBox(a)return a:_blockMainlineTarget()
end function _linkTypeActivithGrowth(a)return a:_blockMainlineTarget()end _BT(_M,"_linkTypeDailyCopy",2365,
"_linkTypeCopySelectPanel",6693)function _linkTypeGM(a)return a:_blockMainlineTarget()end function _linkTypeFiendBoss(a)
return a:_blockMainlineTarget()end function _linkTypeRebel(a)return a:_blockMainlineTarget()end _BT(_M,
"_linkTypeJiangxin",4209)function _linkTypeMainScene(a)g.moduleManager.open(g.sceneNameConst_TM.mainScene)end _BT(_M,
"_linkTypeRankList",1172,"_linkTypeRankListById",2476)function _linkTypeMine(a)return a:_blockMainlineTarget()end
function _linkTypeMail(a)return a:_blockMainlineTarget()end function _linkTypeLegionScene(a)return a:_blockMainlineTarget()
end function _linkTypeOnlineReward(a)return a:_blockMainlineTarget()end function _linkTypeDiscover(a)return a:_blockMainlineTarget()
end function _linkTypeOnlineReward1(a)return a:_blockMainlineTarget()end function _linkTypeOnlineReward2(a)return a:_blockMainlineTarget()
end function _linkTypeOnlineReward3(a)return a:_blockMainlineTarget()end function _linkTypeTreasureCompose(a)(g.decomposeManager_TM
or g.decomposeManager):openLinkById(6)end _BT(_M,"_linkTypeTreasureBag",1909,"_linkTypeAwakeTreasureBag",1907,
"_linkTypeOpenBox",1166,"_linkTypeFormationReccomend",2102,"_linkTypeLimitLvGift",2166,"_linkTypeBuyCoin",1506,
"_linkTypeFcStrengthen",1509,"_linkTypeOpenFunc",2477,"_linkTypeFirstGift",2473,"_linkTypeSwap",1845,
"_linkTypeRaffleVip",1508,"_linkTypeDelFeedback",1505)function _linkTypeActStar(a)if g.mainData.starLevelData:isopen()==
true then g.moduleManager.open(g.panelNameConst_TM.actStarPanel)else g.alertSuspend:showAlert(lang("activity_2"))end end
_BT(_M,"_linkTypeMammon",1124,"_linkTypeBoss",4272,"_linkTypeSpiritBag",1120,"_linkTypeYanWuBag",1122,
"_linkTypePreySpirit",1169,"_linkTypeFestivalActivityPanel",1841,"_linkTypeFestivalActivity2Panel",1842,
"_linkTypeFestivalActivity3Panel",1843)_B(_M,"_linkTypeGuildCopySelect",2177,"_linkTypeGuildBattleMapScene",1733,
"_linkTypeArenaCS",1906)_BT(_M,"_linkTypePetBag",1908)_B(_M,"_linkTypePassCity",1539)function _linkTypeInnerBrowser(a)g.advertiseManager:showWebAct()
end _BT(_M,"_linkTypeSwapCountry",1177,"_linkTypeNewYearAct",1104)function _linkTypeWorldTeam(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_81,true)then WorldTeamProxy=require("game.modules.worldTeam.WorldTeamProxy")WorldTeamProxy:ins():checkOpenWorldTeam()
end end function _linkTypeWorldTeamInvite(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_81,true)
then WorldTeamProxy=require("game.modules.worldTeam.WorldTeamProxy")WorldTeamProxy:ins():sendGetWorldTeamInfo(function()
g.moduleManager.open(g.panelNameConst_TM.worldTeamInfoPanel)end)end end _BT(_M,"_linkTypeFindBack",1141)_B(_M,
"_linkTypeSigninFestival",1538)_BT(_M,"_linkTypeRaffleVipRed",1171,"_linkTypePetBook",2098)_B(_M,"_linkTypeActReturn",
1807)_BT(_M,"_linkTypeFestivalRedBag",1140,"_linkTypeGiveGold",2089,"_linkTypeBindPhone",2087)function
_linkTypeUserCenter(a)g.SDKUtil.enterUserCenter()end _BT(_M,"_linkTypeActivityBack",1106)function _linkTypeDailyFundraw(
a)if not g.mainData.actDailyFundDrawData:isOpen()then return end g.moduleManager.open(g.panelNameConst_TM.actDailyFundDrawPanel)
end _BT(_M,"_linkTypeDailyGiftBag",2093,"_linkTypeActivityYuanxiao",1107)_B(_M,"_linkTypeActivityValentine",1808,
"_linkTypeActivityHappyLottery",1536,"_linkTypeActivityArmRecuit",1535,"_linkTypeCrossBattle",1810,"_linkTypeWorldSolo",
1743,"_linkTypeMineCs",1735,"_linkTypeGodArm",1729)function _linkTypeGodArmBag(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_94,true)then local b=require("game.modules.bag.BagConst.BagConsts")g.bagManager_TM:openBagById(b.DB_BAG_GOD)
end end _BT(_M,"_linkTypeGodArmCopy",1148,"_linkTypeActivity45",2090,"_linkTypeGodArmRaffle",1149)function
_linkTypeRaffleReview(a)g.moduleManager.open(g.panelNameConst_TM.raffleReviewPanel,{type=2,heroIds=g.mainData.heroBookData:getRecoIds()})
end _BT(_M,"_linkTypeGodArmBook",2099,"_linkTypeSwapRed",1178,"_linkTypeMainHandBook",2096)function _linkTypeFashionBook(
a)g.moduleManager.open(g.panelNameConst_TM.fashionBookPanel)end _B(_M,"_linkTypeAwakeCopy",1809)_BT(_M,
"_linkTypeAwakeCopyMyinvite",1109)_B(_M,"_linkTypeTopKing",1741)function _linkTypeJoss(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_101,true)then g.moduleManager.open(g.sceneNameConst.jossScene,nil,true)end end function
_linkTypeGodAnimalBag(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102,true)then g.moduleManager.open(
g.panelNameConst_TM.bagGodAnimalPanel)end end function _linkTypeGodAnimalTower(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_102,true)then g.moduleManager.open(g.sceneNameConst.godAnimalTowerScene,nil,true)end end _BT(_M,
"_linkTopkingMatch",1179)_B(_M,"_linkKingRoadSelect",1537)_BT(_M,"_linkKingChicken",2094)_B(_M,"_linkStarSoul",1740,
"_linkRobGrain",1201,"_linkActPowerWheel",1534)function _linkPlayerTitle(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst_TM.NODE_112,true)then return end g.bindableDataChecker:checkDataAvialable(function()g.moduleManager.open(
g.panelNameConst_TM.playerTitlePanel)end,{g.mainData_TM.playerTitleData})end _B(_M,"_linkHeroLegendShop",1192)function
_linkHeroLegendRaffle(a)g.bindableDataChecker:checkDataAvialable(function()g.moduleManager.open(g.panelNameConst_TM.heroLegendRafflePanel)
end,{g.mainData.heroLegendRaffleData})end _B(_M,"_linkHeroLegend",5090,"_linkHeroLegendCopy",1731,
"_linkLegionCrossBattle",1813)function _linkBrochureCopy(a)if g.mainData.brochureCopyData.isEnter then g.alertSuspend:showAlert(
lang("translate_1348"))else g.moduleManager.open(g.panelNameConst_TM.brochureCopyPanel)end end _BT(_M,"_linkBrochureBag",
1112)_B(_M,"_linkBrochureUpgrade",1724,"_linkMillionQuiz",4033)_BT(_M,"_linkTypeActivityMerge",4738,
"_linkTypeActivityLoginRewardReturn",2091)_B(_M,"_linkTypeHuntDeer",1811,"_linkTypeHalidomSys",1730)_BT(_M,
"_linkTypeGemBag",1115,"_linkTypeSoulGeneral",5096,"_linkTypeHeroDressBook",2101)_B(_M,"_linkTypeHeroGoldTask",1200)_BT(
_M,"_linkTypeBabelTower",1110)_B(_M,"_linkTypeBingFu",1723,"_linkTypeJointSkill",1732)function _linkTypeDiscoverElite(a)
if g.mainData.discoverData:isOpen()then g.moduleManager.open(g.panelNameConst_TM.discoverElitePanel)else g.alertSuspend:showAlert(
lang("translate_1812"))end end _BT(_M,"_linkTypeAct3kCelebration",4546,"_linkTypeTeamBattleCS",6578)function
_linkTypeTeamBattleCSInvite(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_125,true)then local b
=require("game.modules.teamBattleCS.TeamBattleCSProxy"):ins()local c=function(...)if b.openSign=="ok"then g.moduleManager.open(
g.panelNameConst_TM.teamBattleCSPanel)g.moduleManager.open(g.panelNameConst_TM.teamBattleCSTeamListPanel)elseif b.openSign
=="not_open"then g.alertSuspend:showAlert(lang("translate_1894"))else g.alertSuspend:showAlert(lang("translate_1894"))
end end b:checkDataAvialable(function(...)c()end)end end function _linkTypeFestivalCeremony(a)if g.mainData.activityFestivalCeremonyData:checkIsOpen()
then g.moduleManager.open(g.panelNameConst_TM.activityFestivalCeremonyPanel)else g.alertSuspend:showAlert(lang("ui_1718"))
end end function _linkTypePillCopy(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_126,true)then
local b=require("game.modules.pillCopy.PillCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(g.sceneNameConst.pillCopyScene,
nil,true)g.moduleManager.open(g.panelNameConst_TM.copyEnterPanel,{kind=CopyConsts.COPY_KIND_PILL})end)end end _B(_M,
"_linkTypeActMonsterNian",5929,"_linkTwinsBattle",3218)_BT(_M,"_linkTwinsBattleInvite",1185)function _linkTKCeremony(a)
if g.mainData.activityTKCeremonyData:checkIsOpen()then g.moduleManager.open(g.panelNameConst_TM.activityTKCeremonyPanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkTypeJointSkillCopy(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_130,true)then local b=require("game.modules.jointSkillCopy.JointSkillCopyProxy"):ins()b:checkDataAvialable(
function(...)g.moduleManager.open(g.sceneNameConst.jointSkillCopyScene,nil,true)g.moduleManager.open(g.panelNameConst_TM.copyEnterPanel,{
kind=CopyConsts.COPY_KIND_JOINTSKILL})end)end end function _linkFirework(a)if g.mainData.activityFireworkData:checkIsOpen()
then g.moduleManager.open(g.panelNameConst_TM.activityFireworkPanel)else g.alertSuspend:showAlert(lang("ui_1718"))end
end _BT(_M,"_linkGameAssistant",1161)_B(_M,"_linkTypRoyalCity",1739)function _linkCake(a)if g.mainData.activityCakeData:checkIsOpen()
then g.moduleManager.open(g.panelNameConst_TM.activityCakePanel)else g.alertSuspend:showAlert(lang("ui_1718"))end end
function _linkTypChickenCity(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_135,true)then local
b,c=g.mainData.chickenCityData:isOpen()chickenCityConst=require("game.consts.ChickenCityConst")if b then g.mainData.chickenCityData:checkChickenCityRed()
if c==chickenCityConst.CHICKEN_PROGRESS_ENLISH then g.moduleManager.open(g.panelNameConst_TM.chickenCityPanel,nil,true)
else if g.mainData.chickenCityData:isEnlist()then g.moduleManager.open(g.sceneNameConst.chickenCityScene,nil,true)else g.moduleManager.open(
g.panelNameConst_TM.chickenCityPanel,nil,true)end end elseif c==chickenCityConst.CHICKEN_PROGRESS_REST then g.moduleManager.open(
g.panelNameConst_TM.chickenCityRankPanel,nil,true)elseif c==chickenCityConst.CHICKEN_PROGRESS_NOTOPEN then g.alertSuspend:showAlert(
lang("translate_2239"))end end end function _linkTypeDarkGoldCopy(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_136,
true)then local b=require("game.modules.darkGoldCopy.DarkGoldCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(
g.sceneNameConst.darkGoldCopyScene,nil,true)g.moduleManager.open(g.panelNameConst_TM.copyEnterPanel,{kind=CopyConsts.COPY_KIND_DARK_GOLD})
end)end end function _linkTypeContst(a)local b=require("game.modules.contest.ContestProxy"):ins()ContestConst=require(
"game.consts.ContestConst")if not g.mainData.contestData:contestIsOpen()then g.alertSuspend:showAlert(lang(
"translate_1839"),nil,1)return end b:checkDataAvialable(function()local a=g.mainData.contestData:getCruStateDto()if a.state
==ContestConst.CONTEST_TIME_STATE_NOTOPEN then g.alertSuspend:showAlert(lang("translate_1839"),nil,1)return end b:csEnter(
function()g.mainData.configData:setConfig("open_contest_time",g.timeManager:getServerTime())g.mainData.contestData:sendNoteToRoyalCity()
if a.state==ContestConst.CONTEST_TIME_STATE_GET32 then g.moduleManager.open(g.panelNameConst_TM.contestGetMainPanel)
elseif a.state==ContestConst.CONTEST_TIME_STATE_END then g.moduleManager.open(g.panelNameConst_TM.contestEndPanel)else g.moduleManager.open(
g.panelNameConst_TM.contestGet32Panel)end end)end)end _B(_M,"_linkTypeActivitySurvey",1814)_BT(_M,
"_linkTypeActivityCouplets",5045)function _linkSaveGold(a)if g.mainData.activitySaveGoldData:checkIsOpen()and g.mainData.activitySaveGoldData:isCanRebate()
then g.moduleManager.open(g.panelNameConst_TM.activitySaveGoldPanel)else g.alertSuspend:showAlert(lang("newYear_5"))end
end _BT(_M,"_linkTypeActLanternRiddles",6981,"_linkTypeActivity4Year",1099)function _linkTypeActForwardPurchase(a)if not
g.mainData.actForwardPurchaseData:actForwardPurchaseIsOpen()then g.alertSuspend:showAlert(lang("translate_2667"))end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_FORWARD_PURCHASE,isShow=
false,isAct=true})g.moduleManager.open(g.panelNameConst_TM.actForwardPurchasePanel)end function
_linkTypeGodAnimalExplore(a)if not g.mainData.godAnimalExploreData:godAnimalExploreIsOpen()then local b=g.databaseManager_TM.openSwitchReader:getRowById(
g.openSwitchConst.NODE_160)["require_lv"]g.alertSuspend:showAlert(string.format(lang("translate_2710"),b))return end if
g.moduleManager:checkHasOpenPanel(g.panelNameConst_TM.godAnimalExploreMainPanel)then return end g.moduleManager.open(g.panelNameConst_TM.godAnimalExploreMainPanel)
end _B(_M,"_linkTypeChess",1726)function _linkTypeTrialRoad(a)local b=g.mainData.trialRoadData:trialRoadIsOpen(true)if
not b then return end g.mainData.trialRoadData:csGetInfo(function()local a=g.mainData.trialRoadData:getTrialRoadState()
if a==g.trialRoadConst.TRIALROAD_GOING then g.moduleManager.open(g.sceneNameConst.trialRoadScene,nil,true)elseif a==g.trialRoadConst.TRIALROAD_REST
then g.moduleManager.open(g.panelNameConst_TM.trialRoadEndPanel)end end)end _B(_M,"_linkTypeClassicsWar",2167)_BT(_M,
"_linkTypeClassicsWarMatchTeamInfo",2715)function _linkTypeClassicsWarShop(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NOTE_152,true)then g.moduleManager.open(g.panelNameConst_TM.classicsWarShopPanel)end end function
_linkTypeTowerShop(a)g.shopManager_TM:openShopById(g.shopConst.SHOP_TYPE_TOWER)end function _linkTypeStatue(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_154,true)then g.moduleManager.open(g.panelNameConst_TM.statuePanel)end end function
_linkTypeStatueCopy(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154,true)then local b=require(
"game.modules.statueCopy.StatueCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(g.sceneNameConst.statueCopyScene,
nil,true)end)end end function _linkTypeBingShu(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155,
true)then g.moduleManager.open(g.panelNameConst_TM.bingShuMainPanel)end end _B(_M,"_linkTypeDevil",1727,
"_linkTypeSoaring",4694,"_linkTypeNationalWar",5885)function _linkTypeJob(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_163,true)then g.moduleManager.open(g.panelNameConst_TM.jobMainPanel)end end function
_linkNewHeroRaffle(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_165,true)then g.alertSuspend:showAlert(
lang("newYear_5"))return end if not g.mainData.actFamousraffleData:actFamousRaffIsOpen()then g.alertSuspend:showAlert(
lang("newYear_5"))return end g.moduleManager.open(g.panelNameConst_TM.rafflePanelNewHero)end function _linkNewSGQD(a)if
g.mainData.activityNewTKCeremonyData:checkIsOpen()then g.moduleManager.open(g.panelNameConst_TM.activityNewTKCeremonyPanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkCollection(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst_TM.NODE_169,true)then g.moduleManager.open(g.panelNameConst_TM.collectionMainPanel)end end function
_linkUnifyWorld(a)if not g.mainData.unifyWorldData:unifyWorldIsOpen()then g.alertSuspend:showAlert(lang("translate_2944"))
return end local b=require("game.modules.unifyWorld.UnifyWorldProxy"):ins()b:checkDataAvialable(function(...)if not g.mainData.unifyWorldData:unifyWorldCanLogin()
then g.moduleManager.open(g.panelNameConst_TM.unifyWorldEndPanel)return end local a=b:getPeriod()if a.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL
or a.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT or a.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then g.moduleManager.open(
g.sceneNameConst.unifyWorldMainScene,"init",true)else g.moduleManager.open(g.panelNameConst_TM.unifyWorldEndPanel)end
end)end _B(_M,"_linkFirstRide",5451)function _linkBagua(a)if not g.mainData.actBaguaData:actBaguaIsOpen()then g.alertSuspend:showAlert(
lang("translate_3076"))return end g.moduleManager.open(g.panelNameConst_TM.actBaguaPanel)end function
_linkActiveCelebration(a)if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then g.alertSuspend:showAlert(
lang("translate_3394"))return end g.moduleManager.open(g.panelNameConst_TM.actActiveCelebrationMainPanel)end function
_linkEquipmentStore(a)if not g.mainData.equipmentStoreData:isFunctionOpenTime()then return end g.moduleManager.open(g.panelNameConst_TM.equipmentStoreMainPanel)
end _BT(_M,"_linkBingo",1100,"_linkDoubleGift",1101)function _linkKingContend(a)if not g.mainData.actKingContendData:isOpen()
then g.alertSuspend:showAlert(lang("ui_1718"))return end g.moduleManager.open(g.panelNameConst_TM.actKingContendPanel)
end function _linkKingContendGift(a)if not g.mainData.actKingContendData:isOpen()then g.alertSuspend:showAlert(lang(
"ui_1718"))return end sendNotification(g.noteConst_TM.NOTE_KC_GO_GIFT)end function _linkHeroesTreasure(a)if not g.mainData.actHeroesTreasureData:isOpen()
then g.alertSuspend:showAlert(lang("translate_3439"))return end g.moduleManager.open(g.panelNameConst_TM.actHeroesTreasurePanel)
end function _linkSixYear(a)if not g.mainData.actSixYearData:isOpen()then g.alertSuspend:showAlert(lang("translate_3440"))
return end g.moduleManager.open(g.panelNameConst_TM.actSixYearMainPanel)end function _linkWorldChampion(a)
EnWorldChampionProxy=require("game.game_TM.modules_TM.worldChampion.EnWorldChampionProxy"):ins()EnWorldChampionProxy:enterPanel()
end function _linkBeauty(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_176,true)then g.moduleManager.open(
g.panelNameConst_TM.beautyMainPanel)end end function _linkBeautyToken(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_191,
true)then g.moduleManager.open(g.panelNameConst_TM.beautyTokenMainPanel)end end function _linkFurnace(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_199,true)then g.moduleManager.open(g.panelNameConst_TM.furnaceMainPanel)end end function
_linkSmallGame(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_200,true)then g.moduleManager.open(
g.panelNameConst_TM.enterViewMainPanel)end end function _linkWebAct(a)if g.mainData.webActivityData:checkIsOpen()then g.moduleManager.open(
g.panelNameConst_TM.webActivityPanel)end end _BT(_M,"_linkTypeCounsellorBag",1114,"_linkTypeCounsellorArmBag",1113)
function _linkTypeQushuiyan(a)g.moduleManager.open(g.panelNameConst_TM.actQushuiyanPanel)end function _linkTMSuperMap(a)
if not g.mainData_TM.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang("translate_4412"))end g.moduleManager.open(
g.panelNameConst_TM.superMapEnterPanel)end function _linkSuperMapBrawl(a)if not g.mainData.legionCrossServerData:getGuildID()
then return g.alertSuspend:showAlert(lang("translate_3578"))end g.moduleManager.open(g.panelNameConst_TM.superMapBrawlEnterPanel)
end function _linkSuperMapScuffle(a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(
lang("translate_3578"))end g.moduleManager.open(g.panelNameConst_TM.superMapScuffleEnterPanel)end function
_linkSuperMapEmper(a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang(
"translate_3578"))end g.moduleManager.open(g.panelNameConst_TM.superMapEmperEnterPanel)end function _linkSuperMapCopy(a)
if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang("translate_3578"))end if g.mainData.superMapCopyData:isOpen(
true)then g.moduleManager.open(g.sceneNameConst.superMapCopyScene,nil,true)end end _BT(_M,"_linkTypeSoulJadeBag",1118)_B(
_M,"_linkTypeSoulStoneBag",2)_BT(_M,"_linkTypeGeneralBook",1147)function _linkTypeHunshiInsideReward(a)if not g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()
then g.alertSuspend:showAlert(lang("ui_1718"))return end local b=g.moduleManager.moduleManagerController local c=b.panelManager
if c:checkHasOpenPanel(g.panelNameConst_TM.activityHunshiRafflePanel)then local d=b:getCurSceneName()local e=c:getAllPanelByCurScene(
d,false)for f=1,2 do if e[f]and e[f]:getName()==g.panelNameConst_TM.activityHunshiRafflePanel then g.moduleManager.open(
g.panelNameConst_TM.activityHunshiRaffleAchievePanel)return end end end g.moduleManager.open(g.panelNameConst_TM.activityHunshiRafflePanel)
end _BT(_M,"_linkTypeHunshiRaffle",7004)function _linkTypeActiveTaskShop(a)local b=g.moduleManager.moduleManagerController
local c=b.panelManager if g.mainData and g.mainData.activeTaskShopData and g.mainData.activeTaskShopData:isFunctionOpen()
then g.moduleManager.open(g.panelNameConst_TM.activeTaskShopMainPanel)else g.alertSuspend:showAlert(lang(
"translate_3754"))end end function _linkTypeActivityRechargeGiftDraw(a)local b=g.moduleManager.moduleManagerController
local c=b.panelManager if g.mainData.activtyRechargeGiftDrawData:isFunctionOpen()then g.network:sendMsg(g.mainData.activtyRechargeGiftDrawData:methodName(),
function(a,b)if a==nil or a=="team id error"then g.alertSuspend:showAlert(lang("translate_3827"))else g.mainData.activtyRechargeGiftDrawData:parseData(
a)g.moduleManager.open(g.panelNameConst_TM.activityRechargeGiftDrawMainPanel)end end,{})else g.alertSuspend:showAlert(
lang("translate_3755"))end end function _linkTypeActivityHunshixilianAct(a)if g.mainData.activityHunshixilianActData:isFunctionOpen()
then g.network:sendMsg(g.mainData.activityHunshixilianActData:methodName(),function(a,b)g.mainData.activityHunshixilianActData:parseData(
a)if g.mainData.activityHunshixilianActData:checkErrorStr(a)then g.moduleManager.open(g.panelNameConst_TM.activityHunshixilianActMainPanel)
end end,{})else g.alertSuspend:showAlert(lang("ui_1718"))sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end end _BT(_M,"_linkTypeActivityHolidayCard",1103,"_linkTypeActivityEightYears",1102)function _linkTypeCleanBattleBoss(
a)if not g.mainData_TM.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang("translate_4412"))end
if not g.mainData_TM.cleanBattleBossData:isOpen(true)then return end local b=require(
"game.game_TM.modules_TM.clanBattleBoss.CleanBattleBossProxy"):ins()b:getInfo(function(a)if a then g.moduleManager.open(
g.panelNameConst_TM.cleanBattleBossPanel)end end)end function _linkTypeCleanBattle(a)if not g.mainData.legionCrossServerData:getGuildID()
then return g.alertSuspend:showAlert(lang("translate_3578"))end if not g.mainData.cleanBattleData:isOpen()then return g.alertSuspend:showAlert(
lang("ui_1718"))end g.moduleManager.open(g.panelNameConst_TM.cleanBattlePanel)end function _linkTypeLegionCSFreight(a)if
not g.mainData.legionCrossFreightData:isFunctionOpen()then return end g.moduleManager.open(g.sceneNameConst_TM.legionCrossFreightScene,{},
true)end function _linkTypeLegionCSFreightBuy(a)if not g.mainData.legionCrossFreightData:isFunctionOpen()then return end
g.moduleManager.open(g.sceneNameConst_TM.legionCrossFreightScene,{["next"]="showBuyPanel"},true)end function
_linkTypeActivitySecretPass(a)if g.mainData.activitySecretPassData:isFunctionOpen()then g.network:sendMsg(g.mainData.activitySecretPassData:methodName(),
function(a,b)g.mainData.activitySecretPassData:parseData(a)if g.mainData.activitySecretPassData:checkErrorStr(a)then g.moduleManager.open(
g.panelNameConst_TM.activitySecretPassMainPanel)end end,{})else g.alertSuspend:showAlert(lang("ui_1718"))
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)end end function _linkTypeBeastTemple(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_243,true)then g.moduleManager.open(g.panelNameConst_TM.beastTempleMainPanel)end end function
_linkTypeActivityFantasyTreasure(a)if g.mainData.activityFantasyTreasureData:isFunctionOpen()then g.moduleManager.open(g.panelNameConst_TM.activityFantasyTreasureMainPanel)
else g.alertSuspend:showAlert(lang("ui_1718"))Logger.showTrace("梦想宝藏：活动未开启")end end _BT(_M,
"_linkTypeLegionCrossFreightBuy",1154)function _linkTypeTMArena(a)g.network:sendMsg(g.mainData_TM.tmArenaData:methodName(),
function(a,b)if a.err~='ok'then if a.err=='regroup'then g.alertSuspend:showAlert(lang("translate_4434"))elseif a.err==
'close'then g.alertSuspend:showAlert(lang("translate_4309"))elseif a.err=='no team'then g.alertSuspend:showAlert(lang(
"translate_4310"))end else g.mainData_TM.tmArenaData:parseData(a)g.moduleManager.open(g.panelNameConst_TM.tmArenaPanel)
end end,{})end function _linkTreasureBox(a)g.moduleManager.open(g.panelNameConst_TM.treasureBoxPanel)end function
_linkTreasure(a)g.moduleManager.open(g.panelNameConst_TM.treasurePanel)end function _linkTreasureShop(a)g.shopManager_TM:openShopById(
g.shopConst_TM.SHOP_TYPE_TREASURE)end function _linkTraderShop(a)g.moduleManager.open(g.panelNameConst_TM.traderShopPanel,
nil,true)end function _linkTMPloyGift(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_258,true)
then g.moduleManager.open(g.panelNameConst_TM.ployGiftRechargePanel)end end function _linkTMAD(a)g.moduleManager.open(g.panelNameConst_TM.timeMachineAdPanel)
end _BT(_M,"_linkTypePloyMain",1167,"_linkTypeGreatSeal",3828)function _initData(a)a._linkMap={}a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_5]=a._linkType5 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_6]=a._linkType6 a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_COPY]=a._linkTypeCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COPY_CHAPTER]=a._linkTypeCopyChapter
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COPY_ID]=a._linkTypeCopyId a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COPY_FIRST_NOT_FULL_STAR]
=a._linkTypeCopyFirstNotFullStar a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ELITE_CHAPTER_SELECT]=a._linkTypeEliteCopyChapterSelect
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ELITE_COPY]=a._linkTypeEliteCopyId a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ARENA]
=a._linkTypeArena a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLD_BOSS]=a._linkTypeWorldBoss a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_MONSTER]=a._linkTypeMonster a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOWER]=a._linkTypeTower
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TRADE]=a._linkTypeTrade a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO]=a._linkTypeHero
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_STRONGTH]=a._linkTypeHeroStrongth a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_PROGRESS]
=a._linkTypeHeroProgress a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_DEVELOP]=a._linkTypeHeroDevelop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HERO_SWORN]=a._linkTypeHeroSworn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DAYTASK]=a._linkTypeDaytask
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACHIEVEMENT]=a._linkTypeAchievement a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CELEBRITY]
=a._linkTypeCelebrity a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HANDBOOK]=a._linkTypeHandbook a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HANDBOOK_ID]=a._linkTypeHandbookId a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BAG]=a._linkTypeBag
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ITEM_BAG]=a._linkTypeItemBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BAG_END]
=a._linkTypeBagEnd a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEVY]=a._linkTypeLevy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_AFFAIRE]
=a._linkTypeAffaire a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PLUNDER]=a._linkTypePlunder a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_DRINK]=a._linkTypeDrink a._linkMap[LinkTargetTypeConst.TARGET_TYPE_POSITION]=a._linkTypePosition
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REFINERY]=a._linkTypeRefinery a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REBORN]
=a._linkTypeReborn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SMITHY_FORGE]=a._linkTypeSmithyForge a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BUILDING_LIST]=a._linkTypeBuildingList a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOWN]=
a._linkTypeTown a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAINBASE_LEVY]=a._linkTypeMainbaseLevy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_MAINBASE_AFFAIR]=a._linkTypeMainbaseAffair a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORKSHOP_MAKE]
=a._linkTypeWorkshopMake a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGION_JOIN]=a._linkTypeLegionJoin a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGION_2]=a._linkTypeLegion2 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGION_4]=a._linkTypeLegion4
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIND_NPC]=a._linkTypeFindNpc a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SHOP]
=a._linkTypeShop a._linkMap[LinkTargetTypeConst.TARGET_TYPE_EQUIP_STRONG]=a._linkTypeEquipStrong a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_EQUIP_ADVANCE]=a._linkTypeEquipAdvance a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RAFFLE]
=a._linkTypeRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CAMPAIGN]=a._linkTypeCampaign a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_FORMATION]=a._linkTypeFormation a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SHOP_SELECT]=
a._linkTypeShopSelect a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RECHARGE]=a._linkTypeRecharge a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_FRIEND]=a._linkTypeFriend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_EQUIP_BAG]=a._linkTypeEquipBag
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_BAG]=a._linkTypeHeroBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY]
=a._linkTypeActivity a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REWARD]=a._linkTypeReward a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ASTROLABE]
=a._linkTypeAstrolabe a._linkMap[LinkTargetTypeConst.TARGET_TYPE_7DAY_ACTIVITY]=a._linkType7dayActivity a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ROB_TREASURE]=a._linkTypeRobTreasure a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_BOX]
=a._linkTypeActivityBox a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_GROWTH]=a._linkTypeActivithGrowth a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_DAILY_COPY]=a._linkTypeDailyCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAIN_SCENE]=
a._linkTypeMainScene a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RANKLIST]=a._linkTypeRankList a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_RANKLIST_BY_ID]=a._linkTypeRankListById a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MINE]
=a._linkTypeMine a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAIL]=a._linkTypeMail a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CHAT]
=a._linkTypeChat a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGION_SCENE]=a._linkTypeLegionScene a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ONLINE_REWARD]=a._linkTypeOnlineReward a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DISCOVER]
=a._linkTypeDiscover a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ONLINEREWARD1]=a._linkTypeOnlineReward1 a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ONLINEREWARD2]=a._linkTypeOnlineReward2 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ONLINEREWARD3]
=a._linkTypeOnlineReward3 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FC_ACTIVITY]=a._linkTypeFcActivity a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_TREASURE_COMPOSE]=a._linkTypeTreasureCompose a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TREASURE_BAG]
=a._linkTypeTreasureBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_AWAKE_TREASURE_BAG]=a._linkTypeAwakeTreasureBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_OPEN_BOX]=a._linkTypeOpenBox a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FORMATION_RECOMMEND]
=a._linkTypeFormationReccomend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LIMIT_LV_GIFT]=a._linkTypeLimitLvGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_COPY_SELECT]=a._linkTypeCopySelectPanel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GM]=a._linkTypeGM
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIEND_BOSS]=a._linkTypeFiendBoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REBEL]
=a._linkTypeRebel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_JIANGXIN]=a._linkTypeJiangxin a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BUYCOIN]=a._linkTypeBuyCoin a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FCSTRENGTHEN]=a._linkTypeFcStrengthen
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_OPENFUNC]=a._linkTypeOpenFunc a._linkMap[LinkTargetTypeConst.TARGET_TYPE_7DAY_ACTIVITY_2]
=a._linkType7dayActivity2 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIRST_GIFT]=a._linkTypeFirstGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SWAP]=a._linkTypeSwap a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RAFFLE_VIP]=a._linkTypeRaffleVip
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DEL_FEEDBACK]=a._linkTypeDelFeedback a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACT_STAR]
=a._linkTypeActStar a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAMMON]=a._linkTypeMammon a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BOSS]
=a._linkTypeBoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SPIRIT_BAG]=a._linkTypeSpiritBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_PREY_SPIRIT]=a._linkTypePreySpirit a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_ACTIVITY_PANEL]
=a._linkTypeFestivalActivityPanel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_ACTIVITY_PANEL_2]=a._linkTypeFestivalActivity2Panel
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_ACTIVITY_PANEL_3]=a._linkTypeFestivalActivity3Panel a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_GUILD_COPY_SELECT]=a._linkTypeGuildCopySelect a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GUILD_BATTLE_MAP_SCENE]
=a._linkTypeGuildBattleMapScene a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ARENACS]=a._linkTypeArenaCS a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_PET_BAG]=a._linkTypePetBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PASS_CITY]=a._linkTypePassCity
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_INNER_BROWSER]=a._linkTypeInnerBrowser a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SWAP_COUNTRY]
=a._linkTypeSwapCountry a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NEW_YEAR_ACT]=a._linkTypeNewYearAct a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_WORLD_TEAM]=a._linkTypeWorldTeam a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLD_TEAM_INVITE]
=a._linkTypeWorldTeamInvite a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIND_BACK]=a._linkTypeFindBack a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SIGNIN_FESTIVAL]=a._linkTypeSigninFestival a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RAFFLE_VIP_RED]
=a._linkTypeRaffleVipRed a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PET_BOOK]=a._linkTypePetBook a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACT_RETURN]=a._linkTypeActReturn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_RED_BAG]
=a._linkTypeFestivalRedBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GIVE_GOLD]=a._linkTypeGiveGold a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_YUANXIAO]=a._linkTypeActivityYuanxiao a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_VALENTINE]
=a._linkTypeActivityValentine a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_ARMRECUITFESTIVAL]=a._linkTypeActivityArmRecuit
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CROSS_BATTLE]=a._linkTypeCrossBattle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLD_SOLO]
=a._linkTypeWorldSolo a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MINE_CS]=a._linkTypeMineCs a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BIND_PHONE]=a._linkTypeBindPhone a._linkMap[LinkTargetTypeConst.TARGET_TYPE_USER_CENTER]
=a._linkTypeUserCenter a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_BACK]=a._linkTypeActivityBack a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_GOD_ARM]=a._linkTypeGodArm a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_BAG]=a._linkTypeGodArmBag
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_COPY]=a._linkTypeGodArmCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_45]
=a._linkTypeActivity45 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_RAFFLE]=a._linkTypeGodArmRaffle a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_RAFFLE_REVIEW]=a._linkTypeRaffleReview a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_BOOK]
=a._linkTypeGodArmBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SWAP_RED]=a._linkTypeSwapRed a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_MAIN_HAND_BOOK]=a._linkTypeMainHandBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FASHION_BOOK]
=a._linkTypeFashionBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_AWAKE_COPY]=a._linkTypeAwakeCopy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_AWAKE_COPY_MYINVITE]=a._linkTypeAwakeCopyMyinvite a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOP_KING]
=a._linkTypeTopKing a._linkMap[LinkTargetTypeConst.TARGET_TYPE_JOSS]=a._linkTypeJoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOPKING_MATCH]
=a._linkTopkingMatch a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ANIMAL_BAG]=a._linkTypeGodAnimalBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_GOD_ANIMAL_TOWER]=a._linkTypeGodAnimalTower a._linkMap[LinkTargetTypeConst.TARGET_TYPE_KING_ROAD_SELECT]
=a._linkKingRoadSelect a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CHICKEN]=a._linkKingChicken a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_STAR_SOUL]=a._linkStarSoul a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ROB_GRAIN]=a._linkRobGrain
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACT_POWER_WHEEL]=a._linkActPowerWheel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PLAYER_TITLE]
=a._linkPlayerTitle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND_SHOP]=a._linkHeroLegendShop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND_RAFFLE]=a._linkHeroLegendRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND]
=a._linkHeroLegend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND_COPY]=a._linkHeroLegendCopy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_HAPPYLOTTERY]=a._linkTypeActivityHappyLottery a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSSBATTLE]
=a._linkLegionCrossBattle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BROCHURE_COPY]=a._linkBrochureCopy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BROCHURE_BAG]=a._linkBrochureBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MILLIONQUIZ]
=a._linkMillionQuiz a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BROCHURE_UPGRADE]=a._linkBrochureUpgrade a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_MERGE]=a._linkTypeActivityMerge a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_LOGIN_REWARD_RETURN]
=a._linkTypeActivityLoginRewardReturn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HUNTDEER]=a._linkTypeHuntDeer a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HALIDOM_SYS]=a._linkTypeHalidomSys a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GEM_BAG]=a._linkTypeGemBag
a._linkMap[LinkTargetTypeConst.TARGET_SOUL_GENERAL]=a._linkTypeSoulGeneral a._linkMap[LinkTargetTypeConst.TARGET_TYPE_7DAY_ACTIVITY_3]
=a._linkType7dayActivity3 a._linkMap[LinkTargetTypeConst.TARGET_HERO_DRESS_BOOK]=a._linkTypeHeroDressBook a._linkMap[
LinkTargetTypeConst.TARGET_HERO_GOLD_TASK]=a._linkTypeHeroGoldTask a._linkMap[LinkTargetTypeConst.TARGET_BABEL_TOWER]=a._linkTypeBabelTower
a._linkMap[LinkTargetTypeConst.TARGET_3K_CELEBRATION]=a._linkTypeAct3kCelebration a._linkMap[LinkTargetTypeConst.TARGET_DISCOVER_ELITE]
=a._linkTypeDiscoverElite a._linkMap[LinkTargetTypeConst.TARGET_TEAM_BATTLE_CS]=a._linkTypeTeamBattleCS a._linkMap[
LinkTargetTypeConst.TARGET_TEAM_BATTLE_CS_INVITE]=a._linkTypeTeamBattleCSInvite a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_CEREMONY]
=a._linkTypeFestivalCeremony a._linkMap[LinkTargetTypeConst.TARGET_PILL_COPY]=a._linkTypePillCopy a._linkMap[
LinkTargetTypeConst.TARGET_ACT_MONSTER_NIAN]=a._linkTypeActMonsterNian a._linkMap[LinkTargetTypeConst.TARGET_TWINS_BATTLE]
=a._linkTwinsBattle a._linkMap[LinkTargetTypeConst.TARGET_BINGFU]=a._linkTypeBingFu a._linkMap[LinkTargetTypeConst.TARGET_TWINS_BATTLE_INVITE]
=a._linkTwinsBattleInvite a._linkMap[LinkTargetTypeConst.TARGET_TK_CEREMONY]=a._linkTKCeremony a._linkMap[
LinkTargetTypeConst.TARGET_JOINTSKILL_COPY]=a._linkTypeJointSkillCopy a._linkMap[LinkTargetTypeConst.TARGET_JOINT_SKILL]
=a._linkTypeJointSkill a._linkMap[LinkTargetTypeConst.TARGET_FIREWORK]=a._linkFirework a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GAME_ASSISTANT]
=a._linkGameAssistant a._linkMap[LinkTargetTypeConst.TARGET_ROYAL_CITY]=a._linkTypRoyalCity a._linkMap[
LinkTargetTypeConst.TARGET_CAKE]=a._linkCake a._linkMap[LinkTargetTypeConst.TARGET_CHICKEN_CITY]=a._linkTypChickenCity a._linkMap[
LinkTargetTypeConst.TARGET_DARK_GOLD_COPY]=a._linkTypeDarkGoldCopy a._linkMap[LinkTargetTypeConst.TARGET_CONTEST]=a._linkTypeContst
a._linkMap[LinkTargetTypeConst.ACTIVITY_COUPLETS]=a._linkTypeActivityCouplets a._linkMap[LinkTargetTypeConst.ACTIVITY_SURVEY]
=a._linkTypeActivitySurvey a._linkMap[LinkTargetTypeConst.ACTIVITY_SAVE_GOLD]=a._linkSaveGold a._linkMap[
LinkTargetTypeConst.TARGET_LANTERNRIDDLES]=a._linkTypeActLanternRiddles a._linkMap[LinkTargetTypeConst.TARGET_CHESS]=a._linkTypeChess
a._linkMap[LinkTargetTypeConst.TARGET_TRIALROAD]=a._linkTypeTrialRoad a._linkMap[LinkTargetTypeConst.TARGET_CLASSICS_WAR]
=a._linkTypeClassicsWar a._linkMap[LinkTargetTypeConst.TARGET_CLASSICSWAR_TEAMMATCHINFO]=a._linkTypeClassicsWarMatchTeamInfo
a._linkMap[LinkTargetTypeConst.TARGET_DOTA_PURGATORY]=a._linkDotaPurgatory a._linkMap[LinkTargetTypeConst.TARGET_CLASSIICS_SHOP]
=a._linkTypeClassicsWarShop a._linkMap[LinkTargetTypeConst.TARGET_STATUE]=a._linkTypeStatue a._linkMap[
LinkTargetTypeConst.TARGET_ACTIVITY_4YEAR]=a._linkTypeActivity4Year a._linkMap[LinkTargetTypeConst.TARGET_STATUE_COPY]=a._linkTypeStatueCopy
a._linkMap[LinkTargetTypeConst.TARGET_BINGSHU]=a._linkTypeBingShu a._linkMap[LinkTargetTypeConst.TARGET_ACT_FORWARD_PURCHASE]
=a._linkTypeActForwardPurchase a._linkMap[LinkTargetTypeConst.TARGET_DEVILCOYP]=a._linkTypeDevil a._linkMap[
LinkTargetTypeConst.TARGET_SOARINGCOYP]=a._linkTypeSoaring a._linkMap[LinkTargetTypeConst.TARGET_GOD_ANIMAL_EXPLORE]=a._linkTypeGodAnimalExplore
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NATIONAL_WAR]=a._linkTypeNationalWar a._linkMap[LinkTargetTypeConst.TARGET_TYPE_JOB]
=a._linkTypeJob a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NEW_HERO]=a._linkNewHeroRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NEW_SGQD]
=a._linkNewSGQD a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COLLECTION]=a._linkCollection a._linkMap[LinkTargetTypeConst.TARGET_TYPE_UNIFYWORLD]
=a._linkUnifyWorld a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BEAUTY]=a._linkBeauty a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BEAUTY_TOKEN]
=a._linkBeautyToken a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BINGO]=a._linkBingo a._linkMap[LinkTargetTypeConst.TARGET_TYPE_EQUIPMENT_STORE]
=a._linkEquipmentStore a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BAGUA]=a._linkBagua a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIRST_RIDE]
=a._linkFirstRide a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DOUBLE_GIFT]=a._linkDoubleGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVE_CELEBRATION]=a._linkActiveCelebration a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROESTREASURE]
=a._linkHeroesTreasure a._linkMap[LinkTargetTypeConst.TARGET_TYPE_YANWU_BAG]=a._linkTypeYanWuBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVE_SIXYEAR]=a._linkSixYear a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FURNACE]=a._linkFurnace
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_XIUXIAN]=a._linkSmallGame a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WEBACT]=
a._linkWebAct a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COUNSELLOR_BAG]=a._linkTypeCounsellorBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_COUNSELLOR_ARM_BAG]=a._linkTypeCounsellorArmBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_KINGCONTEND]
=a._linkKingContend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_KINGCONTEND_GIFT]=a._linkKingContendGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_QUSHUIYAN]=a._linkTypeQushuiyan a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_BRAWL]
=a._linkSuperMapBrawl a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_SCUFFLE]=a._linkSuperMapScuffle a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_EMPER]=a._linkSuperMapEmper a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_COPY]
=a._linkSuperMapCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SOUL_STONE_BAG]=a._linkTypeSoulStoneBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGION_CROSS_SERVER]=a._linkTypeLegionCrossServer a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HUNSHI_INSIDE_REWARD]
=a._linkTypeHunshiInsideReward a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DAILY_FUNDRAW]=a._linkTypeDailyFundraw a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HUNSHI_RAFFLE]=a._linkTypeHunshiRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DAILY_GIFTBAG]
=a._linkTypeDailyGiftBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVE_TASK_SHOP]=a._linkTypeActiveTaskShop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_RECHARGE_GIFT_DRAW]=a._linkTypeActivityRechargeGiftDraw a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_HUNSHIXILIAN_ACT]=a._linkTypeActivityHunshixilianAct a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_CLEANBATTLE]=a._linkTypeCleanBattle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GENERAL_BOOK]
=a._linkTypeGeneralBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSS_FREIGHT]=a._linkTypeLegionCSFreight a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSS_FREIGHT_BUY]=a._linkTypeLegionCSFreightBuy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SOUL_JADE_BAG]
=a._linkTypeSoulJadeBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_SECRET_PASS]=a._linkTypeActivitySecretPass a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_EIGHTYEARS]=a._linkTypeActivityEightYears a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BEAST_TEMPLE]
=a._linkTypeBeastTemple a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_FANTASY_TREASURE]=a._linkTypeActivityFantasyTreasure
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_HOLIDAYCARD]=a._linkTypeActivityHolidayCard a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_PLOY_MAIN]=a._linkTypePloyMain a._linkMap[LinkTargetTypeConst.TARGET_GREAT_SEAL]=a._linkTypeGreatSeal
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TM_ARENA]=a._linkTypeTMArena a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLDCHAMPION]
=a._linkWorldChampion a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TIMEMACHINE_SHOP]=a._linkTypeTowerShop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_TM_TRADERSHOP]=a._linkTraderShop a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TM_KAIBAOXIANG]
=a._linkTreasureBox a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TM_TREASURE]=a._linkTreasure a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_TM_TREASURE_SHOP]=a._linkTreasureShop a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TM_LEGION_BOSS]
=a._linkTypeCleanBattleBoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TM_SUPERMAP]=a._linkTMSuperMap a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_TM_PLOYGIFT]=a._linkTMPloyGift a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TM_AD]=a._linkTMAD
a._tmAllowedTargets={[LinkTargetTypeConst.TARGET_TYPE_5]=true,[LinkTargetTypeConst.TARGET_TYPE_6]=true,[
LinkTargetTypeConst.TARGET_TYPE_COPY]=true,[LinkTargetTypeConst.TARGET_TYPE_COPY_CHAPTER]=true,[LinkTargetTypeConst.TARGET_TYPE_COPY_ID]
=true,[LinkTargetTypeConst.TARGET_TYPE_COPY_FIRST_NOT_FULL_STAR]=true,[LinkTargetTypeConst.TARGET_TYPE_ELITE_CHAPTER_SELECT]
=true,[LinkTargetTypeConst.TARGET_TYPE_ELITE_COPY]=true,[LinkTargetTypeConst.TARGET_TYPE_DAILY_COPY]=true,[
LinkTargetTypeConst.TARGET_TYPE_COPY_SELECT]=true,[LinkTargetTypeConst.TARGET_TYPE_TOWER]=true,[LinkTargetTypeConst.TARGET_DOTA_PURGATORY]
=true,[LinkTargetTypeConst.TARGET_TYPE_HERO]=true,[LinkTargetTypeConst.TARGET_TYPE_HERO_PROGRESS]=true,[
LinkTargetTypeConst.TARGET_TYPE_DAYTASK]=true,[LinkTargetTypeConst.TARGET_TYPE_BAG]=true,[LinkTargetTypeConst.TARGET_TYPE_ITEM_BAG]
=true,[LinkTargetTypeConst.TARGET_TYPE_EQUIP_BAG]=true,[LinkTargetTypeConst.TARGET_TYPE_HERO_BAG]=true,[
LinkTargetTypeConst.TARGET_TYPE_TREASURE_BAG]=true,[LinkTargetTypeConst.TARGET_TYPE_AWAKE_TREASURE_BAG]=true,[
LinkTargetTypeConst.TARGET_TYPE_PET_BAG]=true,[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_BAG]=true,[LinkTargetTypeConst.TARGET_TYPE_REFINERY]
=true,[LinkTargetTypeConst.TARGET_TYPE_TREASURE_COMPOSE]=true,[LinkTargetTypeConst.TARGET_TYPE_FORMATION]=true,[
LinkTargetTypeConst.TARGET_TYPE_JIANGXIN]=true,[LinkTargetTypeConst.TARGET_TYPE_FIND_NPC]=true,[LinkTargetTypeConst.TARGET_TYPE_SHOP]
=true,[LinkTargetTypeConst.TARGET_TYPE_SHOP_SELECT]=true,[LinkTargetTypeConst.TARGET_TYPE_CAMPAIGN]=true,[
LinkTargetTypeConst.TARGET_TYPE_FRIEND]=true,[LinkTargetTypeConst.TARGET_TYPE_ASTROLABE]=true,[LinkTargetTypeConst.TARGET_TYPE_MAIN_SCENE]
=true,[LinkTargetTypeConst.TARGET_TYPE_RANKLIST]=true,[LinkTargetTypeConst.TARGET_TYPE_RANKLIST_BY_ID]=true,[
LinkTargetTypeConst.TARGET_TYPE_PLAYER_TITLE]=true,[LinkTargetTypeConst.TARGET_TYPE_COLLECTION]=true,[
LinkTargetTypeConst.TARGET_TYPE_PLOY_MAIN]=true,[LinkTargetTypeConst.TARGET_GREAT_SEAL]=true,[LinkTargetTypeConst.TARGET_TYPE_FASHION_BOOK]
=true,[LinkTargetTypeConst.TARGET_TYPE_LEGION_CROSS_SERVER]=true,[LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSS_FREIGHT]=
true,[LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSS_FREIGHT_BUY]=true,[LinkTargetTypeConst.TARGET_TYPE_TM_ARENA]=true,[
LinkTargetTypeConst.TARGET_TYPE_WORLDCHAMPION]=true,[LinkTargetTypeConst.TARGET_TYPE_TIMEMACHINE_SHOP]=true,[
LinkTargetTypeConst.TARGET_TYPE_TM_TRADERSHOP]=true,[LinkTargetTypeConst.TARGET_TYPE_TM_KAIBAOXIANG]=true,[
LinkTargetTypeConst.TARGET_TYPE_TM_TREASURE]=true,[LinkTargetTypeConst.TARGET_TYPE_TM_TREASURE_SHOP]=true,[
LinkTargetTypeConst.TARGET_TYPE_TM_LEGION_BOSS]=true,[LinkTargetTypeConst.TARGET_TYPE_TM_SUPERMAP]=true,[
LinkTargetTypeConst.TARGET_TYPE_TM_PLOYGIFT]=true,[LinkTargetTypeConst.TARGET_TYPE_TM_AD]=true,}end function
_blockMainlineTarget(a)if g and g.alertSuspend then g.alertSuspend:showAlert(lang("openfunc_1"))end return false end
function link(a,b,c,d)if not b then return false end if not(a._tmAllowedTargets and a._tmAllowedTargets[b])then return a:_blockMainlineTarget()
end local e=a._linkMap and a._linkMap[b]if not e then return a:_blockMainlineTarget()end e(a,c,d)if b~=
LinkTargetTypeConst.TARGET_TYPE_ARENA and d then d()end return true end function linkById(a,b,c,d)if b==nil then return
false end local e=LinkTargetTypeConst.TARGET_TYPE_IDS[tonumber(b)or b]if e==nil then return a:_blockMainlineTarget()end
return a:link(e,c,d)end function gotoTarget(a,b,c,d)if type(b)=="number"or tonumber(b)~=nil then return a:linkById(
tonumber(b)or b,c,d)end return a:link(b,c,d)end _B(_M,"getLinkType",1259,"getFindNpcType",38)end)_R(
"game/game_TM/manager_TM/MainRedPointManager",function(...)module(...,seeall("game.manager.MainRedPointManager"),_PS)
_isTM=true _ins=nil _M=getfenv(1)_B(_M,"ins",4937)function onBagChange(a)g.mainData_TM.ployData:checkRedPoint()g.mainData_TM.collectionData:checkRedPoint()
g.mainData_TM.greatSealData:checkRedPoint(true)end end)_R("game/game_TM/manager_TM/ModuleManagerProxy",function()return
function(...)module(...,seeall("lib.Class"),package.seeall)local TMContext=require("core.TMContext")_ins=nil function
ins(self)_ins=_ins or self:new()return _ins end function ctor(self)self.moduleManager=g.moduleManager self._moduleMap=setmetatable({},{__newindex=function(t,k,v)if k~=nil then rawset(t,k,v)end end})
self._conflicMap={}self:_initTMConfig()end function _initTMConfig(self)local moduleMap=self._moduleMap moduleMap[g.sceneNameConst_TM.mainScene]
={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst_TM.formationScene]={
openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst_TM.formationSceneOther]={
openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.userInfoPanel]={openMode
=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.quickenPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.userChangeNamePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.selectHeroPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.traderShopPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.traderShopBuyTipsPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.treasureBoxPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.campaignPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.tmArenaPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.tmArenaExitPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.tmArenaChallengePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.tmArenaPracticePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.tmArenaRankPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionGetMainPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.worldChampionFightBasePanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.worldChampionGet32Panel]={openMode
=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.worldChampionEndPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.worldChampionEndPanel_Show]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionHuiGuPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionZhuWeiPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.worldChampionZhanjiPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionPreRewardTMViewPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionZhuWeiPreRewardPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.worldChampionPreViewFashionPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionPreViewFashionBeforePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.worldChampionPlayerInfoPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.contestReportPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.astrolabePanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.astrolabeHelpPanel]={openMode=
self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.astrolabeAllStarLightenPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.astrolabeOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.astrolabeHeroAdvanceOkPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.playerTitlePanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.playerTitleGetPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.playerTitleFilterPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroTitleGetPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroTitleFilterPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroTitleInfoPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.userInfoPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.bagWareHousePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagAwakePanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagItemPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.bagArmPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.bagTreasurePanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagSoulPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagSoulFragmentSweepPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagSoulFragmentSweepConfirmPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.bagItemChoosePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagItemBatchUsePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagArmTipPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.bagAwakeTipPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroFragmentTips]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.heroInfoTips]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.armInfoPopPanel]={openMode=self.moduleManager.openPanel,isFullScreen=
true}moduleMap[g.panelNameConst_TM.itemInfoPopPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.awakePopPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagFragmentSellPanel]={openMode=
self.moduleManager.openPanel,switchNode=g.openSwitchConst.NODE_32}moduleMap[g.panelNameConst_TM.bagSellChoosePanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagSellChoosePanel2]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.bagFullTip]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.itemChooseTips]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.itemChooseTips2]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.itemPreviewTips]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagFragmentCompose]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagSpiritPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.spiritPopPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true,
switchNode=g.openSwitchConst.NODE_68}moduleMap[g.panelNameConst_TM.bagPetPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.petInfoTips]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.petFragmentTips]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godAnimalPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godAnimalFragmentPanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagGodPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.godPopPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.godFragmentPopPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagGodAnimalPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagHeroLegendPanel]={openMode=
self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.bagBrochurePanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureExtMainPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureFragmentTips]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureInfoTips]={openMode=self.moduleManager.openPanel,isFullScreen=
true}moduleMap[g.panelNameConst_TM.brochureMaterialPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureQuickStrengthPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureAdvanceOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.brochureStrengthOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureColorGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureColorGoldAttrPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureColorGoldGiftPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureColorGoldGiftDetailPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.brochureColorGoldRoutePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureColorGoldNewArmPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureTrayGoldPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureTrayGoldAttrPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.brochureTrayGoldGiftPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.brochureTrayGoldGiftDetailPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureTrayGoldRoutePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureTrayGoldNewArmPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.brochureTrayGoldChangeRoutePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureDarkGoldPanel]={openMode
=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.brochureGoldShowPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.brochureGoldAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureGoldOkPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.brochureDarkGoldAttrPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godAnimalBookAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroDressBookAttrPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroDressBookGiftPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.petBookPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.petBookAttrPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.petBookStarUpPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.petBookStarPreviewPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.petBookStarUpSuccessPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.petBookUnlockGiftPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.petBookResetPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.petGoldPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.petGoldAttrPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmBookAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmBookStarUpPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmBookStarPreviewPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmBookStarUpSuccessPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmBookUnlockGiftPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmBookResetPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.spiritBookPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.spiritBookAttrPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.spiritBookStarUpPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.spiritBookStarPreviewPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.spiritBookStarUpSuccessPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.spiritBookUnlockGiftPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.spiritBookResetPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagGuidePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.collectionAttrDetailPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.collectionMainPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionMainOtherPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionFashionPanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionGodAnimalPanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionGodArmPanel]={openMode=
self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionFashionExPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionHalidomPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionDetailPanel]={openMode=self.moduleManager.openPanel}moduleMap[
g.panelNameConst_TM.collectionDetail2]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.collectionPierrePanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.collectionPloyPanel]={openMode=
self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.formationHeroDetail]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.formationDetailViewEquipPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.formationDetailViewTrainPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationHeroDetailAttr]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationHeroChoose]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.formationPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroProgressOk]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationOtherHeroDetail]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.formationHeroCareer]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationHeroUnion]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroUnionEncouragePanel]={openMode=self.moduleManager.openPanel,
switchNode=g.openSwitchConst.NODE_99}moduleMap[g.panelNameConst_TM.heroUnionOtherEncouragePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroConditionUnionPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroStarAttrPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroEvaluate]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroEvaluateInput]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godAnimalChoosePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armSelect]={openMode=self.moduleManager.openPanel,
switchNode=g.openSwitchConst.NODE_3}moduleMap[g.panelNameConst_TM.armDetail]={openMode=self.moduleManager.openPanel,
switchNode=g.openSwitchConst.NODE_3}moduleMap[g.panelNameConst_TM.armExtMain]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.armOpenMasterOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.baoWuMaterial]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.baoWuQuickStrengthPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armMaster]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armMasterOk]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.awakeArmAdvance]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.awakeArmAdvanceOk]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armUnlockGiftOkPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.awakeExchange]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.awakeAdvanceTip]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmMainPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godArmWashAttrResultPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmUpgradeOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.sceneNameConst_TM.normalFightScene]={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true,
notLeaveBarrage=true}moduleMap[g.panelNameConst_TM.copySelectPanel]={openMode=self.moduleManager.openPanel,isFullScreen=
true,notLeaveBarrage=true}moduleMap[g.panelNameConst_TM.dailyCopyPanel]={openMode=self.moduleManager.openPanel}moduleMap[
g.panelNameConst_TM.dailyCopyUnlockPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.copyDailyFightScene]
={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.panelNameConst_TM.dailyCopySelectPanel]
={openMode=self.moduleManager.openPanel,switchNode=g.openSwitchConst.NODE_27}moduleMap[g.panelNameConst_TM.copyEnterPanel]
={openMode=self.moduleManager.openPanel,notLeaveBarrage=true}moduleMap[g.panelNameConst_TM.copyEndGetStarPanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.copyPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true,notLeaveBarrage=true}moduleMap[g.panelNameConst_TM.copyStarRewardPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.copyChapterFirstInPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyChangeSceneEffectPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyInfo]={openMode=self.moduleManager.openPanel,
isFullScreen=true,notLeaveBarrage=true}moduleMap[g.panelNameConst_TM.copyEndGetFragmentPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.copyBoxRewardPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyPointBoxRewardPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copySweepPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.copyOneKeySweepPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyOneKeySweepConfigPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copySuccessPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.copyFailPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyPassPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dailyCopySweepPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.copyFresherRewardPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.statisticsPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyOneKeyPassPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.sceneNameConst_TM.dotaScene]={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst_TM.dotaFightScene]
={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.dotaElitePanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaEliteQuickBuyPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.dotaRegroupTips]={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.dotaEliteFightScene]
={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.dotaBoxRewardPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaSweepPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.dotaBoxPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaSweepTestPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaEliteFirstRewardPanel]={openMode=self.moduleManager.popupPanel}
moduleMap[g.panelNameConst_TM.dotaEliteSweepChooseNumPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaEliteSweepPanel]
={openMode=self.moduleManager.popupPanel}moduleMap[g.panelNameConst_TM.dotaQuickSweepPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.dotaPurgatoryPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaPurgatoryQuickBuyPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.dotaPurgatorySweepChooseNumPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.dotaPurgatorySweepPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.dotaPurgatoryFightScene]
={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.dotaRankPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.towerShopPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.towerShopBuyPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.ranklistPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.shopQuickPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.shopCommonQuickResultPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.buyItemBatchUsePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.shopCommonQuickPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.shopRewardTip]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.shopBuyTip]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.shopRefreshTip]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.shopAutoSellPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.shopLinkPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.buyItemPopupPanel]={openMode=
self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.shopQuickConfirmPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.shopQuickResultPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.buyItemUsePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.goldShopPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.goldShopBuyPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.fashionInfoPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.fashionGiftPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.fashionUnlockGiftOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.fashionPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.fashionBookPointGiftPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.fashionStrengthPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.baseItemBatchUsePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.baseItemBatchUsePanel2]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.introductionPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armToRedPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armRedUpgradeStarPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armRedUpgradeStarUnlockGiftPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armToRedOkPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasureToRedPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.treasureRedUpgradeStarPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.awakeToRedPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.awakeRedUpgradeStarPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.awakeToRedRecoveryPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armEvolvePanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.armEvolveOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armEvolveUseItemTip]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.awakeGoldPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.treasureGoldPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armGoldAttrPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armGoldNewArmPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armGoldOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armDarkGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.awakeDarkGoldPanel]={openMode=
self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasureDarkGoldPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.petDarkGoldPanel]={openMode=self.moduleManager.openPanel,isFullScreen=
true}moduleMap[g.panelNameConst_TM.godArmDarkGoldPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.armDarkGoldAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armDarkGoldNewArmPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armDarkGoldOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armPurpleGoldPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.awakePurpleGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.awakePurpleGoldRoutePanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.awakePurpleGoldChangeRoutePanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasurePurpleGoldPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.treasurePurpleGoldRoutePanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.treasurePurpleGoldChangeRoutePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmPurpleGoldPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[
g.panelNameConst_TM.armPurpleGoldAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armPurpleGoldNewArmPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armPurpleGoldOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.awakePurpleGoldGiftDesPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasurePurpleGoldGiftDesPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armPurpleGoldSuitTipsPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armPurpleGoldSuitPreviewPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmGoldPreviewPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmGoldStonePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmGoldStoneComposePanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.godArmGoldOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroUpgradePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroUpgradeOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroUpgradeAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroAwakePanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.heroAwakeAttrPanel]={openMode=
self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroAwakeOkPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroAwakeNewHeroPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.heroGoldAttrPanel]={openMode=
self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroGoldNewHeroPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroGoldOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroDarkGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.heroDarkGoldAttrPanel]={openMode
=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroDarkGoldNewHeroPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroDarkGoldOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroPurpleGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.heroPurpleGoldAttrPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroPurpleGoldNewHeroPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroPurpleGoldOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroStoryDressPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.gainItemListInfoPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.gainSignalItemShowPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.gainItemListInfoSpecialPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.playerTitleGuidePanel]={openMode=self.moduleManager.openPanel}
if g.panelNameConst_TM.heroPanel then moduleMap[g.panelNameConst_TM.heroPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}end moduleMap[g.panelNameConst_TM.heroStoryGuidePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.sceneNameConst_TM.fightReportScene]={openMode=self.moduleManager.openScene}moduleMap[g.panelNameConst_TM.friendMorePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.ranklistFiendInfoPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.selectHeroInfoTips]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.getRewardTip]
={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.friendFightScene]={openMode=self.moduleManager.openScene}
moduleMap[g.sceneNameConst_TM.normalFightReportScene]={openMode=self.moduleManager.openScene}moduleMap[g.panelNameConst_TM.halidomAndGemTip]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.decomposePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.refinerySelectPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.rebornSelectPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.getHalidomRewardTip]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.refineryCollectPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerCreatePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerJoinPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerBasePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerBuildPopPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerMemberPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerCheckMemberPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerAppointPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.legionCrossServerScene]={openMode=self.moduleManager.openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.inputPanelCrossServer]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerSettingPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerRenamePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerPasswordPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerResetPasswordPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerSettingQQPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerAnnouncementPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerIconChoosePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.crossServerFriendInfoPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossServerSignPopPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerBuildPopPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasurePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasureShopPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.treasureShopBuyPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapMapViewPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.superMapScene]={openMode=self.moduleManager.openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.superMapClickBuildingPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.superMapRankPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapEnterPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapSchedulePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.superMapFightReportTeamPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapFightReportPersonPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapLegionInfoPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.superMapRewardViewPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapEnemyAttackPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapClickBuildingInfoPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.superMapGameOverPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapRanklistInfoPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapTaskPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.superMapDirectRechargePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapOnHookPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapClickBuildingPanel_2]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.spendGoldPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapPreviewPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleBossPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.sceneNameConst_TM.clanBattleBossFightScene]={openMode=self.moduleManager.openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.cleanBattleBossBuyTipPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.cleanBattleBossRechargePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleBossBagPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleBossUseGiftPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.cleanBattleBossGiftInfoPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleGainGiftRewardPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleBossRankListPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.cleanBattleBossRankRewardPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleBossRobListPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.cleanBattleBossRobRecordPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.cleanBattleBossPVPResultPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.timeMachineAdPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.ployGiftRechargePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.ployMainPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.ployBookPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.ployDetailPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.ployDetailAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.ployProgressPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.ploySelectPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.bagPloyPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.ployProgressOkPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroColorGoldPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.heroColorGoldAttrPanel]={openMode=self.moduleManager.openPanel}moduleMap[
g.panelNameConst_TM.heroColorGoldNewHeroPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroColorGoldOkPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroColorGoldGiftPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.heroColorGoldGiftDetailPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroColorGoldChangeRoutePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armColorGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.armColorGoldAttrPanel]={openMode
=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armColorGoldNewArmPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armColorGoldOkPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armColorGoldGiftPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.armColorGoldGiftDetailPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armColorGoldRoutePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armColorGoldChangeRoutePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armColorGoldSuitTipsPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.awakeColorGoldPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.awakeColorGoldGiftPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.awakeColorGoldGiftDetailPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.awakeColorGoldRoutePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasureColorGoldPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.treasureColorGoldGiftPanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.treasureColorGoldGiftDetailPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.treasureColorGoldRoutePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmColorGoldPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godArmColorGoldGiftPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true,isFullScreen=true}moduleMap[g.panelNameConst_TM.godArmColorGoldGiftDetailPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godArmColorGoldRoutePanel]={
openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.sceneNameConst_TM.legionCrossFreightScene]={openMode
=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.legionCrossFreightSuccessPanel]={
openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightCartFilterPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossFreightBuyPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightInvitePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightChooseCartPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossFreightTestTipPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightWeeklyCardPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightRefreshBuyTip]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossFreightPersonalCartPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightLegionCartPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightMyCartPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossFreightTreasureCartPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightTreasureCartInvitePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightCartDetailPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossFreightRobDetailPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightRobFormationPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.sceneNameConst_TM.legionCrossFreightPersonalRobFightScene]={openMode
=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst_TM.legionCrossFreightTeamRobReportScene]
={openMode=self.moduleManager.openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.legionCrossFreightRobResultPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionCrossFreightReportPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossFreightRobChoosePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.hunshiAltarPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.hunshiAltarRewardPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.hunshiAltarPopPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.hunshiAltarTreasuryMemberPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.hunshiTechUpgradePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionCrossServerRenameActPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.greatSealPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.greatSealMainPanel]={openMode=
self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.greatSealEquipPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.greatSealAdvanceOkPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.greatSealRebornRewardPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.greatSealSlotTipPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.bagGreatSealPanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.sceneNameConst_TM.createUserScene]={openMode=self.moduleManager.openScene,
isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst_TM.legionBattleReportScene]={openMode=self.moduleManager.openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst_TM.armTranslateAttrPanel]={openMode=self.moduleManager.openPanel,
isFullScreen=true}moduleMap[g.panelNameConst_TM.armTranslateSelectPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.armWashNotePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armWashResultPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.armWashTipsPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.awakeAdvanceTip2]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.copyEndTest]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.fashionBookAttrPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.fashionBookPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationBookLevelUpPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationBookMasterPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.formationBookOneKeyLevelUpPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.formationBookResetPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.friendMessagePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.friendPanel]={openMode=self.moduleManager.openPanel,switchNode=g.openSwitchConst.NODE_16,
isFullScreen=true}moduleMap[g.panelNameConst_TM.friendRecommendItem]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.friendSeekPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmAttrTranslateChoosePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmAttrTranslatePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmRealWashAutoAlertPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.godArmRealWashAutoResultPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.godArmTrayGoldGiftDetailPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.godArmTrayGoldGiftPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}
moduleMap[g.panelNameConst_TM.godArmTrayGoldPanel]={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godArmTrayGoldRoutePanel]
={openMode=self.moduleManager.openPanel,isFullScreen=true}moduleMap[g.panelNameConst_TM.godArmWashNotePanel]={openMode=
self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroAttrTranslateChoosePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroAttrTranslatePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroDressInfoPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroDressPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroStoryDressInfoPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroWashAutoAlertPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroWashAutoResultPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.heroWashLuckyRewardTipsPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.heroWashNotePanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleBoxRewardPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionBattleCountryInfoPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleEndPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleGuwuPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionBattleInvitePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleKillPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleLogPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.legionBattleSelectCityPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleSignConfirm]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.legionBattleSignedLegionsPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.manPVPEnemyListPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.manPVPPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.manPVPScorePanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.manPVPTrucePanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.manQuickSweepPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.manSweepPanel]={openMode=self.moduleManager.openPanel}
moduleMap[g.panelNameConst_TM.spendGoldNewPanel]={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.superMapEnterSelectPanel]
={openMode=self.moduleManager.openPanel}moduleMap[g.panelNameConst_TM.testShopPanel]={openMode=self.moduleManager.openPanel}
local conflicMap=self._conflicMap end function getTMConfig(self)return self._moduleMap,self._conflicMap end function
addTMConfig(self)TMContext.installAllAliases()local moduleMap,conflicMap=self:getTMConfig()if self.moduleManager and
type(self.moduleManager.initTMData)=="function"then self.moduleManager:initTMData(moduleMap,conflicMap)end end function
uninstallTMConfig(self)local target=(type(self)=="table"and self)or _ins if target then local moduleMap,conflicMap=
target:getTMConfig()if target.moduleManager and type(target.moduleManager.uninstallTMData)=="function"then target.moduleManager:uninstallTMData(
moduleMap,conflicMap)end end TMContext.exit()end end end,true)_R("game/game_TM/manager_TM/PriceCurrencySpec_TM",function()
return function(...)module(...,_PS)local function _resolveTarget(a)local b=g.mainData_TM if not a or a=="userdata"then
return b.userdata end if a=="luckEggData"then return b.actEightYearsData.luckEggData end if a=="turnTableData"then
return b.actEightYearsData.turnTableData end return b[a]end CURRENCIES={{"COPPER","userdata","getCopper","delCopper",
"addCopper"},{"PRESTIGE","userdata","getPrestige","delPrestige","addPrestige"},{"ARENA_COIN","userdata","getArenaCoin",
"delArenaCoin","addArenaCoin"},{"DESTINY_STAR","userdata","getDestinyStar","delDestinyStar","addDestinyStar"},{"STONE",
"userdata","getStone","delStone","addStone"},{"TOWER_COIN","userdata","getTowerCoin","delTowerCoin","addTowerCoin"},{
"HERO_SOUL","userdata","getHeroSoul","delHeroSoul","addHeroSoul"},{"AWAKEARM_COIN","userdata","getAwakeArmCoin",
"delAwakeArmCoin","addAwakeArmCoin"},{"GUILD_CONTRIBUTION","legionData","getGuildContribute","delGuildContributel",
"addGuildContribute"},{"ENERGY","userdata","getEnergy","delEnergy","addEnergy"},{"WORLDBOSS","userdata","getBossCoin",
"delBossCoin","addBossCoin"},{"REBEL_COIN","userdata","getRebelCoin","delRebelCoin","addRebelCoin"},{"VIP_EXP",
"userdata","getVipExp","delVipExp","addVipExp"},{"FAME","userdata","getFame","delFame","addFame"},{"PET_COIN","userdata",
"getPetCoin","delPetCoin","addPetCoin"},{"TEAM_COIN","userdata","getWroldTeamCoin","delWroldTeamCoin","addWroldTeamCoin"},{
"CROSS_COIN","userdata","getCrossBattleCoin","delCrossBattleCoin","addCrossBattleCoin"},{"LORDWAR_COIN","userdata",
"getLordwarCoin","delLordwarCoin","addLordwarCoin"},{"GODARM_COIN","userdata","getGodArmCoin","delGodArmCoin",
"addGodArmCoin"},{"GODANIMAL_COIN","userdata","getGodAnimalCoin","delGodAnimalCoin","addGodAnimalCoin"},{
"STAR_SOUL_COIN","userdata","getStarSoulCoin","delStarSoulCoin","addStarSoulCoin"},{"GRAIN","userdata","getGrain",
"delGrain","addGrain"},{"HERO_LEGEND_COIN","userdata","getHeroLegendCoin","delHeroLegendCoin","addHeroLegendCoin"},{
"LEGEND_BOOK_COIN","userdata","getLegendBookCoin","delLegendBookCoin","addLegendBookCoin"},{"LUCKY_COIN",
"actHappyLotteryData","getLuckyCoin","delLuckyCoin","addLuckyCoin","no_spend_del"},{"HAPPY_LOTTERY_COIN",
"actHappyLotteryData","getHappyLotteryCoin","delHappyLotteryCoin","addHappyLotteryCoin","no_spend_del"},{"GOLDEN_CUP",
"actHappyLotteryData","getGoldenCup","delGoldenCup","addGoldenCup","no_spend_del"},{"COPPER_COIN","actHappyLotteryData",
"getCopperCup","delCopperCup","addCopperCup","no_spend_del"},{"POTTERY_COIN","actHappyLotteryData","getPotteryCup",
"delPotteryCup","addPotteryCup","no_spend_del"},{"BROCHURE_COIN","userdata","getBrochureCoin","delBrochureCoin",
"addBrochureCoin"},{"BROCHURE_POINT","userdata","getBrochurePoint","delBrochurePoint","addBrochurePoint"},{
"HUNT_DEER_COIN","userdata","getHuntDeerCoin","delHuntDeerCoin","addHuntDeerCoin"},{"SUPER_CHECK_IN_SCORE","dayTaskData",
"getSuperCheckInScore","delSuperCheckInScore","addSuperCheckInScore","cost_only_get_del"},{"BINGFU_COIN","userdata",
"getBingFuCoin","delBingFuCoin","addBingFuCoin"},{"SPIRIT_COIN","userdata","getSpiritCoin","delSpiritCoin",
"addSpiritCoin","cost_arg_no_spend_del"},{"DARK_GOLD_COIN","userdata","getDarkGoldCoin","delDarkGoldCoin",
"addDarkGoldCoin"},{"BINGSHU_YANBINGYU","userdata","getBingshurCoin","delBingshurCoin","addBingshurCoin"},{"DEVIL_COIN",
"userdata","getDevilCoin","delDevilCoin","addDevilCoin","no_cost_get"},{"GOD_ANIMAL_EXPLORE_COIN","userdata",
"getGodAnimalExploreCoin","delGodAnimalExploreCoin","addGodAnimalExploreCoin"},{"SKINCOIN_ORANGE","userdata",
"getSkincoin_orange","delSkincoin_orange","addSkincoin_orange","no_cost_get"},{"SKINCOIN_RED","userdata",
"getSkincoin_red","delSkincoin_red","addSkincoin_red","no_cost_get"},{"SKINCOIN_GOLD","userdata","getSkincoin_gold",
"delSkincoin_gold","addSkincoin_gold","no_cost_get"},{"SKINCOIN_DARKGOLD","userdata","getSkincoin_darkgold",
"delSkincoin_darkgold","addSkincoin_darkgold","no_cost_get"},{"WEELY_COIN","actWeeklyData","getPlayScore",nil,
"addPlayScore","neg_add_cost"},{"MONTHLY_COIN","actMonthlyData","getPlayScore",nil,"addPlayScore","neg_add_cost"},{
"BINGO_STAR","actBingoData","getStarNum",nil,"addStarNum","neg_add_cost"},{"BINGO_DOUBLESTAR","actBingoData",
"getDoubleStarNum",nil,"addDoubleStarNum","neg_add_cost"},{"SOARING_COIN","userdata","getSoaringCoin","delSoaringCoin",
"addSoaringCoin","no_cost_get"},{"CROSS_GUILD_COIN","userdata","getCrossGuildCoin","delCrossGuildCoin",
"addCrossGuildCoin"},{"VOUCHER_COIN","userdata","getVoucherCoin","delVoucherCoin",nil},{"HUNSHIXILIAN_COIN","userdata",
"getHunshixilian_coin","delHunshixilian_coin","addHunshixilian_coin"},{"BEAUTY_COIN","actBeautyData","getPlayScore",nil,
"addPlayScore","neg_add_cost"},{"CLEANBATTLE_COIN","cleanBattleData","getCleanScore",nil,"addCleanScore","neg_add_cost"},{
"EIGHT_YEARS_SCORE","userdata","getActivity_8years_score","delActivity_8years_score","addActivity_8years_score",
"cost_arg"},{"LUCKY_EGG_TICKET","luckEggData","getTicket",nil,"addTicket","neg_add_cost"},{"EIGHT_YEARS_TICKET",
"turnTableData","getWheelTicket",nil,"addWheelTicket","neg_add_cost"},{"EIGHT_YEARS_EXCHANGE","userdata",
"getActivity_8years_exchange","delActivity_8years_exchange","addActivity_8years_exchange","cost_arg"},{"SAVE_GOLD_COIN",
"activitySaveGoldData","getScore","delScore","addScore","spend_reward_only"},{"SAVE_GOLD_TICKET","activitySaveGoldData",
"getTicket","delTicket","addTicket","spend_reward_only"},{"CLASSICWAR_COIN","userdata","getClassicWarCoin",
"delClassicWarCoin","addClassicWarCoin","spend_reward_only"},{"NATIONALWAR_COIN","userdata","getNationalWarCoin",
"delNationalWarCoin","addNationalWarCoin","spend_reward_only"},{"UNIFY_WORLD_COIN","userdata","getUnifyWorldCoin",
"delNationalWarCoin_UNIFY","addUnifyWorldCoin","spend_reward_only"},{"FIRST_RIDE_COIN","userdata","getFirstRideCoin",
"delFirstRideCoin","addFirstRideCoin","spend_reward_only"},{"TK_CEREMONY_EXP","activityTKCeremonyData","getActExp",nil,
nil,"spend_get_only"},{"RARE_TREASURE_COIN","actRareTreasureData","getCoin",nil,nil,"spend_get_only"},{
"KING_CONTEND_SCORE","actKingContendData","getCoin",nil,"addCoin","spend_get_only"},{"SECRETPASS_SCORE","userdata",
"getSecret_pass_score",nil,"addSecret_pass_score","spend_get_only"},}function openInsufficientAlert(a)local b=g.priceTypeConst
if a==b.GOLD or a==b.GOLD_BIND then g.moduleManager.open(g.panelNameConst_TM.vipNotEnoughPanel,{tip1=lang("shen_3"),tip2
=lang("shen_4")})elseif a==b.EXECUTION then g.moduleManager.open(g.panelNameConst_TM.buyItemUsePanel,{id=b.EXECUTION_REITEM})
elseif a==b.ENERGY then g.moduleManager.open(g.panelNameConst_TM.buyItemUsePanel,{id=b.ENERGY_ITEM})else g.moduleManager.open(
g.panelNameConst_TM.bagGuidePanel,{type="res",data=a})end end function buildCostMaps()local a=g.priceTypeConst local b,c,
d={},{},{}for e,f in ipairs(CURRENCIES)do local h,i,j,k,l,m=f[1],f[2],f[3],f[4],f[5],f[6]local n=a[h]if n then if j and
m~="no_cost_get"and m~="neg_add_cost"and m~="spend_reward_only"and m~="spend_get_only"then if m=="cost_arg"or m==
"cost_arg_no_spend_del"then b[n]=function(a)return _resolveTarget(i)[j](_resolveTarget(i),a)end else b[n]=function()
return _resolveTarget(i)[j](_resolveTarget(i))end end end if m~="spend_reward_only"and m~="spend_get_only"then if k then
d[n]=function(a)return _resolveTarget(i)[k](_resolveTarget(i),a)end elseif m=="neg_add_cost"and l then d[n]=function(a)
return _resolveTarget(i)[l](_resolveTarget(i),-a)end end end end end b[a.GOLD]=function()return g.mainData_TM.userdata:getGoldRecharge()
end b[a.COPPER_LEVEL]=function()return g.mainData_TM.userdata:getCopper()*g.mainData_TM.userdata.level end b[a.PRESTIGE_LEVEL]
=function()return g.mainData_TM.userdata:getPrestige()*g.mainData_TM.userdata.level end b[a.EXECUTION]=function()return
g.mainData_TM.userdata:getExecution()end b[a.TRADE_COIN]=function()return g.mainData_TM.userdata:getBusinessCoin()end b[
a.RECHARGE_ACCUM]=function()return g.mainData_TM.userdata.gold_recharge_accum_all end b[a.ITEM]=function(a)return g.mainData_TM.bagData:getNumByTempId(
a)end d[a.ITEM]=function(a)end d[a.GOLD]=function(a)g.mainData_TM.userdata:delGoldRecharge(a)end d[a.COPPER_LEVEL]=
function(a)g.mainData_TM.userdata:delCopper(a*g.mainData_TM.userdata.level)end d[a.PRESTIGE_LEVEL]=function(a)g.mainData_TM.userdata:delPrestige(
a*g.mainData_TM.userdata.level)end d[a.ACTION]=function(a)g.mainData_TM.userdata:delExecution(a)end d[a.TRADE_COIN]=
function(a)g.mainData_TM.userdata:delBusinessCoin(a)end d[a.RECHARGE_ACCUM]=function(a)g.mainData_TM.userdata.gold_recharge_accum_all
=g.mainData_TM.userdata.gold_recharge_accum_all-a end d[a.SKINCOIN_PURPLE]=function(a)return g.mainData_TM.userdata:delSkincoin_purple(
a)end d[a.QUSHUIYAN_SCORE]=function(a)return g.mainData_TM.userdata:delQushuiyanCoin(a)end d[a.CROSSTECH_COIN]=function(
a)return g.mainData_TM.userdata:delCrosstech_coin(a)end c[a.GOLD]=function()openInsufficientAlert(a.GOLD)end c[a.GOLD_BIND]
=c[a.GOLD]c[a.EXECUTION]=function()openInsufficientAlert(a.EXECUTION)end c[a.ENERGY]=function()openInsufficientAlert(a.ENERGY)
end c[a.ITEM]=function(a)g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=a})end return b,c,d
end function buildSpendMaps()local a=g.priceTypeConst local b,c={},{}for d,e in ipairs(CURRENCIES)do local f,h,i,j,k,l=e[
1],e[2],e[3],e[4],e[5],e[6]local m=a[f]if m then if i and l~="cost_only_get_del"then b[m]=function()return
_resolveTarget(h)[i](_resolveTarget(h))end end if j and l~="no_spend_del"and l~="cost_only_get_del"and l~=
"cost_arg_no_spend_del"and l~="spend_get_only"then local n=(j=="delNationalWarCoin_UNIFY")and"delUnifyWorldCoin"or j c[m]
=function(a)_resolveTarget(h)[n](_resolveTarget(h),a)end end end end b[a.EXECUTION]=function()return g.mainData_TM.userdata:getExecution()
end b[a.TRADE_COIN]=function()return g.mainData_TM.userdata:getBusinessCoin()end b[a.RECHARGE_ACCUM]=function()return g.mainData_TM.userdata.gold_recharge_accum_all
end b[a.SKINCOIN_PURPLE]=function()return g.mainData_TM.userdata:getSkincoin_purplen()end b[a.QUSHUIYAN_SCORE]=function()
return g.mainData_TM.userdata:getQushuiyanCoin()end b[a.CROSSTECH_COIN]=function()return g.mainData_TM.userdata:getCrossTech()
end b[a.TIME_MACHINE_TREASURE_COIN]=function()return g.mainData_TM.userdata.tm_treasure_shop_coin end c[a.GOLD]=function(
a)end c[a.COPPER_LEVEL]=function(a)g.mainData_TM.userdata:delCopper(a*g.mainData_TM.userdata.level)end c[a.PRESTIGE_LEVEL]
=function(a)g.mainData_TM.userdata:delPrestige(a*g.mainData_TM.userdata.level)end c[a.ACTION]=function(a)g.mainData_TM.userdata:delExecution(
a)end c[a.TRADE_COIN]=function(a)g.mainData_TM.userdata:delBusinessCoin(a)end c[a.RECHARGE_ACCUM]=function(a)g.mainData_TM.userdata.gold_recharge_accum_all
=g.mainData_TM.userdata.gold_recharge_accum_all-a end c[a.SKINCOIN_PURPLE]=function(a)g.mainData_TM.userdata:delSkincoin_purple(
a)end c[a.QUSHUIYAN_SCORE]=function(a)g.mainData_TM.userdata:delQushuiyan_gold(a)end c[a.TIME_MACHINE_TREASURE_COIN]=
function(a)g.mainData_TM.userdata:delTimeMachineTreasureCoin(a)end return b,c end local function _showGainTip(a,b,c)
local d=g.priceIconFactory_TM:getPriceNameByTypeAndID(a,0)local e=string.format("%s%s%d",lang("gain"),d,b)if c then g.tipsManager:showTextTips(
e)else g.tipsManager:showTextTips(e,nil,true)end end function buildRewardMap(a)local b=g.priceTypeConst local c={}local
function d(a,b,d,e)if not a then return end c[a]=function(c,f)if f then _showGainTip(a,c,e)end _resolveTarget(b)[d](
_resolveTarget(b),c)end end for e,f in ipairs(CURRENCIES)do local h,i,j,k,l=f[1],f[2],f[3],f[4],f[5]if l and b[h]then d(
b[h],i,l,false)end end d(b.GOLD,"userdata","addGoldRecharge",false)d(b.EXECUTION,"userdata","addExecution",true)d(b.TRADE_COIN,
"userdata","addHeroSoul",false)d(b.EXP,"heroFormationData","addExp2MajorHero",false)d(b.SKINCOIN_PURPLE,"userdata",
"addSkincoin_purple",false)d(b.QUSHUIYAN_SCORE,"userdata","addQushuiyan_coin",false)d(b.CROSSTECH_COIN,"userdata",
"addCrosstech_coin",false)c[b.COPPER_LEVEL]=function(a,c)local d=a*g.mainData_TM.userdata.level if c then _showGainTip(b.COPPER,
d,false)end g.mainData_TM.userdata:addCopper(d)end c[b.PRESTIGE_LEVEL]=function(a,c)local d=a*g.mainData_TM.userdata.level
if c then _showGainTip(b.PRESTIGE,d,false)end g.mainData_TM.userdata:addPrestige(d)end c[b.ITEM]=function(b,c,d)if c
then local e=a:getDBTable(d)["name"]g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),e,b),nil)end end c[b.RECHARGE_ACCUM]
=function(a,c)if c then _showGainTip(b.RECHARGE_ACCUM,a,false)end sendNotification(g.noteConst_TM.NOTE_RECHARGE_ACCUM,{
num=a})end c[b.ITWM_HEAD_FRAME]=function(a,b,c)g.mainData_TM.userdata:addActHeadFrameId(c)end c[b.TIME_MACHINE_TREASURE_COIN]
=function(a,c)if c then _showGainTip(b.TIME_MACHINE_TREASURE_COIN,a,false)end g.mainData_TM.userdata.tm_treasure_shop_coin
=(g.mainData_TM.userdata.tm_treasure_shop_coin or 0)+a end return c end end end,true)_R(
"game/game_TM/manager_TM/RewardListInfoManager",function(...)module(...,seeall("lib.Class"),_PS)RewardFloatUI=_RT
"uiModule.rewardFloat.RewardFloatUI"_B(_M,"new",2224)_ins=nil _B(_M,"ins",951)nanzhu="public_icon_nanzhu"nvzhu=
"public_icon_nvzhu"xinxianying="public_icon_xinxianying"function showInfo(a,b,c,d)RewardFloatUI:new(b,c,d)end end)_R(
"game/game_TM/manager_TM/RewardManager",function()return function(...)module(...,seeall("lib.Class"),_PS)local
PriceCurrencySpec_TM=require("game.game_TM.manager_TM.PriceCurrencySpec_TM")_ins=nil _B(_M,"ins",1573,
"addRewardsByFixTb",2881,"addRewardByFixSingleData",3130,"addRewardByInfo",4899)function _getFuncTb(a)if not a._dealFuncTb
then a._dealFuncTb=PriceCurrencySpec_TM.buildRewardMap(a)end return a._dealFuncTb end function getDBTable(a,b)local c=g.itemFactory_TM:getItemTypeByTid(
b)local d=g.itemFactory_TM:getReadMap()[c]return d:getRowById(b)end function groupRewardInfoByTb(a,b)local c=nil for d,e
in ipairs(b)do local f=string.format("%s x%d",g.priceIconFactory_TM:getNameByTable(e),a:groupNumByType(e[1],e[3]))c=c
and string.format("%s\n%s",c,f)or f end return c end _B(_M,"getNumByTable",2042)function groupNumByType(a,b,c)if b==g.priceTypeConst.PRESTIGE_LEVEL
or b==g.priceTypeConst.COPPER_LEVEL then return c*g.mainData_TM.userdata.level end return c end function
groupItemsInfoByServerTb(a,b)if not b then return""end local c=nil for d,e in pairs(b)do local f=string.format("%s x%d",
g.priceIconFactory_TM:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,tonumber(d)),e)c=c and string.format("%s\n%s",c,f)or
f end return c end end end,true)_R("game/game_TM/manager_TM/ShopManager",function(...)module(...,seeall("lib.Class"),_PS)
dbShopConfig=nil isQuickBuyConfirm=nil _ins=nil _B(_M,"ins",951,"new",2893)function ctor(a,...)super.ctor(a,...)a.isQuickBuyConfirm
=true a.dbShopConfig=g.databaseManager_TM.shopConfigReader:getAllShopConfig()a.dbShopItemReader={}a.shopPanels={}a.shopBuyPanel
={}a.dbShopItemReader[g.shopConst.SHOP_TYPE_TOWER]=g.databaseManager_TM.shopWareTowerReader a.dbShopItemReader[g.shopConst_TM.SHOP_TYPE_TREASURE]
=g.databaseManager_TM.shopTimeMachineTreasureReader a.shopPanels[g.shopConst.SHOP_TYPE_TOWER]=g.panelNameConst_TM.towerShopPanel
a.shopPanels[g.shopConst_TM.SHOP_TYPE_TREASURE]=g.panelNameConst_TM.treasureShopPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_TOWER]
=g.panelNameConst_TM.towerShopBuyPanel a.shopBuyPanel[g.shopConst_TM.SHOP_TYPE_TREASURE]=g.panelNameConst_TM.treasureShopBuyPanel
end function findDBShopConfigById(a,b)return a.dbShopConfig[b]end _B(_M,"findDBShopItem",4676,"getDBShopItems",3117)
function openShopById(a,b)local c=a:findDBShopConfigById(b)if c==nil then if g and g.alertSuspend then g.alertSuspend:showAlert(
lang("openfunc_1"))end return false end if c.function_node_id and c.function_node_id~=156 then if not g.mainData_TM.openSwitchData:isAlreadyOpen(
c.function_node_id,true)then return false end end if c.shop_type==g.shopConst.SHOP_TYPE_2 then(g.linkTargetManager_TM or
g.linkTargetManager):linkById(c.shop_link_target_id)else if not a.shopPanels[b]then if g and g.alertSuspend then g.alertSuspend:showAlert(
lang("openfunc_1"))end return false end g.moduleManager.open(a.shopPanels[b],nil,true)end return true end function
getShopEnterData(a)local b={}for c,d in pairs(a.dbShopConfig)do if d.sort_id then table.insert(b,d)end end table.sort(b,
function(a,b)if a.sort_id~=b.sort_id then return a.sort_id<b.sort_id end end)return b end function getShopRes(a,b)if b==
g.shopConst.SHOP_TYPE_ARENA then return g.priceTypeConst.ARENA_COIN elseif b==g.shopConst.SHOP_TYPE_SOUL then return g.priceTypeConst.HERO_SOUL
elseif b==g.shopConst.SHOP_TYPE_CLAN then return g.priceTypeConst.GUILD_CONTRIBUTION elseif b==g.shopConst.SHOP_TYPE_TOWER
then return g.priceTypeConst.TOWER_COIN elseif b==g.shopConst.SHOP_TYPE_GOLD then return g.priceTypeConst.EXECUTION
elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then return g.priceTypeConst.REBEL_COIN elseif b==g.shopConst.SHOP_TYPE_AWAKE
then return g.priceTypeConst.REBEL_COIN elseif b==g.shopConst.SHOP_TYPE_STERY then return g.priceTypeConst.HERO_SOUL
elseif b==g.shopConst.SHOP_TYPE_RENOWN then return g.priceTypeConst.FAME elseif b==g.shopConst.SHOP_TYPE_PET then return
g.priceTypeConst.PET_COIN elseif b==g.shopConst.SHOP_TYPE_HONOUR then return g.priceTypeConst.TEAM_COIN elseif b==g.shopConst.SHOP_TYPE_SOLO
then return g.priceTypeConst.LORDWAR_COIN elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then return g.priceTypeConst.CROSS_COIN
elseif b==g.shopConst.SHOP_TYPE_GOD then return g.priceTypeConst.GODARM_COIN elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL
then return g.priceTypeConst.GODANIMAL_COIN elseif b==g.shopConst.SHOP_TYPE_HERO_LEGEND then return g.priceTypeConst.HERO_LEGEND_COIN
elseif b==g.shopConst.SHOP_TYPE_BROCHURE then return g.priceTypeConst.BROCHURE_COIN elseif b==g.shopConst.SHOP_TYPE_GEM
then return g.priceTypeConst.HUNT_DEER_COIN elseif b==g.shopConst.SHOP_TYPE_BINGFU then return g.priceTypeConst.BINGFU_COIN
elseif b==g.shopConst.SHOP_TYPE_DEVILCOPY then return g.priceTypeConst.DEVIL_COIN elseif b==g.shopConst.SHOP_TYPE_NATIONALWAR
then return g.priceTypeConst.DEVIL_COIN elseif b==g.shopConst.SHOP_TYPE_FIRSTRIDE then return g.priceTypeConst.DEVIL_COIN
elseif b==g.shopConst.SHOP_TYPE_SOARINGCOPY then return g.priceTypeConst.FIRST_RIDE_COIN elseif b==g.shopConst.SHOP_TYPE_TREASURE
then return g.priceTypeConst.HERO_SOUL end end end)_R("game/game_TM/manager_TM/SpendManager",function()return function(
...)module(...,seeall("lib.Class"),_PS)local PriceCurrencySpec_TM=require("game.game_TM.manager_TM.PriceCurrencySpec_TM")
_ins=nil _B(_M,"ins",1573,"checkHasGoldTypeByFixTb",4944,"checkIsEnoughByFixTb",4319,"checkIsEnoughByFixSingleData",2696)
function _ensureMaps(a)if not a._getFuncTbMap or not a._dealFuncTb then local b,c=PriceCurrencySpec_TM.buildSpendMaps()a._getFuncTbMap
=b a._dealFuncTb=a._dealFuncTb or c end end function checkIsEnoughByInfo(a,b,c,d)local e=g.priceTypeConst local f=g.mainData_TM.userdata.level
g.priceIconFactory_TM:getPriceNameByTypeAndID(b)if b==e.GOLD then return true end a:_ensureMaps()local h if b==e.COPPER_LEVEL
then h=g.mainData_TM.userdata:getCopper()c=c*f elseif b==e.PRESTIGE_LEVEL then h=g.mainData_TM.userdata:getPrestige()c=c
*f else local i=a._getFuncTbMap[b]if i then h=i()else Logger.showFatal("SpendManager.checkIsEnoughByInfo没有实现的类型"..b)end
end h=h or 0 local j=(h>=c)if not j and d==true then PriceCurrencySpec_TM.openInsufficientAlert(b)end return j,h,c end
_B(_M,"spendByFixTb",3234)function spendByFixSingleData(a,b)a:spendByInfo(b[1],b[2])end _B(_M,"spendByInfo",4229)
function _getFuncTb(a)a:_ensureMaps()return a._dealFuncTb end _B(_M,"checkItemIsEnoughByFixTb",4320,
"checkItemIsEnoughByFixSingleData",2697)function checkItemIsEnoughByInfo(a,b,c,d)local e=(g.mainData_TM.bagData:getNumByTempId(
b)>=c)if not e and d==true then if b==g.priceTypeConst.ITEM_DESTINY_STAR then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{
type="item",data=b})else local f=g.priceIconFactory_TM:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,b)g.alertSuspend:showAlert(
string.format(lang("shen_5"),f))end end return e end end end,true)_R("game/manager/AchievementLinkManager",function(...)
module(...,seeall("lib.Class"),_PS)LinkTargetTypeConst=_RC"LinkTargetTypeConst"_B(_M,"link",1251,"getLinkType",737,
"getFindNpcType",38)end)_R("game/manager/Act4YearMainManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil
_B(_M,"ins",951,"ctor",2)function checkAct4YearRp(a,b)sendNotification(g.act4YearConst.REFRESH_MAIN_PANEL_RP)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_4YEAR,isShow=a:checkAct4YearAllRp(),
isAct=true})end function checkAct4YearAllRp(a)if not g.mainData.actPhotoData:actPhotoIsOpen()then return false end local
b=g.mainData.actPhotoData:getInfo().va_login if not b then return false end for c=1,g.mainData.actPhotoData:getDbData()[
1].day_num do if(not g.mainData.actPhotoData:checkLoginBoxHasReceivedByDay(c))and g.mainData.actPhotoData:checkLoginBoxCanReceiveByDay(
c)then return true end end if a:refreshAct4YearRpPhoto()then return true end if a:refreshAct4YearRpMission()then return
true end if a:refreshAct4YearRpBonfire()then return true end return false end function refreshAct4YearRpPhoto(a)if not g.mainData.actPhotoData:actPhotoIsOpen()
then return false end if g.mainData.actPhotoData:checkActPhotoRP()then return true end return false end function
refreshAct4YearRpMission(a)if not g.mainData.act4YearMissionData:checkIsOpen()then return false end if g.mainData.act4YearMissionData:getRPstate()
then return true end return false end function refreshAct4YearRpBonfire(a)if not g.mainData.actPhotoData:actPhotoIsOpen()
then return false end if g.mainData.activityBonfireData:getRPstate()then return true end return false end end)_R(
"game/manager/ActDailyFundDrawRedManager",function(...)module(...,seeall("lib.Class"),_PS)RpNode=_RS"redPoint.RpNode"
_ins=nil _B(_M,"ins",951)function updateRedPoint(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DAILYFUNDDRAW,
isShow=a:checkRedState(),isAct=true})end function checkRedState(a)if g.mainData.actDailyFundDrawData:canGetSignReward()
or g.mainData.actDailyFundDrawSaleData:canLottery()then return true end return false end end)_R(
"game/manager/ActEightYearsRedManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function
ctor(a)a.redCheckFuns={}a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_WARWAND]=function()return g.mainData.actEightYearsData.baseData:hasPassRewardCanRecv()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_SIGN]=function()return g.mainData.actEightYearsData.baseData:hasSignRewardCanRecv()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_COLOREGG]=function()return g.mainData.actEightYearsData.luckEggData:canLottery()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_SHOP]=function()return g.mainData.actEightYearsData.shopData:hasExchangeRewardCanRecv()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_FEAST]=function()return g.mainData.actEightYearsData.baseData:hasPartyRewardCanRecv()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_GIFT]=function()return g.mainData.actEightYearsData.shopData:hasLuckGiftCanRecv()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_TURNTABLE]=function()return g.mainData.actEightYearsData.turnTableData:canLottery()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_GIFTBAG]=function()return g.mainData.actEightYearsData.baseData:hasFreeGiftCanRecv()
end a.redCheckFuns[g.actEightYearsConst.ACTIVITY_EIGHT_GIFTTASK]=function()return g.mainData.actEightYearsData.baseData:hasTaskRewardCanRecv()
end end function getRedCheckFuns(a)return a.redCheckFuns end function updateRedPoint(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_8YEARS,isShow=a:checkRedState(),isAct=true})end function checkRedState(a)local b=g.festivalManager
and g.festivalManager:getDb(g.festivalConst.ACTIVITY_8YEARS)or nil local c=b and b:getRowById(1)or nil if not c or type(
c.tab_openID)~="table"then return false end local d=c.tab_openID if g.mainData.actEightYearsData:getCurActDay()==7 then
d=c.seven_open end for e,f in ipairs(d)do if a.redCheckFuns[f]and a.redCheckFuns[f]()then return true end end return
false end end)_R("game/manager/ActMergeRedPointManager",function(...)module(...,seeall("lib.Class"),_PS)RpNode=_RS
"redPoint.RpNode"ActivityLoginRewardProxy=_RM"activityMergeServer.actLoginReward.ActivityLoginRewardProxy"
ActivityRechargeProxy=_RM"activityMergeServer.actRecharge.ActivityRechargeProxy"_ins=nil _B(_M,"ins",951)function ctor(a)
a.loginRewardProxy=ActivityLoginRewardProxy:ins()a.actRechargeProxy=ActivityRechargeProxy:ins()a.rpNodes={}a:creatRpNode()
end function getState(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_4)then return end local b=
function()if a.rpNode_root then a.rpNode_root:getState()end end b()a.actRechargeProxy:regBind()end function creatRpNode(
a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNodes[g.activityConst.ACTIVITY_201]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_201]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return a.loginRewardProxy:checkShowRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_201])
a.rpNodes[g.activityConst.ACTIVITY_202]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_202]:setLeafCheckCallback(
function()return a.actRechargeProxy:showRechargePoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_202])
end function setActBtnRp(a,b)sendNotification(g.activityConst.NOTE_ACTIVITY_MERGE_RED_POINT_SHOW_TIPS,{key=b,isShow=a:getActBtnStateBykey(
b)})end _B(_M,"getActBtnStateBykey",3113,"clearAllState",2930)function onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_ACT_MERGE,isShow=b,isAct=true})end end)_R("game/manager/ActRedPointManager",function(...)
module(...,seeall("lib.Class"),_PS)RpNode=_RS"redPoint.RpNode"ActivityRechargeGiftOpenProxy=_RM
"activity.actRechargeGiftOpen.ActivityRechargeGiftProxy"ActivityLoginRewardProxy=_RM
"activity.actLoginReward.ActivityLoginRewardProxy"ActivityLoginRewardProxy_1=_RM
"activity.actLoginReward1.ActivityLoginRewardProxy_1"ActivityLoginRewardReProxy=_RM
"activityReturnServer.actLoginRewardRe.ActivityLoginRewardReProxy"ActLimitProxy=_RM"activity.actLimit.ActLimitProxy"
ActRecruitmentProxy=_RM"activity.actRecruitment.ActRecruitmentProxy"ActivityMonthCardProxy=_RM
"activity.actMonthCard.ActivityMonthCardProxy"ActivityRechargeProxy=_RM"activity.actRecharge.ActivityRechargeProxy"
ActivityRechargeProxy2=_RM"activity.actRecharge2.ActivityRechargeProxy"ActFirstGiftProxy=_RM
"actFirstGift.ActFirstGiftProxy"ActivityContinueRechargeProxy=_RM
"activity.actContinueRecharge.ActivityContinueRechargeProxy"ActSingleRechargeProxy=_RM
"activity.actSingleRecharge.ActSingleRechargeProxy"ActSingleRechargeProxy2=_RM
"activity.actSingleRecharge2.ActSingleRechargeProxy"FanpaiziProxy=_RM"activity.fanpaizi.FanpaiziProxy"BigWheelProxy=_RM
"activity.bigWheel.BigWheelProxy"ActMoreGoldProxy=_RM"activity.actMoreGold.ActMoreGoldProxy"ActExchangeProxy=_RM
"activity.actExchange.ActExchangeProxy"ActLimitRechargeDoubleProxy=_RM
"activity.actLimitRechargeDouble.ActLimitRechargeDoubleProxy"ActRechargeDoubleProxy=_RM
"activity.actRechargeDouble.ActRechargeDoubleProxy"ActGrouponProxy=_RM"activity.actGroupon.ActGrouponProxy"
ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"ActRechargeFundProxy=_RM
"activity.actRechargeFund.ActRechargeFundProxy"ActTreasureBowlProxy=_RM"activity.actTreasureBowl.ActTreasureBowlProxy"
ActSingleRechargeNewProxy=_RM"activity.actSingleRechargeNew.ActSingleRechargeNewProxy"ActWeeklyProxy=_RM
"activity.actWeekly.ActWeeklyProxy"ActMonthlyProxy=_RM"activity.actWeekly.ActMonthlyProxy"ActBeautyProxy=_RM(
"activity.actWeekly.ActBeautyProxy"):ins()_ins=nil _B(_M,"ins",951)function ctor(a)a.loginRewardProxy=
ActivityLoginRewardProxy:ins()a.loginRewardProxy_1=ActivityLoginRewardProxy_1:ins()a.activityLoginRewardReProxy=
ActivityLoginRewardReProxy:ins()a.actLimitProxy=ActLimitProxy:ins()a.actRecruitmentProxy=ActRecruitmentProxy:ins()a.actRechargeProxy
=ActivityRechargeProxy:ins()a.actRechargeProxy2=ActivityRechargeProxy2:ins()a.actFirstGiftProxy=ActFirstGiftProxy:ins()a.actRechargeGiftOpenProxy
=ActivityRechargeGiftOpenProxy:ins()a.actContinueRechargeProxy=ActivityContinueRechargeProxy:ins()a.actSingleRechargeProxy
=ActSingleRechargeProxy:ins()a.actSingleRechargeProxy2=ActSingleRechargeProxy2:ins()a.actRechargeDoubleProxy=
ActRechargeDoubleProxy:ins()a.actRechargeFundProxy=ActRechargeFundProxy:ins()a.actNewWeekFundProxy=ActNewWeekFundProxy:ins()
a.actTreasureBowlProxy=ActTreasureBowlProxy:ins()a.actWeeklyProxy=ActWeeklyProxy:ins()a.actMonthlyProxy=ActMonthlyProxy:ins()
a.actBeautyProxy=ActBeautyProxy:ins()a.actSingleRechargeNewProxy=ActSingleRechargeNewProxy:ins()a.rpNodes={}a:creatRpNode()
end function checkOpenActData(a,b)local c=3 local d=function()c=c-1 if c==0 and b then b()end end if not a.actRecruitmentProxy:checkActTimeOver()
then a.actRecruitmentProxy:checkDataAvialable(function(...)d()end)else d()end if not a.actRechargeGiftOpenProxy:checkActTimeOver()
then a.actRechargeGiftOpenProxy:checkDataAvialable(function(...)d()end)else d()end if ActMoreGoldProxy:ins():actLoginGiveGoldIsOpenByTime()
and not ActMoreGoldProxy:ins():checkAllRewardGetOver()then ActMoreGoldProxy:ins():checkDataAvialable(function(...)d()end)
else d()end end function getState(a)local tc=rawget(_G,"TMContext")if tc and tc.isActive and tc.isActive()and tc.withMainGlobals
then return tc.withMainGlobals(function()return a:getState()end)end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_4)
then return end local b=function()if a.rpNode_root then if tc and tc.isActive and tc.isActive()and tc.withMainGlobals
then tc.withMainGlobals(function()a.rpNode_root:getState()end)else a.rpNode_root:getState()end end end a:checkOpenActData(
b)a.actRechargeProxy:regBind()a.actRechargeProxy2:regBind()end function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(
function(b)a:onRpNodeRootChange(b)end)a.rpNodes[g.activityConst.ACTIVITY_1]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_1]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return a.loginRewardProxy:checkShowRedPoint()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_1])a.rpNodes[g.activityConst.ACTIVITY_2]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_2]:setLeafCheckCallback(
function()return g.mainData.actGrowUpData:showRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_2])
a.rpNodes[g.activityConst.ACTIVITY_3]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_3]:setLeafCheckCallback(function()
return a.actRecruitmentProxy:checkShowRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_3])a.rpNodes[
g.activityConst.ACTIVITY_4]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_4]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return g.mainData.actConsumeData:showRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_4])
a.rpNodes[g.activityConst.ACTIVITY_5]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_5]:setLeafCheckCallback(function()
return a.actRechargeProxy:showRechargePoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_5])a.rpNodes[
g.activityConst.ACTIVITY_6]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_6]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return g.mainData.actGrowthData:checkRedPointTips()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_6])
a.rpNodes[g.activityConst.ACTIVITY_7]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_7]:setLeafCheckCallback(function()
if g.SDKUtil.getAppleReviewState()then return false end return g.mainData.actShareData:getRpState()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_7])a.rpNodes[g.activityConst.ACTIVITY_8]=RpNode:new()a.rpNode_root:addChild(a.rpNodes[
g.activityConst.ACTIVITY_8])a.rpNode_vip1=RpNode:new()a.rpNode_vip2=RpNode:new()a.rpNode_vip1:setLeafCheckCallback(
function()return g.mainData.actVipBenefitData:checkShowRedPoint1()end)a.rpNode_vip2:setLeafCheckCallback(function()
return g.mainData.actVipBenefitData:checkShowRedPoint2()end)a.rpNodes[g.activityConst.ACTIVITY_8]:addChild(a.rpNode_vip1)
a.rpNodes[g.activityConst.ACTIVITY_8]:addChild(a.rpNode_vip2)a.rpNodes[g.activityConst.ACTIVITY_9]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_9]:setLeafCheckCallback(function()return g.mainData.actChickenData:isChicken()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_9])a.rpNodes[g.activityConst.ACTIVITY_11]=RpNode:new()a.rpNode_root:addChild(a.rpNodes[
g.activityConst.ACTIVITY_11])a.rpNodes[g.activityConst.ACTIVITY_19]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_19]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return g.mainData.signInData:isNotRechargeSignIn()end)
a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_19])a.rpNode_signIn1=RpNode:new()a.rpNode_signIn1:setLeafCheckCallback(
function()return g.mainData.signInData:isNotSignIn()end)a.rpNodes[g.activityConst.ACTIVITY_11]:addChild(a.rpNode_signIn1)
a.rpNodes[g.activityConst.ACTIVITY_13]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_13]:setLeafCheckCallback(function()
return a.actLimitProxy:checkShowRedPointById(1)end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_13])a.rpNodes[
g.activityConst.ACTIVITY_14]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_14]:setLeafCheckCallback(function()return a.actLimitProxy:checkShowRedPointById(
2)end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_14])a.rpNodes[g.activityConst.ACTIVITY_15]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_15]:setLeafCheckCallback(function()return a.actLimitProxy:checkShowRedPointById(3)end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_15])a.rpNodes[g.activityConst.ACTIVITY_17]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_17]:setLeafCheckCallback(
function()print(111)return false end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_17])a.rpNodes[g.activityConst.ACTIVITY_10]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_10]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return a.loginRewardProxy_1:checkShowRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_10])
a.rpNodes[g.activityConst.ACTIVITY_20]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_20]:setLeafCheckCallback(function()
return g.mainData.monthCardData:checkRedPointOfCard()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_20])a.rpNodes[
g.activityConst.ACTIVITY_21]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_21]:setLeafCheckCallback(function()return g.mainData.actGrowthData:checkBenefitRedPointTips()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_21])a.rpNodes[g.activityConst.ACTIVITY_22]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_22]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()then return false end
return a:checkFirstChargeRpShow()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_22])a.rpNodes[g.activityConst.ACTIVITY_23]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_23]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return a:checkRechargeGiftRpShow()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_23])
local b={}b[g.activityConst.ACTIVITY_24]=g.festivalConst.ACTIVITY_TASK_COPY b[g.activityConst.ACTIVITY_25]=g.festivalConst.ACTIVITY_TASK_DISCOVER
b[g.activityConst.ACTIVITY_26]=g.festivalConst.ACTIVITY_TASK_ARENA b[g.activityConst.ACTIVITY_27]=g.festivalConst.ACTIVITY_TASK_TOWER
b[g.activityConst.ACTIVITY_28]=g.festivalConst.ACTIVITY_TASK_SHOP b[g.activityConst.ACTIVITY_34]=g.festivalConst.ACTIVITY_TASK_REBEL
b[g.activityConst.ACTIVITY_36]=g.festivalConst.ACTIVITY_TASK_RANDARMY for c,d in pairs(b)do local e=c local f=d a.rpNodes[
e]=RpNode:new()a.rpNodes[e]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()then return false end
return a:checkMoreThanRpShow(e,f)end)a.rpNode_root:addChild(a.rpNodes[e])end a.rpNodes[g.activityConst.ACTIVITY_30]=
RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_30]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()then
return false end return a.actRechargeGiftOpenProxy:checkRechargeGiftRpShow()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_30])
a.rpNodes[g.activityConst.ACTIVITY_31]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_31]:setLeafCheckCallback(function()
if g.SDKUtil.getAppleReviewState()then return false end return a.actContinueRechargeProxy:showRechargePoint()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_31])a.rpNodes[g.activityConst.ACTIVITY_32]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_32]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return a:_checkSignInJoyRpShow()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_32])a.rpNodes[g.activityConst.ACTIVITY_33]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_33]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return a.actSingleRechargeProxy:getRedPointIsShow()end)
a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_33])a.rpNodes[g.activityConst.ACTIVITY_35]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_35]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()then return false end if
not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MINE)then return false end local a=g.mainData.configData:getConfig(
"initActMineStamp")if g.timeUtil:checkTimeIsToday(a)then return false else g.mainData.configData:setConfig(
"initActMineStamp",g.timeManager:getServerTime())return true end end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_35])
a.rpNodes[g.activityConst.ACTIVITY_37]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_37]:setLeafCheckCallback(function()
return FanpaiziProxy:ins():isShowRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_37])a.rpNodes[g.activityConst.ACTIVITY_38]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_38]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return a:_checkBusinessmanRpShow()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_38])
a.rpNodes[g.activityConst.ACTIVITY_39]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_39]:setLeafCheckCallback(function()
if g.SDKUtil.getAppleReviewState()then return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_PASS_CITY)
then return false end local a=g.mainData.configData:getConfig("initActCityStamp")if a~=nil and g.timeUtil:checkTimeIsToday(
a)then return false else g.mainData.configData:setConfig("initActCityStamp",g.timeManager:getServerTime())return true
end end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_39])a.rpNodes[g.activityConst.ACTIVITY_40]=RpNode:new()
a.rpNodes[g.activityConst.ACTIVITY_40]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()then return
false end if not ActMoreGoldProxy:ins():actLoginGiveGoldIsOpenByTime()then return false end return ActMoreGoldProxy:ins():showRedPoint()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_40])a.rpNodes[g.activityConst.ACTIVITY_41]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_41]:setLeafCheckCallback(function()return false end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_41])
a.rpNodes[g.activityConst.ACTIVITY_42]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_42]:setLeafCheckCallback(function()
return ActExchangeProxy:ins():getRpShow()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_42])a.rpNodes[g.activityConst.ACTIVITY_43]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_43]:setLeafCheckCallback(function()if g.mainData.activityData:checkFundIsTimeOver()
then if not g.mainData.activityData:checkFundIsRecharge()then return false end end return g.mainData.activityData:getFundRpState()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_43])a.rpNodes[g.activityConst.ACTIVITY_44]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_44]:setLeafCheckCallback(function()return g.mainData.actSevenStarData:getIsReceived()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_44])a.rpNodes[g.activityConst.ACTIVITY_45]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_45]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return a.actRechargeDoubleProxy:getRpNodeIsShow()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_45])a.rpNodes[g.activityConst.ACTIVITY_46]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_46]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return g.mainData.actPowerImproveData:showRedPoint()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_46])a.rpNodes[g.activityConst.ACTIVITY_47]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_47]:setLeafCheckCallback(function()return g.mainData.actWeekFundData:getRpState()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_47])a.rpNodes[g.activityConst.ACTIVITY_48]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_48]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_GROUPON)
then return false end local a=g.mainData.configData:getConfig("initActGrouponStamp")if a~=nil and g.timeUtil:checkTimeIsToday(
a)then return ActGrouponProxy:ins().redPointShow else g.mainData.configData:setConfig("initActGrouponStamp",g.timeManager:getServerTime())
return true end end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_48])a.rpNodes[g.activityConst.ACTIVITY_49]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_49]:setLeafCheckCallback(function()return g.mainData.actIntegralExchangeData:getRpState()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_49])a.rpNodes[g.activityConst.ACTIVITY_50]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_50]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()then return false end if
not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE)then return false end local b=g.mainData.configData:getConfig(
"initActLimitRechargeStamp")if b~=nil and g.timeUtil:checkTimeIsToday(b)then return a.ActLimitRechargeDoubleProxy:checkLimitActState()
else g.mainData.configData:setConfig("initActLimitRechargeStamp",g.timeManager:getServerTime())return true end end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_50])a.rpNodes[g.activityConst.ACTIVITY_51]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_51]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REBATE)
then return false end local a=g.mainData.configData:getConfig("initActRebateStamp")if a~=nil and g.timeUtil:checkTimeIsToday(
a)then return g.mainData.activityDayRebateData:checkRedPoint()else g.mainData.configData:setConfig("initActRebateStamp",
g.timeManager:getServerTime())return true end end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_51])a.rpNodes[
g.activityConst.ACTIVITY_52]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_52]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ARENA_RANK)then return false end local a=
g.mainData.configData:getConfig("initActArenaRank")if g.timeUtil:checkTimeIsToday(a)then return false else g.mainData.configData:setConfig(
"initActArenaRank",g.timeManager:getServerTime())return true end end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_52])
a.rpNodes[g.activityConst.ACTIVITY_53]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_53]:setLeafCheckCallback(function()
if g.SDKUtil.getAppleReviewState()then return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HERO_GIFT)
then return false end return g.mainData.actHeroGiftData:checkRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_53])
a.rpNodes[g.activityConst.ACTIVITY_54]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_54]:setLeafCheckCallback(function()
if g.SDKUtil.getAppleReviewState()then return false end return a.activityLoginRewardReProxy:checkShowRedPoint()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_54])a.rpNodes[g.activityConst.ACTIVITY_55]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_55]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return ActNewWeekFundProxy:ins():getRpShow()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_55])a.rpNodes[g.activityConst.ACTIVITY_56]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_56]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_JIGSAW)
then return false end return g.mainData.activityJigsawData:checkRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_56])
a.rpNodes[g.activityConst.ACTIVITY_57]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_57]:setLeafCheckCallback(function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_FUND)then return false end if g.SDKUtil.getAppleReviewState()
then return false end return a.actRechargeFundProxy:checkShowRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_57])
a.rpNodes[g.activityConst.ACTIVITY_58]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_58]:setLeafCheckCallback(function()
return g.mainData.activityCoupletsData:checkRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_58])
a.rpNodes[g.activityConst.ACTIVITY_59]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_59]:setLeafCheckCallback(function()
return g.mainData.actLimitSingleRechargeData:checkRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_59])
a.rpNodes[g.activityConst.ACTIVITY_60]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_60]:setLeafCheckCallback(function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_JUBAOPEN)then return false end if g.SDKUtil.getAppleReviewState()
then return false end return a.actTreasureBowlProxy:checkActTreasureBowlRP()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_60])
a.rpNodes[g.activityConst.ACTIVITY_61]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_61]:setLeafCheckCallback(function()
return g.mainData.actRechargeCustomizeData:checkRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_61])
a.rpNodes[g.activityConst.ACTIVITY_62]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_62]:setLeafCheckCallback(function()
if g.SDKUtil.getAppleReviewState()then return false end return g.mainData.actWeekGiftData:checkActWeekGiftRP()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_62])a.rpNodes[g.activityConst.ACTIVITY_63]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_63]:setLeafCheckCallback(
function()if g.SDKUtil.getAppleReviewState()then return false end return a.actSingleRechargeNewProxy:getRedPointIsShow()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_63])a.rpNodes[g.activityConst.ACTIVITY_64]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_64]:setLeafCheckCallback(function()return a.actWeeklyProxy:getRedPoint()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_64])a.rpNodes[g.activityConst.ACTIVITY_65]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_65]:setLeafCheckCallback(
function()return a.actMonthlyProxy:getRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_65])a.rpNodes[
g.activityConst.ACTIVITY_66]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_66]:setLeafCheckCallback(function()return g.mainData.actDailyData:getRedPoint()
end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_66])a.rpNodes[g.activityConst.ACTIVITY_67]=RpNode:new()a.rpNodes[
g.activityConst.ACTIVITY_67]:setLeafCheckCallback(function()return g.mainData.actQuarterData:checkActQuarterRP()end)a.rpNode_root:addChild(
a.rpNodes[g.activityConst.ACTIVITY_67])a.rpNodes[g.activityConst.ACTIVITY_68]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_68]:setLeafCheckCallback(
function()return g.mainData.actRareTreasureData:checkActRareTreasureRP()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_68])
a.rpNodes[g.activityConst.ACTIVITY_71]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_71]:setLeafCheckCallback(function()
return a.actBeautyProxy:getRedPoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_71])a.rpNodes[g.activityConst.ACTIVITY_72]
=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_72]:setLeafCheckCallback(function()if g.SDKUtil.getAppleReviewState()
then return false end return a.actSingleRechargeProxy2:getRedPointIsShow()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_72])
a.rpNodes[g.activityConst.ACTIVITY_73]=RpNode:new()a.rpNodes[g.activityConst.ACTIVITY_73]:setLeafCheckCallback(function()
return a.actRechargeProxy2:showRechargePoint()end)a.rpNode_root:addChild(a.rpNodes[g.activityConst.ACTIVITY_73])end
function _checkBusinessmanRpShow(a)local b=g.festivalConst.ACTIVITY_BUSINESSMAN if not g.festivalManager:isOpen(b)then
return false end local c=g.festivalManager:getDb(b)if not c then return false end return g.mainData.activityBusinessmanData:checkHasRedPoint()
end function _checkSignInJoyRpShow(a)local b=g.festivalConst.ACTIVITY_SIGN_IN_JOY if not g.festivalManager:isOpen(b)then
return false end local c=g.festivalManager:getDb(b)if not c then return false end return g.mainData.activitySignInJoyData:checkHasRedPoint()
end function checkMoreThanRpShow(a,b,c)if not g.festivalManager:isOpen(c)then return false end local d=g.festivalManager:getDb(
c)if not d then return false end return g.mainData.activityMoreThanData:checkHasRpByActId(b)end function
checkRechargeGiftRpShow(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_GIFT)then return false end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_GIFT)if not b then return false end local c=g.timeUtil:getToday0AmTimeStamp(
b.startTime)local d=g.timeManager:getServerTime()-c local e=math.ceil(d/(24*3600))local f=g.mainData.activityData:getRechargeGiftData()
or{}local h=f[tostring(e)]or{}local i=b:getRowById(e)if h and h["isMake"]==false then return h["recharge_gold"]>=i[
"charge_require"]end return false end function checkFirstChargeRpShow(a)local b=false local c=a.actFirstGiftProxy:getDbLen()
for d=1,c do local e=a.actFirstGiftProxy:checkIsReceieved(d)if e~=1 then b=true local f=g.mainData.actFirstGiftData._gold_recharge
local h=a.actFirstGiftProxy:chackRechargeIsFullByGold(d,f)if h then return true end end end if b then return a.actFirstGiftProxy.initRpShow
end return false end function setActBtnRp(a,b)sendNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,{key=b,
isShow=a:getActBtnStateBykey(b)})end _B(_M,"getActBtnStateBykey",3113,"clearAllState",2930)function onRpNodeRootChange(a,
b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HUODONG,isShow=b,isAct=true})end
end)_R("game/manager/ActSixYearRedPointManager",function(...)module(...,seeall("lib.Class"),_PS)RpNode=_RS
"redPoint.RpNode"ActSixYearProxy=_RM"activity.actSixyear.ActSixYearProxy"_ins=nil _B(_M,"ins",951)function ctor(a)a.rpNodes
={}a:creatRpNode()a:addNoter()end function addNoter(a)regNotification(g.noteConst.ACT_SIX_YEAR_REFRESH_REDPOINT,a.redPointRecord,
a)end function redPointRecord(a,b)local c=b.data a:resetStateByKey(c)end function onRpNodeRootChange(a,b)local c=a.rpNode_root:getState()
local d=a.rpNode_shop:getState()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SIXYEAR,
isShow=b,isAct=true})end function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)
a:onRpNodeRootChange(b)end)a.rpNode_sign=RpNode:new()a.rpNode_sign:setLeafCheckCallback(function()return g.mainData.sixYearSignData:showRedPoint()
end)a.rpNode_root:addChild(a.rpNode_sign)a.rpNodes[g.festivalConst.ACTIVITY_SIXYEARSIGN]=a.rpNode_sign a.rpNode_boss=
RpNode:new()a.rpNode_boss:setLeafCheckCallback(function()return g.mainData.sixYearBossData:showRedPoint()end)a.rpNode_root:addChild(
a.rpNode_boss)a.rpNodes[g.festivalConst.ACTIVITY_SIXYEARBOSS]=a.rpNode_boss a.rpNode_vip=RpNode:new()a.rpNode_vip:setLeafCheckCallback(
function()return g.mainData.actSixYearVipData:showRedPoint()end)a.rpNode_root:addChild(a.rpNode_vip)a.rpNodes[g.festivalConst.ACTIVITY_SIXYEAR_VIP]
=a.rpNode_vip a.rpNode_fund=RpNode:new()a.rpNode_fund:setLeafCheckCallback(function()return g.mainData.actSixYearFundData:showRedPoint()
end)a.rpNode_root:addChild(a.rpNode_fund)a.rpNodes[g.festivalConst.ACTIVITY_SIXYEAR_FUND]=a.rpNode_fund a.rpNode_shop=
RpNode:new()a.rpNode_shop:setLeafCheckCallback(function()return g.mainData.shopActSixYearData:showRedPoint()end)a.rpNode_root:addChild(
a.rpNode_shop)a.rpNodes[g.festivalConst.ACTIVITY_SIXYEAR_SHOP]=a.rpNode_shop end function getState(a)local tc=rawget(_G,
"TMContext")if tc and tc.isActive and tc.isActive()and tc.withMainGlobals then return tc.withMainGlobals(function()
return a:getState()end)end if not g.mainData.actSixYearData or g.mainData.actSixYearData:isopen()==false then return end
if a.rpNode_root then a.rpNode_root:getState()end end function resetState(a)a.proxy=a.proxy or ActSixYearProxy:ins()a.proxy:actUpdate()
end function resetStateByKey(a,b)if not a.rpNodes[b.key]then return end a.rpNodes[b.key]:updateState()sendNotification(g.noteConst.ACT_SIX_YEAR_PANEL_RP,
b)end _B(_M,"getActBtnStateBykey",3113)end)_R("game/manager/ActStarRedPointManager",function(...)module(...,seeall(
"lib.Class"),_PS)RpNode=_RS"redPoint.RpNode"ActStarProxy=_RM"activityStar.ActStarProxy"_ins=nil _B(_M,"ins",951)function
ctor(a)a.rpNodes={}a:creatRpNode()g.mainData.userdata:bindSetter("level",a.resetState,a)end function getState(a)local tc
=rawget(_G,"TMContext")if tc and tc.isActive and tc.isActive()and tc.withMainGlobals then return tc.withMainGlobals(
function()return a:getState()end)end if not g.mainData.starLevelData or g.mainData.starLevelData:isopen()==false then
return end if a.rpNode_root then a.rpNode_root:getState()end end function resetState(a)local tc=rawget(_G,"TMContext")if
tc and tc.isActive and tc.isActive()and tc.withMainGlobals then return tc.withMainGlobals(function()a.proxy=ActStarProxy:ins()
a.proxy:actUpdate()end)end a.proxy=ActStarProxy:ins()a.proxy:actUpdate()end function creatRpNode(a)a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_rain=RpNode:new()a.rpNode_rain:setLeafCheckCallback(
function()return g.mainData.starRainData:showRedPoint()end)a.rpNode_root:addChild(a.rpNode_rain)a.rpNodes[g.activityStarConst.ACTIVITY_RAIN]
=a.rpNode_rain a.rpNode_level=RpNode:new()a.rpNode_level:setLeafCheckCallback(function()return g.mainData.starLevelData:showRedPoint()
end)a.rpNode_root:addChild(a.rpNode_level)a.rpNodes[g.activityStarConst.ACTIVITY_LEVEL]=a.rpNode_level a.rpNode_code=
RpNode:new()a.rpNode_code:setLeafCheckCallback(function()return g.mainData.starCodeData:showRedPoint()end)a.rpNode_root:addChild(
a.rpNode_code)a.rpNodes[g.activityStarConst.ACTIVITY_CODE]=a.rpNode_code end function getActBtnStateBykey(a,b)if not a.rpNodes[
b]then return false end return a.rpNodes[b]:showRedPoint()end function onRpNodeRootChange(a,b)Logger.showInfo(
"isShow-onRpNodeRootChange-%s",b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_MINGXINGPEIWAN,
isShow=b,isAct=true})end end)_R("game/manager/ActionDisplayManager",function(...)module(...,seeall("lib.Class"),_PS)
lastId=0 classMap=nil _ins=nil _B(_M,"ins",951)function ctor()classMap={}classMap[g.modelConst.MT_ROLE]=require(
"game.sprite.RoleSprite")classMap[g.modelConst.MT_EFFECT]=require("game.sprite.EffectSprite")classMap[g.modelConst.MT_USERSPRITE]
=require("game.sprite.UserRoleSprite")classMap[g.modelConst.MT_NPC]=require("game.sprite.NpcSprite")classMap[g.modelConst.MT_TEMPLATE]
=require("game.sprite.TemplateSprite")classMap[g.modelConst.MT_NORMALEFFECT]=require("game.sprite.NormalEffectSprite")
classMap[g.modelConst.MT_DISCOVER]=require("game.sprite.DiscoverEffectSprite")classMap[g.modelConst.MT_LEGIONBATTLE]=
require("game.sprite.LegionBattleSprite")end function _createUserHeroSpine(a,b)Logger.showTrace("加载spine， Id："..b)return
g.spineSpriteManager:getUserRoleSpineSprite(b)end function getActionSprite(a,b)if b.id and(b.type==g.modelConst.MT_NPC
or b.type==g.modelConst.MT_USERSPRITE)then local c=g.databaseManager.heroReader:getInfoById(b.id)local d=c.spine_id
local e=g.spineSpriteManager:checkHasHeroSpine(d)if e then return a:_createUserHeroSpine(d)end end if(b.type==g.modelConst.MT_ROLE)
then if b.motion_id==nil then Logger.showFatal(string.format("motion Id 不存在%d",b.id))end g.assetManager:loadEffectRes(b)
g.assetManager:loadRoleAudio(b)g.assetManager:loadRoleSkillAudio(b)elseif(b.type==g.modelConst.MT_USERSPRITE or b.type==
g.modelConst.MT_NPC or b.type==g.modelConst.MT_TEMPLATE or b.type==g.modelConst.MT_DISCOVER or b.type==g.modelConst.MT_LEGIONBATTLE)
then g.assetManager:loadRoleRes(b.motion_id)elseif(b.type==g.modelConst.MT_EFFECT)then g.assetManager:loadRes(g.assetManager.getEffectPath(
b.motion_id))elseif(b.type==g.modelConst.MT_NORMALEFFECT)then g.assetManager:loadRes(b.path..b.motion_id)end return a:creatActionSprite(
b)end function creatActionSprite(a,b)local c=classMap[b.type]:new(b)return c end end)_R("game/manager/AdvertiseManager",
function(...)module(...,seeall("lib.Class"),_PS)LEVEL_LIMIT=20 POP_DATA_LEN=20 _ins=nil _B(_M,"ins",951)function ctor(a,
...)a.showAdvTimes=0 a.actRed=false end function initData(a,b)if not g.isSDK or g.SDKUtil.getAppleReviewState()then b()
return end local c="kGetBrowseActive"local d=function(d)g.loadingManager:hideDataLoading(c)a.advData={}a.actData={}a.webActData
={}if d.errornu=="0"and d.noticear[1]then for e,f in ipairs(d.noticear)do if f.type==1 then table.insert(a.actData,f)
elseif f.type==2 then table.insert(a.webActData,f)else table.insert(a.advData,f)end end end a.actRed=a:getBShowAct()b()
end g.loadingManager:showDataLoading(c)g.SDKUtil.getBrowseActive(d)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_LIULANQI,isShow=true})local e=g.localDataManager:getString(g.localDataConst.actAutoPopDate)if
e~=""then a.AutoPopData=cjson.decode(e)else a.AutoPopData={}end end function selectNoticeItem(a,b)local c local d=g.mainData.userdata
for e,f in ipairs(b)do if f.extended_one==""then return f else local h=true for i,j in pairs(f.extended_one)do if i==
"vip"then c=tonumber(j.begin)if c and d.vip<c then h=false end c=tonumber(j["end"])if c and d.vip>=c then h=false end
elseif i=="lv"then c=tonumber(j.begin)if c and d.level<c then h=false end c=tonumber(j["end"])if c and d.level>=c then h
=false end elseif i=="isQuickReg"then local k=g.SDKUtil.userExInfo if k.isConcern==1 then c=tonumber(j.begin)if c==1 and
k.is_fastreg==0 then elseif c==0 and k.is_fastreg==1 then else h=false end else h=false end end end if h then return f
end end end end function getBShowAct(a)if a.actData==nil then return false end local b=a:selectNoticeItem(a.actData)a.actItem
=b if b then return true else return false end end function getActRed(a)return a.actRed end function getNewWebAct(a)if a.webActData
==nil then return false end local b=a:selectNoticeItem(a.webActData)if b then return true else return false end end
function getNewWebData(a)if a:getNewWebAct()then return a.webActData[1]end return nil end function makeActUrl(a,b)local
c={login_name=g.loginHash.feignRoleId,groupid=g.server.groupid,time=g.timeManager:getServerTime(),qid=g.loginHash.qid,
uuid=g.SDKUtil.getDeviceInfo().UUID,time=g.timeManager:getServerTime(),}local d=g.platformUtil:createParaString(c)return
b.."&"..d end function autoPopPanel(a)a:getBShowAct()local b=false local c=a.actItem if c then if c.autoPop==1 then b=
false else if a:checkPoplv(c)then if c.autoPop==2 then local d=g.pid..g.server.groupid local e=a.AutoPopData[d]if not e
then b=true else if e==a:getDateString()then b=false else b=true end end else b=true end else b=false end end else b=
false end if b then a.showAdvTimes=1 a:showWebAct()else a:showAdvertise()end end function checkPoplv(a,b)local c local d
local e=g.mainData.userdata local f=b.extended_one.poplv if f then c=tonumber(f.begin)if c and e.level<c then d=false
end c=tonumber(f["end"])if c and e.level>=c then d=false end else d=true end return d end function savePopDate(a)local b
=a:getDateString()local c=g.pid..g.server.groupid local d=0 for e,f in pairs(a.AutoPopData)do d=d+1 end if d>=
POP_DATA_LEN then local h for i,j in pairs(a.AutoPopData)do h=i break end a.AutoPopData[h]=nil end a.AutoPopData[c]=b g.localDataManager:setString(
g.localDataConst.actAutoPopDate,cjson.encode(a.AutoPopData))end _B(_M,"getDateString",3931)function showAdvertise(a)if a.advData
==nil then elseif a.showAdvTimes==1 then elseif g.mainData.userdata.level<LEVEL_LIMIT then else a.showAdvTimes=1 local b
=a:selectNoticeItem(a.advData)if b~=nil then g.topPanelManager:open(g.panelNameConst.webViewPanel,{url=b.content})end
end end function showWebAct(a)a.actRed=false sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LIULANQI,
isShow=false})sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_MENU_LIULANQI})local b={}
local c=g.config.screenSize b.url=a:makeActUrl(a.actItem.content)b.webW=c.width b.webH=c.height b.webPx=0 b.webPy=0 b.showCloseBtn
="1"b.showBg="0"g.SDKUtil.openCustomWebView(b)a:savePopDate()end end)_R("game/manager/AlertManager",function(...)module(
...,seeall("lib.Class"),_PS)AlertCommonPanel=_RU"alertPanel.AlertCommonPanel"AlertRichTextPanel=_RU
"alertPanel.AlertRichTextPanel"AlertConfirmPanel=_RU"alertPanel.AlertConfirmPanel"AlertRichTextConfirmPanel=_RU
"alertPanel.AlertRichTextConfirmPanel"AlertWithChoosePanel=_RU"alertPanel.AlertWithChoosePanel"loginSwitch={
functionKey_trialRoad_buyFreshTips=false,functionKey_trialRoad_buyRepelTips=false,functionKey_trialRoad_RepelTips=false,
functionKey_dianjian=false,functionKey_national_war_exchange=false,functionKey_first_ride_guwu_fight_1=false,
functionKey_first_ride_guwu_fight_2=false,functionKey_first_ride_guwu_final_1=false,functionKey_first_ride_guwu_final_2=
false,functionKey_superMap_timeTips=false,}_ins=nil _B(_M,"ins",951)function new(a,...)if _ins~=nil then Logger.showFatal(
"AlertManager 是一个单例，不能手动初始化")end return super.new(a,...)end function showAlert(a,b,c,d,e,f,h,i)local j=AlertCommonPanel:new()
j:setData(b,c,d,e,f,h,i)j:setTouchPriority(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ALERTLAYER))g.layerManager.tipsLayer:addChild(
j)end function showRichTextAlert(a,b,c,d,e,f,h,i)local j=AlertRichTextPanel:new()j:setData(b,c,d,e,f,h,i)j:setTouchPriority(
g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ALERTLAYER))g.layerManager.tipsLayer:addChild(j)end
function showRichTextConfirmAlert(a,b,c,d,e)local f=AlertRichTextConfirmPanel:new()f:setData(b,c,d,e)f:setTouchPriority(
g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ALERTLAYER))g.layerManager.tipsLayer:addChild(f)end
function showConfirmAlert(a,b,c,d,e)local f=AlertConfirmPanel:new()f:setData(b,c,d,e)f:setTouchPriority(g.touchPriorityManager:getPriorityByType(
g.touchPriorityManager.ALERTLAYER))g.layerManager.tipsLayer:addChild(f)end function showChooseAlert(a,b)local c=
AlertWithChoosePanel:new()c:setDataToUI(b)c:setTouchPriority(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ALERTLAYER))
g.layerManager.tipsLayer:addChild(c)end function showAlerTips(a,b,c,d,e,f,h,i)local j=nil if b then if loginSwitch[b]==
true then if d then d()end return end if loginSwitch[b]==nil then loginSwitch[b]=false end j=loginSwitch[b]end local k={
loginIsSelect=j,tipDesc=c,confirmCallback=function(a)if b then loginSwitch[b]=a end if d then d()end end,cancleCallBack=
e,functionKey=b,titleTxt=f,isNotTwoBtn=h}if i==nil then k.isOutSideColse=false else k.isOutSideColse=true end g.moduleManager.open(
g.panelNameConst.alertTipsPanel,k)end function showTimeAlerTips(a,b,c,d,e,f,h,i,j)local k=nil if b then if loginSwitch[b]
==true then if d then d()end return end if loginSwitch[b]==nil then loginSwitch[b]=false end k=loginSwitch[b]end local l
={loginIsSelect=k,tipDesc=c,confirmCallback=function(a)if b then loginSwitch[b]=a end if d then d()end end,
cancleCallBack=e,functionKey=b,titleTxt=i,timeDes=f,time=h}if j==nil then l.isOutSideColse=false else l.isOutSideColse=
true end g.moduleManager.open(g.panelNameConst.alertTimeTipsPanel,l)end end)_R("game/manager/AssetManager",function(...)
module(...,seeall("lib.Class"),_PS)_ins=nil function ins(a)_ins=_ins or a:new()_ins.resourceHistory={}_ins.audioResHistory
={}_ins.spriteFrameHistory={}_ins.isLoadingRes=false _ins.currentLoadResNum=0 return _ins end function loadRoleRes(a,b)a:loadRes(
getRolePath(b))return b end function loadEffectRes(a,b)local c=a:getEffectList(b)for d=1,#c do a:loadRes(c[d])end end
function removeEffectRes(a,b)local c=a:getEffectList(b)for d=1,#c do a:removeRes(c[d])end end function
removeEffectResFromList(a,b)for c=1,#b do a:removeRes(b[c])end end function removeHeroRes(a,b)a:removeRes(getRolePath(b))
end function getdefaultSkillArr(a,b)if(b==nil)then return nil end local c={}for d=1,#b do table.insert(c,b[d])end return
c end function getHeroResList(a,b,c)local d=c or{}LuaAssert(b.motion_id,string.format("英雄未填写英雄模型ID,此ID英雄为%d",b.id))table.insert(
d,getRolePath(b.motion_id))for e=1,#b.appear_effect do local f=g.databaseManager.effectReader:getRowById(b.appear_effect[
e]).effect table.insert(d,getEffectPath(f))end for h=1,#b.disappear_effect do local i=g.databaseManager.effectReader:getRowById(
b.disappear_effect[h]).effect table.insert(d,getEffectPath(i))end for j=1,#b.Initial_effects do local k=g.databaseManager.effectReader:getRowById(
b.Initial_effects[j]).effect table.insert(d,getEffectPath(k))end for l=1,#b.change_cloth_id do local m=g.databaseManager.changeClothReader:getRowById(
b.change_cloth_id[l]).resource table.insert(d,getRolePath(m))end return d end function getEffectList(a,b,c,d)local e=g.databaseManager.skillReader
d=a:getdefaultSkillArr(d)local f=c or{}if(d)then for h=1,#d do local i=d[h]local j=i.record a:getSkillEffect(j,f,false,i.pre_add_buffers,
i.final_add_buffers)end else if(b.angry_atk)then local k=e:getRecord(b.angry_atk)a:getSkillEffect(k,f)end if(b.com_atk)
then local l=e:getRecord(b.com_atk)a:getSkillEffect(l,f)end local m=b.com_atk_add for n=1,#m do local o=e:getRecord(m[n])
a:getSkillEffect(o,f)end local p=b.trig_atk for q=1,#p do local r=e:getRecord(p[q])a:getSkillEffect(r,f)end local s=b.passive_ids
for t=1,#s do local u=e:getRecord(s[t])a:getSkillEffect(u,f)end end return f end function getSkillEffect(a,b,c,d,e,f)
local h=g.databaseManager.effectReader for i=1,#b["EFFECT"]do local j=b["EFFECT"][i]for k=1,#j do if((j[k]or 0)~=0)then
local l=h:getRowById(j[k])if(isAllowByEffectType(g.fightConst.effectType_effect))then table.insert(c,getEffectPath(l.effect))
end if(l.effect_tag)then a:loadRes(getEffectPath(l.effect_tag))end end end end if(isAllowByEffectType(g.fightConst.effectType_hit))
then local m=b.hit_effect for n=1,#m do for o=1,#m[n]do if(m[n][o]>0)then local p=getEffectPath(h:getRowById(m[n][o]).effect)
table.insert(c,p)end end end end for q=1,#b["PROCESS"]do local r=b["PROCESS"][q]for s=1,#r do if(r[s]~=0)then local t=h:getRowById(
r[s])if(isAllowByEffectType(g.fightConst.effectType_process))then table.insert(c,getEffectPath(t.effect))end if(t.effect_tag)
then a:loadRes(getEffectPath(t.effect_tag))end end end end for u=1,#b.missile_id_types do local v=g.databaseManager.missileReader:getRowById(
b.missile_id_types[u])if((v.projectile_effect_type or 0)==1)then effect=v.projectile_effect for w=1,#effect do table.insert(
c,getEffectPath(effect[w]))end end end if(b.rage_pic_id and isAllowByEffectType(g.fightConst.effectType_rage_pic))then
local x=g.databaseManager.ragePicReader:getInfoById(b.rage_pic_id)for y=1,#x.play_effect do local z=x.play_effect[y]
local A=h:getRowById(z)if(A.effect_format==1)then table.insert(c,getEffectPath(A.effect))end end end if(b.jointskill_display
and#b.jointskill_display>0)then local B=g.databaseManager.jointSkillDisplay:getRowById(b.jointskill_display[1])for C=1,#
B.head_effect do local D=B.head_effect[C]local E=h:getRowById(D)if(E.effect_format==1)then table.insert(c,getEffectPath(
E.effect))end end local F=h:getRowById(B.show_effect)table.insert(c,getEffectPath(F.effect))for G=1,#B.vice_effect do
local H=B.vice_effect[G]local I=h:getRowById(H)if(I.effect_format==1)then table.insert(c,getEffectPath(I.effect))end end
for J=1,#B.buff_effect do local K=B.buff_effect[J]local L=h:getRowById(K)if(L.effect_format==1)then table.insert(c,
getEffectPath(L.effect))end end table.insert(c,getRolePath(B.vice_name))end if b.darkGold_display then local M=g.databaseManager.darkGoldSkillDisplay:getRowById(
b.darkGold_display)for N=1,M.num do for O,P in ipairs(M["up_effect"..N])do table.insert(c,getEffectPath(P[1]))end for Q,
R in ipairs(M["TEXIE_JINGTOU_SCENCE_EFFECT"..N])do local S=h:getRowById(R[1])table.insert(c,getEffectPath(S.effect))end
end end local T=e or b.pre_add_buffers local U=f or b.final_add_buffers local V={T,U}for W=1,2 do for X=1,#V[W]do local
Y=V[W][X]if(type(V[W][X])=="table")then Y=V[W][X][1]end local Z=g.databaseManager.bufferReader:getInfoById(Y)for aa=1,#Z.last_effect
do local ab=h:getRowById(Z.last_effect[aa])if((ab.effect_format or 0)==1)then table.insert(c,getEffectPath(ab.effect))
end end if(Z.trigger_effect)then local ac=h:getRowById(Z.trigger_effect)table.insert(c,getEffectPath(ac.effect))end end
end if(not d)then local ad=b.child_skill_id local ae=g.databaseManager.skillReader for af=1,#ad do local ag=ae:getRecord(
ad[af])a:getSkillEffect(ag,c)end end end function loadResFromList(a,b,c,d)local e={}for f=1,#b do local g=b[f]if(a.resourceHistory[
g])then a.resourceHistory[g]=a.resourceHistory[g]+1 else a.resourceHistory[g]=1 table.insert(e,g)end end if(c)then c()
end for h=1,#e do local i=e[h]if(d)then a:asyncLoad2(i,1,d)else a:syncLoad(i)end end end function loadRes(a,b,c)if(a.resourceHistory[
b])then a.resourceHistory[b]=a.resourceHistory[b]+1 return else a.resourceHistory[b]=1 end if(c)then a:asyncLoad(b,c)
else a:syncLoad(b)end end function syncLoad(a,b)local c=(function()local a=g.util:getArmatureResPath(table.concat({b,
".png"}));if CCFileUtils:sharedFileUtils():isFileExist(a)then return a end;return g.util:getArmatureResPath(table.concat({
b,".pvr.ccz"}))end)()local d=g.util:getArmatureResPath(table.concat({b,".plist"}))local e=g.util:getArmatureResPath(
table.concat({b,".xml"}))local f=g.isDebug and CCDirector:getCurrentTime()CCArmatureDataManager:sharedArmatureDataManager():addArmatureFileInfo(
c,d,e)local h=g.isDebug and Logger.showInfo("加载资源"..b.."时间消耗:"..(CCDirector:getCurrentTime()-f))end function asyncLoad(a,
b,c)local d=(function()local a=g.util:getArmatureResPath(table.concat({b,".png"}));if CCFileUtils:sharedFileUtils():isFileExist(
a)then return a end;return g.util:getArmatureResPath(table.concat({b,".pvr.ccz"}))end)()local e=g.util:getArmatureResPath(
table.concat({b,".plist"}))local f=g.util:getArmatureResPath(table.concat({b,".xml"}))local function h(...)a.currentLoadResNum
=a.currentLoadResNum-1 if(a.currentLoadResNum<=0)then a.isLoadingRes=false if(c)then c()end end end local i=g.isDebug
and Logger.showInfo("异步加载资源"..b)a.isLoadingRes=true a.currentLoadResNum=a.currentLoadResNum+1 CCArmatureDataManager:sharedArmatureDataManager():addArmatureFileInfoAsync(
d,e,f,h)end function QueueLoadCallback(a,b)local c=table.remove(a.resQueue)if(c)then local d=g.isDebug and Logger.showInfo(
"分帧加载特效资源"..c)a:syncLoad(c)end if(g.isLoadRes and#a.resQueue==0)then g.isLoadRes=false end c=table.remove(a.audioQueue)
if(c)then local e=g.isDebug and Logger.showInfo("分帧加载音效资源"..c)AudioEngine.preloadEffect(c)end if(#a.resQueue+#a.audioQueue
==0)then b()a:stopLoadQueue()return end local f=CCDirector:getCurrentTime()-a.queueLoadtime if(f<1/50)then a:QueueLoadCallback(
b)end end function asyncLoad2(a,b,c,d)a.resQueue=a.resQueue or{}a.audioQueue=a.audioQueue or{}if(c==1)then table.insert(
a.resQueue,b)g.isLoadRes=true else table.insert(a.audioQueue,b)end a._schedulerId=a._schedulerId or CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(
function(...)a.queueLoadtime=CCDirector:getCurrentTime()a:QueueLoadCallback(d)end,0,false)end function removeRes(a,b)if(
not a.resourceHistory[b])then return else a.resourceHistory[b]=a.resourceHistory[b]-1 if(a.resourceHistory[b]<=0)then a.resourceHistory[
b]=nil else return end end local c=g.isDebug and Logger.showInfo("移除资源"..b)local d=g.util:getArmatureResPath(table.concat({
b,".xml"}))local e=(function()local a=g.util:getArmatureResPath(table.concat({b,".png"}));if CCFileUtils:sharedFileUtils():isFileExist(
a)then return a end;return g.util:getArmatureResPath(table.concat({b,".pvr.ccz"}))end)()CCArmatureDataManager:sharedArmatureDataManager():removeArmatureFileInfo(
d)CCTextureCache:sharedTextureCache():removeTextureForKey(e)end function getEffectPath(a)return"MagicEffect/"..a end
function getRolePath(a)return"hero/"..tostring(a or"")end function loadRoleAudio(a,b)if(not AudioEngine.isEffectOpen())
then return end local c=a:getRoleAudioPathList(b)for d=1,#c do a:preloadEffect(c[d])end end function unLoadRoleAudio(a,b)
if(not AudioEngine.isEffectOpen())then return end local c=a:getRoleAudioPathList(b)for d=1,#c do a:unloadEffect(c[d])end
end function loadRoleSkillAudio(a,b)if(not AudioEngine.isEffectOpen())then return end local c=a:getRoleSkillAudioPathList(
b)for d=1,#c do a:preloadEffect(c[d])end end function unLoadRoleSkillAudio(a,b)if(not AudioEngine.isEffectOpen())then
return end local c=a:getRoleSkillAudioPathList(b)for d=1,#c do a:unloadEffect(c[d])end end function loadAudioFromList(a,
b,c,d)local e={}for f=1,#b do path=b[f]if(a.audioResHistory[path])then a.audioResHistory[path]=a.audioResHistory[path]+1
else a.audioResHistory[path]=1 table.insert(e,path)end end if(c)then c()end for h=1,#e do path=e[h]if(d)then a:asyncLoad2(
path,2,d)else AudioEngine.preloadEffect(path)local i=g.isDebug and Logger.showInfo("加载音效"..path)end end end function
removeAudioResFromList(a,b)for c=1,#b do a:unloadEffect(b[c])end end function getRoleAudioPathList(a,b,c)if(not
AudioEngine.isEffectOpen())then return end c=c or{}local d=g.databaseManager.soundReader local e=g.databaseManager.skillReader
if(isAllowByEffectType(g.fightConst.effectType_appear))then for f=1,#b.appear_effect do local h=g.databaseManager.effectReader:getRowById(
b.appear_effect[f]).sound for i=1,#h do table.insert(c,h[i])end end for j=1,#b.disappear_effect do local k=g.databaseManager.effectReader:getRowById(
b.disappear_effect[j]).sound for l=1,#k do table.insert(c,k[l])end end end for m=1,#b.HURT_sound do local n=d:getRecord(
b.HURT_sound[m]).resource table.insert(c,n)end for o=1,#b.FLY_sound do local p=d:getRecord(b.FLY_sound[o]).resource
table.insert(c,p)end for q=1,#b.RISE_sound do local r=d:getRecord(b.RISE_sound[q]).resource table.insert(c,r)end if(b.DEATH_sound)
then local s=d:getRecord(b.DEATH_sound).resource table.insert(c,s)end return c end function getRoleSkillAudioPathList(a,
b,c,d)if(not AudioEngine.isEffectOpen())then return c or{}end local e=g.databaseManager.skillReader local f=c or{}d=a:getdefaultSkillArr(
d)if(d)then for h=1,#d do local i=e:getRecord(d[h].id)local j=d[h]local k=e:getRecord(j.id)a:getSkillAudio(k,f,true,j.pre_add_buffers,
j.final_add_buffers)end else if(b.angry_atk)then local l=e:getRecord(b.angry_atk)a:getSkillAudio(l,f)end if(b.com_atk)
then local m=e:getRecord(b.com_atk)a:getSkillAudio(m,f)end local n=b.com_atk_add for o=1,#n do local p=e:getRecord(n[o])
a:getSkillAudio(p,f)end local q=b.trig_atk for r=1,#q do local s=e:getRecord(q[r])a:getSkillAudio(s,f)end local t=b.passive_ids
for u=1,#t do local v=e:getRecord(t[u])a:getSkillAudio(v,f)end end return f end function getSkillAudio(a,b,c,d,e,f)local
h=g.databaseManager.soundReader for i=1,5 do local j=b["AUDIO"..i]if(j~=nil)then for k=1,#j do local l=h:getRecord(j[k]).resource
table.insert(c,l)end end end effect=b.hit_sound if(effect~=nil)then local m=h:getRecord(effect).resource table.insert(c,
m)end if(b.rage_pic_id)then local n=g.databaseManager.ragePicReader:getInfoById(b.rage_pic_id)for o=1,#n.rage_sound do
table.insert(c,n.rage_sound[o])end end local p=e or b.pre_add_buffers local q=f or b.final_add_buffers local r={p,q}for
s=1,2 do for t=1,#r[s]do local u=r[s][t]if(type(r[s][t])=="table")then u=r[s][t][1]end local v=g.databaseManager.bufferReader:getInfoById(
u)if(v.last_effect[1])then local w=g.databaseManager.effectReader:getRowById(v.last_effect[1])if(#w.sound>0)then for x=1,
#w.sound do table.insert(c,w.sound[x])end end end if(v.buffer_sound)then table.insert(c,v.buffer_sound)end end end if(
not d)then local y=b.child_skill_id local z=g.databaseManager.skillReader for A=1,#y do local B=z:getRecord(y[A])a:getSkillAudio(
B,c)end end end function preloadEffect(a,b)if(a.audioResHistory[b])then a.audioResHistory[b]=a.audioResHistory[b]+1
return end a.audioResHistory[b]=1 AudioEngine.preloadEffect(b)local c=g.isDebug and Logger.showInfo("加载音效"..b)end
function unloadEffect(a,b)if(not a.audioResHistory[b])then return else a.audioResHistory[b]=a.audioResHistory[b]-1 if(a.audioResHistory[
b]<=0)then a.audioResHistory[b]=nil else return end end AudioEngine.unloadEffect(b)local c=g.isDebug and Logger.showInfo(
"移除音效"..b)end function addSpriteFrameByName(a,b)a:addSpriteFrame("jsonUI/uiSourcePkg/"..b)end function
removeSpriteFrameByName(a,b)a:removeSpriteFrame("jsonUI/uiSourcePkg/"..b)end function addSpriteFrame(a,b)local prev=a.spriteFrameHistory[
b]a.spriteFrameHistory[b]=(prev or 0)+1 CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(
b..".plist")if not prev then local c=g.isDebug and Logger.showInfo("添加图集"..b)end end function removeSpriteFrame(a,b)if(not a.spriteFrameHistory[
b])then return end a.spriteFrameHistory[b]=a.spriteFrameHistory[b]-1 if(a.spriteFrameHistory[b]<=0)then a.spriteFrameHistory[
b]=nil else return end CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(b..".plist")local c=g.isDebug
and Logger.showInfo("移除图集"..b)end function unloadAllEffect(a)for b,c in pairs(a.audioResHistory)do AudioEngine.unloadEffect(
b)local d=g.isDebug and Logger.showInfo("移除音效"..b)end a.audioResHistory={}end function removeAllEffect(a)for b,c in
pairs(a.resourceHistory)do local d=g.isDebug and Logger.showInfo("移除资源"..b)local e=g.util:getArmatureResPath(table.concat({
b,".xml"}))local f=(function()local a=g.util:getArmatureResPath(table.concat({b,".png"}));if CCFileUtils:sharedFileUtils():isFileExist(
a)then return a end;return g.util:getArmatureResPath(table.concat({b,".pvr.ccz"}))end)()CCArmatureDataManager:sharedArmatureDataManager():removeArmatureFileInfo(
e)CCTextureCache:sharedTextureCache():removeTextureForKey(f)end a:stopLoadQueue()a.resourceHistory={}end function
stopLoadQueue(a)if a._schedulerId then CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(a._schedulerId)a.resQueue
={}a.audioQueue={}g.isLoadRes=false end a._schedulerId=nil end function removeAllSpriteFrame(a)for b,c in pairs(a.spriteFrameHistory)
do CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(b..".plist")end a.spriteFrameHistory={}
CCTextureCache:sharedTextureCache():removeUnusedTextures()end function info(a)if(true)then return end local b=g.isDebug
and Logger.showInfo("-------当前动画资源信息--------")for c,d in pairs(a.resourceHistory)do local e=g.isDebug and Logger.showInfo(
"当前动画资源"..c.."->"..d)end for f,h in pairs(a.audioResHistory)do local i=g.isDebug and Logger.showInfo("当前音效资源"..f.."->"..
h)end for j,k in pairs(a.spriteFrameHistory)do local l=g.isDebug and Logger.showInfo("当前图集资源"..j.."->"..k)end end end)_R(
"game/manager/BackKeyManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function
_initPauseConfig(a)a._pauseConfig={}a._pauseConfig[g.sceneNameConst.mainScene]=true a._pauseConfig[g.sceneNameConst.arenaCsApplyScene]
=true a._pauseConfig[g.sceneNameConst.createUserScene]=true a._pauseConfig[g.sceneNameConst.fightPrepareScene]=true a._pauseConfig[
g.sceneNameConst.normalFightScene]=true a._pauseConfig[g.sceneNameConst.arenaFightScene]=true a._pauseConfig[g.sceneNameConst.mineFightScene]
=true a._pauseConfig[g.sceneNameConst.robTreasureFightScene]=true a._pauseConfig[g.sceneNameConst.preySpiritFightScene]=
true a._pauseConfig[g.sceneNameConst.friendFightScene]=true a._pauseConfig[g.sceneNameConst.aventureFightScene]=true a._pauseConfig[
g.sceneNameConst.fiendFightScene]=true a._pauseConfig[g.sceneNameConst.normalFightReportScene]=true a._pauseConfig[g.sceneNameConst.passCityFightScene]
=true a._pauseConfig[g.sceneNameConst.loginServerScene]=true a._pauseConfig[g.sceneNameConst.loginBackgroundScene]=true
a._pauseConfig[g.sceneNameConst.loginSuperScene]=true a._pauseConfig[g.sceneNameConst.loginDownloadScene]=true a._pauseConfig[
g.panelNameConst.copySuccessPanel]=true a._pauseConfig[g.panelNameConst.copyFailPanel]=true a._pauseConfig[g.sceneNameConst.worldTeamBattleReportScene]
=true a._pauseConfig[g.panelNameConst.passCityGameOverPanel]=true a._pauseConfig[g.sceneNameConst.awakeCopyFightScene]=
true a._pauseConfig[g.sceneNameConst.arenaCsFightScene]=true a._pauseConfig[g.sceneNameConst.mineCsFightScene]=true a._pauseConfig[
g.sceneNameConst.topKingFightScene]=true a._pauseConfig[g.sceneNameConst.godAnimalFightScene]=true a._pauseConfig[g.sceneNameConst.jossScene]
=true end function _initQuitConfig(a)a._quitConfig={}a._quitConfig[g.sceneNameConst.mainScene]=true a._quitConfig[g.sceneNameConst.loginServerScene]
=true end function continue(a)a._isPause=false end function pause(a)a._isPause=true end function backLogic(a)if a._isPause
then return true end local b=g.moduleManager.moduleManagerController local c=g.moduleManager:getCurrentSceneName()local
d=b.panelManager:getAllPanelByCurScene(c,true)local e=d[1]if e then local f=e:getName()if a._pauseConfig[f]then return
true end if e.backKeyclosePanel then e:backKeyclosePanel()elseif e.close then e:close()else if f then g.moduleManager.close(
f)end end else d=b.sceneManager.sceneMap if a._pauseConfig[c]then if a._quitConfig[c]then return false else return true
end else if(not d)or#d<=1 then _exitTMBeforeMain()g.moduleManager.open((g.sceneNameConst and g.sceneNameConst.mainScene)
or"game.modules.main.MainScene")else local prevEntry=d[#d-1]local prevPath=prevEntry and prevEntry.path if
_isMainlineRootScene(prevPath)then _exitTMBeforeMain()end local h=b.sceneManager:getCurrentScene()if h and h.backKeycloseScene
then h:backKeycloseScene()else g.moduleManager.backScene()end end end end return true end function ctor(a)super.ctor(a)a._exitTime
=0 a._isPause=false a:_initPauseConfig()a:_initQuitConfig()a:addNoter()end function addNoter(a)regNotification(g.noteConst.NOTE_BACK_KEY_CLICK,
a.KeyBackHandler,a)end function KeyBackHandler(a,b)if b.data=="backClicked"then if g.loadingManager:checkHasAnyLoading()
then return end if g.guideManager:getMainGuideRunningState()or g.guideManager:getOnceGuideRunningState()then return end
local c=a:backLogic()if not c then g.SDKUtil.onPressBack()end end end end)_R("game/manager/BackgroundMusicManager",
function(...)module(...,seeall("lib.Class"),_PS)DefaultNameConst="default"_B(_M,"ins",951)function ctor(a)a._config=a:_initConfig()
regNotification(g.noteConst.BACKGROUND_MUSIC_SWITCH,_bgMusicSwitch,a)a.music_index=0 end function playDefaultBgMusic(a)
if a._moduleName==DefaultNameConst then return end sendNotification(g.noteConst.NOTE_MAIN_BACKGROUND_REFRESH)a._moduleName
=DefaultNameConst a:_audioInit()a:_playMainSound()end function _playSounds(a,b)AudioEngine.playMusicByID(b[1],true)end
function _bgMusicSwitch(a,b)local c=AudioEngine.isBackgroundMusicOpen()local d=b.data if c==d then return end if a._moduleName
==DefaultNameConst then AudioEngine.setBackgroundMusicSwitch(d,true)if d then a:_playMainMusic()else a:_stopMainMusic()
end else AudioEngine.setBackgroundMusicSwitch(d)end end function playMusic(a,b,c)if a._moduleName==b then return end if
not b then a:playDefaultBgMusic()return end local d=a._config[b]if d then a._moduleName=b if d.isPlayForSelf then if c
then a:_stopMainSound()c:playBgMusic()else a:playDefaultBgMusic()end return end if(d.soundIds and#d.soundIds>0)then a:_stopMainSound()
a:_playSounds(d.soundIds)end else a:playDefaultBgMusic()end end function checkHasMusicByModuleName(a,b)local c=a._config[
b]if c then if c.isPlayForSelf then return true end if(c.soundIds and#c.soundIds>0)then return true end end return false
end function _initConfig(a)local b={}b[g.panelNameConst.brochureCopyPanel]={soundIds={120030}}b[g.panelNameConst.millionQuizPanel]
={soundIds={100002}}b[g.panelNameConst.copySuccessPanel]={soundIds={120007}}b[g.panelNameConst.copyFailPanel]={soundIds={
120008}}b[g.panelNameConst.copyPanel]={isPlayForSelf=true}b[g.panelNameConst.preySpiritPanel]={soundIds={120013}}b[g.panelNameConst.teamBattleCSPanel]
={soundIds={120034}}b[g.panelNameConst.teamBattleCSBetweenPanel]={soundIds={120034}}b[g.sceneNameConst.teamBattleCSReportScene]
={soundIds={120016}}b[g.sceneNameConst.loginBackgroundScene]={isPlayForSelf=true}b[g.sceneNameConst.loginDownloadScene]={
isPlayForSelf=true}b[g.sceneNameConst.loginServerScene]={isPlayForSelf=true}b[g.panelNameConst.copySelectPanel]={
soundIds={120004}}b[g.sceneNameConst.normalFightScene]={isPlayForSelf=true}b[g.sceneNameConst.arenaFightScene]={
isPlayForSelf=true}b[g.sceneNameConst.unifyWorldFightScene]={isPlayForSelf=true}b[g.sceneNameConst.arenaScene]={soundIds
={120002}}b[g.sceneNameConst.arenaCsApplyScene]={soundIds={120017}}b[g.sceneNameConst.arenaCsMainScene]={soundIds={
120002}}b[g.sceneNameConst.arenaCsCheckScene]={soundIds={120002}}b[g.sceneNameConst.arenaCsFightScene]={isPlayForSelf=
true}b[g.sceneNameConst.rebelScene]={soundIds={120011}}b[g.sceneNameConst.rebelFightScene]={isPlayForSelf=true}b[g.sceneNameConst.robTreasureFightScene]
={isPlayForSelf=true}b[g.sceneNameConst.plunderFightScene]={isPlayForSelf=true}b[g.sceneNameConst.tradeFightScene]={
isPlayForSelf=true}b[g.sceneNameConst.mineFightScene]={isPlayForSelf=true}b[g.sceneNameConst.mineCsFightScene]={
isPlayForSelf=true}b[g.sceneNameConst.mineScene]={soundIds={120006}}b[g.sceneNameConst.mineCsScene]={soundIds={120006}}b[
g.sceneNameConst.copyDailyFightScene]={isPlayForSelf=true}b[g.sceneNameConst.preySpiritFightScene]={isPlayForSelf=true}b[
g.sceneNameConst.mailFightScene]={isPlayForSelf=true}b[g.sceneNameConst.fightReportScene]={isPlayForSelf=true}b[g.sceneNameConst.dotaFightScene]
={isPlayForSelf=true}b[g.sceneNameConst.dotaEliteFightScene]={isPlayForSelf=true}b[g.sceneNameConst.dotaPurgatoryFightScene]
={isPlayForSelf=true}b[g.sceneNameConst.friendFightScene]={isPlayForSelf=true}b[g.sceneNameConst.aventureFightScene]={
isPlayForSelf=true}b[g.sceneNameConst.discoverBossFightScene]={isPlayForSelf=true}b[g.sceneNameConst.godArmCopyFightScene]
={isPlayForSelf=true}b[g.panelNameConst.godArmCopyPanel]={soundIds={120021}}b[g.sceneNameConst.dotaScene]={soundIds={
120003}}b[g.sceneNameConst.bossScene]={isPlayForSelf=true}b[g.panelNameConst.bossOverRankPanel]={soundIds={120007}}b[g.sceneNameConst.fiendFightScene]
={isPlayForSelf=true}b[g.sceneNameConst.createUserScene]={soundIds={120010}}b[g.sceneNameConst.discoverAttackScene]={
isPlayForSelf=true}b[g.sceneNameConst.discoverEliteFightScene]={isPlayForSelf=true}b[g.sceneNameConst.normalFightReportScene]
={isPlayForSelf=true}b[g.panelNameConst.firstFightVideoSoundPanel]={soundIds={120012}}b[g.sceneNameConst.legionCopyFightScene]
={soundIds={110003}}b[g.sceneNameConst.legionBattleMapScene]={soundIds={120015}}b[g.sceneNameConst.legionBattleReadyScene]
={soundIds={120015}}b[g.sceneNameConst.legionBattleFightScene]={soundIds={120016}}b[g.sceneNameConst.legionBattleReportScene]
={soundIds={120016}}b[g.sceneNameConst.robGrainScene]={soundIds={120028}}b[g.sceneNameConst.robGrainFightScene]={
soundIds={110017}}b[g.sceneNameConst.legionManFightScene]={isPlayForSelf=true}b[g.panelNameConst.passCityGameOverPanel]={
isPlayForSelf=true}b[g.panelNameConst.passCityReadyPanel]={soundIds={120018}}b[g.sceneNameConst.passCityScene]={soundIds
={120018}}b[g.sceneNameConst.passCityFightScene]={soundIds={110025}}b[g.sceneNameConst.passCityEliteFightScene]={
soundIds={110025}}b[g.sceneNameConst.worldTeamBattleReportScene]={soundIds={120016}}b[g.sceneNameConst.worldTeamScene]={
soundIds={120019}}b[g.sceneNameConst.crossBattleFightScene]={isPlayForSelf=true}b[g.sceneNameConst.crossBattleScene]={
soundIds={120019}}b[g.sceneNameConst.worldSoloScene]={soundIds={120020}}b[g.sceneNameConst.worldMainBattleScene]={
soundIds={120020}}b[g.sceneNameConst.worldMainBattleScene2]={soundIds={120020}}b[g.sceneNameConst.worldMainBattleScene3]
={soundIds={120020}}b[g.sceneNameConst.godArmEnterScene]={soundIds={120021}}b[g.sceneNameConst.awakeCopyScene]={soundIds
={120023}}b[g.sceneNameConst.awakeCopyFightScene]={soundIds={120024}}b[g.sceneNameConst.topKingScene]={soundIds={120025}}
b[g.panelNameConst.topKingMatchPanel]={soundIds={120025}}b[g.sceneNameConst.topKingFightScene]={soundIds={110009}}b[g.sceneNameConst.godAnimalTowerScene]
={soundIds={120026}}b[g.sceneNameConst.godAnimalFightScene]={soundIds={110009}}b[g.sceneNameConst.kingRoadCopyScene]={
isPlayForSelf=true}b[g.sceneNameConst.kingRoadCopyFightScene]={isPlayForSelf=true}b[g.sceneNameConst.actMonsterNianCopyScene]
={isPlayForSelf=true}b[g.sceneNameConst.actMonsterNianCopyFightScene]={isPlayForSelf=true}b[g.sceneNameConst.pillCopyStronghScene]
={isPlayForSelf=true}b[g.sceneNameConst.pillCopyFightScene]={isPlayForSelf=true}b[g.sceneNameConst.jointSkillCopyStronghScene]
={isPlayForSelf=true}b[g.sceneNameConst.jointSkillCopyFightScene]={isPlayForSelf=true}b[g.sceneNameConst.heroLegendStronghScene]
={isPlayForSelf=true}b[g.sceneNameConst.heroLegendCopyFightScene]={isPlayForSelf=true}b[g.sceneNameConst.legionCrossScene]
={soundIds={120029}}b[g.sceneNameConst.legionCrossBattleScene]={soundIds={120029}}b[g.sceneNameConst.legionCrossBattleReviewScene]
={soundIds={120029}}b[g.panelNameConst.legionCrossMobaiPanel]={soundIds={120029}}b[g.sceneNameConst.brochureCopyFightScene]
={soundIds={110025}}b[g.sceneNameConst.huntDeerMapScene]={soundIds={120030}}b[g.sceneNameConst.huntDeerCityScene]={
soundIds={120030}}b[g.sceneNameConst.huntDeerFightScene]={isPlayForSelf=true}b[g.panelNameConst.babelTowerMainPanel]={
soundIds={120033}}b[g.sceneNameConst.babelTowerScene]={soundIds={120033}}b[g.sceneNameConst.babelTowerFightScene]={
isPlayForSelf=true}b[g.panelNameConst.twinsBattlePanel]={soundIds={120035}}b[g.panelNameConst.twinsBattleMatchPanel]={
soundIds={120035}}b[g.sceneNameConst.twinsBattleFightScene]={soundIds={120036}}b[g.sceneNameConst.royalCityScene]={
soundIds={120037}}b[g.sceneNameConst.royalCityMainScene]={soundIds={120037}}b[g.sceneNameConst.royalCityFightScene]={
isPlayForSelf=true}b[g.sceneNameConst.darkGoldCopyStronghScene]={isPlayForSelf=true}b[g.sceneNameConst.darkGoldCopyFightScene]
={isPlayForSelf=true}b[g.sceneNameConst.chickenCityFightScene]={isPlayForSelf=true}b[g.sceneNameConst.chickenCityScene]={
soundIds={120038}}b[g.panelNameConst.chickenCityRankPanel]={isPlayForSelf=true}b[g.panelNameConst.chickenCityPanel]={
isPlayForSelf=true}b[g.sceneNameConst.chessScene]={soundIds={120037}}b[g.sceneNameConst.chessFightScene]={soundIds={
110020}}b[g.sceneNameConst.trialRoadScene]={soundIds={120039}}b[g.panelNameConst.trialRoadEndPanel]={soundIds={120039}}b[
g.sceneNameConst.trialRoadFightScene]={soundIds={110012}}b[g.sceneNameConst.classicsWarScene]={soundIds={120040}}b[g.sceneNameConst.classicsWarFightScene]
={soundIds={120041}}b[g.sceneNameConst.statueCopyStronghScene]={isPlayForSelf=true}b[g.sceneNameConst.statueCopyFightScene]
={isPlayForSelf=true}b[g.sceneNameConst.devilCopyScene]={soundIds={120042}}b[g.sceneNameConst.devilCopyFightScene]={
isPlayForSelf=true}b[g.sceneNameConst.soaringCopyScene]={soundIds={120042}}b[g.sceneNameConst.soaringCopyFightScene]={
isPlayForSelf=true}b[g.panelNameConst.godAnimalExploreMainPanel]={soundIds={120026}}b[g.sceneNameConst.nationalWarMapScene]
={soundIds={120043}}b[g.sceneNameConst.nationalWarCityInfoScene]={soundIds={120026}}b[g.sceneNameConst.nationalWarBattleReportScene]
={soundIds={120016}}b[g.sceneNameConst.unifyWorldMainScene]={soundIds={120043}}b[g.sceneNameConst.unifyWorldMapScene]={
soundIds={120043}}b[g.sceneNameConst.unifyWorldMemberInfoScene]={soundIds={120043}}b[g.panelNameConst.unifyWorldEndPanel]
={soundIds={120044}}b[g.panelNameConst.firstRideSignPanel]={soundIds={120026}}b[g.panelNameConst.firstRideGroupPanel]={
soundIds={120026}}b[g.panelNameConst.firstRideFightPanel]={soundIds={120027}}b[g.panelNameConst.firstRideCheerPanel]={
soundIds={120026}}b[g.panelNameConst.firstRideLikePanel]={soundIds={120026}}b[g.panelNameConst.enterViewMainPanel]={
soundIds={120048}}b[g.sceneNameConst.superMapScene]={isPlayForSelf=true}b[g.sceneNameConst.pillCopyScene]={soundIds={
120004}}b[g.sceneNameConst.darkGoldCopyScene]={soundIds={120004}}b[g.sceneNameConst.jointSkillCopyScene]={soundIds={
120004}}b[g.sceneNameConst.statueCopyScene]={soundIds={120004}}return b end function refreshDefaultSound(a,b,c)a:setDefaultSound(
b,c)if a._mainSoundPlaying then a:_stopMainSound()a:_playMainSound()end end function setDefaultSound(a,b,c)a._music_id=b
a._effect_id=c a._music_list=a:_getMusicList()a:_countIndex()a._music_delay=g.databaseManager.musicReader:getRowById(a._music_id).time_delay
end function _audioInit(a)if a._isInit then return end a._isInit=true if not a._music_id then a:setDefaultSound(120031,
116)end if#a._music_list<2 then Logger.showFatal("主城背景音至少配两个")return end a.music_time_id=-1 a.time_type=0 a._effect_thread_id
=nil end function _getMusicList(a)local b=g.databaseManager.musicReader:getRowById(a._music_id).resource local c=g.databaseManager.musicReader:getRowById(
a._music_id).music_time local d={}local e=#b for f=1,e do local h={}h.music=b[f]h.time=c[f]table.insert(d,h)end return d
end function _playMainSound(a)a._mainSoundPlaying=true a:_playMainEffect()a:_playMainMusic()end function _stopMainSound(
a)if not a._mainSoundPlaying then return end a._mainSoundPlaying=false a:_stopMainEffect()a:_stopMainMusic()end function
_playMainEffect(a)a._effect_thread_id=AudioEngine.playEffectByID(a._effect_id,true)end function _stopMainEffect(a)if a._effect_thread_id
then AudioEngine.stopEffect(a._effect_thread_id)end a._effect_thread_id=nil end function _playMainMusic(a)local b=a._music_list[
1].music local c=a._music_list[1].time if a.music_index~=0 then b=a._music_list[a.music_index].music c=a._music_list[a.music_index].time
else table.remove(a._music_list,1)end a:_countIndex()a:_playMainMusicCore(b,c)end function _playMainMusicCore(a,b,c)
AudioEngine.playMusic(b,false)a.time_type=0 a:_addSoundTimer(c)end function _stopMainMusic(a)a:_removeSoundTimer()
AudioEngine.stopMusic()end function _countIndex(a)a.music_index=a.music_index+1 if a.music_index>#a._music_list then a.music_index
=1 end end function _addSoundTimer(a,b)a:_removeSoundTimer()a.music_time_id=g.timerManager:addTimer(b,a._onSoundTimerHandler,
nil,1,a)end function _removeSoundTimer(a)if a.music_time_id and a.music_time_id>0 then a.music_time_id=g.timerManager:removeTimer(
a.music_time_id)end end function _onSoundTimerHandler(a)local b=a._music_delay local c=a._music_list[a.music_index].music
if a.time_type==0 then a.time_type=1 a:_stopMainMusic()a:_addSoundTimer(b)else a.time_type=0 b=a._music_list[a.music_index].time
a:_playMainMusicCore(c,b)a:_countIndex()end end function addConfig(a,b)if a._tmConfig~=nil then return true end a._tmConfig
={}for c,d in pairs(b)do a._config[c]=d end end end)_R("game/manager/BagManager",function(...)module(...,seeall(
"lib.Class"),_PS)BagConsts=_RM"bag.BagConst.BagConsts"dbBagConfig=nil _ins=nil _B(_M,"ins",951,"new",2893)function ctor(
a,...)super.ctor(a,...)a.dbBagConfig=g.databaseManager.bagDBReader:getAllBagConfig()a.bagPanels={}a.bagPanels[BagConsts.DB_BAG_ITEM]
={g.panelNameConst.bagItemPanel,1}a.bagPanels[BagConsts.DB_BAG_ARM]={g.panelNameConst.bagArmPanel,1}a.bagPanels[
BagConsts.DB_BAG_FRAGMENT]={g.panelNameConst.bagArmPanel,2}a.bagPanels[BagConsts.DB_BAG_TREASURE]={g.panelNameConst.bagTreasurePanel,
1}a.bagPanels[BagConsts.DB_BAG_TREASURE_FRAGMENT]={g.panelNameConst.bagTreasurePanel,2}a.bagPanels[BagConsts.DB_BAG_HERO]
={g.panelNameConst.bagSoulPanel,1}a.bagPanels[BagConsts.DB_BAG_SOUL]={g.panelNameConst.bagSoulPanel,2}a.bagPanels[
BagConsts.DB_BAG_AWAKE]={g.panelNameConst.bagAwakePanel,1}a.bagPanels[BagConsts.DB_BAG_AWAKE_FRAGMENT]={g.panelNameConst.bagAwakePanel,
2}a.bagPanels[BagConsts.DB_BAG_SPIRIT]={g.panelNameConst.bagSpiritPanel,1}a.bagPanels[BagConsts.DB_BAG_PET]={g.panelNameConst.bagPetPanel,
1}a.bagPanels[BagConsts.DB_BAG_PET_FRAGMENT]={g.panelNameConst.bagPetPanel,2}a.bagPanels[BagConsts.DB_BAG_GOD]={g.panelNameConst.bagGodPanel,
1}a.bagPanels[BagConsts.DB_BAG_GOD_FRAGMENT]={g.panelNameConst.bagGodPanel,2}a.bagPanels[BagConsts.DB_BAG_GOD_ANIMAL]={g.panelNameConst.bagGodAnimalPanel,
1}a.bagPanels[BagConsts.DB_BAG_GOD_ANIMAL_FRAGMENT]={g.panelNameConst.bagGodAnimalPanel,2}a.bagPanels[BagConsts.DB_BAG_HERO_LEGEND]
={g.panelNameConst.bagHeroLegendPanel,1}a.bagPanels[BagConsts.DB_BAG_HERO_LEGEND_FRAGMENT]={g.panelNameConst.bagHeroLegendPanel,
2}a.bagPanels[BagConsts.DB_BAG_GEM]={g.panelNameConst.bagGemPanel,1}a.bagPanels[BagConsts.DB_BAG_YANWU]={g.panelNameConst.bagYanWuPanel,
1}a.bagPanels[BagConsts.DB_BAG_YANWU_SOUL]={g.panelNameConst.bagYanWuPanel,3}a.bagPanels[BagConsts.DB_BAG_COUNSELLOR_ARM]
={g.panelNameConst.bagCounsellorArmPanel,3}a.bagPanels[BagConsts.DB_BAG_TOP_ANIMAL]={g.panelNameConst.bagTopAnimalPanel,
1}a.bagPanels[BagConsts.DB_BAG_TOP_ANIMAL_FRAGMENT]={g.panelNameConst.bagTopAnimalPanel,2}a.openSwitchTb={}a.openSwitchTb[
BagConsts.DB_BAG_PET]=g.openSwitchConst.NODE_74 a.openSwitchTb[BagConsts.DB_BAG_GOD]=g.openSwitchConst.NODE_94 end
function findDbBagConfigById(a,b)return a.dbBagConfig[b]end _B(_M,"openBagById",6789)end)_R(
"game/manager/BallisticManager",function(...)module(...,_PS)classMap=nil bulletArray={}function init()classMap={}
classMap[g.bullisticConst.BT_LINE]=require("game.battle.ballistic.LineTrack")classMap[g.bullisticConst.BT_PARABOLA]=
require("game.battle.ballistic.ParabolaTrack")classMap[g.bullisticConst.BT_SCALE]=require(
"game.battle.ballistic.FlexibleTrack")classMap[g.bullisticConst.BT_BOUNCE]=require("game.battle.ballistic.BounceTrack")
end function clearData()bulletArray={}end function getBallisticTrack(a,b)if(not classMap)then init()end if(not classMap[
a])then return nil end local c=classMap[a]:new(b)return c end function addBullet(a,b,c,d)local e=g.databaseManager.missileReader:getRowById(
a.record.missile_ids[c])local function f(c,d)local f={}f.skill=a f.missiledata=e f.target=c f.hurtNum=b f.indexNum=d if((
e.projectile_effect_type or 0)==0)then f.path="gameImage/fightImage/"..e.projectile_effect[getDZJRandom(1,#e.projectile_effect)]
else f.motion_id=e.projectile_effect[getDZJRandom(1,#e.projectile_effect)]end local h=getBallisticTrack(e.projectile_track_type,
f)bulletArray[h]=h sendNotification(g.fightNote.FN_CREATEBULLET,{bullet=h})if(e.particle_effect)then h:addParticle(e.particle_effect)
end end local h=e.delay_time or 0 local i=function()if(e.projectile_base_type==1)then for b=1,#a.skillData.arrReaction
do f(_FIGHTLOGIC:getHeroByID(a.skillData.arrReaction[b].def),b)end else f()end end if d and h>0 then g.util:performWithDelay(
d,function()i()end,h/60)else i()end end function removeBullet(a,b,c)bulletArray[a]=nil if(b)then c=c or 0.5 a:fadeOutAndRemove(
c,true)else a:weakRemove()end end function removeAllBullet()for a,b in pairs(bulletArray)do if(not tolua.isnull(b))then
b:weakRemove()end end bulletArray={}end end)_R("game/manager/BaseTickTimerManager",function(...)module(...,seeall(
"lib.Class"),_PS)function creatTimer(a,b,c,d,e,f,g,h)return{id=a,interval=b,onTimer=c,onTimerComplete=d,repeatNum=e,
onTimerParams=f,onTimerCompleteParams=g,delay=h,}end function createNewId(a)a.lastId=a.lastId+1 return a.lastId end
function _initTickState(a)a._killed=false a.pause=false a.lastId=0 a.timeMark={}a.handlerMap={}a.idArr={}a.delayTimer=
nil a.pauseStart=nil a.pauseTimerTable=nil a.scheduler=CCDirector:sharedDirector():getScheduler()end function insertTime(
a,b,c)c.time=b local d=a.handlerMap[b]if d~=nil then table.insert(d,c)return end a.handlerMap[b]={c}local e=#a.timeMark
if e==0 or a.timeMark[e]<b then a.timeMark[e+1]=b else for f=1,e do if a.timeMark[f]>=b then if a.timeMark[f]>b then
table.insert(a.timeMark,f,b)end break end end end end function _tickTimers(a,b)while not a._killed and#a.timeMark~=0 do
if b>a.timeMark[1]then local c=a.timeMark[1]table.remove(a.timeMark,1)local d=a.handlerMap[c]a.handlerMap[c]=nil while
not a._killed and d and#d>0 do local e=d[1]table.remove(d,1)if a.idArr[e.id]~=nil then if e.repeatNum==0 then a:insertTime(
c+e.interval,e)if e.onTimer then e.onTimer(e.onTimerParams)end elseif e.repeatNum>1 then e.repeatNum=e.repeatNum-1 a:insertTime(
c+e.interval,e)if e.onTimer then e.onTimer(e.onTimerParams)end elseif e.repeatNum==1 then a.idArr[e.id]=nil if e.onTimer
then e.onTimer(e.onTimerParams)end if not a._killed and e.onTimerComplete then e.onTimerComplete(e.onTimerCompleteParams)
end end end end else break end end end function removeTimer(a,b)if not a.idArr or b==nil or a.idArr[b]==nil then return-
1 end local c=a.idArr[b]a.idArr[b]=nil local d=c.time local e=a.handlerMap and a.handlerMap[d]or nil if e~=nil then for
f,g in ipairs(e)do if g==c then table.remove(e,f)break end end if#e==0 then a.handlerMap[d]=nil for h,i in ipairs(a.timeMark)
do if i==d then table.remove(a.timeMark,h)break end end end end return-1 end function killTimer(a)a._killed=true local b
=a.scheduler or CCDirector:sharedDirector():getScheduler()if a._schedulerId~=nil and b then b:unscheduleScriptEntry(a._schedulerId)
end a._schedulerId=nil a.timeMark={}a.handlerMap={}a.idArr={}a.frameHandlerMap=nil a.pauseTimerTable=nil a.pauseStart=
nil a.delayTimer=nil a.pause=false if a._onKillSingleton then a:_onKillSingleton()end end end)_R(
"game/manager/BattleManager",function()return function(...)module(...,seeall("lib.Class"),_PS)FightProxy=require(
"game.battle.fight.FightProxy")MainCoinBarManager=require("game.manager.MainCoinBarManager")GuideConst=_RC"GuideConst"
_isTM=false _ins=nil local function _sceneConst(a)return(a._isTM and g.sceneNameConst_TM)or g.sceneNameConst end local
function _netConst(a)return(a._isTM and g.netConst_TM)or g.netConst end _M=getfenv(1)_B(_M,"ins",4937)function ctor(a,b)
super.ctor(a,b)a.copyMap={}a.copyMap[g.fightConst.COPY_TEST]=function(b)a:_creatTestFight(b)end a.copyMap[g.fightConst.COPY_NORMAL]
=function(b)a:_creatNormalCopyFight(b)end a.copyMap[g.fightConst.COPY_ARENA]=function(b)a:_createArenaFight(b)end a.copyMap[
g.fightConst.FIRST_RIDE_FIGHT]=function(b)a:_createFirstRideFight(b)end a.copyMap[g.fightConst.TM_ARENA_FIGHT]=function(
b)a:_createTmArenaFight(b)end a.copyMap[g.fightConst.COPY_PLUNDER]=function(b)a:_createPlungerFight(b)end a.copyMap[g.fightConst.COPY_TRADE]
=function(b)a:_createTradeFight(b)end a.copyMap[g.fightConst.COPY_MONSTER]=function(b)a:_creatMonsterFight(b)end a.copyMap[
g.fightConst.COPY_ROBTREASURE]=function(b)a:_createRobTreasureFight(b)end a.copyMap[g.fightConst.COPY_FRIEND]=function(b)
a:_createFriendFight(b)end if a._isTM then a.copyMap[g.fightConst.TM_COPY_FRIEND]=function(b)a:_createTmFriendFight(b)
end end a.copyMap[g.fightConst.COPY_MINE]=function(b)a:_createMineFight(b)end a.copyMap[g.fightConst.COPY_DAILY]=
function(b)a:_createDailyCopyFight(b)end a.copyMap[g.fightConst.COPY_AVENTURE]=function(b)a:_creatAventureFight(b)end a.copyMap[
g.fightConst.COPY_REPORT]=function(b)a:_creatFightReport(b)end a.copyMap[g.fightConst.COPY_LOSE_REPORT]=function(b)a:_creatLoseFightReport(
b)end a.copyMap[g.fightConst.COPY_LEGION]=function(b)a:_createLegionCopyFight(b)end a.copyMap[g.fightConst.COPY_DOTA]=
function(b)a:_creatDotaFight(b)end a.copyMap[g.fightConst.COPY_DOTA_ELITE]=function(b)a:_creatDotaEliteFight(b)end a.copyMap[
g.fightConst.COPY_FIEND]=function(b)a:_creatFiendFight(b)end a.copyMap[g.fightConst.COPY_DISCOVER]=function(b)a:_creatDiscoverFight(
b)end a.copyMap[g.fightConst.REBEL]=function(b)a:_creatRebelFight(b)end a.copyMap[g.fightConst.NORMAL_REPORT]=function(b)
a:_creatNormalReportFight(b)end a.copyMap[g.fightConst.PREY_SPIRIT_FIGHT]=function(b)a:_creatPreySpiritFight(b)end a.copyMap[
g.fightConst.ARENA_CS_FIGHT]=function(b)a:_createArenaCsFight(b)end a.copyMap[g.fightConst.LEGION_MAN_FIGHT]=function(b)
a:_createLegionManFight(b)end a.copyMap[g.fightConst.PASS_CITY_FIGHT]=function(b)a:_createPassCityFight(b)end a.copyMap[
g.fightConst.CROSS_BATTLE_FIGHT]=function(b)a:_createCrossBattleFight(b)end a.copyMap[g.fightConst.MINECS]=function(b)a:_createMineCsFight(
b)end a.copyMap[g.fightConst.GOD_ARM_COPY_FIGHT]=function(b)a:_createGodArmCopyFight(b)end a.copyMap[g.fightConst.TOP_KING_FIGHT]
=function(b)a:_createTopKingFight(b)end a.copyMap[g.fightConst.COPY_GOD_ANIMAL]=function(b)a:_creatGodAnimalFight(b)end
a.copyMap[g.fightConst.COPY_KINGROAD_FIGHT]=function(b)a:_creatKingRoadCopyFight(b)end a.copyMap[g.fightConst.ROB_GRAIN_FIGHT]
=function(b)a:_creatRobGrainFight(b)end a.copyMap[g.fightConst.COPY_HERO_LEGEND]=function(b)a:_creatHeroLegendCopyFight(
b)end a.copyMap[g.fightConst.BROCHURE_COPY]=function(b)a:_creatBrochureCopyFight(b)end a.copyMap[g.fightConst.HUNT_DEER_FIGHT]
=function(b)a:_createHuntDeerFight(b)end a.copyMap[g.fightConst.SOUL_GENERAL_FIGHT]=function(b)a:_createSoulGeneralFight(
b)end a.copyMap[g.fightConst.COPY_BABEL_TOWER]=function(b)a:_createBabelTowerFight(b)end a.copyMap[g.fightConst.COPY_DISCOVER_ELITE]
=function(b)a:_createDiscoverEliteFight(b)end a.copyMap[g.fightConst.COPY_DOTA_PURGATORY]=function(b)a:_createDotaPurgatoryFight(
b)end a.copyMap[g.fightConst.PILL_COPY]=function(b)a:_createPillCopyFight(b)end a.copyMap[g.fightConst.MONSTER_NIAN_FIGHT]
=function(b)a:_createActMonsterNianFight(b)end a.copyMap[g.fightConst.TWINS_BATTLE]=function(b)a:_createTwinsBattleFight(
b)end a.copyMap[g.fightConst.JOINTSKILL_COPY]=function(b)a:_createJointSkillCopyFight(b)end a.copyMap[g.fightConst.CHICKENCITY_COPY]
=function(b)a:_createChickenCityCopyFight(b)end a.copyMap[g.fightConst.DARKGOLD_COPY]=function(b)a:_createDarkGoldCopyFight(
b)end a.copyMap[g.fightConst.ROYALCITY_FIGHT]=function(b)a:_createRoyalCityFight(b)end a.copyMap[g.fightConst.CHESS_FIGHT]
=function(b)a:_playChessFight(b)end a.copyMap[g.fightConst.PASS_CITY_ELITE_FIGHT]=function(b)a:_playPassCityEliteFight(b)
end a.copyMap[g.fightConst.TRIALROAD_FIGHT]=function(b)a:_createTrialRoadFight(b)end a.copyMap[g.fightConst.STATUE_COPY_FIGHT]
=function(b)a:_createStatueCopyFight(b)end a.copyMap[g.fightConst.DEVIL_COPY_FIGHT]=function(b)a:_createDevilCopyFight(b)
end a.copyMap[g.fightConst.UNIFY_WORLD_FIGHT]=function(b)a:_createUnifyWorldFight(b)end a.copyMap[g.fightConst.SOARING_COPY_FIGHT]
=function(b)a:_createSoaringCopyFight(b)end a.copyMap[g.fightConst.SIXYEAR_BOSS_COPY_FIGHT]=function(b)a:_createSisYearBossCopyFight(
b)end a.copyMap[g.fightConst.LEGION_CROSS_FREIGHT_ROB]=function(b)a:_createLegionCrossFreightRobFight(b)end if a._isTM
then a.copyMap[g.fightConst.TM_CLEANBATTLE_BOSS_CHALLENGE]=function(b)a:_createClanBattleBossFight(b)end else a.copyMap[
g.fightConst.CLEANBATTLE_BOSS_CHALLENGE]=function(b)a:_createClanBattleBossFight(b)end end a.proxy=FightProxy:ins()end
function creatFight(a,b,c)_G.__script_args={}a:dataReady(b,c)g.spineSpriteManager:clearSpineCache()end function
dataReady(a,b,c)MainCoinBarManager:ins():hide()if a.copyMap[b]then a.copyMap[b](c)else Logger.showFatal(b.."战斗类型不存在")end
end function createCopyJumpData(a)local b=g.mainData.userdata.currentConfig["copy_jump1"]local c=g.mainData.userdata.currentConfig[
"copy_jump2"]local d=g.mainData.userdata.currentConfig["copy_jump_lv"]local e=nil if(g.mainData.userdata.level>=b[2]or g.mainData.userdata.vip
>=b[3])then e={}e["isJump"]=true e["jumpRound"]=b[1]-1 if e["jumpRound"]>0 then e["jumpConditionStr"]=string.format(lang(
"translate_1185"),g.util:getChineseByNum(e["jumpRound"]))end elseif(g.mainData.userdata.level>=c[2]or g.mainData.userdata.vip
>=c[3])then e={}e["isJump"]=true e["jumpRound"]=c[1]-1 if e["jumpRound"]>0 then e["jumpConditionStr"]=string.format(lang(
"translate_1186"),b[3],g.util:getChineseByNum(e["jumpRound"]))end elseif(g.mainData.userdata.level>=d[2]or g.mainData.userdata.vip
>=d[3])then e={}e["isJump"]=true e["jumpRound"]=d[1]-1 e["jumpConditionStr"]=string.format(lang("translate_1187"),c[2],c[
3],g.util:getChineseByNum(c[1]))end return e end function _creatTestFight(a,b)g.moduleManager.open(g.sceneNameConst.testFightScene)
end function _creatNormalCopyFight(a,b)g.moduleManager.open(_sceneConst(a).normalFightScene,{id=b.id,isReport=false,
isFirstFight=b.isFirstFight},b.id~=GuideConst.FIRST_COPY_ID)end function _creatMonsterFight(a,b)g.moduleManager.open(g.sceneNameConst.normalFightScene,
false,true)end function _creatDotaFight(a,b)a.proxy:setFightData(b)if(not b["isJump"])then local c=a:createCopyJumpData()
if(c)then a.proxy:setFightBaseData(c)end end g.moduleManager.open(_sceneConst(a).dotaFightScene,false,true)end function
_creatDotaEliteFight(a,b)a.proxy:setFightData(b)if(not b["isJump"])then local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(
c)end end g.moduleManager.open(_sceneConst(a).dotaEliteFightScene,false,true)end function _playPassCityEliteFight(a,b)a.proxy:setFightData(
b)if(not b["isJump"])then local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(c)end end g.moduleManager.open(
g.sceneNameConst.passCityEliteFightScene,false,true)end function _createGodArmCopyFight(a,b)if(not b["isJump"])then
local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(c)end end g.moduleManager.open(g.sceneNameConst.godArmCopyFightScene,
b,true)end function _createArenaFight(a,b)g.moduleManager.open(g.sceneNameConst.arenaFightScene,b,true)end function
_createFirstRideFight(a,b)g.moduleManager.open(g.sceneNameConst.firstRideFightScene,b,true)end function
_createTmArenaFight(a,b)g.moduleManager.open(g.sceneNameConst.tmArenaFightScene,b,true)end function
_createUnifyWorldFight(a,b)g.moduleManager.open(g.sceneNameConst.unifyWorldFightScene,b,true)end function
_createPlungerFight(a,b)g.moduleManager.open(g.sceneNameConst.plunderFightScene,false,true)end function
_createTradeFight(a,b)g.moduleManager.open(g.sceneNameConst.tradeFightScene,false,true)end function _openFriendFight(a,b,
c)a.proxy:clearData()a.proxy:decodeFightReport(b["fightReport"])a.proxy:setFightOperateType({1,1,1,1,1,1})local d={}d[
"bgPic"]=g.databaseManager.currentConfigReader:getConfig()["friend_battle_pic"]d["isJump"]=true if a._isTM then d[
"isTimeMachineAtt"]=true end a.proxy:setFightBaseData(d)local e=a.proxy:getUserInfo()b["myInfo"]["fc"]=e["1"].fight_force
b["myInfo"]["generalBookAttrFightForce"]=e["1"].generalBookAttrFightForce b["oppoInfo"]["fc"]=e["2"].fight_force b[
"oppoInfo"]["generalBookAttrFightForce"]=e["2"].generalBookAttrFightForce g.moduleManager.open(c,b,true)end function
_createFriendFight(a,b)a:_openFriendFight(b,_sceneConst(a).friendFightScene)end function _createRobTreasureFight(a,b)g.moduleManager.open(
g.sceneNameConst.robTreasureFightScene,false,true)end function _createMineFight(a,b)g.moduleManager.open(g.sceneNameConst.mineFightScene,
b,true)end function _creatRobGrainFight(a,b)g.moduleManager.open(g.sceneNameConst.robGrainFightScene,b,true)end function
_createDailyCopyFight(a,b)if(not b["isJump"])then local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(c)end
end g.moduleManager.open(_sceneConst(a).copyDailyFightScene,b,true)end function _createDiscoverEliteFight(a,b)a.proxy:setFightData(
b)if(not b["isJump"])then local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(c)end end g.moduleManager.open(
g.sceneNameConst.discoverEliteFightScene,false,true)end function _createDotaPurgatoryFight(a,b)a.proxy:setFightData(b)if(
not b["isJump"])then local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(c)end end g.moduleManager.open(
_sceneConst(a).dotaPurgatoryFightScene,false,true)end function _creatPreySpiritFight(a,b)g.moduleManager.open(g.sceneNameConst.preySpiritFightScene,
b,true)end function _createPassCityFight(a,b)g.moduleManager.open(g.sceneNameConst.passCityFightScene,b,true)end
function _createArenaCsFight(a,b)g.moduleManager.open(g.sceneNameConst.arenaCsFightScene,b,true)end function
_createLegionManFight(a,b)a.proxy:clearData()a.proxy:setFightData(b["ret"])local c={}c["bgPic"]=b["bgPic"]c[
"isShowBarrage"]=b["isShowBarrage"]c["isShowBarrageBtn"]=b["isShowBarrageBtn"]c["isJump"]=true if b["isFirst"]==true and(
b["isJump"]==false)then c["jumpConditionStr"]=g.databaseManager.randArmyConfigReader:getRowById(1).skip_des end a.proxy:setFightBaseData(
c)a.proxy:setFightOperateType({1,1,1,1,1,1})g.moduleManager.open(g.sceneNameConst.legionManFightScene,b.info,true)end
function _creatGodAnimalFight(a,b)local c=b["ret"]["battleRecord"]a.proxy:decodeFightReport(c)a.proxy:setFightOperateType({
1,1,1,1,1,1})local d={}d["bgPic"]=b["battle_bg"]d["isJump"]=true a.proxy:setFightBaseData(d)g.moduleManager.open(g.sceneNameConst.godAnimalFightScene,{
data_info=b["data_info"],result=b["ret"]["result"]},true)end function _createBabelTowerFight(a,b)local c=b["ret"][
"record"]a.proxy:decodeFightReport(c)a.proxy:setFightOperateType({1,1,1,1,1,1})local d={}d["bgPic"]={9}d["isJump"]=true
a.proxy:setFightBaseData(d)g.moduleManager.open(g.sceneNameConst.babelTowerFightScene,{npc=b["npc"],reward=b["ret"][
"reward"],result=b["ret"]["result"]},true)end function _creatAventureFight(a,b)a.proxy:clearData()a.proxy:setFightData(b)
local c={}c["bgPic"]=b["battle_bg"]c["isJump"]=true c["isHidePauseBtn"]=true a.proxy:setFightBaseData(c)g.moduleManager.open(
g.sceneNameConst.aventureFightScene,b,true)end function _creatFightReport(a,b)a.proxy:decodeFightReport(b["fightReport"])
a.proxy:setFightOperateType({1,1,1,1,1,1})if a._isTM then a.proxy._fightBaseData.isTimeMachineAtt=true end g.moduleManager.open(
_sceneConst(a).fightReportScene,b,true)end function _creatLoseFightReport(a,b)a.proxy:clearData()a.proxy:decodeFightReport(
b["fightReport"])a.proxy:setFightOperateType({1,1,1,1,1,1})local c={}c["bgPic"]=b["battle_bg"]c["isJump"]=true if a._isTM
then c["isTimeMachineAtt"]=true end a.proxy:setFightBaseData(c)g.moduleManager.open(_sceneConst(a).fightReportScene,b,
true)end function _createLegionCopyFight(a,b)local c=b["battleRecord"]a.proxy:decodeFightReport(c)a.proxy:setFightOperateType({
1,1,1,1,1,1})local d={}d["bgPic"]=b["battle_bg"]d["isJump"]=true a.proxy:setFightBaseData(d)g.moduleManager.open(g.sceneNameConst.legionCopyFightScene,
b,true)end function _creatDiscoverFight(a,b)a.proxy:clearData()a.proxy:setFightData(b["ret"])local c={}c["bgPic"]=b[
"battle_bg"]c["isJump"]=b["isJump"]c["jumpConditionStr"]=b["jumpConditionStr"]a.proxy:setFightBaseData(c)g.moduleManager.open(
g.sceneNameConst.discoverBossFightScene,b,true)end function _creatFiendFight(a,b)local c=b["battle_info"]a.proxy:decodeFightReport(
c)a.proxy:setFightOperateType({1,1})local d={}d["bgPic"]=b["battle_bg"]d["isJump"]=true a.proxy:setFightBaseData(d)g.moduleManager.open(
g.sceneNameConst.fiendFightScene,b,true)end function _createCrossBattleFight(a,b)local c=b["data"]["battle_record"]a.proxy:decodeFightReport(
c)g.moduleManager.open(g.sceneNameConst.crossBattleFightScene,b["data"],true)end function _creatRebelFight(a,b)g.moduleManager.open(
g.sceneNameConst.rebelFightScene,b,true)end function _creatNormalReportFight(a,b)g.moduleManager.open(_sceneConst(a).normalFightReportScene,
b,true)end function _createMineCsFight(a,b)g.moduleManager.open(g.sceneNameConst.mineCsFightScene,b,true)end function
_createTopKingFight(a,b)local c=b["data"]["battleRecord"]a.proxy:decodeFightReport(c)a.proxy:setFightOperateType({1,1,1,
1,1,1})local d={}d["bgPic"]=b["data"]["battle_bg"]d["isJump"]=true a.proxy:setFightBaseData(d)local e=a.proxy:getUserInfo()
local f=b["data"]["myFightData"]f["myInfo"]["fc"]=e["1"].fight_force f["oppoInfo"]["fc"]=e["2"].fight_force f[
"bOppoStart"]=f["myInfo"]["fc"]<f["oppoInfo"]["fc"]g.moduleManager.open(g.sceneNameConst.topKingFightScene,b["data"],
true)end function _createHuntDeerFight(a,b)local c=b["data"]["battleRecord"]a.proxy:decodeFightReport(c)a.proxy:setFightOperateType({
1,1,1,1,1,1})local d={}d["bgPic"]=b["data"]["battle_bg"]d["isJump"]=true a.proxy:setFightBaseData(d)g.moduleManager.open(
g.sceneNameConst.huntDeerFightScene,b["data"],true)end function _createSoulGeneralFight(a,b)local c=a:createCopyJumpData()
if(not c)then c={isJump=false}end c["bgPic"]={27}a.proxy:setFightBaseData(c)g.moduleManager.open(g.sceneNameConst.godArmCopyFightScene,
b,true)end function playFightReport(a,b)local c=function(b,c)if b==""then g.alertSuspend:showAlert(lang("legion_map_14"))
else local d={}d.battleRecord=b a.proxy:decodeFightReport(b)if a._isTM then a.proxy._fightBaseData.isTimeMachineAtt=true
end a.proxy:setFightOperateType({1})a:creatFight(g.fightConst.NORMAL_REPORT,d)end end g.network:sendMsg(_netConst(a).CS_BATTLE_GETRECORD,
function(a)c(a,b)end,{b.fightReportId})end function _creatKingRoadCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.kingRoadCopyFightScene,{
id=b.id,isReport=false,isFirstFight=b.isFirstFight,chapter_id=b.chapter_id},true)end function _creatHeroLegendCopyFight(
a,b)g.moduleManager.open(g.sceneNameConst.heroLegendCopyFightScene,{id=b.id,isReport=false,isFirstFight=b.isFirstFight,
chapter_id=b.chapter_id},true)end function _creatBrochureCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.brochureCopyFightScene,
b,true)end function _createPillCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.pillCopyFightScene,{id=b.id,isReport=
false,isFirstFight=b.isFirstFight,chapter_id=b.chapter_id},true)end function _createActMonsterNianFight(a,b)g.moduleManager.open(
g.sceneNameConst.actMonsterNianCopyFightScene,{id=b.id,isReport=false,isFirstFight=b.isFirstFight,chapter_id=b.chapter_id},
true)end function _createTwinsBattleFight(a,b)if(not b["isJump"])then local c=a:createCopyJumpData()if(c)then a.proxy:setFightBaseData(
c)end end g.moduleManager.open(g.sceneNameConst.twinsBattleFightScene,b,true)end function _createJointSkillCopyFight(a,b)
AudioEngine.stopAllEffects()g.moduleManager.open(g.sceneNameConst.jointSkillCopyFightScene,{id=b.id,isReport=false,
isFirstFight=b.isFirstFight,chapter_id=b.chapter_id},true)end function _createChickenCityCopyFight(a,b)AudioEngine.stopAllEffects()
a.proxy:decodeFightReport(b.record)a.proxy:setFightOperateType(b.battleOperates)local c={["bgPic"]=b.battleBgs or{27},[
"isJump"]=b.isJump}if a._isTM then c["isTimeMachineAtt"]=true end a.proxy:setFightBaseData(c)g.moduleManager.open(g.sceneNameConst.chickenCityFightScene,
b,true)end function _createRoyalCityFight(a,b)a.proxy:clearData()a.proxy:decodeFightReport(b["fightReport"])a.proxy:setFightOperateType({
1,1,1,1,1,1})local c={}c["bgPic"]=g.databaseManager.currentConfigReader:getConfig()["friend_battle_pic"]c["isJump"]=true
a.proxy:setFightBaseData(c)local d=a.proxy:getUserInfo()b["myInfo"]["fc"]=d["1"].fight_force b["oppoInfo"]["fc"]=d["2"].fight_force
g.moduleManager.open(g.sceneNameConst.royalCityFightScene,b,true)end function playRoyalCityFightReport(a,b,c)if b==""
then g.alertSuspend:showAlert(lang("legion_map_14"))else local d={}d.battleRecord=b a.proxy:decodeFightReport(b)a.proxy:setFightOperateType({
1})a:creatFight(g.fightConst.NORMAL_REPORT,d)end end function _createDarkGoldCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.darkGoldCopyFightScene,{
id=b.id,isReport=false,isFirstFight=b.isFirstFight,chapter_id=b.chapter_id},true)end function _playChessFight(a,b)a.proxy:decodeFightReport(
b["fightReport"])a.proxy:setFightOperateType({1,1,1,1,1,1})local c={}c["bgPic"]=g.databaseManager.currentConfigReader:getConfig()[
"friend_battle_pic"]c["isJump"]=false a.proxy:setFightBaseData(c)g.moduleManager.open(g.sceneNameConst.chessFightScene,b,
true)end function _createTrialRoadFight(a,b)AudioEngine.stopAllEffects()a.proxy:decodeFightReport(b.record)a.proxy:setFightOperateType(
b.battleOperates)a.proxy:setFightBaseData(b.fightBaseData)g.moduleManager.open(g.sceneNameConst.trialRoadFightScene,b.endCallBack,
true)end function _createStatueCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.statueCopyFightScene,{id=b.id,
isReport=false,isFirstFight=b.isFirstFight,chapter_id=b.chapter_id},true)end function _createDevilCopyFight(a,b)g.moduleManager.open(
g.sceneNameConst.devilCopyFightScene,b,true)end function _createSoaringCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.soaringCopyFightScene,
b,true)end function _createSisYearBossCopyFight(a,b)g.moduleManager.open(g.sceneNameConst.sixYearBossCopyFightScene,b,
true)end function _createLegionCrossFreightRobFight(a,b)g.moduleManager.open(_sceneConst(a).legionCrossFreightPersonalRobFightScene,
b,true)end function _createClanBattleBossFight(a,b)g.moduleManager.open(_sceneConst(a).clanBattleBossFightScene,b,true)
end end end,true)_R("game/manager/BuffManager",function()return function(...)module(...,_PS)_isManual=true _key_id=1000
local manualBuffsMap={}manualBuffsMap[12]="game.battle.buffs.manualBuffs.BuffCurseAndBlessAndUndeadAndSuper"
manualBuffsMap[11]=manualBuffsMap[12]manualBuffsMap[48]=manualBuffsMap[12]manualBuffsMap[49]=manualBuffsMap[12]
manualBuffsMap[15]="game.battle.buffs.manualBuffs.BuffChangeAttrNum"manualBuffsMap[16]=manualBuffsMap[15]manualBuffsMap[
62]=manualBuffsMap[15]manualBuffsMap[64]=manualBuffsMap[15]manualBuffsMap[65]=manualBuffsMap[15]manualBuffsMap[122]=
manualBuffsMap[15]manualBuffsMap[123]=manualBuffsMap[15]manualBuffsMap[138]=manualBuffsMap[15]manualBuffsMap[2]=
"game.battle.buffs.manualBuffs.BuffFreezeAndStone"manualBuffsMap[3]=manualBuffsMap[2]manualBuffsMap[6]=
"game.battle.buffs.manualBuffs.BuffAbsorbPower"manualBuffsMap[7]="game.battle.buffs.manualBuffs.BuffChangeTargetType"
manualBuffsMap[8]=manualBuffsMap[7]manualBuffsMap[14]="game.battle.buffs.manualBuffs.BuffNumShield"manualBuffsMap[42]=
"game.battle.buffs.manualBuffs.BuffCosplay"manualBuffsMap[43]="game.battle.buffs.manualBuffs.BuffFireOtherBuff"
manualBuffsMap[44]=manualBuffsMap[43]manualBuffsMap[45]=manualBuffsMap[43]manualBuffsMap[46]=manualBuffsMap[43]
manualBuffsMap[47]="game.battle.buffs.manualBuffs.BuffFireOtherSkill"manualBuffsMap[50]=
"game.battle.buffs.manualBuffs.BuffImmune"manualBuffsMap[51]=manualBuffsMap[50]manualBuffsMap[53]=manualBuffsMap[50]
manualBuffsMap[52]="game.battle.buffs.manualBuffs.BuffSummon"manualBuffsMap[54]=
"game.battle.buffs.manualBuffs.BuffDamageOrCureLimit"manualBuffsMap[55]=manualBuffsMap[54]manualBuffsMap[75]=
manualBuffsMap[7]manualBuffsMap[85]=manualBuffsMap[12]manualBuffsMap[86]=manualBuffsMap[43]manualBuffsMap[87]=
"game.battle.buffs.manualBuffs.BuffReverse"manualBuffsMap[103]=manualBuffsMap[15]manualBuffsMap[121]=manualBuffsMap[43]
manualBuffsMap[132]=manualBuffsMap[15]manualBuffsMap[133]="game.battle.buffs.manualBuffs.BuffDetonate"manualBuffsMap[134]
="game.battle.buffs.manualBuffs.BuffClean"manualBuffsMap[135]=manualBuffsMap[50]manualBuffsMap[137]=manualBuffsMap[12]
manualBuffsMap[139]="game.battle.buffs.manualBuffs.BuffGildedEnergy"manualBuffsMap[140]=manualBuffsMap[139]
manualBuffsMap[141]=manualBuffsMap[139]manualBuffsMap[142]=manualBuffsMap[15]manualBuffsMap[143]=manualBuffsMap[12]
manualBuffsMap[144]="game.battle.buffs.manualBuffs.BuffChangeAttrLimit"manualBuffsMap[145]=manualBuffsMap[144]
manualBuffsMap[146]=manualBuffsMap[7]manualBuffsMap[150]="game.battle.buffs.manualBuffs.BuffTeamAttrChange"
manualBuffsMap[151]=manualBuffsMap[150]manualBuffsMap[152]=manualBuffsMap[15]setmetatable(manualBuffsMap,{__index=
function()return"game.battle.buffs.manualBuffs.BasicBuff"end})function setOperateType(a)_isManual=a key_id=1000 end
function createBuff(a,b)local c=nil local d=_isManual and manualBuffsMap[b.effect_state]or buffsMap[b.effect_state]local
e={}if(not IS_SERVER)then local f=g.databaseManager.effectReader for h=1,#b.last_effect do local i=f:getRowById(b.last_effect[
h])if(h==1)then if((i.effect_format or 0)==0)then e.path="gameImage/fightImage/"..i.effect else e.motion_id=i.effect e.effectInfo
=i end end end end e.buffData=b c=require(d):new(a,e)return c end function switchBuffVisible(a)if(IS_SERVER)then return
end if(#a<2)then local b=a[1]and a[1]:setVisible(true)return end table.sort(a,function(a,b)local c=(a.buffData.show_priority
or 0)*10000-a.last_rounds local d=(b.buffData.show_priority or 0)*10000-b.last_rounds if(c==d)then return a.buffData.id<
b.buffData.id else return c>d end end)for c=1,#a do if(c==1)then a[c]:setVisible(true)else a[c]:setVisible(false)end end
end function removeBuffFromVisibleQue(a)if(IS_SERVER)then return end local b=a.hero.buffsTypeArray[a.buffData.show_type]
if(not b)then return end for c=#b,1,-1 do if(b[c]==a)then table.remove(b,c)end end switchBuffVisible(b)end function
addToHero(a,b)FightUtils:fightLog("add buff",b.buffData.id,a.hid)FightUtils:fightTagLog("L62",b.buffData.id,a.hid)a.buffsArray[
b.key_id]=b a.buffIDsArray[b.buffData.id]=(a.buffIDsArray[b.buffData.id]or 0)+1 a:changeBuffStateByProto(b.buffData.prototype_id,
1,b.buffData.id)if(b.buffData.buff_delete_trigger)then a.buffConditions[b.buffData.buff_delete_trigger]=(a.buffConditions[
b.buffData.buff_delete_trigger]or 0)+1 end if(b.buffData.effect_trigger)then a.buffConditions[b.buffData.effect_trigger]
=(a.buffConditions[b.buffData.effect_trigger]or 0)+1 end if(not IS_SERVER and b.buffData.show_type and(not b.buffData.is_pet_buff))
then local c=b.buffData.show_type a.buffsTypeArray[c]=a.buffsTypeArray[c]or{}table.insert(a.buffsTypeArray[c],b)
switchBuffVisible(a.buffsTypeArray[c])end sendNotification(g.fightNote.FN_CREATEBUFF,{buffer=b,hero=a})checkTriggerEvent(
a,b)b:buffBegin()end function checkTriggerEvent(a,b)if b.buffData.effect_state==132 then _FIGHTLOGIC.fightSkillManager:sendTriggerEvent(
_FIGHTLOGIC,g.buffConst.BUFF_ADD_RANXUE,a,b.senterHero,a)end end function handelBuff(a,b)if(b.type==4)then a:showDeclareCharacter(
"immune")return end if(b.type==1)then if(a.buffsArray[b.bid])then Logger.showFatal(string.format("数据错误此英雄已经存在这个状态%d",b.bid))
end local c=g.databaseManager.bufferReader:getInfoById(b.buffId)local d=createBuff(a,c)d.newhero=b.newhero d.key_id=b.bid
addToHero(a,d)elseif(b.type==2)then removeBuffByID(a,b.bid)elseif(b.type==3)then local e=a.buffsArray[b.bid]if(e)then e.buffValue
=b.value e.newhero=b.newhero e:runBuff()else Logger.showFatal("英雄身上没有这个buff"..a.id..","..b.bid)end end end function
undateRoundNum(a,b,c)for d=1,#a do local e=a[d]easyForBySort(e.buffsArray,function(a)a:undateRoundNum(b,c)end)end end
function removeBuffByID(a,b)local c=a.buffsArray[b]if(c)then removeBuffFromVisibleQue(c)a.buffsArray[c.key_id]=nil a:changeBuffStateByProto(
c.buffData.prototype_id,-1,c.buffData.id)releaseBuffCount(a,c)c:removeAndCleanup()end end function removeBuffByBuffID(a,
b)local c=getBuffByID(a,b)for d,e in pairs(c)do removeBuffFromVisibleQue(e)a.buffsArray[e.key_id]=nil a:changeBuffStateByProto(
e.buffData.prototype_id,-1,e.buffData.id)releaseBuffCount(a,e)e:removeAndCleanup()end end function setBuffVisible(a,b)if(
IS_SERVER)then return end for c,d in pairs(a.buffsArray)do if(not b)then d.oldVisible=d:isVisible()d:setVisible(b)elseif(
d.oldVisible~=nil)then d:setVisible(d.oldVisible)d.oldVisible=nil end end end function removeAllBuffs(a,b)easyForBySort(
a.buffsArray,function(c)if(c.buffData.type~=5 and c.buffData.effect_trigger~=g.buffConst.BUFFFIRE_DEATH_BEFORE)then if(
not b)then a.buffsArray[c.key_id]=nil a:changeBuffStateByProto(c.buffData.prototype_id,-1,c.buffData.id)end
releaseBuffCount(a,c)a.buffIDsArray[c.buffData.id]=nil c:removeAndCleanup()end end)if(not b)then a.buffsArray={}end a.buffIDsArray
={}a.buffsTypeArray={}end function removeAllBuffsAndDeath(a,b)easyForBySort(a.buffsArray,function(c)if(c.buffData.type~=
5)then if(not b)then a.buffsArray[c.key_id]=nil a:changeBuffStateByProto(c.buffData.prototype_id,-1,c.buffData.id)end
releaseBuffCount(a,c)a.buffIDsArray[c.buffData.id]=nil c:removeAndCleanup()end end)if(not b)then a.buffsArray={}end a.buffIDsArray
={}a.buffsTypeArray={}end function fireBuff(a,b)if a==nil or(not a)then return end if(not a.buffConditions[b])then
return end easyForBySortEvent(a.buffsArray,function(a)a:fireBuff(b)end,b)end function undateBuffCount(a,b)if not a then
return end easyForBySortType(a.buffsArray,function(a)a:undateBuffCount(b)end,b)end function chackIsimmune(a,b)if(b.type
==2 and a:checkBuffStates("is_ImmuneDebuff"))then return true end if(b.type==1 and a:checkBuffStates("is_ImmuneBuff"))
then return true end for c=1,#a.immuneBuffIds do for d=1,#a.immuneBuffIds[c]do if b.special_immune_buff_id==a.immuneBuffIds[
c][d]or b.effect_state==a.immuneBuffIds[c][d]then return true end end end for e=1,#a.immuneBuffRealIds do for f=1,#a.immuneBuffRealIds[
e]do if b.id==a.immuneBuffRealIds[e][f]then return true end end end for g=1,#a.immuneIds do if(b.effect_state==a.immuneIds[
g])then return true end end return false end function chackIsHitPercent(a,b,c,d,e)local f=_FIGHTLOGIC:getSkillRateByTeamId(
c.teamId)if(a.add_factor==nil)then if a.is_jingli_buff then return true else local g=f if(fightRandomSeed:next(0,10000,
"R_3")<=g)then return true end end return false end local h=b:getAttrs()local i=c:getAttrs()local j=_FIGHTLOGIC.lastAttacker
and _FIGHTLOGIC.lastAttacker:getAttrs()local k=_FIGHTLOGIC.currentTarget and _FIGHTLOGIC.currentTarget:getAttrs()local l
={currentSkillDemage=_FIGHTLOGIC.currentSkillDemage or 0,skillLevel=d.level,level=e}local m=a.add_factor(h,i,nil,j,k,l)
if(a["resis_id"])then local n=(j[a["ignore_resis_id"]]or 0)-(k[a["resis_id"]]or 0)if n>0 then n=0 end m=(10000+n)/10000*
m end if not a.is_jingli_buff then m=m*f/10000 end if(fightRandomSeed:next(0,10000,"R_3")<=m)then return true end return
false end function chackIsAllowAdd(a,b,c,d,e)if(a.add_condition_lua==nil)then return true end local f=b:getAttrs()local
g=c:getAttrs()local h=_FIGHTLOGIC.lastAttacker and _FIGHTLOGIC.lastAttacker:getAttrs()local i=_FIGHTLOGIC.currentTarget
and _FIGHTLOGIC.currentTarget:getAttrs()local j={currentSkillDemage=_FIGHTLOGIC.currentSkillDemage or 0,skillLevel=d.level,
level=e}return a.add_condition_lua(f,g,nil,h,i,d)==1 end function checkIsBan(a,b,c,d,e)if a.effect_state then if a.effect_state
==14 then if b:checkBuffStates("is_ban_shield")then return true end end end return false end function getBuffByID(a,b)
local c={}for d,e in pairs(a.buffsArray)do if(e.buffData.id==b)then table.insert(c,e)end end return c end function
getBuffByOriginalID(a,b)local c={}for d,e in pairs(a.buffsArray)do if(e.buffData.prototype_id==b)then table.insert(c,e);
end end return c end function addBuffByOverrideRuleTwo(a,b,c,d,e,f)table.sort(d,function(a,b)return(a.buffData.overlap_piority
or 0)>(b.buffData.overlap_piority or 0)end)local g=d[#d]if((g.buffData.overlap_piority or 0)<(c.overlap_piority or 0))
then removeBuffByID(a,g.key_id)addToHero(a,createManualBuff(a,b,c,e,f))return elseif((g.buffData.overlap_piority or 0)==(
c.overlap_piority or 0))then local h=createManualBuff(a,b,c,e,f)if(g.base_count*g.last_rounds<=h.base_count*h.last_rounds)
then removeBuffByID(a,g.key_id)addToHero(a,h)return else h:removeBuffRes()end end end function addBuffByOverrideRuleFour(
a,b,c,d,e)local f=getBuffByID(a,c.id)table.sort(f,function(a,b)if a.last_rounds~=b.last_rounds then return a.last_rounds
<b.last_rounds end if a.key_id~=b.key_id then return a.key_id<b.key_id end end)local g=f[1]local h=createManualBuff(a,b,
c,d,e)if(g.last_rounds<h.last_rounds)then removeBuffByID(a,g.key_id)addToHero(a,h)end end function createManualBuff(a,b,
c,d,e)local f=createBuff(a,c)f.senterHero=b f.skill=d f.key_id=getKeyID()f.addRound=c._round>1 and c._round or 1 f.skillPosition
=c._skillPosition f.level=e c._round=nil c._skillPosition=nil return f end function addBuff(a,b,c,d,e,f,h)local i=g.databaseManager.bufferReader:getInfoById(
c)if a.isMilitaryCounsellor and not i.is_counsellor_buff then FightUtils:fightLog(
"try add buff fail,isMilitaryCounsellor",i.id,a.hid)return end FightUtils:fightLog("try add buff",i.id,a.hid)FightUtils:fightTagLog(
"L63",i.id,a.hid)i._round=d i._skillPosition=e if(chackIsimmune(a,i))then local j=a:getImmunedBuffIdById(i)if j and not
g.util:tableIsNil(j)then for k,l in pairs(j)do if l.buffData and not g.util:tableIsNil(l.buffData)and l.buffData.immune_buff_time
and l.buffData.immune_buff_time>0 then l.RunNum=l.RunNum+1 if l.RunNum==l.buffData.immune_buff_time+1 then FightUtils:fightLog(
"remove immune buff",l.buffData.id)removeBuffByID(a,l.key_id)a:resetImmuneBuffTbByBuffId(l.buffData.id)end end end end
FightUtils:fightLog("immune buff",i.id)FightUtils:fightTagLog("L64",i.id)a:showDeclareCharacter("immune")return end if(
not chackIsHitPercent(i,a,b,f,h))then FightUtils:fightLog("dodge buff",i.id)FightUtils:fightTagLog("L65",i.id)return end
if(not chackIsAllowAdd(i,a,b,f,h))then FightUtils:fightLog("chackIsAllowAdd:no",i.id)FightUtils:fightTagLog("L66",i.id)
return end if checkIsBan(i,a,b,f,h)then FightUtils:fightLog("checkIsBan:no",i.id)FightUtils:fightTagLog("L84",i.id)
return end LuaAssert(i.same_cast_type and tonumber(i.same_cast_type)and i.same_cast_type>0 and i.same_cast_type<6,i.id,
"same_cast_type:",tostring(i.same_cast_type),"非法,应为1~5")if(i.same_cast_type==1)then FightUtils:fightLog(
"buffsame_cast_type == 1",i.id)FightUtils:fightTagLog("L67",i.id)addToHero(a,createManualBuff(a,b,i,f,h))elseif(i.same_cast_type
==2)then FightUtils:fightLog("buffsame_cast_type == 2",i.id)FightUtils:fightTagLog("L68",i.id)local m=
getBuffByOriginalID(a,i.prototype_id)if(#m==0)then addToHero(a,createManualBuff(a,b,i,f,h))else addBuffByOverrideRuleTwo(
a,b,i,m,f,h)end elseif(i.same_cast_type==3)then FightUtils:fightLog("buffsame_cast_type == 3",i.id)FightUtils:fightTagLog(
"L69",i.id)local n=getBuffByID(a,i.id)[1]if(n)then n:changeAttribute(true)n.base_count=n.base_count+1 n.last_rounds=n.last_MaxRounds
if 1==n.last_MaxRounds then n.last_rounds=2 end n:changeAttribute(false)else addToHero(a,createManualBuff(a,b,i,f,h))end
elseif(i.same_cast_type==4)then FightUtils:fightLog("buffsame_cast_type == 4",i.id)FightUtils:fightTagLog("L70",i.id)
LuaAssert(i.same_type and tonumber(i.same_type),i.id,"same_type:",tostring(i.same_type),"字段非法,应为数字")if((a.buffIDsArray[i.id]
or 0)<i.same_type)then addToHero(a,createManualBuff(a,b,i,f,h))else addBuffByOverrideRuleFour(a,b,i,f,h)end elseif(i.same_cast_type
==5)then FightUtils:fightLog("buffsame_cast_type == 5",i.id)FightUtils:fightTagLog("L82",i.id)local o=getBuffByID(a,i.id)[
1]if(o)then o.last_rounds=o.last_rounds+1 if 1==o.last_MaxRounds then o.last_rounds=2 end else addToHero(a,
createManualBuff(a,b,i,f,h))end end end function removeAllDebuffs(a,b)easyForBySort(a.buffsArray,function(c)if(c.buffData.type
==b)then removeBuffFromVisibleQue(c)releaseBuffCount(a,c)a.buffsArray[c.key_id]=nil a:changeBuffStateByProto(c.buffData.prototype_id,
-1,c.buffData.id)c:removeAndCleanup()end end)end function isExistBuffsForState(a,b)for c,d in pairs(a.buffsArray)do if(d.buffData.effect_state
==b)then return true end end return false end function removeBuffsByState(a,b)b=b or-1 easyForBySort(a.buffsArray,
function(c)if(c.buffData.effect_state==b)then removeBuffFromVisibleQue(c)releaseBuffCount(a,c)a.buffsArray[c.key_id]=nil
a:changeBuffStateByProto(c.buffData.prototype_id,-1,c.buffData.id)c:removeAndCleanup()end end)end function
removeDebuffsByOriginalID(a,b)b=b or-1 easyForBySort(a.buffsArray,function(c)if(c.buffData.prototype_id==b)then
removeBuffFromVisibleQue(c)releaseBuffCount(a,c)a.buffsArray[c.key_id]=nil a:changeBuffStateByProto(c.buffData.prototype_id,
-1,c.buffData.id)c:removeAndCleanup()end end)end function createRemoveBuffdata(a)if(not a.buffBegin)then return end end
function fireBuffBeAttckEffect(a)local b=false for c=#a.buffsArray,1,-1 do local d=a.buffsArray[c]:fireBuffBeAttckEffect()
b=b or d end return b end function easyForBySort(a,b)if(not next(a))then return end local c={}for d,e in pairs(a)do
table.insert(c,e)end table.sort(c,function(a,b)return a.key_id<b.key_id end)for f=1,#c do if(c[f]and a[c[f].key_id]and
not c[f].disabled)then b(c[f])end end end function easyForBySortEvent(a,b,c)if(not next(a))then return end local d={}for
e,f in pairs(a)do if(f.buffData.buff_delete_trigger==c or(f.buffData.effect_trigger>0 and f.buffData.effect_trigger==c))
then table.insert(d,f)end end table.sort(d,function(a,b)return a.key_id<b.key_id end)for g=1,#d do if(d[g]and a[d[g].key_id]
and not d[g].disabled)then b(d[g])end end end function easyForBySortType(a,b,c)if(not next(a))then return end local d={}
for e,f in pairs(a)do if c==f.buffData.count_increase or f.hero.health<=0 or c==f.buffData.count_release then table.insert(
d,f)end end table.sort(d,function(a,b)return a.key_id<b.key_id end)for g=1,#d do if(d[g]and a[d[g].key_id]and not d[g].disabled)
then b(d[g])end end end function getKeyID()_key_id=_key_id+1 return _key_id end function releaseBuffCount(a,b)if(a.buffIDsArray[
b.buffData.id])then a.buffIDsArray[b.buffData.id]=a.buffIDsArray[b.buffData.id]-1 end local c=b.buffData.effect_trigger
local d=b.buffData.buff_delete_trigger if(c and a.buffConditions[c])then a.buffConditions[c]=a.buffConditions[c]-1>0 and
a.buffConditions[c]-1 or nil end if(d and a.buffConditions[d])then a.buffConditions[d]=a.buffConditions[d]-1>0 and a.buffConditions[
d]-1 or nil end end function info(a)FightUtils:fightLog("输出英雄buff信息:"..a.hid)for b,c in pairs(a.buffsArray)do FightUtils:fightLog(
"buff信息:"..c.buffData.id)end end end end,true)_R("game/manager/ButtonListenerManager",function(...)module(...,seeall(
"lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function ctor(a,...)a._buttonListenerLayer=CCLayer:create()g.layerManager.buttonListenerLayer:addChild(
a._buttonListenerLayer)local function b(a)if"backClicked"==a then sendNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)end
end a._buttonListenerLayer:setKeypadEnabled(true)a._buttonListenerLayer:registerScriptKeypadHandler(b)end end)_R(
"game/manager/CollectionManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951,"ctor",2)end)
_R("game/manager/CostManager",function(...)module(...,seeall("lib.Class"),_PS)numFunMap={}numFunMap[g.priceTypeConst.COPPER]
=function()return g.mainData.userdata:getCopper()end numFunMap[g.priceTypeConst.GOLD]=function()return g.mainData.userdata:getGoldRecharge()
end numFunMap[g.priceTypeConst.COPPER_LEVEL]=function()return g.mainData.userdata:getCopper()*g.mainData.userdata.level
end numFunMap[g.priceTypeConst.PRESTIGE]=function()return g.mainData.userdata:getPrestige()end numFunMap[g.priceTypeConst.PRESTIGE_LEVEL]
=function()return g.mainData.userdata:getPrestige()*g.mainData.userdata.level end numFunMap[g.priceTypeConst.ARENA_COIN]
=function()return g.mainData.userdata:getArenaCoin()end numFunMap[g.priceTypeConst.EXECUTION]=function()return g.mainData.userdata:getExecution()
end numFunMap[g.priceTypeConst.DESTINY_STAR]=function()return g.mainData.userdata:getDestinyStar()end numFunMap[g.priceTypeConst.STONE]
=function()return g.mainData.userdata:getStone()end numFunMap[g.priceTypeConst.TOWER_COIN]=function()return g.mainData.userdata:getTowerCoin()
end numFunMap[g.priceTypeConst.HERO_SOUL]=function()return g.mainData.userdata:getHeroSoul()end numFunMap[g.priceTypeConst.TRADE_COIN]
=function()return g.mainData.userdata:getBusinessCoin()end numFunMap[g.priceTypeConst.AWAKEARM_COIN]=function()return g.mainData.userdata:getAwakeArmCoin()
end numFunMap[g.priceTypeConst.GUILD_CONTRIBUTION]=function()return g.mainData.legionData:getGuildContribute()end
numFunMap[g.priceTypeConst.ENERGY]=function()return g.mainData.userdata:getEnergy()end numFunMap[g.priceTypeConst.WORLDBOSS]
=function()return g.mainData.userdata:getBossCoin()end numFunMap[g.priceTypeConst.REBEL_COIN]=function()return g.mainData.userdata:getRebelCoin()
end numFunMap[g.priceTypeConst.VIP_EXP]=function()return g.mainData.userdata:getVipExp()end numFunMap[g.priceTypeConst.RECHARGE_ACCUM]
=function()return g.mainData.userdata.gold_recharge_accum_all end numFunMap[g.priceTypeConst.FAME]=function()return g.mainData.userdata:getFame()
end numFunMap[g.priceTypeConst.PET_COIN]=function()return g.mainData.userdata:getPetCoin()end numFunMap[g.priceTypeConst.TEAM_COIN]
=function()return g.mainData.userdata:getWroldTeamCoin()end numFunMap[g.priceTypeConst.CROSS_COIN]=function()return g.mainData.userdata:getCrossBattleCoin()
end numFunMap[g.priceTypeConst.LORDWAR_COIN]=function()return g.mainData.userdata:getLordwarCoin()end numFunMap[g.priceTypeConst.GODARM_COIN]
=function()return g.mainData.userdata:getGodArmCoin()end numFunMap[g.priceTypeConst.GODANIMAL_COIN]=function()return g.mainData.userdata:getGodAnimalCoin()
end numFunMap[g.priceTypeConst.STAR_SOUL_COIN]=function()return g.mainData.userdata:getStarSoulCoin()end numFunMap[g.priceTypeConst.GRAIN]
=function()return g.mainData.userdata:getGrain()end numFunMap[g.priceTypeConst.HERO_LEGEND_COIN]=function()return g.mainData.userdata:getHeroLegendCoin()
end numFunMap[g.priceTypeConst.LEGEND_BOOK_COIN]=function()return g.mainData.userdata:getLegendBookCoin()end numFunMap[g.priceTypeConst.LUCKY_COIN]
=function()return g.mainData.actHappyLotteryData:getLuckyCoin()end numFunMap[g.priceTypeConst.HAPPY_LOTTERY_COIN]=
function()return g.mainData.actHappyLotteryData:getHappyLotteryCoin()end numFunMap[g.priceTypeConst.GOLDEN_CUP]=function()
return g.mainData.actHappyLotteryData:getGoldenCup()end numFunMap[g.priceTypeConst.COPPER_COIN]=function()return g.mainData.actHappyLotteryData:getCopperCup()
end numFunMap[g.priceTypeConst.POTTERY_COIN]=function()return g.mainData.actHappyLotteryData:getPotteryCup()end
numFunMap[g.priceTypeConst.BROCHURE_COIN]=function()return g.mainData.userdata:getBrochureCoin()end numFunMap[g.priceTypeConst.BROCHURE_POINT]
=function()return g.mainData.userdata:getBrochurePoint()end numFunMap[g.priceTypeConst.HUNT_DEER_COIN]=function()return
g.mainData.userdata:getHuntDeerCoin()end numFunMap[g.priceTypeConst.SUPER_CHECK_IN_SCORE]=function()return g.mainData.dayTaskData:getSuperCheckInScore()
end numFunMap[g.priceTypeConst.BINGFU_COIN]=function()return g.mainData.userdata:getBingFuCoin()end numFunMap[g.priceTypeConst.ITEM]
=function(a)return g.mainData.bagData:getNumByTempId(a)end numFunMap[g.priceTypeConst.SPIRIT_COIN]=function(a)return g.mainData.userdata:getSpiritCoin(
a)end numFunMap[g.priceTypeConst.DARK_GOLD_COIN]=function()return g.mainData.userdata:getDarkGoldCoin()end numFunMap[g.priceTypeConst.BINGSHU_YANBINGYU]
=function()return g.mainData.userdata:getBingshurCoin(num)end numFunMap[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]=
function()return g.mainData.userdata:getGodAnimalExploreCoin(num)end numFunMap[g.priceTypeConst.CROSS_GUILD_COIN]=
function()return g.mainData.userdata:getCrossGuildCoin(num)end numFunMap[g.priceTypeConst.VOUCHER_COIN]=function()return
g.mainData.userdata:getVoucherCoin()end numFunMap[g.priceTypeConst.HUNSHIXILIAN_COIN]=function()return g.mainData.userdata:getHunshixilian_coin()
end numFunMap[g.priceTypeConst.EIGHT_YEARS_SCORE]=function(a)return g.mainData.userdata:getActivity_8years_score(a)end
numFunMap[g.priceTypeConst.EIGHT_YEARS_EXCHANGE]=function(a)return g.mainData.userdata:getActivity_8years_exchange(a)end
alertFunMap={}alertFunMap[g.priceTypeConst.GOLD]=function()g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1
=lang("shen_3"),tip2=lang("shen_4")})end alertFunMap[g.priceTypeConst.GOLD_BIND]=alertFunMap[g.priceTypeConst.GOLD]
alertFunMap[g.priceTypeConst.EXECUTION]=function()g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=g.priceTypeConst.EXECUTION_REITEM})
end alertFunMap[g.priceTypeConst.ENERGY]=function()g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=g.priceTypeConst.ENERGY_ITEM})
end alertFunMap[g.priceTypeConst.ITEM]=function(a)g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=
a})end dealFunMap={}dealFunMap[g.priceTypeConst.COPPER]=function(a)g.mainData.userdata:delCopper(a)end dealFunMap[g.priceTypeConst.ITEM]
=function(a)end dealFunMap[g.priceTypeConst.GOLD]=function(a)g.mainData.userdata:delGoldRecharge(a)end dealFunMap[g.priceTypeConst.COPPER_LEVEL]
=function(a)g.mainData.userdata:delCopper(a*g.mainData.userdata.level)end dealFunMap[g.priceTypeConst.PRESTIGE]=function(
a)g.mainData.userdata:delPrestige(a)end dealFunMap[g.priceTypeConst.PRESTIGE_LEVEL]=function(a)g.mainData.userdata:delPrestige(
a*g.mainData.userdata.level)end dealFunMap[g.priceTypeConst.ARENA_COIN]=function(a)g.mainData.userdata:delArenaCoin(a)
end dealFunMap[g.priceTypeConst.ACTION]=function(a)g.mainData.userdata:delExecution(a)end dealFunMap[g.priceTypeConst.DESTINY_STAR]
=function(a)g.mainData.userdata:delDestinyStar(a)end dealFunMap[g.priceTypeConst.STONE]=function(a)g.mainData.userdata:delStone(
a)end dealFunMap[g.priceTypeConst.TOWER_COIN]=function(a)g.mainData.userdata:delTowerCoin(a)end dealFunMap[g.priceTypeConst.HERO_SOUL]
=function(a)g.mainData.userdata:delHeroSoul(a)end dealFunMap[g.priceTypeConst.TRADE_COIN]=function(a)g.mainData.userdata:delBusinessCoin(
a)end dealFunMap[g.priceTypeConst.AWAKEARM_COIN]=function(a)g.mainData.userdata:delAwakeArmCoin(a)end dealFunMap[g.priceTypeConst.GUILD_CONTRIBUTION]
=function(a)g.mainData.legionData:delGuildContributel(a)end dealFunMap[g.priceTypeConst.ENERGY]=function(a)g.mainData.userdata:delEnergy(
a)end dealFunMap[g.priceTypeConst.WORLDBOSS]=function(a)g.mainData.userdata:delBossCoin(a)end dealFunMap[g.priceTypeConst.REBEL_COIN]
=function(a)g.mainData.userdata:delRebelCoin(a)end dealFunMap[g.priceTypeConst.VIP_EXP]=function(a)g.mainData.userdata:delVipExp(
a)end dealFunMap[g.priceTypeConst.RECHARGE_ACCUM]=function(a)g.mainData.userdata.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all
-a end dealFunMap[g.priceTypeConst.FAME]=function(a)g.mainData.userdata:delFame(a)end dealFunMap[g.priceTypeConst.PET_COIN]
=function(a)g.mainData.userdata:delPetCoin(a)end dealFunMap[g.priceTypeConst.TEAM_COIN]=function(a)g.mainData.userdata:delWroldTeamCoin(
a)end dealFunMap[g.priceTypeConst.CROSS_COIN]=function(a)g.mainData.userdata:delCrossBattleCoin(a)end dealFunMap[g.priceTypeConst.LORDWAR_COIN]
=function(a)g.mainData.userdata:delLordwarCoin(a)end dealFunMap[g.priceTypeConst.GODARM_COIN]=function(a)g.mainData.userdata:delGodArmCoin(
a)end dealFunMap[g.priceTypeConst.GODANIMAL_COIN]=function(a)g.mainData.userdata:delGodAnimalCoin(a)end dealFunMap[g.priceTypeConst.STAR_SOUL_COIN]
=function(a)g.mainData.userdata:delStarSoulCoin(a)end dealFunMap[g.priceTypeConst.GRAIN]=function(a)g.mainData.userdata:delGrain(
a)end dealFunMap[g.priceTypeConst.HERO_LEGEND_COIN]=function(a)g.mainData.userdata:delHeroLegendCoin(a)end dealFunMap[g.priceTypeConst.LEGEND_BOOK_COIN]
=function(a)g.mainData.userdata:delLegendBookCoin(a)end dealFunMap[g.priceTypeConst.LUCKY_COIN]=function(a)g.mainData.actHappyLotteryData:delLuckyCoin(
a)end dealFunMap[g.priceTypeConst.HAPPY_LOTTERY_COIN]=function(a)g.mainData.actHappyLotteryData:delHappyLotteryCoin(a)
end dealFunMap[g.priceTypeConst.GOLDEN_CUP]=function(a)g.mainData.actHappyLotteryData:delGoldenCup(a)end dealFunMap[g.priceTypeConst.COPPER_COIN]
=function(a)g.mainData.actHappyLotteryData:delCopperCup(a)end dealFunMap[g.priceTypeConst.POTTERY_COIN]=function(a)g.mainData.actHappyLotteryData:delPotteryCup(
a)end dealFunMap[g.priceTypeConst.BROCHURE_COIN]=function(a)return g.mainData.userdata:delBrochureCoin(a)end dealFunMap[
g.priceTypeConst.BROCHURE_POINT]=function(a)return g.mainData.userdata:delBrochurePoint(a)end dealFunMap[g.priceTypeConst.HUNT_DEER_COIN]
=function(a)return g.mainData.userdata:delHuntDeerCoin(a)end dealFunMap[g.priceTypeConst.SUPER_CHECK_IN_SCORE]=function(
a)return g.mainData.dayTaskData:delSuperCheckInScore(a)end dealFunMap[g.priceTypeConst.BINGFU_COIN]=function(a)return g.mainData.userdata:delBingFuCoin(
a)end dealFunMap[g.priceTypeConst.SPIRIT_COIN]=function(a)return g.mainData.userdata:delSpiritCoin(a)end dealFunMap[g.priceTypeConst.DARK_GOLD_COIN]
=function(a)return g.mainData.userdata:delDarkGoldCoin(a)end dealFunMap[g.priceTypeConst.BINGSHU_YANBINGYU]=function(a)
return g.mainData.userdata:delBingshurCoin(a)end dealFunMap[g.priceTypeConst.DEVIL_COIN]=function(a)return g.mainData.userdata:delDevilCoin(
a)end dealFunMap[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]=function(a)return g.mainData.userdata:delGodAnimalExploreCoin(
a)end dealFunMap[g.priceTypeConst.SKINCOIN_PURPLE]=function(a)return g.mainData.userdata:delSkincoin_purple(a)end
dealFunMap[g.priceTypeConst.SKINCOIN_ORANGE]=function(a)return g.mainData.userdata:delSkincoin_orange(a)end dealFunMap[g.priceTypeConst.SKINCOIN_RED]
=function(a)return g.mainData.userdata:delSkincoin_red(a)end dealFunMap[g.priceTypeConst.SKINCOIN_GOLD]=function(a)
return g.mainData.userdata:delSkincoin_gold(a)end dealFunMap[g.priceTypeConst.SKINCOIN_DARKGOLD]=function(a)return g.mainData.userdata:delSkincoin_darkgold(
a)end dealFunMap[g.priceTypeConst.WEELY_COIN]=function(a)return g.mainData.actWeeklyData:addPlayScore(-a)end dealFunMap[
g.priceTypeConst.MONTHLY_COIN]=function(a)return g.mainData.actMonthlyData:addPlayScore(-a)end dealFunMap[g.priceTypeConst.BINGO_STAR]
=function(a)return g.mainData.actBingoData:addStarNum(-a)end dealFunMap[g.priceTypeConst.BINGO_DOUBLESTAR]=function(a)
return g.mainData.actBingoData:addDoubleStarNum(-a)end dealFunMap[g.priceTypeConst.SOARING_COIN]=function(a)return g.mainData.userdata:delSoaringCoin(
a)end dealFunMap[g.priceTypeConst.QUSHUIYAN_SCORE]=function(a)return g.mainData.userdata:delQushuiyanCoin(a)end
dealFunMap[g.priceTypeConst.CROSS_GUILD_COIN]=function(a)return g.mainData.userdata:delCrossGuildCoin(a)end dealFunMap[g.priceTypeConst.VOUCHER_COIN]
=function(a)return g.mainData.userdata:delVoucherCoin(a)end dealFunMap[g.priceTypeConst.HUNSHIXILIAN_COIN]=function(a)
return g.mainData.userdata:delHunshixilian_coin(a)end dealFunMap[g.priceTypeConst.BEAUTY_COIN]=function(a)return g.mainData.actBeautyData:addPlayScore(
-a)end dealFunMap[g.priceTypeConst.CLEANBATTLE_COIN]=function(a)return g.mainData.cleanBattleData:addCleanScore(-a)end
dealFunMap[g.priceTypeConst.CROSSTECH_COIN]=function(a)return g.mainData.userdata:delCrosstech_coin(a)end dealFunMap[g.priceTypeConst.EIGHT_YEARS_SCORE]
=function(a)return g.mainData.userdata:delActivity_8years_score(a)end dealFunMap[g.priceTypeConst.LUCKY_EGG_TICKET]=
function(a)return g.mainData.actEightYearsData.luckEggData:addTicket(-a)end dealFunMap[g.priceTypeConst.EIGHT_YEARS_TICKET]
=function(a)return g.mainData.actEightYearsData.turnTableData:addWheelTicket(-a)end dealFunMap[g.priceTypeConst.EIGHT_YEARS_EXCHANGE]
=function(a)return g.mainData.userdata:delActivity_8years_exchange(a)end _ins=nil _B(_M,"ins",1573)function
isCostEnoughByList(a,b,c)for d,e in ipairs(b)do local f=a:isCostEnough(e,c)if(f==false)then return f,e end end return
true end function isCostEnough(a,b,c)local d,e,f=b[1],b[2],b[3]local g=numFunMap[d]if(g)then local h=g(e)local i=h>=f if(
not i and c)then a:showGuidePanel(b)end return i else Logger.showFatal("CostManager.isCostEnough没有实现类型"..d)end end
function showGuidePanel(a,b)local c,d,e=b[1],b[2],b[3]local f=alertFunMap[c]if(f)then f(d)else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="res",data=c})end end _B(_M,"spendByList",2297)function spend(a,b)local c,d,e=b[1],b[2],b[3]local f=dealFunMap[c]if
f then f(e)else Logger.showFatal("spend没有实现"..c)end end function showAlert(a,b)local c,d,e=b[1],b[2],b[3]if c==g.priceTypeConst.ITEM
then g.alertSuspend:showAlert(lang("arm_advance_less_items"))return end local f=g.priceIconFactory:getPriceNameByTypeAndID(
c)g.alertSuspend:showAlert(string.format(lang("translate_1347"),f))end function getNumByType(a,b)return numFunMap[b]()
end _B(_M,"getMultiRewardTable",4414)end)_R("game/manager/DecomposeManager",function(...)module(...,seeall("lib.Class"),
_PS)DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"_ins=nil _B(_M,"ins",951,"new",2893)function ctor(a,...)
super.ctor(a,...)a.function_nodeTb={}a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_HERO]=g.openSwitchConst.NODE_49 a.function_nodeTb[
DecomposeConst.BUTTON_REFINERY_ARM]=g.openSwitchConst.NODE_48 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_AWAKE]=g.openSwitchConst.NODE_50
a.function_nodeTb[DecomposeConst.BUTTON_REBORN_ARM]=g.openSwitchConst.NODE_48 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_HERO]
=g.openSwitchConst.NODE_49 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_AWAKE]=g.openSwitchConst.NODE_50 a.function_nodeTb[
DecomposeConst.BUTTON_REBORN_TREASURE]=g.openSwitchConst.NODE_51 a.function_nodeTb[DecomposeConst.BUTTON_COMPOSE_TREASURE]
=g.openSwitchConst.NODE_51 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_SPIRIT]=g.openSwitchConst.NODE_68 a.function_nodeTb[
DecomposeConst.BUTTON_REFINERY_PET]=g.openSwitchConst.NODE_74 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_PET]=g.openSwitchConst.NODE_74
a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_SPIRIT]=g.openSwitchConst.NODE_68 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_GOD]
=g.openSwitchConst.NODE_94 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL]=g.openSwitchConst.NODE_102 a.function_nodeTb[
DecomposeConst.BUTTON_REBORN_GOD_ANIMAL]=g.openSwitchConst.NODE_102 a.function_nodeTb[DecomposeConst.BUTTON_REFINERY_BROCHURE]
=g.openSwitchConst.NODE_117 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_BROCHURE]=g.openSwitchConst.NODE_117 a.function_nodeTb[
DecomposeConst.BUTTON_REFINERY_YANWU]=g.openSwitchConst.NODE_197 a.function_nodeTb[DecomposeConst.BUTTON_REBORN_TOP_ANIMAL]
=g.openSwitchConst.NODE_268 end function openLinkById(a,b)if b==nil then b=1 elseif b>23 then b=1 end local c=g.mainData.openSwitchData:isAlreadyOpen(
a.function_nodeTb[b])if c then g.moduleManager.open(g.panelNameConst.decomposePanel,{index=b})else g.alertSuspend:showAlert(
g.databaseManager.openSwitchReader:preOpenDes(a.function_nodeTb[b]))end end end)_R("game/manager/DragManager",function(
...)module(...,seeall("lib.Class"),_PS)_item=nil _sourceUI=nil _itemW=0 _itemH=0 _slotList=nil _ins=nil _B(_M,"ins",951,
"ctor",209,"setSourceUI",567,"addItem",4999,"moveItem",5122)function removeItem(a)if(a._item)then a._item:removeFromParentAndCleanup(
true)a._item=nil a._itemW,a._itemH=0,0 end end _B(_M,"regSlot",1258,"clearSlotList",209)function checkTouchOverSlotEnd(a)
for b,c in ipairs(a._slotList)do if(a._item)then if(a:isPointOutRect(c.rect)==false)then c:onTouchOverEnd(a._item,a._sourceUI)
break end end end end _B(_M,"checkTouchOverSlot",4159)function isPointOutRect(a,b)local c,d=a._item:getPosition()c,d=c+a._itemW
/2,d+10 local e=c<b[1]or d<b[2]or c>b[3]or d>b[4]return e end end)_R("game/manager/EnvelopeRainComponent",function(...)
module(...,seeall("lib.Class"),_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"UIEffectUtil=_RU
"UIEffectUtil"EnvelopeFetchItem=_RM"envelope.EnvelopeFetchItem"POSCONST_ENVELOPE_UP={x=-239,y=-65,w=478,h=198,yDiff=150}
POSCONST_ENVELOPE_DOWN={x=0,y=-65,yDiff=150}FrameRate=UIEffectUtil.FrameRate ARM_PATH="envelope/"ENVELOPE_OPEN_ARM=
"qianghongbaoTX_kaiqi"HONGBAODAI_ARMATURE="hongbaodaiTX_1"FrameRate=UIEffectUtil.FrameRate _ins=nil _B(_M,"ins",951,
"ctor",1010)function initData(a)if g.SDKUtil.getAppleReviewState()then return end if a.isDataInit then return end a.panelLayout
={}g.network:regPushCallback(g.netConst.SC_ENVELOPE_RECEIVE,function(b)a:onReceiveEnvelope(b)end)a.isDataInit=true end
function onReceiveEnvelope(a,b)a.envelopeData=b local c=function(a,b)return a.gold>b.gold end table.sort(b.recv_list,c)
local d=g.mainData.userdata local e=d.uid local f for h,i in ipairs(b.recv_list)do if i.uid==e then f=i.gold break end
end b.num=#b.recv_list b.gottenGold=f g.mainData.userdata:addGoldRecharge(f)end function showEnvelopeRain(a)if a.envelopeData
then a:initCompPanel()a:addBackgroundLayout(1)AudioEngine.playEffectByID(g.soundConst.SOUND_ENVELOPE_OPEN_FLASH)
AudioEngine.playEffectByID(g.soundConst.SOUND_GOLD_FLY)a:addBigEnvelopeArma()local b b=function()local function b(b,c)if
c==TOUCH_EVENT_ENDED then a:removeBackgroundLayout(1)a:addEnvelopeFetchListPanel()end end a.panelLayout[1]:addTouchEventListener(
b)end UIEffectUtil:delayDoCallback(a.panelLayout[1],60,b)end end function addBigEnvelopeArma(a)a.bigEnvelopeArma=
CCArmature:create("hongbaodaiTX_1")local b=a.bigEnvelopeArma:getAnimation()b:setMovementEventCallFunc(function(a,c)if
tonumber(c)==1 then b:play("hongbaodaiTX_changtai")end end)b:play("hongbaodaiTX_1")a.panelLayout[1]:addNode(a.bigEnvelopeArma)
a.bigEnvelopeArma:setPosition(ccp(568,344))end function addEnvelopeFetchListPanel(a)a:addBackgroundLayout(2)local
function b(b,c)if c==TOUCH_EVENT_ENDED then a:removeBackgroundLayout(2)a:removeCompPanel()end end a.panelLayout[2]:addTouchEventListener(
b)a.panel=g.baseJsonUI:new("UI_envelope_record")a.bigEnvelopeTouchGroup:addWidget(a.panel)a:initComp()end function
initComp(a)local b=a.envelopeData a.envelopeBackPnl=a.panel:getUIByName("Panel_envelopeBack")a.envelopeUpImg=a.panel:getUIByName(
"Image_envelopeUp")a.envelopeUpPnl=a.panel:getUIByName("Panel_envelopeUp")a.envelopeDownImg=a.panel:getUIByName(
"Image_envelopeDown")a.headPnl=a.panel:getUIByName("Panel_head")a.nameLab=a.panel:getUIByName("Label_name")a.getNumLab=a.panel:getUIByName(
"Label_getNumber")a.goldLab=a.panel:getUIByName("Label_gold")a.zeroGoldLab=a.panel:getUIByName("Label_zero")a.recordLV=a.panel:getUIByName(
"ListView_record")a.confirmBtn=a.panel:getUIByName("Button_confirm")a.touchPnl=a.panel:getUIByName("Panel_touch")a.lGetListLab
=a.panel:getUIByName("Label_lGetList")g.util.addLabelStrokeHex(a.nameLab,"000000",1)a.confirmBtn:enableTitleStroke(ccc3(
0x82,0x3d,0x0f),1,true)a.recordLVA=ListViewWithBaseCellAdapter:new()a.recordLVA:regUI(a.recordLV,EnvelopeFetchItem,100,0,
1,478,0)a.recordLVA:resetData(b.recv_list)a.confirmBtn:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_UI_BUZHEN)elseif c==TOUCH_EVENT_ENDED then a:removeBackgroundLayout(2)a:removeCompPanel()
end end)a.nameLab:setText(b.uname)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.getNumLab:setText(
string.format("%d/%d",#b.recv_list,b.num))if b.gottenGold==0 then a.zeroGoldLab:setVisible(true)a.goldLab:setVisible(
false)else a.zeroGoldLab:setVisible(false)a.goldLab:setVisible(true)a.goldLab:setText(string.format(lang("envelopeR_1"),
b.gottenGold))end local c=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b.utid,1,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_NONE)a.headPnl:addChild(c)a.touchPnl:setTouchEnabled(true)a:playMotion()end function
playMotion(a)a:initMotion()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)a.envelopeBackPnl:setScale(0.1)a.envelopeBackPnl:runAction(
CCScaleTo:create(10/FrameRate,1))a:addOpenArm()local b b=function()AudioEngine.playEffectByID(g.soundConst.SOUND_ENVELOPE_EXTEND)
a:playEnvelopeExtend()end UIEffectUtil:delayDoCallback(a.panel,15,b)UIEffectUtil:playFadeIn(a.lGetListLab,82,86)for c,d
in ipairs(a.recordLVA:getShowAllCell())do d:playMoveMotion()end UIEffectUtil:playFadeIn(a.confirmBtn,121,125)b=function()
a.touchPnl:setTouchEnabled(false)end UIEffectUtil:delayDoCallback(a.panel,130,b)end _B(_M,"initMotion",6772)function
playEnvelopeExtend(a,b)local c=0 local d=15 local function e()c=c+1 a.envelopeUpPnl:setSize(CCSizeMake(
POSCONST_ENVELOPE_UP.w,POSCONST_ENVELOPE_UP.h+POSCONST_ENVELOPE_UP.yDiff*c/d*2))a.envelopeUpPnl:setPosition(ccp(
POSCONST_ENVELOPE_UP.x,POSCONST_ENVELOPE_UP.y-POSCONST_ENVELOPE_UP.yDiff*c/d))a.envelopeUpImg:setPosition(ccp(
POSCONST_ENVELOPE_UP.w/2,POSCONST_ENVELOPE_UP.h/2-POSCONST_ENVELOPE_UP.yDiff+POSCONST_ENVELOPE_UP.yDiff*c/d*2))a.envelopeDownImg:setPosition(
ccp(POSCONST_ENVELOPE_DOWN.x,POSCONST_ENVELOPE_DOWN.y-POSCONST_ENVELOPE_UP.yDiff*c/d))end a.envelopeExtendTimer=g.timerManager:addTimer(
1/20,e,b,d)end _B(_M,"addOpenArm",5197)function initCompPanel(a)a:loadRes()a.bigEnvelopeTouchGroup=TouchGroup:create()g.layerManager.envelopeRainLayer:addChild(
a.bigEnvelopeTouchGroup)local b=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ENVELOPERAINLAYER)a.bigEnvelopeTouchGroup:setTouchPriority(
b)end function removeCompPanel(a)a.bigEnvelopeTouchGroup:removeFromParentAndCleanup(true)a.bigEnvelopeTouchGroup=nil a:removeRes()
a.envelopeData=nil end function loadRes(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH,ENVELOPE_OPEN_ARM))g.assetManager:loadRes(
string.format("%s%s",ARM_PATH,HONGBAODAI_ARMATURE))end function removeRes(a)g.assetManager:removeRes(string.format(
"%s%s",ARM_PATH,ENVELOPE_OPEN_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,HONGBAODAI_ARMATURE))end
function addBackgroundLayout(a,b)a.panelLayout[b]=Layout:create()a.bigEnvelopeTouchGroup:addWidget(a.panelLayout[b])a.panelLayout[
b]:setSize(CCSizeMake(1136,768))a.panelLayout[b]:setBackGroundColorType(LAYOUT_COLOR_SOLID)a.panelLayout[b]:setBackGroundColor(
ccc3(0,0,0))a.panelLayout[b]:setBackGroundColorOpacity(180)a.panelLayout[b]:setTouchEnabled(true)g.util:adapterNodePosition(
a.panelLayout[b])end function removeBackgroundLayout(a,b)a.panelLayout[b]:removeFromParentAndCleanup(true)a.panelLayout[
b]=nil end end)_R("game/manager/FamousHeroBookManager",function(...)module(...,seeall"lib.Class",_PS)_ins=nil _B(_M,
"ins",951)function ctor(a)a.all_famous_hero_attr_map={}a._famousAttrDirty=true a._lastHeroStateSig=nil end function
invalidateFamousHeroAttr(a)a._famousAttrDirty=true a._lastHeroStateSig=nil end function _getHeroStateSignature(a)local b
=g.mainData and g.mainData.herosData if not b or not b.heroInfoMap then return 0 end local c=(b.num or 0)*1000003 local
d=g.mainData.userdata and g.mainData.userdata.famous_hero_map if d then c=c+(#d)*99991 end for e,f in pairs(b.heroInfoMap)
do c=c+(f.level or 0)+(f.evolve_level or 0)*31+(f.upgrade_level or 0)*127+(f.awake_rank or 0)*509+(f.awake_level or 0)*
1021+(f.gold_rank or 0)*2053+(f.gold_level or 0)*4099+(f.darkGold_rank or 0)*8191+(f.darkGold_level or 0)*16381+(f.purpleGold_rank
or 0)*32771+(f.purpleGold_level or 0)*65537 end return c end function getAllFamousHeroAttrMap(a)local b=a:_getHeroStateSignature()
if(not a._famousAttrDirty)and a._lastHeroStateSig==b and a.all_famous_hero_attr_map then return a.all_famous_hero_attr_map
end a._famousAttrDirty=false a._lastHeroStateSig=b a.all_famous_hero_attr_map={}local c=a:getHeroDBData()for d,e in
ipairs(c)do local f=e local g=e.prototype_id if a:hadHeroByPrototypeId(g)then a:addFamousHeroAttr(f.attr_base)end a:setFamousHeroAddAttr(
f)end return a.all_famous_hero_attr_map end function setFamousHeroAddAttr(a,b)local c=g.mainData.herosData:getHeroInfoListByPrototypeId(
b.prototype_id)for d=1,b.attr_num do local e=b["condition_type"..d]local f=b["condition_num"..d]local h=b["attr"..d]if e
==1 then local i=0 for j,k in ipairs(c)do i=math.max(i,k.level)end if i>=f then a:addFamousHeroAttr(h)end elseif e==2
then local l=0 for m,n in ipairs(c)do l=math.max(l,n.evolve_level)end if l>=f then a:addFamousHeroAttr(h)end elseif e==3
then local o=0 for p,q in ipairs(c)do o=math.max(o,q.upgrade_level)end if o>=f then a:addFamousHeroAttr(h)end elseif e==
4 then local r=0 for s,t in ipairs(c)do r=math.max(r,t.awake_rank*5+t.awake_level)end if r>=f then a:addFamousHeroAttr(h)
end elseif e==5 then local u=0 for v,w in ipairs(c)do u=math.max(u,w.gold_rank*8+w.gold_level)end if u>=f then a:addFamousHeroAttr(
h)end elseif e==6 then local x=0 for y,z in ipairs(c)do x=math.max(x,z.darkGold_rank*8+z.darkGold_level)end if x>=f then
a:addFamousHeroAttr(h)end elseif e==7 then local A=0 for B,C in ipairs(c)do A=math.max(A,C.purpleGold_rank*8+C.purpleGold_level)
end if A>=f then a:addFamousHeroAttr(h)end end end end function getFamousHeroAttr(a,b,c)return a:getAllFamousHeroAttrMap()[
b]or 0 end function addFamousHeroAttr(a,b)if(not b)or(#b<=0)then return end for c,d in ipairs(b)do local e=d[1]local f=d[
2]if not a.all_famous_hero_attr_map[e]then a.all_famous_hero_attr_map[e]=f else a.all_famous_hero_attr_map[e]=a.all_famous_hero_attr_map[
e]+f end end end function hadHeroByPrototypeId(a,b)local c=g.mainData.herosData:getHeroInfoListByPrototypeId(b)local d=
false g.mainData.userdata.famous_hero_map=g.mainData.userdata.famous_hero_map or{}for e,f in ipairs(g.mainData.userdata.famous_hero_map)
do if f==b then d=true end end if(not d)and c and(#c>0)then table.insert(g.mainData.userdata.famous_hero_map,b)end if c
and(#c>0)then return true end if not g.mainData.userdata.famous_hero_map then return false end for h,i in pairs(g.mainData.userdata.famous_hero_map)
do if b==i then return true end end return false end function getHeroDBData(a)if a.dbCityData then return a.dbCityData
end local b=g.databaseManager.famousHeroBookReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(
f)table.insert(d,h)end a.dbCityData=d return d end function hasFamousHeroBookByPrototypeId(a,b)local c=a:getHeroDBData()
for d,e in ipairs(c)do if e.prototype_id==b then return true end end return false end end)_R(
"game/manager/FestivalManager",function(...)module(...,seeall("lib.Class"),_PS)FestivalCsvReader=require(
"game.csvReader.FestivalCsvReader")_ins=nil _B(_M,"ins",951)function ctor(a)a._version=0 a._needUpdate=true a._updateCompleteFun
=nil a._allDbDic={}a._actIndex=0 a:addRemoteListner()end function saveDB(a,b,c)a._allDbDic[b]=c end function getDb(a,b)
return a._allDbDic[b]end function isOpen(a,b)local c=a:getDb(b)if not c then return false end local d=g.timeUtil:getSecondByString(
g.openServerTime)if c.needOpenTime<d then return false end local e=g.timeManager:getServerTime()if c.startTime>e then
return false end if c.endTime<=e then return false end return true end function initDb(a,b)if g.SDKUtil.getAppleReviewState()
then if b then b()end return end if a._needUpdate then a._updateCompleteFun=b a:pullDb(a._version)else if b then b()end
end end function pullDb(a,b)local c=function(b,c)a:handleGetActivityConf(b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_GETACTIVITYCONF,
c,{b},true)end function handleGetActivityConf(a,b,c)if type(b)=="table"then a._version=b.version or a._version local d=
type(b.arrData)=="table"and b.arrData or{}for e,f in pairs(d)do if type(f)=="table"and f["data"]~=nil then local g,h=
pcall(FestivalCsvReader.new,FestivalCsvReader,f["data"],e)if g and h then pcall(h.setVersionData,h,f["version"],f[
"start_time"],f["end_time"],f["need_open_time"])a:saveDB(e,h)end end end end a:setNeedUpdateFlag(false)local i=a._updateCompleteFun
a._updateCompleteFun=nil if i then i()end end function addRemoteListner(a)local b=function(b)a:handleCsvUpdate(b)end g.network:ins():regPushCallback(
g.netConst.SC_ACTIVITY_NEWCONF,b,true)end function handleCsvUpdate(a,b)a:setNeedUpdateFlag(true)sendNotification(g.noteConst.NOTE_ACTIVITY_CSV_NEED_UPDATE)
end function setNeedUpdateFlag(a,b)a._needUpdate=b end function updateRemoteCsv(a,b)if a._needUpdate then a._updateCompleteFun
=b a:pullDb(a._version)else if b then b()end end end end)_R("game/manager/FirstRideManager",function(...)module(...,
seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951,"ctor",2)function openMainPanel(a,b)if not g.mainData.firstRideData:firstRideIsOpen()
then g.alertSuspend:showAlert(lang("translate_3170"))return end g.mainData.firstRideData.clicked_tips_menu=true
sendNotification(g.firstRideConst.FIRST_RIDE_TIPS_MENU)local c=nil local d=g.mainData.firstRideData:getPeriodFirstRide()
local e=g.mainData.firstRideData:firstRidePlayerState()local f=g.mainData.firstRideData.info.my_final g.util.dump(e,
"statestatestatestatestate")g.util.dump(d,"period_infoperiod_infoperiod_info")if d.period==g.firstRideConst.FIRST_RIDE_PERIOD_SIGN
then if e==g.firstRideConst.FIRST_RIDE_SIGNED_GROUP or e==g.firstRideConst.FIRST_RIDE_HAVE_GROUP then c=g.panelNameConst.firstRideGroupPanel
else c=g.panelNameConst.firstRideSignPanel end elseif d.period==g.firstRideConst.FIRST_RIDE_PERIOD_GROUP then if e==g.firstRideConst.FIRST_RIDE_SIGNED_GROUP
or e==g.firstRideConst.FIRST_RIDE_HAVE_GROUP then c=g.panelNameConst.firstRideGroupPanel else c=g.panelNameConst.firstRideSignPanel
end elseif d.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then if e==g.firstRideConst.FIRST_RIDE_SIGNED_SINGLE or e
==g.firstRideConst.FIRST_RIDE_SIGNED_GROUP or g.mainData.firstRideData.watch_room_id then c=g.panelNameConst.firstRideFightPanel
elseif e==g.firstRideConst.FIRST_RIDE_HAVE_GROUP then c=g.panelNameConst.firstRideGroupPanel else c=g.panelNameConst.firstRideSignPanel
end elseif d.period==g.firstRideConst.FIRST_RIDE_PERIOD_CHEER then c=g.panelNameConst.firstRideCheerPanel elseif d.period
==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then if(e==g.firstRideConst.FIRST_RIDE_SIGNED_SINGLE and f)or(e==g.firstRideConst.FIRST_RIDE_SIGNED_GROUP
and f)or g.mainData.firstRideData.watch_room_id then c=g.panelNameConst.firstRideFightPanel else c=g.panelNameConst.firstRideCheerPanel
end elseif d.period==g.firstRideConst.FIRST_RIDE_PERIOD_CLOSE or d.period==g.firstRideConst.FIRST_RIDE_PERIOD_LIKE or d.period
==g.firstRideConst.FIRST_RIDE_PERIOD_STOP then c=g.panelNameConst.firstRideLikePanel end if g.moduleManager.getCurrentSceneName()
==g.sceneNameConst.firstRideFightScene then g.moduleManager.backScene()g.moduleManager.forceCloseAllPanel()end g.moduleManager.open(
c,b)end end)_R("game/manager/FixedTimeRefreshDataManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,
"ins",1573)_refreshMap=nil _refreshNoDelayMap=nil function ctor(a)a._refreshMap={}a._refreshNoDelayMap={}super.ctor(a)
regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)regNotification(g.noteConst.FIXED_TIME_REACH_NO_DELAY,
a._fixedTimeRefreshDataNoDelay,a)end function regNeedRefreshData(a,b,c)if b==nil then Logger.showFatal(
"往FixedTimeRefreshDataManager中注册的instance是nil")return end if c==nil then Logger.showFatal(
"往FixedTimeRefreshDataManager中注册的refreshFunc是nil")return end if type(c)~="function"then Logger.showFatal(
"往FixedTimeRefreshDataManager中注册的refreshFunc不是方法")return end if a._refreshMap[b]then print(
"重复注册FixedTimeRefreshDataManager.regNeedRefreshData")return end a._refreshMap[b]=c end function unregNeedRefreshData(a,b)
if b==nil then Logger.showFatal("往FixedTimeRefreshDataManager中unregNeedRefreshData注册的instance是nil")return end a._refreshMap[
b]=nil end function _fixedTimeRefreshData(a,b)Logger.showTrace(
"----------------FixedTimeRefreshDataManager._fixedTimeRefreshData")local c={}for d,e in pairs(a._refreshMap)do c[d]=e
end local f=type(b)=="table"and b["data"]or nil for g,h in pairs(c)do if type(h)=="function"then local ok,err=pcall(h,g,f)if not ok then Logger.showWarning("fixedTimeRefreshData err: "..tostring(err))end end end end function regNeedRefreshDataNoDelay(a,b,c)if b==nil then Logger.showFatal(
"往FixedTimeRefreshDataManager中注册的noDelay的instance是nil")return end if c==nil then Logger.showFatal(
"往FixedTimeRefreshDataManager中注册的noDelay的refreshFunc是nil")return end if type(c)~="function"then Logger.showFatal(
"往FixedTimeRefreshDataManager中注册的noDelay的refreshFunc不是方法")return end if a._refreshNoDelayMap[b]then print(
"重复注册FixedTimeRefreshDataManager.regNeedRefreshDataNoDelay")return end a._refreshNoDelayMap[b]=c end function
unregNeedRefreshDataNoDelay(a,b)if b==nil then Logger.showFatal(
"往FixedTimeRefreshDataManager中unregNeedRefreshDataNoDelay注册的instance是nil")return end a._refreshNoDelayMap[b]=nil end
function _fixedTimeRefreshDataNoDelay(a,b)Logger.showTrace(
"----------------FixedTimeRefreshDataManager._fixedTimeRefreshDataNoDelay")local c={}for d,e in pairs(a._refreshNoDelayMap)
do c[d]=e end local f=type(b)=="table"and b["data"]or nil for g,h in pairs(c)do if type(h)=="function"then local ok,err=pcall(h,g,f)if not ok then Logger.showWarning("fixedTimeRefreshDataNoDelay err: "..tostring(err))end end end end end)_R("game/manager/FloatTipsManager",function(...)
module(...,seeall("lib.Class"),_PS)_B(_M,"new",2892,"ctor",3145)_ins=nil _B(_M,"ins",951,"regNode",7592,"hide",3325)
function initData(a)a.tb={}a.tb[g.floatTipsTypeConst.GEM_TYPE]=require("ui.floatTips.TemplateGemFloatTip")a.tb[g.floatTipsTypeConst.NORMAL_TYPE]
=require("ui.floatTips.NormalFloatTip")a.tb[g.floatTipsTypeConst.ITEM_TYPE]=require("ui.floatTips.TemplateItemFloatTip")
a.tb[g.floatTipsTypeConst.HERO_TYPE]=require("ui.floatTips.TemplateHeroFloatTip")a.tb[g.floatTipsTypeConst.SKILL_TYPE]=
require("ui.floatTips.TemplateSkillFloatTip")a.tb[g.floatTipsTypeConst.MONSTER_TYPE]=require(
"ui.floatTips.TemplateMonsterFloatTip")a.tb[g.floatTipsTypeConst.AWAKE_TYPE]=require(
"ui.floatTips.TemplateAwakeFloatTip")a.tb[g.floatTipsTypeConst.GODANIMAL_SKILL_TYPE]=require(
"ui.floatTips.TemplateGodAnimalSkillFloatTip")end end)_R("game/manager/FullScreenTipsManager",function(...)module(...,
seeall("lib.Class"),_PS)NORMAL_TYPE=1 ITEM_TYPE=2 HERO_TYPE=3 MONSTER_TYPE=5 HERO_LEGEND_ITEM=6 _isTM=false _ins=nil
function new(a,...)if rawget(a,"_ins")~=nil then Logger.showFatal("FullScreenTipsManager 是一个单例，不能手动初始化")end return super.new(
a,...)end function ctor(a,...)super.ctor(a,...)a:_initData()end _M=getfenv(1)_B(_M,"ins",4937)function regNode(a,b,c,d,e,
f,h)if b==nil then return end local i=a.tb[c]if i==nil then return end local j=function(b,c)if c==TOUCH_EVENT_BEGAN then
if e then AudioEngine.playEffectByID(e)end elseif c==TOUCH_EVENT_ENDED then if d and type(d)=="function"then d=d()end if
f then f()end local j=(a._isTM and g.panelNameConst_TM)or g.panelNameConst local k=(a._isTM and g.databaseManager_TM)or
g.databaseManager if d.item then if d.item.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then g.moduleManager.open(j.heroFragmentTips,
d)return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT and d.item.dbItem.is_able_preview==2 then if h then g.moduleManager.open(
j.itemChooseTips2,d.item)else g.moduleManager.open(j.itemChooseTips,d.item)end return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT
and d.item.dbItem.is_able_preview==1 and d.item.dbItem.id>20125 and d.item.dbItem.id<20129 then g.moduleManager.open(j.itemPreviewTips,
d.item)return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then g.moduleManager.open(g.panelNameConst.spiritPopPanel,{
tid=d.item.dbItem.id})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE then g.moduleManager.open(j.brochureInfoTips,{
brochureId=d.item.dbItem.id})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then g.moduleManager.open(
j.brochureFragmentTips,{brochureFragmentId=d.item.dbItem.id})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_PET
then g.moduleManager.open(j.petInfoTips,{petId=d.item.dbItem.id})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_PET_FRAGMENT
then g.moduleManager.open(j.petFragmentTips,d)return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
g.moduleManager.open(g.panelNameConst.godAnimalPanel,{godAnimalId=d.item.dbItem.id})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then g.moduleManager.open(g.panelNameConst.godAnimalFragmentPanel,{godAnimalFragmentId=d.item.dbItem.id})return elseif d.item.tempItemType
==g.itemConsts.ITEM_TYPE_GOD then g.moduleManager.open(j.godPopPanel,{godId=d.item.dbItem.id})return elseif d.item.tempItemType
==g.itemConsts.ITEM_TYPE_GEM then g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=d.item,title=lang(
"translate_1566")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_YANWU_SOUL then g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{
item=d.item,title=lang("translate_3512")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then g.moduleManager.open(
j.halidomAndGemTip,{item=d.item,title=lang("translate_1566")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_PILL
then g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=d.item,title=lang("translate_2064")})return elseif d.item.tempItemType
==g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT then g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=d.item,title
=lang("ui_2601")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT then g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{
item=d.item,title=lang("translate_2101")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=d.item,title=lang("translate_2636")})return elseif d.item.tempItemType
==g.itemConsts.ITEM_TYPE_BINGSHU_FRAGMENT then g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=d.item,title
=lang("ui_3375")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT then g.moduleManager.open(
g.panelNameConst.halidomAndGemTip,{item=d.item,title=lang("translate_2730")})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND
or d.item.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then g.moduleManager.open(g.panelNameConst.heroLegendItemPanel,{
item=d.item,is_tempalte_item=true})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_SKILL then g.moduleManager.open(
g.panelNameConst.soulSkillPreviewPanel,d.item)return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR then
g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{d.item.dbItem.id,1})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT
then g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{d.item.dbItem.composit_id,3})return elseif d.item.tempItemType
==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT then g.moduleManager.open(g.panelNameConst.counsellorArmFragmentPanel,d.item)
return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then g.moduleManager.open(g.panelNameConst.counsellorArmInfoPanel,
d.item)return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE then g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{
item=d.item,is_other_view=true})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT then local
l=g.databaseManager.hunshiFragmentInfoReader:getRowById(d.item.dbItem.id).composit_id if not l then local m=i:new(d,b)g.layerManager.tipsLayer:addChild(
m)else local n=require("game.struct.item.SoulStoneItem"):new()n:initDataByTid(l)g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{
item=n,is_other_view=true})end return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE then g.moduleManager.open(
g.panelNameConst.soulJadeMainPanel,{item=d.item,is_other_view=true})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT
then local o=g.databaseManager.hunyuFragmentInfoReader:getRowById(d.item.dbItem.id).composit_id if not o then local p=i:new(
d,b)g.layerManager.tipsLayer:addChild(p)else local q=require("game.struct.item.SoulJadeItem"):new()q:initDataByTid(o)g.moduleManager.open(
g.panelNameConst.soulJadeMainPanel,{item=q,is_other_view=true})end return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_PLOY_FRAGMENT
then g.moduleManager.open(j.halidomAndGemTip,{item=d.item,title=lang("ui_4961")})return elseif not a._isTM and d.item.tempItemType
==g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT then g.moduleManager.open(g.panelNameConst.topAnimalFragmentPanel,{
topAnimalFragmentId=d.item.dbItem.id})return elseif d.item.tempItemType==g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT then
g.moduleManager.open(j.halidomAndGemTip,{item=d.item,title=lang("ui_5152")})return else local r=i:new(d,b)g.layerManager.tipsLayer:addChild(
r)end elseif d.hid then local s=k.heroReader:getRowById(d.hid)if s.is_show==1 then g.moduleManager.open(j.heroInfoTips,{
hid=d.hid,isNotOpenOtherModule=d.isNotOpenOtherModule})else g.alertSuspend:showAlert(lang("hero_no_open"))end return
elseif d.rewardType then local t=i:new(d,b)g.layerManager.tipsLayer:addChild(t)elseif d.fashionId then g.moduleManager.open(
j.fashionInfoPanel,d.fashionId)elseif d.heroSkinId then local pnc=a._isTM and g.panelNameConst_TM or g.panelNameConst g.moduleManager.open(pnc.heroSkinPreviewPanel or g.panelNameConst.heroSkinPreviewPanel,d.heroSkinId)elseif d.heroDressId then local dbm=a._isTM and g.databaseManager_TM or g.databaseManager local pnc=a._isTM and g.panelNameConst_TM or g.panelNameConst local row=dbm.heroDressReader:getRowById(d.heroDressId)if row and row.is_heroStory==1 then g.moduleManager.open(pnc.heroStoryDressInfoPanel or g.panelNameConst.heroStoryDressInfoPanel,d.heroDressId)else g.moduleManager.open(pnc.heroDressInfoPanel or g.panelNameConst.heroDressInfoPanel,d.heroDressId)end elseif d.heroTitleId then g.moduleManager.open(j.heroTitleInfoPanel,d.heroTitleId)elseif d.babelTowerItemId
then g.moduleManager.open(j.bagTowerItemTip,{tid=d.babelTowerItemId})elseif d.twinsBattleItem then g.moduleManager.open(
g.panelNameConst.twinsBattleItemTipsInfoPanel,{item=d.twinsBattleItem})end end end if a._isTM and type(d)=="table"and d.item
and g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE==d.item.tempItemType and d.item.dbItem["meaning_id"][1][1]==4 then
local k={}for l,m in pairs(d)do k[l]=m end local n=require("game.struct.item.TemplateItem"):new()n:initData(d.item.dbItem[
"meaning_id"][1][2],d.item.dbItem["meaning_id"][1][3])k.item=n a:regNode(b,c,k,e,f,h)return end b:setTouchEnabled(true)b:addTouchEventListener(
j)end function _initData(a)a.tb={}a.tb[NORMAL_TYPE]=require("ui.fullScreenTips.TemplateNormalFullScreenTips")a.tb[
ITEM_TYPE]=require("ui.fullScreenTips.TemplateItemFullScreenTips")a.tb[HERO_TYPE]=require(
"ui.fullScreenTips.TemplateHeroFullScreenTips")a.tb[MONSTER_TYPE]=require(
"ui.fullScreenTips.TemplateMonsterFullScreenTips")a.tb[HERO_LEGEND_ITEM]=require(
"ui.fullScreenTips.TemplateHeroLegendFullScreenTips")end function regTouchListener(a,b,c,d,e)if b==nil then return end
if e==nil then e=58 end b._isLongTag=false local f=function(a,f)if f==TOUCH_EVENT_BEGAN then b._isLongTag=false b._timerId
=nil if e then AudioEngine.playEffectByID(e)end if d then b._timerId=g.timerManager:addMsTimer(nil,300,function()g.timerManager:removeMsTimer(
b._timerId)b._timerId=nil b._isLongTag=true end,1)end elseif f==TOUCH_EVENT_ENDED then if b._isLongTag then if d then d()
end else g.timerManager:removeMsTimer(b._timerId)b._timerId=nil if c then c()end end b._isLongTag=false end end b:setTouchEnabled(
true)b:addTouchEventListener(f)end regTouchListenerEx=regTouchListener end)_R("game/manager/HeroDressStoryManager",
function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951,"ctor",2)function getDressAngerBuff(a,b)local c
=0 for d,e in ipairs(b)do local f=g.mainData.heroDressData._heroDressData[e].isHave if f then local h=g.databaseManager.heroDressReader:getRowById(
e).dress_anger_init for i,j in ipairs(h)do c=c+j[2]end end end return c/100 end function getDressAttackBuff(a,b)local c=
0 for d,e in ipairs(b)do local f=g.mainData.heroDressData._heroDressData[e].isHave if f then local h=g.databaseManager.heroDressReader:getRowById(
e).dress_attack_init for i,j in ipairs(h)do c=c+j[2]end end end return c/100 end end)_R("game/manager/IniterManager",
function()return function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951,"ctor",1010)local function
_safeRemovePushCallback(a)if not(g and g.network and type(g.network.mContext)=="table"and a~=nil)then return end g.network.mContext[
a]=nil end local function _teardownEnvelopeRain()if not(g and g.envelopeRainComponent)then return end local a=g.envelopeRainComponent
if a.envelopeExtendTimer and g.timerManager and g.timerManager.removeTimer then g.timerManager:removeTimer(a.envelopeExtendTimer)
a.envelopeExtendTimer=nil end if a.bigEnvelopeTouchGroup then pcall(function()a:removeCompPanel()end)end a.panelLayout={}
a.envelopeData=nil a.isDataInit=false end local function _teardownMsgBoard()if not(g and g.mainData and g.mainData.msgBoardData)
then return end g.mainData.msgBoardData._personMsgData={}end local function _resetSiblingSessionManagers()if g and g.systemNotificationManager
then local a=g.systemNotificationManager if g.noteConst and g.noteConst.NOTE_ENTER_BACKGROUND and rawget(_G,
"hasNotification")and hasNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a)then removeNotification(g.noteConst.NOTE_ENTER_BACKGROUND,
a)end a.isDataInit=false end if g and g.foregroundBackgroundUtil then local b=g.foregroundBackgroundUtil if g.noteConst
and rawget(_G,"hasNotification")then if g.noteConst.NOTE_ENTER_BACKGROUND and hasNotification(g.noteConst.NOTE_ENTER_BACKGROUND,
b)then removeNotification(g.noteConst.NOTE_ENTER_BACKGROUND,b)end if g.noteConst.NOTE_BACKTO_GAME and hasNotification(g.noteConst.NOTE_BACKTO_GAME,
b)then removeNotification(g.noteConst.NOTE_BACKTO_GAME,b)end end b.init_finish=nil b.time_enterBackground=nil end end
function initData(a)if a.isDataInit then return end if g and g.netConst then _safeRemovePushCallback(g.netConst.SC_ENVELOPE_RECEIVE)
_safeRemovePushCallback(g.netConst.SC_MSGBOARD_GET_PERSON_MSG)end if g and g.envelopeRainComponent then g.envelopeRainComponent.isDataInit
=false g.envelopeRainComponent:initData()end if g and g.mainData and g.mainData.msgBoardData then g.mainData.msgBoardData:initData()
end a.isDataInit=true end function reset(a,b)if g and g.netConst then _safeRemovePushCallback(g.netConst.SC_ENVELOPE_RECEIVE)
_safeRemovePushCallback(g.netConst.SC_MSGBOARD_GET_PERSON_MSG)end _teardownEnvelopeRain()_teardownMsgBoard()
_resetSiblingSessionManagers()a.isDataInit=false if b then _ins=nil end end function dispose(a)a:reset(true)super.dispose(
a)end function resetInstance(a)if _ins~=nil then _ins:reset(true)_ins=nil end end end end,true)_R(
"game/manager/InvitedManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function invited(
a,b,c)local d=a:_getContent(b)g.SDKUtil.invite(d,c)end function _getContent(a,b)local c={}c.channel="0"c.title=lang(
"translate_782")c.message=lang("ui_845")c.imageURL=""c.imagePath=CCFileUtils:sharedFileUtils():fullPathForFilename(
"platformRes/share/s_1.jpg")c.eventType=102 return c end end)_R("game/manager/LevelRewardManager",function()return
function(...)module(...,seeall("lib.Class"),package.seeall)copyProxy=require("game.modules.copy.CopyProxy"):ins()
heroLegendStronghProxy=require("game.modules.heroLegend.copy.strongh.HeroLegendStronghProxy"):ins()_ins=nil function ins(
self)_ins=_ins or self:new()return _ins end function new(self,...)if _ins~=nil then Logger.showFatal(
"TipsManager 是一个单例，不能手动初始化")end return super.new(self,...)end function ctor(self)self.switchArray={}self.sceneNotShowTab
={}self.sceneNotShowTab[g.sceneNameConst.normalFightScene]=true self.sceneNotShowTab[g.sceneNameConst.arenaFightScene]=
true self.sceneNotShowTab[g.sceneNameConst.unifyWorldFightScene]=true self.sceneNotShowTab[g.sceneNameConst.robTreasureFightScene]
=true self.sceneNotShowTab[g.sceneNameConst.plunderFightScene]=true self.sceneNotShowTab[g.sceneNameConst.tradeFightScene]
=true self.sceneNotShowTab[g.sceneNameConst.mineFightScene]=true end function run(self)self.curLv=g.mainData.userdata.level
self.newLv=self.curLv self:addBindable()self:addNoter()end function addBindable(self)g.mainData.userdata:bindSetter(
"level",self._levelChange,self)end function addNoter(self)if not hasNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,self)
then regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,self._openSwitchHandler,self)end if not hasNotification(g.noteConst.SCENE_CHANGE_NOTE,
self)then regNotification(g.noteConst.SCENE_CHANGE_NOTE,self.sceneChange,self)end if not hasNotification(g.noteConst.OPENSWITCH_TASK_OPEN_NOTE,
self)then regNotification(g.noteConst.OPENSWITCH_TASK_OPEN_NOTE,self._taskOpenSwitchHandler,self)end end function
_openSwitchHandler(self,note)self.switchArray=g.util:mergeTable(self.switchArray,note.data)if#self.switchArray>0 then
self.switchOpen=true end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_93,false)then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_KUAFUZIYUANKUANG,isShow=false,
isAct=true,isOpen=true})end end function _taskOpenSwitchHandler(self)if self.switchOpen then self:functionOpenPanel()end
end function sceneChange(self,note)if self.switchOpen then self:functionOpenPanel()else if self.sceneNotShowTab[g.moduleManager:getCurrentSceneName()]
then return end if self.curLv~=g.mainData.userdata.level or#self.switchArray==0 then self:_checkCopyDialog(function()
self:_checkOpenNewCopyChapter()end)return end end end function _checkCopyDialog(self,cb)Logger.showInfo(
"_checkCopyDialog1--")if self.sceneNotShowTab[g.moduleManager:getCurrentSceneName()]then return end Logger.showInfo(
"_checkCopyDialog--")copyProxy:checkFightBackToCopyEndDialog(cb)heroLegendStronghProxy:checkFightBackToCopyEndDialog()
end function _checkRebel(self,cb)copyProxy:checkRebel(cb)end function _checkOpenNewCopyChapter(self)local function cb()
if not copyProxy:checkOpenNewCopy()then self:_checkRebel()else copyProxy:clearRebel()end end copyProxy:checkHasPassChapterMotion(
cb)end function _levelChange(self)if self.curLv==g.mainData.userdata.level then self:_checkCopyDialog(function()self:_checkOpenNewCopyChapter()
end)return end copyProxy:clearRebel()self._guideNodeId=nil self.newLv=g.mainData.userdata.level self:levelRewardOpenPanel()
sendNotification(g.noteConst.LEVEL_CHANGE_NOTE,{lv=self.newLv})end function levelRewardOpenPanel(self)local okAdh,adh=
pcall(require,"core.AutoDungeonHelper")if okAdh and adh and adh.isAnyAutoActive()then self.curLv=self.newLv return end
if self.newLv>self.curLv then if self.newLv==6 then g.SDKUtil.trackEvent("level_6",{uid=g.loginHash.qid,role_id=g.mainData.userdata.pid,
server_id=g.mainData.userdata.server_id})end local tab=g.databaseManager.levelRewardReader:getIdsByConditionStr(string.format(
'id == "%s"',self.newLv))if#tab>0 then g.moduleManager.open(g.panelNameConst.levelRewardPanel,self.newLv)else Logger.showFatal(
"=.=策划大神，level_reward表中木有找到等级："..self.newLv)end end end function _levelRewardEnd(self)local function cb()local endCb=
function()sendNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL)end self:_checkRebel(endCb)end copyProxy:checkHasPassChapterMotion(
cb)end function functionOpenPanel(self)local okAdh,adh=pcall(require,"core.AutoDungeonHelper")if okAdh and adh and adh.isAnyAutoActive()
then self.switchOpen=false self.switchArray={}self.curLv=self.newLv return end if self.sceneNotShowTab[g.moduleManager:getCurrentSceneName()]
then return end self.switchOpen=false if self.curLv==g.mainData.userdata.level and#self.switchArray==0 then self:_checkCopyDialog(
function()self:_checkOpenNewCopyChapter()end)self:_levelRewardEnd()return end self.curLv=self.newLv local function cb()
if g.mainData.limitLvGiftData:getDbDataByLv(g.mainData.userdata.level)then copyProxy:clearRebel()copyProxy:fightForceClose()
g.moduleManager.open(g.sceneNameConst.mainScene)g.moduleManager.open(g.panelNameConst.limitLvGiftFunOpenPanel,{id=g.mainData.userdata.level})
return end if#self.switchArray==0 then self:_levelRewardEnd()return end self._guideNodeId=nil local nodeId=self.switchArray[
1]local isHint=false for k,v in ipairs(self.switchArray)do if(not isHint)and g.databaseManager.openSwitchReader:isHintById(
v)then nodeId=v isHint=true end if g.databaseManager.openSwitchReader:isTurnMainById(v)then self._guideNodeId=v
copyProxy:fightForceClose()copyProxy:clearRebel()g.moduleManager.open(g.sceneNameConst.mainScene)break end end self.switchArray
={}if self._guideNodeId==nil then if g.databaseManager.openSwitchReader:isHintById(nodeId)then copyProxy:clearRebel()
self._guideNodeId=nodeId g.guideManager:register(self)g.moduleManager.open(g.panelNameConst.functionOpenPanel,{id=nodeId})
else self:_levelRewardEnd()end end end self:_checkCopyDialog(cb)end function getGuideName(self)return
"LevelRewardManager"end function guideProcess(self,guideDto)if guideDto.subFlag==self._guideNodeId then self._guideDto=
guideDto g.guideManager:nextStep(guideDto)self._guideNodeId=nil else g.guideManager:unregister(self)end end function
guideClear(self)if self._guideDto then self._guideDto=nil g.guideManager:unregister(self)end end end end,true)_R(
"game/manager/LinkTargetManager",function(...)module(...,seeall("lib.Class"),_PS)TownConst=_RC"TownConst"CopyConsts=_RM
"copy.CopyConsts"LinkTargetTypeConst=_RC"LinkTargetTypeConst"_linkMap=nil _ins=nil _B(_M,"ins",951)function ctor(a)super.ctor(
a)a:_initData()end _B(_M,"_linkType5",1840,"_linkType6",1840,"_linkTypeCopy",1136,"_linkTypeCopyChapter",2474,
"_linkTypeCopyId",2475,"_linkTypeCopyFirstNotFullStar",2095)function _linkTypeEliteCopyChapterSelect(a,b)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_21,true)then g.moduleManager.open(g.panelNameConst.copySelectPanel,{copyKind=CopyConsts.COPY_KIND_ELITE,
openChapterId=b})end end function _linkTypeEliteCopyId(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_21,
true)then a:_linkTypeCopyId(b)end end _B(_M,"_linkTypeArena",3003,"_linkTypeWorldBoss",2,"_linkTypeMonster",1162,
"_linkTypeTower",4353)function _linkDotaPurgatory(a)if not g.mainData.dotaData:isOpen()then local b=g.databaseManager.dotaConfigReader:getPurgatoryOpenLv()
g.alertSuspend:showAlert(string.format(lang("translate_357"),b))return end if not g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_14,true)then return end g.moduleManager.open(g.sceneNameConst.dotaScene,nil,true)g.moduleManager.open(
g.panelNameConst.dotaPurgatoryPanel,nil,true)end _B(_M,"_linkTypeTrade",1742,"_linkTypeHero",1152,
"_linkTypeHeroStrongth",203,"_linkTypeHeroProgress",1119,"_linkTypeHeroDevelop",202,"_linkTypeHeroSworn",204,
"_linkTypeDaytask",2103,"_linkTypeAchievement",2104,"_linkTypeCelebrity",1725,"_linkTypeHandbook",1151,
"_linkTypeHandbookId",201)function _linkTypeBag(a,b)g.bagManager:openBagById(b)end _B(_M,"_linkTypeItemBag",1116,
"_linkTypeBagEnd",2210,"_linkTypePlunder",205,"_linkTypeDrink",1137,"_linkTypePosition",1168,"_linkTypeRefinery",942,
"_linkTypeReborn",2218)function _linkTypeSmithyForge(a)local b=TownConst.BUILDING_TYPE_SMITHY local c=g.mainData.townData:getFirstBuildingIDByType(
b)if c then local d=g.mainData.townData:getBuildingInfo(b,c)g.moduleManager.open(g.panelNameConst.mainBaseUpgradePanel,{
dto=d,page=TownConst.TOWN_PAGE_OTHER_2})else g.alertSuspend:showAlert(lang("translate_46"))end end _B(_M,
"_linkTypeBuildingList",1182,"_linkTypeTown",206)function _linkTypeMainbaseLevy(a)local b=g.mainData.townData:getBuildingInfo(
TownConst.BUILDING_TYPE_MAINBASE,1)g.moduleManager.open(g.panelNameConst.mainBaseUpgradePanel,{dto=b,page=TownConst.TOWN_PAGE_OTHER_1})
end _B(_M,"_linkTypeMainbaseAffair",1181)function _linkTypeWorkshopMake(a)local b=TownConst.BUILDING_TYPE_WORKSHOP local
c=g.mainData.townData:getFirstBuildingIDByType(b)if c then local d=g.mainData.townData:getBuildingInfo(b,c)g.moduleManager.open(
g.panelNameConst.workShopUpgradePanel,{dto=d,page=TownConst.TOWN_PAGE_OTHER_1})else g.alertSuspend:showAlert(lang(
"translate_47"))end end function _linkTypeLevy(a)a:_linkTypeMainbaseLevy()end function _linkTypeAffaire(a)a:_linkTypeMainbaseAffair()
end _B(_M,"_linkTypeLegionJoin",1160,"_linkTypeLegion2",4693,"_linkTypeLegionCrossServer",4692)function _linkTypeLegion4(
a)if g.mainData.legionData:getGuildID()then g.moduleManager.open(g.sceneNameConst.legionScene,nil,true)else g.alertSuspend:showAlert(
lang("shen_1"))end end _B(_M,"_linkTypeFindNpc",1850)function _linkTypeShop(a,b)g.shopManager:openShopById(b)end _B(_M,
"_linkTypeEquipStrong",693,"_linkTypeEquipAdvance",692,"_linkTypeRaffle",1170,"_linkTypeCampaign",1125,
"_linkTypeFormation",1728)function _linkTypeShopSelect(a,b)g.moduleManager.open(g.panelNameConst.shopEnterPanel,nil,true)
end _B(_M,"_linkTypeRecharge",1189,"_linkTypeFriend",1145,"_linkTypeEquipBag",1111,"_linkTypeHeroBag",1119)function
_linkTypeActivity(a)g.moduleManager.open(g.panelNameConst.activityPanel)end _B(_M,"_linkTypeReward",1174)function
_linkTypeAstrolabe(a)g.moduleManager.open(g.panelNameConst.astrolabePanel)end _B(_M,"_linkType7dayActivity",1105,
"_linkType7dayActivity2",1815)function _linkType7dayActivity3(a)local b=require(
"game.modules.main.activityMenu.EnActivityMenuProxy")b:ins():openThirtyDayPanel()end _B(_M,"_linkTypeRobTreasure",1738,
"_linkTypeActivityBox",2086,"_linkTypeActivithGrowth",2092,"_linkTypeDailyCopy",2365,"_linkTypeCopySelectPanel",6693,
"_linkTypeGM",1146)function _linkTypeFiendBoss(a)if g.mainData.userdata.fiend_close==true then g.alertSuspend:showAlert(
lang("shen_2"))return end g.moduleManager.open(g.sceneNameConst.bossScene,nil,true)end _B(_M,"_linkTypeRebel",1737,
"_linkTypeJiangxin",4209,"_linkTypeMainScene",1191,"_linkTypeRankList",1172,"_linkTypeRankListById",2476,"_linkTypeMine",
1736,"_linkTypeMail",2366,"_linkTypeChat",1126,"_linkTypeLegionScene",1812,"_linkTypeOnlineReward",2088,
"_linkTypeDiscover",6519,"_linkTypeOnlineReward1",1164,"_linkTypeOnlineReward2",1163,"_linkTypeOnlineReward3",1165)
function _linkTypeFcActivity(a)local b=require("game.modules.main.activityMenu.EnActivityMenuProxy")b:ins():openActFcPanel()
end function _linkTypeTreasureCompose(a)g.decomposeManager:openLinkById(6)end _B(_M,"_linkTypeTreasureBag",1909,
"_linkTypeAwakeTreasureBag",1907,"_linkTypeOpenBox",1166,"_linkTypeFormationReccomend",2102,"_linkTypeLimitLvGift",2166,
"_linkTypeBuyCoin",1506,"_linkTypeFcStrengthen",1509,"_linkTypeOpenFunc",2477,"_linkTypeFirstGift",2473,"_linkTypeSwap",
1845,"_linkTypeRaffleVip",1508,"_linkTypeDelFeedback",1505)function _linkTypeActStar(a)if g.mainData.starLevelData:isopen()
==true then g.moduleManager.open(g.panelNameConst.actStarPanel)else g.alertSuspend:showAlert(lang("activity_2"))end end
_B(_M,"_linkTypeMammon",1124,"_linkTypeBoss",4272,"_linkTypeSpiritBag",1120,"_linkTypeYanWuBag",1122,
"_linkTypePreySpirit",1169,"_linkTypeFestivalActivityPanel",1841,"_linkTypeFestivalActivity2Panel",1842,
"_linkTypeFestivalActivity3Panel",1843,"_linkTypeGuildCopySelect",2177,"_linkTypeGuildBattleMapScene",1733,
"_linkTypeArenaCS",1906,"_linkTypePetBag",1908,"_linkTypePassCity",1539,"_linkTypeInnerBrowser",2,"_linkTypeSwapCountry",
1177,"_linkTypeNewYearAct",1104)function _linkTypeWorldTeam(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_81,
true)then WorldTeamProxy=require("game.modules.worldTeam.WorldTeamProxy")WorldTeamProxy:ins():checkOpenWorldTeam()end
end function _linkTypeWorldTeamInvite(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_81,true)then
WorldTeamProxy=require("game.modules.worldTeam.WorldTeamProxy")WorldTeamProxy:ins():sendGetWorldTeamInfo(function()g.moduleManager.open(
g.panelNameConst.worldTeamInfoPanel)end)end end _B(_M,"_linkTypeFindBack",1141,"_linkTypeSigninFestival",1538,
"_linkTypeRaffleVipRed",1171,"_linkTypePetBook",2098,"_linkTypeActReturn",1807,"_linkTypeFestivalRedBag",1140,
"_linkTypeGiveGold",2089,"_linkTypeBindPhone",2087)function _linkTypeUserCenter(a)g.SDKUtil.enterUserCenter()end
function _linkTypeDailyFundraw(a)if not g.mainData.actDailyFundDrawData:isOpen()then return end g.moduleManager.open(g.panelNameConst.actDailyFundDrawPanel)
end _B(_M,"_linkTypeActivityBack",1106,"_linkTypeDailyGiftBag",2093,"_linkTypeActivityYuanxiao",1107,
"_linkTypeActivityValentine",1808,"_linkTypeActivityHappyLottery",1536,"_linkTypeActivityArmRecuit",1535,
"_linkTypeCrossBattle",1810,"_linkTypeWorldSolo",1743,"_linkTypeMineCs",1735,"_linkTypeGodArm",1729)function
_linkTypeGodArmBag(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94,true)then local b=require(
"game.modules.bag.BagConst.BagConsts")g.bagManager:openBagById(b.DB_BAG_GOD)end end _B(_M,"_linkTypeGodArmCopy",1148,
"_linkTypeActivity45",2090,"_linkTypeGodArmRaffle",1149)function _linkTypeRaffleReview(a)g.moduleManager.open(g.panelNameConst.raffleReviewPanel,{
type=2,heroIds=g.mainData.heroBookData:getRecoIds()})end _B(_M,"_linkTypeGodArmBook",2099,"_linkTypeSwapRed",1178,
"_linkTypeMainHandBook",2096,"_linkTypeFashionBook",2100,"_linkTypeAwakeCopy",1809,"_linkTypeAwakeCopyMyinvite",1109,
"_linkTypeTopKing",1741)function _linkTypeJoss(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_101,
true)then g.moduleManager.open(g.sceneNameConst.jossScene,nil,true)end end function _linkTypeGodAnimalBag(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_102,true)then g.moduleManager.open(g.panelNameConst.bagGodAnimalPanel)end end function
_linkTypeGodAnimalTower(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102,true)then g.moduleManager.open(
g.sceneNameConst.godAnimalTowerScene,nil,true)end end _B(_M,"_linkTopkingMatch",1179,"_linkKingRoadSelect",1537,
"_linkKingChicken",2094,"_linkStarSoul",1740,"_linkRobGrain",1201,"_linkActPowerWheel",1534)function _linkPlayerTitle(a)
g.bindableDataChecker:checkDataAvialable(function()g.moduleManager.open(g.panelNameConst.playerTitlePanel)end,{g.mainData.playerTitleData})
end _B(_M,"_linkHeroLegendShop",1192)function _linkHeroLegendRaffle(a)g.bindableDataChecker:checkDataAvialable(function()
g.moduleManager.open(g.panelNameConst.heroLegendRafflePanel)end,{g.mainData.heroLegendRaffleData})end _B(_M,
"_linkHeroLegend",5090,"_linkHeroLegendCopy",1731,"_linkLegionCrossBattle",1813)function _linkBrochureCopy(a)if g.mainData.brochureCopyData.isEnter
then g.alertSuspend:showAlert(lang("translate_1348"))else g.moduleManager.open(g.panelNameConst.brochureCopyPanel)end
end _B(_M,"_linkBrochureBag",1112,"_linkBrochureUpgrade",1724,"_linkMillionQuiz",4033,"_linkTypeActivityMerge",4738,
"_linkTypeActivityLoginRewardReturn",2091,"_linkTypeHuntDeer",1811,"_linkTypeHalidomSys",1730,"_linkTypeGemBag",1115,
"_linkTypeSoulGeneral",5096,"_linkTypeHeroDressBook",2101,"_linkTypeHeroGoldTask",1200,"_linkTypeBabelTower",1110,
"_linkTypeBingFu",1723,"_linkTypeJointSkill",1732)function _linkTypeDiscoverElite(a)if g.mainData.discoverData:isOpen()
then g.moduleManager.open(g.panelNameConst.discoverElitePanel)else g.alertSuspend:showAlert(lang("translate_1812"))end
end _B(_M,"_linkTypeAct3kCelebration",4546,"_linkTypeTeamBattleCS",6578)function _linkTypeTeamBattleCSInvite(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_125,true)then local b=require("game.modules.teamBattleCS.TeamBattleCSProxy"):ins()local c=
function(...)if b.openSign=="ok"then g.moduleManager.open(g.panelNameConst.teamBattleCSPanel)g.moduleManager.open(g.panelNameConst.teamBattleCSTeamListPanel)
elseif b.openSign=="not_open"then g.alertSuspend:showAlert(lang("translate_1894"))else g.alertSuspend:showAlert(lang(
"translate_1894"))end end b:checkDataAvialable(function(...)c()end)end end function _linkTypeFestivalCeremony(a)if g.mainData.activityFestivalCeremonyData:checkIsOpen()
then g.moduleManager.open(g.panelNameConst.activityFestivalCeremonyPanel)else g.alertSuspend:showAlert(lang("ui_1718"))
end end function _linkTypePillCopy(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_126,true)then
local b=require("game.modules.pillCopy.PillCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(g.sceneNameConst.pillCopyScene,
nil,true)g.moduleManager.open(g.panelNameConst.copyEnterPanel,{kind=CopyConsts.COPY_KIND_PILL})end)end end _B(_M,
"_linkTypeActMonsterNian",5929,"_linkTwinsBattle",3218,"_linkTwinsBattleInvite",1185)function _linkTKCeremony(a)if g.mainData.activityTKCeremonyData:checkIsOpen()
then g.moduleManager.open(g.panelNameConst.activityTKCeremonyPanel)else g.alertSuspend:showAlert(lang("ui_1718"))end end
function _linkTypeJointSkillCopy(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_130,true)then local
b=require("game.modules.jointSkillCopy.JointSkillCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(
g.sceneNameConst.jointSkillCopyScene,nil,true)g.moduleManager.open(g.panelNameConst.copyEnterPanel,{kind=CopyConsts.COPY_KIND_JOINTSKILL})
end)end end function _linkFirework(a)if g.mainData.activityFireworkData:checkIsOpen()then g.moduleManager.open(g.panelNameConst.activityFireworkPanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end _B(_M,"_linkGameAssistant",1161,"_linkTypRoyalCity",1739)function
_linkCake(a)if g.mainData.activityCakeData:checkIsOpen()then g.moduleManager.open(g.panelNameConst.activityCakePanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkTypChickenCity(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_135,true)then local b,c=g.mainData.chickenCityData:isOpen()chickenCityConst=require(
"game.consts.ChickenCityConst")if b then g.mainData.chickenCityData:checkChickenCityRed()if c==chickenCityConst.CHICKEN_PROGRESS_ENLISH
then g.moduleManager.open(g.panelNameConst.chickenCityPanel,nil,true)else if g.mainData.chickenCityData:isEnlist()then g.moduleManager.open(
g.sceneNameConst.chickenCityScene,nil,true)else g.moduleManager.open(g.panelNameConst.chickenCityPanel,nil,true)end end
elseif c==chickenCityConst.CHICKEN_PROGRESS_REST then g.moduleManager.open(g.panelNameConst.chickenCityRankPanel,nil,
true)elseif c==chickenCityConst.CHICKEN_PROGRESS_NOTOPEN then g.alertSuspend:showAlert(lang("translate_2239"))end end
end function _linkTypeDarkGoldCopy(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_136,true)then
local b=require("game.modules.darkGoldCopy.DarkGoldCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(
g.sceneNameConst.darkGoldCopyScene,nil,true)g.moduleManager.open(g.panelNameConst.copyEnterPanel,{kind=CopyConsts.COPY_KIND_DARK_GOLD})
end)end end function _linkTypeContst(a)local b=require("game.modules.contest.ContestProxy"):ins()ContestConst=require(
"game.consts.ContestConst")if not g.mainData.contestData:contestIsOpen()then g.alertSuspend:showAlert(lang(
"translate_1839"),nil,1)return end b:checkDataAvialable(function()local a=g.mainData.contestData:getCruStateDto()if a.state
==ContestConst.CONTEST_TIME_STATE_NOTOPEN then g.alertSuspend:showAlert(lang("translate_1839"),nil,1)return end b:csEnter(
function()g.mainData.configData:setConfig("open_contest_time",g.timeManager:getServerTime())g.mainData.contestData:sendNoteToRoyalCity()
if a.state==ContestConst.CONTEST_TIME_STATE_GET32 then g.moduleManager.open(g.panelNameConst.contestGetMainPanel)elseif
a.state==ContestConst.CONTEST_TIME_STATE_END then g.moduleManager.open(g.panelNameConst.contestEndPanel)else g.moduleManager.open(
g.panelNameConst.contestGet32Panel)end end)end)end _B(_M,"_linkTypeActivitySurvey",1814,"_linkTypeActivityCouplets",5045)
function _linkSaveGold(a)if g.mainData.activitySaveGoldData:checkIsOpen()and g.mainData.activitySaveGoldData:isCanRebate()
then g.moduleManager.open(g.panelNameConst.activitySaveGoldPanel)else g.alertSuspend:showAlert(lang("newYear_5"))end end
_B(_M,"_linkTypeActLanternRiddles",6981,"_linkTypeActivity4Year",1099)function _linkTypeActForwardPurchase(a)if not g.mainData.actForwardPurchaseData:actForwardPurchaseIsOpen()
then g.alertSuspend:showAlert(lang("translate_2667"))end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key
=g.menuConst.MAIN_MENU_ACTIVITY_FORWARD_PURCHASE,isShow=false,isAct=true})g.moduleManager.open(g.panelNameConst.actForwardPurchasePanel)
end function _linkTypeGodAnimalExplore(a)if not g.mainData.godAnimalExploreData:godAnimalExploreIsOpen()then local b=g.databaseManager.openSwitchReader:getRowById(
g.openSwitchConst.NODE_160)["require_lv"]g.alertSuspend:showAlert(string.format(lang("translate_2710"),b))return end if
g.moduleManager:checkHasOpenPanel(g.panelNameConst.godAnimalExploreMainPanel)then return end g.moduleManager.open(g.panelNameConst.godAnimalExploreMainPanel)
end _B(_M,"_linkTypeChess",1726)function _linkTypeTrialRoad(a)local b=g.mainData.trialRoadData:trialRoadIsOpen(true)if
not b then return end g.mainData.trialRoadData:csGetInfo(function()local a=g.mainData.trialRoadData:getTrialRoadState()
if a==g.trialRoadConst.TRIALROAD_GOING then g.moduleManager.open(g.sceneNameConst.trialRoadScene,nil,true)elseif a==g.trialRoadConst.TRIALROAD_REST
then g.moduleManager.open(g.panelNameConst.trialRoadEndPanel)end end)end _B(_M,"_linkTypeClassicsWar",2167,
"_linkTypeClassicsWarMatchTeamInfo",2715)function _linkTypeClassicsWarShop(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NOTE_152,true)then g.moduleManager.open(g.panelNameConst.classicsWarShopPanel)end end function
_linkTypeStatue(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154,true)then g.moduleManager.open(g.panelNameConst.statuePanel)
end end function _linkTypeStatueCopy(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154,true)then
local b=require("game.modules.statueCopy.StatueCopyProxy"):ins()b:checkDataAvialable(function(...)g.moduleManager.open(g.sceneNameConst.statueCopyScene,
nil,true)end)end end function _linkTypeBingShu(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155,
true)then g.moduleManager.open(g.panelNameConst.bingShuMainPanel)end end _B(_M,"_linkTypeDevil",1727,"_linkTypeSoaring",
4694,"_linkTypeNationalWar",5885)function _linkTypeJob(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163,
true)then g.moduleManager.open(g.panelNameConst.jobMainPanel)end end function _linkNewHeroRaffle(a)if not g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_165,true)then g.alertSuspend:showAlert(lang("newYear_5"))return end if not g.mainData.actFamousraffleData:actFamousRaffIsOpen()
then g.alertSuspend:showAlert(lang("newYear_5"))return end g.moduleManager.open(g.panelNameConst.rafflePanelNewHero)end
function _linkNewSGQD(a)if g.mainData.activityNewTKCeremonyData:checkIsOpen()then g.moduleManager.open(g.panelNameConst.activityNewTKCeremonyPanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkCollection(a)g.moduleManager.open(g.panelNameConst.collectionMainPanel)
end function _linkUnifyWorld(a)if not g.mainData.unifyWorldData:unifyWorldIsOpen()then g.alertSuspend:showAlert(lang(
"translate_2944"))return end local b=require("game.modules.unifyWorld.UnifyWorldProxy"):ins()b:checkDataAvialable(
function(...)if not g.mainData.unifyWorldData:unifyWorldCanLogin()then g.moduleManager.open(g.panelNameConst.unifyWorldEndPanel)
return end local a=b:getPeriod()if a.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL or a.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT
or a.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then g.moduleManager.open(g.sceneNameConst.unifyWorldMainScene,
"init",true)else g.moduleManager.open(g.panelNameConst.unifyWorldEndPanel)end end)end _B(_M,"_linkFirstRide",5451)
function _linkBagua(a)if not g.mainData.actBaguaData:actBaguaIsOpen()then g.alertSuspend:showAlert(lang("translate_3076"))
return end g.moduleManager.open(g.panelNameConst.actBaguaPanel)end function _linkActiveCelebration(a)if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()
then g.alertSuspend:showAlert(lang("translate_3394"))return end g.moduleManager.open(g.panelNameConst.actActiveCelebrationMainPanel)
end function _linkEquipmentStore(a)if not g.mainData.equipmentStoreData:isFunctionOpenTime()then return end g.moduleManager.open(
g.panelNameConst.equipmentStoreMainPanel)end _B(_M,"_linkBingo",1100,"_linkDoubleGift",1101)function _linkKingContend(a)
if not g.mainData.actKingContendData:isOpen()then g.alertSuspend:showAlert(lang("ui_1718"))return end g.moduleManager.open(
g.panelNameConst.actKingContendPanel)end function _linkKingContendGift(a)if not g.mainData.actKingContendData:isOpen()
then g.alertSuspend:showAlert(lang("ui_1718"))return end sendNotification(g.noteConst.NOTE_KC_GO_GIFT)end function
_linkHeroesTreasure(a)if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang(
"translate_3439"))return end g.moduleManager.open(g.panelNameConst.actHeroesTreasurePanel)end function _linkSixYear(a)if
not g.mainData.actSixYearData:isOpen()then g.alertSuspend:showAlert(lang("translate_3440"))return end g.moduleManager.open(
g.panelNameConst.actSixYearMainPanel)end function _linkWorldChampion(a)EnWorldChampionProxy=require(
"game.modules.worldChampion.EnWorldChampionProxy"):ins()EnWorldChampionProxy:enterPanel()end function _linkBeauty(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_176,true)then g.moduleManager.open(g.panelNameConst.beautyMainPanel)end end function
_linkBeautyToken(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_191,true)then g.moduleManager.open(
g.panelNameConst.beautyTokenMainPanel)end end function _linkFurnace(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_199,
true)then g.moduleManager.open(g.panelNameConst.furnaceMainPanel)end end function _linkSmallGame(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_200,true)then g.moduleManager.open(g.panelNameConst.enterViewMainPanel)end end function
_linkWebAct(a)if g.mainData.webActivityData:checkIsOpen()then g.moduleManager.open(g.panelNameConst.webActivityPanel)end
end _B(_M,"_linkTypeCounsellorBag",1114,"_linkTypeCounsellorArmBag",1113)function _linkSuperMap(a)if not g.mainData.legionCrossServerData:getGuildID()
then return g.alertSuspend:showAlert(lang("translate_3578"))end g.moduleManager.open(g.panelNameConst.superMapEnterPanel)
end function _linkSuperMapBrawl(a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(
lang("translate_3578"))end g.moduleManager.open(g.panelNameConst.superMapBrawlEnterPanel)end function _linkSuperMapCopy(
a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang("translate_3578"))end if
g.mainData.superMapCopyData:isOpen(true)then g.moduleManager.open(g.sceneNameConst.superMapCopyScene,nil,true)end end
function _linkSuperMapScuffle(a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(
lang("translate_3578"))end g.moduleManager.open(g.panelNameConst.superMapScuffleEnterPanel)end function
_linkSuperMapFodderEnter(a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang(
"translate_3578"))end g.moduleManager.open(g.panelNameConst.superMapFodderBattleEnterPanel)end function
_linkSuperMapCopy(a)if not g.mainData.legionCrossServerData:getGuildID()then return g.alertSuspend:showAlert(lang(
"translate_3578"))end g.moduleManager.open(g.sceneNameConst.superMapCopyScene,nil,true)end _B(_M,"_linkTypeSoulJadeBag",
1118)function _linkTypeSoulStoneBag(a)g.moduleManager.open(g.panelNameConst.bagSoulStonePanel)end _B(_M,
"_linkTypeGeneralBook",1147)function _linkTypeHunshiInsideReward(a)if not g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()
then g.alertSuspend:showAlert(lang("ui_1718"))return end local b=g.moduleManager.moduleManagerController local c=b.panelManager
if c:checkHasOpenPanel(g.panelNameConst.activityHunshiRafflePanel)then local d=b:getCurSceneName()local e=c:getAllPanelByCurScene(
d,false)for f=1,2 do if e[f]and e[f]:getName()==g.panelNameConst.activityHunshiRafflePanel then g.moduleManager.open(g.panelNameConst.activityHunshiRaffleAchievePanel)
return end end end g.moduleManager.open(g.panelNameConst.activityHunshiRafflePanel)end _B(_M,"_linkTypeHunshiRaffle",
7004)function _linkTypeActiveTaskShop(a)local b=g.moduleManager.moduleManagerController local c=b.panelManager if g.mainData
and g.mainData.activeTaskShopData and g.mainData.activeTaskShopData:isFunctionOpen()then g.moduleManager.open(g.panelNameConst.activeTaskShopMainPanel)
else g.alertSuspend:showAlert(lang("translate_3754"))end end function _linkTypeActivityRechargeGiftDraw(a)local b=g.moduleManager.moduleManagerController
local c=b.panelManager if g.mainData.activtyRechargeGiftDrawData:isFunctionOpen()then g.network:sendMsg(g.mainData.activtyRechargeGiftDrawData:methodName(),
function(a,b)if a==nil or a=="team id error"then g.alertSuspend:showAlert(lang("translate_3827"))else g.mainData.activtyRechargeGiftDrawData:parseData(
a)g.moduleManager.open(g.panelNameConst.activityRechargeGiftDrawMainPanel)end end,{})else g.alertSuspend:showAlert(lang(
"translate_3755"))end end function _linkTypeActivityHunshixilianAct(a)if g.mainData.activityHunshixilianActData:isFunctionOpen()
then g.network:sendMsg(g.mainData.activityHunshixilianActData:methodName(),function(a,b)g.mainData.activityHunshixilianActData:parseData(
a)if g.mainData.activityHunshixilianActData:checkErrorStr(a)then g.moduleManager.open(g.panelNameConst.activityHunshixilianActMainPanel)
end end,{})else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkTypeCleanBattle(a)if not g.mainData.legionCrossServerData:getGuildID()
then return g.alertSuspend:showAlert(lang("translate_3578"))end if not g.mainData.cleanBattleData:isOpen()then return g.alertSuspend:showAlert(
lang("ui_1718"))end g.moduleManager.open(g.panelNameConst.cleanBattlePanel)end function _linkTypeActivityTimeMachine(a)
if not g.mainData.timeMachineData:isFunctionOpen(true)then return end local b=require(
"game.game_TM.TM.EnTimeMachineProxy")b:ins():openTMMainScene()end function _linkTypeActivityCounsellorxilian(a)if g.mainData.activityCounsellorxilianActData:isFunctionOpen()
then g.network:sendMsg(g.mainData.activityCounsellorxilianActData:methodName(),function(a,b)g.mainData.activityCounsellorxilianActData:parseData(
a)if g.mainData.activityCounsellorxilianActData:checkErrorStr(a)then g.moduleManager.open(g.panelNameConst.activityCounsellorxilianActMainPanel)
end end,{})else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkTypeLegionCSFreight(a)if not g.mainData.legionCrossFreightData:isFunctionOpen()
then return end g.moduleManager.open(g.sceneNameConst.legionCrossFreightScene,{},true)end function
_linkTypeLegionCSFreightBuy(a)if not g.mainData.legionCrossFreightData:isFunctionOpen()then return end g.moduleManager.open(
g.sceneNameConst.legionCrossFreightScene,{["next"]="showBuyPanel"},true)end function _linkTypeActivitySecretPass(a)if g.mainData.activitySecretPassData:isFunctionOpen()
then g.network:sendMsg(g.mainData.activitySecretPassData:methodName(),function(a,b)g.mainData.activitySecretPassData:parseData(
a)if g.mainData.activitySecretPassData:checkErrorStr(a)then g.moduleManager.open(g.panelNameConst.activitySecretPassMainPanel)
end end,{})else g.alertSuspend:showAlert(lang("ui_1718"))sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end end function _linkTypeActivityFantasyTreasure(a)if g.mainData.activityFantasyTreasureData:isFunctionOpen()then g.moduleManager.open(
g.panelNameConst.activityFantasyTreasureMainPanel)else g.alertSuspend:showAlert(lang("ui_1718"))Logger.showTrace(
"梦想宝藏：活动未开启")end end _B(_M,"_linkTypeLegionCrossFreightBuy",1154,"_linkTypePloyMain",1167)function
_linkTypeActivityNineYears(a)g.moduleManager.open(g.panelNameConst.actNineYearsPanel)end function
_linkTypeActivityNineYearsCake(a)g.moduleManager.open(g.panelNameConst.actNineYearsPanel,g.actNineYearsConst.ACTIVITY_NINE_CAKE)
end function _linkTypeActivityNineYearsMemory(a)g.moduleManager.open(g.panelNameConst.actNineYearsPanel,g.actNineYearsConst.ACTIVITY_NINE_MEMORY)
end function _linkTypeActivityAllServerGift(a)if g.mainData.actAllServerGiftData:isFunctionOpen()then g.moduleManager.open(
g.panelNameConst.actAllServerGiftPanel)else g.alertSuspend:showAlert(lang("ui_1718"))end end function
_linkTypeActBattlePassOptional(a)if g.mainData.actBattlePassData:isFunctionOpen()then g.moduleManager.open(g.panelNameConst.actBattlePassPanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkTypeHalidomIdle(a)g.moduleManager.open(g.panelNameConst.halidomIdlePanel)
end function _linkTypeTopAnimalRecuit(a)if g.mainData.activityTopAnimalRaffleData:isFunctionOpen()then g.moduleManager.open(
g.panelNameConst.activityTopAnimalRafflePanel)else g.alertSuspend:showAlert(lang("ui_1718"))end end function
_linkTypeTopAnimalRecuitGift(a)if g.mainData.activityTopAnimalRaffleData:isFunctionOpen()then g.moduleManager.open(g.panelNameConst.activityTopAnimalRaffleAchievePanel,{})
else g.alertSuspend:showAlert(lang("ui_1718"))end end function _linkTypeTopAnimalBag(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_268,true)then g.moduleManager.open(g.panelNameConst.bagTopAnimalPanel)end end _B(_M,
"_linkTypeGreatSeal",3828)function _linkTypeActivityTopAnimalRecharge(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_271,
true)then if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TOPANIMAL_RECHARGE)then g.moduleManager.open(g.panelNameConst.actTopAnimalRechargePanel)
else g.alertSuspend:showAlert(lang("ui_1718"))end end end function _initData(a)a._linkMap={}a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_5]=a._linkType5 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_6]=a._linkType6 a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_COPY]=a._linkTypeCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COPY_CHAPTER]=a._linkTypeCopyChapter
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COPY_ID]=a._linkTypeCopyId a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COPY_FIRST_NOT_FULL_STAR]
=a._linkTypeCopyFirstNotFullStar a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ELITE_CHAPTER_SELECT]=a._linkTypeEliteCopyChapterSelect
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ELITE_COPY]=a._linkTypeEliteCopyId a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ARENA]
=a._linkTypeArena a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLD_BOSS]=a._linkTypeWorldBoss a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_MONSTER]=a._linkTypeMonster a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOWER]=a._linkTypeTower
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TRADE]=a._linkTypeTrade a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO]=a._linkTypeHero
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_STRONGTH]=a._linkTypeHeroStrongth a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_PROGRESS]
=a._linkTypeHeroProgress a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_DEVELOP]=a._linkTypeHeroDevelop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HERO_SWORN]=a._linkTypeHeroSworn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DAYTASK]=a._linkTypeDaytask
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACHIEVEMENT]=a._linkTypeAchievement a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CELEBRITY]
=a._linkTypeCelebrity a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HANDBOOK]=a._linkTypeHandbook a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HANDBOOK_ID]=a._linkTypeHandbookId a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BAG]=a._linkTypeBag
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ITEM_BAG]=a._linkTypeItemBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BAG_END]
=a._linkTypeBagEnd a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEVY]=a._linkTypeLevy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_AFFAIRE]
=a._linkTypeAffaire a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PLUNDER]=a._linkTypePlunder a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_DRINK]=a._linkTypeDrink a._linkMap[LinkTargetTypeConst.TARGET_TYPE_POSITION]=a._linkTypePosition
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REFINERY]=a._linkTypeRefinery a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REBORN]
=a._linkTypeReborn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SMITHY_FORGE]=a._linkTypeSmithyForge a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BUILDING_LIST]=a._linkTypeBuildingList a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOWN]=
a._linkTypeTown a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAINBASE_LEVY]=a._linkTypeMainbaseLevy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_MAINBASE_AFFAIR]=a._linkTypeMainbaseAffair a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORKSHOP_MAKE]
=a._linkTypeWorkshopMake a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGION_JOIN]=a._linkTypeLegionJoin a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGION_2]=a._linkTypeLegion2 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGION_4]=a._linkTypeLegion4
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIND_NPC]=a._linkTypeFindNpc a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SHOP]
=a._linkTypeShop a._linkMap[LinkTargetTypeConst.TARGET_TYPE_EQUIP_STRONG]=a._linkTypeEquipStrong a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_EQUIP_ADVANCE]=a._linkTypeEquipAdvance a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RAFFLE]
=a._linkTypeRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CAMPAIGN]=a._linkTypeCampaign a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_FORMATION]=a._linkTypeFormation a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SHOP_SELECT]=
a._linkTypeShopSelect a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RECHARGE]=a._linkTypeRecharge a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_FRIEND]=a._linkTypeFriend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_EQUIP_BAG]=a._linkTypeEquipBag
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HERO_BAG]=a._linkTypeHeroBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY]
=a._linkTypeActivity a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REWARD]=a._linkTypeReward a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ASTROLABE]
=a._linkTypeAstrolabe a._linkMap[LinkTargetTypeConst.TARGET_TYPE_7DAY_ACTIVITY]=a._linkType7dayActivity a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ROB_TREASURE]=a._linkTypeRobTreasure a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_BOX]
=a._linkTypeActivityBox a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_GROWTH]=a._linkTypeActivithGrowth a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_DAILY_COPY]=a._linkTypeDailyCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAIN_SCENE]=
a._linkTypeMainScene a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RANKLIST]=a._linkTypeRankList a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_RANKLIST_BY_ID]=a._linkTypeRankListById a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MINE]
=a._linkTypeMine a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAIL]=a._linkTypeMail a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CHAT]
=a._linkTypeChat a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGION_SCENE]=a._linkTypeLegionScene a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ONLINE_REWARD]=a._linkTypeOnlineReward a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DISCOVER]
=a._linkTypeDiscover a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ONLINEREWARD1]=a._linkTypeOnlineReward1 a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ONLINEREWARD2]=a._linkTypeOnlineReward2 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ONLINEREWARD3]
=a._linkTypeOnlineReward3 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FC_ACTIVITY]=a._linkTypeFcActivity a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_TREASURE_COMPOSE]=a._linkTypeTreasureCompose a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TREASURE_BAG]
=a._linkTypeTreasureBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_AWAKE_TREASURE_BAG]=a._linkTypeAwakeTreasureBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_OPEN_BOX]=a._linkTypeOpenBox a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FORMATION_RECOMMEND]
=a._linkTypeFormationReccomend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LIMIT_LV_GIFT]=a._linkTypeLimitLvGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_COPY_SELECT]=a._linkTypeCopySelectPanel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GM]=a._linkTypeGM
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIEND_BOSS]=a._linkTypeFiendBoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_REBEL]
=a._linkTypeRebel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_JIANGXIN]=a._linkTypeJiangxin a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BUYCOIN]=a._linkTypeBuyCoin a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FCSTRENGTHEN]=a._linkTypeFcStrengthen
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_OPENFUNC]=a._linkTypeOpenFunc a._linkMap[LinkTargetTypeConst.TARGET_TYPE_7DAY_ACTIVITY_2]
=a._linkType7dayActivity2 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIRST_GIFT]=a._linkTypeFirstGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SWAP]=a._linkTypeSwap a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RAFFLE_VIP]=a._linkTypeRaffleVip
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DEL_FEEDBACK]=a._linkTypeDelFeedback a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACT_STAR]
=a._linkTypeActStar a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MAMMON]=a._linkTypeMammon a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BOSS]
=a._linkTypeBoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SPIRIT_BAG]=a._linkTypeSpiritBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_PREY_SPIRIT]=a._linkTypePreySpirit a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_ACTIVITY_PANEL]
=a._linkTypeFestivalActivityPanel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_ACTIVITY_PANEL_2]=a._linkTypeFestivalActivity2Panel
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_ACTIVITY_PANEL_3]=a._linkTypeFestivalActivity3Panel a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_GUILD_COPY_SELECT]=a._linkTypeGuildCopySelect a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GUILD_BATTLE_MAP_SCENE]
=a._linkTypeGuildBattleMapScene a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ARENACS]=a._linkTypeArenaCS a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_PET_BAG]=a._linkTypePetBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PASS_CITY]=a._linkTypePassCity
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_INNER_BROWSER]=a._linkTypeInnerBrowser a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SWAP_COUNTRY]
=a._linkTypeSwapCountry a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NEW_YEAR_ACT]=a._linkTypeNewYearAct a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_WORLD_TEAM]=a._linkTypeWorldTeam a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLD_TEAM_INVITE]
=a._linkTypeWorldTeamInvite a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIND_BACK]=a._linkTypeFindBack a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SIGNIN_FESTIVAL]=a._linkTypeSigninFestival a._linkMap[LinkTargetTypeConst.TARGET_TYPE_RAFFLE_VIP_RED]
=a._linkTypeRaffleVipRed a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PET_BOOK]=a._linkTypePetBook a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACT_RETURN]=a._linkTypeActReturn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_RED_BAG]
=a._linkTypeFestivalRedBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GIVE_GOLD]=a._linkTypeGiveGold a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_YUANXIAO]=a._linkTypeActivityYuanxiao a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_VALENTINE]
=a._linkTypeActivityValentine a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_ARMRECUITFESTIVAL]=a._linkTypeActivityArmRecuit
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CROSS_BATTLE]=a._linkTypeCrossBattle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLD_SOLO]
=a._linkTypeWorldSolo a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MINE_CS]=a._linkTypeMineCs a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BIND_PHONE]=a._linkTypeBindPhone a._linkMap[LinkTargetTypeConst.TARGET_TYPE_USER_CENTER]
=a._linkTypeUserCenter a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_BACK]=a._linkTypeActivityBack a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_GOD_ARM]=a._linkTypeGodArm a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_BAG]=a._linkTypeGodArmBag
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_COPY]=a._linkTypeGodArmCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_45]
=a._linkTypeActivity45 a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_RAFFLE]=a._linkTypeGodArmRaffle a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_RAFFLE_REVIEW]=a._linkTypeRaffleReview a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ARM_BOOK]
=a._linkTypeGodArmBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SWAP_RED]=a._linkTypeSwapRed a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_MAIN_HAND_BOOK]=a._linkTypeMainHandBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FASHION_BOOK]
=a._linkTypeFashionBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_AWAKE_COPY]=a._linkTypeAwakeCopy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_AWAKE_COPY_MYINVITE]=a._linkTypeAwakeCopyMyinvite a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOP_KING]
=a._linkTypeTopKing a._linkMap[LinkTargetTypeConst.TARGET_TYPE_JOSS]=a._linkTypeJoss a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOPKING_MATCH]
=a._linkTopkingMatch a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GOD_ANIMAL_BAG]=a._linkTypeGodAnimalBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_GOD_ANIMAL_TOWER]=a._linkTypeGodAnimalTower a._linkMap[LinkTargetTypeConst.TARGET_TYPE_KING_ROAD_SELECT]
=a._linkKingRoadSelect a._linkMap[LinkTargetTypeConst.TARGET_TYPE_CHICKEN]=a._linkKingChicken a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_STAR_SOUL]=a._linkStarSoul a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ROB_GRAIN]=a._linkRobGrain
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACT_POWER_WHEEL]=a._linkActPowerWheel a._linkMap[LinkTargetTypeConst.TARGET_TYPE_PLAYER_TITLE]
=a._linkPlayerTitle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND_SHOP]=a._linkHeroLegendShop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND_RAFFLE]=a._linkHeroLegendRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND]
=a._linkHeroLegend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROLEGEND_COPY]=a._linkHeroLegendCopy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_HAPPYLOTTERY]=a._linkTypeActivityHappyLottery a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSSBATTLE]
=a._linkLegionCrossBattle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BROCHURE_COPY]=a._linkBrochureCopy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BROCHURE_BAG]=a._linkBrochureBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_MILLIONQUIZ]
=a._linkMillionQuiz a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BROCHURE_UPGRADE]=a._linkBrochureUpgrade a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_MERGE]=a._linkTypeActivityMerge a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_LOGIN_REWARD_RETURN]
=a._linkTypeActivityLoginRewardReturn a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HUNTDEER]=a._linkTypeHuntDeer a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_HALIDOM_SYS]=a._linkTypeHalidomSys a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GEM_BAG]=a._linkTypeGemBag
a._linkMap[LinkTargetTypeConst.TARGET_SOUL_GENERAL]=a._linkTypeSoulGeneral a._linkMap[LinkTargetTypeConst.TARGET_TYPE_7DAY_ACTIVITY_3]
=a._linkType7dayActivity3 a._linkMap[LinkTargetTypeConst.TARGET_HERO_DRESS_BOOK]=a._linkTypeHeroDressBook a._linkMap[
LinkTargetTypeConst.TARGET_HERO_GOLD_TASK]=a._linkTypeHeroGoldTask a._linkMap[LinkTargetTypeConst.TARGET_BABEL_TOWER]=a._linkTypeBabelTower
a._linkMap[LinkTargetTypeConst.TARGET_3K_CELEBRATION]=a._linkTypeAct3kCelebration a._linkMap[LinkTargetTypeConst.TARGET_DISCOVER_ELITE]
=a._linkTypeDiscoverElite a._linkMap[LinkTargetTypeConst.TARGET_TEAM_BATTLE_CS]=a._linkTypeTeamBattleCS a._linkMap[
LinkTargetTypeConst.TARGET_TEAM_BATTLE_CS_INVITE]=a._linkTypeTeamBattleCSInvite a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FESTIVAL_CEREMONY]
=a._linkTypeFestivalCeremony a._linkMap[LinkTargetTypeConst.TARGET_PILL_COPY]=a._linkTypePillCopy a._linkMap[
LinkTargetTypeConst.TARGET_ACT_MONSTER_NIAN]=a._linkTypeActMonsterNian a._linkMap[LinkTargetTypeConst.TARGET_TWINS_BATTLE]
=a._linkTwinsBattle a._linkMap[LinkTargetTypeConst.TARGET_BINGFU]=a._linkTypeBingFu a._linkMap[LinkTargetTypeConst.TARGET_TWINS_BATTLE_INVITE]
=a._linkTwinsBattleInvite a._linkMap[LinkTargetTypeConst.TARGET_TK_CEREMONY]=a._linkTKCeremony a._linkMap[
LinkTargetTypeConst.TARGET_JOINTSKILL_COPY]=a._linkTypeJointSkillCopy a._linkMap[LinkTargetTypeConst.TARGET_JOINT_SKILL]
=a._linkTypeJointSkill a._linkMap[LinkTargetTypeConst.TARGET_FIREWORK]=a._linkFirework a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GAME_ASSISTANT]
=a._linkGameAssistant a._linkMap[LinkTargetTypeConst.TARGET_ROYAL_CITY]=a._linkTypRoyalCity a._linkMap[
LinkTargetTypeConst.TARGET_CAKE]=a._linkCake a._linkMap[LinkTargetTypeConst.TARGET_CHICKEN_CITY]=a._linkTypChickenCity a._linkMap[
LinkTargetTypeConst.TARGET_DARK_GOLD_COPY]=a._linkTypeDarkGoldCopy a._linkMap[LinkTargetTypeConst.TARGET_CONTEST]=a._linkTypeContst
a._linkMap[LinkTargetTypeConst.ACTIVITY_COUPLETS]=a._linkTypeActivityCouplets a._linkMap[LinkTargetTypeConst.ACTIVITY_SURVEY]
=a._linkTypeActivitySurvey a._linkMap[LinkTargetTypeConst.ACTIVITY_SAVE_GOLD]=a._linkSaveGold a._linkMap[
LinkTargetTypeConst.TARGET_LANTERNRIDDLES]=a._linkTypeActLanternRiddles a._linkMap[LinkTargetTypeConst.TARGET_CHESS]=a._linkTypeChess
a._linkMap[LinkTargetTypeConst.TARGET_TRIALROAD]=a._linkTypeTrialRoad a._linkMap[LinkTargetTypeConst.TARGET_CLASSICS_WAR]
=a._linkTypeClassicsWar a._linkMap[LinkTargetTypeConst.TARGET_CLASSICSWAR_TEAMMATCHINFO]=a._linkTypeClassicsWarMatchTeamInfo
a._linkMap[LinkTargetTypeConst.TARGET_DOTA_PURGATORY]=a._linkDotaPurgatory a._linkMap[LinkTargetTypeConst.TARGET_CLASSIICS_SHOP]
=a._linkTypeClassicsWarShop a._linkMap[LinkTargetTypeConst.TARGET_STATUE]=a._linkTypeStatue a._linkMap[
LinkTargetTypeConst.TARGET_ACTIVITY_4YEAR]=a._linkTypeActivity4Year a._linkMap[LinkTargetTypeConst.TARGET_STATUE_COPY]=a._linkTypeStatueCopy
a._linkMap[LinkTargetTypeConst.TARGET_BINGSHU]=a._linkTypeBingShu a._linkMap[LinkTargetTypeConst.TARGET_ACT_FORWARD_PURCHASE]
=a._linkTypeActForwardPurchase a._linkMap[LinkTargetTypeConst.TARGET_DEVILCOYP]=a._linkTypeDevil a._linkMap[
LinkTargetTypeConst.TARGET_SOARINGCOYP]=a._linkTypeSoaring a._linkMap[LinkTargetTypeConst.TARGET_GOD_ANIMAL_EXPLORE]=a._linkTypeGodAnimalExplore
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NATIONAL_WAR]=a._linkTypeNationalWar a._linkMap[LinkTargetTypeConst.TARGET_TYPE_JOB]
=a._linkTypeJob a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NEW_HERO]=a._linkNewHeroRaffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NEW_SGQD]
=a._linkNewSGQD a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COLLECTION]=a._linkCollection a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WORLDCHAMPION]
=a._linkWorldChampion a._linkMap[LinkTargetTypeConst.TARGET_TYPE_UNIFYWORLD]=a._linkUnifyWorld a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_BEAUTY]=a._linkBeauty a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BEAUTY_TOKEN]=a._linkBeautyToken
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BINGO]=a._linkBingo a._linkMap[LinkTargetTypeConst.TARGET_TYPE_EQUIPMENT_STORE]
=a._linkEquipmentStore a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BAGUA]=a._linkBagua a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FIRST_RIDE]
=a._linkFirstRide a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DOUBLE_GIFT]=a._linkDoubleGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVE_CELEBRATION]=a._linkActiveCelebration a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HEROESTREASURE]
=a._linkHeroesTreasure a._linkMap[LinkTargetTypeConst.TARGET_TYPE_YANWU_BAG]=a._linkTypeYanWuBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVE_SIXYEAR]=a._linkSixYear a._linkMap[LinkTargetTypeConst.TARGET_TYPE_FURNACE]=a._linkFurnace
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_XIUXIAN]=a._linkSmallGame a._linkMap[LinkTargetTypeConst.TARGET_TYPE_WEBACT]=
a._linkWebAct a._linkMap[LinkTargetTypeConst.TARGET_TYPE_COUNSELLOR_BAG]=a._linkTypeCounsellorBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_COUNSELLOR_ARM_BAG]=a._linkTypeCounsellorArmBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_KINGCONTEND]
=a._linkKingContend a._linkMap[LinkTargetTypeConst.TARGET_TYPE_KINGCONTEND_GIFT]=a._linkKingContendGift a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SUPERMAP]=a._linkSuperMap a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_FODDER_NETER]
=a._linkSuperMapFodderEnter a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_BRAWL]=a._linkSuperMapBrawl a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_SCUFFLE]=a._linkSuperMapScuffle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SUPERMAP_COPY]
=a._linkSuperMapCopy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SOUL_STONE_BAG]=a._linkTypeSoulStoneBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGION_CROSS_SERVER]=a._linkTypeLegionCrossServer a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HUNSHI_INSIDE_REWARD]
=a._linkTypeHunshiInsideReward a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HUNSHI_RAFFLE]=a._linkTypeHunshiRaffle a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_DAILY_GIFTBAG]=a._linkTypeDailyGiftBag a._linkMap[LinkTargetTypeConst.TARGET_TYPE_DAILY_FUNDRAW]
=a._linkTypeDailyFundraw a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVE_TASK_SHOP]=a._linkTypeActiveTaskShop a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_RECHARGE_GIFT_DRAW]=a._linkTypeActivityRechargeGiftDraw a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_HUNSHIXILIAN_ACT]=a._linkTypeActivityHunshixilianAct a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_CLEANBATTLE]=a._linkTypeCleanBattle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_GENERAL_BOOK]
=a._linkTypeGeneralBook a._linkMap[LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSS_FREIGHT]=a._linkTypeLegionCSFreight a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGIONCROSS_FREIGHT_BUY]=a._linkTypeLegionCSFreightBuy a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_SECRET_PASS]
=a._linkTypeActivitySecretPass a._linkMap[LinkTargetTypeConst.TARGET_TYPE_SOUL_JADE_BAG]=a._linkTypeSoulJadeBag a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_EIGHTYEARS]=a._linkTypeActivityEightYears a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_FANTASY_TREASURE]
=a._linkTypeActivityFantasyTreasure a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_HOLIDAYCARD]=a._linkTypeActivityHolidayCard
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_TIMEMACHINE]=a._linkTypeActivityTimeMachine a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_COUNSELLORXILIAN]=a._linkTypeActivityCounsellorxilian a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_LEGION_CROSS_FREIGHT_BUY]=a._linkTypeLegionCrossFreightBuy a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_PLOY_MAIN]=a._linkTypePloyMain a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NINE_YEARS]=a._linkTypeActivityNineYears
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_NINE_YEARS_CAKE]=a._linkTypeActivityNineYearsCake a._linkMap[
LinkTargetTypeConst.TARGET_TYPE_NINE_YEARS_MEMORYBOOK]=a._linkTypeActivityNineYearsMemory a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ALL_SERVER_GIFT]
=a._linkTypeActivityAllServerGift a._linkMap[LinkTargetTypeConst.TARGET_TYPE_BATTLEPASS_OPTIONAL]=a._linkTypeActBattlePassOptional
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_HALIDOM_IDLE]=a._linkTypeHalidomIdle a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOPANIMAL_RECUIT]
=a._linkTypeTopAnimalRecuit a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOPANIMAL_RECUIT_GIFT]=a._linkTypeTopAnimalRecuitGift
a._linkMap[LinkTargetTypeConst.TARGET_TYPE_TOP_ANIMAL_BAG]=a._linkTypeTopAnimalBag a._linkMap[LinkTargetTypeConst.TARGET_GREAT_SEAL]
=a._linkTypeGreatSeal a._linkMap[LinkTargetTypeConst.TARGET_TYPE_ACTIVITY_TOP_ANIMAL_RECHARGE]=a._linkTypeActivityTopAnimalRecharge
end _B(_M,"_linkTypeActivityHolidayCard",1103,"_linkTypeActivityEightYears",1102,"link",5187,"linkById",5441,
"getLinkType",1259,"getFindNpcType",38)end)_R("game/manager/LittleAssistantManager",function(...)module(...,seeall
"lib.Class",_PS)LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"CopyProxy=_RM("copy.CopyProxy"):ins()
DailyCopyProxy=_RM("copy.dailyCopy.DailyCopyProxy"):ins()LittleAssistantDevilCopyProxy=_RM
"littleAssistant.devilCopy.LittleAssistantDevilCopyProxy"LittleAssistantGodArmProxy=_RM(
"littleAssistant.littleAssistantGodArm.LittleAssistantGodArmProxy"):ins()LittleAssistantDotaProxy=_RM(
"littleAssistant.littleAssistantDota.LittleAssistantDotaProxy"):ins()LittleAssistantFubenProxy=_RM(
"littleAssistant.littleAssistantFuben.LittleAssistantFubenProxy"):ins()LittleAssistantArenaProxy=_RM(
"littleAssistant.littleAssistantArena.LittleAssistantArenaProxy"):ins()LittleAssistantPassCityProxy=_RM(
"littleAssistant.littleAssistantPassCity.LittleAssistantPassCityProxy"):ins()_funcMap=nil _ins=nil _B(_M,"ins",951)
function ctor(a)super.ctor(a)a:_initData()a:initassistantProxy()end function initassistantProxy(a)a.assistantProxy={}a.assistantProxy[
LittleAssistantConst.PAGE_TYPE_1]=LittleAssistantDevilCopyProxy a.assistantProxy[LittleAssistantConst.PAGE_TYPE_2]=
LittleAssistantFubenProxy a.assistantProxy[LittleAssistantConst.PAGE_TYPE_3]=LittleAssistantDevilCopyProxy a.assistantProxy[
LittleAssistantConst.PAGE_TYPE_11]=LittleAssistantDevilCopyProxy a.assistantProxy[LittleAssistantConst.PAGE_TYPE_5]=
LittleAssistantDotaProxy a.assistantProxy[LittleAssistantConst.PAGE_TYPE_8]=LittleAssistantGodArmProxy a.assistantProxy[
LittleAssistantConst.PAGE_TYPE_12]=LittleAssistantArenaProxy a.assistantProxy[LittleAssistantConst.PAGE_TYPE_7]=
LittleAssistantPassCityProxy end function checkRunById(a,b,c)LuaAssert(a.assistantProxy[b],"*****没有找到小助手id：*********"..b)
return a.assistantProxy[b]:ins():checkRun(c)end function runById(a,b,c)LuaAssert(a.assistantProxy[b],
"*****没有找到小助手id：*********"..b)if a.assistantProxy[b]:ins().checkRun and not a.assistantProxy[b]:ins():checkRun()then
return end g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)return a.assistantProxy[b]:ins():run(c)end
function runAll(a,b,c)a.assIndex=0 local function d()local e=a:getNextFunction(b)if e then return e:run(d)elseif c then
return c()end end d()end function checkAllRun(a,b,c)local d=false local e=0 for f,h in ipairs(b)do local i=a.assistantProxy[
h]local j,k=i:ins():checkAllRun(c)if j==false then return false elseif k.flag then d=true end e=e+k.gold end if not d
then if not c then g.alertSuspend:showAlert(lang"translate_3367")end return false elseif e>g.mainData.userdata:getAllGold()
then if not c then g.alertSuspend:showAlert(lang"world_team_23")end return false end return true end function
getNextFunction(a,b)a.assIndex=a.assIndex+1 if b[a.assIndex]then return a.assistantProxy[b[a.assIndex]]:ins()end end
function _seqDailyCopyAssistant(a,b)local c=require"game.modules.copy.dailyCopy.DailyCopyProxy":ins()local d=c:getAllDailyCopyDto()
local e={}for f,h in ipairs(d)do if c:checkHasOnWeekDay(h.openDays)then local i=c:getLastNumById(h.id)local j=c:_getMaxPassedCopyId(
h)if i>0 and j then table.insert(e,{id=h.id,copyId=j,remain=i})end end end local k={}local l=1 local function m()if l>#e
then if next(k)then sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3061",drop=k,backPlayer=g.mainData.activityBackData:isBackOpen()
and 1})else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3061",drop={{1,0,0}},times=0})end if b then
b()end return end local a=e[l]if a.remain<=0 then l=l+1 m()return end a.remain=a.remain-1 g.network:sendMsg(g.netConst.CS_DAILY_COPY_SWEEP,
function(b)if b=="ok"or type(b)=="table"or b==true or b==1 then g.mainData.dailyCopyData:sweepReduceFightNum(a.id,1,true)
local d=g.databaseManager.dailyCopyReader.dailyCopyPointReader:getRowById(a.copyId)local e=#d.reward_condition local f=d[
"reward"..e]f=c:_dealPetBookCopperRate(f)f=c:getRewardAddPercent(f)g.rewardManager:addRewardsByFixTb(f,false)for h=1,#f
do local i=f[h]table.insert(k,{i[1],i[2],i[3]})end m()else l=l+1 m()end end,{a.id,a.copyId},true)end m()end function
dailyCopy(a,b,c)if b and b.open==true then local d=g.databaseManager.currentConfigReader:getRawConfig()local e=(d and d.dailycopy_oneKeySweep_lv)
or{55,5}if g.mainData.userdata.level<(e[1]or 55)and g.mainData.userdata.vip<(e[2]or 5)then g.littleAssistantManager:_seqDailyCopyAssistant(
c)return end g.network:sendMsg("copy_daily.sweepByAssistant",function(a)if type(a)~="table"then g.littleAssistantManager:_seqDailyCopyAssistant(
c)return end local b=require"game.modules.copy.dailyCopy.DailyCopyProxy":ins()local d={}for e,f in ipairs(a)do local h,i
=f[1],f[2]local j=b:getLastNumById(h)g.mainData.dailyCopyData:sweepReduceFightNum(h,j,true)local k=g.databaseManager.dailyCopyReader.dailyCopyPointReader:getRowById(
i)local l=#k.reward_condition local m=l local n=k["reward"..m]n=b:_dealPetBookCopperRate(n)n=b:getRewardAddPercent(n)for
o=1,j do g.rewardManager:addRewardsByFixTb(n,false)end for p=1,#n do local q=n[p]table.insert(d,{q[1],q[2],q[3]*j})end
end if next(d)then sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3061",drop=d,backPlayer=g.mainData.activityBackData:isBackOpen()
and 1})else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3061",drop={{1,0,0}},times=0})end if c then
c()end end,nil,true)else if c then c()end end end function normalCopy(a,b,c)if b.times>0 then g.network:sendMsg(
"copy.sweepByAssistant",function(a)if a.sweep_num and a.sweep_num>0 then local b=g.util:parseDropsToTable_ZhenZ(a[1])g.rewardManager:addRewardsByFixTb(
b,false)local d=a.sweep_strongh local e=0 local f=0 for h,i in pairs(d)do h=tonumber(h)local j=g.databaseManager.copyReader:getCopyInfoById(
h)e=e+j.executionSpendSuccess*i CopyProxy:reduceCopyLessTimes(h,i)local k=j.exp_1_hero*tonumber(g.mainData.userdata.level)
g.mainData.heroFormationData:addExp2MajorHero(k*i)f=f+k*i end table.insert(b,{999,0,f})sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{
title=lang"ui_3802",drop=b,times=a.sweep_num})g.mainData.userdata:delExecution(e-25*a.use_item)else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{
title=lang"ui_3802",drop={{1,0,0}},times=0})end if c then c()end end,{1,b.times},true)else c()end end function
statueCopy(a,b,c)if b.times>0 then g.network:sendMsg("statueCopy.sweepByAssistant",function(a)if a.sweep_num and a.sweep_num
>0 then local b=g.util:parseDropsToTable_ZhenZ(a.drop)g.rewardManager:addRewardsByFixTb(b,false)local d=a.sweep_strongh
local e=0 local f=0 for h,i in pairs(d)do local j=g.databaseManager.copyReader:getCopyInfoById(h)e=e+j.executionSpendSuccess
*i local k=j.exp_1_hero*tonumber(g.mainData.userdata.level)g.mainData.heroFormationData:addExp2MajorHero(k*i)f=f+k*i end
table.insert(b,{999,0,f})sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3805",drop=b,times=a.sweep_num})
g.mainData.userdata:delExecution(e-25*a.use_item)local l=require"game.modules.statueCopy.StatueCopyProxy":ins():getCostByTimes(
a.buy_num)g.mainData.statueCopyData.buy_num=g.mainData.statueCopyData.buy_num+a.buy_num g.mainData.statueCopyData.left_num
=g.mainData.statueCopyData.left_num+a.buy_num g.mainData.userdata:delGoldRecharge(l)g.mainData.statueCopyData:addAttackTimes(
a.sweep_num)else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3805",drop={{1,0,0}},times=0})end if c
then c()end end,{b.times},true)else c()end end function darkGoldCopy(a,b,c)if b.times>0 then g.network:sendMsg(
"darkGoldCopy.sweepByAssistant",function(a)if a.sweep_num and a.sweep_num>0 then local b=g.util:parseDropsToTable_ZhenZ(
a.drop)g.rewardManager:addRewardsByFixTb(b,false)local d=a.sweep_strongh local e=0 local f=0 for h,i in pairs(d)do local
j=g.databaseManager.copyReader:getCopyInfoById(h)e=e+j.executionSpendSuccess*i local k=j.exp_1_hero*tonumber(g.mainData.userdata.level)
g.mainData.heroFormationData:addExp2MajorHero(k*i)f=f+k*i end table.insert(b,{999,0,f})sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{
title=lang"ui_3806",drop=b,times=a.sweep_num})g.mainData.userdata:delExecution(e-25*a.use_item)local l=require
"game.modules.darkGoldCopy.DarkGoldCopyProxy":ins():getCostByTimes(a.buy_num)g.mainData.darkGoldCopyData.buy_num=g.mainData.darkGoldCopyData.buy_num
+a.buy_num g.mainData.darkGoldCopyData.left_num=g.mainData.darkGoldCopyData.left_num+a.buy_num g.mainData.userdata:delGoldRecharge(
l)g.mainData.darkGoldCopyData:addAttackTimes(a.sweep_num)else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=
lang"ui_3806",drop={{1,0,0}},times=0})end if c then c()end end,{b.times},true)else c()end end function jointSkillCopy(a,
b,c)if b.times>0 then g.network:sendMsg("jointSkillCopy.sweepByAssistant",function(a)if a.sweep_num and a.sweep_num>0
then local b=g.util:parseDropsToTable_ZhenZ(a.drop)g.rewardManager:addRewardsByFixTb(b,false)local d=a.sweep_strongh
local e=0 local f=0 for h,i in pairs(d)do local j=g.databaseManager.copyReader:getCopyInfoById(h)e=e+j.executionSpendSuccess
*i local k=j.exp_1_hero*tonumber(g.mainData.userdata.level)g.mainData.heroFormationData:addExp2MajorHero(k*i)f=f+k*i end
table.insert(b,{999,0,f})sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3807",drop=b,times=a.sweep_num})
g.mainData.userdata:delExecution(e-25*a.use_item)local l=require"game.modules.jointSkillCopy.JointSkillCopyProxy":ins():getCostByTimes(
a.buy_num)g.mainData.jointSkillCopyData.buy_num=g.mainData.jointSkillCopyData.buy_num+a.buy_num g.mainData.jointSkillCopyData.left_num
=g.mainData.jointSkillCopyData.left_num+a.buy_num g.mainData.userdata:delGoldRecharge(l)g.mainData.jointSkillCopyData:addAttackTimes(
a.sweep_num)else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3807",drop={{1,0,0}},times=0})end if c
then c()end end,{b.times},true)else c()end end function pillCopy(a,b,c)if b.times>0 then g.network:sendMsg(
"pillCopy.sweepByAssistant",function(a)if a.sweep_num and a.sweep_num>0 then local b=g.util:parseDropsToTable_ZhenZ(a.drop)
g.rewardManager:addRewardsByFixTb(b,false)local d=a.sweep_strongh local e=0 local f=0 for h,i in pairs(d)do local j=g.databaseManager.copyReader:getCopyInfoById(
h)e=e+j.executionSpendSuccess*i local k=j.exp_1_hero*tonumber(g.mainData.userdata.level)g.mainData.heroFormationData:addExp2MajorHero(
k*i)f=f+k*i end table.insert(b,{999,0,f})sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3808",drop=b,
times=a.sweep_num})g.mainData.userdata:delExecution(e-25*a.use_item)local l=require"game.modules.pillCopy.PillCopyProxy":ins():getCostByTimes(
a.buy_num)g.mainData.pillCopyData.buy_num=g.mainData.pillCopyData.buy_num+a.buy_num g.mainData.pillCopyData.left_num=g.mainData.pillCopyData.left_num
+a.buy_num g.mainData.userdata:delGoldRecharge(l)g.mainData.pillCopyData:addAttackTimes(a.sweep_num)else
sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3808",drop={{1,0,0}},times=0})end if c then c()end end,{
b.times},true)else c()end end function eliteCopy(a,b,c)if b.times>0 then g.network:sendMsg("copy.sweepByAssistant",
function(a)if a.sweep_num and a.sweep_num>0 then local b=g.util:parseDropsToTable_ZhenZ(a[1])g.rewardManager:addRewardsByFixTb(
b,false)local d=a.sweep_strongh local e=0 local f=0 for h,i in pairs(d)do h=tonumber(h)local j=g.databaseManager.copyReader:getCopyInfoById(
h)e=e+j.executionSpendSuccess*i CopyProxy:reduceCopyLessTimes(h,i)local k=j.exp_1_hero*tonumber(g.mainData.userdata.level)
g.mainData.heroFormationData:addExp2MajorHero(k*i)f=f+k*i end table.insert(b,{999,0,f})sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{
title=lang"ui_3804",drop=b,times=a.sweep_num})g.mainData.userdata:delExecution(e-25*a.use_item)else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{
title=lang"ui_3804",drop={{1,0,0}},times=0})end if c then c()end end,{2,b.times},true)else c()end end function
_resolveCurrentDiscoverCityId(a)local b=require"game.modules.discover.DiscoverProxy":ins()local c=require
"game.modules.discover.attack.DiscoverAttackProxy":ins()local d=c._discover_id or b:getDiscoverId()if d and b:checkCanAttackById(
d)then return d end local e=g.mainData.gameAssistantData and g.mainData.gameAssistantData:getConfigById(7)if e and e.cityId
and b:checkCanAttackById(e.cityId)then return e.cityId end local f=b:getCanDiscoverId()or{}local h for i,j in ipairs(f)
do if b:checkCanAttackById(j)then h=j end end if h then return h end local k=g.mainData.discoverData:getFarestChapterInfo()
return k and k.id end function _seqDiscoverAssistant(a,b,c,d)local e=require"game.modules.discover.DiscoverProxy":ins()
local f=require"game.modules.discover.attack.DiscoverAttackProxy":ins()local h=c or a:_resolveCurrentDiscoverCityId()if
not h or h<=0 or not e:checkCanAttackById(h)then sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3810",
drop={{1,0,0}},times=0})if b then b()end return end f:setDiscoverId(h)e:setDiscoverId(h)local i=f:getStepEnergy()local j
=g.databaseManager.discoverConfigReader:getMinEnergy()local k=g.databaseManager.discoverConfigReader:getDiscoverConfig()
local l=(k and k.use_item_id)or 22202 local m={}local n=f:getAddExp()or 0 local o=(f:getAddTapReward()and f:getAddTapReward()[
g.priceTypeConst.COPPER])or 0 local p=0 local q=false local function r()if q then return end q=true sendNotification(g.noteConst.NOTE_DISCOVER_STOP_SWEEP)
local a=(f:getAddExp()or 0)-n local c=(f:getAddTapReward()and f:getAddTapReward()[g.priceTypeConst.COPPER])or 0 local d=
c-o if d>0 then table.insert(m,1,{g.priceTypeConst.COPPER,0,d})end if a>0 or#m>0 then if a>0 then table.insert(m,{999,0,
a})end sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3810",drop=m})else sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{
title=lang"ui_3810",drop={{1,0,0}},times=0})end if b then b()end end local function s(a,b)if not d then b(false)return
end local c=g.mainData.bagData:getNumByTempId(l)or 0 if c<=0 then b(false)return end local e=require
"game.modules.shop.goldShop.GoldShopProxy":ins()e:shopUse(l,1,function()b((tonumber(g.mainData.userdata:getEnergy())or 0)
>=a)end)end local function t()if q then return end f:setDiscoverId(h)local a=f:getEnemyInfo()if not a or not a.monster_id
then r()return end local b=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(a.monster_id)if b and b.type==2
then if p>0 then return end if not f:checkCanDiscover(true)then r()return end p=1 if not f._server_boss_sweep_unsupported
and g.mainData.discoverData:getIsPassById(h)and f:isRawQuickAttackUnlocked()then g.network:sendMsg(g.netConst.CS_DISCOVER_BOSS_SWEEP,
function(a)p=0 if q then return end if type(a)=="table"and(a.new or a.kill_reward)then f:onDiscoverBossFightEnd(a,nil,
nil,true)if a.kill_reward then local b=g.util:parseDropsToTable(a.kill_reward)for c,d in ipairs(b)do table.insert(m,d)
end end t()else f._server_boss_sweep_unsupported=true t()end end,{h},true)return end f:sweepBossInPlaceForSweepProxy(h,a.monster_id,
function(a)p=0 if q then return end if type(a)=="table"and(a.new or a.kill_reward)then f:onDiscoverBossFightEnd(a,nil,
nil,true)if a.kill_reward then local b=g.util:parseDropsToTable(a.kill_reward)for c,d in ipairs(b)do table.insert(m,d)
end end t()else r()end end)return end if f:canServerSweepCurrentMonster()then if p>0 then return end local c=tonumber(g.mainData.userdata:getEnergy())
or 0 if c<j then s(j,function(a)if a then t()else r()end end)return end if not f:checkCanDiscover(true)then r()return
end p=1 g.network:sendMsg(g.netConst.CS_DISCOVER_SWEEP,function(a)p=0 if q then return end if type(a)=="table"and a.damage
and not a.energy then f:sucessDiscover(a,true)if a.kill_reward then local b=g.util:parseDropsToTable(a.kill_reward)for c,
d in ipairs(b)do table.insert(m,d)end end t()else f._server_sweep_unsupported=true t()end end,{h},true)return end if p>0
then return end local d=tonumber(g.mainData.userdata:getEnergy())or 0 if d<i then s(i,function(a)if a then t()else r()
end end)return end if not f:checkCanDiscover(true)then r()return end p=1 g.network:sendMsg(g.netConst.CS_DISCOVER_ATTACK,
function(a)p=0 if q then return end if type(a)=="table"and a.damage and not a.energy then f:sucessDiscover(a,true)if a.kill_reward
then local b=g.util:parseDropsToTable(a.kill_reward)for c,d in ipairs(b)do table.insert(m,d)end end t()else if type(a)==
"table"and a.energy then g.mainData.userdata:setEnergy(a.energy)end r()end end,{h},true)end if not f:getEnemyInfo()then
g.network:sendMsg(g.netConst.CS_DISCOVER_GETDISCOVER,function(a)if type(a)=="table"then f:parseData(a)t()else r()end end,{
h},true)else t()end end function discover(a,b,c)if b and b.open then local d=g.littleAssistantManager:_resolveCurrentDiscoverCityId()
g.littleAssistantManager:_seqDiscoverAssistant(c,d,b.useItem)else if c then c()end end end function discoverElite(a,b,c)
if b.times>0 then g.network:sendMsg("discover.sweepEliteByAssistant",function(a)if a.sweep_num and a.sweep_num>0 then
local b=a.sweep_layer local d=g.databaseManager.discoverEliteReader:getRowById(b)local e={}for f,h in ipairs(d.reward)do
table.insert(e,{h[1],h[2],h[3]*a.sweep_num})end g.rewardManager:addRewardsByFixTb(e,false)g.mainData.discoverData.elite_attack_num
=g.mainData.discoverData.elite_attack_num+a.sweep_num g.mainData.discoverData:addEliteAttackBuyTimes(a.buy_num)g.mainData.userdata:delGoldRecharge(
a.cost_gold)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_2825",drop=e,times=a.sweep_num})else
sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_2825",drop={{1,0,0}},times=0})end if c then c()end end,{
b.times},true)else c()end end function _initData(a)a._funcMap={}a._funcMap[LittleAssistantConst.DAILY_COPY]=a.dailyCopy
a._funcMap[LittleAssistantConst.NORMAL_COPY]=a.normalCopy a._funcMap[LittleAssistantConst.ELITE_COPY]=a.eliteCopy a._funcMap[
LittleAssistantConst.STATUE_COPY]=a.statueCopy a._funcMap[LittleAssistantConst.DARK_GOLD_COPY]=a.darkGoldCopy a._funcMap[
LittleAssistantConst.JOINT_SKILL_COPY]=a.jointSkillCopy a._funcMap[LittleAssistantConst.PILL_COPY]=a.pillCopy a._funcMap[
LittleAssistantConst.DISCOVER]=a.discover a._funcMap[LittleAssistantConst.DISCOVER_ELITE]=a.discoverElite end function
run(a,b)local function c()local d,e=a:getNextFunctionAndParam()if d then return d(a,e,c)elseif b then return b()end end
c()end function getNextFunctionAndParam(a)a.actionIndex=(a.actionIndex or 0)+1 local b=a.actionArray[a.actionIndex]
return a._funcMap[b],a.paramArray[a.actionIndex]end function clearActions(a)a.actionIndex=0 a.actionArray={}a.paramArray
={}end function mergeActionsAndParams(a,b,c)for d,e in ipairs(b)do table.insert(a.actionArray,e)table.insert(a.paramArray,
c[d])end end end)_R("game/manager/LocalDataManager",function(...)module(...,seeall("lib.Class"),_PS)path=nil _ins=nil _B(
_M,"ins",951)function ctor(a)local b=CCFileUtils:sharedFileUtils():getWritablePath()or""if b~=""and not string.match(b,
"[/\\]$")then b=b.."/"end local c=b.."localData/"local d=GameUtil:isDir(c)if not d then local e=g.util:octal2Decimal(
"0700")local f=GameUtil:mkdir(c,g.util:octal2Decimal("0700"))if not f then Logger.showWarning("mkdir:%s failed",c)return
end end a.path=c c=b.."sdk/"local h=GameUtil:isDir(c)if not h then local i=g.util:octal2Decimal("0700")local j=GameUtil:mkdir(
c,g.util:octal2Decimal("0700"))if not j then Logger.showWarning("mkdir:%s failed",c)return end end a.SDKPath=c end
function getValueForSDK(a,b)local c=b local d=io.open(a.SDKPath..c,"r")if(d==nil)then return""else return d:read("*a")or
""end end function setValueForSDK(a,b,c)local d=b local e=io.open(a.SDKPath..d,"w")if not e then return end e:write(c)e:close()
end function getValue(a,b)local c="local_"..b if not a.path then return""end local d=io.open(a.path..c,"r")if(d==nil)
then return""else return d:read("*a")or""end end function setValue(a,b,c)local d="local_"..b if not a.path then return
end local e=io.open(a.path..d,"w")if not e then return end e:write(c)e:close()end function getNumber(a,b)local c=a:getValue(
b)c=tonumber(c)return c end function getString(a,b)return a:getValue(b)end function setNumber(a,b,c)a:setValue(b,c)end
function setString(a,b,c)a:setValue(b,c)end end)_R("game/manager/MainCoinBarManager",function(...)module(...,seeall(
"lib.Class"),_PS)ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"_item=nil _ins=nil _B(_M,"ins",951)function
show(a)if(a._item==nil)then a._item=ResourcesFreeCombineUI:new()g.layerManager.sceneIconLayer:addChild(a._item)end a._item:setVisible(
true)end function getResourceUI(a)return a._item end function hide(a)if(a._item~=nil)then a._item:setVisible(false)end
end end)_R("game/manager/MainRedPointManager",function(...)module(...,seeall("lib.Class"),_PS)_isTM=false _ins=nil _M=
getfenv(1)_B(_M,"ins",4937)function ctor(a,...)a.redPointTab={}a:addNoter()end function getRedPointTab(a)return a.redPointTab
end function checkRedPointTypeById(a,b)if a.redPointTab[b]then return a.redPointTab[b]end return{}end function addNoter(
a)local b=(a._isTM and g.menuConst_TM)or g.menuConst local c=(a._isTM and g.noteConst_TM)or g.noteConst regNotification(
b.NOTE_MAIN_MENU_SHOW_RED_POINT,a.redPointRecord,a)regNotification(c.BAG_DATA_CHANGE,a.onBagChange,a)end function
onBagChange(a)g.mainData.heroFormationData.rpNode_arm:clearState()g.mainData.heroFormationData.rpNode_counsellor:clearState()
g.mainData.halidomData:checkRedPoint()g.mainData.bingFuData:checkRedPoint()g.mainData.statueData:checkRedPoint()g.mainData.bingShuData:checkRedPoint()
g.mainData.jobData:checkRedPoint()g.mainData.furnaceData:checkRedPoint()g.mainData.ployData:checkRedPoint()g.mainData.collectionData:checkRedPoint()
g.mainData.greatSealData:checkRedPoint(true)end function redPointRecord(a,b)local c=b and b.data if type(c)~="table"or c[
"key"]==nil then return end for d,e in pairs(c)do if a.redPointTab[c["key"]]then a.redPointTab[c["key"]][d]=e else a.redPointTab[
c["key"]]={}a.redPointTab[c["key"]][d]=e end end local f=(a._isTM and g.menuConst_TM)or g.menuConst sendNotification(f.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,
a.redPointTab[c["key"]])end end)_R("game/manager/ModuleManager",function(...)module(...,_PS)moduleMap=nil conflictMap=
nil moduleManagerController=moduleManagerController or require("game.manager.ModuleManagerController"):new()function
forceCloseAllPanelByName(a)moduleManagerController:forceCloseAllPanelByName(a)end function forceCloseAllPanel(a)
moduleManagerController:forceCloseAllPanel()end function getAllPriorityInfo()return moduleManagerController:getAllPriorityInfo()
end function getTopPanelOrSceneName()return moduleManagerController:getTopPanelOrSceneName()end local function
_isAllowedTMScene(sc)return type(sc)=="string"and(string.find(sc,"^game%.game_TM%.")~=nil or string.find(sc,
"^game%.modules%.fight%.scene%.")~=nil or(moduleMap_TM~=nil and moduleMap_TM[sc]~=nil)or sc==
"game.modules.test.MainTestScene")end function open(a,b,c,d,e)if _isMainlineRootScene(a)then _exitTMBeforeMain()end
initData()if a==nil then Logger.showFatal("打开的界面名称不能为nil");return false end if g and g.panelNameConst and a==g.panelNameConst.actMonsterNianPanel
and g.sceneNameConst and g.sceneNameConst.actMonsterNianScene then a=g.sceneNameConst.actMonsterNianScene elseif g and g.sceneNameConst
and a==g.sceneNameConst.robTreasureScene and g.panelNameConst and g.panelNameConst.bagTreasurePanel then a=g.panelNameConst.bagTreasurePanel
end local f=moduleMap[a]if f==nil then Logger.showFatal("ModuleManager中没有找到面板的配置，名字为："..a);return false end if
_isTMActive()and f.openMode==openScene and not _isAllowedTMScene(a)then if g and g.alertSuspend then g.alertSuspend:showAlert(
lang("openfunc_1"))end return false end if moduleManagerController:checkSwitchNode(f.switchNode)==false then return
false end local okMod,modOrErr=pcall(require,a)if not okMod then Logger.showWarning(
"[ModuleManager] unshipped module %s: %s",tostring(a),tostring(modOrErr))if g and g.alertSuspend then g.alertSuspend:showAlert(
lang("activity_11"))end return false end local fn=f.openMode if fn~=nil then local r=fn(a,b,c,d,e)if r==false then
return false end return true end Logger.showFatal("没有找到面板，名字为："..tostring(a).."请在MouduleManager的initdata中添加,并检查物理路径是否正确")
end function close(a)if a==nil then Logger.showFatal("关闭的界面名称不能为nil");return false end local b=moduleMap[a]if b==nil
then Logger.showFatal("没有找到面板，名字为："..a);return false end local c=b.openMode if c~=nil then moduleManagerController:closePanel(
a)return true end Logger.showFatal("没有找到面板，名字为："..a)return false end function checkHasOpenPanel(a,b)return
moduleManagerController:checkHasOpenPanel(b)end function checkIsFullScreenPanel(a)return moduleMap[a].isFullScreen end
function checkCanShowBarrage(a,b)if b then if checkIsFullScreenPanel(a)then return moduleMap[a].notLeaveBarrage end else
return moduleMap[a].notLeaveBarrage end return true end function openScene(a,b,c,d,e)if _isMainlineRootScene(a)then
_exitTMBeforeMain()elseif _isTMActive()and not _isAllowedTMScene(a)then if g and g.alertSuspend then g.alertSuspend:showAlert(
lang("openfunc_1"))end return false end _nextSceneName=a;_lastOpenedSceneName=a local f=moduleMap[a]if not f then
_nextSceneName=nil;if g and g.loadingManager and g.loadingManager.hideSwitchLoading then pcall(g.loadingManager.hideSwitchLoading,
g.loadingManager)end return false end local ok,err=xpcall(function()if d==nil then moduleManagerController:openScene(a,b,
c,f.isNotShowSwitchLoading,e)else moduleManagerController:openScene(a,b,c,d,e)end end,__G__TRACKBACK__ or debug.traceback)
_nextSceneName=nil if not ok and g and g.loadingManager and g.loadingManager.hideSwitchLoading then pcall(g.loadingManager.hideSwitchLoading,
g.loadingManager)end sendNotification(g.noteConst.SCENE_CHANGE_NOTE)end function backScene()moduleManagerController:backScene()
sendNotification(g.noteConst.SCENE_CHANGE_NOTE)end function openPanel(a,b)moduleManagerController:openPanel(a,b)end
function popupPanel(a,b)moduleManagerController:popupPanel(a,b)end function initData()if moduleMap~=nil then return true
end moduleMap=setmetatable(moduleMap or{},{__newindex=function(t,k,v)if k~=nil then rawset(t,k,v)end end})moduleMap[g.sceneNameConst.mainScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.sceneNameConst.mainTestScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.createUserScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.normalFightScene]={openMode=openScene,
isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.sceneNameConst.testFightScene]={openMode=openScene}
moduleMap[g.sceneNameConst.testMainFightScene]={openMode=openScene}moduleMap[g.sceneNameConst.copyScene]={openMode=
openScene}moduleMap[g.sceneNameConst.startupLogoScene]={openMode=openScene}moduleMap[g.sceneNameConst.startupLoadingScene]
={openMode=openScene}moduleMap[g.sceneNameConst.cityScene]={openMode=openScene}moduleMap[g.sceneNameConst.formationScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.formationSceneOther]={openMode=openScene}
moduleMap[g.sceneNameConst.copyDailyFightScene]={openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}
moduleMap[g.sceneNameConst.preySpiritFightScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.aventureFightScene]
={openMode=openScene}moduleMap[g.sceneNameConst.godArmCopyFightScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.sceneNameConst.robGrainFightScene]={openMode=openScene}moduleMap[g.panelNameConst.taskPanel]={openMode=
openPanel,switchNode=g.openSwitchConst.NODE_18,isFullScreen=true}moduleMap[g.panelNameConst.taskBoxRewardPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.userInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.userChangeHeadPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.userChangeNamePanel]={openMode=openPanel}moduleMap[g.panelNameConst.userQuanxianPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.userQuanxianTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.imageCropperPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.levyCopperPanel]={openMode=openPanel}moduleMap[g.panelNameConst.changeHeadFramePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.testPanel]={openMode=openPanel}moduleMap[g.panelNameConst.mainLeoTestPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.testFightPanel]={openMode=openPanel}moduleMap[g.panelNameConst.fightNumberPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.baseItemBatchUsePanel]={openMode=openPanel}moduleMap[g.panelNameConst.baseItemBatchUsePanel2]
={openMode=openPanel}moduleMap[g.panelNameConst.copyEndTest]={openMode=openPanel}moduleMap[g.panelNameConst.bagTestPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.testFightMenuPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagAwakePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagItemPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.bagArmPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagTreasurePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagSoulPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.bagSoulFragmentSweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagSoulFragmentSweepConfirmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bagItemChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagItemBatchUsePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bagArmTipPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagAwakeTipPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroFragmentTips]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroInfoTips]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armInfoPopPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.itemInfoPopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakePopPanel]={openMode=
openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagFragmentSellPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_32}
moduleMap[g.panelNameConst.bagSellChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagSellChoosePanel2]={
openMode=openPanel}moduleMap[g.panelNameConst.bagFullTip]={openMode=openPanel}moduleMap[g.panelNameConst.itemChooseTips]
={openMode=openPanel}moduleMap[g.panelNameConst.itemChooseTips2]={openMode=openPanel}moduleMap[g.panelNameConst.itemPreviewTips]
={openMode=openPanel}moduleMap[g.panelNameConst.bagFragmentCompose]={openMode=openPanel}moduleMap[g.panelNameConst.bagSpiritPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.spiritPopPanel]={openMode=openPanel,isFullScreen=true,
switchNode=g.openSwitchConst.NODE_68}moduleMap[g.panelNameConst.bagPetPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.petInfoTips]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petFragmentTips]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.godAnimalFragmentPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagGodPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godPopPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.godFragmentPopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagGodAnimalPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagHeroLegendPanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.bagBrochurePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureExtMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureFragmentTips]={openMode=openPanel,isFullScreen
=true}moduleMap[g.panelNameConst.brochureInfoTips]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureMaterialPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureQuickStrengthPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureAdvanceOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureStrengthOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureColorGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureColorGoldAttrPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.brochureColorGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureColorGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureColorGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureColorGoldNewArmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureTrayGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureTrayGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureTrayGoldGiftPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.brochureTrayGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureTrayGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureTrayGoldNewArmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureTrayGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureDarkGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureGoldShowPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureDarkGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalBookAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroDressBookAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroDressBookGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petBookPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petBookAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petBookStarUpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petBookStarPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petBookStarUpSuccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petBookUnlockGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petBookResetPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petGoldPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmBookAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmBookStarUpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmBookStarPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmBookStarUpSuccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmBookUnlockGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmBookResetPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritBookPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.spiritBookAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritBookStarUpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.spiritBookStarPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritBookStarUpSuccessPanel]={openMode=openPanel}moduleMap[g.panelNameConst.spiritBookUnlockGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritBookResetPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagGuidePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.chatPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_15}
moduleMap[g.panelNameConst.chatFacePanel]={openMode=openPanel}moduleMap[g.panelNameConst.chatPlayerDetail]={openMode=
openPanel}moduleMap[g.panelNameConst.chatCheckQuestionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.envelopeSendPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.envelopeOpenPanel]={openMode=openPanel}moduleMap[g.panelNameConst.envelopeEmptyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.envelopeFetchListPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.rebelScene]
={openMode=openScene,switchNode=g.openSwitchConst.NODE_53,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.rebelFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.rebelPropPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bossAppearPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.rebelAppearPanel]={openMode=openPanel}moduleMap[g.panelNameConst.rebelCoinRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.rebelFetchRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.rebelAllRebelRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.gameMasterPanel]={openMode=openPanel}moduleMap[g.panelNameConst.mailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.mailSendPanel]={openMode=openPanel}moduleMap[g.panelNameConst.formationHeroDetail]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.formationDetailViewEquipPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.formationDetailViewTrainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.formationHeroDetailAttr]
={openMode=openPanel}moduleMap[g.panelNameConst.formationHeroChoose]={openMode=openPanel}moduleMap[g.panelNameConst.formationPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroProgressOk]={openMode=openPanel}moduleMap[g.panelNameConst.formationOtherHeroDetail]
={openMode=openPanel}moduleMap[g.panelNameConst.formationHeroCareer]={openMode=openPanel}moduleMap[g.panelNameConst.formationHeroUnion]
={openMode=openPanel}moduleMap[g.panelNameConst.heroUnionEncouragePanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_99}
moduleMap[g.panelNameConst.heroUnionOtherEncouragePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroConditionUnionPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroStarAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroEvaluate]
={openMode=openPanel}moduleMap[g.panelNameConst.heroEvaluateInput]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armSelect]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_3}
moduleMap[g.panelNameConst.armDetail]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_3}moduleMap[g.panelNameConst.armExtMain]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armOpenMasterOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.baoWuMaterial]
={openMode=openPanel}moduleMap[g.panelNameConst.baoWuQuickStrengthPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armMaster]
={openMode=openPanel}moduleMap[g.panelNameConst.armMasterOk]={openMode=openPanel}moduleMap[g.panelNameConst.awakeArmAdvance]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeArmAdvanceOk]={openMode=openPanel}moduleMap[g.panelNameConst.armUnlockGiftOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeExchange]={openMode=openPanel}moduleMap[g.panelNameConst.awakeAdvanceTip]
={openMode=openPanel}moduleMap[g.panelNameConst.dialogPanel]={openMode=openPanel}moduleMap[g.panelNameConst.consolePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.console2Panel]={openMode=openPanel}moduleMap[g.panelNameConst.friendPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_16,isFullScreen=true}moduleMap[g.panelNameConst.friendSeekPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.friendMessagePanel]={openMode=openPanel}moduleMap[g.panelNameConst.friendMorePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.friendRecommendItem]={openMode=openPanel}moduleMap[g.sceneNameConst.friendFightScene]
={openMode=openScene}moduleMap[g.sceneNameConst.arenaScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_10,
isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.arenaFightScene]={openMode=openScene}moduleMap[g.sceneNameConst.arenaCsApplyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.arenaCsMainScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.arenaCsCheckScene]={openMode=openScene,isNotShowSwitchLoading=
true}moduleMap[g.panelNameConst.arenaCsReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.arenaCsRewardPrePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.arenaCsAccountPanel]={openMode=openPanel}moduleMap[g.panelNameConst.arenaCsBuyNumPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.arenaCsFetchRewardPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.arenaCsFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.arenaDuelPanel]={openMode=openPanel}moduleMap[g.panelNameConst.arenaReportPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.arenaMChallengePanel]={openMode=openPanel}moduleMap[g.panelNameConst.arenaHighPositionPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.arenaNumRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.arenaQuickChallengePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.advConsolePanel]={openMode=openPanel}moduleMap[g.panelNameConst.steryShopOpenPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.shopRefreshTip]={openMode=openPanel}moduleMap[g.panelNameConst.shopBuyTip]
={openMode=openPanel}moduleMap[g.panelNameConst.shopRewardTip]={openMode=openPanel}moduleMap[g.panelNameConst.shopEnterPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.shopLinkPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.testShopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.testItemIconPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.shopQuickPanel]={openMode=openPanel}moduleMap[g.panelNameConst.shopQuickConfirmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.shopQuickResultPanel]={openMode=openPanel}moduleMap[g.panelNameConst.shopCommonQuickPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.shopCommonQuickResultPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bingFuShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bingFuShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.shopAutoSellPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.arenaShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.arenaShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soulShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.steryShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.steryShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.towerShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.towerShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.goldShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.goldShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.clanShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.clanShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.clanCrossServerShopPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.clanCrossServerShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldBossShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.worldBossShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.renownShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.renownShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.honourShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.honourShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soloShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soloShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.crossBattleShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.crossBattleShopBuyPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.exchangeShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.exchangeShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroLegendShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochureShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.gemShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.gemShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.ironGoldShopPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.ironGoldShopBuyPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalSkillPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalStarOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalProgressOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalSkillRatePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTowerSweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalSweepSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalColorGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalColorGoldNewArmPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.godAnimalColorGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalColorGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalColorGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalColorGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalColorGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTrayGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalTrayGoldNewArmPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.godAnimalTrayGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalTrayGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTrayGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTrayGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTrayGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.decomposePanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_32,isFullScreen=true}moduleMap[g.panelNameConst.refinerySelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.rebornSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.getRewardTip]
={openMode=openPanel}moduleMap[g.panelNameConst.getHalidomRewardTip]={openMode=openPanel}moduleMap[g.panelNameConst.refineryCollectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.copySelectPanel]={openMode=openPanel,isFullScreen=true,notLeaveBarrage=
true}moduleMap[g.panelNameConst.dailyCopyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.dailyCopyUnlockPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.dailyCopySelectPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_27}
moduleMap[g.panelNameConst.copyEnterPanel]={openMode=openPanel,notLeaveBarrage=true}moduleMap[g.panelNameConst.copyEndGetStarPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.copyPanel]={openMode=openPanel,isFullScreen=true,
notLeaveBarrage=true}moduleMap[g.panelNameConst.copyStarRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copyChapterFirstInPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.copyChangeSceneEffectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copyInfo]
={openMode=openPanel,isFullScreen=true,notLeaveBarrage=true}moduleMap[g.panelNameConst.copyEndGetFragmentPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.copyBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copyPointBoxRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.copySweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copyOneKeySweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.copyOneKeySweepConfigPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copySuccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.copyFailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copyPassPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.dailyCopySweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.copyFresherRewardPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.plunderFightScene]={openMode=openScene}moduleMap[g.panelNameConst.plunderPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.plunderReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.plunderNoticePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.monsterPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_13}
moduleMap[g.panelNameConst.monsterAlertPanel]={openMode=openPanel}moduleMap[g.panelNameConst.defencePanel]={openMode=
openPanel}moduleMap[g.sceneNameConst.celebrityScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_9}moduleMap[g.sceneNameConst.dotaScene]
={openMode=openScene,switchNode=g.openSwitchConst.NODE_14,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.dotaFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.dotaElitePanel]={openMode=openPanel,
switchNode=g.openSwitchConst.NODE_28}moduleMap[g.panelNameConst.dotaEliteQuickBuyPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.dotaEliteFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.dotaBoxRewardPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.dotaSweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.dotaBoxPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.dotaSweepTestPanel]={openMode=openPanel}moduleMap[g.panelNameConst.dotaEliteFirstRewardPanel]
={openMode=popupPanel}moduleMap[g.panelNameConst.dotaEliteSweepChooseNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.dotaEliteSweepPanel]
={openMode=popupPanel}moduleMap[g.panelNameConst.dotaQuickSweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.dotaPurgatoryPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.dotaPurgatoryQuickBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.dotaPurgatorySweepChooseNumPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.dotaPurgatorySweepPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.dotaPurgatoryFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.rewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.rewardShowPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.tradeScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_11}
moduleMap[g.sceneNameConst.tradeFightScene]={openMode=openScene}moduleMap[g.panelNameConst.tradePreparePanel]={openMode=
openPanel}moduleMap[g.panelNameConst.tradeFriendPanel]={openMode=openPanel}moduleMap[g.panelNameConst.tradeReportPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.tradeRobPanel]={openMode=openPanel}moduleMap[g.panelNameConst.gainItemListInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.gainItemListInfoSpiritPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstFightVideoSoundPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.gainItemListInfoSmallPanel]={openMode=openPanel}moduleMap[g.panelNameConst.gainItemListInfoCustomPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.vipNotEnoughPanel]={openMode=openPanel}moduleMap[g.panelNameConst.spendGoldPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spendGoldNewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.functionOpenPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.introductionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.imageIntroductionPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.introductionConfirmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.imageIntroductionTagPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.gainSignalItemShowPanel]={openMode=openPanel}moduleMap[g.panelNameConst.gainItemListInfoSpecialPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.storyListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.storyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.storyDialogPanel]={openMode=openPanel}moduleMap[g.panelNameConst.storyEventSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.storyPlayMotionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.storySpecialTextPanel]
={openMode=openPanel}_initConflictData()moduleMap[g.panelNameConst.vipPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.vipFirstPanel]={openMode=openPanel}moduleMap[g.panelNameConst.vipCheckPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.activityPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_4,isFullScreen
=true}moduleMap[g.panelNameConst.activitySharePopup]={openMode=openPanel}moduleMap[g.panelNameConst.actWeekFundPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actHeroGiftPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.menuPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.menuBindPanel]={openMode=openPanel}moduleMap[g.panelNameConst.menuBindRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.menuCodePanel]={openMode=openPanel}moduleMap[g.panelNameConst.menuOutPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.menuPushPanel]={openMode=openPanel}moduleMap[g.panelNameConst.menuSharePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.menuStrategyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.menuWeiboPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.drinkPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_9}
moduleMap[g.panelNameConst.drinkHeroesPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCreatePanel]={openMode
=openPanel}moduleMap[g.panelNameConst.legionJoinPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_17}
moduleMap[g.panelNameConst.legionBasePanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionJiTianPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.legionBuildPopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionMemberPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCheckMemberPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionAppointPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionBoxRewardPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.legionScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.inputPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionSettingPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionRenamePanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionPasswordPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionResetPasswordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionSettingQQPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionAnnouncementPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionIconChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCopyPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.legionCopyTargetPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionStronghPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.legionCopyRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCopyBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCopyEnterFightPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCopyAlertAllFightPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.legionCopyFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.legionCopyBuyAttackNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionStronghSweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionStronghSweepChooseNumPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.legionBattleMapScene]
={openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_70}moduleMap[g.sceneNameConst.legionBattleReadyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.legionBattleFightScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.legionBattleGuwuPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleCountryInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleLogPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleSignedLegionsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleSignConfirm]={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleEndPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleKillPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionBattleBoxRewardPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.legionBattleReportScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.legionBattleSelectCityPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.manPVPPanel]={openMode=openPanel}moduleMap[g.panelNameConst.manPVPTrucePanel]={
openMode=openPanel}moduleMap[g.panelNameConst.manPVPScorePanel]={openMode=openPanel}moduleMap[g.panelNameConst.manPVPEnemyListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.manSweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.manQuickSweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.positionPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_8}
moduleMap[g.sceneNameConst.robTreasureScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_30,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.robTreasureQuickRobPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robTreasureQuickReportPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robTreasureRobInfoListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robTreasureRefuseWarPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robTreasureRefuseWarBuyPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.robTreasureFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.turnCardPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.levelRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.voiceTestPanel]={openMode=openPanel}moduleMap[g.panelNameConst.ranklistPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.ranklistHeroInfoPop]={openMode=openPanel}moduleMap[g.panelNameConst.campaignPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.astrolabePanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_20,
isFullScreen=true}moduleMap[g.panelNameConst.astrolabeHelpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.astrolabeAllStarLightenPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.astrolabeOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.astrolabeHeroAdvanceOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.destinyPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_20}
moduleMap[g.panelNameConst.destinyHelpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.raffleGongShiPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.raffleBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.raffleItemChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.raffleMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.raffleTakePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.raffleShowPanel]={openMode=openPanel}moduleMap[g.panelNameConst.raffleReviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.raffleVipPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.raffleVipPanelRed]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_83,isFullScreen=true}moduleMap[g.panelNameConst.rafflePanelNewHero]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_83,isFullScreen=true}moduleMap[g.panelNameConst.activityFamousRaffleRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityRaffleRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityFamousRaffleAchievePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.raffleGetPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.raffleGetPanelTro]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.raffleGetPanelTroResult]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.raffleGetPanelGod]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.raffleGetPanelGodResult]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.raffleGetPanelTen]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.raffleHighHeroPanel]={openMode=openPanel}moduleMap[g.panelNameConst.raffleHighHeroPanelRaffle]
={openMode=openPanel}moduleMap[g.panelNameConst.raffleShowLimitPanel]={openMode=openPanel}moduleMap[g.panelNameConst.raffleVipShowPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.raffleRedHeroPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actSevenDayPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actSevenDayDetailsPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.actSevenDayTwoPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.buyItemPopupPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.buyItemBatchUsePanel]={openMode=openPanel}moduleMap[g.panelNameConst.buyItemUsePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.batchBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.batchBuyPanel2]
={openMode=openPanel}moduleMap[g.panelNameConst.loginLoginPanel]={openMode=openPanel}moduleMap[g.panelNameConst.loginNoticePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.loginAgreementPanel]={openMode=openPanel}moduleMap[g.panelNameConst.loginAgreement2Panel]
={openMode=openPanel}moduleMap[g.panelNameConst.loginServerPanel]={openMode=openPanel}moduleMap[g.panelNameConst.loginServerNewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.loginConnectHintPanel]={openMode=openPanel}moduleMap[g.panelNameConst.loginDownloadHintPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.loginPackCGuidePanel]={openMode=openPanel}moduleMap[g.sceneNameConst.loginServerScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.loginBackgroundScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.loginSuperScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.sceneNameConst.loginDownloadScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.loginIdentificationPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.mineScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_26,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.minePropPanel]={openMode=openPanel}moduleMap[g.panelNameConst.mineTechPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.mineReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.mineTechPopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.mineGuildSearchPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.mineFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.mineEnemyPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.sceneNameConst.mineCsScene]
={openMode=openScene,switchNode=g.openSwitchConst.NODE_93,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.mineCsPropPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.mineCsTechPanel]={openMode=openPanel}moduleMap[g.panelNameConst.mineCsReportPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.mineCsTechPopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.mineCsGuildSearchPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.mineCsFightScene]={openMode=openScene}moduleMap[g.panelNameConst.mineCsEnemyPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.sceneNameConst.discoverScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_30,
isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.discoverAttackScene]={openMode=openScene,isNotShowSwitchLoading=
true}moduleMap[g.panelNameConst.discoverEnterAttackPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.discoverBossFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.discoverBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.discoverBossAppearPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.discoverSweepPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.discoverEliteFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.discoverElitePanel]={openMode=openPanel}moduleMap[g.panelNameConst.discoverEliteQuickBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.discoverEliteSweepChooseNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.discoverEliteSweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.aventurePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.aventureAppearPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.aventureBoxBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.aventureBoxQuickBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.aventureBusinessQuickPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.fightReportScene]
={openMode=openScene}moduleMap[g.panelNameConst.onlineFestivalResetPanel]={openMode=openPanel}moduleMap[g.panelNameConst.onlineFestivalPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.onlineOpenPanel]={openMode=openPanel}moduleMap[g.panelNameConst.reconnectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actBuyKeyPopupPanel]={openMode=openPanel}moduleMap[g.panelNameConst.openBoxItemListInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.openBoxPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_54}
moduleMap[g.panelNameConst.openBoxGoldBuyTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.limitLvGiftPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.limitLvGiftFunOpenPanel]={openMode=openPanel}moduleMap[g.panelNameConst.buyCoinPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.TestSpineScene]={openMode=openScene}moduleMap[g.panelNameConst.fiendPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_52,isFullScreen=true}moduleMap[g.sceneNameConst.fiendFightScene]={
openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.panelNameConst.fiendRewardPreviewPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.fiendSpendTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.openFuncPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_57,isFullScreen=true}moduleMap[g.panelNameConst.fcStrengthenPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actSevenDayPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actSevenDayTwoPreviewPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.normalFightReportScene]={openMode=openScene}moduleMap[g.panelNameConst.swapPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_63,isFullScreen=true}moduleMap[g.panelNameConst.swapSelectPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.swapPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.swapHeroOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.swapItemOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.swapMultiSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.swapMultiListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.swapCountryPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_79,isFullScreen=true}moduleMap[g.panelNameConst.swapCountrySelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.swapCountryPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.swapCountryOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.barragePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actFirstGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.strengthenPowerPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.fashionInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.fashionGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.fashionUnlockGiftOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.fashionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.fashionStrengthPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.fashionBookPanel]={openMode=openPanel}moduleMap[g.panelNameConst.fashionBookAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.fashionBookPointGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actRemoveRechargePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actStarPanel]={openMode=openPanel}moduleMap[g.panelNameConst.fashionTipsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.caishenPanel]={openMode=openPanel}moduleMap[g.panelNameConst.festivalActivityPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.barrageHistoryPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.bossScene]
={openMode=openScene,switchNode=g.openSwitchConst.NODE_52,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.bossSpendTipsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bossSendEnvelopePanel]={openMode=openPanel}moduleMap[g.panelNameConst.bossOpenEnvelope]
={openMode=openPanel}moduleMap[g.panelNameConst.bossOverRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.spiritSelect]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.spiritMaterial]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeAdvanceTip2]={openMode=openPanel}moduleMap[g.panelNameConst.spiritAutoStrengthPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.preySpiritPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_69,
isFullScreen=true}moduleMap[g.panelNameConst.preySpiritFastPanel]={openMode=openPanel}moduleMap[g.panelNameConst.preySpiritFastRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.preySpiritCallPanel]={openMode=openPanel}moduleMap[g.panelNameConst.preySpiritOpenNewPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.legionManFightScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.petMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petAdvanceOkPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.petBreakPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petBreakOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petBreakAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.passCityReadyPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_78}moduleMap[g.panelNameConst.passCityFormationReadyPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.passCityFormationPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.passCityScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.passCityGameOverPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.passCityBoxRewardPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.passCityFightScene]={
openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.panelNameConst.passSpendTipsPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.passCityFormationPanelEnemy]={openMode=openPanel}moduleMap[g.panelNameConst.passCitySweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.passCityElitePanel]={openMode=openPanel}moduleMap[g.sceneNameConst.passCityEliteFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.passPointTipsPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.passCityEliteSweepChooseNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.passCityEliteSweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.passCityEliteQuickBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNewYearPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actCheckNewYearPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNewYearRewardPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.worldTeamScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.worldTeamRoomPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamInvitePanel]={
openMode=openPanel}moduleMap[g.panelNameConst.worldTeamMemberPopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamBuyRewardNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamRankPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamChatPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamBonusPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamStartMatchPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.worldTeamBattleReportScene]
={openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.panelNameConst.worldTeamBattleEndPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamRewardNumTipPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldTeamLogoffPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.ActHappyLotteryPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armRunePreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armWashNotePanel]={openMode=openPanel}moduleMap[g.panelNameConst.armTranslateAttrPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armTranslateSelectPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.findBackPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_84}moduleMap[g.panelNameConst.findBackOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actReturnPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actValentinePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actValentineBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actSignInFestivalPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.festivalRedBagPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityYuanxiaoPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.activityYuanxiaoRewardPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.activityYuanxiaoMakePanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityYuanxiaoBuyMatPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actArmRecuitPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actArmRecuitRewardViewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actArmRecuitIntroductionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armToRedPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritToRedPanel]={openMode=openPanel}moduleMap[g.panelNameConst.spiritGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.spiritDarkGoldPanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.spiritPurpleGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.spiritToRedOkPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.crossBattleScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_87}moduleMap[g.panelNameConst.crossBattleRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.crossBattleBuyPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.crossBattleFightScene]={openMode=openScene,isNotShowSwitchLoading=true,
notLeaveBarrage=true}moduleMap[g.panelNameConst.crossBattleWinBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armRedUpgradeStarPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armRedUpgradeStarUnlockGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armToRedOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasureToRedPanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasureRedUpgradeStarPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeToRedPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeRedUpgradeStarPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeToRedRecoveryPanel]={openMode=openPanel}moduleMap[g.panelNameConst.crossBattleRankPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.worldSoloScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.soloRewardButtonTip]={openMode=openPanel}moduleMap[g.panelNameConst.soloRewardTip]={openMode=
openPanel}moduleMap[g.panelNameConst.soloClearCDTip]={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloBattleStatusPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloCheerPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloCheerSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloFuncTip]={openMode=openPanel}moduleMap[g.panelNameConst.worldInformationPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloCheerRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloMobaiSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloMobaiRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldSoloAdsPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.worldMainBattleScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.sceneNameConst.worldMainBattleScene2]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.worldMainBattleScene3]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.msgBoardMsgPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.heroUpgradePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroUpgradeOkPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.heroUpgradeAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityBackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmRafflePanel]
={openMode=openPanel,isFullScreen=true,switchNode=g.openSwitchConst.NODE_94}moduleMap[g.panelNameConst.godArmGetTenPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmShowHighPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmRaffleScanPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmRaffleShowPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmWashAttrResultPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmUpgradeOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmCopyPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_94}
moduleMap[g.panelNameConst.godArmCopyFirstRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmCopyQuickBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmCopySweepChooseNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmCopySweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroAttrTranslatePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroAttrTranslateChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroWashNotePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroWashAutoAlertPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroWashAutoResultPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroWashLuckyRewardTipsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.swapRedPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_94,
isFullScreen=true}moduleMap[g.panelNameConst.swapRedSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.swapRedPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.swapRedHeroOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.swapRedItemOkPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.godArmEnterScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_94}moduleMap[g.panelNameConst.mainHandBookPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.heroAwakePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroAwakeAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroAwakeOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroAwakeNewHeroPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bigWheelRewardPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.awakeCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.awakeCopyBuyAttackNumPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.awakeCopyTeamPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeCopyMyTeamPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeCopyRewardScanPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.awakeCopyInviteListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeCopyMyInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeCopyRewardAddTipPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.awakeCopyFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.topKingScene]={openMode=openScene,
isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_100}moduleMap[g.panelNameConst.topKingMatchPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.topKingTaskPanel]={openMode=openPanel}moduleMap[g.panelNameConst.topKingRewardScanPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.topKingInMatchingPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.sceneNameConst.topKingFightScene]={openMode=openScene}moduleMap[g.panelNameConst.topKingFuncTip]={openMode=openPanel}
moduleMap[g.panelNameConst.topKingReviewPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.topKingSelectSeasonPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.topKingGradeChangePanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.topKingGradePanel]={openMode=openPanel}moduleMap[g.panelNameConst.topKingAdsTopPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.topKingServerPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.topKingServerLevelUpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.topKingReportPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.sceneNameConst.jossScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.jossAttrPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.jossMasterPanel]={openMode=openPanel}moduleMap[g.panelNameConst.jossMasterOk]={openMode=openPanel}
moduleMap[g.panelNameConst.jossLevelUpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.jossAutoAlertPanel]={
openMode=openPanel}moduleMap[g.sceneNameConst.godAnimalTowerScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.godAnimalManPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTowerAttackBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalTowerAttackBuyPanelNew]={openMode=openPanel}moduleMap[g.sceneNameConst.godAnimalFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.actGrouponRankPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.actGrouponBuyNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmWashNotePanel]={
openMode=openPanel}moduleMap[g.panelNameConst.godArmRealWashAutoAlertPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmRealWashAutoResultPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmAttrTranslateChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmAttrTranslatePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armWashTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armWashResultPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.kingRoadScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[
g.sceneNameConst.kingRoadCopyScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.kingRoadCopyInfo]
={openMode=openPanel,isFullScreen=true}moduleMap[g.sceneNameConst.kingRoadCopyFightScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.kingRoadStarRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.kingRoadCopyBoxPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroDressPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroDressInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroStoryDressInfoPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.actMonsterNianScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.actMonsterNianCopyScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.actMonsterNianCopyInfo]={openMode=openPanel,isFullScreen=true}
moduleMap[g.sceneNameConst.actMonsterNianCopyFightScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.actMonsterNianStarRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actMonsterNianCopyBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.playerTitlePanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_112,isFullScreen=true}moduleMap[g.panelNameConst.playerTitleGetPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.playerTitleFilterPanel]={openMode=openPanel}if g.panelNameConst.playerTitleGuidePanel
then moduleMap[g.panelNameConst.playerTitleGuidePanel]={openMode=openPanel}end if g.panelNameConst.superMapEmperClickBuildingPanel
then moduleMap[g.panelNameConst.superMapEmperClickBuildingPanel]={openMode=openPanel}end if g.panelNameConst.superMapEmperClickBuildingPanel_2
then moduleMap[g.panelNameConst.superMapEmperClickBuildingPanel_2]={openMode=openPanel}end if g.sceneNameConst.clanBattleBossMainScene
then moduleMap[g.sceneNameConst.clanBattleBossMainScene]={openMode=openScene}end moduleMap[g.panelNameConst.heroTitleGetPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroTitleFilterPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroTitleInfoPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.starSoulScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_108}moduleMap[g.panelNameConst.starSoulLevelUpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.starSoulAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.starSoulSkillPanel]={openMode=openPanel}moduleMap[g.panelNameConst.starSoulSkillInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.decomposeStarSoul]={openMode=openPanel}moduleMap[g.panelNameConst.starSoulFormationPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_108}moduleMap[g.panelNameConst.trans360ChangeNamePanel]={openMode
=openPanel}moduleMap[g.panelNameConst.trans360Panel]={openMode=openPanel}moduleMap[g.panelNameConst.simpleWheelPanel]={
openMode=openPanel}moduleMap[g.sceneNameConst.robGrainScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.robGrainCartDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robGrainConveySuccessPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robGrainInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robGrainMyCartDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robGrainRankRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robGrainSelectCartPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robGrainSendOfferPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robGrainOfferListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robGrainRefreshHintPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.robGrainServerListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.robGrainFilterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendRafflePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroLegendRaffleSuccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendRaffleScanPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendItemPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendBookFilterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendBookChapterPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.heroLegendBookPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroLegendBookMasterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.formationBookOneKeyLevelUpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.formationBookLevelUpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.formationBookMasterPanel]={openMode=openPanel}moduleMap[g.panelNameConst.formationBookResetPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actPowerWheelPanel]={openMode=openPanel,isFullScreen=true,switchNode=g.openSwitchConst.NODE_109}
moduleMap[g.panelNameConst.actPowerWheelRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actPowerWheelBoxPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalProtectionPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_111}
moduleMap[g.panelNameConst.godAnimalStarAddPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.heroLegendScene]={
openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_113}moduleMap[g.sceneNameConst.heroLegendCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_113}moduleMap[g.sceneNameConst.heroLegendStronghScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.heroLegendCopyFightScene]={openMode=
openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.heroLegenStronghBoxPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.heroLegendStarRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendStronghAttackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendStronghBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroLegenCopyPassRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroLegendCopySweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.testModelPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.statisticsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.buddyUpgradeInfo]
={openMode=openPanel}moduleMap[g.panelNameConst.heroBuddyResetPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.legionCrossScene]
={openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_116}moduleMap[g.sceneNameConst.legionCrossBattleScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.legionCrossBattleReviewScene]={openMode=
openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.legionCrossMobaiPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_116,
isFullScreen=true}moduleMap[g.panelNameConst.legioncCrossMobaiSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossMobaiRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossRewardScanPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossBattleRecordPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossInspirePanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossStreakPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossDetailRecordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossRecordPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossMySupportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossSupportPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossTeamPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossGroupRecordPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.legionCrossBattleReportScene]={openMode=openScene,isNotShowSwitchLoading
=true}moduleMap[g.sceneNameConst.brochureCopyFightScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.brochureCopyAddBrochurePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyChestPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyChooseBrochurePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyFetchRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_117,isFullScreen=true}moduleMap[g.panelNameConst.brochureCopyRankListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyGiftCheckPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyCompleteRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopyBuyConfirmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureCopySweepPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.quickOpenBoxBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureProgressMasterPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.brochureUpgradeScene]
={openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_117}moduleMap[g.panelNameConst.brochureUpgradeAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureUpgradeNotePanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureUpgradeShowPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureUpgradeOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureUpgradeShowPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureUpgradeOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.millionQuizPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.millionQuizRedBagPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.millionQuizCompletePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.millionQuizRevivePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.millionQuizAnswerPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.millionQuizRewardPrePanel]={openMode=openPanel}moduleMap[g.panelNameConst.armEvolvePanel]={openMode=
openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armEvolveOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armEvolveUseItemTip]
={openMode=openPanel}moduleMap[g.sceneNameConst.halidomMainScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_120}moduleMap[g.panelNameConst.bagHalidomPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.bagGemPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.halidomAndGemTip]
={openMode=openPanel}moduleMap[g.panelNameConst.halidomAdvanceOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.HalidomWashPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.gemComposePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.haildomExtPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.gemSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.gemTakeOffPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityMergePanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_4,
isFullScreen=true}moduleMap[g.sceneNameConst.huntDeerMapScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_120}moduleMap[g.sceneNameConst.huntDeerCityScene]={openMode=openScene,
isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_120}moduleMap[g.sceneNameConst.huntDeerEndScene]={openMode
=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_120}moduleMap[g.sceneNameConst.huntDeerFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.huntDeerCityLinkTip]={openMode=openPanel}moduleMap[g.panelNameConst.huntDeerTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.huntDeerReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.huntDeerRankPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.huntDeerTracePanel]={openMode=openPanel}moduleMap[g.panelNameConst.huntDeerBuyTracePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulGeneralPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soulGeneralAttackBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actThirtyDayPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actThirtyDayPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroGoldTaskPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroGoldTaskRankListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroGoldTaskWeeklyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroGoldNewHeroPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroDarkGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroDarkGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroDarkGoldNewHeroPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroDarkGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroPurpleGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroPurpleGoldAttrPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.heroPurpleGoldNewHeroPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroPurpleGoldOkPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.heroColorGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroColorGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroColorGoldNewHeroPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroColorGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroColorGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.heroColorGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroColorGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroTrayGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroTrayGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroTrayGoldNewHeroPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroTrayGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroTrayGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroTrayGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroTrayGoldChangeRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroGildGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroGildGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroGildGoldNewHeroPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroGildGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroGildGoldGiftPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroGildGoldGiftDetailPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.heroGildGoldChangeRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroPillPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.pillAddPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroPillOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.pillExtPanel]={openMode=openPanel}moduleMap[g.panelNameConst.pillGuildPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.pillRankShowPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeGoldPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armGoldNewArmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armDarkGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeDarkGoldPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasureDarkGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petDarkGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmDarkGoldPanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.armDarkGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armDarkGoldNewArmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armDarkGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armPurpleGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakePurpleGoldPanel]={openMode=openPanel,isFullScreen
=true}moduleMap[g.panelNameConst.awakePurpleGoldRoutePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakePurpleGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasurePurpleGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.treasurePurpleGoldRoutePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.treasurePurpleGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmPurpleGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armPurpleGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armPurpleGoldNewArmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armPurpleGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakePurpleGoldGiftDesPanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasurePurpleGoldGiftDesPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armPurpleGoldSuitTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armPurpleGoldSuitPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superCheckInPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.babelTowerFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.babelTowerScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.babelTowerMainPanel]={openMode=openPanel,isFullScreen=true,
switchNode=g.openSwitchConst.NODE_123}moduleMap[g.panelNameConst.babelTowerBag]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.bagTowerItemTip]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerNpcGuide]={openMode
=openPanel}moduleMap[g.panelNameConst.babelTowerPVEPanel]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerPVPPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerPVPPanel2]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerPass]
={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerAddBuff]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerBuffPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerScorePanel]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerAttackBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerAttackBuyPanelNew]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerEnd]
={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerShopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerShopBuy]
={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerHelpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerRankPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNewWeekFundPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerAnswerPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actFundBuyBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasureGoldPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activity3KCelebrationPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activity3KCelebrationChestPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.teamBattleCSNamePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSFormationPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSPromotionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSPromotionShowPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSBattleListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSSendMsgPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSSupportListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSSupportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSTeamListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSRankListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSPromotionWinerShowPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSBetweenPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSEndPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.teamBattleCSReportScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.teamBattleCSZhuWeiPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSZhuWeiListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSFormaionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSCheckFormationPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.teamBattleCSPreFightPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmGoldPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmGoldStonePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godArmGoldStoneComposePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityFestivalCeremonyPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.pillCopyScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[
g.sceneNameConst.pillCopyStronghScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.pillCopyFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.pillCopyStarRewardPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.pillCopyStronghBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.pillCopyStronghAttackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.pillCopyStronghBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.pillCopyPassRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.pillCopySweepPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.darkGoldCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.darkGoldCopyStronghScene]={openMode=
openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.darkGoldCopyFightScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.darkGoldCopyStarRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.darkGoldCopyStronghBoxPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.darkGoldCopyStronghAttackPanel]={openMode=openPanel}moduleMap[g.panelNameConst.darkGoldCopyStronghBoxRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.darkGoldCopyPassRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.darkGoldCopySweepPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.jointSkillCopyScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.sceneNameConst.jointSkillCopyStronghScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.jointSkillCopyFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.jointSkillCopyStarRewardPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.jointSkillCopyStronghBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.jointSkillCopyStronghAttackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.jointSkillCopyStronghBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.jointSkillCopyPassRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.jointSkillCopySweepPanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleItemHeroChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleInvitedPanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleItemPanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleMatchPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattlePanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleRankListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleTaskPanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleReportPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleSendMsgPanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleFormationPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleComepletePanel]={openMode=openPanel}moduleMap[g.panelNameConst.twinsBattleItemTipsInfoPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.twinsBattleFightScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.commonQuickBuyPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.bingFuMainScene]={
openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_128}moduleMap[g.panelNameConst.bagBingFuPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bingFuExtPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.bingFuAdvanceOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bingFuSelectPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.getBingFuRewardTip]={openMode=openPanel}moduleMap[g.panelNameConst.bingFuFilterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bingFuBookAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalRedAndGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalGoldPreviewPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.godAnimalRedAndGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalDarkGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.godAnimalDarkGoldOkPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalDarkGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalDarkGoldNewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalPurpleGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalPurpleGoldOkPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.godAnimalPurpleGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalPurpleGoldNewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalPurpleGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalPurpleGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.jointSkillScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_131}moduleMap[g.panelNameConst.getJointSkillRewardTip]={openMode=openPanel}moduleMap[g.panelNameConst.jointSkillExtPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.jointSkillProgressOkPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.activityTKCeremonyBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityTKCeremonyBuyExpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityTKCeremonyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityTKCeremonyTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.spiritRefiningPanel]={openMode=openPanel}moduleMap[g.panelNameConst.spiritRefingChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityNewTKCeremonyBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityNewTKCeremonyBuyExpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityNewTKCeremonyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityNewTKCeremonyTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityFireworkPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_138}
moduleMap[g.panelNameConst.activityFireworkRecordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityFireworkRewardGivenPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityFireworkRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityFireworkChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityFireworkPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityRewardPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.GameAssistantPanel]={openMode=openPanel}moduleMap[g.panelNameConst.GameAssistantFiltrateJfPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.GameAssistantFiltrateLyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.GameAssistantFiltrateEmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.GameAssistantSweepConfirmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.GameAssistantLogPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.royalCityScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_133}moduleMap[g.panelNameConst.royalCitySearchPanel]={openMode=openPanel}moduleMap[g.panelNameConst.royalCityFilterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.royalCityPlayerInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.royalCitySelectServerPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.royalCityBattlePanel]={openMode=openPanel}moduleMap[g.panelNameConst.royalCityChatPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.royalCitySelectAndServerPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.royalCityFightScene]
={openMode=openScene}moduleMap[g.sceneNameConst.royalCityMainScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_133}moduleMap[g.panelNameConst.activityJigsawFriendPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.activityJigsawRewardPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.chickenCityScene]={
openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.chickenCityRewardPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.chickenCityPanel]={openMode=openPanel}moduleMap[g.panelNameConst.chickenCityAreaPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.chickenCityHeroinfoPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.chickenCityFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.chickenCityRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityCakePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityCakeRewardPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityCakeMakePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.batchBuyAndUsePanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityCakeWoldRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityCakeWoldRewardNewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.alertBuyPointPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.alertBuyPointPanelNew]={openMode=openPanel}moduleMap[g.panelNameConst.sweepGetRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.moraleGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.babelTowerSweepShopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.contestGet32Panel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.contestZhanjiPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.contestGetMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.contestEndPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.contestReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.contestZhuWeiPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.contestHuiGuPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actRechargeFundRewardPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.accountUpgradePanel]={openMode=openPanel}moduleMap[g.panelNameConst.activitySaveGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actLanternRiddlesPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.actTimeLimitGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actForwardPurchasePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.act4YearMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.act4YearMainBoxRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actPhotoPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actPhotoWallPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actPhotoRewardPanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.actPhotoShowPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalExploreMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godAnimalExploreChoosePanel]={openMode=openPanel}
moduleMap[g.panelNameConst.godAnimalExploreMapChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalExploreQuickBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godAnimalExploreEventPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.chessScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.chessReadyPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.chessMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.chessHeroShopPanel]={openMode=
openPanel}moduleMap[g.sceneNameConst.chessFightScene]={openMode=openScene}moduleMap[g.panelNameConst.chessFightTimerPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.chessCopyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.chessEndPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.chessRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.chessHeroInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.chessUnionInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.chessPointRankPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.chessBagPanel]={openMode=openPanel}moduleMap[g.panelNameConst.quickenPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.itemGroupChoosePanel]={openMode=openPanel}moduleMap[g.sceneNameConst.trialRoadScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.trialRoadHeroInfoPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.trialRoadEndPanel]={openMode=openPanel}moduleMap[g.panelNameConst.trialRoadTaskPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.trialRoadRewardPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.trialRoadDanChangePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.trialRoadRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.trialRoadLogPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.trialRoadFightScene]={openMode=openScene}moduleMap[g.panelNameConst.alertTipsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.trialRoadFunctionCompnent]={openMode=openPanel}moduleMap[g.sceneNameConst.classicsWarScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.classicsWarFormationPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.classicsWarHeroTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.classicsWarfightMatchPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.classicsWarFightTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.classicsWarInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.classicWarTeamAddPanel]={openMode=openPanel}moduleMap[g.panelNameConst.classicsWarMatchTeamInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.classicWarRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.classicWarChatPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.classicsWarFightOverPanel]={openMode=openPanel}moduleMap[g.panelNameConst.classicWarResPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.classicsWarFightScene]={openMode=openScene}moduleMap[g.panelNameConst.classicsWarShopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.classicsWarShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulSkillPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soulSkillBagAlertPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.soulSkillCheckPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulSkillSelectPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.soulSkillAttrDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulSkillSuitDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulSkillPreviewPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.statueCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.statueCopyStronghScene]={openMode=openScene,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.statueCopyPassRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.statueCopyStronghBoxRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.statueCopyStronghBoxPanel]={openMode=openPanel}moduleMap[g.panelNameConst.statueCopyStronghAttackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.statueCopyStarRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.statueCopySweepPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.statueCopyFightScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.statuePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.statueUnionPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.statueLevelOKPanel]={openMode=openPanel}moduleMap[g.panelNameConst.statueStarOKPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.act4YearMissionPanel]={openMode=openPanel}moduleMap[g.panelNameConst.act4YearMissionBoxRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.act4YearMissionShopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityBonfirePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.activityBonfireDrumPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.activityBonfireWorldRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityBonfireAccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bingShuPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bingShuMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bingShuAdvanceOkPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.bingShuSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bingShuAdvanceRankAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bagBingShuPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.sceneNameConst.devilCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_157}moduleMap[g.panelNameConst.devilCopyChallagePVP]
={openMode=openPanel}moduleMap[g.panelNameConst.devilCopyChallagePVE]={openMode=openPanel}moduleMap[g.panelNameConst.devilCopyChallageBOSS]
={openMode=openPanel}moduleMap[g.panelNameConst.devilCopyBuyNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.devilCopyShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.devilCopyShopBuyPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.devilCopyFightScene]
={openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.sceneNameConst.soaringCopyScene]={
openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_189}moduleMap[g.panelNameConst.soaringCopyChallagePVP]
={openMode=openPanel}moduleMap[g.panelNameConst.soaringCopyChallagePVE]={openMode=openPanel}moduleMap[g.panelNameConst.soaringCopyChallageBOSS]
={openMode=openPanel}moduleMap[g.panelNameConst.soaringCopyBuyNumPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soaringCopyShopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soaringCopyShopBuyPanel]={openMode=openPanel}moduleMap[
g.sceneNameConst.soaringCopyFightScene]={openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.panelNameConst.jobUpPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.jobSkillPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.jobSkillSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.jobMainPanel]={openMode=
openPanel,isFullScreen=true}moduleMap[g.panelNameConst.jobPreviewPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.jobPreviewRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagJobSkillPanel]={openMode=
openPanel,isFullScreen=true}moduleMap[g.panelNameConst.gainJobSkillShowPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.getJobSkillRewardTip]={openMode=openPanel}moduleMap[g.sceneNameConst.nationalWarMapScene]={
openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_161}moduleMap[g.sceneNameConst.nationalWarCityInfoScene]
={openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_161}moduleMap[g.panelNameConst.nationalWarCityInfoPopPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.nationalWarMapInfoPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.nationalWarMapRecordPanel]={openMode=openPanel,isFullScreen=false}moduleMap[
g.sceneNameConst.nationalWarBattleReportScene]={openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}
moduleMap[g.panelNameConst.nationalWarBattleHurtRankPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.nationalWarBattleKillRankPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.nationalWarBattleListPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.nationalWarTaskPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.nationalWarRankListPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.nationalWarRewardPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.nationalWarShopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.nationalWarShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.nationalSelectCountryPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.nationalSelectCountryShowPanel]={openMode=openPanel}moduleMap[g.panelNameConst.crossServicedivPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroStoryDressPanel]={openMode=openPanel}moduleMap[g.panelNameConst.nationalWarChatPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.nationalWarPlayerInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.famousHeroBookAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.collectionAttrDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroAuraPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroAuraDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.collectionMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.collectionMainOtherPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.collectionFashionPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.collectionGodAnimalPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.collectionGodArmPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.collectionFashionExPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.collectionHalidomPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.collectionDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.collectionDetail2]
={openMode=openPanel}moduleMap[g.panelNameConst.collectionPierrePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.collectionPloyPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.worldChampionEnterPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.worldChampionGetMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.worldChampionFightBasePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.worldChampionGet32Panel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.worldChampionEndPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldChampionHuiGuPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldChampionZhuWeiPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldChampionZhanjiPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldChampionRankViewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.worldChampionPreRewardViewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.worldChampionPlayerInfoPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.unifyWorldFightScene]
={openMode=openScene}moduleMap[g.sceneNameConst.unifyWorldMainScene]={openMode=openScene,isNotShowSwitchLoading=true,
switchNode=g.openSwitchConst.NODE_172}moduleMap[g.sceneNameConst.unifyWorldMapScene]={openMode=openScene,
isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_172}moduleMap[g.sceneNameConst.unifyWorldMemberInfoScene]={
openMode=openScene,isNotShowSwitchLoading=true,switchNode=g.openSwitchConst.NODE_172}moduleMap[g.panelNameConst.unifyWorldEndPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldRecordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldUsePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldSingleCombatPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldSingleCombatMsgPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldAllbrowsingPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldShopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldFightConfirmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldAllbrowsingBuyRecordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldFailedPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldChatPanel]={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldPlayerInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.unifyWorldSelectCountryShowPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideSignPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideGroupPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideFightPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideCheerPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideLikePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideEncouragePanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideInviteListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideGetRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideTaskTipsPopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideBattleSetPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideAllbrowsingPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideAllbrowsingBuyRecordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideAfterBattlePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideRoomListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideServerChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideRewardPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideShopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideShopBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideChatPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRidePlayerInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.firstRideRankPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.firstRideReportPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.firstRideFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.equipmentStoreMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.equipmentStoreAllAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.equipmentStoreConfirmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.equipmentStoreForceLvPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.equipmentStoreLevelUpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.equipmentStoreStageUpPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.beautyMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.beautyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.beautyDetailAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.beautySkillPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.beautyResetPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actBingoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.beautyTokenListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.beautyTokenMainPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.beautyTokenForgeOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.beautyTokenStarOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.beautyTokenQualityOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.beautyTokenAllAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actDoubleGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actDoubleGiftScorePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petPurpleGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petPurpleGoldRoutePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petPurpleGoldChangeRoutePanel]={openMode=openPanel}
moduleMap[g.panelNameConst.petPurpleGoldGiftDesPanel]={openMode=openPanel}moduleMap[g.panelNameConst.littleAssistantPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.littleAssistantSweepPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.littleAssistantLogPanel]={openMode=openPanel}moduleMap[g.panelNameConst.assistantShopQuickPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.assistantShopCommonQuickPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochurePurpleGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.brochurePurpleGoldRoutePanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.brochurePurpleGoldChangeRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochurePurpleGoldGiftDesPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochurePurpleGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actBaguaPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actBaguaRewardPanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.actBaguaBoxRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.yanWuSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bagYanWuPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.yanWuMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.yanWuPrePanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.yanWuProgressOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.yanWuSoulComposePanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.yanWuSoulSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.yanWuSoulChangePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actActiveCelebrationMainPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.actActiveCelebrationRechargeRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armColorGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armColorGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armColorGoldNewArmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armColorGoldOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armColorGoldGiftPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armColorGoldGiftDetailPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.armColorGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.armColorGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armColorGoldSuitTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeColorGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeColorGoldGiftPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.awakeColorGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeColorGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasureColorGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[
g.panelNameConst.treasureColorGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.treasureColorGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasureColorGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.petColorGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petColorGoldGiftPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.petColorGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petColorGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmColorGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmColorGoldGiftPanel]
={openMode=openPanel,isFullScreen=true,isFullScreen=true}moduleMap[g.panelNameConst.godArmColorGoldGiftDetailPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmColorGoldRoutePanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.armTrayGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armTrayGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armTrayGoldNewArmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armTrayGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armTrayGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.armTrayGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armTrayGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.armTrayGoldChangeRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armTrayGoldSuitTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeTrayGoldPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.awakeTrayGoldGiftPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.awakeTrayGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeTrayGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petTrayGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petTrayGoldGiftPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.petTrayGoldGiftDetailPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.petTrayGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasureTrayGoldPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.treasureTrayGoldGiftPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.treasureTrayGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasureTrayGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmTrayGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmTrayGoldGiftPanel]
={openMode=openPanel,isFullScreen=true,isFullScreen=true}moduleMap[g.panelNameConst.godArmTrayGoldGiftDetailPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmTrayGoldRoutePanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.fashionBrightBookPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.fashionBrightBookPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.fashionBrightUnlockGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasurePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasureChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasurePrePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasureCostSurePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasureTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasureSurePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actHeroesTreasureOneKeySurePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actSixYearMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actSixYearBuyTips]
={openMode=openPanel}moduleMap[g.panelNameConst.actSixYearSignMainPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.sixYearBossCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.actSixYearBossChallageBOSS]={openMode=
openPanel}moduleMap[g.panelNameConst.actSixYearBossBuyNumPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.sixYearBossCopyFightScene]
={openMode=openScene,isNotShowSwitchLoading=true,notLeaveBarrage=true}moduleMap[g.panelNameConst.actSixYearFundMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actSixYearFundPreviewPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.actSixYearFundBuyBoxPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actSixYearShopMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actSixYearShopBuyPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.actSixYearVipMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.ranklistFiendInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.furnaceMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.furnaceItemChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.furnaceAdvancePanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.furnaceAdvanceOkPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.furnaceAttrPreviewPanel]={openMode=openPanel}moduleMap[
g.panelNameConst.actRareTreasureAddCoinPanel]={openMode=openPanel}moduleMap[g.panelNameConst.enterViewMainPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.enterViewChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.enterViewFailedPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.enterViewSuccessPanel]={openMode=openPanel}moduleMap[g.panelNameConst.enterViewRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.enterViewGuideFinalPanel]={openMode=openPanel}moduleMap[g.panelNameConst.goFoodFightPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.goFoodFightMenuPanel]={openMode=openPanel}moduleMap[g.panelNameConst.webActivityPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.webActivityTip]={openMode=openPanel}moduleMap[g.panelNameConst.safetyRadarPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.safetyRaderSecondPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagCounsellorPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.counsellorDetailPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.counsellorSkillInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.counsellorStarOkPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.counsellorStarPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.counsellorAwakePanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorAwakeNewHeroPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.counsellorAwakeAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorAwakeOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.counsellorWashRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorWashEquipPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.counsellorWashUnlockPanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorWashDirectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.counsellorResonancePanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorResonDonePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.bagCounsellorArmPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.counsellorArmMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.counsellorArmStarOkPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.counsellorArmSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.counsellorArmFragmentPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.counsellorArmInfoPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.actKingContendPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.superMapMapViewPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.superMapScene]={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[
g.panelNameConst.superMapClickBuildingPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapRankPanel]={openMode
=openPanel}moduleMap[g.panelNameConst.superMapEnterPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapSchedulePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFightReportTeamPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFightReportPersonPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapLegionInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapRewardViewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapEnemyAttackPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapClickBuildingInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.alertTimeTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.directRechargePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapGameOverPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapRanklistInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapTaskPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapDirectRechargePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapOnHookPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapClickBuildingPanel_2]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlMapViewPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.superMapBrawlScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.superMapBrawlClickBuildingPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.superMapBrawlRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlEnterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlSchedulePanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlFightReportTeamPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlFightReportPersonPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlLegionInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlRewardViewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlEnemyAttackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlClickBuildingInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.alertTimeTipsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.directRechargePanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlGameOverPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlRanklistInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlDirectRechargePanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlOnHookPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapEnterSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapTransPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlGuidePanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapBrawlClickBuildingPanel_2]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleMapViewPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.superMapScuffleScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.superMapScuffleClickBuildingPanel]={openMode
=openPanel}moduleMap[g.panelNameConst.superMapScuffleRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleEnterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleSchedulePanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleFightReportTeamPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleFightReportPersonPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleLegionInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleRewardViewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleEnemyAttackPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleClickBuildingInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleGameOverPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleRanklistInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleOnHookPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleGuidePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleClickBuildingPanel_2]={openMode=openPanel}moduleMap[g.panelNameConst.superMapScuffleRandomBuildingPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleMapViewPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.superMapFodderBattleScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.superMapFodderBattleClickBuildingPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleEnterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleSchedulePanel64]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleSchedulePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleFightReportTeamPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleEnterReportPersonPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.superMapFodderBattleEnterReportTeamPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleFightReportPersonPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleLegionInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleRewardViewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleEnemyAttackPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleClickBuildingInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleClickBuildingInfoRangeMapPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.alertTimeTipsPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleDirectRechargePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleGameOverPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleRanklistInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleTaskPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleDirectRechargePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleOnHookPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapFodderBattleClickBuildingPanel_2]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapFormationInfoPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.superMapCopyScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.superMapCopyClickBuildingPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.superMapCopyFightReportTeamPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapCopyFightReportPersonPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapCopyRewardViewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapCopyClickBuildingInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapCopyRanklistInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapCopyPassRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.superMapEnterSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.superMapTransPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerCreatePanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerJoinPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_17}moduleMap[g.panelNameConst.legionCrossServerBasePanel]={
openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerJiTianPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerBuildPopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerMemberPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerCheckMemberPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerAppointPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerBoxRewardPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.legionCrossServerScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.inputPanelCrossServer]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerSettingPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerRenamePanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerPasswordPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerResetPasswordPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerSettingQQPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerAnnouncementPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerIconChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.crossServerFriendInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossServerSignPopPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagSoulStonePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soulStoneSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneNurseSuccessPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soulStoneWashPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneWashTips]
={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneWashDirectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulStonePreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneWashOpenItemSlotPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneSoulPowSuccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulStoneChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityHunshiRafflePanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_216,isFullScreen=true}moduleMap[g.panelNameConst.activityHunshiRaffleRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityHunshiRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityHunshiRaffleAchievePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.hunshiAltarPanel]={openMode=openPanel}moduleMap[g.panelNameConst.hunshiAltarRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.hunshiAltarPopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.hunshiAltarTreasuryMemberPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.hunshiTechUpgradePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actDailyFundDrawPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actDailyFundDrawBatchBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actDailyFundDrawSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activeTaskShopMainPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_221,
isFullScreen=true}moduleMap[g.panelNameConst.activeTaskShopShopPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activeTaskShopBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activeTaskShopNextRoundTipPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityRechargeGiftDrawMainPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_225,isFullScreen=true}moduleMap[g.panelNameConst.activityRechargeGiftDrawNumberrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityRechargeGiftDrawServerList]={openMode=openPanel}moduleMap[g.panelNameConst.activityHunshixilianActMainPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_227,isFullScreen=true}moduleMap[g.panelNameConst.activityHunshixilianActRankDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityHunshixilianActBoxDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityHunshixilianActLinkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattlePanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBoxPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleDailyGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleTaskPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattlePopupPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleLegionInfoPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleAllRankPanel]={openMode=openPanel}moduleMap[g.panelNameConst.petGildGoldPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petGildGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.petGildGoldGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.petGildGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.generalBookMainPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_229,isFullScreen=true}moduleMap[g.panelNameConst.generalBookPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.generalBookUpPanel]={openMode=openPanel}moduleMap[g.panelNameConst.generalBookUpSelectPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.generalBookViewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.generalBookUnlockGiftOkPanel]
={openMode=openPanel}moduleMap[g.sceneNameConst.legionCrossFreightScene]={openMode=openScene,switchNode=g.openSwitchConst.NODE_231,
isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.legionCrossFreightSuccessPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightCartFilterPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightInvitePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightChooseCartPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightTestTipPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightWeeklyCardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightRefreshBuyTip]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightPersonalCartPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightLegionCartPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightMyCartPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightTreasureCartPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightTreasureCartInvitePanel]={openMode=openPanel}moduleMap[
g.panelNameConst.legionCrossFreightCartDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightRobDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightRobFormationPanel]={openMode=openPanel}moduleMap[g.sceneNameConst.legionCrossFreightPersonalRobFightScene]
={openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.sceneNameConst.legionCrossFreightTeamRobReportScene]={
openMode=openScene,isNotShowSwitchLoading=true}moduleMap[g.panelNameConst.legionCrossFreightRobResultPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.legionCrossFreightReportPanel]={openMode=openPanel}moduleMap[g.panelNameConst.legionCrossFreightRobChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossPanel]={openMode=openPanel,switchNode=g.openSwitchConst.NODE_227,
isFullScreen=true}moduleMap[g.sceneNameConst.clanBattleBossFightScene]={openMode=openScene,isNotShowSwitchLoading=true}
moduleMap[g.panelNameConst.cleanBattleBossBuyTipPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossRechargePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossBagPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossUseGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossGiftInfoPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleGainGiftRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossRankListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossRankRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossRobListPanel]={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossRobRecordPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.cleanBattleBossPVPResultPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activitySecretPassMainPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_237,isFullScreen=true}moduleMap[g.panelNameConst.activitySecretPassRechargeRewardPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activitySecretPassRechargeConfirmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.bagSoulJadePanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.soulJadeSelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeNurseSuccessPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.soulJadeWashPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeWashTips]
={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeWashDirectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulJadePreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeWashOpenItemSlotPanel]={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeSoulPowSuccessPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.soulJadeChoosePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actEightYearsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actEightYearsLuckEggBatchBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actEightYearsRechargeConfirmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actEightYearsMultiExchangePanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityFantasyTreasureMainPanel]
={openMode=openPanel,switchNode=g.openSwitchConst.NODE_244,isFullScreen=true}moduleMap[g.sceneNameConst.mainScene_TM]={
openMode=openScene,isNotShowSwitchLoading=true,isCover=true}moduleMap[g.panelNameConst.TimeMachineNotifyPanel]={openMode
=openPanel}moduleMap[g.sceneNameConst.tmArenaFightScene]={openMode=openScene}moduleMap[g.sceneNameConst.tmFriendFightScene]
={openMode=openScene}moduleMap[g.panelNameConst.actHolidayCardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinUpMaterialPanle]
={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinUpQuickPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinStrengthOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinStarUpOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinStarNewAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroSkinStarPreviwPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldNewArmPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldChangeRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeGildGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.pointVoucherPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityCounsellorxilianActMainPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityCounsellorxilianActRankDetailPanel]={openMode=openPanel}
moduleMap[g.panelNameConst.activityCounsellorxilianActBoxDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityCounsellorxilianActLinkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.activityCounsellorxilianBoxPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityCounsellorxilianFunRewardPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasureGildGoldPanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasureGildGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.treasureGildGoldGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.treasureGildGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.ployMainPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.ployBookPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.ployDetailPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.ployDetailAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.ployProgressPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.ploySelectPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagPloyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.ployProgressOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armGildGoldPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armGildGoldRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.armGildGoldGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.armGildGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armGildGoldSuitTipsPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.godArmGildGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmGildGoldGiftPanel]
={openMode=openPanel,isFullScreen=true,isFullScreen=true}moduleMap[g.panelNameConst.godArmGildGoldGiftDetailPanel]={
openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.godArmGildGoldRoutePanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.actNineYearsPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actNineYearsLoginBuyPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsLuckEggBatchBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsLuckEggPointRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsLuckEggGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsLuckEggSettlementPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsBattlePrivilegePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsBattleBoxPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsCakeTargetRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsCakeExchangePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsCakeMakePanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsCakeRankPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsCakeRewardPreviewPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsCakeFastUsePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsMemoryCardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsMemoryBookPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actNineYearsExchangeBuyPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actAllServerGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.actAllServerGiftRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.actBattlePassPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actBattlePassChoosePanel]={openMode=openPanel}
moduleMap[g.panelNameConst.actBattlePassRemindPanel]={openMode=openPanel}moduleMap[g.panelNameConst.halidomIdlePanel]={
openMode=openPanel,isFullScreen=true,switchNode=g.openSwitchConst.NODE_277}moduleMap[g.panelNameConst.halidomIdleWeekCradPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldGiftPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldGiftDetailPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldNewArmPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.brochureGildGoldChangeRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityTopAnimalRafflePanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.activityTopAnimalRaffleRewardPanel]={openMode=
openPanel}moduleMap[g.panelNameConst.activityTopAnimalRewardPanel]={openMode=openPanel}moduleMap[g.panelNameConst.activityTopAnimalRaffleAchievePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.topAnimalMainPanel]={openMode=openPanel}moduleMap[g.panelNameConst.topAnimalSkillPreviewPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.topAnimalStarOkPanel]={openMode=openPanel}moduleMap[g.panelNameConst.topAnimalPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.topAnimalFragmentPanel]={openMode=openPanel,
isFullScreen=true}moduleMap[g.panelNameConst.bagTopAnimalPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.topAnimalChoosePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.collectionTopAnimalPanel]={openMode=openPanel,isFullScreen=true}
moduleMap[g.panelNameConst.greatSealPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.greatSealMainPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.greatSealEquipPanel]={openMode=openPanel,isFullScreen=
true}moduleMap[g.panelNameConst.greatSealAdvanceOkPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.greatSealRebornRewardPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.greatSealSlotTipPanel]={openMode=openPanel}moduleMap[g.panelNameConst.bagGreatSealPanel]
={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.actTopAnimalRechargePanel]={openMode=openPanel}
moduleMap[g.panelNameConst.armIronGoldAttrPanel]={openMode=openPanel}moduleMap[g.panelNameConst.armIronGoldNewArmPanel]={
openMode=openPanel}moduleMap[g.panelNameConst.armIronGoldChangeRoutePanel]={openMode=openPanel}moduleMap[g.panelNameConst.armIronGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeIronGoldPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeIronGoldRoutePanel]
={openMode=openPanel}moduleMap[g.panelNameConst.awakeIronGoldGiftPanel]={openMode=openPanel}moduleMap[g.panelNameConst.awakeIronGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroIronGoldPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroIronGoldAttrPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroIronGoldNewHeroPanel]={openMode=openPanel}moduleMap[g.panelNameConst.heroIronGoldOkPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroIronGoldGiftPanel]={openMode=openPanel,isFullScreen=true}moduleMap[g.panelNameConst.heroIronGoldGiftDetailPanel]
={openMode=openPanel}moduleMap[g.panelNameConst.heroIronGoldChangeRoutePanel]={openMode=openPanel}end function
_initConflictData()conflictMap={}conflictMap[#conflictMap+1]={g.panelNameConst.bagArmPanel,g.panelNameConst.bagSoulPanel,
g.panelNameConst.bagItemPanel}conflictMap[#conflictMap+1]={g.panelNameConst.copyInfo,g.panelNameConst.copySweepPanel}
conflictMap[#conflictMap+1]={g.panelNameConst.copyOneKeySweepPanel,g.panelNameConst.bagGuidePanel}conflictMap[#
conflictMap+1]={g.panelNameConst.copyOneKeySweepPanel,g.panelNameConst.copyOneKeySweepConfigPanel}
moduleManagerController:regConflictMap(conflictMap)end function getCurrentSceneName(a)return moduleManagerController:getCurSceneName()
end moduleMap_TM=nil conflictMap_TM=nil function initTMData(a,b,c)if moduleMap==nil then initData()end if conflictMap==
nil then _initConflictData()end initTMModuleMap(b)_initTMConflictData(c)end function initTMModuleMap(a)if moduleMap_TM~=
nil then return true end moduleMap_TM={}for b,c in pairs(a)do moduleMap_TM[b]=c moduleMap[b]=c end end function
_initTMConflictData(a)if conflictMap_TM~=nil then return true end conflictMap_TM={}for b,c in pairs(a)do conflictMap_TM[
b]=c conflictMap[b]=c end moduleManagerController:addRegConflictMap(conflictMap_TM)end _B(_M,"uninstallTMData",2)end)_R(
"game/manager/ModuleManagerController",function(...)module(...,seeall("lib.Class"),_PS)panelManager=panelManager or
require("game.manager.PanelManager"):new()sceneManager=sceneManager or require("game.manager.SceneManager"):new()
bgMusicManager=require("game.manager.BackgroundMusicManager"):ins()_conflictMap=nil _openList=nil function
getAllPriorityInfo(a)local b=sceneManager:getAllPriorityInfo()local c=panelManager:getAllPriorityInfo()for d,e in ipairs(
c)do b[#b+1]=e end return b end function regConflictMap(a,b)a._conflictMap=a:_explainConflictMap(b)end function
addRegConflictMap(a,b)local c=a:_explainConflictMap(b)for d,e in pairs(c)do if not a._conflictMap[d]then a._conflictMap[
d]=e end end end function checkHasOpenPanel(a,b)return panelManager:checkHasOpenPanel(b)end function
_fixedTimeRefreshView(a)Logger.showTrace("----------------ModuleManagerController._fixedTimeRefreshView")panelManager:fixedTimeRefreshView()
sceneManager:fixedTimeRefreshView()end function _explainConflictMap(a,b)if b==nil then return nil end local c={}for d,e
in pairs(b)do for f,g in pairs(e)do local h=c[g]or{}for i,j in pairs(e)do if g~=j then h[#h+1]=j end end c[g]=h end end
return c end function ctor(a)super.ctor(a)a._openList={}a._conflictMap=nil regNotification(g.noteConst.FIXED_TIME_REACH,
a._fixedTimeRefreshView,a)end function openScene(a,b,c,d,e,f)local h=a:getCurSceneName()a._openList={}local function i()
if f then f()end if d~=true then panelManager:forceCloseAllPanel(h)else panelManager:hidePanel(h)end bgMusicManager:playMusic(
b,sceneManager:getCurrentScene())end a:_resetBarrageStatus(b)if not sceneManager:open(b,c,d,e,i)then panelManager:forceCloseAllPanel(
h)if h~=b then panelManager:forceCloseAllPanel(a:getCurSceneName())end local j=sceneManager:getCurrentScene()j:setVisible(
true)j:reOpen(c)end sendNotification(g.noteConst.TOP_LAYER_CHANGE)end function forceCloseAllPanelByName(a,b)b=b or a:getCurSceneName()
panelManager:forceCloseAllPanel(b)end function forceCloseAllPanel(a)panelManager:forceCloseAllPanel(a:getCurSceneName())
end function backScene(a)panelManager:forceCloseAllPanel(a:getCurSceneName())sceneManager:closeCurrentScene()
panelManager:showPanel(a:getCurSceneName())a:_recaleBgMusic()a:_resetOpenPanelFullScreenStatus()sendNotification(g.noteConst.TOP_LAYER_CHANGE)
end function getCurSceneName(a)return sceneManager:getCurrentSceneName()end function _addPanel2List(a,b,c,d)if a._pnameList[
c]then return end local e=#a._panelList+1 a._pnameList[c]=true a._panelList[e]={openFuncName=b,pname=c,data=d}if e>
MAX_PANEL_NUM then for f=1,e-MAX_PANEL_NUM do local g=a._panelList[f]if panelManager:checkHasOpenPanel(g.pname)then
panelManager:close(g.pname)end end end end function _deletePanelFromList(a,b)local c=a._pnameList[b]if c then a._pnameList[
b]=nil for d=#a._panelList,1,-1 do if a._panelList[d].pname==b then table.remove(a._panelList,d)break end end end c=#a._panelList
if c>0 then if not panelManager:checkHasOpenPanel(a._panelList[c])then local e=a._panelList[c]a[e.openFuncName](a,e.pname,
e.data)end end end function _add2OpenList(a,b)a._openList[b]=1 if a._conflictMap then local c=a._conflictMap[b]if c then
for d,e in pairs(c)do if panelManager:checkHasOpenPanel(e)then a:closePanel(e)end end end end end function
_removeFromOpenList(a,b)a._openList[b]=nil end function openPanel(a,b,c)local d=false local function e()if d then a:_resetOpenPanelFullScreenStatus()
return end d=true end a:_resetBarrageStatus(b,true)local f=panelManager:open(b,c,a:getCurSceneName(),e)if f then if
bgMusicManager:checkHasMusicByModuleName(b)then bgMusicManager:playMusic(b,f)end a:_add2OpenList(b)e()else a:_resetOpenPanelFullScreenStatus()
end local g=a:getCurSceneName()local h=panelManager:getAllPanelByCurScene(g,true)a:_resetPanelLayerStatus(h,true)end
function popupPanel(a,b,c)local d=false local function e()if d then a:_resetOpenPanelFullScreenStatus()return end d=true
end a:_resetBarrageStatus(b,true)local f=panelManager:openByPop(b,c,a:getCurSceneName(),e)if f then if bgMusicManager:checkHasMusicByModuleName(
b)then bgMusicManager:playMusic(b,f)end a:_add2OpenList(b)e()end local g=a:getCurSceneName()local h=panelManager:getAllPanelByCurScene(
g,true)a:_resetPanelLayerStatus(h,true)end function _resetPanelLayerStatus(a,b,c)if b[1]then local d=nil if c then d=b[2]
if d and d.downToSecondLayer then d:downToSecondLayer()end else d=b[1]if d and d.upToTopLayer then d:upToTopLayer()end
end end sendNotification(g.noteConst.TOP_LAYER_CHANGE)end function _resetBarrageStatus(a,b,c)barrageProxy=require(
"game.modules.barrage.BarrageProxy"):ins()if barrageProxy.useBarrage2 and(not g.moduleManager.checkCanShowBarrage(b,c))
then barrageProxy:leaveRoom()end end function _resetOpenPanelFullScreenStatus(a)Logger.showTrace(
"============check full screen------------")local b=a:getCurSceneName()local c=panelManager:getAllPanelByCurScene(b,true)
local d=false for e,f in ipairs(c)do local h=f.getName and f:getName()or""if d then local i=f:isVisible()f:setVisible(
false)if i and f.resetVisibleStatus then f:resetVisibleStatus(false)end elseif g.moduleManager.checkIsFullScreenPanel(h)
then d=true end end if d then local j=sceneManager:getCurrentScene()if j then local k=j:isVisible()j:setVisible(false)if
k then j:resetVisibleStatus(false)end end end end function _resetClosePanelFullScreenStatus(a)local b=a:getCurSceneName()
local c=panelManager:getAllPanelByCurScene(b,true)a:_resetPanelLayerStatus(c)local d=false for e,f in ipairs(c)do local
h=f.getName and f:getName()or""local i=f:isVisible()f:setVisible(true)if not i and f.resetVisibleStatus then f:resetVisibleStatus(
true)end if g.moduleManager.checkIsFullScreenPanel(h)then d=true break end end if not d then local j=sceneManager:getCurrentScene()
if j then local k=j:isVisible()j:setVisible(true)if not k then j:resetVisibleStatus(true)end end end end function
closePanel(a,b)panelManager:close(b)a:_removeFromOpenList(b)if bgMusicManager:checkHasMusicByModuleName(b)then a:_recaleBgMusic()
end a:_resetClosePanelFullScreenStatus(b)a:_checkSceneUpToTop()end function _checkSceneUpToTop(a)local b=sceneManager:getCurrentScene()
if not b then return end local c=sceneManager:getSceneNameByScene(b)local d=panelManager:getAllPanelByCurScene(c,false)
if#d<1 and b.upToTop then b:upToTop()end end function _recaleBgMusic(a)local b=a:getCurSceneName()local c=panelManager:getAllPanelByCurScene(
b)for d,e in ipairs(c)do local f=e:getName()if bgMusicManager:checkHasMusicByModuleName(f)then return bgMusicManager:playMusic(
f,e)end end bgMusicManager:playMusic(b,sceneManager:getCurrentScene())end function checkSwitchNode(a,b)if b==nil then
return true end return g.mainData.openSwitchData:isAlreadyOpen(b,true)end function getTopPanelOrSceneName(a)local b=a:getCurSceneName()
local c=panelManager:getAllPanelByCurScene(b,false)if#c>0 then return c[1]:getName()end return b end end)_R(
"game/manager/MotionManager",function(...)module(...,seeall"lib.Class",_PS)UIEffectUtil=require"ui.UIEffectUtil"_ins=nil
_B(_M,"ins",951)function setRewardMoveMotion(a,b,c,d,e,f)if type(b)=="table"then for g,h in ipairs(b)do if h then if h.stopAllActions
then h:stopAllActions()end if h.setOpacity then h:setOpacity(255)end if h.setVisible then h:setVisible(true)end end if d
then d(g,h,function()end)end end end if e then e()end end function _moveRewardMotion(a,b,c,d,e,f,g)if c then if c.stopAllActions
then c:stopAllActions()end if c.setOpacity then c:setOpacity(255)end if c.setVisible then c:setVisible(true)end end if e
then e(b,c,g or function()end)elseif g then g()end end function showItemsByStep(a,b,c,d)if type(b)=="table"then for e=1,
#b do local f=b[e]if f then if f.stopAllActions then f:stopAllActions()end if f.setOpacity then f:setOpacity(255)end if
f.setVisible then f:setVisible(true)end end end end if c then c()end end function showAndScaleToItemsByStep(a,b,c,d,e,f,
g,h,i)if type(b)=="table"then for j=1,#b do local k=b[j]if k then if k.stopAllActions then k:stopAllActions()end if k.setScale
then k:setScale(1)end if k.setOpacity then k:setOpacity(255)end if k.setVisible then k:setVisible(true)end end end end
if c then c()end end _B(_M,"tweenRightToLeft",4827,"tweenLeftToRight",4827)function popupItem(a,b,c,d,e)if b then if b.stopAllActions
then b:stopAllActions()end if b.setScale then b:setScale(1.0)end if b.setOpacity then b:setOpacity(255)end if b.setVisible
then b:setVisible(true)end end if c then c()end end function popupItem2(a,b,c,d)if type(b)=="table"then for e,f in
ipairs(b)do if d and d[e]then AudioEngine.playEffectByID(d[e])end if f then if f.stopAllActions then f:stopAllActions()
end if f.setScale then f:setScale(1)end if f.setOpacity then f:setOpacity(255)end if f.setVisible then f:setVisible(true)
end end end end if c then c()end end function closeByPop(a,b,c)if b and b.stopAllActions then b:stopAllActions()end if c
then c()end end function shakeScreen(a,b,c,d,e,f,g)if g then g()end end end)_R("game/manager/PanelManager",function()
return function(...)module(...,seeall"lib.Class",_PS)MAX_PRIORITY=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.PANELLAYER)
ACTION_DEFAULT=0 ACTION_POP=1 panelMap=nil function ctor(a)a.panelMap={}a._lastPurgeAt=0 end local function _isOpaqueFullScreenPanel(name,panel)if not name or not panel or(tolua and tolua.isnull and tolua.isnull(panel))then return false end if panel.isVisible and not panel:isVisible()then return false end if panel._rootLayout~=nil then return false end local low=string.lower(tostring(name))if string.find(low,"tips",1,true)or string.find(low,"poppanel",1,true)or string.find(low,"alert",1,true)then return false end if g and g.moduleManager and type(g.moduleManager.checkIsFullScreenPanel)=="function"then local ok,fs=pcall(g.moduleManager.checkIsFullScreenPanel,name)return ok and fs==true end return false end function _syncSceneVisibility(a)local sl=g and g.layerManager and g.layerManager.sceneLayer if not sl or(tolua and tolua.isnull and tolua.isnull(sl))then return end local hasOpaque=false for name,entry in pairs(a.panelMap or{})do if entry and _isOpaqueFullScreenPanel(name,entry.panel)then hasOpaque=true break end end if sl.setVisible then pcall(sl.setVisible,sl,not hasOpaque)end end function _purgeAfterPanelClose(a)local now=os.clock()if now-(a._lastPurgeAt or 0)<3 then return end a._lastPurgeAt=now if g and g.spineSpriteManager and type(g.spineSpriteManager.clearSpineCache)=="function"then pcall(g.spineSpriteManager.clearSpineCache,g.spineSpriteManager)end local sfc=CCSpriteFrameCache and CCSpriteFrameCache:sharedSpriteFrameCache()if sfc and sfc.removeUnusedSpriteFrames then pcall(sfc.removeUnusedSpriteFrames,sfc)end local tc=CCTextureCache and CCTextureCache:sharedTextureCache()if tc and tc.removeUnusedTextures then pcall(tc.removeUnusedTextures,tc)end end function getPanelByName(a,b)local c=a.panelMap
and a.panelMap[b]if c and c.panel and not tolua.isnull(c.panel)then return c.panel end return nil end function
getAllPriorityInfo(a)local b={}for c,d in pairs(a.panelMap or{})do local e=d and d.panel if e and not tolua.isnull(e)
then b[#b+1]=string.format("----%s====%d",tostring(e:getName()or""),tonumber(e:getTouchPriority())or 0)end end return b
end function fixedTimeRefreshView(a)local b={}for c,d in pairs(a.panelMap or{})do if d and d.panel and not tolua.isnull(
d.panel)then b[#b+1]=d.panel end end for e=1,#b do local f=b[e]if not tolua.isnull(f)and f.fixedTimeRefreshView then
pcall(f.fixedTimeRefreshView,f)end end end function openByPop(a,b,c,d,e)local f=a:_openPanel(b,c,d,e)if f==nil or tolua.isnull(
f)then return nil end f.actionType=ACTION_POP g.motionManager:popupItem(f)return f end function _openPanel(a,b,c,d,e)if
d==nil and g and g.moduleManager and g.moduleManager.getCurrentSceneName then d=g.moduleManager:getCurrentSceneName()end
if d==nil then end local f=a.panelMap[b]local h if f then h=f.panel if h~=nil and not tolua.isnull(h)then if f.sceneName
~=d then a:close(b)g.moduleManager.open(b,c)return nil end local i=tonumber(h:getTouchPriority())or(MAX_PRIORITY+1)local
j={}for k,l in pairs(a.panelMap)do j[k]=l end for m,n in pairs(j)do if n.sceneName==d and n.panel and not tolua.isnull(n.panel)
then local o=tonumber(n.panel:getTouchPriority())or(MAX_PRIORITY+1)if i>o then a:close(m)end end end h:reOpen(c)if a.panelMap[
b]and not tolua.isnull(h)then h:setVisible(true)end a:_syncSceneVisibility()return nil else a.panelMap[b]=nil end end h=require(b):new(nil,c,e)
if h==nil or tolua.isnull(h)or h._closedDuringCtor then if h~=nil and not tolua.isnull(h)and not h._isDisposed then if h._closedDuringCtor
then if h.clearRootLayout then h:clearRootLayout()end h._basePanelLayoutBg=nil h._isDisposed=true else h:dispose()end
end a.panelMap[b]=nil return nil end h._ctorCompleted=true g.layerManager.panelLayer:addChild(h)local p=a:_getMinPriority(
d)if h.setTouchPriorityForSelf then h:setTouchPriorityForSelf(p)end a.panelMap[b]={panel=h,sceneName=d}if h.showFinished
then h:showFinished()end if not a.panelMap[b]or tolua.isnull(h)then a:_syncSceneVisibility()return nil end a:_syncSceneVisibility()return h end function _getMinPriority(
a,b)local c=g.layerManager.panelLayer:getChildrenCount()local d=MAX_PRIORITY+1 if c==0 then return d end local e=false
for f,h in pairs(a.panelMap)do if h.sceneName==b and h.panel and not tolua.isnull(h.panel)then e=true local i=tonumber(h.panel:getTouchPriority())
or d if i<d then d=i end end end if e then return d-8 end return d end function checkHasOpenPanel(a,b)local c=a.panelMap
and a.panelMap[b]if c~=nil and c.panel~=nil and not tolua.isnull(c.panel)then return true end return false end function
open(a,b,c,d,e)local f=a:_openPanel(b,c,d,e)if f==nil then return nil end f.actionType=ACTION_DEFAULT return f end local
function c(a)if a==nil then return true end local b=tolua and(tolua._orig_isnull or tolua.isnull)if b then return b(a)
end return false end function closeByDefault(a,b)if b==nil or c(b)or b._pmClosing then return end b._pmClosing=true
local d=tolua.cast(b,"CCLayer")b:setTouchEnabled(false)b:setVisible(false)if not b._isDisposed then b:dispose()end if d
and not c(d)and d:getParent()then if g and g.timerManager and g.timerManager.addTimer then g.timerManager:addTimer(.001,
nil,function()if not c(d)and d:getParent()then if g and g.layerManager and g.layerManager.panelLayer and d:getParent()==
g.layerManager.panelLayer then g.layerManager.panelLayer:removeChild(d,true)else d:removeFromParentAndCleanup(true)end
end end,1)else d:removeFromParentAndCleanup(true)end end end function closeByPop(a,b)a:closeByDefault(b)end function
showPanel(a,b)local c={}for d,e in pairs(a.panelMap or{})do if e.sceneName==b then c[#c+1]=e end end for f,g in ipairs(c)
do local h=g.panel if h and not tolua.isnull(h)then if h.backPanel then h:backPanel()end if not tolua.isnull(h)and not h._isDisposed
then h:setVisible(true)h:setTouchEnabled(true)end end end a:_syncSceneVisibility()end function hidePanel(a,b)local c={}for d,e in pairs(a.panelMap
or{})do if e.sceneName==b then c[#c+1]=e end end for f,g in ipairs(c)do local h=g.panel if h and not tolua.isnull(h)then
if h.hidePanel then h:hidePanel()end if not tolua.isnull(h)and not h._isDisposed then h:setVisible(false)h:setTouchEnabled(
false)end end end a:_syncSceneVisibility()end function forceCloseAllPanel(a,b)local c={}for d,e in pairs(a.panelMap or{})do if e.sceneName==b
then c[#c+1]=e.panel a.panelMap[d]=nil end end for f=1,#c do local g=c[f]if g and not tolua.isnull(g)then a:closeByDefault(
g)end end a:_syncSceneVisibility()if#c>0 then a:_purgeAfterPanelClose()end end function getAllPanelByCurScene(a,b,c)local d={}for e,f in pairs(a.panelMap or{})do if f.sceneName==b and f.panel
and not tolua.isnull(f.panel)then d[#d+1]=f.panel end end local function g(a,b)local d=tonumber(a:getTouchPriority())or
0 local e=tonumber(b:getTouchPriority())or 0 if c then return d<e end return d>e end table.sort(d,g)return d end if not
_G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(require,"core.BaseProxy")end if _G.__ensureCrash4LoadingToTownUafGuardsV12
then pcall(_G.__ensureCrash4LoadingToTownUafGuardsV12)end function close(a,b)if b==nil or not a.panelMap then return nil
end local c=a.panelMap[b]if not c then return nil end local wasFs=_isOpaqueFullScreenPanel(b,c.panel)a.panelMap[b]=nil local d=c.panel if d==nil or tolua.isnull(d)then
a:_syncSceneVisibility()return nil end if d.actionType==ACTION_POP then a:closeByPop(d)else a:closeByDefault(d)end a:_syncSceneVisibility()if wasFs then a:_purgeAfterPanelClose()end end function closeByDefault(a,
b)if b==nil or tolua.isnull(b)then return end pcall(function()if b.setTouchEnabled then b:setTouchEnabled(false)end if b.setVisible
then b:setVisible(false)end if b.stopAllActions then b:stopAllActions()end end)if not b._isDisposed then pcall(b.dispose,
b)end if b.clearUserData and not tolua.isnull(b)then pcall(b.clearUserData,b)end if _G.__deferDestroyCCNodeV12 then _G.__deferDestroyCCNodeV12(
b)else local c=tolua.cast(b,"CCLayer")if c and not tolua.isnull(c)and c:getParent()then pcall(c.removeFromParentAndCleanup,
c,true)end end end function closeByPop(a,b)a:closeByDefault(b)end end end,true)_R("game/manager/ReconnectManager",
function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function connect(a)local b=7777 if(g.host==
"115.182.97.220")then b=8511 end local c=g.network:connect(g.host,b)print("ReconnectManager connect ",c)while(c==false)
do c=g.network:connect(g.host,b)print("ReconnectManager connect ",c)end end end)_R("game/manager/RewardListInfoManager",
function(...)module(...,seeall("lib.Class"),_PS)RewardFloatUI=_RM"uiModule.rewardFloat.RewardFloatUI"_B(_M,"new",2224)
_ins=nil _B(_M,"ins",951)nanzhu="public_icon_nanzhu"nvzhu="public_icon_nvzhu"xinxianying="public_icon_xinxianying"
function showInfo(a,b,c,d)RewardFloatUI:new(b,c,d)end end)_R("game/manager/RewardManager",function(...)module(...,seeall(
"lib.Class"),_PS)_ins=nil _B(_M,"ins",1573,"addRewardsByFixTb",2881,"addRewardByFixSingleData",3130,"addRewardByInfo",
4899)function _getFuncTb(a)if a._dealFuncTb then return a._dealFuncTb end local b={}b[g.priceTypeConst.COPPER]=function(
a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.COPPER,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addCopper(a)end b[g.priceTypeConst.GOLD]=
function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GOLD,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addGoldRecharge(a)end b[g.priceTypeConst.COPPER_LEVEL]
=function(a,b)local c=g.mainData.userdata.level if b then local d=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.COPPER,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),d,a*c),nil,true)end g.mainData.userdata:addCopper(a*c)
end b[g.priceTypeConst.PRESTIGE]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.PRESTIGE,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addPrestige(a)end
b[g.priceTypeConst.PRESTIGE_LEVEL]=function(a,b)local c=g.mainData.userdata.level if b then local d=g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.PRESTIGE,0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),d,a*c),nil,true)end g.mainData.userdata:addPrestige(
a*c)end b[g.priceTypeConst.ARENA_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ARENA_COIN,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addArenaCoin(a)
end b[g.priceTypeConst.ITEM]=function(b,c,d)if c then local e=a:getDBTable(d)["name"]g.tipsManager:showTextTips(string.format(
"%s%s%d",lang("gain"),e,b),nil)end end b[g.priceTypeConst.DESTINY_STAR]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.DESTINY_STAR,0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addDestinyStar(
a)end b[g.priceTypeConst.STONE]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.STONE,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addStone(a)end b[
g.priceTypeConst.TOWER_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.TOWER_COIN,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addTowerCoin(a)
end b[g.priceTypeConst.EXECUTION]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.EXECUTION,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a))end g.mainData.userdata:addExecution(a)end b[g.priceTypeConst.HERO_SOUL]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.HERO_SOUL,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addHeroSoul(a)end b[g.priceTypeConst.TRADE_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.TRADE_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addHeroSoul(a)end b[g.priceTypeConst.AWAKEARM_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.AWAKEARM_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addAwakeArmCoin(a)end b[g.priceTypeConst.GUILD_CONTRIBUTION]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GUILD_CONTRIBUTION,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.legionData:addGuildContribute(a)end b[g.priceTypeConst.ENERGY]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ENERGY,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addEnergy(a)end b[g.priceTypeConst.WORLDBOSS]=
function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.WORLDBOSS,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addBossCoin(a)end b[g.priceTypeConst.REBEL_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.REBEL_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addRebelCoin(a)end b[g.priceTypeConst.VIP_EXP]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.VIP_EXP,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addVipExp(a)end b[g.priceTypeConst.RECHARGE_ACCUM]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.RECHARGE_ACCUM,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end sendNotification(g.noteConst.NOTE_RECHARGE_ACCUM,{num=a})end b[g.priceTypeConst.FAME]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.FAME,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addFame(a)end b[g.priceTypeConst.PET_COIN]=
function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.PET_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addPetCoin(a)end b[g.priceTypeConst.TEAM_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.TEAM_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addWroldTeamCoin(a)end b[g.priceTypeConst.CROSS_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.CROSS_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addCrossBattleCoin(a)end b[g.priceTypeConst.LORDWAR_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.LORDWAR_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addLordwarCoin(a)end b[g.priceTypeConst.GODARM_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GODARM_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addGodArmCoin(a)end b[g.priceTypeConst.GODANIMAL_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GODANIMAL_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addGodAnimalCoin(a)end b[g.priceTypeConst.EXP]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.EXP,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.heroFormationData:addExp2MajorHero(a)end b[g.priceTypeConst.ITWM_HEAD_FRAME]
=function(a,b,c)g.mainData.userdata:addActHeadFrameId(c)end b[g.priceTypeConst.STAR_SOUL_COIN]=function(a,b)if b then
local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.STAR_SOUL_COIN,0)g.tipsManager:showTextTips(string.format(
"%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addStarSoulCoin(a)end b[g.priceTypeConst.GRAIN]=function(a,b)
if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GRAIN,0)g.tipsManager:showTextTips(string.format(
"%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addGrain(a)end b[g.priceTypeConst.HERO_LEGEND_COIN]=function(
a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.HERO_LEGEND_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addHeroLegendCoin(a)end b[g.priceTypeConst.LEGEND_BOOK_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.LEGEND_BOOK_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addLegendBookCoin(a)end b[g.priceTypeConst.LUCKY_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.LUCKY_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actHappyLotteryData:addLuckyCoin(a)end b[g.priceTypeConst.HAPPY_LOTTERY_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.HAPPY_LOTTERY_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actHappyLotteryData:addHappyLotteryCoin(a)end b[g.priceTypeConst.GOLDEN_CUP]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GOLDEN_CUP,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actHappyLotteryData:addGoldenCup(a)end b[g.priceTypeConst.COPPER_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.COPPER_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actHappyLotteryData:addCopperCup(a)end b[g.priceTypeConst.POTTERY_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.POTTERY_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actHappyLotteryData:addPotteryCup(a)end b[g.priceTypeConst.BROCHURE_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BROCHURE_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addBrochureCoin(a)end b[g.priceTypeConst.BROCHURE_POINT]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BROCHURE_POINT,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addBrochurePoint(a)end b[g.priceTypeConst.HUNT_DEER_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.HUNT_DEER_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addHuntDeerCoin(a)end b[g.priceTypeConst.SUPER_CHECK_IN_SCORE]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SUPER_CHECK_IN_SCORE,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.dayTaskData:addSuperCheckInScore(a)end b[g.priceTypeConst.BINGFU_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BINGFU_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addBingFuCoin(a)end b[g.priceTypeConst.SPIRIT_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SPIRIT_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSpiritCoin(a)end b[g.priceTypeConst.DARK_GOLD_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.DARK_GOLD_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addDarkGoldCoin(a)end b[g.priceTypeConst.SAVE_GOLD_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SAVE_GOLD_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.activitySaveGoldData:addScore(a)end b[g.priceTypeConst.SAVE_GOLD_TICKET]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SAVE_GOLD_TICKET,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.activitySaveGoldData:addTicket(a)end b[g.priceTypeConst.CLASSICWAR_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.CLASSICWAR_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addClassicWarCoin(a)end b[g.priceTypeConst.BINGSHU_YANBINGYU]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BINGSHU_YANBINGYU,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addBingshurCoin(a)end b[g.priceTypeConst.DEVIL_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.DEVIL_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addDevilCoin(a)end b[g.priceTypeConst.SOARING_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SOARING_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSoaringCoin(a)end b[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addGodAnimalExploreCoin(a)end b[g.priceTypeConst.NATIONALWAR_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.NATIONALWAR_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addNationalWarCoin(a)end b[g.priceTypeConst.UNIFY_WORLD_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.UNIFY_WORLD_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addUnifyWorldCoin(a)end b[g.priceTypeConst.SKINCOIN_PURPLE]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SKINCOIN_PURPLE,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSkincoin_purple(a)end b[g.priceTypeConst.SKINCOIN_ORANGE]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SKINCOIN_ORANGE,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSkincoin_orange(a)end b[g.priceTypeConst.SKINCOIN_RED]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SKINCOIN_RED,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSkincoin_red(a)end b[g.priceTypeConst.SKINCOIN_GOLD]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SKINCOIN_GOLD,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSkincoin_gold(a)end b[g.priceTypeConst.SKINCOIN_DARKGOLD]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SKINCOIN_DARKGOLD,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSkincoin_darkgold(a)end b[g.priceTypeConst.WEELY_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.WEELY_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actWeeklyData:addPlayScore(a)end b[g.priceTypeConst.MONTHLY_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.MONTHLY_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actMonthlyData:addPlayScore(a)end b[g.priceTypeConst.BINGO_STAR]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BINGO_STAR,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actBingoData:addStarNum(a)end b[g.priceTypeConst.BINGO_DOUBLESTAR]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BINGO_DOUBLESTAR,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actBingoData:addDoubleStarNum(a)end b[g.priceTypeConst.FIRST_RIDE_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.FIRST_RIDE_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addFirstRideCoin(a)end b[g.priceTypeConst.KING_CONTEND_SCORE]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.KING_CONTEND_SCORE,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actKingContendData:addCoin(a)end b[g.priceTypeConst.CROSS_GUILD_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.CROSS_GUILD_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addCrossGuildCoin(a)end b[g.priceTypeConst.HUNSHIXILIAN_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.HUNSHIXILIAN_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addHunshixilian_coin(a)end b[g.priceTypeConst.BEAUTY_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.BEAUTY_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actBeautyData:addPlayScore(a)end b[g.priceTypeConst.CLEANBATTLE_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.CLEANBATTLE_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.cleanBattleData:addCleanScore(a)end b[g.priceTypeConst.CROSSTECH_COIN]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.CROSSTECH_COIN,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addCrosstech_coin(a)end b[g.priceTypeConst.SECRETPASS_SCORE]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.SECRETPASS_SCORE,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addSecret_pass_score(a)end b[g.priceTypeConst.EIGHT_YEARS_SCORE]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.EIGHT_YEARS_SCORE,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addActivity_8years_score(a)end b[g.priceTypeConst.LUCKY_EGG_TICKET]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.LUCKY_EGG_TICKET,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actEightYearsData.luckEggData:addTicket(a)end b[g.priceTypeConst.EIGHT_YEARS_TICKET]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.EIGHT_YEARS_TICKET,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actEightYearsData.turnTableData:addWheelTicket(a)end b[
g.priceTypeConst.EIGHT_YEARS_EXCHANGE]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.EIGHT_YEARS_EXCHANGE,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addActivity_8years_exchange(
a)end b[g.priceTypeConst.VOUCHER_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.VOUCHER_COIN,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata.voucher_coin=g.mainData.userdata.voucher_coin
+a end b[g.priceTypeConst.TIME_MACHINE_VOUCHER_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.TIME_MACHINE_VOUCHER_COIN,0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,
true)end g.mainData.userdata.time_machine_voucher_coin=g.mainData.userdata.time_machine_voucher_coin+a end b[g.priceTypeConst.NINE_YEARS_COIN1]
=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.NINE_YEARS_COIN1,0)g.tipsManager:showTextTips(
string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actNineYearsData.year_coin=g.mainData.actNineYearsData.year_coin
+a end b[g.priceTypeConst.NINE_YEARS_COIN2]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.NINE_YEARS_COIN2,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actNineYearsData.year_ticket
=g.mainData.actNineYearsData.year_ticket+a end b[g.priceTypeConst.NINE_LUCKY_EGG_TICKET]=function(a,b)if b then local c=
g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.NINE_LUCKY_EGG_TICKET,0)g.tipsManager:showTextTips(string.format(
"%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actNineYearsData.lucky_ticket=g.mainData.actNineYearsData.lucky_ticket
+a end b[g.priceTypeConst.NINE_EDICT_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.NINE_EDICT_COIN,
0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actNineYearsData.edict_score
=g.mainData.actNineYearsData.edict_score+a end b[g.priceTypeConst.NINE_CAKE_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.NINE_CAKE_COIN,0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.actNineYearsData.personal_score
=g.mainData.actNineYearsData.personal_score+a end b[g.priceTypeConst.IRON_GOLD_COIN]=function(a,b)if b then local c=g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.IRON_GOLD_COIN,0)g.tipsManager:showTextTips(string.format("%s%s%d",lang("gain"),c,a),nil,true)end g.mainData.userdata:addIronGoldCoin(
a)end a._dealFuncTb=b return a._dealFuncTb end function getDBTable(a,b)local c=g.itemFactory:getItemTypeByTid(b)local d=
g.itemFactory:getReadMap()[c]local e=d:getRowById(b)return e end function groupRewardInfoByTb(a,b)local c="%s\n%s"local
d="%s x%d"local e=nil for f,h in ipairs(b)do local i=g.priceIconFactory:getNameByTable(h)i=string.format(d,i,a:groupNumByType(
h[1],h[3]))if e then e=string.format(c,e,i)else e=i end end return e end _B(_M,"getNumByTable",2042)function
groupNumByType(a,b,c)if b==g.priceTypeConst.PRESTIGE_LEVEL or b==g.priceTypeConst.COPPER_LEVEL then local d=g.mainData.userdata.level
return c*d end return c end function groupItemsInfoByServerTb(a,b)local c=nil local d="%s\n%s"local e="%s x%d"if b then
for f,h in pairs(b)do local i=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,tonumber(f))i=string.format(
e,i,h)if c then c=string.format(d,c,i)else c=i end end else return""end return c end end)_R(
"game/manager/RoyalCityStateManager",function(...)module(...,seeall("lib.Class"),_PS)RoyalCityConst=_RM
"royalCity.RoyalCityConst"_ins=nil _B(_M,"ins",951)function ctor(a)a:initbuildingsStageChangeFunc()regNotification(g.noteConst.NOTE_ROYAL_BUILDS_STAGE_CHANGE,
a.buildingsStageChange,a)end function initbuildingsStageChangeFunc(a)a.buildingsStageFuns={}a.buildingsStageRpFuns={}a.buildingsStageFuns[
RoyalCityConst.ROYAL_BUILDS_CONTEST]=function()a:royalCityContest()end a.buildingsStageFuns[RoyalCityConst.ROYAL_BUILDS_WORLDCHAMPION]
=function()a:royalCityWorldchampion()end a.buildingsStageRpFuns[RoyalCityConst.ROYAL_BUILDS_CONTEST]=function()a:royalCityContestRp()
end a.buildingsStageRpFuns[RoyalCityConst.ROYAL_BUILDS_WORLDCHAMPION]=function()a:royalCityWorldchampionRp()end end
function royalCityContest(a)local b=g.mainData.contestData:cruHasSupportSign()local c=g.mainData.contestData:isInGoingTime()
sendNotification(RoyalCityConst.NOTE_ROYAL_BUILD_STAGE_CHANGE_BY_ID,{id=RoyalCityConst.ROYAL_BUILDS_CONTEST,
is_support_time=b,is_going_time=c,})end function royalCityWorldchampion(a)local b=g.mainData.worldChampionData:cruHasSupportSign()
local c=g.mainData.worldChampionData:isInGoingTime()sendNotification(RoyalCityConst.NOTE_ROYAL_BUILD_STAGE_CHANGE_BY_ID,{
id=RoyalCityConst.ROYAL_BUILDS_WORLDCHAMPION,is_support_time=b,is_going_time=c,})end function royalCityWorldchampionRp(a)
local b=g.mainData.worldChampionData:checkRedPoint()return b end function royalCityContestRp(a)local b=g.mainData.contestData:checkRedPoint()
return b end function buildingsStageChange(a)local b=g.databaseManager.royalCityConfigReader:getRowById(1)["function_id"]
for c,d in pairs(b)do if a.buildingsStageFuns[d]then a.buildingsStageFuns[d]()end end a:checkRoyalCityRedP()end function
checkRoyalCityRedP(a)local b=g.databaseManager.royalCityConfigReader and g.databaseManager.royalCityConfigReader:getRowById(
1)or nil local c=(b and type(b["function_id"])=="table")and b["function_id"]or{}local d=false for e,f in pairs(c)do if a.buildingsStageRpFuns[
f]and a.buildingsStageRpFuns[f]()==true then d=true break end end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_HUANGCHENG,isShow=d})end function clearState(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_HUANGCHENG,isShow=false})end end)_R("game/manager/SceneManager",function(...)module(...,seeall(
"lib.Class"),_PS)currentScene=nil sceneMap=nil currentSceneName=nil function _softPurgeSceneMemory(a)local sl=g and g.layerManager and g.layerManager.sceneLayer if sl and not(tolua and tolua.isnull and tolua.isnull(sl))and sl.setVisible then pcall(sl.setVisible,sl,true)end local okJ,juc=pcall(require,"ui.JsonUiCache")if okJ and type(juc)=="table"and type(juc.ins)=="function"then local inst=juc:ins()if inst and type(inst.clearCache)=="function"then pcall(inst.clearCache,inst)end end if g and g.spineSpriteManager and type(g.spineSpriteManager.clearSpineCache)=="function"then pcall(g.spineSpriteManager.clearSpineCache,g.spineSpriteManager)end local sfc=CCSpriteFrameCache and CCSpriteFrameCache:sharedSpriteFrameCache()if sfc and sfc.removeUnusedSpriteFrames then pcall(sfc.removeUnusedSpriteFrames,sfc)end local tc=CCTextureCache and CCTextureCache:sharedTextureCache()if tc and tc.removeUnusedTextures then pcall(tc.removeUnusedTextures,tc)end if g and g.databaseManager and type(g.databaseManager.clearColdCache)=="function"then pcall(g.databaseManager.clearColdCache,g.databaseManager)end collectgarbage("step",200)end function new(a)local b=super.new(a)b.sceneMap={}
return b end function getAllPriorityInfo(a)local b={}for c,d in ipairs(a.sceneMap)do local e=d.scene b[#b+1]=string.format(
"----%s====%d",d.path,e:getTouchPriority())end return b end function fixedTimeRefreshView(a)for b,c in ipairs(a.sceneMap or{})
do if c and c.scene and not tolua.isnull(c.scene)and c.scene.fixedTimeRefreshView then pcall(c.scene.fixedTimeRefreshView,c.scene)end end end function open(a,b,c,d,e,f)if _isMainlineRootScene(b)then _exitTMBeforeMain()end
if a.currentSceneName==b then return false end if a:_checkIsOpened(b)then while true do local h=a.sceneMap[#a.sceneMap]
local i=h.scene if h.path~=b then table.remove(a.sceneMap,#a.sceneMap)if i~=nil and not(tolua and tolua.isnull and tolua.isnull(
i))then i:dispose()i=tolua.cast(i,"CCLayer")if i~=nil and not(tolua and tolua.isnull and tolua.isnull(i))then i:removeFromParentAndCleanup(
true)end i=nil end else a:setCurrentScene(i,h.path)a.currentScene:backScene()i:setVisible(true)i:setTouchEnabled(true)a:_softPurgeSceneMemory()
break end end return false end local prevName=a.currentSceneName a.currentSceneName=b a._isCb=false a._isEnterShown=
false local function j()a._isCb=true if a._isEnterShown then a._isEnterShown=false a:_sceneChangedCb(d)if f then f()end
a:_softPurgeSceneMemory()end end local function k()local f=require(b):new(c,j)g.layerManager.sceneLayer:addChild(
f,999)local h=nil if d~=true then h=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.SCENELAYER)else h=g.touchPriorityManager:getPriorityByType(
g.touchPriorityManager.SCENELAYER)-#a.sceneMap*4 end f:setTouchPriorityForSelf(h)a.sceneMap[#a.sceneMap+1]={path=b,scene
=f}f:enterShow(c)a._isEnterShown=true if not e or a._isCb then j()end end if not e then g.loadingManager:showSwitchLoading()
else g.loadingManager:showDataLoading()end local okK,errK=xpcall(k,__G__TRACKBACK__ or debug.traceback)if not okK then a.currentSceneName
=prevName if g.loadingManager.hideSwitchLoading then pcall(g.loadingManager.hideSwitchLoading,g.loadingManager)end if g.loadingManager.hideDataLoading
then pcall(g.loadingManager.hideDataLoading,g.loadingManager)end error(errK)end return true end function
getSceneNameByScene(a,b)for c,d in ipairs(a.sceneMap)do if d.scene==b then return d.path end end return""end function
_sceneChangedCb(a,b)if b~=true then a:disposeCurrentScene()else a:hideCurrentScene()end local c=a.sceneMap[#a.sceneMap]a:setCurrentScene(
c.scene,c.path)end function _checkIsOpened(a,b)for c,d in ipairs(a.sceneMap)do if d.path==b then return true end end
return false end function setCurrentScene(a,b,c)a.currentScene=b a.currentSceneName=c end function getCurrentScene(a)
return a.currentScene end function getCurrentSceneName(a)return a.currentSceneName end function hideCurrentScene(a)if a.currentScene
then a.currentScene:hideScene()a.currentScene:setVisible(false)a.currentScene:setTouchEnabled(false)end end function
closeCurrentScene(a)local nextEntry=(#a.sceneMap>1)and a.sceneMap[#a.sceneMap-1]or nil if nextEntry and
_isMainlineRootScene(nextEntry.path)then _exitTMBeforeMain()end a:disposeCurrentScene()if#a.sceneMap>0 then local b=a.sceneMap[
#a.sceneMap]if _isMainlineRootScene(b.path)then _exitTMBeforeMain()end a:setCurrentScene(b.scene,b.path)b.scene:setVisible(
true)b.scene:setTouchEnabled(true)a.currentScene:backScene()a:_softPurgeSceneMemory()else local fb=(g.isTM and g.sceneNameConst_TM and g.sceneNameConst_TM.mainScene)or(g.sceneNameConst and g.sceneNameConst.mainScene)if fb then a:open(fb)else Logger.showFatal("已经没有可显示的scene，设计出错啦，终于见底了吧！！！")end end
end function disposeCurrentScene(a)if a.currentScene~=nil then for b=#a.sceneMap,1,-1 do if a.currentScene==a.sceneMap[b].scene
then table.remove(a.sceneMap,b)end end if not(tolua and tolua.isnull and tolua.isnull(a.currentScene))then a.currentScene:dispose()
end local c=tolua.cast(a.currentScene,"CCLayer")if c~=nil and not(tolua and tolua.isnull and tolua.isnull(c))then c:removeFromParentAndCleanup(
true)end a.currentScene=nil end end end)_R("game/manager/ShareManager",function(...)module(...,seeall("lib.Class"),_PS)
_ins=nil _B(_M,"ins",951)function share(a,b,c)local d=a:_getContent(b)g.SDKUtil.share(d,c)end function _getContent(a,b)
local c={}c.gameName=lang("translate_665")c.imagePath=CCFileUtils:sharedFileUtils():fullPathForFilename(
"platformRes/share/t_1.jpg")c.link="http://www.baidu.com"if g.config.currentOS==g.config.TargetIOS then c.link=
"https://itunes.apple.com/vn/app/omg-3q/id1238026766"elseif g.config.currentOS==g.config.TargetAndroid then c.link=
"https://play.google.com/store/apps/details?id=com.gs2.omg"end c.title=lang("translate_665")c.description=lang(
"translate_665")c.channel="0"c.imageURL="http://image-omg3q.g6.zing.vn/web/sg2/facebook/sharefb2.png"c.icon=
"http://image-omg3q.g6.zing.vn/web/sg2/facebook/sharefb2.png"if g.config.currentOS==g.config.TargetIOS then c.type="1"
end if b==g.shareConst.SHARE_TYPE_TAOYUAN then end return c end end)_R("game/manager/ShopManager",function(...)module(
...,seeall("lib.Class"),_PS)dbShopConfig=nil isQuickBuyConfirm=nil _ins=nil _B(_M,"ins",951,"new",2893)function ctor(a,
...)super.ctor(a,...)a.isQuickBuyConfirm=true a.dbShopConfig=g.databaseManager.shopConfigReader:getAllShopConfig()if a.dbShopConfig
and a.dbShopConfig[9]==nil and a.dbShopConfig[10]then local w={}for k,v in pairs(a.dbShopConfig[10])do w[k]=v end w.id=9
w.sort_id=nil w.function_node_id=nil w.use_ware="world_boss_ware"w.effect="shangpinTX_gongxun"a.dbShopConfig[9]=w end a.dbShopItemReader
={}a.shopPanels={}a.shopBuyPanel={}a.dbShopItemReader[g.shopConst.SHOP_TYPE_STERY]=g.databaseManager.shopWareSteryReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_ARENA]=g.databaseManager.shopWareArenaReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_SOUL]
=g.databaseManager.shopSoulWareReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_TOWER]=g.databaseManager.shopWareTowerReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_GOLD]=g.databaseManager.shopWareGoldReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_CLAN]
=g.databaseManager.shopWareClanReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_WORLDBOSS]=g.databaseManager.shopWareWorldBossReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_AWAKE]=g.databaseManager.shopWareAwakeReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_RENOWN]
=g.databaseManager.shopWareRenownReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_PET]=g.databaseManager.shopWarePetReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_HONOUR]=g.databaseManager.shopWareHonourReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_SOLO]
=g.databaseManager.shopWareSoloReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_CROSSBATTLE]=g.databaseManager.shopWareCrossBattleReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_GOD]=g.databaseManager.shopWareGodReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_GOD_ANIMAL]
=g.databaseManager.shopWareGodAnimalReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_HERO_LEGEND]=g.databaseManager.shopWareHeroLegendReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_BROCHURE]=g.databaseManager.shopWareBrochureReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_GEM]
=g.databaseManager.shopWareGemReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_BINGFU]=g.databaseManager.shopWareBingFuReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_CLASSICSWAR]=g.databaseManager.militaryExploitsWareReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_DEVILCOPY]
=g.databaseManager.devilCopyWareReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_SOARINGCOPY]=g.databaseManager.soaringCopyWareReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_NATIONALWAR]=g.databaseManager.nationalWarWareReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_EXCHANGE]
=g.databaseManager.shopExchangeReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_UNIFYWORLD]=g.databaseManager.shopWareUnifyWorldReader
a.dbShopItemReader[g.shopConst.SHOP_TYPE_FIRSTRIDE]=g.databaseManager.shopWareFirstRideReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER]
=g.databaseManager.shopCrossServerWareClanReader a.dbShopItemReader[g.shopConst.SHOP_TYPE_IRON_GOLD]=g.databaseManager.shopWareIronGoldReader
a.shopPanels[g.shopConst.SHOP_TYPE_STERY]=g.panelNameConst.steryShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_ARENA]=g.panelNameConst.arenaShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_SOUL]=g.panelNameConst.soulShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_TOWER]=g.panelNameConst.towerShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_GOLD]=g.panelNameConst.goldShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_CLAN]=g.panelNameConst.clanShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_WORLDBOSS]=g.panelNameConst.worldBossShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_AWAKE]
=g.panelNameConst.awakeShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_RENOWN]=g.panelNameConst.renownShopPanel a.shopPanels[
g.shopConst.SHOP_TYPE_PET]=g.panelNameConst.petShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_HONOUR]=g.panelNameConst.honourShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_SOLO]=g.panelNameConst.soloShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_CROSSBATTLE]=
g.panelNameConst.crossBattleShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_GOD]=g.panelNameConst.godShopPanel a.shopPanels[
g.shopConst.SHOP_TYPE_GOD_ANIMAL]=g.panelNameConst.godAnimalShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_HERO_LEGEND]=g.panelNameConst.heroLegendShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_BROCHURE]=g.panelNameConst.brochureShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_GEM]=
g.panelNameConst.gemShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_BINGFU]=g.panelNameConst.bingFuShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_CLASSICSWAR]
=g.panelNameConst.classicsWarShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_DEVILCOPY]=g.panelNameConst.devilCopyShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_SOARINGCOPY]=g.panelNameConst.soaringCopyShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_NATIONALWAR]
=g.panelNameConst.nationalWarShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_EXCHANGE]=g.panelNameConst.exchangeShopPanel a.shopPanels[
g.shopConst.SHOP_TYPE_UNIFYWORLD]=g.panelNameConst.unifyWorldShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_FIRSTRIDE]=g.panelNameConst.firstRideShopPanel
a.shopPanels[g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER]=g.panelNameConst.clanCrossServerShopPanel a.shopPanels[g.shopConst.SHOP_TYPE_IRON_GOLD]
=g.panelNameConst.ironGoldShopPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_STERY]=g.panelNameConst.steryShopBuyPanel a.shopBuyPanel[
g.shopConst.SHOP_TYPE_ARENA]=g.panelNameConst.arenaShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_SOUL]=g.panelNameConst.soulShopBuyPanel
a.shopBuyPanel[g.shopConst.SHOP_TYPE_TOWER]=g.panelNameConst.towerShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_GOLD]
=g.panelNameConst.goldShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_CLAN]=g.panelNameConst.clanShopBuyPanel a.shopBuyPanel[
g.shopConst.SHOP_TYPE_WORLDBOSS]=g.panelNameConst.worldBossShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_AWAKE]=g.panelNameConst.awakeShopBuyPanel
a.shopBuyPanel[g.shopConst.SHOP_TYPE_RENOWN]=g.panelNameConst.renownShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_PET]
=g.panelNameConst.petShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_HONOUR]=g.panelNameConst.honourShopBuyPanel a.shopBuyPanel[
g.shopConst.SHOP_TYPE_SOLO]=g.panelNameConst.soloShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_CROSSBATTLE]=g.panelNameConst.crossBattleShopBuyPanel
a.shopBuyPanel[g.shopConst.SHOP_TYPE_GOD]=g.panelNameConst.godShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_GOD_ANIMAL]
=g.panelNameConst.godAnimalShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_HERO_LEGEND]=g.panelNameConst.heroLegendShopBuyPanel
a.shopBuyPanel[g.shopConst.SHOP_TYPE_BROCHURE]=g.panelNameConst.brochureShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_GEM]
=g.panelNameConst.gemShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_BINGFU]=g.panelNameConst.bingFuShopBuyPanel a.shopBuyPanel[
g.shopConst.SHOP_TYPE_CLASSICSWAR]=g.panelNameConst.classicsWarShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_DEVILCOPY]
=g.panelNameConst.devilCopyShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_SOARINGCOPY]=g.panelNameConst.soaringCopyShopBuyPanel
a.shopBuyPanel[g.shopConst.SHOP_TYPE_NATIONALWAR]=g.panelNameConst.nationalWarShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_EXCHANGE]
=g.panelNameConst.exchangeShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_UNIFYWORLD]=g.panelNameConst.unifyWorldShopBuyPanel
a.shopBuyPanel[g.shopConst.SHOP_TYPE_FIRSTRIDE]=g.panelNameConst.firstRideShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER]
=g.panelNameConst.clanCrossServerShopBuyPanel a.shopBuyPanel[g.shopConst.SHOP_TYPE_IRON_GOLD]=g.panelNameConst.ironGoldShopBuyPanel
end function findDBShopConfigById(a,b)return a.dbShopConfig[b]end _B(_M,"findDBShopItem",4676,"getDBShopItems",3117)
function openShopById(a,b)local c=a:findDBShopConfigById(b)if c==nil then b=g.shopConst.SHOP_TYPE_GOLD c=a:findDBShopConfigById(
b)end if c.function_node_id and c.function_node_id~=156 then if not g.mainData.openSwitchData:isAlreadyOpen(c.function_node_id,
true)then return false end end if c.shop_type==g.shopConst.SHOP_TYPE_2 then g.linkTargetManager:linkById(c.shop_link_target_id)
else g.moduleManager.open(a.shopPanels[b],nil,true)end return true end function checkAppleReview(a,b)if g.SDKUtil.getAppleReviewState()
and b==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then return false end return true end function getShopEnterData(a)local b
={}for c,d in pairs(a.dbShopConfig)do if d.sort_id and a:checkAppleReview(c)then table.insert(b,d)end end table.sort(b,
function(a,b)if a.sort_id~=b.sort_id then return a.sort_id<b.sort_id end end)return b end function getShopRes(a,b)if b==
g.shopConst.SHOP_TYPE_ARENA then return g.priceTypeConst.ARENA_COIN elseif b==g.shopConst.SHOP_TYPE_SOUL then return g.priceTypeConst.HERO_SOUL
elseif b==g.shopConst.SHOP_TYPE_CLAN then return g.priceTypeConst.GUILD_CONTRIBUTION elseif b==g.shopConst.SHOP_TYPE_TOWER
then return g.priceTypeConst.TOWER_COIN elseif b==g.shopConst.SHOP_TYPE_GOLD then return g.priceTypeConst.EXECUTION
elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then return g.priceTypeConst.REBEL_COIN elseif b==g.shopConst.SHOP_TYPE_AWAKE
then return g.priceTypeConst.REBEL_COIN elseif b==g.shopConst.SHOP_TYPE_STERY then return g.priceTypeConst.HERO_SOUL
elseif b==g.shopConst.SHOP_TYPE_RENOWN then return g.priceTypeConst.FAME elseif b==g.shopConst.SHOP_TYPE_PET then return
g.priceTypeConst.PET_COIN elseif b==g.shopConst.SHOP_TYPE_HONOUR then return g.priceTypeConst.TEAM_COIN elseif b==g.shopConst.SHOP_TYPE_SOLO
then return g.priceTypeConst.LORDWAR_COIN elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then return g.priceTypeConst.CROSS_COIN
elseif b==g.shopConst.SHOP_TYPE_GOD then return g.priceTypeConst.GODARM_COIN elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL
then return g.priceTypeConst.GODANIMAL_COIN elseif b==g.shopConst.SHOP_TYPE_HERO_LEGEND then return g.priceTypeConst.HERO_LEGEND_COIN
elseif b==g.shopConst.SHOP_TYPE_BROCHURE then return g.priceTypeConst.BROCHURE_COIN elseif b==g.shopConst.SHOP_TYPE_GEM
then return g.priceTypeConst.HUNT_DEER_COIN elseif b==g.shopConst.SHOP_TYPE_BINGFU then return g.priceTypeConst.BINGFU_COIN
elseif b==g.shopConst.SHOP_TYPE_DEVILCOPY then return g.priceTypeConst.DEVIL_COIN elseif b==g.shopConst.SHOP_TYPE_NATIONALWAR
then return g.priceTypeConst.DEVIL_COIN elseif b==g.shopConst.SHOP_TYPE_FIRSTRIDE then return g.priceTypeConst.DEVIL_COIN
elseif b==g.shopConst.SHOP_TYPE_SOARINGCOPY then return g.priceTypeConst.FIRST_RIDE_COIN end end end)_R(
"game/manager/SpendManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",1573,
"checkHasGoldTypeByFixTb",4944,"checkIsEnoughByFixTb",4319,"checkIsEnoughByFixSingleData",2696)function
checkIsEnoughByInfo(a,b,c,d)local e=false local f=g.mainData.userdata.level local h=0 local i=g.priceIconFactory:getPriceNameByTypeAndID(
b)if b==g.priceTypeConst.COPPER then h=g.mainData.userdata:getCopper()elseif b==g.priceTypeConst.GOLD then h=g.mainData.userdata:getGoldRecharge()
elseif b==g.priceTypeConst.COPPER_LEVEL then h=g.mainData.userdata:getCopper()c=c*f elseif b==g.priceTypeConst.PRESTIGE
then h=g.mainData.userdata:getPrestige()elseif b==g.priceTypeConst.PRESTIGE_LEVEL then h=g.mainData.userdata:getPrestige()
c=c*f elseif b==g.priceTypeConst.ARENA_COIN then h=g.mainData.userdata:getArenaCoin()elseif b==g.priceTypeConst.EXECUTION
then h=g.mainData.userdata:getExecution()elseif b==g.priceTypeConst.DESTINY_STAR then h=g.mainData.userdata:getDestinyStar()
elseif b==g.priceTypeConst.STONE then h=g.mainData.userdata:getStone()elseif b==g.priceTypeConst.TOWER_COIN then h=g.mainData.userdata:getTowerCoin()
elseif b==g.priceTypeConst.HERO_SOUL then h=g.mainData.userdata:getHeroSoul()elseif b==g.priceTypeConst.TRADE_COIN then
h=g.mainData.userdata:getBusinessCoin()elseif b==g.priceTypeConst.AWAKEARM_COIN then h=g.mainData.userdata:getAwakeArmCoin()
elseif b==g.priceTypeConst.GUILD_CONTRIBUTION then h=g.mainData.legionData:getGuildContribute()elseif b==g.priceTypeConst.ENERGY
then h=g.mainData.userdata:getEnergy()elseif b==g.priceTypeConst.WORLDBOSS then h=g.mainData.userdata:getBossCoin()
elseif b==g.priceTypeConst.REBEL_COIN then h=g.mainData.userdata:getRebelCoin()elseif b==g.priceTypeConst.VIP_EXP then h
=g.mainData.userdata:getVipExp()elseif b==g.priceTypeConst.RECHARGE_ACCUM then h=g.mainData.userdata.gold_recharge_accum_all
elseif b==g.priceTypeConst.FAME then h=g.mainData.userdata:getFame()elseif b==g.priceTypeConst.PET_COIN then h=g.mainData.userdata:getPetCoin()
elseif b==g.priceTypeConst.TEAM_COIN then h=g.mainData.userdata:getWroldTeamCoin()elseif b==g.priceTypeConst.CROSS_COIN
then h=g.mainData.userdata:getCrossBattleCoin()elseif b==g.priceTypeConst.LORDWAR_COIN then h=g.mainData.userdata:getLordwarCoin()
elseif b==g.priceTypeConst.GODARM_COIN then h=g.mainData.userdata:getGodArmCoin()elseif b==g.priceTypeConst.GODANIMAL_COIN
then h=g.mainData.userdata:getGodAnimalCoin()elseif b==g.priceTypeConst.STAR_SOUL_COIN then h=g.mainData.userdata:getStarSoulCoin()
elseif b==g.priceTypeConst.GRAIN then h=g.mainData.userdata:getGrain()elseif b==g.priceTypeConst.HERO_LEGEND_COIN then h
=g.mainData.userdata:getHeroLegendCoin()elseif b==g.priceTypeConst.LEGEND_BOOK_COIN then h=g.mainData.userdata:getLegendBookCoin()
elseif b==g.priceTypeConst.LUCKY_COIN then h=g.mainData.actHappyLotteryData:getLuckyCoin()elseif b==g.priceTypeConst.HAPPY_LOTTERY_COIN
then h=g.mainData.actHappyLotteryData:getHappyLotteryCoin()elseif b==g.priceTypeConst.GOLDEN_CUP then h=g.mainData.actHappyLotteryData:getGoldenCup()
elseif b==g.priceTypeConst.COPPER_COIN then h=g.mainData.actHappyLotteryData:getCopperCup()elseif b==g.priceTypeConst.POTTERY_COIN
then h=g.mainData.actHappyLotteryData:getPotteryCup()elseif b==g.priceTypeConst.BROCHURE_COIN then h=g.mainData.userdata:getBrochureCoin()
elseif b==g.priceTypeConst.BROCHURE_POINT then h=g.mainData.userdata:getBrochurePoint()elseif b==g.priceTypeConst.HUNT_DEER_COIN
then h=g.mainData.userdata:getHuntDeerCoin()elseif b==g.priceTypeConst.BINGFU_COIN then h=g.mainData.userdata:getBingFuCoin()
elseif b==g.priceTypeConst.TK_CEREMONY_EXP then h=g.mainData.activityTKCeremonyData:getActExp()elseif b==g.priceTypeConst.SPIRIT_COIN
then h=g.mainData.userdata:getSpiritCoin()elseif b==g.priceTypeConst.DARK_GOLD_COIN then h=g.mainData.userdata:getDarkGoldCoin()
elseif b==g.priceTypeConst.SAVE_GOLD_COIN then h=g.mainData.activitySaveGoldData:getScore()elseif b==g.priceTypeConst.SAVE_GOLD_TICKET
then h=g.mainData.activitySaveGoldData:getTicket()elseif b==g.priceTypeConst.CLASSICWAR_COIN then h=g.mainData.userdata:getClassicWarCoin()
elseif b==g.priceTypeConst.BINGSHU_YANBINGYU then h=g.mainData.userdata:getBingshurCoin()elseif b==g.priceTypeConst.DEVIL_COIN
then h=g.mainData.userdata:getDevilCoin()elseif b==g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN then h=g.mainData.userdata:getGodAnimalExploreCoin()
elseif b==g.priceTypeConst.NATIONALWAR_COIN then h=g.mainData.userdata:getNationalWarCoin()elseif b==g.priceTypeConst.UNIFY_WORLD_COIN
then h=g.mainData.userdata:getUnifyWorldCoin()elseif b==g.priceTypeConst.FIRST_RIDE_COIN then h=g.mainData.userdata:getFirstRideCoin()
elseif b==g.priceTypeConst.SKINCOIN_PURPLE then h=g.mainData.userdata:getSkincoin_purplen()elseif b==g.priceTypeConst.SKINCOIN_ORANGE
then h=g.mainData.userdata:getSkincoin_orange()elseif b==g.priceTypeConst.SKINCOIN_RED then h=g.mainData.userdata:getSkincoin_red()
elseif b==g.priceTypeConst.SKINCOIN_GOLD then h=g.mainData.userdata:getSkincoin_gold()elseif b==g.priceTypeConst.SKINCOIN_DARKGOLD
then h=g.mainData.userdata:getSkincoin_darkgold()elseif b==g.priceTypeConst.WEELY_COIN then h=g.mainData.actWeeklyData:getPlayScore()
elseif b==g.priceTypeConst.MONTHLY_COIN then h=g.mainData.actMonthlyData:getPlayScore()elseif b==g.priceTypeConst.BINGO_STAR
then h=g.mainData.actBingoData:getStarNum()elseif b==g.priceTypeConst.BINGO_DOUBLESTAR then h=g.mainData.actBingoData:getDoubleStarNum()
elseif b==g.priceTypeConst.SOARING_COIN then h=g.mainData.userdata:getSoaringCoin()elseif b==g.priceTypeConst.RARE_TREASURE_COIN
then h=g.mainData.actRareTreasureData:getCoin()elseif b==g.priceTypeConst.KING_CONTEND_SCORE then h=g.mainData.actKingContendData:getCoin()
elseif b==g.priceTypeConst.QUSHUIYAN_SCORE then h=g.mainData.userdata:getQushuiyanCoin()elseif b==g.priceTypeConst.CROSS_GUILD_COIN
then h=g.mainData.userdata:getCrossGuildCoin()elseif b==g.priceTypeConst.VOUCHER_COIN then h=g.mainData.userdata:getVoucherCoin()
elseif b==g.priceTypeConst.HUNSHIXILIAN_COIN then h=g.mainData.userdata:getHunshixilian_coin()elseif b==g.priceTypeConst.BEAUTY_COIN
then h=g.mainData.actBeautyData:getPlayScore()elseif b==g.priceTypeConst.CLEANBATTLE_COIN then h=g.mainData.cleanBattleData:getCleanScore()
elseif b==g.priceTypeConst.CROSSTECH_COIN then h=g.mainData.userdata:getCrossTech()elseif b==g.priceTypeConst.SECRETPASS_SCORE
then h=g.mainData.userdata:getSecret_pass_score()elseif b==g.priceTypeConst.EIGHT_YEARS_SCORE then h=g.mainData.userdata:getActivity_8years_score()
elseif b==g.priceTypeConst.LUCKY_EGG_TICKET then h=g.mainData.actEightYearsData.luckEggData:getTicket()elseif b==g.priceTypeConst.EIGHT_YEARS_TICKET
then h=g.mainData.actEightYearsData.turnTableData:getWheelTicket()elseif b==g.priceTypeConst.EIGHT_YEARS_EXCHANGE then h
=g.mainData.userdata:getActivity_8years_exchange()elseif b==g.priceTypeConst.TIME_MACHINE_VOUCHER_COIN then h=g.mainData.userdata.time_machine_voucher_coin
elseif b==g.priceTypeConst.NINE_YEARS_COIN1 then h=g.mainData.actNineYearsData.year_coin elseif b==g.priceTypeConst.NINE_YEARS_COIN2
then h=g.mainData.actNineYearsData.year_ticket elseif b==g.priceTypeConst.NINE_LUCKY_EGG_TICKET then h=g.mainData.actNineYearsData.lucky_ticket
elseif b==g.priceTypeConst.NINE_EDICT_COIN then h=g.mainData.actNineYearsData.edict_score elseif b==g.priceTypeConst.NINE_CAKE_COIN
then h=g.mainData.actNineYearsData.personal_score elseif b==g.priceTypeConst.IRON_GOLD_COIN then h=g.mainData.userdata:getIronGoldCoin()
else Logger.showFatal("SpendManager.checkIsEnoughByInfo没有实现的类型"..b)end h=h or 0 if h>=c then e=true else if d==true then
if b==g.priceTypeConst.GOLD or b==g.priceTypeConst.GOLD_BIND then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{
tip1=lang("shen_3"),tip2=lang("shen_4")})elseif b==g.priceTypeConst.EXECUTION then g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{
id=g.priceTypeConst.EXECUTION_REITEM})elseif b==g.priceTypeConst.ENERGY then g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{
id=g.priceTypeConst.ENERGY_ITEM})else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=b})end end
end return e,h,c end _B(_M,"spendByFixTb",3234)function spendByFixSingleData(a,b)a:spendByInfo(b[1],b[2])end _B(_M,
"spendByInfo",4229)function _getFuncTb(a)if a._dealFuncTb then return a._dealFuncTb end local b={}b[g.priceTypeConst.COPPER]
=function(a)g.mainData.userdata:delCopper(a)end b[g.priceTypeConst.GOLD]=function(a)g.mainData.userdata:delGoldRecharge(
a)end b[g.priceTypeConst.COPPER_LEVEL]=function(a)local b=g.mainData.userdata.level g.mainData.userdata:delCopper(a*b)
end b[g.priceTypeConst.PRESTIGE]=function(a)g.mainData.userdata:delPrestige(a)end b[g.priceTypeConst.PRESTIGE_LEVEL]=
function(a)local b=g.mainData.userdata.level g.mainData.userdata:delPrestige(a*b)end b[g.priceTypeConst.ARENA_COIN]=
function(a)g.mainData.userdata:delArenaCoin(a)end b[g.priceTypeConst.ACTION]=function(a)g.mainData.userdata:delExecution(
a)end b[g.priceTypeConst.DESTINY_STAR]=function(a)g.mainData.userdata:delDestinyStar(a)end b[g.priceTypeConst.STONE]=
function(a)g.mainData.userdata:delStone(a)end b[g.priceTypeConst.TOWER_COIN]=function(a)g.mainData.userdata:delTowerCoin(
a)end b[g.priceTypeConst.HERO_SOUL]=function(a)g.mainData.userdata:delHeroSoul(a)end b[g.priceTypeConst.TRADE_COIN]=
function(a)g.mainData.userdata:delBusinessCoin(a)end b[g.priceTypeConst.AWAKEARM_COIN]=function(a)g.mainData.userdata:delAwakeArmCoin(
a)end b[g.priceTypeConst.GUILD_CONTRIBUTION]=function(a)g.mainData.legionData:delGuildContributel(a)end b[g.priceTypeConst.ENERGY]
=function(a)g.mainData.userdata:delEnergy(a)end b[g.priceTypeConst.WORLDBOSS]=function(a)g.mainData.userdata:delBossCoin(
a)end b[g.priceTypeConst.REBEL_COIN]=function(a)g.mainData.userdata:delRebelCoin(a)end b[g.priceTypeConst.VIP_EXP]=
function(a)g.mainData.userdata:delVipExp(a)end b[g.priceTypeConst.RECHARGE_ACCUM]=function(a)g.mainData.userdata.gold_recharge_accum_all
=g.mainData.userdata.gold_recharge_accum_all-a end b[g.priceTypeConst.FAME]=function(a)g.mainData.userdata:delFame(a)end
b[g.priceTypeConst.PET_COIN]=function(a)g.mainData.userdata:delPetCoin(a)end b[g.priceTypeConst.TEAM_COIN]=function(a)g.mainData.userdata:delWroldTeamCoin(
a)end b[g.priceTypeConst.CROSS_COIN]=function(a)g.mainData.userdata:delCrossBattleCoin(a)end b[g.priceTypeConst.LORDWAR_COIN]
=function(a)g.mainData.userdata:delLordwarCoin(a)end b[g.priceTypeConst.GODARM_COIN]=function(a)g.mainData.userdata:delGodArmCoin(
a)end b[g.priceTypeConst.GODANIMAL_COIN]=function(a)g.mainData.userdata:delGodAnimalCoin(a)end b[g.priceTypeConst.STAR_SOUL_COIN]
=function(a)g.mainData.userdata:delStarSoulCoin(a)end b[g.priceTypeConst.GRAIN]=function(a)g.mainData.userdata:delGrain(
a)end b[g.priceTypeConst.HERO_LEGEND_COIN]=function(a)g.mainData.userdata:delHeroLegendCoin(a)end b[g.priceTypeConst.LEGEND_BOOK_COIN]
=function(a)g.mainData.userdata:delLegendBookCoin(a)end b[g.priceTypeConst.BROCHURE_COIN]=function(a)g.mainData.userdata:delBrochureCoin(
a)end b[g.priceTypeConst.BINGFU_COIN]=function(a)g.mainData.userdata:delBingFuCoin(a)end b[g.priceTypeConst.BROCHURE_POINT]
=function(a)g.mainData.userdata:delBrochurePoint(a)end b[g.priceTypeConst.HUNT_DEER_COIN]=function(a)g.mainData.userdata:delHuntDeerCoin(
a)end b[g.priceTypeConst.DARK_GOLD_COIN]=function(a)g.mainData.userdata:delDarkGoldCoin(a)end b[g.priceTypeConst.SAVE_GOLD_COIN]
=function(a)g.mainData.activitySaveGoldData:delScore(a)end b[g.priceTypeConst.SAVE_GOLD_TICKET]=function(a)g.mainData.activitySaveGoldData:delTicket(
a)end b[g.priceTypeConst.CLASSICWAR_COIN]=function(a)g.mainData.userdata:delClassicWarCoin(a)end b[g.priceTypeConst.BINGSHU_YANBINGYU]
=function(a)g.mainData.userdata:delBingshurCoin(a)end b[g.priceTypeConst.DEVIL_COIN]=function(a)g.mainData.userdata:delDevilCoin(
a)end b[g.priceTypeConst.SOARING_COIN]=function(a)g.mainData.userdata:delSoaringCoin(a)end b[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]
=function(a)g.mainData.userdata:delGodAnimalExploreCoin(a)end b[g.priceTypeConst.NATIONALWAR_COIN]=function(a)g.mainData.userdata:delNationalWarCoin(
a)end b[g.priceTypeConst.UNIFY_WORLD_COIN]=function(a)g.mainData.userdata:delUnifyWorldCoin(a)end b[g.priceTypeConst.FIRST_RIDE_COIN]
=function(a)g.mainData.userdata:delFirstRideCoin(a)end b[g.priceTypeConst.SKINCOIN_PURPLE]=function(a)g.mainData.userdata:delSkincoin_purple(
a)end b[g.priceTypeConst.SKINCOIN_ORANGE]=function(a)g.mainData.userdata:delSkincoin_orange(a)end b[g.priceTypeConst.SKINCOIN_RED]
=function(a)g.mainData.userdata:delSkincoin_red(a)end b[g.priceTypeConst.SKINCOIN_GOLD]=function(a)g.mainData.userdata:delSkincoin_gold(
a)end b[g.priceTypeConst.SKINCOIN_DARKGOLD]=function(a)g.mainData.userdata:delSkincoin_darkgold(a)end b[g.priceTypeConst.QUSHUIYAN_SCORE]
=function(a)g.mainData.userdata:delQushuiyan_gold(a)end b[g.priceTypeConst.CROSS_GUILD_COIN]=function(a)g.mainData.userdata:delCrossGuildCoin(
a)end b[g.priceTypeConst.VOUCHER_COIN]=function(a)g.mainData.userdata:delVoucherCoin(a)end b[g.priceTypeConst.HUNSHIXILIAN_COIN]
=function(a)g.mainData.userdata:delHunshixilian_coin(a)end b[g.priceTypeConst.EIGHT_YEARS_SCORE]=function(a)g.mainData.userdata:delActivity_8years_score(
a)end b[g.priceTypeConst.EIGHT_YEARS_EXCHANGE]=function(a)g.mainData.userdata:delActivity_8years_exchange(a)end b[g.priceTypeConst.TIME_MACHINE_VOUCHER_COIN]
=function(a)g.mainData.userdata:delTimeMachineVoucherCoin(a)end b[g.priceTypeConst.NINE_YEARS_COIN1]=function(a)g.mainData.actNineYearsData:del9YearCoin(
a)end b[g.priceTypeConst.NINE_YEARS_COIN2]=function(a)g.mainData.actNineYearsData:del9YearTicket(a)end b[g.priceTypeConst.NINE_LUCKY_EGG_TICKET]
=function(a)g.mainData.actNineYearsData:delLuckyTicket(a)end b[g.priceTypeConst.NINE_EDICT_COIN]=function(a)g.mainData.actNineYearsData:delEdictScore(
a)end b[g.priceTypeConst.NINE_CAKE_COIN]=function(a)g.mainData.actNineYearsData:delCakeCoin(a)end b[g.priceTypeConst.IRON_GOLD_COIN]
=function(a)g.mainData.userdata:delIronGoldCoin(a)end a._dealFuncTb=b return a._dealFuncTb end _B(_M,
"checkItemIsEnoughByFixTb",4320,"checkItemIsEnoughByFixSingleData",2697)function checkItemIsEnoughByInfo(a,b,c,d)local e
=false local f=g.mainData.bagData:getNumByTempId(b)if f>=c then e=true else if d==true then local h={}h[g.priceTypeConst.ITEM_DESTINY_STAR]
=true if h[b]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})else local i=g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.ITEM,b)g.alertSuspend:showAlert(string.format(lang("shen_5"),i))end end end return e end end)_R(
"game/manager/SpineSpriteManager",function(...)module(...,seeall("lib.Class"),_PS)SpineSprite=require(
"game.sprite.SpineSprite")EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")HeroSpineSprite=require(
"game.sprite.spineSprite.HeroSpineSprite")HeroLihuiSpineSprite=require("game.sprite.spineSprite.HeroLihuiSpineSprite")
UserRoleSpineSprite=require("game.sprite.spineSprite.UserRoleSpineSprite")LihuiSpineSprite=require(
"game.sprite.spineSprite.LihuiSpineSprite")LihuiSprite=_RU"lihui.LihuiSprite"LihuiOffsetSprite=_RU
"lihui.LihuiOffsetSprite"_spineMap=nil _spineId=nil _checkMap=nil _ins=nil _B(_M,"ins",951)function ctor(a,...)a._checkMap
={}a._spineMap=a._spineMap or{}a._spineId=0 a._modelIdMap={}regNotification(g.noteConst.NOTE_SPINE_GET_SOURCE,
spineGetSource,a)regNotification(g.noteConst.NOTE_SOURCE_INIT,sourceInit,a)regNotification(g.noteConst.NOTE_SOURCE_COMPLETE,
sourceComplete,a)regNotification("copyProxy_dispose",sourceComplete,a)end function checkHasHeroSpine(a,b)return a:checkHasSpineId(
b)end function checkHasSpineId(a,b)if not b then return false end local c=a._checkMap[b]if c~=nil then return c end c=g.databaseManager.spineReader:checkHasId(
b)a._checkMap[b]=c return c end function getHeroSprite(a,b)return HeroSpineSprite:new(b)end function getHeroLihuiSprite(
a,b)return HeroLihuiSpineSprite:new(b)end function getLihuiSprite(a,b)local c=LihuiSprite:new()c:setId(b)return c end
function getLihuiSpineSprite(a,b)local c=LihuiSpineSprite:new(b)c:playArmature(g.spineConst.LIHUI,true)return c end
function getUserRoleSpineSprite(a,b)local c=UserRoleSpineSprite:new(b)c:playArmature(g.spineConst.STAND,true)return c
end function getLihuiOffsetSprite(a,b)local c=LihuiOffsetSprite:new(b)c:setId(b)return c end function getEffectSprite(a,
b,c,d)return EffectSpineSprite:new(b,c,d)end function _getSpineSprite(a,b,c,d)local e=a:_getId()local f=SpineSprite:new(
b,c,d)a._spineMap[e]=f return f,e end function removeSpineSprite(a,b)if a._spineMap[b]then a._spineMap[b]:dispose()a._spineMap[
b]=nil end end function _getId(a,b)a._spineId=a._spineId+1 return string.format("spine_sprite_%d",a._spineId)end _B(_M,
"spineGetSource",127,"sourceInit",127,"sourceComplete",127)function _getSpineSource(a)g.alertManager:showConfirmAlert(
lang("alertStr"),g.stringUtil.utfCRStr(),lang("rogerStr"))end function _clearSpineCacheById(a,b)spine.SpineLuaAnimation:removeSkeletonData(
b)end function clearSpineCache(a)local b={}for c,d in pairs(a._modelIdMap)do if d==0 then b[c]=true end end for e,f in
pairs(b)do a:_clearSpineCacheById(e)a._modelIdMap[e]=nil end b=nil CCTextureCache:sharedTextureCache():removeUnusedTextures()
end function retainModelId(a,b)if not b then return end local c=a._modelIdMap[b]or 0 c=c+1 a._modelIdMap[b]=c end
function releaseModelId(a,b)if not b then return end local c=a._modelIdMap[b]if c then c=c-1 if c<0 then c=0 end a._modelIdMap[
b]=c else end end end)_R("game/manager/SystemNotificationManager",function(...)module(...,seeall("lib.Class"),_PS)
MineProxy=_RM("mine.MineProxy"):ins()_ins=nil _B(_M,"ins",951,"ctor",1010)function initData(a)if a.isDataInit then
return end a:removeAllSystemNotification()a.noticeConfig1={{key="key1",text=lang("sysNoti_1"),repeatCode=4},{key="key2",
text=lang("sysNoti_1"),repeatCode=4},{key="key3",text=lang("sysNoti_1"),repeatCode=4},{key="key15",text=lang(
"translate_1704"),repeatCode=2},{key="key16",text=lang("translate_1705"),repeatCode=2}}a.noticeConfig2={{key="key4",text
=lang("sysNoti_2"),repeatCode=2},{key="key5",text=lang("sysNoti_3"),repeatCode=2},{key="key6",text=lang("sysNoti_4"),
repeatCode=2},{key="key7",text=lang("sysNoti_5"),repeatCode=2},{key="key8",text=lang("sysNoti_6"),repeatCode=2},{key=
"key9",text=lang("sysNoti_7"),repeatCode=2},{key="key10",text=lang("sysNoti_8"),repeatCode=2},{key="key11",text=lang(
"sysNoti_8"),repeatCode=2},{key="key12",text=lang("sysNoti_9"),repeatCode=2},{key="key13",text=lang("translate_1079"),
repeatCode=2},{key="key14",text=lang("translate_1079"),repeatCode=2}}regNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a.onEnterBackground,
a)a.isDataInit=true end function onEnterBackground(a)a:removeAllSystemNotification()a:regSystemNotification()end
function addTimeToConfig1(a)local b=g.mainData.actChickenData:getChickenAllStartTime()local c=g.timeManager:getServerTime()
local d for e=1,3 do d=b[e]if c>d then d=d+24*3600 end a.noticeConfig1[e].time=d end if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_70,false)then a.noticeConfig1[4].time=a:clanTime(c)else a.noticeConfig1[4].time=0 end if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_120,false)then a.noticeConfig1[5].time=a:huntDeerTime(c)else a.noticeConfig1[5].time=0 end end
function clanTime(a,b)local c=g.timeUtil:getDateByTime(b)local d=g.timeUtil:getToday0AmTimeStamp(b)+(7-c.wday)*24*3600+
3600*19+60*50 if c.wday<7 then return d else if b>d then return d+7*24*3600 else return d end end end function
huntDeerTime(a,b)local c=g.timeUtil:getDateByTime(b)local d=g.timeUtil:getToday0AmTimeStamp(b)+(6-c.wday)*24*3600+3600*
20+60*30 if c.wday<6 then return d else if b>d then return d+7*24*3600 else return d end end end function
addTimeToConfig2(a)local b=g.timeManager:getServerTime()a.noticeConfig2[1].time=g.mainData.userdata:getAllExecutionFullTime()
a.noticeConfig2[2].time=g.mainData.userdata:getAllEnergyFullTime()a.noticeConfig2[3].time=b+3*24*3600 a.noticeConfig2[4].time
=b+7*24*3600 a.noticeConfig2[5].time=0 a.noticeConfig2[6].time=g.mainData.bossData:getFiendOpenLessTime()local c=g.mainData.legionBattleSignData:getAllBattleFightTimer()
a.noticeConfig2[7].time=c[1]a.noticeConfig2[8].time=c[2]a.noticeConfig2[9].time=0 local d=MineProxy:getMineFinishTime()a.noticeConfig2[
10].time=d[1]-300 a.noticeConfig2[11].time=d[2]-300 end function regNotificationByTb(a,b)for c,d in ipairs(b)do if d.time
~=0 then local e=0 if d.time and d.time~=0 then e=d.time-3600 end g.SDKUtil.addNotification(d.key,d.text,e,d.repeatCode)
end end end function regSystemNotification(a)if g.mainData.configData:getConfig("systemNotification")then a:addTimeToConfig1()
a:addTimeToConfig2()a:regNotificationByTb(a.noticeConfig1)a:regNotificationByTb(a.noticeConfig2)end end function
removeSystemNotification(a,b)g.SDKUtil.cancelNotificationById(b)end function removeAllSystemNotification(a)g.SDKUtil.clearAllNotification()
end end)_R("game/manager/TaskAndAchievementManager",function(...)module(...,seeall("lib.Class"),_PS)TaskNote=_RC
"TaskNote"_ins=nil _B(_M,"ins",951)function setTaskRedPoint(a,b)a._taskRedPoint=b a:_redPointChange()end function
setAchievementRedPoint(a,b)a._achievementRedPoint=b a:_redPointChange()end function getTaskRedPoint(a)return a._taskRedPoint
end function getAchievementRedPoint(a)return a._achievementRedPoint end function _redPointChange(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_RENWU,isShow=(a._achievementRedPoint or a._taskRedPoint),isAct=true})sendNotification(TaskNote.RED_POINT_UPDATE_NOTE)
end end)_R("game/manager/TimeManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function
ctor(a)a.offset=0 a._fixedTimeRefreshTimerId=-1 a._fixedTimeRefreshTimerNoDelayId=-1 super.ctor(a)end offset=0 msOffset=
0 function setOffset(a,b)a.offset=b a:_initFixedTimeRefresh()a:_initFixedTimeRefreshNoDelay()end function
setOffsetMSTime(a,b)a.msOffset=b end function setTimeZone(a,b)b=b or"GMT-8"GameUtil:setTimeZone(b)end function
getTimeZone(a)return tonumber(os.date("%z",0))/100 end function getTimeZoneOffset(a)return tonumber(os.date("%z",0))/100
-8 end function getTimeZoneOffsetSecond(a)return a:getTimeZoneOffset()*3600 end function getServerTime(a)return os.time()
+a.offset end function getLocalTime(a)return os.time()end function getNextRefreshTime(a)local b=a:getServerTime()local s=(g.config and g.config.startSecondPerDay)or 0 local c=math.floor((b+25200-s)/86400)*86400-25200+s+86400 return math.max(1,c-b)end _timerId=nil function _initFixedTimeRefresh(a)if a._fixedTimeRefreshTimerId~=-1 then return end local b=a:getServerTime()
local c=g.timeUtil:getDateByTime(b)local s=(g.config and g.config.startSecondPerDay)or 0 local d=math.floor((b+25200-s)/86400)*86400-25200+s+86400 local e=math.ceil(math.random()*30)d=d+e local f=d-b local h=a.offset local function i()f=f-1 f=f+h-a.offset
h=a.offset if f<=0 then a:_fixedTimeReach(c)end end a._fixedTimeRefreshTimerId=g.timerManager:addTimer(1,i,nil,0)end
function _fixedTimeReach(a,b)g.timerManager:removeTimer(a._fixedTimeRefreshTimerId)a._fixedTimeRefreshTimerId=-1
sendNotification(g.noteConst.FIXED_TIME_REACH,b)a:_initFixedTimeRefresh()end function _initFixedTimeRefreshNoDelay(a)if
a._fixedTimeRefreshTimerNoDelayId~=-1 then return end local b=a:getServerTime()local c=g.timeUtil:getDateByTime(b)
local s=(g.config and g.config.startSecondPerDay)or 0 local d=math.floor((b+25200-s)/86400)*86400-25200+s+86400 local e=d-b local f=a.offset
local function h()e=e-1 e=e+f-a.offset f=a.offset if e<=0 then a:_fixedTimeNoDelayReach(c)end end a._fixedTimeRefreshTimerNoDelayId
=g.timerManager:addTimer(1,h,nil,0)end function _fixedTimeNoDelayReach(a,b)g.timerManager:removeTimer(a._fixedTimeRefreshTimerNoDelayId)
a._fixedTimeRefreshTimerNoDelayId=-1 sendNotification(g.noteConst.FIXED_TIME_REACH_NO_DELAY,b)a:_initFixedTimeRefreshNoDelay()
end end)_R("game/manager/TimerManager",function(...)module(...,seeall("game.manager.BaseTickTimerManager"),_PS)_M=
getfenv(1)lastId=0 startTime=0 timeMark=nil handlerMap=nil idArr=nil scheduler=CCDirector:sharedDirector():getScheduler()
pause=false delayTimer=nil pauseStart=nil pauseTimerTable=nil lastFrameId=0 frameHandlerMap=nil _killed=false _ins=nil
function createFrameId(a)a.lastFrameId=a.lastFrameId+1 return string.format("frame_%d",a.lastFrameId)end function
addFrameFunc(a,b)if type(b)~="function"then return nil end a.frameHandlerMap=a.frameHandlerMap or{}local c=a:createFrameId()
a.frameHandlerMap[c]=b return c end function removeFrameFunc(a,b)if a.frameHandlerMap and b~=nil then a.frameHandlerMap[
b]=nil end end function _callFrameFunc(a)if a._killed or not a.frameHandlerMap then return end local b={}for c,d in
pairs(a.frameHandlerMap)do b[#b+1]=c end for e=1,#b do if a._killed or not a.frameHandlerMap then return end local f=a.frameHandlerMap[
b[e]]if f then f()end end end function addTimer(a,b,c,d,e,f,g,h)if a._killed then return-1 end h=h or 0 e=e or 0 if e==0
and(b==0 or b==nil)then Logger.showFatal("计时器添加的interval是nil或0")return-1 end if e<0 then Logger.showFatal(
"我依然不想说话，repeatNum是负的。。。")return-1 end b=b or 1/60 if b<0 then b=1/60 end if b==1
and c==nil and e>1 then Logger.showTrace("interval是1，onTimer是nil，repeatNum大于1，我需要了解一下需求")end local i=a:createNewId()
local j=a:currentTime()+b+h local k=creatTimer(i,b,c,d,e,f,g,h)a:insertTime(j,k)a.idArr[i]=k return i end function
enterFrameHandler(a)if a._killed or a.pause then return end a:_callFrameFunc()if a._killed or not a.timeMark or#a.timeMark
==0 then return end a:_tickTimers(a:currentTime())end function currentTime(a)return CCDirector:getCurrentTime()end
function new(a,...)if rawget(_M,"_ins")~=nil then Logger.showFatal("TimerManager 是一个单例，不能手动初始化")end return super.new(a,
...)end function ctor(a,...)a:_initTickState()a.lastFrameId=0 a.startTime=a:currentTime()a.frameHandlerMap=nil a._schedulerId
=a.scheduler:scheduleScriptFunc(function(...)a:enterFrameHandler()end,0,false)end function _onKillSingleton()rawset(_M,
"_ins",nil)end function resetInstance(a)local b=rawget(_M,"_ins")if b~=nil then b:killTimer()rawset(_M,"_ins",nil)end
end function ins(a)if rawget(_M,"_ins")==nil then rawset(_M,"_ins",(type(a)=="table"and a or _M):new())end return rawget(
_M,"_ins")end function addMsTimer(a,b,c,d,e,f,g,h)return a:addTimer(c/1000,b,d,e,f,g,h)end function removeMsTimer(a,b)
return a:removeTimer(b)end end)_R("game/manager/TipsManager",function(...)module(...,seeall"lib.Class",_PS)textTip=
textTip or require"ui.TextTip"AttributeChangeTips=AttributeChangeTips or require"ui.AttributeChangeTips"_B(_M,"new",2056)
function ctor(a)a.tipsTab={}a.timeId=-1 end function showTextTips(a,b,c,d,e,f,h)table.insert(a.tipsTab,{txtStr=b,pos=c,
isPrice=d,ccc3=e,timeSec=f,fontSize=h})if a.timeId==-1 then local i=function()a:_showTips(a.tipsTab[1])end i()a.timeId=g.timerManager:addTimer(
.04,i)end end function _showTips(a,b)if b then textTip:new(b)table.remove(a.tipsTab,1)end if#a.tipsTab==0 then if a.timeId
~=-1 then a.timeId=g.timerManager:removeTimer(a.timeId)end return end end function showAlertSuspend(a,b)g.alertSuspend:showAlert(
b)end function showAttributeChangeTips(a,b)AttributeChangeTips:showTips(b)AttributeChangeTips:play()end function
removeAttributeChangeTips(a)AttributeChangeTips:removeTips()end function showWaitLayer(a,b,c,d)g.waitLayer:showWaitLayer(
b,c,d)end function hideWaitLayer(a)g.waitLayer:hideWaitLayer()end _ins=nil _B(_M,"ins",951)end)_R(
"game/manager/TopKingRedManager",function(...)module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil _B(_M,"ins",
951,"dispose",167,"removeNoter",2,"addNoter",2,"ctor",960)function updateRedState(a,b)local c=g.mainData.topKingData:checkCanGetReward()
local d=g.mainData.topKingTaskData:checkHasTaskReward()local e=g.mainData.topKingData:checkShowMatchRed()local f=g.mainData.topKingData:checkShowServerRed()
local h=g.mainData.topKingData:checkCurIsOpen()local i=c or d or e or f i=i or false sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_WANGZHEZHIDIAN,isShow=i,isAct=true,isOpen=h})end end)_R("game/manager/TopPanelManager",
function(...)module(...,seeall("lib.Class"),_PS)LEVEL_LIMIT=20 _ins=nil _B(_M,"ins",951)function ctor(a,...)super.ctor(a,
...)a.panels={}end function open(a,b,c)if a.panels[b]~=nil then Logger.showFatal("重复的打开界面"..b)return end local d=require(
b):new(nil,c)d._ctorCompleted=true d:setTouchPriorityForSelf(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ENVELOPERAINLAYER))
g.layerManager.envelopeRainLayer:addChild(d)a.panels[b]=d end function close(a,b)if a.panels[b]==nil then Logger.showFatal(
"未打开界面"..b)return end local c=a.panels[b]c:dispose()c:removeFromParentAndCleanup(true)a.panels[b]=nil end end)
