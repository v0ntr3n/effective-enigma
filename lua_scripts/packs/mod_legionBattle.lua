local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/legionBattle/LegionBattleMapScene",function(...) module(...,_SU"BaseScene",_PS)
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
ChatConst=_RC"ChatConst"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
LegionBattleMap=_RM"legionBattle.map.LegionBattleMap"
LegionBattleSignStatusCell=_RM"legionBattle.map.LegionBattleSignStatusCell"
LegionBattleSignEmptyCell=_RM"legionBattle.map.LegionBattleSignEmptyCell"
LegionConst=_RC"LegionConst"
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
MAP_NPC="common/qimaxiaobing_hei"
MAP_CELL_EFFECT="common/juntuanzhandouTX_ditu"
MAP_STATUS_EFFECT="common/juntuanzhandouTX_ditu_jinruzhandou"
CITY_BOX_EFFECT="common/baoxiangTX"
CITY_YAN_UP_EFFECT="common/juntuanzhandouTX_yanwu_up"
CITY_YAN_DOWN_EFFECT="common/juntuanzhandouTX_yanwu_down"
MAP_SCALE_MAX=1
MAP_SCALE_MIN=0.55
MAP_SCALE_NORMAL=0.75
_proxy=nil
signCityTb=nil
function dispose(a)
g.assetManager:removeSpriteFrameByName("clanBattleBuilding")
a:_clearTimer()
BarrageProxy:leaveRoom(function()end)
a:clearSignCitys()
a._touchPointsMap={}
a:_clearMainScene()
if a._emptyCell then
a._emptyCell:dispose()
a._emptyCell:removeFromParentAndCleanup(true)
a._emptyCell=nil
end
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
if a._soundEnv then
AudioEngine.stopEffect(a._soundEnv)
end
a._soundEnv=nil
if a._descLbl~=nil then
a._descLbl:removeFromParentAndCleanup(true)
a._descLbl=nil
end
if a._clickEventControllerLayer then
a._clickEventControllerLayer:unregisterScriptTouchHandler()
a._clickEventControllerLayer=nil
end
a:unloadEffect()
a:removeBindable()
a:removeNoter()
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)
end
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_SCORE_REWARD,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SCORE_REWARD,a)
end
if hasNotification(g.noteConst.NOTE_LEGION_MAN_SUCCESS,a)then
removeNotification(g.noteConst.NOTE_LEGION_MAN_SUCCESS,a)
end
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
a._proxy:sendLeaveMap()
a._proxy=nil
super.dispose(a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)
end
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_STOP_NUM,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_STOP_NUM,a)
end
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_PUSH_MAP,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_PUSH_MAP,a)
end
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a._initSignStatus,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_STOP_NUM,a._updateStopNum,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_PUSH_MAP,a._showTip,a)
end
_B(_M,"addBindable",2,"removeBindable",2)
function ctor(a,b)
super.ctor(a,b)
a._descLbl=nil
a._proxy=LegionBattleProxy:ins()
a._proxy:resetTimer()
g.assetManager:addSpriteFrameByName("clanBattleBuilding")
regNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a._status_change,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SCORE_REWARD,a.checkRewardPoint,a)
regNotification(g.noteConst.NOTE_LEGION_MAN_SUCCESS,a._updateSafeNum,a)
end
_B(_M,"enterShow",2988)
function dataReady(a)
a._proxy:sendEnterMap()
a:loadEffect()
a:_initLayer()
a:_initLayout()
a:addBindable()
a:addNoter()
a:_clearTimer()
if a:getFirstBattleEndTime()>0 then
a._timer=g.timerManager:addTimer(a:getFirstBattleEndTime(),nil,function()a:_timeFinished()end,1,nil,nil,0)
end
BarrageProxy:enterRoom(1,function()end)
a:checkRewardPoint()
a:sceneReady()
a:showNote()
end
function showNote(a)
local b={}
b["id"]=4
b["show_check"]=true
b["call_back"]=function(b)
a._proxy:setHideIntroduceManTag(b)
end
if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getClanBattleNoTips()then
return
end
if not a._proxy:getHideIntroduceManTag()then
g.moduleManager.open(g.panelNameConst.imageIntroductionTagPanel,b)
end
end
function _initRefreshTime(a)
if a._timeLblAdapter then return end
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_refreshTime,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
if g.mainData.mapManData:getManNum()==g.mainData.mapManData:getManMaxNum()then
a._timeLblAdapter:setLessTime(0)
else
a._timeLblAdapter:setLessTime(a:getLessTime())
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",1071)
function getLessTime(a)return g.mainData.mapManData:getAutoRefreshLessTime()or 0 end
_B(_M,"_clearTimer",2567)
function _timeFinished(a)
a:_clearTimer()
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_VSNUM)
sendNotification(g.noteConst.NOTE_LEGION_UPDATE_CITY_SIGN_NUMBER)
end
function getFirstBattleEndTime(a)
local b=g.timeManager:getServerTime()
local c,d,e,f,h=a._proxy:getAllBattleFightTimer()
local i=g.databaseManager.clanBattleConfigReader:getBattleLastTime()
local j=e+i
return j-b
end
function sceneReady(a)
super.sceneReady(a)
a:setContentPos(0,0)
if a._soundEnv==nil then
a._soundEnv=AudioEngine.playEffectByID(110)
end
end
function _initLayer(a)
a._mainLayer=CCScrollView:create()
a:addChild(a._mainLayer,1)
local b=a:getTouchPriority()
a._mainLayer:setTouchPriority(b-1)
g.util:adapterNodePosition(a._mainLayer,false)
a:_initBlankLayer()
a:_initTouchLayer()
a._uiLayer=TouchGroup:create()
a:addChild(a._uiLayer,4)
a._uiLayer:setTouchPriority(b-4)
end
function _initBlankLayer(a)
a._clickEventControllerLayer=CCLayer:create()
a:addChild(a._clickEventControllerLayer,2)
a._clickEventControllerLayer:setTouchEnabled(true)
a._clickEventControllerLayer:setContentSize(g.config.designSize)
local b=a:getTouchPriority()-2
a._touchPointsMap={}
local function c(b,c)
local d=a._mainLayer:getContainer()
if b=="began"then
return true
elseif b=="moved"then
for e=1,#c/3 do
a._touchPointsMap[c[e*3]]={c[e*3-2],c[e*3-1]}
end
if a:getMapNum(a._touchPointsMap)==2 then
a._mainLayer:setTouchEnabled(false)
a._touchLayer:setTouchEnabled(false)
if not(a._touchPointsMap[0]and a._touchPointsMap[1])then
return
end
local f,g,h,i=a._touchPointsMap[0][1],a._touchPointsMap[0][2],a._touchPointsMap[1][1],a._touchPointsMap[1][2]
_global_layer_p1=d:convertToNodeSpace(ccp(f,g))
_global_layer_p2=d:convertToNodeSpace(ccp(h,i))
_global_mlayer_p1=a._mainLayer:convertToNodeSpace(ccp(f,g))
_global_mlayer_p2=a._mainLayer:convertToNodeSpace(ccp(h,i))
if not a.firsttouch then
a.firsttouch=true
a.distance=ccpDistance(_global_layer_p1,_global_layer_p2)
end
local j=ccpMidpoint(_global_mlayer_p1,_global_mlayer_p2)
local k=ccpDistance(_global_layer_p1,_global_layer_p2)
a:setZoomScale(d:getScale()*k/a.distance,j)
elseif a:getMapNum(a._touchPointsMap)==1 then
if a._touchPointsMap[0]then
if not a._oneTouch then
a._oneTouch=true
a._oldp=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])
end
local l=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])
if ccpDistance(l,a._oldp)>20 then
a._touchLayer:setTouchEnabled(false)
end
else
a._touchLayer:setTouchEnabled(false)
end
end
elseif b=="ended"then
for m=1,#c/3 do
if a._touchPointsMap[c[m*3]]then
if c[m*3]==0 or c[m*3]==1 then
a.firsttouch=false
a.distance=0
end
a._touchPointsMap[c[m*3]]=nil
end
end
if next(a._touchPointsMap)==nil then
a._mainLayer:setTouchEnabled(true)
a._touchLayer:setTouchEnabled(true)
a.firsttouch=false
a.distance=0
a._oldp=nil
a._oneTouch=false
end
end
end
a._clickEventControllerLayer:registerScriptTouchHandler(c,true,b,false)
a._clickEventControllerLayer:setTouchPriority(b)
end
_B(_M,"getMapNum",3631)
function _initTouchLayer(a)
a._touchLayer=CCLayer:create()
a:addChild(a._touchLayer,3)
local b=a:getTouchPriority()-3
SpriteTouchEvent.setTouchLayer(a._touchLayer,b)
end
function _initLayout(a)a:_initMain()a:_initUI()end
function _initMain(a)
a:_clearMainScene()
a._mainScene=LegionBattleMap:new()
local b=g.config.designSize
a._mainLayer:setViewSize(CCSize(b.width,b.height))
a._mainLayer:setContainer(a._mainScene)
a._mainLayer:setBounceable(false)
a._mainLayer:setContentOffset(ccp(0,0))
if(g.layerManager.is_need_selfAdaptation_bg)then
local c=b.width*g.layerManager.selfAdaptation_scaleX
a._mainLayer:setViewSize(CCSize(c,b.height))
a._mainLayer:setPositionX((b.width-c)/2)
end
end
function _initUI(a)
a.panel=g.baseJsonUI:new("UI_clanBattle_map")
a.scrollView=a.panel:getUIByName("ScrollView_map")
a.enemyListBtn=a.panel:getUIByName("Button_enemyList")
a.lb_note=a.panel:getUIByName("Label_notice")
a.lb_note:setText(" ")
a.img_notice=a.panel:getUIByName("Image_notice")
a.img_battle=a.panel:getUIByName("Image_battle")
a.img_bgSmall=a.panel:getUIByName("Image_bgSmall")
a.lb_zhianzhi=a.panel:getUIByName("Label_zhianzhi")
a.lb_zhianzhiNum=a.panel:getUIByName("Label_zhianzhiNum")
a.lb_enemyNum=a.panel:getUIByName("Label_enemyNum")
a.lb_refresh=a.panel:getUIByName("Label_refresh")
a.lb_refreshTime=a.panel:getUIByName("Label_refreshTime")
a.panel_reward=a.panel:getUIByName("Panel_reward")
a.lb_rewardNote=a.panel:getUIByName("Label_4")
a.img_reward=a.panel:getUIByName("Image_5")
a.lb_reward=a.panel:getUIByName("Label_reward")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_score=a.panel:getUIByName("Button_integralReward")
a.panel_show=a.panel:getUIByName("Panel_show")
a.btn_choose=a.panel:getUIByName("Button_choose")
a.btn_choose:setVisible(false)
a._imgBgPosY=a.img_bgSmall:getPositionY()
a.img_notice:setVisible(false)
a.img_battle:setVisible(false)
a.enemyListBtn:setVisible(false)
local b=a.panel:getUIByName("Label_enemyDes")
local c=b:getPositionX()
b:setPositionX(c-5)
b=a.panel:getUIByName("Label_enemyNum")
c=b:getPositionX()
b:setPositionX(c-5)
b=a.panel:getUIByName("Label_refresh")
c=b:getPositionX()
b:setPositionX(c-5)
b=a.panel:getUIByName("Label_refreshTime")
c=b:getPositionX()
b:setPositionX(c+25)
local d=a.panel:getUIByName("Image_5")
c=d:getPositionX()
d:setPositionX(c+25)
b=a.panel:getUIByName("Label_reward")
c=b:getPositionX()
b:setPositionX(c+25)
a.touchBgSmall=TouchSprite:new({creater=function()
return CCLayerColor:create(ccc4(255,0,0,0),0,0)
end})
a.touchBgSmall:ignoreAnchorPointForPosition(false)
a.touchBgSmall:setAnchorPoint(ccp(1,0.5))
a.touchBgSmall:setTouchSpritePriority(-2)
a.img_bgSmall:addNode(a.touchBgSmall)
a.touchBgSmall:setContentSize(CCSize(a.img_bgSmall:getSize().width,a.img_bgSmall:getSize().height))
a.scrollView:setVisible(false)
a.panel:setTouchEnabled(false)
a.img_bgSmall:setTouchEnabled(false)
a._uiLayer:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setSignState()
if a._proxy:getBattleState()==LegionConst.STATE_SIGN_TO_BATTLE then
a._proxy:sendGetSuccessSignInfo(function()
a:_initSignStatus()
end)
else
a:_initSignStatus()
end
local e,f=a:getFirstPos()
if e then
g.uiEffectUtil:delayDoCallback(a,1,function()
a:setContentPos(e,f)
end)
else
g.uiEffectUtil:delayDoCallback(a,1,function()
a._mainLayer:setMinAndMaxScale(MAP_SCALE_MIN,MAP_SCALE_MAX)
a._mainLayer:setZoomScale(MAP_SCALE_MIN)
end)
end
a.lb_reward:setText(g.databaseManager.clanBattleConfigReader:getClanBattleJoinRewardNum())
a:_initRefreshTime()
a:_updateSafeNum()
if g.mainData.userdata.guildmanwar_close==true then
a.panel_show:setVisible(false)
end
end
function _updateSafeNum(a)
a.lb_zhianzhiNum:setText(string.format("%s%%",g.mainData.mapManData:getSafeNum()*100))
a.lb_enemyNum:setText(string.format("%s/%s",g.mainData.mapManData:getManNum(),g.mainData.mapManData:getManMaxNum()))
if g.mainData.mapManData:getManNum()==g.mainData.mapManData:getManMaxNum()then
a._timeLblAdapter:setLessTime(0)
else
a._timeLblAdapter:setLessTime(a:getLessTime())
end
end
function _updateStopNum(a)
if g.mainData.userdata.guildmanwar_close==true then return end
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_72,false)then
else
end
end
function _setRenownNum(a)a.lb_renownNum:setText(g.mainData.userdata:getFame())end
function _showTip(a)
g.alertSuspend:showAlert(lang("legion_map_1"))
if next(a._proxy:getSignStatusData())then
AudioEngine.playEffectByID(480)
end
end
_B(_M,"_clearMainScene",4260)
function setZoomScale(a,b,c)
local d,e=MAP_SCALE_MIN,MAP_SCALE_MAX
local f=a._mainLayer:getContainer()
if not(f:getScale()==b)then
local g,h,i
i=c
g=f:convertToNodeSpace(i)
if b>=d and b<=e then
f:setScale(b)
end
h=f:convertToWorldSpace(g);
local j=ccpSub(i,h);
local k=ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j)
a._mainLayer:setContentOffset(ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j))
end
end
function _status_change(a)
local b=a._proxy:getBattleState()
if b==LegionConst.STATE_SIGN_TO_BATTLE then
local c=function()
a:_initSignStatus()
end
math.randomseed(os.clock())
g.util:performWithDelay(a,function()
a._proxy:sendGetSuccessSignInfo(c)
end,math.random(1,5))
else
a:_initSignStatus()
end
end
function _initSignStatus(a)
a:clearSignCitys()
if a.signCityTb==nil then
a.signCityTb={}
local b=a._proxy:getSignStatusData()
if a._emptyCell then
a._emptyCell:dispose()
a._emptyCell:removeFromParentAndCleanup(true)
a._emptyCell=nil
end
if not next(b)then
a._emptyCell=LegionBattleSignEmptyCell:new()
a._uiLayer:addWidget(a._emptyCell)
a._emptyCell:setPosition(ccp(g.config.designSize.width-a.img_bgSmall:getSize().width/2-a._emptyCell:getSize().width/2,480))
a._emptyCell.touchSprite:setTouchSpritePriority(-3)
g.util:adapterNodePosition(a._emptyCell,true)
return
end
local c=1
for d,e in pairs(b)do
local f=LegionBattleSignStatusCell:new()
f:setData(e.data,e.status)
f:setCallBack(function(b,c)a:setContentPos(b,c)
local d=function()
a._proxy:checkSignedLegions(e.data)
end
g.uiEffectUtil:delayDoCallback(a,30,d)
end)
if c==1 then
f:setPosition(ccp(g.config.designSize.width-150,450))
else
f:setPosition(ccp(g.config.designSize.width-300,450))
end
a._uiLayer:addWidget(f)
f.touchSprite:setTouchSpritePriority(-3)
c=c+1
table.insert(a.signCityTb,f)
g.util:adapterNodePosition(f,true)
end
if#a.signCityTb==1 then
local h=a.signCityTb[1]
h:setPosition(ccp(g.config.designSize.width-a.img_bgSmall:getSize().width/2-h:getSize().width/2,450))
g.util:adapterNodePosition(h,true)
end
end
end
function clearSignCitys(a)
if a.signCityTb then
for b,c in ipairs(a.signCityTb)do
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
a.signCityTb[b]=nil
end
end
a.signCityTb=nil
end
function getFirstPos(a)
local b,c
for d,e in pairs(a._proxy:getSignStatusData())do
b=e.data.dbItem.loaction[1]
c=e.data.dbItem.loaction[2]
return b,c
end
return nil
end
function setSignState(a)
a.state,a.sec=a._proxy:mainCheckState()
if(a.state==LegionConst.STATE_SIGN_TO_BATTLE or a.state==LegionConst.STATE_BATTLE)and a._proxy:getSecBattleLeftTime(2)>0 then
local b=function()
local b=g.mainData.legionBattleSignData:getOutPos()
if b==2 then
a.state=LegionConst.STATE_SIGN_TO_BATTLE
a.sec=a._proxy:getSecBattleLeftTime(2)
a:initTimer()
return
end
end
a._proxy:sendGetCitylistOfSigned(b)
end
if(a.state==LegionConst.STATE_BATTLE)then
math.randomseed(os.clock())
local c=math.random(5)
g.util:performWithDelay(a,function()
a._proxy:sendCitySignNumberInfo()
end,c)
end
a:initTimer()
end
function initTimer(a)
if a.sec<0 then
return
end
if not a._cd_timer then
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cdTimerClose()end,a.sec,nil,nil,0)
end
end
function cdTimeUpdate(a)
local b=tonumber(g.databaseManager.clanBattleConfigReader:getClanBattleDesCount())
local c,d,e,f=g.databaseManager.clanBattleConfigReader:getClanBattleDes()
a.img_notice:setVisible(true)
a.img_battle:setVisible(false)
local h=""
if a.state==LegionConst.STATE_SIGN then
h=string.format("<tp=1,c=2ff135,fs=24,><>%s@|",g.timeUtil:getDayTimeStringBySecond(a.sec,true))..string.format("<tp=1,c=ffc85c,fs=24,>%s@|",lang("legion_battle_sign_state_1"))
elseif a.state==LegionConst.STATE_SIGN_TO_BATTLE then
if a.sec<b then
h=string.format("<tp=1,c=2ff135,fs=24,><>%s@|",g.timeUtil:getDayTimeStringBySecond(a.sec,true))..string.format("<tp=1,c=ffc85c,fs=24,>%s@|",lang("legion_battle_sign_state_2"))
else
h=string.format("<tp=1,c=ffc85c,fs=24,>%s@|",f)
end
elseif a.state==LegionConst.STATE_BATTLE then
h=string.format("<tp=1,c=ffc85c,fs=24,>%s@|",lang("legion_battle_sign_state_3"))
a.img_notice:setVisible(false)
a.img_battle:setVisible(true)
elseif a.state==LegionConst.STATE_OTHER then
if a.sec<b then
h=string.format("<tp=1,c=2ff135,fs=24,><>%s@|",g.timeUtil:getDayTimeStringBySecond(a.sec,true))..string.format("<tp=1,c=ffc85c,fs=24,>%s@|",lang("legion_battle_sign_state_4"))
else
h=string.format("<tp=1,c=ffc85c,fs=24,>%s@|",e)
end
end
if a._descLbl~=nil then
a._descLbl:removeFromParentAndCleanup(true)
a._descLbl=nil
end
local i,j=g.richTextUtil:hypertextToTable(h)
a._descLbl=g.richTextUtil:createRichTextFromTable(i,CCSize(500,0),j)
a._descLbl:setAnchorPoint(ccp(0.5,0.5))
a._descLbl:setPosition(ccp(a.img_notice:getContentSize().width/2,a.img_notice:getContentSize().height/2))
a.img_notice:addChild(a._descLbl)
a.sec=a.sec-1
end
function cdTimerClose(a)
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
a:setSignState()
end
_B(_M,"closeHandler",531,"rankHandler",2)
function createTabEvent(a)
local b={}
b["Button_integralReward"]=function()g.moduleManager.open(g.panelNameConst.manPVPScorePanel)end
b["Button_shop"]=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_RENOWN)end
b["Button_enemyList"]=function()a:enemyListHandler()end
b["Button_back"]=function()a:closeHandler()end
b["Button_chat"]=function()g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_GUILD})end
b["Button_danmu"]=function()
g.moduleManager.open(g.panelNameConst.barragePanel)
end
b["Button_saodang"]=function()a:sweep()end
b["Button_explain"]=function()
g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,2)
end
return b
end
function enemyListHandler(a)
local b=g.mainData.mapManData
local c,d=0,0
for e,f in pairs(b.manInfoSimpleMap)do
c=c+1
end
for h,i in pairs(b.manInfoMap)do
d=d+1
end
if c~=d then
local j=function(...)
g.moduleManager.open(g.panelNameConst.manPVPEnemyListPanel)
end
local k=require("game.modules.legionBattle.map.man.ManPVPProxy"):ins()
k:getEnemyList(j)
else
g.moduleManager.open(g.panelNameConst.manPVPEnemyListPanel)
end
end
function sweep(a)
local b=g.databaseManager.randArmyConfigReader:getRowById(1)["sweep_open_lv"]
if g.mainData.userdata.level>=b then
local c=require("game.modules.legionBattle.map.man.ManPVPProxy"):ins()
local d=#c:getManInfoSimpleArray()
if d>0 then
g.moduleManager.open(g.panelNameConst.manQuickSweepPanel)
else
g.alertSuspend:showAlert(lang("translate_1524"))
end
else
g.alertSuspend:showAlert(string.format(lang("translate_357"),b))
end
end
function setContentPos(a,b,c)
a._mainLayer:getContainer():setScale(MAP_SCALE_NORMAL)
local d=g.config.designSize
a._mainLayer:setContentOffset(ccp(d.width/2-b*MAP_SCALE_NORMAL,d.height/2-c*MAP_SCALE_NORMAL))
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_TASK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shop"]=g.soundConst.SOUND_SHOP
b["Button_enemyList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_integralReward"]=g.soundConst.SOUND_UI_PAIHANGBANG
b["Button_saodang"]=g.soundConst.SOUND_TX_UI_FUBEN
return b
end
function loadEffect(a)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:loadRes(MAP_NPC)
g.assetManager:loadRes(MAP_CELL_EFFECT)
g.assetManager:loadRes(MAP_STATUS_EFFECT)
g.assetManager:loadRes(CITY_BOX_EFFECT)
g.assetManager:loadRes(CITY_YAN_UP_EFFECT)
g.assetManager:loadRes(CITY_YAN_DOWN_EFFECT)
end
function unloadEffect(a)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:removeRes(MAP_NPC)
g.assetManager:removeRes(MAP_CELL_EFFECT)
g.assetManager:removeRes(MAP_STATUS_EFFECT)
g.assetManager:removeRes(CITY_BOX_EFFECT)
g.assetManager:removeRes(CITY_YAN_UP_EFFECT)
g.assetManager:removeRes(CITY_YAN_DOWN_EFFECT)
end
_B(_M,"fixedTimeRefreshView",2)
function backScene(a)
super.backScene(a)
if a._soundEnv==nil then
a._soundEnv=AudioEngine.playEffectByID(110)
end
a._mainLayer:setTouchEnabled(true)
a._clickEventControllerLayer:setTouchEnabled(true)
a._touchLayer:setTouchEnabled(true)
a._uiLayer:setTouchEnabled(true)
end
function hideScene(a)
super.hideScene(a)
if a._soundEnv then
AudioEngine.stopEffect(a._soundEnv)
end
a._mainLayer:setTouchEnabled(false)
a._clickEventControllerLayer:setTouchEnabled(false)
a._touchLayer:setTouchEnabled(false)
a._uiLayer:setTouchEnabled(false)
a._soundEnv=nil
end
function checkRewardPoint(a)
if g.mainData.userdata.guildmanwar_close==true then return end
local b=g.mainData.mapManData:checkRewardRed()
if a.redRewardIcon==nil and b then
a.redRewardIcon=a:createRedIcon()
a.bt_score:addChild(a.redRewardIcon)
a.redRewardIcon:setPositionX(a.redRewardIcon:getPositionX()+50)
a.redRewardIcon:setPositionY(a.redRewardIcon:getPositionY()+50)
elseif a.redRewardIcon and b==false then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
end
_B(_M,"createRedIcon",5275)
function getName(a)return g.sceneNameConst.legionBattleMapScene end
function regNote(a)
regNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED,a.onChallengedPlayerChg,a)
end
function removeNote(a)removeNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED,a)end end)
_R("game/modules/legionBattle/LegionBattleProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
_ins=nil
_lst_war_info=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.battle_state=LegionConst.STATE_OTHER
a.refresh_citylist_flag=false
local b=function(b)a:otherSigned(b)end
g.network:regPushCallback(g.netConst.CS_LEGION_BATTLE_SIGN_ED,b)
end
_B(_M,"_moduleRequestMethodName",3)
function essentialData(a)
if g.mainData.legionData:getGuildID()then
return{g.mainData.legionData,g.mainData.legionBattleData,g.mainData.legionBattleFightData,g.mainData.legionBattleSignData,g.mainData.mapManData}
else
g.mainData.legionBattleSignData._my_sign_info={}
g.mainData.legionBattleSignData._my_occupied_info={}
end
return{g.mainData.legionBattleData,g.mainData.mapManData}
end
_B(_M,"parseData",2175)
function setHideIntroduceManTag(a,b)a._hideManTag=b end
function getHideIntroduceManTag(a)return a._hideManTag end
function otherSigned(a,b)
Logger.showInfo("otherSigned--%s",b)
g.mainData.legionBattleSignData:AddMySignCity(b[1])
g.mainData.legionBattleData:AddMySignCity(b[1])
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS)
end
_B(_M,"checkCanSignUp",4769)
function getSignBeginAndEndTime(a)local b,c,d,e,f=a:getAllBattleFightTimer()return b,c,f end
function getAllBattleFightTimer(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b)
local d=c.wday
local e=g.databaseManager.clanBattleConfigReader:getBattleWeek()
local f=g.databaseManager.clanBattleConfigReader:getSignUpBeginTime()
local h=f+g.databaseManager.clanBattleConfigReader:getSignUpLastTime()
local i=g.databaseManager.clanBattleConfigReader:getFirstBattleBeginTime()
Logger.showInfo("battleBeginTime_tb--%s",i)
local j=nil
local k=nil
local l=nil
local m=#e
local n={}
local o,p=nil,nil
if m==1 then
o=e[1]
if o<d then
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(o-d+7))
elseif o>d then
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(o-d))
else
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(o-d+7))
end
else
if d<e[1]then
o,p=e[m],e[1]
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(p-d))
elseif d>e[m]then
o,p=e[m],e[1]
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(p-d+7))
elseif d==e[1]then
o,p=e[m],e[2]
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(p-d))
elseif d==e[m]then
o,p=e[m-1],e[1]
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(p-d+7))
else
for q,r in ipairs(e)do
if d==r then
o,p=e[q-1],e[q+1]
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(p-d))
break
elseif d<r then
o,p=e[q-1],r
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(p-d))
break
end
end
end
end
local s,t,u,v,w,x,y
local z=false
for A,B in ipairs(n)do
s=B+f
local C=g.timeUtil:getDateByTime(s)
local D=C.wday
local E=D
local F=false
for G,H in pairs(e)do
if H==D then
x=i[G]
j=i[G]
l=j+g.databaseManager.clanBattleConfigReader:getSecondBattleBeginTimeOffset()
k=l+g.databaseManager.clanBattleConfigReader:getBattleLastTime()
F=true
end
end
if F==true then
t=B+h
u=B+j
v=B+k
y=B+l
if s<=b and b<v then
z=true
break
elseif b<s then
break
end
end
end
Logger.showInfo("signBegin----%s,%s,%s",s,b,u)
return s,t,u,v,z,w,x,y
end
_B(_M,"getOffset0Time",4021)
function CheckInSignToBattle(a)
local b=g.timeManager:getServerTime()
local c,d,e,f,h=a:getAllBattleFightTimer()
Logger.showInfo("距离下次报名--%s,%s,%s,%s,%s",c,d,e,f,h)
if b<e and b>=d then
return true,e-b
else
return false,0
end
end
function timeLOG(a,b,c)local d=g.timeUtil:getDateByTime(b)end
function checkIsAllBattleTime(a)
local b=g.timeManager:getServerTime()
local c,d,e,f,h=a:getAllBattleFightTimer()
Logger.showInfo("sign_begin,sign_end,battle_begin,battle_end,state--%s,%s,%s,%s",c,d,e,f)
if b>=e and b<f then
return true,f-b
else
return false,0
end
end
function mainCheckState(a)
if a:checkCanSignUp()==true then
local b,c=a:checkCanSignUp()
Logger.showInfo("---in报名阶段--%s",c)
a.battle_state=LegionConst.STATE_SIGN
return LegionConst.STATE_SIGN,c
elseif a:CheckInSignToBattle()==true then
local d,e=a:CheckInSignToBattle()
Logger.showInfo("---in报名到战斗之间--%s",e)
a.battle_state=LegionConst.STATE_SIGN_TO_BATTLE
return LegionConst.STATE_SIGN_TO_BATTLE,e
elseif a:checkIsAllBattleTime()==true then
local f,g=a:checkIsAllBattleTime()
Logger.showInfo("---in战斗阶段--%s",g)
a.battle_state=LegionConst.STATE_BATTLE
return LegionConst.STATE_BATTLE,g
else
local h,i=a:checkCanSignUp()
Logger.showInfo("---in其他阶段--%s",i)
a.battle_state=LegionConst.STATE_OTHER
return LegionConst.STATE_OTHER,i
end
end
function getBattleState(a)return a.battle_state end
function resetTimer(a)
a:closeTimer()
local b,c=a:mainCheckState()
Logger.showInfo("当前状态---%s,%s",b,c)
local d=function()a:changeState()end
if c<=0 then
return
end
if a.battle_state==LegionConst.STATE_OTHER then
g.mainData.legionBattleSignData:clearSignInfo()
g.mainData.legionBattleData:clearCitySignNumberInfo()
g.mainData.legionBattleData:clearWarInfo()
g.mainData.legionBattleReporteData:clearAllInfo()
end
a.timeId=g.timerManager:addTimer(c,d)
end
function getRefreshCitylistFlag(a)return a.refresh_citylist_flag end
function setRefreshCitylistFlag(a,b)a.refresh_citylist_flag=b end
function changeState(a)
a:resetTimer()
Logger.showInfo("状态切换-------------------------------------------------------------%s",a.battle_state)
if a.battle_state==LegionConst.STATE_OTHER then
a.refresh_citylist_flag=true
end
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE)
end
_B(_M,"closeTimer",3594)
function getSecBattleLeftTime(a,b)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e,f,h,i,j,k,l,m=a:getAllBattleFightTimer()
local n=m-c
return math.max(n,0)
end
function checkInAnyBattleTime(a,b)
local c=g.timeManager:getServerTime()
local d,e,f,h,i,j,k=a:getAllBattleFightTimer()
local l=k
local m=g.databaseManager.clanBattleConfigReader:getSecondBattleBeginTimeOffset()
local n=f+m
local o=g.databaseManager.clanBattleConfigReader:getBattleLastTime()
Logger.showInfo("checkInAnyBattleTime--%s,%s,%s",f,n,o)
if b==nil then
if(c>f and c<f+o)or(c>n and c<n+o)then
Logger.showInfo("-w----")
return true
else
Logger.showInfo("-----")
return false
end
elseif b==1 then
if(c>f and c<f+o)then
return true
else
return false
end
elseif b==2 then
if(c>n and c<n+o)then
return true
else
return false
end
end
end
function getCurBattleFightRound(a)
local b=g.timeManager:getServerTime()
local c,d,e,f,h,i,j,k=a:getAllBattleFightTimer()
local l=g.databaseManager.clanBattleConfigReader:getBattleLastTime()
local m=nil
if b>e and b<f then
if b>=k then
m=2
else
m=1
end
end
return m
end
function getBattleLogData(a,b,c)
local d=g.mainData.legionBattleData:getWarInfoByCityId(b)or{}
local e=g.mainData.legionBattleData:getSignUpListInfoByCityId(b)
local f=#d
if f==1 then
local h=#e
if h==1 then
d[1].is_over=true
d[1].winner=d[1].attack_guild
end
return d
elseif f==2 then
if d[2]["attack_guildname"]==nil then
d[2]["attack_guildname"]=lang("legion_battle_undetermined")
elseif d[2]["defend_guildname"]==nil then
d[2]["defend_guildname"]=lang("legion_battle_undetermined")
end
d[2]["begin_time"]=a:getSecBattleLeftTime(2)
return d
end
return d
end
function checkCanClanBattle(a)
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:canClanBattle(b)
return c
end
function checkCanClanBattleLevel(a)
local b=g.mainData.legionData:getGuildLevel()
local c=g.databaseManager.clanBattleConfigReader:getClanBattleOpenLevel()
return(b>=c),string.format(lang("translate_2153"),c)
end
function sendSignCity(a,b,c)
if not b then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_SIGN,
function(d,e)
a:onSuccessSignCity(d,b,c)
end,
{b})
end
function onSuccessSignCity(a,b,c,d)
Logger.showInfo("onSuccessSignCity--%s",b)
if b=="ok"then
g.mainData.legionBattleSignData:AddMySignCity(c)
g.mainData.legionBattleData:AddMySignCity(c)
g.alertSuspend:showAlert(lang("legion_battle_sign_suc"))
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS)
elseif b=="lvLimit"then
g.alertSuspend:showAlert(lang("legion_lv_unenough"))
elseif b=="rankLimit"then
g.alertSuspend:showAlert(lang("legion_battle_rank_unenough"))
elseif b=="full"then
g.alertSuspend:showAlert(lang("legion_battle_sign_city_is_full"))
local e=function()
end
a:sendGetSignUpList(c,e)
elseif b=="beyond_limit"then
g.alertSuspend:showAlert(lang("legion_battle_sign_num_enmpty"))
elseif b=="memberType"then
g.alertSuspend:showAlert(lang("legion_appoint_tips3"))
elseif b=="occupied"then
g.alertSuspend:showAlert(lang("legion_battle_occupyed"))
elseif b=="signed"then
g.alertSuspend:showAlert(lang("legion_battle_had_signed"))
end
if d then
d()
end
end
function sendGetLstFightWarInfo(a,b,c)
if not b then
return
end
local d=g.mainData.legionBattleData:getLstWarInfoByCityId(b)
if d then
c()
else
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_LST_WARINFO,
function(d,e)
a:onSuccessGetLstFightWarInfo(d,b,c)
end,
{b})
end
end
function onSuccessGetLstFightWarInfo(a,b,c,d)
if not b or not c then
return
end
g.mainData.legionBattleData:addLstNewWarInfo(c,b)
if d then
d()
end
end
function sendGetWarInfo(a,b,c)
if not b then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_WARINFO,
function(d,e)
a:onSuccessGetWarInfo(d,b,c)
end,
{b})
end
function onSuccessGetWarInfo(a,b,c,d)
g.mainData.legionBattleData:AddNewWarInfo(c,b)
if d then
d()
else
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_GET_WAR_INFO_SUCCESS)
end
end
function sendGetCitylistOfSigned(a,b)
if g.mainData.legionBattleSignData:getOutPos()~=nil then
b()
return
end
local c=g.mainData.legionBattleSignData:mySignedCitysInfo()
local d=g.mainData.legionBattleSignData:myOccupiedInfo()
if next(c)==nil and next(d)==nil then
b()
return
end
local e={}
local f=1
for h,i in pairs(c)do
e[f]=i
f=f+1
end
for j,k in pairs(d)do
e[f]=k
f=f+1
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_ARR_CITYLIST,
function(c,d)
a:onSuccessGetCitylistOfSigned(c,b)
end,
{e})
end
function onSuccessGetCitylistOfSigned(a,b,c)
Logger.showInfo("onSuccessGetCitylistOfSigned--%s",b)
g.mainData.legionBattleSignData:setOutPos(b)
c()
end
function checkSignedLegions(a,b)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_join_tip1"))
return
end
Logger.showInfo("self:checkIsAllBattleTime()--%s",a:checkIsAllBattleTime())
if a:checkIsAllBattleTime()==false then
local c=function()
g.moduleManager.open(g.panelNameConst.legionBattleCountryInfoPanel,{info=b})
end
a:sendGetSignUpList(b.dbItem.id,c)
else
a:checkEnterBattleLog(b.dbItem.id)
end
end
function checkSignedLegionsList(a,b)
local c=function()
g.moduleManager.open(g.panelNameConst.legionBattleSignedLegionsPanel,{info=b})
end
a:sendGetSignUpList(b,c)
end
function checkEnterBattleLog(a,b)
Logger.showInfo("checkEnterBattleLog--%s",b)
local c=g.mainData.legionBattleData:getWarInfoByCityId(b)
local d=a:checkIsAllBattleTime()
local e=true
if d then
e=false
end
local f=function()
g.moduleManager.open(g.panelNameConst.legionBattleLogPanel,{["info"]=b,["lst_fight"]=e})
end
if d then
a:sendGetSignUpList(b,f)
else
f()
end
end
function sendGetSignUpList(a,b,c)
if not b then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_SIGNUP_LIST,
function(d,e)
a:onSuccessGetSignUpList(d,b,c)
end,
{b})
end
function onSuccessGetSignUpList(a,b,c,d)
g.mainData.legionBattleData:setSignUpListInfo(c,b)
if d then
d()
end
end
function checkEnterFight(a,b,c,d)
local e=a:checkIsAllBattleTime()
if d then
local f={}
f["city_id"]=b
f["round"]=c
if e then
f["lst_fight"]=false
else
f["lst_fight"]=true
end
g.moduleManager.open(g.sceneNameConst.legionBattleReportScene,f,true)
else
a:sendEnterFight(b,c)
end
end
function sendEnterFight(a,b,c)
if not b or not c then
return
end
g.mainData.legionBattleFightData:clearTeamListByCity(b,c)
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_ENTER,
function(d,e)
if"ok"==d then
g.mainData.legionBattleFightData:setCityId(b)
g.mainData.legionBattleFightData:setRound(c)
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GETINFO,function(d,e)
a:onSuccessEnter(d,b,c)
end,{b,c})
elseif"not_open"==d then
g.alertSuspend:showAlert(lang("legion_battle_not_begin"))
elseif"over"==d then
g.alertSuspend:showAlert(lang("legion_battle_is_end"))
end
end,
{b,c})
end
function onSuccessEnter(a,b,c,d)
local e=b["ret"]
if 0==e then
g.alertSuspend:showAlert(lang("legion_battle_not_begin"))
return
elseif 3==e then
g.mainData.legionBattleFightData:setFightEndByCityAndRound(c,d)
g.alertSuspend:showAlert(lang("legion_battle_is_end"))
return
else
local f=b["attack_queue"]
local h=b["defend_queue"]
local i=b["record"]
local j=b["streakList"]
g.mainData.legionBattleFightData:initTeamByCityAndRound(c,d,f,h)
local k={}
k["inspirate"]=b["inspirate"]
k["buyStreak"]=b["buyStreak"]
k["lst_inspire_time"]=b["ins_time"]
g.mainData.legionBattleFightData:setBuyInfoByIdAndRound(c,d,k)
local l={}
l["city_id"]=c
l["round"]=d
if 1==e then
g.moduleManager.open(g.sceneNameConst.legionBattleReadyScene,l,true)
elseif 2==e then
g.mainData.legionBattleFightData:clearAttackInfo(c,d)
g.mainData.legionBattleFightData:addAttackInfo(i)
g.mainData.legionBattleFightData:setStreakList(c,d,j)
g.mainData.legionBattleFightData:setCurStartFightNum(i["num"])
g.moduleManager.open(g.sceneNameConst.legionBattleFightScene,l,true)
elseif 4==e then
g.moduleManager.open(g.sceneNameConst.legionBattleReadyScene,l,true)
end
end
end
function getWinBattleReward(a,b,c)
if not b or not c then
return
end
local d=g.databaseManager.clanBattleCityReader:getClanBattleCityByID(b)
local e=nil
if LegionConst.LEADER==c or LegionConst.VICE_LEADER==c then
e={"leader_reward_half","normal_reward_half"}
elseif LegionConst.ORDINARY_MEMBER==c or LegionConst.ELDERS==c then
e={"normal_reward_half"}
end
if e then
local f={}
for h,i in pairs(e)do
local j=d[i]
for k,l in pairs(j)do
local m={}
for n,o in pairs(l)do
m[n]=o
end
table.insert(f,m)
end
end
return f
end
end
function checkSignCondictions(a)
if a:checkCanClanBattle()~=true then
Logger.showInfo("没有权限---")
return false,lang("legion_appoint_tips3")
end
local b,c=a:checkCanClanBattleLevel()
if not b then
return false,c
end
local d=g.mainData.legionBattleSignData
if d:getCurSignNum()>=d:getMaxSignNum()then
Logger.showInfo("没有报名次数---")
return false,lang("legion_battle_sign_num_enmpty")
end
if a:checkCanSignUp()==false then
Logger.showInfo("不在报名时间内---")
return false,lang("legion_battle_sign_is_end")
end
return true
end
function getGuildMemberType(a)return g.mainData.legionData:getGuildMemberType()end
function getSignStatusData(a)
local b={}
if not(a:getBattleState()==LegionConst.STATE_OTHER)then
local c=g.mainData.legionBattleSignData:mySignedCitysInfo()
for d,e in ipairs(c)do
local f=g.mainData.legionBattleData:getCityInfoById(e)
if a:checkCanSignUp()then
b[e]={data=f,status=LegionConst.SIGN_CITY_STATUS_2}
else
b[e]={data=f,status=LegionConst.SIGN_CITY_STATUS_3}
end
end
end
local h=g.mainData.legionBattleData:getCityInfoByGuideId(g.mainData.legionData:getGuildID())
for i,j in pairs(h)do
b[i]={data=j,status=LegionConst.SIGN_CITY_STATUS_1}
end
return b
end
function getNextCityRewardTime(a,b)
local c=false
local d=g.mainData.legionBattleSignData:myOccupiedInfo()
if d then
for e,f in pairs(d)do
if b and b==f then
c=true
break
end
end
end
if not c then
return
end
local h=g.timeManager:getServerTime()
local i=g.timeUtil:getToday0AmTimeStamp(h)
local j=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local k=j["reward_time"][1]
local l=j["reward_time"][2]
local m=i+g.timeUtil:getSecondByStr(k)
local n=i+g.timeUtil:getSecondByStr(l)
if h>n then
local o=m+24*60*60
if o>h then
return{o}
end
else
if h<m then
return{m}
elseif h>m then
return{n}
end
end
end
function sendGetRewardTimeMemberType(a,b,c,d,e)
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_REWARD_TYPE,
function(a,b)
if a then
d["member_type"]=a
e(d)
else
g.alertSuspend:showAlert(lang("legion_battle_reward_time_error"))
end
end,
{b,c})
end
function checkCanGetCityReward(a,b)
if not b then
return
end
local c=g.mainData.legionBattleFightData:getCanGetRewardByCity(b)
if not c then
g.alertSuspend:showAlert(lang("legion_cannot_get_reward"))
return
end
return true
end
function sendGetCityReward(a,b,c)
if not a:checkCanGetCityReward(b)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_CITY_REWARD,
function(d,e)
a:onSuccessGetCityReward(d,b,c)
end,
{b,c})
end
function onSuccessGetCityReward(a,b,c,d)
if"ok"==b.ret then
g.mainData.legionBattleFightData:setCityRewardHaveGet(c,d)
local e=b.member_type
local f=a:getWinBattleReward(c,e)
if f then
g.rewardManager:addRewardsByFixTb(f,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)
end
elseif"time_error"==b.ret then
g.alertSuspend:showAlert(lang("legion_battle_reward_time_error"))
elseif"have_received"==b.ret then
g.mainData.legionBattleFightData:setCityRewardHaveGet(c)
g.alertSuspend:showAlert(lang("have_get_reward"))
elseif"guild_error"==b.ret then
g.alertSuspend:showAlert(lang("have_get_reward"))
elseif"join_error"==b.ret then
g.alertSuspend:showAlert(lang("legion_battle_jointime_error"))
end
end
function checkCanShowLegionBattleEnter(a)
local b=g.mainData.userdata.guildwar_close
if not b then
local c=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_70)
if c then
if a:checkIsAllBattleTime()then
return true
end
end
end
end
function resetLegionDatas(a)
g.mainData.legionBattleData:resetState()
g.mainData.legionBattleSignData:resetState()
end
function sendEnterMap(a)
local b=g.mainData.legionBattleSignData:mySignedCitysInfo()or{}
local c=g.mainData.legionBattleSignData:myOccupiedInfo()or{}
local d={}
for e,f in pairs(b)do
table.insert(d,f)
end
for h,i in pairs(c)do
table.insert(d,i)
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_ENTER_MAP,
function(b,c)
local d=a:getCurBattleFightRound()
g.mainData.legionBattleData:initBattleNumberInfo(b,d)
end,
{d})
end
function sendLeaveMap(a)
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_LEAVE_MAP,
function(a,b)
g.mainData.legionBattleData:clearBattleNumberInfo()
end)
end
function getVsNumsInfoByGuideId(a,b)
return g.mainData.legionBattleData:getBattleNumberInfoByCityId(b,a:getCurBattleFightRound())
end
function getIsInBattleByCity(a,b)
local c=g.mainData.legionBattleData:getSignNumberByCity(b)
if c and c>0 then
local d=a:getCurBattleFightRound()or 0
if d==1 then
if c>=2 then
return true
end
elseif d==2 then
if c>=3 then
return true
end
end
end
end
function sendCitySignNumberInfo(a,b)
local c=g.mainData.legionBattleData:getCitySignNumberInfo()
if c then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_CITY_SIGN,
function(a,b)
g.mainData.legionBattleData:setCitySignNumberInfo(a)
end,
{})
end
function sendGetSuccessSignInfo(a,b)
if not g.mainData.legionData:getGuildID()or g.mainData.legionBattleSignData:getIsSendSignServer()then
if b then
b()
end
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_SIGN_INFO,
function(a,c)
g.mainData.legionBattleSignData:parseData(a)
g.mainData.legionBattleSignData:setIsSendSignServer(true)
if b then
b()
end
end,
{g.mainData.legionData:getGuildID()})
end
function showFailSignPanel(a)
local b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_70)
if not b then
return
end
a:mainCheckState()
local c=a:getBattleState()
if c==LegionConst.STATE_SIGN_TO_BATTLE or c==LegionConst.STATE_BATTLE then
local d=g.mainData.legionBattleData:getSignFailTag()
if d then
return
end
local e=g.mainData.legionBattleSignData:mySignedCitysInfo()
if not e or next(e)==nil then
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_ALL_SIGN_LIST,function(a,b)
local c=a["cityInfo"]
if c and next(c)then
local d=""
local e=#c
for f,h in pairs(c)do
local i=g.databaseManager.clanBattleCityReader:getClanBattleCityByID(h)
d=d..i["city_name"]
if f~=e then
d=d..lang("ui_595")
end
end
local j=lang("translate_1208")
local k=string.format(lang("translate_1209"),d)
local l=lang("translate_1210")
local m=j..k..l
g.alertManager:showConfirmAlert(nil,m,lang("friend_18"))
end
end,{g.mainData.legionData:getGuildID()})
end
g.mainData.legionBattleData:setSignFailTag(true)
else
g.mainData.legionBattleData:setSignFailTag(false)
end
end end)
_R("game/modules/legionBattle/LegionBattleRedManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil
_B(_M,"ins",951,"dispose",167)
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SCORE_REWARD,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_MAN_NUM,a)
end
_B(_M,"ctor",960)
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SCORE_REWARD,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_MAN_NUM,a.updateRedState,a)
end
function updateRedState(a,b)
local c=b.data
local d=c["key"]
local e=c["isShow"]
a._red_states[d]=e
if e then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_WOELD,isShow=e})
else
local f=false
for h,i in pairs(a._red_states)do
f=f or i
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_WOELD,
isShow=f})
end
end end)
_R("game/modules/legionBattle/enroll/LegionBattleCountryInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
function addNoter2(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a.updateLayout,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a.resetState,a)
end
function removeNoter2(a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)
end
function loadRes(a)
g.assetManager:loadRes("raffle/choujiangjmTX_machao")
g.assetManager:loadRes("raffle/choujiangjmTX_diaochan")
g.assetManager:loadRes("raffle/zhaomushenjiangTX")
end
function removeRes(a)
g.assetManager:removeRes("raffle/choujiangjmTX_machao")
g.assetManager:removeRes("raffle/choujiangjmTX_diaochan")
g.assetManager:removeRes("raffle/zhaomushenjiangTX")
end
function dispose(a)
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
a:removeNoter2()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a:loadRes()
a._data=c.info
a.city_id=a._data.dbItem.id
a.reward_data={}
a.reward_data[1]=a._data.dbItem["normal_reward"][1]
if a._data.dbItem["normal_reward"][2]==nil then
a.reward_data[2]={}
else
a.reward_data[2]=a._data.dbItem["normal_reward"][2]
end
a.reward_data[3]=a._data.dbItem["leader_reward"][1]
a.signedLegions=g.mainData.legionBattleData:getSignUpListInfoByCityId(a._data.dbItem.id)
a._proxy=LegionBattleProxy:ins()
a._cd_timer=nil
a:initLayout()
a:dataReady()
end
function dataReady(a)a:addNoter2()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_baoming")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.tfd_lv=a._panel:getUIByName("Label_level")
a.tfd_guidename=a._panel:getUIByName("Label_clanName")
a.tfd_condition=a._panel:getUIByName("Label_tiaojian")
a.Panel_battle=a._panel:getUIByName("Panel_battle")
a.tfd_lefttime=a._panel:getUIByName("Label_leftTime")
a.tfd_lv_t=a._panel:getUIByName("Label_LV")
a.tfd_lefttime:setText(lang("legion_battle_sign_start"))
a.tfd_city=a._panel:getUIByName("Label_name")
a.img_bg=a._panel:getUIByName("Image_6")
a.img_city=a._panel:getUIByName("Image_city")
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-3)
a.zhandouliNumber:setPosition(ccp(1,5))
a.Panel_battle:addChild(a.zhandouliNumber)
a.tb_img_rew={}
for b=1,3 do
a.tb_img_rew[b]=a._panel:getUIByName("Image_frame"..b)
end
a.lb_1=a._panel:getUIByName("Label_explain1")
a.lb_2=a._panel:getUIByName("Label_explain2")
local c,d,e,f=g.databaseManager.clanBattleConfigReader:getClanBattleDes()
a.lb_1:setText(c)
a.lb_2:setText(d)
a:setOutSideClose(true)
a.btn_baoming=a._panel:getUIByName("Button_baoming")
a.btn_baoming:enableTitleStroke(ccc3(0x9e,0x37,0x0f),2,true)
g.util.addLabelStrokeHex(a.tfd_city,"4f2000")
a:updateLayout()
a.can_signup,a.sec=a._proxy:checkCanSignUp()
a:initTimer()
end
function updateLayout(a)
a.tfd_condition:setText(string.format(lang("legion_battle_lv_cansign"),g.databaseManager.clanBattleCityReader:getSignLimitLv(a._data.dbItem.id)))
a.zhandouliNumber:setText(a._data.fight_force)
a.tfd_lv:setText(a._data.guild_level)
a.tfd_guidename:setText(a._data.guild_name)
a.tfd_city:setText(a._data.dbItem.city_name)
local b=string.format(g.resPathConst.GameImage.."clanBattleBuilding/%s.png",a._data.dbItem.pic_big)
a.img_city:loadTexture(b)
if a._data.guild_id==0 then
a.tfd_lv:setVisible(false)
a.tfd_lv_t:setVisible(false)
a.tfd_guidename:setText(lang("legion_battle_sign_none_signed"))
a.tfd_guidename:setColor(ccc3(0x2f,0xf1,0x35))
a.Panel_battle:setVisible(false)
end
for c=1,3 do
if next(a.reward_data[c])==nil then
a.tb_img_rew[c]:setVisible(false)
a._panel:getUIByName("Label_name2"):setVisible(false)
else
local d=g.priceIconFactory:createIconByTable(a.reward_data[c],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
d:setAnchorPoint(CCPoint(0.5,0.5))
d:setPosition(ccp(0,0))
a.tb_img_rew[c]:addChild(d)
end
end
local e=g.mainData.legionBattleSignData
if e:cityIsSignedByMyGuide(a._data.dbItem.id)==true then
a.btn_baoming:setTitleText(lang("ui_405"))
else
if a._proxy:checkCanSignUp()==false then
a.btn_baoming:setTitleText(lang("ui_405"))
else
g.util:shader(a.btn_baoming,0)
a.btn_baoming:setTouchEnabled(true)
end
end
if not g.mainData.legionData:getGuildID()then
g.util:shader(a.btn_baoming,1)
a.btn_baoming:setTouchEnabled(false)
end
end
function resetState(a)
if a._proxy:mainCheckState()==LegionConst.STATE_BATTLE then a:close()return end
a:updateLayout()
a.can_signup,a.sec=a._proxy:checkCanSignUp()
a:initTimer()
end
function initTimer(a)
if a.can_signup==true then
if not a._cd_timer then
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cdTimerClose()end,a.sec,nil,nil,0)
end
else
if a._proxy:mainCheckState()==LegionConst.STATE_OTHER then
a.tfd_lefttime:setText(lang("legion_battle_sign_is_not_begin"))
else
a.tfd_lefttime:setText(lang("legion_battle_sign_is_end"))
end
end
end
function cdTimeUpdate(a)
a.tfd_lefttime:setText(lang("legion_battle_sign_start")..string.format("%s",g.timeUtil:getTimeString(a.sec)))
a.sec=a.sec-1
end
_B(_M,"cdTimerClose",143)
function createEventTable(a)
local b={}
b["Button_zhanbao"]=function()a._proxy:checkEnterBattleLog(a._data.dbItem.id)end
b["Button_baoming"]=function()
if a._proxy:getBattleState()~=LegionConst.STATE_SIGN_TO_BATTLE and a._proxy:getBattleState()~=LegionConst.STATE_SIGN then
g.alertSuspend:showAlert(lang("legion_battle_not_open"))
return
end
a._proxy:checkSignedLegionsList(a._data.dbItem.id)
end
return b
end
function openConfirm(a)
local b=g.mainData.legionBattleSignData
if b:getCurSignNum()>=b:getMaxSignNum()then
g.alertSuspend:showAlert(lang("legion_battle_sign_num_enmpty"))
return
end
local c=g.mainData.legionBattleSignData
g.moduleManager.open(g.panelNameConst.legionBattleSignConfirm,{info=a._data})
end
function createTabSound(a)
local b={}
b["Button_zhanbao"]=g.soundConst.SOUND_TASK
b["Button_baoming"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function sendSignHandler(a)
local b=g.mainData.legionBattleSignData
if b:getCurSignNum()>=b:getMaxSignNum()then
g.alertSuspend:showAlert(lang("legion_battle_sign_num_enmpty"))
return
end
if g.mainData.legionBattleData:getHadSignedLegionsNum(a.city_id)>=LegionConst.LEGION_BATTLE_SIGN_CITY_NUM then
g.alertSuspend:showAlert(lang("legion_battle_sign_city_is_full"))
return
end
if b:getCurSignNum()>=b:getMaxSignNum()then
Logger.showInfo("没有报名次数---")
g.alertSuspend:showAlert(lang("legion_battle_sign_num_enmpty"))
return
end
local c=function()
a:updateLayout()
end
a._proxy:sendSignCity(a._data.dbItem.id,c)
end
function getName(a)return g.panelNameConst.legionBattleCountryInfoPanel end
function getGuideName(a)return"LegionBattleCountryInfoPanel"end end)
_R("game/modules/legionBattle/enroll/LegionBattleLogCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
function ctor(a)
super.ctor(a)
a.path_win=string.format("%s%s.png",g.resPathConst.UiSource.."clanBattle/","clanBattle_sheng")
a.path_fail=string.format("%s%s.png",g.resPathConst.UiSource.."clanBattle/","clanBattle_bai")
a.path_battling=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_zhandouzhong2")
a.path_enterbattling=string.format("%s%s.png",g.resPathConst.UiSource.."clanBattle/","clanBattle_jinruzhandou")
a._proxy=LegionBattleProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_clanBattle_zhankuangItem")
a:addChild(a.panel)
a.tfd_num=a.panel:getUIByName("Label_num")
a.tfd_name1=a.panel:getUIByName("Label_clanName1")
a.tfd_name2=a.panel:getUIByName("Label_clanName2")
a.img_red=a.panel:getUIByName("Image_red")
a.img_blue=a.panel:getUIByName("Image_blue")
a.btn_enter=a.panel:getUIByName("Button_battle")
a.img_legion_red=a.panel:getUIByName("Image_red")
a.img_legion_blue=a.panel:getUIByName("Image_blue")
a.tfd_num=a.panel:getUIByName("Label_num")
a.tfd_lefttime=a.panel:getUIByName("Label_leftTime")
a.tfd_canzhan1=a.panel:getUIByName("Label_canzhan1")
a.tfd_canzhan2=a.panel:getUIByName("Label_canzhan2")
a._btn_report=a.panel:getUIByName("Button_zhanbao")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_battle"]=function()
a._proxy:checkEnterFight(a.data.city_id,a.data.round)
if a._proxy:checkIsAllBattleTime()==false then
return
end
end
b["Button_zhanbao"]=function()
a._proxy:checkEnterFight(a.data.city_id,a.data.round,a._is_report)
end
return b
end
function createTabSound(a)
local b={}
b["Button_battle"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b)
Logger.showInfo("LegionBattleLogCell--%s--%s",b,a._proxy:checkInAnyBattleTime())
a.data=b
a._btn_report:setVisible(false)
local c=a._proxy:getBattleState()
if c~=LegionConst.STATE_BATTLE then
if b.attack_guild and b.defend_guild then
a._is_report=true
a._btn_report:setVisible(true)
end
else
local d=g.timeManager:getServerTime()
local e,f,h,i=a._proxy:getAllBattleFightTimer()
local j=g.databaseManager.clanBattleConfigReader:getBattleLastTime()
local k=false
if b.round==1 then
if d>h+j then
k=true
end
elseif b.round==2 then
if d>i then
k=true
end
end
if k and b.attack_guild and b.defend_guild then
a._is_report=true
a._btn_report:setVisible(true)
end
end
local l=g.mainData.legionData:getGuildID()or 0
if b.is_my_fight==false and l~=b.attack_guild and b.defend_guild~=l then
a.btn_enter:loadTextureNormal(a.path_battling)
a.btn_enter:setTouchEnabled(false)
else
a.btn_enter:loadTextureNormal(a.path_enterbattling)
a.btn_enter:setTouchEnabled(true)
end
a.btn_enter:setVisible(not b.is_over)
if a._proxy:checkInAnyBattleTime(b.round)==false then
a.btn_enter:setVisible(false)
end
if b.defend_guildname==nil or b.attack_guildname==nil then
a.btn_enter:setVisible(false)
end
if b.defend_guildname~=nil and b.attack_guildname~=nil and b.is_over==false and a._proxy:checkInAnyBattleTime(b.round)==true and b.is_my_fight==true then
local m=g.mainData.legionBattleData:getBattleNumberInfoByCityId(b.city_id,b.round)
a.tfd_canzhan1:setVisible(true)
a.tfd_canzhan2:setVisible(true)
if m~=nil then
for n,o in pairs(m)do
if n==b.attack_guild then
a.tfd_canzhan1:setText(lang("legion_battle_vs_num")..o)
elseif n==b.defend_guild then
a.tfd_canzhan2:setText(lang("legion_battle_vs_num")..o)
end
end
else
a.tfd_canzhan1:setText(lang("legion_battle_vs_num").. 0)
a.tfd_canzhan2:setText(lang("legion_battle_vs_num").. 0)
end
else
a.tfd_canzhan1:setVisible(false)
a.tfd_canzhan2:setVisible(false)
end
a.img_red:setVisible(b.is_over and b.winner~=nil)
a.img_blue:setVisible(b.is_over and b.winner~=nil)
a.tfd_name1:setText(b.attack_guildname)
a.tfd_name2:setText(b.defend_guildname)
a.tfd_num:setText(b.round)
if b.winner~=nil then
if b.winner==b.attack_guild then
a.img_red:loadTexture(a.path_win)
a.img_blue:loadTexture(a.path_fail)
else
a.img_red:loadTexture(a.path_fail)
a.img_blue:loadTexture(a.path_win)
end
end
if b.begin_time~=nil and b.begin_time>0 and a._proxy:getBattleState()==LegionConst.STATE_BATTLE then
a.sec=b.begin_time
a:initTimer()
a.tfd_lefttime:setText(" ")
else
a.tfd_lefttime:setVisible(false)
end
a:setBtnState()
end
_B(_M,"initTimer",5205)
function cdTimeUpdate(a)
a.tfd_lefttime:setText(string.format("%s",g.timeUtil:getTimeString(a.sec))..lang("legion_battle_sign_state_5"))
a.sec=a.sec-1
end
function cdTimerClose(a)
if a.data.is_my_fight==false then
a.btn_enter:loadTextureNormal(a.path_battling)
a.btn_enter:setTouchEnabled(false)
end
a.btn_enter:setVisible(true)
a.tfd_lefttime:setVisible(false)
sendNotification(NOTE_LEGION_BATTLE_LOG_CHANGE)
if a._cd_timer~=nil then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
end
_B(_M,"setBtnState",2)
function dispose(a)
Logger.showInfo("self._cd_timer---")
if a._cd_timer~=nil then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
a.panel=nil
a.data=nil
super.dispose(a)
end end)
_R("game/modules/legionBattle/enroll/LegionBattleLogPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
LegionBattleLogCell=_RM"legionBattle.enroll.LegionBattleLogCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
function addNoter2(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_GET_WAR_INFO_SUCCESS,a.refreshList,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,a.refreshList,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_LOG_CHANGE,a.rePullNetInfo,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,a.refreshList,a)
end
function removeNoter2(a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_GET_WAR_INFO_SUCCESS,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_LOG_CHANGE,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,a)
end
_B(_M,"loadRes",2,"removeRes",2)
function dispose(a)
a._listViewAdapter:dispose()
a.city_id=nil
a.war_info=nil
a:removeNoter2()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a:loadRes()
a.city_id=c.info
a._lst_fight=c.lst_fight
a._proxy=LegionBattleProxy:ins()
a:initLayout()
a:addNoter2()
a:dataReady()
end
_B(_M,"dataReady",2)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_zhankuang")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_logList=a._panel:getUIByName("ListView_bg")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_logList,LegionBattleLogCell,210,5,1,210,0)
a:setOutSideClose(true)
local b=function()
a:refreshList()
end
if a._lst_fight then
a._proxy:sendGetLstFightWarInfo(a.city_id,b)
else
a._proxy:sendGetWarInfo(a.city_id,b)
end
end
function refreshList(a)
if a._lst_fight then
local b=g.mainData.legionBattleData:getLstWarInfoByCityId(a.city_id)or{}
a._listViewAdapter:resetData(b)
else
a.war_info=a._proxy:getBattleLogData(a.city_id)
a.city_info=g.mainData.legionBattleData:getSignUpListInfoByCityId(a.city_id)
local c=a.war_info
a._listViewAdapter:resetData(c)
end
end
function rePullNetInfo(a)
local b=function()
a:refreshList()
end
a._proxy:sendGetSignUpList(a.city_id,b)
end
function backPanel(a)super.backPanel(a)a:refreshList()end
_B(_M,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.legionBattleLogPanel end end)
_R("game/modules/legionBattle/enroll/LegionBattleSignConfirm",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
_B(_M,"addNoter",2,"removeNoter",2,"dispose",959)
function ctor(a,b,c)
super.ctor(a)
a.city_id=c.info
a._proxy=LegionBattleProxy:ins()
a:initLayout()
a:dataReady()
end
_B(_M,"dataReady",137)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_confirm")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.tfd_guidename=a._panel:getUIByName("Label_clanName")
a.tfd_hadsigned=a._panel:getUIByName("Label_cityName")
a.tfd_num=a._panel:getUIByName("Label_num")
a:setOutSideClose(true)
a:updateLayout()
end
function updateLayout(a)
a.guide_id=g.mainData.legionData:getGuildID()
a.tfd_guidename:setText(g.mainData.legionData:getGuildName())
a.signedCityId=g.mainData.legionBattleSignData:getMySignedCityId()
a.city_info=g.mainData.legionBattleData:getCityInfoById(a.signedCityId)
Logger.showInfo("self.city_info--%s",a.city_info)
a.signedNum=g.mainData.legionBattleSignData:getCurSignNum()
if a.signedNum==0 then
a.tfd_hadsigned:setText(" ")
else
a.tfd_hadsigned:setText(a.city_info.dbItem.city_name)
end
a.tfd_num:setText(g.mainData.legionBattleSignData:getMaxSignNum()-a.signedNum)
end
function createEventTable(a)
local b={}
b["Button_confirm"]=function()a:sendSignHandler()end
b["Button_cancel"]=function()a:close()end
return b
end
_B(_M,"createTabSound",3348)
function sendSignHandler(a)
local b=g.mainData.legionBattleSignData
local c=g.databaseManager.clanBattleCityReader:getSignLimitLv(a.city_id)
local d=g.mainData.legionData:getGuildLevel()
if c>d then
tip_str=string.format(lang("legion_copy_open_limit"),c)
g.alertSuspend:showAlert(tip_str)
end
local e,f=a._proxy:checkSignCondictions()
if e==false then
g.alertSuspend:showAlert(f)
return
end
if a._proxy:checkCanSignUp()==false then
g.alertSuspend:showAlert(lang("legion_battle_sign_is_end"))
a:close()
return
end
local h=function()
a:close()
end
a._proxy:sendSignCity(a.city_id,h)
end
function getName(a)return g.panelNameConst.legionBattleSignConfirm end end)
_R("game/modules/legionBattle/enroll/LegionBattleSignedLegionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1019)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_clanBattle_baomingItem")
a:addChild(a.panel)
a.tfd_name=a.panel:getUIByName("Label_name")
a.tfd_battle=a.panel:getUIByName("Label_battle")
a.tfd_level=a.panel:getUIByName("Label_level")
a._lb_point=a.panel:getUIByName("Label_devote")
end
function setData(a,b)
Logger.showInfo("LegionBattleSignedLegionCell--%s",b)
a.tfd_name:setText(b["guild_name"])
a.tfd_battle:setText(b["fight_force"])
a.tfd_level:setText(b["guild_level"])
a._lb_point:setText(b["point"]or 0)
end
_B(_M,"dispose",964) end)
_R("game/modules/legionBattle/enroll/LegionBattleSignedLegionsPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
LegionConst=_RC"LegionConst"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
_proxy=nil
LegionBattleSignedLegionCell=_RM"legionBattle.enroll.LegionBattleSignedLegionCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a.refreshList,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)end
_B(_M,"loadRes",2,"removeRes",2,"dispose",1025)
function ctor(a,b,c)
super.ctor(a)
a:loadRes()
a.city_id=c.info
a.war_info=g.mainData.legionBattleData:getWarInfoByCityId(a.city_id)
a._proxy=LegionBattleProxy:ins()
a:initLayout()
a:dataReady()
end
_B(_M,"dataReady",137)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_yibaoming")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_logList=a._panel:getUIByName("ListView_bg")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_logList,LegionBattleSignedLegionCell,56,5,1,56,0)
a.tfd_tips=a._panel:getUIByName("Label_tips1")
a._lb_point=a._panel:getUIByName("Label_devote")
a._lb_point:setText(g.mainData.legionBattleData:getTaskPoint()or 0)
a._btn_sign=a._panel:getUIByName("Button_baoming")
a._btn_sign:enableTitleStroke(ccc3(0x9e,0x37,0x0f),2,true)
a:refreshList()
a:setOutSideClose(true)
end
function refreshList(a)
a.legions_info=g.mainData.legionBattleData:getSignUpListInfoByCityId(a.city_id)
local b=function(a,b)
local c=a["point"]or 0
local d=b["point"]or 0
if c==d then
return(a["sign_time"]or 0)<(b["sign_time"]or 0)
else
return c>d
end
end
local c=a.legions_info
table.sort(c,b)
a._listViewAdapter:resetData(c)
if a._proxy:checkCanSignUp()==false then
a._btn_sign:setTouchEnabled(false)
a._btn_sign:setTitleText(lang("finished"))
g.util:shader(a._btn_sign,1)
else
local d=g.mainData.legionBattleSignData
if d:cityIsSignedByMyGuide(a.city_id)==true then
g.util:shader(a._btn_sign,1)
a._btn_sign:setTouchEnabled(false)
a._btn_sign:setTitleText(lang("ui_2402"))
end
end
a:refreshMySignState()
end
function refreshMySignState(a)
if g.mainData.legionBattleSignData:cityIsSignedByMyGuide(a.city_id)==true then
a.tfd_tips:setText(lang("legion_battle_had_signed"))
a.tfd_tips:setColor(ccc3(0x2f,0xf1,0x35))
else
a.tfd_tips:setColor(ccc3(0xdc,0x37,0x37))
a.tfd_tips:setText(lang("legion_battle_not_signed"))
end
end
function signHandler(a)
if a._proxy:checkCanSignUp()==false then
g.alertSuspend:showAlert(lang("legion_battle_sign_is_end"))
return
end
local b=g.mainData.legionBattleSignData
if b:getCurSignNum()>=b:getMaxSignNum()then
g.alertSuspend:showAlert(lang("legion_battle_sign_num_enmpty"))
return
end
local c=g.mainData.legionBattleSignData
g.moduleManager.open(g.panelNameConst.legionBattleSignConfirm,{info=a.city_id})
end
function createEventTable(a)
local b={}
b["Button_baoming"]=function()a:signHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_baoming"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function getName(a)return g.panelNameConst.legionBattleSignedLegionsPanel end end)
_R("game/modules/legionBattle/fight/LegionBattleBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
_member_type=nil
_city_id=nil
function dispose(a)
a._proxy=nil
a._member_type=nil
a._city_id=nil
a:removeNoter()
a:removeCdTimer()
super.dispose(a)
if a._listViewWithBaseCellAdapter then
a._listViewWithBaseCellAdapter:dispose()
end
a._listViewWithBaseCellAdapter=nil
a:setOutSideClose(true)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a.getRewardNoter,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionBattleProxy:ins()
a._member_type=c["member_type"]
a._city_id=c["city_id"]
a._reward_time=c["reward_time"]
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_battle_city_reward_name"))
a._img_title=a._panel:getUIByName("Image_titleBg")
local c=a._img_title:getSize()
local d=b:getSize()
a._img_title:setSize(CCSize(math.max(c.width,d.width+100),c.height))
a._btn_reward=a._panel:getUIByName("Button_confirm")
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,130)
local e=a._proxy:getWinBattleReward(a._city_id,a._member_type)
a._listViewWithBaseCellAdapter:resetData(e)
if#e>4 then
a._listViewWithBaseCellAdapter:resetData(e)
else
a:_setItemContainerData(e)
a._listViewWithBaseCellAdapter:resetData({})
end
local f=g.databaseManager.clanReader:getAllSchedule()
local h=f[a._type]
local i=g.mainData.legionData:getGuildProgress()
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local j=a._panel:getUIByName("Label_information")
local k=a._panel:getUIByName("Label_num")
local l=a._panel:getUIByName("Label_information2")
j:setText("")
k:setText("")
l:setText("")
local m=g.timeManager:getServerTime()
if a._reward_time>m then
a._left_cd=a._reward_time-m
end
if a._left_cd and a._left_cd>0 then
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
end
a._lb_left_cd=k
a._lb_left_cd:setColor(ccc3(0x2f,0xf1,0x35))
a:initCdTimer()
end
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7517)
function initCdTimer(a)
a:removeCdTimer()
if a._left_cd and a._left_cd>0 then
local b=function()
a._lb_left_cd:setText("")
a:removeCdTimer()
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0)
end
local c=function()
a._left_cd=a._left_cd-1
local b=g.timeUtil:getTimeStringBySecond(a._left_cd,true)
local c=string.format("%s%s",b,lang("after_get_reward"))
a._lb_left_cd:setText(c)
end
local d=g.timeUtil:getTimeStringBySecond(a._left_cd,true)
local e=string.format("%s%s",d,lang("after_get_reward"))
a._lb_left_cd:setText(e)
a._cd_timer=g.timerManager:addTimer(1,c,b,a._left_cd)
end
end
_B(_M,"removeCdTimer",2562)
function getRewardNoter(a,b)a:close()end
function getReward(a)a._proxy:sendGetCityReward(a._city_id,a._reward_time)end
_B(_M,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.legionBattleBoxRewardPanel end end)
_R("game/modules/legionBattle/fight/LegionBattleFightHeadCell",function(...) module(...,_SM"legionBattle.fight.LegionBattleUserHeadCell",_PS)
_B(_M,"initLayout",7146,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/legionBattle/fight/LegionBattleFightProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
_ins=nil
_city_id=nil
_round=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3,"essentialData",1493,"parseData",2175)
function setCityId(a,b)a._city_id=b g.mainData.legionBattleFightData:setCityId(b)end
_B(_M,"getCityId",45)
function setRound(a,b)a._round=b g.mainData.legionBattleFightData:setRound(b)end
_B(_M,"getRound",68)
function getUserInfoByUid(a,b,c)
return g.mainData.legionBattleFightData:getUserInfoByUid(a._city_id,a._round,b,c)
end
function getUserInfoByIndex(a,b,c)
return g.mainData.legionBattleFightData:getUserInfoByIndex(a._city_id,a._round,b,c)
end
function getTeamNumber(a,b)
return g.mainData.legionBattleFightData:getTeamNumber(a._city_id,a._round,b)
end
function getTeamKey(a,b)
return g.mainData.legionBattleFightData:getKeyDataByCityAndRound(a._city_id,a._round,b)or{}
end
function getUserRankByUid(a,b,c)
return g.mainData.legionBattleFightData:getUserRankByUid(a._city_id,a._round,b,c)
end
function getStreakNumberByUid(a,b)
local c=g.mainData.legionBattleFightData:getStreakDataByUid(a._city_id,a._round,b)
if c then
return c["streak"]
end
end
function getStreakData(a)
return g.mainData.legionBattleFightData:getStreakDataByCityAndRound(a._city_id,a._round)
end
function getShowStreakRankData(a,b,c)
local d=a:getStreakData()
b=b or 0
c=c or 0
if d then
local e=g.mainData.legionData:getGuildID()
local f={}
for h,i in pairs(d)do
local j=i["guild_id"]
local k=false
if j==e then
if i["rank"]<b then
k=true
end
else
if i["rank"]<c then
k=true
end
end
if k then
table.insert(f,i)
end
end
local l=function(a,b)
if a["streak"]==b["streak"]then
local c=a["rank"]
local d=b["rank"]
return c>d
else
return a["streak"]>b["streak"]
end
end
table.sort(f,l)
local m=10
if#f>m then
local n={}
for o=1,m do
n[o]=f[o]
end
return n
else
return f
end
return f
end
end
function getAttackInfoByFightNum(a,b)
if not b then
return
end
return g.mainData.legionBattleFightData:getAttackInfoByFightNum(a._city_id,a._round,b)
end
function getKillDataByUid(a,b)
if not b then
return
end
return g.mainData.legionBattleFightData:getKillDataByUid(a._city_id,a._round,b)
end
function getBuyInfo(a)
return g.mainData.legionBattleFightData:getBuyInfoByIdAndRound(a._city_id,a._round)
end
function getCurBattlePrepareTime(a)
local b=false
if b then
return
end
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
c=c-d
end
function getListShowData(a,b,c)
if not b then
return{}
end
local d={}
local e=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(a._city_id)
for f,h in pairs(b)do
local i=h["uid"]
if f>e then
break
end
local j=a:getUserInfoByUid(i,c)
d[f]=j
end
return d
end
function getLeastFightNum(a)
local b=g.mainData.legionBattleFightData:getAttackInfoByCity(a._city_id,a._round)
if b then
local c=nil
for d,e in pairs(b)do
local f=tonumber(d)
if not c then
c=f
else
c=math.min(c,f)
end
end
end
return least_num
end
function getLeftPrepareTime(a,b)
local c=g.timeManager:getServerTime()
local d=0
local e=require("game.modules.legionBattle.LegionBattleProxy"):ins()
local f,h,i,j,k,l,m,n=e:getAllBattleFightTimer()
if 1==b then
d=i
else
d=n
end
local o=g.databaseManager.clanBattleConfigReader:getClanBattlePrepareTime()
local p=o+d-c
return math.max(p,0)
end
function getLeftJijieTime(a,b)
local c=g.timeManager:getServerTime()
local d=0
local e=require("game.modules.legionBattle.LegionBattleProxy"):ins()
local f,h,i,j,k,l,m,n=e:getAllBattleFightTimer()
if 1==b then
d=i
else
d=n
end
local o=g.databaseManager.clanBattleConfigReader:getClanBattlePrepareTime()
local p=g.databaseManager.clanBattleConfigReader:getClanBattleJijieTime()
local q=o+p+d-c
return math.max(q,0)
end
function sendLeaveFight(a)
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_LEAVE,
function(b,c)
a:successLeaveFight(b,a._city_id)
end,
{a._city_id})
end
function getInspiereCost(a,b)
if not b then
return
end
local c=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local d=c["inspire_price"]
local e=0
for f,h in pairs(d)do
local i=h[1]
local j=h[2]
if b<=i then
return{g.priceTypeConst.COPPER,j}
end
end
end
function getInspiereCd(a,b)
if not b then
return
end
local c=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local d=c["inspire_cd"]
for e,f in pairs(d)do
local h=f[1]
local i=f[2]
if b<=h then
return i
end
end
end
function successLeaveFight(a,b)
if"ok"==b then
g.mainData.legionBattleFightData:clearTeamListByCity(a._city_id,a._round)
g.mainData.legionBattleFightData:clearAttackInfo(a._city_id,a._round)
g.mainData.legionBattleFightData:setCityId(nil)
g.mainData.legionBattleFightData:setRound(nil)
local c=require("game.modules.legionBattle.LegionBattleProxy"):ins()
c:sendEnterMap(a._city_id,a._round)
g.moduleManager.backScene()
end
end
function checkCanGuwu(a)
local b=a:getBuyInfo()
local c=0
local d=0
if b then
c=b["inspirate"]or 0
d=b["lst_inspire_time"]or 0
end
local e=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
if d and d>0 then
local f=a:getInspiereCd(c+1)
local h=g.timeManager:getServerTime()
if d+f>h then
g.alertSuspend:showAlert(lang("legion_battle_guwu_cd_tip"))
return
end
end
local i=a:getInspiereCost(c+1)
if g.spendManager:checkIsEnoughByFixSingleData(i,true)then
return true
end
end
function sendGugu(a,b)
if not a:checkCanGuwu()then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GUWU,
function(c,d)
if"ok"==c then
g.mainData.legionBattleFightData:addInspirate(a._city_id,a._round,1)
local e=a:getBuyInfo()
local f=e["inspirate"]or 0
local h=a:getInspiereCost(f)
g.spendManager:spendByFixSingleData(h)
if b then
b()
end
elseif"notPrepare"==c then
g.alertSuspend:showAlert(lang("legion_battle_cannot_inspire"))
end
end,
{})
end
function checkCanBuyStreak(a)
local b=a:getBuyInfo()
local c=0
if b then
c=b["buyStreak"]or 0
end
local d=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local e=d["continue_limit"]
if c>=e then
g.alertSuspend:showAlert(lang("legion_battle_sreak_buy_limit"))
return
end
local f=d["continue_price"]
local h=f[c+1]
if g.spendManager:checkIsEnoughByFixSingleData(h,true)then
return true
end
end
function sendBuyStreak(a,b)
if not a:checkCanBuyStreak()then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_BUY_STREAK,
function(c,d)
if"ok"==c then
g.mainData.legionBattleFightData:addBuyStreak(a._city_id,a._round,1)
local e=a:getBuyInfo()
local f=e["buyStreak"]or 0
local h=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local i=h["continue_price"]
local j=i[f]
g.spendManager:spendByFixSingleData(j)
if b then
b()
end
elseif"notPrepare"==c then
g.alertSuspend:showAlert(lang("legion_battle_cannot_streak"))
end
end,
{})
end end)
_R("game/modules/legionBattle/fight/LegionBattleFightScene",function(...) module(...,_SU"BaseScene",_PS)LegionBattleFightProxy=_RM"legionBattle.fight.LegionBattleFightProxy"LegionBattleFightHeadCell=_RM"legionBattle.fight.LegionBattleFightHeadCell"LegionBattleKillRankItem=_RM"legionBattle.fight.LegionBattleKillRankItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"LegionBatttleFightUtil=_RM"legionBattle.fight.LegionBatttleFightUtil"CopyAccountDto=_RS"copy.CopyAccountDto"BarrageProxy=_RM("barrage.BarrageProxy"):ins()LegionConst=_RC"LegionConst"LegionBattleFightResManager=_RM"legionBattle.fight.manager.LegionBattleFightResManager"LegionBattleSprite=require"game.sprite.LegionBattleSprite"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"NationalWarBattleReportProxy=_RM"nationalWar.fight.NationalWarBattleReportProxy"_proxy=nil _effect_util=nil _my_hero_sprite=nil _enemy_hero_sprite=nil _attack_info=nil _cur_fight_num=nil _lst_attack_is_end=nil _cur_round_num=nil _per_team_num=nil _cur_my_team=nil _cur_enemy_team=nil _my_lst_num=nil _my_lst_id=nil _enemy_lst_num=nil _enemy_lst_id=nil _my_user_info=nil _enemy_user_info=nil _is_play_start=nil _is_receive_end=nil _end_info=nil _my_is_attack=nil _enemy_is_attack=nil _is_all_finished=nil _head_armature=nil _bg_heros=nil _kill_rank_items=nil _is_report=nil _my_team_sprite=nil _enemy_team_sprite=nil _lst_my_hero_list=nil _lst_enemy_hero_list=nil _fight_type=1
_B(_M,"dispose",8156,"removeNoter",2382,"addNoter",3461,"removeHeroSprite",2675,"removeBgHero",3692,"removeSpriteArray",4946)
function ctor(a,b,c)super.ctor(a)a._proxy=LegionBattleFightProxy:ins()a._city_id=b.city_id a._round=b.round a._proxy:setCityId(a._city_id)a._proxy:setRound(a._round)a:loadRes()a:dataReady()end
function initData(a)a._lst_attack_is_end=true a._cur_round_num=0 a._per_team_num=3 a._my_hero_pos=ccp(250,160)a._enemy_hero_pos=ccp(g.config.design_w-250,160)a._my_fight_pos=ccp(g.config.design_w*.5-25,160)a._enemy_fight_pos=ccp(g.config.design_w*.5+25,200)a._hero_scale=.75 fightResManager=LegionBattleFightResManager:ins()fightResManager:initData()a._max_enter_number=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(a._city_id)end
_B(_M,"dataReady",5500,"initEffectCache",3223)
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clanBattle_battle"a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a._panel)a._panel_battle=a._panel:getUIByName"Panel_other"a._jump_btn=a._panel:getUIByName"Button_jump"a._img_my_head=a._panel:getUIByName"Image_head1"a._img_enemy_head=a._panel:getUIByName"Image_head2"a._progress_my=a._panel:getUIByName"ProgressBar_1"a._progress_enemy=a._panel:getUIByName"ProgressBar_2"a._progress_red_my=ProgressBarWithUI:new(a._panel:getUIByName"ProgressBar_red1")a._progress_red_enemy=ProgressBarWithUI:new(a._panel:getUIByName"ProgressBar_red2")a._progress_red_my:setZOrder(-1)a._progress_red_my._bar:setMidpoint(ccp(1,0))a._progress_red_my._bar:setBarChangeRate(ccp(1,0))a._progress_red_enemy:setZOrder(-1)a._progress_my:setPercent(0)a._progress_enemy:setPercent(0)a._progress_red_my:setPercent(0)a._progress_red_enemy:setPercent(0)a._lb_my_hp=a._panel:getUIByName"Label_hp1"a._lb_enemy_hp=a._panel:getUIByName"Label_hp2"a._lb_my_hp:setText""a._lb_enemy_hp:setText""a._img_my_info=a._panel:getUIByName"Image_nameBg1"a._img_enemy_info=a._panel:getUIByName"Image_nameBg2"a._lb_my_name=a._panel:getUIByName"Label_name1"a._lb_my_vip=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE)a._panel:getUIByName"Panel_vip1":addChild(a._lb_my_vip)a._lb_my_name:setText""a._lb_enemy_name=a._panel:getUIByName"Label_name2"a._lb_enemy_vip=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE)a._panel:getUIByName"Panel_vip2":addChild(a._lb_enemy_vip)a._lb_enemy_name:setText""g.util.addLabelStroke(a._lb_my_name)g.util.addLabelStroke(a._lb_enemy_name)a._lb_my_level=a._panel:getUIByName"Label_level1"a._lb_enemy_level=a._panel:getUIByName"Label_level2"a._lb_my_level:setText""a._lb_enemy_level:setText""a._lb_my_legion=a._panel:getUIByName"Label_clanName1"a._lb_enemy_legion=a._panel:getUIByName"Label_clanName2"g.util.addLabelStroke(a._lb_my_legion)g.util.addLabelStroke(a._lb_enemy_legion)local b=a._panel:getUIByName"Panel_attack1"a._lb_my_attack=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG)a._lb_my_attack:setAnchorPoint(ccp(.5,0))b:addChild(a._lb_my_attack)a._lb_my_zhilian=g.baseNumberImage:new(g.numberImageConst.FIGHT_ZHILIAO)a._lb_my_zhilian:setAnchorPoint(ccp(.5,0))b:addChild(a._lb_my_zhilian)local c=a._panel:getUIByName"Panel_attack2"a._lb_enemy_attack=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG)a._lb_enemy_attack:setAnchorPoint(ccp(.5,0))c:addChild(a._lb_enemy_attack)a._lb_enemy_zhilian=g.baseNumberImage:new(g.numberImageConst.FIGHT_ZHILIAO)a._lb_enemy_zhilian:setAnchorPoint(ccp(.5,0))c:addChild(a._lb_enemy_zhilian)a._lb_my_force=a._panel:getUIByName"Label_zhanli1"a._lb_my_force:setText""a._lb_enemy_force=a._panel:getUIByName"Label_zhanli2"a._lb_enemy_force:setText""g.util.addLabelStroke(a._lb_my_force)g.util.addLabelStroke(a._lb_enemy_force)local d=a._panel:getUIByName"ListView_my"a._list_adapter_my=ListViewWithBaseCellAdapter:new()a._list_adapter_my:regUI(d,LegionBattleFightHeadCell,80,5,1,100)local e=a._panel:getUIByName"ListView_enemy"a._list_adapter_enemy=ListViewWithBaseCellAdapter:new()a._list_adapter_enemy:regUI(e,LegionBattleFightHeadCell,80,5,1,100)a._lb_my_num=a._panel:getUIByName"Label_num1"a._lb_enemy_num=a._panel:getUIByName"Label_num2"a._lb_my_num:setText""a._lb_enemy_num:setText""g.util.addLabelStroke(a._lb_my_num,ccc3(0x00,0x58,0x80))g.util.addLabelStroke(a._lb_enemy_num,ccc3(0x00,0x58,0x80))a._lb_cur_round=a._panel:getUIByName"Label_huihe"g.util.addLabelStroke(a._lb_cur_round,ccc3(0x00,0x58,0x80))a._panel_xiaoren=a._panel:getUIByName"Panel_xiaoren"a._img_small_rank=a._panel:getUIByName"Image_rankBg"a._img_big_rank=a._panel:getUIByName"Image_rankBg2"a._img_big_rank:setVisible(false)a._img_small_rank:setVisible(true)local f=a._panel:getUIByName"ListView_11"a._list_adapter_rank=ListViewWithBaseCellAdapter:new()a._list_adapter_rank:regUI(f,LegionBattleKillRankItem,35,5)a._base_kill_limit=g.databaseManager.clanBattleConfigReader:getKillLimit()a._img_pop_name=a._panel:getUIByName"Image_namePop"a._img_pop_name:setVisible(false)a._lb_pop_name=a._panel:getUIByName"Label_name"a._lb_pop_vip=g.baseNumberImage:new(g.numberImageConst.BIG_VIP)a._panel:getUIByName"Panel_vip":addChild(a._lb_pop_vip)a._lb_pop_vip:setText""g.util.addLabelStroke(a._lb_pop_name)a._front_pos={6,7,8}a._back_pos={11,12,13}end
_B(_M,"initBackGroundHero",2)
function getCurAttackUid(a,b)return a._attack_info.my_uid,a._attack_info.enemy_uid end
function getTeamInfoByRound(a,b)local c=a._attack_info.round_info if not c then return end local d=c[b]if not d then return end return d.my_pos_info,d.enemy_pos_info end
function getDeathInfoByRound(a,b)local c=a._attack_info.round_info if not c then return{},{}end local d=c[b]if not d then return{},{}end return d.my_death_info,d.enemy_death_info end
function getHpInfoByRound(a,b)local c=a._attack_info.round_info if not c then return{},{}end local d=c[b]if not d then return{},{}end return d.my_hp,a._attack_info.my_max_hp,d.enemy_hp,a._attack_info.enemy_max_hp end
function getHeroRecord(a,b,c,d,e,f)if not b then return end if d and a._is_awake_copy then local h=g.databaseManager.monsterReader:getRowById(b)local i=g.databaseManager.monsterTmplReader:getRowById(h.prototype_id)return i else local j=g.databaseManager.heroReader:getInfoById(b)if j.isProtagonist then if c then local k=g.databaseManager.fashionReader:getRowById(c)local l={}for m,n in pairs(j)do l[m]=n end l.motion_id=k.model[j.sex]l.head_pic=k.head_pic[j.sex]return l else return j end else local o=j.awake_id if f and f>0 then local p=g.databaseManager.heroDressReader:getRowById(f)j.motion_id=p.motion_id elseif o then return j elseif e then j.motion_id=j.awake_motion_id end return j end end end
function getHeroSprite(a,b,c,d,e,f)local h=a:getHeroRecord(b,c,d,e,f)local i=h.motion_id local j={type=g.modelConst.MT_LEGIONBATTLE,motion_id=i,npcData={},is_scale=h.is_scale}local k=LegionBattleSprite:new(j)return k end
function initTeamSprite(a,b,c,d,e,f)local g for h,i in pairs(b)do local j=i.htid if g then c.call_back=nil end local k local l=1 if f then l=-1 k=string.format("%s%s","Panel_right",h)else k=string.format("%s%s","Panel_left",h)end local m=i.awake_rank local n=i.awake_level local o=a:checkIsAwakeUp(m,n)local p=a:getHeroSprite(j,e,f,o,i.dress_id)local q=a._panel:getUIByName(k)local r=ccp(q:getPosition())r=q:getParent():convertToWorldSpace(r)r=a._panel:convertToNodeSpace(r)local s=ccp(0,0)s.x=-r.x-p:getContentSize().width if f then s.x=r.x+p:getContentSize().width end p:setScaleX(l)p:setPosition(s)p:setVisible(true)p.motionArmature:setVisible(true)q:addNode(p)c.start_pos=s p:playChuchangEffect(c)d[h]=p g=true end end
function checkIsAwakeUp(a,b,c)if b and c then local d=(b>=g.mainData.userdata.currentConfig.awake_change_level)if d then return true end end end
_B(_M,"enterShow",6719,"playStartEffect",2061)
function updateBaseLayer(a)local b=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)if b and b[a._round]then local c=b[a._round]local d=c.attack_guildname local e=c.defend_guildname local f=g.mainData.legionData:getGuildID()local h=g.mainData.legionBattleData:getIsAttackTeam(a._city_id,a._round,f)local i=""local j=""if h then i=d j=e else i=e j=d end a._lb_my_legion:setText(i)a._lb_enemy_legion:setText(j)end end
function updateHeadLayer(a)local b=a:getHeadPathByUtid(a._my_user_info.utid,a._my_user_info.dress_id)a._img_my_head:loadTexture(b)local c=a:getHeadPathByUtid(a._enemy_user_info.utid,a._enemy_user_info.dress_id)a._img_enemy_head:loadTexture(c)end
function updateUserHeadAndNum(a)a:updateHeadLayer()local b=a._my_user_info.rank local c=a._proxy:getTeamNumber()local d=math.min(c,a._max_enter_number)if b==d then a._is_all_finished=true end local e=d-b+1 a._lb_my_num:setText(string.format("%s",e))if a._is_national_war then local f=NationalWarBattleReportProxy:ins()a._lb_my_num:setText(#f:getAttackTeamInfo().members)end local g=a._proxy:getTeamNumber(true)b=a._enemy_user_info.rank local h=math.min(g,a._max_enter_number)if b==h then a._is_all_finished=true end local i=h-b+1 a._lb_enemy_num:setText(string.format("%s",i))if a._is_national_war then local j=NationalWarBattleReportProxy:ins()a._lb_enemy_num:setText(#j:getDefendTeamInfo().members)end local k=a._my_user_info.fight_force or 0 a._lb_my_force:setText(k)local l=a._enemy_user_info.fight_force or 0 a._lb_enemy_force:setText(l)a._lb_my_name:setText(a._my_user_info.uname)a._lb_enemy_name:setText(a._enemy_user_info.uname)a._lb_my_vip:setText(a._my_user_info.vip)a._lb_enemy_vip:setText(a._enemy_user_info.vip)a._lb_my_level:setText(string.format("%s%s",a._my_user_info.level,lang"act_star_lv"))a._lb_enemy_level:setText(string.format("%s%s",a._enemy_user_info.level,lang"act_star_lv"))end
function updateStreakLayer(a)if not a._kill_rank_items then a._kill_rank_items={}end if not a._my_user_info or not a._enemy_user_info then return end local b=a._my_user_info.rank local c=a._enemy_user_info.rank local d=a._proxy:getShowStreakRankData(b,c)if d then a._list_adapter_rank:resetData(d)local e=2 local f=ccp(-110,0)for g=1,e do local h=d[g]if h then local i=a._kill_rank_items[g]if i then i:setData(h,g)else local j=LegionBattleKillRankItem:new()j:setData(h,g)j:setPosition(f)a._img_small_rank:addChild(j)a._kill_rank_items[g]=j end f.y=f.y-30 end end end end
function updatePopNameLayer(a,b)a._img_pop_name:setVisible(true)if b then a._lb_pop_name:setText(a._enemy_user_info.uname)a._lb_pop_vip:setText(a._enemy_user_info.vip)else a._lb_pop_name:setText(a._my_user_info.uname)a._lb_pop_vip:setText(a._my_user_info.vip)end local c=a._lb_pop_name:getSize().width local d=ccp(a._lb_pop_name:getPosition())local e=a._panel:getUIByName"Image_dengchang"e:setPositionX(d.x+c*.5)local f=a._panel:getUIByName"Image_v"local g=a._lb_pop_vip:getWidth()local h=f:getSize().width f:setPositionX(d.x-c*.5-g-5)local i={}i.effect_parent=a._panel i.effect_name="zhanhunjiesuoTX"i.zorder=3 i.pos=ccp(a._img_pop_name:getPosition())i.call_back=function()a._img_pop_name:setVisible(false)end a._effect_util:playPopNameAction(a._img_pop_name,i)end
function updateHeroSprite(a)if not a._attack_info then return end local b=false local c=0 local d,e=a:getCurAttackUid()if not a._my_lst_id or a._my_lst_id~=d then b=true c=1 a._my_lst_id=d end local f=false if not a._enemy_lst_id or a._enemy_lst_id~=e then f=true c=c+1 a._enemy_lst_id=e end if b or f then a._lst_attack_is_end=false end local h=0 local i=function()h=h+1 if h>=c then a:updateUserHpInfo()a:updateDamageInfo()g.util:performWithDelay(a._panel,function()a:playAttackEffect()end,.05)end end local j,k=a:getTeamInfoByRound(a._cur_round_num)if b then a:removeSpriteArray(a._my_team_sprite)local l=a._my_user_info.dress_id local m={}for n,o in pairs(j)do local p=o.htid local q=o.awake_rank local r=o.awake_level local s=a:checkIsAwakeUp(q,r)table.insert(m,a:getHeroRecord(p,l,false,s,o.dress_id))end fightResManager:addRoleResOnly(m)a._my_team_sprite={}local t={}t.is_left=true t.call_back=i a:initTeamSprite(j,t,a._my_team_sprite,l)a:updatePopNameLayer()end a._img_my_info:setVisible(true)if f then a:removeSpriteArray(a._enemy_team_sprite)local u=a._enemy_user_info.dress_id local v={}for w,x in pairs(k)do local y=x.htid local z=x.awake_rank local A=x.awake_level local B=a:checkIsAwakeUp(z,A)table.insert(v,a:getHeroRecord(y,u,true,B,x.dress_id))end fightResManager:addRoleResOnly(v,true)a._enemy_team_sprite={}local C={}C.is_left=false C.call_back=i a:initTeamSprite(k,C,a._enemy_team_sprite,u,true)if not b then a:updatePopNameLayer(true)end end a._img_enemy_info:setVisible(true)end
_B(_M,"updateNewFightInfo",3022)
function updateUserHpInfo(a)if not a._attack_info then return end local b,c,d,e=a:getHpInfoByRound(a._cur_round_num)if b and c then local f=b*100/c a._lb_my_hp:setText(string.format("%s/%s",b,c))a._progress_red_my:_removeTimer()if a._cur_round_num==0 then a._progress_red_my:setPercent(f-2)else local g=a._progress_my:getPercent()a._progress_red_my:motionProgress(1,g-2,f-10)end a._progress_my:setPercent(f)end if d and e then local h=math.floor(d*100/e)a._progress_red_enemy:_removeTimer()if a._cur_round_num==0 then a._progress_red_enemy:setPercent(h-2)else local i=a._progress_enemy:getPercent()a._progress_red_enemy:motionProgress(1,i-2,h-10)end a._progress_enemy:setPercent(h)a._lb_enemy_hp:setText(string.format("%s/%s",d,e))end local j=a._attack_info.round_num local k=10 if a._is_awake_copy then k=1 elseif a._is_legion_cross or a._is_national_war then k=2 end local l=math.min(a._cur_round_num+1,j)a._lb_cur_round:setText(string.format("%s/%s",l,k))end
function updateDamageInfo(a)if not a._attack_info then return end local b,c,d,e=a:getHpInfoByRound(a._cur_round_num)local f=a._attack_info.round_info or{}local g=f[a._cur_round_num+1]a._my_is_attack=true a._enemy_is_attack=true local h=0 if g then local i,j,k,l=a:getHpInfoByRound(a._cur_round_num+1)h=b-i if h<0 then a._lb_my_zhilian:setText(string.format("+%d",math.abs(-h)))a._my_is_attack=false else a._lb_my_attack:setText(string.format("%d",h))end local m=d-k if m<0 then a._lb_enemy_zhilian:setText(string.format("+%d",math.abs(-m)))a._enemy_is_attack=false else a._lb_enemy_attack:setText(string.format("%d",m))end end a._lb_my_attack:setVisible(false)a._lb_my_zhilian:setVisible(false)a._lb_enemy_attack:setVisible(false)a._lb_enemy_zhilian:setVisible(false)end
function updateTeamInfo(a)local b=false local c=false if not a._my_lst_num then b=true c=true a._my_lst_num=a._my_user_info.rank a._enemy_lst_num=a._enemy_user_info.rank else local d,e=a:getCurAttackUid()if not a._cur_my_team[d]then b=true end if not a._cur_enemy_team[e]then c=true end end if b then a:initTeamHeadList()a._my_lst_num=a._my_lst_num+a._per_team_num end if c then a:initTeamHeadList(true)a._enemy_lst_num=a._enemy_lst_num+a._per_team_num end end
function initTeamHeadList(a,b)local c=1 local d local e=a._proxy:getTeamNumber(b)local f=math.min(e,a._max_enter_number)if b then if a._is_national_war then local g=NationalWarBattleReportProxy:ins()f=#g:getDefendTeamInfo().members end d=a._enemy_lst_num else if a._is_national_war then local h=NationalWarBattleReportProxy:ins()f=#h:getAttackTeamInfo().members end d=a._my_lst_num c=a._per_team_num end if not d then return end local i={}local j={}local k=d+a._per_team_num-1 if k>f then if not b then c=f-d+1 end k=f end for l=d,k do local m=a._proxy:getUserInfoByIndex(l,b)if m then local n=m.uid j[n]=c i[c]=m if b then c=c+1 else c=c-1 end end end if b then a._cur_enemy_team=j else a._cur_my_team=j end a:createHeadList(i,b)end
_B(_M,"createHeadList",3870,"updateUserDeathInfo",4586,"updateDeathHead",6381)
function updateGuangEffect(a)local b=a._attack_info.is_win local c=false local d=1 local e=a._attack_info.streak_num local f=a._proxy:getStreakNumberByUid(a._attack_info.loser)local h=1 local i=0 local j=false if e and e>=h then c=true i=e j=true elseif f and f>=h then c=true i=f end if c then local k=1 if i>=a._base_kill_limit then k=.5 end local l=function(a)if a>=3 then return"juntuanzhanTX_redfire",g.soundConst.SOUND_LEGION_BATTLE_RED_FIRE else return"juntuanzhanTX_bluefire",g.soundConst.SOUND_LEGION_BATTLE_BLUE_FIRE end end local m=false if j then if b then m=true end else if not b then m=true end end local n=a._enemy_team_sprite if m then n=a._my_team_sprite end local o,p=l(i)for q,r in pairs(n)do r:playGuangEffect(o)end if p then AudioEngine.playEffectByID(p)end if not a._is_awake_copy then local s=a._img_my_head:getSize()local t=-s.width*.5 local u=a._img_enemy_head if m then u=a._img_my_head t=s.width*.5 end local v=ccp(u:getPosition())v=u:getParent():convertToWorldSpace(v)v=a._panel:convertToNodeSpace(v)v.x=v.x+t v.y=v.y-s.height*.5+10 a._head_armature=a._effect_util:createArmature("juntuanzhanTX_headfire",a._panel,v,2,false,nil,k)end else if a._head_armature then a._head_armature:setVisible(false)end end end
_B(_M,"playAttackEffect",1542)
function playRoundEffect(a)local b=a._attack_info.round_num local c=a._attack_info.is_win local d local e=function()if d then return end d=true if a._cur_round_num>=b then a:playfightEnd()else g.util:performWithDelay(a._panel,function()a._cur_round_num=a._cur_round_num+1 a:playRoundEffect()end,.08)end end local f=function(a,b)if not a or not b then return end local c for d,e in pairs(b)do local f=a[d]if f and not tolua.isnull(f)then f:playDeathEffect()c=true end end return c end local h local i=function()if h then return end h=true local d,i=a:getDeathInfoByRound(a._cur_round_num)local j if b==1 then if c then j=f(a._my_team_sprite,d)else j=f(a._enemy_team_sprite,i)end else j=f(a._my_team_sprite,d)local k=f(a._enemy_team_sprite,i)j=j or k end if j then AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_DEATH)g.util:performWithDelay(a,e,.05)else g.util:performWithDelay(a,e,.02)end end local j={}j.start_pos=ccp(0,0)j.end_pos=ccp(250,0)j.back_pos=ccp(-200,0)j.is_left=true j.is_win=c j.call_back=i local k={}k.start_pos=ccp(0,0)k.is_left=false k.end_pos=ccp(-250,0)k.back_pos=ccp(200,0)k.is_win=not c if b==1 then j.end_pos=ccp(700,0)k.end_pos=ccp(-700,0)local l={}l.pause_call=function()a:stopActions()end l.resume_call=function()a:resumeActions()end a._effect_util:playPauseAction()end for m,n in pairs(a._back_pos)do local o=a._my_team_sprite[n]if o then o:playBehindAttackEffect(b,j)end local p=a._enemy_team_sprite[n]if p and not tolua.isnull(p)then p:playBehindAttackEffect(b,k)end end for q,r in pairs(a._front_pos)do local s=a._my_team_sprite[r]if s then s:playFrontAttackEffect(b,j)end local t=a._enemy_team_sprite[r]if t and not tolua.isnull(t)then t:playFrontAttackEffect(b,k)end end local u={}u.max_round=b u.pos=ccp(g.config.design_w*.5,g.config.design_h*.5)u.zorder=3 if b==1 and not c then u.armature_scalex=-1 end u.start_call=function()a:updateUserHpInfo()end a._effect_util:plyRoundDaoGuangEffect(a._panel,u)local v=a._lb_my_zhilian if a._my_is_attack then v=a._lb_my_attack end local w={}w.mid_call=function()a:updateDamageInfo()end w.max_round=b a._effect_util:playDamageLabelEffect(v,w)local x=a._lb_enemy_zhilian if a._enemy_is_attack then x=a._lb_enemy_attack end local y={}y.max_round=b a._effect_util:playDamageLabelEffect(x,y)end
function playfightEnd(a)local b=a._attack_info.is_win local c if b then c=true end local d=a._attack_info.loser local e=a._attack_info.winner local f=a._attack_info.streak_num local h=a._attack_info.is_spike local i=false local j=function()if i then return end if a._attack_info.is_exit then if a._head_armature then a._head_armature:setVisible(false)end end a._lst_attack_is_end=true a._cur_fight_num=a._cur_fight_num+1 if not a._bgSound and not a._is_national_war and not a._is_world_team and not a._is_awake_copy and not a._is_legion_cross then a._bgSound=AudioEngine.playEffectByID(111)end a:startNewFight()i=true end local k=function()if b then a:removeSpriteArray(a._enemy_team_sprite)else a:removeSpriteArray(a._my_team_sprite)end a:updateUserDeathInfo(d,c)if a._attack_info.is_exit then if a._bgSound then AudioEngine.stopEffect(a._bgSound)a._bgSound=nil end local f=.05 if not a._is_awake_copy and not a._is_legion_cross and not a._is_team_battle_cs then local h={}h.user_id=e h.call_back=j h.is_enemy=not c h.is_report=a._is_report h.worldTeam=a._is_world_team h.nationWar=a._is_national_war h.teamBattleCS=a._is_team_battle_cs g.moduleManager.open(g.panelNameConst.legionBattleKillPanel,h)f=.02 end local i=function()if b then a:removeSpriteArray(a._enemy_team_sprite)else a:removeSpriteArray(a._my_team_sprite)end a:updateUserDeathInfo(e,not c)if a._is_awake_copy or a._is_legion_cross or a._is_team_battle_cs then j()end end g.util:performWithDelay(a._panel,i,f)else j()end end local l=function()local b={}b.pos=ccp(g.config.design_w*.5,g.config.design_h*.5)b.zorder=3 b.call_back=k a._effect_util:playStopKillEffect(a._panel,b)end local m=function()local b=a._proxy:getStreakNumberByUid(d)if b and b>=a._base_kill_limit then l()else g.util:performWithDelay(a,k,.02)end end local n=function()local b=false if f==1 then if a._cur_round_num==1 then b=true if a._fight_type==2 then if h then b=true else b=false end end end else b=true end if b then local c={}c.pos=ccp(g.config.design_w*.5+30,g.config.design_h*.5)c.call_back=m c.kill_number=f c.zorder=3 a._effect_util:playStreakEffect(a._panel,c)else m()end end n()a:updateGuangEffect()end
function showFightEndPanel(a)if a._end_info then local b=a._end_info.end_data local c=function()g.moduleManager.close(g.panelNameConst.legionBattleEndPanel)a:closeHandler()AudioEngine.resumeMusic()end if a._bgSound then AudioEngine.stopEffect(a._bgSound)a._bgSound=nil end AudioEngine.pauseMusic()local d=b d.backCb=c g.moduleManager.open(g.panelNameConst.legionBattleEndPanel,{dto=d})end end
_B(_M,"startNewFight",6597)
function receiveNewFightNoter(a,b)if not b then return end local c=b.data local d=c.num if not a._cur_fight_num then a._cur_fight_num=d end if a._lst_attack_is_end and not a._is_play_start then if d==a._cur_fight_num then a:startNewFight()end end end
function getHeadPathByUtid(a,b,c)if not b or not c then return end local d=g.databaseManager.fashionReader:getRowById(tonumber(c))local e=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b)local f=d.clan_battle_head[e]local h=string.format("%sclanBattle/%s.png",g.resPathConst.UiSource,f)return h end
function createHeroSpriteByUtid(a,b,c)if not b then return end local d=g.databaseManager.heroReader:getInfoById(b)local e if c then local f=d.sex local h=g.databaseManager.fashionReader:getRowById(c)e=h.lihui_id[f]else e=d.lh_id end if e then return g.spineSpriteManager:getLihuiSprite(e)end end
function receiveFightEnd(a,b)if not b or not b.data then return end local c=b.data local d=c.city_id local e=c.round if d==a._city_id and e==a._round then a._end_info=c if a._is_all_finished and a._lst_attack_is_end and a._cur_round_num>0 then a:showFightEndPanel()else a._is_receive_end=true end end end
_B(_M,"stopActions",7680,"resumeActions",7495,"pauseActionByNode",2300,"resumeActionByNode",2301,"barrageHandler",1123,"closeHandler",5415)
function bigRankHandler(a)local b=CCArray:create()b:addObject(CCScaleTo:create(.02,1,.21))b:addObject(CCCallFunc:create(function()a._img_small_rank:setVisible(true)a._img_big_rank:setVisible(false)end))a._img_big_rank:runAction(CCSequence:create(b))end
function smallRankHandler(a)a._img_small_rank:setVisible(false)a._img_big_rank:setVisible(true)a._img_big_rank:setScaleY(.21)local b=CCArray:create()b:addObject(CCScaleTo:create(.02,1,1))a._img_big_rank:runAction(CCSequence:create(b))end
_B(_M,"jumpHandler",3542)
function createEventTable(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_danmu=function()a:barrageHandler()end b.Image_rankBg2=function()a:bigRankHandler()end b.Image_rankBg=function()a:smallRankHandler()end b.Image_rankTitle2=function()a:bigRankHandler()end b.Image_rankTitle=function()a:smallRankHandler()end b.Image_jiantou2=function()a:bigRankHandler()end b.Button_jump=function()a:jumpHandler()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_danmu=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_rankBg2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_rankBg=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_jump=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"getName",506,"loadRes",2,"removeRes",2) end)
_R("game/modules/legionBattle/fight/LegionBattleGuwuPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionBattleFightProxy=_RM"legionBattle.fight.LegionBattleFightProxy"
_proxy=nil
_B(_M,"dispose",1652,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._city_id=c["city_id"]
a._round=c["round"]
a._proxy=LegionBattleFightProxy:ins()
a:dataReady()
end
function dataReady(a)
a:initLayout()
a:addNoter()
a:panelReady()
a:updateStreakLayer()
a:updateGuwuLayer()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_guwu")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_title")
b:setText(lang("setting"))
g.util.addLabelStroke(b)
a._img_guwu_cost=a._panel:getUIByName("Image_copper")
a._lb_guwu_cost=a._panel:getUIByName("Label_copper")
a._img_streak_cost=a._panel:getUIByName("Image_gold")
a._lb_streak_cost=a._panel:getUIByName("Label_gold")
g.util.addLabelStroke(a._lb_guwu_cost)
g.util.addLabelStroke(a._lb_streak_cost)
a._lb_add_attack=a._panel:getUIByName("Label_attack")
a._lb_add_defence=a._panel:getUIByName("Label_defence")
a._lb_add_streak=a._panel:getUIByName("Label_qizi")
a._lb_buy_streak=a._panel:getUIByName("Label_lianshengBuy")
a._lb_buy_guwu=a._panel:getUIByName("Label_guwuBuy")
end
function updateGuwuLayer(a)
local b=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local c=b["inspire_price"]
local d=b["inspire_limit"]
local e=b["inspire_attr"]
local f=0
local h=a._proxy:getBuyInfo()
if h then
f=h["inspirate"]or 0
end
local i=0
local j=""
if f>=d then
i=d
j=lang("legion_battle_inspirate_limit")
else
i=f+1
j=string.format(string.format("%s:%s",lang("vip_had_buy"),f))
end
a._lb_buy_guwu:setText(j)
local k=e[1][2]
a._lb_add_attack:setText(string.format("+%s%%",k*100/10000))
local l=e[2][2]
a._lb_add_defence:setText(string.format("+%s%%",l*100/10000))
local m=c[i]
local n=g.priceIconFactory:getPriceIconPath(m[1])
a._img_guwu_cost:loadTexture(n)
a._lb_guwu_cost:setText(m[2])
local o=a._panel:getUIByName("Label_attckTotal")
local p=a._panel:getUIByName("Label_defenceTotal")
local q=g.databaseManager.affixReader:getAffixNameById(e[1][1])
local r=g.databaseManager.affixReader:getAffixNameById(e[2][1])
o:setText(string.format("%s+%s%%",q,k*f*100/10000))
p:setText(string.format("%s+%s%%",r,l*f*100/10000))
end
function updateStreakLayer(a)
local b=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local c=b["continue_price"]
local d=b["continue_limit"]
local e=b["continue_add"]
local f=0
local h=a._proxy:getBuyInfo()
if h then
f=h["buyStreak"]or 0
end
local i=0
local j=""
if f>=d then
i=d
j=lang("legion_battle_sreak_buy_limit")
else
i=f+1
j=string.format(string.format("%s:%s",lang("vip_had_buy"),f))
end
a._lb_buy_streak:setText(j)
local k=c[i]
local l=g.priceIconFactory:getPriceIconPath(k[1])
a._img_streak_cost:loadTexture(l)
a._lb_streak_cost:setText(k[2])
a._lb_add_streak:setText(e[i])
local m=a._panel:getUIByName("Label_continueTotal")
local n=b["kill_limit"]
local o=n
for p=1,f do
o=e[p]+o
end
m:setText(string.format("%s:%s",lang("legion_battle_streak_times"),o))
end
function guwuHandler(a)
a._proxy:sendGugu(function()
a:updateGuwuLayer()
end)
end
function addWinHandler(a)
a._proxy:sendBuyStreak(function()
a:updateStreakLayer()
end)
end
function createEventTable(a)
local b={}
b["Button_guwu"]=function()a:guwuHandler()end
b["Button_liansheng"]=function()a:addWinHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_guwu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_liansheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.legionBattleGuwuPanel end end)
_R("game/modules/legionBattle/fight/LegionBattleKillItem",function(...) UIEffectUtil=_RU"UIEffectUtil"
module(...,_SU"BaseListViewCell",_PS)
_data=nil
_B(_M,"dispose",1637,"clearData",3977)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_liushaItem")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panel_icon_bg=a._panel:getUIByName("Panel_head")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_damage=a._panel:getUIByName("Label_battle")
a._img_line=a._panel:getUIByName("Image_huaxian")
g.util.addLabelStroke(a._lb_name)
end
_B(_M,"setData",3134,"updateCell",1310)
function updateLayout(a)
a._img_line:setVisible(false)
a._lb_name:setText(a._data["uname"])
local b=a._data["quality"]
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a._lb_name:setColor(c)
a._lb_damage:setText(string.format("%s:%s",lang("ranklist_damage"),a._data["damage"]))
a:setUserHead()
end
function playLineAction(a)
a._img_line:setVisible(true)
a._img_line:setOpacity(0)
UIEffectUtil:playFadeInAndMoveTo(a._img_line,0,10,-50,50)
end
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
local d="legion_battle_kill_user_icon"
a._note_head_icon=string.format("%s_%s_%s",d,b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local e=a._data["quality"]
local f=a._data["dress_id"]
local h=g.userHeadManager:getUserHead(b,nil,70,70,c,a._note_head_icon,e,f)
a:addUserHead(h)
local i=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(i,70)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._panel_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addHeadHandler",941)
function addUserHead(a,b)
if b and a._panel_icon_bg then
a:removeUserHead()
a._img_icon=b
a._img_icon:ignoreAnchorPointForPosition(false)
a._img_icon:setAnchorPoint(ccp(0.5,0.5))
a._panel_icon_bg:addNode(a._img_icon,0)
end
end
_B(_M,"removeUserHead",4981) end)
_R("game/modules/legionBattle/fight/LegionBattleKillPanel",function(...) module(...,_SU"BasePanel",_PS)LegionBattleFightProxy=_RM"legionBattle.fight.LegionBattleFightProxy"LegionBattleReportProxy=_RM"legionBattle.fight.report.LegionBattleReportProxy"WorldTeamBattleReportProxy=_RM"worldTeam.fight.WorldTeamBattleReportProxy"NationalWarBattleReportProxy=_RM"nationalWar.fight.NationalWarBattleReportProxy"LegionBattleKillItem=_RM"legionBattle.fight.LegionBattleKillItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"UIEffectUtil=require"ui.UIEffectUtil"_proxy=nil _kill_items=nil _data=nil _list_data=nil _damage_str=nil _user_data=nil
function dispose(a)a._proxy=nil a._data=nil a._kill_items=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._list_data=nil a._damage_str=nil a._user_data=nil a:removeRes()g.numberUtil:killAllMotions()super.dispose(a)end
function removeRes(a)g.assetManager:removeRes"common/juntianzhanTX_gerenjiesuan"end
function loadRes(a)g.assetManager:loadRes"common/juntianzhanTX_gerenjiesuan"end
function ctor(a,b,c)super.ctor(a)c=c or{}a._data=c if a._data.is_report then a._proxy=LegionBattleReportProxy:ins()elseif a._data.worldTeam then a._proxy=WorldTeamBattleReportProxy:ins()elseif a._data.nationWar then a._proxy=NationalWarBattleReportProxy:ins()else a._proxy=LegionBattleFightProxy:ins()end a:loadRes()a:dataReady()end
function dataReady(a)a:setBlackBg()a:initLayout()a:panelReady()a:updateUserData()a:updateKillData()a:playMoveAction()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clanBattle_liusha"a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a._panel)local b=a._panel:getUIByName"Label_1"local c=a._panel:getUIByName"Label_2"b:setText(lang"legion_battle_kill_des1")c:setText(lang"legion_battle_kill_des2")a._lb_name=a._panel:getUIByName"Label_name"g.util.addLabelStroke(a._lb_name)local d=a._panel:getUIByName"Panel_attackNum"a._lb_damage=g.baseNumberImage:new(g.numberImageConst.STRENGTH_LEVEL)a._lb_damage:setAnchorPoint(ccp(0,0))d:addChild(a._lb_damage)a._img_wan=a._panel:getUIByName"Image_wan"a._img_hero=a._panel:getUIByName"Image_hero"local e=a._panel:getUIByName"ListView_6"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(e,LegionBattleKillItem,80,0)a._img_bg=a._panel:getUIByName"Image_lightTop"a._img_talk=a._panel:getUIByName"Image_talk"a._img_talk:setVisible(false)a._img_damage=a._panel:getUIByName"Image_zongshanghai"end
function updateUserData(a)local b=a._data.user_id if not b then return end local c=a._data.is_enemy local d=a._proxy:getUserInfoByUid(b,c)if not d then return end a._user_data=d a._lb_name:setText(d.uname)local e=d.quality local f=ccc3(g.qualityColourConst.getColourByQualityId(e))a._lb_name:setColor(f)local h=d.dress_id local i=d.utid local j=g.databaseManager.fashionReader:getRowById(tonumber(h))local k=g.databaseManager.currentConfigReader:getHeroTypeByUtid(i)local l=j.clan_battle_pic[k]local m=string.format("%sclanBattle/%s.png",g.resPathConst.UiSource,l)a._img_hero:loadTexture(m)end
function updateKillData(a)local b=5 local c=a._data.user_id local d=a._data.is_enemy local e=a._proxy:getKillDataByUid(c)if not e then return end local f=100000 local g=function(a)if a==nil then return nil end local b=tostring(a)if a>=f then b=string.format("%s",math.floor(a/10000))end return b end local h=tonumber(e.total_damage)a._damage_str=g(h)a._lb_damage:setText(a._damage_str)if h>f then local i=a._lb_damage:getSize()local j=a._lb_damage:getPositionX()+i.width+a._img_wan:getSize().width*.5+10 a._img_wan:setPositionX(j)a._img_wan:setVisible(true)else a._img_wan:setVisible(false)end local k=e.array_damage local l={}for m,n in pairs(k)do if(not a._data.worldTeam)and(not a._data.nationWar)then if type(m)=="string"then m=tonumber(m)end end local o=a._proxy:getUserInfoByUid(m,not d)local p={}for q,r in pairs(o)do p[q]=r end p.damage=n table.insert(l,p)end a._list_data=l if a._list_adapter then a._list_adapter:resetData(l)end end
function playMoveAction(a)local b=ccp(a._img_hero:getPosition())a._img_hero:setPosition(ccp(b.x-a._img_hero:getSize().width,b.y))local c=function()a._img_talk:setVisible(true)if a._user_data then local b=a._user_data.dress_id local c=a._user_data.utid local d=g.databaseManager.fashionReader:getRowById(tonumber(b))local e=g.databaseManager.currentConfigReader:getHeroTypeByUtid(c)if 1==e then AudioEngine.playEffectByID(1008)else AudioEngine.playEffectByID(1010)end end end UIEffectUtil:playMoveTo(a._img_hero,0,10,b,c,function()AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR_SKILL)end)local d=ccp(a._img_bg:getPosition())a._img_bg:setPosition(ccp(d.x+a._img_bg:getSize().width,d.y))UIEffectUtil:playMoveTo(a._img_bg,0,10,d)local e=ccp(a._img_damage:getPosition())a._img_damage:setPosition(ccp(e.x+a._img_damage:getSize().width,e.y))UIEffectUtil:playMoveTo(a._img_damage,10,20,e,nil,function()a:playNumberRollAction()AudioEngine.playEffectByID(g.soundConst.SOUND_FIGHT_JIESUAN)end)UIEffectUtil:playArmatureOnce("juntianzhanTX_gerenjiesuan",nil,ccp(0,0),10,a._img_damage)local f=10 local h=5 if a._list_adapter and a._list_data then for i=1,#a._list_data do local j=a._list_adapter:getCellByIndex(i)if j then UIEffectUtil:playFadeInAndMoveToThenBack(j,f,f+h,j:getSize().width,0,2,-22,0)UIEffectUtil:delayDoCallback(j,f+h,function()j:playLineAction()end)f=f+h end end end local k=5 local l=f+h+150 UIEffectUtil:playFadeOutAndMoveTo(a._img_hero,l,l+k,-a._img_hero:getSize().width,0,function()AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)end)UIEffectUtil:playFadeOutAndMoveTo(a._img_bg,l,l+k,a._img_bg:getSize().width)UIEffectUtil:playFadeOutAndMoveTo(a._img_damage,l,l+k,a._img_damage:getSize().width)if a._list_adapter and a._list_data then l=l+5 local m=3 for n=1,#a._list_data do local o=a._list_adapter:getCellByIndex(n)if o then UIEffectUtil:playFadeOutAndMoveTo(o,l,l+m,o:getSize().width)end end end l=l+5 g.util:performWithDelay(a._panel,function()local b=a._data and a._data.call_back if not tolua.isnull(a)then a:close()end if b then b()end end,.15)end
function playNumberRollAction(a)if not a._damage_str then return end local b=string.len(a._damage_str)local c=""for d=1,b do if 1==d then c=string.format("%s%s",c,1)else c=string.format("%s%s",c,0)end end local e=tonumber(c)local f=tonumber(a._damage_str)local h={label=a._lb_damage,startNumber=e,endNumber=f,motionTime=.5,motionSection=20,maxScale=1,strfmt=nil,callback=function()if a._lb_damage and not tolua.isnull(a._lb_damage)then a._lb_damage:setText(a._damage_str)end end}g.numberUtil:numberMotion(h)end
function removeKillItems(a)if a._kill_items then for b,c in pairs(a._kill_items)do c:dispose(a)c:removeFromParentAndCleanup(true)end end a._kill_items=nil end
_B(_M,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.legionBattleKillPanel end end)
_R("game/modules/legionBattle/fight/LegionBattleKillRankItem",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil
_B(_M,"dispose",954)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_rankItem")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_rank=a._panel:getUIByName("Label_rank")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_kill=a._panel:getUIByName("Label_kill")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_rank)
g.util.addLabelStroke(a._lb_kill)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._rank=c
a:updateCell(b)
end
_B(_M,"updateCell",1310)
function updateLayout(a)
a._lb_name:setText(a._data["uname"])
local b=a._data["quality"]
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a._lb_name:setColor(c)
a._lb_rank:setText(string.format("%s.",a._rank))
a._lb_kill:setText(string.format("%s%s",a._data["streak"],lang("kill")))
end end)
_R("game/modules/legionBattle/fight/LegionBattleReadyScene",function(...) module(...,_SU"BaseScene",_PS)
LegionBattleFightProxy=_RM"legionBattle.fight.LegionBattleFightProxy"
LegionBattleUserHeadCell=_RM"legionBattle.fight.LegionBattleUserHeadCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FormationProxy=_RM"formation.FormationProxy"
ChatConst=_RC"ChatConst"
LegionConst=_RC"LegionConst"
ChatConst=_RC"ChatConst"
_proxy=nil
_is_auto_battle=nil
_road_number=nil
_can_battle=nil
_my_team=nil
_enemy_team=nil
_city_id=nil
_round=nil
_my_select_index=nil
_enemy_select_index=nil
_start_time_end=nil
_cur_my_info=nil
_cur_enemy_info=nil
function dispose(a)
a._proxy=nil
a._is_auto_battle=nil
a._city_id=nil
a._round=nil
a._my_team=nil
a._enemy_team=nil
a._my_select_index=nil
a._enemy_select_index=nil
a._end_info=nil
a._start_time_end=nil
a._cur_my_info=nil
a._cur_enemy_info=nil
a:removePrepareTimer()
a:removeJijieTimer()
a:removeStartTimer()
a:removeInspireTimer()
a._my_hero_sprite=a:removeHeroSprite(a._my_hero_sprite)
a._enemy_hero_sprite=a:removeHeroSprite(a._enemy_hero_sprite)
if a._list_adapter_my then
a._list_adapter_my:dispose()
end
a._list_adapter_my=nil
if a._list_adapter_enemy then
a._list_adapter_enemy:dispose()
end
a._list_adapter_enemy=nil
a:removeNoter()
a:removeRes()
if a._fireSound then
AudioEngine.stopEffect(a._fireSound)
end
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_TEAM,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SELECT_HEAD,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_RESET_TEAM,a)
removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_TEAM,a.receiveUpdateTeamList,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SELECT_HEAD,a.receiveSelectHead,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,a.receiveFightEnd,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_RESET_TEAM,a.resetTeamList,a)
regNotification(g.noteConst.CHAT_MSG_CHANGE,a.updateChatRed,a)
end
function removePrepareTimer(a)
if a._prepare_timer then
g.timerManager:removeTimer(a._prepare_timer)
end
a._prepare_timer=nil
end
function removeStartTimer(a)
if a._start_timer then
g.timerManager:removeTimer(a._start_timer)
end
a._start_timer=nil
end
function removeJijieTimer(a)
if a._jijie_timer then
g.timerManager:removeTimer(a._jijie_timer)
end
a._jijie_timer=nil
end
function removeInspireTimer(a)
if a._inspire_cd_timer then
g.timerManager:removeTimer(a._inspire_cd_timer)
end
a._inspire_cd_timer=nil
end
function removeHeroSprite(a,b)
if b then
b:dispose()
b:removeFromParentAndCleanup(true)
end
return nil
end
function removeRes(a)
g.assetManager:removeRes("formation/zhuangbeiTX_cheng_taozhuang")
g.assetManager:removeRes("common/jubtuanzhanVSTX")
g.assetManager:removeRes("common/juntuanzhandouTX_VS_lizi")
g.assetManager:removeRes("common/juntuanzhandouTX_guwu")
end
function loadRes(a)
g.assetManager:loadRes("formation/zhuangbeiTX_cheng_taozhuang")
g.assetManager:loadRes("common/jubtuanzhanVSTX")
g.assetManager:loadRes("common/juntuanzhandouTX_VS_lizi")
g.assetManager:loadRes("common/juntuanzhandouTX_guwu")
end
function ctor(a,b,c)
super.ctor(a)
local d=b or{}
a._city_id=d["city_id"]
a._round=d["round"]
a._proxy=LegionBattleFightProxy:ins()
a._proxy:setCityId(a._city_id)
a._proxy:setRound(a._round)
a:dataReady()
end
function dataReady(a)
a:loadRes()
a:initLayout()
a:addNoter()
a:updateLayout()
a:sceneReady()
BarrageProxy:enterRoom(1,function()end)
end
function enterShow(a)
local b=g.mainData.legionBattleFightData:getHideIntroduceTag()
if not b then
local c={}
c["id"]=3
c["show_check"]=true
c["call_back"]=function(a)
g.mainData.legionBattleFightData:setHideIntroduceTag(a)
end
g.moduleManager.open(g.panelNameConst.imageIntroductionTagPanel,c)
end
super.enterShow(a)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_main")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_daojishi")
b:setText(string.format("%s:",lang("cd_time")))
g.util.addLabelStroke(b)
a._lb_my_num=a._panel:getUIByName("Label_num1")
a._lb_enemy_num=a._panel:getUIByName("Label_num2")
g.util.addLabelStroke(a._lb_my_num)
g.util.addLabelStroke(a._lb_enemy_num)
a._lb_my_name=a._panel:getUIByName("Label_name1")
a._lb_enemy_name=a._panel:getUIByName("Label_name2")
a._lb_my_legion=a._panel:getUIByName("Label_title1")
a._lb_enemy_legion=a._panel:getUIByName("Label_title2")
g.util.addLabelStroke(a._lb_my_name)
g.util.addLabelStroke(a._lb_enemy_name)
g.util.addLabelStroke(a._lb_my_legion)
g.util.addLabelStroke(a._lb_enemy_legion)
a._lb_my_name:setText("")
a._lb_enemy_name:setText("")
a._img_my_info=a._panel:getUIByName("Image_nameBg1")
a._img_enemy_info=a._panel:getUIByName("Image_nameBg2")
a._lb_my_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE)
a._panel:getUIByName("Panel_zhanli1"):addChild(a._lb_my_force)
a._lb_my_force:setPosition(ccp(0,0))
a._lb_enemy_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE)
a._panel:getUIByName("Panel_zhanli2"):addChild(a._lb_enemy_force)
a._lb_enemy_force:setPosition(ccp(0,0))
a._img_my_info:setVisible(false)
a._img_enemy_info:setVisible(false)
a._img_prepare=a._panel:getUIByName("Image_time")
a._lb_prepare_cd=a._panel:getUIByName("Label_time")
a._lb_prepare_cd:setText("")
a._img_prepare:setVisible(false)
g.util.addLabelStroke(a._lb_prepare_cd)
a._lb_inspire_cd=a._panel:getUIByName("Label_inspireCD")
a._lb_inspire_cd:setText("")
local c=a._panel:getUIByName("ListView_1")
a._list_adapter_my=ListViewWithBaseCellAdapter:new()
a._list_adapter_my:regUI(c,LegionBattleUserHeadCell,70,5,6,70)
local d=a._panel:getUIByName("ListView_2")
a._list_adapter_enemy=ListViewWithBaseCellAdapter:new()
a._list_adapter_enemy:regUI(d,LegionBattleUserHeadCell,70,5,6,70)
a._panel_lihui_my=a._panel:getUIByName("Panel_lihui1")
a._panel_lihui_enemy=a._panel:getUIByName("Panel_lihui2")
local e=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)
if e and e[a._round]then
local f=e[a._round]
local h=f["attack_guildname"]
local i=f["defend_guildname"]
local j=g.mainData.legionData:getGuildID()
local k=g.mainData.legionBattleData:getIsAttackTeam(a._city_id,a._round,j)
local l=""
local m=""
if k then
l=h
m=i
else
l=i
m=h
end
a._lb_my_legion:setText(l)
a._lb_enemy_legion:setText(m)
end
local n=a._panel:getUIByName("Panel_effect")
UIEffectUtil:playArmature("jubtuanzhanVSTX",nil,ccp(0,0),0,n)
UIEffectUtil:playArmature("juntuanzhandouTX_VS_lizi",nil,ccp(568,500),0,a._panel)
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_VS)
g.util:performWithDelay(a._panel,function()
a._fireSound=AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_VSFIRE)
end,0.5)
a._panel_start=a._panel:getUIByName("Panel_6")
a._lb_start_time=a._panel:getUIByName("Label_time2")
a._lb_time_des=a._panel:getUIByName("Label_time2_0")
local o=a._panel:getUIByName("Label_daojishi2")
o:setText(string.format("%s:",lang("cd_time")))
a._panel_start:setVisible(false)
a._lb_start_time:setText("")
g.util.addLabelStroke(a._lb_time_des)
g.util.addLabelStroke(o)
a._lb_add_attack=a._panel:getUIByName("Label_attack")
a._lb_add_defence=a._panel:getUIByName("Label_defence")
a._lb_add_streak=a._panel:getUIByName("Label_qizi")
a._btn_buy_guwu=a._panel:getUIByName("Button_add1")
a._btn_buy_streak=a._panel:getUIByName("Button_add2")
a._img_city=a._panel:getUIByName("Image_city")
a._lb_city=a._panel:getUIByName("Label_cityName")
local p=g.databaseManager.clanBattleCityReader:getRowById(a._city_id)
local q=string.format("jsonUI/uiSource/clanBattleBuilding/%s.png",p.pic)
a._img_city:loadTexture(q)
a._img_city:setScale(0.5)
local r=p["city_name"]
a._lb_city:setText(r)
a._img_chat_red=a._panel:getUIByName("Image_redPoint")
a._img_chat_red:setVisible(false)
a._btn_buzhen=a._panel:getUIByName("Button_buzhen")
a._btn_buzhen:setVisible(false)
a._btn_jijie=a._panel:getUIByName("Button_jijie")
a._btn_jijie:setVisible(false)
local s=a._panel:getUIByName("Label_canyu")
s:setText(string.format("%s:",lang("legion_battle_join_reward_tip")))
a._lb_can_reward=a._panel:getUIByName("Label_rewardJoin")
g.util.addLabelStroke(s)
g.util.addLabelStroke(a._lb_can_reward)
local t=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local u=t["join_reward"]
local v=u[1]
if v then
local w=v[2]
a._lb_can_reward:setText(w)
end
end
function updateLayout(a)
a:removePrepareTimer()
a._left_prepare_time=a._proxy:getLeftPrepareTime(a._round)
if a._left_prepare_time>0 then
a:initPrepareTimer()
else
a._left_jijie_time=a._proxy:getLeftJijieTime(a._round)
if a._left_jijie_time>0 then
a:initJijieCdTimer(false)
else
a:initStartTimer(false)
end
end
a:updateMyTeamList()
a:updateEnemyTeamList()
a:updateGuwuLayer()
a:updateStreakLayer()
end
function initPrepareTimer(a)
a:removePrepareTimer()
local b=function()
a:removePrepareTimer()
a._img_prepare:setVisible(false)
a:initJijieCdTimer(true)
end
if a._left_prepare_time>0 then
if a._left_prepare_time and a._left_prepare_time>0 then
a._img_prepare:setVisible(true)
local c=function()
a._left_prepare_time=a._left_prepare_time-1
local b=g.timeUtil:getTimeMinuteString(a._left_prepare_time,true)
a._lb_prepare_cd:setText(b)
end
a._prepare_timer=g.timerManager:addTimer(1,c,b,a._left_prepare_time)
local d=g.timeUtil:getTimeMinuteString(a._left_prepare_time,true)
a._lb_prepare_cd:setText(d)
end
end
end
function initJijieCdTimer(a,b)
a:removeJijieTimer()
a._lb_time_des:setText(lang("legion_battle_start_des3"))
a._btn_buy_guwu:setVisible(false)
a._btn_buy_streak:setVisible(false)
a._lb_inspire_cd:setText("")
a._panel_start:setVisible(true)
if b then
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_LOCK)
end
local c=function()
a:removeJijieTimer()
a._btn_jijie:setVisible(false)
a:initStartTimer()
end
if not a._left_jijie_time then
a._left_jijie_time=a._proxy:getLeftJijieTime(a._round)
end
if a._left_jijie_time and a._left_jijie_time>0 then
a._btn_jijie:setVisible(true)
local d=function()
a._left_jijie_time=a._left_jijie_time-1
local b=g.timeUtil:getTimeMinuteString(a._left_jijie_time,true)
a._lb_start_time:setText(b)
end
a._jijie_timer=g.timerManager:addTimer(1,d,c,a._left_jijie_time)
local e=g.timeUtil:getTimeMinuteString(a._left_jijie_time,true)
a._lb_start_time:setText(e)
end
end
function initStartTimer(a)
a:removeStartTimer()
a._btn_buy_guwu:setVisible(false)
a._btn_buy_streak:setVisible(false)
a._lb_inspire_cd:setText("")
a._panel_start:setVisible(true)
local b=function()
a:removeStartTimer()
local b=a._proxy:getTeamNumber(true)
if b and b>0 then
local c={}
c["city_id"]=a._city_id
c["round"]=a._round
g.moduleManager.backScene()
g.moduleManager.open(g.sceneNameConst.legionBattleFightScene,c,true)
else
if a._end_info then
a:showFightEndPanel()
end
end
a._start_time_end=true
end
a._lb_time_des:setText(lang("legion_battle_start_des2"))
local c=g.timeManager:getServerTime()
local d=require("game.modules.legionBattle.LegionBattleProxy"):ins()
local e,f,h,i,j,k,l,m=d:getAllBattleFightTimer()
local n=g.databaseManager.clanBattleConfigReader:getClanBattlePrepareTime()
local o=g.databaseManager.clanBattleConfigReader:getClanBattleJijieTime()
local p=0
local q=60
if c>=m then
p=q+n+m+o-c
elseif c>=h then
p=q+n+h+o-c
end
a._left_start_time=p
if a._left_start_time>0 then
local r=function()
a._left_start_time=a._left_start_time-1
local b=g.timeUtil:getTimeMinuteString(a._left_start_time,true)
a._lb_start_time:setText(b)
end
a._start_timer=g.timerManager:addTimer(1,r,b,a._left_start_time)
local s=g.timeUtil:getTimeMinuteString(a._left_start_time,true)
a._lb_start_time:setText(s)
else
b()
end
end
function initInspireCdTimer(a)
a:removeInspireTimer()
a._lb_inspire_cd:setText("")
local b=a._proxy:getBuyInfo()
local c=0
local d=0
if b then
c=b["lst_inspire_time"]or 0
d=b["inspirate"]or 0
end
a._left_inpire_time=0
if c>0 then
local e=g.timeManager:getServerTime()
local f=a._proxy:getInspiereCd(d+1)
if c+f>e then
a._left_inpire_time=c+f-e
end
end
if a._left_inpire_time>0 then
local h=function()
a._lb_inspire_cd:setText("")
a._left_inpire_time=0
a:removeInspireTimer()
end
local i=function()
a._left_inpire_time=a._left_inpire_time-1
local b=g.timeUtil:getTimeMinuteString(a._left_inpire_time,true)
local c=string.format("%s:%s",lang("legion_battle_guwu_cd"),b)
a._lb_inspire_cd:setText(c)
end
a._inspire_cd_timer=g.timerManager:addTimer(1,i,h,a._left_inpire_time)
end
end
function updateMyTeamList(a)
local b=a._proxy:getTeamKey()
local c=a._proxy:getListShowData(b)
a._list_adapter_my:resetData(c)
a._my_team=c
if c and#c>0 then
local d=1
if a._my_select_index and a._my_select_index>0 then
d=a._my_select_index
end
a:handlerSelectIndex(d,c[d])
end
a:updateTeamNumber()
end
function updateEnemyTeamList(a)
local b=a._proxy:getTeamKey(true)
local c=a._proxy:getListShowData(b,true)
a._list_adapter_enemy:resetData(c)
a._enemy_team=c
if c and#c>0 then
local d=1
if a._enemy_select_index and a._enemy_select_index>0 then
d=a._enemy_select_index
end
a:handlerSelectIndex(d,c[d],true)
end
a:updateTeamNumber(true)
end
function resetTeamList(a)a:updateMyTeamList()a:updateEnemyTeamList()end
function updateGuwuLayer(a)
local b=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local c=b["inspire_attr"]
local d=0
local e=a._proxy:getBuyInfo()
if e then
d=e["inspirate"]or 0
end
cur_guwu_times=d+1
local f=c[1][2]
a._lb_add_attack:setText(string.format("+%s%%",f*d*100/10000))
local h=c[2][2]
a._lb_add_defence:setText(string.format("+%s%%",h*d*100/10000))
a:initInspireCdTimer()
end
function updateStreakLayer(a)
local b=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local c=b["continue_price"]
local d=b["continue_limit"]
local e=b["continue_add"]
local f=0
local h=a._proxy:getBuyInfo()
if h then
f=h["buyStreak"]or 0
end
local i=b["kill_limit"]
local j=i
for k=1,f do
j=e[k]+j
end
a._lb_add_streak:setText(j)
end
function receiveUpdateTeamList(a,b)
if not b or not b["data"]then
return
end
local c=b["data"]
local d=c["index"]
local e=c["is_enemy"]
local f=c["is_add"]
local h=c["is_remove"]
local i=c["need_reset"]
print("--------------- rank = ",d,"is_add = ",f,"is_remove = ",h,
"need_reset  = ",i,"is_enemy = ",e)
if not d then
return
end
local j=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(a._city_id)
if d>j then
return
end
if i then
if e then
a:updateEnemyTeamList()
else
a:updateMyTeamList()
end
else
if f then
a:handlerAddTeam(d,e)
elseif h then
a:handlerRemoveTeam(d,e)
end
end
end
_B(_M,"updateChatRed",3257)
function handlerAddTeam(a,b,c)
if not b then
return
end
local d=nil
local e=false
local f=a._proxy:getUserInfoByIndex(b,c)
if f then
local g=a._my_team
local h=a._list_adapter_my
local i=a._my_select_index
if c then
g=a._enemy_team
h=a._list_adapter_enemy
i=a._enemy_select_index
end
g[b]=f
h:addDataAt(f,b)
if not i then
e=true
end
end
if e then
a:handlerSelectIndex(b,f,c)
else
if c then
a:playEnemySound(f)
end
end
a:updateTeamNumber(c)
end
function playEnemySound(a,b)
if not b then
return
end
if a._enemySound then
AudioEngine.stopEffect(a._enemySound)
a._enemySound=nil
end
local c=nil
local d=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b.utid)
if b.dress_id>=3 then
if d==1 then
c=g.soundConst.SOUND_LEGION_BATTLE_USER_5
else
c=g.soundConst.SOUND_LEGION_BATTLE_USER_6
end
else
local e={}
if d==1 then
e={g.soundConst.SOUND_LEGION_BATTLE_USER_1,g.soundConst.SOUND_LEGION_BATTLE_USER_2,
g.soundConst.SOUND_LEGION_BATTLE_USER_7}
else
e={g.soundConst.SOUND_LEGION_BATTLE_USER_3,g.soundConst.SOUND_LEGION_BATTLE_USER_4,
g.soundConst.SOUND_LEGION_BATTLE_USER_8}
end
math.randomseed(os.clock())
local f=math.random(3)
c=e[f]
end
if c then
a._enemySound=AudioEngine.playEffectByID(c)
end
end
function handlerRemoveTeam(a,b,c)
if not b then
return
end
local d=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(a._city_id)
local e=a._my_team
local f=a._list_adapter_my
local h=a._my_select_index
if c then
e=a._enemy_team
f=a._list_adapter_enemy
h=a._enemy_select_index
end
table.remove(e,b)
f:removeDataAt(b)
if not h then
h=0
end
h=h-1
local i=#e
if i>0 then
h=math.max(h,1)
local j=a._proxy:getTeamNumber(c)
if i<d and j>=d then
local k=i+1
local l=math.min(j,d)
for m=k,l do
local n=a._proxy:getUserInfoByIndex(m,c)
if n then
e[m]=n
f:addDataAt(n,m)
end
end
end
end
local o=a._proxy:getUserInfoByIndex(h,c)
a:handlerSelectIndex(h,o,c)
a:updateTeamNumber(c)
end
function updateTeamNumber(a,b)
local c=nil
local d=nil
if b then
c=a._lb_enemy_num
d=#a._enemy_team
else
c=a._lb_my_num
d=#a._my_team
local e=g.databaseManager.clanBattleConfigReader:getClanBattleJijieLimit()
if d>=e then
g.util:shader(a._btn_jijie,1,true)
else
g.util:shader(a._btn_jijie,0,true)
end
end
local f=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(a._city_id)
c:setText(string.format("%d/%d",d,f))
end
function receiveSelectHead(a,b)
if not b or not b["data"]then
return
end
local c=b["data"]
local d=c["uname"]
local e=c["dress_id"]
local f=c["guild_id"]
local h=c["utid"]
local i=c["quality"]
local j=nil
local k=nil
local l=nil
local m=nil
local n=true
local o=c["fight_force"]
if g.mainData.legionData:getGuildID()==f then
j=a._lb_my_name
k=a._my_hero_sprite
l=a._panel_lihui_my
m=a._lb_my_force
n=false
a._cur_my_info=c
else
j=a._lb_enemy_name
k=a._enemy_hero_sprite
l=a._panel_lihui_enemy
m=a._lb_enemy_force
a._cur_enemy_info=c
a:playEnemySound(c)
end
local p=ccc3(g.qualityColourConst.getColourByQualityId(i))
j:setText(d)
j:setColor(p)
a:removeHeroSprite(k)
m:setText(o)
local q=g.databaseManager.heroReader:getInfoById(h)
local r=nil
if e then
local s=q["sex"]
local t=g.databaseManager.fashionReader:getRowById(e)
r=t["lihui_id"][s]
else
r=q["lh_id"]
end
k=g.spineSpriteManager:getLihuiSprite(r)
l:addChild(k)
if n then
a._enemy_hero_sprite=k
a._img_enemy_info:setVisible(true)
else
a._my_hero_sprite=k
a._img_my_info:setVisible(true)
end
end
function handlerSelectIndex(a,b,c,d)
if not b then
return
end
print("-------------- select_index = ",b)
local e=nil
if d then
e=a._list_adapter_enemy
a._enemy_select_index=b
else
e=a._list_adapter_my
a._my_select_index=b
end
if e then
e:selectedIndex(b)
end
if c then
local f={}
f["data"]=c
a:receiveSelectHead(f)
if d then
a:playEnemySound(c)
end
else
if d then
a._enemy_hero_sprite=a:removeHeroSprite(a._enemy_hero_sprite)
a._lb_enemy_name:setText("")
a._img_enemy_info:setVisible(false)
else
a._my_hero_sprite=a:removeHeroSprite(a._my_hero_sprite)
a._lb_my_name:setText("")
a._img_my_info:setVisible(false)
end
end
end
function receiveFightEnd(a,b)
if not b or not b["data"]then
return
end
local c=b["data"]
local d=c["city_id"]
local e=c["round"]
if d==a._city_id and e==a._round then
a._end_info=c
if a._start_time_end then
a:showFightEndPanel()
end
end
end
function showFightEndPanel(a)
if a._end_info then
local b=a._end_info["end_data"]
local c=function()
a:closeHandler()
g.moduleManager.close(g.panelNameConst.legionBattleEndPanel)
end
local d=b
d.backCb=c
g.moduleManager.open(g.panelNameConst.legionBattleEndPanel,{dto=d})
end
end
function playGuwuEffect(a)
local b=a._proxy:getBuyInfo()
local c=0
if b then
c=b["inspirate"]or 0
end
local d=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local e=d["inspire_attr"]
local f=e[1][2]
local h=string.format("+%s%%",f*100/10000)
local i=e[2][2]
local j=string.format("+%s%%",i*100/10000)
UIEffectUtil:playArmatureOnce("juntuanzhandouTX_guwu",nil,ccp(0,0),1,a._lb_add_attack)
UIEffectUtil:playArmatureOnce("juntuanzhandouTX_guwu",nil,ccp(0,0),1,a._lb_add_defence)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
local k=Label:create()
k:setAnchorPoint(CCPoint(0,0.5))
k:setFontSize(22)
k:setColor(ccc3(0,0xff,0))
k:setPosition(ccp(0,10))
k:setText(h)
a._lb_add_attack:addChild(k)
local l=Label:create()
l:setAnchorPoint(CCPoint(0,0.5))
l:setFontSize(22)
l:setColor(ccc3(0,0xff,0))
l:setText(j)
l:setPosition(ccp(0,10))
a._lb_add_defence:addChild(l)
local m=function()
k:removeFromParentAndCleanup(true)
end
local n=a:getAddLabelAction(m)
k:runAction(n)
local o=function()
l:removeFromParentAndCleanup(true)
end
local p=a:getAddLabelAction(o)
l:runAction(p)
end
function playStreakEffect(a)
local b=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local c=b["continue_add"]
local d=0
local e=a._proxy:getBuyInfo()
if e then
d=e["buyStreak"]or 0
end
local f=c[d]
UIEffectUtil:playArmatureOnce("juntuanzhandouTX_guwu",nil,ccp(0,0),1,a._lb_add_streak)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
local h=string.format("+%s",f)
local i=Label:create()
i:setAnchorPoint(CCPoint(0,0.5))
i:setPosition(ccp(0,10))
i:setFontSize(22)
i:setColor(ccc3(0,0xff,0))
i:setText(h)
a._lb_add_streak:addChild(i)
local j=function()
i:removeFromParentAndCleanup(true)
end
local k=a:getAddLabelAction(j)
i:runAction(k)
end
function getAddLabelAction(a,b)
local c=CCArray:create()
local d=CCArray:create()
d:addObject(CCMoveBy:create(1,ccp(0,20)))
d:addObject(CCFadeTo:create(1,0))
c:addObject(CCSpawn:create(d))
c:addObject(CCCallFunc:create(function()
if b then
b()
end
end))
return CCSequence:create(c)
end
function settingHandler(a)g.moduleManager.open(g.panelNameConst.legionBattleGuwuPanel)end
_B(_M,"barrageHandler",1123)
function guwuHandler(a)g.alertSuspend:showAlert(lang("hero_formation_alert_3"))end
function streakHandler(a)
local b=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local c=b["continue_limit"]
local d=0
local e=a._proxy:getBuyInfo()
if e then
d=e["buyStreak"]or 0
end
if d>=c then
g.alertSuspend:showAlert(lang("legion_battle_sreak_buy_limit"))
return
end
local f=function()
a._proxy:sendBuyStreak(function()
a:playStreakEffect()
a:updateStreakLayer()
end)
end
local h=b["continue_price"]
local i=b["continue_add"]
local j=0
local k=a._proxy:getBuyInfo()
if k then
j=k["buyStreak"]or 0
end
local l=math.min(j+1,c)
local m=h[l]
local n=string.format("%s%s",m[2],g.priceIconFactory:getPriceNameByTypeAndID(m[1]))
local o=i[l]
local p={
cancelCb=nil,
sureCb=f,
tip1=string.format(lang("legion_battle_buy_streak_tip1"),n,o),
tip2=string.format(lang("legion_battle_buy_streak_tip2"),c-j),
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,p)
end
function formationHandler(a,b)
local c=nil
if 1==b then
if a._cur_my_info then
c=a._cur_my_info["uid"]
end
elseif 2==b then
if a._cur_enemy_info then
c=a._cur_enemy_info["uid"]
end
end
if c and c~=g.mainData.userdata.uid then
FormationProxy:ins():sendGetOtherPositionInfo(c)
end
end
_B(_M,"chatHandler",3444)
function closeHandler(a)
if a._left_prepare_time and a._left_prepare_time>0 then
local b={
cancelCb=nil,
sureCb=function()a._proxy:sendLeaveFight()end,
tip1=lang("legion_battle_quit_tip"),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,b)
else
a._proxy:sendLeaveFight()
end
end
function jijieHandler(a)
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:getConvokeNumber(b)
if c and c>0 then
local d=g.databaseManager.clanBattleConfigReader:getClanBattleJijieLimit()
local e=a._proxy:getTeamNumber()
if e>=d then
g.alertSuspend:showAlert(lang("legion_battle_jijie_max_number"))
else
local f={}
f["city_id"]=a._city_id
f["round"]=a._round
g.moduleManager.open(g.panelNameConst.legionBattleInvitePanel,f)
end
else
g.alertSuspend:showAlert(lang("legion_no_privilege"))
end
end
_B(_M,"buzhenHandler",1728)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Button_danmu"]=function()a:barrageHandler()end
b["Button_add1"]=function()a:guwuHandler()end
b["Button_add2"]=function()a:streakHandler()end
b["Panel_touch1"]=function()a:formationHandler(1)end
b["Panel_touch2"]=function()a:formationHandler(2)end
b["Button_chat"]=function()a:chatHandler()end
b["Button_jijie"]=function()a:jijieHandler()end
b["Button_buzhen"]=function()a:buzhenHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_CHAT
b["Button_jijie"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buzhen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backScene(a)
super.backScene(a)
local b=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)
if a._start_time_end and b then
g.moduleManager.backScene()
end
end
function getName(a)return g.sceneNameConst.legionBattleReadyScene end end)
_R("game/modules/legionBattle/fight/LegionBattleUserHeadCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_select_armature=nil
_is_select=nil
function dispose(a)
a._data=nil
if a._select_armature then
a._select_armature:removeFromParentAndCleanup(true)
end
a._select_armature=nil
a:clearData()
super.dispose(a)
end
_B(_M,"clearData",3977,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_mainHead")
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:setTouchEnabled(false)
a:addChild(a._panel)
a._img_icon_bg=a._panel:getUIByName("Image_frame")
a._lb_name=a._panel:getUIByName("Label_name")
a._img_ziji=a._panel:getUIByName("Image_ziji")
a._img_ziji:setVisible(false)
g.util.addLabelStroke(a._lb_name)
a._head_width=60
end
_B(_M,"setData",3761,"updateCell",1310)
function checkIsMySelf(a)
local b=false
if g.mainData.userdata.uid==a._data["uid"]then
b=true
end
return b
end
function updateLayout(a)
a._lb_name:setText(a._data["uname"])
local b=a._data["quality"]
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a._lb_name:setColor(c)
if a._img_ziji then
local d=a:checkIsMySelf()
a._img_ziji:setVisible(d)
end
a:setUserHead()
end
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
local d="legion_battle_user_icon"
a._note_head_icon=string.format("%s_%s_%s",d,b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local e=a._data["quality"]
local f=a._data["dress_id"]
local h=g.userHeadManager:getUserHead(b,nil,a._head_width,a._head_width,c,a._note_head_icon,e,f)
a:addUserHead(h)
end
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",2231)
function setSelected(a)
a._is_select=true
if not a._select_armature then
a._select_armature=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,ccp(0,0),0,a._img_icon_bg,1)
a._select_armature:setScale(0.6)
end
a._select_armature:setVisible(true)
local b=a._data["guild_id"]
if g.mainData.legionData:getGuildID()==b then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
end
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_SELECT_HEAD,a._data)
end
function cancelSelected(a)
a._is_select=false
if a._select_armature then
a._select_armature:setVisible(false)
end
end
function shader(a,b)
if a._img_icon then
g.util:shader(a._img_icon,b,true)
end
g.util:shader(a._img_icon_bg,b,true)
if a._select_armature then
local c=false
if b==1 then
c=true
end
if a._is_select then
a._select_armature:setVisible(c)
end
end
end
_B(_M,"createTabSound",533) end)
_R("game/modules/legionBattle/fight/LegionBatttleFightUtil",function(...) module(...,seeall"lib.Class",_PS)UIEffectUtil=require"ui.UIEffectUtil"_streak_name_talbe=nil _red_color=ccc3(255,0,0)_dark_red_color=ccc3(176,23,31)FrameRate=60
_B(_M,"dispose",2512)
function removeRes(a)g.assetManager:removeRes"common/juntuanzhandou_death_down"g.assetManager:removeRes"common/juntuanzhandou_death_up"g.assetManager:removeRes"common/juntuanzhanTX_bluefire"g.assetManager:removeRes"common/juntuanzhanTX_headfire"g.assetManager:removeRes"common/juntuanzhanTX_redfire"g.assetManager:removeRes"common/juntuanzhanTX_liusha"g.assetManager:removeRes"common/juntuanzhanTX_wusha"g.assetManager:removeRes"common/juntuanzhanTX_sisha"g.assetManager:removeRes"common/juntuanzhanTX_sansha"g.assetManager:removeRes"common/juntuanzhanTX_shuangsha"g.assetManager:removeRes"common/juntuanzhanTX_miaosha"g.assetManager:removeRes"common/juntuanzhandouTX_zhongjieshalu"g.assetManager:removeRes"common/juntuanzhandouTX_1"g.assetManager:removeRes"common/juntuanzhandouTX_2"g.assetManager:removeRes"common/juntuanzhandouTX_3"g.assetManager:removeRes"common/zhanhunjiesuoTX"end
_B(_M,"ctor",6235)
function loadRes(a)g.assetManager:loadRes"common/juntuanzhandou_death_down"g.assetManager:loadRes"common/juntuanzhandou_death_up"g.assetManager:loadRes"common/juntuanzhanTX_bluefire"g.assetManager:loadRes"common/juntuanzhanTX_headfire"g.assetManager:loadRes"common/juntuanzhanTX_redfire"g.assetManager:loadRes"common/juntuanzhanTX_liusha"g.assetManager:loadRes"common/juntuanzhanTX_wusha"g.assetManager:loadRes"common/juntuanzhanTX_sisha"g.assetManager:loadRes"common/juntuanzhanTX_sansha"g.assetManager:loadRes"common/juntuanzhanTX_shuangsha"g.assetManager:loadRes"common/juntuanzhanTX_miaosha"g.assetManager:loadRes"common/juntuanzhandouTX_zhongjieshalu"g.assetManager:loadRes"common/juntuanzhandouTX_1"g.assetManager:loadRes"common/juntuanzhandouTX_2"g.assetManager:loadRes"common/juntuanzhandouTX_3"g.assetManager:loadRes"common/zhanhunjiesuoTX"end
_B(_M,"removeEffectCache",3693,"initEffectCache",5438)
function getAllCacheEffect(a)return a._effect_cache or{}end
function playChuchangEffect(a,b,c)if not b or not c then return end local d=c.start_pos or ccp(0,0)local e=c.end_pos or ccp(0,0)local f=c.call_back local h=c.hero_scale or 1 b:setPosition(d)local i=e.x-d.x local j=ccp(d.x+i*.25,d.y+150)local k=ccBezierConfig()k.controlPoint_1=d k.controlPoint_2=j k.endPosition=e local l=.06 local m=CCArray:create()m:addObject(CCBezierTo:create(l,k))m:addObject(CCScaleTo:create(.02,h,.9*h))m:addObject(CCScaleTo:create(.02,h,h))m:addObject(CCCallFunc:create(function()if f then f()end end))AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_ENTER)b:runAction(CCSequence:create(m))end
function playRoundEffect(a,b,c,d)if not b or not c then return end local e=c.max_round if e==1 then a:playOneKillRoundEffect(b,c,d)else a:playNormalRoundEffect(b,c,d)end end
function playOneKillRoundEffect(a,b,c,d)if not b or not c then return end local e=c.effect_paras local f=c.move_paras local h=c.damage_paras local i=c.max_round local j=c.is_win local k=f.attack_sprite local l=f.attack_paras local m=f.defend_sprite local n=f.defend_paras local o=function()if d then d()end end local p=function()k:setRotation(0)m:setRotation(0)if h then local c=h.attack_label local d=h.damage_call local e=h.defend_label local f=h.defend_call local i=function()if h.call_back then h.call_back()end end a:playDamageNumberEffect(c,d)a:playDamageNumberEffect(e,f,i)end g.util:performWithDelay(b,o,.02)end local q local r local s local t local u=1 local v=1 local w=ccp(668,320)if j then q=k r=l s=m t=n u=-1 else q=m r=n s=k t=l v=-1 w=ccp(448,320)end local x={}x.start_pos=r.start_pos x.end_pos=t.start_pos x.hero_scale=r.hero_scale x.gap=u a:playWinHeroAttackAction(q,x,p)a:playLoseHeroAttackAction(s,t)local y=e.effect_zorder local z=function()local a=c.stop_paras if a then local b=a.parent_panel local d=a.stop_time or 1 local e=a.stop_call local f=a.resume_call if b and not tolua.isnull(b)then if e then e()end local h=function()if f then f()end end g.util:performWithDelay(b,h,d)end end end local A=function()local c=a:createArmature("juntuanzhandouTX_3",b,w,y)c:setScaleX(v)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_FIGHT_3)local d=function()g.motionManager:shakeScreen(b,5,4,nil,2)end g.util:performWithDelay(b,d,.02)end g.util:performWithDelay(b,A,.02)end
function playWinHeroAttackAction(a,b,c,d)if not b or not c then return end local e=c.start_pos or ccp(0,0)local f=c.end_pos or ccp(0,0)local g=c.hero_scale or 1 local h=c.gap or 0 local i=b:getSize()local j=f.x+h*i.width*g*.5 local k=CCArray:create()local l=CCArray:create()l:addObject(CCMoveTo:create(.05,ccp(j,f.y)))local m=CCArray:create()m:addObject(CCRotateTo:create(.03,7))m:addObject(CCRotateTo:create(.03,0))l:addObject(CCSequence:create(m))k:addObject(CCSpawn:create(l))k:addObject(CCScaleTo:create(.02,g,.9*g))k:addObject(CCScaleTo:create(.02,g,g))k:addObject(CCMoveTo:create(.03,e))k:addObject(CCCallFunc:create(function()if d then d()end end))b:runAction(CCSequence:create(k))end
function playLoseHeroAttackAction(a,b,c,d)if not b or not c then return end local e=c.start_pos or ccp(0,0)local f=c.end_pos or ccp(0,0)local g=c.hero_scale or 1 local h=CCArray:create()h:addObject(CCScaleTo:create(.02,g,.9*g))local i=CCArray:create()i:addObject(CCScaleTo:create(.02,g,g))i:addObject(CCRotateTo:create(.02,7))h:addObject(CCSpawn:create(i))h:addObject(CCRotateTo:create(.02,0))h:addObject(CCEaseBounceOut:create(CCMoveBy:create(.02,ccp(0,-20))))h:addObject(CCCallFunc:create(function()if d then d()end end))b:runAction(CCSequence:create(h))end
function playNormalRoundEffect(a,b,c,d)if not b or not c then return end local e=c.effect_paras local f=c.move_paras local h=c.damage_paras local i=c.max_round local j=f.attack_sprite local k=f.attack_paras local l=f.defend_sprite local m=f.defend_paras local n=false if i==2 then n=true end local o=2 local p=0 local q=function()p=p+1 if p>=o then if d then d()end end end local r=function()if h.call_back then h.call_back()end end local s=function()j:setRotation(0)if h then local c=h.attack_label local d=h.damage_call local e=h.defend_label local f=h.defend_call a:playDamageNumberEffect(e,f)a:playDamageNumberEffect(c,d,r)end g.util:performWithDelay(b,q,.02)end local t=function()l:setRotation(0)g.util:performWithDelay(b,q,.02)end local u=function()local b=function()a:playHeroMoveBackAction(j,k,s)end local c=a:getHeroMoveEndCallBack(j,b,n)j:runAction(c)end a:playHeroMoveToAttackAction(j,k,u)local v=function()local c=function()local c=e.effect_pos local d=e.effect_zorder local f,h=a:getRoundEffectNameByMaxRound(i)AudioEngine.playEffectByID(h)local k=a:createArmature(f,b,c)g.motionManager:shakeScreen(b,5,4,nil,2)if not n then j:setColor(a._dark_red_color)l:setColor(a._red_color)end local o=function()a:playHeroMoveBackAction(l,m,t,true)end local p=a:getHeroMoveEndCallBack(l,o,n,true)l:runAction(p)end a:playHeroMoveToAttackAction(l,m,c)end g.util:performWithDelay(b,v,.01)end
function playHeroMoveToAttackAction(a,b,c,d)if not b or not c then return end local e=c.start_pos or ccp(0,0)local f=c.end_pos or ccp(0,0)local g=c.hero_scale or 1 b:setPosition(e)local h=f.x-e.x local i=ccp(e.x+h*.25,e.y+200)local j=ccBezierConfig()j.controlPoint_1=e j.controlPoint_2=i j.endPosition=f local k=.05 local l=CCArray:create()l:addObject(CCScaleTo:create(.02,g,.9*g))local m=CCArray:create()m:addObject(CCBezierTo:create(k,j))m:addObject(CCScaleTo:create(.1,g,g))m:addObject(CCRotateTo:create(.1,-7))local n=CCArray:create()n:addObject(CCDelayTime:create(.05))n:addObject(CCRotateTo:create(.08,7))n:addObject(CCScaleTo:create(.08,g,.9*g))m:addObject(CCSequence:create(n))l:addObject(CCSpawn:create(m))l:addObject(CCScaleTo:create(.05,g,g))l:addObject(CCCallFunc:create(function()if d then d()end end))b:runAction(CCSequence:create(l))end
function getHeroMoveEndCallBack(a,b,c,d,e)if not b then return end b:setRotation(0)if d then local f=ccp(-30,-50)local g=ccp(30,50)local h=a._dark_red_color if e then f=ccp(30,50)g=ccp(-30,-50)h=a._red_color end local i=CCArray:create()i:addObject(CCDelayTime:create(.05))i:addObject(CCEaseBounceOut:create(CCMoveBy:create(.1,ccp(0,-50))))local j=CCArray:create()j:addObject(CCMoveBy:create(.1,f))local k=CCArray:create()k:addObject(CCDelayTime:create(.06))k:addObject(CCCallFunc:create(function()b:setColor(h)end))j:addObject(CCSequence:create(k))i:addObject(CCSpawn:create(j))i:addObject(CCCallFunc:create(function()b:setColor(ccc3(255,255,255))end))i:addObject(CCMoveBy:create(.1,g))i:addObject(CCCallFunc:create(function()b:setColor(h)end))i:addObject(CCScaleBy:create(.1,.75,.75))i:addObject(CCCallFunc:create(function()c()end))return CCSequence:create(i)else local l=CCArray:create()l:addObject(CCDelayTime:create(.05))l:addObject(CCCallFunc:create(function()b:setColor(ccc3(255,255,255))end))local m=CCArray:create()m:addObject(CCEaseBounceOut:create(CCMoveBy:create(.1,ccp(0,-50))))m:addObject(CCScaleBy:create(.1,.75,.75))l:addObject(CCSequence:create(m))l:addObject(CCCallFunc:create(function()c()end))return CCSequence:create(l)end end
function playHeroMoveBackAction(a,b,c,d,e)if not b or not c then return end local f=c.start_pos or ccp(0,0)local g=c.end_pos or ccp(0,0)local h=c.hero_scale or 1 b:setPosition(g)local i=f.x-g.x local j=ccp(g.x+i*.25,g.y+150)local k=ccBezierConfig()k.controlPoint_1=g k.controlPoint_2=j k.endPosition=f local l=.05 local m=CCArray:create()m:addObject(CCScaleTo:create(.02,h,.9*h))local n=CCArray:create()n:addObject(CCBezierTo:create(l,k))n:addObject(CCScaleTo:create(.03,h,h))local o=CCArray:create()o:addObject(CCDelayTime:create(.02))o:addObject(CCRotateTo:create(.08,10))o:addObject(CCScaleTo:create(.08,h,.9*h))n:addObject(CCSequence:create(o))m:addObject(CCSpawn:create(n))m:addObject(CCCallFunc:create(function()if e then b:setColor(a._red_color)else b:setColor(a._dark_red_color)end end))m:addObject(CCScaleTo:create(.05,h,h))m:addObject(CCCallFunc:create(function()b:setColor(ccc3(255,255,255))end))m:addObject(CCCallFunc:create(function()if d then d()end end))b:runAction(CCSequence:create(m))end
_B(_M,"getRoundEffectNameByMaxRound",5174)
function playStreakEffect(a,b,c)if not b or not c then return end local d=c.kill_number local e=c.pos or ccp(0,0)local f=c.zorder local h=c.call_back local i=a:getStreakNameByKill(d)local j=a:getStreakSoundId(d)if j then AudioEngine.playEffectByID(j)end if i then a:createArmature(i,b,e,f,false,h)g.motionManager:shakeScreen(b,5,4,nil,2)else if h then h()end end end
_B(_M,"getStreakNameByKill",1603,"getStreakSoundId",6253)
function playStopKillEffect(a,b,c)if not b or not c then return end local d="juntuanzhandouTX_zhongjieshalu"local e=c.pos or ccp(0,0)local f=c.zorder local h=c.call_back a:createArmature(d,b,e,f,nil,h)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_ZHONGJIE)end
function playDamageNumberEffect(a,b,c,d)if not b then return end b:setVisible(true)local e=ccp(b:getPosition())b:setScale(.2)b:setOpacity(0)b:setPositionY(e.y-60)local f=CCArray:create()local g=CCArray:create()g:addObject(CCScaleTo:create(.1,1.5))g:addObject(CCFadeTo:create(.1,255))g:addObject(CCMoveBy:create(.1,ccp(0,60)))f:addObject(CCSequence:create(g))f:addObject(CCScaleTo:create(.05,.85))f:addObject(CCScaleTo:create(.05,1))f:addObject(CCDelayTime:create(.3))local h=CCArray:create()h:addObject(CCMoveBy:create(.05,ccp(0,20)))h:addObject(CCFadeTo:create(.15,0))h:addObject(CCScaleTo:create(.15,.8))f:addObject(CCCallFunc:create(function()if c then c()end end))f:addObject(CCSequence:create(h))f:addObject(CCCallFunc:create(function()b:setPosition(e)if d then d()end end))b:runAction(CCSequence:create(f))end
function playDeathEffect(a,b,c,d)if not b or not c then return end local e=c.call_back local f=c.down_effect local h=c.down_pos local i=c.down_zorder a:createArmature(f,b,h,down_zorder)local j=c.up_effect local k=c.up_pos local l=c.up_zorder a:createArmature(j,b,k,l,nil,e)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_DEATH)if d then local m=c.hero_scale or 1 local n=CCArray:create()n:addObject(CCScaleTo:create(.1,m,1.1*m))n:addObject(CCMoveBy:create(.1,ccp(0,30)))n:addObject(CCFadeTo:create(.1,0))d:runAction(CCSpawn:create(n))end end
function plyRoundDaoGuangEffect(a,b,c)if not b or not c then return end local d=c.max_round local e=c.pos or ccp(0,0)local f=c.zorder local h=c.call_back local i=c.start_call local j=c.armature_scalex or 1 local k,l,m=a:getDaoGuangEffectNameByRound(d)local n=CCArray:create()n:addObject(CCDelayTime:create(l/FrameRate))n:addObject(CCCallFunc:create(function()if i then i()end g.motionManager:shakeScreen(b,5,4,nil,2)local c=a:createArmature(k,b,e,f,nil,h)c:setScaleX(j)if m then AudioEngine.playEffectByID(m)end end))b:runAction(CCSequence:create(n))end
function getDaoGuangEffectNameByRound(a,b)if b==1 then return"juntuanzhandouTX_3",5,g.soundConst.SOUND_LEGION_BATTLE_FIGHT_3 elseif b==2 then return"juntuanzhandouTX_2",2,g.soundConst.SOUND_LEGION_BATTLE_FIGHT_2 elseif b>=3 then return"juntuanzhandouTX_1",2,g.soundConst.SOUND_LEGION_BATTLE_FIGHT_1 end end
function playDamageLabelEffect(a,b,c)if not b then return end local d=c.call_back local e=c.max_round local f=c.mid_call local g=0 if e==1 then g=6 else g=5 end b:setVisible(true)b:setScale(.2)b:setOpacity(0)local h=ccp(b:getPosition())b:setPositionY(h.y-60)local i=CCArray:create()local j=CCArray:create()j:addObject(CCScaleTo:create(.1,1.5))j:addObject(CCFadeTo:create(.1,255))j:addObject(CCMoveBy:create(.1,ccp(0,60)))i:addObject(CCDelayTime:create(g/FrameRate))i:addObject(CCSequence:create(j))i:addObject(CCScaleTo:create(.02,.85))i:addObject(CCScaleTo:create(.02,1))i:addObject(CCDelayTime:create(.05))i:addObject(CCCallFunc:create(function()if f then f()end end))local k=CCArray:create()k:addObject(CCMoveBy:create(.05,ccp(0,20)))k:addObject(CCFadeTo:create(.15,0))k:addObject(CCScaleTo:create(.15,.8))i:addObject(CCSequence:create(k))i:addObject(CCCallFunc:create(function()b:setPosition(h)if d then d()end end))if b and not tolua.isnull(b)then b:runAction(CCSequence:create(i))end end
function playPauseAction(a,b)if not b or not effect_paras then return end local c=effect_paras.pause_call local d=effect_paras.resume_call local e=CCArray:create()e:addObject(CCDelayTime:create(32/FrameRate))e:addObject(CCCallFunc:create(function()g.motionManager:shakeScreen(a,5,8,2/FrameRate,2)end))e:addObject(CCDelayTime:create(4/FrameRate))e:addObject(CCCallFunc:create(function()if c then c()end end))e:addObject(CCDelayTime:create(7/FrameRate))e:addObject(CCCallFunc:create(function()if d then d()end end))a:runAction(CCSequence:create(e))end
function playPopNameAction(a,b,c)if not b or not c then return end local d=c.effect_name local e=c.effect_parent local f=c.zorder local g=c.call_back local h=c.pos b:setOpacity(255)local i=ccp(b:getPosition())b:setPositionX(i.x+200)local j=CCArray:create()local k=CCMoveTo:create(.03,i)local l=CCDelayTime:create(.1)local m=CCFadeOut:create(.05)local n=CCCallFunc:create(function()if g then g()end end)j:addObject(k)j:addObject(l)j:addObject(m)j:addObject(n)b:runAction(CCSequence:create(j))a:createArmature(d,e,h,f)end
function createArmature(a,b,c,d,e,f,g,h)if b and c then d=d or ccp(0,0)e=e or 0 h=h or 3 local i=false local j=a._effect_cache[b]if j then i=true j:setVisible(true)j:setScale(1)j:setZOrder(e)else j=CCArmature:create(b)if f then c:addChild(j,e)else c:addNode(j,e)end end j:setPosition(d)local k=j:getAnimation()k:setSpeedScale(h)k:playWithIndex(0)k:setMovementEventCallFunc(function(a,b,c)if 1==b then if i then j:setVisible(false)k:setSpeedScale(1)else j:removeFromParentAndCleanup(true)end if g then g()end end end)return j end end end)
_R("game/modules/legionBattle/fight/invite/LegionBattleInviteCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
LegionBattleInviteProxy=_RM"legionBattle.fight.invite.LegionBattleInviteProxy"
_data=nil
_is_select=nil
_B(_M,"dispose",1637,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=LegionBattleInviteProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_inviteItem")
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_icon_bg=a._panel:getUIByName("Image_frame")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_offline=a._panel:getUIByName("Label_offline")
a._lb_force=a._panel:getUIByName("Label_battle")
a._lb_level=a._panel:getUIByName("Label_lv")
local b=a._panel:getUIByName("Label_7")
b:setText(lang("fight_force"))
a._check_box=a._panel:getUIByName("CheckBox_10")
a._check_box:setSelectedState(false)
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(b)
g.util.addLabelStroke(a._lb_force)
g.util.addLabelStroke(a._lb_offline)
g.util.addLabelStroke(a._lb_level)
a._head_width=100
a._check_box:addEventListenerCheckBox(function(b,c)a:selected(b,c)end)
end
_B(_M,"setData",3761,"updateCell",1310)
function updateLayout(a)
a._lb_name:setText(a._data["uname"])
local b=a._data["quality"]
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a._lb_name:setColor(c)
a._lb_force:setText(a._data["fight_force"])
a._lb_level:setText(a._data["level"])
local d=a._data["logoff_time"]
local e=g.timeManager:getServerTime()
local f=g.timeUtil:getFormatPassTime(e-d)
a._lb_offline:setText(f)
a._lb_offline:setColor(ccc3(0xbe,0xbe,0xbe))
a:updateSelect(a._proxy:checkIsSelect(a._data["uid"]))
a:setUserHead()
end
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
local d="legion_battle_user_icon"
a._note_head_icon=string.format("%s_%s_%s",d,b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local e=a._data["quality"]
local f=a._data["dress_id"]
local h=g.userHeadManager:getUserHead(b,nil,a._head_width,a._head_width,c,a._note_head_icon,e,f)
a:addUserHead(h)
local i=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(i,a._head_width)
a._head_frame:setPosition(ccp(a._head_width*0.5,a._head_width*0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addHeadHandler",941)
function addUserHead(a,b)
if b and a._img_icon_bg then
a:removeUserHead()
a._img_icon=b
a._img_icon:ignoreAnchorPointForPosition(false)
a._img_icon:setAnchorPoint(ccp(0,0))
a._img_icon_bg:addNode(a._img_icon)
end
end
_B(_M,"removeUserHead",4981)
function updateSelect(a,b)
a._is_select=b
a._check_box:setSelectedState(a._is_select)
if b then
a._proxy:addSelectUser(a._data["uid"])
else
a._proxy:removeSelectUser(a._data["uid"])
end
end
function selected(a,b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
local d=a._proxy:getSelectNumber()
local e=a._proxy:getMaxCanSelectNumber()
local f=true
if d>=e then
f=false
g.alertSuspend:showAlert(lang("legion_battle_max_jijie_tip"))
end
a:updateSelect(f)
sendNotification(g.noteConst.NOTE_LEGION_JIJIE_SELECT_UPDATE)
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a:updateSelect(false)
sendNotification(g.noteConst.NOTE_LEGION_JIJIE_SELECT_UPDATE)
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
end
function setGray(a,b)
local c=0
if b then
if not a._is_select then
c=1
end
end
g.util:shader(a._panel,c,true)
end
_B(_M,"createTabSound",533) end)
_R("game/modules/legionBattle/fight/invite/LegionBattleInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionBattleInviteProxy=_RM"legionBattle.fight.invite.LegionBattleInviteProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionBattleInviteCell=_RM"legionBattle.fight.invite.LegionBattleInviteCell"
_proxy=nil
function dispose(a)
a._proxy=nil
a:removeCDTimer()
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_JIJIE,a)
removeNotification(g.noteConst.NOTE_LEGION_JIJIE_SELECT_UPDATE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_JIJIE,a.updateJiJieInfo,a)
regNotification(g.noteConst.NOTE_LEGION_JIJIE_SELECT_UPDATE,a.updateJiJieSelectInfo,a)
end
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._city_id=c["city_id"]
a._round=c["round"]
a._proxy=LegionBattleInviteProxy:ins()
a._proxy:setCityId(a._city_id)
a._proxy:setRound(a._round)
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:addNoter()
a:panelReady()
a:updateJiJieInfo()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_invite")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_battle_jijie"))
a._btn_jijie=a._panel:getUIByName("Button_invite")
a._btn_jijie:setTitleText(lang("legion_battle_jijie"))
a._btn_jijie:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._lb_jijie=a._panel:getUIByName("Label_jijie")
local c=a._panel:getUIByName("ListView_3")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(c,LegionBattleInviteCell,140)
local d=a._proxy:getMemberList()
a._list_adapter:resetData(d)
end
function updateJiJieInfo(a)
if a and not tolua.isnull(a)then
a:updateJiJieSelectInfo()
a:initCDTimer()
end
end
function updateJiJieSelectInfo(a)
if a._lb_jijie and a._proxy then
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:getConvokeNumber(b)
local d=a._proxy:getHaveJiJieNum()or 0
local e=c-d
local f=a._proxy:getSelectNumber()or 0
local h=string.format("%s:%d/%d",lang("legion_battle_can_jijie"),f,e)
a._lb_jijie:setText(h)
end
end
function initCDTimer(a)
a:removeCDTimer()
if not a._proxy then
return
end
local b=a._proxy:getLstTime()
if b and b>0 then
local c=g.timeManager:getServerTime()
local d=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()
local e=d["pull_cd"]
a._left_cd_time=b+e-c
end
local f=function()
a:removeCDTimer()
a._btn_jijie:setTitleText(lang("legion_battle_jijie"))
a._btn_jijie:setTouchEnabled(true)
g.util:shader(a._btn_jijie,0,true)
end
if a._left_cd_time and a._left_cd_time>0 then
if a._left_cd_time and a._left_cd_time>0 then
local h=function()
a._left_cd_time=a._left_cd_time-1
a._btn_jijie:setTitleText(string.format("%s(%s)",lang("legion_battle_jijie"),a._left_cd_time))
end
a._cd_timer=g.timerManager:addTimer(1,h,f,a._left_cd_time)
a._btn_jijie:setTitleText(string.format("%s(%s)",lang("legion_battle_jijie"),a._left_cd_time))
a._btn_jijie:setTouchEnabled(false)
g.util:shader(a._btn_jijie,1,true)
end
end
end
_B(_M,"removeCDTimer",2562)
function sureHandler(a)a._proxy:sendSelectUser()a:close()end
function clickOutSideHandler(a)a._proxy:clearSelectUser()a:close()end
function createEventTable(a)
local b={}
b["Button_invite"]=function()a:sureHandler()end
return b
end
_B(_M,"createTabSound",1952)
function getName(a)return g.panelNameConst.legionBattleInvitePanel end end)
_R("game/modules/legionBattle/fight/invite/LegionBattleInviteProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
_ins=nil
_city_id=nil
_round=nil
_member_list=nil
_select_users=nil
_lst_time=nil
_have_jijie_num=nil
PGGE_REQUEST_NUM=g.databaseManager.clanReader:getMaxClanMember()
_B(_M,"ins",951,"ctor",223,"setCityId",552,"setRound",564,"_moduleRequestMethodName",316,"_moduleRequestArgs",516,"essentialData",1493)
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
else
a:sendGetJiJieInfo()
a:setMemberList(b)
end
end
function setMemberList(a,b)
a._member_list={}
if not b then
return
end
local c=type(b["data"])=="table"and b["data"]or{}
for d,e in pairs(c)do
local f=tonumber(e["status"]or 0)
local h=e["uid"]
if LegionConst.OFF_LINE==f then
if not g.mainData.legionBattleFightData:getUserInfoByUid(a._city_id,a._round,h)then
local i={}
for j,k in pairs(e)do
i[j]=k
end
table.insert(a._member_list,i)
end
end
end
local l=function(a,b)
local c=a["fight_force"]
local d=b["fight_force"]
return c>d
end
table.sort(a._member_list,l)
end
function sendGetJiJieInfo(a)
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_JIJIE_INFO,
function(b,c)
a._lst_time=b["muster_time"]or 0
a._have_jijie_num=b["muster_num"]or 0
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_JIJIE)
end,
{a._city_id,a._round})
end
function getLstTime(a)return a._lst_time end
function setLstTime(a,b)a._lst_time=b end
function getHaveJiJieNum(a)return a._have_jijie_num end
function getMemberList(a)return a._member_list or{}end
function addSelectUser(a,b)
if not a._select_users then
a._select_users={}
end
a._select_users[b]=true
end
function removeSelectUser(a,b)
if not a._select_users then
a._select_users={}
end
a._select_users[b]=nil
end
function clearSelectUser(a)a._select_users={}end
function getSelectUser(a,b)return a._select_users end
function checkIsSelect(a,b)
if a._select_users and b then
return a._select_users[b]
end
return false
end
function getSelectNumber(a)
if a._select_users then
local b=0
for c,d in pairs(a._select_users)do
if d then
b=b+1
end
end
return b
else
return 0
end
end
function getMaxCanSelectNumber(a)
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:getConvokeNumber(b)
return c-a._have_jijie_num
end
function sendSelectUser(a)
if a._select_users then
local b=false
local c={}
for d,e in pairs(a._select_users)do
if e then
table.insert(c,d)
b=true
end
end
if b then
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_JIJIE,
function(b,c)
a:clearSelectUser()
if b.ret=="ok"then
a:setLstTime(g.timeManager:getServerTime())
elseif b.ret=="in_cd"then
local d=b.res
g.alertSuspend:showAlert(lang("legion_battle_jijie_in_cd"))
end
end,
{c,a._city_id,a._round})
end
end
end end)
_R("game/modules/legionBattle/fight/legionBattleEnd/LegionBattleEndPanel",function(...) module(...,_SU"BasePanel",_PS)
LEGION_END_TITLE="copy/zhandoushengliTX_hengfu_guang"
LEGION_END="common/juntuanzhandouTX_jiesuan"
LEGION_WIN_LIGHT="common/juntuanzhandouTX_jiesuan_mianbanguang"
LEGION_WINEFFECT="common/juntuanzhandouTX_jiesuan_sheng"
function ctor(a,b,c)super.ctor(a)a._dto=c.dto end
_B(_M,"showFinished",129)
function _initLayout(a)
g.assetManager:loadRes(LEGION_END_TITLE)
g.assetManager:loadRes(LEGION_END)
g.assetManager:loadRes(LEGION_WIN_LIGHT)
g.assetManager:loadRes(LEGION_WINEFFECT)
a._panel=g.baseJsonUI:new("UI_clanBattle_jiesuan")
a:addWidget(a._panel)
a.lb_tips=a._panel:getUIByName("Label_tips")
a.img_win=a._panel:getUIByName("Image_bgWin")
a.img_lose=a._panel:getUIByName("Image_bgFail")
a.img_vs=a._panel:getUIByName("Image_vs")
a.lb_tips=a._panel:getUIByName("Label_tips")
a.img_clan1=a._panel:getUIByName("Image_clan1")
a.img_clan2=a._panel:getUIByName("Image_clan2")
a.panel_texiao2=a._panel:getUIByName("Panel_texiao2")
a.panel_win=a._panel:getUIByName("Panel_win")
a.panel_lose=a._panel:getUIByName("Panel_fail")
a.panel_mask=a._panel:getUIByName("Panel_cut")
a.panel_endEffect=a._panel:getUIByName("Panel_over")
a.img_guang=a._panel:getUIByName("Image_guang")
a.lb_clanName1=a._panel:getUIByName("Label_clanName1")
a.lb_clanName2=a._panel:getUIByName("Label_clanName2")
a.lb_clanNum1=a._panel:getUIByName("Label_clanNum1")
a.lb_clanNum2=a._panel:getUIByName("Label_clanNum2")
a.panel_battle1=a._panel:getUIByName("Panel_battle1")
a.panel_battle2=a._panel:getUIByName("Panel_battle2")
a.img_win1=a._panel:getUIByName("Image_winBg1")
a.lb_winName1=a._panel:getUIByName("Label_winName1")
a.lb_winAttack1=a._panel:getUIByName("Label_winAttack1")
a.panel_winHead1=a._panel:getUIByName("Panel_winHead1")
a.img_win2=a._panel:getUIByName("Image_winBg2")
a.lb_winName2=a._panel:getUIByName("Label_winName2")
a.lb_winAttack2=a._panel:getUIByName("Label_winAttack2")
a.panel_winHead2=a._panel:getUIByName("Panel_winHead2")
a.img_win3=a._panel:getUIByName("Image_winBg3")
a.lb_winName3=a._panel:getUIByName("Label_winName3")
a.lb_winAttack3=a._panel:getUIByName("Label_winAttack3")
a.panel_winHead3=a._panel:getUIByName("Panel_winHead3")
a.img_lose1=a._panel:getUIByName("Image_failBg1")
a.lb_loseName1=a._panel:getUIByName("Label_failName1")
a.lb_loseAttack1=a._panel:getUIByName("Label_failAttack1")
a.panel_loseHead1=a._panel:getUIByName("Panel_failHead1")
a.img_lose2=a._panel:getUIByName("Image_failBg2")
a.lb_loseName2=a._panel:getUIByName("Label_failName2")
a.lb_loseAttack2=a._panel:getUIByName("Label_failAttack2")
a.panel_loseHead2=a._panel:getUIByName("Panel_failHead2")
a.img_lose3=a._panel:getUIByName("Image_failBg3")
a.lb_loseName3=a._panel:getUIByName("Label_failName3")
a.lb_loseAttack3=a._panel:getUIByName("Label_failAttack3")
a.panel_loseHead3=a._panel:getUIByName("Panel_failHead3")
a.fc1_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_battle1:addChild(a.fc1_text)
a.fc2_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_battle2:addChild(a.fc2_text)
for b=1,3 do
if a._dto.win.damage_array[b]then
a["winHead"..b]=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,a._dto.win.damage_array[b].utid,1,g.priceTypeConst.TYPE_2)
a["panel_winHead"..b]:addChild(a["winHead"..b])
end
if a._dto.lose.damage_array[b]then
a["loseHead"..b]=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,a._dto.lose.damage_array[b].utid,1,g.priceTypeConst.TYPE_2)
a["panel_loseHead"..b]:addChild(a["loseHead"..b])
end
end
a.lb_tips:setText(lang("legion_battle_end_reward_tip"))
a:setBlackBg()
a:_initData()
end
function _initData(a)
a.lb_clanName1:setText(a._dto.win.guild_name)
a.lb_clanName2:setText(a._dto.lose.guild_name)
a.lb_clanNum1:setText(string.format("(%s/%s)",a._dto.win.number,a._dto.win.max_num))
a.lb_clanNum2:setText(string.format("(%s/%s)",a._dto.lose.number,a._dto.lose.max_num))
a.fc1_text:setText(tonumber(a._dto.win.fight_force))
a.fc2_text:setText(tonumber(a._dto.lose.fight_force))
for b=1,3 do
if a._dto.win.damage_array[b]then
a["img_win"..b]:setVisible(true)
a["lb_winName"..b]:setText(a._dto.win.damage_array[b].uname)
a["lb_winAttack"..b]:setText(string.format(lang("legion_battle_end_all_damage"),a._dto.win.damage_array[b].damage))
else
a["img_win"..b]:setVisible(false)
end
if a._dto.lose.damage_array[b]then
a["img_lose"..b]:setVisible(true)
a["lb_loseName"..b]:setText(a._dto.lose.damage_array[b].uname)
a["lb_loseAttack"..b]:setText(string.format(lang("legion_battle_end_all_damage"),a._dto.lose.damage_array[b].damage))
else
a["img_lose"..b]:setVisible(false)
end
end
a.img_loseEffect=ImageView:create()
a.img_loseEffect:loadTexture("jsonUI/uiSource/clanBattle/clanBattle_bai.png")
a.img_loseEffect:setAnchorPoint(ccp(0,1))
a.panel_lose:addChild(a.img_loseEffect)
AudioEngine.playEffectByID(203)
a:showEndEffect()
end
function showEndEffect(a)
local b=CCArray:create()
b:addObject(CCDelayTime:create(1/60))
local c=CCCallFunc:create(function()
AudioEngine.playEffectByID(80)
end)
b:addObject(c)
a:runAction(CCSequence:create(b))
local d="juntuanzhandouTX_jiesuan"
g.uiEffectUtil:playArmature(d,d,ccp(0,0),1,a.panel_endEffect)
local e=ccp(a.img_guang:getPositionX(),a.img_guang:getPositionY())
a.img_guang:setPositionX(1136)
g.uiEffectUtil:playMoveTo(a.img_guang,1,11,e)
a:_titleMotion()
a:_panelMove()
end
function _titleMotion(a)
local b="zhandoushengliTX_hengfu_guang"
g.uiEffectUtil:playArmature(b,b,ccp(a.panel_mask:getSize().width*.5,0),11,a.panel_mask)
end
function _panelMove(a)
local b=CCArray:create()
b:addObject(CCDelayTime:create(21/60))
local c=CCCallFunc:create(function()
AudioEngine.playEffectByID(418)
end)
b:addObject(c)
a:runAction(CCSequence:create(b))
g.uiEffectUtil:playMoveToThenBack(a.img_win,21,26,-a.img_win:getSize().width,0,2,-22,0)
g.uiEffectUtil:playMoveToThenBack(a.img_lose,21,26,a.img_win:getSize().width,0,2,40,0)
if a._dto.win.damage_array[1]then
g.uiEffectUtil:playMoveToThenBack(a.img_win1,30,35,-a.img_win1:getSize().width,0,2,-20,0)
end
if a._dto.lose.damage_array[1]then
g.uiEffectUtil:playMoveToThenBack(a.img_lose1,30,35,a.img_lose1:getSize().width,0,2,20,0)
end
if a._dto.win.damage_array[2]then
g.uiEffectUtil:playMoveToThenBack(a.img_win2,32,37,-a.img_win2:getSize().width,0,2,-20,0)
end
if a._dto.lose.damage_array[2]then
g.uiEffectUtil:playMoveToThenBack(a.img_lose2,32,37,a.img_lose2:getSize().width,0,2,20,0)
end
if a._dto.win.damage_array[3]then
g.uiEffectUtil:playMoveToThenBack(a.img_win3,34,39,-a.img_win3:getSize().width,0,2,-20,0)
end
if a._dto.lose.damage_array[3]then
g.uiEffectUtil:playMoveToThenBack(a.img_lose3,34,39,a.img_lose3:getSize().width,0,2,20,0)
end
g.uiEffectUtil:playFadeIn(a.img_vs,44,51)
local d=CCArray:create()
d:addObject(CCDelayTime:create(56/60))
local e=CCCallFunc:create(function()
AudioEngine.playEffectByID(415)
end)
d:addObject(e)
a:runAction(CCSequence:create(d))
local f="juntuanzhandouTX_jiesuan_sheng"
local h=g.uiEffectUtil:playArmature(f,f,ccp(0,0),56,a.panel_win)
local i="juntuanzhandouTX_jiesuan_mianbanguang"
g.uiEffectUtil:playArmature(i,i,ccp(0,0),70,a.panel_texiao2)
local j=CCArray:create()
j:addObject(CCDelayTime:create(91/60))
local k=CCCallFunc:create(function()
AudioEngine.playEffectByID(478)
end)
j:addObject(k)
a:runAction(CCSequence:create(j))
local l=function()
local b=CCArray:create()
local c=CCRotateBy:create(6/60,10)
local d=CCRotateBy:create(3/60,5)
b:addObject(c)
b:addObject(d)
a.img_loseEffect:runAction(CCSequence:create(b))
end
g.uiEffectUtil:playFadeIn(a.img_loseEffect,91,101,l)
local m=function()
a:setBlackBg(true)
a:setOutSideClose(true)
end
g.uiEffectUtil:delayDoCallback(a,143,m)
end
function close(a)a._dto.backCb()end
function dispose(a)
g.assetManager:removeRes(LEGION_END_TITLE)
g.assetManager:removeRes(LEGION_END)
g.assetManager:removeRes(LEGION_WIN_LIGHT)
g.assetManager:removeRes(LEGION_WINEFFECT)
a._dto=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.legionBattleEndPanel end end)
_R("game/modules/legionBattle/fight/manager/LegionBattleFightResManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil
_B(_M,"ins",951)
function clearData(a)
a:removeRoleRes(a.currentHeroResArray)
a:removeRoleRes(a.currentEnemyResArray)
a.currentHeroResArray=nil
a.currentEnemyResArray=nil
if(g.isDebug)then
g.assetManager:info()
end
end
function initData(a)a:clearData()a._current_res_array={}end
function addRoleResOnly(a,b,c)
local d=c and"currentEnemyResArray"or"currentHeroResArray"
a[d]=a:addRoleRes(b,function()
a:removeRoleRes(a[d])
end,{})
end
function addRoleRes(a,b,c,d)
if(not b)then
return
end
for e=1,#b do
local f=b[e]
table.insert(d,g.assetManager.getRolePath(f.motion_id))
end
g.assetManager:loadResFromList(d,c)
return d
end
_B(_M,"removeRoleRes",2174) end)
_R("game/modules/legionBattle/fight/report/LegionBattleReportProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_LEGION_BATTLE_GET_BATTLE_QUEUE end
function _moduleRequestArgs(a)
if a._lst_fight then
return{a._city_id,0,a._round}
else
return{a._city_id,1,a._round}
end
end
_B(_M,"essentialData",37)
function parseData(a,b)
local c=b["attack_queue"]
local d=b["defend_queue"]
g.mainData.legionBattleReporteData:initTeamInfo(a._city_id,a._round,c)
g.mainData.legionBattleReporteData:initTeamInfo(a._city_id,a._round,d,true)
local e={a._city_id,1,a._round}
if a._lst_fight then
e={a._city_id,0,a._round}
end
g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_REPORT,
function(b,c)
local d=b["replay"]
local e=b["result"]
g.mainData.legionBattleReporteData:setAttackInfo(a._city_id,a._round,d)
g.mainData.legionBattleReporteData:setFightEndData(a._city_id,a._round,e,a._lst_fight)
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_REPORT)
end,
e)
end
_B(_M,"setCityId",552,"getCityId",45,"setRound",564,"getRound",68)
function setLstFight(a,b)a._lst_fight=b end
function getMaxFightNum(a)
local b=g.mainData.legionBattleReporteData:getAttackInfoByCity(a._city_id,a._round)
if b then
return#b
end
end
function getFightEndData(a)
return g.mainData.legionBattleReporteData:getFightEndDataByCity(a._city_id,a._round)
end
function getUserInfoByUid(a,b,c)
return g.mainData.legionBattleReporteData:getUserInfoByUid(a._city_id,a._round,b,c)
end
function getUserInfoByIndex(a,b,c)
return g.mainData.legionBattleReporteData:getUserInfoByIndex(a._city_id,a._round,b,c)
end
function getTeamNumber(a,b)
return g.mainData.legionBattleReporteData:getTeamNumber(a._city_id,a._round,b)
end
function getTeamKey(a,b)
return g.mainData.legionBattleReporteData:getKeyDataByCityAndRound(a._city_id,a._round,b)or{}
end
function getStreakNumberByUid(a,b)
local c=g.mainData.legionBattleReporteData:getStreakDataByUid(a._city_id,a._round,b)
if c then
return c["streak"]
end
end
function getStreakData(a)
return g.mainData.legionBattleReporteData:getStreakDataByCityAndRound(a._city_id,a._round)
end
_B(_M,"getShowStreakRankData",8111)
function getAttackInfoByFightNum(a,b)
if not b then
return
end
return g.mainData.legionBattleReporteData:getAttackInfoByFightNum(a._city_id,a._round,b)
end
function getKillDataByUid(a,b)
if not b then
return
end
return g.mainData.legionBattleReporteData:getKillDataByUid(a._city_id,a._round,b)
end end)
_R("game/modules/legionBattle/fight/report/LegionBattleReportScene",function(...) module(...,_SM"legionBattle.fight.LegionBattleFightScene",_PS)LegionBattleReportProxy=_RM"legionBattle.fight.report.LegionBattleReportProxy"LegionBattleFightHeadCell=_RM"legionBattle.fight.LegionBattleFightHeadCell"LegionBattleKillRankItem=_RM"legionBattle.fight.LegionBattleKillRankItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"LegionBatttleFightUtil=_RM"legionBattle.fight.LegionBatttleFightUtil"LegionConst=_RC"LegionConst"_proxy=nil _effect_util=nil
function dispose(a)a:clearAllState()super.dispose(a)end
_B(_M,"removeNoter",858,"addNoter",1453,"clearAllState",3654)
function ctor(a,b,c)a:clearAllState()a._proxy=LegionBattleReportProxy:ins()a._city_id=b.city_id a._round=b.round a._lst_fight=b.lst_fight a._proxy:setCityId(a._city_id)a._proxy:setRound(a._round)a._proxy:setLstFight(a._lst_fight)a._is_report=true local d=a._proxy:getAttackInfoByFightNum(1)if d then a:dataReady()else a._proxy:checkDataAvialable(function()a:dataReady()end)end end
function dataReady(a)a:initData()a:initLayout()a:initBackGroundHero()a:updateBaseLayer()a:addNoter()a:sceneReady()a._effect_util=LegionBatttleFightUtil:new()a:initEffectCache()a._cur_fight_num=1 local b=false if a._cur_fight_num then local c=a._proxy:getAttackInfoByFightNum(a._cur_fight_num)if c then b=true end end if b then a._panel_battle:setVisible(true)a:startNewFight()else a._panel_battle:setVisible(false)a:playStartEffect()end if not a._is_national_war and not a._is_world_team and not a._is_awake_copy and not a._is_legion_cross and not a._is_team_battle_cs then a._bgSound=AudioEngine.playEffectByID(111)BarrageProxy:enterRoom(1,function()end)end if a._is_national_war and a._is_world_team or a._is_awake_copy or a._is_legion_cross or a._is_team_battle_cs then a._panel:getUIByName"Image_v":setVisible(false)local d=a._lb_pop_name:getPositionX()a._lb_pop_name:setPositionX(d-20)end a._panel:getUIByName"Button_jump":setVisible(true)end
_B(_M,"enterShow",2)
function playStartEffect(a)a._panel_battle:setVisible(true)end
function getCurAttackUid(a,b)return a._attack_info.attack_uid,a._attack_info.defend_uid end
function getTeamInfoByRound(a,b)local c=a._attack_info.round_info if not c then return end local d=c[b]if not d then return end return d.attack_pos_info,d.defend_pos_info end
function getDeathInfoByRound(a,b)local c=a._attack_info.round_info if not c then return{},{}end local d=c[b]if not d then return{},{}end return d.attack_death_info,d.defend_death_info end
function getHpInfoByRound(a,b)local c=a._attack_info.round_info if not c then return{},{}end local d=c[b]if not d then return{},{}end return d.attack_hp,a._attack_info.attack_max_hp,d.defend_hp,a._attack_info.defend_max_hp end
function updateBaseLayer(a)local b if a._lst_fight then b=g.mainData.legionBattleData:getLstWarInfoByCityId(a._city_id)else b=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)end if b and b[a._round]then local c=b[a._round]local d=c.attack_guildname local e=c.defend_guildname a._lb_my_legion:setText(d)a._lb_enemy_legion:setText(e)end end
_B(_M,"startNewFight",7080,"showFightEndPanel",6824)
function recieveReportDataNoter(a,b)a:startNewFight()end
_B(_M,"receiveNewFightNoter",36,"receiveFightEnd",36,"closeHandler",531,"getName",507) end)
_R("game/modules/legionBattle/map/LegionBattleMap",function(...) module(...,_SU"BaseUI",_PS)mapPicUrl={"jsonUI/publicSource/big/public_big_juntuanzuo.jpg","jsonUI/publicSource/big/public_big_juntuanyou.jpg"}LegionBattleMapCell=_RM"legionBattle.map.LegionBattleMapCell"SpecialLayer=require"ui.SpecialLayer"LegionBattleNPC=_RM"legionBattle.map.LegionBattleNPC"ManPVPProxy=_RM("legionBattle.map.man.ManPVPProxy"):ins()herosMap=nil
_B(_M,"createInstance",198)
function ctor(a,b,...)super.ctor(a,b,...)a.herosMap={}a._bgLayer=CCLayer:create()a._treeLayer=SpecialLayer:new()a._townLayer=SpecialLayer:new{spritePath="jsonUI/uiSourcePkg/clanBattleBuilding.pvr.ccz",spriteNum=200}a._manLayer=CCLayer:create()a:addChild(a._bgLayer,1)a:addChild(a._treeLayer,2)a:addChild(a._townLayer,3)a:addChild(a._manLayer,4)local c=a:getTouchPriority()a._bgLayer:setTouchPriority(c-1)a._treeLayer:setTouchPriority(c-2)a._townLayer:setTouchPriority(c-3)a._manLayer:setTouchPriority(c-4)a._mapCells={}a:createMapBg()a:createMapCell()for d,e in pairs(g.mainData.mapManData.manInfoSimpleMap)do a:createHero(e)end ManPVPProxy:updataCDTimer()a:addNoter()end
function removeNoter(a)if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,a)then removeNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,a)end if hasNotification(g.noteConst.NOTE_LEGION_ADD_NEW_MAN,a)then removeNotification(g.noteConst.NOTE_LEGION_ADD_NEW_MAN,a)end if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_SWEEP_MAN,a)then removeNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_SWEEP_MAN,a)end end
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,a._updateStatus,a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_SWEEP_MAN,a._clearSweepMan,a)regNotification(g.noteConst.NOTE_LEGION_ADD_NEW_MAN,a._addNewMan,a)end
function _addNewMan(a,b)local c=b.data.man a:createHero(c)sendNotification(g.noteConst.NOTE_LEGION_MAN_SUCCESS)end
function _updateStatus(a,b)local c=b.data.old_key local d=b.data.newMan if a.herosMap[c]then local e=function()a.herosMap[c]:dispose()a.herosMap[c]:removeFromParentAndCleanup(true)a.herosMap[c]=nil if d then a:createHero(d)else sendNotification(g.noteConst.NOTE_LEGION_MAN_SUCCESS)end end a.herosMap[c]:setNPCTouchEnabled(false)a.herosMap[c]._action:setSpeed(3)a.herosMap[c]:runAction(CCFadeOut:create(.05))AudioEngine.playEffectByID(484)g.util:performWithDelay(a.herosMap[c],e,.05)end end
function _clearSweepMan(a)for b,c in ipairs(ManPVPProxy.sweep_man_keys)do if a.herosMap[c]then local d=function()a.herosMap[c]:dispose()a.herosMap[c]:removeFromParentAndCleanup(true)a.herosMap[c]=nil end a.herosMap[c]:setNPCTouchEnabled(false)a.herosMap[c]._action:setSpeed(3)a.herosMap[c]:runAction(CCFadeOut:create(.05))g.util:performWithDelay(a.herosMap[c],d,.05)end end sendNotification(g.noteConst.NOTE_LEGION_MAN_SUCCESS)end
_B(_M,"createMapBg",6999)
function createMapCell(a)local b=g.mainData.legionBattleData:getAllCityMapInfo()for c,d in pairs(b)do local e=LegionBattleMapCell:new{data=d}e:setCellPosition(ccp(d.dbItem.loaction[1]-e:getContentSize().width/2,d.dbItem.loaction[2]-e:getContentSize().height/2))if e.yan_down_armature then a._townLayer._bathDown:addChild(e.yan_down_armature)end a._townLayer._bathSprite:addChild(e.touchSprite)a._townLayer._bathSprite:addChild(e.spriteCityNameBg)a._townLayer._layer:addChild(e)if e.yan_up_armature then a._townLayer._bath:addChild(e.yan_up_armature)end e:setMapArmatureParent(a._townLayer._effectLayer)e:regUpYanEffectPanel(a._townLayer._bath)e:regDownYanEffectPanel(a._townLayer._bathDown)table.insert(a._mapCells,e)end end
function clearMapCells(a)for b,c in ipairs(a._mapCells)do c:dispose()c:removeFromParentAndCleanup(true)c=nil end a._mapCells={}end
function clearHerosMap(a)for b,c in pairs(a.herosMap)do c:dispose()c:removeFromParentAndCleanup(true)c=nil end a.herosMap={}end
function createHero(a,b)local c=LegionBattleNPC:new{item=b}a._manLayer:addChild(c)local d=b.pointsTb c:setPosition(ccp(d[1][1],d[1][2]))local e=c:getAnimation()e:play"MOVE1"local f={}for g,h in ipairs(d)do table.insert(f,h)end local i=#d while i>1 do i=i-1 table.insert(f,d[i])end local j=b.speed local k=CCArray:create()for l,m in ipairs(f)do local n=f[l+1]or f[1]local o=a:getMoveTime(m,n,j)local p=function()local b=a:getAnimationIndex({x=m[1],y=m[2]},{x=n[1],y=n[2]})if b>0 and string.format("MOVE%s",b)~=e:getCurrentMovementID()then e:play(string.format("MOVE%s",b))end end local q=CCMoveTo:create(o,ccp(n[1],n[2]))k:addObject(CCCallFunc:create(p))k:addObject(q)end local r=CCRepeatForever:create(CCSequence:create(k))local s=CCSpeed:create(r,1)c:runAction(s)c._action=s a.herosMap[b.key]=c end
function getMoveTime(a,b,c,d)local e=b[1]-c[1]local f=b[2]-c[2]local g=(e^2+f^2)^.5 return g/d end
function degreeFun(a,b,c)local d=c.x-b.x local e=c.y-b.y local f=math.atan2(e,d)return f/math.pi*180 end
function getAnimationIndex(a,b,c)local d=a:degreeFun(b,c)local e=(d+360)%360 return math.ceil(e/45)end
function dispose(a)a:removeNoter()a:clearHerosMap()a:clearMapCells()super.dispose(a)end end)
_R("game/modules/legionBattle/map/LegionBattleMapCell",function(...) module(...,_SU"BaseUI",_PS)LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"LegionConst=_RC"LegionConst"TouchSprite=require"ui.touchSprite.TouchSprite"UIEffectUtil=require"ui.UIEffectUtil"yan_up_armature=nil yan_down_armature=nil SMALL_CITY_DIS=30
_B(_M,"createInstance",198)
function dispose(a)a:removeNoter()a:removeSwordArmature()a:removeMapArmature()a:removeRewardBoxArmature()a:removeYanArmature()a._box_sprite=nil a._proxy=nil a._data=nil a._panel=nil a._isSending=false a._parent=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b)a._data=b.data a._proxy=LegionBattleProxy:ins()a._proxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)a:addNoter()a:initLayout()a:setData(a._data)end
function removeNoter(a)if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)then removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)end if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)then removeNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)end if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_PUSH_MAP,a)then removeNotification(g.noteConst.NOTE_LEGION_BATTLE_PUSH_MAP,a)end if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a)then removeNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a)end if hasNotification(g.noteConst.NOTE_LEGION_UPDATE_CITY_SIGN_NUMBER)then removeNotification(g.noteConst.NOTE_LEGION_UPDATE_CITY_SIGN_NUMBER,a)end end
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a._updateStatus,a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a._updateStatus,a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_PUSH_MAP,a._updateCell,a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a.updateRewardBoxInfo,a)regNotification(g.noteConst.NOTE_LEGION_UPDATE_CITY_SIGN_NUMBER,a.updateYanEffect,a)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clanBattle_building"a:addChild(a._panel)a.lb_cityName=a._panel:getUIByName"Label_cityName"a.img_clanNameBg=a._panel:getUIByName"Image_nameBg"a.panel_cityName=a._panel:getUIByName"Panel_cityName"a.lb_clanName=a._panel:getUIByName"Label_clanName"a.panel_location=a._panel:getUIByName"Panel_location"a.panel_texiao=a._panel:getUIByName"Panel_texiao"a.img_clan=a._panel:getUIByName"Image_6"g.util.addLabelStroke(a.lb_cityName,ccc3(0,0,0))end
function setData(a,b)a.lb_cityName:setText(b.dbItem.city_name)if not(b.dbItem.is_big and b.dbItem.is_big==1)then a.lb_cityName:setPositionY(a.lb_cityName:getPositionY()+SMALL_CITY_DIS)end a:setContentSize(a._panel:getSize())if b.guild_id==0 then a.img_clanNameBg:setVisible(false)else a.lb_clanName:setText(b.guild_name)a.img_clan:loadTexture(g.databaseManager.clanIconReader:getIconPathById(b.guild_icon))if g.mainData.legionData:getGuildID()and b.guild_id==g.mainData.legionData:getGuildID()then a.img_clan:loadTexture(g.databaseManager.clanIconReader:getIconPathById(g.mainData.legionData:getGuildIconId()or b.guild_icon))end a.img_clanNameBg:setVisible(true)end a:checkIsCurrentGuideSignSuccess()local c=string.format("jsonUI/uiSource/clanBattleBuilding/%s.png",b.dbItem.pic)local d=string.format("jsonUI/uiSource/clanBattleBuilding/%s.png",b.dbItem.quality)a.spriteCityNameBg=CCSprite:create(d)a.touchSprite=TouchSprite:new{creater=function()return CCSprite:create(c)end}a._isSending=false a.touchSprite:registerTouchEvent(function(c,d,e)if c==1 then a.oldp=ccp(d,e)a.ismove=false AudioEngine.playEffectByID(g.soundConst.SOUND_CLICK_BUILD)a.touchSprite:setScale(.9)g.util:shader(a.touchSprite,1,true,true)else if c==2 then if a.ismove==false then local f=ccp(d,e)a.ismove=a:_isMove(a.oldp,f)end elseif c==3 then if a.ismove==false then if a._isSending==false then a._proxy:checkSignedLegions(b)a._isSending=true end local h=function()a._isSending=false end g.uiEffectUtil:delayDoCallback(a,1,h)end a.oldp=nil a.ismove=false else a.oldp=nil a.ismove=false end if not a.ismove then a.touchSprite:setScale(1)g.util:shader(a.touchSprite,0,true)end end end)a:updateRewardBoxInfo()a:updateYanEffect()end
MOVE_DIS=20
_B(_M,"_isMove",3282,"_dis",5718)
function _updateCell(a,b)local c=b.data if c then local d=c.city_id if d and d~=a._data.dbItem.id then return end end a.lb_cityName:setText(a._data.dbItem.city_name)if a._data.guild_id==0 then a.img_clanNameBg:setVisible(false)else a.lb_clanName:setText(a._data.guild_name)a.img_clan:loadTexture(g.databaseManager.clanIconReader:getIconPathById(a._data.guild_icon))if g.mainData.legionData:getGuildID()and a._data.guild_id==g.mainData.legionData:getGuildID()then a.img_clan:loadTexture(g.databaseManager.clanIconReader:getIconPathById(g.mainData.legionData:getGuildIconId()or a._data.guild_icon))end a.img_clanNameBg:setVisible(true)end a:updateRewardBoxInfo()end
function _updateStatus(a)a:checkIsCurrentGuideSignSuccess()end
function checkIsCurrentGuideSignSuccess(a)a:removeMapArmature()for b,c in pairs(a._proxy:getSignStatusData())do if a._data.dbItem.id==tonumber(b)then a:addMapArmature()if not tolua.isnull(a._parent)then a._parent:addChild(a.mapArmature,1)a.mapArmature:setPosition(ccp(a._cellPos.x+a.panel_texiao:getPositionX(),a._cellPos.y+a.panel_texiao:getPositionY()+20))end end end if a._proxy:getBattleState()==LegionConst.STATE_OTHER then a:removeSwordArmature()return end for d,e in pairs(a._proxy:getSignStatusData())do if a._data.dbItem.id==tonumber(d)then a:addSwordArmature()end end local f=a._proxy:getBattleState()if f==LegionConst.STATE_BATTLE then a:updateYanEffect()else a:removeYanArmature()end end
function setMapArmatureParent(a,b)a._parent=b if a.mapArmature then b:addChild(a.mapArmature,1)end end
function createMapArmature(a)local b=CCArmature:create"juntuanzhandouTX_ditu"local c=b:getAnimation()c:play("juntuanzhandouTX_ditu",-1,-1,1)return b end
function addMapArmature(a)if a.mapArmature==nil then a.mapArmature=a:createMapArmature()if a._data.dbItem.is_big and a._data.dbItem.is_big==1 then a.mapArmature:setScale(1)else a.mapArmature:setScale(.9)end end end
function removeMapArmature(a)if not tolua.isnull(a.mapArmature)then a.mapArmature:removeFromParentAndCleanup(true)end a.mapArmature=nil end
function removeSwordArmature(a)if not tolua.isnull(a.swordArmature)then a.swordArmature:removeFromParentAndCleanup(true)end a.swordArmature=nil end
function addSwordArmature(a)if a.swordArmature==nil then a.swordArmature=a:createSwordArmature()a:addChild(a.swordArmature)a.swordArmature:setPosition(ccp(100,210))end end
_B(_M,"createSwordArmature",4767)
function updateRewardBoxInfo(a)a:removeRewardBoxArmature()a._box_sprite={}local b=a._data.dbItem.id local c=g.mainData.legionBattleFightData:getRewardInfoByCityId(b)local d=false local e=ccp(160,50)if c then local f=function(c,d,e,f)if c==3 then local h=f:getTag()AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)local i={}i.city_id=a._data.dbItem.id i.reward_time=h local j=function(a)g.moduleManager.open(g.panelNameConst.legionBattleBoxRewardPanel,a)end a._proxy:sendGetRewardTimeMemberType(b,h,i,j)end end for h,i in pairs(c)do local j=TouchSprite:new{creater=function()return a:createBoxArmature()end}j:setTouchSpritePriority(-1)j:setTag(h)j:registerTouchEvent(f)j:setPosition(e)e.x=e.x-80 a:addChild(j)table.insert(a._box_sprite,j)d=true end end if not d then local k=function(b,c,d,e)if b==3 then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)local f=e:getTag()local h={}h.member_type=g.mainData.legionData:getGuildMemberType()h.city_id=a._data.dbItem.id h.reward_time=f g.moduleManager.open(g.panelNameConst.legionBattleBoxRewardPanel,h)end end local l=a._proxy:getNextCityRewardTime(a._data.dbItem.id)or{}for m,n in pairs(l)do local o=TouchSprite:new{creater=function()return a:createBoxImage()end}o:setTouchSpritePriority(-1)o:setTag(n)o:registerTouchEvent(k)o:setPosition(e)e.x=e.x-80 a:addChild(o)table.insert(a._box_sprite,o)end end end
function createBoxArmature(a)local b=CCArmature:create"baoxiangTX"local c=b:getAnimation()c:playWithIndex(0)b:setAnchorPoint(ccp(.5,.5))b:setScale(.7)return b end
function createBoxImage(a)local b=string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_close")local c=CCSprite:create(b)c:setScale(.7)return c end
function removeRewardBoxArmature(a)if a._box_sprite then for b,c in pairs(a._box_sprite)do if c and not tolua.isnull(c)then c:removeFromParentAndCleanup(true)end end end a._box_sprite=nil end
function updateYanEffect(a)if not a or tolua.isnull(a)then return end a:removeYanArmature()local b=false local c=a._proxy:getBattleState()if c==LegionConst.STATE_BATTLE then b=a._proxy:getIsInBattleByCity(a._data.dbItem.id)end if b then a.yan_up_armature=a:createArmatureEffect"juntuanzhandouTX_yanwu_up"a.yan_down_armature=a:createArmatureEffect"juntuanzhandouTX_yanwu_down"if a._panel_up_panel then a._panel_up_panel:addChild(a.yan_up_armature)end if a._panel_down_panel then a._panel_down_panel:addChild(a.yan_down_armature)end a:updateYanPos()end end
function createArmatureEffect(a,b)if not b then return end local c=CCArmature:create(b)local d=c:getAnimation()d:playWithIndex(0)c:setAnchorPoint(ccp(.5,.5))return c end
function removeYanArmature(a)if a.yan_up_armature and not tolua.isnull(a.yan_up_armature)then a.yan_up_armature:removeFromParentAndCleanup(true)end a.yan_up_armature=nil if a.yan_down_armature and not tolua.isnull(a.yan_down_armature)then a.yan_down_armature:removeFromParentAndCleanup(true)end a.yan_down_armature=nil end
function regUpYanEffectPanel(a,b)a._panel_up_panel=b end
function regDownYanEffectPanel(a,b)a._panel_down_panel=b end
function setCellPosition(a,b)a._cellPos=b a:setPosition(b)a.touchSprite:setPosition(ccp(b.x+a.panel_location:getPositionX(),b.y+a.panel_location:getPositionY()))if a._data.dbItem.is_big and a._data.dbItem.is_big==1 then a.spriteCityNameBg:setPosition(ccp(b.x+a.panel_cityName:getPositionX(),b.y+a.panel_cityName:getPositionY()))if a.mapArmature then a.mapArmature:setPosition(ccp(b.x+a.panel_texiao:getPositionX(),b.y+a.panel_texiao:getPositionY()))end else a.spriteCityNameBg:setPosition(ccp(b.x+a.panel_cityName:getPositionX(),b.y+a.panel_cityName:getPositionY()+SMALL_CITY_DIS))if a.mapArmature then a.mapArmature:setPosition(ccp(b.x+a.panel_texiao:getPositionX(),b.y+a.panel_texiao:getPositionY()+20))end end a:updateYanPos()end
function updateYanPos(a)local b=a._cellPos if not b then return end if a.yan_up_armature and not tolua.isnull(a.yan_up_armature)then local c=ccp(b.x+a.panel_location:getPositionX(),b.y+a.panel_location:getPositionY()-30)a.yan_up_armature:setPosition(c)end if a.yan_down_armature and not tolua.isnull(a.yan_down_armature)then local d=ccp(b.x+a.panel_location:getPositionX(),b.y+a.panel_location:getPositionY()+30)a.yan_down_armature:setPosition(d)end end end)
_R("game/modules/legionBattle/map/LegionBattleNPC",function(...) module(...,_SU"BaseUI",_PS)
TouchSprite=_RU"touchSprite.TouchSprite"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"createInstance",198,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._item=b.item
a:createNPC()
a:createNameLb()
a:_setData()
end
function createNameLb(a)
a.lb_name=Label:create()
a.lb_name:setFontSize(20)
a.lb_name:setColor(ccc3(0xff,0xff,0xff))
a.lb_name:setAnchorPoint(CCPoint(0.5,0.5))
a.img_bg=ImageView:create()
a.img_bg:ignoreContentAdaptWithSize(false)
a.img_bg:loadTexture("jsonUI/publicSource/title/public_title_black_di.png")
a:addChild(a.img_bg)
a.img_bg:addChild(a.lb_name)
a.img_bg:setPosition(ccp(0,100))
g.util.addLabelStrokeHex(a.lb_name,"000000")
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_man_hero")
a:addChild(a._panel)
a._panel:setPosition(ccp(-70,100))
a.img_bg=a._panel:getUIByName("Image_bg")
a.img_head=a._panel:getUIByName("Image_head")
a.lb_name=a._panel:getUIByName("Label_name")
a.lb_lv=a._panel:getUIByName("Label_lv")
a.img_bg:ignoreContentAdaptWithSize(false)
end
function _setData(a)
a.lb_name:setText(a._item.uname)
a.img_bg:setSize(CCSize(a.lb_name:getSize().width+35,a.lb_name:getSize().height+4))
local b=a.lb_name:getSize().width
end
function createNPC(a)
if a._npc==nil then
a._npc=TouchSprite:new({creater=function()
return CCArmature:create("qimaxiaobing_hei")
end})
a:addChild(a._npc)
a._canTouch=true
end
a._npc:registerTouchEvent(function(b,c,d)
if not a._canTouch then
return
end
if b==1 then
a.oldp=ccp(c,d)
a.ismove=false
elseif b==2 then
if a.ismove==false then
local e=ccp(c,d)
a.ismove=a:_isMove(a.oldp,e)
end
elseif b==3 then
if a.ismove==false then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.manPVPPanel,{info=a._item})
end
a.oldp=nil
a.ismove=false
else
a.oldp=nil
a.ismove=false
end
end)
end
function setNPCTouchEnabled(a,b)a._canTouch=b end
MOVE_DIS=20
_B(_M,"_isMove",3282,"_dis",5718)
function getAnimation(a)return a._npc:getAnimation()end end)
_R("game/modules/legionBattle/map/LegionBattleSelectCityPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
function dispose(a)
a._proxy=nil
a:removeNoter()
a:removeCdTimer()
end
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionBattleProxy:ins()
a:initLayout()
a:updateLayout()
a:setOutSideClose(true)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_choose")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_name")
b:setText(lang("legion_battle_select_city"))
g.util.addLabelStroke(b)
a._btn_sure=a._panel:getUIByName("Button_confirm")
a._btn_sure:enableTitleStroke(ccc3(0,0,0),1,true)
a._lb_left_city=a._panel:getUIByName("Label_cityName1")
a._img_left_city=a._panel:getUIByName("Image_city1")
a._img_left_name=a._panel:getUIByName("Image_cityName1")
a._img_left_select=a._panel:getUIByName("Image_gou1")
a._lb_right_city=a._panel:getUIByName("Label_cityName2")
a._img_right_city=a._panel:getUIByName("Image_city2")
a._img_right_name=a._panel:getUIByName("Image_cityName2")
a._img_right_select=a._panel:getUIByName("Image_gou2")
a._lb_left_cd=a._panel:getUIByName("Label_time")
local c=g.timeManager:getServerTime()
local d,e=a._proxy:checkIsSelectCityTime()
a._left_cd=e or 0
local f=false
local h=1
if a._left_cd>0 then
f=true
h=0
end
a._img_left_city:setTouchEnabled(f)
a._img_right_city:setTouchEnabled(f)
g.util:shader(a._btn_sure,h)
a._btn_sure:setTouchEnabled(f)
a:initCdTimer()
end
function updateLayout(a)
local b={[4]={},[5]={}}
local c=1
for d,e in pairs(b)do
local f=e["dbItem"]
f=f or g.databaseManager.clanBattleCityReader:getClanBattleCityByID(d)
local h=string.format("jsonUI/uiSource/clanBattleBuilding/%s.png",f.quality)
local i=string.format("gameImage/clanBattleBuilding/%s.png",f.pic)
if c==1 then
a._lb_left_city:setText(f.city_name)
a._img_left_city:loadTexture(i)
a._img_left_name:loadTexture(h)
a._left_city_id=f["id"]
else
a._lb_right_city:setText(f.city_name)
a._img_right_city:loadTexture(i)
a._img_right_name:loadTexture(h)
a._right_city_id=f["id"]
end
c=c+1
end
a._img_left_select:setVisible(false)
a._img_right_select:setVisible(false)
end
function initCdTimer(a)
a:removeCdTimer()
if a._left_cd and a._left_cd>0 then
local b=function()
a._lb_left_cd:setText("")
a:removeCdTimer()
end
local c=function()
a._left_cd=a._left_cd-1
local b=g.timeUtil:getTimeStringBySecond(a._left_cd,true)
local c=string.format("%s:%s",lang("left_time"),b)
a._lb_left_cd:setText(c)
end
local d=g.timeUtil:getTimeStringBySecond(a._left_cd,true)
local e=string.format("%s:%s",lang("left_time"),d)
a._lb_left_cd:setText(e)
a._cd_timer=g.timerManager:addTimer(1,c,b,a._left_cd)
else
a._lb_left_cd:setText("")
end
end
_B(_M,"removeCdTimer",2562)
function cityHandler(a,b)
local c=false
local d=false
if b==1 then
c=true
elseif b==2 then
d=true
end
a._img_left_select:setVisible(c)
a._img_right_select:setVisible(d)
end
function sureHandler(a)
local b=function()
a:call_back()
end
if a._img_left_select:isVisible()then
a._proxy:sendCaptrueCity(a._left_city_id,b)
elseif a._img_right_select:isVisible()then
a._proxy:sendCaptrueCity(a._right_city_id,b)
else
a:close()
end
end
function createEventTab(a)
local b={}
b["Button_confirm"]=function()a:sureHandler()end
b["Image_city1"]=function()a:cityHandler(1)end
b["Image_city2"]=function()a:cityHandler(2)end
return b
end
_B(_M,"createTabSound",1933)
function getName(a)return g.panelNameConst.legionBattleSelectCityPanel end end)
_R("game/modules/legionBattle/map/LegionBattleSignEmptyCell",function(...) module(...,_SU"BaseUI",_PS)
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
TouchSprite=_RU"touchSprite.TouchSprite"
_B(_M,"createInstance",199,"ctor",4589)
function dataReady(a)a:_initLayout()a:setData()end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_searchBuilding")
a:addChild(a._panel)
a.lb_cityName=a._panel:getUIByName("Label_cityName")
a.panel_location=a._panel:getUIByName("Panel_location")
a.img_baoming=a._panel:getUIByName("Image_yibaoming")
a.img_zhanling=a._panel:getUIByName("Image_yizhanling")
a.panel_cityName=a._panel:getUIByName("Panel_cityName")
a.panel_in=a._panel:getUIByName("Panel_in")
a.lb_remind=a._panel:getUIByName("Label_remind")
a.img_red=a._panel:getUIByName("Image_redPoint")
a.img_red:setVisible(false)
a._panel:setTouchEnabled(false)
a.panel_in:setVisible(false)
a.lb_cityName:setVisible(false)
a.img_baoming:setVisible(false)
a.img_zhanling:setVisible(false)
a.lb_remind:setVisible(true)
g.util.addLabelStroke(a.lb_cityName,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_remind,ccc3(0,0,0))
end
function setData(a)
a:setSize(a._panel:getSize())
local b=string.format("gameImage/clanBattleBuilding/%s.png","city_2")
a.touchSprite=TouchSprite:new({creater=function()
return CCSprite:create(b)
end})
a.touchSprite:setPosition(ccp(a.touchSprite:getPositionX()-3,a.touchSprite:getPositionY()-20))
a.touchSprite:setScale(0.8)
a.panel_location:addNode(a.touchSprite)
a.touchSprite:registerTouchEvent(function(b,c,d)
if b==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a.touchSprite:setScale(0.7)
g.util:shader(a.touchSprite,1,true,true)
else
local e=false
if b==3 then
if a._proxy:getBattleState()==LegionConst.STATE_OTHER then
g.alertSuspend:showAlert(lang("legion_map_2"))
else
g.alertSuspend:showAlert(lang("legion_map_3"))
end
e=true
elseif b==4 then
e=true
end
if e then
a.touchSprite:setScale(0.8)
g.util:shader(a.touchSprite,0,true)
end
end
end)
if a._proxy:getBattleState()==LegionConst.STATE_OTHER then
a.lb_remind:setText(lang("legion_map_4"))
else
a.lb_remind:setText(lang("legion_map_5"))
end
end
function dispose(a)
a._proxy=nil
a._panel=nil
super.dispose(a)
end end)
_R("game/modules/legionBattle/map/LegionBattleSignStatusCell",function(...) module(...,_SU"BaseUI",_PS)
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
LegionConst=_RC"LegionConst"
TouchSprite=_RU"touchSprite.TouchSprite"
_B(_M,"createInstance",199,"ctor",4589,"dataReady",129)
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_searchBuilding")
a:addChild(a._panel)
a.lb_cityName=a._panel:getUIByName("Label_cityName")
a.panel_location=a._panel:getUIByName("Panel_location")
a.img_baoming=a._panel:getUIByName("Image_yibaoming")
a.img_zhanling=a._panel:getUIByName("Image_yizhanling")
a.panel_cityName=a._panel:getUIByName("Panel_cityName")
a.panel_in=a._panel:getUIByName("Panel_in")
a.lb_remind=a._panel:getUIByName("Label_remind")
a.lb_myNum=a._panel:getUIByName("Label_wofang")
a.lb_otherNum=a._panel:getUIByName("Label_difang")
a.lb_rewardTime=a._panel:getUIByName("Label_timeLeft")
a.lb_vs=a._panel:getUIByName("Label_vs")
a.lb_word=a._panel:getUIByName("Label_word1")
a.img_red=a._panel:getUIByName("Image_redPoint")
a.img_red:setVisible(false)
a._panel:setTouchEnabled(false)
a.lb_remind:setVisible(false)
a.panel_in:setVisible(false)
a.lb_rewardTime:setVisible(false)
g.util.addLabelStroke(a.lb_word,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_otherNum,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_myNum,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_vs,ccc3(0,0,0))
a.lb_vs:setText("vs")
g.util.addLabelStroke(a.lb_cityName,ccc3(0,0,0))
a.img_cityBg=ImageView:create()
a.panel_cityName:addChild(a.img_cityBg)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,a)
end
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_VSNUM,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_VSNUM,a)
end
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a)
end
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,a._updateStatus,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_VSNUM,a._clearStatus,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,a.updateRewardRed,a)
end
function setData(a,b,c)
a._data=b
a.lb_cityName:setText(b.dbItem.city_name)
a.img_cityBg:loadTexture(string.format("jsonUI/uiSource/clanBattleBuilding/%s.png",b.dbItem.quality))
if c==LegionConst.SIGN_CITY_STATUS_1 then
a.img_zhanling:setVisible(true)
a.img_baoming:setVisible(false)
else
a.img_zhanling:setVisible(false)
a.img_baoming:setVisible(true)
end
a:setSize(a._panel:getSize())
local d=string.format("gameImage/clanBattleBuilding/%s.png",b.dbItem.pic)
a.touchSprite=TouchSprite:new({creater=function()
return CCSprite:create(d)
end})
if b.dbItem.is_big and b.dbItem.is_big==1 then
a.touchSprite:setScale(0.5)
else
a.touchSprite:setScale(0.8)
end
a.panel_location:addNode(a.touchSprite)
a.touchSprite:registerTouchEvent(function(c,d,e)
if c==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
if b.dbItem.is_big and b.dbItem.is_big==1 then
a.touchSprite:setScale(0.4)
else
a.touchSprite:setScale(0.7)
end
g.util:shader(a.touchSprite,1,true,true)
else
local f=false
if c==3 then
a._callBack(b.dbItem.loaction[1],b.dbItem.loaction[2])
f=true
elseif c==4 then
f=true
end
if f then
if b.dbItem.is_big and b.dbItem.is_big==1 then
a.touchSprite:setScale(0.5)
else
a.touchSprite:setScale(0.8)
end
g.util:shader(a.touchSprite,0,true)
end
end
end)
a:_setVsNumStatus()
a:addNoter()
a:removeArmature()
if a._proxy:getBattleState()==LegionConst.STATE_BATTLE then
a:addArmature()
end
a:updateRewardRed()
end
function _setVsNumStatus(a)
if a._proxy:getBattleState()==LegionConst.STATE_BATTLE then
local b=g.mainData.legionData:getGuildID()
local c=a._proxy:getVsNumsInfoByGuideId(a._data.dbItem.id)
if c==nil then
a.panel_in:setVisible(false)
if not tolua.isnull(a._armature)then
a._armature:setVisible(false)
end
return
end
local d=0
for e,f in pairs(c)do
if not(e==b)then
d=f
end
end
if c[b]then
a.panel_in:setVisible(true)
a.lb_myNum:setText(c[b])
a.lb_otherNum:setText(d)
if not tolua.isnull(a._armature)then
a._armature:setVisible(true)
end
else
a.panel_in:setVisible(false)
if not tolua.isnull(a._armature)then
a._armature:setVisible(false)
end
end
else
a.panel_in:setVisible(false)
if not tolua.isnull(a._armature)then
a._armature:setVisible(false)
end
end
end
function _updateStatus(a,b)
local c=b.data
if c then
if c["city_id"]==a._data.dbItem.id then
a:_setVsNumStatus()
end
else
a:_setVsNumStatus()
end
end
function _clearStatus(a)
a.panel_in:setVisible(false)
if not tolua.isnull(a._armature)then
a._armature:setVisible(false)
end
end
function updateRewardRed(a)
local b=a._data.dbItem.id
local c=g.mainData.legionBattleFightData:getCanGetRewardByCity(b)
a.img_red:setVisible(c)
end
_B(_M,"setCallBack",549)
function createArmature(a)
local b=CCArmature:create("juntuanzhandouTX_ditu_jinruzhandou")
local c=b:getAnimation()
c:play("juntuanzhandouTX_ditu_jinruzhandou",-1,-1,1)
return b
end
function addArmature(a)
if a._armature==nil then
a._armature=a:createArmature()
a:addNode(a._armature)
a._armature:setPosition(ccp(70,-50))
end
end
function removeArmature(a)
if not tolua.isnull(a._armature)then
a._armature:removeFromParentAndCleanup(true)
end
a._armature=nil
end
function dispose(a)
a:removeNoter()
a:removeArmature()
a._proxy=nil
a._panel=nil
a._callBack=nil
super.dispose(a)
end end)
_R("game/modules/legionBattle/map/item/LegionBattleCityItem",function(...) module(...,seeall("lib.Class"),_PS)
dbItem=nil
guild_name=nil
fight_force=nil
guild_level=nil
guild_id=nil
defence=nil
guild_icon=nil
_B(_M,"ctor",944)
function setData(a,b)
a.dbItem=b
a.guild_name=" "
a.guild_level=0
a.fight_force=0
a.defence=b.defence_limit
a.guild_id=0
a.guild_icon=0
end
function updateStatus(a,b)
a.guild_name=b["guild_name"]
a.guild_level=tonumber(b["guild_level"])
a.fight_force=tonumber(b["fight_force"])
a.defence=tonumber(b["defence"])
a.guild_id=tonumber(b["guild_id"])
a.guild_icon=tonumber(b["guild_icon"])or 0
end
function updateStatusPush(a,b)
a.guild_id=tonumber(b[1])
a.guild_name=b[2]
a.guild_level=tonumber(b[3])
a.fight_force=tonumber(b[4])
a.defence=tonumber(b[5])
a.guild_icon=tonumber(b[6])
end end)
_R("game/modules/legionBattle/map/item/ManPVPEnemyListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ManPVPProxy=_RM("legionBattle.map.man.ManPVPProxy"):ins()
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroInfo=_RS"hero.HeroInfo"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
MapManData=g.mainData.mapManData
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_clanBattle_enemyList_cell")
a:addChild(a.panel)
a.name=a.panel:getUIByName("Label_name")
a.fc=a.panel:getUIByName("Label_zhanli")
a.stopBtn=a.panel:getUIByName("Button_stop")
a.challengeBtn=a.panel:getUIByName("Button_challenge")
a.heroUI={}
for c=1,5 do
local d={}
d.profile=a.panel:getUIByName("Image_profile"..c)
d.name=a.panel:getUIByName("Label_name"..c)
a.heroUI[c]=d
end
a.stopBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.challengeBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createEventTable(a)
local b={}
b["Button_stop"]=function()a:stopWar()end
b["Button_challenge"]=function()a:attack()end
return b
end
function stopWar(a)
if g.mainData.mapManData:getCanStopNum()<=0 then
if not g.mainData.mapManData:checkStopGold()then
g.alertSuspend:showAlert(lang("legion_map_10"))
return
end
end
g.moduleManager.open(g.panelNameConst.manPVPTrucePanel,{info=a.data})
end
function attack(a)
local b=g.databaseManager.randArmyConfigReader:getRowById(1)
if(ManPVPProxy.CDMap[a.data.key])then
g.alertSuspend:showAlert(lang("legion_map_9"))
return
end
ManPVPProxy:attack(
function(c)
g.battleManager:creatFight(g.fightConst.LEGION_MAN_FIGHT,{ret=c,info=a.data,isShowBarrage=false,isShowBarrageBtn=true,
bgPic={b.pic[math.random(3)]},isJump=ManPVPProxy:checkCanJump(),isFirst=a.data.isFirst})
end,
{a.data.pid,a.data.serverid}
)
end
function createTabSound(a)
local b={}
b["Button_stop"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_challenge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b,c)
local d=MapManData.manInfoMap[b.key]
a.name:setText(b.uname)
a.name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.fc:setText(tonumber(d.fight_force))
local e={}
for f,h in pairs(d.va_formation.allHeros)do
table.insert(e,h)
end
table.sort(e,function(a,b)return a.hid<b.hid end)
for i=1,5 do
local j=a.heroUI[i]
local k=e[i+1]
if k then
j.profile:setVisible(true)
local l=g.databaseManager.heroReader:getRowById(k.htid)
local m=HeroIconInfo:new()
m:init(k)
local n=BaseHeroIcon:new()
n:setHeroInfo(m,80)
j.profile:addChild(n)
n:refreshPlayerTitle()
n:setPosition(ccp(-40,-40))
local o=k.evolve_level>1 and"+"..k.evolve_level or""
j.name:setText(l.name..o)
j.name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,k.htid))))
else
j.profile:setVisible(false)
end
end
end
function clearData(a)
a.data=nil
for b=1,5 do
local c=a.heroUI[b]
if c.heroIcon then
c.heroIcon:removeFromParentAndCleanup(true)
c.heroIcon=nil
end
end
end
_B(_M,"dispose",224) end)
_R("game/modules/legionBattle/map/item/MapManItem",function(...) module(...,seeall("lib.Class"),_PS)
uid=nil
uname=nil
quality=nil
utid=nil
pointsTb=nil
level=nil
speed=nil
function ctor(a,b)super.ctor(a,b)a.speed=10 end
function setData(a,b,c)
local d=g.databaseManager.randArmyPathReader:getRowById(b)
a.index=b
a.pointsTb=d.path
a.servername=c["servername"]
a.pid=c["pid"]
a.serverid=c["serverid"]
a.uname=c["uname"]
a.quality=c["quality"]
a.utid=c["utid"]
a.attack_time=c["attack_time"]
a.level=c["level"]
a.rewardId=c["reward_id"]
a.isFirst=c["first"]>0 and true or false
a.dress_id=c["dress_id"]
a.record=g.databaseManager.heroReader:getRowById(a.utid)
if(a.dress_id)then
local e=(a.record["isProtagonist"]==1)
if(e)then
local f=g.databaseManager.fashionReader:getRowById(a.dress_id)
a.record["motion_id"]=f["model"][a.record.sex]
a.record["head_pic"]=f["head_pic"][a.record.sex]
end
end
end end)
_R("game/modules/legionBattle/map/item/MapManScoreItem",function(...) module(...,seeall("lib.Class"),_PS)
score=nil
reward=nil
isGain=nil
canGain=nil
_B(_M,"ctor",944)
function setData(a,b,c,d,e,f)
a.id=b
a.score=c
a.reward=d
a.isGain=e
a.canGain=false
a:scoreStatus()
a:setScoreBind()
end
function setScoreBind(a)g.mainData.mapManData:bindSetter("score",a.scoreStatus,a)end
function scoreStatus(a)
if not a.canGain then
if g.mainData.mapManData.score>=a.score then
a.canGain=true
end
end
end end)
_R("game/modules/legionBattle/map/man/ManPVPEnemyListPanel",function(...) module(...,_SU"BasePanel",_PS)
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MapManData=g.mainData.mapManData
ManPVPEnemyListItem=_RM"legionBattle.map.item.ManPVPEnemyListItem"
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
a:initPanel()
a:setDataToUI()
a:addNote()
a:setOutSideClose(true,true)
end
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_clanBattle_enemyList")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=a.panel:getUIByName("ListView_show")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLVA:regUI(b,ManPVPEnemyListItem,154,10,1,864,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
local b={}
for c,d in pairs(MapManData.manInfoSimpleMap)do
table.insert(b,d)
end
local e=function(a,b)
return a.index<b.index
end
table.sort(b,e)
a.showLVA:resetData(b)
a.manList=b
end
function removeNote(a)
if hasNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,a)then
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,a)
end
end
function addNote(a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,a.setDataToUI,a)end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.manPVPEnemyListPanel end
function clear(a)
a:removeNote()
if a.showLVA then
a.showLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/legionBattle/map/man/ManPVPPanel",function(...) module(...,_SU"BasePanel",_PS)
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroInfo=_RS"heroOther.HeroInfo"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
SOUND_MALE={315,316,317,336}
SOUND_FEMALE={318,319,320,337}
function ctor(a,b,c)
super.ctor(a,b,c)
a.dataInfo=c.info
a._randArmyConfig=g.databaseManager.randArmyConfigReader:getRowById(1)
a.proxy=ManPVPProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a.armInfo=g.mainData.mapManData.manInfoMap[a.dataInfo.key]
if(a.armInfo)then
a:_initLayout()
else
a.proxy:getArmyInfo(function(b)
a.armInfo=b
g.mainData.mapManData.manInfoMap[a.dataInfo.key]=b
a:_initLayout()
end,{a.dataInfo.pid,a.dataInfo.serverid})
end
a:playSounds()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_man_main")
a:addWidget(a.panel)
a.lb_stopWar=a.panel:getUIByName("Label_stopWar")
a.lb_stopWar:setText(string.format(lang("legion_map_6"),g.mainData.mapManData:getCanStopNum(),g.mainData.mapManData:getStopMaxNum()))
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_name:setText("")
a.Label_lv=a.panel:getUIByName("Label_lv")
a.Label_lv:setText(a.armInfo.level)
a.panel_fighting=a.panel:getUIByName("Panel_fighting")
a.Label_sever=a.panel:getUIByName("Label_sever")
a.Label_sever:setText(a.dataInfo.servername)
a._nameTxt=a:createTipText(a.dataInfo.uname,a.dataInfo.quality,a.armInfo.vip)
a.Label_name:addChild(a._nameTxt)
a.fc_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.fc_text:setText(tonumber(a.armInfo.fight_force))
a.panel_fighting:addChild(a.fc_text)
local b={}
local c=a.armInfo.va_formation.allHeros
for d,e in pairs(a.armInfo.va_formation.allHeros)do
local f=HeroInfo:new()
f:init(e)
if not f.isProtagonist then
table.insert(b,f)
end
end
for h=1,5 do
local i=a.panel:getUIByName("Image_hero"..h)
local j=a.panel:getUIByName("Label_heroName"..h)
if(b[h])then
local k=BaseHeroIcon:new()
k:setHeroInfo(b[h],100)
i:addChild(k)
k:refreshPlayerTitle()
local l=g.databaseManager.heroReader:getRowById(b[h].htid)
local m=b[h].evolve_level>1 and"+"..b[h].evolve_level or""
j:setText(l.name..m)
j:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,b[h].htid))))
else
i:setVisible(false)
j:setVisible(false)
end
end
a.lb_reward=a.panel:getUIByName("Label_reward1")
a.lb_reward1=a.panel:getUIByName("Label_reward1_2")
a.lb_reward2=a.panel:getUIByName("Label_renown")
a.img_reward=a.panel:getUIByName("Image_rewardIcon1")
a.img_reward1=a.panel:getUIByName("Image_rewardIcon2")
a.img_reward2=a.panel:getUIByName("Image_renown")
a.img_reward:loadTexture("jsonUI/publicSource/word/public_word_jifen.png")
a.lb_reward:setText(a._randArmyConfig.win_point)
a.lb_reward2:setVisible(false)
a.img_reward2:setVisible(false)
for n,o in ipairs(a.proxy:getReward(a.dataInfo.rewardId))do
a["lb_reward"..n]:setVisible(true)
a["img_reward"..n]:setVisible(true)
a["lb_reward"..n]:setText(g.priceIconFactory:getIconNumByType(o[1],o[3]))
if o[1]==g.priceTypeConst.ITEM then
local p=g.priceIconFactory:createIconByTable(o,g.priceTypeConst.TYPE_6)
a["img_reward"..n]:setVisible(false)
a["img_reward"..n]:getParent():addChild(p)
p:setAnchorPoint(0.5,0.5)
p:setPosition(ccp(a["img_reward"..n]:getPositionX(),a["img_reward"..n]:getPositionY()))
else
a["img_reward"..n]:loadTexture(g.priceIconFactory:getPriceIconPath(o[1]))
end
end
a.lb_timer=a.panel:getUIByName("Label_5")
if(a.proxy.CDMap[a.dataInfo.key])then
local q=a.proxy.CDMap[a.dataInfo.key]
local r=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
a.lb_timer:setText(lang("legion_map_7")..q..lang("legion_map_8"))
if(q<=0)then
a.lb_timer:stopAllActions()
a.lb_timer:setVisible(false)
return
end
q=q-1
end),CCDelayTime:create(1)))
a.lb_timer:runAction(r)
else
a.lb_timer:setVisible(false)
end
local s={}
s.type=g.modelConst.MT_NORMALEFFECT
s.motion_id=a.dataInfo.record.motion_id
s.path="hero/"
local t=g.actionDisplayManager:getActionSprite(s)
t:playArmature(g.fightConst.STAND_)
t:dispose()
a.panel:addNode(t)
t:setPosition(ccp(350,420))
t:setScale(0.9)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function playSounds(a)
if a.dataInfo.record.sex==1 then
a.soundId=AudioEngine.playEffectByID(SOUND_MALE[math.random(4)])
elseif a.dataInfo.record.sex==2 then
a.soundId=AudioEngine.playEffectByID(SOUND_FEMALE[math.random(4)])
end
end
_B(_M,"removeHeroSound",2585)
function createTipText(a,b,c,d)
local e=g.richTextConst
local f={}
local h={}
h.text=b
h.color=ccc3(g.qualityColourConst.getColourByQualityId(c))
table.insert(f,h)
local i={["type"]=2,["fontSize"]=22,["color"]=ccc3(0xff,0xc8,0x5c),["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local j=g.richTextUtil:createRichTextFromTable(f,nil,i)
j:setAnchorPoint(ccp(0,0.5))
return j
end
function createTabEvent(a)
local b={}
b["Button_challenge"]=function()a:battle()end
b["Button_truce"]=function()a:stopWar()end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,4)end
b["Button_formation"]=function()g.moduleManager.open(g.panelNameConst.formationPanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_challenge"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_truce"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function battle(a)
if(a.proxy.CDMap[a.dataInfo.key])then
g.alertSuspend:showAlert(lang("legion_map_9"))
return
end
a.proxy:attack(function(b)
g.battleManager:creatFight(g.fightConst.LEGION_MAN_FIGHT,{ret=b,info=a.dataInfo,isShowBarrage=false,isShowBarrageBtn=true,
bgPic={a._randArmyConfig.pic[math.random(3)]},isJump=a.proxy:checkCanJump(),isFirst=a.dataInfo.isFirst})
a:close()
end,{a.dataInfo.pid,a.dataInfo.serverid})
end
function stopWar(a)
if g.mainData.mapManData:getCanStopNum()<=0 then
if not g.mainData.mapManData:checkStopGold()then
g.alertSuspend:showAlert(lang("legion_map_10"))
return
end
end
g.moduleManager.open(g.panelNameConst.manPVPTrucePanel,{info=a.dataInfo})
end
function dispose(a)
a:removeHeroSound()
a._randArmyConfig=nil
a.proxy=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.manPVPPanel end end)
_R("game/modules/legionBattle/map/man/ManPVPProxy",function(...) module(...,_SC"BaseProxy",_PS)cdtime=g.databaseManager.randArmyConfigReader:getRowById(1).battle_cd DTO=_RS"ListViewUnfixedHeightDto"_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._randArmyConfig=g.databaseManager.randArmyConfigReader:getRowById(1)a._total_reward={}a._total_point=0 a.sweep_man_keys={}end
function getArmyInfo(a,b,c)g.network:sendMsg("guildarmy.getArmyInfo",function(a,c)b(a,c)end,c)end
function attack(a,b,c)g.network:sendMsg("guildarmy.attack",function(a,c)b(a,c)end,c)end
function attackResult(a,b,c)g.network:sendMsg("guildarmy.pass",function(a,c)b(a,c)end,c)end
function stopWar(a,b,c)g.network:sendMsg("guildarmy.stopWar",function(a,c)b(a,c)end,c)end
function receiveScoreReward(a,b,c)g.network:sendMsg("guildarmy.receiveScoreReward",function(a,c)b(a,c)end,c)end
function getEnemyList(a,b)g.network:sendMsg("guildarmy.getArmyList",function(c,d)a:onGetEnemyList(c,b)end,{})end
function onGetEnemyList(a,b,c)if type(b)~="table"then return end local d=g.mainData.mapManData.manInfoMap for e,f in pairs(b)do if not d[e]then d[e]=f end end if c then c()end end
function quickReceiveScoreReward(a)local b={}for c,d in pairs(g.mainData.mapManData.scoreMap)do if d.canGain and not d.isGain then table.insert(b,c)end end if#b==0 then g.alertSuspend:showAlert(lang"translate_1559")else g.network:sendMsg("guildarmy.receiveScoreReward",function(c,d)a:onQuickReceiveScoreReward(c,b)end,{b})end end
function onQuickReceiveScoreReward(a,b,c)local d=g.mainData.mapManData.scoreMap local e={}for f,h in ipairs(c)do local i=d[h]g.rewardManager:addRewardsByFixTb({i.reward},false)e[f]=i.reward i.isGain=true end e=g.util:mergeRewards(e)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)g.mainData.mapManData:checkRedPoint()sendNotification(g.noteConst.NOTE_LEGION_SOCRE)end
function updataCDTimer(a)if not a.CDMap then a.CDMap={}for b,c in pairs(g.mainData.mapManData.manInfoSimpleMap)do if c.attack_time>0 then local d=g.timeManager:getServerTime()-c.attack_time d=cdtime-d if d>0 then a:insertCDTimer(b,d)end end end end end
function insertCDTimer(a,b,c)a.CDMap[b]=c a.timeOverId=a.timeOverId or g.timerManager:addTimer(1,function()for b,c in pairs(a.CDMap)do c=c-1 if c<=0 then a.CDMap[b]=nil else a.CDMap[b]=c end end if not next(a.CDMap)then g.timerManager:removeTimer(a.timeOverId)a.timeOverId=nil end end,nil,0)end
function essentialData(a)return{g.mainData.mapManData}end
function getReward(a,b)return g.databaseManager.randArmyRewardReader:getRowById(b).reward end
function addRewards(a,b)g.rewardManager:addRewardsByFixTb(a:getReward(b),false)end
function addPoint(a)local b=g.databaseManager.randArmyConfigReader:getRowById(1).win_point g.mainData.mapManData:addScore(b)g.alertSuspend:showAlert(string.format(lang"legion_map_11",b))AudioEngine.playEffectByID(428)end
function getScoreData(a)local b={}for c,d in ipairs(g.mainData.mapManData.scoreMap)do b[c]=d end a:sortScoreData(b)return b end
function sortScoreData(a,b)table.sort(b,function(a,b)if a.isGain~=b.isGain then if a.isGain then return false else return true end end if a.canGain~=b.canGain then if a.canGain then return true else return false end end return a.id<b.id end)end
function getScoreCurrentAndMax(a)return a:getScoreCurrent(),#g.mainData.mapManData.scoreMap end
function getScoreCurrent(a)local b=0 for c,d in ipairs(g.mainData.mapManData.scoreMap)do if d.isGain then b=b+1 end end return b end
function clearManMapByKey(a,b)local c=g.mainData.mapManData.manInfoSimpleMap[b].index table.insert(g.mainData.mapManData.canUseIndexTb,c)g.mainData.mapManData.manInfoSimpleMap[b]=nil g.mainData.mapManData.manInfoMap[b]=nil end
_B(_M,"checkCanJump",8)
function getManInfoSimpleArray(a)local b={}for c,d in pairs(g.mainData.mapManData.manInfoSimpleMap)do if not(a.CDMap and a.CDMap[d.key])then table.insert(b,d)end end return b end
_B(_M,"breakSweepCb",105)
function sweep(a,b,c)a._breakSweepCb=false g.network:sendMsg(a:sweepMethodName(),function(d,e)a:onSweep(d,e,b,c)end,{b.pid,b.serverid},true)end
function onSweep(a,b,c,d,e)if b then local f=g.databaseManager.randArmyConfigReader:getRowById(1).win_point local h=g.databaseManager.randArmyRewardReader:getRowById(d.rewardId).reward local i if b.battle_result==1 then table.insert(a.sweep_man_keys,d.key)a:clearManMapByKey(d.key)g.mainData.mapManData:addScore(f)g.rewardManager:addRewardsByFixTb(h,false)i={point=f,res_reward=h}for j,k in ipairs(h)do table.insert(a._total_reward,k)end a._total_point=a._total_point+f else local l=g.databaseManager.randArmyConfigReader:getRowById(1).battle_cd a:insertCDTimer(d.key,l)end if not a._breakSweepCb and e~=nil then e(a:getRewardData(i,b,d))end end end
function sweepMethodName(a)return g.netConst.CS_MAP_MAN_SWEEP end
function getTotalReward(a)local b=g.util:mergeRewards(a._total_reward)return{res_reward=b,point=a._total_point}end
function clearTotalReward(a)a._total_reward={}a._total_point=0 a.sweep_man_keys={}end
function getRewardData(a,b,c,d)local e=DTO:new()e:setData{type=1,reward=b,ret=c,manInfo=d}e:setCellHeight(180)return e end
function sendQuickSweep(a,b)local c=#a:getManInfoSimpleArray()if c<=0 then g.alertSuspend:showAlert(lang"ui_525")return end g.network:sendMsg(g.netConst.CS_MAP_MAN_QUICK_SWEEP,function(c,d)a:onQuickSweep(c,b)end,{},true)return true end
function onQuickSweep(a,b,c)if type(b)~="table"then return end local d=g.databaseManager.randArmyConfigReader:getRowById(1).win_point local e=g.databaseManager.randArmyConfigReader:getRowById(1).battle_cd local f=g.mainData.mapManData.manInfoSimpleMap local h={}local i={}for j,k in pairs(b)do for l,m in pairs(k)do local n=j.."&"..l local o=f[n]if o then local p=g.databaseManager.randArmyRewardReader:getRowById(o.rewardId).reward if m.battle_result==1 then table.insert(a.sweep_man_keys,o.key)a:clearManMapByKey(o.key)g.mainData.mapManData:addScore(d)g.rewardManager:addRewardsByFixTb(p,false)for q,r in ipairs(p)do table.insert(i,r)end h.point=(h.point or 0)+d h.win=(h.win or 0)+1 else h.lose=(h.lose or 0)+1 a:insertCDTimer(o.key,e)end end end end h.rewards=g.util:mergeRewards(i)if c then c(h)end end
function sendQuickSweep2(a,b)local c={}local d,e,f=0,0,0 local h h=function(i)if not i then local j={}j.rewards=g.util:mergeRewards(c)j.point=d j.win=e j.lose=f b(j)return end for k,l in ipairs(i.rewards)do table.insert(c,l)end d=d+(i.point or 0)e=e+(i.win or 0)f=f+(i.lose or 0)local m=#a:getManInfoSimpleArray()if m>0 then a:sendQuickSweepMsg(h)else if b then local n={}n.rewards=g.util:mergeRewards(c)n.point=d n.win=e n.lose=f b(n)end end end a:sendQuickSweepMsg(h)end
function sendQuickSweepMsg(a,b)local c=#a:getManInfoSimpleArray()if c>0 then g.network:sendMsg(g.netConst.CS_MAP_MAN_QUICK_SWEEP,function(c,d)a:onQuickSweep2(c,b)end,{},true)end end
_B(_M,"onQuickSweep2",8185)
function spliteData(a,b,c)local d={}for e=1,c do if#b>0 then local f=table.remove(b,#b)table.insert(d,{f.pid,f.serverid})end end return d end
function sendQuickSweepGroup(a,b)local c=(a._randArmyConfig and a._randArmyConfig.sweep_open_lv)or 70 if tonumber(g.mainData.userdata.level or 0)<c then local d=a:getManInfoSimpleArray()if not d or#d==0 then if b then b{rewards={},point=0,win=0,lose=0}end return end a:clearTotalReward()local e,f=0,0 local h=1 local function i()if h>#d then local c=a:getTotalReward()if b then b{rewards=c.res_reward or{},point=c.point or 0,win=e,lose=f}end return end local g=d[h]h=h+1 a:sweep(g,function(a)local b=a and a.getData and a:getData()if b and b.ret and b.ret.battle_result==1 then e=e+1 else f=f+1 end i()end)end i()return end local j={}local k,l,m=0,0,0 local n=a:getManInfoSimpleArray()local o=a._randArmyConfig.sweep_man_limit local p p=function(c)if not c then local d={}d.rewards=g.util:mergeRewards(j)d.point=k d.win=l d.lose=m b(d)return end for e,f in ipairs(c.rewards)do table.insert(j,f)end k=k+(c.point or 0)l=l+(c.win or 0)m=m+(c.lose or 0)if#n>0 then local h=a:spliteData(n,o)a:sendQuickSweepGroupMsg(h,p)else if b then local i={}i.rewards=g.util:mergeRewards(j)i.point=k i.win=l i.lose=m b(i)end end end if#n>0 then local q=a:spliteData(n,o)a:sendQuickSweepGroupMsg(q,p)end end
function sendQuickSweepGroupMsg(a,b,c)g.network:sendMsg("guildarmy.sweepGroups",function(b,d)a:onQuickSweepGroup(b,c)end,{b},true)end
_B(_M,"onQuickSweepGroup",8185)
function getQuickSweepGroup(a)local b=a:getManInfoSimpleArray()local c=a._randArmyConfig.sweep_man_limit if#b>0 then local d=a:spliteData_ZhenZ(b,c)return d end end
function spliteData_ZhenZ(a,b,c)local d={}while#b>0 do local e={}for f=1,c do if#b>0 then local g=table.remove(b,#b)table.insert(e,{g.pid,g.serverid})end end table.insert(d,e)end return d end end)
_R("game/modules/legionBattle/map/man/ManPVPTrucePanel",function(...) module(...,_SU"BasePanel",_PS)
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
CopyAccountDto=_RS"copy.CopyAccountDto"
function ctor(a,b,c)
super.ctor(a,b,c)
a._info=c.info
a._randArmyConfig=g.databaseManager.randArmyConfigReader:getRowById(1)
a.proxy=ManPVPProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)a:_initLayout()a:_setData()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_man_hint")
a:addWidget(a.panel)
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des1=a.panel:getUIByName("Label_des1")
a.lb_des2=a.panel:getUIByName("Label_des2")
a.lb_des3=a.panel:getUIByName("Label_des3")
a.lb_des4=a.panel:getUIByName("Label_des4")
a.img_copper=a.panel:getUIByName("Image_copper")
a.img_copper2=a.panel:getUIByName("Image_copper2")
a.lb_consume=a.panel:getUIByName("Label_consume")
a.lb_consume2=a.panel:getUIByName("Label_consume2")
a.lb_playerName=a.panel:getUIByName("Label_playerName")
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _setData(a)
local b,c
if g.mainData.mapManData:getCanStopNum()<=0 then
b=g.priceTypeConst.GOLD
c=g.mainData.mapManData:getStopGoldMoney()
else
local d=a._randArmyConfig.stop_cost
b=d[1][1]
c=d[1][3]
end
a.lb_playerName:setText(a._info.uname)
a.lb_playerName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._info.quality)))
a.img_copper:loadTexture(g.priceIconFactory:getPriceIconPath(b))
a.lb_consume:setText(c)
a.img_copper2:loadTexture(g.priceIconFactory:getPriceIconPath(b))
a.lb_consume2:setText(c)
end
function createTabEvent(a)
local b={}
b["Button_cancel"]=function()a:close()end
b["Button_stopBattle"]=function()a:stopWar()end
return b
end
function createTabSound(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_stopBattle"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function stopWar(a)
if g.mainData.mapManData:getCanStopNum()<=0 then
if g.mainData.mapManData:checkStopGold()then
a:stopWarTip(g.priceTypeConst.GOLD,g.mainData.mapManData:getStopGoldMoney())
else
g.alertSuspend:showAlert(lang("legion_map_10"))
end
else
local b=a._randArmyConfig.stop_cost
a:stopWarTip(b[1][1],b[1][3])
end
end
function stopWarTip(a,b,c)
if g.spendManager:checkIsEnoughByInfo(b,c,true)then
a.proxy:stopWar(function(d)
local e=d
local f=e.formation_date
e.formation_date=nil
g.mainData.mapManData:addStopNum()
g.spendManager:spendByInfo(b,c)
a.proxy:clearManMapByKey(a._info.key)
local h=g.mainData.mapManData:addNewMan(a._info.index,e)
g.mainData.mapManData:addBigData(e,f)
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,{old_key=a._info.key,newMan=h})
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_STOP_NUM)
a:close()
g.moduleManager.close(g.panelNameConst.manPVPPanel)
end,{a._info.pid,a._info.serverid})
end
end
function dispose(a)
a._info=nil
a._randArmyConfig=nil
a.panel=nil
a.proxy=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.manPVPTrucePanel end end)
_R("game/modules/legionBattle/map/man/score/ManPVPScoreCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
function ctor(a)
super.ctor(a)
a.proxy=ManPVPProxy:ins()
a.panel=g.baseJsonUI:new("UI_man_integralCell")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_explain=a.panel:getUIByName("Label_explain")
a.lb_name=a.panel:getUIByName("Label_name")
a.bt_get=a.panel:getUIByName("Button_get")
a.img_isGain=a.panel:getUIByName("Image_gotten")
a.img_isGain:setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(g.priceIconFactory:getNameByTable(b.reward))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(b.reward[1],b.reward[2]))))
a.lb_explain:setText(string.format(lang("legion_map_12"),b.score))
a:addItemIcon(b.reward)
if b.canGain then
if b.isGain then
a.img_isGain:setVisible(true)
a.bt_get:setVisible(false)
else
a.img_isGain:setVisible(false)
a.bt_get:setVisible(true)
g.util:shader(a.bt_get,0)
a.bt_get:setTouchEnabled(true)
end
else
a.img_isGain:setVisible(false)
a.bt_get:setVisible(true)
g.util:shader(a.bt_get,1)
a.bt_get:setTouchEnabled(false)
end
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.itemIcon:setPosition(ccp(17,17))
a:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
_B(_M,"createEvent",2624,"createTabSound",1945)
function getReward(a)
a.proxy:receiveScoreReward(function(b,c)
if b=="ok"then
g.rewardManager:addRewardsByFixTb({a._data.reward},false)
g.rewardListInfoManager:showInfo({a._data.reward})
g.mainData.mapManData.scoreMap[a._data.id].isGain=true
g.mainData.mapManData:checkRedPoint()
sendNotification(g.noteConst.NOTE_LEGION_SOCRE)
end
end,{{a._data.id}})
end
_B(_M,"setSelected",2,"cancelSelected",2,"dispose",954) end)
_R("game/modules/legionBattle/map/man/score/ManPVPScorePanel",function(...) module(...,_SU"BasePanel",_PS)
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ManPVPScoreCell=_RM"legionBattle.map.man.score.ManPVPScoreCell"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
_B(_M,"ctor",4664)
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_LEGION_SOCRE,a)then
removeNotification(g.noteConst.NOTE_LEGION_SOCRE,a)
end
end
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_SOCRE,a._setData,a)end
function dataReady(a)
a:_initLayout()
a:_initListView()
a:_setData()
a:addNoter()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_man_integral")
a:addWidget(a.panel)
a.lb_des=a.panel:getUIByName("Label_des")
a.lb_progress=a.panel:getUIByName("Label_progress")
a.img_progressBg=a.panel:getUIByName("Image_rewardProgressBg")
a.listview=a.panel:getUIByName("ListView_reward")
a.lb_scoreDes=a.panel:getUIByName("Label_integralDes")
a.lb_score=a.panel:getUIByName("Label_integral")
a.lb_des2=a.panel:getUIByName("Label_des2")
a.oneBtnReceive=a.panel:getUIByName("Button_oneButtonReceive")
a.bar=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_reward"))
a.oneBtnReceive:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
end
function createTabEvent(a)
local b={}
b["Button_oneButtonReceive"]=
function()
a.proxy:quickReceiveScoreReward()
end
return b
end
function createTabSound(a)
local b={}
b["Button_oneButtonReceive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ManPVPScoreCell,134,5,1,760,8)
end
function _setData(a)
local b,c=a.proxy:getScoreCurrentAndMax()
a.lb_progress:setText(string.format("%s/%s",b,c))
a.lb_score:setText(g.mainData.mapManData.score)
local d=b/c
if d>1 then
a.bar:setPercent(100)
else
a.bar:setPercent(d*100)
end
local e={}
for f,h in pairs(g.mainData.mapManData.scoreMap)do
if h.canGain and not h.isGain then
table.insert(e,f)
break
end
end
if#e==0 then
g.util:shader(a.oneBtnReceive,1,true)
a.oneBtnReceive:setTouchEnabled(false)
else
g.util:shader(a.oneBtnReceive,0,true)
a.oneBtnReceive:setTouchEnabled(true)
end
a._listViewAdapter:resetData(a.proxy:getScoreData())
end
function dispose(a)
a._listViewAdapter:dispose()
a:removeNoter()
a.proxy=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.manPVPScorePanel end end)
_R("game/modules/legionBattle/map/man/sweep/ManQuickSweepPanel",function(...) module(...,_SU"BasePanel",_PS)
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
UIEffectUtil=_RU"UIEffectUtil"
chapter=nil
function dispose(a)
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_SWEEP_MAN)
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a:initLayout()
a._proxy=ManPVPProxy:ins()
a._proxy:sendQuickSweepGroup(function(b)
a:dataReady(b)
end)
end
function dataReady(a,b)a:updateLayout(b)end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_enemySaoDang")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_win=a._panel:getUIByName("Label_win")
a._lb_lose=a._panel:getUIByName("Label_lose")
a._lb_copper=a._panel:getUIByName("Label_copper")
a._lb_gold=a._panel:getUIByName("Label_goldNum")
a._lb_fame=a._panel:getUIByName("Label_arenaToken")
a._lb_point=a._panel:getUIByName("Label_jiangXingShi")
g.util.addLabelStroke(a._lb_win)
g.util.addLabelStroke(a._lb_lose)
g.util.addLabelStroke(a._lb_copper)
g.util.addLabelStroke(a._lb_gold)
g.util.addLabelStroke(a._lb_fame)
g.util.addLabelStroke(a._lb_point)
a._btn_sure=a._panel:getUIByName("Button_confirm")
a._btn_sure:enableTitleStroke(ccc3(0,0,0),1,true)
a:setBlackBg()
a._arrow_armature=UIEffectUtil:playArmature("fubenjian",nil,ccp(g.config.design_w*0.5,320),0,a._panel)
a._lb_sweeping=a._panel:getUIByName("Label_sweeping")
a._lb_sweeping:setVisible(true)
a._panel_result=a._panel:getUIByName("Panel_result")
a._panel_result:setVisible(false)
end
function updateLayout(a,b)
a._lb_sweeping:setVisible(false)
a._panel_result:setVisible(true)
a._reward=b or{}
a._lb_fame:setText("0")
a._lb_copper:setText("0")
a._lb_gold:setText("0")
a._lb_win:setText("0")
a._lb_lose:setText("0")
local c=a._reward["rewards"]or{}
for d,e in ipairs(c)do
if e[1]==g.priceTypeConst.FAME then
a._lb_fame:setText(e[3])
elseif e[1]==g.priceTypeConst.COPPER_LEVEL then
a._lb_copper:setText(g.priceIconFactory:getIconNumByType(e[1],e[3]))
elseif e[1]==g.priceTypeConst.GOLD then
a._lb_gold:setText(g.priceIconFactory:getIconNumByType(e[1],e[3]))
end
end
a._lb_point:setText(a._reward.point or 0)
a._lb_win:setText(a._reward.win or 0)
a._lb_lose:setText(a._reward.lose or 0)
if a._arrow_armature then
a._arrow_armature:removeFromParentAndCleanup(true)
a._arrow_armature=nil
end
end
_B(_M,"createTabEvent",2752,"createTabSound",1933)
function getName(a)return g.panelNameConst.manQuickSweepPanel end end)
_R("game/modules/legionBattle/map/man/sweep/ManSweepCell1",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new"UI_clanBattle_saoDangCell"a:addChild(a._item)a.lb_times=a._item:getUIByName"Label_order"a.lb_name=a._item:getUIByName"Label_name"a.lb_force=a._item:getUIByName"Label_zhanli"a.lb_copper=a._item:getUIByName"Label_copper"a.lb_note_copper=a._item:getUIByName"Label_lCopper"a.img_copper=a._item:getUIByName"Image_copper"a.lb_prestige=a._item:getUIByName"Label_arenaToken"a.lb_score=a._item:getUIByName"Label_jiangXingShi"a.img_status=a._item:getUIByName"Image_fail"a:setSize(a._item:getSize())a._item:setVisible(false)end
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a.lb_times:setText(string.format(lang"shen_63",c))local d=b._data.reward local e=b._data.ret local f=b._data.manInfo a.lb_name:setText(f.uname)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.quality)))a.lb_force:setText(e.fightForce[2])if e.battle_result==1 then for h,i in ipairs(d.res_reward)do if i[1]==g.priceTypeConst.FAME then a.lb_prestige:setText(string.format("%i",i[3]))elseif i[1]==g.priceTypeConst.COPPER_LEVEL or i[1]==g.priceTypeConst.GOLD then a.lb_note_copper:setText(string.format(lang"translate_1211",g.priceIconFactory:getPriceNameByTypeAndID(i[1],i[2])))a.lb_copper:setText(string.format("%i",g.priceIconFactory:getIconNumByType(i[1],i[3])))a.img_copper:loadTexture(g.priceIconFactory:getPriceIconPath(i[1]))end end a.img_status:setVisible(false)a.lb_score:setText(d.point)else a.lb_copper:setText(0)a.lb_prestige:setText(0)a.lb_score:setText(0)a.img_status:setVisible(true)local j=g.databaseManager.randArmyRewardReader:getRowById(f.rewardId).reward for k,l in ipairs(j)do if l[1]==g.priceTypeConst.COPPER_LEVEL or l[1]==g.priceTypeConst.GOLD then a.lb_note_copper:setText(string.format(lang"translate_1211",g.priceIconFactory:getPriceNameByTypeAndID(l[1],l[2])))a.img_copper:loadTexture(g.priceIconFactory:getPriceIconPath(l[1]))end end end if a._item then a._item:stopAllActions()a._item:setVisible(true)end if a._isShowMotion then a._isShowMotion=false a:rewardAction()end end
_B(_M,"showMotion",558,"rewardAction",3585,"dispose",957,"clearData",2337) end)
_R("game/modules/legionBattle/map/man/sweep/ManSweepCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new"UI_clanBattle_saoDangTotal"a:addChild(a._item)a.lb_copper=a._item:getUIByName"Label_copper"a.lb_note_copper=a._item:getUIByName"Label_lCopper"a.lb_gold=a._item:getUIByName"Label_goldNum"a.lb_prestige=a._item:getUIByName"Label_arenaToken"a.lb_score=a._item:getUIByName"Label_jiangXingShi"a.lb_note_copper:setText(lang"translate_1212")a:setSize(a._item:getSize())a._item:setVisible(false)end
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a.lb_prestige:setText(string.format("%i",0))a.lb_copper:setText(string.format("%i",0))a.lb_gold:setText(string.format("%i",0))local d=b._data.reward for e,f in ipairs(d.res_reward)do if f[1]==g.priceTypeConst.FAME then a.lb_prestige:setText(string.format("%i",f[3]))elseif f[1]==g.priceTypeConst.COPPER_LEVEL then a.lb_copper:setText(string.format("%i",g.priceIconFactory:getIconNumByType(f[1],f[3])))elseif f[1]==g.priceTypeConst.GOLD then a.lb_gold:setText(string.format("%i",g.priceIconFactory:getIconNumByType(f[1],f[3])))end end a.lb_score:setText(string.format("%i",d.point))if a._item then a._item:stopAllActions()a._item:setVisible(true)end if a._isShowMotion then a._isShowMotion=false a:rewardAction()end end
_B(_M,"showMotion",558,"rewardAction",3585,"dispose",957,"clearData",2337) end)
_R("game/modules/legionBattle/map/man/sweep/ManSweepPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewUnfixedHeightAdapter=_RU"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"
DTO=_RS"ListViewUnfixedHeightDto"
ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"
_B(_M,"ctor",4664)
function dataReady(a)
a._needAddNum=#a.proxy:getManInfoSimpleArray()
a._manArray=a.proxy:getManInfoSimpleArray()
a.proxy:clearTotalReward()
a:_initLayout()
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_enemySaoDang")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._completeBtn=a._panel:getUIByName("Button_confirm")
a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a._completeBtn:setVisible(false)
a:_initListView()
a:setBlackBg()
a:_startSweepingLblAction()
a:_recircleTimer()
end
_B(_M,"createTabEvent",2613,"createTabSound",1933)
function _initListView(a)
a._listViewUnfixedHeightAdapter=ListViewUnfixedHeightAdapter:new()
a._listViewUnfixedHeightAdapter:regUI(a._panel:getUIByName("ListView_main"),nil,5,1)
a._listViewUnfixedHeightAdapter:regCellCreater(a.cellCreater,a)
a._dataLen=0
end
function _startSweepingLblAction(a)
a._completeBtn:setOpacity(0)
local b=CCArray:create()
b:addObject(CCFadeIn:create(0.5))
a._completeBtn:runAction(CCSequence:create(b))
a._completeBtn:setVisible(true)
a._completeBtn:setTitleText(lang("translate_258"))
end
function _recircleTimer(a)
a:_clearTimer()
if a._needAddNum>0 then
a._timerId=g.timerManager:addTimer(0.5,nil,a._reSweep,1,nil,a)
else
a:_sweepEnd()
end
end
function _sweepEnd(a)
g.alertSuspend:showAlert(lang("ui_525"))
a._completeBtn:setOpacity(0)
local b=CCArray:create()
b:addObject(CCFadeIn:create(0.5))
a._completeBtn:runAction(CCSequence:create(b))
a._completeBtn:setVisible(true)
a._completeBtn:setTitleText(lang("ui_525"))
end
_B(_M,"_clearTimer",3074)
function _reSweep(a)
a:_clearTimer()
local function b(b)
a:_addData(b)
a._needAddNum=a._needAddNum-1
if a._needAddNum==0 then
a:showTotalReward(a.proxy:getTotalReward())
else
a:_recircleTimer()
end
end
local c=a._manArray[a._needAddNum]
a.proxy:sweep(c,b)
end
function showTotalReward(a,b)
local c=DTO:new()
c:setData({type=2,reward=b})
c:setCellHeight(235)
a:_addData(c)
a:_recircleTimer()
end
_B(_M,"_addData",4396,"checkCellMotion",1527)
function cellCreater(a,b,c)
local d=c._data.type
local e=a._listViewUnfixedHeightAdapter:getCellByCellTypeFromPool(string.format("ManSweepCell%s",d))
if e~=nil then
a:checkCellMotion(b,e)
return e
end
e=require(string.format("game.modules.legionBattle.map.man.sweep.ManSweepCell%s",d)):new()
e:setCellType(string.format("ManSweepCell%s",d))
a:checkCellMotion(b,e)
return e
end
function dispose(a)
a.proxy:breakSweepCb()
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_SWEEP_MAN)
a._needAddNum=nil
a._manArray=nil
a.proxy=nil
a:_clearTimer()
if a._listViewUnfixedHeightAdapter then a._listViewUnfixedHeightAdapter:dispose()end
a._listViewUnfixedHeightAdapter=nil
a._panel=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.manSweepPanel end end)
