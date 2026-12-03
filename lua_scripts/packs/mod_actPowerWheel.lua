local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/actPowerWheel/ActPowerWheelPanel",function(...) module(...,_SU"BasePanel",_PS)ActPowerWheelProxy=_RM"actPowerWheel.ActPowerWheelProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ActPowerWheelRecordCell=_RM"actPowerWheel.component.ActPowerWheelRecordCell"TabButtonList=require"ui.TabButtonList"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"ActPowerWheelUI1=_RM"actPowerWheel.component.ActPowerWheelUI1"ActPowerWheelUI2=_RM"actPowerWheel.component.ActPowerWheelUI2"UIEffectUtil=require"ui.UIEffectUtil"_cur_id=nil _panel_data=nil
function dispose(a)a:removeBindable()a:removeNoter()a:removeCdTimer()if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil if a._box_armatures then for b,c in pairs(a._box_armatures)do c:removeFromParentAndCleanup(true)end end a._box_armatures=nil a._cur_id=nil a._panel_data=nil a._box_path_open=nil a._box_path_close=nil a._box_path_full=nil a:removeRes()super.dispose(a)end
function addBindable(a)g.mainData.actPowerWheelData:bindSetter("_today_integral",a.updateBoxInfo,a)end
function removeBindable(a)g.mainData.actPowerWheelData:unbindSetter("_today_integral",a)end
function loadRes(a)g.assetManager:loadRes"common/baoxiangTX_A_1"g.assetManager:loadRes"common/UI_baguaTX_BG"g.assetManager:loadRes"common/UI_baguaTX_dennglong"g.assetManager:loadRes"common/UI_baguaTX_yuan"g.assetManager:loadRes"common/UI_baguaTX_waifaguang"end
function removeRes(a)g.assetManager:removeRes"common/baoxiangTX_A_1"g.assetManager:removeRes"common/UI_baguaTX_BG"g.assetManager:removeRes"common/UI_baguaTX_dennglong"g.assetManager:removeRes"common/UI_baguaTX_yuan"g.assetManager:removeRes"common/UI_baguaTX_waifaguang"end
function removeNoter(a)removeNotification(g.noteConst.NOTE_ACTPOWERWHEEL_UPDATE_RECORD,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_ACTPOWERWHEEL_UPDATE_RECORD,a.recevieUpdateRecord,a)end
_B(_M,"removeCdTimer",2562)
function ctor(a)a._proxy=ActPowerWheelProxy:ins()a._proxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)a:loadRes()a:initLayout()a:initResouceUI()a._box_armatures={}a:updateLayout()a:addBindable()a:addNoter()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_activity_power_wheel_main"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())local b=a._panel:getUIByName"ListView_show"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,ActPowerWheelRecordCell,60)a._lb_btn_name_1=a._panel:getUIByName"Label_shenji"a._lb_btn_name_2=a._panel:getUIByName"Label_qiankun"local c=a._panel:getUIByName"Button_shenji"local d=a._panel:getUIByName"Button_qiankun"a._img_bg=a._panel:getUIByName"Image_bg"a.tabButtons=TabButtonList:new()local e={c,d}local f={}f[c]=function()a:typeChangeHandler(g.activityConst.ACT_WHEEL_RANK_TYPE_1)end f[d]=function()a:typeChangeHandler(g.activityConst.ACT_WHEEL_RANK_TYPE_2)end a.tabButtons:setBtnList(e)a.tabButtons:setButtons(f)a.tabButtons:setDefaultSelect(e[1])a.tabButtons:setAllDefaultSound()a._cur_id=g.activityConst.ACT_WHEEL_RANK_TYPE_1 a._lb_time=a._panel:getUIByName"Label_time"a._lb_integral=a._panel:getUIByName"Label_integral"g.util.addLabelStroke(a._lb_time)g.util.addLabelStroke(a._lb_integral)local h=g.databaseManager.actWheelRankConfigReader:getAllIntergral()for i,j in pairs(h)do local k=a._panel:getUIByName("Label_box"..i.."_num")g.util.addLabelStroke(k)k:setText(j)end a._panel_data={}local l={ActPowerWheelUI1,ActPowerWheelUI2}local m={g.activityConst.ACT_WHEEL_RANK_TYPE_1,g.activityConst.ACT_WHEEL_RANK_TYPE_2}local n={g.resPathConst.PublicSource.."big/big_bg_activity_superpowerwheel.jpg",g.resPathConst.PublicSource.."big/big_bg_activity_powerwheel.jpg"}for o,p in pairs(m)do a._panel_data[p]={}a._panel_data[p].class_name=l[o]a._panel_data[p].bg_path=n[o]end local q=g.databaseManager.actWheelRankConfigReader:getAllIntergral()a._box_path_open={}a._box_path_close={}a._box_path_full={}for r,s in pairs(q)do a._box_path_open[r]="public_box_"..r.."_open.png"a._box_path_close[r]="public_box_"..r.."_close.png"a._box_path_full[r]="public_box_"..r.."_full.png"end end
function initResouceUI(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{{g.priceTypeConst.ITEM,16014,true},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:addWidget(a._resourcesUI)end
function updateLayout(a)a:initCdTimer()a:updateListView()a:updateBoxInfo()a:typeChangeHandler(a._cur_id)end
function updateListView(a)local b=a._proxy:getBroadcaseList()or{}a._list_adapter:resetData(b)a._list_adapter:jumpToIndex(#b)end
function recevieUpdateRecord(a,b)if b and b.data and a._list_adapter then local c=b.data if c.is_remove then local d=c.remove_index a._list_adapter:removeDataAt(d)end if c.is_add then local e=c.add_index local f=c.add_data a._list_adapter:addDataAt(f,e)end local g=c.length a._list_adapter:jumpToIndex(g)end end
function updateBoxInfo(a)if not a._box_armatures then a._box_armatures={}end local b=g.resPathConst.PublicSourceBox local c=a._proxy:getTodayIntegral()local d=g.databaseManager.actWheelRankConfigReader:getAllIntergral()local e=0 for f,h in pairs(d)do local i=a._panel:getUIByName("ProgressBar_box"..f)local j=a._panel:getUIByName("Button_box"..f)local k=a._box_armatures[f]local l=false if c>=h then i:setPercent(100)local m=b if a._proxy:checkCanGetBoxByIndex(f)then m=b..a._box_path_full[f]l=true else m=b..a._box_path_open[f]if k then k:removeFromParentAndCleanup(true)k=nil a._box_armatures[f]=nil end end j:loadTextures(m,m,m)else local n=(c-e)/(h-e)*100 i:setPercent(n)local o=b..a._box_path_close[f]j:loadTextures(o,o,o)end if k then k:setVisible(l)end e=h end a._lb_integral:setText(lang"translate_1228"..c)end
function initCdTimer(a)a:removeCdTimer()local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_POWER_WHEEL)or{}local c=b.startTime or 0 local d=b.endTime or 0 local e=g.timeManager:getServerTime()if e>=c and e<d then a._left_cd_time=d-e local f=lang"ui_50"local h=function()a._left_cd_time=a._left_cd_time-1 local b=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)a._lb_time:setText(f..b)end local i=function()a:removeCdTimer()a._lb_time:setText(lang"newYear_5")end a._cd_timer=g.timerManager:addTimer(1,h,i,a._left_cd_time)local j=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)a._lb_time:setText(f..j)end end
function typeChangeHandler(a,b)a._cur_id=b if a._ui_adapter then a._ui_adapter:dispose()a._ui_adapter:removeFromParentAndCleanup(true)end a._ui_adapter=nil a._ui_adapter=a._panel_data[a._cur_id].class_name:new()a._ui_adapter:setData(a._cur_id)local c=a._panel:getUIByName"Panel_wheel"c:addChild(a._ui_adapter)a._img_bg:loadTexture(a._panel_data[a._cur_id].bg_path)local d={g.activityConst.ACT_WHEEL_RANK_TYPE_1,g.activityConst.ACT_WHEEL_RANK_TYPE_2}local e={a._lb_btn_name_1,a._lb_btn_name_2}for f,h in pairs(d)do local i=e[f]if h==a._cur_id then i:setColor(ccc3(0xff,0xff,0xff))g.util.addLabelStroke(i,ccc3(0x5c,0x33,0x20))else i:setColor(ccc3(0xbf,0xa2,0x75))g.util.addLabelStroke(i,ccc3(0x26,0x17,0x17))end end local j=false if a._bg_armature then a._bg_armature:setVisible(j)end end
function boxHandler(a,b)local c={}c.boxIndex=b c.cb=function()a:updateBoxInfo()end g.moduleManager.open(g.panelNameConst.actPowerWheelBoxPanel,c)end
function introductionHandler(a)g.moduleManager.open(g.panelNameConst.introductionPanel,31)end
function ranklistHandler(a)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER_WHEEL)then g.moduleManager.open(g.panelNameConst.actPowerWheelRankPanel)else g.alertSuspend:showAlert(lang"activity_2")end end
function closeHandler(a)a._proxy:leaveRoom(function()a:close()end)end
function createEventTable(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_introduction=function()a:introductionHandler()end b.Button_ranklist=function()a:ranklistHandler()end b.Button_box1=function()a:boxHandler(1)end b.Button_box2=function()a:boxHandler(2)end b.Button_box3=function()a:boxHandler(3)end b.Button_box4=function()a:boxHandler(4)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_introduction=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box3=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box4=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"backPanel",1007,"fixedTimeRefreshView",183)
function getName(a)return g.panelNameConst.actPowerWheelPanel end end)
_R("game/modules/actPowerWheel/ActPowerWheelProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",677)
function _moduleRequestMethodName(a)return g.netConst.CS_ACTPOWERWHEEL_ENTER end
_B(_M,"_moduleRequestArgs",37)
function parseData(a,b)g.mainData.actPowerWheelData:initBroadcaseList(b.log)g.mainData.actPowerWheelData:setPoolGoldData(b.pool)end
function getInfoDataById(a,b)return g.mainData.actPowerWheelData:getInfoDataById(b)end
function getFreeTimesById(a,b)return g.mainData.actPowerWheelData:getFreeTimesById(b)end
function getMaxFreeTimsById(a,b)return g.databaseManager.actWheelRankConfigReader:getFreeNumById(b)end
_B(_M,"getIntegral",887)
function getTodayIntegral(a)return g.mainData.actPowerWheelData:getTodayIntegral()end
function getBoxInfo(a)return g.mainData.actPowerWheelData:getBoxInfo()end
function getBroadcaseList(a)return g.mainData.actPowerWheelData:getBroadcaseList()end
function getHaveGoldById(a,b)local c=a:getInfoDataById(b)if c then return c.gold or 0 end return 0 end
function getCostByIdAndNumber(a,b,c)local d=false if c==1 then local e=a:getFreeTimesById(b)if e>0 then return true end end local f local h=0 local i=g.mainData.actPowerWheelData:getHaveCostNumberById(b)+1 while c>0 do f=g.databaseManager.actWheelRankConfigReader:getCostByTimes(b,i)h=h+f[3]c=c-1 i=i+1 end local j={}j[1]=f[1]j[2]=f[2]j[3]=h return false,j end
function checkCanGetLottery(a,b,c,d,e)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER_WHEEL)then g.alertSuspend:showAlert(lang"activity_2")return end local f,h=a:getCostByIdAndNumber(b,c)if f then return true,f,h else local i=g.mainData.userdata.vip local j,k=g.databaseManager.actWheelRankConfigReader:getCanLotteryNumByRank(b,i)if j then local l=g.mainData.actPowerWheelData:getHaveCostNumberById(b)+1 if l>k then g.alertSuspend:showAlert(lang"translate_1225")return else l=l+c-1 if l>k then g.alertSuspend:showAlert(lang"translate_1226"..c..lang"translate_440")return end end end if h[1]==g.priceTypeConst.ITEM then local m=h[2]local n=g.mainData.bagData:getNumByTempId(m)if h[3]>n then a:openSureBuyItemPanel(h,d,e)return end else if not g.spendManager:checkIsEnoughByInfo(h[1],h[3],true)then return end end end return true,f,h end
function sendGetSingalLotteryById(a,b,c)local d=function()if c then c()end local d,e=a:getCostByIdAndNumber(b,1)g.network:sendMsg(g.netConst.CS_ACTPOWERWHEEL_SIGNAL_WHEEL,function(c,e)a:onSuccessGetSingalLottery(c,b,d)end,{b},true)end if a:checkCanGetLottery(b,1,d)then d()return true end end
function sendGetMultiLotteryById(a,b,c)local d=g.databaseManager.actWheelRankConfigReader:getMultiNumById(b)local e=function()local e,f=a:getCostByIdAndNumber(b,d)g.network:sendMsg(g.netConst.CS_ACTPOWERWHEEL_MULTI_WHEEL,function(c,d)a:onSuccessGetMultiLottery(c,b,e)end,{b},true)if c then c()end end if a:checkCanGetLottery(b,d,e)then e()return true end end
function openBuyItemPanel(a,b,c)local d=g.databaseManager.actWheelRankConfigReader:getGoldCostBuyItem()if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d,true)then local e=function(b)local e=b.id local f=b.num local g=d*f a:sendBuyItem(e,f,g,c)end local f=g.mainData.bagData:getNumByTempId(b)local h={}h[1]=g.priceTypeConst.ITEM h[2]=b h[3]=f g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=b,rewardData=h,canBuyNum=-1,priceType=g.priceTypeConst.GOLD,priceNum=d,sureCb=e,notLimit=true})end end
function checkCanGetBoxByIndex(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER_WHEEL)then g.alertSuspend:showAlert(lang"activity_2")return end local c=a:getBoxInfo()if c and c[b]then return end local d=g.databaseManager.actWheelRankConfigReader:getAllIntergral()local e=d[b]local f=a:getTodayIntegral()if f>=e then return true end end
function leaveRoom(a,b)g.network:sendMsg(g.netConst.CS_ACTPOWERWHEEL_LEAVE,function(a,c)if b then b()end end,{})end
if not _patchedDeepAudit3V1_scripts_game_modules_actPowerWheel_ActPowerWheelProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_actPowerWheel_ActPowerWheelProxy_lua=true function onSuccessGetSingalLottery(a,b,c,d)if type(b)~="table"or b.id==nil then sendNotification(g.noteConst.NOTE_ACTPOWERWHEEL_SUCCESS_LOTTERY,{id=c,err=true})return end local e=b.gold g.mainData.actPowerWheelData:onSuccessLottery(c,1,d,e)sendNotification(g.noteConst.NOTE_ACTPOWERWHEEL_SUCCESS_LOTTERY,{id=c,lottery_id=b.id+1,reward=b.reward})end function onSuccessGetMultiLottery(a,b,c,d)if type(b)~="table"or b.id==nil then sendNotification(g.noteConst.NOTE_ACTPOWERWHEEL_SUCCESS_LOTTERY,{id=c,err=true})return end local e=b.gold local f=g.databaseManager.actWheelRankConfigReader:getMultiNumById(c)g.mainData.actPowerWheelData:onSuccessLottery(c,f,d,e)sendNotification(g.noteConst.NOTE_ACTPOWERWHEEL_SUCCESS_LOTTERY,{id=c,lottery_id=b.id+1,reward=b.reward})end function openSureBuyItemPanel(a,b,c,d)local e=b[2]local f=g.mainData.bagData:getNumByTempId(e)local h=b[3]local i=g.databaseManager.actWheelRankConfigReader:getGoldCostBuyItem()local j=math.max(1,h-f)local k=j*i local l=function()if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then g.network:sendMsg(g.netConst.CS_ACTPOWERWHEEL_BUY_ITEM,function(a)if a=="err"or a=="fail"or a==false then return end g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,k}if c then c(d)end end,{j})end end local m=function(a)g.mainData.actPowerWheelData:setShowBuyFlag(a)end if g.mainData.actPowerWheelData:getShowBuyFlag()then l()else g.moduleManager.open(g.panelNameConst.spendGoldPanel,{cancelCb=nil,sureCb=l,tip1=string.format(lang"translate_1227",k,j),tip2="",spendNum=0,title=lang"prompt",cancelBtnText=lang"cancel",sureBtnText=lang"ok",alertType=1,selecteCb=m})end end function sendBuyItem(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_ACTPOWERWHEEL_BUY_ITEM,function(a)if a=="err"or a=="fail"or a==false then return end g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,d}local f={g.priceTypeConst.ITEM,b,c}g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{f})if e then e()end end,{c})end function sendGetBoxReward(a,b,c,d)if a:checkCanGetBoxByIndex(b)then g.network:sendMsg(g.netConst.CS_ACTPOWERWHEEL_GET_BOX,function(a)if a=="err"or a=="fail"or a==false then return end g.mainData.actPowerWheelData:onGetBoxReward(b)if d then d()end end,{b-1,c-1},true)end end end end)
_R("game/modules/actPowerWheel/component/ActPowerWheelBoxPanel",function(...) module(...,_SU"BasePanel",_PS)
ActPowerWheelProxy=_RM"actPowerWheel.ActPowerWheelProxy"
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_type=nil
_B(_M,"dispose",4036)
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActPowerWheelProxy:ins()
a._box_index=c["boxIndex"]
a._call_back=c["cb"]
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_box_reward"))
a._btn_reward=a._panel:getUIByName("Button_confirm")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100)
local c=g.databaseManager.actWheelRankConfigReader:getBoxRewardTypeByNum(a._box_index)
local d=g.databaseManager.actWheelRankConfigReader:getBoxRewardByNum(a._box_index)
if#d>4 then
a._list_adapter:resetData(d)
else
a:_setItemContainerData(d,c)
a._list_adapter:resetData({})
end
a.reward_type=c
a.reward_data=d
local e=g.databaseManager.actWheelRankConfigReader:getAllIntergral()
local f=e[a._box_index]
local h=a._proxy:getTodayIntegral()
local i=a._panel:getUIByName("Label_information")
local j=a._panel:getUIByName("Label_num")
local k=a._panel:getUIByName("Label_information2")
i:setText(lang("armRecuit_2"))
j:setText(tostring(f))
k:setText(lang("armRecuit_3"))
i:setAnchorPoint(ccp(1,0.5))
j:setAnchorPoint(ccp(0.5,0.5))
k:setAnchorPoint(ccp(0,0.5))
local l=a._proxy:checkCanGetBoxByIndex(a._box_index)
if h>=f then
if l then
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0)
j:setColor(ccc3(0,255,0))
else
a._btn_reward:setTitleText(lang("have_get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
j:setColor(ccc3(0,255,0))
end
else
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
j:setColor(ccc3(255,0,0))
end
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local m,n=j:getPosition()
local o=j:getContentSize()
i:setPosition(ccp(m-o.width*0.5,n))
k:setPosition(ccp(m+o.width*0.5,n))
end
_B(_M,"_initItemContainer",2289)
function _setItemContainerData(a,b,c)
if not b then return end
local d=100
local e=27
if c==2 then
e=35
end
a._itemContainer:removeAllChildrenWithCleanup(true)
local f=0
local g=#b
for h,i in ipairs(b)do
h=h-1
local j=DropItemCell:new()
j:setData(i)
a._itemContainer:addChild(j)
local k=(d+e)*h
local l=0
j:setPosition(ccp(k,l))
if c==2 and h<g-1 then
local m=Label:create()
m:setFontSize(20)
m:setColor(ccc3(255,200,95))
m:setAnchorPoint(CCPoint(0,0.5))
m:setPosition(ccp(k+d+10,50))
m:setText(lang("translate_666"))
a._itemContainer:addChild(m,1)
end
if k>f then f=k end
end
f=f+d
local n=a._itemContainer:getParent():getContentSize()
local o=(n.width-f)*0.5
a._itemContainer:setPositionX(o)
end
function getReward(a)
local b=function(b)
local c=0
if b then
local d=b.data
c=d.index
end
a._proxy:sendGetBoxReward(a._box_index,c,function()
local b={}
if a.reward_type==2 then
b={a.reward_data[c]}
else
b=a.reward_data
end
g.rewardManager:addRewardsByFixTb(b,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
local d=a._call_back
a:close()
if d then
d()
end
end)
end
if a.reward_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward_data,sureCb=function(a)
b({data=a})
end})
else
b()
end
end
_B(_M,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.actPowerWheelBoxPanel end end)
_R("game/modules/actPowerWheel/component/ActPowerWheelRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_power_wheel_logCell")
a:addChild(a._panel)
a._size=a._panel:getSize()
a:setSize(a._size)
end
_B(_M,"setData",3008)
function updateLayout(a)
if not a._data then
return
end
if a._lb_rich_des then
a._lb_rich_des:removeFromParentAndCleanup(true)
end
a._lb_rich_des=nil
local b=a._data["uname"]
local c=string.format(".s%s",a._data.serverId%10000)
b=b..c
local d=a._data["utid"]or 1
local e=g.databaseManager.heroReader:getInfoById(d)
local f=ccc3(g.qualityColourConst.getColourByQualityId(e["init_quality"]))
local h=""
local i=ccc3(0xFF,0xC8,0x5C)
local j=ccc3(0xFF,0xEA,0x37)
local k=a._data["reward"]
if k[1]==g.priceTypeConst.ITEM then
local l=k[2]
local m=g.itemFactory:getRecord(l)
local n=m["quality"]or 0
j=ccc3(g.qualityColourConst.getColourByQualityId(n))
h="["..m["name"].."x"..k[3].."]"
else
local o=g.priceIconFactory:getPriceQualityByTypeAndID(k[1],0)or 1
j=ccc3(g.qualityColourConst.getColourByQualityId(o))
local p=g.priceIconFactory:getPriceNameByTypeAndID(k[1],k[2])
h="["..p.."x"..k[3].."]"
end
local q=20
local r={{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=b,["color"]=f,
["fontSize"]=q,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang("translate_263"),["color"]=i,
["fontSize"]=q,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=h,["color"]=j,
["fontSize"]=q,["isStroke"]=true},}
a._lb_rich_des=g.richTextUtil:createRichTextFromTable(r)
a._panel:addChild(a._lb_rich_des)
a._lb_rich_des:setAnchorPoint(CCPoint(0,0.5))
a._lb_rich_des:ignoreContentAdaptWithSize(false)
a._lb_rich_des:setSize(CCSize(a._size.width,a._size.height))
a._lb_rich_des:setPosition(ccp(0,a._size.height*0.5))
end end)
_R("game/modules/actPowerWheel/component/ActPowerWheelRewardIcon",function(...) module(...,_SU"BaseUI",_PS)
ActPowerWheelProxy=_RM"actPowerWheel.ActPowerWheelProxy"
UIEffectUtil=_RU"UIEffectUtil"
_id=nil
function dispose(a)
a._id=nil
a:removeSelectEffect()
super.dispose(a)
end
_B(_M,"ctor",1532)
function setId(a,b,c)
a._id=b
a._type_size=c or g.priceTypeConst.TYPE_4
local d,e=g.priceTypeConst.getIconWidthByType(c)
a._size=CCSize(d,e)
a:setSize(a._size)
a:setItemInfo(b)
end
function setItemInfo(a)
if a._lb_num then
a._lb_num:removeFromParentAndCleanup(true)
end
a._lb_num=nil
if a._icon then
a._icon:removeFromParentAndCleanup(true)
end
a._icon=nil
local b=g.databaseManager.actWheelRankReader:getRowById(a._id)
local c=b["rewards"]
local d=b["rewards_num"]
local e=c[1]
if e[1]==g.priceTypeConst.GOLD then
a._icon=g.priceIconFactory:createIconByTable(e,a._type_size,false,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
else
a._icon=g.priceIconFactory:createIconByTable(e,a._type_size,false)
if#c>1 then
a._icon=g.priceIconFactory:createIconByTable(e,a._type_size,false)
a._icon:setTouchEnabled(true)
a._icon:addTouchEventListener(function(a,b)
if b==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.findBackOkPanel,{type=3,num=0,info=c})
end
end)
else
a._icon=g.priceIconFactory:createIconByTable(e,a._type_size,false,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
end
local f=""
if d[1][1]==d[1][2]then
f=d[1][1]
else
f=d[1][1].."~"..d[1][2]
end
a._lb_num=Label:create()
a._lb_num:setFontSize(20)
a._lb_num:setColor(ccc3(0xff,0xff,0xff))
a._lb_num:setAnchorPoint(CCPoint(1,0))
a._lb_num:setPosition(ccp(a._size.width-20,5))
a._lb_num:setText(f)
g.util.addLabelStroke(a._lb_num)
a:addChild(a._lb_num,1)
end
a:addChild(a._icon,0)
end
function addSelectEffect(a)
a:removeSelectEffect()
local b=ccp(a._size.width*0.5-10,a._size.height*0.5-10)
a._select_armature=UIEffectUtil:playArmature("UI_baguaTX_waifaguang",nil,b,1,a._icon)
end
function removeSelectEffect(a)
if a._select_armature then
a._select_armature:removeFromParentAndCleanup(true)
end
a._select_armature=nil
end
_B(_M,"setGray",3852)
function showLevel(a,b)a._lb_level:setVisible(b)end
_B(_M,"createInstance",199) end)
_R("game/modules/actPowerWheel/component/ActPowerWheelUI1",function(...) module(...,_SU"BaseUI",_PS)ActPowerWheelRewardIcon=_RM"actPowerWheel.component.ActPowerWheelRewardIcon"ActPowerWheelProxy=_RM"actPowerWheel.ActPowerWheelProxy"TemplateItem=_RS"item.TemplateItem"UIEffectUtil=require"ui.UIEffectUtil"_id=nil _reward_icons=nil _lottery_id=nil
function dispose(a)a:removeNoter()a:removeRewardIcons()a._id=nil a._lottery_id=nil a._current_id=nil super.dispose(a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_ACTPOWERWHEEL_SUCCESS_LOTTERY,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_ACTPOWERWHEEL_SUCCESS_LOTTERY,a.receiveSuccessNoter,a)end
function removeRewardIcons(a)if not a._reward_icons then return end for b,c in pairs(a._reward_icons)do c:dispose()c:removeFromParentAndCleanup(true)end a._reward_icons=nil end
function ctor(a,b)super.ctor(a,b)a._proxy=ActPowerWheelProxy:ins()a:initLayout()a:addNoter()a:initCurrentId()end
function getJsonName(a)return"UI_activity_power_wheel_shenji"end
function getBoxNum(a)return 8 end
function initCurrentId(a)a._current_id=1 end
function initLayout(a)a._panel=g.baseJsonUI:new(a:getJsonName())a:addChild(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_chi_gold=a._panel:getUIByName"Label_gold"a._lb_free=a._panel:getUIByName"Label_free"a._lb_cost_1=a._panel:getUIByName"Label_cost1"a._img_cost_1=a._panel:getUIByName"Image_item1"a._lb_cost_2=a._panel:getUIByName"Label_cost2"a._img_cost_2=a._panel:getUIByName"Image_item2"a._lb_gold_des=a._panel:getUIByName"Label_jiangchi"g.util.addLabelStroke(a._lb_chi_gold)g.util.addLabelStroke(a._lb_free)g.util.addLabelStroke(a._lb_cost_1)g.util.addLabelStroke(a._lb_cost_2)g.util.addLabelStroke(a._lb_gold_des)a._btn_one=a._panel:getUIByName"Button_one"a._btn_ten=a._panel:getUIByName"Button_ten"a._gold_wheel_array={1,9}a._img_zhen=a._panel:getUIByName"Image_zhizhen"a:initButtonEffect()a._one_btn=a._panel:getUIByName"Panel_button1"a._ten_btn=a._panel:getUIByName"Panel_button2"end
_B(_M,"initButtonEffect",2)
function setData(a,b)a._id=b a._lottery_id=nil a:initRewardIcon()a:updateLayout()end
function updateLayout(a)a:updateRewardGold()a:updateCost()end
function initRewardIcon(a)if not a._id then return end a:removeRewardIcons()a._reward_icons={}local b=g.databaseManager.actWheelRankReader:getDataByType(a._id)local c=a:getBoxNum()for d=1,c do local e=b[d]if e then local f=a._panel:getUIByName("Panel_icon"..d)local h=ActPowerWheelRewardIcon:new()h:setId(e)f:addChild(h)table.insert(a._reward_icons,h)end end local i=a._gold_wheel_array[a._id]local j=g.databaseManager.actWheelRankReader:getRowById(i)local k=j.rewards_num local l=lang"translate_1229"l=l..k[1][1]/100 .."%".."~"..k[1][2]/100 .."%"a._lb_gold_des:ignoreContentAdaptWithSize(false)a._lb_gold_des:setText(l)end
function updateRewardGold(a)if not a._id then return end local b=g.databaseManager.actWheelRankConfigReader:getBaseGoldById(a._id)local c=a._proxy:getHaveGoldById(a._id)a._lb_chi_gold:setText(b.."+"..c)local d=a._lb_chi_gold:getSize()local e=a._panel:getUIByName"Image_gold"e:setPositionX(a._lb_chi_gold:getPositionX()+d.width+5)end
function updateCost(a)local b,c=a._proxy:getCostByIdAndNumber(a._id,1)if b then local d=a._proxy:getFreeTimesById(a._id)local e=a._proxy:getMaxFreeTimsById(a._id)a._lb_free:setText(lang"ui_1871"..d.."/"..e)a._img_cost_1:setVisible(false)else a._lb_free:setText" "a._img_cost_1:setVisible(true)local f=c[2]local h=TemplateItem:new(f)local i=h:getDBTable()local j=h.small_pic a._img_cost_1:loadTexture(j)a._img_cost_1:setScale(.4)a._lb_cost_1:setScale(1/.4)a._lb_cost_1:setText(c[3])local k=a._img_cost_1:getSize()a._lb_cost_1:setPositionX(k.width*.5+10)end local l=g.databaseManager.actWheelRankConfigReader:getMultiNumById(a._id)local m,n=a._proxy:getCostByIdAndNumber(a._id,l)local o=n[2]local p=TemplateItem:new(o)local q=p:getDBTable()local r=p.small_pic a._img_cost_2:loadTexture(r)a._img_cost_2:setScale(.4)a._lb_cost_2:setScale(1/.4)a._lb_cost_2:setText(n[3])local s=a._img_cost_2:getSize()a._lb_cost_2:setPositionX(s.width*.5+10)end
function setAllBtnEnabled(a,b)a._one_btn:setTouchEnabled(b)a._ten_btn:setTouchEnabled(b)end
function startScroll(a,b,c)a._current_id=b a._is_scrolling=false a._img_zhen:stopAllActions()local d=a:getBoxNum()a._img_zhen:setRotation(((b-1)%d)*(360/d))local e=a._reward_icons[b]if e then e:addSelectEffect()end if c then c()end end
function createScrollAction(a,b,c,d)local e=a:getBoxNum()local f=360/e local g=(c-a._current_id+e)%e local h=360+180+g*f local i=CCArray:create()i:addObject(CCEaseIn:create(CCRotateBy:create(d,360),2))i:addObject(CCRotateBy:create(d/2,h))i:addObject(CCEaseBackOut:create(CCRotateBy:create(d,180)))i:addObject(CCCallFunc:create(b))return CCSequence:create(i)end
function oneHandler(a)a._proxy:sendGetSingalLotteryById(a._id,function()a:setAllBtnEnabled(false)if a._current_id and a._reward_icons[a._current_id]then icon=a._reward_icons[a._current_id]icon:removeSelectEffect()end end)end
function tenHandler(a)a._proxy:sendGetMultiLotteryById(a._id,function()a:setAllBtnEnabled(false)if a._current_id and a._reward_icons[a._current_id]then icon=a._reward_icons[a._current_id]icon:removeSelectEffect()end end)end
function createEventTable(a)local b={}b.Panel_button1=function()a:oneHandler()end b.Panel_button2=function()a:tenHandler()end return b end
function createTabSound(a)local b={}b.Panel_button1=523 b.Panel_button2=523 return b end
_B(_M,"createInstance",239)
if not _patchedDeepAudit3V1_scripts_game_modules_actPowerWheel_component_ActPowerWheelUI1_lua then _patchedDeepAudit3V1_scripts_game_modules_actPowerWheel_component_ActPowerWheelUI1_lua=true function receiveSuccessNoter(a,b)local c=b and b.data if c and c.id==a._id then if c.err then a:setAllBtnEnabled(true)return end a._lottery_id=c.lottery_id local d=c.reward a:startScroll(a._lottery_id,function()if type(d)=="table"then g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)end a:updateLayout()a:setAllBtnEnabled(true)end)end end end end)
_R("game/modules/actPowerWheel/component/ActPowerWheelUI2",function(...) module(...,_SM"actPowerWheel.component.ActPowerWheelUI1",_PS)
_B(_M,"dispose",224)
function getJsonName(a)return"UI_activity_power_wheel_qiankun"end
function getBoxNum(a)return 8 end end)
_R("game/modules/actPowerWheel/rank/ActPowerWheelRankCell",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
_B(_M,"dispose",976)
function clearData(a)
if a.note_headIcon and hasNotification(a.note_headIcon,a)then
removeNotification(a.note_headIcon,a)
end
a.note_headIcon=nil
a:removeHeadImage()
end
_B(_M,"removeHeadImage",4984)
function getContentPanel(a)return g.baseJsonUI:new("UI_activity_power_wheel_rankCell")end
function ctor(a)
super.ctor(a)
a._head_icon=a.contentPanel:getUIByName("Image_iconBg")
a._lb_name=a.contentPanel:getUIByName("Label_name")
a._lb_fight=a.contentPanel:getUIByName("Label_fightNum")
a._lb_jifen=a.contentPanel:getUIByName("Label_jifen")
a._panel_info=a.contentPanel:getUIByName("Panel_information")
a._lb_none=a.contentPanel:getUIByName("Label_none")
a.contentPanel:addEvent(a:createEventTable())
a.contentPanel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_fight)
g.util.addLabelStroke(a._lb_jifen)
g.util.addLabelStroke(a._lb_none)
end
function getContentPanel(a)return g.baseJsonUI:new("UI_activity_power_wheel_rankCell")end
function refreshContent(a)
a:clearData()
local b=a.data["data"]
if b then
a._panel_info:setVisible(true)
a._lb_none:setVisible(false)
a.note_headIcon=string.format("%s_%s","note_actpowerwhell_rank_head",a.contentIndex)
if hasNotification(a.note_headIcon,a)==false then
regNotification(a.note_headIcon,a.headLoaded,a)
end
local c=ccc3(0x1d,0xd7,0xfd)
a._lb_name:setColor(c)
local d=b.quality
if d==0 then
d=1
end
local e=string.format(".s%s",b.server_id%10000)
local f=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setText(b["uname"]..e)
a._lb_name:setColor(f)
a._lb_fight:setText(b["fight_force"])
local h=b["integral_total"]
a._lb_jifen:setText(lang("ui_1316")..h)
a:setHeadImage()
else
a._panel_info:setVisible(false)
a._lb_none:setVisible(true)
end
end
function setHeadImage(a)
local b=a.data["data"]
local c=b.quality
local d=b.dressid
a:removeHeadImage()
a.headImage=g.userHeadManager:getUserHead(b.pid,nil,100,100,b.utid,a.note_headIcon,c,d)
a:addHeadImage()
local e=b.avatar or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,e,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(e,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._head_icon:addChild(a._head_frame)
end
function headLoaded(a,b)
a:removeHeadImage()
a.headImage=b.data
a:addHeadImage()
end
_B(_M,"addHeadImage",3790,"createTabSound",533,"createEventTable",533) end)
_R("game/modules/actPowerWheel/rank/ActPowerWheelRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ActPowerWheelRankProxy=_RM"actPowerWheel.rank.ActPowerWheelRankProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActPowerWheelRankRewardCell=_RM"actPowerWheel.rank.ActPowerWheelRankRewardCell"
ActPowerWheelRankCell=_RM"actPowerWheel.rank.ActPowerWheelRankCell"
TabButtonList=_RU"TabButtonList"
_cur_type=nil
function dispose(a)
a:removeNoter()
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_ACTPOWERWHEEL_UPDATE_RANK,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTPOWERWHEEL_UPDATE_RANK,a.receiveRankData,a)
end
function ctor(a)
a._proxy=ActPowerWheelRankProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
a._cur_type=1
a:updateList()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_power_wheel_rankList")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._list_adapter=nil
local b=a._panel:getUIByName("Label_myRank")
local c=a._panel:getUIByName("Label_goalRank")
local d=a._panel:getUIByName("Label_myScore")
a._lb_my_rank=a._panel:getUIByName("Label_rankNum")
a._lb_target_rank=a._panel:getUIByName("Label_goalRankNum")
a._lb_integral=a._panel:getUIByName("Label_scoreNum")
a._lb_integral:setText(a._proxy:getIntegral())
g.util.addLabelStroke(b)
g.util.addLabelStroke(c)
g.util.addLabelStroke(d)
g.util.addLabelStroke(a._lb_my_rank)
g.util.addLabelStroke(a._lb_target_rank)
g.util.addLabelStroke(a._lb_integral)
local e=a._panel:getUIByName("Button_rank1")
local f=a._panel:getUIByName("Button_rank2")
local h=a._panel:getUIByName("Button_reward1")
local i=a._panel:getUIByName("Button_reward2")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local j={e,f,h,i}
local k={}
k[e]=function()a:btnHandler(1)end
k[f]=function()a:btnHandler(2)end
k[h]=function()a:btnHandler(3)end
k[i]=function()a:btnHandler(4)end
a.tabButtons:setBtnList(j)
a.tabButtons:setButtons(k)
a.tabButtons:setDefaultSelect(j[1])
a.tabButtons:setAllDefaultSound()
end
function updateList(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._lb_my_rank:setText(" ")
a._lb_my_rank:setText(" ")
local b=a._proxy:getShowRankDataByType(a._cur_type)
if not b then
return
end
local c=a._panel:getUIByName("ListView_cell")
a._list_adapter=ListViewWithBaseCellAdapter:new()
if a._cur_type==1 or a._cur_type==2 then
a._list_adapter:regUI(c,ActPowerWheelRankCell,140,5)
else
a._list_adapter:regUI(c,ActPowerWheelRankRewardCell,170,5)
end
a._list_adapter:resetData(b)
local d=a._proxy:getRankByType(a._cur_type)
if d>0 then
a._lb_my_rank:setText(d)
else
a._lb_my_rank:setText(lang("armRecuit_9"))
end
if d==1 then
a._lb_target_rank:setVisible(false)
else
a._lb_target_rank:setVisible(true)
local e=a._proxy:getTargeRankByType(a._cur_type)or""
a._lb_target_rank:setText(e)
end
end
function btnHandler(a,b)a._cur_type=b a:updateList()end
function receiveRankData(a,b)
local c=b["data"]
if c.type==a._cur_type then
a:updateList()
end
end
_B(_M,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.actPowerWheelRankPanel end end)
_R("game/modules/actPowerWheel/rank/ActPowerWheelRankProxy",function(...) module(...,_SC"BaseProxy",_PS)
_normal_rank=nil
_rich_rank=nil
_rank_data=nil
_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",677)
function _moduleRequestMethodName(a)return g.netConst.CS_ACTPOWERWHEEL_GET_RANK end
_B(_M,"_moduleRequestArgs",37)
function parseData(a,b)
a._rank_data={}
a._normal_rank=b["myRank_normal"]or 0
a._rich_rank=b["myRank_rich"]or 0
if b["rank_normal"]then
local c={}
for d,e in pairs(b["rank_normal"])do
c[d]={}
c[d]["rank_num"]=d
c[d]["data"]=e
end
a._rank_data[g.activityConst.ACT_WHEEL_RANK_TYPE_1]=c
end
if b["rank_rich"]then
local f={}
local h=g.databaseManager.actWheelRankConfigReader:getRankNumberByType(2)
for i=1,h do
local j=b["rank_rich"][i]
f[i]={}
f[i]["rank_num"]=i
f[i]["data"]=j
end
a._rank_data[g.activityConst.ACT_WHEEL_RANK_TYPE_2]=f
end
end
_B(_M,"getIntegral",887)
function getShowRankDataByType(a,b)
if b==1 or b==2 then
local c=g.activityConst.ACT_WHEEL_RANK_TYPE_1
if b==2 then
c=g.activityConst.ACT_WHEEL_RANK_TYPE_2
end
if a._rank_data[c]then
return a._rank_data[c]
else
a:sendGetRankData(c)
end
elseif b==3 then
return g.databaseManager.actWheelRankRankReader:getRankDataById(g.activityConst.ACT_WHEEL_RANK_TYPE_1)
elseif b==4 then
return g.databaseManager.actWheelRankRankReader:getRankDataById(g.activityConst.ACT_WHEEL_RANK_TYPE_2)
end
end
_B(_M,"sendGetRankData",36)
function getRankByType(a,b)
if b==2 or b==4 then
return a._rich_rank
else
return a._normal_rank
end
end
function getTargeRankByType(a,b)
local c=a:getRankByType(b)
c=c or 0
local d=0
local e=g.activityConst.ACT_WHEEL_RANK_TYPE_1
if b==2 or b==4 then
e=g.activityConst.ACT_WHEEL_RANK_TYPE_2
end
local f=g.databaseManager.actWheelRankRankReader:getRankDataById(e)
local h=0
local i=0
for j,k in pairs(f)do
local l=k["rank"]
local m=l[1]
local n=l[2]
if c>=m and c<=n then
if h>0 then
d=h
end
end
h=n
i=math.max(i,h)
end
if d<=0 then
d=i
end
return d
end end)
_R("game/modules/actPowerWheel/rank/ActPowerWheelRankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_power_wheel_rewardCell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_rank=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_rank)
a._list_view=a._panel:getUIByName("ListView_rewards")
end
_B(_M,"setData",3008,"updateLayout",7795,"createTabEvent",533,"createTabSound",533) end)
