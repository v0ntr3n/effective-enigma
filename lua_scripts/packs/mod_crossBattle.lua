local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/crossBattle/CrossBattleBuyPanel",function(...)module(
...,_SU"BasePanel",_PS)PageNavigator=_RU"PageNavigatorUI"CrossBattleProxy=_RM"crossBattle.CrossBattleProxy"function ctor(a,b,
c)super.ctor(a)a._proxy=CrossBattleProxy:ins()a.tobuy=1 a:init()end _B(_M,"init",152)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_cross_battle_buy")a.label_title=a.panel:getUIByName("Label_title")a.label_name=a.panel:getUIByName(
"Label_name")a.label_name:setText(lang("challenge_times"))a.label_ownNum=a.panel:getUIByName("Label_ownNum")a.label_num=a.
panel:getUIByName("Label_num")a.label_today=a.panel:getUIByName("Label_todayNum")a.Button_reduce=a.panel:getUIByName(
"Button_reduce")a.Button_reduce10=a.panel:getUIByName("Button_reduce10")a.Button_add=a.panel:getUIByName("Button_add")a.
Button_add10=a.panel:getUIByName("Button_add10")a.img_gold=a.panel:getUIByName("Image_gold")a.label_costNum=a.panel:
getUIByName("Label_costNum")a.bt_confirm=a.panel:getUIByName("Button_confirm")a.bt_cancel=a.panel:getUIByName("Button_cancel"
)g.util.addLabelStroke(a.label_name,ccc3(0,0,0))a.label_num:setText("1")g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,
0x06))a:setOutSideClose(true)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:updateLayer()end function updateLayer(a)local cd=g.mainData and g.mainData.crossBattleData local mc=(cd and cd:getMaxChallenge())or 0 local ba=(cd and cd:getBoughtAttackNum())or 0 a.canBuy=math.max(0,mc-ba)a.haveNum=(cd and cd:getAtkNum())or 0 a.price=(cd and cd:getChallengePrice(a.tobuy))or 0 if not a:checkGoldNumFull(a.price)then a.label_costNum:setColor(ccc3(0xff,0x1e,0x1e))else a.
label_costNum:setColor(ccc3(0xff,0xf8,0xd0))end a.label_costNum:setText(a.price)a.label_today:setText(string.format(lang(
"world_team_15"),a.canBuy))a.label_num:setText(a.tobuy)a.label_ownNum:setText(a.haveNum)end function createTabEvent(a)local b
={}b["Button_confirm"]=function()a:buy()end b["Button_cancel"]=function()a:close()end b["Button_add"]=function(...)a:add(1)
end b["Button_reduce"]=function(...)a:add(-1)end b["Button_add10"]=function(...)a:add(10)end b["Button_reduce10"]=function(
...)a:add(-10)end return b end function createTabSound(a)local b={}b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_add"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce"]=g
.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce10"]=g.soundConst.
SOUND_BAG_OPEN_GRID_BTN return b end function add(a,b)local cd=g.mainData and g.mainData.crossBattleData local c=math.max(0,((cd and cd:getMaxChallenge())or 0)-((cd and cd:getBoughtAttackNum())or 0))local d=a.tobuy+b if d>c then d=c elseif d<=1 then d=1 end a.tobuy=d a:updateLayer()end
function buy(a)a._proxy:buyAttackNum(a.price,a.tobuy)a:close()end _B(_M,"checkGoldNumFull",1263,"dispose",1023)function
getName(a)return g.panelNameConst.crossBattleBuyPanel end end)_R("game/modules/crossBattle/CrossBattleProxy",function(...
)module(...,_SC"BaseProxy",_PS)CrossBattleConst=_RC"CrossBattleConst"fightProxy=require"game.battle.fight.FightProxy":ins()
FormationProxy=_RM"formation.FormationProxy"HeroFormationInfo=_RS"heroOther.HeroFormationInfo"CopyAccountDto=_RS
"copy.CopyAccountDto"_B(_M,"ins",951)function ctor(a)super.ctor(a)a.angry_flag=0 if a:getCanJumpFight()then a._is_jump_fight=
true end end _B(_M,"_moduleRequestMethodName",3,"_moduleRequestArgs",37)function essentialData(a)return{g.mainData.bagData,g.
mainData.crossBattleData}end _B(_M,"parseData",36,"checkGoldNumFull",1263)function enterCrossBattle(a)g.moduleManager.open(g.
sceneNameConst.crossBattleScene,nil,true)end function setIsJumpFight(a,b)a._is_jump_fight=b end function getIsJumpFight(a)
return a._is_jump_fight end function getIsShowWinBoxReward(a,b)local c=g.databaseManager.crossBattleConfigReader:getRowById(1
)local d=c.all_win_condition if g.mainData.userdata.level>=d then return true else if b then g.alertSuspend:showAlert(string.
format(lang"translate_1452",d))end end end _B(_M,"getCanJumpFight",102)function checkCanGetWinBoxReward(a)if not a:
getIsShowWinBoxReward()then return false,0 end local b=false local c=0 local d=g.mainData.crossBattleData:getEnemy()if d then
for e,f in pairs(d)do if f.defeat then c=c+1 end end if c==3 then b=true end end return b,c end function refresh(a,b,c)if not
a:checkGoldNumFull(b)then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"qw_1",tip2=lang"qw_2"})return
end g.network:sendMsg(g.netConst.CS_CROSSBATTLE_REFRESH_ENEMY,function(d)a:_refreshCb(d,c,b)end)end function _refreshCb(a,b,c
,d)AudioEngine.playEffectByID(g.soundConst.SOUND_CROSS_BATTLE_REFRESH)g.mainData.crossBattleData:addBoughtRefresh()g.mainData
.userdata:delGoldRecharge(d)g.mainData.crossBattleData:resetEnemy(b)sendNotification(g.noteConst.NOTE_CROSSBATTLE_REFRESH)end
function buyAttackNum(a,b,c)if not a:checkGoldNumFull(b)then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=
lang"qw_1",tip2=lang"qw_2"})return end g.network:sendMsg(g.netConst.CS_CROSSBATTLE_BUY_ATTACK,function(d)a:_buyAttackNumCb(d,
cb,b,c)end,{c})end function _buyAttackNumCb(a,b,c,d,e)g.mainData.userdata:delGoldRecharge(d)g.mainData.crossBattleData:
updateAttackNum(e)g.mainData.crossBattleData:updateBoughtAttackNum(e)sendNotification(g.noteConst.NOTE_CROSSBATTLE_BUYATK)end
function receiveBox(a,b,c,d)g.network:sendMsg(g.netConst.CS_CROSSBATTLE_RECEIVEBOX,function(e)a:_receiveBoxCb(e,b,c,d)end,{c}
)end function _receiveBoxCb(a,b,c,d,e)g.mainData.crossBattleData:receiveBox(e)if c then c()end sendNotification(g.noteConst.
NOTE_CROSSBATTLE_BOX_SUCESS)g.mainData.crossBattleData:resetRedPoint()end function autoAttack(a,b)g.mainData.crossBattleData:
decAtkNum()if g.mainData.crossBattleData:getAngry()==1 then g.mainData.crossBattleData.is_angry=0 end g.network:sendMsg(g.
netConst.CS_CROSSBATTLE_ATTACK,function(c)a:_autoAttackCb(c,b)end,{b})end function _autoAttackCb(a,b,c)c=c+1 local d=g.
mainData.crossBattleData:getEnemy()local e=d[c]local f=g.mainData.userdata local h={myInfo={name=f.uname,quality=g.mainData.
herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=f.utid},oppoInfo={name=e.uname,quality
=e.quality,fc=e.max_fight_force,htid=e.utid}}b.myFightData=h b.formationInfo={myInfo=h.myInfo,oppoInfo=h.oppoInfo,formation=b
.formation}if b.win then local i=CopyAccountDto:new()i.type=CopyAccountDto.TYPE_WORLD_CROSS_BATTLE i.resource={{g.
priceTypeConst.CROSS_COIN,0,b.score}}i.formationInfo=b.formationInfo i.isHideShowData=true i.auto_close=true i.
delay_close_time=.2 i.cancelCb=function()g.mainData.crossBattleData:setAuto(false)end i.backCb=function()g.moduleManager.
close(g.panelNameConst.copySuccessPanel)local b=a:getIsShowWinBoxReward()local c,d=a:checkCanGetWinBoxReward()local e=g.
mainData.crossBattleData:getAuto()if b and c then a:sendGetWinBox(function()local b=a._call_back if b then b()end end,e)else
if g.mainData.crossBattleData:getAuto()then sendNotification(g.noteConst.NOTE_CROSSBATTLE_AUTO_ATK)end end end g.
moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=i})else g.mainData.crossBattleData:setAuto(false)local j=
CopyAccountDto:new()j.type=CopyAccountDto.TYPE_WORLD_CROSS_BATTLE j.resource={{g.priceTypeConst.CROSS_COIN,0,b.score}}j.
formationInfo=b.formationInfo j.isHideReplay=true j.isHideShowData=true j.backCb=function()g.moduleManager.close(g.
panelNameConst.copyFailPanel)end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=j})end if b.win==true then g.
mainData.crossBattleData:setEnemyDefeat(c)g.mainData.crossBattleData:win()end if b.enemies~=nil and next(b.enemies)then g.
mainData.crossBattleData:resetEnemy(b.enemies)end g.mainData.crossBattleData:addJiFen(b.score)g.mainData.userdata:
addCrossBattleCoin(b.score)g.mainData.crossBattleData:resetRedPoint()sendNotification(g.noteConst.
NOTE_CROSSBATTLE_STATE_CHANGE)end function attack(a,b)g.mainData.crossBattleData:decAtkNum()if g.mainData.crossBattleData:
getAngry()==1 then g.mainData.crossBattleData.is_angry=0 end g.network:sendMsg(g.netConst.CS_CROSSBATTLE_ATTACK,function(c)a:
_attackCb(c,b)end,{b})end function _attackCb(a,b,c)c=c+1 local d=g.mainData.crossBattleData:getEnemy()local e=d[c]local f=g.
mainData.userdata local h={myInfo={name=f.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.
heroFormationData:getFc(),htid=f.utid},oppoInfo={name=e.uname,quality=e.quality,fc=e.max_fight_force,htid=e.utid}}b.
myFightData=h b.formationInfo={myInfo=h.myInfo,oppoInfo=h.oppoInfo,formation=b.formation}if a._is_jump_fight then if b.win
then local i=CopyAccountDto:new()i.type=CopyAccountDto.TYPE_WORLD_CROSS_BATTLE i.resource={{g.priceTypeConst.CROSS_COIN,0,b.
score}}i.formationInfo=b.formationInfo i.isHideShowData=true i.backCb=function()g.moduleManager.close(g.panelNameConst.
copySuccessPanel)local b=a:getIsShowWinBoxReward()local c,d=a:checkCanGetWinBoxReward()if b and c then a:sendGetWinBox(
function()local b=a._call_back if b then b()end end)end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=i})
else local j=CopyAccountDto:new()j.type=CopyAccountDto.TYPE_WORLD_CROSS_BATTLE j.resource={{g.priceTypeConst.CROSS_COIN,0,b.
score}}j.formationInfo=b.formationInfo j.isHideReplay=true j.isHideShowData=true j.backCb=function()g.moduleManager.close(g.
panelNameConst.copyFailPanel)end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=j})end else g.battleManager:
creatFight(g.fightConst.CROSS_BATTLE_FIGHT,{data=b})end if b.win==true then g.mainData.crossBattleData:setEnemyDefeat(c)g.
mainData.crossBattleData:win()end if b.enemies~=nil and next(b.enemies)then g.mainData.crossBattleData:resetEnemy(b.enemies)
end g.mainData.crossBattleData:addJiFen(b.score)g.mainData.userdata:addCrossBattleCoin(b.score)g.mainData.crossBattleData:
resetRedPoint()if a._is_jump_fight then sendNotification(g.noteConst.NOTE_CROSSBATTLE_STATE_CHANGE)end end function angry(a)
local b=true if g.mainData.crossBattleData:getAngry()==1 then g.alertSuspend:showAlert(lang"translate_1181")return end local
c=g.mainData.crossBattleData:getAngryPrice()if not a:checkGoldNumFull(c)then g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,{tip1=lang"qw_1",tip2=lang"qw_2"})return end if a.angry_flag==1 then g.network:sendMsg(g.netConst.
CS_CROSSBATTLE_ANGRY,function(b)a:_angryCb(b,c)end,{b})else local d=function()g.network:sendMsg(g.netConst.
CS_CROSSBATTLE_ANGRY,function(b)a:_angryCb(b,c)end,{b})end local e=string.format(lang"translate_1182",c)local f=string.
format(lang"translate_1183")local h={sureCb=d,tip1=e,tip2=f,spendNum=c,title=lang"friend_20",alertType=1}g.moduleManager.
open(g.panelNameConst.spendGoldPanel,h)end end function _angryCb(a,b,c)g.mainData.crossBattleData:changeAngry()g.mainData.
crossBattleData:addAngryedNum()g.mainData.userdata:delGoldRecharge(c)sendNotification(g.noteConst.
NOTE_CROSSBATTLE_ANGRY_CHANGE)end function getFormation(a,b)local c,d,e=b.server_id,b.pid,b.uid g.network:sendMsg(g.netConst.
CS_CROSSBATTLE_GETFORMATION,function(b,c)a:onGetFormation(b,c,callback)end,{c,d,e})end function onGetFormation(a,b,c,d)local
e=HeroFormationInfo:new()e:init(b)FormationProxy:ins().heroFormationInfo=e g.moduleManager.open(g.sceneNameConst.
formationSceneOther,nil,true)if d then d()end end function sendGetWinBox(a,b,c)if not a:checkCanGetWinBoxReward()then g.
alertSuspend:showAlert(lang"translate_1454")return end g.network:sendMsg(g.netConst.CS_CROSSBATTLE_RECEIVE_BOX,function(d,e)a
:onSuccessGetWinBox(d,b,c)end,{})end function onSuccessGetWinBox(a,b,c,d)if not b then return end local e=g.databaseManager.
crossBattleConfigReader:getRowById(1)local f={}local h=e.all_win_box f.items=h f.auto_close=d f.close_time=.2 g.moduleManager
.open(g.panelNameConst.gainItemListInfoPanel,f)g.rewardManager:addRewardsByFixTb(h,false)if b.enemies~=nil and next(b.enemies
)then g.mainData.crossBattleData:resetEnemy(b.enemies)end if c then c()end sendNotification(g.noteConst.
NOTE_CROSSBATTLE_REFRESH)if g.mainData.crossBattleData:getAuto()then sendNotification(g.noteConst.NOTE_CROSSBATTLE_AUTO_ATK)
end end function getRefreshSureTag(a)return a._refresh_sure_tag end function setRefreshSureTag(a,b)a._refresh_sure_tag=b end
end)_R("game/modules/crossBattle/CrossBattleRewardPanel",function(...)module(...,_SU"BasePanel",_PS)CrossBattleProxy=_RM
"crossBattle.CrossBattleProxy"DropItemCell=_RM"copy.common.DropItemCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c["data"]a.idx=c["idx"]a._proxy=CrossBattleProxy:ins()a
:_initLayout()a:setOutSideClose(true)a:addNoter()end _B(_M,"addNoter",2,"removeNoter",2)function _initLayout(a)a._panel=g.
baseJsonUI:new("UI_cuplicateBoxReward")a:addWidget(a._panel)a._panel:addEvent(a:_createEventTab())a._panel:
addTouchBeginSoundMap(a:_createTabSound())a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100,27)local b=a._data.reward a:
_initItemContainer(a._panel:getUIByName("Panel_mid"))if#b>4 then a._listViewWithBaseCellAdapter:resetData(b)else a:
_setItemContainerData(b)a._listViewWithBaseCellAdapter:resetData({})end local c=a._data.need_num a._numLbl=a._panel:
getUIByName("Label_choujiangNum")a._numLbl:setText(c)local d=a._panel:getUIByName("Label_title")d:setText(lang("qw_41"))g.
util.addLabelStroke(d,ccc3(0x2d,0x1a,0x08))a._panel:getUIByName("Panel_strongh2"):setVisible(false)a._panel:getUIByName(
"Panel_choujiang"):setVisible(true)a._panel:getUIByName("Label_jfiendadao"):setText(lang("qw_42"))local e=a._panel:
getUIByName("Button_confirm")e:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)if a._data.state==-1 then local f=ImageView:
create()f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))f:setScale(0.75)e:
setVisible(false)__gclientPlaceSiblingAt(e,f)a._numLbl:setColor(ccc3(0,255,
0))else if a._data.state==1 then e:setTouchEnabled(true)a._numLbl:setColor(ccc3(0,255,0))g.util:shader(e,0)else e:
setTouchEnabled(false)a._numLbl:setColor(ccc3(255,0,0))g.util:shader(e,1)end end end _B(_M,"_setItemContainerData",7517,
"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933)function _getReward(a)local b=function()g.
rewardManager:addRewardsByFixTb(a._data.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._data.
reward)a:close()end a._proxy:receiveBox(b,a._data.need_num,a.idx)end function getName(a)return g.panelNameConst.
crossBattleRewardPanel end _B(_M,"dispose",1025)end)_R("game/modules/crossBattle/CrossBattleScene",function(...)module(...,
_SU"BaseScene",_PS)CrossBattleProxy=_RM"crossBattle.CrossBattleProxy"UIEffectUtil=_RU"UIEffectUtil"CrossBattleConst=_RC
"CrossBattleConst"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"FormationProxy=_RM"formation.FormationProxy"
baoxiangTX_A="common/baoxiangTX_A"baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"baoxiangTX_A_2=
"common/baoxiangTX_A_2"function removeNoter(a)removeNotification(g.noteConst.NOTE_CROSSBATTLE_REFRESH,a)removeNotification(g.
noteConst.NOTE_CROSSBATTLE_BOX_SUCESS,a)removeNotification(g.noteConst.NOTE_CROSSBATTLE_BUYATK,a)removeNotification(g.
noteConst.NOTE_CROSSBATTLE_ANGRY_CHANGE,a)removeNotification(g.noteConst.NOTE_CROSSBATTLE_PASS_DAY,a)removeNotification(g.
noteConst.NOTE_CROSSBATTLE_STATE_CHANGE,a)removeNotification(g.noteConst.NOTE_CROSSBATTLE_AUTO_ATK,a)end function addNoter(a
)regNotification(g.noteConst.NOTE_CROSSBATTLE_REFRESH,a.updateEnemy,a)regNotification(g.noteConst.NOTE_CROSSBATTLE_BOX_SUCESS
,a.updateBox,a)regNotification(g.noteConst.NOTE_CROSSBATTLE_BUYATK,a.updateAtkNum,a)regNotification(g.noteConst.
NOTE_CROSSBATTLE_ANGRY_CHANGE,a.updateAngry,a)regNotification(g.noteConst.NOTE_CROSSBATTLE_PASS_DAY,a.passDay,a
)regNotification(g.noteConst.NOTE_CROSSBATTLE_STATE_CHANGE,a.updateState,a)regNotification(g.noteConst.
NOTE_CROSSBATTLE_AUTO_ATK,a.autoAtkHandler,a)end function ctor(a,b)super.ctor(a,b)a._proxy=CrossBattleProxy:ins()a._armature=
{}a._armature_down={}end function dispose(a)if a._cd_timer then g.timerManager:removeTimer(a._cd_timer)end a.arm_angry=nil g.
mainData.crossBattleData:setAuto(false)for b=1,4 do if a._armature[b]then a._armature[b]:removeFromParentAndCleanup(true)a.
_armature[b]=nil end if a._armature_down[b]then a._armature_down[b]:removeFromParentAndCleanup(true)a._armature_down[b]=nil
end end if a.tb_arm then for k,v in pairs(a.tb_arm)do if v and not tolua.isnull(v)then if v.dispose then v:dispose()end v:removeFromParentAndCleanup(true)end a.tb_arm[k]=nil end end if a._resourcesUI and not tolua.isnull(a._resourcesUI)then if a._resourcesUI.dispose then a._resourcesUI:dispose()end a._resourcesUI:removeFromParentAndCleanup(true)end a._resourcesUI=nil a:removeRes()a.arm_btn_normal=nil a.arm_btn_angry=nil a:removeNoter()super.dispose(a)end _B(_M,"enterShow",2988)
function loadRes(a)g.assetManager:loadRes(baoxiangTX_A)g.assetManager:loadRes(baoxiangTX)g.assetManager:loadRes(
baoxiangTX_A_1)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes("common/biwukuangnuTX_bg")g.assetManager:loadRes(
"common/kuangnutubiaoTX")end function removeRes(a)g.assetManager:removeRes(baoxiangTX_A)g.assetManager:removeRes(baoxiangTX)g
.assetManager:removeRes(baoxiangTX_A_1)g.assetManager:removeRes(baoxiangTX_A_2)g.assetManager:removeRes(
"common/biwukuangnuTX_bg")g.assetManager:removeRes("common/kuangnutubiaoTX")end function dataReady(a)a.is_angry=g.mainData.
crossBattleData:getAngry()Logger.showInfo("当前状态--%s--%s",a.state,a.sec)a:loadRes()a.tb_arm={}a:_initUI()a:addNoter()a
:sceneReady()end function _initUI(a)a._panel=g.baseJsonUI:new("UI_cross_battle_main")a:addWidget(a._panel)a.tb_enemy={a.
_panel:getUIByName("Panel_enemy2"),a._panel:getUIByName("Panel_enemy1"),a._panel:getUIByName("Panel_enemy3")}a.tb_name={a.
_panel:getUIByName("Label_name2"),a._panel:getUIByName("Label_name1"),a._panel:getUIByName("Label_name3")}a.tb_fc={a._panel:
getUIByName("Label_battle2"),a._panel:getUIByName("Label_battle1"),a._panel:getUIByName("Label_battle3")}a.tb_score={a._panel
:getUIByName("Label_score2"),a._panel:getUIByName("Label_score1"),a._panel:getUIByName("Label_score3")}a.tb_touch_pl={a.
_panel:getUIByName("Panel_tap2"),a._panel:getUIByName("Panel_tap1"),a._panel:getUIByName("Panel_tap3")}a.tb_jibai={a._panel:
getUIByName("Image_dead2"),a._panel:getUIByName("Image_dead1"),a._panel:getUIByName("Image_dead3")}a.tb_scan={a._panel:
getUIByName("Button_scan1"),a._panel:getUIByName("Button_scan2"),a._panel:getUIByName("Button_scan3")}a.tb_rank={a._panel:
getUIByName("Image_rank1"),a._panel:getUIByName("Image_rank2"),a._panel:getUIByName("Image_rank3")}a.tb_huode={a._panel:
getUIByName("Label_kehuode2"),a._panel:getUIByName("Label_kehuode1"),a._panel:getUIByName("Label_kehuode3")}a.tb_imgenemy={a.
_panel:getUIByName("Image_enemy2"),a._panel:getUIByName("Image_enemy1"),a._panel:getUIByName("Image_enemy3")}a.img_bg=a.
_panel:getUIByName("Image_bg")a.pos_x=a.img_bg:getPositionX()a.pos_y=a.img_bg:getPositionY()a.tfd_winnum=a._panel:
getUIByName("Label_win")a.tfd_refresh_cost=a._panel:getUIByName("Label_gold")a.tfd_angry_cost=a._panel:getUIByName(
"Label_anger_cost")a.img_cost=a._panel:getUIByName("Image_gold")a.tfd_free=a._panel:getUIByName("Label_mianfei")a.img_rank1=a
._panel:getUIByName("Image_rank1")a.img_rank2=a._panel:getUIByName("Image_rank2")a.img_rank3=a._panel:getUIByName(
"Image_rank3")a._panel:getUIByName("Button_refresh"):enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)a._panel:getUIByName(
"Button_fast_battle"):enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)a.progress_goal=a._panel:getUIByName("ProgressBar_box")a.
tfd_atk_num=a._panel:getUIByName("Label_tiaozhancishu")a.tfd_time=a._panel:getUIByName("Label_tiaozhan_0")a.tfd_angry=a.
_panel:getUIByName("Label_kuangnu")a.pl_angry=a._panel:getUIByName("Panel_kuangnu")g.util.addLabelStrokeHex(a.
tfd_refresh_cost,"000000")g.util.addLabelStrokeHex(a.tfd_angry_cost,"000000")g.util.addLabelStrokeHex(a.tfd_angry,"000000")g.
util.addLabelStrokeHex(a.tfd_free,"000000")a._panel:addTouchBeginSoundMap(a:createTabSound())a._panel:addEvent(a:
createTabEvent())for b=1,#(a.tb_score)do g.util.addLabelStrokeHex(a.tb_name[b],"000000")g.util.addLabelStrokeHex(a.tb_score[b
],"000000")g.util.addLabelStrokeHex(a.tb_fc[b],"000000")g.util.addLabelStrokeHex(a._panel:getUIByName("Label_kehuode"..b),
"000000")end a._boxBtn1=a._panel:getUIByName("Button_box1")a._boxBtn2=a._panel:getUIByName("Button_box2")a._boxBtn3=a._panel:
getUIByName("Button_box3")a._boxBtn4=a._panel:getUIByName("Button_box4")a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a._boxBtn3,a.
_boxBtn4}a.pl_battle=a._panel:getUIByName("Panel_hide")a.pl_battle_top=a._panel:getUIByName("Panel_hide2")a.btn_buzhen=a.
_panel:getUIByName("Button_formation")a.pl_hide=a._panel:getUIByName("Image_notOpen")a._img_win_box=a._panel:getUIByName(
"Image_winBox")a._lb_win_box=a._panel:getUIByName("Label_num")g.util.addLabelStroke(a._lb_win_box)local function c(b,c)
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.
SOUND_SELECTED)end if c==CHECKBOX_STATE_EVENT_SELECTED then if a._proxy:getCanJumpFight(true)then a._proxy:setIsJumpFight(
true)else a._check_jump:setSelectedState(false)end elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a._proxy:setIsJumpFight(
false)end end a._check_jump=a._panel:getUIByName("CheckBox_choose")a._check_jump:addEventListenerCheckBox(c)a._check_jump:
setSelectedState(a._proxy:getIsJumpFight())a:updateState()end function updateState(a)a.state,a.sec=g.mainData.crossBattleData
:mainCheckState()if a.state==CrossBattleConst.STATE_BATTLE then a.box_info=g.mainData.crossBattleData:getRewardInfo()or{}a.
_max_num=(#a.box_info>0 and a.box_info[#a.box_info]["need_num"])or 1 a:initBtns()a:updateEnemy()a:updateBox()a:updateAtkNum()a:updateAngry()a:
initResources()a.pl_battle:setVisible(true)a.pl_hide:setVisible(false)a.pl_battle_top:setVisible(true)a.img_rank1:setVisible(
false)a.img_rank2:setVisible(false)a.img_rank3:setVisible(false)a.btn_buzhen:setVisible(true)else a:updateEnemyHero()a.
pl_battle:setVisible(false)a.pl_hide:setVisible(true)a.pl_battle_top:setVisible(false)a.img_rank1:setVisible(true)a.img_rank2
:setVisible(true)a.img_rank3:setVisible(true)a.btn_buzhen:setVisible(false)end local b,c=g.mainData.crossBattleData:
getOpenStr()a._panel:getUIByName("Label_time"):setText(string.format(lang("qw_43"),b,c))a:initTimer()end function
initResources(a)if a._resourcesUI and not tolua.isnull(a._resourcesUI)then return end a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo({g.priceTypeConst.CROSS_COIN,g.
priceTypeConst.GOLD})a:addChild(a._resourcesUI)end function updateEnemy(a)local b=g.mainData.crossBattleData:getRefreshPrice(
)a.tfd_refresh_cost:setVisible(not(b<=0))a.img_cost:setVisible(not(b<=0))a.tfd_free:setVisible(b<=0)a.tfd_refresh_cost:
setText(b)a:updateEnemyHero()a:updateWinBox()if g.mainData.crossBattleData:getAuto()then local c=1 end end function
updateEnemyHero(a)local b=g.mainData.crossBattleData:getEnemy()for c,d in pairs(a.tb_enemy)do if b[c]==nil then a:
setHeroTipsHeroVisible(c,false)else a:setHeroTipsHeroVisible(c,true)if a.tb_arm[c]~=nil then a.tb_arm[c]:dispose()a.tb_arm[c]
:removeFromParentAndCleanup(true)a.tb_arm[c]=nil end local e=b[c]local f=g.databaseManager.heroReader:getInfoById(e.utid)
local h=nil local i=f["sex"]if e.dressid then local j=g.databaseManager.fashionReader:getRowById(e.dressid)h=j["lihui_id"][i]
else h=f["lh_id"]end local k=g.spineSpriteManager:getLihuiSprite(h)k:setScale(0.7)k:setPositionY(-50)a.tb_enemy[c]:addChild(k
)a.tb_arm[c]=k a.tb_score[c]:setText(lang("world_team_1")..g.mainData.crossBattleData:getJifen(c))a.tb_name[c]:setText(e.
server_name.."."..e.uname)local l=ccc3(g.qualityColourConst.getColourByQualityId(e["quality"]))a.tb_name[c]:setColor(l)a.
tb_fc[c]:setText(e.max_fight_force)if e.defeat==true then a.tb_jibai[c]:setVisible(true)k:setGray(1)a.tb_touch_pl[c]:
setTouchEnabled(false)else a.tb_jibai[c]:setVisible(false)k:setGray(0)a.tb_touch_pl[c]:setTouchEnabled(true)end end end end
function updateWinBox(a)local b=a._proxy:getIsShowWinBoxReward()a._img_win_box:setVisible(b)if a._win_box_armature_up then a.
_win_box_armature_up:removeFromParentAndCleanup(true)end a._win_box_armature_up=nil if a._win_box_armature_down then a.
_win_box_armature_down:removeFromParentAndCleanup(true)end a._win_box_armature_down=nil if b then local c,d=a._proxy:
checkCanGetWinBoxReward()local e="public_box_zhanshen_close"if c then e="public_box_zhanshen_full"a._win_box_armature_up=
UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._img_win_box)a._win_box_armature_down=UIEffectUtil:playArmature(
"baoxiangTX_A_2",nil,ccp(0,0),1,a._img_win_box,-999)end e=string.format("%s%s.png",g.resPathConst.PublicSourceBox,e)a.
_img_win_box:loadTexture(e)a._lb_win_box:setText(string.format("(%s/3)",d))g.util:shader(a._img_win_box,0)else local f=g.
databaseManager.crossBattleConfigReader:getRowById(1)local h=f["all_win_condition"]local i=false if g.mainData.userdata.level
+5>=h then i=true g.util:shader(a._img_win_box,1)end a._img_win_box:setVisible(i)end end function setHeroTipsHeroVisible(a,b,
c)a.tb_enemy[b]:setVisible(c)a.tb_name[b]:setVisible(c)a.tb_fc[b]:setVisible(c)a.tb_score[b]:setVisible(c)a.tb_touch_pl[b]:
setVisible(c)a.tb_jibai[b]:setVisible(c)a.tb_scan[b]:setVisible(c)a.tb_huode[b]:setVisible(c)a.tb_imgenemy[b]:setVisible(c)
end function updateBox(a)local b=g.mainData.crossBattleData:getWinNum()a.tfd_winnum:setText(g.mainData.crossBattleData:
getWinNum())a.progress_goal:setPercent(b/a._max_num*100)a:resetBtn()end function updateAngry(a)a.is_angry=g.mainData.
crossBattleData:getAngry()if a.arm_angry==nil then a.arm_angry=g.uiEffectUtil:playArmature("biwukuangnuTX_bg",nil,ccp(g.
config.fixSize.width/2,g.config.fixSize.height/2),0,a._panel,60,nil)end if a.arm_btn_normal==nil then a.arm_btn_normal=g.
uiEffectUtil:playArmature("kuangnutubiaoTX",nil,ccp(50,50),0,a.pl_angry,60,nil)end a.tfd_angry_cost:setText(g.mainData.
crossBattleData:getAngryPrice())Logger.showInfo("self.is_angry--%s",a.is_angry)if a.is_angry==1 then AudioEngine.
playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_VS)a.arm_angry:setVisible(true)a.tfd_angry:setVisible(true)local b=a.
arm_btn_normal:getAnimation()b:play("kuangnutubiaoTX_bao",-1,-1,0)else a.arm_angry:setVisible(false)a.tfd_angry:setVisible(
false)local c=a.arm_btn_normal:getAnimation()c:play("kuangnutubiaoTX",-1,-1,0)a.img_bg:setPosition(ccp(a.pos_x,a.pos_y))end
if a.state~=CrossBattleConst.STATE_BATTLE then a.arm_angry:setVisible(false)end end function updateAtkNum(a)a.tfd_atk_num:
setText(g.mainData.crossBattleData:getAtkNum())end function passDay(a)a:updateState()end function winBoxHandler(a)if a._proxy
:getIsShowWinBoxReward(true)then g.moduleManager.open(g.panelNameConst.crossBattleWinBoxPanel)end end function
createTabEvent(a)local b={}b["Button_refresh"]=function()a:refreshHanlder()end b["Button_back"]=function()g.moduleManager.
backScene()end b["Button_plus"]=function()a:buyAtkHanlder()end b["Button_box1"]=function()a:openBox(1)end b["Button_box2"]=
function()a:openBox(2)end b["Button_box3"]=function()a:openBox(3)end b["Button_box4"]=function()a:openBox(4)end b[
"Panel_tap1"]=function()a:atkHanlder(1)end b["Panel_tap2"]=function()a:atkHanlder(0)end b["Panel_tap3"]=function()a:
atkHanlder(2)end b["Button_scan1"]=function()a:scanHanlder(0)end b["Button_scan2"]=function()a:scanHanlder(1)end b[
"Button_scan3"]=function()a:scanHanlder(2)end b["Panel_kuangnu"]=function()a:angryHanlder()end b["Button_rank"]=function()a:
rankHanlder()end b["Button_shop"]=function()a:shopHanlder()end b["Button_explain"]=function()g.moduleManager.open(g.
panelNameConst.imageIntroductionPanel,8)end b["Button_formation"]=function()a:buzhenHandler()end b["Image_winBox"]=function()
a:winBoxHandler()end b["Button_fast_battle"]=function()a:autoAtkHandler()end return b end function createTabSound(a)local b={
}b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_box1"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box2"
]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box3"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box4"]=g.soundConst.
SOUND_UI_DIANJIBAOXIANG b["Button_shop"]=g.soundConst.SOUND_SHOP b["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG b[
"Panel_kuangnu"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Panel_tap1"]=g.
soundConst.SOUND_TX_UI_FUBEN b["Panel_tap2"]=g.soundConst.SOUND_TX_UI_FUBEN b["Panel_tap3"]=g.soundConst.SOUND_TX_UI_FUBEN b[
"Button_scan1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_scan2"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_scan3"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_plus"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_explain"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_winBox"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_fast_battle"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"buzhenHandler",1144)
function shopHanlder(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_CROSSBATTLE)end function rankHanlder(a)g.
moduleManager.open(g.panelNameConst.crossBattleRankPanel)end function angryHanlder(a)if g.mainData.crossBattleData:
getAngryUse()>g.mainData.crossBattleData:getAtkNum()and a.is_angry==0 then g.alertSuspend:showAlert(lang(
"dota_strongh_cell_no_attack_times"))return end a._proxy:angry()end function openBox(a,b)local c=a.box_info[b]if c.state==1
then local d=function()g.rewardManager:addRewardsByFixTb(c.reward,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,c.reward)end a._proxy:receiveBox(d,c.need_num,b)else local e=function()end g.moduleManager.open(g.
panelNameConst.crossBattleRewardPanel,{data=c,cb=e,idx=b})end end function scanHanlder(a,b)local c=g.mainData.crossBattleData
:getEnemy()a._proxy:getFormation(c[b+1])end function atkHanlder(a,b)local c=g.mainData.crossBattleData:getEnemy()if c[b+1][
"defeat"]==true then return end if(g.mainData.crossBattleData:getAngryUse()>g.mainData.crossBattleData:getAtkNum()and a.
is_angry==1)or g.mainData.crossBattleData:getAtkNum()<=0 then a:buyAtkHanlder()return end a._proxy:attack(b)end function
autoAtkHandler(a)if(g.mainData.crossBattleData:getAngryUse()>g.mainData.crossBattleData:getAtkNum()and a.is_angry==1)or g.
mainData.crossBattleData:getAtkNum()<=0 then a:buyAtkHanlder()return end local b,c=a._proxy:checkCanGetWinBoxReward()local d=
a._proxy:getRefreshSureTag()if b then g.alertSuspend:showAlert(lang("translate_1450"))return end if not g.mainData.
crossBattleData:getAuto()then g.mainData.crossBattleData:setAuto(true)end local e=g.mainData.crossBattleData:getAutoPos()if e
==-1 then return end local f=g.mainData.crossBattleData:sortEnemyForAuto()if f[e+1]["defeat"]==true then return end a._proxy:
autoAttack(e)end function refreshHanlder(a)local b,c=a._proxy:checkCanGetWinBoxReward()local d=a._proxy:getRefreshSureTag()if
b then g.alertSuspend:showAlert(lang("translate_1450"))elseif c>0 and not d then local e={cancelCb=nil,sureCb=function()a.
_proxy:refresh(g.mainData.crossBattleData:getRefreshPrice())end,selecteCb=function(b)a._proxy:setRefreshSureTag(b)end,tip1=
lang("translate_1451"),alertType=1,checkTips=lang("ui_1514"),title=lang("prompt"),cancelBtnText=lang("cancel"),sureBtnText=
lang("ok")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)else a._proxy:refresh(g.mainData.crossBattleData:
getRefreshPrice())end end function buyAtkHanlder(a)if g.mainData.crossBattleData:getMaxChallenge()-g.mainData.crossBattleData
:getBoughtAttackNum()<=0 then g.alertSuspend:showAlert(lang("arena_23"))else g.moduleManager.open(g.panelNameConst.
crossBattleBuyPanel)end end function initBtns(a)for b,c in pairs(a.box_info)do a._panel:getUIByName("Label_box"..b):setText(c
.need_num..lang("qw_40"))g.util.addLabelStrokeHex(a._panel:getUIByName("Label_box"..b),"421f1b")end end function resetBtn(a)
Logger.showInfo("resetBtn--%s",a.box_info)a.box_info=g.mainData.crossBattleData:getRewardInfo()for b=1,4 do local c=b if a.
box_info[b].state==1 then picName=string.format("public_box_%d_full",c)disPicName=string.format("public_box_%d_open",c)a.
tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,picName))a.tb_boxbtn[b]:
loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,disPicName))if not a._armature[b]then a.
_armature[b]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a.tb_boxbtn[b])a._armature_down[b]=UIEffectUtil:
playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a.tb_boxbtn[b],-999)a._armature[b]:setScale(0.7)a._armature_down[b]:setScale(0.7
)end a.tb_boxbtn[b]:setBright(true)elseif a.box_info[b].state==0 then if a._armature[b]~=nil then a._armature[b]:
removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]~=nil then a._armature_down[b]:
removeFromParentAndCleanup(true)a._armature_down[b]=nil end a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.
resPathConst.PublicSource,string.format("public_box_%d_close",c)))elseif a.box_info[b].state==-1 then if a._armature[b]~=nil
then a._armature[b]:removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]~=nil then a._armature_down[
b]:removeFromParentAndCleanup(true)a._armature_down[b]=nil end a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",
g.resPathConst.PublicSource,string.format("public_box_%d_open",c)))end a.tb_boxbtn[b]:setBright(a.box_info[b].state~=-1)end
end function initTimer(a)if a.sec<=0 then return end if a._cd_timer then g.timerManager:removeTimer(a._cd_timer)a._cd_timer=
nil end if not a._cd_timer then a._cd_timer=g.timerManager:addTimer(1,function()a.tfd_time:setVisible(true)a:cdTimeUpdate()
end,function()a:cdTimerClose()end,a.sec,nil,nil,0)end end function cdTimeUpdate(a)a.tfd_time:setText(string.format("%s",g.
timeUtil:getDayTimeStringBySecond(a.sec)))a.sec=a.sec-1 end function cdTimerClose(a)a:updateState()end function getName(a)
return g.sceneNameConst.crossBattleScene end function backScene(a)super.backScene(a)a:updateState()end end)_R(
"game/modules/crossBattle/CrossBattleWinBoxPanel",function(...)module(...,_SU"BasePanel",_PS)CrossBattleProxy=_RM
"crossBattle.CrossBattleProxy"DropItemCell=_RM"copy.common.DropItemCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"dispose",4036)function ctor(a,b,c)super.ctor(a)a._proxy=CrossBattleProxy:ins()a:
initLayout()a:setOutSideClose(true)end function initLayout(a)a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")a:addWidget(a.
_panel)a._panel:addEvent(a:createEventTab())a._panel:addTouchBeginSoundMap(a:createTabSound())a:_initItemContainer(a._panel:
getUIByName("Panel_mid"))local b=a._panel:getUIByName("Label_title")b:setText(lang("legion_box_reward"))a._btn_reward=a.
_panel:getUIByName("Button_confirm")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._panel:
getUIByName("ListView_item"),DropItemCell,100)local c=g.databaseManager.crossBattleConfigReader:getRowById(1)local d=c[
"all_win_box"]if#d>4 then a._list_adapter:resetData(d)else a:_setItemContainerData(d)a._list_adapter:resetData({})end local e
=a._panel:getUIByName("Label_information")local f=a._panel:getUIByName("Label_num")local h=a._panel:getUIByName(
"Label_information2")e:setText(lang("translate_1448"))f:setText(lang("translate_1449"))h:setText(lang("armRecuit_3"))e:
setAnchorPoint(ccp(1,0.5))f:setAnchorPoint(ccp(0.5,0.5))h:setAnchorPoint(ccp(0,0.5))local i,j=a._proxy:
checkCanGetWinBoxReward()if i then a._btn_reward:setTitleText(lang("get_reward"))a._btn_reward:setTouchEnabled(true)g.util:
shader(a._btn_reward,0)f:setColor(ccc3(0,255,0))else a._btn_reward:setTitleText(lang("get_reward"))a._btn_reward:
setTouchEnabled(false)g.util:shader(a._btn_reward,1)f:setColor(ccc3(255,0,0))end a._btn_reward:enableTitleStroke(ccc3(0,0,0),
1,true)local k,l=f:getPosition()local m=f:getContentSize()e:setPosition(ccp(k-m.width*0.5,l))h:setPosition(ccp(k+m.width*0.5,
l))end _B(_M,"_initItemContainer",2289,"_setItemContainerData",7517)function getReward(a)a._proxy:sendGetWinBox(function()
local b=a._call_back a:close()if b then b()end end)end _B(_M,"createEventTab",2616,"createTabSound",1933)function getName(a)
return g.panelNameConst.crossBattleWinBoxPanel end end)_R("game/modules/crossBattle/EnCrossBattleProxy",function(...)module(
...,seeall("lib.Class"),_PS)_B(_M,"ins",951)function enterCrossBattle(a)CrossBattleProxy=require(
"game.modules.crossBattle.CrossBattleProxy")CrossBattleProxy:ins():checkDataAvialable(function(...)CrossBattleProxy:ins():
enterCrossBattle()end)end end)_R("game/modules/crossBattle/rank/CrossBattleRankCell",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"dispose",3150,"clearData",3977)function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new(
"UI_cross_battle_rank_item")a:setSize(a._panel:getSize())a:addChild(a._panel)a._img_rank_top=a._panel:getUIByName(
"Image_ranking")a._img_rank_top:setVisible(false)a._img_rank_normal=a._panel:getUIByName("Image_lvBg")a._img_rank_normal:
setVisible(false)a._lb_rank=a._panel:getUIByName("Label_ranking")local b=a._panel:getUIByName("Label_rankName")b:setText(
lang("fight_force")..":")a._lb_name=a._panel:getUIByName("Label_name")a._lb_server=a._panel:getUIByName("Label_server")a.
_lb_jifen=a._panel:getUIByName("Label_jifen")local c=a._panel:getUIByName("Panel_fightnum")a._lb_force=g.baseNumberImage:new(
g.numberImageConst.BATTLE_TYPE,-2)a._lb_force:setPositionY(3)c:addChild(a._lb_force)a._img_icon_bg=a._panel:getUIByName(
"Image_iconBg")g.util.addLabelStroke(a._lb_rank,ccc3(0,0,0))g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))g.util.
addLabelStroke(a._lb_server,ccc3(0,0,0))g.util.addLabelStroke(a._lb_jifen,ccc3(0,0,0))end _B(_M,"setData",4136)function
updateCell(a)if not a._data then return end local b=a._data["uname"]or" "a._lb_name:setText(b)local c=a._data["quality"]or 0
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))a._lb_name:setColor(d)local e=a._data["max_fight_force"]or 0 a.
_lb_force:setText(tostring(e))local f=a._data["score"]or 0 a._lb_jifen:setText(string.format("%s:%s",lang("world_team_1"),f))
a._lb_server:setText(a._data["server_name"]or"")if a._index==1 then a._img_rank_top:setVisible(true)a._img_rank_normal:
setVisible(false)else a._lb_rank:setText(a._index)a._img_rank_normal:setVisible(true)a._img_rank_top:setVisible(false)end end
function setUserHead(a)local b=a._data.uid local c=a._data.utid if a and b and c then a._note_head_icon=string.format(
"%s_%s_%s","cross_battle_user_head",b,c)if not hasNotification(a._note_head_icon,a)then regNotification(a._note_head_icon,a.
addHeadHandler,a)end local d=a._data["quality"]local e=a._data["dressid"]local f=g.userHeadManager:getUserHead(b,nil,100,100,
c,a._note_head_icon,d,e)a:addUserHead(f)end end _B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",2231,
"setSelected",2,"cancelSelected",2,"createEventTable",533,"createTabSound",533)end)_R(
"game/modules/crossBattle/rank/CrossBattleRankPanel",function(...)module(...,_SU"BasePanel",_PS)CrossBattleRankProxy=_RM
"crossBattle.rank.CrossBattleRankProxy"TabButtonList=_RU"TabButtonList"CrossBattleRankUIAdapter=_RM
"crossBattle.rank.CrossBattleRankUIAdapter"CrossBattleRewardUIAdapter=_RM"crossBattle.rank.CrossBattleRewardUIAdapter"
PAGE_REWARD=1 PAGE_RANK=2 function dispose(a)a:removeSubPanel()a._adapter_map=nil super.dispose(a)end function ctor(a,b,c)
super.ctor(a)a._proxy=CrossBattleRankProxy:ins()a:initLayout()a:setOutSideClose(true)end function initLayout(a)a._panel=g.
baseJsonUI:new("UI_cross_battle_rank")a:addWidget(a._panel)a._panel:addEvent(a:createEventTab())a._panel:
addTouchBeginSoundMap(a:createTabSound())a._btn_reward=a._panel:getUIByName("Button_reward")a._btn_rank=a._panel:getUIByName(
"Button_rank")a._btn_reward:setTitleText(lang("legion_reward_show"))a._btn_rank:setTitleText(lang("rank_list"))a.tabButtons=
TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),
ccc3(0x5c,0x33,0x20))local b={a._btn_reward,a._btn_rank}local c={}c[a._btn_reward]=function()a:showSubPanel(PAGE_REWARD)end c
[a._btn_rank]=function()a:showSubPanel(PAGE_RANK)end a._adapter_map={}a._adapter_map[PAGE_REWARD]=CrossBattleRewardUIAdapter
a._adapter_map[PAGE_RANK]=CrossBattleRankUIAdapter a.tabButtons:setBtnList(b)a.tabButtons:setButtons(c)a.tabButtons:
setDefaultSelect(b[1])a.tabButtons:setAllDefaultSound()a._layer=a._panel:getUIByName("Image_bg1")a:showSubPanel(PAGE_REWARD)
end function showSubPanel(a,b)if not a._sub_panel_data then a._sub_panel_data={}end if a._type and a._type==b then return end
if a._type then local c=a._adapter_map[a._type]local d=a._sub_panel_data[c]if d then d._panel:setVisible(false)end end a.
_type=b local e=a._adapter_map[a._type]local f=a._sub_panel_data[e]if not f then f=e:new()a._panel:addChild(f._panel)a.
_sub_panel_data[e]=f end f._panel:setVisible(true)end function removeSubPanel(a)if a._sub_panel_data then for b,c in pairs(a.
_sub_panel_data)do c:dispose()end end a._sub_panel_data=nil end _B(_M,"createEventTab",533)function createTabSound(a)local b=
{}b["Button_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.crossBattleRankPanel end end)_R(
"game/modules/crossBattle/rank/CrossBattleRankProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSBATTLE_RANKLIST end _B(_M,"_moduleRequestArgs",37,
"essentialData",37)function parseData(a,b)a._rank_info=b end function getRankInfo(a)return a._rank_info end function
getRewardRankInfo(a)local b=g.databaseManager.crossBattleRewardReader:getAllIds()local c={}local d=#b for e,f in ipairs(b)do
local h=g.databaseManager.crossBattleRewardReader:getRowById(f)local i=h["rank"]local j={}local k=f-1 if k>0 then local l=g.
databaseManager.crossBattleRewardReader:getRowById(k)local m=l["rank"]if m+1==i then j[1]=i else j[1]=m+1 j[2]=i end else j[1
]=i end c[f]={}c[f]["rank"]=j local n=h["reward_1"]if g.mainData.userdata.level>=h.reward_lvl[1]and g.mainData.userdata.level
<h.reward_lvl[2]then n=h["reward_2"]end c[f]["reward"]=n end return c end end)_R(
"game/modules/crossBattle/rank/CrossBattleRankUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)CrossBattleRankProxy
=_RM"crossBattle.rank.CrossBattleRankProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"CrossBattleRankCell=
_RM"crossBattle.rank.CrossBattleRankCell"_B(_M,"addNoter",2,"removeNoter",2,"dispose",4741)function ctor(a,b,c)super.ctor(a,b
,c)a._proxy=CrossBattleRankProxy:ins()a:initLayout()a:addNoter()a._proxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"dataReady",183)function initLayout(a)a._panel=g.baseJsonUI:new("UI_cross_battle_rank_listview")local b=a._panel:
getUIByName("ListView_rank")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,CrossBattleRankCell,140,
5)local c=a._panel:getUIByName("Label_myRank")c:setText(lang("ranklist_str_myrank")..":")a._lb_my_rank=a._panel:getUIByName(
"Label_rank")a._lb_my_rank:setText("0")end function updateLayout(a)local b=a._proxy:getRankInfo()local c=b["self_rank"]if c
then a._lb_my_rank:setText(c+1)else a._lb_my_rank:setText("0")end local d=b["rank_list"]or{}a._list_adapter:resetData(d)end
end)_R("game/modules/crossBattle/rank/CrossBattleRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,"dispose",4537)function ctor(a)super.ctor(a)a._panel=g.
baseJsonUI:new("UI_cross_battle_rewardPre_item")a:setSize(a._panel:getSize())a:addChild(a._panel)a._lb_rank=a._panel:
getUIByName("Label_rank")g.util.addLabelStroke(a._lb_rank,ccc3(0,0,0))a._list_view=a._panel:getUIByName("ListView_rewards")
end _B(_M,"setData",3007)function updateCell(a)if not a._data then return end local b=a._data["rank"]if#b>1 then a._lb_rank:
setText(string.format(lang("world_team_4"),b[1],b[2]))else a._lb_rank:setText(string.format(lang("world_team_3"),b[1]))end a.
_list_view:removeAllItems()for c,d in ipairs(a._data["reward"])do local e=g.priceIconFactory:createIconByTable(d,g.
priceTypeConst.TYPE_5,true)a._list_view:pushBackCustomItem(e)end end _B(_M,"setSelected",2,"cancelSelected",2,
"createEventTable",533,"createTabSound",533)end)_R("game/modules/crossBattle/rank/CrossBattleRewardUIAdapter",function(...
)module(...,seeall("lib.Class"),_PS)CrossBattleRankProxy=_RM"crossBattle.rank.CrossBattleRankProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"CrossBattleRewardCell=_RM"crossBattle.rank.CrossBattleRewardCell"
_B(_M,"addNoter",2,"removeNoter",2,"dispose",4741)function ctor(a,b,c)super.ctor(a,b,c)a._proxy=CrossBattleRankProxy:ins()a:
initLayout()a:addNoter()a:updateLayout()end function initLayout(a)a._panel=g.baseJsonUI:new("UI_cross_battle_reward_listview"
)local b=a._panel:getUIByName("ListView_item")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,
CrossBattleRewardCell,170,5)end function updateLayout(a)local b=a._proxy:getRewardRankInfo()a._list_adapter:resetData(b)end
end)
