local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=
_P.rt local _RU=_P.ru _R("game/game_TM/modules_TM/ployGiftRecharge/PloyGiftRechargeCell",function(...)module(...,_SU
"BaseListViewCell",_PS)PloyGiftRechargeProxy=_RT"ployGiftRecharge.PloyGiftRechargeProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RT"treasure.cell.RewardCell"function ctor(a)super.ctor(a)a.proxy=
PloyGiftRechargeProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_timeMachine_gift_recharge_cell")a:addChild(a.panel)a.Label_giftName=a.panel:getUIByName("Label_giftName")a.Label_limit=a.
panel:getUIByName("Label_limit")a.Button_recharge=a.panel:getUIByName("Button_recharge")a.ListView_show=a.panel:getUIByName(
"ListView_show")a.panel:addEvent(a:createHeadEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,RewardCell,100,5,1,100,0)end _B(_M,"setData",6792,
"createHeadEvent",2632,"createTabSound",1963)function purchaseCallF(a)if false then ConsoleProxy=require(
"game.modules.console.ConsoleProxy")local b=string.format("tmBuyPloyGift %s",a.data.id)ConsoleProxy:ins():sendCommand(b)else
local c="04"local d=a.data[g.SDKUtil.getPL()]local e=26 local f=g.databaseManager.payReader:getRowById(d)g.SDKUtil.pay(
tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,a.data.id,d})end end _B(_M,"dispose",965)end)_R(
"game/game_TM/modules_TM/ployGiftRecharge/PloyGiftRechargePanel",function(...)module(...,_SU"BasePanel",_PS)
PloyGiftRechargeProxy=_RT"ployGiftRecharge.PloyGiftRechargeProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PloyGiftRechargeCell=_RT"ployGiftRecharge.PloyGiftRechargeCell"function ctor(a,b)super.ctor(a,b)a.proxy=PloyGiftRechargeProxy
:ins()a.proxy:checkDataAvialable(function(...)a:initLayout()a:resetData()end)a:addNoter()end function addNoter(a
)regNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PLOY_GIFT_CHANGE,a.resetData,a)end function removeNoter(a
)removeNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PLOY_GIFT_CHANGE,a)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_timeMachine_gift_recharge")a:addWidget(a.panel)a.ListView_rank=a.panel:getUIByName("ListView_rank")a.Button_close=a.panel
:getUIByName("Button_close")a.panel:addEvent(a:createHeadEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_rank,PloyGiftRechargeCell,100,5,1,100,0
)end function resetData(a)if a._listViewAdapter and a.proxy then a._listViewAdapter:resetData(a.proxy:listData())end end function createHeadEvent(a)local b={}b["Button_close"]=function()a:close()end b["Button_shuoming"
]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,152)end return b end function createTabSound(a)local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst_TM.ployGiftRechargePanel end function dispose(a)a.proxy=nil a:removeNoter()a.
_listViewAdapter:dispose()super.dispose(a)end end)_R("game/game_TM/modules_TM/ployGiftRecharge/PloyGiftRechargeProxy",
function(...)module(...,_SC"BaseProxy_TM",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)local net=(g.network_TM and g.network_TM.regPushCallback and g.network_TM)or(g.network and g.network.ins and g.network:ins())or g.network if net and net.regPushCallback then net:regPushCallback(g.netConst_TM.SC_TIME_MACHINE_PLOY_GIFT,function(b)a:_pushBuySuccessHandler(b)end,true)end end function _pushBuySuccessHandler(a,b)if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end if type(b)~="table"then return end local vn=tonumber(b.voucherNum)or 0 if vn>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end if a.dbData==nil then pcall(function()a:listData()end)end local c=nil for d,e in ipairs(a.dbData or{})do if tonumber(b.id)==tonumber(e.id)then c=e break end end local rw=c and c.reward or{}a.buy_info=type(a.buy_info)=="table"and a.buy_info or{}if b.id~=nil then a.buy_info[tostring(b.id)]=(tonumber(a.buy_info[tostring(b.id)])or 0)+1 end local ud=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if ud and ud.addVipExp then ud:addVipExp(b.vipExp)end sendNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PLOY_GIFT_CHANGE)if #rw>0 then g.rewardManager_TM:addRewardsByFixTb(rw,false)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,rw)end end function _moduleRequestMethodName(
a)return g.netConst_TM.CS_TIME_MACHINE_PLOY_GIFT_GETINFO end function parseData(a,b)if not b or b=="not open"then return end
a.buy_info=type(b.buy_info)=="table"and b.buy_info or{}end function listData(a)if a.dbData==nil then a.dbData={}local b=g.databaseManager_TM.
timeMachinePloyGiftRechargeReader:getAllIds()for c,d in ipairs(b)do a.dbData[#a.dbData+1]=g.databaseManager_TM.
timeMachinePloyGiftRechargeReader:getRowById(d)end end table.sort(a.dbData,function(a,b)if a.sort_id~=b.sort_id then return a
.sort_id<b.sort_id end end)return a.dbData end end)
