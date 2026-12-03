local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm
_R("game/modules/onlineReward/OnlineFestivalPanel",function(...) module(...,_SM"onlineReward.OnlineRewardPanel",_PS)
OnlineFestivalProxy=_RM"onlineReward.OnlineFestivalProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=OnlineFestivalProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function setRewardItem(a,b)
a.rewardId=a.proxy:getNextRewardId()
local c=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE)
a.reward=c:getRowById(a.rewardId)["reward"]
super.setRewardItem(a)
a:setBtnState()
end
function getReward(a)
if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE)==false then
g.tipsManager:showAlertSuspend(lang("newYear_5"))
return
end
local b=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
a:setBtnState()
a:close()
end
a.proxy:receiveOnlineFestival(a.rewardId,b)
end
function timeChange(a,b)
if g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2==b.data["btnName"]then
a:_refreshTimeChange(b.data["num"])
end
end
function getName(a)return g.panelNameConst.onlineFestivalPanel end end)
_R("game/modules/onlineReward/OnlineFestivalProxy",function()return function(...) module(...,_SM"onlineReward.OnlineRewardProxy",_PS)_ins=nil
_B(_M,"ins",951)
function toString()return"OnlineFestivalProxy"end
_B(_M,"ctor",223)
function setDbData(a)if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE)==false then return end a.db=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE)a.onlineFestivalData=g.mainData.activityData:getOnlineFestivalData()if not a.db or next(a.db)==nil then return end if not a.onlineFestivalData or next(a.onlineFestivalData)==nil then return end local b=a:getTimeLessSec()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,isShow=(b and b<=0),isAct=true})end
function getInfoOnlineFestival(a,b)local c=a:getTimeLessSec()if c and c>0 then a:startTimer(c)end if b then b(a.onlineFestivalData,c)end end
function onGetInfoOnlineFestival(a,b,c,d)a.onlineFestivalData=b end
function receiveOnlineFestival(a,b,c)local d=function(d,e)a:onReceiveOnlineFestival(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ONLINE_FESTIVAL_REVEIVE,d,{b},true)end
function onReceiveOnlineFestival(a,b,c,d,e)a.onlineFestivalData.online_time=0 a.onlineFestivalData.received[d]=d local f=a:getTimeLessSec()local h=true if f then a:startTimer(f)h=false else sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)end sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,state=false})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,isShow=false,isAct=true})if e then e(h)end end
function getTimeLessSec(a)if not a.db or next(a.db)==nil then return nil end if not a.onlineFestivalData or next(a.onlineFestivalData)==nil then return nil end local b=a.db:getAllIds()for c,d in ipairs(b)do if a.onlineFestivalData.received[c]~=d then local e=a.db:getRowById(d)return e.online_seconds-a.onlineFestivalData.online_time end end return nil end
function getNextRewardId(a)local b=0 local c=a.db:getAllIds()for d,e in ipairs(c)do if a.onlineFestivalData.received[d]~=e then return e end b=e end return b end
function _onTimer(a)a.onlineFestivalData.online_time=a.onlineFestivalData.online_time+1 super._onTimer(a)sendNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,num=a.lessSec})end
function _onTimerComplete(a)a:clearTimer()sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,state=true})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,isShow=true,isAct=true})end
if not _patchedDeepAudit3V1_scripts_game_modules_onlineReward_OnlineFestivalProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_onlineReward_OnlineFestivalProxy_lua=true pcall(function()local a,b=pcall(require,"game.modules.onlineReward.OnlineRewardProxy")if a and type(b)=="table"and not b._patchedAudit3Reconnect then b._patchedAudit3Reconnect=true function b.networkReconnect(a)if a.lessSec and a.lessSec>0 then a:startTimer(a.lessSec)end end end end)local b=onReceiveOnlineFestival function onReceiveOnlineFestival(a,c,d,e,f)if c=="err"or c=="fail"or c==false then return end return b(a,c,d,e,f)end end end end,true)
_R("game/modules/onlineReward/OnlineFestivalResetPanel",function(...) module(...,_SM"onlineReward.OnlineRewardPanel",_PS)
OnlineFestivalResetProxy=_RM"onlineReward.OnlineFestivalResetProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=OnlineFestivalResetProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function setRewardItem(a,b)
a.rewardId=a.proxy:getNextRewardId()
local c=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE_RESET)
a.reward=c:getRowById(a.rewardId)["reward"]
super.setRewardItem(a)
a:setBtnState()
end
function getReward(a)
if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE_RESET)==false then
g.tipsManager:showAlertSuspend(lang("newYear_5"))
return
end
local b=function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
a:close()
end
a.proxy:receiveOnlineFestivalReset(a.rewardId,b)
end
function timeChange(a,b)
if g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1==b.data["btnName"]then
a:_refreshTimeChange(b.data["num"])
end
end
function getName(a)return g.panelNameConst.onlineFestivalResetPanel end end)
_R("game/modules/onlineReward/OnlineFestivalResetProxy",function()return function(...) module(...,_SM"onlineReward.OnlineRewardProxy",_PS)_ins=nil
_B(_M,"ins",951)
function toString()return"OnlineFestivalResetProxy"end
function ctor(a)super.ctor(a)regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)end
function _fixedTimeRefreshData(a)if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE_RESET)==false then return end a.db=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE_RESET)a.onlineFestivalResetData=g.mainData.activityData:getOnLineFestivalResetData()if not a.db or next(a.db)==nil then return end if not a.onlineFestivalResetData or next(a.onlineFestivalResetData)==nil then return end a.onlineFestivalResetData={}a.onlineFestivalResetData.online_time=0 a.onlineFestivalResetData.received={}local b=a:getTimeLessSec()if b and b>0 then a:startTimer(b)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=(b and b<=0),isAct=true})end
function setDbData(a)if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE_RESET)==false then return end a.db=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE_RESET)a.onlineFestivalResetData=g.mainData.activityData:getOnLineFestivalResetData()if not a.db or next(a.db)==nil then return nil end if not a.onlineFestivalResetData or next(a.onlineFestivalResetData)==nil then return nil end local b=a:getTimeLessSec()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=(b and b<=0),isAct=true})end
function getInfoOnlineFestivalReset(a,b)local c=a:getTimeLessSec()if c and c>0 then a:startTimer(c)end if b then b(a.onlineFestivalResetData,c)end end
function onGetInfoOnlineFestivalReset(a,b,c,d)a.onlineFestivalResetData=b local e=a:getTimeLessSec()if e and e>0 then a:startTimer(e)end if d then d(b,e)end end
function receiveOnlineFestivalReset(a,b,c)local d=function(d,e)a:onReceiveOnlineFestivalReset(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ONLINE_FESTIVAL_RESET_REVEIVE,d,{b},true)end
function onReceiveOnlineFestivalReset(a,b,c,d,e)a.onlineFestivalResetData.online_time=0 a.onlineFestivalResetData.received[d]=d local f=a:getTimeLessSec()local h=true if f then a:startTimer(f)h=false else sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=false,isAct=true})sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,state=false})if e then e(h)end end
function getTimeLessSec(a)if not a.db or next(a.db)==nil then return nil end if not a.onlineFestivalResetData or next(a.onlineFestivalResetData)==nil then return nil end local b=a.db:getAllIds()for c,d in ipairs(b)do if a.onlineFestivalResetData.received[c]~=d then local e=a.db:getRowById(d)return e.online_seconds-a.onlineFestivalResetData.online_time end end return nil end
function getNextRewardId(a)local b=0 local c=a.db:getAllIds()for d,e in ipairs(c)do if a.onlineFestivalResetData.received[d]~=e then return e end b=e end return b end
function _onTimer(a)a.onlineFestivalResetData.online_time=a.onlineFestivalResetData.online_time+1 super._onTimer(a)sendNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,num=a.lessSec})end
function _onTimerComplete(a)a:clearTimer()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=true,isAct=true})sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,state=true})end
if not _patchedDeepAudit3V1_scripts_game_modules_onlineReward_OnlineFestivalResetProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_onlineReward_OnlineFestivalResetProxy_lua=true pcall(function()local a,b=pcall(require,"game.modules.onlineReward.OnlineRewardProxy")if a and type(b)=="table"and not b._patchedAudit3Reconnect then b._patchedAudit3Reconnect=true function b.networkReconnect(a)if a.lessSec and a.lessSec>0 then a:startTimer(a.lessSec)end end end end)local b=onReceiveOnlineFestivalReset function onReceiveOnlineFestivalReset(a,c,d,e,f)if c=="err"or c=="fail"or c==false then return end return b(a,c,d,e,f)end end end end,true)
_R("game/modules/onlineReward/OnlineOpenPanel",function(...) module(...,_SM"onlineReward.OnlineRewardPanel",_PS)
OnlineOpenProxy=_RM"onlineReward.OnlineOpenProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=OnlineOpenProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function setRewardItem(a,b)
a.rewardId=a.proxy:getNextRewardId()
local c=g.databaseManager.activityOpenOnlineReader:getRowById(a.rewardId)
a.reward=c["reward"]
super.setRewardItem(a)
a:setBtnState()
end
function timeChange(a,b)
if g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3==b.data["btnName"]then
a:_refreshTimeChange(b.data["num"])
end
end
function getReward(a)
if not a:checkOpenOnline()then
g.tipsManager:showAlertSuspend(lang("newYear_5"))
return
end
local b=function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
a:close()
end
a.proxy:receiveOnlineOpen(a.rewardId,b)
end
_B(_M,"checkOpenOnline",5934,"setBtnState",5699)
function getName(a)return g.panelNameConst.onlineOpenPanel end end)
_R("game/modules/onlineReward/OnlineOpenProxy",function()return function(...) module(...,_SM"onlineReward.OnlineRewardProxy",_PS)_ins=nil
_B(_M,"ins",951)
function toString()return"OnlineOpenProxy"end
function ctor(a)a.db=g.databaseManager.activityOpenOnlineReader a.isOk=false super.ctor(a)regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)end
function _fixedTimeRefreshData(a)a.onlineOpenResetData={}a.onlineOpenResetData.online_time=0 a.onlineOpenResetData.received={}local b=a:getTimeLessSec()if b and b>0 then a:startTimer(b)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=(b and b<=0),isAct=true})end
function getInfoOnlineOpen(a,b)if a.isOk then local c=a:getTimeLessSec()if c and c>0 then a:startTimer(c)end if b then b(a.onlineOpenResetData,c)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=(c and c<=0),isAct=true})return end local d=function(c,d)a:onGetInfoOnlineOpenl(c,d,b)end g.network:sendMsg(g.netConst.CS_ONLINE_OPEN_GETINFO,d,nil,true)end
function onGetInfoOnlineOpenl(a,b,c,d)a.isOk=true a.onlineOpenResetData=b local e=a:getTimeLessSec()if e and e>0 then a:startTimer(e)end if d then d(b,e)end end
function receiveOnlineOpen(a,b,c)local d=function(d,e)a:onReceiveOnlineOpen(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ONLINE_OPEN_REVEIVE,d,{b},true)end
function onReceiveOnlineOpen(a,b,c,d,e)a.onlineOpenResetData.online_time=0 a.onlineOpenResetData.received[d]=d local f=a:getTimeLessSec()local h=true if f then a:startTimer(f)h=false else sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)end sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,state=false})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=false,isAct=true})if e then e(h)end end
function getTimeLessSec(a)local b=a.db:getAllIds()for c,d in ipairs(b)do if a.onlineOpenResetData.received[c]~=d then local e=a.db:getRowById(d)return e.online_seconds-a.onlineOpenResetData.online_time end end return nil end
function getNextRewardId(a)local b=0 local c=a.db:getAllIds()for d,e in ipairs(c)do local f=a.onlineOpenResetData.received[d]if f~=e then return e end b=e end return b end
function _onTimer(a)a.onlineOpenResetData.online_time=a.onlineOpenResetData.online_time+1 super._onTimer(a)sendNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,num=a.lessSec})end
function _onTimerComplete(a)a:clearTimer()sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,state=true})sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=true,isAct=true})end
if not _patchedDeepAudit3V1_scripts_game_modules_onlineReward_OnlineOpenProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_onlineReward_OnlineOpenProxy_lua=true pcall(function()local a,b=pcall(require,"game.modules.onlineReward.OnlineRewardProxy")if a and type(b)=="table"and not b._patchedAudit3Reconnect then b._patchedAudit3Reconnect=true function b.networkReconnect(a)if a.lessSec and a.lessSec>0 then a:startTimer(a.lessSec)end end end end)local b=onGetInfoOnlineOpenl function onGetInfoOnlineOpenl(a,c,d,e)if type(c)~="table"then return end return b(a,c,d,e)end local c=onReceiveOnlineOpen function onReceiveOnlineOpen(a,b,d,e,f)if b=="err"or b=="fail"or b==false then return end return c(a,b,d,e,f)end end if not _patchedStuck99LiveSimV2_OnlineOpenProxy then _patchedStuck99LiveSimV2_OnlineOpenProxy=true local b=onGetInfoOnlineOpenl function onGetInfoOnlineOpenl(a,c,d,e)if type(c)~="table"then c={}end if type(c.received)~="table"then c.received={}end c.online_time=tonumber(c.online_time)or 0 return b(a,c,d,e)end local c=getTimeLessSec function getTimeLessSec(a)if type(a.onlineOpenResetData)~="table"then a.onlineOpenResetData={online_time=0,received={}}else if type(a.onlineOpenResetData.received)~="table"then a.onlineOpenResetData.received={}end a.onlineOpenResetData.online_time=tonumber(a.onlineOpenResetData.online_time)or 0 end return c(a)end end end end,true)
_R("game/modules/onlineReward/OnlineRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",944)
function init(a)
a:initPanel()
a:addNoter()
a:_refreshTimeChange(a.proxy.lessSec)
end
function initPanel(a)
a.items={}
a:initLayout()
a.itemLayer=a:createLayer()
a:addWidget(a.itemLayer)
a:setOutSideClose(true)
a:setRewardItem()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_onlineReward")
a:addWidget(a.panel)
a.labelTimeshow=a.panel:getUIByName("Label_time_show")
a.button_receive=a.panel:getUIByName("Button_receive")
a.label_title_name=a.panel:getUIByName("Label_title_name")
a.label_prompt=a.panel:getUIByName("Label_prompt")
g.util.addLabelStroke(a.label_title_name,ccc3(0x2b,0x1a,0x08))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setRewardItem(a,b)
a:closeItems()
for c=1,#a.reward do
local d=g.priceIconFactory:createIconByTable(a.reward[c],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.itemLayer:addChild(d)
local e=(100*(c-1))
d:setPosition(ccp(e,0))
a.items[c]=d
end
a.itemLayer:setPosition(ccp(570-#a.reward*50,270))
end
_B(_M,"closeItems",4346)
function addNoter(a)
regNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,a.timeChange,a)
regNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,a.stateChange,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,a)
removeNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,a)
end
function _refreshTimeChange(a,b)
if b then
a.labelTimeshow:setText(g.timeUtil:getTimeString(b))
end
end
function createTabEvent(a)
local b={}
b["Button_receive"]=function(...)a:getReward()end
return b
end
_B(_M,"getReward",2,"createTabSound",1962)
function stateChange(a,b)a:setBtnState()end
_B(_M,"setBtnState",5699,"createLayer",1857)
function dispose(a)
a:removeNoter()
a:closeItems()
super.dispose(a)
end end)
_R("game/modules/onlineReward/OnlineRewardProxy",function(...) module(...,_SC"BaseProxy",_PS)
scheduler=CCDirector:sharedDirector():getScheduler()
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.timeId=-1
regNotification(g.noteConst.NETWORK_CLOSE,a.networkClose,a)
regNotification(g.noteConst.NETWORK_RECONNECT,a.networkReconnect,a)
end
_B(_M,"networkClose",142)
function networkReconnect(a)a:startTimer(a.lessSec)end
function startTimer(a,b)
a:clearTimer()
if b and b>0 then
b=math.floor(b)
a.lessSec=b
a._schedulerId=scheduler:scheduleScriptFunc(function(...)a:_onTimer()end,1,false)
end
end
function _onTimer(a)
a.lessSec=a.lessSec-1
if a.lessSec<0 then
a:clearTimer()
a:_onTimerComplete()
end
end
_B(_M,"_onTimerComplete",2)
function clearTimer(a)
if a._schedulerId then scheduler:unscheduleScriptEntry(a._schedulerId)end
a._schedulerId=nil
a._timerId=-1
end
_B(_M,"dispose",224,"essentialData",37) end)
