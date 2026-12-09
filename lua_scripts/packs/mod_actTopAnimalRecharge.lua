local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/actTopAnimalRecharge/ActTopAnimalRechargeCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActTopAnimalRechargeProxy=_RM"actTopAnimalRecharge.ActTopAnimalRechargeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ListItem=_RM"reward.cell.RewardItem"function ctor(a)super.ctor(a)
a.proxy=ActTopAnimalRechargeProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_topAnimal_recharge_cell")a:addChild(a.panel)a.Label_giftName=a.panel:getUIByName("Label_giftName")a.Label_des=a.
panel:getUIByName("Label_des")a.Label_limit=a.panel:getUIByName("Label_limit")a.Button_recharge=a.panel:getUIByName(
"Button_recharge")a.ListView_show=a.panel:getUIByName("ListView_show")g.util.addLabelStroke(a.Label_des,ccc3(0xa2,0x42,0x2d))
g.util.addLabelStroke(a.Label_limit,ccc3(0xa2,0x42,0x2d))a.panel:addEvent(a:createHeadEvent())a.panel:addTouchBeginSoundMap(a
:createTabSound())a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,ListItem,100,5
,1,100,0)end _B(_M,"setData",6792,"createHeadEvent",2632,"createTabSound",1963)function purchaseCallF(a)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_TOPANIMAL_RECHARGE)then g.alertSuspend:showAlert(lang("newYear_5"))return end
local b="04"local c=a.data[g.SDKUtil.getPL()]local d=34 local e=g.databaseManager.payReader:getRowById(c)if g.mainData.
bagData:getNumByTempId(e.moneytransferticket)>0 then return a.proxy:useVoucher(a.data.id)end g.SDKUtil.pay(tostring(e.id),
tostring(e.consume_money),b,e.title,e.currency_name,e.des,{d,a.data.id,c})end _B(_M,"dispose",965)end)_R(
"game/modules/actTopAnimalRecharge/ActTopAnimalRechargePanel",function(...)module(...,_SU"BasePanel",_PS)
ActTopAnimalRechargeProxy=_RM"actTopAnimalRecharge.ActTopAnimalRechargeProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActTopAnimalRechargeCell=_RM"actTopAnimalRecharge.ActTopAnimalRechargeCell"LessTimeLabelAdapter=
_RU"LessTimeLabelAdapter"function ctor(a,b)super.ctor(a,b)a.proxy=ActTopAnimalRechargeProxy:ins()a.proxy:checkDataAvialable(
function(...)a:initLayout()a:resetData()end)a:addNoter()end function addNoter(a)regNotification(
"ACT_TOP_ANIMAL_RECHARGE_CHANGE",a.resetData,a)end function removeNoter(a)removeNotification("ACT_TOP_ANIMAL_RECHARGE_CHANGE"
,a)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_topAnimal_recharge")a:addWidget(a.panel)a.ListView_rank=a.
panel:getUIByName("ListView_rank")a.Label_time=a.panel:getUIByName("Label_time")a.panel:addEvent(a:createHeadEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
ListView_rank,ActTopAnimalRechargeCell,100,5,1,100,0)a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TOPANIMAL_RECHARGE
)local b=a.db.endTime-g.timeManager:getServerTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.
Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end _B(_M,"_lessTimerChangeFunc",
1049,"resetData",1390)function createHeadEvent(a)local b={}b["Button_close"]=function()a:close()end b["Button_shuoming"]=
function()g.moduleManager.open(g.panelNameConst.introductionPanel,171)end return b end function createTabSound(a)local b={}b[
"Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.actTopAnimalRechargePanel end function dispose(a)a.proxy=nil a:removeNoter()a.
_listViewAdapter:dispose()a._timeLblAdapter:dispose()super.dispose(a)end end)_R(
"game/modules/actTopAnimalRecharge/ActTopAnimalRechargeProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)g.network:regPushCallback(g.netConst.SC_ACTIVITY_TOP_ANIMAL_RECHARGE_UPDATE,function(b)a:
_pushBuySuccessHandler(b)end)end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:
removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(lang(
"translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end if a.rewardData==nil then a:listData()end local row=a.rewardData and a.rewardData[tonumber(b.id)]local rw=row and row.reward or{}g.rewardManager:
addRewardsByFixTb(rw,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,rw)a.buy_info=type(a.buy_info)=="table"and a.buy_info or{}a.buy_info[tostring(b.id)]=(tonumber(a.buy_info[tostring(b.id)])or 0)+1 g.mainData.userdata:addVipExp(b.
vipExp)sendNotification("ACT_TOP_ANIMAL_RECHARGE_CHANGE")end a.delay_timer=g.timerManager:addTimer(.1,nil,c,1)end function
_moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_TOP_ANIMAL_RECHARGE_GETINFO end function parseData(a,b)if not b or b
=="not open"then return end a.buy_info=b.recharge end function useVoucher(a,b)local c=function(c,d)a:onUseVoucher(c,d,b)end g
.network:sendMsg(g.netConst.CS_ACTIVITY_TOP_ANIMAL_RECHARGE_USEVOUCHER,c,{b})end function onUseVoucher(a,b,c,d)if not b or b
=="close"then g.alertSuspend:showAlert(lang("newYear_5"))return end end function listData(a)if a.dbData==nil then a.dbData={}
a.rewardData={}local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TOPANIMAL_RECHARGE):getAllIds()for c,d in ipairs(b)do
a.dbData[c]=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TOPANIMAL_RECHARGE):getRowById(d)a.rewardData[c]=a.dbData[c]if tonumber(d)then a.rewardData[tonumber(d)]=a.dbData[c]end end
a:sortByortId(a.dbData)end return a.dbData end function sortByortId(a,b)table.sort(b,function(a,b)if a.sort_id~=b.sort_id
then return a.sort_id<b.sort_id end if a.id~=b.id then return a.id<b.id end end)end end)
