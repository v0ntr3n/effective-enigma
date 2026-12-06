local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossBagPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossBagCell=_RT"clanBattleBoss.cell.CleanBattleBossBagCell"
_BT(_M,"ctor",4956)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_mybag_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_mybag"),CleanBattleBossBagCell,150,5,1,750)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
_BT(_M,"addNoter",1446,"removeNoter",850,"getName",372)
_B(_M,"dispose",3902,"xxxCallback",2,"refreshUI",2433,"createWidgetTable",3512) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossBuyTipPanel",function(...) module(...,seeall("game.game_TM.modules_TM.uiModule.spendGold.SpendGoldPanel"),_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"
_BT(_M,"ctor",3756)
function _initLayout(a)
super._initLayout(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._layout:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER},nil,true)
end
function _sureBtnHandler(a)
if g.mainData_TM.userdata:getAllGold()>=a._spendNum then
local b=a._dataClass:getRemainBuyNumByType(a._type)
if b<1 then
g.alertSuspend:showAlert(lang("translate_4129"))
end
if a._sureCb then
a._sureCb()
end
end
a:close()
end
_BT(_M,"getName",373)
_B(_M,"dispose",2947) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossGiftInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
GIFT_IMG={
g.resPathConst.UiSource.."activity_legion_BOSS/CStiaozhan.png",
g.resPathConst.UiSource.."activity_legion_BOSS/gerenbuff.png",
g.resPathConst.UiSource.."activity_legion_BOSS/TDBUFF.png"
}
_BT(_M,"ctor",4960)
_B(_M,"initlayout",7280,"setData",1502,"setItemInfo",5864,"addItemIcon",7557)
_BT(_M,"getName",374)
_B(_M,"dispose",2) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossPVPResultPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
_BT(_M,"ctor",6086)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_win_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel_bg=a.panel:getUIByName("Panel_38")
a.img_win=a.panel:getUIByName("Image_titleBG_win")
a.img_lose=a.panel:getUIByName("Image_titleBG_lose")
a.panel_myHero=a.panel:getUIByName("Panel_lefthero")
a.panel_enemyHero=a.panel:getUIByName("Panel_righthero")
a.lb_myLegionName=a.panel:getUIByName("Label_GHnameL")
a.lb_myName=a.panel:getUIByName("Label_nameL")
a.lb_enemyLegionName=a.panel:getUIByName("Label_GHnameR")
a.lb_enemyName=a.panel:getUIByName("Label_nameR")
a.img_vs=a.panel:getUIByName("Image_vs")
a.img_buff1=a.panel:getUIByName("Image_GR")
a.img_buff2=a.panel:getUIByName("Image_JT")
a.lb_myScore=a.panel:getUIByName("Label_jifenL")
a.lb_myScoreChange=a.panel:getUIByName("Label_fenL")
a.lb_enemyScore=a.panel:getUIByName("Label_jifenR")
a.lb_enemyScoreChange=a.panel:getUIByName("Label_fenR")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:loadRes()
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Panel_38"]=function()
if a._isTest then
else
local b=a._cbFunc
if b then
b()
else
g.moduleManager.backScene()
end
end
end
return b
end
_B(_M,"createTabSound",533,"addNoter",2,"removeNoter",2)
_BT(_M,"getName",375)
function dispose(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a:removeRes()
super:dispose()
end
_B(_M,"xxxCallback",2,"refreshUI",8129)
function _heroIconMotion(a,b,c,d,e)
b:setVisible(true)
local f
local h
local i
local j
if e then
f=CCArmature:create("zhandoushengliTX")
h="zhandoushengliTX_dongtai"
i=f:getAnimation()
j=false
i:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 and(not j)then
i:play("zhandoushengliTX_changtai",-1,-1,1)
j=true
end
end)
i:play(h,-1,-1,0)
f:setPosition(ccp(100,120))
b:addNode(f)
g.uiEffectUtil:playArmature("zhandoushengliTX_fazhen","zhandoushengliTX_fazhen",ccp(100,120),35,b,-2)
g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_hengfu_star","zhandoushengliTX_hengfu_star",ccp(100,120),46,b)
else
f=CCArmature:create("zhandoushibaiTX")
h="zhandoushibaiTX_dongtai"
i=f:getAnimation()
j=false
i:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 and(not j)then
i:play("zhandoushibaiTX_changtai",-1,-1,1)
j=true
end
end)
i:play(h,-1,-1,0)
f:setPosition(ccp(100,95))
b:addNode(f)
g.uiEffectUtil:playArmature("zhandoushibaiTX_fazhen","zhandoushibaiTX_fazhen",ccp(100,120),35,b,-2)
end
local k=CCArray:create()
k:addObject(CCDelayTime:create(1/60))
local l=CCCallFunc:create(function()AudioEngine.playEffectByID(87)end)
k:addObject(l)
k:addObject(CCDelayTime:create(34/60))
local m=CCCallFunc:create(function()
a:createHero(b,c,d,e)
end)
k:addObject(m)
b:runAction(CCSequence:create(k))
end
_B(_M,"_playerInfoMotion",2,"_scoreInfoMotion",2,"createWidgetTable",3512)
function loadRes(a)
g.assetManager:loadRes("copy/zhandoushengliTX")
g.assetManager:loadRes("copy/zhandoushengliTX_fazhen")
g.assetManager:loadRes("copy/zhandoushengliTX_hengfu_star")
g.assetManager:loadRes("copy/zhandoushibaiTX")
g.assetManager:loadRes("copy/zhandoushibaiTX_fazhen")
end
function removeRes(a)
g.assetManager:removeRes("copy/zhandoushengliTX")
g.assetManager:removeRes("copy/zhandoushengliTX_fazhen")
g.assetManager:removeRes("copy/zhandoushengliTX_hengfu_star")
g.assetManager:removeRes("copy/zhandoushibaiTX")
g.assetManager:removeRes("copy/zhandoushibaiTX_fazhen")
end
function createHero(a,b,c,d,e)
local function f(b,c)
local d=nil
if c then
local f=g.databaseManager_TM.fashionReader:getRowById(c)
local h=g.databaseManager_TM.heroReader:getRowById(b)
d=f["model"][h["sex"]]
else
local i=g.databaseManager_TM.heroReader:getRowById(b)
if i.motion_id==nil then
Logger.showFatal("没有找到英雄的motion_id，npcId是："..a._dto.htid)
end
d=i.motion_id
end
local j={type=g.modelConst.MT_USERSPRITE,motion_id=d}
j.name=""
local k=g.actionDisplayManager:getActionSprite(j)
k:setPositionX(100)
k:setPositionY(5)
k:setScale(1.15)
if e then
k:setCallBack(function()
k:playArmature("STAND")
k:setCallBack(nil)
end)
k:playArmature("VICTORY")
else
k:playArmature("STAND")
end
return k
end
local h=f(c,d)
table.insert(a._tempWidgetTable,h)
b:addNode(h,-1)
end end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
CleanBattleBossRankPreCell=_RT"clanBattleBoss.cell.CleanBattleBossRankPreCell"
_BT(_M,"ctor",6766)
function dataReady(a)a:initUI()a:_addNoter()end
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_main_tm")
a:addWidget(a.panel)
a.panel_bossPos=a.panel:getUIByName("Panel_image")
a.Panel_bg=a.panel:getUIByName("Panel_bg")
g.selfAdaptationBgUtil.setLayoutScaleX(a.Panel_bg)
a.lb_bossName=a.panel:getUIByName("Label_name")
a:addBossSprite()
for b=1,4 do
a._rewardPosPanelTab[b]=a.panel:getUIByName("Panel_item"..b)
end
a.img_light=a.panel:getUIByName("Image_bar_guang")
a.progressBar_score=a.panel:getUIByName("ProgressBar_score")
a.lb_percentMy=a.panel:getUIByName("Label_percent1")
a.lb_percentEnemy=a.panel:getUIByName("Label_percent2")
a.lb_legionScoreMy=a.panel:getUIByName("Label_score1")
a.lb_legionScoreEnemy=a.panel:getUIByName("Label_score2")
a.lb_legionNameMy=a.panel:getUIByName("Label_clanName1")
a.lb_legionNameEnemy=a.panel:getUIByName("Label_clanName2")
a.img_legionIconMy=a.panel:getUIByName("Image_clanIcon1")
a.img_legionIconEnemy=a.panel:getUIByName("Image_clanIcon2")
a.lb_myScore=a.panel:getUIByName("Label_g2")
a.lb_myRankTitle=a.panel:getUIByName("Label_g3")
a.lb_myRank=a.panel:getUIByName("Label_g4")
a.lb_myLegionRankTitle=a.panel:getUIByName("Label_g3_1")
a.lb_myLegionRank=a.panel:getUIByName("Label_g4_1")
a.panel_myRank=a.panel:getUIByName("Panel_score2")
a.panel_personalBuff=a.panel:getUIByName("Panel_buffG")
a.lb_personalBuff=a.panel:getUIByName("Label_buffGtime")
a.panel_legionBuff=a.panel:getUIByName("Panel_buffJ")
a.lb_legionBuff=a.panel:getUIByName("Label_buffJtime")
a.btn_personal=a.panel:getUIByName("Button_g")
a.btn_legionVs=a.panel:getUIByName("Button_gh")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rank"),CleanBattleBossRankPreCell,46,5,1,280)
a.lb_remainChallengeNum=a.panel:getUIByName("Label_tj1")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initTabButtons()
a:initLabelOutline()
a._tabButtonList:setDefaultSelect(a.btn_personal)
a:changePageCallback(a._dataClass.PERSONAL)
a:refreshUI()
end
function addBossSprite(a)
local b=a._dataClass:getBossInfo()
Logger.showTrace("\tboss htid = "..b)
local c=g.databaseManager_TM.heroReader:getRowById(b)
a.lb_bossName:setText(c.name)
if c.lh_id then
a._bossArmature=g.spineSpriteManager:getLihuiSprite(c.lh_id)
a._bossArmature:setScale(0.85)
a.panel_bossPos:addChild(a._bossArmature)
else
local d={type=g.modelConst.MT_NPC,motion_id=c.motion_id,npcData={},is_scale=c.is_scale}
a._bossArmature=g.actionDisplayManager:getActionSprite(d)
a._bossArmature:setPosition(ccp(a._bossArmature:getPositionX()+15,a._bossArmature:getPositionY()+40))
a._bossArmature:setScale(1.15)
a.panel_bossPos:addNode(a._bossArmature)
end
end
_B(_M,"initTabButtons",6232,"initLabelOutline",6494,"addRedPoint",6530)
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst_TM.introductionPanel,149)
end
b["Button_bag"]=function()
end
b["Button_Reward"]=function()
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossRankRewardPanel)
end
b["Button_soreRank"]=function()
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossRankListPanel)
end
b["Button_dailyGift"]=function()
end
b["Button_T"]=function()
if g.mainData_TM.cleanBattleBossData:isSettlement()then
g.alertSuspend:showAlert(lang("translate_4379"))
return
end
local b=a._dataClass._bossChallengeNumInfo
if b.all<=b.used then
g.alertSuspend:showAlert(lang("dota_strongh_cell_no_attack_times"))
return
end
a._proxy:challengeRequest()
end
b["Button_+"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
if g.mainData_TM.cleanBattleBossData:isSettlement()then
g.alertSuspend:showAlert(lang("translate_4379"))
return
end
local b,c,d,e=g.mainData_TM.cleanBattleBossData:getRemainBuyNumByType(1)
local f=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(1).purchase_price
local h=0
if f[d+1]then
h=f[d+1][2]
end
if b<=0 then
g.alertSuspend:showAlert(lang("translate_4129"))
return
end
local i=function(b)
local c=a._dataClass:getRemainBuyNumByType(1)
if c<1 then return end
a._proxy:buyNumRequest(1,1,function()
a:refreshChallengeNum()
if b then b()end
end)
end
local j={
cancelCb=nil,
sureCb=i,
tip1=string.format(lang("translate_4130"),h),
tip2=string.format(lang("can_buy_times"),b),
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
typeId=1
}
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossBuyTipPanel,j)
end
b["Button_L"]=function()
if g.mainData_TM.cleanBattleBossData:isSettlement()then
g.alertSuspend:showAlert(lang("translate_4379"))
return
end
a._proxy:getPVPListRequest(1,10,false,function()
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossRobListPanel)
end)
end
return b
end
_B(_M,"createTabSound",6927)
function _addNoter(a)
regNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK_PRE,a.refreshRankList,a)
regNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM,a.refreshChallengeNum,a)
regNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_BUFF,a.refreshBuffInfo,a)
regNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_CHALLENGE,a.changePageCallback,a)
regNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_ALL,a.exitTmCleanBttleBoss,a)
end
function _removeNoter(a)
removeNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK_PRE,a)
removeNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM,a)
removeNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_BUFF,a)
removeNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_CHALLENGE,a)
removeNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_ALL,a)
end
function exitTmCleanBttleBoss(a)
if g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.formationScene or g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.formationSceneOther then
g.moduleManager.backScene()
g.moduleManager.forceCloseAllPanel()
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4380"),lang("friend_18"),nil)
elseif g.moduleManager.getCurrentSceneName()==g.sceneNameConst.mainScene_TM then
g.moduleManager.forceCloseAllPanel()
g.moduleManager.open(g.sceneNameConst.mainScene_TM)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4380"),lang("friend_18"),nil)
else
g.moduleManager.forceCloseAllPanelByName(g.sceneNameConst.mainScene_TM)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4380"),lang("friend_18"),nil)
end
end
_BT(_M,"getName",376)
function dispose(a)
a:_removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._proxy:clearWidgetTable(a._timeAdapterTab)
a._timeAdapterTab=nil
a._listView:dispose()
a._tabButtonList:dispose()
super:dispose()
end
_B(_M,"refreAll",2,"changePageCallback",3957,"timeChangeCallback",1049,"buffTimeChangeCallback",1051)
function timeEndCallback(a,b)
a._dataClass:dataTip("倒计时结束 "..b)
if b=="personalBuff"then
a.panel_personalBuff:setVisible(false)
elseif b=="legionBuff"then
a.panel_legionBuff:setVisible(false)
elseif b=="activity"then
g.alertSuspend:showAlert(lang("translate_4131"))
a:close()
else
end
end
_B(_M,"refreshRankList",3211,"refreshScore",8338,"refreshChallengeNum",3703,"refreshBuffInfo",7168,"createWidgetTable",3512) _BT(_M,"refreshUI",8277)
_BT(_M,"createRewardIcon",6228) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
_ins=nil
_B(_M,"ins",951)
_BT(_M,"ctor",2336,"essentialData",679,"_moduleRequestMethodName",293)
_B(_M,"getInfo",5814)
function getRankListRequest(a,b,c,d)
local e
local f=c or 5
local h
if b==a._dataClass.LEGION_VS then
e={f}
h=g.netConst_TM.CS_CLEANBATTLE_BOSS_GETRANKLIST_LEGION
else
e={b,f}
h=g.netConst_TM.CS_CLEANBATTLE_BOSS_GETRANKLIST_PERSONAL
end
local i=function(e)
if type(e)=="table"then
a._dataClass:setRankListData(b,c,e)
if c<10 then
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK_PRE)
else
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK)
end
if d then d(e)end
elseif type(e)=="string"and e=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
end
end
g.network:sendMsg(h,i,e)
end
function buyNumRequest(a,b,c,d)
local e={b,c}
local f=function(c,e)
if c=="ok"then
a._dataClass:buyNum(b,true)
g.alertSuspend:showAlert(lang("qw_33"))
if d then d()end
elseif type(c)=="string"and c=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
elseif c~=nil then
g.alertSuspend:showAlert(lang("translate_4132")..b.." "..c)
end
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_BUY_NUM,f,e)
end
function useVoucherRequest(a,b)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
local c={b}
local d=function(a,b)
if a=="ok"then
elseif type(a)=="string"and a=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
elseif a~=nil then
g.alertSuspend:showAlert(lang("translate_4030")..a)
end
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_USEVOUCHER,d,c)
end
function useGiftRequest(a,b,c)
local d={}
for e,f in pairs(c)do
d[tostring(e)]=f
end
local h={b,d}
local i=function(d)
if d=="ok"then
a._dataClass:useGift(b,c)
local e=a._dataClass._rechargeDbReader:getRowById(b)
if e.pack_type==1 then
g.alertSuspend:showAlert(lang("translate_4133"))
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM)
elseif e.pack_type==2 then
g.alertSuspend:showAlert(lang("translate_4134"))
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_BUFF)
end
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_BAG)
elseif type(d)=="string"and d=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
end
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_USEGIFT,i,h)
end
function challengeRequest(a,b)
local c={}
local d=function(b)
if type(b)=="string"and b=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
a:funcTip("战斗双方信息",b.userInfo)
a._dataClass:updateChallengeData(b.addIntegral or 0)
FightProxy:clearData()
FightProxy:decodeFightReport(b["fightReport"])
a._bossBattleInfo=b.battleInfo
local c=a._dataClass._challengeDbReader:getRowById(1).Rounds or 20
local d={
bgPic={a._dataClass:getFightBg(1)},
isJump=true,
fightCondition={{1,c}},
isTimeMachineAtt=true
}
FightProxy:setFightBaseData(d)
a.damageBoss=b.damage
a.scoreBoss=b.addIntegral
g.battleManager_TM:creatFight(g.fightConst.TM_CLEANBATTLE_BOSS_CHALLENGE,{["type"]=1,["ret"]=b})
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_QUICKATTACK,d,c)
end
function getPVPListRequest(a,b,c,d,e)
local f={b+1,c,d}
local h=function(f)
if type(f)=="table"then
a._dataClass:setPVPListData(b,c,f.data)
if d then
local h=f.lastRefreshTime
if h==0 then
h=g.timeManager:getServerTime()
end
if b==a._dataClass.ROB then
a._dataClass._lastRefreshRobListTime=h
else
a._dataClass._lastRefreshRevengeListTime=h
end
end
if e then e(f)end
elseif type(f)=="string"and f=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
end
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_GETPVP_LIST,h,f)
end
function getPVPRecordRequest(a,b,c,d)
local e={b+1,c}
local f=function(e)
if type(e)=="table"then
a._dataClass:setPVPRecordData(b,c,e)
if d then d(e)end
elseif type(e)=="string"and e=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
elseif type(e)=="string"then
g.alertSuspend:showAlert(e)
end
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_GETPVP_RECORD,f,e)
end
function attackRequest(a,b,c,d,e)
local f=d.server_id
local h=d.pid
local i=0
if b==3 then
i=d.rid
end
local j={b,f,h,i}
a:funcTip("挑战玩家",j)
local k=function(f)
if type(f)=="string"and f=="close"then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
a._dataClass:updatePVPData(b,c,f.addIntegral,tonumber(f.integral_2),f.subIntegral)
local h={}
h.myInfo={
name=g.mainData_TM.userdata.uname,
quality=g.mainData_TM.herosData:getMajorHeroInfo():getQuality(),
fc=g.mainData_TM.heroFormationData:getFc(),
htid=g.mainData_TM.userdata.utid
}
h.oppoInfo={
name=d.user_info.uname,
quality=5,
fc=d.user_info.fight_force,
htid=d.user_info.utid
}
a:funcTip("pvp双方信息",h)
a.tBattleCB=function(c)
a:pvpFightEndCallback(b,d,f,e)
end
FightProxy:decodeFightReport(f.battle)
FightProxy._fightBaseData.bgPic={a._dataClass:getFightBg(b)}
FightProxy._fightBaseData.isTimeMachineAtt=true
g.battleManager_TM:creatFight(g.fightConst.TM_CLEANBATTLE_BOSS_CHALLENGE,{["type"]=b,["ret"]=f,["startData"]=h})
end
g.network:sendMsg(g.netConst_TM.CS_CLEANBATTLE_BOSS_ATTACK,k,j)
end
function challengeFightEndCallback(a,b,c)
a:funcTip("boss挑战战斗结束 ",{b,"-"..c.."-"})
local d={c}
local e=function(b)
a:funcTip("战斗结算后端返回数据",b)
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_CLAN_BATTLE_BOSS
c.damage=a.damageBoss
c.score=a.scoreBoss
c.resource=a._dataClass:getBossReward()
c.backCb=function(...)
g.moduleManager.close(g.panelNameConst_TM.copySuccessPanel)
g.moduleManager.backScene()
Logger.showTrace("挑战boss后刷新前端数据显示")
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_CHALLENGE)
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM)
a:dealExitTmGuild()
end
g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=c})
end
e()
end
function dealExitTmGuild()
if(not g.mainData_TM.legionCrossServerData:getGuildID())and g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.legionCrossServerScene then
g.moduleManager.backScene()
g.moduleManager.forceCloseAllPanel()
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
end
end
function pvpFightEndCallback(a,b,c,d,e)
local f=tonumber(d.addIntegral)
local h={}
h.htid=g.mainData_TM.userdata.utid
h.dressId=g.mainData_TM.userdata.dress_id
h.legionName=a._dataClass._legionName[1]
h.serverId=g.mainData_TM.userdata.server_id
h.playerName=g.mainData_TM.userdata.uname
h.score=a._dataClass._myScore-f
h.scoreChange=f
h.isWinner=true
local i={}
i.htid=c.user_info.utid
i.dressId=c.user_info.dress_id
i.legionName=c.cross_guild_name
i.serverId=c.server_id
i.playerName=c.user_info.uname
i.score=tonumber(d.integral_2 or c.personal_integral)
i.scoreChange=d.subIntegral
i.isWinner=false
if f>0 then
h.isWinner=true
i.isWinner=false
else
h.isWinner=false
i.isWinner=true
end
local j=function()
g.moduleManager.backScene()
Logger.showTrace("PVP后刷新前端数据显示")
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_CHALLENGE)
sendNotification(g.noteConst_TM.NOTE_CLEANBATTLE_BOSS_REFRESH_PVP_LIST)
a:dealExitTmGuild()
end
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossPVPResultPanel,{myInfo=h,enemyInfo=i,cbFunc=j})
end
_BT(_M,"testChallengeEndPanel",6193)
function testPVPEndPanel(a)
local b={
legionName=lang("ui_4561"),
playerName=lang("translate_4135"),
score=123,
scoreChange="+321",
htid=1
}
local c={
legionName=lang("translate_4136"),
playerName=lang("ui_2753"),
score=456,
scoreChange="-456",
htid=2,
dressId=3
}
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossPVPResultPanel,{
["myInfo"]=b,
["enemyInfo"]=c,
["isTest"]=true
})
end
function funcTip(a,b,c)
if g.openTest then return end
local d="\t========================== 跨服军团竞赛boss：replace ==========================\n"
local e="\n\t"..string.trim(string.split(debug.traceback("",2),"\n")[3]).."\n"
d=e..d:gsub("replace",tostring(b))
Logger.showTrace(d)
if c~=nil then
if c and type(c)=="table"then
print(g.util:tableToString(c))
Logger.showTrace("\t====================================================\n\n")
elseif c and type(c)=="function"then
else
print(string.format("%s\t%s",type(c),tostring(c)))
end
end
end
_B(_M,"clearWidgetTable",7268) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossRankListPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRankCell=_RT"clanBattleBoss.cell.CleanBattleBossRankCell"
HeadIcon=_RU"headIcon.headIcon"
_BT(_M,"ctor",5625)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_rank_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_listName=a.panel:getUIByName("Label_titlename")
g.util.addLabelStrokeHex(a.lb_listName,"000000",2)
a.panel_myRank=a.panel:getUIByName("Panel_myRank")
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.lb_myRank=a.panel:getUIByName("Label_RankOther")
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name")
a.lb_myName=a.panel:getUIByName("Label_player_name")
a.lb_myScore=a.panel:getUIByName("Label_jifennum")
a:initMyInfo()
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rank"),nil,116,5,1,764)
a._listView:regCellCreater(a.cellCreaterFunc,a)
a.btn_listPersonal=a.panel:getUIByName("Button_Personal_Ranking")
a.btn_listLegionVs=a.panel:getUIByName("Button_Guild_Ranking")
a:initTabButtons()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tabButtonList:setDefaultSelect(a.btn_listPersonal)
a:changePageCallback(a._dataClass.PERSONAL)
end
function cellCreaterFunc(a)
local b=CleanBattleBossRankCell:new()
b:setCellType("CleanBattleBossRankCell")
return b
end
_B(_M,"initTabButtons",6231)
_BT(_M,"initMyInfo",7585)
_B(_M,"addRedPoint",6530)
_BT(_M,"_creatEventTb",3495)
_B(_M,"createTabSound",1967)
_BT(_M,"addNoter",1448,"removeNoter",852,"getName",377)
_B(_M,"dispose",4540,"changePageCallback",2759,"refreshUI",7945,"createWidgetTable",3512,"createHeadIcon",5725) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossRankRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRankRewardCell=_RT"clanBattleBoss.cell.CleanBattleBossRankRewardCell"
_BT(_M,"ctor",5625)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_reward_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.btn_listPersonal=a.panel:getUIByName("Button_dailyRankReward")
a.btn_listLegionVs=a.panel:getUIByName("Button_finalReward")
a:initTabButtons()
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rankReward"),nil,133,5,1,565)
a._listView:regCellCreater(function()
local b=tostring(a._curPage)
local c=a._listView:getCellByCellTypeFromPool(b)
if c~=nil then
return c
end
c=CleanBattleBossRankRewardCell:new()
c:setCellType(b)
return c
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tabButtonList:setDefaultSelect(a.btn_listPersonal)
a:changePageCallback(a._dataClass.PERSONAL)
end
_B(_M,"initTabButtons",6741,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2)
_BT(_M,"getName",378)
_B(_M,"dispose",4540,"changePageCallback",1229,"refreshUI",5922,"createWidgetTable",3512) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossRechargePanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleRechargeCell=_RT"clanBattleBoss.cell.CleanBattleBossRechargeCell"
_BT(_M,"ctor",5245)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_dailyGift_tm")
a:addWidget(a.panel)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_activityShop"),CleanBattleRechargeCell,112,10,1,581)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",2609,"createTabSound",1931)
_BT(_M,"addNoter",1449,"removeNoter",853,"getName",379)
_B(_M,"dispose",3042,"timeChangeCallback",1379,"timeEndCallback",2,"refreshUI",3880,"createWidgetTable",3512) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossRobListPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRobCell=_RT"clanBattleBoss.cell.CleanBattleBossRobCell"
_BT(_M,"ctor",6085)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_plunder_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_title=a.panel:getUIByName("Label_name")
a.lb_score=a.panel:getUIByName("Label_num")
a.lb_remainNumName=a.panel:getUIByName("Label_plundernum")
a.lb_remainNum=a.panel:getUIByName("Label_1")
a.lb_descRob=a.panel:getUIByName("Label_describe")
a.lb_descRevenge=a.panel:getUIByName("Label_describe_1")
a.btn_rob=a.panel:getUIByName("Button_tap1")
a.btn_revenge=a.panel:getUIByName("Button_tap2")
a.lb_refreshCd=a.panel:getUIByName("Label_time")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_refreshCd,a.timeChangeCallback,a,a.timeEndCallback,a)
a.btn_refresh=a.panel:getUIByName("Button_Refresh")
a.btn_robRecord=a.panel:getUIByName("Button_record")
a.btn_revengeRecord=a.panel:getUIByName("Button_fuchou")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_mybag"),nil,130,5,1,718)
a._listView:regCellCreater(function()
local b=""
if a._curPage==a._dataClass.ROB then
b="Rob"
else
b="Revenge"
end
local c=a._listView:getCellByCellTypeFromPool(b)
if c~=nil then
return c
end
c=CleanBattleBossRobCell:new(a._curPage)
c:setCellType(b)
return c
end,a)
a:initTabButtons()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tabButtonList:setDefaultSelect(a.btn_rob)
a:changePageCallback(a._dataClass.ROB)
end
_B(_M,"initTabButtons",7227,"addRedPoint",6530)
function _creatEventTb(a)
local b={}
b["Button_record"]=function()
a._proxy:getPVPRecordRequest(a._curPage,10,function()
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossRobRecordPanel,a._curPage)
end)
end
b["Button_fuchou"]=function()
a._proxy:getPVPRecordRequest(a._curPage,10,function()
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossRobRecordPanel,a._curPage)
end)
end
b["Button_Refresh"]=function()
if a._isInCd then
g.alertSuspend:showAlert(lang("translate_4146"))
return
end
Logger.showTrace("刷新掠夺/复仇列表")
a._proxy:getPVPListRequest(a._curPage,10,true,function()
a:refreshUI()
end)
end
b["Button_24"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
local b,c,d,e=g.mainData_TM.cleanBattleBossData:getRemainBuyNumByType(a._curPage+1)
local f=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(a._curPage+1).purchase_price
local h=0
if f[d+1]then
h=f[d+1][2]
end
if b<=0 then
g.alertSuspend:showAlert(lang("translate_4129"))
return
end
local i=function(b)
local c=a._dataClass:getRemainBuyNumByType(a._curPage+1)
if c<1 then return end
a._proxy:buyNumRequest(a._curPage+1,1,function()
a:refreshUI()
if b then b()end
end)
end
local j={lang("ui_4666"),lang("ui_4627")}
local k={
cancelCb=nil,
sureCb=i,
tip1=string.format(lang("translate_4147"),h,j[a._curPage]),
tip2=string.format(lang("can_buy_times"),b),
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
typeId=a._curPage+1
}
g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossBuyTipPanel,k)
end
return b
end
_B(_M,"createTabSound",4385)
_BT(_M,"addNoter",1447,"removeNoter",851,"getName",380)
_B(_M,"dispose",5027,"changePageCallback",1229,"timeChangeCallback",1051,"timeEndCallback",1281,"refreshUI",8258,"createWidgetTable",3512) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossRobRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRobRecordCell=_RT"clanBattleBoss.cell.CleanBattleBossRobRecordCell"
_BT(_M,"ctor",5402)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_PlunderingRecords_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_title=a.panel:getUIByName("Label_title")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_4"),CleanBattleBossRobRecordCell,120,5,1,554)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2)
_BT(_M,"getName",381)
_B(_M,"dispose",3902,"xxxCallback",2,"refreshUI",6575,"createWidgetTable",3512) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleBossUseGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossUseGiftCell=_RT"clanBattleBoss.cell.CleanBattleBossUseGiftCell"
_BT(_M,"ctor",5476)
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_ordernumber_tm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_giftNum=a.panel:getUIByName("Label_num")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_mybag"),CleanBattleBossUseGiftCell,107,5,1,600)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",6837,"createTabSound",1975,"addNoter",2,"removeNoter",2)
_BT(_M,"getName",382)
_B(_M,"dispose",3902,"refreshUI",6300,"createWidgetTable",3512) end)
_R("game/game_TM/modules_TM/clanBattleBoss/CleanBattleGainGiftRewardPanel",function(...) module(...,_SM"clanBattle.clanBattleBoss.CleanBattleGainGiftRewardPanel",_PS)
_M=getfenv(1)
GainItemCell=_RT"clanBattleBoss.cell.CleanBattleBossGainItemCell" end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossBagCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
_BT(_M,"ctor",4923)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_mabagCell_tm")
a:addChild(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_num=a.panel:getUIByName("Label_num")
a.lb_desc=a.panel:getUIByName("Label_describe")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.img_icon1=a.panel:getUIByName("Image_CS")
a.img_icon2=a.panel:getUIByName("Image_GR")
a.img_icon3=a.panel:getUIByName("Image_JT")
a.panel_numChoose=a.panel:getUIByName("Panel_button_0")
a.btn_add=a.panel:getUIByName("Button_+")
a.btn_reduce=a.panel:getUIByName("Button_-")
a.tfd_useNum=a.panel:getUIByName("TextField_23")
a.btn_use=a.panel:getUIByName("Button_use")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_BT(_M,"_creatEventTb",7659)
_B(_M,"createTabSound",4366,"setData",7913,"refreshUseBtn",6853,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossGainItemCell",function(...) module(...,seeall"game.game_TM.modules_TM.uiModule.GainItemCell",_PS)GIFT_IMG={g.resPathConst.UiSource.."activity_legion_BOSS/CStiaozhan.png",g.resPathConst.UiSource.."activity_legion_BOSS/gerenbuff.png",g.resPathConst.UiSource.."activity_legion_BOSS/TDBUFF.png"}
function initItem(a,b)if b[1]==0 and b[2]then a:initSpecialItem(b[2])return end local c=g.priceTypeConst.TYPE_5 if b[1]==g.priceTypeConst.ITEM and(b[2]==0 or not a.fragmentTyps[g.itemFactory:getItemTypeByTid(b[2])])then if g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT then c=g.priceTypeConst.TYPE_8 else local d=g.priceIconFactory:getPriceQualityByTypeAndID(b[1],b[2])end end a.iconItem=g.priceIconFactory:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a.iconItem)a.iconItem:setPosition(ccp(40,20))if b[1]==g.priceTypeConst.HERO then if b.is_awake_hero then local e=g.databaseManager_TM.heroReader:getRowById(b[2])a.iconItem:setLabelName(e.awake_name)a.iconItem:setIconHeadPic(e.awake_head_pic)end end end
function initSpecialItem(a,b)local c local d a.iconItem=ImageView:create()a.iconItem:loadTexture(g.resPathConst.PublicSourceIcon.."public_icon_frame5.png")c=a.iconItem:getContentSize()d=100/c.width a.iconItem:setScale(d)a.iconItem:setAnchorPoint(ccp(0,0))a:addChild(a.iconItem)a.iconItem:setPosition(ccp(40,40))local e=ImageView:create()e:loadTexture(GIFT_IMG[b])c=e:getContentSize()d=88/c.width e:setScale(d)e:setAnchorPoint(ccp(.5,.5))a.iconItem:addChild(e)e:setPosition(ccp(50,50))local f=Label:create()f:setText(g.mainData_TM.cleanBattleBossData._rechargeDbReader:getRowById(b).name)f:setColor(ccc3(255,200,92))f:setAnchorPoint(ccp(.5,0))f:setFontSize(20)local h=f:getSize().height f:setPosition(ccp(90,17))a:addChild(f)g.util.addLabelStrokeHex(f,"000000")g.fullScreenTipsManager:regNode(a.iconItem,g.fullScreenTipsManager.NORMAL_TYPE,{},g.soundConst.SOUND_CHAT_SEND_BTN,function()local a=g.mainData_TM.cleanBattleBossData._rechargeDbReader:getRowById(b)g.moduleManager.open(g.panelNameConst_TM.cleanBattleBossGiftInfoPanel,a)end)end
_B(_M,"showData",2261) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
HeadIcon=_RU"headIcon.headIcon"
_BT(_M,"ctor",4922)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_rankCell_tm")
a:addChild(a.panel)
a.lb_rank=a.panel:getUIByName("Label_RankOther")
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name")
a.lb_playerName=a.panel:getUIByName("Label_player_name")
a.lb_score=a.panel:getUIByName("Label_score")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",1,"removeNoter",2,"dispose",4336,"createWidgetTable",3513,"createHeadIcon",5983) _BT(_M,"setData",8365) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRankPreCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
_BT(_M,"ctor",3566)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_mainCell_tm")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initLabelOutline()
end
_B(_M,"initLabelOutline",1421,"_creatEventTb",533,"createTabSound",533,"setData",7786,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRewardCell=_RT"clanBattleBoss.cell.CleanBattleBossRewardCell"
_BT(_M,"ctor",4614)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_rewardCell_tm")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,70,10,1,70)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=CleanBattleBossRewardCell:new(3)
b:setCellType("RewardCell")
return b
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",7875,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRechargeCell",function(...) module(...,_SM"clanBattle.clanBattleBoss.cell.CleanBattleBossRechargeCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
CleanBattleBossRewardCell=_RT"clanBattleBoss.cell.CleanBattleBossRewardCell"
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_dailyGiftCell_tm")
a:addChild(a.panel)
a.img_icon1=a.panel:getUIByName("Image_CS")
a.img_icon2=a.panel:getUIByName("Image_GR")
a.img_icon3=a.panel:getUIByName("Image_JT")
a.lb_name=a.panel:getUIByName("Label_desc")
a.lb_remainNum=a.panel:getUIByName("Label_num")
a.lb_price=a.panel:getUIByName("Label_cost")
a.lb_soldOut=a.panel:getUIByName("Label_noTimes")
a.btn_buy=a.panel:getUIByName("Button_buy")
a.panel:getUIByName("Label_num1"):setVisible(false)
a.img_gift=a.panel:getUIByName("Image_libaoKUANG")
a.img_gift:setTouchEnabled(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,80,5,1,80)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=CleanBattleBossRewardCell:new(4)
b:setCellType("RewardCell")
return b
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.super.setData(a,b,c)
for d=1,3 do
a["img_icon"..d]:setVisible(a.data.id==d)
end
a.lb_name:setText(a.data.name)
a.lb_price:setText(a.data.displayprice..lang("ui_49"))
a._listView:resetData(a.data.reward_item)
local e=a._dataClass._rechargeTime[a.data.id]
local f=math.max(0,a.data.limitisnum-e)
a.lb_remainNum:setText(f)
if e==a.data.limitisnum then
a.lb_soldOut:setVisible(true)
a.lb_price:setVisible(false)
g.util:shader(a.btn_buy,1)
else
a.lb_soldOut:setVisible(false)
a.lb_remainNum:setVisible(true)
g.util:shader(a.btn_buy,0)
end
end
function buyCallback(a)
local b=a.data
local c="04"
local d=19
local e=b[g.mainData_TM.userdata.platform]
local f=g.databaseManager_TM.payReader:getRowById(e)
local h=g.mainData_TM.bagData:getNumByTempId(f.moneytransferticket)
a._proxy:funcTip(string.format("id=%d 的代金券数量：%d",e,h))
if h>0 then
return a._proxy:useVoucherRequest(b.id)
end
a._proxy:funcTip("直购参数",{d,b.id,e})
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,b.id,e}
)
end end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",5118)
_BT(_M,"setData",6176)
_B(_M,"dispose",2938) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRobCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
HeadIcon=_RU"headIcon.headIcon"
_BT(_M,"ctor",4158)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_plunderCell_tm")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name_1")
a.lb_playerName=a.panel:getUIByName("Label_name_2")
a.lb_score=a.panel:getUIByName("Label_num")
a.lb_fc=a.panel:getUIByName("Label_zlnum")
a.btn_attack=a.panel:getUIByName("Button_lueduo")
a.lb_attack=a.panel:getUIByName("Label_lueduo")
a.img_cantAttack=a.panel:getUIByName("Image_yilueduo")
a.img_cantRevenge=a.panel:getUIByName("Image_yifuchou")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",7471,"createTabSound",1957,"setData",8174,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513,"createHeadIcon",5983) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossRobRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
HeadIcon=_RU"headIcon.headIcon"
_BT(_M,"ctor",4060)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_PlunderingRecordsCell_tm")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name_1")
a.lb_playerName=a.panel:getUIByName("Label_name_2")
a.lb_score=a.panel:getUIByName("Label_num")
a.lb_fc=a.panel:getUIByName("Label_zlnum")
a.lb_success=a.panel:getUIByName("Image_win")
a.lb_fail=a.panel:getUIByName("Image_lose")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",7982,"addNoter",1,"removeNoter",2,"dispose",2811,"createWidgetTable",3513,"createHeadIcon",5983) end)
_R("game/game_TM/modules_TM/clanBattleBoss/cell/CleanBattleBossUseGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RT"clanBattleBoss.CleanBattleBossProxy"
_BT(_M,"ctor",4061)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_ordernumberCell_tm")
a:addChild(a.panel)
a.img_kuang1=a.panel:getUIByName("Image_BGKUANG")
a.img_kuang2=a.panel:getUIByName("Image_BGKUANG_1")
a.img_kuang3=a.panel:getUIByName("Image_BGKUANG_2")
a.img_icon1=a.panel:getUIByName("Image_13")
a.img_icon2=a.panel:getUIByName("Image_LD")
a.img_icon3=a.panel:getUIByName("Image_FC")
a.lb_desc=a.panel:getUIByName("Label_describe")
a.tfd_exchangeNum=a.panel:getUIByName("TextField_23")
a.lb_challengeNum=a.panel:getUIByName("Label_num3")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",5751,"createTabSound",3333,"setData",6876,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513,"refreshExchangeNum",5159) end)
