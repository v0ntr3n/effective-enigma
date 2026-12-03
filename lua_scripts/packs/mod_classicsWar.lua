local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/classicsWar/ClassicsWarProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationProxy=_RM"formation.FormationProxy"
CopyAccountDto=_RS"copy.CopyAccountDto"
ClassicsWarFightResultDto=_RS"classicsWar.ClassicsWarFightResultDto"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._isFighting=false
a._isInFightScene=false
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_DONEBATTLE,function(b)a:_fightRecordPushHandler(b)end)
end
_B(_M,"essentialData",37)
function checkFormationIsFull(a)
local b=0
local c=g.mainData.classicsFormationData:getFormationData()
for d,e in pairs(c)do
if e and next(e)then
b=b+1
end
end
return b==g.classicsWarConst.TEAM_HERO_NUM
end
function checkIsAllReady(a)
local b=g.mainData.classicsFormationData:getFormationData()
for c,d in pairs(b)do
if not d.isTeamLeader and not d.isReady then return false end
end
return true
end
function checkIsAllNpc(a)
local b=g.mainData.classicsFormationData:getFormationData()
for c,d in pairs(b)do
if not d.isTeamLeader and not d:checkIsNpc()then return false end
end
return true
end
function checkFormationRight(a)
local b=g.mainData.classicsWarData:getFightType()
local c=g.classicsWarConst.FORMATIONSLOTMAP[b]
local d=c.line
local e=c.num
local f=g.mainData.classicsFormationData:getFormationData()
for h=1,d do
local i=false
for j=1,e do
local k=(h-1)*e+j
if f[k]then
i=true
break
end
end
if not i then return false end
end
return true
end
function getCruRankRewardInfo(a)
local b={cruId=nil,targetId=nil}
local c=g.mainData.classicsWarData.rank
local d=g.databaseManager.classicsWarRankRewardReader:getAllIds()
if c==0 then
b.targetId=#d
return b
end
for e,f in ipairs(d)do
local h=g.databaseManager.classicsWarRankRewardReader:getRowById(f)
if c>=h.rank[1]and c<=h.rank[2]then
b.cruId=f
break
end
end
if b.cruId>1 then b.targetId=b.cruId-1 end
return b
end
function getRrankRewardLimitLevel(a,b)
local c=g.databaseManager.classicsWarRankRewardReader:getRowById(b)
local d=g.mainData.userdata.level
local e=nil
local f=nil
for h,i in pairs(c.level_group)do
if d<=i[2]then
e=i[1]
break
end
end
if e then
f=c["level_reward"..e]
else
end
return f
end
function getRewardInfoByRank(a,b)
local c=b
local d=g.databaseManager.classicsWarRankRewardReader:getAllIds()
if c==nil or c==0 then
return nil
end
local e=nil
for f,h in ipairs(d)do
local i=g.databaseManager.classicsWarRankRewardReader:getRowById(h)
if c>=i.rank[1]and c<=i.rank[2]then
e=i
end
end
if not e then return nil end
local j=g.mainData.userdata.level
local k=nil
local l=nil
for m,n in pairs(e.level_group)do
if j<=n[2]then
k=n[1]
break
end
end
if k then
l=e["level_reward"..k]
else
end
return l
end
function getRankRewardList(a)if a._rewardList then return a._rewardList end end
_B(_M,"showErrorCodeTips",4787)
function getTeamAdd(a)
local b=0
local c=0
local d=g.mainData.classicsFormationData:getFormationData()
for e,f in pairs(d)do
if not f.isTeamLeader and f:isHasAddAttr()then
b=b+1
end
if not f.isTeamLeader and a:isSameClanWithLeader(f)then
c=c+1
end
end
local h=g.databaseManager.classicsWarConfigReader:getDbByKey("active_reward_add")
local i=g.databaseManager.classicsWarConfigReader:getDbByKey("clan_reward_add")
local j={
liveHero={num=b,singleAdd=h},
guildHero={num=c,singleAdd=i}
}
return j
end
function isSameClanWithLeader(a,b)
if b==nil then return false end
local c=g.mainData.classicsFormationData:getLeaderHeroDto()
return(b.guildId==c.guildId and c.guildId~=0)
end
function getTeamInfoDataList(a)
local b=g.mainData.classicsWarData:getInviteData()
local c={}
for d,e in pairs(b)do
table.insert(c,e)
end
table.sort(c,function(a,b)
return a.time>b.time
end)
return c
end
function getRankDataList(a)return g.mainData.classicsWarData:getRankList()end
function getIsFighting(a)return a._isFighting end
function setIsFighting(a,b)a._isFighting=b end
function getIsInFightScene(a)return a._isInFightScene end
function setIsInFightScene(a,b)a._isInFightScene=b end
function checkClassicWarState(a)
if g.mainData.classicsWarData:isInAccountTime()then
g.moduleManager.open(g.panelNameConst.classicWarResPanel)
return true
end
return false
end
function cancelReadyOfTeam(a)
local b=g.mainData.classicsFormationData:getFormationData()
for c,d in pairs(b)do
if not d.isTeamLeader and not d.isNpc then
d:setReady(false)
end
end
end
function csGetInfo(a,b,c)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_GETINFO,function(a,d)
g.mainData.classicsWarData:parseData(a)
if not b and a.myTeamInfo.ret~="ok"then
g.mainData.classicsFormationData:cleanData()
end
if c then c()end
end,{})
end
function csGetRankList(a,b)
g.network:sendMsg(g.netConst.CS_CLASSICWAR_GETRANKLIST,function(a,c)
Logger.showTrace("===排行榜=======%s",a)
g.mainData.classicsWarData:setRankList(a)
if b then b()end
end,{})
end
function csCreateTeam(a,b)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_CREATETEAM,function(c,d)
Logger.showTrace("===手动创建队伍=======%s",c)
if c.ret=="ok"then
g.mainData.classicsFormationData:createTeamSuccess(c.team_info)
if b then b()end
else
a:showErrorCodeTips(c.ret)
end
end,{})
end
function csMatchTeam(a,b,c)
b=b or 0
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_MATCHTEAM,function(d,e)
Logger.showTrace("===自动匹配队伍=======%s",d)
if d.ret=="ok"then
g.mainData.classicsFormationData:matchTeamSucces(d.team_info,(b==0))
g.mainData.classicsWarData:removeInviteByTeamId(b)
if c then c(true)end
else
if d.ret=="no_team"then
g.mainData.classicsWarData:removeInviteByTeamId(b)
end
a:showErrorCodeTips(d.ret)
if c then c(false)end
end
end,{b})
end
function csQuitTeam(a,b)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_QUITTEAM,function(c,d)
Logger.showTrace("===手动退出退伍=======%s",c)
if c.ret=="ok"then
if a:checkIsAllNpc()then
g.moduleManager.close(g.panelNameConst.classicsWarFormationPanel)
end
g.mainData.classicsFormationData:cleanData()
if b then b()end
else
a:showErrorCodeTips(c.ret)
end
end,{})
end
function csOneKeyInvite(a,b)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_ONEKEYINVITE,function(c,d)
if c.ret=="ok"then
g.mainData.classicsFormationData:oneKeyInviteSuccess(c.team_info)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
if b then b()end
else
a:showErrorCodeTips(c.ret)
end
end,{})
end
function csReady(a,b)
if not b and g.mainData.classicsWarData.rewardTimes<=0 then
g.moduleManager.open(g.panelNameConst.classicsWarFightTipsPanel)
return
end
if b and g.mainData.classicsWarData:getLeastNoRewardFightNum()<=0 then
g.alertSuspend:showAlert(lang("translate_2567"))
g.mainData.classicsFormationData.isAutoReady=false
return
end
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_READY,function(b,c)
if b.ret=="ok"then
g.mainData.classicsFormationData:setSelfReady(true)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
else
a:showErrorCodeTips(b.ret)
end
end,{})
end
function csCancleReady(a,b)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_CANCLEREADY,function(c,d)
if c.ret=="ok"then
g.mainData.classicsFormationData:setSelfReady(false)
g.mainData.classicsFormationData.isAutoReady=false
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
if b then b()end
else
a:showErrorCodeTips(c.ret)
end
end,{})
end
function csKickOut(a,b,c)
if g.mainData.classicsFormationData.teamCreateType==g.classicsWarConst.TEAM_TYPE_AUTOMATCH then
g.alertSuspend:showAlert(lang("translate_2568"))
return
end
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_KICKOUT,function(b,d)
if b.ret=="ok"then
if c then c()end
else
a:showErrorCodeTips(b.ret)
end
end,{b.slotIndex})
end
function csSetOpenRoom(a,b)
local c=1
if g.mainData.classicsFormationData.isOpenRoom then
c=0
end
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_SETOPENROOM,function(d,e)
if d.ret=="ok"then
g.mainData.classicsFormationData.isOpenRoom=c==1
if b then b()end
else
a:showErrorCodeTips(d.ret)
end
end,{c})
end
function csCheckInfo(a,b)
FormationProxy:ins():sendGetOtherPositionInfoByMethod(g.netConst.CS_CLASSICSWAR_TEAMFORMATION,{b.serverId,b.pid,b.uid})
end
function csSendChartInfo(a,b,c)
g.network:sendMsg(g.netConst.CS_CLASSICWAR_CHART,function(a,b)
Logger.showTrace("========聊天返回 = %s",a)
g.alertSuspend:showAlert(lang("translate_2569"))
if c then c()end
end,{b})
end
function csBuyRewardTimes(a)
local b=g.databaseManager.vipReader:getClassicsWarBuyTimes(g.mainData.userdata.vip)-g.mainData.classicsWarData.buyRewardTimes
if b<=0 then
local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local d={
cancelCb=nil,
sureCb=c,
tip1=nil,
tip2=lang("world_team_31"),
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)
return
end
local e={}
e.pointDesc=lang("translate_2570")
local f=g.databaseManager.classicsWarConfigReader:getDbByKey("costNum")
local h=g.databaseManager.vipReader:getClassicsWarBuyTimes(g.mainData.userdata.vip)-g.mainData.classicsWarData.buyRewardTimes
e.limitMax=h
e.priceFun=function(a)return g.databaseManager.classicsWarConfigReader:getCostByNum(g.mainData.classicsWarData.buyRewardTimes,a)end
e.cancelBtnCb=function()sendNotification(g.noteConst.NOTE_CLASSICSWAR_CHECK_TIMER)end
e.sureBtnCb=function(b)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_BUYREWARDNUM,function(c,d)
if c.ret=="ok"then
local e=g.databaseManager.classicsWarConfigReader:getCostByNum(g.mainData.classicsWarData.buyRewardTimes,b)
g.costManager:spend(e)
g.alertSuspend:showAlert(lang("translate_2571"),nil,1)
g.mainData.classicsWarData:buyRewardTimesSuccess(b)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_CHECK_TIMER)
else
a:showErrorCodeTips(c.ret)
end
end,{b})
end
g.moduleManager.open(g.panelNameConst.alertBuyPointPanelNew,e)
end
function csStopFightMatch(a,b)
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_STOP,function(c,d)
if c.ret=="ok"then
a._isFighting=false
Logger.showTrace("================csStopFightMatch")
a._isInFightScene=false
g.mainData.classicsFormationData.isAutoFight=false
if b then b()end
if not a:checkClassicWarState()then
g.mainData.classicsFormationData:freFreshTeamInfo(c.team_info)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
else
a:showErrorCodeTips(c.ret)
end
end,{})
end
function csFight(a,b,c)
if g.mainData.classicsWarData:isInAccountTime()then return end
if not a:checkFormationIsFull()then
g.alertSuspend:showAlert(lang("translate_2572"))
return
end
if not a:checkFormationRight()then
g.alertSuspend:showAlert(lang("translate_2563"))
return
end
if not a:checkIsAllReady()then
g.alertSuspend:showAlert(lang("translate_2573"))
return
end
if not c and g.mainData.classicsWarData.rewardTimes==0 then
g.moduleManager.open(g.panelNameConst.classicsWarFightTipsPanel)
return
end
if g.mainData.classicsFormationData.teamCreateType==g.classicsWarConst.TEAM_TYPE_AUTOMATCH and g.mainData.classicsWarData.rewardTimes<=0 then
g.alertSuspend:showAlert(lang("translate_2574"))
return
end
if c and g.mainData.classicsWarData:getLeastNoRewardFightNum()<=0 then
g.alertSuspend:showAlert(lang("translate_2567"))
return
end
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_STARTFIGHT,function(c,d)
if c.ret=="ok"then
a._isFighting=true
a._isInFightScene=true
if b then b()end
else
a:showErrorCodeTips(c.ret)
end
end,{})
end
function _fightRecordPushHandler(a,b)
a._isFighting=true
a._isInFightScene=true
b.myTeamId=g.mainData.classicsFormationData.teamId
g.mainData.classicsFormationData:freFreshTeamInfo(b.team_info)
g.moduleManager.close(g.panelNameConst.classicsWarfightMatchPanel)
b.backCb=function()
a:_fightResult(b)
end
g.moduleManager.open(g.sceneNameConst.classicsWarFightScene,b,true)
end
function _fightResult(a,b)
a._figthCostType=g.classicsWarConst.CLASSICSWAR_FITHG_COST_REARDTIMES
if g.mainData.classicsWarData.rewardTimes<=0 then
a._figthCostType=g.classicsWarConst.CLASSICSWAR_FITHG_COST_NOREARDTIMES
end
local c=b
local d=ClassicsWarFightResultDto:new()
if g.mainData.classicsFormationData:isTeamLeader()then
d.isAutoResult=g.mainData.classicsFormationData.isAutoFight
else
d.isAutoResult=g.mainData.classicsFormationData.isAutoReady
end
d.fightResult=b.isWin
local e={}
local f=nil
local h=b.atkRet.atkRet or{}
for i,j in ipairs(h)do
local k=j[8]
if f==nil then f=k end
e[k]=e[k]or 0
e[k]=e[k]+1
if e[k]>e[f]then f=k end
end
Logger.showTrace("==========winNumMap = %s",e)
local l={}
local m=nil
local n=b.atkRet.winnerTeam
local o=b.atkRet.attack_team
local p=b.atkRet.defend_team
if n==b.atkRet.defend_team.team_id then
p=b.atkRet.attack_team
o=b.atkRet.defend_team
end
d.winTeam={}
for q,r in pairs(o.members)do
local s={}
s.name=r.extra.uname
s.htid=r.extra.htid
s.dressId=r.extra.dress_id
s.killNum=e[r.uuid]
table.insert(d.winTeam,s)
if f==r.uuid then
m=s
end
end
Logger.showTrace("=======赢得队伍 = %s",d.winTeam)
d.loseTeam={}
for t,u in pairs(p.members)do
local v={}
v.name=u.extra.uname
v.htid=u.extra.htid
v.dressId=u.extra.dress_id
v.killNum=e[u.uuid]
table.insert(d.loseTeam,v)
if f==u.uuid then
m=v
end
end
m=m or{}
local w=CopyAccountDto:new()
w.type=CopyAccountDto.TYPE_CLASSICS_WAR
w.myInfo={name=m.name}
local x=g.mainData.classicsWarData.rewardTimes
if a._figthCostType==g.classicsWarConst.CLASSICSWAR_FITHG_COST_REARDTIMES then
if x>0 then
x=x-1
end
end
w.lessNum=x
w.worldTeamRewardInfoArr={}
local y={title=lang("ui_3139"),rewardNum=b.point}
local z={title=lang("translate_2575"),rewardType=g.priceTypeConst.CLASSICWAR_COIN,rewardId=0,rewardNum=b.classic_war_coin}
if(b.point_bonus>0)then
y["addNum"]="+"..b.point_bonus
y["tips"]=string.format(lang("translate_2576"),c["reward_rate"]*100).."%)"
end
if(c["classic_war_coin_bonus"]>0)then
z["addNum"]="+"..c["classic_war_coin_bonus"]
z["tips"]=string.format(lang("translate_2576"),c["reward_rate"]*100).."%)"
end
table.insert(w.worldTeamRewardInfoArr,z)
table.insert(w.worldTeamRewardInfoArr,y)
w.backCb=function()
g.moduleManager.backScene()
a._isInFightScene=false
a:_fightOver(b)
end
if g.mainData.classicsFormationData:isTeamLeader()then
w.auto_close=g.mainData.classicsFormationData.isAutoFight
else
w.auto_close=g.mainData.classicsFormationData.isAutoReady
end
d.copyAccountDto=w
g.moduleManager.open(g.panelNameConst.classicsWarFightOverPanel,d)
Logger.showTrace("+==============_fightResult")
a._isFighting=false
end
function _fightOver(a,b)
Logger.showTrace("+================_fightOver")
local c=b.point or 0
if b.point_bonus then
c=c+b.point_bonus
end
g.mainData.classicsWarData:alerFightRecord(c)
local d=b.classic_war_coin or 0
if b.classic_war_coin_bonus then
d=d+b.classic_war_coin_bonus
end
g.mainData.userdata:addClassicWarCoin(d)
if a._figthCostType==g.classicsWarConst.CLASSICSWAR_FITHG_COST_REARDTIMES then
g.mainData.classicsWarData:alertRewardTimes(-1)
elseif a._figthCostType==g.classicsWarConst.CLASSICSWAR_FITHG_COST_NOREARDTIMES then
g.mainData.classicsWarData.noRewardFightNum=g.mainData.classicsWarData.noRewardFightNum+1
end
if a:checkClassicWarState()then return end
sendNotification(g.noteConst.NOTE_CLASSICSWAR_FIGHT_OVER)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end end)
_R("game/modules/classicsWar/compnent/ClassicWarRankBaseSprite",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"createInstance",239,"dispose",224,"freshSprite",2) end)
_R("game/modules/classicsWar/compnent/ClassicWarRankRankSprite",function(...) module(...,_SM"classicsWar.compnent.ClassicWarRankBaseSprite",_PS)
ClassicsWarRankCell=_RM"classicsWar.compnent.ClassicsWarRankCell"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
_B(_M,"ctor",2392)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_rank_listView")
a:addChild(a.panel)
a.ListView_item=a.panel:getUIByName("ListView_item")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_item,ClassicsWarRankCell,140,5,1,755,0)
a.Label_rankNum=a.panel:getUIByName("Label_rankNum")
a.Label_reward1=a.panel:getUIByName("Label_reward1")
a.Label_reward2=a.panel:getUIByName("Label_reward2")
end
function freshSprite(a)
a._proxy:csGetRankList(function()
a:_freshInfo()
end)
end
function _freshInfo(a)
local b=a._proxy:getRankDataList()
a._listView:resetData(b)
local c=a._proxy:getCruRankRewardInfo()
if c.cruId==nil then
a.Label_rankNum:setText(lang("translate_2560"))
a.Label_reward1:setText("0")
a.Label_reward2:setText("0")
else
a.Label_rankNum:setText(g.mainData.classicsWarData.rank)
local d=a._proxy:getRrankRewardLimitLevel(c.cruId)
if d then
a.Label_reward1:setText(d[1][3])
local e=d[2][3]
if e>=10000 then
a.Label_reward2:setText(math.floor(e/10000)..lang("ui_3210"))
else
a.Label_reward2:setText(e)
end
end
end
end end)
_R("game/modules/classicsWar/compnent/ClassicWarRankRewardSprite",function(...) module(...,_SM"classicsWar.compnent.ClassicWarRankBaseSprite",_PS)
ClassicsWarRankRewardCell=_RM"classicsWar.compnent.ClassicsWarRankRewardCell"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
_B(_M,"ctor",2392)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_reward_listView")
a:addChild(a.panel)
a.ListView_item=a.panel:getUIByName("ListView_item")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_item,ClassicsWarRankRewardCell,168,5,1,755,0)
a.Label_rankNum=a.panel:getUIByName("Label_rankNum")
a.Label_rankNum_target=a.panel:getUIByName("Label_rankNum_target")
a.Label_reward1=a.panel:getUIByName("Label_reward1")
a.Label_reward2=a.panel:getUIByName("Label_reward2")
a.Label_targetReward1=a.panel:getUIByName("Label_targetReward1")
a.Label_targetReward2=a.panel:getUIByName("Label_targetReward2")
end
function freshSprite(a)
local b=g.databaseManager.classicsWarRankRewardReader:getAllIds()
a._listView:resetData(b)
local c=a._proxy:getCruRankRewardInfo()
local d=0
if c.cruId==nil then
a.Label_rankNum:setText(lang("translate_2560"))
a.Label_reward1:setText("0")
a.Label_reward2:setText("0")
else
a.Label_rankNum:setText(g.mainData.classicsWarData.rank)
local e=a._proxy:getRrankRewardLimitLevel(c.cruId)
if e then
a.Label_reward1:setText(e[1][3])
d=e[2][3]
end
end
if d>=10000 then d=tostring(math.floor(d/10000))..lang("ui_3210")end
a.Label_reward2:setText(d)
d=0
if c.targetId==nil then
a.Label_rankNum_target:setText("1")
local f=a._proxy:getRrankRewardLimitLevel(1)
if f then
a.Label_targetReward1:setText(f[1][3])
d=f[2][3]
end
else
local h=g.databaseManager.classicsWarRankRewardReader:getRowById(c.targetId)
a.Label_rankNum_target:setText(h.rank[2])
local i=a._proxy:getRrankRewardLimitLevel(c.targetId)
if i then
a.Label_targetReward1:setText(i[1][3])
d=i[2][3]
end
end
if d>=10000 then d=tostring(math.floor(d/10000))..lang("ui_3210")end
a.Label_targetReward2:setText(d)
end end)
_R("game/modules/classicsWar/compnent/ClassicWarRankTitleSprite",function(...) module(...,_SM"classicsWar.compnent.ClassicWarRankBaseSprite",_PS)
ClassicsWarRankTitleCell=_RM"classicsWar.compnent.ClassicsWarRankTitleCell"
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_title_listView")
a:addChild(a.panel)
a.ListView_item=a.panel:getUIByName("ListView_item")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_item,ClassicsWarRankTitleCell,135,5,1,755,0)
a.Label_title=a.panel:getUIByName("Label_title")
a.Label_attr=a.panel:getUIByName("Label_attr")
a.Label_target_title=a.panel:getUIByName("Label_target_title")
a.Label_attr_target=a.panel:getUIByName("Label_attr_target")
end
function freshSprite(a)
local b=g.databaseManager.classicsWarTitleReader:getAllIds()
local c={}
for d,e in pairs(b)do
table.insert(c,1,e)
end
a._listView:resetData(c)
local f=g.mainData.classicsWarData:getTitleRecord()
a.Label_title:setText(f.title_name)
a.Label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.title_quality)))
a.Label_attr:setText(f.title_activate_attr_desc)
local h=f.id+1
if h<=b[#b]then
f=g.databaseManager.classicsWarTitleReader:getRowById(h)
a.Label_target_title:setText(f.title_name)
a.Label_target_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.title_quality)))
a.Label_attr_target:setText(f.title_activate_attr_desc)
else
a.Label_target_title:setText(f.title_name)
a.Label_target_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.title_quality)))
a.Label_attr_target:setText(f.title_activate_attr_desc)
end
end end)
_A("game/modules/classicsWar/compnent/ClassicWarRewardIconCell","game/modules/chess/copy/compnent/ChessPointRewardIconCell")
_R("game/modules/classicsWar/compnent/ClassicsWarMatchTeamInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
_B(_M,"dispose",1269,"ctor",2392)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_teamItem")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_title=a.panel:getUIByName("Label_title")
a.Button_go=a.panel:getUIByName("Button_go")
end
function setData(a,b,c)
a._data=b
a._index=c
a.Label_name:setText(a._data.leaderName)
local d=g.databaseManager.classicsWarTitleReader:getRowById(a._data.leaderTitleId)
a.Label_title:setText(d.title_name)
a.Label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.title_quality)))
local e=g.timeManager:getServerTime()-a._data.time
a.Label_time:setText(string.format(lang("translate_2579"),math.ceil(e/60)))
end
function setInviteCallBack(a,b)a._iniviteCallBack=b end
function _btnGoHandler(a)a._iniviteCallBack(a._data.teamId)end
function _creatEventTb(a)
local b={}
b.Button_go=function()a:_btnGoHandler()end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/classicsWar/compnent/ClassicsWarRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",224,"ctor",2392)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_rankItem")
a:addChild(a.panel)
a.Label_ranking=a.panel:getUIByName("Label_ranking")
a.Image_ranking=a.panel:getUIByName("Image_ranking")
a.Image_lvBg=a.panel:getUIByName("Image_lvBg")
a.Label_jifen=a.panel:getUIByName("Label_jifen")
a.Image_iconBg=a.panel:getUIByName("Image_iconBg")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_server=a.panel:getUIByName("Label_server")
a.Label_reward1=a.panel:getUIByName("Label_reward1")
a.Label_reward2=a.panel:getUIByName("Label_reward2")
a.Panel_fightnum=a.panel:getUIByName("Panel_fightnum")
a.powerNum=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_fightnum:addChild(a.powerNum)
end
function setData(a,b,c)
super.setData(a,b,c)
a.rankDto=b
a._index=c
a.Label_name:setText(a.rankDto.name)
a.Label_server:setText(g.util:getServerNameById(a.rankDto.serverId))
a.powerNum:setText(a.rankDto.power)
a.Label_ranking:setText(a.rankDto.rank)
local d=a._proxy:getRewardInfoByRank(a.rankDto.rank)
a.Label_reward1:setText(d[1][3])
local e=d[2][3]
if e>=10000 then
a.Label_reward2:setText(math.floor(e/10000)..lang("ui_3210"))
else
a.Label_reward2:setText(e)
end
a.Label_jifen:setText(string.format(lang("translate_779"),a.rankDto.point))
if a.rankDto.rank<=3 then
a.Label_ranking:setVisible(false)
a.Image_ranking:setVisible(true)
a.Image_lvBg:setVisible(false)
a.Image_ranking:loadTexture(string.format("%spublic_icon_rank%s.png",g.resPathConst.PublicSourceIcon,a.rankDto.rank))
else
a.Label_ranking:setVisible(true)
a.Image_ranking:setVisible(false)
a.Image_lvBg:setVisible(true)
end
a.Image_iconBg:removeAllChildrenWithCleanup(true)
local f=HeadIcon:new()
local h={}
h.utid=a.rankDto.htid
h.size=100
h.quality=a.rankDto.quality
h.fashionId=a.rankDto.dressId
f:setData(h)
a.Image_iconBg:addChild(f)
end end)
_R("game/modules/classicsWar/compnent/ClassicsWarRankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ClassicWarRewardIconCell=_RM"classicsWar.compnent.ClassicWarRewardIconCell"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
_B(_M,"dispose",224,"ctor",2392)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_rewardItem")
a:addChild(a.panel)
a.ListView_rewards=a.panel:getUIByName("ListView_rewards")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_rewards,ClassicWarRewardIconCell,100,0,1,100,0)
a.Label_rank=a.panel:getUIByName("Label_rank")
end
function setData(a,b,c)
super.setData(a,b,c)
a._id=b
a._index=c
a._record=g.databaseManager.classicsWarRankRewardReader:getRowById(a._id)
if a._record.rank[1]==a._record.rank[2]then
a.Label_rank:setText(string.format(lang("armRecuit_5"),a._record.rank[1]))
else
a.Label_rank:setText(string.format(lang("world_team_4"),a._record.rank[1],a._record.rank[2]))
end
local d=a._proxy:getRrankRewardLimitLevel(a._id)
a._listView:resetData(d)
end end)
_R("game/modules/classicsWar/compnent/ClassicsWarRankTitleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_titleItem")
a:addChild(a.panel)
a.Label_title=a.panel:getUIByName("Label_title")
a.Label_affix=a.panel:getUIByName("Label_affix")
a.Label_jifen=a.panel:getUIByName("Label_jifen")
a.Label_rank=a.panel:getUIByName("Label_rank")
end
function setData(a,b,c)
super.setData(a,b,c)
a._id=b
a._index=c
a._record=g.databaseManager.classicsWarTitleReader:getRowById(a._id)
a.Label_title:setText(a._record.title_name)
a.Label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._record.title_quality)))
a.Label_affix:setText(a._record.title_activate_attr_desc)
a.Label_jifen:setText(a._record.title_need_point)
if a._record.title_need_rank then
a.Label_rank:setText(a._record.title_need_rank)
else
a.Label_rank:setText(lang("ui_2017"))
end
end end)
_R("game/modules/classicsWar/data/ClassicsFormationData",function(...) module(...,_SC"BindableData",_PS)
ClassicsWarHeroDto=_RS"classicsWar.ClassicsWarHeroDto"
teamId=nil
teamCreateType=nil
createTime=nil
startTime=nil
allReadyTime=nil
formationMap=nil
isOpenRoom=nil
isChatBubble=nil
isAutoFight=nil
isAutoReady=nil
function ctor(a)super.ctor(a)a:_regSc()end
function _regSc(a)
if a._regScTag then return end
a._regScTag=true
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_JOIN,function(b)if a:cruIsInTeam()then a:_newHeroJoinHandler(b)end end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_QUIT,function(b)a:_heroQuitHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_READY,function(b)a:_heroReadylHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_STARTMATCH,function(b)a:_startMatchHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_STOPMATCH,function(b)a:_stopMatchPushHandler(b)end)
g.network:regPushCallback(g.netConst.SV_CLASSICSWAR_ADJUST,function(b)a:_adjustPushHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_TEAMDISMISS,function(b)a:teamDismissPushHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_LEAGERCHANGE,function(b)a:_leaderChangePushHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_OVERTIMEDISMISS,function(b)a:_overTimeDismissPushHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_CHAT,function(b)a:_chatPushHandler(b)end)
g.network:regPushCallback(g.netConst.SC_CLASSICSWAR_KICK,function(b)a:_kickPushHandler(b)end)
end
function cleanData(a)
a.teamCreateType=nil
a.formationMap={}
a.isChatBubble=true
a.isAutoReady=false
a.isAutoFight=false
a.teamId=nil
end
function cruIsInTeam(a)if a.teamId~=nil then return true end return false end
function freFreshTeamInfo(a,b)a:_freshTeamInfo(b)end
function _freshTeamInfo(a,b)
a.teamId=b.team_id
a.createTime=b.create_time
a.startTime=b.start_time
a.isOpenRoom=b.is_allow==1
local c=b.members or{}
a.formationMap={}
for d,e in pairs(c)do
local f=ClassicsWarHeroDto:new()
local g=tonumber(d)
f:setData(e,g)
a.formationMap[g]=f
end
end
function createTeamSuccess(a,b)
a:cleanData()
a.teamCreateType=g.classicsWarConst.TEAM_TYPE_CREATE
a:_freshTeamInfo(b)
end
function matchTeamSucces(a,b,c)
a:cleanData()
if c then
a.teamCreateType=g.classicsWarConst.TEAM_TYPE_AUTOMATCH
else
a.teamCreateType=g.classicsWarConst.TEAM_TYPE_INVITE
end
a:_freshTeamInfo(b)
end
function oneKeyInviteSuccess(a,b)a:_freshTeamInfo(b)end
function setSelfReady(a,b)local c=a:getSelfDto()c:setReady(b)end
function getSelfReady(a)local b=a:getSelfDto()return b.isReady end
function _newHeroJoinHandler(a,b)
if b.ret~="ok"then return end
a:_freshTeamInfo(b.team_info)
local c=a:getSelfDto()
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
function _heroQuitHandler(a,b)
if b.ret~="ok"then return end
a:_freshTeamInfo(b.team_info)
local c=a:getSelfDto()
if c==nil then
a:cleanData()
sendNotification(g.noteConst.NOTE_CLASSICSWAR_OUT_TEAM)
return
else
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
end
function _heroReadylHandler(a,b)
Logger.showTrace("====准备推送信息  = %s",b)
local c=a.formationMap[b.index]
c:setReady(b.isReady==1)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
function _startMatchHandler(a,b)
if b.ret~="ok"then return end
sendNotification(g.noteConst.NOTE_CLASSICSWAR_STARTMATCH)
end
function _stopMatchPushHandler(a,b)
if b.ret~="ok"then return end
a:_freshTeamInfo(b.team_info)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_STOPMATCH)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
function _adjustPushHandler(a,b)
Logger.showTrace("=========阵容调整推送 = %s",b)
if b.ret~="ok"then return end
if a:isTeamLeader()then return end
local c,d=b.source_pos,b.tar_pos
a:changeSlotSuccess(c,d)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
_B(_M,"teamDismissPushHandler",2302,"_overTimeDismissPushHandler",2302)
function _leaderChangePushHandler(a,b)
if b.ret~="ok"then return end
local c=b.old_leader
local d=a.formationMap[c]
if d:isSelf()then
a:cleanData()
sendNotification(g.noteConst.NOTE_CLASSICSWAR_OUT_TEAM)
return
end
local e=b.new_leader
local f=b.team_info
a:_freshTeamInfo(f)
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
function _chatPushHandler(a,b)
Logger.showTrace("======聊天推送 = %s",b)
local c={}
c.slotIndex=b.index
c.str=b.msg
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHAT,c)
end
function _kickPushHandler(a,b)
local c=b.index
local d=a.formationMap[c]
a.formationMap[c]=nil
if d:isSelf()then
a:cleanData()
sendNotification(g.noteConst.NOTE_CLASSICSWAR_OUT_TEAM)
return
else
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end
end
function changeSlotSuccess(a,b,c)
local d=a.formationMap[b]
local e=a.formationMap[c]
a.formationMap[b],a.formationMap[c]=a.formationMap[c],a.formationMap[b]
d:setSlotIndex(c)
if e then
e:setSlotIndex(b)
end
end
function isTeamLeader(a)
for b,c in pairs(a.formationMap)do
if c.isTeamLeader and c:isSelf()then
return true
end
end
return false
end
function getFormationData(a)return a.formationMap or{}end
function getSelfDto(a)
for b,c in pairs(a.formationMap)do
if c.pid==g.mainData.userdata.pid and c.serverId==g.mainData.userdata.server_id then
return c
end
end
end
function getLeaderHeroDto(a)
for b,c in pairs(a.formationMap)do
if c.isTeamLeader then
return c
end
end
end end)
_R("game/modules/classicsWar/fight/ClassicsWarFightHero",function(...) module(...,_SU"BaseUI",_PS)ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"
_B(_M,"createInstance",239)
function dispose(a)g.assetManager:removeHeroRes(a.heroDto.motion_id)a:_removeNote()a:_removeRes()a:_removeEffectCache()super.dispose(a)end
_B(_M,"_loadRes",4925,"_removeRes",4926,"_removeEffectCache",5734,"_addNote",2,"_removeNote",2)
function ctor(a,b)super.ctor(a,b)a._effect_cache={}a._process_cache={}a:_initLayout()a:_addNote()end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_classics_war_battlebody"a.panel:setAnchorPoint(ccp(.5,0))a:addChild(a.panel)a.Panel_hero=a.panel:getUIByName"Panel_hero"a.Label_name=a.panel:getUIByName"Label_name"a.Label_zhanli=a.panel:getUIByName"Label_zhanli"a.infoBg=a.panel:getUIByName"Image_bg"local b=a.panel:getUIByName"ProgressBar_blood"b:setVisible(false)local c=a.panel:getUIByName"Image_blood_ditu"local d=CCSprite:create"jsonUI/publicSource/bar/public_bar_zhandouxuetiao.png"a.HpProgressBar=CCProgressTimer:create(d)a.HpProgressBar:setType(kCCProgressTimerTypeBar)a.HpProgressBar:setMidpoint(ccp(0,0))a.HpProgressBar:setBarChangeRate(ccp(1,0))a.HpProgressBar:setAnchorPoint(ccp(.5,.5))c:addNode(a.HpProgressBar)end
function setData(a,b)a.heroDto=b a:_addArmature()a:_bindingFrameEvent()a:_getEffectPath()a:_loadRes()a.Label_name:setText(b.name)if b.fight_force>=1000000 then b.fight_force=math.floor(b.fight_force/10000)..lang"ui_3210"end a.Label_zhanli:setText(lang"ui_705"..b.fight_force)a.HpProgressBar:setPercentage(b.hp/b.maxHp*100)if b.isFlip then a.armature:setScaleX(-1*.5)a.armature:setScaleY(.5)else a.armature:setScale(.5)end end
function _getEffectPath(a)a._effect_path={}local b=a.heroDto.htid local c=a.heroDto.dress_id local d=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b)local e={}if 1==d then table.insert(e,"EFFECT_male")table.insert(e,"PROCESS_male")elseif 2==d then table.insert(e,"EFFECT_female")table.insert(e,"PROCESS_female")end local f=g.databaseManager.effectReader local h=g.databaseManager.fashionReader:getRowById(tonumber(c))for i,j in pairs(e)do local k=h[j]for l,m in pairs(k)do for n,o in pairs(m)do if o and o>0 then local p=f:getRowById(o)local q=p.effect table.insert(a._effect_path,q)end end end end end
function _addArmature(a)local b=g.databaseManager.heroReader:getInfoById(a.heroDto.htid)local c=g.databaseManager.fashionReader:getRowById(a.heroDto.dress_id)local d=c.model[b.sex]a.heroDto.motion_id=d g.assetManager:loadRoleRes(d)local e={type=g.modelConst.MT_NPC,motion_id=d,npcData={}}a.armature=g.actionDisplayManager:creatActionSprite(e)if a.armature and a.armature.motionArmature and a.armature.motionArmature.getAnimation then a.armature.motionArmature:getAnimation():setSpeedScale(2.5)end a.armature:setPosition(ccp(0,0))a.Panel_hero:addNode(a.armature)end
function setHpPercent(a,b)a.HpProgressBar:setPercentage(b)end
function setCallBack(a,b)a.armature:setCallBack(b)end
function playArmature(a,b)a.armature:playArmature(b)end
function playerAttack(a,b)a:_playMajorHeroAttackEffect(b)end
function _playMajorHeroAttackEffect(a,b)local c={"SKILL_BANDIT1","SKILL_BANDIT2","SKILL_BANDIT3"}a.armature:setCallBack(function()a.armature:setCallBack(nil)if b then b()end end)a.armature:playArmature(c[3])end
function _getBodyPositionByType(a,b,c)local d if b==0 then d=a.armature:getconvertPosition("mode_body",c)elseif b==1 then d=a.armature:getconvertPosition("mode_head",c)else d=a.armature.motionArmature:convertToWorldSpace(ccp(0,0))if c then d=a.armature:getParent():convertToNodeSpace(d)else d=a.armature:convertToNodeSpace(d)end end return d end
function _addEffect(a,b)local c=b.effect local d={}d.type=g.modelConst.MT_EFFECT d.motion_id=c local e if a._effect_cache[c]then e=a._effect_cache[c]e:setVisible(true)e:setScale(1)else e=g.actionDisplayManager:creatActionSprite(d)a._effect_cache[c]=e a.armature:addChild(e)end e:setCallBack(function()e:setVisible(false)e:setScale(1)end)if b.id then e:setEffectInfo(b.id)end local f=b.hanging_point local h=b.is_not_flip local i=b.rand_offset local j f=f or 2 local k=b.layer or 0 e:setZOrder(k+a:getZOrder())if h then e:setScaleX(e:getScaleX()*-1)end j=a:_getBodyPositionByType(f)if i then if i~=0 then j.x=j.x+getDZJRandom(-i,i)j.y=j.y+getDZJRandom(-i,i)end end e:setPosition(j)e:playArmatureWithIndex(0)return e end
function _addGlobalEffect(a,b)local c=b local d=c.position local e=c.effectData local f={}f.type=g.modelConst.MT_EFFECT f.motion_id=e.effect local h if a._process_cache[f.motion_id]then h=a._process_cache[f.motion_id]h:setScale(1)h:setVisible(true)else h=g.actionDisplayManager:creatActionSprite(f)a._process_cache[f.motion_id]=h a:addNode(h)end if a.heroDto.isFlip then h:setScaleX(h:getScaleX()*-1)end h:setCallBack(function()h:setVisible(false)end)h:setEffectInfo(e.id)h:updataZOrder()h:setZOrder(2)h:setPosition(d.x,d.y)h:playArmatureWithIndex(0)end
function _bindingFrameEvent(a)a.armature.motionArmature:getAnimation():setFrameEventCallFunc(function(b,c,d,e)if string.find(c,"EFFECT")then a:frameEventCallBack(c,1)elseif string.find(c,"PROCESS")then a:frameEventCallBack(c,2)end end)end
function frameEventCallBack(a,b,c)if not b or not c then return end local d=a.heroDto.htid local e=a.heroDto.dress_id local f local h local i=g.databaseManager.currentConfigReader:getHeroTypeByUtid(d)if 1==c then h=tonumber(string.sub(b,string.len"EFFECT"+1,string.len(b)))if 1==i then f="EFFECT_male"elseif 2==i then f="EFFECT_female"end elseif 2==c then h=tonumber(string.sub(b,string.len"PROCESS"+1,string.len(b)))if 1==i then f="PROCESS_male"elseif 2==i then f="PROCESS_female"end end local j=g.databaseManager.effectReader local k=g.databaseManager.fashionReader:getRowById(tonumber(e))local l=k[f]local m=l[h]or{}for n,o in pairs(m)do if o and o>0 then local p=j:getRowById(o)if 1==c then a:_addEffect(p)else local q={}q.position=ccp(0,0)q.effectData=p a:_addGlobalEffect(q)end end end end
_B(_M,"playSoundEffect",2172)
function showHeroInfo(a,b)a.infoBg:setVisible(b)end end)
_R("game/modules/classicsWar/fight/ClassicsWarFightSceneNew",function()return function(...) module(...,_SU"BaseScene",_PS)ClassicsWarFightHero=_RM"classicsWar.fight.ClassicsWarFightHero"local c=g.config.fixSize.width local e=g.config.fixSize.height local t=c/2-350 local u=c/2-250 local v=c/2-150 local w=c/2+150 local x=c/2+250 local y=c/2+350 local l=e/2+132 local m=e/2 local n=e/2-142 local D=c/2-450 local E=c/2-350 local F=c/2-250 local G=c/2-150 local H=c/2+150 local I=c/2+250 local J=c/2+350 local K=c/2+450 local j=e/2+114 local k=e/2-115 local P=c/2+450 local Q=c/2-450 local d=e/2-50 local R={[2]={maxLine=3,pos={{x=v,y=l},{x=u,y=l},{x=t,y=l},{x=v-10,y=m},{x=u-20,y=m},{x=t-30,y=m},{x=v-20,y=n},{x=u-40,y=n},{x=t-60,y=n},{x=w,y=l},{x=x,y=l},{x=y,y=l},{x=w+10,y=m},{x=x+20,y=m},{x=y+30,y=m},{x=w+20,y=n},{x=x+40,y=n},{x=y+60,y=n}},line={[1]=1,[2]=1,[3]=1,[4]=2,[5]=2,[6]=2,[7]=3,[8]=3,[9]=3,[10]=1,[11]=1,[12]=1,[13]=2,[14]=2,[15]=2,[16]=3,[17]=3,[18]=3},movePos={toPos={[1]={3,2,1,10,11,12},[2]={6,5,4,13,14,15},[3]={9,8,7,16,17,18}}},bgPos={[1]={x=c/2,y=l,bridgeScale=.8},[2]={x=c/2,y=m,bridgeScale=.9},[3]={x=c/2,y=n,bridgeScale=1}},atkBuildingPos={[1]={d},[2]={d+30,d-30},[3]={d+80,d,d-80},[4]={d+120,d+30,d-30,d-120},[5]={d+160,d+80,d,d-80,d-160}},buildingHp={team1={1,1,1},team2={1,1,1}},team2PosAddNumber=9,roadRes={"public_bg_road1.png","public_bg_road2.png","public_bg_road3.png"},buildRes={team1="guanduzhizhanTX_jianta_1",team2="guanduzhizhanTX_jianta_2"},buildingPos={team1={[1]={x=c/2-495,y=e/2+212,buildingScale=.8},[2]={x=c/2-545,y=e/2+91,buildingScale=.9},[3]={x=c/2-604,y=e/2-44,buildingScale=1}},team2={[1]={x=c/2+495,y=e/2+212,buildingScale=.8},[2]={x=c/2+545,y=e/2+91,buildingScale=.9},[3]={x=c/2+604,y=e/2-44,buildingScale=1}}}},[1]={maxLine=2,pos={{x=G+20,y=j},{x=F+20,y=j},{x=E+20,y=j},{x=D+20,y=j},{x=G,y=k},{x=F-10,y=k},{x=E-20,y=k},{x=D-30,y=k},{x=H-20,y=j},{x=I-20,y=j},{x=J-20,y=j},{x=K-20,y=j},{x=H,y=k},{x=I+10,y=k},{x=J+20,y=k},{x=K+30,y=k}},line={[1]=1,[2]=1,[3]=1,[4]=1,[5]=2,[6]=2,[7]=2,[8]=2,[9]=1,[10]=1,[11]=1,[12]=1,[13]=2,[14]=2,[15]=2,[16]=2},movePos={toPos={[1]={4,3,2,1,9,10,11,12},[2]={8,7,6,5,13,14,15,16}}},bgPos={[1]={x=c/2,y=j+3,bridgeScale=.8},[2]={x=c/2,y=k-1,bridgeScale=1}},atkBuildingPos={[1]={d},[2]={d+30,d-30},[3]={d+80,d,d-80},[4]={d+120,d+30,d-30,d-120},[5]={d+160,d+80,d,d-80,d-160}},buildingHp={team1=5,team2=5},team2PosAddNumber=8,roadRes={"public_bg_road1.png","public_bg_road3.png"},buildRes={team1="guanduzhizhanTX_junying",team2="guanduzhizhanTX_junying"},buildingPos={team1={x=c/2-568,y=e/2+80},team2={x=c/2+568,y=e/2+80}},drawConfig={bridgePos={x=c/2,y=e/2,bridgeScale=.8}}}}local z={[2]="juntuanzhanTX_shuangsha",[3]="juntuanzhanTX_sansha",[4]="guanduzhizhanTX_juesha"}local S={[2]=g.soundConst.SOUND_LEGION_BATTLE_KILL_2,[3]=g.soundConst.SOUND_LEGION_BATTLE_KILL_3,[4]=704}local s={"guanduzhizhanTX_kaizhan_up","guanduzhizhanTX_kaizhan_down"}local A="guanduzhizhanTX_CG"
function getName(a)return g.sceneNameConst.classicsWarFightScene end
function dispose(a)a.sceneEffectSprite:removeFromParentAndCleanup(true)a:_removeRes()super.dispose(a)end
_B(_M,"_addNote",2,"_removeNote",2)
function _loadRes(a)for b,c in pairs(z)do g.assetManager:loadRes("common/"..c)end for d,e in ipairs(s)do g.assetManager:loadRes("common/"..e)end g.assetManager:loadRes("common/"..A)end
function _removeRes(a)for b,c in pairs(z)do g.assetManager:removeRes("common/"..c)end for d,e in ipairs(s)do g.assetManager:removeRes("common/"..e)end for f=1,2 do g.assetManager:removeRes("common/"..a.mapConfigInfo.buildRes["team"..f])end g.assetManager:removeRes("common/"..A)end
function ctor(a,b)super.ctor(a)a.options=b a.fightSceneType=a.options.type a.mapConfigInfo=R[a.fightSceneType]a.buildingList={team1={},team2={},buildingHp={},buildingHpImageList={},buildingHpPanel={}}a.headIconList={}a.bridgeList={}a:_loadRes()a:_initScene()a:sceneReady()end
function _initScene(a)local b=ImageView:create()b:loadTexture(g.resPathConst.PublicSource.."big/public_big_battleground1.jpg")b:setPosition(ccp(c/2,e/2))b:setAnchorPoint(ccp(1,.5))a:addChild(b)local d=ImageView:create()d:loadTexture(g.resPathConst.PublicSource.."big/public_big_battleground2.jpg")d:setPosition(ccp(c/2,e/2))d:setAnchorPoint(ccp(0,.5))a:addChild(d)for f,h in ipairs(a.mapConfigInfo.bgPos)do local i=ImageView:create()i:loadTexture(g.resPathConst.PublicSource.."bg/"..a.mapConfigInfo.roadRes[f])i:setPosition(ccp(h.x,h.y))a:addChild(i,1)local j=ImageView:create()j:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_bridge.png")j:setPosition(ccp(h.x,h.y+4))j:setScale(h.bridgeScale)table.insert(a.bridgeList,j)a:addChild(j,2)end local k={}k.type=g.modelConst.MT_NORMALEFFECT k.motion_id=A a.sceneEffectSprite=g.actionDisplayManager:creatActionSprite(k)a.sceneEffectSprite:setPosition(ccp(c/2,e/2))a.sceneEffectSprite:play()a:addChild(a.sceneEffectSprite,1)if a.fightSceneType==1 then for l=1,2 do local m=a.mapConfigInfo.buildRes["team"..l]g.assetManager:loadRes("common/"..m)local n={}n.type=g.modelConst.MT_NORMALEFFECT n.motion_id=m local o=g.actionDisplayManager:creatActionSprite(n)local p=a.mapConfigInfo.buildingPos["team"..l]o:setPosition(ccp(p.x,p.y))o:playArmatureWithIndex(0)a:addChild(o,5)if l==1 then o:setScaleX(-1)end local q=g.baseJsonUI:new"UI_classics_war_buildblood"q:getUIByName"Image_blood_bg2":setVisible(false)q:setPosition(ccp(p.x,p.y))if l==2 then q:setScaleX(-1)end q:setVisible(false)a:addChild(q,6)local r={}for s=1,a.mapConfigInfo.buildingHp["team"..l]do r[s]=q:getUIByName("Image_blood"..s)end a.buildingList["team"..l]=o a.buildingList.buildingHpImageList["team"..l]=r a.buildingList.buildingHp["team"..l]=a.mapConfigInfo.buildingHp["team"..l]a.buildingList.buildingHpPanel["team"..l]=q end elseif a.fightSceneType==2 then for t=1,2 do a.buildingList.buildingHp["team"..t]={}a.buildingList.buildingHpImageList["team"..t]={}a.buildingList.buildingHpPanel["team"..t]={}local u=a.mapConfigInfo.buildRes["team"..t]g.assetManager:loadRes("common/"..u)for v,w in ipairs(a.mapConfigInfo.buildingPos["team"..t])do local x={}x.type=g.modelConst.MT_NORMALEFFECT x.motion_id=u local y=g.actionDisplayManager:creatActionSprite(x)y:setPosition(ccp(w.x,w.y))y:playArmatureWithIndex(0)y:setScale(w.buildingScale)a:addChild(y,5)local z=g.baseJsonUI:new"UI_classics_war_buildblood"z:getUIByName"Image_blood_bg1":setVisible(false)z:setPosition(ccp(w.x,w.y))if t==2 then z:setScaleX(-1)end z:setVisible(false)a:addChild(z,6)local B={}B[1]=z:getUIByName"Image_blood"a.buildingList.buildingHpImageList["team"..t][v]=B table.insert(a.buildingList["team"..t],y)a.buildingList.buildingHp["team"..t][v]=a.mapConfigInfo.buildingHp["team"..t][v]a.buildingList.buildingHpPanel["team"..t][v]=z end end end a.headIconPanel=g.baseJsonUI:new"UI_classics_war_battleground"a.headIconPanel:setPosition(ccp(c/2,e/2))a.headIconPanel:setAnchorPoint(ccp(.5,.5))a:addChild(a.headIconPanel,10)end
function _initData(a)a.teamData={team1={},team2={}}if a.nowFightRound==1 then for b,c in pairs(a.options.atkRet.attack_team.members)do local d={pId=c.uuid,playerName=c.extra.uname,fight_force=c.fight_force,pos=tonumber(b),htid=c.extra.htid,dress_id=c.extra.dress_id,hp=0,maxHp=0,killNumber=0}table.insert(a.teamData.team1,d)end for e,f in pairs(a.options.atkRet.defend_team.members)do local g={pId=f.uuid,playerName=f.extra.uname,fight_force=f.fight_force,pos=tonumber(e)+a.mapConfigInfo.team2PosAddNumber,htid=f.extra.htid,dress_id=f.extra.dress_id,hp=0,maxHp=0,killNumber=0}table.insert(a.teamData.team2,g)end elseif a.nowFightRound==2 then for h,i in ipairs(a.fightData.line)do for j=1,2 do for k,l in ipairs(i["team"..j])do local m={pId=l.fightInfo.pId,playerName=l.fightInfo.playerName,fight_force=l.fightInfo.fight_force,pos=l.fightInfo.pos,htid=l.fightInfo.htid,dress_id=l.fightInfo.dress_id,hp=l.fightInfo.hp,maxHp=l.fightInfo.maxHp,killNumber=0,entityPos=l.fightInfo.entityPos}table.insert(a.teamData["team"..j],m)end end end table.sort(a.teamData.team1,function(a,b)return a.entityPos<b.entityPos end)table.sort(a.teamData.team2,function(a,b)return a.entityPos<b.entityPos end)for n,o in ipairs(a.teamData.team1)do o.pos=n end for p,q in ipairs(a.teamData.team2)do q.pos=p+a.mapConfigInfo.team2PosAddNumber end end local r={}for s,t in pairs(a.options.atkRet.atkRet)do if a.nowFightRound==t[1]then if not r[t[2]]then r[t[2]]={}end local u,v,w,x=0,0,0,0 for y,z in pairs(t[9][1][1])do u=u+z.curHp end for A,B in pairs(t[9][1][2])do w=w+B.curHp end for C,D in pairs(t[9][2][1])do v=v+D.curHp end for E,F in pairs(t[9][2][2])do x=x+F.curHp end r[t[2]][t[3]]={player1={pId=t[4],beforeHp=u,afterHp=v},player2={pId=t[5],beforeHp=w,afterHp=x},win=t[8]}if t[3]==1 and a.nowFightRound==1 then for G,H in ipairs(a.teamData.team1)do if H.pId==t[4]then H.hp=u H.maxHp=u break end end for I,J in ipairs(a.teamData.team2)do if J.pId==t[5]then J.hp=w J.maxHp=w break end end end end end a.fightData={round={},line={[1]={team1={},team2={}},[2]={team1={},team2={}},[3]={team1={},team2={}}}}if a.options.myTeamId==a.options.atkRet.attack_team.team_id then a.myTeam=1 else a.myTeam=2 end a.fightData.round=r a.backCb=a.options.backCb a.fightEndTag=false end
function _initFormation(a)local b for c=1,2 do for d,e in ipairs(a.teamData["team"..c])do local f=a:_addRole(e,c==2)local h={hero=f,fightInfo=e}h.fightInfo.entityPos=e.pos b=a.mapConfigInfo.line[e.pos]table.insert(a.fightData.line[b]["team"..c],h)end end for i,j in pairs(a.headIconList)do j:removeFromParentAndCleanup(true)end a.headIconList={}for k=1,10 do local l if k>5 then l=a.teamData.team2[k-5]else l=a.teamData.team1[k]end local m=a.headIconPanel:getUIByName("Panel_player"..k)if l then local n=g.databaseManager.heroReader:getRowById(l.htid)local o=g.userHeadManager:getUserHead(nil,nil,80,80,l.htid,nil,n.init_quality,l.dress_id)o:ignoreAnchorPointForPosition(false)o:setAnchorPoint(ccp(0,0))o:setPosition(ccp(0,20))local p=Label:create()p:setFontSize(24)p:setAnchorPoint(ccp(.5,.5))p:setColor(ccc3(g.qualityColourConst.getColourByQualityId(n.init_quality)))g.util.addLabelStrokeHex(p,"000000",1)p:setPosition(ccp(60,-20))o:addChild(p)p:setText(l.playerName)m:addNode(o)g.util:shader(o,0)a.headIconList[l.pId]=o end end end
function sceneReady(a)super.sceneReady(a)a.nowFightRound=1 a:_startFight()end
function _addRole(a,b,c)local d={htid=b.htid,dress_id=b.dress_id,name=b.playerName,fight_force=b.fight_force,hp=b.hp,maxHp=b.maxHp,isFlip=c}local e=ClassicsWarFightHero:new()e:setData(d)local f=a.mapConfigInfo.pos[b.pos]e:setPosition(ccp(f.x,f.y))local g=a.mapConfigInfo.line[b.pos]local h=0 if g==1 then h=4 elseif g==2 then h=5 elseif g==3 then h=5 end a:addChild(e,h)return e end
function _startFight(a)a.nowRound=0 a:_initData()a:_initFormation()a:_nextRound()end
function _nextRound(a)a.nowRound=a.nowRound+1 a.winner={}a.nowRoundFightNum=0 for c=1,a.mapConfigInfo.maxLine do local d=a.fightData.round[c]if d and d[a.nowRound]then a.nowRoundFightNum=a.nowRoundFightNum+1 end end for e=1,a.mapConfigInfo.maxLine do local f=a.fightData.round[e]if f and f[a.nowRound]then local g=f[a.nowRound]local h,i=a:_getAttackPlayer(e)if h and i then if g.player1 .pId~=h.fightInfo.pId or g.player2 .pId~=i.fightInfo.pId then local j=b+1 end if g.win==h.fightInfo.pId then a.winner[e]=1 h.fightInfo.hp=g.player1 .afterHp i.fightInfo.hp=0 else a.winner[e]=2 h.fightInfo.hp=0 i.fightInfo.hp=g.player2 .afterHp end a:_moveToAttackPos(e,h,i)end end end end
function _moveToAttackPos(a,b,d,f)local h=a.mapConfigInfo.pos[d.fightInfo.pos]local i=a.mapConfigInfo.pos[f.fightInfo.pos]local j=(h.x+i.x)/2 local k=h.y local l=CCArray:create()local m=CCMoveTo:create(10/60,ccp(j-45,k))l:addObject(m)l:addObject(CCCallFunc:create(function()local h=function(h,i)local j,k,l=nil if a.winner[b]==1 then k=f j=d l=a.fightData.line[b].team2 else k=d j=f l=a.fightData.line[b].team1 end for m=#l,1,-1 do if l[m].fightInfo.pId==k.fightInfo.pId then table.remove(l,m)break end end local n=a.headIconList[k.fightInfo.pId]g.util:shader(n,1,true)local o=j.fightInfo.hp/j.fightInfo.maxHp*100 j.hero:setHpPercent(o)j.hero:playArmature(g.fightConst.STAND_)j.fightInfo.killNumber=j.fightInfo.killNumber+1 if a.myTeam==a.winner[b]and j.fightInfo.killNumber>=2 then local p=S[j.fightInfo.killNumber]AudioEngine.playEffectByID(p)local q={}q.type=g.modelConst.MT_NORMALEFFECT q.motion_id=z[j.fightInfo.killNumber]local r=g.actionDisplayManager:creatActionSprite(q)r:setCallBack(function()r:removeFromParentAndCleanup(true)end)r:setPosition(ccp(c/2+30,e/2))r:play()a:addChild(r,10)end k.hero:setCallBack(function()k.hero:dispose()k.hero:removeFromParentAndCleanup(true)a:_moveRound(b)end)k.hero:playArmature(g.fightConst.DEATH_)end d.hero:playerAttack(h)end))d.hero:playArmature(g.fightConst.MOVE_)d.hero:runAction(CCSequence:create(l))local n=CCArray:create()local o=CCMoveTo:create(10/60,ccp(j+45,k))n:addObject(o)n:addObject(CCCallFunc:create(function()f.hero:playerAttack()end))f.hero:playArmature(g.fightConst.MOVE_)f.hero:runAction(CCSequence:create(n))end
function _getAttackPlayer(a,b)local c=a.fightData.line[b]local d,e=nil for f,g in ipairs(c.team1)do if d then if d.fightInfo.entityPos>g.fightInfo.entityPos then d=g end else d=g end end for h,i in ipairs(c.team2)do if e then if e.fightInfo.entityPos>i.fightInfo.entityPos then e=i end else e=i end end if not d or not e then return nil else return d,e end end
function _moveRound(a,b)local c,d,e={},{},nil local f=a.fightData.line[b]if a.winner[b]==1 then c=f.team1 else c=f.team2 end for h,i in ipairs(c)do if e then if e.fightInfo.entityPos>i.fightInfo.entityPos then e=i end else e=i end end for j,k in ipairs(c)do if k.fightInfo.pId~=e.fightInfo.pId then table.insert(d,k)end end local l=a.mapConfigInfo.movePos local m=e.hero:getPositionX()local n for o,p in ipairs(l.toPos[b])do local q=a.mapConfigInfo.pos[p]if m<q.x then if a.winner[b]==1 then n=l.toPos[b][o]break else n=l.toPos[b][o-1]break end end end local r=a.mapConfigInfo.pos[n]local s=CCArray:create()local t=CCMoveTo:create(10/60,ccp(r.x,r.y))s:addObject(t)s:addObject(CCCallFunc:create(function()e.hero:playArmature(g.fightConst.STAND_)e.fightInfo.pos=n a:_roundEnd()end))e.hero:playArmature(g.fightConst.MOVE_)e.hero:runAction(CCSequence:create(s))for u,v in ipairs(d)do local w for x,y in ipairs(l.toPos[b])do if y==v.fightInfo.pos then if a.winner[b]==1 then w=l.toPos[b][x+1]break else w=l.toPos[b][x-1]break end end end local z=a.mapConfigInfo.pos[w]local A=CCArray:create()local B=CCMoveTo:create(10/60,ccp(z.x,z.y))A:addObject(B)A:addObject(CCCallFunc:create(function()v.hero:playArmature(g.fightConst.STAND_)v.fightInfo.pos=w end))v.hero:playArmature(g.fightConst.MOVE_)v.hero:runAction(CCSequence:create(A))end end
function _roundEnd(a)a.nowRoundFightNum=a.nowRoundFightNum-1 if a.nowRoundFightNum<=0 then for b,c in ipairs(a.fightData.line)do if#c.team1~=0 and#c.team2~=0 then a:_nextRound()return end end a:_attackBuilding()end end
function _attackBuilding(a)if a.fightSceneType==1 then local b,c=0,0 for d,e in ipairs(a.fightData.line)do if#e.team1~=0 then b=b+#e.team1 end if#e.team2~=0 then c=c+#e.team2 end end if b==c then a:_draw()return end local f,g={},{}for h,i in ipairs(a.fightData.line)do for j,k in ipairs(i.team1)do table.insert(f,k)end for l,m in ipairs(i.team2)do table.insert(g,m)end end if#f~=0 then local n=a.mapConfigInfo.atkBuildingPos[#f]local o=P for p,q in ipairs(f)do local r=n[p]a:_moveToAttackBuilding(q,ccp(o,r),"team2",nil,#f)end end if#g~=0 then local s=a.mapConfigInfo.atkBuildingPos[#g]local t=Q for u,v in ipairs(g)do local w=s[u]a:_moveToAttackBuilding(v,ccp(t,w),"team1",nil,#g)end end for x=1,2 do a.buildingList.buildingHpPanel["team"..x]:setVisible(true)end elseif a.fightSceneType==2 then for y,z in ipairs(a.fightData.line)do local A=a.mapConfigInfo.movePos.toPos[y]for B,C in ipairs(z.team1)do local D=A[#A-B+1]local E=a.mapConfigInfo.pos[D]a:_moveToAttackBuilding(C,ccp(E.x,E.y),"team2",y,#z.team1)end for F,G in ipairs(z.team2)do local H=A[F]local I=a.mapConfigInfo.pos[H]a:_moveToAttackBuilding(G,ccp(I.x,I.y),"team1",y,#z.team2)end a.buildingList.buildingHpPanel.team1[y]:setVisible(true)a.buildingList.buildingHpPanel.team2[y]:setVisible(true)end end end
function _draw(a)for b,d in ipairs(a.fightData.line)do for f,h in ipairs(d.team1)do h.hero:dispose()h.hero:removeFromParentAndCleanup(true)end for i,j in ipairs(d.team2)do j.hero:dispose()j.hero:removeFromParentAndCleanup(true)end end a.nowFightRound=2 local k={}k.type=g.modelConst.MT_NORMALEFFECT k.motion_id=s[1]local l=g.actionDisplayManager:creatActionSprite(k)l:setCallBack(function()l:removeFromParentAndCleanup(true)end)l:setPosition(ccp(c/2+30,e/2))l:play()AudioEngine.playEffectByID(555)a:addChild(l,10)local m={}m.type=g.modelConst.MT_NORMALEFFECT m.motion_id=s[2]local n=g.actionDisplayManager:creatActionSprite(m)n:setCallBack(function()n:removeFromParentAndCleanup(true)a:_startFight()end)n:setPosition(ccp(c/2+30,e/2))n:play()a:addChild(n,10)end
function _moveToAttackBuilding(a,b,c,d,e,f)b.hero:showHeroInfo(false)local h=1 f=f or 1 local i=1 if a.fightSceneType==1 then i=math.ceil(a.buildingList.buildingHp[d]/f)if a.nowFightRound==2 then i=1 end elseif a.fightSceneType==2 then i=math.ceil(a.buildingList.buildingHp[d][e]/f)end local j=CCArray:create()local k=CCMoveTo:create(10/60,c)j:addObject(k)j:addObject(CCCallFunc:create(function()local c=function(c,f)a:_playerAttackBuilding(b,d,e,h,i)end b.hero:playerAttack(c)end))b.hero:setZOrder(6)b.hero:playArmature(g.fightConst.MOVE_)b.hero:runAction(CCSequence:create(j))end
function _playerAttackBuilding(a,b,c,d,e,f)a:_buildingLoss(b,c,d)if not a.fightEndTag then if e<f then e=e+1 local g=function(g,h)a:_playerAttackBuilding(b,c,d,e,f)end b.hero:playerAttack(g)end end end
function _buildingLoss(a,b,c,d)local e=a.buildingList.buildingHp if a.fightSceneType==1 then if e[c]>0 and not a.fightEndTag then e[c]=e[c]-1 if a.nowFightRound==2 then e[c]=0 for f,g in ipairs(a.buildingList.buildingHpImageList[c])do g:setVisible(false)end end if e[c]<=0 then AudioEngine.playEffectByID(556)a.buildingList[c]:setCallBack(function()a.buildingList[c]:setCallBack(nil)a.buildingList[c]:playArmatureWithIndex(2)a:_fightEnd()end)a.buildingList[c]:playArmatureWithIndex(1)end a.buildingList[c]:runAction(a:_getShakeAction())local h=a.mapConfigInfo.buildingHp[c]-e[c]a.buildingList.buildingHpImageList[c][h]:setVisible(false)end elseif a.fightSceneType==2 then local i=e[c]if i[d]>0 and not a.fightEndTag then i[d]=i[d]-1 if i[d]<=0 then AudioEngine.playEffectByID(556)a.buildingList[c][d]:setCallBack(function()a.buildingList[c][d]:setCallBack(nil)a.buildingList[c][d]:playArmatureWithIndex(2)local b=0 for f,g in ipairs(e.team1)do if g<=0 then b=b+1 end end for h,i in ipairs(e.team2)do if i<=0 then b=b+1 end end if b==#e.team1 then a:_fightEnd()end end)a.buildingList[c][d]:playArmatureWithIndex(1)a.buildingList.buildingHpImageList[c][d][1]:setVisible(false)end a.buildingList[c][d]:runAction(a:_getShakeAction())end end end
_B(_M,"_getShakeAction",7472)
function _fightEnd(a)if not a.fightEndTag then a.backCb()a.fightEndTag=true end end end end,true)
_R("game/modules/classicsWar/fightResult/ClassicsWarFightOverPanel",function(...) module(...,_SU"BasePanel",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"LEGION_END_TITLE="copy/zhandoushengliTX_hengfu_guang"LEGION_END="common/juntuanzhandouTX_jiesuan"LEGION_WINEFFECT="common/juntuanzhandouTX_jiesuan_sheng"
function getName(a)return g.panelNameConst.classicsWarFightOverPanel end
function dispose(a)AudioEngine.resumeMusic()a:_removeRes()a:showRewardPanel()super.dispose(a)end
_B(_M,"_loadRes",2921,"_removeRes",2923)
function ctor(a,b,c)super.ctor(a)a.dto=c a:_loadRes()a:_initLayout()a:_initPanel()a:setBlackBg()AudioEngine.pauseMusic()AudioEngine.playEffectByID(508)end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_classics_war_result"a:addWidget(a.panel)a.Image_bgWin=a.panel:getUIByName"Image_bgWin"a.Image_bgFail=a.panel:getUIByName"Image_bgFail"a.Image_vs=a.panel:getUIByName"Image_vs"a.Panel_texiao2=a.panel:getUIByName"Panel_texiao2"a.Panel_win=a.panel:getUIByName"Panel_win"a.Panel_fail=a.panel:getUIByName"Panel_fail"for b=1,5 do a["img_win"..b]=a.panel:getUIByName("Image_winBg"..b)a["img_lose"..b]=a.panel:getUIByName("Image_failBg"..b)end a.Image_word_win=a.panel:getUIByName"Image_word_win"a.Image_word_fail=a.panel:getUIByName"Image_word_fail"a.img_loseEffect=ImageView:create()a.img_loseEffect:loadTexture"jsonUI/uiSource/clanBattle/clanBattle_bai.png"a.img_loseEffect:setAnchorPoint(ccp(0,1))a.Panel_fail:addChild(a.img_loseEffect)end
function showFinished(a)a:_showEnterEffect()end
function _initPanel(a)if a.dto==nil then return end a:_setTeamFightInfo()if a.dto.fightResult==a.dto.fight_result_win then a.Image_word_win:loadTexture"jsonUI/publicSource/word/public_word_wofang3.png"a.Image_word_fail:loadTexture"jsonUI/publicSource/word/public_word_difang3.png"else a.Image_word_win:loadTexture"jsonUI/publicSource/word/public_word_difang3.png"a.Image_word_fail:loadTexture"jsonUI/publicSource/word/public_word_wofang3.png"end end
function _setTeamFightInfo(a)local b=a.dto.winTeam local c=a.dto.loseTeam for d=1,5 do local e=b[d]if e then local f=g.databaseManager.heroReader:getRowById(e.htid)local h=f.init_quality a.panel:getUIByName("Label_winName"..d):setText(e.name)a.panel:getUIByName("Label_winName"..d):setColor(ccc3(g.qualityColourConst.getColourByQualityId(h)))a.panel:getUIByName("Label_winAttack"..d):setText(string.format(lang"translate_2578",e.killNum or 0))local i=a:_createHeadIcon(e.htid,e.dressId,h)a.panel:getUIByName("Panel_winHead"..d):addNode(i)end e=c[d]if e then local j=g.databaseManager.heroReader:getRowById(e.htid)local k=j.init_quality a.panel:getUIByName("Label_failName"..d):setText(e.name)a.panel:getUIByName("Label_failName"..d):setColor(ccc3(g.qualityColourConst.getColourByQualityId(k)))a.panel:getUIByName("Label_failAttack"..d):setText(string.format(lang"translate_2578",e.killNum or 0))local l=a:_createHeadIcon(e.htid,e.dressId,k)a.panel:getUIByName("Panel_failHead"..d):addNode(l)end end end
_B(_M,"_createHeadIcon",5297,"_showEnterEffect",7889)
function _panelMove(a)local b=CCArray:create()b:addObject(CCDelayTime:create(21/60))local c=CCCallFunc:create(function()AudioEngine.playEffectByID(418)end)b:addObject(c)a:runAction(CCSequence:create(b))g.uiEffectUtil:playMoveToThenBack(a.Image_bgWin,21,26,-a.Image_bgWin:getSize().width,0,2,-22,0)g.uiEffectUtil:playMoveToThenBack(a.Image_bgFail,21,26,a.Image_bgWin:getSize().width,0,2,40,0)g.uiEffectUtil:playMoveToThenBack(a.img_win1,30,35,-a.img_win1:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose1,30,35,a.img_lose1:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win2,32,37,-a.img_win2:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose2,32,37,a.img_lose2:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win3,34,39,-a.img_win3:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose3,34,39,a.img_lose3:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win4,36,41,-a.img_win4:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose4,36,41,a.img_lose4:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win5,38,43,-a.img_win5:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose5,38,43,a.img_lose5:getSize().width,0,2,20,0)g.uiEffectUtil:playFadeIn(a.Image_vs,44,51)local d=CCArray:create()d:addObject(CCDelayTime:create(56/60))local e=CCCallFunc:create(function()AudioEngine.playEffectByID(415)end)d:addObject(e)a:runAction(CCSequence:create(d))local f="juntuanzhandouTX_jiesuan_sheng"local h=g.uiEffectUtil:playArmature(f,f,ccp(0,0),56,a.Panel_win)local i=CCArray:create()i:addObject(CCDelayTime:create(91/60))local j=CCCallFunc:create(function()AudioEngine.playEffectByID(478)end)i:addObject(j)a:runAction(CCSequence:create(i))local k=function()local b=CCArray:create()local c=CCRotateBy:create(6/60,10)local d=CCRotateBy:create(3/60,5)b:addObject(c)b:addObject(d)a.img_loseEffect:runAction(CCSequence:create(b))end g.uiEffectUtil:playFadeIn(a.img_loseEffect,91,101,k)local l=function()a:setBlackBg(true)a:setOutSideClose(true)end l()g.uiEffectUtil:delayDoCallback(a,1,l)local m=function()if a.dto.isAutoResult then a:close()end end g.uiEffectUtil:delayDoCallback(a,10,m)end
function showRewardPanel(a)if a.dto.fightResult==a.dto.fight_result_win then g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=a.dto.copyAccountDto})else g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=a.dto.copyAccountDto})end end end)
_R("game/modules/classicsWar/formation/ClassicsDragHeroSprite",function(...) module(...,_SM"classicsWar.formation.ClassicsFormationHeroSprite",_PS)
DragManager=require("game.manager.DragManager")
ClassicsFormationHeroSprite=_RM"classicsWar.formation.ClassicsFormationHeroSprite"
_slotUI=nil
function dispose(a)
a:_removeNote()
a:_removeTimer()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHAT,a._noteTeamChatHandler,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHAT,a)end
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(200,140))
a:regDrag()
a:_addNote()
end
function setSourceUI(a,b)a._slotUI=b end
function regDrag(a)
local b=nil
a._isLongTag=false
a:addTouchEventListener(function(c,d)
if d==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
if g.mainData.classicsFormationData:isTeamLeader()then
a._timerId=g.timerManager:addMsTimer(nil,300,function()
a:_removeTimer()
a._isLongTag=true
b=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))
local d=a:_creatDragTemp()
DragManager:ins():setSourceUI(a._slotUI)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a:hide(true)
end,1)
end
elseif d==TOUCH_EVENT_MOVED then
if a._isLongTag then
local e=c:getParent()
local f=tolua.cast(c:getTouchMovePos(),"CCPoint")
local h=ccp(f.x-b.x,f.y-b.y)
DragManager:ins():moveItem(h)
DragManager:ins():checkTouchOverSlot()
end
elseif d==TOUCH_EVENT_CANCELED then
AudioEngine.playEffectByID(61)
a:_removeTimer()
if a._isLongTag then
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
end
a._isLongTag=false
elseif d==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(61)
a:_removeTimer()
if a._isLongTag then
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
else
Logger.showTrace("==========点击事件")
a:_clickHeroHandler()
end
a._isLongTag=false
end
end)
end
_B(_M,"_removeTimer",2569,"hide",745)
function _clickHeroHandler(a)
if a.heroDto:isSelf()then
g.alertSuspend:showAlert(lang("translate_2565"))
return
end
a:showInfo()
end
function _creatDragTemp(a)
local b=ClassicsFormationHeroSprite:new()
b:setData(a.heroDto)
b:showTempEffect()
return b
end
_B(_M,"_noteCancleDragHandler",3035)
function _noteTeamChatHandler(a,b)
Logger.showTrace("-================消息 =======")
local c=b.data
a:showMessInfo(c)
end end)
_R("game/modules/classicsWar/formation/ClassicsFormation2RoadSprite",function(...) module(...,_SM"classicsWar.formation.ClassicsFormationBaseSprite",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_formation2")
a:addChild(a.panel)
end end)
_R("game/modules/classicsWar/formation/ClassicsFormation3RoadSprite",function(...) module(...,_SM"classicsWar.formation.ClassicsFormationBaseSprite",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_formation1")
a:addChild(a.panel)
end end)
_R("game/modules/classicsWar/formation/ClassicsFormationBaseSprite",function(...) module(...,_SU"BaseUI",_PS)
DragManager=require("game.manager.DragManager")
ClassicsWarSlot=_RM"classicsWar.formation.ClassicsWarSlot"
ClassicsWarFormationProxy=_RM"classicsWar.formation.ClassicsWarFormationProxy"
_slotMap=nil
_B(_M,"createInstance",239)
function dispose(a)a:_cleanSlotMap()end
function ctor(a)
super.ctor(a)
a._proxy=ClassicsWarFormationProxy:ins()
a:initLayout()
end
_B(_M,"initLayout",2)
function resetData(a,b)
a._dto=b
a:regSlot()
a:freshHeroInfo()
end
function regSlot(a)DragManager:ins():clearSlotList()a:_initSlot()end
function _initSlot(a)
a:_cleanSlotMap()
a._slotMap={}
local b=g.classicsWarConst.getSlotNumByType(a._dto.formationType)
for c=1,b do
local d="Panel_order"..c
a._slotMap[c]=a:_creatSlot(a.panel:getUIByName(d),c)
end
end
function _cleanSlotMap(a)
if a._slotMap then
for b,c in pairs(a._slotMap)do
c:dispose()
end
end
a._slotMap=nil
end
function _creatSlot(a,b,c)
print("==========_creatSlot")
local d=ClassicsWarSlot:new()
d:regUI(b)
d:setIndex(c)
return d
end
function freshHeroInfo(a)
local b=g.classicsWarConst.getSlotNumByType(a._dto.formationType)
local c=a._proxy:getFormationHeroData()or{}
for d=1,b do
local e=a._slotMap[d]
local f=c[d]
if f then
e:addHeroSprite(f)
else
e:removeHeroSprite()
end
end
end end)
_R("game/modules/classicsWar/formation/ClassicsFormationCompnent",function(...) module(...,_SU"BaseUI",_PS)
DragManager=require("game.manager.DragManager")
ClassicsFormation2RoadSprite=_RM"classicsWar.formation.ClassicsFormation2RoadSprite"
ClassicsFormation3RoadSprite=_RM"classicsWar.formation.ClassicsFormation3RoadSprite"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
if a._formationSprite then
a._formationSprite:dispose()
a._formationSprite=nil
end
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE,a._noteTeamChangeHandler,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE,a)end
function ctor(a)
super.ctor(a)
a._proxy=ClassicsWarProxy:ins()
a:_addNote()
end
function resetData(a,b)a._formDto=b a:_initFormationSprite()end
function _initFormationSprite(a)
if a._formationSprite then
a._formationSprite:dispose()
a._formationSprite:removeFromParentAndCleanup(true)
a._formationSprite=nil
end
a._formationSprite=a:_createFormationSprite(a._formDto.formationType)
a:addChild(a._formationSprite)
a._formationSprite:resetData(a._formDto)
end
function _createFormationSprite(a,b)
if a._spriteMap==nil then
a._spriteMap={}
a._spriteMap[g.classicsWarConst.FORMATION_ROAD_2]=ClassicsFormation2RoadSprite
a._spriteMap[g.classicsWarConst.FORMATION_ROAD_3]=ClassicsFormation3RoadSprite
end
local c=a._spriteMap[b]
if not c then
Logger.showFatal("没有实现的类型："..b)
end
return c:new()
end
function _noteTeamChangeHandler(a)
if a._proxy:getIsFighting()then
return
end
a._formationSprite:freshHeroInfo()
end
function cleanMoveItemState(a)DragManager:ins():removeItem()end end)
_R("game/modules/classicsWar/formation/ClassicsFormationHeroSprite",function(...) module(...,_SU"BaseUI",_PS)
ClassicsWarFormationProxy=_RM"classicsWar.formation.ClassicsWarFormationProxy"
heroDto=nil
status=nil
_B(_M,"createInstance",239)
function dispose(a)
a._heroDto=nil
a:_stopChat()
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a._proxy=ClassicsWarFormationProxy:ins()
a:setSize(CCSize(100,100))
a:setTouchEnabled(true)
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_roomItem")
a:addChild(a.panel)
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Image_ready=a.panel:getUIByName("Image_ready")
a.Image_captain=a.panel:getUIByName("Image_captain")
a.Image_chat=a.panel:getUIByName("Image_chat")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_title=a.panel:getUIByName("Label_title")
a.Label_zhanli=a.panel:getUIByName("Label_zhanli")
a.Label_chat=a.panel:getUIByName("Label_chat")
a.Image_chat:setVisible(false)
a.Image_captain:setVisible(false)
a.Image_ready:setVisible(false)
a.Panel_roomItem_pop=a.panel:getUIByName("Panel_roomItem_pop")
end
function setData(a,b)
a.heroDto=b
a:addArmature()
a.Image_captain:setVisible(a.heroDto.isTeamLeader)
a.Image_ready:setVisible((a.heroDto.isReady and(not a.heroDto.isTeamLeader)))
local c=0
if a.heroDto:isSelf()then
a.Label_name:setText(g.mainData.userdata.uname)
c=g.mainData.userdata.fc
else
a.Label_name:setText(a.heroDto.name)
c=a.heroDto.power
end
if c>=1000000 then
a.Label_zhanli:setText(lang("ui_4")..(math.floor(c/10000))..lang("ui_3210"))
else
a.Label_zhanli:setText(lang("ui_4")..c)
end
local d=g.databaseManager.classicsWarTitleReader:getRowById(a.heroDto.titleId)
a.Label_title:setText(d.title_name)
a.Label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.title_quality)))
end
function addArmature(a)
local b=a.heroDto:getMotionId()
g.assetManager:loadRoleRes(b)
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a.armature=g.actionDisplayManager:creatActionSprite(c)
a.armature:setPosition(ccp(0,0))
a.armature:setScale(0.7)
a.Panel_hero:addNode(a.armature)
end
_B(_M,"showTempEffect",1653)
function showInfo(a)
local b=a.Panel_roomItem_pop:convertToWorldSpace(ccp(0,0))
g.moduleManager.open(g.panelNameConst.classicsWarHeroTipsPanel,{heroDto=a.heroDto,worldPos=b})
end
function showMessInfo(a,b)
b=b or{}
if b.slotIndex~=a.heroDto.slotIndex then return end
a:_stopChat()
a.Image_chat:setVisible(true)
a.Label_chat:setText(b.str)
local c=10
local d=function()
a:_stopChat()
end
a._triggerTimer=g.timerManager:addTimer(1,nil,d,c,nil,nil,0)
end
function _stopChat(a)
a.Image_chat:setVisible(false)
if a._triggerTimer then
g.timerManager:removeTimer(a._triggerTimer)
a._triggerTimer=nil
end
end end)
_R("game/modules/classicsWar/formation/ClassicsWarFormationProxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
FormationProxy=_RM"formation.FormationProxy"
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function getFormationHeroData(a)return g.mainData.classicsFormationData:getFormationData()end
_B(_M,"showErrorCodeTips",4787)
function csChangeFormation(a,b,c)
g.network:sendMsg(g.netConst.CS_CLASSICWAR_ADJUSET,function(d,e)
Logger.showTrace("===变换阵容=======%s",d)
if d.ret=="ok"then
g.mainData.classicsFormationData:changeSlotSuccess(b,c)
else
a:showErrorCodeTips(d.ret)
end
sendNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE)
end,{b,c})
end
_B(_M,"csKickOut",36,"csReady",36) end)
_R("game/modules/classicsWar/formation/ClassicsWarSlot",function(...) module(...,_SU"DragSlot",_PS)
DragManager=require("game.manager.DragManager")
ClassicsWarFormationProxy=_RM"classicsWar.formation.ClassicsWarFormationProxy"
ClassicsDragHeroSprite=_RM"classicsWar.formation.ClassicsDragHeroSprite"
index=nil
_heroDto=nil
function dispose(a)a:removeHeroSprite()super.dispose(a)end
function ctor(a)super.ctor(a)a._proxy=ClassicsWarFormationProxy:ins()end
function regUI(a,b)
local c=g.config.designSize
local d=CCSize(g.config.fixSize.width,g.config.fixSize.height)
local e=(c.height-d.height)
local f=b:convertToWorldSpace(ccp(0,0))
local h=b:getSize()
f.y=f.y-e/2
a.rect={f.x,f.y,f.x+h.width,f.y+h.height}
a.parentUI=b
a.panel=g.baseJsonUI:new("UI_classics_war_formationItem")
a.parentUI:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_order=a.panel:getUIByName("Panel_order")
a.Image_add=a.panel:getUIByName("Image_add")
DragManager:ins():regSlot(a)
end
_B(_M,"setIndex",578,"getIndex",85,"onTouchOver",36)
function onTouchOverEnd(a,b,c)
local d=b["heroDto"]
if(a.heroSprite)then
if(d==a.heroSprite["heroDto"])then
return
end
c:addHeroSprite(a.heroSprite["heroDto"])
a:addHeroSprite(d)
else
a:addHeroSprite(d)
c:removeHeroSprite()
end
a._proxy:csChangeFormation(c:getIndex(),a.index)
end
function addHeroSprite(a,b)
a:removeHeroSprite()
a._heroDto=b
a.heroSprite=a:_creatHeroSprite(a._heroDto)
a.heroSprite:setPosition(ccp(20,10))
a.Panel_order:addChild(a.heroSprite)
a.Image_add:setVisible(false)
end
function removeHeroSprite(a)
a._heroDto=nil
if(a.heroSprite)then
a.heroSprite:dispose()
a.heroSprite:removeFromParentAndCleanup(true)
a.heroSprite=nil
end
a.Image_add:setVisible(true)
end
function _creatHeroSprite(a,b)
local c=ClassicsDragHeroSprite:new()
c:setData(b)
c:setSourceUI(a)
return c
end
_B(_M,"_btnAddHandler",1127)
function _creatEventTb(a)
local b={}
b.Image_add=function()a:_btnAddHandler()end
return b
end
function _creatEventSoundTb()
local a={}
a.Image_add=58
return a
end end)
_R("game/modules/classicsWar/invite/ClassicsWarInviteCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
ClassicsWarInviteProxy=_RM"classicsWar.invite.ClassicsWarInviteProxy"
_B(_M,"dispose",1269)
function ctor(a)
super.ctor(a)
a._proxy=ClassicsWarInviteProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_inviteItem")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_name=a.panel:getUIByName("Label_player_name")
a.Label_combat=a.panel:getUIByName("Label_combat")
a.Panel_icon=a.panel:getUIByName("Panel_icon")
a._heroIcon=BaseHeroIcon:new()
a.Panel_icon:addChild(a._heroIcon)
a.Button_invite=a.panel:getUIByName("Button_invite")
end
function setData(a,b,c)
a._data=b
a._index=c
a.Label_name:setText(a._data.nama)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))
a.Label_level:setText(a._data.level)
a.Label_combat:setText(a._data.power)
a._heroIcon:setHtid(a._data.hid,100,a:_getHeadPicByHtid(a._data.hid,nil,a._data.dressId))
a.Button_invite:setVisible(not a._proxy:checkIsHasInvited())
end
_B(_M,"_getHeadPicByHtid",7180)
function setInviteCallBack(a,b)a.inviteCallback=b end
function _btnInviteHandler(a)
a._proxy:csInvite(a._data,function()
if a.inviteCallback then a.inviteCallback()end
end)
end
_B(_M,"_creatEventTb",2447)
function _creatEventSoundTb(a)
local b={}
b.Button_invite=2
return b
end end)
_R("game/modules/classicsWar/invite/ClassicsWarInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsWarInviteProxy=_RM"classicsWar.invite.ClassicsWarInviteProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ClassicsWarInviteCell=_RM"classicsWar.invite.ClassicsWarInviteCell"
function getName(a)return g.panelNameConst.classicsWarInvitePanel end
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._proxy=ClassicsWarInviteProxy:ins()
a._proxy:cleanMemberData()
a:_initLayout()
a:_btnTabHandler(1)
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_invite")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_report=a.panel:getUIByName("ListView_report")
a.Button_friend=a.panel:getUIByName("Button_friend")
a.Button_clan=a.panel:getUIByName("Button_clan")
a._tabBtns={a.Button_friend,a.Button_clan}
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_report,nil,130,5,1,580,0)
a._listView:regCellCreater(a._cellCreater,a)
end
function _cellCreater(a,b,c)
local d=a._listView:getCellByCellTypeFromPool("ClassicsWarInviteCell")
if d~=nil then return d end
d=ClassicsWarInviteCell:new()
d:setCellType("ClassicsWarInviteCell")
d:setInviteCallBack(function()a:_freshList()end)
return d
end
function _btnTabHandler(a,b)
if a._index and a._index==b then return end
if a._index then
local c=a._tabBtns[a._index]
c:setBright(true)
c:setTouchEnabled(true)
end
a._index=b
btn=a._tabBtns[a._index]
btn:setBright(false)
btn:setTouchEnabled(false)
a:_freshList()
end
function _freshList(a)
a._proxy:csGetMemberByKind(a._index,function()
local b=a._proxy:getMemberDataListByKind(a._index)
a._listView:resetData(b)
end)
end
function _creatEventTb(a)
local b={}
b.Button_friend=function()a:_btnTabHandler(1)end
b.Button_clan=function()a:_btnTabHandler(2)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_friend=5
b.Button_clan=5
return b
end end)
_R("game/modules/classicsWar/invite/ClassicsWarInviteProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._mapData={}
a._iniviteMap={}
end
function cleanMemberData(a)a._mapData={}a._iniviteMap={}end
function getMemberDataListByKind(a,b)
local c=a._mapData[b]
local d={}
for e,f in pairs(c)do
if not a._iniviteMap[f.pid]then
table.insert(d,f)
end
end
table.sort(d,function(a,b)
return a.power>b.power
end)
return d
end
function _setData(a,b,c)
a._mapData[b]={}
for d,e in pairs(c)do
if a._iniviteMap[e.pid]==nil then
local f={}
f.nama=e.uname or"1"
f.level=e.level or 13
f.pid=e.pid or 13
f.uid=e.uid or 13
f.power=e.fight_force or 13
f.hid=e.utid or 13
f.dressId=e.dress_id or 13
f.quality=e.quality or 13
f.guildName=e.guild_name or 13
f.vip=e.vip or 13
f.status=e.status or 13
f.teamTitle=e.team_title or 13
table.insert(a._mapData[b],f)
end
end
end
function checkIsHasInvited(a,b)
if b==nil then return false end
local c=g.mainData.classicsFormationData:getFormationData()
for d,e in pairs(c)do
if e.serverId==g.mainData.userdata.server_id and e.uid==b.uid then
return true
end
end
return false
end
_B(_M,"showErrorCodeTips",4787)
function csGetMemberByKind(a,b,c)
local d=b or 1
if a._mapData[d]~=nil then
if c then c()end
return
end
g.network:sendMsg(g.netConst.CS_CLASSICWAR_GETEMEMBER,function(b,e)
a:_setData(d,b)
if c then c()end
end,{d})
end
function csInvite(a,b,c)
if a:checkIsHasInvited(b)then return end
g.network:sendMsg(g.netConst.CS_CLASSICSWAR_INVITE,function(d,e)
if d.ret=="ok"then
a._iniviteMap[b.pid]=b
g.alertSuspend:showAlert(lang("translate_2577"),nil,1)
if c then c()end
else
a:showErrorCodeTips(d.ret)
end
end,{b.uid})
end end)
_R("game/modules/classicsWar/panel/ClassicWarChatPanel",function(...) EditBox=_RU"EditBox"
module(...,_SU"BasePanel",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
function getName(a)return g.panelNameConst.classicWarChatPanel end
_B(_M,"dispose",224,"ctor",3812)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_chat")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_content=a.panel:getUIByName("Label_content")
a.Image_contentBg=a.panel:getUIByName("Image_contentBg")
a.Image_head=a.panel:getUIByName("Image_head")
a.Image_contentBg:setTouchEnabled(true)
a.Label_content:setVisible(false)
end
function _initPanel(a)
local b=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
local c=string.format("%sbarrage/%s.png",g.resPathConst.Icon,b["barrage_head"][g.mainData.userdata.sex])
a.Image_head:loadTexture(c)
a:_createInputBox()
end
function _createInputBox(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(330,120),nil,true)
a.inputBox:setPosition(ccp(4,-1))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("barrage_1"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(g.databaseManager.currentConfigReader:getConfig()["barrage_char_limit"])
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.Image_contentBg:addNode(a.inputBox)
end
function _btnSendHandler(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a.inputBox:getText()
if(b=="")then
g.alertSuspend:showAlert(lang("barrage_2"))
return
end
if not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("barrage_3"))
return
end
a._proxy:csSendChartInfo(b,function()
a.inputBox:setText("")
end)
end
function _creatEventTb(a)
local b={}
b.Button_send=function()a:_btnSendHandler()end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/classicsWar/panel/ClassicWarRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicWarRankRewardSprite=_RM"classicsWar.compnent.ClassicWarRankRewardSprite"
ClassicWarRankRankSprite=_RM"classicsWar.compnent.ClassicWarRankRankSprite"
ClassicWarRankTitleSprite=_RM"classicsWar.compnent.ClassicWarRankTitleSprite"
TAB_REWARD="tab_reward"
TAB_TITLE="tab_title"
TAB_RANK="tab_rank"
function getName(a)return g.panelNameConst.classicWarRankPanel end
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_rank")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_reward=a.panel:getUIByName("Button_reward")
a.Button_title=a.panel:getUIByName("Button_title")
a.Button_rank=a.panel:getUIByName("Button_rank")
a._tabBtns={
[TAB_REWARD]=a.Button_reward,
[TAB_TITLE]=a.Button_title,
[TAB_RANK]=a.Button_rank
}
a._rankSpriteClass={
[TAB_REWARD]=ClassicWarRankRewardSprite,
[TAB_TITLE]=ClassicWarRankTitleSprite,
[TAB_RANK]=ClassicWarRankRankSprite
}
a._rankSpriteMap={}
end
function _initPanel(a)a:_btnTabHandler(TAB_REWARD)end
function _getCruRankSprite(a)
if a._rankSpriteMap[a._tabType]then return a._rankSpriteMap[a._tabType]end
local b=a._rankSpriteClass[a._tabType]
local c=b:new()
a.panel:addChild(c)
c:setVisible(false)
a._rankSpriteMap[a._tabType]=c
return a._rankSpriteMap[a._tabType]
end
function _btnTabHandler(a,b)
if a._tabType==b then return end
if a._tabType==nil then a._tabType=b end
local c=a._tabBtns[a._tabType]
c:setBright(true)
c:setTouchEnabled(true)
local d=a:_getCruRankSprite()
d:setVisible(false)
a._tabType=b
c=a._tabBtns[a._tabType]
c:setBright(false)
c:setTouchEnabled(false)
local e=a:_getCruRankSprite()
e:freshSprite()
e:setVisible(true)
end
function _creatEventTb(a)
local b={}
b.Button_reward=function()a:_btnTabHandler(TAB_REWARD)end
b.Button_title=function()a:_btnTabHandler(TAB_TITLE)end
b.Button_rank=function()a:_btnTabHandler(TAB_RANK)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_reward=5
b.Button_title=5
b.Button_rank=5
return b
end end)
_R("game/modules/classicsWar/panel/ClassicWarResPanel",function(...) module(...,_SU"BasePanel",_PS)
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
function getName(a)return g.panelNameConst.classicWarResPanel end
_B(_M,"dispose",972)
function _addNote(a)
regNotification(g.noteConst.NOTE_CLASSICSWARD_DAYO,a._noteDay0Handler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a._freshRedState,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CLASSICSWARD_DAYO,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a)
end
function ctor(a)
super.ctor(a)
a:_initLayout()
a:_initPanel()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_close")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_shop_red=a.panel:getUIByName("Image_shop_red")
end
function _initPanel(a)a:_freshRedState()end
_B(_M,"_btnBackHandler",531)
function _freshRedState(a)
g.classicsWarRedTree:freshUIState(a.Image_shop_red,g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end
function _noteDay0Handler(a)
a:_btnBackHandler()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_CLASSICS_WAR)
end
function _creatEventTb(a)
local b={}
b.Button_close=function()a:_btnBackHandler()end
b.Button_shop=function()g.moduleManager.open(g.panelNameConst.classicsWarShopPanel)end
b.Button_rankList=function()g.moduleManager.open(g.panelNameConst.classicWarRankPanel)end
b.Button_introduction=function()g.moduleManager.open(g.panelNameConst.introductionPanel,68)end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/classicsWar/panel/ClassicWarTeamAddPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
function getName(a)return g.panelNameConst.classicWarTeamAddPanel end
_B(_M,"dispose",224,"ctor",3812)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_team_Bonus")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_add1=a.panel:getUIByName("Label_add1")
a.Label_des1=a.panel:getUIByName("Label_des1")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_add2=a.panel:getUIByName("Label_add2")
end
function _initPanel(a)
local b=a._proxy:getTeamAdd()
local c=b.liveHero
a.Label_add1:setText((c.num*c.singleAdd/100).."%")
c=b.guildHero
a.Label_add2:setText((c.num*c.singleAdd/100).."%")
a.Label_des1:setText(string.format(lang("ui_1562"),g.databaseManager.classicsWarConfigReader:getDbByKey("active_reward_add")/100).."%")
a.Label_des2:setText(string.format(lang("ui_1564"),g.databaseManager.classicsWarConfigReader:getDbByKey("clan_reward_add")/100).."%")
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/classicsWar/panel/ClassicsWarFightTipsPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
function getName(a)return g.panelNameConst.classicsWarFightTipsPanel end
_B(_M,"dispose",224,"ctor",3812)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_tips")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_teamCoin_win=a.panel:getUIByName("Label_teamCoin_win")
a.Label_teamPoint_win=a.panel:getUIByName("Label_teamPoint_win")
a.Label_teamCoin_lose=a.panel:getUIByName("Label_teamCoin_lose")
a.Label_teamPoint_lose=a.panel:getUIByName("Label_teamPoint_lose")
a.Label_noReward_num=a.panel:getUIByName("Label_noReward_num")
end
function _initPanel(a)
local b=g.databaseManager.classicsWarConfigReader:getDbByKey("winRewardNum")
a.Label_teamCoin_win:setText(b[1][3])
a.Label_teamPoint_win:setText(b[2][3])
b=g.databaseManager.classicsWarConfigReader:getDbByKey("loseRewardNum")
a.Label_teamCoin_lose:setText(b[1][3])
a.Label_teamPoint_lose:setText(b[2][3])
local c=g.mainData.classicsWarData:getLeastNoRewardFightNum()
if c<0 then c=0 end
a.Label_noReward_num:setText(string.format(lang("translate_2559"),c))
end
function _btnGoOnHandler(a)
if g.mainData.classicsFormationData:isTeamLeader()then
a._proxy:csFight(nil,true)
else
a._proxy:csReady(true)
end
a:close()
end
function clickOutSideHandler(a)
if g.mainData.classicsFormationData:isTeamLeader()then
if g.mainData.classicsFormationData.isAutoFight then
g.mainData.classicsFormationData.isAutoFight=false
end
end
a:close()
sendNotification(g.noteConst.NOTE_CLASSICSWAR_CHECK_TIMER)
end
function _btnBuyNumHandler(a)a._proxy:csBuyRewardTimes()a:close()end
function _creatEventTb(a)
local b={}
b.Button_goOn=function()a:_btnGoOnHandler()end
b.Button_buyNum=function()a:_btnBuyNumHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_goOn=2
b.Button_buyNum=2
return b
end end)
_R("game/modules/classicsWar/panel/ClassicsWarFormationPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsFormationCompnent=_RM"classicsWar.formation.ClassicsFormationCompnent"
ClassicsWarFormationDto=_RS"classicsWar.ClassicsWarFormationDto"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
function getName(a)return g.panelNameConst.classicsWarFormationPanel end
function dispose(a)
a:_removeNote()
if a._formationCompnent then
a._formationCompnent:dispose()
end
a:_removeTrriger()
g.moduleManager.close(g.panelNameConst.classicsWarFightTipsPanel)
super.dispose(a)
end
function _addNote(a)
g.mainData.classicsWarData:bindSetter("rewardTimes",a._freshTimesNumInfo,a)
g.mainData.classicsWarData:bindSetter("fightRecord",a._freshTimesNumInfo,a)
g.mainData.userdata:bindSetter("classic_war_coin",a._freshTimesNumInfo,a)
g.mainData.classicsFormationData:bindSetter("isAutoFight",a._freshSwitchView,a)
g.mainData.classicsFormationData:bindSetter("isAutoReady",a._freshSwitchView,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_STARTMATCH,a._noteStartMatchHandler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_STOPMATCH,a._noteStopMatchHandler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_DISMISS,a._noteTeamDimissHandler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE,a._noteTeamChangeHandler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_FIGHT_OVER,a._noteFightOverHandler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a._freshRedState,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_OUT_TEAM,a._noteOutTeamHandler,a)
regNotification(g.noteConst.HERO_DETAIL_CLOSE,a._noteFromFormationPanelHandler,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_CHECK_TIMER,a._noteCheckTimerHandler,a)
end
function _removeNote(a)
g.mainData.classicsWarData:unbindSetter("rewardTimes",a)
g.mainData.classicsWarData:unbindSetter("fightRecord",a)
g.mainData.userdata:unbindSetter("classic_war_coin",a)
g.mainData.classicsFormationData:unbindSetter("isAutoFight",a)
g.mainData.classicsFormationData:unbindSetter("isAutoReady",a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_STARTMATCH,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_STOPMATCH,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_DISMISS,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_TEAM_CHANGE,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_FIGHT_OVER,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_OUT_TEAM,a)
removeNotification(g.noteConst.HERO_DETAIL_CLOSE,a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_CHECK_TIMER,a)
end
_B(_M,"ctor",3681)
function reOpen(a)a:_initPanel()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_room")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_formation=a.panel:getUIByName("Panel_formation")
a._formationCompnent=ClassicsFormationCompnent:new()
a.Panel_formation:addChild(a._formationCompnent)
a.Label_leftTimes=a.panel:getUIByName("Label_leftTimes")
a.Label_team_point=a.panel:getUIByName("Label_team_point")
a.Label_team_coin=a.panel:getUIByName("Label_team_coin")
a.Button_ready=a.panel:getUIByName("Button_ready")
a.Button_ready_off=a.panel:getUIByName("Button_ready_off")
a.Image_choose1=a.panel:getUIByName("Image_choose1")
a.Image_choose3=a.panel:getUIByName("Image_choose3")
a.Image_choose4=a.panel:getUIByName("Image_choose4")
a.Image_gou1=a.panel:getUIByName("Image_gou1")
a.Image_gou3=a.panel:getUIByName("Image_gou3")
a.Image_gou4=a.panel:getUIByName("Image_gou4")
a.Button_invite=a.panel:getUIByName("Button_invite")
a.Button_quickly_invite=a.panel:getUIByName("Button_quickly_invite")
a.Button_start=a.panel:getUIByName("Button_start")
a.Label_5miao=a.panel:getUIByName("Label_5miao")
a.Label_30miao=a.panel:getUIByName("Label_30miao")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_teamAdd_num=a.panel:getUIByName("Label_teamAdd_num")
a.Image_red=a.panel:getUIByName("Image_red")
a.Image_shop_red=a.panel:getUIByName("Image_shop_red")
end
function _initPanel(a)
a:_freshFormationCompnent()
a:_freshTimesNumInfo()
a:_freshReadyView()
a:_freshSwitchView()
a.Label_30miao:setVisible(false)
a.Label_5miao:setVisible(false)
a:_freshRedState()
if g.mainData.classicsFormationData:isTeamLeader()then
a:_checkEnterFight()
end
end
function _freshFormationCompnent(a)
local b=ClassicsWarFormationDto:new()
b.formationType=g.mainData.classicsWarData:getFightType()
a._formationCompnent:resetData(b)
end
function _freshTimesNumInfo(a)
a.Label_leftTimes:setText(g.mainData.classicsWarData.rewardTimes)
a.Label_team_coin:setText(g.mainData.userdata:getClassicWarCoin())
a.Label_team_point:setText(g.mainData.classicsWarData.fightRecord)
local b=a._proxy:getTeamAdd()
local c=b.liveHero.num*b.liveHero.singleAdd+b.guildHero.num*b.guildHero.singleAdd
a.Label_teamAdd_num:setText((c/100).."%")
end
function _freshReadyView(a)
if g.mainData.classicsFormationData:getSelfReady()then
a.Button_ready:setVisible(false)
a.Button_ready_off:setVisible(true)
else
a.Button_ready:setVisible(true)
a.Button_ready_off:setVisible(false)
end
if g.mainData.classicsFormationData:isTeamLeader()then
a.Button_ready:setVisible(false)
a.Button_ready_off:setVisible(false)
end
end
function _freshSwitchView(a)
a.Image_gou1:setVisible(g.mainData.classicsFormationData.isChatBubble)
if g.mainData.classicsFormationData:isTeamLeader()then
a.Image_gou3:setVisible(g.mainData.classicsFormationData.isAutoFight)
a.Image_choose3:setVisible(true)
a.Image_choose4:setVisible(false)
a.Button_invite:setVisible(true)
a.Button_quickly_invite:setVisible(true)
a.Button_start:setVisible(true)
else
a.Image_gou4:setVisible(g.mainData.classicsFormationData.isAutoReady)
a.Image_choose3:setVisible(false)
a.Image_choose4:setVisible(true)
a.Button_invite:setVisible(true)
a.Button_quickly_invite:setVisible(false)
a.Button_start:setVisible(false)
end
end
function _freshRedState(a)
g.classicsWarRedTree:freshUIState(a.Image_red,g.redDotNodeConst.RED_CLASSICSWAR_NEW_INVITE,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
g.classicsWarRedTree:freshUIState(a.Image_shop_red,g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end
function _checkEnterFight(a)
if g.mainData.classicsWarData:isInAccountTime()then return end
if g.mainData.classicsFormationData:isTeamLeader()then
if a._proxy:checkFormationIsFull()and a._proxy:checkFormationRight()and a._proxy:checkIsAllReady()then
if g.mainData.classicsFormationData.isAutoFight then
a:_removeTrriger()
a:_startFight()
else
a:_warningLeaderEnterFightTimer()
end
else
a:_removeTrriger()
end
else
if a._proxy:checkFormationIsFull()and a._proxy:checkFormationRight()and a._proxy:checkIsAllReady()then
a:_warningLeaderEnterFightTimer()
else
if g.mainData.classicsFormationData.isAutoReady and not g.mainData.classicsFormationData:getSelfReady()then
if not a._proxy:getIsInFightScene()then
Logger.showTrace("===============不在战斗场景中")
a:_readyTimer()
else
Logger.showTrace("===============在战斗场景中")
end
else
a:_removeTrriger()
end
end
end
end
function _warningLeaderEnterFightTimer(a)
if a._warningLeaderiFightTag then return end
a:_removeTrriger()
if a._proxy:checkIsAllNpc()then return end
a._warningLeaderiFightTag=true
local b=g.mainData.classicsFormationData:isTeamLeader()
local c=g.databaseManager.classicsWarConfigReader:getDbByKey("force_start_countdown")
a.Label_30miao:setVisible(true)
a.Label_30miao:setText(c..lang("ui_2502"))
local d=function()
c=c-1
a.Label_30miao:setText(c..lang("ui_2502"))
end
local e=function()
a.Label_30miao:setText(lang("translate_780"))
a:_removeTrriger()
a._formationCompnent:cleanMoveItemState()
if b then
a:_quitTeam()
end
end
a._triggerTimer=g.timerManager:addTimer(1,d,e,c,nil,nil,0)
end
function _enterFightTimmer(a)
a:_removeTrriger()
a.Label_5miao:setVisible(true)
local b=10
a.Label_5miao:setText(b..lang("ui_2502"))
local c=function()
b=b-1
a.Label_5miao:setText(b..lang("ui_2502"))
end
local d=function()
a.Label_5miao:setText(lang("translate_780"))
a:_removeTrriger()
a:_startFight()
end
a._triggerTimer=g.timerManager:addTimer(1,c,d,b,nil,nil,0)
end
function _readyTimer(a)
if a._warningReadyTimerTag then return end
if g.mainData.classicsFormationData:isTeamLeader()then return end
a:_removeTrriger()
a.Label_5miao:setVisible(true)
a._warningReadyTimerTag=true
local b=g.databaseManager.classicsWarConfigReader:getDbByKey("auto_ready_countdown")
a.Label_5miao:setText(b..lang("ui_2502"))
local c=function()
b=b-1
a.Label_5miao:setText(b..lang("ui_2502"))
end
local d=function()
a.Label_5miao:setText(lang("translate_780"))
a:_removeTrriger()
a:_startReady()
end
a._triggerTimer=g.timerManager:addTimer(1,c,d,b,nil,nil,0)
end
function _removeTrriger(a)
a.Label_30miao:setVisible(false)
a.Label_5miao:setVisible(false)
if a._triggerTimer then
g.timerManager:removeTimer(a._triggerTimer)
a._triggerTimer=nil
end
a._warningLeaderiFightTag=false
a._warningReadyTimerTag=false
end
function _startFight(a)a._proxy:csFight()end
function _startReady(a)a._proxy:csReady()end
function _noteStartMatchHandler(a)
a:_removeTrriger()
a._proxy:setIsFighting(true)
a._proxy:setIsInFightScene(true)
g.moduleManager.open(g.panelNameConst.classicsWarfightMatchPanel)
end
function _noteStopMatchHandler(a)a:_checkEnterFight()end
function _noteTeamDimissHandler(a)
if g.mainData.classicsFormationData:isTeamLeader()then return end
a:close()
end
function _noteTeamChangeHandler(a)
if a._proxy:getIsFighting()then
Logger.showTrace("+===============_noteTeamChangeHandler  走进来了么 没吓死人")
return
end
Logger.showTrace("+===============_noteTeamChangeHandler  走进来了么 吓死人 = %s",a._proxy:getIsFighting())
a:_freshTimesNumInfo()
a:_freshReadyView()
a:_freshSwitchView()
a:_checkEnterFight()
end
_B(_M,"_noteFightOverHandler",2)
function _noteOutTeamHandler(a,b)a._formationCompnent:cleanMoveItemState()a:close()end
function _noteFromFormationPanelHandler(a)a:_freshFormationCompnent()end
function _noteCheckTimerHandler(a)
if a._proxy:getIsFighting()then return end
a:_checkEnterFight()
end
function _btnCloseHandler(a)
g.alertManager:showAlert(lang("world_team_32"),function()a:_quitTeam()end)
end
function _quitTeam(a)a._proxy:csQuitTeam()end
function _btnQuicklyInviteHandler(a)a._proxy:csOneKeyInvite()end
_B(_M,"_btnInviteHandler",1127)
function _btnReadyHandler(a,b)
if b then
a:_readyTimer()
else
a:_startReady()
end
end
function _btnCancleReadyHandler(a)
a._proxy:csCancleReady(function()
a:_freshReadyView()
a:_freshSwitchView()
end)
end
function _btnChatBubbleHandler(a)
if g.mainData.classicsFormationData.isChatBubble then
g.mainData.classicsFormationData.isChatBubble=false
else
g.mainData.classicsFormationData.isChatBubble=true
end
a:_freshSwitchView()
end
function _btnOpenRoomHandler(a)
a._proxy:csSetOpenRoom(function()
a:_freshSwitchView()
end)
end
function _btnAutoReadyHandler(a)
Logger.showTrace("===========自动准备")
if g.mainData.classicsFormationData.isAutoReady then
g.mainData.classicsFormationData.isAutoReady=false
if a._warningReadyTimerTag then
a:_removeTrriger()
end
else
if not g.mainData.classicsFormationData:getSelfReady()then
a:_btnReadyHandler(true)
end
g.mainData.classicsFormationData.isAutoReady=true
end
a:_freshSwitchView()
end
function _btnAutoFightHandler(a)
if g.mainData.classicsFormationData.isAutoFight then
a:_removeTrriger()
g.mainData.classicsFormationData.isAutoFight=false
else
if a._proxy:checkFormationIsFull()and not a._proxy:checkFormationRight()then
g.alertSuspend:showAlert(lang("translate_2563"))
return
end
g.mainData.classicsFormationData.isAutoFight=true
a:_checkEnterFight()
end
a:_freshSwitchView()
end
function _btnFightHandler(a)
a:_startFight(function()
a:_removeTrriger()
end)
end
_B(_M,"_btnTeamMessageHandler",1128)
function _btnChatHandler(a)
if not g.mainData.classicsFormationData.isChatBubble then
g.alertSuspend:showAlert(lang("translate_2564"))
return
end
g.moduleManager.open(g.panelNameConst.classicWarChatPanel)
end
function _creatEventTb(a)
local b={}
b.Button_shop=function()g.moduleManager.open(g.panelNameConst.classicsWarShopPanel)end
b.Button_close=function()a:_btnCloseHandler()end
b.Button_ready=function()a:_btnReadyHandler()end
b.Button_ready_off=function()a:_btnCancleReadyHandler()end
b.Button_invite=function()a:_btnInviteHandler()end
b.Button_quickly_invite=function()a:_btnQuicklyInviteHandler()end
b.Image_choose1=function()a:_btnChatBubbleHandler()end
b.Image_choose3=function()a:_btnAutoFightHandler()end
b.Image_choose4=function()a:_btnAutoReadyHandler()end
b.Button_plus=function()a._proxy:csBuyRewardTimes()end
b.Button_start=function()a:_btnFightHandler()end
b.Button_rankList=function()g.moduleManager.open(g.panelNameConst.classicWarRankPanel)end
b.Button_buzhen=function()g.moduleManager.open(g.panelNameConst.formationPanel)end
b.Button_introduction=function()g.moduleManager.open(g.panelNameConst.introductionPanel,68)end
b.Button_chat=function()a:_btnChatHandler()end
b.Button_team_message=function()a:_btnTeamMessageHandler()end
b.Button_danmu=function()g.moduleManager.open(g.panelNameConst.barragePanel)end
b.Button_help=function()g.moduleManager.open(g.panelNameConst.classicWarTeamAddPanel)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_shop=2
b.Button_close=4
b.Button_ready=2
b.Button_ready_off=2
b.Button_invite=2
b.Button_quickly_invite=2
b.Image_choose1=65
b.Image_choose3=65
b.Image_choose4=65
b.Button_plus=2
b.Button_start=50
b.Button_rankList=2
b.Button_buzhen=2
b.Button_introduction=2
b.Button_chat=2
b.Button_team_message=2
b.Button_danmu=2
b.Button_help=2
return b
end end)
_R("game/modules/classicsWar/panel/ClassicsWarHeroTipsPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
function getName(a)return g.panelNameConst.classicsWarHeroTipsPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ClassicsWarProxy:ins()
a._heroDto=c.heroDto
a._worldPos=c.worldPos
a:_initLayout()
a:setOutSideClose(true,true,true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_roomItem_pop")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_tips=a.panel:getUIByName("Image_tips")
if a._worldPos then
local b=a.Image_tips:getParent():convertToNodeSpace(a._worldPos)
a.Image_tips:setPosition(b)
end
a.Button_out=a.panel:getUIByName("Button_out")
a.Button_out:setVisible(g.mainData.classicsFormationData:isTeamLeader())
end
function _btnChakanHandler(a)a._proxy:csCheckInfo(a._heroDto)a:close()end
function _btnOutHandler(a)
a._proxy:csKickOut(a._heroDto,function()
a:close()
end)
end
function _creatEventTb(a)
local b={}
b.Button_chakan=function()a:_btnChakanHandler()end
b.Button_out=function()a:_btnOutHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_chakan=2
b.Button_out=2
return b
end end)
_R("game/modules/classicsWar/panel/ClassicsWarMatchTeamInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ClassicsWarMatchTeamInfoCell=_RM"classicsWar.compnent.ClassicsWarMatchTeamInfoCell"
function getName(a)return g.panelNameConst.classicsWarMatchTeamInfoPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
local d=c or{}
Logger.showTrace("====================组队信息 = args = %s",c)
a._openType=d.openType
a._proxy=ClassicsWarProxy:ins()
a:_initLayout()
a:_freshList()
g.mainData.classicsWarData:setNewInviteTag(false)
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_team")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_report=a.panel:getUIByName("ListView_report")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_report,nil,160,0,1,460,0)
a._listView:regCellCreater(a._cellCreater,a)
end
function _freshList(a)local b=a._proxy:getTeamInfoDataList()a._listView:resetData(b)end
function _cellCreater(a,b,c)
local d=a._listView:getCellByCellTypeFromPool("ClassicsWarMatchTeamInfoCell")
if d~=nil then return d end
d=ClassicsWarMatchTeamInfoCell:new()
d:setCellType("ClassicsWarMatchTeamInfoCell")
d:setInviteCallBack(function(b)a:_inviteHandler(b)end)
return d
end
function _inviteHandler(a,b)
if g.mainData.classicsFormationData:cruIsInTeam()then
g.alertSuspend:showAlert(lang("translate_2562"))
return
end
a._proxy:csMatchTeam(b,function(b)
if not b then
a:_freshList()
return
end
if a._openType==g.classicsWarConst.CLASSICWAR_OPEN_FROM_OUT then
a:close()
g.linkTargetManager:linkById(196,{notCleanFormationData=true})
else
a:close()
g.moduleManager.open(g.panelNameConst.classicsWarFormationPanel)
end
end)
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/classicsWar/panel/ClassicsWarScene",function(...) module(...,_SU"BaseScene",_PS)
ClassicsWarFormationDto=_RS"classicsWar.ClassicsWarFormationDto"
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
function getName(a)return g.sceneNameConst.classicsWarScene end
function dispose(a)
BarrageProxy:leaveRoom(function()
a:_removeTrriger()
a:_removeNote()
super.dispose(a)
end)
end
function _addNote(a)
g.mainData.classicsWarData:bindSetter("rewardTimes",a._freshFightRecord,a)
g.mainData.userdata:bindSetter("classic_war_coin",a._freshFightRecord,a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a._freshRedState,a)
end
function _removeNote(a)
g.mainData.classicsWarData:unbindSetter("rewardTimes",a)
g.mainData.userdata:unbindSetter("classic_war_coin",a)
removeNotification(g.noteConst.NOTE_CLASSICSWAR_RED_CHANGE,a)
end
function ctor(a,b)
super.ctor(a)
if b then
a._notCleanFormationData=b.notCleanFormationData
end
a._proxy=ClassicsWarProxy:ins()
end
function enterShow(a)
a._proxy:csGetInfo(a._notCleanFormationData,function()
a:_checkSceneInfo()
BarrageProxy:enterRoom(1,function()
if g.mainData.classicsWarData:isInAccountTime()then
g.moduleManager.open(g.panelNameConst.classicWarResPanel)
end
a:sceneReady()
end,true)
end)
end
function _checkSceneInfo(a)
a:_initLayout()
a:_initScene()
a:_addNote()
if g.mainData.classicsFormationData:cruIsInTeam()then
g.moduleManager.open(g.panelNameConst.classicsWarFormationPanel)
end
end
function reOpen(a)
Logger.showTrace("===========这里没有走么？？？？？？？")
if g.mainData.classicsFormationData:cruIsInTeam()then
g.moduleManager.open(g.panelNameConst.classicsWarFormationPanel)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_main")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_leftTimes=a.panel:getUIByName("Label_leftTimes")
a.Label_title=a.panel:getUIByName("Label_title")
a.Label_team_point=a.panel:getUIByName("Label_team_point")
a.Label_team_coin=a.panel:getUIByName("Label_team_coin")
a.Label_rank=a.panel:getUIByName("Label_rank")
a.Label_reward1=a.panel:getUIByName("Label_reward1")
a.Label_reward2=a.panel:getUIByName("Label_reward2")
a.Label_targetRank=a.panel:getUIByName("Label_targetRank")
a.Label_targetReward1=a.panel:getUIByName("Label_targetReward1")
a.Label_targetReward2=a.panel:getUIByName("Label_targetReward2")
a.Label_doubelTime_des=a.panel:getUIByName("Label_top_des_1")
a.Image_team_red=a.panel:getUIByName("Image_team_red")
a.Image_war1=a.panel:getUIByName("Image_war1")
a.Image_war2=a.panel:getUIByName("Image_war2")
a.Image_shop_red=a.panel:getUIByName("Image_shop_red")
end
function _initScene(a)
a:_freshFightRecord()
local b=g.databaseManager.classicsWarConfigReader:getDbByKey("doubleRewardTime")
local c=nil
for d,e in pairs(b)do
local f=a:_getTimeDescBystr(e[1])
local h=a:_getTimeDescBystr(e[2])
if not c then
c=f.."-"..h
else
c=c..","..f.."-"..h
end
end
a.Label_doubelTime_des:setText(c)
a:_freshRedState()
local i=g.mainData.classicsWarData:getFightType()
a.Image_war1:setVisible(i==g.classicsWarConst.FORMATION_ROAD_3)
a.Image_war2:setVisible(i==g.classicsWarConst.FORMATION_ROAD_2)
a:_finishTimer()
end
function _getTimeDescBystr(a,b)
local c=(string.sub(b,1,2))
local d=(string.sub(b,3,4))
local e=(string.sub(b,5,6))
if e=="00"then
return c..":"..d
end
return c..":"..d..":"..e
end
function _freshRedState(a)
g.classicsWarRedTree:freshUIState(a.Image_team_red,g.redDotNodeConst.RED_CLASSICSWAR_NEW_INVITE,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
g.classicsWarRedTree:freshUIState(a.Image_shop_red,g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end
function _freshFightRecord(a)
a.Label_leftTimes:setText(g.mainData.classicsWarData.rewardTimes)
a.Label_team_coin:setText(g.mainData.userdata:getClassicWarCoin())
a.Label_team_point:setText(g.mainData.classicsWarData.fightRecord)
local b=a._proxy:getCruRankRewardInfo()
local c=0
if b.cruId==nil then
a.Label_rank:setText(lang("translate_2560"))
a.Label_reward1:setText("0")
a.Label_reward2:setText("0")
else
a.Label_rank:setText(g.mainData.classicsWarData.rank)
local d=a._proxy:getRrankRewardLimitLevel(b.cruId)
if d then
a.Label_reward1:setText(d[1][3])
c=d[2][3]
end
end
if c>=10000 then c=tostring(math.floor(c/10000))..lang("ui_3210")end
a.Label_reward2:setText(c)
c=0
if b.targetId==nil then
a.Label_targetRank:setText("1")
local e=a._proxy:getRrankRewardLimitLevel(1)
a.Label_targetReward1:setText(e[1][3])
c=e[2][3]
else
local f=g.databaseManager.classicsWarRankRewardReader:getRowById(b.targetId)
a.Label_targetRank:setText(f.rank[2])
local h=a._proxy:getRrankRewardLimitLevel(b.targetId)
if h then
a.Label_targetReward1:setText(h[1][3])
c=h[2][3]
end
end
if c>=10000 then c=tostring(math.floor(c/10000))..lang("ui_3210")end
a.Label_targetReward2:setText(c)
local i=g.mainData.classicsWarData:getTitleRecord()
if i then
a.Label_title:setText(i.title_name)
a.Label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i.title_quality)))
end
end
function _finishTimer(a)
a:_removeTrriger()
local b,c=g.mainData.classicsWarData:getStartAndFinishTime()
local d=c-g.timeManager:getServerTime()
if d<0 then return end
local e=function()
a:_removeTrriger()
if not a._proxy:getIsFighting()then
g.moduleManager.open(g.panelNameConst.classicWarResPanel)
end
end
a._triggerTimer=g.timerManager:addTimer(1,nil,e,d,nil,nil,0)
end
_B(_M,"_removeTrriger",2571,"_btnBackHandler",531)
function _btnCreateTeam(a)
a._proxy:csCreateTeam(function()
g.moduleManager.open(g.panelNameConst.classicsWarFormationPanel)
end)
end
function _btnMatchTeam(a)
if not g.mainData.classicsWarData:cruIsDoubleRewardTime()then g.alertSuspend:showAlert(lang("translate_2561"))return end
a._proxy:csMatchTeam(nil,function(a)
if a then
g.moduleManager.open(g.panelNameConst.classicsWarFormationPanel)
end
end)
end
_B(_M,"_btnTeamMessageHandler",1128)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:_btnBackHandler()end
b.Button_shop=function()g.moduleManager.open(g.panelNameConst.classicsWarShopPanel)end
b.Button_rankList=function()g.moduleManager.open(g.panelNameConst.classicWarRankPanel)end
b.Button_introduction=function()g.moduleManager.open(g.panelNameConst.introductionPanel,68)end
b.Button_match=function()a:_btnMatchTeam()end
b.Button_create=function()a:_btnCreateTeam()end
b.Button_team_message=function()a:_btnTeamMessageHandler()end
b.Button_danmu=function()g.moduleManager.open(g.panelNameConst.barragePanel)end
b.Button_plus=function()a._proxy:csBuyRewardTimes()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=4
b.Button_shop=2
b.Button_rankList=2
b.Button_introduction=2
b.Button_match=2
b.Button_create=2
b.Button_team_message=2
b.Button_danmu=2
b.Button_plus=2
return b
end end)
_R("game/modules/classicsWar/panel/ClassicsWarfightMatchPanel",function(...) module(...,_SU"BasePanel",_PS)
ClassicsWarProxy=_RM"classicsWar.ClassicsWarProxy"
function getName(a)return g.panelNameConst.classicsWarfightMatchPanel end
function dispose(a)
if a._triggerTimer then
g.timerManager:removeTimer(a._triggerTimer)
a._triggerTimer=nil
end
a:_removeNote()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CLASSICSWAR_STOPMATCH,a._noteStopMatchHandler,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CLASSICSWAR_STOPMATCH,a)end
_B(_M,"ctor",3681)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_classics_war_team_match")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_time")
a.Button_cancel=a.panel:getUIByName("Button_cancel")
end
function _initPanel(a)
a.Button_cancel:setVisible(g.mainData.classicsFormationData:isTeamLeader())
local b=0
a.Label_time:setText(lang("translate_780"))
local c=function()
b=b+1
a.Label_time:setText(b..lang("ui_2502"))
end
local d=function()a:_triggerTimeEndCb()end
a._triggerTimer=g.timerManager:addTimer(1,c,nil,0,nil,nil,0)
end
function _noteStopMatchHandler(a)
a._proxy:setIsFighting(false)
a._proxy:setIsInFightScene(false)
a:close()
end
function _btnCancelHandler(a)a._proxy:csStopFightMatch()end
function _creatEventTb(a)
local b={}
b.Button_cancel=function()a:_btnCancelHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_cancel=2
return b
end end)
