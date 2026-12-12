local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=
_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RU=_P.ru _R("game/game_TM/modules_TM/main/MainProxy",function()
return function(...)module(...,seeall("core.BaseProxy_TM"),package.seeall)function ins(self)_ins=_ins or self:new()return
_ins end function toString(self)return"MainProxy"end function ctor(self)super.ctor(self)self.switchArray={}self.second=g.
timeUtil:getSecondByString(g.openServerTime)self:addNoter()end function addNoter(self)regNotification(g.noteConst_TM.
OPENSWITCH_OPEN_NOTE,self._openSwitchHandler,self)local TMContext=require("core.TMContext")local mainData=TMContext.getMain(
"mainData")local mainUser=mainData and mainData.userdata or nil if mainUser and mainUser~=g.mainData_TM.userdata and type(
mainUser.bindSetter)=="function"then mainUser:bindSetter("uname",self._unameChange,self)end end function _unameChange(self,
uname)if g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.uname~=uname then g.mainData_TM.userdata:
setUname(uname)end end function _openSwitchHandler(self,note)self.switchArray=g.util:mergeTable(self.switchArray,note.data
)sendNotification(g.menuConst.NOTE_MAIN_MENU_OPEN)end function essentialData(self)return{g.mainData_TM.userdata,g.mainData_TM
.configData,g.mainData_TM.openSwitchData,g.mainData_TM.herosData,g.mainData_TM.bagData,g.mainData_TM.heroFormationData,g.
mainData_TM.formationData,g.mainData_TM.playerTitleData,g.mainData_TM.heroTitleData,g.mainData_TM.treasureBoxData,g.
mainData_TM.ployData,g.mainData_TM.collectionData,g.mainData_TM.timeMachineTraderShopData,g.mainData_TM.tmArenaData,g.
mainData_TM.heroUnlockData,g.mainData_TM.worldChampionData,g.mainData_TM.legionCrossServerAdapterData,g.mainData_TM.
legionCrossServerData,g.mainData_TM.treasureData,g.mainData_TM.superMapTaskData,g.mainData_TM.cleanBattleBossData,g.
mainData_TM.legionCrossFreightData,g.mainData_TM.hunshiTechData,g.mainData_TM.legionCrossServerRenameData,g.mainData_TM.
greatSealData,}end function parseData(self,ret)if g.mainData_TM and g.mainData_TM.userdata then pcall(function()g.mainData_TM
.userdata:updateFc()end)end end function exitTimeMachine(self)local ok,TMContext=pcall(require,"core.TMContext")local leaveRpc=(g and g.netConst_TM and g.netConst_TM.CS_USER_LEAVE)or"tmUser.leave"local net=(ok and type(TMContext)=="table"and TMContext.get and TMContext.get("network"))or(g and(g.network_TM or g.network))if net and type(net.sendMsg)=="function"then pcall(net.sendMsg,net,leaveRpc,function()end,{},true)end if type(self)=="table"then self.switchArray={}end if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end if ok and type(TMContext)=="table"and type(TMContext.exit)=="function"then TMContext.exit()end end end end,true)_R("game/game_TM/modules_TM/main/MainScene",
function()return function(...)module(...,seeall("ui.BaseScene"),package.seeall)local TMContext=require("core.TMContext")
MainTown=require("game.game_TM.modules_TM.main.town.MainTown")MainMenu=require("game.game_TM.modules_TM.main.menu.MainMenu")
ActivityMenu=require("game.game_TM.modules_TM.main.activityMenu.ActivityMenu")FuncMenu=require(
"game.game_TM.modules_TM.main.menu.FuncMenu")MainUserInfo=require("game.game_TM.modules_TM.main.userInfo.MainUserInfo")
MainMoneyInfoItem=require("game.game_TM.modules_TM.main.mainMoneyInfo.MainMoneyInfoItem")MainProxy=require(
"game.game_TM.modules_TM.main.MainProxy")EnChatProxy=require("game.modules.chat.EnChatProxy")EnCampaignProxy=require(
"game.game_TM.modules_TM.campaign.EnCampaignProxy")function ctor(self,options)super.ctor(self,options)end function enterShow(
self)self:run()end function run(self)self:checkDataAvialable()end function checkDataAvialable(self)self.visiTime=0 self.proxy
=MainProxy:ins()local _tmc=require("core.TMContext")local _mc=_tmc.getMain("menuConst")or g.menuConst sendNotification(_mc.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=_mc.MAIN_MENU_TIME_MACHINE,isShow=false,isAct=true})self.enCampaignProxy=EnCampaignProxy:
ins()self.proxy:checkDataAvialable(function(...)self.enCampaignProxy:checkDataAvialable(function()self.enCampaignProxy:
updateState()self.enCampaignProxy:addNoter()self:addNoter()self:addNote()self:addBindable()self:initRedPTree()self:init()end)
end)regNotification(g.noteConst_TM.MAIN_UI_VISIBLE,self.uiVisible,self)end function addNoter(self)regNotification(g.
menuConst_TM.NOTE_MAIN_MENU_OPEN,self.checkNewBtnIsOpen,self)end function addNote(self)regNotification(g.noteConst_TM.
NOTE_MAIN_BACKGROUND_REFRESH,self.mainBackgroundRefresh,self)regNotification(g.noteConst_TM.NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH
,self.activityNotifyRefresh,self)end function addBindable(self)g.mainData_TM.userdata:bindSetter("level",self._levelChange,
self)end function removeNoter(self)removeNotification(g.menuConst_TM.NOTE_MAIN_MENU_OPEN,self)end function removeNote(self
)removeNotification(g.noteConst_TM.NOTE_MAIN_BACKGROUND_REFRESH,self)removeNotification(g.noteConst_TM.
NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH,self)end function _levelChange(self)self:activityNotifyRefresh()end function initTown(self)
self.town=MainTown:new({touchPriority=self:getTouchPriority()})self:addWidget(self.town)end function initUserInfo(self)self.
userinfo=MainUserInfo:new()self:addWidget(self.userinfo)g.util:adapterNodePosition(self.userinfo,true)end function
initManeyItem(self)self.maney=MainMoneyInfoItem:new()self.maney:setPosition(ccp(768,595))self:addWidget(self.maney)g.util:
adapterNodePosition(self.maney,true)end function initMenu(self)self.menu=MainMenu:new()self:addWidget(self.menu)g.util:
adapterNodePosition(self.menu,false)end function initFuncMenu(self)self.funcMenu=FuncMenu:new()self:addWidget(self.funcMenu)g
.util:adapterNodePosition(self.funcMenu,true)end function initActivityMenu(self)self.activityMenu=ActivityMenu:new()self:
addWidget(self.activityMenu)g.util:adapterNodePosition(self.activityMenu,true)end function init(self)g.assetManager:
addSpriteFrameByName("UI_main")g.mainData_TM.astrolabeData:checkRedPoint()self:initTown()self:initActivityMenu()self:
initMenu()self:initUserInfo()self:initManeyItem()self:initFuncMenu()self:sceneReady()self:initTimeScale()self:showAdPanel()g.loadingManager:
hideMainLoading()end function initTimeScale(self)local ok,QW=pcall(require,"game.modules.quicken.QuickWindow")local okT,tmc=pcall(require,"core.TMContext")local nc=(okT and type(tmc)=="table"and type(tmc.getMain)=="function"and tmc.getMain("noteConst"))or g.noteConst local ud=CCUserDefault and CCUserDefault:sharedUserDefault()if ud and g.pid then local fpsLim=ud:getIntegerForKey("note_fps_limit")if fpsLim~=30 then fpsLim=60 end CCDirector:sharedDirector():setAnimationInterval(1/fpsLim)local tsKey=tostring(g.pid)..tostring((type(nc)=="table"and nc.NOTE_TIME_SCALE)or"note_time_scale")local qoKey=tostring(g.pid)..tostring((type(nc)=="table"and nc.NOTE_QUICK_OPEN)or"note_quick_open")local migKey=tostring(g.pid).."_smooth_ui_speed_v1"if not ud:getBoolForKey(migKey)then ud:setBoolForKey(qoKey,false)ud:setBoolForKey(migKey,true)ud:flush()end local speed_open=ud:getBoolForKey(qoKey)local time_scale=(g.localDataManager and g.localDataManager:getNumber(tsKey))or 0 if speed_open then CCDirector:sharedDirector():getScheduler():setTimeScale(time_scale<=0 and 10 or time_scale)else CCDirector:sharedDirector():getScheduler():setTimeScale(1)end end if ok and QW and g.layerManager and g.layerManager.touchEffectLayer then if not g.layerManager.touchEffectLayer.quicken or(tolua and tolua.isnull and tolua.isnull(g.layerManager.touchEffectLayer.quicken))then g.layerManager.touchEffectLayer:addChild(QW:createWindow())QW:addBindable()QW:addTouchEvent(g.layerManager.touchEffectLayer)end QW:show()end end function uiVisible(self,noter)local visi=noter and noter.data self.visiTime=self.visiTime or 0 if visi then self.visiTime=self.visiTime-1 if self.visiTime<=0 then self:setUIVisible(true)self.visiTime=0 end else self.visiTime=self.visiTime+1 self:setUIVisible(false)end end function setUIVisible(self,bool)self.visibleStatus=bool if self.userinfo and not tolua.isnull(self.userinfo)then self.userinfo:setVisible(bool)end if self.maney and not tolua.isnull(self.maney)then self.maney:setVisible(bool)end if self.menu and not tolua.isnull(self.menu)then self.menu:setVisible(bool)end if self.funcMenu and not tolua.isnull(self.funcMenu)then self.funcMenu:setVisible(bool)end if self.activityMenu and not tolua.isnull(self.activityMenu)then self.activityMenu:setVisible(bool)end end function showAdPanel(self)local timeStamp=g.localDataManager:
getNumber("TimeMachineAdPanel"..g.pid)or 0 if not g.timeUtil:checkTimeIsToday(timeStamp)then g.moduleManager.open(g.
panelNameConst_TM.timeMachineAdPanel)end end function activityNotifyRefresh(self)end function mainBackgroundRefresh(self)self
.town:refreshScene()end function checkNewBtnIsOpen(self,noter)local switchArray=self.proxy.switchArray if#switchArray<1 then
return end self.menu:setOpenSwitchData(switchArray)self.funcMenu:setOpenSwitchData(switchArray)self.activityMenu:
setOpenSwitchData(switchArray)self.proxy.switchArray={}end function backScene(self)super.backScene(self)self.town:backScene()
self.userinfo:backUI()self.visiTime=0 self:setUIVisible(true)g.mainData_TM.userdata:updateFc()end function hideScene(self)super.hideScene(self)self.
town:hideScene()self.userinfo:hideUI()end function initRedPTree(self)self:checkPlayerTitleRedP()end function
checkPlayerTitleRedP(self)local playerTitle=g.mainData_TM.playerTitleData.redPoints.playerTitle playerTitle:refreshState()
playerTitle:getState()end function upToTop(self)g.mainData_TM.treasureData:refreshStage()end function dispose(self
)removeNotification(g.noteConst_TM.MAIN_UI_VISIBLE,self)if g.mainData_TM and g.mainData_TM.userdata then g.mainData_TM.
userdata:unbindSetter("level",self)end self:removeNoter()self:removeNote()if self.menu then self.menu:dispose()end if self.
activityMenu then self.activityMenu:dispose()end if self.town then self.town:dispose()end if self.userinfo then self.userinfo
:dispose()end if self.maney then self.maney:dispose()end if self.funcMenu then self.funcMenu:dispose()end self.enChatProxy=
nil if self.enCampaignProxy and self.enCampaignProxy.removeNoter then self.enCampaignProxy:removeNoter()end self.
enCampaignProxy=nil self.proxy=nil self.visiTime=nil self.initer=nil super.dispose(self)local mm=g and g.moduleManager local sm=mm and mm.moduleManagerController and mm.moduleManagerController.sceneManager local topEntry=sm and sm.sceneMap and sm.sceneMap[#sm.sceneMap]local nextSc=(mm and mm._nextSceneName)or(topEntry and topEntry.path)local leavingToMain=(nextSc==nil or nextSc=="game.modules.main.MainScene"or nextSc=="game.modules.login.LoginServerScene")if leavingToMain then local okP,mp=pcall(require,"game.game_TM.modules_TM.main.MainProxy")if okP and type(mp)=="table"and type(mp.ins)=="function"then mp:ins():exitTimeMachine()else if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end if(TMContext.isInTM and TMContext.isInTM())or(TMContext.isActive and TMContext.isActive())then TMContext.exit()end end end end end end,true)_R(
"game/game_TM/modules_TM/main/TimeMachineAdPanel",function(...)module(...,_SU"BasePanel",_PS)LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")SuperMapTimeUtil=_RT
"superMap.enterView.SuperMapTimeUtil"function ctor(a,b)super.ctor(a,b)a:initLayout()a:initData()a:setOutSideClose(true)end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_timeMachine_ad")a:addWidget(a.panel)a.Image_title1=a.panel:getUIByName(
"Image_title1")a.Image_title2=a.panel:getUIByName("Image_title2")a.Image_title3=a.panel:getUIByName("Image_title3")a.
Image_title4=a.panel:getUIByName("Image_title4")a.Image_title5=a.panel:getUIByName("Image_title5")a.Label_content1_2=a.panel:
getUIByName("Label_content1_1")a.Label_content2_2=a.panel:getUIByName("Label_content2_2")a.Label_content3_2=a.panel:
getUIByName("Label_content3_3")a.Label_content4_2=a.panel:getUIByName("Label_content4_4")a.Label_content5_2=a.panel:
getUIByName("Label_content5_5")a.Image_content1=a.panel:getUIByName("Image_content1")a.Image_content2=a.panel:getUIByName(
"Image_content2")a.Image_content3=a.panel:getUIByName("Image_content3")a.Image_content4=a.panel:getUIByName("Image_content4")
a.Image_content5=a.panel:getUIByName("Image_content5")a.CheckBox_selected=a.panel:getUIByName("CheckBox_51")g.util.
addLabelStroke(a.Label_content1_2,ccc3(0x7f,0x36,0x15))g.util.addLabelStroke(a.Label_content2_2,ccc3(0x7f,0x36,0x15))g.util.
addLabelStroke(a.Label_content3_2,ccc3(0x7f,0x36,0x15))g.util.addLabelStroke(a.Label_content4_2,ccc3(0x7f,0x36,0x15))g.util.
addLabelStroke(a.Label_content5_2,ccc3(0x7f,0x36,0x15))local function b(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.
playEffectByID(g.soundConst.SOUND_SELECTED)end if b==CHECKBOX_STATE_EVENT_SELECTED then g.localDataManager:setNumber(
"TimeMachineAdPanel"..g.pid,g.timeManager:getServerTime())elseif b==CHECKBOX_STATE_EVENT_UNSELECTED then g.localDataManager:
setNumber("TimeMachineAdPanel"..g.pid,0)end end local c=g.localDataManager:getNumber("TimeMachineAdPanel"..g.pid)or 0 a.
CheckBox_selected:setSelectedState(g.timeUtil:checkTimeIsToday(c))a.CheckBox_selected:addEventListenerCheckBox(b)pcall(
function()a.CheckBox_selected:setPositionX(838)local lblDes=UIHelper:seekWidgetByName(a.panel,"Label_des")if lblDes then
lblDes:setAnchorPoint(ccp(1,0.5))lblDes:setPositionX(812)lblDes:setPositionY(a.CheckBox_selected:getPositionY())end if a.
Label_content4_2 and a.Label_content4_2.setFontSize then a.Label_content4_2:setFontSize(16)end end)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function initData(a)a.dbData={}pcall(function()for _,nm
in ipairs({"Image_title","Image_title0","Image_2","Image_3"})do local w=UIHelper:seekWidgetByName(a.panel,nm)if w and w.
ignoreContentAdaptWithSize and w.getSize and w:getSize().width<=120 then w:ignoreContentAdaptWithSize(true)end end end)for b=
1,5 do a.dbData[b]=g.databaseManager_TM.timeMachineAdReader:getRowById(b)a["Image_title"..b]:ignoreContentAdaptWithSize(true)
a["Image_title"..b]:loadTexture(string.format("gameImage/timeMachineAd/%s",a.dbData[b]["title_art"]))a["Image_content"..b]:
ignoreContentAdaptWithSize(true)a["Image_content"..b]:loadTexture(string.format("gameImage/timeMachineAd/%s",a.dbData[b][
"banner"]))if a.dbData[b]["des2"]then a["Label_content"..b.."_2"]:setText(a.dbData[b]["des2"])end end a:addTime()a:addTime2()
a:addTime3()end function addTime(a)a:removeTime()local b=g.timeManager:getServerTime()local c=g.mainData.timeMachineData:
getTmEndTime()local d=g.mainData.timeMachineData:getTmWorldChampionShowTime()local e=c-d local f=e-b a.Label_content1_2:
setText(g.timeUtil:getTimeString(f))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.Label_content1_2,
a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(f)end function addTime2(a)a:refreshTimer()a.
timeId=g.timerManager:addTimer(1,function()a:refreshTimer()end)end function addTime3(a)local b,c=g.mainData_TM.
cleanBattleBossData:getGameStartTimeAndNextTime()a.timeDes3=lang("translate_4410")local d=c-g.timeManager:getServerTime()if g
.timeManager:getServerTime()<b then a.timeDes3=lang("translate_4411")d=b-g.timeManager:getServerTime()end if g.timeManager:
getServerTime()>=c then a.timeDes3=lang("newYear_5")end if d<0 then d=0 end a._timeLblAdapter3=LessTimeLabelAdapter:new()a.
_timeLblAdapter3:regInfo(a.Label_content3_2,a._lessTimerChangeFunc_3,a,a._lessTimerComplete,a)a._timeLblAdapter3:setLessTime(
d)end function _lessTimerChangeFunc(a,b)return string.format(lang("activity_3"),g.timeUtil:getTimeStringLongTime(b))end
function _lessTimerChangeFunc_3(a,b)return string.format(a.timeDes3,g.timeUtil:getTimeStringLongTime(b))end _B(_M,
"_lessTimerComplete",2)function refreshTimer(a)local b,c,d=SuperMapTimeUtil:getcountDown(true)if d-g.timeManager:
getServerTime()<0 then if a.timeId then g.timerManager:removeTimer(a.timeId)a.timeId=nil end end if a.curPhase~=b then a.
curPhase=b end local e=g.timeUtil:getTimeStringLongTime(d-g.timeManager:getServerTime(),true)a.Label_content2_2:setText(
string.format("%s: %s",SuperMapConst.COMPETITION_PHASE_DES[a.curPhase].dec,e))end function removeTime(a)if a._timeLblAdapter
then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end if a.timeId then g.timerManager:removeTimer(a.timeId)a.timeId=nil
end if a._timeLblAdapter3 then a._timeLblAdapter3:dispose()a._timeLblAdapter3=nil end end function linkFun(a,b)if a.dbData[b]
.link_id then g.linkTargetManager_TM:linkById(a.dbData[b].link_id)end end function createTabEvent(a)local b={}b[
"Panel_content1"]=function(...)a:linkFun(1)end b["Panel_content2"]=function(...)a:linkFun(2)end b["Panel_content3"]=function(
...)a:linkFun(3)end b["Panel_content4"]=function(...)a:linkFun(4)end b["Panel_content5"]=function(...)a:linkFun(5)end return
b end function createTabSound(a)local b={}b["Panel_content1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_content2"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Panel_content3"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_content4"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Panel_content5"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.
panelNameConst_TM.timeMachineAdPanel end _B(_M,"dispose",998)end)_R("game/game_TM/modules_TM/main/TimeMachineNotifyPanel",
function(...)module(...,_SU"BasePanel",_PS)function ctor(a)a:initLayout()a:setOutSideClose(true)g.localDataManager:setNumber(
g.pid.."TimeMachineNotify",g.timeManager:getServerTime())end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_timeMachine_popup")a:addWidget(a.panel)a.Label_time=a.panel:getUIByName("Label_time")a.Label_time1=a.panel:getUIByName(
"Label_time1")a.Button_goto=a.panel:getUIByName("Button_goto")a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1)
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE)local d=c.startTime+(86400*b.activityTime[1]+g.timeUtil
:getSecondByStr(b.activityTime[2]))local e=string.format("%s-%s",os.date("%Y/%m/%d",d),os.date("%Y/%m/%d",c.endTime))local f=
d<g.timeManager:getServerTime()and g.timeManager:getServerTime()<c.endTime a.Button_goto:setVisible(f)sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TIME_MACHINE,isShow=f,isAct=true})a.Label_time1:setText(e)
g.util.addLabelStroke(a.Label_time,ccc3(0x08,0x52,0xed))g.util.addLabelStroke(a.Label_time1,ccc3(0x08,0x52,0xed))end function
createTabEvent(a)local b={}b["Button_goto"]=function(...)a:close()g.linkTargetManager:linkById(260)end return b end function
createTabSound(a)local b={}b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end function getName(a)return g.
panelNameConst.TimeMachineNotifyPanel end end)_R("game/game_TM/modules_TM/main/activityMenu/ActivityMenu",function(...
)module(...,_SU"BaseUI",_PS)ActivityMenuBtn=_RT"main.activityMenu.ActivityMenuBtn"ActivityMenuProxy=_RT
"main.activityMenu.ActivityMenuProxy"MenuButtonDto=_RT"main.menu.MenuButtonDto"UIEffectUtil=_RU"UIEffectUtil"function ctor(a)
super.ctor(a)a.onlineBtns={}a.proxy=ActivityMenuProxy:ins()a:run()end _B(_M,"createInstance",239,"run",152)function
initLayout(a)a:initTopBtnList()a:addNoter()end _BT(_M,"addNoter",1423,"removeNoter",837)function _setMenuRedPoint(a,b)local c
=b.data if not c["isAct"]then return end local d=a.menuTab and a.menuTab[c["key"]]if d then d:showRedPoint(c["isShow"])d:
showNewTips(c["isNew"])d:playEffectBtnByState(c["isOpen"])return end end _B(_M,"createTabEvent",533,"createTabSound",533,
"initTopBtnList",5924,"setOpenSwitchData",3849,"getBtnByNodeId",4129)function addTopBtn(a,b,c,d)local e=MenuButtonDto:new()e:
setData(b)local f=a:getBtnByName(e["btnName"],b)a.menuTab[e["btnName"]]=f f:setPosition(c)local h=g.mainRedPointManager_TM:
checkRedPointTypeById(e["btnName"])f:showRedPoint(h["isShow"])f:showNewTips(h["isNew"])f:playEffectBtnByState(h["isOpen"])a:
addChild(f)end _B(_M,"getBtnByName",1053,"backScene",2,"hideScene",2,"removeTopBtn",4258)function dispose(a)a:removeTopBtn()a
:removeNoter()a.proxy=nil super.dispose(a)end end)_R("game/game_TM/modules_TM/main/activityMenu/ActivityMenuProxy",function(
...)module(...,_SC"BaseProxy",_PS)MenuButtonDto=_RT"main.menu.MenuButtonDto"_B(_M,"ins",951)function ctor(a)super.ctor(a)a.
limitBtnCheckFuns={}g.mainData_TM.userdata:bindSetter("level",a._levelChange,a)end function _levelChange(a,b)a:
_levelChangeCheckNewBtnShow()end function _levelChangeCheckNewBtnShow(a)local b=g.mainData_TM.userdata.level local c=g.
databaseManager_TM.mainMenuButtonReader:getRowById(2)for d=1,c["button_number"]do if c["button_"..d][7]==b then
sendNotification(g.menuConst_TM.NOTE_MAIN_ACTIVITY_BUTTON_RESET)return end end end _BT(_M,"getTopList",6284,
"checkBtnShowByBtnData",5399)end)_R("game/game_TM/modules_TM/main/mainMoneyInfo/MainMoneyInfoItem",function(...)module(...,
_SU"BaseUI",_PS)function ctor(a,b)super.ctor(a,b)a:initlayout()end function initlayout(a)a.resource=g.baseJsonUI:new(
"UI_main_resource_tm")a:addChild(a.resource)local b={}local c={}if g.isControl and(not g.openTest)then b["Panel_4"]=function(
)g.moduleManager.open(g.sceneNameConst.mainTestScene,nil,true)end end a.resource:addEvent(b)a.resource:addTouchBeginSoundMap(
c)a.label_execution=a.resource:getUIByName("Label_ti")a.label_silver=a.resource:getUIByName("Label_silver")a.image_silver=a.
resource:getUIByName("Image_silver")a.Panel_4=a.resource:getUIByName("Panel_4")g.util.addLabelStroke(a.label_silver,ccc3(0,0,
0))g.util.addLabelStroke(a.label_execution,ccc3(0,0,0))g.mainData_TM.userdata:bindSetter("copper",a._copperChange,a)g.
mainData_TM.userdata:bindSetter("execution",a._executionChange,a)a:_copperChange()a:_executionChange()a:copperEffect()local d
=function()local b=function()a.copperSprite:play()end g.util:performWithDelay(a.copperSprite,b,5)end a.copperSprite:
setCallBack(function()d()a.copperSprite:stop()end)end _B(_M,"copperEffect",6016)function goldEffect(a)local b={}b.type=g.
modelConst.MT_NORMALEFFECT b.motion_id="jiemianTX_yuanbao"b.path="main/"a.goldSprite=g.actionDisplayManager:getActionSprite(b
)a.goldSprite:setPosition(ccp(0,0))a.goldSprite:play()end _BT(_M,"_copperChange",3086,"_executionChange",4871)_B(_M,
"createInstance",239)function dispose(a)g.mainData_TM.userdata:unbindSetter("copper",a)g.mainData_TM.userdata:unbindSetter(
"execution",a)if a.copperSprite then a.copperSprite:dispose()a.copperSprite:removeFromParentAndCleanup(true)end if a.resource
then a.resource:removeFromParentAndCleanup(true)end super.dispose(a)end end)_R("game/game_TM/modules_TM/main/menu/FuncMenu",
function(...)module(...,_SM"main.menu.FuncMenu",_PS)_M=getfenv(1)FuncMenuProxy=_RT"main.menu.FuncMenuProxy"MainMenuBtn=_RT
"main.menu.MainMenuBtn"MenuButtonDto=_RT"main.menu.MenuButtonDto"function init(a)a.menuTab=a.menuTab or{}for b,c in ipairs(a.proxy:getMenulistLeft())
do local d=300-((b-1)*95)a:initMenuBtn(c,ccp(50,d))end end _B(_M,"addNoter",1423,"removeNoter",837)function _setMenuRedPoint(
a,b)local c=b.data if c["isAct"]or not a.menuTab then return end local d=a.menuTab[c["key"]]if d then d:showRedPoint(c["isShow"])d:
showNewTips(c["isNew"])d:showNum(c["num"])return end end function initMenuBtn(a,b,c)a.menuTab=a.menuTab or{}local d=MainMenuBtn:new(b)local e=
MenuButtonDto:new()e:setData(b)a.menuTab[e["btnName"]]=d d:setPosition(c)d:setSecondaryListCb(function(b)a:openSecondaryList(
b)end)local f=g.mainRedPointManager_TM:checkRedPointTypeById(e["btnName"])d:showRedPoint(f["isShow"])d:showNewTips(f["isNew"]
)d:showNum(f["num"])a:addChild(d)end function openSecondary(a)a.isOpenSecondary=true a.isPalyMotion=true a:
setMenuOutSideClose(true)local b,c=a.menuTab[g.menuConst.MAIN_MENU_CHOUKA]:getPositionX(),a.menuTab[g.menuConst.
MAIN_MENU_CHOUKA]:getPositionY()local d=g.resPathConst.PublicSource.."bg/public_bg_gengduotanchu.png"a.simg_bg=ImageView:
create()a.simg_bg:setAnchorPoint(CCPoint(0,0));a.simg_bg:loadTexture(d)a.simg_bg:setPosition(ccp(b+50,c-30))a.simg_bg:
setScale9Enabled(true)a.simg_bg:setCapInsets(CCRect(25,45,2,2))a:addChild(a.simg_bg)a:initSecondaryBtns()a.simg_bg:setScaleX(
0.01)local e=function()a.isPalyMotion=false end local f=CCArray:create()f:addObject(CCScaleBy:create(a.duration,100,1))f:
addObject(CCCallFunc:create(e))a.simg_bg:runAction(CCSequence:create(f))end function closeSecondary(a)if a.isOpenSecondary==
false then return end a.isOpenSecondary=false a.isPalyMotion=true local b=a.proxy:getSecondaryListById()for c,d in ipairs(b)
do local e=MainMenuBtn:new(d)local f=MenuButtonDto:new()f:setData(d)a.menuTab[f["btnName"]]=nil end local g=function()a:
setMenuOutSideClose(false)if a.simg_bg then a.simg_bg:removeFromParentAndCleanup(true)a.simg_bg=nil a.isPalyMotion=false end
end local h=CCArray:create()h:addObject(CCScaleBy:create(a.duration,0.1,1))h:addObject(CCCallFunc:create(g))a.simg_bg:
runAction(CCSequence:create(h))end function dispose(a)a:clearMenuRootLayout()a:removeNoter()for b,c in pairs(a.menuTab or{})do c:
dispose()end a.menuTab={}a.openSecondaryTab={}super.super.dispose(a)end end)_R("game/game_TM/modules_TM/main/menu/MainMenu",
function(...)module(...,_SM"main.menu.MainMenu",_PS)MainMenuProxy=_RT"main.menu.MainMenuProxy"MainMenuBtn=_RT
"main.menu.MainMenuBtn"MenuButtonDto=_RT"main.menu.MenuButtonDto"function init(a)a.menuTab=a.menuTab or{}a.proxy=MainMenuProxy:ins()a.btnData=a.proxy
:getMenulistBottom2()a.btnBtns={}a.bagBtns={}a.isOpen=false a.isOpenBag=false a.isPalyBag=false a:initLayer()a:initBtns()a:
initRightBtn()a:initRedPoint()a:setRpState()a:setERpState()a:addNoter()end function createTabEvent(a)local b={}b["Panel_more"
]=function()if a.isOpenBag then a:openSecondaryList()else a:onMore()end end b["Button_chat"]=function()g.moduleManager.open(g
.panelNameConst.chatPanel)end return b end _B(_M,"setLRpState",2)function addNoter(a)regNotification(
"NOTE_MAIN_TOWN_MORE_BUTTON_BACK",a.closeSecondaryList,a)regNotification(g.menuConst_TM.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a.
_setMenuRedPoint,a)regNotification(g.menuConst_TM.NOTE_MAIN_MENU_BUTTON_RESET,a.resetMenuButton,a)end function removeNoter(a
)removeNotification("NOTE_MAIN_TOWN_MORE_BUTTON_BACK",a)removeNotification(g.menuConst_TM.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,
a)removeNotification(g.menuConst_TM.NOTE_MAIN_MENU_BUTTON_RESET,a)end function _setMenuRedPoint(a,b)local c=b.data if c[
"isAct"]then return end local d=a.menuTab and a.menuTab[c["key"]]if d then d:showRedPoint(c["isShow"])d:showNewTips(c["isNew"])d:showNum(c[
"num"])return end if a.isOpen==false then a:setRpState()else if a.btnBtns[c["key"]]then a.btnBtns[c["key"]]:showRedPoint(c[
"isShow"])a.btnBtns[c["key"]]:showNewTips(c["isNew"])a.btnBtns[c["key"]]:showNum(c["num"])end end if a.isOpenBag==false then
a:setERpState()a:setLRpState()else if a.bagBtns[c["key"]]then a.bagBtns[c["key"]]:showRedPoint(c["isShow"])a.bagBtns[c["key"]
]:showNewTips(c["isNew"])a.bagBtns[c["key"]]:showNum(c["num"])end end end function resetMenuButton(a)for b,c in pairs(a.
menuTab or{})do if c then c:dispose()c:removeFromParentAndCleanup(true)end end a.menuTab={}a:initRightBtn()end end)_R(
"game/game_TM/modules_TM/main/menu/MainMenuBtn",function(...)module(...,_SM"main.menu.MainMenuBtn",_PS)_M=getfenv(1)
MainMenuProxy=_RT"main.menu.MainMenuProxy"MenuButtonDto=_RT"main.menu.MenuButtonDto"function initShouchongTX(a)if a.dto[
"btnName"]~=g.menuConst_TM.MAIN_MENU_SHOUCHONG then return end a:addEffectTipsByName("shouchongTX",ccp(-6,-17))end function
btnFunc(a)if a.proxy:checkSecondaryByBtnName(a.dto)then if a.openSecondaryList then a.openSecondaryList(a.dto)end else g.
linkTargetManager_TM:linkById(a.dto.linkId,a.dto.linkData)sendNotification("NOTE_MAIN_TOWN_MORE_BUTTON_BACK")end a:
_checkGuideCb()if g.menuConst_TM.MAIN_MENU_XIAOHAOJIANBAN==a.dto["btnName"]then if a.proxy.isGoToRebel==false then a.proxy.
isGoToRebel=true sendNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst_TM.MAIN_MENU_XIAOHAOJIANBAN})end
end end end)_R("game/game_TM/modules_TM/main/menu/MainMenuProxy",function()return function(...)module(...,_SM
"main.menu.MainMenuProxy",_PS)_M=getfenv(1)local _BaseProxyTM=require("core.BaseProxy_TM")_getMainData=_BaseProxyTM.
_getMainData _getDatabaseManager=_BaseProxyTM._getDatabaseManager _getNetwork=_BaseProxyTM._getNetwork _getOpenSwitchData=
_BaseProxyTM._getOpenSwitchData _B(_M,"ins",3539,"essentialData",37)function init(a)a.rebelTimes={{000000,020000},{120000,
140000},{180000,200000}}a.isGoToRebel=false a.limitBtnCheckFuns={}a.limitBtnCheckFuns[g.menuConst_TM.
MAIN_MENU_TM_WORLD_CHAMPION]=function()return not g.SDKUtil.getAppleReviewState()end g.mainData_TM.userdata:bindSetter(
"level",a._levelChange,a)end function getMenulistBottom(a)local b=g.databaseManager_TM.mainMenuButtonReader:getRowById(1)
local c={}for d=1,b["button_number"]do if a:checkBtnShowByBtnData(b["button_"..d])then local e=b["button_"..d][3]if g.
menuConst_TM.MAIN_MENU_HUANGCHENG==e then if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_133)then table
.insert(c,b["button_"..d])end elseif g.menuConst_TM.MAIN_MENU_TIANMING==e then if not g.mainData_TM.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_133)then table.insert(c,b["button_"..d])end elseif g.menuConst_TM.MAIN_MENU_LEGION_ENTER
==e then if a:isLegionCrossServerOpen()then table.insert(c,b["button_"..d])else table.insert(c,g.databaseManager_TM.
mainMenuButtonReader:getRowById(13)["button_1"])end elseif g.menuConst_TM.MAIN_MENU_TM_WORLD_CHAMPION==e then if g.
mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1003)then table.insert(c,b["button_"..d])end else table.
insert(c,b["button_"..d])end end end return c end function getTipsButton(a)local b=g.databaseManager_TM.mainMenuButtonReader:
getRowById(9)local c={}for d=1,b["button_number"]do table.insert(c,b["button_"..d])end return c end function
getFastTipsButton(a)local b=g.databaseManager_TM.mainMenuButtonReader:getRowById(14)local c={}for d=1,b["button_number"]do
table.insert(c,b["button_"..d])end return c end function checkSecondaryByBtnName(a,b)if not a.SecondaryBtns then a.
SecondaryBtns={}a.SecondaryBtns[g.menuConst_TM.MAIN_MENU_BIG_BAG]=function()return true end end return a.SecondaryBtns[b[
"btnName"]]and a.SecondaryBtns[b["btnName"]]()end end end,true)_R("game/game_TM/modules_TM/main/town/MainTown",function(...
)module(...,_SM"main.town.MainTown",_PS)MainTownProxy=_RT"main.town.MainTownProxy"MainTownBg=_RT"main.town.MainTownBg"
MainTownNpcItem=_RT"main.town.MainTownNpcItem"_B(_M,"addFireworkButton",2)function _getNowSceneConfig(a,b)return g.
databaseManager.mainTownSceneReader:getNowConfig_TM(b)end function init(a)a.heroTable={}a:addBindable()a:addNoter()a.
heroShowLihui=g.mainData.configData:getConfig("hero_show_lihui")if a.heroShowLihui then a:initRotateList()else a:initLineUp()
end a:refreshScene()g.guideManager:register(a)end function addNoter(a)local nc=g.noteConst_TM or g.noteConst regNotification(nc.FORMATION_HERO_LEVEL_UP,a.
refreshFormationHeroLv,a)regNotification(nc.NOTE_USER_HERO_CHANGE,a.onHeroChange,a)regNotification(nc.
FORMATION_HERO_ON_OK,a.onHeroPosChange,a)end function removeNoter(a)local nc=g.noteConst_TM or g.noteConst removeNotification(nc.FORMATION_HERO_LEVEL_UP,a
)removeNotification(nc.NOTE_USER_HERO_CHANGE,a)removeNotification(nc.FORMATION_HERO_ON_OK,a)end function
addBindable(a)local u=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if not u then return end u:bindSetter("level",a._levelChange,a)u:bindSetter("uname",a._unameChange,a
)u:bindSetter("utid",a._utidChange,a)end function removeBindable(a)local u=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if not u then return end u:unbindSetter("level"
,a)u:unbindSetter("uname",a)u:unbindSetter("utid",a)end end)_R(
"game/game_TM/modules_TM/main/town/MainTownProxy",function()return function(...)module(...,_SM"main.town.MainTownProxy",_PS)
local _BaseProxy_TM=require("core.BaseProxy_TM")_getMainData=_BaseProxy_TM._getMainData _getDatabaseManager=_BaseProxy_TM.
_getDatabaseManager _getNetwork=_BaseProxy_TM._getNetwork _getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData _M=getfenv(1
)_B(_M,"ins",3539)end end,true)_R("game/game_TM/modules_TM/main/userInfo/MainUserInfo",function()return function(...)module(
...,seeall("game.modules.main.userinfo.MainUserInfo"),package.seeall)local TMContext=require("core.TMContext")
LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")function ctor(self)super.ctor(self)end function init(self)if self.
_tmHeadInited then return end self._tmHeadInited=true self:initLayout()self:addBindable()self:addNoter()self:refreshUserHead(
)local u=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if u then u:bindSetter("dress_id",self._fashionChange,self)end end function addNoter(self)local nc=g.noteConst_TM or g.noteConst regNotification(nc.
USER_HEAD_CHANGE,self.refreshUserHead,self)regNotification(nc.USER_HEADFRAME_CHANGE,self.refreshUserHeadFrame,self)
end function removeNoter(self)local nc=g.noteConst_TM or g.noteConst removeNotification(nc.USER_HEAD_CHANGE,self)removeNotification(nc.
USER_HEADFRAME_CHANGE,self)end function refreshUserHead(self,note)local heroInfo=g.mainData.herosData:getMajorHeroInfo()local
image=g.userHeadManager:getUserHead(g.pid,nil,99,99,g.mainData.userdata.utid,NOTE_USERHEAD,heroInfo:getQuality(),g.mainData.
userdata.dress_id)self:addHead(image)end function initLayout(self)self.panel=g.baseJsonUI:new("UI_main_head_tm")self.panel:
setPosition(ccp(0,515))self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self:
addChild(self.panel)self.panel_head=self.panel:getUIByName("Panel_head")self.useravatarbox=g.priceIconFactory:createIconById(
g.priceTypeConst.HEAD_FRAME,g.mainData.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)self.useravatarbox:setPosition(
ccp(45,45))self.panel_head:addChild(self.useravatarbox,1)self.panel_battle=self.panel:getUIByName("Panel_battle")self.
label_level=self.panel:getUIByName("Label_level")self.label_name=self.panel:getUIByName("Label_name")self.Label_time1=self.
panel:getUIByName("Label_time1")self.Label_time2=self.panel:getUIByName("Label_time2")if self.Label_time1 and self.
Label_time2 then local _sz=self.Label_time1:getContentSize()if _sz and _sz.width>0 then self.Label_time2:setPositionX(_sz.
width+6)end end self.button_change=self.panel:getUIByName("Button_change")self:updateButtonChangeHero()g.util.addLabelStroke(
self.label_level,ccc3(0x52,0X42,0x42))g.util.addLabelStroke(self.label_name,ccc3(0,0,0))self._scorePro=ProgressBarWithUI:new(
self.panel:getUIByName("ProgressBar_exp"))self.label_exp=self.panel:getUIByName("Label_exp_number")g.util.addLabelStroke(self
.label_exp,ccc3(0,0,0))g.util.addLabelStroke(self.label_level,ccc3(0,0,0))local gap=0 self.zhandouliNumber=g.baseNumberImage:
new(g.numberImageConst.BATTLE_TYPE,gap)self.zhandouliNumber:setPosition(ccp(1,0))self.panel_battle:addChild(self.
zhandouliNumber)self:upData()self:addTime()end function addBindable(self)local u=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if not u then return end u:bindSetter("level",self.
_levelChange,self)u:bindSetter("uname",self._unameChange,self)u:bindSetter("utid",self.
_utidChange,self)u:bindSetter("exp",self._expChange,self)u:bindSetter("fc",self._fcChange
,self)end function removeBindable(self)local u=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if not u then return end u:unbindSetter("level",self)u:unbindSetter("uname"
,self)u:unbindSetter("utid",self)u:unbindSetter("exp",self)u:
unbindSetter("fc",self)end function createTabEvent(self)local tab={}tab["Panel_touch"]=function()if g.mainData.openSwitchData
:isAlreadyOpen(g.openSwitchConst.NODE_106,true)then g.moduleManager.open(g.panelNameConst.userInfoPanel)end end tab[
"Button_change"]=function()self:onButtonChangeHero()end tab["Button_fanhui"]=function()local okP,mp=pcall(require,"game.game_TM.modules_TM.main.MainProxy")if okP and type(mp)=="table"and type(mp.ins)=="function"then mp:ins():exitTimeMachine()else if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end TMContext.exit()end local sm=g.moduleManager and g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.sceneManager if sm and sm.sceneMap and#sm.sceneMap<=1 then g.moduleManager.open((g.sceneNameConst and g.sceneNameConst.mainScene)or"game.modules.main.MainScene")else g.moduleManager.backScene()end end return
tab end function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.SOUND_TX_HEROINFO_BTN tab["Button_change"]=g
.soundConst.SOUND_TX_HEROINFO_BTN tab["Button_fanhui"]=g.soundConst.SOUND_TX_HEROINFO_BTN return tab end function _vipChange(
self)end function upData(self)self.label_name:setText(g.mainData.userdata.uname)self.label_level:setText(string.format(lang(
"boss_14"),g.mainData.userdata.level))self:_expChange()self:_fcChange()end function addTime(self,time)self:removeTime()local
curTime=g.timeManager:getServerTime()local actEndTime=g.mainData.timeMachineData:getTmEndTime()local showTime=g.mainData.
timeMachineData:getTmWorldChampionShowTime()local readEndTime=actEndTime-showTime local lessTime=readEndTime-curTime self.
Label_time2:setText(g.timeUtil:getTimeString(lessTime))self._timeLblAdapter=LessTimeLabelAdapter:new()self._timeLblAdapter:
regInfo(self.Label_time2,self._lessTimerChangeFunc,self,self._lessTimerComplete,self)self._timeLblAdapter:setLessTime(
lessTime)end function _lessTimerChangeFunc(self,sec)return g.timeUtil:getTimeStringLongTime(sec)end function
_lessTimerComplete(self)if self.removeTime then self:removeTime()end local tmDb=g.databaseManager_TM or g.databaseManager local config=tmDb and tmDb.currentConfigReader and tmDb.currentConfigReader:getConfig()or nil local exitDes=config and config.tm_exit_des or nil if exitDes==nil then local mainDb=TMContext.getMain("databaseManager")if mainDb==nil then local ok,mainCls=pcall(require,"game.manager.DatabaseManager")if ok and type(mainCls)=="table"and type(mainCls.ins)=="function"then local okIns,insObj=pcall(mainCls.ins,mainCls)if okIns then mainDb=insObj end end end local mainConfig=mainDb and mainDb.currentConfigReader and mainDb.currentConfigReader:getConfig()or nil exitDes=mainConfig and mainConfig.tm_exit_des or nil end local _ms=(TMContext.getMain("sceneNameConst")and TMContext.getMain("sceneNameConst").mainScene)or"game.modules.main.MainScene"local okP,mp=pcall(require,"game.game_TM.modules_TM.main.MainProxy")if okP and type(mp)=="table"and type(mp.ins)=="function"then mp:ins():exitTimeMachine()else if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end TMContext.exit()end for _=1,32 do local curScene=g.moduleManager:getCurrentSceneName()if curScene==_ms then g.moduleManager.forceCloseAllPanel()local sm=g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.sceneManager local cs=sm and sm:getCurrentScene()if cs then if cs.setVisible then cs:setVisible(true)end if cs.resetVisibleStatus then cs:resetVisibleStatus(true)end if cs.upToTop then cs:upToTop()end end break end local sm=g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.sceneManager if not sm or not sm.sceneMap or#sm.sceneMap<=1 then g.moduleManager.forceCloseAllPanel()g.moduleManager.open(_ms)break end g.moduleManager.backScene()if g.moduleManager:getCurrentSceneName()==curScene then g.moduleManager.open(_ms)break end end if exitDes~=nil then g.alertManager:showConfirmAlert(lang("friend_20"),exitDes,lang("friend_18"),nil)end end function removeTime(self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil end end function dispose(self)if self.removeTime then self:removeTime()end local u=(g.mainData_TM and g.mainData_TM.userdata)or(g.mainData and g.mainData.userdata)if u then u:unbindSetter("dress_id",self)end self:removeUserHead()self:removeNoter()self:removeBindable()self._scorePro:dispose()self.useravatarbox:dispose()self.panel=nil super.dispose(self)end end end,true)
