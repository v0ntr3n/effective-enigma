local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm local
_RS=_P.rs local _RC=_P.rc _R("game/gamedata/LegionCrossData",function(...)module(...,seeall(
"game.gamedata.base.BaseCrossTournamentData"),_PS)LegionCrossLegionItem=_RM"legionCross.item.LegionCrossLegionItem"
_openSwitchNode="NODE_116"_csMethodConst="CS_CROSSCLANBATTLE_GETINFO"_toStringName="LegionCrossData"_server_list=nil
_battle_info=nil _battle_index_info=nil _history_battle_info=nil _history_battle_index_info=nil _support_info=nil
_inspire_data=nil _streak_data=nil _streak_red_tags=nil _inspire_red_tags=nil function methodArgs(a)return{g.mainData.
userdata.uid}end function _getEndRoundVal(a)return g.legionConst.CROSS_STATUS_8 end function initStatusTime(a)a:
_loadStatusTimeFromReader(g.databaseManager.crossClanBattleConfigReader)end function parseData(a,b)a._config=g.
databaseManager.crossClanBattleConfigReader:getConfig()a:initStatusTime()a:initInRoundTimer()if type(b)=="table"and b[
"ret"]=="ok"then if b["round"]and b["round"]>0 then a._power_update_time=b["update_fmt_time"]or 0 a._register_time=b[
"register_time"]or 0 a.round=b["round"]or 0 a.status=b["status"]a.subRound=b["subRound"]a._worship_time=b["worship_time"
]or 0 a._inspire_data={}local c=tonumber(b["ins_round"]or 0)if c>0 then a._inspire_data[c-1]=b["ins_num"]or 0 end a.
_streak_data={}local d=tonumber(b["buy_streak_round"]or 0)if d>0 then a._streak_data[d-1]=b["buy_streak_num"]or 0 end a:
initSupportInfo(a.round,b["support_info"]or{})a._team_id=1 a._room_id=b["room_id"]else a.round=0 a._power_update_time=b[
"update_fmt_time"]or 0 a._register_time=b["register_time"]or 0 a._worship_time=b["worship_time"]or 0 a._team_id=1 a.
_room_id=b["room_id"]or 0 a._support_info={}end a:addTimer()elseif b["ret"]=="no"then a.round=0 a._power_update_time=0 a
._register_time=0 a._worship_time=0 a._team_id=0 end if a._isReg==nil then a:regRoundPushBack()a._isReg=true end a:
updateRedState()end function getStatus(a)return a.status end function getSubRound(a)return a.subRound end function
getServerList(a)return a._server_list end function setServerList(a,b)a._server_list=b end function setRegisterTime(a,b)a
._register_time=b a:updateRedState()sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_LEGION_CROSS})end function checkHaveSign(a)local b=a:getRegisterTime()if b and b>0 then return true end
end function addTimer(a)a:removeTimer()if a.round==0 then local b=a.existTb[1]-g.timeManager:getServerTime()if b>0 then
a._cd_timer=g.timerManager:addTimer(b,nil,function()a:timeFinished()end,1,nil,nil,0)end elseif not a:checkIsEnd()then if
a:getLessTime()>0 then a._cd_timer=g.timerManager:addTimer(a:getLessTime(),nil,function()a:timeFinished()end,1,nil,nil,0
)end end if a.round==g.legionConst.CROSS_STATUS_2 then sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst.MAIN_TIPS_MENU_LEGION_CROSS})a:initSignTimer()end end function timeFinished(a)a.round=a.round+1 if a.round>g.
legionConst.CROSS_STATUS_8 then a.round=0 end a.status=10 a.subRound=0 a:updateRedState()a:addTimer()sendNotification(g.
noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE)end function getLessTime(a)if a.round>0 then return(a.statusTimeMap[a.round+1]
or a.existTb[2])-g.timeManager:getServerTime()elseif a.round==0 then return a.statusTimeMap[2]-g.timeManager:
getServerTime()end return 0 end function initSignTimer(a)a:_scheduleSignEndTimer(a._config["applyTime"],
"MAIN_TIPS_MENU_LEGION_CROSS")end function checkFitSign(a,b)local c=g.mainData.legionData:getGuildID()if not c or c<=0
then if b then g.alertSuspend:showAlert(lang("translate_1350"))end return end if g.mainData.legionData:getGuildLevel()<a
._config["need_level"]then if b then g.alertSuspend:showAlert(string.format(lang("translate_1351"),a._config[
"need_level"]))end return end local d=a._config["played_number"]if g.mainData.legionData:getGuildNumber()<d[1]then if b
then g.alertSuspend:showAlert(string.format(lang("translate_1352"),d[1]))end return end local e=g.mainData.legionData:
getGuildMemberType()if e==g.legionConst.LEADER or e==g.legionConst.VICE_LEADER then return true end if b then g.
alertSuspend:showAlert(lang("translate_1353"))end end function checkCanSign(a,b)if a.round~=g.legionConst.CROSS_STATUS_2
then return false end if a:checkHaveSign()then if b then g.alertSuspend:showAlert(lang("ui_2402"))end return false end
if g.timeManager:getServerTime()>=a.sign_begin+a._config["applyTime"]then if b then g.alertSuspend:showAlert(lang(
"legion_battle_sign_is_end"))end return false end if not a:checkFitSign(b)then return false end return true end function
_buildGuildBattleTables(a,b)local c,d={},{}for e,f in pairs(b or{})do local g=LegionCrossLegionItem:new()g:setData(e,f)
local h=f["group_id"].."_"..f["guild_id"]c[h]=g d[e]=h end return c,d end function initBattleData(a,b)a._battle_info,a.
_battle_index_info=a:_buildGuildBattleTables(b["arrProGuild"])a:onPushRound(b)end function getBattleInfo(a)return a.
_battle_info end function getBattleIndexInfo(a)return a._battle_index_info end function getIndexByLegionItem(a,b)if a.
_battle_index_info and b then for c,d in pairs(a._battle_index_info)do if d==b.key then return c end end end end
function initHistoryBattleData(a,b)if b=="merged"then b={}end a._history_battle_info,a._history_battle_index_info=a:
_buildGuildBattleTables(b)end function getHistoryBattleInfo(a)return a._history_battle_info end function
getHistoryBattleIndexInfo(a)return a._history_battle_index_info end function checkIsBattleRound(a,b)if not b then return
end if b==g.legionConst.CROSS_STATUS_0 or b==g.legionConst.CROSS_STATUS_1 or b==g.legionConst.CROSS_STATUS_2 or b==g.
legionConst.CROSS_STATUS_8 then return false end return true end function successInspireByRound(a,b,c,d)a._inspire_data=
a._inspire_data or{}a._inspire_data[b]=(a._inspire_data[b]or 0)+d a:updateRedState()end function getInspireDataByRound(a
,b)if a._inspire_data then return a._inspire_data[b]end end function getInspireTimesByRound(a,b)return(a._inspire_data
and a._inspire_data[b])or 0 end function checkCanInspire(a,b,c)if a.round~=b then if c then g.alertSuspend:showAlert(
lang("translate_1354"))end return end if not a:checkHaveSign()then if c then g.alertSuspend:showAlert(lang(
"translate_1355"))end return end if not a:checkIsBattleRound(b)or b==g.legionConst.CROSS_STATUS_7 or a.status<g.
legionConst.REWARDEND then if c then g.alertSuspend:showAlert(lang("translate_1354"))end return end if not a:
checkMyLegionInTeam(b)then if c then g.alertSuspend:showAlert(lang("translate_1356"))end return end if a:
getInspireTimesByRound(b)>=a._config["inspire_times"]then if c then g.alertSuspend:showAlert(lang("translate_1357"))end
return end return true end function getInspireRedTag(a,b)if a._inspire_red_tags then return a._inspire_red_tags[b]end
end function setInspireRedTag(a,b,c)a._inspire_red_tags=a._inspire_red_tags or{}if a:checkCanInspire(b)then a.
_inspire_red_tags[b]=c sendNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE)a:updateRedState()end end function
initSupportInfo(a,b,c)a._support_info=a._support_info or{}if b and c then local d={}for e,f in pairs(c)do d[f["group_id"
].."_"..f["guild_id"]]=true end a._support_info[b]=d end end function successSupportByRound(a,b,c)a._support_info=a.
_support_info or{}a._support_info[b]=a._support_info[b]or{}a._support_info[b][c.key]=true end function
getSupportInfoByRound(a,b)if a._support_info then return a._support_info[b]end end function getSupportTimesByRound(a,b)
if a._support_info and a._support_info[b]then local c=0 for d,e in pairs(a._support_info[b])do c=c+1 end return c end
return 0 end function checkCanSupport(a,b,c)if a.round~=b or not a:checkIsBattleRound(b)or b>=g.legionConst.
CROSS_STATUS_7 then if c then g.alertSuspend:showAlert(lang("translate_1358"))end return end if a.status<g.legionConst.
REWARDEND then if c then g.alertSuspend:showAlert(lang("translate_1359"))end return end if a:getSupportTimesByRound(b)>=
a._config["support_times"]then if c then g.alertSuspend:showAlert(lang("translate_1360"))end return end return true end
function checkCanAddStreak(a,b,c)if a.round~=b then if c then g.alertSuspend:showAlert(lang("translate_1361"))end return
end if not a:checkHaveSign()then if c then g.alertSuspend:showAlert(lang("translate_1362"))end return end if not a:
checkIsBattleRound(b)or b==g.legionConst.CROSS_STATUS_7 or a.status<g.legionConst.REWARDEND then if c then g.
alertSuspend:showAlert(lang("translate_1361"))end return end if not a:checkMyLegionInTeam(b)then if c then g.
alertSuspend:showAlert(lang("translate_1363"))end return end if a:getHaveBuyStreakNum(b)>=#(a._config[
"continue_win_cost"]or{})then if c then g.alertSuspend:showAlert(lang("translate_1364"))end return end return true end
function getHaveBuyStreakNum(a,b)return(a._streak_data and a._streak_data[b])or 0 end function successBuyStreakByRound(a
,b,c)a._streak_data=a._streak_data or{}a._streak_data[b]=(a._streak_data[b]or 0)+c a:updateRedState()end function
getStreakRedTag(a,b)if a._streak_red_tags then return a._streak_red_tags[b]end end function setStreakRedTag(a,b,c)a.
_streak_red_tags=a._streak_red_tags or{}if a:checkCanAddStreak(b)then a._streak_red_tags[b]=c sendNotification(g.
noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE)a:updateRedState()end end function getRankByRound(a,b)if b==g.legionConst.
CROSS_STATUS_3 then return 16 elseif b==g.legionConst.CROSS_STATUS_4 then return 8 elseif b==g.legionConst.
CROSS_STATUS_5 then return 4 elseif b==g.legionConst.CROSS_STATUS_6 then return 2 elseif b==g.legionConst.CROSS_STATUS_7
then return 1 end end function checkMyLegionInTeam(a,b)local c=a:getRankByRound(b)if a._battle_info then local d=g.
mainData.userdata.group_id.."_"..(g.mainData.legionData:getGuildID()or 0)local e=a._battle_info[d]if e then return e[
"rank"]<=c end end end function regRoundPushBack(a)g.network:regPushCallback(g.netConst.CS_CROSSCLANBATTLE_PUSH_ROUND,
function(b,c)a:onPushRound(b,c)end,{})g.network:regPushCallback(g.netConst.CS_CROSSCLANBATTLE_PUSH_RANK,function(b,c)a:
onPushRank(b,c)end,{})a:_regDelayedServerRewardPush(g.netConst.CS_CROSSCLANBATTLE_PUSH_SERVERREWARD,g.netConst.
CS_CROSSCLANBATTLE_GET_SERVERREWARD)end function onPushRound(a,b,c)a.round=b["round"]a.status=b["status"]a.subRound=b[
"subRound"]sendNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE)a:updateRedState()end function onPushRank(a,b)if
not a._battle_info then return end for c,d in ipairs(b)do local e=d["group_id"].."_"..d["guild_id"]a._battle_info[e][
"rank"]=d.rank local f={}for h,i in pairs(d["winRate"]or{})do f[tonumber(h)]=i end a._battle_info[e]["winRate"]=f end
sendNotification(g.noteConst.NOTE_LEGION_CROSS_RANK_CHANGE)end function checkIsInOpenTime(a)local b=g.timeManager:
getServerTime()if b>=a.existTb[1]and b<a.existTb[2]then return true end end function isEndTimeAfter(a)return g.
timeManager:getServerTime()>a.existTb[2]end function initInRoundTimer(a)a:_scheduleTodayWindowTimer(function()a:
updateRedState()a:removeInRoundTimer()if a:checkIsInOpenTime()then g.network:sendMsg(g.netConst.
CS_CROSSCLANBATTLE_GETINFO,function(b,c)a:parseData(b)end,{g.mainData.userdata.uid})sendNotification(g.noteConst.
NOTE_LEGION_CROSS_MOBAI_END)end end)end function setTopsUser(a,b)if not b or not b["leader_info"]then return end a.
_tops_user={leader_info=b["leader_info"]or{},guild_info=b["guild_info"]or{},}local c=0 local d=a._tops_user["guild_info"
]["group_id"]if d and string.len(d)>0 then local e=string.sub(d,5,-1)if string.find(e,"_")then local f=g.util:split(e,
"_")c=(tonumber(f[1])or 0)+(tonumber(f[2])or 0)else c=tonumber(e)end end a._tops_user["guild_info"]["serverName"]=string
.format(".s%s",c%10000)a:updateRedState()end function checkCanMobai(a,b)local c=false if a.round==g.legionConst.
CROSS_STATUS_0 or a.round==g.legionConst.CROSS_STATUS_8 then if a._config["sess"]>1 or a.round==g.legionConst.
CROSS_STATUS_8 then c=true end end if not c then if b then g.alertSuspend:showAlert(lang("translate_1365"))end return
end local d=false if a:getTopsUser()then local e=a:getMobaiTime()if e and e>0 then if g.timeUtil:checkTimeIsToday(e)then
if b then g.alertSuspend:showAlert(lang("solo_have_mobaied"))end else d=true end else d=true end end return d end
function setMobaiTime(a,b)a._worship_time=b a:updateRedState()end function sendGetTopUser(a)if a:checkCanShow()and a:
checkIsEnd()then g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_TOP,function(b,c)a:setTopsUser(b)end,{})end end
function sendGetPromotionInfo(a)local b=false if a:checkIsBattleRound(a.round)then if a.round==g.legionConst.
CROSS_STATUS_3 then if a.status>=g.legionConst.FIGHTEND then b=true end else b=true end end if b then g.network:sendMsg(
g.netConst.CS_CROSSCLANBATTLE_ROUNDINFO,function(a,b)g.mainData.legionCrossData:initBattleData(a)end,{})end end function
checkCanShow(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_116)and a._team_id and a._team_id>0
then return true end return false end function checkCanShowInspireRed(a,b)if a:getInspireRedTag(b)then return false end
return a:checkCanInspire(b)end function checkCanShowStreakRed(a,b)if a:getStreakRedTag(b)then return false end return a:
checkCanAddStreak(b)end function updateRedState(a)g.legionCrossRedManager:updateRedState()end end)_R(
"game/gamedata/LegionCrossFreightData",function(...)module(...,_SC"BindableData",_PS)LegionCrossFreightCartInfo=_RM
"legionCrossFreight.component.LegionCrossFreightCartInfo"CART_PERSONAL=1 CART_LEGION=2 CART_SPECIAL=3 CART_TREASURE=4
INVITE_DEF=1 INVITE_PASSENGER=2 INVITE_ROB=3 MAX_QUALITY=5 CART_LEN=5 function ctor(a)super.ctor(a)g.network:
regPushCallback(g.netConst.SC_LEGIONCROSS_FREIGHT_PUSH_PAY,function(b)a:payCallback(b)end)g.network:regPushCallback(g.
netConst.SC_LEGIONCROSS_FREIGHT_SUCCESS_PERSONAL,function(b)a:freightSuccessCallback(b,CART_PERSONAL)end)g.network:
regPushCallback(g.netConst.SC_LEGIONCROSS_FREIGHT_SUCCESS_LEGION,function(b)a:freightSuccessCallback(b,CART_LEGION)end)g
.network:regPushCallback(g.netConst.SC_LEGIONCROSS_FREIGHT_SUCCESS_SPECIAL,function(b)a:freightSuccessCallback(b,
CART_SPECIAL)end)g.network:regPushCallback(g.netConst.SC_LEGIONCROSS_FREIGHT_ROB_HELP_SUCCESS,function(b)if a._isInScene
then local c=a._remainNum.helpRob a._remainNum.helpRob=c-1 sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)end end)g.network:regPushCallback(g.netConst.
SC_LEGIONCROSS_FREIGHT_REASURECARTARRIVETOFRONT,function(b)a:freightSuccessCallback(b,CART_TREASURE)end)g.network:
regPushCallback(g.netConst.SC_LEGIONCROSS_FREIGHT_AUTODEPARTTREASURECART,function(b)a:autoDepartTreasureCart(b)end)a.
_hasInitConfigDBReader=false a._timerId=-1 a._hasRegFixedTimeRefresh=false a._data={}a._cartFilter={}a._isInScene=false
a._isFirstLogin=true a._gameSpeedOutSide=1 a._isInRobPanel={false,false,false}a._cartDbReader=nil a._configDbReader=nil
a._inviteList={}a._newCartQuality={1,1,1}a._myCart={}a._legionCart={}a._specialCart={}a._cartInMap={}a._enemyCarts={}a.
_curTempNewCartType=0 a._tempNewCartInfo={}a._tempCartType=0 a._tempCartInfo=nil a._tempCartTimerId=-1 a.
_lastRefreshTime=-1 a._lastRobTime=-1 a._rechargeNum=0 a._refreshNum={0,0,0}a._remainNum={personalFreight=0,legionFreight=0,specialFreight=0,legionSpecialFreight=0,helpDef=0,passenger=0,rob=0,helpRob=0,treasure_group_trans_num=0,treasure_passenger_num=0}a._robReportData={}a._myCartReportData={}a._tempFreightReward={}a._treasureCartInfoToFront={}a._treasureCart={ready_treasure_cart={}}a._passengerTreasureCart={}a._cardEndTime=0 a._cardDailyReward=false a:initDataDBReader()a:initConfigDBReader()end _B(_M,"initTestData",8281,"methodName",312)
function parseData(a,b)if not a:isFunctionOpen()then return end if b==nil then return elseif b=="close"then g.
alertSuspend:showAlert(lang("translate_3373"))return end a._myCrossGuildUid=b.cross_guild_uid a._isMaster=b.
cross_guild_position local c={}for d,e in pairs(b.new_cart_quality)do a._newCartQuality[tonumber(d)]=e end a._myCart=b.
self_cart or{}a._myCart.isMine=true a._myCart.is_same_legion=true a._legionCart=b.group_cart or{}a._legionCart.isMine=
true a._legionCart.is_same_legion=true a._specialCart=b.fast_cart or{}a._specialCart.isMine=true a._specialCart.
is_same_legion=true a._lastRefreshTime=b.last_refresh_time a._lastRobTime=b.last_rob_time a._rechargeNum=b.recharge_info
["1"]a._refreshNum[1]=b.self_refresh_num a._refreshNum[2]=b.multiple_refresh_num a._refreshNum[3]=b.multiple_refresh_num
a._refreshMapNum=b.refresh or 0 a._remainNum.personalFreight=b.self_trans_num a._remainNum.legionFreight=b.
group_trans_num a._remainNum.specialFreight=b.fast_self_trans_num a._remainNum.legionSpecialFreight=b.
fast_group_trans_num a._remainNum.helpDef=b.goon_num a._remainNum.passenger=b.passenger_num a._remainNum.rob=b.loot_num
a._remainNum.helpRob=b.help_loot_num a._remainNum.treasure_group_trans_num=b.treasure_group_trans_num a._remainNum.
treasure_passenger_num=b.treasure_passenger_num a._treasureCart=b.treasure_cart a._passengerTreasureCart=b.
passenger_treasure_cart a._cardEndTime=b.card_end_time a._cardDailyReward=b.card_daily_reward a._cartFilter={}local f=g.
mainData.configData:getConfig("legionCrossFreightFilter_new")for h,i in ipairs(f)do a._cartFilter[h]=i end a:
removeNoter()a:addNoter()if not a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=
true end a:initDataDBReader()a:initConfigDBReader()a:refreshRedpoint()end _B(_M,"weekCardBenefits",5802,
"getOpenSwitchEnums",689)function fixedTimeRefreshData(a)if not a:isFunctionOpen()then return end g.network:sendMsg(a:
methodName(),function(b,c)a:parseData(b)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
end,{})end function isFunctionOpen(a)local b=g.mainData.userdata.xxx_close or false if a._hasInitConfigDBReader~=true
then a:initConfigDBReader()end local c=tonumber(g.mainData.userdata and g.mainData.userdata.level)or 0 local d=tonumber(
a.functionNodeConfig and a.functionNodeConfig.require_lv)or 999999 if c<d then return false elseif g.mainData.userdata.
cross_guild_id==nil then return false end return true end function toString(a)return"LegionCrossFreightData"end _B(_M,
"initDataDBReader",3873,"initConfigDBReader",2073,"getCartConfigDataById",2039,"getCartConfigDataByType",5237,
"getCartConfigDataByQuality",5238,"getPassengerNumByCarriageId",5132,"getCartAllRewardById",7961,
"getRobRewardByIdAndNum",8351,"getRobTreasureRewardByIdAndNum",8348,"regetCartFilter",4418,"saveCartFilter",5209,
"getCartFilterByTid",4304,"setCartFilterByTid",4963,"getAllMyCart",6205)function getAllOthersCart(a)return a._cartInMap
or{}end _B(_M,"saveTempCartInfo",7805,"_onTempCartFreightTimerChange",3545,"_onTempCartFreightTimerEnd",6362,
"clearTempCartInfo",4303,"initTempNewCartInfo",7607,"getTempNewCartInfo",2010)function clearTempNewCartInfo(a,b)a.
_tempNewCartInfo[b]=nil end _B(_M,"saveInvite",103,"removeInvite",103,"addNoter",2,"removeNoter",2,"refreshRedpoint",
7628,"checkQuickEntry",5740)function checkWeekCardRed(a)if not a._cardEndTime then return false end local b=a.
_cardEndTime>0 and not a._cardDailyReward return b end function refreshCartQuality(a,b,c,d)local e=a._newCartQuality[b]a
._newCartQuality[b]=c local f=a:getCartConfigDataByQuality(c)[b]if e==a._newCartQuality[b]then g.alertSuspend:showAlert(
lang("translate_3921"))else local h=a:getCartConfigDataByQuality(c)[b]g.alertSuspend:showAlert(string.format(lang(
"translate_3922"),h.cart_quality))end if b>CART_PERSONAL then a._tempNewCartInfo[b].cart_tid=f.id end local i={}local j=
0 if b==CART_PERSONAL then a._refreshNum[1]=a._refreshNum[1]+1 j=a._configDbReader:getRowById(1).self_free_refresh if a.
_refreshNum[b]<=j or d then return end i=a._configDbReader:getRowById(1).self_gold_refresh[1]local k=g.mainData.userdata
:getAllGold()g.spendManager:spendByInfo(g.priceTypeConst.GOLD,i[3])else local l=a._refreshNum[2]a._refreshNum[2]=l+1 a.
_refreshNum[3]=l+1 j=a._configDbReader:getRowById(1).team_free_refresh if a._refreshNum[b]<=j then return end i=a.
_configDbReader:getRowById(1).team_item_refresh end end _B(_M,"startFreight",7668,"changeRobTime",4962)function
payWeekCardCallback(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=
nil end if b.voucher and b.voucher>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang(
"friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(b.vipExp)local c=a.
_robGrainRechargeReader:getRowById(1)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c.reward)g.
rewardManager:addRewardsByFixTb(c.reward,false)a._cardEndTime=g.timeUtil:getToday0AmTimeStamp(g.timeManager:
getServerTime())+c.last_time a:weekCardBenefits()sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function
payCallback(a,b)if b.id==30 then a:payWeekCardCallback(b)return end if b.voucher and b.voucher>0 then else a.
_rechargeNum=a._rechargeNum+1 if a._remainNum then local c=a._remainNum.specialFreight or 0 a._remainNum.specialFreight=
c+1 end local d=g.databaseManager.legionCrossFreightRechargeReader:getRowById(b.id)local e=d.reward for f,h in ipairs(e)
do if h[1]==g.priceTypeConst.GOLD then g.mainData.userdata:addGoldRecharge(h[3])end end g.mainData.userdata:addVipExp(b.
vipExp)end local i=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end if b.
voucher and b.voucher>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,
lang("ui_2568"),lang("friend_20"),true)return end local c=g.databaseManager.legionCrossFreightRechargeReader:getRowById(
1).reward g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_SHOP)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
end a.delay_timer=g.timerManager:addTimer(0.01,nil,i,1)end _B(_M,"freightSuccessCallback",6713,"autoDepartTreasureCart",
6473,"enterScene",4748,"leaveScene",3900,"checkErrorStr",6685,"getTimeStrBySec",5337,"_onTimerHandler",2,
"_onTimerComplete",1744,"dataTip",6899)end)_R("game/gamedata/LegionCrossServerAdapterData",function(...)module(...,_SC
"BindableData",_PS)LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"LegionCrossServerConst=_RC
"LegionCrossServerConst"RpNode=_RS"redPoint.RpNode"_B(_M,"methodName",313,"methodArgs",37)function toString(a)return
"LegionCrossServerAdapterData"end _B(_M,"ctor",223)function parseData(a,b)a._proxy=LegionCrossServerProxy:ins()a._proxy:
parseData(b)end _B(_M,"getOpenSwitchEnums",689)end)_R("game/gamedata/LegionCrossServerData",function(...)module(...,
seeall("game.gamedata.base.BaseLegionScopeData"),_PS)LegionCrossServerConst=_RC"LegionCrossServerConst"FormationTipUtil=
_RM"heroFormation.FormationTipUtil"_constField="LegionCrossServerConst"_csMethodConst=
"CS_LEGION_CROSS_SERVER_MEMBERINFO"_toStringName="LegionCrossServerData"_openSwitchNode="NODE_210"_impeachNoteConst=
"NOTE_LEGION_CROSS_SERVER_IMPEACH"_hallBuildIdKey="LEGION_CROSS_SERVER_BUILD_HALL_ID"_mainMenuRedKey=
"MAIN_MENU_LEGION_CROSS_SERVER"_guild_sign_change=nil _B(_M,"methodArgs",2149)function ctor(a)super.ctor(a)a._first_set=true a.box_progress=0 a.box_task={}a.box_status={}end function parseData(a,b)a:onUpdateGuild(b)a:push2FixedTimeRefreshData()end function onUpdateGuild(a,b)if
"not_In_Guild"==b then return end if b then if g.util:isMeBySidAndPid(b.pid,b.server_id)then a:initMemberInfo(b)end a.box_progress=b
.box_progress or 0 a.box_task=b.box_task or{}a.box_status=b.box_status or{}a.join_cross_guild_war=b.join_cross_guild_war
or false a:updateRedState()a:updateSignRed()end end function regScUpdateUser(a)g.network:regPushCallback(g.netConst.
CS_LEGION_CROSS_SERVER_REFUSH_GUILD,function(b)a:pushUpdateGuild(b)end)g.network:regPushCallback(g.netConst.
CS_LEGION_CROSS_SERVER_REFUSH_PROGRESS,function(b)a:pushGuildProgress(b)end)g.network:regPushCallback(g.netConst.
CS_LEGION_CROSS_SERVER_REFUSH_GUILD_IMPEACH,function(b)a:pushGuildImpeach(b)end)g.network:regPushCallback(g.netConst.
SC_LEGION_CROSS_SERVER_SIGN,function(b)a:pushGuildSign(b)end)g.network:regPushCallback(g.netConst.
SC_CROSSGUILD_BOXPROGRESS,function(b)a:pushBoxprogress(b)end)g.network:regPushCallback(g.netConst.
SC_CROSSGUILD_CGWSCOREENOUGH,function(b)a:pushCGWScoreEnough(b)end)end function pushBoxprogress(a,b)a.box_progress=b.
box_progress a:updateRedState()end function pushCGWScoreEnough(a,b)a.join_cross_guild_war=true sendNotification(g.
noteConst.NOTE_LEGION_CROSS_SERVER_SIGN_OVER)end function pushGuildSign(a,b)a._guild_sign_change=true sendNotification(g
.noteConst.NOTE_LEGION_CROSS_SERVER_SIGN_OVER)end function pushUpdateGuild(a,b)if not b then return end local c=b.
guild_id if g.util:isMeBySidAndPid(b.pid,b.server_id)then if c and tonumber(c)>0 then if a._first_set then if not a:getGuildID()then g
.alertSuspend:showAlert(string.format(lang("legion_joined_user_leigon"),b.guild_name))g.mainData.userdata.cross_guild_id
=c g.mainData.legionCrossServerAdapterData.isok=false g.mainData.hunshiTechData.isok=false g.mainData.
legionCrossServerData.isok=false g.bindableDataChecker:checkDataAvialable(function()end,{g.mainData.
legionCrossServerData,g.mainData.cleanBattleData,g.mainData.hunshiTechData,g.mainData.legionCrossServerAdapterData})end
a._first_set=false end else a._first_set=true a:setLegionIsChanged(true)end a:initMemberInfo(b)if not a:getGuildID()then
a:quitLegion()sendNotification(g.superMapCopyConst.CC_PUSH_MEMBER_LEAVE_GUILD)end end end function newGuild(a,b)if b
then a:initMemberInfo(b,true)g.mainData.userdata.cross_guild_id=b.guild_id a._member_info.can_sign=b.is_first_login a:
updateSignRed()end end function initMemberInfo(a,b,c)a:_initBaseMemberInfo(b,c)a._member_info["can_sign"]=b.can_sign or
false a:updateSignRed()end function quitLegion(a)a:setGuildId(0)a:setGuildLevel(0)a:setGuildMemberType(0)a:setGuildName(
nil)a:setGuildNumber(0)g.mainData.hunshiTechData:setCalculateFlag()FormationTipUtil:showFcTip()g.mainData.
legionCrossServerMemberData:resetData()a:updateRedState()a:_backFromGuildScenes({g.sceneNameConst.awakeCopyScene,g.
sceneNameConst.legionCrossServerScene})end function setInfoData(a,b)a:_initCommonInfoData(b)a.box_progress=b.
box_progress or 0 a.box_task=b.box_task or{}a.box_status=b.box_status or{}a.join_cross_guild_war=b.join_cross_guild_war
or false a._info_data.create_serverid=b.create_serverid a._info_data.create_pid=b.create_pid a._info_data.
leader_serverid=b.leader_serverid a._info_data.leader_pid=b.leader_pid g.mainData.hunshiTechData:setCalculateFlag()
FormationTipUtil:showFcTip()a:updateRedState()end _B(_M,"getGuildContribute",9)function updateLeader(a,b)if b and a.
_info_data and b.pid then a._info_data["leader_name"]=b.uname a._info_data["leader_pid"]=b.pid a._info_data[
"leader_serverid"]=b.serverid a._info_data["level"]=b.level end end function onBuild(a,b,c)local d=c[1]if a._member_info
then a._member_info.contri_type=d a:addGuildContribute(0)end a:addGuildProgress(0)a._guild_build_change=true a.
_info_data["contri_num"]=a._info_data["contri_num"]+1 local e=g.databaseManager.clanReader:getAllBuildCost()g.
spendManager:spendByFixSingleData(e[d])a:addCurrExp(0)a:updateRedState()end function updateRedState(a)local b=a:
checkHunshiAltarRp()or a:checkCanGetBuildBox()sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=
LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID,isShow=b})end function updateSignRed(a)sendNotification(g.
noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SIGN_ID,isShow=a.
_member_info and a._member_info.can_sign})end _B(_M,"checkCanGetBuildBox",5642)function checkHunshiAltarRp(a)if not a:
getGuildID()then return false end local b=g.databaseManager.hunshiAltarTaskReader:getAllIds()for c,d in ipairs(b)do
local e=g.databaseManager.hunshiAltarTaskReader:getRowById(d)if not a.box_task[tostring(e["id"])]then if e["id"]==1 and
not a._member_info.can_sign then return true end if e["id"]==2 and g.mainData.dayTaskData:getScore()>=e["num"]then
return true end end end return false end end)_R("game/gamedata/LegionCrossServerMemberData",function(...)module(...,
seeall("game.gamedata.base.BaseLegionMemberData"),_PS)LegionCrossServerConst=_RC"LegionCrossServerConst"_constField=
"LegionCrossServerConst"_legionDataKey="legionCrossServerData"_csMethodConst="CS_LEGION_CROSS_SERVER_GETAPPLYLIST"
_toStringName="LegionCrossServerMemberData"_memberRedNoteConst="NOTE_LEGION_CROSS_SERVER_MEMBER_RED"_mainMenuRedKey=
"MAIN_MENU_LEGION_CROSS_SERVER"_setCanSignOnJoin=true function sortMemberList(a,b)return _sortMemberByConst(
LegionCrossServerConst,a,b)end function getIndexByServerIdAndPid(a,b,c,d)if c and d and b then for e,f in pairs(b)do if
f["pid"]and f["server_id"]and tostring(f["pid"])==tostring(d)and tonumber(f["server_id"])==tonumber(c)then return e,f
end end elseif c and not d and b then for g,h in pairs(b)do if h.qid and tostring(h.qid)==tostring(c)then return g,h end
end end end function addDataToList(a,b,c)local d=0 if b and c then local e={}for f,g in pairs(b)do e[f]=g end for h,i in
pairs(c)do if not a:getIndexByServerIdAndPid(e,h)then i.qid=h b[#b+1]=i end if LegionCrossServerConst.ON_LINE==tonumber(
i["status"]or 0)then d=d+1 end end end return d end function removeMemberList(a,b,c)local d,e=a:
getIndexByServerIdAndPid(a._member_list,b,c)return a:_removeMemberAt(d,e)end function addMemberList(a,b,c)return a:
_addMemberFromApplyAt(a:getIndexByServerIdAndPid(a._apply_list,b,c))end function removeApplyList(a,b,c)local d,e=a:
getIndexByServerIdAndPid(a._apply_list,b,c)return a:_removeApplyAt(d,e)end function resetLeader(a,b,c)return a:
_resetLeaderByIndices(a:getIndexByServerIdAndPid(a._member_list,b,c),a:getIndexByServerIdAndPid(a._member_list,g.
mainData.userdata.server_id,g.mainData.userdata.pid))end function appointMemberType(a,b,c,d)return a:_appointAt(b,a:
getIndexByServerIdAndPid(a._member_list,c,d))end end)_R("game/gamedata/LegionData",function(...)module(...,seeall(
"game.gamedata.base.BaseLegionScopeData"),_PS)LegionConst=_RC"LegionConst"_constField="LegionConst"_csMethodConst=
"CS_LEGION_MEMBERINFO"_toStringName="LegionData"_openSwitchNode="NODE_17"_impeachNoteConst="NOTE_LEGION_IMPEACH"
_hallBuildIdKey="LEGION_BUILD_HALL_ID"_mainMenuRedKey="MAIN_MENU_GONGHUI"function methodArgs(a)return{g.mainData.
userdata.uid}end function parseData(a,b)a:onUpdateGuild(b)a._first_set=true a:push2FixedTimeRefreshData()end function
onUpdateGuild(a,b)if"not_In_Guild"==b then return end if b then if b.uid and tonumber(b.uid)==tonumber(g.mainData.
userdata.uid)then a:initMemberInfo(b)end a:updateRedState()end end function regScUpdateUser(a)g.network:regPushCallback(
g.netConst.CS_LEGION_REFUSH_GUILD,function(b)a:pushUpdateGuild(b)end)g.network:regPushCallback(g.netConst.
CS_LEGION_REFUSH_PROGRESS,function(b)a:pushGuildProgress(b)end)g.network:regPushCallback(g.netConst.
CS_LEGION_REFUSH_GUILD_IMPEACH,function(b)a:pushGuildImpeach(b)end)end function pushUpdateGuild(a,b)if not b then return
end local c=b.guild_id if b.uid and tonumber(b.uid)==tonumber(g.mainData.userdata.uid)then if c or tonumber(c)>0 then if
a._first_set then if not a:getGuildID()then g.alertSuspend:showAlert(string.format(lang("legion_joined_user_leigon"),b.
guild_name))g.mainData.legionBattleFightData:reGetBoxRewardInfo()end a._first_set=false end else a._first_set=true a:
setLegionIsChanged(true)end a:initMemberInfo(b)if not a:getGuildID()then a:quitLegion()end end a:updateRedState()end
function newGuild(a,b)if b then a:initMemberInfo(b,true)g.mainData.legionBattleFightData:reGetBoxRewardInfo()g.mainData.
awakeCopyData:reGetAwakeCopyInfo()end end function initMemberInfo(a,b,c)a:_initBaseMemberInfo(b,c)end function
quitLegion(a)a:setGuildId(0)a:setGuildLevel(0)a:setGuildMemberType(0)a:setGuildName(nil)a:setGuildNumber(0)if g.mainData.legionCopyData then g.mainData.
legionCopyData:resetChapterData()end if g.mainData.legionMemberData then g.mainData.legionMemberData:resetData()end if g.mainData.legionBattleSignData then g.mainData.legionBattleSignData:
clearSignAndOccupiedInfo()end if g.mainData.awakeCopyData then g.mainData.awakeCopyData:clearData()end if g.mainData.awakeCopyTeamData then g.mainData.awakeCopyTeamData:clearData()end a:updateRedState()
a:_backFromGuildScenes({g.sceneNameConst.awakeCopyScene,g.sceneNameConst.legionScene})end function setInfoData(a,b)a:
_initCommonInfoData(b)a._info_data["va_info"]={}for c,d in pairs(type(b.va_info)=="table"and b.va_info or{})do a.
_info_data["va_info"][tonumber(c)]={}for e,f in pairs(type(d)=="table"and d or{})do local g=f if"progress"==e then g=
tonumber(f)a._member_info["guild_progress"]=g end a._info_data["va_info"][tonumber(c)][e]=g end end a._info_data.
create_uid=b.create_uid a._info_data.leader_uid=b.leader_uid a:updateRedState()end function getGuildContribute(a)return
g.mainData.userdata:getGuildPoint()end function updateLeader(a,b)if b and a._info_data and b.uid then a._info_data[
"leader_name"]=b.uname a._info_data["leader_uid"]=b.uid a._info_data["level"]=b.level end end function onBuild(a,b,c)
local d=c[1]if a._member_info then a._member_info.contri_type=d end local e=g.databaseManager.clanReader:
getClanBuildByBuildType(d)or 0 local f=g.databaseManager.clanReader:getContributeByBuildType(d)[2]or 0 local h=g.
databaseManager.clanReader:getProgressByBuildType(d)or 0 if a._member_info then a:addGuildContribute(tonumber(f))end a:
addGuildProgress(tonumber(h))a._guild_build_change=true a._info_data["contri_num"]=a._info_data["contri_num"]+1 local i=
g.databaseManager.clanReader:getAllBuildCost()g.spendManager:spendByFixSingleData(i[d])a:addCurrExp(tonumber(e))a:
updateRedState()end function updateRedState(a)local b=a:checkCanBuildContri()or a:checkCanGetBuildBox()sendNotification(
g.noteConst.NOTE_LEGION_BUILD_RED,{key=LegionConst.LEGION_BUILD_JITIAN_ID,isShow=b})end function checkCanGetBuildBox(a)
if not a._member_info then return end local b=g.databaseManager.clanReader:getAllSchedule()if not b then return end
local c=a:getGuildProgress()for d,e in ipairs(b)do if not a:checkBuildBoxIsGeted(d)and c>=e then return true end end end
end)_R("game/gamedata/LegionMemberData",function(...)module(...,seeall("game.gamedata.base.BaseLegionMemberData"),_PS)
LegionConst=_RC"LegionConst"_constField="LegionConst"_legionDataKey="legionData"_csMethodConst="CS_LEGION_GETAPPLYLIST"
_toStringName="LegionMemberData"_memberRedNoteConst="NOTE_LEGION_MEMBER_RED"_mainMenuRedKey="MAIN_MENU_GONGHUI"function
sortMemberList(a,b)return _sortMemberByConst(LegionConst,a,b)end function getIndexByUid(a,b,c)if c and b then for d,e in
pairs(b)do if e["uid"]and tonumber(e["uid"])==tonumber(c)then return d,e end end end end function addDataToList(a,b,c)
local d=0 if b and c then local e={}for f,g in pairs(b)do e[f]=g end for h,i in pairs(c)do if not a:getIndexByUid(e,h)
then b[#b+1]=i end if LegionConst.ON_LINE==tonumber(i["status"]or 0)then d=d+1 end end end return d end function
removeMemberList(a,b)local c,d=a:getIndexByUid(a._member_list,b)return a:_removeMemberAt(c,d)end function addMemberList(
a,b)return a:_addMemberFromApplyAt(a:getIndexByUid(a._apply_list,b))end function removeApplyList(a,b)local c,d=a:
getIndexByUid(a._apply_list,b)return a:_removeApplyAt(c,d)end function resetLeader(a,b)return a:_resetLeaderByIndices(a:
getIndexByUid(a._member_list,b),a:getIndexByUid(a._member_list,g.mainData.userdata.uid))end function appointMemberType(a
,b,c)return a:_appointAt(b,a:getIndexByUid(a._member_list,c))end end)_R("game/gamedata/LimitLvGiftData",function(...)
module(...,_SC"BindableData",_PS)_ins=nil _B(_M,"ins",951,"ctor",223)function methodName(a)return g.netConst.
CS_LEVEL_RECHARGE_GETINFO end function parseData(a,b)a.datas=b a.ids=g.databaseManager.activityLevelGiftReader:
getAllIds()regNotification(g.noteConst.LEVEL_CHANGE_NOTE,a.levelChange,a)local c=false for d,e in ipairs(type(a.datas)==
"table"and a.datas or{})do local f=a:getDbDataByLv(e["level"])if f then c=true end if e["stat"]==1 then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=f["button"],isShow=true,isAct=true})end end if c then a.
timeId=-1 a:actOverTime()end a.gold_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._goldAllChange,a)end function _goldAllChange(a,b)if a.gold_all<g.mainData.userdata.
gold_recharge_accum_all then a.recharge_gold=g.mainData.userdata.gold_recharge_accum_all-a.gold_all end for c,d in
ipairs(a.datas)do local e=a:getDbDataByLv(d["level"])if e["price"]<=a.recharge_gold then d["stat"]=1 sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=e["button"],isShow=true,isAct=true})end end a.gold_all=g.mainData.userdata.
gold_recharge_accum_all end function levelChange(a)local b=g.mainData.userdata.level local c=a:getDbDataByLv(b)if c then
local d={}d["level"]=b d["upgrade_time"]=g.timeManager:getServerTime()d["stat"]=0 table.insert(a.datas,d)
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)a:actOverTime()end end function actOverTime(a)a:removeTime(
)local b=5 a.timeId=g.timerManager:addTimer(b,function()a:onTimer()end,function()a:onTimerComplete()end)end function
onTimer(a)if a.datas=={}then a:removeTime()return end for b,c in ipairs(a.datas)do local d=c["upgrade_time"]+a:
getDbDataByLv(c["level"])["online_seconds"]if g.timeManager:getServerTime()>d then if c["stat"]==0 then table.remove(a.
datas,b)sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)end end end end _B(_M,"onTimerComplete",2)function
removeTime(a)if a.timeId~=-1 then a.timeId=g.timerManager:removeTimer(a.timeId)end end function getDbDataByLv(a,b)for c,
d in ipairs(a.ids)do local e=g.databaseManager.activityLevelGiftReader:getRowById(d)if e["level"]==b then return e end
end return nil end function getLimitLvGiftByLv(a,b)if not a.datas then return nil end for c,d in ipairs(a.datas)do if d[
"level"]==b then return d end end return nil end function removeLimitLvGiftByLv(a,b)for c,d in ipairs(a.datas)do if d[
"level"]==b then table.remove(a.datas,c)end end end end)_R("game/gamedata/MailData",function(...)module(...,_SC
"BindableData",_PS)RpNode=_RS"redPoint.RpNode"list_all=nil list_player=nil list_sys=nil list_original=nil function ctor(
a)a.list_original=nil a:resetList()end _ins=nil _B(_M,"ins",951)function methodName(a)return g.netConst.CS_GET_MAIL_DATA
end function methodArgs(a)return{0,200}end function parseData(a,b)a.list_original=type(b)=="table"and b or{}if#a.
list_original>0 then a:saveMailList()end a:regNewMailNotice()a:creatRpNode()end function regNewMailNotice(a)local b=
function(b)a:newMailHandler(b)end g.network:ins():regPushCallback(g.netConst.SC_NEWMAIL,b,true)end function resetList(a)
a.list_all={}a.list_player={}a.list_sys={}a.list_battle={}end function newMailHandler(a,b)if a.list_original==nil then a
.list_original={}end table.insert(a.list_original,b)if#a.list_original==0 then return end a:saveMailList()a:getState()
sendNotification(g.noteConst.MAIL_NEW_LOADED)end function saveMailList(a)if a.list_original==nil or#a.list_original==0
then return end local b=#a.list_original table.sort(a.list_original,function(a,b)return a.recv_time<b.recv_time end)a:
resetList()local c=g.mainData.friendData:getBlackListUidMap()for d,e in ipairs(a.list_original)do if e.mail_type==g.
mailConst.MAIL_PLAYER then if(not c[e["sender_uid"]])then table.insert(a.list_all,1,e)table.insert(a.list_player,1,e)end
elseif e.mail_type==g.mailConst.MAIL_SYSTEM then local tid=tonumber(e.template_id)local row=(tid and tid>0)and g.databaseManager.mailReader:getRowById(tid)local f=(row and row["mail_type"])or g.mailConst.MAIN_TYPE_SYSTEM if g.mailConst.MAIN_TYPE_SYSTEM==f then table.insert(a.list_sys,1,e)elseif g.mailConst.MAIN_TYPE_BATTLE==f
then table.insert(a.list_battle,1,e)elseif g.mailConst.MAIN_TYPE_PLAYER==f then table.insert(a.list_player,1,e)end table
.insert(a.list_all,1,e)end end end function onRpNodeRootChange(a,b)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_YOUJIAN,isShow=b})end function creatRpNode(a)a.rpNode_root=
RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_root:
setLeafCheckCallback(function()return a:isNewMail()end)a:getState()end _B(_M,"getState",1782)function isNewMail(a)local
b=0 for c,d in ipairs(a.list_all)do if d.read_time==0 then b=b+1 end end return b>0 end function setAllMailReadTime(a)
for b,c in ipairs(a.list_all)do if c.read_time==0 then c.read_time=123 end end a.rpNode_root:clearState()a:getState()end
end)_R("game/gamedata/MapManData",function(...)module(...,_SC"BindableData",_PS)MapManItem=_RM
"legionBattle.map.item.MapManItem"MapManScoreItem=_RM"legionBattle.map.item.MapManScoreItem"manInfoSimpleMap=nil
manInfoMap=nil scoreMap=nil canUseIndexTb=nil function ctor(a)super.ctor(a)a.manInfoSimpleMap={}a.manInfoMap={}a.
scoreMap={}a.canUseIndexTb={}end function createTimer(a)local b=g.timeManager:getServerTime()local c=g.timeUtil:
getToday0AmTimeStamp(b)a.refresh_rate={}for d,e in ipairs(a._randArmyConfig.refresh_rate)do local f,h,i=e[1],e[2],e[3]
local j=f/10000 while j<=h/10000-1 do c=c+i j=j+i/3600 table.insert(a.refresh_rate,c+math.random(10))end end table.
insert(a.refresh_rate,g.timeUtil:getToday0AmTimeStamp(b)+3600*24)end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_72}end function methodName(a)return g.netConst.CS_MAP_GET_MAN_INFO end _B(_M,"methodArgs",196)
function toString(a)return"MapManData"end function parseData(a,b)a._randArmyConfig=g.databaseManager.
randArmyConfigReader:getRowById(1)if next(b)==nil then return end a.user=b["user"]a.score=a.user["score"]or 0 a.stop_num
=a.user["stop_num"]or 0 local c={}for d,e in ipairs(g.databaseManager.randArmyPathReader:getAllIds())do table.insert(a.
canUseIndexTb,e)end for f,h in ipairs(b["army"])do local i=MapManItem:new()i:setData(a:getPointIndex(),h)i.key=h["pid"]
.."&"..h["serverid"]a.manInfoSimpleMap[i.key]=i end if a._fixRefresh==nil then a:push2FixedTimeRefreshData()a.
_fixRefresh=true end local j,k=g.databaseManager.randArmyConditionRewardReader:getScoreAndRewardByLevel(g.mainData.
userdata.level)for l,m in ipairs(j)do local n=MapManScoreItem:new()n:setData(l,m,k[l],false)a.scoreMap[l]=n end for o,p
in ipairs(a.user["va_score_reward"])do a.scoreMap[p].isGain=true end a:createTimer()a:addAutoRefreshTimer()end function
checkRewardRed(a)for b,c in ipairs(a.scoreMap)do if c.canGain==true and c.isGain==false then return true end end return
false end function checkManRed(a)if a:getManNum()>0 then return true else return false end end function checkRedPoint(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_72)then return false end sendNotification(g.
noteConst.NOTE_LEGION_BATTLE_SCORE_REWARD,{key="score",isShow=a:checkRewardRed()})sendNotification(g.noteConst.
NOTE_LEGION_BATTLE_MAN_NUM,{key="man",isShow=a:checkManRed()})end function addNewMan(a,b,c)if type(c)~="table"or c["pid"
]==nil or c["serverid"]==nil then return end a.manInfoSimpleMap=a.manInfoSimpleMap or{}if a.manInfoSimpleMap[c["pid"]..
"&"..c["serverid"]]then return end local d=MapManItem:new()d:setData(b,c)d.key=c["pid"].."&"..c["serverid"]a.
manInfoSimpleMap[d.key]=d a:removeUseIndex(b)return d end function addBigData(a,b,c)local d=b["pid"].."&"..b["serverid"]
if a.manInfoMap[d]then return end a.manInfoMap[d]=c end function removeUseIndex(a,b)for c,d in ipairs(a.canUseIndexTb)do
if d==b then table.remove(a.canUseIndexTb,c)end end end function fixedTimeRefreshData(a)a.score=0 a.stop_num=0 end
function addStopNum(a)a.stop_num=a.stop_num+1 end function getCanStopNum(a)local b=a._randArmyConfig.stop_limit-a.
stop_num if b>0 then return b else return 0 end end function getStopGoldTimes(a)if a:getCanStopNum()==0 then return a.
stop_num-a._randArmyConfig.stop_limit else return 0 end end function getStopGoldMaxTimes(a)local b=a._randArmyConfig.
stop_cost_gold local c=#b return b[c][1]end function checkStopGold(a)local b=a:getStopGoldTimes()local c=a:
getStopGoldMaxTimes()return b<c end function getStopGoldMoney(a)local b=a:getStopGoldTimes()local c=a._randArmyConfig.
stop_cost_gold for d,e in ipairs(c)do if b<e[1]then return e[2]end end end function getStopMaxNum(a)return a.
_randArmyConfig.stop_limit end function addScore(a,b)a.score=a.score+b a:checkRedPoint()end function delScore(a,b)a.
score=a.score-b end function getManNum(a)local b=0 for c,d in pairs(a.manInfoSimpleMap)do b=b+1 end return b end
function getManMaxNum(a)if a._randArmyConfig then return a._randArmyConfig.refresh_limit else return nil end end
function getSafeNum(a)return 1-a:getManNum()/a:getManMaxNum()end function addAutoRefreshTimer(a)if a:getManNum()<a.
_randArmyConfig.refresh_limit then a:_initAutoRefreshCdTimer()end end function _initAutoRefreshCdTimer(a)a:
_removeAutoRefreshCdTimer()if a._auto_refresh_cd_timer==nil then a._auto_refresh_cd_timer=g.timerManager:addTimer(a:
getAutoRefreshLessTime(),nil,function()a:_autoRefreshCdTimeFinished()end,1,nil,nil,0)end end function
_autoRefreshCdTimeFinished(a)a:autoRefresh()end _B(_M,"_removeAutoRefreshCdTimer",2559)function getAutoRefreshLessTime(a
)local b=g.timeManager:getServerTime()for c,d in ipairs(a.refresh_rate)do if b<d then return d-b,c end end a:
createTimer()return a:getAutoRefreshLessTime()end function autoRefresh(a)g.network:sendMsg(a:refreshMethodName(),
function(b,c)a:onAutoRefresh(b,c)end,{},true)end function getPointIndex(a)local b=math.random(#a.canUseIndexTb)local c=a
.canUseIndexTb[b]table.remove(a.canUseIndexTb,b)return c end function onAutoRefresh(a,b,c)local d=a:addNewMan(a:
getPointIndex(),b)if d then a:checkRedPoint()sendNotification(g.noteConst.NOTE_LEGION_ADD_NEW_MAN,{man=d})a:
addAutoRefreshTimer()end end function refreshMethodName(a)return g.netConst.CS_MAP_MAN_NEW_ARMY end function
getManMaxTime(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_72)then return 0 end if a:
getManMaxNum()==nil then return 0 end local b=a:getManMaxNum()-a:getManNum()if b==0 then return 0 else return a:
getLastManTime(b,g.timeManager:getServerTime())end end function getLastManTime(a,b,c)local d=0 for e,f in ipairs(a.
refresh_rate)do if c<f then c=f d=d+1 if d==b then return c end end end for g,h in ipairs(a:createNextTimer())do if c<h
then c=h d=d+1 if d==b then return c end end end end function createNextTimer(a)local b=g.timeManager:getServerTime()+
3600*24 local c={}local d=g.timeUtil:getToday0AmTimeStamp(b)for e,f in ipairs(a._randArmyConfig.refresh_rate)do local h,
i,j=f[1],f[2],f[3]local k=h/10000 while k<=i/10000-1 do d=d+j k=k+j/3600 table.insert(c,d+math.random(10))end end table.
insert(c,g.timeUtil:getToday0AmTimeStamp(b)+3600*24)return c end end)_R("game/gamedata/MillionQuizData",function(...)
module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"function toString(a)return"millionQuizData"end function
ctor(a)super.ctor(a)a.quickEnter=false a.enter=false a.msg={}end function getSData(a)local b=g.festivalManager and g.festivalManager:getDb(g.festivalConst.ACTIVITY_MILLIONQUIZ)return b and b:getRowById(1)or nil end function methodName(a)return g.netConst.CS_MILLIONQUIZ_GETINFO end
function parseData(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MILLIONQUIZ)then return end if g.
mainData.userdata.activity_answer_close then return end a.lastNum=b.lastNum a.answers=b.answers or 0 a.revive_num=b.
revive_num or 0 a.curQuestion=b.curQuestion a.curAnswer=b.curAnswer a.userAnswer=b.userAnswer a.nextQuestion=b.
nextQuestion local c=a:getSData()a.actTime=c.number*(c.time+c.interval)+c.last_rest_plus+c.redBag_time a.len=c.number a.
reviveMax=#c.resurgence a.oneDayTimes=#(c.open)a:initStateTb()a:initQuickEnter()a:refreshNotice()end function
initStateTb(a)local b=a:getSData()local c=g.timeManager:getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(c)a.
noticeTb={}a.stateTb={}for e=1,a.oneDayTimes do a.noticeTb[2*e-1]=d+b.open[e]-b.countdown a.noticeTb[2*e]=d+b.open[e]+a.
actTime a.stateTb[2*e-1]=d+b.open[e]a.stateTb[2*e]=d+b.open[e]+a.actTime end end function initQuickEnter(a)local b=a:
getSData()local c=g.timeManager:getServerTime()local d=2*a.oneDayTimes+1 for e=1,2*a.oneDayTimes do if c<a.noticeTb[e]
then d=e break end end a.noticeState=d end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_119}end function
refreshNotice(a)local b=a:getSData()local c=g.timeManager:getServerTime()local d=a.noticeState if a.noticeState%2==0
then a.quickEnter=true else a.quickEnter=false end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_MILLIONQUIZ,isOpen=a.quickEnter,isAct=true})sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{
key=g.menuConst.MAIN_TIPS_MENU_MILLIONQUIZ})if d~=2*a.oneDayTimes+1 then local e=function(...)a.noticeState=a.
noticeState+1 if a.noticeState%2==0 then if not a.curQuestion then local c=function(...)a:sendGetFirstQustion()end a.
firstQuestionTimer=g.timerManager:addTimer(math.floor(math.random()*(b.countdown-2))+1,nil,c,1,nil,nil,0)end end a:
refreshNotice()end a.noticeTimer=g.timerManager:addTimer(a.noticeTb[d]-c,nil,e,1,nil,nil,0)end end function
clearTurnData(a)a.answers=0 a.revive_num=0 a.curQuestion=nil a.curAnswer=nil a.userAnswer=nil a.nextQuestion=nil a.
finalPeople=nil a.msg={}end function clearProgressData(a)a.curQuestion=a.nextQuestion a.curAnswer=nil a.userAnswer=nil a
.nextQuestion=nil end function getQuickEnter(a)return a.quickEnter end function enter(a)a.enter=true end function
processTimeState(a)local b=a:getSData()local c=g.timeManager:getServerTime()local d local e local f local h=2*a.
oneDayTimes+1 for i=1,2*a.oneDayTimes do if c<a.stateTb[i]then h=i break end end if h%2==0 then local j=c-a.stateTb[h-1]
local k=b.number*(b.time+b.interval)if j<k then local l=math.floor(j/(b.time+b.interval))local m=j-l*(b.time+b.interval)
f=l+1 if m<b.time then d="answer"e=b.time-m else d="rest"e=b.time+b.interval-m end elseif j<k+b.last_rest_plus then f=b.
number d="extendRest"e=k+b.last_rest_plus-j else f=b.number d="end"e=a.actTime-j end else if h~=2*a.oneDayTimes+1 then d
="pre"e=a.stateTb[h]-c else d="over"e=0 end end if e~=0 then local n=function(...)a:refreshState();end a.stateTimer=g.
timerManager:addTimer(e,nil,n,1,nil,nil,0)else a.stateTimer=nil end a.state=d a.progress=f a.phase=h end function
clearTimeState(a)if a.stateTimer then g.timerManager:removeTimer(a.stateTimer)end end function refreshState(a)local b=0
local c=a:getSData()if a.state=="pre"then a.phase=a.phase+1 a.state="answer"a.progress=1 b=c.time elseif a.state==
"answer"then a.state="rest"b=c.interval elseif a.state=="rest"then a:clearProgressData()if a.progress==a.len then a.
state="extendRest"b=c.last_rest_plus else a.state="answer"a.progress=a.progress+1 b=c.time end elseif a.state==
"extendRest"then a.state="end"b=c.last_rest_plus elseif a.state=="end"then a.phase=a.phase+1 if a.phase~=2*a.oneDayTimes
+1 then a.state="pre"b=a.stateTb[a.phase]-a.stateTb[a.phase-1]else a.state="over"end a:clearTurnData()end
sendNotification(g.noteConst.MILLIONQUIZ_STATE_CHG)if b~=0 then local d=function(...)a:refreshState();end a.stateTimer=g
.timerManager:addTimer(b,nil,d,1,nil,nil,0)else a.stateTimer=nil end end function leave(a)a.enter=false end function
onGetMsg(a,b)a.msg=b if b.id==a.len then a.lastNum=b.num a.finalPeople=b.num end sendNotification(g.noteConst.
MILLIONQUIZ_GET_PEOPLE_NUM_MSG)end function onGetRedBagNotice(a,b)a.eId=b.eid sendNotification(g.noteConst.
MILLIONQUIZ_REDBAG_NOTICE)end function sendEnter(a,b)g.network:sendMsg(g.netConst.CS_MILLIONQUIZ_ENTER,function(c,d)a:
onSendEnter(c,b)end,{})end function onSendEnter(a,b,c)a.lastNum=b.lastNum a.answers=b.answers or 0 a.revive_num=b.
revive_num or 0 a.curQuestion=b.curQuestion a.curAnswer=b.curAnswer a.userAnswer=b.userAnswer a.nextQuestion=b.
nextQuestion g.network:regPushCallback(g.netConst.SC_MILLIONQUIZ_MESSAGE,function(b)a:onGetMsg(b)end)g.network:
regPushCallback(g.netConst.SC_MILLIONQUIZ_REDBAG,function(b)a:onGetRedBagNotice(b)end)if c then c()end end function
sendLeave(a)g.network:sendMsg(g.netConst.CS_MILLIONQUIZ_LEAVE,function(b,c)a:onSendLeave(b,c)end,{})end function
onSendLeave(a,b,c)g.network:removePushCallback(g.netConst.SC_MILLIONQUIZ_MESSAGE)g.network:removePushCallback(g.netConst
.SC_MILLIONQUIZ_REDBAG)end function sendGetFirstQustion(a)g.network:sendMsg(g.netConst.CS_MILLIONQUIZ_GET_FIRST_QUESTION
,function(b,c)a:onSendGetFirstQustion(b,c)end,{})end function onSendGetFirstQustion(a,b,c)a.curQuestion=b.curQuestion
end function sendAnswer(a,b,c)g.network:sendMsg(g.netConst.CS_MILLIONQUIZ_ANSWER,function(d,e)a:onSendAnswer(d,b,c,e)end
,{b})end function onSendAnswer(a,b,c,d)if b.ret=="ok"then a.curAnswer=b.curAnswer a.userAnswer=c a.nextQuestion=b.
nextQuestion if a.curAnswer==a.userAnswer then a.answers=a.answers+1 end if d then d()end elseif b.ret=="timeOut"then g.
alertSuspend:showAlert(lang("translate_1366"))end end function sendGetReward(a,b)g.network:sendMsg(g.netConst.
CS_MILLIONQUIZ_GET_REWARD,function(c,d)a:onSendGetReward(c,b)end,{})end function onSendGetReward(a,b,c)g.rewardManager:
addRewardsByFixTb(c,false)g.rewardListInfoManager:showInfo(c)g.moduleManager.close(g.panelNameConst.
millionQuizCompletePanel)end function sendRevive(a,b,c)local cost=tonumber(b)or 0 if cost>=(g.mainData.userdata.gold or 0)then g.alertSuspend:showAlert(
lang("world_team_23"))return end g.network:sendMsg(g.netConst.CS_MILLIONQUIZ_REVIVE,function(d,e)a:onSendRevive(d,cost,c)
end,{})end function onSendRevive(a,b,c,d)if b and b.ret=="ok"then a.answers=(a.answers or 0)+1 a.revive_num=(a.revive_num or 0)+1 g.mainData
.userdata:delGoldRecharge(tonumber(c)or 0)a.nextQuestion=b.nextQuestion elseif b and b.ret=="timeOut"then g.alertSuspend:showAlert(lang(
"translate_1367"))end if d then d()end end function sendRobRedBag(a)g.network:sendMsg(g.netConst.CS_ENVELOPE_OPEN,
function(b)a:onSendRobRedBag(b,a.eId)end,{a.eId,0})end function onSendRobRedBag(a,b,c)g.moduleManager.close(g.
panelNameConst.millionQuizRedBagPanel)if b.gold_gotten>0 then local d=g.mainData.userdata if b.gold_gotten>0 then b.
gottenGold=b.gold_gotten d:addGoldRecharge(b.gottenGold)end local e=function(a,b)return a.gold>b.gold end table.sort(b.
recv_list,e)b.fight_force=666 b.level=66 b.quality=6 b.uname=lang("translate_1368")b.utid=14 b.vip=6 g.moduleManager.
open(g.panelNameConst.envelopeFetchListPanel,{data=b,isPlayMotion=true})else g.alertSuspend:showAlert(lang(
"translate_1369"))end end function createTimeStr(a,b)return string.format("%02d:%02d",math.floor((b/60)%60),b%60)end end
)_R("game/gamedata/MineCsData",function(...)module(...,seeall("game.gamedata.base.BaseMineData"),_PS)_toStringName=
"mineCsData"_csMethodConst="CS_MINECS_GET_SELF_INFO"_openSwitchNode="NODE_93"_campaignMenuKey=
"MAIN_TIPS_MENU_KUAFUZIYUANKUANG"_beAttackedPushConst="SC_MINECS_BE_ATTACKED"_newEnemyPushConst="SC_MINECS_NEW_ENEMY"
function ctor(a)a.teamId=0 end function parseData(a,b)if g.mainData.userdata.world_mine_close then return end a.
bNewEnemy=false a._isRedPoint=true a.noticeTime=0 if type(b)~="table"then return end a.teamId=b.teamId or 0 for c,d in
ipairs(type(b.selfInfo)=="table"and b.selfInfo or{})do local pr=g.databaseManager.mineCsPageReader:getRowById(d.page)d.
templateId=pr and pr.mine_ids and pr.mine_ids[d.position]local e=d.templateId and g.databaseManager.mineCsPropReader:
getRowById(d.templateId)if e and e.capture_type==1 then a._isRedPoint=false a.noticeTime=a:calMineFinishTime(d.
begin_time,d.extend_num,e.default_time,e.final_protect_time)break end end a.mine_notice=a._isRedPoint a:
_regMinePushCallbacks()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_KUAFUZIYUANKUANG,isShow=false,isAct=true,isOpen=true})end function getMineFinishTime(a)if a.isok and g.
timeManager:getServerTime()<a.noticeTime then return a.noticeTime end return 0 end end)_R("game/gamedata/MineData",
function(...)module(...,seeall("game.gamedata.base.BaseMineData"),_PS)_toStringName="mineData"_csMethodConst=
"CS_MINE_GET_SELF_INFO"_openSwitchNode="NODE_26"_campaignMenuKey="CAMPAIGN_MINE"_beAttackedPushConst=
"SC_MINE_BE_ATTACKED"_newEnemyPushConst="SC_MINE_NEW_ENEMY"_blockInAppleReview=true function parseData(a,b)a.bNewEnemy=
false a._isRedPoint=true if type(b)~="table"then return end a.finishTime={0,0}for c,d in ipairs(type(b.selfInfo)==
"table"and b.selfInfo or{})do d.templateId=g.databaseManager.minePageReader:getRowById(d.page).mine_ids[d.position]local
e=g.databaseManager.minePropReader:getRowById(d.templateId)if e.capture_type==1 then a._isRedPoint=false a.finishTime[1]
=a:calMineFinishTime(d.begin_time,d.extend_num,e.default_time,e.final_protect_time)elseif e.capture_type==2 then a.
finishTime[2]=a:calMineFinishTime(d.begin_time,d.extend_num,e.default_time,e.final_protect_time)end end a.mine_notice=a.
_isRedPoint a:_regMinePushCallbacks()end function getMineFinishTime(a)if a.isok then local b={}local c=g.timeManager:
getServerTime()for d=1,2 do b[d]=c<a.finishTime[d]and a.finishTime[d]or 0 end return b end return{0,0}end end)_R(
"game/gamedata/MonthCardData",function()return function(...)module(...,seeall("core.BindableData"),package.seeall)RpNode
=require("game.struct.redPoint.RpNode")function addBindable(self)g.mainData.userdata:bindSetter("va_recharge",self.
updateCardData,self)end function methodName(self)return g.netConst.CS_ACTIVITY_MONTH_CARD end function methodArgs(self)
return{}end function toString(self)return"MonthCardData"end function ctor(self)super.ctor(self)self:regScUpdateUser()end
function parseData(self,data)self:initMonthCardData(data)end function regScUpdateUser(self)local fun=function(ret)self:
updateCardData(ret)end g.network:ins():regPushCallback(g.netConst.SC_ACTIVITY_MONTH_CARD_UPDATE,fun)end function
initMonthCardData(self,data)local data2=g.databaseManager.activityReader:getInfoById(g.activityConst.ACTIVITY_20)if g.
mainData.openSwitchData:isAlreadyOpen(data2["function_node_id"])~=true then return end self.monthCardInfo={}if type(data
)~="table"then return end for k,v in pairs(data)do local temp={}temp.id=self:getCardType(tonumber(k))temp.card_id=v.
card_id temp.end_time=v.end_time local time=temp.end_time-g.timeManager:getServerTime()temp.less_day=g.timeUtil:
getFormatPassDay(time)temp.is_bought=true temp.receive_time=v.receive_time temp.isreceived=g.timeUtil:checkTimeIsToday(
temp.receive_time)temp.dailyReward=g.databaseManager.payReader:getDailyReward(temp.card_id)temp.days=g.databaseManager.
payReader:getRewardDays(temp.card_id)temp.stall=g.databaseManager.payReader:getStallById(temp.card_id)temp.canbuy_repeat
=false if self:getIsExaMain()==true then temp.canbuy_repeat=true end if temp.id~=nil then self.monthCardInfo[temp.id]=
temp end end for i=1,2 do if self.monthCardInfo[i]==nil then self.monthCardInfo[i]={}self.monthCardInfo[i].is_bought=
false local card_id=self:getCardIdByType(i)self.monthCardInfo[i].canbuy_repeat=false if self:getIsExaMain()==true then
self.monthCardInfo[i].canbuy_repeat=true end if card_id then self.monthCardInfo[i].days=g.databaseManager.payReader:
getRewardDays(card_id)end end end sendNotification(g.noteConst.NOTE_BUY_CARD_SUCCESS)Logger.showInfo(
"self.monthCardIn--fo  %s",self.monthCardInfo)self:push2FixedTimeRefreshData()end function fixedTimeRefreshData(self)
self:resetState()self:updateRedState()end function updateCardData(self,ret)Logger.showInfo("updateCardDataret--%s",ret)
local temp={}temp.id=self:getCardType(tonumber(ret.card_id))temp.card_id=ret.card_id temp.end_time=ret.end_time local
time=temp.end_time-g.timeManager:getServerTime()temp.less_day=g.timeUtil:getFormatPassDay(time)temp.is_bought=true temp.
receive_time=ret.receive_time temp.isreceived=g.timeUtil:checkTimeIsToday(temp.receive_time)temp.dailyReward=g.
databaseManager.payReader:getDailyReward(temp.card_id)temp.stall=g.databaseManager.payReader:getStallById(temp.card_id)
local addRechargeNum=0 if temp.stall==9 then addRechargeNum=200 elseif temp.stall==12 then addRechargeNum=400 end g.
mainData.userdata.gold_recharge_monthCard=g.mainData.userdata.gold_recharge_monthCard+addRechargeNum temp.canbuy_repeat=
false if self:getIsExaMain()==true then temp.canbuy_repeat=true end self.monthCardInfo[temp.id]=temp sendNotification(g.
noteConst.NOTE_BUY_CARD_SUCCESS)sendNotification("MonthCardData.updateCardData")end function resetReceived(self)self:
updateRedState()end function getCardDataByCardId(self,cardId)if self.monthCardInfo~=nil then for k,v in pairs(self.
monthCardInfo)do if v.card_id==tonumber(cardId)then return v end end end return nil end function setReceived(self,data)
Logger.showInfo("setReceived--%s",data)if self.monthCardInfo~=nil then self.monthCardInfo[data.id].isreceived=true self.
monthCardInfo[data.id].receive_time=g.timeManager:getServerTime()end Logger.showInfo("self.monthCardInfo[data.id]--%s",
self.monthCardInfo)self:updateRedState()end function getCardDataByStall(self,stall)if self.monthCardInfo~=nil then for k
,v in pairs(self.monthCardInfo)do if v.stall==tonumber(stall)then return v end end end return nil end function
updateRedState(self)Logger.showInfo("cccself.monthCardInfoddd--%s",self.monthCardInfo)local red=false for k,v in pairs(
self.monthCardInfo)do if v.isreceive==false and v.is_bought==true then red=true end end if red==false then g.
actRedPointManager.rpNodes[g.activityConst.ACTIVITY_20]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.
ACTIVITY_20)end end function checkRedPointOfCard(self)local nodeId=g.databaseManager.activityReader:getNodeIdById(g.
activityConst.ACTIVITY_20)if not g.mainData.openSwitchData:isAlreadyOpen(nodeId)then return false end if self.
monthCardInfo~=nil then for i,v in ipairs(self.monthCardInfo)do if v.isreceived==false and v.is_bought==true then return
true end end else return false end end function getOpenSwitchEnums(self)return{g.databaseManager.activityReader:
getNodeIdById(g.activityConst.ACTIVITY_20)}end function getCardType(self,id,flag)if g.databaseManager.payReader:
getCurIdIsLongCard(id)==true then return g.activityConst.CARD_TYPE_LONG end if g.databaseManager.payReader:
getCurIdIsMonthCard(id)==true then return g.activityConst.CARD_TYPE_MONTH end end function getCardIdByType(self,type)if
type==g.activityConst.CARD_TYPE_MONTH then return g.databaseManager.payReader:getMonthCardId(g.SDKUtil.getPL())elseif
type==g.activityConst.CARD_TYPE_LONG then return g.databaseManager.payReader:getLongCardId(g.SDKUtil.getPL())end end
function getCardIdByPlatform(self)end function getIsExaMain(self)return g.SDKUtil.getAppleReviewState()end function
getIsOpenBigCard(self)return self.monthCardInfo[2].is_bought end end end,true)_R("game/gamedata/MsgBoardData",function(
...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"MsgBoardConst=g.msgBoardConst WORLD_CHANNEL=
MsgBoardConst.WORLD_CHANNEL PERSON_CHANNEL=MsgBoardConst.PERSON_CHANNEL function toString(a)return"MsgBoardData"end
function initData(a)a._personMsgData={}a.configData=g.databaseManager.soloConfigReader:getRowById(1)g.network:
regPushCallback(g.netConst.SC_MSGBOARD_GET_PERSON_MSG,function(b)a:onGetPersonMsg(b)end)end function onGetPersonMsg(a,b)
table.insert(a._personMsgData,b)sendNotification(g.noteConst.MSGBOARD_MSG_CHANGE,CS_PERSON_CHANNEL)sendNotification(g.
noteConst.MSGBOARD_GET_PERSON_RP)end end)_R("game/gamedata/NationalWarData",function()return function(...)module(...,
seeall("core.BindableData"),package.seeall)function ctor(self)self.info={}self.info_changed=false self.
city_state_changed=false self.national_end=false self.national_not_open=false self.national_no_team=false self.
national_exchange_first_info=nil self.national_exchange_sec_info=nil self.national_city_id=nil self:regPush()end
function getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_161}end function methodName(self)return g.netConst.
CS_NATIONAL_WAR_GETINFO end function nationalWarIsOpen(self)if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_161)then return false end if g.mainData.userdata.country_war_close then return false end if self.
national_not_open or self.national_no_team then return false end return true end function parseData(self,data)if data==
"not open"then self.national_not_open=true Logger.showWarning("国战未开启！")return end if data=="end"then self.national_end=
true Logger.showWarning("国战未开启！")return end if data=="no team"then self.national_no_team=true Logger.showWarning(
"国战未开启！")return end self:push2FixedTimeRefreshData()if not self:nationalWarIsOpen()then Logger.showWarning("国战未开启！")
return end self.info_changed=false self.city_state_changed=false self.info=data self.info.flag_for_client=true self.
gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",self._rechargeChange,self)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,self)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,self.onRechargeAccum,self)end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_NATIONAL_WAR,isOpen=true})end function _rechargeChange(self)if
not self:nationalWarIsOpen()then Logger.showWarning("国战未开启！")return end end function onRechargeAccum(self,data)if not
self:nationalWarIsOpen()then Logger.showWarning("国战未开启！")return end end function fixedTimeRefreshData(self)if not self:
nationalWarIsOpen()then Logger.showWarning("国战未开启！")return end self:resetState()local info=self.info self:setInfo(info)
self.info_changed=true end function getInfoChanged(self)return self.info_changed end function getInfo(self)return self.
info end function setInfo(self,info)self.info=info end function regPush(self)g.network:regPushCallback(
"re.countrywar.city",function(ret)self:onCityStateChange(ret)end)g.network:regPushCallback("re.countrywar.reward",
function(ret)self:onCityReward(ret)end)end function onCityReward(self,ret)if not self:nationalWarIsOpen()then Logger.
showWarning("国战未开启！")return end g.rewardManager:addRewardsByFixTb(ret,true)end function onCityStateChange(self,ret)if
not self:nationalWarIsOpen()then Logger.showWarning("国战未开启！")return end if ret.my_country_id~=self.info.user.country_id
then return end local info=ret.info local my_sign=g.mainData.userdata.pid..g.mainData.userdata.server_id if tostring(
my_sign)==tostring(info[1].sign)then return end for i,v in ipairs(info)do self.info.allCity[tonumber(v.city_id)].
defend_member_num=v.defend_member_num self.info.allCity[tonumber(v.city_id)].declare_member_num=v.declare_member_num
self.info.allCity[tonumber(v.city_id)].city_id=v.city_id self.info.allCity[tonumber(v.city_id)].country_id=v.country_id
sendNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,{city_id=v.city_id})end end function getDbCityData(
self)if self.dbCityData then return self.dbCityData end local db=g.databaseManager.nationalWarCityReader local ids=db:
getAllIds()local datas={}for k,v in ipairs(ids)do local data=db:getRowById(v)table.insert(datas,data)end self.dbCityData
=datas return datas end function getDbConfigData(self)if self.dbConfigData then return self.dbConfigData end self.
dbConfigData=g.databaseManager.nationalWarCityConfigReader:getRowById(1)return self.dbConfigData end function
getNationalWarOpenTime(self)local config=self:getDbConfigData()local exist_time=config["exist_time"]local date=
exist_time[1][1]local time=string.format("%06d",exist_time[1][2])local year=tonumber(string.sub(date,1,4))local mon=
tonumber(string.sub(date,5,6))local day=tonumber(string.sub(date,7,8))local hour=tonumber(string.sub(time,1,2))local min
=tonumber(string.sub(time,3,4))local sec=tonumber(string.sub(time,5,6))return g.timeUtil:getTimeByDate({year=year,month=
mon,day=day,hour=hour,min=min,sec=sec})end function getNationalWarEndTime(self)local config=self:getDbConfigData()local
last_time=config["last_time"]local now_time=g.timeManager:getServerTime()local open_time=self:getNationalWarOpenTime()
local time_diff=now_time-open_time local cycle=math.ceil(time_diff/last_time)return self:getNationalWarOpenTime()+
last_time*cycle end function getNationalWarOpenCycle(self)local config=self:getDbConfigData()local last_time=config[
"last_time"]local now_time=g.timeManager:getServerTime()local open_time=self:getNationalWarOpenTime()local time_diff=
now_time-open_time return math.ceil(time_diff/last_time)end function getNationalWarLeftTime(self)return self:
getNationalWarEndTime()-g.timeManager:getServerTime()end function getExchangeFirstInfo(self)return self.
national_exchange_first_info end function getExchangeSecInfo(self)return self.national_exchange_sec_info end function
setExchangeFirstInfo(self,data)self.national_exchange_first_info=data end function setExchangeSecInfo(self,data)self.
national_exchange_sec_info=data end function setNationalWarCityId(self,city_id)self.national_city_id=city_id end
function getNationalWarCityId(self)return self.national_city_id end function checkNationalWarRP(self)if not self:
nationalWarIsOpen()then Logger.showWarning("国战未开启！")return false end return false end function canDelacreOrDefend(self)
if not self:nationalWarIsOpen()then Logger.showWarning("国战未开启！")return false end if self.national_end then return false
end if type(self.info)~="table"or type(self.info.allCity)~="table"then return false end for k,v in pairs(self.info.
allCity)do if type(v)=="table"and(v.can_declare==1 or v.can_defend==1)then return true end end return false end end end,
true)_R("game/gamedata/NationalWarTaskData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.info={}a.
info_changed=false a.flag_for_client=false a.get_task_info_time=0 end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_161}end function checkIsOpen(a)if g.mainData.userdata.country_war_close then return false end
return g.timeManager:getServerTime()>=1625443200 end _B(_M,"isFunctionOpen",264,"methodName",320)function parseData(a,b)
if not hasNotification(g.noteConst.TOP_LAYER_CHANGE,a)then regNotification(g.noteConst.TOP_LAYER_CHANGE,a.topLayerChange
,a)end if b=="no team"then Logger.showWarning("国战未开启！")return end a:push2FixedTimeRefreshData()if not g.mainData.
nationalWarData:nationalWarIsOpen()then Logger.showWarning("国战未开启！")return end a.info_changed=false a.info=b
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_NATIONAL_WAR,isOpen=true,isShow=a:
checkNationalWarRP()})sendNotification(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE)end function
fixedTimeRefreshData(a)if not g.mainData or not g.mainData.nationalWarData or not g.mainData.nationalWarData:
nationalWarIsOpen()then return end end _B(_M,"getInfoChanged",87,"getInfo",86)function topLayerChange(a)if not g.
mainData or not g.mainData.nationalWarData or not g.mainData.nationalWarData:nationalWarIsOpen()then Logger.showWarning(
"国战未开启！")return end if g.moduleManager.getTopPanelOrSceneName()~=g.sceneNameConst.mainScene then return end local b=g.
timeManager:getServerTime()if(b-a.get_task_info_time)<60 then return end g.network:sendMsg(g.netConst.
CS_NATIONAL_WAR_TASK_GETINFO,function(b,c)a.get_task_info_time=g.timeManager:getServerTime()if b=="no team"then Logger.
showWarning("国战未开启！")return end local d=a.info d=b a.flag_for_client=(not a.flag_for_client)and true or false a:setInfo(
d)end,{})end function setInfo(a,b)a.info=b sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_NATIONAL_WAR,isOpen=true,isShow=a:checkNationalWarRP()})sendNotification(g.nationalWarConst.
NATIONAL_WAR_TASK_STATE_CHANGE)end function getDbCityData(a)if a.dbCityData then return a.dbCityData end local b=g.
databaseManager.nationalWarTaskReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table
.insert(d,h)end a.dbCityData=d return d end function canGetReward(a)if not a:checkIsOpen()then return false end if not g
.mainData.nationalWarData:nationalWarIsOpen()then Logger.showWarning("国战未开启！")return false end for b,c in pairs(a.info)
do local d=c.state if d==2 then return true end end return false end function checkNationalWarRP(a)return a:
canGetReward()end end)_R("game/gamedata/OpenSwitchData",function(...)module(...,_SC"BindableData",_PS)_isTM=false _B(_M,
"_db",2140,"_mainData",2141,"_noteConst",2143,"_netConst",2142)function ctor(a)super.ctor(a)a.dicAlreadyOpen=a.
dicAlreadyOpen or{}regNotification(a:_noteConst().TASK_CHANGE_NOTE,a.taskChangeHandler,a)regNotification(a:_noteConst().
COPY_CHANGE_NOTE,a.copyChangeHandler,a)end function addBindable(a)a._curLevel=a:_mainData().userdata.level a:_mainData()
.userdata:bindSetter("level",a.openSwitchByLvl,a)a:_mainData().userdata:bindSetter("vip",a.openSwitchByVip,a)end
function isAlreadyOpen(a,b,c)if not a.dicAlreadyOpen then return false end local d=a.dicAlreadyOpen[b]or false if c and
d==false then local e=a:_db().openSwitchReader:functionPreOpenTips(b)g.alertSuspend:showAlert(e)end return d end
function allOpenStep(a)local b={}for c,d in ipairs(a.dicAlreadyOpen)do b[c]=d end return b end function
taskChangeHandler(a,b)local c=a:_db().openSwitchReader:getAllDataIdsByTaskId(b.data)a:openSwitchFunction(c,true)end
function copyChangeHandler(a,b)local c=a:_db().openSwitchReader:getAllDataIdsByCopyId(b.data)a:openSwitchFunction(c)end
function openSwitchByLvl(a,b)local c=a:_db().openSwitchReader:getAllDataIdsByLevelGap(a._curLevel,b)a:
openSwitchFunction(c)a._curLevel=a:_mainData().userdata.level end function openSwitchByVip(a)local b=a:_mainData().
userdata.vip local c={}local d=a:_db().openSwitchReader:getAllIds()for e,f in ipairs(d)do if not a:isAlreadyOpen(f)then
local g=a:_db().openSwitchReader:getInfoById(f)if g["vip"]and b>=g["vip"]then table.insert(c,f)end end end a:
openSwitchFunction(c)end function openSwitchFunction(a,b,c)local d={}for e,f in pairs(b)do if not a:isAlreadyOpen(f)then
a:openStep(f)table.insert(d,f)end end if#d>0 then sendNotification(a:_noteConst().OPENSWITCH_OPEN_NOTE,d)if c then
sendNotification(a:_noteConst().OPENSWITCH_TASK_OPEN_NOTE)end end end function openStep(a,b)a.dicAlreadyOpen[b]=true;end
function methodName(a)return a:_netConst().CS_OPENSWITCH_GETSWITCH end function parseData(a,b)a.dicAlreadyOpen={}for c,d
in pairs(b)do a:openStep(d)end end end)_R("game/gamedata/PassCityData",function(...)module(...,_SC"BindableData",_PS)
PassCityConst=_RC"PassCityConst"PassCityHeroDto=_RS"passCity.PassCityHeroDto"RpNode=_RS"redPoint.RpNode"function
methodName(a)return g.netConst.CS_PASSCITY_GET_INFO end _B(_M,"methodArgs",37)function toString(a)return"PassCityData"end function ctor(a)super.ctor(a)a.elite_buy_attack_num=0 a.elite_attack_num=0 a.elite_max_layer=0 a.elite_cur_layer=0 a.bought_challenge_num=0 a.highest_point=0 a.recover_num=0 a.recover_num_free=0 a._passCityHeroDtos={}end function parseData(a,b)if type(b)~="table"or next(b)==nil then return end Logger.showInfo(
"used_num--%s---%s",b.stage,b)if a.used_num~=nil and not a.needRefresh then a.used_num=tonumber(b.attack_num)a.
recover_num=tonumber(b.recover_num)a.bought_challenge_num=tonumber(b.buy_attack_num)return end a._passCityHeroDtos={}a.
max_no_kill_layer=tonumber(b.max_no_kill_layer)a.highest_point=tonumber(b.max_layer)a.today_start_point=tonumber(b.
begin_layer)+1 a.used_num=tonumber(b.attack_num)a.recover_num=tonumber(b.recover_num)a.recover_num_free=tonumber(b.
recover_num_free)a.bought_challenge_num=tonumber(b.buy_attack_num)a.elite_attack_num=tonumber(b.elite_attack_num)a.
elite_buy_attack_num=tonumber(b.elite_buy_attack_num)a.elite_max_layer=tonumber(b.elite_max_layer)a.elite_cur_layer=
tonumber(b.elite_cur_layer)if tonumber(b.stage)==1 then a.state=PassCityConst.STATE_ON_BATTLE else a.state=PassCityConst
.STATE_PREPARE end a:addRewardOfQuit(b.end_layer)if b.now_layer==0 then a.cur_point=tonumber(b.now_layer)+1 else if a:
getInfoByPointId(b.now_layer).is_box==1 then local c=false for d,e in pairs(b.va_box)do if e==b.now_layer then c=true
end end if c==true then a.cur_point=tonumber(b.now_layer)+1 else a.cur_point=tonumber(b.now_layer)if a.state==
PassCityConst.STATE_ON_BATTLE then a.state=PassCityConst.STATE_BOX end end else a.cur_point=tonumber(b.now_layer)+1 end
end a.cur_pass_point_num=0 if g.databaseManager.passCityReader:getTotalPointsNum()<a.cur_point then a.gothrough=true
else a.cur_point_info=a:getInfoByPointId(a.cur_point)end a.cur_start_point=b.begin_layer+1 a:_parseHeroSortList(b.
va_list)a:_parsePosition(b.va_position)a:_parseHeroInfo(b.va_team)a:sortHeroDto()a:_parseBoxInfo(b.va_box)a:
setChooseFirst()a:resetTotalRecoverNumFree()a:resetRedPoint()if not a.needRefresh then a:push2FixedTimeRefreshData()end
a.needRefresh=false end function isCanSweep(a)if a.cur_point<=a.max_no_kill_layer and a:isMaxLayerToday()==true and a:
getIsGoThrough()~=true then return true else return false end end function isMaxLayerToday(a)local b=g.mainData.
passCityData:getTodayPassPointNum()local c=g.databaseManager.passCityConfigReader:getRowById(1)local d=c.city_num_limit
if b>=d then return false end return true end function addRewardOfQuit(a,b)if b<=0 then return end local c=a:
getInfoByPointId(b)g.rewardManager:addRewardsByFixTb(c["final_reward"],false)end function fixedTimeRefreshData(a)a.
used_num=0 a.bought_challenge_num=0 a.elite_attack_num=0 a.elite_buy_attack_num=0 end function _parsePosition(a,b)a.
_posMap={}if b then for c,d in pairs(b)do a._posMap[d]=tonumber(c)end end end function _parseHeroSortList(a,b)a.
_sortList={}b=b or{}for c,d in pairs(b)do a._sortList[tonumber(c)]=tonumber(d)end end function getHeroSortList(a)return
a._sortList end function getPosMap(a)return a._posMap end function getFormationPosMap(a)return a._posMap end function
getHeroInfoByHid(a,b)for c,d in pairs(a._passCityHeroDtos)do if d.hid==b then return d.heroInfo end end Logger.
showFatal("PassCityDatavv"..b)return nil end function getHeroDtoByHid(a,b)for c,d in pairs(a._passCityHeroDtos)do if d.
hid==b then return d end end return nil end function _parseHeroInfo(a,b)if not b["arrHero"]then return end local c={}c[
"dress_id"]=b["dress_id"]a._heroArr=b["arrHero"]for d,e in pairs(a._heroArr)do local f=PassCityHeroDto:new()f:resetData(
e,c)local g=a:getHeroSortList()Logger.showInfo("sort_temp--%s",g)for h,i in pairs(g)do if f.hid==i then f.index_pos=h
end end a._passCityHeroDtos[d]=f end end function sortHeroDto(a)table.sort(a._passCityHeroDtos,a.sortHeroInfo)end
function sortHeroInfo(a,b)local c=a.is_dead local d=b.is_dead if c==false and d==true then return true elseif c==true
and d==false then return false else local e=tonumber(a.hero_fight_force)or 0 local f=tonumber(b.hero_fight_force)or 0 if e~=f then return e>f else
return(tonumber(a.index_pos)or 0)<(tonumber(b.index_pos)or 0)end end end function setHeroHpAndRage(a,b)Logger.showInfo("setHeroHpAndRage--")for c,d in
pairs(a._passCityHeroDtos)do for e,f in pairs(b)do if tonumber(d.hid)==tonumber(e)then d.curHp=f.curHp d.curRage=f.
curRage if tonumber(f.curHp)==0 then d.is_dead=true d.is_choosed=false end end end end a:sortHeroDto()end function
getTeamInfo(a)return a._passCityHeroDtos end function getChoosedNum(a)local b=0 for c,d in pairs(a._passCityHeroDtos)do
if d.is_choosed==true then b=b+1 end end return b end function resetOnteamHeroAfterBattle(a)if a.cur_point_info.
battle_num==1 or a:getChoosedNum()>a.cur_point_info.battle_num then a:setChooseFirst()else local b=#(a:getChooseHeroIds(
))local c=a.cur_point_info.battle_num local d=0 for e,f in pairs(a._passCityHeroDtos)do if f.is_dead==false and f.
is_choosed==false and(c-b)>d then f.is_choosed=true d=d+1 end end end end function setChooseFirst(a)local b=false for c,
d in pairs(a._passCityHeroDtos)do d.is_choosed=false if d.is_dead==false and b==false then d.is_choosed=true b=true end
end end function getChooseHeroIds(a)local b={}for c,d in pairs(a._passCityHeroDtos)do if d.is_choosed==true then b[#b+1]
=d.hid end end return b end function setChooseFlag(a,b,c)a._passCityHeroDtos[b].is_choosed=c end function
teamPos2FormationPos(a,b)local c={}c[2]=4 c[3]=1 c[5]=5 c[6]=2 c[8]=6 c[9]=3 return c[b]end function
formationPos2TeamPos(a,b)local c={}c[1]=3 c[2]=6 c[3]=9 c[4]=2 c[5]=5 c[6]=8 return c[b]end function
getMaxBuyChallengeNum(a)local b=g.databaseManager.passCityConfigReader:getRowById(1)return b.buy_fight_limit end
function isSweepOpen(a)local b=g.databaseManager.passCityConfigReader:getRowById(1)if g.mainData.userdata.level>=b.
saodang_open_lv then return true,b.saodang_open_lv end return false,b.saodang_open_lv end function
getCurBuyChallengeNum(a)return a.bought_challenge_num end function addCurBuyChallengeNum(a)a.bought_challenge_num=a.
bought_challenge_num+1 end function getChallengeNum(a)if a.used_num==nil then return 0 end Logger.showInfo(
"getChallengeNum--%s--%s---%s",g.databaseManager.vipReader:getPassCityMaxNum(g.mainData.userdata.vip),a.used_num,a.
bought_challenge_num)return g.databaseManager.vipReader:getPassCityMaxNum(g.mainData.userdata.vip)-a.used_num+a.
bought_challenge_num end function getChallengePrice(a)local b=g.databaseManager.passCityConfigReader:getRowById(1)local
c=a:getCurBuyChallengeNum()local d=b.buy_fight_num Logger.showInfo("getRaffleLimitRefreahPrice--%s",d)for e,f in pairs(d
)do if c<=f[1]then return f[2]end end return d[#(d)][2]end function getInfoByPointId(a,b)return g.databaseManager.
passCityReader:getInfoById(b)end function getCurPoint(a)return a.cur_point end function getCurStartPoint(a)return a.
cur_start_point end function getThisGuanStartPoint(a)return(math.ceil(a.cur_point/6)-1)*6+1 end function
getTodayStartPoint(a)return a.today_start_point end function getThisTimePassPointNum(a)return a.this_pass_by_end end
function getTodayPassPointNum(a)Logger.showInfo("self.cur_point - self.today_start_point--%s,%s",a.cur_point,a.
today_start_point)return a.cur_point-a.today_start_point end function getHighestPoint(a)if a.cur_point-1>a.highest_point
then a.highest_point=a.cur_point end return a.highest_point end function getTodayMaxPoint(a)local b=g.databaseManager.
passCityConfigReader:getRowById(1)local c=b.city_num_limit local d=a:getTodayStartPoint()+c if g.databaseManager.
passCityReader:getTotalPointsNum()<d then d=g.databaseManager.passCityReader:getTotalPointsNum()end return d end
function getCurPointInfo(a)return a.cur_point_info end function getState(a)return a.state end function setState(a,b)a.
state=b end function isFirstGotoBattle(a)if a.first_run_flag==true then return true else return false end end function
gotoBattle(a,b,c,d)a.state=PassCityConst.STATE_ON_BATTLE a.cur_pass_point_num=0 a.max_no_kill_layer=tonumber(b.
max_no_kill_layer)a.cur_point=a.cur_start_point a.cur_point_info=a:getInfoByPointId(a.cur_point)a.first_run_flag=true a.
recover_num=0 a.recover_num_free=0 a.used_num=a.used_num+1 a:_parsePosition(c)a:_parseHeroSortList(d)a:_parseHeroInfo(b[
"va_team"])a:sortHeroDto()a:setChooseFirst()a:resetTotalRecoverNumFree()a:resetRedPoint()end function endBattle(a)a.
state=PassCityConst.STATE_PREPARE a._passCityHeroDtos={}local b=a:getHighestPoint()if b==0 then b=1 end local c=a.
cur_point if c>1 then c=c-1 end a.gothrough=false local d=g.databaseManager.passCityReader:getStartPointById(c)a.
cur_start_point=d a.this_pass_by_end=a.cur_point-a.today_start_point a.today_start_point=a.cur_start_point end function
resetPointInfo(a,b)Logger.showInfo("resetPointInfo--%s--%s",b,g.databaseManager.passCityReader:getTotalPointsNum())if g.
databaseManager.passCityReader:getTotalPointsNum()<b then if b-1>a.highest_point then a.highest_point=b-1 end a.
cur_start_point=a.cur_point_info.start_id a.cur_pass_point_num=a.cur_pass_point_num+1 a.cur_point=b a.gothrough=true
else if a:getCurLeaveHeroNum()==6 and a.max_no_kill_layer+1==a.cur_point then a.max_no_kill_layer=a.cur_point end a.
cur_pass_point_num=a.cur_pass_point_num+1 if b-1>a.highest_point then a.highest_point=b-1 end a.cur_point=b a.
cur_point_info=a:getInfoByPointId(a.cur_point)a.cur_start_point=a.cur_point_info.start_id a:resetTotalRecoverNumFree()
end end function getIsGoThrough(a)if a.gothrough==true then return true else return false end end function
_parseBoxInfo(a,b)a.boxInfo=b end _B(_M,"getBoxInfo",2)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_78}
end function resetRedPoint(a)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_PASS_CITY}
)end function checkRedPoint(a)if g.mainData.userdata.passcity_close==true then return false else if a:getChallengeNum()>
0 then return true end if a:isEliteOpen()then local b=a:getEliteDbData()[1]return a:isPassPoint(b.pre_id)and a:
getPassByPreEliteId(b.pre_elite_id)and a:getEliteAttackTimes()>0 end return false end end function getCurChooseHeroNum(a
)local b=a.cur_point_info local c=a._passCityHeroDtos local d=0 for e,f in pairs(c)do if f.is_choosed==true then d=d+1
end end return d end function getCurLeaveHeroNum(a)local b=a.cur_point_info local c=a._passCityHeroDtos local d=a.
cur_point_info.battle_num local e=0 for f,g in pairs(c)do if g.is_dead==false then e=e+1 end end return e end function
recoverHp(a)for b,c in pairs(a._passCityHeroDtos)do c.is_dead=false c.curHp=c.maxHp c.curRage=c.maxRage end a:
sortHeroDto()end function recoverHpByGold(a)for b,c in pairs(a._passCityHeroDtos)do if c.is_dead==false then c.curHp=c.
maxHp end end end function getRecoverPrice(a)local b=g.databaseManager.passCityConfigReader:getRowById(1)local c=a:
getCurRecoverNum()local d=b.supply_cost for e,f in pairs(d)do if c<=f[1]then return f[2]end end return d[#(d)][2]end
function getCurRecoverNum(a)local b=g.databaseManager.vipReader:getPassCityRecoverBuyNum(g.mainData.userdata.vip)return
b-a.recover_num end function delRecoverNum(a)a.recover_num=a.recover_num+1 end function getCurRecoverNumFree(a)Logger.
showInfo("DKKKK--%s,%s",a.recover_num_free,a.total_free_recover_num)return a.total_free_recover_num-a.recover_num_free
end function getTotalRecoverNumFree(a)return a.total_free_recover_num end function resetTotalRecoverNumFree(a)local b=g.
databaseManager.passCityConfigReader:getRowById(1)local c=a.cur_point-a.today_start_point a.total_free_recover_num=b.
start_free_supply Logger.showInfo("resetTotalRecoverNumFree--%s--%s",a.cur_point,a.today_start_point)if c<=0 then return
end for d=1,c do if a.cur_point-1+d>0 then local e=a:getInfoByPointId(a.today_start_point-1+d)if e.add_free_supply_num~=
nil then a.total_free_recover_num=a.total_free_recover_num+e.add_free_supply_num end end end end function
changeTotalRecoverNumFree(a,b)a.total_free_recover_num=a.total_free_recover_num+b end function delRecoverNumFree(a)a.
recover_num_free=a.recover_num_free+1 end function getIsAllMaxHp(a)local b=a._passCityHeroDtos for c,d in pairs(b)do if
d.curHp~=d.maxHp and d.is_dead==false then return false end end return true end function delHpOfPause(a)local b=g.
databaseManager.passCityConfigReader:getRowById(1)local c=b.deduct_blood local d=a._passCityHeroDtos for e,f in pairs(d)
do if f.is_choosed==true then f.curHp=f.curHp-f.maxHp*c/10000 if f.curHp<=0 then f.curHp=0 f.is_dead=true f.is_choosed=
false end end end end function getCurPointStrongInfo(a)return g.databaseManager.copyReader:getCopyInfoById(a.
cur_point_info.strongh_id)end function getEnemyTidByPos(a,b,c)local d=g.databaseManager.teamReader:getRowById(b)Logger.
showInfo("teamInfo-1-%s,%s,%s",b,c,d)for e,f in pairs(d.monsters)do if f[2]==c then return f[1]end end return nil end
function getActMultiple(a)local b=1 local c=0 local d=0 local e=1 local f if g.mainData.activityBackData:isBackOpen()
then b=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_4)d=d+1 f=string.format(lang(
"translate_1331"),b)end if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_PASS_CITY)then if b<2 then b=2 end d=d+1 f=
string.format(lang("translate_1332"),b)end e=e+b-1 if g.mainData.activityData:isOpenByActId(g.activityConst.ACTIVITY_205
)then c=g.databaseManager.activityMergeReader:getRowById(g.activityConst.ACTIVITY_205).rate/10000 e=e+c d=d+1 f=string.
format(lang("translate_1333"),c+1)end if d==1 then return e,f else return e end end function bookAdd(a,b)if b==g.
priceTypeConst.PET_COIN then return(1+g.mainData.petBookData:getOutput(4)/10000)else return 1 end end function
isEliteOpen(a)return g.mainData.userdata.level>=g.databaseManager.passCityConfigReader:getRowById(1).elite_open_lv end
function getEliteData(a)return g.databaseManager.passCityEliteReader end function getEliteDbData(a)if a.dbEliteDatas
then return a.dbEliteDatas end local b=a:getEliteData()local c=b:getAllIds()local d={}for e,f in ipairs(c)do local g=b:
getRowById(f)table.insert(d,g)end a.dbEliteDatas=d return d end function getPassByPreEliteId(a,b)if not b then return
true end local c=b-1 return a:getPassByEliteId(c)end function getPassByEliteId(a,b)local c=b==0 and 1 or nil for d,e in
ipairs(a:getEliteDbData())do if e.pre_elite_id==b then c=e.id break end end return c<=a.elite_max_layer end function
getPreHeroIdById(a,b)if b<=1 then return end local c=b-1 return g.databaseManager.passCityEliteReader:getRowById(c).
hero_id end function isPassPoint(a,b)local c=g.mainData.passCityData:getHighestPoint()return c>=b end function
getEliteAttackTimes(a)return g.databaseManager.passCityConfigReader:getRowById(1).free_elite_times+a.
elite_buy_attack_num-a.elite_attack_num end function getPassCityEliteCanBuyTimes(a)return g.databaseManager.vipReader:
getPassCityEliteBuyLimit(g.mainData.userdata.vip)-a.elite_buy_attack_num end function getCurrentLayer(a)if a.
elite_cur_layer==0 then local b=#a:getEliteDbData()if a.elite_max_layer<b then return a.elite_max_layer+1 else return a.
elite_max_layer end else return a.elite_cur_layer end end function setPass(a,b)a.elite_max_layer=math.max(a.
elite_max_layer,b)end _B(_M,"addEliteAttackNum",716,"setEliteLayer",577,"addPassCityEliteAttackBuyTimes",1039)function
getEliteMaxLayer(a)return a.elite_max_layer end end)_R("game/gamedata/PetBookData",function(...)module(...,seeall(
"game.gamedata.base.BaseCollectionBookData"),_PS)_toStringName="petBookData"_csMethodConst="CS_BOOK_GETALLDATA"
_bookArgKey="pet"_openSwitchNode="NODE_74"_bookReaderKey="petBookReader"_bookStarReaderKey="petBookStarReader"
_bookGiftReaderKey="petBookGiftReader"_tidField="pet_tid"_dataMapField="_petData"_rootRedField="petBookRedP"
_starConsumeField="pet_star_consume"_bonusTitleKey="public_word_chongwutijianjihuo"_formationStarSumMethod=
"getAllOrangePetStarLevelSum"_formationStarAlertKey="translate_1080"_starUpPanelKey="petBookStarUpPanel"
_unlockGiftPanelKey="petBookUnlockGiftPanel"_starUpSuccessPanelKey="petBookStarUpSuccessPanel"_resetPanelKey=
"petBookResetPanel"_starUpNoteKey="PETBOOK_STARUP"_refreshResetNoteConst="PETBOOK_REFRESH_RESET_TIMES"
_bagChangeHandlerName="onGetPet"_availItemTypeKey="ITEM_TYPE_PET"_useServerProgress=true _enableRedPoint=true
_enableStarGiftOnParse=true _requireActForStarUp=true function onGetPet(a,b)local c=b.data.send_data a:
_handleNewItemsMap(c["add"][ItemConsts.ITEM_TYPE_PET])end _B(_M,"_addPetBookBonus",695)end)_R(
"game/gamedata/PillCopyData",function(...)module(...,seeall("game.gamedata.base.BaseMultiCopyData"),_PS)
PillCopyChapterInfoDto=_RM"pillCopy.struct.PillCopyChapterInfoDto"_chapterDtoClass=PillCopyChapterInfoDto _toStringName=
"PillCopyData"_csMethodConst="CS_PILLCOPY_GET_INFO"_chapterReaderKey="pillCopyChapterReader"_freeNumKey=
"pillCopy_freeNum"_limitNumKey="pillCopy_limitNum"_openSwitchNode="NODE_126"end)_R("game/gamedata/PlayerTitleData",
function(...)module(...,_SC"BindableData",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"AdRpNode=_RS"redPoint.AdRpNode"_B(_M,"ctor",3568)function toString(a)return
"playerTitleData"end _B(_M,"methodName",321)function _ensureTitleMap(a)if type(a.typeMap)~="table"or next(a.titleData)==nil or(#(a.typeMap[1]or{})==0 and #(a.typeMap[2]or{})==0 and #(a.typeMap[3]or{})==0 and #(a.typeMap[4]or{})==0)then a:parseData({})end end function parseData(a,b)if type(b)~="table"then b={}end local c={}for d,e in
pairs(type(b.titleArr)=="table"and b.titleArr or{})do c[tonumber(d)]=e end local f=g.databaseManager.playerTitleReader
local h=g.databaseManager.achievementPlayerTitleReader local i=f:getAllIds()local j={{},{},{},{}}for k,l in ipairs(i)do
local m=f:getRowById(l)local n=h:getRowById(m.achievement_id)if c[l]then a.titleData[l]=c[l]a.titleData[l].titleCData=m
a.titleData[l].achieveCData=n if a.titleData[l].time~=0 then g.attrUtil:addAttrs(a.attrMap,m.open_attr)end else a.
titleData[l]={time=0,data=0,target_num=n.target_num}a.titleData[l].titleCData=m a.titleData[l].achieveCData=n end table.
insert(j[m.type],l)end a.typeMap=j a:setShowTitle(b.equipTitle)a:setAttrTitle(b.equipAttrTitle)a:refreshEquipTimer()a.
achievementToTitleTb=f:createAchievementToTitleTb()g.network:regPushCallback(g.netConst.SC_PLAYER_TITLE_ACHIEVEMENT_CHG,
function(b)a:onAchievementChg(b)end)a:createRedPTree()end _B(_M,"initRedPData",5883,"createRedPTree",6982,"getRedPoint",
2253,"sortTitleList",6987,"getSortWeight",5616)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_112}end _B(_M
,"refreshEquipTimer",8151)function onAchievementChg(a,b)for c,d in pairs(b)do local e=tonumber(c)local f=a.titleData[a.
achievementToTitleTb[e]]if not f then return end if f.data>=f.target_num then else f.data=d.data if f.data>=f.target_num
then if f.titleCData.is_infinite==0 and f.time~=0 then f.data=0 f.time=g.timeManager:getServerTime()else f.data=f.
target_num end g.moduleManager.open(g.panelNameConst.playerTitleGetPanel,a.achievementToTitleTb[e])a.redPoints[f.
titleCData.type]:refreshState()sendNotification(g.noteConst.PLAYER_TITLE_REDP_CHG)end end end sendNotification(g.
noteConst.PLAYER_TITLE_TITLE_DATA_CHG)end _B(_M,"checkTitleAct",5817,"getEquipData",6121)function equipTitleShow(a,b,c)g
.network:sendMsg(g.netConst.CS_PLAYER_TITLE_EQUIP,function(d,e)a:onEquipTitleShow(d,b,c)end,{b})end _B(_M,
"onEquipTitleShow",4898)function equipTitleAttr(a,b,c)g.network:sendMsg(g.netConst.CS_PLAYER_TITLE_EQUIP_ATTR,function(d
,e)a:onEquipTitleAttr(d,b,c)end,{b})end _B(_M,"onEquipTitleAttr",7179)function activateTitle(a,b,c)local d=a.titleData[b
]if d.data<d.target_num then g.alertSuspend:showAlert(lang("translate_1216"))else g.network:sendMsg(g.netConst.
CS_PLAYER_TITLE_ACTIVATE,function(d,e)a:onActivateTitle(d,b,c)end,{b})end end _B(_M,"onActivateTitle",7724,"getAttr",
5070,"getMainHeroAttr",2774)function setShowTitle(a,b)a.equipShow=tonumber(b)or 0 end _B(_M,"setAttrTitle",6582)function
getMyTitle(a)return a.equipShow end end)_R("game/gamedata/PloyData",function(...)module(...,_SC"BindableData",_PS)
PloyItem=_RM"ploy.PloyItem"PloyProxy=_RM"ploy.PloyProxy"sortList={11,19,14,15,34,35,37,38,82,85,111,109,114,115,149,150,
154,155,158,159,168,169}sortTable={}_B(_M,"ctor",5348)function methodName(a)return g.netConst.CS_PLOY_GETINFO end _B(_M,
"parseData",5937,"initPloy",7410)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_257}end _B(_M,"getAttrs",
7360,"setCalculateFlag",114,"getAttr",1353,"setPloy",7670)function regNote(a)g.network:regPushCallback(g.netConst.
SC_PLOY_UNLOCK,function(b)a.slots=toarray(b)sendNotification(g.noteConst.NOTE_PLOY_UPDATE)end)end _B(_M,"checkRedPoint",
6686)end)_R("game/gamedata/PlunderData",function(...)module(...,_SC"BindableData",_PS)function toString(a)return
"plunderData"end function methodName(a)return g.netConst.CS_PLUNDER_GET_BASE_DATA end function parseData(a,b)if type(b)
~="table"then return end a._configData=g.databaseManager.townPlunderReader:getRowById(1)a._mainData=b a._mainData.
rob_limit=tonumber(a._mainData.rob_limit)or 0 a._mainData.buy_rob_times=tonumber(a._mainData.buy_rob_times)or 0 a.
_mainData.available_rob_times=tonumber(a._mainData.available_rob_times)or 0 a._mainData.rob_count=a._mainData.rob_limit+
a._mainData.buy_rob_times*(tonumber(a._configData and a._configData.buy_rob_value)or 0)-a._mainData.available_rob_times
end function getRobTimes(a)return a:getRobLimit()+a._mainData.buy_rob_times*a._configData.buy_rob_value-a._mainData.
rob_count end function getRobLimit(a)return a._configData.merchant_limit+g.databaseManager.postReader:getRobLimitByPost(
g.mainData.userdata.post)end end)_R("game/gamedata/PraiseData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS
"redPoint.RpNode"_praise_data=nil _praise_num=0 _praise_type_tab=nil function methodName(a)return g.netConst.
CS_RANKLST_PRAISE_INFO end function methodArgs(a)return{g.ranklistConst.LEVEL}end function toString(a)return"PraiseData"
end function parseData(a,b)a:setPraiseInfoByType(b)a:creatRpNode()a:push2FixedTimeRefreshData()end function
fixedTimeRefreshData(a)a._praise_num=0 a._praise_data={}a:updateRedState()sendNotification(g.noteConst.
NOTE_FRESH_RANKLISE_PRAISE,data)end function getPraiseMaxNumber(a)local b=g.databaseManager.currentConfigReader:
getConfig()return b['praise_number']end function getPraiseNumber(a)if not a._praise_num then a._praise_num=0 end return
a._praise_num end function getPraiseInfoByType(a,b)if not b then return end if a._praise_data then return a._praise_data
[b]end end function getPraiseInfoByTabIndex(a,b)if not b then return end local c=a:getTypeByTabIndex(b)if a._praise_data
and c then return a._praise_data[c]end end function initPraiseTypeTab(a)a._praise_type_tab={}a._praise_type_tab[g.
ranklistConst.ALL_PLATFORM]="all_platform"a._praise_type_tab[g.ranklistConst.FIGHTING]="fight_force"a._praise_type_tab[g
.ranklistConst.LEVEL]="level"end function getTypeByTabIndex(a,b)if not b then return end if not a._praise_type_tab then
a:initPraiseTypeTab()end return a._praise_type_tab[b]end function setPraiseInfoByType(a,b)if not a._praise_data then a.
_praise_data={}end if not a._praise_num then a._praise_num=0 end if type(b)=="table"then a._praise_num=tonumber(b[
"praise_num"])or 0 local c=type(b["va_praise"])=="table"and b["va_praise"]or{}for d,e in pairs(c)do if not a.
_praise_data[d]then a._praise_data[d]={}end if type(e)=="table"then for f,g in pairs(e)do a._praise_data[d][g]=true end
end end if not a._praise_data["all_platform"]then a._praise_data["all_platform"]={}end local h=type(b["va_wff_praise"])
=="table"and b["va_wff_praise"]or{}for i,j in pairs(h)do if type(j)=="table"and j[1]~=nil and j[2]~=nil then a.
_praise_data["all_platform"][tostring(j[1])..tostring(j[2])]=true end end end end function addPraiseInfo(a,b,c)if b and
c then if not a._praise_data then a._praise_data={}end local d=a:getTypeByTabIndex(b)if not d then return end if not a.
_praise_data[d]then a._praise_data[d]={}end a._praise_data[d][c]=true a._praise_num=(a._praise_num or 0)+1 end a:
updateRedState()end function updateRedState(a)local b=a:checkCanPraise()if b then a.rpNode_praise:setState(true)else a.
rpNode_praise:clearState()end end function checkCanPraise(a)local b=tonumber(a:getPraiseNumber())or 0 local c=tonumber(a
:getPraiseMaxNumber())or 0 if b<c then return true end end function onRpNodeRootChange(a,b)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_PAIHANGBANG,isShow=b})end function creatRpNode(a)a.rpNode_root=
RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_praise=RpNode:new()a.
rpNode_praise:setLeafCheckCallback(function()return a:checkCanPraise()end)a.rpNode_root:addChild(a.rpNode_praise)a.
rpNode_root:getState()end end)_R("game/gamedata/PreySpiritData",function(...)module(...,_SC"BindableData",_PS)function
methodName(a)return g.netConst.CS_PREY_SPIRIT_GET_INFO end function parseData(a,b)if type(b)~="table"then return end a.
_preyedCount=0 a._attackedMap={}for c,d in pairs(type(b["passTids"])=="table"and b["passTids"]or{})do a._attackedMap[
tonumber(d)]=true end a._score=tonumber(b["points"])or 0 a._failTid=tonumber(b["failTid"])or 0 local e=tonumber(b[
"curTid"])or 0 a._curCanFightId=tonumber(b["curAttackTid"])or 0 a._attackBeginTime=tonumber(b["attackBeginTime"])or 0 a:
setCurPreyId(e)a._preyedCount=tonumber(b["count"])or 0 a._preyedGoldCount=tonumber(b["callCount"])or 0 a:
push2FixedTimeRefreshData()a._usedFreeNum=tonumber(b["use_free_count"])or 0 a:_checkRedPoint()if not hasNotification(g.
noteConst.BAG_DATA_CHANGE,a)then regNotification(g.noteConst.BAG_DATA_CHANGE,a._checkRedPoint,a)end end function
fixedTimeRefreshData(a)a._preyedGoldCount=0 a._usedFreeNum=0 super.fixedTimeRefreshData(a)sendNotification(g.noteConst.
PREY_SPIRIT_DATA_RESET)end function _checkRedPoint(a)local b=false local c=true local d=4 if a:getPreyStateById(d)>=4
then c=false end if a:getCurPreyId()>=d or a:getCurCanFightId()>=d then c=false end local e=tonumber(g.databaseManager.
currentConfigReader:getPreySpiritCallVipLimit())or 0 local f=tonumber(g.databaseManager.currentConfigReader:
getPreySpiritCallLevelLimit())or 0 if(tonumber(g.mainData.userdata.vip)or 0)<e and(tonumber(g.mainData.userdata.level)or
1)<f then c=false end if c then local h=g.databaseManager.currentConfigReader:getPreySpiritCallSpend()local i=type(h)==
"table"and h[1]or nil if type(i)=="table"and g.spendManager:checkItemIsEnoughByInfo(i[2],i[3],false)then b=true end end
a.showRedPointCall=b if a:getLessFreeNum()>0 then b=true end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,
{key=g.menuConst.MAIN_MENU_LIEHUN,isShow=b})end function getPreyStateById(a,b)local c=a:getCurPreyId()if b<c then return
1 elseif b==c then return 2 else if a:checkIsAttackedById(b)then return 3 end local d=a:getCurCanFightId()if d==b then
return 4 else return 5 end end end function checkHasPreyed(a)return a._preyedCount~=0 end function fightSuccess(a)local
b=a._curCanFightId a._attackedMap[b]=true if a._curPreyId==0 then a._curPreyId=b end a._curCanFightId=0 a.
_attackBeginTime=0 a._failTid=0 end function addPreyedNum(a,b)a._preyedCount=a._preyedCount+b end function
addPreyedGoldNum(a,b)b=b or 1 a._preyedGoldCount=a._preyedGoldCount+b end function getPreyedGoldNum(a)return a.
_preyedGoldCount end function setCurPreyId(a,b)b=tonumber(b)or 0 if b>0 and a:checkIsAttackedById(b)then a._curPreyId=b
else a._curPreyId=0 a._curCanFightId=b a._attackBeginTime=0 end a:addPreyedNum(1)end function getLessFreeNum(a)local b=g
.databaseManager.currentConfigReader:getPreySpiritFreeNum()return b-a._usedFreeNum end function reduceFreeNum(a,b)a.
_usedFreeNum=a._usedFreeNum-b end function resetUsedFreeNum(a,b)a._usedFreeNum=b or 0 end function resetAttackBeginTime(
a,b)a._attackBeginTime=b end function getFailTid(a)return a._failTid end function fightFail(a)a._failTid=a.
_curCanFightId if a._curCanFightId~=1 then a._curCanFightId=0 a._attackBeginTime=0 end end function checkIsAttackedById(
a,b)return a._attackedMap[b]end function getAttackBeginTime(a)return a._attackBeginTime end function getCurCanFightId(a)
return a._curCanFightId end function getCurPreyId(a)return a._curPreyId end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_69}end end)_R("game/gamedata/RaffleData",function(...)module(...,_SC"BindableData",_PS)RaffleConst=
_RC"RaffleConst"RpNode=_RS"redPoint.RpNode"_raffle_info=nil _cd_timer=nil _recovery_timer=nil _is_have_ten_god=nil
_is_have_ten_trooper=nil _hot_id=nil _show_buy_flag=nil function ctor(a)super.ctor(a)a._raffle_info={primary_free_num=0,primary_free_time=0,primary_get_free_time=0,senior_free_num=0,senior_free_time=0,senior_get_free_time=0,primary_raffle_num=0,senior_raffle_num=0,va_senior_luck_hero={},senior_luck_num=0,senior_luck_boom=0,hot_free_num=0,hot_free_time=0,hot_get_free_time=0,red_free_num=0,red_free_time=0,red_get_free_time=0,va_hot_luck_hero={},va_red_luck_hero={},isHotOpen=0,isRedOpen=0}end function methodName(a)return g.netConst.CS_RAFFLE_GET_INFO end
_B(_M,"methodArgs",37)function toString(a)return"RaffleData"end function parseData(a,b)a:setRaffleInfo(b)a:creatRpNode()
a:addBindable()a:push2FixedTimeRefreshData()end _B(_M,"addBindable",1711)function fixedTimeRefreshData(a)a:resetState()if type(a._raffle_info)=="table"then a._raffle_info["primary_free_num"]=tonumber(a:getFreeLimitTimesById(RaffleConst.RAFFLE_TROOPERS_ID))or 0 a._raffle_info["primary_free_time"]=0 a._raffle_info["senior_free_num"]=tonumber(a:getFreeLimitTimesById(RaffleConst.RAFFLE_GOD_ID))or 0 a._raffle_info["senior_free_time"]=0 a._raffle_info["hot_num_today"]=0 a._raffle_info["red_num_today"]=0 end pcall(a.updateRedState,a)pcall(a.initdata,a)end function
setRaffleInfo(a,b)a._raffle_info={}if type(b)=="table"then local c=type(b["raffle"])=="table"and b["raffle"]or b local d
=tonumber(a:getFreeLimitTimesById(RaffleConst.RAFFLE_TROOPERS_ID))or 0 local e=tonumber(a:getFreeLimitTimesById(
RaffleConst.RAFFLE_GOD_ID))or 0 local f=d-(tonumber(c["primary_free_num"])or 0)local h=e-(tonumber(c["senior_free_num"])
or 0)local i=tonumber(g.databaseManager.raffleReader:getBaseCount(RaffleConst.RAFFLE_TROOPERS_ID))or 0 local j=tonumber(
g.databaseManager.raffleReader:getBaseCount(RaffleConst.RAFFLE_GOD_ID))or 0 local k=tonumber(g.databaseManager.
raffleReader:getBaseCount(RaffleConst.RAFFLE_VIP_ID))or 0 a._raffle_info["primary_free_num"]=math.max(f,0)a._raffle_info
["primary_free_time"]=tonumber(c["primary_free_time"])or 0 a._raffle_info["primary_get_free_time"]=tonumber(c[
"primary_get_free_time"])or 0 a._raffle_info["senior_free_num"]=math.max(h,0)a._raffle_info["senior_free_time"]=
tonumber(c["senior_free_time"])or 0 a._raffle_info["senior_get_free_time"]=tonumber(c["senior_get_free_time"])or 0 a.
_raffle_info["primary_raffle_num"]=(tonumber(c["primary_raffle_num"])or 0)+i a._raffle_info["senior_raffle_num"]=(
tonumber(c["senior_raffle_num"])or 0)+j local l=c["senior_first_muti_raffle"]a._raffle_info["va_senior_luck_hero"]=type(
c["va_senior_luck_hero"])=="table"and c["va_senior_luck_hero"]or{}a._raffle_info["senior_luck_num"]=tonumber(c[
"senior_luck_num"])or 0 a._raffle_info["senior_luck_boom"]=0 if g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_66)==true then isHotOpen=1 else isHotOpen=0 end if g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_83)==true then isRedOpen=1 else isRedOpen=0 end a._raffle_info.isRedOpen=isRedOpen a._raffle_info.
isHotOpen=isHotOpen if isHotOpen==1 and type(b["hot_raffle"])=="table"then local m=tonumber(a:getFreeLimitTimesById(
RaffleConst.RAFFLE_VIP_ID))or 0 local n=m-(tonumber(c["hot_free_num"])or 0)a._raffle_info["hot_free_num"]=math.max(n,0)a
._raffle_info["hot_free_time"]=tonumber(c["hot_free_time"])or 0 a._raffle_info["hot_get_free_time"]=tonumber(c[
"hot_get_free_time"])or 0 a._raffle_info["other_hot_ids"]=b["hot_raffle"]["va_hots"]a._raffle_info["next_hot_pos"]=b[
"hot_raffle"]["next_hot_pos"]a._raffle_info["luck_num"]=c["hot_luck_num"]a._raffle_info["hot_refresh_time"]=tonumber(b[
"hot_raffle"]["hot_refresh_time"])a._raffle_info["va_hot_luck_hero"]=c["va_hot_luck_hero"]or{}a._raffle_info[
"hot_num_today"]=c["hot_num_today"]or 0 a:initHotTimer()end if isRedOpen==1 and type(b["red_raffle"])=="table"then local
o=tonumber(a:getFreeLimitTimesById(RaffleConst.RAFFLE_RED_ID))or 0 local p=o-(tonumber(c["red_free_num"])or 0)a.
_raffle_info["red_free_num"]=math.max(p,0)a._raffle_info["red_free_time"]=tonumber(c["red_free_time"])or 0 a.
_raffle_info["red_get_free_time"]=tonumber(c["red_get_free_time"])or 0 a._raffle_info["other_red_ids"]=b["red_raffle"][
"va_hots"]a._raffle_info["next_red_pos"]=b["red_raffle"]["next_hot_pos"]a._raffle_info["red_luck_num"]=c["red_luck_num"]
a._raffle_info["red_refresh_time"]=tonumber(b["red_raffle"]["hot_refresh_time"])a._raffle_info["va_red_luck_hero"]=c[
"va_red_luck_hero"]or{}a._raffle_info["red_num_today"]=c["red_num_today"]or 0 a:initRedTimer()a:updateRedRedState()end
if l and tonumber(l)==0 then a._is_have_ten_god=true else a._is_have_ten_god=false end a:initCdTimer()a:
initRecoveryTimer()end end function isRaffleHotOpen(a)if a._raffle_info.isHotOpen==1 then return true else return false
end end function getFirstTenRaffle(a,b)if not b then return end if RaffleConst.RAFFLE_TROOPERS_ID==b then return a.
_is_have_ten_trooper elseif RaffleConst.RAFFLE_GOD_ID==b then return a._is_have_ten_god end end function
setFirstTenRaffle(a,b,c)if not b then return end if RaffleConst.RAFFLE_TROOPERS_ID==b then a._is_have_ten_trooper=c
elseif RaffleConst.RAFFLE_GOD_ID==b then a._is_have_ten_god=c end end _B(_M,"getRaffleInfo",66)function
recoveryTimeIsFinished(a,b)if not b then return end if RaffleConst.RAFFLE_GOD_ID==b then local c=a._raffle_info[
"senior_free_num"]local d=c+1 a._raffle_info["senior_free_num"]=d local e=a:getFreeLimitTimesById(b)if d<e then a.
_raffle_info["senior_get_free_time"]=g.timeManager:getServerTime()else a._raffle_info["senior_get_free_time"]=0 end
elseif RaffleConst.RAFFLE_VIP_ID==b then local f=a._raffle_info["hot_free_num"]local h=a:getFreeLimitTimesById(b)local i
=f if f<h then i=f+1 end a._raffle_info["hot_free_num"]=i a._raffle_info["hot_get_free_time"]=g.timeManager:
getServerTime()elseif RaffleConst.RAFFLE_RED_ID==b then local j=a._raffle_info["red_free_num"]local k=a:
getFreeLimitTimesById(b)local l=j if j<k then l=j+1 end a._raffle_info["red_free_num"]=l a._raffle_info[
"red_get_free_time"]=g.timeManager:getServerTime()end end function getFreeTimes(a,b)local c=0 if RaffleConst.
RAFFLE_TROOPERS_ID==b then c=a._raffle_info["primary_free_num"]elseif RaffleConst.RAFFLE_GOD_ID==b then c=a._raffle_info
["senior_free_num"]elseif RaffleConst.RAFFLE_VIP_ID==b then c=a._raffle_info["hot_free_num"]elseif RaffleConst.
RAFFLE_RED_ID==b then c=a._raffle_info["red_free_num"]end return c end function getFreeLimitTimesById(a,b)local c=g.
mainData.userdata.vip local d=g.databaseManager.raffleReader:getRecoveryType(b)return g.databaseManager.vipReader:
getRaffleFreeLimitById(c,b)end function getRaffleFreeTimeCD(a,b)local c=g.databaseManager.raffleReader:getFreeRaffleCD(b
)local d=g.mainData.userdata.vip local e=g.databaseManager.vipReader:getFreeRaffleCdRelease(d)if c and e then return
math.max(0,c-e)end return 0 end function getRaffleFreeRecoveryTime(a,b)local c=g.databaseManager.raffleReader:
getFreeRaffleRecovery(b)if c and tonumber(c)>0 then return c else return 0 end end function getIsFree(a,b)if not a.
_raffle_info then return false,false,0 end if a._raffle_info.isHotOpen~=1 and RaffleConst.RAFFLE_VIP_ID==b then return
false,false,0 end if a._raffle_info.isRedOpen~=1 and RaffleConst.RAFFLE_RED_ID==b then return false,false,0 end local c=
0 local d=0 if RaffleConst.RAFFLE_TROOPERS_ID==b then c=a._raffle_info["primary_free_num"]d=a._raffle_info[
"primary_free_time"]elseif RaffleConst.RAFFLE_GOD_ID==b then c=a._raffle_info["senior_free_num"]d=a._raffle_info[
"senior_free_time"]elseif RaffleConst.RAFFLE_VIP_ID==b then c=a._raffle_info["hot_free_num"]d=a._raffle_info[
"hot_free_time"]elseif RaffleConst.RAFFLE_RED_ID==b then c=a._raffle_info["red_free_num"]d=a._raffle_info[
"red_free_time"]end c=tonumber(c)or 0 d=tonumber(d)or 0 if c>0 then local e=tonumber(a:getFreeLimitTimesById(b))or 0
local f=false local h=tonumber(a:getRaffleFreeTimeCD(b))or 0 local i=g.timeManager:getServerTime()local j=0 if h>0 and d
+h>i and c<e then f=true j=d+h-i end return not f,f,j end return false,false,0 end function getIsRecovery(a,b)local c=0
local d=0 if RaffleConst.RAFFLE_TROOPERS_ID==b then c=a._raffle_info["primary_free_num"]d=a._raffle_info[
"primary_get_free_time"]elseif RaffleConst.RAFFLE_GOD_ID==b then c=a._raffle_info["senior_free_num"]d=a._raffle_info[
"senior_get_free_time"]elseif RaffleConst.RAFFLE_VIP_ID==b then c=a._raffle_info["hot_free_num"]d=a._raffle_info[
"hot_get_free_time"]elseif RaffleConst.RAFFLE_RED_ID==b then c=a._raffle_info["red_free_num"]d=a._raffle_info[
"red_get_free_time"]end local e=g.timeManager:getServerTime()local f=a:getRaffleFreeRecoveryTime(b)local h=a:
getFreeLimitTimesById(b)local i=false local j=0 c=tonumber(c)or 0 d=tonumber(d)or 0 f=tonumber(f)or 0 h=tonumber(h)or 0
if f>0 and f+d>e and c<h then i=true j=f+d-e end return i,j end function freshInfoAfterRaffle(a,b,c)local d=c or 1 if a.
_raffle_info and b then if RaffleConst.RAFFLE_TROOPERS_ID==b then local e=a._raffle_info["primary_free_num"]if e>0 then
e=e-d a._raffle_info["primary_free_num"]=math.max(0,e)a._raffle_info["primary_free_time"]=g.timeManager:getServerTime()a
._raffle_info["primary_raffle_num"]=a._raffle_info["primary_raffle_num"]+d end elseif RaffleConst.RAFFLE_GOD_ID==b then
local f=a._raffle_info["senior_free_num"]if f>0 then f=f-1 local h=a:getFreeLimitTimesById(b)a._raffle_info[
"senior_free_num"]=math.max(0,f)local i=a._raffle_info["senior_get_free_time"]if a._raffle_info["senior_get_free_time"]
==0 then a._raffle_info["senior_get_free_time"]=g.timeManager:getServerTime()end a._raffle_info["senior_raffle_num"]=a.
_raffle_info["senior_raffle_num"]+1 end elseif RaffleConst.RAFFLE_VIP_ID==b then local j=a._raffle_info["hot_free_num"]
if j>0 then j=j-1 local k=a:getFreeLimitTimesById(b)a._raffle_info["hot_free_num"]=math.max(0,j)local l=a._raffle_info[
"hot_get_free_time"]end elseif RaffleConst.RAFFLE_RED_ID==b then local m=a._raffle_info["red_free_num"]if m>0 then m=m-1
local n=a:getFreeLimitTimesById(b)a._raffle_info["red_free_num"]=math.max(0,m)local o=a._raffle_info["red_get_free_time"
]end end end end function addRaffleNumber(a,b,c)if a._raffle_info and b and c>0 then if RaffleConst.RAFFLE_TROOPERS_ID==
b then local d=a._raffle_info["primary_raffle_num"]or 0 a._raffle_info["primary_raffle_num"]=d+c elseif RaffleConst.
RAFFLE_GOD_ID==b then local e=a._raffle_info["senior_raffle_num"]or 0 a._raffle_info["senior_raffle_num"]=e+c elseif
RaffleConst.RAFFLE_VIP_ID==b then local f=a._raffle_info["hot_raffle_num"]or 0 a._raffle_info["hot_raffle_num"]=f+c
elseif RaffleConst.RAFFLE_RED_ID==b then local g=a._raffle_info["red_raffle_num"]or 0 a._raffle_info["red_raffle_num"]=g
+c end end end _B(_M,"removeCdTimer",2561)function removeRecoveryTimer(a)if a._recovery_timer then g.timerManager:
removeTimer(a._recovery_timer)a._recovery_timer=nil end end function removeHotTimer(a)if a._hot_timer then g.
timerManager:removeTimer(a._hot_timer)a._hot_timer=nil end end function removeRedTimer(a)if a._red_timer then g.
timerManager:removeTimer(a._red_timer)a._red_timer=nil end end function initCdTimer(a)a:removeCdTimer()local b,c,d=a:
getIsFree(RaffleConst.RAFFLE_TROOPERS_ID)if c then a._cd_timer=g.timerManager:addTimer(d,nil,function()a:cdTimeFinished(
)end,1,nil,nil,0)end end function cdTimeFinished(a)a:removeCdTimer()a.rpNode_trooper:setState(true)end function
initRecoveryTimer(a)a:removeRecoveryTimer()local b,c=a:getIsRecovery(RaffleConst.RAFFLE_GOD_ID)if b then a.
_recovery_timer=g.timerManager:addTimer(c,nil,function()a:recoveryTimeFinished()end,1,nil,nil,0)end end function
initHotTimer(a)a:removeHotTimer()local b,c=a:getIsRecovery(RaffleConst.RAFFLE_VIP_ID)if b then a._hot_timer=g.
timerManager:addTimer(c,nil,function()a:hotTimeFinished()end,1,nil,nil,0)end end function initRedTimer(a)a:
removeRedTimer()local b,c=a:getIsRecovery(RaffleConst.RAFFLE_RED_ID)if b then a._red_timer=g.timerManager:addTimer(c,nil
,function()a:redTimeFinished()end,1,nil,nil,0)end end function recoveryTimeFinished(a)a:removeRecoveryTimer()a.
rpNode_god:setState(true)end function hotTimeFinished(a)a:removeHotTimer()a.rpNode_hot:setState(true)end function
redTimeFinished(a)a:removeRedTimer()a:recoveryTimeIsFinished(RaffleConst.RAFFLE_RED_ID)a:updateRedRedState()
sendNotification(g.noteConst.NOTE_END_RECOVERY_TIME,RaffleConst.RAFFLE_RED_ID)end function getIsEnoughItems(a,b)if not b
then return end local c=g.databaseManager.raffleReader:getRaffleCostItem(b)local d=true for e,f in pairs(c)do local h=
tonumber(f[1])local i=tonumber(f[2])local j=g.mainData.bagData:getNumByTempId(h)if j<i then d=false end end return d end
function onServerResponse(a,b)if RaffleConst.RAFFLE_TROOPERS_ID==b then if not a._cd_timer then local c=a:getIsFree(b)if
not c then a:initCdTimer()end end end a:updateRedState()end function getRedStateById(a,b)if not b then return end local
c=a:getIsFree(b)local d=a:getIsEnoughItems(b)local e=a:getRedPointOfLuck(b)return c or d or e end function
getRedStateByIdOfHot(a,b)if not b then return end local c=a:getIsFree(b)local d=a:getRedPointOfLuckLimit(b,1)return c or
d end function getRedStateByIdOfRed(a,b)if not b then return end local c=a:getIsFree(b)local d=a:getRedPointOfLuckRed(b,
1)return c or d end function updateRedState(a)local b=a:getRedStateById(RaffleConst.RAFFLE_TROOPERS_ID)if b then a.
rpNode_trooper:setState(true)else a.rpNode_trooper:clearState()end local c=a:getRedStateById(RaffleConst.RAFFLE_GOD_ID)
if c then a.rpNode_god:setState(true)else a.rpNode_god:clearState()end local d=a:getRedStateByIdOfHot(RaffleConst.
RAFFLE_VIP_ID)if d then a.rpNode_hot:setState(true)else a.rpNode_hot:clearState()end a:updateRedRedState()end function
updateRedRedState(a)local b=a:getRedStateByIdOfRed(RaffleConst.RAFFLE_RED_ID)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HONGJIANG,isShow=b})sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HONGJIANGZHAOMU,isShow=b,isAct=true})end _B(_M,
"onRpNodeRootChange",4124)function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(
b)a:onRpNodeRootChange(b)end)a.rpNode_trooper=RpNode:new()a.rpNode_trooper:setLeafCheckCallback(function()return a:
getRedStateById(RaffleConst.RAFFLE_TROOPERS_ID)end)a.rpNode_root:addChild(a.rpNode_trooper)a.rpNode_root:getState()a.
rpNode_god=RpNode:new()a.rpNode_god:setLeafCheckCallback(function()return a:getRedStateById(RaffleConst.RAFFLE_GOD_ID)
end)a.rpNode_root:addChild(a.rpNode_god)a.rpNode_god:getState()a.rpNode_hot=RpNode:new()a.rpNode_hot:
setLeafCheckCallback(function()return a:getRedStateByIdOfHot(RaffleConst.RAFFLE_VIP_ID)end)a.rpNode_root:addChild(a.
rpNode_hot)a.rpNode_hot:getState()end function getIsHaveGod(a)local b=g.databaseManager.raffleReader:getRowById(
RaffleConst.RAFFLE_GOD_ID)local c=b["base_count"]local d=tonumber(a._raffle_info["senior_raffle_num"])if d-tonumber(c)>0
then return true else return false end end function getIsHaveTroopers(a)local b=g.databaseManager.raffleReader:
getRowById(RaffleConst.RAFFLE_TROOPERS_ID)local c=b["base_count"]local d=tonumber(a._raffle_info["primary_raffle_num"])
if d-tonumber(c)>0 then return true else return false end end function getRunHeros(a,b)local c=g.databaseManager.
raffleReader:getRowById(b)local d=c["main_show_heroes"]local e=math.random(1,#d)local f={}for h=1,#d do f[h]=d[(h+e)%(#d
)+1]end return f end function getRewardCopperByIdAndType(a,b,c)local d=g.databaseManager.raffleReader:getRowById(b)local
e={}if c==RaffleConst.RAFFLE_SIGNAL then e=d["copper_one"]elseif c==RaffleConst.RAFFLE_MULTILE then e=d["copper_ten"]end
return e[1][1],e[1][3]end function getLuckInfoOfLimit(a,b,c)if a._raffle_info["va_hot_luck_hero"]==nil then return{}end
a.luckInfo={}local d=g.databaseManager.raffleReader:getLuckHeroLuck(b)local e=g.databaseManager.raffleReader:
getMaxLuckNum(b)local f=a._raffle_info["luck_num"]local h=a._raffle_info["va_hot_luck_hero"]if#(a._raffle_info[
"va_hot_luck_hero"])==#(d)then a._raffle_info["va_hot_luck_hero"]={}end for i=1,#(d)do local j={}j.need_luck=d[i]local k
=a:getCurHotId(c)j.reward=g.databaseManager.raffleHotReader:getRewardsIdByHotId(k,i)j.state=0 if j.need_luck<=f then j.
state=1 for l,m in pairs(h)do if m==j.need_luck then j.state=-1 end end else j.state=0 end a.luckInfo[i]=j end return a.
luckInfo end function getLuckInfoOfRed(a,b,c)if a._raffle_info["va_red_luck_hero"]==nil then return{}end a.luckInfo={}
local d=g.databaseManager.raffleReader:getLuckHeroLuck(b)local e=g.databaseManager.raffleReader:getMaxLuckNum(b)local f=
a._raffle_info["red_luck_num"]local h=a._raffle_info["va_red_luck_hero"]if#(a._raffle_info["va_red_luck_hero"])==#(d)
then a._raffle_info["va_red_luck_hero"]={}end for i=1,#(d)do local j={}j.need_luck=d[i]local k=a:getCurRedId(c)j.reward=
g.databaseManager.raffleHotReader:getRewardsIdByHotId(k,i)j.state=0 if j.need_luck<=f then j.state=1 for l,m in pairs(h)
do if m==j.need_luck then j.state=-1 end end else j.state=0 end a.luckInfo[i]=j end return a.luckInfo end function
getLuckInfo(a,b)a.luckInfo={}local c=g.databaseManager.raffleReader:getLuckHeroGift(b)local d=g.databaseManager.
raffleReader:getMaxLuckNum(b)local e=g.databaseManager.raffleReader:getLuckyHeroHeads(b)local f=a._raffle_info[
"senior_luck_num"]local h=a._raffle_info["va_senior_luck_hero"]if#(a._raffle_info["va_senior_luck_hero"])==#(c)then a.
_raffle_info["va_senior_luck_hero"]={}end for i=1,#(c)do local j={}j.need_luck=c[i][1]j.tid=c[i][2]j.receive_st=0 if j.
need_luck<=f then j.receive_st=1 for k,l in pairs(h)do if l==j.need_luck then j.receive_st=2 end end else j.receive_st=0
end j.dbItem=g.databaseManager.directInfoReader:getDirectInfoById(j.tid)local m=g.databaseManager.heroReader:
getInfoById(e[i])if j.dbItem and m then j.dbItem.head_pic=m.head_pic j.dbItem.head_pic_tid=m.id end a.luckInfo[i]=j end
return a.luckInfo end function getRedPointOfLuck(a,b)if b~=RaffleConst.RAFFLE_GOD_ID then return false end local c=a:
getLuckInfo(b)for d,e in pairs(c)do if e.receive_st==1 then return true end end return false end function
getRedPointOfLuckLimit(a,b,c)local d=a:getLuckInfoOfLimit(b,c)for e,f in pairs(d)do if f.state==1 then return true end
end return false end function getRedPointOfLuckRed(a,b,c)local d=a:getLuckInfoOfRed(b,c)for e,f in pairs(d)do if f.state
==1 then return true end end return false end function getCurLuckNumOfGod(a,b)if b~=RaffleConst.RAFFLE_GOD_ID then
return 0 end local c=g.databaseManager.raffleReader:getMaxLuckNum(b)local d=a._raffle_info["senior_luck_num"]if d>c then
return c else return d end end function getCurBoomNumOfGod(a,b)return a._raffle_info["senior_luck_boom"]end function
getMaxLuckNumOfGod(a,b)return g.databaseManager.raffleReader:getMaxLuckNum(b)end function getAddLuckNumOfGod(a,b)return(
a._raffle_info and a._raffle_info["senior_luck_num_add"])or 0 end function getPerLuckNumOfGod(a,b)local c=(a.
_raffle_info and a._raffle_info["senior_luck_num"])or 0 local d=(a._raffle_info and a._raffle_info["senior_luck_num_add"
])or 0 local e=c-d if e>=g.databaseManager.raffleReader:getMaxLuckNum(RaffleConst.RAFFLE_GOD_ID)then return g.
databaseManager.raffleReader:getMaxLuckNum(RaffleConst.RAFFLE_GOD_ID)else return e end end function setCurLuckNumOfGod(a
,b,c)if b==nil then return end if a._raffle_info["senior_luck_num"]~=nil and b~=nil and b-a._raffle_info[
"senior_luck_num"]>=0 then a._raffle_info["senior_luck_num_add"]=b-a._raffle_info["senior_luck_num"]else a._raffle_info[
"senior_luck_num_add"]=0 end if b==nil then return end local d=0 local e=g.databaseManager.raffleReader:getMaxLuckNum(c)
if b>e then d=e else d=b end a._raffle_info["senior_luck_num"]=b end function setCurBoomNumOfGod(a,b,c)if b==nil then
return end a._raffle_info["senior_luck_boom"]=b end function setLuckHeroState(a,b)a._raffle_info["va_senior_luck_hero"][
#(a._raffle_info["va_senior_luck_hero"])+1]=b if#(a._raffle_info["va_senior_luck_hero"])==3 then a._raffle_info[
"va_senior_luck_hero"]={}end end function getCurHotId(a,b)a.cur_hot_array=a.cur_hot_array or g.databaseManager.
raffleReader:getHotArrytb(RaffleConst.RAFFLE_VIP_ID)return a.cur_hot_array[a._raffle_info.other_hot_ids[b].pos+1]end
function getCurLuckNum(a)return a._raffle_info.luck_num end function setCurLuckNum(a,b)if a._raffle_info.luck_num~=nil
and b-a._raffle_info.luck_num>=0 then a._raffle_info.luck_num_add=b-a._raffle_info.luck_num else a._raffle_info.
luck_num_add=0 end a._raffle_info.luck_num=b end function getCurLuckAdd(a,b)if b==RaffleConst.RAFFLE_VIP_ID then return
a._raffle_info.luck_num_add elseif b==RaffleConst.RAFFLE_RED_ID then return a._raffle_info.red_luck_num_add end end
function setCurLuckBoom(a,b)a._raffle_info.luck_boom=b end function getCurLuckBoom(a,b)if b==RaffleConst.RAFFLE_VIP_ID
then return a._raffle_info.luck_boom elseif b==RaffleConst.RAFFLE_RED_ID then return a._raffle_info.red_luck_boom end
end function getHotIdsByHotPos(a,b,c)local d=0 local e=0 d=b or a:getCurHotId(c)local f=a._raffle_info.other_hot_ids[c].
pos+1 local g=a._raffle_info.next_hot_pos[c]+1 if g>#a.cur_hot_array then g=1 end e=a.cur_hot_array[g]return d,e end _B(
_M,"getMainHeroIdByHotId",3258)function getOtherHotRewardsIDs(a,b)local c=g.databaseManager.raffleHotReader:
getHotIdByID(a:getCurHotId(b))local d={}d=a._raffle_info.other_hot_ids[b]local e={}for f=1,#(d.hot_pos)do local h=g.
databaseManager.raffleHotReader:getOtherHotIdByPos(c,f,tonumber(d.hot_pos[f])+1)local i=g.priceTypeConst.HERO if
tonumber(g.databaseManager.raffleHotHeroReader:getObserverTypeByID(h))==1 then i=g.priceTypeConst.HERO else i=g.
priceTypeConst.ITEM end table.insert(e,{i,g.databaseManager.raffleHotHeroReader:getObserverIDByID(h),1})end return e end
function timeToRefreshNextHot(a)local b=g.databaseManager.raffleReader:getHotRreshTime(RaffleConst.RAFFLE_VIP_ID)local c
=tonumber(a._raffle_info.hot_refresh_time)+tonumber(b)-g.timeManager:getServerTime()return c end function
getRaffleLimitRefreahPrice(a)local b=a:getCurRefreshNum()+1 local c=g.databaseManager.raffleReader:getHotRreshPrice(
RaffleConst.RAFFLE_VIP_ID)for d,e in pairs(c)do if b<=e[1]then return e[2]end end return c[3][2]end function
getCurRefreshNum(a)return a._raffle_info["hot_refresh_num"]end function getMaxRefreshTimes(a)local b=g.mainData.userdata
.vip return g.databaseManager.vipReader:getRaffleRefreshLimit(b)end function getVipRaffleIfCanRefresh(a)return g.
databaseManager.currentConfigReader:getVipRaffleRefreshLv()<=g.mainData.userdata.level end function
setLuckHeroStateLimit(a,b)a._raffle_info["va_hot_luck_hero"][#(a._raffle_info["va_hot_luck_hero"])+1]=b if#(a.
_raffle_info["va_hot_luck_hero"])==4 then a._raffle_info["va_hot_luck_hero"]={}end end function getMaxBuyTimesLimit(a)
local b=g.mainData.userdata.vip local c=tonumber(g.databaseManager.vipReader:getLimitRaffleNum(b,RaffleConst.
RAFFLE_VIP_ID))return c end function getCurBuyTimesLimit(a)return a._raffle_info["hot_num_today"]end function
addCurBuyTimesLimit(a)a._raffle_info["hot_num_today"]=a._raffle_info["hot_num_today"]+1 end function posNum(a,b)if b==
RaffleConst.RAFFLE_VIP_ID then return#(a._raffle_info.other_hot_ids)elseif b==RaffleConst.RAFFLE_RED_ID then return#(a.
_raffle_info.other_red_ids)end end function getCurRedId(a,b)a.cur_red_array=a.cur_red_array or g.databaseManager.
raffleReader:getHotArrytb(RaffleConst.RAFFLE_RED_ID)return a.cur_red_array[a._raffle_info.other_red_ids[b].pos+1]end
function getCurLuckNumRed(a)return a._raffle_info.red_luck_num end function setCurLuckNumRed(a,b)if a._raffle_info.
red_luck_num~=nil and b-a._raffle_info.red_luck_num>=0 then a._raffle_info.red_luck_num_add=b-a._raffle_info.
red_luck_num else a._raffle_info.red_luck_num_add=0 end a._raffle_info.red_luck_num=b end function setCurLuckBoomRed(a,b
)a._raffle_info.red_luck_boom=b end function getRedIdsByHotPos(a,b,c)local d=0 local e=0 d=b or a:getCurRedId(c)local f=
a._raffle_info.other_red_ids[c].pos+1 local g=a._raffle_info.next_red_pos[c]+1 if g>#a.cur_hot_array then g=1 end e=a.
cur_red_array[g]return d,e end _B(_M,"getMainHeroIdByHotIdRed",3258)function getOtherHotRewardsIDsRed(a,b)local c=g.
databaseManager.raffleHotReader:getHotIdByID(a:getCurRedId(b))local d={}other_red_ids=a._raffle_info.other_red_ids[b]
local e={}for f=1,#(other_red_ids.hot_pos)do local h=g.databaseManager.raffleHotReader:getOtherHotIdByPos(c,f,tonumber(
other_red_ids.hot_pos[f])+1)local i=g.priceTypeConst.HERO if tonumber(g.databaseManager.raffleHotHeroReader:
getObserverTypeByID(h))==1 then i=g.priceTypeConst.HERO else i=g.priceTypeConst.ITEM end table.insert(e,{i,g.
databaseManager.raffleHotHeroReader:getObserverIDByID(h),1})end return e end function timeToRefreshNextRed(a)local b=g.
databaseManager.raffleReader:getHotRreshTime(RaffleConst.RAFFLE_RED_ID)local c=tonumber(a._raffle_info.red_refresh_time)
+tonumber(b)-g.timeManager:getServerTime()return c end function setLuckHeroStateRed(a,b)a._raffle_info[
"va_red_luck_hero"][#(a._raffle_info["va_red_luck_hero"])+1]=b if#(a._raffle_info["va_red_luck_hero"])==4 then a.
_raffle_info["va_red_luck_hero"]={}end end function getMaxBuyTimesRed(a)local b=g.mainData.userdata.vip local c=
tonumber(g.databaseManager.vipReader:getLimitRaffleNum(b,RaffleConst.RAFFLE_RED_ID))return c end function
getCurBuyTimesRed(a)return a._raffle_info["red_num_today"]end function addCurBuyTimesRed(a)a._raffle_info[
"red_num_today"]=a._raffle_info["red_num_today"]+1 end function redActFlag(a)local b=g.mainData.configData:getConfig(
"initRedStamp")if b~=nil then return false else g.mainData.configData:setConfig("initRedStamp",g.timeManager:
getServerTime())return true end end _B(_M,"getShowBuyFlag",72,"setShowBuyFlag",566)function getPrimaryFreeNum(a)return a
._raffle_info["primary_free_num"]end function modPrimaryFreeNum(a,b)a._raffle_info["primary_free_num"]=a._raffle_info[
"primary_free_num"]+b end end)_R("game/gamedata/RankPassServerData",function(...)module(...,_SC"BindableData",_PS)_B(_M,
"ctor",2)function methodName(a)return g.netConst.CS_RANKLIST_GETFULL_INFO end function methodArgs(a)return{0,50}end
function parseData(a,b)a:push2FixedTimeRefreshData()a.allPlayer=b or{}end function setPraiseNum(a,b)local c=a.allPlayer[
"rank"][tostring(b)]c.praised_num=c.praised_num+1 end function getAllPlayer(a)return a.allPlayer end _B(_M,
"fixedTimeRefreshData",2,"isFunctionOpen",267)function isOpen(a,b)if true then return false end local c=g.
festivalManager:getDb(a:getActivityName())local d=g.timeManager:getServerTime()local e=g.databaseManager.
currentConfigReader:getCrossRankLevel()if g.mainData.userdata.level>=e and(d<c.startTime or d>c.endTime)then return true
end if b then local f=lang("translate_3467")if g.mainData.userdata.level<e then f=string.format(lang("translate_3468"),e
)end g.alertSuspend:showAlert(f)end return false end function getActivityName(a)return g.festivalConst.
ACTIVITY_CROSSRANK end end)_R("game/gamedata/RanklistData",function(...)module(...,_SC"BindableData",_PS)function ctor(a
,...)super.ctor(a,...)a.level=nil a.fight_force=nil a.popularity=nil a.star_nornal=nil a.achieve_point=nil end function
getTopByType(a,b)local c=nil;if b==g.ranklistConst.LEVEL then c=a.level elseif b==g.ranklistConst.FIGHTING then c=a.
fight_force elseif b==g.ranklistConst.POPULARITY then c=a.popularity elseif b==g.ranklistConst.COPY then c=a.star_nornal
elseif b==g.ranklistConst.ACHIEVEMENT then c=a.achieve_point end end function parseData(a,b)if type(b)~="table"then
return end for c,d in pairs(b)do local e=tonumber(d)a[c]=e;end end _B(_M,"getOpenSwitchEnums",37)function methodName(a)
return g.netConst.CS_RANKLIST_OWNINFO end function toString(a)return"RanklistData"end end)_R("game/gamedata/RebelData",
function()return function(...)module(...,seeall("core.BindableData"),package.seeall)RpNode=require(
"game.struct.redPoint.RpNode")CONFIG={maxNum=10,atkNumItem=15007,specialTime={0,2,12,14,18,22}}share_times=nil
attack_other_times=nil function toString(self)return"rebelData"end function ctor(self)super.ctor(self)self.maxNum=10 end
function methodName(self)return g.netConst.CS_REBEL_GET_INFO end function parseData(self,data)if type(data)~="table"then
return end g.databaseManager.rebelRewardReader:initRewardData()local configReader=g.databaseManager.rebelConfigReader:
getRowById(1)self.level_record=tonumber(data.level_record)or(tonumber(g.mainData.userdata and g.mainData.userdata.level)
or 1)self.levelIndex=self:getDRewardLevel()self.maxID=g.databaseManager.rebelConfigReader:getMaxRewardID(self.
level_record)self.have_reward=data.have_reward self.max_damage=tonumber(data.max_damage)self.damage=tonumber(data.damage
)self.use_count=tonumber(data.use_count)or 0 self.atk_count=tonumber(data.atk_count)or 0 self.last_recovery_time=
tonumber(data.last_recovery_time)or g.timeManager:getServerTime()self.share_times=data["share_count"]or 0 self.
attack_other_times=data["attack_share_count"]or 0 if data.is_have_rebel and self:checkCanAttackOther()then self.
rebel_notice=true end self:onLevelChange()g.mainData.userdata:bindSetter("level",self.onLevelChange,self)if type(data.
self_rebel)=="table"and next(data.self_rebel)~=nil then local t_data=self:processMyRebel(data.self_rebel)self:
setSelfRebel(t_data)else self:setSelfRebel(nil)end self.damageRewardData={}for i=1,(tonumber(self.maxID)or 0)do self.
damageRewardData[i]={i,0}end for k,v in ipairs(type(data.damage_reward)=="table"and data.damage_reward or{})do if self.
damageRewardData[v]then self.damageRewardData[v][2]=1 end end self:rewardDataSort()local recTime=tonumber(configReader
and configReader.recover_time)or 3600 if recTime<=0 then recTime=3600 end local nowTime=g.timeManager:getServerTime()
local gap=nowTime-self.last_recovery_time if gap<0 then gap=0 self.last_recovery_time=nowTime end if gap>=recTime*1000
then local skipTicks=math.floor(gap/recTime)-1 gap=gap-skipTicks*recTime self.last_recovery_time=self.last_recovery_time
+skipTicks*recTime if self.atk_count<self.maxNum then self:setAtkCount(math.min(self.maxNum,self.atk_count+skipTicks))
end end while gap>=recTime do gap=gap-recTime self.last_recovery_time=self.last_recovery_time+recTime if self.atk_count<
self.maxNum then self:setAtkCount(self.atk_count+1)end end local timerInterval=recTime-gap if timerInterval<=0 then
timerInterval=recTime end self._attackNumTimer=g.timerManager:addTimer(timerInterval,nil,function()self:
normalTimerHandler()end,1,nil,nil,0)self:initRedPStructure()regNotification(g.shopConst.NOTE_SHOP_RED_POINT,self.
onShopRedPointChg,self)self:push2FixedTimeRefreshData()self:push2FixedTimeRefreshNoDelay()g.network:regPushCallback(g.
netConst.SC_REBEL_SHARE_REBEL,function(ret)self:onShareRebelNotice(ret)end)g.network:regPushCallback(g.netConst.
SC_REBEL_KILLED,function(ret)self:setSelfRebel({})end)end function fixedTimeRefreshNoDelay(self)self.share_times=0 self.
attack_other_times=0 end function fixedTimeRefreshData(self)self.level_record=g.mainData.userdata.level self.levelIndex=
self:getDRewardLevel()self.maxID=g.databaseManager.rebelConfigReader:getMaxRewardID(self.level_record)self.max_damage=0
self.damage=0 sendNotification(g.noteConst.REBEL_SELF_INFO_CHG)for i=1,self.maxID do self.damageRewardData[i]={i,0}end
sendNotification(g.noteConst.REBEL_REFRESH_REWARD_PANEL)sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)end function
getRebelNotice(self)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_53,false)then return self.
rebel_notice else return false end end function getRedPoint(self)if self.isok then return self._redPoint.rebel:getState(
)else return false end end function getAttackNumLimit(self)return self.maxNum end function getTotalRecoveryTime(self)if
g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_53,false)then return(self.maxNum-self.atk_count)*g.
databaseManager.rebelConfigReader:getRowById(1).recover_time-(g.timeManager:getServerTime()-self.last_recovery_time)else
return 0 end end function initRedPStructure(self)self._redPoint={}local redPoint=self._redPoint redPoint.shop=RpNode:
new()redPoint.shop:setLeafCheckCallback(function()return false end)redPoint.damageReward=RpNode:new()redPoint.
damageReward:setLeafCheckCallback(function()return self:checkHaveDamageReward()end)redPoint.FKReward=RpNode:new()
redPoint.FKReward:setLeafCheckCallback(function()return self.have_reward end)redPoint.rebel=RpNode:new()redPoint.rebel:
addChild(redPoint.shop)redPoint.rebel:addChild(redPoint.damageReward)redPoint.rebel:addChild(redPoint.FKReward)redPoint.
rebel:setRootChangeCallback(function(b)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
CAMPAIGN_PANJUN})end)end function onShareRebelNotice(self,ret)if self:checkCanAttackOther()then self:setRebelNotice(true
)end end function checkCanAttackOther(self)local max_attack_other_times=g.databaseManager.rebelConfigReader:getRowById(1
)["attack_share_times"]if self.attack_other_times<max_attack_other_times then return true else return false end end
function setRebelNotice(self,b)self.rebel_notice=b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst.CAMPAIGN_PANJUN})end function getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_53}end function
rewardDataSort(self)local sortFunc=function(a,b)if a[2]==b[2]then return a[1]<b[1]else return a[2]<b[2]end end table.
sort(self.damageRewardData,sortFunc)end function checkHaveDamageReward(self)if self:canGetDamageReward(self.
damageRewardData[1][1])and self.damageRewardData[1][2]==0 then return true else return false end end function
canGetDamageReward(self,damageRewardId)local rewardData=g.databaseManager.rebelRewardReader:getRowById(damageRewardId)if
self.damage<rewardData.condition_number[self.levelIndex]then return false else return true end end function
getEnableDamageRewardOrders(self)local orders={}local t_data for i=1,self.maxID do t_data=self.damageRewardData[i]if
t_data[2]==1 then break end if self:canGetDamageReward(t_data[1])then table.insert(orders,i)end end return orders end
function getItemUsedNum(self)return self.use_count or 0 end function onShopRedPointChg(self)self._redPoint.shop:
clearState()sendNotification(g.noteConst.REBEL_SHOP_RED_POINT)end function setAtkCount(self,num)self.atk_count=num
sendNotification(g.noteConst.REBEL_ATTACK_NUM_CHG)end function normalTimerHandler(self)self.last_recovery_time=g.
timeManager:getServerTime()local row=g.databaseManager.rebelConfigReader and g.databaseManager.rebelConfigReader:
getRowById(1)or nil local recTime=tonumber(row and row.recover_time)or 3600 if recTime<=0 then recTime=3600 end self.
_attackNumTimer=g.timerManager:addTimer(recTime,nil,function()self:normalTimerHandler()end,1,nil,nil,0)if self.atk_count
<self.maxNum then self:setAtkCount(self.atk_count+1)end end function setSelfRebel(self,data)self.self_rebel=data
sendNotification(g.noteConst.REBEL_MY_REBEL_CHG)end function getSelfRebelInfo(self)if not g.mainData.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_53,false)then return{}end local rebelData=self.self_rebel if rebelData.tid then
tData=g.databaseManager.rebelReader:getRowById(rebelData.tid)local isTimeOut=(g.timeManager:getServerTime()>(tData.time+
rebelData.begin_time))if isTimeOut then return{}else return{name=tData.name,htid=tData.htid,quality=tData.quality}end
else return{}end end function getDRewardLevel(self)local level=tonumber(self.level_record)or(tonumber(g.mainData.
userdata and g.mainData.userdata.level)or 1)local row=g.databaseManager.rebelConfigReader and g.databaseManager.
rebelConfigReader:getRowById(1)or nil local levelRange=(row and type(row.level_range)=="table")and row.level_range or{}
local damageLevel for i=1,#levelRange do if level<=levelRange[i]then damageLevel=i break end end if damageLevel==nil
then damageLevel=#levelRange+1 end return damageLevel end function onLevelChange(self)local level=tonumber(g.mainData.
userdata and g.mainData.userdata.level)or 1 local row=g.databaseManager.rebelConfigReader and g.databaseManager.
rebelConfigReader:getRowById(1)or nil local limitTb=row and row.attack_limit or nil local y=(type(limitTb)=="table")and
g.util.getYByX(limitTb,level)or nil self.maxNum=(type(y)=="table"and tonumber(y[2]))or 0 end function processMyRebel(
self,data)data.finder_uid=g.mainData.userdata.uid data.finder_uname=g.mainData.userdata.uname data.finder_utid=g.
mainData.userdata.utid data.finder_dress_id=g.mainData.userdata.dress_id data.finder_guild_name=g.mainData.legionData:
getGuildName()data.killer_uid=data.killer local va_reward=data.va_reward if va_reward then data.find_drop=g.util:
parseDropsToTable(va_reward.find_drop)data.kill_drop=g.util:parseDropsToTable(va_reward.kill_drop)data.va_reward=nil end
return data end end end,true)_R("game/gamedata/RedPointData",function(...)module(...,_SC"BindableData",_PS)function
ctor(a,...)end end)_R("game/gamedata/RewardData",function(...)module(...,_SC"BindableData",_PS)network=require(
"system.Network")rewards=nil function methodName(a)return g.netConst.CS_REWARD_GETREWARDLIST end function methodArgs(a)
return{0,100}end function parseData(a,b)if b==nil then return end a.isLock=false a.rewards={}a.getRewardIds={}a.
rewardIds={}a:setRewards(b)a:regScRewardNew()a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a:resetState()a:initdata()end function regScRewardNew(a)local b=function(b)a:onRewardNew(b)end
network:ins():regPushCallback(g.netConst.SC_REWARD_NEW,b)local c=function(b)if g.mainData.openSwitchData:isAlreadyOpen(g
.openSwitchConst.NODE_52)then a:onRewardNew({b})end end network:ins():regPushCallback(g.netConst.SC_BOSS_KILL_REWARD,c)
end function onRewardNew(a,b)if a.isLock then return end for c,d in pairs(b)do if not a.getRewardIds[d.rid]then if not a
.rewardIds[d.rid]then table.insert(a.rewards,1,d)end end end a:setMainMenuState()end function setRewards(a,b)for c,d in
pairs(type(b)=="table"and b or{})do if not a.getRewardIds[d.rid]then table.insert(a.rewards,1,d)a.rewardIds[d.rid]=true
end end if#a.rewards>1 then table.sort(a.rewards,function(a,b)if not a or not b then return false end if a.send_time~=b.
send_time then return a.send_time>b.send_time end end)end a:setMainMenuState()end function delRewardByRid(a,b)a.
rewardIds[b]=nil a.getRewardIds[b]=nil for c,d in pairs(a.rewards)do if d.rid==b then table.remove(a.rewards,c)return
true end end return false end function setMainMenuState(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_JIANGLIZHONGXIN,isShow=#a.rewards>0,isAct=true})end function getRewardDataByRid(a,b)for c,d in
pairs(a.rewards)do if d.rid==b then return d end end return nil end end)_R("game/gamedata/RobGrainData",function(...)
module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"function toString(a)return"robGrainData"end function ctor(a)a.isReady=false a.server_list={}a.openTimeList={}end function methodName(a)return g.netConst.CS_ROBGRAIN_GET_MY_INFO end function parseData(a,b)if a:
checkIsOpen()then for c,d in pairs(b)do print(c,g.util:tableToString(d))a[c]=d end a.myCart=a.cart if a.myCart then a.
myCart.isMine=true end a.cart=nil a:initFilterData()a:initOpenTimer()a:push2FixedTimeRefreshData()g.network:
regPushCallback(g.netConst.SC_ROBGRAIN_BEROBED,function(b)a:onMyRobbed(b)end)g.network:regPushCallback(g.netConst.
SC_ROBGRAIN_CONVEY_GRAIN_SUCCESS,function(b)a:onMyCartArrive(b)end)a.isReady=true end end function initFilterData(a)a.
filterData=g.mainData.configData:getConfig("robGrainFilter")end function initOpenTimer(a)local b=g.databaseManager.
robGrainConfigReader:getRowById(1)local c=g.timeManager:getServerTime()local d=c-g.timeUtil:getToday0AmTimeStamp(c)a.
openTimeList={}for e,f in ipairs(b.exist_time)do table.insert(a.openTimeList,g.timeUtil:getSecondByStr(f[1]))table.
insert(a.openTimeList,g.timeUtil:getSecondByStr(f[2]))end local h for i,j in ipairs(a.openTimeList)do if d<j then h=i
break end end a.timePhase=h or 1 local k=a.openTimeList[a.timePhase]-d if k<0 then k=k+24*3600 end a.phaseTimer=g.
timerManager:addTimer(k,nil,onPhaseTimer,1,nil,a)end function onPhaseTimer(a)g.timerManager:removeTimer(a.phaseTimer)
local b=g.timeManager:getServerTime()local c=b-g.timeUtil:getToday0AmTimeStamp(b)a.timePhase=(a.timePhase+1-1)%(#a.
openTimeList)+1 local d=a.openTimeList[a.timePhase]-c if d<0 then d=d+24*3600 end sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ROBGRAIN})sendNotification(g.noteConst.ROB_GRAIN_REFRESH_REDP)
a.phaseTimer=g.timerManager:addTimer(d,nil,onPhaseTimer,1,nil,a)end function fixedTimeRefreshData(a)a.trans_num=0 a.
rob_num=0 a.car_tid=1 a.refresh_car_num=0 sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_ROBGRAIN})sendNotification(g.noteConst.ROB_GRAIN_REFRESH_REDP)sendNotification(g.noteConst.
ROB_GRAIN_BASE_INFO_CHG)end function getMyCart(a,b)if a.myCart then if g.timeManager:getServerTime()>=a.myCart.end_time
then a.myCart=nil end end return a.myCart end function onMyCartArrive(a,b)a.arriveNotice=b if a.isInScene then
sendNotification(g.noteConst.ROB_GRAIN_OPEN_SUCCESS_PANEL)end end function onMyRobbed(a,b)if a.myCart then a.myCart.
be_attack_num=b.be_attack_num a.myCart.loss_rate=b.loss_rate end end function calculateRes(a,b)local c=g.databaseManager
.robGrainCartReader:getRowById(b.car_tid)local d=c.grain_num local e=b.gold_num local f={0,0}for h,i in ipairs(b.
loss_rate)do f[1]=f[1]+math.floor(d*i/10000)end if e~=0 then for j,k in ipairs(b.loss_rate)do f[2]=f[2]+math.floor(e*k/
10000)end end return d-f[1],e-f[2]end function checkIsOpen(a,b)local c=g.mainData.legionData local d=g.mainData.userdata
local e=g.databaseManager.robGrainConfigReader:getRowById(1)if c:getGuildID()then if c:getGuildLevel()<e.clan_lv then if
b then g.alertSuspend:showAlert(string.format(lang("translate_1219"),e.clan_lv))end return false elseif d.level<e.
player_lv then if b then g.alertSuspend:showAlert(string.format(lang("translate_1220"),e.player_lv))end return false end
else if b then g.alertSuspend:showAlert(lang("chat_27"))end return false end return true end function checkQuickEntry(a)
if a:checkIsOpen()then if a.trans_num then local b=g.databaseManager.robGrainConfigReader:getRowById(1)if b.
grain_transport_num>a.trans_num then local c=g.timeManager:getServerTime()local d=c-g.timeUtil:getToday0AmTimeStamp(c)
local e=false for f,h in ipairs(b.exist_time)do if d>=g.timeUtil:getSecondByStr(h[1])and d<g.timeUtil:getSecondByStr(h[2
])then e=true break end end if e then return true else return false end end else return false end end return false end
end)_R("game/gamedata/ShopActSixYearData",function()return function(...)module(...,seeall(
"game.gamedata.base.BaseSixYearActivityData"),package.seeall)ShopItemDto=require(
"game.modules.activity.actSixyear.actSixYearShop.dto.ShopItemDto")RpNode=require("game.struct.redPoint.RpNode")
_className="ShopActSixYearData"_csMethodConst="CS_SIXYEAR_SHOP_GETINFO"_festivalConst="ACTIVITY_SIXYEAR_SHOP"
_skipTimeWindowInCheckShow=true function ctor(self)super.ctor(self)self.itemData={}self.isNotShowRed=false
regNotification(g.noteConst.BAG_DATA_CHANGE,self.regBagDataChange,self)end function getAllCostItem(self)local
allCostItem={}local sixconfig=g.databaseManager.activitySixYearConfigReader:getRowById(1)for _,item in ipairs(sixconfig.
item_show)do local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(item[2])if(type(path)~=
"string"or path=="")and item[1]~=g.priceTypeConst.ITEM and g.priceIconFactory then path=g.priceIconFactory:
getPriceIconPath(item[1])end local item_num if item[1]==g.priceTypeConst.ITEM then item_num=g.mainData.bagData:
getNumByTempId(item[2])elseif item[1]==g.priceTypeConst.HERO then item_num=g.mainData.herosData:getHtidNum(item[2])
elseif item[1]==g.priceTypeConst.FASHION then item_num=g.mainData.userdata.dress_info[iteminfo.itemData.id]and 1 or 0
else self.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(item[1],0))local _,curNum=g.spendManager:
checkIsEnoughByInfo(item[1],0,false)item_num=curNum end table.insert(allCostItem,{goldTypeIconPath=path or"",priceType=
item[1],price=item_num,priceId=item[2],})end return allCostItem end function parseData(self,data)if type(data)~="table"
or data=="not open"or not self:isOpen(true)then return end self.shopConfig=self:getWebDbData()self.open_time=self.
shopConfig.startTime self.end_time=self.shopConfig.endTime self.data=data self.buyInfo=data.buyInfo self.itemData={}self
:initShopItems()if not self.rpNode_root then self:creatRpNode()end self:push2FixedTimeRefreshData()end function
fixedTimeRefreshData(self)self:resetState()g.network:sendMsg(self:methodName(),function(ret)if ret=="not open"then
return end self:parseData(ret)sendNotification(g.noteConst.ACT_SIX_YEAR_SHOP_REFRESH)end,{})end function initShopItems(
self)for _,v in ipairs(self:getAllDbData())do local itemDto=self.ShopItemDto:new()itemDto:initData({item_id=v.id,buy_num
=(type(self.buyInfo)=="table"and self.buyInfo[tostring(v.id)])or 0,itemDb=v,})table.insert(self.itemData,itemDto)end end
function showRedPoint(self)if not self:checkIsShow()or self.isNotShowRed then return false end for _,v in pairs(self.
itemData)do if v:isShowRedPoint()then return true end end return false end function regBagDataChange(self)self:
refreshStage()end end end,true)_R("game/gamedata/SignInData",function(...)module(...,_SC"BindableData",_PS)
last_sign_time=nil last_sign_vip_multi=nil sign_num=nil level_recharge=nil level_sign=nil recharge_sign_num=nil
rechargeRmb=nil last_recharge_sign_time=nil va_recharge_sign=nil cur_recharge_goldNum=nil function ctor(a)super.ctor(a)a
.last_sign_time=0 a.last_sign_vip_multi=0 a.sign_num=0 a.level_recharge=1 a.level_sign=1 a.recharge_sign_num=0 a.
rechargeRmb=0 a.last_recharge_sign_time=0 a.va_recharge_sign={}a.cur_recharge_goldNum=0 end function methodName(a)return
g.netConst.CS_ACTIVITY_SIGN_GETINFO end function parseData(a,b)if type(b)~="table"then return end a.rechargeChange=false
local c=g.mainData.userdata and g.mainData.userdata.uid or nil if b.uid==nil or c==nil or tostring(c)==tostring(b.uid)
then a.rechargeRmb=0 for d,e in pairs(b)do a[d]=e end end a.rechargeRmb=tonumber(a.rechargeRmb)or 0 a.recharge_sign_num=
tonumber(a.recharge_sign_num)or 0 a.sign_num=tonumber(a.sign_num)or 0 a.last_sign_time=tonumber(a.last_sign_time)or 0 a.
level_recharge=tonumber(a.level_recharge)or(tonumber(g.mainData.userdata and g.mainData.userdata.level)or 1)a.level_sign
=tonumber(a.level_sign)or a.level_recharge a.va_recharge_sign=type(a.va_recharge_sign)=="table"and a.va_recharge_sign or
{}local f=tonumber(g.mainData.userdata and g.mainData.userdata.gold_recharge_accum_all)or 0 a:setCurRechargeGoldNum(f)a:
setTodayRechargeNum()g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.setTodayRechargeNum,a)a:
push2FixedTimeRefreshData()if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.
NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end end function fixedTimeRefreshData(a)a.rechargeData=nil a.rechargeRmb=0 a.
level_recharge=g.mainData.userdata.level a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)a.
recharge_sign_num=a.recharge_sign_num+1 a.va_recharge_sign={}end function isNotSignIn(a)if not g.mainData.openSwitchData
:isAlreadyOpen(g.openSwitchConst.NODE_4)then return false end return not g.timeUtil:checkTimeIsToday(a.last_sign_time)
end function isNotRechargeSignIn(a)if g.SDKUtil.getAppleReviewState()then return false end if not g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_4)then return false end a.charge_require=a:getRechargeSignInData()[
"charge_require"]local b=false for c,d in ipairs(a.charge_require)do if a.va_recharge_sign[tostring(d)]==false then
return true elseif a.va_recharge_sign[tostring(d)]==nil then b=true end end if b then local e=g.mainData.configData:
getConfig("initRechargeSignInStamp")if g.timeUtil:checkTimeIsToday(e)then return false else g.mainData.configData:
setConfig("initRechargeSignInStamp",g.timeManager:getServerTime())return true end end return false end function
getRechargeSignInData(a)if a.rechargeData then return a.rechargeData end local b=tonumber(a.recharge_sign_num)or 0 local
c=a:getRechargeSignIdLen()if not c or c<=0 then a.rechargeData={charge_require={},reward={}}return a.rechargeData end
local d=b%c local e=g.databaseManager.activitySignInRechargeReader:getRowById(d+1)if not e then a.rechargeData={
charge_require={},reward={}}return a.rechargeData end local f=tonumber(a.level_recharge)or(tonumber(g.mainData.userdata
and g.mainData.userdata.level)or 1)local h=a:getGradeByLevelAndArray(e["lv_range"]or{},f)local i=string.format(
"sign_in_reward_%s",h)local j=e[i]or{}a.rechargeData={charge_require=e["charge_require"]or{},reward=j}return a.
rechargeData end _B(_M,"getGradeByLevelAndArray",3964)function getRechargeSignIdLen(a)if a.dbLen then return a.dbLen end
a.dbLen=#g.databaseManager.activitySignInRechargeReader:getAllIds()return a.dbLen end _B(_M,"setCurRechargeGoldNum",574)
function onRechargeAccum(a,b)local c=tonumber(b and b.data and b.data["num"])or 0 a.rechargeRmb=(tonumber(a.rechargeRmb)
or 0)+c a.va_recharge_sign=type(a.va_recharge_sign)=="table"and a.va_recharge_sign or{}a.charge_require=a:
getRechargeSignInData()["charge_require"]or{}for d,e in ipairs(a.charge_require)do if not a.va_recharge_sign[tostring(e)
]and e<=a.rechargeRmb then a.va_recharge_sign[tostring(e)]=false end end if g.actRedPointManager and g.
actRedPointManager.rpNodes and g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_19]then g.actRedPointManager.
rpNodes[g.activityConst.ACTIVITY_19]:clearState()end a.rechargeChange=not a.rechargeChange end function
setTodayRechargeNum(a,b)local c=tonumber(g.mainData.userdata and g.mainData.userdata.gold_recharge_accum_all)or 0 local
d=tonumber(a.cur_recharge_goldNum)or c local e=(c-d)/10 a:setCurRechargeGoldNum(c)a.rechargeRmb=(tonumber(a.rechargeRmb)
or 0)+e a.va_recharge_sign=type(a.va_recharge_sign)=="table"and a.va_recharge_sign or{}a.charge_require=a:
getRechargeSignInData()["charge_require"]or{}for f,h in ipairs(a.charge_require)do if not a.va_recharge_sign[tostring(h)
]and h<=a.rechargeRmb then a.va_recharge_sign[tostring(h)]=false end end if b and g.actRedPointManager and g.
actRedPointManager.rpNodes and g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_19]then g.actRedPointManager.
rpNodes[g.activityConst.ACTIVITY_19]:clearState()end a.rechargeChange=not a.rechargeChange end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_4}end end)_R("game/gamedata/SoaringCopyData",function(...)module(...,
seeall("game.gamedata.base.BaseDefeatCopyData"),_PS)_toStringName="SoaringCopyData"_csMethodLiteral=
"soaringCopy.getLoginInfo"_configReaderKey="soaringConfigReader"_openSwitchNode="NODE_189"_ignoreNotOpenStr=true
_checkOpenInRed=true function checkIsOpen(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_189)
then return false end if not g.mainData.userdata.soaring_copy_close then return true end return false end function
getSoaringConfigReader(a)return a:_getConfigRow()end end)_R("game/gamedata/SoulGeneralData",function(...)module(...,_SC"BindableData",_PS)free_refresh_num=nil buy_refresh_num=nil current_id=nil attack_num=nil buy_attack_num=nil skip=nil function ctor(a)super.ctor(a)a.free_refresh_num=0 a.buy_refresh_num=0 a.current_id=1 a.attack_num=0 a.buy_attack_num=0 a.skip=0 a.config=g.databaseManager and g.databaseManager.soulGeneralConfigReader and g.databaseManager.soulGeneralConfigReader:getRowById(1)or{fight_free=0,refresh_free=0}end function methodName(a)return"soulGeneral.getInfo"end function parseData(a,b)a.config=g.databaseManager.
soulGeneralConfigReader:getRowById(1)a.free_refresh_num=b["free_refresh_num"]a.buy_refresh_num=b["buy_refresh_num"]a.
current_id=b["current_id"]a.attack_num=b["attack_num"]a.buy_attack_num=b["buy_attack_num"]a.skip=b["skip"]a:
push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a.free_refresh_num=0 a.buy_refresh_num=0 a.attack_num=0 a
.buy_attack_num=0 end function getLastfreeAttackNum(a)return(tonumber(a.config and a.config["fight_free"])or 0)+(
tonumber(a.buy_attack_num)or 0)-(tonumber(a.attack_num)or 0)end function getLastRefreshNum(a)return a.config[
"refresh_free"]-a.free_refresh_num+g.databaseManager.vipReader:getValueByVipAndKey(g.mainData.userdata.vip,
"soul_generals_refresh_times")-a.buy_refresh_num end function getLastfreeRefreshNum(a)return a.config["refresh_free"]-a.
free_refresh_num end function isHaveFreeRefreshNum(a)return a.free_refresh_num<a.config["refresh_free"]end function
isHaveBuyRefreshNum(a)return a.buy_refresh_num<g.databaseManager.vipReader:getValueByVipAndKey(g.mainData.userdata.vip,
"soul_generals_refresh_times")end function isFunctionOpen(a)local b=tonumber(g.mainData.userdata and g.mainData.userdata
.level)or 0 local c=(g.mainData.userdata and g.mainData.userdata.currentConfig)or(g.databaseManager and g.
databaseManager.currentConfigReader and g.databaseManager.currentConfigReader:getConfig())local d=c and tonumber(c[
"open_soul_generals"])or 999999 return b>=d end function isHaveAttackNum(a)if(a.isok)then return a:getLastfreeAttackNum(
)>0 end return false end function addAttckNum(a,b)a.attack_num=a.attack_num+b end function getAttckNum(a)return a.
attack_num end end)_R("game/gamedata/SpiritBookData",function(...)module(...,seeall(
"game.gamedata.base.BaseCollectionBookData"),_PS)_toStringName="spiritBookData"_csMethodConst="CS_BOOK_GETALLDATA"
_bookArgKey="spirit"_openSwitchNode="NODE_68"_bookReaderKey="spiritBookReader"_bookStarReaderKey="spiritBookStarReader"
_bookGiftReaderKey="spiritBookGiftReader"_tidField="spirit_tid"_dataMapField="_spiritData"_rootRedField="spiritBookRedP"
_starConsumeField="spirit_star_consume"_bonusTitleKey="public_word_zhanhuntujianjihuo"_formationStarSumMethod=
"getAllOrangeSpiritProgressLevelSum"_formationStarAlertKey="translate_1217"_starUpPanelKey="spiritBookStarUpPanel"
_unlockGiftPanelKey="spiritBookUnlockGiftPanel"_starUpSuccessPanelKey="spiritBookStarUpSuccessPanel"_resetPanelKey=
"spiritBookResetPanel"_starUpNoteKey="SPIRITBOOK_STARUP"_refreshResetNoteConst="SPIRITBOOK_REFRESH_RESET_TIMES"
_bagChangeHandlerName="onGetSpirit"_availItemTypeKey="ITEM_TYPE_SPIRIT"_useServerProgress=true _enableRedPoint=true
_enableStarGiftOnParse=true _forceZeroResetCount=true function ctor(a)super.ctor(a)a._suitData={}a._spiritData={}a.totalStar=0 a.bonusLvLimit=0 a.lvLimitMap={}if false then a.totalStar=nil end a.bonusLvLimit=nil a.
lvLimitMap=nil end function _onBeforeParseLoop(a,b)a.lvLimitMap=g.databaseManager.spiritBookGiftReader:getLvLimitMap()
end function _onAfterSuitInit(a,b)a:_calculateBonusLV()end function _calculateBonusLV(a)local b=0 for c,d in ipairs(a.
_suitData)do b=b+d.star end a.totalStar=b local e=0 for f=1,b do local g=a.lvLimitMap[f]if g then e=e+g end end a.
bonusLvLimit=e end function getAttr(a,b)return a.gift_attrMap[b]or 0 end _B(_M,"getSpiritAttr",1045)function
onGetSpirit(a,b)local c=b.data.send_data a:_handleNewItemsMap(c["add"][ItemConsts.ITEM_TYPE_SPIRIT])end _B(_M,
"_addSpiritBookBonus",695)function _onAfterStarUpHook(a,b,c,d)a.totalStar=a.totalStar+1 if d then a.bonusLvLimit=a.
bonusLvLimit+d end g.mainData.heroFormationData:spiritBookSetCalculateFlag()g.moduleManager.close(g.panelNameConst.
spiritBookStarUpPanel)for e,f in ipairs(a._redPoint)do f:clearState()end sendNotification(g.noteConst.SPIRITBOOK_STARUP,
b.id)local h if c or d then local i=function(...)g.moduleManager.open(g.panelNameConst.spiritBookUnlockGiftPanel,{
giftData=c,lvLimit=d})end h={data=b,cb=i}else h={data=b}end g.alertSuspend:showAlert(lang("translate_1218"))g.
moduleManager.open(g.panelNameConst.spiritBookStarUpSuccessPanel,h)end function _onAfterResetStarHook(a)a:
_calculateBonusLV()g.mainData.heroFormationData:spiritBookSetCalculateFlag()end function _isBagItemUnmodified(a,b)return
not b:isReinforced()end function getBonusLvLimit(a)return a.bonusLvLimit or 0 end end)_R("game/gamedata/StarSoulData",
function(...)module(...,_SC"BindableData",_PS)StarSoulPointItem=_RM"starSoul.item.StarSoulPointItem"StarSoulSkillItem=
_RM"starSoul.item.StarSoulSkillItem"StarSoulPageItem=_RM"starSoul.item.StarSoulPageItem"star_soul_map=nil star_soul_page
=nil _major_attr_data=nil _hero_attr_data=nil _angry_skill=nil _hero_gift_id=nil attrList_giftAddAll=nil openCurrentPage
=nil reset_use_times=nil function ctor(a)super.ctor(a)a.star_soul_map={}a.star_soul_page={}a._major_attr_data={}a.
_major_attr_data={}a._hero_attr_data={}a.attrList_giftAddAll={}end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_108}end function methodName(a)return g.netConst.CS_STAR_SOUL_GETINFO end _B(_M,"methodArgs",37)
function toString(a)return"StarSoulData"end function parseData(a,b)a:_initPageData()a:_initStarSoulData()if type(b)~=
"table"then return end local c=b[1]for d,e in pairs(toarray(c))do local f=tonumber(d)for h,i in pairs(e["star_soul"])do
local j=a:getPointDataById(tonumber(h))j:setLevel(i)end if e["skill"]then local k=a:getSkillDataByPageId(tonumber(f))k:
setStatus(1)local l=g.mainData.userdata.level if a.star_soul_page[f+1]and l>=a.star_soul_page[f+1]["dbItem"][
"open_level"]then a.star_soul_page[f+1]:setStatus(1)a.openCurrentPage=f+1 else a.openCurrentPage=f end end end a:
starSoulCheck()a:calculateAttr()local m=b[2]or{}a._angry_skill=m["angry_skill"]a._hero_gift_id=m["gift_skill"]a.
reset_use_times=b[3]and b[3]["reset_num"]or 0 a:checkRedPoint()end function getResetNum(a)return a.reset_use_times or 0 end
function setResetNum(a,b)a.reset_use_times=b end function _initStarSoulData(a)local b=g.databaseManager.
starSoulInfoReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.starSoulInfoReader:getRowById(d)local f=e
["starSoul_page"]local h=StarSoulPointItem:new()h:setData(e)if a.star_soul_map[f]==nil then a.star_soul_map[f]={}end if
a.star_soul_map[f]["points"]==nil then a.star_soul_map[f]["points"]={}end a.star_soul_map[f]["points"][d]=h end local i=
g.databaseManager.starSoulSkillInfoReader:getAllIds()for j,k in ipairs(i)do local l=g.databaseManager.
starSoulSkillInfoReader:getRowById(k)local m=l["starSoul_page"]if a.star_soul_map[m]==nil then a.star_soul_map[m]={}end
local n=StarSoulSkillItem:new()n:setData(l)a.star_soul_map[m]["skill"]=n end end function calculateAttr(a)a.
_major_attr_data={}a._hero_attr_data={}if not a.star_soul_map then return end for b,c in pairs(a.star_soul_map)do local
d=c["points"]or{}for e,f in pairs(d)do local h=f["status"]local i=f["level"]if h==1 and i>0 then local j=f["dbItem"][
"attr_type"]local k=f["dbItem"]["attr"]for l,m in pairs(k)do local n=m[1]local o=m[2]if j==0 then local p=a.
_major_attr_data[n]or 0 a._major_attr_data[n]=p+o*i elseif j==1 then local q=a._hero_attr_data[n]or 0 a._hero_attr_data[
n]=q+o*i end end end end end local r=a:getHeroGiftId()if r then local s=g.databaseManager.herogiftReader:getRowById(r)
local t=s["attri_ids"]or{}for u,v in pairs(t)do local w=v[1]local x=v[2]local y=a._major_attr_data[w]or 0 a.
_major_attr_data[w]=y+x end end a:calculateAttrGiftAddAll()end function calculateAttrGiftAddAll(a)a.attrList_giftAddAll=
{}local b=a:getHeroGiftId()if b then local c=g.databaseManager.herogiftReader:getRowById(b)if(c["add_all_attri_type"]and
c["add_all_attri"])then local d={}for e,f in ipairs(c["add_all_attri"])do d[f[1]]=f[2]end local h={["type"]=c[
"add_all_attri_type"],["attrs"]=d}table.insert(a.attrList_giftAddAll,h)end end end function _initPageData(a)local b=g.
databaseManager.starSoulPageInfoReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.
starSoulPageInfoReader:getRowById(d)local f=StarSoulPageItem:new()f:setData(e)if d==1 then f:setStatus(1)a.
openCurrentPage=1 end a.star_soul_page[d]=f end end function starSoulCheck(a)for b,c in pairs(a.star_soul_map)do for d,e
in pairs(c["points"]or{})do if#e.dbItem["pre_id"]==0 then e:setStatus(1)else local f=a.star_soul_page[b]if f.status==1
then if a:checkPointStatus(d)then e:setStatus(1)end end end end end end function checkPointStatus(a,b)local c=a:
getPointDataById(b)local d=c.dbItem["pre_id"]local e=0 if#d>1 then e=c.dbItem["pre_type"]end local f=0 for g,h in
ipairs(d)do local i=a:getPointDataById(h)if e==0 then if i.level>=i.dbItem["level_next"]then return true end elseif e==1
then if i.level>=i.dbItem["level_next"]then f=f+1 else return false end end end if f==#d then return true end return
false end function getPointDataById(a,b)if next(a.star_soul_map)==nil then a:_initPageData()a:_initStarSoulData()end local c=b and g.databaseManager.starSoulInfoReader:getRowById(b)or nil local d=c and c[
"starSoul_page"]if d and a.star_soul_map[d]and a.star_soul_map[d]["points"]then return a.star_soul_map[d]["points"][b],d end end function getSkillDataByPageId(a,b)if a.
star_soul_map[b]then return a.star_soul_map[b]["skill"]end end function upgrade(a,b)local c=a:getPointDataById(b)c:
setLevel(c:getLevel()+1)local d=a:checkNextPage(c)local e=false if c:getLevel()>=c.dbItem["level_next"]then local f=c.
dbItem["post_id"]for g,h in ipairs(f)do local i=a:getPointDataById(h)local j=i.dbItem["starSoul_page"]if a.
star_soul_page[j].status==1 and a:checkPointStatus(i.dbItem.id)then if i.status==0 then i:setStatus(1)e=true end end end
end a:calculateAttr()a:checkRedPoint()return d,e end function checkNextPage(a,b)local c=b.dbItem["starSoul_page"]local d
=a:getSkillDataByPageId(c)local e=false if a:checkSkillStatus(c)then if d.status==0 then d:setStatus(1)sendNotification(
g.noteConst.NOTE_STAR_SKILL_ACTIVATE)e=true end local f=g.mainData.userdata.level if a.star_soul_page[c+1]and f>=a.
star_soul_page[c+1]["dbItem"]["open_level"]then a.star_soul_page[c+1]:setStatus(1)a.openCurrentPage=c+1 for h,i in
ipairs(d.dbItem["after"])do local j=a:getPointDataById(i)j:setStatus(1)end end end return e end function
checkSkillStatus(a,b)local c=g.databaseManager.starSoulPageInfoReader:getRowById(b)local d=g.mainData.userdata.level if
d<c["open_level"]then return end local e=a:getSkillDataByPageId(b)local f=e.dbItem["before"]local h=0 if#f>1 then h=e.
dbItem["pre_type"]end local i=0 for j,k in ipairs(f)do local l=a:getPointDataById(k)if h==0 then if l.level>=l.dbItem[
"level_next"]then return true end elseif h==1 then if l.level>=l.dbItem["level_next"]then i=i+1 else return false end
end end if i==#f then return true end return false end function getMajorAttrData(a)return a._major_attr_data end
function getHeroAttrData(a)return a._hero_attr_data end function getMajorAttr(a,b)return a._major_attr_data[b]or 0 end
function getHeroAttr(a,b)return a._hero_attr_data[b]or 0 end function getAngrySkill(a)if a._angry_skill and a.
_angry_skill>0 then return a._angry_skill end end function setAngrySkill(a,b)a._angry_skill=b end function
getAngrySkillId(a)local b=a:getAngrySkill()if b then local c=g.databaseManager.starSoulSkillInfoReader:getRowById(b)if(c
["fashion_id"]and g.mainData.userdata.dress_info[c["fashion_id"]])then return c["changeSkill_id"]end return c["skill_id"
]end end function setHeroGift(a,b)a._hero_gift_id=b a:calculateAttr()end function getHeroGift(a)if a._hero_gift_id and a
._hero_gift_id>0 then return a._hero_gift_id end end function getHeroGiftId(a)local b=a:getHeroGift()if b then local c=g
.databaseManager.starSoulSkillInfoReader:getRowById(b)return c["skill_id"]end end function getResetItemData(a)local b=g.
databaseManager.starSoulInfoReader:getAllIds()local c={}local d={}for e,f in ipairs(b)do local h,i=a:getPointDataById(f)
if h.level>0 then for j=1,h.level do local k=a:getUpgradeCost(f,j-1)for l,m in pairs(k)do if m[1]==g.priceTypeConst.ITEM
then local n=m[2]if c[n]==nil then c[n]=m[3]else c[n]=c[n]+m[3]end else local o=m[1]if d[o]==nil then d[o]=m[3]else d[o]
=d[o]+m[3]end end end end end if i>a.openCurrentPage then break end end local p={}for q,r in pairs(c)do table.insert(p,{
4,q,r})end for s,t in pairs(d)do table.insert(p,{s,0,t})end return p end function reset(a)a.star_soul_map={}a.
star_soul_page={}a:_initPageData()a:_initStarSoulData()a:starSoulCheck()a:setAngrySkill(0)a:setHeroGift(0)a:
checkRedPoint()end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_108}end function checkRedPoint(a)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_XINGHUN,isShow=a:checkPoint()})end
function checkPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_108)then return false end if
a.redPointClose then return false end local b=a.star_soul_map[a.openCurrentPage]if b then for c,d in pairs(b["points"])
do if d.status==1 and d:isLevelMax()==false then if a:checkCanUp(d)then return true end end end end return false end
function checkCanReset(a)local b=a.star_soul_map[1]["points"][10101]return b.level>0 end _B(_M,"getUpgradeCost",6794)
function checkCanUp(a,b)local c=b["dbItem"]["id"]local d=b["level"]or 0 local e=a:getUpgradeCost(c,d)for f,h in pairs(e)
do if h[1]==g.priceTypeConst.ITEM then local i=h[2]local j=g.mainData.bagData:getNumByTempId(i)if h[3]>j then return
false end else if not g.spendManager:checkIsEnoughByInfo(h[1],h[3],false)then return false end end end return true end
end)_R("game/gamedata/StatueCopyData",function(...)module(...,seeall("game.gamedata.base.BaseMultiCopyData"),_PS)
StatueCopyChapterInfoDto=_RM"statueCopy.struct.StatueCopyChapterInfoDto"_chapterDtoClass=StatueCopyChapterInfoDto
_toStringName="StatueCopyData"_csMethodConst="CS_STATUECOPY_GET_BASEINFO"_chapterReaderKey="statueCopyReader"_freeNumKey
="statueCopy_freeNum"_limitNumKey="statueCopy_limitNum"_openSwitchNode="NODE_154"end)_R("game/gamedata/StatueData",
function(...)module(...,seeall("game.gamedata.base.BaseArtifactEquipData"),_PS)StatueItem=_RM"statue.StatueItem"
_itemClass=StatueItem _mapField="statueMap"_infoReaderKey="statueReader"_csMethodConst="CS_STATUE_GETINFO"_toStringName=
"StatueData"_openSwitchNode="NODE_154"_upgradeMenuNoteKey="NOTE_STATUE_UPGRADE_STATE"_redsGetterMethod="getStatues"
_sortShowValueList=true function ctor(a,...)super.ctor(a,...)a.unionMap={}a.unionMapShow={}a.unionMapShowAll={}a:
getAttrPerRelateMap()end function getAttrPerRelateMap(a)a.attrPerRelateMap={}for b,c in pairs(AttrConst.per_final_map)do
a.attrPerRelateMap[c]=AttrConst.per_add_map[b]end end function getUnionAttrPercent(a,b,c)local d=a.unionMap and a.
unionMap[b]or nil local e=a.attrPerRelateMap and a.attrPerRelateMap[c]or nil return((d and e and d[e])or 0)/10000+1 end
function parseData(a,b)local c=toarray(b)a:_initArtifactItems()for d,e in pairs(c)do a.statueMap[d]:setData(e)a.
statueMap[d]:saveCurrentWashValue()end a.calculateFlag=true a:calculateUnionMap()a:checkRedPoint(true)end function
getStatueById(a,b)return a.statueMap[b]end function getStatues(a)return a.statueMap end function _calculateAttr(a)if a.
calculateFlag==true then a.attrMap={}for b,c in pairs(a.statueMap)do local d={}g.attrUtil:addAttrs(d,c["attrMap"])a:
calculateUnionAttr(d,b)for e,f in pairs(d)do g.attrUtil:addAttr(a.attrMap,e,f)end g.attrUtil:addAttrs(a.attrMap,c[
"attrMapStar"])a:saveAsShowValue(c,d,c["attrMapStar"])for h,i in pairs(c["gift_attrMap"])do g.attrUtil:addAttr(a.attrMap
,h,i)end end a.calculateFlag=false end end function checkRedPoint(a,b)if not b and not a.isok then return end local c=a:
getReds()local d=false for e,f in ipairs(c)do if f>0 then d=true end end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.NOTE_STATUE_UPGRADE_STATE,isShow=d})end end)_R(
"game/gamedata/SuperCheckInData",function(...)module(...,_SC"BindableData",_PS)TaskNote=_RC"TaskNote"AdRpNode=_RS
"redPoint.AdRpNode"function toString(a)return"superCheckInData"end function methodName(a)return g.netConst.
CS_SUPER_CHECK_IN_GET_INFO end function parseData(a,b)if type(b)~="table"then return end a.curDay=tonumber(b.cur_day)or
1 a.accNum=tonumber(b.acc_num)or 0 local c={}for d,e in pairs(type(b.va_sign)=="table"and b.va_sign or{})do c[tonumber(d
)]=e end a.signMap=c local f=0 local g=0 for h,i in pairs(a.signMap)do g=g+1 if i==2 then f=f+1 end end a.complementNum=
f a.checkNum=g a:initRedP()a:push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)a.curDay=a.curDay+1 if
a.curDay>30 then a.curDay=1 a.accNum=0 a.signMap={}a.complementNum=0 a.checkNum=0 end sendNotification(g.noteConst.
NOTE_SUPER_CHECK_IN_REFRESH_PANEL)end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_122}end _B(_M,
"getRedPoint",2)function initRedP(a)local b b=AdRpNode:new()b:setLeafCheckCallback(function()local b=g.databaseManager.
superCheckInConfigReader:getRowById(1)local c=b.reqiure_number[a.accNum+1]if c and c<=a.checkNum then return true end if
not a.signMap[a.curDay]and g.mainData.dayTaskData.super_checkin_score>=b.require_activePoint then return true end return
false end)b:setChangeCallback(function(a)sendNotification(TaskNote.RED_POINT_UPDATE_NOTE)end)a.superCheckInRedP=b g.
mainData.dayTaskData.taskRedP:addChild(b)end function getIsOk(a)return a.isok end end)_R(
"game/gamedata/SuperMapBrawlData",function(...)module(...,seeall("game.gamedata.base.BaseSuperMapModeData"),_PS)
_toStringName="SuperMapBrawlData"_openSwitchNode="NODE_17"_csMethodConst="CS_CROSSGUILDWAR_DEV_GET_BASEINFO"_dumpLabel=
"CS_CROSSGUILDWAR_DEV_GET_BASEINFO=========="_initShowGuide=true _matchConfigReaderKey="clanContendReader"
_matchConfigRowId=2 _onHookRowId=2 end)_R("game/gamedata/SuperMapBrawlTaskData",function(...)module(...,seeall(
"game.gamedata.base.BaseSuperMapTaskData"),_PS)SuperMapNetwork=_RM"superMapBrawl.SuperMapNetwork"_taskNotifyPushConst=
"SC_CROSSGUILDWAR_DEV_TASKNOTIFY"_mapConstTableKey="superMapBrawlConst"_csMethodConst="CS_CROSSGUILDWAR_DEV_GETTASKINFO"
_taskReaderKey="superMapTaskReader"_closeUserdataField="cross_guild_war_dev_close"end)_R("game/gamedata/SuperMapData",
function(...)module(...,seeall("game.gamedata.base.BaseSuperMapModeData"),_PS)_toStringName="SuperMapData"
_openSwitchNode="NODE_17"_csMethodConst="CS_CROSSGUILDWAR_GET_BASEINFO"_dumpLabel=
"CS_CROSSGUILDWAR_GET_BASEINFO=========="_regBuyPushInCtor=true _checkLimitTypeOnBuy=true _matchConfigReaderKey=
"clanContendReader"_matchConfigRowId=1 _onHookRowId=1 end)_R("game/gamedata/SuperMapFodderData",function(...)module(...,
seeall("game.gamedata.base.BaseSuperMapModeData"),_PS)LegionCrossServerConst=_RC"LegionCrossServerConst"_toStringName=
"SuperMapFodderData"_openSwitchNode="NODE_265"_csMethodConst="CS_FODDERBATTLE_GETINFO"_checkLimitTypeOnBuy=true
_nestedPromotedList=true _matchConfigReaderKey="clanContendFodderReader"_matchConfigRowId=1 _onHookRowId=1 function
parseData(a,b)a:push2FixedTimeRefreshData()if type(b)~="table"then return end a.Condition={b.cg_member_num,b.
cg_fight_force,b.cg_sign_num}a:setCondition(b)a.is_battle_member=b.is_battle_member a.is_reg=b.is_reg a.enemyData=b.
enemy or{}a.endInfo=b.endInfo or{}end function setCondition(a,b)if not b.cg_member_num or not b.cg_fight_force or not b.
cg_sign_num then return end local c={b.cg_member_num,b.cg_fight_force,b.cg_sign_num}for d=1,3 do a.Condition[d]=
tonumber(c[d])end end function canJoin(a)return not g.util:tableIsNil(a.enemyData)end function getIsSign(a)return a.
is_reg end function setIsSign(a)a.is_reg=true end function getMemberType(a)local b=g.mainData.legionCrossServerData:
getGuildMemberType()return b==LegionCrossServerConst.LEADER or b==LegionCrossServerConst.VICE_LEADER end function
getFightResultByRound(a,b)return a.enemyData[tostring(b)]or{}end function isRoundOver(a,b)local c=a.endInfo[tostring(b)]
return c and(c==1 or c==0)or false end function getOverRound(a)for b=1,6 do if a.endInfo[tostring(b)]==0 then return b
end end return 999 end function isBattleMember(a)return a.is_battle_member end function getSelfGuildInfo(a)return{
guildId=g.mainData.legionCrossServerData:getGuildID(),guildName=g.mainData.legionCrossServerData:getGuildName(),
guild_fightForce=a.Condition[2],guild_icon=g.mainData.legionCrossServerData:getGuildIconId(),}end end)_R(
"game/gamedata/SuperMapFodderTaskData",function(...)module(...,seeall("game.gamedata.base.BaseSuperMapTaskData"),_PS)
SuperMapNetwork=_RM"fodderBattle.SuperMapNetwork"_mapConstTableKey="superMapFodderConst"_csMethodConst=
"CS_CROSSGUILDWAR_GETTASKINFO_FODDER"_taskReaderKey="superMapFodderTaskReader"_B(_M,"ctor",1020)function methodArgs(a)
local b=require("game.modules.fodderBattle.enterView.SuperMapTimeUtil")return{b:getCurPhases().phases}end function
regPush(a)a.network:regPushCallback(g.netConst.SC_CROSSGUILDWAR_TASKCHANGE_FODDER,function(b)a:onPushTaskChange(b)end)
end function unRegPush(a)a.network:removePushCallback(g.netConst.SC_CROSSGUILDWAR_TASKCHANGE_FODDER)end function
getCurRound(a)if not a.SuperMapTimeUtil then a.SuperMapTimeUtil=require(
"game.modules.fodderBattle.enterView.SuperMapTimeUtil")end return a.SuperMapTimeUtil:getCurPhases().phases end function
updateTaskData(a)g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GETTASKINFO_FODDER,function(b)a:parseData(b)end,{a:
getCurRound()})end function onPushTaskChange(a,b)local c=false for d,e in pairs(b)do if not a.taskDatas[d]then a:
updateTaskData()break else a.taskDatas[d][1]=e c=true end end if c then a:updateRedState()end end function
updateRedState(a)sendNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP)end _B(_M,"dispose",1003)end)_R(
"game/gamedata/SuperMapScuffleData",function(...)module(...,seeall("game.gamedata.base.BaseSuperMapModeData"),_PS)
_toStringName="SuperMapBrawlData"_openSwitchNode="NODE_17"_csMethodConst="CS_CROSSGUILDWAR_SCUFFLE_GET_BASEINFO"
_dumpLabel="CS_CROSSGUILDWAR_SCUFFLE_GET_BASEINFO=========="_saveProceed=false _matchConfigReaderKey=
"clanContendRobReader"_matchConfigRowId=1 _onHookRowId=2 end)_R("game/gamedata/SuperMapScuffleTaskData",function(...)
module(...,seeall("game.gamedata.base.BaseSuperMapTaskData"),_PS)SuperMapNetwork=_RM"superMapScuffle.SuperMapNetwork"
_taskNotifyPushConst="SC_CROSSGUILDWAR_SCUFFLE_TASKNOTIFY"_mapConstTableKey="superMapScuffleConst"_csMethodConst=
"CS_CROSSGUILDWAR_SCUFFLE_GETTASKINFO"_taskReaderKey="superMapRobTaskReader"end)_R("game/gamedata/SuperMapTaskData",
function(...)module(...,seeall("game.gamedata.base.BaseSuperMapTaskData"),_PS)SuperMapNetwork=_RM
"superMap.SuperMapNetwork"_taskNotifyPushConst="SC_CROSSGUILDWAR_TASKNOTIFY"_mapConstTableKey="superMapConst"
_csMethodConst="CS_CROSSGUILDWAR_GETTASKINFO"_taskReaderKey="superMapTaskReader"end)_R("game/gamedata/TaskData",function
(...)module(...,_SC"BindableData",_PS)TaskDto=_RS"task.TaskDto"TaskConsts=_RM"task.TaskConsts"taskList=nil function
ctor(a)super.ctor(a)a.taskList={}end function methodName(a)return g.netConst.CS_TASK_LIST end function parseData(a,b)a.
taskList={}if b==nil then return end a:taskUpdate(b)end function taskUpdate(a,b)if type(b)~="table"then return end for c
,d in pairs(b)do local e=tonumber(c)local f=a.taskList[e]if f==nil then f=TaskDto:new(e,TaskDto.NROMAL_TASK)a.taskList[e
]=f end f:updateMainTaskStatusByServerObj(d)if f.status==TaskConsts.STATUS_COMPLETE then a:taskCompleted(e)end end end
function getCurTask(a)for b,c in pairs(a.taskList)do return c end if a._lastCompletedId then local d=TaskDto:new(a.
_lastCompletedId,TaskDto.NROMAL_TASK)local e=d.nextTaskId if e then d=TaskDto:new(e,TaskDto.NROMAL_TASK)d:
updateMainTaskStatusByServerObj({status=1})a.taskList[e]=d end end return nil end function getTaskById(a,b)return a.
taskList[b]end function taskCompleted(a,b)a._lastCompletedId=b a.taskList[b]=nil end _B(_M,"getOpenSwitchEnums",37)end)
_R("game/gamedata/TeamBattleCSData",function()return function(...)module(...,seeall("core.BindableData"),package.seeall)
AdRpNode=require("game.struct.redPoint.AdRpNode")TIME_BEFORE=0 TIME_START=1 TIME_SIGNUP=2 TIME_SIGNUP_END=3 TIME_SCORE=4
TIME_SCORE_END=5 TIME_PREPROMOTION=6 TIME_32TO16=7 TIME_16TO8=8 TIME_8TO4=9 TIME_4TO2=10 TIME_2TO1=11 TIME_PROMOTION_END
=12 TIME_END=13 PROMOTION_TIME=1 function ctor(self)self.isInit=false self.invitedTb={}end function initData(self)if g.
mainData.userdata.worldtrinity_close then self:setSignInNotice(false)self.invitedTb={}return end if self.isInit then
return end local teamBattleCSConfigRD=g.databaseManager.teamBattleCSConfigRD:getRowById(1)PROMOTION_TIME=
teamBattleCSConfigRD.promotion_time self.timeTb={}local t_timeStr t_timeStr=teamBattleCSConfigRD.exist_time[1]self.
timeTb[TIME_START]=g.timeUtil:getSecondByString(string.sub(t_timeStr[1],3,8)..g.timeUtil:expandTimeStr(t_timeStr[2]))
t_timeStr=teamBattleCSConfigRD.exist_time[2]self.timeTb[TIME_END]=g.timeUtil:getSecondByString(string.sub(t_timeStr[1],3
,8)..g.timeUtil:expandTimeStr(t_timeStr[2]))local lastTimeArr=teamBattleCSConfigRD.lastTimeArr local t_pre=string.sub(
teamBattleCSConfigRD.time_offset_standard,3,8)for i=1,8 do self.timeTb[i+1]=g.timeUtil:getSecondByString(t_pre..g.
timeUtil:expandTimeStr(lastTimeArr[i][3]))+lastTimeArr[i][2]*24*3600 end local time=self.timeTb[TIME_SIGNUP]table.
insert(self.timeTb,TIME_SIGNUP_END,time+teamBattleCSConfigRD.apply_last_time)local time=self.timeTb[TIME_SCORE]table.
insert(self.timeTb,TIME_SCORE_END,time+teamBattleCSConfigRD.score_last_time)local time=self.timeTb[TIME_32TO16]table.
insert(self.timeTb,TIME_PROMOTION_END,time+teamBattleCSConfigRD.promotion_last_time)self:refreshState()self.invitedTb={}
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_INVITED,function(ret)self:onInvited(ret)end)self.isInit=true end
function calculateState(self,time)local timeState=TIME_END for i=1,TIME_END do if time<self.timeTb[i]then timeState=i-1
break end end return timeState end function onInvited(self,data)if type(self.invitedTb)~="table"then self.invitedTb={}
end for k,v in ipairs(self.invitedTb)do if data.uid==v.uid and data.room_id==v.room_id then table.remove(self.invitedTb,
k)break end end table.insert(self.invitedTb,1,data)sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TEAMBATTLECS_INVITE})end function
clearInvitedTb(self)self.invitedTb={}sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TEAMBATTLECS_INVITE})end function
refreshState(self)self.timeState=self:calculateState(g.timeManager:getServerTime())if g.mainData.userdata:
checkIsFirstLogin()and self.timeState==TIME_SIGNUP then self:setSignInNotice(true)else self:setSignInNotice(false)end if
self.timeState<TIME_START or self.timeState>=TIME_END then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_TEAM_BATTLE_CS,isShow=false,isAct=true,isOpen=false})else sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TEAM_BATTLE_CS,isShow=false,isAct=true,isOpen=true})end local
now=g.timeManager:getServerTime()if self.timeState<TIME_END then self.stateTimer=g.timerManager:addTimer(self.timeTb[
self.timeState+1]-now,nil,function(...)self:refreshState()end,1,nil,self)end end function toString(self)return
"teamBattleCSData"end function methodName(self)return g.netConst.CS_TEAMBATTLE_CS_NOTICE_INFO end function parseData(
self,data)if type(data)~="table"then return end self.haveTeam=data.haveTeam end function getOpenSwitchEnums(self)return{
g.openSwitchConst.NODE_125}end function setSignInNotice(self,b)self.signInNotice=b sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TEAMBATTLECS_SIGNIN})end function getTeamBattleSignInNotice(
self)return self.signInNotice and(not self.haveTeam)end function getTeamBattleInviteNotice(self)if type(self.invitedTb)
=="table"and#self.invitedTb>0 then return true else return false end end function getRedPoint(self)if self.isok then
return self.redPoint.allRedP:getState()else return false end end function initRedPData(self)end end end,true)_R(
"game/gamedata/TopKingData",function(...)module(...,_SC"BindableData",_PS)TopKingConst=_RC"TopKingConst"_is_in_fight=nil
_lst_score=nil _score=nil _inner_rank=nil _cross_rank=nil _top_user=nil _match_red_arr=nil _point=nil _is_skip=nil _B(_M
,"ctor",223,"methodName",331)function methodArgs(a)return{1}end function fixedTimeRefreshData(a)a._reward_time=0 a.
_match_red_arr={}a:addMatchTimer()a:updateRedState()end function parseData(a,b)if b==nil then return end a._score=b.
score or 0 a._lst_score=a._score a._max_score=b.max_score or 0 a._reward_time=b.reward_time or 0 a._inner_rank=b.
inner_rank or 0 a._cross_rank=b.cross_rank or 0 a._point=b.point or 0 if tonumber(b.open_time)and tonumber(b.end_time)then a._srv_open_time=tonumber(b.open_time)a._srv_end_time=tonumber(b.end_time)end if b.is_skip and b.is_skip>0 then a._is_skip=true
end if b.ret=="ok"then a._is_in_fight=true g.mainData.topKingTaskData:taskUpdate(b.task_info)a:updateRedState()elseif b.
ret=="no"then a._is_in_fight=false end if not a:checkCurIsOpen()then a:addTimer()end a:addMatchTimer()a:push2FixedTimeRefreshData()end _B(_M,
"removeTimer",2561)function addTimer(a)a:removeTimer()local b=g.databaseManager.topkingConfigReader:getOpenTime()local c
=g.timeManager:getServerTime()if b>c then local d=function()a:removeTimer()g.mainData.topKingTaskData:resetData()end if
b-c<=12*3600 then a._cd_timer=g.timerManager:addTimer(b-c,nil,d,1)end end end function removeMatchTimer(a)if a.
_match_timer then g.timerManager:removeTimer(a._match_timer)a._match_timer=nil end end function addMatchTimer(a)a:
removeMatchTimer()if not a:checkCurIsOpen()then return end local b=g.databaseManager.topkingConfigReader:getMatchTime()
local c=g.timeManager:getServerTime()local d=nil local e=nil for f,h in pairs(b)do local i=h["start_time"]local j=h[
"end_time"]if i>c then d=i break elseif j>c then e=j break end end local k=function()a:removeMatchTimer()a:
addMatchTimer()a:updateRedState()sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_WANGZHEZHIDIANTIPS})end local l=0 if d and d>c then l=d-c elseif e and e>c then l=e-c end if l and l>0
then a._match_timer=g.timerManager:addTimer(l,nil,k,1)end end function setScore(a,b)a._lst_score=a._score a._score=b if
b then a._max_score=math.max(a._max_score,a._score)end end function getScore(a)return a._score or 0 end function
getLstScore(a)return a._lst_score or 0 end function getMaxScore(a)return a._max_score or 0 end function addPoint(a,b)if
not a._point then a._point=0 end a._point=a._point+(b or 0)a:updateRedState()end function delPoint(a,b)if not a._point
then a._point=0 end b=b or 0 local c=a._point-b a._point=math.max(0,c)a:updateRedState()end function getPoint(a)return a
._point or 0 end function setInnerRank(a,b)a._inner_rank=b end function getInnerRank(a)return a._inner_rank or 0 end
function setCrossRank(a,b)a._cross_rank=b end function getCrossRank(a)return a._cross_rank or 0 end function _getEffectiveWindow(a)local now=g.timeManager:getServerTime()if a._srv_open_time and a._srv_end_time and a._srv_end_time>a._srv_open_time then return a._srv_open_time,a._srv_end_time,true end local c=g.databaseManager.topkingConfigReader:getOpenTime()local d=g.databaseManager.topkingConfigReader:getEndTime()if c and d and d>c and now>d then local dur=math.max(86400,d-c)local wk=7*86400 local shift=math.floor((now-c)/wk)*wk c=c+shift d=c+dur if now>=d then c=now-3600 d=now+dur-3600 end return c,d,true end return c or 0,d or 0,false end function
checkCurIsOpen(a)local b=g.timeManager:getServerTime()local c,d=a:_getEffectiveWindow()if b>=c and b<d then return true end end function checkCurIsMatchTime(
a,b)if a._is_in_fight==false then return end if not a:checkCurIsOpen()then if b then g.alertSuspend:showAlert(lang(
"translate_987"))end return end local c=g.databaseManager.topkingConfigReader:getMatchTime()local d=nil local e=false
local f=g.timeManager:getServerTime()local winOpen,_,rolled=a:_getEffectiveWindow()for h,i in pairs(c or{})do local j=i["start_time"]local k=i["end_time"]if f>j and f<k
then e=true d=j break end end if not e and rolled then e=true d=winOpen end if not e then if b then g.alertSuspend:showAlert(lang("translate_988"))end end return e,d
end function checkCanGetReward(a,b)local c=a:checkCurIsOpen()if not c then if a._reward_time and a._reward_time<=0 then
return true else local d=g.timeUtil:checkTimeIsToday(a._reward_time)if d then if b then g.alertSuspend:showAlert(lang(
"activity_binding_reward"))end else return true end end else if b then g.alertSuspend:showAlert(lang("translate_989"))
end end end function checkShowMatchRed(a)if not a._match_red_arr then a._match_red_arr={}end local b,c=a:
checkCurIsMatchTime()if b then return not a._match_red_arr[c]end end function setMatchRedState(a,b)if not a.
_match_red_arr then a._match_red_arr={}end local c,d=a:checkCurIsMatchTime()if c then a._match_red_arr[d]=b end
sendNotification(g.noteConst.NOTE_TOPKING_MATCH_RED)a:updateRedState()end function checkShowServerRed(a)if a:
checkCurIsOpen()then local b=a:getPoint()if b and b>0 then return true end end end function getIsShowTopKing(a)return a.
_is_in_fight end function getIsShowAds(a)if not a._is_in_fight then return end if a:checkCurIsOpen()then if a:getAdsTag(
)then a:setAdsTag(false)end return end if not a._cross_rank or a._cross_rank<=0 then return end if a:getAdsTag()then
return end local b=a:getImageHeadId()if b then return true end end function getUnlockHeadId(a)if not a._is_in_fight then
return end if a:checkCurIsOpen()then if a:getAdsTag()then a:setAdsTag(false)end return end if not a._cross_rank or a.
_cross_rank<=0 then return end return a:getImageHeadId()end function getImageHeadId(a)if not a._cross_rank then return
end local b=g.databaseManager.topkingZhanquRewardReader:getAllIds()local c=nil for d,e in ipairs(b)do local f=g.
databaseManager.topkingZhanquRewardReader:getRowById(e)local h=f["rank"]if a._cross_rank>=h[1]and a._cross_rank<=h[2]
then c=f["avatar_box_id"]return c end end end function getAdsTag(a)return g.mainData.configData:getConfig(
"topKing_ads_tag")end function setAdsTag(a,b)g.mainData.configData:setConfig("topKing_ads_tag",b)end function
getTipsTag(a)return g.mainData.configData:getConfig("topKing_tips_tag")end function setTipsTag(a,b)g.mainData.configData
:setConfig("topKing_tips_tag",b)end function setTopUserByData(a,b,c,d)if not a._top_user then a._top_user={}end if b and
c and d then local e={}for f,g in pairs(b)do if g["utid"]then local h={}h["dress_id"]=g["dress_id"]h["fight_force"]=g[
"fight_force"]h["quality"]=g["quality"]h["server_id"]=g["server_id"]h["uname"]=g["uname"]h["utid"]=g["utid"]h["score"]=g
["score"]e[f]=h end end if not a._top_user[c]then a._top_user[c]={}end a._top_user[c][d]=e end end function
setServerList(a,b)a._server_list=b end function getServerList(a)return a._server_list end function setIsSkip(a,b)a.
_is_skip=b end function getIsSkip(a)return a._is_skip end function getTopUserByTime(a,b,c)if a._top_user and a._top_user
[b]then return a._top_user[b][c]end end function getDailyReward(a)a._reward_time=g.timeManager:getServerTime()
sendNotification(g.noteConst.NOTE_TOPKING_GET_REWARD)a:updateRedState()end _B(_M,"updateRedState",532)function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_100}end end)_R("game/gamedata/TopKingReportData",function(...)module(
...,_SC"BindableData",_PS)TopKingReportDto=_RM"topKing.fight.TopKingReportDto"_all_report=nil _reset_time=10*60
_need_reset=nil _B(_M,"ctor",223,"methodName",2,"fixedTimeRefreshData",2)function parseData(a,b)if b==nil then return
end end function setReportDataByType(a,b,c)if not a._all_report then a._all_report={}end if not b or not c then return
end local d={}for e,f in ipairs(b)do local g=TopKingReportDto:new(f)table.insert(d,g)end a._all_report[c]=d a.
_need_reset=false if not a._left_cd_time or a._left_cd_time<=0 then a:addTimer()end end function getReportDataByType(a,b
)if a._all_report then return a._all_report[b]end end function getNeedReset(a)return a._need_reset end _B(_M,
"removeTimer",2561)function addTimer(a)a:removeTimer()a._left_cd_time=a._reset_time local b=function()a._left_cd_time=a.
_left_cd_time-1 end local c=function()a:removeTimer()a._need_reset=true end a._cd_timer=g.timerManager:addTimer(a.
_left_cd_time,nil,c,1)end function resetReportData(a)a._all_report={}end _B(_M,"getOpenSwitchEnums",37)end)_R("game/gamedata/TopKingServerData",function(...)module(...,_SC"BindableData",_PS)TopKingServerDto=_RM"topKing.server.TopKingServerDto"_server_list=nil function ctor(a)super.ctor(a)a._server_list={}end _B(_M,"methodName",2,"fixedTimeRefreshData",2)function
parseData(a,b)a._server_list={}if b==nil then return end a:setServerList(b)end function setServerList(a,b)b=b or{}a.
_server_list={}local c=g.databaseManager.topkingServerSkilldReader:getAllIds()for d,e in ipairs(c)do local f=
TopKingServerDto:new(e,b[tostring(e)])a._server_list[e]=f end end function getServerList(a)return a._server_list or{}end
function getServerById(a,b)return a._server_list[b]end function resetData(a)if a._server_list then for b,c in pairs(a.
_server_list)do c:resetServer()end end end _B(_M,"updateRedState",2,"getOpenSwitchEnums",37)end)_R(
"game/gamedata/TopKingTaskData",function(...)module(...,_SC"BindableData",_PS)TopKingTaskDto=_RM
"topKing.task.TopKingTaskDto"TopKingConst=_RC"TopKingConst"_task_list=nil _fight_num_change=nil _B(_M,"ctor",223,
"methodName",2)function fixedTimeRefreshData(a)a._today_atk_num=0 a._today_suc_num=0 if a._task_list then for b,c in
pairs(a._task_list)do if c["reset"]then c:resetTask()end end end a._fight_num_change=true end function parseData(a,b)a.
_task_list={}if b==nil then return end a:taskUpdate(b)end function taskUpdate(a,b)if b==nil then a._season_atk_num=0 a.
_today_atk_num=0 a._season_suc_num=0 a._today_suc_num=0 return end a._season_atk_num=b.atk_num or 0 a._today_atk_num=b.
atk_num_today or 0 a._season_suc_num=b.suc_num or 0 a._today_suc_num=b.suc_num_today or 0 local c=type(b.rewarded)==
"table"and b.rewarded or{}a._task_list={}local d=g.databaseManager.topkingTaskReader:getAllIds()for e,f in ipairs(d)do
local h=TopKingTaskDto:new(f)local i=nil if h["reset"]then i=c["daily"]else i=c["forever"]end if i and i[tostring(f)]
then h:updateStatus(TopKingConst.STATUS_COMPLETE)end a._task_list[f]=h end end function getTodayAtkNum(a)return a.
_today_atk_num end function getTodaySucNum(a)return a._today_suc_num end function getSeasonAtkNum(a)return a.
_season_atk_num end function getSeasonSucNum(a)return a._season_suc_num end function getTaskById(a,b)return a._task_list
[b]end function getAllTask(a)if not a._task_list then a._task_list={}local b=g.databaseManager.topkingTaskReader:
getAllIds()for c,d in ipairs(b)do local e=TopKingTaskDto:new(d)a._task_list[d]=e end end return a._task_list end
function taskCompleted(a,b)if a._task_list[b]then a._task_list[b]:updateStatus(TopKingConst.STATUS_COMPLETE)
sendNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE)a:updateRedState()end end function successMatched(a,b)a.
_today_atk_num=a._today_atk_num+1 a._season_atk_num=a._season_atk_num+1 if b then a._today_suc_num=a._today_atk_num+1 a.
_season_suc_num=a._season_suc_num+1 end a._fight_num_change=true a:updateRedState()end function checkHasTaskReward(a)if
a._task_list then for b,c in pairs(a._task_list)do if c.status~=TopKingConst.STATUS_COMPLETE then local d=c:
getCompleteNum()local e=c.target_num if d>=e then return true end end end end end function checkHasDailyTaskReward(a)if
a._task_list then for b,c in pairs(a._task_list)do if c.reset and c.status~=TopKingConst.STATUS_COMPLETE then local d=c:
getCompleteNum()local e=c.target_num if d>=e then return true end end end end end function checkHasSeasonTaskReward(a)if
a._task_list then for b,c in pairs(a._task_list)do if not c.reset and c.status~=TopKingConst.STATUS_COMPLETE then local
d=c:getCompleteNum()local e=c.target_num if d>=e then return true end end end end end function resetData(a)a.
_today_atk_num=0 a._today_suc_num=0 a._season_suc_num=0 a._season_atk_num=0 if a._task_list then for b,c in pairs(a.
_task_list)do c:resetTask()end end end _B(_M,"updateRedState",532,"getOpenSwitchEnums",37)end)_R(
"game/gamedata/TownData",function(...)module(...,_SC"BindableData",_PS)TownConst=_RC"TownConst"BaseTownDto=_RS
"town.BaseTownDto"MainBaseOtherInfoDto=_RS"town.MainBaseOtherInfoDto"WorkShopOtherInfoDto=_RS"town.WorkShopOtherInfoDto"
MarketOtherInfoDto=_RS"town.MarketOtherInfoDto"SmithyOtherInfoDto=_RS"town.SmithyOtherInfoDto"_funcInfo=nil
_buildingInfo=nil buildingQueueNum=nil maxBuildingQueueNum=nil _boughtQueueNum=nil buildingInfoStatus=nil funcInfoStatus
=nil function getBuildingQueueNum(a)return a.buildingQueueNum end function setBuildingQueueNum(a,b)a.buildingQueueNum=b
end function ctor(a)super.ctor(a)a.buildingQueueNum=0 a._boughtQueueNum=0 a.maxBuildingQueueNum=0 a:_initData()end
function _initData(a)a._funcInfo={}a._funcInfo[TownConst.FUNC_AFFAIR]={funcName=TownConst.FUNC_AFFAIR,isShowMark=false}a
._funcInfo[TownConst.FUNC_LEVY]={funcName=TownConst.FUNC_LEVY,isShowMark=false}a._funcInfo[TownConst.FUNC_PLUNDER_REPORT
]={funcName=TownConst.FUNC_PLUNDER_REPORT,isShowMark=false}a._funcInfo[TownConst.FUNC_PRODUCTION]={funcName=TownConst.
FUNC_PRODUCTION,isShowMark=false}a._funcInfo[TownConst.FUNC_PLUNDER]={funcName=TownConst.FUNC_PLUNDER,isShowMark=false}a
._funcInfo[TownConst.FUNC_TRAINING]={funcName=TownConst.FUNC_TRAINING,isShowMark=false}end function getFuncInfos(a)
return a._funcInfo end function getBuildingList(a)local b={}for c,d in pairs(a._buildingInfo)do table.insert(b,d)end
return b end function getFirstBuildingIDByType(a,b)local c=a._buildingInfo local d=0 for e,f in pairs(c)do if f.type==b
then if f.id<d then d=f.id end end end if d==0 then d=nil end return d end function getBuildingInfo(a,b,c)local d=
"%s~%d"d=a._buildingInfo[string.format(d,b,c)]if d==nil then Logger.showFatal("TownData.getBuildingInfo没有找到type:"..b..
", id"..c)end return d end function getWorkshopLevel(a,b)if b==nil then Logger.showFatal(
"TownData.getWorkshopLevel参数id为nil")end local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_WORKSHOP,b)return c:getLevel()
end function getMainbaseLevel(a)local b=a:getBuildingInfo(TownConst.BUILDING_TYPE_MAINBASE,1)return b:getLevel()end
function getHabitantAllLevelSum(a)local b=a:getCurIdsByBuildingType(TownConst.BUILDING_TYPE_INHABIT)local c=0 for d,e in
pairs(b)do c=c+a:getHabitantLevel(e)end return c end function getHabitantLevel(a,b)if b==nil then Logger.showFatal(
"TownData.getHabitantLevel参数id为nil")end local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_INHABIT,b)if c==nil then
return 0 end return c:getLevel()end function getMarketLevel(a,b)if b==nil then Logger.showFatal(
"TownData.getMarketLevel参数id为nil")end local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_MARKET,b)return c:getLevel()end
function getMarketGainPercent(a,b)if b==nil then Logger.showFatal("TownData.getMarketGainPercent参数id为nil")end local c=a:
getBuildingInfo(TownConst.BUILDING_TYPE_MARKET,b)local d=c.baseInfo local e=c.otherInfo local f=e.curGainNum local g=d:
caleMaxGainNum(a:getMarketLevel(b))return f/g*100 end function getMarketGainPercent2View(a,b)if b==nil then Logger.
showFatal("TownData.getMarketGainPercent2View参数id为nil")end local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_MARKET,b)
local d=c.otherInfo local e=a:getMarketGainPercent(b)local f=d.lastCanGainPercent if e~=0 and e<f then e=f end return e
end function getMarketLessTime2Gain(a,b)if b==nil then Logger.showFatal("TownData.getMarketLessTime2Gain参数id为nil")end
local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_MARKET,b)local d=c.baseInfo local e=c.otherInfo local f=e.curGainNum
local h=d:caleMaxGainNum(a:getMarketLevel(b))local i=d:getCanGainCopperPercent()local j=e.lastCanGainPercent local k=0
if j>=i then k=0 else local l=i*h/100-f k=math.floor(l/d:caleGainPerMin(a:getMarketLevel(b),a:getHabitantAllLevelSum()))
*60 local m=g.timeManager:getServerTime()-e.lastAccountTime m=math.fmod(m,60)m=60-m k=k+m end if k<0 then k=0 end return
k end function getMainBaseGainPercent(a,b)local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_MAINBASE,1)local d=c.
baseInfo local e=c.otherInfo local f=e.curGainNum local g=d:caleMaxGainNum(a:getMainbaseLevel())local h=f/g*100 return h
end function getMainBaseGainPercent2View(a)local b=a:getBuildingInfo(TownConst.BUILDING_TYPE_MAINBASE,1)local c=b.
otherInfo local d=a:getMainBaseGainPercent()local e=c.lastCanGainPercent if d~=0 and d<e then d=e end return d end
function getMainBaseLessTime2Gain(a)local b=a:getBuildingInfo(TownConst.BUILDING_TYPE_MAINBASE,1)local c=b.baseInfo
local d=b.otherInfo local e=d.curGainNum local f=c:caleMaxGainNum(a:getMainbaseLevel())local h=c:getCanGainStonePercent(
)local i=d.lastCanGainPercent local j=0 if i>=h then j=0 else local k=h*f/100-e j=math.floor(k/c:caleGainPerMin(a:
getMainbaseLevel(),a:getHabitantLevel()))*60 local l=g.timeManager:getServerTime()-d.lastAccountTime l=math.fmod(l,60)l=
60-l j=j+l end if j<0 then j=0 end return j end function getWorkshopGainNum(a,b)if b==nil then Logger.showFatal(
"TownData.getWorkshopGainNum参数id为nil")end local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_WORKSHOP,b)local d=c.
otherInfo return d.curGainNum end function getWorkshopGainNum2View(a,b)if b==nil then Logger.showFatal(
"TownData.getWorkshopGainNum2View参数id为nil")end local c=a:getBuildingInfo(TownConst.BUILDING_TYPE_WORKSHOP,b)local d=c.
otherInfo local e=a:getWorkshopGainNum(b)local f=d.lastCanGainNum if e~=0 and e<f then e=f end return e end function
getWorkshopLessTime2Gain(a,b)if b==nil then Logger.showFatal("TownData.getWorkshopLessTime2Gain参数id为nil")end local c=a:
getBuildingInfo(TownConst.BUILDING_TYPE_WORKSHOP,b)local d=c.baseInfo local e=c.otherInfo local f=e.curGainNum local h=a
:getWorkshopLevel(b)local i=d:getMaxGainNum(h)local j=d:getCanGainItemNum(h)local k=e.lastCanGainNum local l=0 if k>=j
then l=0 else local m=e:getProduceHandiDto():caleProduceTime(h)local n=j-f l=n*m local o=g.timeManager:getServerTime()-e
.lastAccountTime o=math.fmod(o,m)o=m-o l=l+o end if l<0 then l=0 end return l end function funcInfoChange(a,b)if b==nil
or b.funcName==nil then Logger.showFatal("funcInfoChange附带的参数data不对")return end a._funcInfo[b.funcName]=b
sendNotification(g.noteConst.TOWN_FUNC_INFO_CHANGE,b)end function buildingInfoChange(a,b)if b==nil or b.type==nil then
Logger.showFatal("buildingInfoChange附带的参数data不对")return end local c="%s~%d"local d=b.type local e=b.id or 1 local f=nil
f=a._buildingInfo[string.format(c,d,e)]if f==nil then return end f:setLevel(b.level,b.lastUpTime)a.buildingInfoStatus=a.
buildingInfoStatus or 0 a.buildingInfoStatus=a.buildingInfoStatus+1 end function methodName(a)return g.netConst.
CS_TOWN_LIST end function getCurIdsByBuildingType(a,b)local c=a._buildingInfo local d={}for e,f in pairs(c)do if f.type
==b then d[#d+1]=f.id end end return d end function getCurrentNumByBuildingType(a,b)local c=a._buildingInfo local d=0
for e,f in pairs(c)do if f.type==b then d=d+1 end end return d end function parseData(a,b)if type(b)~="table"then return
end local c=tonumber(g.databaseManager.castleReader:getQueueBaseNum())or 1 local d=(type(b.queue)=="table"and tonumber(b
.queue.num))or tonumber(b["build_num"])or c a._boughtQueueNum=math.max(0,d-c)a.buildingQueueNum=d a.maxBuildingQueueNum=
d a.townStoneNum=0 a._buildingInfo=a:groupBuildingInfo(type(b["building"])=="table"and b["building"]or{},g.mainData.
userdata.uid)a:reCaleBuildingQueueNumAndTime()end function removeBuildingDto(a,b)local c="%s~%d"a._buildingInfo[string.
format(c,b.type,b.id)]=nil end function addBuildingDto(a,b)local c="%s~%d"a._buildingInfo[string.format(c,b.type,b.id)]=
b b.uid=g.mainData.userdata.uid b.buildTime=g.timeManager:getServerTime()local d=g.timeManager:getServerTime()+b.
upgradeInfo.needTimeSecond b:setLevel(1,nil,d)a:reCaleBuildingQueueNumAndTime()end function groupBuildingInfo(a,b,c)
local d={}local e,f=nil,nil local h="%s~%d"local i=nil for j,k in pairs(b)do e=TownConst.BUILD_TYPE_FID_MAP[k.type]f=k.
building_id i=a:createBaseTownDto(e,f)i:setLevel(k["level"],nil,k["lvup_cd"])d[string.format(h,e,f)]=i i.uid=c i.
buildTime=k["build_time"]if c==g.mainData.userdata.uid then local l,m=1,1 local n=k["va_castle"]["pos"]if n then l=n[1]m
=n[2]else l=i.uiInfo.initGridPos[1]m=i.uiInfo.initGridPos[2]end g.mainData.cityData:addFixedList(k.type*TownConst.
FID_BASE+f,l,m,i.uiInfo.gridNum_x,i.uiInfo.gridNum_y)end end return d end function createBaseTownDto(a,b,c)local d=nil
local e="%s~%d"d=BaseTownDto:new(b,c)d:setLevel(0)if b==TownConst.BUILDING_TYPE_MAINBASE then d.otherInfo=
MainBaseOtherInfoDto:new()d.otherInfo.lastAccountTime=0 elseif b==TownConst.BUILDING_TYPE_WORKSHOP then d.otherInfo=
WorkShopOtherInfoDto:new()elseif b==TownConst.BUILDING_TYPE_SMITHY then d.otherInfo=SmithyOtherInfoDto:new()elseif b==
TownConst.BUILDING_TYPE_MARKET then d.otherInfo=MarketOtherInfoDto:new()end return d end function methodArgs(a)return{0}
end function setAffairLessNum(a,b)local c=g.mainData.townData:getBuildingInfo(TownConst.BUILDING_TYPE_MAINBASE,1)local d
=c.otherInfo local e=c.baseInfo d.lessAffairNum=b if b>=e.affairMaxNum then a:_clearAffairNumTimer()d.lastAffairTime=0
else if d.lastAffairTime==0 then d.lastAffairTime=g.timeManager:getServerTime()end end end function
_clearAffairNumTimer(a)if a._affairTimer~=-1 then g.timerManager:removeTimer(a._affairTimer)a._affairTimer=-1 end end
function getHandiworkInfoById(a,b,c)local d=a._handiworkInfo[c][b]if d==nil then d=a:_createProduceItem(b)a.
_handiworkInfo[c][b]=d end return d end _B(_M,"addHandiworkLessNum",103)function delHandiworkLessNum(a,b,c)local d=a:
getHandiworkInfoById(b)if d.lessNum<c then Logger.showFatal(string.format("删减工艺品剩余数量出错了，剩余数量是%d，要删除的数量是%d",d.lessNum,c))
end d.lessNum=d.lessNum-c end function getWorkShopOtherInfo(a,b)if b==nil then Logger.showFatal(
"TownData.getWorkShopOtherInfo参数id为nil")end return a:getBuildingInfo(TownConst.BUILDING_TYPE_WORKSHOP,b).otherInfo end
function setHandiworkLastProduceTime(a,b,c)local d=a:getWorkShopOtherInfo(b)d.lastFreeProduceTime=c end function
getHandiworkLastProduceTime(a,b)local c=a:getWorkShopOtherInfo(b)return c.lastFreeProduceTime end function addForceNum(a
,b,c)b=b or 1 local d=a:getWorkShopOtherInfo(c)d.forceProduceNum=d.forceProduceNum+b end function
getWrokShopForceProduceNum(a,b)local c=a:getWorkShopOtherInfo(b)return c.forceProduceNum end function setProduceItems(a,
b,c)a._handiworkInfo=a._handiworkInfo or{}a._handiworkInfo[c]=b end function _createProduceItem(a,b)local c={}c["id"]=b
c["lessNum"]=0 c["forceNum"]=0 c["dayStart"]=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())+g.config.
startSecondPerDay c["last_produce_time"]=0 return c end function buyBuildingQueueNum(a)local b=a:getBuildingQueueNum()
local c=g.databaseManager.vipReader:getBuildingQueueMaxNum(g.mainData.userdata.vip)if b>=c then g.alertSuspend:
showAlert(lang("translate_50"))return end local d=g.databaseManager.castleReader:getBuyQueueNumPriceByAlreadyCount(a.
_boughtQueueNum)local function e(b)if b then g.network:sendMsg(g.netConst.CS_TOWN_BUILDING_BUY_QUEUE,function(b)if b[
"ret"]=="ok"then a._boughtQueueNum=a._boughtQueueNum+1 a.maxBuildingQueueNum=a.maxBuildingQueueNum+1 a.buildingQueueNum=
a.buildingQueueNum+1 g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)g.tipsManager:showTextTips(lang("translate_51"))
end end,{})end end if d>0 then g.alertManager:showAlert(g.alertConst.ALERT_TYPE_QUERY,d,g.priceTypeConst.GOLD,lang(
"translate_52"),e)else e(true)end end function reCaleBuildingQueueNumAndTime(a)a:_clearBuildingQueueNumResetTimer()local
b=0 local c=g.timeManager:getServerTime()local d=0 for e,f in pairs(a._buildingInfo)do if f.nextCanUpgradeTime then
local h=f.nextCanUpgradeTime-c if h>=1 then if d>h or d==0 then d=h end b=b+1 end end end if d>0 then a.
_buildingQueueNumResetTimer=g.timerManager:addTimer(d,nil,a.reCaleBuildingQueueNumAndTime,1,nil,a)end print(a.
maxBuildingQueueNum,b)a:setBuildingQueueNum(a.maxBuildingQueueNum-b)end _buildingQueueNumResetTimer=nil function
_clearBuildingQueueNumResetTimer(a)if a._buildingQueueNumResetTimer~=nil then g.timerManager:removeTimer(a.
_buildingQueueNumResetTimer)end a._buildingQueueNumResetTimer=nil end end)_R("game/gamedata/TradeData",function(...)
module(...,_SC"BindableData",_PS)function toString(a)return"tradeata"end function methodName(a)return g.netConst.
CS_BUSINESS_GET_BASE_DATA end function parseData(a,b)a._configData=a._configData or g.databaseManager.
tradeBusinessReader:getRowById(1)a._tradeLevelLimit=g.databaseManager.currentConfigReader:getRowById(1).
current_version_business_lv_limit or 10 a.tradeExpTb=g.databaseManager.levelUpExpReader:getRowById(g.databaseManager.
tradeBusinessReader:getRowById(1).exp_id)a._mainData=b a._tradeLevel=a:getNowLevel(a._mainData.trade_exp)print(a.
_tradeLevel)end function getNowLevel(a,b,c)if c==nil then c=1 end local d=nil for e=(c+1),a._tradeLevelLimit do if b<a.
tradeExpTb["exp_"..(e-1)]then d=e-1 break end end if not d then d=a._tradeLevelLimit end return d end function
refreshTradeLevel(a)a._tradeLevel=a:getNowLevel(a._mainData.trade_exp,a._tradeLevel)end function getTradeLevel(a)return
a._tradeLevel end function getTradeTimes(a)return a:getTradeLimit()+a._mainData.business_add_times-a._mainData.
business_count end function getTradeLimit(a)return a._configData.merchant_limit+g.databaseManager.postReader:
getTradeLimitByPost(g.mainData.userdata.post)end function getRobTimes(a)return a:getRobLimit()+a._mainData.rob_add_times
-a._mainData.rob_count end function getRobLimit(a)return a._configData.free_grab_limit+g.databaseManager.postReader:
getGrabLimitByPost(g.mainData.userdata.post)end end)_R("game/gamedata/TrialRoadData",function(...)module(...,_SC
"BindableData",_PS)TrialRoadHeroDto=_RS"trialRoad.TrialRoadHeroDto"TrialRoadMapPosDto=_RS"trialRoad.TrialRoadMapPosDto"
TrialRoadTaskDto=_RS"trialRoad.TrialRoadTaskDto"TrialRoadListener=_RM"trialRoad.util.TrialRoadListener"TrialRoadRankDto=
_RS"trialRoad.TrialRoadRankDto"score=nil lastScore=nil fightTime=nil hp=nil usedFreshNum=nil buyFreshNum=nil freshTime=
nil totalDrinkBackNum=nil usedDrinkBackNum=nil buyDrinkBackTimes=nil begainTime=nil roadMap=nil taskDataMap=nil function
methodName(a)return g.netConst.CS_TRIALROAD_GETINFO end function toString(a)return"TrialRoadData"end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_146}end function isFunctionOpen(a)if g.mainData.userdata.
trialRoad_close then return false end local b=g.timeManager:getServerTime()local c=g.databaseManager.
trialRoadConfigReader:getDbByKey("time_offset_standard")c=g.timeUtil:getSecondByString2(c)if b<=c then a:
_addFirstOpenTrigerTimer()return false end return true end function _checkIsCanCsGetInfo(a)if g.mainData.userdata.
trialRoad_close then return false end local b=g.timeManager:getServerTime()local c=g.databaseManager.
trialRoadConfigReader:getDbByKey("time_offset_standard")c=g.timeUtil:getSecondByString2(c)if b<=c then return false end
return true end function ctor(a)super.ctor(a)a.score=0 a.lastScore=0 a.usedFreshNum=0 a.totalDrinkBackNum=0 a.
usedDrinkBackNum=0 a.fightNum=0 a.fightSuccessNum=0 a.roadMap={}a.isAutoFight=false regNotification(g.noteConst.
OPENSWITCH_OPEN_NOTE,a._switchNodeOpen,a)end function _switchNodeOpen(a,b)local c=b.data for d,e in pairs(c)do if e==g.
openSwitchConst.NODE_146 then a:initdata()break end end end function parseData(a,b)if type(b)~="table"or b.errCode~="ok"
then if b.errCode=="not_open"then a:isFunctionOpen()end return end a.begainTime=b.begin_time a.score=b.score or 0 a.
lastScore=b.last_score or 0 a.hp=b.hp or 0 a.fightTime=b.attack_time or 0 a.freshTime=b.refresh_enemy_time or 0 a.
usedFreshNum=b.refresh_free_num a.totalDrinkBackNum=g.databaseManager.trialRoadConfigReader:getDbByKey("reset_free")a.
usedDrinkBackNum=b.repel_free_num+b.repel_pay_num a:freshEnemy(b.va_map)g.mainData.trialRoadData:freshTaskData(b.va_task
)TrialRoadListener:ins():openDanChangeListener()g.trialRoadRedTree:dataReady()a:_addRestAndGoingChangeTimer()if not a.
_oneTag then a._oneTag=true a:push2FixedTimeRefreshNoDelay()end end function fixedTimeRefreshNoDelay(a)Logger.showTrace(
"=================跨天刷新--------------")a.isAutoFight=false sendNotification(g.noteConst.NOE_TRIALROAD_DAYO)end function
freshEnemy(a,b)a.roadMap={}for c,d in pairs(b)do local e=tonumber(c)if a.roadMap[e]==nil then a.roadMap[e]={}end for f,g
in pairs(d)do if next(g)then local h=tonumber(f)local i=TrialRoadMapPosDto:new()i:setInfo(e,h,g)a.roadMap[e][h]=i end
end end end function csGetInfo(a,b)g.network:sendMsg(g.netConst.CS_TRIALROAD_GETINFO,function(c,d)a:parseData(c)if b
then b()end end,{})end function _addFirstOpenTrigerTimer(a)local b=g.timeManager:getServerTime()local c=g.
databaseManager.trialRoadConfigReader:getDbByKey("time_offset_standard")c=g.timeUtil:getSecondByString2(c)local d=c-b a:
_addTrigerTimerByLeastTime(d,function()a:csGetInfo()end)end function _addRestAndGoingChangeTimer(a)local b=g.timeManager
:getServerTime()local c=0 local d=a:getFinishTime()if b>=d then c=a:getRestFnishTime()-b else c=d-b end a:
_removeTrigerTimer()math.randomseed(os.clock())local e=math.random(1,20)a:_addTrigerTimerByLeastTime(c+3+e,function()a:
csGetInfo()end)end function _addTrigerTimerByLeastTime(a,b,c)if a._trigerTimer then return end if b>0 then local d=
function()a:_removeTrigerTimer()if c then c()end end a._trigerTimer=g.timerManager:addTimer(b,nil,d,1,nil,nil,0)end end
function _removeTrigerTimer(a)Logger.showTrace("==================这里 有点让人头痛")if a._trigerTimer then g.timerManager:
removeTimer(a._trigerTimer)a._trigerTimer=nil end end function attackBackFreshEnemy(a,b)if b.result==0 then a:
tagPlayStateMoveForOneDis()end local c=b.addFirst local d=b.va_map_arr[1]local e=b.va_map_arr[2]for f,g in pairs(d)do
for h,i in pairs(g)do if next(i)then if c==0 then a:_checkMoveAndFreshEnemy(i,tonumber(f),tonumber(h))elseif c==1 then a
:_checkAddAndFreshEnemy(i,tonumber(f),tonumber(h))end end end end for j,k in pairs(e)do for l,m in pairs(k)do if next(m)
then if c==0 then a:_checkAddAndFreshEnemy(m,tonumber(j),tonumber(l))elseif c==1 then a:_checkMoveAndFreshEnemy(m,
tonumber(j),tonumber(l))end end end end local n=a.roadMap a:freshEnemy(e)end function _checkMoveAndFreshEnemy(a,b,c,d)
for e,f in pairs(a.roadMap)do for h,i in pairs(f)do local j=i.heroDto or i.extraHeroDto if j.pid==b.pid and j.serverId==
b.server_id then j:setData(b)if j.road~=c or j.position~=d then i:setPlayMovePos(c,d)if i.playState==g.trialRoadConst.
TRIALROAD_ENEMY_STATE_NORMAL then i.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE elseif i.playState==g.
trialRoadConst.TRIALROAD_ENEMY_STATE_ADD then i.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_ADDMOVE end end end end
end end function _checkAddAndFreshEnemy(a,b,c,d)local e=true for f,h in pairs(a.roadMap)do for i,j in pairs(h)do local k
=j.heroDto if k then if k.pid==b.pid and k.serverId==b.server_id then e=false break end end end end if e==true then
local l=nil if a.roadMap[c]then l=a.roadMap[c][d]else a.roadMap[c]={}end if l==nil then l=TrialRoadMapPosDto:new()a.
roadMap[c][d]=l l.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_ADD l:setPosInfo(c,d)else if l.playState==g.
trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE then l.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE_ADD else Logger.
showTrace("===========如果走到这里 数据应该出问题了！！！！")end end l:setExtraHeroDto(b)end end function removePosDtoBypos(a,b,c)if a.
roadMap[b]then a.roadMap[b][c]=nil end end function cleanMapPosDtoState(a)local b=a.roadMap a.roadMap={}for c,d in
pairs(b)do for e,f in pairs(d)do if f:resetPlayState()then local g=f.road local h=f.pos if a.roadMap[g]==nil then a.
roadMap[g]={}end a.roadMap[g][h]=f else end end end end function tagPlayStateMoveForOneDis(a)for b,c in pairs(a.roadMap)
do for d,e in pairs(c)do if e.pos==1 then e:setPlayMovePos(0,0)e.playState=g.trialRoadConst.
TRIALROAD_ENEMY_STATE_MOVEDEAD end end end end function trialRoadIsOpen(a,b)if g.mainData.userdata.trialRoad_close then
if b then g.alertSuspend:showAlert(lang("translate_925"))end return false end if b==nil then b=false end if not g.
mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_81,b)then return false end local c=g.timeManager:
getServerTime()local d=g.databaseManager.trialRoadConfigReader:getDbByKey("time_offset_standard")d=g.timeUtil:
getSecondByString2(d)if c<=d then if b then g.alertSuspend:showAlert(lang("translate_925"))end return false end return
true end function getTrialRoadState(a)if a.begainTime==nil then return false end local b=g.timeManager:getServerTime()if
b+3>=a.begainTime+g.databaseManager.trialRoadConfigReader:getDbByKey("continue_time")then return g.trialRoadConst.
TRIALROAD_REST end return g.trialRoadConst.TRIALROAD_GOING end function getFinishTime(a)return a.begainTime+g.
databaseManager.trialRoadConfigReader:getDbByKey("continue_time")end function getRestFnishTime(a)return a.begainTime+g.
databaseManager.trialRoadConfigReader:getDbByKey("continue_time")+g.databaseManager.trialRoadConfigReader:getDbByKey(
"activity_interval")end _B(_M,"getPointCount",95)function alertScore(a,b)local c=a.score+b if c<0 then a.score=0 else a.
score=c end end function getTotalFreshNum(a)return g.databaseManager.vipReader:getTrialRoadFreshTims(g.mainData.userdata
.vip)end function getUsedFreshNum(a)return a.usedFreshNum end function freshSuccess(a)a.usedFreshNum=a.usedFreshNum+1
end function getFreeFreshTimes(a)return g.databaseManager.trialRoadConfigReader:getDbByKey("refresh_free")end function
getLeastFreshTime(a)return a.freshTime end function getTotalDrinkBackNum(a)return a.totalDrinkBackNum end function
getUsedDrinkBackNum(a)return a.usedDrinkBackNum end function getFreeDrinkBackTimes(a)return g.databaseManager.
trialRoadConfigReader:getDbByKey("reset_free")end function drinkBackSuccess(a)a.usedDrinkBackNum=a.usedDrinkBackNum+1
end function getRoadMap(a)return a.roadMap end function getPlayerHeroDto(a)if a._playerHeroDto then return a.
_playerHeroDto end a._playerHeroDto=TrialRoadHeroDto:new()local b={utid=g.mainData.userdata.utid,dress_id=g.mainData.
userdata.dress_id,uname=g.mainData.userdata.uname,level=g.mainData.userdata.level,quality=g.mainData.userdata.quality,
fight_force=g.mainData.userdata.fc,server_id=g.mainData.userdata.server_id,avatar_id=g.mainData.userdata.avatar_id,pid=g
.mainData.userdata.pid,score=a.score}a._playerHeroDto:setData(b)return a._playerHeroDto end function getCurDanRecord(a)
return g.databaseManager.trialRoadIntegralReader:getRowByIntegral(a.score)end function getSeasonDanChangeData(a)local b=
{beforeScore=a.lastScore,beforeRecord=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(a.lastScore),afterScore
=a.score,afterRecord=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(a.score)}if b.beforeRecord.id~=b.
afterRecord.id then return b end return nil end function freshTaskData(a,b)local c=g.databaseManager.trialRoadTaskReader
:getAllIds()a.taskDataMap={}for d,e in pairs(c)do local f=TrialRoadTaskDto:new()f:initData(e)a.taskDataMap[e]=f end a:
freshTaskTypeProgress(b.typeData)for h,i in pairs(b.rewardData)do local j=a.taskDataMap[i]j:setGetReward(true)end end
function freshTaskTypeProgress(a,b)a._taskTypeData={}for c,d in pairs(g.trialRoadConst.TRIALROAD_TASK_TYPES)do local e={
num=0}a._taskTypeData[d]=e end local f=b or{}for h,i in pairs(f)do local j=a._taskTypeData[tonumber(h)]j.num=i.num end
end function getTaskProDataByType(a,b)return a._taskTypeData[b]end function getTaskData(a)return a.taskDataMap end
function getRewardOfLocal(a)if a._localRewardTb then return a._localRewardTb end a._localRewardTb={}local b=g.
databaseManager.trialRoadRewardBenfuReader:getAllIds()for c,d in pairs(b)do local e={}e.record=g.databaseManager.
trialRoadRewardBenfuReader:getRowById(c)table.insert(a._localRewardTb,e)end return a._localRewardTb end function
getRewardOfFight(a)if a._fightRewardTb then return a._fightRewardTb end a._fightRewardTb={}local b=g.databaseManager.
trialRoadRewardZhanquReader:getAllIds()for c,d in pairs(b)do local e={}e.record=g.databaseManager.
trialRoadRewardZhanquReader:getRowById(c)table.insert(a._fightRewardTb,e)end return a._fightRewardTb end function
freshRankData(a,b)a.myRank=b.myRank or 1 a._rankDatas={}local c=b.list or{}for d,e in pairs(c)do local f=
TrialRoadRankDto:new()f:setData(e)a._rankDatas[f.rank]=f end end function getRankData(a)return a._rankDatas end function
freshMapAfterFight(a,b,c)local d=b.va_map_arr[2]for e,f in pairs(a.roadMap)do for h,i in pairs(f)do local j=i local k,l,
m=a:_isHasInNewMap(j,d)if not k then if c and c.pid==j.pid and c.serverId==j.serverId then i.playState=g.trialRoadConst.
TRIALROAD_ENEMY_STATE_DEAD else i.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVEDEAD i:setPlayMovePos(0,0)end
else if e~=l or h~=m then i.playState=g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE i:setPlayMovePos(l,m)else i.playState=
g.trialRoadConst.TRIALROAD_ENEMY_STATE_NORMAL end end end end for n,o in pairs(d)do for p,q in pairs(o)do local r,s,t=a:
_isHasInOldMap(q.pid,q.serverId)if not r then local u=nil local v=TrialRoadMapPosDto:new()v:setExtraHeroDto(q)if a.
roadMap[n]==nil then a.roadMap[n]={}end if g.trialRoadConst.isMaxDistanceByRoadPos(n,p)then v.playState=g.trialRoadConst
.TRIALROAD_ENEMY_STATE_ADD a.roadMap[n][p]=v v:setPosInfo(n,p)else v.playState=g.trialRoadConst.
TRIALROAD_ENEMY_STATE_ADDMOVE local w=g.trialRoadConst.getMaxPosByRoad(n)a.roadMap[n][w]=v v:setPosInfo(n,w)v:
setPlayMovePos(n,p)end end end end end function _isHasInNewMap(a,b,c)for d,e in pairs(c)do for f,g in pairs(e)do if b.
pid==g.pid and b.serverId==g.serverId then return true,tonumber(d),tonumber(f)end end end return false end function
_isHasInOldMap(a,b,c)for d,e in pairs(a.roadMap)do for f,g in pairs(e)do local h=g.heroDto if h and b==h.pid and c==h.
serverId then return true,road,f end end end return false end end)_R("game/gamedata/TwinsBattleData",function(...)
module(...,_SC"BindableData",_PS)AdRpNode=_RS"redPoint.AdRpNode"proxyListener=nil function ctor(a)a.bHaveTeam=false a.invitedTb={}a.OPEN_TIME={}a.ITEM_EXCHANGE={}a.taskData={}a.LAYER_MAX=0 a.BEFORE_LAYER=2 end function toString(a)return"twinsBattleData"end function methodName(a)return g.netConst.
CS_TWINSBATTLE_GET_BASEINFO end function parseData(a,b)if type(b)~="table"then return end a.isOpen=b.is_open local c=g.
databaseManager and(g.databaseManager.twinsBattleCopyRD or g.databaseManager.twinsBattleCopyReader)or nil local d=g.
databaseManager and(g.databaseManager.twinsBattleConfigRD or g.databaseManager.twinsBattleConfigReader)or nil if not c
or not d then return end local e=c:getAllIds()a.LAYER_MAX=#e a.BEFORE_LAYER=2 a.bHaveTeam=b.bHaveTeam local f=d:
getRowById(1)if not f then return end a.ITEM_EXCHANGE={}for h,i in ipairs(type(f.item_data)=="table"and f.item_data or{}
)do if type(i)=="table"and i[2]~=nil then a.ITEM_EXCHANGE[i[2]]=h end end a.OPEN_TIME={}if type(f.start_end_time)==
"table"and f.start_end_time[1]and f.start_end_time[2]then for j=f.start_end_time[1],f.start_end_time[2]do a.OPEN_TIME[j%
7+1]=true end end a.taskData={}local k=g.databaseManager and(g.databaseManager.twinsBattleTaskRD or g.databaseManager.
twinsBattleTaskReader)or nil for l,m in ipairs(k and k:getAllIds()or{})do a.taskData[m]={id=m,progress=0,gotten=0,sData=
k:getRowById(m)}end if b.tasks then for n,o in pairs(b.tasks)do local p=tonumber(n)local q=a.taskData[p]q.progress=o.
progress q.gotten=o.gotten end end g.network:regPushCallback(g.netConst.SC_TWINSBATTLE_RECEIVE_INVITE,function(b)a:
onInvited(b)end)a:initRedPData()a:push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)for b,c in pairs(
a.taskData)do c.progress=0 c.gotten=0 end a:clearInvitedTb()a.bHaveTeam=false a.redPoint.teamRedP:refreshState()a.
redPoint.taskRedP:refreshState()if a.proxyListener then a.proxyListener:fixedTimeCallBack()end end function setHaveTeam(
a,b)a.bHaveTeam=b a.redPoint.teamRedP:refreshState()end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_128}
end function onInvited(a,b)for c,d in ipairs(a.invitedTb)do if b.uid==d.uid and b.tid==d.tid then table.remove(a.
invitedTb,c)break end end table.insert(a.invitedTb,1,b)sendNotification(g.noteConst.
NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_TWINS_BATTLE_INVITE})end function clearInvitedTb(a)a.invitedTb={}sendNotification(g.noteConst.
NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_TWINS_BATTLE_INVITE})end function getRedPoint(a)if a.redPoint then return a.redPoint.allRedP:getState()
else return false end end _B(_M,"getInviteNotice",1482)function initRedPData(a)a.redPoint={}local b=a.redPoint b.
teamRedP=AdRpNode:new()b.teamRedP:setLeafCheckCallback(function()return(a:checkWeekDay()and not a.bHaveTeam and a.isOpen
)end)b.taskRedP=AdRpNode:new()b.taskRedP:setLeafCheckCallback(function()local b=false for c,d in pairs(a.taskData)do
local e=d.progress local f=d.sData.num if d.gotten~=1 and e>=f then b=true break end end return b end)b.taskRedP:
setChangeCallback(function(a)sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_REDP)end)b.allRedP=AdRpNode:
new()b.allRedP:addChild(b.teamRedP)b.allRedP:addChild(b.taskRedP)b.allRedP:setChangeCallback(function(a)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_TWINSBATTLE})end)b.allRedP:getState()b.
teamRedP:refreshState()end function checkWeekDay(a)local b=g.timeManager:getServerTime()local c=g.timeUtil:
getDateByTime(b)if a.OPEN_TIME[c.wday]then return true else return false end end function getAllRewardDto(a)local b={}b.
ids={}b.rewards={}if a.taskData then for c,d in pairs(a.taskData)do if d.gotten~=1 then local e=d.progress local f=d.
sData.num if e>=f then table.insert(b.ids,d.id)for g,h in ipairs(d.sData.task_reward)do table.insert(b.rewards,h)end end
end end end return b end function tasksCompleted(a,b)for c,d in ipairs(b)do if a.taskData[d]then a.taskData[d].gotten=1
end end end end)_R("game/gamedata/UnifyWorldBaseData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.
info={}a.info_changed=false a.unify_world_end=false a.unify_world_not_open=false a:regPush()end function isFunctionOpen(
a)return a:unifyWorldIsOpen()end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_172}end function
methodName(a)return g.netConst.CS_UNIFY_WORLD_GET_BASE_INFO end function unifyWorldIsOpen(a)local b=a:getDbConfigData().
server_switch local c=a:getDbConfigData().server_id local d=false if b==1 then for e,f in ipairs(c)do if tonumber(f)==
tonumber(g.mainData.userdata.server_id)then d=true end end end if b==0 then d=true end if d==false then return false end
if a.unify_world_not_open then return false end if a.unify_world_end then return false end local h=g.databaseManager.
openSwitchReader:getInfoById(g.openSwitchConst.NODE_172).require_lv if g.mainData.userdata.level<h then return false end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_172)then return false end if g.mainData.userdata.
unify_close then return false end return true end function parseData(a,b)if type(b)~="table"or b=="end"then a.
unify_world_end=true return end if b.ret=="not_open"then a.unify_world_not_open=true Logger.showWarning("一统天下未开启！")
return end if b=="end"then a.unify_world_end=true Logger.showWarning("一统天下未开启！")return end a:push2FixedTimeRefreshData()
if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return end a.info_changed=false a.info=b a.info.
flag_for_client=true a.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:
bindSetter("gold_recharge_accum_all",a._rechargeChange,a)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_UNIFY_WORLD,isOpen=true})end _B(_M,"_rechargeChange",1786,
"onRechargeAccum",2171)function fixedTimeRefreshData(a)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")
return end a:resetState()local b=a.info b.like_use_num=0 a:setInfo(b)a.info_changed=true end _B(_M,"getInfoChanged",87,
"getInfo",86,"setInfo",579,"regPush",2,"getDbCityData",6001,"getDbConfigData",3475)function getUnifyWorldMyCountryRank(a
)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return 999 end return a:getInfo().country_rank or 999 end
function getUnifyWorldMyScoreRank(a)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return 999 end return
a:getInfo().total_rank end function getUnifyWorldMyScore(a)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！"
)return 999 end return a:getInfo().total_score end _B(_M,"checkUnifyWorldRP",2262)end)_R("game/gamedata/UnifyWorldData",
function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.info={}a.info_changed=false a.unify_world_end=false a.
unify_world_not_open=false a.skip_fight_state=false a.unify_score_add_num_tab={}a.unify_power_add_num=0 a.unify_my_round
=0 a.buy_buff_record=nil a.buy_buff_record_list=nil a:regPush()end function isFunctionOpen(a)return a:unifyWorldIsOpen()
end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_172}end _B(_M,"methodName",332)function
unifyWorldCanLogin(a)if a.unify_world_not_open then return false end return true end function unifyWorldIsOpen(a)local b
=g.mainData.unifyWorldData:getDbConfigData().server_switch local c=g.mainData.unifyWorldData:getDbConfigData().server_id
local d=false if b==1 then for e,f in ipairs(c)do if tonumber(f)==tonumber(g.mainData.userdata.server_id)then d=true end
end end if b==0 then d=true end if d==false then return false end if a.unify_world_end then return false end local h=g.
databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_172).require_lv if g.mainData.userdata.level<h then
return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_172)then return false end if g.
mainData.userdata.unify_close then return false end return true end function parseData(a,b)if type(b)~="table"or b==
"end"then a.unify_world_end=true return end if b.ret=="not_open"then a.unify_world_not_open=true Logger.showWarning(
"一统天下未开启！")return end a.unify_world_not_open=false if b=="end"then a.unify_world_end=true Logger.showWarning("一统天下未开启！")
return end a.unify_world_end=false a:push2FixedTimeRefreshData()if not a:unifyWorldIsOpen()then Logger.showWarning(
"一统天下未开启！")return end a:handleData(b,true)a.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.
mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)if not hasNotification(g.noteConst.
NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_UNIFY_WORLD,isOpen=true})end function handleData(a,b,
c,d)a.info_changed=false a.unify_score_add_num_tab={}a.info=a:setMap(b)if c then a.unify_power_add_num=0 end if d and a:
isOccupying()then a.unify_power_add_num=0 end a.info.flag_for_client=true a:calculateScoreMap()end function setMap(a,b)
if type(b)~="table"then return{va_map={},va_safe_map={}}end local c={}for d,e in pairs(b)do if d~="va_map"and d~=
"va_safe_map"then c[d]=e end end c.va_map={}c.va_safe_map={}local f=type(b.va_map)=="table"and b.va_map or{}local g=
type(b.va_safe_map)=="table"and b.va_safe_map or{}for h,i in pairs(f)do c.va_map[h]=a:mapping(i)end for j,k in pairs(g)
do c.va_safe_map[j]=a:mapping(k)end return c end function mapping(a,b,c)local d={}for e,f in pairs(b)do local h=
tonumber(e)if c then h=h+1 end local i=g.unifyWorldConst.UNIFY_WORLD_CITY_MAPPING[h]d[i]=f end return d end _B(_M,
"_rechargeChange",1786,"onRechargeAccum",2171)function fixedTimeRefreshData(a)if not a:unifyWorldIsOpen()then Logger.
showWarning("一统天下未开启！")return end a:resetState()local b=a.info a:setInfo(b)a.info_changed=true end _B(_M,
"getInfoChanged",87,"getInfo",86,"setInfo",579)function regPush(a)g.network:ins():regPushCallback("re.unify.buy",
function(b)a:onUnifyWorldPurchase(b)end)g.network:ins():regPushCallback("re.unify.map",function(b)a:onMapChange(b)end)g.
network:ins():regPushCallback("re.unify.attack",function(b)a:onAttackChange(b)end)end function onMapChange(a,b)if not a:
unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return end local c=a.info c.country_battle_occupy_score_arr=b.
country_battle_occupy_score_arr c.country_total_score_arr=b.country_total_score_arr c.va_buff_score=b.va_buff_score c.
va_buff_attack=b.va_buff_attack c.va_map=b.va_map c.va_safe_map=b.va_safe_map a:setInfo(c)a:handleData(a.info,nil,true)
sendNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER)end function isOccupying(a)local b=g.mainData.userdata.pid
local c=g.mainData.userdata.server_id for d,e in pairs(a:getInfo().va_map)do if e.pid==b and e.serverId==c then return
true end end return false end function onAttackChange(a,b)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")
return end local c=a.info c.power=0 g.mainData.unifyWorldData.unify_power_add_num=0 sendNotification(g.unifyWorldConst.
UNIFY_WORLD_ATTACK_OTHER)local d=nil local e=nil local f=g.mainData.userdata.pid local h=g.mainData.userdata.server_id
for i,j in pairs(c.va_map)do if j.pid==f and j.serverId==h then e=i d=j break end end if not e then return end local k=
string.format("%s.s%s",b.name,b.server_id%10000)local l=g.moduleManager:getCurrentSceneName()if l==g.sceneNameConst.
unifyWorldMainScene or l==g.sceneNameConst.unifyWorldMapScene or l==g.sceneNameConst.unifyWorldMemberInfoScene then g.
moduleManager.open(g.panelNameConst.unifyWorldFailedPanel,{name=k})end local m=c.va_map[e]local n={}for o,p in pairs(m)
do n[o]=p end n.power=0 c.va_map[e]=n local q=g.mainData.unifyWorldData:getDbCityData()local r=a:getMyCityId()local s=0
if tonumber(b.atkCityId)and(tonumber(b.atkCityId)>0)then s=q[tonumber(b.atkCityId)].quality end local t=q[tonumber(r)].
quality if s>=t then c.va_map[e]={npc_id=1}else c.va_map[e]={avatar_id=b.avatar_id,country_id=b.country_id,dress_id=b.
dress_id,fight_force=b.fight_force,level=b.level,name=b.name,npc_id=0,occupy_time=b.time,pid=b.pid,power=b.power,
serverId=b.server_id,utid=b.utid,}end if s>=t then else c.va_map[e]={npc_id=1}end a:setInfo(c)sendNotification(g.
unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER)end function getOrderFightCost(a)local b=a:getPeriod()local c=g.mainData.
unifyWorldData:getDbConfigData()local d=c.order_normal local e=c.order_fight if b.period==g.unifyWorldConst.
UNIFY_WORLD_PERIOD_FIGHT then return e end return d end function getPeriod(a)local b=g.mainData.unifyWorldData:
getUnifyWorldOpenTime()local c=g.timeManager:getServerTime()local d=c-b local e=g.mainData.unifyWorldData:
getDbConfigData()local f=e.normal_time local h=e.fight_time local i=e.close_time local j=e.like_startime local k=e.
like_lasttime local l=e.during_next local m={}local n={}if not a:duringUnifyWorldActive()then local o=b+(a:
getUnifyWorldOpenCycle()-1)*l local p=o+k if c>=(o-1)and c<p then n.period=g.unifyWorldConst.UNIFY_WORLD_PERIOD_LIKE n.
left_time=p-c return n else n.period=g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED n.left_time=l-(d%l)return n end end
local q=a:getTimeByDbTime(string.format("%06d",j))local r=q+k if c>=(q-1)and c<r then n.period=g.unifyWorldConst.
UNIFY_WORLD_PERIOD_LIKE n.left_time=r-c return n end for s,t in ipairs(f)do local u=a:getTimeByDbTime(string.format(
"%06d",t[1]))local v=a:getTimeByDbTime(string.format("%06d",t[2]))m.start_time=u if c>=(u-1)and c<v then n.period=g.
unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL n.left_time=v-c end end for w,x in ipairs(h)do local y=a:getTimeByDbTime(
string.format("%06d",x[1]))local z=a:getTimeByDbTime(string.format("%06d",x[2]))m.end_time=z if c>=(y-1)and c<z then n.
period=g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT n.left_time=z-c end end if g.util:getTblLen(n)<=0 then n.period=g.
unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED if c<m.start_time then n.left_time=m.start_time-c end if c>m.end_time then n.
left_time=(m.end_time+l+1)-c end end local A=a:getTimeByDbTime(string.format("%06d",i))local B=A+e.close_duringtime if c
>=(A-1)and c<B then n.period=g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE n.left_time=B-c end return n end _B(_M,
"isNormalAndFightPeriod",4105)function isNormalAndFightAndStopPeriod(a)local b=a:getPeriod()if b.period==g.
unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED or b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL or b.period==g.
unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then return true end return false end function isFightDay(a)local b=g.mainData.
unifyWorldData:getUnifyWorldOpenTime()local c=g.timeUtil:getToday0AmTimeStamp(b)local d=g.timeManager:getServerTime()
local e=g.timeUtil:getToday0AmTimeStamp(d)local f=e-c local h=g.mainData.unifyWorldData:getDbConfigData()local i=h.
during_next if(f%i)~=0 then return false end local j=h.fight_time local k=nil for l,m in ipairs(j)do k=a:
getTimeByDbTime(string.format("%06d",m[2]))end if e<=d and d<k then return true end return false end function
duringUnifyWorldActive(a)local b=g.mainData.unifyWorldData:getUnifyWorldOpenTime()local c=g.timeUtil:
getToday0AmTimeStamp(b)local d=g.timeManager:getServerTime()local e=g.timeUtil:getToday0AmTimeStamp(d)local f=e-c local
h=g.mainData.unifyWorldData:getDbConfigData()local i=h.during_next if(f%i)==0 then return true end return false end
function getMyCityId(a)local b=g.mainData.userdata.pid local c=g.mainData.userdata.server_id for d,e in pairs(a:getInfo(
).va_map)do if e.pid==b and e.serverId==c then return d end end end function calculateSingleDataScore(a,b,c)local d=a:
getDbCityData()local e=d[b].city_score[1][1]local f=d[b].city_score[1][2]local g=c.occupy_time local h=now_time-g return
math.floor(h/e)*f end _B(_M,"getDbCityData",6001)function getDbWorlGroupData(a)if a.dbWorlGroupData then return a.
dbWorlGroupData end local b=g.databaseManager.unifyWorlGroupRewardReader local c=b:getAllIds()local d={}for e,f in
ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.dbWorlGroupData=d return d end function
getDbWorlPersonalRewardData(a)if a.dbWorlPersonalRewardData then return a.dbWorlPersonalRewardData end local b=g.
databaseManager.unifyWorlPersonalRewardReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:
getRowById(f)table.insert(d,h)end a.dbWorlPersonalRewardData=d return d end _B(_M,"getDbConfigData",3475,
"getUnifyWorldOpenTime",7784)function getUnifyWorldEndTime(a)local b=a:getUnifyWorldOpenCycle()return a:
getUnifyWorldOpenTime()+last_time*b end function getUnifyWorldOpenCycle(a)local b=a:getDbConfigData()local c=b[
"during_next"]local d=g.timeManager:getServerTime()local e=a:getUnifyWorldOpenTime()local f=d-e return math.ceil(f/c)end
function getUnifyWorldLeftTime(a)return a:getUnifyWorldEndTime()-g.timeManager:getServerTime()end _B(_M,
"getCloseEndTime",3927)function setUnifyWorldSkipFightTime(a,b,c)a.skip_fight_state=b if(c)then c()end end function
calculateScoreMap(a)local b=g.mainData.unifyWorldData:getDbConfigData()local c=b.safe_score[1][1]local d=b.safe_score[1]
[2]local e=b.score_fight local f=g.mainData.unifyWorldData:getDbCityData()local h=a:getInfo()if not h.
country_battle_occupy_score_arr then return a.unify_score_add_num_tab end local i={}for j,k in pairs(h.
country_battle_occupy_score_arr)do i[j]=k end local l=h.va_map or{}local m=h.va_safe_map or{}local n=g.timeManager:
getServerTime()local o=a:getNormalTimeEnd()local p=a:getFightTimeEnd()n=math.min(p,n)for q,r in pairs(l)do local s=
tonumber(q)if r.npc_id==0 then local t=f[s].city_score[1][1]local u=f[s].city_score[1][2]local v=r.country_id local w=r.
occupy_time local x=n-w local y=o-w local z=math.floor(x/t)local A=math.floor(y/t)local B=0 if w<=o then if n>o then B=
math.floor((o-w)/t)else B=math.floor((n-w)/t)end end local C=math.floor((n-w)/t)local D=C-B local E=B*u+D*u*(1+e/10000)i
[tostring(v)]=i[tostring(v)]+E end end for F,G in pairs(m)do if G.pid~=0 and G.serverId~=0 and G.npc_id==0 then local H=
G.country_id local I=G.occupy_time local J=n-I local K=math.floor(J/c)*d i[tostring(H)]=i[tostring(H)]+K end end for L,M
in pairs(i)do if(not a.unify_score_add_num_tab[L])or(a.unify_score_add_num_tab[L]<M)then a.unify_score_add_num_tab[L]=M
end end return a.unify_score_add_num_tab end function getFightTimeEnd(a)local b=g.mainData.unifyWorldData:
getDbConfigData()local c=b.fight_time for d,e in ipairs(c)do local f=a:getTimeByDbTime(string.format("%06d",e[2]))return
f end end function getNormalTimeEnd(a)local b=g.mainData.unifyWorldData:getDbConfigData()local c=b.normal_time for d,e
in ipairs(c)do local f=a:getTimeByDbTime(string.format("%06d",e[2]))return f end end _B(_M,"getTimeByDbTime",7175)
function onUnifyWorldPurchase(a,b)local c=function()if delay_timer then g.timerManager:removeTimer(delay_timer)end
delay_timer=nil if b.voucher then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil
,lang("ui_2568"),lang("friend_20"),true)return end if b.vipExp then g.mainData.userdata:addVipExp(b.vipExp)end if b.
reward then g.rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel
,b.reward)end if b.id=="1"then a:refreshGrainData()a:getInfo().unify_food=a:getInfo().unify_food+b.num sendNotification(
g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE)end if b.id=="2"then a:refreshOrderData()a:getInfo().unify_decree=a:getInfo()
.unify_decree+b.num sendNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE)end table.insert(g.mainData.
unifyWorldData.buy_buff_record.my,{pid=g.mainData.userdata.pid,server_id=g.mainData.userdata.server_id,time=g.
timeManager:getServerTime(),uname=g.mainData.userdata.uname,_type=b.id=="1"and"attack"or"attack_self",country_id=g.
mainData.unifyWorldData:getMyCountryId(),})g.alertSuspend:showAlert(str)local c=a:getBuyNumTab()local d={}for e,f in
pairs(c)do local h=f if tonumber(e)==tonumber(b.id)then h=h+1 end d[e]=h end info.va_buy=d info.flag_for_client=(not
info.flag_for_client)and true or false a:setInfo(info)sendNotification(g.unifyWorldConst.UNIFY_WORLD_REFRESH_BUY_TIMES)
end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function useVoucher(a,b)if not a:unifyWorldIsOpen()then Logger.
showWarning("一统天下未开启！")return false end g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_USE_VOUCHER,function(a,b)end,{b})end
function getGrainData(a)local b=a:getInfo().unify_food local c=g.mainData.unifyWorldData:getDbConfigData()local d=c.
grain_replay[1][1]local e=c.grain_replay[1][2]local f=a:getInfo().unify_food_time local h=g.timeManager:getServerTime()
local i=a:getFightTimeEnd()h=math.min(i,h)local j=h-f if b<c.grain then local k=e*math.floor(j/d)b=b+k b=math.min(b,c.
grain)end b=math.max(b,0)return{grain=b,left_time=d-(j%d)}end function getOrderData(a)local b=a:getInfo().unify_decree
local c=g.mainData.unifyWorldData:getDbConfigData()local d=c.order_replay[1][1]local e=c.order_replay[1][2]local f=a:
getInfo().unify_decree_time local h=g.timeManager:getServerTime()local i=a:getFightTimeEnd()h=math.min(i,h)local j=h-f
if b<c.order then local k=e*math.floor(j/d)b=b+k b=math.min(b,c.order)end b=math.max(b,0)return{order=b,left_time=d-(j%d
)}end function refreshGrainData(a)local b=g.mainData.unifyWorldData:getDbConfigData()local c=b.grain_replay[1][1]local d
=a:getGrainData()a:getInfo().unify_food=d.grain local e=g.timeManager:getServerTime()local f=a:getFightTimeEnd()e=math.
min(f,e)local h=e-a:getInfo().unify_food_time a:getInfo().unify_food_time=a:getInfo().unify_food_time+math.floor(h/c)*c
end function refreshOrderData(a)local b=g.mainData.unifyWorldData:getDbConfigData()local c=b.order_replay[1][1]local d=a
:getOrderData()a:getInfo().unify_decree=d.order local e=g.timeManager:getServerTime()local f=a:getFightTimeEnd()e=math.
min(f,e)local h=e-a:getInfo().unify_decree_time a:getInfo().unify_decree_time=a:getInfo().unify_decree_time+math.floor(h
/c)*c end function getUnifyWorldMyCountryRank(a)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return 999
end local b={}local c=g.mainData.unifyWorldData:calculateScoreMap()local d=a:getInfo().country_id local e=0 for f,h in
pairs(c)do e=e+1 b[e]={}b[e].country_id=f b[e].score=h end if e<=0 then return g.mainData.unifyWorldBaseData:
getUnifyWorldMyCountryRank()or 999 end table.sort(b,function(a,b)return a.score>b.score end)for i,j in ipairs(b)do if
tonumber(d)==tonumber(j.country_id)then return i end end return 999 end function getUnifyWorldMyScoreRank(a)if not a:
unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return 999 end return a:getInfo().total_rank or g.mainData.
unifyWorldBaseData:getUnifyWorldMyScoreRank()or 999 end function getUnifyWorldMyScore(a)if not a:unifyWorldIsOpen()then
Logger.showWarning("一统天下未开启！")return 999 end return a:getInfo().total_score or g.mainData.unifyWorldBaseData:
getUnifyWorldMyScore()or 999 end _B(_M,"checkUnifyWorldRP",2262)function getUnifyWorldCurOpenTime(a)local b=a:
getDbConfigData()local c=b["during_next"]local d=g.timeManager:getServerTime()local e=a:getUnifyWorldOpenTime()local f=(
d-e)%c return d-f end function shopEndTime(a)local b=a:getShopDbConfig()local c=b["shop_duringtime"]local d,e=a:
getShopOpenTime()return e+c end function getShopOpenTime(a)local b=a:getShopDbConfig()local c=g.timeUtil:
getSecondByString2(b["shop_startime"])local d=g.timeUtil:getSecondByString2(b["shop_refreshtime"])local e=c-d local f=b[
"during_next"]local h=g.timeManager:getServerTime()local i=(h-d)%f return h-i,h-i+e end function getShopDbConfig(a)local
b=g.databaseManager.shopConfigReader:getShopConfigById(g.shopConst.SHOP_TYPE_UNIFYWORLD)return b end function
isShopFunctionOpen(a)local b=g.timeManager:getServerTime()local c,d=a:getShopOpenTime()local e=a:shopEndTime()return c<=
b and b<e end function checkShopIsOpen(a)local b=g.timeManager:getServerTime()local c,d=a:getShopOpenTime()local e=a:
shopEndTime()return d<=b and b<e end end)_R("game/gamedata/UserSexTransferData",function(...)module(...,_SC
"BindableData",_PS)_B(_M,"ctor",223)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_106}end function
methodName(a)return"transferSex.getInfo"end _B(_M,"parseData",3112)function setCount(a,b)a.count=b end function
getCount(a)return a.count end end)_R("game/gamedata/VipData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS
"redPoint.RpNode"_vip_gift_data=nil _gift_small_level=nil function methodName(a)return g.netConst.CS_USER_VIPGIFTDATA
end _B(_M,"methodArgs",37)function toString(a)return"VipData"end function parseData(a,b)a:initVipGifeData(b)a:
initBuyGiftSmallLevel()a:addBindable()a:creatRpNode()end function addBindable(a)g.mainData.userdata:bindSetter("vip",a.
updateRedState,a)end function initBuyGiftSmallLevel(a)local b=g.databaseManager.vipReader:getMaxVipLevel()for c=0,b do
local d=g.databaseManager.vipReader:getIsShowInPanel(c)if d and 1==tonumber(d)then a._gift_small_level=c return end end
end function initVipGifeData(a,b)a._vip_gift_data={}if type(b)~="table"then return end for c,d in pairs(b)do a.
_vip_gift_data[tonumber(d)]=true end end function getVipGiftData(a)return a._vip_gift_data end function
updateVipGiftDataByVipLv(a,b,c)if not b or not c then return end if not a._vip_gift_data then a._vip_gift_data={}end a.
_vip_gift_data[tonumber(b)]=c a:updateRedState()end function getStateByVipLv(a,b)if not b or not a._vip_gift_data then
return end return a._vip_gift_data[tonumber(b)]end function checkCanBuyGift(a)local b=tonumber(a._gift_small_level or 0)
local c=tonumber(g.mainData.userdata.vip or 0)for d=b,c do if not a:getStateByVipLv(d)then return true end end return
false end function updateRedState(a)local b=a:checkCanBuyGift()if b then a.rpNode_gift:setState(true)else a.rpNode_gift:
clearState()end end function onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_CHONGZHI,isShow=b,isAct=true})end function creatRpNode(a)if not a.rpNode_root then a.rpNode_root=
RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_gift=RpNode:new()a.
rpNode_gift:setLeafCheckCallback(function()return a:checkCanBuyGift()end)a.rpNode_root:addChild(a.rpNode_gift)a.
rpNode_root:getState()end end end)_R("game/gamedata/WorldChampionData",function()return function(...)module(...,seeall(
"game.gamedata.base.BaseContestData"),package.seeall)WorldChampionConst=require("game.consts.WorldChampionConst")
WorldChampionStateDto=require("game.struct.worldChampion.WorldChampionStateDto")WorldChampionHeroDto=require(
"game.struct.worldChampion.WorldChampionHeroDto")WorldChampionPromotionHeroDto=require(
"game.struct.worldChampion.WorldChampionPromotionHeroDto")_isTM=false _constField="WorldChampionConst"_stateDtoField=
"WorldChampionStateDto"_heroDtoField="WorldChampionHeroDto"_promotionDtoField="WorldChampionPromotionHeroDto"
_openConfigKey="open_worldchampion_time"function toString(self)return"WorldChampionData"end function setCurGrade(self,
grade)self.curGrade=grade end function methodName(self)return"worldChampion.getInfo"end function
_getPromotionFinishNote(self)return self._isTM and"tm_note_worldchampion_finish"or"note_worldchampion_finish"end
function _getDelayFinishNote(self)return self._isTM and"tm_note_worldChampion_delay_finish"or
"note_worldChampion_delay_finish"end function parseData(self,data)self:push2FixedTimeRefreshData()if type(data)~="table"
or data.ret=="data_empty"then self._isok=false return end if data.ret=="not_open"and not data["begin_time"]then return
end self.begin_time=data["begin_time"]self.grade=data["grade"]self.myPos=data["pos"]self.round=data["round"]self.status=
data["status"]self.support_pos=data["support_pos"]self.power=data.fight_force or 0 self.updatePowerTime=data.
update_fmt_time or 0 self._fight32Time=data.challenge_time or 0 self.praise_use_num=data["praise_use_num"]self.va_praise
=data["va_praise"]self._supportMap={}if data.support_pos~=0 then self._supportMap[self.WorldChampionConst.
CONTEST_TIME_STATE_GET1]=data.support_pos end if data.begin_time==0 then local startTime=g.databaseManager.
worldChampionConfigReader:getDbByKey("first_startTime")self._begainTime=g.timeUtil:getSecondByString2(startTime)else
self._begainTime=data.begin_time end self:_initContestState(self._begainTime)if not self:_resolveCurrentStateDto(nil)
then return end self:_addTrigerTimer()self._isok=true end function fixedTimeRefreshData(self)self.praise_use_num=0 self.
va_praise={}self:resetState()end function getPraiseNumber(self)return self.praise_use_num or 0 end function
setPraiseNumber(self,server_id,pid)self.va_praise=self.va_praise or{}self.praise_use_num=self.praise_use_num+1 table.
insert(self.va_praise,{server_id,pid})end function getPraiseMaxNumber(self)return self:_db().worldChampionConfigReader:
getDbByKey("favour_limit")end function _csPromotionInfo(self,endCallback)if not self.curGrade then return end g.network:
sendMsg(self._isTM and self:_netConst().CS_TM_WORLD_CHAMPION_GETPROMOTIONINFO or"worldChampion.getPromotionInfo",
function(ret,args)self:resetPromotionHeroData(ret,self.curGrade)if endCallback then endCallback()end end,{self._isTM and
1 or self.curGrade})end function sendNoteToRoyalCity(self)sendNotification(g.noteConst.NOTE_ROYAL_BUILDS_STAGE_CHANGE)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_WENDINGTIANXIA_CHALLENGE})
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_WENDINGTIANXIA_CHEER})end
function cruHasSupportSign(self)return self:isInSupportTime()and not self:isHasSupportByState(nil,self.curGrade or 1)end
function contestIsOpen(self)if g.timeManager:getServerTime()<1629684000 then return false end if not g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_133,false)then return false end if not self._isok then return false
end local startTime=g.databaseManager.worldChampionConfigReader:getDbByKey("first_startTime")startTime=g.timeUtil:
getSecondByString2(startTime)if g.timeManager:getServerTime()<startTime then return false end return true end function
getGameStartTimeAndNextTime(self)local date=g.timeUtil:getDateByTime(g.timeManager:getServerTime())local startTime=
string.format("%08d",g.databaseManager.worldChampionConfigReader:getDbByKey("startTime"))local day=tonumber(string.sub(
startTime,1,2))local hour=tonumber(string.sub(startTime,3,4))local min=tonumber(string.sub(startTime,5,6))local sec=
tonumber(string.sub(startTime,7,8))local time1=g.timeUtil:getTimeByDate({year=date.year,month=date.month,day=day,hour=
hour,min=min,sec=sec})local time2=g.timeUtil:getTimeByDate({year=date.year,month=date.month+1,day=day,hour=hour,min=min,
sec=sec})return time1,time2 end function resetPromotionHeroData(self,ret,grade)self._heroPromotionData=self.
_heroPromotionData or{}if not self._heroPromotionData[grade]then self._heroPromotionData[grade]={}for i=1,self.
WorldChampionConst.CONTEST_TOTAL_NUM do self._heroPromotionData[grade][i]=self.WorldChampionPromotionHeroDto:new()end
end if ret==nil then return end for k,info in pairs(ret.playerLists or{})do local state=(self._isTM and 9 or 8)-
tonumber(k)local stateIsFinish=self._contestStateMap[state]:isFinish()for key,v in pairs(info.playerLists or{})do local
herodto=self._heroPromotionData[grade][tonumber(key)]herodto:setPromotionData(v,state,stateIsFinish and true or false)
end end end function getPromotionHeroData(self,grade)return self._heroPromotionData[grade]end function
getSupportHerosBySatate(self,state,grade)self._heroSupportData={}for _,v in pairs(self._heroPromotionData[grade])do if v
:isEnterState(state)then table.insert(self._heroSupportData,v)end end table.sort(self._heroSupportData,function(a,b)
return a.power>b.power end)return self._heroSupportData end function getMySupportDataByState(self,state,grade)local tb={
}if type(self._supportMap)~="table"or not self._supportMap[state]then return tb end for k,pos in pairs(self._supportMap[
state])do if k==tostring(grade)then table.insert(tb,self._heroPromotionData[grade][pos])end end table.sort(tb,function(a
,b)return a.power>b.power end)return tb end function supportSuccess(self,state,pos,grade)grade=tostring(grade)self.
_supportMap=self._supportMap or{}self._supportMap[state]=self._supportMap[state]or{}self._supportMap[state][grade]=pos
end function isHasSupportByStatePos(self,state,pos,grade)grade=tostring(grade)return type(self._supportMap)=="table"and
self._supportMap[state]~=nil and self._supportMap[state][grade]~=nil end function isHasSupportByState(self,state,grade)
state=state or self.WorldChampionConst.CONTEST_TIME_STATE_GET1 grade=tostring(grade)return type(self._supportMap)==
"table"and self._supportMap[state]~=nil and self._supportMap[state][grade]~=nil end function getMyHeroDtoOfPromotion(
self,grade)if self._heroPromotionData[grade]then for _,v in pairs(self._heroPromotionData[grade])do if v:isMe()then
return v end end end end function isEnterState(self,state,grade)if state==self.WorldChampionConst.
CONTEST_TIME_STATE_GET32 then return self.myPos~=-1 end if self:_isPromotionStateVal(state)and self._heroPromotionData
then for _,v in pairs(self._heroPromotionData[grade])do if v:isMe()then return v:isEnterState(state)end end end return
false end function updataPowerSuccess(self,ret)self.updatePowerTime=g.timeManager:getServerTime()end function canCheer(
self)if self:isInSupportTime()then for i=1,6 do if not self:isHasSupportByState(nil,i)then return true end end end
return false end function canChallenge(self)if not self:contestIsOpen()then return false end if self.cruStateDto and
self.cruStateDto.state then return self.cruStateDto.state==self.WorldChampionConst.CONTEST_TIME_STATE_GET32 end return
false end end end,true)_R("game/gamedata/WorldMainBattleData",function()return function(...)module(...,seeall(
"core.BindableData"),package.seeall)SoloUserItem=require("game.modules.worldSolo.item.SoloUserItem")SoloConst=require(
"game.consts.SoloConst")groupWin=nil groupLose=nil groupWinMap=nil groupLoseMap=nil groupHistoryMap=nil merged=nil
function ctor(self,...)super.ctor(self,...)self.groupWin={}self.groupLose={}self.groupWinMap={}self.groupLoseMap={}self.
groupHistoryMap={}self.statusTimeMap={}self.existTb={}self.round=0 self.winSubround=0 self.loseSubround=0 self.status=0
end function getOpenSwitchEnums(self)return{}end function methodName(self)return g.netConst.CS_LORDWAR_GETPROMOTIONINFO
end function toString(self)return"WorldMainBattleData"end function parseData(self,data)if type(data)~="table"then return
end self._config=g.databaseManager.soloConfigReader:getConfig()self.round=tonumber(data["round"])or 0 self.winSubround=
tonumber(data["winSubround"])or 0 self.loseSubround=tonumber(data["loseSubround"])or 0 self.status=tonumber(data[
"status"])or 0 self.loseLord=type(data["loseLord"])=="table"and data["loseLord"]or nil self.winLord=type(data["winLord"]
)=="table"and data["winLord"]or nil self:_initGroup()self.statusTimeMap=g.databaseManager.soloConfigReader:
getStatusTimeMap()self.existTb=g.databaseManager.soloConfigReader:getExistTb()self:addTimer()if self._isReg==nil then
self:regPushRankBack()self._isReg=true end if g.mainData.worldSoloData.status then g.mainData.worldSoloData:setRound(
self.round)g.mainData.worldSoloData.status=self.status g.mainData.worldSoloData.subRound=self.winSubround g.mainData.
worldSoloData:updateRedState()end end function _initGroup(self)if self.winLord then for index,win_data in ipairs(self.
winLord)do local soloUserItem=SoloUserItem:new()soloUserItem:setData(win_data,index,SoloConst.WIN)self.groupWin[index]=
soloUserItem self.groupWinMap[soloUserItem.serverId..soloUserItem.pid]=soloUserItem end end if self.loseLord then for
index,lose_data in ipairs(self.loseLord)do local soloUserItem=SoloUserItem:new()soloUserItem:setData(lose_data,index,
SoloConst.LOSE)self.groupLose[index]=soloUserItem self.groupLoseMap[soloUserItem.serverId..soloUserItem.pid]=
soloUserItem end end end function addTimer(self)local round=tonumber(self.round)or 0 if round>0 and round<SoloConst.
SOLO_STATUS_15 then self:_removeTimer()if self:getLessTime()>0 then self._cd_timer=g.timerManager:addTimer(self:
getLessTime(),nil,function()self:_timeFinished()end,1,nil,nil,0)end end end function _timeFinished(self)self.round=self.
round+1 if self.round>15 then self.round=0 end self.winSubround=0 self.loseSubround=0 self.status=10 if self.round==9
then self.groupWin={}self.groupLose={}self.groupWinMap={}self.groupLoseMap={}self:resetState()end sendNotification(g.
noteConst.SOLO_STATUS_BATTLE_CHANGE)self:addTimer()end function _removeTimer(self)if self._cd_timer then g.timerManager:
removeTimer(self._cd_timer)self._cd_timer=nil end end function getLessTime(self)local round=tonumber(self.round)or 0
local targetTime=(self.statusTimeMap and self.statusTimeMap[round+1])or(self.existTb and self.existTb[2])or 0 return
targetTime-g.timeManager:getServerTime()end function getPromotionHistory(self,round,callBack)g.network:sendMsg(
"lordwar.getPromotionHistory",function(ret,args)self:onGetPromotionHistory(ret,args,callBack)end,{round})end function
onGetPromotionHistory(self,ret,args,callBack)if ret=="merged"then self.merged=true local _data={}_data.groupHistoryWin={
}_data.groupHistoryLose={}_data.groupWin={}_data.groupLose={}self.groupHistoryMap[args[1]]=_data else self.
groupHistoryMap[args[1]]=self:_initHistoryGroup(ret)end if callBack then callBack()end end function _initHistoryGroup(
self,data)local _data={}_data.loseLord=data["loseLord"]_data.winLord=data["winLord"]local groupHistoryWin={}local
groupHistoryLose={}local groupWin={}local groupLose={}for index,win_data in ipairs(_data.winLord)do local soloUserItem=
SoloUserItem:new()soloUserItem:setData(win_data,index,SoloConst.WIN)groupHistoryWin[index]=soloUserItem if soloUserItem.
serverId and soloUserItem.serverId>0 then groupWin[soloUserItem.serverId..soloUserItem.pid]=soloUserItem end end for
index,lose_data in ipairs(_data.loseLord)do local soloUserItem=SoloUserItem:new()soloUserItem:setData(lose_data,index,
SoloConst.LOSE)groupHistoryLose[index]=soloUserItem if soloUserItem.serverId and soloUserItem.serverId>0 then groupLose[
soloUserItem.serverId..soloUserItem.pid]=soloUserItem end end _data.groupHistoryWin=groupHistoryWin _data.
groupHistoryLose=groupHistoryLose _data.groupWin=groupWin _data.groupLose=groupLose return _data end function
checkMeIsInTeam(self,rank)local my_server_id=g.mainData.userdata.server_id local my_pid=g.mainData.userdata.pid local
key=my_server_id..my_pid if self.groupWinMap and self.groupWinMap[key]then local soloUserItem=self.groupWinMap[key]if
soloUserItem and soloUserItem["rank"]<=rank then return true end end if self.groupLoseMap and self.groupLoseMap[key]then
local soloUserItem=self.groupLoseMap[key]if soloUserItem and soloUserItem["rank"]<=rank then return true end end end
function getStepByRound(self,round)if round==SoloConst.SOLO_STATUS_3 or round==SoloConst.SOLO_STATUS_9 then return 32
elseif round==SoloConst.SOLO_STATUS_4 or round==SoloConst.SOLO_STATUS_10 then return 16 elseif round==SoloConst.
SOLO_STATUS_5 or round==SoloConst.SOLO_STATUS_11 then return 8 elseif round==SoloConst.SOLO_STATUS_6 or round==SoloConst
.SOLO_STATUS_12 then return 4 elseif round==SoloConst.SOLO_STATUS_7 or round==SoloConst.SOLO_STATUS_13 then return 2
elseif round==SoloConst.SOLO_STATUS_8 or round==SoloConst.SOLO_STATUS_14 then return 1 end end function checkCanOpenAds(
self)local cfg=self._config or(g.databaseManager and g.databaseManager.soloConfigReader and g.databaseManager.
soloConfigReader:getConfig())if type(cfg)~="table"then return end local open_level=tonumber(cfg["advertisement_openLv"])
if not open_level or(tonumber(g.mainData.userdata and g.mainData.userdata.level)or 0)<open_level then return end if g.
mainData.worldSoloData:getTeamId()<=0 then return end local show_round=self.round if self.status<SoloConst.FIGHTEND then
show_round=show_round-1 end local is_open=g.mainData.worldSoloData:getAdInfoByRound(show_round)if self.winLord and#self.
winLord>0 then return not is_open elseif self.loseLord and#self.loseLord>0 then return not is_open end end function
regPushRankBack(self)g.network:regPushCallback(self:pushRankMethodName(),function(ret,args)self:onPushRank(ret,args)end,
{})end function onPushRank(self,ret,args)if not(#self.groupWin>0 and#self.groupLose>0)then return end for key,data in
pairs(ret)do if key=="winLord"then for index,info in ipairs(data)do self.groupWinMap[info.server_id..info.pid]["rank"]=
info.rank local rate={}local winRate=info["winRate"]or{}for k,v in pairs(winRate)do rate[tonumber(k)]=v end self.
groupWinMap[info.server_id..info.pid]["winRate"]=rate end elseif key=="loseLord"then for index,info in ipairs(data)do
self.groupLoseMap[info.server_id..info.pid]["rank"]=info.rank local rate={}local winRate=info["winRate"]or{}for k,v in
pairs(winRate)do rate[tonumber(k)]=v end self.groupLoseMap[info.server_id..info.pid]["winRate"]=rate end end end
sendNotification(g.noteConst.SOLO_RANK_PUSH)end function pushRankMethodName(self)return g.netConst.CS_LORDWAR_UPDATERANK
end end end,true)_R("game/gamedata/WorldSoloData",function(...)module(...,seeall(
"game.gamedata.base.BaseCrossTournamentData"),_PS)SoloConst=_RC"SoloConst"_csMethodConst="CS_LORDWAR_GETLORDINFO"
_toStringName="WorldSoloData"_my_team_list=nil _cheer_data=nil _ad_info=nil function _getEndRoundVal(a)return SoloConst.
SOLO_STATUS_15 end function _initTestStatusTime(a)a:_loadStatusTimeFromReader(g.databaseManager.soloConfigReader)end
function parseData(a,b)a._config=g.databaseManager.soloConfigReader:getConfig()a:_initTestStatusTime()a:
initInRoundTimer()if type(b)=="table"and b["ret"]=="ok"then local c=b["ad_info"]or{}if b["round"]and b["round"]>0 then a
.team_type=b["team_type"]a._power_update_time=b["update_fmt_time"]or 0 a._register_time=b["register_time"]or 0 a.round=b
["round"]or 0 a.status=b["status"]a.subRound=b["subRound"]a._worship_time=b["worship_time"]or 0 a:setCheerData(b[
"support_info"])a._team_id=b["team_id"]a._room_id=b["room_id"]else a.round=0 a._power_update_time=b["update_fmt_time"]or
0 a._register_time=b["register_time"]or 0 a._worship_time=b["worship_time"]or 0 a._team_id=b["team_id"]or 0 a._room_id=b
["room_id"]or 0 end a._ad_info={}for d,e in pairs(c)do a._ad_info[e]=true end a:addTimer()elseif b["ret"]=="no"then a.
round=0 a._power_update_time=0 a._register_time=0 a._worship_time=0 end if a._isReg==nil then a:regRoundPushBack()a.
_isReg=true end end function getMyTeamList(a)return a._my_team_list end function setMyTeamList(a,b)a._my_team_list=b end
function addTimer(a)a:_removeTimer()if a.round==0 then local b=a.existTb[1]-g.timeManager:getServerTime()if b>0 then a.
_cd_timer=g.timerManager:addTimer(b,nil,function()a:_timeFinished()end,1,nil,nil,0)end elseif not a:checkIsEnd()then if
a:getLessTime()>0 then a._cd_timer=g.timerManager:addTimer(a:getLessTime(),nil,function()a:_timeFinished()end,1,nil,nil,
0)end end if a.round==SoloConst.SOLO_STATUS_2 then a:initSignTimer()end end function _timeFinished(a)a.round=a.round+1
if a.round>15 then a.round=0 end a.status=10 a.subRound=0 sendNotification(g.noteConst.SOLO_STATUS_CHANGE)a:
updateRedState()a:addTimer()sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_QUNXIONGZHENGBA_BAOMING})end function getLessTime(a)if a.round>0 then return(a.statusTimeMap[a.round+1]or
a.existTb[2])-g.timeManager:getServerTime()end return 0 end function checkCanSign(a,b)if a.round~=SoloConst.
SOLO_STATUS_2 then return end local c=g.databaseManager.soloConfigReader:getConfig()if g.mainData.userdata.level<c[
"level"]then if b then g.alertSuspend:showAlert(c["level_des"])end return end local d=a:getRegisterTime()if d and d>0
then if b then g.alertSuspend:showAlert(lang("ui_2402"))end return end local e=g.databaseManager.soloConfigReader:
getSignLastTime()if g.timeManager:getServerTime()>=a.sign_begin+e then if b then g.alertSuspend:showAlert(lang(
"legion_battle_sign_is_end"))end return end return true end function checkCanMobai(a,b)local c=false if a.round==
SoloConst.SOLO_STATUS_0 or a.round==SoloConst.SOLO_STATUS_15 then if a._config["sess"]>1 or a.round==SoloConst.
SOLO_STATUS_15 then c=true end end if not c then return end local d=a:getTopsUser()if d and#d>0 then local e=a:
getMobaiTime()if e and e>0 and g.timeUtil:checkTimeIsToday(e)then if b then g.alertSuspend:showAlert(lang(
"solo_have_mobaied"))end return false end return true end end function checkCanCheer(a,b)local c=a.round if a:
checkIsEnd()then if b then g.alertSuspend:showAlert(lang("solo_not_begin"))end return false end local d=a.status local e
=false if c>=SoloConst.SOLO_STATUS_3 and c<=SoloConst.SOLO_STATUS_13 then if c==SoloConst.SOLO_STATUS_3 or c==SoloConst.
SOLO_STATUS_9 then if d>=SoloConst.DONE then e=true end elseif c~=SoloConst.SOLO_STATUS_8 then if d>=SoloConst.REWARDEND
then e=true end end end if not e then if b then g.alertSuspend:showAlert(lang("solo_not_in_cheer_time"))end return false
end local f=g.databaseManager.soloConfigReader:getConfig()local h=a:getCheerDataByRound(c)or{}if#h>=f["cheer_limit"]then
if b then g.alertSuspend:showAlert(lang("solo_have_cheered"))end return false end local i=g.mainData.worldMainBattleData
:getStepByRound(c)if g.mainData.worldMainBattleData:checkMeIsInTeam(i)then if b then g.alertSuspend:showAlert(lang(
"solo_cannot_cheer_me_in_team"))end return false end return true end function setCheerData(a,b)a._cheer_data={}if not b
then return end for c,d in pairs(b)do c=tonumber(c)-1 local e={}for f,g in pairs(d)do local h={}for i,j in pairs(g)do h[
i]=j end table.insert(e,h)end a._cheer_data[c]=e end end function successCheerByRound(a,b,c)a._cheer_data=a._cheer_data
or{}a._cheer_data[b]=a._cheer_data[b]or{}table.insert(a._cheer_data[b],{index=c["index"],pid=c["pid"],serverId=c[
"serverId"],teamType=c["teamType"],uid=c["uid"],uname=c["uname"],})end function getCheerDataByRound(a,b)if a._cheer_data
then return a._cheer_data[b]end end function setTopsUser(a,b)if not b then return end a._tops_user={}for c,d in pairs(b)
do if d["serverId"]and d["serverId"]>0 then local e={}for f,g in pairs(d)do e[f]=g end e["rank"]=c a._tops_user[c]=e end
end a:updateRedState()end function regRoundPushBack(a)g.network:regPushCallback(a:pushRoundMethodName(),function(b,c)a:
onPushRound(b,c)end,{})a:_regDelayedServerRewardPush(g.netConst.CS_LORDWAR_RECEIVE_REWARD,g.netConst.
CS_LORDWAR_GET_SERVER_REWARD)end function onPushRound(a,b,c)a.round=b["round"]a.status=b["status"]a.subRound=b[
"subRound"]g.mainData.worldMainBattleData.round=a.round g.mainData.worldMainBattleData.status=a.status g.mainData.
worldMainBattleData.winSubround=a.subRound g.mainData.worldMainBattleData.loseSubround=a.subRound sendNotification(g.
noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,{round=a.round,status=a.status,subRound=a.subRound})end function
pushRoundMethodName(a)return g.netConst.CS_LORDWAR_REFRESH end function updateRedState(a)g.worldSoloRedManager:
updateRedState()end function checkIsInOpenTime(a)local b=g.timeManager:getServerTime()if b>a.existTb[1]and b<a.existTb[2
]then return true end end function initInRoundTimer(a)a:_scheduleTodayWindowTimer(function()a:updateRedState()a:
removeInRoundTimer()end)end function getAdInfoByRound(a,b)if a._ad_info and b then return a._ad_info[b]end end function
addAdInfoByRound(a,b)a._ad_info=a._ad_info or{}a._ad_info[b]=true end function sendGetTopUser(a)if a:checkIsEnd()then g.
network:sendMsg(g.netConst.CS_LORDWAR_GET_TOP,function(b,c)a:setTopsUser(b)end,{})end end function initSignTimer(a)a:
_scheduleSignEndTimer(g.databaseManager.soloConfigReader:getSignLastTime(),"MAIN_TIPS_MENU_QUNXIONGZHENGBA_BAOMING")end
end)_R("game/gamedata/base/BaseActivityRaffleData",function(...)module(...,_SC"BindableData",_PS)_show_buy_flag=nil
BOX_STATE={HAS_REC=-1,LOCK=0,CAN_REC=1,}TASK_STATUS={NOT_UNLOCK=1,CAN_REC=2,HAS_REC=3,}TASK_TYPE={ACT=1,RECHARGE=2,
TOTALRECHARGE=3,}function ctor(a)a.info={}a._raffle_info={goldNum=0,gotNum=0,vaBuy={},todayRechargeNum=0,curScore=0,vaBox={},rechargeNum=0,taskRewardStatus={},totalActivePoint=0,todayActivePoint=0,heroList={},heroListName="",boxList={},luckTop=100,eachScore=10,boxNumLimit=5}a._dbData=nil a.info_changed=false a._oneRecharge={}a.
_maxBoxNum=a._defaultMaxBoxNum or 5 a._isFirst=true regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a._switchNodeOpen,a
)if a._payPushConst then g.network:regPushCallback(g.netConst[a._payPushConst],function(b)a:onPushPay(b)end)end end _B(
_M,"methodName",1587)function _isRaffleActOpen(a)if a._openCheckMethod then return a[a._openCheckMethod](a)end return a:
checkIsOpen()end _B(_M,"isFunctionOpen",264)function _bindParseNotifications(a)if a._bindDayTaskScore then a.
_cur_daily_score=g.mainData.dayTaskData.score g.mainData.dayTaskData:bindSetter("score",a.integrationChange,a)end if a.
_bindDirectRecharge then if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.
NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.rechargeChange,a)
end if a._bindAddScoreEvent then if not hasNotification(g.act4YearConst.ADD_SCORE,a)then regNotification(g.act4YearConst
.ADD_SCORE,a.addScore,a)end end if not hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then regNotification(g.noteConst.
BAG_DATA_CHANGE,a.refreshRedpoint,a)end end function parseData(a,b)if type(b)~="table"then return end a:
push2FixedTimeRefreshNoDelay()a:_bindParseNotifications()a:initRaffleData(b)a.info_changed=false a.info=b a.info.
flag_for_client=true a._cur_has_gold=g.mainData.userdata.gold_recharge_accum_all a:refreshRedpoint()end function
fixedTimeRefreshNoDelay(a)a._raffle_info["goldNum"]=0 a._raffle_info["todayRechargeNum"]=0 if a._resetTotalActiveOnZero
then a._raffle_info["totalActivePoint"]=0 end a._raffle_info["todayActivePoint"]=0 a:resetTaskRewardData()
sendNotification(g.noteConst[a._noteTimeRefresh])sendNotification(g.noteConst[a._noteTaskRedpoint])a:refreshRedpoint()
end function _isTaskSubOpen(a)if a._useInsideRewardDb then return a:getInsideRewardIsOpen()end return a:checkIsOpen()end
function onRechargeAccum(a,b)if not a:_isTaskSubOpen()then return end local c=b.data["num"]if a._accumAddsDirectGold
then a:setOneRechargeData(c*10)a._raffle_info.rechargeNum=a._raffle_info.rechargeNum+c*10 a._raffle_info.
todayRechargeNum=a._raffle_info.todayRechargeNum+c*10 end a:updateAllTaskDataByType(2)a:updateAllTaskDataByType(3)
sendNotification(g.noteConst[a._noteTaskRecharge])sendNotification(g.noteConst[a._noteTaskRedpoint])a:refreshRedpoint()
end function rechargeChange(a)if not a:_isTaskSubOpen()then return end local b=g.mainData.userdata.
gold_recharge_accum_all-a._cur_has_gold a._cur_has_gold=g.mainData.userdata.gold_recharge_accum_all a:
setOneRechargeData(b)a._raffle_info.rechargeNum=a._raffle_info.rechargeNum+b a._raffle_info.todayRechargeNum=a.
_raffle_info.todayRechargeNum+b a:updateAllTaskDataByType(2)a:updateAllTaskDataByType(3)sendNotification(g.noteConst[a.
_noteTaskRecharge])sendNotification(g.noteConst[a._noteTaskRedpoint])a:refreshRedpoint()end function _switchNodeOpen(a,b
)local c=b.data local d=g.openSwitchConst[a._openSwitchNode]for e,f in pairs(c)do if f==d then sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst[a._mainMenuRedKey],isShow=true,isAct=true,})end end end
function integrationChange(a)if not a:_isTaskSubOpen()or type(a._raffle_info)~="table"then return end local s=tonumber(g.mainData.dayTaskData.score)or 0 local b=s-(tonumber(a.
_cur_daily_score)or 0)a._cur_daily_score=s a._raffle_info["todayActivePoint"]=(tonumber(a._raffle_info[
"todayActivePoint"])or 0)+b a._raffle_info["totalActivePoint"]=(tonumber(a._raffle_info["totalActivePoint"])or 0)+b a:updateAllTaskDataByType(
1)sendNotification(g.noteConst[a._noteTaskDaily],{updataType=1})sendNotification(g.noteConst[a._noteTaskRedpoint])a:
refreshRedpoint()end function setOneRechargeData(a,b)a._oneRecharge[b]=(a._oneRecharge[b]or 0)+1 end function
resetOneRechargeDataByData(a,b)a._oneRecharge[b]=0 end function setRaffleInfo(a,b)a:initRaffleData(b)end _B(_M,
"getRaffleInfo",66)function onPushPay(a,b)if a._checkPayVoucherNum and b.voucherNum and b.voucherNum>0 then g.
alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),
true)return end g.mainData.userdata:addVipExp(b.exp)if a._raffle_info.rechargeNum then a._raffle_info.rechargeNum=b.
rechargeNum end a._raffle_info.vaBuy=type(a._raffle_info.vaBuy)=="table"and a._raffle_info.vaBuy or{}a._raffle_info.vaBuy[b.index]=(tonumber(a._raffle_info.vaBuy[b.index]or a._raffle_info.vaBuy[tostring(b.index)])or 0)+1 a._raffle_info.vaBuy[tostring(b.index)]=a._raffle_info.vaBuy[b.index]g.rewardManager:addRewardsByFixTb(b.
reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward)a:onRechargeAccum({data={num=b.
rechargeNum}})end function initRaffleData(a,b)a._raffle_info={}if b then a._raffle_info["goldNum"]=b["goldNum"]or 0 if a
._hasBoxNumLimit then a._raffle_info["gotNum"]=b["gotNum"]or 0 a._raffle_info["vaBuy"]=b["vaBuy"]or{}a._raffle_info[
"todayRechargeNum"]=b["todayRechargeNum"]or 0 else a._raffle_info["todayRechargeNum"]=b["todayRechargeNum"]end a.
_raffle_info["curScore"]=b["score"]or 0 a._raffle_info["vaBox"]=b["vaBox"]a._raffle_info["rechargeNum"]=b["rechargeNum"]
a._raffle_info["taskRewardStatus"]=b["taskRewardStatus"]a._raffle_info["totalActivePoint"]=b["totalActivePoint"]a._raffle_info["todayActivePoint"]=b["todayActivePoint"]if b["heroList"]then a._raffle_info["heroList"]=b["heroList"]end if b["boxList"]then a._raffle_info["boxList"]=b["boxList"]end end a:initTaskRewardData()a:initRaffleCsvInfo()end function
_getTaskRowById(a,b)if a._useInsideRewardDb then return a:getInfoById(b)end return g.databaseManager[a._taskReaderKey]:
getInfoById(b)end function _getTaskAllType(a)if a._useInsideRewardDb then return a:getAllType()end return g.
databaseManager[a._taskReaderKey]:getAllType()end function _getTaskAllIds(a)if a._useInsideRewardDb then return a:
getInsideRewardDb():getAllIds()end return g.databaseManager[a._taskReaderKey]:getAllIds()end function
initTaskRewardData(a)if a._useInsideRewardDb and not a:getInsideRewardIsOpen()then return end if a._raffle_info.
taskRewardStatus then for b,c in pairs(a._raffle_info.taskRewardStatus)do local d=a:_getTaskRowById(b)if c.taskFinishNum
>=d.dailybuy_times then c.status=TASK_STATUS.HAS_REC elseif c.canRecNum>0 then c.status=TASK_STATUS.CAN_REC else c.
status=TASK_STATUS.NOT_UNLOCK end end end end function resetTaskRewardData(a)if a._useInsideRewardDb and not a:
getInsideRewardIsOpen()then return end if a._raffle_info.taskRewardStatus then for b,c in pairs(a._raffle_info.
taskRewardStatus)do local d=a:_getTaskRowById(b)if d.daily_refresh==1 then c.taskFinishNum=0 c.canRecNum=0 c.status=
TASK_STATUS.NOT_UNLOCK end end end end function initRaffleCsvInfo(a)if not a._dbData then if a._csvReaderKey then a.
_dbData=g.databaseManager[a._csvReaderKey]else a._dbData=g.festivalManager:getDb(g.festivalConst[a._csvFestivalConst])or
nil end end if a._dbData then local b=a._csvUseDataTable1 and(a._dbData._dataTable[1]or nil)or(a._dbData:getRowById(1)or
nil)if b then if a._hasHeroList then a._raffle_info["heroList"]=b.NewheroID or{}a._raffle_info["heroListName"]=b.
NewheroID_des or""end a._raffle_info["boxList"]={}for c=1,a._maxBoxNum,1 do local d="box_reward"..c if b[d]then local e=
{rewards=b[d],needScore=b.box_score[c]or 0,state=BOX_STATE.LOCK,id=c,}if a._raffle_info.vaBox and a._raffle_info.vaBox[c
..""]then e["state"]=BOX_STATE.HAS_REC elseif a._raffle_info.curScore>=e.needScore then e["state"]=BOX_STATE.CAN_REC
else e["state"]=BOX_STATE.LOCK end a._raffle_info["boxList"][c]=e end end a._raffle_info["costTicket"]=(a.
_useTokenCostTicket and type(b.raffle_cost_token)=="table")and b.raffle_cost_token[1]or 0 a._raffle_info["costToken"]=
type(b.raffle_cost_ticket)=="table"and b.raffle_cost_ticket[1]or nil a._raffle_info["costTokenTen"]=type(b.
raffle_costtentimes_ticket)=="table"and b.raffle_costtentimes_ticket[1]or nil if a._hasSpineId then a._raffle_info[
"spine_id"]=b.spine_id else a._raffle_info["dailygoldsummon"]=b.dailygoldsummon end a._raffle_info["luckTop"]=b.luck_top
a._raffle_info["eachScore"]=b.score if a._hasBoxNumLimit then a._raffle_info["boxNumLimit"]=b.box_num_limit end end end
end function updateBoxData(a,b)if a._raffle_info.vaBox then a._raffle_info.vaBox[b..""]=true end a._raffle_info.boxList[
b].state=BOX_STATE.HAS_REC end function updateBoxList(a)local b=a._raffle_info["curScore"]if a._raffle_info.boxList then
for c,d in pairs(a._raffle_info.boxList)do if d.needScore<=b and d.state==BOX_STATE.LOCK then d.state=BOX_STATE.CAN_REC
end end end end function updateBoxDataAfterRec(a,b,c)a:updateBoxData(c)local d=true for e,f in pairs(a._raffle_info.
boxList)do if f.state~=BOX_STATE.HAS_REC then d=false break end end if d then if a._hasBoxNumLimit then if a.
_raffle_info.gotNum<a._raffle_info.boxNumLimit-1 then a._raffle_info["curScore"]=a._raffle_info["curScore"]-a.
_raffle_info.luckTop a._raffle_info.gotNum=a._raffle_info.gotNum+1 for g,h in pairs(a._raffle_info.boxList)do h.state=(a
._raffle_info["curScore"]>=h.needScore)and BOX_STATE.CAN_REC or BOX_STATE.LOCK end end else a._raffle_info["curScore"]=a
._raffle_info["curScore"]-a._raffle_info.luckTop for i,j in pairs(a._raffle_info.boxList)do j.state=(a._raffle_info[
"curScore"]>=j.needScore)and BOX_STATE.CAN_REC or BOX_STATE.LOCK end end end end function fixedTimeRefreshData(a)if not
a:_isRaffleActOpen()then Logger.showWarning("直购活动未开启！")return end a:resetState()a.info_changed=true end _B(_M,
"getInfoChanged",87)function getWebData(a)if a.WebDatas then return a.WebDatas end local b if a._webReaderKey then b=g.
databaseManager[a._webReaderKey]else b=g.festivalManager:getDb(g.festivalConst[a._csvFestivalConst])end if not b then return{}end local c=b:getAllIds()local d={}for e,f in ipairs(c)do table.insert(d,b:getRowById(f))end a.WebDatas=d return d end function
getData(a)return g.databaseManager.actForwardPurchaseReader end _B(_M,"getInfo",86)function getHeroInfo(a)if not a.
_raffle_info["heroList"]then a:initRaffleCsvInfo()end return a._raffle_info["heroList"]end function getCostDataByType(a,
b)local c=a._raffle_info["costTicket"]if b==2 then c=a._raffle_info["costToken"]elseif b==3 then c=a._raffle_info[
"costTokenTen"]end return c end function getDaliyGoldCostMaxNum(a)return a._raffle_info["dailygoldsummon"]end function
getDataByStr(a,b)if a._raffle_info then return a._raffle_info[b]end return nil end function getRedIdsByHotPos(a,b)local
c=a:getHeroInfo()return c[b]end function getTaskStatusByTaskId(a,b)local c={}if a._raffle_info["taskRewardStatus"]and a.
_raffle_info["taskRewardStatus"][b..""]then c=a._raffle_info["taskRewardStatus"][b..""]elseif a.
_initDefaultTaskStatusWhenNil then a._raffle_info["taskRewardStatus"]={}a._raffle_info["taskRewardStatus"][b..""]={
canRecNum=1,taskFinishNum=0}c=a._raffle_info["taskRewardStatus"][b..""]end return c end function getBuyStatusById(a,b)if
not a:getInsideRewardIsOpen()then return end local c=a:getInfoById(b)return{a._raffle_info.vaBuy[b]or 0,c.
charge_dailybuy_times,c.charge_daily_refresh==1}end function getOneRecharge(a,b)local c=false local d=0 if a.
_oneRecharge[b]and a._oneRecharge[b]>0 then d=a._oneRecharge[b]c=true end return c,d end function
updateAllTaskDataByType(a,b)if b then local c=a:_getTaskAllType()if c[b]then for d,e in pairs(c[b])do local f=a:
_getTaskRowById(e.id)a:updateTaskStatusByTaskId(f)end end else local g=a:_getTaskAllIds()for h,i in pairs(g)do local j=a
:_getTaskRowById(i)a:updateTaskStatusByTaskId(j)end end end function updateTaskStatusByTaskId(a,b,c)local d=a:
getTaskStatusByTaskId(b.id)if c and c>0 then d.canRecNum=d.canRecNum-c d.taskFinishNum=d.taskFinishNum+c end if not d.
status then d.status=TASK_STATUS.NOT_UNLOCK end if(d.taskFinishNum or 0)>=b.dailybuy_times then d.status=TASK_STATUS.
HAS_REC end if d.status~=TASK_STATUS.HAS_REC then if b.type==TASK_TYPE.ACT then local e=a._raffle_info.todayActivePoint
if b.daily_refresh~=1 then e=a._raffle_info.totalActivePoint end if b.mission_requirements>e then d.status=TASK_STATUS.
NOT_UNLOCK d.canRecNum=0 a:setTaskStatusByTaskId(b.id,TASK_STATUS.NOT_UNLOCK,d.canRecNum)else d.status=TASK_STATUS.
CAN_REC d.canRecNum=(tonumber(d.canRecNum)or 0)+1 a:setTaskStatusByTaskId(b.id,TASK_STATUS.CAN_REC,d.canRecNum)end
elseif b.type==TASK_TYPE.RECHARGE then local f,g=a:getOneRecharge(b.mission_requirements)g=tonumber(g)or 0 a:
resetOneRechargeDataByData(b.mission_requirements)d.canRecNum=(tonumber(d.canRecNum)or 0)+g if d.canRecNum>0 then d.
status=TASK_STATUS.CAN_REC else d.status=TASK_STATUS.NOT_UNLOCK end if d.canRecNum+g>b.dailybuy_times then d.canRecNum=b
.dailybuy_times end a:setTaskStatusByTaskId(b.id,d.status,d.canRecNum)elseif b.type==TASK_TYPE.TOTALRECHARGE then local
h=a._raffle_info.todayRechargeNum if b.daily_refresh~=1 then h=a._raffle_info.rechargeNum end if b.mission_requirements>
h then d.status=TASK_STATUS.NOT_UNLOCK d.canRecNum=0 a:setTaskStatusByTaskId(b.id,TASK_STATUS.NOT_UNLOCK,d.canRecNum)
else d.status=TASK_STATUS.CAN_REC d.canRecNum=1 a:setTaskStatusByTaskId(b.id,TASK_STATUS.CAN_REC,d.canRecNum)end end end
end function checkCanTaskRecByData(a,b)return a:getTaskStatusByTaskId(b.id)end _B(_M,"getShowBuyFlag",72)function
getCurGoldNum(a)return a._raffle_info["goldNum"]end function getActStartTime(a)local _db=a._timeFestivalConst and g.
festivalManager:getDb(g.festivalConst[a._timeFestivalConst])return _db and _db.startTime or 0 end function
getActEndTime(a)local _db=a._timeFestivalConst and g.festivalManager:getDb(g.festivalConst[a._timeFestivalConst])return
_db and _db.endTime or 0 end _B(_M,"getLeftRaffleTime",1488)function getInsideRewardDb(a)return g.festivalManager:getDb(
g.festivalConst[a._insideFestivalConst])end function getInsideRewardIsOpen(a)return g.festivalManager:isOpen(g.
festivalConst[a._insideFestivalConst])end function getInfoById(a,b)if not a:getInsideRewardIsOpen()then return end
return a:getInsideRewardDb():getRowById(tonumber(b)or 1)end function getAllType(a)if not a:getInsideRewardIsOpen()then
return{}end local b={}local c=a:getInsideRewardDb():getAllIds()for d=1,#c do local e=a:getInfoById(c[d])if not b[e.type]
then b[e.type]={}end table.insert(b[e.type],e)end return b end function getDbData(a)if a.dbDatas then return a.dbDatas
end local b=a:getData()local c=b:getAllIds()local d={}for e,f in ipairs(c)do table.insert(d,b:getRowById(f))end a.
dbDatas=d return d end _B(_M,"setInfo",579)function setTaskStatusByTaskId(a,b,c)local d=c or TASK_STATUS.CAN_REC a.
_raffle_info["taskRewardStatus"][b..""]["status"]=d end _B(_M,"setShowBuyFlag",566)function addGoldRaffleNum(a)if a.
_raffle_info["goldNum"]>=0 then a._raffle_info["goldNum"]=a._raffle_info["goldNum"]+1 end end function addCurScore(a,b)a
._raffle_info["curScore"]=a._raffle_info["curScore"]+a._raffle_info["eachScore"]*b end function checkTaskRedPointByType(
a,b)local c=false if b then local d=a:_getTaskAllType()if d[b]then for e,f in pairs(d[b])do local g=a:
getTaskStatusByTaskId(f.id)if g.status==2 then c=true break end end end end return c end function checkScoreRedPoint(a)
local b=a._raffle_info["boxList"]if not b then return false end for c,d in pairs(b)do if d.state==BOX_STATE.CAN_REC then
return true end end return false end function checkIsShowRedPoint(a)if a._useInsideRewardDb then if not a:
getInsideRewardIsOpen()then return false elseif not a._raffle_info["taskRewardStatus"]then return true end end local b=a
:_getTaskAllIds()for c,d in pairs(b)do local e=a:getTaskStatusByTaskId(d)if e.status==TASK_STATUS.CAN_REC then return
true end end return false end function checkIsCan(a)local b=a:getCostDataByType(2)if not b then return false end local c
=g.mainData.bagData:getNumByTempId(b[2])return b[3]<=c end function refreshRedpoint(a)if not a:_isRaffleActOpen()then
Logger.showWarning("直购活动未开启！")return end local b=a:checkIsCan()if not b then b=a:checkScoreRedPoint()end if not b then b
=a:checkIsShowRedPoint()end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst[a.
_mainMenuRedKey],isShow=b,isAct=true,})return false end end)_R("game/gamedata/base/BaseActivityXilianData",function(...)
module(...,_SC"BindableData",_PS)STATE_NORMAL=1 STATE_SHOW=2 function ctor(a)super.ctor(a)a._hasInitDataDBReader=false a
._hasInitConfigDBReader=false a._hasRegFixedTimeRefresh=false a._myRankData={{},{}}a._rankListData={{},{}}a._timerId=-1
if a._payPushConst then g.network:regPushCallback(g.netConst[a._payPushConst],function(b)a:payCallback(b)end)end end _B(
_M,"methodName",1587,"toString",46)function isFunctionOpen(a)local b=a._userdataCloseField and(g.mainData.userdata[a.
_userdataCloseField]or false)or false if not g.festivalManager:isOpen(g.festivalConst[a._festivalConst])or b or g.
SDKUtil.getAppleReviewState()then Logger.showTrace("功能未开启")return false end if a._hasInitConfigDBReader~=true then a:
initConfigDBReader()end if g.mainData.userdata.level<a.functionNodeConfig.require_lv then return false end return true
end function initConfigDBReader(a)a.functionNodeConfig=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst[
a._openSwitchNode])local b=g.festivalManager:getDb(g.festivalConst[a._festivalConst])if b~=nil then a.configData=b:
getRowById(1)a.timeConfig={startTime=b.startTime,endTime=b.endTime,needOpenTime=b.needOpenTime,rankShowTime=a.configData
.rankShowTime,}a._hasInitConfigDBReader=true a:dataTip("web配置",a.configData)a:dataTip("时间配置",a.timeConfig)end end
function _startShowStageTimerIfNeeded(a)if a._timerId<=0 and a:getActivityState()==STATE_NORMAL then local b=a:
getRankShowStartTime()-g.timeManager:getServerTime()g.timerManager:addTimer(1,a._onTimerHandler,a._onTimerComplete,b,a,a
)a:dataTip("data 距离展示阶段："..a:getTimeStrBySec(b).." "..b)end end function parseRankListData(a,b)if b=="no team"then
return end a._myRankData={{},{}}a._rankListData={{},{}}local c=b[a._rank2ListField]a._myRankData[1].score=b.
score_rank_list.score a._myRankData[1].rank=b.score_rank_list.own_rank a._myRankData[2].score=c[a._rank2ValueField]a.
_myRankData[2].rank=c.own_rank a._rankListData[1]=b.score_rank_list.rank_list a._rankListData[2]=c.rank_list a:dataTip(
"玩家排行数据",a._myRankData)local d=0 for e in pairs(a._rankListData[1])do d=d+1 end a._lenScoreRankList=d local f=0 for h in
pairs(a._rankListData[2])do f=f+1 end a._lenPowerRankList=f sendNotification(g.noteConst[a._rankRefreshNote])end
function getRankShowStartTime(a)local b=a.timeConfig.endTime-a.timeConfig.rankShowTime a:getTimeStrBySec(b)return b end
function getEndTime(a)local b=a.timeConfig.endTime local c=a:getTimeStrBySec(b)a:dataTip("结束时间 "..c)return b end
function getActivityState(a)if not a:isFunctionOpen()then return 0 end local b=g.timeManager:getServerTime()return(b<a:
getRankShowStartTime())and STATE_NORMAL or STATE_SHOW end function getTaskData(a,b)return a.taskReader:getRowById(b)or{}
end function getTaskProgress(a,b)return a._data.task_list[tostring(b)].rate or 0 end function getTaskState(a,b)return a.
_data.task_list[tostring(b)].status or 1 end function hasAvailableTaskReward(a)if a:getActivityState()~=STATE_NORMAL
then return false end local b=a.taskReader:getAllIds()for c,d in ipairs(b)do if a:getTaskState(d)==2 then return true
end end return false end function getTaskDataByType(a,b)return a.taskReader:getIdsByConditionStr(string.format(
'type = "%d"',tonumber(b)))or{}end function getAllTaskData(a)local b={}local c=a.taskReader:getAllIds()for d,e in
ipairs(c)do b[d]=a.taskReader:getRowById(e)b[d].state=a:getTaskState(e)b[d].curNum=tonumber(a:getTaskProgress(e))end
table.sort(b,function(a,b)local c=(a.state==2)and 10 or((a.state==3)and 0 or a.state)local d=(b.state==2)and 10 or((b.
state==3)and 0 or b.state)if c~=d then return c>d end return a.id<b.id end)return b end function getAchievementData(a,b)
local c=a.achievementReader:getRowById(b)a:dataTip("成就数据 "..b,c)return c or{}end function getAchievementRecordNum(a,b)
return a._data.achievement_list[tostring(b)]end function getAllAchievementData(a)local b={}local c=a.achievementReader:
getAllIds()for d,e in ipairs(c)do b[d]=a.achievementReader:getRowById(e)b[d].recordNum=a:getAchievementRecordNum(e)end
return b end function getRankConfig(a,b,c)local d=a.rankReader:getIdsByConditionStr(string.format('rankType = "%d"',
tonumber(b)))or{}if c==nil then local e={}for f=1,#d do e[f]=a.rankReader:getRowById(d[f])end return e end return a.
rankReader:getRowById(d[tonumber(c)])end function getRankReward(a,b,c)if c and c==0 then return{}end local d=c or 9999
local e={}local f=0 local g=a:getRankConfig(b)for h,i in ipairs(g)do if d<=i.rank[#i.rank]then e=i.reward f=i.id break
end end a:dataTip(string.format("第 %d 名可获得的奖励配置 id=%d",d,f),e)return e end function getMyRankData(a,b)return a.
_myRankData[tonumber(b)]or{}end function getRankIdList(a,b)local c={}local d=1 if tonumber(b)==1 then d=a.
_lenScoreRankList elseif tonumber(b)==2 then d=a._lenPowerRankList end for e=1,d do c[e]=b end return c end function
getPlayerDataByRank(a,b,c)return a._rankListData[tonumber(b)][tostring(c)]or{}end function recvTaskReward(a,b)a._data.
task_list[tostring(b)].status=3 a:refreshRedpoint()end function buyRechargeReward(a,b)a._data=type(a._data)=="table"and a._data or{}a._data.gift_list=type(a._data.gift_list)=="table"and a._data.gift_list or{}local c=tonumber(a._data.gift_list[
tostring(b)])or 0 a._data.gift_list[tostring(b)]=c+1 end function checkErrorStr(a,b)if b==nil then return false end if type(b)
=="string"then a:dataTip("当前错误码",{b})if b=="no team"then g.alertSuspend:showAlert(lang("translate_3840"))elseif b==
"not open"then g.alertSuspend:showAlert(lang("ui_1718"))end return false end return true end _B(_M,"getTimeStrBySec",
1049,"_onTimerHandler",2)function _onTimerComplete(a)a:dataTip("倒计时结束，进入排行展示阶段")g.timerManager:removeTimer(a._timerId)a.
_timerId=-1 if a._stateShowNote then sendNotification(g.noteConst[a._stateShowNote])end end _B(_M,"dataTip",103)end)_R(
"game/gamedata/base/BaseArtifactEquipData",function(...)module(...,_SC"BindableData",_PS)AttrConst=_RC"AttrConst"
function ctor(a,...)super.ctor(a,...)a.attrList={}a.attrShowMap={}if a._mapField then a[a._mapField]={}end if a._initAttrMapInCtor then a.attrMap={}end end _B(_M,"methodName",3315)function toString(a)return a._toStringName or"BaseArtifactEquipData"end _B(_M,
"getOpenSwitchEnums",2427)function _initArtifactItems(a)local b={}local c=g.databaseManager[a._infoReaderKey]local d=c:
getAllIds()for e,f in ipairs(d)do local h=a._itemClass:new()h:setDBItem(c:getRowById(f))b[f]=h end a[a._mapField]=b
return b end _B(_M,"getAttr",2767,"setCalculateFlag",114)function saveAsShowValue(a,b,c,d)local e={}for f,h in pairs(c)
do g.attrUtil:addAttr(e,f,h)end g.attrUtil:addAttrs(e,d)for i,j in pairs(e)do e[i]=math.floor(j)end local k=g.attrUtil:
getAttrList(e)if a._sortShowValueList then table.sort(k,function(a,b)return math.abs(a[1]-111)<math.abs(b[1]-111)end)end
b.attrShowMap=k end _B(_M,"calculateUnionAttr",3768)function calculateUnionMap(a)a.unionMap={}a.unionMapShow={}a.
unionMapShowAll={}for b,c in ipairs(g.databaseManager.statueUnionReader:getAllIds())do local d=g.databaseManager.
statueUnionReader:getRowById(c)local e=true for f,h in ipairs(type(d and d.use_ids)=="table"and d.use_ids or{})do local
i=a:getStatueById(h[1])if not i or(tonumber(i.level)or 0)<(tonumber(h[2])or 0)then e=false end end if d then table.
insert(a.unionMapShowAll,{reader=d,flag=e})end for j,k in ipairs(type(d and d.add_ids)=="table"and d.add_ids or{})do a.
unionMap[k]=a.unionMap[k]or{}a.unionMapShow[k]=a.unionMapShow[k]or{}table.insert(a.unionMapShow[k],{reader=d,flag=e})end
if e and d then for l,m in ipairs(type(d.add_ids)=="table"and d.add_ids or{})do g.attrUtil:addAttrs(a.unionMap[m],d.
base_ids_per)end end end end function getReds(a)local b={}for c,d in ipairs(a[a._redsGetterMethod](a))do b[c]=d:getRed()
end return b end function checkRedPoint(a,b)if not b and not a.isok then return end local c=false for d,e in ipairs(a[a.
_mapField])do if e:checkRedPoint()then c=true end end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst[a._upgradeMenuNoteKey],isShow=c})end end)_R("game/gamedata/base/BaseCeremonyActivityData",function(...)module(
...,_SC"BindableData",_PS)AdRpNode=_RS"redPoint.AdRpNode"function ctor(a)super.ctor(a)a.level=0 a.exp=0 a.buyExpNum=0 a.isAdvanced=false a.discountPack=false a.rechargeGold=0 a.rewardList={}a.taskList={}end function methodName(
a)if a._csMethodConst then return g.netConst[a._csMethodConst]end return super.methodName(a)end function
_initCeremonyCore(a,b,c,d)a:push2FixedTimeRefreshNoDelay()a.isOpen=b.isOpen a.isAdvanced=b.isAdvanced a.buyExpNum=b.
buyExpNum a.discountPack=b.discountPack a.rechargeGold=b.rechargeGold local e={}local f={}local h={}for i,j in ipairs(b.
reward1)do f[j]=true end for k,l in ipairs(b.reward2)do h[l]=true end for m,n in ipairs(c:getAllIds())do e[m]={id=n,
reward1=(f[n]or false),reward2=(h[n]or false),sData=c:getRowById(m),}end a.rewardList=e local o={}local p={}for q,r in
ipairs(b.task)do p[r.id]=r r.sData=d:getRowById(r.id)end for s,t in ipairs(d:getAllIds())do if p[t]then o[s]=p[t]else o[
s]={id=s,progress=0,gotten=false,sData=d:getRowById(s)}end end a.taskList=o a:initRedPData()if a._hasTimeData then a:
initTimeData()end a:setExp(b.exp)g.network:regPushCallback(g.netConst.SC_ACTIVITY_TKCEREMONY_ADD_EXTRA_EXP,function(b)a:
onGetExtraExp(b)end)g.network:regPushCallback(g.netConst.SC_ACTIVITY_TKCEREMONY_ON_RECHARGE,function(b)a:onRecharge(b)
end)g.network:regPushCallback(g.netConst.SC_ACTIVITY_TKCEREMONY_REFRESH_TASK,function(b)a:onRefreshTask(b)end)a.redPoint
.allRedP:getState()end function fixedTimeRefreshNoDelay(a)a.buyExpNum=0 sendNotification(g.noteConst.
NOTE_TKCEREMONY_BUY_EXP_REFRESH)end function onGetExtraExp(a,b)a:setExp(b.exp)if b.notice then g.alertSuspend:showAlert(
a.config.rechargeExp_limit_tips)end sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)end function onRecharge(a,b)a.
rechargeGold=b if not a.isAdvanced and a.rechargeGold>=a.config.recharge_gold[a.config.open_reward]then a.isAdvanced=
true end a.redPoint.rechargePackRedP:refreshState()sendNotification(g.noteConst.NOTE_TKCEREMONY_DISCOUNT_PACK_CHG)end
function onRefreshTask(a,b)local c=g.databaseManager.actTKCeremonyTaskRD for d,e in ipairs(b)do a.taskList[e.id]=e e.
sData=c:getRowById(e.id)end a.redPoint.taskRedP:refreshState()sendNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG)end
function calculateLevel(a)local b=a.level for c=b+1,#a.rewardList do if a.exp>=a.rewardList[c].sData.activity_exp then a
.level=c else break end end if b~=a.level then a.redPoint.rewardRedP:refreshState()end end function initRedPData(a)a.
redPoint={}local b=a.redPoint b.rewardRedP=a.AdRpNode:new()b.rewardRedP:setLeafCheckCallback(function()if a.
_disableRedPoint then return false end for b,c in ipairs(a.rewardList)do if a.level>=c.id then if not c.reward1 or(a.
isAdvanced and not c.reward2)then return true end end end return false end)b.taskRedP=a.AdRpNode:new()b.taskRedP:
setLeafCheckCallback(function()if a._disableRedPoint then return false end for b,c in ipairs(a.taskList)do if not c.
gotten and c.progress>=c.sData.num then return true end end return false end)b.taskRedP:setChangeCallback(function()
sendNotification(g.noteConst.NOTE_TKCEREMONY_REFRESH_REDP)end)b.rechargePackRedP=a.AdRpNode:new()b.rechargePackRedP:
setLeafCheckCallback(function()if a._disableRedPoint then return false end local b=a.rechargeGold for c,d in ipairs(a.
config.recharge_gold)do if b>=d and not a.discountPack[c]then return true end end return false end)b.rechargePackRedP:
setChangeCallback(function()sendNotification(g.noteConst.NOTE_TKCEREMONY_REFRESH_REDP)end)b.allRedP=a.AdRpNode:new()b.
allRedP:addChild(b.rewardRedP)b.allRedP:addChild(b.taskRedP)b.allRedP:addChild(b.rechargePackRedP)b.allRedP:
setChangeCallback(function(b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst[a.
_mainMenuRedKey],isShow=b,isAct=true,})end)end function getActExp(a)return a.exp or 0 end function setExp(a,b)a.exp=b a:
calculateLevel()end end)_R("game/gamedata/base/BaseCollectionBookData",function(...)module(...,_SC"BindableData",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"ItemConsts=_RC"ItemConsts"RpNode=_RS"redPoint.RpNode"function ctor(a)a.attrMap={}a.one_attrMap={}a.gift_attrMap={}a.outputMap={}a._suitData={}end function toString(a)return a._toStringName or
"BaseCollectionBookData"end _B(_M,"methodName",1587)function methodArgs(a)return{a._bookArgKey}end _B(_M,
"getOpenSwitchEnums",2144)function _getBookReader(a)return g.databaseManager[a._bookReaderKey]end function
_getBookStarReader(a)return g.databaseManager[a._bookStarReaderKey]end function _getBookGiftReader(a)return g.
databaseManager[a._bookGiftReaderKey]end function parseData(a,b)if type(b)~="table"then return end local c={}local d={}
local e={}local f=a:_getBookReader()local h=f:getAllIds()local i=a._tidField local j=(a._useServerProgress and type(b.
va_progress)=="table")and b.va_progress or{}if a._onBeforeParseLoop then a:_onBeforeParseLoop(b)end for k,l in ipairs(h)
do local m=f:getRowById(l)if a._hasStarSystem~=false then d[k]={id=l,isAct=false,star=(j[tostring(k)]or 0),attrMap={}}
else d[k]={id=l,isAct=false}end d[k][i]=m[i]if a._enableRedPoint then local n=RpNode:new()n:setLeafCheckCallback(
function()return a:getCanStarUp(a._suitData[k])end)e[k]=n end for o,p in ipairs(m[i])do if c[p]then table.insert(c[p].
bookIds,l)else c[p]={bookIds={l},isHave=false}end end end for q,r in ipairs(type(b.va_tids)=="table"and b.va_tids or{})
do if c[r]then c[r].isHave=true end end for s,t in ipairs(d)do local u=true for v,w in ipairs(t[i])do if not c[w].isHave
then u=false break end end if u then t.isAct=true end end if a._hasStarSystem~=false then a._resetCount=a.
_forceZeroResetCount and 0 or b.reset_count a._redPoint=e end a[a._dataMapField]=c a._suitData=d if a._onAfterSuitInit
then a:_onAfterSuitInit(b)end if a._enableRedPoint and a._rootRedField then local x=RpNode:new()for y,z in ipairs(e)do x
:addChild(z)end a[a._rootRedField]=x end a:_calculateAttr()if a._enableStarGiftOnParse then a:_calculateStarGiftAttr()
end if a._bagChangeHandlerName then regNotification(g.noteConst.BAG_DATA_CHANGE,a[a._bagChangeHandlerName],a)end if a.
_enableRedPoint and a._rootRedField then a[a._rootRedField]:getState()a:push2FixedTimeRefreshData()end end function
fixedTimeRefreshData(a,b)if a._refreshResetNoteConst then if b["wday"]==1 then a._resetCount=0 end sendNotification(g.
noteConst[a._refreshResetNoteConst])end end function _calculateAttr(a)a.attrMap={}a.outputMap={}local b=a:
_getBookReader()local c=a._tidField local d=a[a._dataMapField]if a._hasStarSystem==false then for e,f in ipairs(a.
_suitData)do local g=b:getRowById(f.id)local h=0 for i,j in ipairs(g[c])do if d[j].isHave then h=h+1 a:_addAttrs(g[
"attr"..i],a.attrMap)end end if h==#g[c]then a:_addAttrs(g["suit_attr"],a.attrMap)local k=b:getOutputData(f.id)a:
_addOutputs(k,a.outputMap)end end return end for l,m in ipairs(a._suitData)do local n=b:getRowById(m.id)local o=0 for p,
q in ipairs(n[c])do if d[q].isHave then o=o+1 a:_addAttrs(n["attr"..p],a.one_attrMap)end end if o==#n[c]then a:
calculateItemAttr(m)a:_combineAttrs(m.attrMap,a.attrMap)local r=b:getOutputData(m.id)a:_addOutputs(r,a.outputMap)end end
a:_combineAttrs(a.one_attrMap,a.attrMap)end function calculateItemAttr(a,b)local c=a:_getBookReader()local d=c:
getRowById(b.id)local e={}a:_addAttrs(d["suit_attr"],e)local f=d[a._starConsumeField]local g=a:_getBookStarReader()for h
=1,b.star do local i=g:getRowById(f[h])a:_addAttrs(i["star_suit_attr"],e)end b.attrMap=e end function _addAttrs(a,b,c)
for d,e in ipairs(b)do a:_addAttr(e[1],e[2],c)end end function _combineAttrs(a,b,c)for d,e in pairs(b)do a:_addAttr(d,e,
c)end end _B(_M,"_addAttr",2891)function getAttr(a,b)if a._hasStarSystem==false then return a.attrMap[b]or 0 end return(
a.attrMap[b]or 0)+(a.gift_attrMap[b]or 0)end function _addOutputs(a,b,c)for d,e in ipairs(b)do a:_addOutput(e[1],e[2],c)
end end _B(_M,"_addOutput",2891,"getOutput",1048)function _handleNewItemsMap(a,b)if not b then return end local c=a[a.
_dataMapField]local d=a:_getBookReader()local e=a._tidField for f,g in pairs(b)do if c[f]and not c[f].isHave then local
h=c[f]h.isHave=true for i,j in ipairs(h.bookIds)do local k=d:getRowById(j)local l=0 for m,n in ipairs(k[e])do if c[n].
isHave then l=l+1 end end if l==#k[e]then local o=a._suitData[j]o.isAct=true if a._hasStarSystem~=false then a:
calculateItemAttr(o)end end end a:_addBookBonusCommon(f)end end end function _addBookBonusCommon(a,b)local c=a:
_getBookReader()local d=g.attrUtil local e={}local f={}local h={}local i=nil local j=a[a._dataMapField]local k=a.
_tidField for l,m in ipairs(j[b].bookIds)do local n=c:getRowById(m)local o=0 for p,q in ipairs(n[k])do if j[q].isHave
then o=o+1 end if b==q then d:addAttrs(e,n["attr"..p])d:addAttrs(a.attrMap,n["attr"..p])end end if o==#n[k]then d:
addAttrs(e,n["suit_attr"])d:addAttrs(a.attrMap,n["suit_attr"])local r=c:getOutputData(m)d:addAttrs(f,r)d:addAttrs(a.
outputMap,r)end if i then i=i.."、"..n["name"]else i=n["name"]end end local s={}for t,u in pairs(e)do table.insert(s,{t,u
})end for v,w in ipairs(d:getAttrList(f))do table.insert(h,string.format("%s +%d%%",g.bookBonusConst.OUTPUT_NAME[w[1]],w
[2]/100))end local x={bookList=s,extraList=h,bookName=i,title=a._bonusTitleKey}g.tipsManager:showAttributeChangeTips(x)
FormationTipUtil:showFcTip()end function createShowTable(a,b)local c={}for d,e in pairs(b)do table.insert(c,{d,e})end
return c end function _getFormationStarSum(a)local b=g.mainData.heroFormationData[a._formationStarSumMethod]return b(g.
mainData.heroFormationData)end function starUp(a,b,c,d)local e=a:_getBookReader():getRowById(b.id)local f=a:
_getBookStarReader():getRowById(e[a._starConsumeField][b.star+1])local h=true for i,j in ipairs(f.star_cost)do if a:
getAvailableNum(j[1])<j[2]then h=false end end if not h then g.alertSuspend:showAlert(lang("translate_749"))elseif a:
_getFormationStarSum()<f.formation_total_star_num then g.alertSuspend:showAlert(lang(a._formationStarAlertKey))else g.
network:sendMsg(g.netConst.CS_BOOK_STARUP,function(e,f)a:onStarUp(e,b.id,c,d)end,{a._bookArgKey,b.id})end end function
getCanStarUp(a,b)if a._requireActForStarUp and b.isAct==false then return false end local c=a:_getBookReader():
getRowById(b.id)if b.star>=#(c[a._starConsumeField])then return false end local d=a:_getBookStarReader():getRowById(c[a.
_starConsumeField][b.star+1])local e=true for f,g in ipairs(d.star_cost)do if a:getAvailableNum(g[1])<g[2]then e=false
end end if a:_getFormationStarSum()<d.formation_total_star_num then e=false end return e end function onStarUp(a,b,c,d,e
)local f=a._suitData[c]f.star=f.star+1 a:_calculateAttr()if d then a:_calculateStarGiftAttr()end if a._onAfterStarUpHook
then a:_onAfterStarUpHook(f,d,e)return end g.moduleManager.close(g.panelNameConst[a._starUpPanelKey])for h,i in ipairs(a
._redPoint)do i:clearState()end sendNotification(g.noteConst[a._starUpNoteKey],c)local j if d then local k=function(...)
g.moduleManager.open(g.panelNameConst[a._unlockGiftPanelKey],d.id)end j={data=f,cb=k}else j={data=f}end g.moduleManager.
open(g.panelNameConst[a._starUpSuccessPanelKey],j)end function sendResetStar(a,b,c)local d=a:_getBookReader():
getRowById(b.id).reset_cost[1][3]if g.mainData.bagData:bagIsFullByBagReward(c)then g.alertSuspend:showAlert(lang(
"translate_1569"))elseif g.mainData.userdata.gold<d then g.alertSuspend:showAlert(lang("world_team_23"))else g.network:
sendMsg(g.netConst.CS_BOOK_RESET_STAR,function(e,f)a:onSendResetStar(e,b.id,c,d)end,{a._bookArgKey,b.id})end end
function onSendResetStar(a,b,c,d,e)a._resetCount=a._resetCount+1 g.mainData.userdata:delGoldRecharge(e)local f=a.
_suitData[c]f.star=0 a:_calculateAttr()a:_calculateStarGiftAttr()if a._onAfterResetStarHook then a:
_onAfterResetStarHook()end for h,i in ipairs(a._redPoint)do i:clearState()end g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,d)sendNotification(g.noteConst[a._starUpNoteKey],c)g.moduleManager.close(g.panelNameConst[a.
_resetPanelKey])FormationTipUtil:showFcTip()end function _calculateStarGiftAttr(a)a.gift_attrMap={}local b=0 for c,d in
ipairs(a._suitData)do b=b+d.star end local e=a:_getBookGiftReader():getRowById(1)local f=0 for h=1,#e.star_num do if b<e
.star_num[h]then break end f=h end for i=1,f do local j=g.databaseManager.herogiftReader:getRowById(e.star_gift[i])a:
_addAttrs(j["attri_ids"],a.gift_attrMap)end end function getUnlockGift(a,b)local c=a:_getBookGiftReader():getRowById(1)
local d=0 for e=1,#c.star_num do if b<c.star_num[e]then break elseif b==c.star_num[e]then d=c.star_gift[e]end end if d~=
0 then return g.databaseManager.herogiftReader:getRowById(d)end end function getAvailableNum(a,b)local c=g.itemFactory:
getItemTypeByTid(b)if a._availItemTypeKey and c==g.itemConsts[a._availItemTypeKey]then local d=g.mainData.bagData:
getItemByTempId(b)local e=0 for f,h in ipairs(d)do if a:_isBagItemUnmodified(h)then e=e+h.num end end return e end
return g.mainData.bagData:getNumByTempId(b)end function _isBagItemUnmodified(a,b)return b.reinforce_exp==0 end function
getRedState(a)if a._rootRedField and a[a._rootRedField]then return a[a._rootRedField]:getState()end if a.
_redDefaultFalse then return false end end function clearAllRedP(a)if a._redPoint then for b,c in ipairs(a._redPoint)do
c:clearState()end end end end)_R("game/gamedata/base/BaseContestData",function()return function(...)module(...,seeall(
"core.BindableData"),package.seeall)_begainTime=nil _contestStateMap=nil cruStateDto=nil _herosMap=nil myPos=nil sess=
nil power=nil updatePowerTime=nil _supportMap=nil _get32RecordData=nil _fight32Time=nil _heroPromotionData=nil
_heroSupportData=nil function _db(self)return self._isTM and(g.databaseManager_TM or g.databaseManager)or g.
databaseManager end function _netConst(self)return self._isTM and(g.netConst_TM or g.netConst)or g.netConst end function
_noteConst(self)return self._isTM and(g.noteConst_TM or g.noteConst)or g.noteConst end function _getConst(self)return
self[self._constField]end function _getStateDtoClass(self)return self[self._stateDtoField]end function _getHeroDtoClass(
self)return self[self._heroDtoField]end function _getPromotionDtoClass(self)return self[self._promotionDtoField]end
function getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_133}end function ctor(self)super.ctor(self)self.myPos=self.myPos or 0 self._herosMap=self._herosMap or{}self._contestStateMap=self._contestStateMap or{}self._supportMap=self._supportMap or{}end function _initContestState(self,begianTime)self._contestStateMap=self.
_contestStateMap or{}local arsg={begainTime=begianTime}local constTbl=self:_getConst()local stateCls=self:
_getStateDtoClass()for _,v in pairs(constTbl.CONTEST_TIME_GETSTATES)do local dto=self._contestStateMap[v]if not dto then
dto=stateCls:new()self._contestStateMap[v]=dto end arsg.state=v dto:setData(arsg)end end function
_resolveCurrentStateDto(self,rawData)self.cruStateDto=nil for _,v in pairs(self._contestStateMap)do v:printString()if v:
isInStateTime()then self.cruStateDto=v break end end if not self.cruStateDto then LuaAssert(rawData,"擂台赛开始时间有误")return
false end return true end function _addTrigerTimer(self)if self._trigerTimer then return end local leastTime,timeState=
self.cruStateDto:getLeastTime()if leastTime==nil then self:csGetInfo()else self._leastTime=leastTime+(self._isTM and 0
or 5)self._timeState=timeState local perSecCb=function()self._leastTime=self._leastTime-1 end local endCB=function()self
:_trigerTimerEndCb()end self._trigerTimer=g.timerManager:addTimer(1,perSecCb,endCB,self._leastTime,nil,nil,0)end end
function _isPromotionStateVal(self,st)local c=self:_getConst()return(c.CONTEST_TIME_STATE_GET32_1~=nil and st==c.
CONTEST_TIME_STATE_GET32_1)or st==c.CONTEST_TIME_STATE_GET16 or st==c.CONTEST_TIME_STATE_GET8 or st==c.
CONTEST_TIME_STATE_GET4 or st==c.CONTEST_TIME_STATE_GET2 or st==c.CONTEST_TIME_STATE_GET1 end function
_trigerTimerEndCb(self)self:_removeTrigerTimer()local c=self:_getConst()if self._timeState==c.CONTEST_STATE_TIME1 then
Logger.showTrace("=====预开始时间阶段结束")self:_addTrigerTimer()self:sendNoteToRoyalCity()elseif self._timeState==c.
CONTEST_STATE_TIME2 then if self.cruStateDto.state==c.CONTEST_TIME_STATE_GET32 then Logger.showTrace("=====海选赛结束")self:
_addTrigerTimer()sendNotification(self:_noteConst().NOTE_CONTEST_FINISH)self:sendNoteToRoyalCity()elseif self.
cruStateDto.state==c.CONTEST_TIME_STATE_END then if self.cruStateDto:isDeLayFinish()then self:_addTrigerTimer()self:
sendNoteToRoyalCity()else self:_toNextSate()end else Logger.showTrace("=====晋级赛结束")self:_csPromotionInfo(function()if
self.cruStateDto:isDeLayFinish()then self:_addTrigerTimer()sendNotification(self:_getPromotionFinishNote())self:
sendNoteToRoyalCity()else self:_toNextSate()end end)end elseif self._timeState==c.CONTEST_STATE_TIME3 then self:
_toNextSate()end end function _toNextSate(self)local nextState=self.cruStateDto.linkNextState local c=self:_getConst()if
nextState==c.CONTEST_TIME_STATE_GET32 then self:_cleanData()self:csGetInfo(function()sendNotification(self:
_getDelayFinishNote())self:sendNoteToRoyalCity()end)else self.cruStateDto=self._contestStateMap[nextState]self:
_addTrigerTimer()sendNotification(self:_getDelayFinishNote())self:sendNoteToRoyalCity()end end function _cleanData(self)
self._heroPromotionData=nil self._herosMap=nil self._heroSupportData=nil end function _removeTrigerTimer(self)if self.
_trigerTimer then g.timerManager:removeTimer(self._trigerTimer)self._trigerTimer=nil end end function csGetInfo(self,
endCallback)if self._csGetInfoTag then return end self._csGetInfoTag=true g.network:sendMsg(self:methodName(),function(
ret,args)self:parseData(ret)if endCallback then endCallback()end self._csGetInfoTag=false end,{})end function
getCruStateDto(self)return self.cruStateDto end function isPromotioning(self)if self.cruStateDto~=nil and self:
_isPromotionStateVal(self.cruStateDto.state)then return self.cruStateDto:isPromoting()end return false end function
getTimerDesc(self)if self.cruStateDto==nil then return self._leastTime,nil end local itemdata=self.cruStateDto:
getStateTimeDataByState(self._timeState)return self._leastTime,itemdata end function getTimeState(self)return self.
_timeState end function chllenge32Success(self,pos,challenge_time)if self.myPos==-1 then self.myPos=pos end self.
_fight32Time=challenge_time or self._fight32Time end function getMyPos(self)return self.myPos end function
getFight32Time(self)return self._fight32Time end function setHeroData(self,ret)self._herosMap=self._herosMap or{}local
heroCls=self:_getHeroDtoClass()local st32=self:_getConst().CONTEST_TIME_STATE_GET32 for index,v in pairs(ret)do local
pos=tonumber(index)if not self._herosMap[pos]then self._herosMap[pos]=heroCls:new()end self._herosMap[pos]:setData(v,pos
,st32)end end function getHeroData(self)return self._herosMap end function getMyHeroDto(self)if self._herosMap and self.
_herosMap[self.myPos]then return self._herosMap[self.myPos]end end function setGet32RecordData(self,ret)self.
_get32RecordData={}local heroCls=self:_getHeroDtoClass()for _,v in pairs(ret)do local dto=heroCls:new()dto:
setDataForRecord(v)table.insert(self._get32RecordData,dto)end end function get32RecordData(self)return self.
_get32RecordData end function isCanSupport(self,state)local dto=self._contestStateMap[state]if not dto then return true
end return dto:isCanSupport()end function cruIsCanSupportState(self)if self.cruStateDto==nil then return false end local
tb=self:_getConst().CONTEST_CAN_ZHUWEI for _,v in pairs(tb)do if v==self.cruStateDto.state then return true end end
return false end function isInSupportTime(self)if not self:contestIsOpen()or self.cruStateDto==nil then return false end
if self:cruIsCanSupportState()and self:isCanSupport(self.cruStateDto.state)then return true end return false end
function isInGoingTime(self)if not self:contestIsOpen()or self.cruStateDto==nil then return false end return self.
cruStateDto.state~=self:_getConst().CONTEST_TIME_STATE_END end function checkRedPoint(self)if not self:contestIsOpen()
then return false end local lastOpenTime=g.mainData.configData:getConfig(self._openConfigKey)if not lastOpenTime then
return true end if g.timeUtil:checkTimeIsToday(lastOpenTime)then return false end return true end function
sendNoteToRoyalCity(self)sendNotification(g.noteConst.NOTE_ROYAL_BUILDS_STAGE_CHANGE)end end end,true)_R(
"game/gamedata/base/BaseCrossTournamentData",function(...)module(...,_SC"BindableData",_PS)statusTimeMap={}existTb={}
_power_update_time=nil _register_time=nil _worship_time=nil _tops_user=nil function ctor(a,...)super.ctor(a,...)a.
statusTimeMap={}a.existTb={}end _B(_M,"getOpenSwitchEnums",2427,"methodName",1587)function toString(a)return a.
_toStringName or"BaseCrossTournamentData"end function fixedTimeRefreshData(a)a:initInRoundTimer()end function
_loadStatusTimeFromReader(a,b)a.statusTimeMap=b:getStatusTimeMap()a.existTb=b:getExistTb()a.sign_begin=a.statusTimeMap[2
]a.sign_end=a.statusTimeMap[3]end function setRound(a,b)a.round=b a:addTimer()sendNotification(g.noteConst.
SOLO_STATUS_CHANGE)end function getRound(a)return a.round end _B(_M,"_getEndRoundVal",9)function _getSignRoundVal(a)
return 2 end function checkIsEnd(a)return not(a.round and a.round>0 and a.round<a:_getEndRoundVal())end function
getTeamId(a)return a._team_id or 0 end function getRoomId(a)return a._room_id or 0 end function getPowerUpdateTime(a)
return a._power_update_time or 0 end function setPowerUpdateTime(a,b)a._power_update_time=b end function
getRegisterTime(a)return a._register_time or 0 end function setRegisterTime(a,b)a._register_time=b end function
getMobaiTime(a)return a._worship_time end function setMobaiTime(a,b)a._worship_time=b end function getTopsUser(a)return
a._tops_user end _B(_M,"removeTimer",2561)function _removeTimer(a)a:removeTimer()end function removeInRoundTimer(a)if a.
_in_round_timer then g.timerManager:removeTimer(a._in_round_timer)a._in_round_timer=nil end end function
removeSignTimer(a)if a._sign_timer then g.timerManager:removeTimer(a._sign_timer)a._sign_timer=nil end end function
_regDelayedServerRewardPush(a,b,c)g.network:regPushCallback(b,function(a,b)math.randomseed(os.clock())local d=math.
random(1,60)local e=nil local f=function()if e then g.timerManager:removeTimer(e)end e=nil g.network:sendMsg(c,function(
)end,{})end e=g.timerManager:addTimer(d,nil,f,1)end,{})end function _scheduleTodayWindowTimer(a,b)a:removeInRoundTimer()
local c=a.existTb[1]local d=a.existTb[2]local e=g.timeManager:getServerTime()if c>e then if g.timeUtil:checkTimeIsToday(
c)then a._in_round_timer=g.timerManager:addTimer(c-e,nil,b,1)end elseif d>e then if g.timeUtil:checkTimeIsToday(d)then a
._in_round_timer=g.timerManager:addTimer(d-e,nil,b,1)end end end function _scheduleSignEndTimer(a,b,c)a:removeSignTimer(
)local d=function()a:removeSignTimer()a:updateRedState()sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst[c]})end local e=g.timeManager:getServerTime()local f=a.sign_begin+b if e>=a.sign_begin and e<f then a.
_sign_timer=g.timerManager:addTimer(f-e,nil,d,1)end end end)_R("game/gamedata/base/BaseDefeatCopyData",function(...)
module(...,_SC"BindableData",_PS)function toString(a)return a._toStringName or"BaseDefeatCopyData"end function ctor(a)
super.ctor(a)a.win_chapter=0 a.defeat_num=0 a.buy_num=0 a.isTimeRefresh=false end function methodName(a)return a.
_csMethodLiteral or""end function parseData(a,b)if type(b)~="table"then return end a.data=b a.win_chapter=b.win_chapter
a.defeat_num=b.defeat_num a.buy_num=b.buy_num a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a.
win_chapter=0 a.defeat_num=0 a.buy_num=0 a.isTimeRefresh=not a.isTimeRefresh end _B(_M,"setData",2298)function
_getConfigRow(a)return g.databaseManager[a._configReaderKey]:getRowById(1)end function defeatTimes(a)local b=a:
_getConfigRow().defeat_times return b+a.buy_num-a.defeat_num end _B(_M,"addBuyNum",1038)function addDefeatNum(a)a.
defeat_num=a.defeat_num+1 end function getRedPoint(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst[a.
_openSwitchNode])==false then return false end if a._checkOpenInRed and not a:checkIsOpen()then return false end if a.
win_chapter>=4 then return false end if a:defeatTimes()>0 then return true end return false end _B(_M,
"getOpenSwitchEnums",2144)end)
