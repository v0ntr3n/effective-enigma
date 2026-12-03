local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/arenaCs/ArenaCsAccountItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_world_arena_accountItem")
a:addChild(a.panel)
a.rankImg=a.panel:getUIByName("Image_rank")
a.rankLab=a.panel:getUIByName("Label_rank")
a.headPnl=a.panel:getUIByName("Panel_head")
a.nameLab=a.panel:getUIByName("Label_name")
a.FCLab=a.panel:getUIByName("Label_FC")
a.serverLab=a.panel:getUIByName("Label_server")
g.util.addLabelStrokeHex(a.rankLab,"430b02",1)
end
function setData(a,b,c)
if c<4 then
a.rankLab:setVisible(false)
a.rankImg:setVisible(true)
a.rankImg:loadTexture(string.format("%spublic_icon_rank%d.png",g.resPathConst.PublicSourceIcon,c))
else
a.rankLab:setVisible(true)
a.rankImg:setVisible(false)
a.rankLab:setText(c)
end
local d=g.userHeadManager:failedGet(b.utid,60,60,nil,b.dress)
a:addUserHead(d)
a.nameLab:setText(b.uname)
a.FCLab:setText(b.fight_force)
a.serverLab:setText(b.server_name)
end
function addUserHead(a,b)
a:removeUserHead()
a.userHead=b
if a.userHead then
a.headPnl:addNode(a.userHead)
end
end
_B(_M,"removeUserHead",2258,"clearData",1000,"dispose",1001) end)
_R("game/modules/arenaCs/ArenaCsAccountPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaCsAccountItem=_RM"arenaCs.ArenaCsAccountItem"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",2787)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_world_arena_account")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.nameLab=a.panel:getUIByName("Label_name")
a.rankPnl=a.panel:getUIByName("Panel_rank")
a.killLab=a.panel:getUIByName("Label_killNum")
a.killDes=a.panel:getUIByName("Label_killDes")
a.continkillLab=a.panel:getUIByName("Label_maxContinKillNum")
a.continkillDes=a.panel:getUIByName("Label_maxContinKillDes")
g.util.addLabelStrokeHex(a.killLab,"421f1b",1)
g.util.addLabelStrokeHex(a.killDes,"421f1b",1)
g.util.addLabelStrokeHex(a.continkillLab,"421f1b",1)
g.util.addLabelStrokeHex(a.continkillDes,"421f1b",1)
local b=a.data.self
a.nameLab:setText(b.uname)
a.killLab:setText(b.kill_num)
a.continkillLab:setText(b.max_conti_num)
local c=g.databaseManager.fashionReader:getRowById(b.dress)
local d=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b.utid)
local e=string.format("%s%s.png",g.resPathConst.Icon,c.bossAccount_fashion[d])
a.heroIcon=ImageView:create()
a.heroIcon:loadTexture(e)
a.heroPnl:addChild(a.heroIcon)
local f=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
f:setPosition(ccp(0,0))
f:setAnchorPoint(CCPoint(0.5,0))
a.rankPnl:addChild(f)
f:setText(b.rank)
local h=a.panel:getUIByName("ListView_player")
h:setDirection(SCROLLVIEW_DIR_VERTICAL)
h:setTouchEnabled(true)
h:setBounceEnabled(true)
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(h,ArenaCsAccountItem,78,0,1,518,0)
a.playerLVA:resetData(a.data.topList)
end
function getName(a)return g.panelNameConst.arenaCsAccountPanel end
function clear(a)
if a.playerLVA then
a.playerLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/arenaCs/ArenaCsApplyScene",function(...) module(...,_SU"BaseScene",_PS)LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ArenaCsData=g.mainData.arenaCsData ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"arenaCsPanel=nil panel=nil ARM_PATH2="arenaCs/"EXCHANGE_ARM="dianfengduijueTX_jinruzhanchang_bao"BG_ARM="dianfengduijueTX_jinruzhanchang_huolizi"LOGO_ARM="dianfengduijueTX_jinruzhanchang_zi"
_B(_M,"ctor",152)
function initLayout(a)a:loadRes()a.panel=g.baseJsonUI:new"UI_world_arena_apply"a:addWidget(a.panel)a:initComp()a:setDataToUI()a:sceneReady()end
function initComp(a)a.bgImg=a.panel:getUIByName"Image_bg"a.remainTime=a.panel:getUIByName"Label_remainTime"a.timeDes=a.panel:getUIByName"Label_timeDes"a.refreshCoolTime=a.panel:getUIByName"Label_refreshCoolTime"a.battleTime=a.panel:getUIByName"Label_battleTime"a.applyNum=a.panel:getUIByName"Label_applyNum"a.fameShopBtn=a.panel:getUIByName"Button_fameShop"a.rewardPreviewBtn=a.panel:getUIByName"Button_rewardPreview"a.introductionBtn=a.panel:getUIByName"Button_introduction"local b=a.panel:getUIByName"Image_title"local c=b:getPositionX()b:setPositionX(c+30)local d=a.panel:getUIByName"Button_rewardPreview"d:setScale(.85)local e=a.panel:getUIByName"Label_battleTime"c=e:getPositionX()e:setPositionX(c+5)e=a.panel:getUIByName"Label_lBattleTime"c=e:getPositionX()e:setPositionX(c-5)a.refreshPnl=a.panel:getUIByName"Panel_refreshData"a.logoPnl=a.panel:getUIByName"Panel_logo"a.refreshBtn=a.panel:getUIByName"Button_refreshData"a.applyBtn=a.panel:getUIByName"Button_apply"a.jumpToBtn=a.panel:getUIByName"Button_jumpTo"a.jumpToBtn:setVisible(false)a.applyPnl=a.panel:getUIByName"Panel_apply"a.dividePnl=a.panel:getUIByName"Panel_divide"a:createEffectArm()g.util.addLabelStrokeHex(a.timeDes,"000000",1)g.util.addLabelStrokeHex(a.remainTime,"000000",1)g.util.addLabelStrokeHex(a.applyNum,"000000",1)g.util.addLabelStrokeHex(a.battleTime,"000000",1)a.refreshPnl:setVisible(false)a.remainTimer=LessTimeLabelAdapter:new()end
function createEffectArm(a)local b={}b.type=g.modelConst.MT_NORMALEFFECT b.motion_id=BG_ARM a.bgArm=g.actionDisplayManager:creatActionSprite(b)a.bgArm:play()b.type=g.modelConst.MT_NORMALEFFECT b.motion_id=LOGO_ARM a.logoArm=g.actionDisplayManager:creatActionSprite(b)a.logoArm:play()a.bgImg:addNode(a.bgArm)a.bgArm:setPosition(ccp(568,0))a.logoPnl:addNode(a.logoArm)end
function setDataToUI(a)a.enterSound=AudioEngine.playEffectByID(g.soundConst.SOUND_ARENACS_ENTER_APPLY)a:onApplyStateChg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:regNote()end
function onApplyStateChg(a)local b local c=ArenaCsProxy._mainData if ArenaCsData.signup_time==0 then a.applyPnl:setVisible(true)a.dividePnl:setVisible(false)if c.stage=='signup'then a.applyBtn:setTouchEnabled(true)g.util:shader(a.applyBtn,0,true)b=ArenaCsData.auto_signup_bgn_time-g.timeManager:getServerTime()elseif c.stage=='range_room'then a.applyBtn:setTouchEnabled(false)g.util:shader(a.applyBtn,1,true)b=0 end a.timeDes:setText(lang"arenaCs_1")a.remainTimer:regInfo(a.remainTime)a.remainTimer:setLessTime(b)a.applyBtn:loadTextureNormal(string.format("%sbutton/public_button_baoming.png",g.resPathConst.PublicSource))else a.applyNum:setText(c.signup_num)a.applyPnl:setVisible(false)a.dividePnl:setVisible(true)g.util:shader(a.applyBtn,1,true)a.timeDes:setText(lang"arenaCs_2")a.remainTimer:regInfo(a.remainTime,nil,nil,a.divideStageTimerHandler,a)b=ArenaCsData.attack_bgn_time-g.timeManager:getServerTime()a.remainTimer:setLessTime(b)a.applyBtn:setTouchEnabled(false)a.applyBtn:loadTextureNormal(string.format("%sbutton/public_button_yibaoming.png",g.resPathConst.PublicSource))end end
function createTabEvent(a)local b=function()local a=1479721125 local b={ret='ok',stage='attack',team_id=10,room_id=10,pid=123456,signup_time=a,period_bgn_time=a-10,period_end_time=a+3*60,signup_bgn_time=a,auto_signup_bgn_time=a+1*60,signup_end_time=a+1*60+10,attack_bgn_time=a+1.5*60,attack_end_time=a+2*60,reward_bgn_time=a+2.5*60,reward_end_time=a+3*60,cd_duration_before_end=0,extra={update_fmt_time=1477540072,atk_num=10,buy_atk_num=10,silver_reset_num=1,gold_reset_num=1,kill_num=10,cur_conti_num=10,max_conti_num=10,last_attack_time=1479716013,topPlayer={},player={["1"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=1},["101"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0},["102"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0},["103"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0}},topPlayer={["1"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=1},["2"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0},["3"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,dress=1,hp_percent=10000,protect_time=10,self=0}}}}ArenaCsProxy:setFake(b)ArenaCsProxy.openTwo=true ArenaCsProxy:enterArenaCs(true)end local c={}c.Button_back=function()g.moduleManager.backScene()end c.Button_fameShop=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_RENOWN)end c.Button_rewardPreview=function()g.moduleManager.open(g.panelNameConst.arenaCsRewardPrePanel)end c.Button_introduction=function()g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,1)end c.Button_apply=function()ArenaCsProxy:sendSignUp()end c.Button_jumpTo=function()if a.enterSound then AudioEngine.stopEffect(a.enterSound)a.enterSound=nil end ArenaCsProxy.openTwo=true ArenaCsProxy:enterArenaCs(true)end return c end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_fameShop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_rewardPreview=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_introduction=g.soundConst.SOUND_TASK b.Button_apply=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_jumpTo=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function regNote(a)regNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED,a.onApplyStateChg,a)end
function removeNote(a)removeNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED,a)end
function clear(a)if a.enterSound then AudioEngine.stopEffect(a.enterSound)a.enterSound=nil end a:removeRes()a:removeNote()if a.playerLVA then a.playerLVA:dispose()end if a.remainTimer~=nil then a.remainTimer:dispose()a.remainTimer=nil end a.arenaCsPanel=nil a.panel:removeFromParentAndCleanup(true)a.panel=nil super.clear(a)end
function loadRes(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,EXCHANGE_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,BG_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))end
function removeRes(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,EXCHANGE_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,BG_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))end
function getName(a)return g.sceneNameConst.arenaCsApplyScene end
function signupStageTimerHandler(a)ArenaCsProxy._mainData.stage='range_room'a:onApplyStateChg()end
function divideStageTimerHandler(a)ArenaCsProxy._mainData.stage='attack'UIEffectUtil:playArmatureOnce(EXCHANGE_ARM,nil,ccp(0,0),0,a.applyBtn,0)AudioEngine.playEffectByID(g.soundConst.SOUND_ARENACS_EXCHANGE_STATE)local b=function(...)a.applyBtn:setVisible(false)a.jumpToBtn:setVisible(true)end UIEffectUtil:delayDoCallback(a.panel,10,b)end end)
_R("game/modules/arenaCs/ArenaCsBuyNumPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
PageNavigator=_RU"PageNavigatorUI"
function ctor(a,b,c)super.ctor(a)a:init()end
function init(a)a:initlayout()a:setDataToUI()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_world_arena_buyNum")
a.titleLab=a.panel:getUIByName("Label_title")
a.numLab=a.panel:getUIByName("Label_num")
a.Button_reduce=a.panel:getUIByName("Button_reduce")
a.Button_reduce10=a.panel:getUIByName("Button_reduce10")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_add10=a.panel:getUIByName("Button_add10")
a.costLab=a.panel:getUIByName("Label_cost")
a.confirmBtn=a.panel:getUIByName("Button_confirm")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)
a:setBuyNum(b)
end
a._pageNavigator:addPageChangeCb(b)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
a._pageNavigator:regPageInfo(ArenaCsData._configData.buy_num[1][1]-ArenaCsProxy._mainData.buy_atk_num,1)
a:setBuyNum(1)
end
function setBuyNum(a,b)
a.numLab:setText(b)
local c,d=ArenaCsProxy:getPriceStatus(b)
a.costLab:setText(c)
if d then
a.costLab:setColor(ccc3(0xff,0xff,0xff))
else
a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))
end
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=
function()
local b=a._pageNavigator:getCurrentPage()
ArenaCsProxy:sendBuyAtkNum(b)
a:close()
end
b["Button_cancel"]=function()a:close()end
b["Button_add10"]=function(...)a:addTen()end
b["Button_reduce10"]=function(...)a:reduceTen()end
return b
end
_B(_M,"createTabSound",5108)
function addTen(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+10)
a:setBuyNum(a._pageNavigator:getCurrentPage())
end
function reduceTen(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-10)
a:setBuyNum(a._pageNavigator:getCurrentPage())
end
function dispose(a)
super.dispose(a)
a.panel=nil
a.currentItem=nil
end
function getName(a)return g.panelNameConst.arenaCsBuyNumPanel end end)
_R("game/modules/arenaCs/ArenaCsCheckScene",function(...) module(...,_SU"BaseScene",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaCsPlayerItem=_RM"arenaCs.ArenaCsPlayerItem"
ArenaCsFirstPlayerItem=_RM"arenaCs.ArenaCsFirstPlayerItem"
arenaCsPanel=nil
panel=nil
ARM_PATH2="arenaCs/"
LONG_BG_ARM="dianfengduijueTX_longBG"
TAI1_ARM="dianfengduijueTX_tai1"
TAI2_ARM="dianfengduijueTX_tai2"
TAI3_ARM="dianfengduijueTX_tai3"
TAI4_ARM="dianfengduijueTX_tai4"
LOGO_ARM="dianfengduijueTX_jinruzhanchang_zi"
_B(_M,"ctor",152)
function initLayout(a)
a:loadRes()
a.panel=g.baseJsonUI:new("UI_world_arena_check")
a:addWidget(a.panel)
a.coverPanel=g.baseJsonUI:new("UI_world_arena_checkCover")
a:addWidget(a.coverPanel)
a:initCoverComp()
a:initComp()
a:setDataToUI()
a:sceneReady()
end
function initCoverComp(a)
local b=a.coverPanel:getUIByName("Panel_bg")
local c=a.coverPanel:getUIByName("Panel_logo")
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=LOGO_ARM
a.logoArm=g.actionDisplayManager:creatActionSprite(d)
a.logoArm:play()
c:addNode(a.logoArm)
b:addTouchEventListener(
function(b,c)
if c==TOUCH_EVENT_ENDED then
a.coverPanel:removeFromParentAndCleanup(true)
a.coverPanel=nil
end
end
)
end
function initComp(a)
a.kNum=a.panel:getUIByName("Label_kill_num")
a.continKNum=a.panel:getUIByName("Label_contin_kill_num")
a.maxContinKNum=a.panel:getUIByName("Label_max_contin_kill_num")
a.attackNum=a.panel:getUIByName("Label_fight_num")
a.rewardRedP=a.panel:getUIByName("Image_rewardRedP")
a.playerLV=a.panel:getUIByName("ListView_player")
local b=g.config.visibleSize
if(g.layerManager.is_need_selfAdaptation_bg)then
local c=g.config.fixSize.width
local d=c*g.layerManager.selfAdaptation_scaleX
a.playerLV:setSize(CCSize(d,g.config.fixSize.height+80))
a.playerLV:setPositionX((c-d)*0.5)
else
a.playerLV:setSize(CCSize(g.config.fixSize.width,b.height+80))
end
a.playerLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
a.playerLV:setTouchEnabled(true)
a.playerLV:setBounceEnabled(false)
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(a.playerLV,ArenaCsPlayerItem,174,0,1)
a.playerLVA:regCellCreater(a._createListViewCell,a)
a.playerLVA:setCellExtraRect(200)
a.playerLVA:setBoundariesGap(435,0)
end
function setDataToUI(a)
local b=ArenaCsProxy._mainData
local c=b.playerData
local d=function(b,c)
if c==SCROLLVIEW_EVENT_SCROLL_TO_TOP then
a:playFirstVoice()
end
end
a.playerLVA:resetData(c)
a.playerLVA:regScorllViewEventCb(d)
a:onFetchReward()
a.attackNum:setText(b.atk_num)
a.kNum:setText(b.kill_num)
a.continKNum:setText(b.cur_conti_num)
a.maxContinKNum:setText(b.max_conti_num)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:regNote()
end
function createTabEvent(a)
local b={}
b["Button_back"]=
function()
g.moduleManager.backScene()
end
b["Button_rankList"]=
function()
if ArenaCsData:getNowStage()=="before_signup2"then
g.alertSuspend:showAlert(lang("arenaCs_3"))
return
end
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.ARENACS})
end
b["Button_rewardPreview"]=
function()
g.moduleManager.open(g.panelNameConst.arenaCsRewardPrePanel)
end
b["Button_reward"]=
function()
ArenaCsProxy:openFetchRewardPanel()
end
b["Button_report"]=
function()
if ArenaCsData:getNowStage()=="before_signup2"then
g.alertSuspend:showAlert(lang("arenaCs_3"))
return
end
g.moduleManager.open(g.panelNameConst.arenaCsReportPanel)
end
b["Button_introduction"]=
function()
g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,1)
end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_rankList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardPreview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_report"]=g.soundConst.SOUND_TASK
b["Button_introduction"]=g.soundConst.SOUND_TASK
return b
end
function clear(a)
a:removeNote()
a:removeRes()
if a.playerLVA then
a.playerLVA:dispose()
end
a.arenaCsPanel=nil
a.panel:removeFromParentAndCleanup(true)
a.panel=nil
super.clear(a)
end
function getName(a)return g.sceneNameConst.arenaCsCheckScene end
_B(_M,"playFirstVoice",5506)
function loadRes(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI4_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))
end
function removeRes(a)
g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI4_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LOGO_ARM))
end
_B(_M,"regNote",1424,"removeNote",838)
function onFetchReward(a)
if ArenaCsData.fetch_reward_time==0 then
a.rewardRedP:setVisible(true)
else
a.rewardRedP:setVisible(false)
end
end
_B(_M,"_createListViewCell",5979) end)
_R("game/modules/arenaCs/ArenaCsFetchRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_world_arena_rankRewardItem")
a:addChild(a.panel)
a.infoLab=a.panel:getUIByName("Label_info")
a.rewardLV=a.panel:getUIByName("ListView_rewards")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b.reward
for e,f in ipairs(d)do
rewardIcon=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local h=g.priceIconFactory:getNameByTable(f)
local i=g.priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a.infoLab:setText(b.des)
end
_B(_M,"clearData",1284,"dispose",224) end)
_R("game/modules/arenaCs/ArenaCsFetchRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaCsFetchRewardItem=_RM"arenaCs.ArenaCsFetchRewardItem"
TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)
super.ctor(a,b)
ArenaCsProxy:sendGetAllRank(
function()
a:initPanel()
end
)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_world_arena_rankRewardPanel")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.fetchBtn=a.panel:getUIByName("Button_fetchAll")
local b=a.panel:getUIByName("ListView_rewards")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,ArenaCsFetchRewardItem,168,0,1,600,0)
a.rewardLVA:resetData(ArenaCsProxy._tmpData.allRewardData)
a:onFetchReward()
local c={}
c["Button_fetchAll"]=function()
ArenaCsProxy:sendFetchReward()
end
a.panel:addEvent(c)
c["Button_fetchAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK
a.panel:addTouchBeginSoundMap(c)
a:regNote()
end
_B(_M,"regNote",1424,"removeNote",838)
function onFetchReward(a)
if ArenaCsData.fetch_reward_time==0 then
a.fetchBtn:setTouchEnabled(true)
g.util:shader(a.fetchBtn,0,true)
else
a.fetchBtn:setTouchEnabled(false)
g.util:shader(a.fetchBtn,1,true)
end
end
function getName(a)return g.panelNameConst.arenaCsFetchRewardPanel end
function clear(a)
a:removeNote()
if a.rewardLVA then
a.rewardLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/arenaCs/ArenaCsFirstPlayerItem",function(...) module(...,_SM"arenaCs.ArenaCsPlayerItem",_PS)
function initPanel(a)a.panel=g.baseJsonUI:new("UI_world_arena_firstPlayerItem")end
_B(_M,"initRankLab",2,"setRankData",36) end)
_R("game/modules/arenaCs/ArenaCsMainScene",function(...) module(...,_SU"BaseScene",_PS)ArenaCsData=g.mainData.arenaCsData BarrageProxy=_RM("barrage.BarrageProxy"):ins()LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"UIEffectUtil=require"ui.UIEffectUtil"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()ArenaCsPlayerItem=_RM"arenaCs.ArenaCsPlayerItem"ArenaCsFirstPlayerItem=_RM"arenaCs.ArenaCsFirstPlayerItem"ArenaCsMsgItem=_RM"arenaCs.ArenaCsMsgItem"panel=nil ARM_PATH="MagicEffect/"WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"ARM_PATH2="arenaCs/"LONG_BG_ARM="dianfengduijueTX_longBG"TAI1_ARM="dianfengduijueTX_tai1"TAI2_ARM="dianfengduijueTX_tai2"TAI3_ARM="dianfengduijueTX_tai3"TAI4_ARM="dianfengduijueTX_tai4"
function ctor(a)g.backKeyManager:pause()a:initLayout()end
function initLayout(a)a.autoMove=true a:loadRes()a.panel=g.baseJsonUI:new"UI_world_arena_main"a:addWidget(a.panel)a:initComp()a:setDataToUI()end
function initComp(a)a.rank=a.panel:getUIByName"Label_rank"a.rankReward=a.panel:getUIByName"Label_rankReward"a.rankReward2=a.panel:getUIByName"Label_rankReward2"a.rankT=a.panel:getUIByName"Label_rankTarget"a.rankTReward=a.panel:getUIByName"Label_rankTargetReward"a.rankTReward2=a.panel:getUIByName"Label_rankTargetReward2"a.kNum=a.panel:getUIByName"Label_kill_num"a.continKNum=a.panel:getUIByName"Label_contin_kill_num"a.maxContinKNum=a.panel:getUIByName"Label_max_contin_kill_num"a.attackNum=a.panel:getUIByName"Label_fight_num"a.endTimerLab=a.panel:getUIByName"Label_endTimer"a.endLab=a.panel:getUIByName"Label_end"a.formationBtn=a.panel:getUIByName"Button_formation"a.rankListBtn=a.panel:getUIByName"Button_rankList"a.rewardPreviewBtn=a.panel:getUIByName"Button_rewardPreview"a.reportBtn=a.panel:getUIByName"Button_report"a.reportRedP=a.panel:getUIByName"Image_reportRedP"a.introductionBtn=a.panel:getUIByName"Button_introduction"a.barrageBtn=a.panel:getUIByName"Button_barrage"a.barrageBtn:setTouchEnabled(false)a.goldResetBtn=a.panel:getUIByName"Button_gold_reset"a.goldCostLab=a.panel:getUIByName"Label_gold_reset_cost"a.copperResetBtn=a.panel:getUIByName"Button_copper_reset"a.copperCostLab=a.panel:getUIByName"Label_copper_reset_cost"a.sResetNum=a.panel:getUIByName"Label_copperResetNum"a.protectTimeLab=a.panel:getUIByName"Label_protectTime"a.lProtectTimeLab=a.panel:getUIByName"Label_lProtectTime"a.fightCDLab=a.panel:getUIByName"Label_fightCD"a.lFightCDLab=a.panel:getUIByName"Label_lFightCD"a.recoverTimeLab=a.panel:getUIByName"Label_recoverTime"a.lRecoverTimeLab=a.panel:getUIByName"Label_lRecoverTime"a.motionTouchPanel1=a.panel:getUIByName"Panel_motionTouch1"a.motionTouchPanel2=a.panel:getUIByName"Panel_motionTouch2"a.passFightBox=a.panel:getUIByName"CheckBox_passFight"a.playerLV=a.panel:getUIByName"ListView_player"a.msgLV=a.panel:getUIByName"ListView_msg"local b=a.panel:getUIByName"Image_title"local c=b:getPositionX()b:setPositionX(c+30)local d=a.panel:getUIByName"Image_word2"d:setAnchorPoint(ccp(0,.5))local e=d:getPositionX()local f=d:getContentSize()d:setPositionX(e-f.width/2+10)a.kNum:setPositionX(e+f.width/2+18)d=a.panel:getUIByName"Image_contin_kill"d:setAnchorPoint(ccp(0,.5))e=d:getPositionX()f=d:getContentSize()d:setPositionX(e-f.width/2-3)a.continKNum:setPositionX(e+f.width/2+9)d=a.panel:getUIByName"Image_max_contin_kill"d:setAnchorPoint(ccp(0,.5))e=d:getPositionX()f=d:getContentSize()d:setPositionX(e-f.width/2+16)a.maxContinKNum:setPositionX(e+f.width/2+32)local h=18 d=a.panel:getUIByName"Image_word3"e=d:getPositionX()d:setPositionX(e+h)d=a.panel:getUIByName"Label_rank"e=d:getPositionX()d:setPositionX(e-h+28)d=a.panel:getUIByName"Image_rankReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Label_rankReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Image_rankReward2"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Label_rankReward2"e=d:getPositionX()d:setPositionX(e-h)h=25 d=a.panel:getUIByName"Image_word4"e=d:getPositionX()d:setPositionX(e+h)d=a.panel:getUIByName"Label_rankTarget"e=d:getPositionX()d:setPositionX(e-h+43)d=a.panel:getUIByName"Image_rankTargetReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Label_rankTargetReward"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Image_rankTargetReward2"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Label_rankTargetReward2"e=d:getPositionX()d:setPositionX(e-h)d=a.panel:getUIByName"Image_silver"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Label_copper_reset_cost"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Label_copperResetNum"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Image_gold"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Label_gold_reset_cost"e=d:getPositionX()d:setPositionX(e+20)d=a.panel:getUIByName"Label_fight_num"e=d:getPositionX()d:setPositionX(e+10)d=a.panel:getUIByName"Label_lRecoverTime"e=d:getPositionX()d:setPositionX(e-53)d=a.panel:getUIByName"Label_recoverTime"e=d:getPositionX()d:setPositionX(e+40)d=a.panel:getUIByName"Label_lProtectTime"g.util.addLabelStrokeHex(d,"4c0202",1)e=d:getPositionX()d:setPositionX(e-18)d=a.panel:getUIByName"Label_protectTime"e=d:getPositionX()d:setPositionX(e+5)d=a.panel:getUIByName"Label_lFightCD"g.util.addLabelStrokeHex(d,"4c0202",1)e=d:getPositionX()d:setPositionX(e-8)d=a.panel:getUIByName"Label_fightCD"e=d:getPositionX()d:setPositionX(e-5)local i=a.panel:getUIByName"Button_rewardPreview"i:setScale(.72)g.util.addLabelStrokeHex(a.kNum,"4c0202",1)g.util.addLabelStrokeHex(a.continKNum,"4c0202",1)g.util.addLabelStrokeHex(a.maxContinKNum,"4c0202",1)g.util.addLabelStrokeHex(a.endTimerLab,"4c0202",1)g.util.addLabelStrokeHex(a.rankT,"4c0202",1)g.util.addLabelStrokeHex(a.rankTReward,"4c0202",1)g.util.addLabelStrokeHex(a.rankTReward2,"4c0202",1)g.util.addLabelStrokeHex(a.rankReward2,"4c0202",1)g.util.addLabelStrokeHex(a.rankReward,"4c0202",1)g.util.addLabelStrokeHex(a.rank,"4c0202",1)g.util.addLabelStrokeHex(a.goldCostLab,"4c0202",1)g.util.addLabelStrokeHex(a.sResetNum,"4c0202",1)g.util.addLabelStrokeHex(a.copperCostLab,"4c0202",1)g.util.addLabelStrokeHex(a.endTimerLab,"4c0202",1)g.util.addLabelStrokeHex(a.endLab,"4c0202",1)g.util.addLabelStrokeHex(a.protectTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.lProtectTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.fightCDLab,"4c0202",1)g.util.addLabelStrokeHex(a.lFightCDLab,"4c0202",1)g.util.addLabelStrokeHex(a.recoverTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.lRecoverTimeLab,"4c0202",1)g.util.addLabelStrokeHex(a.sResetNum,"4c0202",1)a.endTimer=LessTimeLabelAdapter:new()a.endTimer:regInfo(a.endTimerLab,nil,nil,function()a:stageEndFunc()end)a.protectTimer=LessTimeLabelAdapter:new()a.protectTimer:regInfo(a.protectTimeLab,nil,nil,function()a.protectTimeLab:setVisible(false)end)a.fightCDTimer=LessTimeLabelAdapter:new()a.fightCDTimer:regInfo(a.fightCDLab,nil,nil,function()a.fightCDLab:setVisible(false)end)a.recoverTimer=LessTimeLabelAdapter:new()a.recoverTimer:regInfo(a.recoverTimeLab,nil,nil,function()a.recoverTimeLab:setVisible(false)end)local j=g.config.visibleSize a.playerLV:setDirection(SCROLLVIEW_DIR_VERTICAL)a.playerLV:setTouchEnabled(true)a.playerLV:setBounceEnabled(false)if g.layerManager.is_need_selfAdaptation_bg then local k=g.config.fixSize.width local l=k*g.layerManager.selfAdaptation_scaleX a.playerLV:setSize(CCSize(l,g.config.fixSize.height+80))a.playerLV:setPositionX((k-l)*.5)else a.playerLV:setSize(CCSize(g.config.fixSize.width,j.height+80))end a.playerLVA=ListViewWithBaseCellAdapter:new()a.playerLVA:regUI(a.playerLV,ArenaCsPlayerItem,174,0,1)a.playerLVA:regCellCreater(a._createListViewCell,a)a.playerLVA:setCellExtraRect(200)a.playerLVA:setBoundariesGap(433,0)a.msgLV:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_MOVED then if a.msgLV:getScrollToPercentVertical()<100 then a.autoMove=false else a.autoMove=true end end end)a.msgLV:setDirection(SCROLLVIEW_DIR_VERTICAL)a.msgLV:setTouchEnabled(true)a.msgLV:setBounceEnabled(false)a.msgLVA=ListViewWithBaseCellAdapter:new()a.msgLVA:regUI(a.msgLV,ArenaCsMsgItem,40,0,1,410,0)local m if ArenaCsProxy.bPassFight==1 then m=true else m=false end a.passFightBox:setSelectedState(m)local n=function(a,b)if b==CHECKBOX_STATE_EVENT_SELECTED then ArenaCsProxy.bPassFight=1 else ArenaCsProxy.bPassFight=0 end end a.passFightBox:addEventListenerCheckBox(n)end
function setDataToUI(a)local b=ArenaCsData._configData local c=function()if not tolua.isnull(a.barrageBtn)then a.barrageBtn:setTouchEnabled(true)end g.backKeyManager:continue()end BarrageProxy:enterRoom(ArenaCsProxy._mainData.chat_room_id,c)local d=ArenaCsData.attack_end_time-g.timeManager:getServerTime()a.endTimer:setLessTime(d)a:setRecoverTimer{data=ArenaCsProxy._tmpData.recoverTime}a.copperCostLab:setText(string.format(lang"arenaCs_4",b.silver_reset_cost[1][2]/10000))a.goldCostLab:setText(b.gold_reset_cost[1][2])a:onRefreshMyInfo()a.sResetNum:setText(string.format(lang"arenaCs_5",b.silver_reset_cost[1][1]-ArenaCsProxy._mainData.silver_reset_num))a.reportRedP:setVisible(ArenaCsData.bDefeat)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.msgLVA:resetData(ArenaCsProxy._msgData)a:setRankAndRewardData()local e=ArenaCsProxy._mainData.playerData a.LVSize=a.playerLV:getSize()local f=#e*174+607-a.LVSize.height local h=function(b,c)if c==SCROLLVIEW_EVENT_SCROLL_TO_TOP then a:playFirstVoice()end end local i=function(...)a.playerLVA:regScorllViewEventCb(h)a:regNote()a:sceneReady()end a.playerLVA:setDataAndJumpToPercent(e,(ArenaCsProxy._mainData.myTablePos*174-174)/f*100,i)end
function createTabEvent(a)local b={}b.Button_back=function()ArenaCsProxy:sendLeaveWorldArena()end b.Button_formation=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_rankList=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.ARENACS})end b.Button_rewardPreview=function()g.moduleManager.open(g.panelNameConst.arenaCsRewardPrePanel)end b.Button_add=function()if ArenaCsProxy._mainData.buy_atk_num<ArenaCsData._configData.buy_num[1][1]then g.moduleManager.open(g.panelNameConst.arenaCsBuyNumPanel)else g.alertSuspend:showAlert(lang"arenaCs_6")end end b.Button_report=function()ArenaCsData.bDefeat=false a.reportRedP:setVisible(false)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,isAct=true})g.moduleManager.open(g.panelNameConst.arenaCsReportPanel)end b.Button_introduction=function()g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,1)end b.Button_barrage=function()g.moduleManager.open(g.panelNameConst.barragePanel)end b.Button_gold_reset=function()ArenaCsProxy:sendReset"gold"end b.Button_copper_reset=function()ArenaCsProxy:sendReset"copper"end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_rankList=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_rewardPreview=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_report=g.soundConst.SOUND_TASK b.Button_introduction=g.soundConst.SOUND_TASK b.Button_barrage=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gold_reset=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_copper_reset=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function loadRes(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,TAI4_ARM))end
function removeRes(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,LONG_BG_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI1_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI2_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI3_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,TAI4_ARM))end
function regNote(a)regNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED,a.onAttackNumChg,a)regNotification(g.noteConst.ARENACS_MYINFO_CHANGED,a.onRefreshMyInfo,a)regNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED,a.onRefreshPlayerList,a)regNotification(g.noteConst.ARENACS_ON_RESET,a.onReset,a)regNotification(g.noteConst.ARENACS_SRESET_NUM_CHANGED,a.onResetNumChg,a)regNotification(g.noteConst.ARENACS_EXCHANGE_PLAYER_MOTION,a.playExchangePlayerMotion,a)regNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,a.setRecoverTimer,a)regNotification(g.noteConst.ARENACS_GET_MSG,a.onGetMsg,a)regNotification(g.noteConst.ARENACS_BE_DEFEATED,a.onBeDefeated,a)end
function removeNote(a)removeNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED,a)removeNotification(g.noteConst.ARENACS_MYINFO_CHANGED,a)removeNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED,a)removeNotification(g.noteConst.ARENACS_ON_RESET,a)removeNotification(g.noteConst.ARENACS_SRESET_NUM_CHANGED,a)removeNotification(g.noteConst.ARENACS_EXCHANGE_PLAYER_MOTION,a)removeNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,a)removeNotification(g.noteConst.ARENACS_GET_MSG,a)removeNotification(g.noteConst.ARENACS_BE_DEFEATED,a)end
function onAttackNumChg(a)a.attackNum:setText(ArenaCsProxy._mainData.atk_num)end
function onRefreshMyInfo(a)local b=ArenaCsProxy._mainData local c=ArenaCsData._configData local d a.attackNum:setText(b.atk_num)a.kNum:setText(b.kill_num)a.continKNum:setText(b.cur_conti_num)a.maxContinKNum:setText(b.max_conti_num)local e=g.timeManager:getServerTime()d=b.last_attack_time+c.attack_cd-e if d<=0 then a.fightCDLab:setVisible(false)else a.fightCDLab:setVisible(true)a.fightCDTimer:setLessTime(d)end d=b.last_attack_time+c.protect_time-e if d<=0 then a.protectTimeLab:setVisible(false)else a.protectTimeLab:setVisible(true)a.protectTimer:setLessTime(d)end end
function onRefreshPlayerList(a)a:setRankAndRewardData()local b=ArenaCsProxy._mainData.playerData local c=#b*174+607-a.LVSize.height a.playerLVA:setDataAndJumpToPercent(b,(ArenaCsProxy._mainData.myTablePos*174-174)/c*100)end
function onReset(a,b)local c=ArenaCsProxy._mainData g.alertSuspend:showAlert(lang"arenaCs_7")AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)a.sResetNum:setText(string.format(lang"arenaCs_5",ArenaCsData._configData.silver_reset_cost[1][1]-c.silver_reset_num))a.playerLVA:changeDataAtIndex(c.myTablePos,b.data)end
function onResetNumChg(a,b)a.sResetNum:setText(string.format(lang"arenaCs_5",ArenaCsData._configData.silver_reset_cost[1][1]-ArenaCsProxy._mainData.silver_reset_num))end
function playExchangePlayerMotion(a,b)a.motionTouchPanel1:setTouchEnabled(false)a.motionTouchPanel2:setTouchEnabled(false)oldUtid=b and b.data and b.data.utid local c=a.playerLVA and a.playerLVA:getCellByIndex(ArenaCsProxy._mainData.myTablePos)if c and oldUtid then c:playPlayerChangeTX(oldUtid)end end
function setRecoverTimer(a,b)local c=b.data if c==0 then a.recoverTimeLab:setVisible(false)else a.recoverTimeLab:setVisible(true)end a.recoverTimer:setLessTime(c)end
function onGetMsg(a,b)a.msgLVA:resetData(ArenaCsProxy._msgData)if a.autoMove==true then a.msgLVA:scrollToPercent(100,.5,false)end end
function onBeDefeated(a,b)a.reportRedP:setVisible(true)end
_B(_M,"playFirstVoice",5506)
function setRankAndRewardData(a)local b=ArenaCsProxy._mainData.playerData[ArenaCsProxy._mainData.myTablePos].pos local c=ArenaCsData._configData.pos_rank_reward local d,e,f d,e=ArenaCsProxy:getRewardByRank(b,c)if d==1 then f=e else f=c[d-1]end a.rank:setText(b)a.rankReward:setText(g.util.dealNumToWanStr(g.priceIconFactory:getIconNumByType(e[2][1],e[2][3])))a.rankReward2:setText(g.util.dealNumToWanStr(g.priceIconFactory:getIconNumByType(e[3][1],e[3][3])))a.rankT:setText(f[1])a.rankTReward:setText(g.util.dealNumToWanStr(g.priceIconFactory:getIconNumByType(f[2][1],f[2][3])))a.rankTReward2:setText(g.util.dealNumToWanStr(g.priceIconFactory:getIconNumByType(f[3][1],f[3][3])))end
_B(_M,"stageEndFunc",2,"_createListViewCell",5979,"backScene",1203)
function clear(a)a:removeRes()a:removeNote()if a.endTimer~=nil then a.endTimer:dispose()a.endTimer=nil end if a.protectTimer~=nil then a.protectTimer:dispose()a.protectTimer=nil end if a.fightCDTimer~=nil then a.fightCDTimer:dispose()a.fightCDTimer=nil end if a.recoverTimer~=nil then a.recoverTimer:dispose()a.recoverTimer=nil end BarrageProxy:leaveRoom()a.panel:removeFromParentAndCleanup(true)a.panel=nil super.clear(a)end
function getName(a)return g.sceneNameConst.arenaCsMainScene end end)
_R("game/modules/arenaCs/ArenaCsMsgItem",function(...) module(...,_SU"BaseListViewCell",_PS)RichTextConst=g.richTextConst
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_world_arena_msg")
a:addChild(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.heroReader:getRowById(b.attack_utid).init_quality
local e=g.databaseManager.heroReader:getRowById(b.defend_utid).init_quality
local f
local h={}
local i
if b.res==1 then
i=string.format(lang("arenaCs_8"),
g.qualityColourConst.getColorStrByQid(d),b.attack_uname,
g.qualityColourConst.getColorStrByQid(e),b.defend_uname,
b.rank
)
h=g.richTextUtil:hypertextToTable(i)
else
i=string.format(lang("arenaCs_9"),
g.qualityColourConst.getColorStrByQid(d),b.attack_uname,
g.qualityColourConst.getColorStrByQid(e),b.defend_uname,
b.rank
)
h=g.richTextUtil:hypertextToTable(i)
end
local j={fontSize=20,color=ccc3(0xff,0xf8,0xd0)}
a.msgText=g.richTextUtil:createRichTextFromTable(h,nil,j)
a.msgText:setAnchorPoint(ccp(0,0.5))
a.panel:addChild(a.msgText)
a.msgText:setPosition(ccp(0,20))
end
function clearData(a)
if a.msgText then
a.msgText:removeFromParentAndCleanup(true)
a.msgText=nil
end
super.clearData(a)
end
_B(_M,"dispose",224) end)
_R("game/modules/arenaCs/ArenaCsPlayerItem",function(...) module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=require"ui.UIEffectUtil"ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()EffectSpineSprite=require"game.sprite.spineSprite.EffectSpineSprite"FRAME_RATE=UIEffectUtil.FrameRate TX_SCALE=.4 WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"EFFECT_TB={TAI_ARM1="dianfengduijueTX_longBG",TAI_ARM2="dianfengduijueTX_tai1",TAI_ARM3="dianfengduijueTX_tai2",TAI_ARM4="dianfengduijueTX_tai4",TAI_ARM5="dianfengduijueTX_tai3"}POSCONST={playerComp={{x=543,y=48},{x=898,y=48},{x=740,y=180}},flagComp={{x=550,y=60},{x=905,y=60}},effectComp={{x=568,y=304},{x=568,y=87}},dialogLab={{x=110,y=40},{x=-110,y=40}},dialogImg={{x=-110,y=-40},{x=110,y=-40}},dialogPnl={{x=297,y=183},{x=-110,y=183}}}CONFIG={dialogTime=2}
function ctor(a,b)super.ctor(a,b)a:initPanel()a:addChild(a.panel)local c=1 if g.layerManager.is_need_selfAdaptation_bg then local d=g.config.designSize local e=d.width*g.layerManager.selfAdaptation_scaleX a:setSize(CCSize(e,174))c=g.layerManager.selfAdaptation_scaleX else a:setSize(CCSize(g.config.fixSize.width,174))end a.panel:setScaleX(c)a.nameLab=a.panel:getUIByName"Label_name"a.ZDLPnl=a.panel:getUIByName"Panel_ZDL"a.hpProBar=a.panel:getUIByName"ProgressBar_hp"a.serverNameLab=a.panel:getUIByName"Label_serverName"a.myselfImg=a.panel:getUIByName"Image_myself"a.bg1=a.panel:getUIByName"Image_bg1"a.bg2=a.panel:getUIByName"Image_bg2"a.playerComp=a.panel:getUIByName"Panel_playerComp"a.playerArmaComp=a.panel:getUIByName"Panel_playerArma"a.dialogLab=a.panel:getUIByName"Label_dialog"a.dialogImg=a.panel:getUIByName"Image_dialogBg"a.dialogPnl=a.panel:getUIByName"Panel_dialog"a.dialogPnl:setVisible(false)a.checkBtn=a.panel:getUIByName"Button_check"a:initRankLab()a:addFlag()a.ZDLLab=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)a.ZDLPnl:addChild(a.ZDLLab)g.util.addLabelStrokeHex(a.nameLab,"000000",1)g.util.addLabelStrokeHex(a.serverNameLab,"000000",1)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b.Button_check=function()ArenaCsProxy:sendGetOtherPositionInfo(a.data.server_id,a.data.pid)end return b end
_B(_M,"createTabSound",1818)
function initPanel(a)a.panel=g.baseJsonUI:new"UI_world_arena_playerItem"end
function initRankLab(a)a.rankLab=a.panel:getUIByName"Label_rank"end
function setRankData(a,b)a.rankLab:setText(b)end
function setData(a,b,c)super.setData(a,b,c)a.index=c a.isShow=true local d a.bg2:setVisible(false)a.bg1:loadTexture(string.format("%sarenaCs/arenaCs_bg%d.jpg",g.resPathConst.UiSource,c))if a.armature then a.armature:dispose()if a.armature:getParent()then a.armature:removeFromParentAndCleanup(true)end a.armature=nil end a:setZOrder(c)if c>1 then d=POSCONST.flagComp[c%2+1]if c%4<=1 then a.hongFlag:setVisible(true)a.huangFlag:setVisible(false)a.hongFlag:setPosition(ccp(d.x,d.y))else a.hongFlag:setVisible(false)a.huangFlag:setVisible(true)a.huangFlag:setPosition(ccp(d.x,d.y))end else a.hongFlag:setVisible(false)a.huangFlag:setVisible(false)end local e={}e.type=g.modelConst.MT_NORMALEFFECT if c<4 then e.motion_id=EFFECT_TB["TAI_ARM"..c]else local f=(c-4)%2+4 e.motion_id=EFFECT_TB["TAI_ARM"..f]end a.EffectArm=g.actionDisplayManager:creatActionSprite(e)if c==1 then d=POSCONST.effectComp[1]else d=POSCONST.effectComp[2]end a.EffectArm:setPosition(ccp(d.x,d.y))a.bg1:addNode(a.EffectArm)a.EffectArm:play()if b.isEmpty==true then a.playerComp:setVisible(false)else a.playerComp:setVisible(true)local h=g.databaseManager.heroReader:getRowById(b.utid).init_quality a:setRankData(b.pos)a.hpProBar:setPercent(b.hp_percent/100)a.nameLab:setText(b.uname)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(h)))a.serverNameLab:setText(b.server_name)a.ZDLLab:setText(b.fight_force)if c==1 then d=POSCONST.playerComp[3]else d=POSCONST.playerComp[c%2+1]end a.playerComp:setPosition(ccp(d.x,d.y))if b.self==1 then a.myselfImg:setVisible(true)a.checkBtn:setVisible(false)else a.myselfImg:setVisible(false)a.checkBtn:setVisible(true)end local i=g.databaseManager.heroReader:getInfoById(b.utid)local j=b.dress local k=g.databaseManager.fashionReader:getRowById(b.dress)local l=k.model[i.sex]a:addArmature(l,i)a.playerComp:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then a.playerArmaComp:setScale(1.1)AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif d==TOUCH_EVENT_ENDED then a.playerArmaComp:setScale(1)ArenaCsProxy:sendAttack(b)elseif d==TOUCH_EVENT_CANCELED then a.playerArmaComp:setScale(1)end end)end end
function playDialog(a,b)data=a.data index=a.index local c=POSCONST.dialogLab[index%2+1]local d=POSCONST.dialogImg[index%2+1]local e=POSCONST.dialogPnl[index%2+1]a.dialogLab:setPosition(ccp(c.x,c.y))a.dialogImg:setPosition(ccp(d.x,d.y))a.dialogPnl:setPosition(ccp(e.x,e.y))if index%2==0 then a.dialogImg:setFlipX(false)a.dialogImg:setAnchorPoint(ccp(0,0))else a.dialogImg:setFlipX(true)a.dialogImg:setAnchorPoint(ccp(1,0))end a.dialogLab:setText(b)a.dialogPnl:setVisible(true)a.dialogPnl:setScale(.7)local f=CCArray:create()local g,h h=CCScaleTo:create(12/FRAME_RATE,1.1)f:addObject(h)h=CCScaleTo:create(8/FRAME_RATE,1)f:addObject(h)h=CCDelayTime:create(CONFIG.dialogTime)f:addObject(h)g=function()a.dialogPnl:setVisible(false)end h=CCCallFunc:create(g)f:addObject(h)a.dialogPnl:runAction(CCSequence:create(f))end
function addArmature(a,b,c)local d={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=c.is_scale}a.armature=g.actionDisplayManager:getActionSprite(d)a.armature:setScaleX(-1)a.playerArmaComp:addNode(a.armature,1)end
function playPlayerChangeTX(a,b)a.armature:setVisible(false)a.oldArmaComp=Layout:create()a.playerArmaComp:addChild(a.oldArmaComp)local c=g.databaseManager.heroReader:getInfoById(a.data.utid)t_oldData=g.databaseManager.heroReader:getInfoById(b)local d=1 local e=g.databaseManager.fashionReader:getRowById(d)local f=e.model[t_oldData.sex]local h={type=g.modelConst.MT_NPC,motion_id=f,npcData={},is_scale=t_oldData.is_scale}a.oldArmature=g.actionDisplayManager:getActionSprite(h)a.oldArmature:setScaleX(-1)a.oldArmaComp:addNode(a.oldArmature)local i=ImageView:create()i:loadTexture(string.format("%sicon/public_icon_defeated.png",g.resPathConst.PublicSource))i:setPosition(ccp(0,50))a.oldArmaComp:addChild(i)i:setScale(4)i:runAction(CCScaleTo:create(6/FRAME_RATE,1))AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_DEFEATED)local j=1 if c.spine_id==1 then j=g.soundConst.SOUND_ARENA_MAN_POSUP UIEffectUtil:playArmatureOnce(MAN_ENTRY_UP_ARM,nil,ccp(0,0),25,a.playerArmaComp,2,nil,nil,nil,-TX_SCALE,TX_SCALE)UIEffectUtil:playArmatureOnce(MAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,a.playerArmaComp,0,nil,nil,nil,-TX_SCALE,TX_SCALE)else j=g.soundConst.SOUND_ARENA_WOMAN_POSUP UIEffectUtil:playArmatureOnce(WOMAN_ENTRY_UP_ARM,nil,ccp(0,0),25,a.playerArmaComp,2,nil,nil,nil,-TX_SCALE,TX_SCALE)UIEffectUtil:playArmatureOnce(WOMAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,a.playerArmaComp,0,nil,nil,nil,-TX_SCALE,TX_SCALE)end local k k=function()AudioEngine.playEffectByID(j)end if a.oldArmaComp then if a.oldArmature then a.oldArmature:dispose()end if a.oldArmaComp:getParent()then a.oldArmaComp:removeFromParentAndCleanup(true)end a.oldArmaComp=nil a.oldArmature=nil end if a.armature then a.armature:setVisible(true)a.armature:setCallBack()a.armature:playArmature(g.fightConst.STAND_)end end
function addFlag(a)a.hongFlag=EffectSpineSprite:new("qizi_hong","qizi_hong")a.bg1:addChild(a.hongFlag)a.hongFlag:playAnimation("NORMAL",true)a.huangFlag=EffectSpineSprite:new("qizi_huang","qizi_huang")a.bg1:addChild(a.huangFlag)a.huangFlag:playAnimation("NORMAL",true)end
function clearData(a)a.isShow=false if a.oldArmaComp then a.oldArmature:dispose()if a.oldArmaComp:getParent()then a.oldArmaComp:removeFromParentAndCleanup(true)end a.oldArmaComp=nil a.oldArmature=nil end if a.EffectArm then a.EffectArm:removeFromParentAndCleanup(true)a.EffectArm=nil end super.clearData(a)end
function dispose(a)if a.oldArmature then a.oldArmature:dispose()a.oldArmature=nil end if a.armature then a.armature:dispose()a.armature=nil end if a.hongFlag then a.hongFlag:dispose()a.hongFlag=nil end if a.huangFlag then a.huangFlag:dispose()a.huangFlag=nil end super.dispose(a)end end)
_R("game/modules/arenaCs/ArenaCsProxy",function(...) module(...,_SC"BaseProxy",_PS)ArenaCsData=g.mainData.arenaCsData CopyAccountDto=_RS"copy.CopyAccountDto"BarrageProxy=_RM("barrage.BarrageProxy"):ins()FightProxy=require"game.battle.fight.FightProxy":ins()FormationProxy=_RM("formation.FormationProxy"):ins()HeroFormationInfo=_RS"heroOther.HeroFormationInfo"STATE_TO_UI={signup=g.sceneNameConst.arenaCsApplyScene,range_room=g.sceneNameConst.arenaCsApplyScene,attack=g.sceneNameConst.arenaCsMainScene,before_reward=g.sceneNameConst.arenaCsCheckScene,reward=g.sceneNameConst.arenaCsCheckScene}MAX_MSG=50
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.openTwo=false a._msgData={}a._tmpData={}a.bPassFight=0 end
_B(_M,"essentialData",37,"_isModuleRequestRepeat",8)
function _moduleRequestMethodName(a)return g.netConst.CS_ARENACS_GET_BASE_INFO end
function enterArenaCs(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_73,true)then if false then g.alertSuspend:showAlert(lang"arenaCs_12")else local c=function(...)local b=a._mainData if b.ret=="not_enough"then g.alertSuspend:showAlert(lang"arenaCs_13")elseif b.stage=="before_signup"then g.alertSuspend:showAlert(lang"arenaCs_14")elseif b.stage=="stage_error"then g.alertSuspend:showAlert(lang"arenaCs_15")elseif b.stage~="signup"and ArenaCsData.signup_time==0 then g.alertSuspend:showAlert(lang"arenaCs_16")elseif g.mainData.userdata.level<ArenaCsData._configData.need_level then g.alertSuspend:showAlert(lang"arenaCs_17")else local c=STATE_TO_UI[a._mainData.stage]if c then g.moduleManager.open(c,nil,true)else g.alertSuspend:showAlert(lang"arenaCs_18")end end end a:checkDataAvialable(c)end end end
function setFake(a,b)local c=g.timeManager:getServerTime()a.fakeRet=b or{ret="ok",stage="attack",team_id=10,room_id=10,pid=123456,signup_time=c,signup_num=100,period_bgn_time=c-10,period_end_time=c+3*60,signup_bgn_time=c,auto_signup_bgn_time=c+1*60,fetch_reward_time=0,signup_end_time=c+1*60+10,attack_bgn_time=c+1.5*60,attack_end_time=c+2*60,reward_bgn_time=c+2.5*60,reward_end_time=c+3*60,cd_duration_before_end=0,extra={last_recover_time=c-10,last_silver_reset_time=c-10,update_fmt_time=1477540072,atk_num=6,buy_atk_num=6,silver_reset_num=1,gold_reset_num=1,chat_room_id=10,kill_num=10,cur_conti_num=10,max_conti_num=10,last_attack_time=1479716013,topPlayer={},player={["1"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=1},["2"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0},["103"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0},["104"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0},["105"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0},["106"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0}},topPlayer={["1"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0},["2"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0},["3"]={server_id=10,server_name="haha",pid=123,utid=1,dress=2,uname="123",htid=1,level=10,vip=1,fight_force=123,hp_percent=10000,protect_time=10,self=0}}}}end
function parseData(a,b)if a.fakeRet then b=a.fakeRet end a.fakeRet=nil if b.stage=="auto_signup"then b.stage="range_room"elseif b.stage=="reward"or b.stage=="before_reward"then if b.extra.player==nil then b.stage="stage_error"end end local c=ArenaCsData._configData ArenaCsData:setBaseData(b)a._mainData=b local d=a._mainData.extra a._mainData.extra=nil local e=d.player d.player=nil local f=d.topPlayer d.topPlayer=nil for h,i in pairs(d)do a._mainData[h]=i end if e then a:processPlayerList(e,f)end if a._mainData.stage=="attack"and ArenaCsData.signup_time~=0 then local j=g.timeManager:getServerTime()if a._mainData.atk_num<c.upper_limit then local k=a:getAtkRecoveryTime(a._mainData.last_recover_time)local l=j-a._mainData.last_recover_time if k-l<0 then end a._attackNumTimer=g.timerManager:addTimer(k-l,nil,function()a:normalAtkTimerFunc()end,1,nil,nil,0)a._tmpData.recoverTime=k-l else a._tmpData.recoverTime=0 end if a._mainData.silver_reset_num>0 then local m=c.silver_reset_recover local n=j-a._mainData.last_silver_reset_time a._sResetNumTimer=g.timerManager:addTimer(m-n,nil,function()a:normalSResetTimerFunc()end,1,nil,nil,0)end g.network:regPushCallback(g.netConst.SC_ARENACS_SEND_MSG,function(b)a:onGetMsg(b)end)end end
function sendSignUp(a)if ArenaCsData.signup_time~=0 then g.alertSuspend:showAlert(lang"arenaCs_19")elseif ArenaCsData:getNowStage()~="signup"then g.alertSuspend:showAlert(lang"arenaCs_20")else g.network:sendMsg(g.netConst.CS_ARENACS_SIGN_UP,function(b,c)a:onSignUp(b)end,{})end end
function onSignUp(a,b)a._mainData.signup_num=a._mainData.signup_num+1 ArenaCsData:setSignupTime(b)g.alertSuspend:showAlert(lang"arenaCs_21")AudioEngine.playEffectByID(g.soundConst.SOUND_ARENACS_SIGNUP)sendNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED)end
function sendUpdateFmt(a)if a:getRefreshFMTCD()>0 then g.alertSuspend:showAlert(lang"arenaCs_22")elseif ArenaCsData:getNowStage()~="signup"then g.alertSuspend:showAlert(lang"arenaCs_23")else g.network:sendMsg(g.netConst.CS_ARENACS_UPDATE_FMT,function(b,c)a:onUpdateFmt(b)end,{})end end
function onUpdateFmt(a,b)a._mainData.update_fmt_time=b g.alertSuspend:showAlert(lang"arenaCs_24")sendNotification(g.noteConst.ARENACS_APPLY_STATE_CHANGED)end
function sendAttack(a,b)if ArenaCsData:getNowStage()~="attack"then g.alertSuspend:showAlert(lang"arenaCs_25")elseif g.timeManager:getServerTime()<b.protect_time then g.alertSuspend:showAlert(lang"arenaCs_26")elseif b.b_canAttack~=true then g.alertSuspend:showAlert(lang"arenaCs_27")elseif b.self==1 then g.alertSuspend:showAlert(lang"arenaCs_28")elseif a:getAttackCD()~=0 then g.alertSuspend:showAlert(lang"arenaCs_29")elseif a._mainData.atk_num==0 then g.alertSuspend:showAlert(lang"arenaCs_30")else g.network:sendMsg(g.netConst.CS_ARENACS_ATTACK,function(c,d)a:onAttack(c,b)end,{b.server_id,b.pid,a.bPassFight})end end
function onAttack(a,b,c)if b.ret=="ok"then local d=a._mainData local e=a._mainData.playerData[a._mainData.myTablePos]local f={pos=e.pos,cur_conti_num=a._mainData.cur_conti_num}d.last_recover_time=b.last_recover_time a:setAtkCount(b.atk_num)FightProxy:decodeFightReport(b.fightRet)FightProxy:setFightOperateType{1}FightProxy:setFightBaseData{isJump=true}local h=FightProxy:getUserInfo()local i=h["1"]local j=h["2"]local k={myInfo={name=i.uname,quality=i.quality,fc=i.fight_force,htid=g.mainData.userdata.utid,dress_id=i.dress_id},oppoInfo={name=j.uname,quality=j.quality,fc=j.fight_force,htid=c.utid,dress_id=j.dress_id}}if a.bPassFight==1 then local l=(b.reward and b.reward.win_reward)and 1 or 0 a:fightEndProcess(l,b,k,f)else BarrageProxy:showBarrageLayer(false)a._mainData.battleCB=function(c)a:fightEndProcess(c,b,k,f)end g.battleManager:creatFight(g.fightConst.ARENA_CS_FIGHT,k)end elseif b.ret=="out_range"then g.alertSuspend:showAlert(lang"arenaCs_31")a:processPlayerList(b.player,b.topPlayer)sendNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED)elseif b.ret=="protect"then g.alertSuspend:showAlert(lang"arenaCs_32")end end
function fightEndProcess(a,b,c,d,e)local f=a._mainData f.kill_num=c.kill_num f.cur_conti_num=c.cur_conti_num f.max_conti_num=c.max_conti_num f.last_attack_time=c.last_attack_time a:processPlayerList(c.player,c.topPlayer)local h=a._mainData.playerData[a._mainData.myTablePos]local i=c.reward if i.lose_reward then g.rewardManager:addRewardsByFixTb(i.lose_reward,false)end if i.win_reward then g.rewardManager:addRewardsByFixTb(i.win_reward,false)end if i.conti_reward then g.rewardManager:addRewardsByFixTb(i.conti_reward,false)end if i.terminal_conti_reward then g.rewardManager:addRewardsByFixTb(i.terminal_conti_reward,false)end sendNotification(g.noteConst.ARENACS_MYINFO_CHANGED)sendNotification(g.noteConst.ARENACS_PLAYERLIST_CHANGED)local j=CopyAccountDto:new()j.type=CopyAccountDto.TYPE_ARENACS local k="oppoName"local l=1 j.myInfo=d.myInfo j.friendInfo=d.oppoInfo j.fightReportId=c.brid j.fightReport=c.fightRet j.fightResultHtmlArr={}local m={}m.oldRank=e.pos m.rank=h.pos if b==1 then j.resource=i.win_reward m.continNum=a._mainData.cur_conti_num m.reward=i.conti_reward m.recover_rate=c.recover_rate local n=(a.bPassFight==1)j.backCb=function()if n then g.moduleManager.close(g.panelNameConst.copySuccessPanel)else g.moduleManager.backScene()end if(m.oldRank-m.rank)>0 then sendNotification(g.noteConst.ARENACS_EXCHANGE_PLAYER_MOTION,{utid=l})end if m.reward then require"game.modules.arenaCs.ArenaCsRankUpUI":new(m)end end j.fightResultHtmlArr[1]=string.format(lang"arenaCs_33",m.oldRank-m.rank)j.fightResultHtmlArr[2]=string.format(lang"arenaCs_34",m.continNum)if m.recover_rate~=0 then j.fightResultHtmlArr[3]=string.format(lang"arenaCs_35",m.recover_rate)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=j})else local o=(a.bPassFight==1)j.backCb=function()if o then g.moduleManager.close(g.panelNameConst.copyFailPanel)else g.moduleManager.backScene()end end j.resource=i.lose_reward j.fightResultHtmlArr[1]=string.format(lang"arenaCs_36",m.rank)j.fightResultHtmlArr[2]=string.format(lang"arenaCs_37",e.cur_conti_num)g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=j})end end
_B(_M,"fightDataProcess",36)
function sendBuyAtkNum(a,b)if ArenaCsData:getNowStage()~="attack"then g.alertSuspend:showAlert(lang"arenaCs_38")else local c,d=a:getPriceStatus(b)if not d then g.alertSuspend:showAlert(lang"arenaCs_39")elseif b+a._mainData.buy_atk_num>ArenaCsData._configData.buy_num[1][1]then g.alertSuspend:showAlert(lang"arenaCs_40")else g.network:sendMsg(g.netConst.CS_ARENACS_BUY_ATK_NUM,function(c,d)a:onBuyAtkNum(c,b)end,{b})end end end
function onBuyAtkNum(a,b,c)local d=ArenaCsData._configData.buy_num[1][2]*c a:setAtkCount(a._mainData.atk_num+c)a._mainData.buy_atk_num=a._mainData.buy_atk_num+c g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)g.alertSuspend:showAlert(lang"arenaCs_41")AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)sendNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED)end
function sendReset(a,b)local c=g.mainData.userdata if ArenaCsData:getNowStage()~="attack"then g.alertSuspend:showAlert(lang"arenaCs_42")return end if b=="copper"then local d=ArenaCsData._configData.silver_reset_cost if a._mainData.silver_reset_num>=d[1][1]then g.alertSuspend:showAlert(lang"arenaCs_43")return elseif c.copper<d[1][2]then g.alertSuspend:showAlert(lang"arenaCs_44")return end else local e=ArenaCsData._configData.gold_reset_cost if a._mainData.gold_reset_num>=e[1][1]then g.alertSuspend:showAlert(lang"arenaCs_45")return elseif c.gold<e[1][2]then g.alertSuspend:showAlert(lang"arenaCs_46")return end end g.network:sendMsg(g.netConst.CS_ARENACS_RESET,function(c,d)a:onReset(c,b)end,{b})end
function onReset(a,b,c)local d=a._mainData local e=g.mainData.userdata if c=="copper"then local f=ArenaCsData._configData.silver_reset_cost local h=f[1][2]e.copper=e.copper-h if d.silver_reset_num==0 then a._mainData.last_silver_reset_time=g.timeManager:getServerTime()local i=ArenaCsData._configData.silver_reset_recover a._sResetNumTimer=g.timerManager:addTimer(i,nil,function()a:normalSResetTimerFunc()end,1,nil,nil,0)end d.silver_reset_num=d.silver_reset_num+1 else local j=ArenaCsData._configData.gold_reset_cost local k=j[1][2]e.gold=e.gold-k d.gold_reset_num=d.gold_reset_num+1 end local l=d.playerData[d.myTablePos]l.hp_percent=10000 l.fight_force=g.mainData.heroFormationData:getFc()g.alertSuspend:showAlert(lang"arenaCs_47")sendNotification(g.noteConst.ARENACS_ON_RESET,l)end
function sendGetRecordList(a,b)g.network:sendMsg(g.netConst.CS_ARENACS_GET_RECORD_LIST,function(c,d)a:onGetRecordList(c,b)end,{})end
function onGetRecordList(a,b,c)a._reportData=b c()end
function sendGetAccountData(a)g.network:sendMsg(g.netConst.CS_ARENACS_GET_ACCOUNT_DATA,function(b,c)a:onGetAccountData(b)end,{})end
function onGetAccountData(a,b)local c={}for d,e in pairs(b.topList)do c[tonumber(d)]=e end b.topList=c local f=g.mainData.userdata selfData=b.self selfData.uname=f.uname selfData.dress=f.dress_id selfData.utid=f.utid selfData.kill_num=a._mainData.kill_num selfData.max_conti_num=a._mainData.max_conti_num g.moduleManager.open(g.panelNameConst.arenaCsAccountPanel,b)end
function sendLeaveWorldArena(a)g.network:sendMsg(g.netConst.CS_ARENACS_LEAVE_WORLD_ARENA,function(b,c)a:onLeaveWorldArena(b)end,{})end
function onLeaveWorldArena(a)g.network:removePushCallback(g.netConst.SC_ARENACS_SEND_MSG)g.timerManager:removeTimer(a._attackNumTimer)a._attackNumTimer=nil g.timerManager:removeTimer(a._sResetNumTimer)a._sResetNumTimer=nil g.moduleManager.backScene()if a.openTwo then g.moduleManager.backScene()a.openTwo=false end end
function openFetchRewardPanel(a)local b=ArenaCsData:getNowStage()if b=="before_reward"then g.alertSuspend:showAlert(lang"arenaCs_48")else if b~="reward"then g.alertSuspend:showAlert(lang"arenaCs_49")else g.moduleManager.open(g.panelNameConst.arenaCsFetchRewardPanel)end end end
function sendGetAllRank(a,b)g.network:sendMsg(g.netConst.CS_ARENACS_GET_ALL_RANK,function(c,d)a:onGetAllRank(c,b)end,{})end
function onGetAllRank(a,b,c)a._mainData.rankData=b a:processRankRewardData(c)end
function processRankRewardData(a,b)local c=a._mainData.rankData local d=ArenaCsData._configData local e={}local f local g,h,i g={}h={}g.des=string.format(lang"arenaCs_50",c.pos_rank)f,i=a:getRewardByRank(c.pos_rank,d.pos_rank_reward)for j=2,#i do table.insert(h,i[j])end g.reward=h e[1]=g g={}h={}g.des=string.format(lang"arenaCs_51",c.kill_rank)f,i=a:getRewardByRank(c.kill_rank,d.kill_rank_reward)for k=2,#i do table.insert(h,i[k])end g.reward=h e[2]=g g={}h={}g.des=string.format(lang"arenaCs_52",c.conti_rank)f,i=a:getRewardByRank(c.conti_rank,d.conti_rank_reward)for l=2,#i do table.insert(h,i[l])end g.reward=h e[3]=g a._tmpData.allRewardData=e b()end
function sendFetchReward(a)g.network:sendMsg(g.netConst.CS_ARENACS_FETCH_REWARD,function(b,c)a:onFetchReward(b)end,{})end
function onFetchReward(a,b)ArenaCsData.fetch_reward_time=b sendNotification(g.noteConst.ARENACS_FETCH_REWARD)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DIANFENGDUIJUE,isShow=false,isAct=true})local c=a._tmpData.allRewardData local d={}for e=1,3 do for f,h in ipairs(c[e].reward)do table.insert(d,h)end end local i=g.util:mergeRewards(d)g.rewardManager:addRewardsByFixTb(i,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)end
function sendGetOtherPositionInfo(a,b,c)g.network:sendMsg(g.netConst.CS_ARENACS_GET_FORMATION,function(b,c)a:onGetOtherPositionInfo(b,c)end,{b,c})end
_B(_M,"onGetOtherPositionInfo",4587)
function onGetMsg(a,b)local c=a._msgData if#c>=MAX_MSG then table.remove(c,1)end table.insert(c,b)sendNotification(g.noteConst.ARENACS_GET_MSG)end
function getRefreshFMTCD(a)local b=a._mainData.update_fmt_time+ArenaCsData._configData.update_cold_time-g.timeManager:getServerTime()if b<0 then b=0 end return b end
function getAttackCD(a)local b=a._mainData.last_attack_time+ArenaCsData._configData.attack_cd-g.timeManager:getServerTime()if b<0 then b=0 end return b end
function processPlayerList(a,b,c)local d for e,f in pairs(b)do f.b_canAttack=true end for h,i in pairs(c)do i.b_canAttack=false end if not c["3"]then g.alertSuspend:showAlert(lang"arenaCs_53")end for j=1,3 do d=c[tostring(j)]or{}d.hp_percent=10000 d.protect_time=0 d.self=0 end for k,l in pairs(b)do c[k]=l end local m={}for n,o in pairs(c)do o.pos=tonumber(n)table.insert(m,o)end table.sort(m,function(a,b)return a.pos<b.pos end)for p=1,#m do if m[p].self==1 then a._mainData.myTablePos=p end end table.insert(m,{isEmpty=true})a._mainData.playerData=m end
function getPriceStatus(a,b)local c=ArenaCsData._configData.buy_num[1][2]*b local d if g.mainData.userdata.gold<c then d=false else d=true end return c,d end
function normalAtkTimerFunc(a)a._mainData.last_recover_time=g.timeManager:getServerTime()a._mainData.atk_num=a._mainData.atk_num+1 if a._mainData.atk_num<ArenaCsData._configData.upper_limit then local b=a:getAtkRecoveryTime(a._mainData.last_recover_time)a._attackNumTimer=g.timerManager:addTimer(b,nil,function()a:normalAtkTimerFunc()end,1,nil,nil,0)sendNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,b)else a._attackNumTimer=nil end sendNotification(g.noteConst.ARENACS_ATTACK_NUM_CHANGED)end
function normalSResetTimerFunc(a)a._mainData.last_silver_reset_time=g.timeManager:getServerTime()a._mainData.silver_reset_num=a._mainData.silver_reset_num-1 if a._mainData.silver_reset_num>0 then local b=ArenaCsData._configData.silver_reset_recover a._sResetNumTimer=g.timerManager:addTimer(b,nil,function()a:normalSResetTimerFunc()end,1,nil,nil,0)else a._sResetNumTimer=nil end sendNotification(g.noteConst.ARENACS_SRESET_NUM_CHANGED)end
function setAtkCount(a,b)local c=ArenaCsData._configData.upper_limit local d=a._mainData.atk_num a._mainData.atk_num=b if d<c and b>=c then g.timerManager:removeTimer(a._attackNumTimer)a._attackNumTimer=nil sendNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,0)elseif d>=c and b<c then local e=a:getAtkRecoveryTime(g.timeManager:getServerTime())a._attackNumTimer=g.timerManager:addTimer(e,nil,function()a:normalAtkTimerFunc()end,1,nil,nil,0)sendNotification(g.noteConst.ARENACS_SET_RECOVER_TIMER,e)end end
function getAtkRecoveryTime(a,b)local c local d=ArenaCsData._configData local e={ArenaCsData.attack_end_time-3600,ArenaCsData.attack_end_time}if b>=e[1]and b<e[2]then c=b+d.recover_time2 if c>=e[1]and c<e[2]then return d.recover_time2 else return d.recover_time2+math.ceil((c-e[2])/d.recover_time2*(d.recover_time-d.recover_time2))end else c=b+d.recover_time if c>=e[1]and c<e[2]then return d.recover_time+math.ceil((c-e[1])/d.recover_time*(d.recover_time2-d.recover_time))else return d.recover_time end end end
function getRewardByContiNum(a,b,c)for d,e in ipairs(c)do if b==e[1]then return e end end return c[#c]end
function getRewardByRank(a,b,c)for d,e in ipairs(c)do if b<=e[1]then return d,e end end return c[#c]end end)
_R("game/modules/arenaCs/ArenaCsRankUpUI",function(...) module(...,seeall"lib.Class",_PS)POS_CONST={x=0,y=0,diff=80}UIEffectUtil=require"ui.UIEffectUtil"
function ctor(a,b)super.ctor(a,options)a.data=b a:initPanel()end
function initPanel(a)a.panel=g.baseJsonUI:new"UI_world_arena_rankUp"g.layerManager.alertLayer:addChild(a.panel,99)a:initComp()end
function initComp(a)local b=a.data a.bgImg=a.panel:getUIByName"Image_bg"a.rankLab=a.panel:getUIByName"Label_rank"a.rankUpLab=a.panel:getUIByName"Label_rankUp"a.continLab=a.panel:getUIByName"Label_contin_kill"a.rewardPnl=a.panel:getUIByName"Panel_reward"a.rankLab:setText(b.rank)a.rankUpLab:setText(b.oldRank-b.rank)a.continLab:setText(string.format(lang"arenaCs_54",b.continNum))local c,d for e,f in ipairs(b.reward)do local h=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local i=g.priceIconFactory:getNameByTable(f)local j=g.priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])h:setPosition(ccp(POS_CONST.x+(1-e)*POS_CONST.diff,POS_CONST.y))a.rewardPnl:addChild(h)end a:startMotion()end
function startMotion(a)AudioEngine.playEffectByID(g.soundConst.SOUND_COPY_NEW_CHAPTER)UIEffectUtil:playFadeInAndMoveBy(a.bgImg,0,20,0,200)UIEffectUtil:playFadeOutAndMoveBy(a.bgImg,120,140,0,200)callback=function()a.panel:removeFromParentAndCleanup(true)end g.util:performWithDelay(a.panel,callback,1.2)end
_B(_M,"clear",221) end)
_R("game/modules/arenaCs/ArenaCsReportItem",function(...) module(...,_SU"BaseListViewCell",_PS)
RichTextConst=g.richTextConst
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
POS_CONST={x=20,y=90,w=560,h=54}
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_world_arena_report_item")
a:addChild(a.panel)
a.timeLab=a.panel:getUIByName("Label_time")
a.bgImg=a.panel:getUIByName("Image_bg")
a.resultImg=a.panel:getUIByName("Image_result")
a.reportButton=a.panel:getUIByName("Button_watchReport")
end
function setData(a,b,c)
super.setData(a,b,c)
a.timeLab:setText(os.date("%y-%m-%d %X",b.attack_time))
local d
if ArenaCsProxy.reportType==2 then
d="win"
else
if b.side==0 then
if b.result==1 then
d="win"
else
d="lose"
end
else
if b.result==1 then
d="lose"
else
d="win"
end
end
end
a.resultImg:loadTexture(string.format("%sicon/public_icon_%s.png",g.resPathConst.PublicSource,d))
local e=g.databaseManager.heroReader:getRowById(b.attacker_utid).init_quality
local f=g.databaseManager.heroReader:getRowById(b.defender_utid).init_quality
local h
local i={}
local j
if ArenaCsProxy.reportType==2 then
if b.type==0 then
local k=ArenaCsProxy:getRewardByContiNum(b.attacker_conti,ArenaCsData._configData.conti_reward)
local l={}
local m=""
for n=2,#k do
table.insert(l,k[n])
end
for o,p in ipairs(l)do
m=m..g.priceIconFactory:getNameByTable(p).."X"..g.priceIconFactory:getNumByTable(p)
end
j=string.format(lang("arenaCs_55"),
g.qualityColourConst.getColorStrByQid(e),b.attacker_uname,
b.attacker_conti,m
)
i=g.richTextUtil:hypertextToTable(j)
else
local q=ArenaCsProxy:getRewardByContiNum(b.attacker_terminal_conti,ArenaCsData._configData.terminal_conti_reward)
local r={}
local s=""
for t=2,#q do
table.insert(r,q[t])
end
for u,v in ipairs(r)do
s=s..g.priceIconFactory:getNameByTable(v).."X"..g.priceIconFactory:getNumByTable(v)
end
j=string.format(lang("arenaCs_56"),
g.qualityColourConst.getColorStrByQid(e),b.attacker_uname,
g.qualityColourConst.getColorStrByQid(f),b.defender_uname,
b.attacker_terminal_conti,s
)
i=g.richTextUtil:hypertextToTable(j)
end
else
if b.side==0 then
if b.result==1 then
j=string.format(lang("arenaCs_57"),
g.qualityColourConst.getColorStrByQid(f),b.defender_uname,
b.attacker_rank
)
i=g.richTextUtil:hypertextToTable(j)
else
j=string.format(lang("arenaCs_58"),
g.qualityColourConst.getColorStrByQid(f),b.defender_uname,
b.attacker_rank
)
i=g.richTextUtil:hypertextToTable(j)
end
else
if b.result==1 then
j=string.format(lang("arenaCs_59"),
g.qualityColourConst.getColorStrByQid(e),b.attacker_uname,
b.attacker_terminal_conti,b.defender_rank
)
i=g.richTextUtil:hypertextToTable(j)
else
j=string.format(lang("arenaCs_60"),
g.qualityColourConst.getColorStrByQid(e),b.attacker_uname
)
i=g.richTextUtil:hypertextToTable(j)
end
end
end
local w={fontSize=22}
a.reportText=g.richTextUtil:createRichTextFromTable(i,CCSizeMake(POS_CONST.w,POS_CONST.h),w)
a.reportText:setAnchorPoint(ccp(0,1))
a.panel:addChild(a.reportText)
a.reportText:setPosition(ccp(POS_CONST.x,POS_CONST.y))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_watchReport"]=
function()
g.battleManager:playFightReport({fightReportId=a.data.brid})
end
return b
end
function createTabSound(a)
local b={}
b["Button_watchReport"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
_B(_M,"clearData",3321,"dispose",3322) end)
_R("game/modules/arenaCs/ArenaCsReportPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaCsReportItem=_RM"arenaCs.ArenaCsReportItem"
TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)
super.ctor(a,b)
ArenaCsProxy:sendGetRecordList(
function()
a:initPanel()
end
)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_world_arena_report")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.contiReportBtn=a.panel:getUIByName("Button_contiReport")
a.myReportBtn=a.panel:getUIByName("Button_myReport")
local b=a.panel:getUIByName("ListView_report")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(b,ArenaCsReportItem,168,0,1,755,0)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.myReportBtn]=function()a:tabsBtnHandler(1)end
c[a.contiReportBtn]=function()a:tabsBtnHandler(2)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.myReportBtn)
a:tabsBtnHandler(1)
end
function tabsBtnHandler(a,b)
ArenaCsProxy.reportType=b
local c
if b==1 then
c=ArenaCsProxy._reportData.my
else
c=ArenaCsProxy._reportData.conti
end
a.reportLVA:resetData(c)
end
function getName(a)return g.panelNameConst.arenaCsReportPanel end
function clear(a)
ArenaCsProxy._reportData={}
if a.reportLVA then
a.reportLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/arenaCs/ArenaCsRewardPreItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
POS_CONST={60,66}
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_world_arena_rewardPre_item")
a:addChild(a.panel)
a.rankLab=a.panel:getUIByName("Label_rank")
a.rewardLV=a.panel:getUIByName("ListView_rewards")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=ArenaCsData._configData.desc
local e={}
for f=2,#b do
table.insert(e,b[f])
end
for h,i in ipairs(e)do
rewardIcon=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local j=g.priceIconFactory:getNameByTable(i)
local k=g.priceIconFactory:getPriceQualityByTypeAndID(i[1],i[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a.rankLab:setText(d[c])
end
_B(_M,"clearData",1284,"dispose",224) end)
_R("game/modules/arenaCs/ArenaCsRewardPrePanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
ArenaCsData=g.mainData.arenaCsData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaCsRewardPreItem=_RM"arenaCs.ArenaCsRewardPreItem"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_world_arena_rewardPreview")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.rankBtn=a.panel:getUIByName("Button_reward_rank")
a.killRankBtn=a.panel:getUIByName("Button_reward_kill_rank")
a.contiRankBtn=a.panel:getUIByName("Button_reward_conti_rank")
local b=a.panel:getUIByName("ListView_rewards")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,ArenaCsRewardPreItem,168,0,1,755,0)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.rankBtn]=function()a:tabsBtnHandler(1)end
c[a.killRankBtn]=function()a:tabsBtnHandler(2)end
c[a.contiRankBtn]=function()a:tabsBtnHandler(3)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.rankBtn)
a:tabsBtnHandler(1)
end
function tabsBtnHandler(a,b)
local c
if b==1 then
c="pos_rank_reward"
elseif b==2 then
c="kill_rank_reward"
elseif b==3 then
c="conti_rank_reward"
end
a.rewardLVA:resetData(ArenaCsData._configData[c])
end
function getName(a)return g.panelNameConst.arenaCsRewardPrePanel end
_B(_M,"clear",2254) end)
_R("game/modules/arenaCs/EnArenaCsProxy",function(...) module(...,seeall("lib.Class"),_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
_ins=nil
_B(_M,"ins",951)
function enterArenaCs(a,b)ArenaCsProxy:enterArenaCs(b)end end)
