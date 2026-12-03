local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/fiend/FiendChallengeItem",function(...) module(...,_SU"BaseUI",_PS)
FiendProxy=_RM"fiend.FiendProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,...)
super.ctor(a,b)
a.proxy=FiendProxy:ins()
a:initLayout()
a:run()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_challenge")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_copy=a.panel:getUIByName("Panel_copy")
a.panel_challenge=a.panel:getUIByName("Panel_challenge")
a.panel_bossDie=a.panel:getUIByName("Panel_bossDie")
a.panel_copy:setVisible(false)
a.panel_challenge:setVisible(false)
a.panel_bossDie:setVisible(false)
a.label_num=a.panel:getUIByName("Label_num")
a.progressBar_num=a.panel:getUIByName("ProgressBar_num")
a.label_schedule=a.panel:getUIByName("Label_schedule")
a.label_des1=a.panel:getUIByName("Label_des1")
a.button_challenge1=a.panel:getUIByName("Button_challenge1")
a.button_challenge2=a.panel:getUIByName("Button_challenge2")
a.Label_directions1=a.panel:getUIByName("Label_directions1")
a.Label_directions2=a.panel:getUIByName("Label_directions2")
a.Label_directions3=a.panel:getUIByName("Label_directions3")
a.label_times=a.panel:getUIByName("Label_times")
a.label_countdown=a.panel:getUIByName("Label_countdown")
a.Label_des3=a.panel:getUIByName("Label_des3")
a.Label_rewardDes=a.panel:getUIByName("Label_rewardDes")
a.Label_CD=a.panel:getUIByName("Label_CD")
a.Label_CD:setText(lang("translate_259"))
g.util.addLabelStroke(a.Label_CD,ccc3(0,0,0))
g.util.addLabelStroke(a.label_des1,ccc3(0,0,0))
g.util.addLabelStroke(a.label_schedule,ccc3(0,0,0))
g.util.addLabelStroke(a.label_num,ccc3(0,0,0))
g.util.addLabelStroke(a.label_times,ccc3(0,0,0))
g.util.addLabelStroke(a.label_countdown,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_directions1,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_directions2,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_directions3,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_des3,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_rewardDes,ccc3(0,0,0))
end
function run(a)
if a.proxy:checkBossIsOpen()then
a:openBoss()
else
a:notOpenBoss()
end
end
function bossDie(a)
a.panel_copy:setVisible(false)
a.panel_challenge:setVisible(false)
a.panel_bossDie:setVisible(true)
end
function notOpenBoss(a)
local b=a.proxy:get_magic()
a.panel_copy:setVisible(true)
a.panel_challenge:setVisible(false)
a.panel_bossDie:setVisible(false)
local c=b["cur_magic"]/b["max_magic"]*100
a.progressBar_num:setPercent(c)
a.label_schedule:setText(string.format("%s/%s",b["cur_magic"],b["max_magic"]))
a:setFiendOpenTime()
end
function openBoss(a)
a.panel_copy:setVisible(false)
a.panel_challenge:setVisible(true)
a.panel_bossDie:setVisible(false)
local b=a.proxy:get_atker()
a.label_times:setText(string.format(lang("translate_260"),g.timeUtil:getTimeMinuteString(0,true)))
a.label_times:setVisible(false)
a.isCD=false
if a.proxy:get_fiend()then
a:setTime()
end
if b then
a:setCDTime()
end
end
function setFiendOpenTime(a)
if a._openFiendTimeLblAdapter then a._openFiendTimeLblAdapter:dispose()a._openFiendTimeLblAdapter=nil end
a._openFiendTimeLblAdapter=LessTimeLabelAdapter:new()
a._openFiendTimeLblAdapter:regInfo(a.Label_CD,a._lessOpenFiendTimerChangeFunc,a,a._lessOpenFiendTimerComplete,a)
a._openFiendTimeLblAdapter:setLessTime(a:getFiendOpenLessTime())
end
function getFiendOpenLessTime(a)
local b=a.proxy:get_magic()
local c=a.proxy.dbConfigData
local d=b["reset_time"]+c["refresh_cd"]-g.timeManager:getServerTime()
if d<0 then d=0 end
return d
end
function _lessOpenFiendTimerChangeFunc(a,b)
return string.format(lang("translate_261"),g.timeUtil:getTimeString(b))
end
function _lessOpenFiendTimerComplete(a)
a.Label_CD:setText(lang("translate_259"))
if a._openFiendTimeLblAdapter then a._openFiendTimeLblAdapter:dispose()a._openFiendTimeLblAdapter=nil end
end
function setTime(a)
if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_countdown,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
end
function setCDTime(a)
local b=a:getLessCDTime()
if b>0 then
a.isCD=true
if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end
a._cdTimeLblAdapter=LessTimeLabelAdapter:new()
a._cdTimeLblAdapter:regInfo(a.label_times,a._lessCDTimerChangeFunc,a,a._lessCDTimerComplete,a)
a._cdTimeLblAdapter:setLessTime(b)
a.label_times:setVisible(true)
a.label_times:setText(string.format(lang("translate_260"),g.timeUtil:getTimeMinuteString(b,true)))
else
local c=a.proxy:get_atker()
local d=a.proxy.dbConfigData["fiend_challenge_limit"]
a.label_times:setText(string.format(lang("translate_260"),g.timeUtil:getTimeMinuteString(0,true)))
a.label_times:setVisible(false)
end
end
function getLessCDTime(a)
local b=a.proxy:get_atker()
local c=a.proxy.dbConfigData
local d=b["cd_time"]+c["challenge_cd"]-g.timeManager:getServerTime()
return d
end
function _lessCDTimerChangeFunc(a,b)
return string.format(lang("translate_260"),g.timeUtil:getTimeMinuteString(b,true))
end
function _lessCDTimerComplete(a)
if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end
local b=a.proxy:get_atker()
local c=a.proxy.dbConfigData["fiend_challenge_limit"]
a.label_times:setText(string.format(lang("translate_260"),g.timeUtil:getTimeMinuteString(0,true)))
a.label_times:setVisible(false)
a.isCD=false
end
function getLessTime(a)
local b=a.proxy:get_fiend()
local c=a.proxy.dbConfigData
local d=b["gen_time"]+c["last_time"]-g.timeManager:getServerTime()
return d
end
function _lessTimerChangeFunc(a,b)
return string.format(lang("boss_23"),g.timeUtil:getTimeString(b))
end
_B(_M,"_lessTimerComplete",2120)
function createTabEvent(a)
local b={}
b["Button_challenge1"]=function(...)
if not a.isCD then
a:attack()
else
a:resetCdTime()
end
end
b["Button_challenge2"]=function(...)g.tipsManager:showAlertSuspend(lang("translate_262"))end
return b
end
function resetCdTime(a)
local b=a.proxy:resetCdpriceByNum()
local c=function()
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b,true)then
return
end
a.proxy:resetCdTime(function()
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,b)
if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end
a.label_times:setText(string.format(lang("translate_260"),g.timeUtil:getTimeMinuteString(0,true)))
a.label_times:setVisible(false)
a.isCD=false
end)
end
if a.proxy.isSpendTips then
g.moduleManager.open(g.panelNameConst.fiendSpendTipsPanel,{gold=b,fun=c})
else
c()
end
end
function attack(a)
if a:getLessTime()<0 then
g.tipsManager:showAlertSuspend(lang("solo_not_begin"))
return
end
local b=function(a)
g.battleManager:creatFight(g.fightConst.COPY_FIEND,a)
end
a.proxy:attack(b)
end
function createTabSound(a)
local b={}
b["Button_challenge1"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_challenge2"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
return b
end
_B(_M,"createInstance",239,"backItem",176)
function dispose(a)
a.proxy=nil
if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end
if a._openFiendTimeLblAdapter then a._openFiendTimeLblAdapter:dispose()a._openFiendTimeLblAdapter=nil end
super.dispose(a)
end end)
_R("game/modules/fiend/FiendInfoItem",function(...) module(...,_SU"BaseUI",_PS)
FiendProxy=_RM"fiend.FiendProxy"
function ctor(a)
super.ctor(a)
a.proxy=FiendProxy:ins()
a:initlayout()
a:run()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_bossinfo")
a:addChild(a.panel)
a.label_lv=a.panel:getUIByName("Label_lv")
a.image_hpBg=a.panel:getUIByName("Image_hpBg")
a.progressBar_hp=a.panel:getUIByName("ProgressBar_hp")
a.label_blood=a.panel:getUIByName("Label_blood")
g.util.addLabelStroke(a.label_lv,ccc3(0,0,0))
g.util.addLabelStroke(a.label_blood,ccc3(0,0,0))
end
function run(a)
local b=a.proxy:checkBossIsOpen()
a.image_hpBg:setVisible(b)
a.label_blood:setVisible(b)
local c=a.proxy.dbConfigData["name"]
local d=a.proxy:get_fiend()
if b and d["hp"]>0 then
a:openBoss()
else
a:notOpenBoss()
end
end
function openBoss(a)
local b=a.proxy:get_fiend()
if not b then return end
a.label_lv:setText(string.format(lang("boss_14"),b["level"]))
local c=b["hp"]/b["max_hp"]*100
a.progressBar_hp:setPercent(c)
a.label_blood:setText(string.format("%s/%s",g.util.dealNumToWanStr(b["hp"]),g.util.dealNumToWanStr(b["max_hp"])))
end
function notOpenBoss(a)
local b=a.proxy:get_magic()
if b then
a.label_lv:setText(string.format(lang("boss_14"),b["level"]))
end
local c=a.proxy:get_fiend()
if not c then return end
local d=c["hp"]/c["max_hp"]*100
a.progressBar_hp:setPercent(d)
a.label_blood:setText(string.format("%s/%s",g.util.dealNumToWanStr(c["hp"]),g.util.dealNumToWanStr(c["max_hp"])))
end
_B(_M,"backItem",176,"createInstance",239,"dispose",965) end)
_R("game/modules/fiend/FiendPanel",function(...) module(...,_SU"BasePanel",_PS)
FiendProxy=_RM"fiend.FiendProxy"
FiendChallengeItem=_RM"fiend.FiendChallengeItem"
FiendInfoItem=_RM"fiend.FiendInfoItem"
FiendTipsItem=_RM"fiend.FiendTipsItem"
FiendGiftItem=_RM"fiend.fiendGift.FiendGiftItem"
function ctor(a,b,c)
super.ctor(a,b,c)
a.tipsTab={}
a.isTips=false
a.proxy=FiendProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
a:setBlackBg()
end
function dataReady(a)
a:initLayout()
a:run()
a:regPushCallback()
a:addBindable()
a:panelReady()
local b=function(b)a:onFiendOverRank(b)end
g.network:regPushCallback(g.netConst.SC_FIEND_OVER_RANK,b)
end
_B(_M,"addBindable",1716,"removeBindable",1096)
function regPushCallback(a)
local b=function(b)a:onBossMsg(b)end
g.network:regPushCallback(g.netConst.SC_FIEND_MSG,b)
regNotification(g.netConst.SC_FIEND_OPEN_FIEND,a.onBossOpen,a)
regNotification(g.noteConst.NOTE_FIEND_OVER,a.onBossOver,a)
regNotification(g.noteConst.NOTE_FIEND_RESET_RANK,a.onResetRankShow,a)
end
function removePushCallback(a)
g.network:removePushCallback(g.netConst.SC_FIEND_MSG)
removeNotification(g.netConst.SC_FIEND_OPEN_FIEND,a)
removeNotification(g.noteConst.NOTE_FIEND_OVER,a)
removeNotification(g.noteConst.NOTE_FIEND_RESET_RANK,a)
end
function onBossMsg(a,b)
if b[1]==g.mainData.userdata.uname then
return
end
table.insert(a.tipsTab,b)
local c=nil
c=function()
a.isTips=true
if a.tipsTab and a.tipsTab[1]then
local b=a.proxy:get_fiend()
if b and b["hp"]then
b["hp"]=b["hp"]-a.tipsTab[1][2]
end
if a.infoItem then a.infoItem:run()end
a:showTips(a.tipsTab[1])
table.remove(a.tipsTab,1)
g.util:performWithDelay(a.panel,c,2)
else
a.isTips=false
end
end
if not a.isTips then
c()
end
end
function onResetRankShow(a,b)
local c=a.proxy:get_atker()
if not c or c["rank"]==0 then
a.label_rank:setText(lang("ui_275"))
else
a.label_rank:setText(string.format(lang("boss_3"),c["rank"]))
end
end
function onBossOpen(a,b)
local c=a.proxy:get_atker()
a.proxy:set_fiend(b.data)
c["atk_num"]=0
c["total_atk_hp"]=0
a.label_hurtValue:setText(0)
if a.infoItem then a.infoItem:run()end
if a.challengeItem then a.challengeItem:run()end
end
function onBossOver(a,b)
if a.infoItem then a.infoItem:run()end
if a.challengeItem then a.challengeItem:run()end
a:checkFiendGiftOpen()
if a.proxy:get_isOpenBox()then
a.fiendGiftItem:setTimeOverCbFun(function()a:boxTimeOver()end)
a.fiendGiftItem:run()
end
a.tipsTab={}
end
function onFiendOverRank(a,b)
a.proxy:set_isOpenBox(a.proxy:get_kid()~=0)
local c=a.proxy.get_atker()or{}
c["rank"]=b[1]
a.proxy:set_atker(c)
if not c or c["rank"]==0 then
a.label_rank:setText(lang("ui_275"))
else
a.label_rank:setText(string.format(lang("boss_3"),c["rank"]))
end
if a.infoItem then a.infoItem:run()end
if a.challengeItem then a.challengeItem:run()end
a:checkFiendGiftOpen()
if a.proxy:get_isOpenBox()then
a.fiendGiftItem:setTimeOverCbFun(function()a:boxTimeOver()end)
a.fiendGiftItem:run()
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_top=a.panel:getUIByName("Panel_top")
a.panel_bottom=a.panel:getUIByName("Panel_bottom")
a.btn_close=a.panel:getUIByName("Button_close")
a.image_hurtBg=a.panel:getUIByName("Image_hurtBg")
a.label_token=a.panel:getUIByName("Label_token")
a.label_token_value=a.panel:getUIByName("Label_token_value")
a.label_hurtValue=a.panel:getUIByName("Label_hurtValue")
a.label_rank=a.panel:getUIByName("Label_rank")
a.panel_pos=a.panel:getUIByName("Panel_location")
a.image_red=a.panel:getUIByName("Image_red")
a.img_desBg=a.panel:getUIByName("Image_desBg")
a.Image_des=a.panel:getUIByName("Image_des")
a.Image_des2=a.panel:getUIByName("Image_des2")
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_des2:setVisible(false)
a.infoItem=FiendInfoItem:new()
a:addWidget(a.infoItem)
a.infoItem:setPosition(ccp(390,552))
a.challengeItem=FiendChallengeItem:new()
a:addWidget(a.challengeItem)
a.challengeItem:setPosition(ccp(300,18))
g.util.addLabelStroke(a.label_token_value,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_hurtValue,ccc3(0x5c,0x33,0x20))
a.fiendGiftItem=FiendGiftItem:new()
a:addWidget(a.fiendGiftItem)
end
function run(a)
local b=a.proxy:get_atker()
if not b or b["rank"]==0 then
a.label_rank:setText(lang("ui_275"))
else
a.label_rank:setText(string.format(lang("boss_3"),b["rank"]))
end
if b and b["total_atk_hp"]then
a.label_hurtValue:setText(b["total_atk_hp"])
else
a.label_hurtValue:setText(0)
end
a:_prestigeChange()
a:openBoss()
a:checkFiendGiftOpen()
a:addNoter()
a:_updateShopRp()
if a.proxy:get_isOpenBox()then
a.fiendGiftItem:setTimeOverCbFun(function()a:boxTimeOver()end)
a.fiendGiftItem:run()
end
end
function boxTimeOver(a)
a:checkFiendGiftOpen()
if a.infoItem then
a.infoItem:backItem()
end
if a.challengeItem then
a.challengeItem:backItem()
end
end
function checkFiendGiftOpen(a)
local b=a.proxy:get_isOpenBox()
a.limitNum=a.proxy:getOpenBoxLimitNumByRank()
if b and a.limitNum==0 then
b=false
a.Image_des2:setVisible(true)
a.Image_des:setVisible(false)
else
a.Image_des2:setVisible(false)
a.Image_des:setVisible(true)
end
a.fiendGiftItem:setVisible(b)
a.infoItem:setVisible(not b)
a.challengeItem:setVisible(not b)
a.sprite:setVisible(not b)
a.img_desBg:setVisible(not b)
if b then
local c=string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,"big_bg_bossmibao")
a.Image_bg:loadTexture(c)
else
local d=string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,"big_bg_boss")
a.Image_bg:loadTexture(d)
end
end
_B(_M,"_prestigeChange",1398)
function addNoter(a)regNotification(g.shopConst.NOTE_SHOP_RED_POINT,a._updateShopRp,a)end
_B(_M,"removeNoter",2829,"_updateShopRp",2155,"openBoss",5145)
function createTabEvent(a)
local b={}
b["Button_close"]=function(...)a.proxy:leave(function()a:close()end)end
b["Button_rank"]=function(...)g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.FIEND,g.ranklistConst.FIEND_RANK})end
b["Button_shop"]=function(...)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_ARENA)end
b["Button_rule"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,3)end
b["Button_formation"]=function(...)g.moduleManager.open(g.panelNameConst.formationPanel)end
return b
end
function buyNum(a)
local b=a:getMaxCanBuyNum()
local c=a.proxy:getBuyNum()
if c>=b then
g.alertSuspend:showAlert(lang("translate_264"))
return
end
local d=a.proxy:challengePriceByNum(c)
local e=function()
local b=function()
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
g.tipsManager:showAlertSuspend(lang("qw_33"))
end
a.proxy:buyNum(b)
end
local f=string.format(lang("arena_21"),d)
local h=string.format(lang("arena_22"),b-c)
local i={sureCb=e,tip1=f,tip2=h,spendNum=d,title=lang("friend_20")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)
end
function getMaxCanBuyNum(a)
return g.databaseManager.vipReader:getFiendBuyLimit(g.mainData.userdata.vip)
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG
b["Button_shop"]=g.soundConst.SOUND_SHOP
b["Button_rule"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backPanel(a)
super.backPanel(a)
if a.infoItem then
a.infoItem:backItem()
end
if a.challengeItem then
a.challengeItem:backItem()
end
local b=a.proxy:get_atker()
if not b or b["rank"]==0 then
a.label_rank:setText(lang("ui_275"))
else
a.label_rank:setText(string.format(lang("boss_3"),b["rank"]))
end
a.label_hurtValue:setText(b["total_atk_hp"])
a:_prestigeChange()
a:checkFiendGiftOpen()
if a.proxy:get_isOpenBox()then
a.fiendGiftItem:setTimeOverCbFun(function()a:boxTimeOver()end)
a.fiendGiftItem:run()
end
a:panelReady()
end
function getName(a)return g.panelNameConst.fiendPanel end
function showTips(a,b)
a:removeTips()
a.tipsItem=FiendTipsItem:new(b)
a.panel_top:addChild(a.tipsItem)
a.tipsItem:setPosition(ccp(350,-150))
end
function removeTips(a)
if a.tipsItem then
a.tipsItem:dispose()
if a.tipsItem then a.tipsItem:removeFromParentAndCleanup(true)end
a.tipsItem=nil
end
end
function dispose(a)
g.network:removePushCallback(g.netConst.SC_FIEND_OVER_RANK)
a:removeNoter()
a:removeTips()
a:removeBindable()
a.proxy=nil
if a.sprite then a.sprite:dispose()a.sprite=nil end
if a.challengeItem then a.challengeItem:dispose()end
if a.infoItem then a.infoItem:dispose()end
if a.fiendGiftItem then a.fiendGiftItem:dispose()end
a:removePushCallback()
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_BOSS})
super.dispose(a)
end end)
_R("game/modules/fiend/FiendProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.dbConfigData=g.databaseManager.fiendConfigReader:getRowById(1)
a.isSpendTips=true
regNotification(g.netConst.SC_FIEND_FIEND_OVER,a.onBossOver,a)
end
function onBossOver(a,b)
local c=b.data
a:set_isOpenBox(c["kill_uid"]~=0)
a:set_kid(c["kill_uid"])
sendNotification(g.noteConst.NOTE_FIEND_OVER)
end
function _moduleRequestMethodName(a)return g.netConst.CS_FIEND_ENTER end
function parseData(a,b)
a.box_record=b["box_record"]or{}
a:set_isOpenBox(b["is_open_box"])
a:set_kid(b["kill_uid"])
a:set_magic(b["magic"])
a:set_fiend(b["fiend"])
a:set_atker(b["atker"])
a.buyFiendNum=0
if a:get_isOpenBox()and a:getBoxLessTime()<=0 then
a:set_isOpenBox(false)
end
a.isNotRank=false
end
function getBoxLessTime(a)
local b=a:get_magic()
local c=a.dbConfigData
local d=b["reset_time"]+c["box_exist_cd"]-g.timeManager:getServerTime()
return d
end
function getBuyNum(a)local b=a:get_atker()return b["buy_num"]end
_B(_M,"getRewardPreviewListData",6010)
function getOpenBoxLimitNumByRank(a)return g.mainData.fiendData:getOpenBoxLimitNumByRank()end
function getDailyAttackFiendLimit(a)return a.dbConfigData["daily_attack_fiend_limit"]end
function chackDailyAtkNumIsFull(a)return 0<a:getDailyAttackFiendLimit()end
function checkBossIsOpen(a)return a:get_fiend()~=nil end
function leave(a,b)
local c=function(c,d)a:onLeave(c,d,b)end
g.network:sendMsg(g.netConst.CS_FIEND_LEAVE,c)
end
_B(_M,"onLeave",1385)
function openBox(a,b)
local c=function(c,d)a:onOpenBox(c,d,b)end
g.network:sendMsg(g.netConst.CS_FIEND_OPEN_BOX,c)
end
function onOpenBox(a,b,c,d)
if type(b)=="string"and b=="time_over"then
if d then d(0)end
return
end
local e=a:get_atker()
if e==nil then
e={}
a:set_atker(e)
end
if b and b["ret"]=="notRank"then
local f=b["rank"]
e["rank"]=f
g.tipsManager:showAlertSuspend(lang("boss_32"))
sendNotification(g.noteConst.NOTE_FIEND_RESET_RANK)
a.isNotRank=true
if d then d(0)end
return
end
e["open_num"]=e["open_num"]+1
local h=g.util:parseDropsToTable(b)
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
if d then d()end
end
function resetCdTime(a,b)
local c=function(c,d)a:onResetCdTime(c,d,b)end
local d=a:get_fiend()
g.network:sendMsg(g.netConst.CS_FIEND_RESET_CD_TIME,c,{d["fiend_id"]})
end
function onResetCdTime(a,b,c,d)
if b=="ok"then
local e=a:get_atker()
e["cd_num"]=e["cd_num"]+1
g.mainData.fiendData:stopTime()
g.mainData.fiendData.isCd=false
if d then d()end
else
end
end
function attack(a,b)
local c=function(c,d)a:onAttack(c,d,b)end
local d=a:get_fiend()
g.network:sendMsg(g.netConst.CS_FIEND_ATTACK,c,{d["fiend_id"]})
end
function onAttack(a,b,c,d)
local e=b
if e["ret"]==0 then
g.tipsManager:showAlertSuspend(lang("solo_not_begin"))
return
end
if e["ret"]==3 then
g.tipsManager:showAlertSuspend(lang("boss_9"))
return
end
if e["ret"]==2 then
a:set_kid(g.mainData.userdata.uid)
end
e["battle_bg"]=a.dbConfigData["battle_background"]
e["addRewardCbFun"]=function()a:addFrindReward(e)end
if d then d(e)end
end
function addFrindReward(a,b)
local c=0
local d=a:get_fiend()
local e=a:get_atker()
if next(a.dbConfigData["attack_grow_reward"])then
c=a.dbConfigData["attack_grow_reward"][1][3]*d["level"]
end
b["rebel_coin"]=a.dbConfigData["attack_reward"][1][3]+c
g.rewardManager:addRewardByInfo(a.dbConfigData["attack_reward"][1][1],a.dbConfigData["attack_reward"][1][2],b["rebel_coin"],false)
e["total_atk_hp"]=e["total_atk_hp"]+b["atk_hp"]
if d and d["hp"]then
d["hp"]=d["hp"]-b["atk_hp"]
end
e["rank"]=b["rank"]
e["cd_time"]=g.timeManager:getServerTime()
g.mainData.fiendData:updateMaxDamage(b["atk_hp"])
local f=a.dbConfigData
g.mainData.fiendData:startTime(f["challenge_cd"])
end
function buyNum(a,b,c)
c=c or 1
local d=function(d,e)a:onBuyNum(d,e,c,b)end
g.network:sendMsg(g.netConst.CS_FIEND_BUY_NUM,d,{c})
end
function onBuyNum(a,b,c,d,e)
local f=a:get_atker()
f["buy_num"]=f["buy_num"]+d
a.buyFiendNum=0
g.mainData.fiendData.buyFiendNum=0
if e then e()end
end
function challengePriceByNum(a,b)
return g.util.getCostByTimes(a.dbConfigData["challenge_price"],b)
end
function resetCdpriceByNum(a)
local b=a:get_atker()
return g.util.getCostByTimes(a.dbConfigData["price_cd"],b["cd_num"])
end
function essentialData(a)return{g.mainData.shopArenaData,g.mainData.fiendData}end
function set_isOpenBox(a,b)g.mainData.fiendData.isOpenBox=b end
function get_isOpenBox(a)return g.mainData.fiendData.isOpenBox end
function set_kid(a,b)g.mainData.fiendData.kill_uid=b end
function get_kid(a)return g.mainData.fiendData.kill_uid end
function set_magic(a,b)g.mainData.fiendData.magic=b end
function get_magic(a)return g.mainData.fiendData.magic end
function set_fiend(a,b)g.mainData.fiendData.fiend=b end
function get_fiend(a)return g.mainData.fiendData.fiend end
function set_atker(a,b)g.mainData.fiendData.atker=b end
function get_atker(a)return g.mainData.fiendData.atker end end)
_R("game/modules/fiend/FiendSpendTipsPanel",function(...) module(...,_SU"BasePanel",_PS)
FiendProxy=_RM"fiend.FiendProxy"
function ctor(a,b,c,d)
super.ctor(a,b,c,d)
a.proxy=FiendProxy:ins()
a.goldNum=c["gold"]
a.fun=c["fun"]
a:initlayout()
a:setOutSideClose(true)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_hint")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_des=a.panel:getUIByName("Label_des")
a.label_num=a.panel:getUIByName("Label_num")
a.label_des2=a.panel:getUIByName("Label_des2")
a.label_title=a.panel:getUIByName("Label_title")
a.label_des3=a.panel:getUIByName("Label_des3")
a.checkBox_choose=a.panel:getUIByName("CheckBox_choose")
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
a.proxy.isSpendTips=false
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a.proxy.isSpendTips=true
end
end
a.checkBox_choose:addEventListenerCheckBox(b)
a.button_confirm=a.panel:getUIByName("Button_confirm")
a.button_cancel=a.panel:getUIByName("Button_cancel")
a.button_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.button_cancel:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.label_num:setText(a.goldNum)
local c=a.label_num:getSize()
a.label_des2:setPosition(ccp(-31+c.width,-2))
end
_B(_M,"createTabEvent",5167,"createTabSound",3349)
function getName(a)return g.panelNameConst.fiendSpendTipsPanel end
_B(_M,"dispose",2) end)
_R("game/modules/fiend/FiendTipsItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",2295,"initlayout",7836,"setData",5171,"actonScaleArray",7404,"actonScaleArray2",3326)
function actonMoveArray(a)
local b=CCCallFunc:create(function()a:dispose()end)
local c=CCMoveTo:create(.2,ccp(220,150))
local d=CCArray:create()
d:addObject(c)
d:addObject(b)
return d
end
_B(_M,"actionFadeArray",3083,"createInstance",239,"dispose",3081) end)
_R("game/modules/fiend/cell/FiendRewardPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FiendProxy=_RM"fiend.FiendProxy"
function ctor(a)
a.proxy=FiendProxy:ins()
super.ctor(a)
a.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_rankCell")
a:addChild(a.panel)
a.image_rank=a.panel:getUIByName("Image_rank")
a.label_rank=a.panel:getUIByName("Label_rank")
g.util.addLabelStroke(a.label_rank,ccc3(0,0,0))
end
function setData(a,b,c)
super.setData(a,b,c)
a.id=b["id"]
a.rank=b["rank"]
a.isSum=b["isSum"]
a.reward=nil
if a.isSum then
a.reward=b["sum_highest_damage_reward"]
else
a.reward=b["highest_damage_reward"]
end
local d=nil
if a.rank[1]==a.rank[2]then
d=a.rank[1]
a.image_rank:setVisible(true)
a.label_rank:setText("")
else
d=string.format("%s-%s",a.rank[1],a.rank[2])
a.image_rank:setVisible(false)
a.label_rank:setText(d)
end
a:removeItems()
for e,f in ipairs(a.reward)do
local g=a:getRewardIcon(f)
g:setPosition(ccp(50+e*150,30))
a:addChild(g)
a.items[e]=g
end
if type(d)~="number"then
else
local h=nil
if a.rankIconArray[c]then
h=a.rankIconArray[c]
else
h=a.rankIconArray[#a.rankIconArray]
end
iconTexturePath=a:getRankIconPath(h)
a.image_rank:loadTexture(iconTexturePath)
end
end
_B(_M,"removeItems",4763)
function getRewardIcon(a,b)
local c=a:createLayer()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_6,false)
c:addChild(d)
d:setBgVisible(false)
local e=nil
local f=nil
if a.isSum then
f=a.proxy.dbConfigData["rank_sum_reward_grow"]
else
f=a.proxy.dbConfigData["rank_damage_reward_grow"]
end
local h=a.proxy:get_magic()
local i=a.proxy:get_fiend()
if h then
e=h["level"]
else
e=i["level"]
end
local j=b[3]*(10000+f*(e-1))/10000
local k=Label:create()
k:setAnchorPoint(CCPoint(0,0));
k:setFontSize(22)
k:setColor(ccc3(0xbf,0xa2,0x75));
k:setText(j)
k:setPosition(ccp(42,5))
c:addChild(k)
return c
end
_B(_M,"createLayer",1857,"getRankIconPath",2044)
function dispose(a)
a:removeItems()
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/fiend/fiendGift/FiendGiftItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewUnfixedHeightAdapter=_RU"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"
ListViewUnfixedHeightDto=_RS"ListViewUnfixedHeightDto"
FiendGiftListCell=_RM"fiend.fiendGift.FiendGiftListCell"
FiendProxy=_RM"fiend.FiendProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a.proxy=FiendProxy:ins()
a:initlayout()
a:initList()
g.network:regPushCallback(g.netConst.SC_FIEND_GET_GOOD_ITEM,function(b)a:onMsg(b)end)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_treasuresBox")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_title=a.panel:getUIByName("Label_title")
a.label_name=a.panel:getUIByName("Label_name")
a.label_num=a.panel:getUIByName("Label_num")
a.img_box=a.panel:getUIByName("Image_box")
a.label_des3=a.panel:getUIByName("Label_des3")
a.label_rewardDes=a.panel:getUIByName("Label_rewardDes")
a.image_explain=a.panel:getUIByName("Image_explain")
g.util.addLabelStroke(a.label_num,ccc3(0,0,0))
g.util.addLabelStroke(a.label_des3,ccc3(0,0,0))
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
g.util.addLabelStroke(a.label_title,ccc3(0,0,0))
g.util.addLabelStroke(a.label_rewardDes,ccc3(0,0,0))
a.listView_list=a.panel:getUIByName("ListView_show")
end
function run(a)
a.atker=a.proxy:get_atker()
a:setTime()
a.limitNum=a.proxy:getOpenBoxLimitNumByRank()
a:setOpenNum()
end
function setTimeOverCbFun(a,b)a.timeOverFun=b end
function setOpenNum(a)
a.label_num:setText(string.format("%s/%s",a.limitNum-a.atker["open_num"],a.limitNum))
end
function initList(a)
a._listViewAdapter=ListViewUnfixedHeightAdapter:new()
a._listViewAdapter:regUI(a.listView_list,nil,5,1)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
local b={}
for c,d in ipairs(a.proxy.box_record)do
local e=ListViewUnfixedHeightDto:new()
e:setData(d)
e:setCellHeight(a:getCellHeightByData(d))
b[c]=e
end
a._listViewAdapter:resetData(b)
a._listViewAdapter:scrollToPercent(100,0.1)
end
function getCellHeightByData(a,b)
local c=b[1]
local d=b[2]
local e=b[3]
local f=g.priceIconFactory:getNameByTable({g.priceTypeConst.ITEM,c})
local h=string.format("%s%s%sx%s",e,lang("translate_263"),f,d)
local i=g.stringUtil.utfStrLen(h)
local j=30
if i>11 then
j=50
end
return j
end
function onMsg(a,b)
if#a.proxy.box_record>=20 then
table.remove(a.proxy.box_record,1)
a._listViewAdapter:removeDataAt(1)
end
table.insert(a.proxy.box_record,b)
local c=ListViewUnfixedHeightDto:new()
c:setData(b)
c:setCellHeight(a:getCellHeightByData(b))
a._listViewAdapter:addData(c)
a._listViewAdapter:scrollToPercent(100,0.5)
end
_B(_M,"setTime",5794)
function getLessTime(a)
local b=a.proxy:get_magic()
local c=a.proxy.dbConfigData
local d=b["reset_time"]+c["box_exist_cd"]-g.timeManager:getServerTime()
return d
end
function _lessTimerChangeFunc(a,b)
return string.format(lang("boss_31"),g.timeUtil:getTimeString(b))
end
function _lessTimerComplete(a)
if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
a.proxy:set_isOpenBox(false)
if a.timeOverFun then a.timeOverFun()end
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("FiendGiftListCell")
if b~=nil then
return b
end
b=FiendGiftListCell:new()
b:setCellType("FiendGiftListCell")
return b
end
function createTabEvent(a)
local b={}
b["Button_challenge2"]=function(...)
if a.proxy.isNotRank then
g.tipsManager:showAlertSuspend(lang("boss_32"))
return
end
if a.atker["open_num"]>=a.limitNum then
g.tipsManager:showAlertSuspend(lang("boss_33"))
return
end
if g.mainData.bagData:checkBagIsFull()then return end
local b=function(b)
if b then
a.label_num:setText(string.format("%s/%s",b,b))
else
a:setOpenNum()
end
end
a.proxy:openBox(b)
end
b["Image_explain"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,5)end
return b
end
function createTabSound(a)
local b={}
b["Button_challenge2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239)
function dispose(a)
g.network:removePushCallback(g.netConst.SC_FIEND_GET_GOOD_ITEM)
if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
super.dispose(a)
end end)
_R("game/modules/fiend/fiendGift/FiendGiftListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",155,"initlayout",2)
function setData(a,b)
if a.reportText then
a.reportText:removeFromParentAndCleanup(true)
a.reportText=nil
end
local c=b["_data"]
a.itemId=c[1]
a.itemNum=c[2]
a.uname=c[3]
a.uquality=c[4]
local d={}
local e={}
e.type=2
e.text=a.uname
e.color=ccc3(g.qualityColourConst.getColourByQualityId(a.uquality))
table.insert(d,e)
local f={}
f.type=2
f.text=lang("translate_263")
f.color=ccc3(0xff,0xc8,0x5c)
table.insert(d,f)
local h={}
h.type=2
local i=g.priceIconFactory:getNameByTable({g.priceTypeConst.ITEM,a.itemId})
local j=g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,a.itemId)
h.text=string.format("%sx%s",i,a.itemNum)
h.color=ccc3(g.qualityColourConst.getColourByQualityId(j))
table.insert(d,h)
local k={["fontSize"]=22,["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
a.reportText=g.richTextUtil:createRichTextFromTable(d,CCSize(255,b["_height"]),k)
a:addChild(a.reportText)
a.reportText:setAnchorPoint(CCPoint(0,0))
end
function dispose(a)
if a.reportText then
a.reportText:removeFromParentAndCleanup(true)
a.reportText=nil
end
super.dispose(a)
end end)
_R("game/modules/fiend/rank/FiendRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FiendRewardPreviewCell=_RM"fiend.cell.FiendRewardPreviewCell"
FiendProxy=_RM"fiend.FiendProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.isSum=c
a.proxy=FiendProxy:ins()
a:initlayout()
a:initList()
a:setListData()
a:setOutSideClose(true)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_rewardPreview")
a:addWidget(a.panel)
a.listView_rank=a.panel:getUIByName("ListView_rank")
a.label_title=a.panel:getUIByName("Label_title")
a.label_des=a.panel:getUIByName("Label_des")
if a.isSum then
a.label_title:setText(lang("translate_265"))
a.label_des:setText(lang("translate_266"))
else
a.label_title:setText(lang("translate_267"))
a.label_des:setText(lang("translate_106"))
end
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_rank,nil,100,5,1,530,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
function setListData(a)
local b=a.proxy:getRewardPreviewListData()
for c,d in ipairs(b)do
d["isSum"]=a.isSum
end
a._listViewAdapter:resetData(b)
end
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("cell")
if d~=nil then
return d
end
d=FiendRewardPreviewCell:new()
d:setCellType("cell")
return d
end
function getName(a)return g.panelNameConst.fiendRewardPreviewPanel end
_B(_M,"dispose",965) end)
