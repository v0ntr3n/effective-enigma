local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/legionCrossFreight/LegionCrossFreightBuyPanel",
function(...)module(...,_SU"BasePanel",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"RewardCell=
_RM"legionCrossFreight.component.RewardCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function ctor(a,b,c)
super.ctor(a)a._proxy=a.LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a.
_listView=nil a._rechargeConfig=g.databaseManager.legionCrossFreightRechargeReader:getRowById(1)a._proxy:checkDataAvialable(
function()a:dataReady()end)end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_buy"
)a:addWidget(a.panel)a:setOutSideClose(true)a.lb_remainCartNum=a.panel:getUIByName("Label_carNum")a.lb_remainBuyNum=a.panel:
getUIByName("Label_limitNum")a.btn_buy=a.panel:getUIByName("Button_price")a.btn_soldOut=a.panel:getUIByName("Button_cancel")a
.lb_price=a.panel:getUIByName("Label_price")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_reward"),a.RewardCell,100,10,3,100)a:regBtnTouchEvent("Button_price",function()local b=a._dataClass.
_rechargeNum local c=a._rechargeConfig.limitisnum if c<=b then g.alertSuspend:showAlert(lang("translate_3457"))return end a.
btn_buy:setTouchEnabled(false)local d=CCArray:create()d:addObject(CCDelayTime:create(1.5))d:addObject(CCCallFunc:create(
function()a.btn_buy:setTouchEnabled(true)end))local e=CCRepeatForever:create(CCSequence:create(d))a.btn_buy:runAction(e)a:
buyCallback()end)a:refreshUI()end function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_SHOP,a.
refreshUI,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_SHOP,a)end function
getName(a)return g.panelNameConst.legionCrossFreightBuyPanel end _B(_M,"dispose",3042)function buyCallback(a)local b=a.
_rechargeConfig local c="04"local d=18 local e=b[g.SDKUtil.getPL()]local f=g.databaseManager.payReader:getRowById(e)local h=g
.mainData.bagData:getNumByTempId(f.moneytransferticket)a._proxy:funcTip(string.format("id=%d 的代金券数量：%d",e,h))if
h>0 then return a._proxy:useVoucherRequest(b.reward)end g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.
currency_name,f.des,{d,b.id,e})end function refreshUI(a)local b=a._rechargeConfig.displayprice local c=a._dataClass.
_remainNum.specialFreight a.lb_remainCartNum:setText(c)a._listView:resetData(a._rechargeConfig.reward)local d=a._dataClass.
_rechargeNum local e=a._rechargeConfig.limitisnum local f=e-d a.lb_remainBuyNum:setText(string.format("%d/%d",f,e))a.btn_buy:
setVisible(f>0)a.btn_soldOut:setVisible(not(f>0))a.lb_price:setText(string.format(lang("translate_3118"),a._rechargeConfig.
displayprice))end _B(_M,"regBtnTouchEvent",6139)end)_R("game/modules/legionCrossFreight/LegionCrossFreightCartFilterPanel",
function(...)module(...,_SU"BasePanel",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"CartFilterCell=_RM"legionCrossFreight.component.CartFilterCell"
function ctor(a,b,c)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a.
_tempWidgetTable={}a._isShowAll=false a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_crossServer_robGrain_choose")a:addWidget(a.panel)a:setOutSideClose(true)a.panel:getUIByName("Panel_13"):setVisible(false)
g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x4f,0x20,0x00))a._listView=ListViewWithBaseCellAdapter:new()a.
_listView:regUI(a.panel:getUIByName("ListView_show"),CartFilterCell,50,14,2,274,96)a.img_choose=a.panel:getUIByName(
"Image_choose")a:regBtnTouchEvent("Button_confirm",function()a._dataClass:saveCartFilter()sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_FILTER)a:close()end,nil,g.soundConst.SOUND_UI_NORMAL_BACK)a:regBtnTouchEvent("Button_all",function(
)a._isShowAll=not a._isShowAll a.img_choose:setVisible(a._isShowAll)local b=a._isShowAll for c,d in ipairs(a.listData)do
local e=a._dataClass._cartDbReader:getRowById(d)if e.cartType~=3 then a._dataClass:setCartFilterByTid(d,b)end end a._listView
:resetData(a.listData)end,nil,g.soundConst.SOUND_UI_NORMAL_BACK)a:refreshUI()end function addNoter(a)regNotification(g.
noteConst.NOTE_LEGION_CROSS_FREIGHT_FILTER_CHOOSE_CHECK,a.changeChooseCallback,a)end function removeNoter(a
)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_FILTER_CHOOSE_CHECK,a)end function getName(a)return g.
panelNameConst.legionCrossFreightCartFilterPanel end _B(_M,"dispose",3902)function changeChooseCallback(a,b)if a._isShowAll==
true and(not temp)then a._isShowAll=false elseif a._isShowAll==false then local c=true for d,e in ipairs(a._dataClass.
_cartFilter)do if c~=e then c=false break end end a._isShowAll=c end a.img_choose:setVisible(a._isShowAll)end function
refreshUI(a)a._dataClass:regetCartFilter()local b=true for c,d in ipairs(a._dataClass._cartFilter)do if b~=d then b=false
break end end a._isShowAll=b a.img_choose:setVisible(a._isShowAll)local e=a._dataClass._cartDbReader:getAllIds()a.listData={}
for f,g in ipairs(e)do local h=a._dataClass._cartDbReader:getRowById(g)if h.cartType~=3 then table.insert(a.listData,g)end
end a._listView:resetData(a.listData)end _B(_M,"regBtnTouchEvent",6139)end)_R(
"game/modules/legionCrossFreight/LegionCrossFreightChooseCartPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=
LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a._cartId=c a._proxy:
funcTip(lang("translate_3935"),{[lang("translate_3936")]=c[1],[lang("translate_3937")]=c[2]})a._proxy:checkDataAvialable(
function()a:dataReady()end)end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_crossServer_robGrain_chooseGrain")a:addWidget(a.panel)a:regBtnTouchEvent("Button_choose1",function()a._proxy:
getCartDataRequest(a._cartId[1],function()Logger.showTrace("查看参与的特快镖车")g.moduleManager.open(g.
panelNameConst.legionCrossFreightCartDetailPanel)a:close()end)end)a:regBtnTouchEvent("Button_choose2",function()a._proxy:
getCartDataRequest(a._cartId[2],function()Logger.showTrace("查看发起的特快镖车")g.moduleManager.open(g.
panelNameConst.legionCrossFreightCartDetailPanel)a:close()end)end)end _B(_M,"addNoter",2,"removeNoter",2)function getName(a)
return g.panelNameConst.legionCrossFreightChooseCartPanel end _B(_M,"dispose",3042,"regBtnTouchEvent",6139)end)_R(
"game/modules/legionCrossFreight/LegionCrossFreightInvitePanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"InviteCell=_RM"legionCrossFreight.component.InviteCell"function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy
=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a._inviteType=c.inviteType
a._carriageIndex=c.carriageIndex a:dataReady()end _B(_M,"dataReady",814,"initUI",6415)function createInviteCell(a)local b=a.
_inviteType local c=a._listView:getCellByCellTypeFromPool("InviteCell")if c~=nil then return c end local d={}d.inviteType=b d
.carriageIndex=a._carriageIndex c=InviteCell:new(d)c:setCellType("InviteCell")return c end function addNoter(a
)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,a.close,a)regNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,a.close,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_ROB,a.close
,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,a)removeNotification(g.
noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_ROB,a)
end function getName(a)return g.panelNameConst.legionCrossFreightInvitePanel end _B(_M,"dispose",4335)function refreshUI(a)
local b=a._dataClass._inviteList or{}a._listView:resetData(b)a._proxy:funcTip("邀请  类型= "..a._inviteType,b)end end)_R(
"game/modules/legionCrossFreight/LegionCrossFreightProxy",function(...)module(...,_SC"BaseProxy",_PS)FightProxy=require
"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"TeamRobReportProxy=_RM(
"legionCrossFreight.rob.TeamRobReportProxy"):ins()ChatProxy=_RM("chat.ChatProxy"):ins()HeroFormationInfo=_RS
"heroOther.HeroFormationInfo"FormationProxy=_RM("formation.FormationProxy"):ins()isAutoProgress=false inviteCartId=0
inviteCartTid=0 robCartId=-1 robCartRobTime=1 _B(_M,"ins",951,"ctor",3289)function essentialData(a)return{a._dataClass}end
_B(_M,"_moduleRequestMethodName",312,"getInfo",5327)function clearCartInfo(a,b,c,d)local e={b,c}a:funcTip(
"清理目标镖车数据",e)g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_CLEAR_CART_INFO,function(c,e)if c=="ok"then
a._dataClass._curTempNewCartType=0 a._dataClass:clearTempNewCartInfo(b)if d then d()end end end,e)end function
refreshRandomCartRequest(a,b,c)local d=1 if b then d=2 end local e={d}local f=function(d)if type(d)=="table"and(d.ret=="ok"or(d.ret==nil and type(d.data)=="table"))then local e=27 a.
_dataClass._cartInMap={}local dd=type(d.data)=="table"and d.data or{}for f,h in ipairs(dd.self_cart or{})do if#a._dataClass._cartInMap>=e then break end table.insert(a.
_dataClass._cartInMap,h)end table.sort(a._dataClass._cartInMap,function(a,b)return(tonumber(a and a.end_time)or 0)>(tonumber(
b and b.end_time)or 0)end)local i={}for j,k in ipairs(dd.group_cart or{})do table.insert(i,k)end for l,m in ipairs(dd.
fast_cart or{})do table.insert(i,m)end for n,o in ipairs(dd.treasure_cart or{})do table.insert(i,o)end table.sort(i,function(a,b)
return(tonumber(a and a.end_time)or 0)>(tonumber(b and b.end_time)or 0)end)for p,q in ipairs(i)do if#a._dataClass._cartInMap
>=e then break end table.insert(a._dataClass._cartInMap,q)end a._dataClass._lastRefreshTime=dd.last_refresh_time or 0 a.
_dataClass._refreshMapNum=a._dataClass._refreshMapNum+1 a._dataClass.otherMultiCartNum=#(dd.group_cart or{})+#(dd.fast_cart or{})+#(
dd.treasure_cart or{})if c then c()end else a:funcTip("刷新地图错误",d)local r={}r.close=lang"translate_3373"r[
"over refresh num"]=lang"translate_3982"r["in cd"]=lang"translate_3953"r["not in guild"]=lang"translate_3924"local retKey=type(d)=="table"and d.ret or nil local msg=retKey and(r[retKey]or retKey)or nil if type(msg)=="string"and msg~=""then g.alertSuspend:
showAlert(msg)end if b==false and c then c()end end end g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_REFRESH_ALL_CART,f,e)end function getEnemyCartsRequest(a,b)local c if(not g.mainData.cleanBattleData:
isFunctionOpen())or not g.mainData.cleanBattleData:isMatch()then g.alertSuspend:showAlert(lang"translate_4079")return else c=
g.mainData.cleanBattleData:getCleanInfo().matchGuildId end local d={c}local e=function(c)if type(c)=="table"and(c.ret=="ok"or(c.ret==nil and type(c.data)=="table"))then a._dataClass.
_enemyCarts={}local cd=type(c.data)=="table"and c.data or{}for d,e in ipairs(cd.self_cart or{})do table.insert(a._dataClass._enemyCarts,e)end for f,h in ipairs(cd.
group_cart or{})do table.insert(a._dataClass._enemyCarts,h)end for i,j in ipairs(cd.fast_cart or{})do table.insert(a._dataClass.
_enemyCarts,j)end table.sort(a._dataClass._enemyCarts,function(a,b)return(tonumber(a and a.end_time)or 0)>(tonumber(b and b.
end_time)or 0)end)a._dataClass.enemyMultiCartNum=#(cd.group_cart or{})+#(cd.fast_cart or{})if b then b()end else local k=type(c)=="table"and c.ret or nil
local l={}l.close=lang"translate_3373"l["cart empty"]=lang"translate_4080"a:funcTip("获取敌对军团镖车错误 "..tostring(k))local msg=k and(l[k]or k)or nil if type(msg)=="string"and msg~=""then g.
alertSuspend:showAlert(msg)end end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_GET_ENEMY_CART,e,d)end function
getCartDataRequest(a,b,c,d,e)local f={b,c}local h=function(c)if c and type(c)=="table"then c.isMine=e or false local f=a.
_dataClass:saveTempCartInfo(c)if f then if d then d(c)end g.moduleManager.open(g.panelNameConst.
legionCrossFreightCartDetailPanel)end else if c=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")elseif c==
"cart id not found"then g.alertSuspend:showAlert(lang"translate_4081")sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)elseif c=="cart arrive"then g.alertSuspend:showAlert(lang"translate_3920"
)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)elseif c=="cart can not be rob"then g.alertSuspend:
showAlert(lang"translate_4082")sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)elseif c==
"cart can be get info"then g.alertSuspend:showAlert(lang"translate_4082")sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b)else g.alertSuspend:showAlert(lang"translate_3986"..c)end end end g.network:sendMsg(g
.netConst.CS_LEGIONCROSS_FREIGHT_GET_CART_DATA,h,f)end function checkCartAvailableRequest(a,b,c)local d={b}local e={}local f=
function(d)if d.ret=="ok"then if c then c(d.data)end else a:funcTip("检查镖车操作权限有误",d)if d.ret=="close"then
g.alertSuspend:showAlert(lang"translate_3373")elseif d.ret=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")
elseif d.ret=="not have depart auth"then g.alertSuspend:showAlert(lang"translate_3987")elseif d.ret=="over group trans limit"
then g.alertSuspend:showAlert(lang"translate_3988")a._dataClass._remainNum.legionFreight=0 sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)elseif d.ret=="over group fast trans limit"then g.alertSuspend:showAlert(
lang"translate_3989")a._dataClass._remainNum.legionSpecialFreight=0 sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)elseif d.ret=="other user operating"then g.alertSuspend:showAlert(lang
"translate_3990")elseif d.ret=="cart running"or d.ret=="fast cart running"then g.alertSuspend:showAlert(lang"translate_3991")
local e=d.data if b==a._dataClass.CARTL_LEGION then a._legionCart=e if d.remainNum and d.remainNum>=0 then a._dataClass.
_remainNum.legionFreight=d.remainNum end else a._specialCart=e if d.remainNum and d.remainNum>=0 then a._dataClass._remainNum
.legionSpecialFreight=d.remainNum end end sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_MYCART,{type=b,data=
e})a:getCartDataRequest(e.id,b)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)elseif d.ret==
"cart_tid not match"then g.alertSuspend:showAlert(lang"translate_3992")else g.alertSuspend:showAlert(lang"translate_3993"..d.
ret)end end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_CHECK_CART_AVAILABLE,f,d)end function
getInviteListRequest(a,b,c,d,e)local f=4-b local h=(d-1)/5+1 local i={f,c,h,e}local j=function(f,h)if f.ret=="ok"then a.
_dataClass._inviteList=f.data a.inviteCartId=c a.inviteCartTid=d g.moduleManager.open(g.panelNameConst.
legionCrossFreightInvitePanel,{id=c,inviteType=b,carriageIndex=e})else if f.ret=="not in guild"then g.alertSuspend:showAlert(
lang"translate_3924")end end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_GETINVITELIST,j,i)end function
inviteRequest(a,b,c,d,e)local f=4-c local h={a.inviteCartId,f,d,b.cross_guild_uid}local i={}i.inviteType=c i.carriageIndex=d
i.playerData=b a:funcTip("邀请参数",h)a:funcTip("邀请数据inviteInfo",i)local j=function(b)if c~=3 and b.ret=="ok"then
a:funcTip("邀请成功",i)if c==a._dataClass.INVITE_DEF then sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,i)elseif c==a._dataClass.INVITE_PASSENGER then sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,i)end if e then e()end elseif c==a._dataClass.INVITE_ROB and b.ret=="ok"then a:
funcTip("邀请成功",i)i.playerData.hero_formation=b.data.hero_formation sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_ROB,i)if e then e()end else local d=b.ret local f=""if d=="close"then f=lang"translate_3373"
elseif d=="invite user guild error"then f=lang"translate_3994"elseif d=="passenger pos error"then f=lang"translate_3995"
elseif d=="passenger out of limit"then f=lang"translate_3996"elseif d=="invite out of num"and c==2 then f=lang
"translate_3997"elseif d=="already in passenger"then f=lang"translate_3998"elseif d=="in other passenger"then f=lang
"translate_3999"elseif d=="invite out of num"and c==1 then f=lang"translate_4000"elseif d=="already in defender"and c==1 then
f=lang"translate_4001"elseif d=="in other defender"and c==1 then f=lang"translate_4002"elseif d=="have been invited"then f=
lang"translate_4003"elseif d=="invite num max"then f=lang"translate_4004"elseif d=="invite error"then f=lang"translate_4005"
elseif d=="not in guild"then f=lang"translate_3924"elseif d=="can not op this cart"then f=lang"translate_4006"end g.
alertSuspend:showAlert(lang"translate_4007"..f)end end if c==3 then local k={a.inviteCartId,b.cross_guild_uid}g.network:
sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_INVITE_ROB,j,k)else if a.inviteCartTid<11 then g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_INVITE_LEGION,j,h)else g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_INVITE_SPECIAL,j,h)end end
end function removeRequest(a,b,c,d,e)local f=4-c local h={a.inviteCartId,f,d,b.cross_guild_uid}local i={}i.inviteType=c i.
carriageIndex=d i.playerData=b a:funcTip("取消邀请参数",h)a:funcTip("取消邀请数据",i)local j=function(f)if f==
"ok"then a._dataClass:removeInvite(b,c,d)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,i)if e then e()
end else local h=f if h=="close"then g.alertSuspend:showAlert(lang"translate_3373")elseif h=="not have user"then g.
alertSuspend:showAlert(lang"translate_4008")elseif h=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")elseif
h=="can not op this cart"then g.alertSuspend:showAlert(lang"translate_4006")else g.alertSuspend:showAlert(lang
"translate_4009"..f)end end end if c==3 then local k={a.inviteCartId,b.cross_guild_uid}g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_REMOVE_ROB,j,k)else if a.inviteCartTid<11 then g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_REMOVE_LEGION,j,h)else g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_REMOVE_SPECIAL,j,h)end end
end function getFormationRequest(a,b,c,d,e,f)local h={b,c,d,e,f}a:funcTip(lang"translate_4010",{[lang"translate_4011"]=b,[
lang"translate_4012"]=c,[lang"translate_3963"]=d,[lang"translate_4013"]=e,[lang"translate_4014"]=f})local i=function(a,b)if a
.ret=="ok"then local c=HeroFormationInfo:new()c:init(a.data)FormationProxy:ins().heroFormationInfo=c g.moduleManager.open(g.
sceneNameConst.formationSceneOther,{ban_touch_all=true},true)else g.alertSuspend:showAlert(lang"translate_4015"..a.ret)end
end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_GET_FORMATION,i,h)end function refreshCartQualityRequest(a,b,c)local
d={b}local e=function(c)if c.ret=="ok"then a._dataClass:refreshCartQuality(b,c.data.quality,false)sendNotification(g.
noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,b)else a:funcTip("刷新品质有误",c)if c.ret=="close"then g.
alertSuspend:showAlert(lang"translate_3373")elseif c.ret=="max quality"then g.alertSuspend:showAlert(lang"translate_4016")a.
_dataClass:refreshCartQuality(b,a._dataClass.MAX_QUALITY,true)sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,b)elseif c.ret=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")
elseif c.ret=="treasure cart"then a._dataClass.ready_treasure_cart=c.data a._dataClass._remainNum.treasure_group_trans_num=a.
_dataClass._remainNum.treasure_group_trans_num-1 local d=a._dataClass._remainNum.personalFreight a._dataClass._remainNum.
personalFreight=d-1 a._dataClass:refreshCartQuality(b,1,false)sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)g.alertSuspend:showAlert(lang"ui_4927")sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,b)elseif c.ret=="have treasure cart"then g.moduleManager.open(g.panelNameConst.
legionCrossFreightTreasureCartPanel)elseif c.ret=="cart limit"then g.alertSuspend:showAlert(lang"translate_4361")else g.
alertSuspend:showAlert(lang"translate_4017"..c.ret)end end end g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_REFRESH_CART_QUALITY,e,d)end function startFreightRequest(a,b,c,d)local e={}local f if b==1 then f=g.
netConst.CS_LEGIONCROSS_FREIGHT_START_FREIGHT_PERSONAL else e={c,b}f=g.netConst.CS_LEGIONCROSS_FREIGHT_START_FREIGHT_MULTI
end local h=function(e)if e.ret=="ok"then e.data.isMine=true e.data.is_same_legion=true a._dataClass:startFreight(b,e.data
)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT_REFRESH,{b,e.data}
)if d then d()end else if b~=1 then a:clearCartInfo(b,c)end if e.ret=="have running cart"then g.alertSuspend:showAlert(lang
"translate_4018")elseif e.ret=="cart running"then if b==a._dataClass.CART_SPECIAL then g.alertSuspend:showAlert(lang
"translate_4019")if e.remainNum and e.remainNum>=0 then a._dataClass._remainNum.legionSpecialFreight=e.remainNum
sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)end end elseif e.ret=="over self trans limit "
then g.alertSuspend:showAlert(lang"translate_4020")elseif e.ret=="over group trans limit"then g.alertSuspend:showAlert(lang
"translate_4021")elseif e.ret=="over fast trans limit"then g.alertSuspend:showAlert(lang"translate_4022")elseif e.ret==
"over group fast trans limit"then g.alertSuspend:showAlert(lang"translate_4023")a._dataClass._remainNum.legionSpecialFreight=
0 sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)elseif e.ret=="not have depart auth"then g.
alertSuspend:showAlert(lang"translate_4024")elseif e.ret=="not in guild"then g.alertSuspend:showAlert(lang"translate_3578")
elseif e.ret=="cart leader not match"then g.alertSuspend:showAlert(lang"translate_4025")elseif e.ret=="defender num not max"
then g.alertSuspend:showAlert(lang"translate_4026")elseif e.ret=="cart_tid not match"then g.alertSuspend:showAlert(lang
"translate_4027")else g.alertSuspend:showAlert(lang"translate_4028"..e.ret)end end end g.network:sendMsg(f,h,e)end function
callTreasureCart(a,b)local c=function(c)if c.ret=="ok"then a._dataClass.ready_treasure_cart=c.data a._dataClass._remainNum.
treasure_group_trans_num=a._dataClass._remainNum.treasure_group_trans_num-1 local d=a._dataClass._remainNum.personalFreight a
._dataClass._remainNum.personalFreight=d-1 sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)if
b then b()end elseif c.ret=="cart limit"then g.alertSuspend:showAlert(lang"translate_4362")end end g.network:sendMsg(g.
netConst.CS_LEGIONCROSS_FREIGHT_CALLTREASURECART,c)end function refreshTreasureCartReward(a,b,c)local d=function(b)if b.ret==
"ok"then a._dataClass.ready_treasure_cart.reward_refresh_id=b.data.reward_refresh_id if c then c()end elseif b.ret==
"cart error"then g.alertSuspend:showAlert(lang"translate_4363")elseif b.ret=="close"then g.alertSuspend:showAlert(lang
"translate_925")elseif b.ret=="not enough"then g.alertSuspend:showAlert(lang"translate_4364")end end g.network:sendMsg(g.
netConst.CS_LEGIONCROSS_FREIGHT_REFRESHTREASURECARTREWARD,d,{a._dataClass.ready_treasure_cart.cart_id,a._dataClass.
_myCrossGuildUid,b})end function checkTreasureCart(a,b)local c=function(c)if c.ret=="treasure cart created"then a._dataClass.
ready_treasure_cart=c.data if b then b()end elseif c.ret=="close"then g.alertSuspend:showAlert(lang"translate_925")elseif c.
ret=="treasure cart running"then g.alertSuspend:showAlert(lang"translate_4365")elseif c.ret=="no treasure cart"then a.
_dataClass.ready_treasure_cart=nil if b then b()end end end g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_CHECKTREASURECART,c)end function getTreasureCartInviteList(a,b,c,d)local e=function(a)if a.ret=="ok"
then if d then d(a.data)end elseif a.ret=="close"then g.alertSuspend:showAlert(lang"translate_925")elseif a.ret=="pos error"
then g.alertSuspend:showAlert(lang"translate_4366")elseif a.ret=="not in guild"then g.alertSuspend:showAlert(lang
"translate_4367")elseif a.ret=="treasure cart running"then g.alertSuspend:showAlert(lang"translate_4365")elseif a.ret==
"cart departed"then g.alertSuspend:showAlert(lang"translate_4368")end end g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_GETTREASURECARTINVITELIST,e,{b,c})end function treasureCartInvite(a,b,c,d,e)local f=function(a)if a.
ret=="ok"then if e then e()end elseif a.ret=="close"then g.alertSuspend:showAlert(lang"translate_925")elseif a.ret==
"invite user guild error"then g.alertSuspend:showAlert(lang"translate_4369")elseif a.ret=="not in guild"then g.alertSuspend:
showAlert(lang"translate_4367")elseif a.ret=="passenger pos error"then g.alertSuspend:showAlert(lang"translate_3995")elseif a
.ret=="passenger out of limit"then elseif a.ret=="already in passenger"then g.alertSuspend:showAlert(lang"translate_4370")
elseif a.ret=="in other passenger"then g.alertSuspend:showAlert(lang"translate_4371")elseif a.ret=="treasure cart running"
then g.alertSuspend:showAlert(lang"translate_4365")end end g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_TREASURECARTINVITE,f,{b,c,d})end function treasureCartUnInvite(a,b,c,d,e)local f=function(a)if a.ret==
"ok"then elseif a.ret=="close"then g.alertSuspend:showAlert(lang"translate_925")elseif a.ret=="not in guild"then g.
alertSuspend:showAlert(lang"translate_4372")elseif a.ret=="not found this user"then g.alertSuspend:showAlert(lang
"translate_4373")elseif a.ret=="cart departed"then g.alertSuspend:showAlert(lang"translate_4368")end if e then e()end end g.
network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_TREASURECARTUNINVITE,f,{b,c,d})end function clearTreasureCartInfo(a,b,c)
local d=function(a)if c then c()end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_CLEARTREASURECARTINFO,d,{b})end
function departTreasureCart(a,b,c)local d=function(b)if b.ret=="ok"then a._dataClass._treasureCart=b.data b.data.isMine=true
b.data.is_same_legion=true a._dataClass:startFreight(4,b.data)sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT
)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT_REFRESH,{4,b.data})if c then c()end elseif b.ret==
"close"then g.alertSuspend:showAlert(lang"translate_925")elseif b.ret=="cart departed"then g.alertSuspend:showAlert(lang
"translate_4368")end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_DEPARTTREASURECART,d,{b})end function
robTreasureCart(a,b,c)if a._dataClass._remainNum.rob<=0 then g.alertSuspend:showAlert(lang"translate_3972")return end local d
=function(b)local d=a._dataClass._tempCartInfo if b.ret=="ok"then robCartId=d.id robCartRobTime=d.rob_num a:
treasureRobRequestCallback(b.data,d,nil,false,false,b.data.result)if c then c()end elseif b.ret=="close"then g.alertSuspend:
showAlert(lang"translate_925")elseif err=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")elseif err==
"user can not rob"then g.alertSuspend:showAlert(lang"translate_4031")elseif err=="help loot num not enough"then g.
alertSuspend:showAlert(lang"translate_4035")elseif err=="can not rob self"then g.alertSuspend:showAlert(lang"translate_4032")
elseif err=="no reward can be rob"then g.alertSuspend:showAlert(lang"translate_4033")elseif err=="cart have arrive"then g.
alertSuspend:showAlert(lang"translate_3969")elseif err=="cart can not be rob"then g.alertSuspend:showAlert(lang
"translate_4036")sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,d.id)end end g.network:sendMsg(g.netConst
.CS_LEGIONCROSS_FREIGHT_ROBTREASURECART,d,{b})end function treasureRobRequestCallback(a,b,c,d,e,f,h)local i=c local j=d or{}
if e~=true then a:funcTip("镖车信息",i)a._dataClass:changeRobTime(-1,b.result)local k=i.leader local l=g.mainData.
userdata j.myInfo={name=l.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:
getFc(),htid=l.utid}j.oppoInfo={name=k.name,quality=k.quality,fc=k.fight_force,htid=k.utid}a:funcTip(
"个人劫镖 creatFight 战斗数据 ",j)g.moduleManager.close(g.panelNameConst.legionCrossFreightCartDetailPanel)end a.
tBattleCB=function(c)a:funcTip("战斗结果：",{c,b.result})local d if c==1 then d=true else d=false end a:
fightEndCallback(b,d,j,e,f)end a._dataClass:leaveScene()FightProxy:decodeFightReport(b.battle_record)FightProxy:
setFightBaseData{isJump=true}g.battleManager:creatFight(g.fightConst.LEGION_CROSS_FREIGHT_ROB,{startData=j})end function
shareRequest(a,b,c,d,e,f,h)local i={}i.quality=d i.cart_id=e i.cart_tid=f local j=g.chatConst.CS_FREIGHT_MSG local k=function
(b,c)a:funcTip("分享到跨服军团聊天返回",{b,c})if c[1]==g.chatConst.CS_FREIGHT_MSG then g.alertSuspend:showAlert(
lang"translate_4029")end ChatProxy:onGuildCrossServerSend(b,c)end if not g.mainData.legionCrossServerData:getGuildID()then g.
alertSuspend:showAlert(lang"chat_27")else local l,m l,m=ChatProxy:checkBlockAndFilter(g.util:tableToString(i),j,m)if not l
then if j==1 then i=g.stringUtil.chatStringFilter(i)end i.guild_name=b i.name=c g.network:sendMsg(g.netConst.
CS_CHAT_GUILD_CROSS_SERVER_SEND,k,{j,i,m})end end end function useVoucherRequest(a,b)if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang"translate_3373")return end if g.mainData.bagData:bagIsFullByBagReward(b)then g.alertSuspend:
showAlert(lang"translate_1569")return end local c={1}local d=function(a,b)if a=="ok"then elseif a~=nil then g.alertSuspend:
showAlert(lang"translate_4030"..a)end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_USEVOUCHER,d,c)end function
useVoucherByWeeklyCard(a,b)if not a._dataClass:isFunctionOpen()then g.alertSuspend:showAlert(lang"translate_3373")return end
if g.mainData.bagData:bagIsFullByBagReward(b)then g.alertSuspend:showAlert(lang"translate_1569")return end local c={30}local
d=function(a,b)if a=="ok"then elseif a~=nil then g.alertSuspend:showAlert(lang"translate_4030"..a)end end g.network:sendMsg(g
.netConst.CS_LEGIONCROSS_FREIGHT_USEVOUCHERBYWEEKLYCARD,d,c)end function recvWeeklyCardDailyReward(a,b,c)if not a._dataClass:
isFunctionOpen()then g.alertSuspend:showAlert(lang"translate_3373")return end if g.mainData.bagData:bagIsFullByBagReward(b)
then g.alertSuspend:showAlert(lang"translate_1569")return end local d=function(a,b)if a=="ok"then if c then c()end elseif a==
"no weekly card"then g.alertSuspend:showAlert(lang"translate_4422")elseif a=="received"then g.alertSuspend:showAlert(lang
"translate_4423")elseif a=="close"then elseif a=="cfg error"then g.alertSuspend:showAlert(a)elseif a=="user info error"then g
.alertSuspend:showAlert(a)end end g.network:sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_RECVWEEKLYCARDDAILYREWARD,d)end
function robCheckRequest(a,b,c,d)local e=a._dataClass:getCartConfigDataById(b).cartType local f={e,c}local h=function(a,b)if
a.ret=="ok"then if d then d(true,a.data)end else local e=a.ret if e=="close"then g.alertSuspend:showAlert(lang
"translate_3373")elseif e=="user can not rob"then g.alertSuspend:showAlert(lang"translate_4031")elseif e=="can not rob self"
then g.alertSuspend:showAlert(lang"translate_4032")elseif e=="no reward can be rob"then g.alertSuspend:showAlert(lang
"translate_4033")elseif e=="cart have arrive"then g.alertSuspend:showAlert(lang"translate_3969")elseif e==
"cart can not be rob"then g.alertSuspend:showAlert(lang"translate_3919")sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,c)elseif a.ret=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")else g
.alertSuspend:showAlert(lang"translate_4034"..a.ret)end if d then d(false)end end end g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_ROB_MULTI_CHECK,h,f)end function robRequest(a,b,c,d,e)robCartId=-1 robCartRobTime=0 if a._dataClass.
_remainNum.rob<=0 then g.alertSuspend:showAlert(lang"translate_3972")return end local f=a._dataClass._tempCartInfo local h
local i=function(c)g.moduleManager.close(g.panelNameConst.legionCrossFreightCartDetailPanel)g.moduleManager.close(g.
panelNameConst.legionCrossFreightRobDetailPanel)g.moduleManager.close(g.panelNameConst.legionCrossFreightRobFormationPanel)a.
_dataClass:clearTempCartInfo()if c.ret=="ok"then robCartId=f.id robCartRobTime=f.rob_num if b==1 then a:
personalRobRequestCallback(c.data,f,nil,false,false,c.data.result)else a:teamRobRequestCallback(c.data,false,false,e)end else
a:funcTip("劫镖失败 "..c.ret)local d=c.ret if d=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")elseif
d=="close"then g.alertSuspend:showAlert(lang"translate_3373")elseif d=="user can not rob"then g.alertSuspend:showAlert(lang
"translate_4031")elseif d=="help loot num not enough"then g.alertSuspend:showAlert(lang"translate_4035")elseif d==
"can not rob self"then g.alertSuspend:showAlert(lang"translate_4032")elseif d=="no reward can be rob"then g.alertSuspend:
showAlert(lang"translate_4033")elseif d=="cart have arrive"then g.alertSuspend:showAlert(lang"translate_3969")elseif d==
"cart can not be rob"then g.alertSuspend:showAlert(lang"translate_4036")sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,f.id)elseif c.ret=="not in guild"then g.alertSuspend:showAlert(lang"translate_3924")
else g.alertSuspend:showAlert(lang"translate_4037"..tostring(d))end end end if b==1 then h={f.id}g.network:sendMsg(g.netConst
.CS_LEGIONCROSS_FREIGHT_ROB_PERSONAL,i,h)else local j=a._dataClass:getCartConfigDataById(c).cartType h={j,f.id,d}g.network:
sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_ROB_MULTI,i,h)end end function getRobReportRequest(a,b)local c={}local d=function(c
)if c.ret=="ok"then a._dataClass._robReportData=c.data if b then b()end else local d=c.ret local e={}e.close=lang
"translate_3373"e["not in guild"]=lang"translate_3924"e[""]=""g.alertSuspend:showAlert(e[d])end end g.network:sendMsg(g.
netConst.CS_LEGIONCROSS_FREIGHT_GETREPORT_ROB,d,c)end function getMyCartReportRequest(a,b)local c={}local d=function(c)if c.
ret=="ok"then a._dataClass._myCartReportData=c.data if b then b()end else local d=c.ret local e={}e.close=lang
"translate_3373"e["not in guild"]=lang"translate_3924"e[""]=""g.alertSuspend:showAlert(e[d])end end g.network:sendMsg(g.
netConst.CS_LEGIONCROSS_FREIGHT_GETREPORT_MY_CART,d,c)end function revengeRequest(a,b,c,d)local e={b,c}local f=function(b)if
b.ret=="ok"then local c={}local e=0 local f local h if b.data.self_cart>0 then h=1 f=b.data.self_cart c[1]=b.data.self_cart e
=e+1 end if b.data.group_cart>0 then h=2 f=b.data.group_cart c[2]=b.data.group_cart e=e+1 end if b.data.fast_cart>0 then h=3
f=b.data.fast_cart c[3]=b.data.fast_cart e=e+1 end a:funcTip("复仇数据",c)if e==0 then g.alertSuspend:showAlert(lang
"translate_4083")elseif e==1 then a:getCartDataRequest(f,h)else g.moduleManager.open(g.panelNameConst.
legionCrossFreightRobChoosePanel,c)end if d then d(b.data)end elseif b.ret=="over time"then g.alertSuspend:showAlert(lang
"translate_4084")g.moduleManager.close(g.panelNameConst.legionCrossFreightReportPanel)else local i=b.ret local j={}j.close=
lang"translate_3373"j["not in guild"]=lang"translate_3924"j[""]=""g.alertSuspend:showAlert(j[i])end end g.network:sendMsg(g.
netConst.CS_LEGIONCROSS_FREIGHT_GETINFO_REVENGE,f,e)end function replayRobFightRequest(a,b,c)local d={c}if b then g.network:
sendMsg(g.netConst.CS_LEGIONCROSS_FREIGHT_REPLAY_MULTI,function(b)if b.ret=="ok"then a:teamRobRequestCallback(b.data,true,
true)elseif b.ret=="over time"then g.alertSuspend:showAlert(lang"translate_4084")g.moduleManager.close(g.panelNameConst.
legionCrossFreightReportPanel)else local c=b.ret local d={}d.close=lang"translate_3373"d["not in guild"]=lang"translate_3924"
d["not have record"]=lang"translate_4085"g.alertSuspend:showAlert(d[c]or c)end end,d)else g.network:sendMsg(g.netConst.
CS_LEGIONCROSS_FREIGHT_REPLAY_SINGLE,function(b)if b.ret=="ok"then a:personalRobRequestCallback(b.data,nil,nil,true,true)
elseif b.ret=="over time"then g.alertSuspend:showAlert(lang"translate_4084")g.moduleManager.close(g.panelNameConst.
legionCrossFreightReportPanel)else local c=b.ret local d={}d.close=lang"translate_3373"d["not in guild"]=lang"translate_3924"
d["not have record"]=lang"translate_4085"g.alertSuspend:showAlert(d[c]or c)end end,d)end end function
personalRobRequestCallback(a,b,c,d,e,f,h)local i=c local j=d or{}if e~=true then a:funcTip("镖车信息",i)a._dataClass:
changeRobTime(-1,b.result)local k=i.leader local l=g.mainData.userdata j.myInfo={name=l.uname,quality=g.mainData.herosData:
getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=l.utid}j.oppoInfo={name=k.name,quality=k.quality
,fc=k.fight_force,htid=k.utid}a:funcTip("个人劫镖 creatFight 战斗数据 ",j)g.moduleManager.close(g.panelNameConst.
legionCrossFreightCartDetailPanel)end a.tBattleCB=function(c)a:funcTip("战斗结果：",{c,b.result})local d if c==1 then d=
true else d=false end a:fightEndCallback(b,d,j,e,f)end a._dataClass:leaveScene()FightProxy:decodeFightReport(b.battle_record)
g.battleManager:creatFight(g.fightConst.LEGION_CROSS_FREIGHT_ROB,{startData=j})end function fightEndCallback(a,b,c,d,e,f)
local h=c local i=CopyAccountDto:new()i.type=CopyAccountDto.TYPE_LEGION_CROSS_FREIGHT_ROB i.backCb=function(...)if not a.
_dataClass._isInScene then g.moduleManager.backScene()a._dataClass:enterScene()else if h then g.moduleManager.close(g.
panelNameConst.copySuccessPanel)else g.moduleManager.close(g.panelNameConst.copyFailPanel)end end if h and(not e)then local b
=robCartRobTime+1 sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_ROB_SUCCESS,{isWin=true,cartId=robCartId,curRobTime=
b})end end i.fightReport=b.battle_record i.fightReportId=b.brid i.resource=b.drop_reward i.isMulti=false i.startData=d i.
needReplay=f or false local j=FightProxy:getUserInfo()i.myInfo={name=j["1"].uname,quality=j["1"].quality,fc=j["1"].
fight_force}i.friendInfo={name=j["2"].uname,quality=j["2"].quality,fc=j["2"].fight_force}if h then g.moduleManager.open(g.
panelNameConst.copySuccessPanel,{dto=i})elseif not h then g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=i})end end
function teamRobRequestCallback(a,b,c,d,e)if not c then if b.reward==nil or#b.reward==0 then g.alertSuspend:showAlert(lang
"translate_4038")end a._dataClass:changeRobTime(-1,(b.winnerTeam==b.attack_team.tid))if b.winnerTeam==b.attack_team.tid then
local f=a._dataClass._configDbReader:getRowById(1)local h=robCartRobTime+1 sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_ROB_SUCCESS,{isWin=true,cartId=robCartId,curRobTime=h})end end TeamRobReportProxy:parseData(b,b.
reward)TeamRobReportProxy.fightEndData.needReplay=d or true a._dataClass:leaveScene()g.moduleManager.open(g.sceneNameConst.
legionCrossFreightTeamRobReportScene,nil,true)end function funcTip(a,b,c)if g.openTest or true then return end local d=
"\t========================== 跨服军团押镖：replace ==========================\n"local e="\n\t"..string.trim(string.
split(debug.traceback("",2),"\n")[3]).."\n"d=e..d:gsub("replace",tostring(b))if c and type(c)=="table"then end end _B(_M,
"clearWidgetTable",7268)function testFightRewardPanel(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.
TYPE_LEGION_CROSS_FREIGHT_ROB b.backCb=function(...)local a=g.mainData.legionCrossFreightData if not a._isInScene then g.
moduleManager.backScene()a:enterScene()else g.moduleManager.close(g.panelNameConst.copySuccessPanel)g.moduleManager.close(g.
panelNameConst.copyFailPanel)end end b.resource={}b.resource[1]={4,19144,5}b.resource[2]={4,28005,15}b.resource[3]={2,0,100}b
.needReplay=true a:funcTip("检查劫镖奖励展示 ",b)g.alertManager:showAlerTips(
"functionKey_legionCrossFreight_showRobReward",lang"translate_4039",function()g.moduleManager.open(g.panelNameConst.
copySuccessPanel,{dto=b})end,function()g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=b})end,lang"translate_4040",
false,true)end end)_R("game/modules/legionCrossFreight/LegionCrossFreightScene",function(...)module(...,_SU"BaseScene",_PS)
LegionCrossFreightCart=_RM"legionCrossFreight.component.LegionCrossFreightCart"RobGrainProxy=_RM
"legionCrossFreight.LegionCrossFreightProxy"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"UIEffectUtil=require
"ui.UIEffectUtil"FrameRate=60 ARM_PATH="common/"RAIL={470,360,250,120}_B(_M,"ctor",8147,"dataReady",6301)function initUI(a)a.
panel=g.baseJsonUI:new"UI_crossServer_robGrain_main"a:addWidget(a.panel)a.btn_refresh=a.panel:getUIByName"Button_refresh"a.
refreshCDLab=a.panel:getUIByName"Label_refresh_cd"a.btn_switch=a.panel:getUIByName"Button_my"a.arrowBtn=a.panel:getUIByName
"Button_arrow"a.infoImg=a.panel:getUIByName"Image_info"a.lb_aloneFreightnNum=a.panel:getUIByName"Label_aloneGrainNum"a.
lb_legionFreightNum=a.panel:getUIByName"Label_groupNum"a.lb_specialFreightPersonalNum=a.panel:getUIByName
"Label_specialGrainNum"a.lb_specialFreightLegionNum=a.panel:getUIByName"Label_goonNum_limit"a.Label_treasureGrainNum=a.panel:
getUIByName"Label_treasureGrainNum"a.Label_treasureGrainNum_limit=a.panel:getUIByName"Label_treasureGrainNum_limit"a.
img_zhoukaRed=a.panel:getUIByName"Image_zhoukaRed"a.img_zhoukaRed:setVisible(g.mainData.legionCrossFreightData:
checkWeekCardRed())a.lb_passengerNum=a.panel:getUIByName"Label_passengerNum"a.lb_robNum=a.panel:getUIByName"Label_robNum"a.
lb_helpRobNum=a.panel:getUIByName"Label_helpRobNum"a.lb_helpDefNum=a.panel:getUIByName"Label_goonNum"a.panel:getUIByName
"Image_14":setTouchEnabled(true)a.img_showEnemyCarts=a.panel:getUIByName"Image_choose"a.img_showEnemyCarts:setVisible(a.
_showEnemyCart)a.panel:getUIByName"Label_specialNum_des":setVisible(false)a.lb_specialFreightPersonalNum:setVisible(false)a.
lb_specialFreightLegionNum:setVisible(false)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_aloneGrainNum","000000",1)g.
util.addLabelStrokeHex(a.panel:getUIByName"Label_groupNum","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName
"Label_specialGrainNum","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_goonNum_limit","000000",1)g.util.
addLabelStrokeHex(a.panel:getUIByName"Label_passengerNum","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName
"Label_robNum","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_helpRobNum","000000",1)g.util.addLabelStrokeHex(
a.panel:getUIByName"Label_goonNum","000000",1)a.mapView=a.panel:getUIByName"ScrollView_map"a.mapView:setInnerContainerSize(
CCSize(2272,768))if g.layerManager.is_need_selfAdaptation_bg then local b=g.config.designSize.width*g.layerManager.
selfAdaptation_scaleX local c=(g.config.designSize.width-b)/2 a.mapView:setPositionX(c)a.mapView:setSize(CCSize(b,a.mapView:
getSize().height))end a:initRollBg()local d=Layout:create()d:setSize(CCSize(2272,768))a.layer_othersCarts=d a.mapView:
addChild(d,0,1)local e=Layout:create()e:setSize(CCSize(2272,768))a.layer_enemyCarts=e a.mapView:addChild(e,0,2)a.
layer_othersCarts:setVisible(not a._showEnemyCart)a.layer_enemyCarts:setVisible(a._showEnemyCart)local f=function(...)a.
refreshCDLab:setVisible(false)a._isRefreshCd=false end a.refreshTimerLab=LessTimeLabelAdapter:new()a.refreshTimerLab:regInfo(
a.refreshCDLab,nil,nil,f)g.util.addLabelStrokeHex(a.refreshCDLab,"82240f",1)a:_layoutInfoPanel(false)a:initExtendComp()end function _layoutInfoPanel(a,isTM)if not a.infoImg then return end local infoSz=a.infoImg:getSize()local infoH=(infoSz and infoSz.height)or 234 local infoW=(infoSz and infoSz.width)or 290 if isTM then local rows={{a._Label_treasureGrain_des,a._Label_treasureGrainNum,47},{a._Label_treasureGrain_des_limit,a._Label_treasureGrainNum_limit,74},{a._Label_groupDes,a.lb_legionFreightNum,101}}for i=1,#rows do local r=rows[i]local ty=infoH-r[3]if r[1]then r[1]:setPositionY(ty)end if r[2]then r[2]:setPositionY(ty)end end end local pairsList={{"Label_aloneGrainDes","Label_aloneGrainNum"},{"Label_groupDes","Label_groupNum"},{"Label_treasureGrain_des","Label_treasureGrainNum"},{"Label_treasureGrain_des_limit","Label_treasureGrainNum_limit"},{"Label_goon_des","Label_goonNum"},{"Label_passenger_des","Label_passengerNum"},{"Label_rob_des","Label_robNum"},{"Label_helpRob_des","Label_helpRobNum"}}local maxW=infoW for i=1,#pairsList do local p=pairsList[i]local des=a.panel:getUIByName(p[1])local num=a.panel:getUIByName(p[2])if des and num then local ds=des:getContentSize()local dw=(ds and ds.width)or(des:getSize()and des:getSize().width)or 0 if dw>270 and des.setFontSize then des:setFontSize(18)ds=des:getContentSize()dw=(ds and ds.width)or(des:getSize()and des:getSize().width)or 0 end local dx=des:getPositionX()or 32 local nx=dx+dw+8 if not num._origPosX then num._origPosX=num:getPositionX()or 0 end local fx=math.max(num._origPosX,nx)num:setPositionX(fx)local ns=num:getContentSize()local nw=math.max(24,(ns and ns.width)or(num:getSize()and num:getSize().width)or 24)if fx+nw+20>maxW then maxW=fx+nw+20 end end end local bg1=a.panel:getUIByName("Image_bg1")if bg1 then local bgSz=bg1:getSize()local oldH=(bgSz and bgSz.height)or 103 local newH=isTM and 46 or oldH if isTM and oldH~=newH then local dy=oldH-newH local topKids={"Image_11","Label_filterDes","Button_filtrate","Label_filterDes_0","Image_17"}for i=1,#topKids do local k=bg1:getChildByName(topKids[i])if k then k:setPositionY((k:getPositionY()or 0)-dy)end end end local fDes=bg1:getChildByName("Label_filterDes")local fVal=bg1:getChildByName("Label_filterDes_0")local fArr=bg1:getChildByName("Image_17")local fImg=bg1:getChildByName("Image_11")local fBtn=bg1:getChildByName("Button_filtrate")if fDes and fVal then fDes:setAnchorPoint(ccp(0,0.5))fDes:setPositionX(12)local fds=fDes:getContentSize()local fdw=(fds and fds.width)or(fDes:getSize()and fDes:getSize().width)or 0 fVal:setAnchorPoint(ccp(0,0.5))local valX=12+fdw+12 fVal:setPositionX(valX)local fvs=fVal:getContentSize()local fvw=(fvs and fvs.width)or(fVal:getSize()and fVal:getSize().width)or 0 if valX+fvw+36>maxW then maxW=valX+fvw+36 end end bg1:setSize(CCSizeMake(maxW,newH))if fImg then local isz=fImg:getSize()if fImg.setScale9Enabled then fImg:setScale9Enabled(true)end fImg:setSize(CCSizeMake(maxW-4,(isz and isz.height)or 44))fImg:setPositionX(maxW*0.5)end if fBtn then local bsz=fBtn:getSize()fBtn:setSize(CCSizeMake(maxW-6,(bsz and bsz.height)or 40))fBtn:setPositionX(3)end if fArr then fArr:setPositionX(maxW-22)end if not isTM then local c14=bg1:getChildByName("Image_14")local cCh=bg1:getChildByName("Image_choose")if c14 then c14:setPositionX(maxW-25)end if cCh then cCh:setPositionX(maxW-23)end end end a.infoImg:setSize(CCSizeMake(maxW,infoH))if a.arrowBtn then a.arrowBtn:setPositionX(maxW-1)end a._infoPanelW=maxW end function initRollBg(a)a.
sceneBg=g.baseJsonUI:new"UI_crossServer_robGrain_main_bg"a.mapView:addChild(a.sceneBg)a.sceneBg:setPosition(ccp(0,0))local b=
CCArray:create()local c=function()a.sceneBg:setPosition(ccp(0,0))end b:addObject(CCMoveBy:create(10,ccp(-1136,0)))b:
addObject(CCCallFunc:create(c))a.sceneBg:runAction(CCRepeatForever:create(CCSequence:create(b)))end _B(_M,"initExtendComp",
6102)function setCartDataToUI(a)a:refreshMap()end function addEventAndSound(a)a:regBtnTouchEvent("Button_back",function()g.
moduleManager.backScene()end,nil,g.soundConst.SOUND_UI_NORMAL_BACK)a:regBtnTouchEvent("Button_arrow",function()a:
extendInfoHandler()end)a:regBtnTouchEvent("Button_refresh",function()if a._isRefreshCd then g.alertSuspend:showAlert(lang
"translate_3953")return end local b=a._dataClass._configDbReader:getRowById(1)a._proxy:funcTip"刷新镖车"a._proxy:
refreshRandomCartRequest(true,function()a:refreshMap()end)end)a:regBtnTouchEvent("Button_recharge",function()g.moduleManager.
open(g.panelNameConst.legionCrossFreightBuyPanel)end)a:regBtnTouchEvent("Button_formation",function()g.linkTargetManager:
link(g.linkTargetTypeConst.TARGET_TYPE_FORMATION)end)a:regBtnTouchEvent("Button_explain",function()g.moduleManager.open(g.
panelNameConst.introductionPanel,121)end)a:regBtnTouchEvent("Button_filtrate",function()g.moduleManager.open(g.panelNameConst
.legionCrossFreightCartFilterPanel)end)a:regBtnTouchEvent("Button_my",function()g.moduleManager.open(g.panelNameConst.
legionCrossFreightMyCartPanel)end)a:regBtnTouchEvent("Image_14",function()if a._showEnemyCart then a._showEnemyCart=false a.
img_showEnemyCarts:setVisible(a._showEnemyCart)a.layer_othersCarts:setVisible(not a._showEnemyCart)a.layer_enemyCarts:
setVisible(a._showEnemyCart)for b,c in pairs(a.enemyCarts)do c:removeFromParentAndCleanup(true)a.enemyCarts[b]=nil end else a
._proxy:getEnemyCartsRequest(function(b)a._showEnemyCart=true a:initEnemyCarts()end)end end)a:regBtnTouchEvent(
"Button_warReport",function()a._proxy:getRobReportRequest(function()g.moduleManager.open(g.panelNameConst.
legionCrossFreightReportPanel)end)end)a:regBtnTouchEvent("Button_startConvey",function()local b=a._dataClass._myCart local c=
g.timeManager:getServerTime()if a._dataClass._treasureCart and a._dataClass._treasureCart.end_time then if a._dataClass.
_treasureCart.end_time>c then local d=a._dataClass:getCartConfigDataById(a._dataClass._treasureCart.cart_tid)a._proxy:
getCartDataRequest(a._dataClass._treasureCart.id,d.cartType,nil,true)return end end a._proxy:funcTip("当前个人镖车",b)
if b.id and b.end_time>c then local e=a._dataClass:getCartConfigDataById(b.cart_tid)a._proxy:getCartDataRequest(b.id,e.
cartType,nil,true)return end a._proxy:checkTreasureCart(function(b)if a._dataClass.ready_treasure_cart and a._dataClass.
ready_treasure_cart.cart_tid then g.moduleManager.open(g.panelNameConst.legionCrossFreightTreasureCartPanel)else if a.
_dataClass._remainNum.personalFreight<1 then g.alertSuspend:showAlert(lang"translate_3954")return end g.moduleManager.open(g.
panelNameConst.legionCrossFreightPersonalCartPanel)end end)end)a:regBtnTouchEvent("Button_group",function()local b=a.
_dataClass._legionCart local c=g.timeManager:getServerTime()if b.end_time==nil or c>=b.end_time then a._proxy:
checkCartAvailableRequest(2,function(b)a:newLegionCartCallback(b)end)else a._proxy:getCartDataRequest(b.id,2)end end)a:
regBtnTouchEvent("Button_zhouka",function()g.moduleManager.open(g.panelNameConst.legionCrossFreightWeeklyCardPanel)end)end
function addRedPoint(a,b)local c=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"local d=ImageView:create()d:
setAnchorPoint(ccp(.5,.5))d:loadTexture(c)a._redPointTable[b]=d b:addChild(d)local e=tab.btn:getSize()d:setPosition(ccp(e.
width/2,e.height/2))end _B(_M,"addNoter",7563,"removeNoter",7066,"_cardDailyRewardChange",1657,"getName",508,"hideScene",1209
,"backScene",1202,"upToTop",2)function dispose(a)a:removeNoter()a:removeRes()for b,c in pairs(a.othersCarts)do a:removeCart(
false,b)end a.othersCarts={}for d,e in pairs(a.enemyCarts)do a:removeCart(false,d)end a.enemyCarts={}if a.refreshTimerLab
then a.refreshTimerLab:dispose()a.refreshTimerLab=nil end a._proxy:clearWidgetTable(a._widgetTable)a._widgetTable=nil a.
_dataClass:leaveScene()super.dispose(a)end _B(_M,"onFreightStartCallback",3123,"onDeleteCart",1856)function onCartOutOfPanel(
a,b,c,d)a._proxy:funcTip(lang"translate_3957"..d.data.id,{b,c,d.data})a:removeCart(false,d.data.id)end function
onGameSpeedChange(a)a._dataClass:enterScene()end _B(_M,"openSuccessPanel",3514)function newLegionCartCallback(a,b)g.
moduleManager.open(g.panelNameConst.legionCrossFreightLegionCartPanel,{type=a._dataClass.CART_LEGION,id=b.id,cart_tid=b.
cart_tid})end function newSpecialCartCallback(a,b)g.moduleManager.open(g.panelNameConst.legionCrossFreightLegionCartPanel,{
type=a._dataClass.CART_SPECIAL,id=b.id,cart_tid=b.cart_tid})end _B(_M,"addNewRelativeCartCallback",1507,"_onTimerHandler",2)
function _onMyCartTimerComplete(a)a._proxy:funcTip"个人镖车完成押镖，后端会推送奖励"end _B(_M,
"onRobEndCallback",7421,"refreshRemainNum",6944,"refreshMap",7001)function refreshCartFilter(a)for b,c in pairs(a.othersCarts
)do local d=c:setFilter()if not d then else end end for e,f in pairs(a.enemyCarts)do local g=f:setFilter()end end _B(_M,
"regBtnTouchEvent",6139,"loadRes",4056,"removeRes",4057,"extendInfoHandler",7136)function addMyCart(a,b,c,d)if type(c)~="table"or(a.myCarts[b]~=
nil and not d)then return end local e=g.timeManager:getServerTime()local f=0 if((c.status and c.status>1)or b==1 or b==4)and
c.cart_tid~=nil then f=(c.end_time-e)*1 if f>0 then if b==a._dataClass.CART_PERSONAL then c.isMine=true c.is_same_legion=true
else c.isMine=true c.is_same_legion=true end c.cartType=b local h=LegionCrossFreightCart:new()h:setData(c)h:setFather(a,a.
panel_myCartPanel)a.panel_myCartPanel:addChild(h)a.myCarts[b]=h if b==a._dataClass.CART_PERSONAL then h.nameLab:setText(lang
"translate_3958")end local i=a._dataClass._cartDbReader:getRowById(c.cart_tid)local j=math.min(f/i.time,1)local k=2050*j
local l=math.max(50+2000-k,0)local m=110+(b-1)*150 if b==a._dataClass.CART_TREASURE then h.nameLab:setText(lang"ui_4927")m=
150 end h:setPosition(ccp(l,m))h:setZOrder(500-m)local n=CCArray:create()local o=function()a:onCartOutOfPanel(true,b,a.
myCarts[b])end n:addObject(CCMoveBy:create(f,ccp(k,0)))n:addObject(CCCallFunc:create(o))a.myCarts[b]:runAction(CCSequence:
create(n))a.myCarts[b]:setRunInfo(f,k,l,m)a._proxy:funcTip(lang"translate_3959",{[lang"ui_726"]=b,c,[lang"translate_3960"]=i.
time,[lang"left_time"]=g.timeUtil:getTimeString(f),[lang"translate_3961"]=j,pos={l,m}})else end else a._proxy:funcTip(
"创建镖车判断错误",{b,tostring(c.status),c.cart_tid})end end function initOtherCarts(a,b)for c,d in pairs(a.
othersCarts)do d:removeFromParentAndCleanup(true)a.othersCarts[c]=nil end a.othersCarts={}local e=a._dataClass._cartInMap
local f=g.timeManager:getServerTime()local h=a._dataClass.otherMultiCartNum or 0 if b then local i if b==a._dataClass.
CART_PERSONAL then i=a._dataClass._myCart elseif b==a._dataClass.CART_LEGION then i=a._dataClass._legionCart elseif b==a.
_dataClass.CART_TREASURE then i=a._dataClass._treasureCart else i=a._dataClass._specialCart end if i and i.id then a._proxy:
funcTip("添加我的镖车",{b,i})if b==a._dataClass.CART_PERSONAL then table.insert(e,1,i)else if h<2 then table.insert(e,i
)a._dataClass.otherMultiCartNum=a._dataClass.otherMultiCartNum+1 else local j=e[#e-1]e[#e-1]=i e[#e]=j end end end end a.
_proxy:funcTip("初始化别人的镖车",e)local k={}local l=0 a._lastOthersCartOnRail={-200,-200,-200,-500}a.
_othersCartNumOnRail={0,0,0,0}local m=math.ceil((#e-h)/3)for n=1,3 do a._lastOthersCartOnRail[n]=a._lastOthersCartOnRail[n]+
50*(5-math.ceil(m/2))end for o,p in ipairs(e)do local q=(p.end_time-f)*1 if q>0 then local r=LegionCrossFreightCart:new()r:
setData(p)r:setFather(a,a.layer_othersCarts)a.othersCarts[p.id]=r l=l+1 a:initCartAction(o,r,a.layer_othersCarts,q,a.
_lastOthersCartOnRail,m,a._othersCartNumOnRail)else end end a:refreshCartFilter()if#e>0 then else g.alertSuspend:showAlert(
lang"translate_3966")end end function initEnemyCarts(a)for b,c in pairs(a.enemyCarts)do c:removeFromParentAndCleanup(true)a.
enemyCarts[b]=nil end a.enemyCarts={}local d=a._dataClass._enemyCarts local e=g.timeManager:getServerTime()local f=0 a.
_lastEnemyCartOnRail={-200,-200,-200,-500}a._enemyCartNumOnRail={0,0,0,0}local h=a._dataClass.enemyMultiCartNum or 0 local i=
math.ceil((#d-h)/3)for j=1,3 do a._lastEnemyCartOnRail[j]=a._lastEnemyCartOnRail[j]+50*(5-math.ceil(i/2))end for k,l in
ipairs(d)do local m=(l.end_time-e)*1 if m>0 then local n=LegionCrossFreightCart:new()n:setData(l)n:setFather(a,a.
layer_enemyCarts)a.enemyCarts[l.id]=n f=f+1 a:initCartAction(k,n,a.layer_enemyCarts,m,a._lastEnemyCartOnRail,i,a.
_enemyCartNumOnRail)else end end a:refreshCartFilter()local o=CCArray:create()o:addObject(CCDelayTime:create(.01))o:
addObject(CCCallFunc:create(function()a.img_showEnemyCarts:setVisible(a._showEnemyCart)a.layer_othersCarts:setVisible(not a.
_showEnemyCart)a.layer_enemyCarts:setVisible(a._showEnemyCart)end))a:runAction(CCSequence:create(o))end function
initCartAction(a,b,c,d,e,f,h,i)local j=c.data local k=0 local l=0 local m=0 local n=a._dataClass._cartDbReader:getRowById(j.
cart_tid)if n.cartType==a._dataClass.CART_PERSONAL then k=b%3+1 l=200 m=math.random(10,(2050-200*h)/(h)+5)else k=4 l=700 m=
math.random(50,300)end local o=math.min(e/n.time,1)local p=f[k]local q=p+m+l f[k]=q local r=2050-q local s=RAIL[k]local t=
math.random(-20,5)c:setPosition(ccp(q,s+t))c:setZOrder(500-s)d:addChild(c)i[k]=i[k]+1 local u=CCArray:create()local v=
function()a:onCartOutOfPanel(false,j.id,c)end u:addObject(CCMoveBy:create(e,ccp(r,0)))u:addObject(CCCallFunc:create(v))c:
runAction(CCSequence:create(u))c:setRunInfo(e,r,q,s)a._proxy:funcTip(lang"translate_3962",{id=j.id,tid=j.cart_tid,index=b,[
lang"translate_3960"]=n.time,[lang"left_time"]=g.timeUtil:getTimeString(e),[lang"translate_3961"]=o,pos={{p,q},s},offset=t})
end _B(_M,"removeCart",7506,"next",6272)end)_R("game/modules/legionCrossFreight/LegionCrossFreightSuccessPanel",function(...
)module(...,_SU"BasePanel",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"legionCrossFreight.component.RewardCell"_B(_M,
"ctor",5078,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_conveyGrain_succeed_panel")a:
addWidget(a.panel)a:setOutSideClose(true)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_reward"),RewardCell,100,10,1,100)a:regBtnTouchEvent("Button_close",function()a:close()end,nil,g.soundConst.
SOUND_UI_NORMAL_BACK)a:refreshUI()end _B(_M,"getName",438,"dispose",3902,"refreshUI",1485,"regBtnTouchEvent",6139)end)_R(
"game/modules/legionCrossFreight/LegionCrossFreightTestTipPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b
,c)super.ctor(a,b)a._testData=c or{}a:_initLayout()end function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_current_introduction")a:addWidget(a.panel)a:setOutSideClose(true)a.title=a.panel:getUIByName("Label_title")a.contentLV=a.
panel:getUIByName("ListView_content")a.contentLV:setDirection(SCROLLVIEW_DIR_VERTICAL)g.util.addLabelStrokeHex(a.title,
"2d1a08",1)for b=1,#a._testData do local c=""for d,e in pairs(a._testData[b])do local f if type(e)=="table"then f=g.util:
tableToString(e)else f=tostring(e)end c=c..tostring(d).."："..f.."    "end local h=Label:create()h:setText(c)h:setColor(
ccc3(0xce,0xba,0xad))h:setFontSize(22)h:setFontName("FZDHTJW--GB1-0")local i=h:getSize()local j=math.ceil(i.width/660)local k
=j*22+16 h:setSize(CCSize(660,k))h:ignoreContentAdaptWithSize(false)a.contentLV:pushBackCustomItem(h)end end function
getName(a)return g.panelNameConst.legionCrossFreightTestTipPanel end end)_R(
"game/modules/legionCrossFreight/LegionCrossFreightWeeklyCardPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"LegionCrossFreightWeeklyCardCell=_RM
"legionCrossFreight.component.LegionCrossFreightWeeklyCardCell"_B(_M,"ctor",5905,"addNoter",1713,"removeNoter",1092,
"initLayout",8103,"timerChangeFunc",1052,"weekCardTimeEndCallback",1060)function initData(a)a.Label_con2_1:setText("+"..a.
_dbReader["privilege2"])a.Label_con3_1:setText("+"..a._dbReader["privilege3"])if a._dataClass._cardEndTime==0 then a.btnState
=1 elseif not a._dataClass._cardDailyReward then a.btnState=2 else a.btnState=3 end a:setBuyGetList()a:setDailyGetList()a:
setBtnState()local b=g.timeManager:getServerTime()local c=a._dataClass._cardEndTime-b if c<1 then a.Label_time:setText(g.
timeUtil:getTimeStringLongTime(0))a._dataClass._cardDailyReward=false return end a.weekCardTimerAdapter:setLessTime(c)end _B(
_M,"setBtnState",7426,"setBuyGetList",5752,"setDailyGetList",5115,"onConfirm",2237,"getReward",6194)function buyCallback(a)
local b=a._dbReader local c="04"local d=18 local e=b[g.SDKUtil.getPL()]local f=g.databaseManager.payReader:getRowById(e)local
h=g.mainData.bagData:getNumByTempId(f.moneytransferticket)if h>0 then return a._proxy:useVoucherByWeeklyCard(b.reward)end g.
SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,f.des,{d,30,e})end function _creatEventTb(a)
local b={}b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,150)end b["Button_confirm"]=
function()a:onConfirm()end return b end _B(_M,"createTabSound",3374,"getName",441,"dispose",3901)end)_R(
"game/modules/legionCrossFreight/component/CartFilterCell",function(...)module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"function ctor(a)super.ctor(a)a._proxy=
LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a._cart_tid=0 a._isSelect=
false a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_choose_item")a:addChild(a.
panel)a.lb_quality=a.panel:getUIByName("Label_quality")a.img_choose=a.panel:getUIByName("Image_choose")a:regBtnTouchEvent(
"Image_chooseBg",function()local b=a._isSelect a._isSelect=not b a._dataClass:setCartFilterByTid(a._cart_tid,a._isSelect)a.
img_choose:setVisible(a._isSelect)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_FILTER_CHOOSE_CHECK,a._isSelect)end,
g.soundConst.SOUND_SELECTED,nil)end function setData(a,b,c)super.setData(a,b,c)a._cart_tid=b a._isSelect=a._dataClass:
getCartFilterByTid(a._cart_tid)local d=a._dataClass._cartDbReader:getRowById(a._cart_tid)a.lb_quality:setText(d.name)local e=
d.cart_color[1]a.lb_quality:setColor(ccc3(e[1],e[2],e[3]))a.img_choose:setVisible(a._isSelect)Logger.showTrace(
"\n\n过滤勾选 "..c.." "..tostring(a._isSelect))end _B(_M,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",
3512,"regBtnTouchEvent",6139)end)_R("game/modules/legionCrossFreight/component/HeadIconCell",function(...)module(...,_SU
"BaseListViewCell",_PS)HeadIcon=_RU"headIcon.headIcon"SIZE={50,60,70,80,100,35,90}_B(_M,"ctor",7466,"setData",7874,"dispose",
2817)end)_R("game/modules/legionCrossFreight/component/InviteCell",function(...)module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"HeadIcon=_RU"headIcon.headIcon"function ctor(a,b)super
.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._headIcon=nil a._inviteType=b.
inviteType a._carriageIndex=b.carriageIndex a._isInvited=false a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:
new("UI_crossServer_robGrain_invite_item")a:addChild(a.panel)a.profileImg=a.panel:getUIByName("Image_profile")a.nameLab=a.
panel:getUIByName("Label_name")a.lvLab=a.panel:getUIByName("Label_lv")a.guildLab=a.panel:getUIByName("Label_clan")a.fcLab=a.
panel:getUIByName("Label_fighting")a.btn_invite=a.panel:getUIByName("Button_invite")a.btn_cancle=a.panel:getUIByName(
"Button_invite_cancel")a:regBtnTouchEvent("Button_invite",function()if a._inviteType==a._dataClass.INVITE_PASSENGER then
local b=a._dataClass._tempNewCartInfo[a._dataClass._curTempNewCartType]local c=#b.passenger[a._carriageIndex]local d=a.
_dataClass:getPassengerNumByCarriageId(a._carriageIndex)if c>=d then g.alertSuspend:showAlert(lang("translate_3945"))return
end end a._proxy:inviteRequest(a.data,a._inviteType,a._carriageIndex)end)a:regBtnTouchEvent("Button_invite_cancel",function()
if not a._isInvited then g.alertSuspend:showAlert(lang("translate_3946"))end a._proxy:removeRequest(a.data,a._inviteType,a.
_carriageIndex,function()a._isInvited=false a.btn_invite:setVisible(not a._isInvited)a.btn_cancle:setVisible(a._isInvited)end
)end)end function setData(a,b,c)super.setData(a,b,c)a.nameLab:setText(string.format("%s.S%d",a.data.name,a.data.server_id%
10000))a.lvLab:setText(b.level)if b.guild_name==""then a.guildLab:setText(lang("ui_2017"))else a.guildLab:setText(b.
guild_name)end a.fcLab:setText(g.util.dealNumToWanStr(b.fight_force))local d=HeadIcon:new()local e={utid=b.utid,size=100,
quality=b.quality,fashionId=b.dress_id}d:setData(e)a._headIcon=d if a._headIcon then a.profileImg:addChild(a._headIcon)end if
b.status==1 then a._isInvited=true else a._isInvited=false end a.btn_invite:setVisible(not a._isInvited)a.btn_cancle:
setVisible(a._isInvited)end _B(_M,"addNoter",1,"removeNoter",2,"dispose",2712,"createWidgetTable",3513,"regBtnTouchEvent",
6139)end)_R("game/modules/legionCrossFreight/component/LegionCartCarriageCell",function(...)module(...,_SU"BaseListViewCell",
_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"legionCrossFreight.component.RewardCell"HeadIconCell=_RM
"legionCrossFreight.component.HeadIconCell"HeadIcon=_RU"headIcon.headIcon"LEADER=1 PASSENGER=2 SIZE={50,60,70,80,100,35,90}
CELL_SIZE_REWARD=2 CELL_SIZE_HEAD_PASSENGER=2 CELL_SIZE_HEAD_LEADER=3 _B(_M,"ctor",5792,"initCellUI",8314,"refreshUI",8149,
"setData",6957,"addNoter",1,"removeNoter",2,"dispose",5595,"regBtnTouchEvent",6139,"createRewardCell",4949,
"createHeadIconCell",6378)end)_R("game/modules/legionCrossFreight/component/LegionCartCarriageItem",function(...)module(...,
_SU"BaseUI",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"legionCrossFreight.component.RewardCell"HeadIconCell=_RM
"legionCrossFreight.component.HeadIconCell"HeadIcon=_RU"headIcon.headIcon"LEADER=1 PASSENGER=2 SIZE={50,60,70,80,100,35,90}
CELL_SIZE_REWARD=2 CELL_SIZE_HEAD_PASSENGER=2 CELL_SIZE_HEAD_LEADER=5 _B(_M,"ctor",6672,"dataReady",814,"initUI",8378,
"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",6333,"setData",6650,"refreshUI",8393,"regBtnTouchEvent",6139,
"createRewardCell",5776,"createHeadIconCell",7113)end)_R("game/modules/legionCrossFreight/component/LegionCartDefenderItem",
function(...)module(...,_SU"BaseUI",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"HeadIcon=_RU
"headIcon.headIcon"function ctor(a,b,c)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.
legionCrossFreightData a._tempWidgetTable={}a._data={}a._index=0 a._headIcon=nil a._showManageMenu=false a._type=a._dataClass
._curTempNewCartType a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_crossServer_robGrain_group_cell2")a:addChild(a.panel)a.panel_invite=a.panel:getUIByName("Panel_invite")a.panel_playerInfo
=a.panel:getUIByName("Panel_heroInfo")a.panel_head=a.panel:getUIByName("Panel_head")a.lb_name=a.panel:getUIByName(
"Label_name")a.lb_legion=a.panel:getUIByName("Label_juntuan")a.lb_fightForce=a.panel:getUIByName("Label_zhanli")a.img_manage=
a.panel:getUIByName("Image_operate")a:regBtnTouchEvent("Panel_invite",function()sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_PLAYERINFO_SHOW)local b=a._dataClass._curTempNewCartType local c=a._dataClass._tempNewCartInfo[b]a.
_proxy:getInviteListRequest(1,c.id,c.cart_tid,a._index)end)a:regBtnTouchEvent("Button_details",function()if a._showManageMenu
then a:closeMenu()else sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_PLAYERINFO_SHOW)a:openMenu()end end)a:
regBtnTouchEvent("Button_check",function()local b=a._dataClass:getTempNewCartInfo(a._type)local c=b.cart_tid local d=a.
_dataClass:getCartConfigDataById(c)a._proxy:getFormationRequest(3,d.cartType,b.id,a._data.cross_guild_uid,a._dataClass.
_myCrossGuildUid)a:closeMenu()end)a:regBtnTouchEvent("Button_remove",function()a._proxy:removeRequest(a._data,1,a._index,
function()end)a:closeMenu()end)a:refreshUI()end _B(_M,"addNoter",1454,"removeNoter",860,"createInstance",239,"dispose",3042)
function refreshUI(a)a:closeMenu()if a._data==nil or a._data.name==nil then a.panel_invite:setVisible(true)a.panel_playerInfo
:setVisible(false)else a.panel_invite:setVisible(false)a.panel_playerInfo:setVisible(true)a.lb_name:setText(string.format(
"%s.S%d",a._data.name,a._data.server_id%10000))if a._data.guild_name==""then a.lb_legion:setText(lang("ui_2017"))else a.
lb_legion:setText(a._data.guild_name)end a.lb_fightForce:setText(g.util.dealNumToWanStr(a._data.fight_force))local b=HeadIcon
:new()local c={utid=a._data.utid,size=80,quality=a._data.quality,fashionId=a._data.dress_id,frameId=a._data.avatar}b:setData(
c)b:setAnchorPoint(ccp(0.5,0.5))a.panel_head:addChild(b)b:setPosition(ccp(0,0))a._tempWidgetTable[1]=b end end function
setData(a,b,c)a._data=b or{}a._index=c a:refreshUI()end _B(_M,"regBtnTouchEvent",6139)function openMenu(a)a._showManageMenu=
true a.img_manage:setVisible(a._showManageMenu)end function closeMenu(a)a._showManageMenu=false a.img_manage:setVisible(a.
_showManageMenu)end end)_R("game/modules/legionCrossFreight/component/LegionCrossFreightCart",function(...)module(...,_SU
"BaseUI",_PS)EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")LegionCrossFreightProxy=_RM
"legionCrossFreight.LegionCrossFreightProxy"RES_PERSONAL="crossServer_robGrain_single"RES_MULTI=
"crossServer_robGrain_multiple"_B(_M,"ctor",6175,"dataReady",814,"initUI",7468,"addNoter",2,"removeNoter",2,"createInstance",
239,"dispose",3978,"touchCartCallback",6634)function setData(a,b,c)a.data=b a.index=c if a.data.isMine==nil then a.data.
isMine=a.data.is_mine or false end a.dbData=a._dataClass._cartDbReader:getRowById(a.data.cart_tid)a.nameLab:setText(string.
format("%s",tostring(a.data.name or a.data.uname or "")))local d=lang("translate_3939")local e=lang("translate_3940")if a.data.guild_name then d=a.data.
guild_name end if a.data.platform_name then e=a.data.platform_name end a.lb_legion:setText(string.format("%s",d))local f=a.
dbData.cart_color[1]a.nameLab:setColor(ccc3(f[1],f[2],f[3]))a.lb_legion:setColor(ccc3(f[1],f[2],f[3]))a.nameBg:setVisible(a.
dbData.type==5)a.img_legionBg:setVisible(a.dbData.type==5)local g,h=a.dbData.cart_size[1],a.dbData.cart_size[2]local i=""
local j=""local k=a._dataClass:getCartConfigDataById(a.data.cart_tid)local l=a._dataClass:getCartConfigDataById(a.data.
cart_tid).type if k.cartType<2 then i="robGrainCart_single"j=RES_PERSONAL..l elseif k.cartType==4 then i="robGrainCart_more"j
="crossServer_robGrain_treasure"else i="robGrainCart_more"j=RES_MULTI..l end Logger.showTrace("镖车资源："..j)local m=
EffectSpineSprite:new(j,j)local n=m:getSize()local o=m:getContentSize()a.touchPnl:setSize(CCSize(o.width,o.height*0.8))a.
cartPnl:addChild(m)if a.data.cart_tid<6 then m:setAnchorPoint(ccp(0.5,0))m:setPosition(ccp(0,0))else m:setAnchorPoint(ccp(
0.85,0.1))m:setPosition(ccp(0,0))end m:playAnimation("LIHUI",true)a.cartSpine=m a:showRobArmature()end _B(_M,"refreshRobTime"
,2,"regBtnTouchEvent",6139)function setFather(a,b,c)a.robGrainScene=b a.parent=c end _B(_M,"setSelected",939,"setFilter",4993
,"hide",1691,"showProgress",7005,"showRobArmature",7759,"setRunInfo",5411,"remove",5845,"addDrag",8028)end)_R(
"game/modules/legionCrossFreight/component/LegionCrossFreightCartInfo",function(...)module(...,seeall("lib.Class"),_PS)leader
={}defender={}passenger={[1]={},[2]={},[3]={},[4]={}}keyTable={}_B(_M,"ctor",6526,"setData",4786)end)_R(
"game/modules/legionCrossFreight/component/LegionCrossFreightWeeklyCardCell",function(...)module(...,_SU"BaseListViewCell",
_PS)_B(_M,"ctor",1015)function initLayout(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_weekCrad_cell")a:addChild(a.
panel)a.Image_icon=a.panel:getUIByName("Image_icon")a.Panel_effect=a.panel:getUIByName("Panel_effect")a.Image_mask=a.panel:
getUIByName("Image_mask")end function setData(a,b,c)super.setData(a,b,c)a.isGetState=b.isGetState a.Image_mask:setVisible(a.
isGetState==3)if a.effectSprite then a.effectSprite:dispose()a.effectSprite:removeFromParentAndCleanup(true)a.effectSprite=
nil end local d={}d.type=g.modelConst.MT_NORMALEFFECT d.motion_id="touxiangkuang_up"d.path="MagicEffect/"a.effectSprite=g.
actionDisplayManager:getActionSprite(d)a.effectSprite:playArmature("touxiangkuang_up")a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()a.effectSprite:setScale(0.6)a.effectSprite:setAnchorPoint(ccp(0.5,0.5))if a._icon then a._icon:
removeFromParentAndCleanup(true)a._icon=nil end a._icon=g.priceIconFactory:createIconByTable(b.item,g.priceTypeConst.TYPE_2,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a._icon:setAnchorPoint(ccp(0.5,0.5))a.Image_icon:addChild(a._icon)a.
Image_icon:addNode(a.effectSprite)a.effectSprite:setVisible(a.isGetState==2)end _B(_M,"dispose",5311)end)_R(
"game/modules/legionCrossFreight/component/RewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,
100,35,90}_B(_M,"ctor",5118,"setData",6176,"dispose",2938)end)_R(
"game/modules/legionCrossFreight/component/RobCartCarriageCell",function(...)module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"legionCrossFreight.component.RewardCell"HeadIconCell=_RM
"legionCrossFreight.component.HeadIconCell"HeadIcon=_RU"headIcon.headIcon"LEADER=1 PASSENGER=2 SIZE={50,60,70,80,100,35,90}
CELL_SIZE_REWARD_PASSENGER=2 CELL_SIZE_REWARD=2 CELL_SIZE_HEADICON=2 _B(_M,"ctor",6270,"initCellUI",8292)function refreshUI(a
)if a._carriageIndex==0 then a._isLeader=true else a._isLeader=false end a.img_bgLeader:setVisible(a._isLeader)a.
img_bgPassenger:setVisible(not a._isLeader)a.img_num:setVisible(not a._isLeader)a.lb_passengerNum:setVisible(not a._isLeader)
local b=a._dataClass._tempCartInfo.cart_tid local c=a._dataClass:getCartConfigDataById(b)local d local e local f if a.
_isLeader then a.img_carriage:loadTexture("gameImage/icon/"..c.icon_image..".png")a.img_carriage:setPosition(ccp(150,156))d=a
._listViewLeaderHeadIcon e=c.reward f=a._listViewLeaderReward else a.img_carriage:loadTexture("gameImage/icon/"..c.
icon_image_chexiang..".png")a.img_carriage:setPosition(ccp(123,156))local g=3 for h=1,3 do a["img_bgCarriage"..h]:setVisible(
h==g)end d=a._listViewPassengerHeadIconTab[g]e=c["drop_id"..a._carriageIndex]f=a._listViewPassengerRewardTab[g]a._proxy:
funcTip("奖励数据 "..a._carriageIndex,e)end if d then if not a._isLeader then local i={}for j=1,3 do i[j]=a.data[j]or{}
end d:resetData(i)else d:resetData(a.data)end end if f then a._proxy:funcTip("车厢奖励"..a._carriageIndex,e)if#e==1 then
if a._rewardIcon then a._rewardIcon:dispose()a._rewardIcon=nil end a._rewardIcon=RewardCell:new(CELL_SIZE_REWARD)a.
_rewardIcon:setAnchorPoint(ccp(0.5,0.5))a.panel:getUIByName("Image_3"):addChild(a._rewardIcon)a._rewardIcon:setPosition(ccp(-
2,-141))a._rewardIcon:setData(e[1])f:resetData({})else f:resetData(e)end end end _B(_M,"setData",6738,"addNoter",1,
"removeNoter",2,"dispose",7028,"createRewardCell",5877)end)_R(
"game/modules/legionCrossFreight/component/RobCartPlayerInfoItem",function(...)module(...,_SU"BaseUI",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"HeadIcon=_RU"headIcon.headIcon"function ctor(a,b,c)
super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a.
_data={}a._showDetailBtn=true a._headIcon=nil a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:
new("UI_crossServer_robGrain_detail2_cell2")a:addChild(a.panel)a.panel_head=a.panel:getUIByName("Panel_head")a.lb_name=a.
panel:getUIByName("Label_name")a.lb_legion=a.panel:getUIByName("Label_juntuan")a.lb_fightForce=a.panel:getUIByName(
"Label_zhanli")a.btn_detail=a.panel:getUIByName("Button_details")a:regBtnTouchEvent("Button_details",function()local b=a.
_dataClass._tempCartInfo local c=b.cart_tid local d=a._dataClass:getCartConfigDataById(c)a._proxy:getFormationRequest(1,d.
cartType,b.id,a._data.cross_guild_uid,b.leader.cross_guild_uid)end)end _B(_M,"addNoter",2,"removeNoter",2,"createInstance",
239,"dispose",3042)function setData(a,b,c)a._data=b or{}a._showDetailBtn=c a.lb_name:setText(string.format("%s.S%d",a._data.
name,a._data.server_id%10000))if a._data.guild_name==""then a.lb_legion:setText(lang("ui_2017"))else a.lb_legion:setText(a.
_data.guild_name)end a.lb_fightForce:setText(g.util.dealNumToWanStr(a._data.fight_force))a.btn_detail:setVisible(a.
_showDetailBtn)local d=HeadIcon:new()local e={utid=a._data.utid,size=80,quality=a._data.quality,fashionId=a._data.dress_id,
frameId=a._data.avatar}d:setData(e)a.panel_head:addChild(d)a._tempWidgetTable[1]=d end _B(_M,"regBtnTouchEvent",6139)end)_R(
"game/modules/legionCrossFreight/component/RobFormationDragSlot",function(...)module(...,_SU"DragSlot",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"_B(_M,"setIndex",578)function onTouchOverEnd(a,b,c)a:
DragToSlot(b,c)end function DragToSlot(a,b,c)local d=a.ui._data local e=a.ui._pos local f=c._data local g=c._pos
LegionCrossFreightProxy:funcTip(lang("translate_3949"),{[lang("translate_3950")]=g.." --> "..e,[lang("translate_3951")]=f.
name,[lang("translate_3952")]=d.name})c:setData(a.ui._data,2)a.ui:setData(f,2)end end)_R(
"game/modules/legionCrossFreight/component/RobFormationHeroCell",function(...)module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"HeroIconInfo=
_RS"heroIcon.HeroIconInfo"function ctor(a)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a:initCellUI()end function
initCellUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_biandui_cell_memberInfo_heroCell")a:addChild(a.panel)a.
panel_heroHead=a.panel:getUIByName("Panel_heroHead")a.lb_heroName=a.panel:getUIByName("Label_heroName")end function setData(a
,b,c)super.setData(a,b,c)local d=a.data local e=g.databaseManager.heroReader:getRowById(d.htid)local f=HeroIconInfo:new()f:
init(d)f.userInfo={}local h=BaseHeroIcon:new()h:setHeroInfo(f,60)h:setAnchorPoint(ccp(0.5,0.5))a.panel_heroHead:addChild(h)h:
refreshPlayerTitle()local i=d.evolve_level>1 and"+"..d.evolve_level or""a.lb_heroName:setText(e.name..i)a.lb_heroName:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,d
.htid))))local j,k=h:getPosition()Logger.showTrace("坐标："..j.." , "..k)end _B(_M,"addNoter",1,"removeNoter",2,"dispose",
822)end)_R("game/modules/legionCrossFreight/component/RobFormationItem",function(...)module(...,_SU"BaseUI",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"HeroIconInfo=
_RS"heroIcon.HeroIconInfo"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroCell=_RM
"legionCrossFreight.component.RobFormationHeroCell"DEF=1 ROB=2 function ctor(a,b,c)super.ctor(a)a._proxy=
LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a._pos=c a._data={}a._id=0 a
._widgetTable={}a._showManageMenu=false a:dataReady()a:setSize(CCSize(270,260))end _B(_M,"dataReady",814)function initUI(a)a.
panel=g.baseJsonUI:new("UI_crossServer_robGrain_biandui_cell_memberInfo1")a:addChild(a.panel)a.Panel_Drag=a.panel:
getUIByName("Panel_Drag")a.panel_invite=a.panel:getUIByName("Panel_invite")a.img_manage=a.panel:getUIByName(
"Image_operate_down")a.img_manage:setVisible(a._showManageMenu)a._widgetTable[DEF]={}a._widgetTable[DEF].panel_bg=a.panel:
getUIByName("Panel_bg_up")a._widgetTable[DEF].img_fightForce=a.panel:getUIByName("Image_zhanli1")a._widgetTable[DEF].
lb_fightForce=a.panel:getUIByName("Label_zhanli1")a._widgetTable[DEF].btn_details=a.panel:getUIByName("Button_details1")a.
_widgetTable[DEF].lv_hero=a.panel:getUIByName("ListView_hero1")a._widgetTable[DEF].listView=ListViewWithBaseCellAdapter:new()
a._widgetTable[DEF].listView:regUI(a._widgetTable[DEF].lv_hero,HeroCell,60,10,1,60)a._widgetTable[ROB]={}a._widgetTable[ROB].
panel_bg=a.panel:getUIByName("Panel_bg_down")a._widgetTable[ROB].img_fightForce=a.panel:getUIByName("Image_zhanli2")a.
_widgetTable[ROB].lb_fightForce=a.panel:getUIByName("Label_zhanli2")a._widgetTable[ROB].btn_details=a.panel:getUIByName(
"Button_details2")a._widgetTable[ROB].panel_invite=a.panel:getUIByName("Panel_invite")a._widgetTable[ROB].lv_hero=a.panel:
getUIByName("ListView_hero2")a._widgetTable[ROB].listView=ListViewWithBaseCellAdapter:new()a._widgetTable[ROB].listView:
regUI(a._widgetTable[ROB].lv_hero,HeroCell,60,10,1,60)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:
createTabSound())end function _creatEventTb(a)local b={}b["Button_details1"]=function()local b=a._dataClass._tempCartInfo
local c=b.cart_tid local d=a._dataClass:getCartConfigDataById(c)a._proxy:getFormationRequest(1,d.cartType,b.id,a._data.
cross_guild_uid,b.leader.cross_guild_uid)end b["Panel_invite"]=function()sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_PLAYERINFO_SHOW)if a._id~=ROB then g.alertSuspend:showAlert(lang("translate_3947"))return end a.
_proxy:getInviteListRequest(3,a._dataClass._tempCartInfo.id,a._dataClass._tempCartInfo.cart_tid,a._pos)end b[
"Button_details2"]=function()if a._showManageMenu then a:closeMenu()else sendNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_PLAYERINFO_SHOW)a:openMenu()end end b["Button_check_dowm"]=function()local b=a._dataClass.
_tempCartInfo local c=b.cart_tid local d=a._dataClass:getCartConfigDataById(c)a._proxy:getFormationRequest(2,d.cartType,b.id,
a._data.cross_guild_uid,a._dataClass._myCrossGuildUid)a:closeMenu()end b["Button_remove_down"]=function()a._proxy:funcTip(
"检查劫镖取消邀请传参",{a._data,3,a._pos})a._proxy:removeRequest(a._data,3,a._pos,function()end)a:closeMenu()end
return b end function createTabSound(a)local b={}b["Button_details1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_details2"]
=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_invite"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"addNoter",1454,
"removeNoter",860,"createInstance",239)function dispose(a)a:removeNoter()a._switchWidgetTab=nil a._proxy:clearWidgetTable(a.
_tempWidgetTable)a._tempWidgetTable=nil super:dispose()end function setData(a,b,c,d)a._id=c or a._id a._data=b or{}if d then
a._pos=d end a._proxy:funcTip(string.format("创建劫镖战斗人员信息   类型-%d 位置-%d",a._id,a._pos))a.
_widgetTable[DEF].panel_bg:setVisible(a._id==DEF)a._widgetTable[ROB].panel_bg:setVisible(a._id==ROB)local e=a._widgetTable[a.
_id]if b.name==nil then a.panel_invite:setVisible(true)a._widgetTable[a._id].lv_hero:setVisible(false)a._widgetTable[a._id].
img_fightForce:setVisible(false)a._widgetTable[a._id].lb_fightForce:setVisible(false)a._widgetTable[a._id].btn_details:
setVisible(false)a.Panel_Drag:setTouchEnabled(false)else a.panel_invite:setVisible(false)a._widgetTable[a._id].lv_hero:
setVisible(true)a._widgetTable[a._id].img_fightForce:setVisible(true)a._widgetTable[a._id].lb_fightForce:setVisible(true)a.
_widgetTable[a._id].btn_details:setVisible(not(a._data.isMe or false))a._widgetTable[a._id].lb_fightForce:setText(g.util.
dealNumToWanStr(a._data.fight_force))a._widgetTable[a._id].listView:resetData(a._data.hero_formation)a.Panel_Drag:
setTouchEnabled(true)end end _B(_M,"getData",48)function openMenu(a)if a._id~=ROB then return end a._showManageMenu=true if a
.img_manage==nil then g.alertSuspend:showAlert(string.format(lang("translate_3948"),a._id,tostring(a._pos)))else a.img_manage
:setVisible(a._showManageMenu)end end function closeMenu(a)if a._id~=ROB then return end Logger.showTrace(
"\t\t关闭操作选项 "..a._pos)a._showManageMenu=false if a.img_manage==nil then g.alertSuspend:showAlert(string.format(
lang("translate_3948"),a._id,tostring(a._pos)))else a.img_manage:setVisible(a._showManageMenu)end end end)_R(
"game/modules/legionCrossFreight/component/TreasureCartHeadIconItem",function(...)module(...,_SU"BaseUI",_PS)HeadIcon=_RU
"headIcon.headIcon"LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"function dispose(a)a._proxy=nil a.
_dataClass=nil super.dispose(a)end function ctor(a)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a:initLayout()end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_treasure_cell")a:addChild(a.panel)a.Button_delete=a.
panel:getUIByName("Button_delete")a.Button_add=a.panel:getUIByName("Button_add")a.Panel_head=a.panel:getUIByName("Panel_head"
)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b)a:delHead()a.
index=b.index a.cart_id=b.cart_id a.cross_guild_uid=b.head.cross_guild_uid if b.head and b.head.utid then a:addHead(b.head)
end end function addHead(a,b)a._icon=HeadIcon:new()local c={utid=b.utid,size=90,quality=b.quality,fashionId=b.dress_id,
frameId=b.avatar,}a._icon:setData(c)a._icon:setPosition(ccp(0,0))a.Panel_head:addChild(a._icon)a.Button_add:setVisible(false)
a.Button_delete:setVisible(true)end function delHead(a)if a._icon then a._icon:dispose()a._icon:removeFromParentAndCleanup(
true)a._icon=nil end a.Button_add:setVisible(true)a.Button_delete:setVisible(false)end function _creatEventTb(a)local b={}b[
"Button_delete"]=function()local b=function()a:delHead()end a._proxy:treasureCartUnInvite(a.cart_id,a.index,a.cross_guild_uid
,b)end b["Button_add"]=function()a:inviteList()end return b end function createTabSound(a)local b={}b["Button_delete"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function inviteList(a)local
b=function(b)local c={cart_id=a.cart_id,carriageIndex=a.index,listData=b}g.moduleManager.open(g.panelNameConst.
legionCrossFreightTreasureCartInvitePanel,c)end a._proxy:getTreasureCartInviteList(a.cart_id,a.index,b)end _B(_M,
"createInstance",239)end)_R("game/modules/legionCrossFreight/component/TreasureCartInviteCell",function(...)module(...,_SU
"BaseListViewCell",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",5515)function initCellUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_invite_item")a:addChild(a.panel)a.
profileImg=a.panel:getUIByName("Image_profile")a.nameLab=a.panel:getUIByName("Label_name")a.lvLab=a.panel:getUIByName(
"Label_lv")a.guildLab=a.panel:getUIByName("Label_clan")a.fcLab=a.panel:getUIByName("Label_fighting")a.btn_invite=a.panel:
getUIByName("Button_invite")a.btn_cancle=a.panel:getUIByName("Button_invite_cancel")a.btn_invite:setVisible(not a._isInvited)
a.btn_cancle:setVisible(a._isInvited)a:regBtnTouchEvent("Button_invite",function()local b=function()local b={hero=a.data,pos=
a._carriageIndex}sendNotification("note_legion_cross_freight_treasure_cart_invite",b)end a._proxy:treasureCartInvite(a.
cart_id,a._carriageIndex,a.data.cross_guild_uid,b)end)end _B(_M,"setData",7699,"addNoter",1,"removeNoter",2,"dispose",2712,
"createWidgetTable",3513,"regBtnTouchEvent",6139)end)_R("game/modules/legionCrossFreight/component/TreasureCartRewardCell",
function(...)module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}_B(_M,"ctor",5117,"setData",6609,"addArrow",
5604,"dispose",2938)end)_R("game/modules/legionCrossFreight/report/LegionCrossFreightReportPanel",function(...)module(...,_SU
"BasePanel",_PS)LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RobReportCell=_RM
"legionCrossFreight.report.RobReportCell"MyCartReportCell=_RM"legionCrossFreight.report.MyCartReportCell"function ctor(a,b,c)
super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a.
_curPage=1 a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_crossServer_robGrain_warReport")a:addWidget(a.panel)a:setOutSideClose(true)a.panel:getUIByName("Image_bg"):
setTouchEnabled(true)a.btn_robReport=a.panel:getUIByName("Button_war")a.btn_myCartReport=a.panel:getUIByName("Button_car")a:
initTabButtons()a.listView=a.panel:getUIByName("ListView_show")a._listView=ListViewWithBaseCellAdapter:new()a._listView:
regUI(a.listView,nil,148,10,1,750)a._listView:regCellCreater(function()local b=a._curPage local c=a._listView:
getCellByCellTypeFromPool("Cell"..b)if c~=nil then return c end if b==1 then c=RobReportCell:new()else c=MyCartReportCell:
new()end c:setCellType("Cell"..b)return c end,a)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:
createTabSound())a._curPage=1 a:refreshListView()end function initTabButtons(a)a._tabButtonList=TabButtonList:new()a.
_tabButtonList:setAllDefaultSound()local b={}b[a.btn_robReport]=function()a:refreshUI(1)end b[a.btn_myCartReport]=function()a
:refreshUI(2)end a._tabButtonList:setButtons(b)a._tabButtonList:setDefaultSelect(a.btn_robReport)end _B(_M,"addRedPoint",6530
,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2)function getName(a)return g.panelNameConst.
legionCrossFreightReportPanel end function dispose(a)a:removeNoter()a._proxy:clearWidgetTable(a._tempWidgetTable)a.
_tempWidgetTable=nil a._tabButtonList:dispose()a._listView:dispose()super:dispose()end _B(_M,"xxxCallback",2)function
refreshUI(a,b)a._curPage=b if a._curPage==1 then a._proxy:getRobReportRequest(function()a:refreshListView()end)else a._proxy:
getMyCartReportRequest(function()a:refreshListView()end)end end function refreshListView(a)local b if a._curPage==1 then b=#a
._dataClass._robReportData else b=#a._dataClass._myCartReportData end local c={}for d=1,b do c[d]=d end print(g.util:
tableToString(c),"========-++++++++++++++++++=====")a._listView:resetData(c)end _B(_M,"createWidgetTable",3512)end)_R(
"game/modules/legionCrossFreight/report/LegionCrossFreightRobChoosePanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"function ctor(a,b,c)super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.
legionCrossFreightData a._tempWidgetTable={}a._cartIdTab=c a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g
.baseJsonUI:new("UI_crossServer_robGrain_chooseCar")a:addWidget(a.panel)a:setOutSideClose(true)for b=1,3 do a["btn_cartType"
..b]=a.panel:getUIByName("Button_car"..b)end a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:refreshUI()end function _creatEventTb(a)local b={}b["Button_car1"]=function()if a._cartIdTab[1]==nil or a.
_cartIdTab[1]<0 then g.alertSuspend:showAlert(lang("translate_4069"))return end a._proxy:getCartDataRequest(a._cartIdTab[1],a
._dataClass.CART_PERSONAL)end b["Button_car2"]=function()if a._cartIdTab[2]==nil or a._cartIdTab[2]<0 then g.alertSuspend:
showAlert(lang("translate_4069"))return end a._proxy:getCartDataRequest(a._cartIdTab[2],a._dataClass.CART_LEGION)end b[
"Button_car3"]=function()if a._cartIdTab[3]==nil or a._cartIdTab[3]<0 then g.alertSuspend:showAlert(lang("translate_4069"))
return end a._proxy:getCartDataRequest(a._cartIdTab[3],a._dataClass.CART_SPECIAL)end return b end function createTabSound(a)
local b={}b["Button_car1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_car2"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_car3"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"addNoter",2,"removeNoter",2)function getName(a)return g
.panelNameConst.legionCrossFreightRobChoosePanel end _B(_M,"dispose",3042,"xxxCallback",2)function refreshUI(a)for b=1,3 do
local c=a._cartIdTab[b]if c then a["btn_cartType"..b]:setTouchEnabled(true)g.util:shader(a["btn_cartType"..b],0)else a[
"btn_cartType"..b]:setTouchEnabled(false)g.util:shader(a["btn_cartType"..b],1)end end end _B(_M,"createWidgetTable",3512)end
)_R("game/modules/legionCrossFreight/report/MyCartReportCell",function(...)module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"RewardCell=_RM
"legionCrossFreight.component.RewardCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"EffectSpineSprite=
require("game.sprite.spineSprite.EffectSpineSprite")RES_PERSONAL="crossServer_robGrain_single"RES_MULTI=
"crossServer_robGrain_multiple"_B(_M,"ctor",3567)function initCellUI(a)a.panel=g.baseJsonUI:new(
"UI_crossServer_robGrain_warReport_cell2")a:addChild(a.panel)a.panel_pos=a.panel:getUIByName("Panel_pos")a.lb_startTime=a.
panel:getUIByName("Label_status")a.lb_cartName=a.panel:getUIByName("Label_name")a.lb_state=a.panel:getUIByName(
"Label_army_group_des")a.listView=a.panel:getUIByName("ListView_reward")a._listView=ListViewWithBaseCellAdapter:new()a.
_listView:regUI(a.listView,nil,80,16,1,80)a._listView:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool(
"RewardCell")if b~=nil then return b end b=RewardCell:new(4)b:setCellType("RewardCell")return b end,a)a.img_cart=ImageView:
create()a.img_cart:loadTexture("gameImage/icon/crossServer_robGrain/self51.png")a.img_cart:setScale(0.6)a.img_cart:
setAnchorPoint(ccp(0.5,0.5))a.panel_pos:addChild(a.img_cart)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(
a:createTabSound())end _B(_M,"_creatEventTb",533,"createTabSound",533)function setData(a,b,c)super.setData(a,b,c)a._index=b a
.data=a._dataClass._myCartReportData[a._index]if a.data==nil then return end local d=a._dataClass:getCartConfigDataById(a.
data.cart_tid)local e="gameImage/icon/"..d.icon_image..".png"a.img_cart:loadTexture(e)a.img_cart:setScale(0.6)a.lb_cartName:
setText(d.name)local f=g.timeUtil:getDateByTime(a.data.start_time)for h,i in pairs(f)do if type(i)=="number"and i<10 then f[h
]=tostring("0"..i)else f[h]=tostring(i)end end a.lb_startTime:setText(string.format("%s.%s.%s %s:%s:%s",f.year,f.month,f.day,
f.hour,f.min,f.sec))if a.data.rob_num==0 then a.lb_state:setText(lang("ui_4546"))a.lb_state:setColor(ccc3(50,205,50))else a.
lb_state:setText(string.format(lang("translate_4068"),a.data.rob_num))a.lb_state:setColor(ccc3(0xd3,0x37,0x37))end a.
_listView:resetData(a.data.remain_reward or{})end _B(_M,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513)
end)_R("game/modules/legionCrossFreight/report/RobReportCell",function(...)module(...,_SU"BaseListViewCell",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"EffectSpineSprite=require(
"game.sprite.spineSprite.EffectSpineSprite")RES_PERSONAL="crossServer_robGrain_single"RES_MULTI=
"crossServer_robGrain_multiple"RESULT_STR={lang("translate_4070"),lang("translate_4071"),lang("translate_4072"),lang(
"translate_4073")}DEF_SUC=1 DEF_FAIL=2 ROB_SUC=3 ROB_FAIL=4 _B(_M,"ctor",3567,"initCellUI",7792,"_creatEventTb",6805,
"createTabSound",3372,"setData",8193,"addNoter",1,"removeNoter",2,"dispose",3559,"initRobInfo",8370,"createWidgetTable",3513)
end)_R("game/modules/legionCrossFreight/rob/LegionCrossFreightCartDetailPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"RewardCell=_RM
"legionCrossFreight.component.RewardCell"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"HeroIconInfo=_RS"heroIcon.HeroIconInfo"function ctor(a,b,
c)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a.
_initData=c or a._dataClass._tempCartInfo if type(a._initData)~="table"or not a._initData.cart_tid then a:abortCtor()return end a._proxy:funcTip("目标镖车数据 self._initData",a._initData)a._listView=nil a.
_isFreightEnd=false a._isRobCd=false a._cartType=0 a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.
baseJsonUI:new("UI_crossServer_robGrain_cart_detail_panel")a:addWidget(a.panel)a:setOutSideClose(true)a.panel:getUIByName(
"Image_17"):setTouchEnabled(true)a.img_profile=a.panel:getUIByName("Image_profile")a.ownerNameLab=a.panel:getUIByName(
"Label_ownerName")a.ownerFcPnl=a.panel:getUIByName("Panel_ownerFighting")a.ownerLvLab=a.panel:getUIByName("Label_ownerLv")a.
ownerLvLab:setVisible(false)a.ownerGuildLab=a.panel:getUIByName("Label_ownerClan")a.img_sameLegion=a.panel:getUIByName(
"Image_sameGroup")a.ownerFcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)a.ownerFcPnl:addChild(a.ownerFcLab)a.
lb_quality=a.panel:getUIByName("Label_quality")a.lb_time=a.panel:getUIByName("Label_time")a.freightTimerAdapter=
LessTimeLabelAdapter:new()a.freightTimerAdapter:regInfo(a.lb_time,nil,nil,freightTimeEndCallback,a)a.robBtn=a.panel:
getUIByName("Button_details")a.robLab=a.panel:getUIByName("Label_rob")g.util.addLabelStrokeHex(a.robLab,"82240f",1)a.
robTimerLab=LessTimeLabelAdapter:new()a.robTimerLab:regInfo(a.robLab,nil,nil,robCdTimeEndCallback,a)a.lb_remainNum=a.panel:
getUIByName("Label_loot")a.panel_multi=a.panel:getUIByName("Panel_more")a.panel_personal=a.panel:getUIByName("Panel_self")a.
Panel_yabiao=a.panel:getUIByName("Panel_yabiao")a.Panel_treasureButton=a.panel:getUIByName("Panel_treasureButton")a.
Button_rob=a.panel:getUIByName("Button_rob")a.Button_share=a.panel:getUIByName("Button_share")a.Label_treasureRob=a.panel:
getUIByName("Label_treasureRob")a.Label_share=a.panel:getUIByName("Label_share")a.Image_yabiao=a.panel:getUIByName(
"Image_yabiao")a.Label_heroName=a.panel:getUIByName("Label_heroName")a.Image_chengkebg=a.panel:getUIByName("Image_chengkebg")
a.Label_des_jiebiao=a.panel:getUIByName("Label_des_jiebiao")a.treasureRobTimerLab=LessTimeLabelAdapter:new()a.
treasureRobTimerLab:regInfo(a.Label_treasureRob,nil,nil,treasureRobCdTimeEndCallback,a)a.Panel_yabiaoFighting=a.panel:
getUIByName("Panel_yabiaoFighting")a.yabiaoFcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)a.
Panel_yabiaoFighting:addChild(a.yabiaoFcLab)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_reward"),nil,80,10,1,80)a._listView:regCellCreater(function()local b=a._listView:
getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(4)b:setCellType("RewardCell")return b end
,a)a:regBtnTouchEvent("Button_details",function()if a._isRobCd and(not a._initData.is_same_legion)then g.alertSuspend:
showAlert(lang("translate_3973"))return end if a._dataClass._tempCartType==a._dataClass.CART_PERSONAL then if a._initData.
is_same_legion then g.alertSuspend:showAlert(lang("translate_3967"))return else a._proxy:robRequest(1,a._initData.id)end else
local b=g.timeManager:getServerTime()local c=a._initData.end_time-b if c<=1 then a:freightTimeEndCallback()return end g.
moduleManager.open(g.panelNameConst.legionCrossFreightRobDetailPanel)a:close()end end,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)
a:regBtnTouchEvent("Button_rob",function()a:treasureRob()end,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)a:regBtnTouchEvent(
"Button_share",function()a:treasureShare()end,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)a:refreshUI()end function treasureRob(a)
if a._isRobCd and(not a._initData.is_same_legion)then g.alertSuspend:showAlert(lang("translate_3973"))return end local b=g.
timeManager:getServerTime()local c=a._initData.end_time-b if c<=1 then a:freightTimeEndCallback()return end local d=function(
)a:close()end a._proxy:robTreasureCart(a._initData.id,d)end function treasureShare(a)if a._initData.is_same_legion then g.
alertSuspend:showAlert(lang("translate_3971"))return end local b=g.timeManager:getServerTime()if b>=a._initData.end_time then
a:freightTimeEndCallback()return end a._proxy:shareRequest(a._initData.guild_name,a._initData.leader.name,a._initData.leader.
quality,a._initData.id,a._initData.cart_tid)end _B(_M,"addNoter",2,"removeNoter",2)function getName(a)return g.panelNameConst
.legionCrossFreightCartDetailPanel end function dispose(a)a:removeNoter()a._proxy:clearWidgetTable(a._tempWidgetTable)a.
_tempWidgetTable=nil a._listView:dispose()a.freightTimerAdapter:dispose()a.freightTimerAdapter=nil a.robTimerLab:dispose()a.
robTimerLab=nil a.treasureRobTimerLab:dispose()a.treasureRobTimerLab=nil a._dataClass._isInRobPanel[1]=false super:dispose()
end function freightTimeEndCallback(a)a.lb_time:setText(g.timeUtil:getTimeString(0))end function robCdTimeEndCallback(a)
Logger.showTrace("劫镖行为冷却结束")a._isRobCd=false if a._cartType==a._dataClass.CART_PERSONAL then a.robLab:
setText(lang("ui_4509"))else a.robLab:setText(lang("ui_2452"))end if a._isFreightEnd then return end g.util:shader(a.robBtn,0
,true)end function treasureRobCdTimeEndCallback(a)a._isRobCd=false a.Label_treasureRob:setText(lang("ui_4509"))if a.
_isFreightEnd then return end g.util:shader(a.Button_rob,0,true)end function refreshUI(a)local b=a._initData local c=a.
_dataClass:getCartConfigDataById(a._initData.cart_tid)if c.cartType==a._dataClass.CART_PERSONAL or c.cartType==a._dataClass.
CART_TREASURE and b.leader.cross_guild_uid==a._dataClass._myCrossGuildUid then a.img_sameLegion:loadTexture(g.resPathConst.
UiSource.."crossServer_robGrain/crossServer_robGrain_icon21.png")else a.img_sameLegion:loadTexture(g.resPathConst.UiSource..
"crossServer_robGrain/crossServer_robGrain_icon19.png")end a.img_sameLegion:setVisible(b.is_same_legion)local d=b.leader
local e,f=a:createHeadIcon(a.img_profile,2,d.utid,d.quality,d.dress_id,d.avatar)table.insert(a._tempWidgetTable,e)table.
insert(a._tempWidgetTable,f)a.ownerNameLab:setText(string.format("%s.S%d",d.name,d.server_id%10000))a.ownerNameLab:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))a.ownerFcLab:setText(g.util.dealNumToWanStr(d.fight_force))if d.
guild_name==""then a.ownerGuildLab:setText(lang("ui_2017"))else a.ownerGuildLab:setText(d.guild_name)end a.lb_quality:
setText(c.cart_quality)local h=a._dataClass._configDbReader:getRowById(1)local i=h.grainCar_loot_num-b.rob_num a.lb_remainNum
:setText(string.format("%d/%d",i,h.grainCar_loot_num))local j=b.defender if#j==1 then a.panel:getUIByName("Label_des"):
setText(lang("ui_4907"))a._cartType=a._dataClass.CART_PERSONAL a.panel_personal:setVisible(true)a.panel_multi:setVisible(
false)a.Panel_treasureButton:setVisible(false)a.Panel_yabiao:setVisible(false)for k=1,5 do a.panel:getUIByName("Image_hero"..
k):setVisible(false)end for l=1,5 do local m=j[1].hero_formation[l]if m~=nil then a:createFormationHeroIcon(l,m)end end
elseif a._dataClass:getCartConfigDataById(a._initData.cart_tid).cartType==4 then a._cartType=a._dataClass.CART_TREASURE a.
panel_personal:setVisible(false)a.panel_multi:setVisible(false)a.Panel_treasureButton:setVisible(true)a.Panel_yabiao:
setVisible(true)a.robBtn:setVisible(false)local n=b.defender local o=a:createHeadIcon(a.Image_yabiao,2,n.utid,n.quality,n.
dress_id,n.avatar)table.insert(a._tempWidgetTable,o)local p=b.passenger local q=0 for r,s in pairs(p)do if s[1]then local t,u
=a:createHeadIcon(a.Image_chengkebg,2,s[1].utid,s[1].quality,s[1].dress_id,s[1].avatar)t:setPosition(ccp(80*q+40,0))u:
setPosition(ccp(80*q+40,0))table.insert(a._tempWidgetTable,t)q=q+1 end end a.peopleNum=q+1 a.Label_heroName:setText(string.
format("%s.S%d",n.name,n.server_id%10000))a.Label_heroName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(n.quality)
))a.yabiaoFcLab:setText(g.util.dealNumToWanStr(n.fight_force))else a.panel:getUIByName("Label_des"):setText(lang("ui_4529"))a
._cartType=a._dataClass.CART_LEGION a.panel_personal:setVisible(false)a.panel_multi:setVisible(true)a.Panel_treasureButton:
setVisible(false)a.Panel_yabiao:setVisible(false)for v=1,3 do local w=a.panel:getUIByName("Label_action"..v)if j[v]==nil then
w:setVisible(false)else w:setVisible(true)w:setText(g.util.dealNumToWanStr(j[v].fight_force))end end end local x=a._dataClass
:getRobRewardByIdAndNum(a._initData.cart_tid,a._initData.rob_num,a._initData.reward_refresh_id,a.peopleNum)a._listView:
resetData(x)local y=c.rob_reward/100 a.Label_des_jiebiao:setText(string.format(lang("translate_4356"),y,"%"))a:
refreshBtnState()a._dataClass._isInRobPanel[1]=true end function refreshBtnState(a)local b=a._dataClass:
getCartConfigDataById(a._initData.cart_tid).cartType if a._initData.isMine or(b==1 and a._initData.is_same_legion)then a.
panel:getUIByName("Label_rob"):setVisible(false)a.robBtn:setVisible(false)a.Panel_treasureButton:setVisible(false)end local c
=a._dataClass._configDbReader:getRowById(1)if a._initData.rob_num>=c.grainCar_loot_num and(not a._initData.is_same_legion)
then g.alertSuspend:showAlert(lang("translate_3919"))Logger.showTrace("\t该镖车已无可被劫镖次数3"
)sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,a._initData.id)a._dataClass:clearTempCartInfo()a:close()
return end local d=g.timeManager:getServerTime()local e=a._initData.end_time-d if e<=1 then a:freightTimeEndCallback()return
end a.freightTimerAdapter:setLessTime(e)if(d-a._dataClass._lastRobTime)>=c.grainWar_cd or a._initData.is_same_legion then a.
_isRobCd=false a:robCdTimeEndCallback()a:treasureRobCdTimeEndCallback()else a._isRobCd=true local f=c.grainWar_cd-(d-a.
_dataClass._lastRobTime)a.robTimerLab:setLessTime(math.max(0,f))g.util:shader(a.robBtn,1,true)a.treasureRobTimerLab:
setLessTime(math.max(0,f))g.util:shader(a.Button_rob,1,true)end if a._cartType==a._dataClass.CART_PERSONAL then a.robLab:
setText(lang("ui_4509"))else a.robLab:setText(lang("ui_2452"))end end _B(_M,"regBtnTouchEvent",6139)function createHeadIcon(a
,b,c,d,e,f,h)local i={50,60,70,80,100,35,90}local j=i[c]local k=g.userHeadManager:getUserHead(nil,nil,j,j,d,nil,e,f)if k~=nil
then k:setAnchorPoint(CCPoint(0.5,0.5))b:addNode(k)else Logger.showTrace("创建头像失败")end local l=g.priceIconFactory:
createIconById(g.priceTypeConst.HEAD_FRAME,h,nil,c)if l then l:setHeadFrameId(h,j)l:setAnchorPoint(CCPoint(0.5,0.5))b:
addChild(l)else Logger.showTrace("创建头像框失败 avatar="..h)end return k,l end function createFormationHeroIcon(a,b,c
)local d=a.panel:getUIByName("Image_hero"..b)d:setVisible(false)local e=a.panel:getUIByName("Label_heroName"..b)local f=c if
f and f.htid then d:setVisible(true)local h=g.databaseManager.heroReader:getRowById(f.htid)local i=HeroIconInfo:new()i:init(f
)local j=BaseHeroIcon:new()j:setHeroInfo(i,60)d:addChild(j)local k=f.evolve_level>1 and"+"..f.evolve_level or""e:setVisible(
true)e:setText(h.name..k)e:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:
getPriceQualityByTypeAndID(g.priceTypeConst.HERO,f.htid))))else Logger.showTrace("阵容位置空缺："..b)end end end)_R(
"game/modules/legionCrossFreight/rob/LegionCrossFreightRobDetailPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RobCartPlayerInfoItem=_RM
"legionCrossFreight.component.RobCartPlayerInfoItem"RobCartCarriageCell=_RM"legionCrossFreight.component.RobCartCarriageCell"
function ctor(a,b,c)super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a.
_tempWidgetTable={}a._initData=c or a._dataClass._tempCartInfo if type(a._initData)~="table"or not a._initData.cart_tid then a:abortCtor()return end a._proxy:funcTip("目标镖车数据 self._initData",a.
_dataClass._tempCartInfo)a._listView=nil a._timerId=-1 a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.
baseJsonUI:new("UI_crossServer_robGrain_detail2")a:addWidget(a.panel)a.lb_name=a.panel:getUIByName("Label_name")a.
lb_legionName=a.panel:getUIByName("Label_juntuan")a.lb_fc=a.panel:getUIByName("Label_zhanli")for b=1,3 do local c=
RobCartPlayerInfoItem:new()local d=a.panel:getUIByName("Panel_"..b)d:addChild(c)a._tempWidgetTable[b]=c local e={}e.panelPos=
{d:getPosition()}e.itemPos={c:getPosition()}a._proxy:funcTip("押镖人员信息位置检查",e)end a.lv_carriage=a.panel:
getUIByName("ListView_grain")a.lv_carriage:setPosition(ccp(-10,-270))a._listView=ListViewWithBaseCellAdapter:new()a._listView
:regUI(a.lv_carriage,RobCartCarriageCell,230,-7,1,320)a:regBtnTouchEvent("Button_back",function()a:close()end)a:
regBtnTouchEvent("Button_refresh",function()if a._initData.is_same_legion then g.alertSuspend:showAlert(lang("translate_3971"
))return end local b=g.timeManager:getServerTime()if b>=a._initData.end_time then a:freightTimeEndCallback()return end a.
_proxy:shareRequest(a._initData.guild_name,a._initData.leader.name,a._initData.leader.quality,a._initData.id,a._initData.
cart_tid)end)a:regBtnTouchEvent("Button_confirm",function()if a._initData.is_same_legion then g.alertSuspend:showAlert(lang(
"translate_3967"))return end local b=g.timeManager:getServerTime()if b>=a._initData.end_time then a:freightTimeEndCallback()
return end if a._dataClass._remainNum.rob<=0 then g.alertSuspend:showAlert(lang("translate_3972"))return end local c=a.
_initData.cart_tid local d=a._initData.id a._proxy:robCheckRequest(c,d,function(a,b)if a then g.moduleManager.open(g.
panelNameConst.legionCrossFreightRobFormationPanel,b)else end end)end)a:refreshUI()end _B(_M,"addNoter",2,"removeNoter",2)
function getName(a)return g.panelNameConst.legionCrossFreightRobDetailPanel end function dispose(a)a:removeNoter()a._listView
:dispose()a._listView=nil a._proxy:clearWidgetTable(a._tempWidgetTable)a._tempWidgetTable=nil a._dataClass._isInRobPanel[2]=
false super:dispose()end _B(_M,"freightTimeEndCallback",2701,"_onTimerHandler",2,"_onTimerComplete",2547)function refreshUI(a
)local b=g.timeManager:getServerTime()if b>=a._initData.end_time then a:freightTimeEndCallback()return end a.panel:
getUIByName("Image_sameGroup"):setVisible(a._initData.is_same_legion)local c=a._initData.leader a.lb_name:setText(string.
format("%s.S%d",c.name,c.server_id%10000))a.lb_legionName:setText(c.guild_name)a.lb_fc:setText(g.util.dealNumToWanStr(c.
fight_force))local d=false for e=1,3 do local f=a._initData.defender[e]if f then a._tempWidgetTable[e]:setVisible(true)a.
_tempWidgetTable[e]:setData(f,true)else a._tempWidgetTable[e]:setVisible(false)d=true end end local h={4,3,2,1,0}a._listView:
resetData(h)a._dataClass._isInRobPanel[2]=true end _B(_M,"regBtnTouchEvent",6139)end)_R(
"game/modules/legionCrossFreight/rob/LegionCrossFreightRobFormationPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"RobFormationDragSlot=_RM
"legionCrossFreight.component.RobFormationDragSlot"RobCartPlayerInfoItem=_RM
"legionCrossFreight.component.RobCartPlayerInfoItem"RobFormationItem=_RM"legionCrossFreight.component.RobFormationItem"
DragManager=require("game.manager.DragManager")function ctor(a,b,c)super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=LegionCrossFreightProxy:ins()a.
_dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a._initData=a._dataClass._tempCartInfo a._proxy:funcTip(
"目标镖车数据 self._dataClass._tempCartInfo",a._initData)a._myData=c a._cartLeaderWidgetTable={}a._robLeaderWidgetTable
={}a._defenderPanelTable={}a._robberPanelTable={}a._defenderTable={}a._robberTable={}a.dragSlots={}a._timerId=-1 a:dataReady(
)end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_biandui")a:addWidget(a.panel)a
._cartLeaderWidgetTable.panel=a.panel:getUIByName("Panel_escort")a._cartLeaderWidgetTable.name=a.panel:getUIByName(
"Label_name1")a._cartLeaderWidgetTable.legionName=a.panel:getUIByName("Label_juntuan1")a._cartLeaderWidgetTable.fc=a.panel:
getUIByName("Label_zhanli1")a._robLeaderWidgetTable.panel=a.panel:getUIByName("Panel_rob")a._robLeaderWidgetTable.name=a.
panel:getUIByName("Label_name2")a._robLeaderWidgetTable.legionName=a.panel:getUIByName("Label_juntuan2")a.
_robLeaderWidgetTable.fc=a.panel:getUIByName("Label_zhanli2")a.panel_leader=a.panel:getUIByName("Panel_escort")a.panel_robber
=a.panel:getUIByName("Panel_rob")for b=1,3 do a._defenderPanelTable[b]=a.panel:getUIByName("Panel_top"..b)a._robberPanelTable
[b]=a.panel:getUIByName("Panel_down"..b)a._defenderTable[b]=RobFormationItem:new(b)a._robberTable[b]=RobFormationItem:new()a.
_defenderPanelTable[b]:addChild(a._defenderTable[b])a._robberPanelTable[b]:addChild(a._robberTable[b])a._defenderTable[b]:
setData(a._initData.defender[b],1,b)if b==1 then local c={}c.name=g.mainData.userdata.uname c.fight_force=a._myData.
fight_force or 5 c.level=g.mainData.userdata.level c.server_id=g.mainData.userdata.server_id c.cross_guild_uid=a._myData.
cross_guild_uid c.utid=g.mainData.userdata.utid c.dress_id=g.mainData.userdata.dress_id c.avatar=g.mainData.userdata.
avatar_id c.hero_formation=a._myData.hero_formation c.isMe=true a._robberTable[b]:setData(c,2,b)else a._robberTable[b]:
setData({},2,b)end a:_addSlotEventFunc(a._robberTable[b])end a.panel:addEvent(a:_creatEventTb())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:initDragSlot()a:refreshUI()end function _creatEventTb(a)local b={}b["Button_back"]
=function()a:close()end b["Button_confirm"]=function()if a._initData.is_same_legion then g.alertSuspend:showAlert(lang(
"translate_3967"))return end local b=g.timeManager:getServerTime()if b>=a._initData.end_time then a:freightTimeEndCallback()
return end local c={}local d={}local e={}for f=1,3 do local h=a._robberTable[f]._data if h.cross_guild_uid then local i=h.
cross_guild_uid local j=h.name local k=g.util.dealNumToWanStr(h.fight_force)local l=#h.hero_formation c[f]=h.cross_guild_uid
d[f]={["id"]=i,["name"]=j,["fc"]=k,["heroNum"]=l}else g.alertSuspend:showAlert(lang("translate_3968"))return end h=a.
_defenderTable[f]._data if h.cross_guild_uid then local m=h.cross_guild_uid local n=h.name local o=g.util.dealNumToWanStr(h.
fight_force)local p=#h.hero_formation e[f]={["id"]=m,["name"]=n,["fc"]=o,["heroNum"]=p}end end a._proxy:funcTip(
"多人劫镖出场顺序",{d,e})a._proxy:robRequest(2,a._initData.cart_tid,c)end return b end function createTabSound(a)
local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b
end function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_ROB,a.changeRobberCallback,a
)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,a.removeInviteCallback,a)end function removeNoter(a
)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_ROB,a)removeNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,a)end function getName(a)return g.panelNameConst.legionCrossFreightRobFormationPanel
end function dispose(a)a:removeNoter()a._proxy:clearWidgetTable(a._tempWidgetTable)a._tempWidgetTable=nil a._proxy:
clearWidgetTable(a._defenderTable)a._defenderTable=nil a._proxy:clearWidgetTable(a._robberTable)a._robberTable=nil
DragManager:ins():clearSlotList()a._dataClass._isInRobPanel[3]=false super:dispose()end function changeRobberCallback(a,b)
local c=b.data local d=c.carriageIndex local e=c.playerData a._robberTable[d]:setData(e,2)end function removeInviteCallback(a
,b)local c=b.data local d=c.carriageIndex if c.inviteType==a._dataClass.INVITE_ROB then a._proxy:funcTip(
"取消劫镖邀请 - "..d)a._robberTable[d]:setData({},2,d)end end _B(_M,"freightTimeEndCallback",2701,"_onTimerHandler",2,
"_onTimerComplete",2547)function initDragSlot(a)for b,c in ipairs(a._robberTable)do local d=a:creatDragSlot(c,b)table.insert(
a.dragSlots,d)end end function creatDragSlot(a,b,c)local d=RobFormationDragSlot:new()local e=a.panel:convertToWorldSpace(ccp(
0,0))d:setOffset(e.x>0)d:regUI(b)d:setIndex(c)return d end function refreshUI(a)local b=g.timeManager:getServerTime()if b>=a.
_initData.end_time then a:freightTimeEndCallback()return end Logger.showTrace("\t创建车头玩家信息")local c=a.
_initData.leader local d,e=a:createHeadIcon(a._cartLeaderWidgetTable.panel,4,c.utid,c.quality,c.dress_id,c.avatar)table.
insert(a._tempWidgetTable,d)table.insert(a._tempWidgetTable,e)a._cartLeaderWidgetTable.name:setText(c.name)a.
_cartLeaderWidgetTable.name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))a._cartLeaderWidgetTable.
legionName:setText(c.guild_name or lang("translate_3929"))a._cartLeaderWidgetTable.fc:setText(g.util.dealNumToWanStr(c.
fight_force))Logger.showTrace("\t创建劫镖发起玩家信息")local f=g.mainData.herosData:getMajorHeroInfo():getQuality()
local h,i=a:createHeadIcon(a._robLeaderWidgetTable.panel,4,g.mainData.userdata.utid,f,g.mainData.userdata.dress_id,g.mainData
.userdata.avatar)table.insert(a._tempWidgetTable,h)table.insert(a._tempWidgetTable,i)a._robLeaderWidgetTable.name:setText(g.
mainData.userdata.uname)a._robLeaderWidgetTable.name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f)))local j=g.
mainData.legionCrossServerData._info_data if j==nil then a._robLeaderWidgetTable.legionName:setText("")else a.
_robLeaderWidgetTable.legionName:setText(j.guild_name or lang("translate_3970"))end a._robLeaderWidgetTable.fc:setText(g.util
.dealNumToWanStr(a._myData.fight_force))a._dataClass._isInRobPanel[3]=true end function _addSlotEventFunc(a,b)local function
c(c,d)if d==TOUCH_EVENT_BEGAN then a.fix=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))for e=1,3 do a.
_robberTable[e]:closeMenu()end local f=a:creatDragTemp(b._data,b._id,b._pos)f:setOpacity(255*0.8)DragManager:ins():
setSourceUI(b)DragManager:ins():addItem(f)DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))DragManager:ins():
checkTouchOverSlot()elseif d==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(61)DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()elseif d==TOUCH_EVENT_MOVED then local g=c:getParent()local h=tolua.cast(c:getTouchMovePos(),
"CCPoint")local i=ccp(h.x-a.fix.x,h.y-a.fix.y)DragManager:ins():moveItem(i)DragManager:ins():checkTouchOverSlot()elseif d==
TOUCH_EVENT_CANCELED then AudioEngine.playEffectByID(61)DragManager:ins():checkTouchOverSlotEnd()DragManager:ins():
removeItem()end end b.Panel_Drag:addTouchEventListener(c)end function creatDragTemp(a,b,c,d)a._proxy:funcTip(
"创建临时拖拽对象",{c,d})local e=RobFormationItem:new()e:setData(b,c,0)e:setAnchorPoint(CCPoint(0,0))e:setScale(0.9)
return e end function createHeadIcon(a,b,c,d,e,f,h)local i={50,60,70,80,100,35,90}local j=i[c]local k=g.userHeadManager:
getUserHead(nil,nil,j,j,d,nil,e,f)if k~=nil then k:setAnchorPoint(CCPoint(0,0))b:addNode(k)else Logger.showTrace(
"创建头像失败")end local l=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h,nil,c)if l then l:
setHeadFrameId(h,j)l:setAnchorPoint(CCPoint(0.5,0.5))b:addChild(l)l:setPosition(ccp(j/2,j/2))else Logger.showTrace(
"创建头像框失败 avatar="..tostring(h))end return k,l end end)_R(
"game/modules/legionCrossFreight/rob/TeamRobReportInfo",function(...)module(...,seeall("game.gamedata.LegionBattleReportData"
),_PS)_B(_M,"getNeedTeamInfoByData",7872)function initTeamInfo(a,b,c,d,e)if not b or not c or not d then return end a:
initTeamDataByCity(b)local f,g=a:getNeedTeamInfoByData(d)if e then a._defend_team_info[b][c]=f a._defend_team_key[b][c]=g
else a._attack_team_info[b][c]=f a._attack_team_key[b][c]=g end end _B(_M,"getStreakDataByCityAndRound",103,
"getAttackUserRankByUid",6095,"getDefendUserRankByUid",6096,"sortTeamFunc",5009)end)_R(
"game/modules/legionCrossFreight/rob/TeamRobReportProxy",function(...)module(...,_SC"BaseProxy",_PS)TeamRobReportInfo=_RM
"legionCrossFreight.rob.TeamRobReportInfo"CITY_ID=1 ROUND=1 fightEndData={}replayData={}_B(_M,"ins",951)function parseData(a,
b,c)local d=b a.replayData=b local e={}for f,g in pairs(d["attack_team"].va_member)do e[tonumber(f)]=g end d["attack_team"].
va_member=e local h={}for i,j in pairs(d["defend_team"].va_member)do h[tonumber(i)]=j end d["defend_team"].va_member=h a:
funcTip("劫镖队伍 attack_team",d.attack_team)a:funcTip("押镖队伍 defend_team",d.defend_team)a._city_id=CITY_ID a.
_round=ROUND a.battleReporteData=TeamRobReportInfo:new()a.battleReporteData:initTeamInfo(a._city_id,a._round,d["attack_team"]
)a.battleReporteData:initTeamInfo(a._city_id,a._round,d["defend_team"],true)a.battleReporteData:setAttackInfo(a._city_id,a.
_round,d["atkRet"])a:setFightEndData(d,c)end function setFightEndData(a,b,c)a.fightEndData={}local d={}for e,f in ipairs(b[
"atkRet"])do local g=f[6]a:funcTip("战斗轮次 - "..e,{g})d[g]=d[g]or 0 d[g]=d[g]+1 end a.fightEndData["winNumMap"]=d a:
funcTip("胜者统计",a.fightEndData.winNumMap)local h=b["winnerTeam"]a.fightEndData["winnerTeam"]=h if(b["attack_team"][
"tid"]==h)then a.fightEndData.iWin=true a.fightEndData["team_win"]=b["attack_team"]a.fightEndData["team_lose"]=b[
"defend_team"]else a.fightEndData.iWin=false a.fightEndData["team_win"]=b["defend_team"]a.fightEndData["team_lose"]=b[
"attack_team"]end a.fightEndData.isReport=b.isReport a.fightEndData.reward=c or{}end _B(_M,"getCityId",45,"getRound",68,
"getMaxFightNum",2970,"getFightEndData",81)function getReplayData(a)return a.replayData end _B(_M,"getUserInfoByUid",2885,
"getUserInfoByIndex",2884,"getTeamNumber",2313,"getTeamKey",2784,"getStreakNumberByUid",3744,"getStreakData",1589,
"getShowStreakRankData",8111,"getAttackInfoByFightNum",3114,"getKillDataByUid",3115)function funcTip(a,b,c)if g.openTest then
return end local d="\t========================== 押镖多人战斗：replace ==========================\n"local e="\n\t"..
string.trim(string.split(debug.traceback("",2),"\n")[3]).."\n"d=e..d:gsub("replace",tostring(b))Logger.showTrace(d)if c and
type(c)=="table"then print(g.util:tableToString(c))Logger.showTrace(
"\t====================================================\n\n")end end end)_R(
"game/modules/legionCrossFreight/rob/TeamRobReportScene",function(...)module(...,_SM
"legionBattle.fight.report.LegionBattleReportScene",_PS)TeamRobReportProxy=_RM"legionCrossFreight.rob.TeamRobReportProxy"
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"_B(_M,"ctor",5824)function initLayout(a)super.
initLayout(a)a._img_big_rank:setVisible(false)a._img_small_rank:setVisible(false)a._lb_my_vip:setVisible(false)a.
_lb_enemy_vip:setVisible(false)a._panel:getUIByName("Image_v1"):setVisible(false)a._panel:getUIByName("Image_v2"):setVisible(
false)a._panel:getUIByName("Image_juntuandi1"):setVisible(false)a._panel:getUIByName("Image_juntuandi2"):setVisible(false)a.
_panel:getUIByName("Button_back"):setVisible(false)a._panel:getUIByName("Button_danmu"):setVisible(false)a._panel:
getUIByName("ListView_my"):setPosition(ccp(6,40))a._panel:getUIByName("ListView_enemy"):setPosition(ccp(807,40))a._panel:
getUIByName("Image_bg2"):loadTexture("gameImage/sceneBg/yewanjunying.jpg")end _B(_M,"removeNoter",2,"addNoter",2,"initData",
1028,"updateStreakLayer",2,"showFightEndPanel",6219,"getName",509,"updateUserHpInfo",8115,"upDateRound",3613,
"updateUserHeadAndNum",7728,"upDateScore",7446,"jumpHandler",3655)end)_R(
"game/modules/legionCrossFreight/rob/TeamRobResultPanel",function(...)module(...,_SU"BasePanel",_PS)LegionCrossFreightProxy=
_RM"legionCrossFreight.LegionCrossFreightProxy"CopyAccountDto=_RS"copy.CopyAccountDto"LEGION_END_TITLE=
"copy/zhandoushengliTX_hengfu_guang"LEGION_END="common/juntuanzhandouTX_jiesuan"LEGION_WIN_LIGHT=
"common/juntuanzhandouTX_jiesuan_mianbanguang"LEGION_WINEFFECT="common/juntuanzhandouTX_jiesuan_sheng"WORD_WIN=
"jsonUI/publicSource/word/public_word_juntuanshengli.png"WORD_FAIL="jsonUI/publicSource/word/public_word_juntuanshibai.png"
function ctor(a,b,c)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a.
_tempWidgetTable={}a.dto=c a.is_win=nil a:dataReady()end function dataReady(a)a:initUI()a:addNoter()a:loadRes()a:
showEndEffect()AudioEngine.playEffectByID(508)end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_crossServer_robGrain_jiesuan")a:addWidget(a.panel)a:setBlackBg()a.img_win=a.panel:getUIByName("Image_bgWin")a.img_lose=a.
panel:getUIByName("Image_bgFail")for b=1,3 do a["img_win"..b]=a.panel:getUIByName("Image_winBg"..b)a["img_lose"..b]=a.panel:
getUIByName("Image_failBg"..b)end a.img_vs=a.panel:getUIByName("Image_vs")a.panel_texiao2=a.panel:getUIByName("Panel_texiao2"
)a.panel_win=a.panel:getUIByName("Panel_win")a.panel_lose=a.panel:getUIByName("Panel_fail")a.img_loseEffect=ImageView:create(
)a.img_loseEffect:loadTexture("jsonUI/uiSource/clanBattle/clanBattle_bai.png")a.img_loseEffect:setAnchorPoint(ccp(0,1))a.
panel_lose:addChild(a.img_loseEffect)a:refreshUI()end _B(_M,"addNoter",2,"removeNoter",2)function getName(a)return g.
panelNameConst.legionCrossFreightRobResultPanel end function close(a)a:closePanelCallback()super.close(a)end function
dispose(a)a:removeNoter()a:removeRes()a._proxy:clearWidgetTable(a._tempWidgetTable)a._tempWidgetTable=nil super:dispose()end
function closePanelCallback(a)if a.dto.isReport then Logger.showTrace("\t\t关闭战斗奖励展示")if not a._dataClass.
_isInScene then g.moduleManager.backScene()g.mainData.legionCrossFreightData:enterScene()end else local b=CopyAccountDto:new(
)b.type=CopyAccountDto.TYPE_LEGION_CROSS_FREIGHT_ROB b.resource={}b.resource=a.dto.reward a._proxy:funcTip("劫镖奖励",b.
resource)local c=a.is_win b.backCb=function(...)if not g.mainData.legionCrossFreightData._isInScene then g.moduleManager.
backScene()g.mainData.legionCrossFreightData:enterScene()else local a if(c)then a=g.panelNameConst.copySuccessPanel else a=g.
panelNameConst.copyFailPanel end g.moduleManager.close(a)end end b.needReplay=a.dto.needReplay or false b.isMulti=true if(a.
is_win)then g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})else g.moduleManager.open(g.panelNameConst.
copyFailPanel,{dto=b})end end end function refreshUI(a)if(a.dto==nil)then return end local b=a.dto["team_win"]local c=a.dto[
"team_lose"]local d=a.dto["winNumMap"]a._proxy:funcTip("获胜玩家id",{d,b,c})for e=1,3 do local f=b["va_member"][e]if(f)
then a.panel:getUIByName("Label_winName"..e):setText(f["uname"])local h=f.uid if d[h]and d[h]>0 then a.panel:getUIByName(
"Image_win"..e):loadTexture(WORD_WIN)else a.panel:getUIByName("Image_win"..e):loadTexture(WORD_FAIL)end local i=g.
databaseManager.heroReader:getRowById(f["utid"])local j=i["init_quality"]a.panel:getUIByName("Label_winName"..e):setColor(
ccc3(g.qualityColourConst.getColourByQualityId(j)))local k=a:createHeadIcon(f["utid"],f["dress_id"],j)a.panel:getUIByName(
"Panel_winHead"..e):addNode(k)end local l=c["va_member"][e]if(l)then a.panel:getUIByName("Label_failName"..e):setText(l[
"uname"])local m=l.uid if d[m]and d[m]>0 then a.panel:getUIByName("Image_fail"..e):loadTexture(WORD_WIN)else a.panel:
getUIByName("Image_fail"..e):loadTexture(WORD_FAIL)end local n=g.databaseManager.heroReader:getRowById(l["utid"])local o=n[
"init_quality"]a.panel:getUIByName("Label_failName"..e):setColor(ccc3(g.qualityColourConst.getColourByQualityId(o)))local p=a
:createHeadIcon(l["utid"],l["dress_id"],o)a.panel:getUIByName("Panel_failHead"..e):addNode(p)end a._proxy:funcTip(
"本轮对决双方",{f.uname,l.uname})if d[f.uid]and d[f.uid]>0 then a._proxy:funcTip(e.." 本轮胜利者",{f.uid,f.uname})
else a._proxy:funcTip(e.." 本轮胜利者",{l.uid,l.uname})end end a.is_win=a.dto.iWin if(a.is_win)then a.panel:getUIByName(
"Image_word_win"):loadTexture("jsonUI/publicSource/word/public_word_wofang3.png")a.panel:getUIByName("Image_word_fail"):
loadTexture("jsonUI/publicSource/word/public_word_difang3.png")else a.panel:getUIByName("Image_word_win"):loadTexture(
"jsonUI/publicSource/word/public_word_difang3.png")a.panel:getUIByName("Image_word_fail"):loadTexture(
"jsonUI/publicSource/word/public_word_wofang3.png")end end _B(_M,"regBtnTouchEvent",6139,"createHeadIcon",5297)function
loadRes(a)g.assetManager:loadRes(LEGION_END_TITLE)g.assetManager:loadRes(LEGION_END)g.assetManager:loadRes(LEGION_WIN_LIGHT)g
.assetManager:loadRes(LEGION_WINEFFECT)end function removeRes(a)g.assetManager:removeRes(LEGION_END_TITLE)g.assetManager:
removeRes(LEGION_END)g.assetManager:removeRes(LEGION_WIN_LIGHT)g.assetManager:removeRes(LEGION_WINEFFECT)end _B(_M,
"showEndEffect",7918)function _panelMove(a)local b=CCArray:create()b:addObject(CCDelayTime:create(21/60))local c=CCCallFunc:
create(function()AudioEngine.playEffectByID(418)end)b:addObject(c)a:runAction(CCSequence:create(b))g.uiEffectUtil:
playMoveToThenBack(a.img_win,21,26,-a.img_win:getSize().width,0,2,-22,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose,21,26,a.
img_win:getSize().width,0,2,40,0)g.uiEffectUtil:playMoveToThenBack(a.img_win1,30,35,-a.img_win1:getSize().width,0,2,-20,0)g.
uiEffectUtil:playMoveToThenBack(a.img_lose1,30,35,a.img_lose1:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.
img_win2,32,37,-a.img_win2:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose2,32,37,a.img_lose2:getSize(
).width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win3,34,39,-a.img_win3:getSize().width,0,2,-20,0)g.uiEffectUtil:
playMoveToThenBack(a.img_lose3,34,39,a.img_lose3:getSize().width,0,2,20,0)g.uiEffectUtil:playFadeIn(a.img_vs,44,51)local d=
CCArray:create()d:addObject(CCDelayTime:create(g.uiEffectUtil.effSec(56)))local e=CCCallFunc:create(function()AudioEngine.playEffectByID(415)end)
d:addObject(e)a:runAction(CCSequence:create(d))local f="juntuanzhandouTX_jiesuan_sheng"local h=g.uiEffectUtil:playArmature(f,
f,ccp(0,0),56,a.panel_win)local i=CCArray:create()i:addObject(CCDelayTime:create(g.uiEffectUtil.effSec(91)))local j=CCCallFunc:create(function()
AudioEngine.playEffectByID(478)end)i:addObject(j)a:runAction(CCSequence:create(i))local k=function()if not a.img_loseEffect or tolua.isnull(a.img_loseEffect)then return end local b=CCArray:create()
local c=CCRotateBy:create(g.uiEffectUtil.effSec(6),10)local d=CCRotateBy:create(g.uiEffectUtil.effSec(3),5)b:addObject(c)b:addObject(d)a.img_loseEffect:runAction(
CCSequence:create(b))end g.uiEffectUtil:playFadeIn(a.img_loseEffect,91,101,k)a:setBlackBg(true)a:setOutSideClose(true)local m=function()if not tolua.isnull(a)and LegionCrossFreightProxy.isAutoProgress
then a:close()end end g.uiEffectUtil:delayDoCallback(a,200,m)end end)_R(
"game/modules/legionCrossFreight/startFreight/LegionCartPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"legionCrossFreight.component.RewardCell"
LegionCartCarriageCell=_RM"legionCrossFreight.component.LegionCartCarriageCell"LegionCartCarriageItem=_RM
"legionCrossFreight.component.LegionCartCarriageItem"LegionCartDefenderItem=_RM
"legionCrossFreight.component.LegionCartDefenderItem"LegionCrossFreightCartInfo=_RM
"legionCrossFreight.component.LegionCrossFreightCartInfo"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
CART_LEGION=2 CART_SPECIAL=3 _B(_M,"ctor",7744,"dataReady",814,"initUI",8416,"startFreightRequest",7564)function addNoter(a
)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,a.refreshUI,a)regNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,a.changeDefenderCallback,a)regNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,a.changePassengerCallback,a)regNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,a.removeInviteCallback,a)g.network:regPushCallback(g.netConst.
SC_LEGIONCROSS_FREIGHT_NO_PERMISSION,function(b)if a._type~=a._dataClass.CART_LEGION then return end g.alertManager:
showAlert(lang("translate_3979"),function(...)local b=a._type local c=a._tempInfo.id a._proxy:clearCartInfo(b,c,function()a:
close()end)end,lang("friend_18"),function(...)a._dataClass._curTempNewCartType=0 a._dataClass:clearTempNewCartInfo(a._type)a:
close()end,lang("ui_2568"),lang("friend_20"))end)end function removeNoter(a)removeNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_DEF,a
)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_INVITE_PASSENGER,a)removeNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_INVITE_CANCEL,a)g.network:removePushCallback(g.netConst.SC_LEGIONCROSS_FREIGHT_NO_PERMISSION)end
_B(_M,"getName",436,"dispose",6385)function refreshQualityCallback(a)local b=a._dataClass._configDbReader:getRowById(1).
team_free_refresh local c=a._dataClass._configDbReader:getRowById(1).team_item_refresh[1]if a._dataClass._refreshNum[a._type]
>=b then local d=g.mainData.bagData:getNumByTempId(c[2])if a._refreshCost>d then g.alertSuspend:showAlert(lang(
"arm_advance_less_items"))return else a._proxy:refreshCartQualityRequest(a._type)end end end _B(_M,"changeDefenderCallback",
5869,"changePassengerCallback",5870,"removeInviteCallback",7894,"refreshUI",8287,"createWidgetTable",3512,"regBtnTouchEvent",
6139)end)_R("game/modules/legionCrossFreight/startFreight/MyCartPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"LegionCrossFreightCart=_RM
"legionCrossFreight.component.LegionCrossFreightCart"function ctor(a,b,c)super.ctor(a)a._proxy=LegionCrossFreightProxy:ins()a
._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a.myCarts={}a:dataReady()end _B(_M,"dataReady",814)
function initUI(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_main_bg2")a:addWidget(a.panel)a.panel_myCartPanel=a.panel
:getUIByName("Panel_bg")a.button_special=a.panel:getUIByName("Button_special")a.button_special:setVisible(false)a.panel_run=a
.panel:getUIByName("Panel_run")a.panel_run:setPosition(ccp(-200,-61))local b=CCArray:create()local c=function()a.panel_run:
setPosition(ccp(-200,-61))end b:addObject(CCMoveBy:create(10,ccp(-1136,0)))b:addObject(CCCallFunc:create(c))a.panel_run:
runAction(CCRepeatForever:create(CCSequence:create(b)))a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:refreshUI()end function _creatEventTb(a)local b={}b["Button_back"]=function()a:close()end b[
"Button_startConvey"]=function()local b=a._dataClass._myCart local c=g.timeManager:getServerTime()if a._dataClass.
_treasureCart and a._dataClass._treasureCart.end_time then if a._dataClass._treasureCart.end_time>c then local d=a._dataClass
:getCartConfigDataById(a._dataClass._treasureCart.cart_tid)a._proxy:getCartDataRequest(a._dataClass._treasureCart.id,d.
cartType,nil,true)return end end a._proxy:funcTip("当前个人镖车",b)if b.id and b.end_time>c then local e=a._dataClass:
getCartConfigDataById(b.cart_tid)a._proxy:getCartDataRequest(b.id,e.cartType,nil,true)return end a._proxy:checkTreasureCart(
function(b)if a._dataClass.ready_treasure_cart and a._dataClass.ready_treasure_cart.cart_tid then g.moduleManager.open(g.
panelNameConst.legionCrossFreightTreasureCartPanel)else if a._dataClass._remainNum.personalFreight<1 then g.alertSuspend:
showAlert(lang("translate_3954"))return end g.moduleManager.open(g.panelNameConst.legionCrossFreightPersonalCartPanel)end end
)end b["Button_group"]=function()local b=a._dataClass._legionCart local c=g.timeManager:getServerTime()if b.end_time==nil or
c>=b.end_time then a._proxy:checkCartAvailableRequest(2,function(b)a:newLegionCartCallback(b)end)else a._proxy:
getCartDataRequest(b.id,2)end end b["Button_special"]=function()local b=a._dataClass._specialCart local c=g.timeManager:
getServerTime()if b.end_time==nil or c>=b.end_time then if b.end_time==nil then Logger.showTrace(
"getInfo时没有发出的特快镖车")else Logger.showTrace("getInfo拿到的特快镖车已结束")end if a._dataClass.
_remainNum.legionSpecialFreight>0 then if a._dataClass._remainNum.specialFreight>0 then a._proxy:checkCartAvailableRequest(3,
function(b)a:newSpecialCartCallback(b)end)else g.alertSuspend:showAlert(lang("translate_3955"))return end else g.alertSuspend
:showAlert(lang("translate_3956"))return end else a._proxy:getCartDataRequest(b.id,3)end end return b end function
createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_startConvey"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_group"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_special"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT,a.
refreshUI,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT,a)end function
getName(a)return g.panelNameConst.legionCrossFreightMyCartPanel end function dispose(a)a:removeNoter()a._proxy:
clearWidgetTable(a._tempWidgetTable)a._tempWidgetTable=nil for b=1,5 do if a.myCarts[b]then a.myCarts[b]:
removeFromParentAndCleanup(true)a.myCarts[b]=nil end end a.myCarts={}super:dispose()end _B(_M,"newLegionCartCallback",4784,
"newSpecialCartCallback",4785)function onCartOutOfPanel(a,b,c,d)if b or d.data.isMine then a:removeCart(true,c)else a:
removeCart(false,d.data.id)end end function refreshUI(a)for b=1,5 do if a.myCarts[b]then a.myCarts[b]:
removeFromParentAndCleanup(true)a.myCarts[b]=nil end end a.myCarts={}local c=a._dataClass:getAllMyCart()for d,e in ipairs(c)
do a:addMyCart(d,e[2],e[1])end end function addMyCart(a,b,c,d,e)if type(d)~="table"or(a.myCarts[b]~=nil and not e)then return end local f=g.
timeManager:getServerTime()local h=0 a._proxy:funcTip("创建我相关镖车镖车时，检查镖车数据 type="..c,d)if((d.
status and d.status>1)or c==1 or c==4)and d.cart_tid~=nil then h=(d.end_time-f)*1 if h>0 then if c==a._dataClass.
CART_PERSONAL then d.isMine=true d.is_same_legion=true else d.isMine=true d.is_same_legion=true end d.cartType=c local i=
LegionCrossFreightCart:new()i:setData(d)i:setFather(a,a.panel_myCartPanel)a.panel_myCartPanel:addChild(i)a.myCarts[b]=i if c
==a._dataClass.CART_PERSONAL then i.nameLab:setText(lang("translate_3958"))end local j=a._dataClass._cartDbReader:getRowById(
d.cart_tid)local k=math.min(h/j.time,1)local l=1100*k local m=math.max(1100-l,0)local n=50+(c-1)*150 if b==4 then i.nameLab:
setText(lang("translate_4357"))n=260 end if b==5 then i.nameLab:setText(lang("translate_4358"))n=50+math.random(50,100)end
Logger.showTrace(string.format("我相关的镖车位置 type=%d  (%d, %d)",c,m,n))i:setPosition(ccp(m,n))i:setZOrder(500-n)
local o=CCArray:create()local p=function()a:onCartOutOfPanel(true,b,a.myCarts[b])end o:addObject(CCMoveBy:create(h,ccp(l,0)))
o:addObject(CCCallFunc:create(p))a.myCarts[b]:runAction(CCSequence:create(o))a.myCarts[b]:setRunInfo(h,l,m,n)a._proxy:
funcTip(lang("translate_3959"),{[lang("ui_726")]=c,d,[lang("translate_3960")]=j.time,[lang("left_time")]=g.timeUtil:
getTimeString(h),[lang("translate_3961")]=k,["pos"]={m,n}})else Logger.showTrace(string.format("该镖车已结束押镖 %d",
d.id))end else a._proxy:funcTip("创建镖车判断错误",{c,tostring(d.status),d.cart_tid})end end function removeCart(a,b,
c)local d d=a.myCarts[c]a.myCarts[c]=nil if d~=nil and d.remove then d:remove()end end _B(_M,"createWidgetTable",3512)end)_R(
"game/modules/legionCrossFreight/startFreight/PersonalCartPanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"RewardCell=_RM
"legionCrossFreight.component.RewardCell"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function ctor(a,b,c)super.ctor(a)a.
_proxy=LegionCrossFreightProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._tempWidgetTable={}a._qualityImgTable={}
a._curQuality=1 a._refreshCost=0 a._resourcesUI=nil a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.
baseJsonUI:new("UI_crossServer_robGrain_selectCart_panel")a:addWidget(a.panel)a:setOutSideClose(true)a.panel:getUIByName(
"Image_bg"):setTouchEnabled(true)a.img_cart=a.panel:getUIByName("Image_grain")a.lb_quality=a.panel:getUIByName(
"Label_quality")for b=1,5 do a._qualityImgTable[b]=a.panel:getUIByName("Image_qualityBg_"..b)end a.lb_refresh=a.panel:
getUIByName("Label_refreshNum")a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")a.lb_refreshCost=a.panel:
getUIByName("Label_refreshCost")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_reward"),RewardCell,100,10,1,100)a.lb_time=a.panel:getUIByName("Label_time")a.Panel_iconPos=a.panel:getUIByName(
"Panel_iconPos")a.Label_treasureCost=a.panel:getUIByName("Label_treasureCost")a.Label_treasureMy=a.panel:getUIByName(
"Label_treasureMy")a._configDb=a._dataClass._configDbReader:getRowById(1)local c=a._configDb.treasureGrain_item[1]a._icon=g.
priceIconFactory:createIconByTable(c,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a._icon:setBgVisible(false)
a.Panel_iconPos:addChild(a._icon)a._resourcesUI=ResourcesFreeCombineUI:new()a.panel:addChild(a._resourcesUI)a._resourcesUI:
regInfo({g.priceTypeConst.GOLD},nil,true)a:regBtnTouchEvent("Button_refresh",function()a:refreshQualityCallback()end)a:
regBtnTouchEvent("Button_start",function()a:startFreightRequest()end)a:regBtnTouchEvent("Button_call",function()if c[3]>a.
curNum then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c[2]})return end local b=a._dataClass.
_newCartQuality[1]if b<5 then g.alertSuspend:showAlert(lang("translate_4359"))return end local d=function()g.moduleManager.
open(g.panelNameConst.legionCrossFreightTreasureCartPanel)g.alertSuspend:showAlert(lang("translate_4360"))a:close()end a.
_proxy:callTreasureCart(d)end)a:refreshUI()a:_numChange()end _B(_M,"startFreightRequest",6507,"_numChange",6802,"addNoter",
3462,"removeNoter",2383,"getName",437)function dispose(a)a:removeNoter()a._proxy:clearWidgetTable(a._tempWidgetTable)a.
_tempWidgetTable=nil if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end super:dispose()end function
refreshQualityCallback(a)local b=a._dataClass._newCartQuality[1]if b==a._dataClass.MAX_QUALITY then g.alertSuspend:showAlert(
lang("translate_4016"))return end local c=a._dataClass._configDbReader:getRowById(1).self_free_refresh if a._dataClass.
_refreshNum[a._dataClass.CART_PERSONAL]>=c then Logger.showTrace("无免费次数")if a._refreshCost>g.mainData.userdata:
getAllGold()then g.alertSuspend:showAlert(lang("less_gold_tips"))g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{
tip1=lang("less_gold_tips"),tip2=" "})return end if a._proxy._showBuyTip then g.moduleManager.open(g.panelNameConst.
shopBuyTip,{cb=function(b)if b==true then a._proxy._showBuyTip=false end a._proxy:refreshCartQualityRequest(1)end,item_money=
a._refreshCost,item_name=lang("translate_3980"),item_num=1})else a._proxy:refreshCartQualityRequest(1)end else Logger.
showTrace("有免费次数")a._proxy:refreshCartQualityRequest(1)end end function refreshUI(a)if a._dataClass.
ready_treasure_cart and a._dataClass.ready_treasure_cart.cart_tid then g.moduleManager.open(g.panelNameConst.
legionCrossFreightTreasureCartPanel)a:close()return end local b=a._dataClass._newCartQuality[1]local c=a._dataClass:
getCartConfigDataByType(1)[b]local d="gameImage/icon/"..c.icon_image..".png"Logger.showTrace("镖车形象："..d)a.img_cart:
loadTexture(d)for e=1,5 do a._qualityImgTable[e]:setVisible(e==b)a._qualityImgTable[e]:loadTexture(
"jsonUI/uiSource/crossServer_robGrain/"..c.quality_image..".png")end a.lb_quality:setText(c.cart_quality)a._listView:
resetData(c.reward)local f=g.timeUtil:getTimeString(c.time)a.lb_time:setText(f)a.panel:getUIByName("Label_time_1"):setText(f)
local h=a._dataClass._configDbReader:getRowById(1).self_free_refresh local i=a._dataClass._refreshNum[a._dataClass.
CART_PERSONAL]Logger.showTrace(string.format("刷新次数/免费次数：%d/%d",i,h))a._proxy:funcTip("已刷新次数",a.
_dataClass._refreshNum)local j=a._dataClass._configDbReader:getRowById(1).self_gold_refresh[1]a._refreshCost=j[3]a.lb_refresh
:setVisible(h>i)a.panel_refreshCost:setVisible(not(h>i))a.lb_refreshCost:setText(a._refreshCost)a.lb_refresh:setText(string.
format(lang("translate_3981"),h-i))end _B(_M,"createWidgetTable",3512,"regBtnTouchEvent",6139)end)_R(
"game/modules/legionCrossFreight/startFreight/RefreshBuyTip",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",4890)
function initlayout(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_hint")a.label_tip1=a.panel:getUIByName("Label_hint1")
a.label_tip2=a.panel:getUIByName("Label_check")a.img_choose=a.panel:getUIByName("Image_check")a.bt_cancle=a.panel:
getUIByName("Button_cancel")a.bt_confirm=a.panel:getUIByName("Button_confirm")a.bt_confirm:enableTitleStroke(ccc3(0x82,0x3d,
0x0f),1,true)a.bt_cancle:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a:setOutSideClose(true)a:addWidget(a.panel)a.
img_choose:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._isSelect=
false a.label_tip1:setText(string.format(lang("translate_3976"),a._item_money))end _B(_M,"selected",4170,"setTipStatus",1268,"dispose",1764)function createTabEvent(a)local b={}b["Button_confirm"]=function()a:setTipStatus()end b["Button_cancel"]=function()a:close()end b["Image_check"]=function()a:selected()end b["Image_checkBg"]=function()a:selected()end return b end function createTabSound(a)local b={}b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_check"]=g.soundConst.SOUND_SELECTED return b end function getName(a)return g.panelNameConst.legionCrossFreightRefreshBuyTip end end)_R(
"game/modules/legionCrossFreight/startFreight/TreasureCartInvitePanel",function(...)module(...,_SU"BasePanel",_PS)
LegionCrossFreightProxy=_RM"legionCrossFreight.LegionCrossFreightProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"TreasureCartInviteCell=_RM"legionCrossFreight.component.TreasureCartInviteCell"_B(_M,"ctor",5874
,"dataReady",814,"initUI",6415,"createInviteCell",5742)function addNoter(a)regNotification(
"note_legion_cross_freight_treasure_cart_invite",a.close,a)end _B(_M,"removeNoter",215,"getName",439,"dispose",4335,
"refreshUI",1901)end)_R("game/modules/legionCrossFreight/startFreight/TreasureCartPanel",function(...)module(...,_SU
"BasePanel",_PS)HeadIcon=_RU"headIcon.headIcon"TreasureCartHeadIconItem=_RM
"legionCrossFreight.component.TreasureCartHeadIconItem"LegionCrossFreightProxy=_RM
"legionCrossFreight.LegionCrossFreightProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"TreasureCartRewardCell=_RM
"legionCrossFreight.component.TreasureCartRewardCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"_B(_M,"dispose",6498)function addNoter(a)regNotification(
"note_legion_cross_freight_treasure_cart_invite",a.refreshHeroUI,a)end _B(_M,"removeNoter",215,"ctor",6508)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_treasure")a:addWidget(a.panel)a.Image_grain=a.panel:
getUIByName("Image_grain")a.Panel_chetou=a.panel:getUIByName("Panel_chetou")a.Panel_chexiang1=a.panel:getUIByName(
"Panel_chexiang1")a.Panel_chexiang2=a.panel:getUIByName("Panel_chexiang2")a.Panel_chexiang3=a.panel:getUIByName(
"Panel_chexiang3")a.Panel_chexiang4=a.panel:getUIByName("Panel_chexiang4")a.ListView_reward=a.panel:getUIByName(
"ListView_reward")a.Label_time=a.panel:getUIByName("Label_time")a.Label_refreshCost=a.panel:getUIByName("Label_refreshCost")a
.Image_choose=a.panel:getUIByName("Image_choose")a.Image_chooseBg=a.panel:getUIByName("Image_chooseBg")a.Image_refreshGold=a.
panel:getUIByName("Image_refreshGold")a.Button_close=a.panel:getUIByName("Button_close")a.Button_open=a.panel:getUIByName(
"Button_open")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_reward"),
TreasureCartRewardCell,60,15,1,60)a.freightTimerAdapter=LessTimeLabelAdapter:new()a.freightTimerAdapter:regInfo(a.Label_time,
nil,nil,freightTimeEndCallback,a)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())a:
setCostType(a.costType)a:setChooseBgState(false)a:setOutSideClose(true)a._resourcesUI=ResourcesFreeCombineUI:new()a.panel:
addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,19158}},nil,true)end _B(_M,
"initData",8019)function onDepart(a,b)a.isStart=true a:close()end _B(_M,"refreshHeroUI",5129,"setReward",5968,"mergeTable",
6322,"createHeadIcon",5867,"freightTimeEndCallback",2011,"_creatEventTb",7232,"createTabSound",6425,"setChooseBgState",3948)
function setCostType(a,b)a:setChooseBgState(false)a.costdata=a._configDb.refresh_reward[b]a.Label_refreshCost:setText(a.
costdata[3])if b==2 then a.Image_refreshGold:loadTexture(g.resPathConst.UiSource..
"crossServer_robGrain/crossServer_robGrain_icon16.png")else a.Image_refreshGold:loadTexture(g.resPathConst.PublicSourceIcon..
"public_icon_gold.png")end if a.costType==b then return end a.costType=b g.mainData.configData:setConfig(
"legionCrossFreightRefreshCostType",a.costType)end _B(_M,"departTreasureCart",3833,"close",5044)function refreshReward(a)
local b=function()a:setReward()if a.costdata[1]~=4 then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,a.costdata[3])end
end if a.costdata[1]==4 then local c=g.mainData.bagData:getNumByTempId(a.costdata[2])if c<a.costdata[3]then g.alertSuspend:
showAlert(lang("arm_advance_less_items"))else a._proxy:refreshTreasureCartReward(a.costType,b)end else if a.costdata[3]>g.
mainData.userdata:getAllGold()then g.alertSuspend:showAlert(lang("less_gold_tips"))g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,{tip1=lang("less_gold_tips"),tip2=" "})return end if not a._proxy.notShowRefreshRewardTip then g.
moduleManager.open(g.panelNameConst.shopBuyTip,{cb=function(c)if c==true then a._proxy.notShowRefreshRewardTip=true end a.
_proxy:refreshTreasureCartReward(a.costType,b)end,item_money=a.costdata[3],item_name=lang("translate_3980"),item_num=1})else
a._proxy:refreshTreasureCartReward(a.costType,b)end end end _B(_M,"getName",440)end)
