local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/activityBack/ActivityBackPanel",function(...)module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityBackGiftCell=_RM
"activityBack.cell.ActivityBackGiftCell"ActivityBackLoginCell=_RM"activityBack.cell.ActivityBackLoginCell"
ActivityBackRechargeCell=_RM"activityBack.cell.ActivityBackRechargeCell"ActivityBackPrivilegeCell=_RM
"activityBack.cell.ActivityBackPrivilegeCell"ActivityBackProxy=_RM"activityBack.ActivityBackProxy"LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"TYPE_GIFT=1 TYPE_LOGIN=2 TYPE_RECHARGE=3 TYPE_PRIVILEGE=4 function ctor(a)super.ctor(a)a.proxy=
ActivityBackProxy:ins()a.proxy:checkDataAvialable(function(...)a:initlayout()a:addNoter()a:setOutSideClose(true)end)end
function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_back_bg")a:addWidget(a.panel)a.lb_time=a.panel:getUIByName(
"Label_deadline")a.btn_activity=a.panel:getUIByName("Button_activity")a.btn_recharge=a.panel:getUIByName("Button_recharge")a.
btn_gift=a.panel:getUIByName("Button_sale")a.btn_login=a.panel:getUIByName("Button_login")a.panel_lihui=a.panel:getUIByName(
"Panel_lihui")a.img_red1=a.panel:getUIByName("Image_red1")a.img_red2=a.panel:getUIByName("Image_red2")a.img_red3=a.panel:
getUIByName("Image_red3")a.img_red4=a.panel:getUIByName("Image_red4")a.listView_list=a.panel:getUIByName("ListView_main")a.
armature=g.spineSpriteManager:getLihuiSprite(1128)a.panel_lihui:addChild(a.armature)a:initList()a.tabButtons=TabButtonList:
new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,
0x20))local b={}b[a.btn_login]=function()a:tabsHandler(TYPE_LOGIN)end b[a.btn_gift]=function()a:tabsHandler(TYPE_GIFT)end b[a
.btn_recharge]=function()a:tabsHandler(TYPE_RECHARGE)end b[a.btn_activity]=function()a:tabsHandler(TYPE_PRIVILEGE)end a.
tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btn_login)local c={}c[a.btn_login]=g.soundConst.
SOUND_UI_NORMAL_TABBUTTON c[a.btn_gift]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON c[a.btn_recharge]=g.soundConst.
SOUND_UI_NORMAL_TABBUTTON c[a.btn_activity]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(c)a:
tabsHandler(TYPE_LOGIN)a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc
,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a.proxy:getActOverTime())a:setReNodeState()end function addNoter(a
)regNotification(a.proxy.NOTE_BACK_RECEIVELOGIN,a.resetRpNode1,a)g.mainData.activityBackData:bindSetter("goldChange",a.
_rechargeChange,a)end function removeNoter(a)removeNotification(a.proxy.NOTE_BACK_RECEIVELOGIN,a)g.mainData.activityBackData:
unbindSetter("goldChange",a)end function resetRpNode1(a,b)a.img_red1:setVisible(g.mainData.activityBackData.rpNode_1:
getState())a.img_red3:setVisible(g.mainData.activityBackData.rpNode_3:getState())end function setReNodeState(a)a.img_red1:
setVisible(g.mainData.activityBackData.rpNode_1:getState())a.img_red2:setVisible(g.mainData.activityBackData.rpNode_2:
getState())a.img_red3:setVisible(g.mainData.activityBackData.rpNode_3:getState())a.img_red4:setVisible(g.mainData.
activityBackData.rpNode_4:getState())end _B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",523)function _rechargeChange(
a)if a.curType~=TYPE_RECHARGE then return end local b=a.proxy:getRechargeDbData()a._listViewAdapter:resetData(b)a.img_red3:
setVisible(g.mainData.activityBackData.rpNode_3:getState())end function tabsHandler(a,b)a.curType=b if b==TYPE_LOGIN then a.
_listViewAdapter:regUI(a.listView_list,nil,130,5,1,660,0)a._listViewAdapter:regCellCreater(a.cell_Login_Creater,a)local c=a:
getLoginDbData()a:sortByGet(c)a._listViewAdapter:resetData(c)elseif b==TYPE_GIFT then a._listViewAdapter:regUI(a.
listView_list,nil,130,5,1,660,0)a._listViewAdapter:regCellCreater(a.cell_Gift_Creater,a)local d=a:getGiftDbData()a:sortByGet(
d)a._listViewAdapter:resetData(d)if g.mainData.activityBackData.isShowRpNode2 then g.mainData.activityBackData.isShowRpNode2=
false g.mainData.activityBackData.rpNode_2:clearState()a.img_red2:setVisible(g.mainData.activityBackData.rpNode_2:getState())
end elseif b==TYPE_RECHARGE then a._listViewAdapter:regUI(a.listView_list,nil,160,5,1,660,0)a._listViewAdapter:
regCellCreater(a.cell_Recharge_Creater,a)local e=a:getRechargeDbData()a:sortByGet(e)a._listViewAdapter:resetData(e)if g.
mainData.activityBackData.isShowRpNode3 then g.mainData.activityBackData.isShowRpNode3=false g.mainData.activityBackData.
rpNode_3:clearState()a.img_red3:setVisible(g.mainData.activityBackData.rpNode_3:getState())end else a._listViewAdapter:regUI(
a.listView_list,nil,120,5,1,660,0)a._listViewAdapter:regCellCreater(a.cell_Privilege_Creater,a)local f=a:getActivityDbData()a
:sortByGet(f)a._listViewAdapter:resetData(f)if g.mainData.activityBackData.isShowRpNode4 then g.mainData.activityBackData.
isShowRpNode4=false g.mainData.activityBackData.rpNode_4:clearState()a.img_red4:setVisible(g.mainData.activityBackData.
rpNode_4:getState())end end a._listViewAdapter:selectedIndex(1)end function getActivityDbData(a)local b=a.proxy:
getActivityDbData()for c,d in ipairs(b)do d.isGet=not g.mainData.openSwitchData:isAlreadyOpen(d["function_node"])end return b
end function getLoginDbData(a)local b=a.proxy:getLoginDbData()for c,d in ipairs(b)do d.isGet=a.proxy:checkLoginIsGetById(d.id
)end return b end function getGiftDbData(a)local b=a.proxy:getGiftDbData()for c,d in ipairs(b)do a.proxy:getGiftNumById(d.id)
local e=g.util.getCostByTimes(d.number,a.proxy:getLogoffDay())local f=a.proxy:getGiftNumById(d.id)d.isGet=e-f<=0 end return b
end function getRechargeDbData(a)local b=a.proxy:getRechargeDbData()for c,d in ipairs(b)do d.isGet=a.proxy:
checkRechargeIsGetById(d.id)end return b end _B(_M,"sortByGet",6286)function initList(a,b)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_list,nil,130,5,1,660,0)end function cell_Gift_Creater(a,
b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("ActivityBackGiftCell")if d~=nil then return d end d=
ActivityBackGiftCell:new()d:setCellType("ActivityBackGiftCell")return d end function cell_Login_Creater(a,b,c)local d=a.
_listViewAdapter:getCellByCellTypeFromPool("ActivityBackLoginCell")if d~=nil then return d end d=ActivityBackLoginCell:new()d
:setCellType("ActivityBackLoginCell")return d end function cell_Recharge_Creater(a,b,c)local d=a._listViewAdapter:
getCellByCellTypeFromPool("ActivityBackRechargeCell")if d~=nil then return d end d=ActivityBackRechargeCell:new()d:
setCellType("ActivityBackRechargeCell")return d end function cell_Privilege_Creater(a,b,c)local d=a._listViewAdapter:
getCellByCellTypeFromPool("ActivityBackPrivilegeCell")if d~=nil then return d end d=ActivityBackPrivilegeCell:new()d:
setCellType("ActivityBackPrivilegeCell")return d end function getName(a)return g.panelNameConst.activityBackPanel end
function dispose(a)a:removeNoter()a._timeLblAdapter:dispose()a._listViewAdapter:dispose()a.armature:dispose()a.proxy=nil
super.dispose(a)end end)_R("game/modules/activityBack/ActivityBackProxy",function(...)module(...,_SC"BaseProxy",_PS)
NOTE_BACK_RECEIVELOGIN="note_back_receiveLogin"_B(_M,"ins",951)function essentialData(a)return{g.mainData.activityBackData}
end function getConfigData(a)if a.configDbData then return a.configDbData end a.configDbData=g.databaseManager.
activityBackConfigReader:getRowById(1)return a.configDbData end function getGiftDbData(a)if a.giftDbData then return a.
giftDbData end a.giftDbData={}local b=g.databaseManager.activityBackGiftReader:getAllIds()for c,d in ipairs(b)do local e=g.
databaseManager.activityBackGiftReader:getRowById(d)table.insert(a.giftDbData,e)end return a.giftDbData end function
getLoginDbData(a)if a.loginDbData then return a.loginDbData end a.loginDbData={}local b=a:getLoginMaxNum()for c=1,b do local
d=g.databaseManager.activityBackLoginReader:getRowById(c)if c==1 then table.insert(d.login_reward,1,{d.exp_base[1][1],d.
exp_base[1][2],d.exp_base[1][3]*b})table.insert(a.loginDbData,d)else table.insert(a.loginDbData,d)end end return a.
loginDbData end _B(_M,"getRechargeDbData",6011,"getActivityDbData",5999)function receiveLogin(a,b,c)local d=function(d,e)a:
onReceiveLogin(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_BACK_RECEIVELOGIN,d,{b})end function onReceiveLogin(a,b,c
,d,e)table.insert(g.mainData.activityBackData.backData["va_login"],d)g.mainData.activityBackData.rpNode_1:clearState(
)sendNotification(NOTE_BACK_RECEIVELOGIN)if e then e()end end function receiveRecharge(a,b,c)local d=function(d,e)a:
onReceiveRecharge(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_BACK_RECEIVERECHARGE,d,{b})end function
onReceiveRecharge(a,b,c,d,e)table.insert(g.mainData.activityBackData.backData["va_recharge"],d)g.mainData.activityBackData.
rpNode_3:clearState()sendNotification(NOTE_BACK_RECEIVELOGIN)if e then e()end end function buyGift(a,b,c,d)local e=function(e
,f)a:onBuyGift(e,f,b,c,d)end g.network:sendMsg(g.netConst.CS_ACTIVITY_BACK_BUYGIFT,e,{b,c})end function onBuyGift(a,b,c,d,e,f
)if not g.mainData.activityBackData.backData["va_gift"][tostring(d)]then g.mainData.activityBackData.backData["va_gift"][
tostring(d)]=0 end g.mainData.activityBackData.backData["va_gift"][tostring(d)]=g.mainData.activityBackData.backData[
"va_gift"][tostring(d)]+e if f then f()end end function getActOverTime(a)if not g.mainData.activityBackData.isOpen then
return 0 end local bd=g.mainData.activityBackData.backData or{}local b=tonumber(bd["start_time"])or g.timeManager:getServerTime()local c=g.timeUtil:getToday0AmTimeStamp(b)local d=a:
getLoginMaxNum()*86400 local e=g.timeManager:getServerTime()return c+d-e end function checkActTimeIsOver(a)return a:
getActOverTime()<=0 end function checkRechargeIsGetById(a,b)local c=(g.mainData.activityBackData.backData or{})["va_recharge"]if c
then for d,e in ipairs(c)do if e==b then return true end end end return false end function checkLoginIsGetById(a,b)local c=(g.
mainData.activityBackData.backData or{})["va_login"]if c and c[b]then for d,e in ipairs(c)do if e==b then return true end end end
return false end function getGiftNumById(a,b)local c=(g.mainData.activityBackData.backData or{})["va_gift"]if c then return c[
tostring(b)]or 0 end return 0 end function getLoginNum(a)local b=(g.mainData.activityBackData.backData or{})["login_num"]return b or
1 end function getLoginMaxNum(a)local cfg=a:getConfigData()local bd=g.mainData.activityBackData.backData or{}return(cfg and a.getCostByTimes(cfg["activity_time"]or{},tonumber(bd["logoff_days"])or 0))or 7 end function getCostByTimes(a,b)for c,d in ipairs(a)do if b<=d[1]then return d[2]end end return nil
end function getRechargeNum(a)local b=(g.mainData.activityBackData.backData or{})["recharge_num"]return b or 0 end function
getLogoffDay(a)local bd=g.mainData.activityBackData.backData or{}local b=tonumber(bd["logoff_days"])or 0 local cfg=a:getConfigData()return math.max(0,b-((cfg and tonumber(cfg["open_time"]))or 0))end end)_R(
"game/modules/activityBack/cell/ActivityBackGiftCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityBackItemCell=_RM"activityBack.cell.ActivityBackItemCell"
ActivityBackProxy=_RM"activityBack.ActivityBackProxy"_B(_M,"ctor",3056)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_back_gift")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.Label_discount=a.panel:getUIByName("Label_discount")a.Label_num=a.panel:getUIByName("Label_number")a.
Button_buy=a.panel:getUIByName("Button_buy")a.listView_list=a.panel:getUIByName("ListView_gift")a.Label_tips3=a.panel:
getUIByName("Label_tips3")a.panel_icon=a.panel:getUIByName("Panel_icon")end _B(_M,"createTabEvent",2749,"createTabSound",1924
,"initList",4840,"cellCreater",4085)function setData(a,b,c)super.setData(a,b,c)a.id=b["id"]a.gift_reward=b["gift_reward"]a.
gift_charge=b["gift_charge"]a.gift_reward_gold=b["gift_reward_gold"]a.number=b["number"]a.ifNumber=b["if_number"]a.
level_limit=b["level_limit"]a.Label_num:setText(a:getCanBuyNum())a.Label_discount:setText(string.format(lang("armRecuit_10"),
a.gift_charge))a.Label_tips3:setText(string.format(lang("translate_1539"),a.level_limit))if a.item then a.item:
removeFromParentAndCleanup(true)a.item=nil end a.item=ActivityBackItemCell:new()local d={reward={a.gift_reward_gold[1][1],0,a
.gift_reward_gold[1][2]}}a.item:setData(d)a.panel_icon:addChild(a.item)local e=a:getRewardListData()a._listViewAdapter:
resetData(e)a:setBtnState()end function getCanBuyNum(a)a.canNum=g.util.getCostByTimes(a.number,a.proxy:getLogoffDay())local b
=a.proxy:getGiftNumById(a.id)return a.canNum-b end function buy(a)if a.proxy:checkActTimeIsOver()then g.alertSuspend:
showAlert(lang("activity_2"))return end if g.mainData.userdata.level<a.level_limit then g.alertSuspend:showAlert(string.
format(lang("translate_1540"),a.level_limit))return end if not g.spendManager:checkIsEnoughByFixTb(a.gift_reward_gold,true)
then return end if g.util:checkBagsFullByRewards(a.gift_reward)then return end if a.ifNumber==1 then local b=function(b)a:
buyGift(b.num)end g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.id,rewardData=a.gift_reward[1],flag=
"ActExchangeCell",canBuyNum=a:getCanBuyNum(),priceType=a.gift_reward_gold[1][1],priceNum=a.gift_reward_gold[1][2],sureCb=b})
return end a:buyGift(1)end function buyGift(a,b)local c=function()local c={}for d,e in ipairs(a.gift_reward)do table.insert(c
,{e[1],e[2],e[3]*b})end g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel
,c)g.spendManager:spendByInfo(a.gift_reward_gold[1][1],a.gift_reward_gold[1][2]*b)a:setBtnState()a.Label_num:setText(a:
getCanBuyNum())end a.proxy:buyGift(a.id,b,c)end function getRewardListData(a)local b={}for c,d in ipairs(a.gift_reward)do
table.insert(b,{reward=d})end return b end function setBtnState(a)local b=a:getCanBuyNum()local c=b<=0 local d=g.mainData.
userdata.level<a.level_limit if c or d then g.util:shader(a.Button_buy,1)a.Button_buy:setTouchEnabled(false)a.Label_tips3:
setVisible(true)else g.util:shader(a.Button_buy,0)a.Button_buy:setTouchEnabled(true)a.Label_tips3:setVisible(false)end end
_B(_M,"dispose",2804)end)_R("game/modules/activityBack/cell/ActivityBackItemCell",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",223,"setData",2793,"createIcon",6117,"dispose",3070)end)_R(
"game/modules/activityBack/cell/ActivityBackLoginCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityBackItemCell=_RM"activityBack.cell.ActivityBackItemCell"
ActivityBackProxy=_RM"activityBack.ActivityBackProxy"_B(_M,"ctor",3056)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_back_login")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.btn_get=a.panel:getUIByName("Button_get")a.img_yilingqu=a.panel:getUIByName("Image_yilingqu")a.image_bgDay
=a.panel:getUIByName("Image_bgDay")a.listView_list=a.panel:getUIByName("ListView_reward")a.dayImg=g.baseNumberImage:new(g.
numberImageConst.BIG_VIP,0)a.dayImg:setPosition(ccp(1,0))a.dayImg:setAnchorPoint(CCPoint(0.5,0.5));a.dayImg:setScale(0.8)a.
image_bgDay:addChild(a.dayImg)end _B(_M,"initList",4840)function cellCreater(a)local b=a._listViewAdapter:
getCellByCellTypeFromPool("ActivityBackLoginCell")if b~=nil then return b end b=ActivityBackItemCell:new()b:setCellType(
"ActivityBackLoginCell")return b end _B(_M,"createTabEvent",2754,"createTabSound",1945)function setData(a,b,c)super.setData(a
,b,c)a.id=b["id"]a.login_reward=b["login_reward"]a.login_days=b["login_days"]a.dayImg:setText(a.login_days)local d=a:
getRewardListData()a._listViewAdapter:resetData(d)a:setBtnState()end function getReward(a)if a.proxy:checkActTimeIsOver()then
g.alertSuspend:showAlert(lang("activity_2"))return end if g.util:checkBagsFullByRewards(a.login_reward)then return end local
b=function()g.rewardManager:addRewardsByFixTb(a.login_reward,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,a.login_reward)a:setBtnState()end a.proxy:receiveLogin(a.id,b)end function setBtnState(a)local b=a.
proxy:checkLoginIsGetById(a.id)if b then a.btn_get:setVisible(false)a.img_yilingqu:setVisible(true)else a.btn_get:setVisible(
true)a.img_yilingqu:setVisible(false)local c=g.mainData.activityBackData.backData["login_num"]if c<a.login_days then g.util:
shader(a.btn_get,1)a.btn_get:setTouchEnabled(false)else g.util:shader(a.btn_get,0)a.btn_get:setTouchEnabled(true)end end end
function getRewardListData(a)local b={}for c,d in ipairs(a.login_reward)do table.insert(b,{reward=d})end return b end _B(_M,
"dispose",2064)end)_R("game/modules/activityBack/cell/ActivityBackPrivilegeCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityBackItemCell=_RM
"activityBack.cell.ActivityBackItemCell"ActivityBackProxy=_RM"activityBack.ActivityBackProxy"function ctor(a)super.ctor(a)a.
proxy=ActivityBackProxy:ins()a:initlayout()end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_back_activitiesPrivilege")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a
:createTabSound())a.Label_open_des=a.panel:getUIByName("Label_open_des")a.Button_buy=a.panel:getUIByName("Button_buy")a.
Label_activity_name=a.panel:getUIByName("Label_activity_name")a.Label_activity_des=a.panel:getUIByName("Label_activity_des")a
.Label_activity_des2=a.panel:getUIByName("Label_activity_des2")a.Label_rewardNum=a.panel:getUIByName("Label_rewardNum")a.
Image_icon=a.panel:getUIByName("Image_icon")end function createTabEvent(a)local b={}b["Button_buy"]=function(...)g.
linkTargetManager:linkById(a.data["link_id"])end return b end _B(_M,"createTabSound",1924,"initList",4840,"cellCreater",4085)
function setData(a,b,c)super.setData(a,b,c)a.Label_activity_name:setText(b["activity_name"])a.Label_activity_des:setText(b[
"activity_des"])a.Label_rewardNum:setText(b["activity_des2"])local d=g.databaseManager.openSwitchReader:functionPreOpenTips(b
["function_node"])a.Label_open_des:setText(d)local e=b["activity_icon"]if e then local f=string.format("%s%s",g.resPathConst.
Icon,e)a.Image_icon:loadTexture(f)end a:setBtnState()end function setBtnState(a)local b=g.mainData.openSwitchData:
isAlreadyOpen(a.data["function_node"])a.Button_buy:setVisible(b)a.Label_open_des:setVisible(not b)end _B(_M,"dispose",965)end
)_R("game/modules/activityBack/cell/ActivityBackRechargeCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityBackItemCell=_RM"activityBack.cell.ActivityBackItemCell"
ActivityBackProxy=_RM"activityBack.ActivityBackProxy"_B(_M,"ctor",3056)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_back_refresh")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.label_goldnum=a.panel:getUIByName("Label_number1")a.label_pro=a.panel:getUIByName("Label_number2")a.
btn_get=a.panel:getUIByName("Button_get")a.btn_recharge=a.panel:getUIByName("Button_recharge")a.img_yilingqu=a.panel:
getUIByName("Image_yilingqu")a.listView_list=a.panel:getUIByName("ListView_reward")end function createTabEvent(a)local b={}b[
"Button_get"]=function(...)a:getReward()end b["Button_recharge"]=function(...)if a.proxy:checkActTimeIsOver()then g.
alertSuspend:showAlert(lang("activity_2"))return end local cur=tonumber(a.proxy:getRechargeNum())or 0 local nb=math.max(10,(tonumber(a.recharge_demand)or 60)-cur)g.SDKUtil.pay(tostring(a.id or 1),tostring(nb),"04","ActivityBack","NB","",{42,tonumber(a.id)or 1,nb})end return b end _B(_M,
"createTabSound",3361)function getReward(a)if a.proxy:checkActTimeIsOver()then g.alertSuspend:showAlert(lang("activity_2"))
return end if g.util:checkBagsFullByRewards(a.recharge_reward)then return end local b=function()g.rewardManager:
addRewardsByFixTb(a.recharge_reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.recharge_reward)a:
setBtnState()end a.proxy:receiveRecharge(a.id,b)end _B(_M,"initList",4840)function cellCreater(a)local b=a._listViewAdapter:
getCellByCellTypeFromPool("ActivityBackRechargeCell")if b~=nil then return b end b=ActivityBackItemCell:new()b:setCellType(
"ActivityBackRechargeCell")return b end function setData(a,b,c)super.setData(a,b,c)a.id=b["id"]a.recharge_reward=b[
"recharge_reward"]a.recharge_demand=b["recharge_demand"]a.label_goldnum:setText(a.recharge_demand)local d=a.proxy:
getRechargeNum()if d>a.recharge_demand then d=a.recharge_demand end a.label_pro:setText(string.format("%s/%s",d,a.
recharge_demand))local e=a:getRewardListData()a._listViewAdapter:resetData(e)a:setBtnState()end function getRewardListData(a)
local b={}for c,d in ipairs(a.recharge_reward)do table.insert(b,{reward=d})end return b end function setBtnState(a)if a.proxy
:checkRechargeIsGetById(a.id)then a.img_yilingqu:setVisible(true)a.btn_get:setVisible(false)a.btn_recharge:setVisible(false)
return end a.img_yilingqu:setVisible(false)local b=a.proxy:getRechargeNum()local c=b>=a.recharge_demand a.btn_get:setVisible(
c)a.btn_recharge:setVisible(not c)end _B(_M,"dispose",2078)end)
