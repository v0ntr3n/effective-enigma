local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm local
_RS=_P.rs local _RC=_P.rc _R("game/gamedata/ActNineYearsData",function(...)module(...,_SC"BindableData",_PS)function toString(a)return"ActNineYearsData"end function ctor(a)super.ctor(a)a.personal_score=0 a.cross_guild_score=0 a.edict_score=0 a.target_reward={}a.cake_exchange_info={}a.year_coin=0 a.year_ticket=0 a.lucky_ticket=0 a.lucky_score=0 a.lucky_score_reward={}a.exchange_info={}a.gift_info={}a.task_info={}a.sign_info={}a.memory_info={}a.book={history_fight_force=0,hero_level=1,copy_num=0,dota_num=0,arena_top=0,war_num=0,war_best=0,fight_force_rate=0,cross_guild_enter=0,cross_guild_time=0,cross_guild_name=""}a:initRedCheckFuns()g.network:regPushCallback(g.
netConst.SC_ACTIVITY_9YEARS_PUSHNORMALPAY,function(b)a:_pushBuySuccessHandler(b)end)g.network:regPushCallback(g.netConst
.SC_ACTIVITY_9YEARS_UPDATETASK,function(b)a:_updateTaskHandler(b)end)g.network:regPushCallback(g.netConst.
SC_ACTIVITY_9YEARS_UPDATERESOURCE,function(b)a:_updateResourceHandler(b)end)end function _pushBuySuccessHandler(a,b)
local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucherNum
and b.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang(
"ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(tonumber(b.vipExp)or 0)a.gift_info=a.gift_info or{}a.gift_info[tostring(b.id)]=(tonumber(a.
gift_info[tostring(b.id)])or 0)+1 if tonumber(b.id)==1 then a.high_status=true elseif tonumber(b.id)==2 then a.rare_status=
true elseif tonumber(b.id)==3 then a.high_status=true a.rare_status=true a.all_status=true elseif tonumber(b.id)==4 then
a.edict_high_status=true elseif tonumber(b.id)==5 then a.edict_rare_status=true elseif tonumber(b.id)==6 then a.
edict_high_status=true a.edict_rare_status=true a.edict_all_status=true local c=a.fdb and a.fdb["battlePass_buy_score"]if c then g.
rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c,true)end else
sendNotification(g.noteConst.NOTE_NINE_YERAS_GIFT_REFRESH,b.id)end sendNotification(g.noteConst.
NOTE_NINE_YERAS_ITEM_REFRESH)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function _updateTaskHandler(a,b)if
a.taskData then local c=a:getTaskReader()for d,e in pairs(b)do for f,h in pairs(e)do a.taskData[f].rate=h if a.taskData[
f].status==1 and a.taskData[f].rate>=c[tonumber(f)].taskGoal then a.taskData[f].status=2 a:updateRedPoint()end end end
sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH
,g.actNineYearsConst.ACTIVITY_NiNE_WARWAND)end end function _updateResourceHandler(a,b)a.year_coin=a.year_coin+tonumber(
b["year_coin"]or 0)a.year_ticket=a.year_ticket+tonumber(b["year_ticket"]or 0)a.lucky_ticket=a.lucky_ticket+tonumber(b[
"lucky_ticket"]or 0)end function methodName(a)return g.netConst.CS_ACTIVITY_9YEARS_GETINFO end function parseData(a,b)if
b=="not open"or type(b)~="table"or type(b["login"])~="table"then a.notOpen=true return end a:setLoginData(b["login"])a:
setMemoryData(b["memory"]or{})a:setEdictData(b["edict"])a:setTaskData(b["task"])a:setTotalRechargeData(b[
"total_recharge"])a:setLuckyData(b["lucky"])a:setCakeData(b["cake"])a:setExchangeData(b["exchange"])a.gift_info=b[
"gift_info"]or{}a:push2FixedTimeRefreshData()if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_9YEARS)then a.fdb=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS):getRowById(1)end a:updateRedPoint()if a.isBind==true then return
end a.isBind=true regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._rechargeChange,a)a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)end
_B(_M,"setCurRechargeGoldNum",574)function onRechargeAccum(a,b)local c=b.data["num"]a.total_recharge_num=a.
total_recharge_num+c sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.noteConst.
NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NINE_RECHARGE)end function _rechargeChange(a)local b=(g.
mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)a.total_recharge_num=a.total_recharge_num+b/10 a:
setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)sendNotification(g.noteConst.
NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.
ACTIVITY_NINE_RECHARGE)end function setLoginData(a,b)a.loginData=b a.act_day=b["act_day"]a.high_status=b["high_status"]a
.rare_status=b["rare_status"]a.login_info=b["login_info"]a.all_status=b["all_status"]end function setEdictData(a,b)a.
edict_score=b["edict_score"]a.edict_info=b["edict_info"]a.box_open_num=b["box_open_num"]a.edict_high_status=b[
"high_status"]a.edict_rare_status=b["rare_status"]a.edict_all_status=b["all_status"]end function setTaskData(a,b)a.
taskData=b end function setTotalRechargeData(a,b)a.total_recharge_num=b["total_recharge_num"]or 0 a.recharge_reward=b[
"recharge_reward"]or{}end function setLuckyData(a,b)a.lucky_ticket=b["lucky_ticket"]a.lucky_item=b["lucky_item"]a.
lucky_score=b["lucky_score"]or 0 a.lucky_score_reward=b['lucky_score_reward']or{}end function setCakeData(a,b)b=b or{
target_reward={},cake_exchange_info={}}a.personal_score=b["personal_score"]or 0 a.cross_guild_score=b[
"cross_guild_score"]or 0 a.target_reward=toarray(b["target_reward"])a.cake_exchange_info=toarray(b["cake_exchange_info"]
)end function setMemoryData(a,b)a.is_card_recv=b.is_card_recv or false a.is_book_recv=b.is_book_recv or false a.book=type(b.
book)=="table"and b.book or a.book end function setExchangeData(a,b)a.year_coin=b["year_coin"]or 0 a.year_ticket=b["year_ticket"]or 0 a.exchange_info=
b["exchange_info"]or{}end function getMemoryBookReceive(a)return a.is_book_recv end function setMemoryBookReceive(a,b)a.
is_book_recv=b end function getMemoryCardReceive(a)return a.is_card_recv end function setMemoryCardReceive(a,b)a.
is_card_recv=b end function fixedTimeRefreshData(a)a:resetState()sendNotification(g.noteConst.
NOTE_NINE_YERAS_ZERO_REFRESH)end function getTaskRedPoint(a)if not a.taskData then return false end for b,c in pairs(a.
taskData)do if c["status"]==2 then return true end end return false end function getEdictRewardRedPoint(a)if not a.
edict_score then return false end for b,c in ipairs(a:getEdictRewardReader())do if c["score"]<=a.edict_score then local
d=type(a.edict_info)=="table"and a.edict_info[tostring(c.id)]or nil if type(d)=="table"then if d.normal==false then return true end if d.high==false and a.edict_high_status then
return true end if d.rare==false and a.edict_rare_status then return true end end end end if not a.fdb then return false end
local e=a.edict_score-a.fdb["battlePass_condition"]if e>0 then local f=math.floor(e/a.fdb["battlePass_score"])return f-a
.box_open_num>0 end return false end function getLoginRedPoint(a)if not a.act_day then return false end for b,c in
ipairs(a:getLoginReader())do if c["days"]<=a.act_day then local d=type(a.login_info)=="table"and a.login_info[tostring(c
.id)]or nil if type(d)~="table"then return false end if d.normal==false then return true end if a.high_status and d.high
==false then return true end if a.rare_status and d.rare==false then return true end end end return false end function
getTotalRechargeRedPoint(a)for b,c in ipairs(a:getTotalRechargeReader())do if not a.recharge_reward[tostring(b)]and a.
total_recharge_num>=c["total_topUp"]then return true end end return false end function hasExchangeRewardCanRecv(a)return
a:getExchangeShopRP_1()or a:getExchangeShopRP_2()end function getExchangeShopRP_1(a)if a.year_coin and a.year_coin>0
then for b,c in pairs(a:getDbExchargeData1())do local d=c.exchange_currency[1]if d[3]<=a.year_coin then return true end
end end return false end function getExchangeShopRP_2(a)if a.year_ticket and a.year_ticket>0 then for b,c in pairs(a:
getDbExchargeData2())do local d=c.exchange_currency[1]if d[3]<=a.year_ticket then return true end end end return false
end function getLuckyRedPoint(a)if a:activityLastDay()then return false end for b,c in pairs(a:getLuckPointRewardReader(
))do if c.target_point<=a.lucky_score and not a.lucky_score_reward[tostring(c.id)]then return true end end return false
end function freeGiftRedPoint(a)if a:activityLastDay()then return false end return a.gift_info["11"]and a.gift_info["11"
]==0 end function initRedCheckFuns(a)a.redCheckFuns={}a.redCheckFuns[g.actNineYearsConst.ACTIVITY_NiNE_LOGIN]=function()
return a:getLoginRedPoint()end a.redCheckFuns[g.actNineYearsConst.ACTIVITY_NINE_MEMORY]=function()return false end a.
redCheckFuns[g.actNineYearsConst.ACTIVITY_NiNE_WARWAND]=function()return a:getTaskRedPoint()or a:getEdictRewardRedPoint(
)end a.redCheckFuns[g.actNineYearsConst.ACTIVITY_NiNE_COLOREGG]=function()if a.lucky_ticket and a.lucky_ticket>0 then
return true end if a:freeGiftRedPoint()then return true end return a:getLuckyRedPoint()end a.redCheckFuns[g.
actNineYearsConst.ACTIVITY_NINE_EXCHANGE]=function()return a:hasExchangeRewardCanRecv()end a.redCheckFuns[g.
actNineYearsConst.ACTIVITY_NINE_RECHARGE]=function()return a:getTotalRechargeRedPoint()end a.redCheckFuns[g.
actNineYearsConst.ACTIVITY_NINE_CAKE]=function()return require("game.modules.actNineYears.cake.ActNineYearsCakeProxy"):
ins():getAllRed()end a.redCheckFuns[g.actNineYearsConst.ACTIVITY_NiNE_LINK]=function()return false end end function
updateRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_9YEARS,
isShow=a:checkRedState(),isAct=true})end function checkRedState(a)if not a:isFunctionOpen()then return false end local b
={1,2,3,4,5,6,7,8}if a:activityLastDay()then b={g.actNineYearsConst.ACTIVITY_NiNE_COLOREGG,g.actNineYearsConst.
ACTIVITY_NINE_CAKE,g.actNineYearsConst.ACTIVITY_NINE_EXCHANGE}end for c,d in ipairs(b)do if a.redCheckFuns[d]and a.
redCheckFuns[d]()then return true end end return false end function activityLastDay(a)if not a.fdb then return false end
local b=g.timeManager:getServerTime()local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS).endTime-a.fdb.
exchange_days if c<b then return true end return false end function getLoginReader(a)if a.loginReader then return a.
loginReader end a.loginReader={}local b=g.databaseManager.act9YearsLoginReader:getAllIds()for c,d in ipairs(b)do local e
=g.databaseManager.act9YearsLoginReader:getRowById(d)table.insert(a.loginReader,e)end return a.loginReader end function
getEdictRewardReader(a)if a.rewardEdictReader then return a.rewardEdictReader end local b=g.databaseManager.
act9YearsBattlePassReader:getAllIds()a.rewardEdictReader={}for c,d in ipairs(b)do a.rewardEdictReader[c]=g.
databaseManager.act9YearsBattlePassReader:getRowById(d)end return a.rewardEdictReader end function
getTotalRechargeReader(a)if a.totalRechargeReader then return a.totalRechargeReader end local b=g.databaseManager.
act9yearsTotalRechargeReader:getAllIds()a.totalRechargeReader={}for c,d in ipairs(b)do a.totalRechargeReader[c]=g.
databaseManager.act9yearsTotalRechargeReader:getRowById(d)end return a.totalRechargeReader end _B(_M,"getTaskReader",
5739)function getDbExchargeData1(a)if a.dbExchargeDatas1 then return a.dbExchargeDatas1 end a.dbExchargeDatas1={}local b
=g.databaseManager.act9yearsExchangeReader:getIdsByConditionStr(string.format('exchange_type == "%d"',1))for c,d in
ipairs(b)do a.dbExchargeDatas1[c]=g.databaseManager.act9yearsExchangeReader:getRowById(d)end return a.dbExchargeDatas1
end function getDbExchargeData2(a)if a.dbExchargeDatas2 then return a.dbExchargeDatas2 end a.dbExchargeDatas2={}local b=
g.databaseManager.act9yearsExchangeReader:getIdsByConditionStr(string.format('exchange_type == "%d"',2))for c,d in
ipairs(b)do a.dbExchargeDatas2[c]=g.databaseManager.act9yearsExchangeReader:getRowById(d)end return a.dbExchargeDatas2
end function getLuckPointRewardReader(a)if a.pointRewardReader then return a.pointRewardReader end local b=g.
databaseManager.act9YearsLuckPointRewardReader:getAllIds()a.pointRewardReader={}for c,d in ipairs(b)do a.
pointRewardReader[c]=g.databaseManager.act9YearsLuckPointRewardReader:getRowById(d)end return a.pointRewardReader end
function isFunctionOpen(a)if g.SDKUtil.getAppleReviewState()then return false end return g.festivalManager:isOpen(g.
festivalConst.ACTIVITY_9YEARS)end function del9YearCoin(a,b)if a.year_coin then a.year_coin=a.year_coin-b end end
function del9YearTicket(a,b)if a.year_ticket then a.year_ticket=a.year_ticket-b end end function delLuckyTicket(a,b)if a
.lucky_ticket then a.lucky_ticket=a.lucky_ticket-b end end function delEdictScore(a,b)if a.edict_score then a.
edict_score=a.edict_score-b end end function delCakeCoin(a)if a.personal_score then a.personal_score=a.personal_score-
num end end function useVoucher(a,b)if not a:isFunctionOpen()then g.alertSuspend:showAlert(lang("translate_2430"))return
end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_USEVOUCHER,function(a,b)if a=="ok"then g.alertSuspend:showAlert(
lang("translate_3398"))end end,{b})end _B(_M,"mergeTable",7625)function getOpenSwitchEnums(a)return{g.openSwitchConst.
NODE_258}end end)_R("game/gamedata/ActOnlineData",function(...)module(...,_SC"BindableData",_PS)online_time=nil
va_fetched=nil function ctor(a)a.lessSec=0 a._timerId=-1 end function toString(a)return"ActOnlineData"end function
methodName(a)return g.netConst.CS_ACTIVITY_ONLINE_GETINFO end function parseData(a,b)if type(b)~="table"then return end
for c,d in pairs(b)do a[c]=d end a:showRedPoint()a:startTimer()end function startTimer(a)local b=a:nextTimerRewardData()
local c=0 if b~=nil then c=b-a.online_time end if c<0 then c=1 end a:_startTimer(c)end function nextTimerRewardData(a)
local b=g.databaseManager.activityOnlineReader:getAllIds()if#a.va_fetched>=#b then return nil end local c=g.
databaseManager.activityOnlineReader:getRowById(#a.va_fetched+1)return c["online_seconds"]end function _startTimer(a,b)a
:clearTimer()b=math.floor(b)a.lessSec=b a._timerId=g.timerManager:addTimer(1,function()a:_onTimer()end,function()a:
_onTimerComplete()end,b,nil)end function _onTimer(a)a.online_time=a.online_time+1 a.lessSec=a.lessSec-1 end function
_onTimerComplete(a)sendNotification(g.activityConst.ACTIVITY_RED_POINT_SHOW_TIPS,{key=g.activityConst.ACTIVITY_3,isShow=
true})sendNotification(g.noteConst.ACT_ONLINEREWARD_TIMER_END)end function showRedPoint(a)local b=g.databaseManager.
activityReader:getNodeIdById(g.activityConst.ACTIVITY_3)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return
false end local c=g.databaseManager.activityOnlineReader:getAllIds()for d,e in ipairs(c)do local f=g.databaseManager.
activityOnlineReader:getRowById(e)if f["online_seconds"]<=a.online_time and a:checkIsGetById(e)then return true end end
return false end function checkIsGetById(a,b)for c=1,#a.va_fetched do if a.va_fetched[c]==b then return true end end
return false end function clearTimer(a)if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)end a.lessSec=0 a.
_timerId=-1 end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(g.activityConst.
ACTIVITY_3)}end end)_R("game/gamedata/ActPhotoData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)_csMethodConst="CS_ACTIVITY_PHOTO_GETINFO"_festivalConst=
"ACTIVITY_4YEAR_PHOTO"_timeFestivalConst="ACTIVITY_4YEAR_PHOTO"function actPhotoIsOpen(a)return g.festivalManager:
isOpen(g.festivalConst.ACTIVITY_4YEAR_PHOTO)end function parseData(a,b)a:push2FixedTimeRefreshData()if not a:
actPhotoIsOpen()then Logger.showWarning("相机活动未开启！")return end a.info_changed=false a.info=b a.info.flag_for_client=true
a:_bindGoldRecharge(true)if not hasNotification(g.act4YearConst.ADD_SCORE,a)then regNotification(g.act4YearConst.
ADD_SCORE,a.addScore,a)end end function addScore(a,b)if not a:actPhotoIsOpen()then Logger.showWarning("相机活动未开启！")return
end if type(a.info)~="table"or type(b)~="table"or type(b.data)~="table"then return end a.info.score=(tonumber(a.info.
score)or 0)+(tonumber(b.data.diff_score)or 0)a:setInfo(a.info)end function fixedTimeRefreshData(a)if not a:
actPhotoIsOpen()then Logger.showWarning("相机活动未开启！")return end a:resetState()a.info.photo_num=0 a:setInfo(a.info)a.
info_changed=true end function getPhotoStaticDataById(a,b)return g.databaseManager.actPhotoReader:getRowById(b)end
function setInfo(a,b)a.info=b g.act4YearMainManager:checkAct4YearRp(g.act4YearConst.ACT_4YEAR_PHOTO)end function
refreshRedpoint(a)if not a:actPhotoIsOpen()then Logger.showWarning("相机活动未开启！")return end return false end function
checkActPhotoRP(a)if not a:actPhotoIsOpen()then Logger.showWarning("相机活动未开启！")return false end local b=a:getInfo()local
c=a:getDbData()[1]local d=#b.va_photo local e=#b.server_photo if d<c.photolimits then for f=1,3 do if a:
checkBoxCanReceiveById(f)and not a:checkBoxHasReceivedById(f)then return true end end end if a:checkCanPhoto()then
return true end if d>=c.photolimits and b.self_reward_time==0 then return true end if e>=c.allphotolimits and b.
server_reward_time==0 then return true end return false end _B(_M,"getActPhotoTimeLeft",1488)function
getPersonalPhotoNum(a)return g.util:getTblLen(a:getInfo().va_photo)end function getAllServerPhotoNum(a)return a.info.
server_photo_num or 0 end function getRewardDetailData(a)local b={}local c=a:getDbData()[1]for d=1,3 do table.insert(b,{
title=string.format(lang("translate_2637"),d),reward_data=c["box"..d]})end return b end function
getPhotoWallRewardDetailData(a)local b=a:getDbData()[1]return{{title=lang("translate_2638"),detail=lang("ui_3373"),
reward_data=b["personalreward"]},{title=lang("ui_3372"),detail=lang("translate_2658"),reward_data=b["allreward"]},}end
function checkBoxHasReceivedById(a,b)for c,d in pairs(a.info.va_box)do if d==b then return true end end return false end
function getScore(a)if type(a.info)~="table"then return 0 end local _db=a:getDbData()local _req=(type(_db)=="table"and
_db[1]and tonumber(_db[1]["box3requirements"]))or 0 local _vp=type(a.info.va_photo)=="table"and a.info.va_photo or{}
local b=(#_vp)*_req return math.max(0,(tonumber(a.info.score)or 0)-b)end function checkBoxCanReceiveById(a,b)return a:
getScore()>=a:getDbData()[1]["box"..b.."requirements"]end function checkPersonalPhotoWallEnough(a)return g.util:
getTblLen(a.info.va_photo)>=a:getDbData()[1].photolimits end function dayPass(a)local b=g.timeManager:getServerTime()-g.
timeUtil:getToday0AmTimeStamp(a:getActStartTime())return math.ceil(b/86400)end function checkLoginBoxHasReceivedByDay(a,
b)for c,d in pairs(a.info.va_login)do if d==b then return true end end return false end function
checkLoginBoxCanReceiveByDay(a,b)return a:dayPass()>=b end function checkCanPhoto(a)return g.util:getTblLen(a.info.
va_box)>=3 end end)_R("game/gamedata/ActPowerImproveData",function(...)module(...,_SC"BindableData",_PS)level=nil
powernum=nil recivelist=nil intervalpowerlist=nil function ctor(a)super.ctor(a)a.isBind=false end function toString(a)
return"ActPowerImproveData"end function methodName(a)return g.netConst.CS_ACTIVITY_POWERIMPROVE_GETINFO end function
parseData(a,b)if g.SDKUtil.getAppleReviewState()then return end if type(b)~="table"then return end a.level=b.level or 0
a.powernum=b.fight_force_max or 100000000 a.recivelist=b.va_rec or{}a:push2FixedTimeRefreshData()if a.isBind then return
end g.mainData.userdata:bindSetter("fc",a._fcChange,a)a.isBind=true end _B(_M,"fixedTimeRefreshData",175)function
_fcChange(a)if not g.actRedPointManager or not g.actRedPointManager.rpNodes then return end local b=g.actRedPointManager
.rpNodes[g.activityConst.ACTIVITY_46]if b then b:clearState()end g.actRedPointManager:setActBtnRp(g.activityConst.
ACTIVITY_46)end function initIntervalPowerList(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER)then
return end if not a.intervalpowerlist then a.intervalpowerlist={}local b=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_POWER):getAllIds()for c,d in ipairs(b)do local e=g.festivalManager:getDb(g.festivalConst.ACTIVITY_POWER):
getRowById(d)if e.level and e.level[1]<=a.level and e.level[2]>=a.level then for f=1,e.quantity do a.intervalpowerlist[f
]=e.power[f]end end end end end function showRedPoint(a)local b=g.databaseManager.activityReader:getNodeIdById(g.
activityConst.ACTIVITY_46)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER)then return false end a:initIntervalPowerList()for c,d in ipairs(a
.intervalpowerlist)do if g.mainData.userdata.fc-a.powernum>=d then if a:checkGetRewardByNum(c)==nil then return true end
end end return false end function checkGetRewardByNum(a,b)return a.recivelist[tostring(b)]end function saveGetReward(a,b
)a.recivelist[tostring(b)]=true end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_46)}end end)_R("game/gamedata/ActPowerWheelData",function(...)module(...,_SC"BindableData",_PS)
_info_data=nil _integral=nil _today_integral=nil _box_info=nil _broadcast_list=nil _max_broad_num=100 _show_buy_flag=nil
_server_is_open=nil _B(_M,"ctor",1021)function toString(a)return"ActPowerWheelData"end function methodName(a)return g.
netConst.CS_ACTPOWERWHEEL_GETINFO end function parseData(a,b)local c=b if b=="not_open"or type(b)~="table"then a.
_server_is_open=false else a._integral=c["integral_total"]or 0 a._today_integral=c["integral_today"]or 0 local d=c[
"va_box"]or{}a._box_info={}for e,f in pairs(d)do local g=0 if type(e)=="string"then g=tonumber(e)+1 elseif type(e)==
"number"then g=e end a._box_info[g]=f end a._info_data={}local h=c["va_free_num"]or{}local i=c["va_num"]or{}for j,k in
pairs(h)do local l=tonumber(j)local m=tonumber(i[j]or 0)a._info_data[l]={}a._info_data[l]["free_times"]=tonumber(k)a.
_info_data[l]["cost_times"]=m end a:updateRedState()a:push2FixedTimeRefreshData()a._server_is_open=true end end function
getSeverIsOpen(a)return a._server_is_open end function setPoolGoldData(a,b)if not b then return end for c,d in pairs(b)
do local e=tonumber(c)if a:getInfoDataById(e)then a._info_data[e]["gold"]=d end end end function fixedTimeRefreshData(a)
a:resetState()local b={g.activityConst.ACT_WHEEL_RANK_TYPE_1,g.activityConst.ACT_WHEEL_RANK_TYPE_2}for c,d in pairs(b)do
local e=a:getInfoDataById(d)if e then e["free_times"]=g.databaseManager.actWheelRankConfigReader:getFreeNumById(d)end
end a._box_info={}a._today_integral=0 a:updateRedState()end function regScUpdateUser(a)local b=function(b)a:
addBroadcaseList(b)end g.network:regPushCallback(g.netConst.CS_ACTPOWERWHEEL_PUSH_LOG,b)end function getInfoDataById(a,b
)if a._info_data then return a._info_data[b]end end function getFreeTimesById(a,b)local c=a:getInfoDataById(b)if c then
return c["free_times"]or 0 end return 0 end function getHaveCostNumberById(a,b)local c=a:getInfoDataById(b)if c then
return c["cost_times"]end return 0 end function getIntegral(a)return a._integral end function getTodayIntegral(a)return
a._today_integral end function getBoxInfo(a)return a._box_info end function onSuccessLottery(a,b,c,d,e)if not a.
_info_data then a._info_data={}end if not a._info_data[b]then a._info_data[b]={}end a._info_data[b]["gold"]=tonumber(e
or 0)if d then local f=a._info_data[b]["free_times"]a._info_data[b]["free_times"]=math.max(f-c,0)else local h=0 if c>1
then h=g.databaseManager.actWheelRankConfigReader:getMultiIntergralById(b)else h=g.databaseManager.
actWheelRankConfigReader:getSignalIntergralById(b)end a._integral=a._integral+h a._info_data[b]["cost_times"]=(a.
_info_data[b]["cost_times"]or 0)+c a._today_integral=a._today_integral+h end a:updateRedState()end function
onGetBoxReward(a,b)if not a._box_info then a._box_info={}end a._box_info[b]=true a:updateRedState()end function
initBroadcaseList(a,b)a._broadcast_list={}if not b then return end local c=#b local d={}for e=c,1,-1 do local f=b[e]d=f[
"va_log"]table.insert(a._broadcast_list,d)end end function addBroadcaseList(a,b)if not a._broadcast_list then a.
_broadcast_list={}end local c=false local d=0 if#a._broadcast_list>=a._max_broad_num then d=1 table.remove(a.
_broadcast_list,1)c=true end local e=true table.insert(a._broadcast_list,b)local f=#a._broadcast_list local h={}h[
"is_remove"]=c h["remove_index"]=d h["is_add"]=e h["add_index"]=f h["add_data"]=b h["length"]=#a._broadcast_list
sendNotification(g.noteConst.NOTE_ACTPOWERWHEEL_UPDATE_RECORD,h)end function getBroadcaseList(a)return a._broadcast_list
end _B(_M,"getShowBuyFlag",72,"setShowBuyFlag",566)function checkIsHaveFreeTimes(a)if not a._info_data then return false
end for b,c in pairs(a._info_data)do if c["free_times"]and c["free_times"]>0 then return true end end return false end
function checkCanGetBoxReward(a)local b=a:getTodayIntegral()local c=g.databaseManager.actWheelRankConfigReader:
getAllIntergral()for d,e in pairs(c)do if not a._box_info[d]then if b>=e then return true end end end return false end
function updateRedState(a)local b=a:checkIsHaveFreeTimes()local c=a:checkCanGetBoxReward()local d=b or c
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTPOWERWHEEL,isShow=d,isAct=true}
)end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_109}end end)_R("game/gamedata/ActQuarterData",function(
...)module(...,_SC"BindableData",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"function ctor(a)a.info={}a.
info_changed=false a.act_close=false a.quarter_attr_map={}for b=1,4 do a["quarter_reward_time"..b]=0 end g.network:
regPushCallback(g.netConst.SC_ACT_QUARTER_UPDATE,function(b)a:_pushBuySuccessHandler(b)end)end function
_pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.
delay_timer=nil if b.voucher then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil
,lang("ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(b.vipExp)a.info=b.info a:
setQuarterAttrMap()g.mainData.heroFormationData:updateState()FormationTipUtil:showFcTip()sendNotification(g.noteConst.
ACT_QUARTER_REFRESH)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_67]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_67)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function
setQuarterAttrMap(a)a.quarter_attr_map={}if not a:actQuarterIsOpen()then return end if not a:actQuarterIsActive()then
return end local b=a:getDbData()[1].attr for c,d in ipairs(b)do local e=g.databaseManager.herogiftReader:getRowById(d).
attri_ids a:addQuarterAttr(e)end end function addQuarterAttr(a,b)if(not b)or(#b<=0)then return end for c,d in ipairs(b)
do local e=d[1]local f=d[2]if not a.quarter_attr_map[e]then a.quarter_attr_map[e]=f else a.quarter_attr_map[e]=a.
quarter_attr_map[e]+f end end end function getQuarterAttr(a,b,c)if not a:actQuarterIsOpen()then return 0 end if not a:
actQuarterIsActive()then return 0 end return a.quarter_attr_map[b]or 0 end function setQuarterData(a,b)if not a:
actQuarterIsOpen()then return end if not a:actQuarterIsActive()then return end a.info=b end _B(_M,"methodName",285)
function isFunctionOpen(a)return a:actQuarterIsOpen()end function getOpenSwitchEnums(a)return{g.databaseManager.
activityReader:getNodeIdById(g.activityConst.ACTIVITY_67)}end function actQuarterIsOpen(a)local b=g.databaseManager.
activityReader:getNodeIdById(g.activityConst.ACTIVITY_67)local c=g.databaseManager.openSwitchReader:getInfoById(b).
require_lv if not a:judgeActOpen()then return false end if a.act_close then return false end if g.mainData.userdata.
level<c then return false end if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end return true end
function parseData(a,b)a:push2FixedTimeRefreshData()if not a:actQuarterIsOpen()then Logger.showWarning("至尊令未开启！")return
end if b=="close"then a.act_close=true Logger.showWarning("至尊令未开启！")return end a.info_changed=false a.info=b a.
gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._rechargeChange,a)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end g.mainData.actWeeklyData:bindSetter("recharge",a
._rewardChange,a)g.mainData.actMonthlyData:bindSetter("recharge",a._rewardChange,a)a:setQuarterAttrMap()end function
_rewardChange(a)a:setRewardState()sendNotification(g.noteConst.ACT_QUARTER_REFRESH)g.actRedPointManager.rpNodes[g.
activityConst.ACTIVITY_67]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_67)end _B(_M,
"_rechargeChange",2,"onRechargeAccum",36)function getQuarterOpenTime(a)local b=a:getDbData()local c=(type(b)=="table"and
b[1]and tostring(b[1].start_time or""))or""if#c<14 then return 0 end local d=tonumber(string.sub(c,1,4))local e=
tonumber(string.sub(c,5,6))local f=tonumber(string.sub(c,7,8))local h=tonumber(string.sub(c,9,10))local i=tonumber(
string.sub(c,11,12))local j=tonumber(string.sub(c,13,14))return g.timeUtil:getTimeByDate({year=d,month=e,day=f,hour=h,
min=i,sec=j})end function judgeActOpen(a)local b=a:getQuarterOpenTime()local c=g.timeManager:getServerTime()if c<b then
return false end if a.act_close then a.act_close=false a.info.canWeekRec=false a.info.canMonthRec=false a.info.isActive=
false a.info.activeTime=0 a.info.tag=a:getDbData()[1].tag_max a.info.rewardStatus={["1"]=2,["2"]=2,["3"]=2,["4"]=2,}end
return true end function judgePassDayActActive(a)local b=g.mainData.actQuarterData:actQuarterIsActive()if not b then g.
mainData.actQuarterData:setCanWeekRec(false)g.mainData.actQuarterData:setCanMonthRec(false)end end function
fixedTimeRefreshData(a)a:resetState()a:judgePassDayActActive()a:judgeActOpen()a:setRewardTag()a:setRewardState(true)a:
setQuarterAttrMap()g.mainData.heroFormationData:updateState()FormationTipUtil:showFcTip()a:initdata(function()sendNotification(g.noteConst.
ACT_QUARTER_REFRESH)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_67]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_67)end)a.info_changed=true end function setRewardState(a,b)if not a:actQuarterIsOpen()
then return false end local c=g.mainData.actQuarterData:actQuarterIsActive()local d=g.mainData.actQuarterData:
actWeeklyIsActive()local e=g.mainData.actQuarterData:actMonthlyIsActive()local f=a:getInfo()if not f or type(f.rewardStatus)~="table"then return false end for h=1,4 do local i=nil if
h==1 then i=c elseif h==2 then i=c and d and e elseif h==3 then i=c and e elseif h==4 then i=c and d end local j=f.
rewardStatus[tostring(h)]or f.rewardStatus[h]if i and j==1 then if b then local k=g.timeManager:getServerTime()if g.mainData.actQuarterData[
"quarter_reward_time"..h]==g.timeUtil:getToday0AmTimeStamp(k)then f.rewardStatus[tostring(h)]=1 else f.rewardStatus[
tostring(h)]=3 end else f.rewardStatus[tostring(h)]=1 end else f.rewardStatus[tostring(h)]=i and 3 or 2 end end end _B(
_M,"getInfoChanged",87)function getData(a)a.data=a.data or g.databaseManager.activityQuarterReader return a.data end _B(
_M,"getInfo",86,"setInfo",579)function getDbData(a)if a.dbDatas then return a.dbDatas end local b=a:getData()local c=b:
getAllIds()local d={}for e,f in ipairs(c)do local g=b:getRowById(f)table.insert(d,g)end a.dbDatas=d return d end
function getRewardByTag(a)local b={}for c,d in ipairs(a:getDbData())do if d.tag==a.info.tag then table.insert(b,d)end
end return b end function getReward(a)local b=(a.info.tag or 1)-1 local c=a:getRewardByTag()local d=0 local e={}if not a
:actQuarterIsActive()then for f=1,4 do local h=c[d+1]["reward"..f]table.insert(e,{index=f,day_data=h})end return e end
local i=g.timeManager:getServerTime()local j=g.timeUtil:getToday0AmTimeStamp(a.info.activeTime)local k=g.timeUtil:
getToday0AmTimeStamp(i)local l=(k-j)/86400+1 for m=1,4 do local n=c[d+l]["reward"..m]table.insert(e,{index=m,day_data=n}
)end return e end function setRewardTag(a)if not a:actQuarterIsOpen()then return false end local b=a:getDbData()[1].
tag_max if not a:actQuarterIsActive()then a.info.tag=b end end function actQuarterIsActive(a)if not a.info.activeTime
then return false end if a.info.activeTime<=0 then return false end local b=g.timeManager:getServerTime()local c=g.
timeUtil:getToday0AmTimeStamp(a.info.activeTime)local d=g.timeUtil:getToday0AmTimeStamp(b)local e=d-c local f=a:
getDbData()[1].cycle*86400 if e>=f then return false end return true end function setCanWeekRec(a,b)a.info.canWeekRec=b
end function setCanMonthRec(a,b)a.info.canMonthRec=b end function actWeeklyIsActive(a,b)if not a:actQuarterIsOpen()then
return false end return a.info.canWeekRec end function actMonthlyIsActive(a,b)if not a:actQuarterIsOpen()then return
false end return a.info.canMonthRec end function getActiveLeftTime(a)if not a:actQuarterIsActive()then return 0 end
local b=a:getDbData()[1].cycle*86400 local c=g.timeManager:getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(a.info
.activeTime)local e=g.timeUtil:getToday0AmTimeStamp(c)local f=d+b return f-c end function checkActQuarterRP(a)if not a:
actQuarterIsOpen()then return false end local b=g.mainData.configData:getConfig("actQuarterAlreadyOpen")if not b then
return true end if a.info.rewardStatus then for c,d in pairs(a.info.rewardStatus)do if d==3 then return true end end end
return false end end)_R("game/gamedata/ActRareTreasureData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)TaskNote=_RC"TaskNote"_csMethodConst="CS_ACT_RARE_TREASURE_GET_INFO"
_festivalConst="ACTIVITY_RARE_TREASURE"_openSwitchNode="NODE_201"function ctor(a)super.ctor(a)a.select_data=nil a.
rare_treasure_close=false a.rare_treasure_coin=0 end function isFunctionOpen(a)return a:actRareTreasureIsOpen()end
function actRareTreasureIsOpen(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RARE_TREASURE)or a.
rare_treasure_close then return false end return true end function parseData(a,b)a:push2FixedTimeRefreshData()if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_RARE_TREASURE)then Logger.showWarning("中原秘宝未开启！")return end if b==
"not_open"then a.rare_treasure_close=true Logger.showWarning("中原秘宝未开启！")return end a:resetSelectData()a.info_changed=
false a.info=b a.rare_treasure_coin=a.info.coin a:_bindGoldRecharge(true)if not hasNotification(TaskNote.
TASK_UPDATE_NOTE,a)then regNotification(TaskNote.TASK_UPDATE_NOTE,a.taskUpdate,a)end end function
_refreshRareRpAndCoinNote(a)sendNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH)g.actRedPointManager.rpNodes[g.
activityConst.ACTIVITY_68]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)end function
taskUpdate(a)if not a:actRareTreasureIsOpen()then return end a.info.daily_score=g.mainData.dayTaskData:getScore()a:
_refreshRareRpAndCoinNote()end function resetSelectData(a)if a.select_data~=nil then return end a.select_data={}for b=1,
a:getDbData()[1].unit do a.select_data[b]={}end end function _rechargeChange(a)if not a:actRareTreasureIsOpen()then
return end local b=g.mainData.userdata.gold_recharge_accum_all-a.gold_recharge_accum_all a.gold_recharge_accum_all=g.
mainData.userdata.gold_recharge_accum_all a.info.recharge=a.info.recharge+b a:_refreshRareRpAndCoinNote()end function
fixedTimeRefreshData(a)a:resetState()if not a:actRareTreasureIsOpen()then return end a:getInfo().daily_score_pos=0 a:
_refreshRareRpAndCoinNote()a.info_changed=true end _B(_M,"getActRareTreasureTimeLeft",1488)function
alreadyCreatedReward(a)return a.info.pool_generate end function dealSelectData(a,b,c)local d={}for e,f in ipairs(b)do
table.insert(d,{item_data=f,unit=c,index=e})end return d end function getSelectNum(a)local b=0 for c=1,a:getDbData()[1].
unit do b=b+g.util:getTblLen(g.mainData.actRareTreasureData.select_data[c])end return b end function getSelectNumLimit(a
)local b=a:getDbData()[1]local c=0 for d=1,b.unit do c=c+b["reward"..d.."_num"]end return c end function getDrawNum(a)
return g.util:getTblLen(a.info.pool)end function getDrawLimitNum(a)return#g.mainData.actRareTreasureData:getDbData()[1].
consume end function getPoolReward(a,b,c)return g.mainData.actRareTreasureData:getDbData()[1]["reward"..b][c]end
function getCoin(a)return a.rare_treasure_coin end function canGetFreeCoinPos(a)local b=a:getDbData()[1].
integral_exchange for c,d in ipairs(b)do if a.info.daily_score<d[1]then return c-1 end end if a.info.daily_score>=b[#b][
1]then return#b end end function checkActRareTreasureRP(a)if not a:actRareTreasureIsOpen()then return false end if not g
.mainData.configData:getConfig("actRareTreasureAlreadyOpen")then return true end if not next(a.info)or a.info.
pool_generate==false then return false end local b=g.mainData.actRareTreasureData local c=b:getDbData()[1]local d=b:
getDrawNum()local e=b:getDrawLimitNum()local f=(d>=e)and c.consume[e]or c.consume[d+1]if d<e and b.rare_treasure_coin>=f
then return true end local h=math.floor((b.info.recharge-b.info.recharge_use)/c.price_exchange)if h>0 then return true
end local i=a:canGetFreeCoinPos()if i and i>b.info.daily_score_pos then return true end return false end end)_R(
"game/gamedata/ActRechargeCustomizeData",function(...)module(...,seeall("game.gamedata.base.BaseSingleRechargeData"),_PS
)_className="ActRechargeCustomizeData"_csMethodLiteral="activityRechargeCustomize.getInfo"_festivalConst=
"ACTIVITY_RECHARGE_CUSTOMIZE"_excludeMonthCard=true _useStringRewardKey=false function parseData(a,b)a:
setCurRechargeGoldNum(g.mainData.userdata:getGoldRechargeNoMonthCard())a:regBind()a:push2FixedTimeRefreshData()if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)then return end a.isInited=true a:_convertData(b)end
function _convertData(a,b)local c=b.get_info or{}local d=b.num_info or{}local e=b.reward_info or{}a.reward={}a.select={}
for f=1,#a:getDbdata()do a.reward[f]={recharge_num=0,recieve_num=0}a.select[f]={}end for g,h in pairs(c)do a.reward[
tonumber(g)].recharge_num=h end for i,j in pairs(d)do a.reward[tonumber(i)].recieve_num=j end for k,l in pairs(a.reward)
do l.recharge_num=l.recharge_num+l.recieve_num end for m,n in pairs(e)do local o={}for p,q in pairs(n)do o[tonumber(p)]=
q end a.select[tonumber(m)]=o end end function getSelectedById(a,b)return a.select[b]end function setSelectedById(a,b,c)
a.select[b]=c end function fixedTimeRefreshData(a)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_RECHARGE_CUSTOMIZE)then return end if not a.isInited then a:_convertData({})a.isInited=true end end function
setRechargeNumById(a,b,c)if super.setRechargeNumById(a,b,c)then a.isRechargeChange=not a.isRechargeChange end end
function addGoldChangeData(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)then return
end a.dbData=a:getDbdata()for c,d in ipairs(a.dbData)do if d["charge_require"]*10==b then a:setRechargeNumById(d["id"],d
["reward_num"])end end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_61]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_61)end end)_R("game/gamedata/ActRechargeFundData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)ActRechargeFundProxy=_RM
"activity.actRechargeFund.ActRechargeFundProxy"_csMethodConst="CS_ACTIVITY_RECHARGE_FUND_GETINFO"_festivalConst=
"ACTIVITY_RECHARGE_FUND"function checkIsOpen(a)return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_FUND)
end function parseData(a,b)if not a:checkIsOpen()then Logger.showWarning("理财基金活动未开启！")return end a.info=b a:
_bindGoldRecharge(false)end function _rechargeChange(a)local b=g.mainData.userdata.gold_recharge_accum_all-a.
gold_recharge_accum_all a.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all if a:getActStage()~=g.
actRechargeFundConst.BUY_STAGE then return end local c=a.info for d,e in ipairs(a:getDbData())do local f=tostring(d)c.
va_buy[f]=c.va_buy[f]or 0 if b==e.price*10 and c.va_buy[f]<e.maxBuy_times then c.va_buy[f]=c.va_buy[f]+1 end end a.info=
c end function getActStage(a)local b=a:getActStartTime()local c=b+a:getDbData()[1].buy_time*86400 local d=a:
getActEndTime()local e=g.timeManager:getServerTime()if b<=e and e<c then return g.actRechargeFundConst.BUY_STAGE end if
c<=e and e<=d then return g.actRechargeFundConst.GET_REWARD_STAGE end end end)_R("game/gamedata/ActReturnData",function(
...)module(...,_SC"BindableData",_PS)function toString(a)return"ActReturnData"end function methodName(a)return g.
netConst.CS_ACTIVITY_RETURN_GETINFO end function parseData(a,b)if g.SDKUtil.getAppleReviewState()then return end Logger.
showInfo("ActStarLevelData-=-%s",b)if type(b)~="table"or next(b)==nil then return end if b==false then return end a.
dbItem=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RETURN)if a.dbItem==nil then return end a.login_num=b.login_num
local c=a.dbItem:getAllIds()a.daydata={}for d=1,#(c)do local e=a.dbItem:getRowById(d)e.state=0 if d<=a:getCurLoginDay()
then e.state=1 end for f,h in pairs(b.va_receive)do if h==d then e.state=-1 end end a.daydata[d]=e end a:isopen()a:
resetRedPoint()a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)Logger.showInfo("fixedTimeRefreshData--"
)if a.login_num<#a.daydata then a.login_num=a.login_num+1 a.daydata[a.login_num].state=1 end a:resetRedPoint()end
function isCanReceive(a)for b,c in pairs(a.daydata)do if c.state==1 then return true,b end end return false,1 end
function resetRedPoint(a)Logger.showInfo("self:isCanReceive()--%s",a:isCanReceive())sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FULIFANGSONG,isShow=a:isCanReceive(),isAct=true})end function
receive(a,b)a.daydata[b].state=-1 a:resetRedPoint()end function getCurLoginDay(a)return a.login_num or 0 end function
getGift(a,b)local c=a.dbItem:getRowById(b)local d=g.mainData.userdata.level local e=c.level local f=0 for h,i in pairs(e
)do if d<=i then f=h end end if f==0 then f=#(e)end local j={}return c["reward"..f]end function isopen(a)if a.dbItem==
nil then return false,0 end local b=a.dbItem.startTime+a.dbItem:getRowById(1).surplus_day*24*60*60 local c=g.timeManager
:getServerTime()local d=a.dbItem.endTime return(c<=d and c>=b),d-c,d end function isshow(a)if a.dbItem==nil then return
false,0 end local b=a.dbItem.startTime local c=g.timeManager:getServerTime()local d=a.dbItem.endTime return(c<=d and c>=
b),b+a.dbItem:getRowById(1).surplus_day*24*60*60 end end)_R("game/gamedata/ActSevenStarData",function(...)module(...,_SC
"BindableData",_PS)function toString(a)return"ActSevenStarData"end function methodName(a)return g.netConst.
CS_ACTIVITY_SEVENSTAR_GETINFO end function parseData(a,b)Logger.showInfo("CS_ACTIVITY_RETURN_GETINFO-=-%s",b)if g.
SDKUtil.getAppleReviewState()then return end if type(b)~="table"then return end if next(b)==nil then return end a.
isReceived=b.is_rec b=b.crossInfo local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SEVENSTAR)if c==nil then
return end a.dbItem=c:getRowById(1)a:resetRewardInfo(b.arrRewardId,b.sizeId)Logger.showInfo("self.reward_data---%s",a.
reward_data)a:push2FixedTimeRefreshData()sendNotification(g.noteConst.NOTE_SEVEN_STAR_GETINFO)end function
resetRewardInfo(a,b,c)a.reward_data={}for d,e in pairs(b)do d=tonumber(d)a.reward_data[d]={}a.reward_data[d]["reward"]=a
.dbItem["reward"..d][e]a.reward_data[d]["double"]=false if tonumber(c)==d then a.reward_data[d]["double"]=true end end
end function getRewardData(a)return a.reward_data end function getBeishu(a)if not a.dbItem or not a.dbItem.size_factor
then return 1 end return a.dbItem.size_factor/10000 end function fixedTimeRefreshData(a)a:resetState()a:initdata()end
function getIsReceived(a)Logger.showInfo("self.isReceived --%s",a.isReceived)if not g.festivalManager:isOpen(g.
festivalConst.ACTIVITY_SEVENSTAR)then return false end return not a.isReceived end function isopen(a)local b=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_SEVENSTAR)if b==nil then return false,0 end local c=b.startTime local d=g
.timeManager:getServerTime()local e=b.endTime return(d<=e and d>=c),e-d,e end end)_R("game/gamedata/ActShareData",
function(...)module(...,_SC"BindableData",_PS)TaskNote=_RC"TaskNote"AchievementDto=_RS"achievement.AchievementDto"
function toString(a)return"ActShareData"end function methodName(a)return g.netConst.CS_ACTIVITU_SHARE_GET_SHARED_INFO
end function parseData(a,b)if type(b)~="table"then return end a.isFirst=b["isFirst"]a.shareDatas=b["info"]a.
achievementList={}a.isOpenDailyShare=true local c=g.databaseManager.activityShareReader:getAllIds()for d,e in ipairs(c)
do local f=g.databaseManager.activityShareReader:getRowById(e)if f and f["achivement_id"]~=nil then a.achievementList[f[
"achivement_id"]]=f end end regNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE,a.refreshDatas,a)end function refreshDatas(
a,b)if not b.data then return end for c,d in pairs(b.data)do if type(d.data)=="table"then a:
updateAchievementCompleteNum(d.achieve_id,d.data[2])else a:updateAchievementCompleteNum(d.achieve_id,d.data)end end end
_B(_M,"updateAchievementCompleteNum",5827)function getShareStateByShareId(a,b)if a.shareDatas[tostring(b)]then if a.
shareDatas[tostring(b)]==1 then local c=g.mainData.configData:getConfig("shareTimeList")if c["gift"][tostring(b)]then a.
shareDatas[tostring(b)]=3 end end return a.shareDatas[tostring(b)]end return 0 end function setShareStateByShareId(a,b,c
)if a.shareDatas[tostring(b)]then a.shareDatas[tostring(b)]=c end end function getRpState(a)if a.isOpenDailyShare then
if g.mainData.actShareInviteData:getDailyShareRpState()then return true end end return a:getGiftRpState()end function
getGiftRpState(a)if a.shareDatas then for b,c in pairs(a.shareDatas)do if c==1 or c==3 then return true end end end
return false end _B(_M,"checkIsOpen",6,"getOpenSwitchEnums",2009)end)_R("game/gamedata/ActShareInviteData",function(...)
module(...,_SC"BindableData",_PS)friendInvite=nil dailyShare=nil isFirstOpenDaily=true function toString(a)return
"ActShareInviteData"end function methodName(a)return g.netConst.CS_ACTIVITY_SHAREINVITE_GETINFO end function parseData(a
,b)if type(b)~="table"then return end a.dailyShare=b["va_rec_share"]a.friendInvite=b["va_rec_invite"]a:
push2FixedTimeRefreshData()end _B(_M,"updateAchievementCompleteNum",5827)function getShareStateByShareId(a,b)if a.
dailyShare[tostring(b)]then if g.timeUtil:checkTimeIsToday(a.dailyShare[tostring(b)])then return 2 end end local c=g.
mainData.configData:getConfig("shareTimeList")if type(c)=="table"and c["daily"]then if g.timeUtil:checkTimeIsToday(c["daily"])then return 3
end else return 0 end return 1 end function setShareStateByShareId(a,b)if not a.dailyShare[tostring(b)]or not g.timeUtil
:checkTimeIsToday(a.dailyShare[tostring(b)])then a.dailyShare[tostring(b)]=g.timeManager:getServerTime()end end function
setShareConfigState(a)local b=g.mainData.configData:getConfig("shareTimeList")if type(b)~="table"then b={}end b["daily"]=g.timeManager:getServerTime()g.
mainData.configData:setConfig("shareTimeList",b)end function setInviteStateByInviteId(a,b)if not a.friendInvite[
tostring(b)]or not g.timeUtil:checkTimeIsToday(a.friendInvite[tostring(b)])then a.friendInvite[tostring(b)]=g.
timeManager:getServerTime()sendNotification(g.noteConst.FRIEND_SHOW_RED_POINT)end end function getInviteStateByInviteId(
a,b)if not a.friendInvite[tostring(b)]then return false end return g.timeUtil:checkTimeIsToday(a.friendInvite[tostring(b
)])end _B(_M,"getRpState",6)function getDailyShareRpState(a)if a.dailyShare then for b,c in pairs(a.dailyShare)do if g.
timeUtil:checkTimeIsToday(c)then return false end end local d=g.mainData.configData:getConfig("shareTimeList")if not d then return false end if d[
"daily"]and g.timeUtil:checkTimeIsToday(d["daily"])then return true end end return false end function getInviteRpState(a
)if a.friendInvite then for b,c in pairs(a.friendInvite)do if g.timeUtil:checkTimeIsToday(c)then return false end end
local d=a:getInvitedFaceBookDB()local e=g.mainData.configData:getConfig("invitedIdList")if type(e)=="table"and e["idList"]and d and#e["idList"]==
tonumber(d["quantity"])then return true end end return false end function getInvitedFaceBookDB(a)if a.dbData then return
a.dbData end a.dbData={}local b=g.databaseManager.actShareInviteReader:getAllIds()for c,d in ipairs(b)do local e=g.
databaseManager.actShareInviteReader:getRowById(d)if e.type==1 then a.dbData=e end end return a.dbData end _B(_M,
"getOpenSwitchEnums",2009)end)_R("game/gamedata/ActSingleRechargeNewData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)_csMethodConst="CS_ACTIVITY_RECHARGEREWARD_GETINFO_NEW"
_useOpenServerWindow=true _openServerCfgFn="getActSingleRechargeNewOpen"_openServerDaysFn="getActSingleRechargeNewDays"
function ctor(a)super.ctor(a)a.singleRechargeChange=false end _B(_M,"actSingleRechargeNewIsOpen",262)function parseData(
a,b)a:push2FixedTimeRefreshData()if not a:actSingleRechargeNewIsOpen()then Logger.showWarning("单充回馈未开启！")return end a.
info_changed=false a.info=b a:_bindGoldRecharge(true)end function _applySingleRechargeGold(a,b)if not a:
actSingleRechargeNewIsOpen()then return end local c=a.info or{}local d=tostring(b/10)if c[d]then c[d]["max_num"]=c[d][
"max_num"]+1 a.singleRechargeChange=not a.singleRechargeChange end a.info=c end function _rechargeChange(a)local b=g.
mainData.userdata.gold_recharge_accum_all-a.gold_recharge_accum_all a.gold_recharge_accum_all=g.mainData.userdata.
gold_recharge_accum_all a:_applySingleRechargeGold(b)end function onRechargeAccum(a,b)local c=b.data["num"]*10 a.
gold_recharge_accum_all=a.gold_recharge_accum_all+c a:_applySingleRechargeGold(c)end function getDBReaderRowById(a,b)
return g.databaseManager.actSingleRechargeNewReader:getRowById(b)end end)_R("game/gamedata/ActSixYearBossData",function(
...)module(...,seeall("game.gamedata.base.BaseSixYearActivityData"),_PS)RpNode=_RS"redPoint.RpNode"_className=
"SixYearBossData"_csMethodLiteral="activityAnniversary6Boss.getInfo"_festivalConst="ACTIVITY_SIXYEARBOSS"function ctor(a
)super.ctor(a)a.defeat_num=0 a.buy_num=0 a.isTimeRefresh=false end function checkIsOpen(a)if not g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_196)then return false end local b=a:checkIsShow()return b and true
or false end _B(_M,"isFunctionOpen",264)function getBossData(a)if g.util.tableIsNil(a._bossData)then a._bossData=a:
getDbReader():getRowById(1)end return a._bossData end function parseData(a,b)if b=="not open"then return end a.data=b a:
setData(b)if not a.rpNode_root then a:creatRpNode()end a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)
local b=a:checkIsShow()if b then a.defeat_num=0 a.buy_num=0 a.isTimeRefresh=not a.isTimeRefresh end a:refreshStage()end
function setData(a,b)if type(b)~="table"then return end a.defeat_num=b.defeat_num a.buy_num=b.buy_num a["va_copy"]=b.
va_copy end _B(_M,"getSoaringConfigReader",888)function defeatTimes(a)local b=g.mainData.actSixYearData:getConfigData()
return b.defeat_times+(a.buy_num or 0)-(a.defeat_num or 0)end _B(_M,"addBuyNum",1038)function addDefeatNum(a)a.
defeat_num=a.defeat_num+1 end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_196}end function showRedPoint(
a)if not a:checkIsShow()then return false end return a:defeatTimes()>0 end end)_R("game/gamedata/ActSixYearData",
function(...)module(...,_SC"BindableData",_PS)function ctor(a)super.ctor(a)a._showTips={}end function toString(a)return
"ActSixYearData"end _B(_M,"methodName",2,"parseData",36,"refreshData",36)function getConfigData(a)if a._configData then
return a._configData end a._configData=g.databaseManager.activitySixYearConfigReader:getRowById(1)return a._configData
end function getLhIdByName(a,b)if a.lh_data and a.lh_data[b]then return a.lh_data[b]end a.lh_data={}local c=a:
getConfigData().motion_id for d,e in pairs(c)do a.lh_data[e[4]]=e[5]end return a.lh_data[b]end function
setNotShowTipsByName(a,b,c)a._showTips[b]=c end function getNotShowTipsName(a,b)local c=false if a._showTips[b]then c=a.
_showTips[b]end return c end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_196}end _B(_M,"isFunctionOpen",
540)function isOpen(a,b)local c,d=g.mainData.sixYearSignData:checkIsShow()if c then return true end c,d=g.mainData.
sixYearBossData:checkIsShow()if c then return true end c,d=g.mainData.actSixYearFundData:checkIsShow()if c then return
true end c,d=g.mainData.actSixYearVipData:checkIsShow()if c then return true end c,d=g.mainData.shopActSixYearData:
checkIsShow()if c then return true end return false end end)_R("game/gamedata/ActSixYearFundData",function(...)module(
...,seeall("game.gamedata.base.BaseSixYearActivityData"),_PS)RpNode=_RS"redPoint.RpNode"_csMethodConst=
"CS_SIXYEAR_FUND_GETINFO"_festivalConst="ACTIVITY_SIXYEAR_FUND"function addNoter(a)if a.cur_recharge_goldNum then return
end a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a.onRechargeChange,a)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end end function parseData(a,b)a:
push2FixedTimeRefreshData()g.util.dump(b,"CS_SIXYEAR_FUND_GETINFO==========")if type(b)~="table"or b=="close"or not a:
isOpen(true)then return end a.data=b a.recAllBuyReward=b.recAllBuyReward or false a.recharge=b.recharge or{}a.
rewardRecInfo=b.rewardRecInfo or{}if not a.rpNode_root then a:creatRpNode()end a:addNoter()end function getGearNum(a)
local b=a:getAllDbData()or{}return#b end function creatRpNode(a)a.rpNode_root=a.RpNode:new()a.rpNode_root:
setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_all_reward=a.RpNode:new()a.rpNode_all_reward:
setLeafCheckCallback(function()return a:checkCanGetBoxReward()end)a.rpNode_root:addChild(a.rpNode_all_reward)for b=1,a:
getGearNum()do a["rpNode_"..b]=a.RpNode:new()a["rpNode_"..b]:setLeafCheckCallback(function()return a:checkRpNode(b)end)a
.rpNode_root:addChild(a["rpNode_"..b])end a:refreshStage()end function checkCanGetBoxReward(a)if not g.festivalManager:
isOpen(g.festivalConst.ACTIVITY_SIXYEAR_FUND)then return end if a["recAllBuyReward"]then return false end for b,c in
pairs(a:getDbReader():getAllIds())do if not a:getIsRechargedByType(c)then return false end end return true end function
checkRpNode(a,b)if not a:checkIsShow()then return false end return a:getCanGetRewardByType(b)end function showRedPoint(a
)if not a:checkIsShow()or not a.data then return false end for b=1,a:getGearNum()do if a:checkRpNode(b)then return true
end end return a:checkCanGetBoxReward()end function getRechargeTimeByType(a,b)if not a["recharge"]then return 0 end
return a["recharge"][tostring(b)]or 0 end _B(_M,"getIsRechargedByType",2681)function getRewardDataByType(a,b)return a[
"rewardRecInfo"][tostring(b)]end function getIsReceiveByTypeAndDay(a,b,c)local d=a:getRewardDataByType(b)if d then local
e=tonumber(c)for f,g in ipairs(d)do if g==e then return true end end end return false end function
getIsCanReceiveByTypeAndDay(a,b,c)if not a:getIsRechargedByType(b)or a:getIsReceiveByTypeAndDay(b,c)then return end
local d=g.timeUtil:getToday0AmTimeStamp(a:getOpenTime())local e=g.timeUtil:getToday0AmTimeStamp(g.timeManager:
getServerTime())if math.ceil((e+1-d)/86400)>=c then return true end end function getCanGetRewardByType(a,b)if a:
getIsRechargedByType(b)then local c=a:getDbReader():getRowById(b)for d=1,c["time"]do if a:getIsCanReceiveByTypeAndDay(b,
d)then return true end end end return false end function checkIsShow(a)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_SIXYEAR_FUND)then return false,lang("translate_3441")end local b=a:getDbReader()local c=b:getRowById(1)[
"charge_time"]local d=g.timeUtil:getToday0AmTimeStamp(a:getOpenTime())if(g.timeManager:getServerTime()-d)<c*86400 then
return true end for e,f in pairs(b:getAllIds())do if a:getIsRechargedByType(f)then return true end end return false,
lang("translate_3442")end _B(_M,"onRechargeAccum",2682)function onRechargeChange(a)a:rechargeChange()end function
rechargeChange(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIXYEAR_FUND)then return end local c=a:
getDbReader()if not c then return end local d=c:getRowById(1)local e=g.timeManager:getServerTime()local f=g.timeUtil:
getToday0AmTimeStamp(a:getOpenTime())if e>=(f+d["charge_time"]*24*3600)then return end local h=b or(g.mainData.userdata.
gold_recharge_accum_all-a.cur_recharge_goldNum)for i,j in pairs(c:getAllIds())do local k=c:getRowById(j)if h==(k["price"
]*10)then a["recharge"]=a["recharge"]or{}local l=a["recharge"][tostring(j)]if not l or l<=0 then a["recharge"][tostring(
j)]=math.ceil((e-f)/86400)if a["rpNode_"..j]then a["rpNode_"..j]:clearState()end sendNotification(g.noteConst.
NOTE_SIX_YEAR_FUND_UPDATE_RED)end break end end if a.rpNode_all_reward then a.rpNode_all_reward:clearState()end a.
cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all end end)_R("game/gamedata/ActSixYearSignData",function(
...)module(...,seeall("game.gamedata.base.BaseSixYearActivityData"),_PS)RpNode=_RS"redPoint.RpNode"REC_STATE={NOT_ACH=1,
CAN_REC=2,HAS_REC=3,CAN_REG=4,}_className="actSixYearSignData"_csMethodConst="CS_SIXYEAR_SIGN_GETINFO"_festivalConst=
"ACTIVITY_SIXYEARSIGN"function ctor(a)a._data={}a._signDays=0 a._curSigned=false a._counterSignNum=0 end _B(_M,
"isFunctionOpen",8)function parseData(a,b)if not a.rpNode_root then a:creatRpNode()end a:push2FixedTimeRefreshNoDelay()
if not a:checkIsShow()then return end a:initSignData()a:initCostNum()if b and b.sign then for c,d in pairs(b.sign)do if
a._data[d.idx]then a._data[d.idx].recState=d.progress if a._data[d.idx].days>a._signDays then a._signDays=a._data[d.idx]
.days end end end end a._counterSignNum=b.supplement or 0 end function initSignData(a)a._data={}a._DBdata=a:getDbReader(
)for b,c in ipairs(a._DBdata:getAllIds())do local d=a._DBdata:getRowById(c)a._data[d.id]=d a._data[d.id].recState=
REC_STATE.NOT_ACH end end function initCostNum(a)a.configData=g.mainData.actSixYearData:getConfigData()a._constData={}
for b,c in pairs(a.configData.resign_cost)do if c[1]==999 then a._constData["max"]=c[2]else a._constData[c[1]]=c[2]end
end end function getCostByIdx(a,b)if a._constData[b]and a._constData[b]~=0 then return a._constData[b]end return a.
_constData["max"]end function getCurCost(a)return a:getCostByIdx(a._counterSignNum+1)end function updateSignData(a)for b
,c in pairs(a._data)do if c.days==a._signDays and c.recState==REC_STATE.NOT_ACH then c.recState=REC_STATE.CAN_REC end if
c.days<a._signDays and c.recState==REC_STATE.CAN_REC then c.recState=REC_STATE.CAN_REG end end end function recSignData(
a,b)if a._data[b.id]then a._data[b.id].recState=REC_STATE.HAS_REC end end function fixedTimeRefreshNoDelay(a)local b=a:
checkIsShow()if b then a._curSigned=false a._signDays=a._signDays+1 a:updateSignData()a:refreshStage()sendNotification(g
.noteConst.ACT_SIXYEAR_SIGN)end end _B(_M,"getOpenSwitchEnums",37)function showRedPoint(a)if not a:checkIsShow()then
return false end if#a._data<=0 then return true end for b,c in ipairs(a._data)do if c.recState==REC_STATE.CAN_REC then
return true end end return false end end)_R("game/gamedata/ActSixYearVipData",function(...)module(...,seeall(
"game.gamedata.base.BaseSixYearActivityData"),_PS)VipGearDto=_RM"activity.actSixyear.actSixYearVip.dto.VipGearDto"RpNode
=_RS"redPoint.RpNode"_csMethodConst="CS_SIXYEAR_VIP_GETINFO"_festivalConst="ACTIVITY_SIXYEAR_VIP"function ctor(a)super.
ctor(a)a.vipDtos={}end function addNoter(a)g.mainData.userdata:bindSetter("vip",a.onVipChange,a)end function parseData(a
,b)if type(b)~="table"or b=="close"or not a:isOpen(true)then return end a.data=b a.buyInfo=b.buy_info or{}a.vipDtos={}a:
initDto()if not a.rpNode_root then a:creatRpNode()end a:push2FixedTimeRefreshData()a:addNoter()end function initDto(a)
for b,c in ipairs(a:getAllDbData())do local d=a.VipGearDto:new()d:initData({item_id=c.id,buy_num=a.buyInfo[tostring(c.id
)]or 0,itemDb=c,})table.insert(a.vipDtos,d)end end function onVipChange(a)if a.rpNode_root then a.rpNode_root:
clearState()end end function showRedPoint(a)if not a:checkIsShow()then return false end for b,c in ipairs(a.vipDtos)do
if c:isShowRedPoint()then return true end end return false end end)_R("game/gamedata/ActStarCodeData",function(...)
module(...,seeall("game.gamedata.base.BaseStarActivityData"),_PS)growUpData={}_className="ActGrowUpData"_csMethodConst=
"CS_ACTIVITY_STAR_CODE_OPEN_GETINFO"_dataField="codedata"_readerKey="activityStarCodeReader"_starConstKey=
"ACTIVITY_CODE"function parseData(a,b)a:_parseStarRows(b,function(a,b)return a[tostring(b)]==true end,function(a)if a.
flag==nil or a.flag~=1 then a.path=string.format("%s%s.png",g.resPathConst.GameImage,a.path)a.name_path=string.format(
"%s%s.png",g.resPathConst.GameImage,a.name_path)end a.flag=1 end)end function getCodeData(a)return a.codedata end _B(_M,
"checkIsGetRewardByLv",3105)end)_R("game/gamedata/ActStarLevelData",function(...)module(...,seeall(
"game.gamedata.base.BaseStarActivityData"),_PS)_className="ActStarLevelData"_csMethodConst=
"CS_ACTIVITY_STAR_LEVEL_OPEN_GETINFO"_dataField="starLvData"_readerKey="activityStarLevelReader"_starConstKey=
"ACTIVITY_LEVEL"function parseData(a,b)a:_parseStarRows(b,function(a,b,c)return a.maked[tostring(c.lv)]==true end)end
function getStarLevelData(a)return a.starLvData end function isopen(a)local b=g.timeUtil:getSecondByString(g.
openServerTime)local c=g.timeUtil:getToday0AmTimeStamp(b)local d=g.timeManager:getServerTime()local e=math.ceil((d-c)/
86400)local f=g.databaseManager.currentConfigReader:activityStarPlayTime()local h=c+f*86400 return e<=f,b,h end _B(_M,
"getStartAndEndTime",2)end)_R("game/gamedata/ActStarRainData",function(...)module(...,_SC"BindableData",_PS)rainData={}
function toString(a)return"ActStarRainData"end function methodName(a)return g.netConst.CS_ACTIVITY_STAR_RAIN_GETINFO end
function parseData(a,b)if g.SDKUtil.getAppleReviewState()or g.mainData.starLevelData:isopen()==false then return end
local c=function()if a.isRain~=nil then return end a.isRain=b a.timeId=-1 a.isRainEnd=false a:initTime()end g.
festivalManager:updateRemoteCsv(c)Logger.showInfo("ActStarRainDatapr--")end function getCurRainStartAndEndTimeTime(a)
local b=g.databaseManager.activityStarRainReader:getAllIds()Logger.showInfo("getCurRainStartAndEndTimeTime--%s,%s",b,g.
timeManager:getServerTime())local c=g.timeManager:getServerTime()for d,e in ipairs(b)do local f=a:getRainDataById(e)
local h=f["get_packet_time"][1]local i=f["get_packet_time"][2]a.openTime,a.closeTime=g.timeUtil:
caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),h,i)Logger.showInfo("interval-openTime-%s--%s--%s--%s",h,i,a.
openTime,a.closeTime)if c<a.closeTime then return e end end local j=a:getRainDataById(b[1])local k=j["get_packet_time"][
1]local l=j["get_packet_time"][2]a.openTime1,a.closeTime1=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:
getServerTime(),k,l)Logger.showInfo("interval-openTime2-%s--%s",k,l)return b[#b]end function
getCurRainStartAndEndTimeTimeItem(a)if a.RainId==nil then return a.RainId else return a:getCurRainStartAndEndTimeTime()
end end function getNextInterval(a)local b=nil local c=g.timeManager:getServerTime()if c<a.openTime then b=a.openTime-c
elseif c>=a.openTime and c<a.closeTime then local d=g.databaseManager.activityStarRainReader:getAllIds()local e=a.RainId
if a.RainId>=#d then e=1 else e=e+1 end local f=a:getRainDataById(e)local h=f["get_packet_time"][1]local i=f[
"get_packet_time"][2]local j=g.timeManager:getServerTime()local k,l=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:
getServerTime(),h,i)if j<k then b=k-j else b=k+24*60*60-j end elseif c>=a.closeTime then b=a.openTime1+24*60*60-c end
return b end function getRainAllStartTime(a)local b={}local c=g.databaseManager.activityStarRainReader:getAllIds()for d,
e in ipairs(c)do local f=a:getRainDataById(e)Logger.showInfo("getRainDataById--%s",f)local h=f["get_packet_time"][1]
local i=f["get_packet_time"][2]local j,k=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),h,i)b[d]=j
end return b end _B(_M,"getRainDataById",1355)function getActPriority(a)return g.databaseManager.activityStarReader:
getNodePriorityById(g.activityStarConst.ACTIVITY_RAIN)end function getActConfig(a)return g.databaseManager.
activityStarReader:getInfoById(g.activityStarConst.ACTIVITY_RAIN)end function canRain(a)if g.mainData.starLevelData:
isopen()==false then return false end Logger.showInfo("self.isRain-2-%s",a.isRain)return a.isRain end function initTime(
a)a.RainId=a:getCurRainStartAndEndTimeTime()Logger.showInfo("self.RainId--%s",a.RainId)if a.RainId then a:setRainTime()
end end function setRainTime(a)local b=a:getIntervalTime()Logger.showInfo("interval---%s",b)a:startTime(b)end function
getIntervalTime(a)local b=nil local c=g.timeManager:getServerTime()if c<a.openTime then a.isRainEnd=false b=a.openTime-c
elseif c>=a.openTime and c<a.closeTime then b=a.closeTime-c a.isRainEnd=true elseif c>=a.closeTime then a.isRainEnd=
false b=a.openTime1+24*60*60-c end Logger.showInfo("getIntervalTime--%s,%s",a.isRainEnd,b)return b end _B(_M,"startTime"
,4011)function onTime(a)if a.isRainEnd then a.isRain=false else a.isRain=true end Logger.showInfo("g.isRain()--%s",a.
isRain)g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_RAIN]:clearState()g.actStarRedPointManager.rpNodes[
g.activityStarConst.ACTIVITY_RAIN]:setState(a.isRain)a:initTime()end _B(_M,"closeTimer",3594)function showRedPoint(a)
return a.isRain end end)_R("game/gamedata/ActTimeLimitGiftData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)_csMethodConst="CS_ACTIVITY_TIME_LIMIT_GIFT_GETINFO"
_useOpenServerWindow=true _openServerCfgFn="getActTimeLimitGiftOpen"_openServerDaysFn="getActTimeLimitGiftDays"function
ctor(a)super.ctor(a)a.choose_info=nil a.battle_failed=false a.battle_failed_back_main_first=true end _B(_M,
"actTimeLimitGiftIsOpen",262)function parseData(a,b)a:push2FixedTimeRefreshData()if not a:actTimeLimitGiftIsOpen()then
Logger.showWarning("天降洪福未开启！")return end a.info_changed=false a.info=b a:_bindGoldRecharge(true)end function
_applyGiftRechargeGold(a,b)local c=a:rechargePriceIndexTab(b/10)if not c then return end local d=g.timeManager:
getServerTime()local e=a.info for f,h in ipairs(e)do if c.cfg_index==h.cfg_index and c.recharge_index==h.recharge_index
then e[f].recharge_time=d e[f].recv_over_time=d+c.time break end end a.info=e end function _rechargeChange(a)local b=g.
mainData.userdata.gold_recharge_accum_all-a.gold_recharge_accum_all a.gold_recharge_accum_all=g.mainData.userdata.
gold_recharge_accum_all a:_applyGiftRechargeGold(b)end function onRechargeAccum(a,b)local c=b.data["num"]*10 a.
gold_recharge_accum_all=a.gold_recharge_accum_all+c a:_applyGiftRechargeGold(c)end function rechargePriceIndexTab(a,b)
local ch=a.choose_info local d=a:getInfoForView()if ch and ch.recharge_time==0 then local cf=a:getDBReaderRowById(ch.cfg_index)local cr=tonumber(cf and cf["recharge"..ch.recharge_index])if cr and(b==cr or b*10==cr)then return{cfg_index=ch.cfg_index,recharge_index=ch.recharge_index,time=cf["time"..ch.recharge_index]}end end
local c=#g.databaseManager.actTimeLimitGiftPanelReader:getAllIds()for e=1,c do local f=a:
getDBReaderRowById(e)for h=1,f.sum_num do local req=tonumber(f["recharge"..h])for i,j in ipairs(d)do if j.cfg_index==e and j.recharge_index==h and j.recharge_time==0 and req and(b==req or b*10==req)then return{cfg_index=e,recharge_index=h,time=f["time"..h]}end end end end end function getChooseInfo(a)
return a.choose_info end function setChooseInfo(a,b)a.choose_info=b end function getDBReaderRowById(a,b)return g.
databaseManager.actTimeLimitGiftPanelReader:getRowById(b)end function getInfoForView(a)local b={}local c=g.timeManager:
getServerTime()for d,e in ipairs(a:getInfo())do if e.recharge_time==0 then if e.open_time<=c and c<e.over_time then
table.insert(b,e)end elseif e.recv_time==0 and e.recharge_time<=c and c<e.recv_over_time then table.insert(b,e)end end
return b end _B(_M,"checkTimeLimitGiftRP",6)end)_R("game/gamedata/ActTreasureBowlData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)_csMethodConst="CS_ACTIVITY_TREASURE_BOWL_GETINFO"_festivalConst=
"ACTIVITY_JUBAOPEN"function actTreasureBowlIsOpen(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_JUBAOPEN)
then return false end if a:getActStage()==g.actTreasureBowlConst.GET_REWARD_STAGE and a:getInfo().gold_num<=0 then
return false end return true end function parseData(a,b)a:push2FixedTimeRefreshData()if not g.festivalManager:isOpen(g.
festivalConst.ACTIVITY_JUBAOPEN)then Logger.showWarning("聚宝盆活动未开启！")return end a.info_changed=false a.info=b a:
_bindGoldRecharge(true)end function _applyBowlGoldDelta(a,b)if a:getActStage()==g.actTreasureBowlConst.GET_REWARD_STAGE
then return end local c=a.info c.gold_num=c.gold_num+b/10 local d=c.va_time for e,f in ipairs(a:getDbData())do if not d[
tostring(e)]and c.gold_num>=f.recharge then c.va_time[tostring(e)]=g.timeManager:getServerTime()end end a.info=c end
function _rechargeChange(a)local b=g.mainData.userdata.gold_recharge_accum_all-a.gold_recharge_accum_all a.
gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all a:_applyBowlGoldDelta(b)end function
onRechargeAccum(a,b)local c=b.data["num"]*10 a.gold_recharge_accum_all=a.gold_recharge_accum_all+c a:
_applyBowlGoldDelta(c)end function getActRechargeEndTime(a)return a:getActStartTime()+a:getDbData()[1].buytime*86400 end
function getActStage(a)local b=a:getActStartTime()local c=b+a:getDbData()[1].buytime*86400 local d=a:getActEndTime()
local e=g.timeManager:getServerTime()if b<=e and e<c then return g.actTreasureBowlConst.BUY_STAGE end if c<=e and e<=d
then return g.actTreasureBowlConst.GET_REWARD_STAGE end end function getRechargeGoldNum(a)return a:getInfo().gold_num or
0 end function rechargeTypeInfo(a)local b=a:getRechargeGoldNum()local c={}for d,e in ipairs(a:getDbData())do c[d]=(b>=e.
recharge)and g.actTreasureBowlConst.ALREADY_BUY or g.actTreasureBowlConst.NOT_BUY end return c end function
rewardAlreadyGet(a,b,c)local d=a:getInfo().va_reward[tostring(b)]if not d then return false end for e,f in pairs(d)do if
tonumber(f)==c then return true end end return false end function dayPassInRewardStage(a)local b=g.timeManager:
getServerTime()-g.timeUtil:getToday0AmTimeStamp(a:getActRechargeEndTime())return math.ceil(b/86400)end function
dayPassByRequireRecharge(a,b)local vt=a:getInfo().va_time local c=(type(vt)=="table"and vt[tostring(b)])or g.timeManager:getServerTime()local d=g.timeManager:getServerTime()-g.timeUtil:
getToday0AmTimeStamp(c)return math.ceil(d/86400)end function checkActTreasureBowlRP(a)if not a:actTreasureBowlIsOpen()
then return false end local b=g.mainData.configData:getConfig("open_treasure_bowl_time")if not b or not g.timeUtil:
checkTimeIsToday(b)then return true end for c,d in ipairs(a:rechargeTypeInfo())do if d==g.actTreasureBowlConst.
ALREADY_BUY then local e=math.min(a:getDbData()[c].rewardtime,a:dayPassByRequireRecharge(c))for f=1,e do if not a:
rewardAlreadyGet(c,f)then return true end end end end return false end end)_R("game/gamedata/ActValentineData",function(
...)module(...,_SC"BindableData",_PS)function toString(a)return"ActValentineData"end function methodName(a)return g.
netConst.CS_ACTIVITY_VALENTINE_GETINFO end function addBindable(a)g.mainData.bagData:bindSetter("bagChange",a.
resetRedPoint,a)end function parseData(a,b)a.total_reward={}a.unlock=0 if g.SDKUtil.getAppleReviewState()then return end
if type(b)~="table"or next(b)==nil then return end if b==false then return end local c=g.festivalManager:getDb(g.
festivalConst.ACTIVITY_FESTIVAL_VALENTINE)if c==nil then return end a.dbItem=c:getRowById(1)a.resourse_id=a.dbItem[
"rose"][1][2]a.love_num=b.love_num a.love_num_total=b.love_num_total a.rec_box=b.va_rec_box a.total_reward=a:
getRewardsByIds(b.va_rewardId)a:resetUnlock()a:resetLuckInfo()a:addBindable()a:resetRedPoint()end function resetUnlock(a
)a.tb_action=a.dbItem["action0"]a.tb_action_flag=1 for b,c in pairs(a.dbItem["number"])do if a.love_num_total>=c then if
a.tb_action_flag<=3 then a.tb_action=a.dbItem["action"..b]a.tb_action_flag=b+1 end end end end _B(_M,
"fixedTimeRefreshData",2,"setCurLuckNum",36)function resetRedPoint(a)local b=false if a.resourse_id~=nil and a.luckInfo
~=nil and(g.mainData.bagData:getNumByTempId(a.resourse_id)>=1 or a:isCanReceive()==true)then b=true end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_QINGRENJIEHUODONG,isShow=b,isAct=
true})end function resetLuckInfo(a)a.luckInfo={}local b=a.dbItem["number"]local c=a.love_num if#(a.rec_box)==#(b)then a.
rec_box={}end for d=1,#(b)do local e={}e.need_luck=b[d]e.reward=a.dbItem["love_reward"..d]e.state=0 e._type=a.dbItem[
"gift_type"][d]if e.need_luck<=c then e.state=1 for f,g in pairs(a.rec_box)do if g==e.need_luck then e.state=-1 end end
else e.state=0 end a.luckInfo[d]=e end return a.luckInfo end function isCanReceive(a)for b,c in pairs(a.luckInfo)do if c
.state==1 then return true end end return false end function resetLuckNum(a)local b=a.dbItem["number"][#(a.dbItem[
"number"])]local c=true if a.love_num>=b then for d,e in pairs(a.luckInfo)do if e.state~=1 then c=false end end if c==
true then a.love_num=a.love_num-b end end a:resetLuckInfo()return c end function getLuckInfo(a)return a.luckInfo end
function getRewardsByIds(a,b)local c={}for d,e in pairs(b)do table.insert(c,a.dbItem["love_reward"][e+1])end return c
end function addRewardsToTotal(a,b)for c,d in pairs(b)do table.insert(a.total_reward,d)end end function getTotalReward(a
)return a.total_reward end function getCurLuckNum(a)return a.love_num end function setLuckNum(a,b)a.love_num=b end
function setTotalLuckNum(a,b)a.love_num_total=b a:resetUnlock()end function receiveBox(a,b)table.insert(a.rec_box,b)end
function isopen(a)local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_VALENTINE)if b==nil then return
false,0 end local c=b.startTime local d=g.timeManager:getServerTime()local e=b.endTime return(d<=e and d>=c),e-d,e end
end)_R("game/gamedata/ActVipBenefitData",function(...)module(...,_SC"BindableData",_PS)vipBenefitData=nil
weeklyBenefitData=nil function toString(a)return"ActVipBenefitData"end function methodName(a)return g.netConst.
CS_ACTIVITY_VIP_GET_BENEFIT_INFO end function parseData(a,b)a.showRedPoint2=true if type(b)~="table"then return end a.
vipBenefitData=b["daily"]a.weeklyBenefitData=b["weekly"]a.weekGiftData=b["weekGift"]a:push2FixedTimeRefreshData()a:
setWeekGiftRefreshData()end _B(_M,"fixedTimeRefreshData",175)function setWeekGiftRefreshData(a)if a.weekGiftData then if
not a.weekGiftData["time"]then a.weekGiftData["time"]=0 end local b=a:getMondayTimeByTimeStamp(a.weekGiftData["time"])
local c=a:getMondayTimeByTimeStamp(g.timeManager:getServerTime())if not(b==c)then a.weekGiftData["buyInfo"]={}end end
end function getMondayTimeByTimeStamp(a,b)local c=g.timeUtil:getToday0AmTimeStamp(b)local d=tonumber(os.date("%w",b))if
d==0 then d=7 end local e=d-1 local f=e*24*60*60 local h=g.timeUtil:getToday0AmTimeStamp(c-f)return h end _B(_M,
"checkIsWeekDayByDay",4222)function checkShowRedPoint1(a)local b=g.databaseManager.activityReader:getNodeIdById(g.
activityConst.ACTIVITY_8)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end local c=g.
databaseManager.activityVipBenefitReader:getAllIds()local d=g.mainData.userdata.vip for e,f in ipairs(c)do local h=g.
databaseManager.activityVipBenefitReader:getRowById(f)if h["vip_level"]<=d and not a:checkIsGetRewardByVip(h["vip_level"
])then return true end end return false end function checkIsGetRewardByVip(a,b)local c=a.vipBenefitData if not c then
return false end for d,e in pairs(c)do if b==tonumber(e)then return true end end return false end function
checkShowRedPoint2(a)if a:getOpenServerDay()<=7 then return false end local b=g.databaseManager.activityReader:
getNodeIdById(g.activityConst.ACTIVITY_8)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end local c=
g.databaseManager.activityVipWeeklyGiftReader:getAllIds()local d={}for e,f in ipairs(c)do local h=g.databaseManager.
activityVipWeeklyGiftReader:getRowById(f)if h["lv"]<=g.mainData.userdata.level then local i=a.weekGiftData["buyInfo"]
local j=h.num-(i[tostring(h.id)]or 0)if j>0 then local k=g.mainData.configData:getConfig("initActVipStamp2")if g.
timeUtil:checkTimeIsToday(k)then return false else g.mainData.configData:setConfig("initActVipStamp2",g.timeManager:
getServerTime())return true end end end end return false end _B(_M,"getOpenServerDay",5630)function getOpenSwitchEnums(a
)return{g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_8)}end end)_R(
"game/gamedata/ActWebActivityData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.info={}end _B(_M,
"methodName",2)function checkIsOpen(a)return a:actFamousRaffIsOpen()end _B(_M,"isFunctionOpen",264)function
actFamousRaffIsOpen(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_203)then return false end a.
_data=g.databaseManager.activityWebActivity:getRowById(1)if g.isSDK then local b=g.SDKUtil.getPL()if not a._data then
return false end for c,d in pairs(a._data.server_notopen)do if b==d then return false end end end local e=g.timeManager:
getServerTime()local f=g.timeUtil:getSecondByString(string.sub(a._data.start_time,3,14))local h=g.timeUtil:
getSecondByString(string.sub(a._data.end_time,3,14))if f>e or h<e then return false end return true end _B(_M,
"parseData",36)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_203}end end)_R(
"game/gamedata/ActWeekFundData",function(...)module(...,_SC"BindableData",_PS)recivelist={}opentime=nil
recharge_reached_time=nil overtime=nil function ctor(a)super.ctor(a)a.cur_recharge_goldNum=0 a.opentime=0 a.
recharge_reached_time=0 a.overtime=0 a.recivelist={}a.isBind=false end function toString(a)return"ActWeekFundData"end
function methodName(a)return g.netConst.CS_ACTIVITY_WEEKFUND_GETINFO end function parseData(a,b)if type(b)~="table"then
return end a.opentime=b.create_time if b["va_rec_info"]then a.recharge_reached_time=b["va_rec_info"]["1"]["rechargeTime"
]a.recivelist=b["va_rec_info"]["1"]["rec"]a.overtime=b["va_rec_info"]["1"]["rewardTime"]end a:push2FixedTimeRefreshData(
)sendNotification(g.noteConst.NOTE_ACT_WEEKFUND_UPDATE_LAYER)if a.isBind then return end if not a:getIsExpired()then
return end a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._rechargeChange,a)regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)a.
isBind=true end _B(_M,"fixedTimeRefreshData",175,"setCurRechargeGoldNum",574)function _rechargeChange(a)local b=(g.
mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)a:setCurRechargeGoldNum(g.mainData.userdata.
gold_recharge_accum_all)a:addRechargeNum(b)end function onRechargeAccum(a,b)local c=b.data["num"]*10 or 0 a:
addRechargeNum(c)end function addRechargeNum(a,b)a:getDbData()if not a.dbDatas then return end if a.dbDatas.price*10>b
then return end if a.recharge_reached_time==0 then a.recharge_reached_time=g.timeManager:getServerTime()end
sendNotification(g.noteConst.NOTE_ACT_WEEKFUND_UPDATE_LAYER)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_47]:
clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_47)end function getRpState(a)a:getDbData()if not a
.dbDatas then return end for b=1,a.dbDatas.time[3]do if a:getIsCanReceiveByNum(b)then return true end end return false
end function saveGetReward(a,b)a.recivelist[tostring(b)]=g.timeManager:getServerTime()end function getIsReached(a)return
a.recharge_reached_time~=0 end function getIsReceiveByNum(a,b)if a.recivelist[tostring(b)]then return true end return
false end function getIsCanReceiveByNum(a,b)if not a:getIsReceiveByNum(b)and a:getIsReached()then local c=g.timeUtil:
getToday0AmTimeStamp(a.recharge_reached_time)local d=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())if
math.ceil((d+1-c)/86400)>=b then return true end end return false end function getIsReceiveOver(a)return a.overtime~=0
end function getIsExpired(a)if not a.opentime then return false end a:getDbData()if not a.dbDatas then return false end
if a:getIsReached()then local b=g.timeUtil:getToday0AmTimeStamp(a.recharge_reached_time)if math.ceil((g.timeManager:
getServerTime()-b)/86400)>a.dbDatas.time[4]then return false end else local c=g.timeUtil:getSecondByString(g.
openServerTime)local d=g.timeUtil:getToday0AmTimeStamp(c)local e=g.timeUtil:getToday0AmTimeStamp(a.opentime)if math.
ceil((e-d)/86400)>a.dbDatas.time[1]then return false end if math.ceil((g.timeManager:getServerTime()-e)/86400)>a.dbDatas
.time[2]then return false end end if a:getIsReceiveOver()then return false end return true end function getDbData(a)if a
.dbDatas then return a.dbDatas end local b=g.databaseManager.actWeekFundReader:getAllIds()local c={}for d,e in ipairs(b)
do local f=g.databaseManager.actWeekFundReader:getRowById(e)table.insert(c,f)end a.dbDatas=c[1]return c[1]end end)_R(
"game/gamedata/ActWeekGiftData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.info={}a.info_changed=
false end _B(_M,"methodName",284,"actWeekGiftIsOpen",8)function parseData(a,b)a:push2FixedTimeRefreshData()if not a:
actWeekGiftIsOpen()then Logger.showWarning("周礼包活动未开启！")return end a.info_changed=false if type(b)~="table"then return
end a.info=b a.info.flag_for_client=true a.info.info_changed_type="normal"a.gold_recharge_accum_all=g.mainData.userdata.
gold_recharge_accum_all g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)if not
hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum
,a)end end function _rechargeChange(a)if a.info.close then return end local b=g.mainData.userdata.
gold_recharge_accum_all-a.gold_recharge_accum_all a.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all
local c=a.info local d=b/10 local e=a:getDbData()[g.actWeekGiftConst.DAY_GIFT]local f=a:getDbData()[g.actWeekGiftConst.
WEEK_GIFT]local h=a:getLevelLimitDBData(e)local i=a:getLevelLimitDBData(f)local j=c[g.actWeekGiftConst.DAY_GIFT]local k=
c[g.actWeekGiftConst.WEEK_GIFT]for l,m in ipairs(h)do if m.type==g.actWeekGiftConst.BUY_TYPE_RECHARGE and d==m.recharge
then if not j[tostring(m.id)]then j[tostring(m.id)]={}j[tostring(m.id)].received_num=0 j[tostring(m.id)].total=1 break
end if j[tostring(m.id)]and j[tostring(m.id)].total<m.buy_times then j[tostring(m.id)].total=j[tostring(m.id)].total+1
break end end end for n,o in ipairs(i)do if o.type==g.actWeekGiftConst.BUY_TYPE_RECHARGE and d==o.recharge then if not k
[tostring(o.id)]then k[tostring(o.id)]={}k[tostring(o.id)].received_num=0 k[tostring(o.id)].total=1 break end if k[
tostring(o.id)]and k[tostring(o.id)].total<o.buy_times then k[tostring(o.id)].total=k[tostring(o.id)].total+1 break end
end end c.flag_for_client=(not c.flag_for_client)and true or false c.info_changed_type="normal"a.info=c end function
onRechargeAccum(a,b)if a.info.close then return end local c=b.data["num"]*10 a.gold_recharge_accum_all=a.
gold_recharge_accum_all+c local d=a.info local e=c/10 local f=a:getDbData()[g.actWeekGiftConst.DAY_GIFT]local h=a:
getDbData()[g.actWeekGiftConst.WEEK_GIFT]local i=a:getLevelLimitDBData(f)local j=a:getLevelLimitDBData(h)local k=d[g.
actWeekGiftConst.DAY_GIFT]local l=d[g.actWeekGiftConst.WEEK_GIFT]for m,n in ipairs(i)do if n.type==g.actWeekGiftConst.
BUY_TYPE_RECHARGE and e==n.recharge then if not k[tostring(n.id)]then k[tostring(n.id)]={}k[tostring(n.id)].received_num
=0 k[tostring(n.id)].total=1 break end if k[tostring(n.id)]and k[tostring(n.id)].total<n.buy_times then k[tostring(n.id)
].total=k[tostring(n.id)].total+1 break end end end for o,p in ipairs(j)do if p.type==g.actWeekGiftConst.
BUY_TYPE_RECHARGE and e==p.recharge then if not l[tostring(p.id)]then l[tostring(p.id)]={}l[tostring(p.id)].received_num
=0 l[tostring(p.id)].total=1 break end if l[tostring(p.id)]and l[tostring(p.id)].total<p.buy_times then l[tostring(p.id)
].total=l[tostring(p.id)].total+1 break end end end d.flag_for_client=(not d.flag_for_client)and true or false d.
info_changed_type="normal"a.info=d end function fixedTimeRefreshData(a)if a.info.close then return end a:resetState()a.
info_changed=true local b={}local c=a:getViewData(g.actWeekGiftConst.DAY_GIFT)for d,e in ipairs(c)do if e.gold==0 then
table.insert(b,e.id)end end local f={}local h=a:getViewData(g.actWeekGiftConst.WEEK_GIFT)for i,j in ipairs(h)do if j.
gold==0 then table.insert(f,j.id)end end local k=a.info k.day_level=g.mainData.userdata.level k.day_gift={}for l,m in
ipairs(b)do k.day_gift[tostring(m)]={}k.day_gift[tostring(m)].received_num=0 k.day_gift[tostring(m)].total=1 end k.
flag_for_client=(not k.flag_for_client)and true or false k.info_changed_type="normal"a.info=k if a:getWeekGiftLeftDays()
==6 then local n=a.info n.week_level=g.mainData.userdata.level n.week_gift={}for o,p in ipairs(f)do n.week_gift[
tostring(p)]={}n.week_gift[tostring(p)].received_num=0 n.week_gift[tostring(p)].total=1 end n.flag_for_client=(not n.
flag_for_client)and true or false n.info_changed_type="normal"a.info=n end end function getWeekGiftLeftDays(a)local b=g.
timeManager:getServerTime()local c=tonumber(os.date("%w",b))c=c==0 and 7 or c local d=7-c return d end _B(_M,
"getInfoChanged",87)function getData(a)return g.databaseManager.actWeekGiftReader end _B(_M,"getInfo",86,"setInfo",579)
function getDbData(a)if a.dbDatas then return a.dbDatas end local b=a:getData()local c=b:getAllIds()local d={}d[g.
actWeekGiftConst.DAY_GIFT]={}d[g.actWeekGiftConst.WEEK_GIFT]={}for e,f in ipairs(c)do local h=b:getRowById(f)if h.tabs==
1 then table.insert(d[g.actWeekGiftConst.DAY_GIFT],h)end if h.tabs==2 then table.insert(d[g.actWeekGiftConst.WEEK_GIFT],
h)end end a.dbDatas=d return d end function getDayGiftData(a)return a:getDbData()[g.actWeekGiftConst.DAY_GIFT]end
function getWeekGiftData(a)return a:getDbData()[g.actWeekGiftConst.WEEK_GIFT]end function getLevelLimitDBData(a,b)local
c={}for d,e in ipairs(b)do local f=e.level[1][1]local g=e.level[1][2]local h=0 if e.tabs==1 then h=a.info.day_level end
if e.tabs==2 then h=a.info.week_level end if h>=f and h<=g then table.insert(c,e)end end return c end function
getViewData(a,b)local c=a:getDbData()[b]local d={}local e=a:getLevelLimitDBData(c)local f=a.info[b]local g=0 for h,i in
ipairs(e)do local j=f[tostring(i.id)]if j and j.total>j.received_num then g=g+1 i.client_index=g table.insert(d,i)end
end for k,l in ipairs(e)do local m=f[tostring(l.id)]if(not m)or(m and m.total==m.received_num and l.buy_times>m.total)
then g=g+1 l.client_index=g table.insert(d,l)end end for n,o in ipairs(e)do local p=f[tostring(o.id)]if p and(p.total==p
.received_num)and(o.buy_times==p.total)then g=g+1 o.client_index=g table.insert(d,o)end end return d end function
refreshRedpoint(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_62]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_62)end function checkActWeekGiftRP(a)if a.info.close then return false end local b=
a:checkDayGiftTabRp()local c=a:checkWeekGiftTabRp()return(b or c)end function checkDayGiftTabRp(a)local b=a.info.
day_gift if not b then return false end for c,d in ipairs(a:getDayGiftData())do local e=b[tostring(d.id)]if e and(e.
total>e.received_num)then return true end end return false end function checkWeekGiftTabRp(a)local b=a.info.week_gift if
not b then return false end for c,d in ipairs(a:getWeekGiftData())do local e=b[tostring(d.id)]if e and(e.total>e.
received_num)then return true end end return false end function getDayGiftInfoById(a,b)local c=0 local d=0 local e=a.
info local f=e[g.actWeekGiftConst.DAY_GIFT][tostring(b)]if f then c=f.received_num d=f.total end return c,d end function
getWeekGiftInfoById(a,b)local c=0 local d=0 local e=a.info local f=e[g.actWeekGiftConst.WEEK_GIFT][tostring(b)]if f then
c=f.received_num d=f.total end return c,d end end)_R("game/gamedata/ActWeeklyData",function(...)module(...,_SC
"BindableData",_PS)ActWeeklyProxy=_RM("activity.actWeekly.ActWeeklyProxy"):ins()_pushConst="CS_WEEKLY_PUSH_UPDATE"
_csMethodConst="CS_WEEKLY_GET_INFO"_actBtnConst="ACTIVITY_64"_taskNumServerField="daily_task_finish"_limitUserdataField=
"activity_weekly_close"_festivalConst="ACTIVITY_WEEKLY"_proxyField="ActWeeklyProxy"_resetOnZero=true function ctor(a)g.
network:regPushCallback(g.netConst[a._pushConst],function(b)a:_pushBuySuccessHandler(b)end,true)end _B(_M,"methodName",
739)function parseData(a,b)if type(b)~="table"then return end a:push2FixedTimeRefreshData()a.playScore=tonumber(b.score)
or 0 if a._taskNumDefaultTable then a.taskNum=type(b[a._taskNumServerField])=="table"and b[a._taskNumServerField]or{}
else a.taskNum=tonumber(b[a._taskNumServerField])or 0 end a.recharge=b.recharge==1 a.vaScore=type(b.vaScore)=="table"and
b.vaScore or{}a.vaTask=type(b.vaTask)=="table"and b.vaTask or{}if g.actRedPointManager then g.actRedPointManager:
setActBtnRp(g.activityConst[a._actBtnConst])end end function _pushBuySuccessHandler(a,b)local c=function()if a.
delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucher then g.alertManager:
showAlert(lang("translate_2672"),function(...)a.recharge=true end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"
),true)return end g.mainData.userdata:addVipExp(b.vipExp)g.rewardManager:addRewardsByFixTb(b.reward,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward)a.recharge=true a:getCurProy():updateTaskNum()if b.
quarterInfo then g.mainData.actQuarterData:setQuarterData(b.quarterInfo)sendNotification(g.noteConst.ACT_QUARTER_REFRESH
)end end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function getCurProy(a)return a[a._proxyField]end function
setVaScore(a,b)a.vaScore[tostring(b)]=true end function getVaScore(a)return a.vaScore or{}end function setVaTask(a,b)a.
vaTask[tostring(b)]=true end function getVaTask(a)return a.vaTask or{}end function setTaskNum(a,b)a.taskNum=b end
function getTaskNum(a)if a._taskNumDefaultTable then return type(a.taskNum)=="table"and a.taskNum or{}end return
tonumber(a.taskNum)or 0 end function setRecharge(a,b)a.recharge=b end function getRecharge(a)return a.recharge or false
end function getPlayScore(a)return a.playScore or 0 end function addPlayScore(a,b)a.playScore=a.playScore+b end function
fixedTimeRefreshData(a)if not a._resetOnZero then return end a.taskNum=0 a:resetState()sendNotification(g.noteConst.
NOTE_WEEKLY_REFRESH)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_64]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_64)end _B(_M,"isFunctionOpen",540)function isOpen(a,b)if not g.festivalManager:
isOpen(a:getActivityName())or a:getLimit()then if not b then g.alertSuspend:showAlert(lang("translate_2934"))end return
false end return true end function getLimit(a)return g.mainData.userdata[a._limitUserdataField]end _B(_M,"getDbData",
1338,"getActivityName",736)function getData(a)return a:getDbData():getRowById(1)end end)_R(
"game/gamedata/ActiveTaskShopData",function(...)module(...,_SC"BindableData",_PS)TemplateItem=_RS"item.TemplateItem"
SHOP_EXCHANGE=1 SHOP_ACTIVITY=2 GIFT_GOLD=1 GIFT_MONEY=2 function ctor(a)super.ctor(a)a.exchange_coin=-1 a.
shopConfigData={}a.timeConfig={}a.wareReader={}a.showNextRoundTip=true a.giftReader={}g.network:regPushCallback(g.
netConst.SC_ACTIVETASKSHOP_PUSH_PAY,function(b)a:payCallback(b)end)a._testBuyRecord={0,0}end function methodName(a)
return g.netConst.CS_ACTIVETASKSHOP_GETSHOPINFO end function parseData(a,b)if not a:isFunctionOpen()or g.SDKUtil.
getAppleReviewState()then return end a:refreshExchangeCoinNum()if b==nil then Logger.showWarning("乐赏锦城-商店：后端返回ret为nil")
return end a._data=b a:push2FixedTimeRefreshData()a.curRound=tonumber(b.cur_round)or 1 a.purchaseInfo={}a.costInfo={}a.
purchaseInfo[SHOP_EXCHANGE]={}for c,d in pairs(b.exchange_shop)do local e=tonumber(c)a.costInfo[e]=d.use_coin a.
purchaseInfo[SHOP_EXCHANGE][e]=d.goods_list end a.purchaseInfo[SHOP_ACTIVITY]=b.active_shop a:initDataDBReader()a:
initConfigDBReader()end function fixedTimeRefreshData(a)g.network:sendMsg(a:methodName(),function(b,c)a:parseData(b)
sendNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_SHOP)end,{})end function isFunctionOpen(a)local b=g.mainData.
userdata.active_task_shop_close or false if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACTIVE_TASK_SHOP)or b
or g.SDKUtil.getAppleReviewState()then Logger.showTrace("乐赏锦城：功能未开启")return false end if a._hasInitConfigDBReader~=true
then a:initConfigDBReader()end if g.mainData.userdata.level<a.functionNodeConfig.require_lv then Logger.showTrace(
"乐赏锦城：功能未开启，等级不足")return false end local c=g.timeManager:getServerTime()if c>=a.timeConfig.endTime and c<a.timeConfig.
startTime then Logger.showTrace("乐赏锦城：功能未开启，时间不对")return false end Logger.showTrace("乐赏锦城：功能开启")return true end function
toString(a)return"ActiveTaskShopData"end function initDataDBReader(a)a.wareReader=g.databaseManager.
activeTaskShopWareReader a.giftReader=g.databaseManager.activeTaskShopGiftReader a._hasInitDataDBReader=true end
function initConfigDBReader(a)a.functionNodeConfig=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.
NODE_221)local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ACTIVE_TASK_SHOP)if b~=nil then a.shopConfigData=b:
getRowById(1)a.timeConfig.startTime=b.startTime a.timeConfig.endTime=b.endTime a.timeConfig.needOpenTime=b.needOpenTime
a._hasInitConfigDBReader=true else Logger.showTrace("g.festivalManager:isOpen为true，但是没有读取到配置表")end end function
getShowWareData(a)local b=a.shopConfigData.showItemShelf or 14 return a:getWareData(SHOP_EXCHANGE,b)end function
getFloorNum(a)return a.shopConfigData.floor or 1 end function getWareIdByFloor(a,b)if a.shopConfigData==nil then a:
initDBReader()end local c=a.shopConfigData["shelfFloor"..tostring(b)]or{}return c end function getCurUnlockData(a)local
b=a.curRound or 1 local c=a.shopConfigData["floorUnlockTurn"..tostring(b)]return c end function getCurExchangeShopData(a
)local b={}local c=a:getCurUnlockData()for d,e in ipairs(c)do local f={}f.wareData={}for g,h in ipairs(a:
getWareIdByFloor(d))do table.insert(f.wareData,a:getItemInfo(h))end f.needCost=e if e[3]==0 then f.unlockPercent=100
else f.unlockPercent=math.min(100,math.floor(a:getCurRoundCost()/e[3]*100))end b[d]=f end for i=1,(#b-1)do b[i].
isNextLock=(b[i+1].unlockPercent>=100)end b[#b].isNextLock=true return b end function getWareData(a,b,c)local d={}if b==
SHOP_EXCHANGE then d=a.wareReader:getRowById(tonumber(c))d.limitNum=d.ware_buy_limit else d=a.giftReader:getRowById(
tonumber(c))d.limitNum=d.buy_times end return d end function getLastFloorWareDBData(a)local b={}if a.shopConfigData==nil
then a:initDBReader()end for c,d in ipairs(a:getWareIdByFloor(a.shopConfigData.floor))do table.insert(b,a:getWareData(
SHOP_EXCHANGE,d))end return b end function getAllGiftId(a)return a.giftReader:getAllIds()end function
getActivityShopData(a)local b=a:getAllGiftId()local c={}for d,e in ipairs(b)do local f=a:getWareData(SHOP_ACTIVITY,e)c[d
]=f end return c end function getEndTime(a)return a.timeConfig.endTime end function getExchangeCoinNum(a)return a.
exchange_coin or 0 end function refreshExchangeCoinNum(a)a.exchange_coin=nil a.exchange_coin=g.mainData.bagData:
getNumByTempId(19903)end function getRound(a)local b=a.shopConfigData.turn return a.curRound,b end function
getCurRoundCost(a)local b=a.costInfo[a.curRound]or 0 Logger.showTrace("\t < 本轮累消："..b)return b end function getItemInfo(
a,b)local c={}c.dbShopItem=a:getWareData(SHOP_EXCHANGE,b)c.itemData=TemplateItem:new(c.dbShopItem.item_id_num[1][2])
return c end function getShopPurchaseInfo(a,b)local c=a.purchaseInfo[tonumber(b)]or{}local d if b==SHOP_EXCHANGE then d=c[a.
curRound]or{}else d=c end return d end function getRemainNum(a,b,c)local d=a:getShopPurchaseInfo(b)[tostring(c)]or 0 local e
=a:getWareData(b,c).limitNum local f=e-d return f,f>0 end function getCanBuyNum(a,b,c)local d=a:getRemainNum(b,c)local e
=a:getWareData(b,c)local f=1 local h=0 if b==SHOP_EXCHANGE then f=e.item_price[1][3]h=g.mainData.bagData:getNumByTempId(
e.item_price[1][2])else f=e.gold or 0 h=g.mainData.userdata:getAllGold()end if f==0 then return 0,false,false end local
i=math.min(math.floor(h/f),d)return i,i>0,d>0 end function getRoundState(a)if a.curRound>=a.shopConfigData.turn then
return-1 else local b=a:getWareIdByFloor(a.shopConfigData.floor)for c,d in ipairs(b)do local e,f=a:getRemainNum(
SHOP_EXCHANGE,d)if f then return 0 end end return 1 end end function getPriceTemplate(a)if a.priceTemplate==nil then
local b=a:getWareData(SHOP_EXCHANGE,1).item_price[1][2]a.priceTemplate=TemplateItem:new(b)end return a.priceTemplate end
function getPriceIcon(a,b,c)local d="gameImage/priceIcon/huigouquan_6.png"if c then d=
"gameImage/priceIcon/huigouquan.png"end if b then d="gameImage/priceIcon/goldicon_6.png"end local e=ImageView:create()e:
loadTexture(d)e:setAnchorPoint(CCPoint(0.5,0.5))e:setScale(0.75)return e end function nextRound(a)a.curRound=a.curRound+
1 if a.costInfo[a.curRound]==nil then a.costInfo[a.curRound]=0 end a.purchaseInfo[SHOP_EXCHANGE]=a.purchaseInfo[SHOP_EXCHANGE]or{}if a.purchaseInfo[SHOP_EXCHANGE][a.curRound]==nil then a.purchaseInfo[SHOP_EXCHANGE][a.curRound]={}end end function buyReward(a,b,c,d)local e=0 local f=
tostring(c)if b==SHOP_EXCHANGE then a.purchaseInfo[SHOP_EXCHANGE]=a.purchaseInfo[SHOP_EXCHANGE]or{}a.purchaseInfo[SHOP_EXCHANGE][a.curRound]=a.purchaseInfo[SHOP_EXCHANGE][a.curRound]or{}e=tonumber(a.purchaseInfo[SHOP_EXCHANGE][a.curRound][f])or 0 a.purchaseInfo[SHOP_EXCHANGE][a.
curRound][f]=e+d local h=tonumber(a.costInfo[a.curRound])or 0 a.costInfo[a.curRound]=h+a:getWareData(b,c).item_price[1][3]*d else a.purchaseInfo[SHOP_ACTIVITY]=a.purchaseInfo[SHOP_ACTIVITY]or{}e=tonumber(a.
purchaseInfo[SHOP_ACTIVITY][f])or 0 a.purchaseInfo[SHOP_ACTIVITY][f]=e+d local i=a:getWareData(SHOP_ACTIVITY,c)local j=0 if i.
type==1 then j=i.gold*d end for k,l in ipairs(i.reward)do if l[1]==g.priceTypeConst.GOLD then j=j-l[3]*d end end g.
spendManager:spendByInfo(g.priceTypeConst.GOLD,j)end a._testBuyRecord[b]=c end function payCallback(a,b)local c=function
()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end if b.voucher and b.voucher>0 then
g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20")
,true)return end g.mainData.userdata:addVipExp(b.vipExp)local c=tonumber(b.id)local d=a:getWareData(SHOP_ACTIVITY,c).
reward g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)a:refreshExchangeCoinNum()a:buyReward(SHOP_ACTIVITY
,c,1)sendNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_SHOP)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1
)end end)_R("game/gamedata/ActiveTaskShopTaskData",function(...)module(...,_SC"BindableData",_PS)TASK_DAILY=1 TASK_ACT=2
STATE_UNDONE=1 STATE_DONE=2 STATE_RECEIVED=3 function ctor(a)super.ctor(a)Logger.showTrace("ActiveTaskShopTaskData初始化")a
.rewardReceiveState={}a.rewardReceiveState[TASK_DAILY]={}a.rewardReceiveState[TASK_ACT]={}regNotification(g.noteConst.
OPENSWITCH_OPEN_NOTE,a._switchNodeOpen,a)end _B(_M,"methodName",278)function parseData(a,b)if not a:isFunctionOpen()or g
.SDKUtil.getAppleReviewState()then return end if b==nil then return end a._data=b a:push2FixedTimeRefreshData()a:
push2FixedTimeRefreshNoDelay()a.taskPoint={}a.taskPoint[TASK_DAILY]=tonumber(b.daily_execution)a.taskPoint[TASK_ACT]=
tonumber(b.active_point)a.curPoint={}a.curPoint[TASK_DAILY]=g.mainData.userdata:getExecution()a.curPoint[TASK_ACT]=g.
mainData.dayTaskData.score g.mainData.userdata:bindSetter("execution",a.executionChange,a)g.mainData.dayTaskData:
bindSetter("score",a.taskPointChange,a)a.rewardReceiveState[TASK_DAILY]=b.daily_task_list a.rewardReceiveState[TASK_ACT]
=b.active_task_list a:initDataDBReader()a:initConfigDBReader()a:refreshRedpoint()end function fixedTimeRefreshData(a)g.
network:sendMsg(a:methodName(),function(b,c)a:parseData(b)sendNotification(g.noteConst.
NOTE_ACTIVE_TASK_SHOP_REFRESH_MAIN)end,{})end function fixedTimeRefreshNoDelay(a)Logger.showTrace(
"乐赏锦城：fixedTimeRefreshNoDelay")end function isFunctionOpen(a)local b=g.mainData.userdata.active_task_shop_close or false
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACTIVE_TASK_SHOP)or b or g.SDKUtil.getAppleReviewState()then
Logger.showTrace("乐赏锦城：功能未开启")return false end if a._hasInitConfigDBReader~=true then a:initConfigDBReader()end if g.
mainData.userdata.level<a.functionNodeConfig.require_lv then return false end local c=g.timeManager:getServerTime()if c
>=a.timeConfig.endTime and c<a.timeConfig.startTime then return false end return true end function toString(a)return
"ActiveTaskShopTaskData"end function initDataDBReader(a)a.dbReader=g.databaseManager.activeTaskShopTaskReader a.
_hasInitDataDBReader=true end function initConfigDBReader(a)a.functionNodeConfig=g.databaseManager.openSwitchReader:
getInfoById(g.openSwitchConst.NODE_221)local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ACTIVE_TASK_SHOP)a.
timeConfig={}a.timeConfig.startTime=b.startTime a.timeConfig.endTime=b.endTime a.timeConfig.needOpenTime=b.needOpenTime
a._hasInitConfigDBReader=true end function getAllTaskIdByType(a,b)if not a.dbReader then a:initDataDBReader()end if not a.dbReader then return{}end local c=a.dbReader:getIdsByConditionStr(string.format(
'taskType = "%d"',b))return c or{}end function getTaskDBData(a,b,c)if not a.dbReader then a:initDataDBReader()end if not a.dbReader then return{}end local d=a.dbReader:getRowById(c)or{}if d=={}then
print(c)end return d end function getTaskInfo(a,b,c)local d=a:getTaskDBData(b,c)if not a:hasTaskFinished(b,c)then d.
state=STATE_UNDONE else d.state=STATE_DONE if a:hasTaskReceived(b,c)then d.state=STATE_RECEIVED end end return d end
function getAllTaskInfo(a,b)local c=a:getAllTaskIdByType(b)local d={}local e={}for f,g in ipairs(c)do local h=a:
getTaskInfo(b,g)if h.state==STATE_RECEIVED then table.insert(e,h)else table.insert(d,h)end end for i,j in ipairs(e)do
table.insert(d,j)end e=nil return d end function refreshCurPointByType(a,b)local c=tonumber(a.curPoint and a.curPoint[b])or 0 local d=c local e=0
if b==TASK_DAILY then d=tonumber(g.mainData.userdata:getExecution())or 0 if d<c then e=c-d end else d=tonumber(g.mainData.dayTaskData.score)or 0 if d
>c then e=d-c end end Logger.showTrace("乐赏锦城任务数据：体力/积分变化 - "..b,{c,e,d})a.taskPoint=a.taskPoint or{}a.curPoint=a.curPoint or{}a.taskPoint[b]=(tonumber(a.taskPoint[b])or 0)+e a.curPoint[b]=d
sendNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_MAIN)a:refreshRedpoint()end function executionChange(a,b)a:
refreshCurPointByType(TASK_DAILY)end function taskPointChange(a,b)a:refreshCurPointByType(TASK_ACT)end function
getCurPointByType(a,b)return(a.taskPoint and a.taskPoint[b])or 0 end function hasTaskFinished(a,b,c)local d=a:getTaskDBData(b,c).num or 0
local e=(a.taskPoint and a.taskPoint[b])or 0 return e>=d end function hasTaskReceived(a,b,c)local d=tonumber(b)or 1 local st=a.
rewardReceiveState and a.rewardReceiveState[d]return st and st[tostring(c)]or false end function receiveTaskReward(a,b,c,d)a.rewardReceiveState=a.rewardReceiveState or{}a.rewardReceiveState[b]=a.rewardReceiveState[b]or{}a.rewardReceiveState[b][tostring(c)]=
true local e=a:getTaskDBData(b,c).reward if d then local f=e[1][3]if f~=d then Logger.showTrace(string.format(
"前后端惠购券数量不一致，前端变化：%d，后端变化：%d",f,d))end end a:refreshRedpoint()return e end function _switchNodeOpen(a,b)local c=b.data
for d,e in pairs(c)do if e==g.openSwitchConst.NODE_221 then Logger.showTrace("乐赏锦城：_switchNodeOpen")end end end function
refreshRedpoint(a)if not a:isFunctionOpen()then return end local b=false for c=1,2 do local d=a:getAllTaskIdByType(c)for
e,f in ipairs(d)do local h=a:hasTaskFinished(c,f)local i=a:hasTaskReceived(c,f)Logger.showTrace(string.format(
"乐赏锦城任务状态：%d - %d  %s,%s",c,f,tostring(h),tostring(i)))if h and not i then b=true break end end end if not b then Logger
.showTrace("乐赏锦城：不显示红点")end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_ACTIVITY_ACTIVE_TASK_SHOP,isShow=b,isAct=true})end end)_R("game/gamedata/Activity3KCelebrationData",function(
...)module(...,_SC"BindableData",_PS)KingRoadChapterInfoDto=_RM"kingRoad.KingRoadChapterInfoDto"AdRpNode=_RS
"redPoint.AdRpNode"function toString(a)return"Activity3KCelebrationData"end function methodName(a)return g.netConst.
CS_ACT_3K_CELEBRATION_GETINFO end function getSData(a)return g.festivalManager:getDb(g.festivalConst.
ACTIVITY_3K_CELEBRATION_CONFIG):getRowById(1)end function getBaseSData(a)return g.festivalManager:getDb(g.festivalConst.
ACTIVITY_3K_CELEBRATION_CONFIG)end function parseData(a,b)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_3K_CELEBRATION_CONFIG)then return end local c=a:getSData()a:setTaskData(b.taskData)local d={}for e,f in ipairs(
b.rechargeData)do f.index=f.index+1 d[f.index]=f end for h=1,#c.recharge_level do if not d[h]then d[h]={index=h,progress
=0,gotten=0}end end a.rechargeData=d local i={}for j,k in ipairs(b.exchangeData)do k.index=k.index+1 i[k.index]=k end
for l=1,#c.exchange_times do if not i[l]then i[l]={index=l,gotten=0}end end a.exchangeData=i a.resetNum=b.resetNum a.
signIn=b.signIn a.score=b.score a.chestIndex=b.chestIndex g.network:regPushCallback(g.netConst.
SC_ACT_3K_CELEBRATION_TASK_CHG,function(b)a:onTaskChg(b)end)a:createRedPTree()a:push2FixedTimeRefreshNoDelay()end
function fixedTimeRefreshNoDelay(a)a.resetNum=0 a.signIn=false a.redPoints.act3KCelebration:refreshState()
sendNotification(g.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function regRechargePush(a)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_3K_CELEBRATION_CONFIG)then return end local b={}local c=a:getSData()for
d,e in ipairs(c.recharge_level)do b[e[1]]=d end a.rechargeCheckTb=b a.cur_recharge_goldNum=g.mainData.userdata.
gold_recharge_accum_all g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.rechargeChange,a)end function
rechargeChange(a)if not a:checkFuncEnable()then return end local b=g.mainData.userdata.gold_recharge_accum_all-a.
cur_recharge_goldNum local c=a.rechargeCheckTb[b]if c then local d={}local e=a.rechargeData[c]e.progress=e.progress+1 a.
redPoints.rechargeRedP:refreshState()sendNotification(g.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end a.
cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all end function getDayNum(a)local b=a:getBaseSData()local
c=g.timeManager:getServerTime()return math.ceil((c-b.startTime)/(24*3600))end function getActPhase(a)local b=a:
getBaseSData()local c=a:getSData()local d=g.timeManager:getServerTime()if d<b.startTime+24*3600*c.login_num then return
1 elseif d<b.endTime then return 2 else return 3 end end function checkFuncEnable(a,b)local c=b or 1 local d=a:
getActPhase()if d>c then g.alertSuspend:showAlert(lang("newYear_5"))return false else return true end end function
createRedPTree(a)a.redPoints={}local b=a.redPoints b.act3KCelebration=AdRpNode:new()b.act3KCelebration:
setChangeCallback(function(b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_ACT_3K_CELEBRATION,isShow=a.redPoints.act3KCelebration:getState(),isAct=true})end)local c=a.redPoints c.
taskRedP=AdRpNode:new()c.taskRedP:setLeafCheckCallback(function()local b=false for c,d in ipairs(a.taskData)do local e=g
.databaseManager.act3KCTaskReader:getRowById(d.tid)local f local h=e.type if h==4 or h==5 then f=1 else f=e.task_data
end if d.data>=f then b=true break end end return b end)c.act3KCelebration:addChild(c.taskRedP)c.rechargeRedP=AdRpNode:
new()c.rechargeRedP:setLeafCheckCallback(function()if a:getActPhase()==1 and not a.signIn then return true end local b=
false for c,d in ipairs(a.rechargeData)do if d.progress>d.gotten then b=true break end end return b end)c.
act3KCelebration:addChild(c.rechargeRedP)c.chestRedP=AdRpNode:new()c.chestRedP:setLeafCheckCallback(function()local b=a:
getSData()local c=b.box[a.chestIndex]or 0 local d=b.box[a.chestIndex+1]or c if a.score>=d and b.box[a.chestIndex+1]then
return true else return false end end)c.act3KCelebration:addChild(c.chestRedP)end function regAll(a)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_3K_CELEBRATION_CONFIG)then return end if not a.isok then return end a:
regRechargePush()a.redPoints.act3KCelebration:getState()end function onTaskChg(a,b)if b.cover then a:setTaskData(b.cover
)else for c,d in ipairs(b.change)do d.index=d.index+1 d.tid=d.id d.openTime=math.floor(d.openTime)local e=d.index a.
taskData[e]=d end end a.redPoints.taskRedP:refreshState()sendNotification(g.noteConst.
NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function setTaskData(a,b)for c,d in ipairs(b)do d.tid=d.id d.openTime=math.
floor(d.openTime)end a.taskData=b end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_124}end end)_R(
"game/gamedata/ActivityBackData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"function
toString(a)return"ActivityBackData"end function ctor(a)a.isShowRpNode2=true a.isShowRpNode3=true a.isShowRpNode4=true a.
goldChange=false super.ctor(a)a.isBind=false a:creatRpNode()end function methodName(a)return g.netConst.
CS_ACTIVITY_BACK_GETINFO end function parseData(a,b)if a.isOpen and b["ret"]==false then a.isOpen=false
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)end a:getActivityDbData()a.isOpen=b["ret"]if not a.isOpen
then return end a.backData=b a.logoff_days=b["logoff_days"]a:push2FixedTimeRefreshData()a.rpNode_root:getState()a:
setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)a:regBind()end function regBind(a)if a.isBind==true
then return end a.isBind=true g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)end function
_rechargeChange(a)local b=(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)a:setCurRechargeGoldNum(g.
mainData.userdata.gold_recharge_accum_all)a.backData["recharge_num"]=a.backData["recharge_num"]+b a.rpNode_3:clearState(
)a.goldChange=not a.goldChange end _B(_M,"setCurRechargeGoldNum",574)function isBackOpen(a)if a.isOpen==nil then a.
isOpen=false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_96)then return a.isOpen end
return a.isOpen end function getBackPrivilegeById(a,b)if a.actDbData[b]then if a.actDbData[b]["type"]==1 then return a.
actDbData[b]["activity_reward_multiple"]/10000 end return a.actDbData[b]["activity_reward_multiple"]end return 0 end
function getBackPrivilegeDesById(a,b)if a.actDbData[b]then return a.actDbData[b]["clearing_interface_show"]end return 0
end _B(_M,"getActivityDbData",5999)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_96}end _B(_M,
"fixedTimeRefreshData",175,"creatRpNode",7779)function checkRpNode1(a)local b=a.backData["login_num"]for c=1,b do if not
a:checkLoginIsGetById(c)then return true end end return false end function checkLoginIsGetById(a,b)local c=a.backData[
"va_login"]if c and c[b]then for d,e in ipairs(c)do if e==b then return true end end end return false end function
checkRpNode2(a)return a.isShowRpNode2 end function checkRpNode3(a)local b=a.backData["recharge_num"]local c=a:
getRechargeDbData()for d,e in ipairs(c)do if not a:checkRechargeIsGetById(e.id)and b>=e.recharge_demand then return true
end end if a:checkRechargeIsGetById(c[#c].id)then return false end return a.isShowRpNode3 end function checkRpNode4(a)
return a.isShowRpNode4 end function checkRechargeIsGetById(a,b)local c=a.backData["va_recharge"]if c then for d,e in
ipairs(c)do if e==b then return true end end end return false end _B(_M,"getRechargeDbData",6011)function
onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HUIGUIYOULI
,isShow=b,isAct=true})end function getLoginDbData(a)if a.loginDbData then return a.loginDbData end a.loginDbData={}local
b=g.databaseManager.activityBackLoginReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.
activityBackLoginReader:getRowById(d)table.insert(a.loginDbData,e)end return a.loginDbData end end)_R(
"game/gamedata/ActivityBonfireData",function(...)module(...,_SC"BindableData",_PS)function toString(a)return
"ActivityBonfireData"end _B(_M,"methodName",32)function parseData(a,b)if type(b)~="table"then return end a.data=b a.
score=b.score a.num=b.num a.position=b.position a.total_num=b.total_num a.va_reward=b.va_reward a.va_server_reward=b.
va_server_reward a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_4YEAR_BONFIRE)if not a.dbdata and g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_4YEAR_BONFIRE)then a.dbdata=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_4YEAR_BONFIRE):getRowById(1)end end function getRPstate(a)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_4YEAR_BONFIRE)then return false end if not a.total_num or not a.dbdata then return false end local b=a:
getResetNum()if b~=0 or a.position~=0 then return true end for c,d in ipairs(a.dbdata["world_reward_condition"])do if a.
total_num>=d then if not a:isBoxGotRewards(c)then return true end end end return false end function getResetNum(a)local
b=g.timeManager:getServerTime()-a.db.startTime local c=math.ceil(b/86400)return a.dbdata["everyday_reset_times"]*c-a.num
end _B(_M,"checkIsFinishById",36)function isBoxGotRewards(a,b)for c,d in pairs(a.va_server_reward)do if tostring(d)==
tostring(b)then return true end end return false end end)_R("game/gamedata/ActivityBusinessmanData",function(...)module(
...,_SC"BindableData",_PS)_B(_M,"ctor",223)function methodName(a)return g.netConst.CS_ACTIVITYBUSINESSMAN_GETINFO end
function parseData(a,b)if g.SDKUtil.getAppleReviewState()then return end if b=="lock"then a._lock=true return end a.
_lock=false if type(b)~="table"or not b.schedule then return end a.redPointStatus=false a._score=tonumber(b.schedule)a.
_discountBuyInfo={}a._discountBuyNumInfo={}local c=b.va_discount_buy for d,e in pairs(c)do if e then a._discountBuyInfo[
tonumber(d)]=1 a._discountBuyNumInfo[tonumber(d)]=e end end a._discountInfo={}a._discountPeopleNumInfo={}c=b.
va_discount_info for f,h in pairs(c)do local i=tonumber(f)a._discountInfo[i]=h+1 a._discountPeopleNumInfo[i]=b[string.
format("discount_num_%d",i)]end print("return week data = ",g.util:tableToString(b))a._rechargeId=tonumber(b.recharge_id
)or 0 a._isRecharge=false a._rechargeNum=0 a._clientRechargeNum=0 if a._rechargeId~=0 then local j=a:
getRechargeConfigById(a._rechargeId)a._isRecharge=tonumber(b.recharge_num)>=j.recharge a._rechargeNum=tonumber(b.
recharge_num)a._clientRechargeNum=a._rechargeNum end a:_resetFullScoreTime(tonumber(b.schedule_full_time))a.
_allBenefitInfo={}c=b.va_all for k,l in pairs(c)do a._allBenefitInfo[tonumber(k)]=l end a._allPeopleNum=tonumber(b.
all_num)a:push2FixedTimeRefreshData()a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all g.mainData.
userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)end function _rechargeChange(a)if a._rechargeId>0 then
local b=(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)a._clientRechargeNum=a._clientRechargeNum+b
local c=a:getRechargeConfigById(a._rechargeId)if a._clientRechargeNum>=c.recharge then a._isRecharge=true a._score=0 a:
resetRpState()end end a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all end function
receiveRechargeGold(a)a._rechargeId=0 a._isRecharge=false a._score=0 a:resetRpState()end function buyDiscount(a,b,c,d)
local e=not g.timeUtil:checkTimeIsToday(a._fullScoreTime)local f=a._score if(e)then a._score=a._score+c.score*d end
local h=a:getDiscountMaxScore()if a._score>=h then a._score=h a._isRecharge=false end local i=a._discountBuyInfo[c.id]or
0 a._discountBuyInfo[c.id]=i+1 if(a._score-f>0)then g.alertSuspend:showAlert(string.format(lang("shen_126"),a._score-f))
end a._allPeopleNum=tonumber(b.all_num)a._rechargeId=tonumber(b.recharge_id)or 0 local j=a._discountBuyNumInfo[c.id]or 0
a._discountBuyNumInfo[c.id]=j+d for k in pairs(a._discountPeopleNumInfo)do a._discountPeopleNumInfo[k]=b[string.format(
"discount_num_%d",k)]end a:_resetFullScoreTime(tonumber(b.schedule_full_time))a:resetRpState()end function
_resetFullScoreTime(a,b)if a._fullScoreTime==b then return end a._fullScoreTime=b g.timerManager:removeTimer(a._timerId)
local c=a:getRechargeLessTime()if a._rechargeId>0 and a:getRechargeLessTime()>0 then a._timerId=g.timerManager:addTimer(
c,nil,a._rechargeTimeEnd,1,nil,a)end end function _rechargeTimeEnd(a)a._fullScoreTime=0 a._rechargeId=0 a._score=0 end
function receiveAllBenefit(a,b)a._allBenefitInfo[b]=true a:resetRpState()end function fixedTimeRefreshData(a)a:
reloadData()end function regRefreshDataCb(a,b)a._refreshDataCb=b end function _reload(a)local b=function(b)a:parseData(b
)if a._lock then g.timerManager:addTimer(5,nil,a._reload,1,nil,a)return end g.loadingManager:hideDataLoading()a:resetRpState()
if a._refreshDataCb then a._refreshDataCb()end end g.network:sendMsg(a:methodName(),b)end function reloadData(a)g.
loadingManager:showDataLoading()a:_reload()end function checkHasRedPoint(a)if a._lock then a:reloadData()return false
end if not a._isInitedFirst then a._isInitedFirst=true return true end return a:checkHasRechargeRp()or a:
checkHasRewardRp()end function checkHasRechargeRp(a)return a._rechargeId>0 end function checkHasRewardRp(a)local b=a:
getRewardConfigtList()for c,d in pairs(b)do if(not a._allBenefitInfo[d["id"]])and a._allPeopleNum>=d["count"]then return
true end end return false end function resetRpState(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_38]:
clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_38)a.redPointStatus=not a.redPointStatus end
function getDiscountMaxScore(a)local db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN)local b=db and db:getRowById(1)return
(b and b.max)or 100 end function getRechargeConfigById(a,b)local db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_BUSINESSMAN)local c=db and db:getRowById(1)if not c then return{recharge=0,gold=0}end local d=c.recharge and c.recharge[b]local e=c.gold and c.gold[b]return{recharge=d,gold=e}end function getDiscountScore(a)return a.
_score end function getDiscountPeopleNumById(a,b)return a._discountPeopleNumInfo[b]or 0 end function getAllPeopleNum(a)
return a._allPeopleNum end function isRecharge(a)return a._isRecharge end function getRechargeId(a)return a._rechargeId
end function getRechargeNum(a)return a._clientRechargeNum end function getPosByDiscountId(a,b)return a._discountInfo[b]
end function getDiscountSelfBuyNumById(a,b)return a._discountBuyNumInfo[b]or 0 end function getDiscountBuyNumById(a,b)
return a._discountBuyInfo[b]or 0 end function isReceiveBenifitById(a,b)return a._allBenefitInfo[b]end function
getFullScoreTime(a)return a._fullScoreTime or 0 end function getRechargeLessTime(a)local db=g.festivalManager:getDb(g.
festivalConst.ACTIVITY_BUSINESSMAN)local b=db and db:getRowById(1)if not b or not b.dis_time then return 0 end local c=a:getFullScoreTime()+b.dis_time*3600 return c-g.timeManager:
getServerTime()end function getRewardConfigtList(a)local b={}local db=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_BUSINESSMAN)local c=db and db:getRowById(1)if not c then return b end local d=1 while(true)do local e=c["number"..d]if e then b[d]={id=d,count=e,rewards=c[
"all_reward"..d],}else break end d=d+1 end return b end end)_R("game/gamedata/ActivityCakeData",function(...)module(...,
_SC"BindableData",_PS)SELF_TIER=3 WORLD_TIER=nil function ctor(a)a._rewardedIdSelf={}a.va_world={}a._rewardedWorldLevel=
0 end _B(_M,"methodName",282)function checkIsOpen(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.
NODE_137)then return false end return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_CAKE)end function
parseData(a,b)if g.SDKUtil.getAppleReviewState()then return end if not a:checkIsOpen()then return end if not(type(b)==
"table"and next(b))then return end local dbObj=a:getDb()local dbRow=dbObj and dbObj:getRowById(1)if not dbRow then return end WORLD_TIER=#(dbRow.weight_number)for c=1,SELF_TIER do a.
_rewardedIdSelf[c]=false end for d,e in ipairs(b.user[1].va_reward or{})do a._rewardedIdSelf[e]=true end a.
_rewardedWorldLevel=0 for f,h in ipairs(b.user[1].va_world or{})do a._rewardedWorldLevel=a._rewardedWorldLevel+1 end a.
va_world=b.user[1].va_world a._weightSelf=b.user[1].weight a._weightWorld=b.world[1].weight a._endTime=b.user[1].
end_time or dbObj.endTime a:refreshRed()end function checkRewardIsGetById(a,b)for c,d in ipairs(a.va_world or{})do if b==
d then return true end end return false end function refreshRed(a)local b=false local dbObj=a:getDb()local c=dbObj and dbObj:getRowById(1)if not c then return end for d=1,
SELF_TIER do if a:getWeightSelf()>=c.number[d]and not a:isRewardedSelfById(d)then b=true end end if a:
getRewardedWorldLevel()<WORLD_TIER and a:getWeightWorld()>=c.weight_number[a:getRewardedWorldLevel()+1]then b=true end
local e=a:getCreamTid()if g.mainData.bagData:getNumByTempId(e)>0 then b=true end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CAKE,isShow=b,isAct=true})end function getDb(a)a._db=a
._db or g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_CAKE)return a._db end function getWeightSelf(a)return
a._weightSelf or 0 end function setWeightSelf(a,b)a._weightSelf=b end function addWeightSelf(a,b)a._weightSelf=a:
getWeightSelf()+b end function getWeightWorld(a)return a._weightWorld or 0 end function setWeightWorld(a,b)a.
_weightWorld=b end function isRewardedSelfById(a,b)return a._rewardedIdSelf[b]end function setRewardedSelfById(a,b,c)a.
_rewardedIdSelf[b]=c end function addRewardedSelf(a,b)a._rewardedIdSelf[b]=true end function getRewardedWorldLevel(a)
return a._rewardedWorldLevel end function addRewardedWorldLevel(a)a._rewardedWorldLevel=a._rewardedWorldLevel+1 end
function getEndTime(a)return a._endTime or 0 end function getCreamTid(a)local b=a:getDb()local c=b and b:getRowById(1)return(c and c.cream and c.cream[1]and c.cream[1][2])or 0 end function getCreamPrice(a)local b=a:getDb()local c=b and b:getRowById(1)return(c and c.gold_consume)or 50000 end function testClear(a)a:parseData({user
={weight=1100},world={weight=2200}})a._rewardedWorldLevel=0 a._rewardedIdSelf={}end function getOpenSwitchEnums(a)return
{g.openSwitchConst.NODE_137}end end)_R("game/gamedata/ActivityCounsellorxilianActData",function(...)module(...,seeall(
"game.gamedata.base.BaseActivityXilianData"),_PS)_className="ActivityCounsellorxilianActData"_csMethodConst=
"CS_ACTIVITYCOUNSELLORXILIAN_ACT_GETINFO"_festivalConst="ACTIVITY_COUNSELLORXILIAN_ACT"_openSwitchNode="NODE_253"
_rank2ListField="strategy_rank_list"_rank2ValueField="strategy"_rankRefreshNote=
"NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RANK"function ctor(a)super.ctor(a)a.funInfoList={}a.rechargeList={}a._data={activity_day=1,fund_info={["1"]={},["2"]={}},fund_high=false,score=0,score_used=0,box_num=0,gift_list={},charge_list={},charge_num=0}a.configData=a.configData or{scoreBox={{}},boxMaxNum=10,rankShowTime=0}a:initDataDBReader()a:initConfigDBReader()if not a.isInit then g.network:regPushCallback(g.netConst.SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY,function(b)a:_pushBuySuccessHandler(b)end)g.network:regPushCallback(g.netConst.SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY,function(b)a:_pushFunBuySuccessHandler(b)end)g.network:regPushCallback(g.netConst.SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA,function(b)a:_pushTaskDataSuccessHandler(b)end)a.isInit=true end end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_253}end function initDataDBReader(a)a.taskReader=g.databaseManager.counsellorXilianTaskReader a.achievementReader=g.
databaseManager.counsellorXilianAchievementReader a.rankReader=g.databaseManager.counsellorXilianRankReader a.
rechargeReader=g.databaseManager.counsellorXilianChargeReader a.funReader=g.databaseManager.counsellorXilianFundReader a
.totalRechargeReader=g.databaseManager.counsellorXilianTotalChargeReader a._hasInitDataDBReader=true end function
parseData(a,b)if not a:isFunctionOpen()then return end if b==nil then Logger.showTrace("洗练盛典数据类：后端数据为nil")return elseif
type(b)=="string"then a._data=b a:checkErrorStr(b)return end a._data=b if not a._hasRegFixedTimeRefresh then a:
push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=true end a:initDataDBReader()a:initConfigDBReader()g.mainData.
userdata.hunshixilian_coin=a:getScore()a:getFunInfoList()a:getRechargeList()a:getTotalRechageList()a:refreshRedpoint()a:
_startShowStageTimerIfNeeded()if not a.isInit then g.network:regPushCallback(g.netConst.
SC_ACTIVITYCOUNSELLORXILIAN_ACT_PUSH_PAY,function(b)a:_pushBuySuccessHandler(b)end)g.network:regPushCallback(g.netConst.
SC_ACTIVITYCOUNSELLORXILIAN_ACT_FUN_PUSH_PAY,function(b)a:_pushFunBuySuccessHandler(b)end)g.network:regPushCallback(g.
netConst.SC_ACTIVITYCOUNSELLORXILIAN_ACT_TASK_PUSH_DATA,function(b)a:_pushTaskDataSuccessHandler(b)end)a.isInit=true end
end function initGetInfo(a)if not a._hasInitDataDBReader then a:initDataDBReader()end if a._data~=nil then return end a.
_data={use_score=0,next_box_id=1,task_list={},achievement_list={},gift_list={},total_score=1800,score_box_round=1,
score_box_list={["1"]=true,["2"]=true,["4"]=true},fund_high=false,activity_day=3,fund_info={{},{}},charge_num=0,}for b,c
in ipairs(a.taskReader:getAllIds())do a._data.task_list[tostring(c)]={rate=1,status=1}end for d,e in ipairs(a.
achievementReader:getAllIds())do a._data.achievement_list[tostring(e)]=2 end for f,g in ipairs(a.rechargeReader:
getAllIds())do a._data.gift_list[tostring(g)]=0 end for h,i in ipairs(a.totalRechargeReader:getAllIds())do a._data.
charge_list[tostring(i)]=false end a._data.fund_info["1"]={["1"]=true,["2"]=true}a._data.fund_info["2"]={["1"]=true}end
function getTotalChargeNum(a)return a._data.charge_num end function setTotalRewardRec(a,b)a._data.charge_list[tostring(b
)]=true end function getTotalRewardSate(a,b)if a._data.charge_list[tostring(b.id)]then return 1 end if a._data.
charge_num>=b.total_topUp then return 3 end return 2 end function getTotalRechageList(a)local b=function()table.sort(a.
totalRechargeList,function(b,c)local d=a:getTotalRewardSate(b)local e=a:getTotalRewardSate(c)if d==e then return b.id<c.
id end return d>e end)return a.totalRechargeList end if a.totalRechargeList and#a.totalRechargeList>0 then return b()end
a.totalRechargeList={}for c,d in ipairs(a.totalRechargeReader:getAllIds())do a.totalRechargeList[d]=a.
totalRechargeReader:getRowById(d)end return b()end function canReceiveTotalReward(a)for b,c in ipairs(a.
totalRechargeList)do if a:getTotalRewardSate(c)==3 then return true end end return false end function getFunInfo(a)
return a._data.fund_info end function setFunRewardReceive(a)for b,c in ipairs(a.funInfoList)do if c.day<=a._data.
activity_day then a._data.fund_info["1"][tostring(c.id)]=true if a._data.fund_high then a._data.fund_info["2"][tostring(
c.id)]=true end end end end function getBuyFunReward(a)local b={}for c,d in ipairs(a.funInfoList)do for e,f in ipairs(d.
reward1)do b[#b+1]=f end for g,h in ipairs(d.reward2)do b[#b+1]=h end end return b end function getFunReward(a)local b={
}for c,d in ipairs(a.funInfoList)do if d.day<=a._data.activity_day then if not a._data.fund_info["1"][tostring(d.id)]
then for e,f in ipairs(d.reward1)do b[#b+1]=f end end if not a._data.fund_info["2"][tostring(d.id)]and a._data.fund_high
then for g,h in ipairs(d.reward2)do b[#b+1]=h end end end end return b end function _pushTaskDataSuccessHandler(a,b)if b
.task_list then a._data.task_list=b.task_list end if b.achievement_list then a._data.achievement_list=b.achievement_list
end if b.total_score then a._data.total_score=b.total_score end sendNotification(g.noteConst.
NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL)a:refreshRedpoint()end function _pushFunBuySuccessHandler(a,b)local
c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucherNum and b.
voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568")
,lang("friend_20"),true)return end a._data.fund_high=true g.mainData.userdata:addVipExp(b.vipExp)a._data.charge_num=b.
charge_num g.alertSuspend:showAlert(lang("translate_4330"))sendNotification(g.noteConst.
NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE)a:refreshRedpoint()end a.delay_timer=g.timerManager:addTimer(0.01,
nil,c,1)end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.
delay_timer)end a.delay_timer=nil local c=tostring(b.id)a._data.gift_list[c]=(a._data.gift_list[c]or 0)+1 if b.
voucherNum and b.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),
nil,lang("ui_2568"),lang("friend_20"),true)return end if not a.rechargeList or#a.rechargeList==0 then pcall(function()a:getRechargeList()end)end local d={}for e,f in ipairs(a.rechargeList or{})do if tonumber(b.id)==tonumber(f
.id)then d=f.charge_reward_content break end end g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.
panelNameConst.gainItemListInfoPanel,d)g.mainData.userdata:addVipExp(b.vipExp)a._data.charge_num=b.charge_num
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE)a:refreshRedpoint()end a.delay_timer=g.
timerManager:addTimer(1,nil,c,1)end function getFunCharge(a)return a._data.fund_high end function getCurDay(a)return a.
_data.activity_day end function getFunInfoList(a)if a.funInfoList and#a.funInfoList>0 then return a.funInfoList end a.
funInfoList={}for b,c in ipairs(a.funReader:getAllIds())do a.funInfoList[#a.funInfoList+1]=a.funReader:getRowById(c)end
return a.funInfoList end function getBuyRecharge(a)return a._data.gift_list end function isShowState(a)return a:
getActivityState()==STATE_SHOW end function freeGiftReceive(a)if a:getActivityState()~=STATE_NORMAL then return false
end for b,c in ipairs(a.rechargeReader:getAllIds())do local d=a.rechargeReader:getRowById(c)if d.type==1 and a._data.
gift_list[tostring(d.id)]<d.charge_buy_times then return true end end return false end function getRechargeList(a)local
b=function()table.sort(a.rechargeList,function(b,c)local _gl=(type(a._data)=="table"and type(a._data.gift_list)=="table"
)and a._data.gift_list or{}local d=(tonumber(_gl[tostring(b.id)])or 0)>=(tonumber(b.charge_buy_times)or 0)local e=(
tonumber(_gl[tostring(c.id)])or 0)>=(tonumber(c.charge_buy_times)or 0)if d and not e then return false elseif not d and
e then return true end return b.id<c.id end)return a.rechargeList end if a.rechargeList and#a.rechargeList>0 then return
b()end a.rechargeList={}for c,d in ipairs(a.rechargeReader:getAllIds())do a.rechargeList[#a.rechargeList+1]=a.
rechargeReader:getRowById(d)end return b()end function getBoxNum(a)return a.configData.box_limit end function
getScoreAvailable(a)local b=a._data.total_score-(a._data.score_box_round-1)*a.configData.scoreBox[1][a:getBoxNum()]
return(b<0)and 0 or b end function getScore(a)return a._data.total_score end function setScore(a,b)a._data.total_score=b
end function getBoxReceive(a,b)return a._data.score_box_list[tostring(b)]end function resetBoxReceive(a)a._data.
score_box_list={}end function setBoxReceive(a,b)a._data.score_box_list[tostring(b)]=true end function isMaxWheel(a)
return a._data.score_box_round>=a.configData.box_num_limit end function setCurWheel(a)if a._data.score_box_round<a.
configData.box_num_limit then a._data.score_box_round=a._data.score_box_round+1 end end function getCurWheel(a)return a.
_data.score_box_round end function isAllBoxReceive(a)local b=0 for c,d in pairs(a._data.score_box_list)do if d then b=b+
1 end end return b==a:getBoxNum()end function isCanReceiveBox(a)if a:getActivityState()~=STATE_NORMAL then return false
end for b=1,a:getBoxNum()do if not a._data.score_box_list[tostring(b)]and a:getScoreAvailable()>=a.configData.scoreBox[1
][b]then return true end end return false end function fixedTimeRefreshData(a)for b,c in ipairs(a.rechargeList)do if c.
reset_type==1 then a._data.gift_list[tostring(c.id)]=0 end end a._data.activity_day=a._data.activity_day+1
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL)a:refreshRedpoint()end function
refreshRedpoint(a)if not a:isFunctionOpen()then return end local b=a:isCanReceiveBox()or(a:hasAvailableTaskReward()or
false)or a:freeGiftReceive()or(#a:getFunReward()>0)or a:canReceiveTotalReward()if a:getActivityState()~=STATE_NORMAL
then b=false end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_ACTIVITY_COUNSELLORXILIAN_ACT,isShow=b,isAct=true,})end end)_R("game/gamedata/ActivityCoupletsData",function(
...)module(...,_SC"BindableData",_PS)function toString(a)return"ActivityCoupletsData"end function methodName(a)return
"activityFestivalCouplet.getInfo"end function ctor(a)a.reward=0 a.today={1,2,3}end function parseData(a,b)a:
push2FixedTimeRefreshData()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_COUPLETS)then return end a.reward=b[
"reward"]a.today=b["today"]a.isTodayFlag=true a.isfirstRed=true a:getRedPoint()end function getRedPoint(a)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_COUPLETS,isShow=a:
checkRedPoint(),isAct=true})end function checkRedPoint(a)if g.SDKUtil.getAppleReviewState()then return false end if not
g.festivalManager:isOpen(g.festivalConst.ACTIVITY_COUPLETS)then return false end local b=a.reward>=#a.today if b then a.
isfirstRed=false end return a.isfirstRed end function setfirstRed(a,b)a.isfirstRed=b end function fixedTimeRefreshData(a
)a:resetState()a.isTodayFlag=false a.isfirstRed=true end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_141
}end end)_R("game/gamedata/ActivityData",function(...)module(...,_SC"BindableData",_PS)ActSignInFestivalProxy=_RM
"actSignInFestival.ActSignInFestivalProxy"ActNewYearProxy=_RM"actNewYear.ActNewYearProxy"ActArmRecuitProxy=_RM
"actLimitArmRecuit.ActArmRecuitProxy"ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"RECHARGE_ONLY=1
;MONTH_CARD_ONLY=2;COMPLETE_RECHARGE=3;function ctor(a)super.ctor(a)a.rechargeGiftDataChange=false a.
continueRechargeChange=false a.singleRechargeChange=false a.isBind=false a.fData={}a.mergeTimeTb={}end function
_initFid2NetNote(a)a._fid2net={}a._fid2net[g.festivalConst.CONSUME]=g.netConst.CS_ACTIVITY_CONSUME_GETINFO a._fid2net[g.
festivalConst.RECHARGE]=g.netConst.CS_ACTIVITY_RECHARGE_GETINFO a._fid2net[g.festivalConst.LOGINREWARD]=g.netConst.
CS_ACTIVITY_LOGIN_REWARD_GETINFO a._fid2net[g.festivalConst.LOGINREWARD_1]=g.netConst.CS_ACTIVITY_LOGIN_REWARD_GETINFO_1
a._fid2net[g.festivalConst.DISCOUNT]=g.netConst.CS_ACTIVITY_GETACTIVITYCONF a._fid2net[g.festivalConst.FESTIVAL_ONLINE]=
g.netConst.CS_ONLINE_FESTIVAL_GETINFO a._fid2net[g.festivalConst.FESTIVAL_ONLINE_RESET]=g.netConst.
CS_ONLINE_FESTIVAL_RESET_GETINFO a._fid2net[g.festivalConst.ACTIVITY_LIMIT]=g.netConst.CS_ACTIVITY_LIMIT_GETINFO a.
_fid2net[g.festivalConst.ACTIVITY_RECHARGE_GIFT]=g.netConst.CS_ACTIVITY_RECHARGE_GIFT_GETINFO a._fid2net[g.festivalConst
.ACTIVITY_CONTINUERECHARGE]=g.netConst.CS_ACTIVITY_CONTINUR_RECHARGE_GET_INFO a._fid2net[g.festivalConst.
ACTIVITY_RECHARGE_REWARD]=g.netConst.CS_ACTIVITY_RECHARGEREWARD_GETINFO a._fid2net[g.festivalConst.
ACTIVITY_SIGN_IN_FESTIVAL]=g.netConst.CS_ACTIVITY_SIGNIN_FESTIVAL_GETINFO a._fid2net[g.festivalConst.ACTIVITY_NEWYEAR]=g
.netConst.CS_ACTIVITY_SIGNIN_FESTIVAL_GETINFO a._fid2net[g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG]=g.netConst.
CS_RAFFLEARM_GETINFO a._fid2net[g.festivalConst.ACTIVITY_EXCHANGE]="activityExchange.getInfo"a._fid2net[g.festivalConst.
ACTIVITY_POWER]=g.netConst.CS_ACTIVITY_POWERIMPROVE_GETINFO a._fid2net[g.festivalConst.ACTIVITY_MONTH_FUND]=g.netConst.
CS_ACTIVITY_MONTH_FUND_GETINFO a._fid2net[g.festivalConst.ACTIVITY_GROUPON]="activityGroupOn.getInfo"a._fid2net[g.
festivalConst.ACTIVITY_RECHARGE_DOUBLE]=g.netConst.CS_ACTIVITY_RECHARGE_DOUBLE_GETINFO a._fid2net[g.festivalConst.
ACTIVITY_ARENA_RANK]=g.netConst.CS_ARENA_GET_BASE_DATA a._fid2net[g.festivalConst.MERGE_RECHARGE]=g.netConst.
CS_MERGE_RECHARGE a._fid2net[g.festivalConst.MERGE_LOGINREWARD]=g.netConst.CS_MERGE_LOGINREWARD a._fid2net[g.
festivalConst.ACTIVITY_RECHARGE_REWARD_2]=g.netConst.CS_ACTIVITY_RECHARGEREWARD_GETINFO_2 a._fid2net[g.festivalConst.
RECHARGE_2]=g.netConst.CS_ACTIVITY_RECHARGE_GETINFO_2 a.limitBtnCheckFuns={}a.limitBtnCheckFuns[g.festivalConst.
MERGE_LOGINREWARD]=function()if g.SDKUtil.getAppleReviewState()then return false end return a:isOpenByActId(g.
activityConst.ACTIVITY_201)end a.limitBtnCheckFuns[g.festivalConst.MERGE_RECHARGE]=function()if g.SDKUtil.
getAppleReviewState()then return false end return a:isOpenByActId(g.activityConst.ACTIVITY_202)end end function
_addActDatalist(a,b)a.actlist=a.actlist or{}if a:isOpen(b)then local c={}c["fid"]=b c["netName"]=a._fid2net[b]if c[
"netName"]then table.insert(a.actlist,c)end end end function methodName(a)return g.netConst.
CS_ALL_ACTIVITY_GETACTIVITYINFO end function parseData(a,b)a.fData=b a:_initActMergeTime()a:_initFid2NetNote()a:
push2FixedTimeRefreshData()a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)a:regBind()a:checkRpShow(
)end function checkRpShow(a)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)then
ActSignInFestivalProxy:ins():getSignInFestivalRpState()end if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEWYEAR)
then ActNewYearProxy:ins():getRpState()end if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG)
then ActArmRecuitProxy:ins():getRpState()end end _B(_M,"setCurRechargeGoldNum",574)function regBind(a)if a.isBind==true
then return end a.isBind=true regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)g.mainData.userdata:
bindSetter("gold_recharge_accum_all",a._rechargeChange,a)regNotification("MonthCardData.updateCardData",a.updateBuyCard,
a)ActNewWeekFundProxy:addNoter()end function onRechargeAccum(a,b)local c=b.data["num"]*10 a:addRechargeGiftNum(c)a:
addContinueRechargeNum(c)a:addSingleRechargeNum(c)a:addFundRechargeNum(c)a:addSingleRechargeNum2(c)end function
_rechargeChange(a)local b=(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)a:setCurRechargeGoldNum(g.
mainData.userdata.gold_recharge_accum_all)a:addRechargeGiftNum(b)a:addContinueRechargeNum(b)a:addSingleRechargeNum(b)a:
addFundRechargeNum(b)a:addLimitRechargeNum(b)a:addSingleRechargeNum2(b)end function updateBuyCard(a)a:
addFundRechargeNum(0)end function addFundRechargeNum(a,b)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_MONTH_FUND)then return end if g.mainData.activityData:checkFundIsTimeOver()then return end local c=a:
getFundDbData()local d=a:getMonthFundData()for e=1,2 do if d["va_recharge_time"][tostring(e)]==nil then d[
"va_recharge_time"][tostring(e)]=0 end local f=d["va_recharge_time"][tostring(e)]local h=g.mainData.monthCardData.
monthCardInfo[e].is_bought if c[1]["recharge"..e]==b and not h then f=RECHARGE_ONLY elseif b==0 and h then f=
MONTH_CARD_ONLY elseif h then f=MONTH_CARD_ONLY end if c[1]["recharge"..e]==b and f==MONTH_CARD_ONLY then f=
COMPLETE_RECHARGE end if h and d["va_recharge_time"][tostring(e)]==RECHARGE_ONLY then f=COMPLETE_RECHARGE end if d[
"va_recharge_time"][tostring(e)]~=COMPLETE_RECHARGE then d["va_recharge_time"][tostring(e)]=f end if d[
"va_recharge_time"][tostring(e)]==COMPLETE_RECHARGE then sendNotification(g.noteConst.NOTE_ACT_FUND_UPDATE_LAYER)g.
actRedPointManager.rpNodes[g.activityConst.ACTIVITY_43]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.
ACTIVITY_43)end end end function getFundRpState(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MONTH_FUND)
then return false end local b=true for c=1,2 do local d,e=a:getFundRpStateByType(c)if d then return true end b=b and e
end if b then local f=a:getMonthFundData()local h=f["all_rechage_reward"]if not h or h<=0 then return true end end
return false end function getFundRpStateByType(a,b)local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND)
local d=a:getFundRewardDayByType(b)if d==0 then return false end local e=a:getMonthFundData()local f=e[
"va_recharge_time"][tostring(b)]if not f then return false end if(c.startTime==1504713600 and f>0)then local h=a:
checkGetFundRewardByTypeAndDay(b,d)if not h then return true,true end return false,true end if f~=3 then return false
end local i=a:checkGetFundRewardByTypeAndDay(b,d)if not i then return true,true end return false,true end function
checkGetFundRewardByTypeAndDay(a,b,c)local d=a:getMonthFundData()local e=nil if d["va_rec_info"]then local sub=d["va_rec_info"][tostring(b)]if sub then e=sub[c]or sub[tostring(c)]end end return e end function checkFundIsRecharge(a)for b=1,2 do
local c=a:getMonthFundData()["va_recharge_time"][tostring(b)]if c and c==COMPLETE_RECHARGE then return true end end
return false end function checkFundIsTimeOver(a)if g.SDKUtil.getAppleReviewState()then return false end if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_MONTH_FUND)then return false end local b=g.festivalManager:getDb(g.
festivalConst.ACTIVITY_MONTH_FUND)local c=g.timeUtil:getToday0AmTimeStamp(b.startTime)+a:getFundDbData()[1]["day"]*86400
-g.timeManager:getServerTime()if c<1 then return true end return false end function getFundRewardDayByType(a,b)local c=g
.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND)local d=a:getMonthFundData()local e=d["va_recharge_time"][
tostring(b)]if e and e==3 then local f=g.timeUtil:getToday0AmTimeStamp(c.startTime)local h=g.timeManager:getServerTime()
-f return math.ceil(h/86400)end if not e then return 0 end if c.startTime==1504713600 and e>0 then local i=g.timeUtil:
getToday0AmTimeStamp(c.startTime)local j=g.timeManager:getServerTime()-i return math.ceil(j/86400)end return 0 end
function getFundDbData(a)if a.fundDbDatas then return a.fundDbDatas end local b=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_MONTH_FUND)local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.
fundDbDatas=d return d end function addRechargeGiftNum(a,b)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_RECHARGE_GIFT)then return end local c=a:getActRechargeGiftOpenDay()if c==0 then return end local d=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_GIFT)local e=a:getRechargeGiftData()or{}e[tostring(c)]=e[
tostring(c)]or{}e[tostring(c)]["recharge_gold"]=e[tostring(c)]["recharge_gold"]or 0 e[tostring(c)]["recharge_gold"]=e[
tostring(c)]["recharge_gold"]+b if e[tostring(c)]["isMake"]==nil then if e[tostring(c)]["recharge_gold"]>=d:getRowById(c
)["charge_require"]then e[tostring(c)]["isMake"]=false end end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_23]
:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_23)a.rechargeGiftDataChange=not a.
rechargeGiftDataChange end function addContinueRechargeNum(a,b)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_CONTINUERECHARGE)then return end local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CONTINUERECHARGE)
local d=a:getContinueRechargeData()or{}b=b/10 d["todayRechage"]=d["todayRechage"]or 0 d["reciveInfo"]=d["reciveInfo"]or{
}d["lastFinishTime"]=d["lastFinishTime"]or 0 d["todayRechage"]=d["todayRechage"]+b if g.timeUtil:checkTimeIsToday(d[
"lastFinishTime"])then return end local e=c:getAllIds()local f=#d["reciveInfo"]+1 for h,i in ipairs(e)do if h==f then
local j=c:getRowById(h)if j["recharge_num"]<=d["todayRechage"]then d["lastFinishTime"]=g.timeManager:getServerTime()
table.insert(d["reciveInfo"],0)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_31]:clearState()g.
actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_31)a.continueRechargeChange=not a.continueRechargeChange return
end end end end function addSingleRechargeNum(a,b)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_RECHARGE_REWARD)then return end local c=a:getRechargeRewardData()or{}local d=b/10 if c[tostring(d)]then c[
tostring(d)]["max_num"]=c[tostring(d)]["max_num"]+1 a.singleRechargeChange=not a.singleRechargeChange end end function
addSingleRechargeNum2(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)then return end
local c=a:getRechargeRewardData2()or{}local d=b/10 if c[tostring(d)]then c[tostring(d)]["max_num"]=c[tostring(d)][
"max_num"]+1 a.singleRechargeChange2=not a.singleRechargeChange2 end end function addLimitRechargeNum(a,b)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE)then return end local c=a:getLimitActRechargeDoubleData(
)or{}local d=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE)if d.endTime-g.timeManager:getServerTime()
-86400<=0 then return end local e=b/10 local f={}local h=1 for i,j in pairs(c)do f[#f+1]=tonumber(i)end table.sort(f,
function(a,b)return a<b end)for k=1,#f do if e>=f[#f]then h=f[#f]elseif e>=f[k]and e<f[k+1]then h=f[k]end end if c[
tostring(h)]and c[tostring(h)]~=2 then c[tostring(h)]=1 g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_50]:
clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_50)end end function getActRechargeGiftOpenDay(a)if
not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_GIFT)then return 0 end local b=g.festivalManager:getDb(g.
festivalConst.ACTIVITY_RECHARGE_GIFT)local c=g.timeUtil:getToday0AmTimeStamp(b.startTime)local d=g.timeManager:
getServerTime()-c local e=math.ceil(d/(24*3600))return e end function fixedTimeRefreshData(a)if g.actRedPointManager.
clearAllState then g.actRedPointManager:clearAllState()end a:resetState()sendNotification(g.menuConst.
NOTE_MAIN_ACTIVITY_BUTTON_RESET)end function getActivityDataByFid(a,b)if a.fData[b]then return a.fData[b]end return nil
end function getOnlineFestivalData(a)return a:getActivityDataByFid(g.festivalConst.FESTIVAL_ONLINE)end function
getOnLineFestivalResetData(a)return a:getActivityDataByFid(g.festivalConst.FESTIVAL_ONLINE_RESET)end function
getLoginRewardData(a)return a:getActivityDataByFid(g.festivalConst.LOGINREWARD)end function getLoginRewardData_1(a)
return a:getActivityDataByFid(g.festivalConst.LOGINREWARD_1)end function getRechargeGiftData(a)return a:
getActivityDataByFid(g.festivalConst.ACTIVITY_RECHARGE_GIFT)end function getLimitData(a)return a:getActivityDataByFid(g.
festivalConst.ACTIVITY_LIMIT)end function getRechargeData(a)return a:getActivityDataByFid(g.festivalConst.RECHARGE)end
function getRechargeData2(a)return a:getActivityDataByFid(g.festivalConst.RECHARGE_2)end function
getContinueRechargeData(a)return a:getActivityDataByFid(g.festivalConst.ACTIVITY_CONTINUERECHARGE)end function
getRechargeRewardData(a)return a:getActivityDataByFid(g.festivalConst.ACTIVITY_RECHARGE_REWARD)end function
getRechargeRewardData2(a)return a:getActivityDataByFid(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)end function
getActivitySigninFestivalData(a)return a:getActivityDataByFid(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)end function
getNewYearData(a)return a:getActivityDataByFid(g.festivalConst.ACTIVITY_NEWYEAR)end function getRaffleArmData(a)return a
:getActivityDataByFid(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG)end function getExchangeData(a)return a:
getActivityDataByFid(g.festivalConst.ACTIVITY_EXCHANGE)end function getMonthFundData(a)return a:getActivityDataByFid(g.
festivalConst.ACTIVITY_MONTH_FUND)end function getActGroupon(a)return a:getActivityDataByFid(g.festivalConst.
ACTIVITY_GROUPON)end function getLimitActRechargeDoubleData(a)return a:getActivityDataByFid(g.festivalConst.
ACTIVITY_RECHARGE_DOUBLE)end function getActArenaRankData(a)return a:getActivityDataByFid(g.festivalConst.
ACTIVITY_ARENA_RANK)end function getNewWeekFundData(a)return a:getActivityDataByFid(g.festivalConst.
ACTIVITY_NEW_WEEK_FUND)end function checkDataAvialableByFid(a,b,c,d)if not g.festivalManager:isOpen(b)then return end if
a.fData[b]and next(a.fData[b])and not d then if c then c()end else a:pullSingleData(b,c)end end function
checkMergeDataByFid(a,b,c,d)if not a.limitBtnCheckFuns[b]()then return end if a.fData[b]and next(a.fData[b])and not d
then if c then c()end else a:pullSingleData(b,c)end end function pullSingleData(a,b,c)if a._fid2net[b]then local d=
function(d,e)a:singleDataHandler(d,e,b,c)end g.network:sendMsg(a._fid2net[b],d)else g.alertSuspend:showAlert(string.
format(lang("translate_53"),b))return end end function singleDataHandler(a,b,c,d,e)a.fData[d]=b if e then e()end end _B(
_M,"getOpenSwitchEnums",37)function _initActMergeTime(a)local b=g.mergeServerTime local c=g.databaseManager.
activityMergeReader if b then local d={201,202,203,204,205}local e={}for f,h in ipairs(d)do local i=g.timeUtil:
getToday0AmTimeStamp(b)local j=i+c:getRowById(h).open_time*86400 e[h]={startTime=b,endTime=j}end a.mergeTimeTb=e end end
function getStartTimeByActId(a,b)return a.mergeTimeTb[b].startTime end function getEndTimeByActId(a,b)return a.
mergeTimeTb[b].endTime end function isOpenByActId(a,b)if not a.mergeTimeTb[b]then return false end local c=g.timeManager
:getServerTime()if c>=a.mergeTimeTb[b].startTime and c<a.mergeTimeTb[b].endTime then return true end return false end
end)_R("game/gamedata/ActivityDayRebateData",function(...)module(...,_SC"BindableData",_PS)ActDayRebateItemInfo=_RM
"activity.actDayRebate.item.ActDayRebateItemInfo"ActTotalDayRebateItemInfo=_RM
"activity.actDayRebate.item.ActTotalDayRebateItemInfo"dayRebateData=nil isRefresh=nil function ctor(a)a.dayRebateData={
day={},total={},items={}}end _B(_M,"methodName",283)function checkIsAct(a)local b=g.festivalManager and g.
festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE)or nil if not b or not b.endTime then return false end
local c=tonumber(b.endTime)or 0 local d=g.timeManager:getServerTime()return c-d>0 end function parseData(a,b)if g.
SDKUtil.getAppleReviewState()then return false end if b=="activity_close"or type(b)~="table"then return end if not(g.
festivalManager and g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE))then if Logger and Logger.
showWarning then Logger.showWarning("找不到后端activity_recharge_rebate表")end return end if not a:checkIsAct()then return end
a.pre_gold_recharge=g.mainData.userdata.gold_recharge_accum_all local c=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_RECHARGE_REBATE)for d,e in ipairs(c:getAllIds())do local f=c:getRowById(e)if f["type"]==1 then local h=
ActDayRebateItemInfo:new()h:setData(f)a.dayRebateData["day"][e]=h elseif f["type"]==0 then local i=
ActTotalDayRebateItemInfo:new()i:setData(f)i:initServerData(b["gift"],b["reached"])a.dayRebateData["total"]=i elseif f[
"type"]==2 then a.dayRebateData["items"][f.probability_id]=f end end a.now_day=a:_initNowDay()a.lottery_times=tonumber(b
["raffle"])or 0 for j,k in pairs(type(b["va_reward"])=="table"and b["va_reward"]or{})do local l=tonumber(j)local m=l and
a.dayRebateData["day"][l]or nil if m then m:initServerData(k,a.now_day)end end a:signStatus()a:initTotalStatus()g.
mainData.userdata:bindSetter("gold_recharge_accum_all",a.recharge_status,a)if not hasNotification(g.noteConst.
NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end a:
push2FixedTimeRefreshData()end function signStatus(a)local b=a.now_day if a.now_day>a:getDayDataLen()then b=a:
getDayDataLen()end local dayRow=a.dayRebateData["day"][b]if not dayRow or not dayRow.dbItem then return end local c=
dayRow.dbItem.retroactive_condition for d,e in pairs(a.dayRebateData["day"])do if e.achieved==1 then if e.received==1
then e.status=1 else e.status=2 end else if a:checkIsOpen()then if e.dbItem.id>a.now_day then e.status=3 elseif e.dbItem
.id==a.now_day then e.status=4 elseif e.dbItem.id<a.now_day then local f=a:getNextSignById(e.dbItem.id)local g=dayRow[
"recharge_gold_sum"]or 0 if f then e.show_sign_day=f.dbItem.id if g>=c then e.status=7 else e.status=8 end else e.
show_sign_day=e.dbItem.id+1 if g>=c then e.status=5 else e.status=6 end end end else e.status=9 end end end end function
initTotalStatus(a)local b=a:_initRechargeDayNum()local c=a.dayRebateData["total"]if c.total_reached==0 and b>=c.dbItem.
add_days then c.total_reached=1 a.lottery_times=a.lottery_times+c.dbItem.lottery_number end if c.total_reached==1 then
if c.total_recieve==1 then c.status=1 else c.status=2 end else c.status=3 end end function getNextSignById(a,b)for c=b+1
,a.now_day,1 do local d=a.dayRebateData["day"][c]if d.achieved==0 then return d end end return nil end function
fixedTimeRefreshData(a)if not a:checkIsAct()then return end a.now_day=a:_initNowDay()a:signStatus()end function
getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_51)}end function
getDayDataLen(a)local b=0 for c,d in pairs(a.dayRebateData["day"])do b=b+1 end return b end function _initNowDay(a)local
b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE).startTime local c=g.timeManager:getServerTime()local
d=math.floor((c-b)/(3600*24))+1 if d>a:getDayDataLen()then d=a:getDayDataLen()end return d end function checkIsOpen(a)
local b=g.festivalManager and g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE)or nil local c=b and b:
getRowById(1)or nil if not b or not c or not b.endTime then return false end local d=tonumber(c["add_time"])or 0 local e
=tonumber(b.endTime)or 0 local f=g.timeManager:getServerTime()return(e-f-d)>0 end function recharge_status(a)if not a:
checkIsOpen()then return end local b=g.mainData.userdata.gold_recharge_accum_all local c=b-(a.pre_gold_recharge or 0)local d=a
.dayRebateData and a.dayRebateData["day"]and a.dayRebateData["day"][a.now_day]if not d then return end d.recharge_gold_sum=(tonumber(d.recharge_gold_sum)or 0)+c if d.achieved==1 then d=a:getChangeDayData()
end if d then d:changeStatus(c)end a:signStatus()a:initTotalStatus()a.pre_gold_recharge=g.mainData.userdata.
gold_recharge_accum_all a.isRefresh=true end function getChangeDayData(a)for b=a.now_day,1,-1 do local c=a.dayRebateData
["day"][b]if c.status==5 then return c end end return nil end function _initRechargeDayNum(a)local b=0 for c,d in pairs(
a.dayRebateData["day"])do if d.achieved==1 then b=b+1 end end return b end function checkCanGain(a)for b,c in pairs(a.
dayRebateData["day"])do if c.received==0 and c.achieved==1 then return true end end if a.dayRebateData["total"].
total_recieve==0 and a.dayRebateData["total"].total_reached==1 then return true end return false end function
checkRedPoint(a)if not a:checkIsAct()then return false end if a:checkCanGain()then return true end if a.lottery_times
and a.lottery_times>0 then return true end return false end function onRechargeAccum(a,b)if not a:checkIsAct()then
return false end if not a:checkIsOpen()then return end local c=(b and b.data and tonumber(b.data["num"])or 0)*10 local d=a.dayRebateData and a.dayRebateData["day"]and a.dayRebateData["day"][a.now_day
]if not d then return end d.recharge_gold_sum=(tonumber(d.recharge_gold_sum)or 0)+c if d.achieved==1 then d=a:getChangeDayData()end if d then d:changeStatus(c)
end a:signStatus()a:initTotalStatus()a.isRefresh=true end end)_R("game/gamedata/ActivityDiscountData",function(...)
module(...,_SC"BindableData",_PS)discountData=nil _B(_M,"ctor",2)function methodName(a)return g.netConst.
CS_ACTIVITY_DISCOUNT_INFO end function getCurDay(a,b,c)local d=g.timeUtil:getToday0AmTimeStamp(b)local e=g.timeManager:
getServerTime()local f=math.floor((e-d)/(24*3600))+1 if c-e>=0 then return f else return nil end end function parseData(
a,b)if not g.festivalManager:isOpen(g.festivalConst.DISCOUNT)then return nil end a:init_data()for c,d in pairs(b)do
local row=a.discountData[tonumber(c)]if row and row.canBuyNum~=-1 then row.canBuyNum=row.canBuyNum-d end end a:
push2FixedTimeRefreshNoDelay()end function init_data(a)a.discountData={}local b=g.festivalManager:getDb(g.festivalConst.
DISCOUNT)local c=a:getCurDay(b.startTime,b.endTime)for d,e in ipairs(b:getAllIds())do local f=b:getRowById(e)f.canBuyNum
=f.ware_buy_limit if c==f["day"]then a.discountData[e]=f end end end function fixedTimeRefreshNoDelay(a)if not g.
festivalManager:isOpen(g.festivalConst.DISCOUNT)then return nil end a:resetState()a:init_data()a:initdata(function()sendNotification(g.noteConst.
ACTIVITY_DISCOUNT_REFRESH)end)end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(g.
activityConst.ACTIVITY_16)}end end)_R("game/gamedata/ActivityFamousraffleData",function(...)module(...,seeall(
"game.gamedata.base.BaseActivityRaffleData"),_PS)RpNode=_RS"redPoint.RpNode"_defaultMaxBoxNum=4 _csMethodConst=
"CS_ACTIVITY_ACTIVITY_FAMOUSRAFFLE_GETINFO"_openCheckMethod="actFamousRaffIsOpen"_openSwitchNode="NODE_165"
_mainMenuRedKey="MAIN_MENU_ACTIVITY_ACTIVITY_FAMOUSRAFFLE"_bindDayTaskScore=true _bindDirectRecharge=true
_accumAddsDirectGold=true _useInsideRewardDb=false _taskReaderKey="activityFamousRaffleReader"_csvFestivalConst=
"ACTIVITY_FAMOUSRAFFLE"_timeFestivalConst="ACTIVITY_FAMOUSRAFFLE"_csvUseDataTable1=true _hasHeroList=true
_useTokenCostTicket=true _hasBoxNumLimit=false _noteTimeRefresh="NOTE_FAMOUS_RAFFLE_TIME_REFRESH"_noteTaskRedpoint=
"NOTE_FAMOUS_RAFFLE_TASK_REDPOINT"_noteTaskRecharge="NOTE_FAMOUS_RAFFLE_TASK_RECHARGE"_noteTaskDaily=
"NOTE_FAMOUS_RAFFLE_TASK_DAILY"function checkIsOpen(a)return a:actFamousRaffIsOpen()end function actFamousRaffIsOpen(a)
if g.mainData.userdata.famous_raffle_close then return false end if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_FAMOUSRAFFLE)then Logger.showWarning("新将军招募活动未开启！")return false end local b=g.databaseManager.openSwitchReader:
getRowById(g.openSwitchConst.NODE_165)["require_lv"]if g.mainData.userdata.level<b then Logger.showWarning("等级不够！")
return false end return true end end)_R("game/gamedata/ActivityFantasyTreasureData",function(...)module(...,_SC
"BindableData",_PS)function ctor(a)super.ctor(a)g.network:regPushCallback(g.netConst.SC_ACTIVITYFANTASYTREASURE_PUSH_PAY
,function(b)a:payCallback(b)end)a._hasInitConfigDBReader=false a._timerId=-1 a._hasRegFixedTimeRefresh=false a.
_lastOpenCheckResult=true a:initData()end _B(_M,"initData",2,"methodName",279)function parseData(a,b)if not a:
isFunctionOpen()then return end if b==nil then return end a._data=b a:initDataDBReader()a:initConfigDBReader()a:
removeNoter()a:addNoter()if not a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=
true end a:refreshRedpoint()end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_244}end _B(_M,
"fixedTimeRefreshData",3564)function isFunctionOpen(a)local b=g.mainData.userdata.dream_close or false if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_FANTASY_TREASURE)or b or g.SDKUtil.getAppleReviewState()then Logger.
showTrace("功能未开启")a._lastOpenCheckResult=false return false end if a._hasInitConfigDBReader~=true then a:
initConfigDBReader()end if g.mainData.userdata.level<a._functionNodeConfig.require_lv then a._lastOpenCheckResult=false
return false end if not a._lastOpenCheckResult then end a._lastOpenCheckResult=true return true end function
refreshRedpoint(a)if not a:isFunctionOpen()then return end local b=false local c=a:getCurRewardId()if c>0 and a.
_webConfigDbReader:getRowById(c).pay_type==1 then b=true end Logger.showTrace("梦想宝藏红点："..tostring(b))sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FANTASY_TREASURE,isShow=b,isAct=true})end function
toString(a)return"ActivityFantasyTreasureData"end function initDataDBReader(a)a._rechargeDbReader=g.databaseManager.
activityFantasyTreasureReader end function initConfigDBReader(a)a._functionNodeConfig=g.databaseManager.openSwitchReader
:getInfoById(g.openSwitchConst.NODE_244)a._webConfigDbReader=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_FANTASY_TREASURE)if a._webConfigDbReader~=nil then a._webConfigData=a._webConfigDbReader:getRowById(1)a.
_timeConfig={}a._timeConfig.startTime=a._webConfigDbReader.startTime a._timeConfig.endTime=a._webConfigDbReader.endTime
a._timeConfig.needOpenTime=a._webConfigDbReader.needOpenTime a._hasInitConfigDBReader=true end end _B(_M,"getRemainTime"
,1487)function isLastReward(a,b)local c=a._webConfigDbReader:getAllIds()local d=c[#c]return b==d end function
getShowIdTab(a)local b={}local c=a._webConfigDbReader:getAllIds()local d=a:getCurRewardId()if d<=0 then return b end for
e=1,3 do if(d-1+e)>c[#c]or(d-1+e)<=0 then break end b[e]=d-1+e end return b end function getCurRewardId(a)local b=a.
_data.curReward local c=a._webConfigDbReader:getAllIds()if b>c[#c]then b=-1 end return b end function getCurRewardState(
a)return a._data.curStatus end function hasReceived(a,b)local c=a:getCurRewardId()if c==-1 then return true end return
tonumber(b)<c end _B(_M,"addNoter",2,"removeNoter",2)function receiveTreasureSetData(a,b)a._data.curReward=a._data.
curReward+1 local c=a._webConfigDbReader:getRowById(b).charge_reward_content g.rewardManager:addRewardsByFixTb(c,false)g
.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)sendNotification(g.noteConst.
NOTE_ACTIVITY_FANTASYTREASURE_REFRESH,b)a:refreshRedpoint()end function payCallback(a,b)local c=tonumber(b.id)a:
initDataDBReader()local d=a._webConfigDbReader:getRowById(c)if b.voucherNum and b.voucherNum>0 then else a._data.
curReward=a._data.curReward+1 local e=d.charge_reward_content g.rewardManager:addRewardsByFixTb(e,false)g.mainData.
userdata:addVipExp(b.vipExp)end local f=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.
delay_timer=nil end if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...
)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end local e=d.charge_reward_content g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)sendNotification(g.noteConst.
NOTE_ACTIVITY_FANTASYTREASURE_REFRESH,c)a:refreshRedpoint()end a.delay_timer=g.timerManager:addTimer(0.01,nil,f,1)end
function checkErrorStr(a,b)local c={}if b==nil then g.alertSuspend:showAlert(lang("translate_3923"))return false else
for d,e in ipairs(c)do end end if type(b)=="string"then if b=="no team"then g.alertSuspend:showAlert(lang(
"translate_3840"))elseif b=="not open"or b=="close"then g.alertSuspend:showAlert(lang("ui_1718"))else g.alertSuspend:
showAlert("err "..b)end return false end return true end _B(_M,"getTimeStrBySec",5337,"_onTimerHandler",2,
"_onTimerComplete",1744)function dataTip(a,b,c)if g.openTest then return end local d=
"\t========================== 梦想宝藏：replace ==========================\n"local e="\n\t"..string.trim(string.split(debug.
traceback("",2),"\n")[3]).."\n"d=e..d:gsub("replace",tostring(b))Logger.showTrace(d)if c and type(c)=="table"then print(
g.util:tableToString(c))Logger.showTrace("\t====================================================\n\n")end end end)_R(
"game/gamedata/ActivityFestivalCeremonyData",function(...)module(...,_SC"BindableData",_PS)KingRoadChapterInfoDto=_RM
"kingRoad.KingRoadChapterInfoDto"AdRpNode=_RS"redPoint.AdRpNode"function ctor(a)super.ctor(a)a.old_recharge_gold=0 a.
cur_gold=0 a.level=0 a.recharge_gold=0 a.taskAddScoreTime=0 a.data={score_num=0,recharge_num=0,va_score={},va_recharge={
},}end function methodName(a)return g.netConst.CS_ACT_FESTIVAL_CEREMONY_GETINFO end function getDbData(a)return g.
festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_CEREMONY)end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_132}end function parseData(a,b)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_FESTIVAL_CEREMONY)then return end a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)a:
setCurGoldNum(g.mainData.userdata.gold)a.dbData=a:getDbData()a.config=a:getDbData():getRowById(1)if a:checkIsOpen()then
b["va_score"]=toarray(b["va_score"])b["va_recharge"]=toarray(b["va_recharge"])a.data=b a.recharge_gold=b["recharge_num"]
or 0 a.taskAddScoreTime=b["dt_score_time"]or 0 end a.rewardInfoList={}for c,d in ipairs(a.dbData:getAllIds())do local e=
a.dbData:getRowById(d)a.rewardInfoList[d]={}a.rewardInfoList[d].dbData=e a.rewardInfoList[d].scoreReward=a.data[
"va_score"][d]a.rewardInfoList[d].rechargeReward=a.data["va_recharge"][d]end a:calculateLevel()a:updateRedState()g.
mainData.userdata:bindSetter("gold_recharge_accum_all",a.rechargeChange,a)g.mainData.userdata:bindSetter("gold",a.
goldChange,a)g.mainData.dayTaskData:bindSetter("score",a.integrationChange,a)if not hasNotification(g.noteConst.
NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end if g.mainData.
userdata.level<a.config.level then g.mainData.userdata:bindSetter("level",a.userLevelChange,a)end a:
push2FixedTimeRefreshData()end function onRechargeAccum(a,b)local c=b.data["num"]*10 if not a:checkIsOpen()then return
end a.recharge_gold=a.recharge_gold+c a:updateRedState()end _B(_M,"fixedTimeRefreshData",175)function calculateLevel(a,b
)local c=a.level a.level=#a.rewardInfoList for d,e in ipairs(a.rewardInfoList)do if a.data["score_num"]<e["dbData"][
"activity_exp"]then a.level=d-1 break end end if c~=a.level then a:updateRedState()end end function addScore(a,b)a.data[
"score_num"]=a.data["score_num"]+b a:calculateLevel()end function setCurRechargeGoldNum(a,b)a.old_recharge_gold=b end
function setCurGoldNum(a,b)a.cur_gold=b end function rechargeChange(a)if not a:checkIsOpen()then return end local b=(g.
mainData.userdata.gold_recharge_accum_all-a.old_recharge_gold)a:setCurRechargeGoldNum(g.mainData.userdata.
gold_recharge_accum_all)a.recharge_gold=a.recharge_gold+b a:updateRedState()end function goldChange(a)if not a:
checkIsOpen()then return end if a.cur_gold>g.mainData.userdata.gold then a:addScore((a.cur_gold-g.mainData.userdata.gold
)*a.config.gold_experience)end a:setCurGoldNum(g.mainData.userdata.gold)end function integrationChange(a)if not a:
checkIsOpen()or not a.config or not a.config.integration or not a.data then return end if(tonumber(g.mainData.dayTaskData.score)or 0)>=a.config.integration then if a.taskAddScoreTime==0 then a:
addScore(a.config.experience)a.taskAddScoreTime=g.timeManager:getServerTime()else local b=g.timeUtil:
getToday0AmTimeStamp(a.taskAddScoreTime)local c=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())if c~=b
then a:addScore(a.config.experience)a.taskAddScoreTime=g.timeManager:getServerTime()end end end end function
userLevelChange(a)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_CEREMONY)then if g.mainData.userdata.
level>=a.config.level then a:integrationChange()g.mainData.userdata:unbindSetter("level",a)end end end function
checkIsOpen(a)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_CEREMONY)then if g.mainData.userdata.level>=
a:getDbData():getRowById(1).level then return true end end return false end function receiveRechargeReward(a,b)a.
rewardInfoList[b].rechargeReward=1 end function receiveScoreReward(a,b)a.rewardInfoList[b].scoreReward=1 end function
getRedState(a,b)local c=false local d=a.rewardInfoList[b]if a.data["score_num"]>=d["dbData"]["activity_exp"]then if not
d["scoreReward"]then c=true end if a.recharge_gold>=d["dbData"]["recharge_gold"]then if not d["rechargeReward"]then c=
true end end end return c end function updateRedState(a)local b=false for c,d in ipairs(a.rewardInfoList)do b=a:
getRedState(c)if b then break end end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_ACT_FESTIVAL_CEREMONY,isShow=b,isAct=true})end end)_R("game/gamedata/ActivityFireworkData",function(...)
module(...,_SC"BindableData",_PS)fireworkData=nil _B(_M,"ctor",2)function methodName(a)return g.netConst.
CS_ACTIVITY_FIREWORK_INFO end function checkIsOpen(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.
NODE_138)then return false end return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_FIREWORK)end function
parseData(a,b)if g.SDKUtil.getAppleReviewState()then return end if not a:checkIsOpen()then return end if not(type(b)==
"table"and next(b))then return end a:updateRed()regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRed,a)a.
_exchangeCountTab=b.va_firework_exchange or{}setmetatable(a._exchangeCountTab,{__index=function(a,b)if type(b)=="number"
then return a[tostring(b)]else return nil end end})a._fireworkRecvTab=b.va_unrecv or{}a._fireworkSentTab=b.
va_firework_set or{}a._recvTimes=b.recv_times a._endTime=b.end_time a._startTime=b.start_time a._db_reader=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_FIREWORK)if a._db_reader==nil then print("db_null")return end if
not a._endTime then a._endTime=a._db_reader.endTime end a:push2FixedTimeRefreshNoDelay()end function
fixedTimeRefreshNoDelay(a)a:refreshRed()end function modifyExchangeCountById(a,b,c)if a._exchangeCountTab then a.
_exchangeCountTab[b]=a._exchangeCountTab[b]or 0 a._exchangeCountTab[b]=a._exchangeCountTab[b]+c else a._exchangeCountTab
={[b]=c}end end function getExchangeCountById(a,b)a._exchangeCountTab=a._exchangeCountTab or{}a._exchangeCountTab[b]=a.
_exchangeCountTab[b]or 0 return a._exchangeCountTab[b]end function getRecvTab(a)return a._fireworkRecvTab or{}end
function getRecvTimes(a)return a._recvTimes or 0 end function addRecvTimes(a,b)a._recvTimes=a:getRecvTimes()+b end
function getFireworkTidTab(a)local b={}local r=a:getDbReader()if not r then return b end local c=r:getAllIds()for d,e in ipairs(c)do table.insert(b,r:getRowById(e).fireworks_num[1][2])end return b end function getDbReader(a)a._db_reader=a._db_reader or g.
festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_FIREWORK)return a._db_reader end function getFireworkNumToPlay(a
)a._fireworkNumToPlay=a._fireworkNumToPlay or 0 return a._fireworkNumToPlay end function changeFireworkNumToPlay(a,b)a.
_fireworkNumToPlay=(a._fireworkNumToPlay or 0)+b if a._fireworkNumToPlay>1000 then a._fireworkNumToPlay=1000 end end
function clearFireworkToPlay(a)a._fireworkNumToPlay=0 end function addRecvTab(a,b)a._fireworkRecvTab=a._fireworkRecvTab
or{}for c,d in ipairs(b)do table.insert(a._fireworkRecvTab,0,d)end end function clearRecvTab(a)a._fireworkRecvTab={}end
function addSentTab(a,b)a._fireworkSentTab=g.util:mergeTable(b,a._fireworkSentTab)end function getSentTab(a)return a.
_fireworkSentTab or{}end _B(_M,"getEndTime",2191,"getOpenTime",2194)function getFireTime(a)a.fireTime=a:getDbReader():
getRowById(1).fireworks_time return a.fireTime or 0 end function refreshRed(a)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_FIREWORK,isShow=a._isRed,isAct=true})end function
resetRed(a)if a._isRed==false then return end a._isRed=false a:refreshRed()end function updateRed(a)a._isRed=false local
b=g.timeManager:getServerTime()if a:getEndTime()-b>=a:getFireTime()then for c,d in ipairs(a:getDbReader():getAllIds())do
local e=a:getDbReader():getRowById(d)if a:getExchangeCountById(d)<e.exchange_num then local f=g.spendManager:
checkItemIsEnoughByInfo(e.item_num[1][2],e.item_num[1][3])if f then a._isRed=true end end end end local h=0 for i,j in
pairs(a:getFireworkTidTab())do h=h+g.mainData.bagData:getNumByTempId(j)end if h>0 then a._isRed=true end a:refreshRed()
end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_138}end end)_R("game/gamedata/ActivityHunshiRaffleData",
function(...)module(...,seeall("game.gamedata.base.BaseActivityRaffleData"),_PS)RpNode=_RS"redPoint.RpNode"
_defaultMaxBoxNum=5 _csMethodConst="CS_ACTIVITY_HUNSHI_RAFFLE_GETINFO"_payPushConst="SC_ACTIVITY_HUNSHI_RAFFLE_PAY_PUSH"
_openCheckMethod="actHunshiRaffIsOpen"_openSwitchNode="NODE_216"_mainMenuRedKey="MAIN_MENU_ACTIVITY_HUNSHI_RAFFLE"
_bindDayTaskScore=true _resetTotalActiveOnZero=true _useInsideRewardDb=true _csvReaderKey="activityHunshiRaffleReader"
_webReaderKey="activityHunshiRaffleReader"_insideFestivalConst="ACTIVITY_HUNSHI_INSIDE_REWARD"_timeFestivalConst=
"ACTIVITY_HUNSHI_INSIDE_REWARD"_hasHeroList=true _hasBoxNumLimit=true _noteTimeRefresh="NOTE_HUNSHI_RAFFLE_TIME_REFRESH"
_noteTaskRedpoint="NOTE_HUNSHI_RAFFLE_TASK_REDPOINT"_noteTaskRecharge="NOTE_HUNSHI_RAFFLE_TASK_RECHARGE"_noteTaskDaily=
"NOTE_HUNSHI_RAFFLE_TASK_DAILY"function checkIsOpen(a)return a:actHunshiRaffIsOpen()end _B(_M,"actHunshiRaffIsOpen",1480
)end)_R("game/gamedata/ActivityHunshixilianActData",function(...)module(...,seeall(
"game.gamedata.base.BaseActivityXilianData"),_PS)_className="ActivityHunshixilianActData"_csMethodConst=
"CS_ACTIVITYHUNSHIXILIAN_ACT_GETINFO"_payPushConst="SC_ACTIVIT_YHUNSHIXILIAN_ACT_PUSH_PAY"_festivalConst=
"ACTIVITY_HUNSHIXILIAN_ACT"_userdataCloseField="hunshixilian_act_close"_openSwitchNode="NODE_227"_rank2ListField=
"soul_power_list"_rank2ValueField="soul_power"_rankRefreshNote="NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RANK"
_stateShowNote="NOTE_ACTIVITY_HUNSHIXILIAN_ACT_STATE_SHOW"function ctor(a)super.ctor(a)a._data={score=0,score_used=0,box_num=0}a.configData=a.configData or{scoreBox={{}},boxMaxNum=10,rankShowTime=0}a:initDataDBReader()a:initConfigDBReader()end function initDataDBReader(a)a.taskReader=g.databaseManager.
activityHunshixilianActTaskReader a.achievementReader=g.databaseManager.activityHunshixilianActAchievementReader a.
rankReader=g.databaseManager.activityHunshixilianActRankReader a.rechargeReader=g.databaseManager.
activityHunshixilianActRechargeReader a._hasInitDataDBReader=true end function parseData(a,b)if not a:isFunctionOpen()
then return end if b==nil then Logger.showTrace("魂石洗练回馈：后端数据为nil")return elseif type(b)=="string"then a._data=b a:
checkErrorStr(b)return end a._data=b a:removeNoter()a:addNoter()if not a._hasRegFixedTimeRefresh then a:
push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=true end a:initDataDBReader()a:initConfigDBReader()g.mainData.
userdata.hunshixilian_coin=a:getScore()a:refreshRedpoint()a:_startShowStageTimerIfNeeded()end function initGetInfo(a)if
not a._hasInitDataDBReader then a:initDataDBReader()end if a._data~=nil then return end a._data={use_score=0,next_box_id
=1,task_list={},achievement_list={},gift_list={},}for b,c in ipairs(a.taskReader:getAllIds())do a._data.task_list[
tostring(c)]={rate=1,status=1}end for d,e in ipairs(a.achievementReader:getAllIds())do a._data.achievement_list[
tostring(e)]=2 end for f,g in ipairs(a.rechargeReader:getAllIds())do a._data.gift_list[tostring(g)]=3 end end function
fixedTimeRefreshData(a)g.network:sendMsg(a:methodName(),function(b)a:parseData(b)sendNotification(g.noteConst.
NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL)end,{})end function getScore(a)if a._data==nil or a._data.total_score==
nil then return 0 end return a._data.total_score end function getScoreAvailable(a)local b=a._data.total_score or 0
return b-a._data.use_score end function getNextScoreBoxId(a)return a._data.next_box_id or 1 end function
getScoreBoxRequire(a,b)return a.configData.scoreBox[1][tonumber(b)]or 100 end function getNextScoreBoxRequire(a,b)local
c=a:getNextScoreBoxId()local d=a:getScoreBoxRequire(c)local e,f,g if b==true and a:getScoreAvailable()>=d then e,f,g=a:
getAllAvailableScoreBoxData(true)c=e[#e]+1 local h=#a.configData.scoreBox[1]if c>h then c=1 end d=a:getScoreBoxRequire(c
)end return d,(g or 0)end function isScoreBoxAvailable(a)if a:getActivityState()~=STATE_NORMAL then return false end
return a:getScoreAvailable()>=a:getNextScoreBoxRequire()end function getScoreBoxReward(a,b)local c={}local d=a.
configData["boxReward"..tostring(b)]or{}for e=1,#d do c[e]={}for f=1,#d[e]do c[e][f]=d[e][f]end end return c end
function getAllScoreBoxReward(a)local b={}local c=#a.configData.scoreBox[1]or 0 if c<1 then return b end for d=1,c do b[
d]=a:getScoreBoxReward(d)end return b end function getAllAvailableScoreBoxData(a,b)local c={}local d={}local e=0 if b==
nil then b=false end local f=a.configData.boxMaxNum local g=a:getScoreAvailable()local h=a:getNextScoreBoxId()local i=a:
getScoreBoxRequire(h)local j=#a.configData.scoreBox[1]while g>=i and(#c<=f or b)do c[#c+1]=h g=g-i e=e+i local k=a:
getScoreBoxReward(h)for l=1,#k do local m=1 while m<=#d do if k[l][1]==d[m][1]and k[l][2]==d[m][2]then d[m][3]=d[m][3]+k
[l][3]break end m=m+1 end if m>#d then table.insert(d,k[l])end end h=h+1 if h>j then h=1 end i=a:getScoreBoxRequire(h)
end return c,d,e end function getAllRechargePrice(a)local b={}for c,d in ipairs(a.rechargeReader:getAllIds())do b[c]=a.
rechargeReader:getValueByIdAndKey(d,"price")or 0 end return b end function getRechargeData(a,b)return a.rechargeReader:
getRowById(tonumber(b))end function getRechargeReward(a,b)local c=a:getRechargeData(b)return c.charge_reward_content or{
}end function getRechargeRemainNum(a,b)local c=a:getRechargeData(b).charge_buy_times local d=a._data.gift_list[tostring(
b)]return c-d,c end function addNoter(a)regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_WASH,function
(a)g.network:sendMsg(a:methodName(),function(b)a:parseData(b)sendNotification(g.noteConst.
NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL)end,{})end,a)end function removeNoter(a)removeNotification(g.noteConst.
NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_WASH,a)end function recvScoreBox(a,b,c)a._data.use_score=a._data.use_score+c a.
_data.next_box_id=b[#b]+1 if a._data.next_box_id>#a.configData.scoreBox[1]then a._data.next_box_id=1 end a:
refreshRedpoint()end function payCallback(a,b)if not(b.voucher and b.voucher>0)then a:buyRechargeReward(tonumber(b.id))g
.mainData.userdata:addVipExp(b.vipExp)end local c=function()if a.delay_timer then g.timerManager:removeTimer(a.
delay_timer)a.delay_timer=nil end if b.voucher and b.voucher>0 then g.alertManager:showAlert(lang("translate_2672"),
function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end local c=tonumber(b.id)local d=a
:getRechargeData(c).charge_reward_content g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
sendNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RECHARGE)end a.delay_timer=g.timerManager:addTimer(0.01
,nil,c,1)end function refreshRedpoint(a)if not a:isFunctionOpen()then return end local b=(a:isScoreBoxAvailable()or
false)or(a:hasAvailableTaskReward()or false)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_ACTIVITY_HUNSHIXILIAN_ACT,isShow=b,isAct=true,})end end)_R("game/gamedata/ActivityJigsawData",function(...)
module(...,_SC"BindableData",_PS)_restoreFinishTime=nil _loveNum=nil _sendLoveLogTb=nil _releaseJigsawMap=nil
_letterDescId=nil _sendFriendMap=nil LOVELOG_MAXNUM=50 _B(_M,"ctor",223)function methodName(a)return g.netConst.
CS_ACTIVITY_JIGSAW_GETINFO end function parseData(a,b)if type(b)~="table"or next(b)==nil then a:
push2FixedTimeRefreshData()return end if g.SDKUtil.getAppleReviewState()then return end local _jdb=g.festivalManager and
g.festivalManager:getDb(g.festivalConst.ACTIVITY_JIGSAW)a._record=a._record or(_jdb and _jdb:getRowById(1))if not a.
_record then a._record={interval=60,consume=1}end a._loveNum=b.love or 0 a._letterDescId=b.lettreId if not a.
_releaseJigsawMap then a._releaseJigsawMap={}for c=1,9 do a._releaseJigsawMap[c]=a:_createJigsawInfo(c,{})end end local
d=b.va_jigsaw or{}for e,f in pairs(d)do local h=tonumber(e)a._releaseJigsawMap[h].isLight=true a._releaseJigsawMap[h].
rewardId=f end d=b.recv_list or{}a._sendLoveLogTb={}for i,j in pairs(d)do local k=a:_createSendFriendInfo({name=j.uname,
num=j.num},i)table.insert(a._sendLoveLogTb,k)end a._sendFriendMap={}d=b.send_list or{}for l,m in pairs(d)do a.
_sendFriendMap[tostring(l)]=m.num end if not a._isAddPush then a:_regSendLovePush()a._isAddPush=true end a.
_restoreFinishTime=(tonumber(b.love_time)or 0)+(tonumber(a._record.interval)or 60)*60 a:_addRestoreTrrigeTimer()end
function fixedTimeRefreshData(a)a.isok=false end function _createJigsawInfo(a,b,c)local d={}d.index=b d.isLight=false d.
rewardId=c.rewardId return d end function _regSendLovePush(a)g.network:regPushCallback(g.netConst.
SC_ACTIVITY_JIGSAW_RECIVELOVE,function(b,c)a:_onSendLovePush(b,c)end)end function _onSendLovePush(a,b,c)local d=b.num a:
_modfiyLoveNum(d)local e=a:_createSendFriendInfo({name=b.uname,num=d},b.uid)table.insert(a._sendLoveLogTb,1,e)if#a.
_sendLoveLogTb>LOVELOG_MAXNUM then local f=LOVELOG_MAXNUM+1 for h=#a._sendLoveLogTb,f,-1 do table.remove(a.
_sendLoveLogTb,h)end end sendNotification(g.noteConst.NOTE_ACTIVITYJIGSAW_FRIEND_SEND)end function
_createSendFriendInfo(a,b,c)local d={}d.name=b.name or lang("translate_2240")d.num=b.num or 0 d.uid=c return d end
function _addRestoreTrrigeTimer(a)if a._trrigeTimer then return end local b=function()a:_trrigeTimerFinish()end local c=
a._restoreFinishTime-g.timeManager:getServerTime()if c<0 then return end a._trrigeTimer=g.timerManager:addTimer(1,nil,b,
c,nil,nil,0)end function _trrigeTimerFinish(a)if a._trrigeTimer then g.timerManager:removeTimer(a._trrigeTimer)a.
_trrigeTimer=nil end a:_modfiyLoveNum(1)local b=a._record.interval*60 a._restoreFinishTime=g.timeManager:getServerTime()
+b a:_addRestoreTrrigeTimer()end function _modfiyLoveNum(a,b)a._loveNum=a._loveNum+b if a._isReadFreshRedDote==true then
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_56]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.
ACTIVITY_56)end end function setIsReadyRedDot(a,b)a._isReadFreshRedDote=b end function getRestoreFinishTime(a)return a.
_restoreFinishTime end function getLoveNum(a)return a._loveNum end function isAllLight(a)for b,c in pairs(a.
_releaseJigsawMap)do if not c.isLight then return false end end return true end function isOpenLetter(a)if a.
_letterDescId~=0 then return true end return false end function getJigsawMap(a)return a._releaseJigsawMap end function
lightSuccessById(a,b)if a._releaseJigsawMap[b]then a._releaseJigsawMap[b].isLight=true end a:_modfiyLoveNum(a._record.
consume*-1)end function sendTofriendSuccess(a,b,c)a._sendFriendMap[tostring(b)]=c end function openLetterSucess(a,b)a.
_letterDescId=b end function getLetterDesc(a)local b=a._record["letter"..a._letterDescId]if b then local c=g.timeUtil:
getDateByTime(g.mainData.userdata.create_time)local d=c.year..lang("translate_2241")..c.month..lang("qw_30")..c.day..
lang("translate_2242")local e=math.ceil((g.timeManager:getServerTime()-g.mainData.userdata.create_time)/(24*60*60))
return string.format(b,d,e)else return lang("translate_2243")end end function isHasBeenSend(a,b)if a._sendFriendMap[
tostring(b)]then return true else return false end end function getSendLoveFriendTb(a)return a._sendLoveLogTb end
function checkRedPoint(a)if not a.isok then return false end if a:isAllLight()then return false end if a._loveNum>=a.
_record.consume then return true end return false end end)_R("game/gamedata/ActivityLoginRewardReData",function(...)
module(...,_SC"BindableData",_PS)_B(_M,"ctor",223)function methodName(a)return g.netConst.CS_LOGIN_REWARD_RE_GETINFO end
function parseData(a,b)a.data=b local c=g.timeUtil:getSecondByString(g.openServerTime)local d=g.timeUtil:
getToday0AmTimeStamp(c)local e=d+7*86400 a.startTime=c a.endTime=e local f=a:isOpen()if not f then return end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LOGIN_REWARD_RETURN,isOpen=f,isAct
=true})a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)local b=a:isOpen()sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LOGIN_REWARD_RETURN,isOpen=b,isAct=true})a:resetState()end _B(
_M,"getOpenSwitchEnums",37)function getStartTime(a)return a.startTime end function getEndTime(a)return a.endTime end
function isOpen(a)if g.server.isRecall==0 then return false end local b=g.timeManager:getServerTime()if b>=a.startTime
and b<a.endTime then return true end return false end end)_R("game/gamedata/ActivityMergeDiscountData",function(...)
module(...,_SC"BindableData",_PS)discountData=nil _B(_M,"ctor",2)function methodName(a)return g.netConst.
CS_ACTIVITY_MERGE_DISCOUNT_INFO end function parseData(a,b)a.discountData={}if type(b)~="table"then return end local c=g
.databaseManager and g.databaseManager.activityMergeDiscount or nil if not c then return end for d,e in ipairs(c:
getAllIds())do local f=c:getRowById(e)f.canBuyNum=f.ware_buy_limit table.insert(a.discountData,f)end for h,i in pairs(b)
do if a.discountData[tonumber(h)].canBuyNum~=-1 then a.discountData[tonumber(h)].canBuyNum=a.discountData[tonumber(h)].
canBuyNum-i end end a:push2FixedTimeRefreshData()end _B(_M,"fixedTimeRefreshData",175)function getOpenSwitchEnums(a)
return{g.databaseManager.activityMergeReader:getRowById(g.activityConst.ACTIVITY_203).function_node_id}end end)_R(
"game/gamedata/ActivityMoreThanData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)super.ctor(a)a.types=
{}a.types[1]=g.activityConst.ACTIVITY_24 a.types[2]=g.activityConst.ACTIVITY_25 a.types[3]=g.activityConst.ACTIVITY_26 a
.types[4]=g.activityConst.ACTIVITY_27 a.types[5]=g.activityConst.ACTIVITY_28 a.types[6]=g.activityConst.ACTIVITY_34 a.
types[7]=g.activityConst.ACTIVITY_36 a.ids={}for b,c in ipairs(a.types)do a.ids[c]=b end end function methodName(a)
return g.netConst.CS_ACTIVITY_MORETHAN_GETINFO end function parseData(a,b)a._data={}if type(b)~="table"then return end
for c,d in pairs(b)do if type(d)=="table"and d.type~=nil then local e={}local f=tonumber(d.num)or 0 for h,i in pairs(
type(d.reward_record)=="table"and d.reward_record or{})do if type(i)=="table"and i.id~=nil then local j={}j.isRewardGot=
tonumber(i.is_reward)or 0 e[tonumber(i.id)]=j end end a._data[tonumber(d.type)]={info=e,num=f}end end local k=function(b
)a:onAddNum(b)end g.network:ins():regPushCallback(g.netConst.SC_ACTIVITY_MORETHAN_ADDNUM,k)end function onAddNum(a,b)
local c=tonumber(b["type"])local d=a:getDataByType(c)if not d then return end d.num=d.num+tonumber(b["num"])
sendNotification(g.netConst.SC_ACTIVITY_MORETHAN_ADDNUM)a:resetRpState(c)end function getDbNameByActId(a,b)if not a.
_dbNameMap then a._dbNameMap={}a._dbNameMap[g.activityConst.ACTIVITY_24]=g.festivalConst.ACTIVITY_TASK_COPY a._dbNameMap
[g.activityConst.ACTIVITY_25]=g.festivalConst.ACTIVITY_TASK_DISCOVER a._dbNameMap[g.activityConst.ACTIVITY_26]=g.
festivalConst.ACTIVITY_TASK_ARENA a._dbNameMap[g.activityConst.ACTIVITY_27]=g.festivalConst.ACTIVITY_TASK_TOWER a.
_dbNameMap[g.activityConst.ACTIVITY_28]=g.festivalConst.ACTIVITY_TASK_SHOP a._dbNameMap[g.activityConst.ACTIVITY_34]=g.
festivalConst.ACTIVITY_TASK_REBEL a._dbNameMap[g.activityConst.ACTIVITY_36]=g.festivalConst.ACTIVITY_TASK_RANDARMY end
return a._dbNameMap[b]end function checkHasRpByActId(a,b)local c=a.ids[b]local d=a:getCurNum(c)local e=a:
getDbNameByActId(b)if not e then return false end local f=g.festivalManager:getDb(e)if not f then return false end local
h=f:getAllIds()for i,j in ipairs(h)do if not a:checkRewardIsGot(c,j)then local k=f:getRowById(j)local l=k["task_num"]if
d>=l then return true end end end return false end function getCurNum(a,b)local c=a:getDataByType(b)if not c then return
0 end return c.num end function checkRewardIsGot(a,b,c)local d=a:getDataByType(b)if not d then return false end local e=
d.info return(e[c]~=nil and e[c].isRewardGot==1)end function resetRpState(a,b)g.actRedPointManager.rpNodes[a.types[b]]:
clearState()g.actRedPointManager:setActBtnRp(a.types[b])end function getDataByType(a,b)return a._data[b]end end)_R(
"game/gamedata/ActivityNewTKCeremonyData",function(...)module(...,seeall("game.gamedata.base.BaseCeremonyActivityData"),
_PS)AdRpNode=_RS"redPoint.AdRpNode"_hasTimeData=true _disableRedPoint=true _mainMenuRedKey="NEW_SANGUO_QINGDIAN"function ctor(a)super.ctor(a)a.taskDbData=g.databaseManager and g.databaseManager.actNewTKCeremonyReward or nil if a.taskDbData then a.config=a.taskDbData:getRowById(1)a:initTimeData()end end function parseData(a,b)if type(b)~="table"then return end a.taskDbData=g.databaseManager and g.databaseManager.
actNewTKCeremonyReward or nil if not a.taskDbData then return end a.config=a.taskDbData:getRowById(1)if not a:
checkIsOpen()or b.isOpen==false then return end a:_initCeremonyCore(b,a.taskDbData,g.databaseManager.
actNewTKCeremonyTaskRD)end function initTimeData(a)local b=g.timeUtil:getSecondByString(g.openServerTime)local c=g.
timeUtil:getToday0AmTimeStamp(b)local d=a.taskDbData:getRowById(1).opentime_consist*24*60*60 a._endTime=c+d end _B(_M,
"checkIsOpen",6)end)_R("game/gamedata/ActivityRechargeGiftDrawData",function(...)module(...,_SC"BindableData",_PS)
STATE_RECHARGE=1 STATE_PRE=2 STATE_REWARD=3 STATE_END=4 function ctor(a)super.ctor(a)a._hasRefreshResult=false a.
_timerId=-1 a._hasRegFixedTimeRefresh=false a._curGold=0 end _B(_M,"methodName",280)function parseData(a,b)if not a:
isFunctionOpen()then return end if b==nil or b=="team id error"then Logger.showTrace("data nil")return end a._data=b a:
initDataDBReader()a:initConfigDBReader()a._curGold=g.mainData.userdata.gold_recharge_accum_all removeNotification(g.
noteConst.USER_DATA_RECHARGE,a)regNotification(g.noteConst.USER_DATA_RECHARGE,a.rechargeCallback,a)g.mainData.userdata:
bindSetter("gold_recharge_accum_all",a.rechargeCallback,a)removeNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.rechargeCallback,a)a:refreshRedpoint()Logger.showTrace("锦鲤抽奖：获取后端数据完毕"
)if(a:getActivityState()==STATE_RECHARGE or a:getActivityState()==STATE_PRE)and a._timerId==-1 then local c=a:
getStateEndTime(STATE_PRE)local d=c-g.timeManager:getServerTime()Logger.showTrace("锦鲤抽奖：距离发奖 "..a:getTimeStrBySec(d))if
d>0 then a._timerId=g.timerManager:addTimer(1,a._onTimerHandler,a._onTimerComplete,d,a,a)end end if a:getActivityState()
==STATE_REWARD then a._hasRefreshResult=true end end function fixedTimeRefreshData(a)g.network:sendMsg(a:methodName(),
function(b,c)Logger.showTrace("锦鲤抽奖：定时刷新")a:parseData(b)sendNotification(g.noteConst.
NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH)end,{})end function push2FixedTimeRefreshData(a)Logger.showTrace("锦鲤抽奖：注册定时刷新1"
)g.fixedTimeRefreshDataManager:regNeedRefreshData(a,a.fixedTimeRefreshData)end function fixedTimeRefreshNoDelay(a)g.
network:sendMsg(a:methodName(),function(b,c)Logger.showTrace("锦鲤抽奖：定时刷新 no delay")a:parseData(b)sendNotification(g.
noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH)end,{})end function push2FixedTimeRefreshNoDelay(a)Logger.showTrace(
"锦鲤抽奖：注册定时刷新2")g.fixedTimeRefreshDataManager:regNeedRefreshDataNoDelay(a,a.fixedTimeRefreshNoDelay)end function
isFunctionOpen(a)Logger.showTrace("锦鲤抽奖：开始判断")if not a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()a.
_hasRegFixedTimeRefresh=true end local b=g.mainData.userdata.active_task_shop_close or false local c=g.festivalManager:
isOpen(g.festivalConst.ACTIVITY_RECHARGE_GIFT_DRAW)if not c or b or g.SDKUtil.getAppleReviewState()then Logger.
showTrace("锦鲤抽奖：功能未开启 "..tostring(c)..tostring(g.SDKUtil.getAppleReviewState()))local d=g.festivalManager:getDb(g.
festivalConst.ACTIVITY_RECHARGE_GIFT_DRAW)if d then local e={g.timeManager:getServerTime(),a:getTimeStrBySec(g.
timeManager:getServerTime())}local f={d.startTime,a:getTimeStrBySec(d.startTime)}local h={d.endTime,a:getTimeStrBySec(d.
endTime)}end return false end if a._hasInitConfigDBReader~=true then a:initConfigDBReader()end if g.mainData.userdata.
level<a.functionNodeConfig.require_lv then Logger.showTrace("锦鲤抽奖：等级不够")return false end return true end function
toString(a)return"ActivityRechargeGiftDrawData"end function initDataDBReader(a)a.dbReader=g.databaseManager.
activityRechargeGiftDrawReader a._hasInitConfigDBReader=true end function initConfigDBReader(a)a.functionNodeConfig=g.
databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_225)local b=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_RECHARGE_GIFT_DRAW)if b~=nil then a.configData=b:getRowById(1)a.timeConfig={}a.timeConfig.startTime=b.startTime
a.timeConfig.endTime=b.endTime a.timeConfig.needOpenTime=b.needOpenTime a._hasInitConfigDBReader=true end local c={}c.
curTime=a:getTimeStrBySec(g.timeManager:getServerTime())c.rechargeEndTime=a:getTimeStrBySec(a:getStateEndTime(
STATE_RECHARGE))c.PreEndTime=a:getTimeStrBySec(a:getStateEndTime(STATE_PRE))c.RewardEndTime=a:getTimeStrBySec(a:
getStateEndTime(STATE_REWARD))end function getStateEndTime(a,b)local c=0 if b==STATE_RECHARGE then c=a.configData.
rechargeTime+a.timeConfig.startTime elseif b==STATE_REWARD then c=a.timeConfig.endTime else c=a.timeConfig.endTime-a.
configData.rewardTime end return c end function getActivityState(a)local b=STATE_PRE local c={}c[1]=a.timeConfig.
startTime c[2]=a.configData.rechargeTime+a.timeConfig.startTime c[3]=a.timeConfig.endTime-a.configData.rewardTime c[4]=a
.timeConfig.endTime local d=g.timeManager:getServerTime()if d<=c[2]then b=STATE_RECHARGE elseif c[3]<=d and d<=c[4]then
b=STATE_REWARD elseif d>c[4]then b=STATE_END end return b end function getServerListData(a)local b={}Logger.showTrace(
"服务器列表")if a._data.server_list~=nil then for c,d in pairs(a._data.server_list)do Logger.showTrace(string.format(
"%s - %s",c,d))local e={}e.id=tonumber(c)e.name=d table.insert(b,e)end table.sort(b,function(a,b)return a.id<b.id end)
end return b end function getPlayerListData(a,b)local c=a._data.reward_list[tostring(b)]or{}return c end function
getDailyRewardState(a)if a:getActivityState()~=STATE_RECHARGE then return 2 end local b=a._data.daily_box or 1 return b
end function getRechargeState(a,b)local c=a._data.gift_list[tostring(b)]-1 return c end function getDrawState(a,b)local
c=a._data.reward_status[tostring(b)]-1 return c end function hasAvailableRechargeReward(a)local b=false for c,d in
pairs(a._data.gift_list)do if a:getRechargeState(c)==1 then b=true Logger.showTrace(string.format("充值奖励 %s 未领取",c))break
end end return b end function hasAvailableDrawReward(a)local b=false if a:getActivityState()~=STATE_REWARD then return b
end for c,d in pairs(a._data.reward_status)do if a:getDrawState(c)==1 then b=true Logger.showTrace(string.format(
"锦鲤大奖 %s 未领取",c))break end end return b end function getNumber(a,b)local c=a._data.digit[tostring(b)]or 0 return c end
function getConfigDataByIndex(a,b)local c={}c.dailyReward=a.configData.dailyReward c.drawNum=a.configData.drawNumbers[b]
[2]c.drawReward=a.configData.drawReward[b]return c end function getRewardDataByIndex(a,b)local c=a:getConfigDataByIndex(
b)local d=a.dbReader:getRowById(b)c.price=d.recharge c.limitNum=d.buy_times c.rechargeReward=d.reward return c end
function getAllPrice(a)local b={}local c=a.dbReader:getAllIds()for d,e in ipairs(c)do local f=a.dbReader:getRowById(e)b[
d]=f.recharge end return b end function getDailyRewardData(a)local b={}b=a.configData.dailyReward return b end function
getRechargeRewardData(a,b)local c=a.dbReader:getRowById(b)or{}return c.reward end function getDrawRewardData(a,b)local c
=a.configData.drawReward return c[b]end function receiveDailyReward(a)a._data.daily_box=2 a:refreshRedpoint()end
function receiveRechargeReward(a,b)local c=a._data.gift_list[tostring(b)]if c==1 then return end a._data.gift_list[
tostring(b)]=3 a:refreshRedpoint()end function receiveDrawReward(a,b)local c=a._data.reward_status[tostring(b)]if c==1
then return end a._data.reward_status[tostring(b)]=3 a:refreshRedpoint()end function rechargeCallback(a,b)if not a:
isFunctionOpen()then return end if a:getActivityState()~=STATE_RECHARGE or a._data==nil then Logger.showTrace(
"锦鲤抽奖：本次充值不计入")return end local c=0 if b.command and b.command==g.noteConst.NOTE_RECHARGE_ACCUM then Logger.showTrace(
"使用充值额度")c=b.data.num else local d=a._curGold local e=g.mainData.userdata.gold_recharge_accum_all c=e-d a._curGold=e
Logger.showTrace(string.format("\t金币：%d --> %d：",d,e))end a:unlockPrice(c)end function unlockPrice(a,b)Logger.showTrace(
"\t鸿运灵签监听：本次充值额度："..b)if b<=0 then Logger.showWarning(string.format("鸿运灵签：请检查充值额度 %d",b))return end local c=0 local d=a:
getAllPrice()for e,f in ipairs(d)do if b==f or b==f*10 then c=e break end end if c<1 then return else if a.
_data.gift_list[tostring(c)]==1 then a._data.gift_list[tostring(c)]=2 Logger.showTrace(string.format(
"锦鲤抽奖 充值：%d  解锁档位：%d",b,c))g.network:sendMsg(a:methodName(),function(b)a:parseData(b)sendNotification(g.noteConst.
NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH)Logger.showTrace(string.format("档位%d 签号%s",c,a._data.digit[tostring(c)]))end,{}
)else end end end function refreshRedpoint(a)if not a:isFunctionOpen()then return end local b=false local c=(a:
getDailyRewardState()==1)and a:getActivityState()==STATE_RECHARGE local d=a:hasAvailableRechargeReward()and a:
getActivityState()~=STATE_REWARD local e=a:hasAvailableDrawReward()and a:getActivityState()==STATE_REWARD b=c or d or e
Logger.showTrace(string.format("\n锦鲤抽奖红点刷新\t每日宝箱：%s  充值奖励：%s  锦鲤大奖：%s",tostring(c),tostring(d),tostring(e)))
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_RECHARGE_GIFT_DRAW,isShow
=b,isAct=true})end function getDrawResult(a)if a._hasRefreshResult then return end a._hasRefreshResult=true g.network:
sendMsg(a:methodName(),function(b)a:parseData(b)sendNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH)
end,{})end _B(_M,"getTimeStrBySec",5337,"_onTimerHandler",2)function _onTimerComplete(a)Logger.showTrace(
"锦鲤抽奖：Data刷新抽奖结果")g.timerManager:removeTimer(a._timerId)a._timerId=-1 a:getDrawResult()end end)_R(
"game/gamedata/ActivitySaveGoldData",function(...)module(...,_SC"BindableData",_PS)_B(_M,"ctor",223)function methodName(
a)return g.netConst.CS_SAVE_GOLD_GETINFO end function checkIsOpen(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_142)then return false end return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SAVE_GOLD)end
function isCanRebate(a)return not(a:getCurrentStep()==2 and a:getScore()<=0)end function parseData(a,b)if g.SDKUtil.
getAppleReviewState()then return end a:push2FixedTimeRefreshNoDelay()if not a:checkIsOpen()then return end if not(type(b
)=="table"and next(b))then return end a:_addNote()a._goldNum=b.gold_num or 0 a._score=b.score or 0 a._ticket=b.ticket or
0 a._tasks=b.va_data and b.va_data.task or{}a._goods=b.va_data and b.va_data.goods or{}a._rewards=b.va_data and b.
va_data.reward or{}a:initTasksTab()a:initGoodsTab()a:initRewardsTab()a:regBind()a._opened=true a:refreshRed()end
function initTasksTab(a)local b=a:getDbReader():getRowById(1).task_num for c=1,b do a._tasks[c]=a._tasks[c]or a._tasks[
tostring(c)]end end function initGoodsTab(a)local b=a:getDbReader():getRowById(1).exchange_num for c=1,b do a._goods[c]=
a._goods[c]or a._goods[tostring(c)]end end function initRewardsTab(a)local b=a:getDbReader():getRowById(1).step_2 for c=
1,b do a._rewards[c]=a._rewards[c]or a._rewards[tostring(c)]end end function getScore(a)return a._score or 0 end
function addScore(a,b)a._score=a:getScore()+b end function delScore(a,b)a:addScore(-b)end function getTicket(a)return a.
_ticket or 0 end function addTicket(a,b)a._ticket=a:getTicket()+b end function delTicket(a,b)a:addTicket(-b)end function
_addNote(a)g.network:regPushCallback(g.netConst.SC_SAVE_GOLD_ON_TASK_COMPLETE,function(b)a:updateTaskStatusByTab(b)a:
refreshRed()end)end function updateTaskStatusByTab(a,b)a._tasks=clone(b)a:initTasksTab()end function
fixedTimeRefreshNoDelay(a)if a._tasks then local b=a:getDbReader():getRowById(1).task_num for c=1,b do local d=g.
mainData.activitySaveGoldData:getTasksTab()[c]local e=a:getTaskStatusById(c)if e.rate>=d.finish and e.status==0 then a:
setTaskStatusById(c)local f=d.reward g.rewardManager:addRewardsByFixTb(f,false)end end end if a:getCurrentStep()==1 then
a._tasks={{rate=1,status=0}}end sendNotification(g.noteConst.NOTE_SAVE_GOLD_TASK_CHANGE)sendNotification(g.noteConst.
NOTE_SAVE_GOLD_REBATE_CHANGE)a:refreshRed()if not a._opened and a:checkIsOpen()then a:unregFixedTimeRefreshNoDelay()a:
resetState()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_SAVE_GOLD,
isShow=true,isAct=true})end end function regBind(a)if a.isBind then return end if not a:checkIsOpen()then return end a.
_gold_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.
_goldAllChange,a)regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a._onRechargeAccum,a)a.isBind=true end function
_goldAllChange(a,b)if a:getCurrentStep()~=1 then return elseif a:getCharged()>=a:getDbReader():getRowById(1).
recharge_goldNum then return end if a._gold_all<g.mainData.userdata.gold_recharge_accum_all then a._goldNum=a:
getCharged()+(g.mainData.userdata.gold_recharge_accum_all-a._gold_all)/10 end a._gold_all=g.mainData.userdata.
gold_recharge_accum_all sendNotification(g.noteConst.NOTE_SAVE_GOLD_ON_CHARGE)end function _onRechargeAccum(a,b)local c=
b.data["num"]if a:getCurrentStep()~=1 then return elseif a:getCharged()>=a:getDbReader():getRowById(1).recharge_goldNum
then return end a._goldNum=a:getCharged()+c sendNotification(g.noteConst.NOTE_SAVE_GOLD_ON_CHARGE)end function
getDbReader(a)a._db_reader=a._db_reader or g.festivalManager:getDb(g.festivalConst.ACTIVITY_SAVE_GOLD)return a.
_db_reader end function getStep2Seconds(a)return a:getDbReader():getRowById(1).step_2*24*3600 end function
getCurrentStep(a)if not a:checkIsOpen()then return nil end local b=g.timeManager:getServerTime()if a:getEndTime()-b<=a:
getStep2Seconds()then return 2 else return 1 end end function getRechargeGold(a)return a:getDbReader():getRowById(1).
recharge_goldNum end function getProportionGold(a)return a:getDbReader():getRowById(1).integral_gold_proportion end
function getProportionTicket(a)return a:getDbReader():getRowById(1).privilege_ticket_proportion end function getCharged(
a)a._goldNum=a._goldNum or 0 if a._goldNum>a:getDbReader():getRowById(1).recharge_goldNum then a._goldNum=a:getDbReader(
):getRowById(1).recharge_goldNum end return a._goldNum end function getExchangeRewardsTab(a)local b=a:getDbReader():
getRowById(1).exchange_num local c=g.mainData.userdata.level a._exchangeRewardsTab={}for d=1,b do local e=a:getDbReader(
):getRowById(d).exchange_level if c<=e[2]and c>=e[1]then table.insert(a._exchangeRewardsTab,a:getDbReader():getRowById(d
))end end return a._exchangeRewardsTab end function getTasksTab(a)if a._tasksTab then return a._tasksTab end local b=a:
getDbReader():getRowById(1).task_num a._tasksTab={}for c=1,b do local d=a:getDbReader():getRowById(c)a._tasksTab[d.
task_type]=d end return a._tasksTab end function getRewardsTab(a)local b=a:getDbReader():getRowById(1).step_2 local c={}
for d=1,b do c[d]={id=d,status=a:getRebateRewardStatusById(d)}end return c end function getTaskStatusById(a,b)return a.
_tasks[b]or{rate=0,status=0}end function setTaskStatusById(a,b,c)a._tasks[b].status=c or 1 end function
getExchangeStatusById(a,b)return a._goods[b]or 0 end function addExchangeTimesById(a,b,c)a._goods[b]=a:
getExchangeStatusById(b)+c end function getRebateRewardStatusById(a,b)return a._rewards[b]or 0 end function
setRebateRewardStatusById(a,b)a._rewards[b]=1 end function getRebateDay(a)local b=g.timeManager:getServerTime()local c=a
:getEndTime()-b local d=a:getStep2Seconds()-c return math.ceil(d/(3600*24))end function getRebateRewardsPerDay(a)local b
=a:getDbReader():getRowById(1)local c=b.step_2 local d={{g.priceTypeConst.GOLD,0,math.ceil(a:getScore()*a:
getProportionGold()/c)}}if a:getCharged()>=b.recharge_goldNum then table.insert(d,{g.priceTypeConst.SAVE_GOLD_TICKET,0,
math.ceil(a:getScore()*a:getProportionTicket()/c)})end return d end _B(_M,"getEndTime",2191,"getOpenTime",2194)function
refreshRed(a)local b=a:isTaskRed()or a:isExchangeRed()or a:isRebateRed()sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_SAVE_GOLD,isShow=b,isAct=true})end function isTaskRed(
a)if not a._tasks or a:getCurrentStep()==2 then return false end local b=a:getDbReader():getRowById(1).task_num for c=1,
b do local d=g.mainData.activitySaveGoldData:getTasksTab()[c]local e=a:getTaskStatusById(c)if e.rate>=d.finish and e.
status==0 then return true end end return false end function isExchangeRed(a)return a:getTicket()>0 end function
isRebateRed(a)if a:getCurrentStep()~=2 then return false end local b=a:getRebateDay()for c=1,b do if a:
getRebateRewardStatusById(c)==0 then return true end end return false end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_142}end end)_R("game/gamedata/ActivitySecretPassData",function(...)module(...,_SC"BindableData",_PS
)UNAVAILABLE=1 AVAILABLE=2 RECEIVED=3 PAGE_PASS=1 PAGE_SIGN=2 PAGE_TASK=3 PAGE_GIFT=4 function ctor(a)super.ctor(a)g.
network:regPushCallback(g.netConst.SC_ACTIVITYSECRETPASS_PUSH_PAY,function(b)a:payCallback(b)end)g.network:
regPushCallback(g.netConst.SC_ACTIVITYSECRETPASS_REFRESH_TASK,function(b)g.network:sendMsg(a:methodName(),function(b,c)a
:parseData(b)if a:checkErrorStr(b)then sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_TASK_UPDATE)end end,{})end
)a._hasInitConfigDBReader=false a._timerId=-1 a._hasRegFixedTimeRefresh=false a._lastOpenCheckResult=true a._isFirstShow=false a._data={act_day=1}a._webConfigData={circular_rewards_num=0}a._timeConfig={startTime=0,endTime=0,needOpenTime=0}a:initDataDBReader()a:initConfigDBReader()a:initData()end function initData(a)a._today=0 a._score=0 a._maxUnlockedPassRewardId=0 a._minAvailablePassRewardId=0 a._passRewardRecord={}if a._passDbReader then for _,id in ipairs(a._passDbReader:getAllIds())do a._passRewardRecord[id]={normal=false,rare=false}end end a._signRewardRecord={}a._taskRecord={}a._giftRecord={["1"]=0,["2"]=0}a._rechargeRewardRecord={}if a._rechargeRewardDbReader then for _,id in ipairs(a._rechargeRewardDbReader:getAllIds())do a._rechargeRewardRecord[id]=false end end a._rechargeNum=0 end function initTestData(a)a._today=2 a._score=75 a._maxUnlockedPassRewardId=0
for b,c in ipairs(a:getAllPassRewardId())do a._passRewardRecord[c]={normal=false,rare=false}end for d,e in ipairs(a.
_signRewardDbReader:getAllIds())do a._signRewardRecord[e]={sign=false,rare=false}end for f,g in ipairs(a._taskDbReader:
getAllIds())do a._taskRecord[tostring(g)]={rate=0,status=1}end for h=1,4 do a._giftRecord[tostring(h)]=0 end for i,j in
ipairs(a._rechargeRewardDbReader:getAllIds())do a._rechargeRewardRecord[j]=false end a._rechargeNum=0 end _B(_M,
"methodName",281)function parseData(a,b)if not a:isFunctionOpen()then return end if b==nil then return end a._data=b a:
initDataDBReader()a:initConfigDBReader()g.mainData.userdata.secret_pass_score=a._data.score a._today=a._data.act_day for
c,d in ipairs(a:getAllPassRewardId())do a._passRewardRecord[d]=a._data.edict_info[tostring(d)]end for e,f in ipairs(a.
_signRewardDbReader:getAllIds())do a._signRewardRecord[f]=a._data.sign_info[tostring(f)]end a._taskRecord=a._data.
task_info a._giftRecord=a._data.gift_info for h,i in ipairs(a._rechargeRewardDbReader:getAllIds())do a.
_rechargeRewardRecord[i]=a._data.gift_recv_reward[tostring(i)]end a._rechargeNum=a._data.gift_buy_count a:removeNoter()a
:addNoter()if not a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=true end a:
refreshDayInfo()a:refreshRedpoint()end _B(_M,"getOpenSwitchEnums",37)function fixedTimeRefreshData(a)g.network:sendMsg(a
:methodName(),function(b,c)if a:checkErrorStr(b)then a:parseData(b)sendNotification(g.noteConst.
NOTE_ACTIVITY_SECRET_PASS_REFRESH)end end,{})end function isFunctionOpen(a)local b=g.mainData.userdata.xxx_close or
false if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SECRET_PASS)or b or g.SDKUtil.getAppleReviewState()then
Logger.showTrace("功能未开启")a._lastOpenCheckResult=false return false end if a._hasInitConfigDBReader~=true then a:
initConfigDBReader()end if g.mainData.userdata.level<a._functionNodeConfig.require_lv then a._lastOpenCheckResult=false
return false end if a._lastOpenCheckResult==false then local c={key=g.menuConst.MAIN_MENU_SECRET_PASS,isShow=true,isAct=
true}local d=g.mainRedPointManager.redPointTab for e,f in pairs(c)do if d[c["key"]]then d[c["key"]][e]=f else d[c["key"]
]={}d[c["key"]][e]=f end end end a._lastOpenCheckResult=true return true end function refreshRedpoint(a)if not a:
isFunctionOpen()then return end local b=false b=a:hasPassRewardCanRecv()or b b=a:hasSignRewardCanRecv()or b b=a:
hasTaskRewardCanRecv()or b b=a:hasRechargeRewardCanRecv()or b sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT
,{key=g.menuConst.MAIN_MENU_SECRET_PASS,isShow=b,isAct=true})end function hasPassRewardCanRecv(a)for b,c in ipairs(a:
getAllPassRewardId())do local d=a:getPassRewardInfoById(c)if d.secret_edict_score>g.mainData.userdata.secret_pass_score
then break else if a._passRewardRecord[c].normal==false then return true elseif a:isVip(2)and a._passRewardRecord[c].
rare==false then Logger.showTrace(">>>>>>>>>>>>红点判断 密诏奖励-高级 未领取："..c)return true end end end return false end _B(_M,
"hasSignRewardCanRecv",7207,"hasTaskRewardCanRecv",3981)function hasRechargeRewardCanRecv(a)for b,c in ipairs(a.
_rechargeRewardDbReader:getAllIds())do local d=a._rechargeRewardDbReader:getRowById(c)if d.buy_num>a._rechargeNum then
return false else if a._rechargeRewardRecord[c]==false then Logger.showTrace(">>>>>>>>>>>> 累充奖励未领取："..c)return true end
end end return false end function toString(a)return"ActivitySecretPassData"end function initDataDBReader(a)a.
_passDbReader=g.databaseManager.activitySecretPassPassRewardReader a._signRewardDbReader=g.databaseManager.
activitySecretPassSignRewardReader a._taskDbReader=g.databaseManager.activitySecretPassTaskReader a._rechargeDbReader=g.
databaseManager.activitySecretPassRechargeReader a._rechargeRewardDbReader=g.databaseManager.
activitySecretPassRechargeRewardReader a._hasInitConfigDBReader=true end function initConfigDBReader(a)a.
_functionNodeConfig=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_237)local b=g.festivalManager:
getDb(g.festivalConst.ACTIVITY_SECRET_PASS)if b~=nil then a._timeConfig={}a._timeConfig.startTime=b.startTime a.
_timeConfig.endTime=b.endTime a._timeConfig.needOpenTime=b.needOpenTime a._webConfigData=b:getRowById(1)a.
_hasInitConfigDBReader=true a:dataTip("web时间配置",a._timeConfig)a:dataTip("web配置",a._webConfigData)end end function isVip(
a,b)if b>2 then return false end local c=a._giftRecord[tostring(b)]return c>0 end function refreshDayInfo(a)a._today=a.
_data.act_day end _B(_M,"getRemainTime",1487)function refreshMaxUnlockedPassRewardId(a)local b=a:getAllPassRewardId()if
a._maxUnlockedPassRewardId<1 then a._maxUnlockedPassRewardId=1 end for c=a._maxUnlockedPassRewardId,b[#b]do local d=a:
getPassRewardInfoById(c)if d.secret_edict_score>g.mainData.userdata.secret_pass_score then a._maxUnlockedPassRewardId=d.
id-1 return end end a._maxUnlockedPassRewardId=b[#b]end function getAllPassRewardId(a)local b=a._passDbReader:getAllIds(
)local c={}for d,e in ipairs(b)do c[d]=e end local f=a._webConfigData.circular_rewards_num local g=c[#c]for h=1,f do
table.insert(c,g+h)end return c end function getPassRewardInfoById(a,b)local c local d=a._passDbReader:getAllIds()local
e=d[#d]if b<=e then c=a._passDbReader:getRowById(b)else local f=a._passDbReader:getRowById(e)c={}for g,h in pairs(f)do c
[g]=h end local i=a._webConfigData.circular_rewards_score c.secret_edict_score=f.secret_edict_score+(b-e)*i c.
secret_edict_reward=a._webConfigData.circular_rewards_common c.advanced_reward=a._webConfigData.
circular_rewards_advanced end return c end function getPassRewardStateById(a,b)local c={UNAVAILABLE,UNAVAILABLE}local d=
a:getPassRewardInfoById(b)if g.mainData.userdata.secret_pass_score<d.secret_edict_score then return c else c={AVAILABLE,
AVAILABLE}if a._passRewardRecord[b].normal then c[1]=RECEIVED end if a._giftRecord["2"]>0 and a._passRewardRecord[b].
rare then c[2]=RECEIVED end end return c end function getPassRewardRequireById(a,b)if b==0 then local c=a:
getPassRewardInfoById(1).secret_edict_score return-c end local d=a:getAllPassRewardId()if b>d[#d]then return-1 end
return a:getPassRewardInfoById(b).secret_edict_score end _B(_M,"getPassRewardRecvProgress",2,"getSignedDayNum",3720)
function getTaskStateById(a,b)local c=(a._taskRecord and a._taskRecord[tostring(b)])or{status=0,rate=0}return c.status or 0,c.rate or 0 end _B(_M,"getTaskIds",7511,
"getFinishedTaskNum",3932)function getGiftRemainNum(a,b)local c=a._rechargeDbReader:getRowById(b)if not c then return 0 end local bought=tonumber(a._giftRecord and a._giftRecord[tostring(b)])or 0 local d=math.max(0,(tonumber(c.
charge_buy_times)or 0)-bought)return d end function getRechargeRewardProgress(a)local b=a._rechargeNum
local c=a._rechargeRewardDbReader:getAllIds()local d=c[#c]local e=a._rechargeRewardDbReader:getRowById(c[#c]).buy_num
for f,g in ipairs(c)do local h=a._rechargeRewardDbReader:getRowById(g)if a._rechargeRewardRecord[g]~=true then e=h.
buy_num d=h.id break end end return b,e,d end function getRechargeRewardRequireById(a,b)if b==0 then local c=a.
_rechargeRewardDbReader:getRowById(1).buy_num return-c end local d=a._rechargeRewardDbReader:getAllIds()if b>d[#d]then
return-1 end return a._rechargeRewardDbReader:getRowById(b).buy_num end _B(_M,"addNoter",2,"removeNoter",2)function
getPassRewardSetData(a,b)local c={}for d,e in ipairs(b)do local f=a:getPassRewardInfoById(e.id)for h,i in ipairs(e.type)
do local j={}if i==1 then j=f.secret_edict_reward a._passRewardRecord[e.id].normal=true else j=f.advanced_reward a.
_passRewardRecord[e.id].rare=true end for k,l in ipairs(j)do table.insert(c,l)end end end a:dataTip("当前密诏奖励领取记录",a.
_passRewardRecord)g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
c)end function getSignRewardSetData(a,b)if b~=a._today then local c=a._webConfigData.sign_spend[1]g.spendManager:
spendByInfo(g.priceTypeConst.GOLD,c[3])end local d=a._signRewardRecord[b]local e=a._signRewardDbReader:getRowById(b)
local f={}if not d.sign then for h,i in ipairs(e.sign_in_reward)do f[#f+1]=i end end if a:isVip(1)and(not d.rare)then
for j,k in ipairs(e.advanced_sign_reward)do f[#f+1]=k end end a:dataTip("签到奖励 "..b,f)g.rewardManager:addRewardsByFixTb(f
,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)a._signRewardRecord[b].sign=true if a:isVip(1)then
a._signRewardRecord[b].rare=true end end _B(_M,"getTaskRewardSetData",5389)function getRechargeRewardSetData(a,b)local c
={}for d,e in ipairs(b)do a._rechargeRewardRecord[e]=true local f=a._rechargeRewardDbReader:getRowById(e)for h,i in
ipairs(f.buy_reward)do c[#c+1]=i end end local j=function(a,b,c)for d,e in ipairs(c)do if e[1]==b[1]and e[2]==b[2]then
return d end end return nil end local k=function(a,b,c)b[c][3]=b[c][3]+a[3]end c=a.mergeTable(c,j,k)g.rewardManager:
addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)end function payCallback(a,b)a:
dataTip("接收到购买推送",b)local c=tonumber(b.id)local d=a._rechargeDbReader:getRowById(c)if b.voucherNum and b.voucherNum>0
then a:dataTip("返还了代金券，不修改礼包购买次数",{["代金券"]=b.voucherNum})else a._giftRecord=a._giftRecord or{}a._giftRecord[tostring(c)]=(tonumber(a._giftRecord[tostring(c)])or 0)+1 a.
_rechargeNum=(tonumber(a._rechargeNum)or 0)+1 local e=d.charge_reward_content g.rewardManager:addRewardsByFixTb(e,false)g.mainData.
userdata:addVipExp(b.vipExp)end local f=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.
delay_timer=nil end if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...
)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end if c>2 then local e=d.charge_reward_content
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)else g.alertSuspend:showAlert(lang("qw_33"))end
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH)end a.delay_timer=g.timerManager:addTimer(0.01,nil,f,1)end
function checkErrorStr(a,b)local c={}if b==nil then return false else for d,e in ipairs(c)do end end if type(b)==
"string"then if b=="no team"then elseif b=="not open"or b=="close"then elseif b=="cfg error"then else end return false
end return true end _B(_M,"getTimeStrBySec",5337,"_onTimerHandler",2,"_onTimerComplete",1744)function dataTip(a,b,c)if g
.openTest then return end end _B(_M,"mergeTable",7625)end)_R("game/gamedata/ActivitySignInJoyData",function(...)module(
...,_SC"BindableData",_PS)function ctor(a)super.ctor(a)a._actLevel=0 a._signMap={}end function methodName(a)return g.
netConst.CS_ACTIVITY_SIGN_IN_JOY_GET_INFO end function parseData(a,b)if type(b)=="table"and b.level then a._actLevel=b[
"level"]a._addUpSignNum=b["add_up_sign_num"]local c=b["va_sign_info"]a._signMap={}if c then for d,e in pairs(c)do if e[
"isAddUpSign"]or e["isSign"]then a._signMap[tonumber(d)]=true end end end a:push2FixedTimeRefreshData()end end function
regRefreshDataCb(a,b)a._refreshDataCb=b end function fixedTimeRefreshData(a)a:refreshCurrentDay()if a._refreshDataCb
then a._refreshDataCb()end end function reloadData(a)local b=function(b)a:parseData(b)a:_resetRpState()end g.network:
sendMsg(a:methodName(),b)end function checkHasRedPoint(a)if a._actLevel then local b=a:getCurentDay()return not(a:
checkIsSigned(b))else a:reloadData()return false end end function signIn(a,b)a._signMap[b]=true a:_resetRpState()end
function _resetRpState(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_32]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_32)end function addUp(a,b)a._signMap[b]=true a._addUpSignNum=a._addUpSignNum+1 end
function getAddUpSignNum(a)return a._addUpSignNum end function getActLevel(a)return a._actLevel end function
checkIsSigned(a,b)return a._signMap[b]end function checkIsAddUpDay(a,b)local c=a:getCurentDay()if c<=b then return false
end local d=1 for e=1,b-1 do local f=a:checkIsSigned(e)if not f then return false end end return not(a:checkIsSigned(b))
end function checkIsSignDay(a,b)return b==a:getCurentDay()end function getCurentDay(a)if not a._curDay then a:
refreshCurrentDay()end return a._curDay end function refreshCurrentDay(a)local db=g.festivalManager and g.festivalManager:getDb(g.festivalConst
.ACTIVITY_SIGN_IN_JOY)if not db or not db.startTime then a._curDay=a._curDay or 1 return end local b=db.startTime local c=g.timeUtil:getToday0AmTimeStamp(b)local d=g.timeManager:getServerTime()local e=
d-c+1 local f=math.ceil(e/(86400))a._curDay=f end function getAddUpSignInPrice(a)local b=a:getAddUpSignNum()+1 local c=0
local d=g.databaseManager.currentConfigReader:getAddUpSignInJoyPrice()for e,f in ipairs(d)do if b<=f[1]then return f[2]
end c=f[2]end return c end end)_R("game/gamedata/ActivityTKCeremonyData",function(...)module(...,seeall(
"game.gamedata.base.BaseCeremonyActivityData"),_PS)AdRpNode=_RS"redPoint.AdRpNode"_csMethodConst="CS_ACTIVITY_TKCEREMONY_GET_BASE_INFO"_mainMenuRedKey="MAIN_MENU_ACT_TK_CEREMONY"function ctor(a)super.ctor(a)a.dbData=(g.festivalManager and g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_TKCEREMONY))or(g.databaseManager and g.databaseManager.actNewTKCeremonyReward)or nil if a.dbData then a.config=a.dbData:getRowById(1)end end function parseData(a,b)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_TKCEREMONY)then return end a.dbData=g.festivalManager:getDb(g.
festivalConst.ACTIVITY_FESTIVAL_TKCEREMONY)a.config=a.dbData:getRowById(1)a:checkIsOpen()a:_initCeremonyCore(b,a.dbData,
g.databaseManager.actTKCeremonyTaskRD)end function checkIsOpen(a)if g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_FESTIVAL_TKCEREMONY)then if g.mainData.userdata.level>=a.dbData:getRowById(1).level then return true end end
return false end end)_R("game/gamedata/ActivityTopAnimalRaffleData",function(...)module(...,seeall(
"game.gamedata.base.BaseActivityRaffleData"),_PS)_defaultMaxBoxNum=5 _csMethodConst=
"CS_ACTIVITY_TOPANIMAL_RAFFLE_GETINFO"_payPushConst="SC_ACTIVITY_TOPANIMAL_RAFFLE_PAY_PUSH"_checkPayVoucherNum=true
_openCheckMethod="actTopAnimalRaffIsOpen"_openSwitchNode="NODE_216"_mainMenuRedKey="MAIN_MENU_TOPANIMAL_RECUIT"
_bindAddScoreEvent=true _useInsideRewardDb=true _initDefaultTaskStatusWhenNil=true _csvFestivalConst=
"ACTIVITY_TOPANIMAL_RECRUIT"_webReaderKey="activityHunshiRaffleReader"_insideFestivalConst="ACTIVITY_TOPANIMAL_RECRUIT"
_timeFestivalConst="ACTIVITY_TOPANIMAL_RECRUIT"_hasSpineId=true _hasBoxNumLimit=true _noteTimeRefresh=
"NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH"_noteTaskRedpoint="NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT"_noteTaskRecharge=
"NOTE_TOPANIMAL_RAFFLE_TASK_RECHARGE"_noteTaskDaily="NOTE_TOPANIMAL_RAFFLE_TASK_DAILY"function checkIsOpen(a)return g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_TOPANIMAL_RECRUIT)end _B(_M,"actTopAnimalRaffIsOpen",1480)function
addScore(a,b)if not a:getInsideRewardIsOpen()or type(a._raffle_info)~="table"then return end local c=tonumber(b and b.data and b.data.diff_score)or 0 a._raffle_info["todayActivePoint"
]=(tonumber(a._raffle_info["todayActivePoint"])or 0)+c a._raffle_info["totalActivePoint"]=(tonumber(a._raffle_info["totalActivePoint"])or 0)+c a:
updateAllTaskDataByType(1)sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_DAILY,{updataType=1})sendNotification(
g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT)a:refreshRedpoint()end end)_R("game/gamedata/ActivityYuanxiaoData",
function(...)module(...,_SC"BindableData",_PS)function methodName(a)return g.netConst.CS_YUANXIAO_GETINFO end function
parseData(a,b)if not b then return end if nil==b.point then return end if g.SDKUtil.getAppleReviewState()then return end
a._score=tonumber(b.point or 0)a._boxReceiveInfo={}if b.va_box then for c,d in pairs(b.va_box)do a._boxReceiveInfo[
tonumber(d)+1]=true end end a._buyInfo=a:_convertServerTb(b.va_buy)or{}a:_initRechargeInfo(a:_convertServerTb(b.
va_recharge)or{})a._rechargeReceiveInfo=a:_convertServerTb(b.va_receive)or{}a._makeInfo=a:_convertServerTb(b.va_make)or{
}a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._rechargeChange,a)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end a.rechargeRedPoint=false a:checkRedPoint()end
function _initRechargeInfo(a,b)a.rechargeStatus=0 local c=g.databaseManager.activityYuanxiaoReader:getAllRechargeIds()a.
_rechargeMaxNumConfig={}local d={}for e,f in pairs(c)do local h=g.databaseManager.activityYuanxiaoReader:
getRechargeConfigById(f)d[h.gold]=0 a._rechargeMaxNumConfig[h.gold]=h.exchangeLimit end if b then for i,j in pairs(b)do
d[tonumber(i)]=tonumber(j)end end a._rechargeInfo=d end function _rechargeChange(a)local b=(g.mainData.userdata.
gold_recharge_accum_all-a.cur_recharge_goldNum)a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all local
c=a._rechargeInfo[b]if c==nil then return end if c>=a._rechargeMaxNumConfig[b]then return end a._rechargeInfo[b]=a.
_rechargeInfo[b]+1 a:checkRedPoint()a.rechargeStatus=a.rechargeStatus+1 end function onRechargeAccum(a,b)local c=b.data[
"num"]*10 a.cur_recharge_goldNum=a.cur_recharge_goldNum+c local d=a._rechargeInfo[c]if d==nil then return end if d>=a.
_rechargeMaxNumConfig[c]then return end a._rechargeInfo[c]=a._rechargeInfo[c]+1 a:checkRedPoint()a.rechargeStatus=a.
rechargeStatus+1 end function _convertServerTb(a,b)local c={}if b then for d,e in pairs(b)do c[tonumber(d)]=tonumber(e)
end end return c end function checkRedPoint(a)local b=a:getBoxRedPoint()local c=a:getRechargeRedPoint()sendNotification(
g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_YUANXIAOHUODONG,isShow=(b or c),isAct=true})end
function getRechargeRedPoint(a)local b=false local c=g.databaseManager.activityYuanxiaoReader:getAllRechargeIds()for d,e
in pairs(c)do local f=g.databaseManager.activityYuanxiaoReader:getRechargeConfigById(e)local h=f.exchangeLimit local i=a
:getReceiveNumByRechargeGold(f.gold)local j=math.max(h-i,0)local k=a:getLessReceiveRechargeNumByGold(f.gold)k=math.min(j
,k)if k>0 then b=true break end end a.rechargeRedPoint=b return b end function getBoxRedPoint(a)local b=g.
databaseManager.activityYuanxiaoReader:getBoxPoints()for c,d in ipairs(b)do if a:getBoxState(c)==1 then return true end
end return false end function getBoxState(a,b)local c=0 local d=g.databaseManager.activityYuanxiaoReader:getBoxPoints()[
b]local e=a:getScore()if e<d then c=0 else if a:isBoxReceive(b)then c=-1 else c=1 end end return c end function
receiveRechargeReward(a,b)a._rechargeReceiveInfo[b]=a:getReceiveNumByRechargeGold(b)+1 a:checkRedPoint()end function
receiveBox(a,b)a._boxReceiveInfo[b]=true a:checkRedPoint()end function buyItem(a,b,c)a._buyInfo[b]=a:getBoughtNum(b)+c
end function makeYuanxiao(a,b,c)c=c or 1 local d=a:getMakeOnceScore()*c a._score=a:getScore()+d a._makeInfo[b]=a:
getMakeNumByTid(b)+c a:checkRedPoint()end function getMakeOnceScore(a)return g.databaseManager.activityYuanxiaoReader:
getMakeOnceScore()end function getMakeNumByTid(a,b)return a._makeInfo[b]or 0 end function getReceiveNumByRechargeGold(a,
b)return(type(a._rechargeReceiveInfo)=="table"and a._rechargeReceiveInfo[b])or 0 end function getRechargeNumByGold(a,b)
return(type(a._rechargeInfo)=="table"and a._rechargeInfo[b])or 0 end function getLessReceiveRechargeNumByGold(a,b)return
a:getRechargeNumByGold(b)-a:getReceiveNumByRechargeGold(b)end function getBoughtNum(a,b)return a._rechargeInfo[b]or 0
end function isBoxReceive(a,b)return a._boxReceiveInfo[b]or false end function getScore(a)return a._score end end)_R(
"game/gamedata/ArenaCsData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"STAGE_CONST={
"before_signup","signup","range_room","attack","before_reward","reward","before_signup2"}function ctor(a)super.ctor(a)a.isClose=true a.bDefeat=false a.isQuickBao=false a.isQuickDa=false a._configData=g.databaseManager and g.databaseManager.arenaCsReader and g.databaseManager.arenaCsReader:getRowById(1)or nil end function toString(a)return"arenaCsData"end
function methodName(a)return g.netConst.CS_ARENACS_GET_STATE end function parseData(a,b)a._attackStageTimer={}a.
_signTimer={}a._rewardTimer={}a._configData=g.databaseManager.arenaCsReader:getRowById(1)if type(b)~="table"then return
end a.isClose=b.isClose if a.isClose or b.attack_bgn_time==nil then return end a:setBaseData(b)a:initOpenTimer()g.
network:regPushCallback(g.netConst.SC_ARENACS_BE_DEFEATED,function(b)a:onBeDefeated(b)end,true)end function setBaseData(
a,b)a.signup_time=b.signup_time a.fetch_reward_time=b.fetch_reward_time a.period_bgn_time=b.period_bgn_time a.
period_end_time=b.period_end_time a.signup_bgn_time=b.signup_bgn_time a.auto_signup_bgn_time=b.auto_signup_bgn_time a.
signup_end_time=b.signup_end_time a.attack_bgn_time=b.attack_bgn_time a.attack_end_time=b.attack_end_time a.
reward_bgn_time=b.reward_bgn_time a.reward_end_time=b.reward_end_time local c={}table.insert(c,b.signup_bgn_time)table.
insert(c,b.auto_signup_bgn_time)table.insert(c,b.attack_bgn_time)table.insert(c,b.attack_end_time)table.insert(c,b.
reward_bgn_time)table.insert(c,b.reward_end_time)a.timeTb=c end function initOpenTimer(a)local b,c b=g.timeManager:
getServerTime()if b<a.attack_bgn_time then c=function(...)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.
NODE_73)then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isOpen
=true,isAct=true})a.isQuickDa=true sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_ARENACS_ATTACK})end end a._attackStageTimer[1]=g.timerManager:addTimer(a.attack_bgn_time-b,nil,c,1,nil,
nil,0)end if b>a.attack_bgn_time and b<a.attack_end_time then if a.signup_time~=0 then sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isOpen=true,isAct=true})a.isQuickDa=true
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ARENACS_ATTACK})end end if b<a.
attack_end_time then c=function(...)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_DIANFENGDUIJUE,isOpen=false,isAct=true})a.isQuickDa=false sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ARENACS_ATTACK})end a._attackStageTimer[2]=g.timerManager:
addTimer(a.attack_end_time-b,nil,c,1,nil,nil,0)end if b<a.signup_bgn_time then c=function(...)sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=true,isAct=true})a.isQuickBao=
true sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ARENACS_SIGN})end a.
_signTimer[1]=g.timerManager:addTimer(a.signup_bgn_time-b,nil,c,1,nil,nil,0)end if b>a.signup_bgn_time and b<a.
signup_end_time then if a.signup_time==0 then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=true,isAct=true})a.isQuickBao=true sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ARENACS_SIGN})end end if b<a.signup_end_time then c=function(
...)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,
isAct=true})a.isQuickBao=false sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_ARENACS_SIGN})end a._signTimer[2]=g.timerManager:addTimer(a.signup_end_time-b,nil,c,1,nil,nil,0)end if b<
a.reward_bgn_time then c=function(...)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_73)then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=true,isAct=
true})end end a._rewardTimer[1]=g.timerManager:addTimer(a.reward_bgn_time-b,nil,c,1,nil,nil,0)end if b>a.reward_bgn_time
and b<a.reward_end_time then if a.fetch_reward_time==0 then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=true,isAct=true})end end if b<a.reward_end_time then c=function(...)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,isAct=
true})end a._rewardTimer[2]=g.timerManager:addTimer(a.reward_end_time-b,nil,c,1,nil,nil,0)end end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_73}end _B(_M,"fixedTimeRefreshData",2)function onBeDefeated(a,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=true,isAct=
true})a.bDefeat=true sendNotification(g.noteConst.ARENACS_BE_DEFEATED)end function getNowStage(a)local b=g.timeManager:
getServerTime()local c for d,e in ipairs(a.timeTb)do if b<e then c=d break end end if not c then c=6 end return
STAGE_CONST[c]end function setSignupTime(a,b)a.signup_time=b sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,
{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,isAct=true})a.isQuickBao=false sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ARENACS_SIGN})end function getQuickBao(a)return a.isQuickBao
end function getQuickDa(a)return a.isQuickDa end end)_R("game/gamedata/ArenaData",function(...)module(...,_SC
"BindableData",_PS)RpNode=_RS"redPoint.RpNode"NUM_REWARD_DIFF=4 is_have_challeged=nil position=nil history_min_position=
nil attack_num=nil buy_num=nil function toString(a)return"arenaData"end function methodName(a)return g.netConst.
CS_ARENA_GET_BASE_DATA end function parseData(a,b)if type(b)~="table"then return end a._configData=g.databaseManager.
arenaConfigReader:getRowById(1)a.is_have_challeged=b.is_have_challeged or 0 a.position=b.position or 0 a.
history_min_position=b.history_min_position or a.position a.attack_num=b.attack_num or 0 a.buy_num=b.buy_num or 0 a.
win_num=b.win_num or 0 a.numRewardData={}local c=(a._configData and a._configData.challenge_reward_num)or{}for d=1,#c do
a.numRewardData[d]={d,0}end for e,f in ipairs(b.num_reward or{})do a.numRewardData[f][2]=1 end a:rewardDataSort()a:
initGetRewardTimer()a:initRedPData()a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a.attack_num=0 a.
buy_num=0 a.win_num=0 sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)for b=1,#a._configData.
challenge_reward_num do a.numRewardData[b]={b,0}end sendNotification(g.noteConst.ARENA_REFRESH_REWARD_PANEL)
sendNotification(g.noteConst.ARENA_NUM_REWARD_RP)end function getRedPoint(a)if a.isok then return a._redPoint.arena:
getState()else return false end end function initGetRewardTimer(a)local b=g.timeManager local c=b:getServerTime()local d
=os.date("*t",c)local e={year=d.year,month=d.month,day=d.day,hour=22,min=0}rewardTime=os.time(e)if rewardTime<=c then
rewardTime=rewardTime+3600*24 end a.timer=g.timerManager:addTimer(rewardTime-c+math.random(300),nil,a.sendRankReward,1,
nil,a)end function sendRankReward(a)g.network:sendMsg(g.netConst.CS_ARENA_SEND_RANK_REWARD,function(a)end,nil)g.
timerManager:removeTimer(a.timer)a.timer=g.timerManager:addTimer(24*3600,nil,a.sendRankReward,1,nil,a)end function
getBestPosition(a)return a.history_min_position end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_10}end
function getTimesLeft(a)local b=(a._configData and a._configData.begin_times)or 10 local c=(a._configData and a.
_configData.buy_times)or 1 return(b+(a.buy_num or 0)*c-(a.attack_num or 0))end function getBuyableNum(a)local b=a.
buy_num local c=g.mainData.userdata.vip return(g.databaseManager.vipReader:getValueByVipAndKey(c,"buy_arena_times")-b)*a
._configData.buy_times end function getCostByNum(a,b)local c=a.buy_num local d=0 for e=1,b do d=d+g.util.getCostByTimes(
a._configData.buy_price,c+e-1)end return d end function getPosition(a)return a.position end function initRedPData(a)a.
_redPoint={}local b=a._redPoint b.shop=RpNode:new()b.shop:setLeafCheckCallback(function()return g.mainData.shopArenaData
:check()end)b.timesLeft=RpNode:new()b.timesLeft:setLeafCheckCallback(function()if a:getTimesLeft()>0 then return true
else return false end end)b.numReward=RpNode:new()b.numReward:setLeafCheckCallback(function()return a:
checkHaveNumReward()end)b.arena=RpNode:new()b.arena:addChild(b.shop)b.arena:addChild(b.timesLeft)b.arena:addChild(b.
numReward)b.arena:setRootChangeCallback(function(a)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst.CAMPAIGN_ARENA})end)regNotification(g.shopConst.NOTE_SHOP_REFRESH_RED_POINT,a.onShopRedPointChg,a)end function
onShopRedPointChg(a,b)if b.data.shopType==g.shopConst.SHOP_TYPE_ARENA then a._redPoint.shop:clearState()
sendNotification(g.noteConst.ARENA_SHOP_RED_POINT)end end function rewardDataSort(a)local b=function(a,b)if a[2]==b[2]
then return a[1]<b[1]else return a[2]<b[2]end end table.sort(a.numRewardData,b)end function checkHaveNumReward(a)local b
,c c=false for d,e in ipairs(a.numRewardData)do if e[1]>NUM_REWARD_DIFF then b=e break end end if a:canGetNumReward(b[1]
)and b[2]==0 then c=true end if a:canGetNumReward(a.numRewardData[1][1])and a.numRewardData[1][2]==0 then c=true end
return c end function canGetNumReward(a,b)local c if b>NUM_REWARD_DIFF then c=a.attack_num else c=a.win_num end local d=
g.databaseManager.arenaConfigReader:getRowById(1)if c<d.challenge_reward_num[b]then return false else return true end
end end)_R("game/gamedata/AstrolabeData",function(...)module(...,_SC"BindableData",_PS)_nodes=nil _attrMap=nil
_attrMajorMap=nil _attrMajorArr=nil function ctor(a)super.ctor(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.
checkRedPoint,a)end function checkCanLightById(a,b)local c=g.databaseManager.astrolabeReader:getAstrolabeDto(b)if c.
foreId then return a:isNodeLight(c.foreId)else return true end end function checkRedPoint(a)if not g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_20)then return end a:_initNodes()local b=tonumber(g.mainData.
userdata.destiny)local c=nil local d=1 if b~=-1 then c=g.databaseManager.astrolabeReader:getAstrolabeDto(b)d=c.page end
local e=false local f=nil if c then f=c.backId else local h=g.databaseManager.astrolabePageReader:getAllIds()local i=
false for j,k in ipairs(h)do if k==d then i=true end if i then local l=g.databaseManager.astrolabePageReader:
getAstrolabeDto(k)f=l.astrolabeIds[1]break end end end if f and a:checkCanLightById(f)then c=g.databaseManager.
astrolabeReader:getAstrolabeDto(f)e=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.DESTINY_STAR,c.costStarNum,false
)and g.spendManager:checkItemIsEnoughByFixTb(c.costItem,false)end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TIANMING,isShow=e})end function _caleOpenIds(a,b)if a._nodes
then return end a._nodes={}if b==-1 then a:_caleAllAddedAttrs(true);return end local c=g.databaseManager.
astrolabePageReader:getAllIds()for d,e in ipairs(c)do local f=g.databaseManager.astrolabePageReader:getAstrolabeDto(e)
for h,i in ipairs(f.astrolabeIds)do a._nodes[tonumber(i)]=true if tonumber(b)==i then a:_caleAllAddedAttrs(true);return
end end end end function _initNodes(a)a:_caleOpenIds(tonumber(g.mainData.userdata.destiny))end function
getAllLightenNodes(a)a:_initNodes()local b={}for c,d in pairs(a._nodes)do if d then b[#b+1]=c end end return b end
function _caleAllAddedAttrs(a,b)a:_initNodes()if not b then if a._attrMap then return end end a._attrMap={}a._attrArr={}
a._attrMajorMap={}local c={}local d={}local e={}a._addQualityNum=0 local f=a:getAllLightenNodes()for h,i in ipairs(f)do
local j=g.databaseManager.astrolabeReader:getAstrolabeDto(i)if j.rewardType==5 then a:_mergeAttrForMap(j.addAttrs,a.
_attrMajorMap)else a:_mergeAttrForMap(j.addAttrs,d)end a._addQualityNum=a._addQualityNum+j.changeHeroQuality end for k,l
in pairs(d)do c[#c+1]={k,l}end a._attrMap=d a._attrArr=c c={}for m,n in pairs(a._attrMajorMap)do c[#c+1]={m,n}end a.
_attrMajorArr=c end _B(_M,"_mergeAttrForMap",5482)function getQualityAdd(a)a:_caleAllAddedAttrs(false)return a.
_addQualityNum end function getMajorAttr(a,b)a:_caleAllAddedAttrs(false)return a._attrMajorMap[b]or 0 end function
getMajorAttrMap(a)a:_caleAllAddedAttrs(false)return a._attrMajorMap end function groupAllAddedMajorAttrs(a)a:
_caleAllAddedAttrs(false)return a._attrMajorArr end function getAttr(a,b)a:_caleAllAddedAttrs(false)return a._attrMap[b]
or 0 end function getAttrMap(a)a:_caleAllAddedAttrs(false)return a._attrMap end function groupAllAddedAttrs(a)a:
_caleAllAddedAttrs(false)return a._attrArr end function lightNode(a,b)a:_initNodes()a._nodes[b]=true local c=a:
getQualityAdd()a:_caleAllAddedAttrs(true)local d=a:getQualityAdd()if c~=d then end g.mainData.userdata:setDestiny(b)a:
checkRedPoint()end function isNodeLight(a,b)a:_initNodes()return a._nodes[b]or false end function getOpenSwitchEnums(a)
return{g.openSwitchConst.NODE_20}end end)_R("game/gamedata/AventureData",function(...)module(...,_SC"BindableData",_PS)
_aventure_list=nil _aventure_num=0 _cd_timer=nil _time_end_list=nil _current_time=nil _B(_M,"methodName",286,
"methodArgs",37)function toString(a)return"AventureData"end function parseData(a,b)a:initAventureList(b)end function
initAventureList(a,b)a._aventure_list={}a._time_end_list={}a._aventure_num=0 if type(b)~="table"then return end for c,d
in pairs(b)do local e={}local f=d["id"]e["id"]=f e["aventure_id"]=d["aventure_id"]e["end_time"]=d["end_time"]e[
"buy_times"]=d["buy_times"]if d["buy_position"]then e["buy_position"]=d["buy_position"]end if d["va_fight_num"]then e[
"va_fight_num"]=d["va_fight_num"]end a._aventure_list[f]=e a._aventure_num=a._aventure_num+1 end a:initCdTimer()end
function initCdTimer(a)a:removeCdTimer()a._current_time=g.timeManager:getServerTime()a._cd_timer=g.timerManager:
addTimer(1,function()a:cdTimerUpdate()end)end function cdTimerUpdate(a)if not a._time_end_list then a._time_end_list={}
end if not a._aventure_list then a:removeCdTimer()else a._current_time=a._current_time+1 for b,c in pairs(a.
_aventure_list)do local d=c["id"]local e=c["end_time"]local f=e-a._current_time local g=c["finish"]if not g and f<0 and
not a._time_end_list[d]then a._time_end_list[d]=true a:delAventureNum(1)end end if a._aventure_num<=0 then a:
removeCdTimer()end end end _B(_M,"removeCdTimer",2561)function getAventureList(a)return a._aventure_list end function
getAventrueNum(a)return a._aventure_num end function addAventureNum(a,b)a._aventure_num=a._aventure_num+b end function
delAventureNum(a,b)a._aventure_num=a._aventure_num-b a._aventure_num=math.max(a._aventure_num,0)end function
addAventureByInfo(a,b)if not a._aventure_list then a._aventure_list={}end if not b then return end local c={}local d=b[
"id"]c["id"]=d c["aventure_id"]=b["aventure_id"]c["end_time"]=b["end_time"]c["buy_times"]=b["buy_times"]if b[
"buy_position"]then c["buy_position"]=b["buy_position"]end if b["va_fight_num"]then c["va_fight_num"]=b["va_fight_num"]
end a._aventure_list[d]=c a:addAventureNum(1)if not a._cd_timer then a:initCdTimer()end end function getAventureById(a,b
)if b and a._aventure_list then return a._aventure_list[b]end end function updateBoxAventureInfo(a,b,c,d)local e=a:
getAventureById(b)if e then e["buy_times"]=(e["buy_times"]or 0)+d if not e["buy_position"]then e["buy_position"]={}end
for f=1,d do table.insert(e["buy_position"],c)end local h=g.databaseManager.discoverAventureReader:
getDiscoverAventureById(e["aventure_id"])local i=h["reward_price"]local j=#i if e["buy_times"]>=j then a:
finishAventureById(b)end end end function addAttackAventureTimes(a,b)local c=a:getAventureById(b)if c then local d=c[
"va_fight_num"]or 0 c["va_fight_num"]=d+1 end end function finishAventureById(a,b)local c=a:getAventureById(b)if c then
c["finish"]=true a:delAventureNum(1)if a._aventure_num<=0 then a:removeCdTimer()end end end function freshAventureList(a
)local b={}a._time_end_list={}a._aventure_num=0 local c=g.timeManager:getServerTime()for d,e in pairs(a._aventure_list)
do local f=e["end_time"]if f>c then if true~=e["finish"]then local h=e["id"]b[h]=e a._aventure_num=a._aventure_num+1 end
end end a._aventure_list={}a._aventure_list=b if a._aventure_num>0 then a:initCdTimer()else a:removeCdTimer()end end end
)_R("game/gamedata/AwakeCopyData",function(...)module(...,_SC"BindableData",_PS)LegionConst=_RC"LegionConst"
_pass_copy_data=nil _buy_attack_times=nil _left_attack_times=nil _left_assit_times=nil _attack_times_change=nil
_team_num_list=nil function methodName(a)return g.netConst.CS_AWAKECOPY_GET_INFO end _B(_M,"methodArgs",37)function
toString(a)return"AwakeCopyData"end function ctor(a)super.ctor(a)a._pass_copy_data={}a._left_attack_times=0 a.
_left_assit_times=0 a._buy_attack_times=0 a:regScUpdateUser()end function fixedTimeRefreshData(a)a._left_attack_times=g.
databaseManager.awakeCopyConfigReader:getAttackTimes()a._left_assit_times=g.databaseManager.awakeCopyConfigReader:
getAssitTimes()a._buy_attack_times=0 a._attack_times_change=true end _B(_M,"regScUpdateUser",2)function parseData(a,b)if
type(b)~="table"then return end a:push2FixedTimeRefreshData()a._pass_copy_data={}local c=type(b["pass_str"])=="table"and
b["pass_str"]or{}for d,e in pairs(c)do local f=tonumber(e)if f and f>0 then a._pass_copy_data[f]=true end end a.
_left_attack_times=tonumber(b["last_attack_num"])or 0 a._left_assit_times=tonumber(b["last_help_num"])or 0 a.
_buy_attack_times=tonumber(b["buy_num"])or 0 a:updateRedState()end function checkIsOpen(a,b)if g.mainData.userdata.
awake_copy_close then if b then g.alertSuspend:showAlert(lang("translate_925"))end return end local c=g.mainData.
userdata.level local d=g.mainData.legionData:getGuildLevel()local e=g.databaseManager.awakeCopyConfigReader:
getCopyOpenLevel()local f=g.databaseManager.awakeCopyConfigReader:getCopyOpenGuildLevel()if d<f then if b then g.
alertSuspend:showAlert(string.format(lang("translate_926"),f))end return end if c<e then if b then g.alertSuspend:
showAlert(string.format(lang("translate_927"),e))end return end return true end function getPassCopyData(a)return a.
_pass_copy_data end function successPassCopy(a,b,c,d)if not a._pass_copy_data then a._pass_copy_data={}end a.
_pass_copy_data[b]=true local e=tonumber(c or 0)local f=tonumber(d or 0)a._left_attack_times=a._left_attack_times-e a.
_left_assit_times=a._left_assit_times-f a._attack_times_change=true a:updateRedState()end function getLeftAttackTimes(a)
return a._left_attack_times end function getLeftAssitTimes(a)return a._left_assit_times end function getBuyAttackTimes(a
)if not a._buy_attack_times then a._buy_attack_times=0 end return a._buy_attack_times end function addBuyAttackTimes(a,b
)if not a._buy_attack_times then a._buy_attack_times=0 end a._buy_attack_times=a._buy_attack_times+b if not a.
_left_attack_times then a._left_attack_times=0 end a._left_attack_times=a._left_attack_times+b a._attack_times_change=
true a:updateRedState()end function checkOnlyHaveAttackTimes(a)if not g.mainData.legionData:getGuildID()then return
false end if a:checkIsOpen()then if a._left_attack_times and a._left_attack_times>0 then return true end end end
function checkHaveAttackTimes(a)if not g.mainData.legionData:getGuildID()then return false end if a:
checkOnlyHaveAttackTimes()then return true else if a._left_assit_times and a._left_assit_times>0 then return true end
end end function checkCurCopyIsAttack(a,b,c)if not a._pass_copy_data[b]then local d=g.databaseManager.awakeCopyReader:
getRowById(b)local e=d["pre_id"]if not e then return true end if not a._pass_copy_data[e]then if c then local f=g.
databaseManager.awakeCopyReader:getRowById(e)g.alertSuspend:showAlert(string.format(lang("translate_928"),f[
"strong_name"]))end return false end return true else return true,true end end function checkCurCopyCanAttack(a,b,c)if
not a:checkHaveAttackTimes()then if c then g.alertSuspend:showAlert(lang("translate_929"))end return end local d,e=a:
checkCurCopyIsAttack(b,c)if d and a._left_attack_times<=0 and not e then if c then g.alertSuspend:showAlert(lang(
"translate_929"))end return end return d end function setTeamNumList(a,b)a._team_num_list={}if not b then return end for
c,d in pairs(b)do local e=d["roomId"]local f={}f["all_num"]=d["teamNum"]f["open_num"]=d["noInviteTeamNum"]a.
_team_num_list[tonumber(e)]=f end end function getTeamNumList(a)return a._team_num_list end function updateRedState(a)
local b=a:checkOnlyHaveAttackTimes()local c=b sendNotification(g.noteConst.NOTE_LEGION_TOWER_RED,{key=LegionConst.
LEGION_BUILD_TOWER_ID,isShow=c})end _B(_M,"getOpenSwitchEnums",37)function clearData(a)a._left_attack_times=0 a.
_buy_attack_times=0 a._left_assit_times=0 a._pass_copy_data=nil a._team_num_list=nil a:updateRedState()end function
reGetAwakeCopyInfo(a)g.network:sendMsg(g.netConst.CS_AWAKECOPY_GET_INFO,function(b,c)a:parseData(b)end,{})end function
isFunctionOpen(a)return not g.mainData.userdata.awake_copy_close end end)_R("game/gamedata/AwakeCopyFightData",function(
...)module(...,seeall("game.gamedata.LegionBattleReportData"),_PS)AwakeCopyConst=_RC"AwakeCopyConst"_my_team_data=nil
_copy_id=nil _round=1 function toString(a)return"AwakeCopyFightData"end function setMyTeamData(a,b)local c=nil local d=0
local e=0 if b then c={}local f={}for h,i in pairs(b)do local j=i["uid"]if g.mainData.legionData:getGuildID()==i[
"guildId"]then d=1 end if g.mainData.friendData:checkFriendByUid(j)then e=1 end local k={}k["uid"]=j k["guild_id"]=i[
"guildId"]k["is_npc"]=i["isNpc"]f[h]=k end c["is_same_legion"]=d c["is_friend"]=e c["members"]=f end a._my_team_data=c
end function getMyTeamData(a)return a._my_team_data end _B(_M,"setCopyId",553)function regScUpdateUser(a)local b=
function(b)a:receiveFightData(b)end g.network:regPushCallback(g.netConst.CS_AWAKECOPY_PUSH_FIGHT_RESULT,b)local c=
function(b)a:handlerFightError(b)end g.network:regPushCallback(g.netConst.CS_AWAKECOPY_PUSH_FIGHT_ERROR,c)local d=
function(b)a:handlerMultiError(b)end g.network:regPushCallback(g.netConst.CS_AWAKECOPY_PUSH_MULTI_ERROR,d)end function
receiveFightData(a,b)a:clearAllInfo()local c=b["members"]a:setMyTeamData(c)a:initTeamInfo(a._copy_id,a._round,c)local d=
g.databaseManager.awakeCopyReader:getRowById(a._copy_id)local e=d["team_id"]a:initTeamInfo(a._copy_id,a._round,e,true)a:
setAttackInfo(a._copy_id,a._round,b["battleRecord"])a:setFightEndData(a._copy_id,a._round,b)sendNotification(g.noteConst
.NOTE_AWAKECOPY_START_FIGHT)end function getNeedTeamInfoByData(a,b)local c={}local d={}for e,f in pairs(b)do local h=
tonumber(e)local i={}local j=f["uid"]i["uid"]=j i["uname"]=f["uname"]i["utid"]=f["utid"]i["pid"]=f["pid"]i["dress_id"]=f
["dressId"]i["guild_id"]=f["guildId"]i["fight_force"]=f["fightForce"]i["vip"]=f["vip"]or 1 i["level"]=f["level"]i[
"avatar_id"]=f["avatar_id"]or 0 i["rank"]=h local k=g.databaseManager.heroReader:getInfoById(f["utid"])local l=k[
"init_quality"]i["quality"]=l c[j]=i local m={}m["uid"]=j d[h]=m end return c,d end function getDefendTeamInfo(a,b,c)
local d={}local e={}local f=g.databaseManager.awakeCopyReader:getRowById(b)local h=f["team_power"]local i=5 for j,k in
pairs(c)do local l=tonumber(j)local m=g.databaseManager.teamReader:getRowById(k)local n=nil for o,p in pairs(m.monsters)
do if p[2]==i then n=p[1]break end end local q=g.databaseManager.monsterReader:getRowById(n)local r=k local s={}s["uid"]
=r s["uname"]=q["name"]s["utid"]=n s["quality"]=q["init_quality"]or 1 s["dress_id"]=1 s["guild_id"]=0 s["fight_force"]=h
[l]s["vip"]=0 s["level"]=0 s["rank"]=l d[r]=s local t={}t["uid"]=k e[l]=t end return d,e end function initTeamInfo(a,b,c
,d,e)if not b or not c or not d then return end local f=function(a)if not a then return end local b={}for c,d in pairs(a
)do b[c]=d end return b end a:initTeamDataByCity(b)if e then local g,h=a:getDefendTeamInfo(b,d)a._defend_team_info[b][c]
=g a._defend_team_key[b][c]=h else local i,j=a:getNeedTeamInfoByData(d)a._attack_team_info[b][c]=i a._attack_team_key[b]
[c]=j end end function setFightEndData(a,b,c,d)a._fight_end_info={}a._fight_end_info[b]={}local e={}e["is_win"]=d[
"result"]e["is_first_pass"]=d["isFirstPass"]e["reward"]=d["reward"]or{}e["first_reward"]=d["first_reward"]or{}e[
"cost_attack_num"]=d["cost_reward_num"]or 0 e["cost_assit_num"]=d["cost_help_num"]or 0 local f={}local h={}for i,j in
pairs(e["reward"])do if j[1]==g.priceTypeConst.ITEM then table.insert(f,j)else table.insert(h,j)end end e["items"]=f e[
"resources"]=h a._fight_end_info[b][c]=e g.rewardManager:addRewardsByFixTb(e["reward"],false)g.rewardManager:
addRewardsByFixTb(e["first_reward"],false)if d["result"]then g.mainData.awakeCopyData:successPassCopy(b,d[
"cost_reward_num"],d["cost_help_num"])end end function handlerFightError(a,b)sendNotification(g.noteConst.
NOTE_AWAKECOPY_FIGHT_ERROR)g.alertSuspend:showAlert(lang("translate_924"))end function handlerMultiError(a,b)
sendNotification(g.noteConst.NOTE_AWAKECOPY_MULTI_ERROR,b)end end)_R("game/gamedata/AwakeCopyTeamData",function(...)
module(...,_SC"BindableData",_PS)AwakeCopyConst=_RC"AwakeCopyConst"_team_index_data=nil _team_sort_data=nil
_team_show_index=nil _my_team_id=nil _my_invite_data=nil _show_main_btn=nil _B(_M,"methodName",2,"methodArgs",37)
function toString(a)return"AwakeCopyTeamData"end _B(_M,"ctor",1021,"fixedTimeRefreshData",2)function regScUpdateUser(a)
local b=function(b)a:updateTeamData(b)end g.network:regPushCallback(g.netConst.CS_AWAKECOPY_TEAM_UPDATE,b)local c=
function(b)a:updateMyInviteData(b)end g.network:regPushCallback(g.netConst.CS_AWAKECOPY_PUSH_BEEN_INVITED,c)end function
parseData(a,b)a:push2FixedTimeRefreshData()end _B(_M,"getOpenSwitchEnums",37)function sortTeamFunc(a,b)if a[
"is_same_legion"]==b["is_same_legion"]then if a["is_friend"]==b["is_friend"]then return a["team_fight_force"]>b[
"team_fight_force"]else return a["is_friend"]>b["is_friend"]end else return a["is_same_legion"]>b["is_same_legion"]end
end function initTeamNeedData(a,b)if not b or not b["teamId"]then return end if not b["leader"]or b["leader"]<=0 then
return end local c=nil local d={}local e=b["teamId"]c=b["copyId"]d["team_id"]=e d["leader_uid"]=b["leader"]d[
"create_time"]=b["createTime"]d["is_closed"]=b["onlyInvite"]d["is_multi"]=b["isMulti"]local f=0 local h=0 local i=false
local j=0 local k=0 local l={}for m,n in pairs(b["members"])do local o=tonumber(n["pos"])local p=n["uid"]local q={}q[
"uid"]=p q["uname"]=n["uname"]q["utid"]=n["utid"]q["dress_id"]=n["dressId"]q["guild_id"]=n["guildId"]q["guild_name"]=n[
"guildName"]q["fight_force"]=n["fightForce"]q["vip"]=n["vip"]q["level"]=n["level"]q["is_npc"]=n["isNpc"]q["avatar_id"]=n
["avatarId"]local r=false if n["status"]==AwakeCopyConst.TEAM_STATUS_READY then r=true end q["is_ready"]=r if string.
len(q["guild_name"])<=0 then q["guild_name"]=lang("ui_2017")end local s=g.databaseManager.heroReader:getInfoById(n[
"utid"])local t=s["init_quality"]q["quality"]=t if g.mainData.legionData:getGuildID()==n["guildId"]then f=1 end if g.
mainData.friendData:checkFriendByUid(p)then h=1 end if p==g.mainData.userdata.uid then i=true end l[o]=q j=j+1 k=k+
tonumber(n["fightForce"])end d["member_num"]=j d["team_fight_force"]=k d["is_same_legion"]=f d["is_friend"]=h d[
"members"]=l if i then a._my_team_id=e end return d end function checkCurTeamIsOen(a,b)if b and b["team_id"]then return
not b["is_closed"]end end function initTeamDataById(a,b)a._team_sort_data={}if not b then return end local c={}for d,e
in pairs(b)do local f=a:initTeamNeedData(e)if f then table.insert(c,f)end end table.sort(c,a.sortTeamFunc)a.
_team_sort_data=c a:initIndexTeamData()end function initIndexTeamData(a)a._team_index_data={}a._team_show_index={}if a.
_team_sort_data then local b={}local c=1 for d,e in ipairs(a._team_sort_data)do local f=e["team_id"]b[f]=d if a:
checkCurTeamIsOen(e)then a._team_show_index[f]=c c=c+1 end end a._team_index_data=b end end function updateTeamData(a,b)
if not b then return end local c=b[1]local d=b[2]if not a._team_sort_data then a._team_sort_data={}end if not a.
_team_index_data then a._team_index_data={}end local e={}local f=nil local h={[AwakeCopyConst.UP_TEAM_ADD]=function()
local d=b[3]local f=a:initTeamNeedData(d)if f then table.insert(a._team_sort_data,f)table.sort(a._team_sort_data,a.
sortTeamFunc)a:initIndexTeamData()if a._my_team_id and a._my_team_id==c then e["team_id"]=c end if a:checkCurTeamIsOen(f
)then e["need_reset"]=true e["team_id"]=c end end end,[AwakeCopyConst.UP_TEAM_DISMISS]=function()if a._team_sort_data
and a._team_index_data then local d=a._team_index_data[c]local g=b[3]local h=false local i=g[2]if i==1 then h=true else
if a._my_team_id then if a._my_team_id~=c then h=true end else h=true end end if d and h then local j=a._team_show_index
[c]table.remove(a._team_sort_data,d)a:initIndexTeamData()if a._my_team_id==c then a._my_team_id=nil e["team_id"]=c end
if j then e["is_remove"]=true e["index"]=j e["team_id"]=c end end if i==2 and not h then f={}f["team_id"]=c end end end,
[AwakeCopyConst.UP_TEAM_JOIN]=function()local c=b[3]if c and c["teamId"]then local d=c["teamId"]local f=a.
_team_index_data[d]if f and a._team_sort_data[f]then local h=a._team_sort_data[f]local i=tonumber(c["pos"])local j=
tonumber(c["fightForce"])local k=c["uid"]local l={}l["uid"]=k l["uname"]=c["uname"]l["utid"]=c["utid"]l["dress_id"]=c[
"dressId"]l["guild_id"]=c["guildId"]l["guild_name"]=c["guildName"]l["fight_force"]=j l["vip"]=c["vip"]l["level"]=c[
"level"]l["is_npc"]=c["isNpc"]l["avatar_id"]=c["avatarId"]local m=false if c["status"]==AwakeCopyConst.TEAM_STATUS_READY
then m=true end l["is_ready"]=m if string.len(l["guild_name"])<=0 then l["guild_name"]=lang("ui_2017")end local n=g.
databaseManager.heroReader:getInfoById(c["utid"])local o=n["init_quality"]l["quality"]=o h["members"][i]=l h[
"team_fight_force"]=h["team_fight_force"]+j h["member_num"]=h["member_num"]+1 if h["is_same_legion"]<=0 then if g.
mainData.legionData:getGuildID()==c["guildId"]then h["is_same_legion"]=1 end end if h["is_friend"]<=0 then if g.mainData
.friendData:checkFriendByUid(k)then h["is_friend"]=1 end end table.sort(a._team_sort_data,a.sortTeamFunc)a:
initIndexTeamData()if not a._my_team_id then if k==g.mainData.userdata.uid then a._my_team_id=d e["team_id"]=d end
elseif a._my_team_id==d then e["team_id"]=d end if a:checkCurTeamIsOen(h)then e["need_reset"]=true e["team_id"]=d end
end end end,[AwakeCopyConst.UP_TEAM_QUIT]=function()local c=b[1]local d=b[3]if d and a._team_index_data[d]then local f=a
._team_index_data[d]if a._team_sort_data[f]then local h=a._team_sort_data[f]local i=h["members"]local j=nil local k=0
local l={}local m=false local n=false for o,p in pairs(i)do if p["uid"]~=c then l[o]=p m=m or(p["guild_id"]==g.mainData.
legionData:getGuildID())n=n or g.mainData.friendData:checkFriendByUid(p["uid"])else k=p["fight_force"]end end h[
"members"]=l h["team_fight_force"]=h["team_fight_force"]-k h["member_num"]=h["member_num"]-1 h["is_same_legion"]=0 if m
then h["is_same_legion"]=1 end h["is_friend"]=0 if n then h["is_friend"]=1 end table.sort(a._team_sort_data,a.
sortTeamFunc)a:initIndexTeamData()if a._my_team_id then if c==g.mainData.userdata.uid then a._my_team_id=nil end e[
"team_id"]=d e["is_kick"]=true end if a:checkCurTeamIsOen(h)then e["need_reset"]=true e["team_id"]=d e["is_kick"]=true
end end end end,[AwakeCopyConst.UP_TEAM_ADJUST]=function()local c=b[1]local d=b[3]if a._team_index_data[c]then local f=a
._team_index_data[c]local g=a._team_sort_data[f]if g then local h=d["sourceIndex"]+1 local i=d["targetIndex"]+1 local j=
g["members"]local k={}for l,m in pairs(j)do if l~=h and l~=i then k[l]=m end end k[h]=j[i]k[i]=j[h]g["members"]=k end if
a._my_team_id and a._my_team_id==c then e["team_id"]=c end if a:checkCurTeamIsOen(g)then local n=a._team_show_index[c]e[
"index"]=n e["team_id"]=c end end end,[AwakeCopyConst.UP_TEAM_LEADER]=function()local c=b[1]local d=b[3]if a.
_team_index_data[c]then local f=a._team_index_data[c]local g=a._team_sort_data[f]if g then g["leader_uid"]=d end if a.
_my_team_id and a._my_team_id==c then e["team_id"]=c end local h=g["members"]for i,j in pairs(h)do if j["uid"]==d then j
["is_ready"]=true end end if a:checkCurTeamIsOen(g)then local k=a._team_show_index[c]e["index"]=k e["team_id"]=c end end
end,[AwakeCopyConst.UP_TEAM_UNREADY]=function()if a._team_index_data[c]then local b=a._team_index_data[c]local d=a.
_team_sort_data[b]if d then local f=d["leader_uid"]local g=d["members"]for h,i in pairs(g)do if f~=i["uid"]and not i[
"is_npc"]then i["is_ready"]=false end end end if a._my_team_id and a._my_team_id==c then e["team_id"]=c end end end,[
AwakeCopyConst.UP_TEAM_READY]=function()local c=b[1]local d=b[3]if a._team_index_data[d]then local f=a._team_index_data[
d]local g=a._team_sort_data[f]if g then local h=g["members"]for i,j in pairs(h)do if c==j["uid"]then j["is_ready"]=true
end end if a._my_team_id and a._my_team_id==d then e["team_id"]=d end end end end,[AwakeCopyConst.UP_TEAM_ROOM]=function
()local c=b[1]local d=b[3]if a._team_index_data[c]then local f=a._team_index_data[c]local g=a._team_sort_data[f]if g
then local h=g["is_closed"]g["is_closed"]=d if d then if not h then local i=a._team_show_index[c]e["is_remove"]=true e[
"index"]=i e["team_id"]=c end else if h then a:initIndexTeamData()e["need_reset"]=true e["team_id"]=c end end e[
"room_state"]=true end end end,[AwakeCopyConst.UP_TEAM_MULTI]=function()local c=b[1]local d=b[3]local f=a:getMyTeamId()
if a._team_index_data[f]then local g=a._team_index_data[f]local h=a._team_sort_data[g]if h and h["leader_uid"]==c then h
["is_multi"]=d e["multi_state"]=true e["team_id"]=f end end end}local i=h[d]if i then i()sendNotification(g.noteConst.
NOTE_AWAKECOPY_TEAM_CHANGE,e)end end function getTeamSortData(a)return a._team_sort_data end function
getShowTeamSortData(a)local b={}for c,d in ipairs(a._team_sort_data)do if a:checkCurTeamIsOen(d)then table.insert(b,d)
end end return b end function getMyTeamId(a)return a._my_team_id end function getTeamDataByTeamId(a,b)if a.
_team_index_data and a._team_index_data[b]then local c=a._team_index_data[b]if a._team_sort_data and a._team_sort_data[c
]then return a._team_sort_data[c]end end end function sortInviteFunc(a,b)local c=a["time"]local d=b["time"]return c>d
end function initInviteTeamData(a)a._invite_team_data={}for b,c in pairs(a._my_invite_data)do local d=c["team_id"]a.
_invite_team_data[d]=b end end function updateMyInviteData(a,b)if not a._my_invite_data then a._my_invite_data={}end if
not a._invite_team_data then a._invite_team_data={}end local c=b["teamId"]local d={}d["time"]=b["time"]d["copy_id"]=b[
"stronghId"]d["team_id"]=b["teamId"]d["member_num"]=b["memberCount"]d["inviter"]=b["inviter"]d["utid"]=b["utid"]d[
"fight_force"]=b["fightForce"]d["dress_id"]=b["dressId"]d["guild_name"]=b["guildName"]d["avatar_id"]=b["avatar_id"]local
e=g.databaseManager.heroReader:getInfoById(d["utid"])local f=e["init_quality"]d["quality"]=f local h=false if a.
_invite_team_data[c]then h=true end local i={}local j=#a._my_invite_data if j>0 then if h then local k=a.
_invite_team_data[c]a._my_invite_data[k]=d table.sort(a._my_invite_data,a.sortInviteFunc)a:initInviteTeamData()i[
"need_reset"]=true else local l=a._my_invite_data[j]local m=false if d["time"]>l["time"]then m=true end table.insert(a.
_my_invite_data,d)if m then table.sort(a._my_invite_data,a.sortInviteFunc)i["need_reset"]=true a:initInviteTeamData()
else local n=#a._my_invite_data i["is_add"]=true i["index"]=n a._invite_team_data[c]=n end end else a._invite_team_data[
c]=1 table.insert(a._my_invite_data,d)i["is_add"]=true i["index"]=#a._my_invite_data end a._show_main_btn=true
sendNotification(g.noteConst.NOTE_AWAKECOPY_INVITE_CHANGE,i)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=
g.menuConst.MAIN_TIPS_MENU_JUNTUANSHILIAN})end function removeInviteDataByIndex(a,b)if a._my_invite_data and a.
_my_invite_data[b]then table.remove(a._my_invite_data,b)local c={}c["is_remove"]=true c["index"]=b sendNotification(g.
noteConst.NOTE_AWAKECOPY_INVITE_CHANGE,c)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_JUNTUANSHILIAN})end end function getMyInviteData(a)return a._my_invite_data end function
checkHaveInvited(a)if a._my_invite_data then if#a._my_invite_data>0 then return true end end end function
getRewardAddPercent(a,b)if not b then return 0 end local c=g.databaseManager.awakeCopyConfigReader:getCopyConfig()local
d=c["clan_oneself"]local e=c["friend_add"]local f=c["clan_add"]local h=math.max(e,f)local i=0 local j=b["members"]for k,
l in pairs(j)do local m=l["uid"]if l["is_npc"]then if m~=g.mainData.userdata.uid then i=i+d end else if m~=g.mainData.
userdata.uid then local n=false local o=false if g.mainData.userdata.uid~=l["uid"]then if g.mainData.legionData:
getGuildID()==l["guild_id"]then n=true end if g.mainData.friendData:checkFriendByUid(l["uid"])then o=true end end local
p=0 if n and o then p=h elseif n then p=f elseif o then p=e else p=d end i=p+i end end end return i end function
setShowMainBtn(a,b)a._show_main_btn=b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_JUNTUANSHILIAN})end function getShowMainBtn(a)return a._show_main_btn end function clearData(a)a.
_team_sort_data=nil a._team_index_data=nil a._my_team_id=nil a._my_invite_data=nil end end)_R(
"game/gamedata/BabelTowerBagData",function(...)module(...,_SC"BindableData",_PS)BabelTowerItem=_RM
"babelTower.item.BabelTowerItem"bagBabelItemMap=nil _B(_M,"ctor",950,"getOpenSwitchEnums",37)function methodName(a)
return"babeltowerBag.getInfo"end function toString(a)return"BabelTowerBagData"end function parseData(a,b)a.
bagBabelItemMap={}if type(b)~="table"then return end for c,d in pairs(b)do c=tonumber(c)if d>0 then local e=
BabelTowerItem:new()e:initData(c,d)a.bagBabelItemMap[c]=e else a.bagBabelItemMap[c]=nil end end if a._isReg==nil then a:
regPushback()a._isReg=true end end _B(_M,"checkRedPoint",2)function getNumByTempId(a,b)local c=a.bagBabelItemMap[b]if c
then return c.num else return 0 end end function regPushback(a)g.network:regPushCallback("re.babeltower.updatebag",
function(b,c)a:onPushReceiveData(b,c)end,{})end function onPushReceiveData(a,b,c)for d,e in pairs(b)do d=tonumber(d)if e
>0 then local f=BabelTowerItem:new()f:initData(d,e)a.bagBabelItemMap[d]=f else a.bagBabelItemMap[d]=nil end end
sendNotification(g.noteConst.BABEL_TOWER_BAG_DATA_CHANGE)end end)_R("game/gamedata/BabelTowerData",function(...)module(
...,_SC"BindableData",_PS)BabelTowerNpcItem=_RM"babelTower.main.item.BabelTowerNpcItem"BabelTowerBuffItem=_RM
"babelTower.main.item.BabelTowerBuffItem"BabelTowerScoreItem=_RM"babelTower.main.item.BabelTowerScoreItem"
BabelTowerLayerItem=_RM"babelTower.main.item.BabelTowerLayerItem"layer=nil attack_num=nil buy_attack_num=nil
layer_npc_data=nil buff_map=nil unused_buy_num=nil lastMaxFloor=nil _sweepShopInfo=nil isHasSweep=false isSweep=nil function ctor(a)super.ctor(a)a.layer=1 a.attack_num=0 a.buy_attack_num=0 a.unused_buy_num=0 a.score=0 a.lastMaxFloor=0 a.layer_npc_data={}a.buff_map={}end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_123}end function methodName(a)return
"babeltower.getInfo"end function toString(a)return"BabelTowerData"end function isOpen(a)return a.open end function
parseData(a,b)if type(b)~="table"or b["not_open"]or type(b["floorInfo"])~="table"then a.open=false return end a.end_time
=b["end_time"]a.open=true a.layer=b["floor"]a.attack_num=b["attack_num"]a.buy_attack_num=b["buy_attack_num"]a.
unused_buy_num=b["unused_buy_num"]a.help_num=b["help_num"]a.score=b["score"]or 0 a.pass_tag=b["pass_tag"]a.idx=b["idx"]a
.layer_buff_id=b["floorInfo"]["addBuff"]a.lastMaxFloor=b["last_max_floor"]or 0 a.isSweep=1 a.is_over=b["is_over"]or 0 a:
createScoreInfo(b["va_score_reward"])a:createLayerInfo(b["va_floor_reward"])a.layer_npc_data={}for c,d in pairs(b[
"floorInfo"]["npcInfo"])do local e=BabelTowerNpcItem:new()e:initData(tonumber(c),d,a.layer)table.insert(a.layer_npc_data
,e)end a:clearAllBuff()for f,g in pairs(b["va_buff"])do if"gift"==f then a.buff_map["gift"]={}for h,i in pairs(g)do
local j=tonumber(h)a.buff_map["gift"][j]={}for k,l in pairs(i)do local m=tonumber(k)a.buff_map["gift"][j][m]={}for n,o
in pairs(l)do local p=tonumber(n)local q=BabelTowerBuffItem:new()q:initData(p,o)a.buff_map["gift"][j][m][p]=q end end
end elseif"attr"==f then a.buff_map["attr"]={}for r,s in pairs(g)do for t,u in pairs(s)do local v=tonumber(t)local w=
BabelTowerBuffItem:new()w:initData(v,u)table.insert(a.buff_map["attr"],w)end end end end for x,y in ipairs(b[
"va_passed_idx"])do for z,A in ipairs(a.layer_npc_data)do if A.index==y then A:setPass(true)end end end if a._isNotTag
then a:push2FixedTimeRefreshData()a._isNotTag=true end end function resetNpcState(a)for b,c in ipairs(a.layer_npc_data)
do c:setPass(false)end end function checkInAct(a)local b=g.timeManager:getServerTime()return b-a.end_time<0 end function
fixedTimeRefreshData(a)a.attack_num=0 a.buy_attack_num=0 a:checkRedPoint()end function createScoreInfo(a,b)a.score_map={
}local c=g.databaseManager.babelTowerScoreReader for d,e in ipairs(c:getAllIds())do local f=BabelTowerScoreItem:new()f:
initData(e)a.score_map[f.dbItem.integral]=f end for h,i in pairs(b)do local si=a.score_map[tonumber(h)]if si then si:setState(true)end end end
function createLayerInfo(a,b)a.layer_reward_map={}local c=g.databaseManager.babelTowerConfigReader for d,e in ipairs(c:
getAllIds())do local f=BabelTowerLayerItem:new()f:initData(e)a.layer_reward_map[e]=f end for h,i in pairs(b)do local li=a.layer_reward_map[tonumber(h)]if li then li:setState(true)end end end function updateNpcData(a,b)if a.layer_buff_id>0 then local c=
BabelTowerBuffItem:new()c:initDataById(a.layer_buff_id)a:updateBuff(c)sendNotification(g.noteConst.
NOTE_BABEL_TOWER_ADD_BUFF,c)end a:addScore(a:getCurrentScore())a.layer=g.mainData.babelTowerData.layer+1 if not b[
"npcInfo"]then return end a.layer_buff_id=b["addBuff"]a.layer_npc_data={}for d,e in pairs(b["npcInfo"])do local f=
BabelTowerNpcItem:new()f:initData(tonumber(d),e,a.layer)table.insert(a.layer_npc_data,f)end end function
getCurrentScore(a)local b=g.databaseManager.babelTowerConfigReader:getRowById(a.layer)return b["integral"]end function
addScore(a,b)a.score=a.score+b a:checkRedPoint()sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT)end _B(_M
,"getScore",95)function getCanAttackTimes(a)if a.open then local b=g.databaseManager.currentConfigReader:
getBabelTowerNum()return b-a.attack_num+a.unused_buy_num end return 0 end function addAttackTimes(a,b)local c=g.
databaseManager.currentConfigReader:getBabelTowerNum()if a.attack_num==c then a.unused_buy_num=a.unused_buy_num-b else a
.attack_num=a.attack_num+b end a:checkRedPoint()sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT)end
function addBuyAttackNum(a,b)a.buy_attack_num=a.buy_attack_num+b a.unused_buy_num=a.unused_buy_num+b a:checkRedPoint()
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT)end function clearAllBuff(a)a.buff_map={}a.buff_map[
"gift"]={}a.buff_map["attr"]={}a:resetNpcState()end function updateBuff(a,b)if b.dbItem.type==0 then a:updateAttrBuff(b)
else a:updateGiftBuff(b)end end function updateGiftBuff(a,b)local c=b.dbItem.type local d if a.buff_map["gift"]and a.
buff_map["gift"][b.dbItem.type]and a.buff_map["gift"][b.dbItem.type][b.dbItem.target]then d=a.buff_map["gift"][b.dbItem.
type][b.dbItem.target][b.id]end if d then a:changeGiftBuff(d,b)else a:addGiftBuff(b)end end function changeGiftBuff(a,b,
c)if c.num>b.num then b=c end end function addGiftBuff(a,b)local c=b.dbItem.type local d=b.dbItem.target a.buff_map[
"gift"][c]={}a.buff_map["gift"][c][d]={}a.buff_map["gift"][c][d][b.id]=b end function updateAttrBuff(a,b)table.insert(a.
buff_map["attr"],b)end function updateBuffNum(a)local b=a.buff_map["attr"]for c=#b,1,-1 do local d=b[c]d.num=d.num-1 if
d.num==0 then d=nil table.remove(b,c)end end for e,f in pairs(a.buff_map["gift"])do for g,h in pairs(f)do for i,j in
pairs(h)do j.num=j.num-1 if j.num==0 then j=nil a.buff_map["gift"][e][g][i]=nil end end end end end function
getFightCleanBuff(a,b)for c,d in ipairs(b)do local e=a:getFightBuffById(d)if e then return e end end end function
getFightBuffById(a,b)local c=BabelTowerBuffItem:new()c:initDataById(b)if a.buff_map["gift"][c.dbItem.type]and a.buff_map
["gift"][c.dbItem.type][c.dbItem.target]then return a.buff_map["gift"][c.dbItem.type][c.dbItem.target][c.dbItem.id]end
end function changeFightBuffById(a,b)local c=BabelTowerBuffItem:new()c:initDataById(b)if a.buff_map["gift"][c.dbItem.
type]and a.buff_map["gift"][c.dbItem.type][c.dbItem.target]then local d,e=next(a.buff_map["gift"][c.dbItem.type][c.
dbItem.target])if e then if e.num<c.num then return true else return false end else return true end else return true end
end function removeFightBuffById(a,b)local c=BabelTowerBuffItem:new()c:initDataById(b)if a.buff_map["gift"][c.dbItem.
type]and a.buff_map["gift"][c.dbItem.type][c.dbItem.target]then a.buff_map["gift"][c.dbItem.type][c.dbItem.target][c.
dbItem.id]=nil end return c end function checkRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key
=g.menuConst.MAIN_TIPS_MENU_BABLE_TOWER,isShow=a:getRedPointState(),isAct=true})end function checkIsMaxLayer(a)return a.
layer>=a:getAllLayerNum()and a.pass_tag==1 end _B(_M,"getAllLayerNum",1586)function getRedPointState(a)if a.open then if
(not a:checkIsMaxLayer())and a:getCanAttackTimes()>0 then return true end if a:checkScoreRedPoint()then return true end
end return false end function checkScoreRedPoint(a)if a:checkCanGainAllByType(1)then return true end if a:
checkCanGainAllByType(2)then return true end return false end function checkCanGainAllByType(a,b)if b==1 then for c,d in
pairs(a.layer_reward_map)do if a:checkCanGain(d.id)and d.state==false then return true end end elseif b==2 then local e=
a.layer for f,g in pairs(a.score_map)do if a:checkCanGain(g.dbItem.integral)and g.state==false then return true end end
end return false end function checkCanGain(a,b)local c=a.layer local d=a.pass_tag if c>b then return true elseif c==b
then return d==1 else return false end end function getSweepFloor(a)local b=g.databaseManager.currentConfigReader:
getDbByKey("babel_tower_sweep_recoup")or 0 b=a.lastMaxFloor-b return b end function initSweepShopData(a,b)b=b or{}a.
_sweepShopInfo={}for c,d in pairs(b)do local e={}e.id=tonumber(c)e.canBuyNum=d e.record=g.databaseManager.
babelTowerItemReader:getRowById(c)e.hasNum=g.mainData.babelTowerBagData:getNumByTempId(e.id)a._sweepShopInfo[e.id]=e end
end function buySweepGoodsSuccess(a,b)for c,d in pairs(b)do local e=a._sweepShopInfo[c].canBuyNum e=e-d a._sweepShopInfo
[c].canBuyNum=e end end function getSweepShopInfo(a,b)if a._sweepShopInfo==nil then return end local c={}for d,e in
pairs(a._sweepShopInfo)do if e.record.sort==b then e.hasNum=g.mainData.babelTowerBagData:getNumByTempId(e.id)table.
insert(c,e)end end return c end function getSweepNpcItem(a)if a._sweepNpcItem then return a._sweepNpcItem end local b={[
"type"]=3,["npc"]=211,["isWeepShop"]=true}a._sweepNpcItem=BabelTowerNpcItem:new()a._sweepNpcItem:initData(2,b,a.layer)
return a._sweepNpcItem end end)_R("game/gamedata/BagData",function(...)module(...,_SC"BindableData",_PS)BagConsts=_RM
"bag.BagConst.BagConsts"CheckDecomposeRedPointManager=_RM
"decompose.checkDecomposeRedPointManager.CheckDecomposeRedPointManager"bagItemGridStart=nil bagItemMaxNum=nil bagItemMap
=nil bagArmGridStart=nil bagArmMaxNum=nil bagArmGridOpenTimes=nil bagArmMap=nil bagTreasureGridStart=nil
bagTreasureMaxNum=nil bagTreasureGridOpenTimes=nil bagTreasureMap=nil bagFragmentGridStart=nil bagFragmentMaxNum=nil
bagFragmentMap=nil bagAwakeGridStart=nil bagAwakeMaxNum=nil bagAwakeMap=nil bagAwakeGridOpenTimes=nil
bagAwakeFragmentGridStart=nil bagAwakeFragmentMaxNum=nil bagAwakeFragmentMap=nil bagPetGridStart=nil bagPetMaxNum=nil
bagPetMap=nil bagPetGridOpenTimes=nil bagPetFragmentGridStart=nil bagPetFragmentMaxNum=nil bagPetFragmentMap=nil
bagSpiritGridStart=nil bagSpiritMaxNum=nil bagSpiritMap=nil bagSpiritGridOpenTimes=nil bagTreasureFragmentGridStart=nil
bagTreasureFragmentMaxNum=nil bagTreasureFragmentMap=nil bagGodGridStart=nil bagGodMaxNum=nil bagGodMap=nil
bagGodGridOpenTimes=nil bagGodFragmentGridStart=nil bagGodFragmentMaxNum=nil bagGodFragmentMap=nil bagYanWuMap=nil
bagYanWuGridStart=nil bagYanWuMaxNum=nil bagYanWuFragmentMap=nil bagYanWuFragmentGridStart=nil bagYanWuFragmentMaxNum=
nil bagYanWuSoulMap=nil bagYanWuSoulGridStart=nil bagYanWuSoulMaxNum=nil bagYanWuSoulGridOpenTimes=nil
bagYanWuGridOpenTimes=nil bagGodAnimalGridStart=nil bagGodAnimalMaxNum=nil bagGodAnimalMap=nil bagGodAnimalGridOpenTimes
=nil bagTopAnimalGridOpenTimes=nil bagGodAnimalFragmentGridStart=nil bagGodAnimalFragmentMaxNum=nil
bagGodAnimalFragmentMap=nil bagHeroLegendMap=nil bagHeroLegendGridStart=nil bagHeroLegendFragmentMap=nil
bagHeroLegendFragmentGridStart=nil bagBrochureMap=nil bagBrochureGridStart=nil bagBrochureFragmentMap=nil
bagBrochureFragmentGridStart=nil bagHalidomFragmentMap=nil bagHalidomFragmentGridStart=nil bagGemMap=nil bagGemGridStart
=nil bagGemGridOpenTimes=nil bagGemMaxNum=nil bagBingFuFragmentMap=nil bagBingFuFragmentGridStart=nil
bagSoulSkillGridStart=nil bagCounsellorMap=nil bagCounsellorFragmentMap=nil bagCounsellorArmMap=nil
bagCounsellorArmFragmentMap=nil bagSoulStoneMap=nil bagSoulStoneFragmentMap=nil bagPloyFragmentMap=nil bagSoulGridStart=
nil bagSoulMaxNum=nil bagSoulMap=nil bagItemsData=nil tempNums=nil bagItemTbRemove=nil bagItemTbAdd=nil bagItemNumChange
=nil bagChange=nil lastTime=nil isNewTb=nil function _ensureEmptyBagMaps(a)a.daily_use=a.daily_use or{}a.bagItemMap=a.
bagItemMap or{}a.bagArmMap=a.bagArmMap or{}a.bagSoulMap=a.bagSoulMap or{}a.bagFragmentMap=a.bagFragmentMap or{}a.
bagTreasureMap=a.bagTreasureMap or{}a.bagAwakeMap=a.bagAwakeMap or{}a.bagAwakeFragmentMap=a.bagAwakeFragmentMap or{}a.
bagTreasureFragmentMap=a.bagTreasureFragmentMap or{}a.bagSpiritMap=a.bagSpiritMap or{}a.bagYanWuMap=a.bagYanWuMap or{}a.
bagYanWuFragmentMap=a.bagYanWuFragmentMap or{}a.bagYanWuSoulMap=a.bagYanWuSoulMap or{}a.bagPetMap=a.bagPetMap or{}a.
bagPetFragmentMap=a.bagPetFragmentMap or{}a.bagGodMap=a.bagGodMap or{}a.bagGodFragmentMap=a.bagGodFragmentMap or{}a.
bagGodAnimalMap=a.bagGodAnimalMap or{}a.bagGodAnimalFragmentMap=a.bagGodAnimalFragmentMap or{}a.bagTopAnimalMap=a.
bagTopAnimalMap or{}a.bagTopAnimalFragmentMap=a.bagTopAnimalFragmentMap or{}a.bagHeroLegendMap=a.bagHeroLegendMap or{}a.
bagHeroLegendFragmentMap=a.bagHeroLegendFragmentMap or{}a.bagBrochureMap=a.bagBrochureMap or{}a.bagBrochureFragmentMap=a
.bagBrochureFragmentMap or{}a.bagHalidomFragmentMap=a.bagHalidomFragmentMap or{}a.bagGemMap=a.bagGemMap or{}a.
bagBingFuFragmentMap=a.bagBingFuFragmentMap or{}a.bagSoulSkillMap=a.bagSoulSkillMap or{}a.bagStatueFragmentMap=a.
bagStatueFragmentMap or{}a.bagBingShuFragmentMap=a.bagBingShuFragmentMap or{}a.bagJobSkillFragmentMap=a.
bagJobSkillFragmentMap or{}a.bagCounsellorMap=a.bagCounsellorMap or{}a.bagCounsellorFragmentMap=a.
bagCounsellorFragmentMap or{}a.bagCounsellorArmMap=a.bagCounsellorArmMap or{}a.bagCounsellorArmFragmentMap=a.
bagCounsellorArmFragmentMap or{}a.bagSoulStoneMap=a.bagSoulStoneMap or{}a.bagSoulStoneFragmentMap=a.
bagSoulStoneFragmentMap or{}a.bagGreatSealFragmentMap=a.bagGreatSealFragmentMap or{}a.bagSoulJadeMap=a.bagSoulJadeMap or
{}a.bagSoulJadeFragmentMap=a.bagSoulJadeFragmentMap or{}a.bagPloyFragmentMap=a.bagPloyFragmentMap or{}a.bagItemsData=a.
bagItemsData or{}a.tempNums=a.tempNums or{}a.isNewTb=a.isNewTb or{}end function ctor(a,...)if super and super.ctor then
super.ctor(a,...)end a:_ensureEmptyBagMaps()end function methodName(a)return g.netConst.CS_GET_BAG_DATA;end _B(_M,
"methodArgs",196)function toString(a)return"BagData"end function parseData(a,b)a:_ensureEmptyBagMaps()if type(b)~=
"table"then return end a.daily_use={}for c,d in pairs(type(b.daily_use)=="table"and b.daily_use or{})do a.daily_use[
tonumber(c)]=d end if type(b["gridStart"])~="table"or type(b["gridMaxNum"])~="table"then return end b["gridOpenTimes"]=
type(b["gridOpenTimes"])=="table"and b["gridOpenTimes"]or{}a.bagItemGridStart=tonumber(b["gridStart"][BagConsts.BAG_ITEM
])a.bagItemMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_ITEM])a.bagArmGridStart=tonumber(b["gridStart"][BagConsts.
BAG_ARM])a.bagArmMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_ARM])a.bagTreasureGridStart=tonumber(b["gridStart"][
BagConsts.BAG_TREASURE])a.bagTreasureMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_TREASURE])a.bagFragmentGridStart=
tonumber(b["gridStart"][BagConsts.BAG_FRAGMENT])a.bagFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_FRAGMENT])a.
bagSoulGridStart=tonumber(b["gridStart"][BagConsts.BAG_SOUL_FRAGMENT])a.bagSoulMaxNum=tonumber(b["gridMaxNum"][BagConsts
.BAG_SOUL_FRAGMENT])a.bagAwakeGridStart=tonumber(b["gridStart"][BagConsts.BAG_AWAKE])a.bagAwakeMaxNum=tonumber(b[
"gridMaxNum"][BagConsts.BAG_AWAKE])a.bagAwakeFragmentGridStart=tonumber(b["gridStart"][BagConsts.BAG_AWAKE_FRAGMENT])a.
bagAwakeFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_AWAKE_FRAGMENT])a.bagTreasureFragmentGridStart=tonumber(b[
"gridStart"][BagConsts.BAG_TREASURE_FRAGMENT])a.bagTreasureFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.
BAG_TREASURE_FRAGMENT])a.bagSpiritGridStart=tonumber(b["gridStart"][BagConsts.BAG_SPIRIT])a.bagSpiritMaxNum=tonumber(b[
"gridMaxNum"][BagConsts.BAG_SPIRIT])a.bagArmGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_ARM])a.
bagTreasureGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_TREASURE])a.bagAwakeGridOpenTimes=tonumber(b[
"gridOpenTimes"][BagConsts.BAG_AWAKE])a.bagSpiritGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_SPIRIT])if g.
mainData.userdata.pet_close==false then a.bagPetGridStart=tonumber(b["gridStart"][BagConsts.BAG_PET])or 100001 a.
bagPetMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_PET])or 200 a.bagPetFragmentGridStart=tonumber(b["gridStart"][
BagConsts.BAG_PET_FRAGMENT])or 200001 a.bagPetFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_PET_FRAGMENT])or
10000 a.bagPetGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_PET])or 0 end if g.mainData.userdata.godArm_close
==false then a.bagGodGridStart=tonumber(b["gridStart"][BagConsts.BAG_GOD])or 210001 a.bagGodMaxNum=tonumber(b[
"gridMaxNum"][BagConsts.BAG_GOD])or 200 a.bagGodFragmentGridStart=tonumber(b["gridStart"][BagConsts.BAG_GOD_FRAGMENT])or
220001 a.bagGodFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_GOD_FRAGMENT])or 10000 a.bagGodGridOpenTimes=
tonumber(b["gridOpenTimes"][BagConsts.BAG_GOD])or 0 end if true then a.bagGodAnimalGridStart=tonumber(b["gridStart"][
BagConsts.BAG_GOD_ANIMAL])or 310001 a.bagGodAnimalMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_GOD_ANIMAL])or 200 a.
bagGodAnimalFragmentGridStart=tonumber(b["gridStart"][BagConsts.BAG_GOD_ANIMAL_FRAGMENT])or 320001 a.
bagGodAnimalFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_GOD_ANIMAL_FRAGMENT])or 10000 a.
bagGodAnimalGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_GOD_ANIMAL])or 0 end if g.mainData.userdata.
yanwu_close==false then a.bagYanWuGridStart=tonumber(b["gridStart"][BagConsts.BAG_YANWU])or 580001 a.bagYanWuMaxNum=
tonumber(b["gridMaxNum"][BagConsts.BAG_YANWU])or 200 a.bagYanWuFragmentGridStart=tonumber(b["gridStart"][BagConsts.
BAG_YANWU_FRAGMENT])or 590001 a.bagYanWuFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_YANWU_FRAGMENT])or 10000 a
.bagYanWuGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_YANWU])or 0 end a.bagYanWuSoulGridStart=tonumber(b[
"gridStart"][BagConsts.BAG_YANWU_SOUL])or 600001 a.bagYanWuSoulMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_YANWU_SOUL]
)or 10000 a.bagYanWuSoulGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_YANWU_SOUL])or 0 a.
bagHeroLegendGridStart=tonumber(b["gridStart"][BagConsts.BAG_HERO_LEGEND])or 420001 a.bagHeroLegendFragmentGridStart=
tonumber(b["gridStart"][BagConsts.BAG_HERO_LEGEND_FRAGMENT])or 420001 a.bagBrochureGridStart=tonumber(b["gridStart"][
BagConsts.BAG_BROCHURE])or 510001 a.bagBrochureFragmentGridStart=tonumber(b["gridStart"][BagConsts.BAG_BROCHURE_FRAGMENT
])or 520001 a.bagHalidomFragmentGridStart=tonumber(b["gridStart"][BagConsts.BAG_HALIDOM_FRAGMENT])or 230001 a.
bagGemGridStart=tonumber(b["gridStart"][BagConsts.BAG_GEM])or 240001 a.bagGemGridOpenTimes=tonumber(b["gridOpenTimes"][
BagConsts.BAG_GEM])or 0 a.bagGemMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_GEM])or 10000 a.bagBingFuFragmentGridStart
=tonumber(b["gridStart"][BagConsts.BAG_BINGFU_FRAGMENT])or 530001 a.bagSoulSkillGridStart=tonumber(b["gridStart"][
BagConsts.BAG_SOUL_SKILL])or 540001 a.bagCounsellorArmSoulGridStart=tonumber(b["gridStart"][BagConsts.BAG_COUNSELLOR_ARM
])or 630001 a.bagCounsellorArmMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_COUNSELLOR_ARM])or 10000 a.
bagCounsellorArmGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_COUNSELLOR_ARM])or 0 a.bagSoulStoneSoulGridStart
=tonumber(b["gridStart"][BagConsts.BAG_COUNSELLOR_ARM])or 650001 a.bagTopAnimalGridStart=tonumber(b["gridStart"][
BagConsts.BAG_TOP_ANIMAL])or 710001 a.bagTopAnimalMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_TOP_ANIMAL])or 200 a.
bagTopAnimalFragmentGridStart=tonumber(b["gridStart"][BagConsts.BAG_TOP_ANIMAL_FRAGMENT])or 720001 a.
bagTopAnimalFragmentMaxNum=tonumber(b["gridMaxNum"][BagConsts.BAG_TOP_ANIMAL_FRAGMENT])or 10000 a.
bagTopAnimalGridOpenTimes=tonumber(b["gridOpenTimes"][BagConsts.BAG_TOP_ANIMAL])or 0 a.bagItemMap={}a.bagArmMap={}a.
bagSoulMap={}a.bagFragmentMap={}a.bagTreasureMap={}a.bagAwakeMap={}a.bagAwakeFragmentMap={}a.bagTreasureFragmentMap={}a.
bagSpiritMap={}a.bagYanWuMap={}a.bagYanWuFragmentMap={}a.bagYanWuSoulMap={}a.bagPetMap={}a.bagPetFragmentMap={}a.
bagGodMap={}a.bagGodFragmentMap={}a.bagGodAnimalMap={}a.bagGodAnimalFragmentMap={}a.bagTopAnimalMap={}a.
bagTopAnimalFragmentMap={}a.bagHeroLegendMap={}a.bagHeroLegendFragmentMap={}a.bagBrochureMap={}a.bagBrochureFragmentMap=
{}a.bagHalidomFragmentMap={}a.bagGemMap={}a.bagBingFuFragmentMap={}a.bagSoulSkillMap={}a.bagStatueFragmentMap={}a.
bagBingShuFragmentMap={}a.bagJobSkillFragmentMap={}a.bagCounsellorMap={}a.bagCounsellorFragmentMap={}a.
bagCounsellorArmMap={}a.bagCounsellorArmFragmentMap={}a.bagSoulStoneMap={}a.bagSoulStoneFragmentMap={}a.
bagGreatSealFragmentMap={}a.bagSoulJadeMap={}a.bagSoulJadeFragmentMap={}a.bagPloyFragmentMap={}a.bagItemsData={[
BagConsts.BAG_ITEM]=a.bagItemMap,[BagConsts.BAG_ARM]=a.bagArmMap,[BagConsts.BAG_SOUL_FRAGMENT]=a.bagSoulMap,[BagConsts.
BAG_FRAGMENT]=a.bagFragmentMap,[BagConsts.BAG_TREASURE]=a.bagTreasureMap,[BagConsts.BAG_AWAKE]=a.bagAwakeMap,[BagConsts.
BAG_AWAKE_FRAGMENT]=a.bagAwakeFragmentMap,[BagConsts.BAG_TREASURE_FRAGMENT]=a.bagTreasureFragmentMap,[BagConsts.
BAG_SPIRIT]=a.bagSpiritMap,[BagConsts.BAG_PET]=a.bagPetMap,[BagConsts.BAG_PET_FRAGMENT]=a.bagPetFragmentMap,[BagConsts.
BAG_GOD]=a.bagGodMap,[BagConsts.BAG_GOD_FRAGMENT]=a.bagGodFragmentMap,[BagConsts.BAG_GOD_ANIMAL]=a.bagGodAnimalMap,[
BagConsts.BAG_GOD_ANIMAL_FRAGMENT]=a.bagGodAnimalFragmentMap,[BagConsts.BAG_TOP_ANIMAL]=a.bagTopAnimalMap,[BagConsts.
BAG_TOP_ANIMAL_FRAGMENT]=a.bagTopAnimalFragmentMap,[BagConsts.BAG_HERO_LEGEND]=a.bagHeroLegendMap,[BagConsts.
BAG_HERO_LEGEND_FRAGMENT]=a.bagHeroLegendFragmentMap,[BagConsts.BAG_BROCHURE]=a.bagBrochureMap,[BagConsts.
BAG_BROCHURE_FRAGMENT]=a.bagBrochureFragmentMap,[BagConsts.BAG_HALIDOM_FRAGMENT]=a.bagHalidomFragmentMap,[BagConsts.
BAG_GEM]=a.bagGemMap,[BagConsts.BAG_BINGFU_FRAGMENT]=a.bagBingFuFragmentMap,[BagConsts.BAG_SOUL_SKILL]=a.bagSoulSkillMap
,[BagConsts.BAG_STATUE_FRAGMENT]=a.bagStatueFragmentMap,[BagConsts.BAG_BINGSHU_FRAGMENT]=a.bagBingShuFragmentMap,[
BagConsts.BAG_JOB_SKILL_FRAGMENT]=a.bagJobSkillFragmentMap,[BagConsts.BAG_YANWU]=a.bagYanWuMap,[BagConsts.
BAG_YANWU_FRAGMENT]=a.bagYanWuFragmentMap,[BagConsts.BAG_YANWU_SOUL]=a.bagYanWuSoulMap,[BagConsts.BAG_COUNSELLOR]=a.
bagCounsellorMap,[BagConsts.BAG_COUNSELLOR_FRAGMENT]=a.bagCounsellorFragmentMap,[BagConsts.BAG_COUNSELLOR_ARM]=a.
bagCounsellorArmMap,[BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT]=a.bagCounsellorArmFragmentMap,[BagConsts.BAG_SOUL_STONE]=a.
bagSoulStoneMap,[BagConsts.BAG_SOUL_STONE_FRAGMENT]=a.bagSoulStoneFragmentMap,[BagConsts.BAG_SOUL_JADE]=a.bagSoulJadeMap
,[BagConsts.BAG_SOUL_JADE_FRAGMENT]=a.bagSoulJadeFragmentMap,[BagConsts.BAG_PLOY_FRAGMENT]=a.bagPloyFragmentMap,[
BagConsts.BAG_GREAT_SEAL_FRAGMENT]=a.bagGreatSealFragmentMap,[BagConsts.BAG_WARE_HOUSE or"bag_ware_house"]=a.
bagWareHouseMap or{},}a.tempNums=a.tempNums or{}a:createItemInTb(b[BagConsts.BAG_ITEM],a.bagItemMap)a:createItemInTb(b[
BagConsts.BAG_ARM],a.bagArmMap)a:createItemInTb(b[BagConsts.BAG_TREASURE],a.bagTreasureMap)a:createItemInTb(b[BagConsts.
BAG_FRAGMENT],a.bagFragmentMap)a:createItemInTb(b[BagConsts.BAG_SOUL_FRAGMENT],a.bagSoulMap)a:createItemInTb(b[BagConsts
.BAG_AWAKE],a.bagAwakeMap)a:createItemInTb(b[BagConsts.BAG_AWAKE_FRAGMENT],a.bagAwakeFragmentMap)a:createItemInTb(b[
BagConsts.BAG_TREASURE_FRAGMENT],a.bagTreasureFragmentMap)a:createItemInTb(b[BagConsts.BAG_SPIRIT],a.bagSpiritMap)a:
createItemInTb(b[BagConsts.BAG_PET],a.bagPetMap)a:createItemInTb(b[BagConsts.BAG_PET_FRAGMENT],a.bagPetFragmentMap)a:
createItemInTb(b[BagConsts.BAG_GOD],a.bagGodMap)a:createItemInTb(b[BagConsts.BAG_GOD_FRAGMENT],a.bagGodFragmentMap)a:
createItemInTb(b[BagConsts.BAG_GOD_ANIMAL],a.bagGodAnimalMap)a:createItemInTb(b[BagConsts.BAG_GOD_ANIMAL_FRAGMENT],a.
bagGodAnimalFragmentMap)a:createItemInTb(b[BagConsts.BAG_TOP_ANIMAL],a.bagTopAnimalMap)a:createItemInTb(b[BagConsts.
BAG_TOP_ANIMAL_FRAGMENT],a.bagTopAnimalFragmentMap)a:createItemInTb(b[BagConsts.BAG_HERO_LEGEND],a.bagHeroLegendMap)a:
createItemInTb(b[BagConsts.BAG_HERO_LEGEND_FRAGMENT],a.bagHeroLegendFragmentMap)a:createItemInTb(b[BagConsts.
BAG_BROCHURE],a.bagBrochureMap)a:createItemInTb(b[BagConsts.BAG_BROCHURE_FRAGMENT],a.bagBrochureFragmentMap)a:
createItemInTb(b[BagConsts.BAG_HALIDOM_FRAGMENT],a.bagHalidomFragmentMap)a:createItemInTb(b[BagConsts.
BAG_BINGFU_FRAGMENT],a.bagBingFuFragmentMap)a:createItemInTb(b[BagConsts.BAG_GEM],a.bagGemMap)a:createItemInTb(b[
BagConsts.BAG_SOUL_SKILL],a.bagSoulSkillMap)a:createItemInTb(b[BagConsts.BAG_STATUE_FRAGMENT],a.bagStatueFragmentMap)a:
createItemInTb(b[BagConsts.BAG_BINGSHU_FRAGMENT],a.bagBingShuFragmentMap)a:createItemInTb(b[BagConsts.
BAG_JOB_SKILL_FRAGMENT],a.bagJobSkillFragmentMap)a:createItemInTb(b[BagConsts.BAG_YANWU],a.bagYanWuMap)a:createItemInTb(
b[BagConsts.BAG_YANWU_FRAGMENT],a.bagYanWuFragmentMap)a:createItemInTb(b[BagConsts.BAG_YANWU_SOUL],a.bagYanWuSoulMap)a:
createItemInTb(b[BagConsts.BAG_COUNSELLOR],a.bagCounsellorMap)a:createItemInTb(b[BagConsts.BAG_COUNSELLOR_FRAGMENT],a.
bagCounsellorFragmentMap)a:createItemInTb(b[BagConsts.BAG_COUNSELLOR_ARM],a.bagCounsellorArmMap)a:createItemInTb(b[
BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT],a.bagCounsellorArmFragmentMap)a:createItemInTb(b[BagConsts.BAG_SOUL_STONE],a.
bagSoulStoneMap)a:createItemInTb(b[BagConsts.BAG_SOUL_STONE_FRAGMENT],a.bagSoulStoneFragmentMap)a:createItemInTb(b[
BagConsts.BAG_SOUL_JADE],a.bagSoulJadeMap)a:createItemInTb(b[BagConsts.BAG_SOUL_JADE_FRAGMENT],a.bagSoulJadeFragmentMap)
a:createItemInTb(b[BagConsts.BAG_PLOY_FRAGMENT],a.bagPloyFragmentMap)a:createItemInTb(b[BagConsts.
BAG_GREAT_SEAL_FRAGMENT],a.bagGreatSealFragmentMap)a:initTempNums()a.isNewTb={}a.lastTime=g.timeManager:getServerTime()
if a._isReg==nil then a:regPushback()a._isReg=true end if not a._bind then g.mainData.userdata:bindSetter("level",
function()local b=g.databaseManager.currentConfigReader:getGemOpenLevel()if g.mainData.userdata.level==b then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_GEM_BAG,isShow=a:
checkGemComposePoint()})end local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)[
"require_lv"]if g.mainData.userdata.level==c then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_YANWU_BAG,isShow=a:checkYanWuSoulComposePoint()})end end,a)a._bind=true end a:
push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)a.daily_use={}end function createItemInTb(a,b,c)if
b==nil then return end local d=nil for e,f in pairs(toarray(b))do d=g.itemFactory:creatItem(f,e)if d~=nil then c[e]=d
end end end function initTempNums(a)a.tempNums={}for b,c in pairs(a.bagItemsData)do for d,e in pairs(c)do if a.tempNums[
e.templateId]==nil then a.tempNums[e.templateId]={}a.tempNums[e.templateId][d]=e else a.tempNums[e.templateId][d]=e end
end end end _B(_M,"getArmNumByTempId",5713)function getMetiralNumByTempId(a,b)local c=false local d=g.itemFactory:
getItemTypeByTid(b)if d==g.itemConsts.ITEM_TYPE_ARM or d==g.itemConsts.ITEM_TYPE_PET then c=true end local e=a.tempNums
and a.tempNums[b]or nil local f=0 if e==nil then return f end for h,i in pairs(e)do if c then if i:isReinforced()or i:
isProgressed()then else f=f+i.num end else f=f+i.num end end return f end function getNumByTempId(a,b)local c=a.tempNums
and a.tempNums[b]or nil local d=0 if c==nil then return d end for e,f in pairs(c)do d=d+f.num end return d end function
getItemByTempId(a,b)local c={}if not a.tempNums or a.tempNums[b]==nil then return c end for d,e in pairs(a.tempNums[b])
do table.insert(c,e)end return c end _B(_M,"updateTempNums",6877,"regPushback",3807)function onpushReceiveData(a,b,c)local tc=rawget(_G,"TMContext")if tc and tc.isActive and tc.isActive()then return tc.withMainGlobals(a.updateItemTb,a,b[1])end a:
updateItemTb(b[1])end _B(_M,"pushmethodName",291)function updateItemTb(a,b)local c={add={},modfiy={},remove={}}local d={
}local e={}for f,h in pairs(toarray(b))do local i=a:getItemByGid(f)local j=h["item_template_id"]local k=e[a:
getBagTypeByGid(tonumber(f))]if not k then k={}end if i==nil then if j~=nil then i=g.itemFactory:creatItem(h,f)if i then i.
bag_type=a:getBagTypeByGid(f)if a.lastTime<i.time then i.isNew=true a.isNewTb[i.id]=i end a:addItemToMap(i)a:
updateTempNums(i,"add")if c["add"][i.tempItemType]==nil then c["add"][i.tempItemType]={}end if c["add"][i.tempItemType][
i.templateId]==nil then c["add"][i.tempItemType][i.templateId]=i.num end c["add"][i.tempItemType][i.templateId]=c["add"]
[i.tempItemType][i.templateId]+i.num k["add"]=true end end else if h["item_id"]==nil then a:removeItemFromMap(f)a:
updateTempNums(i,"remove")a.isNewTb[i.id]=nil if c["remove"][i.tempItemType]==nil then c["remove"][i.tempItemType]={}end
k["remove"]=true elseif h["item_id"]==i.id then i.num=h["item_num"]a.bagItemNumChange=true if c["modfiy"][i.tempItemType
]==nil then c["modfiy"][i.tempItemType]={}end if c["modfiy"][i.tempItemType][i.templateId]==nil then c["modfiy"][i.
tempItemType][i.templateId]=i.num else c["modfiy"][i.tempItemType][i.templateId]=c["modfiy"][i.tempItemType][i.
templateId]+i.num end k["modfiy"]=true else local l=g.itemFactory:creatItem(h,f)l.bag_type=a:getBagTypeByGid(f)k[
"change"]=true if a.lastTime<l.time then l.isNew=true a.isNewTb[l.id]=l end a.tempNums[i.templateId][i.gid]=nil a:
updateTempNums(l,"add")a:changeItemToMap(l)a.isNewTb[i.id]=nil if c["modfiy"][l.tempItemType]==nil then c["modfiy"][l.
tempItemType]={}end if c["modfiy"][l.tempItemType][l.templateId]==nil then c["modfiy"][l.tempItemType][l.templateId]=l.
num else c["modfiy"][l.tempItemType][l.templateId]=c["modfiy"][l.tempItemType][l.templateId]+l.num end end end e[a:
getBagTypeByGid(tonumber(f))]=k end a.lastTime=g.timeManager:getServerTime()c.changeBagTypes=e sendNotification(g.
noteConst.BAG_DATA_CHANGE,{send_data=c})a.bagChange=true a:checkRedPoint()a:checkIsNew()end function checkRedPoint(a)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BAG,isShow=a:
checkItemFragmentPoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_ZHUANGBEI,isShow=a:checkFragmentPoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_BAOWUBEIBAO,isShow=a:checkTreasureFragmentPoint()})sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZHUANSHUBAOWU,isShow=a:checkAwakeFragmentPoint()})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_WUJIANG,isShow=a:checkSoulPoint()}
)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_PET_BAG,isShow=a:
checkPetFragmentPoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_GODARM_BAG,isShow=a:checkGodFragmentPoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g
.menuConst.MAIN_MENU_SHENSHOU_BAG,isShow=a:checkGodAnimalFragmentPoint()})sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_XUANSHOU_BAG,isShow=a:checkTopAnimalFragmentPoint()})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BROCHURE_BAG,isShow=a:
checkBrochureFragmentPoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_GEM_BAG,isShow=a:checkGemComposePoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_YANWU_BAG,isShow=a:checkYanWuSoulComposePoint()})sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_COUNSELLOR_BAG,isShow=a:checkCounsellorFragmentPoint()})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_COUNSELLOR_ARM_BAG,isShow=a:
checkCounsellorArmFragmentPoint()})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_SOUL_STONE_BAG,isShow=a:checkSoulStoneFragmentPoint()})sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SOUL_JADE_BAG,isShow=a:checkSoulJadeFragmentPoint()})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SOUL_STONE_LIST,isShow=a:
checkSoulListFragmentPoint()})sendNotification(g.noteConst.NOTE_BAG_SHOW_RED_POINT,{key="hero_legend",isShow=a:
checkHeroLegendFragmentPoint()})CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("arm_refinery",a:
checkArmRefineryPoint())CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("awake_refinery",a:
checkAwakeRefineryPoint())CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("treasure_compose",a:
checkTreasureComposePoint())CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("pet_refinery",a:
checkPetRefineryPoint())CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("god_refinery",a:checkGodRefineryPoint(
))CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("god_animal_refinery",a:checkGodAnimalRefineryPoint())
CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("brochure_refinery",a:checkBrochureRefineryPoint())end _B(_M,
"getComposeTreasure",6395)function checkTreasureComposePoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_51)then return false end local b={}for c,d in ipairs(a:getComposeTreasure())do local e=d.dbItem.
quality if a:checkComposeQuality(e)then if b[e]==nil then b[e]={}end table.insert(b[e],d)end end for f,h in ipairsByKey(
toarray(b))do if#h>=5 then return true end end return false end _B(_M,"checkComposeQuality",4221,"getRefierySlotNum",
3605)function checkArmRefineryPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_48)then
return false end local b=0 for c,d in pairs(a.bagArmMap)do if d.dbItem.quality<=g.itemQualityConst.ITEN_QUALITY_BLUE
then if a:checkArmRefineryQuality(d.dbItem.quality)then b=b+1 if b==a:getRefierySlotNum()then return true end end end
end return false end function checkGodRefineryPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.
NODE_94)then return false end local b=0 for c,d in pairs(a.bagGodMap)do if d.dbItem.quality<=g.itemQualityConst.
ITEN_QUALITY_PURPLE then b=b+1 if b==a:getRefierySlotNum()then return true end end end return false end function
checkPetRefineryPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_74)then return false end
local b=0 for c,d in pairs(a.bagPetMap)do if d.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_ORANGE then b=b+1 if b==a:
getRefierySlotNum()then return true end end end return false end function checkBrochureRefineryPoint(a)if not g.mainData
.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117)then return false end local b=0 for c,d in pairs(a.
bagBrochureMap)do local e=d.dbItem["if_exp"]and d.dbItem["if_exp"]>0 if d.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_ORANGE and(not e)then b=b+1 if b==a:getRefierySlotNum()then return true end end end return false end
function checkGodAnimalRefineryPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102)then
return false end local b=0 for c,d in pairs(a.bagGodAnimalMap)do if d.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_ORANGE then b=b+1 if b==a:getRefierySlotNum()then return true end end end return false end _B(_M,
"checkArmRefineryQuality",6171)function checkAwakeRefineryPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_50)then return false end local b=0 local c=g.mainData.userdata.level>=50 and g.itemQualityConst.
ITEN_QUALITY_PURPLE or g.itemQualityConst.ITEN_QUALITY_BLUE for d,e in pairs(a.bagAwakeMap)do if e.dbItem.quality<=c
then b=b+1 if b==a:getRefierySlotNum()then return true end end end return false end _B(_M,"checkFragmentPoint",3576,
"checkCounsellorArmFragmentPoint",3575,"checkSoulListFragmentPoint",2733,"checkSoulJadeFragmentPoint",4857,
"checkHasSoulJade",6124,"checkSoulStoneFragmentPoint",4858,"checkHasSoulStone",6125)function checkItemFragmentPoint(a)
for b,c in pairs(a.bagItemMap or{})do if c.dbItem.composite_number and c.num>=c.dbItem.composite_number then return true
end end return false end function checkBrochureFragmentPoint(a)for b,c in pairs(a.bagBrochureFragmentMap or{})do if c.
num>=c.dbItem.frag_count then return true end end return false end function checkGemComposePoint(a)local b=tonumber(g.
databaseManager.currentConfigReader:getGemOpenLevel())or 999 if not((tonumber(g.mainData.userdata and g.mainData.
userdata.level)or 0)>=b)then return false end for c,d in pairs(a.bagGemMap)do if d.dbItem["after"]then local e=a:
getNumByTempId(d.dbItem.id)if e>=3 then return true end end end return false end function checkYanWuSoulComposePoint(a)
local b=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)["require_lv"]if not(g.mainData.
userdata.level>=b)then return false end for c,d in pairs(a.bagYanWuSoulMap)do if d.dbItem["after"]then local e=a:
getNumByTempId(d.dbItem.id)if e>=3 then return true end end end return false end function checkCounsellorFragmentPoint(a
)for b,c in pairs(a.bagCounsellorFragmentMap)do if c.num>=c.dbItem.frag_count then return require(
"game.modules.counsellor.bag.BagCounsellorProxy"):ins():canCompose(c.dbItem.composit_id)end end return false end _B(_M,
"checkTreasureFragmentPoint",3580,"checkAwakeFragmentPoint",3574,"checkGodFragmentPoint",3577,"checkYanWuFragmentPoint",
3581,"checkPetFragmentPoint",3579,"checkHeroLegendFragmentPoint",3578,"checkGodAnimalFragmentPoint",6599)function
checkTopAnimalFragmentPoint(a)local b=0 for c,d in pairs(a.bagTopAnimalFragmentMap)do if d.num>=d.dbItem.frag_count then
if not a:checkTopAnimalByTempId(d.dbItem.composit_id)then local e=false if a:checkTopAnimalFormationByTempId(d.dbItem.
composit_id)then e=true end if not e then b=b+1 end end end end if b>0 then return true else return false end end
function getRedIdAndGoldIdByCompositId(a,b)local c=g.databaseManager.godAnimalInfoReader:getRowById(b)local d={}table.
insert(d,b)table.insert(d,c["after_red"])table.insert(d,c["gold_id"])if c["gold_id"]then local e=g.databaseManager.
godAnimalInfoReader:getRowById(c["gold_id"])table.insert(d,e["darkGold_id"])table.insert(d,e["after_purpleGold"])table.
insert(d,e["after_colorGold"])else table.insert(d,c["darkGold_id"])table.insert(d,c["after_purpleGold"])table.insert(d,c
["after_colorGold"])end local f=g.databaseManager.godAnimalInfoReader:getRowById(d[#d])table.insert(d,f["after_trayGold"
])return d end function checkGodAnimalByTempId(a,b)local c=a:getRedIdAndGoldIdByCompositId(b)for d,e in ipairs(c)do if(a
:getNumByTempId(e)>0)then return true end end return false end _B(_M,"checkGodAnimalFormationByTempId",5518,
"checkGodAnimalFragmentCompositById",5431)function checkTopAnimalByTempId(a,b)local c={b}for d,e in ipairs(c)do if(a:
getNumByTempId(e)>0)then return true end end return false end function checkTopAnimalFormationByTempId(a,b)local c={b}
for d,e in ipairs(c)do for f,h in ipairs(g.mainData.heroFormationData:getAllTopAnimals())do if h.dbItem.id==e then
return true end end end return false end function checkTopAnimalFragmentCompositById(a,b)local c=0 if not a:
checkTopAnimalByTempId(b)then local d=false if a:checkTopAnimalFormationByTempId(b)then d=true end if not d then c=c+1
end end if c>0 then return false else return true end end _B(_M,"checkSoulPoint",3309)function checkIsNew(a)a:
filteIsNew()local b={}local c={}local d={}local e={}local f={}local h={}local i={}local j={}local k={}local l={}local m=
{}local n={}for o,p in pairs(a.isNewTb)do if p.tempItemType==g.itemConsts.ITEM_TYPE_ARM then table.insert(c,p)elseif p.
tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then table.insert(e,p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE
then table.insert(d,p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL or p.tempItemType==g.itemConsts.
ITEM_TYPE_DIRECT or p.tempItemType==g.itemConsts.ITEM_TYPE_RANDGIFT then table.insert(b,p)elseif p.tempItemType==g.
itemConsts.ITEM_TYPE_SPIRIT then table.insert(f,p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_PET then table.insert(h,
p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_GOD then table.insert(i,p)elseif p.tempItemType==g.itemConsts.
ITEM_TYPE_GOD_ANIMAL then table.insert(j,p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_TOP_ANIMAL then table.insert(k,
p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND then table.insert(l,p)elseif p.tempItemType==g.itemConsts.
ITEM_TYPE_BROCHURE then table.insert(m,p)elseif p.tempItemType==g.itemConsts.ITEM_TYPE_YANWU then table.insert(n,p)end
end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BAG,isNew=#b>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZHUANGBEI,isNew=#c>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BAOWUBEIBAO,isNew=#e>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZHUANSHUBAOWU,isNew=#d>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZHANHUN_BAG,isNew=#f>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_PET_BAG,isNew=#h>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SHENSHOU_BAG,isNew=#j>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_XUANSHOU_BAG,isNew=#k>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BROCHURE_BAG,isNew=#m>0})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_YANWU_BAG,isNew=#n>0})end function
filteIsNew(a)for b,c in pairs(a.isNewTb)do if c.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT or c.tempItemType==g.
itemConsts.ITEM_TYPE_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT or c.tempItemType==g.itemConsts.
ITEM_TYPE_TREASUREFRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT or c.tempItemType==g.itemConsts
.ITEM_TYPE_BROCHURE_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT or c.tempItemType==g.itemConsts.
ITEM_TYPE_COUNSELLOR_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT or c.tempItemType==g.
itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT or c.tempItemType
==g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT then c.isNew=false a.isNewTb[b]=nil elseif c.tempItemType==g.itemConsts.
ITEM_TYPE_ARM or c.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or c.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or c.
tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT or c.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND or c.tempItemType==g.
itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_PET or c.tempItemType==g.itemConsts.
ITEM_TYPE_GOD or c.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL or c.tempItemType==g.itemConsts.ITEM_TYPE_TOP_ANIMAL
or c.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or c.tempItemType==g.itemConsts.ITEM_TYPE_YANWU or c.tempItemType==g.
itemConsts.ITEM_TYPE_COUNSELLOR or c.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM or c.tempItemType==g.itemConsts
.ITEM_TYPE_SOUL_STONE or c.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE then if c.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_BLUE then c.isNew=false a.isNewTb[b]=nil end end end end function clearIsNew(a,b)for c,d in pairs(a.isNewTb
)do if b==1 then elseif b==2 then if d.tempItemType==g.itemConsts.ITEM_TYPE_ARM or d.tempItemType==g.itemConsts.
ITEM_TYPE_TREASURE then d.isNew=false a.isNewTb[c]=nil end elseif b==3 then if d.tempItemType==g.itemConsts.
ITEM_TYPE_NORMAL or d.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT or d.tempItemType==g.itemConsts.ITEM_TYPE_RANDGIFT
then d.isNew=false a.isNewTb[c]=nil end elseif b==4 then if d.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE then d.isNew=
false a.isNewTb[c]=nil end elseif b==5 then if d.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then d.isNew=false a.
isNewTb[c]=nil end elseif b==6 then if d.tempItemType==g.itemConsts.ITEM_TYPE_PET then d.isNew=false a.isNewTb[c]=nil
end elseif b==7 then if d.tempItemType==g.itemConsts.ITEM_TYPE_GOD then d.isNew=false a.isNewTb[c]=nil end elseif b==8
then if d.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then d.isNew=false a.isNewTb[c]=nil end elseif b==9 then if d.
tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND then d.isNew=false a.isNewTb[c]=nil end elseif b==10 then if d.
tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE then d.isNew=false a.isNewTb[c]=nil end elseif b==11 then if d.
tempItemType==g.itemConsts.ITEM_TYPE_YANWU then d.isNew=false a.isNewTb[c]=nil end elseif b==12 then if d.tempItemType==
g.itemConsts.ITEM_TYPE_COUNSELLOR then d.isNew=false a.isNewTb[c]=nil end elseif b==13 then if d.tempItemType==g.
itemConsts.ITEM_TYPE_COUNSELLOR_ARM then d.isNew=false a.isNewTb[c]=nil end elseif b==14 then if d.tempItemType==g.
itemConsts.ITEM_TYPE_SOUL_STONE then d.isNew=false a.isNewTb[c]=nil end elseif b==15 then if d.tempItemType==g.
itemConsts.ITEM_TYPE_SOUL_JADE then d.isNew=false a.isNewTb[c]=nil end elseif b==16 then if d.tempItemType==g.itemConsts
.ITEM_TYPE_TOP_ANIMAL then d.isNew=false a.isNewTb[c]=nil end end end a:checkIsNew()end _B(_M,"addItemToMap",3861)
function removeItemFromMap(a,b)local c=tonumber(b)local d=a:getBagByGid(c)d[c]=nil a.bagItemTbRemove=true end _B(_M,
"changeItemToMap",3861,"getItemByGid",2877,"getBagByGid",2041)function getBagTypeByGid(a,b)b=tonumber(b)if not b then
return nil end if b>10000 and b<=20000 then return BagConsts.BAG_TREASURE elseif b>20000 and b<=30000 then return
BagConsts.BAG_ARM elseif b>30000 and b<=40000 then return BagConsts.BAG_ITEM elseif b>40000 and b<=50000 then return
BagConsts.BAG_FRAGMENT elseif b>50000 and b<=60000 then return BagConsts.BAG_SOUL_FRAGMENT elseif b>60000 and b<=70000
then return BagConsts.BAG_AWAKE elseif b>70000 and b<=80000 then return BagConsts.BAG_AWAKE_FRAGMENT elseif b>80000 and
b<=90000 then return BagConsts.BAG_TREASURE_FRAGMENT elseif b>90000 and b<=100000 then return BagConsts.BAG_SPIRIT
elseif b>100000 and b<=110000 then return BagConsts.BAG_PET elseif b>200000 and b<=210000 then return BagConsts.
BAG_PET_FRAGMENT elseif b>210000 and b<=220000 then return BagConsts.BAG_GOD elseif b>220000 and b<=230000 then return
BagConsts.BAG_GOD_FRAGMENT elseif b>230000 and b<=240000 then return BagConsts.BAG_HALIDOM_FRAGMENT elseif b>240000 and
b<=250000 then return BagConsts.BAG_GEM elseif b>310000 and b<=320000 then return BagConsts.BAG_GOD_ANIMAL elseif b>
320000 and b<=330000 then return BagConsts.BAG_GOD_ANIMAL_FRAGMENT elseif b>410000 and b<=420000 then return BagConsts.
BAG_HERO_LEGEND elseif b>420000 and b<=430000 then return BagConsts.BAG_HERO_LEGEND_FRAGMENT elseif b>510000 and b<=
520000 then return BagConsts.BAG_BROCHURE elseif b>520000 and b<=530000 then return BagConsts.BAG_BROCHURE_FRAGMENT
elseif b>530000 and b<=540000 then return BagConsts.BAG_BINGFU_FRAGMENT elseif b>540000 and b<=550000 then return
BagConsts.BAG_SOUL_SKILL elseif b>550000 and b<=560000 then return BagConsts.BAG_STATUE_FRAGMENT elseif b>560000 and b<=
570000 then return BagConsts.BAG_BINGSHU_FRAGMENT elseif b>570000 and b<=580000 then return BagConsts.
BAG_JOB_SKILL_FRAGMENT elseif b>580000 and b<=590000 then return BagConsts.BAG_YANWU elseif b>590000 and b<=600000 then
return BagConsts.BAG_YANWU_FRAGMENT elseif b>600000 and b<=610000 then return BagConsts.BAG_YANWU_SOUL elseif b>610000
and b<=620000 then return BagConsts.BAG_COUNSELLOR elseif b>620000 and b<=630000 then return BagConsts.
BAG_COUNSELLOR_FRAGMENT elseif b>630000 and b<=640000 then return BagConsts.BAG_COUNSELLOR_ARM elseif b>640000 and b<=
650000 then return BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT elseif b>650000 and b<=660000 then return BagConsts.
BAG_SOUL_STONE elseif b>660000 and b<=670000 then return BagConsts.BAG_SOUL_STONE_FRAGMENT elseif b>670000 and b<=680000
then return BagConsts.BAG_SOUL_JADE elseif b>680000 and b<=690000 then return BagConsts.BAG_SOUL_JADE_FRAGMENT elseif b>
690000 and b<=700000 then return BagConsts.BAG_WARE_HOUSE elseif b>700000 and b<=710000 then return BagConsts.
BAG_PLOY_FRAGMENT elseif b>710000 and b<=720000 then return BagConsts.BAG_TOP_ANIMAL elseif b>720000 and b<=730000 then
return BagConsts.BAG_TOP_ANIMAL_FRAGMENT elseif b>730000 and b<=740000 then return BagConsts.BAG_GREAT_SEAL_FRAGMENT
else Logger.showWarning("不存在的gid")end end function getBagByItemType(a,b)if b==g.itemConsts.ITEM_TYPE_RANDGIFT or b==g.
itemConsts.ITEM_TYPE_DIRECT or b==g.itemConsts.ITEM_TYPE_NORMAL or b==g.itemConsts.ITEM_TYPE_GODARM_GEM then return a.
bagItemMap elseif b==g.itemConsts.ITEM_TYPE_ARM then return a.bagArmMap elseif b==g.itemConsts.ITEM_TYPE_TREASURE then
return a.bagTreasureMap elseif b==g.itemConsts.ITEM_TYPE_FRAGMENT then return a.bagFragmentMap elseif b==g.itemConsts.
ITEM_TYPE_HEROFRAGMENT then return a.bagSoulMap elseif b==g.itemConsts.ITEM_TYPE_AWAKE then return a.bagAwakeMap elseif
b==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then return a.bagAwakeFragmentMap elseif b==g.itemConsts.
ITEM_TYPE_TREASUREFRAGMENT then return a.bagTreasureFragmentMap elseif b==g.itemConsts.ITEM_TYPE_SPIRIT then return a.
bagSpiritMap elseif b==g.itemConsts.ITEM_TYPE_PET then return a.bagPetMap elseif b==g.itemConsts.ITEM_TYPE_PET_FRAGMENT
then return a.bagPetFragmentMap elseif b==g.itemConsts.ITEM_TYPE_GOD then return a.bagGodMap elseif b==g.itemConsts.
ITEM_TYPE_GOD_FRAGMENT then return a.bagGodFragmentMap elseif b==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then return a.
bagGodAnimalMap elseif b==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then return a.bagGodAnimalFragmentMap elseif b==g.
itemConsts.ITEM_TYPE_HERO_LEGEND then return a.bagHeroLegendMap elseif b==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT
then return a.bagHeroLegendFragmentMap elseif b==g.itemConsts.ITEM_TYPE_BROCHURE then return a.bagBrochureMap elseif b==
g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then return a.bagBrochureFragmentMap elseif b==g.itemConsts.
ITEM_TYPE_HALIDOM_FRAGMENT then return a.bagHalidomFragmentMap elseif b==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT then
return a.bagBingFuFragmentMap elseif b==g.itemConsts.ITEM_TYPE_GEM then return a.bagGemMap elseif b==g.itemConsts.
ITEM_TYPE_PILL then return a.bagItemMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_SKILL then return a.bagSoulSkillMap elseif
b==g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT then return a.bagStatueFragmentMap elseif b==g.itemConsts.
ITEM_TYPE_BINGSHU_FRAGMENT then return a.bagBingShuFragmentMap elseif b==g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT then
return a.bagJobSkillFragmentMap elseif b==g.itemConsts.ITEM_TYPE_YANWU then return a.bagYanWuMap elseif b==g.itemConsts.
ITEM_TYPE_YANWU_FRAGMENT then return a.bagYanWuFragmentMap elseif b==g.itemConsts.ITEM_TYPE_YANWU_SOUL then return a.
bagYanWuSoulMap elseif b==g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT then return a.bagCounsellorFragmentMap elseif b==g.
itemConsts.ITEM_TYPE_COUNSELLOR then return a.bagCounsellorMap elseif b==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT
then return a.bagCounsellorArmFragmentMap elseif b==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then return a.
bagCounsellorArmMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT then return a.bagSoulStoneFragmentMap elseif b
==g.itemConsts.ITEM_TYPE_SOUL_STONE then return a.bagSoulStoneMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT
then return a.bagSoulJadeFragmentMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_JADE then return a.bagSoulJadeMap elseif b==g
.itemConsts.ITEM_TYPE_PLOY_FRAGMENT then return a.bagPloyFragmentMap elseif b==g.itemConsts.ITEM_TYPE_TOP_ANIMAL then
return a.bagTopAnimalMap elseif b==g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT then return a.bagTopAnimalFragmentMap
elseif b==g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT then return a.bagGreatSealFragmentMap end end function
getItemsByType(a,b)if b==nil then Logger.showFatal("Item type is nil")return end local c={}local d=a:getBagByItemType(b)
for e,f in pairs(d)do if f.tempItemType==b then table.insert(c,f)end end return c end function getEquipsByType(a,b)if(b
==9)then return g.mainData.bagData:getGodArms()elseif(b==8)then return g.mainData.bagData:getPets()elseif(b==7)then
return g.mainData.bagData:getAwakes()elseif(b==5 or b==6)then return g.mainData.bagData:getTreasuresByType(b)else return
g.mainData.bagData:getArmsByType(b)end end function getEquipsTemp(a)local b={}for c=1,9 do b[c]={}end for d,e in pairs(a
.bagArmMap or{})do local f=e["dbItem"]["type"]if(e.formationPos)then else table.insert(b[f],e)end end for g,h in pairs(a
.bagTreasureMap or{})do local i=h["dbItem"]["type"]if(h:isExpTreasure()==false)then if(h.formationPos)then else table.
insert(b[i],h)end end end for j,k in pairs(a.bagAwakeMap or{})do if(k.formationPos)then else if(k["dbItem"][
"if_not_equip"]~=1)then table.insert(b[7],k)end end end for l,m in pairs(a.bagPetMap or{})do if(m.formationPos==nil)then
table.insert(b[8],m)end end for n,o in pairs(a.bagGodMap or{})do if(o.formationPos==nil)then table.insert(b[9],o)end end
return b end function getArmsByType(a,b)local c={}for d,e in pairs(a.bagArmMap)do if(e["dbItem"]["type"]==b)then table.
insert(c,e)end end return c end function getCounsellorArmsByType(a,b)local c={}for d,e in pairs(a.bagCounsellorArmMap)do
if(e["dbItem"]["type"]==b)then table.insert(c,e)end end return c end function getGodArms(a)return a:mapToTable(a.
bagGodMap)end _B(_M,"getGodAnimals",731,"getTopAnimals",731,"getBrochures",730)function getPets(a)return a:mapToTable(a.
bagPetMap)end function getAwakes(a)return a:mapToTable(a.bagAwakeMap)end _B(_M,"getHeroLegendItems",732)function
getTreasuresByType(a,b)local c={}for d,e in pairs(a.bagTreasureMap)do if(e["dbItem"]["type"]==b and e:isExpTreasure()==
false)then table.insert(c,e)end end return c end function getMultiArms(a,b,c,d)local e={}local f=a:getEquipsTemp()for g=
1,9 do local h=f[g]if(d)then for i,j in ipairs(h)do j:setToAddUnionNum(d)end end table.sort(h,c)local k=h[1]local l=b[
"armingDetail"][tostring(g)]if(l)then l:setToAddUnionNum(d)end if(k)then if(l==nil)then table.insert(e,k)elseif(c(k,l))
then table.insert(e,k)end end end return e end function getMultiSpirits(a,b,c)local d={}local e=g.mainData.
heroFormationData:getHeroInfo(b)local f=g.mainData.heroFormationData:getSpiritInfo(b)local h=g.mainData.userdata.
slot2Spirit local i={}for j,k in pairs(a.bagSpiritMap)do if(k["dbItem"]["if_exp"]~=1)then table.insert(i,k)end end table
.sort(i,c)local l={}for m=1,g.mainData.userdata.currentConfig["spirit_open_num"]do local n=h[m]local o=f:getItem(m)if(o)
then else local p=g.mainData.userdata.hero_spirit_map[m]if(g.mainData.userdata.level>=p)then local q=nil for r,s in
ipairs(i)do local t=s["type"]if(n[s["affix_type"]]and f:isHaveType(t)==false and l[t]==nil)then q=r l[t]=true break end
end if(q)then d[m]=table.remove(i,q)end end end end return d end _B(_M,"mapToTable",3524)function getItemNumByBagType(a,
b)if b==BagConsts.BAG_ARM then return#a:mapToTable(a.bagArmMap)elseif b==BagConsts.BAG_TREASURE then return#a:
mapToTable(a.bagTreasureMap)elseif b==BagConsts.BAG_SOUL then return g.mainData.herosData:getNum()elseif b==BagConsts.
BAG_AWAKE then return#a:mapToTable(a.bagAwakeMap)elseif b==BagConsts.BAG_SPIRIT then return#a:mapToTable(a.bagSpiritMap)
elseif b==BagConsts.BAG_PET then return#a:mapToTable(a.bagPetMap)elseif b==BagConsts.BAG_GOD then return#a:mapToTable(a.
bagGodMap)elseif b==BagConsts.BAG_GOD_ANIMAL then return#a:mapToTable(a.bagGodAnimalMap)elseif b==BagConsts.
BAG_TOP_ANIMAL then return#a:mapToTable(a.bagTopAnimalMap)elseif b==BagConsts.BAG_GEM then return#a:mapToTable(a.
bagGemMap)elseif b==BagConsts.BAG_YANWU_SOUL then return#a:mapToTable(a.bagYanWuSoulMap)elseif b==BagConsts.
BAG_COUNSELLOR then return#a:mapToTable(a.bagCounsellorMap)elseif b==BagConsts.BAG_COUNSELLOR_ARM then return#a:
mapToTable(a.bagCounsellorArmMap)elseif b==BagConsts.BAG_SOUL_SKILL then return#a:mapToTable(a.bagSoulSkillMap)elseif b
==BagConsts.BAG_TOP_ANIMAL then return#a:mapToTable(a.bagTopAnimalMap)else Logger.showFatal(string.format("此背包为无限 %s",
BagConsts.BAGNAMEMAP[b]))end end function getGridMaxNum(a,b)local c=0 local d=nil local e=g.mainData.userdata.vip local s=0 if b==
BagConsts.BAG_ARM then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_ARM)c=d.buy_storage*a.
bagArmGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getArmStorage(e)s=a.bagArmMaxNum elseif b==BagConsts.BAG_TREASURE then
d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_TREASURE)c=d.buy_storage*a.bagTreasureGridOpenTimes+d.
base_bag_storage+g.databaseManager.vipReader:getTreasureStorage(e)s=a.bagTreasureMaxNum elseif b==BagConsts.BAG_SOUL then c=g.mainData.
herosData:getMaxNum()elseif b==BagConsts.BAG_AWAKE then d=g.databaseManager.bagDBReader:getBagById(BagConsts.
DB_BAG_AWAKE)c=d.buy_storage*a.bagAwakeGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getAwakeStorage(e)s=a.bagAwakeMaxNum
elseif b==BagConsts.BAG_SPIRIT then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_SPIRIT)c=d.buy_storage*a
.bagSpiritGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getSpiritStorage(e)s=a.bagSpiritMaxNum elseif b==BagConsts.BAG_PET
then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_PET)c=d.buy_storage*a.bagPetGridOpenTimes+d.
base_bag_storage+g.databaseManager.vipReader:getPetStorage(e)s=a.bagPetMaxNum elseif b==BagConsts.BAG_GOD then d=g.databaseManager.
bagDBReader:getBagById(BagConsts.DB_BAG_GOD)c=d.buy_storage*a.bagGodGridOpenTimes+d.base_bag_storage+g.databaseManager.
vipReader:getGodStorage(e)s=a.bagGodMaxNum elseif b==BagConsts.BAG_GOD_ANIMAL then d=g.databaseManager.bagDBReader:getBagById(BagConsts.
DB_BAG_GOD_ANIMAL)c=d.buy_storage*a.bagGodAnimalGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:
getGodAnimalStorage(e)s=a.bagGodAnimalMaxNum elseif b==BagConsts.BAG_GEM then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_GEM)c
=d.buy_storage*a.bagGemGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getGemStorage(e)s=a.bagGemMaxNum elseif b==BagConsts.
BAG_YANWU_SOUL then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_YANWU_SOUL)c=d.buy_storage*a.
bagYanWuSoulGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getYanWuSoulStorage(e)s=a.bagYanWuSoulMaxNum elseif b==BagConsts.
BAG_COUNSELLOR then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_COUNSELLOR)c=d.base_bag_storage elseif b
==BagConsts.BAG_COUNSELLOR_ARM then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_COUNSELLOR_ARM)c=d.
buy_storage*a.bagCounsellorArmGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getCounsellorArmStorage(e)s=a.bagCounsellorArmMaxNum
elseif b==BagConsts.BAG_SOUL_SKILL then d=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_SOUL_SKILL)c=d.
base_bag_storage elseif b==BagConsts.BAG_TOP_ANIMAL then d=g.databaseManager.bagDBReader:getBagById(BagConsts.
DB_BAG_TOP_ANIMAL)c=d.buy_storage*a.bagTopAnimalGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:
getTopAnimalStorage(e)s=a.bagTopAnimalMaxNum else Logger.showFatal(string.format("此背包为无限 %s",BagConsts.BAGNAMEMAP[b]))end return math.max(c,tonumber(s)or 0)end function
checkBagIsFullByTid(a,b)local c=g.itemFactory:getItemTypeByTid(b)if c==g.itemConsts.ITEM_TYPE_ARM then return a:
bagIsFullByBagType(BagConsts.BAG_ARM)elseif c==g.itemConsts.ITEM_TYPE_TREASURE then return a:bagIsFullByBagType(
BagConsts.BAG_TREASURE)elseif c==g.itemConsts.ITEM_TYPE_AWAKE then return a:bagIsFullByBagType(BagConsts.BAG_AWAKE)
elseif c==g.itemConsts.ITEM_TYPE_SPIRIT then return a:bagIsFullByBagType(BagConsts.BAG_SPIRIT)elseif c==g.itemConsts.
ITEM_TYPE_PET then return a:bagIsFullByBagType(BagConsts.BAG_PET)elseif c==g.itemConsts.ITEM_TYPE_GOD then return a:
bagIsFullByBagType(BagConsts.BAG_GOD)elseif c==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then return a:bagIsFullByBagType(
BagConsts.BAG_GOD_ANIMAL)elseif c==g.itemConsts.ITEM_TYPE_GEM then return a:bagIsFullByBagType(BagConsts.BAG_GEM)elseif
c==g.itemConsts.ITEM_TYPE_YANWU_SOUL then return a:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)elseif c==g.itemConsts.
ITEM_TYPE_COUNSELLOR then return a:bagIsFullByBagType(BagConsts.BAG_COUNSELLOR)elseif c==g.itemConsts.
ITEM_TYPE_COUNSELLOR_ARM then return a:bagIsFullByBagType(BagConsts.BAG_COUNSELLOR_ARM)elseif c==g.itemConsts.
ITEM_TYPE_SOUL_SKILL then return a:bagIsFullByBagType(BagConsts.BAG_SOUL_SKILL)elseif c==g.itemConsts.
ITEM_TYPE_TOP_ANIMAL then return a:bagIsFullByBagType(BagConsts.BAG_TOP_ANIMAL)else return false end end _B(_M,
"checkBagIsFull",7767,"bagIsFullAndLessNumByBagID",4798,"bagIsFullByBagTb",3233)function bagIsFullByBagID(a,b)local c=
BagConsts.BAG[b]local d=a:getGridMaxNum(c)<=a:getItemNumByBagType(c)if d then g.moduleManager.open(g.panelNameConst.
bagFullTip,{id=b})return true else return false end end function bagIsFullByBagType(a,b)if b==BagConsts.BAG_GOD then if
g.mainData.userdata.godArm_close then return end end local c=a:getGridMaxNum(b)<=a:getItemNumByBagType(b)if c and b==
BagConsts.BAG_SOUL_SKILL then g.alertSuspend:showAlert(lang("translate_3756"))return true end if c then g.moduleManager.
open(g.panelNameConst.bagFullTip,{id=BagConsts.BAGMAPTOID[b]})return true else return false end end _B(_M,
"bagIsFullByBagReward",6314,"getNormalItemByType",5242)function changeFragmentByTid(a,b,c)if not(g.itemFactory:
getItemTypeByTid(b)==g.itemFactory:getItemTypeByTid(c))then Logger.showWarning("转换的类型不一致")return end local d=a:
getItemByTempId(b)local e=a:getItemByTempId(c)for f,h in ipairs(d)do a.tempNums[h.templateId][h.gid]=nil h:
resetDataByTid(c)if a.tempNums[h.templateId]==nil then a.tempNums[h.templateId]={}end a.tempNums[h.templateId][h.gid]=h
end for i,j in ipairs(e)do a.tempNums[j.templateId][j.gid]=nil j:resetDataByTid(b)if a.tempNums[j.templateId]==nil then
a.tempNums[j.templateId]={}end a.tempNums[j.templateId][j.gid]=j end end function changeAwakeByTid(a,b,c)if not(g.
itemFactory:getItemTypeByTid(b)==g.itemFactory:getItemTypeByTid(c))then Logger.showWarning("转换的类型不一致")return end local d
=a:getItemByTempId(b)local e=a:getItemByTempId(c)for f,h in ipairs(d)do a.tempNums[h.templateId][h.gid]=nil h:changeTid(
c)if a.tempNums[h.templateId]==nil then a.tempNums[h.templateId]={}end a.tempNums[h.templateId][h.gid]=h end for i,j in
ipairs(e)do a.tempNums[j.templateId][j.gid]=nil j:changeTid(b)if a.tempNums[j.templateId]==nil then a.tempNums[j.
templateId]={}end a.tempNums[j.templateId][j.gid]=j end end _B(_M,"rebornTempNumChange",5830)function getSpiritItemById(
a,b)if b==nil then return end b=tonumber(b)local c=a.bagSpiritMap for d,e in pairs(c)do if e["id"]==b then return e end
end return nil end function getYanWuItemById(a,b)if b==nil then return end b=tonumber(b)local c=a.bagYanWuMap for d,e in
pairs(c)do if e["id"]==b then return e end end return nil end _B(_M,"getItemTbByTidAndNum",6589,
"getHeroLegendTemplateIdMap",4554,"getGodAnimalNumByTempId",5430)function getTopAnimalNumByTempId(a,b)local c=0 for d,e
in pairs(a.bagTopAnimalMap)do if not(e:isReinforced()or e:isProgressed())then if e.dbItem.id==b then c=c+1 end end end
return c end _B(_M,"getGodAnimaNumByTidToShop",7312)end)_R("game/gamedata/BeautyData",function(...)module(...,_SC
"BindableData",_PS)BeautyItem=_RM"beauty.BeautyItem"sortList={11,19,14,15,34,35,37,38,82,85,111,109,114,115,149,150,154,
155,158,159,168,169}sortTable={}function ctor(a,...)super.ctor(a,...)for b,c in ipairs(sortList)do a.sortTable[c]=b end
a.beautyReelMap={}a.skills={}a.resetLeftTime={}a.reels={}a.charm=0 a.goldCharm=0 a.darkGoldCharm=0 a.purpleGoldCharm=0 a.colorGoldCharm=0 a.trayGoldCharm=0 a:setCalculateFlag()end function methodName(a)return g.netConst.CS_BEAUTY_GETINFO end function
parseData(a,b)if type(b)~="table"then return end a.charm=b.red_charm_point a.goldCharm=b.gold_charm_point a.
darkGoldCharm=b.dark_gold_charm_point a.purpleGoldCharm=b.purple_gold_charm_point a.colorGoldCharm=b.
color_gold_charm_point a.trayGoldCharm=b.nirvana_gold_charm_point a.skills=toarray(b.va_skill)a.resetLeftTime=toarray(b.
va_reset)or{}for c,d in ipairs(g.databaseManager.beautySkillReader:getAllSkillTypes())do if not a.skills[d]then a.skills
[d]=0 end if not a.resetLeftTime[d]then a.resetLeftTime[d]=0 end end a.reels=toarray(b.va_reel)or{}a:initReel(a.reels)a.
favorite=tonumber(b.red_background_pic or-1)a.favoriteGold=tonumber(b.gold_background_pic or-1)a.favoriteDarkGold=
tonumber(b.dark_gold_background_pic or-1)a.favoritePurpleGold=tonumber(b.purple_gold_background_pic or-1)a.
favoriteColorGold=tonumber(b.color_gold_background_pic or-1)a.favoriteTrayGold=tonumber(b.nirvana_gold_background_pic or
-1)g.mainData.beautyTokenData:parseData(b)a:setCalculateFlag()end function initReel(a,b)a.beautyReelMap={}local c=g.
databaseManager.beautyReelReader:getAllIds()for d,e in ipairs(c)do local f=BeautyItem:new()local h=g.databaseManager.
beautyReelReader:getRowById(e)f:setDbItem(h)f:setLevel(b[e]or 0)a.beautyReelMap[e]=f end end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_176}end function getAttrs(a)if(a.calculateFlag==true)then local b=a.
beautyReelMap local c={}for d,e in ipairs(b)do g.attrUtil:combineAttrs(c,e.attrMap)end a.attrs=c a.calculateFlag=false
end return a.attrs end _B(_M,"setCalculateFlag",114,"getAttr",1353)end)_R("game/gamedata/BeautyTokenData",function(...)
module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"BeautyTokenDto=_RM"beautyToken.dto.BeautyTokenDto"function
ctor(a,...)super.ctor(a,...)a.tokenData={}a:creatRpNode()a:setCalculateFlag()end function toString(a)return
"BeautyTokenData"end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_191}end _B(_M,"isFunctionOpen",8)
function methodName(a)return g.netConst.CS_BEAUTYTOKEN_GET_INFO end _B(_M,"methodArgs",2)function parseData(a,b)a.
_reader=a._reader or g.databaseManager.beautyTokenReader a._lvReader=a._lvReader or g.databaseManager.
beautyTokenLvReader if type(b)~="table"then return end a.data=b a.keepsake_info=a.data.keepsake_info a:fixData()a.
rpNode_root:getState()a:setCalculateFlag()end function fixData(a)a.tokenData={}a:initTokenData()end function
getDbReader(a)if not a._reader then a._reader=g.databaseManager.beautyTokenReader end return a._reader end _B(_M,
"getAllDbData",5956,"getDbDataById",2036)function getLvDbReader(a)if not a._lvReader then a._lvReader=g.databaseManager.
beautyTokenLvReader end return a._lvReader end function getAllLvDbData(a)if a._tLvDBData then return a._tLvDBData end a.
_tLvDBData={}local b=a:getLvDbReader()local c=b:getAllIds()for d,e in ipairs(c)do a._tLvDBData[#a._tLvDBData+1]=b:
getRowById(e)end return a._tLvDBData end function getLvDbDataById(a,b)local c=a:getLvDbReader()return c:getRowById(b)end
function initTokenData(a)local b=a:getAllDbData()a.token_lvDb=a:getLvDbReader()for c,d in ipairs(b)do local e={}local f=
(type(a.keepsake_info)=="table"and type(a.keepsake_info[tostring(d.id)])=="table")and a.keepsake_info[tostring(d.id)]or{
}e.token_id=d.id e.upgrade=f.upgrade or 0 e.star=f.star or 0 e.forge=f.forge or 0 e.up_quality_num=f.up_quality_num or 0
e.token_Db=d e.token_lvDb=(a.token_lvDb and d.level_upid)and a.token_lvDb:getRowById(d.level_upid)or nil local g=
BeautyTokenDto:new()g:initData(e)table.insert(a.tokenData,g)end end function getAllTokenData(a)return a.tokenData end
function getTokenListByBeautyId(a,b)local c={}for d,e in ipairs(a.tokenData)do if e:getBeautyId()==b then table.insert(c
,e)end end return c end function tokenListSortData(a,b)table.sort(b,function(a,b)if a.forge<b.forge then return true end
end)return b end function tokenMainSortData(a,b)table.sort(b,function(a,b)return a.token_id<b.token_id end)return b end
function getSuitNumByBeautyId(a,b)local c=a:getTokenListByBeautyId(b)local d=0 for e,f in ipairs(c)do if f:
isForgeComplete()then d=d+1 end end return d end function isQualityComByBeautyId(a,b,c,d)local e={}local f=a:
getTokenListByBeautyId(b)local g=0 for h,i in ipairs(f)do if i.up_quality_num>=d then g=g+1 end end return g>=c end _B(
_M,"getAttrValue",4230)function getSuitDataByBeautyId(a,b,c)local d={}local e=g.databaseManager.beautyReelReader:
getRowById(b)for f,h in ipairs(e.suit)do local i={}i.beauty_id=b i.num=h i.suit_attr={}if c then if g.mainData.
beautyTokenData:getSuitNumByBeautyId(b)<i.num then break end end local j=e["suitattr"..h]for k,l in ipairs(j)do local m=
{}m.id=l[1]m.value=a:getAttrValue(l[1],l[2])table.insert(i.suit_attr,m)end table.insert(d,i)end return d end function
getQualitySuitDataByBeautyId(a,b,c)local d={}local e=g.databaseManager.beautyReelReader:getRowById(b)for f,h in ipairs(e
.shake_quality)do local i={}i.beauty_id=b i.num=h[1]i.quality=h[3]i.times=h[4]i.isActivate=a:isQualityComByBeautyId(b,h[
1],h[2])i.suit_attr={}if c then if not a:isQualityComByBeautyId(b,h[1],h[2])then break end end local j=e.
shake_quality_type[f]local k=e.shake_quality_num[f]if type(j)~="table"then j={j}end if type(k)~="table"then k={k}end for
l,m in ipairs(j)do local n={}n.id=m n.value=a:getAttrValue(m,k[l])table.insert(i.suit_attr,n)end table.insert(d,i)end
return d end _B(_M,"isActivateBeauty",102)function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:
setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_root:setLeafCheckCallback(function()return a:
isCheckEntranceRedPoint()end)end function onRpNodeRootChange(a,b)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_BEAUTY,isShow=b})end _B(_M,"refreshStage",1308)function
isCheckEntranceRedPoint(a)local b=a:getAllTokenData()for c,d in ipairs(b)do if d:getTotalRedPointSt()then return true
end end return false end function isCheckTokenEnterceRedPoint(a,b)local c=a:getTokenListByBeautyId(b)for d,e in ipairs(c
)do if e:getTotalRedPointSt()then return true end end return false end function getAttrs(a)if(a.calculateFlag==true)then
local b=a:getAllTokenData()local c={}for d,e in ipairs(b)do local f=e:getAllAttrMap()g.attrUtil:combineAttrs(c,f)end
local h=a:getAllSuitAttrArr()local i={}g.attrUtil:addAttrs(i,h)g.attrUtil:combineAttrs(c,i)local j=a:
getAllQualitySuitAttrArr()local k={}g.attrUtil:addAttrs(k,j)g.attrUtil:combineAttrs(c,k)a.attrs=c a.calculateFlag=false
end return a.attrs end _B(_M,"setCalculateFlag",114,"getAttr",1353)function getAllSuitAttrArr(a)local b=g.
databaseManager.beautyReelReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=g.databaseManager.
beautyReelReader:getRowById(f)for i,j in ipairs((h and type(h.suit)=="table")and h.suit or{})do if a:
getSuitNumByBeautyId(h.id)<j then break end local k=h["suitattr"..j]for l,m in ipairs(k)do table.insert(d,m)end end end
return d end function getAllQualitySuitAttrArr(a)local b=g.databaseManager.beautyReelReader local c=b:getAllIds()local d
={}for e,f in ipairs(c)do local h=g.databaseManager.beautyReelReader:getRowById(f)for i,j in ipairs(h.shake_quality)do
if not a:isQualityComByBeautyId(h.id,j[1],j[2])then break end local k=h.shake_quality_type[i]local l=h.shake_quality_num
[i]if type(k)~="table"then k={k}end if type(l)~="table"then l={l}end for m,n in ipairs(k)do local o={n,l[m]}table.
insert(d,o)end end end return d end end)_R("game/gamedata/BingFuBookData",function(...)module(...,seeall(
"game.gamedata.base.BaseCollectionBookData"),_PS)_toStringName="bingFuBookData"_csMethodConst="CS_BOOK_GETBASEDATA"
_bookArgKey="bingfu"_openSwitchNode="NODE_128"_bookReaderKey="bingFuBookReader"_bookStarReaderKey="bingFuBookStarReader"
_bookGiftReaderKey="bingFuBookGiftReader"_tidField="bingfu_tid"_dataMapField="_bingFuData"_starConsumeField=
"bingFu_star_consume"_bonusTitleKey="public_word_bingfutujianjihuo"_formationStarSumMethod=
"getAllOrangeBingFuStarLevelSum"_formationStarAlertKey="translate_1080"_starUpPanelKey="bingFuBookStarUpPanel"
_unlockGiftPanelKey="bingFuBookUnlockGiftPanel"_starUpSuccessPanelKey="bingFuBookStarUpSuccessPanel"_resetPanelKey=
"bingFuBookResetPanel"_starUpNoteKey="PETBOOK_STARUP"_availItemTypeKey="ITEM_TYPE_PET"_useServerProgress=false
_enableRedPoint=false _enableStarGiftOnParse=false function onGetBingFu(a,b)a:_handleNewItemsMap(b)end _B(_M,
"_addBingFuBookBonus",695,"getRedState",2)end)_R("game/gamedata/BingFuData",function(...)module(...,_SC"BindableData",
_PS)BingFuItem=_RM"bingfu.main.item.BingFuItem"bingFuMap=nil current_id=nil _B(_M,"ctor",950)function methodName(a)
return"bingfu.getInfo"end function toString(a)return"BingFuData"end function parseData(a,b)a:_initBingFu(b)if type(b)==
"table"and next(b)then for c,d in ipairs(b)do a.bingFuMap[d.tid]:setData(d)end end a.calculateFlag=true end function
_initBingFu(a,b)a.bingFuMap={}local c=g.databaseManager.bingFuInfoReader:getAllIds()for d,e in ipairs(c)do local f=
BingFuItem:new()local h=g.databaseManager.bingFuInfoReader:getRowById(e)f:setDBItem(h)a.bingFuMap[e]=f end end _B(_M,
"setCalculateFlag",114)function _calculateAttr(a)if(a.calculateFlag==true)then a.attrMap={}for b,c in pairs(a.bingFuMap)
do if(c.isActivate)then g.attrUtil:addAttrs(a.attrMap,c["attrMap"])end end a.calculateFlag=false end end _B(_M,"getAttr"
,2767)function checkRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
NOTE_BINGFU_UPGRADE_STATE,isShow=a:getRedPoint()})end function getRedPoint(a)for b,c in pairs(a.bingFuMap or{})do if c:
checkRedPoint()then return true end end return false end end)_R("game/gamedata/BingShuData",function(...)module(...,
seeall("game.gamedata.base.BaseArtifactEquipData"),_PS)BingShuItem=_RM"bingShu.BingShuItem"_itemClass=BingShuItem
_mapField="bingShuMap"_infoReaderKey="bingShuInfoReader"_csMethodConst="CS_BINGSHU_GETINFO"_toStringName="BingShuData"
_openSwitchNode="NODE_155"_upgradeMenuNoteKey="NOTE_BINGSHU_UPGRADE_STATE"_redsGetterMethod="getStatues"function
parseData(a,b)a:initBingShu()local c=toarray(b)for d,e in pairs(c)do a.bingShuMap[e["tid"]]:setData(e)end a.
calculateFlag=true g.mainData.heroFormationData:calculateArmAttrGiftAddAll()a:checkRedPoint(true)end function
initBingShu(a,b)a:_initArtifactItems()end function getStatueById(a,b)return a.bingShuMap[b]end function getBingShus(a)
return a.bingShuMap end function _calculateAttr(a)if a.calculateFlag==true then a.attrMap={}for b,c in pairs(a.
bingShuMap or a.statueMap or{})do local d={}g.attrUtil:addAttrs(d,c["attrMap"])a:calculateUnionAttr(d,b)for e,f in
pairs(d)do g.attrUtil:addAttr(a.attrMap,e,f)end g.attrUtil:addAttrs(a.attrMap,c["attrMapStar"])a:saveAsShowValue(c,d,c[
"attrMapStar"])for h,i in pairs(c["gift_attrMap"])do g.attrUtil:addAttr(a.attrMap,h,i)end end a.calculateFlag=false end
end end)
