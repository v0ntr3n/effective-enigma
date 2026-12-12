local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/arenaCs/ArenaCsAccountItem",function(...)module(...,
_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_world_arena_accountItem")a:addChild(a.
panel)a.rankImg=a.panel:getUIByName("Image_rank")a.rankLab=a.panel:getUIByName("Label_rank")a.headPnl=a.panel:getUIByName(
"Panel_head")a.nameLab=a.panel:getUIByName("Label_name")a.FCLab=a.panel:getUIByName("Label_FC")a.serverLab=a.panel:
getUIByName("Label_server")g.util.addLabelStrokeHex(a.rankLab,"430b02",1)end function setData(a,b,c)if c<4 then a.rankLab:
setVisible(false)a.rankImg:setVisible(true)a.rankImg:loadTexture(string.format("%spublic_icon_rank%d.png",g.resPathConst.
PublicSourceIcon,c))else a.rankLab:setVisible(true)a.rankImg:setVisible(false)a.rankLab:setText(c)end local d=g.
userHeadManager:failedGet(b.utid,60,60,nil,b.dress)a:addUserHead(d)a.nameLab:setText(b.uname)a.FCLab:setText(b.fight_force)a.
serverLab:setText(b.server_name)end function addUserHead(a,b)a:removeUserHead()a.userHead=b if a.userHead then a.headPnl:
addNode(a.userHead)end end _B(_M,"removeUserHead",2258,"clearData",1000,"dispose",1001)end)_R(
"game/modules/arenaCs/ArenaCsAccountPanel",function()return function(...)module(...,seeall("ui.BasePanel"),package.seeall)
ArenaCsProxy=require("game.modules.arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData ListViewWithBaseCellAdapter
=require("ui.ListViewWithBaseCellAdapter")ArenaCsAccountItem=require("game.modules.arenaCs.ArenaCsAccountItem")TabButtonList=
require("ui.TabButtonList")function ctor(self,options,data)super.ctor(self,options) if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self.data=data self:initPanel()end
function initPanel(self)self.panel=g.baseJsonUI:new("UI_world_arena_account")self:addWidget(self.panel)self:initComp()self:
setOutSideClose(true)end function initComp(self)self.heroPnl=self.panel:getUIByName("Panel_hero")self.nameLab=self.panel:
getUIByName("Label_name")self.rankPnl=self.panel:getUIByName("Panel_rank")self.killLab=self.panel:getUIByName("Label_killNum"
)self.killDes=self.panel:getUIByName("Label_killDes")self.continkillLab=self.panel:getUIByName("Label_maxContinKillNum")self.
continkillDes=self.panel:getUIByName("Label_maxContinKillDes")g.util.addLabelStrokeHex(self.killLab,"421f1b",1)g.util.
addLabelStrokeHex(self.killDes,"421f1b",1)g.util.addLabelStrokeHex(self.continkillLab,"421f1b",1)g.util.addLabelStrokeHex(
self.continkillDes,"421f1b",1)local selfData=self.data.self self.nameLab:setText(selfData.uname)self.killLab:setText(selfData
.kill_num)self.continkillLab:setText(selfData.max_conti_num)local dressId=tonumber(selfData.dress)local record=(dressId and
dressId>0)and g.databaseManager.fashionReader:getRowById(dressId)or nil local sex=g.databaseManager.currentConfigReader:
getHeroTypeByUtid(selfData.utid)if record and record.bossAccount_fashion and record.bossAccount_fashion[sex]then local
iconPath=string.format("%s%s.png",g.resPathConst.Icon,record.bossAccount_fashion[sex])self.heroIcon=ImageView:create()self.
heroIcon:loadTexture(iconPath)self.heroPnl:addChild(self.heroIcon)end local rankNum=g.baseNumberImage:new(g.numberImageConst.
LV_BIG_TYPE,0)rankNum:setPosition(ccp(0,0))rankNum:setAnchorPoint(CCPoint(0.5,0))self.rankPnl:addChild(rankNum)rankNum:
setText(selfData.rank)local playerLV=self.panel:getUIByName("ListView_player")playerLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
playerLV:setTouchEnabled(true)playerLV:setBounceEnabled(true)self.playerLVA=ListViewWithBaseCellAdapter:new()self.playerLVA:
regUI(playerLV,ArenaCsAccountItem,78,0,1,518,0)self.playerLVA:resetData(self.data.topList)end function getName(self)return g.
panelNameConst.arenaCsAccountPanel end function clear(self)if self.playerLVA then self.playerLVA:dispose()end super.clear(
self)end end end,true)_R("game/modules/arenaCs/ArenaCsApplyScene",function(...)module(...,_SU"BaseScene",_PS)
LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ArenaCsData=g.mainData.arenaCsData ArenaCsProxy=_RM(
"arenaCs.ArenaCsProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"ARM_PATH2="arenaCs/"EXCHANGE_ARM=
"dianfengduijueTX_jinruzhanchang_bao"BG_ARM="dianfengduijueTX_jinruzhanchang_huolizi"LOGO_ARM=
"dianfengduijueTX_jinruzhanchang_zi"_B(_M,"ctor",152)function initLayout(a)a:loadRes()a.panel=g.baseJsonUI:new
"UI_world_arena_apply"a:addWidget(a.panel)a:initComp()a:setDataToUI()a:sceneReady()end function initComp(a)a.bgImg=a.panel:
getUIByName"Image_bg"a.remainTime=a.panel:getUIByName"Label_remainTime"a.timeDes=a.panel:getUIByName"Label_timeDes"a.
refreshCoolTime=a.panel:getUIByName"Label_refreshCoolTime"a.battleTime=a.panel:getUIByName"Label_battleTime"a.applyNum=a.
panel:getUIByName"Label_applyNum"a.fameShopBtn=a.panel:getUIByName"Button_fameShop"a.rewardPreviewBtn=a.panel:getUIByName
"Button_rewardPreview"a.introductionBtn=a.panel:getUIByName"Button_introduction"local b=a.panel:getUIByName"Image_title"local
c=b:getPositionX()b:setPositionX(c+30)local d=a.panel:getUIByName"Button_rewardPreview"d:setScale(.85)local e=a.panel:
getUIByName"Label_battleTime"c=e:getPositionX()e:setPositionX(c+5)e=a.panel:getUIByName"Label_lBattleTime"c=e:getPositionX()e
:setPositionX(c-5)a.refreshPnl=a.panel:getUIByName"Panel_refreshData"a.logoPnl=a.panel:getUIByName"Panel_logo"a.refreshBtn=a.
panel:getUIByName"Button_refreshData"a.applyBtn=a.panel:getUIByName"Button_apply"a.jumpToBtn=a.panel:getUIByName
"Button_jumpTo"a.jumpToBtn:setVisible(false)a.applyPnl=a.panel:getUIByName"Panel_apply"a.dividePnl=a.panel:getUIByName
"Panel_divide"a:createEffectArm()g.util.addLabelStrokeHex(a.timeDes,"000000",1)g.util.addLabelStrokeHex(a.remainTime,"000000"
,1)g.util.addLabelStrokeHex(a.applyNum,"000000",1)g.util.addLabelStrokeHex(a.battleTime,"000000",1)a.refreshPnl:setVisible(
false)a.remainTimer=LessTimeLabelAdapter:new()end function createEffectArm(a)local b={}b.type=g.modelConst.MT_NORMALEFFECT b.
motion_id=BG_ARM a.bgArm=g.actionDisplayManager:creatActionSprite(b)a.bgArm:play()b.type=g.modelConst.MT_NORMALEFFECT b.
motion_id=LOGO_ARM a.logoArm=g.actionDisplayManager:creatActionSprite(b)a.logoArm:play()a.bgImg:addNode(a.bgArm)a.bgArm:
setPosition(ccp(568,0))a.logoPnl:addNode(a.logoArm)end function setDataToUI(a)a.enterSound=AudioEngine.playEffectByID(g.
soundConst.SOUND_ARENACS_ENTER_APPLY)a:onApplyStateChg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:regNote()end function onApplyStateChg(a)local b local c=ArenaCsProxy._mainData if ArenaCsData.signup_time
==0 then a.applyPnl:setVisible(true)a.dividePnl:setVisible(false)if c.stage=='signup'then a.applyBtn:setTouchEnabled(true)g.
util:shader(a.applyBtn,0,true)b=ArenaCsData.auto_signup_bgn_time-g.timeManager:getServerTime()elseif c.stage=='range_room'
then a.applyBtn:setTouchEnabled(false)g.util:shader(a.applyBtn,1,true)b=0 end a.timeDes:setText(lang"arenaCs_1")a.remainTimer
:regInfo(a.remainTime)a.remainTimer:setLessTime(b)a.applyBtn:loadTextureNormal(string.format(
"%sbutton/public_button_baoming.png",g.resPathConst.PublicSource))else a.applyNum:setText(c.signup_num)a.applyPnl:setVisible(
false)a.dividePnl:setVisible(true)g.util:shader(a.applyBtn,1,true)a.timeDes:setText(lang"arenaCs_2")a.remainTimer:regInfo(a.
remainTime,nil,nil,a.divideStageTimerHandler,a)b=math.max(0,(tonumber(ArenaCsData.attack_bgn_time)or 0)-g.timeManager:getServerTime())a.remainTimer:
setLessTime(b)a.applyBtn:setTouchEnabled(false)a.applyBtn:loadTextureNormal(string.format(
"%sbutton/public_button_yibaoming.png",g.resPathConst.PublicSource))end end function createTabEvent(a)local b=function()local
a=1479721125 local b={ret='ok',stage='attack',team_id=10,room_id=10,pid=123456,signup_time=a,period_bgn_time=a-10,
period_end_time=a+3*60,signup_bgn_time=a,auto_signup_bgn_time=a+1*60,signup_end_time=a+1*60+10,attack_bgn_time=a+1.5*60,
attack_end_time=a+2*60,reward_bgn_time=a+2.5*60,reward_end_time=a+3*60,cd_duration_before_end=0,extra={update_fmt_time=
1477540072,atk_num=10,buy_atk_num=10,silver_reset_num=1,gold_reset_num=1,kill_num=10,cur_conti_num=10,max_conti_num=10,
last_attack_time=1479716013,topPlayer={},player={["1"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",
htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=1},["101"]={server_id=10,server_name=
"haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self
=0},["102"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1
,hp_percent=10000,protect_time=10,self=0},["103"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,
level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0}},topPlayer={["1"]={server_id=10,server_name=
"haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self
=1},["2"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,
hp_percent=10000,protect_time=10,self=0},["3"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,
level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0}}}}ArenaCsProxy:setFake(b)ArenaCsProxy.openTwo
=true ArenaCsProxy:enterArenaCs(true)end local c={}c.Button_back=function()g.moduleManager.backScene()end c.Button_fameShop=
function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_RENOWN)end c.Button_rewardPreview=function()g.moduleManager.open(g
.panelNameConst.arenaCsRewardPrePanel)end c.Button_introduction=function()g.moduleManager.open(g.panelNameConst.
imageIntroductionPanel,1)end c.Button_apply=function()ArenaCsProxy:sendSignUp()end c.Button_jumpTo=function()if a.enterSound
then AudioEngine.stopEffect(a.enterSound)a.enterSound=nil end ArenaCsProxy.openTwo=true ArenaCsProxy:enterArenaCs(true)end
return c end function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_fameShop=g.
soundConst.SOUND_UI_NORMAL_CLICK b.Button_rewardPreview=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_introduction=g.soundConst
.SOUND_TASK b.Button_apply=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_jumpTo=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function regNote(a)regNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED,a.onApplyStateChg,a)end function removeNote(a
)removeNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED,a)end function clear(a)if a.enterSound then AudioEngine.
stopEffect(a.enterSound)a.enterSound=nil end a:removeRes()a:removeNote()if a.playerLVA then a.playerLVA:dispose()end if a.
remainTimer~=nil then a.remainTimer:dispose()a.remainTimer=nil end a.arenaCsPanel=nil a.panel:removeFromParentAndCleanup(true
)a.panel=nil super.clear(a)end function loadRes(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,EXCHANGE_ARM))g.
assetManager:loadRes(string.format("%s%s",ARM_PATH2,BG_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))
end function removeRes(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,EXCHANGE_ARM))g.assetManager:removeRes(
string.format("%s%s",ARM_PATH2,BG_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))end function
getName(a)return g.sceneNameConst.arenaCsApplyScene end function signupStageTimerHandler(a)ArenaCsProxy._mainData.stage=
'range_room'a:onApplyStateChg()end function divideStageTimerHandler(a)ArenaCsProxy._mainData.stage='attack'UIEffectUtil:
playArmatureOnce(EXCHANGE_ARM,nil,ccp(0,0),0,a.applyBtn,0)AudioEngine.playEffectByID(g.soundConst.
SOUND_ARENACS_EXCHANGE_STATE)local b=function(...)a.applyBtn:setVisible(false)a.jumpToBtn:setVisible(true)end UIEffectUtil:
delayDoCallback(a.panel,10,b)end end)_R("game/modules/arenaCs/ArenaCsBuyNumPanel",function(...)module(...,_SU"BasePanel",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData PageNavigator=_RU"PageNavigatorUI"function
ctor(a,b,c)super.ctor(a)if not ArenaCsData._configData or not ArenaCsProxy._mainData then a:abortCtor()return end a:init()end function init(a)a:initlayout()a:setDataToUI()end function initlayout(a)a.panel=g.
baseJsonUI:new("UI_world_arena_buyNum")a.titleLab=a.panel:getUIByName("Label_title")a.numLab=a.panel:getUIByName("Label_num")
a.Button_reduce=a.panel:getUIByName("Button_reduce")a.Button_reduce10=a.panel:getUIByName("Button_reduce10")a.Button_add=a.
panel:getUIByName("Button_add")a.Button_add10=a.panel:getUIByName("Button_add10")a.costLab=a.panel:getUIByName("Label_cost")a
.confirmBtn=a.panel:getUIByName("Button_confirm")a.cancelBtn=a.panel:getUIByName("Button_cancel")a._pageNavigator=
PageNavigator:new()a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),nil,true,g.
soundConst.SOUND_BAG_OPEN_GRID_BTN)local b=function(b)a:setBuyNum(b)end a._pageNavigator:addPageChangeCb(b)a:setOutSideClose(
true)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function
setDataToUI(a)a._pageNavigator:regPageInfo(ArenaCsData._configData.buy_num[1][1]-ArenaCsProxy._mainData.buy_atk_num,1)a:
setBuyNum(1)end function setBuyNum(a,b)a.numLab:setText(b)local c,d=ArenaCsProxy:getPriceStatus(b)a.costLab:setText(c)if d
then a.costLab:setColor(ccc3(0xff,0xff,0xff))else a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))end end function createTabEvent(a)
local b={}b["Button_confirm"]=function()local b=a._pageNavigator:getCurrentPage()ArenaCsProxy:sendBuyAtkNum(b)a:close()end b[
"Button_cancel"]=function()a:close()end b["Button_add10"]=function(...)a:addTen()end b["Button_reduce10"]=function(...)a:
reduceTen()end return b end _B(_M,"createTabSound",5108)function addTen(a)a._pageNavigator:setCurrentPage(a._pageNavigator:
getCurrentPage()+10)a:setBuyNum(a._pageNavigator:getCurrentPage())end function reduceTen(a)a._pageNavigator:setCurrentPage(a.
_pageNavigator:getCurrentPage()-10)a:setBuyNum(a._pageNavigator:getCurrentPage())end function dispose(a)super.dispose(a)a.
panel=nil a.currentItem=nil end function getName(a)return g.panelNameConst.arenaCsBuyNumPanel end end)_R(
"game/modules/arenaCs/ArenaCsCheckScene",function(...)module(...,_SU"BaseScene",_PS)ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):
ins()ArenaCsData=g.mainData.arenaCsData ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArenaCsPlayerItem=_RM
"arenaCs.ArenaCsPlayerItem"ArenaCsFirstPlayerItem=_RM"arenaCs.ArenaCsFirstPlayerItem"ARM_PATH2="arenaCs/"LONG_BG_ARM=
"dianfengduijueTX_longBG"TAI1_ARM="dianfengduijueTX_tai1"TAI2_ARM="dianfengduijueTX_tai2"TAI3_ARM="dianfengduijueTX_tai3"
TAI4_ARM="dianfengduijueTX_tai4"LOGO_ARM="dianfengduijueTX_jinruzhanchang_zi"_B(_M,"ctor",152)function initLayout(a)a:
loadRes()a.panel=g.baseJsonUI:new("UI_world_arena_check")a:addWidget(a.panel)a.coverPanel=g.baseJsonUI:new(
"UI_world_arena_checkCover")a:addWidget(a.coverPanel)a:initCoverComp()a:initComp()a:setDataToUI()a:sceneReady()end function
initCoverComp(a)local b=a.coverPanel:getUIByName("Panel_bg")local c=a.coverPanel:getUIByName("Panel_logo")local d={}d.type=g.
modelConst.MT_NORMALEFFECT d.motion_id=LOGO_ARM a.logoArm=g.actionDisplayManager:creatActionSprite(d)a.logoArm:play()c:
addNode(a.logoArm)b:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then a.coverPanel:removeFromParentAndCleanup(
true)a.coverPanel=nil end end)end function initComp(a)a.kNum=a.panel:getUIByName("Label_kill_num")a.continKNum=a.panel:
getUIByName("Label_contin_kill_num")a.maxContinKNum=a.panel:getUIByName("Label_max_contin_kill_num")a.attackNum=a.panel:
getUIByName("Label_fight_num")a.rewardRedP=a.panel:getUIByName("Image_rewardRedP")a.playerLV=a.panel:getUIByName(
"ListView_player")local b=g.config.visibleSize if(g.layerManager.is_need_selfAdaptation_bg)then local c=g.config.fixSize.
width local d=c*g.layerManager.selfAdaptation_scaleX a.playerLV:setSize(CCSize(d,g.config.fixSize.height+80))a.playerLV:
setPositionX((c-d)*0.5)else a.playerLV:setSize(CCSize(g.config.fixSize.width,b.height+80))end a.playerLV:setDirection(
SCROLLVIEW_DIR_VERTICAL)a.playerLV:setTouchEnabled(true)a.playerLV:setBounceEnabled(false)a.playerLVA=
ListViewWithBaseCellAdapter:new()a.playerLVA:regUI(a.playerLV,ArenaCsPlayerItem,174,0,1)a.playerLVA:regCellCreater(a.
_createListViewCell,a)a.playerLVA:setCellExtraRect(200)a.playerLVA:setBoundariesGap(435,0)end function setDataToUI(a)local b=
ArenaCsProxy._mainData local c=b.playerData local d=function(b,c)if c==SCROLLVIEW_EVENT_SCROLL_TO_TOP then a:playFirstVoice()
end end a.playerLVA:resetData(c)a.playerLVA:regScorllViewEventCb(d)a:onFetchReward()a.attackNum:setText(b.atk_num)a.kNum:
setText(b.kill_num)a.continKNum:setText(b.cur_conti_num)a.maxContinKNum:setText(b.max_conti_num)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:regNote()end function createTabEvent(a)local b={}b[
"Button_back"]=function()g.moduleManager.backScene()end b["Button_rankList"]=function()if ArenaCsData:getNowStage()==
"before_signup2"then g.alertSuspend:showAlert(lang("arenaCs_3"))return end g.moduleManager.open(g.panelNameConst.
ranklistPanel,{g.ranklistConst.ARENACS})end b["Button_rewardPreview"]=function()g.moduleManager.open(g.panelNameConst.
arenaCsRewardPrePanel)end b["Button_reward"]=function()ArenaCsProxy:openFetchRewardPanel()end b["Button_report"]=function()if
ArenaCsData:getNowStage()=="before_signup2"then g.alertSuspend:showAlert(lang("arenaCs_3"))return end g.moduleManager.open(g.
panelNameConst.arenaCsReportPanel)end b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.
imageIntroductionPanel,1)end return b end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.
SOUND_UI_NORMAL_BACK b["Button_rankList"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_rewardPreview"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_report"]=g.soundConst.SOUND_TASK b[
"Button_introduction"]=g.soundConst.SOUND_TASK return b end function clear(a)a:removeNote()a:removeRes()if a.playerLVA then a
.playerLVA:dispose()end a.arenaCsPanel=nil a.panel:removeFromParentAndCleanup(true)a.panel=nil super.clear(a)end function
getName(a)return g.sceneNameConst.arenaCsCheckScene end _B(_M,"playFirstVoice",5506)function loadRes(a)g.assetManager:
loadRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))g.
assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI3_ARM)
)g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI4_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,
LOGO_ARM))end function removeRes(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))g.assetManager:
removeRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))g.
assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,
TAI4_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))end _B(_M,"regNote",1424,"removeNote",838)
function onFetchReward(a)if ArenaCsData.fetch_reward_time==0 then a.rewardRedP:setVisible(true)else a.rewardRedP:setVisible(
false)end end _B(_M,"_createListViewCell",5979)end)_R("game/modules/arenaCs/ArenaCsFetchRewardItem",function(...)module(...,
_SU"BaseListViewCell",_PS)ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData function ctor(a)
super.ctor(a)a.panel=g.baseJsonUI:new("UI_world_arena_rankRewardItem")a:addChild(a.panel)a.infoLab=a.panel:getUIByName(
"Label_info")a.rewardLV=a.panel:getUIByName("ListView_rewards")end function setData(a,b,c)super.setData(a,b,c)local d=b.
reward for e,f in ipairs(d)do rewardIcon=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,g.priceTypeConst
.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local h=g.priceIconFactory:getNameByTable(f)local i=g.
priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])a.rewardLV:pushBackCustomItem(rewardIcon)end a.infoLab:setText(b.des)
end _B(_M,"clearData",1284,"dispose",224)end)_R("game/modules/arenaCs/ArenaCsFetchRewardPanel",function(...)module(...,_SU
"BasePanel",_PS)ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"ArenaCsFetchRewardItem=_RM"arenaCs.ArenaCsFetchRewardItem"TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)super.ctor(a,b)ArenaCsProxy:sendGetAllRank(function()a:initPanel()end)end function initPanel(a)a.panel=g.
baseJsonUI:new("UI_world_arena_rankRewardPanel")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true)end function initComp(
a)a.fetchBtn=a.panel:getUIByName("Button_fetchAll")local b=a.panel:getUIByName("ListView_rewards")b:setDirection(
SCROLLVIEW_DIR_VERTICAL)b:setTouchEnabled(true)b:setBounceEnabled(true)a.rewardLVA=ListViewWithBaseCellAdapter:new()a.
rewardLVA:regUI(b,ArenaCsFetchRewardItem,168,0,1,600,0)a.rewardLVA:resetData(ArenaCsProxy._tmpData.allRewardData)a:
onFetchReward()local c={}c["Button_fetchAll"]=function()ArenaCsProxy:sendFetchReward()end a.panel:addEvent(c)c[
"Button_fetchAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK a.panel:addTouchBeginSoundMap(c)a:regNote()end _B(_M,"regNote",1424,
"removeNote",838)function onFetchReward(a)if ArenaCsData.fetch_reward_time==0 then a.fetchBtn:setTouchEnabled(true)g.util:
shader(a.fetchBtn,0,true)else a.fetchBtn:setTouchEnabled(false)g.util:shader(a.fetchBtn,1,true)end end function getName(a)
return g.panelNameConst.arenaCsFetchRewardPanel end function clear(a)a:removeNote()if a.rewardLVA then a.rewardLVA:dispose()
end super.clear(a)end end)_R("game/modules/arenaCs/ArenaCsFirstPlayerItem",function(...)module(...,_SM
"arenaCs.ArenaCsPlayerItem",_PS)function initPanel(a)a.panel=g.baseJsonUI:new("UI_world_arena_firstPlayerItem")end _B(_M,
"initRankLab",2,"setRankData",36)end)_R("game/modules/arenaCs/ArenaCsMainScene",function(...)module(...,_SU"BaseScene",_PS)
ArenaCsData=g.mainData.arenaCsData BarrageProxy=_RM("barrage.BarrageProxy"):ins()LessTimeLabelAdapter=require
"ui.LessTimeLabelAdapter"UIEffectUtil=require"ui.UIEffectUtil"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()ArenaCsPlayerItem=_RM
"arenaCs.ArenaCsPlayerItem"ArenaCsFirstPlayerItem=_RM"arenaCs.ArenaCsFirstPlayerItem"ArenaCsMsgItem=_RM
"arenaCs.ArenaCsMsgItem"ARM_PATH="MagicEffect/"WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"WOMAN_ENTRY_DOWN_ARM=
"nvzhuchuchangTX_down"MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"ARM_PATH2="arenaCs/"
LONG_BG_ARM="dianfengduijueTX_longBG"TAI1_ARM="dianfengduijueTX_tai1"TAI2_ARM="dianfengduijueTX_tai2"TAI3_ARM=
"dianfengduijueTX_tai3"TAI4_ARM="dianfengduijueTX_tai4"function ctor(a)g.backKeyManager:pause()a:initLayout()end function
initLayout(a)a.autoMove=true a:loadRes()a.panel=g.baseJsonUI:new"UI_world_arena_main"a:addWidget(a.panel)a:initComp()a:
setDataToUI()end function initComp(a)a.rank=a.panel:getUIByName"Label_rank"a.rankReward=a.panel:getUIByName"Label_rankReward"
a.rankReward2=a.panel:getUIByName"Label_rankReward2"a.rankT=a.panel:getUIByName"Label_rankTarget"a.rankTReward=a.panel:
getUIByName"Label_rankTargetReward"a.rankTReward2=a.panel:getUIByName"Label_rankTargetReward2"a.kNum=a.panel:getUIByName
"Label_kill_num"a.continKNum=a.panel:getUIByName"Label_contin_kill_num"a.maxContinKNum=a.panel:getUIByName
"Label_max_contin_kill_num"a.attackNum=a.panel:getUIByName"Label_fight_num"a.endTimerLab=a.panel:getUIByName"Label_endTimer"a
.endLab=a.panel:getUIByName"Label_end"a.formationBtn=a.panel:getUIByName"Button_formation"a.rankListBtn=a.panel:getUIByName
"Button_rankList"a.rewardPreviewBtn=a.panel:getUIByName"Button_rewardPreview"a.reportBtn=a.panel:getUIByName"Button_report"a.
reportRedP=a.panel:getUIByName"Image_reportRedP"a.introductionBtn=a.panel:getUIByName"Button_introduction"a.barrageBtn=a.
panel:getUIByName"Button_barrage"a.barrageBtn:setTouchEnabled(false)a.goldResetBtn=a.panel:getUIByName"Button_gold_reset"a.
goldCostLab=a.panel:getUIByName"Label_gold_reset_cost"a.copperResetBtn=a.panel:getUIByName"Button_copper_reset"a.
copperCostLab=a.panel:getUIByName"Label_copper_reset_cost"a.sResetNum=a.panel:getUIByName"Label_copperResetNum"a.
protectTimeLab=a.panel:getUIByName"Label_protectTime"a.lProtectTimeLab=a.panel:getUIByName"Label_lProtectTime"a.fightCDLab=a.
panel:getUIByName"Label_fightCD"a.lFightCDLab=a.panel:getUIByName"Label_lFightCD"a.recoverTimeLab=a.panel:getUIByName
"Label_recoverTime"a.lRecoverTimeLab=a.panel:getUIByName"Label_lRecoverTime"a.motionTouchPanel1=a.panel:getUIByName
"Panel_motionTouch1"a.motionTouchPanel2=a.panel:getUIByName"Panel_motionTouch2"a.passFightBox=a.panel:getUIByName
"CheckBox_passFight"a.playerLV=a.panel:getUIByName"ListView_player"a.msgLV=a.panel:getUIByName"ListView_msg"local b=a.panel:
getUIByName"Image_title"local c=b:getPositionX()b:setPositionX(c+30)local d=a.panel:getUIByName"Image_word2"d:setAnchorPoint(
ccp(0,.5))local e=d:getPositionX()local f=d:getContentSize()d:setPositionX(e-f.width/2+10)a.kNum:setPositionX(e+f.width/2+18)
d=a.panel:getUIByName"Image_contin_kill"d:setAnchorPoint(ccp(0,.5))e=d:getPositionX()f=d:getContentSize()d:setPositionX(e-f.
width/2-3)a.continKNum:setPositionX(e+f.width/2+9)d=a.panel:getUIByName"Image_max_contin_kill"d:setAnchorPoint(ccp(0,.5))e=d:
getPositionX()f=d:getContentSize()d:setPositionX(e-f.width/2+16)a.maxContinKNum:setPositionX(e+f.width/2+32)local h=18 d=a.
panel:getUIByName"Image_word3"e=d:getPositionX()d:setPositionX(e+h)d=a.panel:getUIByName"Label_rank"e=d:getPositionX()d:
setPositionX(e-h+28)d=a.panel:getUIByName"Image_rankReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName
"Label_rankReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Image_rankReward2"e=d:getPositionX()d:
setPositionX(e-h)d=a.panel:getUIByName"Label_rankReward2"e=d:getPositionX()d:setPositionX(e-h)h=25 d=a.panel:getUIByName
"Image_word4"e=d:getPositionX()d:setPositionX(e+h)d=a.panel:getUIByName"Label_rankTarget"e=d:getPositionX()d:setPositionX(e-h
+43)d=a.panel:getUIByName"Image_rankTargetReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName
"Label_rankTargetReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Image_rankTargetReward2"e=d:getPositionX()
d:setPositionX(e-h)d=a.panel:getUIByName"Label_rankTargetReward2"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName
"Image_silver"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Label_copper_reset_cost"e=d:getPositionX()d:
setPositionX(e+20)d=a.panel:getUIByName"Label_copperResetNum"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName
"Image_gold"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Label_gold_reset_cost"e=d:getPositionX()d:
setPositionX(e+20)d=a.panel:getUIByName"Label_fight_num"e=d:getPositionX()d:setPositionX(e+10)d=a.panel:getUIByName
"Label_lRecoverTime"e=d:getPositionX()d:setPositionX(e-53)d=a.panel:getUIByName"Label_recoverTime"e=d:getPositionX()d:
setPositionX(e+40)d=a.panel:getUIByName"Label_lProtectTime"g.util.addLabelStrokeHex(d,"4c0202",1)e=d:getPositionX()d:
setPositionX(e-18)d=a.panel:getUIByName"Label_protectTime"e=d:getPositionX()d:setPositionX(e+5)d=a.panel:getUIByName
"Label_lFightCD"g.util.addLabelStrokeHex(d,"4c0202",1)e=d:getPositionX()d:setPositionX(e-8)d=a.panel:getUIByName
"Label_fightCD"e=d:getPositionX()d:setPositionX(e-5)local i=a.panel:getUIByName"Button_rewardPreview"i:setScale(.72)g.util.
addLabelStrokeHex(a.kNum,"4c0202",1)g.util.addLabelStrokeHex(a.continKNum,"4c0202",1)g.util.addLabelStrokeHex(a.maxContinKNum
,"4c0202",1)g.util.addLabelStrokeHex(a.endTimerLab,"4c0202",1)g.util.addLabelStrokeHex(a.rankT,"4c0202",1)g.util.
addLabelStrokeHex(a.rankTReward,"4c0202",1)g.util.addLabelStrokeHex(a.rankTReward2,"4c0202",1)g.util.addLabelStrokeHex(a.
rankReward2,"4c0202",1)g.util.addLabelStrokeHex(a.rankReward,"4c0202",1)g.util.addLabelStrokeHex(a.rank,"4c0202",1)g.util.
addLabelStrokeHex(a.goldCostLab,"4c0202",1)g.util.addLabelStrokeHex(a.sResetNum,"4c0202",1)g.util.addLabelStrokeHex(a.
copperCostLab,"4c0202",1)g.util.addLabelStrokeHex(a.endTimerLab,"4c0202",1)g.util.addLabelStrokeHex(a.endLab,"4c0202",1)g.
util.addLabelStrokeHex(a.protectTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.lProtectTimeLab,"4c0202",1)g.util.
addLabelStrokeHex(a.fightCDLab,"4c0202",1)g.util.addLabelStrokeHex(a.lFightCDLab,"4c0202",1)g.util.addLabelStrokeHex(a.
recoverTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.lRecoverTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.sResetNum,"4c0202"
,1)a.endTimer=LessTimeLabelAdapter:new()a.endTimer:regInfo(a.endTimerLab,nil,nil,function()a:stageEndFunc()end)a.protectTimer
=LessTimeLabelAdapter:new()a.protectTimer:regInfo(a.protectTimeLab,nil,nil,function()a.protectTimeLab:setVisible(false)end)a.
fightCDTimer=LessTimeLabelAdapter:new()a.fightCDTimer:regInfo(a.fightCDLab,nil,nil,function()a.fightCDLab:setVisible(false)
end)a.recoverTimer=LessTimeLabelAdapter:new()a.recoverTimer:regInfo(a.recoverTimeLab,nil,nil,function()a.recoverTimeLab:
setVisible(false)end)local j=g.config.visibleSize a.playerLV:setDirection(SCROLLVIEW_DIR_VERTICAL)a.playerLV:setTouchEnabled(
true)a.playerLV:setBounceEnabled(false)if g.layerManager.is_need_selfAdaptation_bg then local k=g.config.fixSize.width local
l=k*g.layerManager.selfAdaptation_scaleX a.playerLV:setSize(CCSize(l,g.config.fixSize.height+80))a.playerLV:setPositionX((k-l
)*.5)else a.playerLV:setSize(CCSize(g.config.fixSize.width,j.height+80))end a.playerLVA=ListViewWithBaseCellAdapter:new()a.
playerLVA:regUI(a.playerLV,ArenaCsPlayerItem,174,0,1)a.playerLVA:regCellCreater(a._createListViewCell,a)a.playerLVA:
setCellExtraRect(200)a.playerLVA:setBoundariesGap(433,0)a.msgLV:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_MOVED
then if a.msgLV:getScrollToPercentVertical()<100 then a.autoMove=false else a.autoMove=true end end end)a.msgLV:setDirection(
SCROLLVIEW_DIR_VERTICAL)a.msgLV:setTouchEnabled(true)a.msgLV:setBounceEnabled(false)a.msgLVA=ListViewWithBaseCellAdapter:new(
)a.msgLVA:regUI(a.msgLV,ArenaCsMsgItem,40,0,1,410,0)local m if ArenaCsProxy.bPassFight==1 then m=true else m=false end a.
passFightBox:setSelectedState(m)local n=function(a,b)if b==CHECKBOX_STATE_EVENT_SELECTED then ArenaCsProxy.bPassFight=1 else
ArenaCsProxy.bPassFight=0 end end a.passFightBox:addEventListenerCheckBox(n)end function setDataToUI(a)local b=ArenaCsData.
_configData if not b or not ArenaCsProxy._mainData then return end local c=function()if not tolua.isnull(a.barrageBtn)then a.barrageBtn:setTouchEnabled(true)end g.backKeyManager:
continue()end BarrageProxy:enterRoom(ArenaCsProxy._mainData.chat_room_id,c)local d=ArenaCsData.attack_end_time-g.timeManager:
getServerTime()a.endTimer:setLessTime(d)a:setRecoverTimer{data=ArenaCsProxy._tmpData.recoverTime}a.copperCostLab:setText(
string.format(lang"arenaCs_4",b.silver_reset_cost[1][2]/10000))a.goldCostLab:setText(b.gold_reset_cost[1][2])a:
onRefreshMyInfo()a.sResetNum:setText(string.format(lang"arenaCs_5",b.silver_reset_cost[1][1]-ArenaCsProxy._mainData.
silver_reset_num))a.reportRedP:setVisible(ArenaCsData.bDefeat)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.msgLVA:resetData(ArenaCsProxy._msgData)a:setRankAndRewardData()local e=
ArenaCsProxy._mainData.playerData or{}a.LVSize=a.playerLV:getSize()local f=math.max(1,#e*174+607-a.LVSize.height)local h=function(b,c)if c==
SCROLLVIEW_EVENT_SCROLL_TO_TOP then a:playFirstVoice()end end local i=function(...)a.playerLVA:regScorllViewEventCb(h)a:
regNote()a:sceneReady()end a.playerLVA:setDataAndJumpToPercent(e,((tonumber(ArenaCsProxy._mainData.myTablePos)or 1)*174-174)/f*100,i)end
function createTabEvent(a)local b={}b.Button_back=function()ArenaCsProxy:sendLeaveWorldArena()end b.Button_formation=function
()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_rankList=function()g.moduleManager.open(g.panelNameConst.
ranklistPanel,{g.ranklistConst.ARENACS})end b.Button_rewardPreview=function()g.moduleManager.open(g.panelNameConst.
arenaCsRewardPrePanel)end b.Button_add=function()if ArenaCsProxy._mainData.buy_atk_num<ArenaCsData._configData.buy_num[1][1]
then g.moduleManager.open(g.panelNameConst.arenaCsBuyNumPanel)else g.alertSuspend:showAlert(lang"arenaCs_6")end end b.
Button_report=function()ArenaCsData.bDefeat=false a.reportRedP:setVisible(false)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,isAct=true})g.moduleManager.open(g.
panelNameConst.arenaCsReportPanel)end b.Button_introduction=function()g.moduleManager.open(g.panelNameConst.
imageIntroductionPanel,1)end b.Button_barrage=function()g.moduleManager.open(g.panelNameConst.barragePanel)end b.
Button_gold_reset=function()ArenaCsProxy:sendReset"gold"end b.Button_copper_reset=function()ArenaCsProxy:sendReset"copper"end
return b end function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_formation=g.
soundConst.SOUND_UI_NORMAL_CLICK b.Button_rankList=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_rewardPreview=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_report=g.soundConst.SOUND_TASK b.
Button_introduction=g.soundConst.SOUND_TASK b.Button_barrage=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gold_reset=g.
soundConst.SOUND_UI_NORMAL_CLICK b.Button_copper_reset=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function loadRes(a)g.
assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,
WOMAN_ENTRY_DOWN_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))g.assetManager:loadRes(string.
format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))g.assetManager:
loadRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))g.
assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI4_ARM)
)end function removeRes(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))g.assetManager:
removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,
MAN_ENTRY_UP_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))g.assetManager:removeRes(string.
format("%s%s",ARM_PATH2,LONG_BG_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))g.assetManager:
removeRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))g.
assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI4_ARM))end function regNote(a)regNotification(g.noteConst.
ARENACS_ATTACK_NUM_CHANGED,a.onAttackNumChg,a)regNotification(g.noteConst.ARENACS_MYINFO_CHANGED,a.onRefreshMyInfo,a
)regNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED,a.onRefreshPlayerList,a)regNotification(g.noteConst.ARENACS_ON_RESET,
a.onReset,a)regNotification(g.noteConst.ARENACS_SRESET_NUM_CHANGED,a.onResetNumChg,a)regNotification(g.noteConst.
ARENACS_EXCHANGE_PLAYER_MOTION,a.playExchangePlayerMotion,a)regNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,a.
setRecoverTimer,a)regNotification(g.noteConst.ARENACS_GET_MSG,a.onGetMsg,a)regNotification(g.noteConst.ARENACS_BE_DEFEATED,a.
onBeDefeated,a)end function removeNote(a)removeNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED,a)removeNotification(g.
noteConst.ARENACS_MYINFO_CHANGED,a)removeNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED,a)removeNotification(g.noteConst
.ARENACS_ON_RESET,a)removeNotification(g.noteConst.ARENACS_SRESET_NUM_CHANGED,a)removeNotification(g.noteConst.
ARENACS_EXCHANGE_PLAYER_MOTION,a)removeNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,a)removeNotification(g.noteConst.
ARENACS_GET_MSG,a)removeNotification(g.noteConst.ARENACS_BE_DEFEATED,a)end function onAttackNumChg(a)a.attackNum:setText(
ArenaCsProxy._mainData.atk_num)end function onRefreshMyInfo(a)local b=ArenaCsProxy._mainData local c=ArenaCsData._configData
local d a.attackNum:setText(b.atk_num)a.kNum:setText(b.kill_num)a.continKNum:setText(b.cur_conti_num)a.maxContinKNum:setText(
b.max_conti_num)local e=g.timeManager:getServerTime()d=b.last_attack_time+c.attack_cd-e if d<=0 then a.fightCDLab:setVisible(
false)else a.fightCDLab:setVisible(true)a.fightCDTimer:setLessTime(d)end d=b.last_attack_time+c.protect_time-e if d<=0 then a
.protectTimeLab:setVisible(false)else a.protectTimeLab:setVisible(true)a.protectTimer:setLessTime(d)end end function
onRefreshPlayerList(a)a:setRankAndRewardData()local b=ArenaCsProxy._mainData.playerData local c=#b*174+607-a.LVSize.height a.
playerLVA:setDataAndJumpToPercent(b,(ArenaCsProxy._mainData.myTablePos*174-174)/c*100)end function onReset(a,b)local c=
ArenaCsProxy._mainData g.alertSuspend:showAlert(lang"arenaCs_7")AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)a.
sResetNum:setText(string.format(lang"arenaCs_5",ArenaCsData._configData.silver_reset_cost[1][1]-c.silver_reset_num))if c.myTablePos then a.playerLVA:changeDataAtIndex(c.myTablePos,b.data)end end function onResetNumChg(a,b)a.sResetNum:setText(string.format(lang
"arenaCs_5",ArenaCsData._configData.silver_reset_cost[1][1]-ArenaCsProxy._mainData.silver_reset_num))end function
playExchangePlayerMotion(a,b)a.motionTouchPanel1:setTouchEnabled(false)a.motionTouchPanel2:setTouchEnabled(false)oldUtid=b
and b.data and b.data.utid local c=a.playerLVA and a.playerLVA:getCellByIndex(ArenaCsProxy._mainData.myTablePos)if c and
oldUtid then c:playPlayerChangeTX(oldUtid)end end function setRecoverTimer(a,b)local c=b.data if c==0 then a.recoverTimeLab:
setVisible(false)else a.recoverTimeLab:setVisible(true)end a.recoverTimer:setLessTime(c)end function onGetMsg(a,b)a.msgLVA:
resetData(ArenaCsProxy._msgData)if a.autoMove==true then a.msgLVA:scrollToPercent(100,.5,false)end end function onBeDefeated(
a,b)a.reportRedP:setVisible(true)end _B(_M,"playFirstVoice",5506)function setRankAndRewardData(a)local md=ArenaCsProxy._mainData local mp=md and md.myTablePos and md.playerData and md.playerData[md.myTablePos]if not mp then return end local b=mp.pos local c=ArenaCsData._configData.pos_rank_reward local d,e,f d,e=
ArenaCsProxy:getRewardByRank(b,c)if d==1 then f=e else f=c[d-1]end a.rank:setText(b)a.rankReward:setText(g.util.
dealNumToWanStr(g.priceIconFactory:getIconNumByType(e[2][1],e[2][3])))a.rankReward2:setText(g.util.dealNumToWanStr(g.
priceIconFactory:getIconNumByType(e[3][1],e[3][3])))a.rankT:setText(f[1])a.rankTReward:setText(g.util.dealNumToWanStr(g.
priceIconFactory:getIconNumByType(f[2][1],f[2][3])))a.rankTReward2:setText(g.util.dealNumToWanStr(g.priceIconFactory:
getIconNumByType(f[3][1],f[3][3])))end _B(_M,"stageEndFunc",2,"_createListViewCell",5979,"backScene",1203)function clear(a)a:
removeRes()a:removeNote()if a.endTimer~=nil then a.endTimer:dispose()a.endTimer=nil end if a.protectTimer~=nil then a.
protectTimer:dispose()a.protectTimer=nil end if a.fightCDTimer~=nil then a.fightCDTimer:dispose()a.fightCDTimer=nil end if a.
recoverTimer~=nil then a.recoverTimer:dispose()a.recoverTimer=nil end BarrageProxy:leaveRoom()a.panel:
removeFromParentAndCleanup(true)a.panel=nil super.clear(a)end function getName(a)return g.sceneNameConst.arenaCsMainScene end
end)_R("game/modules/arenaCs/ArenaCsMsgItem",function(...)module(...,_SU"BaseListViewCell",_PS)RichTextConst=g.richTextConst
function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_world_arena_msg")a:addChild(a.panel)end function setData(a,b,c)
super.setData(a,b,c)local d=g.databaseManager.heroReader:getRowById(b.attack_utid).init_quality local e=g.databaseManager.
heroReader:getRowById(b.defend_utid).init_quality local f local h={}local i if b.res==1 then i=string.format(lang("arenaCs_8"
),g.qualityColourConst.getColorStrByQid(d),b.attack_uname,g.qualityColourConst.getColorStrByQid(e),b.defend_uname,b.rank)h=g.
richTextUtil:hypertextToTable(i)else i=string.format(lang("arenaCs_9"),g.qualityColourConst.getColorStrByQid(d),b.
attack_uname,g.qualityColourConst.getColorStrByQid(e),b.defend_uname,b.rank)h=g.richTextUtil:hypertextToTable(i)end local j={
fontSize=20,color=ccc3(0xff,0xf8,0xd0)}local ps=a.panel:getSize()local pw=(ps and ps.width and ps.width>100)and ps.width or 400 a.msgText=g.richTextUtil:createRichTextFromTable(h,CCSize(pw,38),j)a.msgText:setAnchorPoint(ccp(
0,0.5))a.panel:addChild(a.msgText)a.msgText:setPosition(ccp(0,20))end function clearData(a)if a.msgText then a.msgText:
removeFromParentAndCleanup(true)a.msgText=nil end super.clearData(a)end _B(_M,"dispose",224)end)_R(
"game/modules/arenaCs/ArenaCsPlayerItem",function()return function(...)module(...,seeall("ui.BaseListViewCell"),package.
seeall)UIEffectUtil=require("ui.UIEffectUtil")ArenaCsProxy=require("game.modules.arenaCs.ArenaCsProxy"):ins()
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")FRAME_RATE=UIEffectUtil.FrameRate TX_SCALE=0.4
WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"
MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"EFFECT_TB={TAI_ARM1="dianfengduijueTX_longBG",TAI_ARM2="dianfengduijueTX_tai1",
TAI_ARM3="dianfengduijueTX_tai2",TAI_ARM4="dianfengduijueTX_tai4",TAI_ARM5="dianfengduijueTX_tai3",}POSCONST={playerComp={{x=
543,y=48},{x=898,y=48},{x=740,y=180},},flagComp={{x=550,y=60},{x=905,y=60}},effectComp={{x=568,y=304},{x=568,y=87}},dialogLab
={{x=110,y=40},{x=-110,y=40}},dialogImg={{x=-110,y=-40},{x=110,y=-40}},dialogPnl={{x=297,y=183},{x=-110,y=183}}}CONFIG={
dialogTime=2}function ctor(self,options)super.ctor(self,options)self:initPanel()self:addChild(self.panel)local scalex=1 if(g.
layerManager.is_need_selfAdaptation_bg)then local size=g.config.designSize local width=size.width*g.layerManager.
selfAdaptation_scaleX self:setSize(CCSize(width,174))scalex=g.layerManager.selfAdaptation_scaleX else self:setSize(CCSize(g.
config.fixSize.width,174))end self.panel:setScaleX(scalex)self.nameLab=self.panel:getUIByName("Label_name")self.ZDLPnl=self.
panel:getUIByName("Panel_ZDL")self.hpProBar=self.panel:getUIByName("ProgressBar_hp")self.serverNameLab=self.panel:
getUIByName("Label_serverName")self.myselfImg=self.panel:getUIByName("Image_myself")self.bg1=self.panel:getUIByName(
"Image_bg1")self.bg2=self.panel:getUIByName("Image_bg2")self.playerComp=self.panel:getUIByName("Panel_playerComp")self.
playerArmaComp=self.panel:getUIByName("Panel_playerArma")self.dialogLab=self.panel:getUIByName("Label_dialog")self.dialogImg=
self.panel:getUIByName("Image_dialogBg")self.dialogPnl=self.panel:getUIByName("Panel_dialog")self.dialogPnl:setVisible(false)
self.checkBtn=self.panel:getUIByName("Button_check")self:initRankLab()self:addFlag()self.ZDLLab=g.baseNumberImage:new(g.
numberImageConst.VIP_TYPE,-2)self.ZDLPnl:addChild(self.ZDLLab)g.util.addLabelStrokeHex(self.nameLab,"000000",1)g.util.
addLabelStrokeHex(self.serverNameLab,"000000",1)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(
self:createTabSound())end function createTabEvent(self)local tb={}tb["Button_check"]=function()ArenaCsProxy:
sendGetOtherPositionInfo(self.data.server_id,self.data.pid)end return tb end function createTabSound(self)local tb={}tb[
"Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tb end function initPanel(self)self.panel=g.baseJsonUI:new(
"UI_world_arena_playerItem")end function initRankLab(self)self.rankLab=self.panel:getUIByName("Label_rank")end function
setRankData(self,pos)self.rankLab:setText(pos)end function setData(self,data,index)super.setData(self,data,index)self.index=
index self.isShow=true local pos self.bg2:setVisible(false)self.bg1:loadTexture(string.format("%sarenaCs/arenaCs_bg%d.jpg",g.
resPathConst.UiSource,index))if self.armature then self.armature:dispose()if self.armature:getParent()then self.armature:
removeFromParentAndCleanup(true)end self.armature=nil end self:setZOrder(index)if index>1 then pos=POSCONST.flagComp[index%2+
1]if index%4<=1 then self.hongFlag:setVisible(true)self.huangFlag:setVisible(false)self.hongFlag:setPosition(ccp(pos.x,pos.y)
)else self.hongFlag:setVisible(false)self.huangFlag:setVisible(true)self.huangFlag:setPosition(ccp(pos.x,pos.y))end else self
.hongFlag:setVisible(false)self.huangFlag:setVisible(false)end local eData={}eData.type=g.modelConst.MT_NORMALEFFECT if index
<4 then eData.motion_id=EFFECT_TB["TAI_ARM"..index]else local t_num=(index-4)%2+4 eData.motion_id=EFFECT_TB["TAI_ARM"..t_num]
end self.EffectArm=g.actionDisplayManager:creatActionSprite(eData)if index==1 then pos=POSCONST.effectComp[1]else pos=
POSCONST.effectComp[2]end self.EffectArm:setPosition(ccp(pos.x,pos.y))self.bg1:addNode(self.EffectArm)self.EffectArm:play()if
data.isEmpty==true then self.playerComp:setVisible(false)else self.playerComp:setVisible(true)local quality=g.databaseManager
.heroReader:getRowById(data.utid).init_quality self:setRankData(data.pos)self.hpProBar:setPercent(data.hp_percent/100)self.
nameLab:setText(data.uname)self.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(quality)))self.serverNameLab:
setText(data.server_name)self.ZDLLab:setText(data.fight_force)if index==1 then pos=POSCONST.playerComp[3]else pos=POSCONST.
playerComp[index%2+1]end self.playerComp:setPosition(ccp(pos.x,pos.y))if data.self==1 then self.myselfImg:setVisible(true)
self.checkBtn:setVisible(false)else self.myselfImg:setVisible(false)self.checkBtn:setVisible(true)end local t_data=g.
databaseManager.heroReader:getInfoById(data.utid)local dress=tonumber(data.dress)local record=(dress and dress>0)and g.
databaseManager.fashionReader:getRowById(dress)or nil local motion_id=(record and record["model"]and record["model"][t_data.
sex])or t_data.motion_id self:addArmature(motion_id,t_data)self.playerComp:addTouchEventListener(function(sender,eventType)if
eventType==TOUCH_EVENT_BEGAN then self.playerArmaComp:setScale(1.1)AudioEngine.playEffectByID(g.soundConst.
SOUND_CHAT_SEND_BTN)elseif eventType==TOUCH_EVENT_ENDED then self.playerArmaComp:setScale(1)ArenaCsProxy:sendAttack(data)
elseif eventType==TOUCH_EVENT_CANCELED then self.playerArmaComp:setScale(1)end end)end end function playDialog(self,text)data
=self.data index=self.index local LabPos=POSCONST.dialogLab[index%2+1]local ImgPos=POSCONST.dialogImg[index%2+1]local pnlPos=
POSCONST.dialogPnl[index%2+1]self.dialogLab:setPosition(ccp(LabPos.x,LabPos.y))self.dialogImg:setPosition(ccp(ImgPos.x,ImgPos
.y))self.dialogPnl:setPosition(ccp(pnlPos.x,pnlPos.y))if index%2==0 then self.dialogImg:setFlipX(false)self.dialogImg:
setAnchorPoint(ccp(0,0))else self.dialogImg:setFlipX(true)self.dialogImg:setAnchorPoint(ccp(1,0))end self.dialogLab:setText(
text)self.dialogPnl:setVisible(true)self.dialogPnl:setScale(0.7)local arr=CCArray:create()local MotionFunc,t_motion t_motion=
CCScaleTo:create(12/FRAME_RATE,1.1)arr:addObject(t_motion)t_motion=CCScaleTo:create(8/FRAME_RATE,1)arr:addObject(t_motion)
t_motion=CCDelayTime:create(CONFIG.dialogTime)arr:addObject(t_motion)MotionFunc=function()self.dialogPnl:setVisible(false)end
t_motion=CCCallFunc:create(MotionFunc)arr:addObject(t_motion)self.dialogPnl:runAction(CCSequence:create(arr))end function
addArmature(self,motion_id,heroData)local data={type=g.modelConst.MT_NPC,motion_id=motion_id,npcData={},is_scale=heroData.
is_scale}self.armature=g.actionDisplayManager:getActionSprite(data)self.armature:setScaleX(-1)self.playerArmaComp:addNode(
self.armature,1)end function playPlayerChangeTX(self,oldHeroUtid)self.armature:setVisible(false)self.oldArmaComp=Layout:
create()self.playerArmaComp:addChild(self.oldArmaComp)local t_data=g.databaseManager.heroReader:getInfoById(self.data.utid)
t_oldData=g.databaseManager.heroReader:getInfoById(oldHeroUtid)local dress=1 local record=g.databaseManager.fashionReader:
getRowById(dress)local motion_id=(record and record["model"]and record["model"][t_oldData.sex])or t_oldData.motion_id local
spriteData={type=g.modelConst.MT_NPC,motion_id=motion_id,npcData={},is_scale=t_oldData.is_scale}self.oldArmature=g.
actionDisplayManager:getActionSprite(spriteData)self.oldArmature:setScaleX(-1)self.oldArmaComp:addNode(self.oldArmature)local
defeatedImg=ImageView:create()defeatedImg:loadTexture(string.format("%sicon/public_icon_defeated.png",g.resPathConst.
PublicSource))defeatedImg:setPosition(ccp(0,50))self.oldArmaComp:addChild(defeatedImg)defeatedImg:setScale(4)defeatedImg:
runAction(CCScaleTo:create(6/FRAME_RATE,1))AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_DEFEATED)local showSound=1 if
t_data.spine_id==1 then showSound=g.soundConst.SOUND_ARENA_MAN_POSUP UIEffectUtil:playArmatureOnce(MAN_ENTRY_UP_ARM,nil,ccp(0
,0),25,self.playerArmaComp,2,nil,nil,nil,-TX_SCALE,TX_SCALE)UIEffectUtil:playArmatureOnce(MAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,
self.playerArmaComp,0,nil,nil,nil,-TX_SCALE,TX_SCALE)else showSound=g.soundConst.SOUND_ARENA_WOMAN_POSUP UIEffectUtil:
playArmatureOnce(WOMAN_ENTRY_UP_ARM,nil,ccp(0,0),25,self.playerArmaComp,2,nil,nil,nil,-TX_SCALE,TX_SCALE)UIEffectUtil:
playArmatureOnce(WOMAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,self.playerArmaComp,0,nil,nil,nil,-TX_SCALE,TX_SCALE)end local callback
callback=function()AudioEngine.playEffectByID(showSound)end UIEffectUtil:delayDoCallback(self.panel,25,callback)callback=
function()self.oldArmature:setGray()self.oldArmature:stop()end UIEffectUtil:delayDoCallback(self.panel,8,callback)callback=
function()if self.oldArmaComp then local bezier=ccBezierConfig()bezier.controlPoint_1=ccp(-250,500)bezier.controlPoint_2=ccp(
-750,500)bezier.endPosition=ccp(-1000,0)local action1=CCBezierBy:create(28/FRAME_RATE,bezier)local action2=CCRotateBy:create(
28/FRAME_RATE,-360)self.oldArmaComp:runAction(CCSpawn:createWithTwoActions(action1,action2))end end UIEffectUtil:
delayDoCallback(self.panel,29,callback)callback=function()if self.oldArmaComp then self.oldArmature:dispose()if self.
oldArmaComp:getParent()then self.oldArmaComp:removeFromParentAndCleanup(true)end self.oldArmaComp=nil self.oldArmature=nil
end end UIEffectUtil:delayDoCallback(self.panel,58,callback)callback=function()self.armature:setVisible(true)self.armature:
setCallBack(function()self.armature:setCallBack()self.armature:playArmature(g.fightConst.STAND_)end)self.armature:
playArmature(g.fightConst.ENTRY_)end UIEffectUtil:delayDoCallback(self.panel,25,callback)end function addFlag(self)self.
hongFlag=EffectSpineSprite:new("qizi_hong","qizi_hong")self.bg1:addChild(self.hongFlag)self.hongFlag:playAnimation("NORMAL",
true)self.huangFlag=EffectSpineSprite:new("qizi_huang","qizi_huang")self.bg1:addChild(self.huangFlag)self.huangFlag:
playAnimation("NORMAL",true)end function clearData(self)self.isShow=false if self.oldArmaComp then self.oldArmature:dispose()
if self.oldArmaComp:getParent()then self.oldArmaComp:removeFromParentAndCleanup(true)end self.oldArmaComp=nil self.
oldArmature=nil end if self.EffectArm then self.EffectArm:removeFromParentAndCleanup(true)self.EffectArm=nil end super.
clearData(self)end function dispose(self)if self.oldArmature then self.oldArmature:dispose()self.oldArmature=nil end if self.
armature then self.armature:dispose()self.armature=nil end if self.hongFlag then self.hongFlag:dispose()self.hongFlag=nil end
if self.huangFlag then self.huangFlag:dispose()self.huangFlag=nil end super.dispose(self)end end end,true)_R(
"game/modules/arenaCs/ArenaCsProxy",function()return function(...)module(...,seeall("core.BaseProxy"),package.seeall)
ArenaCsData=g.mainData.arenaCsData CopyAccountDto=require("game.struct.copy.CopyAccountDto")BarrageProxy=require(
"game.modules.barrage.BarrageProxy"):ins()FightProxy=require("game.battle.fight.FightProxy"):ins()FormationProxy=require(
"game.modules.formation.FormationProxy"):ins()HeroFormationInfo=require("game.struct.heroOther.HeroFormationInfo")STATE_TO_UI
={signup=g.sceneNameConst.arenaCsApplyScene,range_room=g.sceneNameConst.arenaCsApplyScene,attack=g.sceneNameConst.
arenaCsMainScene,before_reward=g.sceneNameConst.arenaCsCheckScene,reward=g.sceneNameConst.arenaCsCheckScene,}MAX_MSG=50
function ins(self)_ins=_ins or self:new()return _ins;end function ctor(self)super.ctor(self)self.openTwo=false self._msgData=
{}self._tmpData={}self.bPassFight=0 end function essentialData(self)return{}end function _isModuleRequestRepeat(self)return
true end function _moduleRequestMethodName(self)return g.netConst.CS_ARENACS_GET_BASE_INFO end function enterArenaCs(self,
bEnter)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_73,true)then if false then g.alertSuspend:showAlert(
lang("arenaCs_12"))else local callback=function(...)local mainData=self._mainData if mainData.ret=="not_enough"then g.
alertSuspend:showAlert(lang("arenaCs_13"))elseif mainData.stage=="before_signup"then g.alertSuspend:showAlert(lang(
"arenaCs_14"))elseif mainData.stage=="stage_error"then g.alertSuspend:showAlert(lang("arenaCs_15"))elseif mainData.stage~=
"signup"and ArenaCsData.signup_time==0 then g.alertSuspend:showAlert(lang("arenaCs_16"))elseif g.mainData.userdata.level<
ArenaCsData._configData.need_level then g.alertSuspend:showAlert(lang("arenaCs_17"))else local sceneName=STATE_TO_UI[self.
_mainData.stage]if sceneName then g.moduleManager.open(sceneName,nil,true)else g.alertSuspend:showAlert(lang("arenaCs_18"))
end end end self:checkDataAvialable(callback)end end end function setFake(self,ret)local unRealTime=g.timeManager:
getServerTime()self.fakeRet=ret or{ret="ok",stage="attack",team_id=10,room_id=10,pid=123456,signup_time=unRealTime,signup_num
=100,period_bgn_time=unRealTime-10,period_end_time=unRealTime+3*60,signup_bgn_time=unRealTime,auto_signup_bgn_time=unRealTime
+1*60,fetch_reward_time=0,signup_end_time=unRealTime+1*60+10,attack_bgn_time=unRealTime+1.5*60,attack_end_time=unRealTime+2*
60,reward_bgn_time=unRealTime+2.5*60,reward_end_time=unRealTime+3*60,cd_duration_before_end=0,extra={last_recover_time=
unRealTime-10,last_silver_reset_time=unRealTime-10,update_fmt_time=1477540072,atk_num=6,buy_atk_num=6,silver_reset_num=1,
gold_reset_num=1,chat_room_id=10,kill_num=10,cur_conti_num=10,max_conti_num=10,last_attack_time=1479716013,topPlayer={},
player={["1"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,
hp_percent=10000,protect_time=10,self=1,},["2"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,
level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0,},["103"]={server_id=10,server_name="haha",pid=123,
utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0,},["104"]={server_id
=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time
=10,self=0,},["105"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=
123,hp_percent=10000,protect_time=10,self=0,},["106"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",
htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0,},},topPlayer={["1"]={server_id=10,server_name=
"haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0,},[
"2"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=
10000,protect_time=10,self=0,},["3"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=
1,fight_force=123,hp_percent=10000,protect_time=10,self=0,}}}}end function parseData(self,ret)if self.fakeRet then ret=self.
fakeRet end self.fakeRet=nil if ret.stage=="auto_signup"then ret.stage="range_room"elseif ret.stage=="reward"or ret.stage==
"before_reward"then if ret.extra.player==nil then ret.stage="stage_error"end end local configData=ArenaCsData._configData
ArenaCsData:setBaseData(ret)self._mainData=ret local extraData=self._mainData.extra self._mainData.extra=nil local player=
extraData.player extraData.player=nil local topPlayer=extraData.topPlayer extraData.topPlayer=nil for k,v in pairs(extraData)
do self._mainData[k]=v end if player then self:processPlayerList(player,topPlayer)end if self._mainData.stage=="attack"and
ArenaCsData.signup_time~=0 then local now=g.timeManager:getServerTime()if self._mainData.atk_num<configData.upper_limit then
local recoverTime=self:getAtkRecoveryTime(self._mainData.last_recover_time)local gap=now-self._mainData.last_recover_time
local leftTime=math.max(0,recoverTime-gap)self._attackNumTimer=g.timerManager:addTimer(leftTime,nil,function()self:
normalAtkTimerFunc()end,1,nil,nil,0)self._tmpData.recoverTime=leftTime else self._tmpData.recoverTime=0 end if self._mainData
.silver_reset_num>0 then local recoverTime=configData.silver_reset_recover local gap=now-self._mainData.
last_silver_reset_time self._sResetNumTimer=g.timerManager:addTimer(recoverTime-gap,nil,function()self:normalSResetTimerFunc(
)end,1,nil,nil,0)end g.network:regPushCallback(g.netConst.SC_ARENACS_SEND_MSG,function(ret)self:onGetMsg(ret)end)end end
function sendSignUp(self)if ArenaCsData.signup_time~=0 then g.alertSuspend:showAlert(lang("arenaCs_19"))elseif ArenaCsData:
getNowStage()~="signup"then g.alertSuspend:showAlert(lang("arenaCs_20"))else g.network:sendMsg(g.netConst.CS_ARENACS_SIGN_UP,
function(ret,args)self:onSignUp(ret)end,{})end end function onSignUp(self,ret)self._mainData.signup_num=self._mainData.
signup_num+1 ArenaCsData:setSignupTime(ret)g.alertSuspend:showAlert(lang("arenaCs_21"))AudioEngine.playEffectByID(g.
soundConst.SOUND_ARENACS_SIGNUP)sendNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED)end function sendUpdateFmt(self)if
self:getRefreshFMTCD()>0 then g.alertSuspend:showAlert(lang("arenaCs_22"))elseif ArenaCsData:getNowStage()~="signup"then g.
alertSuspend:showAlert(lang("arenaCs_23"))else g.network:sendMsg(g.netConst.CS_ARENACS_UPDATE_FMT,function(ret,args)self:
onUpdateFmt(ret)end,{})end end function onUpdateFmt(self,ret)self._mainData.update_fmt_time=ret g.alertSuspend:showAlert(
lang("arenaCs_24"))sendNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED)end function sendAttack(self,data)if ArenaCsData:
getNowStage()~="attack"then g.alertSuspend:showAlert(lang("arenaCs_25"))elseif g.timeManager:getServerTime()<data.
protect_time then g.alertSuspend:showAlert(lang("arenaCs_26"))elseif data.b_canAttack~=true then g.alertSuspend:showAlert(
lang("arenaCs_27"))elseif data.self==1 then g.alertSuspend:showAlert(lang("arenaCs_28"))elseif self:getAttackCD()~=0 then g.
alertSuspend:showAlert(lang("arenaCs_29"))elseif self._mainData.atk_num==0 then g.alertSuspend:showAlert(lang("arenaCs_30"))
else g.network:sendMsg(g.netConst.CS_ARENACS_ATTACK,function(ret,args)self:onAttack(ret,data)end,{data.server_id,data.pid,
self.bPassFight})end end function onAttack(self,ret,data)if ret.ret=="ok"then local mainData=self._mainData local myData=(self._mainData.myTablePos and self._mainData.playerData and self._mainData.playerData[self._mainData.myTablePos])or{pos=1}local oldData={pos=myData.pos,cur_conti_num=self._mainData.cur_conti_num,}
mainData.last_recover_time=ret.last_recover_time self:setAtkCount(ret.atk_num)if self.bPassFight==1 then local ud=g.mainData.userdata local mh=g.mainData.herosData and g.mainData.herosData:getMajorHeroInfo()local myFightData={myInfo={name=myData.uname or ud.uname or"",quality=myData.quality or(mh and mh:getQuality())or 4,fc=myData.fight_force or ud.fight_force or 0,htid=ud.utid or 1,dress_id=myData.dress_id or ud.dress_id or 0,},oppoInfo={name=(data and data.uname)or"",quality=(data and data.quality)or 4,fc=(data and data.fight_force)or 0,htid=(data and data.utid)or 1,dress_id=(data and data.dress_id)or 0,},}local bRes=1 if ret.result==0 or ret.result==false or ret.appraisal=="E"or ret.appraisal=="F"then bRes=0 end self:fightEndProcess(bRes,ret,myFightData,oldData,true)else BarrageProxy:showBarrageLayer(false)FightProxy:decodeFightReport(ret.fightRet)FightProxy:
setFightOperateType({1})local fightInfo=FightProxy:getUserInfo()local myInfo=fightInfo["1"]local oppoInfo=fightInfo["2"]local
myFightData={myInfo={name=myInfo.uname,quality=myInfo.quality,fc=myInfo.fight_force,htid=g.mainData.userdata.utid,dress_id=
myInfo.dress_id,},oppoInfo={name=oppoInfo.uname,quality=oppoInfo.quality,fc=oppoInfo.fight_force,htid=data.utid,dress_id=
oppoInfo.dress_id,},}self._mainData.battleCB=function(battleRes)self:fightEndProcess(battleRes,ret,myFightData,oldData,false)end g.
battleManager:creatFight(g.fightConst.ARENA_CS_FIGHT,myFightData)end elseif ret.ret=="out_range"then g.alertSuspend:
showAlert(lang("arenaCs_31"))self:processPlayerList(ret.player,ret.topPlayer)sendNotification(g.noteConst.
ARENACS_PLAYERLIST_CHANGED)elseif ret.ret=="protect"then g.alertSuspend:showAlert(lang("arenaCs_32"))end end function
fightEndProcess(self,battleRes,ret,fightData,oldData,isSkip)if type(ret)~="table"then return end local mainData=self._mainData mainData.kill_num=ret.kill_num or mainData.kill_num mainData.
cur_conti_num=ret.cur_conti_num or 0 mainData.max_conti_num=ret.max_conti_num or mainData.max_conti_num mainData.last_attack_time=ret.last_attack_time or mainData.last_attack_time self:
processPlayerList(ret.player,ret.topPlayer)local myData=(self._mainData.myTablePos and self._mainData.playerData and self._mainData.playerData[self._mainData.myTablePos])or{pos=(oldData and oldData.pos)or 1}local rewardData=
ret.reward or{}if rewardData.lose_reward then g.rewardManager:addRewardsByFixTb(rewardData.lose_reward,false)end if rewardData.
win_reward then g.rewardManager:addRewardsByFixTb(rewardData.win_reward,false)end if rewardData.conti_reward then g.
rewardManager:addRewardsByFixTb(rewardData.conti_reward,false)end if rewardData.terminal_conti_reward then g.rewardManager:
addRewardsByFixTb(rewardData.terminal_conti_reward,false)end sendNotification(g.noteConst.ARENACS_MYINFO_CHANGED
)sendNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED)local dto=CopyAccountDto:new()dto.type=CopyAccountDto.TYPE_ARENACS
local oppoUtid=(fightData and fightData.oppoInfo and fightData.oppoInfo.htid)or 1 dto.myInfo=fightData and fightData.myInfo dto.friendInfo=fightData and fightData.oppoInfo dto.fightReportId=ret
.brid dto.fightReport=ret.fightRet dto.fightResultHtmlArr={}local t_CBData={}t_CBData.oldRank=(oldData and oldData.pos)or myData.pos t_CBData.rank=
myData.pos if battleRes==1 then dto.resource=rewardData.win_reward t_CBData.continNum=self._mainData.cur_conti_num t_CBData.
reward=rewardData.conti_reward t_CBData.recover_rate=ret.recover_rate or 0 dto.backCb=function()if not isSkip then g.moduleManager.backScene()end if(
t_CBData.oldRank-t_CBData.rank)>0 then sendNotification(g.noteConst.ARENACS_EXCHANGE_PLAYER_MOTION,{utid=oppoUtid})end if
t_CBData.reward then require("game.modules.arenaCs.ArenaCsRankUpUI"):new(t_CBData)end end dto.fightResultHtmlArr[1]=string.
format(lang("arenaCs_33"),t_CBData.oldRank-t_CBData.rank)dto.fightResultHtmlArr[2]=string.format(lang("arenaCs_34"),t_CBData.
continNum)if t_CBData.recover_rate~=0 then dto.fightResultHtmlArr[3]=string.format(lang("arenaCs_35"),t_CBData.recover_rate)
end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=dto})else dto.resource=rewardData.lose_reward if isSkip then dto.backCb=function()end end dto.
fightResultHtmlArr[1]=string.format(lang("arenaCs_36"),t_CBData.rank)dto.fightResultHtmlArr[2]=string.format(lang(
"arenaCs_37"),(oldData and oldData.cur_conti_num)or 0)g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=dto})end end function
fightDataProcess(self,ret)end function sendBuyAtkNum(self,num)if ArenaCsData:getNowStage()~="attack"then g.alertSuspend:
showAlert(lang("arenaCs_38"))else local price_totle,bEnough=self:getPriceStatus(num)if not bEnough then g.alertSuspend:
showAlert(lang("arenaCs_39"))elseif num+self._mainData.buy_atk_num>ArenaCsData._configData.buy_num[1][1]then g.alertSuspend:
showAlert(lang("arenaCs_40"))else g.network:sendMsg(g.netConst.CS_ARENACS_BUY_ATK_NUM,function(ret,args)self:onBuyAtkNum(ret,
num)end,{num})end end end function onBuyAtkNum(self,ret,num)local buyCost=ArenaCsData._configData.buy_num[1][2]*num self:
setAtkCount(self._mainData.atk_num+num)self._mainData.buy_atk_num=self._mainData.buy_atk_num+num g.spendManager:spendByInfo(g
.priceTypeConst.GOLD,buyCost)g.alertSuspend:showAlert(lang("arenaCs_41"))AudioEngine.playEffectByID(g.soundConst.
SOUND_BUY_SUCCESS)sendNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED)end function sendReset(self,type)local userData=g.
mainData.userdata if ArenaCsData:getNowStage()~="attack"then g.alertSuspend:showAlert(lang("arenaCs_42"))return end if type==
"copper"then local silverCostConfig=ArenaCsData._configData.silver_reset_cost if self._mainData.silver_reset_num>=
silverCostConfig[1][1]then g.alertSuspend:showAlert(lang("arenaCs_43"))return elseif userData.copper<silverCostConfig[1][2]
then g.alertSuspend:showAlert(lang("arenaCs_44"))return end else local goldCostConfig=ArenaCsData._configData.gold_reset_cost
if self._mainData.gold_reset_num>=goldCostConfig[1][1]then g.alertSuspend:showAlert(lang("arenaCs_45"))return elseif userData
.gold<goldCostConfig[1][2]then g.alertSuspend:showAlert(lang("arenaCs_46"))return end end g.network:sendMsg(g.netConst.
CS_ARENACS_RESET,function(ret,args)self:onReset(ret,type)end,{type})end function onReset(self,ret,type)local mainData=self.
_mainData local userData=g.mainData.userdata if type=="copper"then local silverCostConfig=ArenaCsData._configData.
silver_reset_cost local silverCost=silverCostConfig[1][2]userData.copper=userData.copper-silverCost if mainData.
silver_reset_num==0 then self._mainData.last_silver_reset_time=g.timeManager:getServerTime()local recoverTime=ArenaCsData.
_configData.silver_reset_recover self._sResetNumTimer=g.timerManager:addTimer(recoverTime,nil,function()self:
normalSResetTimerFunc()end,1,nil,nil,0)end mainData.silver_reset_num=mainData.silver_reset_num+1 else local goldCostConfig=
ArenaCsData._configData.gold_reset_cost local goldCost=goldCostConfig[1][2]userData.gold=userData.gold-goldCost mainData.
gold_reset_num=mainData.gold_reset_num+1 end local myData=mainData.playerData[mainData.myTablePos]myData.hp_percent=10000
myData.fight_force=g.mainData.heroFormationData:getFc()g.alertSuspend:showAlert(lang("arenaCs_47"))sendNotification(g.
noteConst.ARENACS_ON_RESET,myData)end function sendGetRecordList(self,cb)g.network:sendMsg(g.netConst.
CS_ARENACS_GET_RECORD_LIST,function(ret,args)self:onGetRecordList(ret,cb)end,{})end function onGetRecordList(self,ret,cb)self
._reportData=ret cb()end function sendGetAccountData(self)g.network:sendMsg(g.netConst.CS_ARENACS_GET_ACCOUNT_DATA,function(
ret,args)self:onGetAccountData(ret)end,{})end function onGetAccountData(self,ret)local topList={}for k,v in pairs(ret.topList
)do topList[tonumber(k)]=v end ret.topList=topList local userData=g.mainData.userdata selfData=ret.self selfData.uname=
userData.uname selfData.dress=userData.dress_id selfData.utid=userData.utid selfData.kill_num=self._mainData.kill_num
selfData.max_conti_num=self._mainData.max_conti_num g.moduleManager.open(g.panelNameConst.arenaCsAccountPanel,ret)end
function sendLeaveWorldArena(self)g.network:sendMsg(g.netConst.CS_ARENACS_LEAVE_WORLD_ARENA,function(ret,args)self:
onLeaveWorldArena(ret)end,{})end function onLeaveWorldArena(self)g.network:removePushCallback(g.netConst.SC_ARENACS_SEND_MSG)
g.timerManager:removeTimer(self._attackNumTimer)self._attackNumTimer=nil g.timerManager:removeTimer(self._sResetNumTimer)self
._sResetNumTimer=nil g.moduleManager.backScene()if self.openTwo then g.moduleManager.backScene()self.openTwo=false end end
function openFetchRewardPanel(self)local stage=ArenaCsData:getNowStage()if stage=="before_reward"then g.alertSuspend:
showAlert(lang("arenaCs_48"))else if stage~="reward"then g.alertSuspend:showAlert(lang("arenaCs_49"))else g.moduleManager.
open(g.panelNameConst.arenaCsFetchRewardPanel)end end end function sendGetAllRank(self,cb)g.network:sendMsg(g.netConst.
CS_ARENACS_GET_ALL_RANK,function(ret,args)self:onGetAllRank(ret,cb)end,{})end function onGetAllRank(self,ret,cb)self.
_mainData.rankData=ret self:processRankRewardData(cb)end function processRankRewardData(self,cb)local rankData=self._mainData
.rankData local configData=ArenaCsData._configData local allRewardData={}local k local tab,tReward,rewardConfig tab={}tReward
={}tab.des=string.format(lang("arenaCs_50"),rankData.pos_rank)k,rewardConfig=self:getRewardByRank(rankData.pos_rank,
configData.pos_rank_reward)for i=2,#rewardConfig do table.insert(tReward,rewardConfig[i])end tab.reward=tReward allRewardData
[1]=tab tab={}tReward={}tab.des=string.format(lang("arenaCs_51"),rankData.kill_rank)k,rewardConfig=self:getRewardByRank(
rankData.kill_rank,configData.kill_rank_reward)for i=2,#rewardConfig do table.insert(tReward,rewardConfig[i])end tab.reward=
tReward allRewardData[2]=tab tab={}tReward={}tab.des=string.format(lang("arenaCs_52"),rankData.conti_rank)k,rewardConfig=self
:getRewardByRank(rankData.conti_rank,configData.conti_rank_reward)for i=2,#rewardConfig do table.insert(tReward,rewardConfig[
i])end tab.reward=tReward allRewardData[3]=tab self._tmpData.allRewardData=allRewardData cb()end function sendFetchReward(
self)g.network:sendMsg(g.netConst.CS_ARENACS_FETCH_REWARD,function(ret,args)self:onFetchReward(ret)end,{})end function
onFetchReward(self,ret)ArenaCsData.fetch_reward_time=ret sendNotification(g.noteConst.ARENACS_FETCH_REWARD)sendNotification(g
.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,isAct=true})local
allRewardData=self._tmpData.allRewardData local allReward={}for i=1,3 do for k,v in ipairs(allRewardData[i].reward)do table.
insert(allReward,v)end end local reward=g.util:mergeRewards(allReward)g.rewardManager:addRewardsByFixTb(reward,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,reward)end function sendGetOtherPositionInfo(self,serverId,pid)g.
network:sendMsg(g.netConst.CS_ARENACS_GET_FORMATION,function(ret,args)self:onGetOtherPositionInfo(ret,args)end,{serverId,pid}
)end function onGetOtherPositionInfo(self,ret,args)local heroFormationInfo=HeroFormationInfo:new()heroFormationInfo:init(ret)
FormationProxy.heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst.formationSceneOther,nil,true)end
function onGetMsg(self,ret)local msgTb=self._msgData if#msgTb>=MAX_MSG then table.remove(msgTb,1)end table.insert(msgTb,ret
)sendNotification(g.noteConst.ARENACS_GET_MSG)end function getRefreshFMTCD(self)local cd=self._mainData.update_fmt_time+
ArenaCsData._configData.update_cold_time-g.timeManager:getServerTime()if cd<0 then cd=0 end return cd end function
getAttackCD(self)local cd=self._mainData.last_attack_time+ArenaCsData._configData.attack_cd-g.timeManager:getServerTime()if
cd<0 then cd=0 end return cd end function processPlayerList(self,player,topPlayer)local tData for k,v in pairs(player)do v.
b_canAttack=true end for k,v in pairs(topPlayer)do v.b_canAttack=false end if not topPlayer["3"]then g.alertSuspend:
showAlert(lang("arenaCs_53"))end for i=1,3 do tData=topPlayer[tostring(i)]or{}tData.hp_percent=10000 tData.protect_time=0
tData.self=0 end for k,v in pairs(player)do topPlayer[k]=v end local playerData={}for k,v in pairs(topPlayer)do v.pos=
tonumber(k)table.insert(playerData,v)end table.sort(playerData,function(a,b)return a.pos<b.pos end)for i=1,#playerData do if
playerData[i].self==1 then self._mainData.myTablePos=i end end table.insert(playerData,{isEmpty=true})self._mainData.
playerData=playerData end function getPriceStatus(self,num)local buyCost=ArenaCsData._configData.buy_num[1][2]*num local
bEnough if g.mainData.userdata.gold<buyCost then bEnough=false else bEnough=true end return buyCost,bEnough end function
normalAtkTimerFunc(self)self._mainData.last_recover_time=g.timeManager:getServerTime()self._mainData.atk_num=self._mainData.
atk_num+1 if self._mainData.atk_num<ArenaCsData._configData.upper_limit then local recoverTime=self:getAtkRecoveryTime(self.
_mainData.last_recover_time)self._attackNumTimer=g.timerManager:addTimer(recoverTime,nil,function()self:normalAtkTimerFunc()
end,1,nil,nil,0)sendNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,recoverTime)else self._attackNumTimer=nil end
sendNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED)end function normalSResetTimerFunc(self)self._mainData.
last_silver_reset_time=g.timeManager:getServerTime()self._mainData.silver_reset_num=self._mainData.silver_reset_num-1 if self
._mainData.silver_reset_num>0 then local recoverTime=ArenaCsData._configData.silver_reset_recover self._sResetNumTimer=g.
timerManager:addTimer(recoverTime,nil,function()self:normalSResetTimerFunc()end,1,nil,nil,0)else self._sResetNumTimer=nil end
sendNotification(g.noteConst.ARENACS_SRESET_NUM_CHANGED)end function setAtkCount(self,num)local limit=ArenaCsData._configData
.upper_limit local oldNum=self._mainData.atk_num self._mainData.atk_num=num if oldNum<limit and num>=limit then g.
timerManager:removeTimer(self._attackNumTimer)self._attackNumTimer=nil sendNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER
,0)elseif oldNum>=limit and num<limit then local recoverTime=self:getAtkRecoveryTime(g.timeManager:getServerTime())self.
_attackNumTimer=g.timerManager:addTimer(recoverTime,nil,function()self:normalAtkTimerFunc()end,1,nil,nil,0)sendNotification(g
.noteConst.ARENACS_SET_RECOVER_TIMER,recoverTime)end end function getAtkRecoveryTime(self,startTime)local endTime local
config=ArenaCsData._configData local specialTime={ArenaCsData.attack_end_time-3600,ArenaCsData.attack_end_time}if startTime>=
specialTime[1]and startTime<specialTime[2]then endTime=startTime+config.recover_time2 if endTime>=specialTime[1]and endTime<
specialTime[2]then return config.recover_time2 else return config.recover_time2+math.ceil((endTime-specialTime[2])/config.
recover_time2*(config.recover_time-config.recover_time2))end else endTime=startTime+config.recover_time if endTime>=
specialTime[1]and endTime<specialTime[2]then return config.recover_time+math.ceil((endTime-specialTime[1])/config.
recover_time*(config.recover_time2-config.recover_time))else return config.recover_time end end end function
getRewardByContiNum(self,num,list)for k,v in ipairs(list)do if num==v[1]then return v end end return list[#list]end function
getRewardByRank(self,rank,list)for k,v in ipairs(list)do if rank<=v[1]then return k,v end end return list[#list]end end end,
true)_R("game/modules/arenaCs/ArenaCsRankUpUI",function(...)module(...,seeall"lib.Class",_PS)POS_CONST={x=0,y=0,diff=80}
UIEffectUtil=require"ui.UIEffectUtil"function ctor(a,b)super.ctor(a,options)a.data=b a:initPanel()end function initPanel(a)a.
panel=g.baseJsonUI:new"UI_world_arena_rankUp"g.layerManager.alertLayer:addChild(a.panel,99)a:initComp()end function initComp(
a)local b=a.data a.bgImg=a.panel:getUIByName"Image_bg"a.rankLab=a.panel:getUIByName"Label_rank"a.rankUpLab=a.panel:
getUIByName"Label_rankUp"a.continLab=a.panel:getUIByName"Label_contin_kill"a.rewardPnl=a.panel:getUIByName"Panel_reward"a.
rankLab:setText(b.rank)a.rankUpLab:setText(b.oldRank-b.rank)a.continLab:setText(string.format(lang"arenaCs_54",b.continNum))
local c,d for e,f in ipairs(b.reward)do local h=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_4,true,g.
priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local i=g.priceIconFactory:getNameByTable(f)
local j=g.priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])h:setPosition(ccp(POS_CONST.x+(1-e)*POS_CONST.diff,POS_CONST.
y))a.rewardPnl:addChild(h)end a:startMotion()end function startMotion(a)AudioEngine.playEffectByID(g.soundConst.
SOUND_COPY_NEW_CHAPTER)UIEffectUtil:playFadeInAndMoveBy(a.bgImg,0,20,0,200)UIEffectUtil:playFadeOutAndMoveBy(a.bgImg,120,140,
0,200)callback=function()a.panel:removeFromParentAndCleanup(true)end g.util:performWithDelay(a.panel,callback,1.2)end _B(_M,
"clear",221)end)_R("game/modules/arenaCs/ArenaCsReportItem",function(...)module(...,_SU"BaseListViewCell",_PS)RichTextConst=g
.richTextConst ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData POS_CONST={x=20,y=90,w=560,h=
54}function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_world_arena_report_item")a:addChild(a.panel)a.timeLab=a.panel:
getUIByName("Label_time")a.bgImg=a.panel:getUIByName("Image_bg")a.resultImg=a.panel:getUIByName("Image_result")a.reportButton
=a.panel:getUIByName("Button_watchReport")end function setData(a,b,c)super.setData(a,b,c)a.timeLab:setText(os.date(
"%y-%m-%d %X",b.attack_time))local d if ArenaCsProxy.reportType==2 then d="win"else if b.side==0 then if b.result==1 then d=
"win"else d="lose"end else if b.result==1 then d="lose"else d="win"end end end a.resultImg:loadTexture(string.format(
"%sicon/public_icon_%s.png",g.resPathConst.PublicSource,d))local e=g.databaseManager.heroReader:getRowById(b.attacker_utid).
init_quality local f=g.databaseManager.heroReader:getRowById(b.defender_utid).init_quality local h local i={}local j if
ArenaCsProxy.reportType==2 then if b.type==0 then local k=ArenaCsProxy:getRewardByContiNum(b.attacker_conti,ArenaCsData.
_configData.conti_reward)local l={}local m=""for n=2,#k do table.insert(l,k[n])end for o,p in ipairs(l)do m=m..g.
priceIconFactory:getNameByTable(p).."X"..g.priceIconFactory:getNumByTable(p)end j=string.format(lang("arenaCs_55"),g.
qualityColourConst.getColorStrByQid(e),b.attacker_uname,b.attacker_conti,m)i=g.richTextUtil:hypertextToTable(j)else local q=
ArenaCsProxy:getRewardByContiNum(b.attacker_terminal_conti,ArenaCsData._configData.terminal_conti_reward)local r={}local s=""
for t=2,#q do table.insert(r,q[t])end for u,v in ipairs(r)do s=s..g.priceIconFactory:getNameByTable(v).."X"..g.
priceIconFactory:getNumByTable(v)end j=string.format(lang("arenaCs_56"),g.qualityColourConst.getColorStrByQid(e),b.
attacker_uname,g.qualityColourConst.getColorStrByQid(f),b.defender_uname,b.attacker_terminal_conti,s)i=g.richTextUtil:
hypertextToTable(j)end else if b.side==0 then if b.result==1 then j=string.format(lang("arenaCs_57"),g.qualityColourConst.
getColorStrByQid(f),b.defender_uname,b.attacker_rank)i=g.richTextUtil:hypertextToTable(j)else j=string.format(lang(
"arenaCs_58"),g.qualityColourConst.getColorStrByQid(f),b.defender_uname,b.attacker_rank)i=g.richTextUtil:hypertextToTable(j)
end else if b.result==1 then j=string.format(lang("arenaCs_59"),g.qualityColourConst.getColorStrByQid(e),b.attacker_uname,b.
attacker_terminal_conti,b.defender_rank)i=g.richTextUtil:hypertextToTable(j)else j=string.format(lang("arenaCs_60"),g.
qualityColourConst.getColorStrByQid(e),b.attacker_uname)i=g.richTextUtil:hypertextToTable(j)end end end local w={fontSize=22}
a.reportText=g.richTextUtil:createRichTextFromTable(i,CCSizeMake(POS_CONST.w,POS_CONST.h),w)a.reportText:setAnchorPoint(ccp(0
,1))a.panel:addChild(a.reportText)a.reportText:setPosition(ccp(POS_CONST.x,POS_CONST.y))a.panel:addEvent(a:createTabEvent())a
.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_watchReport"]=function()g.
battleManager:playFightReport({fightReportId=a.data.brid})end return b end function createTabSound(a)local b={}b[
"Button_watchReport"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end _B(_M,"clearData",3321,"dispose",3322)end)_R(
"game/modules/arenaCs/ArenaCsReportPanel",function(...)module(...,_SU"BasePanel",_PS)ArenaCsProxy=_RM("arenaCs.ArenaCsProxy")
:ins()ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArenaCsReportItem=_RM"arenaCs.ArenaCsReportItem"
TabButtonList=_RU"TabButtonList"function ctor(a,b,c)super.ctor(a,b)ArenaCsProxy:sendGetRecordList(function()a:initPanel()end)
end function initPanel(a)a.panel=g.baseJsonUI:new("UI_world_arena_report")a:addWidget(a.panel)a:initComp()a:setOutSideClose(
true)end function initComp(a)a.contiReportBtn=a.panel:getUIByName("Button_contiReport")a.myReportBtn=a.panel:getUIByName(
"Button_myReport")local b=a.panel:getUIByName("ListView_report")b:setDirection(SCROLLVIEW_DIR_VERTICAL)b:setTouchEnabled(true
)b:setBounceEnabled(true)a.reportLVA=ListViewWithBaseCellAdapter:new()a.reportLVA:regUI(b,ArenaCsReportItem,168,0,1,755,0)a.
tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,
0xff,0xff),ccc3(0x5c,0x33,0x20))local c={}c[a.myReportBtn]=function()a:tabsBtnHandler(1)end c[a.contiReportBtn]=function()a:
tabsBtnHandler(2)end a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.myReportBtn)a
:tabsBtnHandler(1)end function tabsBtnHandler(a,b)ArenaCsProxy.reportType=b local c if b==1 then c=ArenaCsProxy._reportData.
my else c=ArenaCsProxy._reportData.conti end a.reportLVA:resetData(c)end function getName(a)return g.panelNameConst.
arenaCsReportPanel end function clear(a)ArenaCsProxy._reportData={}if a.reportLVA then a.reportLVA:dispose()end super.clear(a
)end end)_R("game/modules/arenaCs/ArenaCsRewardPreItem",function(...)module(...,_SU"BaseListViewCell",_PS)ArenaCsProxy=_RM(
"arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData POS_CONST={60,66}function ctor(a)super.ctor(a)a.panel=g.
baseJsonUI:new("UI_world_arena_rewardPre_item")a:addChild(a.panel)a.rankLab=a.panel:getUIByName("Label_rank")a.rewardLV=a.
panel:getUIByName("ListView_rewards")end function setData(a,b,c)super.setData(a,b,c)local d=ArenaCsData._configData.desc
local e={}for f=2,#b do table.insert(e,b[f])end for h,i in ipairs(e)do rewardIcon=g.priceIconFactory:createIconByTable(i,g.
priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local j=g.
priceIconFactory:getNameByTable(i)local k=g.priceIconFactory:getPriceQualityByTypeAndID(i[1],i[2])a.rewardLV:
pushBackCustomItem(rewardIcon)end a.rankLab:setText(d[c])end _B(_M,"clearData",1284,"dispose",224)end)_R(
"game/modules/arenaCs/ArenaCsRewardPrePanel",function(...)module(...,_SU"BasePanel",_PS)ArenaCsProxy=_RM(
"arenaCs.ArenaCsProxy"):ins()ArenaCsData=g.mainData.arenaCsData ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaCsRewardPreItem=_RM"arenaCs.ArenaCsRewardPreItem"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",2049)function initPanel(a)
a.panel=g.baseJsonUI:new("UI_world_arena_rewardPreview")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true)end function
initComp(a)a.rankBtn=a.panel:getUIByName("Button_reward_rank")a.killRankBtn=a.panel:getUIByName("Button_reward_kill_rank")a.
contiRankBtn=a.panel:getUIByName("Button_reward_conti_rank")local b=a.panel:getUIByName("ListView_rewards")b:setDirection(
SCROLLVIEW_DIR_VERTICAL)b:setTouchEnabled(true)b:setBounceEnabled(true)a.rewardLVA=ListViewWithBaseCellAdapter:new()a.
rewardLVA:regUI(b,ArenaCsRewardPreItem,168,0,1,755,0)a.tabButtons=TabButtonList:new()a.tabButtons:
setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local c={}c[
a.rankBtn]=function()a:tabsBtnHandler(1)end c[a.killRankBtn]=function()a:tabsBtnHandler(2)end c[a.contiRankBtn]=function()a:
tabsBtnHandler(3)end a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.rankBtn)a:
tabsBtnHandler(1)end function tabsBtnHandler(a,b)local c if b==1 then c="pos_rank_reward"elseif b==2 then c=
"kill_rank_reward"elseif b==3 then c="conti_rank_reward"end a.rewardLVA:resetData(ArenaCsData._configData[c])end function
getName(a)return g.panelNameConst.arenaCsRewardPrePanel end _B(_M,"clear",2254)end)_R("game/modules/arenaCs/EnArenaCsProxy",
function(...)module(...,seeall("lib.Class"),_PS)ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()_B(_M,"ins",951)function
enterArenaCs(a,b)ArenaCsProxy:enterArenaCs(b)end end)
