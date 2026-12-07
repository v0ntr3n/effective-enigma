local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RC=_P.rc local _RU=_P.ru
_R("game/modules/activity/ActivityPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityProxy=_RM"activity.ActivityProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityListBtnCell=_RM"activity.btn.ActivityListBtnCell"
ActLimitProxy=_RM"activity.actLimit.ActLimitProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ActAllWelfareProxy=_RM"activity.actAllWelfare.ActAllWelfareProxy"
function ctor(a,b,c)
super.ctor(a,b)
g.assetManager:addSpriteFrameByName("UI_activity")
a.initId=c or g.activityConst.ACTIVITY_70
a.proxy=ActivityProxy:ins()
a.actLimitProxy=ActLimitProxy:ins()
a.proxy:checkDataAvialable(function(...)
if g.mainData.actGrowthData:checkAllBenefitRewardGetOver()then
a:dataReady()
else
a.actAllWelfareProxy=ActAllWelfareProxy:ins()
a.actAllWelfareProxy:checkDataAvialable(function(...)a:dataReady()end)
end
end)
end
function dataReady(a)
a.activityPanels={}
local b=function()
a:initLayout()
a:setBlackBg()
a:run()
a:addNoter()
a:initResources()
a:panelReady()
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"initResources",2898)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_commonMenu")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_show=a.panel:getUIByName("Panel_show")
local b=a.panel:getUIByName("Image_systemName")
local c,d=b:getPosition()
b:setPosition(ccp(c+10,d))
a.ListView_list=a.panel:getUIByName("ListView_show")
a:initList()
end
function run(a)
a.openBtns=a.proxy:getAllActivityConfigData()
a._listViewAdapter:resetData(a.openBtns)
local b,c=a:selectActivityItem(a.initId,a.openBtns)
a:selectedIndex(b)
a:setItem(c)
a:setTitleWorld(a.openBtns[b]["title_icon"][1])
end
_B(_M,"selectActivityItem",4731)
function addNoter(a)
regNotification(g.noteConst.ACTIVITY_REFRESH_ITEM,a.refreshItem,a)
regNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,a.showRedPoint,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ACTIVITY_REFRESH_ITEM,a)
removeNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,a)
end
_B(_M,"showRedPoint",5176,"backPanel",2080,"initList",4009,"selectedIndex",932,"createTabEvent",2753,"createTabSound",1938)
function setItem(a,b)
if a.proxy.pointTab[b]then
a.proxy.pointTab[b]()
end
if a.activityPanels[b]then
a.curActivity=a.activityPanels[b]
a.curActivity:setVisible(true)
if a.curActivity.resetItem then
a.curActivity:resetItem()
end
else
local c=a.proxy:getCurActivityByKey(b)
if not c then
g.alertSuspend:showAlert(lang("activity_11"))
return
end
a.curActivity=c:new(b,{parent=a})
a.panel_show:addChild(a.curActivity)
a.activityPanels[b]=a.curActivity
end
end
function refreshItem(a,b)
local c=b.data["id"]
if a.curActivity then
a.curActivity:setVisible(false)
end
a:setTitleWorld(b.data["title_icon"][1])
a:setItem(c)
if b.data["selectedIndex"]then
local d,e=a:selectActivityItem(b.data["id"],a.openBtns)
a:selectedIndex(d)
end
end
_B(_M,"setTitleWorld",36)
function getName(a)return g.panelNameConst.activityPanel end
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_activity")
a:removeNoter()
a._resourcesUI:dispose()
a.openBtns=nil
a.panel=nil
a.actAllWelfareProxy=nil
for b,c in pairs(a.activityPanels)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
end
a._listViewAdapter:dispose()
end end)
_R("game/modules/activity/ActivityProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActRecruitmentProxy=_RM"activity.actRecruitment.ActRecruitmentProxy"
ActFirstGiftProxy=_RM"actFirstGift.ActFirstGiftProxy"
ActMoreGoldProxy=_RM"activity.actMoreGold.ActMoreGoldProxy"
ActFundProxy=_RM"activity.actFund.ActFundProxy"
ActRechargeDoubleProxy=_RM"activity.actRechargeDouble.ActRechargeDoubleProxy"
ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"
ActRechargeFundProxy=_RM"activity.actRechargeFund.ActRechargeFundProxy"
ActTreasureBowlProxy=_RM"activity.actTreasureBowl.ActTreasureBowlProxy"
ActWeekGiftProxy=_RM"activity.actWeekGift.ActWeekGiftProxy"
_ins=nil
_B(_M,"ins",951)
function essentialData(a)
return{g.mainData.signInData,g.mainData.actChickenData,g.mainData.actGrowUpData,g.mainData.configData,
g.mainData.actLoginRewardData,g.mainData.actConsumeData,
g.mainData.actVipBenefitData,g.mainData.actShareData,g.mainData.activityData,
g.mainData.actGrowthData,g.mainData.actBindingData,g.mainData.actPowerImproveData,
g.mainData.actIntegralExchangeData,g.mainData.actHeroGiftData,g.mainData.activityLoginRewardReData,g.mainData.activityCoupletsData,
g.mainData.activitySignInJoyData,g.mainData.actLimitSingleRechargeData,g.mainData.actDailyData
,g.mainData.actShareInviteData
}
end
function ctor(a)
super.ctor(a)
a.second=g.timeUtil:getSecondByString(g.openServerTime)
a.actFirstGiftProxy=ActFirstGiftProxy:ins()
a.actRecruitmentProxy=ActRecruitmentProxy:ins()
a.actRechargeDoubleProxy=ActRechargeDoubleProxy:ins()
Logger.showInfo("g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY)--%s",g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY))
a.tenYears=24*60*60*365*10
a.allActivity={}
a.allActivity[g.activityConst.ACTIVITY_1]=require("game.modules.activity.actLoginReward.ActivityLoginRewardItem")
a.allActivity[g.activityConst.ACTIVITY_2]=require("game.modules.activity.actGrowUp.ActivityGrowUpItem")
a.allActivity[g.activityConst.ACTIVITY_3]=require("game.modules.activity.actRecruitment.ActRecruitmentItem")
a.allActivity[g.activityConst.ACTIVITY_4]=require("game.modules.activity.actConsume.ActivityConsumeItem")
a.allActivity[g.activityConst.ACTIVITY_5]=require("game.modules.activity.actRecharge.ActivityRechargeItem")
a.allActivity[g.activityConst.ACTIVITY_6]=require("game.modules.activity.actGrowth.ActivityGrowthItem")
a.allActivity[g.activityConst.ACTIVITY_7]=require("game.modules.activity.actShare.ActivityShareItem")
a.allActivity[g.activityConst.ACTIVITY_8]=require("game.modules.activity.actVip.ActivityVipWelfareItem")
a.allActivity[g.activityConst.ACTIVITY_9]=require("game.modules.activity.actChicken.ActivityChickenItem")
a.allActivity[g.activityConst.ACTIVITY_10]=require("game.modules.activity.actLoginReward1.ActivityLoginRewardItem_1")
a.allActivity[g.activityConst.ACTIVITY_11]=require("game.modules.activity.actSignIn.ActivitySignInItem")
a.allActivity[g.activityConst.ACTIVITY_12]=require("game.modules.activity.actFightForce.ActFightForceItem")
a.allActivity[g.activityConst.ACTIVITY_13]=require("game.modules.activity.actLimit.ActLimitCopyItem")
a.allActivity[g.activityConst.ACTIVITY_14]=require("game.modules.activity.actLimit.ActLimitCopyItem")
a.allActivity[g.activityConst.ACTIVITY_15]=require("game.modules.activity.actLimit.ActLimitCopyItem")
a.allActivity[g.activityConst.ACTIVITY_17]=require("game.modules.activity.actLimit.ActLimitTavernItem")
a.allActivity[g.activityConst.ACTIVITY_16]=require("game.modules.activity.actDiscount.ActivityDiscountItem")
a.allActivity[g.activityConst.ACTIVITY_18]=require("game.modules.activity.actCode.ActivityCodeItem")
a.allActivity[g.activityConst.ACTIVITY_19]=require("game.modules.activity.actSignInRecharge.ActivitySignInRechargeItem")
a.allActivity[g.activityConst.ACTIVITY_20]=require("game.modules.activity.actMonthCard.ActivityMonthCardItem")
a.allActivity[g.activityConst.ACTIVITY_21]=require("game.modules.activity.actAllWelfare.ActAllWelfarePanel")
a.allActivity[g.activityConst.ACTIVITY_22]=require("game.modules.actFirstGift.ActFirstGiftPanel")
a.allActivity[g.activityConst.ACTIVITY_23]=require("game.modules.activity.actRechargeGift.ActivityRechargeGiftItem")
a.allActivity[g.activityConst.ACTIVITY_24]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_25]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_26]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_27]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_28]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_34]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_36]=require("game.modules.activity.actMoreThan.ActMoreThanItem")
a.allActivity[g.activityConst.ACTIVITY_29]=require("game.modules.activity.actBinding.ActivityBindingItem")
a.allActivity[g.activityConst.ACTIVITY_30]=require("game.modules.activity.actRechargeGiftOpen.ActivityRechargeGiftItem")
a.allActivity[g.activityConst.ACTIVITY_31]=require("game.modules.activity.actContinueRecharge.ActivityContinueRecharge")
a.allActivity[g.activityConst.ACTIVITY_32]=require("game.modules.activity.actSignInJoy.ActivitySignInJoyItem")
a.allActivity[g.activityConst.ACTIVITY_33]=require("game.modules.activity.actSingleRecharge.ActSingleRechargeItem")
a.allActivity[g.activityConst.ACTIVITY_35]=require("game.modules.activity.actMine.ActMineItem")
a.allActivity[g.activityConst.ACTIVITY_38]=require("game.modules.activity.actBusinessman.ActivityBusinessmanItem")
a.allActivity[g.activityConst.ACTIVITY_37]=require("game.modules.activity.fanpaizi.FanpaiziPanel")
a.allActivity[g.activityConst.ACTIVITY_39]=require("game.modules.activity.actPassCity.ActPassCityItem")
a.allActivity[g.activityConst.ACTIVITY_40]=require("game.modules.activity.actMoreGold.ActMoreGoldPanel")
a.allActivity[g.activityConst.ACTIVITY_41]=require("game.modules.activity.bigWheel.BigWheelPanel")
a.allActivity[g.activityConst.ACTIVITY_42]=require("game.modules.activity.actExchange.ActExchangePanel")
a.allActivity[g.activityConst.ACTIVITY_43]=require("game.modules.activity.actFund.ActFundPanel")
a.allActivity[g.activityConst.ACTIVITY_44]=require("game.modules.activity.actSevenStar.ActSevenStarItem")
a.allActivity[g.activityConst.ACTIVITY_45]=require("game.modules.activity.actRechargeDouble.ActRechargeDoubleItem")
a.allActivity[g.activityConst.ACTIVITY_46]=require("game.modules.activity.actPowerImprove.PowerImprovePanel")
a.allActivity[g.activityConst.ACTIVITY_47]=require("game.modules.activity.actWeekFund.actWeekFundPanel")
a.allActivity[g.activityConst.ACTIVITY_48]=require("game.modules.activity.actGroupon.ActGrouponItem")
a.allActivity[g.activityConst.ACTIVITY_49]=require("game.modules.activity.actIntegralExchange.ActIntegralExchangeItem")
a.allActivity[g.activityConst.ACTIVITY_50]=require("game.modules.activity.actLimitRechargeDouble.ActLimitRechargeDoublePanel")
a.allActivity[g.activityConst.ACTIVITY_51]=require("game.modules.activity.actDayRebate.ActDayRebateItem")
a.allActivity[g.activityConst.ACTIVITY_52]=require("game.modules.activity.actArenaRank.ActivityArenaRankPanel")
a.allActivity[g.activityConst.ACTIVITY_53]=require("game.modules.activity.actHeroGift.ActHeroGiftComp")
a.allActivity[g.activityConst.ACTIVITY_54]=require("game.modules.activityReturnServer.actLoginRewardRe.ActivityLoginRewardReItem")
a.allActivity[g.activityConst.ACTIVITY_55]=require("game.modules.activity.actNewWeekFund.ActNewWeekFundPanel")
a.allActivity[g.activityConst.ACTIVITY_56]=require("game.modules.activity.activityJigsaw.ActivityJigsawItem")
a.allActivity[g.activityConst.ACTIVITY_57]=require("game.modules.activity.actRechargeFund.ActRechargeFundPanel")
a.allActivity[g.activityConst.ACTIVITY_58]=require("game.modules.activity.activityCouplets.ActivityCoupletsPanel")
a.allActivity[g.activityConst.ACTIVITY_59]=require("game.modules.activity.actLimitSingleRecharge.ActLimitSingleRechargeItem")
a.allActivity[g.activityConst.ACTIVITY_60]=require("game.modules.activity.actTreasureBowl.ActTreasureBowlPanel")
a.allActivity[g.activityConst.ACTIVITY_61]=require("game.modules.activity.actRechargeCustomize.ActRechargeCustomizeItem")
a.allActivity[g.activityConst.ACTIVITY_62]=require("game.modules.activity.actWeekGift.ActWeekGiftPanel")
a.allActivity[g.activityConst.ACTIVITY_63]=require("game.modules.activity.actSingleRechargeNew.ActSingleRechargeNewItem")
a.allActivity[g.activityConst.ACTIVITY_64]=require("game.modules.activity.actWeekly.ActWeeklyPanel")
a.allActivity[g.activityConst.ACTIVITY_65]=require("game.modules.activity.actWeekly.ActMonthlyPanel")
a.allActivity[g.activityConst.ACTIVITY_66]=require("game.modules.activity.actDaily.ActDailyPanel")
a.allActivity[g.activityConst.ACTIVITY_67]=require("game.modules.activity.actQuarter.ActQuarterPanel")
a.allActivity[g.activityConst.ACTIVITY_68]=require("game.modules.activity.actRareTreasure.ActRareTreasurePanel")
a.allActivity[g.activityConst.ACTIVITY_70]=require("game.modules.activity.actDailyGiftBag.ActDailyGiftBagPanel")
a.allActivity[g.activityConst.ACTIVITY_71]=require("game.modules.activity.actWeekly.ActBeautyPanel")
a.allActivity[g.activityConst.ACTIVITY_72]=require("game.modules.activity.actSingleRecharge2.ActSingleRechargeItem")
a.allActivity[g.activityConst.ACTIVITY_73]=require("game.modules.activity.actRecharge2.ActivityRechargeItem")
a.pointTab={}
a.pointTab[g.activityConst.ACTIVITY_1]=function()g.stat.sendStat(g.pointConst.POINT_LOGIN_1)end
a.pointTab[g.activityConst.ACTIVITY_2]=function()g.stat.sendStat(g.pointConst.POINT_GROW_UP)end
a.pointTab[g.activityConst.ACTIVITY_8]=function()g.stat.sendStat(g.pointConst.POINT_ACT_VIP)end
a.pointTab[g.activityConst.ACTIVITY_9]=function()g.stat.sendStat(g.pointConst.POINT_ACT_CHIKEN)end
a.pointTab[g.activityConst.ACTIVITY_10]=function()g.stat.sendStat(g.pointConst.POINT_LOGIN_2)end
a.pointTab[g.activityConst.ACTIVITY_11]=function()g.stat.sendStat(g.pointConst.POINT_ACT_SIGNIN)end
a.pointTab[g.activityConst.ACTIVITY_18]=function()g.stat.sendStat(g.pointConst.POINT_ACT_CODE)end
a.actEndTimes={}
a.actEndTimes[g.activityConst.ACTIVITY_1]=function()return g.festivalManager:getDb(g.festivalConst.LOGINREWARD).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_4]=function()return g.festivalManager:getDb(g.festivalConst.CONSUME).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_5]=function()return g.festivalManager:getDb(g.festivalConst.RECHARGE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_10]=function()return g.festivalManager:getDb(g.festivalConst.LOGINREWARD_1).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_16]=function()return g.festivalManager:getDb(g.festivalConst.DISCOUNT).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_13]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_14]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_15]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_17]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_24]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_COPY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_25]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_DISCOVER).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_26]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_ARENA).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_27]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_TOWER).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_28]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_SHOP).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_34]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_REBEL).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_36]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_RANDARMY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_31]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_CONTINUERECHARGE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_32]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIGN_IN_JOY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_33]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_35]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_MINE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_38]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_37]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_FANPAIZI).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_39]=function()
Logger.showInfo("g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY)--%s",g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY))
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_41]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BIGWHEEL).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_42]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_EXCHANGE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_43]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_44]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SEVENSTAR).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_45]=function()return a.actRechargeDoubleProxy:getActOverTime()end
a.actEndTimes[g.activityConst.ACTIVITY_46]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_POWER).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_48]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_GROUPON).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_49]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_50]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_51]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_52]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_ARENA_RANK).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_53]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_54]=function()return g.mainData.activityLoginRewardReData:getEndTime()end
a.actEndTimes[g.activityConst.ACTIVITY_55]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEW_WEEK_FUND).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_56]=function()
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_JIGSAW).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_57]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_FUND).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_58]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_COUPLETS).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_59]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_60]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_JUBAOPEN).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_61]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_64]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_WEEKLY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_65]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTHLY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_68]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RARE_TREASURE).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_71]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BEAUTY).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_72]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2).endTime end
a.actEndTimes[g.activityConst.ACTIVITY_73]=function()return g.festivalManager:getDb(g.festivalConst.RECHARGE_2).endTime end
a.actStartTimes={}
a.actStartTimes[g.activityConst.ACTIVITY_1]=function()return g.festivalManager:getDb(g.festivalConst.LOGINREWARD).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_4]=function()return g.festivalManager:getDb(g.festivalConst.CONSUME).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_5]=function()return g.festivalManager:getDb(g.festivalConst.RECHARGE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_10]=function()return g.festivalManager:getDb(g.festivalConst.LOGINREWARD_1).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_11]=function()return g.timeManager:getServerTime()+a.tenYears end
a.actStartTimes[g.activityConst.ACTIVITY_16]=function()return g.festivalManager:getDb(g.festivalConst.DISCOUNT).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_13]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_14]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_15]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_17]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_24]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_COPY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_25]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_DISCOVER).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_26]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_ARENA).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_27]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_TOWER).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_28]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_SHOP).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_34]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_REBEL).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_36]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TASK_RANDARMY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_31]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_CONTINUERECHARGE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_32]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIGN_IN_JOY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_33]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_35]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_MINE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_38]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_37]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_FANPAIZI).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_39]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_41]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BIGWHEEL).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_42]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_EXCHANGE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_43]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_44]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SEVENSTAR).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_46]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_POWER).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_48]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_GROUPON).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_49]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_50]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_51]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_52]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_ARENA_RANK).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_53]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_54]=function()return g.mainData.activityLoginRewardReData:getStartTime()end
a.actStartTimes[g.activityConst.ACTIVITY_55]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEW_WEEK_FUND).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_56]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_JIGSAW).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_57]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_FUND).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_58]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_COUPLETS).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_59]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_60]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_JUBAOPEN).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_61]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_64]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_WEEKLY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_65]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTHLY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_66]=function()return g.timeManager:getServerTime()+a.tenYears+1 end
a.actStartTimes[g.activityConst.ACTIVITY_68]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RARE_TREASURE).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_70]=function()return g.timeManager:getServerTime()+a.tenYears+2 end
a.actStartTimes[g.activityConst.ACTIVITY_71]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BEAUTY).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_72]=function()return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2).startTime end
a.actStartTimes[g.activityConst.ACTIVITY_73]=function()return g.festivalManager:getDb(g.festivalConst.RECHARGE_2).startTime end
a:initLimitBtnCheckFuns()
end
function initLimitBtnCheckFuns(a)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_1]=function()
return g.festivalManager:isOpen(g.festivalConst.LOGINREWARD)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_2]=function()
return not g.mainData.actGrowUpData:checkAllRewardGetOver()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_3]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return not a.actRecruitmentProxy:checkActTimeOver()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_4]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.CONSUME)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_5]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.RECHARGE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_6]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return not g.mainData.actGrowthData:checkAllRewardGetOver()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_7]=function()
return g.mainData.actShareData:checkIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_8]=function()
return not g.SDKUtil.getAppleReviewState()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_10]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.LOGINREWARD_1)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_12]=function()
return a:checkFightForceBtnIsShow()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_13]=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LIMIT)then return false end
if g.mainData.activityData:getLimitData(g.festivalConst.ACTIVITY_LIMIT).id~=1 then return false end
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_14]=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LIMIT)then return false end
if g.mainData.activityData:getLimitData(g.festivalConst.ACTIVITY_LIMIT).id~=2 then return false end
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_15]=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LIMIT)then return false end
if g.mainData.activityData:getLimitData(g.festivalConst.ACTIVITY_LIMIT).id~=3 then return false end
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_16]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.DISCOUNT)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_18]=function()
return false
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_19]=function()
return not g.SDKUtil.getAppleReviewState()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_21]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return not g.mainData.actGrowthData:checkAllBenefitRewardGetOver()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_22]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return a:checkFirstChargeBtnIsShow()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_23]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_GIFT)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_24]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_COPY))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_25]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_DISCOVER))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_26]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_ARENA))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_27]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_TOWER))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_28]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_SHOP))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_34]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_REBEL))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_36]=function()
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TASK_RANDARMY))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_29]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actBindingData:isShow()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_20]=function()
return not g.SDKUtil.getAppleReviewState()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_30]=function()
if g.SDKUtil.getAppleReviewState()then return false end
local b=g.timeUtil:getSecondByString(g.openServerTime)
a.open0AmTimeStamp=g.timeUtil:getToday0AmTimeStamp(b)
local c=g.databaseManager.actRechargeGiftOpen:getAllIds()
local d=a.open0AmTimeStamp+86400*#c-g.timeManager:getServerTime()
return d>0
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_31]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CONTINUERECHARGE))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_32]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIGN_IN_JOY))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_33]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_35]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MINE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_38]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return(g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BUSINESSMAN))
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_37]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FANPAIZI)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_39]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_78,false)==false then
return false
end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_PASS_CITY)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_40]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if not ActMoreGoldProxy:ins():actLoginGiveGoldIsOpenByTime()then
return false
end
return not ActMoreGoldProxy:ins():checkAllRewardGetOver()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_41]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BIGWHEEL)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_42]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_EXCHANGE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_43]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MONTH_FUND)then
if g.mainData.activityData:checkFundIsTimeOver()then
if not g.mainData.activityData:checkFundIsRecharge()then
return false
end
end
return true
end
return false
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_44]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SEVENSTAR)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_45]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return a.actRechargeDoubleProxy:checkActIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_46]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_47]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if not g.mainData.actWeekFundData:getIsExpired()then return false end
if g.mainData.actWeekFundData:getIsReceiveOver()then return false end
return true
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_48]=function()
if g.SDKUtil.getAppleReviewState()then return false end
local a=g.mainData.activityData:getActGroupon()
if a["userInfo"]==nil then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_GROUPON)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_49]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_50]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_51]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REBATE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_52]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_10)then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ARENA_RANK)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_53]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HERO_GIFT)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_54]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.activityLoginRewardReData:isOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_55]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActNewWeekFundProxy:ins():checkIsShow()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_56]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_JIGSAW)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_57]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActRechargeFundProxy:ins():actIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_58]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_COUPLETS)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_59]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_60]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActTreasureBowlProxy:ins():actTreasureBowlIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_61]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_62]=function()
if g.SDKUtil.getAppleReviewState()then return false end
if g.mainData.actWeekGiftData.info.close then
return false
end
return ActWeekGiftProxy:ins():actWeekGiftIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_63]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actSingleRechargeNewData:actSingleRechargeNewIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_64]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actWeeklyData:isOpen(true)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_65]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actMonthlyData:isOpen(true)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_66]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actDailyData:isOpen(true)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_67]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actQuarterData:actQuarterIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_68]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actRareTreasureData:actRareTreasureIsOpen()
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_70]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actDailyGiftBagData:isOpen(true)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_71]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.mainData.actBeautyData:isOpen(true)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_72]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_73]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return g.festivalManager:isOpen(g.festivalConst.RECHARGE_2)
end
end
_B(_M,"getCurActivityByKey",754,"isNotShowNewByActId",4656,"setShowNewByActId",5671)
function getAllActivityConfigData(a)
a.actTab={}
local b=g.databaseManager.activityReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.activityReader:getInfoById(d)
if g.mainData.openSwitchData:isAlreadyOpen(e["function_node_id"])then
if a:festivalActIsOpenByAid(e["id"])then
local _okRp,_rpVal=pcall(g.actRedPointManager.getActBtnStateBykey,g.actRedPointManager,e["id"])
e["isRedShow"]=_okRp and _rpVal or false
e["isNew"]=a:getConfig(e["id"])
e["isOpenTime"]=a:getActOpenTimeByAid(e["id"])
table.insert(a.actTab,e)
end
end
end
a:sortByPriority(a.actTab)
Logger.showInfo("====活动开启数据 = %s",a.actTab)
return a.actTab
end
_B(_M,"festivalActIsOpenByAid",2777)
function checkFirstChargeBtnIsShow(a)
local b=a.actFirstGiftProxy:getDbLen()
local c=a.actFirstGiftProxy:getResetBeginTime()
for d=1,b do
local e=a.actFirstGiftProxy:checkIsReceieved(d,c)
if e~=1 then
return true
end
end
return false
end
_B(_M,"checkFightForceBtnIsShow",7438)
function getConfig(a,b)
return g.mainData.configData:getConfig(string.format("activity_new_%s",b))
end
function setConfig(a,b)
g.mainData.configData:setConfig(string.format("activity_new_%s",b),false)
end
function getActOpenTimeByAid(a,b)
if a.actStartTimes[b]then
return a.actStartTimes[b]()
end
return 0
end
function sortByPriority(a,b)
table.sort(b,function(a,b)
if a.isOpenTime~=b.isOpenTime then
return a.isOpenTime>b.isOpenTime
end
if a.arrange_priority~=b.arrange_priority then
return a.arrange_priority<b.arrange_priority
end
end)
end end)
_R("game/modules/activity/EnFestivalProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"openSignInFestivalPanel",5509,"openActHappyLotteryPanel",5509)
function openArmRecuitFestivalPanel(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(g.panelNameConst.actArmRecuitPanel)
end
g.festivalManager:updateRemoteCsv(b)
end
function openKingRoadSelectPanel(a)
local b=function()
if g.mainData.actPowerWheelData:getSeverIsOpen()then
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(g.sceneNameConst.kingRoadScene,nil,true)
else
g.alertSuspend:showAlert(lang("ui_1718"))
end
end
g.festivalManager:updateRemoteCsv(b)
end
function openActPowerWheel(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER_WHEEL)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(g.panelNameConst.actPowerWheelPanel)
end
g.festivalManager:updateRemoteCsv(b)
end
function openHappyLotteryPanel(a)
if g.mainData.actPowerWheelData:getSeverIsOpen()then
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(g.panelNameConst.ActHappyLotteryPanel)
end
g.festivalManager:updateRemoteCsv(b)
end
end
function openMillionQuizPanel(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MILLIONQUIZ)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local a=g.mainData.millionQuizData
local b=function(...)
a:processTimeState()
g.moduleManager.open(g.panelNameConst.millionQuizPanel)
local b=g.mainData.millionQuizData
if b.state=="answer"and b.progress==1 then
g.moduleManager.open(g.panelNameConst.millionQuizAnswerPanel)
end
end
a:sendEnter(b)
end
g.festivalManager:updateRemoteCsv(b)
end end)
_R("game/modules/activity/act4YearMain/Act4YearMainBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListItem=_RM"task.TaskBoxRewardListItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
_info=nil
function ctor(a,b,c)
super.ctor(a)
a.rewards=c.rewards
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_4year_main_box_reward")
a:addWidget(a._panel)
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_show"),ListItem,95,27)
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#a.rewards>4 then
a._listViewWithBaseCellAdapter:resetData(a.rewards)
else
a:_setItemContainerData(a.rewards)
a._listViewWithBaseCellAdapter:resetData({})
end
end
function getName(a)return g.panelNameConst.act4YearMainBoxRewardPanel end
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7518) end)
_R("game/modules/activity/act4YearMain/Act4YearMainPanel",function(...) TaskNote=_RC"TaskNote"
ActPhotoProxy=_RM"activity.actPhoto.ActPhotoProxy"
module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",4224,"loadRes",2,"removeRes",2)
function dataReady(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
a:refreshRedpointAct()
a:panelReady()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_4year_mission_waiter")
a:addWidget(a.layout)
a.progressbar=a.layout:getUIByName("ProgressBar_day")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
for b,c in ipairs(g.mainData.actPhotoData:getDbData()[1].spine)do
a["Panel_waiter"..b]=a.layout:getUIByName("Panel_waiter"..b)
local function d(c,d)
if d==TOUCH_EVENT_ENDED and c==a["Panel_waiter"..b]then
local e=g.act4YearConst.ACT_4YEAR_TYPE_TAB[b]
AudioEngine.playEffectByID(58)
a["openAct"..e]()
end
end
a["Panel_waiter"..b]:setTouchEnabled(true)
a["Panel_waiter"..b]:addTouchEventListener(d)
a:initLihui(c)
end
for e=1,g.mainData.actPhotoData:getDbData()[1].day_num do
a["btn_box"..e]=a.layout:getUIByName("Button_day"..e)
a["box_rp"..e]=a.layout:getUIByName("Image_red_day"..e)
a["box_rp"..e]:setVisible(false)
end
a:initRedPointAct()
end
function initLihui(a,b)
local c=b[2]
local d=b[3]
local e=g.mainData.actPhotoData:getDbData()[1].spine_scale[d][1]
local f=g.mainData.actPhotoData:getDbData()[1].spine_scale[d][2]
local h=g.mainData.actPhotoData:getDbData()[1].spine_scale[d][3]
a["spine"..d]=g.spineSpriteManager:getLihuiSprite(c)
a["Panel_waiter"..d]:addChild(a["spine"..d])
a["spine"..d]:setBgVisible(false)
a["spine"..d]:setPosition(ccp(e,f))
a["spine"..d]:setScale(h)
a["spine"..d]:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
function openActPhoto(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if(#g.mainData.actPhotoData:getInfo().va_photo)>=g.mainData.actPhotoData:getDbData()[1].photolimits then
g.moduleManager.open(g.panelNameConst.actPhotoWallPanel)
return
end
g.moduleManager.open(g.panelNameConst.actPhotoPanel)
end
function openActMission(a)
if not g.mainData.act4YearMissionData:checkIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
g.moduleManager.open(g.panelNameConst.act4YearMissionPanel)
end
function openActBonfire(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
g.moduleManager.open(g.panelNameConst.activityBonfirePanel)
end
function refreshUI(a)
a:refreshRedpointAct()
a:setBox()
a:refreshRedpointBox()
a:setProgressbar()
end
function setBox(a)
local b=g.mainData.actPhotoData:getDbData()[1].box_image
for c=1,g.mainData.actPhotoData:getDbData()[1].day_num do
a["btn_box"..c]:setTouchEnabled(true)
a["btn_box"..c]:loadTextureNormal(g.resPathConst.PublicSource.."box/"..b[c].."_close.png")
a["box_rp"..c]:setVisible(false)
if g.mainData.actPhotoData:checkLoginBoxCanReceiveByDay(c)and(not g.mainData.actPhotoData:checkLoginBoxHasReceivedByDay(c))then
a["btn_box"..c]:setTouchEnabled(true)
a["box_rp"..c]:setVisible(true)
a["btn_box"..c]:loadTextureNormal(g.resPathConst.PublicSource.."box/"..b[c].."_full.png")
elseif g.mainData.actPhotoData:checkLoginBoxCanReceiveByDay(c)and g.mainData.actPhotoData:checkLoginBoxHasReceivedByDay(c)then
a["btn_box"..c]:setTouchEnabled(false)
a["box_rp"..c]:setVisible(false)
a["btn_box"..c]:loadTextureNormal(g.resPathConst.PublicSource.."box/"..b[c].."_open.png")
end
end
end
function setProgressbar(a)
local b=g.mainData.actPhotoData:dayPass()
local c=g.mainData.actPhotoData:getDbData()[1].day_num
a.progressbar:setPercent(b/c*100)
end
function refreshRedpointAct(a)
a["rp"..g.act4YearConst.ACT_4YEAR_PHOTO]:setVisible(g.act4YearMainManager:refreshAct4YearRpPhoto())
a["rp"..g.act4YearConst.ACT_4YEAR_MISSION]:setVisible(g.act4YearMainManager:refreshAct4YearRpMission())
a["rp"..g.act4YearConst.ACT_4YEAR_BONFIRE]:setVisible(g.act4YearMainManager:refreshAct4YearRpBonfire())
end
function refreshRedpointBox(a)
local b=g.mainData.actPhotoData:getInfo().va_login
for c=1,g.mainData.actPhotoData:getDbData()[1].day_num do
a["box_rp"..c]:setVisible((not g.mainData.actPhotoData:checkLoginBoxHasReceivedByDay(c))and g.mainData.actPhotoData:checkLoginBoxCanReceiveByDay(c))
end
end
function initRedPointAct(a)
for b,c in ipairs(g.mainData.actPhotoData:getDbData()[1].spine)do
a["rp"..b]=a.layout:getUIByName("Image_rp_"..b)
end
end
function addNoter(a)
if not hasNotification(g.act4YearConst.REFRESH_MAIN_PANEL_RP,a)then
regNotification(g.act4YearConst.REFRESH_MAIN_PANEL_RP,a.refreshRedpointAct,a)
end
if not hasNotification(TaskNote.TASK_UPDATE_NOTE,a)then
regNotification(TaskNote.TASK_UPDATE_NOTE,a.refreshRedpointAct,a)
end
g.mainData.actPhotoData:bindSetter("info_changed",a.refreshUI,a)
g.mainData.actPhotoData:bindSetter("info",a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.act4YearConst.REFRESH_MAIN_PANEL_RP,a)
removeNotification(TaskNote.TASK_UPDATE_NOTE,a)
g.mainData.actPhotoData:unbindSetter("info_changed",a)
g.mainData.actPhotoData:unbindSetter("info",a)
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
for c=1,g.mainData.actPhotoData:getDbData()[1].day_num do
b["Button_day"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
for c=1,g.mainData.actPhotoData:getDbData()[1].day_num do
b["Button_day"..c]=function()a:getReward(c)end
end
return b
end
function getReward(a,b)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if not g.mainData.actPhotoData:checkLoginBoxCanReceiveByDay(b)then
g.moduleManager.open(g.panelNameConst.act4YearMainBoxRewardPanel,{rewards=g.mainData.actPhotoData:getDbData()[1]["reward_day"..b]})
return
end
if g.mainData.actPhotoData:checkLoginBoxHasReceivedByDay(b)then
g.alertSuspend:showAlert(lang("translate_2648"))
return
end
a.proxy:getLoginRewardByDay(b)
end
function getName(a)return g.panelNameConst.act4YearMainPanel end
function _clearSpine(a)
for b,c in ipairs(g.mainData.actPhotoData:getDbData()[1].spine)do
if a["spine"..b]then
a["spine"..b]:dispose()
if a["spine"..b]:getParent()then
a["spine"..b]:removeFromParentAndCleanup(true)
end
a["spine"..b]=nil
end
end
end
function dispose(a)
a:removeNoter()
a:removeRes()
a:_clearSpine()
super.dispose(a)
end end)
_R("game/modules/activity/act4YearMission/Act4YearMissionPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
Act4YearMissionProxy=_RM"activity.act4YearMission.Act4YearMissionProxy"
Act4YearMissionItem=_RM"activity.act4YearMission.components.Act4YearMissionItem"
_B(_M,"ctor",4756)
function dataReady(a)
g.mainData.act4YearMissionData.redLoginTaskTag=false
g.act4YearMainManager:checkAct4YearRp()
a:showPanel()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_mission_main")
a:addWidget(a.panel)
a.label_deadline=a.panel:getUIByName("Label_deadline2")
a.label_task_limit=a.panel:getUIByName("Label_task_limit")
a.label_refresh_cost=a.panel:getUIByName("Label_refresh_cost")
a.label_starNum=a.panel:getUIByName("Label_starNum")
a.progressBar=a.panel:getUIByName("ProgressBar_progress")
a.label_mission_name=a.panel:getUIByName("Label_mission_name")
a.label_8=a.panel:getUIByName("Label_8")
a.label_9=a.panel:getUIByName("Label_9")
a.label_reward_num=a.panel:getUIByName("Label_reward_num")
a.label_mission_point=a.panel:getUIByName("Label_mission_point")
a.label_deadline1=a.panel:getUIByName("Label_deadline1")
a.image_title=a.panel:getUIByName("Image_title")
a.label_recharge=a.panel:getUIByName("Label_recharge")
a.image_recharge_red=a.panel:getUIByName("Image_recharge_red")
a.image_shop_red=a.panel:getUIByName("Image_shop_red")
a.label_mission_need_recharge_num=a.panel:getUIByName("Label_mission_need_recharge_num")
a.label_mission_recharge_num=a.panel:getUIByName("Label_mission_recharge_num")
a.panel_reward=a.panel:getUIByName("Panel_reward")
a.label_mission_recharge_num_title=a.panel:getUIByName("Label_mission_recharge_num_title")
a.button_recharge=a.panel:getUIByName("Button_recharge")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStrokeHex(a.label_deadline,"000000")
g.util.addLabelStrokeHex(a.label_task_limit,"4c0202")
g.util.addLabelStrokeHex(a.label_refresh_cost,"4c0202")
g.util.addLabelStrokeHex(a.label_starNum,"992424")
g.util.addLabelStrokeHex(a.label_mission_name,"890300")
g.util.addLabelStrokeHex(a.label_mission_need_recharge_num,"890300")
g.util.addLabelStrokeHex(a.label_mission_recharge_num,"000000")
g.util.addLabelStrokeHex(a.label_reward_num,"4c0202")
g.util.addLabelStrokeHex(a.label_mission_point,"4c0202")
g.util.addLabelStrokeHex(a.label_8,"4c0202")
g.util.addLabelStrokeHex(a.label_9,"4c0202")
g.util.addLabelStrokeHex(a.label_mission_recharge_num_title,"4c0202")
g.util.addLabelStrokeHex(a.label_deadline1,"000000")
g.util.addLabelStrokeHex(a.label_recharge,"992424")
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_deadline,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
a.taskTb={}
for b=1,4 do
a.taskTb[b]=Act4YearMissionItem:new(a)
a.panel:getUIByName("Panel_task"..b):addChild(a.taskTb[b])
end
a.boxTb={}
for c=1,a.proxy:getBoxNum()do
local d=a.panel:getUIByName("Label_box"..c)
a.boxTb[c]={
boxButton=a.panel:getUIByName("Button_box"..c),
boxLabel=d
}
g.util.addLabelStrokeHex(d,"000000")
end
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH,a.refreshPanel,a)
regNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL,a.showPanel,a)
regNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REWARD_REFRESH,a.rewardRefresh,a)
regNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_PROGRESSCHANGE,a.refreshProgress,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH,a)
removeNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL,a)
removeNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REWARD_REFRESH,a)
removeNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_PROGRESSCHANGE,a)
end
function backPanel(a)super.backPanel(a)a:showPanel()end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)a:onBackTouch()end
b["Button_refresh"]=function(...)a:onRefreshTouch()end
b["Button_recharge"]=function(...)a:onRechargeTouch()end
b["Button_shop"]=function(...)a:onShopTouch()end
b["Button_help"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,73)end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_shop"]=37
b["Button_refresh"]=2
b["Button_recharge"]=41
b["Button_help"]=2
return b
end
function showPanel(a,b)
local c=a.proxy:getShowInfo()
local d=g.mainData.act4YearMissionData:getDbConfig()
a.refreshCost=a.proxy:getRefreshCost()
a.label_refresh_cost:setText(a.refreshCost)
for e=1,4 do
c.tasks[e].isRefresh=b
a.taskTb[e]:setData(c.tasks[e],e)
end
local f=a.proxy:getIsHaveRechargeReward()
local h=1
a.button_recharge:setTouchEnabled(true)
g.util:shader(a.button_recharge,0)
if f then
a.label_recharge:setText(lang("friend_5"))
a.image_recharge_red:setVisible(true)
h=f
else
a.label_recharge:setText(lang("ui_1880"))
a.image_recharge_red:setVisible(false)
local i=d["recharge_level"]
for j,k in ipairs(i)do
if c.rechargeGold<k then
h=j
break
end
end
if c.rechargeGold>=i[#i]then
h=#i
a.label_recharge:setText(lang("ui_4414"))
a.button_recharge:setTouchEnabled(false)
g.util:shader(a.button_recharge,1,true)
end
end
local l=d["task_reward"..h]
a.label_mission_need_recharge_num:setText(lang("translate_2645")..d["recharge_level"][h])
a.label_mission_recharge_num:setText(c.rechargeGold.."/"..d["recharge_level"][h])
a.label_reward_num:setText(l[1][3])
a.label_mission_point:setText(d["recharge_point"][h])
a.image_title:loadTexture(g.resPathConst.PublicWordSource..d["recharge_name"][h]..".png")
a.panel_reward:removeAllChildrenWithCleanup(true)
local m=g.priceIconFactory:createIconByTable(l[1],g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_NONE)
a.panel_reward:addChild(m)
a.image_shop_red:setVisible(g.mainData.act4YearMissionData.redLoginShopTag and g.mainData.act4YearMissionData:getHaveExchange())
a:refreshScore()
end
function refreshScore(a)
local b=a.proxy:getShowInfo()
local c=g.mainData.act4YearMissionData:getDbConfig()
a.label_task_limit:setText(lang("translate_2646")..b.completeTaskNum.."/"..c["mission_num"])
a.label_starNum:setText(b.nowScore)
local d=a.proxy:getBoxNum()
a._maxScore=c["box"][d]
local e=b.nowScore
local f=a:getIndexByScore(e)
local h
if f>#c["box"]and a._maxScore then
h=a._maxScore
else
h=c["box"][f]
end
local i=#c["box"]
local j=0
if f~=1 then
j=c["box"][f-1]
end
local k=h-j
local l=e-j
local m=(l/k+f-1)/i*100
if m>100 then m=100 end
a.progressBar:setPercent(m)
for n=1,d do
a.boxTb[n].boxButton:addTouchEventListener(function(...)
local a={
index=n,
score=c["box"][n],
nowScore=b.nowScore,
}
AudioEngine.playEffectByID(2)
g.moduleManager.open(g.panelNameConst.act4YearMissionBoxRewardPanel,{info=a})
end)
if b.recieveBoxList[tostring(n)]then
a.boxTb[n].boxButton:loadTextureNormal(g.resPathConst.PublicSourceBox..c["box_image"][n].."_open.png")
a.boxTb[n].boxButton:addTouchEventListener(function(...)
g.alertSuspend:showAlert(lang("activity_binding_reward"))
end)
elseif c["box"][n]<=b.nowScore then
a.boxTb[n].boxButton:loadTextureNormal(g.resPathConst.PublicSourceBox..c["box_image"][n].."_full.png")
else
a.boxTb[n].boxButton:loadTextureNormal(g.resPathConst.PublicSourceBox..c["box_image"][n].."_close.png")
end
a.boxTb[n].boxLabel:setText(c["box"][n])
end
end
function getIndexByScore(a,b)
local c=g.mainData.act4YearMissionData:getDbConfig()
b=tonumber(b)
for d,e in ipairs(c["box"])do
if b<e then
return d,e
end
end
return#c["box"]+1,0
end
function refreshPanel(a)a:showPanel(true)end
function refreshProgress(a)
local b=a.proxy:getShowInfo()
for c=1,4 do
a.taskTb[c]:refreshProgress(b.tasks[c])
end
end
function rewardRefresh(a,b)
local c=a.proxy:getShowInfo()
local d=b["data"][1]
c.tasks[d].isRefresh=isRefresh
a.taskTb[d]:setData(c.tasks[d],d)
a:refreshScore()
end
function onRefreshTouch(a)
if g.mainData.userdata:getGoldRecharge()<a.refreshCost then
g.alertSuspend:showAlert(lang("world_team_23"))
else
if a.proxy.act4YearMissionCostChoose then
a:checkIsCanRefresh()
else
local b={
title=lang("friend_20"),
des=string.format(lang("translate_1710"),a.refreshCost),
choose=a.proxy.act4YearMissionCostChoose,
confirmFunc=function(b)
a.proxy.act4YearMissionCostChoose=b
a:checkIsCanRefresh()
end,
}
g.alertManager:showChooseAlert(b)
end
end
end
function onBackTouch(a)
for b=1,4 do
a.taskTb[b]:runActionClose(function(...)
a:close()
end)
end
end
function checkIsCanRefresh(a)
if a.proxy.act4YearMissionRefreshChoose then
a.proxy:refreshTask()
else
if a.proxy:getIsCanReceiveTask()or a.proxy:getIsHaveQualityTask()then
local b={
title=lang("friend_20"),
des=lang("translate_2647"),
choose=a.proxy.act4YearMissionRefreshChoose,
confirmFunc=function(b)
a.proxy.act4YearMissionRefreshChoose=b
a.proxy:refreshTask()
end,
}
g.alertManager:showChooseAlert(b)
else
a.proxy:refreshTask()
end
end
end
function onRechargeTouch(a)
if a.proxy:getIsHaveRechargeReward()then
a.proxy:recieveRecharge()
else
g.moduleManager.open(g.panelNameConst.vipPanel)
end
end
function onShopTouch(a)
a.image_shop_red:setVisible(false)
g.moduleManager.open(g.panelNameConst.act4YearMissionShopPanel)
end
function getLessTime(a)return a.proxy:getEndTime()-g.timeManager:getServerTime()end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",1070)
function getName(a)return g.panelNameConst.act4YearMissionPanel end
function dispose(a)
a:removeNoter()
a.proxy=nil
if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
super.dispose(a)
end end)
_R("game/modules/activity/act4YearMission/Act4YearMissionProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.act4YearMissionCostChoose=false
a.act4YearMissionRefreshChoose=false
end
function refreshTask(a,b)
local c=function(c,d)a:onRefreshTask(c,d,b)end
g.network:sendMsg(g.netConst.CS_ACT4YEARMISSION_REFRESHTASK,c)
end
function onRefreshTask(a,b,c,d)
g.mainData.userdata:delGoldRecharge(a:getRefreshCost())
g.mainData.act4YearMissionData:refreshTask(b)
sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH)
if d then d()end
end
function recieveTaskReward(a,b,c,d)
local e=function(b,e)a:onRecieveTaskReward(b,e,c,d)end
g.network:sendMsg(g.netConst.CS_ACT4YEARMISSION_RECIEVETASKTEWARD,e,{b})
end
function onRecieveTaskReward(a,b,c,d,e)
local f=g.databaseManager.act4YearMissionTaskReader:getRowById(c[1])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f["task_reward"])
g.rewardManager:addRewardsByFixTb(f["task_reward"])
g.mainData.act4YearMissionData:recieveTaskReward()
g.mainData.act4YearMissionData:addScore(f["integral"])
g.mainData.act4YearMissionData:refreshTask(b)
sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REWARD_REFRESH,{d})
if e then e()end
end
function exchangeItem(a,b,c,d)
local e=function(b,e)a:onExchangeItem(b,e,c,d)end
g.network:sendMsg(g.netConst.CS_ACT4YEARMISSION_EXCHANGE,e,{b,c})
end
function onExchangeItem(a,b,c,d,e)
local f=c[1]
local h=g.mainData.act4YearMissionData:getDbConfig()
local i=h["exchange_reward"..f][1]
local j={}
for k=1,d do
table.insert(j,i)
end
local l=g.util:mergeRewards(j)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,l)
g.rewardManager:addRewardsByFixTb(l)
g.mainData.act4YearMissionData:exchangeReward(f,d)
sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_SHOP_REFRESH)
if e then e()end
end
function openBox(a,b,c)
local d=function(b,d)a:onOpenChest(b,d,c)end
g.network:sendMsg(g.netConst.CS_ACT4YEARMISSION_OPENCHEST,d,{b})
end
function onOpenChest(a,b,c,d)
local e=c[1]
local f=g.mainData.act4YearMissionData:getDbConfig()
local h=f["box"..e]
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
g.rewardManager:addRewardsByFixTb(h)
g.mainData.act4YearMissionData:recieveBoxReward(e)
sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL)
if d then d()end
end
function recieveRecharge(a,b)
local c=g.mainData.act4YearMissionData:getDbConfig()
local d=a:getIsHaveRechargeReward()
local e=c["recharge_level"][d]
local f=function(c,e)a:onRecieveRecharge(c,e,d,b)end
g.network:sendMsg(g.netConst.CS_ACT4YEARMISSION_RECIEVERECHARGE,f,{e})
end
function onRecieveRecharge(a,b,c,d,e)
local f=g.mainData.act4YearMissionData:getDbConfig()
local h=c[1]
local i=f["task_reward"..d]
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)
g.rewardManager:addRewardsByFixTb(i)
g.mainData.act4YearMissionData:recieveRechargeReward(h)
g.mainData.act4YearMissionData:addScore(f["recharge_point"][d])
sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL)
if e then e()end
end
_B(_M,"getIsOpen",1339)
function getIsCanReceiveTaskByIndex(a,b)
local c=g.mainData.act4YearMissionData.data.tasks[b]
local d=g.databaseManager.act4YearMissionTaskReader:getRowById(c.id)
return c.progress>=d.target_num
end
function getIsCanReceiveTask(a)
for b,c in ipairs(g.mainData.act4YearMissionData.data.tasks)do
local d=g.databaseManager.act4YearMissionTaskReader:getRowById(c.id)
if c.progress>=d.target_num then
return true
end
end
return false
end
function getIsHaveTaskCount(a)return g.mainData.act4YearMissionData:getIsHaveTaskCount()end
function getIsHaveQualityTask(a)
for b,c in ipairs(g.mainData.act4YearMissionData.data.tasks)do
local d=g.databaseManager.act4YearMissionTaskReader:getRowById(c.id)
if d.quality>=4 then
return true
end
end
return false
end
function getIsCanExchange(a,b)return g.mainData.act4YearMissionData:getIsCanExchange(b)end
function getIsHaveRechargeReward(a)
return g.mainData.act4YearMissionData:getIsHaveRechargeReward()
end
function getIsCanReceiveBoxById(a,b)
return g.mainData.act4YearMissionData:getIsCanReceiveBoxById(b)
end
function getEndTime(a)return g.mainData.act4YearMissionData:getDbData().endTime end
function getShowInfo(a)
local b=g.mainData.act4YearMissionData:getDbConfig()
local c={
tasks=g.mainData.act4YearMissionData.data.tasks,
completeTaskNum=g.mainData.act4YearMissionData.data.task_finish,
nowScore=g.mainData.act4YearMissionData.data.score,
recieveBoxList=g.mainData.act4YearMissionData.data.va_chest,
rechargeGold=g.mainData.act4YearMissionData.data.rechargeGold,
}
return c
end
function getShowShopInfo(a)
local b=g.mainData.act4YearMissionData:getDbConfig()
local c={}
for d=1,#b["exchange_times"]do
c[d]={
index=d,
gotten=g.mainData.act4YearMissionData.data.va_exchange[tostring(d)]or 0,
isCanExchange=a:getIsCanExchange(d),
}
end
table.sort(c,function(a,b)
if a.isCanExchange and(not b.isCanExchange)then
return true
end
if a.isCanExchange==b.isCanExchange then
return a.index<b.index
end
return false
end)
return c
end
function getBoxReward(a,b)
local c=g.mainData.act4YearMissionData:getDbConfig()
return c["box"..b]
end
function getBoxNum(a)return g.mainData.act4YearMissionData:getBoxNum()end
function getRefreshCost(a)
local b=g.mainData.act4YearMissionData:getDbConfig()
local c=b["gold_fresh"]
for d,e in ipairs(c)do
if g.mainData.act4YearMissionData.data.refresh_num<e[1]then
return e[2]
end
end
return 999
end
function essentialData(a)return{g.mainData.act4YearMissionData}end end)
_R("game/modules/activity/act4YearMission/components/Act4YearMissionBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListItem=_RM"task.TaskBoxRewardListItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
Act4YearMissionProxy=_RM"activity.act4YearMission.Act4YearMissionProxy"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
_info=nil
function ctor(a,b,c)
super.ctor(a)
a._data=c
a._info=c.info
a._proxy=Act4YearMissionProxy:ins()
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_4year_mission_box_reward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_show"),ListItem,95,27)
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._proxy:getBoxReward(a._info.index)
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
a._scoreLbl=a._panel:getUIByName("Label_score")
a._scoreLbl:setText(a._info.score)
local c=a._panel:getUIByName("Button_gain")
c:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)
if a._info.nowScore>=a._info.score then
c:setTouchEnabled(true)
g.util:shader(c,0)
a._scoreLbl:setColor(ccc3(0,255,0))
else
c:setTouchEnabled(false)
g.util:shader(c,1)
a._scoreLbl:setColor(ccc3(255,0,0))
end
end
_B(_M,"_createEventTab",2623)
function _createTabSound(a)
local b={}
b["Button_gain"]=2
return b
end
function _getReward(a)
local b=function()
if a._data and a._data.cb then a._data.cb()end
a:close()
end
a._proxy:openBox(a._info.index,b)
end
function getName(a)return g.panelNameConst.act4YearMissionBoxRewardPanel end
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7518) end)
_R("game/modules/activity/act4YearMission/components/Act4YearMissionItem",function(...) module(...,_SU"BaseUI",_PS)
COLOR_TABLE={
{0x08,0x8F,0x21},
{0x08,0x8F,0x21},
{0x09,0x7E,0xB5},
{0x9C,0x15,0xBE},
{0xB7,0x5A,0x00},
{0xCB,0x00,0x00},
}
Act4YearMissionProxy=_RM"activity.act4YearMission.Act4YearMissionProxy"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
a.proxy=Act4YearMissionProxy:ins()
a.runActionTag=false
a:initLayout()
end
_B(_M,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_mission_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.image_title=a.panel:getUIByName("Image_title")
a.image_bg=a.panel:getUIByName("Image_bg")
a.button_get=a.panel:getUIByName("Button_get")
a.button_go=a.panel:getUIByName("Button_go")
a.image_icon=a.panel:getUIByName("Image_icon")
a.image_frame=a.panel:getUIByName("Image_frame")
a.label_title=a.panel:getUIByName("Label_title")
a.label_num=a.panel:getUIByName("Label_num")
a.panel_star=a.panel:getUIByName("Panel_star")
a.label_reward_num=a.panel:getUIByName("Label_reward_num")
a.label_mission_point=a.panel:getUIByName("Label_mission_point")
a.panel_reward=a.panel:getUIByName("Panel_reward")
a.bgPosy=a.image_bg:getPositionY()
a.label_8=a.panel:getUIByName("Label_8")
a.label_9=a.panel:getUIByName("Label_9")
g.util.addLabelStrokeHex(a.label_8,"4c0202")
g.util.addLabelStrokeHex(a.label_9,"4c0202")
g.util.addLabelStrokeHex(a.label_reward_num,"4c0202")
g.util.addLabelStrokeHex(a.label_mission_point,"4c0202")
g.util.addLabelStrokeHex(a.label_num,"4c0202")
g.util.addLabelStrokeHex(a.label_title,"4c0202")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
a.index=c
a.data=b
if a.data.isRefresh then
a:runActionRefresh()
else
a:runActionOpen()
end
end
function showItem(a)
a.dbInfo=g.databaseManager.act4YearMissionTaskReader:getRowById(a.data.id)
if a.proxy:getIsCanReceiveTaskByIndex(a.index)then
a.button_get:setVisible(true)
a.button_go:setVisible(false)
else
a.button_get:setVisible(false)
a.button_go:setVisible(true)
end
a.label_title:setText(a.dbInfo["module_name"])
a.label_num:setText(a.data.progress.."/"..a.dbInfo["target_num"])
a.panel_star:removeAllChildrenWithCleanup(true)
local b=30
local c=0
if a.dbInfo["quality"]%2==0 then
c=0.5
end
local d=math.floor(a.dbInfo["quality"]/2)
local e=30
for f=1,a.dbInfo["quality"]do
local h=ImageView:create()
h:setAnchorPoint(CCPoint(0.5,0.5))
h:loadTexture(g.resPathConst.PublicSourceIcon.."public_icon_heroxilian_star.png")
local i=b/2+e*(-d+f-1+c)
h:setPosition(ccp(0,i))
a.panel_star:addChild(h)
end
a.image_icon:loadTexture(g.resPathConst.Icon..a.dbInfo["task_icon"]..".png")
a.image_frame:loadTexture(g.resPathConst.Frame.."frame_"..a.dbInfo["quality"]..".png")
a.label_reward_num:setText(a.dbInfo["task_reward"][1][3])
a.label_mission_point:setText(a.dbInfo["integral"])
if a.icon_reward then
a.icon_reward:removeFromParentAndCleanup(true)
a.icon_reward=nil
end
a.icon_reward=g.priceIconFactory:createIconByTable(a.dbInfo["task_reward"][1],g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_NONE)
a.panel_reward:addChild(a.icon_reward)
end
function refreshProgress(a,b)a.data=b a:showItem()end
function runActionOpen(a)
if a.runActionTag then return end
a.image_bg:setPositionY(a.bgPosy+365)
a:showItem()
a.runActionTag=true
local b=CCArray:create()
b:addObject(CCMoveBy:create(0.3,ccp(0,-365)))
b:addObject(CCCallFunc:create(function()
a.runActionTag=false
end))
a.image_bg:runAction(CCSequence:create(b))
end
function runActionRefresh(a)
if a.runActionTag then return end
a.runActionTag=true
local b=CCArray:create()
b:addObject(CCMoveBy:create(0.3,ccp(0,365)))
b:addObject(CCCallFunc:create(function()
a:showItem()
end))
b:addObject(CCMoveBy:create(0.3,ccp(0,-365)))
b:addObject(CCCallFunc:create(function()
a.runActionTag=false
end))
a.image_bg:runAction(CCSequence:create(b))
end
function runActionClose(a,b)
if a.runActionTag then return end
a.runActionTag=true
local c=CCArray:create()
c:addObject(CCMoveBy:create(0.3,ccp(0,365)))
c:addObject(CCCallFunc:create(function()
a.runActionTag=false
if a.index==4 then
b()
end
end))
a.image_bg:runAction(CCSequence:create(c))
end
_B(_M,"createTabSound",3358)
function createEventTable(a)
local b={}
b["Button_get"]=function(...)a:onGetTouch()end
b["Button_go"]=function(...)a:onGoTouch()end
return b
end
function onGoTouch(a)g.linkTargetManager:linkById(a.dbInfo["link_target_id"])end
function onGetTouch(a)
if a.proxy:getIsHaveTaskCount()then
a.proxy:recieveTaskReward(a.data.id,a.index)
else
g.alertSuspend:showAlert(lang("translate_2643"))
return
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/act4YearMission/components/Act4YearMissionShopItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
Act4YearMissionShopItemCell=_RM"activity.act4YearMission.components.Act4YearMissionShopItemCell"
Act4YearMissionProxy=_RM"activity.act4YearMission.Act4YearMissionProxy"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_mission_change_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.getBtn=a.panel:getUIByName("Button_get")
a.numLab=a.panel:getUIByName("Label_number")
g.util.addLabelStrokeHex(a.numLab,"000000")
local b=a.panel:getUIByName("ListView_main")
local c=ListViewWithBaseCellAdapter:new()
c:regUI(b,Act4YearMissionShopItemCell,110,0,1,100)
a.rewardLVA=c
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
a.data=b
local d=g.mainData.act4YearMissionData:getDbConfig()
local e=d.exchange_times[a.data.index]
a.numLab:setText(string.format("%d/%d",e-b.gotten,e))
a.cost=d[string.format("exchange_price%d",a.data.index)]
a.reward=d[string.format("exchange_reward%d",a.data.index)][1]
a.canBuyNum=e-b.gotten
local f={}
for h,i in ipairs(a.cost)do
table.insert(f,i)
end
table.insert(f,a.reward)
a.rewardLVA:resetData(f)
a.rewardLVA:getCellByIndex(#a.cost):setState(2)
a.rewardLVA:getCellByIndex(#a.cost+1):setState(3)
if Act4YearMissionProxy:getIsCanExchange(a.data.index)then
a.getBtn:setTouchEnabled(true)
g.util:shader(a.getBtn,0)
else
a.getBtn:setTouchEnabled(false)
g.util:shader(a.getBtn,1,true)
end
end
function createEventTable(a)
local b={}
b["Button_get"]=function(...)
local b=function(b)
if(b and b.id~=a.data.index)then
return
end
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_4YEAR_MISSION)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local a=b and b.num or 1
Act4YearMissionProxy:exchangeItem(b.id,a)
end
g.festivalManager:updateRemoteCsv(c)
end
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.data.index,rewardData=a.reward,
canBuyNum=a.canBuyNum,priceType=a.cost[1][1],priceNum=a.cost[1][3],
priceId=a.cost[1][2],
sureCb=b
})
end
return b
end
_B(_M,"createTabSound",1945,"clearData",222,"dispose",1410) end)
_R("game/modules/activity/act4YearMission/components/Act4YearMissionShopItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1019)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_mission_change_cell_item")
a:addChild(a.panel)
a.itemPnl=a.panel:getUIByName("Panel_item")
a.plusImg=a.panel:getUIByName("Image_plus")
a.equalImg=a.panel:getUIByName("Image_equal")
end
_B(_M,"setData",7057,"setState",5866,"dispose",224) end)
_R("game/modules/activity/act4YearMission/components/Act4YearMissionShopPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
Act4YearMissionProxy=_RM"activity.act4YearMission.Act4YearMissionProxy"
Act4YearMissionShopItem=_RM"activity.act4YearMission.components.Act4YearMissionShopItem"
_B(_M,"ctor",4756)
function dataReady(a)
g.mainData.act4YearMissionData.redLoginShopTag=false
g.act4YearMainManager:checkAct4YearRp()
a:showPanel()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_mission_change")
a:addWidget(a.panel)
a.image_item1=a.panel:getUIByName("Image_item1")
a.image_item2=a.panel:getUIByName("Image_item2")
a.label_item1=a.panel:getUIByName("Label_item1")
a.label_item2=a.panel:getUIByName("Label_item2")
local b=a.panel:getUIByName("ListView_item")
a.listview_exchange=ListViewWithBaseCellAdapter:new()
a.listview_exchange:regUI(b,Act4YearMissionShopItem,130,10,1,100)
g.util.addLabelStrokeHex(a.label_item1,"000000")
g.util.addLabelStrokeHex(a.label_item2,"000000")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_SHOP_REFRESH,a.refreshPanel,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshPanel,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_SHOP_REFRESH,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function backPanel(a)super.backPanel(a)a:refreshPanel()end
function showPanel(a)
local b=a.proxy:getShowShopInfo()
local c=g.mainData.act4YearMissionData:getDbConfig()
a.listview_exchange:resetData(b)
local d,e=c["exchange_item_id"][1],c["exchange_item_id"][2]
local f=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,d,nil,g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_NONE,false,false)
f:setPosition(ccp(-20,-20))
a.image_item1:addChild(f)
a.label_item1:setText(g.mainData.bagData:getNumByTempId(d))
if e then
local h=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,e,nil,g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_NONE,false,false)
h:setPosition(ccp(-20,-20))
a.image_item2:addChild(h)
a.label_item2:setText(g.mainData.bagData:getNumByTempId(e))
end
end
function refreshPanel(a)a:showPanel()end
_B(_M,"createTabEvent",2748,"createTabSound",1920)
function getName(a)return g.panelNameConst.act4YearMissionShopPanel end
function dispose(a)
a:removeNoter()
a.proxy=nil
a.listview_exchange:dispose(a)
super.dispose(a)
end end)
_R("game/modules/activity/actActiveCelebration/ActActiveCelebrationCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActActiveCelebrationItem=_RM"activity.actActiveCelebration.ActActiveCelebrationItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActActiveCelebrationProxy=_RM"activity.actActiveCelebration.ActActiveCelebrationProxy"
function ctor(a)
a.proxy=ActActiveCelebrationProxy:ins()
a:initLayout()
super.ctor(a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_active_celebration_main_cell")
a:addChild(a.panel)
a.Panel_reward_bg1=a.panel:getUIByName("Panel_reward_bg1")
a.Panel_reward_bg2=a.panel:getUIByName("Panel_reward_bg2")
a.Panel_common=a.panel:getUIByName("Panel_common")
a.Panel_costly=a.panel:getUIByName("Panel_costly")
a.Label_common_lv=a.panel:getUIByName("Label_common_lv")
a.Label_common_got=a.panel:getUIByName("Label_common_got")
a.Label_common_get=a.panel:getUIByName("Label_common_get")
a.Label_costly_lv=a.panel:getUIByName("Label_costly_lv")
a.Label_costly_got=a.panel:getUIByName("Label_costly_got")
a.Label_costly_get=a.panel:getUIByName("Label_costly_get")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.reward1={}
a.reward2={}
local b
b=ActActiveCelebrationItem:new()
a.Panel_reward_bg1:addChild(b)
b:setPosition(ccp(0,-60))
a.reward1[1]=b
b=ActActiveCelebrationItem:new()
a.Panel_reward_bg2:addChild(b)
b:setPosition(ccp(0,-35))
a.reward2[1]=b
b=ActActiveCelebrationItem:new()
a.Panel_reward_bg2:addChild(b)
b:setPosition(ccp(0,-60*2))
a.reward2[2]=b
end
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.data=b
local c=a.proxy:getInfo().recharge
local d=a.proxy:getInfo().freeReward[b.id]
local e=a.proxy:getInfo().rechargeReward[b.id]
a.Panel_common:setTouchEnabled(d==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE)
a.Panel_costly:setTouchEnabled(e==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE)
a.Label_common_lv:setText(string.format("Lv.%s",b.activity_level))
a.Label_costly_lv:setText(string.format("Lv.%s",b.activity_level))
for f,h in ipairs(a.reward1)do
h:setData(b.id,"free",b.activity_reward1[f])
end
for i,j in ipairs(a.reward2)do
j:setData(b.id,"recharge",b.activity_reward2[i])
end
a.Label_common_lv:setVisible(d==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_UNFINISH)
a.Label_common_got:setVisible(d==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED)
a.Label_common_get:setVisible(d==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE)
if not c then
a.Label_costly_lv:setVisible(true)
a.Label_costly_got:setVisible(false)
a.Label_costly_get:setVisible(false)
return
end
a.Label_costly_lv:setVisible(e==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_UNFINISH)
a.Label_costly_got:setVisible(e==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED)
a.Label_costly_get:setVisible(e==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE)
end
function getRewardFree(a)a.proxy:receiveRewardByIndexAndType(a.data.id,1)end
function getRewardRecharge(a)a.proxy:receiveRewardByIndexAndType(a.data.id,2)end
function createTabSound(a)
local b={}
b["Panel_common"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_costly"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Panel_common"]=function()a:getRewardFree()end
b["Panel_costly"]=function()a:getRewardRecharge()end
return b
end
_B(_M,"clearData",4257,"dispose",976) end)
_R("game/modules/activity/actActiveCelebration/ActActiveCelebrationItem",function(...) module(...,_SU"BaseUI",_PS)
ActActiveCelebrationProxy=_RM"activity.actActiveCelebration.ActActiveCelebrationProxy"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199)
function ctor(a)
super.ctor(a)
a.proxy=ActActiveCelebrationProxy:ins()
a.item_icon=nil
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_active_celebration_main_cell_item")
a:addChild(a.panel)
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_zhezhao=a.panel:getUIByName("Image_common_zhezhao")
a.image_gou=a.panel:getUIByName("Image_got")
a.image_lock=a.panel:getUIByName("Image_lock")
local b=g.priceTypeConst.getIconWidthByType(g.priceTypeConst.TYPE_4)
a.rewardEffect=UIEffectUtil:playArmature("suimosongliTX_fangkuang",nil,ccp(b/2,b/2),0,a.image_bg:getParent(),1,nil,nil,b/80)
end
function setData(a,b,c,d)
local e=a.proxy:getInfo().recharge
local f=nil
if c=="free"then
f=a.proxy:getInfo().freeReward[b]
end
if c=="recharge"then
f=a.proxy:getInfo().rechargeReward[b]
end
a:clearData()
a:setReward(d)
if(not e)and c=="recharge"then
a.image_zhezhao:setVisible(true)
a.image_gou:setVisible(false)
a.image_lock:setVisible(true)
a.rewardEffect:setVisible(false)
return
end
if f==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_UNFINISH then
a.image_zhezhao:setVisible(true)
a.image_gou:setVisible(false)
a.image_lock:setVisible(false)
a.rewardEffect:setVisible(false)
elseif f==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE then
a.image_zhezhao:setVisible(false)
a.image_gou:setVisible(false)
a.image_lock:setVisible(false)
a.rewardEffect:setVisible(true)
elseif f==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED then
a.image_zhezhao:setVisible(false)
a.image_gou:setVisible(true)
a.image_lock:setVisible(false)
a.rewardEffect:setVisible(false)
end
end
_B(_M,"setReward",5614,"clearData",2250,"dispose",224) end)
_R("game/modules/activity/actActiveCelebration/ActActiveCelebrationMainPanel",function(...) ActActiveCelebrationProxy=_RM"activity.actActiveCelebration.ActActiveCelebrationProxy"
ActActiveCelebrationCell=_RM"activity.actActiveCelebration.ActActiveCelebrationCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a.proxy=ActActiveCelebrationProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"loadRes",622,"removeRes",631)
function dataReady(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
a:panelReady()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_active_celebration_main")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a.ListView_show=a.layout:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,ActActiveCelebrationCell,104,0,1,104,0)
a.progressBar=a.layout:getUIByName("ProgressBar_process")
a.exp=a.layout:getUIByName("Label_exp")
a.lv=a.layout:getUIByName("Label_lv")
a.label_time_des=a.layout:getUIByName("Label_des1")
a.label_time=a.layout:getUIByName("Label_countDown")
a.panel_mask=a.layout:getUIByName("Panel_mask")
a.button_goto=a.layout:getUIByName("Button_goto")
g.util.addLabelStrokeHex(a.label_time,"2b1e1d")
g.util.addLabelStrokeHex(a.label_time_des,"2b1e1d")
g.util.addLabelStrokeHex(a.exp,"935020")
a.button_goto:enableTitleStroke(ccc3(0x9c,0x5d,0x2b),1,true);
end
function refreshUI(a)
a:initMask()
a:initPeriodTimer()
a:initProgress()
a:initList()
end
function initMask(a)a.panel_mask:setVisible(not a.proxy:getInfo().recharge)end
function initList(a)local b=a.proxy:getDbData()a._listViewAdapter:resetData(b)end
function initProgress(a)
local b=a.proxy:getProgressData()
a.lv:setText(string.format("Lv.%s",b.now_lv))
if b.is_max then
a.exp:setText(lang("ui_2457"))
else
a.exp:setText(string.format("%s/%s",b.now_lv_exp_diff,b.next_lv_exp_diff))
end
a.progressBar:setPercent(b.now_lv_exp_diff/b.next_lv_exp_diff*100)
end
function initPeriodTimer(a)
if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then
return
end
local b=a.proxy:getActLeftTime()
a.label_time:setText(g.timeUtil:getDayTimeStringBySecond(b,true))
a:removeTimePeriod()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a.label_time,a._lessTimerChangeFuncStage,a,a._lessTimerCompleteStage,a)
a._timeLblAdapterPeriod:setLessTime(b)
end
_B(_M,"_lessTimerChangeFuncStage",1612,"_lessTimerCompleteStage",2,"removeTimePeriod",2122)
function upToTopLayer(a)
a.proxy:checkDataAvialable(function()
if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then
return
end
a:refreshUI()
a:panelReady()
end)
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_getExp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_getAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_getExp"]=function()g.moduleManager.open(g.panelNameConst.taskPanel)end
b["Button_goto"]=function()g.moduleManager.open(g.panelNameConst.actActiveCelebrationRechargeRewardPanel)end
b["Button_getAll"]=function()a.proxy:receiveAllRewards()end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,100)end
return b
end
function addNoter(a)
if not hasNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH,a)then
regNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH,a.refreshUI,a)
end
end
function removeNoter(a)
if hasNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH,a)then
removeNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH,a)
end
end
function getName(a)return g.panelNameConst.actActiveCelebrationMainPanel end
_B(_M,"removeListView",2114)
function dispose(a)
a:removeTimePeriod()
a:removeNoter()
a:removeListView()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activity/actActiveCelebration/ActActiveCelebrationProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actActiveCelebrationData}end
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVE_CELEBRATION_GETINFO end
function parseData(a,b)g.mainData.actActiveCelebrationData:parseData(b)end
function getDbData(a)return g.mainData.actActiveCelebrationData:getDbData()end
function getActStartTime(a)return g.mainData.actActiveCelebrationData:getActStartTime()end
function getActEndTime(a)return g.mainData.actActiveCelebrationData:getActEndTime()end
function getInfo(a)return g.mainData.actActiveCelebrationData:getInfo()end
function setInfo(a,b)g.mainData.actActiveCelebrationData:setInfo(b)end
function getRechargeUnlockRewardList(a)return a:getDbData()[1].goldrecharge1 end
function getRechargeRewardList(a)return a:getDbData()[1].goldrecharge2 end
function getActLeftTime(a)
local b=g.timeManager:getServerTime()
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ACTIVE_CELEBRATION).endTime
return c-b
end
function getProgressData(a)
local b=a:getInfo().activePoint
local c=a:getDbData()
local d={
is_max=false,
now_lv=0,
now_lv_exp_diff=0,
next_lv_exp=0,
next_lv_exp_diff=0,
}
for e,f in ipairs(c)do
if b<f.activity_exp then
local g=c[e-1]
d.now_lv=g.activity_level
d.now_lv_exp_diff=b-g.activity_exp
d.next_lv_exp=f.activity_exp
d.next_lv_exp_diff=f.activity_exp-g.activity_exp
break
end
end
local h=c[#c]
if b>=h.activity_exp then
d.is_max=true
d.now_lv=h.activity_level
d.now_lv_exp_diff=h.activity_exp
d.next_lv_exp=h.activity_exp
d.next_lv_exp_diff=h.activity_exp
end
return d
end
function useVoucher(a)
if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVE_CELEBRATION_USE_VOUCHER,function(a,b)
if a=="ok"then
g.alertSuspend:showAlert(lang("translate_3398"))
end
end,{})
end
function receiveRewardByIndexAndType(a,b,c,d)
if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVE_CELEBRATION_GET_REWARD,function(e,f)
if e=="close"then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if e=="ok"then
local h={}
local i=a:getDbData()[b].activity_reward1
local j=a:getDbData()[b].activity_reward2
local k=a:getInfo()
if c==1 then
for l,m in ipairs(i)do
table.insert(h,m)
end
end
if k.recharge and c==2 then
for n,o in ipairs(j)do
table.insert(h,o)
end
end
g.util.dump(h,"rewardrewardrewardreward")
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
if c==1 then
k.freeReward[b]=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED
end
if k.recharge and c==2 then
k.rechargeReward[b]=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED
end
a:setInfo(k)
sendNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH)
if d then
d()
end
end
end,{b,c})
end
function receiveAllRewards(a,b)
if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if not g.mainData.actActiveCelebrationData:checkHasCanReceiveReward()then
g.alertSuspend:showAlert(lang("translate_3399"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVE_CELEBRATION_GET_ALL_REWARD,function(c,d)
if c=="close"then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if c=="no reward"then
g.alertSuspend:showAlert(lang("translate_3400"))
return
end
if c=="ok"then
local e={}
local f=a:getInfo()
for h,i in ipairs(a:getDbData())do
if f.freeReward[h]==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE then
for j,k in ipairs(i.activity_reward1)do
table.insert(e,k)
end
f.freeReward[h]=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED
end
if f.recharge and f.rechargeReward[h]==g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE then
for l,m in ipairs(i.activity_reward2)do
table.insert(e,m)
end
f.rechargeReward[h]=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_RECEIVED
end
end
a:setInfo(f)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
sendNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH)
if b then
b()
end
end
end,{id,reward_type})
end end)
_R("game/modules/activity/actActiveCelebration/ActActiveCelebrationRechargeRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListItem=_RM"reward.cell.RewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActActiveCelebrationProxy=_RM"activity.actActiveCelebration.ActActiveCelebrationProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=ActActiveCelebrationProxy:ins()
a:setOutSideClose(true)
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_active_celebration_buy")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_reward_show=a.panel:getUIByName("ListView_reward_show")
a.ListView_get_reward_show=a.panel:getUIByName("ListView_get_reward_show")
a.Button_buy=a.panel:getUIByName("Button_buy")
a._listViewAdapter_reward=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_reward:regUI(a.ListView_reward_show,ListItem,100,5,1,100,0)
a._listViewAdapter_get_reward=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_get_reward:regUI(a.ListView_get_reward_show,ListItem,100,5,1,100,0)
a._listViewAdapter_get_reward:resetData(a.proxy:getRechargeUnlockRewardList())
a._listViewAdapter_reward:resetData(a.proxy:getRechargeRewardList())
a._listViewAdapter_get_reward:centeringContents()
a._listViewAdapter_reward:centeringContents()
local b=a.proxy:getDbData()[1].price
a.Button_buy:setTitleText(string.format(lang("translate_2178"),b))
end
function purchaseCallF(a)
if not g.mainData.actActiveCelebrationData:actActiveCelebrationIsOpen()then
g.alertSuspend:showAlert(lang("translate_2732"))
return
end
if g.is_run_developing_code then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
ConsoleProxy:ins():sendCommand("rechargeActiveCelebration")
else
local b="04"
local c=a.proxy:getDbData()[1][g.SDKUtil.getPL()]
local d=g.rechargeTypeConst.ACT_ACTIVE_CELEBRATION_RECHARGE_TYPE
local e=g.databaseManager.payReader:getRowById(c)
if g.mainData.bagData:getNumByTempId(e.moneytransferticket)>0 then
return a.proxy:useVoucher()
end
g.SDKUtil.pay(tostring(e.id),tostring(e.consume_money),b,e.title,e.currency_name,e.des,{d,1,c})
end
a:close()
end
_B(_M,"createTabSound",1924)
function createEventTable(a)
local b={}
b["Button_buy"]=function()
a:close()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
return b
end
function getName(a)return g.panelNameConst.actActiveCelebrationRechargeRewardPanel end
function dispose(a)
a.panel=nil
if a._listViewAdapter_reward then
a._listViewAdapter_reward:dispose()
a._listViewAdapter_reward=nil
end
if a._listViewAdapter_get_reward then
a._listViewAdapter_get_reward:dispose()
a._listViewAdapter_get_reward=nil
end
end end)
_R("game/modules/activity/actAllServerGift/ActAllServerGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListItem=_RM"task.TaskRewardListItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActAllServerGiftProxy=_RM"activity.actAllServerGift.ActAllServerGiftProxy"
_B(_M,"ctor",2352,"getProxy",230)
function setData(a,b)
super.setData(a,b)
a.data=b
a.lable_desc:setText(string.format(lang("translate_4494"),a.data.condition))
a.label_num:setText(a.data.condition)
local c=0
local d=a.proxy.selectDay
if g.mainData.actAllServerGiftData:getAllBuyNum()[tostring(d)]>=a.data.condition then
c=100
end
a.progressBar_JD:setPercent(c)
a:createTitle(a.panel_process)
local e=g.mainData.actAllServerGiftData:getTaskRecArray()[tostring(d)]
local f=e[tostring(a.data.id)]>0
local h=g.mainData.actAllServerGiftData:getSelfBuyArray()[tostring(d)]>0
a.btn_get:setVisible(c>=100 and not f)
a.Image_done:setVisible(f)
a.button_goto:setVisible(c==0 and not f)
local i=a.data[string.format("day_reward%d",d)]
a._listViewAdapter:resetData(i)
end
_B(_M,"createTitle",7013)
function getTitleStr(a)
local b=a.data.condition
local c=g.mainData.actAllServerGiftData:getAllBuyNum()[tostring(a.proxy.selectDay)]
local d="ff0000"
if c>=b then
c=b
d="5D3610"
end
return string.format("<tp=2,c=%s,>%d@|<tp=2,c=5D3610,>/%d@|",d,c,b)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_allServers_gift_taskCell")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ListItem,70,0,1,70,0)
a.lable_desc=a.panel:getUIByName("Label_task")
a.panel_process=a.panel:getUIByName("Panel_process")
a.btn_get=a.panel:getUIByName("Button_get")
a.Image_done=a.panel:getUIByName("Image_done")
a.button_goto=a.panel:getUIByName("Button_goto")
a.label_num=a.panel:getUIByName("Label_num")
a.progressBar_JD=a.panel:getUIByName("ProgressBar_JD")
a.label_get=a.panel:getUIByName("Label_get")
g.util.addLabelStrokeHex(a.label_get,"b24e1c")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1945)
function createEventTable(a)
local b={}
b["Button_get"]=function()
local b=g.mainData.actAllServerGiftData:getSelfBuyArray()[tostring(a.proxy.selectDay)]>0
if not b then
g.alertSuspend:showAlert(lang("translate_4495"))
return
end
a.proxy:sendGetTaskReward(a.data)
end
return b
end
_B(_M,"dispose",2062) end)
_R("game/modules/activity/actAllServerGift/ActAllServerGiftPageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActAllServerGiftProxy=_RM"activity.actAllServerGift.ActAllServerGiftProxy"
_B(_M,"ctor",2352,"getProxy",230)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=g.mainData.actAllServerGiftData:getAllGiftRedByDay(a.index)
a.Image_red:setVisible(d)
local e=a.proxy.selectDay
a.Button_day:setTouchEnabled(a.index~=e)
a.Button_day:setBright(a.index~=e)
a.curDay=g.mainData.actAllServerGiftData:getCurDay()
a.isLock=a.index>a.curDay
a.Image_lock:setVisible(a.isLock)
a.Label_day:setText(string.format(lang("ui_4345"),a.index))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_allServers_gift_main_daysCell")
a:addChild(a.panel)
a.Button_day=a.panel:getUIByName("Button_day")
a.Image_red=a.panel:getUIByName("Image_red")
a.Label_day=a.panel:getUIByName("Label_day")
a.Image_lock=a.panel:getUIByName("Image_lock")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_day"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_day"]=function()
if a.isLock then
g.alertSuspend:showAlert(string.format(lang("translate_4496"),a.index-a.curDay))
return
end
a.proxy.selectDay=a.index
sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH,{info=a.data})
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actAllServerGift/ActAllServerGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ActAllServerGiftProxy=_RM"activity.actAllServerGift.ActAllServerGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActDailyFundDrawChargeCell=_RM"activity.actDailyFundDraw.cell.ActDailyFundDrawChargeCell"
ActAllServerGiftPageCell=_RM"activity.actAllServerGift.ActAllServerGiftPageCell"
ActAllServerGiftCell=_RM"activity.actAllServerGift.ActAllServerGiftCell"
function ctor(a)
super.ctor(a)
g.mainData.actAllServerGiftData:resetState()
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a.proxy.selectDay=g.mainData.actAllServerGiftData:getCurDay()
a:dataReady()
end)
end
_B(_M,"getProxy",230,"dataReady",3041)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_allServers_gift_main")
a:addWidget(a.layout)
a.Label_activityTime=a.layout:getUIByName("Label_activityTime")
a.Label_limit=a.layout:getUIByName("Label_limit")
a.Button_recharge=a.layout:getUIByName("Button_recharge")
a.Image_bought=a.layout:getUIByName("Image_bought")
a.Image_red=a.layout:getUIByName("Image_red")
a.Image_red1=a.layout:getUIByName("Image_red1")
a.Label_recharge=a.layout:getUIByName("Label_recharge")
g.util.addLabelStrokeHex(a.Label_recharge,"b24e1c")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function setListView(a)
a.ListView_page=a.layout:getUIByName("ListView_days")
a._listViewPageAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPageAdapter:regUI(a.ListView_page,ActAllServerGiftPageCell,154,5,1,60,0)
a.ListView_task=a.layout:getUIByName("ListView_task")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_task,ActAllServerGiftCell,124,0,1,570,0)
a.ListView_gift_item=a.layout:getUIByName("ListView_rechargeReward")
a._listVieGiftAdapter=ListViewWithBaseCellAdapter:new()
a._listVieGiftAdapter:regUI(a.ListView_gift_item,ActDailyFundDrawChargeCell,70,5,1,70,0)
end
function refreshUI(a,b)
local c=g.mainData.actAllServerGiftData.config.recharge_id
a._listViewPageAdapter:resetData(c)
local d=g.mainData.actAllServerGiftData:getTaskArray()
a._listViewTaskAdapter:resetData(d)
local e=c[a.proxy.selectDay]
local f=g.databaseManager.allServersGiftReader:getRowById(e)
a._listVieGiftAdapter:resetData(f.buy_reward)
a._listVieGiftAdapter:centeringContents()
local h=g.mainData.actAllServerGiftData:getSelfBuyArray()[tostring(a.proxy.selectDay)]
a.Label_limit:setText(string.format("%d/%d",h,f.limit_buy))
local i=h<f.limit_buy
a.Button_recharge:setVisible(i)
a.Image_bought:setVisible(not i)
local j=g.mainData.actAllServerGiftData:getCurDay()
local k=g.mainData.actAllServerGiftData:getFreeArray()[tostring(j)]>0
a.Image_red:setVisible(not k)
local l=g.mainData.actAllServerGiftData:getAllBuyReward()
local m=g.mainData.actAllServerGiftData:getAllBuys()
local n=g.mainData.actAllServerGiftData:getAllLimitBuyReward()
local o=g.mainData.actAllServerGiftData:getAllLimitBuys()
local p=g.mainData.actAllServerGiftData.config.days
local q=(not l and m==p)or(not n and o==p)
a.Image_red1:setVisible(q)
local r=g.mainData.actAllServerGiftData.config.recharge_id
local s=g.databaseManager.allServersGiftReader:getRowById(r[a.proxy.selectDay])
a.Label_recharge:setText(string.format(lang("translate_3118"),s.price))
end
function initTimer(a)
local b=g.timeManager:getServerTime()
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ALLSERVER_GIFT).endTime
local d=c-b
a.Label_activityTime:setText(g.timeUtil:getTimeString(d))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_activityTime,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(d)
end
function _lessTimerChangeFunc(a,b)
local c=""
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ALLSERVER_GIFT)then
return c
end
return(c..g.timeUtil:getDayTimeStringBySecond(b))
end
function _lessTimerComplete(a)
g.alertSuspend:showAlert(lang("newYear_5"))
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
g.moduleManager.forceCloseAllPanel()
end
_B(_M,"removeTime",2120)
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dailyReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_allReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yijian"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function purchaseCallF(a)
local b=g.mainData.actAllServerGiftData.config.recharge_id
local c=g.databaseManager.allServersGiftReader:getRowById(b[a.proxy.selectDay])
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local d=string.format("allServerGiftBuy %s",c.id)
ConsoleProxy:ins():sendCommand(d)
else
local e="04"
local f=c[g.SDKUtil.getPL()]
local h=30
local i=g.databaseManager.payReader:getRowById(f)
if g.mainData.bagData:getNumByTempId(i.moneytransferticket)>0 then
return a.proxy:useVoucher(c.id)
end
g.SDKUtil.pay(tostring(i.id),tostring(i.consume_money),e,i.title,i.currency_name,i.des,{h,c.id,f})
end
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,157)
end
b["Button_dailyReward"]=function()
local b=g.mainData.actAllServerGiftData:getCurDay()
local _fa=g.mainData.actAllServerGiftData:getFreeArray()or{}
if(tonumber(_fa[tostring(b)])or 0)>0 then
g.alertSuspend:showAlert(lang("activity_binding_reward"))
return
end
a.proxy:sendFreeRewardGet()
end
b["Button_recharge"]=function()
a:purchaseCallF()
end
b["Button_allReward"]=function()
g.moduleManager.open(g.panelNameConst.actAllServerGiftRewardPanel)
end
b["Button_yijian"]=function()
a.proxy:sendAllTaskRewardGet(a.proxy.selectDay)
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_RECHARGE_REFRESH,a.refreshUI,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH,a)
removeNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_RECHARGE_REFRESH,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function removeListView(a)
a._listViewTaskAdapter:dispose()
a._listViewAdapter=nil
a._listViewPageAdapter:dispose()
a._listViewPageAdapter=nil
a._listVieGiftAdapter:dispose()
a._listVieGiftAdapter=nil
end
function getName(a)return g.panelNameConst.actAllServerGiftPanel end
_B(_M,"dispose",2530) end)
_R("game/modules/activity/actAllServerGift/ActAllServerGiftProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil selectDay=1
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actAllServerGiftData}end
_B(_M,"_moduleRequestMethodName",2,"parseData",36)
function sendGetTaskReward(a,b)
if not g.mainData.actAllServerGiftData:isOpen()then
return
end
local c=b[string.format("day_reward%d",a.selectDay)]
if g.util:checkBagsFullByRewards(c)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_ALLSERVERGIFT_TASKREWARD,function(d,e)
if d=="ok"then
g.rewardManager:addRewardsByFixTb(c,false)
g.mainData.actAllServerGiftData:setTaskRecArray(a.selectDay,b.id)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH)
g.mainData.actAllServerGiftData:updataRedPoint()
end
end,{a.selectDay,b.id})
end
function useVoucher(a,b)
if not g.mainData.actAllServerGiftData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_ALLSERVERGIFT_USERVOUCHER,function(a,b)
end,{b})
end
function sendFreeRewardGet(a)
if not g.mainData.actAllServerGiftData:isOpen()then
return
end
local b=g.mainData.actAllServerGiftData.config.daily_reward
if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_ALLSERVERGIFT_FREEREWARD,function(a,c)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(b,false)
g.mainData.actAllServerGiftData:setFreeArray(g.mainData.actAllServerGiftData.curDay)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH)
g.mainData.actAllServerGiftData:updataRedPoint()
end
end,{g.mainData.actAllServerGiftData.curDay})
end
function sendAllBuyRewardGet(a)
if not g.mainData.actAllServerGiftData:isOpen()then
return
end
local b=g.mainData.actAllServerGiftData.config.all_reward
if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_ALLSERVERGIFT_ALLBUYREWARD,function(a,c)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(b,false)
g.mainData.actAllServerGiftData:setAllBuyReward()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH)
g.mainData.actAllServerGiftData:updataRedPoint()
end
end,{})
end
function sendAllLimitBuyRewardGet(a)
if not g.mainData.actAllServerGiftData:isOpen()then
return
end
local b=g.mainData.actAllServerGiftData.config.all_reward2
if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_ALLSERVERGIFT_ALLBUYLIMITREWARD,function(a,c)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(b,false)
g.mainData.actAllServerGiftData:setAllLimitBuyReward()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH)
g.mainData.actAllServerGiftData:updataRedPoint()
end
end,{})
end
function sendAllTaskRewardGet(a,b)
if not g.mainData.actAllServerGiftData:isOpen()then
return
end
local _sba=g.mainData.actAllServerGiftData:getSelfBuyArray()or{}
local c=(tonumber(_sba[tostring(a.selectDay)])or 0)>0
if not c then
g.alertSuspend:showAlert(lang("translate_4495"))
return
end
local d,e=g.mainData.actAllServerGiftData:getAllTaskReward(b)
if#e==0 then
g.alertSuspend:showAlert(lang("translate_4497"))
return
end
if g.util:checkBagsFullByRewards(d)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_ALLSERVERGIFT_ALLTASKREWARD,function(a,c)
g.rewardManager:addRewardsByFixTb(d,false)
for f,h in ipairs(e)do
g.mainData.actAllServerGiftData:setTaskRecArray(b,h)
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_REFRESH)
g.mainData.actAllServerGiftData:updataRedPoint()
end,{b})
end end)
_R("game/modules/activity/actAllServerGift/ActAllServerGiftRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ActAllServerGiftProxy=_RM"activity.actAllServerGift.ActAllServerGiftProxy"
ActDailyFundDrawChargeCell=_RM"activity.actDailyFundDraw.cell.ActDailyFundDrawChargeCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.proxy=a:getProxy()
a:initlayout()
a:setOutSideClose(true)
end
_B(_M,"getProxy",230)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_allServers_allReward")
a:addWidget(a.layout)
a.ListView_reward=a.layout:getUIByName("ListView_reward")
local b=g.mainData.actAllServerGiftData.config.days
a.Label_content1=a.layout:getUIByName("Label_content1")
a.Label_content1:setText(string.format(lang("translate_4515"),b))
a.Label_content1_all=a.layout:getUIByName("Label_content1_all")
a.Label_content1_all:setText(string.format(lang("translate_4515"),b))
local c=g.mainData.actAllServerGiftData:getAllBuys()
a.Label_jindu=a.layout:getUIByName("Label_jindu")
a.Label_jindu:setText(string.format("%d/%d",c,b))
local d=g.mainData.actAllServerGiftData:getAllLimitBuys()
a.Label_jindu_all=a.layout:getUIByName("Label_jindu_all")
a.Label_jindu_all:setText(string.format("%d/%d",d,b))
local e=g.mainData.actAllServerGiftData:getAllBuyReward()
a.Image_yilingqu=a.layout:getUIByName("Image_yilingqu")
a.Button_confirm=a.layout:getUIByName("Button_confirm")
a.Image_yilingqu:setVisible(e)
a.Button_confirm:setVisible(not e)
local f=g.mainData.actAllServerGiftData:getAllLimitBuyReward()
a.Image_yilingqu_all=a.layout:getUIByName("Image_yilingqu_all")
a.Button_confirm_all=a.layout:getUIByName("Button_confirm_all")
a.Image_yilingqu_all:setVisible(f)
a.Button_confirm_all:setVisible(not f)
local h=g.mainData.actAllServerGiftData.config.all_reward
a.ListView_gift_item=a.layout:getUIByName("ListView_reward")
a._listVieGiftAdapter=ListViewWithBaseCellAdapter:new()
a._listVieGiftAdapter:regUI(a.ListView_gift_item,ActDailyFundDrawChargeCell,70,5,1,70,0)
a._listVieGiftAdapter:resetData(h)
a._listVieGiftAdapter:centeringContents()
local i=g.mainData.actAllServerGiftData.config.all_reward2
a.ListView_reward_all=a.layout:getUIByName("ListView_reward_all")
a._listVieGiftAllAdapter=ListViewWithBaseCellAdapter:new()
a._listVieGiftAllAdapter:regUI(a.ListView_reward_all,ActDailyFundDrawChargeCell,70,5,1,70,0)
a._listVieGiftAllAdapter:resetData(i)
a._listVieGiftAllAdapter:centeringContents()
a.Label_get=a.layout:getUIByName("Label_get")
a.Label_get_all=a.layout:getUIByName("Label_get_all")
a.Label_content1=a.layout:getUIByName("Label_content1")
a.Label_content3=a.layout:getUIByName("Label_content3")
a.Label_content2=a.layout:getUIByName("Label_content2")
a.Label_jindu_des=a.layout:getUIByName("Label_jindu_des")
a.Label_jindu_des_all=a.layout:getUIByName("Label_jindu_des_all")
a.Label_content3_all=a.layout:getUIByName("Label_content3_all")
local j={
{a.Label_get,"9a321e"},
{a.Label_get_all,"9a321e"},
{a.Label_content1,"835ba7"},
{a.Label_content3,"835ba7"},
{a.Label_content2,"835ba7"},
{a.Label_jindu_des,"835ba7"},
{a.Label_jindu_des_all,"85470e"},
{a.Label_jindu,"835ba7"},
{a.Label_jindu_all,"85470e"},
{a.Label_content3_all,"f7804b"},
}
for k,l in ipairs(j)do
g.util.addLabelStrokeHex(l[1],l[2])
end
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm_all"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_confirm"]=function()
local b=g.mainData.actAllServerGiftData:getAllBuys()
local c=g.mainData.actAllServerGiftData.config.days
if b<c then
return g.alertSuspend:showAlert(string.format(lang("translate_4516"),c))
end
a.proxy:sendAllBuyRewardGet()
a:close()
end
b["Button_confirm_all"]=function()
local b=g.mainData.actAllServerGiftData:getAllLimitBuys()
local c=g.mainData.actAllServerGiftData.config.days
if b<c then
return g.alertSuspend:showAlert(string.format(lang("translate_4517"),c))
end
a.proxy:sendAllLimitBuyRewardGet()
a:close()
end
return b
end
function removeListView(a)a._listVieGiftAdapter:dispose()a._listVieGiftAdapter=nil end
function getName(a)return g.panelNameConst.actAllServerGiftRewardPanel end
_B(_M,"dispose",989) end)
_R("game/modules/activity/actAllWelfare/ActAllWelfareCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActAllWelfareProxy=_RM"activity.actAllWelfare.ActAllWelfareProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
function ctor(a)
super.ctor(a)
a.proxy=ActAllWelfareProxy:ins()
a:initlayout()
a:initList()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_benefitCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_list=a.panel:getUIByName("ListView_2")
a.Button_get=a.panel:getUIByName("Button_get")
a.Label_3=a.panel:getUIByName("Label_3")
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_level=a.panel:getUIByName("Label_level")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(789,66))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_list,nil,100,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellBenefitCreater,a)
end
function cellBenefitCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("benefitItem")
if b~=nil then
return b
end
b=ActivityItemCell:new()
b:setCellType("benefitItem")
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a.id=b["id"]
a.name=b["name"]
a.des=b["des"]
a.need_number=b["need_number"]
a.need_level=b["need_level"]
local d=g.mainData.userdata:checkActRewardIsChange()
a.rewards=b["reward"..d]
a.fun=b["fun"]
a.Label_num:setText(a.need_number)
a.Label_level:setText(a.need_level)
a._listViewAdapter:resetData(a:getListData())
a:setBtnState()
end
function getListData(a)
local b={}
for c,d in ipairs(a.rewards)do
table.insert(b,{reward=d})
end
return b
end
_B(_M,"createTabEvent",2754,"createTabSound",1945)
function getReward(a)
if g.util:checkBagsFullByRewards(a.rewards)then
return
end
a.proxy:receiveGold(a.id,function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.rewards,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.rewards)
if a.fun then a.fun(a.id)end
end)
end
function setBtnState(a)
local b=a.proxy:getBenefitList()
if b and 1==b[tostring(a.id)]then
a.Button_get:setVisible(false)
a.icon:setVisible(true)
return
end
local c=a.proxy:getBuyUserNum()
a.Button_get:setVisible(true)
a.icon:setVisible(false)
if a.need_number>c and a.need_level>g.mainData.userdata.level then
a.Button_get:setTouchEnabled(false)
g.util:shader(a.Button_get,1,true)
else
a.Button_get:setTouchEnabled(true)
g.util:shader(a.Button_get,0,true)
end
end
_B(_M,"dispose",1662) end)
_R("game/modules/activity/actAllWelfare/ActAllWelfarePanel",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActAllWelfareProxy=_RM"activity.actAllWelfare.ActAllWelfareProxy"
ActAllWelfareCell=_RM"activity.actAllWelfare.ActAllWelfareCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActAllWelfareProxy:ins()
a:dataReady()
end
function dataReady(a)
a:initlayout()
a:initList()
a:setData()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_benefit")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Label_18=a.panel:getUIByName("Label_18")
a.pl_vip2=a.panel:getUIByName("Panel_vip2")
a.btn_buy=a.panel:getUIByName("Button_27")
for b=1,4 do
a["label_people"..b]=a.panel:getUIByName("Label_people"..b)
end
a.vipImg2=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,0)
a.vipImg2:setAnchorPoint(CCPoint(0,0))
a.pl_vip2:addChild(a.vipImg2)
a.vipImg2:setText(g.mainData.userdata.vip)
end
function refreshList(a,b)
local c=a:getListData()
for d,e in ipairs(c)do
if e.id==b then
e["isGet"]=true
end
end
a:sortByGet(c)
a._listViewAdapter:resetData(c)
end
function createTabEvent(a)
local b={}
b["Button_27"]=function(...)sendNotification(g.noteConst.ACTIVITY_REFRESH_ITEM,{id=g.activityConst.ACTIVITY_6,title_icon={"activityTitle/word_activity_chengzhangjijin"}})end
return b
end
function createTabSound(a)
local b={}
b["Button_27"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,nil,166,5,1,900,0)
a._listViewAdapter:regCellCreater(a.cellBenefitCreater,a)
end
function cellBenefitCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("benefit")
if b~=nil then
return b
end
b=ActAllWelfareCell:new()
b:setCellType("benefit")
return b
end
function resetItem(a)a._listViewAdapter:selectedIndex(1)a:setData()end
function getListData(a)
if a.benefitListDatas then return a.benefitListDatas end
local b=g.databaseManager.activityGrowthBenefitReader:getAllIds()
local c={}
local d=a.proxy:getBenefitList()
for e,f in ipairs(b)do
local h=g.databaseManager.activityGrowthBenefitReader:getRowById(f)
if d[tostring(e)]==1 then
h["isGet"]=true
end
h["fun"]=function(b)a:refreshList(b)end
table.insert(c,h)
end
a:sortByGet(c)
a.benefitListDatas=c
return c
end
_B(_M,"sortByGet",6286)
function setData(a)
local b=a:getListData()
a._listViewAdapter:resetData(b)
if a.proxy:isBuy()then
a.btn_buy:setVisible(false)
end
local c={"0","0","0","0"}
local d=a.proxy:getBuyUserNum()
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
for j=1,#c do
a["label_people"..j]:setText(c[j])
end
end
_B(_M,"createInstance",239,"dispose",1662) end)
_R("game/modules/activity/actAllWelfare/ActAllWelfareProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function getBenefitList(a)if not g.mainData.actGrowthData.growthData.va_benefit then g.mainData.actGrowthData.growthData.va_benefit={}end return g.mainData.actGrowthData.growthData.va_benefit end
function getBuyUserNum(a)if not g.mainData.actGrowthData.growthData.userNum then g.mainData.actGrowthData.growthData.userNum=0 end return g.mainData.actGrowthData.growthData.userNum end
function isBuy(a)if not g.mainData.actGrowthData.growthData then return false end return g.mainData.actGrowthData.growthData.is_buy==1 end
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_GROWTH_GET_NUM end
function parseData(a,b)g.mainData.actGrowthData.growthData.userNum=b g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_21]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_21)end
function receiveGold(a,b,c)local d=2 local e=function(d,e)a:onReceiveGold(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_GROWTH_RECEIVE_REWARD,e,{d,b},true)end
function onReceiveGold(a,b,c,d,e)g.mainData.actGrowthData.growthData.va_benefit[tostring(d)]=1 if e then e()end sendNotification(g.netConst.CS_ACTIVITY_GROWTH_RECEIVE_REWARD,d)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_21]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_21)end
function essentialData(a)return{g.mainData.actGrowthData}end
if not _patchedDeepAudit3V1_scripts_game_modules_activity_actAllWelfare_ActAllWelfareProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_actAllWelfare_ActAllWelfareProxy_lua=true local b=onReceiveGold function onReceiveGold(a,c,d,e,f)if c=="err"or c=="fail"or c==false or(type(c)=="table"and(c.err=="err"or c.err=="fail"))then return end return b(a,c,d,e,f)end end end end,true)
_R("game/modules/activity/actArenaRank/ActivityArenaRankPanel",function(...) module(...,_SU"BaseUI",_PS)
ActivityArenaRankCell=_RM"activity.actArenaRank.cell.ActivityArenaRankCell"
ActivityArenaRankProxy=_RM"activity.actArenaRank.ActivityArenaRankProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityArenaRankProxy:ins()
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_ARENA_RANK,function()
a:dataReady()
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ARENA_RANK)
a.arenaData=a.proxy:getNetData()
a.myRankNum=g.mainData.arenaData.position
local b=a.db:getAllIds()
a.maxNum=#b
a.proxy:resetRpState()
a:initLayout()
a.dateTab={}
a:resetListData()
end
function resetListData(a)
a.dateTab={}
for b=1,a.maxNum do
local c=a.db:getRowById(b)
c.fn=function()a:resetListData()end
a.dateTab[b]=c
end
a._listViewAdapter:resetData(a.dateTab)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_arenaRank")
a:addChild(a.panel)
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ActivityArenaRankCell,166,0,1,170,0)
a.label_convertTime=a.panel:getUIByName("Label_time")
a.label_myRanknum=a.panel:getUIByName("Label_myRanknum")
a.label_goalRanknum=a.panel:getUIByName("Label_goalRanknum")
a.label_times=a.panel:getUIByName("Label_factor")
a.label_times:setText(string.format(lang("translate_1304"),tonumber(g.mainData.userdata.currentConfig.arena_reward_factor)/10000 or 0))
a.label_myRanknum:setText(a.myRankNum)
g.util.addLabelStroke(a.panel:getUIByName("Label_shuoming"),ccc3(104,13,0))
g.util.addLabelStroke(a.panel:getUIByName("Label_introduction"),ccc3(104,13,0))
g.util.addLabelStroke(a.label_times,ccc3(104,13,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initTimer()
a:setPositionReward()
end
function initTimer(a)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_convertTime,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a.db.endTime-g.timeManager:getServerTime())
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",2120)
function setPositionReward(a)
local b=string.format("rank%s",a.proxy:getCurDay()or 1)
local c=a.db:getRowById(a.maxNum)[b]
local d=c[2]
local e=a.maxNum
local f=a.maxNum
local g=50
local h=true
if a.myRankNum>d then
a.label_myRanknum:setText(lang("rebel_16"))
elseif a.myRankNum==1 then
e=1
f=1
h=false
else
for i=a.maxNum,1,-1 do
if a.myRankNum<=a.db:getRowById(i)[b][2]and a.myRankNum>a.db:getRowById(i-1)[b][1]then
f=i-1
e=i
if a.myRankNum==a.db:getRowById(i)[b][2]then
h=false
end
break
end
end
end
a.label_goalRanknum:setText(a.db:getRowById(f)[b][2])
a:createRewardIcon(e,g,h)
a:createRewardIcon(f,g-30)
end
function createRewardIcon(a,b,c,d)
local e=a.db:getRowById(b).rank_daily_reward or{}
local f=380
for h,i in pairs(e)do
local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_6,false)
j:setBgVisible(false)
j:setAnchorPoint(CCPoint(0,0.5))
j:setScale(0.8)
j:setPosition(ccp(f,c))
a.label_myRanknum:getParent():addChild(j)
local k=Label:create()
k:setAnchorPoint(CCPoint(0,0.5))
k:setFontSize(22)
k:setColor(ccc3(255,255,255))
k:setPosition(ccp(f+35,c))
a.label_myRanknum:getParent():addChild(k)
if d then
k:setText(0)
else
k:setText(i[3])
end
f=f+110
end
end
function resetItem(a)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_ARENA_RANK,function()
if a._listViewAdapter then
a._listViewAdapter:selectedIndex(1)
end
end)
end
function createTabEvent(a)
local b={}
b["Button_goto"]=
function()
g.linkTargetManager:linkById(5,nil,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
b["Button_ranklist"]=
function()
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,g.ranklistConst.ARENA})
g.moduleManager.close(g.panelNameConst.activityPanel)
end
return b
end
function createTabSound(a)
local b={}
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ranklist"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239,"dispose",3552) end)
_R("game/modules/activity/actArenaRank/ActivityArenaRankProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1011)
function getNetData(a)return g.mainData.activityData:getActArenaRankData()end
function resetRpState(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_52]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_52)
end
function getCurDay(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ARENA_RANK)then return nil end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ARENA_RANK)
if not b then return nil end
local c=b.startTime
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=g.timeManager:getServerTime()
local f=e-d
local h=math.ceil(f/(86400))
local i=g.timeUtil:getDateByTime(e)
a._day_index=h
if e>g.timeUtil:getTimeByDate({year=i.year,month=i.month,day=i.day,hour="22"})then
a._day_index=a._day_index+1
end
return a._day_index
end end)
_R("game/modules/activity/actArenaRank/cell/ActivityArenaRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityArenaRankProxy=_RM"activity.actArenaRank.ActivityArenaRankProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActivityArenaRankProxy:ins()
a:initlayout()
end
function removeRes(a)
g.assetManager:removeRes("common/xingyun_xingTX")
g.assetManager:removeRes("common/xingyun_xingTX")
end
function initlayout(a)
a.items={}
g.assetManager:loadRes("common/xingyun_xingTX")
g.assetManager:loadRes("common/xingyun_xingTX")
a.panel=g.baseJsonUI:new("UI_activity_arenaRanklist")
a:addChild(a.panel)
a.label_num=a.panel:getUIByName("Label_day")
a.image_specify=a.panel:getUIByName("Image_specify")
a.tx=g.uiEffectUtil:playArmature("xingyun_xingTX","xingyun_xingTX",ccp(0,0),1,a.image_specify)
a.tx:setScale(0.8)
end
function setData(a,b)
super.setData(a,b)
local c=string.format("rank%s",a.proxy:getCurDay()or 1)
a.id=b["id"]or 1
a.rank_lv=b[c]or{}
a.is_specify=b["is_specify"]or 0
a.reward=b["rank_daily_reward"]or{}
a.fn=b["fn"]
a:closeItems()
if a.rank_lv[1]and a.rank_lv[2]then
local d=0
if a.rank_lv[1]==a.rank_lv[2]then
d=a.rank_lv[1]
else
d=a.rank_lv[1].."~"..a.rank_lv[2]
end
a.label_num:setText(lang("ui_71")..d..lang("ui_142"))
end
if a.is_specify==1 then
a.image_specify:setVisible(true)
else
a.image_specify:setVisible(false)
end
a:createIcon(a.reward)
end
function createIcon(a,b)
if not b or type(b)~="table"then b={}end
for c=1,#b do
local d=g.priceIconFactory:createIconByTable(b[c],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if d then
a:addChild(d)
local e=60+(120*(c-1))
d:setPosition(ccp(e,13))
a.items[c]=d
end
end
end
_B(_M,"closeItems",4346)
function dispose(a)
a.proxy=nil
a:closeItems()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activity/actBagua/ActBaguaBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
_B(_M,"ctor",3262)
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_bagua_4")
a:addWidget(a._panel)
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100,27)
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#a._data>4 then
a._listViewWithBaseCellAdapter:resetData(a._data)
else
a:_setItemContainerData(a._data)
a._listViewWithBaseCellAdapter:resetData({})
end
end
_B(_M,"_setItemContainerData",7517,"_initItemContainer",2289)
function getName(a)return g.panelNameConst.actBaguaBoxRewardPanel end
function dispose(a)
a._listViewWithBaseCellAdapter:dispose()
a._listViewWithBaseCellAdapter=nil
super.dispose(a)
end end)
_R("game/modules/activity/actBagua/ActBaguaPanel",function(...) TaskNote=_RC"TaskNote"ActBaguaProxy=_RM"activity.actBagua.ActBaguaProxy"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)super.ctor(a)a.currentIndex=0 a.stage_info=nil a.state_str=nil for d=1,8 do a["icon"..d]=nil end a.proxy=ActBaguaProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"loadRes",2,"removeRes",2)
function dataReady(a)a:loadRes()a:initlayout()a:addNoter()a:initLihui()a:refreshUI()a:taskUpdate()a:panelReady()end
function initlayout(a)a.layout=g.baseJsonUI:new"UI_activity_bagua_1"a:addWidget(a.layout)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())a.panel_zhugeliang=a.layout:getUIByName"Panel_zhugeliang"a.label_time=a.layout:getUIByName"Label_time"a.label_tips=a.layout:getUIByName"Label_tips"a.progressBar=a.layout:getUIByName"ProgressBar_7"a.Image_zhizhen=a.layout:getUIByName"Image_zhizhen"a.Image_zhizhen:setRotation(180)g.util.addLabelStroke(a.label_time,ccc3(0x67,0x12,0x0b))g.util.addLabelStroke(a.label_time,ccc3(0x89,0x16,0x00))end
function initLihui(a,b)local c=1498 a.spine=g.spineSpriteManager:getLihuiSprite(c)a.panel_zhugeliang:addChild(a.spine)a.spine:setBgVisible(true)a.spine:setPosition(ccp(0,0))a.spine:setScale(1)a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)end
function refreshUI(a)a:initPeriodTimer()a:setUIVisible()a:initWheel()end
function taskUpdate(a)local b=a.proxy:getActStageInfo()if b.stage~=g.actBaguaConst.ACT_BAGUA_FIRST_STAGE then return end local c=g.mainData.dayTaskData:getScore()local d=a.proxy:getDbData()[1].point local e=d[#d]a.progressBar:setPercent(c/e*100)for f,h in ipairs(d)do local i=a.layout:getUIByName("Label_box"..f)g.util.addLabelStroke(i,ccc3(0x2e,0x0a,0x07))i:setText(h)end local j=g.mainData.actBaguaData:getDbData()[1].reward for k=1,#j do a.layout:getUIByName("Button_box"..k):setTouchEnabled(true)a.layout:getUIByName("Button_box"..k):loadTextureNormal(g.resPathConst.PublicSource.."box/public_box_"..k.."_close.png")if g.mainData.actBaguaData:checkBoxCanReceivedByIndex(k)and(not g.mainData.actBaguaData:checkBoxHasReceivedByIndex(k))then a.layout:getUIByName("Button_box"..k):setTouchEnabled(true)a.layout:getUIByName("Button_box"..k):loadTextureNormal(g.resPathConst.PublicSource.."box/public_box_"..k.."_full.png")elseif g.mainData.actBaguaData:checkBoxCanReceivedByIndex(k)and g.mainData.actBaguaData:checkBoxHasReceivedByIndex(k)then a.layout:getUIByName("Button_box"..k):setTouchEnabled(true)a.layout:getUIByName("Button_box"..k):loadTextureNormal(g.resPathConst.PublicSource.."box/public_box_"..k.."_open.png")end end end
function initWheel(a)for b=1,8 do if a["icon"..b]then a["icon"..b]:removeFromParentAndCleanup(true)a["icon"..b]=nil end end local c=a.proxy:getDbData()[1]local d=c.maxround local e=a.proxy:getInfo()for f,h in ipairs(a.proxy:getWheelReward())do local i=a.layout:getUIByName(string.format("Panel_icon%d",f))a["icon"..f]=g.priceIconFactory:createIconById(h[1],h[2],h[3],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)i:addChild(a["icon"..f])local j=a.layout:getUIByName(string.format("Image_get%d",f))if e.stage_two.wheel_data[tostring(f)]then j:setVisible(true)else j:setVisible(false)end if e.stage_two.curr_round>d then j:setVisible(true)end end end
function setUIVisible(a)local b=g.mainData.actBaguaData:getDbData()[1].reward local c=a.proxy:getActStageInfo()if c.stage==g.actBaguaConst.ACT_BAGUA_FIRST_STAGE then a.label_tips:setVisible(true)a.layout:getUIByName"Button_draw":setVisible(false)a.progressBar:setVisible(true)for d=1,#b do a.layout:getUIByName("Button_box"..d):setVisible(true)end elseif c.stage==g.actBaguaConst.ACT_BAGUA_SECOND_STAGE then a.label_tips:setVisible(false)a.layout:getUIByName"Button_draw":setVisible(true)a.progressBar:setVisible(false)for e=1,#b do a.layout:getUIByName("Button_box"..e):setVisible(false)end end end
function judgeStage(a)if not g.mainData.actBaguaData:actBaguaIsOpen()then return end local b=a.proxy:getActStageInfo()if b.stage==g.actBaguaConst.ACT_BAGUA_FIRST_STAGE then return end a.proxy:checkDataAvialable(function()a:refreshUI()end)end
function initPeriodTimer(a)if not g.mainData.actBaguaData:actBaguaIsOpen()then return end local b=a.proxy:getActStageInfo()if b.stage==g.actBaguaConst.ACT_BAGUA_FIRST_STAGE then a.state_str=lang"translate_3077"elseif b.stage==g.actBaguaConst.ACT_BAGUA_SECOND_STAGE then a.state_str=lang"translate_3078"end local c=b.left_time or 0 a.label_time:setText(a.state_str..g.timeUtil:getDayTimeStringBySecond(c,true))a:removeTimePeriod()a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a._timeLblAdapterPeriod:regInfo(a.label_time,a._lessTimerChangeFuncStage,a,a._lessTimerCompleteStage,a)a._timeLblAdapterPeriod:setLessTime(c)end
_B(_M,"_lessTimerChangeFuncStage",2314)
function _lessTimerCompleteStage(a)a:initPeriodTimer()a:judgeStage()end
_B(_M,"removeTimePeriod",2122,"createUpdataBright",4516)
function createScrollAction(a,b,c,d)local e=360+180+(c-a.currentIndex+8)%8*45 local f=CCArray:create()f:addObject(CCEaseIn:create(CCRotateBy:create(d,360),2))f:addObject(CCRotateBy:create(d/2,e))f:addObject(CCEaseBackOut:create(CCRotateBy:create(d,180)))f:addObject(CCCallFunc:create(b))return CCSequence:create(f)end
function scroll(a,b,c)local d=a.layout:getUIByName(string.format("Image_%d",b))local e=a.layout:getUIByName(string.format("Image_%d",(a.currentIndex+1)))e:setVisible(false)b=b-1 a.currentIndex=b a.isScrolling=false d:setVisible(false)a.Image_zhizhen:stopAllActions()a.Image_zhizhen:setRotation((b%8)*45)if c then c()end if true then return end end
function draw(a)if a.isScrolling then return end if not g.mainData.actBaguaData:actBaguaIsOpen()then g.alertSuspend:showAlert(lang"translate_2430")return end local b=a.proxy:getDbData()[1]local c=b.maxround local d=a.proxy:getInfo()if d.stage_two and d.stage_two.curr_round and d.stage_two.curr_round>c then g.alertSuspend:showAlert(lang"translate_3329")return end local e=a.proxy:getDbData()[1].cost_2[1][3]local f=a.proxy:getExchangeItemsNum()local h=g.priceIconFactory:getNameByTable(a.proxy:getDbData()[1].cost_2[1])if f<e then g.alertSuspend:showAlert(string.format(lang"translate_3079",h))return end a.proxy:wheelBagua(function(...)a:scroll(g.mainData.actBaguaData.pos_id,function()g.rewardManager:addRewardsByFixTb(g.mainData.actBaguaData.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.mainData.actBaguaData.reward)a:refreshUI()end)end)end
function getReward(a,b)local c=g.mainData.actBaguaData:getDbData()[1].reward[b]local d={}table.insert(d,c)if not g.mainData.actBaguaData:checkBoxCanReceivedByIndex(b)then g.moduleManager.open(g.panelNameConst.actBaguaBoxRewardPanel,d)return end if g.mainData.actBaguaData:checkBoxHasReceivedByIndex(b)then g.moduleManager.open(g.panelNameConst.actBaguaBoxRewardPanel,d)return end a.proxy:receiveBoxRewardByIndex(b,function(...)a:taskUpdate()end)end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK local c=g.mainData.actBaguaData:getDbData()[1].reward for d=1,#c do b["Button_box"..d]=g.soundConst.SOUND_UI_NORMAL_CLICK end b.Button_draw=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_more=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_more_0=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b.Button_exit=function()a:close()end local c=g.mainData.actBaguaData:getDbData()[1].reward for d=1,#c do b["Button_box"..d]=function()a:getReward(d)end end b.Button_draw=function()a:draw()end b.Button_more=function()g.moduleManager.open(g.panelNameConst.introductionPanel,86)end b.Button_more_0=function()g.moduleManager.open(g.panelNameConst.actBaguaRewardPanel)end return b end
function zeroRefresh(a)a:refreshUI()a:taskUpdate()end
function addNoter(a)if not hasNotification(TaskNote.TASK_UPDATE_NOTE,a)then regNotification(TaskNote.TASK_UPDATE_NOTE,a.taskUpdate,a)end if not hasNotification(g.actBaguaConst.ACT_BAGUA_ZERO_REFRESH,a)then regNotification(g.actBaguaConst.ACT_BAGUA_ZERO_REFRESH,a.zeroRefresh,a)end end
function removeNoter(a)removeNotification(TaskNote.TASK_UPDATE_NOTE,a)removeNotification(g.actBaguaConst.ACT_BAGUA_ZERO_REFRESH,a)end
function getName(a)return g.panelNameConst.actBaguaPanel end
_B(_M,"_clearSpine",4269)
function dispose(a)a:removeTimePeriod()a:removeNoter()a:removeRes()a:_clearSpine()super.dispose(a)end
if not _patchedDeepAudit3V1_scripts_game_modules_activity_actBagua_ActBaguaPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_actBagua_ActBaguaPanel_lua=true pcall(function()if ActBaguaProxy and not ActBaguaProxy._patchedAudit3Bagua then ActBaguaProxy._patchedAudit3Bagua=true local a=ActBaguaProxy.wheelBagua function ActBaguaProxy.wheelBagua(a,b,c)g.network:sendMsg(g.netConst.CS_BAGUA_WHEEL,function(d,e)if d=="sub item fail"then g.alertSuspend:showAlert(lang"translate_3084")if c then c()end return elseif d=="not in correct time"then g.alertSuspend:showAlert(lang"translate_3085")if c then c()end return elseif d=="bag full"then g.alertSuspend:showAlert(lang"translate_3086")if c then c()end return elseif d=="money not enough"then local f=g.priceIconFactory:getNameByTable(a:getDbData()[1].cost_2[1])g.alertSuspend:showAlert(string.format(lang"translate_3079",f))if c then c()end return elseif type(d)~="table"or not d.pos_id then if c then c()end return end g.mainData.actBaguaData.pos_id=d.pos_id local h=d.pos_id local i=a:getInfo()local j=a:getCurrentRound()local k=a:getDbData()[1]local l=k["round"..j][h]g.mainData.actBaguaData.reward={l}local m=k.cost_2[1][3]local n=i.stage_two local o={exchange_items=n.exchange_items-m,curr_round=i.stage_two.curr_round,wheel_data={}}local p=true for q,r in pairs(n.wheel_data)do local s=(tonumber(q)==tonumber(h))and true or r o.wheel_data[q]=s if s==false then p=false end end if p then for t,u in pairs(n.wheel_data)do o.wheel_data[t]=false end o.curr_round=o.curr_round+1 end i.stage_two=o i.flag_for_client=(not i.flag_for_client)and true or false a:setInfo(i)if b then b()end end,{})end end end)function draw(a)if a.isScrolling then return end if not g.mainData.actBaguaData:actBaguaIsOpen()then g.alertSuspend:showAlert(lang"translate_2430")return end local b=a.proxy:getDbData()[1]local c=b.maxround local d=a.proxy:getInfo()if d.stage_two and d.stage_two.curr_round and d.stage_two.curr_round>c then g.alertSuspend:showAlert(lang"translate_3329")return end local e=b.cost_2[1][3]local f=a.proxy:getExchangeItemsNum()local h=g.priceIconFactory:getNameByTable(b.cost_2[1])if f<e then g.alertSuspend:showAlert(string.format(lang"translate_3079",h))return end a.isScrolling=true a.proxy:wheelBagua(function(...)a:scroll(g.mainData.actBaguaData.pos_id,function()g.rewardManager:addRewardsByFixTb(g.mainData.actBaguaData.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.mainData.actBaguaData.reward)a:refreshUI()end)end,function()a.isScrolling=false end)end end end)
_R("game/modules/activity/actBagua/ActBaguaProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actBaguaData}end
function _moduleRequestMethodName(a)return g.netConst.CS_BAGUA_GETINFO end
function parseData(a,b)g.mainData.actBaguaData:parseData(b)end
function getDbData(a)return g.mainData.actBaguaData:getDbData()end
function getActStartTime(a)return g.mainData.actBaguaData:getActStartTime()end
function getActEndTime(a)return g.mainData.actBaguaData:getActEndTime()end
function getActStageInfo(a)return g.mainData.actBaguaData:getActStageInfo()end
function getInfo(a)return g.mainData.actBaguaData:getInfo()end
function setInfo(a,b)g.mainData.actBaguaData:setInfo(b)end
function getCurrentRound(a)
local b=a:getDbData()[1]
local c=b.maxround
local d=a:getInfo()
local e=d.stage_two.curr_round
return math.min(e,c)
end
function getWheelReward(a)
local b=a:getCurrentRound()
local c=a:getDbData()[1]
local d=a:getActStageInfo()
if d.stage==g.actBaguaConst.ACT_BAGUA_FIRST_STAGE then
return c.round1
elseif d.stage==g.actBaguaConst.ACT_BAGUA_SECOND_STAGE then
return c["round"..b]
end
end
function receiveBoxRewardByIndex(a,b,c)
g.network:sendMsg(g.netConst.CS_BAGUA_RECEIVE_BOX_REWARD,function(d,e)
if d=="activity not open"then
g.alertSuspend:showAlert(lang("translate_2732"))
return
end
if d=="box received"then
g.alertSuspend:showAlert(lang("translate_3080"))
return
end
if d=="not in correct time"then
g.alertSuspend:showAlert(lang("translate_3081"))
return
end
if d=="activity point not enough"then
g.alertSuspend:showAlert(lang("translate_3082"))
return
end
if d=="box received"then
g.alertSuspend:showAlert(lang("translate_3083"))
return
end
if d=="ok"then
local f=a:getDbData()[1].reward
local h={}
table.insert(h,f[b])
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
local i=a:getInfo()
local j=i.stage_one
local k={}
k.activity_point=j.activity_point
k.box_data={}
for l,m in pairs(j.box_data)do
local n=m
if tonumber(l)==tonumber(b)then
n=true
end
k.box_data[l]=n
end
i.stage_one=k
i.flag_for_client=(not i.flag_for_client)and true or false
a:setInfo(i)
if c then
c()
end
end
end,{b})
end
function wheelBagua(a,b)
g.network:sendMsg(g.netConst.CS_BAGUA_WHEEL,function(c,d)
if c=="sub item fail"then
g.alertSuspend:showAlert(lang("translate_3084"))
return
end
if c=="not in correct time"then
g.alertSuspend:showAlert(lang("translate_3085"))
return
end
if c=="bag full"then
g.alertSuspend:showAlert(lang("translate_3086"))
return
end
if c=="money not enough"then
local e=g.priceIconFactory:getNameByTable(a:getDbData()[1].cost_2[1])
g.alertSuspend:showAlert(string.format(lang("translate_3079"),e))
return
end
if c.pos_id then
g.mainData.actBaguaData.pos_id=c.pos_id
local f=c.pos_id
local h=a:getInfo()
local i=a:getCurrentRound()
local j=a:getDbData()[1]
local k=j["round"..i][f]
local l={}
table.insert(l,k)
g.mainData.actBaguaData.reward=l
local m=a:getDbData()[1].cost_2[1][3]
local n=h.stage_two
local o={}
o.exchange_items=n.exchange_items-m
o.curr_round=h.stage_two.curr_round
o.wheel_data={}
local p=true
for q,r in pairs(n.wheel_data)do
local s=r
if tonumber(q)==tonumber(f)then
s=true
end
o.wheel_data[q]=s
if s==false then
p=false
end
end
if p==true then
for t,u in pairs(n.wheel_data)do
o.wheel_data[t]=false
end
o.curr_round=o.curr_round+1
end
h.stage_two=o
h.flag_for_client=(not h.flag_for_client)and true or false
a:setInfo(h)
if b then
b()
end
end
end,{})
end
function getExchangeItemsNum(a)return g.mainData.actBaguaData:getExchangeItemsNum()end
function getRewardList(a)
local b={}
local c=a:getDbData()[1]
local d=c.maxround
for e=1,d do
table.insert(b,{round=e,reward_data=c["round"..e]})
end
return b
end end)
_R("game/modules/activity/actBagua/ActBaguaRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListItem=_RM"reward.cell.RewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",980)
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.Label_round:setText(string.format(lang("translate_1463"),b.round))
a._listViewAdapter:resetData(b.reward_data)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_bagua_3")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_reward")
a.Label_round=a.panel:getUIByName("Label_round")
a:initListView()
end
_B(_M,"initListView",3778,"dispose",2062) end)
_R("game/modules/activity/actBagua/ActBaguaRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListItem=_RM"activity.actBagua.ActBaguaRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActBaguaProxy=_RM"activity.actBagua.ActBaguaProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=ActBaguaProxy:ins()
a:setOutSideClose(true)
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_bagua_2")
a:addWidget(a.panel)
a.ListView_list=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ListItem,140,5,1,140,0)
a._listViewAdapter:resetData(a.proxy:getRewardList())
end
function getName(a)return g.panelNameConst.actBaguaRewardPanel end
_B(_M,"dispose",1878) end)
_R("game/modules/activity/actBinding/ActivityBindingItem",function(...) module(...,_SU"BaseUI",_PS)
ActivityBindingProxy=_RM"activity.actBinding.ActivityBindingProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActtivityRewardtemCell=_RM"activity.actBinding.components.ActtivityRewardtemCell"
_B(_M,"createInstance",239)
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityBindingProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dataReady",155)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_binding")
a:addChild(a.panel)
a.panel_code=a.panel:getUIByName("Panel_code")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des=a.panel:getUIByName("Label_des")
a.listview=a.panel:getUIByName("ListView_reward")
a.bt_code=a.panel:getUIByName("Button_code")
a.bt_receive=a.panel:getUIByName("Button_receive")
a.bt_binding=a.panel:getUIByName("Button_binding")
a.img_phoneBg=a.panel:getUIByName("Image_phone_bg")
a.img_codeBg=a.panel:getUIByName("Image_code_bg")
g.util.addLabelStroke(a.lb_title,ccc3(0x9d,0x42,0x0))
a.bt_code:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.bt_receive:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.bt_binding:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a:_initListView()
a:_initEditBoxPhone()
a:_initEditBoxCode()
a:_initPic()
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_setStatus()
end
_B(_M,"setListViewPos",5662)
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ActtivityRewardtemCell,100,10,1,100,0)
a.listviewPosX=a.listview:getPositionX()
a:setListViewPos(a.proxy:getRewardData())
a._listViewAdapter:resetData(a.proxy:getRewardData())
end
function _initPic(a)
a:clearPic()
if a.heroArmature==nil then
a.heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(1500)
a.heroArmature:setBgVisible(false)
a.panel_spine:addChild(a.heroArmature)
end
end
_B(_M,"clearPic",3199)
function _initEditBoxPhone(a)
local b=CCSize(320,40)
local c=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a._initBoxPhone=CCEditBox:create(b,CCScale9Sprite:create(c))
a._initBoxPhone:setPlaceHolder(lang("activity_binding_input_iphone_num"))
a._initBoxPhone:setFontSize(24)
a._initBoxPhone:setPlaceholderFontColor(ccc3(0x6b,0x61,0x4f))
a._initBoxPhone:setFontColor(ccc3(0xff,0xf8,0xd0))
a._initBoxPhone:setInputMode(kEditBoxInputModePhoneNumber)
a._initBoxPhone:setReturnType(kKeyboardReturnTypeDefault)
a._initBoxPhone:setMaxLength(a.proxy.PHONEINPUTMAXNUM)
a._initBoxPhone:setTouchPriority(-128)
a.img_phoneBg:addNode(a._initBoxPhone,2)
end
function _initEditBoxCode(a)
local b=CCSize(160,40)
local c=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a._initBoxCode=CCEditBox:create(b,CCScale9Sprite:create(c))
a._initBoxCode:setPlaceHolder(lang("activity_binding_input_code"))
a._initBoxCode:setFontSize(24)
a._initBoxCode:setPlaceholderFontColor(ccc3(0x6b,0x61,0x4f))
a._initBoxCode:setFontColor(ccc3(0xff,0xf8,0xd0))
a._initBoxCode:setInputMode(kEditBoxInputModePhoneNumber)
a._initBoxCode:setReturnType(kKeyboardReturnTypeDefault)
a._initBoxCode:setTouchPriority(-128)
a.img_codeBg:addNode(a._initBoxCode,2)
end
function createEventTable(a)
local b={}
b["Button_code"]=function()a:sendCode()end
b["Button_receive"]=function()a:getReward()end
b["Button_binding"]=function()a:getBinding()end
return b
end
function createTabSound(a)
local b={}
b["Button_code"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_binding"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_receive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _setStatus(a)
if a.proxy:isBinding()==true then
a.panel_code:setVisible(false)
a._initBoxCode:setEnabled(false)
a._initBoxCode:setVisible(false)
a._initBoxPhone:setEnabled(false)
a._initBoxPhone:setVisible(false)
a.lb_des:setVisible(true)
a.bt_receive:setVisible(true)
a.bt_binding:setVisible(false)
if a.proxy:isGetReward()==true then
a.bt_receive:setTouchEnabled(false)
g.util:shader(a.bt_receive,1,false)
else
a.bt_receive:setTouchEnabled(true)
g.util:shader(a.bt_receive,0,false)
end
else
a.panel_code:setVisible(true)
a._initBoxCode:setEnabled(true)
a._initBoxCode:setVisible(true)
a._initBoxPhone:setEnabled(true)
a._initBoxPhone:setVisible(true)
a.lb_des:setVisible(false)
a.bt_receive:setVisible(false)
a.bt_binding:setVisible(true)
end
end
function sendCode(a)
local b=a._initBoxPhone:getText()
local c=function()
a:_setStatus()
end
if a.proxy:checkPhone(b)then
a.proxy:sendCoding(b,c)
end
end
function getBinding(a)
local b=function()
a:_setStatus()
end
a.proxy:getBinding(a._initBoxPhone:getText(),a._initBoxCode:getText(),b)
end
function getReward(a)
local b=function()
a:_setStatus()
end
a.proxy:getBindingReward(b)
end
function dispose(a)
a.proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
a:clearPic()
super.dispose(a)
end end)
_R("game/modules/activity/actBinding/ActivityBindingProxy",function(...) module(...,_SC"BaseProxy",_PS)
PHONEINPUTMAXNUM=11
CODEINPUTMAXNUM=nil
isSendingCode=nil
time=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)a.isSendingCode=false super.ctor(a)end
function essentialData(a)return{g.mainData.actBindingData}end
function getRewardData(a)
return g.databaseManager.actBindingReader:getRowById(1).binding_reward
end
function isBinding(a)return g.mainData.actBindingData.phoneBinding==1 end
function isGetReward(a)return g.mainData.actBindingData.isGetReward==1 end
function checkPhone(a,b)
if not b or string.len(b)<=0 then
g.alertSuspend:showAlert(lang("activity_binding_input_num"))
return false
end
if tonumber(b)and string.len(tonumber(b))==PHONEINPUTMAXNUM then
return true
else
g.alertSuspend:showAlert(lang("activity_binding_input_right_num"))
return false
end
end
function getBindingTime(a)
return g.databaseManager.actBindingReader:getRowById(1).binding_time
end
function sendCoding(a,b,c)
if a.isSendingCode==false then
local d=function(b)
if b==1 then
g.alertSuspend:showAlert(lang("activity_binding_code_send"))
elseif b==0 then
g.alertSuspend:showAlert(lang("activity_binding_code_fail"))
elseif b==2 then
g.alertSuspend:showAlert(lang("activity_binding_has"))
elseif b==3 then
g.mainData.actBindingData.phoneBinding=1
c()
end
a.isSendingCode=true
a:_initCdTimer()
end
a:getBindCode(b,d)
else
local e=a.time-g.timeManager:getServerTime()
g.alertSuspend:showAlert(string.format(lang("activity_binding_is_sending"),e))
end
end
function getBinding(a,b,c,d)
if not a:checkPhone(b)then return end
if not c or string.len(c)<=0 then
g.alertSuspend:showAlert(lang("activity_binding_input_code_please"))
return
end
local e=function(a)
if a==1 then
g.mainData.actBindingData.phoneBinding=1
d()
elseif a==0 then
g.alertSuspend:showAlert(lang("activity_binding_code_wrong"))
elseif a==2 then
g.mainData.actBindingData.phoneBinding=1
d()
g.alertSuspend:showAlert(lang("activity_binding_is_binding"))
end
end
a:bindPhone(b,c,e)
end
function getBindingReward(a,b)
if a:isGetReward()==false then
local c=function()
g.mainData.actBindingData.isGetReward=1
b()
g.rewardManager:addRewardsByFixTb(a:getRewardData(),false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a:getRewardData())
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end
a:receiveReward(c)
else
g.alertSuspend:showAlert(lang("activity_binding_reward"))
end
end
function _initCdTimer(a)
a:_removeCdTimer()
a.time=g.timeManager:getServerTime()+a:getBindingTime()
a._cd_timer=g.timerManager:addTimer(a:getBindingTime(),nil,function()a:cdTimeFinished()end,1,nil,nil,0)
end
function cdTimeFinished(a)
print("time end")
a.isSendingCode=false
a.time=nil
a:_removeCdTimer()
end
_B(_M,"_removeCdTimer",2561)
function getBindCode(a,b,c)
g.network:sendMsg(a:getBindCodeMethodName(),function(b,d)a:onGetBindCode(b,d,c)end,{b})
end
_B(_M,"onGetBindCode",2189)
function getBindCodeMethodName(a)return g.netConst.CS_ACTIVITY_BINDING_GETBINDCODE end
function bindPhone(a,b,c,d)
g.network:sendMsg(a:bindPhoneMethodName(),function(b,c)a:onBindPhone(b,c,d)end,{b,c})
end
_B(_M,"onBindPhone",2189)
function bindPhoneMethodName(a)return g.netConst.CS_ACTIVITY_BINDING_BINDPHONE end
function receiveReward(a,b)
g.network:sendMsg(a:receiveRewardMethodName(),function(c,d)a:onReceiveReward(c,d,b)end,{})
end
_B(_M,"onReceiveReward",2330)
function receiveRewardMethodName(a)return g.netConst.CS_ACTIVITY_BINDING_RECEIVEREWARD end end)
_R("game/modules/activity/actBinding/components/ActtivityRewardtemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506,"createIcon",6117) end)
_R("game/modules/activity/actBingo/ActBingoCell",function(...) module(...,_SU"BaseUI",_PS)
ActBingoProxy=_RM"activity.actBingo.ActBingoProxy"
_B(_M,"ctor",1406,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_bingo_4")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.shade=a.panel:getUIByName("Image_diblack")
a.panel:getUIByName("Image_dikuang1"):setZOrder(-2)
a.panel=a.panel:getUIByName("Panel_21")
a.star=a.panel:getUIByName("Image_ditu")
a.starNum=a.panel:getUIByName("Label_neednum")
a.starNum:setZOrder(5)
a.light=a.panel:getUIByName("Image_dikuang2")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
a.index=c
a.data=b
local d=g.mainData.actBingoData:getBingoState(a.data.id)
a.light:setVisible(d==3)
a.starNum:setVisible(d~=3)
a.shade:setVisible(d~=3)
a.panel:setTouchEnabled(d~=3)
local e=2
if d==1 then
e=-1
end
a.shade:setZOrder(e)
local f=g.databaseManager.priceIconReader:getRowById(a.data.reward[1])
a.star:loadTexture(string.format("gameImage/%s.png",f.pic_big))
local h=g.priceIconFactory:getValueByType(a.data.reward[1])or 0
a.starNum:setText(string.format("%d/%d",h,a.data.reward[3]))
end
function createTabSound(a)
local b={}
b["Panel_21"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Panel_21"]=function(...)
if g.mainData.actBingoData:getBingoState(a.data.id)==2 then
return g.alertSuspend:showAlert(lang("translate_2935"))
end
a.proxy:sendClickGrid(a.data)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actBingo/ActBingoPanel",function(...) module(...,_SU"BasePanel",_PS)ActBingoProxy=_RM"activity.actBingo.ActBingoProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ActBingoTaskCell=_RM"activity.actBingo.ActBingoTaskCell"ActBingoCell=_RM"activity.actBingo.ActBingoCell"ActBingoRewardCell=_RM"activity.actBingo.ActBingoRewardCell"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
function ctor(a,b,c)super.ctor(a)g.mainData.actBingoData:resetState()a.proxy=ActBingoProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"loadRes",2,"removeRes",2)
function dataReady(a)a:loadRes()a:initData()a:initlayout()a:setListView()a:initTimer()a:addNoter()a:refreshUI()end
function initData(a)a.bingoCellList={}a.rewardCellList={}a.dataInfoArray=g.mainData.actBingoData:getWheelReward()a.currentIndex=0 end
function initlayout(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{g.priceTypeConst.BINGO_STAR,g.priceTypeConst.BINGO_DOUBLESTAR}a:addChild(a._resourcesUI)a.layout=g.baseJsonUI:new"UI_activity_bingo_1"a:addWidget(a.layout)a.Label_time=a.layout:getUIByName"Label_time"g.util.addLabelStrokeHex(a.Label_time,"9a321e")a.Panel_bingo=a.layout:getUIByName"Panel_bingo"a.Panel_wheel=a.layout:getUIByName"Panel_wheel"a:switchBtn(2)a:initBingo()a:initWheel()a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())end
function initWheel(a)a.Image_zhizhen=a.layout:getUIByName"Image_zhizhen"a.Label_1s=a.layout:getUIByName"Label_1s"a.Label_10s=a.layout:getUIByName"Label_10s"g.util.addLabelStrokeHex(a.Label_1s,"9a321e")g.util.addLabelStrokeHex(a.Label_10s,"9a321e")local b=function(a)AudioEngine.playEffectByID(2)g.moduleManager.open(g.panelNameConst.findBackOkPanel,{num=0,info=a})end for c,d in ipairs(a.dataInfoArray)do local e=a.layout:getUIByName(string.format("Panel_icon%d",c))local f=g.priceIconFactory:createIconById(d[1][1],d[1][2],d[1][3],g.priceTypeConst.TYPE_4)f:addTouchEventListener(function()b(d)end)f:setTouchEnabled(true)e:addChild(f)end end
function initBingo(a)for b=1,4 do for c=1,4 do local d=(b-1)*4+c local e=a.layout:getUIByName(string.format("Panel_%d",d))e:removeAllChildren()local f=e:getContentSize()local g=ActBingoCell:new()g:setAnchorPoint(ccp(.5,.5))g:setPosition(ccp(f.width/2,f.height/2))e:addChild(g)a.bingoCellList[d]=g end end for h=1,8 do local i=a.layout:getUIByName(string.format("Panel_item%d",h))i:removeAllChildren()local j=i:getContentSize()local k=ActBingoRewardCell:new()k:setAnchorPoint(ccp(.5,.5))k:setPosition(ccp(j.width/2,j.height/2))i:addChild(k)a.rewardCellList[h]=k end end
function setListView(a)a.ListView_task=a.layout:getUIByName"ListView_quest"a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()a._listViewTaskAdapter:regUI(a.ListView_task,ActBingoTaskCell,85,5,1,290,0)end
_B(_M,"initTimer",6154)
function _lessTimerChangeFunc(a,b)local c=lang"ui_1730"if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BINGO)then return c end return(c..g.timeUtil:getDayTimeStringBySecond(b))end
_B(_M,"_lessTimerComplete",168,"removeTime",2120)
function refreshUI(a)a._listViewTaskAdapter:resetData(a.proxy:getLocalDbData())local b=g.mainData.actBingoData:getBingoList()for c=1,4 do for d=1,4 do local e=(c-1)*4+d a.bingoCellList[e]:setData(b[c][d])end end local f=g.mainData.actBingoData:getBingoReward()for h=1,8 do a.rewardCellList[h]:setData(f[h],h)end end
function addNoter(a)regNotification(g.noteConst.NOTE_BINGO_REFRESH,a.refreshUI,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_BINGO_REFRESH,a)end
function upToTopLayer(a)a.proxy:updateTask()end
_B(_M,"createUpdataBright",4516,"createScrollAction",7096)
function scroll(a,b,c)local d=a.layout:getUIByName(string.format("Image_%d",b))local e=a.layout:getUIByName(string.format("Image_%d",(a.currentIndex+1)))e:setVisible(false)b=b-1 a.currentIndex=b a.isScrolling=false d:setVisible(true)a.Image_zhizhen:stopAllActions()a.Image_zhizhen:setRotation((b%10)*36)if c then c()end if true then return end end
function beginPlay(a,b)if a.isScrolling then return end local c=function()a.proxy:playDrawReward(b,function(c)local d={c.arrIds[1],c.arrIds[10]}a.nowGetReward=a.proxy:getAllRewards(c.arrIds,c.rewardIds)a:scroll(d[b],function()if a.nowGetReward then g.rewardManager:addRewardsByFixTb(a.nowGetReward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a.nowGetReward,closeCb=function()end})a.nowGetReward=nil end end)end)end g.festivalManager:updateRemoteCsv(c)end
function switchBtn(a,b)if a.isScrolling then return end a.Panel_bingo:setVisible(b==2)a.Panel_wheel:setVisible(b==1)end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_switch1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_switch2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_buy=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_buy_10=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_more=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b.Button_exit=function()a:close()end b.Button_switch1=function()a:switchBtn(1)end b.Button_switch2=function()a:switchBtn(2)end b.Button_buy=function()a:beginPlay(1)end b.Button_buy_10=function()a:beginPlay(2)end b.Button_more=function()g.moduleManager.open(g.panelNameConst.introductionPanel,94)end return b end
function getName(a)return g.panelNameConst.actBingoPanel end
_B(_M,"removeResourcesUI",2118,"removeListView",1065)
function dispose(a)a:removeTime()a:removeResourcesUI()a:removeNoter()a:removeListView()a:removeRes()super.dispose(a)end end)
_R("game/modules/activity/actBingo/ActBingoProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actBingoData}end
_B(_M,"_moduleRequestMethodName",2,"parseData",36)
function updateTask(a)
g.network:sendMsg(g.netConst.CS_BINGO_GET_TASK_INFO,function(b,c)
g.mainData.actBingoData:setTask(b.task)
sendNotification(g.noteConst.NOTE_BINGO_REFRESH)
a:updataRedPoint()
end,{})
end
function getDbData(a)return g.mainData.actBingoData:getData()end
function getLocalDbData(a)return g.mainData.actBingoData:getLocalDbData()end
function getActStageForTime(a)
local b=g.timeManager:getServerTime()
local c=g.mainData.actBingoData:getDbData().endTime
return c-b
end
function sendBingoReward(a,b,c)
if not g.mainData.actBingoData:isOpen()then
return
end
if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_BINGO_REC_REWARD,function(d,e)
if d=="ok"then
g.rewardManager:addRewardsByFixTb(b,false)
g.mainData.actBingoData:setBingoReward(c)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
sendNotification(g.noteConst.NOTE_BINGO_REFRESH)
a:updataRedPoint()
end
end,{tonumber(c)})
end
function sendTaskReward(a,b)
if not g.mainData.actBingoData:isOpen()then
return
end
if g.util:checkBagsFullByRewards(b.mission_reward)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_BINGO_REC_TASK_REWARD,function(c,d)
if c=="ok"then
g.rewardManager:addRewardsByFixTb(b.mission_reward,false)
g.mainData.actBingoData:setVaTask(b.id)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.mission_reward)
sendNotification(g.noteConst.NOTE_BINGO_REFRESH)
a:updataRedPoint()
end
end,{tonumber(b.id)})
end
function sendClickGrid(a,b)
if not g.mainData.actBingoData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_BINGO_LIFHT_GRID,function(c,d)
if c=="ok"then
g.alertSuspend:showAlert(lang("translate_2936"))
g.costManager:spend(b.reward)
g.mainData.actBingoData:setBingoState(b.id)
g.mainData.actBingoData:addBingoTask()
sendNotification(g.noteConst.NOTE_BINGO_REFRESH)
a:updataRedPoint()
end
end,{tonumber(b.id)})
end
function playDrawReward(a,b,c)
if not g.mainData.actBingoData:isOpen()then
return
end
local d=function()
local d=a:getDbData().cost_2[1]
local e=g.priceIconFactory:getValueByType(d[1])
local f={d[3],d[3]*10}
if e<f[b]then
g.alertSuspend:showAlert(lang("translate_855"))
return
end
local h={g.netConst.CS_BINGO_SINGLE_WHEEl,g.netConst.CS_BINGO_MUTI_WHEEl}
g.network:sendMsg(h[b],function(a,e)
if a=="bagfull"then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.costManager:spend({d[1],d[2],f[b]})
c({arrIds=a.id,rewardIds=a.reward_id})
end,{})
end
local e=g.mainData.actBingoData:getBingoListByType(g.priceTypeConst.BINGO_STAR)
local f=g.mainData.actBingoData:getGridLight()
local h=true
for i,j in ipairs(e)do
if not f[tostring(j.id)]then
h=false
g.alertManager:showAlert(lang("translate_2937"),function()
d()
end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))
break
end
end
if h then
d()
end
end
function getAllRewards(a,b,c)
local d=g.mainData.actBingoData:getWheelReward()
local e={}
for f=1,#b do
local h=c[f]
local i=d[b[f]]
local j=i[h]
table.insert(e,j)
end
return e
end
function updataRedPoint(a)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BINGO,isShow=g.mainData.actBingoData:getRedPoint(),isAct=true})
end end)
_R("game/modules/activity/actBingo/ActBingoRewardCell",function(...) module(...,_SU"BaseUI",_PS)
ActBingoProxy=_RM"activity.actBingo.ActBingoProxy"
_B(_M,"ctor",1406,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_bingo_2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.touchPanel=a.panel:getUIByName("Panel_item")
a.lock=a.panel:getUIByName("Image_lock")
a.got=a.panel:getUIByName("Image_got")
a.itemPanel=a.panel:getUIByName("Panel_item_2")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
a.index=c
a.data=b
a.itemPanel:removeAllChildren()
local d=a.itemPanel:getContentSize()
local e=g.priceIconFactory:createIconByTable(a.data[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
e:setAnchorPoint(ccp(0.5,0.5))
e:setPosition(ccp(d.width/2,d.height/2))
a.itemPanel:addChild(e)
local f=g.mainData.actBingoData:getBingoRewardState(a.index)
a.touchPanel:setTouchEnabled(f==1)
a.lock:setVisible(f==2)
a.got:setVisible(f==3)
end
_B(_M,"createTabSound",2004)
function createEventTable(a)
local b={}
b["Panel_item"]=function(...)
a.proxy:sendBingoReward(a.data,a.index)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actBingo/ActBingoTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListItem=_RM"achievement.AchievementRewardListItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActBingoProxy=_RM"activity.actBingo.ActBingoProxy"
_B(_M,"ctor",2352)
function getProxy(a)return ActBingoProxy:ins()end
function setData(a,b)
super.setData(a,b)
a.data=b.db
local c=g.mainData.actBingoData:getTaskState(a.data.id)
a.btn_get:setVisible(c==1)
a.btn_go:setVisible(c==2 and a.data.link_target_id~=nil)
a.have_get:setVisible(c==3)
a.Lab_tip:setText(a.data.name)
local d=g.mainData.actBingoData:getTask()[tostring(a.data.id)]or 0
if d>tonumber(a.data.num)then
d=a.data.num
end
a.Lab_pro:setText(string.format("%d/%d",d,a.data.num))
a._listViewAdapter:resetData(a.data.mission_reward)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_bingo_3")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_item")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ListItem,60,5,1,60,0)
a.btn_get=a.panel:getUIByName("Button_get")
a.btn_go=a.panel:getUIByName("Button_go")
a.have_get=a.panel:getUIByName("Image_got")
a.Lab_tip=a.panel:getUIByName("Label_aid")
a.Lab_pro=a.panel:getUIByName("Label_progress2")
a.Lab_pro1=a.panel:getUIByName("Label_progress")
g.util.addLabelStrokeHex(a.Lab_pro,"9a321e")
g.util.addLabelStrokeHex(a.Lab_pro1,"9a321e")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",3358)
function createEventTable(a)
local b={}
b["Button_get"]=function()
a.proxy:sendTaskReward(a.data)
end
b["Button_go"]=function()
g.linkTargetManager:linkById(a.data.link_target_id,a.data)
end
return b
end
_B(_M,"dispose",2062) end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanDbReader",function(...) module(...,seeall("lib.Class"),_PS)
function getDb(a)
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN):getRowById(1)
end
function getTabNames(a)
local b={}
local c=a:getDb()
local d=1
while(true)do
local e=c["name"..d]
if e then
b[d]=e
else
break
end
d=d+1
end
return b
end
function getDiscountMaxScore(a)local b=a:getDb()return b.max or 100 end
function getBuyDiscountAddScore(a)local b=a:getDb()return b.schedule end
function getDiscountConfigtList(a)
local b={}
local c=a:getDb()
local d=1
while(true)do
local e=c["price"..d]
if e then
b[d]={
id=d,
price=e,
score=c["schedule"..d]or 1,
discount=c["discount"..d]or 5,
rewards=c["dis_reward"..d],
limit=c["limit"..d]or 1,
buy_limit=c["limit_num"..d]or 1
}
else
break
end
d=d+1
end
return b
end
function getRewardConfigtList(a)
return g.mainData.activityBusinessmanData:getRewardConfigtList()
end end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanDiscountCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityBusinessmanProxy=_RM"activity.actBusinessman.ActivityBusinessmanProxy"
_B(_M,"ctor",2388)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_businessman_discount_cell")
a:addChild(a._layout)
a._buyPeopleNumLbl=a._layout:getUIByName("Label_buy_num")
a._discountLbl=a._layout:getUIByName("Label_discount")
a._discountBgImg=a._layout:getUIByName("Image_discount")
a._rewardContainer=a._layout:getUIByName("Panel_item")
a._priceContainer=a._layout:getUIByName("Panel_price")
a._priceLbl=a._layout:getUIByName("Label_price")
a._numLbl=a._layout:getUIByName("Label_num")
a._allNumLbl=a._layout:getUIByName("Label_all_num")
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createSounds())
g.util.addLabelStroke(a._discountLbl,ccc3(0x0f,0x13,0x00))
local b=a._layout:getUIByName("Label_price_title")
b:setText(lang("shen_120"))
local c=b:getPositionX()+b:getContentSize().width
b=a._layout:getUIByName("Panel_price")
b:setPositionX(c+2)
c=b:getPositionX()+30
b=a._layout:getUIByName("Label_price")
b:setPositionX(c+10)
b=a._layout:getUIByName("Label_buy_num_title")
b:setText(lang("ui_1316"))
c=b:getPositionX()+b:getContentSize().width
b=a._layout:getUIByName("Label_buy_num")
b:setPositionX(c+5)
end
_B(_M,"_createSounds",1924)
function _createEvents(a)
local b={}
b["Button_buy"]=function()a:buy()end
return b
end
function buy(a)
if a._proxy:checkBatch(a._data,1)then
local b=function(b)
if(b and b.id~=a._data.id)then
return
end
local c=b and b.num or 1
a._proxy:buyDiscount(a._data,function()a:_refreshLayout()end,c)
end
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a._data.id,rewardData=a._reward,
canBuyNum=a._can_buy_num,priceType=a._price[1][1],priceNum=a._price[1][3],
priceId=a._price[1][2],
sureCb=b
})
end
end
function _refreshLayout(a)
a._discountBgImg:setVisible(a._discount~=0)
a._discountLbl:setText(string.format(lang("shen_122"),a._discount))
a._buyPeopleNumLbl:setText(a._data.score);
a:_resetPrice()
a:_resetReward()
a:_resetBuyNum()
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._id=b.id
a._price=a._proxy:getDiscountPriceByData(b)
a._discount=b.discount
a._limit=b.limit
a._reward=a._proxy:getDiscountRewardByData(b)
a._buy_max_num=a._proxy:getDiscountBuyMaxNumByData(b)
a._buy_num=a._proxy:getDiscountSelfBuyNumById(b.id)
a:_refreshLayout()
end
function _resetReward(a)
a._rewardContainer:removeAllChildrenWithCleanup(true)
local b=g.priceIconFactory:createIconByTable_revert(a._reward,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,true)
a._rewardContainer:addChild(b)
end
function _resetBuyNum(a)
a._buy_num=a._proxy:getDiscountSelfBuyNumById(a._data.id)
a._can_buy_num=a._buy_max_num-a._buy_num
a._numLbl:setText(a._can_buy_num)
a._allNumLbl:setText(string.format("/%s",a._buy_max_num))
local b=a._layout:getUIByName("Button_buy")
if a._can_buy_num<=0 then
b:setTouchEnabled(false)
b:loadTextureNormal(string.format("%sbutton/%s.png",g.resPathConst.PublicSource,"public_button_yigoumai"))
a._numLbl:setColor(ccc3(0xbc,0x00,0x00))
else
b:setTouchEnabled(true)
b:loadTextureNormal(string.format("%sbutton/%s.png",g.resPathConst.PublicSource,"public_button_goumai"))
a._numLbl:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function _resetPrice(a)
a._priceContainer:removeAllChildrenWithCleanup(true)
local b=g.priceIconFactory:createIconByTable(a._price[1],g.priceTypeConst.TYPE_6,false,
g.priceTypeConst.TIPS_TYPE_NONE)
b:setBgVisible(false)
a._priceContainer:addChild(b)
a._priceLbl:setText(g.util.dealNumToWanStr(a._price[1][3]))
end end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanDiscountLayout",function(...) module(...,_SU"BaseUI",_PS)
ActivityBusinessmanProxy=_RM"activity.actBusinessman.ActivityBusinessmanProxy"
ActivityBusinessmanDiscountCell=_RM"activity.actBusinessman.ActivityBusinessmanDiscountCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2388)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_businessman_discount")
a:addChild(a._layout)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_discount"),ActivityBusinessmanDiscountCell,300,10,3,195,10)
end
function refreshLayout(a)
a._listViewAdapter:resetData(a._proxy.dbReader:getDiscountConfigtList())
end
_B(_M,"dispose",2941,"createInstance",239) end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanItem",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
ActivityBusinessmanProxy=_RM"activity.actBusinessman.ActivityBusinessmanProxy"
ActivityBusinessmanDiscountLayout=_RM"activity.actBusinessman.ActivityBusinessmanDiscountLayout"
ActivityBusinessmanRewardLayout=_RM"activity.actBusinessman.ActivityBusinessmanRewardLayout"
ActivityBusinessmanRechargeLayout=_RM"activity.actBusinessman.ActivityBusinessmanRechargeLayout"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
g.assetManager:loadRes("common/chongzhibiankuangTX")
a._lastLayout=nil
a._proxy=ActivityBusinessmanProxy:ins()
a._proxy:checkDataAvialable(function(...)
a:_dataReady()
end)
end
function _dataReady(a)
a:_initLayout()
a:_refreshLayout()
g.mainData.activityBusinessmanData:resetRpState()
g.mainData.activityBusinessmanData:regRefreshDataCb(function()a:_refreshLayout()end)
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_businessman_main")
a:addChild(a._layout)
a._tabLayoutContainer=a._layout:getUIByName("Panel_container")
a._refreshLbl=a._layout:getUIByName("Label_refresh")
a._tab1=a._layout:getUIByName("Button_1")
a._tab2=a._layout:getUIByName("Button_2")
a._tab3=a._layout:getUIByName("Button_3")
local b=a._proxy.dbReader:getTabNames()
a._tab1:setTitleText(b[1])
a._tab2:setTitleText(b[2])
a._tab3:setTitleText(b[3])
a._tab1:setTitleOffsetPosition(ccp(0,-10))
a._tab2:setTitleOffsetPosition(ccp(0,-10))
a._tab3:setTitleOffsetPosition(ccp(0,-10))
a._tabButtons=TabButtonList:new()
a._tabButtons:setButtonTitleColor(ccc3(0xff,0xc8,0x5c),ccc3(0xff,0xff,0xff))
local c={}
c[a._tab1]=function()a._refreshLbl:setVisible(true);a:_discountTabHandler()end
c[a._tab2]=function()a._refreshLbl:setVisible(false);a:_rechargeTabHandler()end
c[a._tab3]=function()a._refreshLbl:setVisible(false);a:_rewardTabHandler()end
a._tabButtons:setButtons(c)
a._tabButtons:setAllDefaultSound()
a:_discountTabHandler()
a._tabButtons:setDefaultSelect(a._tab1)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createSounds())
a._scorePro=ProgressBarWithUI:new(a._layout:getUIByName("ProgressBar_num"))
a._scoreLbl=a._layout:getUIByName("Label_progress_num")
a._lihuiContainer=a._layout:getUIByName("Panel_lihui")
a._proBgImg=a._layout:getUIByName("Image_mission")
g.mainData.activityBusinessmanData:bindSetter("_score",a._scoreChange,a)
g.mainData.activityBusinessmanData:bindSetter("redPointStatus",a._resetRpStatus,a)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a._layout:getUIByName("Label_time"),a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
a:_initRedPoint()
a:_initLihui()
a:_initProTips()
local d=a._layout:getUIByName("Button_main_recharge")
d:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function _createSounds(a)
local b={}
b["Button_main_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _initProTips(a)
local b=a._layout:getUIByName("Label_progress_tips")
local c=a._proxy.dbReader:getDiscountMaxScore()
local d=b:getFontSize()
local e=string.format("<tp=1,c=ffffff,fs=%d,>%s@|",d,c)
local f=string.format(lang("shen_123"),e)
local h,i=g.richTextUtil:hypertextToTable(f)
local j={["fontSize"]=d,["color"]=b:getColor()}
a.label=g.richTextUtil:createRichTextFromTable(h,CCSize(240,70),j)
a.label:setAnchorPoint(CCPoint(0,1))
a.label:setPosition(ccp(b:getPosition()))
b:setText("")
b:getParent():addChild(a.label)
end
function _initLihui(a)
local b=1163
a._spine=g.spineSpriteManager:getLihuiSprite(b)
a._lihuiContainer:addChild(a._spine)
a._spine:setBgVisible(false)
a._spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
function _resetRpStatus(a)
a._redPointRecharge:setVisible(g.mainData.activityBusinessmanData:checkHasRechargeRp())
a._redPointReward:setVisible(g.mainData.activityBusinessmanData:checkHasRewardRp())
end
function getLessTime(a)
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN).endTime-g.timeManager:getServerTime()
end
_B(_M,"_lessTimerChangeFunc",2690,"_lessTimerComplete",1302,"_scoreChange",132)
function _createEvents(a)
local b={}
b["Button_main_recharge"]=function()a:_jumpToRechargeTab()end
return b
end
function _jumpToRechargeTab(a)a._tabButtons:setDefaultSelect(a._tab2)a:_rechargeTabHandler()end
function _jumpToDiscountTab(a)a._tabButtons:setDefaultSelect(a._tab1)a:_discountTabHandler()end
function _refreshLayout(a)
local b=a._proxy:getCurDiscountScore()
local c=a._proxy.dbReader:getDiscountMaxScore()
a._scorePro:setPercent(b/c*100)
a._scoreLbl:setText(string.format("%d/%d",b,c))
if a._lastLayout then
a._lastLayout:refreshLayout()
end
a:_resetProEffect(b>=c)
a:_resetRpStatus()
end
function _resetProEffect(a,b)
if a._proEffect then
a._proEffect:setVisible(b)
else
if b then
local c="chongzhibiankuangTX"
local d=a._proBgImg:getSize()
a._proEffect=g.uiEffectUtil:playArmature(c,c,ccp(d.width*.5,d.height*.5),1,a._proBgImg,nil,nil,nil,nil,1.2,1.3)
end
end
end
function _discountTabHandler(a)
if not a._discountLayout then
a._discountLayout=ActivityBusinessmanDiscountLayout:new()
a._tabLayoutContainer:addChild(a._discountLayout)
end
a:_resetLastLayout(a._discountLayout)
end
function _rechargeTabHandler(a)
if not a._rechargeLayout then
a._rechargeLayout=ActivityBusinessmanRechargeLayout:new()
a._tabLayoutContainer:addChild(a._rechargeLayout)
a._rechargeLayout:regGotoBuyCb(function()
a:_jumpToDiscountTab()
end)
end
a:_resetLastLayout(a._rechargeLayout)
end
function _rewardTabHandler(a)
if not a._rewardLayout then
a._rewardLayout=ActivityBusinessmanRewardLayout:new()
a._tabLayoutContainer:addChild(a._rewardLayout)
end
a:_resetLastLayout(a._rewardLayout)
end
function _resetLastLayout(a,b)
if a._lastLayout then
a._lastLayout:setVisible(false)
end
a._lastLayout=b
a._lastLayout:setVisible(true)
a._lastLayout:refreshLayout()
end
_B(_M,"_clearSpine",4261)
function dispose(a)
g.assetManager:removeRes("common/chongzhibiankuangTX")
g.mainData.activityBusinessmanData:unbindSetter("_score",a)
g.mainData.activityBusinessmanData:unbindSetter("redPointStatus",a)
a:_clearSpine()
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
if a._discountLayout then
a._discountLayout:dispose()
a._discountLayout=nil
end
if a._rechargeLayout then
a._rechargeLayout:dispose()
a._rechargeLayout=nil
end
if a._rewardLayout then
a._rewardLayout:dispose()
a._rewardLayout=nil
end
g.mainData.activityBusinessmanData:regRefreshDataCb(nil)
super.dispose(a)
end
_B(_M,"createInstance",239)
function _initRedPoint(a)
a._redPointRecharge=a:_creatRedPoint(a._layout:getUIByName("Button_2"))
a._redPointReward=a:_creatRedPoint(a._layout:getUIByName("Button_3"))
end
_B(_M,"_creatRedPoint",5972) end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActivityBusinessmanDbReader=_RM"activity.actBusinessman.ActivityBusinessmanDbReader"
MAX_SHOW_PEOPLE=9999
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.dbReader=ActivityBusinessmanDbReader:new()end
_B(_M,"doCallback",1266)
function essentialData(a)return{g.mainData.activityBusinessmanData}end
function _checkActivityIsEnd(a)
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN).endTime
local c=g.timeManager:getServerTime()>=b-1
if c then
g.alertSuspend:showAlert(lang("activity_2"))
end
return c
end
function checkBatch(a,b,c)
if a:_checkActivityIsEnd()then return end
local d=a:getDiscountPriceByData(b)
local e=true
for f,h in pairs(d)do
if h[1]==g.priceTypeConst.ITEM then
if not g.spendManager:checkItemIsEnoughByInfo(h[2],h[3]*c,true)then
e=false
break
end
else
if not g.spendManager:checkIsEnoughByInfo(h[1],h[3]*c,true)then
e=false
break
end
end
end
if not e then
return false
end
local i={}
for j,k in ipairs(a:getDiscountRewardByData(b))do
table.insert(i,k)
end
i[3]=i[3]*c
if g.util:checkBagsFullByRewards({i})then return false end
return true,i
end
function buyDiscount(a,b,c,d)
local e=a:getDiscountPriceByData(b)
local f,h=a:checkBatch(b,d)
if not f then return end
g.network:sendMsg(g.netConst.CS_ACTIVITYBUSINESSMAN_BUY_DISCOUNT,function(a)
if a=="lock"then
g.alertSuspend:showAlert(lang("shen_125"))
return
end
g.mainData.activityBusinessmanData:buyDiscount(a,b,d)
g.rewardManager:addRewardByFixSingleData(h,false)
for f,i in pairs(e)do
if i[1]~=g.priceTypeConst.ITEM then
g.spendManager:spendByInfo(i[1],i[3]*d)
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h})
if c then c()end
end,{b.id,d})
end
function reveiveAllBenefitByData(a,b,c)
if a:_checkActivityIsEnd()then return end
if b.count>a:getAllPeopleNum()then
g.alertSuspend:showAlert(lang("shen_127"))
return
end
if g.util:checkBagsFullByRewards(b.rewards)then return end
g.network:sendMsg(g.netConst.CS_ACTIVITYBUSINESSMAN_GETREWARD,function(a)
g.mainData.activityBusinessmanData:receiveAllBenefit(b.id)
g.rewardManager:addRewardsByFixTb(b.rewards,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.rewards)
if c then c()end
end,{b.id})
end
function receiveRechargeGold(a,b)
if a:_checkActivityIsEnd()then return end
local c=a:getRechargeConfig()
g.network:sendMsg(g.netConst.CS_ACTIVITYBUSINESSMAN_RECEIEVE_RECHARGE_GOLD,function(a)
g.mainData.activityBusinessmanData:receiveRechargeGold()
local d=c.gold
g.rewardManager:addRewardByInfo(g.priceTypeConst.GOLD,0,d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{g.priceTypeConst.GOLD,0,d}})
if b then b()end
end)
end
function getDiscountRewardByData(a,b)
local c=g.mainData.activityBusinessmanData:getPosByDiscountId(b.id)
return b.rewards[c]
end
function getDiscountBuyMaxNumByData(a,b)
local c=g.mainData.activityBusinessmanData:getPosByDiscountId(b.id)
return b.buy_limit[c]
end
function getDiscountSelfBuyNumById(a,b)
return g.mainData.activityBusinessmanData:getDiscountSelfBuyNumById(b)
end
function getDiscountPriceByData(a,b)
local c=g.mainData.activityBusinessmanData:getPosByDiscountId(b.id)
return{b.price[c]}
end
function getAllPeopleNum(a)
local b=g.mainData.activityBusinessmanData:getAllPeopleNum()
if b>MAX_SHOW_PEOPLE then
b=MAX_SHOW_PEOPLE
end
return b
end
function getDiscountPeopleNumById(a,b)
return g.mainData.activityBusinessmanData:getDiscountPeopleNumById(b)
end
function getCurDiscountScore(a)return g.mainData.activityBusinessmanData:getDiscountScore()end
function getDiscountBuyNumById(a,b)
return g.mainData.activityBusinessmanData:getDiscountBuyNumById(b)
end
function isRecharge(a)return g.mainData.activityBusinessmanData:isRecharge()end
function getRechargeNum(a)return g.mainData.activityBusinessmanData:getRechargeNum()end
function getRechargeId(a)return g.mainData.activityBusinessmanData:getRechargeId()end
function isReceiveBenifitById(a,b)
return g.mainData.activityBusinessmanData:isReceiveBenifitById(b)
end
function getRechargeConfig(a)
return g.mainData.activityBusinessmanData:getRechargeConfigById(a:getRechargeId())
end
function getRechargeLessTime(a)
return g.mainData.activityBusinessmanData:getRechargeLessTime()
end end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanRechargeLayout",function(...) module(...,_SU"BaseUI",_PS)
ActivityBusinessmanProxy=_RM"activity.actBusinessman.ActivityBusinessmanProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",2388)
function regGotoBuyCb(a,b)a._gotoBuyCb=b end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_businessman_recharge")
a:addChild(a._layout)
a._getRewardPanel=a._layout:getUIByName("Panel_get_reward")
a._rechargePanel=a._layout:getUIByName("Panel_recharge")
a._notOpenPanel=a._layout:getUIByName("Panel_not_enough")
a._rechargeBtn=a._layout:getUIByName("Button_recharge")
a._labelRechargeAbleNum=a._layout:getUIByName("Label_reward_tip7")
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a._layout:getUIByName("Label_less_time"),nil,nil,a._lessTimerComplete,a)
local b=a._layout:getUIByName("Button_recharge")
b:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
b=a._layout:getUIByName("Label_reward_tip1")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_tip2")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_tip3")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_tip4")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_tip6")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_not_enough_tips")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_num")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_less_time")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_tips")
b:setText(lang("shen_128"))
b=a._layout:getUIByName("Label_less_time_title")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_tip7")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
b=a._layout:getUIByName("Label_reward_tip5")
g.util.addLabelStroke(b,ccc3(0x00,0x00,0x00))
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createSounds())
end
_B(_M,"_createSounds",1963)
function _lessTimerComplete(a)a:refreshLayout()end
function _createEvents(a)
local b={}
b["Button_recharge"]=function()a:_rechargeBtnHandler()end
return b
end
function _rechargeBtnHandler(a)
if a._proxy:getRechargeId()>0 then
if a._proxy:isRecharge()then
a._proxy:receiveRechargeGold(function()a:refreshLayout()end)
else
g.moduleManager.open(g.panelNameConst.vipPanel)
end
else
if a._gotoBuyCb then
a._gotoBuyCb()
end
end
end
function refreshLayout(a)
a._getRewardPanel:setVisible(false)
a._rechargePanel:setVisible(false)
a._notOpenPanel:setVisible(false)
if a._proxy:getRechargeId()>0 then
local b=a._proxy:getRechargeConfig()
if a._proxy:isRecharge()then
a._getRewardPanel:setVisible(true)
a._rechargeBtn:setTitleText(lang("shen_129"))
local c=a._layout:getUIByName("Label_reward_num")
c:setText(b.gold)
else
a._rechargePanel:setVisible(true)
a._rechargeBtn:setTitleText(lang("shen_130"))
local d=a._layout:getUIByName("Label_reward_tip1")
d:setText(lang("translate_1010"))
d=a._layout:getUIByName("Label_reward_tip6")
d:setAnchorPoint(ccp(0,d:getAnchorPoint().y))
d:setText(b.recharge or 100)
d=a._layout:getUIByName("Label_reward_tip4")
d:setText(b.gold or 60)
local e=a._proxy:getRechargeLessTime()
a._timeLblAdapter:setLessTime(e)
a._labelRechargeAbleNum:setText(a._proxy:getRechargeNum())
d=a._layout:getUIByName("Label_reward_tip1")
local f=d:getPositionX()+d:getSize().width
d=a._layout:getUIByName("Label_reward_tip6")
d:setPositionX(f+2)
f=d:getPositionX()+d:getSize().width
d=a._layout:getUIByName("Image_gold1")
d:setAnchorPoint(ccp(0,d:getAnchorPoint().y))
d:setPositionX(f+5)
f=d:getPositionX()+d:getSize().width
d=a._layout:getUIByName("Label_reward_tip2")
d:setPositionX(f+5)
d=a._layout:getUIByName("Label_reward_tip3")
d:setText(lang("shen_132"))
f=d:getPositionX()+d:getSize().width
d=a._layout:getUIByName("Label_reward_tip4")
d:setPositionX(f+2)
f=d:getPositionX()+d:getSize().width
d=a._layout:getUIByName("Image_gold2")
d:setAnchorPoint(ccp(0,d:getAnchorPoint().y))
d:setPositionX(f+5)
d=a._layout:getUIByName("Label_reward_tip7")
f=d:getPositionX()+d:getSize().width
d=a._layout:getUIByName("Image_gold3")
d:setAnchorPoint(ccp(0,d:getAnchorPoint().y))
d:setPositionX(f+5)
end
else
a._notOpenPanel:setVisible(true)
a._rechargeBtn:setTitleText(lang("shen_133"))
end
end
_B(_M,"dispose",2950,"createInstance",239) end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityBusinessmanProxy=_RM"activity.actBusinessman.ActivityBusinessmanProxy"
_B(_M,"ctor",2388)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_businessman_reward_cell")
a:addChild(a._layout)
a._rewardContainer=a._layout:getUIByName("Panel_reward")
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createSounds())
end
function _createEvents(a)
local b={}
b["Button_get_reward"]=function()a:_getReward()end
return b
end
function _createSounds(a)
local b={}
b["Button_get_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _getReward(a)
a._proxy:reveiveAllBenefitByData(a._data,function()a:_refreshLayout()end)
end
function setData(a,b,c)
super.setData(a,b,c)
a._reward=b.rewards[1]
a._count=b.count
a._id=b.id
a._data=b
a:_resetReward()
a:_refreshLayout()
a:_initProTips()
end
function _initProTips(a)
if a._label then
if a._label:getParent()then
a._label:removeFromParentAndCleanup(true)
a._label=nil
end
end
local b=a._layout:getUIByName("Label_reward_tips")
local c=b:getFontSize()
local d=string.format("<tp=1,c=2ff135,fs=%d,>%s@|",c,a._count)
local e=string.format(lang("shen_134"),d)
local f,h=g.richTextUtil:hypertextToTable(e)
a._label=g.richTextUtil:createRichTextFromTable(f,CCSize(400,30),{fontSize=c,color=b:getColor()})
a._label:setAnchorPoint(CCPoint(0,0.5))
a._label:setPosition(ccp(b:getPosition()))
b:setText("")
b:getParent():addChild(a._label)
end
function _refreshLayout(a)
local b=a._layout:getUIByName("Button_get_reward")
if a._gotImg then
a._gotImg:setVisible(false)
end
if a._proxy:isReceiveBenifitById(a._id)then
b:setTouchEnabled(false)
b:setVisible(false)
if a._gotImg then
a._gotImg:setVisible(true)
else
a._gotImg=ImageView:create()
a._gotImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
b:getParent():addChild(a._gotImg)
a._gotImg:setPosition(ccp(b:getPositionX(),b:getPositionY()))
end
else
b:setVisible(true)
if a._count>a._proxy:getAllPeopleNum()then
g.util:shader(b,1,true)
b:setTouchEnabled(false)
else
g.util:shader(b,0,true)
b:setTouchEnabled(true)
end
end
end
function _resetReward(a)
a._rewardContainer:removeAllChildrenWithCleanup(true)
local b=g.priceIconFactory:createIconByTable(a._reward,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,true)
a._rewardContainer:addChild(b)
end end)
_R("game/modules/activity/actBusinessman/ActivityBusinessmanRewardLayout",function(...) module(...,_SU"BaseUI",_PS)
ActivityBusinessmanProxy=_RM"activity.actBusinessman.ActivityBusinessmanProxy"
ActivityBusinessmanRewardCell=_RM"activity.actBusinessman.ActivityBusinessmanRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2388)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_businessman_reward")
a:addChild(a._layout)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_reward"),ActivityBusinessmanRewardCell,140,10,1)
local b=a._layout:getUIByName("Label__reward_des")
b:setText(lang("shen_135"))
g.util.addLabelStroke(b,ccc3(0x0d,0x29,0x4a))
a._numLbl1=a._layout:getUIByName("Label_people1")
a._numLbl2=a._layout:getUIByName("Label_people2")
a._numLbl3=a._layout:getUIByName("Label_people3")
a._numLbl4=a._layout:getUIByName("Label_people4")
g.util.addLabelStroke(a._numLbl1,ccc3(0x75,0x0f,0x00))
g.util.addLabelStroke(a._numLbl2,ccc3(0x75,0x0f,0x00))
g.util.addLabelStroke(a._numLbl3,ccc3(0x75,0x0f,0x00))
g.util.addLabelStroke(a._numLbl4,ccc3(0x75,0x0f,0x00))
end
function refreshLayout(a)
local b=a._proxy:getAllPeopleNum()
local c=string.format("%04d",b)
a._numLbl1:setText(string.sub(c,1,1))
a._numLbl2:setText(string.sub(c,2,2))
a._numLbl3:setText(string.sub(c,3,3))
a._numLbl4:setText(string.sub(c,4,4))
a._listViewAdapter:resetData(a._proxy.dbReader:getRewardConfigtList())
end
_B(_M,"dispose",2941,"createInstance",239) end)
_R("game/modules/activity/actChicken/ActivityChickenItem",function(...) module(...,_SU"BaseUI",_PS)
ActivityChickenProxy=_RM"activity.actChicken.ActivityChickenProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
a.actId=b
a.proxy=ActivityChickenProxy:ins()
a.proxy:checkDataAvialable(function()a:init()end)
end
function loadRes(a)g.assetManager:loadRes("common/qingrenjieTX_renwu")end
function removeRes(a)g.assetManager:removeRes("common/qingrenjieTX_renwu")end
function init(a)
a.sound_tb={
["DAZHAOHU"]={328},["LIAOTOUFA"]={328,326,332},["HAIXIU"]={329,330,331},["MAIMENG"]={333,326},["WEIXUN"]={335,334},["BIXIN"]={326,327}
}
a.chickenId=g.mainData.actChickenData:getCurChickenStartAndEndTimeTime()
g.mainData.actChickenData:initTime()
a:loadRes()
a:initlayout()
a:setChicken()
a:setPointState()
a:addBindable()
a:addTime()
end
function addTime(a)
a:removeTime()
local b=g.timeManager:getServerTime()
local c=g.mainData.actChickenData:getNextChikenOpenTime()-b
if c>0 then
a:runTime(c)
end
end
function runTime(a,b)
a.Label_count_down:setText(g.timeUtil:getTimeString(b))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_count_down,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120)
function addBindable(a)g.mainData.actChickenData:bindSetter("isEat",a.onSetChicken,a)end
function removeBindable(a)g.mainData.actChickenData:unbindSetter("isEat",a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_eatChicken")
a:addChild(a.panel)
a.Button_chicken=a.panel:getUIByName("Button_chicken")
a.Button_chickenBut=a.panel:getUIByName("Button_chickenBut")
a.Label_count_down=a.panel:getUIByName("Label_count_down")
a.Image_timeBg=a.panel:getUIByName("Image_timeBg")
for b=1,3 do
a["Label_time"..b]=a.panel:getUIByName("Label_time"..b)
a[string.format("Label_time%s_show",b)]=a.panel:getUIByName(string.format("Label_time%s_show",b))
end
a.Button_chicken=a.panel:getUIByName("Button_chicken")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_chicken:setTitleOffsetPosition(ccp(0,2))
a.panel_pos=a.panel:getUIByName("Panel_position")
a.pl_touch=a.panel:getUIByName("Panel_touch")
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="shaojiTX_qi_1"
c.path="common/"
a.effect=g.actionDisplayManager:getActionSprite(c)
a.effect:setAnchorPoint(ccp(0.5,0))
a.effect:setPosition(ccp(0,-70))
a.effect:play()
a.Button_chickenBut:addNode(a.effect)
a.sprite=g.spineSpriteManager:getEffectSprite("xiaotaolh","xiaotaolh")
a.panel_pos:addChild(a.sprite)
a.sprite:setPosition(ccp(0,0))
a.sprite:playAnimation("DAIJI",true)
a.sprite:setScale(0.75)
a.sprite_caneat=g.spineSpriteManager:getEffectSprite("shaojiniang","shaojiniang")
a.panel_pos:addChild(a.sprite_caneat)
a.sprite_caneat:playAnimation("STAND",true)
a.sprite_caneat:setScale(0.94)
end
function touchLihui(a)
Logger.showInfo("self.touch_arm_flag --%s",a.touch_arm_flag)
if a.touch_arm_flag==false then
return
end
a.touch_arm_flag=false
if a.bixin_arm~=nil then
a.bixin_arm:removeFromParentAndCleanup(true)
a.bixin_arm=nil
end
local b={"DAZHAOHU","LIAOTOUFA","HAIXIU","WEIXUN","MAIMENG","BIXIN"}
Logger.showInfo("touchLihui--%s",b)
local c=#b
if c==1 then a._lastSpeakIndex=b[1]else
local d=math.random(1,c)
if b[d]==a._lastSpeakIndex then d=1 end
a._lastSpeakIndex=b[d]
end
if a._lastSpeakIndex=="BIXIN"then
a:playLihuiAnimationBuy()
else
if a.sound_id~=nil then
AudioEngine.stopEffect(a.sound_id)
end
Logger.showInfo("self._lastSpeakIndex--%s",a._lastSpeakIndex)
a.sound_id=AudioEngine.playEffectByID(a:randomASoundId(a._lastSpeakIndex))
a.sprite:playAnimation(a._lastSpeakIndex,false)
a.sprite:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()
a.sprite:playAnimation("DAIJI",true)
a.touch_arm_flag=true
end)
end
end
function playLihuiAnimationBuy(a)
AudioEngine.playEffectByID(g.soundConst.SOUND_VALENTINE_BIXIN)
a._lastSpeakIndex="BIXIN"
if a.sound_id~=nil then
AudioEngine.stopEffect(a.sound_id)
end
a.sound_id=AudioEngine.playEffectByID(a:randomASoundId(a._lastSpeakIndex))
if a.bixin_arm~=nil then
a.bixin_arm:removeFromParentAndCleanup(true)
a.bixin_arm=nil
end
a.sprite:playAnimation("BIXIN",false)
a.bixin_arm=g.uiEffectUtil:playArmature("qingrenjieTX_renwu",nil,ccp(0,-40),18,a.panel_pos,30)
a.sprite:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()
a.sprite:playAnimation("DAIJI",true)
a.touch_arm_flag=true
end)
end
function randomASoundId(a,b)
Logger.showInfo("--arm_name--%s",b)
Logger.showInfo(",g.mainData.actValentineData.tb_action_flag--%s",g.mainData.actValentineData.tb_action_flag)
local c=a.sound_tb[b]
if c==nil then
return 328
end
Logger.showInfo("randomASoundId--%s--%s",c,b)
local d=#c
if d==1 then return c[1]else
local e=math.random(1,d)
return c[e]
end
end
function createTabEvent(a)
local b={}
b["Button_chickenBut"]=function()a:chicken()end
b["Button_chicken"]=function()a:chicken()end
return b
end
function createTabSound(a)
local b={}
b["Button_chickenBut"]=g.soundConst.SOUND_CHICKKEN_BTN
b["Button_chicken"]=g.soundConst.SOUND_CHICKKEN_BTN
return b
end
function chicken(a)
a.proxy:eat(function()
a.chickenId=g.mainData.actChickenData:getCurChickenStartAndEndTimeTime()
a:setChicken()
a:setPointState()
a:addTime()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_9]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_9)
local b=a.proxy:getChickenDataById(a.chickenId)
g.rewardManager:addRewardsByFixTb(b["get_chicken_reward"],false)
g.tipsManager:showAlertSuspend(string.format(lang("activity_actChicken_1"),b["get_chicken_reward"][1][3]))
AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
end)
end
function onSetChicken(a)
a.chickenId=g.mainData.actChickenData:getCurChickenStartAndEndTimeTime()
a:setChicken()
a:setPointState()
a:addTime()
end
function setChicken(a)
local b=a.proxy:getIsEat()
a.Button_chickenBut:setVisible(b)
a.sprite:setVisible(not b)
a.sprite_caneat:setVisible(b)
a.pl_touch:setTouchEnabled(not b)
a.Image_timeBg:setVisible(not b)
if b then
g.util:shader(a.Button_chicken,0)
a.Button_chicken:setTouchEnabled(true)
else
g.util:shader(a.Button_chicken,1)
a.Button_chicken:setTouchEnabled(false)
end
end
function setPointState(a)
for b=1,3 do
if a.chickenId==b and a.proxy:getIsEat()then
a["Label_time"..b]:setVisible(false)
a[string.format("Label_time%s_show",b)]:setVisible(true)
else
a["Label_time"..b]:setVisible(true)
a[string.format("Label_time%s_show",b)]:setVisible(false)
end
end
end
_B(_M,"createInstance",239)
function dispose(a)
if a.effect then a.effect:dispose()a.effect=nil end
if a.sprite then a.sprite:dispose()a.sprite=nil end
a.panel=nil
a:removeRes()
a:removeBindable()
a:removeTime()
super.dispose(a)
end end)
_R("game/modules/activity/actChicken/ActivityChickenProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actChickenData}end
function eat(a,b)
local c=function(c,d)a:onEat(c,d,b)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_EATCHICKEN_EAT,c)
end
function onEat(a,b,c,d)
if b["ret"]=="ok"then
g.mainData.actChickenData.isEat=false
g.mainData.actChickenData:closeTimer()
g.mainData.actChickenData:initTime()
if b["drop"]then
local e=g.util:parseDropsToTable(b["drop"])
if#e>0 then
g.rewardListInfoManager:showInfo(e)
g.rewardManager:addRewardsByFixTb(e,false)
end
end
if d then d()end
end
end
function getIsEat(a)return g.mainData.actChickenData.isEat end
function setIsEat(a,b)g.mainData.actChickenData.isEat=b end
_B(_M,"getChickenDataById",1354) end)
_R("game/modules/activity/actCode/ActivityCodeItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityCodeProxy=_RM"activity.actCode.ActivityCodeProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActivityCodeProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_code")
a:addChild(a.panel)
a.btn_sure=a.panel:getUIByName("Button_sure")
a.img_codeBg=a.panel:getUIByName("Image_code_bg")
a.label_title=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(a.label_title,ccc3(0,0,0))
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initInput()
end
function createHeadEvent(a)
local b={}
b["Button_sure"]=function()a:getGift()end
return b
end
function initInput(a)
local b=CCSizeMake(320,40)
local c=CCSizeMake(b.width,b.height)
local d=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a.inputBox:setAnchorPoint(CCPoint(0,0.5));
a.inputBox:setPlaceHolder(lang("activity_actCode_1"))
a.inputBox:setPlaceholderFontColor(ccc3(0xce,0xba,0xad))
a.inputBox:setFontColor(ccc3(0xff,0xff,0xff))
a.inputBox:setMaxLength(80)
a.inputBox:setFontSize(26)
a.inputBox:setInputFlag(kEditBoxInputFlagInitialCapsWord)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(-128)
a.inputBox:setPosition(ccp(10,-2))
a.img_codeBg:addNode(a.inputBox)
end
function getGift(a)
local b=a.inputBox:getText()
local c,d,e=string.gsub(b," ","")
if c==nil or c==""then
g.alertSuspend:showAlert(lang("activity_actCode_1"))
else
local f=function()end
a.proxy:giftByCodeWeb(c,f)
end
end
_B(_M,"createTabSound",1975)
function dispose(a)
a.proxy=nil
if a.inputBox then
a.inputBox:removeFromParentAndCleanup(true)
a.inputBox=nil
end
super.dispose(a)
end end)
_R("game/modules/activity/actCode/ActivityCodeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.tipsTab={}
a.tipsTabWeb={}
a.tipsTab["ok"]=lang("activity_actCode_2")
a.tipsTab["0"]=lang("activity_actCode_3")
a.tipsTab["1"]=lang("activity_actCode_4")
a.tipsTab["2"]=lang("activity_actCode_5")
a.tipsTab["3"]=lang("activity_actCode_6")
a.tipsTab["4"]=lang("activity_actCode_7")
a.tipsTab["5"]=lang("activity_actCode_8")
a.tipsTabWeb["0"]=lang("translate_3341")
a.tipsTabWeb["1"]=lang("translate_3342")
a.tipsTabWeb["2"]=lang("translate_3343")
a.tipsTabWeb["3"]=lang("translate_3344")
a.tipsTabWeb["4"]=lang("translate_3345")
a.tipsTabWeb["5"]=lang("translate_3346")
a.tipsTabWeb["6"]=lang("activity_actCode_7")
a.tipsTabWeb["7"]=lang("translate_3347")
a.tipsTabWeb["8"]=lang("translate_3348")
a.tipsTabWeb["9"]=lang("translate_3349")
a.tipsTabWeb["10"]=lang("translate_3350")
a.tipsTabWeb["11"]=lang("translate_3351")
a.tipsTabWeb["12"]=lang("translate_3352")
a.tipsTabWeb["13"]=lang("translate_3353")
a.tipsTabWeb["14"]=lang("translate_3354")
a.tipsTabWeb["15"]=lang("translate_3355")
a.tipsTabWeb["16"]=lang("translate_3355")
a.tipsTabWeb["17"]=lang("translate_3356")
end
function giftByCodeWeb(a,b)
local c={}
c.pl=g.SDKUtil.getPL()
c.os=g.SDKUtil.getOS()
c.gn=g.SDKUtil.getGN()
c.pid=g.pid
c.code=b
c.serverid=g.mainData.userdata.server_id
c.uid=g.mainData.userdata.uid
c.level=g.mainData.userdata.level
c.vip=g.mainData.userdata.vip
local d=string.format("code=%sgn=%slevel=%sos=%spid=%spl=%sserverid=%suid=%svip=%s%s",b,g.SDKUtil.getGN(),g.mainData.userdata.level,g.SDKUtil.getOS(),g.pid,g.SDKUtil.getPL(),g.mainData.userdata.server_id,g.mainData.userdata.uid,g.mainData.userdata.vip,"9c98948d313ccdAE962e@#@_Sec")
print("--------string-----：",d)
c.sign=CCCrypto:md5(d,string.len(d),false)
local e=function(b)a:onUp(b,cb,c)end
local f=function(b,c,d)a:failed(b,c,d)end
g.http:post("https://mapisg2.zuiyouxi.com/phone/giftcard",c,e,f,{dataType="json"})
end
function failed(a,b,c,d)
if b==404 then
Logger.showFatal("请求错误"..b)
else
Logger.showFatal("请求错误"..b)
end
end
function onUp(a,b,c,d)
g.util.dump(b,"datadatadata")
g.alertSuspend:showAlert(b.msg)
if b.code=="0"then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
end
function giftByCode(a,b,c)
local d=function(d,e)a:onGiftByCode(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_CODE_GIFTBYCODE,d,{b})
end
function onGiftByCode(a,b,c,d,e)
local f=a.tipsTab[tostring(b["ret"])]
if f then
g.alertSuspend:showAlert(f)
if b["ret"]=="ok"then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
if e then e()end
end
end end)
_R("game/modules/activity/actConsume/ActivityConsumeCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityConsumeProxy=_RM"activity.actConsume.ActivityConsumeProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActivityConsumeProxy:ins()
a.items={}
a:initIcon()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_consumeCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_progress=a.panel:getUIByName("Label_progress")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.Button_recharge:setVisible(false)
end
_B(_M,"createTabEvent",2754,"createTabSound",1945,"initIcon",6159)
function getReward(a)
if g.mainData.userdata.level<a.open_lv then
g.alertSuspend:showAlert(string.format(lang("activity_1"),a.open_lv))
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if g.festivalManager:isOpen(g.festivalConst.CONSUME)then
a.proxy:getReward(a.consume,function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.cbFn then a.cbFn()end
end)
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function setData(a,b)
a.Label_num:setText(string.format("%s",b["consume"]))
a.consume=b["consume"]
a.reward=b["reward"]
a.open_lv=b["open_lv"]
a.cbFn=b["fn"]
local c=a.proxy:getConsumeGold()
a.Label_progress:setText(string.format("%s/%s",c,a.consume))
super.setData(a,b)
a:setBtnState()
end
function setBtnState(a)
a.Button_recieve:setVisible(true)
a.getIcon:setVisible(false)
local b=a.proxy:getGotRewards()
local c=a.proxy:getConsumeGold()
if b[tostring(a.consume)]then
a.Button_recieve:setVisible(false)
a.getIcon:setVisible(true)
elseif c<a.consume then
a.Button_recieve:setVisible(true)
a.Button_recieve:setTouchEnabled(false)
g.util:shader(a.Button_recieve,1,true)
else
a.Button_recieve:setTouchEnabled(true)
g.util:shader(a.Button_recieve,0,true)
a.Button_recieve:setVisible(true)
end
end
_B(_M,"dispose",965) end)
_R("game/modules/activity/actConsume/ActivityConsumeItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityConsumeCell=_RM"activity.actConsume.ActivityConsumeCell"
ActivityConsumeProxy=_RM"activity.actConsume.ActivityConsumeProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityConsumeProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.CONSUME)
a:initlayout()
a:initList()
a:setData()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_consume")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
a.ListView_rewardList=a.panel:getUIByName("ListView_reward")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
local b=g.festivalManager:getDb(g.festivalConst.CONSUME):getAllIds()
a.listDatas={}
for c,d in ipairs(b)do
local e=g.festivalManager:getDb(g.festivalConst.CONSUME):getRowById(d)
table.insert(a.listDatas,e)
end
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",523)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActivityConsumeCell,166,5,1,900,0)
end
function setData(a)
a._listViewAdapter:selectedIndex(1)
local b=a.db.endTime-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter:setLessTime(b)
a:resetListData()
end
_B(_M,"resetListData",1804)
function getListData(a)
local b=a.proxy:getGotRewards()
for c,d in ipairs(a.listDatas)do
if d then
d.isGet=b[tostring(d.consume)]
d.fn=function()a:resetListData()end
end
end
a:sortByGet(a.listDatas)
return a.listDatas
end
_B(_M,"sortByGet",6286,"createInstance",239)
function dispose(a)
a.proxy=nil
a._listViewAdapter:dispose()
a._timeLblAdapter:dispose()
super.dispose(a)
end end)
_R("game/modules/activity/actConsume/ActivityConsumeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.actConsumeData,g.mainData.activityData}end
function getConsumeGold(a)return g.mainData.actConsumeData.consume_gold end
function getGotRewards(a)return g.mainData.actConsumeData.got_rewards end
_B(_M,"getGotRewardLen",3220)
function getReward(a,b,c)
local d=function(d,e)a:onGetReward(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_CONSUME_GET_REWARD,d,{b})
end
function onGetReward(a,b,c,d,e)
local f=a:getGotRewards()
f[tostring(d)]=true
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_4]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_4)
if e then e()end
end end)
_R("game/modules/activity/actContinueRecharge/ActivityContinueRecharge",function(...) module(...,_SU"BaseUI",_PS)
ActivityContinueRechargeCell=_RM"activity.actContinueRecharge.ActivityContinueRechargeCell"
ActivityContinueRechargeProxy=_RM"activity.actContinueRecharge.ActivityContinueRechargeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b)
super.ctor(a,b)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_CONTINUERECHARGE,function()
a:dataReady()
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CONTINUERECHARGE)
a:initlayout()
local b=a.db:getAllIds()
a.maxNum=#b
a.rewardInfoTable={}
a.proxy=ActivityContinueRechargeProxy:ins()
a.netData=g.mainData.activityData:getContinueRechargeData()
a:resetListData()
a:addBindable()
end
function addBindable(a)
g.mainData.activityData:bindSetter("continueRechargeChange",a.rechargeGiftDataChange,a)
end
function removeBindable(a)g.mainData.activityData:unbindSetter("continueRechargeChange",a)end
function rechargeGiftDataChange(a)a:resetListData()end
function resetListData(a)
local b=a.netData.reciveInfo
for c=1,a.maxNum do
local d=a.db:getRowById(c)
d.todayRechage=a.netData.todayRechage
d["lastFinishTime"]=a.netData["lastFinishTime"]or 0
d.reciveInfo=b[c]
d.isGet=(d.reciveInfo==1)
d.curNum=#b
d.fn=function()a:resetListData()end
a.rewardInfoTable[c]=d
end
a:sortByGet(a.rewardInfoTable)
a._listViewAdapter:resetData(a.rewardInfoTable)
end
_B(_M,"sortByGet",6286)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_continue_recharge")
a:addChild(a.panel)
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ActivityContinueRechargeCell,166,5,1,166,0)
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
local b=a.db.endTime-g.timeManager:getServerTime()
local c=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
if(b<=0)then
a.Label_time:stopAllActions()
end
b=b-1
end),CCDelayTime:create(1)))
a.Label_time:runAction(c)
end
function resetItem(a)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_CONTINUERECHARGE,function()
if a._listViewAdapter then
a._listViewAdapter:selectedIndex(1)
end
end)
end
_B(_M,"createInstance",239)
function dispose(a)
a.proxy=nil
a._listViewAdapter:dispose()
a:removeBindable()
super.dispose(a)
end end)
_R("game/modules/activity/actContinueRecharge/ActivityContinueRechargeCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityContinueRechargeProxy=_RM"activity.actContinueRecharge.ActivityContinueRechargeProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActivityContinueRechargeProxy:ins()
a:initIcon()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_continueCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_rechargeNum=a.panel:getUIByName("Label_rechargeNum")
a.Label_rechargeNum:setText("")
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_progress=a.panel:getUIByName("Label_progress")
local b=a.Label_num:getPositionX()
a.Label_num:setPositionX(b+18)
local c=a.panel:getUIByName("Label_15")
b=c:getPositionX()
c:setPositionX(b+18)
b=a.Label_rechargeNum:getPositionX()
a.Label_rechargeNum:setPositionX(b+30)
a.listview=a.panel:getUIByName("ListView_2")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.img_discount=a.panel:getUIByName("Image_discountBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
end
_B(_M,"createTabEvent",4379)
function onChooseCall(a,b)
local c=b.data
local d=c.index
if c.id==string.format("actContinue_%s",a.index)then
a:onGet(d)
end
end
_B(_M,"createTabSound",3361)
function getReward(a)
if not a.reciveInfo then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CONTINUERECHARGE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actContinue_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:onGet()
end
end
g.festivalManager:updateRemoteCsv(b)
end
function onGet(a,b)
local c=function()
if b==nil then
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
else
g.rewardManager:addRewardsByFixTb({a.reward[b]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[b]})
end
if a.fn then a.fn()end
end
if b==nil then
a.proxy:getReward(a.id,nil,c)
else
a.proxy:getReward(a.id,b-1,c)
end
end
function initIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5))
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(799,60))
a:addChild(a.getIcon)
a.getIcon:setVisible(false)
end
function setData(a,b,c)
a.index=c
a.id=b["id"]
a.Label_des:setText(b["des"])
a.Label_num:setText(b["recharge_num"]*10)
a.reward=b["reward"]
a.progress=b["progress"]
a.curNum=b["curNum"]
a.discount=b["discount"]
a.ware_buy_type=b["ware_buy_type"]
if a.curNum>=a.progress then
a.curNum=a.progress
a.Label_progress:setColor(ccc3(g.qualityColourConst.getColourByQualityId(2)))
else
a.Label_progress:setColor(ccc3(0xff,0xff,0xff))
end
a.Label_progress:setText(string.format("%s/%s",a.curNum,a.progress))
a.fn=b["fn"]
local d=0
if a.ware_buy_type==2 then
d=20
end
local e={}
for f,h in ipairs(a.reward)do
local i={reward=h,max=#a.reward,type=a.ware_buy_type}
table.insert(e,i)
end
a._listViewAdapter:regUI(a.listview,ActivityItemCell,110,d,1)
a._listViewAdapter:resetData(e)
a.reciveInfo=b.reciveInfo
if(b.todayRechage)then
if g.timeUtil:checkTimeIsToday(b["lastFinishTime"])then
if c==3 and a.reciveInfo==1 then
a.Label_rechargeNum:setText(string.format(lang("activity_actContinueRecharge_1"),b.todayRechage*10))
elseif c==1 and a.reciveInfo==0 then
a.Label_rechargeNum:setText(string.format(lang("activity_actContinueRecharge_1"),b.todayRechage*10))
else
a.Label_rechargeNum:setText("")
end
else
if c==1 then
a.Label_rechargeNum:setText(string.format(lang("activity_actContinueRecharge_1"),b.todayRechage*10))
else
a.Label_rechargeNum:setText("")
end
end
end
a:setBtnState()
if not a.discount then
a.discount=0
end
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
local j=a.discount>0
a.img_discount:setVisible(j)
a.lb_discount:setVisible(j)
end
_B(_M,"setBtnState",7022,"dispose",965) end)
_R("game/modules/activity/actContinueRecharge/ActivityContinueRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getInfo(a,b)
g.network:sendMsg("activitycontinuerecharge.getInfo",
function(a,c)
b(a,c)
end,nil,true)
end
_B(_M,"onFestivalUpData",163,"regBind",6966)
function _goldAllChange(a,b)
if a.gold_all<g.mainData.userdata.gold_recharge_accum_all then
a.rechargeData["recharge_gold"]=(g.mainData.userdata.gold_recharge_accum_all-a.gold_all)/10+a.rechargeData["recharge_gold"]
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_5]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_5)
end
function onRechargeAccum(a,b)
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE)then
return
end
local c=b.data["num"]
a.rechargeData["recharge_gold"]=c+a.rechargeData["recharge_gold"]
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_5]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_5)
end
_B(_M,"essentialData",678,"getRechargeNumGold",538,"getGotRewards",1905,"getGotRewardsLength",3220)
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_CONTINUR_RECHARGE_RECEIVE_GOLD,e,{b,c})
end
function onGetReward(a,b,c,d,e)
local f=g.mainData.activityData:getContinueRechargeData()
local h=f["reciveInfo"]or{}
h[d]=1
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_31]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_31)
if e then e()end
end
function showRechargePoint(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_31)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CONTINUERECHARGE)then
return false
end
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CONTINUERECHARGE)
if not c then
return false
end
local d=g.mainData.activityData:getContinueRechargeData()
if not d then return false end
local e=d["reciveInfo"]or{}
for f,h in ipairs(e)do
if h==0 then
return true end
end
return false
end
_B(_M,"checkGetRewardByNum",1518) end)
_R("game/modules/activity/actDaily/ActDailyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActDailyRewardCell=_RM"activity.actDaily.ActDailyRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActDailyProxy=_RM"activity.actDaily.ActDailyProxy"
_B(_M,"ctor",2352,"getProxy",232)
function setData(a,b)
super.setData(a,b)
a.data=b
a.lable_desc:setText(a.data.name_des)
a.panel_item:removeAllChildren()
local c=a.panel_item:getContentSize()
local d=g.priceIconFactory:createIconByTable(a.data.reward1[1],g.priceTypeConst.TYPE_9,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
d:setAnchorPoint(ccp(0.5,0.5))
d:setPosition(ccp(c.width/2,c.height/2))
a.panel_item:addChild(d)
d:setBgVisible()
if d.lblIconNum then
d.lblIconNum:setText(a.data.reward1[1][3])
d.lblIconNum:setVisible(true)
end
local e=a.data.displayprice==0 and""or string.format(lang("translate_3116"),a.data.returnpercent)
a.lable_price:setText(e)
a.lable_price:setVisible(a.data.displayprice>0)
local f=g.SDKUtil.getPL()
local h=a.data.displayprice==0 and""or string.format(lang("translate_3117"),g.mainData.actDailyData:getPayConfigById(a.data[f]).vip_exp)
a.lable_exp:setText(h)
local i=g.mainData.actDailyData:getGoodState(a.data.id)
a.btn_get:setTouchEnabled(i==1)
a.btn_get:setVisible(i~=2)
local j=a.data.displayprice==0 and lang("ui_3418")or lang("friend_5")
if i==3 then
j=lang("ui_627")
end
a.btn_get:setTitleText(j)
local k=0
if i==3 then
k=1
end
g.util:shader(a.btn_get,k,true)
a.btn_price:setTouchEnabled(i==2)
a.btn_price:setVisible(i==2)
a.btn_price:setTitleText(string.format(lang("translate_3118"),a.data.displayprice))
a._listViewAdapter:resetData(a.data.reward2)
a._listViewAdapter:centeringContents()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_daily_recharge_itemlist")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_item")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ActDailyRewardCell,50,6,1,50,0)
a.lable_desc=a.panel:getUIByName("Label_rechargetitle")
a.panel_item=a.panel:getUIByName("Panel_item")
a.lable_price=a.panel:getUIByName("Label_price")
a.btn_get=a.panel:getUIByName("Button_lingqu")
a.btn_price=a.panel:getUIByName("Button_price")
a.lable_exp=a.panel:getUIByName("Label_jingyan")
local b={
{a.lable_desc,"91422e"},
{a.lable_price,"4f2000"},
{a.lable_exp,"4f2000"}
}
for c,d in ipairs(b)do
g.util.addLabelStrokeHex(d[1],d[2])
end
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function purchaseCallF(a)
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local b=string.format("dailyDiscount %s",a.data.id)
ConsoleProxy:ins():sendCommand(b)
else
local c="04"
local d=a.data[g.SDKUtil.getPL()]
local e=4
local f=g.databaseManager.payReader:getRowById(d)
if g.mainData.bagData:getNumByTempId(f.moneytransferticket)>0 or g.mainData.bagData:getNumByTempId(f.moneytransferticket2)>0 then
return a.proxy:useVoucher(a.data.id)
end
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,a.data.id,d})
end
end
function createTabSound(a)
local b={}
b["Button_lingqu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_price"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_lingqu"]=function()
a.proxy:sendGetReward(a.data)
end
b["Button_price"]=function()
a:purchaseCallF()
end
return b
end
_B(_M,"dispose",2062) end)
_R("game/modules/activity/actDaily/ActDailyGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActDailyProxy=_RM"activity.actDaily.ActDailyProxy"
ActDailyGiftItem=_RM"activity.actDaily.ActDailyGiftItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActDailyProxy:ins()
a:addNoter()
a:initLayout()
end
_B(_M,"addNoter",2,"removeNoter",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_daily_recharge_pointcell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_condition=a.panel:getUIByName("Label_condition")
a.Label_progress=a.panel:getUIByName("Label_progress")
a.ListView_item=a.panel:getUIByName("ListView_item")
a.Button_get=a.panel:getUIByName("Button_get")
a.Image_finish=a.panel:getUIByName("Image_finish")
a:initListView()
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_item,ActDailyGiftItem,112,-10,1,112,0)
end
function refreshUI(a)
local b=g.mainData.actDailyData.rechargeSum
a.Label_condition:setText(string.format(lang("translate_3330"),a.data.name))
a.Label_progress:setText(b.."/"..a.data.point)
a._listViewAdapter:resetData(a.data.reward1)
a.Button_get:setVisible(false)
a.Image_finish:setVisible(false)
local c=g.mainData.actDailyData.rechargePointRec[a.data.id]
if c==3 then
a.Button_get:setVisible(false)
a.Image_finish:setVisible(true)
else
a.Button_get:setVisible(true)
a.Image_finish:setVisible(false)
end
if c==2 then
a.Button_get:setTouchEnabled(true)
g.util:shader(a.Button_get,0)
else
a.Button_get:setTouchEnabled(false)
g.util:shader(a.Button_get,1,true)
end
end
function setData(a,b,c)
if not b then
return
end
a.data=b
a.index=c
a:refreshUI()
end
function getReward(a)a.proxy:csRecRechargeReward(a.data.id,a.data.reward1,function(...)end)end
function _creatEventTb(a)
local b={}
b.Button_get=function()a:getReward()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/activity/actDaily/ActDailyGiftItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",982,"initlayout",2)
function setData(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
a._icon:setPositionY(10)
a:addChild(a._icon)
if b.effect then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="touxiangkuang_up"
c.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.effectSprite:setScale(0.8)
a._icon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actDaily/ActDailyPageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActDailyProxy=_RM"activity.actDaily.ActDailyProxy"
_B(_M,"ctor",2352,"getProxy",232)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=g.mainData.actDailyData:getRedByPageId(a.data.id)
a.panel_item:setVisible(d)
local e=g.mainData.actDailyData:getCurPageID()
a.button_benefit:setTouchEnabled(a.data.id~=e)
a.button_benefit:setBright(a.data.id~=e)
a.button_benefit:setTitleText(a.data.title)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_daily_recharge_main_cell")
a:addChild(a.panel)
a.button_benefit=a.panel:getUIByName("Button_benefit_type")
a.panel_item=a.panel:getUIByName("Image_red")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_benefit_type"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_benefit_type"]=function()
g.mainData.actDailyData:setCurPageID(a.data.id)
sendNotification(g.noteConst.NOTE_DAILY_REFRESH,{info=a.data})
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actDaily/ActDailyPanel",function(...) module(...,_SU"BaseUI",_PS)
ActDailyProxy=_RM"activity.actDaily.ActDailyProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActDailyCell=_RM"activity.actDaily.ActDailyCell"
ActDailyPageCell=_RM"activity.actDaily.ActDailyPageCell"
ActDailyShopCell=_RM"activity.actDaily.ActDailyShopCell"
ActDailyGiftCell=_RM"activity.actDaily.ActDailyGiftCell"
_B(_M,"ctor",3817,"getProxy",232)
function dataReady(a)
a:initlayout()
a:setListView()
a:initData()
a:addNoter()
a:refreshUI()
end
function initData(a)a.pageArray=g.mainData.actDailyData:getPageArray()end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_daily_recharge_main")
a:addChild(a.layout)
a.Label_shuaxin=a.layout:getUIByName("Label_shuaxin")
a.Label_scoreNum=a.layout:getUIByName("Label_jifen")
a.Btn_recharge=a.layout:getUIByName("Button_buy")
a.Btn_recieve=a.layout:getUIByName("Button_lingqu")
a.Image_yilingqu=a.layout:getUIByName("Image_yilingqu")
a.Label_tip=a.layout:getUIByName("Label_weijihuo")
a.Image_shopbg=a.layout:getUIByName("Image_shopbg")
a.Image_giftbg=a.layout:getUIByName("Image_giftbg")
a.Btn_recharge:enableTitleStroke(ccc3(130,61,15),2,true)
a.Btn_recieve:enableTitleStroke(ccc3(130,61,15),2,true)
g.util.addLabelStrokeHex(a.Label_shuaxin,"000000")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function setListView(a)
a.ListView_page=a.layout:getUIByName("ListView_title")
a._listViewPageAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPageAdapter:regUI(a.ListView_page,ActDailyPageCell,155,5,1,60,0)
a.ListView_task=a.layout:getUIByName("ListView")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_task,ActDailyCell,180,30,1,270,0)
a.ListView_shop=a.layout:getUIByName("ListView_shop")
a._listVieShopAdapter=ListViewWithBaseCellAdapter:new()
a._listVieShopAdapter:regUI(a.ListView_shop,ActDailyShopCell,95,10,1,578,0)
a.ListView_gift_item=a.layout:getUIByName("ListView_gift_item")
a._listVieGiftAdapter=ListViewWithBaseCellAdapter:new()
a._listVieGiftAdapter:regUI(a.ListView_gift_item,ActDailyGiftCell,140,5)
end
function refreshUI(a,b)
a.Label_scoreNum:setText(string.format(lang("translate_3119"),g.mainData.actDailyData:getGoldNum()))
local c=g.mainData.actDailyData:getPageArray()
local d=(b and b.data and b.data.info)and b.data.info.desc or c[1].desc
a.Label_shuaxin:setText(d)
a._listViewPageAdapter:resetData(c)
local e=(b and b.data and b.data.info)and b.data.info.id or g.mainData.actDailyData:getCurPageID()
a.ListView_task:setVisible(e~=4 and e~=5)
a.ListView_shop:setVisible(e==4)
a.Image_shopbg:setVisible(e==4)
a.Image_giftbg:setVisible(e==5)
local f=a._listViewTaskAdapter
if e==4 then
f=a._listVieShopAdapter
end
if e==5 then
f=a._listVieGiftAdapter
end
local h=g.mainData.actDailyData:getBuyGood()
if e==5 then
local i=g.mainData.actDailyData:sortUIData(h[e])
f:resetData(i)
else
f:resetData(h[e])
end
f:centeringContents()
local j=g.mainData.actDailyData:getSpecialArray()
local k=g.mainData.actDailyData:getCanDayBuy()
a.Btn_recharge:setVisible(k and e==1)
a.Btn_recharge:setTitleText(j.name_des)
local l=lang("ui_1011")
local m=true
local n=true
local o=false
local p=0
if g.mainData.actDailyData:getTodayRecSate()then
l=lang("translate_3120")
p=1
m=false
n=true
end
if g.mainData.actDailyData:getTodayAllRec()and not g.mainData.actDailyData:getTodayRecSate()then
m=false
n=true
o=true
l=lang("ui_627")
p=1
end
a.Btn_recieve:setVisible(not k and e==1 and not o)
a.Btn_recieve:setTouchEnabled(m)
a.Btn_recieve:setTitleText(l)
a.Btn_recieve:setBright(n)
a.Image_yilingqu:setVisible(o and e==1)
g.util:shader(a.Btn_recieve,p,true)
local q=lang("ui_3792")
if not k then
q=string.format(lang("translate_3121"),g.mainData.actDailyData:getRecGoodDay(),j.timeexpire)
end
a.Label_tip:setVisible(e==1)
a.Label_tip:setText(q)
g.mainData.actDailyData:updataRedPoint()
end
function createTabSound(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_lingqu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function purchaseCallF(a)
local b=g.mainData.actDailyData:getSpecialArray()
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local c=string.format("dailyDiscount %s",b.id)
ConsoleProxy:ins():sendCommand(c)
else
local d="04"
local e=b[g.SDKUtil.getPL()]
local f=4
local h=g.databaseManager.payReader:getRowById(e)
if g.mainData.bagData:getNumByTempId(h.moneytransferticket)>0 or g.mainData.bagData:getNumByTempId(h.moneytransferticket2)>0 then
return a.proxy:useVoucher(b.id)
end
g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),d,h.title,h.currency_name,h.des,{f,b.id,e})
end
end
function createEventTable(a)
local b={}
b["Button_buy"]=function()
if g.mainData.actDailyData:getTodayRec()then
g.alertManager:showAlert(lang("translate_3122"),function(...)
a:purchaseCallF()
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
else
a:purchaseCallF()
end
end
b["Button_lingqu"]=function()
a.proxy:sendOneKeyGet()
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_DAILY_REFRESH,a.refreshUI,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_DAILY_REFRESH,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function removeListView(a)
a._listViewTaskAdapter:dispose()
a._listViewAdapter=nil
a._listViewPageAdapter:dispose()
a._listViewPageAdapter=nil
a._listVieShopAdapter:dispose()
a._listVieShopAdapter=nil
a._listVieGiftAdapter:dispose()
a._listVieGiftAdapter=nil
end
_B(_M,"createInstance",239,"dispose",1683) end)
_R("game/modules/activity/actDaily/ActDailyProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actDailyData}end
_B(_M,"_moduleRequestMethodName",2,"parseData",36)
function sendGetReward(a,b)
if not g.mainData.actDailyData:isOpen()then
return
end
local c={}
for d=1,2 do
for e,f in ipairs(b[string.format("reward%d",d)])do
c[#c+1]=f
end
end
if g.util:checkBagsFullByRewards(c)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_DAILY_REC_REWARD,function(a,d)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(c,false)
g.mainData.actDailyData:setGetArray(b.id)
if not g.mainData.actDailyData:getCanDayBuy()and g.mainData.actDailyData:getTodayAllRec()then
g.mainData.actDailyData:setRecGoodDay()
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_DAILY_REFRESH)
end
end,{tonumber(b.id)})
end
function sendOneKeyGet(a)
if not g.mainData.actDailyData:isOpen()then
return
end
local b,c=g.mainData.actDailyData:getOneKeyReward()
if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_DAILY_REC_KEY_REWARD,function(a,d)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(b,false)
for e,f in ipairs(c)do
g.mainData.actDailyData:setGetArray(f)
end
g.mainData.actDailyData:setRecGoodDay()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.util:mergeRewards(b))
sendNotification(g.noteConst.NOTE_DAILY_REFRESH)
end
end,{})
end
function useVoucher(a,b)
if not g.mainData.actDailyData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_DAILY_USRE_VOUCHER,function(a,b)
end,{b})
end
function sendChangeReward(a,b,c)
if not g.mainData.actDailyData:isOpen()then
return
end
local d={{b.item_id_num[1][1],b.item_id_num[1][2],b.item_id_num[1][3]*c}}
if g.util:checkBagsFullByRewards(d)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_DAILY_REC_RED_REWARD,function(a,e)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(d,false)
g.mainData.actDailyData:setExchangeNum(b.id,c)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
sendNotification(g.noteConst.NOTE_DAILY_REFRESH)
end
end,{tonumber(b.id),c})
end
function csRecRechargeReward(a,b,c)
g.network:sendMsg(g.netConst.CS_DAILY_REC_RECHARGE_REWARD,function(a,d)
if a=="not enough"then
g.alertSuspend:showAlert(lang("translate_3357"))
return
end
if a=="ok"then
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
g.mainData.actDailyData.rechargePointRec[b]=3
sendNotification(g.noteConst.NOTE_DAILY_REFRESH)
end
end,{b})
end end)
_R("game/modules/activity/actDaily/ActDailyRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActDailyProxy=_RM"activity.actDaily.ActDailyProxy"
_B(_M,"ctor",2352,"getProxy",232)
function setData(a,b)
super.setData(a,b)
a.data=b
a.iconPanel:removeAllChildren()
local c=g.priceTypeConst.TYPE_1
local d=14
local e=false
if g.mainData.actDailyData:getCurPageID()==4 then
c=g.priceTypeConst.TYPE_3
d=20
e=true
end
local f=g.priceIconFactory:createIconByTable(a.data,c,true,g.priceTypeConst.TIPS_TYPE_CLICK,e,true)
f:setAnchorPoint(ccp(0,0))
f:setPosition(ccp(0,0))
a.iconPanel:addChild(f)
if f.lbName then
f.lbName:setPosition(ccp(0,0))
f.lbName:setFontSize(16)
f.lbName:setAnchorPoint(CCPoint(0,0))
end
if f.setNumFontSize then
f:setNumFontSize(d)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_daily_recharge_exchange_cell")
a:addChild(a.panel)
a.iconPanel=a.panel:getUIByName("Panel_item")
end
_B(_M,"removeArmature",2235,"createArmature",6204,"dispose",224) end)
_R("game/modules/activity/actDaily/ActDailyShopCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActDailyRewardCell=_RM"activity.actDaily.ActDailyRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActDailyProxy=_RM"activity.actDaily.ActDailyProxy"
_B(_M,"ctor",2352,"getProxy",232)
function setData(a,b)
super.setData(a,b)
a.data=b
a.panel_item:removeAllChildren()
local c=a.panel_item:getContentSize()
local d=g.priceIconFactory:createIconByTable(a.data.need_item[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
d:setAnchorPoint(ccp(0.5,0.5))
d:setPosition(ccp(c.width/2,c.height/2))
a.panel_item:addChild(d)
local e=g.mainData.actDailyData:getExchangeNum(a.data.id)<a.data.degree and
g.mainData.actDailyData:getGoldNum()>=a.data.need_item[1][3]
a.btn_get:setTouchEnabled(e)
local f=1
if e then
f=0
end
g.util:shader(a.btn_get,f,true)
a._listViewAdapter:resetData(a.data.item_id_num)
a:createTitle(a.panel_des)
end
function createTitle(a,b)
b:removeAllChildren()
local c={["type"]=2,["fontSize"]=22,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local d=string.format("<tp=2,c=946245,>%s:@|<tp=2,c=946245,>%d/@|<tp=2,c=946245,>%d@|",a.data.item_refresh_des,g.mainData.actDailyData:getExchangeNum(a.data.id),a.data.degree)
local e,f=g.richTextUtil:hypertextToTable(d)
local h=g.richTextUtil:createRichTextFromTable(e,nil,c)
h:setAnchorPoint(CCPoint(0,0))
b:addChild(h)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_daily_recharge_exchange")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ActDailyRewardCell,100,6,1,100,0)
a.panel_item=a.panel:getUIByName("Panel_item_main")
a.panel_des=a.panel:getUIByName("Panel_timedes")
a.btn_get=a.panel:getUIByName("Button_get")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1945)
function createEventTable(a)
local b={}
b["Button_get"]=function()
a.proxy:sendChangeReward(a.data,1)
end
return b
end
_B(_M,"dispose",2062) end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawBatchBuyPanel",function(...) module(...,_SU"BatchBuyPanel",_PS)
ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"
function ctor(a,b,c)
a.proxy=ActDailyFundDrawProxy:ins()
local d,e=g.databaseManager.currentConfigReader:getActDailyFundCost()
local f=g.mainData.bagData:getNumByTempId(c.id)
local h={}
h[1]=g.priceTypeConst.ITEM
h[2]=c.id
h[3]=f
a._id=c.id
a._canBuyNum=e-g.mainData.actDailyFundDrawSaleData:getTicketNum()
a._priceType=d[1][1]
a._priceNum=d[1][3]
a._priceId=c.priceId or 0
a._rewardData=h
a._notLimit=e-g.mainData.actDailyFundDrawSaleData:getTicketNum()
a._itemType=h[1]
a._itemTid=h[2]
a._itemNum=h[3]
a.flag=c.flag
a:init()
end
function initPanelData(a)super.initPanelData(a)a.icon.lblIconNum:setVisible(false)end
_B(_M,"setTodayBuyLabel",5033)
function buy(a)
local b=a._pageNavigator:getCurrentPage()
if a:getBuyNums()<=0 then
return g.alertSuspend:showAlert(lang("world_team_23"))
end
if a:getBuyTimes()<=0 then
return g.alertSuspend:showAlert(lang("boss_33"))
end
a.proxy:sendBuyTicket(a._id,b,a._priceNum*b,function()
a:close()
end)
end
function getName(a)return g.panelNameConst.actDailyFundDrawBatchBuyPanel end end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawChargePanel",function(...) module(...,_SU"BaseUI",_PS)
ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActDailyFundDrawChargeCell=_RM"activity.actDailyFundDraw.cell.ActDailyFundDrawChargeCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a:initData()
a:initlayout()
a:addNoter()
a:refresh()
end
function initData(a)
a.proxy=ActDailyFundDrawProxy:ins()
a.chargeList=g.mainData.actDailyFundDrawChargeData:getChargeItemInfo()
a.curTab=1
a.image_box={}
a.button_cost={}
a.label_cost={}
a.label_cost_select={}
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_charge")
a:addChild(a.layout)
a.label_rewardDes=a.layout:getUIByName("Label_rewardDes")
a.label_imitNum=a.layout:getUIByName("Label_limitNum")
for b=1,5 do
a.image_box[b]=a.layout:getUIByName(string.format("Image_box_%d",b))
a.button_cost[b]=a.layout:getUIByName(string.format("Button_cost_%d",b))
a.label_cost[b]=a.layout:getUIByName(string.format("Label_cost_%d",b))
a.label_cost_select[b]=a.layout:getUIByName(string.format("Label_cost_%d_select",b))
a.label_cost[b]:setText(string.format(lang("translate_3118"),a.chargeList[b].price))
a.label_cost_select[b]:setText(string.format(lang("translate_3118"),a.chargeList[b].price))
end
a.ListView_reward=a.layout:getUIByName("ListView_reward")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_reward,ActDailyFundDrawChargeCell,80,5,1,80,5)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refresh(a)
local b=a.chargeList[a.curTab]
a.label_rewardDes:setText(b.charge_reward_des)
local c=b.charge_buy_times-g.mainData.actDailyFundDrawChargeData:getBuyList(b.id)
a.label_imitNum:setText(string.format(lang("translate_3731"),c,b.charge_buy_times))
for d=1,5 do
a.image_box[d]:setVisible(d==a.curTab)
a.button_cost[d]:setTouchEnabled(d~=a.curTab)
a.button_cost[d]:setBright(d~=a.curTab)
a.label_cost[d]:setVisible(d~=a.curTab)
a.label_cost_select[d]:setVisible(d==a.curTab)
end
a._listViewRewardAdapter:resetData(b.charge_reward_content)
a._listViewRewardAdapter:centeringContents()
end
function createTabSound(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,5 do
b[string.format("Button_cost_%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
b["Button_buy"]=function()
a:purchaseCallF()
end
for c=1,5 do
b[string.format("Button_cost_%d",c)]=function()
a.curTab=c
a:refresh()
end
end
return b
end
function purchaseCallF(a)
if not g.mainData.actDailyFundDrawData:isOpen()then
return
end
local b=a.chargeList[a.curTab]
if g.mainData.actDailyFundDrawChargeData:getBuyList(b.id)>=b.charge_buy_times then
return g.alertSuspend:showAlert(lang("translate_3732"))
end
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local c=string.format("buyDailyFundDraw %s",b.id)
ConsoleProxy:ins():sendCommand(c)
else
local d="04"
local e=b[g.SDKUtil.getPL()]
local f=13
local h=g.databaseManager.payReader:getRowById(e)
if g.mainData.bagData:getNumByTempId(h.moneytransferticket)>0 then
return a.proxy:useVoucher(b.id)
end
g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),d,h.title,h.currency_name,h.des,{f,b.id,e})
end
end
function addNoter(a)regNotification(g.noteConst.NOTE_DAILYFUNDRAW_CHARGE_CHANGE,a.refresh,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DAILYFUNDRAW_CHARGE_CHANGE,a)end
_B(_M,"createInstance",239,"dispose",994) end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawPanel",function(...) module(...,_SU"BasePanel",_PS)
ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"
ActDailyFundDrawSalePanel=_RM"activity.actDailyFundDraw.ActDailyFundDrawSalePanel"
ActDailyFundDrawSignPanel=_RM"activity.actDailyFundDraw.ActDailyFundDrawSignPanel"
ActDailyFundDrawChargePanel=_RM"activity.actDailyFundDraw.ActDailyFundDrawChargePanel"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
function ctor(a)
super.ctor(a)
g.mainData.actDailyFundDrawData:resetState()
a.proxy=ActDailyFundDrawProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a.item={}
a.curPage=1
a:initlayout()
a:addNoter()
a:refreshUI()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_main")
a:addWidget(a.layout)
a.panel_show=a.layout:getUIByName("Panel_show")
a.button_draw=a.layout:getUIByName("Button_draw")
a.label_drawName=a.layout:getUIByName("Label_drawName")
a.label_drawName_select=a.layout:getUIByName("Label_drawName_select")
a.button_dailyFund=a.layout:getUIByName("Button_dailyFund")
a.label_dailyFundName=a.layout:getUIByName("Label_dailyFundName")
a.label_dailyFundName_select=a.layout:getUIByName("Label_dailyFundName_select")
a.button_charge=a.layout:getUIByName("Button_charge")
a.label_chargeName=a.layout:getUIByName("Label_chargeName")
a.label_chargeName_select=a.layout:getUIByName("Label_chargeName_select")
local b=g.mainData.actDailyFundDrawData:getData().drawItem
a._resourcesUI=ResourcesFreeCombineUI:new()
a.layout:addChild(a._resourcesUI)
a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,b[1][2]},g.priceTypeConst.GOLD},nil,true)
a.image_red_draw=a.layout:getUIByName("Image_red_draw")
a.image_red_dailyFund=a.layout:getUIByName("Image_red_dailyFund")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a)
local b={ActDailyFundDrawSalePanel,ActDailyFundDrawSignPanel,ActDailyFundDrawChargePanel}
if not a.item[a.curPage]then
a.item[a.curPage]=b[a.curPage]:new()
a.panel_show:addChild(a.item[a.curPage])
end
for c,d in ipairs(b)do
if a.item[c]then
a.item[c]:setVisible(c==a.curPage)
end
end
if a.curPage==2 then
a.item[a.curPage]:refresh()
end
a.button_draw:setTouchEnabled(a.curPage~=1)
a.button_draw:setBright(a.curPage~=1)
a.label_drawName:setVisible(a.curPage~=1)
a.label_drawName_select:setVisible(a.curPage==1)
a.button_dailyFund:setTouchEnabled(a.curPage~=2)
a.button_dailyFund:setBright(a.curPage~=2)
a.label_dailyFundName:setVisible(a.curPage~=2)
a.label_dailyFundName_select:setVisible(a.curPage==2)
a.button_charge:setTouchEnabled(a.curPage~=3)
a.button_charge:setBright(a.curPage~=3)
a.label_chargeName:setVisible(a.curPage~=3)
a.label_chargeName_select:setVisible(a.curPage==3)
a.image_red_draw:setVisible(g.mainData.actDailyFundDrawSaleData:canLottery())
a.image_red_dailyFund:setVisible(g.mainData.actDailyFundDrawData:canGetSignReward())
end
function addNoter(a)
regNotification(g.noteConst.NOTE_DAILYFUNDRAW_SIGN_CHANGE,a.refreshUI,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_DAILYFUNDRAW_SIGN_CHANGE,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"removeResourcesUI",2118)
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_draw"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dailyFund"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_charge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_draw"]=function()
a.curPage=1
a:refreshUI()
end
b["Button_dailyFund"]=function()
a.curPage=2
a.proxy:getPoolInfo(function()
a:refreshUI()
end)
end
b["Button_charge"]=function()
a.curPage=3
a:refreshUI()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,111)
end
return b
end
function dispose(a)
a:removeResourcesUI()
a:removeNoter()
for b=1,3 do
if a.item[b]then
a.item[b]:dispose()
a.item[b]:removeFromParentAndCleanup(true)
a.item[b]=nil
end
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.actDailyFundDrawPanel end end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil curSelectId=nil itemId=nil passAction=true
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actDailyFundDrawData,g.mainData.actDailyFundDrawSaleData,g.mainData.actDailyFundDrawChargeData}end
_B(_M,"_moduleRequestMethodName",2,"parseData",36)
function useVoucher(a,b)if not g.mainData.actDailyFundDrawData:isOpen()then return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_CHARGEUSE_VOUCHER,function(a,b)end,{b})end
_B(_M,"updataRedPoint",529)
if not _patchedDeepAudit3V1_scripts_game_modules_activity_actDailyFundDraw_ActDailyFundDrawProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_actDailyFundDraw_ActDailyFundDrawProxy_lua=true function sendLottery(a,b)if not g.mainData.actDailyFundDrawData:isOpen()then return end if not g.mainData.actDailyFundDrawSaleData:canLottery()then local c=g.mainData.actDailyFundDrawData:getData().drawItem g.moduleManager.open(g.panelNameConst.actDailyFundDrawBatchBuyPanel,{id=c[1][2]})return end if not g.mainData.actDailyFundDrawSaleData:getSelectState()then g.alertSuspend:showAlert(lang"translate_3733")return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_LOTTERY,function(c)if c=="ticket not enough"then g.alertSuspend:showAlert(lang"translate_3734")return end if type(c)~="table"or not c.pos then return end local d=c.pos local e=1 local f=g.mainData.actDailyFundDrawSaleData:getaleItemList()if not f or not f[d]then return end if f[d].rewardType==1 then e=g.mainData.actDailyFundDrawSaleData:getSelectId(d)end g.mainData.actDailyFundDrawSaleData:setRewardNum(d,e)g.mainData.actDailyFundDrawSaleData:setAllRewardNum(d,e)g.mainData.actDailyFundDrawSaleData:setLotteryNum()local h=0 if f[d].shelfType==1 then h=1 elseif f[d].shelfType==2 then h=2 elseif f[d].shelfType==3 then h=-1 end if f[d].shelfType==4 then g.mainData.actDailyFundDrawSaleData:resetLotteryNum()g.mainData.actDailyFundDrawSaleData:resetGetRewardNum()g.mainData.actDailyFundDrawSaleData:setCurRound()h=-g.mainData.actDailyFundDrawSaleData:getCurFloor()end g.mainData.actDailyFundDrawSaleData:setCurFloor(h)if b then b(d,f[d].reward[e])end a:updataRedPoint()end,{})end function sendSignReward(a)if not g.mainData.actDailyFundDrawData:isOpen()then return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_RECEIVEFUND,function(b)if type(b)~="table"then return end g.mainData.actDailyFundDrawData:setGainReward(b)local c={}for d,e in ipairs(b.fund_prin or{})do c[#c+1]=e end for f,h in ipairs(b.fund_own or{})do c[#c+1]=h end if#c>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)end sendNotification(g.noteConst.NOTE_DAILYFUNDRAW_SIGN_CHANGE)a:updataRedPoint()end,{})end function sendSign(a,b)if not g.mainData.actDailyFundDrawData:isOpen()then return end local c=g.mainData.actDailyFundDrawData:getData()if g.mainData.userdata:getGoldRecharge()<c.fundBuyCost[1][3]then g.alertSuspend:showAlert(lang"world_team_23")return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_sign,function(d)if d=="day already gone"then g.alertSuspend:showAlert(lang"translate_3735")return end if type(d)~="table"then return end g.mainData.actDailyFundDrawData:setSignList(b)g.mainData.actDailyFundDrawData:setFundRebate(d.fund_rebate)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c.dailyBuyItem)sendNotification(g.noteConst.NOTE_DAILYFUNDRAW_SIGN_CHANGE)a:updataRedPoint()end,{tonumber(b)})end function sendBuyTicket(a,b,c,d,e)if not g.mainData.actDailyFundDrawData:isOpen()then return end local f={g.priceTypeConst.ITEM,b,c}if g.util:checkBagsFullByRewards{f}then g.alertSuspend:showAlert(lang"translate_1714")return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_BUYTICKET,function(b)if b=="err"or b=="fail"or b==false then return end g.mainData.actDailyFundDrawSaleData:addTicketNum(c)g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,d}g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{f})if e then e()end a:updataRedPoint()end,{c})end function sendSelect(a)if not g.mainData.actDailyFundDrawData:isOpen()then return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_CHOOSEITEM,function(b)if b=="err"or b=="fail"or b==false then return end g.mainData.actDailyFundDrawSaleData:setSelectId(a.itemId,a.curSelectId)sendNotification(g.noteConst.NOTE_DAILYFUNDRAW_SALE_CHANGE)end,{a.itemId,a.curSelectId})end function getPoolInfo(a,b)if not g.mainData.actDailyFundDrawData:isOpen()then return end g.network:sendMsg(g.netConst.CS_DAILYFUNDRAW_GETPOOL_INFO,function(a)if type(a)~="table"then return end g.mainData.actDailyFundDrawData:setFundSum(a.fund_sum)g.mainData.actDailyFundDrawData:setfundOwn(a.fund_own)if b then b()end end,{})end end end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawSalePanel",function(...) module(...,_SU"BaseUI",_PS)ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"ActDailyFundDrawSaleItem=_RM"activity.actDailyFundDraw.cell.ActDailyFundDrawSaleItem"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"
function ctor(a)super.ctor(a)g.mainData.actDailyFundDrawSaleData:resetState()a.proxy=ActDailyFundDrawProxy:ins()a:dataReady()end
function getProxy(a)return ActDailyFundDrawProxy:ins()end
function initlayout(a)a.layout=g.baseJsonUI:new"UI_activity_draw"a:addChild(a.layout)a.label_time=a.layout:getUIByName"Label_time"a.label_round=a.layout:getUIByName"Label_1"a.label_total=a.layout:getUIByName"Label_2"a.label_total:setText(g.mainData.actDailyFundDrawData:getData().totalRound)a.imageFloor={}for b=1,6 do a.imageFloor[b]=a.layout:getUIByName(string.format("Image_select_floor%d",b))end a.label_drawCost=a.layout:getUIByName"Label_drawCost"a.image_null=a.layout:getUIByName"Image_null"a.image_select=a.layout:getUIByName"Image_select"a.image_select:setVisible(false)a.itemList=g.mainData.actDailyFundDrawSaleData:getaleItemList()a.nodeList={}a.imageList={}for c,d in ipairs(a.itemList)do a.nodeList[c]=a.layout:getUIByName(string.format("Panel_node_%d",c))a.imageList[c]=a.layout:getUIByName(string.format("Image_shelf_%d",c))a.imageList[c]:setTouchEnabled(false)end a.image_red=a.layout:getUIByName"Image_red"a.button_draw=a.layout:getUIByName"Button_draw"a.isAction=false a.checkBox_tiaoguo=a.layout:getUIByName"CheckBox_skipAnimation"local function e(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then a.proxy.passAction=true elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.passAction=false end a.checkBox_tiaoguo:setSelectedState(a.proxy.passAction)end a.checkBox_tiaoguo:setSelectedState(a.proxy.passAction)a.checkBox_tiaoguo:addEventListenerCheckBox(e)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())end
function _doAction(a,b,c)a.button_draw:setTouchEnabled(false)a.image_select:setVisible(true)a.image_select:setPosition(ccp(a.imageList[b]:getPosition()))a:_actionCallFun()if true then return end end
function delayAction(a)a:_actionCallFun()end
function initTimerManager(a)if not a.isAction then return end local b=a.image_null:getPositionX()local c=a.boxList[a.curFloor]local d=b%(#c*a.offest)local e=math.floor(b/(#c*a.offest))local f=math.floor(d/a.offest)+1 a.image_select:setPosition(ccp(a.imageList[c[f]]:getPosition()))a.image_select:setVisible(true)if e==2 and f>=a.index then a.isAction=false a:delayAction()end end
function refresh(a)local b for c,d in ipairs(a.nodeList)do d:removeAllChildren()b=a.itemList[c].reward[1]if a.itemList[c].rewardType==1 then a.imageList[c]:setTouchEnabled(true)local e=g.mainData.actDailyFundDrawSaleData:getSelectId(c)if e~=0 then b=a.itemList[c].reward[e]a:_createIcon(d,b,a.itemList[c])end else a:_createIcon(d,b,a.itemList[c])end end a.label_round:setText(g.mainData.actDailyFundDrawSaleData:getCurRound())for f=1,6 do a.imageFloor[f]:setVisible(g.mainData.actDailyFundDrawSaleData:getCurFloor()==f)end local h=g.mainData.actDailyFundDrawSaleData:getDrawCost()a.label_drawCost:setText(string.format("X%d",h))a:updateRed()end
function updateRed(a)a.image_red:setVisible(g.mainData.actDailyFundDrawSaleData:canLottery())end
function _createIcon(a,b,c,d)local e=b:getContentSize()local f=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)f:setAnchorPoint(ccp(.5,.5))f:setPosition(ccp(e.width/2,e.height/2))b:addChild(f)if f.lblIconNum then f.lblIconNum:setText(c[3])f.lblIconNum:setVisible(true)end local h=ActDailyFundDrawSaleItem:new{data=d}b:addChild(h)end
function initTimer(a)local b=g.mainData.actDailyFundDrawData:getActStageForTime()a.label_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end
function _lessTimerChangeFunc(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_DAILYFUNDRAW)then return lang"newYear_5"end return g.timeUtil:getDayTimeStringBySecond(b)end
_B(_M,"_lessTimerComplete",168,"removeTime",2120,"removeTimerManager",2578)
function createTabSound(a)local b={}b.Button_draw=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b.Button_draw=function()a.curFloor=g.mainData.actDailyFundDrawSaleData:getCurFloor()a.proxy:sendLottery(function(b,c)a.getReward=c a:_doAction(b)end)end for c,d in ipairs(a.itemList)do b[string.format("Image_shelf_%d",c)]=function()g.moduleManager.open(g.panelNameConst.actDailyFundDrawSelectPanel,{id=c})end end return b end
function addNoter(a)regNotification(g.noteConst.NOTE_DAILYFUNDRAW_SALE_CHANGE,a.refresh,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRed,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DAILYFUNDRAW_SALE_CHANGE,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
_B(_M,"createInstance",239)
function dispose(a)a:removeTime()a:removeTimerManager()a:removeNoter()super.dispose(a)end
if not _patchedDeepAudit3V1_scripts_game_modules_activity_actDailyFundDraw_ActDailyFundDrawSalePanel_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_actDailyFundDraw_ActDailyFundDrawSalePanel_lua=true function dataReady(a)a:initlayout()a:initTimer()a:addNoter()a:refresh()end function _actionCallFun(a)local b=function()if a.image_select and not tolua.isnull(a.image_select)then a.image_select:setVisible(false)end if a.button_draw and not tolua.isnull(a.button_draw)then a.button_draw:setTouchEnabled(true)end sendNotification(g.noteConst.NOTE_DAILYFUNDRAW_RED_CHANGE)end if a.getReward then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items={a.getReward},closeCb=b})else b()end a:refresh()end end end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"
ActDailyFundDrawSelectcell=_RM"activity.actDailyFundDraw.cell.ActDailyFundDrawSelectCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)
super.ctor(a)
a:initData(c)
a:initlayout()
a:addNoter()
a:refresh()
end
function initData(a,b)
a.proxy=ActDailyFundDrawProxy:ins()
a.id=b.id
a.proxy.itemId=b.id
a.proxy.curSelectId=nil
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_rewardSelect")
a:addWidget(a.layout)
a.ListView_select=a.layout:getUIByName("ListView_reward")
a._listViewSelectAdapter=ListViewWithBaseCellAdapter:new()
a._listViewSelectAdapter:regUI(a.ListView_select,ActDailyFundDrawSelectcell,190,5,1,200,0)
a:setOutSideClose(true)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refresh(a)
a._listViewSelectAdapter:resetData(g.mainData.actDailyFundDrawSaleData:getSelectRewrd(a.id))
a._listViewSelectAdapter:centeringContents()
end
_B(_M,"createTabSound",3342)
function createEventTable(a)
local b={}
b["Button_cancel"]=function()
a:close()
end
b["Button_confirm"]=function()
local b=g.mainData.actDailyFundDrawSaleData:getSelectId(a.id)
if not a.proxy.itemId or(not a.proxy.curSelectId and b==0)then
return g.alertSuspend:showAlert(lang("translate_3727"))
end
if not a.proxy.curSelectId or(a.proxy.curSelectId and a.proxy.curSelectId==b)then
return a:close()
end
a.proxy:sendSelect()
a:close()
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_DAILYFUNDRAW_SALE_SELECT_CHANGE,a.refresh,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_DAILYFUNDRAW_SALE_SELECT_CHANGE,a)
end
_B(_M,"dispose",994)
function getName(a)return g.panelNameConst.actDailyFundDrawSelectPanel end end)
_R("game/modules/activity/actDailyFundDraw/ActDailyFundDrawSignPanel",function(...) module(...,_SU"BaseUI",_PS)
ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"
ActDailyFundDrawSigncell=_RM"activity.actDailyFundDraw.cell.ActDailyFundDrawSignCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActDailyFundDrawProxy:ins()
a:dataReady()
end
function resetState(a)g.mainData.actDailyFundDrawData:resetState()end
function dataReady(a)
a:initlayout()
a:refresh()
a:addNoter()
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_dailyFund")
a:addChild(a.layout)
a.label_time=a.layout:getUIByName("Label_time")
a.panel_principal=a.layout:getUIByName("Panel_principal")
a.panel_bonus=a.layout:getUIByName("Panel_bonus")
a.label_num=a.layout:getUIByName("Label_num")
a.button_gainReward=a.layout:getUIByName("Button_gainReward")
a.image_done=a.layout:getUIByName("Image_done")
a.image_done:setVisible(g.mainData.actDailyFundDrawData:getGainReward())
a.ListView_rank=a.layout:getUIByName("ListView_dailyFund")
a._listViewRankAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRankAdapter:regUI(a.ListView_rank,ActDailyFundDrawSigncell,217,5,3,156,5)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refresh(a)
a._listViewRankAdapter:resetData(g.mainData.actDailyFundDrawData:getSignDays())
a.label_num:setText(g.mainData.actDailyFundDrawData:getFundSum())
a.image_done:setVisible(g.mainData.actDailyFundDrawData:getGainReward())
local b=0
local c=true
if g.mainData.actDailyFundDrawData:getActStageForTime()>0 then
b=1
c=false
end
g.util:shader(a.button_gainReward,b,true)
a.button_gainReward:setTouchEnabled(c)
a.button_gainReward:setVisible(not g.mainData.actDailyFundDrawData:getGainReward())
local d=g.mainData.actDailyFundDrawData:getData()
local e={a.panel_principal,a.panel_bonus}
local f=g.mainData.actDailyFundDrawData:getFunds()
for h,i in ipairs(e)do
i:removeAllChildren()
local j=i:getContentSize()
local k=g.priceIconFactory:createIconByTable({d.fundBuyCost[1][1],d.fundBuyCost[1][2],f[h]},g.priceTypeConst.TYPE_4,true)
k:setAnchorPoint(ccp(0.5,0.5))
k:setPosition(ccp(j.width/2,j.height/2))
i:addChild(k)
end
end
function initTimer(a)
local b=g.timeManager:getServerTime()
local c=g.mainData.actDailyFundDrawData:getDbData()
local d=c:getRowById(1).rewardTiming
local e=c.endTime-g.timeManager:getServerTime()
local f=lang("translate_3728")
if e<0 then
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
end
if e-d>0 then
e=c.endTime-g.timeManager:getServerTime()-d
f=lang("translate_3729")
end
if e-d==0 then
a:refresh()
end
local h=g.timeUtil:getDayTimeStringBySecond(e,true)
a.label_time:setText(string.format("%s%s",h,f))
end
_B(_M,"removeTime",2578)
function createTabSound(a)
local b={}
b["Button_gainReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_gainReward"]=function()
a.proxy:sendSignReward()
end
return b
end
function addNoter(a)regNotification(g.noteConst.NOTE_DAILYFUNDRAW_SIGN_CHANGE,a.refresh,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DAILYFUNDRAW_SIGN_CHANGE,a)end
_B(_M,"createInstance",239,"dispose",1690) end)
_R("game/modules/activity/actDailyFundDraw/cell/ActDailyFundDrawChargeCell",function(...) module(...,_SM"activity.actVip.ActivityVipItem",_PS)
_B(_M,"ctor",223)
function createIcon(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(10,0))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end end)
