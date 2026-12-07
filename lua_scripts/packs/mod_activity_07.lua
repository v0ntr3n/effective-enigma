local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/activity/activityRechargeGiftDraw/PlayerListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityRechargeGiftDrawProxy=_RM"activity.activityRechargeGiftDraw.ActivityRechargeGiftDrawProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActivityRechargeGiftDrawProxy:ins()
a._iconTable={}
Logger.showTrace("锦鲤抽奖：玩家Cell")
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_rechargeGiftDraw_listCell")
a:addChild(a.panel)
a.panel_head=a.panel:getUIByName("Panel_head")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_number=a.panel:getUIByName("Label_number")
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
a:removeIcon()
a.lb_name:setText(string.format("%s.s%s",b.name,b.server_name))
a.lb_number:setText(b.digit)
local d=g.userHeadManager:getUserHead(b.pid,nil,80,80,b.utid,b.note_headIcon,b.quality,b.dress_id)
if d~=nil then
d:setAnchorPoint(CCPoint(0,0))
a.panel_head:addNode(d)
table.insert(a._iconTable,d)
else
Logger.showTrace("创建头像失败")
Logger.showTrace(g.util:tableToString(b))
end
local e=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,b.avatar,nil,g.priceTypeConst.TYPE_4)
if e then
e:setHeadFrameId(a.avatar_id,100)
e:setAnchorPoint(CCPoint(0,0))
a.panel_head:addChild(e)
e:setPosition(ccp(40,40))
table.insert(a._iconTable,e)
else
Logger.showTrace("创建头像框失败 data.avatar="..b.avatar)
end
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",1563)
function removeIcon(a)
if a._iconTable==nil then
return
end
for b=#a._iconTable,1,-1 do
a._iconTable[b]:removeFromParentAndCleanup(true)
a._iconTable[b]=nil
end
end end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassGiftItem",function(...) module(...,_SU"BaseUI",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activitySecretPass.cell.RewardCell"
_B(_M,"ctor",5244,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_gift")
a:addChild(a.panel)
a.lb_needNum=a.panel:getUIByName("Label_giftnum")
a.lb_progress=a.panel:getUIByName("Label_JDnum")
a.progressBar_score=a.panel:getUIByName("ProgressBar_JDT")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.panel:getUIByName("Label_13"),a.timeChangeCallback,a,a.timeEndCallback,a)
a.panel_recv=a.panel:getUIByName("Panel_receive")
a.panel_recv:setZOrder(5)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_ZS"),nil,40,5,1,40)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new(1)
b:setCellType("RewardCell")
b:setScale(0.8)
return b
end,a)
a._giftInfoWidgetTab={}
for b=1,2 do
local c={}
c.lb_name=a.panel:getUIByName("Label_giftname"..b.."_1")
c.lb_num=a.panel:getUIByName("Label_limit"..b.."num")
c.lb_finished=a.panel:getUIByName("Label_shouqing"..b.."_1")
c.btn_buy=a.panel:getUIByName("Button_giftbuy"..b.."_1")
c.listView=ListViewWithBaseCellAdapter:new()
c.listView:regUI(a.panel:getUIByName("ListView_gift"..b.."_1"),nil,80,5,1,80)
c.listView:regCellCreater(function()
local a=c.listView:getCellByCellTypeFromPool("RewardCell")
if a~=nil then
return a
end
a=RewardCell:new(4)
a:setCellType("RewardCell")
return a
end,a)
a._giftInfoWidgetTab[b]=c
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_name"..b.."_1"),"e26417",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_num"..b.."_1"),"e26417",2)
end
a._giftInfoWidgetTab[1].lb_price=a.panel:getUIByName("Label_giftbuynum")
a._giftInfoWidgetTab[2].lb_price=a.panel:getUIByName("Label_giftbuynum1")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Button_giftbuy1_1"]=function()
if a._dataClass:getGiftRemainNum(3)<=0 then
g.alertSuspend:showAlert(lang("translate_4161"))
return
end
a:buyCallback(3)
end
b["Button_giftbuy2_1"]=function()
if a._dataClass:getGiftRemainNum(4)<=0 then
g.alertSuspend:showAlert(lang("translate_4161"))
return
end
a:buyCallback(4)
end
b["Button_rewardread"]=function()
g.moduleManager.open(g.panelNameConst.activitySecretPassRechargeRewardPreviewPanel)
end
b["Panel_receive"]=function()
local b,c,d=a._dataClass:getRechargeRewardProgress()
a._proxy:getRechargeRewardRequest({d})
end
return b
end
function createTabSound(a)
local b={}
b["Button_giftbuy1_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_giftbuy2_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardread"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_receive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"addNoter",2,"removeNoter",2,"createInstance",239,"getName",504)
function dispose(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._timeAdapter:dispose()
for b=1,2 do
a._proxy:clearWidgetTable(a._giftInfoWidgetTab[b].listView)
end
a._listView:dispose()
super:dispose()
end
_B(_M,"xxxCallback",2)
function buyCallback(a,b)
local c=a._dataClass._rechargeDbReader:getRowById(b)
local d="04"
local e=20
local f=c[g.SDKUtil.getPL()]
local h=g.databaseManager.payReader:getRowById(f)
local i=g.mainData.bagData:getNumByTempId(h.moneytransferticket)
if i>0 then
return a._proxy:useVoucherRequest(c.id)
end
g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),
d,h.title,h.currency_name,h.des,
{e,c.id,f}
)
end
function timeChangeCallback(a,b)
local c=g.timeUtil:getTimeString(b)
return string.format(lang("translate_4162"),c)
end
_B(_M,"timeEndCallback",162)
function refreshUI(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b+86400)
local d=os.time({year=c.year,month=c.month,day=c.day,hour="00"})
a._timeAdapter:setLessTime(d-b)
local e,f,h=a._dataClass:getRechargeRewardProgress()
a.lb_needNum:setText(math.max(f-e,0))
a.lb_progress:setText(string.format("%d/%d",e,f))
local i=100*math.min(1,e/f)
a.progressBar_score:setPercent(i)
a.panel_recv:setVisible(e>=f)
local j=a._dataClass._rechargeRewardDbReader:getRowById(h).buy_reward
a._listView:resetData(j)
for k=1,2 do
local l=a._dataClass._rechargeDbReader:getRowById(k+2)
a._giftInfoWidgetTab[k].lb_name:setText(l.reward_name)
a._giftInfoWidgetTab[k].listView:resetData(l.charge_reward_content)
a._giftInfoWidgetTab[k].lb_price:setText(string.format(lang("translate_3118"),l.price))
local m=a._dataClass:getGiftRemainNum(l.id)
a._giftInfoWidgetTab[k].lb_num:setText(m)
a._giftInfoWidgetTab[k].lb_price:setVisible(m>0)
a._giftInfoWidgetTab[k].lb_finished:setVisible(m<=0)
if m<=0 then
g.util:shader(a._giftInfoWidgetTab[k].btn_buy,1)
else
g.util:shader(a._giftInfoWidgetTab[k].btn_buy,0)
end
end
end end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassMainItem",function(...) module(...,_SU"BaseUI",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PassRewardCell=_RM"activity.activitySecretPass.cell.PassRewardCell"
_B(_M,"ctor",4955,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_maintap")
a:addChild(a.panel)
a.lb_price=a.panel:getUIByName("Label_buy")
a.btn_buy=a.panel:getUIByName("Button_buy")
a.lb_finished=a.panel:getUIByName("Label_YGM")
a.lb_score=a.panel:getUIByName("Label_num")
g.util.addLabelStrokeHex(a.lb_price,"ec5e00",2)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_22"),PassRewardCell,110,0,1,334)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Button_buy"]=function()
if a._dataClass:isVip(2)then
g.alertSuspend:showAlert(lang("translate_4156"))
return
end
g.moduleManager.open(g.panelNameConst.activitySecretPassRechargeConfirmPanel,2)
end
b["Button_score"]=function()
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_GETSCORE)
end
b["Button_receive"]=function()
if a._dataClass._maxUnlockedPassRewardId<1 then
g.alertSuspend:showAlert(lang("translate_1853"))
return
end
local b=a._dataClass:getAllPassRewardId()
local c={}
for d,e in ipairs(b)do
if e>a._dataClass._maxUnlockedPassRewardId then
break
else
local f=a._dataClass._passRewardRecord[e]
if(not f.normal)or(not f.rare and a._dataClass:isVip(2))then
local h={}
h.id=e
h.type={}
if not f.normal then table.insert(h.type,1)end
if not f.rare and a._dataClass:isVip(2)then table.insert(h.type,2)end
table.insert(c,h)
end
end
end
a._proxy:getPassRewardRequest(c,function()a:refreshUI()end)
end
return b
end
_B(_M,"createTabSound",4372,"addNoter",2,"removeNoter",2,"createInstance",239,"getName",504,"dispose",3902,"xxxCallback",2)
function buyCallback(a)
local b=a._dataClass._rechargeDbReader:getRowById(2)
local c="04"
local d=20
local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)
local h=g.mainData.bagData:getNumByTempId(f.moneytransferticket)
a._proxy:funcTip(string.format("id=%d 的代金券数量：%d",e,h))
if h>0 then
return a._proxy:useVoucherRequest(b.id)
end
a._proxy:funcTip("直购参数",{d,b.id,e})
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,b.id,e}
)
end
function refreshUI(a,b)
a._dataClass:refreshMaxUnlockedPassRewardId()
local c=a._dataClass._rechargeDbReader:getRowById(2)
a.lb_price:setText(string.format(lang("translate_3118"),c.price))
a.lb_price:setVisible(not a._dataClass:isVip(2))
a.lb_finished:setVisible(a._dataClass:isVip(2))
if a._dataClass:isVip(2)then
g.util:shader(a.btn_buy,1)
else
g.util:shader(a.btn_buy,0)
end
a.lb_score:setText(g.mainData.userdata.secret_pass_score)
local d=a._dataClass:getAllPassRewardId()
a._listView:resetData(d)
if b==true then
local e=d[#d]
local f=1/e
local h=a._dataClass._maxUnlockedPassRewardId/e-f/2
if h<f then h=0 end
a._listView:jumpToPercent(math.max(0,h*100))
end
end end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
PassItem=_RM"activity.activitySecretPass.ActivitySecretPassMainItem"
SignItem=_RM"activity.activitySecretPass.ActivitySecretPassSignItem"
TaskItem=_RM"activity.activitySecretPass.ActivitySecretPassTaskItem"
GiftItem=_RM"activity.activitySecretPass.ActivitySecretPassGiftItem"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._curPage=c or-1
a._functionItemTab={}
a._curFunctionItem=nil
a._timeAdapter=nil
a._tabButtonList=nil
a._bossArmature=nil
a._lbSelectTab={}
a._redPointTab={}
a._resourcesUI=nil
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_main")
a:addWidget(a.panel)
a.lb_time=a.panel:getUIByName("Label_activityTime")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)
a.panel_show=a.panel:getUIByName("Panel_show")
a.panel_lihui=a.panel:getUIByName("Panel_LH")
a:addBossSprite()
a._resourcesUI=ResourcesFreeCombineUI:new()
a.panel:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.SECRETPASS_SCORE},nil,{true,false})
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
for b=1,4 do
a._lbSelectTab[b]=a.panel:getUIByName("Label_XZ"..b)
a._lbSelectTab[b]:setVisible(false)
a._redPointTab[b]=a.panel:getUIByName("Image_red_draw"..b)
end
a.btn_pagePass=a.panel:getUIByName("Button_mizhao")
a.btn_pageSign=a.panel:getUIByName("Button_sign")
a.btn_pageTask=a.panel:getUIByName("Button_task")
a.btn_pageGift=a.panel:getUIByName("Button_gift")
a:initTabButtons()
a._tabButtonList:setDefaultSelect(a.btn_pagePass)
a:changePageCallback(a._dataClass.PAGE_PASS)
end
function initTabButtons(a)
a._tabButtonList=TabButtonList:new()
a._tabButtonList:setAllDefaultSound()
local b={}
b[a.btn_pagePass]=function()a:changePageCallback(a._dataClass.PAGE_PASS)end
b[a.btn_pageSign]=function()a:changePageCallback(a._dataClass.PAGE_SIGN)end
b[a.btn_pageTask]=function()a:changePageCallback(a._dataClass.PAGE_TASK)end
b[a.btn_pageGift]=function()a:changePageCallback(a._dataClass.PAGE_GIFT)end
a._tabButtonList:setButtons(b)
end
_B(_M,"addRedPoint",6530)
function addBossSprite(a)
if not a._dataClass or type(a._dataClass._webConfigData)~="table"or not a._dataClass._webConfigData.figure then return end
local b=a._dataClass._webConfigData.figure
a._bossArmature=g.spineSpriteManager:getLihuiSprite(b)
a._bossArmature:setZOrder(-1)
a.panel_lihui:addChild(a._bossArmature,0)
end
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,127)
end
return b
end
_B(_M,"createTabSound",3354)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_TASK_UPDATE,function(a)
Logger.showTrace("三国密诏：刷新任务界面")
a:refreshRedPoint()
if a._curPage==a._dataClass.PAGE_TASK then
a._curFunctionItem:refreshUI()
end
end,a)
regNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_GETSCORE,function(a)
a._tabButtonList:setDefaultSelect(a.btn_pageTask)
a:changePageCallback(a._dataClass.PAGE_TASK)
end,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_TASK_UPDATE,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_GETSCORE,a)
end
function getName(a)return g.panelNameConst.activitySecretPassMainPanel end
function backPanel(a)
Logger.showTrace("三国密诏：刷新任务界面2")
super.backPanel(a)
a:refreshRedPoint()
if a._curPage==a._dataClass.PAGE_TASK then
a._curFunctionItem:refreshUI()
end
end
function dispose(a)
a:removeNoter()
a._dataClass:refreshRedpoint()
a._proxy:clearWidgetTable(a._functionItemTab)
a._functionItemTab=nil
a._timeAdapter:dispose()
a._tabButtonList:dispose()
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
super:dispose()
end
function changePageCallback(a,b)
b=b or 0
if b==a._curPage then return end
Logger.showTrace("\t三国密诏 切换至："..b)
local c={PassItem,SignItem,TaskItem,GiftItem}
if a._functionItemTab[b]==nil and c[b]then
a._functionItemTab[b]=c[b]:new()
a.panel_show:addChild(a._functionItemTab[b])
end
if a._curFunctionItem then
a._curFunctionItem:setVisible(false)
end
if a._lbSelectTab[a._curPage]then
a._lbSelectTab[a._curPage]:setVisible(false)
end
a._curPage=b
a._curFunctionItem=a._functionItemTab[a._curPage]
a._curFunctionItem:setVisible(true)
a._lbSelectTab[a._curPage]:setVisible(true)
a:refreshUI(true)
end
_B(_M,"timeChangeCallback",1049)
function timeEndCallback(a)g.alertSuspend:showAlert(lang("translate_1458"))end
function refreshUI(a,b)
a:refreshRedPoint()
a._curFunctionItem:refreshUI(b)
a._timeAdapter:setLessTime(a._dataClass:getRemainTime())
end
function refreshRedPoint(a)
a._redPointTab[1]:setVisible(a._dataClass:hasPassRewardCanRecv())
a._redPointTab[2]:setVisible(a._dataClass:hasSignRewardCanRecv())
a._redPointTab[3]:setVisible(a._dataClass:hasTaskRewardCanRecv())
a._redPointTab[4]:setVisible(a._dataClass:hasRechargeRewardCanRecv())
end end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)a._dataClass=g.mainData.activitySecretPassData super.ctor(a)end
function essentialData(a)return{g.mainData.activitySecretPassData}end
_B(_M,"_moduleRequestMethodName",281,"getInfo",5327)
function getPassRewardRequest(a,b,c)
local d=#b
local e=function(d)
if d=="ok"then
a._dataClass:getPassRewardSetData(b)
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH)
if c then c()end
elseif type(d)=="string"then
local e={}
e["not open"]=lang("newYear_5")
e["id error"]=lang("translate_4163")
e["edict type error"]=lang("translate_4164")
e["have received"]=lang("activity_binding_reward")
e["not enough"]=lang("translate_4165")
e["not buy gift"]=lang("translate_4166")
g.alertSuspend:showAlert(e[d]or d)
end
end
if d==1 and#b[d].type==1 then
local f={b[1].id,b[1].type[1]}
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_RECVREWARD_PASS,e,f)
elseif d<1 then
g.alertSuspend:showAlert(lang("translate_4167"))
return
else
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_RECVREWARD_PASS_ALL,e,{})
end
end
function getSignRewardRequest(a,b,c)
local d=function(d)
if d=="ok"then
a._dataClass:getSignRewardSetData(b)
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH)
if c then c()end
elseif type(d)=="string"then
local e={}
e["not open"]=lang("newYear_5")
e["over can sign days"]=lang("translate_4168")
e["over can sup sign days"]=lang("translate_4169")
e["not in sign day"]=lang("translate_4170")
e["not in sup sign time"]=lang("translate_4171")
e["have signed"]=lang("translate_3580")
e["sign reward error"]=lang("translate_4172")
g.alertSuspend:showAlert(e[d]or d)
end
end
if b==a._dataClass._today then
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_SIGN,d,{b})
else
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_RESIGN,d,{b})
end
end
function getSignAdvancedRewardRequest(a,b,c)
local d=function(d)
if d=="ok"then
a._dataClass:getSignRewardSetData(b)
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH)
if c then c()end
elseif type(d)=="string"then
local e={}
e["not open"]=lang("newYear_5")
e["not sign"]=lang("translate_4173")
e["day error"]=lang("translate_4174")
e["have received"]=lang("activity_binding_reward")
e["not enough"]=lang("translate_4175")
g.alertSuspend:showAlert(e[d]or d)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_SIGN_ADVANCED,d,{b})
end
function getTaskRewardRequest(a,b,c)
local d=function(d)
if d=="ok"then
a._dataClass:getTaskRewardSetData(b)
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH)
if c then c()end
elseif type(d)=="string"then
local e={}
e["not open"]=lang("newYear_5")
e["not enough"]=lang("translate_3858")
e["have received"]=lang("activity_binding_reward")
g.alertSuspend:showAlert(e[d]or d)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_RECVREWARD_TASK,d,{b})
end
function getRechargeRewardRequest(a,b,c)
local d=function(d)
if d=="ok"then
a._dataClass:getRechargeRewardSetData(b)
sendNotification(g.noteConst.NOTE_ACTIVITY_SECRET_PASS_REFRESH)
if c then c()end
elseif type(d)=="string"then
local e={}
e["not open"]=lang("newYear_5")
e["not enough"]=lang("translate_4095")
e["have received"]=lang("translate_1853")
g.alertSuspend:showAlert(e[d]or d)
end
end
if#b==1 then
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_RECVREWARD_RECHARGE,d,{b[1]})
else
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_RECVREWARD_RECHARGE_ALL,d,{})
end
end
function useVoucherRequest(a,b,c)
local d=function(a)
if a=="ok"then
elseif type(a)=="string"then
local b={}
b["not open"]=lang("newYear_5")
b["voucher not enough"]=lang("translate_3803")
b["already bought"]=lang("translate_4176")
b["user secret edict gift id error"]=lang("translate_4177")
g.alertSuspend:showAlert(b[a]or a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYSECRETPASS_USEVOUCHER,d,{b})
end
_B(_M,"clearWidgetTable",7268) end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassRechargeConfirmPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activitySecretPass.cell.RewardCell"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._id=c
a._rechargeData=a._dataClass._rechargeDbReader:getRowById(a._id)
a._listView=nil
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_buy")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_price=a.panel:getUIByName("Label_buy")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_99"),nil,80,5,1,80)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new(4)
b:setCellType("RewardCell")
return b
end,a)
a.panel:getUIByName("Panel_8"):setTouchEnabled(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"addRedPoint",6530)
function _creatEventTb(a)
local b={}
b["Button_buy"]=function()
if a._dataClass:isVip(a._rechargeData.id)then
g.alertSuspend:showAlert(lang("translate_4156"))
a:close()
return
elseif a._dataClass:getGiftRemainNum(a._id)<=0 then
g.alertSuspend:showAlert(lang("translate_4160"))
a:close()
return
end
a:buyCallback()
end
return b
end
_B(_M,"createTabSound",1924,"addNoter",2,"removeNoter",2)
function getName(a)return g.panelNameConst.activitySecretPassRechargeConfirmPanel end
_B(_M,"dispose",3902)
function buyCallback(a)
Logger.showTrace(">>>> 三国密诏：礼包购买 "..a._id)
local b=a._rechargeData
local c="04"
local d=20
local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)
local h=g.mainData.bagData:getNumByTempId(f.moneytransferticket)
if h>0 then
a._proxy:useVoucherRequest(b.id)
a:close()
return
end
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,b.id,e}
)
a:close()
end
function refreshUI(a)
a.lb_price:setText(string.format(lang("translate_3118"),a._rechargeData.price))
local b={}
if a._rechargeData.id>2 then
b=a._rechargeData.charge_reward_content
elseif a._rechargeData.id==2 then
local c=a._dataClass:getAllPassRewardId()
for d,e in ipairs(c)do
local f=a._dataClass:getPassRewardInfoById(e)
for g,h in ipairs(f.advanced_reward)do
b[#b+1]=h
end
end
local i=function(a,b,c)
for d,e in ipairs(c)do
if e[1]==b[1]and e[2]==b[2]then
return d
end
end
return nil
end
local j=function(a,b,c)
b[c][3]=b[c][3]+a[3]
end
b=a._dataClass.mergeTable(b,i,j)
elseif a._rechargeData.id==1 then
Logger.showTrace("统计签到高级奖励")
local k=a._dataClass._signRewardDbReader:getAllIds()
for l,m in ipairs(k)do
local n=a._dataClass._signRewardDbReader:getRowById(m)
for o,p in ipairs(n.advanced_sign_reward)do
b[#b+1]=p
end
end
local q=function(a,b,c)
for d,e in ipairs(c)do
if e[1]==b[1]and e[2]==b[2]then
return d
end
end
return nil
end
local r=function(a,b,c)
b[c][3]=b[c][3]+a[3]
end
b=a._dataClass.mergeTable(b,q,r)
end
a._listView:resetData(b)
end
_B(_M,"createRewardIcon",6228) end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassRechargeRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RechargeRewardPreviewCell=_RM"activity.activitySecretPass.cell.RechargeRewardPreviewCell"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._listView=nil
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_rewardpreview")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_4"),RechargeRewardPreviewCell,100,0,1,220)
a.panel:getUIByName("Panel_54"):setTouchEnabled(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"addRedPoint",6530)
function _creatEventTb(a)
local b={}
b["Button_receive"]=function()
local b={}
local c=a._dataClass._rechargeRewardDbReader:getAllIds()
for d,e in ipairs(c)do
local f=a._dataClass._rechargeRewardDbReader:getRowById(e)
if a._dataClass._rechargeNum<f.buy_num then break end
if not a._dataClass._rechargeRewardRecord[e]then
b[#b+1]=e
end
end
a._proxy:getRechargeRewardRequest(b,function()a:refreshUI()end)
end
return b
end
_B(_M,"createTabSound",1962,"addNoter",2,"removeNoter",2)
function getName(a)return g.panelNameConst.activitySecretPassRechargeRewardPreviewPanel end
_B(_M,"dispose",1880)
function refreshUI(a)
local b=a._dataClass._rechargeRewardDbReader:getAllIds()
a._listView:resetData(b)
local c,d,e=a._dataClass:getRechargeRewardProgress()
local f=b[#b]
local g=1/f
local h=e/f-g/2
if h<g then h=0 end
a._listView:jumpToPercent(h*100)
end end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassSignItem",function(...) module(...,_SU"BaseUI",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SignRewardCell=_RM"activity.activitySecretPass.cell.SignRewardCell"
_B(_M,"ctor",4955,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_sign")
a:addChild(a.panel)
a.lb_signNum=a.panel:getUIByName("Label_daynum")
a.btn_buy=a.panel:getUIByName("Button_buy")
a.lb_price=a.panel:getUIByName("Label_buy")
a.lb_finished=a.panel:getUIByName("Label_37")
g.util.addLabelStrokeHex(a.lb_price,"4d654f",2)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_22"),SignRewardCell,120,0,1,650)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Button_buy"]=function()
if a._dataClass:isVip(1)then
g.alertSuspend:showAlert(lang("translate_4156"))
return
end
g.moduleManager.open(g.panelNameConst.activitySecretPassRechargeConfirmPanel,1)
end
return b
end
_B(_M,"createTabSound",1924,"addNoter",2,"removeNoter",2,"createInstance",239,"getName",504,"dispose",3902)
function refreshUI(a,b)
local c=a._dataClass._rechargeDbReader:getRowById(1)
a.lb_price:setText(string.format(lang("translate_3118"),c.price))
a.lb_price:setVisible(not a._dataClass:isVip(1))
a.lb_finished:setVisible(a._dataClass:isVip(1))
if a._dataClass:isVip(1)then
g.util:shader(a.btn_buy,1)
else
g.util:shader(a.btn_buy,0)
end
a.lb_signNum:setText(a._dataClass:getSignedDayNum())
local d=a._dataClass._signRewardDbReader:getAllIds()
a._listView:resetData(d)
if b==true then
local e=d[#d]
local f=1/e
local h=a._dataClass._today/e-f/2
if h<f then h=0 end
a._listView:jumpToPercent(h*100)
end
end end)
_R("game/modules/activity/activitySecretPass/ActivitySecretPassTaskItem",function(...) module(...,_SU"BaseUI",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TaskCell=_RM"activity.activitySecretPass.cell.TaskCell"
_B(_M,"ctor",5244,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_task")
a:addChild(a.panel)
a.lb_progress=a.panel:getUIByName("Label_JDnum")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.panel:getUIByName("Label_13"),a.timeChangeCallback,a,a.timeEndCallback,a)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_22"),TaskCell,114,2,1,602)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2,"createInstance",239,"getName",504)
function dispose(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._timeAdapter:dispose()
a._listView:dispose()
super:dispose()
end
_B(_M,"timeChangeCallback",3126)
function timeEndCallback(a)Logger.showTrace("跨天刷新")end
_B(_M,"refreshUI",7002) end)
_R("game/modules/activity/activitySecretPass/cell/PassRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
NORMAL=1
VIP=2
function ctor(a)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._tempWidgetTable={}
a._normalRewardIcon={}
a._advancedRewardIcon={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_mainCell")
a:addChild(a.panel)
a.progressBar_score=a.panel:getUIByName("ProgressBar_JD")
a.img_dot1=a.panel:getUIByName("Image_dot1")
a.img_dot2=a.panel:getUIByName("Image_dot2")
a.lb_score=a.panel:getUIByName("Label_score")
a._normalRewardPanel={}
a._normalRewardPanel[1]=a.panel:getUIByName("Panel_pt1")
a._advancedRewardPanel={}
for b=1,2 do
a._advancedRewardPanel[b]=a.panel:getUIByName("Panel_jj"..b)
end
a._rewardRcvPanel={}
a._rewardLockPanel={}
for c=1,2 do
a._rewardRcvPanel[c]=a.panel:getUIByName("Panel_receive"..c)
a._rewardLockPanel[c]=a.panel:getUIByName("Panel_lock"..c)
a._rewardLockPanel[c]:setTouchEnabled(false)
end
a._recvIcon={}
for d=1,3 do
a._recvIcon[d]=a.panel:getUIByName("Image_gou"..d)
end
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Panel_receive1"]=function()
local b={}
b[1]={id=a.data.id,type={1}}
a._proxy:getPassRewardRequest(b)
end
b["Panel_receive2"]=function()
if not a._dataClass:isVip(2)then
g.alertSuspend:showAlert(lang("translate_4159"))
return
end
local b={}
b[1]={id=a.data.id,type={2}}
a._proxy:getPassRewardRequest(b)
end
b["Panel_pt1"]=function()
Logger.showTrace("奖励Panel")
end
return b
end
function createTabSound(a)
local b={}
b["Panel_receive1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_receive2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
local d=a._dataClass:getPassRewardInfoById(b)
super.setData(a,d,c)
a.lb_score:setText(a.data.secret_edict_score)
local e=g.mainData.userdata.secret_pass_score
local f=a._dataClass:getPassRewardRequireById(b-1)
local h=a._dataClass:getPassRewardRequireById(b+1)
local i=0
local j=1
local k=(f+a.data.secret_edict_score)/2
if e<k then
i=0
elseif e==a.data.secret_edict_score then
i=50
else
if h==-1 then
j=a.data.secret_edict_score+(a.data.secret_edict_score-k)
i=(e-k)/(j-k)*100
else
j=(h+a.data.secret_edict_score)/2
i=(e-k)/(j-k)*100
end
end
a.progressBar_score:setPercent(i)
a.img_dot1:setVisible(i<50)
a.img_dot2:setVisible(i>=50)
a._proxy:clearWidgetTable(a._normalRewardIcon)
a._normalRewardIcon={}
a._proxy:clearWidgetTable(a._advancedRewardIcon)
a._advancedRewardIcon={}
for l=1,2 do
if a.data.secret_edict_reward[l]then
local m=g.priceIconFactory:createIconByTable(a.data.secret_edict_reward[l],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._normalRewardIcon[l]=m
a._normalRewardPanel[l]:addChild(m)
end
if a.data.advanced_reward[l]then
local n=g.priceIconFactory:createIconByTable(a.data.advanced_reward[l],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._advancedRewardIcon[l]=n
a._advancedRewardPanel[l]:addChild(n)
end
end
local o=a._dataClass:getPassRewardStateById(b)
Logger.showTrace(string.format(">>> %d\t奖励状态：普通=%d 高级=%d",b,o[1],o[2]))
for p=1,2 do
a._rewardLockPanel[p]:setVisible(o[p]==a._dataClass.UNAVAILABLE)
a._rewardRcvPanel[p]:setVisible(o[p]==a._dataClass.AVAILABLE)
a._rewardRcvPanel[p]:setTouchEnabled(o[p]==a._dataClass.AVAILABLE)
if p==1 then
a._recvIcon[1]:setVisible(o[1]==a._dataClass.RECEIVED)
else
a._recvIcon[2]:setVisible(a.data.advanced_reward[1]~=nil and o[2]==a._dataClass.RECEIVED)
a._recvIcon[3]:setVisible(a.data.advanced_reward[2]~=nil and o[2]==a._dataClass.RECEIVED)
end
if o[p]==a._dataClass.AVAILABLE then
if p==1 then
for q,r in ipairs(a._normalRewardIcon)do
r:setTouchEnabled(false)
end
else
if not a._dataClass:isVip(2)then
a._rewardLockPanel[p]:setVisible(true)
a._rewardRcvPanel[p]:setVisible(false)
else
for s,t in ipairs(a._advancedRewardIcon)do
t:setTouchEnabled(false)
end
end
end
elseif o[p]==a._dataClass.RECEIVED then
if p==1 then
for u,v in ipairs(a._normalRewardIcon)do
g.util:shader(v,1)
end
else
for w,x in ipairs(a._advancedRewardIcon)do
g.util:shader(x,1)
end
end
end
end
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",4601) end)
_R("game/modules/activity/activitySecretPass/cell/RechargeRewardPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activitySecretPass.cell.RewardCell"
MARK_RES=g.resPathConst.PublicSourceIcon.."public_icon_gou.png"
function ctor(a)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._listView=nil
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_rewardpreviewCell")
a:addChild(a.panel)
a.lb_num=a.panel:getUIByName("Label_JDTnum")
a.progressBar_num=a.panel:getUIByName("ProgressBar_JD")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_43"),nil,60,5,1,60)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
local c=a.data.id
b=RewardCell:new(2,true,MARK_RES,function()
return a._dataClass._rechargeRewardRecord[a.data.id]
end)
b:setCellType("RewardCell")
return b
end,a)
a.panel_lock=a.panel:getUIByName("Panel_lock3")
a.panel_lock:setZOrder(3)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function setData(a,b,c)
local d=a._dataClass._rechargeRewardDbReader:getRowById(b)
super.setData(a,d,c)
a.lb_num:setText(a.data.buy_num..lang("translate_440"))
local e=a._dataClass._rechargeNum
local f=a._dataClass:getRechargeRewardRequireById(b-1)
local g=a._dataClass:getRechargeRewardRequireById(b+1)
local h=0
local i=1
local j=(f+a.data.buy_num)/2
if e<j then
h=0
elseif e==a.data.buy_num then
h=50
else
if g==-1 then
i=a.data.buy_num+(a.data.buy_num-f)
h=math.min((e-j)/(i-j)*100,50)
elseif b==1 then
i=(g+a.data.buy_num)/2
if e<=a.data.buy_num then
h=50*(e-j)/(a.data.buy_num-j)
else
h=50+100*(e-a.data.buy_num)/(i-a.data.buy_num)
end
else
i=(g+a.data.buy_num)/2
h=(e-j)/(i-j)*100
end
end
a.progressBar_num:setPercent(h)
a.panel_lock:setVisible(e<a.data.buy_num)
a._listView:resetData(a.data.buy_reward)
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",1880) end)
_R("game/modules/activity/activitySecretPass/cell/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",6298)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
if a._markImg then
a._markImg:removeFromParentAndCleanup(true)
a._markImg=nil
end
if a._hasMark and a._markFunc()then
a._markImg=ImageView:create()
a._markImg:setAnchorPoint(CCPoint(0.5,0.5));
a._markImg:loadTexture(a._markRes)
local d=SIZE[a._sizeType]
a._markImg:setPosition(ccp(d/2,d/2))
a:addChild(a._markImg)
end
end
function dispose(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if a._markImg then
a._markImg:removeFromParentAndCleanup(true)
a._markImg=nil
end
super:dispose()
end end)
_R("game/modules/activity/activitySecretPass/cell/SignRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
MARK_RES=g.resPathConst.PublicSourceIcon.."public_icon_gou.png"
function ctor(a)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._normalRewardIcon={}
a._advancedRewardIcon={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_signCell")
a:addChild(a.panel)
a.lb_day=a.panel:getUIByName("Label_signday")
a.lb_w8ForSign=a.panel:getUIByName("Label_Dsign")
a.btn_sign=a.panel:getUIByName("Button_sign")
a.btn_recv=a.panel:getUIByName("Button_jxsign")
a.panel:getUIByName("Label_JXsign"):setVisible(true)
a.btn_reSign=a.panel:getUIByName("Button_busign")
a._normalRewardWidget={}
a._normalRewardWidget[1]={
rewardPanel=a.panel:getUIByName("Panel_icon1"),
lockPanel=a.panel:getUIByName("Panel_lock1"),
lockImage=a.panel:getUIByName("Image_lock1"),
finishedImage=a.panel:getUIByName("Image_gou1")
}
a._advancedRewardWidget={}
a._advancedRewardWidget[1]={
rewardPanel=a.panel:getUIByName("Panel_icon3"),
lockPanel=a.panel:getUIByName("Panel_lock2"),
lockImage=a.panel:getUIByName("Image_lock2"),
finishedImage=a.panel:getUIByName("Image_gou2")
}
a._advancedRewardWidget[2]={
rewardPanel=a.panel:getUIByName("Panel_icon4"),
lockPanel=a.panel:getUIByName("Panel_lock3"),
lockImage=a.panel:getUIByName("Image_lock3"),
finishedImage=a.panel:getUIByName("Image_gou3")
}
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",7752,"createTabSound",4388)
function setData(a,b,c)
local d=a._dataClass._signRewardDbReader:getRowById(b)
super.setData(a,d,c)
a.lb_day:setText(string.format(lang("translate_4158"),a.data.sign_day))
a._proxy:clearWidgetTable(a._normalRewardIcon)
a._normalRewardIcon={}
a._proxy:clearWidgetTable(a._advancedRewardIcon)
a._advancedRewardIcon={}
for e=1,2 do
if a.data.sign_in_reward[e]and a._normalRewardWidget[e]then
local f=g.priceIconFactory:createIconByTable(a.data.sign_in_reward[e],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._normalRewardIcon[e]=f
a._normalRewardWidget[e].rewardPanel:addChild(f)
end
if a.data.advanced_sign_reward[e]and a._advancedRewardWidget[e]then
local h=g.priceIconFactory:createIconByTable(a.data.advanced_sign_reward[e],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._advancedRewardIcon[e]=h
a._advancedRewardWidget[e].rewardPanel:addChild(h)
end
end
local i=a._dataClass._signRewardRecord[b]
a.lb_w8ForSign:setVisible(false)
a.btn_sign:setVisible(false)
a.btn_recv:setVisible(false)
a.btn_reSign:setVisible(false)
local j=-1
if not i.sign then
if a.data.sign_day>a._dataClass._today then
a.lb_w8ForSign:setVisible(true)
a.lb_w8ForSign:setText(lang("ui_4730"))
j=0
elseif a.data.sign_day<a._dataClass._today then
a.btn_reSign:setVisible(true)
j=-1
else
a.btn_sign:setVisible(true)
j=1
end
else
if not i.rare and a._dataClass:isVip(1)then
a.btn_recv:setVisible(true)
j=2
else
a.lb_w8ForSign:setVisible(true)
a.lb_w8ForSign:setText(lang("translate_3580"))
j=3
end
end
a._normalRewardWidget[1].lockImage:setVisible(false)
a._advancedRewardWidget[1].lockImage:setVisible(not a._dataClass:isVip(1))
a._advancedRewardWidget[2].lockImage:setVisible(not a._dataClass:isVip(1)and(a.data.advanced_sign_reward[2]~=nil))
a._normalRewardWidget[1].lockPanel:setVisible(a.data.sign_day>a._dataClass._today)
a._advancedRewardWidget[1].lockPanel:setVisible(a.data.sign_day>a._dataClass._today)
a._advancedRewardWidget[2].lockPanel:setVisible(a.data.sign_day>a._dataClass._today and(a.data.advanced_sign_reward[2]~=nil))
a._normalRewardWidget[1].finishedImage:setVisible(i.sign)
a._advancedRewardWidget[1].finishedImage:setVisible(i.rare)
a._advancedRewardWidget[2].finishedImage:setVisible(i.rare and(a.data.advanced_sign_reward[2]~=nil))
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",4601) end)
_R("game/modules/activity/activitySecretPass/cell/TaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivitySecretPassProxy=_RM"activity.activitySecretPass.ActivitySecretPassProxy"
RewardCell=_RM"activity.activitySecretPass.cell.RewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._stateWidget={}
a._listView=nil
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_secret_edict_taskCell")
a:addChild(a.panel)
a.lb_desc=a.panel:getUIByName("Label_desc")
a.lb_progress=a.panel:getUIByName("Label_process")
a._stateWidget[a._dataClass.UNAVAILABLE]=a.panel:getUIByName("Button_goto")
a._stateWidget[a._dataClass.AVAILABLE]=a.panel:getUIByName("Button_get")
a._stateWidget[a._dataClass.RECEIVED]=a.panel:getUIByName("Image_done")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,100,5,1,100)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new(5)
b:setCellType("RewardCell")
return b
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",5217,"createTabSound",3363)
function setData(a,b,c)
local d=a._dataClass._taskDbReader:getRowById(b)
super.setData(a,d,c)
local e,f=a._dataClass:getTaskStateById(b)
a.lb_desc:setText(a.data.desc)
a.lb_progress:setText(string.format("%d/%d",math.min(f,a.data.taskGoal),a.data.taskGoal))
a._listView:resetData(a.data.reward)
for g,h in pairs(a._stateWidget)do
h:setVisible(g==e)
end
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",1880) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyBigItem",function(...) module(...,_SM"activity.activityTKCeremony.ActivityTKCeremonyItem",_PS)
function getJsonName(a)return"UI_TKCeremony_main_cell2"end end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyBuyExpItem",function(...) module(...,_SU"BaseListViewCell",_PS)
activityTKCeremonyproxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
_B(_M,"dispose",964,"ctor",775,"initLayout",7272,"setData",6554)
function createTabEvent(a)
local b={}
b["Button_expend"]=function()
activityTKCeremonyproxy:buyExpAndCheck(a.index,a.data)
end
return b
end
_B(_M,"createTabSound",1939) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyBuyExpPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityTKCeremonyBuyExpItem=_RM"activity.activityTKCeremony.ActivityTKCeremonyBuyExpItem"
activityTKCeremonyData=g.mainData.activityTKCeremonyData
_B(_M,"ctor",2049,"initPanel",3796)
function initComp(a)
a.numLab=a.panel:getUIByName("Label_num")
a.expLab=a.panel:getUIByName("Label_exp")
local b=activityTKCeremonyData.config.buyGold
a.buyExpTb={}
for c=1,3 do
local d=ActivityTKCeremonyBuyExpItem:new()
d:setData(b[c],c)
a.buyExpTb[c]=d
a.panel:getUIByName("Panel_pos"..c):addChild(d)
end
a:onRefreshPanel()
a:regNote()
end
function onRefreshPanel(a,b)
a.numLab:setText(string.format("%d/%d",activityTKCeremonyData.buyExpNum,activityTKCeremonyData.config.buyExp_num))
a.expLab:setText(activityTKCeremonyData.exp)
end
function getName(a)return g.panelNameConst.activityTKCeremonyBuyExpPanel end
_B(_M,"clear",992,"regNote",1460,"removeNote",865) end)
_A("game/modules/activity/activityTKCeremony/ActivityTKCeremonyBuyItem","game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyBuyItem")
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityTKCeremonyBuyItem=_RM"activity.activityTKCeremony.ActivityTKCeremonyBuyItem"
activityTKCeremonyData=g.mainData.activityTKCeremonyData
activityTKCeremonyProxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
_B(_M,"ctor",2880,"initPanel",3797)
function initComp(a)
a.buyBtn1=a.panel:getUIByName("Button_goldrecharge1")
a.buyBtn2=a.panel:getUIByName("Button_goldrecharge2")
local b=a.panel:getUIByName("ListView_1")
local c=a.panel:getUIByName("ListView_2")
local d=a.panel:getUIByName("Label_des_dianfeng")
local e=a.panel:getUIByName("Label_des_zhuoyue")
a.rechargeLab=a.panel:getUIByName("Label_recharge")
a.buyBtn1:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.buyBtn2:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local f=activityTKCeremonyData.config
d:setText(f.des_dianfeng)
e:setText(f.des_zhuoyue)
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
a.rewardLVA1=ListViewWithBaseCellAdapter:new()
a.rewardLVA1:regUI(b,ActivityTKCeremonyBuyItem,80,0,5,80,0)
c:setDirection(SCROLLVIEW_DIR_VERTICAL)
c:setTouchEnabled(true)
a.rewardLVA2=ListViewWithBaseCellAdapter:new()
a.rewardLVA2:regUI(c,ActivityTKCeremonyBuyItem,80,0,5,80,0)
a:setData()
a:regNote()
end
function setData(a)
local b=activityTKCeremonyData.config
a.rewardLVA1:resetData(b.goldrecharge1)
a.rewardLVA2:resetData(b.goldrecharge2)
a:onRefreshPanel()
end
function onRefreshPanel(a)
a.rechargeLab:setText(activityTKCeremonyData.rechargeGold)
local b=activityTKCeremonyData.rechargeGold
local c=activityTKCeremonyData.config.recharge_gold
local d=activityTKCeremonyData.discountPack
for e=1,2 do
local f=a["buyBtn"..e]
if b<c[e]then
a.buttonState[e]=1
g.util:shader(f,0,true)
f:setTouchEnabled(true)
f:setTitleText(string.format(lang("translate_2187"),c[e]/10))
elseif not d[e]then
a.buttonState[e]=2
g.util:shader(f,0,true)
f:setTouchEnabled(true)
f:setTitleText(lang("friend_5"))
else
a.buttonState[e]=3
g.util:shader(f,1,true)
f:setTouchEnabled(false)
f:setTitleText(lang("ui_627"))
end
end
end
function getName(a)return g.panelNameConst.activityTKCeremonyBuyPanel end
_B(_M,"clear",4349,"createTabSound",3362,"createEventTable",4380)
function btnHandler(a,b)
if a.buttonState[b]==1 then
g.moduleManager.open(g.panelNameConst.vipPanel)
else
activityTKCeremonyProxy:fetchDiscountReward(b)
end
end
_B(_M,"regNote",1461,"removeNote",866) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityTKCeremonyItemCell=_RM"activity.activityTKCeremony.ActivityTKCeremonyItemCell"
activityTKCeremonyProxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
activityTKCeremonyData=g.mainData.activityTKCeremonyData
_B(_M,"createInstance",199,"ctor",1019)
function initlayout(a)
a.panel=g.baseJsonUI:new(a:getJsonName())
a:addChild(a.panel)
a.lvLab=a.panel:getUIByName("Label_des_lv")
a.lvLab2=a.panel:getUIByName("Label_des_lv2")
a.getPnl1=a.panel:getUIByName("Panel_get1")
a.getPnl2=a.panel:getUIByName("Panel_get2")
a.rewardPnl1=a.panel:getUIByName("Panel_reward1")
a.rewardPnl2=a.panel:getUIByName("Panel_reward2")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.reward1={}
a.reward2={}
local b
b=ActivityTKCeremonyItemCell:new()
a.rewardPnl1:addChild(b)
b:setPosition(ccp(0,-80))
a.reward1[1]=b
b=ActivityTKCeremonyItemCell:new()
a.rewardPnl1:addChild(b)
b:setPosition(ccp(0,-80*2-8))
a.reward1[2]=b
b=ActivityTKCeremonyItemCell:new()
a.rewardPnl2:addChild(b)
b:setPosition(ccp(0,-80))
a.reward2[1]=b
b=ActivityTKCeremonyItemCell:new()
a.rewardPnl2:addChild(b)
b:setPosition(ccp(0,-80*2-8))
a.reward2[2]=b
end
function getJsonName(a)return"UI_TKCeremony_main_cell"end
function setData(a,b,c)
super.setData(a,b,c)
a.lvLab:setText("LV."..c)
a.lvLab2:setText("LV."..c)
local d=b.sData
local e=nil
local f=nil
if activityTKCeremonyData.level>=d.activity_level then
if b.reward1 then
e=3
end
if b.reward2 then
f=3
end
e=e or 2
f=f or 2
else
e=1
f=1
end
if not activityTKCeremonyData.isAdvanced then
f=4
end
for g=1,2 do
if d.activity_reward1[g]then
a.reward1[g]:setVisible(true)
a.reward1[g]:setReward(d.activity_reward1[g])
a.reward1[g]:setState(e)
else
a.reward1[g]:setVisible(false)
end
end
for h=1,2 do
if d.activity_reward2[h]then
a.reward2[h]:setVisible(true)
a.reward2[h]:setReward(d.activity_reward2[h])
a.reward2[h]:setState(f)
else
a.reward2[h]:setVisible(false)
end
end
a.getPnl1:setTouchEnabled(e==2)
a.getPnl2:setTouchEnabled(f==2)
end
_B(_M,"createTabSound",3386)
function createEventTable(a)
local b={}
b["Panel_get1"]=function()activityTKCeremonyProxy:fetchReward(a.data,1)end
b["Panel_get2"]=function()activityTKCeremonyProxy:fetchReward(a.data,2)end
return b
end
_B(_M,"clearData",4257,"dispose",224) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyItemCell",function(...) module(...,_SU"BaseUI",_PS)
activityTKCeremonyProxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1019,"initlayout",7375,"setState",7550,"setReward",5614,"clearData",2250,"dispose",224) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityTKCeremonyItem=_RM"activity.activityTKCeremony.ActivityTKCeremonyItem"
ActivityTKCeremonyBigItem=_RM"activity.activityTKCeremony.ActivityTKCeremonyBigItem"
activityTKCeremonyProxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
activityTKCeremonyData=g.mainData.activityTKCeremonyData
BG_RES_PATH=g.resPathConst.Icon.."jieriqingdian/"
function ctor(a)a:dataReady()end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_TKCEREMONY)
a:loadRes()
a:initlayout()
a:setDataToUI()
a:refreshRedP()
a:regNote()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.timeLab=a.panel:getUIByName("Label_countDown")
a.adPicImg=a.panel:getUIByName("Image_adPic")
a.expBar=a.panel:getUIByName("ProgressBar_13")
a.expLab=a.panel:getUIByName("Label_exp")
a.lvLab=a.panel:getUIByName("Label_lv")
a.taskRedP=a.panel:getUIByName("Image_getExpRedP")
a.gotoRedP=a.panel:getUIByName("Image_gotoRedP")
a.getAllBtn=a.panel:getUIByName("Button_getAll")
local b=a.panel:getUIByName("Label_des2")
local c=a.panel:getUIByName("Panel_cellBg")
local d=ActivityTKCeremonyBigItem:new()
a.lastCell=d
c:addChild(d)
a.rewardLV=a.panel:getUIByName("ListView_6")
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(a.rewardLV,ActivityTKCeremonyItem,104,0,1,392,0)
b:setText(activityTKCeremonyData.config.adv_des)
g.util.addLabelStroke(a.timeLab,ccc3(35,16,54))
g.util.addLabelStroke(a.expLab,ccc3(35,16,54))
a.panel:getUIByName("Button_getExp"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:getUIByName("Button_buyLv"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.getAllBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.adPicImg:loadTexture(BG_RES_PATH..activityTKCeremonyData.config.adPic)
a:initTimer()
end
function refreshRedP(a)
a.taskRedP:setVisible(activityTKCeremonyData.redPoint.taskRedP:getState())
a.gotoRedP:setVisible(activityTKCeremonyData.redPoint.rechargePackRedP:getState())
end
_B(_M,"loadRes",622,"removeRes",631,"createTabSound",6063)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_getExp"]=function()g.moduleManager.open(g.panelNameConst.activityTKCeremonyTaskPanel)end
b["Button_buyLv"]=function()g.moduleManager.open(g.panelNameConst.activityTKCeremonyBuyExpPanel)end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,54)end
b["Button_goto"]=function()
if activityTKCeremonyProxy:checkTime()then
g.moduleManager.open(g.panelNameConst.activityTKCeremonyBuyPanel)
end
end
b["Button_getAll"]=function()activityTKCeremonyProxy:fetchAllReward()end
return b
end
function setDataToUI(a)
a:refreshExp()
local b={}
local c=#activityTKCeremonyData.rewardList
for d,e in ipairs(activityTKCeremonyData.rewardList)do
if d<c then
table.insert(b,e)
end
end
a.rewardLVA:resetData(b)
a.lastCell:setData(activityTKCeremonyData.rewardList[c],c)
end
function refreshExp(a)
local b,c=activityTKCeremonyProxy:culculateExp(activityTKCeremonyData.level)
if c~=0 then
a.expLab:setText(b.."/"..c)
a.expBar:setPercent(b/c*100)
else
a.expLab:setText("max")
a.expBar:setPercent(100)
end
a.lvLab:setText("LV."..activityTKCeremonyData.level)
end
function initTimer(a)
a.actTimer=LessTimeLabelAdapter:new()
a.actTimer:regInfo(a.timeLab,a.lessTimerChangeFunc,a)
a.actTimer:setLessTime(a.db.endTime-g.timeManager:getServerTime())
end
_B(_M,"lessTimerChangeFunc",1858)
function getName(a)return g.panelNameConst.activityTKCeremonyPanel end
_B(_M,"dispose",4052,"regNote",4753,"removeNote",3679) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyProxy",function(...) module(...,_SC"BaseProxy",_PS)
activityTKCeremonyData=g.mainData.activityTKCeremonyData
TITLE_PIC={
"public_word_dianfeng",
"public_word_zhuoyue",
}
_ins=nil
_B(_M,"ins",951,"ctor",1011)
function essentialData(a)return{activityTKCeremonyData}end
_B(_M,"fetchReward",6696)
function onFetchReward(a,b,c,d)
c["reward"..d]=true
local e=c.sData["activity_reward"..d]
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
activityTKCeremonyData.redPoint.rewardRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH)
end
function fetchAllReward(a,b,c)
if not a:checkTime()then
return
end
local d=activityTKCeremonyData.level
local e=activityTKCeremonyData.isAdvanced
local f=activityTKCeremonyData.rewardList
local h={}
for i,j in ipairs(f)do
if i<=d then
if not j.reward1 or(e and not j.reward2)then
table.insert(h,j)
end
else
break
end
end
if#h>=1 then
if g.mainData.bagData:checkBagIsFull()then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_ALL_REWARD,function(b,c)a:onFetchAllReward(b,h)end,{})
end
else
g.alertSuspend:showAlert(lang("translate_2180"))
end
end
function onFetchAllReward(a,b,c)
local d={}
local e=activityTKCeremonyData.isAdvanced
for f,h in ipairs(c)do
if not h.reward1 then
d=g.util:mergeTable(d,h.sData.activity_reward1)
h.reward1=true
end
if e and not h.reward2 then
d=g.util:mergeTable(d,h.sData.activity_reward2)
h.reward2=true
end
end
d=g.util:mergeRewards(d)
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
activityTKCeremonyData.redPoint.rewardRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH)
end
_B(_M,"fetchTaskReward",6478)
function onFetchTaskReward(a,b,c)
c.gotten=true
local d=c.sData.mission_exp
local e=clone(c.sData.mission_reward,true)
table.insert(e,{g.priceTypeConst.TK_CEREMONY_EXP,0,d})
activityTKCeremonyData:setExp(activityTKCeremonyData.exp+d)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
activityTKCeremonyData.redPoint.taskRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)
sendNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG)
end
function fetchAllTaskReward(a)
if not a:checkTime()then
return
end
local b=activityTKCeremonyData.taskList
local c={}
for d,e in ipairs(b)do
local f=e.progress
local h=e.sData.num
if f>=h and not e.gotten then
table.insert(c,e)
end
end
if#c>=1 then
if g.mainData.bagData:checkBagIsFull()then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_ALL_TASK_REWARD,function(b,d)a:onFetchAllTaskReward(b,c)end,{})
end
else
g.alertSuspend:showAlert(lang("translate_2180"))
end
end
function onFetchAllTaskReward(a,b,c)
local d=0
local e={}
for f,h in ipairs(c)do
d=d+h.sData.mission_exp
e=g.util:mergeTable(e,h.sData.mission_reward)
h.gotten=true
end
table.insert(e,{g.priceTypeConst.TK_CEREMONY_EXP,0,d})
e=g.util:mergeRewards(e)
activityTKCeremonyData:setExp(activityTKCeremonyData.exp+d)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
activityTKCeremonyData.redPoint.taskRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)
sendNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG)
end
function buyExpAndCheck(a,b,c)
if not a:checkTime()then
return
end
if activityTKCeremonyData.buyExpNum<activityTKCeremonyData.config.buyExp_num then
local d=c[2]
if g.mainData.userdata:getGoldRecharge()<d then
g.alertSuspend:showAlert(lang("world_team_23"))
else
local e=
function()
a:buyExp(b,c)
end
local f={sureCb=e,tip1=string.format(lang("translate_2181"),d),spendNum=d}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)
end
else
g.alertSuspend:showAlert(lang("translate_246"))
end
end
function buyExp(a,b,c)
if not a:checkTime()then
return
end
if activityTKCeremonyData.buyExpNum<activityTKCeremonyData.config.buyExp_num then
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_BUY_EXP,function(d,e)a:onBuyExp(d,b,c)end,{b})
else
g.alertSuspend:showAlert(lang("translate_246"))
end
end
function onBuyExp(a,b,c,d)
local e=d[1]
activityTKCeremonyData.buyExpNum=activityTKCeremonyData.buyExpNum+1
activityTKCeremonyData:setExp(activityTKCeremonyData.exp+e)
g.mainData.userdata:delGoldRecharge(d[2])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{g.priceTypeConst.TK_CEREMONY_EXP,0,e}})
activityTKCeremonyData.redPoint.rewardRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_BUY_EXP_REFRESH)
sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)
end
function fetchDiscountReward(a,b)
if not a:checkTime()then
return
end
local c=activityTKCeremonyData.config["goldrecharge"..b]
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_DISCOUNT_REWARD,function(c,d)a:onFetchDiscountReward(c,b)end,{b})
end
end
function onFetchDiscountReward(a,b,c)
activityTKCeremonyData.discountPack[c]=true
local d=activityTKCeremonyData.config["goldrecharge"..c]
for e,f in ipairs(d)do
if f[1]==g.priceTypeConst.TK_CEREMONY_EXP then
a:setExp(activityTKCeremonyData.exp+f[3])
end
end
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(
g.panelNameConst.gainItemListInfoCustomPanel,
{items=d,pic=string.format("%sword/%s.png",g.resPathConst.PublicSource,TITLE_PIC[c])}
)
activityTKCeremonyData.redPoint.rechargePackRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH)
sendNotification(g.noteConst.NOTE_TKCEREMONY_DISCOUNT_PACK_CHG)
end
function culculateExp(a,b)
local c,d=0,0
if b>=#activityTKCeremonyData.dbData:getAllIds()then
return c,d
end
local e=0
if b>0 then
e=activityTKCeremonyData.rewardList[b].sData.activity_exp
end
local f=activityTKCeremonyData.rewardList[b+1]
c=activityTKCeremonyData.exp-e
d=f.sData.activity_exp-e
return c,d
end
function checkTime(a)
local b=activityTKCeremonyData.dbData.endTime
if g.timeManager:getServerTime()<b then
return true
else
g.alertSuspend:showAlert(lang("newYear_5"))
return false
end
end end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyTaskItem",function(...) module(...,_SU"BaseListViewCell",_PS)
activityTKCeremonyproxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
_B(_M,"dispose",964,"ctor",775,"initLayout",7772,"setData",5915,"dealRewards",7600,"getRewardIcon",7789,"removeItems",1280,"dataChange",7873,"createIcon",7015)
function clearData(a)a:removeItems()super.clearData(a)end
function createTabEvent(a)
local b={}
b["Button_goto"]=function()g.linkTargetManager:linkById(a.data.sData.link_target_id)end
b["Button_get"]=function()activityTKCeremonyproxy:fetchTaskReward(a.data)end
return b
end
_B(_M,"createTabSound",3363) end)
_R("game/modules/activity/activityTKCeremony/ActivityTKCeremonyTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityTKCeremonyTaskItem=_RM"activity.activityTKCeremony.ActivityTKCeremonyTaskItem"
activityTKCeremonyData=g.mainData.activityTKCeremonyData
activityTKCeremonyProxy=_RM("activity.activityTKCeremony.ActivityTKCeremonyProxy"):ins()
_B(_M,"ctor",2049,"initPanel",5497)
function initComp(a)
a.dailyTaskLab=a.panel:getUIByName("Label_integral")
a.desLab=a.panel:getUIByName("Label_des")
a.getAllBtn=a.panel:getUIByName("Button_getAll")
local b=a.panel:getUIByName("ListView_reward")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
a.taskLVA=ListViewWithBaseCellAdapter:new()
a.getAllBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.taskLVA:regUI(b,ActivityTKCeremonyTaskItem,134,10,1,760,0)
a.desLab:setText(activityTKCeremonyData.config.task_show)
a:onRefreshRewardPanel()
a:regNote()
end
_B(_M,"onRefreshRewardPanel",156)
function onGetReward(a,b)
local c=activityTKCeremonyData.taskList
local d={}
for e,f in ipairs(c)do
if g.mainData.openSwitchData:isAlreadyOpen(f.sData.function_node)then
table.insert(d,f)
end
end
local h=function(b,c)
return a:taskListSort(b,c)
end
table.sort(d,h)
local i=0
for j=#d,1,-1 do
if not d[j].gotten then
break
end
i=i+1
end
a.dailyTaskLab:setText(string.format("%d/%d",g.mainData.dayTaskData:getScore(),activityTKCeremonyData.config.integration))
a.taskLVA:resetData(d)
end
_B(_M,"taskListSort",4893,"taskListState",3853)
function getName(a)return g.panelNameConst.activityTKCeremonyTaskPanel end
_B(_M,"clear",2963,"regNote",1462,"removeNote",867)
function createTabEvent(a)
local b={}
b["Button_getAll"]=function()activityTKCeremonyProxy:fetchAllTaskReward()end
return b
end
_B(_M,"createTabSound",1946) end)
_R("game/modules/activity/actraffle/ActivityFamousRaffleAchievePanel",function()return function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actraffle.FamousRaffleProxy"
ShelfItem=_RM"activity.actraffle.ActivityFamousShelfCell"
RewardItem=_RM"activity.actraffle.ActivityFamousRewardCell"
RechargeItem=_RM"activity.actraffle.ActivityFamousRewardCell2"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
local MAX_RECHARGE_NUM=5
function ctor(a,b,c)
super.ctor(a)
a._allType=nil
a._cur_type_index=1
a._cur_index=1
a._btnList={}
a._proxy=RaffleProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
Logger.showInfo("self._data---%s",a._data)
a:initData()
a:_initLayout()
a:addNoter()
a:setBlackBg()
end
function addNoter(a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_RECHARGE,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_DAILY,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_REDPOINT,a.refreshRedPoint,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REWARD_REC,a.cbRecSuccess,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TIME_REFRESH,a.updateLayer,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_RECHARGE,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_DAILY,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_REDPOINT,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REWARD_REC,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TIME_REFRESH,a)
end
_B(_M,"dataReady",2)
function initData(a)
a._allTypeData=g.databaseManager.activityFamousRaffleReader:getAllType()
a._allTaskStatus=g.mainData.actFamousraffleData:getDataByStr("taskRewardStatus")
if not a._allTaskStatus then
local b=g.databaseManager.activityFamousRaffleReader:getAllIds()
for c,d in pairs(b)do
a._allTaskStatus[d]=false
end
end
end
_B(_M,"getTypeDataByIndex",751,"getInfoDataByIndex",2727)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_Famousraffle_mission")
a:addWidget(a.panel)
a.panel:addEvent(a:_createEventTab())
a._label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a._label_time,ccc3(0x83,0x00,0x92))
a._panel_leftoption=a.panel:getUIByName("Panel_leftoption")
a._panel_buttons=a.panel:getUIByName("Panel_buttons")
a._img_missionbg=a.panel:getUIByName("Image_missionbg")
a._btn_buy=a.panel:getUIByName("Button_get")
a._lab_leftNum=a.panel:getUIByName("Label_limitnum")
a._lab_recharge=a.panel:getUIByName("Label_quest")
a._img_box1=a.panel:getUIByName("Image_box1")
a._img_box2=a.panel:getUIByName("Image_box2")
a._img_box3=a.panel:getUIByName("Image_box3")
a._img_redPoint=a.panel:getUIByName("Image_reddot")
a._listreward=a.panel:getUIByName("ListView_cellintro")
a._listreward:setDirection(SCROLLVIEW_DIR_VERTICAL)
a._listreward:setTouchEnabled(true)
a._listreward:setBounceEnabled(true)
a._listView_reward=ListViewWithBaseCellAdapter:new()
a._listView_reward:regUI(a._listreward,RewardItem,130,0,1,120)
a.listView_recharge=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_recharge,nil,100,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
for b=1,5 do
a["_lab_cost"..b]=a.panel:getUIByName("Label_cost_"..b)
a["_img_box_red"..b]=a.panel:getUIByName("Image_button"..b.."red")
a["Button_activity"..b]=a.panel:getUIByName("Button_cost_"..b)
end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local c={}
c[a.Button_activity1]=function()a:listButtonCallback(1)end
c[a.Button_activity2]=function()a:listButtonCallback(2)end
c[a.Button_activity3]=function()a:listButtonCallback(3)end
c[a.Button_activity4]=function()a:listButtonCallback(4)end
c[a.Button_activity5]=function()a:listButtonCallback(5)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.Button_activity1)
a:initBtnTypeList()
a:btnTypeClickFunc()
end
_B(_M,"updateLayer",189)
function initBtnTypeList(a)
local b=0
local c=285-40
local d=50
for e,f in pairs(a._allTypeData)do
if f and f[1]then
local g=f[1]
local h=ShelfItem:new(g)
a._btnList[g.type]=h
h:setPosition(ccp(b,c-d*(#a._btnList-1)))
local i=function()
a:btnTypeClickFunc(g.type)
end
h:setClickCallBack(i)
a._panel_leftoption:addChild(h)
end
end
a:refreshRedPoint()
end
_B(_M,"btnTypeClickFunc",5465,"setNodeVisibleByCurType",5727)
function listButtonCallback(a,b)
a:setCurIndex(b)
a:updateRechargeList()
local c=a._allTypeData[a._cur_type_index][a._cur_index]
local d=g.mainData.actFamousraffleData:getTaskStatusByTaskId(c.id)
a._lab_leftNum:setText(lang("ui_113")..(c.dailybuy_times-d.taskFinishNum).."/"..c.dailybuy_times)
a._img_redPoint:setVisible(d.status==2)
if d.status==3 then
g.util:shader(a._btn_buy,1,true)
else
g.util:shader(a._btn_buy,0,true)
end
a._img_box1:setVisible(a._cur_index==1)
a._img_box2:setVisible(a._cur_index==2)
a._img_box3:setVisible(a._cur_index>2)
end
function updateRewardList(a)
local b=a:getInfoDataByIndex()
if b then
if a._cur_type_index==1 or a._cur_type_index==3 then
a._listView_reward:resetData(b)
else
a:updateRechargeInfo(b)
end
end
end
function updateRechargeList(a)
local b=a._allTypeData[a._cur_type_index][a._cur_index]
a._listViewAdapter:resetData(b.reward_content)
a._lab_recharge:setText(b.reward_des)
end
_B(_M,"refreshRedPoint",2483,"cellCreater",4086)
function updateRechargeInfo(a,b)
for c=1,MAX_RECHARGE_NUM do
local d=b[c]
local e=tostring(d.reward_des)
local f,h=e:gsub("%D+","")
local i=f..lang("currency")
a["_lab_cost"..c]:setText(i)
a["_lab_cost"..c]:setVisible(true)
g.util.addLabelStroke(a["_lab_cost"..c],ccc3(0xb5,0x5f,0x4b))
local j=g.mainData.actFamousraffleData:getTaskStatusByTaskId(d.id)
a["_img_box_red"..c]:setVisible(j.status==2)
end
a:listButtonCallback(a._cur_index)
end
_B(_M,"_createEventTab",4203,"_createTabSound",4375)
function _buyHandler(a,b)
local c=a._allTypeData[a._cur_type_index][a._cur_index]
if c then
local d=g.mainData.actFamousraffleData:getTaskStatusByTaskId(c.id)
if d.status==1 then
local e=function()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
g.alertManager:showAlert(lang("translate_2853"),e,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
elseif d.status==2 then
a._proxy:receiveReward(c)
elseif d.status==3 then
g.alertSuspend:showAlert(lang("translate_2854"))
end
end
end
_B(_M,"cbRecSuccess",4555,"cbRaffleRefresh",4300,"setCurIndex",554)
function getName(a)return g.panelNameConst.activityFamousRaffleAchievePanel end
_B(_M,"dispose",3062) end end,true)
_R("game/modules/activity/actraffle/ActivityFamousRaffleHeroCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_Famousraffle_main_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._loc_hero=a.panel:getUIByName("Panel_hero_lihui")
end
_B(_M,"updateLayer",7800,"clearArmature",3993,"setData",2324,"createTabSound",533,"createEventTable",533,"dispose",974) end)
_R("game/modules/activity/actraffle/ActivityFamousRaffleRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actraffle.FamousRaffleProxy"
DropItemCell=_RM"copy.common.DropItemCell"
RaffleConst=_RC"RaffleConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
_B(_M,"ctor",6174,"addNoter",2,"removeNoter",2,"_initLayout",8344,"_setItemContainerData",7517,"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933,"_getReward",4770,"cbRaffleRefresh",2)
function getName(a)return g.panelNameConst.activityFamousRaffleRewardPanel end
_B(_M,"dispose",1025) end)
_R("game/modules/activity/actraffle/ActivityFamousRewardCell",function()return function(...) module(...,_SU"BaseListViewCell",_PS)
RaffleProxy=_RM"activity.actraffle.FamousRaffleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardItem=_RM"activity.actraffle.ActivityFamousRewardCell2"
UIEffectUtil=_RU"UIEffectUtil"
local TASK_STATUS={
LUCK=1,
CAN_REC=2,
HAS_REC=3
}
function ctor(a)
a._status=TASK_STATUS.CAN_REC
a._proxy=RaffleProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_Famousraffle_missioncell2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._Lab_des=a.panel:getUIByName("Label_des")
a._Lab_times=a.panel:getUIByName("Label_times")
a._Btn_rec=a.panel:getUIByName("Button_receive")
a.listView_list=a.panel:getUIByName("ListView_reward")
a._label_totalrecharge=a.panel:getUIByName("Label_totalrecharge")
a:initList()
end
function updateLayer(a)
a._Lab_des:setText(a.data.reward_des)
a._listViewAdapter:resetData(a.data.reward_content)
local b=g.mainData.actFamousraffleData:getTaskStatusByTaskId(a.data.id)
a._status=b.status
a._Lab_times:setText((a.data.dailybuy_times-b.taskFinishNum).."/"..a.data.dailybuy_times)
if a.data.type==3 then
a._label_totalrecharge:setVisible(true)
local c="todayRechargeNum"
if a.data.daily_refresh~=1 then
c="rechargeNum"
end
local d=tostring(a.data.reward_des)
local e,f=d:gsub("%D+","")
local h=a.data.mission_requirements/tonumber(e)
local i=g.mainData.actFamousraffleData:getDataByStr(c)/h
a._label_totalrecharge:setText(i.."/"..e)
else
a._label_totalrecharge:setVisible(false)
end
a:setBtnSelectOrNor(b.status==2)
end
_B(_M,"initList",4840,"cellCreater",4088,"setData",2324,"setBtnSelectOrNor",5936,"setSelected",6886,"cancelSelected",601,"createTabSound",1962,"createEventTable",2631,"dispose",1271) end end,true)
_A("game/modules/activity/actraffle/ActivityFamousRewardCell2","game/modules/activity/actHunshiRaffle/ActivityHunshiRewardCell2")
_R("game/modules/activity/actraffle/ActivityFamousShelfCell",function(...) module(...,_SU"BaseUI",_PS)
playerTitleData=g.mainData.playerTitleData
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",3614,"createInstance",239,"initData",575,"getItemType",256,"setClickCallBack",549)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_Famousraffle_missoncell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._lab_type=a.panel:getUIByName("Label_6")
a._btn_click=a.panel:getUIByName("Button_5")
a._red_point=a.panel:getUIByName("Image_buttonred_select")
a._lab_type:setText(a.data.reward_name)
a:refreshRedPoint()
end
function refreshRedPoint(a)
a._red_point:setVisible(g.mainData.actFamousraffleData:checkTaskRedPointByType(a.data.type))
end
_B(_M,"setBtnSelectOrNor",3095,"setSelected",3956,"createTabSound",1913,"createEventTable",2594,"dispose",224) end)
_R("game/modules/activity/actraffle/ActivityFamousrafflePanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actraffle.FamousRaffleProxy"
RaffleConst=_RC"RaffleConst"
UIEffectUtil=_RU"UIEffectUtil"
baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"
baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"
RaffleMessageItem=_RM"raffle.raffleMessage.RaffleMessageItem"
FamousRaffleHeroCell=_RM"activity.actraffle.ActivityFamousRaffleHeroCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_listViewWithBaseCellAdapter=nil
_proxy=nil
_id=4
MAX_HERO_NUM=4
function addNoter(a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_SUCESS,a.sucessRaffle,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_BOX_REFRESH,a.updateLayer,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TIME_REFRESH,a.updateLayer,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateToken,a)
regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_REDPOINT,a.refreshRedPoint,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_SUCESS,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_BOX_REFRESH,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TIME_REFRESH,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_REDPOINT,a)
end
_B(_M,"loadRes",3903,"removeRes",3904)
function dispose(a)
if a._drawSoundId then
AudioEngine.stopEffect(a._drawSoundId)
end
for b=1,4 do
if a._armature[b]then
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
end
a._loc_hero:removeAllChildrenWithCleanup(true)
a._listView_hero:removeAllChildrenWithCleanup(true)
a._proxy=nil
a:removeNoter()
a:clearTimer()
a:removeRes()
a.RaffleMessageItem:dispose()
super.dispose(a)
end
_B(_M,"clearTimer",3695,"ctor",6553)
function dataReady(a)
a:initData()
a:initLayout()
a:updateLayer()
a:updateToken()
a:addNoter()
a:playAudio()
a.RaffleMessageItem=RaffleMessageItem:new(5)
a:addWidget(a.RaffleMessageItem)
a.RaffleMessageItem:setPosition(ccp(816,78))
end
function updateToken(a)
local b=g.mainData.actFamousraffleData:getCostDataByType(1)
local c=b[2]
local d=g.mainData.bagData:getNumByTempId(c)
a._lb_token:setText(d)
local e=g.mainData.actFamousraffleData:getCostDataByType(2)
local f=e[2]
local h=g.mainData.bagData:getNumByTempId(f)
a._lb_choukatoken:setText(h)
end
_B(_M,"stopAudio",1476,"playAudio",3487)
function getName(a)return g.panelNameConst.rafflePanelNewHero end
function initData(a)
a._raffle_info=g.mainData.actFamousraffleData:getRaffleInfo()
a._max_luck=a._raffle_info.luckTop
a._cur_luck=a._raffle_info.curScore
a._hero_list=a._raffle_info.heroList
a._hero_list_name=a._raffle_info.heroListName
a.max_page=#a._hero_list or 0
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_Famousraffle_main")
a:addWidget(a._panel)
a.pl_show=a._panel:getUIByName("Panel_show")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_back=a._panel:getUIByName("Button_back")
a._btn_buy=a._panel:getUIByName("Button_buy")
a._btn_token_one=a._panel:getUIByName("Button_recruit1")
a._btn_token_ten=a._panel:getUIByName("Button_recruit10")
a._btn_refresh=a._panel:getUIByName("Button_refresh")
a._btn_refresh:setVisible(false)
a._tfd_cur_name=a._panel:getUIByName("Label_name")
a._tfd_cur_name:setText(" ")
a._tfd_timer=a._panel:getUIByName("Label_time")
a._tfd_timer:setText(" ")
a._lb_token=a._panel:getUIByName("Label_zhaoxianlingnum")
g.util.addLabelStroke(a._lb_token)
a._lb_choukatoken=a._panel:getUIByName("Label_choukalingnum")
g.util.addLabelStroke(a._lb_choukatoken)
a._btn_task=a._panel:getUIByName("Button_10")
a._lb_btnLeftNum=a._panel:getUIByName("Label_times")
a._lb_jifen_num=a._panel:getUIByName("Label_jifencishu")
a._loc_hero=a._panel:getUIByName("Panel_location")
a._listView_hero=a._panel:getUIByName("ListView_hero_pic")
a._listView_hero:setVisible(false)
a._panelMainNew=a._panel:getUIByName("Panel_mainnew")
a._panel_left_hero=a._panel:getUIByName("Panel_left_heropos")
a._panel_right_hero=a._panel:getUIByName("Panel_right_heropos")
a._panel_hero_tb[1]=a._panel_left_hero
a._panel_hero_tb[2]=a._panel_right_hero
a._panel_click1=a._panel:getUIByName("Panel_left_heroclick")
a._panel_click2=a._panel:getUIByName("Panel_right_heroclick")
a.progress_goal=a._panel:getUIByName("ProgressBar_luck")
a._bg=a._panel:getUIByName("Image_bg")
a._lab_box1=a._panel:getUIByName("Label_box1")
a._lab_box2=a._panel:getUIByName("Label_box2")
a._lab_box3=a._panel:getUIByName("Label_box3")
a._lab_box4=a._panel:getUIByName("Label_box4")
a.tb_lab_box={a._lab_box1,a._lab_box2,a._lab_box3,a._lab_box4}
a._boxBtn1=a._panel:getUIByName("Button_box1")
a._boxBtn2=a._panel:getUIByName("Button_box2")
a._boxBtn3=a._panel:getUIByName("Button_box3")
a._boxBtn4=a._panel:getUIByName("Button_box4")
a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a._boxBtn3,a._boxBtn4}
a.btn_left=a._panel:getUIByName("Button_pointLeft")
a.btn_right=a._panel:getUIByName("Button_pointRight")
g.uiEffectUtil:playFloat(a.btn_left,ccp(20,0),ccp(-20,0),1)
g.uiEffectUtil:playFloat(a.btn_right,ccp(-20,0),ccp(20,0),1)
a.tfd_recovery_time=a._panel:getUIByName("Label_time3")
g.util.addLabelStrokeHex(a._tfd_cur_name,"421f1b")
g.util.addLabelStrokeHex(a.tfd_recovery_time,"000000")
local b=g.databaseManager.raffleReader:getRowById(3)
a.tfd_left=a._panel:getUIByName("Label_left")
a.panel_hero=a._panel:getUIByName("Panel_touch")
a:initHeroList()
a:initRedPoint()
a:refreshTimer()
a:initBtns()
end
function initHeroList(a)
local b=#a._hero_list
if b<=0 then
return
end
if b<2 then
a._panelMainNew:setVisible(false)
a._loc_hero:setVisible(true)
a.panel_hero:setVisible(true)
a:updateCurAndNextHero()
a:updateArmature()
elseif b==2 then
a._panelMainNew:setVisible(true)
a._loc_hero:setVisible(false)
a.panel_hero:setVisible(false)
a:clearArmature()
for c=1,2 do
local d=a._hero_list[c]
local e=g.databaseManager.heroReader:getInfoById(d)
if e["lh_id"]~=nil then
local f=g.databaseManager.redHeroOffsetReader
local h=f:getRowById(d)
local i=h.spine_offset_id
local j=h.raffle_location
local k=string.split(j,",")
local l=h.lh_percent/100
a._heroarmature[c]=g.spineSpriteManager:getLihuiOffsetSprite(i)
a._heroarmature[c]:setPosition(ccp(k[1],k[2]))
a._heroarmature[c]:setScale(l)
a._panel_hero_tb[c]:addChild(a._heroarmature[c])
local function m(b,c)
if c==TOUCH_EVENT_ENDED then
a:heroClickHandler(d)
end
end
a["_panel_click"..c]:addTouchEventListener(m)
end
end
end
end
function initRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(29,25))
a._btn_task:addChild(a.icon)
a.icon:setVisible(g.mainData.actFamousraffleData:checkIsShowRedPoint())
end
function refreshRedPoint(a)
a.icon:setVisible(g.mainData.actFamousraffleData:checkIsShowRedPoint())
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:backHandler()end
b["Button_buy"]=function()a:buyHandler(1)end
b["Button_recruit1"]=function()a:buyHandler(2)end
b["Button_recruit10"]=function()a:buyHandler(3)end
b["Panel_touch"]=function()a:onTouchDetailAttrPanel()end
b["Button_box1"]=function()a:openBox(1)end
b["Button_box2"]=function()a:openBox(2)end
b["Button_box3"]=function()a:openBox(3)end
b["Button_box4"]=function()a:openBox(4)end
b["Button_pointLeft"]=function()a:cutNewHero(-1)end
b["Button_pointRight"]=function()a:cutNewHero(1)end
b["Image_plus"]=function()a:buyTokenHandler()end
b["Image_plus1"]=function()a:butTicketHandler()end
b["Button_10"]=function()a:showTaskPanel()end
b["Button_recruitdetail"]=function()a:showRecruitDetail()end
return b
end
function updateLayer(a)
a._raffle_info=g.mainData.actFamousraffleData:getRaffleInfo()
a.btn_left:setVisible(false)
a.btn_right:setVisible(false)
a.left_num=a._raffle_info.dailygoldsummon-(g.mainData.actFamousraffleData:getRaffleInfo().goldNum or 0)
a.tfd_left:setText(lang("act_famous_ticket_leftTime")..a.left_num)
a._lb_btnLeftNum:setText(a.left_num.."/"..a._raffle_info.dailygoldsummon)
a._cur_luck=a._raffle_info.curScore or 0
a._lb_jifen_num:setText(a._cur_luck)
a.luck_info=a._raffle_info.boxList
local b=a._cur_luck/a._max_luck*100
if b>100 then
b=100
end
a.progress_goal:setPercent(b)
a:updateCurAndNextHero()
a:resetBtn()
end
_B(_M,"addEventPanelHero",7774)
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_buy"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_refresh"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_box1"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box2"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box3"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box4"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_pointLeft"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_pointRight"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Image_plus"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Image_plus1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recruit1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_recruit10"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_recruitdetail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"refreshTimer",172)
function resetHotRefreshTimer(a)
local b=g.mainData.actFamousraffleData:getLeftRaffleTime()
Logger.showInfo("timeToRefreshNextHot--%s",b)
a._lessSec=b
if a._lessSec<=0 then
a:_infoChange()
return
end
a._tfd_timer:setText(g.timeUtil:getTimeString(a._lessSec))
if a._timerId~=-1 then
Logger.showInfo("self._timerId--")
g.timerManager:removeTimer(a._timerId)
a._timerId=-1
end
if b<=0 then
return
end
a._timerId=g.timerManager:addTimer(1,a._onTimer,a._infoChange,b,a,a)
end
_B(_M,"_onTimer",3148,"_infoChange",1079,"initBtns",5507,"getHeroIdsByPos",2179,"updateCurAndNextHero",7569,"updateArmature",7622,"clearArmature",6822)
function resetBtn(a)
Logger.showInfo("resetBtn--%s",a.luck_info)
for b=1,4 do
local c=b
if a.luck_info[b].state==1 then
picName=string.format("public_box_%d_full",c)
disPicName=string.format("public_box_%d_open",c)
a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,picName))
a.tb_boxbtn[b]:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,disPicName))
if not a._armature[b]then
a._armature[b]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a.tb_boxbtn[b])
a._armature_down[b]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a.tb_boxbtn[b],-999)
a._armature[b]:setScale(0.7)
a._armature_down[b]:setScale(0.7)
end
a.tb_boxbtn[b]:setBright(true)
elseif a.luck_info[b].state==0 then
if a._armature[b]~=nil then
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]~=nil then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",c)))
elseif a.luck_info[b].state==-1 then
Logger.showInfo("kkkkk1")
if a._armature[b]~=nil then
Logger.showInfo("kkkkk2")
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]~=nil then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",c)))
end
a.tb_boxbtn[b]:setBright(a.luck_info[b].state~=-1)
a.tb_lab_box[b]:setText(a.luck_info[b].needScore)
end
end
function backHandler(a)g.moduleManager.close(g.panelNameConst.rafflePanelNewHero)end
_B(_M,"onTouchDetailAttrPanel",4064)
function heroClickHandler(a,b)
if b then
g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=b})
end
end
_B(_M,"cutNewHero",5335)
function openBox(a,b)
local c=a.luck_info[b]
local d=function()end
g.moduleManager.open(g.panelNameConst.activityFamousRaffleRewardPanel,{data=c,cb=d,pos=b,hot_pos=a.show_pos})
end
_B(_M,"buyTokenHandler",2432,"openBuyTokenPanel",7746)
function butTicketHandler(a)
g.moduleManager.open(g.panelNameConst.activityFamousRaffleAchievePanel,{})
end
_B(_M,"buyHandler",5325)
function showTaskPanel(a)
if g.mainData.actFamousraffleData:checkIsOpen()then
g.moduleManager.open(g.panelNameConst.activityFamousRaffleAchievePanel,{})
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function showRecruitDetail(a)g.moduleManager.open(g.panelNameConst.introductionPanel,81)end
function sucessRaffle(a,b)
a:stopAudio()
local c=b.data.reward
local d=b.data._tp
local e=g.mainData.actFamousraffleData:getDataByStr("eachScore")
local f=g.mainData.actFamousraffleData:getDataByStr("curScore")-(d==3 and 10 or 1)*e
g.moduleManager.open(g.panelNameConst.activityRaffleRewardPanel,{items=c,luck_per=f,tid=a.cur_hero_tid,pos=a.show_pos,typeid=d})
a._cur_luck=a._raffle_info["curScore"]
a:updateLayer()
end
_B(_M,"cbRaffleRefresh",2164) end)
_R("game/modules/activity/actraffle/ActivityRaffleRewardPanel",function(...) module(...,_SM"uiModule.GainItemListInfoPanel",_PS)RaffleProxy=_RM"activity.actraffle.FamousRaffleProxy"RaffleVipShowCell=_RM"raffle.RaffleVipShowCell"TemplateItem=_RS"item.TemplateItem"wupinhuode_baoguang_1="gainItem/wupinhuode_baoguang_1"wupinhuode_wupindonghua_1="gainItem/wupinhuode_wupindonghua_1"xingyunbx_dakai_1="common/xingyunbx_dakai_1"xingyunbx_dakai_2="common/xingyunbx_dakai_2"redianchoujiangTX_baiping="common/redianchoujiangTX_baiping"redianchoujiangTX="common/redianchoujiangTX"hongjiangchouquTX_bomb="common/hongjiangchouquTX_bomb"hongjiangchouquTX_up="common/hongjiangchouquTX_up"hongjiangchouquTX_down="common/hongjiangchouquTX_down"hongjiangchouquTX_fire_up="common/hongjiangchouquTX_fire_up"hongjiangchouquTX_fire_down="common/hongjiangchouquTX_fire_down"hongjiangchouquTX_up_1="common/hongjiangchouquTX_up_1"hongjiangchouquTX_up_2="common/hongjiangchouquTX_up_2"OpenBoxItemCell=_RM"openBox.OpenBoxItemCell"RaffleTipsItem=_RM"raffle.RaffleTipsItem"
function ctor(a,b,c)a.delayOpen=0 a._proxy=RaffleProxy:ins()a.flag_first=true a.luck_per=c.luck_per a.cur_hero_tid=c.tid a._tp=c.typeid a.pos=c.pos c.notTouchOutSide=true super.ctor(a,b,c)a:setOutSideClose(true,true)end
_B(_M,"showFinished",137,"loadRes",7029,"removeRes",7030)
function addNoter(a)regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_SUCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,a.timeendNoter,a)regNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TIME_REFRESH,a.timeendNoter,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateFragNum,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_SUCESS,a)removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,a)removeNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TIME_REFRESH,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function _initLayout(a)a._ui=g.baseJsonUI:new"UI_current_reward2"a:whiteBg()a.mainLayer:addChild(a._ui)a.panel_hide=a._ui:getUIByName"Panel_hide"a.img_bg=a._ui:getUIByName"Image_bg"a.img_bg:setVisible(true)a.panel_hide:setVisible(false)a.panel_hide:setZOrder(4)a.tfd_title=a._ui:getUIByName"Label_choujiang"a.tfd_title:setVisible(false)a._confirmBtn=a._ui:getUIByName"Button_confirm"a.tfd_costgold=a._ui:getUIByName"Label_buyMoreNum"a.tfd_costMore=a._ui:getUIByName"Label_7"g.util.addLabelStrokeHex(a.tfd_costgold,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_costMore,"4d2c0f")a.tfd_costMore:setText((a._tp==3 and lang"raffle_ten_times"or lang"raffle_one_time"))a.img_buy_one=a._ui:getUIByName"Image_goldbuyMore"a.panel_7=a._ui:getUIByName"Panel_7"a.panel_again=a._ui:getUIByName"Panel_again"a.tfd_frag=a._ui:getUIByName"Label_num"a.tfd_frag:setText" "a.tfd_frag:setVisible(false)a._label_yongyou=a._ui:getUIByName"Label_yongyou"a._label_yongyou:setVisible(false)a.panel_have=a._ui:getUIByName"Panel_have"a.tfd_gold=a._ui:getUIByName"Label_haveGoldNum"a.img_have_gold=a._ui:getUIByName"Image_haveGold"a._img_titleBg=a._ui:getUIByName"Image_gongxihuode"a._itemContainerParent=a._ui:getUIByName"Panel_icon"a._itemContainer=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a._confirmBtn:setVisible(false)a._confirmBtn:setPosition(ccp(a._confirmBtn:getPositionX()+160,a._confirmBtn:getPositionY()+27))a._confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_luck=a._ui:getUIByName"Panel_luck"a.probar_luck=a._ui:getUIByName"ProgressBar_7"a.tfd_pro_luck=a._ui:getUIByName"Label_luck"a.label_luck:setVisible(false)a.openBox=a._ui:getUIByName"Panel_show"a.openBox:setPosition(ccp(a.openBox:getPositionX(),a.openBox:getPositionY()-50))a.lb_tips1=a._ui:getUIByName"Label_tips1"a.lb_tips2=a._ui:getUIByName"Label_tips2"a.lb_tips3=a._ui:getUIByName"Label_tips3"a.lb_tips3:setPosition(ccp(a.lb_tips3:getPositionX()-60,a.lb_tips3:getPositionY()))a.lb_tips2:setPosition(ccp(a.lb_tips2:getPositionX()+10,a.lb_tips2:getPositionY()))g.util.addLabelStrokeHex(a.lb_tips2,"4d2c0f")g.util.addLabelStrokeHex(a.lb_tips3,"4d2c0f")a.lb_times=a._ui:getUIByName"Label_times"a.lb_tips2:setText(lang"raffle_must_get")a.lb_tips1:setVisible(false)a.lb_tips2:setVisible(false)a.lb_tips3:setVisible(false)a.lb_times:setVisible(false)a.btn_open1=a._ui:getUIByName"Button_buyMore"a.btn_open10=a._ui:getUIByName"Button_open10"a.btn_open1:setTouchEnabled(true)a.btn_open10:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_open1:setVisible(true)a._ui:getUIByName"Button_open1":setVisible(false)a.btn_open10:setVisible(false)a.img_gold1=a._ui:getUIByName"Image_gold1"a.img_gold10=a._ui:getUIByName"Image_gold10"a.img_gold1:setVisible(false)a.img_gold10:setVisible(false)a.lb_num1=a._ui:getUIByName"Label_num1"a.lb_num10=a._ui:getUIByName"Label_num10"a.lb_num1:setVisible(false)a.lb_num10:setVisible(false)a._btn_buyAgain=a._ui:getUIByName"Panel_buyMore"a.tabListUI=a._ui:getUIByName"ListView_4"a.tabList=ListViewWithBaseCellAdapter:new()a._ui:addEvent(a:_createEvent())a._ui:addEvent(a:_createEvent2())a._ui:addTouchBeginSoundMap(a:createTabSound())a:setBtnVisible(false)a:setOutSideClose(false)a:blackBg()a:updateLayer()local b=g.resPathConst.PublicSource.."big/public_big_redhero.jpg"a.img_bg:loadTexture(b)a.img_bg:setPosition(ccp(a.img_bg:getPositionX()-4,a.img_bg:getPositionY()+44))end
_B(_M,"whiteBg",7163,"playWhiteBg",5709,"playJuanzhouRed",2763,"playJuanzhou",2763,"setButtonsTouchable",2151)
function startMotion(a)a.panel_hide:setVisible(true)a:_setData(a.items)a:setButtonsTouchable(true)a:setBtnVisible(true)a:setOutSideClose(true,true)if true then return end end
function _createEvent2(a)local b={}b.Panel_buyMore=function()a:buyHandler()end b.Button_open10=function()a:buyHandler()end b.Button_confirm=function()a:backHandler()end return b end
function createTabSound(a)local b={}b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_buyMore=g.soundConst.SOUND_CHAT_SEND_BTN return b end
_B(_M,"_refresh",36,"_setData",6345,"_setListView",6472,"moveMotion",5474,"showItemsByStep2",5491)
function playLuckTip(a,b,c)a:updateLuck(a._cur_luck,nil)a.luck_per=a._cur_luck if true then return end end
function _moveRewardMotion(a,b,c,d,e,f)for h=1,#e do if e[h].initItem and not e[h].iconItem then e[h]:initItem(e[h]._data or e[h].data)end e[h]:setOpacity(255)end d=#e+1 if d>#e then a.tabList:setTouchMovedEnabled(true)a:setButtonsTouchable(true)f()a:setBtnVisible(true)if a.flag_first==true then a:updateLuck(a.luck_per)end a.flag_first=false local i=g.mainData.actFamousraffleData:getDataByStr"eachScore"*(a._tp==3 and 10 or 1)local j=1 a:playLuckTip(j,i)if a.setButtonsTouchable then a:setButtonsTouchable(true)end if a.setBtnVisible then a:setBtnVisible(true)end if a.setOutSideClose then a:setOutSideClose(true,true)end return end local k=e[d]local l=UIEffectUtil:playArmatureOnce("wupinhuode_wupindonghua_1",nil,ccp(85,65),1,k,nil,function()k:initItem()end)l:setScale(1.2)local m=120 local n=120 local o=k:getPositionX()local p=k:getPositionY()k:setPosition(ccp(m,n))local q=CCArray:create()q:addObject(CCMoveTo:create(c/2,ccp(o,p)))local r=CCCallFunc:create(function()local a=UIEffectUtil:playArmatureOnce("wupinhuode_uibao_1",nil,ccp(85,65),2,k,2)a:setScale(1.2)end)q:addObject(r)local s=CCCallFunc:create(function()k:setOpacity(255)local g=function()d=d+1 a:_moveRewardMotion(b,c,d,e,f)end a:checkSpecialItem(index,k,g)end)q:addObject(s)k:runAction(CCSequence:create(q))end
_B(_M,"_sortPanel",8166)
function checkSpecialItem(a,b,c,d)local e=function()d()end d()end
_B(_M,"setRewardMoveMotion",6591)
function updateCost(a)local b=g.mainData.actFamousraffleData:getCostDataByType(a._tp)a.tfd_costgold:setText(b[3])local c=TemplateItem:new(b[2])if c.small_pic then a.img_buy_one:loadTexture(c.small_pic)a.img_have_gold:loadTexture(c.small_pic)end local d=g.mainData.bagData:getNumByTempId(b[2])a.tfd_gold:setText(d)if d<b[3]then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xec,0xd7,0xb7))end end
function updateBtnInfo(a)if a._tp==1 then local b=g.mainData.actFamousraffleData:getCurGoldNum()local c=g.mainData.actFamousraffleData:getDaliyGoldCostMaxNum()a._btn_buyAgain:setTouchEnabled(c>b)end end
_B(_M,"timeendNoter",597,"cbRaffleSucess",4503,"resetLayer",821,"removeAllItems",5152)
function updateLuck(a,b,c)local d=b if b>=a._max_luck then d=a._max_luck end a.probar_luck:setPercent(d/a._max_luck*100)a.tfd_pro_luck:setText(b.."/"..a._max_luck)if c~=nil then local e={label=a.tfd_pro_luck,startNumber=c,endNumber=b,motionTime=.5,motionSection=10,maxScale=1.3,strfmt="%d".."/"..a._max_luck}g.numberUtil:numberMotion(e)end a.label_luck:setVisible(true)a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(false)end
function updateLayer(a)a._max_luck=a._proxy:getMaxLuckNum()a._cur_luck=(g.mainData.actFamousraffleData:getDataByStr"curScore"or a._per_luck)a.cur_hot_id=g.mainData.actFamousraffleData:getRedIdsByHotPos(a.pos)a.cur_hero_reader=g.databaseManager.heroReader:getInfoById(a.cur_hot_id)local b=a.cur_hero_reader.init_quality a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(b))if#a.items<=6 then a.tabListUI:setSize(CCSize(700,310))a.tabListUI:setPosition(ccp(-220,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,3,130,20)else a.tabListUI:setSize(CCSize(800,310))a.tabListUI:setPosition(ccp(-390,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,5,130,20)end local c=function()a:startMotion()end if a.flag_first==true then a:playJuanzhouRed(c)else c()end a:updateCost()a:updateBtnInfo()end
_B(_M,"blackBg",7024,"setBtnVisible",4114)
function getName(a)return g.panelNameConst.activityRaffleRewardPanel end
function backHandler(a)g.moduleManager.close(g.panelNameConst.activityRaffleRewardPanel)end
_B(_M,"dispose",6940)
if not _patchedDeepAudit3V1_scripts_game_modules_activity_actraffle_ActivityRaffleRewardPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_actraffle_ActivityRaffleRewardPanel_lua=true function buyHandler(a)if a._tp==1 then if g.mainData.actFamousraffleData:getCurGoldNum()>=g.mainData.actFamousraffleData:getDaliyGoldCostMaxNum()then g.alertSuspend:showAlert(lang"gold_num_useup")return end end if a.float_soundid then AudioEngine.stopEffect(a.float_soundid)end a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(false)a._proxy:sendTicketRaffleServer(a.pos,a._tp)end function updateFragNum(a)if a.tfd_frag==nil then return end if a.cur_hero_reader then a.cur_frag_tid=a.cur_hero_reader.hero_fragment local b=g.mainData.bagData:getNumByTempId(a.cur_frag_tid)a.tfd_frag:setText(a.cur_hero_reader.name..lang"bag_button_fragment".."x"..b)a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(a.cur_hero_reader.init_quality))a.tfd_frag:setColor(a.cur_color)end local c=g.mainData.actFamousraffleData:getCostDataByType(a._tp)if c and c[2]then local d=g.mainData.bagData:getNumByTempId(c[2])a.tfd_gold:setText(d)end end end end)
_R("game/modules/activity/actraffle/FamousRaffleProxy",function(...) module(...,_SC"BaseProxy",_PS)
TemplateItem=_RS"item.TemplateItem"
_ins=nil
_raffle_info={}
_raffle_data=nil
_cost_items={}
_cost_tips=nil
_curRaffleType=nil
RAFFLE_TYPE={
TICKET=1,
TOKEN=2,
TOKEN_TEN=3
}
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)
return g.netConst.CS_ACTIVITY_ACTIVITY_FAMOUSRAFFLE_GETINFO
end
_B(_M,"_moduleRequestArgs",37)
function essentialData(a)return{g.mainData.actFamousraffleData}end
function parseData(a,b)
a._raffle_info={}
a._cost_items={}
a._cost_tips={}
end
function resetHotData(a)
if g.mainData.actFamousraffleData:checkIsOpen()then
g.network:sendMsg(g.netConst.CS_ACTIVITY_ACTIVITY_FAMOUSRAFFLE_GETINFO,function(b,c)
a:onResponseRefreshHotDataRaffle(b,c)
end)
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function onResponseRefreshHotDataRaffle(a,b,c)
g.mainData.actFamousraffleData:setRaffleInfo(b)
a._raffle_info=g.mainData.actFamousraffleData:getRaffleInfo()
sendNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REFRESH,nil)
end
_B(_M,"getRaffleInfo",66,"getRaffleData",65)
function getMaxLuckNum(a)return g.mainData.actFamousraffleData:getDataByStr("luckTop")end
function getNewHeroIdList()
return g.databaseManager.famousherosummonReader:getDataByStr("NewheroID")
end
function getCostItemIdByIndex(a)g.mainData.actFamousraffleData:getCostTicketByType(a)end
function updateCosetItemList(a,b)
local c=g.mainData.actFamousraffleData:getCostDataByType(b)
if c and a._cost_items[c[2]]then
local d=c[3]
a._cost_items[c[2]]=a._cost_items[c[2]]-d
end
end
_B(_M,"sendBuyToken",7391)
function sendTicketRaffleServer(a,b,c)
local d=function()
a._curRaffleType=c
g.network:sendMsg(g.netConst.CS_ACTIVITY_ACTIVITY_FAMOUSRAFFLE_RA,
function(b,d)
a:onResponseRedRaffle(b,d,c)
end,
{b,(c==1 and 0 or 1),(c==3)})
end
if not g.mainData.actFamousraffleData:checkIsOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if not a:checkRaffleServer(c,d)then
return
end
d()
end
function sendReceiveNewHero(a,b,c)
if g.mainData.actFamousraffleData:checkIsOpen()then
g.network:sendMsg(g.netConst.CS_ACTIVITY_ACTIVITY_FAMOUSRAFFLE_OPENBOX,function(d,e)
a:onResponseReceiveLuckHeroRed(d,e,b.needScore,b.id,c)
end,{boxId=b.id})
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function onResponseReceiveLuckHeroRed(a,b,c,d,e,f)
Logger.showInfo("ret,argslimit--%s,%s",b,c)
g.mainData.actFamousraffleData:updateBoxDataAfterRec(d,e)
sendNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_BOX_REFRESH,c)
if f~=nil then
f()
end
g.mainData.actFamousraffleData:refreshRedpoint()
end
function checkRaffleServer(a,b,c,d)
local e=g.mainData.actFamousraffleData:getCostDataByType(b)
local f=function(b)
if not b then
return
end
local c=0
local d=false
local e={}
local f=tonumber(b[1])
local h=tonumber(b[2])
if#b==3 then
f=tonumber(b[2])
h=tonumber(b[3])
end
local i=g.mainData.bagData:getNumByTempId(f)
local j=i
if not a._cost_items[f]then
a._cost_items[f]=i
else
local k=a._cost_items[f]
j=math.min(k,i)
end
c=j
if j and j>=h then
d=true
e["less_item"]=false
else
e["less_item"]=true
end
local l=TemplateItem:new(f)
local m=l:getDBTable()
e["pic"]=l.small_pic
e["scale"]=0.4
e["cost"]=h
e["cost_itemtype"]=f
e["name"]=m["name"]
e["have_num"]=c
return e,d
end
local h={}
if e then
h["less_item"]=false
h["less_coin"]=false
h["less_token"]=false
local i=false
if e and type(e)=="table"and e[1]then
local j,k=f(e)
for l,m in pairs(j)do
h[l]=m
end
i=k
end
if not i then
h["less_item"]=true
end
if b==RAFFLE_TYPE.TICKET and not i then
h["less_token"]=true
end
h=h
end
if b then
Logger.showInfo("back_data--%s",h)
if h then
local n=true
if h["less_token"]then
n=false
a:openSureBuyTokenPanel(h,c,d)
return
end
if h["less_item"]then
n=false
local o=h["name"]or""
o=o..lang("raffle_less")
g.alertSuspend:showAlert(o)
end
return n
end
end
end
function openSureBuyTokenPanel(a,b,c,d)
local e=b["cost_itemtype"]
local f=a._cost_items[e]
local h=b.cost
local i=g.databaseManager.currentConfigReader:getBuyTokenCost()
local j=h-f
local k=j*i
local l=function()
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then
g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(b,f)
a._cost_items[e]=(a._cost_items[e]or 0)+j
g.spendManager:spendByFixSingleData({g.priceTypeConst.GOLD,k})
if c then
c(d)
end
end,{j})
end
end
local m=function(a)
g.mainData.actFamousraffleData:setShowBuyFlag(a)
end
local n=g.mainData.actFamousraffleData:getShowBuyFlag()
if n then
l()
else
local o={
cancelCb=nil,
sureCb=l,
tip1=string.format(lang("translate_1141"),k,j),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
alertType=1,
selecteCb=m}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,o)
end
end
function onResponseRedRaffle(a,b,c,d)
a:updateCosetItemList(d)
local e={}
e.reward={}
for f,h in pairs(b)do
local i=g.util:parseDropsToTable(h)
table.insert(e.reward,i[1])
end
e._tp=d
if d==1 then
g.mainData.actFamousraffleData:addGoldRaffleNum()
end
g.mainData.actFamousraffleData:addCurScore((a._curRaffleType==3 and 10)or 1)
g.mainData.actFamousraffleData:updateBoxList()
sendNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_SUCESS,e)
end
_B(_M,"formatLimitCbData",7173)
function receiveReward(a,b,c)
if g.mainData.actFamousraffleData:checkIsOpen()then
g.network:sendMsg(g.netConst.CS_ACTIVITY_ACTIVITY_FAMOUSRAFFLE_TASK,
function(c,d)
a:onResponseRaffleReward(c,d,b)
end,{b.id})
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function onResponseRaffleReward(a,b,c,d)
local e={}
e._rewardData=b
e._taskid=d.id
g.mainData.actFamousraffleData:updateTaskStatusByTaskId(d,1)
sendNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_REWARD_REC,e)
sendNotification(g.noteConst.NOTE_FAMOUS_RAFFLE_TASK_REDPOINT)
g.mainData.actFamousraffleData:refreshRedpoint()
end end)
_R("game/modules/activity/bigWheel/BigWheelPanel",function()return function(...) module(...,_SU"BaseUI",_PS)
BigWheelProxy=_RM"activity.bigWheel.BigWheelProxy"
baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"
xingyunzhuanpanTX_liang="common/xingyunzhuanpanTX_liang"
UIEffectUtil=_RU"UIEffectUtil"
local reward_paths={"public_box_1_full.png","public_box_2_full.png","public_box_3_full.png","public_box_4_full.png"}
function ctor(a,b)
super.ctor(a,b)
a:loadRes()
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BIGWHEEL)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a.proxy=BigWheelProxy:ins()
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_BIGWHEEL)
local b=a.db:getAllIds()
a.dataInfoArray={}
for c=1,#b do
local d=a.db:getRowById(c)
a.dataInfoArray[c]=d
end
a:initLayout()
a:dataReady()
end
g.festivalManager:updateRemoteCsv(c)
end
function loadRes(a)
g.assetManager:loadRes(baoxiangTX_A_1)
g.assetManager:loadRes(baoxiangTX_A_2)
g.assetManager:loadRes(xingyunzhuanpanTX_liang)
end
function removeRes(a)
g.assetManager:removeRes(baoxiangTX_A_1)
g.assetManager:removeRes(baoxiangTX_A_2)
g.assetManager:removeRes(xingyunzhuanpanTX_liang)
end
function dataReady(a)
a.data=a.db:getRowById(1)
a.Label_gold1:setText(a.data.price[1][3])
for b=1,4 do
local c=a.panel:getUIByName("Label_box"..b.."_num")
c:setText(a.data.integral_box[b])
g.util.addLabelStroke(c,ccc3(0,0,0))
end
local d=a.db.endTime-g.timeManager:getServerTime()
local e=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
a.Label_time:setText(lang("dzj_str_6")..g.timeUtil:getDayTimeStringBySecond(d))
if(d<=0)then
a.Label_time:stopAllActions()
a.isOver=true
a.proxy:updateRedPoint()
end
d=d-1
end),CCDelayTime:create(1)))
a.Label_time:runAction(e)
a.currentIndex=0
a.proxy:getInfo(function(b)
a.info_data=b
a.freeCount=a.data.free_num-a.info_data.free_num
a.intergral=a.info_data.intergral
a:updateUI()
end)
end
function updateUI(a)
if(a.freeCount>0)then
a.Label_des2:setText(string.format(lang("dzj_str_14"),a.freeCount))
a.Button_free:setVisible(true)
a.Button_buy:setVisible(false)
else
a.Button_free:setVisible(false)
a.Button_buy:setVisible(true)
end
a.Label_integral:setText(lang("dzj_str_15")..a.intergral)
local b=10-(a.freeCount>10 and 10 or a.freeCount)
if a.data["num_limit"]<a.info_data.wheel_num+b and a.data["num_limit"]~=a.info_data.wheel_num then
b=a.data["num_limit"]-a.info_data.wheel_num
end
a.Label_gold:setText(a.data.price[1][3]*b)
local c=a.data.integral_box
if(a.intergral<=c[1])then
a.ProgressBar_box1:setPercent(a.intergral/c[1]*100)
elseif(a.intergral<=a.data.integral_box[2])then
a.ProgressBar_box1:setPercent(100)
a.ProgressBar_box2:setPercent((a.intergral-c[1])/(c[2]-c[1])*100)
elseif(a.intergral<=a.data.integral_box[3])then
a.ProgressBar_box1:setPercent(100)
a.ProgressBar_box2:setPercent(100)
a.ProgressBar_box3:setPercent((a.intergral-c[2])/(c[3]-c[2])*100)
else
a.ProgressBar_box1:setPercent(100)
a.ProgressBar_box2:setPercent(100)
a.ProgressBar_box3:setPercent(100)
a.ProgressBar_box4:setPercent((a.intergral-c[3])/(c[4]-c[3])*100)
end
for d=1,4 do
local e="Button_box"..d
a[e].effect1:setVisible(false)
a[e].effect2:setVisible(false)
if(not a.info_data.va_rec_box[tostring(d)])then
local f=a.data.integral_box[d]
if(a.intergral>=f)then
a[e].effect1:setVisible(true)
a[e].effect2:setVisible(true)
a[e]:loadTextureNormal(g.resPathConst.PublicSourceBox..reward_paths[d])
else
a[e].effect1:setVisible(false)
a[e].effect2:setVisible(false)
end
else
a[e]:setBright(false)
end
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_integral_wheel")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
a.Image_zhizhen=a.panel:getUIByName("Image_zhizhen")
a.Label_gold=a.panel:getUIByName("Label_gold")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_gold1=a.panel:getUIByName("Label_gold1")
a.Label_des=a.panel:getUIByName("Label_des")
g.util.addLabelStroke(a.Label_des,ccc3(0,0,0))
a.Label_integral=a.panel:getUIByName("Label_integral")
g.util.addLabelStroke(a.Label_integral,ccc3(0x3a,0x00,0x66))
a.Button_buy=a.panel:getUIByName("Button_buy")
a.Button_free=a.panel:getUIByName("Button_free")
a.Image_bg_wheel=a.panel:getUIByName("Image_bg_wheel")
a.ProgressBar_box1=a.panel:getUIByName("ProgressBar_box1")
a.ProgressBar_box2=a.panel:getUIByName("ProgressBar_box2")
a.ProgressBar_box3=a.panel:getUIByName("ProgressBar_box3")
a.ProgressBar_box4=a.panel:getUIByName("ProgressBar_box4")
a.ProgressBar_box1:setPercent(0)
a.ProgressBar_box2:setPercent(0)
a.ProgressBar_box3:setPercent(0)
a.ProgressBar_box4:setPercent(0)
a.Button_box1=a.panel:getUIByName("Button_box1")
a.Button_box2=a.panel:getUIByName("Button_box2")
a.Button_box3=a.panel:getUIByName("Button_box3")
a.Button_box4=a.panel:getUIByName("Button_box4")
for b=1,4 do
local c="Button_box"..b
local d=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),0,a[c])
local e=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),0,a[c],-999)
d:setVisible(false)
e:setVisible(false)
a[c].effect1=d
a[c].effect2=e
end
UIEffectUtil:playArmature("xingyunzhuanpanTX_liang",nil,ccp(0,0),0,a.Image_bg_wheel):getAnimation():play("xingyunzhuanpanTX_liang")
local f=function(a)
AudioEngine.playEffectByID(2)
g.moduleManager.open(g.panelNameConst.findBackOkPanel,{num=0,info=a})
end
for h=1,#a.dataInfoArray do
local i=a.dataInfoArray[h]
local j=g.priceIconFactory:createIconById(i.rewards[1][1],i.rewards[1][2],i.rewards[1][3],g.priceTypeConst.TYPE_4)
j:addTouchEventListener(function()f(i.rewards)end)
j:setTouchEnabled(true)
a.panel:getUIByName("Panel_icon"..h):addChild(j)
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createScrollAction",7096,"createUpdataBright",4516)
function scroll(a,b,c)
local d=a.panel:getUIByName("Image_"..b)
local e=a.panel:getUIByName("Image_"..(a.currentIndex+1))
e:setVisible(false)
b=b-1
a.isScrolling=true
local f=a:createScrollAction(function()
a.currentIndex=b
a.isScrolling=false
d:setVisible(true)
local e=ccBlendFunc()
e.src=GL_ONE
e.dst=GL_ONE
d:setBlendFunc(e)
a:updateUI()
a.Image_zhizhen:stopAllActions()
AudioEngine.playEffectByID(516)
g.util:performWithDelay(a,c,0.5)
end,b,1)
local h=a.Image_zhizhen:getRotation()
local i=math.floor(h/36)%10+1
local j=i
local k=a:createUpdataBright(function()
local b=a.Image_zhizhen:getRotation()
local c=math.floor(b/36)%10+1
if(c~=j)then
a.panel:getUIByName("Image_"..j):setVisible(false)
a.panel:getUIByName("Image_"..c):setVisible(true)
j=c
AudioEngine.playEffectByID(515)
end
end)
a.Image_zhizhen:runAction(f)
a.Image_zhizhen:runAction(k)
end
function getAllRewards(a,b,c)
local d={}
for e=1,#b do
local f=c[e]+1
local g=a.dataInfoArray[b[e]]
local h=g.rewards[f]
table.insert(d,h)
end
return d
end
_B(_M,"checkBagsFullByRewards",4063)
function beginPlay(a,b)
if(a.isOver)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if(a.isScrolling)then
return
end
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BIGWHEEL)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if(a:checkBagsFullByRewards())then
return
end
if a.data["num_limit"]<a.info_data.wheel_num+b then
g.alertSuspend:showAlert(lang("translate_859"))
return
end
if(b==1)then
if a.freeCount==0 and not g.spendManager:checkIsEnoughByInfo(a.data.price[1][1],a.data.price[1][3],true)then
return
end
a.proxy:singleWheel(function(b)
if(a.freeCount==0)then
g.spendManager:spendByInfo(a.data.price[1][1],a.data.price[1][3])
end
a.intergral=a.intergral+a.data.intergral
a.info_data.intergral=a.intergral
a.info_data.wheel_num=a.info_data.wheel_num+1
a.info_data.free_num=a.freeCount>0 and a.info_data.free_num+1 or a.info_data.free_num
a.freeCount=a.freeCount>0 and a.freeCount-1 or a.freeCount
a.proxy:updateRedPoint()
a.nowGetReward=a:getAllRewards(b.arrIds,b.rewardIds)
a:scroll(b.arrIds[1],function()
if a.nowGetReward then
g.rewardManager:addRewardsByFixTb(a.nowGetReward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a.nowGetReward,closeCb=function()a:onCloseGainItemListInfoPanel()end})
a.nowGetReward=nil
end
end)
end)
else
local c=10-(a.freeCount>10 and 10 or a.freeCount)
if a.data["num_limit"]<a.info_data.wheel_num+c and a.data["num_limit"]~=a.info_data.wheel_num then
c=a.data["num_limit"]-a.info_data.wheel_num
end
a.freeCount=a.freeCount+c-10
a.info_data.free_num=a.info_data.free_num+10-c
if not g.spendManager:checkIsEnoughByInfo(a.data.price[1][1],a.data.price[1][3]*c,true)then
return
end
a.proxy:multiWheel(function(b)
g.spendManager:spendByInfo(a.data.price[1][1],a.data.price[1][3]*c)
a.intergral=a.intergral+a.data.intergral*10
a.info_data.intergral=a.intergral
a.info_data.wheel_num=a.info_data.wheel_num+10
a.proxy:updateRedPoint()
a.nowGetReward=a:getAllRewards(b.arrIds,b.rewardIds)
a:scroll(b.arrIds[10],function()
if a.nowGetReward then
g.rewardManager:addRewardsByFixTb(a.nowGetReward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a.nowGetReward,closeCb=function()a:onCloseGainItemListInfoPanel()end})
a.nowGetReward=nil
end
end)
end)
end
end
g.festivalManager:updateRemoteCsv(c)
end
function onCloseGainItemListInfoPanel(a)
for b=1,4 do
if(not a.info_data.va_rec_box[tostring(b)])then
local c=a.data.integral_box[b]
if(a.intergral>=c)then
a:openBox(b)
break
end
end
end
end
function openBox(a,b)
local c=a.data["box_reward"..b]
local d=a.data.integral_box[b]
local e=a.dataInfoArray[1]["gift_type"][b]
local f=0
if(a.intergral>=d)then
f=1
end
if(a.info_data.va_rec_box[tostring(b)])then
f=-1
end
if g.mainData.bagData:bagIsFullByBagReward(c)then return end
local h=function()
if(a.isOver)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local d=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BIGWHEEL)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if e==1 then
a:receiveBoxReward(b,c,e)
else
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=c,sureCb=function(d)
a:onChooseCall({data=d},b,c,e)
end})
end
end
g.festivalManager:updateRemoteCsv(d)
end
g.moduleManager.open(g.panelNameConst.bigWheelRewardPanel,{score=d,reward=c,state=f,
getRewardBtnHandler=h,title=lang("dzj_str_16"),tips1=lang("dzj_str_17"),ware_buy_type=e})
end
function onChooseCall(a,b,c,d,e)
local f=b.data
local h=f.index
local i=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[h]})
if a.cbFn then a.cbFn()end
end
a:receiveBoxReward(c,d,e,h)
end
function receiveBoxReward(a,b,c,d,e)
local f=nil
if e then
f=e-1
end
a.proxy:receiveBoxReward(function()
if d==1 then
g.moduleManager.close(g.panelNameConst.bigWheelRewardPanel)
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
a.info_data.va_rec_box[tostring(b)]=true
else
g.moduleManager.close(g.panelNameConst.bigWheelRewardPanel)
g.rewardManager:addRewardsByFixTb({c[e]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{c[e]})
a.info_data.va_rec_box[tostring(b)]=true
end
a.proxy:updateRedPoint()
a:updateUI()
end,b,f)
end
function createTabEvent(a)
local b={}
b["Button_free"]=function(...)a:beginPlay(1)end
b["Button_buy"]=function(...)a:beginPlay(1)end
b["Button_buy10"]=function(...)a:beginPlay(10)end
b["Button_box1"]=function(...)a:openBox(1)end
b["Button_box2"]=function(...)a:openBox(2)end
b["Button_box3"]=function(...)a:openBox(3)end
b["Button_box4"]=function(...)a:openBox(4)end
b["Button_more"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,94)
end
return b
end
function createTabSound(a)
local b={}
b["Button_free"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_more"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239)
function dispose(a)
super.dispose(a)
if a.nowGetReward then
g.rewardManager:addRewardsByFixTb(a.nowGetReward,false)
a.nowGetReward=nil
end
a:removeRes()
end end end,true)
_R("game/modules/activity/bigWheel/BigWheelProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1755)
function updateRedPoint(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_41]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_41)end
function isOpenBox(a)for b=1,4 do local c=a.data.integral_box[b]if not a.dataInfo.va_rec_box[tostring(b)]and a.dataInfo.intergral>=c then return true end end return false end
function isShowRedPoint(a)if true then return false end end
function getInfo(a,b)local c=function(c,d)a:onGetInfo(c,d,b)end g.network:sendMsg("activityIntegralWheel.getInfo",c)end
function singleWheel(a,b)g.network:sendMsg("activityIntegralWheel.singleWheel",b,nil,true)end
function multiWheel(a,b)g.network:sendMsg("activityIntegralWheel.multiWheel",b,nil,true)end
function draw(a,b)g.network:sendMsg("activityDraw.draw",b)end
if not _patchedDeepAudit3V1_scripts_game_modules_activity_bigWheel_BigWheelProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_bigWheel_BigWheelProxy_lua=true function onGetInfo(a,b,c,d)if type(b)~="table"then return end a.dataInfo=b if d then d(b,c)end end function receiveBoxReward(a,b,c,d)g.network:sendMsg("activityIntegralWheel.receiveBoxReward",function(a,c)if a=="err"or a=="fail"or a==false then return end if b then b(a,c)end end,{c,d},true)end end end)
_R("game/modules/activity/bigWheel/BigWheelRewardItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",6817,"setData",5875)
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/activity/bigWheel/BigWheelRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
BigWheelRewardItemCell=_RM"activity.bigWheel.BigWheelRewardItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
function ctor(a,b,c)
super.ctor(a)
a._title=c.title or lang("translate_1392")
a._tips1=c.tips1 or lang("shen_145")
a.ware_buy_type=c.ware_buy_type or 1
a._data=c
a:_initLayout()
if(a._data.state==1)then
a:setBlackBg()
else
a:setOutSideClose(true)
end
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),BigWheelRewardItemCell,100,27)
local b=a._data.reward
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
local c=a._data.score
a._numLbl=a._panel:getUIByName("Label_choujiangNum")
a._numLbl:setText(c)
local d=a._panel:getUIByName("Label_title")
d:setText(a._title)
g.util.addLabelStroke(d,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Panel_strongh2"):setVisible(false)
a._panel:getUIByName("Panel_choujiang"):setVisible(true)
local e=a._panel:getUIByName("Button_confirm")
e:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if a._data.state==-1 then
local f=ImageView:create()
f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
f:setScale(0.75)
e:setVisible(false)
e:getParent():addChild(f)
f:setPosition(ccp(e:getPositionX(),e:getPositionY()))
a._numLbl:setColor(ccc3(0,255,0))
else
if a._data.state==1 then
e:setTouchEnabled(true)
a._numLbl:setColor(ccc3(0,255,0))
g.util:shader(e,0)
else
e:setTouchEnabled(false)
a._numLbl:setColor(ccc3(255,0,0))
g.util:shader(e,1)
end
end
local h=a._panel:getUIByName("Label_jfiendadao")
h:setText(a._tips1)
local i=a._numLbl
local j=a._panel:getUIByName("Label_kelingqu")
j:setText(lang("can_get_reward"))
local k=h:getSize().width
local l=i:getSize().width
local m=j:getSize().width
local n=k+l+m
local o=e:getPositionX()-n*0.5+k
h:setPositionX(o)
o=o+l*0.5
i:setPositionX(o)
o=o+l*0.5
j:setPositionX(o)
end
function _setItemContainerData(a,b)
if not b then return end
local c=100
local d=30
a._itemContainer:removeAllChildrenWithCleanup(true)
local e=0
for f,g in ipairs(b)do
local h=BigWheelRewardItemCell:new()
local i={reward=g,max=#b,type=a.ware_buy_type}
h:setData(i,f)
a._itemContainer:addChild(h)
f=f-1
local j=(c+d)*f
local k=0
h:setPosition(ccp(j,k))
if j>e then e=j end
end
e=e+c
local l=a._itemContainer:getParent():getContentSize()
local m=(l.width-e)*0.5
a._itemContainer:setPositionX(m)
end
_B(_M,"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933,"_getReward",1574)
function getName(a)return g.panelNameConst.bigWheelRewardPanel end
_B(_M,"dispose",2944) end)
_R("game/modules/activity/btn/ActivityListBtnCell",function()return function(...)
module(...,seeall("ui.BaseListViewCell"),package.seeall)ActivityProxy=require("game.modules.activity.ActivityProxy")
function ctor(self)super.ctor(self)self.data=nil self.proxy=ActivityProxy:ins()self:initlayout()self.isSelect=false
end function initlayout(self)self.panel=g.baseJsonUI:new("UI_activity_activityCell")self:addChild(self.panel)
self.button_activity=self.panel:getUIByName("Button_activity")self.image=self.panel:getUIByName("Image_19")
self.image_red=self.panel:getUIByName("Image_red")self.label_name=self.panel:getUIByName("Label_name")if self.label_name then
self.label_name:setAnchorPoint(CCPoint(0,0.5))self.label_name:setPositionX(86)end self.image_red:setVisible(false)
self.button_activity:setTitleOffsetPosition(ccp(15,0))self.button_activity:setTitleColor(ccc3(0xd3,0xbd,0x90))
self.button_activity:enableTitleStroke(ccc3(0x42,0x1f,0x1b),1,true)self.panel:addEvent(self:createTabEvent())
self.panel:addTouchBeginSoundMap(self:createTabSound())end
function setRedPointVisible(self,visi)self.data.isRedShow=visi self.image_red:setVisible(visi)end
function setNewIconVisible(self,visi)if visi then self.image_red:setVisible(false)self:addNewTips()else
self.image_red:setVisible(self.data.isRedShow)self:removeNewTips()end end
function addNewTips(self)if self.effectSprite then return end local data={}data.type=g.modelConst.MT_NORMALEFFECT
data.motion_id="newziUI"data.path="common/"self.effectSprite=g.actionDisplayManager:getActionSprite(data)
self.effectSprite:setPosition(ccp(165,62))self:addNode(self.effectSprite)self.effectSprite:play()end
function removeNewTips(self)if self.effectSprite then self.effectSprite:dispose()self.effectSprite:removeFromParentAndCleanup(true)
self.effectSprite=nil end end
function setData(self,data)self.data=data self.label_name:setScale(1)self.label_name:setText(self.data["name"])
local lblW=self.label_name:getContentSize().width if lblW>125 then self.label_name:setScale(125/lblW)end
self:setRedPointVisible(data.isRedShow)self:setNewIconVisible(self.proxy:isNotShowNewByActId(self.data["id"]))
iconTexturePath=string.format("%s%s.png",g.resPathConst.Icon,self.data["icon"])self.image:loadTexture(iconTexturePath)
end function createTabEvent(self)local tab={}tab["Button_activity"]=function()self:cellSelectedBySelf()
end return tab end function createTabSound(self)local tab={}tab["Button_activity"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return tab end function setSelected(self)if self.isSelect then return end self.isSelect=true self.button_activity:setBright(false)
sendNotification(g.noteConst.ACTIVITY_REFRESH_ITEM,self.data)self.proxy:setShowNewByActId(self.data["id"])
self:setNewIconVisible(false)end
function cancelSelected(self)self.isSelect=false self.button_activity:setBright(true)end
function dispose(self)self:removeNewTips()if self.panel then self.panel:removeFromParentAndCleanup(true)
self.panel=nil end self.proxy=nil super.dispose(self)end
end end,true)
_R("game/modules/activity/cell/ActivityItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",6817,"setData",5875)
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
local e=b.icon_type or g.priceTypeConst.TYPE_5
a._icon=g.priceIconFactory:createIconByTable(b,e,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(0,5))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b,c)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/activity/cell/ActivityNameItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",6817,"setData",5875)
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a._icon:setAnchorPoint(ccp(0.5,0.5))
a._icon:setPosition(ccp(70,65))
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b,c)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/activity/cell/ActivityRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a:initlayout()
a.items={}
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_itemCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_condition=a.panel:getUIByName("Label_condition")
a.Button_recieve=a.panel:getUIByName("Button_get")
end
_B(_M,"createTabEvent",2754,"createTabSound",1945,"getReward",2)
function setData(a,b,c)
super.setData(a,b,c)
a:closeItems()
for d=1,#a.reward do
local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(e)
local f=15+(110*(d-1))
e:setPosition(ccp(f,10))
a.items[d]=e
end
end
_B(_M,"closeItems",4346)
function dispose(a)a:closeItems()a.panel=nil end end)
_R("game/modules/activity/fanpaizi/FanpaiziPanel",function(...) module(...,_SU"BaseUI",_PS)FanpaiziProxy=_RM"activity.fanpaizi.FanpaiziProxy"ARM_PATH="turnCard/"TURNCARD_UP_ARM="fanpaiTX_up"TURNCARD_DOWN_ARM="fanpaiTX_down"TURNCARD_DOWN_CIRCLE_ARM="fanpaiTX_down_xunhuan"STATE_PAIZI_ONE=1 STATE_PAIZI_KEY=2 STATE_PAIZI_WUSHI=3
function ctor(a,b)super.ctor(a,b)local c=function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FANPAIZI)then g.alertSuspend:showAlert(lang"dzj_str_5")return end a.proxy=FanpaiziProxy:ins()a:loadRes()a:initLayout()a:dataReady()end a.isAllReady=true g.festivalManager:updateRemoteCsv(c)end
function dataReady(a)a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FANPAIZI)local b=a.db:getAllIds()a.data=a.db:getRowById(1)a.state=a.STATE_PAIZI_ONE local c=a.db.endTime-g.timeManager:getServerTime()local d=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()a.Label_time:setText(lang"dzj_str_6"..g.timeUtil:getDayTimeStringBySecond(c))if c<=0 then a.Label_time:stopAllActions()a.isOver=true a.proxy:updateRedPoint()end c=c-1 end),CCDelayTime:create(1)))a.Label_time:runAction(d)g.util.addLabelStroke(a.Label_time,ccc3(0x00,0x00,0x00))a.proxy:getInfo(function(b)a.info_data=b a:updatePoints()a.proxy.updateFun=function()a.info_data.draw_point=a.proxy.points a:updatePoints()end end)end
function updatePoints(a)a.proxy.points=a.info_data.draw_point a.proxy.draw_num=a.info_data.draw_num a.proxy:updateRedPoint()a.Label_integralNum:setText(a.info_data.draw_point)a.Label_finish_drawNum:setText(a.info_data.draw_num)a.Label_drawNum:setText(math.min(a.data.draw_num_limit-a.info_data.draw_num,math.floor(a.info_data.draw_point/a.data.draw_sxpend_integral)))a.Label_remainNum:setText(a.data.draw_num_limit-a.info_data.draw_num)local b=math.min(a.data.draw_num_limit-a.info_data.draw_num,math.floor(a.info_data.draw_point/a.data.draw_sxpend_integral))if a.data.lv_limit<=g.mainData.userdata.level then if b>=a.data.num_limit then a.Button_continue:setTitleText(lang"translate_931")else a.Button_continue:setTitleText(lang"translate_932")end a.state=a.STATE_PAIZI_KEY else a.state=a.STATE_PAIZI_ONE a.Button_continue:setTitleText(lang"ui_1442")end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_activity_integral_draw"a:addChild(a.panel)a.Label_time=a.panel:getUIByName"Label_time"g.util.addLabelStroke(a.Label_time,ccc3(0x83,0x00,0x92))a.Label_integralNum=a.panel:getUIByName"Label_integralNum"g.util.addLabelStroke(a.Label_integralNum,ccc3(0x78,0x00,0x00))a.Label_finish_drawNum=a.panel:getUIByName"Label_finish_drawNum"a.Label_drawNum=a.panel:getUIByName"Label_drawNum"g.util.addLabelStroke(a.Label_drawNum,ccc3(0x78,0x00,0x00))a.Label_remainNum=a.panel:getUIByName"Label_remainNum"g.util.addLabelStroke(a.Label_remainNum,ccc3(0x78,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName"Label_des2",ccc3(0x78,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName"Label_des",ccc3(0x78,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName"Label_remainDes",ccc3(0x78,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName"Label_des7",ccc3(0x83,0x00,0x92))g.util.addLabelStroke(a.panel:getUIByName"Label_title",ccc3(0x83,0x00,0x92))g.util.addLabelStroke(a.panel:getUIByName"Label_des6",ccc3(0x83,0x00,0x92))g.util.addLabelStroke(a.panel:getUIByName"Label_des7",ccc3(0x83,0x00,0x92))g.util.addLabelStroke(a.panel:getUIByName"Label_des4",ccc3(0x83,0x00,0x92))g.util.addLabelStroke(a.panel:getUIByName"Label_des5",ccc3(0x83,0x00,0x92))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Panel_card1=a.panel:getUIByName"Panel_card1"a.Panel_card2=a.panel:getUIByName"Panel_card2"a.Panel_card3=a.panel:getUIByName"Panel_card3"a.Image_turnCard1_front=a.panel:getUIByName"Image_turnCard1_front"a.Image_turnCard2_front=a.panel:getUIByName"Image_turnCard2_front"a.Image_turnCard3_front=a.panel:getUIByName"Image_turnCard3_front"a.Image_turnCard1_back=a.panel:getUIByName"Image_turnCard1_back"a.Image_turnCard2_back=a.panel:getUIByName"Image_turnCard2_back"a.Image_turnCard3_back=a.panel:getUIByName"Image_turnCard3_back"a.Panel_touch1=a.panel:getUIByName"Panel_touch1"a.Panel_touch2=a.panel:getUIByName"Panel_touch2"a.Panel_touch3=a.panel:getUIByName"Panel_touch3"a.Button_continue=a.panel:getUIByName"Button_continue"a.Button_exit=a.panel:getUIByName"Button_exit"a.Button_continue:setVisible(false)a.Button_exit:setVisible(false)a.Button_exit:enableTitleStroke(ccc3(0xb3,0x2a,0x00),2,true)a.Button_continue:enableTitleStroke(ccc3(0xb3,0x2a,0x00),2,true)a.Image_des=a.panel:getUIByName"Image_des"end
function addItem(a,b,c,d)local e=g.util:parseDropsToTable(b)[1]if c==d then g.rewardManager:addRewardsByFixTb({e},false)end local f=a["Image_turnCard"..c.."_front"]if f.icon then f.icon:removeFromParentAndCleanup(true)end f.icon=g.priceIconFactory:createIconByTable(e,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.t_itemName=g.priceIconFactory:getNameByTable(e)local h=g.priceIconFactory:getPriceQualityByTypeAndID(e[1],e[2])a.t_itemColor=ccc3(g.qualityColourConst.getColourByQualityId(h))f:addChild(f.icon)f.icon:setPositionY(38)f.icon:setAnchorPoint(ccp(.5,.5))local i=a.panel:getUIByName("Label_name"..c)i:setText(a.t_itemName)i:setColor(a.t_itemColor)g.util.addLabelStroke(i,ccc3(0x00,0x00,0x00))end
function draw(a,b,c)if b then b={b.drop,b.show_drop_1,b.show_drop_2}table.insert(b,c,table.remove(b,1))a.Image_des:setVisible(false)a:addCardUpArm(c)else a.isAllReady=true end a.actionNum=3 for d=1,3 do local e=a:createDrawAction(CCCallFunc:create(function()local e=a["Image_turnCard"..d.."_back"]if b then e:setVisible(false)a:addItem(b[d],d,c)if d==c then a:addCardUpArm(c)end else e:setVisible(true)end end),CCCallFunc:create(function()a.actionNum=a.actionNum-1 if b and d~=c then a.Button_continue:setVisible(true)a.Button_continue:setTouchEnabled(true)a.Button_exit:setVisible(true)a.isAllReady=false elseif d==c then a:addCardDownCircleArm(c)AudioEngine.playEffectByID(426)end end),((d~=c and c~=nil)and.7 or nil))local f=a["Panel_card"..d]f:runAction(e)if f.cardDownCircleArm then f.cardDownCircleArm:removeFromParentAndCleanup(true)f.cardDownCircleArm=nil end f=a["Panel_touch"..d]if b then f:setTouchEnabled(false)else f:setTouchEnabled(true)end end end
function beginPlay(a,b)if a.isOver then g.alertSuspend:showAlert(lang"dzj_str_5")return end if a.data.draw_num_limit-a.info_data.draw_num<=0 then g.alertSuspend:showAlert(lang"dzj_str_18")return end if a.data.draw_sxpend_integral>a.info_data.draw_point then g.alertSuspend:showAlert(lang"dzj_str_19")return end local c=function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FANPAIZI)then g.alertSuspend:showAlert(lang"dzj_str_5")return end a.proxy:draw(function(c)local d=1 if a.state==a.STATE_PAIZI_ONE or a.isAllReady~=false then a:draw(c,b)else d=math.min(a.data.draw_num_limit-a.info_data.draw_num,math.floor(a.info_data.draw_point/a.data.draw_sxpend_integral))if d>=a.data.num_limit then d=a.data.num_limit end local e,f,h,i=g.util:parseDrops(c.drop)local j=g.util:mergeTable(e,f)local k=g.util:mergeTable(h,i)local l=g.util:mergeTable(j,k)g.rewardManager:addRewardsByFixTb(f,false)local m=g.util:parseDropsToTable(c.drop)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=m,closeCb=nil})end a.info_data.draw_point=a.info_data.draw_point-a.data.draw_sxpend_integral*d a.info_data.draw_num=a.info_data.draw_num+d a:updatePoints()end,a.state==a.STATE_PAIZI_KEY and a.isAllReady==false)end g.festivalManager:updateRemoteCsv(c)end
function createTabEvent(a)local b={}b.Panel_touch1=function(...)a:beginPlay(1)end b.Panel_touch2=function(...)a:beginPlay(2)end b.Panel_touch3=function(...)a:beginPlay(3)end b.Button_continue=function(...)if(a.actionNum or 0)>0 then return end if a.isAllReady then g.alertSuspend:showAlert(lang"dzj_str_20")return end if a.state==a.STATE_PAIZI_ONE then a:draw()else a:beginPlay()end end b.Button_exit=function(...)if(a.actionNum or 0)>0 then return end a:draw()a.Button_continue:setVisible(false)a.Button_exit:setVisible(false)a.Image_des:setVisible(true)end b.Button_integral=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,10)end b.Button_go=function(...)g.linkTargetManager:linkById(1)end b.Button_more=function()g.moduleManager.open(g.panelNameConst.introductionPanel,93)end return b end
function createTabSound(a)local b={}b.Panel_touch1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_touch2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_touch3=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_continue=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_exit=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_integral=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_go=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_more=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"createInstance",239,"loadRes",5303,"removeRes",5305)
function dispose(a)a:removeRes()if a.proxy then a.proxy.updateFun=nil end super.dispose(a)end
if not _patchedRecheck4FanpaiziV1 then _patchedRecheck4FanpaiziV1=true function createDrawAction(a,b,c,d)local e=CCArray:create()if d and d>0 then e:addObject(CCDelayTime:create(d))end e:addObject(CCCallFunc:create(function()AudioEngine.playEffectByID(409)end))e:addObject(CCScaleTo:create(.12,0,1))if b then e:addObject(b)end e:addObject(CCScaleTo:create(.12,1,1))if c then e:addObject(c)end return CCSequence:create(e)end function addCardUpArm(a,b)local c=b and a["Panel_card"..b]if not c or tolua.isnull(c)then return end local d={type=g.modelConst.MT_NORMALEFFECT,motion_id=TURNCARD_UP_ARM or"fanpaiTX_up",path=ARM_PATH or"turnCard/"}local e=g.actionDisplayManager:creatActionSprite(d)if e then e:setZOrder(-1)e:setCallBack(function()if _G.__deferDestroyCCNodeV12 then _G.__deferDestroyCCNodeV12(e)end end)e:play()c:addNode(e)end end function addCardDownArm(a,b)local c=b and a["Panel_card"..b]if not c or tolua.isnull(c)then return end local d={type=g.modelConst.MT_NORMALEFFECT,motion_id=TURNCARD_DOWN_ARM or"fanpaiTX_down",path=ARM_PATH or"turnCard/"}local e=g.actionDisplayManager:creatActionSprite(d)if e then e:setZOrder(-1)e:setCallBack(function()if _G.__deferDestroyCCNodeV12 then _G.__deferDestroyCCNodeV12(e)end end)e:play()c:addNode(e)end end function addCardDownCircleArm(a,b)local c=b and a["Panel_card"..b]if not c or tolua.isnull(c)then return end local d={type=g.modelConst.MT_NORMALEFFECT,motion_id=TURNCARD_DOWN_CIRCLE_ARM or"fanpaiTX_down_xunhuan",path=ARM_PATH or"turnCard/"}local e=g.actionDisplayManager:creatActionSprite(d)if e then e:play()e:setZOrder(-1)c:addNode(e)c.cardDownCircleArm=e end end end end)
_R("game/modules/activity/fanpaizi/FanpaiziProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1755)
function updateRedPoint(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_37]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_37)end
function isShowRedPoint(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FANPAIZI)then return end if not a.data then if not a.dataInfo then a:getInfo(function(b)a.points=b.draw_point a.draw_num=b.draw_num a:updateRedPoint()end)end a.data=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FANPAIZI):getRowById(1)g.network:regPushCallback("activityDraw.updatePoint",function(b)a.points=b.draw_point if a.updateFun then a.updateFun()end a:updateRedPoint()end)end local _dn=tonumber(a.draw_num)or 0 local _pt=tonumber(a.points)or 0 local _cost=math.max(1,tonumber(a.data and a.data.draw_sxpend_integral)or 1)local _lim=tonumber(a.data and a.data.draw_num_limit)or 0
isShow=math.min(_lim-_dn,math.floor(_pt/_cost))>0 return isShow end
function getInfo(a,b)local c=function(c,d)a:onGetInfo(c,d,b)end g.network:sendMsg("activityDraw.getInfo",c)end
function onGetInfo(a,b,c,d)a.dataInfo=b if d then d(b,c)end end
function draw(a,b,c)g.network:sendMsg("activityDraw.draw",b,{c},true)end end)
_R("game/modules/activity/item/ActivityCommonItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b)a.actId=b super.ctor(a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_shareMainMenu")
a:addChild(a.panel)
a.Label_instruction=a.panel:getUIByName("Label_des_0")
a.ListView_rewardList=a.panel:getUIByName("ListView_reward_0")
end
_B(_M,"resetItem",2,"getListData",2,"setData",2,"createInstance",239,"dispose",118) end)
