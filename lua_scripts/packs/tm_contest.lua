local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc
_R("game/game_TM/modules_TM/contest/ContestProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationProxy=_RT"formation.FormationProxy"
FightProxy=require("game.battle.fight.FightProxy")
CopyAccountDto=_RS"copy.CopyAccountDto"
ContestConst=_RC"ContestConst"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.contestData}end
_B(_M,"getAllZhuweiData",37,"getMyZhuweiData",37) _BT(_M,"getHerosOf32ByGroup",5678,"getHerosOf4",5210,"getUpdatePowerLeastTime",4363)
_BT(_M,"openBattleFormation",4014)
_BT(_M,"openPromotionReportPanel",7987,"isEnterByState",5519,"isHasSupportRedPoint",5605)
function csEnter(a,b)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_ENTER,function(a,c)
if b then b()end
end,{})
end
function csExit(a,b)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_EXIT,function(a,c)
if b then b()end
end,{})
end
function csUpdatePower(a,b,c)
if g.mainData.contestData:isPromotioning()then
g.alertSuspend:showAlert(lang("translate_2399"))
return
end
local d=a:getUpdatePowerLeastTime()
if d>=0 then
g.alertSuspend:showAlert(lang("translate_2284"))
return
end
if b then
if g.mainData.contestData:isEnterState(b)then
if b==ContestConst.CONTEST_TIME_STATE_GET32 then
local e=g.mainData.contestData:getMyHeroDto()
elseif b==ContestConst.CONTEST_TIME_STATE_END then
else
local f=g.mainData.contestData:getMyHeroDtoOfPromotion()
local h,i=f:isWinerByState(b)
if not h and i==1 then
g.alertSuspend:showAlert(lang("translate_2400"))
return
end
end
else
g.alertSuspend:showAlert(lang("translate_2400"))
return
end
end
g.network:sendMsg(g.netConst_TM.CS_CONTEST_UPDATEFIGHTINFO,function(a,b)
Logger.showTrace("====== 更新查立 = %s",a)
if a.err=="cd"then
local d=g.databaseManager.contestConfigReader:getDbByKey("no_update")
g.alertSuspend:showAlert(string.format(lang("translate_2401"),d))
return
end
g.alertSuspend:showAlert(lang("translate_2285"),nil,1)
g.mainData.contestData:updataPowerSuccess(a)
if c then c()end
end,{page})
end
function csHeroDatasByPage(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_GETPAGEINFO,function(a,b)
Logger.showTrace("====32强当前页数据 = %s",a)
g.mainData.contestData:setHeroData(a)
sendNotification(g.noteConst_TM.NOTE_CONTEST_FRESH32PAGEINFO)
if c then c()end
end,{b})
end
function csGetBattle32Record(a,b)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_GETAUDITIONRECORD,function(a,c)
Logger.showTrace("====海选战绩 = %s",a)
g.mainData.contestData:setGet32RecordData(a)
if b then b()end
end,{})
end
_BT(_M,"csCheckRecordByBrid",1504)
function csChallenge(a,b,c)
Logger.showTrace("============挑战伙伴信息 = %s",{b.pos,b.serverId,b.pid,b.npcId,b.name})
if b:isMe()then return end
if g.mainData.contestData:getTimeState()~=ContestConst.CONTEST_STATE_TIME2 then
g.alertSuspend:showAlert(lang("translate_2402"))
return
end
g.network:sendMsg(g.netConst_TM.CS_CONTEST_CHALLENGE,function(d,e)
Logger.showTrace("====海选挑战 = %s",d)
if d.ret=="cd"then
g.alertSuspend:showAlert(lang("translate_2403"))
return
elseif d.ret=="lock"then
g.alertSuspend:showAlert(lang("translate_2404"))
a:csHeroDatasByPage(math.ceil(b.pos/8))
return
elseif d.ret=="ok"then
local f=function()
if d.result==1 then
if g.mainData.contestData:getMyPos()==-1 then
g.alertSuspend:showAlert(lang("translate_2405"))
else
g.alertSuspend:showAlert(lang("translate_2406"))
end
g.mainData.contestData:chllenge32Success(b.pos,d.challenge_time)
a:csHeroDatasByPage(math.ceil(b.pos/8))
end
if c then
c()
end
end
a:_gotoChanllenge(d,b,f)
end
end,{b.pos,b.serverId,b.pid,b.npcId})
end
_B(_M,"_gotoChanllenge",7145)
function _fightOver(a,b,c)
local d=c.enemyDto
local e=g.mainData.contestData:getMyHeroDto()
local f=CopyAccountDto:new()
f.type=CopyAccountDto.TYPE_FIGHT_REPORT
if e==nil then
local h=g.mainData.contestData.power
f.myInfo={name=g.mainData_TM.userdata.uname,fc=h}
else
f.myInfo={name=g.mainData_TM.userdata.uname,fc=e.power}
end
f.friendInfo={name=d.name,fc=d.power}
Logger.showTrace("===========什么鬼 myInfo= %s",f.myInfo)
Logger.showTrace("===========什么鬼 friendInfo= %s",f.friendInfo)
f.backCb=c.backCb
f.fightReport=c.record
if b==1 then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})
elseif b==0 then
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})
end
end
function csGetPromotionInfo(a,b)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_GETPROMOTIONiNFO,function(a,c)
Logger.showTrace("====proxy 晋级赛伙伴详情数据 = %s",a)
g.mainData.contestData:resetPromotionHeroData(a)
if b then b()end
end,{})
end
function csCheckPromotionReport(a,b,c,d)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_GETPROMOTIONREPORT,function(a,b)
Logger.showTrace("==== 晋级赛战报 = %s",a)
if next(a.report)then
if d then d(a.report)end
else
if a.noFight then
g.alertSuspend:showAlert(lang("translate_1991"))
return
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
return
end
end
end,{b,c})
end
function csSupport(a,b,c,d)
Logger.showTrace("=====satate = %s",c)
Logger.showTrace("=======zhichi = %s",g.mainData.contestData._supportMap)
if a._csSupportTag then return end
if not ContestConst.isSupportState(c)then
g.alertSuspend:showAlert(lang("translate_2407"),nil,1)
return
end
if g.mainData.contestData:isHasSupportByStatePos(c,b.pos)then
g.alertSuspend:showAlert(lang("translate_2408"),nil,1)
return
end
if not g.mainData.contestData:isCanSupport(c)then
g.alertSuspend:showAlert(lang("translate_2409"),nil,1)
return
end
a._csSupportTag=true
g.network:sendMsg(g.netConst_TM.CS_CONTEST_SUPPORT,function(e,f)
a._csSupportTag=false
Logger.showTrace("==== 助威成功 = %s",e)
if e=="ok"then
g.alertSuspend:showAlert(lang("translate_2410"),nil,1)
g.mainData.contestData:supportSuccess(c,b.pos)
if d then d()end
sendNotification(g.noteConst_TM.NOTE_CONTEST_SUPPORT_SUCCESS)
g.mainData.contestData:sendNoteToRoyalCity()
end
end,{b.pos})
end
function csGetMySupport(a,b)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_MYSUPPORT,function(a,c)
g.mainData.contestData:setMySupport(a)
if b then b()end
end,{pos})
return{}
end
function csRank(a,b)
g.network:sendMsg(g.netConst_TM.CS_CONTEST_TEMPLEINFO,function(a,c)
Logger.showTrace("====上一届的排名 = %s",a)
g.mainData.contestData:setRankData(a)
if b then b()end
end,{})
end end)
_R("game/game_TM/modules_TM/contest/compnent/ContestReportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ContestProxy=_RT"contest.ContestProxy"
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
_B(_M,"dispose",224,"ctor",2393,"_initLayout",7707)
_BT(_M,"setData",7976)
function _getHeadPicByHtid(a,b,c,d)
local e=g.databaseManager.heroReader:getRowById(b)
if d then
local f=g.databaseManager_TM.fashionReader:getRowById(d)
return f["head_pic"][e.sex]
elseif c then
local h=g.databaseManager_TM.heroDressReader:getRowById(c)
return h["head_pic"]
else
local i=math.floor(b/1000)
if i==0 then
return e["head_pic"]
elseif i==1 then
return e["awake_head_pic"]
elseif i==2 then
return e["head_pic"]
end
end
end
function _btnLookOver(a)
g.battleManager_TM:playFightReport({fightReportId=a._data.result.recordId})
end
_B(_M,"_creatEventTb",2448,"_creatEventSoundTb",1823) end)
