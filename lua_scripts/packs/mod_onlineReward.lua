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
_R("game/modules/onlineReward/OnlineFestivalProxy",function()return function(...)
module(...,seeall("game.modules.onlineReward.OnlineRewardProxy"),package.seeall)_ins=nil
function ins(self)_ins=_ins or self:new()return _ins end
function toString()return"OnlineFestivalProxy"end
function ctor(self)super.ctor(self)end
function setDbData(self)if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE)==false then return
end self.db=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE)self.onlineFestivalData=g.mainData.activityData:getOnlineFestivalData()
if not self.db or next(self.db)==nil then return end if type(self.onlineFestivalData)~="table"or next(self.onlineFestivalData)==nil then
return end self.onlineFestivalData["online_time"]=tonumber(self.onlineFestivalData["online_time"])or 0
self.onlineFestivalData["received"]=self:normalizeReceivedMap(self.onlineFestivalData["received"])local timer=self:getTimeLessSec()
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,isShow=(timer and timer<=0),isAct=true})
end function getInfoOnlineFestival(self,cbfun)local timer=self:getTimeLessSec()if timer and timer>0 then
self:startTimer(timer)end if cbfun then cbfun(self.onlineFestivalData,timer)end end
function onGetInfoOnlineFestival(self,ret,args,cbfun)self.onlineFestivalData=type(ret)=="table"and ret or{}
self.onlineFestivalData["online_time"]=tonumber(self.onlineFestivalData["online_time"])or 0 self.onlineFestivalData["received"]=self:normalizeReceivedMap(self.onlineFestivalData["received"])
local timer=self:getTimeLessSec()if timer and timer>0 then self:startTimer(timer)end if cbfun then cbfun(self.onlineFestivalData,timer)end
end function receiveOnlineFestival(self,id,cbfun)local callBackFun=function(ret,args)self:onReceiveOnlineFestival(ret,args,id,cbfun)end
g.network:sendMsg(g.netConst.CS_ONLINE_FESTIVAL_REVEIVE,callBackFun,{id})end
function onReceiveOnlineFestival(self,ret,args,id,cbfun)self.onlineFestivalData=type(self.onlineFestivalData)=="table"and self.onlineFestivalData or{}
self.onlineFestivalData["online_time"]=0 self:markIdReceived(self.onlineFestivalData,id)local timer=self:getTimeLessSec()
local isOver=true if timer then self:startTimer(timer)isOver=false else sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,state=false})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,isShow=false,isAct=true})
if cbfun then cbfun(isOver)end end
function getTimeLessSec(self)if not self.db or next(self.db)==nil then return nil end if type(self.onlineFestivalData)~="table"or next(self.onlineFestivalData)==nil then
return nil end local ids=self.db:getAllIds()for _,id in ipairs(ids)do if not self:isIdReceived(self.onlineFestivalData["received"],id)then
local data=self.db:getRowById(id)return data["online_seconds"]-(tonumber(self.onlineFestivalData["online_time"])or 0)
end end return nil end function getNextRewardId(self)local index=0 local ids=self.db:getAllIds()local received=self.onlineFestivalData and self.onlineFestivalData["received"]
for _,id in ipairs(ids)do if not self:isIdReceived(received,id)then return id end index=id end return index
end function _onTimer(self)if type(self.onlineFestivalData)~="table"then self.onlineFestivalData={}end
self.onlineFestivalData.online_time=(tonumber(self.onlineFestivalData.online_time)or 0)+1 super._onTimer(self)
sendNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,num=self.lessSec})
end function _onTimerComplete(self)self:clearTimer()sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,state=true})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_2,isShow=true,isAct=true})
end
end end,true)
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
_R("game/modules/onlineReward/OnlineFestivalResetProxy",function()return function(...)
module(...,seeall("game.modules.onlineReward.OnlineRewardProxy"),package.seeall)_ins=nil
function ins(self)_ins=_ins or self:new()return _ins end
function toString()return"OnlineFestivalResetProxy"end
function ctor(self)super.ctor(self)regNotification(g.noteConst.FIXED_TIME_REACH,self._fixedTimeRefreshData,self)
end function _fixedTimeRefreshData(self)if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE_RESET)==false then
return end self.db=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE_RESET)self.onlineFestivalResetData=g.mainData.activityData:getOnLineFestivalResetData()
if not self.db or next(self.db)==nil then return end if type(self.onlineFestivalResetData)~="table"or next(self.onlineFestivalResetData)==nil then
return end self.onlineFestivalResetData={}self.onlineFestivalResetData["online_time"]=0 self.onlineFestivalResetData["received"]={}
local timer=self:getTimeLessSec()if timer and timer>0 then self:startTimer(timer)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=(timer and timer<=0),isAct=true})
end function setDbData(self)if g.festivalManager:isOpen(g.festivalConst.FESTIVAL_ONLINE_RESET)==false then
return end self.db=g.festivalManager:getDb(g.festivalConst.FESTIVAL_ONLINE_RESET)self.onlineFestivalResetData=g.mainData.activityData:getOnLineFestivalResetData()
if not self.db or next(self.db)==nil then return nil end if type(self.onlineFestivalResetData)~="table"or next(self.onlineFestivalResetData)==nil then
return nil end self.onlineFestivalResetData["online_time"]=tonumber(self.onlineFestivalResetData["online_time"])or 0
self.onlineFestivalResetData["received"]=self:normalizeReceivedMap(self.onlineFestivalResetData["received"])
local timer=self:getTimeLessSec()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=(timer and timer<=0),isAct=true})
end function getInfoOnlineFestivalReset(self,cbfun)local timer=self:getTimeLessSec()if timer and timer>0 then
self:startTimer(timer)end if cbfun then cbfun(self.onlineFestivalResetData,timer)end end
function onGetInfoOnlineFestivalReset(self,ret,args,cbfun)self.onlineFestivalResetData=type(ret)=="table"and ret or{}
self.onlineFestivalResetData["online_time"]=tonumber(self.onlineFestivalResetData["online_time"])or 0
self.onlineFestivalResetData["received"]=self:normalizeReceivedMap(self.onlineFestivalResetData["received"])
local timer=self:getTimeLessSec()if timer and timer>0 then self:startTimer(timer)end if cbfun then cbfun(self.onlineFestivalResetData,timer)end
end function receiveOnlineFestivalReset(self,id,cbfun)local callBackFun=function(ret,args)self:onReceiveOnlineFestivalReset(ret,args,id,cbfun)end
g.network:sendMsg(g.netConst.CS_ONLINE_FESTIVAL_RESET_REVEIVE,callBackFun,{id})end
function onReceiveOnlineFestivalReset(self,ret,args,id,cbfun)self.onlineFestivalResetData=type(self.onlineFestivalResetData)=="table"and self.onlineFestivalResetData or{}
self.onlineFestivalResetData["online_time"]=0 self:markIdReceived(self.onlineFestivalResetData,id)local timer=self:getTimeLessSec()
local isOver=true if timer then self:startTimer(timer)isOver=false else sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=false,isAct=true})
sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,state=false})
if cbfun then cbfun(isOver)end end
function getTimeLessSec(self)if not self.db or next(self.db)==nil then return nil end if type(self.onlineFestivalResetData)~="table"or next(self.onlineFestivalResetData)==nil then
return nil end local ids=self.db:getAllIds()for _,id in ipairs(ids)do if not self:isIdReceived(self.onlineFestivalResetData["received"],id)then
local data=self.db:getRowById(id)return data["online_seconds"]-(tonumber(self.onlineFestivalResetData["online_time"])or 0)
end end return nil end function getNextRewardId(self)local index=0 local ids=self.db:getAllIds()local received=self.onlineFestivalResetData and self.onlineFestivalResetData["received"]
for _,id in ipairs(ids)do if not self:isIdReceived(received,id)then return id end index=id end return index
end function _onTimer(self)if type(self.onlineFestivalResetData)~="table"then self.onlineFestivalResetData={}
end self.onlineFestivalResetData.online_time=(tonumber(self.onlineFestivalResetData.online_time)or 0)+1
super._onTimer(self)sendNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,num=self.lessSec})
end function _onTimerComplete(self)self:clearTimer()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,isShow=true,isAct=true})
sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_1,state=true})
end
end end,true)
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
_R("game/modules/onlineReward/OnlineOpenProxy",function()return function(...)
module(...,seeall("game.modules.onlineReward.OnlineRewardProxy"),package.seeall)_ins=nil
function ins(self)_ins=_ins or self:new()return _ins end
function toString()return"OnlineOpenProxy"end
function ctor(self)self.db=g.databaseManager.activityOpenOnlineReader self.isOk=false super.ctor(self)
regNotification(g.noteConst.FIXED_TIME_REACH,self._fixedTimeRefreshData,self)end
function _fixedTimeRefreshData(self)self.onlineOpenResetData={}self.onlineOpenResetData["online_time"]=0
self.onlineOpenResetData["received"]={}local timer=self:getTimeLessSec()if timer and timer>0 then self:startTimer(timer)
end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=(timer and timer<=0),isAct=true})
end function getInfoOnlineOpen(self,cbfun)if self.isOk then local timer=self:getTimeLessSec()if timer and timer>0 then
self:startTimer(timer)end if cbfun then cbfun(self.onlineOpenResetData,timer)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=(timer and timer<=0),isAct=true})
return end local callBackFun=function(ret,args)self:onGetInfoOnlineOpenl(ret,args,cbfun)end g.network:sendMsg(g.netConst.CS_ONLINE_OPEN_GETINFO,callBackFun,nil,true)
end function onGetInfoOnlineOpenl(self,ret,args,cbfun)self.isOk=true self.onlineOpenResetData=type(ret)=="table"and ret or{}
self.onlineOpenResetData["online_time"]=tonumber(self.onlineOpenResetData["online_time"])or 0 self.onlineOpenResetData["received"]=self:normalizeReceivedMap(self.onlineOpenResetData["received"])
local timer=self:getTimeLessSec()if timer and timer>0 then self:startTimer(timer)end if cbfun then cbfun(self.onlineOpenResetData,timer)end
end function receiveOnlineOpen(self,id,cbfun)local callBackFun=function(ret,args)self:onReceiveOnlineOpen(ret,args,id,cbfun)end
g.network:sendMsg(g.netConst.CS_ONLINE_OPEN_REVEIVE,callBackFun,{id})end
function onReceiveOnlineOpen(self,ret,args,id,cbfun)self.onlineOpenResetData=self.onlineOpenResetData or{}
self.onlineOpenResetData["online_time"]=0 self:markIdReceived(self.onlineOpenResetData,id)local timer=self:getTimeLessSec()
local isOver=true if timer then self:startTimer(timer)isOver=false else sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,state=false})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=false,isAct=true})
if cbfun then cbfun(isOver)end end
function getTimeLessSec(self)if not self.db or next(self.db)==nil then return nil end if type(self.onlineOpenResetData)~="table"then
return nil end local ids=self.db:getAllIds()for _,id in ipairs(ids)do if not self:isIdReceived(self.onlineOpenResetData["received"],id)then
local data=self.db:getRowById(id)if type(data)=="table"and tonumber(data["online_seconds"])then return tonumber(data["online_seconds"])-(tonumber(self.onlineOpenResetData["online_time"])or 0)
end end end return nil end function getNextRewardId(self)local index=0 local ids=self.db:getAllIds()local received=self.onlineOpenResetData and self.onlineOpenResetData["received"]
for _,id in ipairs(ids)do if not self:isIdReceived(received,id)then return id end index=id end return index
end function _onTimer(self)if type(self.onlineOpenResetData)~="table"then self.onlineOpenResetData={}end
self.onlineOpenResetData.online_time=(tonumber(self.onlineOpenResetData.online_time)or 0)+1 super._onTimer(self)
sendNotification(g.noteConst.ONLINEREWARD_TIME_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,num=self.lessSec})
end function _onTimerComplete(self)self:clearTimer()sendNotification(g.noteConst.ONLINEREWARD_STATE_CHANGE,{btnName=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,state=true})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZAIXIANJIANGLI_3,isShow=true,isAct=true})
end
end end,true)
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
_R("game/modules/onlineReward/OnlineRewardProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)scheduler=CCDirector:sharedDirector():getScheduler()
_ins=nil function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)super.ctor(self)self.timeId=-1 regNotification(g.noteConst.NETWORK_CLOSE,self.networkClose,self)
regNotification(g.noteConst.NETWORK_RECONNECT,self.networkReconnect,self)end
function networkClose(self)self:clearTimer()end
function networkReconnect(self)if type(self.lessSec)=="number"then self:startTimer(self.lessSec)end end
function startTimer(self,sec)self:clearTimer()if sec and sec>0 then sec=math.floor(sec)self.lessSec=sec
self._schedulerId=scheduler:scheduleScriptFunc(function(...)self:_onTimer()end,1,false)end end
function _onTimer(self)if type(self.lessSec)~="number"then self:clearTimer()return end self.lessSec=self.lessSec-1
if self.lessSec<0 then self:clearTimer()self:_onTimerComplete()end end
function _onTimerComplete(self)end
function clearTimer(self)if self._schedulerId then scheduler:unscheduleScriptEntry(self._schedulerId)end
self._schedulerId=nil self._timerId=-1 end
function dispose(self)super.dispose(self)end
function essentialData(self)return{}end
function normalizeReceivedMap(self,raw)local map={}if type(raw)=="table"then for k,v in pairs(raw)do if v==true then
local knum=tonumber(k)or k map[knum]=knum else local num=tonumber(v)if num then map[num]=num elseif v~=nil and v~=false then
map[v]=v end end end end return map end
function isIdReceived(self,received,id)if type(received)~="table"or id==nil then return false end local num=tonumber(id)
if received[id]==id or(num~=nil and received[num]==num)then return true end for _,v in pairs(received)do
if v==id or(num~=nil and tonumber(v)==num)then return true end end return false end
function markIdReceived(self,container,id)if type(container)~="table"or id==nil then return end container["received"]=self:normalizeReceivedMap(container["received"])
local key=tonumber(id)or id container["received"][key]=key end
end end,true)
