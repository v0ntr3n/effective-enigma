local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/babelTower/BabelTowerMainPanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"BabelTowerRankCell=_RM"babelTower.BabelTowerRankCell"BabelTowerMainProxy=_RM"babelTower.BabelTowerMainProxy"BabelTowerRankProxy=_RM"babelTower.rank.BabelTowerRankProxy"BabelTowerProxy=_RM"babelTower.BabelTowerProxy"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"BG_EFFECT="common/tongtiantaTX_kaimen"
function ctor(a,b,...)super.ctor(a,b,...)a.proxy=BabelTowerMainProxy:ins()a.proxy:checkDataAvialable(function(...)if a.proxy:isOpen()then a._rank_proxy=BabelTowerRankProxy:ins()a._rank_proxy:setType(1)a._rank_proxy:sendGetListInfo(1,function()local b=BabelTowerProxy:new()b:checkDataAvialable(function(...)a:dataReady()end)end)else a:dataReady()end end)end
function loadEffect(a)g.assetManager:loadRes(BG_EFFECT)end
function unloadEffect(a)g.assetManager:removeRes(BG_EFFECT)end
function dataReady(a)a:_addNoter()a:loadEffect()a:initLayout()a:_initRefreshTime()a:initListView()a:initData()a:panelReady()end
function _addNoter(a)regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RANK,a._note_update_rank,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT,a.update_red_point,a)end
function _removeNoter(a)if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RANK,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RANK,a)end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_babelTower_main_out"a.listview=a.panel:getUIByName"ListView_rank"a.panel_spine=a.panel:getUIByName"Panel_spine"a.panel_rank=a.panel:getUIByName"Panel_rank"a.panel_all=a.panel:getUIByName"Panel_all"a.lb_score=a.panel:getUIByName"Label_score"a.lb_not_open=a.panel:getUIByName"Label_8"a.bt_rank=a.panel:getUIByName"Button_rank"a.bt_score=a.panel:getUIByName"Button_formation"a.bt_bag=a.panel:getUIByName"Button_bag"a.bt_start=a.panel:getUIByName"Button_in"a.lb_challengeNum=a.panel:getUIByName"Label_challengeNum"a.panel_effect=a.panel:getUIByName"Panel_effect"a.img_red=a.panel:getUIByName"Image_reward_red"a.img_time=a.panel:getUIByName"Image_time"a.lb_time=a.panel:getUIByName"Label_time"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._spine=g.spineSpriteManager:getLihuiSprite(1216)a._spine:setScale(.8)a.panel_spine:addChild(a._spine)a:_initResources()end
_B(_M,"_initResources",4147)
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,BabelTowerRankCell,120,5,1,500,0)end
function _note_update_rank(a)if a.proxy:isOpen()then if a.proxy.showRank then a.panel_rank:setVisible(true)a._listViewAdapter:resetData(a._rank_proxy:getDatatListByType(1))end end end
_B(_M,"update_red_point",1656)
function initData(a)if a.proxy:isOpen()then a.lb_not_open:setVisible(false)a.bt_rank:setVisible(true)a.bt_score:setVisible(true)a.bt_bag:setVisible(true)a.bt_start:setVisible(true)if not a.proxy.showRank then a.panel_rank:setVisible(false)else a.panel_rank:setVisible(true)a._listViewAdapter:resetData(a._rank_proxy:getDatatListByType(1))end a.panel_all:setVisible(true)a.lb_score:setText(a.proxy:getAllScore())a.lb_challengeNum:setText(a.proxy:getCanAttackTimes())a:update_red_point()else a.lb_not_open:setVisible(true)a.panel_rank:setVisible(false)a.panel_all:setVisible(false)a.bt_rank:setVisible(false)a.bt_score:setVisible(false)a.bt_bag:setVisible(false)a.bt_start:setVisible(false)end end
function createTabEvent(a)local b={}b.Button_back=function()a:close()end b.Button_in=function()a:start()end b.Button_rank=function()g.moduleManager.open(g.panelNameConst.babelTowerRankPanel)end b.Button_formation=function()g.moduleManager.open(g.panelNameConst.babelTowerScorePanel)end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,47)end b.Button_bag=function()g.moduleManager.open(g.panelNameConst.babelTowerBag,{canUse=false})end b.Button_plus=function()a:challenge_buy()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_in=50 b.Button_rank=2 b.Button_formation=2 b.Button_explain=2 b.Button_bag=2 b.Button_plus=58 return b end
function _initRefreshTime(a)if not a.proxy:isOpen()then a.img_time:setVisible(false)return end if a._timeLblAdapter then return end a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a:getLessTime())end
_B(_M,"_lessTimerChangeFunc",1051)
function _lessTimerComplete(a)a.img_time:setVisible(false)g.mainData.babelTowerData.open=false a:initData()end
function getLessTime(a)return g.mainData.babelTowerData.end_time-g.timeManager:getServerTime()end
function start(a)if not a.proxy:isOpen()then g.alertSuspend:showAlert(lang"translate_1839")else if a.proxy:getCanAttackTimes()>0 then if a.proxy:checkIsMaxLayer()and a.proxy:isMaxLayerOver()then g.alertSuspend:showAlert(lang"translate_1840")else local b local c=function()if b then b:removeFromParentAndCleanup(true)b=nil end g.moduleManager.open(g.sceneNameConst.babelTowerScene,nil,true)end a.proxy.showRank=true c()end else g.alertSuspend:showAlert(lang"translate_1841")end end end
_B(_M,"challenge_buy",7318,"fixedTimeRefreshView",1400)
function backPanel(a)super.backPanel(a)a:initData()end
function dispose(a)a:_removeNoter()if a._rank_proxy then a._rank_proxy:clearData()a._rank_proxy=nil end a:unloadEffect()g.mainData.babelTowerData:checkRedPoint()g.mainData.babelTowerData:resetState()if a._spine then a._spine:dispose()a._spine=nil end if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end super.dispose(a)end
function getName(a)return g.panelNameConst.babelTowerMainPanel end end)
_R("game/modules/babelTower/BabelTowerMainProxy",function(...) module(...,_SM"babelTower.BabelTowerProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.userdata,g.mainData.babelTowerData}end end)
_R("game/modules/babelTower/BabelTowerProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)BabelTowerConst=_RC"BabelTowerConst"npc_layer_info=nil _ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)if a._skipBattleScene==nil then a._skipBattleScene=true end if a._autoClimbBabel==nil then a._autoClimbBabel=false end a._autoBusy=false a._autoBusySince=0 end
_B(_M,"essentialData",2457,"getPassTag",667,"getCurrentLayer",666)
function getNpcData(a)return g.mainData.babelTowerData.layer_npc_data end
function getNpcNum(a)return#a:getNpcData()end
function isOpen(a)return g.mainData.babelTowerData:isOpen()end
_B(_M,"getAllScore",890,"getAllLayerNum",1586)
function checkIsMaxLayer(a)return a:getCurrentLayer()>=a:getAllLayerNum()and g.mainData.babelTowerData.pass_tag==1 end
function isMaxLayerOver(a)return g.mainData.babelTowerData.is_over==1 end
function getCanAttackTimes(a)return g.mainData.babelTowerData:getCanAttackTimes()end
function getLeftBuyTimes(a)local b=g.databaseManager.vipReader:getBabelTowerAttackTimes(g.mainData.userdata.vip)local c=a:getHaveBuyTimes()return b-c end
function getHaveBuyTimes(a)return g.mainData.babelTowerData.buy_attack_num end
function getCostBuyTimes(a,b)local c=g.databaseManager.currentConfigReader:getBabelTowerNumCost()for d,e in ipairs(c)do if b<=e[1]then return e[2]end end end
function getBuffData(a)local b={}local c=g.mainData.babelTowerData.buff_map for d,e in pairs(c.attr or{})do table.insert(b,e)end for f,h in pairs(c.gift or{})do for i,j in pairs(h)do for k,l in pairs(j)do table.insert(b,l)end end end return b end
function getMyBuffData(a)local b=a:getBuffData()local c={}for d,e in ipairs(b)do if e.dbItem.target==1 then table.insert(c,e)end end return c end
function getEnemyBuffData(a)local b=a:getBuffData()local c={}for d,e in ipairs(b)do if e.dbItem.target==2 then table.insert(c,e)end end return c end
function getEnemyBuffNames(a)local b=a:getEnemyBuffData()local c=""if#b>0 then for d,e in ipairs(b)do c=c.."  "..e.dbItem.name end else c=lang"translate_1849"end return c end
function specialEvent(a,b,c)if not g.mainData.babelTowerData:checkInAct()then g.alertSuspend:showAlert(lang"solo_not_begin")return end g.network:sendMsg("babeltower.specialEvent",function(d,e)a:OnSpecialEvent(d,e,b,c)end,{a:getCurrentLayer(),b.index})end
function OnSpecialEvent(a,b,c,d,e)if type(b)=="table"and b.result=="success"then if d.type_id==BabelTowerConst.TYPE_NPC5 then local f=g.util:parseDropsToTable(b.reward)g.rewardManager:addRewardsByFixTb(f,false)if a._skipBattleScene~=false or a._autoClimbBabel then if f and#f>0 and g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(f)end)end else g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=f,isBabelTowerItem=true})end elseif d.type_id==BabelTowerConst.TYPE_NPC7 or d.type_id==BabelTowerConst.TYPE_NPC8 or d.type_id==BabelTowerConst.TYPE_NPC9 then g.mainData.babelTowerData:updateBuff(d.addBuffInfo)AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(string.format(lang"translate_1842",d.addBuffInfo.dbItem.name))end local h=d.type_dbItem.pass local i=(h and h==1)and true or false if i then g.mainData.babelTowerData.pass_tag=1 else a:clearIndex()end d:setPass(true)sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)elseif type(b)=="table"and b.result=="fail"then g.mainData.babelTowerData:addAttackTimes(1)g.mainData.babelTowerData:clearAllBuff()a:clearIndex()sendNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_END)sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)end a:_unlockAutoBusy()if e then e()end end
function attack(a,b)if not g.mainData.babelTowerData:checkInAct()then g.alertSuspend:showAlert(lang"solo_not_begin")return end g.network:sendMsg("babeltower.attack",function(c,d)a:onAttack(c,d,b)end,{a:getCurrentLayer(),b.index})end
function onAttack(a,b,c,d)if a._skipBattleScene~=false then if type(b)=="table"and b.result=="success"then d.is_pass=true if d.setPass then d:setPass(true)end g.mainData.babelTowerData.pass_tag=1 g.mainData.babelTowerData:updateBuffNum()local e=g.util:parseDropsToTable(b.reward)if e and#e>0 then g.rewardManager:addRewardsByFixTb(e,false)if g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(e)end)end end g.timerManager:addTimer(.01,nil,function()a:_unlockAutoBusy()sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF)sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)end,1)else g.mainData.babelTowerData:addAttackTimes(1)g.mainData.babelTowerData:clearAllBuff()a:clearIndex()a:_unlockAutoBusy()a:setAutoClimb(false)g.timerManager:addTimer(.01,nil,function()g.alertSuspend:showAlert"Khiêu chiến Thông Thiên Tháp thất bại"sendNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_END)sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF)sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)end,1)end return end a:_unlockAutoBusy()g.battleManager:creatFight(g.fightConst.COPY_BABEL_TOWER,{ret=b,npc=d})if b.result=="success"then d.is_pass=true g.mainData.babelTowerData.pass_tag=1 g.mainData.babelTowerData:updateBuffNum()elseif b.result=="fail"then g.mainData.babelTowerData:addAttackTimes(1)g.mainData.babelTowerData:clearAllBuff()a:clearIndex()end end
function answer(a,b,c,d)if not g.mainData.babelTowerData:checkInAct()then g.alertSuspend:showAlert(lang"solo_not_begin")return end g.network:sendMsg("babeltower.answer",function(c,e)a:onAnswer(c,e,b,d)end,{a:getCurrentLayer(),b.index,c})end
function onAnswer(a,b,c,d,e)if b.result=="success"then d.is_pass=true g.mainData.babelTowerData.pass_tag=1 sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)elseif b.result=="fail"then g.mainData.babelTowerData:addAttackTimes(1)g.mainData.babelTowerData:clearAllBuff()a:clearIndex()end if e then e(b.result=="success",b.reward)end end
function setIndex(a,b,c)if not g.mainData.babelTowerData:checkInAct()then g.alertSuspend:showAlert(lang"solo_not_begin")return end g.network:sendMsg("babeltower.setIdx",function(d,e)a:onSetIndex(d,e,b,c)end,{a:getCurrentLayer(),b.index})end
function onSetIndex(a,b,c,d,e)g.mainData.babelTowerData.idx=d.index sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)if e then e()end end
function clearIndex(a)g.mainData.babelTowerData.idx=0 end
function getSelectNpcIndex(a)return g.mainData.babelTowerData.idx end
function getSelectNpc(a)local b=a:getSelectNpcIndex()local c=g.mainData.babelTowerData.layer_npc_data for d,e in ipairs(c)do if e.index==b then return e end end end
function sendBuyAttackTimes(a,b,c,d)if not g.mainData.babelTowerData:checkInAct()then g.alertSuspend:showAlert(lang"solo_not_begin")return end if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then return end g.network:sendMsg("babeltower.buyAtkNum",function(e,f)a:onSendBuyAttackTimes(e,f,b,c,d)end,{b})end
function onSendBuyAttackTimes(a,b,c,d,e,f)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.babelTowerData:addBuyAttackNum(d)if f then f()end end end
function passLayer(a,b)if not g.mainData.babelTowerData:checkInAct()then g.alertSuspend:showAlert(lang"solo_not_begin")return end g.network:sendMsg("babeltower.passFloor",function(c,d)a:onPassLayer(c,d,b)end,{a:getCurrentLayer()})end
function onPassLayer(a,b,c,d)if next(b)then g.mainData.babelTowerData:updateNpcData(b)a:clearIndex()g.mainData.babelTowerData.pass_tag=0 if d then d()end else g.mainData.babelTowerData.is_over=1 g.mainData.babelTowerData:updateNpcData(b)g.moduleManager.open(g.panelNameConst.babelTowerEnd)end end
function isHasSweepCruLayer(a)local b=a:getCurrentLayer()local c=g.mainData.babelTowerData:getSweepFloor()if b==c and a:getPassTag()==1 and g.mainData.babelTowerData.isSweep==1 then return true end return false end
function _sortReward(a,b)table.sort(b,function(a,b)local c=g.databaseManager.babelTowerItemReader:getRowById(a[2])local d=g.databaseManager.babelTowerItemReader:getRowById(b[2])if c.quality>d.quality then return true end if c.quality<d.quality then return false end return c.sort>d.sort end)return b end
function csSweep(a,b)local c=string.format(lang"translate_2360",g.mainData.babelTowerData:getSweepFloor())local d=function()g.network:sendMsg(g.netConst.CS_BABELTOWER_SWEEP,function(c,d)local e={}e.rewards=g.util:parseDropsToTable{babel_tower=c.babel_tower}or{}e.rewards=a:_sortReward(e.rewards)if c.copper then table.insert(e.rewards,{g.priceTypeConst.COPPER,0,tonumber(c.copper)})end e.score=c.score e.sureCB=function()a:csGetInfo(b)end g.moduleManager.open(g.panelNameConst.sweepGetRewardPanel,e,true)end,{})end g.alertManager:showRichTextAlert(c,d,lang"ui_524")end
function csGetInfo(a,b)g.network:sendMsg(g.netConst.CS_BABELTOWER_GETINFO,function(a,c)g.mainData.babelTowerData:parseData(a)if b then b()end end,{})end
local function k()if not g or not g.timerManager or g.timerManager._fastRepeatingTimerShimmed then return end g.timerManager._fastRepeatingTimerShimmed=true local a=g.timerManager.addTimer g.timerManager.addTimer=function(b,c,d,e,f,g,h,i)if(f==nil or f==0)and d==nil and e~=nil then d=e if g==nil then g=h end end return a(b,c,d,e,f,g,h,i)end end
_B(_M,"_getNowSec",2424,"_lockAutoBusy",1386,"_unlockAutoBusy",777,"_checkAutoBusyWatchdog",4620)
function setSkipBattleScene(a,b)a._skipBattleScene=(b~=false)end
_B(_M,"getSkipBattleScene",1895)
function setAutoClimb(a,b)k()a._autoClimbBabel=(b==true)a:_unlockAutoBusy()if a._autoClimbTimerId then g.timerManager:removeTimer(a._autoClimbTimerId)a._autoClimbTimerId=nil end if a._autoClimbBabel then a:setSkipBattleScene(true)a._autoClimbTimerId=g.timerManager:addTimer(.12,nil,a._onAutoClimbTick,0,nil,a)a:_onAutoClimbTick()end end
function getAutoClimb(a)return a._autoClimbBabel==true end
function _onAutoClimbTick(a)if not a._autoClimbBabel then if a._autoClimbTimerId then g.timerManager:removeTimer(a._autoClimbTimerId)a._autoClimbTimerId=nil end a:_unlockAutoBusy()return end a:_checkAutoBusyWatchdog()if a._autoBusy then return end pcall(function()a:stepAutoClimb()end)end
function autoClaimFloorAndScoreBoxes(a)pcall(function()local a=require"game.modules.babelTower.main.score.BabelTowerScoreProxy":ins()local b={1,2}local function c(d)if d>#b then return end local e=b[d]if not a:checkCanGainAllByType(e)then c(d+1)return end local f=false local h=g.timerManager and g.timerManager:addTimer(2.5,function()if f then return end f=true c(d+1)end,nil,1)g.network:sendMsg("babeltower.autoReceiveReward",function(a)if h and g.timerManager then pcall(function()g.timerManager:removeTimer(h)end)end if f then return end f=true if type(a)=="table"and a.receive then local b=(e==1)and g.mainData.babelTowerData.layer_reward_map or g.mainData.babelTowerData.score_map local i={}for j,k in pairs(a.receive)do local l=b[tonumber(k)]if l then l:setState(true)local m=(e==1)and l.reward or l:getReward()for n,o in ipairs(m or{})do table.insert(i,o)end end end if#i>0 then g.rewardManager:addRewardsByFixTb(i,false)if g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(g.util:mergeRewards(i))end)end end sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT)end c(d+1)end,{e},true)end c(1)end)end
function _chooseBestNpcForAuto(a)local b=a:getSelectNpcIndex()if b and b>0 then local c=a:getSelectNpc()if c and not c.is_pass then return c end end local d=a:getNpcData()or{}local e={[BabelTowerConst.TYPE_NPC5]=1,[BabelTowerConst.TYPE_NPC7]=2,[BabelTowerConst.TYPE_NPC8]=3,[BabelTowerConst.TYPE_NPC9]=4,[BabelTowerConst.TYPE_NPC2]=5,[BabelTowerConst.TYPE_NPC1]=6,[BabelTowerConst.TYPE_NPC10]=7,[BabelTowerConst.TYPE_NPC4]=8}local f local g=999 for h,i in ipairs(d)do if i and not i.is_pass and i.type_id~=BabelTowerConst.TYPE_NPC3 and i.type_id~=BabelTowerConst.TYPE_NPC6 then local j=e[i.type_id]or 50 if j<g then g=j f=i end end end return f end
function _executeNpcDirect(a,b)if not b then a:_unlockAutoBusy()return end a:_lockAutoBusy()local function c()a:_lockAutoBusy()local c=b.type_id if c==BabelTowerConst.TYPE_NPC5 or c==BabelTowerConst.TYPE_NPC7 or c==BabelTowerConst.TYPE_NPC8 or c==BabelTowerConst.TYPE_NPC9 or c==BabelTowerConst.TYPE_NPC6 then a:specialEvent(b,function()a:_unlockAutoBusy()end)elseif c==BabelTowerConst.TYPE_NPC1 or c==BabelTowerConst.TYPE_NPC2 or c==BabelTowerConst.TYPE_NPC10 then a:attack(b)elseif c==BabelTowerConst.TYPE_NPC4 then local d=(b.answer and tonumber(b.answer.right))or 1 a:answer(b,d,function(b,c)if b and c then local d=g.util:parseDropsToTable(c)if d and#d>0 then g.rewardManager:addRewardsByFixTb(d,false)if g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(d)end)end end end a:_unlockAutoBusy()sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)end)else a:_unlockAutoBusy()end end if a:getSelectNpcIndex()==0 then a:setIndex(b,c)else c()end end
function stepAutoClimb(a)if not a._autoClimbBabel then return end a:_checkAutoBusyWatchdog()if a._autoBusy then return end if not g.mainData.babelTowerData:checkInAct()then a:setAutoClimb(false)g.alertSuspend:showAlert(lang"solo_not_begin")sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)return end if a:isMaxLayerOver()or a:checkIsMaxLayer()then a:autoClaimFloorAndScoreBoxes()a:setAutoClimb(false)g.alertSuspend:showAlert"Đã vượt tầng cao nhất Thông Thiên Tháp!"sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)return end if a:getCanAttackTimes()<=0 then a:setAutoClimb(false)g.alertSuspend:showAlert(lang"translate_1841")sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)return end a._skipBattleScene=true a:autoClaimFloorAndScoreBoxes()if a:getPassTag()==1 then a:_lockAutoBusy()a:passLayer(function()a:_unlockAutoBusy()sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)end)return end local b=a:_chooseBestNpcForAuto()if not b then a:setAutoClimb(false)sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)return end a:_executeNpcDirect(b)end end end,true)
_R("game/modules/babelTower/BabelTowerRankCell",function(...) module(...,_SM"babelTower.rank.BabelTowerRankUserCell",_PS)
function getContentPanel(a)return g.baseJsonUI:new("UI_babelTower_main_out_cell")end end)
_R("game/modules/babelTower/BabelTowerScene",function()return function(...) module(...,_SU"BaseScene",_PS)BabelTowerProxy=_RM"babelTower.BabelTowerProxy"BabelTowerConst=_RC"BabelTowerConst"BabelTowerNpcCell=_RM"babelTower.main.BabelTowerNpcCell"BabelTowerBuffStatusCell=_RM"babelTower.main.BabelTowerBuffStatusCell"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"BG_NEXT="common/tongtiantaTX_jiemain"NPC_EFFECT1="MagicEffect/xiaobingchuxianA_1"NPC_EFFECT2="MagicEffect/xiaobingchuxianA_2"talk_pos=nil
function dispose(a)if a._sceneAutoClimbTimerId then g.timerManager:removeTimer(a._sceneAutoClimbTimerId)a._sceneAutoClimbTimerId=nil end if a.proxy and a.proxy.setAutoClimb then a.proxy:setAutoClimb(false)end a:clearNpc()a:_removeNoter()a:unloadEffect()a.proxy=nil a.panel=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b,c)a.npc_tb={}a.talk_pos=0 a.proxy=BabelTowerProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
function _addNoter(a)regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE,a._note_update,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_SCORE,a._note_update_score,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_END,a._note_update_fail,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF,a._note_update_buff,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_CLOSE,a._note_close,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_ADD_BUFF,a._note_add_buff,a)regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT,a.update_red_point,a)g.mainData.babelTowerData:bindSetter("score",a._note_update_score,a)end
function _removeNoter(a)if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_ADD_BUFF,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_ADD_BUFF,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_SCORE,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_SCORE,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_END,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_END,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF,a)end if hasNotification(g.noteConst.NOTE_BABEL_TOWER_CLOSE,a)then removeNotification(g.noteConst.NOTE_BABEL_TOWER_CLOSE,a)end g.mainData.babelTowerData:unbindSetter("score",a)end
function loadEffect(a)g.assetManager:loadRes(BG_NEXT)g.assetManager:loadRes(NPC_EFFECT1)g.assetManager:loadRes(NPC_EFFECT2)end
function unloadEffect(a)g.assetManager:removeRes(BG_NEXT)g.assetManager:removeRes(NPC_EFFECT1)g.assetManager:removeRes(NPC_EFFECT2)end
function dataReady(a)a:_addNoter()a:loadEffect()a:_initLayout()a:_initTimer()a:_update()a:sceneReady()end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_babelTower_main"a:addWidget(a.panel)for b=1,6 do a["panel_npc"..b]=a.panel:getUIByName("Panel_npc_"..b)end a.lb_chapter_name=a.panel:getUIByName"Label_chapter_name"a.lb_score=a.panel:getUIByName"Label_score"a.lb_challengeNum=a.panel:getUIByName"Label_challengeNum"a.listview=a.panel:getUIByName"ListView_state"a.listview:setTouchMovedEnabled(false)a.bt_next=a.panel:getUIByName"Button_next"a.panel_effect=a.panel:getUIByName"Panel_effect"a.img_red=a.panel:getUIByName"Image_reward_red"a.Button_sweep=a.panel:getUIByName"Button_sweep"a:_freshSweepUIState()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())local c="tongtiantaTX_jiemain"g.uiEffectUtil:playArmature(c,c,ccp(0,0),1,a.panel_effect)a.panel_effect:setVisible(false)g.uiEffectUtil:playFloat(a.bt_next,ccp(0,-10),ccp(0,10),1)a:_initResources()a:_initFastMenuBar()end
_B(_M,"_initResources",4147)
function _freshSweepUIState(a)local b=a.proxy:getCurrentLayer()local c=g.mainData.babelTowerData:getSweepFloor()if b<c then a.Button_sweep:setVisible(true)else a.Button_sweep:setVisible(false)end end
function createTabEvent(a)local b={}b.Button_back=function()g.moduleManager.backScene()end b.Button_rank=function()g.moduleManager.open(g.panelNameConst.babelTowerRankPanel)end b.Button_next=function()a:next()end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,47)end b.Button_formation=function()g.moduleManager.open(g.panelNameConst.babelTowerScorePanel)end b.Button_bag=function()g.moduleManager.open(g.panelNameConst.babelTowerBag)end b.Button_plus=function()a:challenge_buy()end b.Panel_touch=function()g.moduleManager.open(g.panelNameConst.babelTowerBuffPanel)end b.Button_zhenfa=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_sweep=function()a:_sweepBtn()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_rank=2 b.Button_next=2 b.Button_explain=2 b.Button_formation=2 b.Button_bag=2 b.Button_plus=58 b.Panel_touch=2 b.Button_zhenfa=2 return b end
function _sweepBtn(a)a.proxy:csSweep(function()a:_freshSweepUIState()a:stopAllActions()a:_update()end)end
_B(_M,"challenge_buy",7318,"backScene",220)
function _note_update(a)a:_update_next()end
function _note_update_score(a)a.lb_score:setText(a.proxy:getAllScore())end
_B(_M,"_note_update_buff",185)
function _note_add_buff(a,b)local c=b and b.data if a.proxy and(a.proxy:getSkipBattleScene()or a.proxy:getAutoClimb())then if c and c.dbItem and c.dbItem.name then g.alertSuspend:showAlert(string.format(lang"translate_1842",c.dbItem.name))end return end g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{buff=c})end
_B(_M,"_note_close",531,"_note_update_fail",1400)
function _update(a)a.lb_chapter_name:setText(string.format(lang"qw_19",a.proxy:getCurrentLayer()))a.lb_score:setText(a.proxy:getAllScore())a.lb_challengeNum:setText(a.proxy:getCanAttackTimes())a:updateNextButton()a:updateListView()a:setNpc()a:update_red_point()a:_refreshFastMenuBar()end
_B(_M,"update_red_point",1656)
function _update_next(a)a:stopAllActions()a:_update()a.talk_pos=0 a:_initTimer()end
function clearNpc(a)if#a.npc_tb>0 then for b,c in ipairs(a.npc_tb)do c:dispose()c:removeFromParentAndCleanup(true)c=nil end end a.npc_tb={}end
function setNpc(a)a:clearNpc()if a.proxy:isHasSweepCruLayer()then local b=g.mainData.babelTowerData:getSweepNpcItem()if a:checkShowNpc(b)then local c=BabelTowerNpcCell:new()c:setCellInfo(b)a["panel_npc"..b.index]:addChild(c)table.insert(a.npc_tb,c)end return end local d=BabelTowerConst.NPC_POS_MAP[a.proxy:getNpcNum()]for e,f in ipairs(a.proxy:getNpcData())do local h=BabelTowerNpcCell:new()h:setCellInfo(f)if a:checkShowNpc(f)then a["panel_npc"..d[e]]:addChild(h)table.insert(a.npc_tb,h)end end a:npcAction()end
function checkShowNpc(a,b)if b.type_id==BabelTowerConst.TYPE_NPC3 then return true end if a.proxy:getPassTag()==0 then local c=a.proxy:getSelectNpcIndex()if c==0 and b.is_pass==false then return true else if c==b.index and b.is_pass==false then return true else return false end end else return false end end
function npcAction(a)if#a.npc_tb==0 then return end for b,c in ipairs(a.npc_tb)do c:setVisible(true)end if true then return end end
function _onTimer(a)if#a.npc_tb==0 then return end local b=a:getTalkNpc()local c=b and b.img_talk if not c or tolua.isnull(c)then return end c:setVisible(true)local d=function()if not tolua.isnull(c)then c:setVisible(false)end end g.util:performWithDelay(a,d,3)end
function updateNextButton(a)if a.proxy:getPassTag()==1 then a.bt_next:setVisible(true)a.panel_effect:setVisible(true)else a.bt_next:setVisible(false)a.panel_effect:setVisible(false)end end
function updateListView(a)a.listview:removeAllItems()local b=a.proxy:getMyBuffData()for c,d in ipairs(b)do local e=BabelTowerBuffStatusCell:new()e:setData(d)a.listview:pushBackCustomItem(e)end end
function next(a)local b=function()a:_update_next()end a.proxy:passLayer(b)end
_B(_M,"fixedTimeRefreshView",1400)
function getTalkNpc(a)if a.talk_pos>=#a.npc_tb then a.talk_pos=1 else a.talk_pos=a.talk_pos+1 end return a.npc_tb[a.talk_pos]end
function _initTimer(a)local b=g.databaseManager.currentConfigReader:getConfig().copy_interval local c c=function()a:_onTimer()g.util:performWithDelay(a,c,b)end g.util:performWithDelay(a,c,b)end
function getName(a)return g.sceneNameConst.babelTowerScene end
local function f()if not g or not g.timerManager or g.timerManager._fastRepeatingTimerShimmed then return end g.timerManager._fastRepeatingTimerShimmed=true local a=g.timerManager.addTimer g.timerManager.addTimer=function(b,c,d,e,f,g,h,i)if(f==nil or f==0)and d==nil and e~=nil then d=e if g==nil then g=h end end return a(b,c,d,e,f,g,h,i)end end
_B(_M,"_onSceneAutoClimbTick",4863)
function _initFastMenuBar(a)if not a.panel or not tolua.isnull(a._fastMenuNode)then return end f()if a._sceneAutoClimbTimerId then g.timerManager:removeTimer(a._sceneAutoClimbTimerId)a._sceneAutoClimbTimerId=nil end a._sceneAutoClimbTimerId=g.timerManager:addTimer(.12,nil,a._onSceneAutoClimbTick,0,nil,a)local b=Layout:create()b:setSize(CCSize(440,44))b:setAnchorPoint(ccp(.5,.5))b:setPosition(ccp(568,590))b:setTouchEnabled(false)a.panel:addChild(b,999)a._fastMenuNode=b local function c(a,c)local d=Layout:create()d:setBackGroundColorType(1)d:setBackGroundColor(ccc3(25,35,50))d:setBackGroundColorOpacity(210)d:setSize(CCSize(210,38))d:setAnchorPoint(ccp(0,0))d:setPosition(ccp(a,3))d:setTouchEnabled(true)local e=Label:create()e:setFontSize(18)e:setPosition(ccp(105,19))g.util.addLabelStroke(e,ccc3(0,0,0))d:addChild(e)d:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)c()end end)b:addChild(d)return d,e end a._btnAutoClimb,a._lblAutoClimb=c(0,function()local b=not a.proxy:getAutoClimb()if b then a.proxy:setSkipBattleScene(true)end a.proxy:setAutoClimb(b)a:_refreshFastMenuBar()end)a._btnSkipBattle,a._lblSkipBattle=c(220,function()local b=not a.proxy:getSkipBattleScene()a.proxy:setSkipBattleScene(b)if not b and a.proxy:getAutoClimb()then a.proxy:setAutoClimb(false)end a:_refreshFastMenuBar()end)a:_refreshFastMenuBar()end
_B(_M,"_refreshFastMenuBar",7476) end end,true)
_R("game/modules/babelTower/answer/BabelTowerAnswerPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerConst=_RC"BabelTowerConst"
babelTowerProxy=_RM("babelTower.BabelTowerProxy"):ins()
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
function ctor(a,b,c)
super.ctor(a,b)
a.data=c.npc_data
a.choose=nil
a:initPanel()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_babelTower_answer")
a:addWidget(a.panel)
a:setBlackBg()
a:loadRes()
a:initComp()
a:regNote()
a:resetUI()
a:setDataToUI()
end
function initComp(a)
a.answerComp={}
a.answerPnl=a.panel:getUIByName("Panel_answer")
a.spinePnl=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a.questionLab=a.panel:getUIByName("Label_question")
a.confirmBtn=a.panel:getUIByName("Button_confirm")
for b=1,4 do
local c={}
c.text=a.panel:getUIByName("Label_answer"..b)
c.chooseImg=a.panel:getUIByName("Image_answer"..b)
c.touch=a.panel:getUIByName("Panel_answer"..b)
local function d(c,d)
if d==TOUCH_EVENT_BEGAN then
elseif d==TOUCH_EVENT_ENDED then
a:touchAnswer(b)
end
end
c.touch:addTouchEventListener(d)
a.answerComp[b]=c
end
local e=a.panel:getUIByName("ListView_answer_reward")
e:setTouchEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(e,BabelTowerRewardItemCell,100,0,1,100,0)
a.bigSpine=g.spineSpriteManager:getLihuiSprite(a.data.npc_dbItem.spine_id)
a.bigSpine:setScale(a.data.npc_dbItem.spine_scale)
a.spinePnl:addChild(a.bigSpine)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function touchAnswer(a,b)
if a.choose then
a.answerComp[a.choose].chooseImg:loadTexture(string.format("%sbg/public_bg_datixuanze1.png",g.resPathConst.PublicSource))
end
a.answerComp[b].chooseImg:loadTexture(string.format("%sbg/public_bg_datixuanze2.png",g.resPathConst.PublicSource))
a.choose=b
AudioEngine.playEffectByID(65)
end
function setDataToUI(a)
local b=a.data
local c=b.answer
a.questionLab:setText(c.question)
for d=1,4 do
a.answerComp[d].text:setText(c["answer"..d])
end
a.rewardLVA:resetData(b.reward)
a.lb_type:setText(a.data.type_dbItem.des)
end
function resetUI(a)
for b=1,4 do
a.answerComp[b].chooseImg:loadTexture(string.format("%sbg/public_bg_datixuanze1.png",g.resPathConst.PublicSource))
a.answerComp[b].touch:setTouchEnabled(true)
end
a.choose=nil
end
_B(_M,"loadRes",2,"removeRes",2,"regNote",2,"removeNote",2)
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=
function()
local b=function(b,c)
if b then
local d=g.util:parseDropsToTable(c)
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=d,isBabelTowerItem=true})
a:close()
else
g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{npc_data=a.data})
a:close()
end
end
if a.choose then
babelTowerProxy:answer(a.data,a.choose,b)
else
g.alertSuspend:showAlert(lang("translate_1510"))
end
end
b["Button_back"]=
function()
a:close()
end
return b
end
function getName(a)return g.panelNameConst.babelTowerAnswerPanel end
function clear(a)
a.bigSpine:dispose()
a:removeNote()
a:removeRes()
super.clear(a)
end end)
_R("game/modules/babelTower/bag/BabelTowerBag",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerBagItemCell=_RM"babelTower.bag.BabelTowerBagItemCell"
BabelTowerBagProxy=_RM"babelTower.bag.BabelTowerBagProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)
super.ctor(a,b,c)
if c then
a.canUse=c.canUse
else
a.canUse=true
end
a.proxy=BabelTowerBagProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:_addNoter()
a:initLayout()
a:initListView()
a:initData()
a:panelReady()
end
_B(_M,"_addNoter",1426,"_removeNoter",840)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_bag")
a.listview=a.panel:getUIByName("ListView_show")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,133,5,2,459,8)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
function cellCreater(a,b,c)
local d=BabelTowerBagItemCell
local e="BabelTowerBagItemCell"
local f=a._listViewAdapter:getCellByCellTypeFromPool(e)
if f then return f end
f=d:new()
f:setCellType(e)
f:setUse(a.canUse)
return f
end
function initData(a)a._listViewAdapter:resetData(a.proxy:getBagData())end
_B(_M,"_update",149,"createTabEvent",2599,"createTabSound",1920)
function dispose(a)
a:_removeNoter()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.babelTowerBag end end)
_R("game/modules/babelTower/bag/BabelTowerBagItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerBagProxy=_RM"babelTower.bag.BabelTowerBagProxy"
BabelTowerItemIcon=_RM"babelTower.item.BabelTowerItemIcon"
BabelTowerBuffItem=_RM"babelTower.main.item.BabelTowerBuffItem"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BabelTowerBagProxy:ins()
a.panel=g.baseJsonUI:new("UI_babelTower_bag_cell")
a.bt=a.panel:getUIByName("Button_use")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_info=a.panel:getUIByName("Label_describe")
a.img_icon=a.panel:getUIByName("Image_icon")
a.bt:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a.bt:setTitleOffsetY(1)
end
_B(_M,"createTabEvent",2648,"createTabSound",1980)
function selected(a)
if not a.canUse then
g.alertSuspend:showAlert(lang("translate_1857"))
return
end
local b=a._data.dbItem.type
if b==BabelTowerConst.ITEM_FUN_TYPE then
local c=BabelTowerBuffItem:new()
c:initDataById(a._data.dbItem.buff)
if c.dbItem.type==BabelTowerConst.BUFF_TYPE then
a.proxy:useGoods(a._data.dbItem,1)
else
local d=g.mainData.babelTowerData:changeFightBuffById(c.id)
if d then
a.proxy:useGoods(a._data.dbItem,1)
else
g.alertSuspend:showAlert(lang("translate_1858"))
end
end
elseif b==BabelTowerConst.ITEM_FUN_TYPE1 then
local e=g.mainData.babelTowerData:getFightCleanBuff(a._data.dbItem.clean_buff)
if e then
a.proxy:useGoods(a._data.dbItem,1)
else
g.alertSuspend:showAlert(lang("translate_1859"))
end
elseif b==BabelTowerConst.ITEM_FUN_TYPE2 or b==BabelTowerConst.ITEM_FUN_TYPE3 then
local f=g.mainData.babelTowerData.idx
local h=g.mainData.babelTowerData.pass_tag
local i=a.proxy:getSelectNpc()
local j=false
if i then
local k=i.type_dbItem.pass
if k and k==1 then
j=true
end
end
if f>0 and h==0 and j then
a.proxy:useGoods(a._data.dbItem,1)
else
g.alertSuspend:showAlert(lang("translate_1860"))
end
end
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_info:setText(b.dbItem.des)
a:addItemIcon(b)
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=BabelTowerItemIcon:new()
a.itemIcon:setTemplateId(b.templateId,b.num,100)
a.img_icon:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(c,d)a:iconSelected(c,d,b)end)
end
_B(_M,"iconSelected",4825)
function setUse(a,b)a.canUse=b end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/babelTower/bag/BabelTowerBagProxy",function(...) module(...,_SC"BaseProxy",_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerBuffItem=_RM"babelTower.main.item.BabelTowerBuffItem"
_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",2457)
function getSelectNpc(a)
local b=g.mainData.babelTowerData.idx
local c=g.mainData.babelTowerData.layer_npc_data
for d,e in ipairs(c)do
if e.index==b then
return e
end
end
end
function getBagData(a)
local b={}
for c,d in pairs(g.mainData.babelTowerBagData.bagBabelItemMap)do
table.insert(b,d)
end
a:sortBagData(b)
return b
end
function sortBagData(a,b)
table.sort(b,function(a,b)
if a.dbItem.sort~=b.dbItem.sort then
return a.dbItem.sort<b.dbItem.sort
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.num~=b.num then
return a.num>b.num
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
function useGoods(a,b,c)
if not g.mainData.babelTowerData:checkInAct()then
g.alertSuspend:showAlert(lang("solo_not_begin"))
return
end
g.network:sendMsg("babeltower.useItemInBag",function(c,d)a:onUseGoods(c,d,b)end,{b.id,c})
end
function onUseGoods(a,b,c,d)
if b["ret"]=="ok"then
AudioEngine.playEffectByID(428)
if d.type==BabelTowerConst.ITEM_FUN_TYPE then
local e=BabelTowerBuffItem:new()
e:initDataById(d.buff)
g.mainData.babelTowerData:updateBuff(e)
g.alertSuspend:showAlert(string.format(lang("translate_1861"),e.dbItem.name))
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF)
elseif d.type==BabelTowerConst.ITEM_FUN_TYPE1 then
local f=g.mainData.babelTowerData:getFightCleanBuff(d.clean_buff).id
local h=g.mainData.babelTowerData:removeFightBuffById(f)
g.alertSuspend:showAlert(string.format(lang("translate_1862"),h.dbItem.name))
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF)
elseif d.type==BabelTowerConst.ITEM_FUN_TYPE2 then
g.mainData.babelTowerData.idx=0
g.alertSuspend:showAlert(lang("translate_1863"))
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)
sendNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_CLOSE)
elseif d.type==BabelTowerConst.ITEM_FUN_TYPE3 then
g.mainData.babelTowerData.pass_tag=1
local i=g.util:parseDropsToTable(b["reward"])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=i,isBabelTowerItem=true})
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)
sendNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_CLOSE)
end
end
end end)
_R("game/modules/babelTower/bag/BagTowerItemTip",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerItemIcon=_RM"babelTower.item.BabelTowerItemIcon"
BabelTowerItem=_RM"babelTower.item.BabelTowerItem"
function ctor(a,b,c)
super.ctor(a,b,c)
a._tid=c.tid
a:_initLayout(a._tid)
a.item=BabelTowerItem:new()
a.item:initData(a._tid,1)
a:setItemInfo(a.item)
end
function _initLayout(a,b)
a.panel=g.baseJsonUI:new("UI_Tips_Item")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_own=a.panel:getUIByName("Label_own")
a.lb_num=a.panel:getUIByName("Label_ownNum")
a.lb_info=a.panel:getUIByName("Label_describe")
a.lb_title=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addWidget(a.panel)
a.panel:setTouchEnabled(false)
a.panel:getUIByName("Image_bg"):setTouchEnabled(true)
a:setOutSideClose(true)
end
function setItemInfo(a,b)
a.lb_name:setText(b.dbItem.name)
a.lb_info:setText(b.dbItem.des)
a.lb_num:setText(g.mainData.babelTowerBagData:getNumByTempId(b.templateId))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a:addItemIcon(b)
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=BabelTowerItemIcon:new()
a.itemIcon:setTemplateId(b.templateId,b.num,100)
a.img_icon:addChild(a.itemIcon)
end
_B(_M,"dispose",3080)
function getName(a)return g.panelNameConst.bagTowerItemTip end end)
_R("game/modules/babelTower/fight/BabelTowerAddBuff",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.npc_data=c and c.npc_data
a.buff=c and c.buff
a.is_death=c and c.is_death
a.proxy=BabelTowerProxy:ins()
a:_initLayout()
a:_initData()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_buff")
a.lb_des=a.panel:getUIByName("Label_des")
a.img_type_des=a.panel:getUIByName("Image_type_des")
a.lb_buff_name=a.panel:getUIByName("Label_npc_name")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a.lb_state=a.panel:getUIByName("Label_state")
a:addWidget(a.panel)
a:setBlackBg()
a.lb_state:setVisible(false)
a.img_type_des:setVisible(false)
a.lb_type:setText(" ")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if a.buff then
a._spine=g.spineSpriteManager:getLihuiSprite(1216)
a._spine:setScale(0.8)
a.panel_spine:addChild(a._spine)
else
a._spine=g.spineSpriteManager:getLihuiSprite(a.npc_data.npc_dbItem.spine_id)
a._spine:setScale(a.npc_data.npc_dbItem.spine_scale)
a.panel_spine:addChild(a._spine)
end
end
function _initData(a)
if a.buff then
a.lb_buff_name:setText(string.format(lang("translate_1842"),a.buff.dbItem.name))
a.lb_des:setText(string.format("%s: %s",a.buff.dbItem.name,a.buff.dbItem.des))
return
end
local b=a.npc_data.type_dbItem.id
if b==BabelTowerConst.TYPE_NPC7 or b==BabelTowerConst.TYPE_NPC8 or b==BabelTowerConst.TYPE_NPC9 then
a.lb_buff_name:setText(string.format(lang("translate_1842"),a.npc_data.addBuffInfo.dbItem.name))
a.lb_des:setText(string.format("%s: %s",a.npc_data.addBuffInfo.dbItem.name,a.npc_data.addBuffInfo.dbItem.des))
a.lb_type:setText(a.npc_data.type_dbItem.des)
a.img_type_des:setVisible(true)
if b==BabelTowerConst.TYPE_NPC8 or b==BabelTowerConst.TYPE_NPC9 then
a.lb_state:setVisible(true)
end
else
if a.is_death then
a.lb_buff_name:setText(lang("translate_1843"))
a.lb_des:setText(lang("translate_1844"))
a.lb_type:setText(a.npc_data.type_dbItem.des)
a.img_type_des:setVisible(true)
else
a.lb_buff_name:setText(lang("translate_1845"))
a.lb_des:setText(lang("translate_1846"))
end
end
end
function createTabEvent(a)
local b={}
b["Button_sure"]=function()a:confirm()end
return b
end
_B(_M,"createTabSound",1324)
function confirm(a)
if a.buff then
a:close()
return
end
local b=a.npc_data.type_dbItem.id
if b==BabelTowerConst.TYPE_NPC7 or b==BabelTowerConst.TYPE_NPC8 or b==BabelTowerConst.TYPE_NPC9 then
a.proxy:specialEvent(a.npc_data)
a:close()
else
a:close()
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)
end
end
function dispose(a)
a.npc_data=nil
a.buff=nil
a.is_death=nil
if a._spine then
a._spine:dispose()
a._spine=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.babelTowerAddBuff end end)
_R("game/modules/babelTower/fight/BabelTowerPVEPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
BabelTowerPVPBuffCell=_RM"babelTower.fight.BabelTowerPVPBuffCell"
_B(_M,"ctor",5290)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_pve_fight")
a.listview=a.panel:getUIByName("ListView_drop")
a.listview_buff=a.panel:getUIByName("ListView_state")
a.lb_fight=a.panel:getUIByName("Label_power")
a.lb_state=a.panel:getUIByName("Label_state")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._spine=g.spineSpriteManager:getLihuiSprite(a.npc_data.npc_dbItem.spine_id)
a._spine:setScale(a.npc_data.npc_dbItem.spine_scale)
a.panel_spine:addChild(a._spine)
end
_B(_M,"_initListView",3777)
function _initData(a)
a.lb_type:setText(a.npc_data.type_dbItem.des)
a.lb_fight:setText(a.npc_data.config["pve_fight"])
a.lb_name:setText(a.npc_data.npc_dbItem.name)
a._listRewardViewAdapter:resetData(a.npc_data.reward)
a:buff_state()
end
function buff_state(a)
a.listview_buff:removeAllItems()
local b=a.proxy:getEnemyBuffData()
if#b>0 then
for c,d in ipairs(b)do
local e=BabelTowerPVPBuffCell:new()
e:setData(d)
a.listview_buff:pushBackCustomItem(e)
end
a.lb_state:setVisible(false)
else
a.lb_state:setVisible(true)
end
end
_B(_M,"_addNoter",3460,"_removeNoter",5039,"_note_close",143,"_note_update_buff",138,"createTabEvent",6207)
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_item"]=2
b["Button_fight"]=50
return b
end
_B(_M,"help",2,"attack",1549,"dispose",5089)
function getName(a)return g.panelNameConst.babelTowerPVEPanel end end)
_R("game/modules/babelTower/fight/BabelTowerPVPBuffCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_babelTower_fight_state_check_cell")
a.lb_title=a.panel:getUIByName("Label_state_check_cell_title")
a.lb_des=a.panel:getUIByName("Label_state_check_cell_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
g.util.addLabelStroke(a.lb_title,ccc3(0x00,0x00,0x00))
g.util.addLabelStroke(a.lb_des,ccc3(0x00,0x00,0x00))
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_title:setText(b.dbItem.name)
a.lb_des:setText(string.format("%s",b.dbItem.des))
end end)
_R("game/modules/babelTower/fight/BabelTowerPVPPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
BabelTowerPVPBuffCell=_RM"babelTower.fight.BabelTowerPVPBuffCell"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
_B(_M,"ctor",5290)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_pvp_fight")
a.listview=a.panel:getUIByName("ListView_drop")
a.listview_buff=a.panel:getUIByName("ListView_state")
a.lb_fight=a.panel:getUIByName("Label_power")
a.lb_state=a.panel:getUIByName("Label_state")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._spine=g.spineSpriteManager:getLihuiSprite(a.npc_data.npc_dbItem.spine_id)
a._spine:setScale(a.npc_data.npc_dbItem.spine_scale)
a.panel_spine:addChild(a._spine)
end
_B(_M,"_initListView",3777)
function _initData(a)
a.lb_type:setText(a.npc_data.type_dbItem.des)
a.lb_fight:setText(a.npc_data.extra["fight_force"])
a.lb_name:setText(string.format("%s s.%s",a.npc_data.extra["uname"],a.npc_data.extra["server_id"]%10000))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.npc_data.extra["quality"])))
a._listRewardViewAdapter:resetData(a.npc_data.reward)
local b=a.npc_data.extra.formation
for c=1,5 do
local d=a.panel:getUIByName("Image_hero_"..c)
local e=a.panel:getUIByName("Label_hero_"..c)
if(b[c])then
local f=b[c]
local h=g.databaseManager.heroReader:getRowById(f.htid)
local i=HeroIconInfo:new()
i:init(f)
local j=BaseHeroIcon:new()
j:setHeroInfo(i,80)
d:addChild(j)
j:refreshPlayerTitle()
j:setPosition(ccp(-40,-40))
local k=f.evolve_level>1 and"+"..f.evolve_level or""
e:setText(h.name..k)
e:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,f.htid))))
else
d:setVisible(false)
e:setVisible(false)
end
end
a:buff_state()
end
_B(_M,"buff_state",6266,"getBuffData",5512,"_addNoter",3460,"_removeNoter",5039,"_note_close",143,"_note_update_buff",138,"createTabEvent",6207,"createTabSound",3606,"help",2,"attack",1549,"dispose",5089)
function getName(a)return g.panelNameConst.babelTowerPVPPanel end end)
_R("game/modules/babelTower/fight/BabelTowerPVPPanel2",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
BabelTowerPVPBuffCell=_RM"babelTower.fight.BabelTowerPVPBuffCell"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
_B(_M,"ctor",5290)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_pvp_fight")
a.listview=a.panel:getUIByName("ListView_drop")
a.listview_buff=a.panel:getUIByName("ListView_state")
a.lb_fight=a.panel:getUIByName("Label_power")
a.lb_state=a.panel:getUIByName("Label_state")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.mainData.herosData:getMajorHeroInfo()
local c=b:getLihuiId()
local d=0.8
a._spine=g.spineSpriteManager:getLihuiSprite(c)
a._spine:setScale(d)
a.panel_spine:addChild(a._spine)
end
_B(_M,"_initListView",3777)
function _initData(a)
a.lb_type:setText(a.npc_data.type_dbItem.des)
a.lb_fight:setText(g.mainData.userdata.fc)
a.lb_name:setText(string.format("%s",a.npc_data.extra["uname"]))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.npc_data.extra["quality"])))
a._listRewardViewAdapter:resetData(a.npc_data.reward)
local b=a.npc_data.extra.formation
for c=1,5 do
local d=a.panel:getUIByName("Image_hero_"..c)
local e=a.panel:getUIByName("Label_hero_"..c)
if(b[c])then
local f=b[c]
local h=g.databaseManager.heroReader:getRowById(f.htid)
local i=HeroIconInfo:new()
i:init(f)
local j=BaseHeroIcon:new()
j:setHeroInfo(i,80)
d:addChild(j)
j:refreshPlayerTitle()
j:setPosition(ccp(-40,-40))
local k=f.evolve_level>1 and"+"..f.evolve_level or""
e:setText(h.name..k)
e:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,f.htid))))
else
d:setVisible(false)
e:setVisible(false)
end
end
a:buff_state()
end
_B(_M,"buff_state",6266,"getBuffData",5512,"_addNoter",3460,"_removeNoter",5039,"_note_close",143,"_note_update_buff",138,"createTabEvent",6207,"createTabSound",3606,"help",2,"attack",1549,"dispose",5089)
function getName(a)return g.panelNameConst.babelTowerPVPPanel2 end end)
_R("game/modules/babelTower/fight/BabelTowerPass",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.npc_data=c.npc_data
a.proxy=BabelTowerProxy:ins()
a:_initLayout()
a:_initListView()
a:_initData()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_pass")
a.lb_des=a.panel:getUIByName("Label_des")
a.lb_name=a.panel:getUIByName("Label_npc_name")
a.listview=a.panel:getUIByName("ListView_drop")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._spine=g.spineSpriteManager:getLihuiSprite(a.npc_data.npc_dbItem.spine_id)
a._spine:setScale(a.npc_data.npc_dbItem.spine_scale)
a.panel_spine:addChild(a._spine)
end
function _initListView(a)
a._listRewardViewAdapter=ListViewWithBaseCellAdapter:new()
a._listRewardViewAdapter:regUI(a.listview,BabelTowerRewardItemCell,100,0,1,100,0)
end
function _initData(a)
a.lb_type:setText(a.npc_data.type_dbItem.des)
a.lb_name:setText(a.npc_data.npc_dbItem.name)
a.lb_des:setText(lang("translate_1847"))
a._listRewardViewAdapter:resetData(a.npc_data.reward)
end
function createTabEvent(a)
local b={}
b["Button_sure"]=function()a.proxy:specialEvent(a.npc_data)a:close()end
return b
end
_B(_M,"createTabSound",1324)
function dispose(a)
if a._spine then
a._spine:dispose()
a._spine=nil
end
if a._listRewardViewAdapter then
a._listRewardViewAdapter:dispose()
a._listRewardViewAdapter=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.babelTowerPass end end)
_R("game/modules/babelTower/fight/BabelTowerRewardItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a:setSize(CCSize(80,80))end
_B(_M,"setData",2506,"createIcon",6116,"dispose",3070) end)
_R("game/modules/babelTower/item/BabelTowerItem",function(...) module(...,seeall("lib.Class"),_PS)templateId=nil num=nil
_B(_M,"ctor",950)
function initData(a,b,c)
a.templateId=b
a.num=c
a.dbItem=g.databaseManager.babelTowerItemReader:getRowById(a.templateId)
a.small_pic=g.resPathConst.Icon.."babelTowerItem/"..a.dbItem.icon..".png"
end end)
_R("game/modules/babelTower/item/BabelTowerItemIcon",function(...) module(...,_SU"BaseUI",_PS)
BabelTowerItem=_RM"babelTower.item.BabelTowerItem"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png"
}
itemInfo=nil
_iconSize=nil
_B(_M,"createInstance",199,"ctor",7726)
function setTemplateId(a,b,c,d)
local e=BabelTowerItem:new()
e:initData(b,c)
a:setItemInfo(e,d)
end
function setItemInfo(a,b,c)
a.itemInfo=b
a.iconQuality:loadTexture(ColorMap[a.itemInfo.dbItem.quality])
a:updateNums(a.itemInfo.num)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
a.icon:loadTexture(a.itemInfo.small_pic)
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize-2,a._iconSize-2))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-5,5))
end
_B(_M,"setBgVisible",2303,"getItemInfo",90,"changeLabelNumColorAndStroke",2999,"updateNums",4015,"setOpacity",2154,"getColor",2147,"getIconQuality",84,"dispose",2) end)
_R("game/modules/babelTower/item/BabelTowerItemWithNameIcon",function(...) module(...,_SM"babelTower.item.BabelTowerItemIcon",_PS)
function ctor(a,b,...)
super.ctor(a,b,...)
a.lbName=Label:create()
a.lbName:setFontSize(20)
a.lbName:setColor(ccc3(0xff,0xff,0xff))
a.lbName:setAnchorPoint(CCPoint(0.5,0))
a.lbName:setText(" ")
a:addChild(a.lbName)
g.util.addLabelStrokeHex(a.lbName,"000000")
end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
a.lbName:setText(b.dbItem.name)
local d=c/100
local e=a.lbName:getStringLength()
if e<15 then
a.lbName:setFontSize(20*d)
elseif e>=15 and e<18 then
a.lbName:setFontSize(18*d)
elseif e>=18 and e<21 then
a.lbName:setFontSize(16*d)
elseif e>=21 then
a.lbName:setFontSize(14*d)
end
a.lbName:setPosition(ccp(a.icon:getSize().width/2,-3))
a.lbName:setColor(a:getColor())
a.icon:setPositionY(a.icon:getPositionY()+20)
a.iconQuality:setPositionY(a.iconQuality:getPositionY()+20)
a.lblIconNum:setPositionY(a.lblIconNum:getPositionY()+20)
a:setSize(CCSize(a:getSize().width,a:getSize().height+20))
end end)
_R("game/modules/babelTower/main/BabelTowerAttackBuyPanelNew",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._sure_back=c["sureCb"]
a._proxy=BabelTowerProxy:ins()
a._left_buy_num=a._proxy:getLeftBuyTimes()
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
_B(_M,"initLayout",7716,"updateBuyNum",7737,"onButtonConfirm",5502,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6925,"createTabSound",4875)
function getName(a)return g.panelNameConst.babelTowerAttackBuyPanelNew end end)
_R("game/modules/babelTower/main/BabelTowerBuffStatusCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
function ctor(a)
super.ctor(a)
a.proxy=BabelTowerProxy:ins()
a.panel=g.baseJsonUI:new("UI_babelTower_state_cell")
a.lb_title=a.panel:getUIByName("Label_state_title")
a.lb_des=a.panel:getUIByName("Label_state_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_title:setText(b.dbItem.name)
local d
if b.dbItem.target==BabelTowerConst.TARGET1 then
d=BabelTowerConst.TARGETNAME1
elseif b.dbItem.target==BabelTowerConst.TARGET2 then
d=BabelTowerConst.TARGETNAME2
end
a.lb_des:setText(string.format(lang("translate_1850"),b.num))
end end)
_R("game/modules/babelTower/main/BabelTowerEnd",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerRankProxy=_RM"babelTower.rank.BabelTowerRankProxy"
function ctor(a,b,c)
super.ctor(a)
a._rank_proxy=BabelTowerRankProxy:ins()
a._rank_proxy:setType(1)
a._rank_proxy:sendGetListInfo(1,function()
a:dataReady()
end)
end
function dataReady(a)a:initLayout()a:initData()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_babelTower_end")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_list=a._panel:getUIByName("Label_list")
a.panel_spine=a._panel:getUIByName("Panel_image")
local b=g.mainData.herosData:getMajorHeroInfo()
local c=b:getLihuiId()
local d=0.8
a._spine=g.spineSpriteManager:getLihuiSprite(c)
a._spine:setScale(d)
a.panel_spine:addChild(a._spine)
end
function initData(a)
a._lb_list:setText(string.format(lang("translate_1856"),a._rank_proxy:getMyRankByType(1)))
end
function closePanel(a)
a:close()
sendNotification(g.noteConst.NOTE_BABEL_TOWER_CLOSE)
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RANK)
end
_B(_M,"createEventTable",2601,"createTabSound",1920)
function dispose(a)a._rank_proxy=nil super.dispose(a)end
function getName(a)return g.panelNameConst.babelTowerEnd end end)
_R("game/modules/babelTower/main/BabelTowerNpcCell",function(...) module(...,_SU"BaseUI",_PS)BabelTowerProxy=_RM"babelTower.BabelTowerProxy"BabelTowerConst=_RC"BabelTowerConst"
_B(_M,"createInstance",239)
function ctor(a,b,...)super.ctor(a,b)a.proxy=BabelTowerProxy:ins()a:_initLayout()end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_babelTower_npc_cell"a.img_shop=a.panel:getUIByName"Image_shop"a.img_talk=a.panel:getUIByName"Image_talk"a.lb_talk=a.panel:getUIByName"Label_talk"a.panel_npc=a.panel:getUIByName"Panel_npc"a.panel_up=a.panel:getUIByName"Panel_effect_up"a.panel_down=a.panel:getUIByName"Panel_effect_down"a.panel_touch=a.panel:getUIByName"Panel_touch"a:addChild(a.panel)a:setSize(a.panel:getSize())a.img_talk:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.lb_debug=Label:create()a.lb_debug:setFontSize(20)a.lb_debug:setColor(ccc3(0xff,0xff,0xff))a.lb_debug:setText" "if _G.ISFIGHTDEBUG then a:addChild(a.lb_debug)end end
function createTabEvent(a)local b={}b.Panel_touch=function()a:selected()end return b end
_B(_M,"createTabSound",1827)
function setCellInfo(a,b)a._data=b a:create_npc()a:setNpcStatus()a.lb_debug:setText(b.type_dbItem.type)end
function effect(a)local b="xiaobingchuxianA_1"g.uiEffectUtil:playArmatureOnce(b,b,ccp(0,0),1,a.panel_down)local c="xiaobingchuxianA_2"g.uiEffectUtil:playArmatureOnce(c,c,ccp(0,0),1,a.panel_up)AudioEngine.playEffectByID(1000026)end
function create_npc(a)local b=a._data.npc_dbItem.picture_id if a._motion_id and a._motion_id==b then return else a._motion_id=b end a:clear_npc()local c={}c.type=g.modelConst.MT_NORMALEFFECT c.motion_id=b c.path="hero/"a.heroSprite=g.actionDisplayManager:getActionSprite(c)a.heroSprite:playArmature(g.fightConst.STAND_)a.panel_npc:addNode(a.heroSprite)a.heroSprite:setScale(a._data.npc_dbItem.motion_scale)end
_B(_M,"clear_npc",3924)
function selected(a)if a.proxy:getCanAttackTimes()<=0 then g.alertSuspend:showAlert(lang"translate_1841")return end if a._data.type_dbItem.id==BabelTowerConst.TYPE_NPC3 then if a.proxy:isHasSweepCruLayer()then g.moduleManager.open(g.panelNameConst.babelTowerSweepShopPanel)else g.moduleManager.open(g.panelNameConst.babelTowerShopPanel,{npc_data=a._data})end elseif a.proxy.getSkipBattleScene and a.proxy:getSkipBattleScene()and a._data.type_dbItem.id~=BabelTowerConst.TYPE_NPC4 then a.proxy:_executeNpcDirect(a._data)else if a.proxy:getSelectNpcIndex()>0 then local b=a._data.type_dbItem.id if b==BabelTowerConst.TYPE_NPC1 then g.moduleManager.open(g.panelNameConst.babelTowerPVPPanel,{npc_data=a._data})elseif b==BabelTowerConst.TYPE_NPC2 then g.moduleManager.open(g.panelNameConst.babelTowerPVEPanel,{npc_data=a._data})elseif b==BabelTowerConst.TYPE_NPC3 then elseif b==BabelTowerConst.TYPE_NPC4 then g.moduleManager.open(g.panelNameConst.babelTowerAnswerPanel,{npc_data=a._data})elseif b==BabelTowerConst.TYPE_NPC5 then g.moduleManager.open(g.panelNameConst.babelTowerPass,{npc_data=a._data})elseif b==BabelTowerConst.TYPE_NPC6 then local c=function()g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{npc_data=a._data,is_death=true})end a.proxy:specialEvent(a._data,c)elseif b==BabelTowerConst.TYPE_NPC7 or b==BabelTowerConst.TYPE_NPC8 or b==BabelTowerConst.TYPE_NPC9 then g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{npc_data=a._data})elseif b==BabelTowerConst.TYPE_NPC10 then g.moduleManager.open(g.panelNameConst.babelTowerPVPPanel2,{npc_data=a._data})end else g.moduleManager.open(g.panelNameConst.babelTowerNpcGuide,{npc_data=a._data})end end end
function setNpcStatus(a)a.lb_talk:setText(a._data.npc_dbItem.dialog)if a._data.type_id==BabelTowerConst.TYPE_NPC3 then a.img_shop:setVisible(true)else a.img_shop:setVisible(false)if a.proxy:getPassTag()==1 then a.panel_touch:setTouchEnabled(false)a.heroSprite:setVisible(false)else local b=a.proxy:getSelectNpcIndex()if b~=0 then if b==a._data.index then a.panel_touch:setTouchEnabled(true)a.heroSprite:setVisible(true)else a.panel_touch:setTouchEnabled(false)a.heroSprite:setVisible(false)end else a.panel_touch:setTouchEnabled(true)a.heroSprite:setVisible(true)end end end end
_B(_M,"dispose",1669) end)
_R("game/modules/babelTower/main/BabelTowerNpcGuide",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.npc_data=c.npc_data
a.proxy=BabelTowerProxy:ins()
a:_initLayout()
a:_initData()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_guide")
a.lb_npc_name=a.panel:getUIByName("Label_npc_name")
a.lb_des=a.panel:getUIByName("Label_des")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._spine=g.spineSpriteManager:getLihuiSprite(a.npc_data.npc_dbItem.spine_id)
a._spine:setScale(a.npc_data.npc_dbItem.spine_scale)
a.panel_spine:addChild(a._spine)
end
function _initData(a)
a.lb_npc_name:setText(a.npc_data.npc_dbItem.name)
a.lb_des:setText(a.npc_data.npc_dbItem.dialog)
end
function createTabEvent(a)
local b={}
b["Button_sure"]=function()a:confirm()end
b["Button_cancel"]=function()a:close()end
return b
end
function createTabSound(a)
local b={}
b["Button_sure"]=2
b["Button_cancel"]=2
return b
end
function confirm(a)
local b=a.npc_data.type_dbItem.id
local c=function()
if b==BabelTowerConst.TYPE_NPC1 then
g.moduleManager.open(g.panelNameConst.babelTowerPVPPanel,{npc_data=a.npc_data})
a:close()
elseif b==BabelTowerConst.TYPE_NPC2 then
g.moduleManager.open(g.panelNameConst.babelTowerPVEPanel,{npc_data=a.npc_data})
a:close()
elseif b==BabelTowerConst.TYPE_NPC3 then
elseif b==BabelTowerConst.TYPE_NPC4 then
g.moduleManager.open(g.panelNameConst.babelTowerAnswerPanel,{npc_data=a.npc_data})
a:close()
elseif b==BabelTowerConst.TYPE_NPC5 then
g.moduleManager.open(g.panelNameConst.babelTowerPass,{npc_data=a.npc_data})
a:close()
elseif b==BabelTowerConst.TYPE_NPC6 then
local c=function()
g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{npc_data=a.npc_data,is_death=true})
a:close()
end
a.proxy:specialEvent(a.npc_data,c)
elseif b==BabelTowerConst.TYPE_NPC7 or b==BabelTowerConst.TYPE_NPC8 or b==BabelTowerConst.TYPE_NPC9 then
g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{npc_data=a.npc_data})
a:close()
elseif b==BabelTowerConst.TYPE_NPC10 then
g.moduleManager.open(g.panelNameConst.babelTowerPVPPanel2,{npc_data=a.npc_data})
a:close()
end
end
a.proxy:setIndex(a.npc_data,c)
end
function dispose(a)
if a._spine then
a._spine:dispose()
a._spine=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.babelTowerNpcGuide end end)
_R("game/modules/babelTower/main/buff/BabelTowerBuffCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
function ctor(a)
super.ctor(a)
a.proxy=BabelTowerProxy:ins()
a.panel=g.baseJsonUI:new("UI_babelTower_state_check_cell")
a.lb_title=a.panel:getUIByName("Label_state_check_cell_title")
a.lb_des=a.panel:getUIByName("Label_state_check_cell_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_title:setText(b.dbItem.name)
local d
if b.dbItem.target==BabelTowerConst.TARGET1 then
d=BabelTowerConst.TARGETNAME1
elseif b.dbItem.target==BabelTowerConst.TARGET2 then
d=BabelTowerConst.TARGETNAME2
end
local e=""
if a._data.dbItem.is_clean and(a._data.dbItem.is_clean==1)then
e=lang("translate_1854")
end
a.lb_des:setText(string.format(lang("translate_1855"),b.dbItem.des,b.num,e))
end end)
_R("game/modules/babelTower/main/buff/BabelTowerBuffPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerProxy=_RM"babelTower.BabelTowerProxy"
BabelTowerBuffCell=_RM"babelTower.main.buff.BabelTowerBuffCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BabelTowerProxy:ins()
a:_initLayout()
a:_initListView()
a:_initData()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_state_check")
a.listview=a.panel:getUIByName("ListView_state_check")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BabelTowerBuffCell,52,0,1,370,0)
end
function _initData(a)a._listViewAdapter:resetData(a.proxy:getMyBuffData())end
_B(_M,"createTabEvent",533,"createTabSound",533,"dispose",224)
function getName(a)return g.panelNameConst.babelTowerBuffPanel end end)
_R("game/modules/babelTower/main/item/BabelTowerBuffItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b,c)
a.id=b
a.num=c
a.dbItem=g.databaseManager.babelTowerBuffReader:getRowById(a.id)
end
function initDataById(a,b)
a.id=b
a.dbItem=g.databaseManager.babelTowerBuffReader:getRowById(a.id)
a.num=a.dbItem.aging
end end)
_R("game/modules/babelTower/main/item/BabelTowerLayerItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.id=b
a.state=false
a.reward=g.databaseManager.babelTowerConfigReader:getRowById(a.id)["pass_reward"]
end
function setState(a,b)a.state=b end end)
_R("game/modules/babelTower/main/item/BabelTowerNpcItem",function(...) module(...,seeall("lib.Class"),_PS)
BabelTowerConst=_RC"BabelTowerConst"
BabelTowerShopItem=_RM"babelTower.shop.item.BabelTowerShopItem"
BabelTowerItem=_RM"babelTower.item.BabelTowerItem"
BabelTowerBuffItem=_RM"babelTower.main.item.BabelTowerBuffItem"
_B(_M,"ctor",950)
function initData(a,b,c,d)
a.layer=d
a.index=b
a.extra=c["extra"]
a.type_id=c["type"]
a.npc_id=c["npc"]
a.is_pass=false
if c.isWeepShop then
a.isWeepShop=c.isWeepShop
else
a.isWeepShop=false
end
a.npc_dbItem=g.databaseManager.babelTowerNpcReader:getRowById(a.npc_id)
a.type_dbItem=g.databaseManager.babelTowerTypeReader:getRowById(a.type_id)
a.config=g.databaseManager.babelTowerConfigReader:getRowById(a.layer)
if a.type_id==BabelTowerConst.TYPE_NPC1 then
a.reward=a:getReward()
a.other_buff_tb=a.extra["buff"]
a.extra=a.extra["enemy"]
a.other_buff={}
for e,f in ipairs(a.other_buff_tb)do
local h=BabelTowerBuffItem:new()
h:initDataById(f)
table.insert(a.other_buff,h)
end
elseif a.type_id==BabelTowerConst.TYPE_NPC2 then
a.reward=a:getReward()
elseif a.type_id==BabelTowerConst.TYPE_NPC3 and not a.isWeepShop then
a.shop_data={}
for i,j in pairs(a.extra)do
local k=tonumber(i)
local l=BabelTowerShopItem:new()
l:initData(k,j)
a.shop_data[k]=l
end
elseif a.type_id==BabelTowerConst.TYPE_NPC4 then
a.reward=a:getReward()
a.answer=g.databaseManager.babelTowerAnswerReader:getRowById(a.extra)
elseif a.type_id==BabelTowerConst.TYPE_NPC5 then
a.reward=a:getReward()
elseif a.type_id==BabelTowerConst.TYPE_NPC7 or a.type_id==BabelTowerConst.TYPE_NPC8
or a.type_id==BabelTowerConst.TYPE_NPC9 then
a.addBuffInfo=BabelTowerBuffItem:new()
a.addBuffInfo:initDataById(a.extra)
elseif a.type_id==BabelTowerConst.TYPE_NPC10 then
a.reward=a:getReward()
a.other_buff_tb=a.config["oneself_buff"]
a.other_buff={}
for m,n in ipairs(a.other_buff_tb)do
local o=BabelTowerBuffItem:new()
o:initDataById(n)
table.insert(a.other_buff,o)
end
a.extra=a:getSelfInfo()
end
end
function getSelfInfo(a)
local b={}
b["uname"]=g.mainData.userdata.uname
local c=g.mainData.herosData:getMajorHeroInfo()
b["quality"]=c:getQuality()
b["formation"]={}
for d,e in ipairs(g.mainData.heroFormationData:getAllHeroInfo())do
if not e.isProtagonist then
local f={}
f["htid"]=e.htid
f["awake_rank"]=e.awake_rank or 0
f["evolve_level"]=e.evolve_level or 0
f["gold_rank"]=e.gold_rank or 0
f["gold_level"]=e.gold_level or 0
table.insert(b["formation"],f)
end
end
return b
end
function setPass(a,b)a.is_pass=b end
function getScore(a)return a.config["integral"]end
function getDropRewardTb(a)
for b,c in ipairs(a.config["drop_show"])do
if c[1]==a.type_id then
return c
end
end
return{}
end
function getReward(a)
local b={}
for c,d in ipairs(a:getDropRewardTb())do
if not(c==1)then
table.insert(b,{100,d,1})
end
end
return b
end end)
_R("game/modules/babelTower/main/item/BabelTowerScoreItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.id=b
a.state=false
a.dbItem=g.databaseManager.babelTowerScoreReader:getRowById(a.id)
end
function setState(a,b)a.state=b end
function getReward(a)
local b={}
for c,d in ipairs(a.dbItem.reward_real)do
table.insert(b,d)
end
for e,f in ipairs(a.dbItem.virtual)do
table.insert(b,{100,f[1],f[2]})
end
return b
end end)
_R("game/modules/babelTower/main/score/BabelTowerLayerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerScoreProxy=_RM"babelTower.main.score.BabelTowerScoreProxy"
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
_B(_M,"ctor",7358,"_initListView",3777,"createTabEvent",2606,"createTabSound",1317)
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(string.format(lang("translate_1851"),a._data.id))
a._listRewardViewAdapter:resetData(a._data.reward)
a:buttonStatus()
end
function buttonStatus(a)
if not a.proxy:checkCanGain(a._data.id)then
a.bt_buy:setTouchEnabled(false)
a.bt_buy:setVisible(true)
g.util:shader(a.bt_buy,1)
a.img_pass:setVisible(false)
a.lb_name:setColor(ccc3(0xff,0xf8,0xd0))
return
end
a.lb_name:setColor(ccc3(0x52,0xf9,0x1e))
if a._data.state==true then
a.bt_buy:setTouchEnabled(false)
a.bt_buy:setVisible(false)
g.util:shader(a.bt_buy,1)
a.img_pass:setVisible(true)
else
a.bt_buy:setTouchEnabled(true)
a.bt_buy:setVisible(true)
g.util:shader(a.bt_buy,0)
a.img_pass:setVisible(false)
end
end
function reward(a)
local b=function()
a:buttonStatus()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a._data.reward,isBabelTowerItem=true})
end
a.proxy:receiveReward(1,a._data,b)
end
_B(_M,"dispose",2939) end)
_R("game/modules/babelTower/main/score/BabelTowerScoreCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerScoreProxy=_RM"babelTower.main.score.BabelTowerScoreProxy"
BabelTowerRewardItemCell=_RM"babelTower.fight.BabelTowerRewardItemCell"
_B(_M,"ctor",7358,"_initListView",3777,"createTabEvent",2606,"createTabSound",1317)
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(string.format(lang("translate_1852"),a._data.dbItem.integral))
a._listRewardViewAdapter:resetData(a:getReward())
a:buttonStatus()
end
function buttonStatus(a)
if a.proxy:getCurrentLayer()<a._data.dbItem.integral then
a.bt_buy:setTouchEnabled(false)
a.bt_buy:setVisible(true)
g.util:shader(a.bt_buy,1)
a.img_pass:setVisible(false)
a.lb_name:setColor(ccc3(0xff,0xf8,0xd0))
return
elseif a.proxy:getCurrentLayer()==a._data.dbItem.integral then
if a.proxy:getPassTag()==0 then
a.bt_buy:setTouchEnabled(false)
a.bt_buy:setVisible(true)
g.util:shader(a.bt_buy,1)
a.img_pass:setVisible(false)
a.lb_name:setColor(ccc3(0xff,0xf8,0xd0))
return
end
end
a.lb_name:setColor(ccc3(0x52,0xf9,0x1e))
if a._data.state==true then
a.bt_buy:setTouchEnabled(false)
a.bt_buy:setVisible(false)
g.util:shader(a.bt_buy,1)
a.img_pass:setVisible(true)
else
a.bt_buy:setTouchEnabled(true)
a.bt_buy:setVisible(true)
g.util:shader(a.bt_buy,0)
a.img_pass:setVisible(false)
end
end
function reward(a)
local b=function()
a:buttonStatus()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a:getReward(),isBabelTowerItem=true})
end
a.proxy:receiveReward(2,a._data,b)
end
function getReward(a)
local b={}
for c,d in ipairs(a._data.dbItem.reward_real)do
table.insert(b,d)
end
for e,f in ipairs(a._data.dbItem.virtual)do
table.insert(b,{100,f[1],f[2]})
end
return b
end
_B(_M,"dispose",2939) end)
_R("game/modules/babelTower/main/score/BabelTowerScorePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerScoreProxy=_RM"babelTower.main.score.BabelTowerScoreProxy"
BabelTowerScoreCell=_RM"babelTower.main.score.BabelTowerScoreCell"
BabelTowerLayerCell=_RM"babelTower.main.score.BabelTowerLayerCell"
TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)
super.ctor(a,b,c)
a.index=1
a.proxy=BabelTowerScoreProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:_addNoter()
a:_initLayout()
a:_initListView()
a:_initButtons()
a:_initData()
end
function _addNoter(a)
regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT_SCORE,a.update_red_point,a)
end
function _removeNoter(a)
if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT_SCORE,a)then
removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT_SCORE,a)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_reward")
a.listview=a.panel:getUIByName("ListView_reward")
a.listview2=a.panel:getUIByName("ListView_reward_pass")
a.bt_pass=a.panel:getUIByName("Button_pass")
a.bt_score=a.panel:getUIByName("Button_integral")
a.img_pass=a.panel:getUIByName("Image_pass_red")
a.img_score=a.panel:getUIByName("Image_integral_red")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BabelTowerLayerCell,145,0,1,420,0)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BabelTowerScoreCell,145,0,1,420,0)
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.bt_pass]=function()a:onBtnCallback(1)end
b[a.bt_score]=function()a:onBtnCallback(2)end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_pass)
end
function _initData(a)a:onBtnCallback(1)a:update_red_point()end
function onBtnCallback(a,b)
if b==1 then
a.listview:setVisible(true)
a.listview2:setVisible(false)
a._listViewAdapter:resetData(a:updateData(1))
a.index=1
elseif b==2 then
a.listview:setVisible(false)
a.listview2:setVisible(true)
a._listViewAdapter2:resetData(a:updateData(2))
a.index=2
end
end
function updateData(a,b)
if b==1 then
return a.proxy:getLayerData()
elseif b==2 then
return a.proxy:getScoreData()
end
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:getAllReward()end
return b
end
_B(_M,"createTabSound",1322)
function update_red_point(a)
a.img_pass:setVisible(g.mainData.babelTowerData:checkCanGainAllByType(1))
a.img_score:setVisible(g.mainData.babelTowerData:checkCanGainAllByType(2))
end
function getAllReward(a)
local b=function()
a:onBtnCallback(a.index)
a:update_red_point()
end
if a.proxy:checkCanGainAllByType(a.index)then
a.proxy:autoReceiveReward(a.index,b)
else
g.alertSuspend:showAlert(lang("translate_1853"))
end
end
function dispose(a)
a:_removeNoter()
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT)
super.dispose(a)
end
function getName(a)return g.panelNameConst.babelTowerScorePanel end end)
_R("game/modules/babelTower/main/score/BabelTowerScoreProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",2457,"getCurrentLayer",666,"getPassTag",667)
function checkCanGain(a,b)
local c=a:getCurrentLayer()
local d=a:getPassTag()
if c>b then
return true
elseif c==b then
return d==1
else
return false
end
end
_B(_M,"getAllScore",890)
function checkCanGainAllByType(a,b)
if b==1 then
for c,d in ipairs(a:getLayerData())do
if a:checkCanGain(d.id)and d.state==false then
return true
end
end
elseif b==2 then
for e,f in ipairs(a:getScoreData())do
if a:checkCanGain(f.dbItem.integral)and f.state==false then
return true
end
end
end
return false
end
function getScoreData(a)
local b={}
for c,d in ipairsByKey(g.mainData.babelTowerData.score_map)do
table.insert(b,d)
end
a:sortData(b)
return b
end
function getLayerData(a)
local b={}
for c,d in ipairsByKey(g.mainData.babelTowerData.layer_reward_map)do
table.insert(b,d)
end
a:sortData(b)
return b
end
function sortData(a,b)
table.sort(b,function(a,b)
if a.state==false and b.state==true then
return true
elseif a.state==true and b.state==false then
return false
end
if a.id~=b.id then
return a.id<b.id
end
end
)
end
function receiveReward(a,b,c,d)
if not g.mainData.babelTowerData:checkInAct()then
g.alertSuspend:showAlert(lang("solo_not_begin"))
return
end
local e
if b==1 then
e=c.id
elseif b==2 then
e=c.dbItem.integral
end
g.network:sendMsg("babeltower.receiveReward",function(e,f)a:onReceiveReward(e,f,c,b,d)end,{b,e})
end
function onReceiveReward(a,b,c,d,e,f)
if b=="ok"then
if e==1 then
g.rewardManager:addRewardsByFixTb(d.reward,false)
elseif e==2 then
g.rewardManager:addRewardsByFixTb(d:getReward(),false)
end
d:setState(true)
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RED_POINT_SCORE)
end
if f then
f()
end
end
function autoReceiveReward(a,b,c)
if not g.mainData.babelTowerData:checkInAct()then
g.alertSuspend:showAlert(lang("solo_not_begin"))
return
end
g.network:sendMsg("babeltower.autoReceiveReward",function(d,e)a:onAutoReceiveReward(d,e,b,c)end,{b})
end
function onAutoReceiveReward(a,b,c,d,e)
if b then
local f
if d==1 then
f=g.mainData.babelTowerData.layer_reward_map
else
f=g.mainData.babelTowerData.score_map
end
local h={}
for i,j in pairs(b["receive"])do
local k=f[tonumber(j)]
k:setState(true)
if d==1 then
for l,m in ipairs(k.reward)do
table.insert(h,m)
end
else
for n,o in ipairs(k:getReward())do
table.insert(h,o)
end
end
end
g.rewardManager:addRewardsByFixTb(h,false)
if d==1 then
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=g.util:mergeRewards(h)})
else
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=h,isBabelTowerItem=true})
end
end
if e then
e()
end
end end)
_R("game/modules/babelTower/rank/BabelTowerRankPanel",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerRankProxy=_RM"babelTower.rank.BabelTowerRankProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerRewardCell=_RM"babelTower.rank.BabelTowerRewardCell"
BabelTowerRankUserCell=_RM"babelTower.rank.BabelTowerRankUserCell"
TabButtonList=_RU"TabButtonList"
function dispose(a)
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_RANK)
end
function ctor(a,b,c)
super.ctor(a)
a._type=c or 1
a._proxy=BabelTowerRankProxy:ins()
a._proxy:clearData()
a._proxy:setType(a._type)
a._proxy:sendGetListInfo(a._type,function()
a:dataReady()
end)
end
_B(_M,"dataReady",2524)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_babelTower_top")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_zhanqu=a._panel:getUIByName("Button_big")
a._btn_benfu=a._panel:getUIByName("Button_little")
a._btn_zhanqu_reward=a._panel:getUIByName("Button_big_reward")
a._btn_benfu_reward=a._panel:getUIByName("Button_little_reward")
a.tabButtons=TabButtonList:new()
local b={a._btn_zhanqu,a._btn_benfu,a._btn_zhanqu_reward,a._btn_benfu_reward}
local c={}
c[a._btn_zhanqu]=function()a:swithHanlder(1)end
c[a._btn_benfu]=function()a:swithHanlder(2)end
c[a._btn_zhanqu_reward]=function()a:swithHanlder(3)end
c[a._btn_benfu_reward]=function()a:swithHanlder(4)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setDefaultSelect(a._btn_zhanqu)
a._lb_rank=a._panel:getUIByName("Label_my_number")
g.util.addLabelStroke(a._lb_rank)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_view=a._panel:getUIByName("ListView_top")
a._list_adapter:regUI(a._list_view,BabelTowerRewardCell,60,5)
a._list_cell={BabelTowerRankUserCell,BabelTowerRankUserCell,BabelTowerRewardCell,BabelTowerRewardCell}
a._cell_hights={140,140,170,170}
end
_B(_M,"updateList",7654)
function updateReward(a)
local b=a._proxy:getMyRankByType(a._type)
if b and b>0 then
a._lb_rank:setText(b)
else
a._lb_rank:setText(lang("armRecuit_9"))
end
end
_B(_M,"swithHanlder",2463,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.babelTowerRankPanel end end)
_R("game/modules/babelTower/rank/BabelTowerRankProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3,"essentialData",37,"parseData",36)
function setType(a,b)a._type=b end
function getType(a)return a._type end
function initRankData(a,b,c)
if not a._rank_info then
a._rank_info={}
end
if not b or not c then
a._rank_info[c]={}
return
end
if c==1 then
a._my_zhanqu_rank=b["my_cross_rank"]
a._my_benqu_rank=b["my_inner_rank"]
elseif c==2 then
a._my_benqu_rank=b["my_inner_rank"]
end
local d={}
for e,f in ipairs(b["rank_info"])do
local g={}
for h,i in pairs(f)do
g[h]=i
end
g["rank_num"]=e
d[e]=g
end
a._rank_info[c]=d
end
function sendGetListInfo(a,b,c)
local d=nil
if b==1 then
d="babeltower.getCrossRank"
elseif b==2 then
d="babeltower.getInnerRank"
end
if d then
g.network:sendMsg(d,function(d,e)
a:initRankData(d,b)
if c then
c()
end
end,{})
end
end
_B(_M,"getDatatListByType",6119)
function getRewardScanData(a,b)
local c=nil
local d=g.databaseManager.babelTowerTopReader
local e=nil
if b==3 then
e="big_reward"
elseif b==4 then
e="little_reward"
end
local f={}
local h=d:getAllIds()
for i,j in ipairs(h)do
local k=d:getRowById(j)
local l={}
l["rank"]=k["interval"]
l["reward"]=k[e]
table.insert(f,l)
end
return f
end
function getMyRankByType(a,b)
local c=nil
local d=nil
if b==1 or b==3 then
c=a._my_zhanqu_rank
else
c=a._my_benqu_rank
end
return c
end
function getTargetRankByType(a,b)
local c=g.databaseManager.babelTowerTopReader
local d=a:getMyRankByType(b)
local e=c:getAllIds()
local f=nil
local h="big_reward"
if b==2 or b==4 then
h="little_reward"
end
for i,j in ipairs(e)do
local k=c:getRowById(j)
local l=k["interval"]
if d>=l[1]and d<=l[2]then
if i==1 then
f=j
end
break
end
f=j
end
if f then
local m=c:getRowById(f)
return m["interval"][2],m[h]
end
end
_B(_M,"clearData",111) end)
_R("game/modules/babelTower/rank/BabelTowerRankUserCell",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
BabelTowerRankProxy=_RM"babelTower.rank.BabelTowerRankProxy"
_B(_M,"dispose",2509)
function removeHeadIcon(a)
if a._head_icon then
a._head_icon:removeFromParentAndCleanup(true)
a._head_icon=nil
end
if a._head_frame then
a._head_frame:removeFromParentAndCleanup(true)
a._head_frame=nil
end
end
function getContentPanel(a)return g.baseJsonUI:new("UI_babelTower_top_cell")end
function ctor(a,b,...)
super.ctor(a)
a._proxy=BabelTowerRankProxy:ins()
a:initLayout()
end
function initLayout(a)
a._img_iconBg=a.contentPanel:getUIByName("Image_iconBg")
a._lb_name=a.contentPanel:getUIByName("Label_name")
a._lb_score=a.contentPanel:getUIByName("Label_reward1")
a._lb_copy_num=a.contentPanel:getUIByName("Label_number")
a._lb_fighting=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,2)
a.contentPanel:getUIByName("Panel_fightnum"):addChild(a._lb_fighting)
a._lb_fighting:setPositionY(5)
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_score)
g.util.addLabelStroke(a._lb_copy_num)
end
function refreshContent(a)
a:removeHeadIcon()
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality))
a._lb_name:setColor(b)
a:addHeadIcon()
a._lb_score:setText(a.data.score)
local c=a.data["server_id"]
if c and c>0 then
local d=string.format(".s%s",c%10000)
a._lb_name:setText(a.data.uname..d)
else
a._lb_name:setText(a.data.uname)
end
a._lb_copy_num:setText(string.format(lang("translate_1864"),a.data.floor))
local e=a.data.fight_force_max
a._lb_fighting:setText(e)
end
function addHeadIcon(a)
a:removeHeadIcon()
a._head_icon=g.userHeadManager:getUserHead(nil,nil,100,100,a.data["utid"],nil,1,a.data["dress_id"])
a._head_icon:ignoreAnchorPointForPosition(false)
a._head_icon:setAnchorPoint(ccp(0.5,0.5))
a._img_iconBg:addNode(a._head_icon)
local b=a.data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,b,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(b,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_iconBg:addChild(a._head_frame)
end end)
_R("game/modules/babelTower/rank/BabelTowerRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_babelTower_top_reward_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_rank=a._panel:getUIByName("Label_top")
g.util.addLabelStroke(a._lb_rank)
a._list_view=a._panel:getUIByName("ListView_top_reward")
end
_B(_M,"setData",3008,"updateLayout",7681,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/babelTower/shop/BabelTowerShopBuy",function(...) module(...,_SU"BasePanel",_PS)
BabelTowerItemIcon=_RM"babelTower.item.BabelTowerItemIcon"
BabelTowerShopProxy=_RM"babelTower.shop.BabelTowerShopProxy"
PageNavigator=_RU"PageNavigatorUI"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BabelTowerShopProxy:ins()
a.iteminfo=c.data
a.npc_index=c.npc_index
a:initLayout()
a:setBuyInfo(a.iteminfo)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_buy")
a.label_title=a.panel:getUIByName("Label_title")
a.label_name=a.panel:getUIByName("Label_name")
a.label_cost=a.panel:getUIByName("Label_cost")
a.label_ownNum=a.panel:getUIByName("Label_ownNum")
a.label_num=a.panel:getUIByName("Label_num")
a.image_icon=a.panel:getUIByName("Image_icon")
a.label_today=a.panel:getUIByName("Label_todayNum")
a.Button_reduce=a.panel:getUIByName("Button_reduce")
a.Button_reduce10=a.panel:getUIByName("Button_reduce10")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_add10=a.panel:getUIByName("Button_add10")
a.img_smallIcon=a.panel:getUIByName("Image_smallIcon1")
a.label_costNum=a.panel:getUIByName("Label_costNum")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setBuyInfo(a,b)
a._data=b
a.label_name:setText(b.goodItem.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.goodItem.dbItem.quality)))
a.label_ownNum:setText(g.mainData.babelTowerBagData:getNumByTempId(b.goodItem.templateId))
a.label_today:setText(string.format(lang("world_team_15"),b:getCanBuyNum()))
a:addItemIcon(a._data.goodItem)
a._pageNavigator:regPageInfo(a:getBuyTimes(b),1)
a._pageNavigator:setCurrentPage(1)
local c=function(c)
a:setPriceStatus(b,c)
end
a._pageNavigator:addPageChangeCb(c)
a:setPriceStatus(b,1)
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=BabelTowerItemIcon:new()
a.itemIcon:setTemplateId(b.templateId,b.num,100)
a.image_icon:addChild(a.itemIcon)
end
function getBuyTimes(a,b)
local c=a:getBuyNums(b)
local d=b:getCanBuyNum()
if c<d then
return c
else
return d
end
end
function getBuyNums(a,b)
local c,d,e=b:getPrice()
local f,h=g.spendManager:checkIsEnoughByInfo(e,0,false)
return math.floor(h/d)
end
function setPriceStatus(a,b,c)
a.label_num:setText(c)
local d,e=b:getPrice()
a.label_costNum:setText(e*c)
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=function()a:shopBuy()end
b["Button_cancel"]=function()a:close()end
b["Button_add10"]=function(...)a:addTen()end
b["Button_reduce10"]=function(...)a:reduceTen()end
return b
end
_B(_M,"createTabSound",5108)
function shopBuy(a)
local b=a._pageNavigator:getCurrentPage()
a.proxy:shopBuy(a.npc_index,a._data,b)
a:close()
end
_B(_M,"addTen",3876,"reduceTen",3878,"dispose",224)
function getName(a)return g.panelNameConst.babelTowerShopBuy end end)
_R("game/modules/babelTower/shop/BabelTowerShopCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BabelTowerItemIcon=_RM"babelTower.item.BabelTowerItemIcon"
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_babelTower_shop_cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_gold")
a.lb_score=a.panel:getUIByName("Label_score")
a.lb_canBuy=a.panel:getUIByName("Label_4")
a.bt_buy=a.panel:getUIByName("Button_buy")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
_B(_M,"setCallBack",573)
function setData(a,b,c)a._data=b a:setCellInfo()end
function setCellInfo(a)
a.lb_name:setText(a._data.goodItem.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.goodItem.dbItem.quality)))
local b,c=a._data:getPrice()
a.img_gold:loadTexture(b)
a.lb_gold:setText(c)
a.lb_score:setText(a._data:getScore())
a.lb_canBuy:setText(string.format(lang("translate_1848"),a._data:getCanBuyNum()))
a:addItemIcon(a._data.goodItem)
if a._data:canBuy()then
a.bt_buy:setTouchEnabled(true)
g.util:shader(a.bt_buy,0)
else
a.bt_buy:setTouchEnabled(false)
g.util:shader(a.bt_buy,1)
end
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=BabelTowerItemIcon:new()
a.itemIcon:setTemplateId(b.templateId,b.num,80)
a.img_icon:addChild(a.itemIcon)
a.itemIcon:setAnchorPoint(ccp(0.5,0.5))
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(c,d)a:iconSelected(c,d,b)end)
end
_B(_M,"iconSelected",4825)
function item_selected(a)
if a._data:canBuy()then
a.callBack(a._data)
else
g.alertSuspend:showAlert(lang("boss_33"))
end
end
function createTabEvent(a)
local b={}
b["Button_buy"]=function()a:item_selected()end
return b
end
_B(_M,"createTabSound",1923)
function dispose(a)
a.callBack=nil
a._data=nil
super.dispose(a)
end end)
_R("game/modules/babelTower/shop/BabelTowerShopPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerShopProxy=_RM"babelTower.shop.BabelTowerShopProxy"
BabelTowerShopCell=_RM"babelTower.shop.BabelTowerShopCell"
function ctor(a,b,c)
super.ctor(a,b)
a.npc_data=c.npc_data
a.proxy=BabelTowerShopProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:_addNoter()
a:_initLayout()
a:_initListView()
a:_initData()
a.panelReady(a)
end
_B(_M,"_addNoter",1426,"_removeNoter",840)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_shop")
a:addWidget(a.panel)
a.listview=a.panel:getUIByName("ListView_shop")
a.panel_spine=a.panel:getUIByName("Panel_spine")
a.lb_type=a.panel:getUIByName("Label_type_des")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setBlackBg()
a._spine=g.spineSpriteManager:getLihuiSprite(a.npc_data.npc_dbItem.spine_id)
a._spine:setScale(a.npc_data.npc_dbItem.spine_scale)
a.panel_spine:addChild(a._spine)
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,125,0,1,454,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("BabelTowerShopCell")
if d~=nil then
return d
end
d=BabelTowerShopCell:new()
d:setCellType("BabelTowerShopCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function getShopData(a)
local b={}
for c,d in ipairsByKey(a.npc_data.shop_data)do
table.insert(b,d)
end
return b
end
function _initData(a)
a.lb_type:setText(a.npc_data.type_dbItem.des)
a._listViewAdapter:resetData(a:getShopData())
end
function _shopSelect(a,b)
local c,d,e=b:getPrice()
if not g.spendManager:checkIsEnoughByInfo(e,d,true)then return false end
local f=a.npc_data.index
if b:getCanBuyNum()>1 then
g.moduleManager.open(g.panelNameConst.babelTowerShopBuy,{npc_index=f,data=b})
else
a.proxy:shopBuy(f,b,1)
end
end
function _update(a)a:_initData()end
_B(_M,"createTabEvent",2748,"createTabSound",1920)
function dispose(a)
a:_removeNoter()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._spine then
a._spine:dispose()
a._spine=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.babelTowerShopPanel end end)
_R("game/modules/babelTower/shop/BabelTowerShopProxy",function(...) module(...,_SC"BaseProxy",_PS)
_B(_M,"ins",1867,"ctor",223,"essentialData",2457)
function shopBuy(a,b,c,d)
if not g.mainData.babelTowerData:checkInAct()then
g.alertSuspend:showAlert(lang("solo_not_begin"))
return
end
local e=g.mainData.babelTowerData.layer
local f=b
local h=c.goodItem.templateId
g.network:sendMsg("babeltowerShop.buy",function(b,e)a:onShopBuy(b,e,c,d)end,{e,f,h,d})
end
function onShopBuy(a,b,c,d,e)
d.buyNum=d.buyNum+e
g.mainData.babelTowerData:addScore(d:getScore()*e)
local f,h,i=d:getPrice()
g.spendManager:spendByInfo(i,h*e)
local j={100,d.goodItem.templateId,e}
AudioEngine.playEffectByID(428)
g.rewardListInfoManager:showInfo({j},nil,g.rewardListInfoManager.xinxianying)
sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_SCORE)
end
function getShopDataList(a,b)
local c=g.mainData.babelTowerData:getSweepShopInfo(b)
table.sort(c,function(a,b)
if a.record.quality>b.record.quality then return true end
if a.record.quality<b.record.quality then return false end
if a.id<b.id then return true end
return false
end)
return c
end
function csGetSweepShopInfo(a,b)
local c=g.mainData.babelTowerData:getSweepShopInfo()
if c and b then b()return end
g.network:sendMsg(g.netConst.CS_BABELTOWER_SHOP_GETINFO,function(a,c)
g.mainData.babelTowerData:initSweepShopData(a)
if b then b()end
end,{})
end
function parseDropsToTable(a,b)
local c={}
for d,e in pairs(b)do
table.insert(c,{g.priceTypeConst.BABEL_TOWER_ITEM,tonumber(d),e})
end
return c
end
function csBuySweepGoods(a,b,c,d)
if next(b)==nil then
g.alertSuspend:showAlert(lang("translate_2359"))
return
end
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then
return
end
g.network:sendMsg(g.netConst.CS_BABELTOWER_SHOP_BUYGOODS,function(e,f)
local h=0
for i,j in pairs(b)do
local k=g.databaseManager.babelTowerItemReader:getRowById(i)
h=h+k.integral*j
end
g.mainData.babelTowerData:addScore(h)
g.mainData.babelTowerData:buySweepGoodsSuccess(b)
local l=a:parseDropsToTable(b)
g.rewardManager:addRewardsByFixTb(l)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,c)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=l,isBabelTowerItem=true})
if d then d()end
end,{b})
end end)
_R("game/modules/babelTower/shop/BabelTowerSweepShopCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BabelTowerItemIcon=_RM"babelTower.item.BabelTowerItemIcon"
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_sweep_shop_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Image_slot=a.panel:getUIByName("Image_slot")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_own=a.panel:getUIByName("Label_own")
a.Image_select1=a.panel:getUIByName("Image_select1")
a.Image_selectBg=a.panel:getUIByName("Image_selectBg")
a.Label_costNum=a.panel:getUIByName("Label_costNum")
a.Label_buyNum=a.panel:getUIByName("Label_buyNum")
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
a.Image_select1:setVisible(false)
end
function setData(a,b,c)
super.setData(a,b,c)
a._goodsDto=b
a._index=c
a.Label_name:setText(a._goodsDto.record.name)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._goodsDto.record.quality)))
a.Label_buyNum:setText(string.format(lang("translate_2082"),a._goodsDto.canBuyNum))
a._buyNum=0
if a._goodsDto.canBuyNum>0 then
a._buyNum=1
end
a.Label_costNum:setText(a._buyNum)
a.Label_own:setText(a._goodsDto.hasNum)
if a._goodsDto.canBuyNum<1 then
a.Image_selectBg:setVisible(false)
a.Image_select1:setVisible(false)
else
a.Image_selectBg:setVisible(true)
a.Image_select1:setVisible(a.isSelectById(a._goodsDto.id))
end
a:addItemIcon()
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=BabelTowerItemIcon:new()
a.itemIcon:setTemplateId(a._goodsDto.id,1,80)
a.Image_slot:addChild(a.itemIcon)
a.itemIcon:setAnchorPoint(ccp(0,0))
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(c,d)a:iconSelected(c,d,b)end)
end
function iconSelected(a,b,c,d)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.bagTowerItemTip,{tid=a._goodsDto.id})
end
end
function _freshCost(a)
if a.isSelectById(a._goodsDto.id)then
a.buyNumChangeCb(a._goodsDto,a._buyNum)
end
end
function onButtonReduce(a,b)
if b>=a._buyNum then
a._buyNum=1
else
a._buyNum=a._buyNum-1
end
a._buyNum=math.min(a._buyNum,a._goodsDto.canBuyNum)
a._buyNum=math.max(a._buyNum,0)
a.Label_costNum:setText(a._buyNum)
a:_freshCost()
end
function onButtonAdd(a,b)
if b+a._buyNum>a._goodsDto.canBuyNum then
a._buyNum=a._goodsDto.canBuyNum
else
a._buyNum=a._buyNum+b
end
a.Label_costNum:setText(a._buyNum)
a:_freshCost()
end
function _selectBtn(a)
local b
local c=false
if a.isSelectById(a._goodsDto.id)then
a.Image_select1:setVisible(false)
b=0-a._buyNum
a.selectCb(a._goodsDto,nil)
else
a.Image_select1:setVisible(true)
b=a._buyNum-0
a.selectCb(a._goodsDto,a._buyNum)
end
end
function createTabEvent(a)
local b={}
b["Button_reduce500"]=function()a:onButtonReduce(10)end
b["Button_add500"]=function()a:onButtonAdd(10)end
b["Button_reduce"]=function()a:onButtonReduce(1)end
b["Button_add"]=function()a:onButtonAdd(1)end
b["Image_selectBg"]=function()a:_selectBtn()end
return b
end
function createTabSound(a)
local b={}
b["Button_reduce500"]=64
b["Button_add500"]=64
b["Button_reduce"]=64
b["Button_add"]=64
return b
end end)
_R("game/modules/babelTower/shop/BabelTowerSweepShopPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BabelTowerShopProxy=_RM"babelTower.shop.BabelTowerShopProxy"
BabelTowerSweepShopCell=_RM"babelTower.shop.BabelTowerSweepShopCell"
TabButtonList=_RU"TabButtonList"
function getName(a)return g.panelNameConst.babelTowerSweepShopPanel end
_B(_M,"dispose",972,"_removeNote",840)
function _addNote(a)regNotification(g.noteConst.BABEL_TOWER_BAG_DATA_CHANGE,a._fresPanel,a)end
function ctor(a)
super.ctor(a)
a._proxy=BabelTowerShopProxy:ins()
a:_initLayout()
a._selectTag={}
a._proxy:csGetSweepShopInfo(function()
a:_addNote()
a:_fresPanel()
a:setOutSideClose(true)
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_babelTower_sweep_shop")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_tag1=a.panel:getUIByName("Button_tag1")
a.Button_tag2=a.panel:getUIByName("Button_tag2")
a.Button_tag3=a.panel:getUIByName("Button_tag3")
a.Button_tag4=a.panel:getUIByName("Button_tag4")
a.ListView_show=a.panel:getUIByName("ListView_show")
a.Label_total_point=a.panel:getUIByName("Label_total_point")
a.Label_cost=a.panel:getUIByName("Label_cost")
a.Button_buy=a.panel:getUIByName("Button_buy")
a.Button_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,122,5,2,466,10)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a:_initButtons()
a._cost=0
end
function _cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("BabelTowerSweepShopCell")
if d~=nil then
return d
end
d=BabelTowerSweepShopCell:new()
d:setCellType("BabelTowerSweepShopCell")
d.buyNumChangeCb=function(b,c)a:_onCellNumChange(b,c)end
d.selectCb=function(b,c)a:_selectCb(b,c)end
d.isSelectById=function(b)return a:_isSelect(b)end
return d
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_tag1]=function()a:_onTabCallback(1)end
b[a.Button_tag2]=function()a:_onTabCallback(2)end
b[a.Button_tag3]=function()a:_onTabCallback(3)end
b[a.Button_tag4]=function()a:_onTabCallback(4)end
a.tabButtons:setButtons(b)
a._selectIdex=1
a.tabButtons:setDefaultSelect(a.Button_tag1)
end
function _onTabCallback(a,b)
Logger.showTrace("=========走这里了么")
a._selectIdex=b
a:_freshGoodsListView()
end
function _isSelect(a,b)
if a._selectTag[b]~=nil then
return true
end
return false
end
function _selectCb(a,b,c)a._selectTag[b.id]=c a:_freshScore()end
function _onCellNumChange(a,b,c)
if a._selectTag[b.id]~=nil then
a._selectTag[b.id]=c
end
a:_freshCost()
a:_freshScore()
end
function _fresPanel(a)
a:_freshGoodsListView()
a:_freshCost()
a:_freshScore()
end
function _freshGoodsListView(a)
local b=a._proxy:getShopDataList(a._selectIdex)
a._listViewAdapter:resetData(b)
end
function _freshCost(a)
a.Label_cost:setText(a._cost)
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,a._cost,false)then
a.Label_cost:setColor(ccc3(255,200,92))
else
a.Label_cost:setColor(ccc3(255,30,30))
end
end
function _freshScore(a)
local b=0
local c=0
if a._selectTag then
for d,e in pairs(a._selectTag)do
local f=g.databaseManager.babelTowerItemReader:getRowById(d)
b=b+f.integral*e
local h=f.price[1]
c=c+h[3]*e
end
end
a.Label_total_point:setText(b)
a._cost=c
a.Label_cost:setText(a._cost)
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,a._cost,false)then
a.Label_cost:setColor(ccc3(255,200,92))
else
a.Label_cost:setColor(ccc3(255,30,30))
end
end
function quickBuy(a)
local b=a._selectTag
local c=a._cost
a._proxy:csBuySweepGoods(b,c,function()
a._selectTag={}
a._cost=0
end)
end
function createTabEvent(a)
local b={}
b["Button_buy"]=function()a:quickBuy()end
b["Button_back"]=function()a:close()end
return b
end
_B(_M,"createTabSound",1924) end)
_R("game/modules/babelTower/shop/item/BabelTowerShopItem",function(...) module(...,seeall("lib.Class"),_PS)
BabelTowerItem=_RM"babelTower.item.BabelTowerItem"
_B(_M,"ctor",950)
function initData(a,b,c)
a.buyNum=c
a.goodItem=BabelTowerItem:new()
a.goodItem:initData(b,1)
end
function getScore(a)return a.goodItem.dbItem.integral end
function getPrice(a)
local b=a.goodItem.dbItem.price[1]
local c=g.priceIconFactory:getPriceIconPath(b[1])
return c,b[3],b[1],b
end
function canBuy(a)return a:getMaxBuyNum()-a.buyNum>0 end
function getCanBuyNum(a)return a:getMaxBuyNum()-a.buyNum end
function getMaxBuyNum(a)
local b=g.mainData.babelTowerData.layer
local c=g.databaseManager.babelTowerConfigReader:getRowById(b)
return c["shop_number"][2]
end end)
