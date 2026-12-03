local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/legionCross/EnLegionCrossProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3,"essentialData",683)
function enterLegionCross(a)
local b=g.mainData.legionCrossData:getRound()
if b==g.legionConst.CROSS_STATUS_0 then
g.moduleManager.open(g.sceneNameConst.legionCrossScene,nil,true)
elseif b==g.legionConst.CROSS_STATUS_8 then
g.moduleManager.open(g.panelNameConst.legionCrossMobaiPanel)
else
g.moduleManager.open(g.sceneNameConst.legionCrossScene,nil,true)
end
end end)
_R("game/modules/legionCross/LegionCrossProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _my_battle_record=nil
_B(_M,"ins",951,"ctor",2220)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSCLANBATTLE_GETINFO end
_B(_M,"_moduleRequestArgs",37,"essentialData",37)
function parseData(a,b)g.mainData.legionCrossData:parseData(b)end
function getSessionNum(a)
local b=a._config["sess"]
local c=g.mainData.legionCrossData:checkIsInOpenTime()
if c then
return b
elseif g.mainData.legionCrossData:isEndTimeAfter()then
return b
else
return math.max(b-1,1)
end
end
_B(_M,"getRound",908,"getStatus",909)
function getLessTime(a)return g.mainData.legionCrossData:getLessTime()end
function getSignTime(a)
return g.mainData.legionCrossData.sign_begin,g.mainData.legionCrossData.sign_end
end
function getSignLastTime(a)return a._config["applyTime"]end
function sendEnter(a)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_ENTER,
function(a,b)
end,{})
end
function sendLeave(a)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_LEAVE,
function(a,b)
end,{})
end
function getServerList(a)return g.mainData.legionCrossData:getServerList()end
function sendGetServerList(a,b)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_SERVER,
function(a,c)
g.mainData.legionCrossData:setServerList(a)
if b then
b()
end
end,{})
end
function checkHaveSign(a)return g.mainData.legionCrossData:checkHaveSign()end
function checkCanSign(a,b)return g.mainData.legionCrossData:checkCanSign(b)end
function sendSign(a,b)
if a:checkCanSign(true)then
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_SIGN,
function(a,c)
if a["ret"]=="ok"then
g.alertSuspend:showAlert(lang("legion_battle_sign_suc"))
elseif a["ret"]=="have"then
g.alertSuspend:showAlert(lang("ui_2402"))
end
local d=a["register_time"]
g.mainData.legionCrossData:setRegisterTime(d)
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
if b then
b()
end
end,{})
end
end
function getPowerUpdateTime(a)return g.mainData.legionCrossData:getPowerUpdateTime()end
function checkCanUpdatePower(a,b)
local c=a:getRound()
local d=a:getStatus()
local e=g.mainData.legionCrossData.subRound
if c<=g.legionConst.CROSS_STATUS_1 then
if b then
g.alertSuspend:showAlert(lang("translate_1466"))
end
return
elseif c==g.legionConst.CROSS_STATUS_8 then
if b then
g.alertSuspend:showAlert(lang("translate_160"))
end
return
end
local f=function()
local c=a:getPowerUpdateTime()
local d=g.timeManager:getServerTime()
if c>0 then
local e=a._config["refresh_cd"]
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
local d=c+1
if d>g.legionConst.CROSS_STATUS_7 then
return f()
end
if a:checkIsBattleRound(d)then
local e=g.timeManager:getServerTime()
local h=g.mainData.legionCrossData.statusTimeMap[d]
local i=a._config["refresh_limit"]
if e<=h and h-e<=i then
if b then
g.alertSuspend:showAlert(string.format(lang("translate_1467"),i))
end
return false,0
else
return f()
end
else
return f()
end
end
local i=function(b)
local c=g.timeManager:getServerTime()
local d=g.mainData.legionCrossData.statusTimeMap[b]
if c>=d then
for e=1,5 do
if c<d+a._config["promotion_time"]*e then
return e-1
end
end
end
end
if c<=g.legionConst.CROSS_STATUS_3 then
if a:checkHaveSign()then
if c==g.legionConst.CROSS_STATUS_3 then
if d<g.legionConst.FIGHTEND then
if b then
g.alertSuspend:showAlert(lang("solo_in_battle_time_update_tip"))
end
return false,0
else
return h()
end
else
return h()
end
else
if b then
g.alertSuspend:showAlert(lang("translate_1468"))
end
return false,0
end
end
local j=g.mainData.legionCrossData:checkMyLegionInTeam(c-1)
if not j then
if b then
g.alertSuspend:showAlert(lang("translate_1469"))
end
return false,0
end
if a:checkIsBattleRound(c)then
if d<g.legionConst.FIGHTEND then
local k=g.timeManager:getServerTime()
local l=g.mainData.legionCrossData.statusTimeMap[c]
local m=a._config["refresh_limit"]
local n=a._config["promotion_time"]*(e+1)
local o=i(c)
if o and o>0 and o>e then
if b then
g.alertSuspend:showAlert(lang("solo_in_battle_time_update_tip"))
end
return false,0
end
local p=l+n
if p-k<=m then
if b then
g.alertSuspend:showAlert(string.format(lang("translate_1467"),m))
end
return false,0
else
return f()
end
end
end
return h()
end
function sendUpdateFightInfo(a,b)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_UPDATEPOWER,
function(a,c)
if a=="ok"then
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
g.alertSuspend:showFightForce()
g.mainData.legionCrossData:setPowerUpdateTime(g.timeManager:getServerTime())
if b then
b()
end
elseif a=="joined"then
g.alertSuspend:showAlert(lang("translate_1470"))
end
end,
{})
end
function getHaveBuyStreakNum(a,b)return g.mainData.legionCrossData:getHaveBuyStreakNum(b)end
function getCanBuyStreakTimes(a,b)
local c=a:getHaveBuyStreakNum(b)
local d=#(a._config["continue_win_cost"]or{})
return math.max(d-c,0)
end
function getBuyStreakTimesCost(a,b)local c=a._config["continue_win_cost"]return c[b]end
function checkCanAddStreak(a,b,c)
if g.mainData.legionCrossData:checkCanAddStreak(b,c)then
local d=a._config["continue_win_cost"]
local e=a:getHaveBuyStreakNum(b)
local f=d[e+1]
if g.costManager:isCostEnough(f,true)then
return true
end
end
end
function sendBuyStreakTimes(a,b,c,d,e)
if not a:checkCanAddStreak(b,true)then
return
end
if g.costManager:isCostEnough(d,true)then
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_BUY_STREAK,function(a,f)
g.mainData.legionCrossData:successBuyStreakByRound(b,c)
g.costManager:spend(d)
if e then
e()
end
g.alertSuspend:showAlert(lang("qw_33"))
sendNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE)
end,{c})
end
end
function getInspireTimesByRound(a,b)
return g.mainData.legionCrossData:getInspireTimesByRound(b)
end
function getInspireDataByRound(a,b)
return g.mainData.legionCrossData:getInspireDataByRound(b)
end
function checkCanInspire(a,b,c,d)
if g.mainData.legionCrossData:checkCanInspire(b,d)then
local e=a._config["inspire_cost"][c]
if g.costManager:isCostEnough(e,true)then
return true
end
end
end
function sendInspire(a,b,c,d)
if a:checkCanInspire(b,c,true)then
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_INSPIRE,function(e,f)
g.mainData.legionCrossData:successInspireByRound(b,c,1)
local h=a._config["inspire_cost"][c]
g.costManager:spend(h)
if d then
d()
end
g.alertSuspend:showAlert(lang("translate_1471"))
sendNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE)
end,{c-1})
end
end
function sendGetInspireInfo(a,b)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_INSINFO,function(a,c)
if b then
b(a)
end
end,{})
end
function checkIsBattleRound(a,b)
if b==g.legionConst.CROSS_STATUS_0 or b==g.legionConst.CROSS_STATUS_1 or b==g.legionConst.CROSS_STATUS_2
or b==g.legionConst.CROSS_STATUS_8 then
return false
else
return true
end
end
function getShowTimeDesByRound(a,b)
local c=""
if b==g.legionConst.CROSS_STATUS_0 then
c=lang("solo_zyl_17")
elseif b==g.legionConst.CROSS_STATUS_1 then
c=lang("solo_zyl_17")
elseif b==g.legionConst.CROSS_STATUS_2 then
c=lang("solo_zyl_17")
elseif b==g.legionConst.CROSS_STATUS_3 then
c=lang("ui_2440")
elseif b==g.legionConst.CROSS_STATUS_4 then
c=lang("ui_2420")
elseif b==g.legionConst.CROSS_STATUS_5 then
c=lang("translate_1474")
elseif b==g.legionConst.CROSS_STATUS_6 then
c=lang("ui_4856")
elseif b==g.legionConst.CROSS_STATUS_7 then
c=lang("translate_1475")
elseif b==g.legionConst.CROSS_STATUS_8 then
c=lang("ui_2131")
end
return c
end
function getNameByRound(a,b)
if b==g.legionConst.CROSS_STATUS_3 then
return lang("ui_2440")
elseif b==g.legionConst.CROSS_STATUS_4 then
return lang("translate_166")
elseif b==g.legionConst.CROSS_STATUS_5 then
return lang("translate_167")
elseif b==g.legionConst.CROSS_STATUS_6 then
return lang("ui_4856")
elseif b==g.legionConst.CROSS_STATUS_7 then
return lang("translate_169")
end
end
function getHaveAttackInfoRed(a)
local b=a:getRound()
local c=g.mainData.legionCrossData:checkCanShowInspireRed(b)
local d=g.mainData.legionCrossData:checkCanShowStreakRed(b)
return c or d
end
function checkCurFightIsWin(a)
local b=false
local c=a:getRound()
local d=a:getStatus()
local e=""
local f=a:checkHaveSign()
if f then
if c==g.legionConst.CROSS_STATUS_2 then
b=true
elseif a:checkIsBattleRound(c)then
local h=0
if c==g.legionConst.CROSS_STATUS_3 then
if d>=g.legionConst.FIGHTEND then
local i=g.mainData.legionCrossData:getBattleInfo()
if i then
h=c
else
b=true
end
else
b=true
end
else
if d>=g.legionConst.FIGHTEND then
h=c
else
h=c-1
end
end
if not b and h>0 then
b=g.mainData.legionCrossData:checkMyLegionInTeam(h)
e=lang("translate_1476")
end
end
end
return b,e
end end)
_R("game/modules/legionCross/LegionCrossRedManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil
_B(_M,"ins",951,"dispose",167,"removeNoter",2,"ctor",137,"addNoter",2)
function updateRedState(a,b)
local c=g.mainData.legionCrossData:checkCanSign()
local d=g.mainData.legionCrossData:checkCanMobai()
local e=g.mainData.legionCrossData:getRound()
local f=g.mainData.legionCrossData:checkCanShowStreakRed(e)
local h=g.mainData.legionCrossData:checkCanShowInspireRed(e)
local i=c or d or f or h
if i==nil then
i=false
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,
{key=g.menuConst.MAIN_MENU_LEGIONCROSSBATTLE,isShow=i,isAct=true,isOpen=false})
end end)
_R("game/modules/legionCross/LegionCrossRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_award_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_title=a._panel:getUIByName("Label_title")
g.util.addLabelStroke(a._lb_title)
a._list_view=a._panel:getUIByName("ListView_award")
end
_B(_M,"setData",3008)
function updateLayout(a)
if not a._data then
return
end
a._lb_title:setText(a._data["title"])
a._list_view:removeAllItems()
a._list_view:setItemsMargin(20)
for b,c in ipairs(a._data["reward"])do
local d=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_4,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a._list_view:pushBackCustomItem(d)
end
end
_B(_M,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/legionCross/LegionCrossRewardScanPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
LegionCrossRewardCell=_RM"legionCross.LegionCrossRewardCell"
_proxy=nil
_B(_M,"dispose",4037,"ctor",2322)
function dataReady(a)
a:initLayout()
a:updateList(1)
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_award")
a:addWidget(a._panel)
a._list_view=a._panel:getUIByName("ListView_check")
a._btn_up=a._panel:getUIByName("Button_up")
a._btn_down=a._panel:getUIByName("Button_down")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_up,a._btn_down}
local c={}
c[a._btn_up]=function()a:updateList(1)end
c[a._btn_down]=function()a:updateList(2)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,LegionCrossRewardCell,170,5)
end
function updateList(a,b)
a._type=b or 1
local c=a:getRewardScanData(a._type)or{}
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(c)
end
function getRewardScanData(a,b)
if not a._reward_data then
a._reward_data={}
end
if a._reward_data[b]then
return a._reward_data[b]
end
local c=g.databaseManager.crossClanBattleRewardReader:getAllIds()
local d={}
local e={}
for f,h in ipairs(c)do
local i=g.databaseManager.crossClanBattleRewardReader:getRowById(h)
local j={}
j["title"]=i["title"]
j["rank"]=i["rank"]
j["reward"]=i["rank_reward1"]
table.insert(d,j)
local k={}
k["title"]=i["title"]
k["rank"]=i["rank"]
k["reward"]=i["rank_reward2"]
table.insert(e,k)
end
a._reward_data[1]=d
a._reward_data[2]=e
return a._reward_data[b]
end
function getName(a)return g.panelNameConst.legionCrossRewardScanPanel end end)
_R("game/modules/legionCross/LegionCrossScene",function(...) module(...,_SU"BaseScene",_PS)LegionCrossProxy=_RM"legionCross.LegionCrossProxy"LegionCrossServerCell=_RM"legionCross.LegionCrossServerCell"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"UIEffectUtil=require"ui.UIEffectUtil"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"
function dispose(a)a._left_cd_time=0 a:removeNoter()a:removeBindable()a:removeRes()a:removeCdTimer()if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil if a._time_adapter then a._time_adapter:dispose()end a._time_adapter=nil super.dispose(a)end
_B(_M,"removeCdTimer",2562)
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_RANK_CHANGE,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a.statusChange,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE,a.updateRed,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE,a.updateRed,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_RANK_CHANGE,a.updateAttackStatus,a)end
_B(_M,"addBindable",2,"removeBindable",2)
function removeRes(a)g.assetManager:removeRes"common/UI_qianjunzhengbasaiTX_baoming_dahuo"g.assetManager:removeRes"common/UI_qianjunzhengbasaiTX_baoming_saoguang"g.assetManager:removeRes"common/UI_qianjunzhengbasaiTX_baoming_xiaohuo"g.assetManager:removeRes"arenaCs/dianfengduijueTX_jinruzhanchang_huolizi"end
function loadRes(a)g.assetManager:loadRes"common/UI_qianjunzhengbasaiTX_baoming_dahuo"g.assetManager:loadRes"common/UI_qianjunzhengbasaiTX_baoming_saoguang"g.assetManager:loadRes"common/UI_qianjunzhengbasaiTX_baoming_xiaohuo"g.assetManager:loadRes"arenaCs/dianfengduijueTX_jinruzhanchang_huolizi"end
function ctor(a,b)super.ctor(a,b)a._proxy=LegionCrossProxy:ins()a._proxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)local b=function()a:sceneReady()a._proxy:sendEnter()a:loadRes()a:initLayout()a:addNoter()a:addBindable()a:statusChange()a:updateAttackStatus()end if a._proxy:getServerList()then b()else a._proxy:sendGetServerList(b)end end
_B(_M,"sceneReady",228)
function initLayout(a)a._panel=g.baseJsonUI:new"UI_crossClanBattle_main"a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a._panel)a._lb_time_des=a._panel:getUIByName"Label_timeWord"a._lb_time=a._panel:getUIByName"Label_time"a._lb_state=a._panel:getUIByName"Label_current"a._lb_jie=a._panel:getUIByName"Label_littleTitle"a._lb_jie:setText(string.format(lang"translate_1477",a._proxy:getSessionNum()))a._lb_lose=a._panel:getUIByName"Label_lose"g.util.addLabelStroke(a._lb_time_des)g.util.addLabelStroke(a._lb_time)g.util.addLabelStroke(a._lb_jie)g.util.addLabelStroke(a._lb_state)g.util.addLabelStroke(a._lb_lose)a._btn_sign=a._panel:getUIByName"Button_sign"a._btn_enter=a._panel:getUIByName"Button_fight"a._btn_zhanji=a._panel:getUIByName"Button_zhanji"a._btn_attackInfo=a._panel:getUIByName"Button_message"a._btn_have_sign=a._panel:getUIByName"Button_signed"a._btn_server_open=a._panel:getUIByName"Button_open"a._btn_enter:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_zhanji:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_attackInfo:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_have_sign:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._img_server=a._panel:getUIByName"Image_serverList"a._img_server:setVisible(false)a._img_sign_red=a._panel:getUIByName"Image_sign_red"a._img_attack_red=a._panel:getUIByName"Image_message_red"local b=a._panel:getUIByName"ListView_serverList"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,LegionCrossServerCell,30)local c=a._proxy:getServerList()or{}a._list_adapter:resetData(c)UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_baoming_saoguang",nil,ccp(0,0),0,a._btn_sign)UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_baoming_xiaohuo",nil,ccp(568,320),0,a._panel,0)local d=a._panel:getUIByName"Image_name"UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_baoming_dahuo",nil,ccp(0,0),0,d)UIEffectUtil:playArmature("dianfengduijueTX_jinruzhanchang_huolizi",nil,ccp(568,320),0,a._panel,0)end
function updateRed(a)local b=a._proxy:checkCanSign()a._img_sign_red:setVisible(b)local c=a._proxy:getHaveAttackInfoRed()a._img_attack_red:setVisible(c)end
function statusChange(a)local b=0 local c=false local d=true local e=true local f=false local h=false local i=a._proxy:checkHaveSign()a._round=a._proxy:getRound()if a._round==g.legionConst.CROSS_STATUS_0 or a._round==g.legionConst.CROSS_STATUS_1 then d=false e=false elseif a._round==g.legionConst.CROSS_STATUS_2 then if not i then c=true else f=true h=true end e=false d=false elseif a._round>=g.legionConst.CROSS_STATUS_3 and a._round<=g.legionConst.CROSS_STATUS_7 then if a._round==g.legionConst.CROSS_STATUS_3 then local j=a._proxy:getStatus()if j>=g.legionConst.FIGHTEND then e=true else e=false end d=true f=true else e=true d=true f=true end elseif a._round==g.legionConst.CROSS_STATUS_8 then local k=g.moduleManager:checkHasOpenPanel(g.panelNameConst.legionCrossMobaiPanel)if not k then local l=.05 local m=function()a:closeHandler()g.moduleManager.open(g.panelNameConst.legionCrossMobaiPanel)end g.util:performWithDelay(a,m,l)end e=false d=true f=true end if d then if not i then d=false f=false end end g.util:shader(a._btn_attackInfo,0,true)a._btn_sign:setVisible(c)a._btn_zhanji:setVisible(d)a._btn_enter:setVisible(e)a._btn_attackInfo:setVisible(f)a._btn_have_sign:setVisible(h)if h then g.util:shader(a._btn_have_sign,1,true)a._btn_have_sign:setTouchEnabled(false)end a:initCdTimer()a:updateRed()end
function updateAttackStatus(a)local b=a._proxy:checkCurFightIsWin()local c=a._btn_attackInfo:isVisible()if c and not b then g.util:shader(a._btn_attackInfo,1,true)a._lb_lose:setVisible(true)else a._lb_lose:setVisible(false)end end
function getLessTime(a)local b=g.timeManager:getServerTime()local c=a._proxy:getLessTime()local d=a._proxy:getShowTimeDesByRound(a._round+1)local e=string.format(lang"translate_1478",d)local f=""local h=true local i=a._proxy:checkHaveSign()local j=false if a._round==g.legionConst.CROSS_STATUS_2 then local k=a._proxy:getSignTime()local l=a._proxy:getSignLastTime()if k+l-b>0 then e=lang(lang"translate_1479")c=k+l-b if not i then j=true end else j=false end elseif a._proxy:checkIsBattleRound(a._round)then local m=a._proxy:getStatus()if m<g.legionConst.FIGHTEND then local n=a._proxy:getShowTimeDesByRound(a._round)f=string.format(lang"translate_1480",n)h=false else if a._round==g.legionConst.CROSS_STATUS_7 then e=string.format(lang"translate_1481",d)end end end a._lb_time_des:setVisible(h)a._lb_time_des:setText(e)a._lb_time:setVisible(h)a._lb_state:setVisible(not h)a._lb_state:setText(f)a._btn_sign:setVisible(j)return c end
function initCdTimer(a)if a._time_adapter then local b=a:getLessTime()a._time_adapter:setLessTime(b)if b<=0 then a._lb_time_des:setText""a._lb_time:setText""end return end a._time_adapter=LessTimeLabelAdapter:new()a._time_adapter:regInfo(a._lb_time,a.lessTimerChangeFunc,a,a.lessTimerComplete,a)a._time_adapter:setLessTime(a:getLessTime())end
_B(_M,"lessTimerChangeFunc",2183)
function lessTimerComplete(a)a._time_adapter:setLessTime(a:getLessTime())end
function signHandler(a)a._proxy:sendSign(function()a:statusChange()end)end
_B(_M,"zhanJiHandler",1155)
function attackInfoHandler(a)local b,c=a._proxy:checkCurFightIsWin()if b then g.moduleManager.open(g.panelNameConst.legionCrossTeamPanel)else g.alertSuspend:showAlert(c)end end
_B(_M,"rewardScanHandler",1156,"explainHandler",1416)
function fightHandler(a)g.moduleManager.open(g.sceneNameConst.legionCrossBattleScene,nil,true)end
_B(_M,"openServerHandler",3774,"closeServerHandler",6339)
function closeHandler(a)a._proxy:sendLeave()g.moduleManager.backScene()end
function createEventTable(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_sign=function()a:signHandler()end b.Button_zhanji=function()a:zhanJiHandler()end b.Button_message=function()a:attackInfoHandler()end b.Button_reward=function()a:rewardScanHandler()end b.Button_explain=function()a:explainHandler()end b.Button_fight=function()a:fightHandler()end b.Button_open=function()a:openServerHandler()end b.Button_close=function()a:closeServerHandler()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_sign=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhanji=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_message=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fight=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_open=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_close=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function backScene(a)super.backScene(a)a:statusChange()a:updateAttackStatus()end end)
_R("game/modules/legionCross/LegionCrossServerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",954,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_serverList_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_index=a._panel:getUIByName("Label_serverNumber")
a._lb_server=a._panel:getUIByName("Label_serverName")
g.util.addLabelStroke(a._lb_index,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_server,ccc3(0,0,0))
end
_B(_M,"setData",3636,"updateCell",3290) end)
_R("game/modules/legionCross/battle/LegionCrossBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LINE_IMAGE_URL={"jsonUI/publicSource/line/public_line_legend_light1.png","jsonUI/publicSource/line/public_line_legend_light2.png","jsonUI/publicSource/line/public_line_legend_light3.png"}
LINE_IMAGE_GRAY_URL={"jsonUI/publicSource/line/public_line_legend_hui1.png","jsonUI/publicSource/line/public_line_legend_hui2.png","jsonUI/publicSource/line/public_line_legend_hui3.png"}
IMAGE_TITLE={"jsonUI/publicSource/word/public_word_legend_siqiang.png","jsonUI/publicSource/word/public_word_qianjunzhengbaguanjunxiao.png"}
KUANG_IMAGE={"jsonUI/publicSource/icon/public_icon_baqiang.png","jsonUI/publicSource/icon/public_icon_siqiangnei.png"}
MID_KUANG_IMAGE={"jsonUI/publicSource/icon/public_icon_siqiang.png","jsonUI/publicSource/icon/public_icon_guanjun.png"}
LegionCrossLegionIcon=_RM"legionCross.battle.LegionCrossLegionIcon"
LegionCrossInfoIcon=_RM"legionCross.battle.LegionCrossInfoIcon"
LegionCrossBattleProxy=_RM"legionCross.battle.LegionCrossBattleProxy"
UIEffectUtil=_RU"UIEffectUtil"
function dispose(a)
a._panel=nil
a:removeIcons()
super.dispose(a)
end
function removeIcons(a)
if a._legion_icon1 then
for b=1,5 do
a["_legion_icon"..b]:dispose()
a["_legion_icon"..b]:removeFromParentAndCleanup(true)
a["_legion_icon"..b]=nil
end
end
if a._info_icon1 then
for c=1,5 do
a["_info_icon"..c]:dispose()
a["_info_icon"..c]:removeFromParentAndCleanup(true)
a["_info_icon"..c]=nil
end
end
for d=1,5 do
if a["_armature_icon"..d]then
a["_armature_icon"..d]:removeFromParentAndCleanup(true)
a["_armature_icon"..d]=nil
end
end
if a._armature_icon5_down then
a._armature_icon5_down:removeFromParentAndCleanup(true)
a._armature_icon5_down=nil
end
end
function clearIcons(a)
if a._legion_icon1 then
for b=1,5 do
a["_legion_icon"..b]:clearData()
end
end
if a._info_icon1 then
for c=1,5 do
a["_info_icon"..c]:clearData()
end
end
for d=1,5 do
if a["_armature_icon"..d]then
a["_armature_icon"..d]:removeFromParentAndCleanup(true)
a["_armature_icon"..d]=nil
end
end
if a._armature_icon5_down then
a._armature_icon5_down:removeFromParentAndCleanup(true)
a._armature_icon5_down=nil
end
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossBattleProxy:ins()
a._panel=g.baseJsonUI:new("UI_crossClanBattle_group_main_cell")
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a._panel)
for b=1,5 do
a["_img_icon_bg"..b]=a._panel:getUIByName("Image_photo_frame"..b)
local c=ccp(a["_img_icon_bg"..b]:getPosition())
a["_legion_icon"..b]=LegionCrossLegionIcon:new()
a["_legion_icon"..b]:setAnchorPoint(ccp(0.5,0.5))
a._panel:addChild(a["_legion_icon"..b],3)
a["_legion_icon"..b]:setPosition(ccp(c.x,c.y))
a["_info_icon"..b]=LegionCrossInfoIcon:new()
a["_info_icon"..b]:setAnchorPoint(ccp(0.5,0.5))
a._panel:addChild(a["_info_icon"..b],3)
a["_info_icon"..b]:setPosition(ccp(c.x,c.y-a["_img_icon_bg"..b]:getSize().height/2-20))
end
for d=1,6 do
a["_img_line"..d]=a._panel:getUIByName("Image_line"..d)
end
a._img_rank=a._panel:getUIByName("Image_four")
for e=1,3 do
a["_btn_cheer"..e]=a._panel:getUIByName("Button_cheer"..e)
a["_btn_record"..e]=a._panel:getUIByName("Button_zhankuang"..e)
a["_btn_cheer"..e]:setVisible(false)
end
a._img_bg=a._panel:getUIByName("Image_bg")
local f=1136
if g.layerManager.is_need_selfAdaptation_bg then
f=f*g.layerManager.selfAdaptation_scaleX
g.selfAdaptationBgUtil.setJsonImageScaleX(a._img_bg)
a._panel:setPositionX((f-1136)/2)
end
a:setSize(CCSize(f,a:getSize().height))
end
function setData(a,b,c)
super.setData(a,b)
a:clearIcons()
a._data=b.list
a._round=b.round
a._is_review=b.is_review
a:updateCell()
end
function updateCell(a)
local b=nil
for c=1,3 do
a["_btn_cheer"..c]:setVisible(false)
end
local d=0
local e=0
if a._is_review then
if a._round>=g.legionConst.CROSS_STATUS_6 then
d=4
e=2
else
d=16
e=8
end
else
if a._round<=g.legionConst.CROSS_STATUS_4 then
d=16
elseif a._round==g.legionConst.CROSS_STATUS_5 then
d=16
e=8
elseif a._round==g.legionConst.CROSS_STATUS_6 then
d=4
else
d=4
e=2
end
a:updateSupportBtns()
end
local f=IMAGE_TITLE[1]
local h=KUANG_IMAGE[1]
local i=MID_KUANG_IMAGE[1]
local j=366
if d<=4 then
f=IMAGE_TITLE[2]
h=KUANG_IMAGE[2]
i=MID_KUANG_IMAGE[2]
j=324
end
a._img_rank:loadTexture(f)
for k=1,4 do
a["_img_icon_bg"..k]:loadTexture(h)
end
a["_img_icon_bg5"]:loadTexture(i)
a["_img_icon_bg5"]:setPositionY(j)
a:updateEdgeRound(d)
a:updateMidRound(e)
end
function updateSupportBtns(a)
local b=a._proxy:getStatus()
local c=false
local d=false
local e=false
if a._round>=g.legionConst.CROSS_STATUS_3 and a._round<=g.legionConst.CROSS_STATUS_6 then
if b>=g.legionConst.REWARDEND then
e=true
end
end
if not e then
return
end
if a._round==g.legionConst.CROSS_STATUS_3 or a._round==g.legionConst.CROSS_STATUS_5 then
c=true
elseif a._round==g.legionConst.CROSS_STATUS_4 or a._round==g.legionConst.CROSS_STATUS_6 then
d=true
end
if c then
for f=1,2 do
a["_btn_cheer"..f]:setVisible(true)
end
end
if d then
a._btn_cheer3:setVisible(true)
end
a._show_edge_support=c
a._show_mid_support=d
end
function updateEdgeRound(a,b)
for c=1,4 do
a["_img_line"..c]:loadTexture(LINE_IMAGE_GRAY_URL[2])
end
if b<=0 then
return
end
local d=true
if not a._is_review and a._round==g.legionConst.CROSS_STATUS_5 then
local e=a._proxy:getStatus()
if e>=g.legionConst.REWARDEND then
d=false
end
end
local f=a._proxy:getLegionStatusDataByRank(b,a._data)
local h={}
local i=0
for j,k in ipairs(f)do
if k.info then
local l=false
if not a._is_review then
l=a._proxy:checkLegionIsSupport(a._round,k.info)
end
a["_legion_icon"..j]:setData(k.info,100,k.status,l)
a["_info_icon"..j]:setData(k.info)
if k.status==1 then
a["_img_line"..j]:loadTexture(LINE_IMAGE_URL[2])
if b<=4 then
a["_armature_icon"..j]=UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_touxiangkuang",nil,ccp(0,0),0,a["_img_icon_bg"..j])
end
if d then
g.util:shader(a["_img_icon_bg"..j],0)
end
i=i+1
elseif k.status==2 then
if d then
g.util:shader(a["_img_icon_bg"..j],1)
end
else
g.util:shader(a["_img_icon_bg"..j],0)
end
else
g.util:shader(a["_img_icon_bg"..j],1)
h[j]=true
end
end
if a._show_edge_support then
for m,n in pairs(h)do
if m==1 or m==2 then
a._btn_cheer1:setVisible(false)
elseif m==3 or m==4 then
a._btn_cheer2:setVisible(false)
end
end
end
if a._show_mid_support then
if i<2 then
a._btn_cheer3:setVisible(false)
end
end
end
function updateMidRound(a,b)
for c=1,2 do
a["_img_line"..(c+4)]:loadTexture(LINE_IMAGE_GRAY_URL[3])
end
if b<=0 then
return
end
local d=a._proxy:getLegionStatusDataByRank(b,a._data)
local e=false
if#d>0 then
for f,g in ipairs(d)do
if g.info then
if g.status==1 then
local h=false
if not a._is_review then
h=a._proxy:checkLegionIsSupport(a._round,g.info)
end
a._legion_icon5:setData(g.info,100,g.status)
a._info_icon5:setData(g.info)
local i=a._img_icon_bg5:getPositionY()-40
a["_img_line"..(f+4)]:loadTexture(LINE_IMAGE_URL[3])
if b==2 then
a._armature_icon5_down=UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_guanjun1",nil,ccp(568,320),0,a._panel)
a._armature_icon5=UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_guanjun2",nil,ccp(0,0),0,a._img_icon_bg5)
i=a._img_icon_bg5:getPositionY()-5
end
a._legion_icon5:setPositionY(i)
a._info_icon5:setPositionY(a._legion_icon5:getPositionY()-a._legion_icon5:getSize().height/2-30)
end
else
e=true
end
end
else
e=true
end
if a._show_mid_support and e then
a._btn_cheer3:setVisible(false)
end
end
function getBattleInfo(a,b,c,d)
local e=0
local f=0
local h=a._round>=g.legionConst.CROSS_STATUS_6
if not a._is_review and a._round==g.legionConst.CROSS_STATUS_5 then
local i=a._proxy:getStatus()
if i>=g.legionConst.REWARDEND then
h=true
end
end
if h then
f=4
e=g.legionConst.CROSS_STATUS_6
if b==3 then
e=g.legionConst.CROSS_STATUS_7
f=2
end
else
f=16
e=g.legionConst.CROSS_STATUS_4
if b==3 then
e=g.legionConst.CROSS_STATUS_5
f=8
end
end
local j=a._proxy:getLegionStatusDataByRank(f,a._data)
if a._is_review then
a:battleStatus(j[c],j[d],e)
return
end
if a._round>e then
a:battleStatus(j[c],j[d],e)
elseif a._round==e then
a:battleStatus(j[c],j[d],e)
else
local k=false
if e-a._round==1 then
local l=a._proxy:getStatus()
if l>=g.legionConst.FIGHTEND then
k=true
end
end
if k then
a:battleStatus(j[c],j[d],e)
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
end
end
end
function battleStatus(a,b,c,d)
if b and c and b["info"]and c["info"]then
local e=0
if a._is_review then
e=5
else
if d==a._round then
e=a._proxy:getSubRound()
elseif d<a._round then
e=5
end
end
local f=b["info"]
local h=c["info"]
if f:checkIsValid()and h:checkIsValid()then
local i={}
i["round"]=d
i["info1"]=b
i["info2"]=c
i["subRound"]=e
g.moduleManager.open(g.panelNameConst.legionCrossBattleRecordPanel,i)
else
g.alertSuspend:showAlert(lang("translate_156"))
end
else
g.alertSuspend:showAlert(lang("translate_156"))
end
end
function supportHandler(a,b,c,d)
if a._is_review then
return
end
local e=0
local f=0
local h=a._round>=g.legionConst.CROSS_STATUS_6
if h then
e=g.legionConst.CROSS_STATUS_6
f=4
if b==3 then
e=g.legionConst.CROSS_STATUS_7
f=2
end
else
e=g.legionConst.CROSS_STATUS_4
f=16
if b==3 then
e=g.legionConst.CROSS_STATUS_5
f=8
end
end
local i=a._proxy:getLegionStatusDataByRank(f,a._data)
local j=i[c]
local k=i[d]
if(j and j["info"])and(k and k["info"])then
local l={}
l["round"]=a._round
l["info1"]=j["info"]
l["info2"]=k["info"]
l["support_call"]=function()
a:updateCell()
end
g.moduleManager.open(g.panelNameConst.legionCrossSupportPanel,l)
else
g.alertSuspend:showAlert(lang("translate_1457"))
end
end
function createTabEvent(a)
local b={}
b["Button_zhankuang1"]=function()a:getBattleInfo(1,1,2)end
b["Button_zhankuang2"]=function()a:getBattleInfo(2,3,4)end
b["Button_zhankuang3"]=function()a:getBattleInfo(3,1,2)end
b["Button_cheer1"]=function()a:supportHandler(1,1,2)end
b["Button_cheer2"]=function()a:supportHandler(2,3,4)end
b["Button_cheer3"]=function()a:supportHandler(3,1,2)end
return b
end
function createTabSound(a)
local b={}
b["Button_zhankuang1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cheer1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cheer2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cheer3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legionCross/battle/LegionCrossBattleProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _battle_record=nil
_B(_M,"ins",951,"ctor",2220)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSCLANBATTLE_ROUNDINFO end
_B(_M,"_moduleRequestArgs",37,"essentialData",683)
function parseData(a,b)g.mainData.legionCrossData:initBattleData(b)end
_B(_M,"getRound",908,"getStatus",909,"getSubRound",910)
function getBattleInfo(a)return g.mainData.legionCrossData:getBattleInfo()end
function getBattleIndexInfo(a)return g.mainData.legionCrossData:getBattleIndexInfo()end
function getHistoryBattleInfo(a)return g.mainData.legionCrossData:getHistoryBattleInfo()end
function getHistoryBattleIndexInfo(a)
return g.mainData.legionCrossData:getHistoryBattleIndexInfo()
end
function getSubRoundStatusTime(a)
local b=a:getRound()
if b>=g.legionConst.CROSS_STATUS_4 then
local c=a:getSubRound()
local d=a._config["promotion_time"]*(c+1)
return(g.mainData.legionCrossData.statusTimeMap[b]+d)-g.timeManager:getServerTime()
else
return g.mainData.legionCrossData:getLessTime()
end
end
function sendGetHistoryBattle(a,b,c)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_HISROUNDINFO,
function(a,d)
g.mainData.legionCrossData:initHistoryBattleData(a,b)
if c then
c()
end
end,{b})
end
function getMinRankLegionData(a,b)
local c={}
local d=1
while(d<=#b)do
local e=nil
local f=b[d]
local g=b[d+1]
if f:checkIsValid()and g:checkIsValid()then
if f["rank"]>g["rank"]then
e=g
else
e=f
end
else
if f:checkIsValid()then
e=f
elseif g:checkIsValid()then
e=g
else
e=f
end
end
table.insert(c,e)
d=d+2
end
return c
end
function getLegionDatasByRank(a,b,c)
if b==16 then
return c
elseif b==8 then
return a:getMinRankLegionData(c)
elseif b==4 then
return c
elseif b==2 then
return a:getMinRankLegionData(c)
elseif b==1 then
return a:getMinRankLegionData(a:getMinRankLegionData(c))
end
end
function getLegionStatusDataByRank(a,b,c)
local d={}
local e=1
local f=a:getLegionDatasByRank(b,c)
while e<=#f do
local g=f[e]
local h=f[e+1]
local i=0
local j=0
if g:checkIsValid()and h:checkIsValid()then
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
table.insert(d,{info=g,status=i})
table.insert(d,{info=h,status=j})
elseif g:checkIsValid()then
if g["rank"]<=b then i=1 end
table.insert(d,{info=g,status=i})
table.insert(d,{})
elseif h:checkIsValid()then
if h["rank"]<=b then j=1 end
table.insert(d,{})
table.insert(d,{info=h,status=j})
else
table.insert(d,{})
table.insert(d,{})
end
e=e+2
end
return d
end
function getListDataByRound(a,b,c,d)
local e=nil
local f=nil
if c then
e=a:getHistoryBattleInfo()
f=a:getHistoryBattleIndexInfo()
else
e=a:getBattleInfo()
f=a:getBattleIndexInfo()
end
if not e or not f then
return
end
local h={}
local i={}
for j,k in ipairs(f)do
if e[k]then
local l=e[k]
table.insert(i,l)
if#i==4 then
table.insert(h,i)
i={}
end
end
end
local m={}
local n=a:getStatus()
local o=false
if b>=g.legionConst.CROSS_STATUS_6 then
o=true
elseif b==g.legionConst.CROSS_STATUS_5 then
if not d and n>=g.legionConst.REWARDEND then
o=true
end
end
if o then
local p=function(a)
local b=1
local c=nil
local d=nil
while(b<=#a)do
local e=nil
local f=a[b]
local g=a[b+1]
if f:checkIsValid()and g:checkIsValid()then
if f["rank"]>g["rank"]then
e=g
else
e=f
end
else
if f:checkIsValid()then
e=f
elseif g:checkIsValid()then
e=g
else
d=f
end
end
if e then
if not c then
c=e
else
if c["rank"]>e["rank"]then
c=e
end
end
end
b=b+2
end
return c or d
end
local q={}
for r,s in pairs(h)do
local t=p(s)
table.insert(q,t)
end
m={q}
else
m=h
end
local u={}
for v,w in pairs(m)do
local x={}
x["list"]=w
x["round"]=b
x["is_review"]=d
table.insert(u,x)
end
return u
end
function checkLegionIsSupport(a,b,c)
if not b or not c then
return
end
local d=g.mainData.legionCrossData:getSupportInfoByRound(b)
if d then
local e=c.key
return d[e]
end
end end)
_R("game/modules/legionCross/battle/LegionCrossBattleRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
IMG_RESULT={"jsonUI/publicSource/icon/public_icon_legend_success.png","jsonUI/publicSource/icon/public_icon_legend_fail.png"}
_B(_M,"dispose",954,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_guild_vs_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_left_name=a._panel:getUIByName("Label_name_left")
a._lb_right_name=a._panel:getUIByName("Label_name_right")
a._lb_left_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel:getUIByName("Panel_fighting_left"):addChild(a._lb_left_power)
a._lb_right_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel:getUIByName("Panel_fighting_right"):addChild(a._lb_right_power)
a._img_left_result=a._panel:getUIByName("Image_result_left")
a._img_right_result=a._panel:getUIByName("Image_result_right")
a._lb_left_index=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a._lb_left_index:setScale(0.5)
a._lb_left_index:setAnchorPoint(0.5,0)
a._panel:getUIByName("Panel_number_left"):addChild(a._lb_left_index)
a._lb_right_index=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a._lb_right_index:setScale(0.5)
a._lb_right_index:setAnchorPoint(0.5,0)
a._panel:getUIByName("Panel_number_right"):addChild(a._lb_right_index)
a._btn_check=a._panel:getUIByName("Button_4")
a._panel_left=a._panel:getUIByName("Panel_left")
a._panel_right=a._panel:getUIByName("Panel_right")
end
_B(_M,"setData",3636)
function updateCell(a)
local b=a._data["atk_status"]
local c=true
if b~=0 then
local d=nil
local e=nil
if b then
d=IMG_RESULT[1]
e=IMG_RESULT[2]
else
d=IMG_RESULT[2]
e=IMG_RESULT[1]
end
a._img_left_result:loadTexture(d)
a._img_right_result:loadTexture(e)
a._img_right_result:setVisible(true)
a._img_left_result:setVisible(true)
else
a._img_right_result:setVisible(false)
a._img_left_result:setVisible(false)
end
local f=a._data["atk_info"]
if f then
a._lb_left_name:setText(f["uname"]..f["serverName"])
local h=f.quality or 1
a._lb_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(h)))
a._lb_left_power:setText(f["fight_force"])
a._lb_left_index:setText(a._index)
a._panel_left:setVisible(true)
else
a._panel_left:setVisible(false)
end
local i=a._data["def_info"]
if i then
a._lb_right_name:setText(i["uname"]..i["serverName"])
local j=i.quality or 1
a._lb_right_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))
a._lb_right_power:setText(i["fight_force"])
a._lb_right_index:setText(a._index)
a._panel_right:setVisible(true)
else
a._panel_right:setVisible(false)
end
local k=false
local l=a._data["battle_id"]
if l and string.len(l)>0 then
k=true
end
a._btn_check:setVisible(k)
end
_B(_M,"recordHandler",1885)
function createEventTable(a)
local b={}
b["Button_4"]=function()a:recordHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legionCross/battle/LegionCrossBattleRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossBattleRecordProxy=_RM"legionCross.battle.LegionCrossBattleRecordProxy"
LegionCrossBattleRecordCell=_RM"legionCross.battle.LegionCrossBattleRecordCell"
TabButtonList=_RU"TabButtonList"
PATH_RESULT={"jsonUI/publicSource/word/public_word_jinji.png","jsonUI/publicSource/word/public_word_taotai.png"}
_proxy=nil
_data=nil
_B(_M,"dispose",3587)
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a.statusChange,a)
end
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._info_left=c["info1"]
a._info_right=c["info2"]
a._max_subRound=c["subRound"]or 1
a._round=c["round"]
a._subRound=1
a._proxy=LegionCrossBattleRecordProxy:ins()
if a._max_subRound>0 then
if a._proxy:getBattleRecordBySubround(a._round,a._info_left["info"],a._info_right["info"],a._subRound)then
a:dataReady()
else
a._proxy:sendGetBattleRecord(a._round,a._info_left["info"],a._info_right["info"],a._subRound,function()
a:dataReady()
end)
end
else
a._proxy:sendGetBattleTeam(a._round,a._info_left["info"],a._info_right["info"],a._subRound,function()
a:dataReady()
end)
end
end
function dataReady(a)
a:initLayout()
a:updateLegionInfo()
a:updateList()
a:setOutSideClose(true)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_guild_vs")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._lb_left_des=a._panel:getUIByName("Label_people_left")
a._lb_right_des=a._panel:getUIByName("Label_people_right")
a._lb_left_num=a._panel:getUIByName("Label_remain_people_left")
a._lb_right_num=a._panel:getUIByName("Label_remain_people_right")
a._lb_des=a._panel:getUIByName("Label_95")
local b=a._panel:getUIByName("ListView_check")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,LegionCrossBattleRecordCell,80,5)
a._btn_check=a._panel:getUIByName("Button_check")
a._btn_check:setVisible(false)
a._btn_one=a._panel:getUIByName("Button_group1")
a._btn_two=a._panel:getUIByName("Button_group2")
a._btn_three=a._panel:getUIByName("Button_group3")
a._btn_four=a._panel:getUIByName("Button_group4")
a._btn_five=a._panel:getUIByName("Button_group5")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={a._btn_one,a._btn_two,a._btn_three,a._btn_four,a._btn_five}
local d={}
d[a._btn_one]=function()a:changePageHandler(1)end
d[a._btn_two]=function()a:changePageHandler(2)end
d[a._btn_three]=function()a:changePageHandler(3)end
d[a._btn_four]=function()a:changePageHandler(4)end
d[a._btn_five]=function()a:changePageHandler(5)end
a.tabButtons:setBtnList(c)
a.tabButtons:setButtons(d)
a.tabButtons:setDefaultSelect(c[1])
a.tabButtons:setAllDefaultSound()
end
function updateLegionInfo(a)
local b=0
local c=0
local d=a._panel:getUIByName("Label_name_left")
local e=a._panel:getUIByName("Label_server_left")
local f=a._panel:getUIByName("Image_result_left")
if a._info_left then
local g=a._info_left["info"]
d:setText(g["legion_name"]..g["serverName"])
b=g["com_num"]
e:setText(string.format(lang("translate_1455"),b))
end
local h=a._panel:getUIByName("Label_name_right")
local i=a._panel:getUIByName("Label_server_right")
local j=a._panel:getUIByName("Image_result_right")
if a._info_right then
local k=a._info_right["info"]
h:setText(k["legion_name"]..k["serverName"])
c=k["com_num"]
i:setText(string.format(lang("translate_1455"),c))
end
local l=nil
local m=nil
if a._info_left["status"]==1 then
l=PATH_RESULT[1]
m=PATH_RESULT[2]
elseif a._info_right["status"]==1 then
l=PATH_RESULT[2]
m=PATH_RESULT[1]
end
if l and m then
f:setVisible(true)
j:setVisible(true)
f:loadTexture(l)
j:loadTexture(m)
else
f:setVisible(false)
j:setVisible(false)
end
local n=math.max(b,c)
local o=math.ceil(n/5)
local p={}
for q=o+1,5 do
p[q]=true
end
a.tabButtons:setBtnVisible(p)
end
function updateList(a)
local b={}
local c=true
local d=false
if a._subRound>a._max_subRound then
b=a._proxy:getBattleTeamBySubround(a._subRound)or{}
c=false
else
b=a._proxy:getBattleRecordBySubround(a._round,a._info_left["info"],a._info_right["info"],a._subRound)or{}
d=true
end
local e=b["list"]or{}
a._list_adapter:resetData(e)
a._list_adapter:jumpToPercent(0)
if d and string.len(b["record_id"])<=0 then
d=false
end
if c then
local f=b["atk_num"]or 0
local g=b["def_num"]or 0
a._lb_left_num:setText(f)
a._lb_right_num:setText(g)
end
a._lb_left_des:setVisible(c)
a._lb_left_num:setVisible(c)
a._lb_right_des:setVisible(c)
a._lb_right_num:setVisible(c)
a._lb_des:setVisible(not c)
a._btn_check:setVisible(d)
end
function changePageHandler(a,b)
a._subRound=b
if a._subRound>a._max_subRound then
a._proxy:sendGetBattleTeam(a._round,a._info_left["info"],a._info_right["info"],a._subRound,function()
a:updateList()
end)
else
if a._proxy:getBattleRecordBySubround(a._round,a._info_left["info"],a._info_right["info"],a._subRound)then
a:updateList()
else
a._proxy:sendGetBattleRecord(a._round,a._info_left["info"],a._info_right["info"],a._subRound,function()
a:updateList()
end)
end
end
end
function statusChange(a)
if a._round==a._proxy:getRound()then
local b=a._proxy:getSubRound()
a._max_subRound=b
if a._subRound==a._max_subRound then
a:changePageHandler(a._subRound)
end
end
end
function backHandler(a)a._proxy:clearBattlTeam()a:close()end
function checkHandler(a)
if a._subRound<=a._max_subRound then
local b=a._info_left["info"]
local c=a._info_right["info"]
local d=a._proxy:getBattleRecordBySubround(a._round,b,c,a._subRound)or{}
local e={}
e["friend"]={
myInfo={name=b["legion_name"]..b["serverName"],fc=b["fight_force"]},
friendInfo={name=c["legion_name"]..c["serverName"],fc=c["fight_force"]}
}
e["left_icon"]=b["legion_icon"]
e["right_icon"]=c["legion_icon"]
local f={}
f["report_id"]=d["record_id"]
f["end_dto"]=e
f["subRound"]=a._subRound
g.moduleManager.open(g.sceneNameConst.legionCrossBattleReportScene,f,true)
else
g.alertSuspend:showAlert(lang("translate_1456"))
end
end
_B(_M,"createEventTable",2607,"createTabSound",1927)
function backPanel(a)super.backPanel(a)a:statusChange()end
function getName(a)return g.panelNameConst.legionCrossBattleRecordPanel end end)
_R("game/modules/legionCross/battle/LegionCrossBattleRecordProxy",function(...) module(...,_SC"BaseProxy",_PS)_battle_record=nil _battle_team=nil
_B(_M,"ins",951,"ctor",2220,"_moduleRequestMethodName",2,"_moduleRequestArgs",37,"parseData",36,"getRound",908,"getSubRound",910)
function getBattleRecordBySubround(a,b,c,d,e)
local f=c.key.."_"..d.key
if a._battle_record and a._battle_record[b]and a._battle_record[b][f]then
return a._battle_record[b][f][e]
end
end
function handlerRecordData(a,b,c,d)
local e=b["atkLastNum"]or 0
local f=b["defLastNum"]or 0
local g=b["atkList"]or{}
local h=b["defList"]or{}
local i=b["recordId"]
local j={}
j["atk_num"]=e
j["def_num"]=f
local k=function(a)
local b={}
local c={}
for d,e in pairs(a)do
b[e["uid"]]=e
c[e["uid"]]=d
end
return b,c
end
local l={}
local m,n=k(g)
local o,p=k(h)
local q=b["battle"]or{}
local r=true
local s=0
local t=0
for u,v in ipairs(q)do
local w=m[v[1]]
local x=o[v[2]]
local y=v[3]
local z=v[4]
w["serverName"]=c
x["serverName"]=d
local A={atk_info=w,def_info=x,atk_status=y,battle_id=z}
table.insert(l,A)
s=n[v[1]]
t=p[v[2]]
r=false
end
local B=0
local C=0
local D=false
local E=true
if e==0 and f>0 then
D=true
B=t+1
C=#h
E=false
elseif e>0 and f==0 then
D=true
B=s+1
C=#g
end
if r or D then
local F=1
local G=math.max(e,f)
if D then
F=B
G=C
end
for H=F,G do
local I=g[H]
local J=h[H]
if D then
if E then
J=nil
else
I=nil
end
end
if I then
I["serverName"]=c
end
if J then
J["serverName"]=d
end
local K={atk_info=I,def_info=J,atk_status=0,battle_id=""}
table.insert(l,K)
end
if r then
i=""
end
end
j["list"]=l
j["record_id"]=i
return j
end
function sendGetBattleRecord(a,b,c,d,e,f)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_BATTLE_RECORD,
function(g,h)
if not a._battle_record then
a._battle_record={}
end
if not a._battle_record[b]then
a._battle_record[b]={}
end
local i=c.key.."_"..d.key
if not a._battle_record[b][i]then
a._battle_record[b][i]={}
end
a._battle_record[b][i][e]=a:handlerRecordData(g,c["serverName"],d["serverName"])
if f then
f()
end
end,{b,c["group_id"],c["legion_id"],d["group_id"],d["legion_id"],e})
end
function getBattleTeamBySubround(a,b)
if a._battle_team and a._battle_team[b]then
return a._battle_team[b]
end
end
function handlerBattleTeam(a,b,c,d)
local e={}
e["atk_num"]=0
e["def_num"]=0
local f=b["atkList"]or{}
local g=b["defList"]or{}
local h=math.max(#f,#g)
local i={}
for j=1,h do
local k=f[j]
local l=g[j]
if k then
k["serverName"]=c
end
if l then
l["serverName"]=d
end
local m={atk_info=k,def_info=l,atk_status=0,battle_id=""}
table.insert(i,m)
end
e["list"]=i
return e
end
function sendGetBattleTeam(a,b,c,d,e,f)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_BATTLETEAM,
function(b,g)
if not a._battle_team then
a._battle_team={}
end
a._battle_team[e]=a:handlerBattleTeam(b,c["serverName"],d["serverName"])
if f then
f()
end
end,{b,c["group_id"],c["legion_id"],d["group_id"],d["legion_id"],e})
end
function clearBattlTeam(a)a._battle_team=nil a._battle_record=nil end end)
_R("game/modules/legionCross/battle/LegionCrossBattleScene",function(...) module(...,_SU"BaseScene",_PS)
LegionCrossBattleProxy=_RM"legionCross.battle.LegionCrossBattleProxy"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
PageNavigator=_RU"PageNavigatorUI"
LegionCrossBattleCell=_RM"legionCross.battle.LegionCrossBattleCell"
UIEffectUtil=_RU"UIEffectUtil"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
LegionCrossProxy=_RM"legionCross.LegionCrossProxy"
function dispose(a)
a:removeNoter()
a:removeRes()
if a._page_adapter then
a._page_adapter:dispose()
end
a._page_adapter=nil
if a._time_adapter then
a._time_adapter:dispose()
end
a._time_adapter=nil
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_RANK_CHANGE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a.statusChange,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_RANK_CHANGE,a.updateListView,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE,a.updateRed,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE,a.updateRed,a)
end
function loadRes(a)
g.assetManager:loadRes("common/UI_qianjunzhengbasaiTX_touxiangkuang")
g.assetManager:loadRes("common/UI_qianjunzhengbasaiTX_zitisaoguang")
g.assetManager:loadRes("common/UI_qianjunzhengbasaiTX_guanjun1")
g.assetManager:loadRes("common/UI_qianjunzhengbasaiTX_guanjun2")
end
function removeRes(a)
g.assetManager:removeRes("common/UI_qianjunzhengbasaiTX_touxiangkuang")
g.assetManager:removeRes("common/UI_qianjunzhengbasaiTX_zitisaoguang")
g.assetManager:removeRes("common/UI_qianjunzhengbasaiTX_guanjun1")
g.assetManager:removeRes("common/UI_qianjunzhengbasaiTX_guanjun2")
end
function ctor(a,b)
super.ctor(a,b)
b=b or{}
a._cross_proxy=LegionCrossProxy:ins()
a._proxy=LegionCrossBattleProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:sceneReady()
a:loadRes()
a:initLayout()
a:statusChange()
a:addNoter()
end
_B(_M,"sceneReady",228)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_group_main")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._btn_zhanji=a._panel:getUIByName("Button_zhanji")
a._btn_attackInfo=a._panel:getUIByName("Button_message")
a._btn_support=a._panel:getUIByName("Button_cheer")
a._btn_zhanji:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_attackInfo:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_support:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._lb_name=a._panel:getUIByName("Label_title_little")
a._lb_time=a._panel:getUIByName("Label_time")
a._lb_time_des=a._panel:getUIByName("Label_time_title")
a._lb_state=a._panel:getUIByName("Label_title_state")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_time,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_time_des,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_state,ccc3(0,0,0))
a._lb_jie=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._lb_jie:setScale(2.5)
a._lb_jie:setPosition(ccp(20,-5))
a._panel:getUIByName("Panel_number"):addChild(a._lb_jie)
a._btn_left=a._panel:getUIByName("Button_left")
a._btn_right=a._panel:getUIByName("Button_right")
a._btn_one=a._panel:getUIByName("Button_group1")
a._btn_two=a._panel:getUIByName("Button_group2")
a._btn_three=a._panel:getUIByName("Button_group3")
a._btn_four=a._panel:getUIByName("Button_group4")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_one,a._btn_two,a._btn_three,a._btn_four}
local c={}
c[a._btn_one]=function()a:changePageHandler(1)end
c[a._btn_two]=function()a:changePageHandler(2)end
c[a._btn_three]=function()a:changePageHandler(3)end
c[a._btn_four]=function()a:changePageHandler(4)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a._btn_check=a._panel:getUIByName("Button_check")
local d=a._panel:getUIByName("Image_2")
UIEffectUtil:playArmature("UI_qianjunzhengbasaiTX_zitisaoguang",nil,ccp(0,0),0,d)
a._page_adapter=nil
a._img_attack_red=a._panel:getUIByName("Image_message_red")
end
function statusChange(a)
local b=a._proxy:getRound()
local c=a._cross_proxy:getShowTimeDesByRound(b)
a._lb_name:setText(string.format("%s",c))
a._lb_jie:setText(a._cross_proxy:getSessionNum())
a:initCdTime()
a:updateLayout()
a:updateRed()
end
function updateRed(a)
local b=a._cross_proxy:getHaveAttackInfoRed()
a._img_attack_red:setVisible(b)
end
function getLessTime(a)
local b=a._proxy:getRound()
local c=a._proxy:getSubRound()
local d=g.timeManager:getServerTime()
local e=a._cross_proxy:getLessTime()
local f=a._cross_proxy:getShowTimeDesByRound(b+1)
local h=""
if b==g.legionConst.CROSS_STATUS_8 then
e=0
a._lb_name:setText(lang("translate_1458"))
else
if c==5 then
if b==g.legionConst.CROSS_STATUS_7 then
h=lang("translate_1459")
else
h=string.format(lang("solo_zyl_33"),f)
end
else
if b==g.legionConst.CROSS_STATUS_3 then
h=string.format(lang("solo_zyl_33"),f)
else
h=string.format(lang("solo_zyl_34"),a._cross_proxy:getShowTimeDesByRound(b),c+1)
e=a._proxy:getSubRoundStatusTime()
end
end
end
a._lb_time_des:setText(h)
a._lb_state:setText("")
a._lb_time:setText("")
return e
end
function initCdTime(a)
if a._time_adapter then
local b=a:getLessTime()
a._time_adapter:setLessTime(b)
if b<=0 then
a._lb_time_des:setText("")
a._lb_time:setText("")
end
return
end
a._time_adapter=LessTimeLabelAdapter:new()
a._time_adapter:regInfo(a._lb_time,a.lessTimerChangeFunc,a,a.lessTimerComplete,a)
a._time_adapter:setLessTime(a:getLessTime())
end
_B(_M,"lessTimerChangeFunc",2183)
function lessTimerComplete(a)
if a._time_adapter then
a._time_adapter:dispose()
a._time_adapter=nil
end
a._lb_time:setText("")
a._lb_time_des:setText("")
a._lb_state:setText(lang("solo_zyl_32"))
end
function updateLayout(a)
local b=a._proxy:getRound()
local c=a._proxy:getStatus()
local d=false
if b>=g.legionConst.CROSS_STATUS_6 then
d=true
elseif b==g.legionConst.CROSS_STATUS_5 then
if c>=g.legionConst.REWARDEND then
d=true
end
end
if d then
local e={false,true,true,true}
a.tabButtons:setBtnVisible(e)
a._btn_left:setVisible(false)
a._btn_right:setVisible(false)
a._btn_check:setVisible(true)
a._btn_one:setTitleText(lang("translate_1460"))
else
a.tabButtons:resetBtnVisible()
a._btn_left:setVisible(false)
a._btn_right:setVisible(false)
a._btn_check:setVisible(false)
a._btn_one:setTitleText(lang("ui_2416"))
end
a:updateListView()
local f=a._cross_proxy:checkHaveSign()
a._btn_attackInfo:setVisible(f)
a._btn_zhanji:setVisible(f)
end
function updateListView(a)
if not a._page_adapter then
local b=PageNavigator:new()
b:regUI(a._btn_left,a._btn_right,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._btn_left:setTouchEnabled(false)
a._btn_right:setTouchEnabled(false)
local c=a._panel:getUIByName("ListView_20")
a._page_adapter=ListViewWithPageNavigatorAdapter:new()
local d=1136
if g.layerManager.is_need_selfAdaptation_bg then
d=d*g.layerManager.selfAdaptation_scaleX
g.selfAdaptationBgUtil.setLayoutSizeX(c)
end
a._page_adapter:regInfo(c,b,1,LegionCrossBattleCell,d)
a._page_adapter:setTouchMovedEnabled(false)
end
local e=a._proxy:getRound()
local f=a._proxy:getListDataByRound(e)or{}
a._page_adapter:refreshData(f)
local h=a._cross_proxy:checkHaveSign()
local i=a._cross_proxy:checkCurFightIsWin()
if h and not i then
g.util:shader(a._btn_attackInfo,1,true)
else
g.util:shader(a._btn_attackInfo,0,true)
end
end
function changePageHandler(a,b)
if a._page_adapter and b then
a._page_adapter:resetPage(b)
end
end
_B(_M,"zhanJiHandler",1155)
function attackInfoHandler(a)
local b,c=a._cross_proxy:checkCurFightIsWin()
if b then
g.moduleManager.open(g.panelNameConst.legionCrossTeamPanel)
else
g.alertSuspend:showAlert(c)
end
end
_B(_M,"rewardScanHandler",1156)
function supportHandler(a)g.moduleManager.open(g.panelNameConst.legionCrossMySupportPanel)end
function checkHandler(a)
local b={}
b["round"]=g.legionConst.CROSS_STATUS_5
b["is_end"]=false
g.moduleManager.open(g.sceneNameConst.legionCrossBattleReviewScene,b,true)
end
_B(_M,"explainHandler",1416)
function streakHandler(a)
local b=a._proxy:getRound()
local c=a._cross_proxy:getCanBuyStreakTimes(b)
if c<=0 then
g.alertSuspend:showAlert(lang("translate_1189"))
else
g.moduleManager.open(g.panelNameConst.legionCrossStreakPanel)
end
end
_B(_M,"closeHandler",531)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Button_zhanji"]=function()a:zhanJiHandler()end
b["Button_message"]=function()a:attackInfoHandler()end
b["Button_cheer"]=function()a:supportHandler()end
b["Button_check"]=function()a:checkHandler()end
b["Button_state"]=function()a:explainHandler()end
b["Button_add"]=function()a:streakHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_zhanji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_message"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cheer"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_state"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backScene(a)super.backScene(a)a:statusChange()end end)
_R("game/modules/legionCross/battle/LegionCrossInfoIcon",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",224,"ctor",2333)
function init(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_group_cell")
a:addChild(a._panel)
a._lb_legion_name=a._panel:getUIByName("Label_name")
g.util.addLabelStroke(a._lb_legion_name,ccc3(0,0,0))
a._lb_fight=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel:getUIByName("Panel_ZDL"):addChild(a._lb_fight)
a._panel:setVisible(false)
a:setSize(a._panel:getSize())
end
function setData(a,b)
a._item=b
if a._item:checkIsValid()then
a._panel:setVisible(true)
a._lb_legion_name:setText(string.format("%s %s",a._item.legion_name,a._item.serverName))
a._lb_fight:setText(a._item.fight_force)
else
a._panel:setVisible(false)
end
end
function clearData(a)a._panel:setVisible(false)end
_B(_M,"createInstance",199) end)
_R("game/modules/legionCross/battle/LegionCrossInspirePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossProxy=_RM"legionCross.LegionCrossProxy"
LegionCrossBattleProxy=_RM"legionCross.battle.LegionCrossBattleProxy"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
_B(_M,"dispose",959)
function ctor(a,b,c)
super.ctor(a,b,c)
a._data=c
a._proxy=LegionCrossProxy:ins()
a._battle_proxy=LegionCrossBattleProxy:ins()
a._round=a._proxy:getRound()
a._proxy:sendGetInspireInfo(function(b)
a._have_inspire=b or{}
a:dataReady()
g.mainData.legionCrossData:setInspireRedTag(a._round,true)
end)
end
function dataReady(a)
local b=function()
a:initLayout()
a:updateLayout()
a:setOutSideClose(true)
end
local c=a._battle_proxy:getBattleIndexInfo()
if c and#c>0 then
b()
else
local d=false
if a._round>g.legionConst.CROSS_STATUS_3 then
d=true
elseif a._round==g.legionConst.CROSS_STATUS_3 then
if a._proxy:getStatus()>=g.legionConst.FIGHTEND then
d=true
end
end
if d then
a._battle_proxy:checkDataAvialable(function()b()end)
else
b()
end
end
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_inspire")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=2
for c=1,b do
a["_lb_attr"..c]=a._panel:getUIByName("Label_have_attr"..c)
g.util.addLabelStroke(a["_lb_attr"..c],ccc3(0,0,0))
end
for d=1,b do
a["_lb_coin_attr"..d]=a._panel:getUIByName("Label_coin_attr"..d)
g.util.addLabelStroke(a["_lb_coin_attr"..d],ccc3(0,0,0))
end
for e=1,b do
a["_lb_gold_attr"..e]=a._panel:getUIByName("Label_gold_attr"..e)
g.util.addLabelStroke(a["_lb_gold_attr"..e],ccc3(0,0,0))
end
a._lb_left_times=a._panel:getUIByName("Label_remain")
a._lb_cost1=a._panel:getUIByName("Label_coin_number")
a._lb_cost2=a._panel:getUIByName("Label_gold_number")
g.util.addLabelStroke(a._lb_left_times,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_cost1,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_cost2,ccc3(0,0,0))
a._panel:getUIByName("Button_sure"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateLayout(a)
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
local c=b["inspire_cost"]
local d={"Image_coin","Image_gold"}
local e={"Label_coin_number","Label_gold_number"}
for f=1,#c do
local h=c[f]
local i=a._panel:getUIByName(d[f])
local j=a._panel:getUIByName(e[f])
i:loadTexture(g.priceIconFactory:getPriceIconPath(h[1]))
j:setText(h[3])
end
local k=""
local l=b["coin_inspire_atts"]
for m=1,#l do
local n=l[m]
local o=g.databaseManager.affixReader:getAffixNameById(n[1])
local p=g.databaseManager.affixReader:getShowValue(n[1],n[2])
local q=string.format("%s+%s",o,p)
a["_lb_coin_attr"..m]:setText(q)
k=string.format("%s %s",k,q)
end
local r=b["gold_inspire_atts"]
local s=""
for t=1,#r do
local u=r[t]
local v=g.databaseManager.affixReader:getAffixNameById(u[1])
local w=g.databaseManager.affixReader:getShowValue(u[1],u[2])
local x=string.format("%s+%s",v,w)
a["_lb_gold_attr"..t]:setText(x)
s=string.format("%s %s",s,x)
end
a._show_attrs={}
a._show_attrs[1]=k
a._show_attrs[2]=s
local y=b["inspire_cost"]
for z=1,#y do
local A=y[z]
a["_lb_cost"..z]:setText(A[3])
end
local B=a._proxy:getStatus()
local C=0
if B>=g.legionConst.REWARDEND then
C=a._round
else
C=a._round-1
end
local D=b["inspire_times"]
local E=a._proxy:getInspireTimesByRound(C)
a._lb_left_times:setText(string.format("%s/%s",D-E,D))
a._lb_attr1:setText("")
a._lb_attr2:setText("")
local F=a:getHaveInspiredAttrData()
local G=1
for H,I in pairs(F)do
local J=g.databaseManager.affixReader:getAffixNameById(H)
local K=g.databaseManager.affixReader:getShowValue(H,I)
a["_lb_attr"..G]:setText(J.."+"..K)
G=G+1
end
end
function getHaveInspiredAttrData(a)
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
local c={b["coin_inspire_atts"],b["gold_inspire_atts"]}
local d={}
local e={a._have_inspire["ins_copper_num"]or 0,a._have_inspire["ins_gold_num"]or 0}
for f,h in pairs(e)do
if h>0 then
local i=c[f]
for j,k in pairs(i)do
local l=k[1]
local m=k[2]*tonumber(h)
d[l]=(d[l]or 0)+m
end
end
end
return d
end
function inspireHandler(a,b)
local c=function()
local c=function()
a:close()
end
a._proxy:sendInspire(a._round,b,c)
end
local d=function()end
local e=g.databaseManager.crossClanBattleConfigReader:getConfig()
local f=e["inspire_cost"]
local h=f[b]
local i=string.format("%s%s",h[3],g.priceIconFactory:getPriceNameByTypeAndID(h[1],h[2]))
local j={
cancelCb=d,
sureCb=c,
tip1=string.format(lang("legion_battle_buy_inspire_tip1"),i),
tip2=string.format(lang("translate_1462"),a._show_attrs[b]),
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,j)
end
function createEventTable(a)
local b={}
b["Button_cancel"]=function()a:inspireHandler(1)end
b["Button_sure"]=function()a:inspireHandler(2)end
return b
end
_B(_M,"createTabSound",3343)
function getName(a)return g.panelNameConst.legionCrossInspirePanel end end)
_R("game/modules/legionCross/battle/LegionCrossLegionIcon",function(...) module(...,_SU"BaseUI",_PS)
STATUS_URL={"jsonUI/publicSource/icon/public_icon_legend_success.png","jsonUI/publicSource/icon/public_icon_legend_fail.png"}
function dispose(a)
a:removeIconArmature()
a._item=nil
super.dispose(a)
end
function ctor(a,b,...)
super.ctor(a,b,...)
a._img_icon=ImageView:create()
a._img_icon:ignoreContentAdaptWithSize(false)
a:addChild(a._img_icon)
a._img_status=ImageView:create()
a._img_status:ignoreContentAdaptWithSize(false)
a:addChild(a._img_status)
a._img_support=ImageView:create()
a:addChild(a._img_support)
a._img_my=ImageView:create()
a:addChild(a._img_my)
end
function setData(a,b,c,d,e)
a:removeIconArmature()
c=c or 100
a._item=b
g.util:shader(a._img_icon,0)
local f=false
local h=false
local i=false
local j=false
if a._item:checkIsValid()then
local k=a._item["legion_icon"]
local l=g.databaseManager.clanIconReader:getIconPathById(k)
a._img_icon:loadTexture(l)
a._img_icon:setSize(CCSize(c,c))
a._img_icon:setPosition(ccp(c/2,c/2))
if d==1 then
a._img_status:loadTexture(STATUS_URL[1])
if a._item.is_mylegion then
a:addIconArmature(c)
end
h=true
elseif d==2 then
h=true
a:setFail()
else
h=false
end
a._img_status:setSize(CCSize(34,37))
a:setSize(CCSize(c,c))
a._img_status:setPositionX(a._img_status:getSize().width/2)
a._img_status:setPositionY(a._img_icon:getSize().height-a._img_status:getSize().height/2)
a._img_support:loadTexture("jsonUI/publicSource/word/public_word_yishengyuan.png")
a._img_support:setPosition(ccp(c/2,a._img_support:getSize().height*0.5))
f=true
i=e
a._img_my:loadTexture("jsonUI/publicSource/word/public_word_wofang.png")
a._img_my:setPosition(ccp(c-a._img_my:getSize().width*0.5+10,c-a._img_my:getSize().height*0.5+10))
j=a._item:checkIsMyLegion()
end
a._img_icon:setVisible(f)
a._img_status:setVisible(h)
a._img_support:setVisible(i)
a._img_my:setVisible(j)
end
function setFail(a)
a._img_status:setVisible(true)
a._img_status:loadTexture(STATUS_URL[2])
g.util:shader(a._img_icon,1)
end
_B(_M,"createIconArmature",2,"addIconArmature",36,"removeIconArmature",3082)
function clearData(a)
a._img_icon:setVisible(false)
a._img_status:setVisible(false)
a._img_support:setVisible(false)
a._img_my:setVisible(false)
end
_B(_M,"createInstance",199) end)
_R("game/modules/legionCross/battle/LegionCrossStreakPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossProxy=_RM"legionCross.LegionCrossProxy"
LegionCrossBattleProxy=_RM"legionCross.battle.LegionCrossBattleProxy"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
_B(_M,"dispose",959)
function ctor(a,b,c)
super.ctor(a,b,c)
a._data=c
a._proxy=LegionCrossProxy:ins()
a._battle_proxy=LegionCrossBattleProxy:ins()
a._round=a._proxy:getRound()
a._left_buy_num=a._proxy:getCanBuyStreakTimes(a._round)
local d=a._battle_proxy:getBattleIndexInfo()
if d and#d>0 then
a:dataReady()
else
local e=false
if a._round>g.legionConst.CROSS_STATUS_3 then
e=true
elseif a._round==g.legionConst.CROSS_STATUS_3 then
if a._proxy:getStatus()>=g.legionConst.FIGHTEND then
e=true
end
end
if e then
a._battle_proxy:checkDataAvialable(function()a:dataReady()end)
else
a:dataReady()
end
end
end
function dataReady(a)
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
g.mainData.legionCrossData:setStreakRedTag(a._round,true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_add_win")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_huoyuedian")
a._panel:getUIByName("Label_remain_times"):setText(string.format(lang("world_team_15"),a._left_buy_num))
a._panel:getUIByName("Button_use"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateBuyNum(a,b)
a._buy_num=b
if a._buy_num>a._left_buy_num then
a._buy_num=a._left_buy_num
end
if a._buy_num<0 then
a._buy_num=0
end
local c=0
local d=a._proxy:getHaveBuyStreakNum(a._round)
local e=d+1
local f=e+a._buy_num-1
local h=nil
for i=e,f do
h=a._proxy:getBuyStreakTimesCost(i)
c=c+h[3]
end
a._all_cost=c
if h then
if g.costManager:isCostEnough({h[1],h[2],c})then
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
else
a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))
end
end
a._lb_num:setText(a._buy_num)
a._lb_cost:setText(a._all_cost)
end
_B(_M,"onButtonChangeNum",1250)
function sureHandler(a)
if a._buy_num>0 then
local b=a._proxy:getBuyStreakTimesCost(1)
local c={b[1],b[2],a._all_cost}
a._proxy:sendBuyStreakTimes(a._round,a._buy_num,c,function()
a:close()
end)
end
end
_B(_M,"cancelHandler",143)
function createEventTable(a)
local b={}
b["Button_cancel"]=function()a:cancelHandler()end
b["Button_use"]=function()a:sureHandler()end
b["Button_reduce"]=function()a:onButtonChangeNum(-1)end
b["Button_add"]=function()a:onButtonChangeNum(1)end
return b
end
function createTabSound(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reduce"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.legionCrossStreakPanel end end)
_R("game/modules/legionCross/battle/report/LegionCrossBattleReportProxy",function(...) module(...,_SC"BaseProxy",_PS)_report_id=nil _subRound=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._battle_data=g.mainData.legionCrossBattleReportData end
_B(_M,"_moduleRequestMethodName",3)
function _moduleRequestArgs(a)return{a._report_id}end
_B(_M,"essentialData",37,"parseData",36)
function setReportId(a,b)a._report_id=b end
function setSubRound(a,b)a._subRound=b end
function getAttackInfo(a)return a._battle_data:getAttackInfoByCity(a._report_id,a._subRound)end
function sendGetBattleReport(a,b,c,d)
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_CRASHREPORT,
function(b,c)
a._battle_data:initTeamInfo(a._report_id,a._subRound,b["attackList"])
a._battle_data:initTeamInfo(a._report_id,a._subRound,b["defendList"],true)
a._battle_data:setAttackInfo(a._report_id,a._subRound,b["crash"])
if d then
d()
end
end,{b,c})
end
function getMaxFightNum(a)
local b=a:getAttackInfo()
if b then
return#b
end
end
function getUserInfoByUid(a,b,c)
return a._battle_data:getUserInfoByUid(a._report_id,a._subRound,b,c)
end
function getUserInfoByIndex(a,b,c)
return a._battle_data:getUserInfoByIndex(a._report_id,a._subRound,b,c)
end
function getTeamNumber(a,b)return a._battle_data:getTeamNumber(a._report_id,a._subRound,b)end
function getTeamKey(a,b)
return a._battle_data:getKeyDataByCityAndRound(a._report_id,a._subRound,b)or{}
end
function getStreakNumberByUid(a,b)
local c=a._battle_data:getStreakDataByUid(a._report_id,a._subRound,b)
if c then
return c["streak"]
end
end
function getAttackInfoByFightNum(a,b)
if not b then
return
end
return a._battle_data:getAttackInfoByFightNum(a._report_id,a._subRound,b)
end
function clearData(a)a._battle_data:clearAllInfo()end end)
_R("game/modules/legionCross/battle/report/LegionCrossBattleReportScene",function(...) module(...,_SM"legionBattle.fight.report.LegionBattleReportScene",_PS)
LegionCrossBattleReportProxy=_RM"legionCross.battle.report.LegionCrossBattleReportProxy"
CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
a:clearAllState()
a._is_legion_cross=true
a._report_id=b["report_id"]
a._subRound=b["subRound"]
a._end_data=b["end_dto"]
a._proxy=LegionCrossBattleReportProxy:ins()
a._proxy:setReportId(a._report_id)
a._proxy:setSubRound(a._subRound)
a._proxy:sendGetBattleReport(a._report_id,a._subRound,function()
a:dataReady()
end)
end
function initLayout(a)
super.initLayout(a)
a._img_big_rank:setVisible(false)
a._img_small_rank:setVisible(false)
a._lb_my_vip:setVisible(false)
a._lb_enemy_vip:setVisible(false)
a._panel:getUIByName("Image_v1"):setVisible(false)
a._panel:getUIByName("Image_v2"):setVisible(false)
a._panel:getUIByName("Image_juntuandi1"):setVisible(true)
a._panel:getUIByName("Image_juntuandi2"):setVisible(true)
a._panel:getUIByName("Button_danmu"):setVisible(false)
local b=a._panel:getUIByName("Button_back")
b:setVisible(true)
b:setTouchEnabled(true)
a._panel:getUIByName("ListView_my"):setPosition(ccp(6,10))
a._panel:getUIByName("ListView_enemy"):setPosition(ccp(807,10))
end
function initData(a)super.initData(a)a._max_enter_number=25 end
function updateBaseLayer(a)
local b=a._end_data["friend"]
if b then
local c=b.myInfo["name"]
local d=b.friendInfo["name"]
a._lb_my_legion:setText(c)
a._lb_enemy_legion:setText(d)
end
local e=a._end_data["left_icon"]
if e then
local f=g.databaseManager.clanIconReader:getIconPathById(e)
local h=a._panel:getUIByName("Image_tubiao1")
h:loadTexture(f)
end
local i=a._end_data["right_icon"]
if i then
local j=a._panel:getUIByName("Image_tubiao2")
local k=g.databaseManager.clanIconReader:getIconPathById(i)
j:loadTexture(k)
end
end
_B(_M,"updateStreakLayer",2)
function showFightEndPanel(a)
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
local b=CopyAccountDto:new()
b.type=CopyAccountDto.TYPE_LEGION_CROSS_REPORT
b.backCb=function()
a:closeHandler()
end
b.friend=a._end_data["friend"]
b.left_icon=a._end_data["left_icon"]
b.right_icon=a._end_data["right_icon"]
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})
end
function closeHandler(a)a._proxy:clearData()g.moduleManager.backScene()end end)
_R("game/modules/legionCross/item/LegionCrossLegionItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function setData(a,b,c)
a.legion_id=c["guild_id"]or 0
a.group_id=c["group_id"]or""
a.legion_name=c["guild_name"]
a.rank=c["rank"]
a.level=c["level"]
a.fight_force=c["fight_force_max"]
a.legion_icon=c["icon"]
a.com_num=c["com_num"]or 0
local d={}
local e=c["winRate"]or{}
for f,h in pairs(e)do
d[tonumber(f)]=h
end
a.winRate=d
a.index=b
a.key=a.group_id.."_"..a.legion_id
local i=0
if c["group_id"]and string.len(c["group_id"])>0 then
local j=string.sub(c["group_id"],5,-1)
if string.find(j,"_")then
local k=g.util:split(j,"_")
i=(tonumber(k[1])or 0)+(tonumber(k[2])or 0)
else
i=tonumber(j)
end
end
a.serverName=string.format(".s%s",i%10000)
a.is_mylegion=a:checkIsMyLegion()
end
function checkIsValid(a)
if a.group_id and string.len(a.group_id)>0 then
return true
end
end
function checkIsMyLegion(a)
local b=g.mainData.userdata.group_id
local c=g.mainData.legionData:getGuildID()or 0
local d=b.."_"..c
return d==(a.key)
end
function checkIsTheSameLegion(a,b)
if a:checkIsValid()and b:checkIsValid()then
if a.key==b.key then
return true
end
end
end end)
_R("game/modules/legionCross/mobai/LegionCrossMobaiPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossMobaiProxy=_RM"legionCross.mobai.LegionCrossMobaiProxy"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
function dispose(a)
a._proxy=nil
a:removeLihui()
a:removeRes()
if a._spine_qizi then
a._spine_qizi:dispose()
end
a._spine_qizi=nil
a:_removeNoter()
super.dispose(a)
end
function removeRes(a)
g.assetManager:removeRes("common/UI_qianjunzhenbaguanjunTX_tubiao1")
g.assetManager:removeRes("common/UI_qianjunzhenbaguanjunTX_tubiao2")
g.assetManager:removeRes("common/UI_qianjunzhenbaguanjunTX_long")
g.assetManager:removeRes("common/UI_qianjunzhenbaguanjunTX_beijing")
end
function loadRes(a)
g.assetManager:loadRes("common/UI_qianjunzhenbaguanjunTX_tubiao1")
g.assetManager:loadRes("common/UI_qianjunzhenbaguanjunTX_tubiao2")
g.assetManager:loadRes("common/UI_qianjunzhenbaguanjunTX_long")
g.assetManager:loadRes("common/UI_qianjunzhenbaguanjunTX_beijing")
end
function _removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_MOBAI_UPDATE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_MOBAI_END,a)
end
function _addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_MOBAI_UPDATE,a.updateRed,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_MOBAI_END,a.receiveMobaiEnd,a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=LegionCrossMobaiProxy:ins()
if a._proxy:getTopsUser()then
a:dataReady()
else
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
end
function dataReady(a)
a:loadRes()
a:initLayout()
a:updateLayout()
a:updateRed()
a:_addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_worship")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._lb_title=a._panel:getUIByName("Label_16")
a._lb_leader_name=a._panel:getUIByName("Label_head_name")
a._lb_legion_name=a._panel:getUIByName("Label_name")
a._lb_server=a._panel:getUIByName("Label_serverNumber")
a._img_legion_icon=a._panel:getUIByName("Image_icon")
a._btn_mobai=a._panel:getUIByName("Button_gold")
a._btn_mobai:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._img_mobai_red=a._panel:getUIByName("Image_gold_red")
local b=a._panel:getUIByName("Image_14")
UIEffectUtil:playArmature("UI_qianjunzhenbaguanjunTX_tubiao1",nil,ccp(571,325),0,a._panel)
UIEffectUtil:playArmature("UI_qianjunzhenbaguanjunTX_tubiao2",nil,ccp(568,320),0,a._panel,2)
UIEffectUtil:playArmature("UI_qianjunzhenbaguanjunTX_long",nil,ccp(580,340),0,a._panel,1)
UIEffectUtil:playArmature("UI_qianjunzhenbaguanjunTX_beijing",nil,ccp(568,320),0,a._panel,0)
local c=g.spineSpriteManager:getEffectSprite("kuafudonghua","kuafudonghua",1)
c:setAnchorPoint(ccp(0.5,0.5))
c:setPosition(ccp(1000,420))
c:playAnimation("kuafudonghua",true)
a._panel:addChild(c,1)
a._spine_qizi=c
end
function updateLayout(a)
a:removeLihui()
a._lb_title:setText(string.format(lang("translate_1498"),a._proxy:getSessionNum()))
local b=a._proxy:getTopsUser()or{}
local c=b["leader_info"]
if c and c["utid"]then
local d=c["dress_id"]
local e=c["utid"]
local f=g.databaseManager.heroReader:getInfoById(e)
local h=nil
local i=f["sex"]
if d then
local j=g.databaseManager.fashionReader:getRowById(d)
h=j["lihui_id"][i]
else
h=f["lh_id"]
end
if h then
local k=a._panel:getUIByName("Panel_player")
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(h)
a._lihui_sprite:setAnchorPoint(ccp(0.5,0))
a._lihui_sprite:setScale(0.8)
k:addChild(a._lihui_sprite)
end
a._lb_leader_name:setText(c["uname"])
local l=c["quality"]or 1
local m=ccc3(g.qualityColourConst.getColourByQualityId(l))
a._lb_leader_name:setColor(m)
end
local n=b["guild_info"]
if n then
local o=n["icon"]or 1
local p=g.databaseManager.clanIconReader:getIconPathById(o)
a._img_legion_icon:loadTexture(p)
a._lb_legion_name:setText(n["guild_name"])
a._lb_server:setText(n["serverName"])
end
end
function updateRed(a)
local b=a._proxy:checkHasMobai()
if b then
g.util:shader(a._btn_mobai,1,true)
a._btn_mobai:setTitleText(lang("translate_1499"))
else
g.util:shader(a._btn_mobai,0,true)
a._btn_mobai:setTitleText(lang("translate_1500"))
end
local c=a._proxy:checkCanMobai()
a._img_mobai_red:setVisible(c)
end
_B(_M,"removeLihui",3191)
function mobaiHandler(a)g.moduleManager.open(g.panelNameConst.legioncCrossMobaiSelectPanel)end
_B(_M,"rewardScanHandler",1156,"explainHandler",1416)
function reviewHandler(a)
local b={}
b["round"]=g.legionConst.CROSS_STATUS_7
b["is_end"]=true
g.moduleManager.open(g.sceneNameConst.legionCrossBattleReviewScene,b,true)
end
_B(_M,"backHandler",143)
function receiveMobaiEnd(a)
local b=a._proxy:checkIsInOpenTime()
if b then
g.moduleManager.close(g.panelNameConst.legioncCrossMobaiSelectPanel)
g.moduleManager.close(g.panelNameConst.legionCrossRewardScanPanel)
g.moduleManager.close(g.panelNameConst.introductionPanel)
a:backHandler()
end
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:backHandler()end
b["Button_reward"]=function()a:rewardScanHandler()end
b["Button_explain"]=function()a:explainHandler()end
b["Button_review"]=function()a:reviewHandler()end
b["Button_gold"]=function()a:mobaiHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_review"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.legionCrossMobaiPanel end
function backPanel(a)super.backPanel(a)a:receiveMobaiEnd()end end)
_R("game/modules/legionCross/mobai/LegionCrossMobaiProxy",function(...) module(...,_SC"BaseProxy",_PS)
_B(_M,"ins",951,"ctor",2220)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSCLANBATTLE_GET_TOP end
_B(_M,"_moduleRequestArgs",37,"essentialData",37)
function parseData(a,b)g.mainData.legionCrossData:setTopsUser(b)end
function getSessionNum(a)
local b=a._config["sess"]
local c=a:checkIsInOpenTime()
if c then
return b
elseif g.mainData.legionCrossData:isEndTimeAfter()then
return b
else
return math.max(b-1,1)
end
end
function checkIsInOpenTime()return g.mainData.legionCrossData:checkIsInOpenTime()end
function getTopsUser(a)return g.mainData.legionCrossData:getTopsUser()end
function checkHasMobai(a)
local b=g.mainData.legionCrossData:getMobaiTime()
if b and b>0 then
local c=g.timeUtil:checkTimeIsToday(b)
return c
end
end
function checkCanMobai(a,b)return g.mainData.legionCrossData:checkCanMobai(b)end
function sendMobai(a,b)
if not b then
return
end
if not a:checkCanMobai(true)then
return
end
local c=a._config["wish_cost"]
local d=c[b]
if not g.costManager:isCostEnough(d,true)then
return
end
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_MOBAI,
function(c,d)
a:onMobaiSuccess(c,b)
end,
{b})
end
function onMobaiSuccess(a,b,c)
if b=="ok"then
local d=g.timeManager:getServerTime()
g.mainData.legionCrossData:setMobaiTime(d)
local e=a._config["wish_cost"]
local f=e[c]
g.costManager:spend(f)
local h="wish_reward"..c
local i=a._config[h]
if i then
g.rewardManager:addRewardsByFixTb(i,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)
end
sendNotification(g.noteConst.NOTE_LEGION_CROSS_MOBAI_UPDATE)
end
end end)
_R("game/modules/legionCross/mobai/LegionCrossMobaiRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldSoloMobaiRewardCell=_RM"worldSolo.mobai.WorldSoloMobaiRewardCell"
_B(_M,"dispose",4040)
function ctor(a,b,c)
super.ctor(a)
a._user_data=c
a:initLayout()
a:updateLayout()
a:setOutSideClose(true)
end
_B(_M,"initLayout",7147)
function updateLayout(a)
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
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
function getName(a)return g.panelNameConst.legionCrossMobaiRewardPanel end end)
_R("game/modules/legionCross/mobai/LegioncCrossMobaiSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossMobaiProxy=_RM"legionCross.mobai.LegionCrossMobaiProxy"
_proxy=nil
_user_data=nil
function dispose(a)a._user_data=nil super.dispose(a)end
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionCrossMobaiProxy:ins()
a:initLayout()
a:updateLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_worship_in")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_server=a._panel:getUIByName("Label_serverNumber")
a._img_icon=a._panel:getUIByName("Image_icon")
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
local c=b["wish_cost"]
local d=a._panel:getUIByName("Image_icon_chuji")
local e=a._panel:getUIByName("Image_icon_zhongji")
local f=a._panel:getUIByName("Image_icon_gaoji")
local h=a._panel:getUIByName("Label_gold_chuji")
local i=a._panel:getUIByName("Label_gold_zhongji")
local j=a._panel:getUIByName("Label_gold_gaoji")
g.util.addLabelStroke(h,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(i,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(j,ccc3(0x82,0x24,0x0f))
local k={d,e,f}
local l={h,i,j}
for m,n in ipairs(c)do
local o=n[1]
local p=n[3]
local q=g.priceIconFactory:getPriceIconPath(o)
k[m]:loadTexture(q)
l[m]:setText(p)
end
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
end
function updateLayout(a)
local b=a._proxy:getTopsUser()or{}
local c=b["guild_info"]
if not c then
return
end
local d=c["icon"]or 1
local e=g.databaseManager.clanIconReader:getIconPathById(d)
a._img_icon:loadTexture(e)
a._lb_name:setText(c["guild_name"])
a._lb_server:setText(c["serverName"])
end
function mobaiHandler(a,b)print("---------- mobaiHandler ---- ")a._proxy:sendMobai(b)end
function scanHandler(a)g.moduleManager.open(g.panelNameConst.legionCrossMobaiRewardPanel)end
_B(_M,"createEventTab",6018,"createTabSound",5106)
function getName(a)return g.panelNameConst.legioncCrossMobaiSelectPanel end end)
_R("game/modules/legionCross/record/LegionCrossDetailRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
IMG_RESULT={"jsonUI/publicSource/word/public_word_sheng.png","jsonUI/publicSource/word/public_word_bai.png"}
_data=nil
_B(_M,"dispose",954,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_record_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_round=a._panel:getUIByName("Label_little")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_enemy_name=a._panel:getUIByName("Label_number")
a._img_state=a._panel:getUIByName("Image_result")
g.util.addLabelStroke(a._lb_round,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_enemy_name,ccc3(0,0,0))
end
_B(_M,"setData",3636)
function updateCell(a)
local b=a._data["left_info"]or{}
a._lb_name:setText(b["uname"]..b["serverName"])
local c=b.quality or 1
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c)))
local d=a._data["right_info"]or{}
a._lb_enemy_name:setText(d["uname"]..d["serverName"])
local e=d.quality or 1
a._lb_enemy_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))
a._lb_round:setText(string.format(lang("translate_1464"),a._index))
local f=IMG_RESULT[1]
if not a._data["result"]then
f=IMG_RESULT[2]
end
a._img_state:loadTexture(f)
end
_B(_M,"checkHandler",1885,"createEventTable",2607,"createTabSound",1927) end)
_R("game/modules/legionCross/record/LegionCrossDetailRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossRecordProxy=_RM"legionCross.record.LegionCrossRecordProxy"
LegionCrossDetailRecordCell=_RM"legionCross.record.LegionCrossDetailRecordCell"
_proxy=nil
_data=nil
_B(_M,"dispose",2945)
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._record_id=c["record_id"]
a._subRound=c["subRound"]
a._proxy=LegionCrossRecordProxy:ins()
if a._proxy:getDetailRecordByRecordId(a._record_id,a._subRound)then
a:dataReady()
else
a._proxy:sendGetDetailRecord(a._record_id,a._subRound,c["is_atk"],function()
a:dataReady()
end)
end
end
_B(_M,"dataReady",1676)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_record")
a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_check")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,LegionCrossDetailRecordCell,120,5)
end
function updateList(a,b)
local c=a._proxy:getDetailRecordByRecordId(a._record_id,a._subRound)or{}
a._list_adapter:resetData(c)
end
_B(_M,"backHandler",143)
function getName(a)return g.panelNameConst.legionCrossDetailRecordPanel end end)
_R("game/modules/legionCross/record/LegionCrossGroupRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossRecordProxy=_RM"legionCross.record.LegionCrossRecordProxy"
IMG_RESULT={"jsonUI/publicSource/word/public_word_sheng.png","jsonUI/publicSource/word/public_word_bai.png"}
_data=nil
_B(_M,"dispose",1634)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossRecordProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_record_team_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_round=a._panel:getUIByName("Label_name")
a._lb_left_num=a._panel:getUIByName("Label_people_number")
a._img_state=a._panel:getUIByName("Image_result")
g.util.addLabelStroke(a._lb_round,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_left_num,ccc3(0,0,0))
end
_B(_M,"setData",3639)
function updateCell(a)
a._lb_round:setText(string.format(lang("translate_1465"),a._index))
a._lb_left_num:setText(a._data["left_num"]or 0)
local b=IMG_RESULT[1]
if not a._data["result"]then
b=IMG_RESULT[2]
end
a._img_state:loadTexture(b)
end
function checkHandler(a)
local b=a._data["record_id"]
local c=a._data["is_atk"]
g.moduleManager.open(g.panelNameConst.legionCrossDetailRecordPanel,{record_id=b,is_atk=c,subRound=a._index})
end
function checkFightHandler(a)
local b=a._proxy:getCurLegionVsData()
if b then
local c=a._data["is_atk"]
local d={}
local e={}
if c then
d=b["left_info"]
e=b["right_info"]
else
d=b["right_info"]
e=b["left_info"]
end
local f={}
f["friend"]={
myInfo={name=d["guild_name"]..d["serverName"],fc=d["fight_force_max"]},
friendInfo={name=e["guild_name"]..e["serverName"],fc=e["fight_force_max"]}
}
f["left_icon"]=d["icon"]
f["right_icon"]=e["icon"]
local h={}
h["report_id"]=a._data["record_id"]
h["end_dto"]=f
h["subRound"]=a._index
g.moduleManager.open(g.sceneNameConst.legionCrossBattleReportScene,h,true)
end
end
function createEventTable(a)
local b={}
b["Button_check"]=function()a:checkFightHandler()end
b["Button_check_minute"]=function()a:checkHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_check_minute"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legionCross/record/LegionCrossGroupRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossRecordProxy=_RM"legionCross.record.LegionCrossRecordProxy"
LegionCrossGroupRecordCell=_RM"legionCross.record.LegionCrossGroupRecordCell"
_proxy=nil
_data=nil
function dispose(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._proxy:clearGroupDatas()
a._proxy=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._record_id=c["record_id"]
a._proxy=LegionCrossRecordProxy:ins()
a._proxy:setCurLegionVsData(c)
if a._proxy:getGroupRecordByRecordId(a._record_id)then
a:dataReady()
else
a._proxy:sendGetGroupRecordByRecord(a._record_id,c["is_atk"],function()a:dataReady()end)
end
end
_B(_M,"dataReady",1676)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_record_team")
a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_check")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,LegionCrossGroupRecordCell,120,5)
end
function updateList(a,b)
local c=a._proxy:getGroupRecordByRecordId(a._record_id)or{}
a._list_adapter:resetData(c)
end
_B(_M,"backHandler",143)
function getName(a)return g.panelNameConst.legionCrossGroupRecordPanel end end)
_R("game/modules/legionCross/record/LegionCrossRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossProxy=_RM"legionCross.LegionCrossProxy"
IMG_RESULT={"jsonUI/publicSource/word/public_word_sheng.png","jsonUI/publicSource/word/public_word_bai.png"}
_data=nil
_B(_M,"dispose",954,"ctor",2394)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_grade_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_battle_name=a._panel:getUIByName("Label_big")
a._lb_round=a._panel:getUIByName("Label_little")
a._lb_left_name=a._panel:getUIByName("Label_name_left")
a._lb_left_server=a._panel:getUIByName("Label_number_left")
a._lb_right_name=a._panel:getUIByName("Label_name_right")
a._lb_right_server=a._panel:getUIByName("Label_number_right")
a._img_left_result=a._panel:getUIByName("Image_result_left")
a._img_right_result=a._panel:getUIByName("Image_result_right")
g.util.addLabelStroke(a._lb_battle_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_round,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_left_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_left_server,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_right_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_right_server,ccc3(0,0,0))
end
_B(_M,"setData",3007)
function updateCell(a)
local b=a._data["left_info"]or{}
a._lb_left_name:setText(b["guild_name"]or"")
a._lb_left_server:setText(b["serverName"])
local c=a._data["right_info"]or{}
a._lb_right_name:setText(c["guild_name"]or"")
a._lb_right_server:setText(c["serverName"])
local d=a._data["round"]
local e=a._proxy:getShowTimeDesByRound(d)
a._lb_battle_name:setText(e)
if d==g.legionConst.CROSS_STATUS_3 then
a._lb_round:setText(string.format(lang("translate_1463"),a._data["subRound"]))
a._lb_battle_name:setPositionX(-2)
else
a._lb_round:setText(" ")
a._lb_battle_name:setPositionX(80)
end
local f=a._data["is_win"]
local h=IMG_RESULT[1]
local i=IMG_RESULT[2]
if not f then
h=IMG_RESULT[2]
i=IMG_RESULT[1]
end
a._img_left_result:loadTexture(h)
a._img_right_result:loadTexture(i)
end
function checkHandler(a)
local b={
record_id=a._data["record_id"],
is_atk=a._data["is_atk"],
left_info=a._data["left_info"],
right_info=a._data["right_info"]
}
g.moduleManager.open(g.panelNameConst.legionCrossGroupRecordPanel,b)
end
_B(_M,"createEventTable",2607,"createTabSound",1927) end)
_R("game/modules/legionCross/record/LegionCrossRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossRecordProxy=_RM"legionCross.record.LegionCrossRecordProxy"
LegionCrossRecordCell=_RM"legionCross.record.LegionCrossRecordCell"
_proxy=nil
_data=nil
function dispose(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._proxy:clearDatas()
super.dispose(a)
end
function ctor(a,b,...)
super.ctor(a)
a._proxy=LegionCrossRecordProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",1676)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_grade")
a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_check")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,LegionCrossRecordCell,160,5)
a._lb_lose=a._panel:getUIByName("Label_3")
g.util.addLabelStroke(a._lb_lose)
end
function updateList(a,b)local c=a._proxy:getRecordData()or{}a._list_adapter:resetData(c)end
_B(_M,"backHandler",143,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.legionCrossRecordPanel end end)
_R("game/modules/legionCross/record/LegionCrossRecordProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
_record_data=nil
_group_record_data=nil
_detail_record_data=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSCLANBATTLE_MYRECORD end
_B(_M,"_moduleRequestArgs",37,"essentialData",683)
function parseData(a,b)a:initRecordData(b)end
function initRecordData(a,b)
a._record_data={}
if not b then
return
end
local c=g.mainData.userdata.group_id.."_"..(g.mainData.legionData:getGuildID()or 0)
local d=function(b)
local d=b["attack"]
local e=b["defend"]
local f=b["result"]
local g=b["record_id"]
local h=d["group_id"].."_"..d["guild_id"]
local i=e["group_id"].."_"..e["guild_id"]
local j={}
local k={}
local l=false
local m=false
if c==h then
j=d
k=e
l=f
m=true
elseif c==i then
j=e
k=d
l=not f
end
j["serverName"]=a:getServerName(j["group_id"])
k["serverName"]=a:getServerName(k["group_id"])
return{left_info=j,right_info=k,record_id=g,is_win=l,is_atk=m}
end
local e={}
for f,h in pairs(b)do
f=tonumber(f)
for i,j in pairs(h)do
local k=d(j)
k["round"]=f
k["subRound"]=tonumber(i)
table.insert(e,k)
end
end
local l=function(a,b)
if a["round"]==b["round"]then
return a["subRound"]>b["subRound"]
else
return a["round"]>b["round"]
end
end
table.sort(e,l)
a._record_data=e
end
_B(_M,"getServerName",6988)
function getRecordData(a)return a._record_data end
function setCurLegionVsData(a,b)a._legion_vs_data=b end
function getCurLegionVsData(a,b)return a._legion_vs_data end
function getGroupRecordByRecordId(a,b)
if a._group_record_data and a._group_record_data[b]then
return a._group_record_data[b]
end
end
function handlerGroupRecordData(a,b,c,d)
if not a._group_record_data then
a._group_record_data={}
end
local e={}
for f,g in pairs(d)do
f=tonumber(f)
local h={}
local i=false
local j=0
if c then
i=g["result"]
j=g["attackLastNum"]
else
i=not g["result"]
j=g["defendLastNum"]
end
h["result"]=i
h["left_num"]=j
h["is_atk"]=c
h["record_id"]=b
e[f]=h
end
a._group_record_data[b]=e
end
function sendGetGroupRecordByRecord(a,b,c,d)
if a:getGroupRecordByRecordId(b)then
if d then
d()
end
else
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_MYGROUPRECORD,function(e,f)
a:handlerGroupRecordData(b,c,e)
if d then
d()
end
end,{b})
end
end
function getDetailRecordByRecordId(a,b,c)
if a._detail_record_data and a._detail_record_data[b]and a._detail_record_data[b][c]then
return a._detail_record_data[b][c]
end
end
function handlerDetailRecordData(a,b,c,d,e)
if not a._detail_record_data then
a._detail_record_data={}
end
if not b or not e then
return
end
local f=""
local g=""
local h=a:getCurLegionVsData()
if h then
f=h["left_info"]["serverName"]
g=h["right_info"]["serverName"]
end
local i=function(a)
local b={}
for c,d in pairs(a)do
b[d["uid"]]=d
end
return b
end
local j={}
local k=i(e["atkList"]or{})
local l=i(e["defList"]or{})
local m=e["battle"]or{}
for n,o in ipairs(m)do
local p=k[o[1]]
local q=l[o[2]]
local r=o[3]
local s={}
local t={}
local u=false
if d then
s=p
t=q
u=r
else
s=q
t=p
u=not r
end
s["serverName"]=f
t["serverName"]=g
local v=o[4]
local w={left_info=s,right_info=t,result=u,battle_id=v}
table.insert(j,w)
end
if not a._detail_record_data[b]then
a._detail_record_data[b]={}
end
a._detail_record_data[b][c]=j
end
function sendGetDetailRecord(a,b,c,d,e)
if a:getDetailRecordByRecordId(b,c)then
if e then
e()
end
else
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GET_MYDETAILRECORD,function(f,g)
a:handlerDetailRecordData(b,c,d,f)
if e then
e()
end
end,{b,c})
end
end
function clearGroupDatas(a)a._legion_vs_data=nil a._detail_record_data=nil end
function clearDatas(a)
a:clearGroupDatas()
a._group_record_data=nil
a._record_data=nil
end end)
_R("game/modules/legionCross/review/LegionCrossBattleReviewScene",function(...) module(...,_SM"legionCross.battle.LegionCrossBattleScene",_PS)
_B(_M,"dispose",224)
function ctor(a,b)
b=b or{}
a._show_round=b["round"]
a._is_end=b["is_end"]
a._cross_proxy=LegionCrossProxy:ins()
a._proxy=LegionCrossBattleProxy:ins()
a:dataReady()
end
function dataReady(a)
local b=function()
a:loadRes()
a:initLayout()
a:updateReviewLayout()
a:updateListView()
a:addNoter()
a:sceneReady()
end
if a._is_end and not a._proxy:getHistoryBattleInfo(a._show_round)then
a._proxy:sendGetHistoryBattle(a._show_round,b)
else
b()
end
end
function updateReviewLayout(a)
local b=a._panel:getUIByName("Button_add")
b:setVisible(false)
local c=a._panel:getUIByName("Button_message")
c:setVisible(false)
if a._show_round<=g.legionConst.CROSS_STATUS_5 then
a._btn_check:setVisible(false)
a._btn_left:setVisible(false)
a._btn_right:setVisible(false)
a.tabButtons:resetBtnVisible()
a._btn_one:setTitleText(lang("ui_2416"))
else
a.tabButtons:setBtnVisible({false,true,true,true})
a._btn_check:setVisible(true)
a._btn_left:setVisible(false)
a._btn_right:setVisible(false)
a._btn_one:setTitleText(lang("translate_1460"))
end
local d=a._cross_proxy:getShowTimeDesByRound(a._show_round)
a._lb_name:setText(string.format("%s",d))
a._lb_jie:setText(a._cross_proxy:getSessionNum())
a._lb_time:setText(" ")
a._lb_time_des:setText(" ")
a._lb_state:setText(" ")
end
function updateListView(a)
if not a._page_adapter then
local b=PageNavigator:new()
b:regUI(a._btn_left,a._btn_right,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._btn_left:setTouchEnabled(false)
a._btn_right:setTouchEnabled(false)
local c=a._panel:getUIByName("ListView_20")
a._page_adapter=ListViewWithPageNavigatorAdapter:new()
local d=1136
if g.layerManager.is_need_selfAdaptation_bg then
d=d*g.layerManager.selfAdaptation_scaleX
g.selfAdaptationBgUtil.setLayoutSizeX(c)
end
a._page_adapter:regInfo(c,b,1,LegionCrossBattleCell,d)
a._page_adapter:setTouchMovedEnabled(false)
end
local e=a._proxy:getListDataByRound(a._show_round,a._is_end,true)or{}
a._page_adapter:refreshData(e)
end
_B(_M,"sceneReady",228,"statusChange",2)
function checkHandler(a)
if a._show_round>=g.legionConst.CROSS_STATUS_6 then
a._show_round=g.legionConst.CROSS_STATUS_5
a:updateReviewLayout()
a:updateListView()
end
end
function closeHandler(a)
if a._is_end then
if a._show_round<=g.legionConst.CROSS_STATUS_5 then
a._show_round=g.legionConst.CROSS_STATUS_7
a:updateReviewLayout()
a:updateListView()
else
g.moduleManager.backScene()
end
else
g.moduleManager.backScene()
end
end end)
_R("game/modules/legionCross/support/LegionCrossMySupportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
LegionCrossProxy=_RM"legionCross.LegionCrossProxy"
_data=nil
_B(_M,"dispose",954,"ctor",2394)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_my_cheer_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_battle_name=a._panel:getUIByName("Label_number")
a._lb_legion_name=a._panel:getUIByName("Label_name")
a._lb_server=a._panel:getUIByName("Label_server")
a._lb_reward=a._panel:getUIByName("Label_award")
a._img_result=a._panel:getUIByName("Image_result")
g.util.addLabelStroke(a._lb_battle_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_legion_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_server,ccc3(0,0,0))
end
_B(_M,"setData",3007)
function updateCell(a)
local b=a._data["round"]
local c=a._proxy:getNameByRound(b)or""
a._lb_battle_name:setText(c)
a._lb_legion_name:setText(a._data["guild_name"])
a._lb_server:setText(a:getServerName(a._data["group_id"]))
local d=a._data["result"]
local e=false
local f=nil
local h=false
if d==1 then
f=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_jinji")
h=true
elseif d==2 then
f=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_taotai")
end
if f then
a._img_result:loadTexture(f)
e=true
end
a._img_result:setVisible(e)
a._lb_reward:setVisible(h)
end
_B(_M,"getServerName",6988) end)
_R("game/modules/legionCross/support/LegionCrossMySupportPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossSupportProxy=_RM"legionCross.support.LegionCrossSupportProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossMySupportCell=_RM"legionCross.support.LegionCrossMySupportCell"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
_B(_M,"dispose",3544)
function ctor(a,b,c)
super.ctor(a,b,c)
a._data=c
a._proxy=LegionCrossSupportProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",1675)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_my_cheer")
a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_cheer")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,LegionCrossMySupportCell,95,5)
end
function updateLayout(a)local b=a._proxy:getMySupportList()a._list_adapter:resetData(b)end
function getName(a)return g.panelNameConst.legionCrossMySupportPanel end end)
_R("game/modules/legionCross/support/LegionCrossSupportItem",function(...) module(...,_SU"BaseUI",_PS)
LegionCrossSupportProxy=_RM"legionCross.support.LegionCrossSupportProxy"
UIEffectUtil=_RU"UIEffectUtil"
function dispose(a)
a._data=nil
a._round=nil
a._proxy=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossSupportProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_cheer_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_name=a._panel:getUIByName("Label_name_left")
a._lb_server=a._panel:getUIByName("Label_server_left")
a._lb_support_num=a._panel:getUIByName("Label_choiceNumber_left")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_server,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_support_num,ccc3(0,0,0))
a._lb_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a._panel:getUIByName("Panel_fighting"):addChild(a._lb_power)
a._img_icon=a._panel:getUIByName("Image_icon_left")
a._img_select=a._panel:getUIByName("Image_choice_left_in")
a._btn_select=a._panel:getUIByName("Image_choice_left")
end
function setData(a,b,c,d,e)
a._data=b
a._round=c
a._is_support=d
a._support_num=e or 0
a:updateView()
end
function updateView(a)
a._lb_name:setText(a._data["legion_name"])
a._lb_server:setText(a._data["serverName"])
a._lb_power:setText(a._data["fight_force"])
local b=g.databaseManager.clanIconReader:getIconPathById(a._data["legion_icon"])
a._img_icon:loadTexture(b)
a._btn_select:setTouchEnabled(not a._is_support)
local c=a._proxy:checkLegionIsSupport(a._round,a._data)
a._img_select:setVisible(c)
a._lb_support_num:setText(a._support_num)
end
function setSelect(a,b)a._is_select=b a._img_select:setVisible(a._is_select)end
function chooseHandler(a)
if a._is_support then
return
end
local b=not a._is_select
local c={}
c["state"]=b
c["data"]=a._data
sendNotification(g.noteConst.NOTE_LEGION_CROSS_CHOOSE_LEGION,c)
end
function createEventTable(a)
local b={}
b["Image_choice_left"]=function()a:chooseHandler()end
return b
end
function createTabSound(a)
local b={}
b["Image_choice_left"]=g.soundConst.SOUND_SELECTED
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/legionCross/support/LegionCrossSupportPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossSupportProxy=_RM"legionCross.support.LegionCrossSupportProxy"
LegionCrossSupportItem=_RM"legionCross.support.LegionCrossSupportItem"
TemplateItem=_RS"item.TemplateItem"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
_B(_M,"dispose",1652)
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_CHOOSE_LEGION,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_CHOOSE_LEGION,a.receiveChoose,a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._data=c
a._info_left=a._data["info1"]
a._info_right=a._data["info2"]
a._round=a._data["round"]
a._support_call=a._data["support_call"]
a._proxy=LegionCrossSupportProxy:ins()
a._support_num={}
a._proxy:sendGetLegionSupportNum(a._info_left,a._info_right,function(b)
a._support_num=b
a:dataReady()
end)
end
function dataReady(a)
a:initLayout()
a:updateLayout()
a:addNoter()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_cheer")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._btn_support=a._panel:getUIByName("Button_47")
a._btn_support:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
g.util.addLabelStroke(a._panel:getUIByName("Label_coin1"),ccc3(0,0,0))
g.util.addLabelStroke(a._panel:getUIByName("Label_coin2"),ccc3(0,0,0))
g.util.addLabelStroke(a._panel:getUIByName("Label_cost"),ccc3(0,0,0))
end
function updateLayout(a)
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
local c=b["support_cost"]
local d=a._panel:getUIByName("Image_cost")
local e=a._panel:getUIByName("Label_cost")
d:loadTexture(g.priceIconFactory:getPriceIconPath(c[1][1]))
e:setText(c[1][3])
local f=b["support_award"]
for h=1,2 do
local i=a._panel:getUIByName("Image_coin"..h)
local j=a._panel:getUIByName("Label_coin"..h)
local k=f[h]
if k then
local l=1
if k[1]==g.priceTypeConst.ITEM then
local m=TemplateItem:new(k[2])
local n=m:getDBTable()
local o=m.small_pic
i:setScale(0.5)
l=1/0.5
i:loadTexture(o)
j:setPositionX(50)
else
i:setScale(1)
i:loadTexture(g.priceIconFactory:getPriceIconPath(k[1]))
j:setPositionX(28)
end
j:setScale(l)
j:setText(k[3])
else
i:setVisible(false)
j:setVisible(false)
end
end
a._is_support=a._proxy:checkLegionIsSupport(a._round,a._info_left)or
a._proxy:checkLegionIsSupport(a._round,a._info_right)
if a._is_support then
g.util:shader(a._btn_support,1,true)
a._btn_support:setTitleText(lang("translate_1495"))
else
g.util:shader(a._btn_support,0,true)
a._btn_support:setTitleText(lang("ui_2467"))
end
a._btn_support:setTouchEnabled(not a._is_support)
a._items={}
local p=a._panel:getUIByName("Panel_left")
if a._info_left and a._info_left:checkIsValid()then
if not a._left_item then
a._left_item=LegionCrossSupportItem:new()
p:addChild(a._left_item)
end
a._left_item:setData(a._info_left,a._round,a._is_support,a._support_num[1])
a._items[a._info_left.key]=a._left_item
end
local q=a._panel:getUIByName("Panel_right")
if a._info_right and a._info_right:checkIsValid()then
if not a._right_item then
a._right_item=LegionCrossSupportItem:new()
q:addChild(a._right_item)
end
a._right_item:setData(a._info_right,a._round,a._is_support,a._support_num[2])
a._items[a._info_right.key]=a._right_item
end
end
function receiveChoose(a,b)
local c=b["data"]
local d=c["state"]
local e=c["data"]
local f=a._select_info
if f then
if not f:checkIsTheSameLegion(e)then
local g=a._items[f.key]
g:setSelect(false)
end
end
local h=a._items[e.key]
h:setSelect(d)
if d then
a._select_info=e
else
a._select_info=nil
end
end
function sureHandler(a)
if a._is_support then
return
end
if not a._select_info then
g.alertSuspend:showAlert(lang("translate_1497"))
return
end
a._proxy:sendSupport(a._round,a._info_left,a._info_right,a._select_info,function()
local b=a._support_call
a:close()
if b then
b()
end
end)
end
function createEventTable(a)
local b={}
b["Button_47"]=function()a:sureHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_47"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.legionCrossSupportPanel end end)
_R("game/modules/legionCross/support/LegionCrossSupportProxy",function(...) module(...,_SC"BaseProxy",_PS)_my_support_list=nil _cheer_list=nil
_B(_M,"ins",951,"ctor",2220)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSCLANBATTLE_MY_SUPPORT end
_B(_M,"_moduleRequestArgs",37)
function parseData(a,b)a:initMySupportList(b)end
_B(_M,"essentialData",683)
function initMySupportList(a,b)
a._my_support_list={}
if not b then
return
end
local c=function(a,b)
if a["round"]==b["round"]then
return a["pos"]<b["pos"]
else
return a["round"]>b["round"]
end
end
local d={}
for e,f in pairs(b)do
e=tonumber(e)
for g,h in pairs(f)do
g=tonumber(g)
local i=h
i["round"]=e
i["pos"]=g
table.insert(d,i)
end
end
table.sort(d,c)
a._my_support_list=d
end
function sendGetLegionSupportNum(a,b,c,d)
b=b or{}
c=c or{}
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_GETSUPPORTNUM,function(a,b)
if d then
d(a)
end
end,{b["group_id"],b["legion_id"],c["group_id"],c["legion_id"]})
end
_B(_M,"getRound",908,"getStatus",909)
function getMySupportList(a)return a._my_support_list end
function getSupportInfoByRound(a,b)
return g.mainData.legionCrossData:getSupportInfoByRound(b)
end
function checkLegionIsSupport(a,b,c)
if not b or not c then
return
end
local d=a:getSupportInfoByRound(b)
if d then
local e=c.key
return d[e]
end
end
function checkCanSupport(a,b,c,d,e)
if not g.mainData.legionCrossData:checkCanSupport(b,e)then
return
end
local f=false
local h=a:getSupportInfoByRound(b)
if h then
local i=a:checkLegionIsSupport(b,c)or a:checkLegionIsSupport(b,d)
f=not i
else
f=true
end
if f then
local j=a._config["support_cost"]
if g.costManager:isCostEnoughByList(j,e)then
return true
end
else
if e then
g.alertSuspend:showAlert(lang("translate_1493"))
end
return
end
end
function sendSupport(a,b,c,d,e,f)
local h=g.mainData.legionCrossData:getIndexByLegionItem(e)
if not h then
return
end
if a:checkCanSupport(b,c,d,true)then
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_SUPPORT,function(c,d)
g.mainData.legionCrossData:successSupportByRound(b,e)
local h=a._config["support_cost"]
g.costManager:spendByList(h)
if f then
f()
end
g.alertSuspend:showAlert(lang("translate_1494"))
end,{h-1})
end
end end)
_R("game/modules/legionCross/team/LegionCrossTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
LegionCrossTeamProxy=_RM"legionCross.team.LegionCrossTeamProxy"
_B(_M,"dispose",1634)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossTeamProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_list_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_bg=a._panel:getUIByName("Image_bg2")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_power=a._panel:getUIByName("Label_fighting")
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_status=a._panel:getUIByName("Label_type")
a._btn_change=a._panel:getUIByName("Button_change")
a._btn_change:enableTitleStroke(ccc3(0,0,0),1,true)
a._lb_rank=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a._lb_rank:setScale(0.5)
a._lb_rank:setAnchorPoint(0.5,0)
a._panel:getUIByName("Panel_number"):addChild(a._lb_rank)
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_power,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_level,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_status,ccc3(0,0,0))
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
if a._index%2==0 then
a._img_bg:setVisible(true)
else
a._img_bg:setVisible(false)
end
a:updateCell()
end
function updateCell(a)
local b=a._data.quality
if b==0 then
b=1
end
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a._lb_name:setColor(c)
a._lb_name:setText(a._data["uname"])
a._lb_level:setText("LV."..a._data["level"])
a._lb_power:setText(a._data["fight_force"])
local d=a._proxy:checkCanChangeTeam()
if a._data["in_team"]then
a._lb_rank:setVisible(true)
a._lb_rank:setText(a._index)
if a._data["is_lock"]then
a._lb_status:setText(lang("translate_1482"))
a._btn_change:setVisible(false)
else
if d then
a._btn_change:setVisible(true)
a._lb_status:setText("")
else
a._btn_change:setVisible(false)
a._lb_status:setText(lang("translate_1483"))
end
end
a._panel:setPositionX(0)
else
a._lb_status:setText(lang("translate_1484"))
if d then
a._btn_change:setVisible(true)
a._btn_change:setTitleText(lang("ui_2432"))
a._lb_status:setText(" ")
else
a._btn_change:setVisible(false)
a._lb_status:setText(lang("translate_1484"))
end
a._panel:setPositionX(-90)
end
end
function changeHandler(a)
local b=a._proxy:checkCanChangeTeam(true)
if b then
if a._data["in_team"]then
a._proxy:operateUserDown(a._data["uid"],a._index)
else
a._proxy:operateUserUp(a._data["uid"],a._index)
end
end
end
function createEventTable(a)
local b={}
b["Button_change"]=function()a:changeHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legionCross/team/LegionCrossTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossTeamProxy=_RM"legionCross.team.LegionCrossTeamProxy"
LegionCrossTeamCell=_RM"legionCross.team.LegionCrossTeamCell"
LegionCrossProxy=_RM"legionCross.LegionCrossProxy"
_proxy=nil
_is_operate=nil
_data=nil
function dispose(a)
a:removeNoter()
if a._list_up_adapter then
a._list_up_adapter:dispose()
end
a._list_up_adapter=nil
if a._list_down_adapter then
a._list_down_adapter:dispose()
end
a._list_down_adapter=nil
a:removeCdTimer()
a:removeSaveTimer()
super.dispose(a)
end
_B(_M,"removeCdTimer",2562)
function removeSaveTimer(a)
if a._save_timer then
g.timerManager:removeTimer(a._save_timer)
end
a._save_timer=nil
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,a.receiveUpdateList,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_STREAK_UPDATE,a.updateStreak,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_INSPIRE_UPDATE,a.updateInspire,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_STATUS_CHANGE,a.updateRed,a)
end
function ctor(a,b,...)
super.ctor(a)
a._cross_proxy=LegionCrossProxy:ins()
a._proxy=LegionCrossTeamProxy:ins()
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:initLayout()
a:initCdTimer()
a:initSaveTimer()
a:updateLayout()
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_crossClanBattle_message")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
g.util.addLabelStroke(a._panel:getUIByName("Label_title_up"))
local b=a._panel:getUIByName("ListView_list_up")
a._list_up_adapter=ListViewWithBaseCellAdapter:new()
a._list_up_adapter:regUI(b,LegionCrossTeamCell,65)
local c=a._panel:getUIByName("ListView_list_down")
a._list_down_adapter=ListViewWithBaseCellAdapter:new()
a._list_down_adapter:regUI(c,LegionCrossTeamCell,65)
a._lb_my_order=a._panel:getUIByName("Label_my_number")
a._lb_player_num=a._panel:getUIByName("Label_played_number")
a._lb_time=a._panel:getUIByName("Label_cd")
a._lb_save_time=a._panel:getUIByName("Label_save_cd")
g.util.addLabelStroke(a._lb_time)
g.util.addLabelStroke(a._lb_save_time)
a._lb_streak_num=a._panel:getUIByName("Label_add_win_times")
a._lb_inspire_num=a._panel:getUIByName("Label_inspire_times")
g.util.addLabelStroke(a._lb_streak_num)
g.util.addLabelStroke(a._lb_inspire_num)
a._btn_streak=a._panel:getUIByName("Button_add_win")
a._btn_inspire=a._panel:getUIByName("Button_inspire")
a._panel:getUIByName("Button_save"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._panel:getUIByName("Button_update"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._config=g.databaseManager.crossClanBattleConfigReader:getConfig()
a._img_streak_red=a._panel:getUIByName("Image_add_win_red")
a._img_inspire_red=a._panel:getUIByName("Image_inspire_red")
end
function updateLayout(a)
local b=a._proxy:getUpTeamData()or{}
a._list_up_adapter:resetData(b)
local c=a._proxy:getDownTeamData()or{}
a._list_down_adapter:resetData(c)
local d=a._proxy:getMyOrder()
local e=lang("translate_938")
if d and d>0 then
e=d
end
a._lb_my_order:setText(e)
local f=string.format("%s/%s",#b,a._config["played_number"][2])
a._lb_player_num:setText(f)
a:updateStreak()
a:updateInspire()
end
function updateRed(a)
local b=g.mainData.legionCrossData:checkCanShowInspireRed(round)
a._img_inspire_red:setVisible(b)
local c=g.mainData.legionCrossData:checkCanShowStreakRed(round)
a._img_streak_red:setVisible(c)
end
function updateStreak(a)
local b=a._cross_proxy:getRound()
local c=a._cross_proxy:getStatus()
local d=0
if c>=g.legionConst.REWARDEND then
d=b
else
d=b-1
end
local e=a._cross_proxy:getHaveBuyStreakNum(d)
local f=#(a._config["continue_win_cost"]or{})
a._lb_streak_num:setText(e.."/"..f)
local h=g.mainData.legionCrossData:checkCanShowStreakRed(b)
a._img_streak_red:setVisible(h)
end
function updateInspire(a)
local b=a._cross_proxy:getRound()
local c=a._cross_proxy:getStatus()
local d=0
if c>=g.legionConst.REWARDEND then
d=b
else
d=b-1
end
local e=a._cross_proxy:getInspireTimesByRound(d)
local f=a._config["inspire_times"]
a._lb_inspire_num:setText(e.."/"..f)
local h=g.mainData.legionCrossData:checkCanShowInspireRed(b)
a._img_inspire_red:setVisible(h)
end
function receiveUpdateList(a,b)
local c=b["data"]or{}
local d=c["up"]
if d then
if d["reset"]then
local e=a._proxy:getUpTeamData()or{}
a._list_up_adapter:resetData(e)
elseif d["remove_index"]then
local f=d["remove_index"]
a._list_up_adapter:removeDataAt(f)
end
end
local g=c["down"]
if g then
if g["reset"]then
local h=a._proxy:getDownTeamData()or{}
a._list_down_adapter:resetData(h)
elseif g["remove_index"]then
local i=g["remove_index"]
a._list_down_adapter:removeDataAt(i)
end
end
a._is_operate=true
local j=c["update"]
if j then
local k=a._proxy:getUpTeamData()or{}
a._list_up_adapter:resetData(k)
local l=a._proxy:getDownTeamData()or{}
a._list_down_adapter:resetData(l)
a._is_operate=false
end
local m=a._proxy:getMyOrder()
local n=lang("translate_938")
if m and m>0 then
n=m
end
a._lb_my_order:setText(n)
local o=string.format("%s/%s",#a._proxy:getUpTeamData(),a._config["played_number"][2])
a._lb_player_num:setText(o)
end
function initCdTimer(a)
local b,c=a._cross_proxy:checkCanUpdatePower()
if c and c>0 then
a._left_cd_time=c
local d=function()
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)
a._lb_time:setText(b)
end
local e=function()
a._lb_time:setText(" ")
a:removeCdTimer()
end
a._cd_timer=g.timerManager:addTimer(1,d,e,a._left_cd_time)
local f=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)
a._lb_time:setText(f)
else
a:removeCdTimer()
a._lb_time:setText(" ")
end
end
function initSaveTimer(a)
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
local c=a._proxy:getLstSaveTime()
local d=g.timeManager:getServerTime()
local e=b["save_cd"]
local f=c+e-d
if f>0 then
a._left_save_time=f
local h=function()
a._left_save_time=a._left_save_time-1
local b=g.timeUtil:getDayTimeStringBySecond(a._left_save_time,true)
a._lb_save_time:setText(b)
end
local i=function()
a:removeSaveTimer()
a._lb_save_time:setText(" ")
end
a._save_timer=g.timerManager:addTimer(1,h,i,a._left_save_time)
local j=g.timeUtil:getDayTimeStringBySecond(a._left_save_time,true)
a._lb_save_time:setText(j)
else
a:removeSaveTimer()
a._lb_save_time:setText(" ")
end
end
function updatePowerHandler(a)
local b,c=a._cross_proxy:checkCanUpdatePower(true)
if b then
a._cross_proxy:sendUpdateFightInfo(function()
a._proxy:handlerUpdatePower()
a:initCdTimer()
end)
end
end
function inspireHandler(a)g.moduleManager.open(g.panelNameConst.legionCrossInspirePanel)end
function streakHandler(a)
local b=a._cross_proxy:getRound()
local c=a._cross_proxy:getCanBuyStreakTimes(b)
if c<=0 then
g.alertSuspend:showAlert(lang("translate_1189"))
else
g.moduleManager.open(g.panelNameConst.legionCrossStreakPanel)
end
end
function saveListHandler(a)
a._proxy:sendSaveTeamList(function()
a:initSaveTimer()
end)
a._is_operate=false
end
function backHandler(a)
local b=false
local c=a._proxy:checkCanChangeTeam()
if c then
if a._is_operate then
if a._proxy:checkTeamIsChange()then
b=true
end
end
end
if b then
local d=function()a._proxy:sendSaveTeamList(function()
a:close()
end)end
local e=function()a:close()end
local f={
cancelCb=e,
sureCb=d,
tip1=lang("translate_1486"),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)
else
a:close()
end
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:backHandler()end
b["Button_update"]=function()a:updatePowerHandler()end
b["Button_inspire"]=function()a:inspireHandler()end
b["Button_save"]=function()a:saveListHandler()end
b["Button_add_win"]=function()a:streakHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_update"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_inspire"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_save"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_win"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.legionCrossTeamPanel end end)
_R("game/modules/legionCross/team/LegionCrossTeamProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
_member_count=nil
_up_team_data=nil
_down_team_data=nil
_orginal_up_info=nil
_orginal_up_num=nil
_lst_save_time=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSCLANBATTLE_BATTLETEAM end
_B(_M,"_moduleRequestArgs",2,"essentialData",683)
function parseData(a,b)a._lst_save_time=b["save_time"]or 0 a:initTeamData(b)end
function initTeamData(a,b)
a._lock_data=b["lock"]or{}
table.sort(a._lock_data,a.sortTeamFunc)
a._unlock_data=b["unlock"]or{}
table.sort(a._unlock_data,a.sortTeamFunc)
a._down_team_data=b["other"]or{}
table.sort(a._down_team_data,a.sortTeamFunc)
a:initSortList()
a._member_count=#a._lock_data+#a._unlock_data+#a._down_team_data
a:initOrginalData()
end
function initOrginalData(a)
a._orginal_up_info={}
for b=1,#a._unlock_data do
local c=a._unlock_data[b]
a._orginal_up_info[c["uid"]]=c
end
a._orginal_up_num=#a._unlock_data
end
function initSortList(a)
a._sort_list={}
for b,c in pairs(a._unlock_data)do
c["in_team"]=true
table.insert(a._sort_list,c)
end
for d,e in pairs(a._lock_data)do
e["in_team"]=true
table.insert(a._sort_list,e)
end
table.sort(a._sort_list,a.sortTeamFunc)
end
function getLstSaveTime(a)return a._lst_save_time or 0 end
function setLstSaveTime(a,b)a._lst_save_time=b end
function getMemberCount(a)return a._member_count end
function getLockedNumber(a)
local b=g.databaseManager.crossClanBattleConfigReader:getConfig()
return b["can_not_change"]
end
function sortTeamFunc(a,b)
if a["fight_force"]==b["fight_force"]then
return a["uid"]>b["uid"]
else
return a["fight_force"]>b["fight_force"]
end
end
_B(_M,"getRound",908)
function getMyOrder(a)
local b=0
local c=g.mainData.userdata.uid
local d,e=a:getUserInfoByUid(c,a._sort_list)
if d and e then
b=#a._sort_list-e+1
end
return b
end
function checkCanChangeTeam(a,b)
local c=a:getRound()
if c==g.legionConst.CROSS_STATUS_2 then
local d=g.mainData.legionCrossData:getRegisterTime()
if not d or d<=0 then
if b then
g.alertSuspend:showAlert(lang("translate_1487"))
end
return
end
local e=g.mainData.legionData:getGuildMemberType()
if e~=g.legionConst.LEADER and e~=g.legionConst.VICE_LEADER then
if b then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
end
return
end
local f=g.mainData.legionCrossData.statusTimeMap[c+1]
local h=g.timeManager:getServerTime()
local i=g.databaseManager.crossClanBattleConfigReader:getConfig()
local j=i["change_limit"]
if f-h<=j then
if b then
g.alertSuspend:showAlert(string.format(lang("translate_1488"),j))
end
return
end
return true
else
if b then
g.alertSuspend:showAlert(lang("translate_1489"))
end
return
end
end
function checkIsInChangeTime(a)
local b=false
local c=a:getRound()
if c==g.legionConst.CROSS_STATUS_2 then
local d=g.mainData.legionCrossData:getRegisterTime()
if d and d>=0 then
b=true
end
if b then
local e=g.mainData.legionCrossData.statusTimeMap[c+1]
local f=g.timeManager:getServerTime()
local h=g.databaseManager.crossClanBattleConfigReader:getConfig()
local i=h["change_limit"]
if e-f>i then
b=true
else
b=false
end
end
end
return b
end
function getUpTeamData(a)
if a:checkIsInChangeTime()then
local b={}
for c=1,#a._lock_data do
local d=a._lock_data[c]
d["in_team"]=true
d["is_lock"]=true
b[c]=d
end
for e=1,#a._unlock_data do
local f=a._unlock_data[e]
f["in_team"]=true
b[#b+1]=f
end
return b
else
return a._sort_list
end
end
function getDownTeamData(a)return a._down_team_data or{}end
function getUserInfoByUid(a,b,c)
if b and c then
for d,e in pairs(c)do
if e["uid"]==b then
return e,d
end
end
end
end
function operateUserUp(a,b,c)
if a:checkCanChangeTeam(true)then
local d=nil
local e=nil
local f=a._down_team_data[c]
if f and f["uid"]==b then
d=f
e=c
else
d,e=a:getUserInfoByUid(b,a._down_team_data)
end
if d and e then
table.remove(a._down_team_data,e)
d["in_team"]=true
table.insert(a._unlock_data,d)
table.sort(a._unlock_data,a.sortTeamFunc)
table.insert(a._sort_list,d)
table.sort(a._sort_list,a.sortTeamFunc)
local h={reset=true}
local i={remove_index=e}
sendNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,{up=h,down=i})
end
end
end
function operateUserDown(a,b,c)
if a:checkCanChangeTeam(true)then
local d=nil
local e=nil
local f=#a._lock_data
c=c-f
local h=a._unlock_data[c]
if h and h["uid"]==b then
d=h
e=c
else
d,e=a:getUserInfoByUid(b,a._unlock_data)
end
if d and e then
table.remove(a._unlock_data,e)
d["in_team"]=false
table.insert(a._down_team_data,d)
table.sort(a._down_team_data,a.sortTeamFunc)
local i,j=a:getUserInfoByUid(b,a._sort_list)
if i and j then
table.remove(a._sort_list,j)
end
local k={remove_index=e+f}
local l={reset=true}
sendNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,{up=k,down=l})
end
end
end
function checkTeamIsChange(a)
local b=false
local c=#a._unlock_data
b=(c~=a._orginal_up_num)
if not b then
for d,e in pairs(a._unlock_data)do
if not a._orginal_up_info[e["uid"]]then
b=true
break
end
end
end
return b
end
function handerNewUnlockData(a,b)
local c={}
local d={}
for e,f in pairs(b)do
e=tonumber(e)
local g=a:getUserInfoByUid(f,a._unlock_data)
if g then
c[e]=g
else
g=a:getUserInfoByUid(f,a._down_team_data)
g["in_team"]=true
c[e]=g
end
d[f]=true
end
local h={}
for i,j in pairs(a._unlock_data)do
local k=j["uid"]
if not d[k]then
j["in_team"]=false
table.insert(h,j)
end
end
for l,m in pairs(a._down_team_data)do
local n=m["uid"]
if not d[n]then
table.insert(h,m)
end
end
table.sort(h,a.sortTeamFunc)
a._down_team_data=h
table.sort(c,a.sortTeamFunc)
a._unlock_data=c
a:initSortList()
a:initOrginalData()
end
function sendSaveTeamList(a,b)
if a:checkCanChangeTeam(true)then
local c=g.databaseManager.crossClanBattleConfigReader:getConfig()
local d=#a._lock_data+#a._unlock_data
if d<c["played_number"][1]or d>c["played_number"][2]then
g.alertSuspend:showAlert(string.format(lang("translate_1490"),c["played_number"][1],c["played_number"][2]))
return
end
local e=a:getLstSaveTime()
local f=g.timeManager:getServerTime()
local h=c["save_cd"]
if h+e-f>0 then
g.alertSuspend:showAlert(lang("translate_1491"))
return
end
local i={}
for j=1,#a._unlock_data do
local k=a._unlock_data[j]
table.insert(i,k["uid"])
end
g.network:sendMsg(g.netConst.CS_CROSSCLANBATTLE_SAVE_BATTLETEAM,
function(c,d)
local e=c.save_time
a:setLstSaveTime(e)
if c.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_1492"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
a:initOrginalData()
elseif c.ret=="in_cd"then
a:handerNewUnlockData(c.unlock_combatants)
local f=true
sendNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,{update=f})
end
if b then
b()
end
end,{i})
end
end
function handlerUpdatePower(a)
local b=g.mainData.userdata.uid
local c=a:getMyOrder()
if c>0 then
local d,e
local f=false
local h=#a._sort_list-c+1
if h<=#a._lock_data then
d,e=a:getUserInfoByUid(b,a._lock_data)
f=true
else
d,e=a:getUserInfoByUid(b,a._unlock_data)
end
if d and e then
local i=d["fight_force"]
if i==g.mainData.userdata.fc then
return
else
d["fight_force"]=g.mainData.userdata.fc
end
if f then
table.sort(a._lock_data,a.sortTeamFunc)
else
table.sort(a._unlock_data,a.sortTeamFunc)
end
end
local j,k=a:getUserInfoByUid(b,a._sort_list)
if j and k then
j["fight_force"]=g.mainData.userdata.fc
table.sort(a._sort_list,a.sortTeamFunc)
end
local l={reset=true}
sendNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,{up=l})
else
local m,n=a:getUserInfoByUid(b,a._down_team_data)
if m and n then
local o=m["fight_force"]
if o==g.mainData.userdata.fc then
return
else
m["fight_force"]=g.mainData.userdata.fc
end
table.sort(a._down_team_data,a.sortTeamFunc)
local p={reset=true}
sendNotification(g.noteConst.NOTE_LEGION_CROSS_TEAM_UPDATE,{down=p})
end
end
end end)
