local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P
.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/godArmCopy/GodArmCopyFirstRewardPanel",function(...
)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c.data a._cb=c.cb a:_init()end function _init(a)a
:_initLayout()a:_initData()end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_shousheng")a:addWidget(a.panel)a.
panel_icon=a.panel:getUIByName("Panel_icon")a.lb_note=a.panel:getUIByName("Label_6")a:setOutSideClose(true)g.util.
addLabelStroke(a.lb_note,ccc3(0,0,0))end _B(_M,"_initData",4905,"close",1893,"dispose",954)function getName(a)return g.
panelNameConst.godArmCopyFirstRewardPanel end end)_R("game/modules/godArmCopy/GodArmCopyHeroCell",function(...)module(...,_SU
"BaseListViewCell",_PS)GodArmCopyProxy=_RM"godArmCopy.GodArmCopyProxy"function ctor(a)super.ctor(a)a._proxy=GodArmCopyProxy:
ins()a.panel=g.baseJsonUI:new("UI_dota_eliteItem")a.img_choose=a.panel:getUIByName("Image_choose")a.lb_name=a.panel:
getUIByName("Label_name")a.img_icon=a.panel:getUIByName("Image_frame")a.img_lock=a.panel:getUIByName("Image_lock")a.lb_lock=a
.panel:getUIByName("Label_lock")g.util.addLabelStroke(a.lb_lock,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())a.
img_choose:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,
"createTabEvent",2663,"createTabSound",1996)function setData(a,b,c)super.setData(a,b,c)a._data=g.databaseManager.
godArmCopyReader:getInfoById(b)a._heroRecord=g.databaseManager.heroReader:getRowById(a._data.heroId)a._index=c a.lb_name:
setText(a._heroRecord.name)a:addItemIcon(a._data.heroId)a:setStatus()end function setStatus(a)if a._proxy:checkLayerIsOpen(a.
_data.id)then a.img_lock:setVisible(false)g.util:shader(a.img_icon,0,true)a.lb_name:setColor(ccc3(0xfe,0xe5,0xb7))else a.
img_lock:setVisible(true)local b=g.databaseManager.godArmCopyReader:getInfoById(a._data.id-1)local c=g.databaseManager.
heroReader:getRowById(b.heroId).name a.lb_lock:setText(string.format(lang("dota_tip_1"),c))a.lb_name:setColor(ccc3(0xbe,0xbe,
0xbe))g.util:shader(a.img_icon,1,true)end end _B(_M,"addItemIcon",6025)function setSelected(a)a.img_choose:setVisible(true
)sendNotification(g.noteConst.GOD_ARM_COPY_SELECTED,{data=a._data,heroRecord=a._heroRecord})end _B(_M,"cancelSelected",611,
"dispose",224)end)_R("game/modules/godArmCopy/GodArmCopyPanel",function(...)module(...,_SU"BasePanel",_PS)
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodArmCopyProxy=_RM"godArmCopy.GodArmCopyProxy"GodArmCopyHeroCell=_RM"godArmCopy.GodArmCopyHeroCell"GodArmCopyRewardCell=_RM
"godArmCopy.GodArmCopyRewardCell"function ctor(a,b,c)super.ctor(a,b)a._proxy=GodArmCopyProxy:ins()a._proxy:
checkDataAvialable(function()a:_dataReady()end)end function _dataReady(a)a:_initLayout()a:addNoter()g.mainData.godArmCopyData
:bindSetter("isLessNumChange",a._resetLessAttackCount,a)a:_resetLessAttackCount()a._listViewHeroAdapter:resetData(g.
databaseManager.godArmCopyReader:getAllIds())a:_refreshData()end function _refreshData(a)a:_selectDefaultHero()end function
_initLayout(a)a._layout=g.baseJsonUI:new("UI_godarm_copy")a:addWidget(a._layout)a._nameLbl=a._layout:getUIByName("Label_name"
)a._rewardImg=a._layout:getUIByName("Image_reward1")a._rewardLbl=a._layout:getUIByName("Label_reward1")a._lessTimeLbl=a.
_layout:getUIByName("Label_leftTimes")a._fightBtn=a._layout:getUIByName("Button_battle")a._sweepPnl=a._layout:getUIByName(
"Panel_sweep")a._fightBtn2=a._layout:getUIByName("Button_battle2")a._sweepBtn=a._layout:getUIByName("Button_sweep")a._downImg
=a._layout:getUIByName("Image_down")a._upImg=a._layout:getUIByName("Image_up")a._receivedLbl=a._layout:getUIByName(
"Label_receive")a.label_backDes=a._layout:getUIByName("Label_backDes")local b=g.mainData.activityBackData:
getBackPrivilegeDesById(g.activityBackConst.ACTIVITY_BACK_7)a.label_backDes:setText(b)a.label_backDes:setVisible(g.mainData.
activityBackData:isBackOpen())a._containerPanel=a._layout:getUIByName("Panel_locatin")a._fightBtn:enableTitleStroke(ccc3(0x82
,0x24,0x0f),1,true)g.util.addLabelStroke(a._rewardLbl,ccc3(0x42,0x1f,0x1b))g.util.addLabelStroke(a._layout:getUIByName(
"Label_word2"),ccc3(0x42,0x1f,0x1b))g.util.addLabelStroke(a._layout:getUIByName("Label_word1"),ccc3(0x42,0x1f,0x1b))a:
_initListView()a:_initPriceDataInfo()a:_initAutoNextBtn()a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:createTabSound())
end function _initAutoNextBtn(a)if not a._fightBtn then return end local p=a._fightBtn:getParent()if not p then return end local bx,by=a._fightBtn:getPosition()local b=Button:create()b:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")b:setName("Button_autoNext")b:setScale(0.92)b:setPosition(ccp(bx-215,by))b:setTitleText("Tự đánh tiếp")b:setTitleFontSize(20)b:setTitleColor(ccc3(255,255,255))if b.enableTitleStroke then b:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end b:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:_toggleAutoNext()end end)p:addChild(b,20)a._autoNextBtn=b a:_updateAutoNextBtn()end function _updateAutoNextBtn(a)if not a._autoNextBtn or(tolua and tolua.isnull and tolua.isnull(a._autoNextBtn))then return end local on=a._proxy and a._proxy._autoNext==true a._autoNextBtn:setTitleText(on and"Dừng tự đánh"or"Tự đánh tiếp")a._autoNextBtn:setColor(on and ccc3(140,255,140)or ccc3(255,255,255))end function _toggleAutoNext(a)if not a._proxy then return end a._proxy._autoNext=not(a._proxy._autoNext==true)a:_updateAutoNextBtn()if a._proxy._autoNext then if not a._selectData or not a._proxy:checkLayerIsOpen(a._selectData.id)then a:_selectDefaultHero()end a:_fight()end end function _initPriceDataInfo(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addWidget(a._resourcesUI)a._resourcesUI:
regInfo({g.priceTypeConst.GODARM_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end function _initListView(a)a.
_listViewHeroAdapter=ListViewWithBaseCellAdapter:new()a._listViewHeroAdapter:regUI(a._layout:getUIByName("ListView_3"),
GodArmCopyHeroCell,150,0,0,135,0)a._listViewHeroAdapter:regScorllViewEventCb(a._heroCellArrow,a)a._listViewRewardAdapter=
ListViewWithBaseCellAdapter:new()a._listViewRewardAdapter:regUI(a._layout:getUIByName("ListView_reward2"),
GodArmCopyRewardCell,70,0,0,70,0)end function _selectDefaultHero(a)a._listViewHeroAdapter:resetData(g.databaseManager.
godArmCopyReader:getAllIds())local b=a._proxy:getCurrentLayer()a._listViewHeroAdapter:selectedIndex(b)end function
_heroCellArrow(a)local b=a._listViewHeroAdapter:getCurrentScrollPercent()a._downImg:setVisible(b<100)a._upImg:setVisible(b>0)
end function _buyFightCount(a)a._proxy:buyAttackNumBtnHandler()end function _fight(a)if a._proxy:getLessAttackCount()>0 then
a:_removeHeroSound()a._proxy:fightAttack(a._selectData,function()a:_refreshData()local b=a._listViewHeroAdapter:
getSelectedIndex()a._listViewHeroAdapter:getCellByIndex(b):setStatus()end)else g.alertSuspend:showAlert(lang(
"dota_strongh_cell_no_attack_times"))end end function _onSelected(a,b)a._selectData=b.data.data a._selectHeroRecord=b.data.
heroRecord a:_resetHeroArmature(a._selectHeroRecord)a._nameLbl:setText(a._selectHeroRecord.name)a._listViewRewardAdapter:
resetData(a._selectData.normalRewards)a:_playHeroSound(a._selectData.heroId)a:_setFirstReward(a._selectData.firstRewards)if a
._proxy:checkLayerIsOpen(a._selectData.id)then a._fightBtn:setTouchEnabled(true)g.util:shader(a._fightBtn,0,false)else a.
_fightBtn:setTouchEnabled(false)g.util:shader(a._fightBtn,1,false)end a:_refreshLayout()end function _resetHeroArmature(a,b)a
:_clearHeroArmature()local c=b if a._selectData.spineOffsetId then a._heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(
a._selectData.spineOffsetId)a._containerPanel:addChild(a._heroArmature)a._heroArmature:setScale(1.2)else local d={type=g.
modelConst.MT_NPC,motion_id=c.motion_id,npcData={},is_scale=c.is_scale}a._heroArmature=g.actionDisplayManager:
getActionSprite(d)a._containerPanel:addNode(a._heroArmature)a._heroArmature:setScale(1.5)end end function _clearHeroArmature(
a)if a._heroArmature then a._heroArmature:dispose()if a._heroArmature:getParent()then a._heroArmature:
removeFromParentAndCleanup(true)end a._heroArmature=nil end end function _setFirstReward(a,b)local c=b[1][1]local d=b[1][3]a.
_rewardImg:loadTexture(g.priceIconFactory:getPriceIconPath(c))a._rewardLbl:setText(d)end function _refreshLayout(a)local b=a.
_proxy:checkLayerIsPass(a._selectData.id)a._receivedLbl:setVisible(b)if b then a._sweepPnl:setVisible(true)a._fightBtn:
setVisible(false)else a._sweepPnl:setVisible(false)a._fightBtn:setVisible(true)end end function _resetLessAttackCount(a)a.
_lessTimeLbl:setText(a._proxy:getLessAttackCount())end function _createEvents(a)local b={}b["Button_plus"]=function()a:
_buyFightCount()end b["Button_battle"]=function()a:_fight()end b["Button_battle2"]=function()a:_fight()end b["Button_return"]
=function()a:close()end b["Button_station"]=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b[
"Button_sweep"]=function()if a._proxy:getLessAttackCount()+a._proxy:_getCanBuyTimes()>0 then g.moduleManager.open(g.
panelNameConst.godArmCopySweepChooseNumPanel,a._selectData)else g.alertSuspend:showAlert(lang("translate_1189"))end end
return b end function createTabSound(a)local b={}b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_battle"]=g.
soundConst.SOUND_TX_UI_FUBEN b["Button_battle2"]=g.soundConst.SOUND_TX_UI_FUBEN b["Button_plus"]=g.soundConst.
SOUND_BAG_OPEN_GRID_BTN b["Button_station"]=g.soundConst.SOUND_TX_UI_BUZHEN b["Button_sweep"]=g.soundConst.SOUND_TX_UI_BUZHEN
return b end function addNoter(a)if not hasNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a)then regNotification(g.noteConst.
GOD_ARM_COPY_SELECTED,a._onSelected,a)end end function removeNoter(a)if hasNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a)
then removeNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a)end end _B(_M,"_getDefaultSound",5428)function _playHeroSound(a,b
)a:_removeHeroSound()local c=a:_getDefaultSound(b)if(c)then a._heroSoundId=AudioEngine.playEffectByID(c)end end function
_removeHeroSound(a)if(a._heroSoundId)then AudioEngine.stopEffect(a._heroSoundId)a._heroSoundId=nil end end function clear(a)if a._proxy then a._proxy._autoNext=false end g
.mainData.godArmCopyData:unbindSetter("isLessNumChange",a)a:_removeHeroSound()a:removeNoter()a:_clearHeroArmature()if a.
_listViewHeroAdapter then a._listViewHeroAdapter:dispose()a._listViewHeroAdapter=nil end if a._listViewRewardAdapter then a.
_listViewRewardAdapter:dispose()a._listViewRewardAdapter=nil end super.clear(a)end function getName(a)return g.panelNameConst
.godArmCopyPanel end end)_R("game/modules/godArmCopy/GodArmCopyProxy",function(...)module(...,_SC"BaseProxy",_PS)FightProxy=
require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"_B(_M,"ins",951)function fightAttack(a,b,c)
a._firstSuccessCb=c local d=a:checkLayerIsPass(b.id)local e=b.normalRewards local f=b.firstRewards local h={}for i,j in
ipairs(e)do table.insert(h,j)end if not d then for k,l in ipairs(f)do table.insert(h,l)end end if g.util:
checkBagsFullByRewards(h)then return end g.network:sendMsg(g.netConst.CS_GODARM_COPY_ATTACK,function(c)a:_onNormalAttack(c,b)
end,{b.id})end function _onNormalAttack(a,b,c)if a._autoNext then if type(b)=="table"and b.is_win==false then a:_fightFail(c)return end a:_fightEnd(c,(type(b)=="table"and b.fightRet)or"")return end local d=g.databaseManager.copyReader:getCopyInfoById(c.copyId)FightProxy:
clearData()local e=a:checkLayerIsPass(c.id)FightProxy:setFightBaseData{bgPic=d.pic,isHidePauseBtn=false,isShowBarrage=true,
isJump=true}FightProxy:setFightData(b)g.battleManager:creatFight(g.fightConst.GOD_ARM_COPY_FIGHT,{isJump=true,successCb=function(b)
a:_fightEnd(c,b)end,failCb=function()a:_fightFail(c)end})end function _fightFail(a,b)local wasAuto=a._autoNext a._autoNext=false if wasAuto then g.alertSuspend:showAlert("Tự đánh dừng do thất bại!")return end local c=CopyAccountDto:new()c.type=
CopyAccountDto.TYPE_COPY c.backCb=function()g.moduleManager.backScene()end g.moduleManager.open(g.panelNameConst.
copyFailPanel,{dto=c})end function _fightSuccess(a,b)local c=not a:checkLayerIsPass(b.id)g.mainData.godArmCopyData:
fightSuccess(b.id)local d=CopyAccountDto:new()d.type=CopyAccountDto.TYPE_TOWER_ELITE d.backType="godArm"local e=b.
normalRewards local f=b.firstRewards if c then d.resource=f d.isFirstReward=true g.rewardManager:addRewardsByFixTb(f,false)
end d.drop=e g.rewardManager:addRewardsByFixTb(e,false)if a._autoNext then if a._firstSuccessCb then a._firstSuccessCb()end local nextId=b.id+1 local maxId=g.databaseManager.godArmCopyReader:getMaxLayer()if nextId<=maxId then local nextData=g.databaseManager.godArmCopyReader:getInfoById(nextId)if nextData then g.timerManager:addTimer(0.15,nil,function()if a._autoNext then a:fightAttack(nextData,a._firstSuccessCb)end end,1)return end end a._autoNext=false g.alertSuspend:showAlert("Đã vượt hết ải Thần Binh Chủng!")return end local h=function()d.backCb=function()g.moduleManager.backScene()if c
and a._firstSuccessCb then a._firstSuccessCb()end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=d})end if c
then g.moduleManager.open(g.panelNameConst.dotaEliteFirstRewardPanel,{data=d.resource[1],cb=h})else h()end end function
_fightEnd(a,b,c)g.network:sendMsg(g.netConst.CS_GODARM_COPY_FIGHTPASS,function(c)if c=="ok"then a:_fightSuccess(b)else a:
_fightFail(b)end end,{b.id,c})end function _getCanBuyTimes(a)local b=g.databaseManager.vipReader:getGodArmCanBuyAttackNum(g.
mainData.userdata.vip)return b-g.mainData.godArmCopyData:getBuyCount()end function getCurrentBuyPrice(a,b)return g.
databaseManager.currentConfigReader:getBuyGodArmCopyNumCost(g.mainData.godArmCopyData:getBuyCount(),b)end function
buyAttackNumBtnHandler(a)local b=a:_getCanBuyTimes()if b>0 then g.moduleManager.open(g.panelNameConst.godArmCopyQuickBuyPanel
,b)else if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang
"dota_tip_4")return end local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local d={cancelCb=nil,sureCb=c,
tip1=lang"dota_buy_attack_tip4",tip2=string.format(lang"dota_buy_vip"),cancelBtnText=lang"ui_560",sureBtnText=lang"ui_1880"}g
.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)end end function buyAttackNum(a,b,c)g.network:sendMsg(g.netConst.
CS_GODARM_COPY_BUYATTACKNUM,function(d)a:onBuyAttackNum(d,b,c)end,{b})end function onBuyAttackNum(a,b,c,d)if b=="ok"then g.
spendManager:spendByInfo(g.priceTypeConst.GOLD,d)g.tipsManager:showTextTips(lang"arenaCs_41")g.mainData.godArmCopyData:
buyAttackNum(c)g.moduleManager.close(g.panelNameConst.godArmCopyQuickBuyPanel)else g.tipsManager:showTextTips(lang
"translate_893")end end function checkLayerIsOpen(a,b)return b<=a:getMaxLayer()+1 end function checkLayerIsPass(a,b)return b
<=a:getMaxLayer()end function getCurrentLayer(a)return g.mainData.godArmCopyData:getCurrentLayer()end function getMaxLayer(a)
return g.mainData.godArmCopyData:getMaxLayer()end function getLessAttackCount(a)return g.mainData.godArmCopyData:
getLessAttackCount()end function essentialData(a)return{g.mainData.userdata,g.mainData.godArmCopyData}end function
buyAndSweep(a,b,c,d,e)a.tmpData={sweepData=b}if d==0 then a:initSweep(c)else g.network:sendMsg(g.netConst.
CS_GODARM_COPY_BUYATTACKNUM,function(b,f)a:onSweepBuyTimes(b,c,d,e)end,{d})end end function onSweepBuyTimes(a,b,c,d,e)if b==
"ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.godArmCopyData:buyAttackNum(d)sendNotification(g.
noteConst.DOTA_ELITE_ATTACK_TIMES_CHG)a:initSweep(c)else g.tipsManager:showTextTips(lang"translate_893")end end function
initSweep(a,b)g.moduleManager.close(g.panelNameConst.godArmCopySweepChooseNumPanel)g.moduleManager.open(g.panelNameConst.
godArmCopySweepPanel)a.tmpData.allNum=b a.tmpData.index=1 a.tmpData.canEliteSweep=true a:runSweep(a)end function runSweep(a)
if not a.tmpData or not a.tmpData.sweepData then sendNotification(g.noteConst.GOD_ARM_SWEEP_STATE,{type=3})return end g.
network:sendMsg(g.netConst.CS_GODARM_COPY_SWEEP,function(b,c)a:onRunSweep(b)end,{a.tmpData.sweepData.id,1},true)end function
onRunSweep(a,b)local c=a.tmpData if not c or not c.sweepData or b=="err"or b=="fail"or b==false then sendNotification(g.
noteConst.GOD_ARM_SWEEP_STATE,{type=3})return end local d={}local e=c.sweepData g.mainData.godArmCopyData:fightSuccess(e.id)g
.rewardManager:addRewardsByFixTb(e.normalRewards,false)d.id=c.index d.type=1 d.reward=e.normalRewards sendNotification(g.
noteConst.GOD_ARM_SWEEP_STATE,d)c.index=c.index+1 if not c.canEliteSweep or c.index>c.allNum then sendNotification(g.
noteConst.GOD_ARM_SWEEP_STATE,{type=3})else g.timerManager:addTimer(.02,nil,function()if not a.tmpData or not a.tmpData.
canEliteSweep then sendNotification(g.noteConst.GOD_ARM_SWEEP_STATE,{type=3})return end a:runSweep()end,1)end end _B(_M,
"stopSweep",1309)end)_R("game/modules/godArmCopy/GodArmCopyQuickBuyPanel",function(...)module(...,_SU"BasePanel",_PS)
GodArmCopyData=g.mainData.godArmCopyData GodArmCopyProxy=_RM("godArmCopy.GodArmCopyProxy"):ins()PageNavigator=_RU
"PageNavigatorUI"_B(_M,"ctor",3263)function init(a)a.panel=g.baseJsonUI:new("UI_godarm_quick_buy")a:addWidget(a.panel)a:
initPanel()a:initPanelData(1)a:setOutSideClose(true)end _B(_M,"initPanel",8159,"initPanelData",2467)function setBuyNum(a,b)a.
numLab:setText(b)a.tmpData.addNum=b a.tmpData.cost=GodArmCopyProxy:getCurrentBuyPrice(b)a.costLab:setText(a.tmpData.cost)if a
.tmpData.cost>g.mainData.userdata.gold then a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))else a.costLab:setColor(ccc3(0xff,0xff,
0xff))end end function createTabEvent(a)local b={}b["Button_buy"]=function()if a.tmpData.cost>g.mainData.userdata.gold then
local b={cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang("world_team_23"),tip2=
lang("translate_930"),cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,b)else GodArmCopyProxy:buyAttackNum(a.tmpData.addNum,a.tmpData.cost)end end b["Button_cancel"]=function()a:
close()end b["Button_add10"]=function()a:addTen()end b["Button_reduce10"]=function()a:reduceTen()end return b end _B(_M,
"createTabSound",5112,"addTen",3436,"reduceTen",3437)function getName(a)return g.panelNameConst.godArmCopyQuickBuyPanel end
_B(_M,"clear",221)end)_A("game/modules/godArmCopy/GodArmCopyRewardCell","game/modules/discover/elite/DiscoverEliteRewardCell"
)_R("game/modules/godArmCopy/GodArmCopySweepChooseNumPanel",function(...)module(...,_SU"baseSweep.BaseSweepChooseNumPanel",
_PS)PageNavigator=_RU"PageNavigatorUI"GodArmCopyProxy=_RM("godArmCopy.GodArmCopyProxy"):ins()function initData(a,b)a.initArgs
=b a.tmpData={}a.isIgnoreGold=g.mainData.configData:getConfig("godArmCopySweepGoldIgnore")a.restNum=GodArmCopyProxy:
getLessAttackCount()end _B(_M,"addNoter",2,"removeNoter",2,"getJsonName",27,"initExtendUI",5023)function initPanelData(a)
local b=GodArmCopyProxy:_getCanBuyTimes()+a.restNum a.pageNavigator:regPageInfo(b,1)a:setChooseNum(1)end function
setChooseNum(a,b)a.numLab:setText(b)a.allNum=b local c=0 if b>a.restNum then c=b-a.restNum end a.tmpData.cost=GodArmCopyProxy
:getCurrentBuyPrice(c)a.costLab:setText(a.tmpData.cost)if c>0 then a.numLab:setColor(ccc3(0xfe,0x1a,0x0e))else a.numLab:
setColor(ccc3(0xff,0xff,0xff))end end _B(_M,"createTabEvent",3089,"createTabSound",2589,"checkHandler",2075)function
confirmHandler(a)if a.tmpData.cost>g.mainData.userdata.gold then local b={cancelCb=nil,sureCb=function()g.moduleManager.open(
g.panelNameConst.vipPanel)end,tip1=lang("world_team_23"),tip2=lang("translate_930"),cancelBtnText=lang("ui_560"),sureBtnText=
lang("ui_1880")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)else local c=0 if a.allNum>a.restNum then c=a.
allNum-a.restNum end if not a.isIgnoreGold and c>0 then local d=function()GodArmCopyProxy:buyAndSweep(a.initArgs,a.allNum,c,a
.tmpData.cost)end local e={sureCb=d,tip1=string.format(lang("translate_1193"),a.tmpData.cost),spendNum=a.tmpData.cost}g.
moduleManager.open(g.panelNameConst.spendGoldPanel,e)else GodArmCopyProxy:buyAndSweep(a.initArgs,a.allNum,c,a.tmpData.cost)
end end end function getName(a)return g.panelNameConst.godArmCopySweepChooseNumPanel end function clear(a)a.initArgs=nil g.
mainData.configData:setConfig("godArmCopySweepGoldIgnore",a.isIgnoreGold)a:removeNoter()super.clear(a)end end)_R(
"game/modules/godArmCopy/GodArmCopySweepPanel",function(...)module(...,_SU"baseSweep.BaseSweepPanel",_PS)GodArmCopyProxy=_RM(
"godArmCopy.GodArmCopyProxy"):ins()function initData(a)a.proxy=GodArmCopyProxy:ins()a.mainData={}a.dataLen=0 a._isComplete=
false end _B(_M,"initConst",3936)function addNoter(a)regNotification(g.noteConst.GOD_ARM_SWEEP_STATE,a.onSweepStateChg,a)end
function removeNoter(a)removeNotification(g.noteConst.GOD_ARM_SWEEP_STATE,a)end _B(_M,"initExtendUI",2,"getJsonName",26,
"onSweepStateChg",7559,"clear",4054)function getName(a)return g.panelNameConst.godArmCopySweepPanel end end)
