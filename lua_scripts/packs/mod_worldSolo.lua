local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/worldSolo/WorldSoloFuncTip",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"
_proxy=nil
function dispose(a)
a._proxy=nil
a:removeTimer()
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a)then
removeNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a)
end
end
function addNoter(a)regNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a.updateRedState,a)end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=WorldSoloProxy:ins()
a:initLayout()
a:updateLayout()
a:addNoter()
a._panel:setScale(0.3)
a._panel:runAction(CCScaleTo:create(0.1,1))
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_gongneng_cell")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true,true,true)
a._btn_cheer=a._panel:getUIByName("Button_zhuwei")
a._btn_rank=a._panel:getUIByName("Button_zhuweibang")
a._btn_message=a._panel:getUIByName("Button_liuyanban")
a._btn_process=a._panel:getUIByName("Button_liucheng")
a._btn_explain=a._panel:getUIByName("Button_explain")
a._lb_time=a._panel:getUIByName("Label_update_time")
a._lb_time:setText("")
a._img_message_red=a._panel:getUIByName("Image_red")
a._img_message_red:setVisible(false)
a._img_cheer_red=a._panel:getUIByName("Image_zhuwei_red")
a._img_cheer_red:setVisible(false)
a._panel:setAnchorPoint(ccp(0,0))
a._panel:setPosition(ccp(20,0))
end
function updateLayout(a)a:initTimer()a:updateRedState()end
function initTimer(a)
a:removeTimer()
local b=function()
a:removeTimer()
a._lb_time:setText(" ")
end
a._lb_time:setText("")
local c,d=a._proxy:checkCanUpdatePower()
a._left_cd=d
if a._left_cd and a._left_cd>0 then
local e=function()
a._left_cd=a._left_cd-1
local b=g.timeUtil:getTimeMinuteString(a._left_cd,true)
a._lb_time:setText(b)
end
a._timer=g.timerManager:addTimer(1,e,b,a._left_cd)
local f=g.timeUtil:getTimeMinuteString(a._left_cd,true)
a._lb_time:setText(f)
end
end
_B(_M,"removeTimer",2568)
function updateRedState(a)a:updateMessageRed()a:updateCheerRed()end
function updateMessageRed(a,b)
if b then
local c=b["data"]
a._img_message_red:setVisible(c)
else
local d=g.worldSoloRedManager._red_states["message"]
a._img_message_red:setVisible(d)
end
end
function updateCheerRed(a,b)
local c=g.mainData.worldSoloData:checkCanCheer()
a._img_cheer_red:setVisible(c)
end
function zhanjiHandler(a)g.moduleManager.open(g.panelNameConst.worldInformationPanel)end
function updatePowerHandler(a)
local b,c=a._proxy:checkCanUpdatePower(true)
if b then
a._proxy:updateFightInfo(function()
a:updateLayout()
end)
end
end
function cheerHandler(a)
if a._proxy:checkCanOpenCheer(true)then
g.moduleManager.open(g.panelNameConst.worldSoloCheerPanel)
end
end
function rankCheerHandler(a)
if a._proxy:checkCanOpenCheerRank(true)then
g.moduleManager.open(g.panelNameConst.worldSoloCheerRankPanel)
end
end
function messageHandler(a)
g.moduleManager.open(g.panelNameConst.msgBoardMsgPanel,{channel=g.msgBoardConst.WORLD_CHANNEL})
end
function processHandler(a)
local b={}
b["id"]=9
g.moduleManager.open(g.panelNameConst.imageIntroductionTagPanel,b)
end
function explainHandler(a)g.moduleManager.open(g.panelNameConst.introductionPanel,12)end
_B(_M,"close",5856)
function createTabEvent(a)
local b={}
b["Button_zhanji"]=function()a:zhanjiHandler()end
b["Button_update"]=function()a:updatePowerHandler()end
b["Button_zhuwei"]=function()a:cheerHandler()end
b["Button_zhuweibang"]=function()a:rankCheerHandler()end
b["Button_liuyanban"]=function()a:messageHandler()end
b["Button_liucheng"]=function()a:processHandler()end
b["Button_explain"]=function()a:explainHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_zhanji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_update"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhuwei"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhuweibang"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_liuyanban"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_liucheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"clickOutSideHandler",1533)
function getName(a)return g.panelNameConst.worldSoloFuncTip end end)
_R("game/modules/worldSolo/WorldSoloProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
SoloConst=_RC"SoloConst"
_normal_round_map=nil
_my_battle_report=nil
_my_cheer_list=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._config=g.databaseManager.soloConfigReader:getConfig()
a._normal_round_map={}
a._normal_round_map[SoloConst.SOLO_STATUS_0]=true
a._normal_round_map[SoloConst.SOLO_STATUS_1]=true
a._normal_round_map[SoloConst.SOLO_STATUS_2]=true
a._normal_round_map[SoloConst.SOLO_STATUS_15]=true
end
function essentialData(a)return{g.mainData.userdata,g.mainData.worldSoloData}end
function _moduleRequestMethodName(a)return g.netConst.CS_LORDWAR_GETLORDINFO end
function parseData(a,b)g.mainData.worldSoloData:parseData(b)end
_B(_M,"getClearMoney",4107)
function getSessionNum(a)return a._config["sess"]end
function checkCanSign(a,b)return g.mainData.worldSoloData:checkCanSign(b)end
function sign(a,b)
if a:checkCanSign(true)then
g.network:sendMsg(a:signMethodName(),
function(c,d)
a:onSign(c,d,b)
end,{})
end
end
function signMethodName(a)return g.netConst.CS_LORDWAR_REGISTER end
function onSign(a,b,c,d)
if b=="ok"then
local e=g.timeManager:getServerTime()
g.mainData.worldSoloData:setRegisterTime(e)
g.alertSuspend:showAlert(lang("legion_battle_sign_suc"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
local f=g.databaseManager.soloConfigReader:getConfig()
local h=f["apply_reward"]
if h then
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
end
d()
sendNotification(g.noteConst.SOLO_SIGN_SUCCESS)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_QUNXIONGZHENGBA_BAOMING})
end
end
function checkIsBattleRound(a,b)return not a._normal_round_map[b]end
function getMyTeamInfoList(a,b)
local c=g.mainData.worldSoloData:getMyTeamList()
if c then
b()
else
g.network:sendMsg(g.netConst.CS_LORDWAR_GET_MYTEAMINFO,
function(a,c)
g.mainData.worldSoloData:setMyTeamList(a)
b()
end,{})
end
end
function checkCanUpdatePower(a,b)
local c=g.mainData.worldSoloData.round
local d=g.mainData.worldSoloData.status
local e=g.mainData.worldSoloData.subRound
if c<=SoloConst.SOLO_STATUS_1 then
if b then
g.alertSuspend:showAlert(lang("translate_159"))
end
return
elseif c==SoloConst.SOLO_STATUS_15 then
if b then
g.alertSuspend:showAlert(lang("translate_160"))
end
return
end
local f=function()
local c=g.mainData.worldSoloData:getPowerUpdateTime()
local d=g.timeManager:getServerTime()
if c>0 then
local e=a._config["update_cd"]
if c+e>=d then
if b then
g.alertSuspend:showAlert(lang("solo_update_power_in_cd"))
end
return false,c+e-d
else
return true,0
end
else
return true,0
end
end
local h=function()
local a=g.mainData.worldSoloData:getRegisterTime()
if not a or a<=0 then
return false
else
return true
end
end
local i=function()
local d=c+1
if d>SoloConst.SOLO_STATUS_14 then
return f()
end
if a:checkIsBattleRound(d)then
local e=g.timeManager:getServerTime()
local h=g.mainData.worldSoloData.statusTimeMap[d]
local i=a._config["no_update"]
if e<h and h-e<i then
if b then
g.alertSuspend:showAlert(a._config["no_update_tips"])
end
return false,0
else
return f()
end
else
return f()
end
end
if c<=SoloConst.SOLO_STATUS_2 or c==SoloConst.SOLO_STATUS_3 or c==SoloConst.SOLO_STATUS_9 then
if h()then
return i()
else
if b then
g.alertSuspend:showAlert(lang("translate_161"))
end
return false,0
end
end
if c==SoloConst.SOLO_STATUS_8 then
if d>=SoloConst.FIGHTEND then
local j=g.mainData.worldMainBattleData:checkMeIsInTeam(32)
if j then
return i()
else
if b then
g.alertSuspend:showAlert(lang("translate_162"))
end
return false,0
end
end
end
local k=g.mainData.worldMainBattleData:getStepByRound(c-1)
local l=g.mainData.worldMainBattleData:checkMeIsInTeam(k)
if not l then
if b then
g.alertSuspend:showAlert(lang("translate_162"))
end
return false,0
end
local m=function(b)
local c=g.timeManager:getServerTime()
local d=g.mainData.worldMainBattleData.statusTimeMap[b]
if c>=d then
for e=1,5 do
if c<d+a._config["promotion_time"]*e then
return e-1
end
end
end
end
if a:checkIsBattleRound(c)then
if d<SoloConst.FIGHTEND then
local n=g.timeManager:getServerTime()
local o=g.mainData.worldMainBattleData.statusTimeMap[c]
local p=a._config["no_update"]
local q=a._config["promotion_time"]*(e+1)
local r=m(c)
if r and r>0 and r>e then
if b then
g.alertSuspend:showAlert(lang("solo_in_battle_time_update_tip"))
end
return false,0
end
local s=o+q
if s-n<p then
if b then
g.alertSuspend:showAlert(lang("translate_840"))
end
return false,0
else
return f()
end
end
end
return i()
end
_B(_M,"updateFightInfoMethodName",318,"updateFightInfo",4211)
function onUpdateFightInfo(a,b,c,d)
if b.update=="ok"then
g.alertSuspend:showAlert(lang("ui_2413"))
local e=b["time"]
g.mainData.worldSoloData:setPowerUpdateTime(e)
d()
end
end
function checkCanOpenCheer(a,b)
local c=g.mainData.worldSoloData.round
local d=g.mainData.worldSoloData.status
if c<=SoloConst.SOLO_STATUS_1 then
if b then
g.alertSuspend:showAlert(lang("translate_163"))
end
return
elseif c==SoloConst.SOLO_STATUS_15 then
if b then
g.alertSuspend:showAlert(lang("solo_have_ended"))
end
return
elseif c>=SoloConst.SOLO_STATUS_3 and c<=SoloConst.SOLO_STATUS_14 then
if c==SoloConst.SOLO_STATUS_3 or c==SoloConst.SOLO_STATUS_9 then
if d>=SoloConst.DONE then
return true
end
else
return true
end
end
if b then
g.alertSuspend:showAlert(lang("solo_not_in_cheer_time"))
end
end
function getMyBattleReport(a)return a._my_battle_report end
function getNameByRound(a,b,c)
local d=""
local e=""
local f=""
if c==SoloConst.WIN then
d=lang("ui_1663")
f=lang("ui_1663")
else
d=lang("ui_1664")
f=lang("ui_1664")
end
if b>=SoloConst.SOLO_STATUS_9 then
d=string.format("%s%s",lang("ui_2206"),d)
else
d=string.format("%s%s",lang("translate_119"),d)
end
if b==SoloConst.SOLO_STATUS_3 then
return string.format("%s/%s",lang("ui_1631"),f),d
elseif b==SoloConst.SOLO_STATUS_9 then
return string.format("%s/%s",lang("translate_164"),f),d
elseif b==SoloConst.SOLO_STATUS_4 or b==SoloConst.SOLO_STATUS_10 then
return d,lang("translate_165")
elseif b==SoloConst.SOLO_STATUS_5 or b==SoloConst.SOLO_STATUS_11 then
return d,lang("translate_166")
elseif b==SoloConst.SOLO_STATUS_6 or b==SoloConst.SOLO_STATUS_12 then
return d,lang("translate_167")
elseif b==SoloConst.SOLO_STATUS_7 or b==SoloConst.SOLO_STATUS_13 then
return d,lang("ui_4856")
elseif b==SoloConst.SOLO_STATUS_8 or b==SoloConst.SOLO_STATUS_14 then
return d,lang("translate_169")
end
end
function handlerBattleReport(a,b)
a._my_battle_report={}
if not b then
return
end
local c=function(a)
local b={}
local c=a["atk"]
local d=a["def"]
local e=true
local f=d
if c["pid"]then
e=false
f=c
end
b["enemy_info"]=f
b["replyId"]=a["replyId"]
b["teamType"]=a["teamType"]
local g=nil
if e and a["res"]then
g=true
end
if not e and not a["res"]then
g=true
end
local h=0
local i=0
if g then
h=1
else
i=1
end
b["is_win"]=g
b["win_num"]=h
b["lose_num"]=i
b["is_atk"]=e
return b
end
local d={}
for e,f in pairs(b)do
e=tonumber(e)
if e==SoloConst.SOLO_STATUS_3 or e==SoloConst.SOLO_STATUS_9 then
for g,h in pairs(f)do
local i=c(h)
i["round"]=e
i["subRound"]=g
table.insert(d,i)
end
else
local j={}
for k,l in pairs(f)do
if not j["enemy_info"]then
j=c(l)
j["round"]=e
j["subRound"]=k
table.insert(d,j)
else
local m=j["lose_num"]
local n=j["win_num"]
local o=true
if l["atk"]["pid"]then
o=false
end
local p=nil
if o and l["res"]then
p=true
end
if not o and not l["res"]then
p=true
end
if p then
j["win_num"]=n+1
else
j["lose_num"]=m+1
end
end
end
if j["win_num"]>j["lose_num"]then
j["is_win"]=true
else
j["is_win"]=false
end
end
end
local q=function(a,b)
if a["round"]==b["round"]then
return a["subRound"]>b["subRound"]
else
return a["round"]>b["round"]
end
end
table.sort(d,q)
a._my_battle_report=d
end
function sendGetMyBattleReport(a,b)
g.network:sendMsg(g.netConst.CS_LORDWAR_GET_MYRECORD,
function(c,d)
a:handlerBattleReport(c)
if b then
b()
end
end,
{})
end
function setMyCheerList(a,b)a._my_cheer_list=b end
function getMyCheerList(a)return a._my_cheer_list end
function handlerCheerList(a,b)
local c={}
for d,e in pairs(b)do
d=tonumber(d)
for f,g in pairs(e)do
local h={}
for i,j in pairs(g)do
h[i]=j
end
h["round"]=d
table.insert(c,h)
end
end
local k=function(a,b)
return a["round"]>b["round"]
end
table.sort(c,k)
a:setMyCheerList(c)
end
function sendGetHaveCheerData(a,b)
g.network:sendMsg(g.netConst.CS_LORDWAR_GET_MYSUPPORT,
function(c,d)
a:handlerCheerList(c)
if b then
b()
end
end,
{})
end
function checkCanOpenCheerRank(a,b)
local c=g.mainData.worldSoloData:getRound()
local d=g.mainData.worldSoloData.status
if c<=SoloConst.SOLO_STATUS_1 then
if b then
g.alertSuspend:showAlert(lang("translate_163"))
end
return
elseif c==SoloConst.SOLO_STATUS_15 then
if b then
g.alertSuspend:showAlert(lang("solo_have_ended"))
end
return
end
if c==SoloConst.SOLO_STATUS_4 or c==SoloConst.SOLO_STATUS_10 then
if d>=SoloConst.REWARDEND then
return true
end
end
if c>=SoloConst.SOLO_STATUS_5 and c<=SoloConst.SOLO_STATUS_8 then
return true
elseif c>=SoloConst.SOLO_STATUS_11 and c<=SoloConst.SOLO_STATUS_14 then
return true
end
if b then
g.alertSuspend:showAlert(lang("solo_cannot_open_cheer_rank"))
end
end
function enterLordwar(a,b)
g.network:sendMsg("lordwar.enterLordwar",function(c,d)a:onEnterLordwar(c,d,b)end,{})
end
_B(_M,"onEnterLordwar",1385)
function leaveLordwar(a,b)
g.network:sendMsg("lordwar.leaveLordwar",function(c,d)a:onLeaveLordwar(c,d,b)end,{})
end
_B(_M,"onLeaveLordwar",1385) end)
_R("game/modules/worldSolo/WorldSoloRedManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil
_B(_M,"ins",951,"dispose",167)
function removeNoter(a)
removeNotification(g.noteConst.MSGBOARD_WORLDSOLO_REDP,a)
removeNotification(g.noteConst.SOLO_CHEER_SUCCESS,a)
removeNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a)
removeNotification(g.noteConst.SOLO_STATUS_CHANGE,a)
removeNotification(g.noteConst.SOLO_MOBAI_SUCCESS,a)
removeNotification(g.noteConst.SOLO_SIGN_SUCCESS,a)
end
_B(_M,"ctor",960)
function addNoter(a)
regNotification(g.noteConst.MSGBOARD_WORLDSOLO_REDP,a.updateMessageRed,a)
regNotification(g.noteConst.SOLO_CHEER_SUCCESS,a.updateRedState,a)
regNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a.updateRedState,a)
regNotification(g.noteConst.SOLO_STATUS_CHANGE,a.updateRedState,a)
regNotification(g.noteConst.SOLO_MOBAI_SUCCESS,a.updateRedState,a)
regNotification(g.noteConst.SOLO_SIGN_SUCCESS,a.updateRedState,a)
end
function updateMessageRed(a,b)
local c=b["data"]
local d="message"
local e=c
a._red_states[d]=e
a:updateRedState()
end
function getShowRed(a)
local b=false
for c,d in pairs(a._red_states)do
b=b or d
end
return b
end
function updateRedState(a,b)
local c=g.mainData.worldSoloData:checkCanCheer()
local d=g.mainData.worldSoloData:checkCanMobai()
local e=g.mainData.worldSoloData:checkCanSign()
local f=a:getShowRed()
local h=c or d or e or f
local i=g.mainData.worldSoloData:checkIsInOpenTime()
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,
{key=g.menuConst.MAIN_MENU_QUNXIONGZHENGBA,isShow=h,isAct=true,isOpen=i})
sendNotification(g.noteConst.NOTE_SOLO_FUNC_RED,{isShow=h})
end end)
_R("game/modules/worldSolo/WorldSoloScene",function()return function(...) module(...,_SU"BaseScene",_PS)WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"WorldSoloMobaiUI=_RM"worldSolo.mobai.WorldSoloMobaiUI"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"WorldSoloServerCell=_RM"worldSolo.WorldSoloServerCell"MsgBoardProxy=_RM("worldSolo.components.msgBoard.MsgBoardProxy"):ins()SoloConst=_RC"SoloConst"UIEffectUtil=require"ui.UIEffectUtil"
function dispose(a)a:_removeNoter()if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a:removeMobaiLayer()a:removeRes()MsgBoardProxy:leave()a.proxy:leaveLordwar()super.dispose(a)end
function _addNoter(a)regNotification(g.noteConst.SOLO_STATUS_CHANGE,a.soloStatus,a)regNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a.updateFuncRed,a)regNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a.updateBattleRound,a)regNotification(g.noteConst.SOLO_MOBAI_SUCCESS,a.updateMobaiRed,a)regNotification(g.noteConst.SOLO_SIGN_SUCCESS,a.updateMobaiRed,a)end
function _removeNoter(a)if hasNotification(g.noteConst.SOLO_STATUS_CHANGE,a)then removeNotification(g.noteConst.SOLO_STATUS_CHANGE,a)end if hasNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a)then removeNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a)end if hasNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a)then removeNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a)end if hasNotification(g.noteConst.SOLO_MOBAI_SUCCESS,a)then removeNotification(g.noteConst.SOLO_MOBAI_SUCCESS,a)end if hasNotification(g.noteConst.SOLO_SIGN_SUCCESS,a)then removeNotification(g.noteConst.SOLO_SIGN_SUCCESS,a)end end
function removeRes(a)g.assetManager:removeRes"common/kuafuTX_jingjichangmobai_1"g.assetManager:removeRes"common/kuafuTX_jingjichangmobai_2"g.assetManager:removeRes"common/kuafuTX_biwubaoming"g.assetManager:removeRes"common/qunxiongzhengbaTX_1"g.assetManager:removeRes"common/qunxiongzhengbaTX_2"g.assetManager:removeRes"common/qunxiongzhengbaTX_sheng"g.assetManager:removeRes"common/qunxiongzhengbaTX_guanjun_1"g.assetManager:removeRes"common/qunxiongzhengbaTX_guanjun_2"end
function loadRes(a)g.assetManager:loadRes"common/kuafuTX_jingjichangmobai_1"g.assetManager:loadRes"common/kuafuTX_jingjichangmobai_2"g.assetManager:loadRes"common/kuafuTX_biwubaoming"g.assetManager:loadRes"common/qunxiongzhengbaTX_1"g.assetManager:loadRes"common/qunxiongzhengbaTX_2"g.assetManager:loadRes"common/qunxiongzhengbaTX_sheng"g.assetManager:loadRes"common/qunxiongzhengbaTX_guanjun_1"g.assetManager:loadRes"common/qunxiongzhengbaTX_guanjun_2"end
function ctor(a,b,c)super.ctor(a,b,c)a:loadRes()a.proxy=WorldSoloProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)a:_addNoter()a:_initLayout()a:soloStatus()a:updateFuncRed()a.proxy:getMyTeamInfoList(function()a:updateServerList()end)a:sceneReady()a.proxy:enterLordwar()MsgBoardProxy:checkDataAvialable(function()end)end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_legend_of_empire_main"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.lb_name=a.panel:getUIByName"Label_name"a.lb_timer_note=a.panel:getUIByName"Label_begin"a.lb_lessTimer=a.panel:getUIByName"Label_begin_time"a.lb_state=a.panel:getUIByName"Label_state"a.lb_name:setText(a.proxy:getSessionNum())g.util.addLabelStroke(a.lb_name,ccc3(0x5e,0x13,0x00))g.util.addLabelStroke(a.lb_state,ccc3(0,0,0))g.util.addLabelStroke(a.lb_lessTimer,ccc3(0,0,0))g.util.addLabelStroke(a.lb_timer_note,ccc3(0,0,0))a._btn_in_server=a.panel:getUIByName"Button_server_review"a._btn_out_server=a.panel:getUIByName"Button_elseServer_review"a._btn_func=a.panel:getUIByName"Button_function"a._btn_in_server:setVisible(false)a._btn_out_server:setVisible(false)a._btn_func:enableTitleStroke(ccc3(0,0,0),1,true)a._btn_func:setTitleOffsetPosition(ccp(0,3))a._btn_server_open=a.panel:getUIByName"Button_open"a._btn_server_close=a.panel:getUIByName"Button_put"a._img_server=a.panel:getUIByName"Image_severBg"a._btn_server_open:setVisible(false)a._img_func_red=a.panel:getUIByName"Image_red"a._img_func_red:setVisible(false)local b=a.panel:getUIByName"ListView_show"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,WorldSoloServerCell,30)a._battle_effect=UIEffectUtil:playArmature("kuafuTX_biwubaoming",nil,ccp(568,320),0,a.panel)local c=a.panel:getUIByName"Panel_top"local d=ccp(a.lb_name:getPosition())local e=a.lb_name:getParent():convertToWorldSpace(d)e=a.panel:convertToNodeSpace(e)UIEffectUtil:playArmature("qunxiongzhengbaTX_1",nil,ccp(568,-205),0,c)a._battle_effect_word=UIEffectUtil:playArmature("qunxiongzhengbaTX_2",nil,ccp(568,320),0,a.panel)a._btn_server_open:setVisible(true)a._img_server:setVisible(false)a._btn_barrage=a.panel:getUIByName"Button_barrage"a._btn_barrage:setVisible(false)a._img_mobai_red=a.panel:getUIByName"Image_function_red"a._img_mobai_red:setVisible(false)end
function updateBattleRound(a,b)local c=b.data if c.subRound==5 then a:_initTime()if c.round==SoloConst.SOLO_STATUS_8 then a._btn_in_server:setVisible(true)end end end
function soloStatus(a)a._status=g.mainData.worldSoloData.round local b=lang"solo_zyl_1"local c=true local d=true local e=false local f=""local h=""local i=false if a._status==SoloConst.SOLO_STATUS_0 or a._status==SoloConst.SOLO_STATUS_15 then f=lang"solo_end_tip"if a._status==SoloConst.SOLO_STATUS_0 then d=false e=true h=lang"solo_zyl_2"else d=true e=false end c=true b=lang"solo_mobai_winner"elseif a._status==SoloConst.SOLO_STATUS_1 then c=false e=true d=false h=lang"solo_zyl_2"b=lang"solo_mobai_winner"elseif a._status==SoloConst.SOLO_STATUS_2 then e=true d=false h=lang"solo_zyl_3"i=true elseif a._status==SoloConst.SOLO_STATUS_3 then c=false f=lang"solo_zyl_4"elseif a._status==SoloConst.SOLO_STATUS_4 then f=lang"solo_zyl_5"elseif a._status==SoloConst.SOLO_STATUS_5 then f=lang"solo_zyl_6"elseif a._status==SoloConst.SOLO_STATUS_6 then f=lang"solo_zyl_7"elseif a._status==SoloConst.SOLO_STATUS_7 then f=lang"solo_zyl_8"elseif a._status==SoloConst.SOLO_STATUS_8 then f=lang"solo_zyl_9"elseif a._status==SoloConst.SOLO_STATUS_9 then c=false f=lang"solo_zyl_10"elseif a._status==SoloConst.SOLO_STATUS_10 then f=lang"solo_zyl_11"elseif a._status==SoloConst.SOLO_STATUS_11 then f=lang"solo_zyl_12"elseif a._status==SoloConst.SOLO_STATUS_12 then f=lang"solo_zyl_13"elseif a._status==SoloConst.SOLO_STATUS_13 then f=lang"solo_zyl_14"elseif a._status==SoloConst.SOLO_STATUS_14 then f=lang"solo_zyl_15"else end a.lb_state:setVisible(d)a.lb_state:setText(f)a.lb_timer_note:setVisible(e)a.lb_timer_note:setText(h)a.lb_lessTimer:setVisible(e)a._btn_func:setVisible(c)a._btn_func:setTitleText(b)if i then a:updateSignLayer()else if c then g.util:shader(a._btn_func,0,true)a._btn_func:setTouchEnabled(true)end end a:updateReportLayer()a:updateMoBaiLayer()a:_initTime()end
function updateServerList(a)local b=g.mainData.worldSoloData:getMyTeamList()or{}a._list_adapter:resetData(b)end
function updateMoBaiLayer(a)if a._status==SoloConst.SOLO_STATUS_0 or a._status==SoloConst.SOLO_STATUS_15 then if a.proxy:getSessionNum()>1 then a:initMobaiLayer()else if a._status==SoloConst.SOLO_STATUS_15 then a:initMobaiLayer()else a._btn_func:setVisible(false)a:removeMobaiLayer()end end else a._mobai_need_delay=true a:removeMobaiLayer()end a:updateMobaiRed()end
function initMobaiLayer(a)a:removeMobaiLayer()math.randomseed(os.clock())local b=0 a._mobai_layer=WorldSoloMobaiUI:new()a._mobai_layer:setDelayTime(b)local c=a.panel:getUIByName"Panel_mobai_position"c:setZOrder(-1)c:addChild(a._mobai_layer)if a._battle_effect then a._battle_effect:removeFromParentAndCleanup(true)end a._battle_effect=nil if a._battle_effect_word then a._battle_effect_word:removeFromParentAndCleanup(true)end a._battle_effect_word=nil a._mobai_need_delay=nil end
function removeMobaiLayer(a)if a._mobai_layer then a._mobai_layer:dispose()a._mobai_layer:removeFromParentAndCleanup(true)end a._mobai_layer=nil end
function updateSignLayer(a)local b=g.mainData.worldSoloData:getRegisterTime()if b and b>0 then a._btn_func:setTitleText(lang"solo_zyl_16")a._btn_func:setTouchEnabled(false)g.util:shader(a._btn_func,1,true)else a._btn_func:setTitleText(lang"solo_zyl_17")a._btn_func:setTouchEnabled(true)g.util:shader(a._btn_func,0,true)end end
function updateReportLayer(a)local b=false local c=false if a._status>=SoloConst.SOLO_STATUS_9 then b=true elseif a._status==SoloConst.SOLO_STATUS_8 then if g.mainData.worldSoloData.subRound==5 then b=true end end if a._status==SoloConst.SOLO_STATUS_0 or a._status==SoloConst.SOLO_STATUS_1 or a._status==SoloConst.SOLO_STATUS_15 then if a.proxy:getSessionNum()==1 then if a._status==SoloConst.SOLO_STATUS_15 then c=true b=true end else c=true b=true end end a._btn_in_server:setVisible(b)a._btn_out_server:setVisible(c)end
function updateFuncRed(a,b)local c=g.mainData.worldSoloData:checkCanCheer()a._img_func_red:setVisible(c)if not c then local d=g.worldSoloRedManager:getShowRed()a._img_func_red:setVisible(d)end a:updateMobaiRed()end
function updateMobaiRed(a,b)local c=g.mainData.worldSoloData:checkCanMobai()local d=g.mainData.worldSoloData:checkCanSign()local e=g.mainData.worldSoloData:checkCanCheer()a._img_mobai_red:setVisible(d or c or e)end
_B(_M,"_initTime",5850,"_lessTimerChangeFunc",2183,"_lessTimerComplete",1071)
function getLessTime(a)local b=false local c=true local d=a.lb_state:getStringValue()or""local e=""local f=g.timeManager:getServerTime()local h=g.mainData.worldSoloData:getLessTime()if a._status==SoloConst.SOLO_STATUS_0 or a._status==SoloConst.SOLO_STATUS_1 then e=lang"solo_zyl_2"h=g.mainData.worldSoloData.sign_begin-f elseif a._status==SoloConst.SOLO_STATUS_2 then local i=g.mainData.worldSoloData.sign_begin local j=g.mainData.worldSoloData.sign_end local k=g.databaseManager.soloConfigReader:getSignLastTime()if i+k-f>0 then e=lang"solo_zyl_18"h=i+k-f else e=lang"solo_zyl_19"h=j-f a._btn_func:setVisible(false)end elseif a._status==SoloConst.SOLO_STATUS_3 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_46"a._btn_func:setVisible(true)else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_15 then h=0 c=false b=true elseif a._status==SoloConst.SOLO_STATUS_4 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_20"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_5 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_21"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_6 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_22"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_7 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_23"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_8 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_24"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_9 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_25"a._btn_func:setVisible(true)else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_10 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_26"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_11 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_27"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_12 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_28"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_13 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_29"else c=false b=true end elseif a._status==SoloConst.SOLO_STATUS_14 then if g.mainData.worldSoloData.status>=SoloConst.FIGHTEND then e=lang"solo_zyl_30"else c=false b=true end else c=false b=true end a.lb_state:setVisible(b)a.lb_state:setText(d)a.lb_timer_note:setVisible(c)a.lb_timer_note:setText(e)a.lb_lessTimer:setVisible(c)return h end
function shopHandler(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_SOLO)end
function inServerHandler(a)g.moduleManager.open(g.sceneNameConst.worldMainBattleScene2,{isShow=true,round=SoloConst.SOLO_STATUS_8},true)end
function outServerHandler(a)g.moduleManager.open(g.sceneNameConst.worldMainBattleScene2,{isShow=true,round=SoloConst.SOLO_STATUS_14},true)end
function funcHandler(a)if a._status==SoloConst.SOLO_STATUS_2 then a.proxy:sign(function()a:updateSignLayer()end)elseif a._status==SoloConst.SOLO_STATUS_0 or a._status==SoloConst.SOLO_STATUS_15 then local b=g.mainData.worldSoloData:getTopsUser()if b and#b>0 then g.moduleManager.open(g.panelNameConst.worldSoloMobaiSelectPanel)end else g.moduleManager.open(g.sceneNameConst.worldMainBattleScene,{round=a._status},true)end end
_B(_M,"closeServerHandler",6339,"openServerHandler",3774)
function createTabEvent(a)local b={}b.Button_return=function()g.moduleManager.backScene()end b.Button_shop=function()a:shopHandler()end b.Button_reward_preview=function()g.moduleManager.open(g.panelNameConst.soloRewardButtonTip)end b.Button_server_review=function()a:inServerHandler()end b.Button_elseServer_review=function()a:outServerHandler()end b.Button_gongneng=function()g.moduleManager.open(g.panelNameConst.worldSoloFuncTip)end b.Button_function=function()a:funcHandler()end b.Button_put=function()a:closeServerHandler()end b.Button_open=function()a:openServerHandler()end return b end
function createTabSound(a)local b={}b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reward_preview=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_server_review=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_elseServer_review=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gongneng=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_function=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_put=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_open=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"backScene",220)
function getName(a)return g.sceneNameConst.worldSoloScene end
if not _patchedRecheck5WorldSoloV1 then _patchedRecheck5WorldSoloV1=true local c=dataReady function dataReady(a,...)if a._isDisposed or tolua.isnull(a)then return end local b=g.mainData and g.mainData.worldSoloData if type(b)=="table"then b.round=tonumber(b.round)or 0 b.subRound=tonumber(b.subRound)or 0 b.status=tonumber(b.status)or 0 b.sign_begin=tonumber(b.sign_begin)or 0 b.sign_end=tonumber(b.sign_end)or 0 end return c(a,...)end local d=soloStatus function soloStatus(a,...)if a._isDisposed or tolua.isnull(a)or not a.lb_state then return end local b=g.mainData and g.mainData.worldSoloData if type(b)=="table"then b.round=tonumber(b.round)or 0 b.subRound=tonumber(b.subRound)or 0 b.status=tonumber(b.status)or 0 b.sign_begin=tonumber(b.sign_begin)or 0 b.sign_end=tonumber(b.sign_end)or 0 end return d(a,...)end local b=getLessTime function getLessTime(a,...)local c,d=pcall(b,a,...)if c and type(d)=="number"then return math.max(d,0)end return 0 end end end end,true)
_R("game/modules/worldSolo/WorldSoloServerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",954,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_sever_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_index=a._panel:getUIByName("Label_id")
a._lb_server=a._panel:getUIByName("Label_sever")
g.util.addLabelStroke(a._lb_index,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_server,ccc3(0,0,0))
end
_B(_M,"setData",3636,"updateCell",3290) end)
_R("game/modules/worldSolo/ads/WorldSoloAdsPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldMainBattleProxy=_RM"worldSolo.components.worldMainBattle.WorldMainBattleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloAdsUserCell=_RM"worldSolo.ads.WorldSoloAdsUserCell"
SoloConst=_RC"SoloConst"
_proxy=nil
_data=nil
_show_round=nil
function dispose(a)
a._user_data=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
if a._head_frame then
a._head_frame:dispose()
a._head_frame:removeFromParentAndCleanup(true)
end
a._head_frame=nil
a._proxy=nil
a._data=nil
a._show_round=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._user_data=c
a._proxy=WorldMainBattleProxy:ins()
a:initLayout()
a:updateLayout()
a:setOutSideClose(true,false,true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_advertisement")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,WorldSoloAdsUserCell,110,20)
local c=a._panel:getUIByName("Button_confirm")
c:enableTitleStroke(ccc3(0,0,0),1,true)
a._lb_title=a._panel:getUIByName("Label_title")
a._lb_top_name=a._panel:getUIByName("Label_name")
a._panel_top=a._panel:getUIByName("Panel_champion")
end
function updateLayout(a)
local b=false
local c=g.mainData.worldMainBattleData.round
local d=g.mainData.worldMainBattleData.status
local e=g.mainData.worldMainBattleData.groupWin or{}
local f=c
if d<SoloConst.FIGHTEND then
f=c-1
end
local h=a._proxy:getUserDataByRound(e,f)
a._lb_title:setText(a:getTitle(f))
a._show_round=f
if not h then
return
end
a._data=h
if#a._data>1 then
a._list_adapter:resetData(a._data)
a._panel_top:setVisible(false)
else
a:updateTopLayout()
a._panel_top:setVisible(true)
end
end
function updateTopLayout(a)
local b=a._data[1]
if not b then
return
end
local c=string.format("%s %s",(b["uname"]or" "),(b["serverName"]or""))
a._lb_top_name:setText(c)
local d=b["pid"]
local e=b["utid"]
local f=b["quality"]
local h=b["dress_id"]
local i=b["avatar_id"]or 0
local j=a._panel:getUIByName("Image_head")
local k=string.format("%s_%s_%s","world_solo_ads_user_head",d,e)
local l=g.userHeadManager:getUserHead(d,nil,100,100,e,k,f,h)
j:addNode(l)
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(i,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
j:addChild(a._head_frame)
end
function getTitle(a,b)
local c=lang("translate_119")
if b>=SoloConst.SOLO_STATUS_9 then
c=lang("ui_2206")
end
local d=""
if b==SoloConst.SOLO_STATUS_3 or b==SoloConst.SOLO_STATUS_9 then
d=lang("translate_121")
elseif b==SoloConst.SOLO_STATUS_4 or b==SoloConst.SOLO_STATUS_10 then
d=lang("ui_2448")
elseif b==SoloConst.SOLO_STATUS_5 or b==SoloConst.SOLO_STATUS_11 then
d=lang("ui_1619")
elseif b==SoloConst.SOLO_STATUS_6 or b==SoloConst.SOLO_STATUS_12 then
d=lang("translate_123")
elseif b==SoloConst.SOLO_STATUS_7 or b==SoloConst.SOLO_STATUS_13 then
d=lang("translate_839")
elseif b==SoloConst.SOLO_STATUS_8 or b==SoloConst.SOLO_STATUS_14 then
d=lang("translate_125")
end
return string.format("%s%s%s",c,d,lang("translate_126"))
end
function close(a)
a._proxy:sendAdInfo(a._show_round)
a:removeFromParentAndCleanup(true)
super.close(a)
end
_B(_M,"createEventTab",2613,"createTabSound",1933)
function getName(a)return g.panelNameConst.worldSoloAdsPanel end end)
_R("game/modules/worldSolo/ads/WorldSoloAdsUserCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
_panel=nil
_proxy=nil
_B(_M,"dispose",3150,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=WorldSoloCheerProxy:ins()
a._panel=g.baseJsonUI:new("UI_legend_of_empire_advertisement_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_icon_bg=a._panel:getUIByName("Image_head")
a._lb_name=a._panel:getUIByName("Label_name")
end
_B(_M,"setData",4136)
function updateCell(a)
if not a._data then
return
end
local b=string.format("%s %s",(a._data["uname"]or" "),(a._data["serverName"]or""))
a._lb_name:setText(b)
local c=a._data["quality"]or 0
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a._lb_name:setColor(d)
end
function setUserHead(a)
local b=a._data.pid
local c=a._data.utid
if a and b and c then
a._note_head_icon=string.format("%s_%s_%s","world_solo_ads_user_head",b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local d=a._data["quality"]
local e=a._data["dress_id"]
local f=g.userHeadManager:getUserHead(b,nil,90,90,c,a._note_head_icon,d,e)
a:addUserHead(f)
end
local h=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(h,90)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2,"createEventTable",533,"createTabSound",533) end)
_R("game/modules/worldSolo/components/battleStatus/WorldSoloBattleStatusCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WIN_LOSE_IMG={"jsonUI/publicSource/word/public_word_sheng.png","jsonUI/publicSource/word/public_word_bai.png"}
WorldSoloHeroIcon=_RM"worldSolo.components.worldMainBattle.WorldSoloHeroIcon"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_zhanbao_cell")
a:addChild(a.panel)
a.img_win=a.panel:getUIByName("Image_tag1")
a.img_lose=a.panel:getUIByName("Image_tag2")
a.img_win_head=a.panel:getUIByName("Image_frame1")
a.img_lose_head=a.panel:getUIByName("Image_frame2")
a.img_win_name=a.panel:getUIByName("Label_player1")
a.img_lose_name=a.panel:getUIByName("Label_player2")
a.head_win=WorldSoloHeroIcon:new()
a.head_win:setAnchorPoint(ccp(0.5,0.5))
a.img_win_head:addChild(a.head_win)
a.head_lose=WorldSoloHeroIcon:new()
a.head_lose:setAnchorPoint(ccp(0.5,0.5))
a.img_lose_head:addChild(a.head_lose)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.img_win_name,ccc3(0,0,0))
g.util.addLabelStroke(a.img_lose_name,ccc3(0,0,0))
end
function setData(a,b,c)
super.setData(a,b)
a._data=b
local d=b["atk"]
local e=b["def"]
local f=b["res"]
a.img_win_name:setText(d.uname)
a.img_lose_name:setText(e.uname)
local h=d["quality"]or 1
local i=ccc3(g.qualityColourConst.getColourByQualityId(h))
a.img_win_name:setColor(i)
local j=g.util:getColorBgPathByQuality(h)
a.img_win_head:loadTexture(j)
h=e["quality"]or 1
i=ccc3(g.qualityColourConst.getColourByQualityId(h))
a.img_lose_name:setColor(i)
j=g.util:getColorBgPathByQuality(h)
a.img_lose_head:loadTexture(j)
if f then
a.img_win:loadTexture(WIN_LOSE_IMG[1])
a.img_lose:loadTexture(WIN_LOSE_IMG[2])
else
a.img_win:loadTexture(WIN_LOSE_IMG[2])
a.img_lose:loadTexture(WIN_LOSE_IMG[1])
end
a.head_win:setData(d,100,0)
a.head_lose:setData(e,100,0)
a.head_win:showAvatar(true)
a.head_lose:showAvatar(true)
end
function createTabEvent(a)
local b={}
b["Button_look_zhanbao"]=function()g.battleManager:playFightReport({fightReportId=a._data["replyId"]})end
return b
end
_B(_M,"createTabSound",1956,"dispose",964) end)
_R("game/modules/worldSolo/components/battleStatus/WorldSoloBattleStatusPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloBattleStatusCell=_RM"worldSolo.components.battleStatus.WorldSoloBattleStatusCell"
WorldSoloBattleStatusProxy=_RM"worldSolo.components.battleStatus.WorldSoloBattleStatusProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=WorldSoloBattleStatusProxy:ins()
a.teamType=c.teamType
a._is_show=c.is_show
a._show_round=c.show_round
a.proxy:setIsShowRound(a._is_show)
a.proxy:setShowRound(a._show_round)
a._order_info=c.order_info
a.proxy.moduleRequestArgs={c.round,c.teamType,c.serverId1,c.uid1,c.serverId2,c.uid2}
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:_initLayout()
a:_initListView()
if a._order_info then
a:setOrderData()
else
a:_setData()
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_zhanbao")
a:addWidget(a.panel)
a.lb_title=a.panel:getUIByName("Label_title")
a.listview=a.panel:getUIByName("ListView_show")
a.lb_name1=a.panel:getUIByName("Label_player1")
a.lb_name2=a.panel:getUIByName("Label_player2")
a.lb_score=a.panel:getUIByName("Label_score")
g.util.addLabelStroke(a.lb_title,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_name1,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_name2,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_score,ccc3(0,0,0))
a:setOutSideClose(true)
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,WorldSoloBattleStatusCell,177,5,1,770,8)
end
function _setData(a)
local b,c,d=a.proxy:getTitleInfo(a.teamType)
a.lb_name1:setText(b)
a.lb_name2:setText(c)
a.lb_score:setText(d)
a._listViewAdapter:resetData(a.proxy:getCellInfo(a.teamType))
end
function setOrderData(a)
a.lb_name1:setText(a._order_info["name1"])
a.lb_name2:setText(a._order_info["name2"])
a.lb_score:setText(a._order_info["score"])
local b=a.proxy:getListDataByData(a._order_info["list_data"])or{}
a._listViewAdapter:resetData(b)
end
function dispose(a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
a.teamType=nil
a.proxy:setShowRound(nil)
a.proxy:setIsShowRound(nil)
a.proxy=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.worldSoloBattleStatusPanel end end)
_R("game/modules/worldSolo/components/battleStatus/WorldSoloBattleStatusProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
SoloConst=_RC"SoloConst"
playerMap=nil
playerTb=nil
_is_show_round=nil
_show_round=nil
_B(_M,"ins",951)
function ctor(a,b)super.ctor(a)a.moduleRequestArgs={}end
function essentialData(a)
if not g.mainData.worldSoloData:checkIsEnd()then
return{g.mainData.worldMainBattleData}
else
return{}
end
end
function setIsShowRound(a,b)a._is_show_round=b end
function getIsShowRound(a)return a._is_show_round end
function setShowRound(a,b)a._show_round=b end
function getShowRound(a)return a._show_round end
_B(_M,"_moduleRequestMethodName",317)
function _moduleRequestArgs(a)return a.moduleRequestArgs end
function parseData(a,b)
a.playerMap={}
a.playerTb=b
for c,d in ipairs(b)do
if a.playerMap[d.atk.serverId..d.atk.pid]==nil then
a.playerMap[d.atk.serverId..d.atk.pid]={win=0,serverId=d.atk.serverId,pid=d.atk.pid}
end
if a.playerMap[d.def.serverId..d.def.pid]==nil then
a.playerMap[d.def.serverId..d.def.pid]={win=0,serverId=d.def.serverId,pid=d.def.pid}
end
if d.res then
a.playerMap[d.atk.serverId..d.atk.pid]["win"]=a.playerMap[d.atk.serverId..d.atk.pid]["win"]+1
else
a.playerMap[d.def.serverId..d.def.pid]["win"]=a.playerMap[d.def.serverId..d.def.pid]["win"]+1
end
end
end
function getPlayerByServerIdAndPid(a,b,c,d)
local e
if d==SoloConst.WIN then
if a._is_show_round then
e=g.mainData.worldMainBattleData.groupHistoryMap[a._show_round].groupWin
else
e=g.mainData.worldMainBattleData.groupWinMap
end
else
if a._is_show_round then
e=g.mainData.worldMainBattleData.groupHistoryMap[a._show_round].groupLose
else
e=g.mainData.worldMainBattleData.groupLoseMap
end
end
return e[b..c]
end
function getTitleInfo(a,b)
local c={}
for d,e in pairs(a.playerMap)do
local f=a:getPlayerByServerIdAndPid(e.serverId,e.pid,b)
local g=e.win
table.insert(c,{player=f,win=g})
end
return c[1]["player"]["uname"],c[2]["player"]["uname"],string.format("%s:%s",c[1]["win"],c[2]["win"])
end
function getCellInfo(a,b)
local c={}
for d,e in ipairs(a.playerTb)do
local f=a:getPlayerByServerIdAndPid(e.atk.serverId,e.atk.pid,b)
local g=a:getPlayerByServerIdAndPid(e.def.serverId,e.def.pid,b)
table.insert(c,{atk=f,def=g,replyId=e.replyId,res=e.res})
end
return c
end
function getListDataByData(a,b)
local c={}
for d,e in ipairs(a.playerTb)do
table.insert(c,{atk=b["atk"],def=b["def"],replyId=e.replyId,res=e.res})
end
return c
end end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
_panel=nil
_proxy=nil
_B(_M,"dispose",3150,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=WorldSoloCheerProxy:ins()
a._panel=g.baseJsonUI:new("UI_legend_of_empire_zhuwei_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_rank_top=a._panel:getUIByName("Image_ranking")
a._img_rank_top:setVisible(false)
a._img_rank_normal=a._panel:getUIByName("Image_lvBg")
a._img_rank_normal:setVisible(false)
a._lb_rank=a._panel:getUIByName("Label_ranking")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_level=a._panel:getUIByName("Label_number")
a._lb_rate=a._panel:getUIByName("Label_shenglv")
local b=a._panel:getUIByName("Panel_zhanli")
a._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE)
a._lb_force:setPositionY(3)
b:addChild(a._lb_force)
a._img_icon_bg=a._panel:getUIByName("Image_iconBg")
a._btn_cheer=a._panel:getUIByName("Button_zhuwei")
g.util.addLabelStroke(a._lb_rank,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_level,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_rate,ccc3(0,0,0))
end
_B(_M,"setData",4136)
function updateCell(a)
if not a._data then
return
end
a:updateRankIcon()
local b=string.format("%s %s",(a._data["uname"]or" "),(a._data["serverName"]or""))
a._lb_name:setText(b)
local c=a._data["quality"]or 0
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a._lb_name:setColor(d)
local e=a._data["fightForce"]or 0
a._lb_force:setText(tostring(e))
a._lb_level:setText(string.format("LV.%s",a._data["level"]))
local f=a._data["winRate"]or{}
local h=g.mainData.worldSoloData.round
local i=(f[h]or 0)*100
a._lb_rate:setText(string.format("%s%%",i))
end
_B(_M,"updateRankIcon",7006)
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
a._note_head_icon=string.format("%s_%s_%s","world_solo_cheer_user_head",b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local d=a._data["quality"]or 1
local e=a._data["dress_id"]
local f=g.userHeadManager:getUserHead(b,nil,60,60,c,a._note_head_icon,d,e)
a:addUserHead(f)
end
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",2231,"setSelected",2,"cancelSelected",2)
function cheerHandler(a)
if g.mainData.worldSoloData:checkCanCheer(true)then
g.moduleManager.open(g.panelNameConst.worldSoloCheerSelectPanel,a._data)
end
end
function chatHandler(a)
local b=a._data["serverId"]
local c=a._data["uid"]
if g.mainData.userdata.server_id==b and g.mainData.userdata.uid==c then
g.alertSuspend:showAlert(lang("translate_128"))
return
end
local d={}
d["uid"]=c
d["utid"]=a._data["utid"]
d["server_id"]=a._data["serverId"]
d["uname"]=a._data["uname"]
g.moduleManager.open(g.panelNameConst.msgBoardMsgPanel,{channel=g.msgBoardConst.PERSON_CHANNEL,oppoData=d})
end
function createEventTable(a)
local b={}
b["Button_zhuwei"]=function()a:cheerHandler()end
b["Button_siliao"]=function()a:chatHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_zhuwei"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_siliao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloCheerCell=_RM"worldSolo.components.cheer.WorldSoloCheerCell"
_proxy=nil
_B(_M,"dispose",2945)
function ctor(a,b,c)
super.ctor(a)
a._proxy=WorldSoloCheerProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",979)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_zhuwei")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,WorldSoloCheerCell,110)
local c=a._proxy:getCheerUserData()or{}
a._list_adapter:resetData(c)
a._lb_des=a._panel:getUIByName("Label_des")
end
_B(_M,"closeHandler",143,"createEventTab",533,"createTabSound",533)
function getName(a)return g.panelNameConst.worldSoloCheerPanel end end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerProxy",function(...) module(...,_SC"BaseProxy",_PS)
WorldMainBattleProxy=_RM"worldSolo.components.worldMainBattle.WorldMainBattleProxy"
SoloConst=_RC"SoloConst"
_select_user_data=nil
_cheer_list=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a:initConfig()end
function _moduleRequestMethodName(a)
if not a:checkHaveData()then
return g.netConst.CS_LORDWAR_GETPROMOTIONINFO
end
end
_B(_M,"_moduleRequestArgs",37)
function essentialData(a)return{g.mainData.worldMainBattleData}end
function parseData(a,b)
if b then
g.mainData.worldMainBattleData:parseData(b)
end
end
function initConfig(a)
a._rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
end
function checkHaveData(a)
local b=g.mainData.worldSoloData.round
local c=g.mainData.worldSoloData.status
local d=b
if c<SoloConst.FIGHTEND then
d=b-1
end
local e=WorldMainBattleProxy:ins()
local f=g.mainData.worldMainBattleData.groupWin
if f and#f>0 then
local h=e:getUserDataByRound(f,d)
if h and#h>0 then
return true
end
end
local i=g.mainData.worldMainBattleData.groupLose
if i and#i>0 then
local j=e:getUserDataByRound(i,d)
if j and#j>0 then
return true
end
end
end
function getCheerUserData(a)
local b=g.mainData.worldSoloData.round
local c=g.mainData.worldSoloData.status
local d=WorldMainBattleProxy:ins()
local e=g.mainData.worldMainBattleData.groupWin or{}
local f=g.mainData.worldMainBattleData.groupLose or{}
local h=b
if c<SoloConst.FIGHTEND then
h=b-1
end
local i=d:getUserDataByRound(e,h)
local j=d:getUserDataByRound(f,h)
local k={}
for l,m in pairs(i)do
if m["pid"]and m["pid"]>0 then
table.insert(k,m)
end
end
for n,o in pairs(j)do
if o["pid"]and o["pid"]>0 then
table.insert(k,o)
end
end
local p=function(a,b)
return a["fightForce"]>b["fightForce"]
end
table.sort(k,p)
return k
end
function getCheerTypeData(a)
local b=g.databaseManager.soloConfigReader:getConfig()
local c=b["cheer_cost"]
local d=b["cheer_reward"]
local e={}
local f=1
for h,i in pairs(c)do
local j=d[h]
local k={}
k["type"]=h
k["cost"]=i
k["get"]=j
e[f]=k
f=f+1
end
return e
end
function setSelectUserData(a,b)a._select_user_data=b end
function getSelectUserData(a)return a._select_user_data end
function sendCheer(a,b)
if not b then
return
end
if not g.mainData.worldSoloData:checkCanCheer(true)then
return
end
local c=a:getSelectUserData()
local d=c["index"]-1
local e=c["teamType"]
local f=g.databaseManager.soloConfigReader:getConfig()
local h=f["cheer_cost"]
local i=h[b]
local j=i[1]
if j~=g.priceTypeConst.ITEM then
if not g.spendManager:checkIsEnoughByInfo(j,i[3],true)then
return
end
else
local k=g.mainData.bagData:getNumByTempId(i[2])
if i[3]>k then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
return
end
end
g.network:sendMsg(g.netConst.CS_LORDWAR_SUPPORT,
function(d,e)
a:onCheerSuccess(d,b,c)
end,
{d,e,b-1})
end
function onCheerSuccess(a,b,c,d)
if b=="ok"then
local e=g.databaseManager.soloConfigReader:getConfig()
local f=e["cheer_cost"]
local h=f[c]
g.spendManager:spendByInfo(h[1],h[3])
local i=g.mainData.worldSoloData:getRound()
g.mainData.worldSoloData:successCheerByRound(i,d)
sendNotification(g.noteConst.SOLO_CHEER_SUCCESS)
g.alertSuspend:showAlert(lang("translate_158"))
end
end
function sendGetCheerRank(a,b)
local c=g.mainData.worldSoloData:getRound()
local d=g.mainData.worldSoloData.status
local e=nil
if d>=SoloConst.REWARDEND then
if c==SoloConst.SOLO_STATUS_4 then
e="inner"
elseif c==SoloConst.SOLO_STATUS_10 then
e="cross"
end
end
if c>=SoloConst.SOLO_STATUS_5 and c<=SoloConst.SOLO_STATUS_8 then
e="inner"
elseif c>=SoloConst.SOLO_STATUS_11 and c<=SoloConst.SOLO_STATUS_14 then
e="cross"
end
if e then
g.network:sendMsg(g.netConst.CS_LORDWAR_GET_SUPPORT_TOP,
function(c,d)
a._cheer_list=c
if b then
b()
end
end,
{e})
else
if b then
b()
end
end
end
function getCheerList(a)return a._cheer_list end end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
_panel=nil
_proxy=nil
_B(_M,"dispose",3150,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=WorldSoloCheerProxy:ins()
a._panel=g.baseJsonUI:new("UI_legend_of_empire_zhuweibang_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_rank_top=a._panel:getUIByName("Image_ranking")
a._img_rank_top:setVisible(false)
a._img_rank_normal=a._panel:getUIByName("Image_lvBg")
a._img_rank_normal:setVisible(false)
a._img_icon_bg=a._panel:getUIByName("Image_iconBg")
a._lb_rank=a._panel:getUIByName("Label_ranking")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_level=a._panel:getUIByName("Label_number")
a._lb_cheer_num=a._panel:getUIByName("Label_zhuwei_num")
local b=a._panel:getUIByName("Panel_rise_num")
a._lb_winner_num=g.baseNumberImage:new(g.numberImageConst.STRENGTH_LEVEL)
a._lb_winner_num:setPositionY(-8)
a._lb_winner_num:setScale(0.65)
b:addChild(a._lb_winner_num)
g.util.addLabelStroke(a._lb_rank,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_level,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_cheer_num,ccc3(0,0,0))
end
_B(_M,"setData",4136)
function updateCell(a)
if not a._data then
return
end
a:updateRankIcon()
local b=a._data["va_lord_short"]
local c=string.format(".s%s",a._data.server_id%10000)
local d=string.format("%s %s",(b["uname"]or" "),(c or""))
a._lb_name:setText(d)
local e=b["quality"]or 0
local f=ccc3(g.qualityColourConst.getColourByQualityId(e))
a._lb_name:setColor(f)
a._lb_level:setText(string.format("LV.%s",b["level"]))
a._lb_cheer_num:setText(a._data["support_num"])
a._lb_winner_num:setText(a._data["support_suc_num"])
end
_B(_M,"updateRankIcon",7006)
function setUserHead(a)
local b=a._data["va_lord_short"]
local c=a._data.pid
local d=b.utid
if a and c and d then
a._note_head_icon=string.format("%s_%s_%s","world_solo_rank_user_head",c,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local e=b["quality"]
local f=b["dress_id"]
local h=g.userHeadManager:getUserHead(c,nil,60,60,d,a._note_head_icon,e,f)
a:addUserHead(h)
local i=b.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(i,60)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2,"createEventTable",533,"createTabSound",533) end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerRankPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloCheerRankCell=_RM"worldSolo.components.cheer.WorldSoloCheerRankCell"
_proxy=nil
_B(_M,"dispose",2945)
function ctor(a,b,c)
super.ctor(a)
a._proxy=WorldSoloCheerProxy:ins()
a._proxy:sendGetCheerRank(function()a:dataReady()end)
end
_B(_M,"dataReady",1675)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_zhuweibang")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("ListView_rewards")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,WorldSoloCheerRankCell,80,5)
a._lb_title=a._panel:getUIByName("Label_title")
g.util.addLabelStroke(a._lb_title,ccc3(0x4f,0x20,0x20))
end
function updateLayout(a)local b=a._proxy:getCheerList()or{}a._list_adapter:resetData(b)end
_B(_M,"closeHandler",143,"createEventTab",533,"createTabSound",533)
function getName(a)return g.panelNameConst.worldSoloCheerRankPanel end end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerSelectCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
TemplateItem=_RS"item.TemplateItem"
UIEffectUtil=_RU"UIEffectUtil"
_type=nil
_data=nil
_B(_M,"dispose",2514,"removeNoter",2,"addNoter",2)
function ctor(a)
super.ctor(a)
a._proxy=WorldSoloCheerProxy:ins()
a:initLayout()
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_zhuwei2_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._name_path={"public_word_legend_chujizhuwei","public_word_legend_zhongjizhuwei","public_word_legend_gaojizhuwei"}
a._tag_paths={"public_icon_legend_chuji","public_icon_legend_zhongji","public_icon_legend_gaoji"}
a._img_name=a._panel:getUIByName("Image_title")
a._img_tag=a._panel:getUIByName("Image_gu")
a._img_cost_icon=a._panel:getUIByName("Image_icon")
a._img_get_icon=a._panel:getUIByName("Image_get_icon")
a._lb_cost=a._panel:getUIByName("Label_consume")
a._lb_get=a._panel:getUIByName("Label_money")
g.util.addLabelStroke(a._lb_cost,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(a._lb_get,ccc3(0,0,0))
local b=a._panel:getUIByName("Label_des")
g.util.addLabelStroke(b,ccc3(0x82,0x24,0x0f))
end
function setData(a,b,c)
super.setData(a,b,c)
a._less_tips={}
a._data=b
a._type=a._data["type"]
a:updateCell()
end
function updateCell(a)
local b=a._name_path[a._type]
if b then
local c=string.format("%s%s%s.png",g.resPathConst.PublicSource,"word/",b)
a._img_name:loadTexture(c)
end
local d=a._tag_paths[a._type]
if d then
local e=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,d)
a._img_tag:loadTexture(e)
end
local f=a._data["cost"]
local h=f[1]
local i=f[3]
local j=nil
local k=1
if h==g.priceTypeConst.ITEM then
local l=TemplateItem:new(f[2])
j=l.small_pic
k=0.3
else
j=g.priceIconFactory:getPriceIconPath(h)
end
if j then
a._img_cost_icon:loadTexture(j)
a._img_cost_icon:setScale(k)
end
a._lb_cost:setText(tostring(i))
local m=nil
local n=a._data["get"]
local o=n[1]
local p=n[3]
local q=nil
local r=1
if o==g.priceTypeConst.ITEM then
m=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,n[2],1,g.priceTypeConst.TYPE_1)
else
q=g.priceIconFactory:getPriceIconPath(o)
end
if q then
a._img_get_icon:setVisible(true)
a._img_get_icon:loadTexture(q)
a._img_get_icon:setScale(r)
end
if a._get_icon then
a._get_icon:removeFromParentAndCleanup(true)
end
a._get_icon=nil
if m then
a._img_get_icon:setVisible(false)
local s=m:getSize()
local t=ccp(a._img_get_icon:getPosition())
t=a._img_get_icon:getParent():convertToWorldSpace(t)
t=a._panel:convertToNodeSpace(t)
t.x=t.x-s.width*0.5
t.y=t.y-s.height*0.5+5
m:setPosition(t)
m:setScale(0.8)
a._panel:addChild(m)
a._get_icon=m
end
a._lb_get:setText(tostring(p))
end
function cheerHandler(a)a._proxy:sendCheer(a._type)end
function createEventTable(a)
local b={}
b["Button_type"]=function()a:cheerHandler()end
return b
end
_B(_M,"createTabSound",1978,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/worldSolo/components/cheer/WorldSoloCheerSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloCheerProxy=_RM"worldSolo.components.cheer.WorldSoloCheerProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloCheerSelectCell=_RM"worldSolo.components.cheer.WorldSoloCheerSelectCell"
_proxy=nil
_user_data=nil
function dispose(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._user_data=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)removeNotification(g.noteConst.SOLO_CHEER_SUCCESS,a)end
function addNoter(a)regNotification(g.noteConst.SOLO_CHEER_SUCCESS,a.close,a)end
function ctor(a,b,c)
super.ctor(a)
a._user_data=c
a._proxy=WorldSoloCheerProxy:ins()
a._proxy:setSelectUserData(a._user_data)
a:initLayout()
a:updateLayout()
a:addNoter()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_zhuwei2")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,WorldSoloCheerSelectCell,200,40)
local c=a._panel:getUIByName("Label_title")
g.util.addLabelStroke(c,ccc3(0x4f,0x20,0x20))
end
function updateLayout(a)local b=a._proxy:getCheerTypeData()or{}a._list_adapter:resetData(b)end
function close(a)a._proxy:setSelectUserData(nil)super.close(a)end
_B(_M,"createEventTab",533,"createTabSound",533)
function getName(a)return g.panelNameConst.worldSoloCheerSelectPanel end end)
_R("game/modules/worldSolo/components/msgBoard/MsgBoardMsgItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MsgBoardProxy=_RM("worldSolo.components.msgBoard.MsgBoardProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MsgBoardData=g.mainData.msgBoardData
MSG_CONST={x=84,y=24,w=604,h=50}
RichTextConst=g.richTextConst
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_message_board_cell")
a:addChild(a.panel)
a.contentLab=a.panel:getUIByName("Label_content")
a.timeLab=a.panel:getUIByName("Label_time")
a.headPnl=a.panel:getUIByName("Panel_head")
a.bgImg=a.panel:getUIByName("Image_bg")
a.toSendPnl=a.panel:getUIByName("Panel_toSend")
a.toSendBtn=a.panel:getUIByName("Button_toSend")
a.toSendBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
end
function setData(a,b,c)
super.setData(a,b,c)
a.toSendPnl:setVisible(false)
local d=g.mainData.userdata
local e=b.rewards
local f=string.format("%s.s%d",b.sender_uname,b.server_id%10000)
local h=g.util:getQualityByHtid(b.sender_utid)
local i=g.userHeadManager:failedGet(b.sender_utid,60,60,1,b.dress_id)
a:addUserHead(i)
local j={}
local k={}
local l
local m={fontSize=20,color=ccc3(0xff,0xf8,0xd0)}
if MsgBoardProxy.channel==MsgBoardData.PERSON_CHANNEL then
if b.sender_uid==d.uid and b.server_id==d.server_id then
local n=string.format("%s.s%d",b.to_uname,b.to_serverId%10000)
local o=g.util:getQualityByHtid(b.to_utid)
l=string.format(lang("translate_127"),
g.qualityColourConst.getColorStrByQid(o),n)
j=g.richTextUtil:hypertextToTable(l)
else
k.type=RichTextConst.TYPE_NORMAL_TEXT
k.text=f..":"
k.color=ccc3(g.qualityColourConst.getColourByQualityId(h))
j={k}
end
else
k.type=RichTextConst.TYPE_NORMAL_TEXT
k.text=f..":"
k.color=ccc3(g.qualityColourConst.getColourByQualityId(h))
j={k}
end
a.msgText=g.richTextUtil:createRichTextFromTable(j,nil,m)
a.msgText:setAnchorPoint(ccp(0,0.5))
a.bgImg:addChild(a.msgText,0)
a.msgText:setPosition(ccp(84,13))
local p=a.msgText:getSize()
a.contentLab:setPosition(ccp(MSG_CONST.x+p.width,MSG_CONST.y))
a.contentLab:setSize(CCSizeMake(MSG_CONST.w-p.width,MSG_CONST.h))
a.contentLab:setText(b.message)
a.timeLab:setText(os.date("%y/%m/%d %X",b.time))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function clearData(a)
a:removeUserHead()
if a.msgText then
a.msgText:removeFromParentAndCleanup(true)
a.msgText=nil
end
super.clearData(a)
end
_B(_M,"dispose",224)
function createTabEvent(a)
local b={}
b["Panel_head"]=function(...)
local b=g.mainData.userdata
local c=a.data
if c.sender_uid==b.uid and c.server_id==b.server_id then
g.alertSuspend:showAlert(lang("translate_128"))
else
sendNotification(g.noteConst.MSGBOARD_CLOSE_RESPONSE_BTN)
a.toSendPnl:setVisible(true)
end
end
b["Panel_toSend"]=function(...)
a.toSendPnl:setVisible(false)
end
b["Button_toSend"]=function(...)
local b=a.data
local c={uid=b.sender_uid,utid=b.sender_utid,uname=b.sender_uname,server_id=b.server_id}
g.moduleManager.open(g.panelNameConst.msgBoardMsgPanel,{channel=MsgBoardData.PERSON_CHANNEL,oppoData=c})
end
return b
end
function createTabSound(a)
local b={}
b["Panel_head"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_toSend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_toSend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function closeResBtn(a)a.toSendPnl:setVisible(false)end
_B(_M,"addUserHead",4299,"removeUserHead",2258) end)
_R("game/modules/worldSolo/components/msgBoard/MsgBoardMsgPanel",function(...) module(...,_SU"BasePanel",_PS)MsgBoardProxy=_RM("worldSolo.components.msgBoard.MsgBoardProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"MsgBoardData=g.mainData.msgBoardData TabButtonList=require"ui.TabButtonList"MsgBoardMsgItem=_RM"worldSolo.components.msgBoard.MsgBoardMsgItem"MSG_INPUT_LIMIT=40 INPUT_FIELD_CONST={{x=-80,y=-214,w=550,h=54},{x=13,y=-214,w=400,h=54}}
function ctor(a,b,c)super.ctor(a,b)a.initData=c or{channel=MsgBoardData.WORLD_CHANNEL}a.oppoData=a.initData.oppoData a.autoMove=true MsgBoardProxy.isPanelOpen=true a:initPanel()end
function initPanel(a)a:setOutSideClose(true)a.panel=g.baseJsonUI:new"UI_legend_of_empire_message_board"a:addWidget(a.panel)a:regNote()a:initComp()end
function initComp(a)a.titleLab=a.panel:getUIByName"Label_title"a.worldSendBtn=a.panel:getUIByName"Button_worldSend"a.personSendBtn=a.panel:getUIByName"Button_personSend"a.worldNum=a.panel:getUIByName"Label_worldNum"a.sendBg=a.panel:getUIByName"Image_sendBg"a.toName=a.panel:getUIByName"Label_toName"a.worldPnl=a.panel:getUIByName"Panel_world"a.privatePnl=a.panel:getUIByName"Panel_private"a.worldBtn=a.panel:getUIByName"Button_world"a.privateBtn=a.panel:getUIByName"Button_private"a.worldRP=a.panel:getUIByName"Image_worldRP"a.privateRP=a.panel:getUIByName"Image_privateRP"g.util.addLabelStrokeHex(a.titleLab,"4f2000",1)a.worldSendBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.personSendBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)local b=a.panel:getUIByName"ListView_msg"b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)b:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_MOVED then if b:getScrollToPercentVertical()<100 then a.autoMove=false else a.autoMove=true end end end)a.msgLVA=ListViewWithBaseCellAdapter:new()a.msgLVA:regUI(b,MsgBoardMsgItem,76,0,1,804,0)a:onChannelRPChg{data=MsgBoardData.WORLD_CHANNEL}a:onChannelRPChg{data=MsgBoardData.PERSON_CHANNEL}a.channelIdToButton={}a.channelIdToButton[MsgBoardData.WORLD_CHANNEL]=a.worldBtn a.channelIdToButton[MsgBoardData.PERSON_CHANNEL]=a.privateBtn a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local c={}c[a.worldBtn]=function()a:tabsBtnHandler(MsgBoardData.WORLD_CHANNEL)end c[a.privateBtn]=function()a:tabsBtnHandler(MsgBoardData.PERSON_CHANNEL)end a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])a:tabsBtnHandler(a.initData.channel)a:onSendCountChg()a:procSendStat()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function tabsBtnHandler(a,b)local c MsgBoardProxy.channel=b a.autoMove=true if b==MsgBoardData.WORLD_CHANNEL then MsgBoardProxy:setChannelRed(MsgBoardData.WORLD_CHANNEL,false)a.worldPnl:setVisible(true)a.privatePnl:setVisible(false)c=MsgBoardProxy._msgData elseif b==MsgBoardData.PERSON_CHANNEL then MsgBoardProxy:setChannelRed(MsgBoardData.PERSON_CHANNEL,false)a.worldPnl:setVisible(false)a.privatePnl:setVisible(true)local d=a.oppoData if d then local e=g.util:getQualityByHtid(d.utid)a.toName:setText(string.format(lang"translate_131",d.uname,d.server_id%10000))a.toName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))else a.toName:setText(lang"translate_132")a.toName:setColor(ccc3(0xff,0xff,0xff))end c=MsgBoardData._personMsgData end a.msgLVA:setDataAndJumpToPercent(c,100)a:createInputComp()end
function reOpen(a,b)a.initData=b or{channel=MsgBoardData.WORLD_CHANNEL}a.oppoData=a.initData.oppoData a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])a:tabsBtnHandler(a.initData.channel)end
function getName(a)return g.panelNameConst.msgBoardMsgPanel end
function clear(a)if a.mainInputField then a.mainInputField:removeFromParentAndCleanup(true)a.mainInputField=nil end if a.msgLVA then a.msgLVA:dispose()end if a.sendTimer then g.timerManager:removeTimer(a.sendTimer)a.sendTimer=nil end a:removeNote()MsgBoardProxy.isPanelOpen=false super.clear(a)end
function regNote(a)regNotification(g.noteConst.MSGBOARD_MSG_CHANGE,a.onMsgChg,a)regNotification(g.noteConst.MSGBOARD_SEND_COUNT_CHANGE,a.onSendCountChg,a)regNotification(g.noteConst.MSGBOARD_SEND_SUCCESS,a.clearInputField,a)regNotification(g.noteConst.MSGBOARD_START_TIMER,a.procSendStat,a)regNotification(g.noteConst.MSGBOARD_RESET_CHANNEL_RP,a.onChannelRPChg,a)regNotification(g.noteConst.MSGBOARD_CLOSE_RESPONSE_BTN,a.onCloseResBtn,a)end
function removeNote(a)removeNotification(g.noteConst.MSGBOARD_MSG_CHANGE,a)removeNotification(g.noteConst.MSGBOARD_SEND_COUNT_CHANGE,a)removeNotification(g.noteConst.MSGBOARD_SEND_SUCCESS,a)removeNotification(g.noteConst.MSGBOARD_START_TIMER,a)removeNotification(g.noteConst.MSGBOARD_RESET_CHANNEL_RP,a)removeNotification(g.noteConst.MSGBOARD_CLOSE_RESPONSE_BTN,a)end
function onCloseResBtn(a,b)for c,d in ipairs(a.msgLVA:getShowAllCell())do d:closeResBtn()end end
function onChannelRPChg(a,b)if b.data==MsgBoardData.WORLD_CHANNEL then a.worldRP:setVisible(MsgBoardProxy.worldRP)elseif b.data==MsgBoardData.PERSON_CHANNEL then a.privateRP:setVisible(MsgBoardProxy.personRP)end end
function clearInputField(a)if a.mainInputField then a.mainInputField:setText""end end
_B(_M,"setTouchPriorityForSelf",3737)
function createTabEvent(a)local b={}b.Button_worldSend=function()if g.mainData.userdata.chat_barrage_close then g.alertManager:showConfirmAlert(lang"friend_20",lang"translate_2217",lang"friend_18",nil)return end local b=a.mainInputField:getText()if g.stringUtil.utfStrLen(b)>MSG_INPUT_LIMIT then g.alertSuspend:showAlert(string.format(lang"translate_133",MSG_INPUT_LIMIT))return end if b~=""then MsgBoardProxy:sendWorldMsg(b)else g.alertSuspend:showAlert(lang"translate_134")end end b.Button_personSend=function()if g.mainData.userdata.chat_barrage_close then g.alertManager:showConfirmAlert(lang"friend_20",lang"translate_2217",lang"friend_18",nil)return end local b=a.mainInputField:getText()if g.stringUtil.utfStrLen(b)>MSG_INPUT_LIMIT then g.alertSuspend:showAlert(string.format(lang"translate_133",MSG_INPUT_LIMIT))return end if b~=""then if a.oppoData then MsgBoardProxy:sendPersonMsg(b,a.oppoData)else g.alertSuspend:showAlert(lang"translate_135")end else g.alertSuspend:showAlert(lang"translate_134")end end return b end
function createTabSound(a)local b={}b.Button_worldSend=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_personSend=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function onMsgChg(a,b)local c=b.data if MsgBoardProxy.channel==c then local d if c==MsgBoardData.WORLD_CHANNEL then d=MsgBoardProxy._msgData elseif c==MsgBoardData.PERSON_CHANNEL then d=MsgBoardData._personMsgData end a.msgLVA:resetData(d)if a.autoMove==true then a.msgLVA:scrollToPercent(100,.05,false)end end end
function onSendCountChg(a)a.worldNum:setText(MsgBoardProxy:getRestCount())end
function createInputComp(a)if a.mainInputField then a.mainInputField:removeFromParentAndCleanup(true)a.mainInputField=nil end local b=INPUT_FIELD_CONST[MsgBoardProxy.channel]a.sendBg:setPosition(ccp(b.x,b.y))a.sendBg:setSize(CCSizeMake(b.w,b.h))local c=CCSizeMake(b.w-20,b.h)local d=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.mainInputField=CCEditBox:create(c,CCScale9Sprite:create(d,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.mainInputField:setPlaceHolder(lang"translate_136")a.mainInputField:setText""a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)a.mainInputField:setMaxLength(MSG_INPUT_LIMIT)a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)a.mainInputField:setReturnType(kKeyboardReturnTypeSend)a.sendBg:addNode(a.mainInputField)a.mainInputField:setTouchPriority(a:getTouchPriority()-1)a.mainInputField:setAnchorPoint(ccp(.5,.5))a.mainInputField:setPosition(ccp(0,0))end
function procSendStat(a)if g.timeManager:getServerTime()<=MsgBoardProxy.lastSendTime+MsgBoardData.configData.message_limit_CD then a.t_count=MsgBoardProxy.lastSendTime+MsgBoardData.configData.message_limit_CD-g.timeManager:getServerTime()a.sendTimer=g.timerManager:addTimer(1,function()a:normalSendTimerFunc()end,function()a:finalSendTimerFunc()end,a.t_count,nil,nil,0)a.personSendBtn:setTitleText(string.format(lang"translate_137",a.t_count))g.util:shader(a.personSendBtn,1,true)a.personSendBtn:setTouchEnabled(false)else a.personSendBtn:setTitleText(lang"translate_138")g.util:shader(a.personSendBtn,0,true)a.personSendBtn:setTouchEnabled(true)end end
function normalSendTimerFunc(a)a.t_count=a.t_count-1 a.personSendBtn:setTitleText(string.format(lang"translate_137",a.t_count))end
function finalSendTimerFunc(a)a.personSendBtn:setTitleText(lang"translate_138")g.util:shader(a.personSendBtn,0,true)a.personSendBtn:setTouchEnabled(true)end end)
_R("game/modules/worldSolo/components/msgBoard/MsgBoardProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
MsgBoardData=g.mainData.msgBoardData
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.isPanelOpen=false
a.lastSendTime=0
a:initRedPData()
end
function initRedPData(a)
a._redPoint={}
local b=a._redPoint
a.worldRP=false
b.world=RpNode:new()
b.world:setLeafCheckCallback(
function()
return a.worldRP
end
)
a.personRP=false
b.person=RpNode:new()
b.person:setLeafCheckCallback(function()return a.personRP end)
b.msgBoard=RpNode:new()
b.msgBoard:addChild(b.world)
b.msgBoard:addChild(b.person)
b.msgBoard:setRootChangeCallback(
function(a)
sendNotification(g.noteConst.MSGBOARD_WORLDSOLO_REDP,a)
end
)
end
_B(_M,"essentialData",37,"_isModuleRequestRepeat",8)
function _moduleRequestMethodName(a)return g.netConst.CS_MSGBOARD_GET_MSG_RECORD end
function _moduleRequestArgs(a)return{1}end
function parseData(a,b)
a._count=b.count
a._msgData=b.message
g.network:regPushCallback(g.netConst.SC_MSGBOARD_GET_MSG,function(b)a:onGetMsg(b)end)
regNotification(g.noteConst.MSGBOARD_GET_PERSON_RP,a.onGetPerRp,a)
end
function sendWorldMsg(a,b)
if a:getRestCount()>0 then
g.network:sendMsg(g.netConst.CS_MSGBOARD_SEND_MSG,function(b)a:onSendWorldMsg(b)end,{1,b})
else
g.alertSuspend:showAlert(lang("boss_33"))
end
end
function onSendWorldMsg(a,b)
if b then
a._count=a._count+1
sendNotification(g.noteConst.MSGBOARD_SEND_COUNT_CHANGE)
sendNotification(g.noteConst.MSGBOARD_SEND_SUCCESS)
else
g.alertSuspend:showAlert(lang("translate_129"))
end
end
function sendPersonMsg(a,b,c)
if g.timeManager:getServerTime()<=a.lastSendTime+MsgBoardData.configData.message_limit_CD then
g.alertSuspend:showAlert(lang("chat_30"))
return
end
local d=g.mainData.userdata
local e={
sender_uid=d.uid,
sender_utid=d.utid,
sender_uname=d.uname,
group_id=d.group_id,
server_id=d.server_id,
dress_id=d.dress_id,
message=b,
room_id=1,
type_id=1,
time=g.timeManager:getServerTime(),
to_utid=c.utid,
to_uname=c.uname,
to_serverId=c.server_id,
}
g.network:sendMsg(g.netConst.CS_MSGBOARD_SEND_PERSONAL,function(b)a:onSendPersonMsg(b,e)end,{1,c.uid,c.server_id,b})
end
function onSendPersonMsg(a,b,c)
if b=="ok"then
a.lastSendTime=g.timeManager:getServerTime()
table.insert(MsgBoardData._personMsgData,c)
sendNotification(g.noteConst.MSGBOARD_MSG_CHANGE,MsgBoardData.PERSON_CHANNEL)
sendNotification(g.noteConst.MSGBOARD_SEND_SUCCESS)
sendNotification(g.noteConst.MSGBOARD_START_TIMER)
elseif b=="in_cd_time"then
g.alertSuspend:showAlert(lang("translate_129"))
elseif b=="ban_chat"then
g.alertSuspend:showAlert(lang("translate_130"))
end
end
function leave(a)
g.network:removePushCallback(g.netConst.SC_MSGBOARD_GET_MSG)
removeNotification(g.noteConst.MSGBOARD_GET_PERSON_RP,a)
g.network:sendMsg(g.netConst.CS_MSGBOARD_LEAVE,function(b)a:onLeave(b)end,{})
end
_B(_M,"onLeave",36)
function onGetPerRp(a)
if a.isPanelOpen and a.channel==MsgBoardData.PERSON_CHANNEL then
else
a:setChannelRed(MsgBoardData.PERSON_CHANNEL,true)
end
end
function onGetMsg(a,b)
table.insert(a._msgData,b)
sendNotification(g.noteConst.MSGBOARD_MSG_CHANGE,MsgBoardData.WORLD_CHANNEL)
if a.isPanelOpen and a.channel==MsgBoardData.WORLD_CHANNEL then
else
a:setChannelRed(MsgBoardData.WORLD_CHANNEL,true)
end
end
function setChannelRed(a,b,c)
if b==MsgBoardData.WORLD_CHANNEL then
a.worldRP=c
a._redPoint.world:clearState()
elseif b==MsgBoardData.PERSON_CHANNEL then
a.personRP=c
a._redPoint.person:clearState()
end
sendNotification(g.noteConst.MSGBOARD_RESET_CHANNEL_RP,b)
end
function getRestCount(a)return MsgBoardData.configData.message_board_num-a._count end end)
_R("game/modules/worldSolo/components/rewardTip/SoloRewardButtonTip",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",2321)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_reward_button_tip")
a:addWidget(a.panel)
a.bt_server=a.panel:getUIByName("Button_self_server")
a.lb_other_server=a.panel:getUIByName("Button_cross_server")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true,true,true)
a.panel:setAnchorPoint(ccp(0,1))
a.panel:setPosition(ccp(150,460))
a.panel:setScale(0.3)
a.panel:runAction(CCScaleTo:create(0.1,1))
end
function createTabEvent(a)
local b={}
b["Button_self_server"]=function()g.moduleManager.open(g.panelNameConst.soloRewardTip,{type=1})end
b["Button_cross_server"]=function()g.moduleManager.open(g.panelNameConst.soloRewardTip,{type=2})end
return b
end
function createTabSound(a)
local b={}
b["Button_self_server"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cross_server"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"close",5857,"clickOutSideHandler",1533,"dispose",224)
function getName(a)return g.panelNameConst.soloRewardButtonTip end end)
_R("game/modules/worldSolo/components/rewardTip/SoloRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SoloRewardInfoCell=_RM"worldSolo.components.rewardTip.SoloRewardInfoCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_reward_preview_cell")
a.lb_rank=a.panel:getUIByName("Label_rank")
a.listview=a.panel:getUIByName("ListView_rewards")
a:addChild(a.panel)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,SoloRewardInfoCell,100,20,1,100,1)
a:setSize(a.panel:getSize())
g.util.addLabelStroke(a.lb_rank,ccc3(0x96,0x38,0x00))
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_rank:setText(a._data.title)
a._listViewAdapter:resetData(a._data.reward)
end
_B(_M,"setSelected",2,"cancelSelected",2)
function dispose(a)
a._data=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end end)
_R("game/modules/worldSolo/components/rewardTip/SoloRewardInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
a:addItemIcon(b)
a:setSize(a.itemIcon:getSize())
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end end)
_R("game/modules/worldSolo/components/rewardTip/SoloRewardTip",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoloRewardCell=_RM"worldSolo.components.rewardTip.SoloRewardCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.rank1Flag=true
a.rank2Flag=true
if c then a._type=c.type or 1 else a._type=1 end
a:_initLayout()
a:_initListView()
a:onRank()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_reward_preview")
a:addWidget(a.panel)
a.bt_rank1=a.panel:getUIByName("Button_reward_rank")
a.bt_rank2=a.panel:getUIByName("Button_reward_kill_rank")
a.listview=a.panel:getUIByName("ListView_rewards")
a.listview2=a.panel:getUIByName("ListView_rewards2")
a.bt_rank1:setTag(101)
a.bt_rank2:setTag(102)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.bt_rank1]=function()a:onRank()end
b[a.bt_rank2]=function()a:onRank()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_rank1)
a.lb_title=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(a.lb_title,ccc3(0x4f,0x20,0x20))
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,SoloRewardCell,168,5,1,755,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,SoloRewardCell,168,5,1,755,8)
end
function onRank(a)
local b=a.tabButtons.currentBtn:getTag()
if b==101 then
a.listview:setVisible(true)
a.listview2:setVisible(false)
if a.rank1Flag then
a._listViewAdapter:resetData(a:getRankData(b))
a.rank1Flag=false
end
elseif b==102 then
a.listview:setVisible(false)
a.listview2:setVisible(true)
if a.rank2Flag then
a._listViewAdapter2:resetData(a:getRankData(b))
a.rank2Flag=false
end
end
end
function getRankData(a,b)
local c=g.databaseManager.soloRankRewardReader:getAllInfo()
if a._type==1 then
if b==101 then
return a:getContentByField(c,"rank_reward1")
elseif b==102 then
return a:getContentByField(c,"rank_reward2")
end
else
if b==101 then
return a:getContentByField(c,"rank_reward3")
elseif b==102 then
return a:getContentByField(c,"rank_reward4")
end
end
end
function getContentByField(a,b,c)
local d={}
for e,f in ipairs(b)do
table.insert(d,{reward=f[c],title=f.title})
end
return d
end
function dispose(a)
a.rank1Flag=nil
a.rank2Flag=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.soloRewardTip end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldInfoZhanjiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"
UIEffectUtil=_RU"UIEffectUtil"
SoloConst=_RC"SoloConst"
_data=nil
_proxy=nil
_B(_M,"dispose",1634,"ctor",2401)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_information_zhanjiCell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_battle_name=a._panel:getUIByName("Label_game_name")
a._lb_round=a._panel:getUIByName("Label_game_num")
a._lb_name=a._panel:getUIByName("Label_rival_name")
a._lb_score=a._panel:getUIByName("Label_score")
a._img_state=a._panel:getUIByName("Image_state")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
end
_B(_M,"setData",3007)
function updateCell(a)
local b=a._data["enemy_info"]
local c=string.format(".s%s",b.serverId%10000)
local d=string.format("%s %s",(b["uname"]or" "),(c or""))
a._lb_name:setText(d)
local e=b["quality"]or 0
local f=ccc3(g.qualityColourConst.getColourByQualityId(e))
a._lb_name:setColor(f)
local h=a._data["round"]
local i=a._data["teamType"]
local j,k=a._proxy:getNameByRound(h,i)
a._lb_battle_name:setText(j)
if h==SoloConst.SOLO_STATUS_3 or h==SoloConst.SOLO_STATUS_9 then
a._lb_round:setText(string.format(lang("translate_154"),a._data["subRound"]))
else
a._lb_round:setText(k)
end
local l=a._data["win_num"]
local m=a._data["lose_num"]
a._lb_score:setText(string.format("%s:%s",l,m))
local n=nil
if a._data["is_win"]then
n=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_sheng")
else
n=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_bai")
end
a._img_state:loadTexture(n)
end
function getCheckData(a)
local b=a._data["enemy_info"]
local c=a._data["win_num"]
local d=a._data["lose_num"]
local e=g.mainData.userdata.uname
local f=b["uname"]
local h={}
local i=g.mainData.herosData:getMajorHeroInfo()
local j=i:getQuality()
local k={}
k["dress_id"]=g.mainData.userdata.dress_id
k["quality"]=j
k["uname"]=g.mainData.userdata.uname
k["uid"]=g.mainData.userdata.uid
k["utid"]=g.mainData.userdata.utid
k["serverId"]=g.mainData.userdata.server_id
local l={}
if a._data["is_atk"]then
l["atk"]=k
l["def"]=b
h["name1"]=e
h["name2"]=f
h["score"]=string.format("%s:%s",c,d)
else
l["atk"]=b
l["def"]=k
h["name1"]=f
h["name2"]=e
h["score"]=string.format("%s:%s",d,c)
end
h["list_data"]=l
return h
end
function checkHandler(a)
local b=a._data["round"]
if b==SoloConst.SOLO_STATUS_3 or b==SoloConst.SOLO_STATUS_9 then
g.battleManager:playFightReport({fightReportId=a._data["replyId"]})
else
local c=a._data["enemy_info"]
local d=a._data["teamType"]
local e=g.mainData.userdata.server_id
local f=g.mainData.userdata.uid
local h=a._data["enemy_info"]["serverId"]
local i=a._data["enemy_info"]["uid"]
local j=a:getCheckData()
g.moduleManager.open(g.panelNameConst.worldSoloBattleStatusPanel,{round=b,teamType=d,serverId1=e,
uid1=f,serverId2=h,uid2=i,order_info=j})
end
end
function createEventTable(a)
local b={}
b["Button_look_over"]=function()a:checkHandler()end
return b
end
_B(_M,"createTabSound",1955,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldInfoZhichiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",1634,"ctor",2401)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_information_zhichiCell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_battle_name=a._panel:getUIByName("Label_game_name")
a._lb_round=a._panel:getUIByName("Label_game_num")
a._lb_name=a._panel:getUIByName("Label_rival_name")
a._img_state=a._panel:getUIByName("Image_state")
end
_B(_M,"setData",3007)
function updateCell(a)
local b=string.format(".s%s",a._data.serverId%10000)
local c=string.format("%s %s",(a._data["uname"]or" "),(b or""))
a._lb_name:setText(c)
local d=a._data["quality"]or 0
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(e)
local f=a._data["round"]
local h=a._data["teamType"]
local i,j=a._proxy:getNameByRound(f,h)
a._lb_battle_name:setText(i)
a._lb_round:setText(j)
local k=g.mainData.worldSoloData:getRound()
local l=nil
local m=a._data["result"]or 0
if m==1 then
l=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_legend_jinji")
else
if m==2 then
l=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_legend_taotai")
else
l=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_legend_yizhuwei")
end
end
if l then
a._img_state:setVisible(true)
a._img_state:loadTexture(l)
else
a._img_state:setVisible(false)
end
end
_B(_M,"createEventTable",533,"createTabSound",533,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldInformationPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldInfoZhanjiCell=_RM"worldSolo.components.worldMainBattle.WorldInfoZhanjiCell"
WorldInfoZhichiCell=_RM"worldSolo.components.worldMainBattle.WorldInfoZhichiCell"
function dispose(a)
a:removeListApater()
a.proxy:setMyCheerList(nil)
a.proxy=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=WorldSoloProxy:ins()
a.proxy:sendGetMyBattleReport(function()
a:dataReady()
end)
end
function dataReady(a)
a:_initLayout()
a:panelReady()
a:zhanjiHandler()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_information")
a:addWidget(a.panel)
a.lb_title=a.panel:getUIByName("Label_title")
a._list_view=a.panel:getUIByName("ListView_zhanji")
g.util.addLabelStroke(a.lb_title,ccc3(0x4f,0x20,0x20))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_zhanji=a.panel:getUIByName("Button_zhanji")
a._btn_zichi=a.panel:getUIByName("Button_zhichi")
a._img_zhanji=a.panel:getUIByName("Image_zhanji")
a._img_zhichi=a.panel:getUIByName("Image_zhichi")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_zhanji,a._btn_zichi}
local c={}
c[a._btn_zhanji]=function()a:zhanjiHandler()end
c[a._btn_zichi]=function()a:zhichiHandler()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a._btn_zhanji)
a.tabButtons:setAllDefaultSound()
end
function removeListApater(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
end
function zhanjiHandler(a)
a._img_zhanji:setVisible(true)
a._img_zhichi:setVisible(false)
a:removeListApater()
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,WorldInfoZhanjiCell,80)
local b=a.proxy:getMyBattleReport()or{}
a._list_adapter:resetData(b)
end
function zhichiHandler(a)
a._img_zhichi:setVisible(true)
a._img_zhanji:setVisible(false)
a:removeListApater()
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,WorldInfoZhichiCell,80)
local b=a.proxy:getMyCheerList()
if b then
a._list_adapter:resetData(b)
else
a.proxy:sendGetHaveCheerData(function()
local b=a.proxy:getMyCheerList()
a._list_adapter:resetData(b)
end)
end
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.worldInformationPanel end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldMainBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LINE_IMAGE_URL={"jsonUI/publicSource/line/public_line_legend_light1.png","jsonUI/publicSource/line/public_line_legend_light2.png","jsonUI/publicSource/line/public_line_legend_light3.png"}
LINE_IMAGE_GRAY_URL={"jsonUI/publicSource/line/public_line_legend_hui1.png","jsonUI/publicSource/line/public_line_legend_hui2.png","jsonUI/publicSource/line/public_line_legend_hui3.png"}
WorldSoloHeroIcon=_RM"worldSolo.components.worldMainBattle.WorldSoloHeroIcon"
WorldSoloHeroInfo=_RM"worldSolo.components.worldMainBattle.WorldSoloHeroInfo"
WorldMainBattleProxy=_RM"worldSolo.components.worldMainBattle.WorldMainBattleProxy"
SoloConst=_RC"SoloConst"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a._proxy=WorldMainBattleProxy:ins()
a.panel=g.baseJsonUI:new("UI_legend_of_empire_32qiang_cell")
a:addChild(a.panel)
a.img_herd=a.panel:getUIByName("Image_rank4_headFrame")
a.headIcon=WorldSoloHeroIcon:new()
a.headIcon:setAnchorPoint(ccp(0.5,0.5))
a.img_herd:addChild(a.headIcon)
a.headInfo=WorldSoloHeroInfo:new()
a.headInfo:setAnchorPoint(ccp(0.5,0.5))
a.panel:addChild(a.headInfo)
for b=1,10 do
a["img_icon_bg"..b]=a.panel:getUIByName("Image_photo_frame"..b)
end
for c=1,10 do
a["head"..c]=WorldSoloHeroIcon:new()
a["head"..c]:setAnchorPoint(ccp(0.5,0.5))
a.panel:addChild(a["head"..c])
a["head"..c]:setPosition(ccp(a["img_icon_bg"..c]:getPositionX(),a["img_icon_bg"..c]:getPositionY()))
a["headInfo"..c]=WorldSoloHeroInfo:new()
a["headInfo"..c]:setAnchorPoint(ccp(0.5,0.5))
a.panel:addChild(a["headInfo"..c])
a["headInfo"..c]:setPosition(ccp(a["img_icon_bg"..c]:getPositionX(),a["img_icon_bg"..c]:getPositionY()-a["img_icon_bg"..c]:getSize().height/2-a["headInfo"..c]:getSize().height/2+10))
end
for d=1,14 do
a["img_line"..d]=a.panel:getUIByName("Image_line"..d)
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._img_bg=a.panel:getUIByName("Image_bg")
a._img_battle_name=a.panel:getUIByName("Image_groupName")
a._path_name={"public_word_legend_qinglong","public_word_legend_baihu","public_word_legend_zhuque","public_word_legend_xuanwu"}
UIEffectUtil:playArmature("qunxiongzhengbaTX_guanjun_1",nil,ccp(0,0),0,a.img_herd)
local e=1136
if g.layerManager.is_need_selfAdaptation_bg then
e=e*g.layerManager.selfAdaptation_scaleX
g.selfAdaptationBgUtil.setJsonImageScaleX(a._img_bg)
a.panel:setPositionX((e-1136)/2)
end
a:setSize(CCSize(e,a:getSize().height))
end
function resetCellShow(a)
for b=1,10 do
a["head"..b]:clearData()
a["headInfo"..b]:clearData()
end
a.headIcon:clearData()
a.headInfo:clearData()
for c=1,8 do
a["img_line"..c]:loadTexture(LINE_IMAGE_GRAY_URL[1])
end
for d=1,4 do
a["img_line"..(d+8)]:loadTexture(LINE_IMAGE_GRAY_URL[2])
end
for e=1,2 do
a["img_line"..(e+12)]:loadTexture(LINE_IMAGE_GRAY_URL[3])
end
end
function setData(a,b,c)
super.setData(a,b)
a._data=b.data
a._teamType=b.teamType
a._round=b.round
a._isShow=b.isShow
if not a._round then
return
end
a._is_cross=false
if a._round>=SoloConst.SOLO_STATUS_9 then
a._is_cross=true
end
a:resetCellShow()
for d,e in ipairs(a._data)do
a["head"..d]:setData(e,80,0)
a["headInfo"..d]:setData(e)
a["img_line"..d]:loadTexture(LINE_IMAGE_GRAY_URL[1])
end
if not a._isShow then
if a._is_cross then
if a._round>=SoloConst.SOLO_STATUS_10 then
a:_round_16()
end
else
if a._round>=SoloConst.SOLO_STATUS_4 then
a:_round_16()
end
end
if a._is_cross then
if a._round>=SoloConst.SOLO_STATUS_11 then
a:_round_8()
end
else
if a._round>=SoloConst.SOLO_STATUS_5 then
a:_round_8()
end
end
if a._is_cross then
if a._round>=SoloConst.SOLO_STATUS_12 then
a:_round_4()
end
else
if a._round>=SoloConst.SOLO_STATUS_6 then
a:_round_4()
end
end
else
a:_round_16()
a:_round_8()
a:_round_4()
end
local f=string.format("%s%s.png",g.resPathConst.PublicWordSource,a._path_name[c])
a._img_battle_name:loadTexture(f)
end
function _round_16(a)
for b,c in ipairs(a._proxy:getPlayerDataByStep(a._data,16))do
if c.userInfo then
a["head"..b]:setData(c.userInfo,80,c.status)
a["headInfo"..b]:setData(c.userInfo)
if c.status==1 then
a["img_line"..b]:loadTexture(LINE_IMAGE_URL[1])
else
a["img_line"..b]:loadTexture(LINE_IMAGE_GRAY_URL[1])
end
end
end
end
function _round_8(a)
local b=a._proxy:getPlayerDataByStep(a._data,8)
if#b>0 then
for c,d in ipairs(b)do
local e=0
if c/2<=1 then
e=9
elseif c/2>1 then
e=10
end
if d.userInfo then
if d.status==1 then
a["head"..e]:setData(d.userInfo,80,d.status)
a["headInfo"..e]:setData(d.userInfo)
a["img_line"..(c+8)]:loadTexture(LINE_IMAGE_URL[2])
end
end
end
end
end
function _round_4(a)
local b=a._proxy:getPlayerDataByStep(a._data,4)
if#b>0 then
for c,d in ipairs(b)do
if d.userInfo then
if d.status==1 then
a.headIcon:setData(d.userInfo,100,d.status)
a.headInfo:setData(d.userInfo)
a.headInfo:setPosition(ccp(a.img_herd:getPositionX(),a.img_herd:getPositionY()-a.img_herd:getSize().height/2))
a["img_line"..(c+12)]:loadTexture(LINE_IMAGE_URL[3])
end
end
end
end
end
function createTabEvent(a)
local b={}
b["Button_zhankuang5"]=function()
if a._is_cross then
a:getBattleInfo(SoloConst.SOLO_STATUS_11,16,1,2)
else
a:getBattleInfo(SoloConst.SOLO_STATUS_5,16,1,2)
end
end
b["Button_zhankuang6"]=function()
if a._is_cross then
a:getBattleInfo(SoloConst.SOLO_STATUS_11,16,3,4)
else
a:getBattleInfo(SoloConst.SOLO_STATUS_5,16,3,4)
end
end
b["Button_zhankuang7"]=function()
if a._is_cross then
a:getBattleInfo(SoloConst.SOLO_STATUS_12,8,1,2)
else
a:getBattleInfo(SoloConst.SOLO_STATUS_6,8,1,2)
end
end
for c=1,4 do
b["Button_zhankuang"..c]=function()
if a._is_cross then
a:getBattleInfo(SoloConst.SOLO_STATUS_10,32,c*2-1,c*2)
else
a:getBattleInfo(SoloConst.SOLO_STATUS_4,32,c*2-1,c*2)
end
end
end
return b
end
function getBattleInfo(a,b,c,d,e)
if not a._round then
return
end
local f=a._proxy:getPlayerDataByStep(a._data,c/2)
if a._isShow then
a:battleStatus(f[d],f[e],b)
return
end
local h=a._round
if h>b then
a:battleStatus(f[d],f[e],b)
elseif h==b then
if a._proxy:getSubroundByTeamType(a._teamType)>0 then
a:battleStatus(f[d],f[e],b)
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
end
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
end
end
function battleStatus(a,b,c,d)
if b["userInfo"]and c["userInfo"]then
local e=a._teamType
local f=b["userInfo"]["serverId"]
local h=b["userInfo"]["uid"]
local i=c["userInfo"]["serverId"]
local j=c["userInfo"]["uid"]
if f and f>0 and i and i>0 then
local k=a._isShow
local l=a._round
g.moduleManager.open(g.panelNameConst.worldSoloBattleStatusPanel,{round=d,teamType=e,serverId1=f,
uid1=h,serverId2=i,uid2=j,is_show=k,show_round=l})
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
end
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
end
end
function createTabSound(a)
local b={}
b["Button_zhankuang1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang6"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang7"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)
a.panel=nil
a.headIcon:dispose()
a.headIcon=nil
for b=1,10 do
a["head"..b]:dispose()
a["head"..b]=nil
end
super.dispose(a)
end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldMainBattleCell2",function(...) module(...,_SU"BaseListViewCell",_PS)LINE_IMAGE_URL={"jsonUI/publicSource/line/public_line_legend_light1.png","jsonUI/publicSource/line/public_line_legend_light2.png","jsonUI/publicSource/line/public_line_legend_light3.png"}LINE_IMAGE_GRAY_URL={"jsonUI/publicSource/line/public_line_legend_hui1.png","jsonUI/publicSource/line/public_line_legend_hui2.png","jsonUI/publicSource/line/public_line_legend_hui3.png"}IMAGE_TITLE={"jsonUI/publicSource/word/public_word_legend_baiguanjun.png","jsonUI/publicSource/word/public_word_legend_sehngguanjun.png"}WorldSoloHeroIcon=_RM"worldSolo.components.worldMainBattle.WorldSoloHeroIcon"WorldSoloHeroInfo=_RM"worldSolo.components.worldMainBattle.WorldSoloHeroInfo"WorldMainBattleProxy=_RM"worldSolo.components.worldMainBattle.WorldMainBattleProxy"SoloConst=_RC"SoloConst"UIEffectUtil=require"ui.UIEffectUtil"
function ctor(a)super.ctor(a)a._proxy=WorldMainBattleProxy:ins()a.panel=g.baseJsonUI:new"UI_legend_of_empire_4qiang_cell"a:addChild(a.panel)for b=1,5 do a["img_icon_bg"..b]=a.panel:getUIByName("Image_photo_frame"..b)local c=ccp(a["img_icon_bg"..b]:getPosition())a["head"..b]=WorldSoloHeroIcon:new()a["head"..b]:setAnchorPoint(ccp(.5,.5))a.panel:addChild(a["head"..b])a["head"..b]:setPosition(ccp(c.x,c.y+5))a["headInfo"..b]=WorldSoloHeroInfo:new()a["headInfo"..b]:setAnchorPoint(ccp(.5,.5))a.panel:addChild(a["headInfo"..b])a["headInfo"..b]:setPosition(ccp(c.x,c.y-a["img_icon_bg"..b]:getSize().height/2+5))end for d=1,6 do a["img_line"..d]=a.panel:getUIByName("Image_line"..d)end a.img_rank=a.panel:getUIByName"Image_rank"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.assetManager:loadRes"common/qunxiongzhengbaTX_guanjun_2"UIEffectUtil:playArmature("qunxiongzhengbaTX_guanjun_2",nil,ccp(0,0),0,a.img_icon_bg5)a._img_bg=a.panel:getUIByName"Image_bg"local e=1136 if g.layerManager.is_need_selfAdaptation_bg then e=e*g.layerManager.selfAdaptation_scaleX g.selfAdaptationBgUtil.setJsonImageScaleX(a._img_bg)a.panel:setPositionX((e-1136)/2)end a:setSize(CCSize(e,a:getSize().height))end
function setData(a,b,c)super.setData(a,b)a._data=b.data a._teamType=b.teamType a._round=b.round a._isShow=b.isShow a._isJump=b.isJump a._is_cross=false if not a._round then return end local d=a._round if d>=SoloConst.SOLO_STATUS_9 then a._is_cross=true end if not a._isShow then if a._is_cross then if a._round>=SoloConst.SOLO_STATUS_13 then a:_round_4()end else if a._round>=SoloConst.SOLO_STATUS_7 then a:_round_4()end end if a._is_cross then if a._round>=SoloConst.SOLO_STATUS_14 then a:_round_2()end else if a._round>=SoloConst.SOLO_STATUS_8 then a:_round_2()end end else a:_round_4()a:_round_2()end if a._teamType==SoloConst.WIN then a.img_rank:loadTexture(IMAGE_TITLE[2])elseif a._teamType==SoloConst.LOSE then a.img_rank:loadTexture(IMAGE_TITLE[1])end end
function _round_4(a)for b=1,4 do a["img_line"..b]:loadTexture(LINE_IMAGE_GRAY_URL[2])end for c,d in ipairs(a._proxy:getPlayerDataByStep(a._data,2))do if d.userInfo then a["head"..c]:setData(d.userInfo,100,d.status)a["headInfo"..c]:setData(d.userInfo)if d.status==1 then a["img_line"..c]:loadTexture(LINE_IMAGE_URL[2])end end end end
function _round_2(a)for b=1,2 do a["img_line"..(b+4)]:loadTexture(LINE_IMAGE_GRAY_URL[3])end local c=a._proxy:getPlayerDataByStep(a._data,1)if#c>0 then for d,e in ipairs(c)do if e.userInfo then if e.status==1 then a.head5:setData(e.userInfo,100,e.status)a.headInfo5:setData(e.userInfo)a.headInfo5:setPosition(ccp(a.img_icon_bg5:getPositionX(),a.img_icon_bg5:getPositionY()-a.img_icon_bg5:getSize().height/2+5))a["img_line"..(d+4)]:loadTexture(LINE_IMAGE_URL[3])end end end end end
function createTabEvent(a)local b={}b.Button_zhankuang1=function()if a._is_cross then a:getBattleInfo(SoloConst.SOLO_STATUS_13,4,1,2)else a:getBattleInfo(SoloConst.SOLO_STATUS_7,4,1,2)end end b.Button_zhankuang2=function()if a._is_cross then a:getBattleInfo(SoloConst.SOLO_STATUS_13,4,3,4)else a:getBattleInfo(SoloConst.SOLO_STATUS_7,4,3,4)end end b.Button_zhankuang3=function()if a._is_cross then a:getBattleInfo(SoloConst.SOLO_STATUS_14,2,1,2)else a:getBattleInfo(SoloConst.SOLO_STATUS_8,2,1,2)end end return b end
function getBattleInfo(a,b,c,d,e)if not a._round then return end local f=a._proxy:getPlayerDataByStep(a._data,c/2)if a._isShow then a:battleStatus(f[d],f[e],b)return end if a._round>b then a:battleStatus(f[d],f[e],b)elseif a._round==b and a._isJump==false then if a._proxy:getSubroundByTeamType(a._teamType)>0 then a:battleStatus(f[d],f[e],b)else g.alertSuspend:showAlert(lang"solo_zyl_31")end else g.alertSuspend:showAlert(lang"solo_zyl_31")end end
function battleStatus(a,b,c,d)if b.userInfo and c.userInfo then local e=a._teamType local f=b.userInfo.serverId local h=b.userInfo.uid local i=c.userInfo.serverId local j=c.userInfo.uid local k=a._isShow local l=a._round if f and f>0 and i and i>0 then g.moduleManager.open(g.panelNameConst.worldSoloBattleStatusPanel,{round=d,teamType=e,serverId1=f,uid1=h,serverId2=i,uid2=j,is_show=k,show_round=l})else g.alertSuspend:showAlert(lang"solo_zyl_31")end else g.alertSuspend:showAlert(lang"solo_zyl_31")end end
function createTabSound(a)local b={}b.Button_zhankuang1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhankuang2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhankuang3=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"dispose",964) end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldMainBattleProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
SoloConst=_RC"SoloConst"
_is_show_round=nil
_show_round=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._config=g.databaseManager.soloConfigReader:getConfig()
a.currentGroup=0
end
function essentialData(a)
return{g.mainData.userdata,g.mainData.worldSoloData,g.mainData.worldMainBattleData}
end
function getStatus(a)return g.mainData.worldMainBattleData.round end
function getSubroundByTeamType(a,b)
if b==SoloConst.WIN then
return g.mainData.worldMainBattleData.winSubround
else
return g.mainData.worldMainBattleData.loseSubround
end
end
function getGroupByType(a,b,c,d)
local e={}
local f={}
local h
if b==SoloConst.WIN then
if d then
h=g.mainData.worldMainBattleData.groupHistoryMap[c]["groupHistoryWin"]
else
h=g.mainData.worldMainBattleData.groupWin
end
else
if d then
h=g.mainData.worldMainBattleData.groupHistoryMap[c]["groupHistoryLose"]
else
h=g.mainData.worldMainBattleData.groupLose
end
end
for i,j in ipairs(h)do
table.insert(f,j)
if#f==8 then
table.insert(e,f)
f={}
end
end
return e
end
function getGroupFourByType(a,b,c,d)
local e={}
local f
if b==SoloConst.WIN then
if d then
f=g.mainData.worldMainBattleData.groupHistoryMap[c]["groupHistoryWin"]
else
f=g.mainData.worldMainBattleData.groupWin
end
else
if d then
f=g.mainData.worldMainBattleData.groupHistoryMap[c]["groupHistoryLose"]
else
f=g.mainData.worldMainBattleData.groupLose
end
end
local h={}
local i={}
for j,k in ipairs(f)do
table.insert(h,k)
if#h==8 then
table.insert(i,h)
h={}
end
end
table.insert(e,{a:getRoundData(a:getRoundData(a:getRoundData(i[1])))[1],a:getRoundData(a:getRoundData(a:getRoundData(i[2])))[1],
a:getRoundData(a:getRoundData(a:getRoundData(i[3])))[1],a:getRoundData(a:getRoundData(a:getRoundData(i[4])))[1]})
return e
end
function checkUserIsValid(a,b)return(b["serverId"]and b["serverId"]>0)end
function getDataByStep(a,b,c)
local d={}
if c==16 then
return b
elseif c==8 then
return a:getRoundData(b)
elseif c==4 then
return a:getRoundData(a:getRoundData(b))
elseif c==2 then
return b
elseif c==1 then
return a:getRoundData(b)
end
end
function getRoundData(a,b)
local c={}
local d=1
while d<=#b do
local e=b[d]
local f=b[d+1]
if not a:checkUserIsValid(e)then
if not a:checkUserIsValid(f)then
table.insert(c,e)
else
table.insert(c,f)
end
else
if not a:checkUserIsValid(f)then
table.insert(c,e)
else
if e["rank"]<f["rank"]then
table.insert(c,e)
else
table.insert(c,f)
end
end
end
d=d+2
end
return c
end
function getPlayerDataByStep(a,b,c)
local d={}
local e=1
local f=a:getDataByStep(b,c)
while e<=#f do
local g=f[e]
local h=f[e+1]
local i=0
local j=0
if not a:checkUserIsValid(g)then
if not a:checkUserIsValid(h)then
table.insert(d,{})
table.insert(d,{})
else
if h["rank"]<=c then j=1 end
table.insert(d,{})
table.insert(d,{userInfo=h,status=j})
end
else
if g["rank"]<=c then i=1 end
if not a:checkUserIsValid(h)then
table.insert(d,{userInfo=g,status=i})
table.insert(d,{})
else
if g["rank"]>h["rank"]then
i=2
j=1
elseif g["rank"]==h["rank"]then
i=0
j=0
elseif g["rank"]<h["rank"]then
i=1
j=2
end
table.insert(d,{userInfo=g,status=i})
table.insert(d,{userInfo=h,status=j})
end
end
e=e+2
end
return d
end
function getUserDataByStep(a,b,c)
local d={}
for e,f in ipairs(b)do
if f:checkIsValid()then
if f["rank"]<=c then
table.insert(d,f)
end
end
end
return d
end
function getUserDataByRound(a,b,c)
local d=g.mainData.worldMainBattleData:getStepByRound(c)
return a:getUserDataByStep(b,d)
end
function getSubroundStatus(a)return g.mainData.worldMainBattleData.status end
function getLessRoundStatusTime(a,b)
local c=a:getStatus()
if c>=SoloConst.SOLO_STATUS_4 then
if c==SoloConst.SOLO_STATUS_9 then return g.mainData.worldMainBattleData:getLessTime()end
local d=a:getSubroundByTeamType(b)
local e=a._config["promotion_time"]*(d+1)
return(g.mainData.worldMainBattleData.statusTimeMap[c]+e)-g.timeManager:getServerTime()
else
return g.mainData.worldMainBattleData:getLessTime()
end
end
function getSubroundByTime(a,b)
local c=a:getStatus()
if c==SoloConst.SOLO_STATUS_3 or c==SoloConst.SOLO_STATUS_9 then
return 0
end
local d=g.mainData.worldMainBattleData.statusTimeMap[c]
local e=a._config["promotion_time"]
return math.floor((b-d)/e)
end
function _test(a)
local b=g.mainData.worldMainBattleData.groupWin
for c,d in ipairs(b)do
if c%8==1 then
d["rank"]=32
elseif c%8==2 then
d["rank"]=8
elseif c%8==3 then
d["rank"]=32
elseif c%8==4 then
d["rank"]=16
elseif c%8==5 then
d["rank"]=32
elseif c%8==6 then
d["rank"]=4
elseif c%8==7 then
d["rank"]=16
elseif c%8==0 then
d["rank"]=32
end
end
b[6]["rank"]=1
b[14]["rank"]=4
b[22]["rank"]=2
b[30]["rank"]=4
end
_B(_M,"getClearMoney",4107)
function getSessionNum(a)return a._config["sess"]end
_B(_M,"updateFightInfo",4211,"onUpdateFightInfo",1616,"updateFightInfoMethodName",318)
function clearFmtCd(a,b)
g.network:sendMsg(a:clearFmtCdMethodName(),function(c,d)a:onClearFmtCd(c,d,b)end,{})
end
_B(_M,"onClearFmtCd",1616)
function clearFmtCdMethodName(a)return g.netConst.CS_LORDWAR_CLEARFMTCD end
function getPromotionBtl(a,b)
g.network:sendMsg(a:getPromotionBtlMethodName(),function(c,d)a:onGetPromotionBtl(c,d,b)end,{})
end
_B(_M,"onGetPromotionBtl",1616,"getPromotionBtlMethodName",317)
function sendAdInfo(a,b)
g.network:sendMsg(g.netConst.CS_LORDWAR_GET_RECORD_AD,function(a,c)
g.mainData.worldSoloData:addAdInfoByRound(b)
end,{b})
end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldMainBattleScene",function(...) module(...,_SU"BaseScene",_PS)WorldMainBattleProxy=_RM"worldSolo.components.worldMainBattle.WorldMainBattleProxy"TabButtonList=require"ui.TabButtonList"ListViewWithPageNavigatorAdapter=require"ui.listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"PageNavigator=require"ui.PageNavigatorUI"SoloConst=_RC"SoloConst"WorldMainBattleCell=_RM"worldSolo.components.worldMainBattle.WorldMainBattleCell"WorldMainBattleCell2=_RM"worldSolo.components.worldMainBattle.WorldMainBattleCell2"BarrageProxy=_RM("barrage.BarrageProxy"):ins()
function ctor(a,b)super.ctor(a,b)a._isShow=b.isShow a._showRound=b.round if not a._isShow then g.mainData.worldMainBattleData:resetState()end a.proxy=WorldMainBattleProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)if a._isShow then if g.mainData.worldMainBattleData.groupHistoryMap[a._showRound]then a:_init()else g.mainData.worldMainBattleData:getPromotionHistory(a._showRound,function()a:_init()end)end else a:_init()end local b=g.mainData.worldSoloData:getTeamId()if b>0 then local c=g.mainData.worldSoloData:getRoomId()BarrageProxy:enterRoom(c,function()end)end end
function _init(a)a:regNote()a:_initLayout()a:_initListView()a:_initButtonStatus()a:onBtnCallback()a:_showTimeStatus()a:initUpdateTimer()a:check_show_tip()a:sceneReady()end
function check_show_tip(a)if g.mainData.worldMainBattleData.merged then g.alertSuspend:showAlert(lang"translate_1599")end end
function regNote(a)if not a._isShow then regNotification(g.noteConst.SOLO_RANK_PUSH,a.onBtnCallback,a)regNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a.onBattleBtnCallback,a)regNotification(g.noteConst.SOLO_STATUS_BATTLE_CHANGE,a.onRefresh,a)regNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a.updateRedState,a)end end
function removeNote(a)if hasNotification(g.noteConst.SOLO_RANK_PUSH,a)then removeNotification(g.noteConst.SOLO_RANK_PUSH,a)end if hasNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a)then removeNotification(g.noteConst.SOLO_STATUS_BATTLE_ROUND_CHANGE,a)end if hasNotification(g.noteConst.SOLO_STATUS_BATTLE_CHANGE,a)then removeNotification(g.noteConst.SOLO_STATUS_BATTLE_CHANGE,a)end if hasNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a)then removeNotification(g.noteConst.NOTE_SOLO_FUNC_RED,a)end end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_legend_of_empire_32qiang"a:addWidget(a.panel)a.bt_group1=a.panel:getUIByName"Button_group_high"a.bt_group2=a.panel:getUIByName"Button_group_low"a.bt_left=a.panel:getUIByName"Button_left"a.bt_right=a.panel:getUIByName"Button_right"a.listview=a.panel:getUIByName"ListView_show"a.lb_timer_note=a.panel:getUIByName"Label_begin"a.lb_lessTimer=a.panel:getUIByName"Label_begin_time"a.lb_state=a.panel:getUIByName"Label_state"a.bt_huigu=a.panel:getUIByName"Button_huigu"a.bt_server_review=a.panel:getUIByName"Button_server_review"a._lb_update_time=a.panel:getUIByName"Label_update_time"a._lb_update_des=a.panel:getUIByName"Label_des"local b=a.panel:getUIByName"Button_update"local c=a.panel:getUIByName"Button_message"b:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)c:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)a.bt_zhuwei=a.panel:getUIByName"Button_zhuwei"a.img_red=a.panel:getUIByName"Image_red"a.bt_server_review:setVisible(false)if a._isShow then a.bt_server_review:setVisible(false)a.bt_huigu:setVisible(true)a.bt_zhuwei:setVisible(false)a.img_red:setVisible(false)else if a.proxy:getStatus()>SoloConst.SOLO_STATUS_9 then a.bt_server_review:setVisible(true)a.bt_huigu:setVisible(false)elseif a.proxy:getStatus()==SoloConst.SOLO_STATUS_8 and a.proxy:getSubroundByTeamType(SoloConst.WIN)==5 then a.bt_server_review:setVisible(true)end a.bt_zhuwei:setVisible(true)a.img_red:setVisible(true)local d=g.mainData.worldSoloData:checkCanCheer()if d then a.img_red:setVisible(true)else a.img_red:setVisible(false)end end a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())if g.layerManager.is_need_selfAdaptation_bg then g.selfAdaptationBgUtil.setLayoutSizeX(a.listview)end end
function updateRedState(a)local b=g.mainData.worldSoloData:checkCanCheer()a.img_red:setVisible(b)end
function _initListView(a)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(a.bt_left,a.bt_right,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)a.bt_left:setTouchEnabled(false)a.bt_right:setTouchEnabled(false)a._listViewAdapter=ListViewWithPageNavigatorAdapter:new()end
_B(_M,"_initTime",5850,"_lessTimerChangeFunc",2183)
function _lessTimerComplete(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end a.lb_state:setVisible(true)a.lb_timer_note:setVisible(false)a.lb_lessTimer:setVisible(false)a.lb_state:setText(lang"solo_zyl_32")end
function getLessTime(a)local b=a.proxy:getStatus()local c=a:getGroup()local d=a.proxy:getSubroundByTeamType(c)local e=false local f=true local h=""local i=""local j=g.timeManager:getServerTime()local k=g.mainData.worldMainBattleData:getLessTime()if d==5 then if a.proxy:getStatus()==SoloConst.SOLO_STATUS_14 then i=lang"solo_zyl_30"else i=string.format(lang"solo_zyl_33",a:getShowTip(a.proxy:getStatus()+1))end else if a.proxy:getStatus()==SoloConst.SOLO_STATUS_3 or a.proxy:getStatus()==SoloConst.SOLO_STATUS_9 then i=string.format(lang"solo_zyl_33",a:getShowTip(a.proxy:getStatus()+1))else i=string.format(lang"solo_zyl_34",a:getShowTip(a.proxy:getStatus()),d+1)k=a.proxy:getLessRoundStatusTime(c)end end a.lb_state:setVisible(e)a.lb_state:setText(h)a.lb_timer_note:setVisible(f)a.lb_timer_note:setText(i)a.lb_lessTimer:setVisible(f)return k end
function getShowTip(a,b)local c if b==SoloConst.SOLO_STATUS_4 then c=lang"solo_zyl_35"elseif b==SoloConst.SOLO_STATUS_5 then c=lang"solo_zyl_36"elseif b==SoloConst.SOLO_STATUS_6 then c=lang"solo_zyl_37"elseif b==SoloConst.SOLO_STATUS_7 then c=lang"solo_zyl_38"elseif b==SoloConst.SOLO_STATUS_8 then c=lang"solo_zyl_39"elseif b==SoloConst.SOLO_STATUS_9 then c=lang"solo_zyl_40"elseif b==SoloConst.SOLO_STATUS_10 then c=lang"solo_zyl_41"elseif b==SoloConst.SOLO_STATUS_11 then c=lang"solo_zyl_42"elseif b==SoloConst.SOLO_STATUS_12 then c=lang"solo_zyl_43"elseif b==SoloConst.SOLO_STATUS_13 then c=lang"solo_zyl_44"elseif b==SoloConst.SOLO_STATUS_14 then c=lang"solo_zyl_45"end return string.format("%s",c)end
function _initButtonStatus(a)a.bt_group1:setTag(101)a.bt_group2:setTag(102)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.bt_group1]=function()a:onBtnCallback()end b[a.bt_group2]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.bt_group1)end
function onBattleBtnCallback(a,b)local c=b.data local d=b.data if d.round==SoloConst.SOLO_STATUS_8 and d.subRound==5 then a.bt_server_review:setVisible(true)end a:_showTimeStatus()end
function _showTimeStatus(a)if a._isShow then a.lb_state:setVisible(false)a.lb_timer_note:setVisible(false)a.lb_lessTimer:setVisible(false)return end local b=g.mainData.worldSoloData:checkIsEnd()if b then return end local c=a.proxy:getSubroundByTeamType(a:getGroup())if c==5 then a:_initTime()elseif a.proxy:getSubroundByTime(g.timeManager:getServerTime())>c then a.lb_state:setVisible(true)a.lb_timer_note:setVisible(false)a.lb_lessTimer:setVisible(false)a.lb_state:setText(lang"solo_zyl_32")else a:_initTime()end end
function initUpdateTimer(a)a:removeUpdateTimer()local b=function()a:removeUpdateTimer()a._lb_update_time:setText" "a._lb_update_des:setVisible(false)end a._lb_update_time:setText""a._lb_update_des:setVisible(false)local c=require"game.modules.worldSolo.WorldSoloProxy":ins()local d,e=c:checkCanUpdatePower()a._left_update_cd=e if a._left_update_cd and a._left_update_cd>0 then local f=function()a._left_update_cd=a._left_update_cd-1 local b=g.timeUtil:getTimeMinuteString(a._left_update_cd,true)a._lb_update_time:setText(b)end a._update_timer=g.timerManager:addTimer(1,f,b,a._left_update_cd)local h=g.timeUtil:getTimeMinuteString(a._left_update_cd,true)a._lb_update_time:setText(h)end end
function removeUpdateTimer(a)if a._update_timer then g.timerManager:removeTimer(a._update_timer)end a._update_timer=nil end
function onRefresh(a)if a.proxy:getStatus()==SoloConst.SOLO_STATUS_9 then g.moduleManager.backScene()return end if a.proxy:getStatus()==SoloConst.SOLO_STATUS_15 then return end a:_showTimeStatus()a:onBtnCallback()end
function onBtnCallback(a)local b,c,d if a._isShow then c=a._showRound if c==SoloConst.SOLO_STATUS_8 or c==SoloConst.SOLO_STATUS_14 then d=true b=WorldMainBattleCell2 a.bt_huigu:setVisible(true)else b=WorldMainBattleCell a.bt_huigu:setVisible(false)end else a.bt_huigu:setVisible(false)c=a.proxy:getStatus()if c==SoloConst.SOLO_STATUS_6 or c==SoloConst.SOLO_STATUS_12 then local e=a.proxy:getSubroundByTeamType(a:getGroup())if e==5 then d=true b=WorldMainBattleCell2 else b=WorldMainBattleCell end elseif c==SoloConst.SOLO_STATUS_7 or c==SoloConst.SOLO_STATUS_8 or c==SoloConst.SOLO_STATUS_13 or c==SoloConst.SOLO_STATUS_14 then d=true b=WorldMainBattleCell2 else b=WorldMainBattleCell end end local f=1136 if g.layerManager.is_need_selfAdaptation_bg then f=f*g.layerManager.selfAdaptation_scaleX end a._listViewAdapter:regInfo(a.listview,a._pageNavigator,1,b,f)a._listViewAdapter:setTouchMovedEnabled(false)if g.mainData.worldMainBattleData.merged then a._listViewAdapter:refreshData{{}}return end local h local i=a.tabButtons.currentBtn:getTag()if i==101 then if d then h=a:getGroupData(a.proxy:getGroupFourByType(SoloConst.WIN,a._showRound,a._isShow),SoloConst.WIN)else h=a:getGroupData(a.proxy:getGroupByType(SoloConst.WIN,a._showRound,a._isShow),SoloConst.WIN)end elseif i==102 then if d then h=a:getGroupData(a.proxy:getGroupFourByType(SoloConst.LOSE,a._showRound,a._isShow),SoloConst.LOSE)else h=a:getGroupData(a.proxy:getGroupByType(SoloConst.LOSE,a._showRound,a._isShow),SoloConst.LOSE)end end a._listViewAdapter:refreshData(h)end
function getGroupData(a,b,c)local d={}for e,f in ipairs(b)do local g=a.proxy:getStatus()local h=true if a._isShow then g=a._showRound else if a.proxy:getSubroundByTeamType(a:getGroup())==5 then if g==SoloConst.SOLO_STATUS_6 then g=SoloConst.SOLO_STATUS_7 h=true elseif g==SoloConst.SOLO_STATUS_12 then g=SoloConst.SOLO_STATUS_13 h=true end end end table.insert(d,{data=f,teamType=c,round=g,isShow=a._isShow,isJump=h})end return d end
function getGroup(a)local b=a.tabButtons.currentBtn:getTag()if b==101 then return SoloConst.WIN elseif b==102 then return SoloConst.LOSE end end
function updatePowerHandler(a)local b=require"game.modules.worldSolo.WorldSoloProxy":ins()local c,d=b:checkCanUpdatePower(true)if c then b:updateFightInfo(function()a:initUpdateTimer()end)end end
function createTabEvent(a)local b={}b.Button_huigu=function()if a._showRound==SoloConst.SOLO_STATUS_8 then g.moduleManager.open(g.sceneNameConst.worldMainBattleScene3,{isShow=true,round=SoloConst.SOLO_STATUS_6},true)elseif a._showRound==SoloConst.SOLO_STATUS_14 then g.moduleManager.open(g.sceneNameConst.worldMainBattleScene3,{isShow=true,round=SoloConst.SOLO_STATUS_12},true)end end b.Button_server_review=function()g.moduleManager.open(g.sceneNameConst.worldMainBattleScene2,{isShow=true,round=SoloConst.SOLO_STATUS_8},true)end b.Button_return=function()g.moduleManager.backScene()end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,12)end b.Button_message=function()g.moduleManager.open(g.panelNameConst.worldInformationPanel)end b.Button_update=function()a:updatePowerHandler()end b.Button_zhuwei=function()local a=require"game.modules.worldSolo.WorldSoloProxy":ins()if a:checkCanOpenCheer(true)then g.moduleManager.open(g.panelNameConst.worldSoloCheerPanel)end end b.Button_barrage=function()local a=g.mainData.worldSoloData:getRoomId()g.moduleManager.open(g.panelNameConst.barragePanel,{roomId=a})end return b end
function createTabSound(a)local b={}b.Button_huigu=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_message=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_update=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_update=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhuwei=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function dispose(a)if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end a:removeUpdateTimer()a:removeNote()a._isShow=nil a._showRound=nil a.proxy=nil BarrageProxy:leaveRoom(function()end)super.dispose(a)end
function getName(a)return g.sceneNameConst.worldMainBattleScene end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldMainBattleScene2",function(...) module(...,_SM"worldSolo.components.worldMainBattle.WorldMainBattleScene",_PS)
_B(_M,"ctor",944)
function getName(a)return g.sceneNameConst.WorldMainBattleScene2 end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldMainBattleScene3",function(...) module(...,_SM"worldSolo.components.worldMainBattle.WorldMainBattleScene",_PS)
_B(_M,"ctor",944)
function getName(a)return g.sceneNameConst.WorldMainBattleScene3 end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldSoloHeroIcon",function(...) module(...,_SU"BaseUI",_PS)FormationProxy=_RM"formation.FormationProxy"STATUS_URL={"jsonUI/publicSource/icon/public_icon_legend_success.png","jsonUI/publicSource/icon/public_icon_legend_fail.png"}
_B(_M,"createInstance",199)
function ctor(a,b,...)super.ctor(a,b,...)a.img_head_bg=ImageView:create()a.img_head_bg:ignoreContentAdaptWithSize(false)a:addChild(a.img_head_bg)a.headIcon=ImageView:create()a.headIcon:ignoreContentAdaptWithSize(false)a:addChild(a.headIcon)a.iconStatus=ImageView:create()a.iconStatus:ignoreContentAdaptWithSize(false)a:addChild(a.iconStatus)end
function setData(a,b,c,d)a._userInfo=b g.util:shader(a.headIcon,0)local e=false local f=false local h=b.dress_id or 1 local i=b.utid local j=b.quality or 1 local k=b.serverId if k and k>0 then local l=g.util:getColorBgPathByQuality(j)a.img_head_bg:loadTexture(l)a.img_head_bg:setSize(CCSize(c,c))a.img_head_bg:setPosition(ccp(c/2,c/2))a:_clearHeadFrame()a.useravatarbox=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,0,nil,4)a.useravatarbox:setHeadFrameId(b.avatar_id,c)a.img_head_bg:addChild(a.useravatarbox)a.useravatarbox:setVisible(false)a.record=g.databaseManager.fashionReader:getRowById(h)local m=g.databaseManager.currentConfigReader:getHeroTypeByUtid(i)local n=a.record.head_pic[m]local o=string.format("%s%s.png",g.resPathConst.Icon,n)a.headIcon:loadTexture(o)a.headIcon:setSize(CCSize(c,c))a.headIcon:setPosition(ccp(c/2,c/2))a:removeIconArmature()if d==1 then a.iconStatus:loadTexture(STATUS_URL[1])if b.isMy then a:addIconArmature(c)end f=true elseif d==2 then a:setFail()f=true else f=false end a.iconStatus:setSize(CCSize(34,37))a:setSize(CCSize(c,c))a.iconStatus:setPositionX(a.iconStatus:getSize().width/2)a.iconStatus:setPositionY(a.headIcon:getSize().height-a.iconStatus:getSize().height/2)e=true end a.img_head_bg:setVisible(e)a.headIcon:setVisible(e)a.iconStatus:setVisible(f)if e then a:setTouchEnabled(true)a:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)else a:setTouchEnabled(false)end end
function _clearHeadFrame(a)if not tolua.isnull(a.useravatarbox)then a.useravatarbox:dispose()a.useravatarbox=nil end end
function showAvatar(a,b)a.useravatarbox:setVisible(b)end
function iconSelected(a,b,c)if c==TOUCH_EVENT_ENDED then FormationProxy:ins():sendGetOtherPositionInfoByMethod("lordwar.getBattleDataOfUser",{a._userInfo.serverId,a._userInfo.pid})end end
function setFail(a)a.iconStatus:setVisible(true)a.iconStatus:loadTexture(STATUS_URL[2])g.util:shader(a.headIcon,1)end
function clearData(a)a.headIcon:setVisible(false)a.iconStatus:setVisible(false)a.img_head_bg:setVisible(false)end
function createIconArmature(a)g.assetManager:loadRes"common/qunxiongzhengbaTX_sheng"local b=CCArmature:create"qunxiongzhengbaTX_sheng"local c=b:getAnimation()c:play("qunxiongzhengbaTX_sheng",-1,-1,1)b:setAnchorPoint(ccp(.5,.5))return b end
function addIconArmature(a,b)if a.iconArmature==nil then a.iconArmature=a:createIconArmature()a.iconArmature:setScale(b/120)a.headIcon:addNode(a.iconArmature)end end
_B(_M,"removeIconArmature",3082)
function dispose(a)a:removeIconArmature()a._userInfo=nil a:_clearHeadFrame()super.dispose(a)end end)
_R("game/modules/worldSolo/components/worldMainBattle/WorldSoloHeroInfo",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2333)
function init(a)
a.panel=g.baseJsonUI:new("UI_legend_of_empire_headFrame_cell")
a:addChild(a.panel)
a.panel_pos=a.panel:getUIByName("Panel_ZDL")
a.lb_name=a.panel:getUIByName("Label_name")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a.fc_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_pos:addChild(a.fc_text)
a.panel:setVisible(false)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=b.serverId
if c and c>0 then
a.panel:setVisible(true)
a.lb_name:setText(string.format("%s %s",b.uname,b.serverName))
a.fc_text:setText(b.fightForce)
local d=b["quality"]or 0
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a.lb_name:setColor(e)
else
a.panel:setVisible(false)
end
end
function clearData(a)a.panel:setVisible(false)end end)
_R("game/modules/worldSolo/item/SoloUserItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function setData(a,b,c,d)
a.uname=b["uname"]
a.bet_num=b["bet_num"]
a.quality=b["quality"]
a.rank=b["rank"]
a.pid=b["pid"]
a.dress_id=b["dress_id"]
a.serverId=b["serverId"]or 0
a.uid=b["uid"]
a.utid=b["utid"]
a.avatar_id=b["avatar_id"]or 0
a.level=b["level"]
a.vip=b["vip"]
a.fightForce=b["fightForce"]
local e={}
local f=b["winRate"]or{}
for g,h in pairs(f)do
e[tonumber(g)]=h
end
a.winRate=e
a.index=c
a.teamType=d
a.serverName=string.format(".s%s",a.serverId%10000)
a.isMy=a:checkIsMy()
end
function checkIsValid(a)
if a.serverId and a.serverId>0 then
return true
end
end
function checkIsMy(a)
local b=g.mainData.userdata.server_id
local c=g.mainData.userdata.pid
local d=b..c
return d==(a.serverId..a.pid)
end end)
_R("game/modules/worldSolo/mobai/WorldSoloMobaiItem",function(...) module(...,_SU"BaseUI",_PS)
WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"
_proxy=nil
_info=nil
_B(_M,"dispose",2508)
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=WorldSoloProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_mobai_cell")
a._con_size=a._panel:getSize()
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_title=a._panel:getUIByName("Image_title")
a._lb_name=a._panel:getUIByName("Label_name")
local b=a._panel:getUIByName("Panel_ZDL")
a._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a._lb_force:setPositionY(3)
b:addChild(a._lb_force)
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._path_titles={"public_word_legend_sehngguanjun","public_word_legend_shengyajun","public_word_legend_baiguanjun"}
end
function setInfo(a,b)a._info=b a:updateLayout()end
function updateLayout(a)
if not a._info then
return
end
local b=string.format(".s%s",a._info.serverId%10000)
local c=string.format("%s %s",(a._info["uname"]or" "),(b or""))
a._lb_name:setText(c)
local d=a._info["quality"]or 0
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(e)
local f=a._info["fightForce"]or 0
a._lb_force:setText(tostring(f))
local h=a._info["rank"]
local i=string.format("%s%s.png",g.resPathConst.PublicWordSource,a._path_titles[h])
a._img_title:loadTexture(i)
a:removeLihui()
local j=a._info["dress_id"]
local k=a._info["utid"]
local l=g.databaseManager.heroReader:getInfoById(k)
local m=nil
local n=l["sex"]
if j then
local o=g.databaseManager.fashionReader:getRowById(j)
m=o["lihui_id"][n]
else
m=l["lh_id"]
end
if m then
local p=a._panel:getUIByName("Panel_hero_position")
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(m)
a._lihui_sprite:setAnchorPoint(ccp(0.5,0))
a._lihui_sprite:setScale(0.8)
p:addChild(a._lihui_sprite)
end
end
_B(_M,"removeLihui",3191,"createEventTable",533,"createTabSound",533,"createInstance",239) end)
_R("game/modules/worldSolo/mobai/WorldSoloMobaiProxy",function(...) module(...,_SC"BaseProxy",_PS)
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_LORDWAR_GET_TOP end
_B(_M,"_moduleRequestArgs",37,"essentialData",37)
function parseData(a,b)g.mainData.worldSoloData:setTopsUser(b)end
function checkCanMobai(a,b)return g.mainData.worldSoloData:checkCanMobai(b)end
function sendMobai(a,b)
if not b then
return
end
if not a:checkCanMobai(true)then
return
end
local c=g.databaseManager.soloConfigReader:getConfig()
local d=c["wish_cost"]
local e=d[b]
local f=e[1]
if f~=g.priceTypeConst.ITEM then
if not g.spendManager:checkIsEnoughByInfo(f,e[3],true)then
return
end
end
g.network:sendMsg(g.netConst.CS_LORDWAR_MOBAI,
function(c,d)
a:onMobaiSuccess(c,b)
end,
{b-1})
end
function onMobaiSuccess(a,b,c)
if b=="ok"then
local d=g.timeManager:getServerTime()
g.mainData.worldSoloData:setMobaiTime(d)
local e=g.databaseManager.soloConfigReader:getConfig()
local f=e["wish_cost"]
local h=f[c]
g.spendManager:spendByInfo(h[1],h[3])
local i="wish_reward"..c
local j=e[i]
if j then
g.rewardManager:addRewardsByFixTb(j,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,j)
end
sendNotification(g.noteConst.SOLO_MOBAI_SUCCESS)
end
end end)
_R("game/modules/worldSolo/mobai/WorldSoloMobaiRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)_panel=nil _proxy=nil
_B(_M,"dispose",4537)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_mobai_reward_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_name=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._list_view=a._panel:getUIByName("ListView_rewards")
end
_B(_M,"setData",3007)
function updateCell(a)
if not a._data then
return
end
a._lb_name:setText(a._data["name"])
a._list_view:removeAllItems()
a._list_view:setItemsMargin(20)
for b,c in ipairs(a._data["reward"])do
local d=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_5,true)
a._list_view:pushBackCustomItem(d)
end
end
_B(_M,"setSelected",2,"cancelSelected",2,"createEventTable",533,"createTabSound",533) end)
_R("game/modules/worldSolo/mobai/WorldSoloMobaiRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloProxy=_RM"worldSolo.WorldSoloProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloMobaiRewardCell=_RM"worldSolo.mobai.WorldSoloMobaiRewardCell"
_proxy=nil
_B(_M,"dispose",4040)
function ctor(a,b,c)
super.ctor(a)
a._user_data=c
a._proxy=WorldSoloProxy:ins()
a:initLayout()
a:updateLayout()
a:setOutSideClose(true)
end
_B(_M,"initLayout",7147)
function updateLayout(a)
local b=g.databaseManager.soloConfigReader:getConfig()
local c=b["wish_name"]
local d=b["wish_cost"]
local e={}
for f,h in ipairs(d)do
local i={}
local j=c[f]or""
i["name"]=j
local k="wish_reward"..f
local l=b[k]
i["reward"]=l
table.insert(e,i)
end
a._list_adapter:resetData(e)
end
_B(_M,"createEventTab",533,"createTabSound",533)
function getName(a)return g.panelNameConst.worldSoloMobaiRewardPanel end end)
_R("game/modules/worldSolo/mobai/WorldSoloMobaiSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldSoloMobaiProxy=_RM"worldSolo.mobai.WorldSoloMobaiProxy"
_proxy=nil
_user_data=nil
function dispose(a)
a._user_data=nil
a:removeLihui()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=WorldSoloMobaiProxy:ins()
a:initLayout()
a:updateLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_mobaiguanjun")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
local b=a._panel:getUIByName("Panel_ZDL")
a._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE)
b:addChild(a._lb_force)
local c=g.databaseManager.soloConfigReader:getConfig()
local d=c["wish_cost"]
local e=a._panel:getUIByName("Image_icon_chuji")
local f=a._panel:getUIByName("Image_icon_zhongji")
local h=a._panel:getUIByName("Image_icon_gaoji")
local i=a._panel:getUIByName("Label_gold_chuji")
local j=a._panel:getUIByName("Label_gold_zhongji")
local k=a._panel:getUIByName("Label_gold_gaoji")
g.util.addLabelStroke(i,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(j,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(k,ccc3(0x82,0x24,0x0f))
local l={e,f,h}
local m={i,j,k}
for n,o in ipairs(d)do
local p=o[1]
local q=o[3]
local r=g.priceIconFactory:getPriceIconPath(p)
l[n]:loadTexture(r)
m[n]:setText(q)
end
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
end
function updateLayout(a)
local b=g.mainData.worldSoloData:getTopsUser()or{}
a._user_data=b[1]
if not a._user_data then
return
end
local c=string.format(".s%s",a._user_data.serverId%10000)
local d=string.format("%s %s",(a._user_data["uname"]or" "),(c or""))
a._lb_name:setText(d)
local e=a._user_data["quality"]or 0
local f=ccc3(g.qualityColourConst.getColourByQualityId(e))
a._lb_name:setColor(f)
a._lb_force:setText(a._user_data["fightForce"])
a:removeLihui()
local h=a._user_data["dress_id"]
local i=a._user_data["utid"]
local j=g.databaseManager.heroReader:getInfoById(i)
local k=nil
local l=j["sex"]
if h then
local m=g.databaseManager.fashionReader:getRowById(h)
k=m["lihui_id"][l]
else
k=j["lh_id"]
end
if k then
local n=a._panel:getUIByName("Panel_position")
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(k)
a._lihui_sprite:setScale(0.85)
n:addChild(a._lihui_sprite)
end
end
_B(_M,"removeLihui",3191)
function mobaiHandler(a,b)a._proxy:sendMobai(b)end
function scanHandler(a)g.moduleManager.open(g.panelNameConst.worldSoloMobaiRewardPanel)end
_B(_M,"createEventTab",6018,"createTabSound",5106)
function getName(a)return g.panelNameConst.worldSoloMobaiSelectPanel end end)
_R("game/modules/worldSolo/mobai/WorldSoloMobaiUI",function(...) module(...,_SU"BaseUI",_PS)WorldSoloMobaiProxy=_RM"worldSolo.mobai.WorldSoloMobaiProxy"WorldSoloMobaiItem=_RM"worldSolo.mobai.WorldSoloMobaiItem"UIEffectUtil=require"ui.UIEffectUtil"_proxy=nil
function dispose(a)a._proxy=nil a:removeMobaiItems()super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b,c)a._proxy=WorldSoloMobaiProxy:ins()a:initLayout()end
function setDelayTime(a,b)b=0 local c=g.mainData.worldSoloData:getTopsUser()if c and#c>0 then a:dataReady()else if b>0 then g.util:performWithDelay(a,function()a._proxy:checkDataAvialable(function()a:dataReady()end)end,b)else a._proxy:checkDataAvialable(function()a:dataReady()end)end end end
_B(_M,"dataReady",183)
function initLayout(a)a._panel=g.baseJsonUI:new"UI_legend_of_empire_mobai"a:setSize(a._panel:getSize())a:addChild(a._panel)local b=a._panel:getUIByName"Panel_effects"a._mobai_up_effect=UIEffectUtil:playArmature("kuafuTX_jingjichangmobai_1",nil,ccp(568,320),0,a._panel,0)a._mobai_down_effect=UIEffectUtil:playArmature("kuafuTX_jingjichangmobai_2",nil,ccp(568,320),0,b,0)end
function updateLayout(a)local b=a._panel:getUIByName"Panel_noe"local c=a._panel:getUIByName"Panel_two"local d=a._panel:getUIByName"Panel_three"a:removeMobaiItems()a._mobai_items={}local e={b,c,d}local f=g.mainData.worldSoloData:getTopsUser()or{}for h,i in ipairs(f)do local j=e[h]local k=WorldSoloMobaiItem:new()k:setInfo(i)j:addChild(k)table.insert(a._mobai_items,k)end end
function removeMobaiItems(a)if a._mobai_items then for b,c in pairs(a._mobai_items)do c:dispose()c:removeFromParentAndCleanup(true)end end a._mobai_items=nil end
_B(_M,"createEventTable",533,"createTabSound",533,"createInstance",239) end)
