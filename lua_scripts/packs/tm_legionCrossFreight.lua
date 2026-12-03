local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/legionCrossFreight/LegionCrossFreightBuyPanel",function(...) module(...,_SM"legionCrossFreight.LegionCrossFreightBuyPanel",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
function buyCallback(a)
local b=a._rechargeConfig
local c="04"
local d=31
local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,b.id,e}
)
end end)
_R("game/game_TM/modules_TM/legionCrossFreight/LegionCrossFreightProxy",function(...) module(...,_SC"BaseProxy",_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
TeamRobReportProxy=_RT("legionCrossFreight.rob.TeamRobReportProxy"):ins()
ChatProxy=_RM("chat.ChatProxy"):ins()
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
FormationProxy=_RT("formation.FormationProxy"):ins()
isAutoProgress=false
inviteCartId=0
inviteCartTid=0
robCartId=-1
robCartRobTime=1
_ins=nil
_B(_M,"ins",951)
_BT(_M,"ctor",3289)
function essentialData(a)return{a._dataClass}end
function _moduleRequestMethodName(a)
Logger.showTrace("\n\n请求方法")
return g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GETINFO
end
_B(_M,"getInfo",5327)
function clearCartInfo(a,b,c,d)
local e={b,c}
a:funcTip("清理目标镖车数据",e)
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_CLEAR_CART_INFO,function(c,e)
if c=="ok"then
a._dataClass._curTempNewCartType=0
a._dataClass:clearTempNewCartInfo(b)
if d then d()end
end
end,e)
end
function refreshRandomCartRequest(a,b,c)
local d=1
if b then
d=2
end
local e={d}
local f=function(d)
if d.ret=="ok"then
local e=27
a._dataClass._cartInMap={}
for f,h in ipairs(d.data.self_cart)do
if#a._dataClass._cartInMap>=e then break end
table.insert(a._dataClass._cartInMap,h)
end
table.sort(a._dataClass._cartInMap,function(a,b)
return a.end_time>b.end_time
end)
local i={}
for j,k in ipairs(d.data.group_cart)do
table.insert(i,k)
end
for l,m in ipairs(d.data.fast_cart)do
table.insert(i,m)
end
for n,o in ipairs(d.data.treasure_cart)do
table.insert(i,o)
end
table.sort(i,function(a,b)
return a.end_time>b.end_time
end)
for p,q in ipairs(i)do
if#a._dataClass._cartInMap>=e then break end
table.insert(a._dataClass._cartInMap,q)
end
a._dataClass._lastRefreshTime=d.data.last_refresh_time or 0
a._dataClass._refreshMapNum=a._dataClass._refreshMapNum+1
a._dataClass.otherMultiCartNum=#d.data.group_cart+#d.data.fast_cart+#d.data.treasure_cart
if c then c()end
else
a:funcTip("刷新地图错误",d)
local r={}
r["close"]=lang("translate_3373")
r["over refresh num"]=lang("translate_3982")
r["in cd"]=lang("translate_3953")
r["not in guild"]=lang("translate_3924")
g.alertSuspend:showAlert(r[d.ret]or d.ret)
if b==false and c then
c()
end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REFRESH_ALL_CART,f,e)
end
function getEnemyCartsRequest(a,b)
local c
if(not g.mainData_TM.cleanBattleData:isFunctionOpen())or not g.mainData_TM.cleanBattleData:isMatch()then
g.alertSuspend:showAlert(lang("translate_4079"))
return
else
c=g.mainData_TM.cleanBattleData:getCleanInfo().matchGuildId
Logger.showTrace("对手军团id = "..c)
end
local d={c}
local e=function(c)
if c.ret=="ok"then
a._dataClass._enemyCarts={}
for d,e in ipairs(c.data.self_cart)do
table.insert(a._dataClass._enemyCarts,e)
end
for f,h in ipairs(c.data.group_cart)do
table.insert(a._dataClass._enemyCarts,h)
end
for i,j in ipairs(c.data.fast_cart)do
table.insert(a._dataClass._enemyCarts,j)
end
table.sort(a._dataClass._enemyCarts,function(a,b)
return a.end_time>b.end_time
end)
a._dataClass.enemyMultiCartNum=#c.data.group_cart+#c.data.fast_cart
if b then b()end
else
local k=c.ret
local l={}
l["close"]=lang("translate_3373")
l["cart empty"]=lang("translate_4080")
a:funcTip("获取敌对军团镖车错误 "..k)
g.alertSuspend:showAlert(l[k]or k)
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GET_ENEMY_CART,e,d)
end
function getCartDataRequest(a,b,c,d,e)
local f={b,c}
local h=function(c)
if c and type(c)=="table"then
c.isMine=e or false
local f=a._dataClass:saveTempCartInfo(c)
if f then
if d then d(c)end
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightCartDetailPanel)
end
else
if c=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
elseif c=="cart id not found"then
g.alertSuspend:showAlert(lang("translate_4081"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)
elseif c=="cart arrive"then
g.alertSuspend:showAlert(lang("translate_3920"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)
elseif c=="cart can not be rob"then
g.alertSuspend:showAlert(lang("translate_4082"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)
elseif c=="cart can be get info"then
g.alertSuspend:showAlert(lang("translate_4082"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)
else
g.alertSuspend:showAlert(lang("translate_3986")..c)
end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GET_CART_DATA,h,f)
end
function checkCartAvailableRequest(a,b,c)
local d={b}
local e={}
local f=function(d)
if d.ret=="ok"then
if c then c(d.data)end
else
a:funcTip("检查镖车操作权限有误",d)
if d.ret=="close"then
g.alertSuspend:showAlert(lang("translate_3373"))
elseif d.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
elseif d.ret=="not have depart auth"then
g.alertSuspend:showAlert(lang("translate_3987"))
elseif d.ret=="over group trans limit"then
g.alertSuspend:showAlert(lang("translate_3988"))
a._dataClass._remainNum.legionFreight=0
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
elseif d.ret=="over group fast trans limit"then
g.alertSuspend:showAlert(lang("translate_3989"))
a._dataClass._remainNum.legionSpecialFreight=0
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
elseif d.ret=="other user operating"then
g.alertSuspend:showAlert(lang("translate_3990"))
elseif d.ret=="cart running"or d.ret=="fast cart running"then
g.alertSuspend:showAlert(lang("translate_3991"))
local e=d.data
if b==a._dataClass.CARTL_LEGION then
a._legionCart=e
if d.remainNum and d.remainNum>=0 then
a._dataClass._remainNum.legionFreight=d.remainNum
end
else
a._specialCart=e
if d.remainNum and d.remainNum>=0 then
a._dataClass._remainNum.legionSpecialFreight=d.remainNum
end
end
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_MYCART,{
["type"]=b,
["data"]=e
})
a:getCartDataRequest(e.id,b)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
elseif d.ret=="cart_tid not match"then
g.alertSuspend:showAlert(lang("translate_3992"))
else
g.alertSuspend:showAlert(lang("translate_3993")..d.ret)
end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_CHECK_CART_AVAILABLE,f,d)
end
function getInviteListRequest(a,b,c,d,e)
local f=4-b
local h=(d-1)/5+1
local i={f,c,h,e}
local j=function(f,h)
if f.ret=="ok"then
a._dataClass._inviteList=f.data
a.inviteCartId=c
a.inviteCartTid=d
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightInvitePanel,{
["id"]=c,
["inviteType"]=b,
["carriageIndex"]=e
})
else
if f.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GETINVITELIST,j,i)
end
function inviteRequest(a,b,c,d,e)
local f=4-c
local h={a.inviteCartId,f,d,b.cross_guild_uid}
local i={}
i.inviteType=c
i.carriageIndex=d
i.playerData=b
a:funcTip("邀请参数",h)
a:funcTip("邀请数据inviteInfo",i)
local j=function(b)
if c~=3 and b.ret=="ok"then
a:funcTip("邀请成功",i)
if c==a._dataClass.INVITE_DEF then
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,i)
elseif c==a._dataClass.INVITE_PASSENGER then
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,i)
end
if e then e()end
elseif c==a._dataClass.INVITE_ROB and b.ret=="ok"then
a:funcTip("邀请成功",i)
i.playerData.hero_formation=b.data.hero_formation
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_ROB,i)
if e then e()end
else
local d=b.ret
local f=""
if d=="close"then
f=lang("translate_3373")
elseif d=="invite user guild error"then
f=lang("translate_3994")
elseif d=="passenger pos error"then
f=lang("translate_3995")
elseif d=="passenger out of limit"then
f=lang("translate_3996")
elseif d=="invite out of num"and c==2 then
f=lang("translate_3997")
elseif d=="already in passenger"then
f=lang("translate_3998")
elseif d=="in other passenger"then
f=lang("translate_3999")
elseif d=="invite out of num"and c==1 then
f=lang("translate_4000")
elseif d=="already in defender"and c==1 then
f=lang("translate_4001")
elseif d=="in other defender"and c==1 then
f=lang("translate_4002")
elseif d=="have been invited"then
f=lang("translate_4003")
elseif d=="invite num max"then
f=lang("translate_4004")
elseif d=="invite error"then
f=lang("translate_4005")
elseif d=="not in guild"then
f=lang("translate_3924")
elseif d=="can not op this cart"then
f=lang("translate_4006")
end
g.alertSuspend:showAlert(lang("translate_4007")..f)
end
end
if c==3 then
local k={a.inviteCartId,b.cross_guild_uid}
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_INVITE_ROB,j,k)
else
if a.inviteCartTid<11 then
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_INVITE_LEGION,j,h)
else
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_INVITE_SPECIAL,j,h)
end
end
end
function removeRequest(a,b,c,d,e)
local f=4-c
local h={a.inviteCartId,f,d,b.cross_guild_uid}
local i={}
i.inviteType=c
i.carriageIndex=d
i.playerData=b
a:funcTip("取消邀请参数",h)
a:funcTip("取消邀请数据",i)
local j=function(f)
if f=="ok"then
a._dataClass:removeInvite(b,c,d)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,i)
if e then e()end
else
local h=f
if h=="close"then
g.alertSuspend:showAlert(lang("translate_3373"))
elseif h=="not have user"then
g.alertSuspend:showAlert(lang("translate_4008"))
elseif h=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
elseif h=="can not op this cart"then
g.alertSuspend:showAlert(lang("translate_4006"))
else
g.alertSuspend:showAlert(lang("translate_4009")..f)
end
end
end
if c==3 then
local k={a.inviteCartId,b.cross_guild_uid}
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REMOVE_ROB,j,k)
else
if a.inviteCartTid<11 then
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REMOVE_LEGION,j,h)
else
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REMOVE_SPECIAL,j,h)
end
end
end
function getFormationRequest(a,b,c,d,e,f)
local h={b,c,d,e,f}
a:funcTip(lang("translate_4010"),{
[lang("translate_4011")]=b,
[lang("translate_4012")]=c,
[lang("translate_3963")]=d,
[lang("translate_4013")]=e,
[lang("translate_4014")]=f
})
local i=function(a,b)
if a.ret=="ok"then
local c=HeroFormationInfo:new()
c:init(a.data)
FormationProxy:ins().heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)
else
g.alertSuspend:showAlert(lang("translate_4015")..a.ret)
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GET_FORMATION,i,h)
end
function refreshCartQualityRequest(a,b,c)
local d={b}
local e=function(c)
if c.ret=="ok"then
a._dataClass:refreshCartQuality(b,c.data.quality,false)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,b)
else
a:funcTip("刷新品质有误",c)
if c.ret=="close"then
g.alertSuspend:showAlert(lang("translate_3373"))
elseif c.ret=="max quality"then
g.alertSuspend:showAlert(lang("translate_4016"))
a._dataClass:refreshCartQuality(b,a._dataClass.MAX_QUALITY,true)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,b)
elseif c.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
elseif c.ret=="treasure cart"then
a._dataClass.ready_treasure_cart=c.data
a._dataClass._remainNum.treasure_group_trans_num=a._dataClass._remainNum.treasure_group_trans_num-1
local d=a._dataClass._remainNum.personalFreight
a._dataClass._remainNum.personalFreight=d-1
a._dataClass:refreshCartQuality(b,1,false)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
g.alertSuspend:showAlert(lang("ui_4927"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,b)
elseif c.ret=="have treasure cart"then
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightTreasureCartPanel)
elseif c.ret=="cart limit"then
g.alertSuspend:showAlert(lang("translate_4361"))
else
g.alertSuspend:showAlert(lang("translate_4017")..c.ret)
end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REFRESH_CART_QUALITY,e,d)
end
function startFreightRequest(a,b,c,d)
local e={}
local f
if b==1 then
f=g.netConst_TM.CS_LEGIONCROSS_FREIGHT_START_FREIGHT_PERSONAL
else
e={c,b}
f=g.netConst_TM.CS_LEGIONCROSS_FREIGHT_START_FREIGHT_MULTI
end
local h=function(e)
if e.ret=="ok"then
e.data.isMine=true
e.data.is_same_legion=true
a._dataClass:startFreight(b,e.data)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT_REFRESH,{b,e.data})
if d then d()end
else
Logger.showTrace("发车失败 "..e.ret)
if b~=1 then
a:clearCartInfo(b,c)
end
if e.ret=="have running cart"then
g.alertSuspend:showAlert(lang("translate_4018"))
elseif e.ret=="cart running"then
if b==a._dataClass.CART_SPECIAL then
g.alertSuspend:showAlert(lang("translate_4019"))
if e.remainNum and e.remainNum>=0 then
a._dataClass._remainNum.legionSpecialFreight=e.remainNum
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
end
end
elseif e.ret=="over self trans limit "then
g.alertSuspend:showAlert(lang("translate_4020"))
elseif e.ret=="over group trans limit"then
g.alertSuspend:showAlert(lang("translate_4021"))
elseif e.ret=="over fast trans limit"then
g.alertSuspend:showAlert(lang("translate_4022"))
elseif e.ret=="over group fast trans limit"then
g.alertSuspend:showAlert(lang("translate_4023"))
a._dataClass._remainNum.legionSpecialFreight=0
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
elseif e.ret=="not have depart auth"then
g.alertSuspend:showAlert(lang("translate_4024"))
elseif e.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3578"))
elseif e.ret=="cart leader not match"then
g.alertSuspend:showAlert(lang("translate_4025"))
elseif e.ret=="defender num not max"then
g.alertSuspend:showAlert(lang("translate_4026"))
elseif e.ret=="cart_tid not match"then
g.alertSuspend:showAlert(lang("translate_4027"))
else
g.alertSuspend:showAlert(lang("translate_4028")..e.ret)
end
end
end
g.network:sendMsg(f,h,e)
end
function callTreasureCart(a,b)
local c=function(c)
if c.ret=="ok"then
a._dataClass.ready_treasure_cart=c.data
a._dataClass._remainNum.treasure_group_trans_num=a._dataClass._remainNum.treasure_group_trans_num-1
local d=a._dataClass._remainNum.personalFreight
a._dataClass._remainNum.personalFreight=d-1
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
if b then b()end
elseif c.ret=="cart limit"then
g.alertSuspend:showAlert(lang("translate_4362"))
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_CALLTREASURECART,c)
end
function refreshTreasureCartReward(a,b,c)
local d=function(b)
if b.ret=="ok"then
a._dataClass.ready_treasure_cart["reward_refresh_id"]=b.data["reward_refresh_id"]
if c then c()end
elseif b.ret=="cart error"then
g.alertSuspend:showAlert(lang("translate_4363"))
elseif b.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif b.ret=="not enough"then
g.alertSuspend:showAlert(lang("translate_4364"))
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REFRESHTREASURECARTREWARD,d,{a._dataClass.ready_treasure_cart["cart_id"],a._dataClass._myCrossGuildUid,b})
end
function checkTreasureCart(a,b)
local c=function(c)
if c.ret=="treasure cart created"then
a._dataClass.ready_treasure_cart=c.data
if b then b()end
elseif c.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif c.ret=="treasure cart running"then
g.alertSuspend:showAlert(lang("translate_4365"))
elseif c.ret=="no treasure cart"then
a._dataClass.ready_treasure_cart=nil
if b then b()end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_CHECKTREASURECART,c)
end
function getTreasureCartInviteList(a,b,c,d)
local e=function(a)
if a.ret=="ok"then
if d then d(a.data)end
elseif a.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif a.ret=="pos error"then
g.alertSuspend:showAlert(lang("translate_4366"))
elseif a.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_4367"))
elseif a.ret=="treasure cart running"then
g.alertSuspend:showAlert(lang("translate_4365"))
elseif a.ret=="cart departed"then
g.alertSuspend:showAlert(lang("translate_4368"))
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GETTREASURECARTINVITELIST,e,{b,c})
end
function treasureCartInvite(a,b,c,d,e)
local f=function(a)
if a.ret=="ok"then
if e then e()end
elseif a.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif a.ret=="invite user guild error"then
g.alertSuspend:showAlert(lang("translate_4369"))
elseif a.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_4367"))
elseif a.ret=="passenger pos error"then
g.alertSuspend:showAlert(lang("translate_3995"))
elseif a.ret=="passenger out of limit"then
elseif a.ret=="already in passenger"then
g.alertSuspend:showAlert(lang("translate_4370"))
elseif a.ret=="in other passenger"then
g.alertSuspend:showAlert(lang("translate_4371"))
elseif a.ret=="treasure cart running"then
g.alertSuspend:showAlert(lang("translate_4365"))
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_TREASURECARTINVITE,f,{b,c,d})
end
function treasureCartUnInvite(a,b,c,d,e)
local f=function(a)
if a.ret=="ok"then
elseif a.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif a.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_4372"))
elseif a.ret=="not found this user"then
g.alertSuspend:showAlert(lang("translate_4373"))
elseif a.ret=="cart departed"then
g.alertSuspend:showAlert(lang("translate_4368"))
end
if e then e()end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_TREASURECARTUNINVITE,f,{b,c,d})
end
function clearTreasureCartInfo(a,b,c)
local d=function(a)
if c then c()end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_CLEARTREASURECARTINFO,d,{b})
end
function departTreasureCart(a,b,c)
local d=function(b)
if b.ret=="ok"then
a._dataClass._treasureCart=b.data
b.data.isMine=true
b.data.is_same_legion=true
a._dataClass:startFreight(4,b.data)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT_REFRESH,{4,b.data})
if c then c()end
elseif b.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif b.ret=="cart departed"then
g.alertSuspend:showAlert(lang("translate_4368"))
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_DEPARTTREASURECART,d,{b})
end
function robTreasureCart(a,b,c)
if a._dataClass._remainNum.rob<=0 then
g.alertSuspend:showAlert(lang("translate_3972"))
return
end
local d=function(b)
local d=a._dataClass._tempCartInfo
if b.ret=="ok"then
robCartId=d.id
robCartRobTime=d.rob_num
a:treasureRobRequestCallback(b.data,d,nil,false,false,b.data.result)
if c then c()end
elseif b.ret=="close"then
g.alertSuspend:showAlert(lang("translate_925"))
elseif err=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
elseif err=="user can not rob"then
g.alertSuspend:showAlert(lang("translate_4031"))
elseif err=="help loot num not enough"then
g.alertSuspend:showAlert(lang("translate_4035"))
elseif err=="can not rob self"then
g.alertSuspend:showAlert(lang("translate_4032"))
elseif err=="no reward can be rob"then
g.alertSuspend:showAlert(lang("translate_4033"))
elseif err=="cart have arrive"then
g.alertSuspend:showAlert(lang("translate_3969"))
elseif err=="cart can not be rob"then
g.alertSuspend:showAlert(lang("translate_4036"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,d.id)
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_ROBTREASURECART,d,{b})
end
_BT(_M,"treasureRobRequestCallback",8122)
function shareRequest(a,b,c,d,e,f,h)
local i={}
i.quality=d
i.cart_id=e
i.cart_tid=f
local j=g.chatConst.CS_FREIGHT_MSG
local k=function(b,c)
a:funcTip("分享到跨服军团聊天返回",{b,c})
if c[1]==g.chatConst.CS_FREIGHT_MSG then
g.alertSuspend:showAlert(lang("translate_4478"))
end
ChatProxy:onGuildCrossServerSend(b,c)
end
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_27"))
else
local l,m
l,m=ChatProxy:checkBlockAndFilter(g.util:tableToString(i),j,m)
if not l then
if j==1 then
i=g.stringUtil.chatStringFilter(i)
end
i.guild_name=b
i.name=c
g.network:sendMsg(g.netConst_TM.CS_CHAT_GUILD_CROSS_SERVER_SEND,k,{j,i,m})
end
end
end
function useVoucherRequest(a,b)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_3373"))
return
end
if g.mainData_TM.bagData:bagIsFullByBagReward(b)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local c={1}
local d=function(a,b)
if a=="ok"then
elseif a~=nil then
g.alertSuspend:showAlert(lang("translate_4030")..a)
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_USEVOUCHER,d,c)
end
function useVoucherByWeeklyCard(a,b)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_3373"))
return
end
if g.mainData_TM.bagData:bagIsFullByBagReward(b)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local c={30}
local d=function(a,b)
if a=="ok"then
elseif a~=nil then
g.alertSuspend:showAlert(lang("translate_4030")..a)
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_USEVOUCHERBYWEEKLYCARD,d,c)
end
function recvWeeklyCardDailyReward(a,b,c)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_3373"))
return
end
if g.mainData_TM.bagData:bagIsFullByBagReward(b)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local d=function(a,b)
if a=="ok"then
if c then c()end
elseif a=="no weekly card"then
g.alertSuspend:showAlert(lang("translate_4422"))
elseif a=="received"then
g.alertSuspend:showAlert(lang("translate_4423"))
elseif a=="close"then
elseif a=="cfg error"then
g.alertSuspend:showAlert(a)
elseif a=="user info error"then
g.alertSuspend:showAlert(a)
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_RECVWEEKLYCARDDAILYREWARD,d)
end
function robCheckRequest(a,b,c,d)
local e=a._dataClass:getCartConfigDataById(b).cartType
local f={e,c}
local h=function(a,b)
if a.ret=="ok"then
if d then d(true,a.data)end
else
local e=a.ret
if e=="close"then
g.alertSuspend:showAlert(lang("translate_3373"))
elseif e=="user can not rob"then
g.alertSuspend:showAlert(lang("translate_4031"))
elseif e=="can not rob self"then
g.alertSuspend:showAlert(lang("translate_4032"))
elseif e=="no reward can be rob"then
g.alertSuspend:showAlert(lang("translate_4033"))
elseif e=="cart have arrive"then
g.alertSuspend:showAlert(lang("translate_3969"))
elseif e=="cart can not be rob"then
g.alertSuspend:showAlert(lang("translate_3919"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,c)
elseif a.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
else
g.alertSuspend:showAlert(lang("translate_4034")..a.ret)
end
if d then d(false)end
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_ROB_MULTI_CHECK,h,f)
end
function robRequest(a,b,c,d,e)
robCartId=-1
robCartRobTime=0
if a._dataClass._remainNum.rob<=0 then
g.alertSuspend:showAlert(lang("translate_3972"))
return
end
local f=a._dataClass._tempCartInfo
local h
local i=function(c)
g.moduleManager.close(g.panelNameConst_TM.legionCrossFreightCartDetailPanel)
g.moduleManager.close(g.panelNameConst_TM.legionCrossFreightRobDetailPanel)
g.moduleManager.close(g.panelNameConst_TM.legionCrossFreightRobFormationPanel)
a._dataClass:clearTempCartInfo()
if c.ret=="ok"then
robCartId=f.id
robCartRobTime=f.rob_num
if b==1 then
a:personalRobRequestCallback(c.data,f,nil,false,false,c.data.result)
else
a:teamRobRequestCallback(c.data,false,false,e)
end
else
a:funcTip("劫镖失败 "..c.ret)
local d=c.ret
if d=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
elseif d=="close"then
g.alertSuspend:showAlert(lang("translate_3373"))
elseif d=="user can not rob"then
g.alertSuspend:showAlert(lang("translate_4031"))
elseif d=="help loot num not enough"then
g.alertSuspend:showAlert(lang("translate_4035"))
elseif d=="can not rob self"then
g.alertSuspend:showAlert(lang("translate_4032"))
elseif d=="no reward can be rob"then
g.alertSuspend:showAlert(lang("translate_4033"))
elseif d=="cart have arrive"then
g.alertSuspend:showAlert(lang("translate_3969"))
elseif d=="cart can not be rob"then
g.alertSuspend:showAlert(lang("translate_4036"))
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,f.id)
elseif c.ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
else
g.alertSuspend:showAlert(lang("translate_4037")..tostring(d))
end
end
end
if b==1 then
h={f.id}
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_ROB_PERSONAL,i,h)
else
local j=a._dataClass:getCartConfigDataById(c).cartType
h={j,f.id,d}
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_ROB_MULTI,i,h)
end
end
function getRobReportRequest(a,b)
local c={}
local d=function(c)
if c.ret=="ok"then
a._dataClass._robReportData=c.data
if b then b()end
else
local d=c.ret
local e={}
e["close"]=lang("translate_3373")
e["not in guild"]=lang("translate_3924")
e[""]=""
g.alertSuspend:showAlert(e[d])
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GETREPORT_ROB,d,c)
end
function getMyCartReportRequest(a,b)
local c={}
local d=function(c)
if c.ret=="ok"then
a._dataClass._myCartReportData=c.data
if b then b()end
else
local d=c.ret
local e={}
e["close"]=lang("translate_3373")
e["not in guild"]=lang("translate_3924")
e[""]=""
g.alertSuspend:showAlert(e[d])
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GETREPORT_MY_CART,d,c)
end
function revengeRequest(a,b,c,d)
local e={b,c}
local f=function(b)
if b.ret=="ok"then
local c={}
local e=0
local f
local h
if b.data.self_cart>0 then
h=1
f=b.data.self_cart
c[1]=b.data.self_cart
e=e+1
end
if b.data.group_cart>0 then
h=2
f=b.data.group_cart
c[2]=b.data.group_cart
e=e+1
end
if b.data.fast_cart>0 then
h=3
f=b.data.fast_cart
c[3]=b.data.fast_cart
e=e+1
end
a:funcTip("复仇数据",c)
if e==0 then
g.alertSuspend:showAlert(lang("translate_4083"))
elseif e==1 then
a:getCartDataRequest(f,h)
else
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightRobChoosePanel,c)
end
if d then d(b.data)end
elseif b.ret=="over time"then
g.alertSuspend:showAlert(lang("translate_4084"))
g.moduleManager.close(g.panelNameConst_TM.legionCrossFreightReportPanel)
else
local i=b.ret
local j={}
j["close"]=lang("translate_3373")
j["not in guild"]=lang("translate_3924")
j[""]=""
g.alertSuspend:showAlert(j[i])
end
end
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_GETINFO_REVENGE,f,e)
end
function replayRobFightRequest(a,b,c)
local d={c}
if b then
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REPLAY_MULTI,function(b)
if b.ret=="ok"then
a:teamRobRequestCallback(b.data,true,true)
elseif b.ret=="over time"then
g.alertSuspend:showAlert(lang("translate_4084"))
g.moduleManager.close(g.panelNameConst_TM.legionCrossFreightReportPanel)
else
local c=b.ret
local d={}
d["close"]=lang("translate_3373")
d["not in guild"]=lang("translate_3924")
d["not have record"]=lang("translate_4085")
g.alertSuspend:showAlert(d[c]or c)
end
end,d)
else
g.network:sendMsg(g.netConst_TM.CS_LEGIONCROSS_FREIGHT_REPLAY_SINGLE,function(b)
if b.ret=="ok"then
a:personalRobRequestCallback(b.data,nil,nil,true,true)
elseif b.ret=="over time"then
g.alertSuspend:showAlert(lang("translate_4084"))
g.moduleManager.close(g.panelNameConst_TM.legionCrossFreightReportPanel)
else
local c=b.ret
local d={}
d["close"]=lang("translate_3373")
d["not in guild"]=lang("translate_3924")
d["not have record"]=lang("translate_4085")
g.alertSuspend:showAlert(d[c]or c)
end
end,d)
end
end
_BT(_M,"personalRobRequestCallback",8122)
function fightEndCallback(a,b,c,d,e,f)
local h=c
local i=CopyAccountDto:new()
i.type=CopyAccountDto.TYPE_LEGION_CROSS_FREIGHT_ROB
i.backCb=function(...)
Logger.showTrace("\t\t关闭战斗奖励展示 "..tostring(a._dataClass._isInScene))
if not a._dataClass._isInScene then
g.moduleManager.backScene()
a._dataClass:enterScene()
else
if h then
g.moduleManager.close(g.panelNameConst_TM.copySuccessPanel)
else
g.moduleManager.close(g.panelNameConst_TM.copyFailPanel)
end
end
if h and(not e)then
local b=robCartRobTime+1
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_ROB_SUCCESS,{
["isWin"]=true,
["cartId"]=robCartId,
["curRobTime"]=b
})
end
end
i.fightReport=b.battle_record
i.fightReportId=b.brid
i.resource=b.drop_reward
i.isMulti=false
i.startData=d
i.needReplay=f or false
local j=FightProxy:getUserInfo()
i.myInfo={
name=j["1"].uname,
quality=j["1"].quality,
fc=j["1"].fight_force,
}
i.friendInfo={
name=j["2"].uname,
quality=j["2"].quality,
fc=j["2"].fight_force,
}
if h then
g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=i})
elseif not h then
g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=i})
end
end
function teamRobRequestCallback(a,b,c,d,e)
if not c then
if b.reward==nil or#b.reward==0 then
g.alertSuspend:showAlert(lang("translate_4038"))
end
a._dataClass:changeRobTime(-1,(b.winnerTeam==b.attack_team.tid))
if b.winnerTeam==b.attack_team.tid then
local f=a._dataClass._configDbReader:getRowById(1)
local h=robCartRobTime+1
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_ROB_SUCCESS,{
["isWin"]=true,
["cartId"]=robCartId,
["curRobTime"]=h
})
end
end
TeamRobReportProxy:parseData(b,b.reward)
TeamRobReportProxy.fightEndData.needReplay=d or true
a._dataClass:leaveScene()
g.moduleManager.open(g.sceneNameConst_TM.legionCrossFreightTeamRobReportScene,nil,true)
end
function funcTip(a,b,c)
if g.openTest or true then return end
local d="\t========================== 跨服军团押镖：replace ==========================\n"
local e="\n\t"..string.trim(string.split(debug.traceback("",2),"\n")[3]).."\n"
d=e..d:gsub("replace",tostring(b))
Logger.showTrace(d)
if c and type(c)=="table"then
print(g.util:tableToString(c))
Logger.showTrace("\t====================================================\n\n")
end
end
_B(_M,"clearWidgetTable",7268)
function testFightRewardPanel(a)
local b=CopyAccountDto:new()
b.type=CopyAccountDto.TYPE_LEGION_CROSS_FREIGHT_ROB
b.backCb=function(...)
local a=g.mainData_TM.legionCrossFreightData
Logger.showTrace("\t\t关闭战斗奖励展示")
if not a._isInScene then
g.moduleManager.backScene()
a:enterScene()
else
g.moduleManager.close(g.panelNameConst_TM.copySuccessPanel)
g.moduleManager.close(g.panelNameConst_TM.copyFailPanel)
end
end
b.resource={}
b.resource[1]={4,19144,5}
b.resource[2]={4,28005,15}
b.resource[3]={2,0,100}
b.needReplay=true
a:funcTip("检查劫镖奖励展示 ",b)
g.alertManager:showAlerTips("functionKey_legionCrossFreight_showRobReward",
lang("translate_4039"),
function()g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=b})end,
function()
g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=b})
end,
lang("translate_4040"),false,true
)
end end)
_R("game/game_TM/modules_TM/legionCrossFreight/LegionCrossFreightScene",function(...) module(...,_SU"BaseScene",_PS)
LegionCrossFreightCart=_RT"legionCrossFreight.component.LegionCrossFreightCart"
RobGrainProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=60
ARM_PATH="common/"
RAIL={470,360,250,120}
_BT(_M,"ctor",8147)
_B(_M,"dataReady",6301)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_main")
a:addWidget(a.panel)
a.btn_refresh=a.panel:getUIByName("Button_refresh")
a.refreshCDLab=a.panel:getUIByName("Label_refresh_cd")
a.btn_switch=a.panel:getUIByName("Button_my")
a.arrowBtn=a.panel:getUIByName("Button_arrow")
a.infoImg=a.panel:getUIByName("Image_info")
a.lb_aloneFreightnNum=a.panel:getUIByName("Label_aloneGrainNum")
a.lb_legionFreightNum=a.panel:getUIByName("Label_groupNum")
a.lb_legionFreightNum:setPositionY(-101)
a.lb_specialFreightPersonalNum=a.panel:getUIByName("Label_specialGrainNum")
a.lb_specialFreightLegionNum=a.panel:getUIByName("Label_goonNum_limit")
a.Label_treasureGrainNum=a.panel:getUIByName("Label_treasureGrainNum")
a.Label_treasureGrainNum_limit=a.panel:getUIByName("Label_treasureGrainNum_limit")
a.img_zhoukaRed=a.panel:getUIByName("Image_zhoukaRed")
a.img_zhoukaRed:setVisible(g.mainData_TM.legionCrossFreightData:checkWeekCardRed())
a.lb_passengerNum=a.panel:getUIByName("Label_passengerNum")
a.lb_robNum=a.panel:getUIByName("Label_robNum")
a.lb_helpRobNum=a.panel:getUIByName("Label_helpRobNum")
a.lb_helpRobNum:setPositionX(a.lb_helpRobNum:getPositionX()+80)
a.lb_helpDefNum=a.panel:getUIByName("Label_goonNum")
a.lb_helpRobDes=a.panel:getUIByName("Label_helpRob_des")
a.lb_helpRobDes:setText(lang("translate_4477"))
a.panel:getUIByName("Image_14"):setTouchEnabled(true)
a.img_showEnemyCarts=a.panel:getUIByName("Image_choose")
a.img_showEnemyCarts:setVisible(false)
a.lab_des1=a.panel:getUIByName("Label_des1")
a.lab_des1:setVisible(false)
a._Image_14=a.panel:getUIByName("Image_14")
a._Image_14:setVisible(false)
a._Image_bg1=a.panel:getUIByName("Image_bg1")
a._Image_bg1:setSize(CCSizeMake(a._Image_bg1:getSize().width,46))
a._Label_groupDes=a.panel:getUIByName("Label_groupDes")
a._Label_groupDes:setPositionY(-101)
a._Label_specialNum_des=a.panel:getUIByName("Label_specialNum_des")
a._Label_specialNum_des:setPositionY(-101)
a._Label_treasureGrain_des=a.panel:getUIByName("Label_treasureGrain_des")
a._Label_treasureGrain_des:setPositionY(-47)
a._Label_treasureGrainNum=a.panel:getUIByName("Label_treasureGrainNum")
a._Label_treasureGrainNum:setPositionY(-47)
a._Label_treasureGrain_des_limit=a.panel:getUIByName("Label_treasureGrain_des_limit")
a._Label_treasureGrain_des_limit:setPositionY(-74)
a._Label_treasureGrainNum_limit=a.panel:getUIByName("Label_treasureGrainNum_limit")
a._Label_treasureGrainNum_limit:setPositionY(-74)
a.panel:getUIByName("Label_specialNum_des"):setVisible(false)
a.lb_specialFreightPersonalNum:setVisible(false)
a.lb_specialFreightLegionNum:setVisible(false)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_aloneGrainNum"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_groupNum"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_specialGrainNum"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_goonNum_limit"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_passengerNum"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_robNum"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_helpRobNum"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_goonNum"),"000000",1)
a.mapView=a.panel:getUIByName("ScrollView_map")
a.mapView:setInnerContainerSize(CCSize(2272,768))
if g.layerManager.is_need_selfAdaptation_bg then
local b=g.config.designSize.width*g.layerManager.selfAdaptation_scaleX
local c=(g.config.designSize.width-b)/2
a.mapView:setPositionX(c)
a.mapView:setSize(CCSize(b,a.mapView:getSize().height))
end
a:initRollBg()
local d=Layout:create()
d:setSize(CCSize(2272,768))
a.layer_othersCarts=d
a.mapView:addChild(d,0,1)
local e=Layout:create()
e:setSize(CCSize(2272,768))
a.layer_enemyCarts=e
a.mapView:addChild(e,0,2)
a.layer_othersCarts:setVisible(not a._showEnemyCart)
a.layer_enemyCarts:setVisible(a._showEnemyCart)
local f=function(...)
a.refreshCDLab:setVisible(false)
a._isRefreshCd=false
end
a.refreshTimerLab=LessTimeLabelAdapter:new()
a.refreshTimerLab:regInfo(a.refreshCDLab,nil,nil,f)
g.util.addLabelStrokeHex(a.refreshCDLab,"82240f",1)
a:initExtendComp()
end
function initRollBg(a)
a.sceneBg=g.baseJsonUI:new("UI_crossServer_robGrain_main_bg")
a.mapView:addChild(a.sceneBg)
a.sceneBg:setPosition(ccp(0,0))
local b=CCArray:create()
local c=function()
a.sceneBg:setPosition(ccp(0,0))
end
b:addObject(CCMoveBy:create(10,ccp(-1136,0)))
b:addObject(CCCallFunc:create(c))
a.sceneBg:runAction(CCRepeatForever:create(CCSequence:create(b)))
end
_B(_M,"initExtendComp",6102)
function setCartDataToUI(a)a:refreshMap()end
function addEventAndSound(a)
a:regBtnTouchEvent("Button_back",function()
g.moduleManager.backScene()
end,nil,g.soundConst.SOUND_UI_NORMAL_BACK)
a:regBtnTouchEvent("Button_arrow",function()
a:extendInfoHandler()
end)
a:regBtnTouchEvent("Button_refresh",function()
if a._isRefreshCd then
g.alertSuspend:showAlert(lang("translate_3953"))
return
end
local b=a._dataClass._configDbReader:getRowById(1)
a._proxy:funcTip("刷新镖车")
a._proxy:refreshRandomCartRequest(true,function()
a:refreshMap()
end)
end)
a:regBtnTouchEvent("Button_recharge",function()
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightBuyPanel)
end)
a:regBtnTouchEvent("Button_formation",function()
g.linkTargetManager_TM:link(g.linkTargetTypeConst_TM.TARGET_TYPE_FORMATION)
end)
a:regBtnTouchEvent("Button_explain",function()
g.moduleManager.open(g.panelNameConst_TM.introductionPanel,158)
end)
a:regBtnTouchEvent("Button_filtrate",function()
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightCartFilterPanel)
end)
a:regBtnTouchEvent("Button_my",function()
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightMyCartPanel)
end)
a:regBtnTouchEvent("Image_14",function()
if a._showEnemyCart then
a._showEnemyCart=false
a.img_showEnemyCarts:setVisible(a._showEnemyCart)
a.layer_othersCarts:setVisible(not a._showEnemyCart)
a.layer_enemyCarts:setVisible(a._showEnemyCart)
for b,c in pairs(a.enemyCarts)do
c:removeFromParentAndCleanup(true)
a.enemyCarts[b]=nil
end
else
a._proxy:getEnemyCartsRequest(function(b)
a._showEnemyCart=true
a:initEnemyCarts()
end)
end
end)
a:regBtnTouchEvent("Button_warReport",function()
a._proxy:getRobReportRequest(function()
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightReportPanel)
end)
end)
a:regBtnTouchEvent("Button_startConvey",function()
local b=a._dataClass._myCart
local c=g.timeManager:getServerTime()
if a._dataClass._treasureCart and a._dataClass._treasureCart.end_time then
if a._dataClass._treasureCart.end_time>c then
local d=a._dataClass:getCartConfigDataById(a._dataClass._treasureCart.cart_tid)
a._proxy:getCartDataRequest(a._dataClass._treasureCart.id,d.cartType,nil,true)
return
end
end
a._proxy:funcTip("当前个人镖车",b)
if b.id and b.end_time>c then
local e=a._dataClass:getCartConfigDataById(b.cart_tid)
a._proxy:getCartDataRequest(b.id,e.cartType,nil,true)
return
end
a._proxy:checkTreasureCart(function(b)
if a._dataClass.ready_treasure_cart and a._dataClass.ready_treasure_cart.cart_tid then
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightTreasureCartPanel)
else
if a._dataClass._remainNum.personalFreight<1 then
g.alertSuspend:showAlert(lang("translate_3954"))
return
end
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightPersonalCartPanel)
end
end)
end)
a:regBtnTouchEvent("Button_group",function()
local b=a._dataClass._legionCart
local c=g.timeManager:getServerTime()
if b.end_time==nil or c>=b.end_time then
a._proxy:checkCartAvailableRequest(2,function(b)
a:newLegionCartCallback(b)
end)
else
a._proxy:getCartDataRequest(b.id,2)
end
end)
a:regBtnTouchEvent("Button_zhouka",function()
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightWeeklyCardPanel)
end)
end
_B(_M,"addRedPoint",6530)
_BT(_M,"addNoter",7563,"removeNoter",7066,"_cardDailyRewardChange",1657,"getName",508)
_B(_M,"hideScene",1209,"backScene",1202,"upToTop",2)
function dispose(a)
a:removeNoter()
a:removeRes()
for b,c in pairs(a.othersCarts)do
a:removeCart(false,b)
end
a.othersCarts={}
for d,e in pairs(a.enemyCarts)do
a:removeCart(false,d)
end
a.enemyCarts={}
if a.refreshTimerLab then
a.refreshTimerLab:dispose()
a.refreshTimerLab=nil
end
a._proxy:clearWidgetTable(a._widgetTable)
a._widgetTable=nil
a._dataClass:leaveScene()
super:dispose()
end
_B(_M,"onFreightStartCallback",3123,"onDeleteCart",1856)
function onCartOutOfPanel(a,b,c,d)
a._proxy:funcTip(lang("translate_3957")..d.data.id,{
b,c,d.data
})
a:removeCart(false,d.data.id)
end
function onGameSpeedChange(a)a._dataClass:enterScene()end
_BT(_M,"openSuccessPanel",3514,"newLegionCartCallback",4784,"newSpecialCartCallback",4785,"addNewRelativeCartCallback",1507)
_B(_M,"_onTimerHandler",2)
function _onMyCartTimerComplete(a)a._proxy:funcTip("个人镖车完成押镖，后端会推送奖励")end
_B(_M,"onRobEndCallback",7421,"refreshRemainNum",6944,"refreshMap",7001)
function refreshCartFilter(a)
for b,c in pairs(a.othersCarts)do
local d=c:setFilter()
if not d then
Logger.showTrace("\n隐藏镖车："..b)
else
Logger.showTrace("\n显示镖车："..b)
end
end
for e,f in pairs(a.enemyCarts)do
local g=f:setFilter()
end
end
_B(_M,"regBtnTouchEvent",6139,"loadRes",4056,"removeRes",4057)
function extendInfoHandler(a)
if a.extendInfo then
a.infoImg:runAction(CCScaleTo:create(20/FrameRate,0,1))
a.arrowBtn:runAction(CCMoveBy:create(20/FrameRate,ccp(-266,0)))
a.arrowBtn:setTouchEnabled(false)
a.arrowBtn:setScaleY(-1)
local b=function(...)
a.arrowBtn:setTouchEnabled(true)
end
UIEffectUtil:delayDoCallback(a.arrowBtn,20,b)
a.extendInfo=false
else
a.infoImg:runAction(CCScaleTo:create(20/FrameRate,1,1))
a.arrowBtn:runAction(CCMoveBy:create(20/FrameRate,ccp(266,0)))
a.arrowBtn:setTouchEnabled(false)
a.arrowBtn:setScaleY(1)
local c=function(...)
a.arrowBtn:setTouchEnabled(true)
end
UIEffectUtil:delayDoCallback(a.arrowBtn,20,c)
a.extendInfo=true
end
end
function addMyCart(a,b,c,d)
if a.myCarts[b]~=nil and not d then
return
end
local e=g.timeManager:getServerTime()
local f=0
if((c.status and c.status>1)or b==1 or b==4)and c.cart_tid~=nil then
f=(c.end_time-e)*1
if f>0 then
if b==a._dataClass.CART_PERSONAL then
c.isMine=true
c.is_same_legion=true
else
c.isMine=true
c.is_same_legion=true
end
c.cartType=b
local h=LegionCrossFreightCart:new()
h:setData(c)
h:setFather(a,a.panel_myCartPanel)
a.panel_myCartPanel:addChild(h)
a.myCarts[b]=h
if b==a._dataClass.CART_PERSONAL then
h.nameLab:setText(lang("translate_3958"))
end
local i=a._dataClass._cartDbReader:getRowById(c.cart_tid)
local j=math.min(f/i.time,1)
local k=2050*j
local l=math.max(50+2000-k,0)
local m=110+(b-1)*150
if b==a._dataClass.CART_TREASURE then
h.nameLab:setText(lang("ui_4927"))
m=150
end
Logger.showTrace(string.format("我相关的镖车位置 type=%d  (%d, %d)",b,l,m))
h:setPosition(ccp(l,m))
h:setZOrder(500-m)
local n=CCArray:create()
local o=function()
a:onCartOutOfPanel(true,b,a.myCarts[b])
end
n:addObject(CCMoveBy:create(f,ccp(k,0)))
n:addObject(CCCallFunc:create(o))
a.myCarts[b]:runAction(CCSequence:create(n))
a.myCarts[b]:setRunInfo(f,k,l,m)
a._proxy:funcTip(lang("translate_3959"),{
[lang("ui_726")]=b,c,[lang("translate_3960")]=i.time,[lang("left_time")]=g.timeUtil:getTimeString(f),[lang("translate_3961")]=j,["pos"]={l,m}
})
else
Logger.showTrace(string.format("该镖车已结束押镖 %d",c.id))
end
else
a._proxy:funcTip("创建镖车判断错误",{b,tostring(c.status),c.cart_tid})
end
end
function initOtherCarts(a,b)
for c,d in pairs(a.othersCarts)do
d:removeFromParentAndCleanup(true)
a.othersCarts[c]=nil
end
a.othersCarts={}
local e=a._dataClass._cartInMap
local f=g.timeManager:getServerTime()
local h=a._dataClass.otherMultiCartNum or 0
if b then
local i
if b==a._dataClass.CART_PERSONAL then
i=a._dataClass._myCart
elseif b==a._dataClass.CART_LEGION then
i=a._dataClass._legionCart
elseif b==a._dataClass.CART_TREASURE then
i=a._dataClass._treasureCart
else
i=a._dataClass._specialCart
end
if i and i.id then
a._proxy:funcTip("添加我的镖车",{b,i})
if b==a._dataClass.CART_PERSONAL then
table.insert(e,1,i)
else
if h<2 then
table.insert(e,i)
a._dataClass.otherMultiCartNum=a._dataClass.otherMultiCartNum+1
else
local j=e[#e-1]
e[#e-1]=i
e[#e]=j
end
end
end
end
a._proxy:funcTip("初始化别人的镖车",e)
local k={}
local l=0
a._lastOthersCartOnRail={-200,-200,-200,-500}
a._othersCartNumOnRail={0,0,0,0}
local m=math.ceil((#e-h)/3)
for n=1,3 do
a._lastOthersCartOnRail[n]=a._lastOthersCartOnRail[n]+50*(5-math.ceil(m/2))
end
Logger.showTrace("cartNumPerRail = "..m)
for o,p in ipairs(e)do
local q=(p.end_time-f)*1
if q>0 then
local r=LegionCrossFreightCart:new()
r:setData(p)
r:setFather(a,a.layer_othersCarts)
a.othersCarts[p.id]=r
l=l+1
a:initCartAction(o,r,a.layer_othersCarts,q,a._lastOthersCartOnRail,m,a._othersCartNumOnRail)
else
Logger.showTrace(string.format("该镖车已结束押镖 %d",p.id))
end
end
Logger.showTrace("\n\n可显示的他人镖车数量："..l)
a:refreshCartFilter()
if#e>0 then
else
g.alertSuspend:showAlert(lang("translate_3966"))
end
end
function initEnemyCarts(a)
for b,c in pairs(a.enemyCarts)do
c:removeFromParentAndCleanup(true)
a.enemyCarts[b]=nil
end
a.enemyCarts={}
local d=a._dataClass._enemyCarts
local e=g.timeManager:getServerTime()
local f=0
a._lastEnemyCartOnRail={-200,-200,-200,-500}
a._enemyCartNumOnRail={0,0,0,0}
local h=a._dataClass.enemyMultiCartNum or 0
local i=math.ceil((#d-h)/3)
for j=1,3 do
a._lastEnemyCartOnRail[j]=a._lastEnemyCartOnRail[j]+50*(5-math.ceil(i/2))
end
Logger.showTrace("cartNumPerRail = "..i)
for k,l in ipairs(d)do
local m=(l.end_time-e)*1
if m>0 then
local n=LegionCrossFreightCart:new()
n:setData(l)
n:setFather(a,a.layer_enemyCarts)
a.enemyCarts[l.id]=n
f=f+1
a:initCartAction(k,n,a.layer_enemyCarts,m,a._lastEnemyCartOnRail,i,a._enemyCartNumOnRail)
else
Logger.showTrace(string.format("该镖车已结束押镖 %d",l.id))
end
end
Logger.showTrace("\n\n可显示的敌对军团镖车数量："..f)
a:refreshCartFilter()
local o=CCArray:create()
o:addObject(CCDelayTime:create(0.5))
o:addObject(CCCallFunc:create(function()
a.img_showEnemyCarts:setVisible(a._showEnemyCart)
a.layer_othersCarts:setVisible(not a._showEnemyCart)
a.layer_enemyCarts:setVisible(a._showEnemyCart)
end))
a:runAction(CCSequence:create(o))
end
function initCartAction(a,b,c,d,e,f,h,i)
local j=c.data
local k=0
local l=0
local m=0
local n=a._dataClass._cartDbReader:getRowById(j.cart_tid)
if n.cartType==a._dataClass.CART_PERSONAL then
k=b%3+1
l=200
m=math.random(10,(2050-200*h)/(h)+5)
else
k=4
l=700
m=math.random(50,300)
end
Logger.showTrace("gap = "..m)
local o=math.min(e/n.time,1)
local p=f[k]
local q=p+m+l
f[k]=q
local r=2050-q
local s=RAIL[k]
local t=math.random(-20,5)
c:setPosition(ccp(q,s+t))
c:setZOrder(500-s)
d:addChild(c)
i[k]=i[k]+1
local u=CCArray:create()
local v=function()
a:onCartOutOfPanel(false,j.id,c)
end
u:addObject(CCMoveBy:create(e,ccp(r,0)))
u:addObject(CCCallFunc:create(v))
c:runAction(CCSequence:create(u))
c:setRunInfo(e,r,q,s)
a._proxy:funcTip(lang("translate_3962"),{
["id"]=j.id,["tid"]=j.cart_tid,["index"]=b,
[lang("translate_3960")]=n.time,[lang("left_time")]=g.timeUtil:getTimeString(e),[lang("translate_3961")]=o,
["pos"]={{p,q},s},["offset"]=t
})
end
_B(_M,"removeCart",7506)
_BT(_M,"next",6272) end)
_R("game/game_TM/modules_TM/legionCrossFreight/LegionCrossFreightSuccessPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
_BT(_M,"ctor",5078)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_conveyGrain_succeed_panel")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),RewardCell,100,10,1,100)
a._Label_clanDes_0=a.panel:getUIByName("Label_clanDes_0")
a._Label_clanDes_0:setText(lang("translate_4476"))
a:regBtnTouchEvent("Button_close",function()
a:close()
end,nil,g.soundConst.SOUND_UI_NORMAL_BACK)
a:refreshUI()
end
_BT(_M,"getName",438)
_B(_M,"dispose",3902,"refreshUI",1485,"regBtnTouchEvent",6139) end)
_R("game/game_TM/modules_TM/legionCrossFreight/LegionCrossFreightWeeklyCardPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
LegionCrossFreightWeeklyCardCell=_RT"legionCrossFreight.component.LegionCrossFreightWeeklyCardCell"
_BT(_M,"ctor",5905,"addNoter",1713,"removeNoter",1092)
_B(_M,"initLayout",8103,"timerChangeFunc",1052,"weekCardTimeEndCallback",1060)
function initData(a)
a.Label_con2_1:setText("+"..a._dbReader["privilege2"])
a.Label_con3_1:setText("+"..a._dbReader["privilege3"])
if a._dataClass._cardEndTime==0 then
a.btnState=1
elseif not a._dataClass._cardDailyReward then
a.btnState=2
else
a.btnState=3
end
a:setBuyGetList()
a:setDailyGetList()
a:setBtnState()
local b=g.timeManager:getServerTime()
local c=a._dataClass._cardEndTime-b
if c<1 then
a.Label_time:setText(g.timeUtil:getTimeStringLongTime(0))
return
end
a.weekCardTimerAdapter:setLessTime(c)
end
_B(_M,"setBtnState",7426,"setBuyGetList",5752,"setDailyGetList",5115,"onConfirm",2237)
_BT(_M,"getReward",6194)
function buyCallback(a)
local b=a._dbReader
local c="04"
local d=31
local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,30,e}
)
end
function _creatEventTb(a)
local b={}
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst_TM.introductionPanel,159)end
b["Button_confirm"]=function()a:onConfirm()end
return b
end
_B(_M,"createTabSound",3374)
_BT(_M,"getName",441)
_B(_M,"dispose",3901) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/HeadIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",7466,"setData",7874,"dispose",2817) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/LegionCartCarriageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
HeadIconCell=_RT"legionCrossFreight.component.HeadIconCell"
HeadIcon=_RU"headIcon.headIcon"
LEADER=1
PASSENGER=2
SIZE={50,60,70,80,100,35,90}
CELL_SIZE_REWARD=2
CELL_SIZE_HEAD_PASSENGER=2
CELL_SIZE_HEAD_LEADER=3
_BT(_M,"ctor",5792)
_B(_M,"initCellUI",8314,"refreshUI",8149,"setData",6957,"addNoter",1,"removeNoter",2,"dispose",5595,"regBtnTouchEvent",6139,"createRewardCell",4949,"createHeadIconCell",6378) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/LegionCartCarriageItem",function(...) module(...,_SU"BaseUI",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
HeadIconCell=_RT"legionCrossFreight.component.HeadIconCell"
HeadIcon=_RU"headIcon.headIcon"
LEADER=1
PASSENGER=2
SIZE={50,60,70,80,100,35,90}
CELL_SIZE_REWARD=2
CELL_SIZE_HEAD_PASSENGER=2
CELL_SIZE_HEAD_LEADER=5
_BT(_M,"ctor",6672)
_B(_M,"dataReady",814,"initUI",8378,"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",6333,"setData",6650,"refreshUI",8393,"regBtnTouchEvent",6139,"createRewardCell",5776,"createHeadIconCell",7113) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/LegionCrossFreightCart",function(...) module(...,_SU"BaseUI",_PS)
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
RES_PERSONAL="crossServer_robGrain_single"
RES_MULTI="crossServer_robGrain_multiple"
_BT(_M,"ctor",6175)
_B(_M,"dataReady",814,"initUI",7468,"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",3978,"touchCartCallback",6634)
function setData(a,b,c)
a.data=b
a.index=c
if a.data.isMine==nil then
a.data.isMine=a.data.is_mine or false
end
a.dbData=a._dataClass._cartDbReader:getRowById(a.data.cart_tid)
a.nameLab:setText(string.format("%s.S%d",a.data.name,a.data.server_id%10000))
local d=lang("translate_3939")
local e=lang("translate_3940")
if a.data.guild_name then
d=a.data.guild_name
end
if a.data.platform_name then e=a.data.platform_name end
a.lb_legion:setText(string.format("%s.S%d.%s",d,a.data.server_id%10000,e))
local f=a.dbData.cart_color[1]
a.nameLab:setColor(ccc3(f[1],f[2],f[3]))
a.lb_legion:setColor(ccc3(f[1],f[2],f[3]))
a.nameBg:setVisible(a.dbData.type==5)
a.img_legionBg:setVisible(a.dbData.type==5)
local g,h=a.dbData.cart_size[1],a.dbData.cart_size[2]
local i=""
local j=""
local k=a._dataClass:getCartConfigDataById(a.data.cart_tid)
local l=a._dataClass:getCartConfigDataById(a.data.cart_tid).type
if k.cartType<2 then
i="robGrainCart_single"
j=RES_PERSONAL..l
elseif k.cartType==4 then
i="robGrainCart_more"
j="crossServer_robGrain_treasure"
else
i="robGrainCart_more"
j=RES_MULTI..l
end
Logger.showTrace("镖车资源："..j)
local m=EffectSpineSprite:new(j,j)
local n=m:getSize()
local o=m:getContentSize()
a.touchPnl:setSize(CCSize(o.width,o.height*0.8))
a.cartPnl:addChild(m)
if a.data.cart_tid<6 then
m:setAnchorPoint(ccp(0.5,0))
m:setPosition(ccp(0,0))
else
m:setAnchorPoint(ccp(0.85,0.1))
m:setPosition(ccp(0,0))
end
m:playAnimation("LIHUI",true)
a.cartSpine=m
a:showRobArmature()
end
_B(_M,"refreshRobTime",2,"regBtnTouchEvent",6139)
function setFather(a,b,c)a.robGrainScene=b a.parent=c end
_B(_M,"setSelected",939)
_BT(_M,"setFilter",4993)
_B(_M,"hide",1691,"showProgress",7005,"showRobArmature",7759,"setRunInfo",5411,"remove",5845,"addDrag",8028) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/LegionCrossFreightCartInfo",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
cart_tid=nil
is_same_legion=nil
end_time=nil
rob_num=nil
leader={}
defender={}
passenger={
[1]={},[2]={},[3]={},[4]={}
}
keyTable={}
_B(_M,"ctor",6526,"setData",4786) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",5118)
_BT(_M,"setData",6176)
_B(_M,"dispose",2938) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/RobCartCarriageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
HeadIconCell=_RT"legionCrossFreight.component.HeadIconCell"
HeadIcon=_RU"headIcon.headIcon"
LEADER=1
PASSENGER=2
SIZE={50,60,70,80,100,35,90}
CELL_SIZE_REWARD_PASSENGER=2
CELL_SIZE_REWARD=2
CELL_SIZE_HEADICON=2
_BT(_M,"ctor",6270)
_B(_M,"initCellUI",8292)
function refreshUI(a)
if a._carriageIndex==0 then
a._isLeader=true
else
a._isLeader=false
end
a.img_bgLeader:setVisible(a._isLeader)
a.img_bgPassenger:setVisible(not a._isLeader)
a.img_num:setVisible(not a._isLeader)
a.lb_passengerNum:setVisible(not a._isLeader)
local b=a._dataClass._tempCartInfo.cart_tid
local c=a._dataClass:getCartConfigDataById(b)
local d
local e
local f
if a._isLeader then
a.img_carriage:loadTexture("gameImage/icon/"..c.icon_image..".png")
a.img_carriage:setPosition(ccp(150,156))
d=a._listViewLeaderHeadIcon
e=c.reward
f=a._listViewLeaderReward
else
a.img_carriage:loadTexture("gameImage/icon/"..c.icon_image_chexiang..".png")
a.img_carriage:setPosition(ccp(123,156))
local g=#a.data or 0
local h=a._dataClass:getPassengerNumByCarriageId(a._index)
a.lb_passengerNum:setText(string.format("%d/%d",g,h))
local i=3
for j=1,3 do
a["img_bgCarriage"..j]:setVisible(j==i)
end
d=a._listViewPassengerHeadIconTab[i]
e=c["drop_id"..a._carriageIndex]
f=a._listViewPassengerRewardTab[i]
a._proxy:funcTip("奖励数据 "..a._carriageIndex,e)
end
if d then
if not a._isLeader then
local k={}
for l=1,3 do
k[l]=a.data[l]or{}
end
d:resetData(k)
else
d:resetData(a.data)
end
end
if f then
a._proxy:funcTip("车厢奖励"..a._carriageIndex,e)
if#e==1 then
if a._rewardIcon then
a._rewardIcon:dispose()
a._rewardIcon=nil
end
a._rewardIcon=RewardCell:new(CELL_SIZE_REWARD)
a._rewardIcon:setAnchorPoint(ccp(0.5,0.5))
a.panel:getUIByName("Image_3"):addChild(a._rewardIcon)
a._rewardIcon:setPosition(ccp(-2,-141))
a._rewardIcon:setData(e[1])
f:resetData({})
else
f:resetData(e)
end
end
end
_B(_M,"setData",6738,"addNoter",1,"removeNoter",2,"dispose",7028,"createRewardCell",5877) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/TreasureCartInviteCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
HeadIcon=_RU"headIcon.headIcon"
_BT(_M,"ctor",5515)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_invite_item")
a:addChild(a.panel)
a.profileImg=a.panel:getUIByName("Image_profile")
a.nameLab=a.panel:getUIByName("Label_name")
a.lvLab=a.panel:getUIByName("Label_lv")
a.guildLab=a.panel:getUIByName("Label_clan")
a.fcLab=a.panel:getUIByName("Label_fighting")
a.btn_invite=a.panel:getUIByName("Button_invite")
a.btn_cancle=a.panel:getUIByName("Button_invite_cancel")
a.btn_invite:setVisible(not a._isInvited)
a.btn_cancle:setVisible(a._isInvited)
a:regBtnTouchEvent("Button_invite",function()
local b=function()
local b={hero=a.data,pos=a._carriageIndex}
sendNotification("notetm_legion_cross_freight_treasure_cart_invite",b)
end
a._proxy:treasureCartInvite(a.cart_id,a._carriageIndex,a.data.cross_guild_uid,b)
end)
end
_B(_M,"setData",7699,"addNoter",1,"removeNoter",2,"dispose",2712,"createWidgetTable",3513,"regBtnTouchEvent",6139) end)
_R("game/game_TM/modules_TM/legionCrossFreight/component/TreasureCartRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",5117)
_BT(_M,"setData",6609)
_B(_M,"addArrow",5604,"dispose",2938) end)
_R("game/game_TM/modules_TM/legionCrossFreight/report/RobReportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")
RES_PERSONAL="crossServer_robGrain_single"
RES_MULTI="crossServer_robGrain_multiple"
RESULT_STR={
lang("translate_4070"),
lang("translate_4071"),
lang("translate_4072"),
lang("translate_4073")
}
DEF_SUC=1
DEF_FAIL=2
ROB_SUC=3
ROB_FAIL=4
_BT(_M,"ctor",3567)
_B(_M,"initCellUI",7792,"_creatEventTb",6805,"createTabSound",3372,"setData",8193,"addNoter",1,"removeNoter",2,"dispose",3559)
_BT(_M,"initRobInfo",8370)
_B(_M,"createWidgetTable",3513) end)
_R("game/game_TM/modules_TM/legionCrossFreight/rob/TeamRobReportScene",function(...) module(...,seeall("game.game_TM.modules_TM.legionBattle.fight.report.LegionBattleReportScene"),_PS)
TeamRobReportProxy=_RT"legionCrossFreight.rob.TeamRobReportProxy"
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
_B(_M,"ctor",5824)
function initLayout(a)
super.initLayout(a)
a._img_big_rank:setVisible(false)
a._img_small_rank:setVisible(false)
a._lb_my_vip:setVisible(false)
a._lb_enemy_vip:setVisible(false)
a._panel:getUIByName("Image_v1"):setVisible(false)
a._panel:getUIByName("Image_v2"):setVisible(false)
a._panel:getUIByName("Image_juntuandi1"):setVisible(false)
a._panel:getUIByName("Image_juntuandi2"):setVisible(false)
a._panel:getUIByName("Button_back"):setVisible(false)
a._panel:getUIByName("Button_danmu"):setVisible(false)
a._panel:getUIByName("ListView_my"):setPosition(ccp(6,40))
a._panel:getUIByName("ListView_enemy"):setPosition(ccp(807,40))
g.selfAdaptationBgUtil.addSelfAdaptationBg(a._panel,"gameImage/sceneBg/yewanjunying.jpg",a._panel:getUIByName("Image_bg2"))
end
_B(_M,"removeNoter",2,"addNoter",2,"initData",1028,"updateStreakLayer",2)
_BT(_M,"showFightEndPanel",6219,"getName",509)
_B(_M,"updateUserHpInfo",8115,"upDateRound",3613,"updateUserHeadAndNum",7728,"upDateScore",7446,"jumpHandler",3655) end)
_R("game/game_TM/modules_TM/legionCrossFreight/startFreight/LegionCartPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
LegionCartCarriageCell=_RT"legionCrossFreight.component.LegionCartCarriageCell"
LegionCartCarriageItem=_RT"legionCrossFreight.component.LegionCartCarriageItem"
LegionCartDefenderItem=_RT"legionCrossFreight.component.LegionCartDefenderItem"
LegionCrossFreightCartInfo=_RT"legionCrossFreight.component.LegionCrossFreightCartInfo"
ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"
CART_LEGION=2
CART_SPECIAL=3
_BT(_M,"ctor",7744)
_B(_M,"dataReady",814,"initUI",8416,"startFreightRequest",7564)
function addNoter(a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,a.refreshUI,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,a.changeDefenderCallback,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,a.changePassengerCallback,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,a.removeInviteCallback,a)
g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_NO_PERMISSION,function(b)
if a._type~=a._dataClass.CART_LEGION then return end
g.alertManager:showAlert(lang("translate_3979"),function(...)
local b=a._type
local c=a._tempInfo.id
a._proxy:clearCartInfo(b,c,function()
a:close()
end)
end,lang("friend_18"),function(...)
a._dataClass._curTempNewCartType=0
a._dataClass:clearTempNewCartInfo(a._type)
a:close()
end,lang("ui_2568"),lang("friend_20"))
end)
end
function removeNoter(a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,a)
g.network:removePushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_NO_PERMISSION)
end
_BT(_M,"getName",436)
_B(_M,"dispose",6385)
function refreshQualityCallback(a)
local b=a._dataClass._configDbReader:getRowById(1).team_free_refresh
local c=a._dataClass._configDbReader:getRowById(1).team_item_refresh[1]
if a._dataClass._refreshNum[a._type]>=b then
local d=g.mainData_TM.bagData:getNumByTempId(c[2])
if a._refreshCost>d then
print('yxw -- print costData[2]',c[2]);
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
return
else
a._proxy:refreshCartQualityRequest(a._type)
end
end
end
_B(_M,"changeDefenderCallback",5869,"changePassengerCallback",5870,"removeInviteCallback",7894)
_BT(_M,"refreshUI",8287)
_B(_M,"createWidgetTable",3512,"regBtnTouchEvent",6139) end)
_R("game/game_TM/modules_TM/legionCrossFreight/startFreight/PersonalCartPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
RewardCell=_RT"legionCrossFreight.component.RewardCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesFreeCombineUI=_RT".uiModule.ResourcesFreeCombineUI"
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData_TM.legionCrossFreightData
a._tempWidgetTable={}
a._qualityImgTable={}
a._curQuality=1
a._refreshCost=0
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_selectCart_panel")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:getUIByName("Image_bg"):setTouchEnabled(true)
a.img_cart=a.panel:getUIByName("Image_grain")
a.lb_quality=a.panel:getUIByName("Label_quality")
for b=1,5 do
a._qualityImgTable[b]=a.panel:getUIByName("Image_qualityBg_"..b)
end
a.lb_refresh=a.panel:getUIByName("Label_refreshNum")
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.lb_refreshCost=a.panel:getUIByName("Label_refreshCost")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),RewardCell,100,10,1,100)
a.lb_time=a.panel:getUIByName("Label_time")
a._img_cost=a.panel:getUIByName("Image_refreshGold")
a._img_cost:loadTexture("jsonUI/publicSource/icon/public_icon_copper.png")
a.Panel_iconPos=a.panel:getUIByName("Panel_iconPos")
a.Label_treasureCost=a.panel:getUIByName("Label_treasureCost")
a.Label_treasureMy=a.panel:getUIByName("Label_treasureMy")
a._configDb=a._dataClass._configDbReader:getRowById(1)
local c=a._configDb.treasureGrain_item[1]
a._icon=g.priceIconFactory_TM:createIconByTable(c,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._icon:setBgVisible(false)
a.Panel_iconPos:addChild(a._icon)
a:regBtnTouchEvent("Button_refresh",function()
a:refreshQualityCallback()
end)
a:regBtnTouchEvent("Button_start",function()
a:startFreightRequest()
end)
a:regBtnTouchEvent("Button_call",function()
if c[3]>a.curNum then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=c[2]})
return
end
local b=a._dataClass._newCartQuality[1]
if b<5 then
g.alertSuspend:showAlert(lang("translate_4359"))
return
end
local d=function()
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightTreasureCartPanel)
g.alertSuspend:showAlert(lang("translate_4360"))
a:close()
end
a._proxy:callTreasureCart(d)
end)
a:refreshUI()
a:_numChange()
end
_B(_M,"startFreightRequest",6507)
_BT(_M,"_numChange",6802,"addNoter",3462,"removeNoter",2383,"getName",437)
_B(_M,"dispose",3042)
function refreshQualityCallback(a)
local b=a._dataClass._newCartQuality[1]
if b==a._dataClass.MAX_QUALITY then
g.alertSuspend:showAlert(lang("translate_4016"))
return
end
local c=a._dataClass._configDbReader:getRowById(1).self_free_refresh
if a._dataClass._refreshNum[a._dataClass.CART_PERSONAL]>=c then
Logger.showTrace("无免费次数")
if a._refreshCost>g.mainData_TM.userdata:getCopper()then
g.alertSuspend:showAlert(lang("translate_2797"))
return
end
if a._proxy._showBuyTip then
a._proxy:refreshCartQualityRequest(1)
else
a._proxy:refreshCartQualityRequest(1)
end
else
Logger.showTrace("有免费次数")
a._proxy:refreshCartQualityRequest(1)
end
end
function refreshUI(a)
if a._dataClass.ready_treasure_cart and a._dataClass.ready_treasure_cart.cart_tid then
g.moduleManager.open(g.panelNameConst_TM.legionCrossFreightTreasureCartPanel)
a:close()
return
end
local b=a._dataClass._newCartQuality[1]
local c=a._dataClass:getCartConfigDataByType(1)[b]
local d="gameImage/icon/"..c.icon_image..".png"
Logger.showTrace("镖车形象："..d)
a.img_cart:loadTexture(d)
for e=1,5 do
a._qualityImgTable[e]:setVisible(e==b)
a._qualityImgTable[e]:loadTexture("jsonUI/uiSource/crossServer_robGrain/"..c.quality_image..".png")
end
a.lb_quality:setText(c.cart_quality)
a._listView:resetData(c.reward)
local f=g.timeUtil:getTimeString(c.time)
a.lb_time:setText(f)
a.panel:getUIByName("Label_time_1"):setText(f)
local h=a._dataClass._configDbReader:getRowById(1).self_free_refresh
local i=a._dataClass._refreshNum[a._dataClass.CART_PERSONAL]
Logger.showTrace(string.format("刷新次数/免费次数：%d/%d",i,h))
a._proxy:funcTip("已刷新次数",a._dataClass._refreshNum)
local j=a._dataClass._configDbReader:getRowById(1).self_gold_refresh[1]
a._refreshCost=j[3]
a.lb_refresh:setVisible(h>i)
a.panel_refreshCost:setVisible(not(h>i))
a.lb_refreshCost:setText(g.util.dealNumToWanStr(a._refreshCost))
a.lb_refresh:setText(string.format(lang("translate_3981"),h-i))
end
_B(_M,"createWidgetTable",3512,"regBtnTouchEvent",6139) end)
_R("game/game_TM/modules_TM/legionCrossFreight/startFreight/TreasureCartInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TreasureCartInviteCell=_RT"legionCrossFreight.component.TreasureCartInviteCell"
_BT(_M,"ctor",5874)
_B(_M,"dataReady",814,"initUI",6415,"createInviteCell",5742)
function addNoter(a)
regNotification("notetm_legion_cross_freight_treasure_cart_invite",a.close,a)
end
_B(_M,"removeNoter",216)
_BT(_M,"getName",439)
_B(_M,"dispose",4335,"refreshUI",1901) end)
_R("game/game_TM/modules_TM/legionCrossFreight/startFreight/TreasureCartPanel",function(...) module(...,_SU"BasePanel",_PS)
HeadIcon=_RU"headIcon.headIcon"
TreasureCartHeadIconItem=_RT"legionCrossFreight.component.TreasureCartHeadIconItem"
LegionCrossFreightProxy=_RT"legionCrossFreight.LegionCrossFreightProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TreasureCartRewardCell=_RT"legionCrossFreight.component.TreasureCartRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"
_B(_M,"dispose",6498)
function addNoter(a)
regNotification("notetm_legion_cross_freight_treasure_cart_invite",a.refreshHeroUI,a)
end
_B(_M,"removeNoter",216)
_BT(_M,"ctor",6508)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_treasure_tm")
a:addWidget(a.panel)
a.Image_grain=a.panel:getUIByName("Image_grain")
a.Panel_chetou=a.panel:getUIByName("Panel_chetou")
a.Panel_chexiang1=a.panel:getUIByName("Panel_chexiang1")
a.Panel_chexiang2=a.panel:getUIByName("Panel_chexiang2")
a.Panel_chexiang3=a.panel:getUIByName("Panel_chexiang3")
a.Panel_chexiang4=a.panel:getUIByName("Panel_chexiang4")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_refreshCost=a.panel:getUIByName("Label_refreshCost")
a.Image_choose=a.panel:getUIByName("Image_choose")
a.Image_chooseBg=a.panel:getUIByName("Image_chooseBg")
a.Image_refreshGold=a.panel:getUIByName("Image_refreshGold")
a.Button_close=a.panel:getUIByName("Button_close")
a.Button_open=a.panel:getUIByName("Button_open")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),TreasureCartRewardCell,60,15,1,60)
a.freightTimerAdapter=LessTimeLabelAdapter:new()
a.freightTimerAdapter:regInfo(a.Label_time,nil,nil,freightTimeEndCallback,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setCostType(a.costType)
a:setChooseBgState(false)
a:setOutSideClose(true)
a._resourcesUI=ResourcesFreeCombineUI:new()
a.panel:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,19158}},nil,false)
end
_BT(_M,"initData",8019)
function onDepart(a,b)a.isStart=true a:close()end
_B(_M,"refreshHeroUI",5129,"setReward",5968,"mergeTable",6322,"createHeadIcon",5867,"freightTimeEndCallback",2011,"_creatEventTb",7232,"createTabSound",6425,"setChooseBgState",3948)
function setCostType(a,b)
a:setChooseBgState(false)
a.costdata=a._configDb.refresh_reward[b]
a.Label_refreshCost:setText(g.util.dealNumToWanStr(a.costdata[3]))
if b==2 then
a.Image_refreshGold:loadTexture(g.resPathConst.UiSource.."crossServer_robGrain/crossServer_robGrain_icon16.png")
else
a.Image_refreshGold:loadTexture(g.resPathConst.PublicSourceIcon.."public_icon_copper.png")
end
if a.costType==b then return end
a.costType=b
g.mainData_TM.configData:setConfig("legionCrossFreightRefreshCostType",a.costType)
end
_B(_M,"departTreasureCart",3833,"close",5044)
function refreshReward(a)
local b=function()
a:setReward()
if a.costdata[1]~=4 then
g.spendManager_TM:spendByInfo(g.priceTypeConst.COPPER,a.costdata[3])
end
end
if a.costdata[1]==4 then
local c=g.mainData_TM.bagData:getNumByTempId(a.costdata[2])
if c<a.costdata[3]then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
else
a._proxy:refreshTreasureCartReward(a.costType,b)
end
else
if a.costdata[3]>g.mainData_TM.userdata:getCopper()then
g.alertSuspend:showAlert(lang("pet_11"))
return
end
if not a._proxy.notShowRefreshRewardTip then
a._proxy:refreshTreasureCartReward(a.costType,b)
else
a._proxy:refreshTreasureCartReward(a.costType,b)
end
end
end
_BT(_M,"getName",440) end)
