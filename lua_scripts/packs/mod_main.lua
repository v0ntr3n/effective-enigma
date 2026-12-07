local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/main/18Plus",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1599)
function initLayout(a)
local b=g.resPathConst.PublicSource.."icon/18plus.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0,0));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(0,0))
a:addChild(a.icon)
a.icon:setTouchEnabled(false)
end
_B(_M,"createInstance",239,"dispose",224) end)
_R("game/modules/main/MainLeoTestPanel",function(...) module(...,_SU"BasePanel",_PS)
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")
function ctor(a,b)
super.ctor(a,b)
a:initPanel()
a:addContent()
a:addButtons()
end
function initPanel(a)a.panel=g.baseJsonUI:new("UI_activity_newYear")a:addWidget(a.panel)end
_B(_M,"addContent",2,"showBtn",3415)
function addButtons(a)
local b=require("ui.Button")
local c={"jsonUI/publicSource/button/public_button_xuanqu.png","",""}
a.closeBtn=b:new{title="关闭按钮",onClick=function()a:close()end,bgs=c}
a:showBtn(a.closeBtn,ccp(100,600))
a.arenaShopBtn=b:new{title="webview测试",onClick=function()a:arenaShop()end,bgs=c}
a:showBtn(a.arenaShopBtn,ccp(100,400))
a.towerShopBtn=b:new{title="测试双人战斗",onClick=function()a:towerShop()end,bgs=c}
a:showBtn(a.towerShopBtn,ccp(100,300))
a.steryShopBtn=b:new{title="神兵图鉴修改",onClick=function()a:steryShop()end,bgs=c}
a:showBtn(a.steryShopBtn,ccp(100,200))
a.soulShopBtn=b:new{title="testtest",onClick=function()a:soulShop()end,bgs=c}
a:showBtn(a.soulShopBtn,ccp(100,100))
a.goldShopBtn=b:new{title="消息板",onClick=function()a:goldShop()end,bgs=c}
a:showBtn(a.goldShopBtn,ccp(300,100))
a.shopEnterBtn=b:new{title="三国庆典活动",onClick=function()a:shopEnter()end,bgs=c}
a:showBtn(a.shopEnterBtn,ccp(300,300))
a.itemIconBtn=b:new{title="截屏",onClick=function()a:itemIcon()end,bgs=c}
a:showBtn(a.itemIconBtn,ccp(700,600))
a.steryShopBtn=b:new{title="teamBattle",onClick=function()a:steryShop2()end,bgs=c}
a:showBtn(a.steryShopBtn,ccp(700,400))
a.addVipBtn=b:new{title="生成强更链接",onClick=function()a:addVip()end,bgs=c}
a:showBtn(a.addVipBtn,ccp(700,200))
a.addRenownBtn=b:new{title="活动",onClick=function()a:renownShop()end,bgs=c}
a:showBtn(a.addRenownBtn,ccp(500,200))
end
function removeSpine(a)
if a.testSprite then
a.testSprite:dispose()
a.testSprite:removeFromParentAndCleanup(true)
a.testSprite=nil
end
end
function batchUse(a)
g.countNum=0
g.lastTime=g.timeManager:getServerTime()
local b=function(...)
local a=g.timeManager:getServerTime()
print("测试计时器",g.countNum,a,a-g.lastTime)
g.lastTime=a
g.countNum=g.countNum+1
end
g._testTimer=g.timerManager:addTimer(60,b,nil,0)
end
function addVip(a)
local b={
oppo="http://static.zuiyouxi.com/client/sg2/xsg_oppo_1.1.10_1610190000.apk",
xmphone="http://file.market.xiaomi.com/download/AppChannel/09d4104fa42644018140df2c850735f3c3d65ae5f/%E6%94%BE%E5%BC%80%E9%82%A3%E4%B8%89%E5%9B%BD2.apk",
lianxiang="http://www.lenovomm.com/appdown/20963992-2",
jinli="http://p-gamedl.gionee.com/Attachments/dev/apks/2016/10/19/1476845819154_signed.apk",
hwphone="http://appstore.huawei.com/dl/C10600952",
meizu="http://app.flyme.cn/games/public/detail?package_name=com.babeltime.fknsg2.mz",
yingyongbao="http://imtt.dd.qq.com/16891/C669982D0D6B69224DCCD46942AB083D.apk?fsname=com.tencent.tmgp.fknsg2_1.0.10_5385.apk&csr=4d5s",
vivo="http://appstore.vivo.com.cn/appinfo/downloadApkFile?id=1549505",
kpaiphone="http://gameload.coolyun.com/localresource2/16-10-19/12-52-33-549-196639383692823732.apk",
baiduphone="http://signd.bce.baidu-mgame.com/service/,cloudapk_sign_online/23000/23103/23103_1476846154_BaiduApp_signed.apk",
}
b["360azphone"]="http://g.shouji.360tpcdn.com/161018/0171c8d4404af1386a535c0ef266d64d/com.babeltime.fknsg2.qihoo_5252.apk"
print("urlTb",cjson.encode(b))
end
function steryShop2(a)g.moduleManager.open(g.panelNameConst.teamBattleCSPanel)end
function renownShop(a)
g.moduleManager.open(g.panelNameConst.advConsolePanel)
sendNotification(g.noteConst.NOTE_ADVCONSOLE_SHOWLOG,"g.util:tableToString(g.loginHash)")
end
function shopEnter(a)g.moduleManager.open(g.panelNameConst.activityTKCeremonyPanel)end
function arenaShop(a)
local b={}
local c=g.config.screenSize
local d=g.config.logicSSize
local e=g.config.designSize
local f=CCSize(g.config.fixSize.width,g.config.fixSize.height)
b.url=[[http://mapisg2.staging.zuiyouxi.com/phone/supernotice/?uuid=7A78EA7F-BCAD-4198-9263-5F290C3A7D20&action=get&browser_width=221.5&reserve01=1&reserve02=1&returntype=tpl&serverKey=90000000&pl=testa&os=android&gn=xsg&time=1483499640&sign=d48ccb68a8041eedf9732337ff7eb04d]]
local h,i,j,k=860,450,138,80
b.webW=tostring(h*c.width/d.width)
b.webH=tostring(i*c.height/d.height)
b.webPx=tostring((j+(e.width-f.width)/2+(d.width-e.width)/2)*c.width/d.width)
b.webPy=tostring((k+(e.height-f.height)/2+(d.height-e.height)/2)*c.height/d.height)
b.showCloseBtn="0"
b.showBg="0"
g.SDKUtil.openCustomWebView(b)
end
function towerShop(a)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{54,14997,1},{4,14997,1}})
end
_B(_M,"steryShop",2,"soulShop",2)
function itemIcon(a)
local b=CCDirector:sharedDirector():getRunningScene()
local c=CCDirector:sharedDirector():getRunningScene():getContentSize()
sendNotification(g.noteConst.TOP_VIEW_VISIBLE)
g.util:screenShotAndSave(b,c.width,c.height)
end
function goldShop(a)
local b=require("game.modules.worldSolo.components.msgBoard.MsgBoardProxy"):ins()
b:checkDataAvialable(function(...)g.moduleManager.open(g.panelNameConst.msgBoardMsgPanel,{channel=1})end)
end
function dispose(a)a=nil end
function getName(a)return g.panelNameConst.mainLeoTestPanel end end)
_R("game/modules/main/MainProxy",function(...) module(...,_SC"BaseProxy",_PS)
function toString(a)return"MainProxy"end
function essentialData(a)
return{
g.mainData.halidomData,g.mainData.statueData,g.mainData.equipmentStoreData,g.mainData.bingFuData,g.mainData.bingShuData,g.mainData.jobData,g.mainData.fashionBrightBookData,
g.mainData.legionData,g.mainData.signInData,g.mainData.arenaData,g.mainData.dotaData,g.mainData.openSwitchData,g.mainData.heroSkinData,
g.mainData.configData,g.mainData.formationData,g.mainData.achievementData,g.mainData.rebelData,g.mainData.friendData,
g.mainData.shopArenaData,g.mainData.shopSoulData,g.mainData.shopTowerData,g.mainData.shopClanData,g.mainData.shopWorldBossData,g.mainData.shopGoldData,g.mainData.shopAwakeData,
g.mainData.shopPetData,g.mainData.shopRenownData,g.mainData.bagData,g.mainData.raffleData,
g.mainData.rewardData,g.mainData.mailData,g.mainData.actChickenData,g.mainData.actGrowUpData,
g.mainData.actLoginRewardData,g.mainData.actConsumeData,g.mainData.shopHeroLegendData,
g.mainData.actVipBenefitData,g.mainData.mineData,g.mainData.dailyCopyData,
g.mainData.actShareData,g.mainData.discoverData,g.mainData.dayTaskData,
g.mainData.activityData,g.mainData.activityLoginRewardReData,g.mainData.vipData,g.mainData.limitLvGiftData,g.mainData.bossData,g.mainData.fiendData,
g.mainData.praiseData,g.mainData.actGrowthData,g.mainData.monthCardData,g.mainData.activityMoreThanData
,g.mainData.starLevelData,g.mainData.starRainData,g.mainData.starCodeData,g.mainData.activitySignInJoyData,
g.mainData.activityBusinessmanData,g.mainData.preySpiritData,g.mainData.mapManData,
g.mainData.arenaCsData,g.mainData.passCityData,g.mainData.petBookData,g.mainData.godAnimalBookData,g.mainData.findBackData,g.mainData.actReturnData,
g.mainData.actYuanxiaoData,g.mainData.actValentineData,g.mainData.crossBattleData,g.mainData.actSevenStarData
,g.mainData.worldSoloData,g.mainData.worldMainBattleData,g.mainData.actBindingData,g.mainData.mineCsData,
g.mainData.activityBackData,g.mainData.godArmBookData,g.mainData.godArmRaffleData,g.mainData.godArmCopyData,g.mainData.shopGodData,
g.mainData.actPowerImproveData,g.mainData.awakeCopyData,g.mainData.awakeCopyTeamData,g.mainData.shopGodAnimalData,g.mainData.godAnimalTowerData,
g.mainData.actWeekFundData,g.mainData.topKingTaskData,g.mainData.topKingData,g.mainData.jossData
,g.mainData.kingRoadData,g.mainData.actIntegralExchangeData,g.mainData.starSoulData,g.mainData.activityDayRebateData,g.mainData.actPowerWheelData,
g.mainData.robGrainData,g.mainData.spiritBookData,g.mainData.playerTitleData,g.mainData.heroLegendRaffleData,g.mainData.heroLegendBookData
,g.mainData.heroLegendCopyData,g.mainData.actHeroGiftData,g.mainData.actHappyLotteryData,g.mainData.legionCrossData,g.mainData.brochureCopyData,
g.mainData.brochureBookData,g.mainData.brochureUpgradeData,g.mainData.huntDeerTaskData,g.mainData.huntDeerData,g.mainData.heroGoldTaskData,g.mainData.superCheckInData
,g.mainData.heroTitleData,g.mainData.babelTowerData,g.mainData.activity3KCelebrationData,g.mainData.teamBattleCSData,g.mainData.pillCopyData,g.mainData.activityFestivalCeremonyData
,g.mainData.actMonsterNianData,g.mainData.twinsBattleData,g.mainData.bingFuBookData,g.mainData.activityTKCeremonyData,g.mainData.jointSkillCopyData
,g.mainData.activityCakeData,g.mainData.activityJigsawData
,g.mainData.gameAssistantData,g.mainData.activityFireworkData,g.mainData.darkGoldCopyData,g.mainData.chickenCityData,
g.mainData.actRechargeFundData,g.mainData.contestData,g.mainData.activityCoupletsData,g.mainData.activitySaveGoldData,
g.mainData.actLanternRiddlesData,g.mainData.actLimitSingleRechargeData,g.mainData.actTreasureBowlData,g.mainData.actRechargeCustomizeData,g.mainData.actTimeLimitGiftData,g.mainData.trialRoadData
,g.mainData.actWeekGiftData,g.mainData.classicsWarData,g.mainData.classicsWarShopData,g.mainData.actSingleRechargeNewData,g.mainData.activityBonfireData
,g.mainData.actPhotoData,g.mainData.statueCopyData,g.mainData.act4YearMissionData,g.mainData.actForwardPurchaseData,g.mainData.devilCopyData,g.mainData.actFamousraffleData,g.mainData.godAnimalExploreData
,g.mainData.nationalWarData,g.mainData.nationalWarTaskData,g.mainData.heroWashData,g.mainData.shopExchangeData,g.mainData.activityNewTKCeremonyData
,g.mainData.collectionData,g.mainData.actFirstGiftData,g.mainData.actWeeklyData,g.mainData.actMonthlyData,g.mainData.beautyData,g.mainData.actBingoData
,g.mainData.actBaguaData,g.mainData.heroFormationData
,g.mainData.unifyWorldBaseData,g.mainData.shopUnifyWorldData,g.mainData.actDailyData
,g.mainData.firstRideBaseData
,g.mainData.actDoubleGiftData,g.mainData.soaringCopyData
,g.mainData.firstRideTaskData,g.mainData.actHeroesTreasureData
,g.mainData.actActiveCelebrationData,g.mainData.sixYearBossData,g.mainData.sixYearSignData
,g.mainData.actSixYearFundData
,g.mainData.shopActSixYearData
,g.mainData.actSixYearVipData
,g.mainData.actQuarterData
,g.mainData.furnaceData
,g.mainData.actRareTreasureData
,g.mainData.enterViewData
,g.mainData.actKingContendData
,g.mainData.legionCrossServerData,g.mainData.shopClanCrossServerData
,g.mainData.activityHunshiRaffleData,g.mainData.superMapTaskData
,g.mainData.actDailyFundDrawData,g.mainData.actDailyFundDrawSaleData
,g.mainData.activeTaskShopTaskData,g.mainData.activeTaskShopData,g.mainData.superMapCopyData
,g.mainData.activtyRechargeGiftDrawData,g.mainData.actBeautyData
,g.mainData.activityHunshixilianActData,g.mainData.generalBookData,g.mainData.cleanBattleData
,g.mainData.hunshiTechData
,g.mainData.legionCrossFreightData,g.mainData.activitySecretPassData
,g.mainData.actEightYearsData
,g.mainData.activityFantasyTreasureData
,g.mainData.activityCounsellorxilianActData
,g.mainData.ployData,g.mainData.actNineYearsData,g.mainData.actBattlePassData
,g.mainData.actAllServerGiftData,g.mainData.halidomIdleData,g.mainData.activityTopAnimalRaffleData
,g.mainData.greatSealData
,g.mainData.actShareInviteData,
}
end
function parseData(a,b)
pcall(function()g.mainData.userdata:updateFc()end)
if(g.config and g.config.currentOS and g.systemNotificationManager)then
pcall(function()g.systemNotificationManager:initData()end)
end
if not a.isSendPlatform then
if g.SDKUtil and g.SDKUtil.sendInformationToPlatform then
pcall(g.SDKUtil.sendInformationToPlatform,"1")
end
a.isSendPlatform=true
end
if g.initerManager then pcall(function()g.initerManager:initData()end)end
if g.foregroundBackgroundUtil then pcall(function()g.foregroundBackgroundUtil:init()end)end
end
function ctor(a)
super.ctor(a)
a.switchArray={}
a.second=g.timeUtil:getSecondByString(g.openServerTime)
a:addNoter()
g.network:regPushCallback("SERVER_NOTIFY",function(b)a:onServerNotify(b)end,true)
g.network:regPushCallback(g.netConst.SC_ACTIVITY_GETNEWACHIEVEMENT_OPEN_ONE,function(a)
sendNotification(g.netConst.SC_ACTIVITY_GETNEWACHIEVEMENT_OPEN_ONE,a)
end,true)
g.network:regPushCallback("re.user.copperOverMax",function(a)g.alertManager:showConfirmAlert(nil,lang("translate_1534"),nil)end,true)
end
function onServerNotify(a,b)
if(b[1]=="TO_LOGIN_DAILOG")then
restartGame()
end
end
function addNoter(a)regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a._openSwitchHandler,a)end
_B(_M,"_openSwitchHandler",3502,"checkQiRiButttonShow",4104)
function getOpenServerDay(a)
local b=0
local c=g.timeManager:getServerTime()
local d=c-a.second
return math.ceil(d/(24*60*60))
end
function checkQiRiButttonShow2(a)
if g.mainData.userdata.open_carnival2_close then
return false
end
local b=a:getOpenServerDay()
local c=g.databaseManager.activityOpenCarnival2:getRowById(1)
if b<c["day"]then
return false
end
if b>c["reward_end_time"]then
return false
end
return true
end
function checkQiRiButttonShow3(a)
local b=g.mainData.userdata.open_carnival3_info
if not b or b["close"]then
return false
end
local c=b["time"]
local d=g.timeManager:getServerTime()-1
local e=d-c
local f=math.ceil(e/(24*60*60))
local h=g.databaseManager.activityOpenCarnival3:getRowById(1)
if f<0 then
return false
end
if f>h["reward_end_time"]then
return false
end
return true
end
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/main/MainScene",function()return function(...)
module(...,seeall("ui.BaseScene"),package.seeall)MainMenu=require("game.modules.main.menu.MainMenu")
MainTown=require("game.modules.main.town.MainTown")MainUserInfo=require("game.modules.main.userinfo.MainUserInfo")
FuncMenu=require("game.modules.main.menu.FuncMenu")ActivityMenu=require("game.modules.main.activityMenu.ActivityMenu")
NewMoreBtn=require("game.modules.main.menu.NewMoreBtn")BroadcastViewProxy=require("game.modules.main.broadcast.BroadcastViewProxy")
MainProxy=require("game.modules.main.MainProxy")MainMoneyInfoItem=require("game.modules.main.mainMoneyInfo.MainMoneyInfoItem")
EnFriendProxy=require("game.modules.friend.EnFriendProxy")EnChatProxy=require("game.modules.chat.EnChatProxy")
EnCampaignProxy=require("game.modules.campaign.EnCampaignProxy")EnVipVisitantProxy=require("game.modules.vipVisitant.EnVipVisitantProxy")
MainCopyDialog=require("game.modules.main.mainDialog.MainCopyDialog")MainHeroDialog=require("game.modules.main.mainDialog.MainHeroDialog")
TipsBtnMenu=require("game.modules.main.menu.TipsBtnMenu")OpenFuncTipsBtn=require("game.modules.main.menu.OpenFuncTipsBtn")
ActivityNotifyTipsBtn=require("game.modules.activityNotify.ActivityNotifyTipsBtn")ActSevenDayProxy=require("game.modules.activitySevenDay.ActSevenDayProxy")
ActSevenDayProxy2=require("game.modules.actSevenDayTwo.ActSevenDayTwoProxy")ActSevenDayProxy3=require("game.modules.actThirtyDay.ActThirtyDayProxy")
EnShopProxy=require("game.modules.shop.EnShopProxy")EnLegionProxy=require("game.modules.legion.EnLegionProxy")
ActivityNotifyProxy=require("game.modules.activityNotify.ActivityNotifyProxy")copyProxy=require("game.modules.copy.CopyProxy")
enDialogProxy=require("game.modules.dialog.EnDialogProxy")CaiShenProxy=require("game.modules.caiShen.CaiShenProxy")
FestivalActivityProxy1=require("game.modules.festivalActivity.FestivalActivityProxy")
FestivalActivityProxy2=require("game.modules.festivalActivity.FestivalActivityProxy2")
FestivalActivityProxy3=require("game.modules.festivalActivity.FestivalActivityProxy3")FestivalRedBagProxy=require("game.modules.festivalRedBag.FestivalRedBagProxy")
UIEffectUtil=require("ui.UIEffectUtil")plus18=require("game.modules.main.18Plus")piantouzhengyan="createUser/piantouzhengyan"
MainTownBarrageProxy=require("game.modules.barrage.MainTownBarrageProxy"):ins()ActMoreGoldProxy=require("game.modules.activity.actMoreGold.ActMoreGoldProxy")
WorldTeamInviteProxy=require("game.modules.worldTeam.WorldTeamInviteProxy"):ins()MainHandBookProxy=require("game.modules.mainHandBook.MainHandBookProxy")
QuickWindow=require("game.modules.quicken.QuickWindow")SafetyRadarWindow=require("game.modules.safetyRadar.SafetyRadarWindow")
kuafuSecondaryPageLayout=require("game.modules.main.activityMenu.SecondaryPageLayout")
LimitActivitySecondaryPageLayout=require("game.modules.main.activityMenu.LimitActivitySecondaryPageLayout")
EnterViewProxy=require("game.modules.smallGame.enterView.EnterViewProxy")MainTipsMoreItem=require("game.modules.main.menu.MainTipsMoreItem")
ActHolidayCardProxy=require("game.modules.actHolidayCard.ActHolidayCardProxy")menu=nil town=nil userinfo=nil
proxy=nil function ctor(self,options)super.ctor(self,options)end
function enterShow(self)self:run()end
function run(self)self:initLayer()self.caiShenProxy=CaiShenProxy:ins()self.caiShenProxy:addOVerTimer()
self.festivalActivityProxy1=FestivalActivityProxy1:ins()self.festivalActivityProxy2=FestivalActivityProxy2:ins()
self.festivalActivityProxy3=FestivalActivityProxy3:ins()self.festivalRedBagProxy=FestivalRedBagProxy:ins()
self.copyProxy=copyProxy:ins()self.enDialogProxy=enDialogProxy:ins()self.enterViewProxy=EnterViewProxy:ins()
self.enShopProxy=EnShopProxy:ins()self.enLegionProxy=EnLegionProxy:ins()self.activityNotifyProxy=ActivityNotifyProxy:ins()
self.visiTime=0 self.proxy=MainProxy:ins()self.enChatProxy=EnChatProxy:ins()self.enCampaignProxy=EnCampaignProxy:ins()
self.proxy:checkDataAvialable(function(...)self.enChatProxy:initData(function()self.enCampaignProxy:checkDataAvialable(function()
self.enCampaignProxy:getState()self.enCampaignProxy:addNoter()self:addNoter()self:addNote()self:addBindable()
self:initRedPTree()end)end)end)regNotification(g.noteConst.MAIN_UI_VISIBLE,self.uiVisible,self)self._isShowEnd=true
self:regGuide()end function initRedPTree(self)pcall(self.checkTeamBattleData,self)self:checkSevenDayState()
pcall(self.checkTaskRedP,self)pcall(self.checkPlayerTitleRedP,self)pcall(self.checkRoyalCityRedP,self)
pcall(self.checkAct4YearRp,self)pcall(self.checkActBaguaRp,self)pcall(self.checkActiveCelebrationRP,self)
pcall(function()g.mainData.activityJigsawData:setIsReadyRedDot(true)end)end
function checkActiveCelebrationRP(self)g.mainData.actActiveCelebrationData:checkActiveCelebrationRP()end
function checkActBaguaRp(self)g.mainData.actBaguaData:checkActBaguaRP()end
function checkAct4YearRp(self)g.act4YearMainManager:checkAct4YearRp()end
function checkRoyalCityRedP(self)g.royalCityStateManager:checkRoyalCityRedP()end
function checkPlayerTitleRedP(self)local rp=g.mainData.playerTitleData and g.mainData.playerTitleData.redPoints or nil
local playerTitle=rp and rp.playerTitle or nil if playerTitle then playerTitle:refreshState()playerTitle:getState()
end end function checkTeamBattleData(self)g.mainData.teamBattleCSData:initData()end
function checkSevenDayState(self)local okShow,showQiRi=pcall(self.proxy.checkQiRiButttonShow,self.proxy)
if okShow and showQiRi then self.actSevenDayProxy=ActSevenDayProxy:ins()self.actSevenDayProxy:checkDataAvialable(function(...)
if self.actSevenDayProxy then pcall(self.actSevenDayProxy.getState,self.actSevenDayProxy)end
ActMoreGoldProxy:ins():checkDataAvialable(function(...)self:initBarrage()end)end)else ActMoreGoldProxy:ins():checkDataAvialable(function(...)
self:initBarrage()end)end end
function checkTaskRedP(self)local trp=g.mainData.dayTaskData and g.mainData.dayTaskData.taskRedP or nil
if trp then trp:refreshState()trp:getState()end end
function initBarrage(self)pcall(MainTownBarrageProxy.getMainTownBarrageState,MainTownBarrageProxy)local okEnter,errEnter=xpcall(function() MainTownBarrageProxy:enterRoom(function()local okI,errI=xpcall(function() self:init() end, debug.traceback) if not okI then CCLuaLog("[MainScene] init ERROR: "..tostring(errI)) end end) end, debug.traceback) if not okEnter then CCLuaLog("[MainScene] enterRoom ERROR: "..tostring(errEnter)) end
if not okEnter then self:init()end end
function addBindable(self)g.mainData.userdata:bindSetter("level",self._levelChange,self)end
function addNoter(self)regNotification(g.menuConst.NOTE_MAIN_MENU_OPEN,self.checkNewBtnIsOpen,self)end
function addNote(self)regNotification(g.noteConst.NOTE_MAIN_BACKGROUND_REFRESH,self.mainBackgroundRefresh,self)
regNotification(g.noteConst.NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH,self.activityNotifyRefresh,self)
regNotification(g.noteConst.GUIDE_ENTER_VIEW_CLOSE,self.firstFight,self)end
function removeNoter(self)removeNotification(g.menuConst.NOTE_MAIN_MENU_OPEN,self)end
function removeNote(self)removeNotification(g.noteConst.NOTE_MAIN_BACKGROUND_REFRESH,self)
removeNotification(g.noteConst.NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH,self)removeNotification(g.noteConst.GUIDE_ENTER_VIEW_CLOSE,self)
end function mainBackgroundRefresh(self)if self.town then self.town:refreshScene()end end
function uiVisible(self,noter)local visi=noter.data if visi then self.visiTime=self.visiTime-1 if self.visiTime<=0 then
self:setUIVisible(true)self.visiTime=0 end else self.visiTime=self.visiTime+1 self:setUIVisible(false)end
end function setUIVisible(self,bool)self.visibleStatus=bool if self.userinfo then self.userinfo:setVisible(bool)end
if self.maneyItem then self.maneyItem:setVisible(bool)end if self.menu then self.menu:setVisible(bool)end
if self.funcMenu then self.funcMenu:setVisible(bool)end if self.activityMenu then self.activityMenu:setVisible(bool)end
if self.town then self.town:setVisible(bool)end if self.tipsMenuBtn then self.tipsMenuBtn:setVisible(bool)end
if self.activityNotifyProxy then self:setNotifyBtnVisible(bool)end if self.newMoreBtn then self.newMoreBtn:setVisible(bool)end
end function setNotifyBtnVisible(self,bool)if not self.activityNotifyProxy then return end local info=self.activityNotifyProxy:getNotifyInfo()
if info then if self.activityNotifyTipsBtn then self.activityNotifyTipsBtn:setVisible(bool)end if self.openFuncTipsBtn then self.openFuncTipsBtn:setVisible(false)end
if self.activityNotifyTipsBtn then self.activityNotifyTipsBtn:setInfo(info)end else if self.activityNotifyTipsBtn then self.activityNotifyTipsBtn:setVisible(false)end
if self.openFuncTipsBtn then self.openFuncTipsBtn:setVisible(bool)end end end
function activityNotifyRefresh(self)self:setNotifyBtnVisible(self.visibleStatus)end
function initLayer(self)self.mainLayer=self:createLayer()self.topLayer=self:createLayer()self:addWidget(self.mainLayer)
self:addWidget(self.topLayer)end
function init(self)self.visibleStatus=true g.assetManager:addSpriteFrameByName("UI_main")g.mainData.astrolabeData:checkRedPoint()
self.enFriendProxy=EnFriendProxy:ins()self:checkModulesData()self:initTown()self:initMainHeroDialog()self:initUserInfo()
self:initTipsBtnMenu()self:initManeyItem()self:initBroadcastView()self.plus18=plus18:new()self:addWidget(self.plus18)
self.plus18:setPosition(ccp(120,420))g.util:adapterNodePosition(self.plus18,true)self.plus18:setVisible(not g.SDKUtil.getAppleReviewState())
self:initNewMoreBtn()self:initOpenFuncTipsBtn()self:initActivityNotifyTipsBtn()self:initActivityMenu()
self:initMenu()self:initFuncMenu()self:initForwardPurchase()self:initKuafuSecondaryPage()self:initMainTipsMoreItem()
self:initLimitActivitySecondaryPage()self:activityNotifyRefresh()self._isInitEnd=true self:sceneReady()g.guideManager:removeTouchLayer()
self:isGuideFirstFight()self:regGuide()g.mainData.worldSoloData:sendGetTopUser()if g.mainData.worldMainBattleData:checkCanOpenAds()then
local panel=require(g.panelNameConst.worldSoloAdsPanel):new()panel:setTouchPriorityForSelf(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ADSLAYER))
g.layerManager.adsLayer:addChild(panel)end if g.mainData.topKingData:getIsShowAds()then local panel=require(g.panelNameConst.topKingAdsTopPanel):new()
panel:setTouchPriorityForSelf(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ADSLAYER))
g.layerManager.adsLayer:addChild(panel)
end g.advertiseManager:autoPopPanel()g.avoidAddictionComp:showAddictionAlert()g.mainData.legionCrossData:sendGetTopUser()
g.mainData.legionCrossData:sendGetPromotionInfo()local cb=function(...)g.bindableDataChecker:checkDataAvialable(
function()end,{g.mainData.millionQuizData})end self.stateTimer=g.timerManager:addTimer(1,nil,cb,1,nil,nil,0)
MainHandBookProxy:ins():initRedP()g.heroLegendRedManager:updateRedState()self:initTimeScale()self:openCleanBattlePopup()
self:openHolidayCardPopup()self:openTimeMachinePopup()end
function openTimeMachinePopup(self)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_247)
and not g.mainData.timeMachineData:isTmWorldChampionShowTime()then local timeStamp=g.localDataManager:getNumber(g.pid.."TimeMachineNotify")or 0
local nowTime=g.timeManager:getServerTime()local zeroTimeStamp=g.timeUtil:getToday0AmTimeStamp(nowTime)if g.timeUtil:getToday0AmTimeStamp(timeStamp)~=zeroTimeStamp then
g.moduleManager.open(g.panelNameConst.TimeMachineNotifyPanel)end end end
function initMainTipsMoreItem(self)self.mainTipsMoreItem=MainTipsMoreItem:new()self:addWidget(self.mainTipsMoreItem)
g.util:adapterNodePosition(self.mainTipsMoreItem,false)end
function initKuafuSecondaryPage(self)self.kuafuSecondaryPageLayout=kuafuSecondaryPageLayout:new()self:addWidget(self.kuafuSecondaryPageLayout)
g.util:adapterNodePosition(self.kuafuSecondaryPageLayout,true)end
function initLimitActivitySecondaryPage(self)self.limitActivitySecondaryPageLayout=LimitActivitySecondaryPageLayout:new()
self:addWidget(self.limitActivitySecondaryPageLayout)g.util:adapterNodePosition(self.limitActivitySecondaryPageLayout,true)
end function initOpenFuncTipsBtn(self)self.openFuncTipsBtn=OpenFuncTipsBtn:new()self:addWidget(self.openFuncTipsBtn)
self.openFuncTipsBtn:setPosition(ccp(910,165))g.util:adapterNodePosition(self.openFuncTipsBtn,false)self.openFuncTipsBtn:setVisible(not self.activityNotifyProxy:getNotifyInfo())
end function initActivityNotifyTipsBtn(self)self.activityNotifyTipsBtn=ActivityNotifyTipsBtn:new()self:addWidget(self.activityNotifyTipsBtn)
self.activityNotifyTipsBtn:setPosition(ccp(885,130))g.util:adapterNodePosition(self.activityNotifyTipsBtn,false)
local info=self.activityNotifyProxy:getNotifyInfo()self.activityNotifyTipsBtn:setVisible(info~=nil)if info then
self.activityNotifyTipsBtn:setInfo(info)end end
function initTipsBtnMenu(self)self.tipsMenuBtn=TipsBtnMenu:new()self:addWidget(self.tipsMenuBtn)g.util:adapterNodePosition(self.tipsMenuBtn,false)
end function isGuideFirstFight(self)if g.guideManager:_isGuideEnd()then g.loadingManager:hideMainLoading()
return end if g.isNewPlayer then print("==rViewProxy:checkGui====",self.enterViewProxy:checkGuideGate(1),self.enterViewProxy:checkGuideGate(2))
g.loadingManager:hideDataLoading("showLoginProtect")g.loadingManager:hideMainLoading()if self.enterViewProxy:checkGuideGate(1)then
g.moduleManager.open(g.panelNameConst.enterViewMainPanel)else self:firstFight()end else self:firstFight()
end end function palyZhengYanTX(self)local touchGroup=TouchGroup:create()local layer=self:createLayer1()
touchGroup:addWidget(layer)g.layerManager.guideLayer:addChild(touchGroup)touchGroup:setTouchPriority(-99999)
local fn=function()self.enDialogProxy:showDialog(10007,function()end)g.assetManager:removeRes(piantouzhengyan)
if touchGroup then touchGroup:removeFromParentAndCleanup(true)end end g.assetManager:loadRes(piantouzhengyan)
local d=45 if g.isNewPlayer then d=-437 end local armature=UIEffectUtil:playArmatureOnce("piantouzhengyan",nil,ccp(g.config.fixSize.width/2,g.config.fixSize.height/2),437+d,layer,0,fn)
armature:setVisible(true)if not g.isNewPlayer then self:startMotion(layer)end AudioEngine.playEffectByID(1000009)
end function startMotion(self,layer)local guide_master=self:getIconByName("guide_master")local guide_help=self:getIconByName("guide_help")
local guide_help2=self:getIconByName("guide_help")local label1=self:createLable(lang("translate_354"))
local label2=self:createLable(lang("translate_355"))guide_master:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
layer:addChild(guide_master)guide_master:setVisible(false)guide_help2:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
layer:addChild(guide_help2)guide_help:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
layer:addChild(guide_help)guide_help:setRotation(-5)guide_help2:setRotation(-5)label1:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
layer:addChild(label1)label2:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))layer:addChild(label2)
UIEffectUtil:delayDoCallback(layer,45,function()guide_master:setVisible(false)UIEffectUtil:delayDoCallback(layer,50,function()guide_master:setVisible(false)end)
UIEffectUtil:playScaleToAndFadeInThenScaleTo(guide_master,10,17,0.1,1.2,19,1)end)UIEffectUtil:playScaleToAndFadeInThenScaleTo(guide_master,10,17,0.1,1.2,19,1)
local d=45 UIEffectUtil:playScaleToAndFadeInThenScaleTo(guide_help,76+d,90+d,0.25,1.9,175+d,2)
UIEffectUtil:playFadeOutAndMoveBy(guide_help,115+d,175+d,0,0)UIEffectUtil:playScaleToAndFadeInThenScaleTo(guide_help2,76+d,90+d,0.25,2,100+d,2.5)
UIEffectUtil:playFadeOutAndMoveBy(guide_help2,76+d,100+d,0,0)UIEffectUtil:delayDoCallback(layer,340+d,function()label1:setVisible(false)end)
UIEffectUtil:playFadeIn(label1,240+d,242+d)UIEffectUtil:delayDoCallback(layer,436+d,function()label2:setVisible(false)end)
UIEffectUtil:playFadeIn(label2,340+d,341+d)end
function getIconByName(self,name)local icon_path=string.format("%sguide/%s.png",g.resPathConst.UiSource,name)
local icon=ImageView:create()icon:setAnchorPoint(CCPoint(0.5,.5))icon:loadTexture(icon_path)return icon
end function createLayer1(self)local _rootLayout=Layout:create()_rootLayout:setSize(g.config.designSize);
_rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)_rootLayout:setBackGroundColor(ccc3(0,0,0))
_rootLayout:setTouchEnabled(true)_rootLayout:setBackGroundColorOpacity(0)g.util:adapterNodePosition(_rootLayout,false)
return _rootLayout end function createLable(self,str)local label=Label:create()label:setFontSize(63)label:setColor(ccc3(0xff,0xcc,0x66))
label:setAnchorPoint(CCPoint(0.5,.5))label:setTextHorizontalAlignment(2)label:setPosition(ccp(0,0))label:setText(str)
return label end function backScene(self)MainTownBarrageProxy:enterRoom()super.backScene(self)if self.town then self.town:backScene()end
self:checkNewBtnIsOpen()self:checkModulesData()if self.activityMenu then self.activityMenu:backScene()end if self.mainHeroDialog then self.mainHeroDialog:backScene()end
if self.userinfo then self.userinfo:backUI()end if self.newMoreBtn then self.newMoreBtn:backUI()end self.visiTime=0 self:regGuide()if self.tipsMenuBtn then self.tipsMenuBtn:backUI()end
self:activityNotifyRefresh()g.mainData.userdata:updateFc()end
function hideScene(self)MainTownBarrageProxy:leaveRoom()super.hideScene(self)if self.town then self.town:hideScene()end if self.activityMenu then self.activityMenu:hideScene()end
if self.mainHeroDialog then self.mainHeroDialog:hideScene()end if self.userinfo then self.userinfo:hideUI()end if self.newMoreBtn then self.newMoreBtn:hideUI()end end
function resetVisibleStatus(self,b)super.resetVisibleStatus(self,b)self.town:resetVisibleStatus(b)end
function upToTop(self)super.upToTop(self)g.envelopeRainComponent:showEnvelopeRain()g.avoidAddictionComp:showAddictionAlert()
self:checkFireworkNote()end function showNewMoreBtn(self)self.newMoreBtn:showNewMoreBtn()end
function checkFireworkNote(self)if g.mainData and g.mainData.activityFireworkData and g.mainData.activityFireworkData:checkIsOpen()then if g.mainData.activityFireworkData and g.mainData.activityFireworkData:getFireworkNumToPlay()>0 then
sendNotification(g.noteConst.NOTE_FIREWORK_PLAY_FIREWORK,{})end if g.mainData.activityFireworkData and#g.mainData.activityFireworkData:getRecvTab()>0 then
sendNotification(g.noteConst.NOTE_FIREWORK_DISPLAY_CHICK)end end end
function checkModulesData(self)self.enShopProxy:checkDataAvialable(function()self.enShopProxy:checkRedPoint()end)
g.actRedPointManager:getState()g.actMergeRedPointManager:getState()g.mainData.mapManData:checkRedPoint()g.mainData.bagData:checkRedPoint()
g.mainData.babelTowerData:checkRedPoint()g.mainData.brochureUpgradeData:checkRedPoint()g.mainData.halidomData:checkRedPoint()
g.mainData.bingFuData:checkRedPoint()g.mainData.jointSkillData:checkRedPoint()g.actStarRedPointManager:getState()
self.enCampaignProxy:checkDataAvialable(function()self.enCampaignProxy:getState()end)if self.proxy:checkQiRiButttonShow()then
self.actSevenDayProxy=ActSevenDayProxy:ins()self.actSevenDayProxy:checkDataAvialable(function(...)if self.actSevenDayProxy then
self.actSevenDayProxy:getState()end end)end if self.proxy:checkQiRiButttonShow2()then self.actSevenDayProxy2=ActSevenDayProxy2:ins()
self.actSevenDayProxy2:checkDataAvialable(function(...)if self.actSevenDayProxy2 then self.actSevenDayProxy2:getState()
end end)end if self.proxy:checkQiRiButttonShow3()then self.actSevenDayProxy3=ActSevenDayProxy3:ins()self.actSevenDayProxy3:checkDataAvialable(function(...)
if self.actSevenDayProxy3 then self.actSevenDayProxy3:getState()end end)end self.enLegionProxy:checkDataAvialable(function()
if g.mainData.legionData:getGuildID()then local legion_battle_proxy=require("game.modules.legionBattle.LegionBattleProxy"):ins()
legion_battle_proxy:showFailSignPanel()end end)self.caiShenProxy:isShowRedNode()self.festivalActivityProxy1:isShowRedPoint()
self.festivalActivityProxy2:isShowRedPoint()self.festivalActivityProxy3:isShowRedPoint()self.festivalRedBagProxy:isShowRedPoint()
g.mainData.activity3KCelebrationData:regAll()end
function _levelChange(self)if self.menu~=nil then self.menu:updateGuide()end self:activityNotifyRefresh()
end function checkNewBtnIsOpen(self,noter)local switchArray=self.proxy.switchArray if#switchArray<1 then return end
self.menu:setOpenSwitchData(switchArray)self.funcMenu:setOpenSwitchData(switchArray)self.activityMenu:setOpenSwitchData(switchArray)
self.proxy.switchArray={}end function initBroadcastView(self)self.broadcastViewProxy=BroadcastViewProxy:ins()
self.broadcastViewProxy:enter(g.sceneNameConst.mainScene)end
function initManeyItem(self)self.maneyItem=MainMoneyInfoItem:new()self.maneyItem:setPosition(ccp(585,595))
self:addWidget(self.maneyItem)g.util:adapterNodePosition(self.maneyItem,true)end
function initMainCopyDialog(self)self.mainCopyDialog=MainCopyDialog:new()self:addWidget(self.mainCopyDialog)
self.mainCopyDialog:setPosition(ccp(1015,130))g.util:adapterNodePosition(self.mainCopyDialog,false)end
function initMainHeroDialog(self)self.mainHeroDialog=MainHeroDialog:new()self:addWidget(self.mainHeroDialog)
end function initTown(self)self.town=MainTown:new({touchPriority=self:getTouchPriority()})self:addWidget(self.town)
end function initUserInfo(self)self.userinfo=MainUserInfo:new()self:addWidget(self.userinfo)g.util:adapterNodePosition(self.userinfo,true)
end function initMenu(self)self.menu=MainMenu:new()self:addWidget(self.menu)g.util:adapterNodePosition(self.menu,false)
end function initFuncMenu(self)self.funcMenu=FuncMenu:new()self:addWidget(self.funcMenu)g.util:adapterNodePosition(self.funcMenu,true)
end function initActivityMenu(self)self.activityMenu=ActivityMenu:new()self:addWidget(self.activityMenu)g.util:adapterNodePosition(self.activityMenu,true)
end function initNewMoreBtn(self)self.newMoreBtn=NewMoreBtn:new()self:addWidget(self.newMoreBtn)end
function createLayer(self,class)return class and class:new()or Layout:create()end
function dispose(self)MainTownBarrageProxy:leaveRoom()g.mainData.userdata:unbindSetter("level",self)
removeNotification(g.noteConst.MAIN_UI_VISIBLE,self)self:removeNoter()self:removeNote()if self.town then self.town:dispose()end
if self.userinfo then self.userinfo:dispose()end if self.menu then self.menu:dispose()end if self.newMoreBtn then self.newMoreBtn:dispose()end
if self.funcMenu then self.funcMenu:dispose()end if self.maneyItem then self.maneyItem:dispose()end if self.activityMenu then self.activityMenu:dispose()end
self.enFriendProxy=nil self.enChatProxy=nil if self.tipsMenuBtn then self.tipsMenuBtn:dispose()end if self.mainTipsMoreItem then self.mainTipsMoreItem:dispose()end
if self.stateTimer then g.timerManager:removeTimer(self.stateTimer)self.stateTimer=nil end
if self.openFuncTipsBtn then self.openFuncTipsBtn:dispose()end if self.activityNotifyTipsBtn then self.activityNotifyTipsBtn:dispose()end if self.mainHeroDialog then self.mainHeroDialog:dispose()end
if self.kuafuSecondaryPageLayout then self.kuafuSecondaryPageLayout:dispose()end if self.limitActivitySecondaryPageLayout then self.limitActivitySecondaryPageLayout:dispose()end self.actSevenDayProxy=nil
self.actSevenDayProxy2=nil self.actSevenDayProxy3=nil self.enShopProxy=nil self.copyProxy=nil self.enDialogProxy=nil
self.enLegionProxy=nil self.caiShenProxy=nil self.festivalActivityProxy=nil self.menu=nil self.newMoreBtn=nil
self.enterViewProxy=nil self.activityNotifyTipsBtn=nil self.openFuncTipsBtn=nil g.assetManager:removeSpriteFrameByName("UI_main")
super.dispose(self)end function regGuide(self)if not self._isShowEnd then return end if not self._isInitEnd then return end
if self.funcMenu~=nil and self.menu~=nil and self.activityMenu~=nil and not tolua.isnull(self.funcMenu)and not tolua.isnull(self.menu)and not tolua.isnull(self.activityMenu)then
self.funcMenu:regGuide()self.menu:regGuide()self.activityMenu:regGuide()end end
function initTimeScale(self)local ud=CCUserDefault:sharedUserDefault()local init_key=tostring(g.pid or"").."_default_speed10_init"
if not ud:getBoolForKey(init_key)then g.localDataManager:setNumber(g.pid..g.noteConst.NOTE_TIME_SCALE,10)
ud:setBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN,true)ud:setBoolForKey(init_key,true)ud:flush()end
local time_scale=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0 local speed_open=ud:getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
if speed_open then CCDirector:sharedDirector():getScheduler():setTimeScale(time_scale<=0 and 10 or time_scale)
else CCDirector:sharedDirector():getScheduler():setTimeScale(1)end g.util:performWithDelay(self,function(...)
if not g.layerManager.touchEffectLayer.quicken then g.layerManager.touchEffectLayer:addChild(QuickWindow:createWindow())
QuickWindow:addBindable()QuickWindow:addTouchEvent(g.layerManager.touchEffectLayer)QuickWindow:show()end
self:initSafetyRadarWindow()end,0)end
function initSafetyRadarWindow(self)if not g.layerManager.touchEffectLayer.safetyRadar then g.layerManager.touchEffectLayer:addChild(SafetyRadarWindow:createWindow())
SafetyRadarWindow:addTouchEvent(g.layerManager.touchEffectLayer)end end
function initForwardPurchase(self)if not g.mainData.actForwardPurchaseData:actForwardPurchaseIsOpen()then
return end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_FORWARD_PURCHASE,isShow=g.mainData.actForwardPurchaseData:checkActForwardPurchaseRP(),isAct=true})
local lastOpenTime=g.mainData.configData:getConfig("open_forward_purchase")if lastOpenTime and g.timeUtil:checkTimeIsToday(lastOpenTime)then
return end g.mainData.configData:setConfig("open_forward_purchase",g.timeManager:getServerTime())g.moduleManager.open(g.panelNameConst.actForwardPurchasePanel)
end function openCleanBattlePopup(self)if not g.mainData.cleanBattleData:isOpen()then return end if not g.mainData.cleanBattleData:isMatch()then
return end g.moduleManager.open(g.panelNameConst.cleanBattlePopupPanel)end
function openHolidayCardPopup(self)local actSevenDayProxy=ActHolidayCardProxy:ins()if actSevenDayProxy:isActivityOpen()then
return g.moduleManager.open(g.panelNameConst.actHolidayCardPanel)end end
function firstFight(self)Logger.showTrace("===========这里没有走么isFirstFightthenisFirstFightthenisFirstFightthen")
if self.copyProxy:isFirstFight(100101)then g.loadingManager:hideDataLoading("showLoginProtect")g.moduleManager.open(g.panelNameConst.copyPanel)
self:palyZhengYanTX()else g.loadingManager:hideMainLoading()end end
end end,true)
_R("game/modules/main/MainTestProxy",function(...) module(...,_SC"BaseProxy",_PS)i=0
function toString(a)return"MainTestProxy"end
function test(a)i=i+1;Logger.showTrace("iiiii",i)end
function essentialData(a)
return{g.mainData.userdata,g.mainData.legionData,g.mainData.formationData}
end
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/main/MainTestScene",function(...) module(...,_SU"BaseScene",_PS)
BattleManager=require("game.manager.BattleManager")
skillPowerManager=require("game.battle.fight.fightManager.SkillPowerManager"):ins()
fightProxy=require("game.battle.fight.FightProxy"):ins()
SafetyRadarProxy=_RM("safetyRadar.SafetyRadarProxy"):ins()
proxy=nil
function ctor(a,b)super.ctor(a,b)a.proxy=require("game.modules.main.MainTestProxy"):ins()end
function enterShow(a)a.proxy:checkDataAvialable(function(...)a:dataCb()end)end
function dataCb(a)
g.mainCoinBarManager:hide()
a:addContent()
a:addButtons()
a:addBindable()
a:addNoter()
a:sceneReady()
print("=====MaintestScene=====sceneReady======")
end
function addNoter(a)regNotification(g.noteConst.testNote,a.dealNotifier,a)end
function removeNoter(a)removeNotification(g.noteConst.testNote,a)end
function dispose(a)a:removeNoter();end
function dealNotifier(a)Logger.showTrace("dealNotification")end
_B(_M,"addBindable",2)
function dataChange(...)Logger.showTrace("当前的铜钱数量是：",g.mainData.userdata.copper)end
function addContent(a)
a.sprite=ImageView:create()
a.sprite:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,"big/big_bg_activity_rechargesignin.jpg"))
a.sprite:setAnchorPoint(ccp(0.5,0.5))
a.sprite:setPosition(ccp(a:getContentSize().width*0.5,320))
a.sprite:setScaleX(a:getContentSize().width/a.sprite:getContentSize().width)
a.sprite:setScaleY(a:getContentSize().height/a.sprite:getContentSize().height)
a:addWidget(a.sprite)
end
_B(_M,"showBtn",3415)
function addButtons(a)
local b=require("ui.Button")
local c={"jsonUI/publicSource/button/public_button_xuanqu.png","",""}
a.fightBtn=b:new{title=lang("fight"),onClick=a.fightBtnHandler2,
bgs=c,}
a:showBtn(a.fightBtn,ccp(100,500))
a.testBtn=b:new{title=lang("ok"),onClick=function()a:test_panel()end,bgs=c,}
a:showBtn(a.testBtn,ccp(100,400))
a.townBtn=b:new{title=lang("town"),onClick=function()a:townBtnHandler()end,bgs=c,}
a:showBtn(a.townBtn,ccp(100,300))
a.taskBtn=b:new{title=lang("task"),onClick=function()
a:copyBtnHandler(true)
end,bgs=c,}
a:showBtn(a.taskBtn,ccp(100,200))
a.heroBtn=b:new{title=lang("hero"),onClick=function()a:heroBtnHandler()end,bgs=c,}
a:showBtn(a.heroBtn,ccp(100,100))
a.bagBtn=b:new{title=lang("bag"),onClick=function()a:bagBtnHandler()end,bgs=c,}
a:showBtn(a.bagBtn,ccp(100,600))
a.chatBtn=b:new{title="xl控制",onClick=function()a:advConsoleBtnHandler()end,bgs=c,}
a:showBtn(a.chatBtn,ccp(250,100))
a.copyBtn=b:new{title=lang("copy"),onClick=function()a:copyBtnHandler()end,bgs=c,}
a:showBtn(a.copyBtn,ccp(250,200))
a.consoleBtn=b:new{title="控制",onClick=function()a:consoleBtnHandler()end,bgs=c,}
a:showBtn(a.consoleBtn,ccp(250,300))
a.commonPowerBtn=b:new{title="DEBUG",onClick=function()a:commonPowerBtnHandler()end,bgs=c,}
a:showBtn(a.commonPowerBtn,ccp(400,300))
a.singlePowerBtn=b:new{title="RELEASE",onClick=function()a:singlePowerBtnHandler()end,bgs=c,}
a:showBtn(a.singlePowerBtn,ccp(400,300))
a:resetPowerBtnStatus()
a.mailBtn=b:new{title="邮件",onClick=function()a:mailBtnHandler()end,bgs=c,}
a:showBtn(a.mailBtn,ccp(250,400))
a.arenaBtn=b:new{title="播放战报",onClick=function()
a:playBattle()
end,
bgs=c,}
a:showBtn(a.arenaBtn,ccp(250,500))
a.heroFormationBtn=b:new{title="阵容",onClick=function()a:heroFormationHandler()end,bgs=c,}
a:showBtn(a.heroFormationBtn,ccp(250,600))
a.arenaShopBtn=b:new{title="商店",onClick=function()a:shopBtnHandler()end,bgs=c,}
a:showBtn(a.arenaShopBtn,ccp(400,600))
local d=""
if not a.speedNum then
a.speedNum=1
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum)
end
a.newTownBtn=b:new{title="当前速度:"..a.speedNum,onClick=function()end,bgs=c,}
a:showBtn(a.newTownBtn,ccp(400,500))
a.yiShouBtn=b:new{title="加速",onClick=function()a:jiaSuBtnHandler()end,bgs=c,}
a:showBtn(a.yiShouBtn,ccp(400,400))
a.signInBtn=b:new{title="减速",onClick=function()a:jianSuBtnHandler()end,bgs=c,}
a:showBtn(a.signInBtn,ccp(850,500))
a.mineBtn=b:new{title="资源矿",onClick=function()a:mineBtnHandler()end,bgs=c,}
a:showBtn(a.mineBtn,ccp(400,100))
a.destinyBtn=b:new{title="减速",onClick=function()a:jianSuBtnHandler()end,bgs=c,}
a:showBtn(a.destinyBtn,ccp(550,400))
a.starBtn=b:new{title=lang("celebrity"),onClick=function()a:starBtnHandler()end,bgs=c,}
a:showBtn(a.starBtn,ccp(550,300))
a.starBtn=b:new{title=lang("tower"),onClick=function()a:towerBtnHandler()end,bgs=c,}
a:showBtn(a.starBtn,ccp(700,300))
a.starBtn=b:new{title=lang("语音测试"),onClick=function()a:voiceBtnHandler()end,bgs=c,}
a:showBtn(a.starBtn,ccp(700,200))
a.friendBtn=b:new{title="好友",onClick=function()a:friendBtnHandler()end,bgs=c,}
a:showBtn(a.friendBtn,ccp(550,200))
a.srBtn=b:new{title="SR:关",onClick=function()a:srBtnHandler()end,bgs=c,}
a:showBtn(a.srBtn,ccp(550,100))
a.vipBtn=b:new{title="VIP",onClick=function()a:vipBtnHandler()end,bgs=c,}
a:showBtn(a.vipBtn,ccp(400,200))
a.robTreasureBtn=b:new{title="夺宝",onClick=function()a:robTreasureBtnHandler()end,bgs=c,}
a:showBtn(a.robTreasureBtn,ccp(550,600))
a.tradeBtn=b:new{title="剧情",onClick=function()a:storyBtnHandler()end,bgs=c,}
a:showBtn(a.tradeBtn,ccp(700,100))
a.activityBtn=b:new{title="活动",onClick=function()a:activityBtnHandler()end,bgs=c,}
a:showBtn(a.activityBtn,ccp(700,600))
a.menuBtn=b:new{title="菜单",onClick=function()a:menuBtnHandler()end,bgs=c,}
a:showBtn(a.menuBtn,ccp(700,500))
a.handBookBtn=b:new{title="图鉴",onClick=function()a:handBookBtnHandler()end,bgs=c,}
a:showBtn(a.handBookBtn,ccp(700,400))
a.discoverBtn=b:new{title=lang("discover"),onClick=function()
g.moduleManager.open(g.sceneNameConst.discoverScene,nil,true)
end,
bgs=c,}
a:showBtn(a.discoverBtn,ccp(850,600))
a.buildListBtn=b:new{title="主城建筑列表",
onClick=function()a:buildListHandler()end,bgs=c,}
a:showBtn(a.buildListBtn,ccp(850,400))
a.visibleFightUIBtn=b:new{title="战斗ui:开",
onClick=function()a:visibleFightUIHandler()end,bgs=c,}
a:showBtn(a.visibleFightUIBtn,ccp(850,100))
a.buildListBtn=b:new{title="魔化",
onClick=function()a:drinkBtnHandler()end,bgs=c,}
a:showBtn(a.buildListBtn,ccp(850,300))
a.buildListBtn=b:new{title="官职",
onClick=function()a:positionBtnHandler()end,bgs=c,}
a:showBtn(a.buildListBtn,ccp(850,200))
a.levelRewardBtn=b:new{title="信息",
onClick=function()a:levelRewardBtnHandler()end,bgs=c,}
a:showBtn(a.levelRewardBtn,ccp(1000,200))
a.legionBtn=b:new{title=lang("legion"),onClick=function()a:LegionHandler()end,bgs=c,}
a:showBtn(a.legionBtn,ccp(1000,600))
a.raffleBtn=b:new{title=lang("raffle_name"),onClick=function()a:fightTest()end,bgs=c,}
a:showBtn(a.raffleBtn,ccp(1000,500))
a.raffleVipBtn=b:new{title="红将",onClick=function()a:vipRaffleHandler()end,bgs=c,}
a:showBtn(a.raffleVipBtn,ccp(100,0))
a.countryChooseBtn=b:new{title="征战",
onClick=function()a:countryChooseBtnHandler()end,bgs=c,}
a:showBtn(a.countryChooseBtn,ccp(1000,100))
a.wbBtn=b:new{title="世界boss",
onClick=function()a:wbBtnHandler()end,bgs=c,}
a:showBtn(a.wbBtn,ccp(1000,300))
a.rankBtn=b:new{title="排行榜",
onClick=function()a:rankBtnHandler()end,bgs=c,}
a:showBtn(a.rankBtn,ccp(1000,400))
a.sevenDayBtn=b:new{title="开宝箱",onClick=function()a:sevenDayBtnHandler()end,bgs=c,}
a:showBtn(a.sevenDayBtn,ccp(550,500))
a.swapBtn=b:new{title="阵营转换",onClick=function()a:swapHandler()end,bgs=c,}
a:showBtn(a.swapBtn,ccp(250,0))
a.caishenBtn=b:new{title="资源查找",onClick=function()a:findRes()end,bgs=c,}
a:showBtn(a.caishenBtn,ccp(400,0))
a.swapRedBtn=b:new{title="转换",onClick=function()a:swapRedHandler()end,bgs=c,}
a:showBtn(a.swapRedBtn,ccp(550,0))
a.topKingBtn=b:new{title="王者之巅",onClick=function()
g.moduleManager.open(g.panelNameConst.hunshiAltarPanel)
end,bgs=c,}
a:showBtn(a.topKingBtn,ccp(700,0))
a.topKingBtn=b:new{title="群雄逐鹿",onClick=function()
local a=require("game.struct.copy.CopyAccountDto")
local b=a:new()
b.type=a.TYPE_HUNT_DEER
b.friend={myInfo={name=g.mainData.userdata.uname,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
fc=g.mainData.heroFormationData:getFc()},
friendInfo={name=g.mainData.userdata.uname,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
fc=g.mainData.heroFormationData:getFc()}}
b.backCb=function()
g.moduleManager.close(g.panelNameConst.copySuccessPanel)
end
b.city_name=" 洛阳 (第1位)"
b.score=30
b.legion_score=500
b.quality=5
b.trace_reward={{50,0,1000}}
b.trace_score=1000
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})
end,bgs=c,}
a:showBtn(a.topKingBtn,ccp(850,0))
local e=""
local f=CCUserDefault:sharedUserDefault():getBoolForKey("testBattleNumber")or false
if f then
e="数据：开"
else
e="数据：关"
end
fightProxy:setFightTestState(f)
a.battleNumberBtn=b:new{title=e,onClick=function()a:battleNumberHandler()end,bgs=c,}
a:showBtn(a.battleNumberBtn,ccp(1000,0))
end
_B(_M,"sevenDayBtnHandler",1166)
function rankBtnHandler(a)
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.REBEL})
end
function wbBtnHandler(a)g.mainData.userdata.level=g.mainData.userdata.level+1 end
function countryChooseBtnHandler(a)
g.moduleManager.open(g.panelNameConst.actSignInFestivalPanel)
end
function levelRewardBtnHandler(a)
local b=g.mainData.userdata.fc-998
g.mainData.userdata:setFc(b)
g.fcChangeMotionItem:show()
end
function refineryHandler(a)g.moduleManager.open(g.panelNameConst.refineryPanel)end
function visibleFightUIHandler(a)
if fightProxy:getFightUIVisible()then
fightProxy:setFightUIVisible(false)
else
fightProxy:setFightUIVisible(true)
end
local b=""
if fightProxy:getFightUIVisible()then
b="战斗ui:开"
else
b="战斗ui:关"
end
a.visibleFightUIBtn:setTitleText(b)
end
_B(_M,"buildListHandler",1182)
function handBookBtnHandler(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel)end
function menuBtnHandler(a)
local b=string.format("<tp=1,c=fff8e0,fs=24,><>您确定将@|<tp=1,c=ff0000,fs=24,>【%s】@|<>加入黑名单吗？ @|","我就是我不一样的烟火")
g.alertSuspend:showRichTextAlert(b)
end
function activityBtnHandler(a)g.moduleManager.open(g.panelNameConst.limitLvGiftPanel,1)end
function robTreasureBtnHandler(a)g.moduleManager.open(g.sceneNameConst.robTreasureScene)end
function storyBtnHandler(a)g.moduleManager.open(g.panelNameConst.functionOpenPanel,{id=3})end
function towerBtnHandler(a)g.moduleManager.open(g.sceneNameConst.dotaScene,nil,true)end
function voiceBtnHandler(a)g.moduleManager.open(g.panelNameConst.voiceTestPanel)end
function starBtnHandler(a)g.tipsManager:removeAttributeChangeTips()end
function yiShouBtnHandler(a)g.moduleManager.open(g.panelNameConst.bossPanel)end
function jiaSuBtnHandler(a)
a.speedNum=a.speedNum+0.1
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum)
a.newTownBtn:setTitleText("当前速度:"..a.speedNum)
end
function jianSuBtnHandler(a)
a.speedNum=a.speedNum-0.1
if a.speedNum<=0.1 then
a.speedNum=0.1
end
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum)
a.newTownBtn:setTitleText("当前速度:"..a.speedNum)
end
_B(_M,"newTownBtnHandler",531)
function destinyBtnHandler(a)
require("game.modules.dialog.EnDialogProxy"):ins():showDialog(1,function()end)
end
function shopBtnHandler(a)g.moduleManager.open(g.panelNameConst.testShopPanel)end
function testSpine1(a)
local b=spine.SkeletonAnimation:createWithFile("spineRes/goblins/goblins-mesh.json","spineRes/goblins/goblins-mesh.atlas",1.0)
b:setSkin("goblin")
b:setAnimation(0,"walk",true)
b:setPosition(ccp(500,300))
a:addChild(b)
local c=1
local d={"goblin","goblingirl"}
local e=CCArray:create()
e:addObject(CCDelayTime:create(2))
e:addObject(CCCallFunc:create(function()
c=c+1;
if c>#d then c=1 end
local a=d[c]
b:setSkin(a)
end))
b:runAction(CCRepeatForever:create(CCSequence:create(e)))
end
function testSpine2(a)
a:removeAllChildrenWithCleanup(true)
local b=ImageView:create()
b:loadTexture("jsonUI/publicSource/bg/pubilc_bg_loading.jpg")
b:setAnchorPoint(ccp(0.5,0.5))
b:setPosition(ccp(568,320))
a:addWidget(b)
local function c(a)
local b=spine.SkeletonAnimation:createWithFile("spineRes/test/diaochan-spine.json","spineRes/test/"..a.."/diaochan-spine.atlas",1.0)
b:setAnimation(0,"stand",true)
b:setScale(0.09)
b:setTimeScale(2)
return b
end
local d=c(0.12)
d:setPosition(ccp(568,350))
a:addChild(d)
local e=false
local function f(a,b)
if b==TOUCH_EVENT_BEGAN then
print("---------======")
e=not e
if e then
d:resumeSchedulerAndActions()
else
d:pauseSchedulerAndActions()
end
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(f)
end
function testSpine(a)
SpineSprite=require("game.sprite.SpineSprite")
a._spineSp=SpineSprite:new("spineRes/spineboy.json","spineRes/spineboy.atlas",1.0)
a:addChild(a._spineSp)
a._spineSp:playAnimation("walk",true)
a._spineSp:setPosition(ccp(500,0))
end
function testSpine_(a)
local b=spine.SkeletonAnimation:createWithFile("spineRes/diaochan/diaochan-spine.json","spineRes/diaochan/diaochan-spine.atlas",1.0)
local c=b:setAnimation(0,"stand",true)
b:setPosition(ccp(800,0))
b:setScale(0.5)
c.timeScale=20
b:update(0)
a:addChild(b)
local d=spine.SkeletonAnimation:createWithFile("spineRes/diaochan/diaochan-spine.json","spineRes/diaochan/diaochan-spine.atlas",1.0)
local e=d:setAnimation(0,"stand",true)
d:setPosition(ccp(300,0))
d:setScale(0.1)
a:addChild(d)
end
function testSwichLoadingMation(a)
ARMATURE_URL="common/chuchangyunTX"
g.assetManager:loadRes(ARMATURE_URL)
a._armature=CCArmature:create("chuchangyunTX")
a._isHeEnd=false
local b=a._armature:getAnimation()
b:setSpeedScale(.05)
b:setMovementEventCallFunc(function(c,d,e)
if d==2 or d==1 then
if a._isHeEnd then return end
a._isHeEnd=true
b:pause()
b:play("chuchangyunTX_kai",-1,-1)
end
end)
a._armature:setPosition(ccp(568,320))
a._armature:setVisible(false)
a:addChild(a._armature)
a._isNotForceClose=true
a._armature:setVisible(true)
b:play("chuchangyunTX_he",-1,-1,1)
end
function testSpineScreenShot(a)
SpineSprite=require("game.sprite.SpineSprite")
local b=Layout:create()
a:addChild(b)
a._____temp=CCLayer:create()
b:addNode(a._____temp)
local c=SpineSprite:new("spineRes/diaochan/diaochan-spine.json","spineRes/diaochan/diaochan7.atlas",0.38)
a._____temp:addChild(c)
c:setPosition(ccp(568,0))
c:playAnimation("RAGE_HEAD")
local d=function()
local c=g.util:screenShot(a._____temp,g.config.fixSize.width,g.config.fixSize.height)
c:setAnchorPoint(ccp(0,0))
a:addChild(c)
a._____temp:removeFromParentAndCleanup(true)
b:setVisible(true)
end
end
function _testAllDb(a)
local b=0
local c=g.databaseManager
for d,e in pairs(getmetatable(c))do
print(d,e,"=====----key, var")
if type(e)=="table"then
for f,h in pairs(e)do
print(f,h,"=====---------key1, var1")
if type(h)=="table"then
if h.getAllIds then
h:getAllIds()
b=b+1
print(b,"======------cur num======------")
end
end
end
end
end
print(b,"===============total num")
end
function _testPeopleNum1(a,b)
local c=nil
local d=string.format("%04d",b)
c=string.sub(d,1,1)
c=string.sub(d,2,2)
c=string.sub(d,3,3)
c=string.sub(d,4,4)
end
function _testPeopleNum2(a,b)
local c={"0","0","0","0"}
local d=b
if d<9999 then
local e=tostring(d)
local f=g.stringUtil.utfStrToTable(e)
for h=1,#f do
local i=#f-(h-1)
c[#c-(h-1)]=f[i]
end
else
c={"9","9","9","9"}
end
local j=nil
for k=1,#c do
j=c[k]
end
end
function _testPeopleNum(a)
local b=100000
local c=9998
local d=CCDirector:getCurrentTime()
for e=1,b do
a:_testPeopleNum1(c)
end
print(CCDirector:getCurrentTime()-d,"shen time")
d=CCDirector:getCurrentTime()
for f=1,b do
a:_testPeopleNum2(c)
end
print(CCDirector:getCurrentTime()-d,"chao time")
end
function _calePhaseByMfile(a,b)
local c=0
local d=g.resFullPath.."/ArmatureRes/MagicEffect/"..b..".xml"
local e=io.open(d,"r")
if(e)then
local f=e:read("*a")
e:close()
local h="<f [^>%s]+[^>]*/>"
local i,j=0,0
while true do
i,j=string.find(f,h,i+1)
if i==nil then
break
end
local k=string.sub(f,i,j)
if string.find(k,'evt="HURT')then
c=c+1
end
end
else
Logger.showTrace("not found "..b..".xml")
end
return c
end
function _caleEffectPhase(a,b)
local c=true
local d=0
local e
for f,h in ipairs(b)do
for i,j in ipairs(h)do
if j==0 then break end
if g.databaseManager.effectReader:checkHasId(j)then
e=g.databaseManager.effectReader:getRowById(j)
if e.effect_tag then
d=d+a:_calePhaseByMfile(e.effect_tag)
end
else
Logger.showTrace("effect表中没有找到ID："..j)
c=false
end
end
end
return d,c
end
function _checkSkillPhase(a)
print("--------check start=========")
local b=g.databaseManager.skillReader:getAllIds()
local c,d,e
local f,h,i
local j=0
for k,l in pairs(b)do
c=g.databaseManager.skillReader:getRowById(l)
d=#c.phase_coef
e=0
f,h=a:_caleEffectPhase(c.EFFECT)
e=e+f
f,i=a:_caleEffectPhase(c.PROCESS)
e=e+f
if d~=e then
Logger.showTrace(string.format("%d技能对应的段位数不一致，策划：%d，美术：%d",l,d,e))
j=j+1
end
end
g.alertManager:showAlert(string.format("有%d个技能是段位数不一致的",j))
print("--------check end=========")
end
function copyBtnHandler(a,b)
a:_checkSkillPhase()
if true then return end
g.databaseManager.heroModelReader:getIdsByConditionStr('motion_id = "xiahoudun_nh"')
g.moduleManager.open(g.sceneNameConst.testFightScene)
if true then return end
CopyAccountDto=require("game.struct.copy.CopyAccountDto")
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_AWAKE_COPY
c.awakeCopyInfo={attackNumTips="攻打次数：10/11",assistTips="使用协助次数，无法获得奖励"}
c.myInfo={name="玩家名称",fc=1111}
c.friendInfo={name="玩家名称2",fc=2222}
c.fightResultHtmlArr={"11111","222222"}
c.lessNum=222
c.isLastShot=true
c.worldboss=1009
c.rebel_coin=1009
c.prestige=1009
c.damage=299
c.contribution=5000
c.resource={{999,0,1000},{1,0,1000}}
c.isFirstReward=false
c.starNum=3
c.copper=100
c.exp=3000
c.isRobSuccess=false
c.arena_coin=10000
c.oldRank=123
c.newRank=124
c.beChallengePlayerName="shen"
c.tower_coin=124
c.fame=124
c.worldTeamRewardInfoArr={}
table.insert(c.worldTeamRewardInfoArr,{title="获得积分：",rewardNum=1630,addNum="+14",tips="（奖励加成5%）"})
table.insert(c.worldTeamRewardInfoArr,{title="获得荣耀：",rewardType=g.priceTypeConst.COPPER,rewardId=0,rewardNum=1630,addNum="+15",tips="（奖励加成5%）"})
c.drop={{g.priceTypeConst.COPPER,0,3000},{g.priceTypeConst.GOLD,0,300000},{g.priceTypeConst.GOLD,0,300000}}
if not b then
c.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
else
c.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel)end
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
end
end
function mailBtnHandler(a)g.moduleManager.open(g.sceneNameConst.royalCityScene,nil,true)end
function signInBtnHandler(a)g.moduleManager.open(g.panelNameConst.actFirstGiftPanel)end
_B(_M,"mineBtnHandler",2)
function test_panel(a)
local b=require("game.modules.offLegion.EnOffLegionProxy"):ins()
b:enterOffLegionBattle()
end
_B(_M,"townBtnHandler",531)
function taskBtnHandler(a)
Logger.showTrace("task btn click")
g.moduleManager.open(g.panelNameConst.taskPanel)
end
function bagBtnHandler(a)
Logger.showTrace("bag btn click")
g.moduleManager.open(g.panelNameConst.act4YearMissionPanel)
end
function chatBtnHandler(a)Logger.showTrace("chat btn click")end
function heroBtnHandler(a)g.moduleManager.open(g.panelNameConst.fashionUnlockGiftOkPanel,{})end
function friendBtnHandler(a)
local b={union={{"heroname","unionname"},{"heroname","unionname"}},armMaster={{1,22},{2,44},{3,2},{4,5}},petBook={{1,-22},{2,-122},{3,2233},{4,3344}}}
g.tipsManager:showAttributeChangeTips(b)
end
function srBtnHandler(a)
if SafetyRadarProxy:getSrUIVisible()then
SafetyRadarProxy:setSrUIVisible(false)
else
SafetyRadarProxy:setSrUIVisible(true)
end
local b=""
if SafetyRadarProxy:getSrUIVisible()then
b="SR:开"
else
b="SR:关"
end
a.srBtn:setTitleText(b)
end
_B(_M,"vipBtnHandler",1189)
function fightBtnHandler2(a)BattleManager:ins():creatFight(-1)end
function commonPowerBtnHandler(a)
_G.ISFIGHTDEBUG=true
g.nativeUtil:showMemoryLabel(true)
skillPowerManager:change2SinglePower(true)
CCDirector:sharedDirector():setDisplayStats(true)
a:resetPowerBtnStatus()
if not(g.luaprofMenu and not tolua.isnull(g.luaprofMenu))then
local b=require("game.modules.console.ConsoleProxy"):ins()
local c=0
local d=CCLabelTTF:create("开始监测","","26")
local e=CCMenuItemLabel:create(d)
local f=0
local h=CCMenu:createWithItem(e)
e:registerScriptTapHandler(function()
c=c+1
if(c%2>0)then
d:setString("结束监测")
b:lpBegin()
else
b:lpStop()
d:setString("开始监测")
local a=io.open(CCFileUtils:sharedFileUtils():getWritablePath().."taskpro.csv","rb")
if(a)then
local e=a:read("*a")
a:close()
g.util:upLoadLog(e)
else
print("打开文件失败")
end
end
end)
CCDirector:sharedDirector():getRunningScene():addChild(h)
h:setPosition(1000,550)
h:setZOrder(999999)
g.luaprofMenu=h
end
g.luaprofMenu:setVisible(true)
end
function resetPowerBtnStatus(a)
a.commonPowerBtn:setVisible(skillPowerManager.IS_COMMUNAL_POWER)
a.singlePowerBtn:setVisible(not skillPowerManager.IS_COMMUNAL_POWER)
end
function singlePowerBtnHandler(a)
_G.ISFIGHTDEBUG=false
g.nativeUtil:showMemoryLabel(false)
CCDirector:sharedDirector():setDisplayStats(false)
skillPowerManager:change2SinglePower(false)
a:resetPowerBtnStatus()
g.luaprofMenu:setVisible(false)
end
_haha=0
function advConsoleBtnHandler(a)g.moduleManager.open(g.panelNameConst.mainLeoTestPanel)end
function consoleBtnHandler(a)g.moduleManager.open(g.panelNameConst.consolePanel)end
function arenaBtnHandler(a)
local b=require("game.modules.arenaCs.ArenaCsProxy"):ins()
local c=1499236838
local d={
ret="ok",
stage="attack",
team_id=10,
room_id=10,
pid=123456,
signup_time=0,
signup_num=100,
period_bgn_time=c-10,
period_end_time=c+3*60,
signup_bgn_time=c,
auto_signup_bgn_time=c+1*60,
fetch_reward_time=0,
signup_end_time=c+1*60+10,
attack_bgn_time=c+1.5*60,
attack_end_time=c+2*60,
reward_bgn_time=c+2.5*60,
reward_end_time=c+3*60,
cd_duration_before_end=0,
extra=
{}
}
b:setFake(d)
b:enterArenaCs(true)
end
function heroFormationHandler(a)g.moduleManager.open(g.sceneNameConst.formationScene)end
function drinkBtnHandler(a)g.moduleManager.open(g.panelNameConst.nationalSelectCountryPanel)end
function positionBtnHandler(a)g.moduleManager.open(g.panelNameConst.accountUpgradePanel)end
_B(_M,"LegionHandler",1812,"raffleHandler",1807,"vipRaffleHandler",1810,"swapHandler",1177)
function caishenHandler(a)
g.moduleManager.open(g.panelNameConst.activityFestivalCeremonyPanel)
end
_B(_M,"swapRedHandler",1178)
function battleNumberHandler(a)
if fightProxy:getFightTestState()then
CCUserDefault:sharedUserDefault():setBoolForKey("testBattleNumber",false)
fightProxy:setFightTestState(false)
else
CCUserDefault:sharedUserDefault():setBoolForKey("testBattleNumber",true)
fightProxy:setFightTestState(true)
end
local b=""
if fightProxy:getFightTestState()then
b="数据：开"
else
b="数据：关"
end
a.battleNumberBtn:setTitleText(b)
end
function findRes(a)g.moduleManager.open(g.panelNameConst.consolePanel,2)end
function playBattle(a)g.moduleManager.open(g.panelNameConst.consolePanel,3)end
function fightTest(a)g.moduleManager.open(g.panelNameConst.mainFightTestPanel)end end)
_R("game/modules/main/MainTownConst",function(...) module(...,const)
NOTE_MAIN_TOWN_MORE_BUTTON_BACK="note_main_town_more_button_back"
NOTE_MAIN_TOWN_MORE_BUTTON_BACK_TWO="note_main_town_more_button_back_two" end)
_R("game/modules/main/activityMenu/ActivityKingContendMenuBtn",function(...) module(...,_SM"main.menu.MainMenuBtn",_PS)
StageUnit=_RM"actKingContend.unit.StageUnit"
function ctor(a,b)
super.ctor(a,b)
a._timeUnit=StageUnit:new()
a:initMenuBtn()
end
_B(_M,"init",225,"addNoter",2,"removeNoter",2,"initMenuBtn",2)
function initLab(a)
a.Label_stage2=Label:create()
a.Label_stage2:setFontSize(20)
a.Label_stage2:setAnchorPoint(CCPoint(0.5,0))
a.Label_stage2:setTextHorizontalAlignment(2)
a.Label_stage2:setPosition(ccp(0,65))
a:addChild(a.Label_stage2)
end
_B(_M,"openTimer",5042)
function _tickTimeText(a)
a._stage,a.st=a._timeUnit:getCurClientStage()
if a._stage==g.actKingContendConst.ACT_OVER then
a.Label_stage2:setText(lang("finished"))
return
end
local b=a._timeUnit:getEndTime()
local c=a._timeUnit:getSurPlusTimeFormat(b)
if a._stage==g.actKingContendConst.TURN_OVER then
a.Label_stage2:setText(lang("finished"))
return
end
local d=a._timeUnit:getStageTimeTb()
local e=d[a._stage]
local f=e.end_time
local h=a._timeUnit:getSurPlusTimeFormat(f)
a.Label_stage2:setText(string.format(lang("translate_3543"),a._stage))
end
_B(_M,"stateChange",3622,"timeChange",3621,"backScene",137,"hideScene",167)
function dispose(a)
a:removeNoter()
a.Label_stage2=nil
if a._openTimeTicker then
g.timerManager:removeTimer(a._openTimeTicker)
a._openTimeTicker=nil
end
super.dispose(a)
end end)
_R("game/modules/main/activityMenu/ActivityMenu",function(...) module(...,_SU"BaseUI",_PS)
ActivityMenuBtn=_RM"main.activityMenu.ActivityMenuBtn"
ActivityOnlineMenuBtn=_RM"main.activityMenu.ActivityOnlineMenuBtn"
ActivityKingContendMenuBtn=_RM"main.activityMenu.ActivityKingContendMenuBtn"
ActivityMenuProxy=_RM"main.activityMenu.ActivityMenuProxy"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
OnlineFestivalResetProxy=_RM"onlineReward.OnlineFestivalResetProxy"
OnlineFestivalProxy=_RM"onlineReward.OnlineFestivalProxy"
OnlineOpenProxy=_RM"onlineReward.OnlineOpenProxy"
UIEffectUtil=_RU"UIEffectUtil"
MainTownConst=_RM"main.MainTownConst"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
function ctor(a)
super.ctor(a)
a.onlineBtns={}
a.onlineBtns[g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1]=true
a.onlineBtns[g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2]=true
a.onlineBtns[g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3]=true
a.proxy=ActivityMenuProxy:ins()
a.onlineFestivalResetProxy=OnlineFestivalResetProxy:ins()
a.onlineFestivalProxy=OnlineFestivalProxy:ins()
a.onlineFestivalResetProxy:setDbData()
a.onlineFestivalProxy:setDbData()
a:run()
end
function run(a)
if a.proxy:checkOpenOnline()then
a.onlineOpenProxy=OnlineOpenProxy:ins()
local b=function()a:initLayout()end
a.onlineOpenProxy:getInfoOnlineOpen(b)
else
a:initLayout()
end
end
function initLayout(a)
a:initTopBtnList()
a:initFiexBtn()
a:addNoter()
end
_B(_M,"setMenuOutSideClose",7568,"clearMenuRootLayout",2234)
function addNoter(a)
regNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a._setMenuRedPoint,a)
regNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET,a._resetTopBtn,a)
regNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK,a.closeSecondaryList,a)
g.mainData.userdata:bindSetter("level",a.updateGuideOfShouChong,a)
regNotification(g.noteConst.NOTE_ENTER_SHOUCHONG,a.updateGuideOfShouChong,a)
end
function removeNoter(a)
removeNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a)
removeNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET,a)
removeNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK,a)
g.mainData.userdata:unbindSetter("level",a)
removeNotification(g.noteConst.NOTE_ENTER_SHOUCHONG,a)
end
function _setMenuRedPoint(a,b)
local c=b.data
if not c["isAct"]then return end
local d=a.menuTab and a.menuTab[c["key"]]or nil
if d then
d:showRedPoint(c["isShow"])
d:showNewTips(c["isNew"])
d:playEffectBtnByState(c["isOpen"])
return
end
a:setRpState()
a:setKuafuRpState()
a:setLimitActivityRpState()
end
function _resetTopBtn(a,b)
a:closeSecondaryList()
a:removeTopBtn()
a:initTopBtnList()
a.topBtn3Tab={}
local c=a.proxy:getTopList3()
for d,e in ipairs(c)do
a:addTopBtn2(e,ccp(30-(d-1)*90,12),a.topBtn3Tab,a.panel_buttonBg_Up)
end
if a.isOpen then
a.topBtn2Tab1={}
a.topBtn2Tab2={}
local f=a.proxy:getTopList2()
local g=#f
local h=6-#a.proxy:getTopList3()
a.array1={}
a.array2={}
for i=1,h do
table.insert(a.array1,f[i])
end
if g>h then
for j=h+1,g do
table.insert(a.array2,f[j])
end
end
local k=-(90*#a.array1)
local l=-(90*#a.array2)
local m=30
local n=0
for o,p in ipairs(a.array1)do
m=30+(90*(o))
n=12
a:addTopBtn2(p,ccp(m,n),a.topBtn2Tab1,a.panel_buttonBg_Up)
end
for q,r in ipairs(a.array2)do
m=30+(90*(q-1))
n=-10
a:addTopBtn2(r,ccp(m,n),a.topBtn2Tab2,a.panel_buttonBg)
end
local s=false
local t=false
local u={}
u[1]=CCMoveTo:create(.01,ccp(k,74))
UIEffectUtil:playActionSequence(a.panel_buttonBg_Up,u)
local v={}
v[1]=CCMoveTo:create(.01,ccp(l,0))
UIEffectUtil:playActionSequence(a.panel_buttonBg,v)
end
if#a.proxy:getTopList2()==0 then
a.btn_out:setVisible(false)
a.btn_in:setVisible(false)
else
a.btn_in:setVisible(a.isOpen)
a.btn_out:setVisible(not a.isOpen)
end
end
_B(_M,"initTopBtnList",5924,"setOpenSwitchData",3849)
function initFiexBtn(a)
a.topBtn2Tab1={}
a.topBtn2Tab2={}
a.topBtn3Tab={}
a.isOpen=false
a.isMove=false
a.panel=g.baseJsonUI:new("UI_main_flex")
a.panel:setTouchEnabled(false)
a.btn_out=a.panel:getUIByName("Button_out")
a.btn_in=a.panel:getUIByName("Button_in")
a.panel_buttonBg=a.panel:getUIByName("Panel_buttonBg")
a.panel_buttonBg_Up=a.panel:getUIByName("Panel_buttonBg_Up")
a.img_rp=a.panel:getUIByName("Image_red")
a.btn_in:setVisible(false)
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setPosition(ccp(1050,330))
a.moveDelay1=0.5
local b=a.proxy:getTopList3()
for c,d in ipairs(b)do
a:addTopBtn2(d,ccp(30-(c-1)*90,12),a.topBtn3Tab,a.panel_buttonBg_Up)
end
if#a.proxy:getTopList2()==0 then
a.btn_out:setVisible(false)
end
a:setRpState()
a:setKuafuRpState()
end
function setRpState(a)a.img_rp:setVisible(a:checkFiexRedPoint())end
function checkFiexRedPoint(a)
if a.isOpen then return false end
for b,c in ipairs(a.proxy:getTopList2())do
local d=MenuButtonDto:new()
d:setData(c)
local e=g.mainRedPointManager:checkRedPointTypeById(d["btnName"])
if d["nodeId"]==0 or g.mainData.openSwitchData:isAlreadyOpen(d["nodeId"])then
if e["isShow"]or e["isNew"]then
return true
end
end
end
return false
end
function createTabEvent(a)
local b={}
b["Button_out"]=function()
if a.isMove then return end
a:setFiexBtnState()
a:addFiexBtn()
end
b["Button_in"]=function()
if a.isMove then return end
a:setFiexBtnState()
a:removeFiexBtn()
end
return b
end
function createTabSound(a)
local b={}
b["Button_out"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_in"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function addFiexBtn(a)
a.isMove=true
local b=a.proxy:getTopList2()
local c=#b
local d=6-#a.proxy:getTopList3()
a.array1={}
a.array2={}
for e=1,d do
table.insert(a.array1,b[e])
end
if c>d then
for f=d+1,c do
table.insert(a.array2,b[f])
end
end
local h=-(90*#a.array1)
local i=-(90*#a.array2)
local j=function(a,b)
a:setVisible(false)
local c=function()a:setVisible(true)end
g.util:performWithDelay(a,c,b)
end
local k=30
local l=0
for m,n in ipairs(a.array1)do
k=30+(90*(m))
l=12
a:addTopBtn2(n,ccp(k,l),a.topBtn2Tab1,a.panel_buttonBg_Up)
j(a.topBtn2Tab1[m],a.moveDelay1/(math.abs(h)/90)*m)
end
for o,p in ipairs(a.array2)do
k=30+(90*(o-1))
l=-10
a:addTopBtn2(p,ccp(k,l),a.topBtn2Tab2,a.panel_buttonBg)
j(a.topBtn2Tab2[o],a.moveDelay1/(math.abs(i)/90)*o)
end
local q=false
local r=false
local s={}
s[1]=CCMoveTo:create(a.moveDelay1,ccp(h,74))
s[2]=CCCallFunc:create(function()q=true
if r then a.isMove=false end end)
UIEffectUtil:playActionSequence(a.panel_buttonBg_Up,s)
local t={}
t[1]=CCMoveTo:create(a.moveDelay1,ccp(i,0))
t[2]=CCCallFunc:create(function()r=true
if q then a.isMove=false end end)
UIEffectUtil:playActionSequence(a.panel_buttonBg,t)
end
function removeFiexBtn(a)
a.isMove=true
local b=-(90*#a.array1)
local c=-(90*#a.array2)
local d=function(a,b)
g.util:performWithDelay(a,function()a:setVisible(false)end,b)
end
local e=#a.topBtn2Tab1
for f,h in ipairs(a.topBtn2Tab1)do
if h then
e=e-1
d(h,a.moveDelay1/(math.abs(b)/90)*e)
end
end
local i=#a.topBtn2Tab2
for j,k in ipairs(a.topBtn2Tab2)do
if k then
i=i-1
d(k,a.moveDelay1/(math.abs(c)/90)*i)
end
end
local l=function()
for b,c in ipairs(a.topBtn2Tab1)do
if c then
a.menuTab[c.dto["btnName"]]=nil
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
for d,e in ipairs(a.topBtn2Tab2)do
if e then
a.menuTab[e.dto["btnName"]]=nil
e:dispose()
e:removeFromParentAndCleanup(true)
end
end
a.topBtn2Tab1={}
a.topBtn2Tab2={}
end
local m=false
local n=false
local o={}
o[1]=CCMoveTo:create(a.moveDelay1,ccp(0,0))
o[2]=CCCallFunc:create(function()
m=true
if n then a.isMove=false l()end
end)
UIEffectUtil:playActionSequence(a.panel_buttonBg,o)
local p={}
p[1]=CCMoveTo:create(a.moveDelay1,ccp(0,74))
p[2]=CCCallFunc:create(function()
n=true
if m then a.isMove=false l()end
end)
UIEffectUtil:playActionSequence(a.panel_buttonBg_Up,p)
end
function setFiexBtnState(a)
a.btn_out:setVisible(a.isOpen)
a.btn_in:setVisible(not a.isOpen)
a.isOpen=not a.isOpen
a:setRpState()
end
_B(_M,"getBtnByNodeId",4129)
function addTopBtn(a,b,c,d)
local e=MenuButtonDto:new()
e:setData(b)
local f=a:getBtnByName(e["btnName"],b)
a.menuTab[e["btnName"]]=f
f:setPosition(c)
if not a.onlineBtns[e["btnName"]]then
local h=g.mainRedPointManager:checkRedPointTypeById(e["btnName"])
f:showRedPoint(h["isShow"])
f:showNewTips(h["isNew"])
f:playEffectBtnByState(h["isOpen"])
f:setSecondaryListCb(function(b)a:openSecondaryList(b)end)
end
a:addChild(f)
end
function addTopBtn2(a,b,c,d,e)
local f=MenuButtonDto:new()
f:setData(b)
local h=a:getBtnByName(f["btnName"],b)
a.menuTab[f["btnName"]]=h
h:setPosition(c)
if not a.onlineBtns[f["btnName"]]then
local i=g.mainRedPointManager:checkRedPointTypeById(f["btnName"])
h:showRedPoint(i["isShow"])
h:showNewTips(i["isNew"])
h:playEffectBtnByState(i["isOpen"])
h:setSecondaryListCb(function(b)a:openSecondaryList(b)end)
end
table.insert(d,h)
e:addChild(h)
end
function closeSecondaryList(a)sendNotification("closeSecondaryList")end
function openSecondaryList(a,b)
if b.btnName==g.menuConst.MAIN_MENU_XIANSHIHUODONG then
sendNotification("openLimitActivitySecondaryList",a.menuTab)
else
sendNotification("openKuafuSecondaryList",a.menuTab)
end
end
function setLimitActivityRpState(a)
if a.menuTab and a.menuTab[g.menuConst.MAIN_MENU_XIANSHIHUODONG]then
local b=a:checkLimitActivityRedPoint()
local c=a.menuTab[g.menuConst.MAIN_MENU_XIANSHIHUODONG]
if b["isShow"]then
c:showRedPoint(b["isShow"])
else
c:showRedPoint(false)
end
end
end
function checkLimitActivityRedPoint(a)
local b=a.proxy:getTopList12()
local c={}
for d,e in ipairs(b)do
local f=MenuButtonDto:new()
f:setData(e)
local h=g.mainRedPointManager:checkRedPointTypeById(f["btnName"])
if f["nodeId"]==0 or g.mainData.openSwitchData:isAlreadyOpen(f["nodeId"])then
if h["isShow"]or h["isOpen"]then
if not c["isShow"]then
c["isShow"]=h["isShow"]
end
if not c["isOpen"]then
c["isOpen"]=h["isOpen"]
end
end
end
end
return c
end
function setKuafuRpState(a)
if a.menuTab and a.menuTab[g.menuConst.MAIN_MENU_KUAFUZHENGBA]then
local b=a:checkKuafuRedPoint()
local c=a.menuTab[g.menuConst.MAIN_MENU_KUAFUZHENGBA]
if b["isShow"]then
c:showRedPoint(b["isShow"])
else
c:showRedPoint(false)
end
if b["isOpen"]then
c:playEffectBtnByState(b["isOpen"])
else
c:playEffectBtnByState(false)
end
end
end
function checkKuafuRedPoint(a)
if a.isOpenKuafu then return{}end
local b=a.proxy:getTopList11()
local c={}
for d,e in ipairs(b)do
local f=MenuButtonDto:new()
f:setData(e)
local h=g.mainRedPointManager:checkRedPointTypeById(f["btnName"])
if f["nodeId"]==0 or g.mainData.openSwitchData:isAlreadyOpen(f["nodeId"])then
if h["isShow"]or h["isOpen"]then
if not c["isShow"]then
c["isShow"]=h["isShow"]
end
if not c["isOpen"]then
c["isOpen"]=h["isOpen"]
end
end
end
end
return c
end
function getBtnByName(a,b,c)
if a.onlineBtns[b]then
return ActivityOnlineMenuBtn:new(c)
elseif b==g.menuConst.MAIN_MENU_KINGCONTEND then
return ActivityKingContendMenuBtn:new(c)
else
return ActivityMenuBtn:new(c)
end
end
_B(_M,"createInstance",239,"backScene",2,"hideScene",2,"removeTopBtn",4258)
function updateGuideOfShouChong(a,b)
if a.menuTab==nil then
return
end
if b~=nil and type(b)~="number"and type(b.data)~="number"and b.data.isShow==false then
a:hideHand()
return
end
local c=g.menuConst.MAIN_MENU_SHOUCHONG
a.curGuide=g.menuConst.MAIN_MENU_SHOUCHONG
local d=a.menuTab[c]
if g.guideManager:checkHasCompleteByOnceGuideId(10501)==false and
g.guideManager:getMainGuideRunningState()==false and d~=nil and g.mainData.userdata.level<=9 and g.mainData.userdata.level>=7
and g.mainData.userdata.gold_recharge_accum_all==0 then
Logger.showInfo("MAIN_MENU_FUBEN---")
local e=d:getSize()
local f,h=d:getPosition()
local i=d:getParent():convertToWorldSpace(ccp(f,h+e.height/2))
i=g.util:adapterPosition(i,false)
a:showGuideFrame(d,e.width,e.height)
return
end
a:hideHand()
end
_B(_M,"showGuideFrame",6590)
function hideHand(a)
Logger.showInfo("hideHand----")
if a._guideFrameHandUI~=nil and not tolua.isnull(a._guideFrameHandUI)then
a._guideFrameHandUI:hideHand()
a._guideFrameHandUI:hideArmature()
end
end
function regGuide(a)
if a._guideDto==nil then
a:updateGuideOfShouChong()
end
end
function dispose(a)
a.onlineFestivalResetProxy=nil
a.onlineFestivalProxy=nil
a.onlineOpenProxy=nil
a.proxy=nil
if a._guideFrameHandUI~=nil and not tolua.isnull(a._guideFrameHandUI)then
a._guideFrameHandUI:dispose()
a._guideFrameHandUI=nil
end
a:removeTopBtn()
a:removeNoter()
a:clearMenuRootLayout()
super.dispose(a)
end end)
_R("game/modules/main/activityMenu/ActivityMenuBtn",function(...) module(...,_SM"main.menu.MainMenuBtn",_PS)
_B(_M,"init",225)
function playEffectBtnByState(a,b)
if b and a.effectBtn then
a.effectBtn:play()
elseif a.effectBtn then
a.effectBtn:play()
a.effectBtn:stop()
end
end
_B(_M,"dispose",224) end)
_R("game/modules/main/activityMenu/ActivityMenuProxy",function(...) module(...,_SC"BaseProxy",_PS)
MenuButtonDto=_RM"main.menu.MenuButtonDto"
OnlineOpenProxy=_RM"onlineReward.OnlineOpenProxy"
OnlineFestivalResetProxy=_RM"onlineReward.OnlineFestivalResetProxy"
OnlineFestivalProxy=_RM"onlineReward.OnlineFestivalProxy"
ActFirstGiftProxy=_RM"actFirstGift.ActFirstGiftProxy"
ActMoreGoldProxy=_RM"activity.actMoreGold.ActMoreGoldProxy"
ActRechargeDoubleProxy=_RM"activity.actRechargeDouble.ActRechargeDoubleProxy"
ActivityMergeProxy=_RM"activityMergeServer.ActivityMergeProxy"
ActForwardPurchaseProxy=_RM"activity.actForwardPurchase.ActForwardPurchaseProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.onlineOpenProxy=OnlineOpenProxy:ins()
a.onlineFestivalResetProxy=OnlineFestivalResetProxy:ins()
a.onlineFestivalProxy=OnlineFestivalProxy:ins()
a.actRechargeDoubleProxy=ActRechargeDoubleProxy:ins()
a.actForwardPurchaseProxy=ActForwardPurchaseProxy:ins()
a.second=g.timeUtil:getSecondByString(g.openServerTime)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_FULIFANGSONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RETURN)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_QIRIHUODONG]=function()if g.SDKUtil.getAppleReviewState()then return false end return a:checkQiRiButttonShow()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_QIRIHUODONG2]=function()
if g.mainData.userdata.open_carnival2_close then
return false
end
if g.SDKUtil.getAppleReviewState()then return false end
return a:checkQiRiButttonShow2()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_QIRIHUODONG3]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return a:checkQiRiButttonShow3()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1]=function()return a:checkFestivalOnlineReset()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2]=function()return a:checkFestivalOnline()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3]=function()
if a:checkOpenOnline()then
local b=a.onlineOpenProxy:getTimeLessSec()
return b~=nil
else
return false
end
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SHOUCHONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
a.actFirstGiftProxy=ActFirstGiftProxy:ins()
local b=a.actFirstGiftProxy:getDbLen()
local c=nil
for d=1,b do
c=a.actFirstGiftProxy:checkIsReceieved(d)
if c~=1 then
a.actFirstGiftProxy:getRpState()
return true
end
end
return false end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_KAIFUZHANLI]=function()
a.fightForceBtnIsShow=a:checkFightForceBtnIsShow()
return a.fightForceBtnIsShow end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DENGJILIBAO_1]=function(b)return a:checkLimitLevelGiftIsOpen(b)end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DENGJILIBAO_2]=function(b)return a:checkLimitLevelGiftIsOpen(b)end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DENGJILIBAO_3]=function(b)return a:checkLimitLevelGiftIsOpen(b)end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DENGJILIBAO_4]=function(b)return a:checkLimitLevelGiftIsOpen(b)end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SHANDANGCHONGZHI]=function()return a:checkRechargeBackIsOpen()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_MINGXINGPEIWAN]=function()
if g.SDKUtil.getAppleReviewState()
or g.mainData.starLevelData:isopen()==false
then return false end
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_TUIJIANZHENRONG]=function()
return g.databaseManager.currentConfigReader:getMainBtnFormationLv()>g.mainData.userdata.level
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_CAISHEN]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_MILLIONQUIZ]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if g.mainData.userdata.activity_answer_close then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MILLIONQUIZ)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_LOGIN_REWARD_RETURN]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityLoginRewardReData:isOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_JIERIHUODONG1]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_JIERIHUODONG2]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL2)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_JIERIHUODONG3]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL3)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HONGBAODAFANGSONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_REDBG)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DIANFENGDUIJUE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.arenaCsData.isClose==false
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_NEWYEAR]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEWYEAR)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SUIMOQIANDAO]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HAPPYLOTTERY]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if g.mainData.actHappyLotteryData:getSeverIsOpen()then
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)
else
return false
end
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SONGWUWANYUANBAO]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if not ActMoreGoldProxy:ins():actLoginGiveGoldIsOpenByTime()then
return false
end
return ActMoreGoldProxy:ins():checkEnterBtnIsShow()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_YUANXIAOHUODONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_YUANXIAO)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_QINGRENJIEHUODONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_VALENTINE)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_CHOUZHUANGBEI]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_KUAFUZHENGBA]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return true
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_QUNXIONGZHENGBA]=function()
if g.SDKUtil.getAppleReviewState()then return false end
local a=g.mainData.worldSoloData:getTeamId()
return a>0
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_LEGIONCROSSBATTLE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.legionCrossData:checkCanShow()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SHOUJIBANGDING]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actBindingData:isShow()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ZHANGHAOBANGDING]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.loginHash.quickReg==1
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_KUAFUZIYUANKUANG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return not g.mainData.userdata.world_mine_close
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_TEAM_BATTLE_CS]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return not g.mainData.userdata.worldtrinity_close
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HUIGUIYOULI]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityBackData:isBackOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_CHONGZHISHUANGBEI]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return a.actRechargeDoubleProxy:checkActIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_WANGZHEZHIDIAN]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.topKingData:getIsShowTopKing()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_WANGZHEZHENGCHENG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_MONSTER_NIAN]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTPOWERWHEEL]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if g.mainData.actPowerWheelData:getSeverIsOpen()then
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER_WHEEL)
else
return false
end
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACT_MERGE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActivityMergeProxy:ins():isActMergeShow()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HUNTDEER]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.huntDeerData:checkCanShow()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_NATIONAL_WAR]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.nationalWarData:nationalWarIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_UNIFY_WORLD]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.unifyWorldData:unifyWorldIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_FIRST_RIDE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.firstRideData:firstRideIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HEROGOLDTASK]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.heroGoldTaskData.isok
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACT_3K_CELEBRATION]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_3K_CELEBRATION_CONFIG)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACT_FESTIVAL_CEREMONY]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityFestivalCeremonyData:checkIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACT_TK_CEREMONY]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityTKCeremonyData:checkIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_FIREWORK]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityFireworkData:checkIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_CAKE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityCakeData:checkIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_SAVE_GOLD]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if not g.mainData.activitySaveGoldData:checkIsOpen()then return false end
return g.mainData.activitySaveGoldData:isCanRebate()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_CHICKENCITY]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return not g.mainData.userdata.chickencity_close
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_COUPLETS]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_COUPLETS)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_SURVEY]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SURVEY)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_LANTERNRIDDLE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LANTERNRIDDLES_CONFIG)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_TRIAL_ROAD]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.trialRoadData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_4YEAR]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actPhotoData:actPhotoIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_FORWARD_PURCHASE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actForwardPurchaseData:actForwardPurchaseIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_ACTIVITY_FAMOUSRAFFLE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actFamousraffleData:actFamousRaffIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.NEW_SANGUO_QINGDIAN]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityNewTKCeremonyData:checkIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_BINGO]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actBingoData:isOpen(true)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DOUBLEGIFT]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actDoubleGiftData:isOpen(true)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_KINGCONTEND]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actKingContendData:isOpen(true)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_BAGUA]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actBaguaData:actBaguaIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_XIANSHIHUODONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return a:checkLimitActivityIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVE_CELEBRATION]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HEROESTREASURE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actHeroesTreasureData:isOpen(true)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SIXYEAR]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actSixYearData:isOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_WANGYEHUODONG]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.webActivityData:checkIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_DAILYFUNDDRAW]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actDailyFundDrawData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_HUNSHI_RAFFLE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityHunshiRaffleData:actHunshiRaffIsOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_LIULANQI]=function()
return g.advertiseManager:getBShowAct()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_ACTIVE_TASK_SHOP]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activeTaskShopData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_RECHARGE_GIFT_DRAW]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activtyRechargeGiftDrawData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_HUNSHIXILIAN_ACT]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityHunshixilianActData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_CLANBATTLE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.cleanBattleData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_SECRET_PASS]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activitySecretPassData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_8YEARS]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actEightYearsData:isOpen(true)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_FANTASY_TREASURE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
local a=g.mainData.activityFantasyTreasureData:isFunctionOpen()
return a
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_TIME_MACHINE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.timeMachineData:isMainMenuOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_COUNSELLORXILIAN_ACT]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityCounsellorxilianActData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_9YEARS]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_9YEARS)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_BATTLEPASS_OPTIONAL]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.BATTLEPASS_OPTIONAL)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_ALLSERVERGIFT]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actAllServerGiftData:isFunctionOpen()
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_TOPANIMAL_RECUIT]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TOPANIMAL_RECRUIT)
end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ACTIVITY_TOPANIMAL_RECHARGE]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TOPANIMAL_RECHARGE)
end
g.mainData.userdata:bindSetter("level",a._levelChange,a)
end
function _levelChange(a,b)
if a:checkFightForceBtnIsShow()then
if not a.fightForceBtnIsShow then
a.fightForceBtnIsShow=true
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
return
end
end
a:_levelChangeCheckNewBtnShow()
end
function _levelChangeCheckNewBtnShow(a)
local b=g.mainData.userdata.level
local c=g.databaseManager.mainMenuButtonReader:getRowById(2)
for d=1,c["button_number"]do
if c["button_"..d][7]==b then
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
return
end
end
for _,_rid in ipairs({8,3,11,12})do local e=g.databaseManager.mainMenuButtonReader:getRowById(_rid)
if e and e["button_number"]then for f=1,e["button_number"]do
if e["button_"..f]and e["button_"..f][7]==b then
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
return
end
end end end
end
function getTopList3(a)
local b={}
local c=g.databaseManager.mainMenuButtonReader:getRowById(8)
for d=1,c["button_number"]do
if a:checkBtnShowByBtnData(c["button_"..d])==nil or a:checkBtnShowByBtnData(c["button_"..d])then
table.insert(b,c["button_"..d])
end
end
return b
end
function getTopList2(a)
local b={}
local c=g.databaseManager.mainMenuButtonReader:getRowById(3)
for d=1,c["button_number"]do
if a:checkBtnShowByBtnData(c["button_"..d])==nil or a:checkBtnShowByBtnData(c["button_"..d])then
table.insert(b,c["button_"..d])
end
end
return b
end
_B(_M,"getTopList",6284)
function getTopList11(a)
if g.SDKUtil.getAppleReviewState()then
return{}
end
local b={}
local c=g.databaseManager.mainMenuButtonReader:getRowById(11)
for d=1,c["button_number"]do
if a:checkBtnShowByBtnData(c["button_"..d])==nil or a:checkBtnShowByBtnData(c["button_"..d])then
table.insert(b,c["button_"..d])
end
end
return b
end
function getTopList12(a)
local b={}
local c=g.databaseManager.mainMenuButtonReader:getRowById(12)
for d=1,c["button_number"]do
if a:checkBtnShowByBtnData(c["button_"..d])==nil or a:checkBtnShowByBtnData(c["button_"..d])then
table.insert(b,c["button_"..d])
end
end
return b
end
function checkLimitActivityIsOpen(a)local b=a:getTopList12()return#b>0 end
_B(_M,"checkBtnShowByBtnData",5399)
function checkFestivalOnlineReset(a)
if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE_RESET)then
local b=a.onlineFestivalResetProxy:getTimeLessSec()
return b~=nil
else
return false
end
end
function checkFestivalOnline(a)
if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE)then
local b=a.onlineFestivalProxy:getTimeLessSec()
return b~=nil
else
return false
end
end
_B(_M,"checkOpenOnline",5934,"checkQiRiButttonShow",4104)
function checkQiRiButttonShow2(a)
local b=a:getOpenServerDay()
local c=g.databaseManager.activityOpenCarnival2:getRowById(1)
if b<c["day"]-1 then
return false
end
if b>c["reward_end_time"]then
return false
end
return true
end
function checkQiRiButttonShow3(a)
local b=g.mainData.userdata.open_carnival3_info
if not b or b["close"]then
return false
end
local c=b["time"]
local d=g.timeManager:getServerTime()-1
local e=d-c
local f=math.ceil(e/(86400))
local h=g.databaseManager.activityOpenCarnival3:getRowById(1)
if f<0 then
return false
end
if f>h["reward_end_time"]then
return false
end
return true
end
function getOpenServerDay(a)
local b=0
local c=g.timeManager:getServerTime()
local d=c-g.timeUtil:getToday0AmTimeStamp(a.second)
return math.ceil(d/86400)
end
_B(_M,"checkFightForceBtnIsShow",7438)
function checkLimitLevelGiftIsOpen(a,b)
a.dto=MenuButtonDto:new()
a.dto:setData(b)
local c=g.mainData.userdata.level
if a.dto.linkData and c>=a.dto.linkData then
if g.mainData.limitLvGiftData:getLimitLvGiftByLv(a.dto.linkData)then
return true
end
end
return false
end
function checkRechargeBackIsOpen(a)
if g.SDKUtil.getAppleReviewState()then return false end
local b=require("game.modules.actRemove.ActRemoveRechargeProxy"):ins()
return b:checkCanOpenPanel()
end end)
_R("game/modules/main/activityMenu/ActivityOnlineMenuBtn",function(...) module(...,_SM"main.menu.MainMenuBtn",_PS)
OnlineFestivalProxy=_RM"onlineReward.OnlineFestivalProxy"
OnlineFestivalResetProxy=_RM"onlineReward.OnlineFestivalResetProxy"
OnlineOpenProxy=_RM"onlineReward.OnlineOpenProxy"
function ctor(a,b)
super.ctor(a,b)
a.db=nil
a:initTime()
local c=function(b,c,d)
a.onlineData=b
a:addNoter()
if c and c>0 then
a:_refreshTimeChange(c)
elseif c~=nil then
a:showRedPoint(true)
end
end
if a.dto["btnName"]==g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1 then
a.onlineRewardProxy=OnlineFestivalResetProxy:ins()
a.onlineRewardProxy:getInfoOnlineFestivalReset(c)
end
if a.dto["btnName"]==g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2 then
a.onlineRewardProxy=OnlineFestivalProxy:ins()
a.onlineRewardProxy:getInfoOnlineFestival(c)
end
if a.dto["btnName"]==g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3 then
a.onlineRewardProxy=OnlineOpenProxy:ins()
a.onlineRewardProxy:getInfoOnlineOpen(c)
end
end
_B(_M,"init",225)
function initTime(a)
a.time=g.baseNumberImage:new(g.numberImageConst.ONLINE_TIME_TYPE,0)
a.time:setPosition(ccp(0,-5))
a.time:setAnchorPoint(CCPoint(0.5,1))
a:addChild(a.time)
a.time:setText("00:00:00")
a.time:setScale(0.8)
end
function addNoter(a)
regNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,a.stateChange,a)
regNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,a.timeChange,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,a)
removeNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,a)
end
_B(_M,"stateChange",3622,"timeChange",3621)
function _refreshTimeChange(a,b)
if not b or b<0 then b=0 end
a.time:setText(g.timeUtil:getTimeString(b))
end
_B(_M,"backScene",137,"hideScene",167)
function dispose(a)
a:removeNoter()
a.time=nil
super.dispose(a)
end end)
_R("game/modules/main/activityMenu/EnActivityMenuProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActivityMenuProxy=_RM"main.activityMenu.ActivityMenuProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.second=g.timeUtil:getSecondByString(g.openServerTime)
a.proxy=ActivityMenuProxy:ins()
end
function openActFcPanel(a)
if a.proxy:checkFightForceBtnIsShow()then
g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_12)
else
local b=g.databaseManager.actBattleConfigReader:getRowById(1)
local c=g.timeUtil:getToday0AmTimeStamp(a.second)+b["button_close"]*24*60*60
local d=g.timeManager:getServerTime()
if c>d then
g.alertSuspend:showAlert(lang("newYear_5"))
else
g.alertSuspend:showAlert(lang("ui_1718"))
end
end
end
function checkFightForceBtnIsShow(a)return a.proxy:checkFightForceBtnIsShow()end
function openSenvenDay2Panel(a)
if a.proxy:checkQiRiButttonShow2()then
g.moduleManager.open(g.panelNameConst.actSevenDayTwoPanel)
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function openThirtyDayPanel(a)
if a.proxy:checkQiRiButttonShow3()then
g.moduleManager.open(g.panelNameConst.actThirtyDayPanel)
else
local b=g.mainData.userdata.open_carnival3_info
if not b or b["close"]then
g.alertSuspend:showAlert(lang("ui_1718"))
return
end
local c=b["time"]
local d=g.timeManager:getServerTime()-1
local e=d-c
local f=math.ceil(e/(86400))
local h=g.databaseManager.activityOpenCarnival3:getRowById(1)
if f<0 then
g.alertSuspend:showAlert(lang("ui_1718"))
elseif f>h["reward_end_time"]then
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
end
function openActivitySurvey(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SURVEY)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SURVEY):getRowById(1)
local c={}
local d=g.config.screenSize
c.url=b.web_link
c.webW=d.width
c.webH=d.height
c.webPx=0
c.webPy=0
c.showCloseBtn="1"
c.showBg="0"
g.SDKUtil.openCustomWebView(c)
end end)
_R("game/modules/main/activityMenu/LimitActivitySecondaryPageLayout",function(...) module(...,_SU"BaseUI",_PS)
ActivityMenuBtn=_RM"main.activityMenu.ActivityMenuBtn"
ActivityMenuProxy=_RM"main.activityMenu.ActivityMenuProxy"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
_B(_M,"dispose",167,"ctor",2408)
function addNoter(a)
regNotification("openLimitActivitySecondaryList",a.openSecondaryList,a)
regNotification("closeSecondaryList",a.closeSecondaryList,a)
end
function removeNoter(a)
removeNotification("closeSecondaryList",a)
removeNotification("openLimitActivitySecondaryList",a)
end
function closeSecondaryList(a)
if a.isOpenLimitActivity then
a:closeLimitActivitySecondaryList()
a.isOpenLimitActivity=false
end
end
function openSecondaryList(a,b)
if a.isOpenLimitActivity or b==nil then
a:closeLimitActivitySecondaryList()
a.isOpenLimitActivity=false
else
a:openLimitActivitySecondaryList(b.data)
a.isOpenLimitActivity=true
end
end
_B(_M,"setData",1526,"setMenuOutSideClose",7568,"clearMenuRootLayout",2948)
function openLimitActivitySecondaryList(a,b)
local c=a.proxy:getTopList12()
if(#c==0)then
g.alertSuspend:showAlert(lang("translate_3427"))
return
end
if a.isOpenMove then return end
a.isOpenMove=true
a:setMenuOutSideClose(true,function()a:openSecondaryList()end)
a.menuTab=b
local d,e=a.menuTab[g.menuConst.MAIN_MENU_XIANSHIHUODONG]:getPositionX(),a.menuTab[g.menuConst.MAIN_MENU_XIANSHIHUODONG]:getPositionY()
local f=g.resPathConst.PublicSource.."bg/public_bg_legend.png"
a.img_bg=ImageView:create()
a.img_bg:setAnchorPoint(CCPoint(1,1));
a.img_bg:loadTexture(f)
a.img_bg:setPosition(ccp(d+80,e))
a.img_bg:setScale9Enabled(true)
a.img_bg:setCapInsets(CCRect(19,37,2,2))
a:addChild(a.img_bg)
a.topLimitActivityBtns={}
local h=8
for i,j in ipairs(c)do
local k=-(100*math.floor((i-1)%h)+60)
local l=-(math.ceil((i)/h)*90+20)
a:addTopBtn2(j,ccp(k,l),a.topLimitActivityBtns,a.img_bg)
end
local m=820
local n=120
if#c<h then
m=#c*100+20
else
n=math.ceil((#c)/h)*90+40
end
a.img_bg:setSize(CCSizeMake(m,n))
end
function closeLimitActivitySecondaryList(a)
if not a.isOpenMove or not a.topLimitActivityBtns then return end
local b=function()
a:setMenuOutSideClose(false)
for b,c in ipairs(a.topLimitActivityBtns)do
if c and c.dto then
a.menuTab[c.dto["btnName"]]=nil
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.topLimitActivityBtns=nil
if a.img_bg then
a.img_bg:removeFromParentAndCleanup(true)
a.img_bg=nil
a.isOpenMove=false
end
end
g.util:performWithDelay(a,b,0.02)
end
_B(_M,"addTopBtn2",7365,"getBtnByName",1053,"createInstance",239) end)
_R("game/modules/main/activityMenu/SecondaryPageLayout",function(...) module(...,_SU"BaseUI",_PS)
ActivityMenuBtn=_RM"main.activityMenu.ActivityMenuBtn"
ActivityMenuProxy=_RM"main.activityMenu.ActivityMenuProxy"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
_B(_M,"dispose",167,"ctor",2408)
function addNoter(a)
regNotification("openKuafuSecondaryList",a.openSecondaryList,a)
regNotification("closeSecondaryList",a.closeSecondaryList,a)
end
function removeNoter(a)
removeNotification("closeSecondaryList",a)
removeNotification("openKuafuSecondaryList",a)
end
function closeSecondaryList(a)
if a.isOpenKuafu then
a:closeKuaFuSecondaryList()
a.isOpenKuafu=false
end
end
function openSecondaryList(a,b)
if a.isOpenKuafu or b==nil then
a:closeKuaFuSecondaryList()
a.isOpenKuafu=false
else
a:openKuafuSecondaryList(b.data)
a.isOpenKuafu=true
end
end
_B(_M,"setData",1526,"setMenuOutSideClose",7568,"clearMenuRootLayout",2948)
function openKuafuSecondaryList(a,b)
local c=a.proxy:getTopList11()
if(#c==0)then
g.alertSuspend:showAlert(lang("translate_1865"))
return
end
if a.isOpenMove then return end
a.isOpenMove=true
a:setMenuOutSideClose(true,function()a:openSecondaryList()end)
a.menuTab=b
local d,e=a.menuTab[g.menuConst.MAIN_MENU_KUAFUZHENGBA]:getPositionX(),a.menuTab[g.menuConst.MAIN_MENU_KUAFUZHENGBA]:getPositionY()
local f=g.resPathConst.PublicSource.."bg/public_bg_legend.png"
a.img_bg=ImageView:create()
a.img_bg:setAnchorPoint(CCPoint(1,1));
a.img_bg:loadTexture(f)
a.img_bg:setPosition(ccp(d+80,e))
a.img_bg:setScale9Enabled(true)
a.img_bg:setCapInsets(CCRect(19,37,2,2))
a:addChild(a.img_bg)
a.topkaufuBtns={}
local h=6
for i,j in ipairs(c)do
local k=-(100*math.floor((i-1)%h)+60)
local l=-(math.ceil((i)/h)*90+20)
a:addTopBtn2(j,ccp(k,l),a.topkaufuBtns,a.img_bg)
end
local m=620
local n=120
if#c<h then
m=#c*100+20
else
n=math.ceil((#c)/h)*90+40
end
a.img_bg:setSize(CCSizeMake(m,n))
end
function closeKuaFuSecondaryList(a)
if not a.isOpenMove or not a.topkaufuBtns then return end
local b=function()
a:setMenuOutSideClose(false)
for b,c in ipairs(a.topkaufuBtns)do
if c and c.dto then
a.menuTab[c.dto["btnName"]]=nil
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.topkaufuBtns=nil
if a.img_bg then
a.img_bg:removeFromParentAndCleanup(true)
a.img_bg=nil
a.isOpenMove=false
end
end
g.util:performWithDelay(a,b,0.02)
end
_B(_M,"addTopBtn2",7365,"getBtnByName",1053,"createInstance",239) end)
_R("game/modules/main/broadcast/BaseBroadcastView",function()return function(...) module(...,_SU"BaseUI",_PS)
default_list=nil
server_list=nil
default_list_count=nil
default_list_second=nil
is_running=nil
function _getBanIds(a)return a.banIds or{}end
function _getCurMap(a)return a.curMap end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_main_paomadeng")
a.panel:setTouchEnabled(false)
a.panel_cut=a.panel:getUIByName("Panel_cut")
a:addChild(a.panel)
a.timeId=g.timerManager:addTimer(5,function()
if a and a.onTimer then a:onTimer()end
end)
end
function initData(a)
a.default_list={}
a.server_list={}
a.default_list_count=1
a.default_list_second=0
a.is_running=false
local b=a:_getBanIds()
local c=g.databaseManager.mainPopReader
for d,e in ipairs(c:getAllIds())do
local f=c:getRowById(e)
if f["type"]==1 and not b[f["id"]]then
table.insert(a.default_list,f)
end
end
end
function checkCurSceneShowById(a,b)return a:_getCurMap()[b]end
local function cloneRetWithField(a,b,c)
local d={}
for e,f in pairs(a)do
d[e]=f
end
d[b]=c
return d
end
function onMsg(a,b)
local c=b[1]
b["record"]=g.databaseManager.mainPopReader:getRowById(c)
if g.mainData.userdata.fiend_close and b["record"]["type"]==4 then
return
end
if not a:checkCurSceneShowById(b["record"]["type"])then
return
end
local d=a:getServerMsgList(b["record"]["priority"])
if#d>10 then
return
end
for e=1,b["record"]["times"]do
if c==5 or c==10 then
for f,h in ipairs(b[4])do
table.insert(d,cloneRetWithField(b,4,h))
end
elseif c==18 then
for i,j in ipairs(b[2])do
table.insert(d,cloneRetWithField(b,2,j))
end
else
table.insert(d,b)
end
end
end
function getServerMsgList(a,b)
local c=a.server_list[b]
if c==nil then
c={}
a.server_list[b]=c
end
return c
end
function getServerMsg(a)
for b,c in pairs(a.server_list)do
if#c>0 then
local d=c[1]
table.remove(c,1)
return d
end
end
return nil
end
function sort(a,b)return a["record"]["priority"]<b["record"]["priority"]end
function onTimer(a)
if a.is_running then
return
end
local b=a:getServerMsg()
if b then
a:processServerInfo(b)
elseif#a.default_list>0 then
if a.default_list_second>=10 then
local c=a.default_list_count%#a.default_list+1
if not a:checkCurSceneShowById(a.default_list[c]["type"])then
return
end
a:playLabel(a.default_list[c]["content"],nil,a.default_list[c]["icon"])
a.default_list_count=a.default_list_count+1
else
a.default_list_second=a.default_list_second+5
end
end
end
function fmtUserHeroMsg(a,b)
local c,d,e=a[2],a[3],a[4]
local f=g.databaseManager.heroReader:getRowById(e)
local h=g.qualityColourConst.getColorStrByQid(d)
local i=g.qualityColourConst.getColorStrByQid(f["init_quality"])
b=string.format(b,h,i)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[hero_name%]",f["name"])
return b
end
function fmtUserHeroNumMsg(a,b)
local c,d,e,f=a[2],a[3],a[4],a[5]
local h=g.databaseManager.heroReader:getRowById(f)
local i=g.qualityColourConst.getColorStrByQid(d)
local j=g.qualityColourConst.getColorStrByQid(h["init_quality"])
b=string.format(b,i,j)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[hero_num%]",e)
b=string.gsub(b,"%[hero_name%]",h["name"])
return b
end
function fmtTwoUsersMsg(a,b)
local c,d,e,f=a[2],a[3],a[4],a[5]
local h=g.qualityColourConst.getColorStrByQid(d)
local i=g.qualityColourConst.getColorStrByQid(f)
b=string.format(b,h,i)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[user_name2%]",e)
return b
end
function _buildBaseContentFunMap(a,b)
local c={}
c[4]=function(a,b)
local c,d,e,f=a[2],a[3],a[4],a[5]
local h=g.databaseManager.heroReader:getRowById(e)
local i=g.qualityColourConst.getColorStrByQid(d)
local j=g.qualityColourConst.getColorStrByQid(h["init_quality"])
b=string.format(b,i,j,j)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[hero_name%]",h["name"])
b=string.gsub(b,"%[level%]",f)
return b
end
c[5]=fmtUserHeroMsg
c[6]=function(a,b)
local c=os.date("*t",a[3])
local d,e=c["hour"],tostring(c["min"])
if#e==1 then e="0"..e end
b=string.gsub(b,"%[name%]",lang("translate_345"))
b=string.gsub(b,"%[time%]",string.format("%s:%s",d,e))
return b
end
c[7]=function(a,b)return b end
c[10]=fmtUserHeroMsg
c[11]=function(a,b)
local c,d,e=a[2],a[3],a[4]
local f=g.databaseManager.rebelReader:getRowById(e)
local h=g.qualityColourConst.getColorStrByQid(d)
local i=g.qualityColourConst.getColorStrByQid(f["quality"])
b=string.format(b,h,i)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[rebel_name%]",f["name"])
b=string.gsub(b,"%[kill_reward%]",f["kill_reward"][1][3])
return b
end
c[12]=function(a,b)
local c,d=a[2],a[3]
b=string.format(b,g.qualityColourConst.getColorStrByQid(d))
return string.gsub(b,"%[user_name%]",c)
end
c[13]=fmtUserHeroMsg
c[14]=fmtUserHeroNumMsg
c[15]=fmtUserHeroMsg
c[16]=fmtTwoUsersMsg
c[18]=function(c,d)
local e,f,h=c[2],c[3],c[4]
d=string.format(d,g.qualityColourConst.getColorStrByQid(h))
d=string.gsub(d,"%[rank_name%]",a.rankNames[e]or lang(b))
d=string.gsub(d,"%[user_name%]",f)
return d
end
return c
end
function checkServerList(a)
local b=a:getServerMsg()
if b then
a:processServerInfo(b)
end
end
function playLabel(a,b,c,d)
a.is_running=true
local e=c and a:creatRichLabel(b)or a:creatLabel(b)
a.label=e
local f=a:creatIcon(d)
a.panel_cut:addChild(e)
e:addChild(f)
local g=e:getSize().width
local h=CCArray:create()
h:addObject(CCMoveTo:create(10,ccp(-g,7)))
h:addObject(CCCallFunc:create(function()a:onPlayLabelFinish(e)end))
e:runAction(CCSequence:create(h))
end
function creatIcon(a,b)
local c=string.format("%smainPush/%s.png",g.resPathConst.GameImage,b)
local d=ImageView:create()
d:setAnchorPoint(CCPoint(1,0))
d:loadTexture(c)
d:setPosition(ccp(0,-5))
return d
end
function onPlayLabelFinish(a,b)
b:removeFromParentAndCleanup(true)
a.label=nil
a.is_running=false
a.default_list_second=0
a:checkServerList()
end
function creatRichLabel(a,b)
local c,d=g.richTextUtil:hypertextToTable(b)
d.isStroke=true
local e=g.richTextUtil:createRichTextFromTable(c,nil,d)
e:setAnchorPoint(CCPoint(0,0))
e:setPosition(ccp(670,7))
return e
end
function creatLabel(a,b)
local c=Label:create()
c:setFontSize(22)
c:setColor(ccc3(0xff,0xc8,0x5c))
c:setAnchorPoint(ccp(0,0))
c:setText(b or" ")
c:setPosition(ccp(670,7))
g.util.addLabelStroke(c,ccc3(0,0,0))
return c
end
_B(_M,"createInstance",239) end end,true)
_R("game/modules/main/broadcast/BroadcastView",function(...) module(...,_SM"main.broadcast.BaseBroadcastView",_PS)
_B(_M,"ctor",36,"initShowTipsData",3413)
function addNoter(a)regNotification(g.netConst.SC_MAINPOP,a.mainPop,a)end
function removeNoter(a)removeNotification(g.netConst.SC_MAINPOP,a)end
function mainPop(a,b)
if a.onMsg then
a:onMsg(b.data)
end
end
function backUI(a)
a.timeId=g.timerManager:addTimer(5,function()
if a and a.onTimer then a:onTimer()end
end)
a:addNoter()
a.crrentScene=g.moduleManager:getCurrentSceneName()
a.curMap=a.sceneShowTips[a.crrentScene]
end
function hideUI(a)a.timeId=g.timerManager:removeTimer(a.timeId)a:removeNoter()end
function initContentFunMap(a)
local b=a:_buildBaseContentFunMap("translate_346")
b[8]=function(a,b)
local c,d,e=a[2],a[3],a[4]
b=string.format(b,g.qualityColourConst.getColorStrByQid(d))
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[kill_reward%]",e)
return b
end
a.contentFunMap=b
end
function processServerInfo(a,b)
local c=a.contentFunMap[b[1]]
if c==nil then return end
local d=c(b,b["record"]["content"])
a:playLabel(string.format("%s",d),true,b["record"]["icon"])
end
_B(_M,"dispose",2) end)
_R("game/modules/main/broadcast/BroadcastViewProxy",function(...) module(...,_SC"BaseProxy",_PS)
BroadcastViewTop=_RM"main.broadcast.BroadcastViewTop"
FirstRideNetwork=_RM"firstRide.FirstRideNetwork"
SuperMapNetwork=_RM"fodderBattle.SuperMapNetwork"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
a.sceneShowTips={}
local b=g.databaseManager.currentConfigReader:getConfig()
a.sceneShowTips[g.sceneNameConst.mainScene]=a:initShowTipsData(b["main_push"])
a.sceneShowTips[g.sceneNameConst.rebelScene]=a:initShowTipsData(b["rebel_push"])
a.sceneShowTips[g.sceneNameConst.formationScene]=a:initShowTipsData(b["hero_formation_push"])
a.sceneShowTips[g.sceneNameConst.mineScene]=a:initShowTipsData(b["mine_push"])
a.sceneShowTips[g.panelNameConst.raffleMainPanel]=a:initShowTipsData(b["limit_raffle_push"])
a.sceneShowTips[g.sceneNameConst.bossScene]=a:initShowTipsData(b["boss_push"])
a.sceneShowTips[g.sceneNameConst.superMapScene]=a:initShowTipsData(b["clanContend_pop"])
a.sceneShowTips[g.sceneNameConst.superMapScuffleScene]=a:initShowTipsData(b["clanContend_pop"])
a.sceneShowTips[g.sceneNameConst.superMapFodderBattleScene]=a:initShowTipsData(b["clanContendFB_pop"])
a.sceneShowTips["public"]=a:initShowTipsData(b["all_pop"])
a.banIds={}
if"android"==g.mainData.userdata.platform then
a.banIds[17]=true
a.banIds[19]=true
a.banIds[22]=true
elseif"appstore"==g.mainData.userdata.platform then
end
super.ctor(a)
a.curName=a.sceneShowTips["public"]
a.topView=BroadcastViewTop:new(a)
FirstRideNetwork:ins():regPushCallback(g.netConst.SC_MAINPOP,function(b)
if a.topView and a.topView.mainPop then
a.topView:mainPop(b)
end
if b[1]==37 then
sendNotification(g.firstRideConst.FIRST_RIDE_KILL,b)
end
end)
SuperMapNetwork:ins():regPushCallback(g.netConst.SC_MAINPOP,function(b)
if a.topView and a.topView.mainPop then
a.topView:mainPop(b)
end
end)
regNotification(g.noteConst.TOP_LAYER_CHANGE,a.topLayerChange,a)
regNotification(g.noteConst.TOP_VIEW_VISIBLE,a.setTopVisible,a)
regNotification(g.noteConst.PALY_MAIN_POP,a.palyPop,a)
end
function palyPop(a,b)
local c=b.data
if a.topView and a.topView.mainPop then
a.topView:mainPop(c)
end
end
function topLayerChange(a)
local b=g.moduleManager.getTopPanelOrSceneName()
if a.sceneShowTips[b]then
a:enter(b)
else
a:leave()
end
end
_B(_M,"initShowTipsData",3413)
function enter(a,b,c)
a.curName=b
a.curMap=a.sceneShowTips[b]
a.isPublic=false
if a.topView and not tolua.isnull(a.topView)then
if c and a.topView.setPanelPos then a.topView:setPanelPos(c)end
if a.topView.stopMove then a.topView:stopMove()end
end
end
function leave(a,b,c)
if c and a.topView and not tolua.isnull(a.topView)and a.topView.setPanelPos then
a.topView:setPanelPos(ccp(218,475))
end
if a.isPublic then
return
end
a.curMap=a.sceneShowTips["public"]
a.isPublic=true
if a.topView and not tolua.isnull(a.topView)and a.topView.stopMove then
a.topView:stopMove()
end
end
function setTopVisible(a)
if not a.topView or tolua.isnull(a.topView)then return end
a.topView:setVisible(false)
g.util:performWithDelay(a.topView,function()if a.topView and not tolua.isnull(a.topView)then a.topView:setVisible(true)end end,0.01)
end end)
_R("game/modules/main/broadcast/BroadcastViewTop",function(...) module(...,_SM"main.broadcast.BaseBroadcastView",_PS)
function ctor(a,b)
a.rankNames={
[1]=lang("ui_16"),
[2]=lang("ranklist_level"),
[3]=lang("ui_2645"),
[4]=lang("ranklist_copy"),
[5]=lang("ranklist_arena"),
[6]=lang("ranklist_tower"),
[7]=lang("translate_739"),
}
super.ctor(a)
a.proxy=b
a:initData()
a:initContentFunMap()
a:initLayout()
g.layerManager.alertLayer:addChild(a)
a:setPosition(ccp(218,475))
end
function _getBanIds(a)return a.proxy.banIds end
function _getCurMap(a)return a.proxy.curMap end
function mainPop(a,b)
if a.onMsg then
a:onMsg(b)
end
end
function stopMove(a)
if a.label then
a:onPlayLabelFinish(a.label)
end
end
function setPanelPos(a,b)a:setPosition(b)end
function initContentFunMap(a)
local b=a:_buildBaseContentFunMap("translate_740")
b[8]=function(a,b)
local c,d,e,f,h=a[2],a[3],a[4],a[5],a[6]
local i=g.qualityColourConst.getColorStrByQid(d)
local j=g.util:parseDropsToTable(h)
local k=g.databaseManager.petInfoReader:getRowById(j[1][2])
local l=g.databaseManager.petFragmentInfoReader:getRowById(f[2])
local m=g.qualityColourConst.getColorStrByQid(k["quality"])
local n=g.qualityColourConst.getColorStrByQid(l["quality"])
b=string.format(b,i,m,n)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[kill_reward%]",e)
b=string.gsub(b,"%[pet_num%]",j[1][3])
b=string.gsub(b,"%[pet_reward%]",k["name"])
b=string.gsub(b,"%[pet_fragment_num%]",f[3])
b=string.gsub(b,"%[pet_fragment_reward%]",l["name"])
return b
end
b[27]=function(a,b)
return string.gsub(b,"%[num%]",g.util:getChineseByNum(tonumber(a[2])))
end
b[28]=fmtTwoUsersMsg
b[29]=function(a,b)
local c,d,e,f=a[2],a[3],a[4],a[5]
local h=g.qualityColourConst.getColorStrByQid(d)
local i=g.databaseManager.petFragmentInfoReader:getRowById(f[2])
local j=g.qualityColourConst.getColorStrByQid(i["quality"])
b=string.format(b,h,j)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[kill_reward%]",e)
b=string.gsub(b,"%[pet_fragment_num%]",f[3])
b=string.gsub(b,"%[pet_fragment_reward%]",i["name"])
return b
end
b[30]=fmtUserHeroNumMsg
b[32]=fmtUserHeroMsg
b[35]=function(a,b)
local c,d,e=a[2],a[3],a[4]
b=string.format(b,g.qualityColourConst.getColorStrByQid(d))
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[server_id%]",e%10000)
return b
end
b[36]=function(a,b)
local c,d,e,f=a[2],a[3],a[4],a[5]
local h=g.qualityColourConst.getColorStrByQid(d)
local i=g.priceIconFactory:getNameByTable(f)
local j=g.priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])
b=string.format(b,h,g.qualityColourConst.getColorStrByQid(j))
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[server_id%]",e%10000)
b=string.gsub(b,"%[item_num%]",f[3])
b=string.gsub(b,"%[item_name%]",i)
return b
end
b[37]=function(a,b)
local c,d,e,f,h=a[2],a[3],a[4],a[5],a[6]
local i=g.qualityColourConst.getColorStrByQid(e)
b=string.format(b,i,i,i)
b=string.gsub(b,"%[user_name%]",c)
b=string.gsub(b,"%[server_id%]",d%10000)
b=string.gsub(b,"%[kill_num%]",f)
b=string.gsub(b,"%[user_score%]",h)
return b
end
b[38]=function(a,b)
local c,d,e,f,h,i,j,k=
a[2],a[3],a[4],a[5],a[6],a[7],a[8],a[9]
local l=g.qualityColourConst.getColorStrByQid(e)
local m=g.qualityColourConst.getColorStrByQid(i)
b=string.format(b,l,m,m,m)
b=string.gsub(b,"%[user_name1%]",c)
b=string.gsub(b,"%[server_id1%]",d%10000)
b=string.gsub(b,"%[user_name2%]",f)
b=string.gsub(b,"%[server_id2%]",h%10000)
b=string.gsub(b,"%[kill_num%]",j)
b=string.gsub(b,"%[user_score%]",k)
return b
end
b[39]=function(a,b)
b=string.gsub(b,"%[union_name%]",a[2])
b=string.gsub(b,"%[server_id%]",a[3]%10000)
return string.gsub(b,"%[build_name%]",a[4])
end
b[40]=function(a,b)
b=string.gsub(b,"%[build_name%]",a[2])
b=string.gsub(b,"%[union_name%]",a[3])
return string.gsub(b,"%[server_id%]",a[4]%10000)
end
b[41]=function(a,b)return b end
b[42]=function(a,b)return string.gsub(b,"%[build_name%]",a[2])end
b[43]=function(a,b)return string.gsub(b,"%[cart_name%]",a[2])end
b[44]=b[43]
a.contentFunMap=b
end
function processServerInfo(a,b)
if not a:checkCurSceneShowById(b["record"]["type"])then
return
end
local c=a.contentFunMap[b[1]]
if c==nil then return end
local d=c(b,b["record"]["content"])
a:playLabel(string.format("%s",d),true,b["record"]["icon"])
end
function dispose(a)
a.timeId=g.timerManager:removeTimer(a.timeId)
a.sceneShowTips=nil
super.dispose(a)
end end)
_R("game/modules/main/mainDialog/MainCopyDialog",function(...) module(...,_SU"BaseUI",_PS)
MainDialogProxy=_RM"main.mainDialog.MainDialogProxy"
function ctor(a)
a.proxy=MainDialogProxy:ins()
a.sec=g.databaseManager.currentConfigReader:getConfig()["copy_interval"]
a._timerId=-1
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_main_fetters")
a:addChild(a.panel)
a.lb_string=a.panel:getUIByName("Label_string")
a.panel:setVisible(false)
a:startTimer()
end
function startTimer(a)
a:clearTimer()
a._timerId=g.timerManager:addTimer(a.sec,function()a:_onTimer()end)
end
function _onTimer(a)
local b=a.proxy:getCopyDialog()
a.lb_string:setText(b)
a.panel:setVisible(true)
local c=function()a.panel:setVisible(false)end
g.util:performWithDelay(a,c,3)
end
_B(_M,"clearTimer",3074,"createInstance",239)
function backScene(a)a:startTimer()end
_B(_M,"hideScene",142)
function dispose(a)a:clearTimer()super.dispose(a)end end)
_R("game/modules/main/mainDialog/MainDialogProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.cId=1
a.hIndex=1
a.hMaxIndex=nil
a.cMaxId=#g.databaseManager.mainCopyStringReader:getAllIds()
a.heroPosition=g.databaseManager.currentConfigReader:mainDialogLocation()
LuaAssert(next(a.heroPosition),"*****current_config表main_dialog_location,没有值********")
end
function getCopyDialog(a)
local b=g.databaseManager.mainCopyStringReader:getRowById(a.cId)["copy_des"]
a.cId=a.cId+1
if a.cId>a.cMaxId then
a.cId=1
end
return b
end
function initHeroUnion(a)
local b={}
a.unionMap={}
local c,d=g.mainData.heroFormationData:getTalkUnionMap()
a.htidMapPos=d
for e,f in pairs(c)do
table.insert(b,e)
end
table.sort(b,function(a,b)
return a>b
end)
for h,i in ipairs(b)do
local j=g.databaseManager.heroUnionReader:getRowById(i)["arrange_union_speak"]
if j and#j>0 then
table.insert(a.unionMap,j)
end
end
a.hMaxIndex=#a.unionMap
end
function getPosByHtid(a,b)return a.heroPosition[a.htidMapPos[b]or 1]end
function getHeroDialog(a)
local b=a.unionMap[a.hIndex]
a.hIndex=a.hIndex+1
if a.hIndex>a.hMaxIndex then
a.hIndex=1
end
return b
end
function checkHeroUnion(a)return a.hMaxIndex>0 end
_B(_M,"essentialData",37) end)
_R("game/modules/main/mainDialog/MainHeroDialog",function(...) module(...,_SU"BaseUI",_PS)
MainDialogProxy=_RM"main.mainDialog.MainDialogProxy"
function ctor(a)
a.proxy=MainDialogProxy:ins()
a.proxy:initHeroUnion()
a.sec=g.databaseManager.currentConfigReader:getConfig()["fetters_interval"]
a._timerId=-1
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_main_fetters")
a:addChild(a.panel)
a.lb_string=a.panel:getUIByName("Label_string")
a.panel:setVisible(false)
a.hMaxIndex=a.proxy.hMaxIndex
a.temp=1
local b=function()a:getHeroDialog()end
g.util:performWithDelay(a,b,a.sec)
end
function getHeroDialog(a)
a.unionMap=a.proxy:getHeroDialog()
a.curNum=1
if a.unionMap and#a.unionMap>0 then
a.maxLen=#a.unionMap
a:dialog()
else
a.temp=a.temp+1
if a.hMaxIndex>=a.temp then
a:getHeroDialog()
end
end
end
function dialog(a)
local b=a.unionMap[a.curNum][1]
local c=g.databaseManager.popDialogReader:getRowById(a.unionMap[a.curNum][2])
local d=c["pop_dialog_1_text"]
local e=c["pop_dialog_1_duration"]/1000
a.panel:setVisible(true)
a.lb_string:setText(d)
local f=a.proxy:getPosByHtid(b)
a.panel:setPosition(ccp(f[1],f[2]))
a.curNum=a.curNum+1
if a.curNum>a.maxLen then
local h=function()
local b=function()a:getHeroDialog()end
g.util:performWithDelay(a,b,a.sec)
a.panel:setVisible(false)
end
g.util:performWithDelay(a,h,e)
a.curNum=1
else
local i=function()a:dialog()end
g.util:performWithDelay(a,i,e)
end
end
_B(_M,"createInstance",239,"backScene",2,"hideScene",2,"dispose",964) end)
_R("game/modules/main/mainMoneyInfo/MainMoneyInfoItem",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)super.ctor(a,b)a:initlayout()end
function initlayout(a)
a.resource=g.baseJsonUI:new("UI_main_resource")
a:addChild(a.resource)
local b={}
local c={}
b["Image_bg1"]=function()
g.stat.sendStat(g.pointConst.POINT_MAIN_ADD_TILI)g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=22102})
end
b["Image_bg2"]=function()
g.stat.sendStat(g.pointConst.POINT_MAIN_ADD_COPPER)g.moduleManager.open(g.panelNameConst.buyCoinPanel)
end
b["Image_bg3"]=function()g.stat.sendStat(g.pointConst.POINT_MAIN_ADD_GOLD)g.moduleManager.open(g.panelNameConst.vipPanel)end
if g.isControl and(not g.openTest)then
b["Panel_4"]=function()g.moduleManager.open(g.sceneNameConst.mainTestScene,nil,true)end
end
a.resource:addEvent(b)
c["Image_bg1"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
c["Image_bg2"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
c["Image_bg3"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
a.resource:addTouchBeginSoundMap(c)
a.label_execution=a.resource:getUIByName("Label_ti")
a.label_silver=a.resource:getUIByName("Label_silver")
a.label_gold=a.resource:getUIByName("Label_gold")
a.image_silver=a.resource:getUIByName("Image_silver")
a.image_gold=a.resource:getUIByName("Image_gold")
a.Panel_4=a.resource:getUIByName("Panel_4")
g.util.addLabelStroke(a.label_silver,ccc3(0,0,0))
g.util.addLabelStroke(a.label_gold,ccc3(0,0,0))
g.util.addLabelStroke(a.label_execution,ccc3(0,0,0))
g.mainData.userdata:bindSetter("copper",a._copperChange,a)
g.mainData.userdata:bindSetter("gold",a._goldChange,a)
g.mainData.userdata:bindSetter("execution",a._executionChange,a)
a:_copperChange()
a:_goldChange()
a:_executionChange()
a:copperEffect()
a:goldEffect()
local d=function()
local b=function()a.copperSprite:play()end
g.util:performWithDelay(a.copperSprite,b,5)
end
a.copperSprite:setCallBack(function()d()a.copperSprite:stop()end)
local e=function()
local b=function()a.goldSprite:play()end
g.util:performWithDelay(a.goldSprite,b,7)
end
a.goldSprite:setCallBack(function()e()a.goldSprite:stop()end)
end
_B(_M,"copperEffect",6016)
function goldEffect(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="jiemianTX_yuanbao"
b.path="main/"
a.goldSprite=g.actionDisplayManager:getActionSprite(b)
a.goldSprite:setPosition(ccp(0,0))
a.image_gold:addNode(a.goldSprite)
a.goldSprite:play()
end
_B(_M,"_copperChange",3086)
function _goldChange(a)
local b=g.mainData.userdata.gold
a.label_gold:setText(g.util.convertNumToShortStr(b))
end
_B(_M,"_executionChange",4871,"createInstance",239)
function dispose(a)
g.mainData.userdata:unbindSetter("copper",a)
g.mainData.userdata:unbindSetter("gold",a)
g.mainData.userdata:unbindSetter("execution",a)
if a.copperSprite then
a.copperSprite:dispose()
a.copperSprite:removeFromParentAndCleanup(true)
end
if a.goldSprite then
a.goldSprite:dispose()
a.goldSprite:removeFromParentAndCleanup(true)
end
if a.resource then a.resource:removeFromParentAndCleanup(true)end
super.dispose(a)
end end)
_R("game/modules/main/menu/BaseOverflowTipsMenu",function()return function(...) module(...,_SU"BaseUI",_PS)
MainMenuProxy=_RM"main.menu.MainMenuProxy"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
MainMenuBtn=_RM"main.menu.MainMenuBtn"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
WorldTeamInviteProxy=_RM"worldTeam.WorldTeamInviteProxy"
local function nonReview(a)
return function()
if g.SDKUtil.getAppleReviewState()then
return false
end
return a()
end
end
function _initOverflowTipsRegistry(a,b)
a.menuTab={}
a.btnDatas=b
a.legionBattleProxy=a.LegionBattleProxy:ins()
a.timeId=-1
a:setRebelTime()
a.dbBossConfigData=g.databaseManager.fiendConfigReader:getRowById(1)
a.isOpenBoss=a:checkBossOpenTime()
a.timeIdBoss=-1
a:setBossTime()
local c=g.menuConst
local d={}
d[c.CAMPAIGN_MINE]=function()return g.mainData.mineData:getMineNotice()end
d[c.CAMPAIGN_PANJUN]=function()return g.mainData.rebelData:getRebelNotice()end
d[c.MAIN_MENU_LIULANQI]=nonReview(function()return g.advertiseManager:getActRed()end)
d[c.MAIN_MENU_XIAOHAOJIANBAN]=function()
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_53)then
return not a.proxy.isGoToRebel
end
return false
end
d["shijieboss"]=function()
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_52)then
return false
end
return a.isOpenBoss
end
d[c.MAIN_TIPS_MENU_JUNTUANFUBEN]=function()
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_17)then
return false
end
return g.mainData.legionCopyData:checkCanAttackCopy()
end
d[c.MAIN_TIPS_MENU_JUNTUANZHAN]=function()
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_70)then
return false
end
return a.legionBattleProxy:checkCanShowLegionBattleEnter()
end
d[c.MAIN_TIPS_MENU_ZIYUANZHUIHUI]=nonReview(function()
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_84)then
return false
end
return g.mainData.findBackData:isShow()
end)
d[c.MAIN_TIPS_MENU_KAIFUZUDUI]=nonReview(function()return a.WorldTeamInviteProxy:ins().is_show_main_btn end)
d[c.MAIN_TIPS_MENU_KUAFUZIYUANKUANG]=nonReview(function()return g.mainData.mineCsData:getMineNotice()end)
d[c.MAIN_TIPS_MENU_TEAMBATTLECS_SIGNIN]=nonReview(function()return g.mainData.teamBattleCSData:getTeamBattleSignInNotice()end)
d[c.MAIN_TIPS_MENU_TEAMBATTLECS_INVITE]=nonReview(function()return g.mainData.teamBattleCSData:getTeamBattleInviteNotice()end)
d[c.MAIN_TIPS_MENU_TWINS_BATTLE_INVITE]=nonReview(function()return g.mainData.twinsBattleData:getInviteNotice()end)
d[c.MAIN_TIPS_MENU_QUNXIONGZHENGBA_BAOMING]=nonReview(function()return g.mainData.worldSoloData:checkCanSign()end)
d[c.MAIN_TIPS_MENU_JUNTUANSHILIAN]=nonReview(function()return g.mainData.awakeCopyTeamData:getShowMainBtn()end)
d[c.MAIN_TIPS_MENU_WANGZHEZHIDIANTIPS]=nonReview(function()return g.mainData.topKingData:checkCurIsMatchTime()end)
d[c.MAIN_TIPS_MENU_ROBGRAIN]=nonReview(function()return g.mainData.robGrainData:checkQuickEntry()end)
d[c.MAIN_TIPS_MENU_LEGION_CROSS]=nonReview(function()return g.mainData.legionCrossData:checkCanSign()end)
d[c.MAIN_TIPS_MENU_ARENACS_SIGN]=nonReview(function()return g.mainData.arenaCsData:getQuickBao()end)
d[c.MAIN_TIPS_MENU_ARENACS_ATTACK]=nonReview(function()return g.mainData.arenaCsData:getQuickDa()end)
d[c.MAIN_TIPS_MENU_MILLIONQUIZ]=nonReview(function()return g.mainData.millionQuizData:getQuickEnter()end)
d[c.MAIN_TIPS_MENU_HUNTDEER]=nonReview(function()return g.mainData.huntDeerData:checkShowMainQucik()end)
d[c.MAIN_TIPS_MENU_DISCOVER_ELITE]=nonReview(function()return g.mainData.discoverData:checkTip()end)
d[c.MAIN_TIPS_MENU_CONTEST_SUPPORT]=nonReview(function()
return g.mainData.contestData:isInSupportTime()and(not g.mainData.contestData:isHasSupportByState())
end)
d[c.MAIN_TIPS_MENU_CLASSICS_WAR_MATCHTEAM]=nonReview(function()
if g.mainData.classicsWarData:isOpen()==false then return false end
return g.mainData.classicsWarData:checkShowmainMenuMatchTips()
end)
d[c.MAIN_TIPS_MENU_CHICKENCITY]=nonReview(function()
if g.mainData.userdata.chickencity_close then return false end
if not g.mainData.chickenCityData:isOpen()then return false end
local a=g.databaseManager.chickenConfigReader:getDbByKey("easy_entry")
local b=g.timeUtil:getSecondByStr(a[1])
local c=g.timeUtil:getSecondByStr(a[2])
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getToday0AmTimeStamp(d)
return d>=(b+e)and d<(c+e)
end)
d[c.CAMPAIGN_DEVILCOPY]=nonReview(function()return g.mainData.devilCopyData:getRedPoint()end)
d[c.CAMPAIGN_SOARINGCOPY]=nonReview(function()return g.mainData.soaringCopyData:getRedPoint()end)
d[c.MAIN_TIPS_MENU_GOD_ANIMAL_EXPLORE]=nonReview(function()return g.mainData.godAnimalExploreData:hasFreeExploreTimes()end)
d[c.MAIN_MENU_NATIONAL_WAR]=nonReview(function()
if g.mainData.userdata.country_war_close or not g.mainData.nationalWarData:nationalWarIsOpen()then
return false
end
return g.mainData.nationalWarData:canDelacreOrDefend()
end)
d[c.MAIN_MENU_UNIFY_WORLD]=nonReview(function()
if g.mainData.userdata.unify_close or not g.mainData.unifyWorldData:unifyWorldIsOpen()then
return false
end
return g.mainData.unifyWorldData:isFightDay()and true or false
end)
d[c.MAIN_TIPS_MENU_FIRST_RIDE]=nonReview(function()
return(g.mainData.firstRideData:firstRideIsOpen()and g.mainData.firstRideData:firstRideTipsMenuIsOpen())and true or false
end)
d[c.MAIN_TIPS_MENU_FIRST_RIDE_INVITE]=nonReview(function()
return(g.mainData.firstRideData:firstRideIsOpen()and g.mainData.firstRideData:checkNewGroupInvite())and true or false
end)
d[c.MAIN_TIPS_MENU_WENDINGTIANXIA_CHEER]=nonReview(function()return g.mainData.worldChampionData:canCheer()end)
d[c.MAIN_TIPS_MENU_WENDINGTIANXIA_CHALLENGE]=nonReview(function()return g.mainData.worldChampionData:canChallenge()end)
d[c.MAIN_TIPS_MENU_FURNACE]=nonReview(function()
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_199)then
return false
end
for a,b in pairs(g.mainData.furnaceData.furnaceMap)do
if b:haveFinished()then
return true
end
end
return false
end)
a.tipsNodes=d
local e={
c.MAIN_MENU_XIAOHAOJIANBAN,
"shijieboss",
c.MAIN_TIPS_MENU_ZIYUANZHUIHUI,
c.MAIN_TIPS_MENU_KAIFUZUDUI,
c.MAIN_TIPS_MENU_TEAMBATTLECS_SIGNIN,
c.MAIN_TIPS_MENU_TEAMBATTLECS_INVITE,
c.MAIN_TIPS_MENU_TWINS_BATTLE_INVITE,
c.MAIN_MENU_LIULANQI,
c.MAIN_TIPS_MENU_KUAFUZIYUANKUANG,
c.NOTE_CAMPAIGN_CLEAR_STATE,
c.MAIN_TIPS_MENU_QUNXIONGZHENGBA_BAOMING,
c.MAIN_TIPS_MENU_JUNTUANSHILIAN,
c.MAIN_TIPS_MENU_WANGZHEZHIDIANTIPS,
c.MAIN_TIPS_MENU_ROBGRAIN,
c.MAIN_TIPS_MENU_LEGION_CROSS,
c.MAIN_TIPS_MENU_ARENACS_SIGN,
c.MAIN_TIPS_MENU_ARENACS_ATTACK,
c.MAIN_TIPS_MENU_MILLIONQUIZ,
c.MAIN_TIPS_MENU_HUNTDEER,
c.NOTE_HALIDOM_UPGRADE_STATE,
c.NOTE_BINGFU_UPGRADE_STATE,
c.MAIN_TIPS_MENU_CONTEST_SUPPORT,
c.MAIN_TIPS_MENU_CLASSICS_WAR_MATCHTEAM,
c.MAIN_TIPS_MENU_CHICKENCITY,
c.MAIN_TIPS_MENU_GOD_ANIMAL_EXPLORE,
c.MAIN_MENU_NATIONAL_WAR,
c.MAIN_MENU_UNIFY_WORLD,
c.MAIN_TIPS_MENU_WENDINGTIANXIA_CHALLENGE,
c.MAIN_TIPS_MENU_WENDINGTIANXIA_CHEER,
c.MAIN_TIPS_MENU_FIRST_RIDE,
c.MAIN_TIPS_MENU_FIRST_RIDE_INVITE,
c.MAIN_TIPS_MENU_FURNACE,
}
local f={
[c.MAIN_TIPS_MENU_DISCOVER_ELITE]="jiaofeijingying",
[c.CAMPAIGN_MINE]="ziyuankuang",
[c.CAMPAIGN_PANJUN]="panjun",
[c.MAIN_TIPS_MENU_JUNTUANFUBEN]="juntuanfuben",
[c.MAIN_TIPS_MENU_JUNTUANZHAN]="juntuanzhan",
[c.CAMPAIGN_DEVILCOPY]=c.MAIN_TIPS_MENU_DEVILCOPY,
[c.CAMPAIGN_SOARINGCOPY]=c.MAIN_TIPS_MENU_SOARINGCOPY,
}
for h,i in ipairs(e)do
f[i]=i
end
a.btnNames=f
a.nameFuncTab={}
for j,k in pairs(a.btnNames)do
a.nameFuncTab[k]=a.tipsNodes[j]
end
end
local function regIfAbsent(a,b,c)
if not hasNotification(a,c)then
regNotification(a,b,c)
end
end
local function unregIfPresent(a,b)
if hasNotification(a,b)then
removeNotification(a,b)
end
end
function _regCommonOverflowNoters(a)
regNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a._onClearState,a)
regNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,a._onLegionCopyState,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a.updateLegionBattleTip,a)
regNotification(g.noteConst.NOTE_CONTEST_SUPPORT_SUCCESS,a._onContestSupportState,a)
regNotification(g.noteConst.NOTE_ROYAL_BUILDS_STAGE_CHANGE,a._onContestSupportState,a)
regIfAbsent(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE_TIMES,a._onGodAnimalExploreState,a)
regIfAbsent(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a._onNationalWarState,a)
regIfAbsent(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a._onNationalWarState,a)
regIfAbsent(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE,a._onNationalWarTaskState,a)
regIfAbsent(g.unifyWorldConst.UNIFY_WORLD_REFRESH_QUICKLY,a._onUnifyworldState,a)
regIfAbsent(g.firstRideConst.FIRST_RIDE_TIPS_MENU,a._onFirstRideState,a)
regIfAbsent(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a._onFirstRideInviteState,a)
g.mainData.userdata:bindSetter("level",a.updateNeedLevelTips,a)
end
function _removeCommonOverflowNoters(a)
removeNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a)
removeNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)
removeNotification(g.noteConst.NOTE_CONTEST_SUPPORT_SUCCESS,a)
removeNotification(g.noteConst.NOTE_ROYAL_BUILDS_STAGE_CHANGE,a)
unregIfPresent(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE_TIMES,a)
unregIfPresent(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)
unregIfPresent(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)
unregIfPresent(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE,a)
unregIfPresent(g.unifyWorldConst.UNIFY_WORLD_REFRESH_QUICKLY,a)
unregIfPresent(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)
g.mainData.userdata:unbindSetter("level",a)
end
_B(_M,"createLayer",1857,"createInstance",239,"updateLegionBattleTip",2079)
function _onLegionCopyState(a)
a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_JUNTUANFUBEN}})
end
function _onContestSupportState(a)
a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_CONTEST_SUPPORT}})
end
function _onGodAnimalExploreState(a)
a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_GOD_ANIMAL_EXPLORE}})
end
function _onNationalWarState(a)
a:_onClearState({data={key=g.menuConst.MAIN_MENU_NATIONAL_WAR}})
end
function _onUnifyworldState(a)
a:_onClearState({data={key=g.menuConst.MAIN_MENU_UNIFY_WORLD}})
end
function _onFirstRideState(a)
a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_FIRST_RIDE}})
end
function _onFirstRideInviteState(a)
a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_FIRST_RIDE_INVITE}})
end
function _onNationalWarTaskState(a)
local b=a.menuTab[g.menuConst.MAIN_MENU_NATIONAL_WAR]
if b then
local c=g.mainRedPointManager:checkRedPointTypeById(g.menuConst.MAIN_MENU_NATIONAL_WAR)
b:showRedPoint(c["isShow"])
end
end
function updateNeedLevelTips(a)
a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_HUNTDEER}})
a:_onClearState({data={key=g.menuConst.NOTE_HALIDOM_UPGRADE_STATE}})
a:_onClearState({data={key=g.menuConst.NOTE_BINGFU_UPGRADE_STATE}})
end
_B(_M,"backUI",2079)
function _createConfiguredMenuBtn(a,b,c)
local d=a.MainMenuBtn:new(b)
local e=a.MenuButtonDto:new()
e:setData(b)
d:setPosition(c)
local f=g.mainRedPointManager:checkRedPointTypeById(e["btnName"])
d:showRedPoint(f["isShow"])
d:showNewTips(f["isNew"])
d:showNum(f["num"])
a.menuTab[e["btnName"]]=d
return d
end
function setRebelTime(a)
a:getCurStartAndEndTime()
a.proxy.isGoToRebel=true
local b=nil
local c=g.timeManager:getServerTime()
if c<a.openTime then
a.isRebelEnd=false
b=a.openTime-c
elseif c>=a.openTime and c<a.closeTime then
b=a.closeTime-c
a.isRebelEnd=true
a.proxy.isGoToRebel=false
elseif c>=a.closeTime then
a.isRebelEnd=false
b=a.openTime1+24*60*60-c
end
a:startTime(b)
end
function startTime(a,b)
a:closeTimer()
a.timeId=g.timerManager:addTimer(b,function()a:onTime()end)
end
function onTime(a)
a.proxy.isGoToRebel=a.isRebelEnd and true or false
a:_onClearState({data={key=g.menuConst.MAIN_MENU_XIAOHAOJIANBAN}})
a:setRebelTime()
end
_B(_M,"closeTimer",3594)
function getCurStartAndEndTime(a)
local b=g.timeManager:getServerTime()
local c=a.proxy.rebelTimes
for d,e in ipairs(c)do
a.openTime,a.closeTime=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),e[1],e[2])
if b<a.closeTime then return end
end
local f=c[1]
a.openTime1,a.closeTime1=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),f[1],f[2])
end
function setBossTime(a)
local b=a.isOpenBoss and a:bossOverTime()or a:bossOpenTime()
a:closeBossTimer()
a.timeIdBoss=g.timerManager:addTimer(b,function()a:onBossTipsTime()end)
end
function onBossTipsTime(a)
a.isOpenBoss=not a.isOpenBoss
a:setBossTime()
a:_onClearState({data={key="shijieboss"}})
end
function closeBossTimer(a)
if a.timeIdBoss~=-1 then
a.timeIdBoss=g.timerManager:removeTimer(a.timeIdBoss)
a.timeIdBoss=-1
end
end
function checkBossOpenTime(a)
if not a.dbBossConfigData then return true end
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeUtil:getSecondByStr(a.dbBossConfigData["exist_time"][1])+c
local e=g.timeUtil:getSecondByStr(a.dbBossConfigData["exist_time"][2])+c
return d<=g.timeManager:getServerTime()and e>g.timeManager:getServerTime()
end
local function calcRemainingBossBoundary(a,b)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=g.timeUtil:getSecondByStr(a.dbBossConfigData["exist_time"][b])+d
if e<=c then
e=e+86400
end
return e-c
end
function bossOpenTime(a)return calcRemainingBossBoundary(a,1)end
function bossOverTime(a)return calcRemainingBossBoundary(a,2)end
function dispose(a)
a:removeAllBtn()
a:closeTimer()
a:closeBossTimer()
a.tipsNodes=nil
a.btnNames=nil
a.nameFuncTab=nil
a.menuTab=nil
a.proxy=nil
a.legionBattleProxy=nil
a:_removeCommonOverflowNoters()
super.dispose(a)
end end end,true)
_R("game/modules/main/menu/FuncMenu",function(...) module(...,_SU"BaseUI",_PS)
FuncMenuProxy=_RM"main.menu.FuncMenuProxy"
MainMenuBtn=_RM"main.menu.MainMenuBtn"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
MainTownConst=_RM"main.MainTownConst"
proxy=nil
function ctor(a)
super.ctor(a)
a.menuTab={}
a.isPalyMotion=false
a.isOpenSecondary=false
a.duration=.1
a.openSecondaryTab={}
a.proxy=a.FuncMenuProxy:ins()
a:init()
a:addNoter()
end
function init(a)
for b,c in ipairs(a.proxy:getMenulistLeft())do
local d=400-((b-1)*95)
a:initMenuBtn(c,ccp(50,d))
end
end
function addNoter(a)
regNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a._setMenuRedPoint,a)
regNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK,a.closeSecondaryList,a)
end
function removeNoter(a)
removeNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a)
removeNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK,a)
end
_B(_M,"setMenuOutSideClose",7458,"clearMenuRootLayout",2234)
function clickOutSideHandler(a)a:closeSecondary()end
function closeSecondaryList(a)a:closeSecondary()end
function _setMenuRedPoint(a,b)
local c=b.data
if c["isAct"]then return end
if a.openSecondaryTab[c["key"]]then
a:setJRpState()
end
local d=a.menuTab[c["key"]]
if d then
d:showRedPoint(c["isShow"])
d:showNewTips(c["isNew"])
d:showNum(c["num"])
return
end
end
_B(_M,"setOpenSwitchData",3849,"getBtnByNodeId",3850)
function initMenuBtn(a,b,c)
local d=MainMenuBtn:new(b)
local e=MenuButtonDto:new()
e:setData(b)
a.menuTab[e["btnName"]]=d
d:setPosition(c)
d:setSecondaryListCb(function(b)a:openSecondaryList(b)end)
local f=g.mainRedPointManager:checkRedPointTypeById(e["btnName"])
d:showRedPoint(f["isShow"])
d:showNewTips(f["isNew"])
d:showNum(f["num"])
a:addChild(d)
a:setJRpState()
end
function openSecondaryList(a)
if a.isPalyMotion then return end
if a.isOpenSecondary then
a:closeSecondary()
else
a:openSecondary()
end
end
function openSecondary(a)
a.isOpenSecondary=true
a.isPalyMotion=true
a:setMenuOutSideClose(true)
local b,c=a.menuTab[g.menuConst.MAIN_MENU_CHOUKA]:getPositionX(),a.menuTab[g.menuConst.MAIN_MENU_CHOUKA]:getPositionY()
local d=g.resPathConst.PublicSource.."bg/public_bg_gengduotanchu.png"
a.simg_bg=ImageView:create()
a.simg_bg:setAnchorPoint(CCPoint(0,0));
a.simg_bg:loadTexture(d)
a.simg_bg:setPosition(ccp(b+50,c-30))
a.simg_bg:setScale9Enabled(true)
a.simg_bg:setCapInsets(CCRect(25,45,2,2))
a:addChild(a.simg_bg)
a:initSecondaryBtns()
a.simg_bg:setScaleX(0.01)
local e=function()
a.isPalyMotion=false
end
a:setJRpState()
local f=CCArray:create()
f:addObject(CCScaleBy:create(a.duration,100,1))
f:addObject(CCCallFunc:create(e))
a.simg_bg:runAction(CCSequence:create(f))
end
function initSecondaryBtns(a)
local b=a.proxy:getSecondaryListById()
for c,d in ipairs(b)do
local e=105*(c-1)+68
local f=10
local h=a.MainMenuBtn:new(d)
local i=a.MenuButtonDto:new()
i:setData(d)
a.menuTab[i["btnName"]]=h
a.openSecondaryTab[i["btnName"]]=h
h:setPosition(ccp(e,f))
local j=g.mainRedPointManager:checkRedPointTypeById(i["btnName"])
h:showRedPoint(j["isShow"])
h:showNewTips(j["isNew"])
h:showNum(j["num"])
a.simg_bg:addChild(h)
end
local k=#b*105+35
a.simg_bg:setSize(CCSizeMake(k,110))
end
function closeSecondary(a)
if a.isOpenSecondary==false then return end
a.isOpenSecondary=false
a.isPalyMotion=true
a:setJRpState()
local b=a.proxy:getSecondaryListById()
for c,d in ipairs(b)do
local e=MainMenuBtn:new(d)
local f=MenuButtonDto:new()
f:setData(d)
a.menuTab[f["btnName"]]=nil
end
local g=function()
a:setMenuOutSideClose(false)
if a.simg_bg then
a.simg_bg:removeFromParentAndCleanup(true)
a.simg_bg=nil
a.isPalyMotion=false
end
end
local h=CCArray:create()
h:addObject(CCScaleBy:create(a.duration,0.1,1))
h:addObject(CCCallFunc:create(g))
a.simg_bg:runAction(CCSequence:create(h))
end
function setJRpState(a)
if a.menuTab and a.menuTab[g.menuConst.MAIN_MENU_CHOUKA]then
local b=a:checkJiuguanRedPoint()
local c=a.menuTab[g.menuConst.MAIN_MENU_CHOUKA]
c:showRedPoint(false)
c:showNewTips(false)
if b["isShow"]then
c:showRedPoint(b["isShow"])
elseif b["isNew"]then
c:showNewTips(b["isNew"])
end
end
end
function checkJiuguanRedPoint(a)
local b={isShow=false,isNew=false}
if a.isOpenSecondary then return b end
local c=a.proxy:getSecondaryListById()
for d,e in ipairs(c)do
local f=a.MenuButtonDto:new()
f:setData(e)
local h=g.mainRedPointManager:checkRedPointTypeById(f["btnName"])
if f["nodeId"]==0 or g.mainData.openSwitchData:isAlreadyOpen(f["nodeId"])then
if h["isShow"]or h["isNew"]then
if not b["isShow"]then
b["isShow"]=h["isShow"]
end
if not b["isNew"]then
b["isNew"]=h["isNew"]
end
end
end
end
return b
end
_B(_M,"createInstance",239)
function dispose(a)
g.guideManager:unregister(a)
a:clearMenuRootLayout()
a:removeNoter()
for b,c in pairs(a.menuTab)do
c:dispose()
end
a.menuTab={}
a.openSecondaryTab={}
super.dispose(a)
end
_B(_M,"regGuide",634)
function getGuideName(a)return"FuncMenu"end
function guideProcess(a,b)
a._guideDto=b
local c=function()
g.guideManager:nextStep(b)
end
local d=nil
if b.subFlag==3 then
d=a.menuTab[g.menuConst.MAIN_MENU_CHOUKA]
elseif b.subFlag==4 then
d=a.menuTab[g.menuConst.MAIN_MENU_JIAOFEI]
else
return
end
d:regGuideCb(c)
local e,f=d:getPosition()
local h=d:getSize()
local i=d:getParent():convertToWorldSpace(ccp(e,f+h.height/2))
i=g.util:adapterPosition(i,false)
h.height=h.height-35
if b.isLock then
g.guideUIManager:lockScreen(i,h.width/2-50,h.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(i,h.width/2,h.height/2)
end
end
g.guideUIManager:showGuideFrame(i,h.width/2,h.height/2)
end
_B(_M,"guideClear",108) end)
_R("game/modules/main/menu/FuncMenuProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
function toString()return"FuncMenuProxy"end
_B(_M,"ins",951,"ctor",1013,"init",2)
function getMenulistLeft(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(4)
local c={}
for d=1,b["button_number"]do
table.insert(c,b["button_"..d])
end
return c
end
function getSecondaryListById(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(10)
local c={}
for d=1,b["button_number"]do
table.insert(c,b["button_"..d])
end
return c
end
_B(_M,"essentialData",37) end)
_R("game/modules/main/menu/MainMenu",function()return function(...) module(...,_SU"BaseUI",_PS)
MainMenuProxy=_RM"main.menu.MainMenuProxy"
MainMenuBtn=_RM"main.menu.MainMenuBtn"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
Image=_RU"Image"
Button=_RU"Button"
MainTownConst=_RM"main.MainTownConst"
ChatMainComponent=_RM"chat.ChatMainComponent"
proxy=nil
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a.menuTab={}
a.duration=.1
a:init()
end
function init(a)
a.proxy=MainMenuProxy:ins()
a.btnData=a.proxy:getMenulistBottom2()
a.btnBtns={}
a.bagBtns={}
a.isOpen=false
a.isOpenBag=false
a.isPalyBag=false
a:initLayer()
a:initBtns()
a:initRightBtn()
a:initRedPoint()
a:setRpState()
a:setERpState()
a:addNoter()
a:initChat()
end
function initLayer(a)
a.chatLayer=a:createLayer()
a.mainLayer=a:createLayer()
a.moreLayer=a:createLayer()
a:addChild(a.chatLayer)
a:addChild(a.mainLayer)
a:addChild(a.moreLayer)
end
function setMenuOutSideClose(a,b,c)
if b then
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize);
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
a._rootLayout:addTouchEventListener(function(b,d)
if d==2 then
if c then c()end
a:clearMenuRootLayout()
end
end)
a.panel_mask:addChild(a._rootLayout)
else
a:clearMenuRootLayout()
end
end
_B(_M,"clearMenuRootLayout",2234)
function initBtns(a)
a.panel=g.baseJsonUI:new("UI_main_bottom")
a.mainLayer:addChild(a.panel)
a.img_btnBg=a.panel:getUIByName("Image_btnBg")
a.img_more=a.panel:getUIByName("Image_plus")
a.img_buttonBg=a.panel:getUIByName("Image_buttonBg")
a.panel_more=a.panel:getUIByName("Panel_more")
a.panel_mask=a.panel:getUIByName("Panel_mask")
a.button_chat=a.panel:getUIByName("Button_chat")
a.img_more:setScale(0.8)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_buttonBg:setVisible(false)
a.panel_more:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.isOpenBag then
a:openSecondaryList()
else
if a.isOpen then
AudioEngine.playEffectByID(71)
else
AudioEngine.playEffectByID(70)
end
end
else
if a.isOpenBag then
a:openSecondaryList()
else
a:onMore()
end
end
end)
end
function createTabEvent(a)
local b={}
b["Panel_more"]=function()
sendNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK)
if a.isOpenBag then
a:openSecondaryList()
else
a:onMore()
end
end
b["Button_chat"]=function()g.moduleManager.open(g.panelNameConst.chatPanel)end
return b
end
function createTabSound(a)
local b={}
b["Panel_more"]=g.soundConst.SOUND_TX_GENGDUO_BTN
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onMore(a,b)
if a.isRotate then return end
local c=0
if a.isOpen then
a:setMenuOutSideClose(false)
a:closeMainMenu()
else
a.icon:setVisible(false)
c=45
a:setMenuOutSideClose(true,function()
a:rotateToPlus(0)
a:closeMainMenu()
a:clearMenuRootLayout()
end
)
a:openMainMenu(b)
end
a:rotateToPlus(c)
end
function rotateToPlus(a,b)
local c=CCRotateTo:create(a.duration,b)
local d=CCCallFunc:create(function()
if a.chat then a.chat:setVisible(not a.isOpen)end
a:setRpState()
a.isRotate=false
end)
local e=CCSequence:createWithTwoActions(c,d)
a.img_more:runAction(e)
a.isRotate=true
end
function initChat(a)
a.chat=ChatMainComponent:new()
a.chatLayer:addChild(a.chat)
a.chat:setPosition(ccp(845,283))
end
function openMainMenu(a,b)
local c=function()
if b then b()end
a.isRotate=false
end
a.img_buttonBg:setVisible(true)
a:initMainBtns()
local d=CCArray:create()
local e=CCScaleBy:create(a.duration,100,1)
d:addObject(e)
local f=CCCallFunc:create(c)
d:addObject(f)
a.img_buttonBg:runAction(CCSequence:create(d))
a.isRotate=true
a.isOpen=true
end
function closeMainMenu(a)
a.isOpen=false
local b=function()a.img_buttonBg:setVisible(false)a:removeBtnsLayer()end
local c=CCArray:create()
local d=CCScaleBy:create(a.duration,0.1,1)
local e=CCFadeOut:create(a.duration)
c:addObject(d)
local f=CCCallFunc:create(b)
c:addObject(f)
a.img_buttonBg:runAction(CCSequence:create(c))
end
function _openSecondaryPopup(a,b,c,d)
if a.isPalyBag then return end
a.isPalyBag=true
a.isOpenBag=true
local e=a.menuTab[b]
local f,h=e:getPositionX(),e:getPositionY()
a.simg_bg=ImageView:create()
a.simg_bg:setAnchorPoint(CCPoint(0,0))
a.simg_bg:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_qipaotanchu.png")
a.simg_bg:setPosition(ccp(f-100,h+80))
a.simg_bg:setScale9Enabled(true)
a.simg_bg:setCapInsets(CCRect(100,15,2,2))
a.panel:addChild(a.simg_bg)
c(a)
a.simg_bg:setScale(0.3)
local i=CCArray:create()
i:addObject(CCScaleTo:create(a.duration,1))
i:addObject(CCCallFunc:create(function()
if d then d()end
a.isPalyBag=false
end))
a.simg_bg:runAction(CCSequence:create(i))
end
function _populateSecondaryBtns(a,b,c)
local d=#b
local e=math.ceil(d/c)
for f,h in ipairs(b)do
local i=90*math.floor((f-1)%c)+60
local j=(50+e*90)-math.ceil(f/c)*100
local k=a.MainMenuBtn:new(h)
local l=a.MenuButtonDto:new()
l:setData(h)
a.bagBtns[l["btnName"]]=k
k:setPosition(ccp(i,j))
local m=g.mainRedPointManager:checkRedPointTypeById(l["btnName"])
k:showRedPoint(m["isShow"])
k:showNewTips(m["isNew"])
k:showNum(m["num"])
a.simg_bg:addChild(k)
end
local n=((d>c)and c or d)*90+30
a.simg_bg:setSize(CCSizeMake(n,20+110*e))
end
function _closeSecondaryPopup(a)
if a.isPalyBag then return end
a.isPalyBag=true
a.isOpenBag=false
local b=CCArray:create()
b:addObject(CCFadeOut:create(a.duration))
b:addObject(CCCallFunc:create(function()
if a.simg_bg then
a.simg_bg:removeFromParentAndCleanup(true)
a.simg_bg=nil
a.isPalyBag=false
end
end))
a.simg_bg:runAction(CCSequence:create(b))
end
function _toggleSecondaryPopup(a,b,c)
if a.isPalyBag then return end
if a.isOpenBag then
c(a)
a:setMenuOutSideClose(false)
else
b(a)
a:setMenuOutSideClose(true,function()
c(a)
a:clearMenuRootLayout()
end)
end
end
function openBagSecondaryList(a,b)
a:_openSecondaryPopup(g.menuConst.MAIN_MENU_BIG_BAG,a.initEquipBtns,b)
end
function initEquipBtns(a)a:_populateSecondaryBtns(a.proxy:getMenulistBottom3(),9)end
_B(_M,"closeBagSecondaryList",124)
function initMainBtns(a)
a.btnData=a.proxy:getMenulistBottom2()
a.btnsLayer=a:createLayer()
a.img_buttonBg:addChild(a.btnsLayer)
local b=8
local c=#a.btnData
local d=math.ceil(c/b)
for e,f in ipairs(a.btnData)do
local h=100*math.floor((e-1)%b)+70
local i=(40+d*100)-math.ceil((e)/b)*110
local j=a.MainMenuBtn:new(f)
local k=a.MenuButtonDto:new()
k:setData(f)
a.btnBtns[k["btnName"]]=j
j:setPosition(ccp(h,i))
if k["btnName"]=="junxuku"then
local l=1
end
local m=g.mainRedPointManager:checkRedPointTypeById(k["btnName"])
j:showRedPoint(m["isShow"])
j:showNewTips(m["isNew"])
j:showNum(m["num"])
a.btnsLayer:addChild(j)
end
local n=#a.btnData*100
if c>b then
n=b*100
end
a.img_buttonBg:setSize(CCSizeMake(n+50,20+110*math.ceil((c)/b)))
a.img_buttonBg:setScaleX(0.01)
end
_B(_M,"removeBtnsLayer",2238)
function initRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0,0));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(55,55))
a.panel_more:addChild(a.icon)
end
function setRpState(a)a.icon:setVisible(a:checkRedPoint())end
local function applySubmenuBtnRp(a,b,c)
local d=a.menuTab and a.menuTab[b]
if d then
d:showRedPoint(false)
d:showNewTips(false)
if c["isShow"]then
d:showRedPoint(c["isShow"])
elseif c["isNew"]then
d:showNewTips(c["isNew"])
end
end
end
function setERpState(a)
if a.menuTab and a.menuTab[g.menuConst.MAIN_MENU_BIG_BAG]then
applySubmenuBtnRp(a,g.menuConst.MAIN_MENU_BIG_BAG,a:checkBagRedPoint())
end
end
function setLRpState(a)
if a.menuTab and a.menuTab[g.menuConst.MAIN_MENU_LEGION_ENTER]then
applySubmenuBtnRp(a,g.menuConst.MAIN_MENU_LEGION_ENTER,a:checkLegionRedPoint())
end
end
function checkRedPoint(a)
if a.isOpen then return false end
for b,c in ipairs(a.btnData)do
local d=a.MenuButtonDto:new()
d:setData(c)
local e=g.mainRedPointManager:checkRedPointTypeById(d["btnName"])
if d["nodeId"]==0 or g.mainData.openSwitchData:isAlreadyOpen(d["nodeId"])then
if e["isShow"]or e["isNew"]then
return true
end
end
end
return false
end
local function aggregateSubmenuRp(a,b)
local c={}
for d,e in ipairs(b)do
local f=a.MenuButtonDto:new()
f:setData(e)
local h=g.mainRedPointManager:checkRedPointTypeById(f["btnName"])
if f["nodeId"]==0 or g.mainData.openSwitchData:isAlreadyOpen(f["nodeId"])then
if h["isShow"]or h["isNew"]then
if not c["isShow"]then c["isShow"]=h["isShow"]end
if not c["isNew"]then c["isNew"]=h["isNew"]end
end
end
end
return c
end
function checkBagRedPoint(a)
if a.isOpenBag then return false end
return aggregateSubmenuRp(a,a.proxy:getMenulistBottom3())
end
function checkLegionRedPoint(a)return aggregateSubmenuRp(a,a.proxy:getMenulistBottom13())end
function addNoter(a)
regNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK,a.closeSecondaryList,a)
regNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a._setMenuRedPoint,a)
regNotification(g.noteConst.NOTE_GUIDE_COMPOSE,a.updateGuide,a)
regNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,a.updateGuide,a)
regNotification(g.menuConst.NOTE_MAIN_MENU_BUTTON_RESET,a.resetMenuButton,a)
regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a.openSwitch,a)
regNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a.KeyBackHandler,a)
end
function removeNoter(a)
removeNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK,a)
removeNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a)
removeNotification(g.noteConst.NOTE_GUIDE_COMPOSE,a)
removeNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,a)
removeNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a)
removeNotification(g.menuConst.NOTE_MAIN_MENU_BUTTON_RESET,a)
removeNotification(g.noteConst.NOTE_BACK_KEY_CLICK,a)
end
function KeyBackHandler(a,b)
if b.data=="backClicked"then
if a.isOpen then
a:onMore()
end
if a.isOpenBag then
a:openSecondaryList()
end
end
end
function closeSecondaryList(a)
if a.isOpen then
a:onMore()
end
if a.isOpenBag then
a:openSecondaryList()
end
end
function openLegionSecondaryList0(a,b)
a:_toggleSecondaryPopup(a.openLegionSecondaryList,a.closeLegionSecondaryList)
end
_B(_M,"closeLegionSecondaryList",124)
function openLegionSecondaryList(a,b)
a:_openSecondaryPopup(g.menuConst.MAIN_MENU_LEGION_ENTER,a.initLegionBtns,b)
end
function initLegionBtns(a)a:_populateSecondaryBtns(a.proxy:getMenulistBottom13(),2)end
function openSoulStoneSecondaryList0(a,b)
a:_toggleSecondaryPopup(a.openSoulStoneSecondaryList,a.closeLegionSecondaryList)
end
_B(_M,"closeSoulStoneSecondaryList",124)
function openSoulStoneSecondaryList(a,b)
a:_openSecondaryPopup(g.menuConst.MAIN_MENU_SOUL_STONE_LIST,a.initSoulStoneBtns,b)
end
function initSoulStoneBtns(a)a:_populateSecondaryBtns(a.proxy:getMenulistBottom15(),2)end
function _setMenuRedPoint(a,b)
local c=b.data
if c["isAct"]then return end
local d=a.menuTab[c["key"]]
if d then
d:showRedPoint(c["isShow"])
d:showNewTips(c["isNew"])
d:showNum(c["num"])
return
end
if a.isOpen==false then
a:setRpState()
else
if a.btnBtns[c["key"]]then
a.btnBtns[c["key"]]:showRedPoint(c["isShow"])
a.btnBtns[c["key"]]:showNewTips(c["isNew"])
a.btnBtns[c["key"]]:showNum(c["num"])
end
end
if a.isOpenBag==false then
a:setERpState()
a:setLRpState()
else
if a.bagBtns[c["key"]]then
a.bagBtns[c["key"]]:showRedPoint(c["isShow"])
a.bagBtns[c["key"]]:showNewTips(c["isNew"])
a.bagBtns[c["key"]]:showNum(c["num"])
end
end
if c["key"]==g.menuConst.MAIN_MENU_WUJIANG then
a:updateGuide()
end
end
function initRightBtn(a)
for b,c in ipairs(a.proxy:getMenulistRight())do
local d=1090-(95*(b-1))
local e=10
a:initMenuBtn(c,ccp(d,e))
end
for f,g in ipairs(a.proxy:getMenulistBottom())do
local h=50+(95*(f-1))
local i=10
a:initMenuBtn(g,ccp(h,i))
end
end
function openSwitch(a)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_133)then
a:resetMenuButton()
end
a:updateGuideOfPreySpirit()
end
function resetMenuButton(a)
for b,c in pairs(a.menuTab)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.menuTab={}
a:initRightBtn()
Logger.showInfo("resetMenuButton==")
end
function initMenuBtn(a,b,c)
local d=a.MainMenuBtn:new(b)
local e=a.MenuButtonDto:new()
e:setData(b)
a.menuTab[e["btnName"]]=d
d:setPosition(c)
if e.btnName==g.menuConst.MAIN_MENU_LEGION_ENTER then
d:setSecondaryListCb(function(b)a:openLegionSecondaryList0(b)end)
elseif e.btnName==g.menuConst.MAIN_MENU_SOUL_STONE_LIST then
d:setSecondaryListCb(function(b)a:openSoulStoneSecondaryList0(b)end)
else
d:setSecondaryListCb(function(b)a:openSecondaryList(b)end)
end
local f=g.mainRedPointManager:checkRedPointTypeById(e["btnName"])
d:showRedPoint(f["isShow"])
d:showNewTips(f["isNew"])
d:showNum(f["num"])
a.img_btnBg:addChild(d)
end
function updateGuide(a,b)
if b~=nil and b.data.isShow==false then
if a.curGuide~=g.menuConst.MAIN_MENU_WUJIANG then
return
end
a:hideHand()
return
end
local c=g.menuConst.MAIN_MENU_WUJIANG
a.curGuide=g.menuConst.MAIN_MENU_WUJIANG
local d=a.menuTab[c]
local e=g.mainRedPointManager:checkRedPointTypeById(g.menuConst.MAIN_MENU_WUJIANG)
if g.guideManager:getMainGuideRunningState()==true then
a:hideHand()
end
if e["isShow"]==true and g.guideManager:checkHasCompleteByOnceGuideId(10001)==false and
g.guideManager:getMainGuideRunningState()==false then
if g.mainData.userdata.level>=8 and g.mainData.userdata.level<=9 then
local f=d:getSize()
local h,i=d:getPosition()
local j=d:getParent():convertToWorldSpace(ccp(h,i+f.height/2))
j=g.util:adapterPosition(j,false)
a:showGuideFrame(d,f.width,f.height)
return
end
end
a:hideHand()
end
function updateGuideOfPreySpirit(a)
local b=g.menuConst.MAIN_MENU_LIEHUN
a.curGuide=g.menuConst.MAIN_MENU_LIEHUN
local c=a.menuTab[b]
if g.mainData.openSwitchData:isAlreadyOpen(69)==true and g.guideManager:checkHasCompleteByOnceGuideId(10401)==false and
g.guideManager:getMainGuideRunningState()==false and c~=nil and g.mainData.userdata.level<=75 then
local d=c:getSize()
local e,f=c:getPosition()
local h=c:getParent():convertToWorldSpace(ccp(e,f+d.height/2))
h=g.util:adapterPosition(h,false)
a:showGuideFrame(c,d.width,d.height)
return
end
a:hideHand()
end
_B(_M,"showGuideFrame",6590,"hideHand",2729)
function openSecondaryList(a,b)
a:_toggleSecondaryPopup(a.openBagSecondaryList,a.closeBagSecondaryList)
end
_B(_M,"createLayer",1857,"setOpenSwitchData",3849,"getBtnByNodeId",3850,"createInstance",239)
function dispose(a)
g.guideManager:unregister(a)
a._guideDto=nil
a.curGuide=nil
if a.chat then a.chat:dispose()end
a:clearMenuRootLayout()
a:removeNoter()
for b,c in pairs(a.menuTab)do
c:dispose()
end
a.icon=nil
a.menuTab={}
super.dispose(a)
end
function regGuide(a)
if a._guideDto==nil then
g.guideManager:register(a)
a:updateGuide()
a:updateGuideOfPreySpirit()
Logger.showInfo("self:updateGuideOfPreySpirit()==")
end
end
function getGuideName(a)return"MainMenu"end
function getBtnByName(a,b,c)
if a.menuTab[b]then
if c then c(a.menuTab[b])end
return
end
if not a.isOpen then
local d=function()
if c then c(a.btnBtns[b])end
end
a:onMore(d)
else
if c then c(a.btnBtns[b])end
end
end
function guideProcess(a,b)
a._guideDto=b
local c=function()
if b.subFlag==2 then
local c=g.databaseManager.currentConfigReader:getCopyJumpLevelGuide()
local d=g.mainData.userdata.level
if d>=c[1]and d<=c[2]then
g.guideManager:jump(a._guideDto)
return
end
end
g.guideManager:nextStep(b)
end
local d=nil
local e=nil
if b.subFlag==2 then
d=g.menuConst.MAIN_MENU_FUBEN
e=a.menuTab[d]
elseif b.subFlag==3 then
d=g.menuConst.MAIN_MENU_ZHENRONG
elseif b.subFlag==4 then
d=g.menuConst.MAIN_MENU_WUJIANG
elseif b.subFlag==5 then
d=g.menuConst.MAIN_MENU_ZHENGZHAN
e=a.menuTab[d]
elseif b.subFlag==6 then
d=g.menuConst.MAIN_MENU_CHOUKA
e=a.menuTab[d]
elseif b.subFlag==7 then
e=a.menuTab[g.menuConst.MAIN_MENU_TIANMING]
elseif b.subFlag==8 then
e=a.menuTab[g.menuConst.MAIN_MENU_XIAOYOUXI]
elseif b.subFlag==15 then
if g.mainData.bagData:checkSoulPoint()==false then
g.guideManager:jump(a._guideDto)
return
end
d=g.menuConst.MAIN_MENU_WUJIANG
e=a.menuTab[d]
elseif b.subFlag==20 then
g.guideUIManager:lockScreen(ccp(0,0),0,0)
UIEffectUtil:delayDoCallback(a,30,function()
g.guideUIManager:unlockScreen()
Logger.showInfo("yanshixiayibu duihua")
g.guideManager:nextStep(b)
end)
return
else
g.guideManager:nextStep(b)
return
end
local function f(a)
e=a
e:regGuideCb(c)
local d,f=e:getPosition()
local h=e:getSize()
local i=5
if b.subFlag==8 or b.subFlag==5 then
i=25
end
local j=e:getParent():convertToWorldSpace(ccp(d,f+h.height/2))
if b.subFlag==2 then
j=e:getParent():convertToWorldSpace(ccp(d,f+h.height/2))
i=25
end
j=g.util:adapterPosition(j,false)
if b.isLock then
g.guideUIManager:lockScreen(j,h.width/2-i,h.height/2-i)
if b.isBlackBg then
g.guideUIManager:setBlack(j,h.width/2-i,h.height/2-i)
end
end
g.guideUIManager:showGuideFrame(j,h.width/2-i,h.height/2-i)
end
if e then
f(e)
else
a:getBtnByName(d,f)
end
end
_B(_M,"guideClear",108) end end,true)
_R("game/modules/main/menu/MainMenuBtn",function(...) module(...,_SU"BaseUI",_PS)
Button=_RU"Button"
MainMenuProxy=_RM"main.menu.MainMenuProxy"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
MainTownConst=_RM"main.MainTownConst"
function ctor(a,b)
a.width=100
a.dto=a.MenuButtonDto:new()
a.dto:setData(b)
a.proxy=a.MainMenuProxy:ins()
a:init()
a:checkNodeOpen()
end
function init(a)
a.isTx=false
if type(a.dto["btnIcon"])=="string"then
a:initCommonBtn()
else
a.isTx=true
a:initTxBtn()
end
a:initNumTips()
a:initShouchongTX()
a:initRedPoint()
end
function initShouchongTX(a)
if a.dto["btnName"]~=g.menuConst.MAIN_MENU_SHOUCHONG then
return
end
end
function addEffectTipsByName(a,b,c)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="main/"
a.effectTips=g.actionDisplayManager:getActionSprite(d)
a.effectTips:setAnchorPoint(ccp(0.5,0))
a.effectTips:setPosition(c)
a.effectTips:play()
a:addNode(a.effectTips)
a.effectTips:setVisible(false)
end
function initCommonBtn(a)
local b=g.resPathConst.PublicSource.."main_button/"
local c={b..a.dto["btnIcon"],b..a.dto["btnIcon"],""}
a.btn=Button:new{title="",onClick=nil,bgs=c,}
a:addChild(a.btn)
a.btn:setScale(0.8)
a.btn:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.dto.soundId and a.dto.soundId~=0 then
AudioEngine.playEffectByID(a.dto.soundId)
end
if a.dto.nodeId==0 or g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,false)then
a.btn:setScale(0.7)
g.util:shader(a.btn,1,false,true)
else
end
else
local d=false
if c==TOUCH_EVENT_ENDED then
if a.btnFunc then a:btnFunc()end
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d and a.btn then
if a.dto.nodeId==0 or g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,false)then
a.btn:setScale(0.8)
g.util:shader(a.btn,0)
end
end
end
end)
a.btn:setAnchorPoint(CCPoint(0.5,0))
end
function initTxBtn(a)
a.btn=createLayer()
if a.dto["btnName"]==g.menuConst.MAIN_MENU_FUBEN then
a.btn:setSize(CCSize(130,130))
else
a.btn:setSize(CCSize(88,88))
end
a.btn:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a.btn:setBackGroundColor(ccc3(9,9,9))
a.btn:setTouchEnabled(true)
a.btn:setBackGroundColorOpacity(0)
a.btn:setAnchorPoint(ccp(0.5,0))
a.btn:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.dto.soundId and a.dto.soundId~=0 then
AudioEngine.playEffectByID(a.dto.soundId)
end
elseif c==TOUCH_EVENT_ENDED then
a:btnFunc()
end
end)
a:addChild(a.btn)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id=a.dto["btnIcon"][1]
b.path="main/"
a.effectBtn=g.actionDisplayManager:getActionSprite(b)
a.effectBtn:setAnchorPoint(ccp(0,0))
a.effectBtn:setPosition(ccp(a.dto["btnIcon"][7],a.dto["btnIcon"][8]))
if a.dto["btnIcon"][9]then a.effectBtn:setScale(a.dto["btnIcon"][9])end
a.btn:addNode(a.effectBtn)
a.effectBtn:play()
if a.dto["btnIcon"][6]~=0 then
a.effectBtn:setTimeScale(a.dto["btnIcon"][6])
end
if a.dto["btnIcon"][5]~=0 then
local c=function()
local b=function()a.effectBtn:play()end
g.util:performWithDelay(a.effectBtn,b,a.dto["btnIcon"][5])
end
a.effectBtn:setCallBack(function()c()a.effectBtn:stop()end)
end
local d=string.format("%s%s%s",g.resPathConst.UiSource,"main/word/",a.dto["btnIcon"][2])
a.wordIcon=ImageView:create()
a.wordIcon:setAnchorPoint(CCPoint(0,0));
a.wordIcon:loadTexture(d)
a.wordIcon:setPosition(ccp(a.dto["btnIcon"][3],a.dto["btnIcon"][4]))
a.btn:addChild(a.wordIcon)
end
_B(_M,"createLayer",1857)
function initRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0,0));
a.icon:loadTexture(b)
local c=a.dto["redPos"]or{20,60}
a.icon:setPosition(ccp(c[1],c[2]))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function initNumTips(a)
a.numTips=a:createLayer()
local b=g.resPathConst.PublicSource.."icon/public_icon_red2.png"
local c=ImageView:create()
c:setAnchorPoint(CCPoint(.5,.5))
c:loadTexture(b)
a.numTips:addChild(c)
a:addChild(a.numTips)
a.label=Label:create()
a.label:setAnchorPoint(CCPoint(.5,.5))
a.label:setFontSize(18)
a.numTips:addChild(a.label)
a.numTips:setPosition(ccp(30,60))
a.numTips:setVisible(false)
end
function showNum(a,b)
if a.dto.nodeId~=0 then
if not g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,false)then
return
end
end
if b then
a.label:setText(b)
a.numTips:setVisible(b>0)
end
end
function showNewTips(a,b)
if a.dto.nodeId~=0 then
if not g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,false)then
return
end
end
if b==true then
a:addNewTips()
elseif b==false then
a:removeNewTips()
end
end
function addNewTips(a)
if a.effectSprite then return end
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="newziUI"
b.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(b)
a.effectSprite:setPosition(ccp(-20,80))
a:addNode(a.effectSprite)
a.effectSprite:play()
end
_B(_M,"removeNewTips",3197,"playEffectBtnByState",36)
function checkNodeOpen(a)
if a.dto.nodeId~=0 then
if g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,false)then
if a.effectBtn then a.effectBtn:play()end
else
if a.effectBtn then a.effectBtn:stop()end
end
end
end
function showRedPoint(a,b)
if a.dto.nodeId~=0 then
if not g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,false)then
return
end
end
if a.dto["btnName"]==g.menuConst.MAIN_MENU_JIANGLIZHONGXIN then
a:setVisible(b)
end
if b then
a.icon:setVisible(true)
elseif b==false then
a.icon:setVisible(false)
end
if a.effectTips then
a.effectTips:setVisible(b or false)
a.icon:setVisible(false)
end
end
function setTouchEnabled(a,b)a.btn:setTouchEnabled(b)end
function fadeOut(a,b)a.btn:runAction(CCFadeOut:create(b))end
function fadeIn(a,b)a.btn:runAction(CCFadeIn:create(b))end
_B(_M,"createInstance",239)
function btnFunc(a)
if a.dto.nodeId~=0 and not g.mainData.openSwitchData:isAlreadyOpen(a.dto.nodeId,true)then
return
end
if a.proxy:checkSecondaryByBtnName(a.dto)then
if a.openSecondaryList then a.openSecondaryList(a.dto)end
else
g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)
sendNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK)
sendNotification(MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK_TWO)
end
a:_checkGuideCb()
if g.menuConst.MAIN_MENU_XIAOHAOJIANBAN==a.dto["btnName"]then
if a.proxy.isGoToRebel==false then
a.proxy.isGoToRebel=true
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_MENU_XIAOHAOJIANBAN})
end
end
end
function openBtn(a)if a.effectBtn then a.effectBtn:play()end end
function setSecondaryListCb(a,b)a.openSecondaryList=b end
function getSize(a)return a.btn:getSize()end
_B(_M,"regGuideCb",555)
function _checkGuideCb(a)
if a._guideCb then
a._guideCb()
a._guideCb=nil
end
end
function dispose(a)
a.proxy=nil
a:removeNewTips()
a.btn=nil
a.numTips=nil
if a.effectBtn then a.effectBtn:dispose()end
if a.effectTips then a.effectTips:dispose()a.effectTips:removeFromParentAndCleanup(true)end
super.dispose(a)
end end)
_R("game/modules/main/menu/MainMenuProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function toString()return"MainMenuProxy"end
_B(_M,"ctor",1013)
function init(a)
a.rebelTimes={{000000,020000},{120000,140000},{180000,200000}}
a.isGoToRebel=false
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_ZHANHUN_BAG]=function()return not g.mainData.userdata.spirit_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_LIEHUN]=function()return not g.mainData.userdata.spirit_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_WOELD]=function()return not g.mainData.userdata.guildwar_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_LIULANQI]=function()
return g.advertiseManager:getBShowAct()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_PET_BAG]=function()return not g.mainData.userdata.pet_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_GUOJIAZHUANHUAN]=function()return not g.mainData.userdata.swap_country_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_GODARM_BAG]=function()return not g.mainData.userdata.godArm_close end
a.limitBtnCheckFuns[g.menuConst.NOTE_HALIDOM_UPGRADE_STATE]=function()return not g.mainData.userdata.halidom_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_GEM_BAG]=function()return not g.mainData.userdata.halidom_close end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_HUANGCHENG]=function()return not g.SDKUtil.getAppleReviewState()end
a.limitBtnCheckFuns[g.menuConst.MAIN_MENU_YANWU_BAG]=function()return not g.mainData.userdata.yanwu_close end
g.mainData.userdata:bindSetter("level",a._levelChange,a)
end
function _levelChange(a)a:_levelChangeCheckNewBtnShow()end
function _levelChangeCheckNewBtnShow(a)
local b=g.mainData.userdata.level
local c=g.databaseManager.mainMenuButtonReader:getRowById(1)
for d=1,c["button_number"]do
if c["button_"..d][7]==b then
sendNotification(g.menuConst.NOTE_MAIN_MENU_BUTTON_RESET)
return
end
end
end
function getMenulistRight(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(6)
local c={}
for d=1,b["button_number"]do
if a:checkBtnShowByBtnData(b["button_"..d])then
table.insert(c,b["button_"..d])
end
end
return c
end
function getMenulistBottom(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(1)
local c={}
for d=1,b["button_number"]do
if a:checkBtnShowByBtnData(b["button_"..d])then
local e=b["button_"..d][3]
if g.menuConst.MAIN_MENU_HUANGCHENG==e then
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_133)then
table.insert(c,b["button_"..d])
end
elseif g.menuConst.MAIN_MENU_TIANMING==e then
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_133)then
table.insert(c,b["button_"..d])
end
elseif g.menuConst.MAIN_MENU_LEGION_ENTER==e then
if a:isLegionCrossServerOpen()then
table.insert(c,b["button_"..d])
else
table.insert(c,g.databaseManager.mainMenuButtonReader:getRowById(13)["button_1"])
end
else
table.insert(c,b["button_"..d])
end
end
end
return c
end
function isLegionCrossServerOpen(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(13)
if b["button_number"]and b["button_number"]>1 then
return a:checkBtnShowByBtnData(b["button_2"])and not g.mainData.userdata.cross_guild_close
end
end
_B(_M,"cheak",2)
function getMenulistBottom2(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(5)
local c={}
for d=1,b["button_number"]do
if a:checkBtnShowByBtnData(b["button_"..d])then
table.insert(c,b["button_"..d])
end
end
return c
end
function getMenulistBottom13(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(13)
local c={}
for d=1,b["button_number"]do
if a:checkBtnShowByBtnData(b["button_"..d])then
table.insert(c,b["button_"..d])
end
end
return c
end
function getMenulistBottom15(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(15)
local c={}
for d=1,b["button_number"]do
if a:checkBtnShowByBtnData(b["button_"..d])
and g.mainData.openSwitchData:isAlreadyOpen(b["button_"..d][4])then
table.insert(c,b["button_"..d])
end
end
return c
end
function getMenulistBottom3(a)
local b=g.databaseManager.mainMenuButtonReader:getRowById(7)
local c={}
for d=1,b["button_number"]do
if a:checkBtnShowByBtnData(b["button_"..d])then
table.insert(c,b["button_"..d])
end
end
return c
end
_B(_M,"checkBtnShowByBtnData",5399)
function getTipsButton(a)
if g.SDKUtil.getAppleReviewState()then
return{}
end
local b=g.databaseManager.mainMenuButtonReader:getRowById(9)
local c={}
for d=1,b["button_number"]do
table.insert(c,b["button_"..d])
end
return c
end
function getFastTipsButton(a)
if g.SDKUtil.getAppleReviewState()then
return{}
end
local b=g.databaseManager.mainMenuButtonReader:getRowById(14)
local c={}
for d=1,b["button_number"]do
table.insert(c,b["button_"..d])
end
return c
end
function getFuncOpenList(a)
local b=g.databaseManager.openSwitchReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.openSwitchReader:getRowById(e)
if f["is_open"]==1 then
f.isOpen=g.mainData.openSwitchData:isAlreadyOpen(f["id"])
table.insert(c,f)
end
end
a:sortFuncOpen(c)
return c
end
_B(_M,"sortFuncOpen",6287)
function checkSecondaryByBtnName(a,b)
if not a.SecondaryBtns then
a.SecondaryBtns={}
a.SecondaryBtns[g.menuConst.MAIN_MENU_BIG_BAG]=function()return true end
a.SecondaryBtns[g.menuConst.MAIN_MENU_LEGION_ENTER]=function()return true end
a.SecondaryBtns[g.menuConst.MAIN_MENU_KUAFUZHENGBA]=function()return true end
a.SecondaryBtns[g.menuConst.MAIN_MENU_XIANSHIHUODONG]=function()return true end
a.SecondaryBtns[g.menuConst.MAIN_MENU_SOUL_STONE_LIST]=function()return true end
a.SecondaryBtns[g.menuConst.MAIN_MENU_CHOUKA]=function()
print("level======",g.mainData.userdata.level,b["openLv"])
return g.mainData.userdata.level>=b["openLv"]end
end
return a.SecondaryBtns[b["btnName"]]and a.SecondaryBtns[b["btnName"]]()
end
_B(_M,"essentialData",37) end)
_R("game/modules/main/menu/MainTipsMoreItem",function(...) module(...,_SM"main.menu.BaseOverflowTipsMenu",_PS)
MainTownConst=_RM"main.MainTownConst"
function ctor(a)
super.ctor(a)
a.duration=0.1
a.proxy=a.MainMenuProxy:ins()
a.legionBattleProxy=a.LegionBattleProxy:ins()
a:initBtnData()
a:initLayout()
a:setRpState()
a:addNoter()
end
function initBtnData(a)a.moreTab={}a:_initOverflowTipsRegistry(a.proxy:getFastTipsButton())end
function addNoter(a)
if not hasNotification(a.MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK_TWO,a)then
regNotification(a.MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK_TWO,a.closeMoreBtn,a)
end
a:_regCommonOverflowNoters()
end
function _onClearState(a,b)
local c=b.data
if a.tipsNodes and a.tipsNodes[c["key"]]then
local d=a.btnNames[c["key"]]
if a.tipsNodes[c["key"]]()then
if a.menuTab[d]then return end
a.Image_red:setVisible(true)
a.panel:setVisible(true)
end
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_main_tipsMore")
a:addChild(a.panel)
a.img_more=a.panel:getUIByName("Image_plus")
a.Panel_mask=a.panel:getUIByName("Panel_mask")
a.Image_red=a.panel:getUIByName("Image_red")
a.img_buttonBg=a.panel:getUIByName("Image_buttonBg")
a.img_more:setScale(0.8)
a.img_buttonBg:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setVisible(a:isTipsBtnShow())
end
function createTabEvent(a)
return{
["Panel_more"]=function()
if a.isRotate then return end
sendNotification(a.MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK)
a:onMore()
end,
}
end
function createTabSound(a)return{["Panel_more"]=g.soundConst.SOUND_TX_GENGDUO_BTN}end
function closeMoreBtn(a)
if a.isOpen then
a:onMore()
end
end
function onMore(a)
local b=0
if a.isOpen then
a:setMenuOutSideClose(false)
a:closeMoreMenu()
a:setRpState()
else
a.Image_red:setVisible(false)
a:openMoreMenu()
a:setMenuOutSideClose(true,function()
a:closeMoreMenu()
a:rotateToPlus(0)
a:setRpState()
end)
end
a:rotateToPlus(b)
end
function openMoreMenu(a,b)
a.img_buttonBg:setVisible(true)
a:initTipsBtn()
local c=CCArray:create()
c:addObject(CCScaleBy:create(a.duration,100,1))
c:addObject(CCCallFunc:create(function()a.isRotate=false end))
a.img_buttonBg:runAction(CCSequence:create(c))
a.isRotate=true
a.isOpen=true
end
function closeMoreMenu(a)
a.isOpen=false
local b=CCArray:create()
b:addObject(CCScaleBy:create(a.duration,0.1,1))
b:addObject(CCCallFunc:create(function()
a.img_buttonBg:setVisible(false)
a:removeBtnsLayer()
end))
a.img_buttonBg:runAction(CCSequence:create(b))
end
_B(_M,"removeBtnsLayer",2238)
function rotateToPlus(a,b)
local c=CCSequence:createWithTwoActions(
CCRotateTo:create(a.duration,b),
CCCallFunc:create(function()a.isRotate=false end)
)
a.img_more:runAction(c)
a.isRotate=true
end
function setMenuOutSideClose(a,b,c)
if b then
if a._rootLayout then
Logger.showTrace("这里重复添加了。。。。。。。")
return
end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize)
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
a._rootLayout:addTouchEventListener(function(b,d)
if d==2 then
if c then c()end
a:clearMenuRootLayout()
end
end)
a.Panel_mask:addChild(a._rootLayout)
else
a:clearMenuRootLayout()
end
end
function clearMenuRootLayout(a)
a.menuTab={}
if a._rootLayout then
a._rootLayout:removeFromParentAndCleanup(true)
a._rootLayout=nil
end
end
function setRpState(a)a.Image_red:setVisible(a:isTipsBtnShow())end
function initTipsBtn(a)
a.moreTab={}
a.btnsLayer=a:createLayer()
a.img_buttonBg:addChild(a.btnsLayer)
for b,c in ipairs(a.btnDatas)do
local d=a.MenuButtonDto:new()
d:setData(c)
if a.nameFuncTab[d.btnName]and a.nameFuncTab[d.btnName]()then
local e=a:addBtn(c,ccp(0,0))
table.insert(a.moreTab,e)
a.btnsLayer:addChild(e)
end
end
a:setBtnsPosition()
end
function isTipsBtnShow(a)
for b,c in ipairs(a.btnDatas)do
local d=a.MenuButtonDto:new()
d:setData(c)
if a.nameFuncTab[d.btnName]and a.nameFuncTab[d.btnName]()then
return true
end
end
return false
end
function setBtnsPosition(a)
local b=8
local c=#a.moreTab
local d=math.ceil(c/b)
for e,f in ipairs(a.moreTab)do
local g=80*math.floor((e-1)%b)+60
local h=(30+d*80)-math.ceil(e/b)*80
f:setPosition(ccp(g,h))
end
local i=(c>b)and(b*80)or(c*80)
local j=math.max(130,20+80*d)
a.img_buttonBg:setSize(CCSizeMake(i+50,j))
a.img_buttonBg:setScaleX(0.01)
end
function addBtn(a,b,c)return a:_createConfiguredMenuBtn(b,c)end
function removeAllBtn(a)a:clearMenuRootLayout()end
function dispose(a)
removeNotification(a.MainTownConst.NOTE_MAIN_TOWN_MORE_BUTTON_BACK_TWO,a)
super.dispose(a)
end end)
_R("game/modules/main/menu/MenuButtonDto",function(...) module(...,seeall("lib.Class"),_PS)
function ctor(a,...)
a.btnIcon=nil
a.linkId=nil
a.btnName=nil
a.nodeId=nil
a.soundId=nil
a.redPos=nil
end
function setData(a,b)
a.btnIcon=b[1]
if type(b[2])=="table"then
a.linkId=b[2][1]
a.linkData=b[2][2]
else
a.linkId=b[2]
end
a.btnName=b[3]
a.nodeId=b[4]
a.soundId=b[5]
a.redPos=b[6]
a.openLv=b[7]
a:setIconChange()
end
function setIconChange(a,b)
if g.linkTargetTypeConst.TARGET_TYPE_IDS[a.linkId]==g.linkTargetTypeConst.TARGET_TYPE_WEBACT then
local c=g.advertiseManager:getNewWebData()
if c and c.button_ico and c.button_ico~="1"then
a.btnIcon=c.button_ico..".png"
end
end
end end)
_R("game/modules/main/menu/NewMoreBtn",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)ActTimeLimitGiftProxy=require("game.modules.activity.actTimeLimitGift.ActTimeLimitGiftProxy")
LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
function ctor(self)super.ctor(self)self:init()end
function init(self)self:addNoter()self:initNewBtns()self.curLevel=g.mainData.userdata.level end
function initNewBtns(self)self.new_more_panel=g.baseJsonUI:new("UI_main_more")self:addChild(self.new_more_panel)
self.new_more_panel:setVisible(false)self.label_time=self.new_more_panel:getUIByName("Label_time")g.util.addLabelStroke(self.label_time,ccc3(0,0,0),2)
if ActTimeLimitGiftProxy:ins():actTimeLimitGiftIsOpen()then self:newMoreVisible()self:actTimeLimitGiftTimer()
self:initNewMoreRedPoint()end self.new_more_panel:addEvent(self:createNewMoreTabEvent())self.new_more_panel:addTouchBeginSoundMap(self:createNewMoreTabSound())
end function newMoreVisible(self)local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()if not actTimeLimitGiftProxy:actTimeLimitGiftIsOpen()then
self.new_more_panel:setVisible(false)return end local info=actTimeLimitGiftProxy:getInfoForView()self.new_more_panel:setVisible(false)
if#info>0 then self.new_more_panel:setVisible(true)end end
function actTimeLimitGiftTimer(self)local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()if not actTimeLimitGiftProxy:actTimeLimitGiftIsOpen()then
return end local info=actTimeLimitGiftProxy:getInfoForView()self.label_time:setVisible(true)if#info<=0 then
self.label_time:setVisible(false)return end local time=actTimeLimitGiftProxy:getLeftTimeLeast()self.label_time:setText(g.timeUtil:getTimeString(time))
self:removeTime()self._timeLblAdapter=LessTimeLabelAdapter:new()self._timeLblAdapter:regInfo(self.label_time,self._lessTimerChangeFunc,self,self._lessTimerComplete,self)
self._timeLblAdapter:setLessTime(time)end
function _lessTimerChangeFunc(self,sec)return(g.timeUtil:getTimeString(sec))end
function _lessTimerComplete(self)self:removeTime()self:newMoreVisible()self:actTimeLimitGiftTimer()end
function removeTime(self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil
end end function initNewMoreRedPoint(self)local iconPath=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
self.new_more_icon=ImageView:create()self.new_more_icon:setAnchorPoint(CCPoint(0,0));self.new_more_icon:loadTexture(iconPath)
self.new_more_icon:setPosition(ccp(60,20))self.new_more_panel:getUIByName("Button_more"):addChild(self.new_more_icon)
self:checkNewMoreRedPoint()end
function checkNewMoreRedPoint(self)local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()if not actTimeLimitGiftProxy:actTimeLimitGiftIsOpen()then
return end local info=actTimeLimitGiftProxy:getInfoForView()or{}if self.new_more_icon then self.new_more_icon:setVisible(false)end
if#info<=0 then self.new_more_icon:setVisible(false)return end self.new_more_icon:setVisible(actTimeLimitGiftProxy:hasReward())
end function refreshNewMoreUI(self)self:newMoreVisible()self:actTimeLimitGiftTimer()self:checkNewMoreRedPoint()
end function createNewMoreTabEvent(self)local tab={}tab["Button_more"]=function()self:onClickNewMoreBtn()end
return tab end function createNewMoreTabSound(self)local tab={}tab["Button_more"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function onClickNewMoreBtn(self)local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()if not actTimeLimitGiftProxy:actTimeLimitGiftIsOpen()then
g.alertSuspend:showAlert(lang("translate_2384"))return end local info=actTimeLimitGiftProxy:getInfoForView()
if#info<=0 then g.alertSuspend:showAlert(lang("translate_2501"))return end g.moduleManager.open(g.panelNameConst.actTimeLimitGiftPanel)
end function checkData(self)local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()local cfg_index=nil
local info=actTimeLimitGiftProxy:getInfo()local all_id_tab=g.databaseManager.actTimeLimitGiftPanelReader:getAllIds()
local count=#all_id_tab for i=1,count do local id=all_id_tab[i]local db_data=actTimeLimitGiftProxy:getDBReaderRowById(id)
if g.mainData.userdata.level>=db_data.level then local info_has=false for _,info_data in ipairs(info)do
if info_data.cfg_index==id then info_has=true break end end local duplicate_id=nil local duplicate=false
local before_duplicate=false if(not info_has)and i>1 then for k=1,(i-1)do local id_info_has=all_id_tab[k]
local db_data_info_has=actTimeLimitGiftProxy:getDBReaderRowById(id_info_has)for kk=1,db_data.sum_num do
if duplicate then break end local now_gift_recharge=db_data["recharge"..kk]for kkk=1,db_data_info_has.sum_num do
local before_gift_recharge=db_data_info_has["recharge"..kkk]if now_gift_recharge==before_gift_recharge then
duplicate=true duplicate_id=id_info_has break end end end if duplicate then local view_info_has=false for view_info_i,info_info_data in ipairs(info)do
if info_info_data.cfg_index==duplicate_id then view_info_has=true break end end if not view_info_has then
cfg_index=duplicate_id return cfg_index else for view_info_i,info_info_data in ipairs(info)do if info_info_data.cfg_index==duplicate_id and info_info_data.recv_time>0 then
cfg_index=id return cfg_index end end end end end end cfg_index=id end end return cfg_index end
function showNewMoreBtn(self)if self.curLevel==g.mainData.userdata.level then return end self.curLevel=g.mainData.userdata.level
if g.guideManager:getMainGuideRunningState()then return end local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()
if not actTimeLimitGiftProxy:actTimeLimitGiftIsOpen()then return end local info=actTimeLimitGiftProxy:getInfo()
local cfg_index=self:checkData()if not cfg_index then return end for i,v in ipairs(info)do if cfg_index==v.cfg_index then
return end end g.util:performWithDelay(self.new_more_panel,function()self:sendMsg(cfg_index)end,0.1)end
function sendMsg(self,cfg_index)local actTimeLimitGiftProxy=ActTimeLimitGiftProxy:ins()g.network:sendMsg(g.netConst.CS_ACTIVITY_TIME_LIMIT_GIFT_OPEN_BY_FRONT,function(ret,args)
if ret.ret=="ok"then local db_data=actTimeLimitGiftProxy:getDBReaderRowById(cfg_index)g.moduleManager.open(g.panelNameConst.actTimeLimitGiftPanel,{cfg_index=cfg_index,recharge_index=db_data.sum_num})
self:newMoreVisible()else if g.mainData.actTimeLimitGiftData.battle_failed and g.mainData.actTimeLimitGiftData.battle_failed_back_main_first then
g.mainData.actTimeLimitGiftData.battle_failed_back_main_first=false local info=actTimeLimitGiftProxy:getInfoForView()
if#info>0 then g.moduleManager.open(g.panelNameConst.actTimeLimitGiftPanel)end end end end,{tonumber(cfg_index)})
end function createNewMoreTabEvent(self)local tab={}tab["Button_more"]=function()self:onClickNewMoreBtn()end
return tab end function createNewMoreTabSound(self)local tab={}tab["Button_more"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function addNoter(self)local data=g.mainData and g.mainData.actTimeLimitGiftData if data then
data:bindSetter("info",self.refreshNewMoreUI,self)end end
function removeNoter(self)local data=g.mainData and g.mainData.actTimeLimitGiftData if data then data:unbindSetter("info",self)
end end function backUI(self)self:addNoter()end
function hideUI(self)self:removeNoter()end
function createInstance(options)return Layout:create()end
function dispose(self)self:removeNoter()self:removeTime()super.dispose(self)end
end end,true)
_R("game/modules/main/menu/OpenFuncTipsBtn",function(...) module(...,_SU"BaseUI",_PS)
MainMenuProxy=_RM"main.menu.MainMenuProxy"
function ctor(a,b)
b=b or{}
a.isCopy=b.isCopy
a.proxy=a.MainMenuProxy:ins()
a:initlayout()
local c=a.proxy:getFuncOpenList()
regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a._openSwitchHandler,a)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_main_notice")
a:addChild(a.panel)
a.pl_pos=a.panel:getUIByName("Panel_position")
a.img_open=a.panel:getUIByName("Image_open")
a.img_floor=a.panel:getUIByName("Image_floor")
a.lb_name=a.panel:getUIByName("Label_name")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
local b=g.resPathConst.PublicSource.."icon/public_icon_red2.png"
a.openIcon=ImageView:create()
a.openIcon:setAnchorPoint(CCPoint(.5,.5))
a.openIcon:loadTexture(b)
a.pl_pos:addChild(a.openIcon)
a.panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a.pl_pos:setScale(0.9)
g.util:shader(a.openIcon,1,false,true)
else
local d=false
if c==TOUCH_EVENT_ENDED then
a:btnFunc()
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d and a.panel then
a.pl_pos:setScale(1)
g.util:shader(a.openIcon,0)
end
end
end)
local c=a.proxy:getFuncOpenList()
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_57)then
a.panel:setVisible(false)
end
if c and c[1].isOpen then
a.panel:setVisible(false)
elseif c then
a.lb_name:setText(c[1].open_function)
a:setOpenBtnImage(c[1].icon_open)
end
end
function btnFunc(a)
a:nextGuide()
g.moduleManager.open(g.panelNameConst.strengthenPowerPanel,g.strengthenPowerConst.POWER_ITEM_1)
end
function _openSwitchHandler(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_57)then
if a.panel then a.panel:setVisible(false)end
else
if a.panel then a.panel:setVisible(true)end
end
local b=a.proxy:getFuncOpenList()
if b and b[1].isOpen then
if a.panel then a.panel:setVisible(false)end
elseif b then
a.lb_name:setText(b[1].open_function)
a:setOpenBtnImage(b[1].icon_open)
end
end
function setOpenBtnImage(a,b)
local c=string.format("%sachieve/%s.png",g.resPathConst.Icon,b)
a.openIcon:loadTexture(c)
end
_B(_M,"createInstance",239)
function dispose(a)
removeNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a)
g.guideManager:unregister(a)
a.proxy=nil
super.dispose(a)
end
function getGuideName(a)return"OpenFuncTipsBtn"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a.openIcon
a:_guideLogic(c)
elseif b.subFlag==3 then
a:nextGuide()
end
end
_B(_M,"_guideLogic",7722,"guideClear",108) end)
_R("game/modules/main/menu/TipsBtnMenu",function(...) module(...,_SM"main.menu.BaseOverflowTipsMenu",_PS)
function ctor(a)
a.proxy=a.MainMenuProxy:ins()
a:_initOverflowTipsRegistry(a.proxy:getTipsButton())
a.mainLayer=a:createLayer()
a:addChild(a.mainLayer)
a:initLayout()
a:_regCommonOverflowNoters()
end
function _onClearState(a,b)
local c=b.data
if not a.curBtnNames[c["key"]]then return end
if a.tipsNodes and a.tipsNodes[c["key"]]then
local d=a.btnNames[c["key"]]
if a.tipsNodes[c["key"]]()then
if a.menuTab[d]then return end
local e,f=a:getBtnIndexByName(d)
a:addBtn(f,ccp(0,0))
a:setBtnsPosition()
else
if not a.menuTab[d]then return end
g.util:performWithDelay(a,function()a:removeBtnByBtnName(d)end,0.1)
end
end
end
function initLayout(a)
a.curBtnNames={}
for b,c in ipairs(a.btnDatas)do
local d=a.MenuButtonDto:new()
d:setData(c)
a.curBtnNames[d.btnName]=true
if a.nameFuncTab[d.btnName]and a.nameFuncTab[d.btnName]()then
a:addBtn(c,ccp(0,0))
end
end
a:setBtnsPosition()
end
function getBtnIndexByName(a,b)
for c,d in ipairs(a.btnDatas)do
local e=a.MenuButtonDto:new()
e:setData(d)
if e.btnName==b then
return c,d
end
end
return nil
end
function setBtnsPosition(a)
local b=0
local c={}
for d,e in pairs(a.menuTab)do
local f=a:getBtnIndexByName(e.dto.btnName)
c[f]=e
b=b+1
end
if b==0 then return end
local h=0
for i,j in pairs(c)do
j:setPosition(ccp(80*h,0))
h=h+1
end
a.mainLayer:setPosition(ccp(g.config.fixSize.width/2-80*(b-1)/2+10,120))
end
function addBtn(a,b,c)
local d=a:_createConfiguredMenuBtn(b,c)
a.mainLayer:addChild(d)
return d
end
function removeBtnByBtnName(a,b)
local c=a.menuTab[b]
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
a.menuTab[b]=nil
a:setBtnsPosition()
end
function removeAllBtn(a)
for b,c in pairs(a.menuTab)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.menuTab={}
end end)
_R("game/modules/main/town/MainTown",function(...) module(...,_SU"BaseUI",_PS)
MainTownProxy=_RM"main.town.MainTownProxy"
MainTownBg=_RM"main.town.MainTownBg"
MainTownNpcItem=_RM"main.town.MainTownNpcItem"
UIEffectUtil=_RU"UIEffectUtil"
FireworkButton=_RM"activityFirework.buttons.FireworkButton"
BaseRotateList=_RU"rotateList.BaseRotateList"
proxy=nil
townbg=nil
function ctor(a,b)
a.townbg=nil
a.touchPriority=b.touchPriority
a.proxy=a.MainTownProxy:ins()
a:initLayer()
a:init()
end
_B(_M,"initLayer",5302)
function init(a)
local b=a.proxy:getTownId()
local c=a.proxy:getTownInfo(b)
a.heroTable={}
a:addBindable()
a:addNoter()
a.heroShowLihui=g.mainData.configData:getConfig("hero_show_lihui")
if a.heroShowLihui then
a:initRotateList()
else
a:initLineUp()
end
a:refreshScene()
a:addFireworkButton()
g.guideManager:register(a)
end
function addFireworkButton(a)
if g.mainData.activityFireworkData:checkIsOpen()and not a.isFireworkButtonShow then
a.isFireworkButtonShow=true
a.fireworkButton=FireworkButton:new(a.fireworkRoot)
a.topLayer:addChild(a.fireworkButton)
end
end
function removeHeros(a)
if a.heroShowLihui then
if a._listItemAdapter then
a._listItemAdapter:dispose()
a._listItemAdapter:removeFromParentAndCleanup(true)
a._listItemAdapter=nil
end
else
for b,c in ipairs(a.heroTable)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
end
a.heroTable={}
end
function initRotateList(a)
local b=a.proxy.mainConfigReader["leng"]
a._listItemAdapter=BaseRotateList:new(a.touchPriority-1,a.proxy.mainConfigReader["touch"])
a._listItemAdapter:setPerspective(35)
a.mainLayer:addChild(a._listItemAdapter)
local c=a.proxy.mainConfigReader["round"]
a._listItemAdapter:setPosition(ccp(c[1],c[2]))
local d=a.proxy.mainConfigReader["scale"]
a._listItemAdapter:setScrollingScale(d[1],d[2])
a._listItemAdapter:setScrollingReSpeed(a.proxy.mainConfigReader["huadong"])
a._listItemAdapter:setScrollingMoveMultipleAngle(true)
a._listItemAdapter:setIsCirculation(true)
a._listItemAdapter:setVisibleAngle(0,0,180,180)
local e=a.proxy.mainConfigReader["touming"]
a._listItemAdapter:setMinAndMaxAlpha(e[1],e[2])
a._listItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)
local f=a.proxy.mainConfigReader["round_leng"]
a._listItemAdapter:regUI(a.MainTownNpcItem,360/b,f[1],f[2])
a:initAllHeroInfo()
end
function addNoter(a)
regNotification(g.noteConst.FORMATION_HERO_LEVEL_UP,a.refreshFormationHeroLv,a)
regNotification(g.noteConst.NOTE_USER_HERO_CHANGE,a.onHeroChange,a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroPosChange,a)
regNotification(g.noteConst.NOTE_FASHION_CHANGE,a.resetLihuiAllHeroInfo,a)
end
function removeNoter(a)
removeNotification(g.noteConst.FORMATION_HERO_LEVEL_UP,a)
removeNotification(g.noteConst.NOTE_USER_HERO_CHANGE,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.NOTE_FASHION_CHANGE,a)
end
function addBindable(a)
g.mainData.userdata:bindSetter("level",a._levelChange,a)
g.mainData.userdata:bindSetter("uname",a._unameChange,a)
g.mainData.userdata:bindSetter("utid",a._utidChange,a)
g.mainData.userdata:bindSetter("dress_id",a._utidChange,a)
end
function removeBindable(a)
g.mainData.userdata:unbindSetter("level",a)
g.mainData.userdata:unbindSetter("uname",a)
g.mainData.userdata:unbindSetter("utid",a)
g.mainData.userdata:unbindSetter("dress_id",a)
end
function initLineUp(a)
local b=#a.proxy.heroPosition
for c=1,b do
local d=a.proxy:getHeroInfo(b)
local e=a.MainTownNpcItem:new()
local f=g.mainData.userdata.hero_position_map[b]
local h={index=b,openlevel=f,heroInfo=d}
e:setData(h)
local i=a.proxy.heroPosition[b]
e:setPosition(ccp(i[1],i[2]))
e:setScale(i[3])
a.heroTable[b]=e
a.mainLayer:addChild(e)
b=b-1
end
end
function initAllHeroInfo(a)
local b=a.proxy.mainConfigReader["leng"]
local c=a.proxy.mainConfigReader["sort"]
for d=1,b do
local e=a.proxy:getHeroInfo(c[d])
local f=g.mainData.userdata.hero_position_map[c[d]]
local h={index=c[d],openlevel=f,heroInfo=e}
a.heroTable[d]=h
end
a._listItemAdapter:resetData(a.heroTable)
a._listItemAdapter:jumpToIndex(a.selectedIndex or 1)
end
function onHeroChange(a)
a.selectedIndex=1
a:removeHeros()
a.heroShowLihui=g.mainData.configData:getConfig("hero_show_lihui")
if a.heroShowLihui then
a:initRotateList()
else
a:initLineUp()
end
end
function onHeroPosChange(a,b)
local c=b.data
local d=c[1]
if a.heroShowLihui then
local e=a.proxy.mainConfigReader["sort"]
local f=1
for h,i in ipairs(e)do
if d==i then f=h end
end
local j=a._listItemAdapter:getCellByIndex(f)
local k=a.proxy:getHeroInfo(d)
local l=g.mainData.userdata.hero_position_map[d]
local m={index=d,openlevel=l,heroInfo=k}
a.heroTable[f]=m
j:setData(m)
else
local n=a.proxy:getHeroInfo(d)
local o=g.mainData.userdata.hero_position_map[d]
local p={index=d,openlevel=o,heroInfo=n}
a.heroTable[d]:setData(p)
end
end
function resetVisibleStatus(a,b)
if a.fireworkButton then
if b then
a.fireworkButton:backScene()
else
a.fireworkButton:hideScene()
end
end
end
function backScene(a)
if a.fireworkButton then
a.fireworkButton:backScene()
end
a:addBindable()
a:addNoter()
a:removeHeros()
a.heroShowLihui=g.mainData.configData:getConfig("hero_show_lihui")
if a.heroShowLihui then
a:initRotateList()
else
a:initLineUp()
end
end
function hideScene(a)
if a.fireworkButton then
a.fireworkButton:hideScene()
end
a:removeBindable()
a:removeNoter()
if a.heroShowLihui then
a.selectedIndex=a._listItemAdapter:getSelectedIndex()or 1
local b=a.proxy.mainConfigReader["leng"]
for c=1,b do
local d=a._listItemAdapter:getCellByIndex(c)
d:stopEffectSound()
end
end
end
function resetAllHeroInfo(a)
if a.heroShowLihui then
a:resetLihuiAllHeroInfo()
else
for b,c in ipairs(a.heroTable)do
local d=a.proxy:getHeroInfo(b)
local e=g.mainData.userdata.hero_position_map[b]
local f={index=b,openlevel=e,heroInfo=d}
c:setData(f)
end
end
end
function resetLihuiAllHeroInfo(a)
if not a._listItemAdapter then return end
local b=a.proxy.mainConfigReader["sort"]
for c,d in ipairs(a.heroTable)do
local e=a.proxy:getHeroInfo(b[c])
local f=g.mainData.userdata.hero_position_map[b[c]]
local h={index=b[c],openlevel=f,heroInfo=e}
a.heroTable[c]=h
end
a._listItemAdapter:resetData(a.heroTable)
if a._tempIndex==a.selectedIndex then return end
a._tempIndex=a.selectedIndex
a._listItemAdapter:jumpToIndex(a.selectedIndex or 1)
end
function _utidChange(a)a:resetAllHeroInfo()end
function _levelChange(a)
a:addFireworkButton()
if a.heroShowLihui then
if not a._listItemAdapter then return end
local b=a.proxy.mainConfigReader["leng"]
for c=1,b do
local d=a._listItemAdapter:getCellByIndex(c)
d:checkOpen()
end
else
for e,f in ipairs(a.heroTable)do
f:checkOpen()
end
end
end
function _unameChange(a)
if a.heroShowLihui then
if not a._listItemAdapter then return end
local b=a.proxy.mainConfigReader["leng"]
for c=1,b do
local d=a._listItemAdapter:getCellByIndex(c)
d:setName()
end
else
for e,f in ipairs(a.heroTable)do
f:setName()
end
end
end
function refreshFormationHeroLv(a)
if a.heroShowLihui then
local b=a.proxy.mainConfigReader["leng"]
for c=1,b do
local d=a._listItemAdapter:getCellByIndex(c)
d:refreshLV()
end
else
for e,f in ipairs(a.heroTable)do
f:refreshLV()
end
end
end
_B(_M,"createLayer",1857,"createInstance",239)
function dispose(a)
a:removeNoter()
a:removeBindable()
a:removeHeros()
g.guideManager:unregister(a)
if a.townbg then a.townbg:dispose()a.townbg=nil end
if a.sprite then a.sprite:dispose()a.sprite=nil end
if a.fireworkButton then a.fireworkButton:dispose()a.fireworkButton=nil end
super.dispose(a)
end
function getGuideName(a)return"MainTown"end
function guideProcess(a,b)
a._guideDto=b
if a.heroShowLihui==false then
g.guideManager:jump(a._guideDto)
return
end
local c=function()
a._listItemAdapter:setTouchEnabled(true)
end
if a.proxy:getHeroInfo(b.subFlag)==nil then
g.guideManager:forceEndGuide()
a._listItemAdapter:setTouchEnabled(true)
end
a._listItemAdapter:jumpToIndex(b.subFlag)
a._listItemAdapter:setTouchEnabled(false)
local d=a._listItemAdapter:getCellByIndex(b.subFlag)
d:regGuideNextStepCb(c)
g.guideManager:nextStep(a._guideDto)
end
_B(_M,"guideClear",108)
function refreshScene(a)
local b=g.timeManager:getServerTime()
local c=a:_getNowSceneConfig(b)
if not a.sceneConfig or c.id~=a.sceneConfig.id then
else
return
end
a:removeOldScene()
local d=c
a.sceneConfig=d
g.bgMusicManager:refreshDefaultSound(d.back_music,d.back_sound)
a.beforeNodeList={}
a.afterNodeList={}
local e=Layout:create()
local f=Layout:create()
a.fireworkRoot=Layout:create()
e:setPosition(ccp(568,320))
f:setPosition(ccp(568,320))
a.afterRoot=f
a.beforeRoot=e
if a.fireworkButton then a.fireworkButton:setbgLayer(a.fireworkRoot)end
local h=ImageView:create()
h:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,"big/"..d.bg_image[1]))
h:setAnchorPoint(ccp(1,0.5))
f:addChild(h)
local i=ImageView:create()
i:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,"big/"..d.bg_image[2]))
i:setAnchorPoint(ccp(0,0.5))
f:addChild(i)
f:addChild(a.fireworkRoot)
for j=1,5 do
local k=d[string.format("beforeScene_%d",j)]
if k then
a:addSceneNode(k,e,a.beforeNodeList)
else
break
end
end
for l=1,5 do
local m=d[string.format("afterScene_%d",l)]
if m then
a:addSceneNode(m,f,a.afterNodeList)
else
break
end
end
a.bgLayer:addChild(f)
a.topLayer:addChild(e)
end
function addSceneNode(a,b,c,d)
local e
if b[3]then
e=ccp(b[3][1],b[3][2])
else
e=ccp(0,0)
end
if b[1]==1 then
local f=ImageView:create()
f:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,b[2]))
c:addChild(f)
f:setPosition(e)
table.insert(d,f)
elseif b[1]==2 then
g.assetManager:loadRes(string.format("common/%s",b[2]))
local h=UIEffectUtil:playArmature(b[2],b[2],e,0,c)
table.insert(d,h)
elseif b[1]==3 then
local i=g.spineSpriteManager:getEffectSprite(b[2],b[2])
c:addChild(i)
i:setPosition(e)
i:playAnimation("NORMAL",true)
table.insert(d,i)
end
end
function removeOldScene(a)
local b=a.sceneConfig or{}
for c=1,5 do
local d=b[string.format("beforeScene_%d",c)]
if d then
a:removeNodeRes(d,a.beforeNodeList[c])
else
break
end
end
for e=1,5 do
local f=b[string.format("afterScene_%d",e)]
if f then
a:removeNodeRes(f,a.afterNodeList[e])
else
break
end
end
if a.afterRoot then
a.afterRoot:removeFromParentAndCleanup(true)
a.afterRoot=nil
end
if a.beforeRoot then
a.beforeRoot:removeFromParentAndCleanup(true)
a.beforeRoot=nil
end
end
function removeNodeRes(a,b,c)
if b[1]==1 then
elseif b[1]==2 then
g.assetManager:removeRes(string.format("common/%s",b[2]))
elseif b[1]==3 then
if c then
c:dispose()
end
end
end
function _getNowSceneConfig(a,b)return g.databaseManager.mainTownSceneReader:getNowConfig(b)end end)
_R("game/modules/main/town/MainTownBg",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
Image=_RU"Image"
function ctor(a)
super.ctor(a)
a:loadRes()
a:init()
end
function init(a)a:initBg()a:initEffect()end
function loadRes(a)
g.assetManager:loadRes("common/BG_zhucheng01TX")
g.assetManager:loadRes("common/BG_zhucheng01TX_huoyan")
end
function removeRes(a)
g.assetManager:removeRes("common/BG_zhucheng01TX")
g.assetManager:removeRes("common/BG_zhucheng01TX_huoyan")
end
function initBg(a)
local b=g.baseJsonUI:new("UI_main_twon_bg")
a.bg=b
a:addChild(b)
UIEffectUtil:playArmature("BG_zhucheng01TX_huoyan","BG_zhucheng01TX_huoyan",ccp(0,0),0,b:getUIByName("Panel_2"))
end
function initEffect(a)
a.sprite=g.spineSpriteManager:getEffectSprite("xinbanzhujiemian_long","xinbanzhujiemian_long")
a.bg:getUIByName("Panel_2"):addChild(a.sprite)
local b=CCArmature:create("BG_zhucheng01TX")
a.bg:getUIByName("Panel_2"):addNode(b)
a.longEffectAnima=b:getAnimation()
a.sprite:playAnimation("longdonghua",false)
a.longEffectAnima:play("BG_zhucheng01TX",-1,-1,0)
a.timer=g.timerManager:addTimer(30+math.random(30),nil,a.onTimer,1,nil,a)
end
function onTimer(a)
a.sprite:clearCurAnimation()
a.sprite:playAnimation("longdonghua",false)
a.longEffectAnima:play("BG_zhucheng01TX",-1,-1,0)
a.timer=g.timerManager:addTimer(30+math.random(30),nil,a.onTimer,1,nil,a)
end
_B(_M,"createInstance",239)
function dispose(a)
a:removeRes()
if a.effect then a.effect:dispose()a.effect=nil end
if a.sprite then a.sprite:dispose()a.sprite=nil end
if a.beEffect then a.beEffect:dispose()a.beEffect=nil end
g.timerManager:removeTimer(a.timer)
a.timer=nil
a.bg=nil
super.dispose(a)
end end)
_R("game/modules/main/town/MainTownNpcItem",function(...) module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",2717)
function initLayout(a)
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(CCSize(300,350))
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
a._rootLayout:setAnchorPoint(ccp(0.5,0))
a._rootLayout:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
else
if c==TOUCH_EVENT_ENDED then
a:clickHandler()
elseif c==TOUCH_EVENT_CANCELED then
end
end
end)
a:addChild(a._rootLayout);
g.util:adapterNodePosition(a._rootLayout,false)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="zhujiemian_renwufazhenTX"
b.path="main/"
a.effect=g.actionDisplayManager:getActionSprite(b)
a.effect:setAnchorPoint(ccp(0.5,0.5))
a:addNode(a.effect,-5)
a.effect:play()
a.effect:setVisible(false)
a:initfazhen()
a:initUserNamePanel()
end
function initfazhen(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_fazhen2.png"
a.fazhen=ImageView:create()
a.fazhen:setAnchorPoint(CCPoint(.5,.5));
a.fazhen:loadTexture(b)
a.fazhen:setPosition(ccp(0,0))
a:addChild(a.fazhen,-5)
end
_B(_M,"initUserNamePanel",7858,"creatLabel",6177,"setLabelStroke",1194)
function showUserInfo(a,b)
local c=b["level"]
local d=b["record"]["career"]
a:refreshLV()
a:setName()
end
_B(_M,"refreshLV",2)
function setName(a)
if a.heroInfo then
local b=a.heroInfo:getName()
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())))
a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())))
a.lb_name:setText(b)
a.lb_name2:setText(b)
if a.heroInfo:getQuality()==12 then
g.util.addLabelStroke(a.lb_name,ccc3(0x83,0x1c,0x78),2)
g.util.addLabelStroke(a.lb_name2,ccc3(0x83,0x1c,0x78),2)
else
g.util.addLabelStrokeHex(a.lb_name,"000000")
g.util.addLabelStrokeHex(a.lb_name2,"000000")
end
a.img_bg:setSize(CCSizeMake(34,160))
end
end
function clickHandler(a)
if a.isMove then return end
if a:isOpen()then
g.guideManager:nextStep(a._guideDto)
if a._guideNextCb then
a._guideNextCb()
a._guideNextCb=nil
end
g.moduleManager.open(g.sceneNameConst.formationScene,a.index,true)
else
g.alertSuspend:showAlert(string.format(lang("translate_356"),a.openLevel))
end
end
function setData(a,b,c)
a.panel_name:setVisible(false)
a.panel_name2:setVisible(false)
a.hero_show_lihui=g.mainData.configData:getConfig("hero_show_lihui")
if a.hero_show_lihui then
a._rootLayout:setSize(CCSize(300,350))
else
a._rootLayout:setSize(CCSize(150,200))
end
a.index=b["index"]
a.openLevel=b["openlevel"]
a.heroInfo=b["heroInfo"]
a:removeHeroView()
if b["heroInfo"]then
a:addHeroView()
end
a:checkOpen()
end
function clearData(a)
g.guideManager:unregister(a)
a.index=nil
a.openLevel=nil
a.heroInfo=nil
a:removeHeroView()
a.effect:setVisible(false)
a.fazhen:setVisible(true)
a.panel_name:setVisible(false)
a.panel_name2:setVisible(false)
a.isMove=false
a.playSound=false
a:unLock()
a:removePlusIcon()
end
function addHeroView(a)
if(a.heroInfo)then
a:showUserInfo(a.heroInfo)
a:unLock()
a:removePlusIcon()
a.fazhen:setVisible(false)
if a.hero_show_lihui then
if(a.heroInfo:getLihuiId())then
a:addLihuiSprite()
a.effect:setVisible(a.heroInfo["record"]["halo"]==1)
else
a:addArmature()
end
a.panel_name2:setVisible(false)
a.panel_name:setVisible(true)
else
a:addArmature()
a.panel_name2:setVisible(true)
a.panel_name:setVisible(false)
end
a:regguide()
end
end
function addLihuiSprite(a)
if tonumber(a.heroInfo["record"]["lihui_background"])==1 then
a.armature=g.spineSpriteManager:getLihuiSprite(a.heroInfo:getLihuiId())
else
a.armature=g.spineSpriteManager:getLihuiSpineSprite(a.heroInfo:getLihuiId())
end
a:addChild(a.armature)
local b=a.heroInfo["record"]["lihui_offset"]
a.armature:setPosition(ccp(b[1],b[2]))
a.armature:setScale(0.7)
end
function addArmature(a)
a.tempHeroInfo=a.heroInfo
a.armature=a:newHero(a.heroInfo)
a:addNode(a.armature,-4)
end
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556,"newHero",7463,"removeHeroView",5156)
function lock(a)
if a.lockIcon then return end
local b=g.resPathConst.UiSource.."main/main_lock.png"
a.lockIcon=ImageView:create()
a.lockIcon:setAnchorPoint(CCPoint(.5,.5));
a.lockIcon:loadTexture(b)
a.lockIcon:setPosition(ccp(0,80))
a:addChild(a.lockIcon)
a.openlabel=Label:create()
a.openlabel:setAnchorPoint(CCPoint(.5,.5))
a.openlabel:setFontSize(22)
a.lockIcon:addChild(a.openlabel)
a.openlabel:setText(string.format(lang("translate_357"),a.openLevel))
a.openlabel:setPosition(ccp(0,-35))
g.util.addLabelStroke(a.openlabel,ccc3(0x2f,0xa3,0xda))
local c=.7
local d=CCMoveBy:create(c,ccp(0,15))
local e=CCMoveBy:create(c,ccp(0,-15))
local f=CCArray:create()
f:addObject(CCEaseInOut:create(d,2))
f:addObject(CCEaseInOut:create(e,2))
local h=CCSequence:create(f)
a.lockIcon:runAction(CCRepeatForever:create(h))
end
function unLock(a)
if a.lockIcon then
a.lockIcon:removeFromParentAndCleanup(true)
a.lockIcon=nil
end
end
_B(_M,"isOpen",1222)
function plus(a)
if a.plusIcon then return end
local b=g.resPathConst.UiSource.."main/main_plus2.png"
a.plusIcon=ImageView:create()
a.plusIcon:setAnchorPoint(CCPoint(.5,.5))
a.plusIcon:setPosition(ccp(0,80))
a.plusIcon:loadTexture(b)
a:addChild(a.plusIcon)
local c=.7
local d=CCMoveBy:create(c,ccp(0,15))
local e=CCMoveBy:create(c,ccp(0,-15))
local f=CCArray:create()
f:addObject(CCEaseInOut:create(d,2))
f:addObject(CCEaseInOut:create(e,2))
local h=CCSequence:create(f)
a.plusIcon:runAction(CCRepeatForever:create(h))
end
function removePlusIcon(a)
if a.plusIcon then
a.plusIcon:removeFromParentAndCleanup(true)
a.plusIcon=nil
end
end
function checkOpen(a)
if a.heroInfo then return end
if a:isOpen()then
a:plus()
a:unLock()
else
a:lock()
end
end
_B(_M,"setSelected",2,"cancelSelected",2)
function startMove_RotateList(a)a.isMove=true end
function moveEnd_RotateList(a)a.isMove=false end
_B(_M,"stopEffectSound",2225)
function dispose(a)
a:stopEffectSound()
if a.effect then
a.effect:dispose()
a.effect:removeFromParentAndCleanup(true)
a.effect=nil
end
g.guideManager:unregister(a)
a:unLock()
a:removePlusIcon()
a:removeHeroView()
if a._rootLayout then
a._rootLayout=nil
end
if a.fazhen then
a.fazhen:removeFromParentAndCleanup(true)
a.fazhen=nil
end
a:clearArmatureRes()
a.tempHeroInfo=nil
super.dispose(a)
end
_B(_M,"regGuideNextStepCb",557,"regguide",634)
function getGuideName(a)
if a.index~=nil then
return"MainTownNpcItem_"..a.index
else
return"MainTownNpcItem"
end
end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
g.guideUIManager:lockScreen(ccp(0,0),0,0)
local c=CCDelayTime:create(0.1)
local d=CCCallFunc:create(function()
a:stopAction(a._guideAction)
local c=a.armature
local d,e=c:getPosition()
local f=c:getContentSize()
f.width=200
f.height=100
local h=c:getParent():convertToWorldSpace(ccp(d,e+150))
if g.mainData.configData:getConfig("hero_show_lihui")==false then
h=c:getParent():convertToWorldSpace(ccp(d,e+80))
end
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/4,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/4,f.height/2)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(h,f.width/4,f.height/2)
end)
a._guideAction=a:runAction(CCSequence:createWithTwoActions(c,d))
end
end
_B(_M,"guideClear",108) end)
_R("game/modules/main/town/MainTownProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.heroPosition=g.databaseManager.currentConfigReader:mainHeroLocation()
a.mainConfigReader=g.databaseManager.mainConfigReader:getRowById(1)
end
_B(_M,"essentialData",37)
function getTownId(a)return g.mainData.userdata.town_id end
function getTownInfo(a,b)return g.databaseManager.townReader:getTownInfoById(b)end
_B(_M,"getHeroInfo",1368)
function getAllHeroInfo(a)return g.mainData.heroFormationData:getAllHeroInfo()end end)
_R("game/modules/main/userinfo/MainUserInfo",function(...) module(...,_SU"BaseUI",_PS)
MainUserInfoProxy=_RM"main.userinfo.MainUserInfoProxy"
proxy=nil
NOTE_USERHEAD="user_mainUserHead"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
function ctor(a)
super.ctor(a)
a.userImage=nil
a.proxy=MainUserInfoProxy:ins()
a:init()
end
function init(a)
a:initLayout()
a:addBindable()
a:addNoter()
a:refreshUserHead()
g.mainData.userdata:bindSetter("dress_id",a._fashionChange,a)
end
_B(_M,"addNoter",4436,"removeNoter",3168,"refreshUserHead",5910,"refreshUserHeadFrame",2965,"addHeadHandler",940)
function addHead(a,b)
a:removeUserHead()
a.userImage=b
if a.userImage and a.panel_head then
a.userImage:setPosition(ccp(-5,-5))
a.userImage:setAnchorPoint(CCPoint(0,0))
a.panel_head:addNode(a.userImage)
end
end
_B(_M,"removeUserHead",2259)
function backUI(a)
a:addNoter()
a:addBindable()
a:upData()
a:updateButtonChangeHero()
end
function hideUI(a)a:removeNoter()a:removeBindable()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_main_head")
a.panel:setPosition(ccp(0,515))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a.panel)
a.panel_head=a.panel:getUIByName("Panel_head")
a.useravatarbox=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)
a.useravatarbox:setPosition(ccp(45,45))
a.panel_head:addChild(a.useravatarbox,1)
a.panel_vip=a.panel:getUIByName("Panel_vip")
a.panel_battle=a.panel:getUIByName("Panel_battle")
a.label_level=a.panel:getUIByName("Label_level")
a.label_name=a.panel:getUIByName("Label_name")
a.button_change=a.panel:getUIByName("Button_change")
a:updateButtonChangeHero()
g.util.addLabelStroke(a.label_level,ccc3(0x52,0X42,0x42))
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
a._scorePro=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_exp"))
a.label_exp=a.panel:getUIByName("Label_exp_number")
g.util.addLabelStroke(a.label_exp,ccc3(0,0,0))
g.util.addLabelStroke(a.label_level,ccc3(0,0,0))
local b=0
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.vipNumber:setPosition(ccp(2,0))
a.panel_vip:addChild(a.vipNumber)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,b)
a.zhandouliNumber:setPosition(ccp(1,0))
a.panel_battle:addChild(a.zhandouliNumber)
a:upData()
end
function addBindable(a)
g.mainData.userdata:bindSetter("level",a._levelChange,a)
g.mainData.userdata:bindSetter("vip",a._vipChange,a)
g.mainData.userdata:bindSetter("uname",a._unameChange,a)
g.mainData.userdata:bindSetter("utid",a._utidChange,a)
g.mainData.userdata:bindSetter("exp",a._expChange,a)
g.mainData.userdata:bindSetter("fc",a._fcChange,a)
end
function removeBindable(a)
g.mainData.userdata:unbindSetter("level",a)
g.mainData.userdata:unbindSetter("vip",a)
g.mainData.userdata:unbindSetter("uname",a)
g.mainData.userdata:unbindSetter("utid",a)
g.mainData.userdata:unbindSetter("exp",a)
g.mainData.userdata:unbindSetter("fc",a)
end
function _fashionChange(a)a:refreshUserHead()end
function _utidChange(a)a:refreshUserHead()end
function createTabEvent(a)
local b={}
b["Panel_touch"]=function()
g.stat.sendStat(g.pointConst.POINT_MAIN_HEAD)
g.moduleManager.open(g.panelNameConst.userInfoPanel)end
b["Button_change"]=function()a:onButtonChangeHero()end
return b
end
function onButtonChangeHero(a)
g.mainData.configData:setConfig("hero_show_lihui",not g.mainData.configData:getConfig("hero_show_lihui"))
a:updateButtonChangeHero()
sendNotification(g.noteConst.NOTE_USER_HERO_CHANGE)
end
function updateButtonChangeHero(a)
if(g.mainData.configData:getConfig("hero_show_lihui"))then
a.button_change:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_change:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
end
function createTabSound(a)
local b={}
b["Panel_touch"]=g.soundConst.SOUND_TX_HEROINFO_BTN
b["Button_change"]=g.soundConst.SOUND_TX_HEROINFO_BTN
return b
end
function _unameChange(a,b)a.label_name:setText(b)end
function _prestigeChange(a)a.label_num:setText(g.mainData.userdata.prestige)end
function _levelChange(a)
a.label_level:setText(string.format(lang("boss_14"),g.mainData.userdata.level))
a:_expChange()
end
function _vipChange(a)a.vipNumber:setText(g.mainData.userdata.vip)end
function _expChange(a)
local b=g.mainData.herosData:getMajorHeroInfo()
local c,d,e=b:getExpInfo()
local f=d/e*100
a.label_exp:setText(math.floor(f).."%")
a._scorePro:setPercent(f)
end
function upData(a)
a.label_name:setText(g.mainData.userdata.uname)
a.vipNumber:setText(g.mainData.userdata.vip)
a.label_level:setText(string.format(lang("boss_14"),g.mainData.userdata.level))
a:_expChange()
a:_fcChange()
end
function _fcChange(a)a.zhandouliNumber:setText(g.mainData.userdata.fc)end
_B(_M,"createInstance",239)
function dispose(a)
g.mainData.userdata:unbindSetter("dress_id",a)
a:removeUserHead()
a:removeNoter()
a:removeBindable()
a._scorePro:dispose()
a.useravatarbox:dispose()
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/main/userinfo/MainUserInfoProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"essentialData",37)
function getEnergy(a)return g.mainData.userdata.energy end
function getEnergyLimit(a)return g.mainData.userdata:energyLimit()end end)
