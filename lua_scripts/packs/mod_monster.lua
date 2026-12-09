local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/monster/MonsterAlertPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,
b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.record=g.databaseManager.animalReader:getRowById(c["tid"])a:initLayout()end function initLayout(a)a.
panel=g.baseJsonUI:new("UI_yiShou_appear")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.label_name=a.panel:
getUIByName("Label_name")a.label_name:setText(a.record["name"])end function createEventTable(a)local b={}b["Button_close"]=
function()a:closeHandler()end b["Button_check"]=function()a:onButtonCheck()end return b end function onButtonCheck(a)g.
moduleManager.open(g.panelNameConst.monsterPanel)a:closeHandler()end _B(_M,"closeHandler",1098)function getName(a)return g.
panelNameConst.monsterAlertPanel end end)_R("game/modules/monster/MonsterListItem",function(...)module(...,_SU
"BaseListViewCell",_PS)MonsterProxy=_RM"monster.MonsterProxy"function ctor(a,b)super.ctor(a,b)a.proxy=MonsterProxy:ins()a:
initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_yiShou_choose_item")a:addChild(a.panel)a.panel:addEvent(a:
createEventTable())a.label_name=a.panel:getUIByName("Label_yiShouName")a.label_belong=a.panel:getUIByName("Label_belong")a.
label_time=a.panel:getUIByName("Label_time")a.label_time:setText(" ")a.label_blood=a.panel:getUIByName("Label_blood2")a.
button=a.panel:getUIByName("Button_battle")a.timerId=g.timerManager:addMsTimer(function()a:onTick()end,1000)end function
createEventTable(a)local b={}b["Button_battle"]=function()a:onButttonBattle()end return b end function onTick(a)if(a.args~=
nil)then a.seconds=a.seconds-1 local b=g.timeUtil:getTimeString(a.seconds)if(a.args["status"]==0)then b=lang("ui_2277")..b a.
label_time:setText(b)else b=lang("translate_361")..b a.label_time:setText(b)end end end function onButttonBattle(a)if(a.args[
"uid"]==g.mainData.userdata["uid"])then if(a.args["status"]==0)then a.proxy:sendAttackRequset(a.args["id"],a.args["hp"])else
a.proxy:sendForHelpRequset(a.args["id"])end else end end function setData(a,b)a.args=b a.record=g.databaseManager.
animalReader:getRowById(b["tid"])a.label_name:setText(a.record["name"])local c=math.floor(b["hp"]/a.record["show_hp"]*100)a.
label_blood:setText(c.."%")if(b["uid"]==g.mainData.userdata["uid"])then a:_initSelfAnimal()else a:_initFriendAnimal()end end
function _initSelfAnimal(a)a.label_belong:setText(lang("translate_362"))local b=a.args["status"]a.seconds=0 if(b==0)then a.
seconds=a.args["begin_time"]+a.proxy.animalConfig["away_time"]-g.timeManager:getServerTime()else a.seconds=a.args["run_time"]
+a.proxy.animalConfig["exsist_time"]-a.proxy.animalConfig["away_time"]-g.timeManager:getServerTime()a.button:setTitleText(
lang("ui_2778"))end end function _initFriendAnimal(a)a.label_belong:setText(a.args["uid"]..lang("translate_364"))local b=a.
args["status"]a.seconds=0 if(b==0)then a.seconds=a.args["begin_time"]+a.proxy.animalConfig["away_time"]-g.timeManager:
getServerTime()else a.seconds=a.args["begin_time"]+a.proxy.animalConfig["exsist_time"]-g.timeManager:getServerTime()end end
function dispose(a)g.timerManager:removeTimer(a.timerId)end end)_R("game/modules/monster/MonsterPanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"MonsterListItem=_RM
"monster.MonsterListItem"MonsterProxy=_RM"monster.MonsterProxy"function ctor(a,b)super.ctor(a,b)local fu=CCFileUtils:sharedFileUtils()if not(fu:isFileExist("jsonUI/UI_yiShou_choose.json")or fu:isFileExist("jsonUI/UI_yiShou_choose.pb"))then a:abortCtor()return end a.proxy=MonsterProxy:ins()a:
regNote()a:initLayout()a.proxy:sendGetAllAnimalRequset(function()a:refresh()end)end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_yiShou_choose")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.scrollView=a.panel:getUIByName(
"ScrollView_bg")a.label_helpTimes=a.panel:getUIByName("Label_helpTimesValue")a.label_helpTimes:setText(" ")a.listView=
ListViewWithBaseCellAdapter:new()a.listView:regUI(a.scrollView,MonsterListItem,170,0,1,200)end function regNote(a
)regNotification(g.noteConst.ANIMAL_REFRESH,a.reOpen,a)end function removeNote(a)removeNotification(g.noteConst.
ANIMAL_REFRESH,a)end function createEventTable(a)local b={}b["Button_close"]=function()a:closeHandler()end b[
"Button_goldCall"]=function()a:goldCallHandler()end return b end function reOpen(a)a.proxy:sendGetAllAnimalRequset(function()
a:refresh()end)end function refresh(a)local b=a.proxy.help_times.."/"..a.proxy.animalConfig["help_time"]a.label_helpTimes:
setText(b)a:addMonsterItem()end function addMonsterItem(a,b)local c=a.proxy.animal a.listView:resetData(c)end function
goldCallHandler(a)a.proxy:sendCreateAnimalRequset()end function clear(a)a:removeNote()a.proxy=nil a.listView:dispose()end _B(
_M,"closeHandler",1098)function getName(a)return g.panelNameConst.monsterPanel end end)_R("game/modules/monster/MonsterProxy"
,function(...)module(...,_SC"BaseProxy",_PS)BattleManager=require("game.manager.BattleManager")_B(_M,"ins",951)function ctor(
a)super.ctor(a)a:initConfig()a:regPush()end function regPush(a)local b=function(b)a:creatMonster(b)end g.network:ins():
regPushCallback(g.netConst.SC_ANIMAL_CREATE_ANIMAL,b)end function creatMonster(a,b)g.moduleManager.open(g.panelNameConst.
monsterAlertPanel,b)end function initConfig(a)a.animalConfig=g.databaseManager.animalConfigReader:getRowById(1)end function
sendGetAllAnimalRequset(a,b)g.network:sendMsg(g.netConst.CS_ANIMAL_GET_ALL_ANIMAL,function(c,d)a:onGetAllAnimalResponse(c,d,b
)end,{})end function onGetAllAnimalResponse(a,b,c,d)a.animal=toarray(b["animal"])a.call_times=b["call_times"]a.help_times=b[
"help_times"]d()end function sendCreateAnimalRequset(a)g.network:sendMsg(g.netConst.CS_ANIMAL_CREATE_ANIMAL,function(b,c)a:
onCreateAnimalResponse(b,c)end,{})end function onCreateAnimalResponse(a,b,c)g.moduleManager.open(g.panelNameConst.
monsterAlertPanel,b)sendNotification(g.noteConst.ANIMAL_REFRESH)end function sendForHelpRequset(a,b)g.network:sendMsg(g.
netConst.CS_ANIMAL_FOR_HELP,function(b,c)a:onForHelpResponse(b,c)end,{id=b})end _B(_M,"onForHelpResponse",103)function
sendAttackRequset(a,b,c)g.network:sendMsg(g.netConst.CS_ANIMAL_ATTACK_ANIMAL,function(b,c)a:onAttackResponse(b,c)end,{b})end
function onAttackResponse(a,b,c)BattleManager:ins():creatFight(3,b)end end)
