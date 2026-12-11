local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm local
_RS=_P.rs local _RC=_P.rc local _RD=_P.rd _R("game/gamedata/base/BaseFestivalActivityData",function(...)module(...,_SC
"BindableData",_PS)function ctor(a)a.info={}a.info_changed=false end _B(_M,"methodName",1587)function
getOpenSwitchEnums(a)if a._openSwitchNode then return{g.openSwitchConst[a._openSwitchNode]}end return super.
getOpenSwitchEnums(a)end _B(_M,"getInfoChanged",87)function getData(a)if a._staticReaderKey then return g.
databaseManager[a._staticReaderKey]end a.data=a.data or g.festivalManager:getDb(g.festivalConst[a._festivalConst])return
a.data end _B(_M,"getInfo",86,"setInfo",579)function getDbData(a)if a.dbDatas then return a.dbDatas end local b=a:getData()if not b then return{}end local c={}for d,e in ipairs(b:getAllIds())do table.insert(c,b:getRowById(e))end a.dbDatas=c return c end function getActStartTime(a)if a._useOpenServerWindow then local b=g.timeUtil:getSecondByString(g.openServerTime)return g.timeUtil:getToday0AmTimeStamp(b)end if a._timeFestivalConst then local b=g.festivalManager:getDb(g.festivalConst[a._timeFestivalConst])return b and b.startTime or 0 end local b=a:getData()return b and b.startTime or 0 end function getActEndTime(a)if a._useOpenServerWindow then local b=g.databaseManager.currentConfigReader[a._openServerDaysFn](g.databaseManager.currentConfigReader)return a:getActStartTime()+b*86400 end if a._timeFestivalConst then local b=g.festivalManager:getDb(g.festivalConst[a._timeFestivalConst])return b and b.endTime or 0 end local b=a:getData()return b and b.endTime or 0 end function _isOpenServerWindowActive(a)local b=g.
timeManager:getServerTime()local c=a:getActStartTime()local d=a:getActEndTime()local e=g.databaseManager.
currentConfigReader[a._openServerCfgFn](g.databaseManager.currentConfigReader)local f=g.timeUtil:getSecondByString2(e)if
g.timeUtil:getSecondByString(g.openServerTime)<f then return false end return c<b and b<d end function
_bindGoldRecharge(a,b)a.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:
bindSetter("gold_recharge_accum_all",a._rechargeChange,a)if b and not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)
then regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end end _B(_M,"_rechargeChange",2,
"onRechargeAccum",36)function fixedTimeRefreshData(a)a:resetState()a.info_changed=true end end)_R(
"game/gamedata/base/BaseLegionMemberData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"
_member_list=nil _all_member_num=nil _apply_list=nil _all_apply_num=nil _member_num_change=nil _apply_num_change=nil
_member_online_num=nil _apply_online_num=nil _B(_M,"_getConst",541)function _getLegionData(a)return g.mainData[a.
_legionDataKey]end _B(_M,"methodName",1587)function methodArgs(a)return{0,a:_getConst().PGGE_REQUEST_NUM}end function
toString(a)return a._toStringName or"BaseLegionMemberData"end function parseData(a,b)a._apply_list=a._apply_list or{}if
type(b)~="table"then return end a:addDataToList(a._apply_list,b.data)a._all_apply_num=#a._apply_list a:updateRedState()
end function resetData(a)a._member_list={}a._apply_list={}a._all_member_num=0 a._member_online_num=0 a._apply_online_num
=0 if not a:_getLegionData():getGuildID()then a._all_apply_num=0 a:updateRedState()end end function getApplyList(a)
return a._apply_list end function getMemberList(a)return a._member_list end _B(_M,"setAllMemberNum",1226)function
getAllMemberNum(a)return a._all_member_num end function getAllApplyNum(a)return a._all_apply_num end _B(_M,
"setAllApplyNum",2012)function getMemberOnlineNum(a)return a._member_online_num end function getApplyOnlineNum(a)return
a._apply_online_num end function _sortMemberByConst(a,b,c)local d=function(a,b)if a<b then return 1 elseif a>b then
return 2 end end local e=function(b,c)if b==c then return 0 end if a.ELDERS==b or a.ELDERS==c then if a.ELDERS==b then
return a.ORDINARY_MEMBER==c and 1 or d(b,c)else return a.ORDINARY_MEMBER==b and 2 or d(b,c)end end return d(b,c)end
local f=e(b["member_type"],c["member_type"])if 1==f then return true elseif 0==f then local g=tonumber(b["status"]or 0)
local h=tonumber(c["status"]or 0)if g==h then return b["fight_force"]>c["fight_force"]end return g<h elseif 2==f then
return false end end _B(_M,"sortApplyList",1261)function updateMemberList(a,b)a._member_list=a._member_list or{}a.
_member_online_num=a._member_online_num or 0 local c=a:addDataToList(a._member_list,b)table.sort(a._member_list,a.
sortMemberList)a._member_online_num=a._member_online_num+c end function updateApplyList(a,b)a._apply_list=a._apply_list
or{}a._apply_online_num=a._apply_online_num or 0 local c=a:addDataToList(a._apply_list,b)table.sort(a._apply_list,a.
sortApplyList)a._apply_online_num=a._apply_online_num+c end function _removeMemberAt(a,b,c)if b and b>0 then local d=
tonumber(c["status"]or 0)if a:_getConst().ON_LINE==d then a._member_online_num=math.max(a._member_online_num-1,0)end
table.remove(a._member_list,b)a._all_member_num=a._all_member_num-1 a._member_num_change=true end return b end function
_addMemberFromApplyAt(a,b)local c=0 if b and b>0 then local d=a:_getConst()local e={}for f,g in pairs(a._apply_list[b])
do e[f]=g end e.member_type=d.ORDINARY_MEMBER e.contri_point=0 e.contri_total=0 if a._setCanSignOnJoin then e.can_sign=
true end e.status=d.OFF_LINE table.insert(a._member_list,e)a._all_member_num=a._all_member_num+1 table.remove(a.
_apply_list,b)a._all_apply_num=a._all_apply_num-1 c=b a:updateRedState()a._member_num_change=true a._apply_num_change=
true end return c end function _removeApplyAt(a,b,c)local d=0 if b and b>0 then local e=tonumber(c["status"]or 0)if a:
_getConst().ON_LINE==e then a._apply_online_num=math.max(a._apply_online_num-1,0)end table.remove(a._apply_list,b)a.
_all_apply_num=a._all_apply_num-1 d=b a._apply_num_change=true end a:updateRedState()return d end _B(_M,"clearApplyList"
,1632)function _resetLeaderByIndices(a,b,c)local d=a:_getConst()local e={}if b and b>0 then a._member_list[b].
member_type=d.LEADER table.insert(e,b)end if c and c>0 then a._member_list[c].member_type=d.ORDINARY_MEMBER a:
_getLegionData():setGuildMemberType(d.ORDINARY_MEMBER)table.insert(e,c)end return e end function _appointAt(a,b,c)local
d={}if c and c>0 then a._member_list[c].member_type=b table.insert(d,c)end return d end function updateRedState(a)local
b=g.noteConst[a._memberRedNoteConst]sendNotification(b,{key=b,isShow=a:checkHasApply()})end function checkHasApply(a)
local b=a:_getLegionData()if not b:getGuildID()then return end if a._all_apply_num and a._all_apply_num>0 then local c=b
:getGuildMemberType()if g.databaseManager.clanPrivilegeReader:canAddmember(c)then return true end end end _B(_M,
"onRpNodeRootChange",3391,"creatRpNode",6180)end)_R("game/gamedata/base/BaseLegionScopeData",function(...)module(...,_SC
"BindableData",_PS)RpNode=_RS"redPoint.RpNode"_member_info=nil _info_data=nil _guild_id=nil _guild_name=nil
_guild_member_type=nil _guild_rejoin_cd=nil _guild_contribute=0 _guild_level=nil _guild_icon=nil _first_set=nil
_is_first_login=nil _legion_is_changed=nil _guild_remove_number=nil _guild_fight_force=nil _guild_build_change=nil
_guild_level_change=nil _guild_post_change=nil _guild_qq_change=nil _guild_icon_change=nil _guild_progress_change=nil
_B(_M,"_getConst",541,"methodName",1587)function toString(a)return a._toStringName or"BaseLegionScopeData"end _B(_M,
"getOpenSwitchEnums",2144)function ctor(a)super.ctor(a)if a.regScUpdateUser then a:regScUpdateUser()end end _B(_M,
"fixedTimeRefreshData",5552)function _initBaseMemberInfo(a,b,c)a._member_info={}a._member_info["guild_id"]=b.guild_id a.
_member_info["guild_name"]=b.guild_name a._member_info["guild_level"]=b.guild_level a._member_info["contri_total"]=b.
contri_total or 0 a._member_info["contri_type"]=b.contri_type or 0 a._member_info["guild_progress"]=tonumber(b.
guild_progress or 0)a._member_info["va_reward_type"]=a:initBuildBoxReward(b.va_reward_type)or{}a._member_info[
"contri_num"]=b.contri_num or 0 a._member_info["member_limit"]=b.member_limit or 0 if c then a._member_info[
"member_type"]=a:_getConst().LEADER a._member_info["rejoin_cd"]=0 a._member_info["guild_number"]=1 a:
setGuildIsFirstLogin(true)else a._member_info["member_type"]=b.member_type a._member_info["rejoin_cd"]=b.rejoin_cd a.
_member_info["contri_total"]=b.contri_total a._member_info["guild_number"]=b.member_num end a._guild_contribute=
tonumber(a._member_info.contri_total or 0)a:setGuildMemberType(a._member_info.member_type)a:setGuildId(a._member_info.
guild_id)a:setGuildJoinCD(a._member_info.rejoin_cd)a:setGuildName(a._member_info.guild_name)a:setGuildLevel(a.
_member_info.guild_level)a:setGuildNumber(a._member_info.guild_number)a:modifyGuildIcon(b.guild_icon)if a:getGuildID()
then a._member_info["guild_level"]=a._guild_level or 1 end a._guild_fight_force=b.fight_force end function
_backFromGuildScenes(a,b)local c=1 while b[c]do if g.moduleManager.getCurrentSceneName()==b[c]then g.moduleManager.
backScene()g.alertSuspend:showAlert(lang("legion_have_quit_legion"))end c=c+1 end end _B(_M,"initBuildBoxReward",3739,
"checkBuildBoxIsGeted",3738)function setGuildId(a,b)a._guild_id=b end _B(_M,"getGuildID",2227)function setGuildLevel(a,b
)a._guild_level=tonumber(b)or 0 end function getGuildLevel(a)return tonumber(a._guild_level)or 0 end function setGuildMemberType(a,b)a.
_guild_member_type=b end _B(_M,"getGuildMemberType",741)function setGuildNumber(a,b)a._guild_number=b end _B(_M,
"getGuildNumber",742)function setGuildJoinCD(a,b)a._guild_rejoin_cd=b end _B(_M,"getGuildJoinCD",743)function
setGuildName(a,b)a._guild_name=b end function getGuildName(a)return a._guild_name end function setGuildRemoveNumber(a,b)
a._guild_remove_number=b end function getGuildRemoveNumber(a)return a._guild_remove_number end function
addGuildRemoveNumber(a,b)a._guild_remove_number=a._guild_remove_number or 0 if not b then return end a.
_guild_remove_number=a._guild_remove_number+b end function setGuildIsFirstLogin(a,b)a._is_first_login=b end function
getGuildFightForce(a)return a._guild_fight_force or 0 end function getGuildIsFirstLogin(a)return a._is_first_login end
function getGuildIconId(a)return a._guild_icon end _B(_M,"getImpeachNumber",1578,"setImpeachNumber",2170)function
addImpeachNum(a,b)if a._info_data and b then a._info_data["impeach_num"]=a:getImpeachNumber()+b end end function
getMemberInfo(a)return a._member_info end function pushGuildProgress(a,b)a._member_info=a._member_info or{}if b and b[1]
then a._member_info["guild_progress"]=b[1]a._guild_progress_change=true a:updateRedState()end end function
pushGuildImpeach(a,b)if a._info_data then a._info_data["impeach_num"]=b[1]sendNotification(g.noteConst[a.
_impeachNoteConst])end end _B(_M,"getGuildProgress",1579)function addGuildProgress(a,b)if a._member_info and b then a.
_member_info["guild_progress"]=a:getGuildProgress()+b a._guild_progress_change=true a:updateRedState()end end function
_initCommonInfoData(a,b)if type(b)~="table"then b={}end a._info_data={guild_level=tonumber(b.guild_level or 0),
guild_name=b.guild_name,guild_id=tonumber(b.guild_id),post=b.post or"",slogan=b.slogan or"",curr_exp=tonumber(b.curr_exp
or 0),member_num=tonumber(b.member_num or 0),member_limit=tonumber(b.member_limit or 0),contri_num=tonumber(b.contri_num
or 0),impeach_num=tonumber(b.impeach_num or 0),leader_name=b.leader_name,leader_utid=b.leader_utid,leader_level=b.
leader_level,create_time=b.create_time,status=b.status,contri_time=b.contri_time,fight_force_time=b.fight_force_time,}a:
setGuildIsFirstLogin(b["is_first_login"])if b.qq and tonumber(b.qq)and tonumber(b.qq)>0 then a._info_data.qq=b.qq end a.
_guild_level=a._info_data.guild_level a._guild_name=a._info_data.guild_name a._guild_id=a._info_data.guild_id a.
_guild_fight_force=b.fight_force a._guild_icon=b.guild_icon a._guild_number=b.member_num end function
setLegionIsChanged(a,b)a._legion_is_changed=b end function getLegionIsChanged(a)return a._legion_is_changed end _B(_M,
"getInfoData",55,"getMemberLimit",1299,"setBuildInfoData",2794,"getBuildInfoData",3624)function addGuildContribute(a,b)a
._guild_contribute=(a._guild_contribute or 0)+b if a._member_info then a._member_info["contri_total"]=a.
_guild_contribute end g.mainData.userdata:addGuildPoint(b)end function delGuildContributel(a,b)a._guild_contribute=(a.
_guild_contribute or 0)-b if a._member_info then a._member_info["contri_total"]=a._guild_contribute end g.mainData.
userdata:delGuildPoint(b)end _B(_M,"modifyPost",1496)function modifySlogan(a,b)a._info_data.slogan=b end _B(_M,
"modifyQQ",1497,"modifyGuildIcon",1233)function addCurrExp(a,b)if not b then return end a._info_data["curr_exp"]=a.
_info_data["curr_exp"]+b a:onUpgradeBuild(a:_getConst()[a._hallBuildIdKey])end _B(_M,"delCurrExp",3743,"checkCanUpgarde"
,6529)function onUpgradeBuild(a,b)local c=a:_getConst()[a._hallBuildIdKey]local d=a:checkCanUpgarde(b)while d do local e
=a:getBuildInfoData(b)local f=tonumber(e.level)e["level"]=f+1 if c==tonumber(b)then a._info_data["guild_level"]=f+1 a:
setGuildLevel(f+1)a._guild_level_change=true end local h=tonumber(g.databaseManager.clanBuildReader:getUpScore(b,f)or 0)
a:delCurrExp(h)a._guild_build_change=true d=a:checkCanUpgarde(b)end end function onGetBoxReward(a,b)if a._member_info
then a._member_info["va_reward_type"]=a._member_info["va_reward_type"]or{}a._member_info["va_reward_type"][b]=true a:
updateRedState()end end _B(_M,"onRpNodeRootChange",3391)function checkCanBuildContri(a)if not a:getGuildID()then return
false end local b=a:_getConst().UP_BUILD_LIMIT if a._info_data then if a._info_data["contri_num"]>=a._info_data[
"member_limit"]+b then return false end end local c=a._member_info and a._member_info["contri_type"]or 0 if c and
tonumber(c)>0 then return false end if a._member_info then if a._member_info["contri_num"]>=a._member_info[
"member_limit"]+b then return false end end return true end function creatRpNode(a)a.rpNode_root=RpNode:new()a.
rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_contri=RpNode:new()a.rpNode_contri:
setLeafCheckCallback(function()return a:checkCanBuildContri()end)a.rpNode_root:addChild(a.rpNode_contri)a.rpNode_root:
getState()end end)_R("game/gamedata/base/BaseMineData",function(...)module(...,_SC"BindableData",_PS)function toString(a
)return a._toStringName or"BaseMineData"end _B(_M,"methodName",1587,"getOpenSwitchEnums",2144)function onNewEnemyAppear(
a,b)a.bNewEnemy=true end function onBeAttackedNotice(a,b)a:setMineNotice(true)end function setMineNotice(a,b)a.
mine_notice=b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst[a._campaignMenuKey]})end function
setRedPoint(a,b)a._isRedPoint=b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst[a.
_campaignMenuKey]})end function getMineNotice(a)if a._blockInAppleReview and g.SDKUtil.getAppleReviewState()then return
false end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst[a._openSwitchNode],false)then return a.
mine_notice end return false end function getRedPoint(a)if a.isok then return a._isRedPoint end return false end
function calMineFinishTime(a,b,c,d,e)return b+d*(c+1)+e end function _regMinePushCallbacks(a)g.network:regPushCallback(g
.netConst[a._beAttackedPushConst],function(b)a:onBeAttackedNotice(b)end)g.network:regPushCallback(g.netConst[a.
_newEnemyPushConst],function(b)a:onNewEnemyAppear(b)end)end end)_R("game/gamedata/base/BaseMultiCopyData",function(...)
module(...,_SC"BindableData",_PS)_copy_data=nil left_num=nil buy_num=nil function toString(a)return a._toStringName or
"BaseMultiCopyData"end _B(_M,"methodName",3315,"getOpenSwitchEnums",2427)function _getChapterReader(a)return g.
databaseManager[a._chapterReaderKey]end function _createChapterDto(a)return a._chapterDtoClass:new()end function
parseData(a,b)a._copy_data={}if b then a.buy_num=b.buy_num a.left_num=b.left_num local c=a._vaCopyKey or"va_copy"local d
=b[c]or{}local e=false local f=0 for g,h in pairs(d)do g=tonumber(g)local i=a:_createChapterDto()i:setData(g,h)a.
_copy_data[g]=i e=true f=math.max(f,g)end if a._autoUnlockNextChapter~=false then local j=a:_getChapterReader()if not e
then local k=j:getNotRequiredChapter()for l,m in pairs(k)do local n=a:_createChapterDto()n:setData(m)a._copy_data[m]=n
end elseif f>0 then local o=j:getCopyChapterInfoById(f)if a:checkChapterIsPassed(f)and o.nextChapterId then local p=o.
nextChapterId local q=a:_createChapterDto()q:setData(p)a._copy_data[p]=q end end end else a.left_num=0 end a:
push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)if a._freeNumKey and a._limitNumKey then local b=g.
mainData.userdata.currentConfig local c=a.left_num+b[a._freeNumKey]if c>b[a._limitNumKey]then c=b[a._limitNumKey]end a.
left_num=c end a.buy_num=0 a:updateRedState()end function setStronghInfoByChapter(a,b,c)if b and c then local d=a:
getInfoByChapterId(b)if d then d:setStronghInfo(c)end end end function getLeftAttackTimes(a)return a.left_num end
function addAttackTimes(a,b)a.left_num=a.left_num-b a:updateRedState()end function getStronghInfoByChapter(a,b)local c=a
:getInfoByChapterId(b)if c then return c:getStronghInfo()end end function getStronghIdsByChapter(a,b)if a._copy_data and
a._copy_data[b]then return a._copy_data[b]["map_strongh_ids"]end end function getInfoByChapterId(a,b)if a._copy_data and
a._copy_data[b]then return a._copy_data[b]end end function checkChapterIsPassed(a,b)local c=a:getInfoByChapterId(b)if c
then return c:checkIsPassed()end end function checkChapterIsFinished(a,b)local c=a:getInfoByChapterId(b)if c then return
c:checkIsFinished()end end function checkHasBoxReward(a,b)local c=a:getInfoByChapterId(b)if c then return c:
checkHasBoxReward()end end function checkCanGetBoxByIndex(a,b,c)local d=a:getInfoByChapterId(b)if d then return d:
checkCanGetBoxByIndex(c)end end function successAttackChapter(a,b)if a:checkChapterIsPassed(b)then local c=a:
_getChapterReader():getRowById(b)local d=c["next_copy"]if d and not a._copy_data[d]then local e={star_num=0,prize={},
pass=false}local f=a:_createChapterDto()f:setData(d,e)a._copy_data[d]=f end end a:updateRedState()end function
isBoxRewardCanGet(a)local b=false if a._copy_data then for c,d in pairs(a._copy_data)do if a:checkChapterIsPassed(c)and
a:checkHasBoxReward(c)then b=true break end end end return b end function getShowRed(a)if a._requireIsOkForRed~=false
and not a.isok then return false end local b=a:isBoxRewardCanGet()if b then return b end local c=tonumber(a:
getLeftAttackTimes())or 0 if c>0 then return true end return false end _B(_M,"updateRedState",2)end)_R(
"game/gamedata/base/BaseSingleRechargeData",function(...)module(...,_SC"BindableData",_PS)_B(_M,"toString",46)function
ctor(a)a.reward={}if a._initDefaultFirstReward then a.reward["1"]={recharge_num=1,recieve_num=0}end a.isRechargeChange=
false end function methodName(a)return a._csMethodLiteral or""end function _rewardKey(a,b)return a._useStringRewardKey
and tostring(b)or b end function _currentTotalRechargeGold(a)if a._excludeMonthCard then return g.mainData.userdata:
getGoldRechargeNoMonthCard()end return g.mainData.userdata.gold_recharge_accum_all end _B(_M,"regBind",4929)function
onRechargeAccum(a,b)local c=b.data["num"]*10 a:addGoldChangeData(c)end function _rechargeChange(a)local b=a:
_currentTotalRechargeGold()local c=b-a.cur_recharge_goldNum a:setCurRechargeGoldNum(b)a:addGoldChangeData(c)end _B(_M,
"setCurRechargeGoldNum",574)function getRewardInfoById(a,b)local c=a:_rewardKey(b)if not a.reward[c]then a.reward[c]={
recharge_num=0,recieve_num=0}end a.reward[c]["recharge_num"]=a.reward[c]["recharge_num"]or 0 a.reward[c]["recieve_num"]=
a.reward[c]["recieve_num"]or 0 return a.reward[c]end function setRecieveNumById(a,b)local c=a:_rewardKey(b)if not a.
reward[c]then a.reward[c]={recharge_num=0,recieve_num=0}end a.reward[c]["recieve_num"]=a.reward[c]["recieve_num"]+1 end
function setRechargeNumById(a,b,c)local d=a:_rewardKey(b)if not a.reward[d]then a.reward[d]={recharge_num=0,recieve_num=
0}end a.reward[d]["recharge_num"]=(a.reward[d]["recharge_num"]or 0)+1 if c<a.reward[d]["recharge_num"]then a.reward[d][
"recharge_num"]=c return false end return true end function checkRedPoint(a)if not g.festivalManager:isOpen(g.
festivalConst[a._festivalConst])then return false end for b,c in ipairs(a:getDbdata())do local d=a:getRewardInfoById(c[
"id"])if d["recharge_num"]>d["recieve_num"]then return true end end return false end function getDbdata(a)if a.dateTab then return a.dateTab end a.db=g.festivalManager:getDb(g.festivalConst[a._festivalConst])if not a.db then return{}end local b=a.db:getAllIds()a.
dateTab={}for c,d in ipairs(b)do a.dateTab[c]=a.db:getRowById(d)end return a.dateTab end end)_R(
"game/gamedata/base/BaseSixYearActivityData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"
function toString(a)if a._className then return a._className end return super.toString(a)end function methodName(a)if a.
_csMethodLiteral then return a._csMethodLiteral end return a._csMethodConst and g.netConst[a._csMethodConst]or""end _B(
_M,"getActivityName",736,"isFunctionOpen",540,"isOpen",4513,"getDbReader",1338)function getWebDbData(a)return a:
getDbReader()end function getAllDbData(a)if a._tDBData then return a._tDBData end local b=a:getDbReader()if not b then return{}end a._tDBData={}for c,d in ipairs(b:getAllIds())do a._tDBData[#a._tDBData+1]=b:getRowById(d)end return a._tDBData end function getOpenTime(a)local b=a:getDbReader()return b and b.startTime or 0 end function getEndTime(a)local b=a:getDbReader()return b and b.endTime or 0 end function
checkIsShow(a)if not g.festivalManager:isOpen(a:getActivityName())then return false,lang("newYear_5")end if a.
_skipTimeWindowInCheckShow then return true end local b=g.timeManager:getServerTime()if b<a:getOpenTime()then return
false,lang("ui_1718")end if b>a:getEndTime()then return false,lang("newYear_5")end return true end function
onRpNodeRootChange(a,b)sendNotification(g.noteConst.ACT_SIX_YEAR_REFRESH_REDPOINT,{key=a:getActivityName(),isShow=b,})
end function creatRpNode(a)a.rpNode_root=a.RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:
onRpNodeRootChange(b)end)a.rpNode_root:setLeafCheckCallback(function()return a:showRedPoint()end)a:refreshStage()end _B(
_M,"getState",1782,"refreshStage",2130,"fixedTimeRefreshData",2)end)_R("game/gamedata/base/BaseStarActivityData",
function(...)module(...,_SC"BindableData",_PS)_B(_M,"toString",46,"methodName",1587)function _parseStarRows(a,b,c,d)if g
.SDKUtil.getAppleReviewState()or g.mainData.starLevelData:isopen()==false then return end if b==false then return end
local e={}a[a._dataField]=e local f=g.mainData.userdata.level local h=g.databaseManager[a._readerKey]local i=h:
getAllIds()for j=1,#i do local k=h:getRowById(j)k.receive_stat=0 e[j]=k if k.lv<=f then k.receive_stat=c(b,j,k)and-1 or
1 end if d then d(k)end end end function setReceiedState(a,b)a[a._dataField][b.id].receive_stat=-1 end function
resetLevelStat(a)local b=a[a._dataField]if b==nil then return end local c=g.mainData.userdata.level local d=g.
databaseManager[a._readerKey]:getAllIds()for e=1,#d do if b[e]~=nil and b[e].receive_stat==0 and b[e].lv<=c then b[e].
receive_stat=1 end end end function getActPriority(a)return g.databaseManager.activityStarReader:getNodePriorityById(g.
activityStarConst[a._starConstKey])end function getActConfig(a)return g.databaseManager.activityStarReader:getInfoById(g
.activityStarConst[a._starConstKey])end function showRedPoint(a)local b=a[a._dataField]if b==nil then return false end
for c,d in pairs(b)do if d.receive_stat==1 then return true end end return false end end)_R(
"game/gamedata/base/BaseSuperMapModeData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"
GiftDto=_RM"superMap.mapView.mapDto.giftDto.GiftDto"function ctor(a,...)super.ctor(a,...)a.itemBuyNum={}a.rank_list={{},{},{},{},{}}a.bf_index={}a.condidate={}a.promoted={}a.productData={}a.Condition={1,2,3}if a._regBuyPushInCtor then g.
network:regPushCallback(g.netConst[a._buyPushConst or"SC_CROSSGUILDWAR_BUYUPDATA"],function(b)a:_pushBuySuccessHandler(b
)end)end if a._initShowGuide then a.isShowGuide=true end end function toString(a)return a._toStringName or
"BaseSuperMapModeData"end function getOpenSwitchEnums(a)return{g.openSwitchConst[a._openSwitchNode or"NODE_17"]}end _B(
_M,"isFunctionOpen",8,"methodName",1587,"methodArgs",2)function parseData(a,b)if type(b)~="table"then return end a:
push2FixedTimeRefreshData()if a._dumpLabel then g.util.dump(b,a._dumpLabel)end a.status=b.status a.itemBuyNum=type(b.buy_item_num)=="table"and b.buy_item_num or(type(b.itemBuyNum)=="table"and b.itemBuyNum or{})a.Condition={1,2,3}a:setCondition(b)a.member_type=b.member_type or 3 a.condidate=b.condidate or{}a:
setPromotedList(b.promoted)a.bf_index={}if b.round~=nil then a.bf_index[b.round]=b.bf_index end a.rank_list={}for c=1,5
do a.rank_list[c]={}end if b.rank_list and b.rank_list.rank_list then a.rank_list[5]=b.rank_list.rank_list end if a.
_saveProceed~=false then a.proceed=b.proceed end end function parseGiftInfo(a,b)a.productData={}for c,d in pairs(b)do
local e={}for f,g in pairs(d)do e[tostring(f)]=GiftDto:new(g)end a.productData[tostring(c)]=e end if not a.rpNode_root
then a:creatRpNode()end end _B(_M,"getGiftDto",2795,"getTotalGainNum",4402,"getGainedNum",4950)function setGainSt(a,b,c)
local d=a.productData[b]if d and d[c]then d[c].can_recv=false end end function setSpeedUpCost(a,b)a.speed_up_cost=b end
function getSpeedUpCost(a)local b=g.databaseManager.clanContendReader:getRowById(2)return a.speed_up_cost or b.gold_walk
end _B(_M,"creatRpNode",4918,"onRpNodeRootChange",943)function isCheckClanCoinRedPoint(a)local b="3"return a:
getTotalGainNum(b)>a:getGainedNum(b)end _B(_M,"refreshStage",1308)function setBfIndex(a,b,c)a.bf_index[c]=b end function
getBfIndex(a,b)return a.bf_index[b]end function setLegionInfo(a,b)a.legionInfo=b end _B(_M,"getLegionInfo",4618)function
setCurPage(a,b)a.curPage=b end function getCurPage(a)return a.curPage end _B(_M,"getCondidateList",4343)function
setPromotedList(a,b)a.promoted={}if a._nestedPromotedList then for c,d in pairs(b or{})do for e,f in pairs(d)do for g,h
in ipairs(f)do a.promoted[#a.promoted+1]=h end end end else for i,j in pairs(b or{})do for k,l in ipairs(j)do a.promoted
[#a.promoted+1]=l end end end end _B(_M,"getromotedList",4344,"getSelfRankInfo",5011)function getRankList(a,b)return a.
rank_list[b]end function setRankList(a,b,c)a.rank_list[c]=b or{}end _B(_M,"isLeader",1219)function getCondition(a)return
a.Condition end _B(_M,"setCondition",5660)function canJoin(a)return a.status==4 end _B(_M,"getIsSign",2146)function
setIsSign(a)a.status=2 end _B(_M,"isConditionReach",5272)function getMatchConfigDB(a)return g.databaseManager[a.
_matchConfigReaderKey]:getRowById(a._matchConfigRowId or 1)end function _pushBuySuccessHandler(a,b)local c=function()if
a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if a._checkLimitTypeOnBuy then local c
=g.databaseManager.directRechargReader:getRowById(b.product_id)if b.buy_num and c.limit_type~=1 then a.itemBuyNum[
tostring(b.product_id)]=(a.itemBuyNum[tostring(b.product_id)]or 0)+b.buy_num end elseif b.buy_num then a.itemBuyNum[
tostring(b.product_id)]=(a.itemBuyNum[tostring(b.product_id)]or 0)+b.buy_num end if b.voucher_num>0 then g.alertManager:
showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return
end local d=a:getRechargeReward(b.product_id)g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.
panelNameConst.gainItemListInfoPanel,d)g.mainData.userdata:addVipExp(b.vip_exp)sendNotification(g.noteConst.
NOTE_DIRECT_RECHARGE_REFRESH)end a.delay_timer=g.timerManager:addTimer(.1,nil,c,1)end function getRechargeReward(a,b)
local c=g.databaseManager.directRechargReader:getRowById(b)return c["reward"]end function checkOnHookRedPoint(a,b)if not
b then b=a.proceed end if b.build_code~=3 then return false end local c=g.databaseManager.clanContendReader:getRowById(a
._onHookRowId or 1)local d=c.onHook_lowerLimit local e=g.timeManager:getServerTime()return math.floor((e-b.start_time)/d
)>0 end end)_R("game/gamedata/base/BaseSuperMapTaskData",function(...)module(...,_SC"BindableData",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"function ctor(a)super.ctor(a)a._taskTypeDatas={}a.taskDatas={}if a.
SuperMapNetwork then a.network=a.SuperMapNetwork:ins()end if a._taskNotifyPushConst then a.network:regPushCallback(g.
netConst[a._taskNotifyPushConst],function(b)a:taskNotify(b)end)end end function taskNotify(a,b)for c,d in pairs(b)do
local e=a:getTaskListByType(tonumber(c))for f,h in pairs(e)do local i=a:getTaskDataByTaskId(h["id"])i[1]=d end end
sendNotification(g[a._mapConstTableKey].CC_NOTE_MAP_TASK_RP)end _B(_M,"getOpenSwitchEnums",689)function isFunctionOpen(a
)if a._closeUserdataField then return not g.mainData.userdata[a._closeUserdataField]end return true end _B(_M,
"methodName",1587)function parseData(a,b)a.taskDatas=b a:updateRedState()end function getTaskDatas(a)return a.taskDatas
end function getTaskDataByTaskId(a,b)local c=tostring(b)if not a.taskDatas[c]then a.taskDatas[c]={0,0}end return a.
taskDatas[c]end _B(_M,"updateRedState",3488)function _getTaskReader(a)return g.databaseManager[a._taskReaderKey]end
function getSuperMapTaskRpState(a)if type(a.taskDatas)~="table"then return false end local b=a:_getTaskReader()for c,d
in pairs(a.taskDatas)do local e=b:getRowById(tonumber(c))if d[1]>=e["num"]and d[2]==0 then return true end end return
false end function getSuperMapTaskRpStateByType(a,b)if type(a.taskDatas)~="table"then return false end local c=a:
_getTaskReader()for d,e in pairs(a.taskDatas)do local f=c:getRowById(tonumber(d))if b==f["target_type"]and e[1]>=f["num"
]and e[2]==0 then return true end end return false end function getTaskListByType(a,b)if a._taskTypeDatas[b]then return
a._taskTypeDatas[b]end a._taskTypeDatas[b]={}local c=a:_getTaskReader()local d=c:getIdsByConditionStr(string.format(
'type = "%d"',b))for e,f in pairs(d)do table.insert(a._taskTypeDatas[b],c:getRowById(f))end return a._taskTypeDatas[b]
end end)_R("game/gamedata/hunshiTechData/HunshiTechAttrDto",function(...)module(...,seeall("lib.Class"),_PS)attrDbMap={}
_B(_M,"ctor",950)function initData(a,b)a.token_dto=b end _B(_M,"getAttrValue",4230,"getValueByAttrId",5683)function
getUpgradeAttrByAttrId(a,b)local c=0 for d=1,a.token_dto.curLevel do local e=a.token_dto.dbData["skill_attributes"..d]if
e and next(e)then c=c+a:getValueByAttrId()end end return c end _B(_M,"isInArr",4677)function getUpgradeAttrData(a,b)b=b
or a.token_dto.curLevel local c={}if b==0 then local d=a.token_dto.dbData["skill_attributes".."1"]if d and next(d)then
for e,f in ipairs(d)do if f~=0 then c[f[1]]=0 end end end end for g=1,b do local h=a.token_dto.dbData["skill_attributes"
..g]if h and next(h)then for i,j in ipairs(h)do if j~=0 then if not c[j[1]]then c[j[1]]=a:getAttrValue(j[1],j[2])else c[
j[1]]=c[j[1]]+a:getAttrValue(j[1],j[2])end end end end end local k={}for l,m in pairs(c)do table.insert(k,{id=l,value=m}
)end table.sort(k,function(a,b)return a.id<b.id end)return k or{}end function getAllAttrData(a)local b={}for c=1,a.
token_dto.curLevel do local d=a.token_dto.dbData["skill_attributes"..c]if d and next(d)then for e,f in ipairs(d)do if f[
1]~=0 then if not b[f[1]]then b[f[1]]=a:getAttrValue(f[1],f[2])else b[f[1]]=b[f[1]]+a:getAttrValue(f[1],f[2])end end end
end end local g={}for h,i in pairs(b)do table.insert(g,{id=h,value=i})end table.sort(g,function(a,b)return a.id<b.id end
)return g or{}end function getAttrIdsByLevel(a,b)local c={}local d=a.token_dto.dbData["skill_attributes"..b]for e,f in
ipairs(d)do table.insert(c,f[1])end return c end end)_R("game/gamedata/hunshiTechData/HunshiTechData",function(...)
module(...,_SC"BindableData",_PS)LegionCrossServerConst=_RC"LegionCrossServerConst"HunshiTechDto=_RD
"hunshiTechData.HunshiTechDto"function ctor(a)super.ctor(a)a:setCalculateFlag()end function isFunctionOpen(a)local b=(g.
mainData and g.mainData.userdata and g.mainData.userdata.currentConfig)or(g.databaseManager and g.databaseManager.
currentConfigReader and g.databaseManager.currentConfigReader:getConfig())if not b or not b["OpenTime"]then return false
end local c=b["OpenTime"]local d=g.timeManager:getServerTime()local e=g.timeUtil:getSecondByString2(c)if d<e then return
false end return true end _B(_M,"methodName",330)function parseData(a,b)a.data=type(b)=="table"and b or{}a.techDatas={}
local c=a:getAllDbData()for d,e in ipairs(c)do local f=a.data[tostring(e.id)]or{}local g=HunshiTechDto:new(e,f)g:
initData(e,f)a.techDatas[e.id]=g print("=======HunshiTreasuryData======11===",e.id)end a:setCalculateFlag()end function
getAllTechDto(a)return a.techDatas or{}end function getTechInfoById(a,b)return a.techDatas[b]end function
getTechRedPoint(a)local b=g.databaseManager.currentConfigReader:getRowById(1)local c=b.technology_item local d,e=g.
spendManager:checkIsEnoughByInfo(c[1][1],0,false)local f,h=g.spendManager:checkIsEnoughByInfo(c[2][1],0,false)local i=
false local j=a:getAllTechDto()for k,l in ipairs(j)do if a:isUnLockUpgrade(l)then i=true break end end local m=false if(
e>0)or(h>0)then m=true else m=false end return i and m end _B(_M,"updateRedState",3489,"getOpenSwitchEnums",689,
"getDbReader",2429,"getAllDbData",5956,"getMaxGroup",4500,"getDbDataById",2036,"isUnLockUpgrade",6871,"unLockUpgradeArr"
,7252,"getAttrs",6520,"setCalculateFlag",114,"getAttr",3255)end)_R("game/gamedata/hunshiTechData/HunshiTechDto",function
(...)module(...,seeall("lib.Class"),_PS)HunshiTechAttrDto=_RD"hunshiTechData.HunshiTechAttrDto"_B(_M,"ctor",950,
"initData",4568,"initAttrDto",1873)function getUpgradeMaxLv(a)return a.dbData.skill_lvSkill end _B(_M,"isUpgradeMaxLv",
876,"getNextStarUpLv",1828,"getUpgradeTotalExp",3204,"getUpgradeNeedExp",3701,"getUpgradeCost",36,"getUpgradeCostToNext"
,6242,"checkBagItems",6368,"_calculateAttr",5253,"getAllAttrMap",718,"getGiftData",6897)end)_R(
"game/gamedata/shopData/BaseShopData",function()return function(...)module(...,_SC"BindableData",_PS)pcall(function()_RD
"ShopRegistry".installPreloads()end)ShopItem=_RM"shop.components.item.ShopItem"CheckPointManager=_RM
"shop.checkPointManager.CheckPointManager"_isTM=false function _shopMgr(a)return a._isTM and(g.shopManager_TM or g.
shopManager)or g.shopManager end _B(_M,"_mainData",2141,"_netConst",2142,"_noteConst",2143)open=nil open_time=nil
refresh_time=nil refresh_num=nil refresh_free_num=nil shopData=nil goods_key=nil shopItemsMap=nil rewardItemsMap=nil
shopItemsGroupMap=nil isAutoRefresh=nil isFlag=nil normal_auto_buy=nil normal_auto_buy_gold_limit=nil refreshCommandMap=
{[g.shopConst.SHOP_TYPE_ARENA]=g.shopConst.NOTE_SHOP_ARENA_REFRESH,[g.shopConst.SHOP_TYPE_SOUL]=g.shopConst.
NOTE_SHOP_SOUL_REFRESH,[g.shopConst.SHOP_TYPE_TOWER]=g.shopConst.NOTE_SHOP_TOWER_REFRESH,[g.shopConst.SHOP_TYPE_GOLD]=g.
shopConst.NOTE_SHOP_GOLD_REFRESH,[g.shopConst.SHOP_TYPE_CLAN]=g.shopConst.NOTE_SHOP_CLAN_REFRESH,[g.shopConst.
SHOP_TYPE_WORLDBOSS]=g.shopConst.NOTE_SHOP_WORLDBOSS_REFRESH,[g.shopConst.SHOP_TYPE_AWAKE]=g.shopConst.
NOTE_SHOP_AWAKE_REFRESH,[g.shopConst.SHOP_TYPE_STERY]=g.shopConst.NOTE_SHOP_STERY_REFRESH,[g.shopConst.SHOP_TYPE_RENOWN]
=g.shopConst.NOTE_SHOP_RENOWN_REFRESH,[g.shopConst.SHOP_TYPE_PET]=g.shopConst.NOTE_SHOP_PET_REFRESH,[g.shopConst.
SHOP_TYPE_HONOUR]=g.shopConst.NOTE_SHOP_HONOUR_REFRESH,[g.shopConst.SHOP_TYPE_CROSSBATTLE]=g.shopConst.
NOTE_SHOP_CROSSBATTLE_REFRESH,[g.shopConst.SHOP_TYPE_SOLO]=g.shopConst.NOTE_SHOP_SOLO_REFRESH,[g.shopConst.SHOP_TYPE_GOD
]=g.shopConst.NOTE_SHOP_GOD_REFRESH,[g.shopConst.SHOP_TYPE_GOD_ANIMAL]=g.shopConst.NOTE_SHOP_GOD_ANIMAL_REFRESH,[g.
shopConst.SHOP_TYPE_HERO_LEGEND]=g.shopConst.NOTE_SHOP_HERO_LEGEND_REFRESH,[g.shopConst.SHOP_TYPE_BROCHURE]=g.shopConst.
NOTE_SHOP_BROCHURE_REFRESH,[g.shopConst.SHOP_TYPE_BINGFU]=g.shopConst.NOTE_SHOP_BINGFU_REFRESH,[g.shopConst.
SHOP_TYPE_GEM]=g.shopConst.NOTE_SHOP_GEM_REFRESH,[g.shopConst.SHOP_TYPE_DEVILCOPY]=g.shopConst.
NOTE_SHOP_DEVILCOPY_REFRESH,[g.shopConst.SHOP_TYPE_NATIONALWAR]=g.shopConst.NOTE_SHOP_NATIONALWAR_REFRESH,[g.shopConst.
SHOP_TYPE_EXCHANGE]=g.shopConst.NOTE_SHOP_EXCHANGE_REFRESH,[g.shopConst.SHOP_TYPE_SOARINGCOPY]=g.shopConst.
NOTE_SHOP_SOARINGCOPY_REFRESH,[g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER]=g.shopConst.NOTE_SHOP_CLAN_CROSS_SERVER_REFRESH,
}function ctor(a)a.isAutoRefresh=false super.ctor(a)end function getShopType(a)Logger.showFatal("重写getShopType")end
function getOpenSwitchEnums(a)local b=a:_shopMgr():findDBShopConfigById(a:getShopType())return b and b.function_node_id
and{b.function_node_id}or{}end function methodName(a)return a:_netConst().CS_SHOP_GETINFO end function methodArgs(a)
return{a:getShopType()}end function toString(a)Logger.showFatal("重写toString方法")end function parseData(a,b)if type(b)~=
"table"then a.open=false return end a.open=b["open"]if a.open==false then return end a.open_time=tonumber(b["open_time"]
)or 0 a.refresh_time=tonumber(b["refresh_time"])or 0 a.refresh_free_num=tonumber(b["refresh_free_num"])or 0 a.
refresh_num=tonumber(b["refresh_num"])or 0 a.refresh_item_num=tonumber(b["refresh_item_num"])or 0 a.goods_key=tonumber(b
["goods_key"])or 0 a.shopData=b["va_shop"]local c=b["va_quick_buy"]if c then a.quick_buy_item=c["item"]or{}a.
quick_buy_hero=c["hero"]or{}a.quick_buy_coin_type=c["coin_type"]a.quick_buy_cost=c["cost"]a.quick_buy_consume=c["consume"]end a.is_multi=b["multi_tag"]==1 and true or false a.free_num=tonumber(b["free_num"])or 0 a.
last_free_num_time=tonumber(b["last_free_num_time"])or 0 a.normal_auto_buy=b["va_normal_auto_buy"]or{}a.
normal_auto_buy_gold_limit=b["normal_auto_buy_gold_limit"]or 0 a.rewardItemsMap=a:getRewardInfo()a:getShopData()a:
setShopBind()a:push2FixedTimeRefreshData()a.shopConfig=a:_shopMgr()and a:_shopMgr():findDBShopConfigById(a:getShopType()
)or nil if a.shopConfig and not(a.shopConfig.refresh_time==-1)then a:addAutoRefreshTimer()end if a._isTM then
sendNotification(a:_noteConst().NOYR_CLEAR_CHECK_DATA)end if a.shopConfig and a.shopConfig.freeNum_upper_limit then if(
tonumber(a.free_num)or 0)<(tonumber(a.shopConfig.freeNum_upper_limit)or 0)then a:addFreeTimer()end end end _B(_M,
"regPushback",2)function fixedTimeRefreshData(a)a.refresh_num=0 a.refresh_item_num=0 a.refresh_free_num=0 a:resetState()pcall(a.checkRedPoint,a)end function
getRewardInfo(a)local b={}local c=a:_shopMgr()and a:_shopMgr():getDBShopItems(a:getShopType())or nil if not c then
return b end for d,e in ipairs(c:getAllIds())do local f=c:getRowById(e)if f and f.ware_type==0 then local g=a.ShopItem:
new()if g:initShopData(a:getShopType(),f)~=false and g.dbShopItem then b[f.id]=g end end end return b end function
getCurrentGoodsMap(a)if type(a.shopItemsGroupMap)~="table"then return{}end return a.shopItemsGroupMap[(tonumber(a.
goods_key)or 0)+1]or{}end function updateData(a,b,c)if c==1 then a:updateDataAll(b,c)else a:updateDataLocal(c)end end
local function _normalizeShopGroups(a,b)if type(a)~="table"then return{}end local c,d=next(a)if d==nil then return{}end
if type(d)~="table"or d["id"]~=nil or d["idx"]~=nil then local e=(tonumber(b)or 0)+1 return{[e]=a}end return a end
function updateDataLocal(a,b)a.goods_key=tonumber(b)or 0 a.shopItemsGroupMap=a.shopItemsGroupMap or{}a.shopItemsMap=a.
shopItemsGroupMap[a.goods_key+1]or{}for c,d in pairs(a.shopItemsMap)do d.is_multi=a.is_multi end a:checkRedPoint()end
function updateDataAll(a,b,c)a.shopData=b a.goods_key=tonumber(c)or 0 if type(a.shopData)~="table"then return end a.
shopItemsGroupMap={}for d,e in pairs(_normalizeShopGroups(a.shopData,a.goods_key))do if type(e)=="table"then for f,g in
pairs(e)do local h=a.ShopItem:new()if h:initShopData(a:getShopType(),g)~=false and h.dbShopItem then if a.
shopItemsGroupMap[d]==nil then a.shopItemsGroupMap[d]={}end h.is_multi=a.is_multi a.shopItemsGroupMap[d][a._isTM and f
or h.dbShopItemId]=h end end end end a.shopItemsMap=a.shopItemsGroupMap[a.goods_key+1]or{}a:checkRedPoint()end function
getShopData(a)if type(a.shopData)~="table"then return end a.shopItemsGroupMap={}a.rewardItemsMap=a.rewardItemsMap or{}
local b=tonumber(a.goods_key)or 0 for c,d in pairs(_normalizeShopGroups(a.shopData,b))do if type(d)=="table"then for e,f
in pairs(d)do local g=a.ShopItem:new()if g:initShopData(a:getShopType(),f)~=false and g.dbShopItem then if a.
shopItemsGroupMap[c]==nil then a.shopItemsGroupMap[c]={}end if g.dbShopItem.ware_type==0 then a.rewardItemsMap[g.
dbShopItemId]=g else g.is_multi=a.is_multi a.shopItemsGroupMap[c][a._isTM and e or g.dbShopItemId]=g end end end end end
a.shopItemsMap=a.shopItemsGroupMap[b+1]or{}end function getConstFreeTimes(a)local b=a.shopConfig or(a:_shopMgr()and a:
_shopMgr():findDBShopConfigById(a:getShopType()))if not b then return 0 end local c=tonumber(a:_mainData()and a:
_mainData().userdata and a:_mainData().userdata.vip)or 0 return(tonumber(b.free_times)or 0)+c*(tonumber(b.vip_add_times)
or 0)end function getFreeTimes(a)local b=a:getConstFreeTimes()b=b-(tonumber(a.refresh_free_num)or 0)return b end
function checkRedPoint(a)local b=a:_shopMgr()and a:_shopMgr():findDBShopConfigById(a:getShopType())or nil if not b or
not b.function_node_id then return false end if not a:_mainData().openSwitchData:isAlreadyOpen(b.function_node_id)then
return false end local c=a:check()if not a._isTM then a.CheckPointManager:ins():regShopRedPoint(a:getShopType(),c)end
sendNotification(g.shopConst.NOTE_SHOP_REFRESH_RED_POINT,{shopType=a:getShopType(),isShow=c})if a:getShopType()==g.
shopConst.SHOP_TYPE_GOD then sendNotification(g.menuConst.NOTE_GOD_ARM_RP_STATE,{key=g.menuConst.GOD_ARM_WARE})end
return c end function check(a)local b=a:_shopMgr()and a:_shopMgr():findDBShopConfigById(a:getShopType())or nil if not b
or not b.function_node_id then return false end if not a:_mainData().openSwitchData:isAlreadyOpen(b.function_node_id)
then return false end local c={}table.insert(c,a:checkFree())table.insert(c,a:checkReward())for d,e in ipairs(c)do if e
==true then return true end end return false end function checkFree(a)local b=(a.free_num or 0)return b>0 end _B(_M,
"checkHasFree",2)function checkReward(a)if a.rewardItemsMap then for b,c in pairs(a.rewardItemsMap)do if not c.ignoreRed
then local d,e=c:getRewardByTb(c.dbShopItem.ware_limit)if e==true then if(tonumber(a:_mainData().userdata.level)or 1)>=(
tonumber(c.dbShopItem and c.dbShopItem.show_limit)or 0)then if c:getCanBuyNum()==-1 or c:getCanBuyNum()>0 then return
true end end end end end end return false end function ignoreRewardRed(a)if a.rewardItemsMap then for b,c in pairs(a.
rewardItemsMap)do if not c.ignoreRed then local d,e=c:getRewardByTb(c.dbShopItem.ware_limit)if e==true then if c:
getCanBuyNum()==-1 or c:getCanBuyNum()>0 then c.ignoreRed=true end end end end end end function checkRefreshNum(a)local
b=a.refresh_item_num+a.refresh_num if b<a:getRefreshMaxNum()then return true else return false end end function
getRefreshMaxNum(a)local b=a.shopConfig.refresh_time_limit or 0 local c=0 if a.shopConfig.vip_refresh_increase and#a.
shopConfig.vip_refresh_increase>0 then c=a:getCurrentRefreshNum(a.shopConfig.vip_refresh_increase,a:_mainData().userdata
.vip)end return b+c end _B(_M,"getCurrentRefreshNum",3642)function setShopBind(a)a:_mainData().userdata:bindSetter(
"level",a.shopRed,a)a:_mainData().userdata:bindSetter("vip",a.shopRed,a)end function shopRed(a)a:checkRedPoint()end
function addFreeTimer(a)if a.open then a:_removeAutoFreeCdTimer()local lt=tonumber(a:getAutoFreeLessTime())or 0 if lt<=0 then return end a._auto_free_cd_timer=g.timerManager:addTimer(lt,nil,function()a:_autoFreeCdTimeFinished()end,1,nil,nil,0)end end function _autoFreeCdTimeFinished(
a)a.free_num=a.free_num+1 a:checkRedPoint()if a.free_num<a.shopConfig.freeNum_upper_limit then a.last_free_num_time=g.
timeManager:getServerTime()a:addFreeTimer()end sendNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,{type=a:getShopType()})
end function _removeAutoFreeCdTimer(a)if a._auto_free_cd_timer then g.timerManager:removeTimer(a._auto_free_cd_timer)a.
_auto_free_cd_timer=nil end end function getAutoFreeLessTime(a)return a.last_free_num_time+a.shopConfig.freeNum_time-g.
timeManager:getServerTime()end function checkFreeTimer(a)if a.free_num==a.shopConfig.freeNum_upper_limit then a.
last_free_num_time=g.timeManager:getServerTime()a:addFreeTimer()end end function addAutoRefreshTimer(a)if a.open then a:
_initAutoRefreshCdTimer()end end function _initAutoRefreshCdTimer(a)a:_removeAutoRefreshCdTimer()a.
_auto_refresh_cd_timer=g.timerManager:addTimer(a:getAutoRefreshLessTime(),nil,function()a:_autoRefreshCdTimeFinished()
end,1,nil,nil,0)end function _autoRefreshCdTimeFinished(a)print("autoRefreshCdTimeFinished end")if a.isFlag then a:
autoRefresh()else a:resetState()end a.isAutoRefresh=true sendNotification(g.shopConst.NOTE_SHOP_NEW_TIP,{type=a:
getShopType(),isShow=true})end _B(_M,"_removeAutoRefreshCdTimer",2559)function getAutoRefreshLessTime(a)if a.shopConfig.
refresh_day==1 then return a:getWeekLessTime()elseif a.shopConfig.refresh_day==2 then return a:getLimitLessTime()else
return a:getDayLessTime()end end function getWeekLessTime(a)local b=a.shopConfig.refresh_day local c=g.timeManager:
getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(c)local e=tonumber(os.date("%w",c))if e==0 then e=7 end if e>=b
then return d+3600*24*(7-e+1)-c else return d+3600*24*(b-e+1)-c end end function getDayLessTime(a)local b=g.timeManager:
getServerTime()local c=g.timeUtil:getToday0AmTimeStamp(b)local d,e=a:getNextRefreshTime()local f=g.timeUtil:
getSecondByStr(d)local h=b-c if e==false then return f-h else return 24*3600-h+f end end function getLimitLessTime(a)
local b=g.timeManager:getServerTime()local c=g.timeUtil:getSecondByString2(a.shopConfig.shop_startime)local d=a.
shopConfig.during_next local e=(b-c)%d local f=b-e return f+d end function getNextRefreshTime(a)local b=a.shopConfig.
refresh_time local c=g.timeManager:getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(c)local e=g.timeUtil:
getStrBySecond(c-d)local f,h=g.mathUtil:getNextValueInSequence(b,tonumber(e))return f,h end function autoRefresh(a)g.
network:sendMsg(a:methodName(),function(b,c)a:onAutoRefresh(b,c)end,{a:getShopType()})end function onAutoRefresh(a,b,c)a
.open=b["open"]if a.open==false then return end a.open_time=b["open_time"]a.refresh_time=b["refresh_time"]a.
refresh_free_num=b["refresh_free_num"]a.refresh_num=b["refresh_num"]a.refresh_item_num=b["refresh_item_num"]a.goods_key=
b["goods_key"]a.shopData=b["va_shop"]a.rewardItemsMap=a:getRewardInfo()a:getShopData()sendNotification(a:_noteConst().
NOYR_CLEAR_CHECK_DATA)a:addAutoRefreshTimer()sendNotification(refreshCommandMap[a:getShopType()],{refreshType="auto"})
end end end,true)_R("game/gamedata/shopData/ClassicsWarShopData",function(...)module(...,seeall(
"game.gamedata.shopData.BaseShopData"),_PS)_RD"ShopRegistry".applySpec(getfenv(1),"ClassicsWarShopData")function
isFunctionOpen()return not g.mainData.userdata.classic_war_close end function parseData(a,b)super.parseData(a,b);g.
classicsWarRedTree:weekShopDataReady()end function check()return g.classicsWarRedTree:getState(g.redDotNodeConst.
RED_CLASSICSWAR_SHOP_WEEK)~=g.redDotNodeConst.REDDOT_TYPE_NIL end function isOpen()return(not g.mainData.userdata.
classic_war_close)and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NOTE_149)==true end end)_R(
"game/gamedata/shopData/ShopArenaData",function(...)module(...,seeall("game.gamedata.shopData.BaseShopData"),_PS)_RD
"ShopRegistry".applySpec(getfenv(1),"ShopArenaData")function checkHasBoughtGuideGood(a)for b,c in pairs(a.rewardItemsMap
)do if c.dbShopItemId==101 then return c:getCanBuyNum()==0 end end end end)_R("game/gamedata/shopData/ShopFirstRideData"
,function()return function(...)module(...,seeall("game.gamedata.shopData.BaseShopData"),_PS)local SR,_cls=_RD
"ShopRegistry",getfenv(1)SR.applySpec(_cls,"ShopFirstRideData")SR.applyTimedShopMixin(_cls,{closeNoteKey=
"NOTE_FIRSTRIDE_CLOSE",openNoteKey="NOTE_FIRSTRIDE_OPEN",resetOnExpire=true})function getLessTime()local a=g.mainData.
shopFirstRideData:shopEndTime()-g.timeManager:getServerTime()return a>0 and a or 0 end function isFunctionOpen(a)return
a:isShopFunctionOpen()end function getShopDbConfig()return g.databaseManager.shopConfigReader:getShopConfigById(g.
shopConst.SHOP_TYPE_FIRSTRIDE)end function shopEndTime(a)local b=a:getShopDbConfig()local c,d=a:getShopOpenTime()return
d+b["shop_duringtime"]end function getShopOpenTime(a)local b=a:getShopDbConfig()local c=g.timeUtil:getSecondByString2(b[
"shop_startime"])local d=g.timeUtil:getSecondByString2(b["shop_refreshtime"])local e=g.timeManager:getServerTime()local
f=e-((e-d)%b["during_next"])return f,f+(c-d)end function isShopFunctionOpen(a)local b,c=g.timeManager:getServerTime(),a:
getShopOpenTime()return c<=b and b<a:shopEndTime()end function checkShopIsOpen(a)local b=g.timeManager:getServerTime()
local c,d=a:getShopOpenTime()return d<=b and b<a:shopEndTime()end end end,true)_R("game/gamedata/shopData/ShopSteryData"
,function()return function(...)module(...,seeall("game.gamedata.shopData.BaseShopData"),_PS)local SR,_cls=_RD
"ShopRegistry",getfenv(1)SR.applySpec(_cls,"ShopSteryData")SR.applyTimedShopMixin(_cls,{closeNoteKey="NOTE_STERY_CLOSE",
openNoteKey="NOTE_STERY_OPEN",resetOnExpire=false})function vip_change(a)if not a.is_forever then a.is_forever=a:
isForever()if a.is_forever then a:resetState()end end end function isForever()return g.databaseManager.vipReader:
getMysteryShopOpen(g.mainData.userdata.vip)==1 end function getLessTime(a)local b=a.open_time+a:_shopMgr():
findDBShopConfigById(g.shopConst.SHOP_TYPE_STERY).exist_time-g.timeManager:getServerTime()return b>0 and b or 0 end end
end,true)_R("game/gamedata/shopData/ShopUnifyWorldData",function()return function(...)module(...,seeall(
"game.gamedata.shopData.BaseShopData"),_PS)local SR,_cls=_RD"ShopRegistry",getfenv(1)SR.applySpec(_cls,
"ShopUnifyWorldData")SR.applyTimedShopMixin(_cls,{closeNoteKey="NOTE_UNIFYWORLD_CLOSE",openNoteKey="NOTE_STERY_OPEN",
resetOnExpire=true})function getLessTime()local a=g.mainData.unifyWorldData:shopEndTime()-g.timeManager:getServerTime()
return a>0 and a or 0 end function isFunctionOpen()return g.mainData.unifyWorldData:isShopFunctionOpen()end end end,true
)_R("game/gamedata/smallGameData/BaseData",function(...)module(...,_SC"BindableData",_PS)GoFoodGateDto=_RM
"smallGame.goFood.dto.GoFoodGateDto"_B(_M,"ctor",950)function toString(a)return"BaseData"end _B(_M,"getReader",2,
"initGateData",2,"getGateData",2,"getGateDataById",36)end)_R("game/gamedata/smallGameData/DataFactory",function(...)
module(...,seeall("lib.Class"),_PS)_ins=nil _B(_M,"ins",951)function ctor(a,b)super.ctor(a,b)a.args=b end function
createSmallGameData(a,b)if b==g.smallGameConst.SMALL_GAME_GOFOOD then return g.mainData.goFoodData else end end end)_R(
"game/gamedata/smallGameData/EnterViewData",function(...)module(...,_SC"BindableData",_PS)DataFactory=_RD
"smallGameData.DataFactory"GateDto=_RM"smallGame.enterView.dto.GateDto"RpNode=_RS"redPoint.RpNode"_B(_M,"ctor",1863)
function toString(a)return"EnterViewData"end _B(_M,"getOpenSwitchEnums",37,"isFunctionOpen",8)function methodName(a)
return g.netConst.CS_SMALLGAME_GETINFO end _B(_M,"methodArgs",2)function parseData(a,b)a._smallGameReader=g.
databaseManager.smallGameReader a._smallGameConfig=g.databaseManager.smallGameConfigReader:getRowById(1)if type(b)~=
"table"then return end a.adopt_gate=b.adopt_list a:fixData()end function getSmallGameType(a)return a._smallGameConfig.
small_game_type end function fixData(a)a.gate_data={}a.branchData=DataFactory:new():createSmallGameData(a:
getSmallGameType())a:initGateData()end function getReader(a)if not a._smallGameReader then a._smallGameReader=g.
databaseManager.smallGameReader end return a._smallGameReader end function initGateData(a)local b=a._smallGameReader:
getAllDbData()for c,d in ipairs(b)do local e={}e.gate_id=d.id e.gate_normal_Db=d e.isAdopt=a:checkGateHasAdopt(d.id)
local f=GateDto:new()f:initData(e)table.insert(a.gate_data,f)end a:initBranchGateData()end function getGateData(a)return
a.gate_data end _B(_M,"getGateDataById",3104)function checkGateHasAdopt(a,b)if a.adopt_gate and a.adopt_gate[tostring(b)
]==1 then return true end return false end function initBranchGateData(a)if a.branchData then a.branchData:initGateData(
)end end function getBranchGateDataById(a,b)return a.branchData:getGateDataById(b)end end)_R(
"game/gamedata/smallGameData/GoFoodData",function(...)module(...,seeall("game.gamedata.smallGameData.BaseData"),_PS)
GoFoodGateDto=_RM"smallGame.goFood.dto.GoFoodGateDto"_B(_M,"ctor",1863)function toString(a)return"GoFoodData"end
function getReader(a)if not a._goFoodreader then a._goFoodreader=g.databaseManager.goFoodReader end return a.
_goFoodreader end function initGateData(a)a._goFoodreader=a:getReader()local b=a._goFoodreader:getAllDbData()for c,d in
ipairs(b)do local e={}e.gate_id=d.id e.gate_Db=d local f=GoFoodGateDto:new()f:initData(e)table.insert(a.gate_data,f)end
end function getGateData(a)return a.gate_data end _B(_M,"getGateDataById",3104)end)_R(
"game/gamedata/timeMachineData/TimeMachineData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS
"redPoint.RpNode"_B(_M,"ctor",223)function toString(a)return"TimeMachineData"end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_247}end function isFunctionOpen(a,b)return a:isOpen(b)end function isOpen(a,b)if g.SDKUtil.
getAppleReviewState()then return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_247,b)
then return false end if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)then local c=g.festivalManager:
getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1)local d=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_TIME_MACHINE)local e=d.startTime+(86400*c.activityTime[1]+g.timeUtil:getSecondByStr(c.activityTime[2]))local f=
e<g.timeManager:getServerTime()and g.timeManager:getServerTime()<d.endTime if b then if g.timeManager:getServerTime()>d.
endTime then g.alertSuspend:showAlert(lang("translate_2430"))elseif e>g.timeManager:getServerTime()then if g.timeUtil:
getToday0AmTimeStamp(e)==g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())then g.alertSuspend:showAlert(
string.format(lang("translate_4313"),g.timeUtil:format6CharTime(c.activityTime[2])))else g.alertSuspend:showAlert(lang(
"translate_2732"))end end end return f end if b then g.alertSuspend:showAlert(lang("translate_2732"))end return false
end function isMainMenuOpen(a)if g.SDKUtil.getAppleReviewState()then return false end if not g.mainData.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_247,false)then return false end if g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_TIME_MACHINE)then local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1)local c=g
.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE)local d=c.startTime+(86400*b.activityTime[1])local e=d<=g.
timeManager:getServerTime()and g.timeManager:getServerTime()<c.endTime if e then a:checkTmRedPoint()end return e end
return false end function checkTmRedPoint(a)local b=a:getTmEndTime()local c=a:getTmWorldChampionShowTime()local d=b-c if
g.timeManager:getServerTime()<a:getTmStartTime()then a:addRpTime(a:getTmStartTime()-g.timeManager:getServerTime())elseif
g.timeManager:getServerTime()>=a:getTmStartTime()and g.timeManager:getServerTime()<d then sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TIME_MACHINE,isShow=true,isAct=true})local e=d-g.timeManager:
getServerTime()a:addRpTime(e)elseif g.timeManager:getServerTime()>=d and g.timeManager:getServerTime()<b then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TIME_MACHINE,isShow=false,isAct=
true})local f=b-g.timeManager:getServerTime()a:addRpTime(f)end end function timerEndCb(a)local b=a:getTmEndTime()local c
=a:getTmWorldChampionShowTime()local d=b-c local e=g.timeManager:getServerTime()if g.timeManager:getServerTime()>=b then
local _tmc=require("core.TMContext")local _mainScene=(_tmc.getMain("sceneNameConst")and _tmc.getMain("sceneNameConst").
mainScene)or"game.modules.main.MainScene"if(_tmc.isInTM and _tmc.isInTM())or(_tmc.isActive and _tmc.isActive())or(g and g.isTM)then local okP,mp=pcall(require,"game.game_TM.modules_TM.main.MainProxy")if okP and type(mp)=="table"and type(mp.ins)=="function"then mp:ins():exitTimeMachine()else if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end _tmc.exit()end end for _=1,32 do local curSc=g.moduleManager:getCurrentSceneName()if curSc==_mainScene then g.
moduleManager.forceCloseAllPanel()local sm=g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.sceneManager local cs=sm and sm:getCurrentScene()if cs then if cs.setVisible then cs:setVisible(true)end if cs.resetVisibleStatus then cs:resetVisibleStatus(true)end if cs.upToTop then cs:upToTop()end end break else local sm=g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.sceneManager if not sm or not sm.sceneMap or#sm.sceneMap<=1 then g.moduleManager.forceCloseAllPanel()g.moduleManager.open(_mainScene)break end g.moduleManager.backScene()if g.moduleManager:getCurrentSceneName()==curSc then g.moduleManager.open(_mainScene)break end end end local f=g.databaseManager.currentConfigReader:getConfig()g.alertManager:showConfirmAlert(lang("friend_20"),f.tm_exit_des2,lang("friend_18"),nil)elseif g.timeManager:
getServerTime()>=d then end end function methodName(a)return g.netConst.CS_TM_GETINFO end _B(_M,"methodArgs",2,
"parseData",36)function addRpTime(a,b)if b<=0 then return end if a._timeId then a._timeId=g.timerManager:removeTimer(a.
_timeId)end a._interval=b local c=function()a:checkTmRedPoint()a:timerEndCb()end a._timeId=g.timerManager:addTimer(a.
_interval,c,nil,1)end function getWebConfigDB(a)local b=g.festivalManager and g.festivalManager:getDb(g.festivalConst.
ACTIVITY_TIME_MACHINE)or nil return b and b:getRowById(1)or nil end function getTmStartTime(a)local b=tonumber(a:
getTmShowTime())or 0 local c=a:getWebConfigDB()local d=c and c.activityTime or nil if type(d)~="table"or not d[2]then
return 0 end local e=d[2]local f=tonumber(string.sub(e,1,2))local h=tonumber(string.sub(e,3,4))local i=tonumber(string.
sub(e,5,6))local j=d[1]*60*60*24 local k=b+j local l=g.timeUtil:getDateByTime(k)local m=g.timeUtil:getTimeByDate({year=l
.year,month=l.month,day=l.day,hour=f,min=h,sec=i})return m end function getTmStartTimeForHMS(a,b,c,d)local e=a:
getTmShowTime()local f=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1).activityTime local h
=f[2]local i=f[1]*60*60*24 local j=e+i local k=g.timeUtil:getDateByTime(j)local l=g.timeUtil:getTimeByDate({year=k.year,
month=k.month,day=k.day,hour=b,min=c,sec=d})return l end function getTmEndTime(a)local b=g.festivalManager and g.
festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE)or nil return(b and tonumber(b.endTime))or 0 end function
getTmShowTime(a)local b=g.festivalManager and g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE)or nil
return(b and tonumber(b.startTime))or 0 end function getTmWorldChampionShowTime(a)local b=g.festivalManager and g.
festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE)or nil local c=b and b:getRowById(1)or nil return(c and
tonumber(c.ShowTime))or 0 end function isTmWorldChampionShowTime(a)local b=g.timeManager:getServerTime()local c=a:
getTmEndTime()local d=a:getTmWorldChampionShowTime()local e=c-d return b>=e end end)
