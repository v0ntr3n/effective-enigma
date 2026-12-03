local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/raffle/RaffleBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
DropItemCell=_RM"copy.common.DropItemCell"
RaffleConst=_RC"RaffleConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
function ctor(a,b,c)
super.ctor(a)
a._data=c["data"]
a._pos=c["pos"]
a.hot_pos=c["hot_pos"]
a._id=c["typeid"]
a._proxy=RaffleProxy:ins()
Logger.showInfo("self._data---%s",a._data)
a:_initLayout()
a:setOutSideClose(true)
a:addNoter()
end
function addNoter(a)regNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,a.cbRaffleRefresh,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,a)end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100,27)
local b=a._data.reward
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
local c=a._data.need_luck
a._numLbl=a._panel:getUIByName("Label_choujiangNum")
a._numLbl:setText(c)
local d=a._panel:getUIByName("Label_title")
d:setText(lang("vip_raffle_box"))
g.util.addLabelStroke(d,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Panel_strongh2"):setVisible(false)
a._panel:getUIByName("Panel_choujiang"):setVisible(true)
local e=a._panel:getUIByName("Button_confirm")
e:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if a._data.state==-1 then
local f=ImageView:create()
f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
f:setScale(0.75)
e:setVisible(false)
e:getParent():addChild(f)
f:setPosition(ccp(e:getPositionX(),e:getPositionY()))
a._numLbl:setColor(ccc3(0,255,0))
else
if a._data.state==1 then
e:setTouchEnabled(true)
a._numLbl:setColor(ccc3(0,255,0))
g.util:shader(e,0)
else
e:setTouchEnabled(false)
a._numLbl:setColor(ccc3(255,0,0))
g.util:shader(e,1)
end
end
end
_B(_M,"_setItemContainerData",7517,"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933)
function _getReward(a)
local b=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._data.reward)
a:close()
end
if a._id==3 then
a._proxy:sendReceiveLuckHeroLimit(a._data.need_luck,b,a.hot_pos-1)
else
a._proxy:sendReceiveLuckHeroRed(a._data.need_luck,b,a.hot_pos-1)
end
end
function cbRaffleRefresh(a)
a.luck_info=a._proxy:getLuckInfoOfLimit(RaffleConst.RAFFLE_VIP_ID,a.hot_pos)
a._data=a.luck_info[a._pos]
end
function getName(a)return g.panelNameConst.raffleBoxRewardPanel end
_B(_M,"dispose",1025) end)
_R("game/modules/raffle/RaffleGetPanel",function()return function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
RaffleConst=_RC"RaffleConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RaffleHeroCell=_RM"raffle.RaffleHeroCell"
RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"
RaffleTitlePanel=_RM"raffle.RaffleTitlePanel"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TemplateItem=_RS"item.TemplateItem"
BaseSkillIcon=_RS"icon.BaseSkillIcon"
LabelTyperDecorate=_RU"LabelTyperDecorate"
UIEffectUtil=_RU"UIEffectUtil"
RaffleTipsItem=_RM"raffle.RaffleTipsItem"
ActRecruitmentProxy=_RM"activity.actRecruitment.ActRecruitmentProxy"
RaffleMessageItem=_RM"raffle.raffleMessage.RaffleMessageItem"
_proxy=nil
FrameRate=60
TagIdx=1
function addNoter(a)
regNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a.sucessRaffle,a)
regNotification(g.noteConst.NOTE_RAFFLE_REFRESH_PANEL,a.refreshPanel,a)
regNotification(g.noteConst.NOTE_END_CD_TIME,a.timeendNoter,a)
regNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a.timeendNoter,a)
regNotification(g.noteConst.NOTE_RAFFLE_SHOW_HERO,a.showSingleHero,a)
regNotification(g.noteConst.RAFFLE_CHOOSECELLCALL,a.onChooseCall,a)
regNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,a.cbReceiveSucess,a)
regNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,a.showRedPoint,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.resetCost,a)
end
function removeNoter(a)
removeNotification(g.noteConst.RAFFLE_CHOOSECELLCALL,a)
removeNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a)
removeNotification(g.noteConst.NOTE_RAFFLE_REFRESH_PANEL,a)
removeNotification(g.noteConst.NOTE_END_CD_TIME,a)
removeNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a)
removeNotification(g.noteConst.NOTE_RAFFLE_SHOW_HERO,a)
removeNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,a)
removeNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"addBindable",1710,"removeBindable",1088)
function loadRes(a)
g.assetManager:loadRes("raffle/choujiangTX_juanzhou")
g.assetManager:loadRes("heroProgress/baowuhuodeTX_up")
g.assetManager:loadRes("raffle/Bossxz_lizi")
g.assetManager:loadRes("heroProgress/baowuhuodeTX_down")
g.assetManager:loadRes("raffle/chouyingxiongTX_mengban")
end
function removeRes(a)
g.assetManager:removeRes("raffle/choujiangTX_juanzhou")
g.assetManager:removeRes("heroProgress/baowuhuodeTX_up")
g.assetManager:removeRes("raffle/Bossxz_lizi")
g.assetManager:removeRes("heroProgress/baowuhuodeTX_down")
g.assetManager:removeRes("raffle/chouyingxiongTX_mengban")
end
function dispose(a)
sendNotification(g.noteConst.NOTE_VISABLE_RAFFLE_MAIN,true)
g.guideManager:unregister(a)
a.costTypeTen=nil
a._proxy=nil
a.icon_trooper=nil
a.float_soundid=nil
a:removeNoter()
a:removeRes()
a:removeSignalHero()
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")
if a.item_tip~=nil then
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
end
if a.timeId then
g.timerManager:removeTimer(a.timeId)
end
if a.title_tb then
for b,c in pairs(a.title_tb)do
if c~=nil then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
end
if a.hero_tb then
for d,e in pairs(a.hero_tb)do
if e~=nil then
e:dispose()
e:removeFromParentAndCleanup(true)
end
end
end
if a.hero_touch then
for f,h in pairs(a.hero_touch)do
if h~=nil then
h:dispose()
h:removeFromParentAndCleanup(true)
end
end
end
g.spineSpriteManager:clearSpineCache()
a:removeBindable()
a.RaffleMessageItem:dispose()
super.dispose(a)
end
_B(_M,"removeArm",1601)
function removeSignalHero(a)
if a._signal_hero then
a._signal_hero:dispose()
a._signal_hero:removeFromParentAndCleanup(true)
end
a._signal_hero=nil
if a.countryIcon then
a.countryIcon:dispose()
a.countryIcon:removeFromParentAndCleanup(true)
end
a.countryIcon=nil
if a.career_icon then
a.career_icon:removeFromParentAndCleanup(true)
end
a.career_icon=nil
end
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=RaffleProxy:ins()
a.act_proxy=ActRecruitmentProxy:ins()
a.icon_trooper=nil
a.hero_tb=nil
a.title_tb=nil
a.hero_touch=nil
a.float_soundid=nil
a._raffle_id=c[1]
a.showFlag=c[2]
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")
a.runHeros=a._proxy:getRunHeros(a._raffle_id)
a.countryIcon=nil
a.curShowIdx=1
a.firstbuy=true
a.maxShowIdx=#(a.runHeros)
a:loadRes()
a:initLayout()
a:initResources()
a:addNoter()
a:addBindable()
a.RaffleMessageItem=RaffleMessageItem:new(a._raffle_id)
a:addWidget(a.RaffleMessageItem)
a.RaffleMessageItem:setPosition(ccp(816,78))
end
function showFinished(a)
sendNotification(g.noteConst.NOTE_VISABLE_RAFFLE_MAIN,false)
g.guideManager:register(a)
a:initRedPoint()
end
function initLayout(a)
a.Img_title_tro="word/public_word_title_zhanjiangzhaomu.png"
a.Img_title_god="word/public_word_title_mingjiangzhaomu.png"
a.Img_review_tro="word/public_word_zhanjiangyulan.png"
a.Img_review_god="word/public_word_mingjiangyulan.png"
a._panel=g.baseJsonUI:new("UI_recruit_get")
a:addWidget(a._panel)
a.bg_path_arm=g.resPathConst.PublicSource.."big/big_bg_jiuguan.jpg"
a.bg_path=g.resPathConst.UiSource.."recuit/recuit_bg2.jpg"
a.img_fazhen=a._panel:getUIByName("Image_fazhen")
a.img_fazhen:setVisible(false)
a.img_bg=a._panel:getUIByName("Image_bg")
a.img_bg_hengfu=a._panel:getUIByName("Image_titleBg")
a.img_dazhe=a._panel:getUIByName("Image_dazhe")
a.img_dazhe:setVisible(false)
UIEffectUtil:playBreathing(a.img_dazhe,0.75)
a.tfd_dazhe=a._panel:getUIByName("Label_18")
a.img_title=a._panel:getUIByName("Image_titleName")
a.img_title_bg=a._panel:getUIByName("Image_titleNameBg")
a.btn_review=a._panel:getUIByName("Button_yulan")
a.btn_ten=a._panel:getUIByName("Button_ten")
a.btn_one=a._panel:getUIByName("Button_one")
a.quickBtn=a._panel:getUIByName("Button_quickBuy")
a.btn_again=a._panel:getUIByName("Button_again")
a.btn_confirm=a._panel:getUIByName("Button_confirm")
a.btn_back=a._panel:getUIByName("Button_back")
a.btn_scan=a._panel:getUIByName("Button_chakanxinxi")
a.pos_hero=a._panel:getUIByName("Panel_hero")
a._panel_hero_name=a._panel:getUIByName("Image_nameBg")
a._tfd_hero_name=a._panel:getUIByName("Label_name")
a._panel_profession=a._panel:getUIByName("Panel_career")
a._panel_country=a._panel:getUIByName("Panel_country")
a.img_cost_left=a._panel:getUIByName("Image_icon1")
a.tfd_cost_left=a._panel:getUIByName("Label_price1")
a.tfd_cost_free=a._panel:getUIByName("Label_cost_num")
a.img_cost_right=a._panel:getUIByName("Image_icon2")
a.tfd_cost_right=a._panel:getUIByName("Label_price2")
a.tfd_price=a._panel:getUIByName("Label_price")
a.tfd_word3=a._panel:getUIByName("Label_word3")
a.tfd_word4=a._panel:getUIByName("Label_word4")
a.tfd_times=a._panel:getUIByName("Label_times")
a.tfd_times:setPosition(ccp(a.tfd_times:getPositionX()+5,a.tfd_times:getPositionY()))
a.tfd_pinzhi=a._panel:getUIByName("Label_pinzhi")
local b,c=a.tfd_word3:getPosition()
local d=a.tfd_word3:getSize()
a.tfd_times:setPosition(ccp(b+d.width/2+a.tfd_times:getSize().width/2+10,c))
b,c=a.tfd_times:getPosition()
d=a.tfd_times:getSize()
a.tfd_word4:setPosition(ccp(b+d.width/2+a.tfd_word4:getSize().width/2+2,c))
b,c=a.tfd_word4:getPosition()
d=a.tfd_word4:getSize()
a.tfd_pinzhi:setPosition(ccp(b+d.width/2+a.tfd_pinzhi:getSize().width/2+10,c))
a.panel2=a._panel:getUIByName("Panel_2")
a.panel2:setZOrder(30)
a.img_light=a._panel:getUIByName("Image_light")
a.img_light:setZOrder(20)
a.btn_act=a._panel:getUIByName("Button_zhanxiannashi")
a.img_luck=a._panel:getUIByName("Image_luckBg")
a.img_luck:setZOrder(200)
a.pro_luck=a._panel:getUIByName("Image_luckProgress")
a.probar_luck=a._panel:getUIByName("ProgressBar_5")
a.tfd_luck=a._panel:getUIByName("Label_luckJinDu")
a.tfd_pro_luck=a._panel:getUIByName("Label_luckName")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStrokeHex(a.tfd_price,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_word3,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_word4,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_times,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_pinzhi,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_cost_left,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_cost_free,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_cost_right,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_pro_luck,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_luck,"4d2c0f")
a.img_token_bg=a._panel:getUIByName("Image_cost_bg")
a.img_token_bg:setVisible(false)
a.lb_have_token=a._panel:getUIByName("Label_token_num")
g.util.addLabelStrokeHex(a.lb_have_token,"000000")
a._signal_effect_pos=ccp(a.pos_hero:getPositionX(),a.pos_hero:getPositionY()+70)
a:updateBtn()
a:updateFlag(a.showFlag)
a:updateCost()
a:updateGoal()
if a.showFlag==RaffleConst.RAFFLE_PER then
a:heroReviewTimer()
end
a:updateActState()
end
_B(_M,"initResources",2,"onChooseCall",36,"cbReceiveSucess",36)
function resetCost(a)
Logger.showInfo("resetCost--")
a._proxy:resetCostTipsByIdAndType(RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_SIGNAL)
a._proxy:resetCostTipsByIdAndType(RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_SIGNAL)
a._proxy:resetCostTipsByIdAndType(RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_MULTILE)
a:updateCost()
end
function btnTouchEnabld(a,b)
a.btn_one:setTouchEnabled(b)
a.btn_ten:setTouchEnabled(b)
a.btn_back:setTouchEnabled(b)
a.btn_again:setTouchEnabled(b)
a.btn_confirm:setTouchEnabled(b)
end
function updateActState(a)
if g.SDKUtil.getAppleReviewState()==true then
a.btn_act:setVisible(false)
else
if a.showFlag==RaffleConst.RAFFLE_PER then
if a.act_proxy:checkActTimeOver()==false then
a.btn_act:setVisible(true)
else
a.btn_act:setVisible(false)
end
else
a.btn_act:setVisible(false)
end
end
end
function initRedPoint(a)
local b={60,60}
local c=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.icon_trooper=ImageView:create()
a.icon_trooper:setAnchorPoint(CCPoint(0,0));
a.icon_trooper:loadTexture(c)
a.icon_trooper:setPosition(ccp(b[1],b[2]))
a.btn_act:addChild(a.icon_trooper)
a.icon_trooper:setVisible(a.act_proxy:checkShowRedPoint())
Logger.showInfo("XIANSHIHONGDAIN")
end
function showRedPoint(a,b)
if a.icon_trooper==nil then
return
end
local c=b.data
if c["key"]==g.activityConst.ACTIVITY_3 then
Logger.showInfo("SHEZHIXIANSHIHONGDAIN--%s",c["isShow"])
a.icon_trooper:setVisible(c["isShow"])
end
end
function updateFlag(a,b)
local c=false
local d=false
if b==RaffleConst.RAFFLE_PER then
c=true
d=false
else
c=false
d=true
end
a.btn_review:setVisible(c)
a.img_cost_right:setVisible(c)
a.tfd_cost_right:setVisible(c)
a.img_title_bg:setVisible(c)
a._panel_hero_name:setVisible(d)
a.tfd_price:setVisible(d)
a.btn_scan:setVisible(d)
a.img_bg_hengfu:setVisible(d)
end
function heroReviewTimer(a)
a.TagIdx=1
a.hero_tb={}
a.title_tb={}
a.hero_touch={}
a.img_light:setVisible(true)
if a._raffle_id==RaffleConst.RAFFLE_TROOPERS_ID then
a:playHeroReview()
else
a:playHeroReviewLihui()
end
end
local function cleanupPreviewUnit(a,b,c,d,e)
a.title_tb[b]=nil
c:dispose()
c:removeFromParentAndCleanup(true)
a.hero_tb[b]=nil
d:dispose()
d:removeFromParentAndCleanup(true)
a.hero_touch[b]=nil
e:dispose()
e:removeFromParentAndCleanup(true)
end
function _playHeroReviewInternal(a,b)
local c=a.runHeros[a.curShowIdx]
a.curShowIdx=a.curShowIdx%a.maxShowIdx+1
local d=g.databaseManager.heroReader:getInfoById(c)
local e=d["motion_id"]
local f=RaffleTitlePanel:new()
f:setHeroData(c)
f:setPosition(b and ccp(g.config.visibleSize.width-60,310)or ccp(g.config.visibleSize.width-130,280))
f:setZOrder(90)
local h=nil
if b and d["lh_id"]~=nil then
h=g.spineSpriteManager:getLihuiSprite(d["lh_id"])
a._panel:addChild(h)
else
local i={type=g.modelConst.MT_NPC,motion_id=e,npcData={},is_scale=d["is_scale"]}
h=g.actionDisplayManager:getActionSprite(i)
a._panel:addNode(h)
end
local j=RaffleNewHeroItem:new()
local k=b and 1 or(a.TagIdx%2+1)
a.hero_tb[k]=h
a.title_tb[k]=f
h:setPosition(b and ccp(g.config.visibleSize.width+200,100)or ccp(g.config.visibleSize.width+50,150))
if not b then
h:setScaleY(1.5)
end
h:setZOrder(10)
j:setZOrder(100)
j:scanAndNameVisible(false)
j:setPosition(b and ccp(g.config.visibleSize.width+60,50)or ccp(g.config.visibleSize.width-90,50))
j:setCurTid(c)
j:addTouch()
a.hero_touch[k]=j
a._panel:addChild(f)
a._panel:addChild(j)
local function l()
local c=CCArray:create()
c:addObject(CCDelayTime:create(1))
c:addObject(CCCallFunc:create(function()
if b then
a:walkHeroToPosLiHui(h,f,j,ccp(-110,100),1,function()
cleanupPreviewUnit(a,k,f,h,j)
end)
else
h:setCallBack(function()end)
a:walkHeroToPos(h,f,j,ccp(-10,150),function()
cleanupPreviewUnit(a,k,f,h,j)
end)
end
end))
c:addObject(CCDelayTime:create(0.8))
c:addObject(CCCallFunc:create(function()
if b then a:playHeroReviewLihui()else a:playHeroReview()end
end))
h:runAction(CCSequence:create(c))
end
local function m()
local a=CCArray:create()
a:addObject(CCCallFunc:create(function()
if b then
l()
else
h:setCallBack(l)
h:playArmature(g.fightConst.SKILL_ANGRY_)
end
end))
h:runAction(CCSequence:create(a))
end
local n=CCArray:create()
n:addObject(CCCallFunc:create(function()
if b then
a:walkHeroToPosLiHui(h,f,j,ccp(a.pos_hero:getPositionX(),100),1.2,m)
else
a:walkHeroToPos(h,f,j,ccp(a.pos_hero:getPositionX(),150),m)
end
end))
h:runAction(CCSequence:create(n))
a.TagIdx=a.TagIdx+1
end
function playHeroReview(a)a:_playHeroReviewInternal(false)end
function playHeroReviewLihui(a)a:_playHeroReviewInternal(true)end
function updateBtn(a)
if a.showFlag==RaffleConst.RAFFLE_PER then
a.btn_one:setVisible(true)
a.btn_ten:setVisible(true)
a.btn_again:setVisible(false)
a.btn_confirm:setVisible(false)
else
a.btn_one:setVisible(false)
a.btn_ten:setVisible(false)
a.btn_again:setVisible(true)
a.btn_confirm:setVisible(true)
end
end
_B(_M,"buyTokenHandler",2)
function createEventTable(a)
local b={}
b["Button_yulan"]=function()a:reviewHandler()end
b["Button_back"]=function()a:backHandler()end
b["Button_one"]=function()a:click_one()end
b["Button_quickBuy"]=function()a:quickBuy()end
b["Button_ten"]=function()a:click_ten()end
b["Button_again"]=function()a:click_again()end
b["Button_confirm"]=function()a:click_confirm()end
b["Button_chakanxinxi"]=function()a:scanHandler()end
b["Button_zhanxiannashi"]=function()a:toActHandler()end
b["Image_plus"]=function()a:buyTokenHandler()end
b["Button_gongshi"]=function()
if a._raffle_id==RaffleConst.RAFFLE_TROOPERS_ID then
g.moduleManager.open(g.panelNameConst.raffleGongShiPanel,1)
else
g.moduleManager.open(g.panelNameConst.raffleGongShiPanel,2)
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_one"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quickBuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ten"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_again"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_chakanxinxi"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanxiannashi"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_plus"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gongshi"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"toActHandler",2088,"reviewHandler",1722)
function leftRaffleHandler(a)
if a.btn_left:getTitleText()==lang("raffle_one_time")then
a:oneRaffleHandler()
a:sendStatOnce()
elseif a.btn_left:getTitleText()==lang("raffle_one_again")then
a:oneRaffleHandler()
a:sendStatAgain()
end
end
function rightRaffleHandler(a)
if a.btn_right:getTitleText()==lang("raffle_ten_times")then
a:tenRaffleHandler()
a:sendStatTen()
elseif a.btn_right:getTitleText()==lang("ok")then
a:backHandler()
end
end
function click_one(a)
a:oneRaffleHandler()
a:sendStatOnce()
a.RaffleMessageItem:setState()
end
_B(_M,"quickBuy",2)
function click_again(a)
if a.float_soundid then
AudioEngine.stopEffect(a.float_soundid)
end
if a.item_tip~=nil then
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
end
a:oneRaffleHandler()
a:sendStatAgain()
end
function click_ten(a)
a:tenRaffleHandler()
a:sendStatTen()
a.RaffleMessageItem:setState()
end
function click_confirm(a)
if a.float_soundid then
AudioEngine.stopEffect(a.float_soundid)
end
if a.item_tip~=nil then
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
end
a:backHandler()
end
_B(_M,"oneRaffleHandler",2,"tenRaffleHandler",2)
function sucessRaffle(a,b)
local c=b["data"]
if c["type"]==RaffleConst.RAFFLE_SIGNAL then
a._original_data=a._proxy:getRaffleData()
a:openResultPanel()
elseif c["type"]==RaffleConst.RAFFLE_MULTILE then
a:openTenResultPanel(c)
end
a:updateCost()
a:updateBtn()
a:updateGoal()
a:updateRewardCopper()
a:setLuckInfo()
end
function refreshPanel(a,b)
a:updateCost()
a:updateBtn()
a:updateRewardCopper()
end
_B(_M,"setLuckInfo",2,"openResultPanel",2)
function openTenResultPanel(a,b)
g.moduleManager.open(g.panelNameConst.raffleGetPanelTen,{b["id"],b["type"]})
end
function playHero(a)
a:btnTouchEnabld(false)
a:removeSignalHero()
local b=a._original_data[1]
local c=b
local d,e,f=a:getCurPlayData(c)
a._hero_id=f
a.template_id=e
if e then
local h=0
local i=nil
local j=nil
local k=g.databaseManager.heroReader:getInfoById(e)
i=k["draw_sound"]
h=k["init_quality"]or 0
if tonumber(h)>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
j=true
else
j=false
end
local l=function()
if k["zhanshi_lihui"]==1 then
local b=g.databaseManager.heroReader:getInfoById(e)
local c=function()
if a and not tolua.isnull(a)and a._signal_hero then
a._signal_hero:setVisible(true)
end
end
a:playHeroShadowAct(c)
local d=function()
local b=g.mainData.raffleData:getAddLuckNumOfGod(a._raffle_id)
local c=g.mainData.raffleData:getCurBoomNumOfGod(a._raffle_id)
a:playLuckTip(c,b)
a:showInAppComment()
end
g.guideManager:nextStep(a._guideDto)
if b["zhanshi_lihui"]==1 then
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanelRaffle,{e,f,d,false,audio=false})
else
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanel,{e,f,d,false,audio=false})
end
a.firstbuy=false
else
local h=function()
local b=g.mainData.raffleData:getAddLuckNumOfGod(a._raffle_id)
local c=g.mainData.raffleData:getCurBoomNumOfGod(a._raffle_id)
a:playLuckTip(c,b)
a:showInAppComment()
if i and g.guideManager:getCurStepName()~="RaffleGetPanel"then
a._effectSoundId=AudioEngine.playEffectByID(i)
end
if a and not tolua.isnull(a)and a._signal_hero then
a._signal_hero:setVisible(true)
end
a.firstbuy=false
end
a:playHeroShadowAct(h)
end
end
a:playHeroEffect(a._signal_effect_pos,l)
end
local m=g.databaseManager.heroReader:getInfoById(e)
local n=m.init_quality
local o=m.brief
local p=ccc3(g.qualityColourConst.getColourByQualityId(n))
a.countryIcon=BaseCountryIcon:new()
a.countryIcon:setAnchorPoint(ccp(0,0))
a.countryIcon:setPosition(ccp(-20,-27))
a._panel_country:addChild(a.countryIcon)
a.countryIcon:setIdOf3Icon(m.country)
a.countryIcon:setScale(0.6)
a.career_icon=g.util:createBigCareerImg(m.career)
a.career_icon:setPosition(ccp(3,5))
a._panel_profession:addNode(a.career_icon)
a._tfd_hero_name:setText(m.name)
a._tfd_hero_name:setColor(p)
end
function getCurPlayData(a,b)
if not b then
return
end
local c,d,e
c=g.priceTypeConst.HERO
for f,h in pairs(b)do
d=tonumber(f)
e=h
end
return c,d,e
end
function playHeroEffect(a,b,c)
a:setAllChildPanelVisible(false)
a.img_fazhen:setVisible(false)
if a.firstbuy==false or a._raffle_id==RaffleConst.RAFFLE_TROOPERS_ID then
c()
return
else
a:blackBg()
a:playBgFade()
end
a.arm_juanzhou=CCArmature:create("choujiangTX_juanzhou")
local d=a.arm_juanzhou:getAnimation()
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_JUANZHOU)
d:setMovementEventCallFunc(
function(b,d)
if tonumber(d)==1 then
a.img_fazhen:setVisible(true)
if c then
c()
end
end
end
)
d:playWithIndex(0)
a._panel:addNode(a.arm_juanzhou)
a.arm_juanzhou:setPosition(ccp(g.config.visibleSize.width/2,g.config.visibleSize.height/2))
end
function playHeroShadowAct(a,b)
local c=CCArray:create()
c:addObject(CCDelayTime:create(3/FrameRate))
local d=function()
a:playHeroShadowEffect(a.template_id)
end
c:addObject(CCCallFunc:create(d))
a:runAction(CCSequence:create(c))
if a.arm_juanzhou~=nil then
a.arm_juanzhou:removeFromParentAndCleanup(true)
a.arm_juanzhou=nil
end
AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)
a.arm_shanxian=CCArmature:create("baowuhuodeTX_up")
local e=a.arm_shanxian:getAnimation()
e:setMovementEventCallFunc(
function(c,d)
if tonumber(d)==1 then
a.arm_shanxian:removeFromParentAndCleanup(true)
if b then
a:setAllChildPanelVisible(true)
a:btnTouchEnabld(true)
if a and not tolua.isnull(a)and a._signal_hero then
a._signal_hero:setVisible(false)
end
b()
end
end
end
)
e:playWithIndex(0)
a._panel:addNode(a.arm_shanxian)
a.arm_shanxian:setZOrder(150)
a.arm_shanxian:setPosition(ccp(g.config.visibleSize.width/2,g.config.visibleSize.height/2))
end
_B(_M,"playLuckTip",2)
function playHeroShadowEffect(a,b)
local c=g.databaseManager.heroReader:getInfoById(b)
local d=tonumber(c["country"])
a._hero_motion_id=c["motion_id"]
local e=c["name"]
local f=c["init_quality"]
local h=ccc3(g.qualityColourConst.getColourByQualityId(f))
local i=a._signal_effect_pos
local j=a._signal_effect_pos
local k={type=g.modelConst.MT_NPC,motion_id=a._hero_motion_id,npcData={},is_scale=c["is_scale"]}
a._signal_hero=RaffleNewHeroItem:new()
a._signal_hero:setAnchorPoint(ccp(0.5,0.3))
a._signal_hero:scanAndNameVisible(false)
a._signal_hero:setHeroData(b)
a._signal_hero:setPosition(i)
a._signal_hero:setScale(1.2)
a._signal_hero:setPosition(i)
a._panel:addChild(a._signal_hero)
a._signal_hero:setVisible(false)
local l=CCSprite:create(string.format("%s%s.png",g.resPathConst.GameImage,c.all_pic))
local m=g.databaseManager.pictureOffsetReader:getPictureInfoById(c.pic_offset_id)
a._panel:addNode(l)
l:setAnchorPoint(ccp(m.anchorOffset[1]/l:getContentSize().width,m.anchorOffset[2]/l:getContentSize().height))
l:setPosition(i)
l:setScale(0.7)
l:setZOrder(90)
local n=CCSprite:create(string.format("%s%s.png",g.resPathConst.GameImage,c.all_pic))
n:setAnchorPoint(ccp(m.anchorOffset[1]/l:getContentSize().width,m.anchorOffset[2]/l:getContentSize().height))
n:setPosition(i)
n:setScale(0.7*2.75)
n:setOpacity(0.3*255)
n:setZOrder(100)
a._panel:addNode(n)
local o=CCArray:create()
o:addObject(CCScaleTo:create(4/FrameRate,4*0.5))
o:addObject(CCScaleTo:create(32/FrameRate,4.2*0.5))
o:addObject(CCEaseBounceOut:create(CCScaleTo:create(4/FrameRate,1.2)))
local p=function()
a:shakeScreen()
a:playDownSmoke()
a._signal_hero:setVisible(true)
l:removeFromParentAndCleanup(true)
end
o:addObject(CCCallFunc:create(p))
l:runAction(CCSequence:create(o))
local q=CCArray:create()
q:addObject(CCScaleTo:create(8/FrameRate,4.64*0.7))
q:addObject(CCScaleTo:create(26/FrameRate,5.15*0.7))
local r=function()
n:runAction(
CCSpawn:createWithTwoActions(CCFadeTo:create(8/FrameRate,1),
CCScaleTo:create(8/FrameRate,7.1))
)
end
q:addObject(CCCallFunc:create(r))
local s=function()
n:removeFromParentAndCleanup(true)
end
q:addObject(CCCallFunc:create(s))
n:runAction(CCSequence:create(q))
end
function playDownSmoke(a)
Logger.showInfo("playDownSmoke-----")
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_GET_HERO)
a.arm_smoke=CCArmature:create("baowuhuodeTX_down")
local b=a.arm_smoke:getAnimation()
b:playWithIndex(0)
a._panel:addNode(a.arm_smoke)
a.arm_smoke:setZOrder(60)
a.arm_smoke:setScale(1)
a.arm_smoke:setPosition(ccp(g.config.visibleSize.width/2,g.config.visibleSize.height/2))
end
function shakeScreen(a)
a.lay_bg_black=CCLayerColor:create(ccc4(0,0,0,255),g.config.designSize.width+500,g.config.designSize.height+1500)
a.lay_bg_black:setColor(ccc3(0,0,0))
a.lay_bg_black:setPosition(ccp(-100,-500))
a.lay_bg_black:setAnchorPoint(ccp(0,0))
a._panel:addNode(a.lay_bg_black)
a.lay_bg_black:setZOrder(-10)
local b=1
local c=2.1
local d=2/60
local e=CCArray:create()
e:addObject(CCEaseBounceOut:create(CCMoveBy:create(d,ccp(-10*c,-10*c))))
e:addObject(CCEaseBounceOut:create(CCMoveBy:create(d*2,ccp(20*c,20*c))))
e:addObject(CCEaseBounceOut:create(CCMoveBy:create(d,ccp(-10*c,-10*c))))
a._panel:runAction(CCSequence:create(e))
end
_B(_M,"blackBg",7027)
function playBgFade(a)
local b=CCArray:create()
b:addObject(CCDelayTime:create(145/FrameRate))
b:addObject(CCFadeTo:create(1/FrameRate,1*255))
b:addObject(CCDelayTime:create(24/FrameRate))
b:addObject(CCFadeTo:create(23/FrameRate,0))
a.lay_bg:runAction(CCSequence:create(b))
end
function setAllChildPanelVisible(a,b)
a.panel2:setVisible(b)
a.btn_scan:setVisible(b)
if a._resourcesUI~=nil and tolua.isnull(a._resourcesUI)~=nil then
a._resourcesUI:setVisible(b)
end
end
_B(_M,"checkInfo",2)
function getName(a)return g.panelNameConst.raffleGetPanel end
function scanHandler(a)
if a._hero_id and tonumber(a._hero_id)>0 then
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{a._hero_id,is_show_only_page_info=true
,bg_path=g.resPathConst.PublicSource.."big/big_bg_jiuguan.jpg"})
end
end
function getFragInfoFromTid(a,b)
local c=g.databaseManager.heroReader:getInfoById(b)
local d=g.databaseManager.heroReader:getInfoById(c["hero_fragment"])
local e=TemplateItem:new()
e:initData(d,1)
local f={}
f.isNotOpenOtherModule=false
f.item=e
g.moduleManager.open(g.panelNameConst.heroFragmentTips,f)
end
function walkHeroToPos(a,b,c,d,e,f)
b:playArmature(g.fightConst.MOVE_)
b:setScaleX(-1.5)
local h=ccp(b:getPositionX(),b:getPositionY());
local i=ccpSub(e,h);
local j=ccpDistance(e,h);
local k=2
local function l(a)
if f then
f()
end
b:playArmature(g.fightConst.STAND_)
end
local m=CCCallFuncN:create(l);
local n=CCMoveBy:create(k,i);
local o=CCArray:create()
o:addObject(n)
o:addObject(m)
b:runAction(CCSequence:create(o))
local p=CCMoveBy:create(k,ccp(i.x,0));
local q=CCArray:create()
q:addObject(p)
c:runAction(CCSequence:create(q))
local r=CCMoveBy:create(k,ccp(i.x,0));
local s=CCArray:create()
s:addObject(r)
d:runAction(CCSequence:create(s))
end
function walkHeroToPosLiHui(a,b,c,d,e,f,g)
local h=ccp(b:getPositionX(),b:getPositionY());
local i=ccpSub(e,h);
local j=ccpDistance(e,h);
local k=4
local function l(a)
if g then
g()
end
end
local m=CCCallFuncN:create(l);
local n=CCEaseInOut:create(CCMoveBy:create(k,i),2);
local o=CCArray:create()
o:addObject(n)
o:addObject(m)
b:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(k,f),
CCSequence:create(o)))
local p=CCEaseInOut:create(CCMoveBy:create(k,ccp(i.x,0)),2);
local q=CCArray:create()
q:addObject(p)
c:runAction(CCSequence:create(q))
local r=CCEaseInOut:create(CCMoveBy:create(k,ccp(i.x,0)),2);
local s=CCArray:create()
s:addObject(r)
d:runAction(CCSequence:create(s))
end
function showSingleHero(a)
if a._signal_hero~=nil then
a._signal_hero:setVisible(true)
end
end
_B(_M,"_getHeroInfo",1372)
function getSkillDes(a,b)return b["short_des"]end
_B(_M,"updateGoal",2,"updateCost",2,"timeendNoter",597,"updateRewardCopper",2,"sendStatOnce",2,"sendStatAgain",2,"sendStatTen",2)
function getGuideName(a)return"RaffleGetPanel"end
function guideProcess(a,b)
a._guideDto=b
local c=nil
if b.subFlag==5 then
else
if b.subFlag==2 then
c=a.btn_one
elseif b.subFlag==1 then
c=a.btn_back
elseif b.subFlag==11 then
c=a.btn_confirm
end
local d,e=c:getPosition()
local f=c:getSize()
local h=nil
if b.subFlag==2 then
h=c:getParent():convertToWorldSpace(ccp(d,e))
else
h=c:getParent():convertToWorldSpace(ccp(d,e))
end
local i=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(i,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(i,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(i,f.width/2,f.height/2)
end
end
_B(_M,"guideClear",108)
function showInAppComment(a)
local b=g.databaseManager.currentConfigReader:getRaffleEvaluate()
for c,d in pairs(a._original_data[1]or{})do
for e,f in ipairs(b)do
if tonumber(c)==tonumber(f)then
return g.SDKUtil.showInAppComment()
end
end
end
end end end,true)
_R("game/modules/raffle/RaffleGetPanelTen",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
RaffleConst=_RC"RaffleConst"
RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"
RaffleHighHeroPanel=_RM"raffle.RaffleHighHeroPanel"
RaffleHighHeroPanelRaffle=_RM"raffle.RaffleHighHeroPanelRaffle"
UIEffectUtil=_RU"UIEffectUtil"
RaffleTipsItem=_RM"raffle.RaffleTipsItem"
FrameRate=60
function loadRes(a)
g.assetManager:loadRes("raffle/choujiangTX_juanzhou")
g.assetManager:loadRes("raffle/choujiangTX_shilian_up")
g.assetManager:loadRes("raffle/choujiangTX_shilian_down")
g.assetManager:loadRes("raffle/choujiangTX_beiguang")
end
function removeRes(a)
g.assetManager:removeRes("raffle/choujiangTX_juanzhou")
g.assetManager:removeRes("raffle/choujiangTX_shilian_up")
g.assetManager:removeRes("raffle/choujiangTX_shilian_down")
g.assetManager:removeRes("raffle/choujiangTX_beiguang")
end
function dispose(a)
a._proxy=nil
a._cur_raffle_id=nil
a._original_data=nil
a._cur_index=nil
a._template_id=nil
a._items=nil
a._cur_pos=nil
a._signal_hero=nil
a._signal_effect_pos=nil
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")
if a.item_tip~=nil then
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
end
if a._quit_call_back then
a._quit_call_back()
end
if a.arm_juanzhou then
a.arm_juanzhou:removeFromParentAndCleanup(true)
a.arm_juanzhou=nil
end
if a.arm_chuxian then
a.arm_chuxian:removeFromParentAndCleanup(true)
a.arm_chuxian=nil
end
a._quit_call_back=nil
g.numberUtil:killAllMotions()
a:removeRes()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=RaffleProxy:ins()
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")
if c and type(c)=="table"then
a._cur_raffle_id=c[1]
a._panel_type=c[2]
a._original_data=c[3]
a._quit_call_back=c[4]
end
end
_B(_M,"showFinished",2725)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_recruit_tenBg")
a:addWidget(a._panel)
a.bg_path_arm=g.resPathConst.PublicSource.."big/big_bg_jiuguan.jpg"
a.tfd_copper=a._panel:getUIByName("Label_3_0")
a.img_title=a._panel:getUIByName("Image_titleBg")
a._bg=a._panel:getUIByName("Panel_2")
a.img_bg=a._panel:getUIByName("Image_bg")
a.img_bg:loadTexture(a.bg_path_arm)
a._signal_effect_pos=ccp(570,230)
a.pro_luck=a._panel:getUIByName("Image_luckProgress")
a.probar_luck=a._panel:getUIByName("ProgressBar_5")
a.tfd_luck=a._panel:getUIByName("Label_luckJinDu")
a.tfd_pro_luck=a._panel:getUIByName("Label_luckName")
g.util.addLabelStrokeHex(a.tfd_luck,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_pro_luck,"4d2c0f")
a.pro_luck:setVisible(false)
a.tfd_pro_luck:setVisible(false)
if a._cur_raffle_id==RaffleConst.RAFFLE_GOD_ID then
a.cur_luck_num=a._proxy:getCurLuckNumOfGod(a._cur_raffle_id)
local b=a._raffle_id or a._cur_raffle_id
a.luck_per=g.mainData.raffleData:getPerLuckNumOfGod(b)
a:updateLuck(a.luck_per)
end
local c,d=a._proxy:getRewardCopperByIdAndType(a._cur_raffle_id,RaffleConst.RAFFLE_MULTILE)
a.tfd_copper:setText(string.format(lang("raffle_limit_title"),d))
a:readyPlayHero()
a:playJuanzhouEffect()
a.bgCanTouch=false
a._bg:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
if a.bgCanTouch==true then
Logger.showInfo("self.bgCanTouch--")
a:backHandler()
end
end
end)
a:whiteBg()
end
_B(_M,"whiteBg",7162)
function close(a)
g.moduleManager.close(g.panelNameConst.raffleGetPanelTro)
g.moduleManager.close(g.panelNameConst.raffleGetPanelGod)
super.close(a)
end
_B(_M,"playWhiteBg",6403,"blackBg",7027,"playBgFade",6465)
function playJuanzhouEffect(a,b,c)
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_JUANZHOU)
a:setAllChildPanelVisible(false)
a:blackBg()
a:playBgFade()
a.arm_juanzhou=CCArmature:create("choujiangTX_juanzhou")
local d=a.arm_juanzhou:getAnimation()
d:setMovementEventCallFunc(
function(b,c)
if tonumber(c)==1 then
a:playWhiteBg(function()
a:playHero()a:setAllChildPanelVisible(true)
end)
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)
end
end
)
d:playWithIndex(0)
a._panel:addNode(a.arm_juanzhou)
a.arm_juanzhou:setPosition(ccp(g.config.visibleSize.width/2,g.config.visibleSize.height/2))
end
function playLuckTip(a,b,c)
a.item_tip=RaffleTipsItem:new()
local d=ccp(g.config.designSize.width/2,g.config.designSize.height/2)
local e,f=a.pro_luck:getPosition()
local h=a.pro_luck:getSize()
local i=a.pro_luck:getParent():convertToWorldSpace(ccp(e,f+h.height+50))
i=a._panel:convertToNodeSpace(i)
a.item_tip:setAnchorPoint(ccp(0.5,0.5))
a.item_tip:setPosition(d)
a.item_tip:setZOrder(900)
a._panel:addChild(a.item_tip)
local j=function()
UIEffectUtil:playMoveTo(a.item_tip,1,20,i,function()
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_FLOAT)
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
a:updateLuck(a.cur_luck_num,a.luck_per)
end)
end
a.item_tip:setData(b,c,j)
end
function updateLuck(a,b,c)
if a._cur_raffle_id==RaffleConst.RAFFLE_GOD_ID then
a.max_luck_num=a._proxy:getMaxLuckNumOfGod(a._cur_raffle_id)
a.probar_luck:setPercent(b/a.max_luck_num*100)
a.tfd_luck:setText(b.."/"..a.max_luck_num)
if c~=nil then
local d={["label"]=a.tfd_luck,["startNumber"]=c,["endNumber"]=b,["motionTime"]=0.5
,["motionSection"]=10,["maxScale"]=1.3,["strfmt"]="%d".."/"..a.max_luck_num}
g.numberUtil:numberMotion(d)
end
end
end
function readyPlayHero(a)
a._cur_index=1
a._cur_pos=ccp(40,285)
a:removeAllItems()
if RaffleConst.RAFFLE_SIGNAL==a._panel_type or RaffleConst.RAFFLE_MULTILE==a._panel_type then
a._original_data=a._proxy:getRaffleData()
end
end
_B(_M,"getCurPlayData",6401)
function playHero(a)
if not a._original_data then
return
end
if not a._cur_index then
return
end
a._template_id=nil
local b=a._original_data[a._cur_index]
if not b then
a:setOutSideClose(true)
a.bgCanTouch=true
if a._cur_raffle_id==RaffleConst.RAFFLE_GOD_ID then
a.pro_luck:setVisible(true)
a.tfd_pro_luck:setVisible(true)
end
if a._cur_raffle_id==RaffleConst.RAFFLE_GOD_ID then
local c=a._raffle_id or a._cur_raffle_id
local d=g.mainData.raffleData:getAddLuckNumOfGod(c)
local e=g.mainData.raffleData:getCurBoomNumOfGod(c)
a:playLuckTip(e,d)
end
a:showInAppComment()
end
local f=b
local h,i,j=a:getCurPlayData(f)
a._template_id=i
if i then
local k=0
local l=nil
local m=nil
local n=nil
if g.priceTypeConst.HERO==h then
n=g.databaseManager.heroReader:getInfoById(i)
l=n["draw_sound"]
k=n["init_quality"]or 0
end
if tonumber(k)>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
m=true
else
m=false
end
local o=ccp(a._cur_pos.x,a._cur_pos.y)
o.x=o.x+277*0.6*0.5+50
o.y=o.y+381*0.5-150*0.5-60
if RaffleConst.RAFFLE_MULTILE==a._panel_type then
if g.priceTypeConst.HERO==h then
if tonumber(k)>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
local p=function()
local function b()
a:quitFromHigh()
end
local c=g.databaseManager.heroReader:getInfoById(i)
if c["zhanshi_lihui"]==1 then
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanelRaffle,{i,j,b,false,mul=true,
bg_path=g.resPathConst.UiSource.."recuit/recuit_mainBg.jpg"})
else
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanel,{i,j,b,false,mul=true,
bg_path=g.resPathConst.UiSource.."recuit/recuit_mainBg.jpg"})
end
end
a:playHeroEffect(o,p,1,i)
else
local q=function()
a:playHero()
end
a:playHeroEffect(o,q,0,i)
end
end
else
end
end
end
_B(_M,"setAllChildPanelVisible",2162)
function showMultileHero(a,b)
local c=RaffleNewHeroItem:new()
c:setHeroData(b)
c:setPosition(a._cur_pos)
c:setBgScale(0.9)
c:setZOrder(50)
table.insert(a._items,c)
a._panel:addChild(c,50)
a._cur_index=a._cur_index+1
if 0==(a._cur_index-1)%5 then
a._cur_pos=ccp(40,85)
else
a._cur_pos.x=a._cur_pos.x+200
end
a:setAllHeroItemVisible(true)
c:setOpacity(0)
c:runAction(CCFadeIn:create(5/60))
end
function playHeroEffect(a,b,c,d,e)
local f=CCArray:create()
f:addObject(CCDelayTime:create(1/60))
f:addObject(CCCallFunc:create(function()
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN_LIGHT)
a:showMultileHero(e)
end))
a:runAction(CCSequence:create(f))
local h=CCArmature:create("choujiangTX_shilian_down")
a._panel:addNode(h)
h:setZOrder(20)
UIEffectUtil:delayDoCallback(a._panel,15,function()
if c then
a:setAllHeroItemVisible(true)
c()
end
end)
local i=h:getAnimation()
if d==0 then
i:play("choujiangTX_shilian_down_normal")
else
i:play("choujiangTX_shilian_down_super")
end
h:setPosition(b)
local j=CCArmature:create("choujiangTX_shilian_up")
a._panel:addNode(j)
j:setZOrder(60)
local k=j:getAnimation()
if d==0 then
k:play("choujiangTX_shilian_up_normal")
else
k:play("choujiangTX_shilian_up_super")
end
j:setPosition(b)
if d~=0 then
local l=CCArmature:create("choujiangTX_beiguang")
l:setScale(0.8)
a._panel:addNode(l)
l:setZOrder(20)
local m=l:getAnimation()
l:setPosition(ccp(b.x,b.y+50))
m:playWithIndex(0)
end
end
_B(_M,"setAllHeroItemVisible",3399,"removeSignalHero",3192,"removeAllItems",5152,"setAllBtnEnabled",36)
function backHandler(a)
Logger.showInfo("RaffleGetPanelTen backHandler")
g.moduleManager.close(g.panelNameConst.raffleGetPanelTro)
g.moduleManager.close(g.panelNameConst.raffleGetPanelGod)
g.moduleManager.close(g.panelNameConst.raffleGetPanelTen)
end
function quitFromHigh(a)a:playHero()end
function getName(a)return g.panelNameConst.raffleGetPanelTen end
function showInAppComment(a)
local b=g.databaseManager.currentConfigReader:getRaffleEvaluate()
for c,d in ipairs(a._original_data or{})do
for e,f in pairs(d)do
for h,i in ipairs(b)do
if tonumber(e)==tonumber(i)then
return g.SDKUtil.showInAppComment()
end
end
end
end
end end)
_R("game/modules/raffle/RaffleGongShiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1019)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_recruit_probability_show_cell")
a:addChild(a.panel)
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_probability=a.panel:getUIByName("Label_probability")
end
function setData(a,b,c)
super.setData(a,b,c)
a.Label_des:setText(b[1])
a.Label_probability:setText(b[2])
local d=ccc3(g.qualityColourConst.getColourByQualityId(b[3]))
a.Label_des:setColor(d)
a.Label_probability:setColor(d)
end end)
_R("game/modules/raffle/RaffleGongShiPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RaffleGongShiCell=_RM"raffle.RaffleGongShiCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.id=c
a:initLayout()
a:initData()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_recruit_probability_show")
a:addWidget(a._panel)
a.ListView_show=a._panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,RaffleGongShiCell,66,1,1,66,0)
end
function initData(a)
local b=g.databaseManager.raffleProbabilityReader:getRowById(a.id)
a.listData={}
for c=1,b.number do
table.insert(a.listData,b["content"..c])
end
a._listViewAdapter:resetData(a.listData)
end
function getName(a)return g.panelNameConst.raffleGongShiPanel end
_B(_M,"dispose",1271) end)
_R("game/modules/raffle/RaffleHeroCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_hero_armature=nil
_hero_motion_id=nil
_template_id=nil
function dispose(a)
a:clearArmature()
a._hero_motion_id=nil
a._template_id=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_card_hero")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_name=a._panel:getUIByName("Label_name")
end
function setData(a,b)
if b then
a._template_id=b
a:updateCell()
end
end
_B(_M,"updateCell",7326,"clearArmature",4622) end)
_R("game/modules/raffle/RaffleHighHeroPanel",function(...) module(...,_SU"BasePanel",_PS)RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"BaseSkillIcon=_RS"icon.BaseSkillIcon"BaseCountryIcon=_RS"icon.BaseCountryIcon"LabelTyperDecorate=require"ui.LabelTyperDecorate"UIEffectUtil=require"ui.UIEffectUtil"FrameRate=60
function dispose(a)g.guideManager:unregister(a)a._template_id=nil a._hero_id=nil a.heroInfo=nil a:removeSignalHero()a:removeIcons()a:removeRes()super.dispose(a)end
_B(_M,"removeSignalHero",3192)
function removeIcons(a)if a.Icon_skill then a.Icon_skill:dispose()a.Icon_skill:removeFromParentAndCleanup(true)end a.Icon_skill=nil end
function ctor(a,b,c)super.ctor(a)if c and type(c)=="table"then a._template_id=c[1]a._hero_id=c[2]a._cb=c[3]a._type=c[4]a._mul=c.mul a.bg_path=g.resPathConst.PublicSource.."big/big_bg_jiuguan.jpg"a._blackbg=c.black_bg a._audio=c.audio end a:loadRes()end
function showFinished(a)super.showFinished(a)a:initLayout()g.guideManager:register(a)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_recruit_goodHero"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._bg=a._panel:getUIByName"Image_bg"a._bg:setVisible(true)a._img_deco=a._panel:getUIByName"Image_deco"a._img_deco:setZOrder(5)a._panel_hero=a._panel:getUIByName"Panel_hero"a._tfd_des=a._panel:getUIByName"Label_heroDes"a._img_skill=a._panel:getUIByName"Image_icon"a._icon_size_w=a._img_skill:getSize().width a._tfd_skillname=a._panel:getUIByName"Label_skillName"a._tfd_skill_des=a._panel:getUIByName"Label_skillDes"a._tfd_hero_name=a._panel:getUIByName"Label_name"a._panel_country=a._panel:getUIByName"Panel_country"a._panel_quality=a._panel:getUIByName"Label_qualificationNum"a._panel_quality_text=a._panel:getUIByName"Image_zizhi"a._panel_dingwei=a._panel:getUIByName"Image_dingwei"a.img_lineL=a._panel:getUIByName"Image_pointL"a.img_lineR=a._panel:getUIByName"Image_pointR"a.img_line=a._panel:getUIByName"Image_line"a._tfd_des2=a._panel:getUIByName"Label_heroDes2"a._panel_des2=a._panel:getUIByName"Image_jianjie"if a.bg_path then a._bg:loadTexture(a.bg_path)else end if a._blackbg==true then a._bg:setOpacity(0)a:blackBgDown()else end a._panel_2=a._panel:getUIByName"Panel_2"a._panel_2:setZOrder(30)a.scaleFlag=1 if a._type==true then a.scaleFlag=-1 a._bg:setOpacity(0)end a._signal_effect_pos=ccp(a._panel_hero:getPositionX()+30,a._panel_hero:getPositionY()+50)a.hero_reader=g.databaseManager.heroReader:getInfoById(a._template_id)a:blackBg()a:setAllChildPanelVisible(true)a._img_deco:setVisible(true)a:playHero()a:showHeroInfo()end
function unshowRaffle(a)a._bg:setOpacity(0)end
function showHeroInfo(a)local b=tonumber(a.hero_reader.country)a._hero_motion_id=a.hero_reader.motion_id local c=a.hero_reader.name local d=a.hero_reader.init_quality local e=a.hero_reader.brief local f=ccc3(g.qualityColourConst.getColourByQualityId(d))local h=g.qualityColourConst.getColorNameById(d)a._panel_quality:setText(a.hero_reader.qualification)a._panel_quality_text:setOpacity(0)a._panel_quality:setOpacity(0)a._tfd_hero_name:setOpacity(0)a._panel_des2:setVisible(false)a._tfd_des2:setVisible(false)a.img_lineL:setVisible(false)a.img_lineL:setPosition(ccp(a.img_lineL:getPositionX()+200,a.img_lineL:getPositionY()))a._tfd_des2:setPosition(ccp(a._tfd_des2:getPositionX()+200,a._tfd_des2:getPositionY()))a._panel_des2:setPosition(ccp(a._panel_des2:getPositionX()+200,a._panel_des2:getPositionY()))a._tfd_des2:setText(a.hero_reader.des)a.img_line:setVisible(false)a.img_line:setPosition(ccp(a.img_line:getPositionX()-243+28,a.img_line:getPositionY()))a._panel_dingwei:setPosition(ccp(a._panel_dingwei:getPositionX()-52,a._panel_dingwei:getPositionY()))a._panel_dingwei:setVisible(false)a._tfd_des:setText" "a.img_lineR:setVisible(false)a.img_lineR:setPosition(ccp(a.img_lineR:getPositionX()-153,a.img_lineR:getPositionY()))a._hero_id=nil a._tfd_hero_name:setText(a.hero_reader.name)a._tfd_hero_name:setColor(f)a._tfd_hero_name:setPosition(ccp(a._tfd_hero_name:getPositionX()-35,a._tfd_hero_name:getPositionY()))local i=a._tfd_hero_name:getContentSize().width a.Icon_skill=a:_creatSkillIcon(a.hero_reader.angry_atk)a._img_skill:addChild(a.Icon_skill)a._img_skill:setVisible(false)a._img_skill:setScaleX(3.25)a._img_skill:setScaleY(3.25)a._tfd_skillname:setText(a.Icon_skill.record.name)a._tfd_skillname:setOpacity(0)a._tfd_skillname:setPosition(ccp(a._tfd_skillname:getPositionX()-18-69,a._tfd_skillname:getPositionY()))a._tfd_skill_des:setVisible(false)a._tfd_skill_des:setText" "a.countryIcon=BaseCountryIcon:new()a.countryIcon:setAnchorPoint(ccp(0,0))a._panel_country:addChild(a.countryIcon)a.countryIcon:setIdOf3Icon(a.hero_reader.country)a.countryIcon:setScale(.6)a.career_icon=g.util:createBigCareerImg(a.hero_reader.career)a.career_icon:setPosition(ccp(0,15))a.career_icon:setAnchorPoint(ccp(0,0))g.util.addLabelStrokeHex(a._tfd_hero_name,"000000")g.util.addLabelStrokeHex(a._tfd_des,"000000")g.util.addLabelStrokeHex(a._tfd_skillname,"000000")g.util.addLabelStrokeHex(a._tfd_des2,"000000")g.util.addLabelStrokeHex(a._panel_quality,"000000")g.util.addLabelStrokeHex(a._tfd_skill_des,"000000")a._bg:setTouchEnabled(false)a._bg:addTouchEventListener(function(b,c)a:backHandler()end)a:playHeroEffect()local j=a.hero_reader.progress_sound if j then AudioEngine.playEffectByID(j)end end
function playHero(a)if a.hero_reader.lh_id~=nil then a._signal_hero=g.spineSpriteManager:getLihuiSprite(a.hero_reader.lh_id)a._signal_hero:setScaleX(-1)a._signal_hero:setAnchorPoint(ccp(.5,.5))a._signal_hero:setPosition(ccp(a._signal_effect_pos.x,a._signal_effect_pos.y-100))else a._signal_hero=RaffleNewHeroItem:new()a._signal_hero:setHeroData(a._template_id,a._hero_id)a._signal_hero:playSkill()if a._type==true then a._signal_hero:heroScaleX(-1)end a._signal_hero:setPosition(ccp(a._signal_effect_pos.x,a._signal_effect_pos.y+90))end a._signal_hero:setAnchorPoint(ccp(.5,.5))a._signal_hero:setZOrder(10)a._panel:addChild(a._signal_hero)end
function playHeroShadowEffect(a,b,c)local d=g.databaseManager.heroReader:getInfoById(b)local e=tonumber(d.country)a._hero_motion_id=d.motion_id local f=d.name local h=d.init_quality local i=ccc3(g.qualityColourConst.getColourByQualityId(h))local j=a._signal_effect_pos local k=a._signal_effect_pos local l={type=g.modelConst.MT_NPC,motion_id=a._hero_motion_id,npcData={},is_scale=d.is_scale}if a._signal_hero==nil then a._signal_hero=RaffleNewHeroItem:new()a._panel:addChild(a._signal_hero)end a._signal_hero:setAnchorPoint(ccp(.5,.3))a._signal_hero:scanAndNameVisible(false)a._signal_hero:setHeroData(b,nil,a._audio)a._signal_hero:setPosition(j)a._signal_hero:setScale(1.16*1.2)a._signal_hero:setPosition(j)a._signal_hero:setVisible(false)local m=CCSprite:create(string.format("%s%s.png",g.resPathConst.GameImage,d.all_pic))a._panel:addNode(m)local n=g.databaseManager.pictureOffsetReader:getPictureInfoById(d.pic_offset_id)m:setAnchorPoint(ccp(n.anchorOffset[1]/m:getContentSize().width,n.anchorOffset[2]/m:getContentSize().height))m:setPosition(j)m:setScale(.7)m:setZOrder(90)local o=CCSprite:create(string.format("%s%s.png",g.resPathConst.GameImage,d.all_pic))o:setAnchorPoint(ccp(n.anchorOffset[1]/m:getContentSize().width,n.anchorOffset[2]/m:getContentSize().height))o:setPosition(j)o:setScale(.7*2.75)o:setOpacity(.3*255)o:setZOrder(100)a._panel:addNode(o)local p=CCArray:create()p:addObject(CCScaleTo:create(4/FrameRate,4*.5))p:addObject(CCScaleTo:create(32/FrameRate,4.2*.5))p:addObject(CCEaseBounceOut:create(CCScaleTo:create(4/FrameRate,1.2)))local q=function()a:shakeScreen()a:playDownSmoke()a._signal_hero:setVisible(true)m:removeFromParentAndCleanup(true)end p:addObject(CCCallFunc:create(q))m:runAction(CCSequence:create(p))local r=CCArray:create()r:addObject(CCScaleTo:create(8/FrameRate,4.64*.7))r:addObject(CCScaleTo:create(26/FrameRate,5.15*.7))local s=function()o:runAction(CCSpawn:createWithTwoActions(CCFadeTo:create(8/FrameRate,1),CCScaleTo:create(8/FrameRate,7.1)))end r:addObject(CCCallFunc:create(s))local t=function()if _G.__deferRemoveNodeSafe then _G.__deferRemoveNodeSafe(o)end end r:addObject(CCCallFunc:create(t))o:runAction(CCSequence:create(r))end
_B(_M,"playDownSmoke",192)
function adjustmentPos(a,b)if b>0 then local c,d=a.img_lineL:getPosition()a.img_lineL:setPosition(ccp(c-b,d))a._tfd_des:setPosition(ccp(a._tfd_des:getPositionX()-b,a._tfd_des:getPositionY()))a._panel_dingwei:setPosition(ccp(a._panel_dingwei:getPositionX()-b,a._panel_dingwei:getPositionY()))local e,f=a.img_lineR:getPosition()local g=50 a.img_lineR:setPosition(ccp(e+b,f-g))a._img_skill:setPosition(ccp(a._img_skill:getPositionX(),a._img_skill:getPositionY()-g))a._tfd_skillname:setPosition(ccp(a._tfd_skillname:getPositionX(),a._tfd_skillname:getPositionY()-g))a._tfd_skill_des:setPosition(ccp(a._tfd_skill_des:getPositionX(),a._tfd_skill_des:getPositionY()-g))local h,i=a.img_line:getPosition()a.img_line:setPosition(ccp(h-b,i))a._tfd_des2:setPosition(ccp(a._tfd_des2:getPositionX()-b,a._tfd_des2:getPositionY()))a._panel_des2:setPosition(ccp(a._panel_des2:getPositionX()-b,a._panel_des2:getPositionY()))end end
_B(_M,"createEventTable",533,"createTabSound",533,"_getHeroInfo",1372,"_creatSkillIcon",2779)
function backHandler(a)g.guideManager:nextStep(a._guideDto)if a._cb~=nil then a._cb()end sendNotification(g.noteConst.NOTE_RAFFLE_SHOW_HERO,nil)g.moduleManager.close(g.panelNameConst.raffleHighHeroPanel)end
_B(_M,"getSkillDes",6172,"getSkillValue",6094,"getName",464,"blackBg",7415,"setAllChildPanelVisible",933,"blackBgDown",6994,"shakeScreen",7394,"showPointOutside",7455)
function playSkill(a)a:_onTimer()end
function resetSkillTimer(a)a._signal_hero:playArmature(g.fightConst.STAND_)a._signal_hero:setCallBack(function()end)local b=CCArray:create()b:addObject(CCDelayTime:create(2))local c=function()a:_onTimer()end b:addObject(CCCallFunc:create(c))a._signal_hero:runAction(CCSequence:create(b))end
function _onTimer(a)local b=CCArray:create()local c=function()a._signal_hero:setCallBack(function()a:resetSkillTimer()end)a._signal_hero:playArmature(g.fightConst.SKILL_ANGRY_)local b=a.hero_reader.progress_sound if(b)and a._audio~=false then AudioEngine.playEffectByID(b)end end b:addObject(CCCallFunc:create(c))a._signal_hero:runAction(CCSequence:create(b))end
function playHeroEffect(a)if a._signal_hero then a._signal_hero:setVisible(true)end a._panel_quality_text:setOpacity(255)a._panel_quality:setOpacity(255)a._tfd_hero_name:setOpacity(255)a.img_lineL:setVisible(true)a.img_lineL:setPositionX(a.img_lineL:getPositionX()-200)a._tfd_des2:setVisible(true)a._tfd_des2:setPositionX(a._tfd_des2:getPositionX()-200)a._panel_des2:setVisible(true)a._panel_des2:setPositionX(a._panel_des2:getPositionX()-200)a.img_line:setVisible(true)a.img_line:setPositionX(a.img_line:getPositionX()+215)a._panel_dingwei:setVisible(true)a._panel_dingwei:setPositionX(a._panel_dingwei:getPositionX()+52)a._tfd_des:setText(a.hero_reader.brief)a.img_lineR:setVisible(true)a.img_lineR:setPositionX(a.img_lineR:getPositionX()+153)a._img_skill:setVisible(true)a._img_skill:setScale(1)a._tfd_skillname:setOpacity(255)a._tfd_skillname:setPositionX(a._tfd_skillname:getPositionX()+87)a._tfd_skill_des:setVisible(true)a._tfd_skill_des:setText(a:getSkillDes(a.Icon_skill.record))if a._type==true then a.lay_bg:setOpacity(.85*255)else a.lay_bg:setOpacity(.7*255)end a:allActionOver()if true then return end end
_B(_M,"playHeroEffectGood",192,"playBgFade",4492,"playHeroEffectGood_right",192)
function playSkillLine(a)a.img_lineR:setVisible(true)local b=CCArray:create()b:addObject(CCMoveBy:create(5/FrameRate,ccp(153,0)))local c=function()a:playSkillImg()end b:addObject(CCCallFunc:create(c))a.img_lineR:runAction(CCSequence:create(b))end
_B(_M,"playSkillImg",192)
function playSkillName(a)local b=CCArray:create()b:addObject(CCSpawn:createWithTwoActions(CCMoveBy:create(6/FrameRate,ccp(69,0)),CCFadeIn:create(6/FrameRate)))b:addObject(CCMoveBy:create(6/FrameRate,ccp(18,0)))local c=function()a:playSkillDes()end b:addObject(CCCallFunc:create(c))a._tfd_skillname:runAction(CCSequence:create(b))end
function playSkillDes(a)local function b()a:allActionOver()end a._tfd_skill_des:setVisible(true)a._tfd_skill_des:setText(a:getSkillDes(a.Icon_skill.record))b()end
_B(_M,"allActionOver",1267)
function getGuideName(a)return"RaffleHighHeroPanel"end
_B(_M,"guideProcess",556,"guideClear",108)
if not _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleHighHeroPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleHighHeroPanel_lua_V1=true function loadRes(a)g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"g.assetManager:loadRes"raffle/Bossxz_bomb"g.assetManager:loadRes"raffle/Bossxz_jinengming"g.assetManager:loadRes"raffle/Bossxz_languang"g.assetManager:loadRes"raffle/Bossxz_lizi"g.assetManager:loadRes"heroProgress/baowuhuodeTX_down"g.assetManager:loadRes"heroProgress/baowuhuodeTX_up"end function removeRes(a)g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/recuit"g.assetManager:removeRes"raffle/Bossxz_bomb"g.assetManager:removeRes"raffle/Bossxz_jinengming"g.assetManager:removeRes"raffle/Bossxz_languang"g.assetManager:removeRes"raffle/Bossxz_lizi"g.assetManager:removeRes"heroProgress/baowuhuodeTX_down"g.assetManager:removeRes"heroProgress/baowuhuodeTX_up"end end if not _patchedRecheck4HighHeroShadowV1 then _patchedRecheck4HighHeroShadowV1=true function playHeroShadowAct(a,b)a:playHeroShadowEffect(a._template_id)if b then a:setAllChildPanelVisible(true)b()end if a._signal_hero and not tolua.isnull(a._signal_hero)then a._signal_hero:setVisible(true)end end end end)
_R("game/modules/raffle/RaffleHighHeroPanelRaffle",function(...) module(...,_SU"BasePanel",_PS)RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"BaseSkillIcon=_RS"icon.BaseSkillIcon"BaseCountryIcon=_RS"icon.BaseCountryIcon"LabelTyperDecorate=require"ui.LabelTyperDecorate"UIEffectUtil=require"ui.UIEffectUtil"FrameRate=60
function dispose(a)g.guideManager:nextStep(a._guideDto)g.guideManager:unregister(a)a._template_id=nil a._hero_id=nil a.heroInfo=nil if a.effect then a.effect:dispose()a.effect:removeFromParentAndCleanup(true)a.effect=nil end if a._hero_lihui then a._hero_lihui:dispose()a._hero_lihui:removeFromParentAndCleanup(true)a._hero_lihui=nil end if a._drawSoundId then AudioEngine.stopEffect(a._drawSoundId)end a:removeSignalHero()a:removeIcons()a:removeRes()super.dispose(a)end
_B(_M,"removeSignalHero",3192)
function removeIcons(a)if a.Icon_skill then if a._is_item==true then else a.Icon_skill:dispose()end a.Icon_skill:removeFromParentAndCleanup(true)end a.Icon_skill=nil end
function ctor(a,b,c)super.ctor(a)if c and type(c)=="table"then a._template_id=c[1]a._hero_id=c[2]a._cb=c[3]a._type=c[4]a._mul=c.mul a.bg_path=g.resPathConst.PublicSource.."big/big_bg_jiuguan.jpg"a._blackbg=c.black_bg a._audio=c.audio a._is_item=c.is_item end a:loadRes()end
function showFinished(a)super.showFinished(a)g.guideManager:register(a)a:initLayout()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_recruit_zhanshi"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._bg=a._panel:getUIByName"Image_bg"a._bg:setVisible(true)a._panel_hero=a._panel:getUIByName"Panel_hero"a._panel_hero:setZOrder(10)a._panel_hero2=a._panel:getUIByName"Panel_hero2"a._img_skill=a._panel:getUIByName"Image_frame"a._tfd_skillname=a._panel:getUIByName"Label_skillName"a._tfd_skill_des=a._panel:getUIByName"Label_skillIntro"a._img_name_bg=a._panel:getUIByName"Image_title"a._panel_country=a._panel:getUIByName"Panel_country"a._tfd_hero_name=a._panel:getUIByName"Label_name"a._img_quality=a._panel:getUIByName"Image_zizhi"a._tfd_zizhi=a._panel:getUIByName"Label_zizhi"a._tfd_dingwei=a._panel:getUIByName"Label_dingwei"a._tfd_dingwei_name=a._panel:getUIByName"Label_dingweiName"a._img_light_1=a._panel:getUIByName"Image_light1"a._img_light_2=a._panel:getUIByName"Image_light2"if a._blackbg==true then a._bg:setOpacity(0)a:blackBgDown()else end a._panel_2=a._panel:getUIByName"Panel_11"a._panel_2:setZOrder(30)a.scaleFlag=1 if a._type==true then a.scaleFlag=-1 a._bg:setOpacity(0)end a._signal_effect_pos=ccp(a._panel_hero:getPositionX(),a._panel_hero:getPositionY())if a._is_item==true then a.hero_reader=g.databaseManager.petInfoReader:getRowById(a._template_id)a._panel:getUIByName"Panel_pet":setVisible(true)a._img_name_bg=a._panel:getUIByName"Image_titlePet"a._tfd_hero_name=a._panel:getUIByName"Label_namePet"a._img_quality=a._panel:getUIByName"Image_zizhiPet"a._tfd_zizhi=a._panel:getUIByName"Label_zizhiPet"a._panel:getUIByName"Image_title":setVisible(false)a._panel:getUIByName"Image_zizhi":setVisible(false)else a.hero_reader=g.databaseManager.heroReader:getInfoById(a._template_id)end a:blackBg()a:playBgFade()a:showHeroInfo()local b=function()end AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)a:playHeroShadowAct(b)end
_B(_M,"whiteBg",7162)
function playWhiteBg(a,b)local c=CCArray:create()a.lay_bg:setOpacity(1*255)c:addObject(CCFadeOut:create(20/60))c:addObject(CCCallFunc:create(function()b()end))a.lay_bg:runAction(CCSequence:create(c))end
function unshowRaffle(a)a._bg:setOpacity(0)end
function showHeroInfo(a)local b=tonumber(a.hero_reader.country)a._hero_motion_id=a.hero_reader.motion_id local c=a.hero_reader.name local d=a.hero_reader.init_quality local e=a.hero_reader.brief if a._is_item==true then d=a.hero_reader.quality end local f=ccc3(g.qualityColourConst.getColourByQualityId(d))local h=g.qualityColourConst.getColorNameById(d)if a._is_item==true then a._tfd_zizhi:setText(a.hero_reader.item_class)else a._tfd_zizhi:setText(a.hero_reader.qualification)end a._img_quality:setOpacity(0)a._tfd_hero_name:setText" "a._tfd_hero_name:setColor(f)a._img_name_bg:setOpacity(0)a._tfd_dingwei_name:setOpacity(0)a._tfd_dingwei:setText" "a._img_skill:loadTexture(g.resPathConst.PublicSource.."icon/public_icon_frame.png")a._icon_size_w=a._img_skill:getSize().width if a._is_item==true then a.skill_reader=g.databaseManager.skillPetReader:getRowById(a.hero_reader.skills[4])a.Icon_skill=a:_creatSkillIconPet(a.skill_reader)a._tfd_skillname:setText(a.skill_reader.name)else a.Icon_skill=a:_creatSkillIcon(a.hero_reader.angry_atk)a._tfd_skillname:setText(a.Icon_skill.record.name)end a._img_skill:addChild(a.Icon_skill)a.Icon_skill:setAnchorPoint(ccp(0,0))a._img_skill:setVisible(false)a._tfd_skillname:setOpacity(0)a._tfd_skillname:setPosition(ccp(a._tfd_skillname:getPositionX(),a._tfd_skillname:getPositionY()))a._tfd_skill_des:setText" "if a._is_item==true then else a.countryIcon=BaseCountryIcon:new()a.countryIcon:setAnchorPoint(ccp(.5,0))a._panel_country:addChild(a.countryIcon)a.countryIcon:setIdOf3Icon(a.hero_reader.country)a.countryIcon:setVisible(false)end a._img_light_1:setOpacity(0)a._img_light_2:setOpacity(0)g.util.addLabelStrokeHex(a._tfd_dingwei,"000000")g.util.addLabelStrokeHex(a._tfd_dingwei_name,"000000")g.util.addLabelStrokeHex(a._tfd_skillname,"000000")g.util.addLabelStrokeHex(a._tfd_skill_des,"000000")a._bg:setTouchEnabled(false)a._bg:addTouchEventListener(function(b,c)a:backHandler()end)local i=a.hero_reader.draw_sound if i then AudioEngine.playEffectByID(i)end end
function playHero(a)a._signal_hero=RaffleNewHeroItem:new()a._signal_hero:setAnchorPoint(ccp(.5,.3))a._signal_hero:scanAndNameVisible(false)a._signal_hero:setZOrder(10)if a._is_item==true then a._signal_hero:setHeroDataPet(a._template_id,nil,a._audio)else a._signal_hero:setHeroData(a._template_id,nil,a._audio)end a._signal_hero:setScaleX(-1)a._signal_hero:setPosition(ccp(0,0))a._panel_hero2:addChild(a._signal_hero)a._signal_hero:setOpacity(255)a:allActionOver()if true then return end end
function playHeroShadowAct(a,b)a:playHeroShadowEffect(a._template_id)end
function playHeroShadowEffect(a,b,c)if a.hero_reader.lh_id~=nil then a._hero_lihui=g.spineSpriteManager:getLihuiSprite(a.hero_reader.lh_id)a._hero_lihui:setAnchorPoint(ccp(.5,.5))else a._hero_lihui=RaffleNewHeroItem:new()a._hero_lihui:setHeroData(a._template_id,a._hero_id)a._hero_lihui:setAnchorPoint(ccp(.5,.5))end a._hero_lihui:setScale(1)a._hero_lihui:setPosition(ccp(0,180))a._panel_hero:addChild(a._hero_lihui)a._img_light_1:setOpacity(255)a._img_light_1:setVisible(true)a._img_light_2:setOpacity(255)a._img_light_2:setVisible(true)a._img_name_bg:setOpacity(255)a._img_name_bg:setVisible(true)if a.countryIcon then a.countryIcon:setVisible(true)end a._tfd_hero_name:setText(a.hero_reader.name)a._img_quality:setOpacity(255)a._img_quality:setVisible(true)a._tfd_dingwei_name:setOpacity(255)a._tfd_dingwei_name:setVisible(true)if a._is_item==true then a._tfd_dingwei:setText(a.hero_reader.position)else a._tfd_dingwei:setText(a.hero_reader.brief)end a._img_skill:setVisible(true)a._img_skill:setScale(1)a._tfd_skillname:setOpacity(255)a._tfd_skillname:setVisible(true)if a._is_item==true then a._tfd_skill_des:setText(a.skill_reader.des)else a._tfd_skill_des:setText(a:getSkillDes(a.Icon_skill.record))end a:playHero()if true then return end end
function playKuang(a)g.uiEffectUtil:playFadeInAndMoveBy(a._img_light_1,1,13,334,0)g.uiEffectUtil:playFadeInAndMoveBy(a._img_light_2,1,13,334,0)if a._is_item==true then g.uiEffectUtil:delayDoCallback(a,13,function()a:playNamePet()end)else g.uiEffectUtil:delayDoCallback(a,13,function()a:playName()end)end end
function playName(a)g.uiEffectUtil:playFadeIn(a._img_name_bg,1,5)g.uiEffectUtil:delayDoCallback(a,2,function()a.countryIcon:setVisible(true)end)local function b()local function b()a:playDingWei()end a._tfd_hero_name:setText(a.hero_reader.name)g.uiEffectUtil:playFadeIn(a._img_quality,2,4,b)AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_DEFEATED)end g.uiEffectUtil:delayDoCallback(a,4,b)end
function playNamePet(a)g.uiEffectUtil:playFadeIn(a._img_name_bg,1,5)local function b()local function b()a:playDingWei()end a._tfd_hero_name:setText(a.hero_reader.name)g.uiEffectUtil:playFadeIn(a._img_quality,2,4,b)end g.uiEffectUtil:delayDoCallback(a,4,b)end
function playDingWei(a)local function b()local function b()end a._lbl_dingwei_des=LabelTyperDecorate:new()a._lbl_dingwei_des:regLabel(a._tfd_dingwei,b,2)if a._is_item==true then a._lbl_dingwei_des:setText(a.hero_reader.position)else a._lbl_dingwei_des:setText(a.hero_reader.brief)end end g.uiEffectUtil:playFadeIn(a._tfd_dingwei_name,1,12,b)g.uiEffectUtil:delayDoCallback(a,20,function()a:playSkillImg()end)end
_B(_M,"playSkillImg",192)
function playSkillDes(a)local function b()a._lbl_skill_des=LabelTyperDecorate:new()a._lbl_skill_des:regLabel(a._tfd_skill_des,cb,1)if a._is_item==true then a._tfd_skill_des:setText(a.skill_reader.des)else a._tfd_skill_des:setText(a:getSkillDes(a.Icon_skill.record))end end g.uiEffectUtil:playFadeIn(a._tfd_skillname,1,12,b)a._drawSoundId=AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_BIGGER)g.uiEffectUtil:delayDoCallback(a,20,function()a:playHero()end)end
_B(_M,"playDownSmoke",192,"createEventTable",533,"createTabSound",533,"_getHeroInfo",1372,"_creatSkillIcon",2779)
function _creatSkillIconPet(a,b)local c=ImageView:create()c:ignoreContentAdaptWithSize(false)c:loadTexture(g.util:getColorBgPathByQuality(1))c:setSize(CCSize(80,80))c:setAnchorPoint(ccp(.5,.5))c:setPosition(ccp(-40,-40))local d=ImageView:create()d:ignoreContentAdaptWithSize(false)d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.icon))d:setSize(CCSize(80,80))d:setAnchorPoint(ccp(0,0))d:setPosition(ccp(0,0))c:addChild(d)return c end
function backHandler(a)if a._cb~=nil then a._cb()end sendNotification(g.noteConst.NOTE_RAFFLE_SHOW_HERO,nil)if a._guideDto~=nil then g.guideManager:nextStep(a._guideDto)g.moduleManager.close(g.panelNameConst.raffleGetPanelGod)g.moduleManager.close(g.panelNameConst.raffleMainPanel)g.moduleManager.close(g.panelNameConst.raffleGetPanelGodResult)end g.moduleManager.close(g.panelNameConst.raffleHighHeroPanelRaffle)end
_B(_M,"getSkillDes",6172,"getSkillValue",6094,"getName",464)
function blackBg(a)a.lay_bg=CCLayerColor:create(ccc4(0,0,0,60),g.config.designSize.width+1500,g.config.designSize.height+1000)a.lay_bg:setColor(ccc3(0,0,0))if a._type==true then a.lay_bg:setOpacity(0*255)else a.lay_bg:setOpacity(0*255)end a.lay_bg:setPosition(ccp(-1500,-1000))a.lay_bg:setAnchorPoint(ccp(0,0))a._bg:addNode(a.lay_bg)a.lay_bg:setZOrder(3)end
_B(_M,"setAllChildPanelVisible",933,"blackBgDown",6994,"shakeScreen",7394,"showPointOutside",7455)
function playHeroEffect(a)if a._type==true then a.arm_fazhen=CCArmature:create"Bossxz_bomb"a.arm_fazhen:setZOrder(999)local b=a.arm_fazhen:getAnimation()b:setMovementEventCallFunc(function(b,c)if tonumber(c)==1 then a:playHeroEffectGood()end end)b:playWithIndex(0)a._panel:addNode(a.arm_fazhen)a.arm_fazhen:setPosition(ccp(g.config.visibleSize.width/2+5,g.config.visibleSize.height/2))else a:playHeroEffectGood()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_OUT)end end
_B(_M,"playHeroEffectGood",192)
function playBgFade(a)a.lay_bg:setOpacity(.7*255)end
function allActionOver(a)a._bg:setTouchEnabled(true)if a._is_item==true then else a._signal_hero:playSkill()end a:showPointOutside()end
function getGuideName(a)return"RaffleHighHeroPanelRaffle"end
_B(_M,"guideProcess",556,"guideClear",108)
if not _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleHighHeroPanelRaffle_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleHighHeroPanelRaffle_lua_V1=true function loadRes(a)g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"g.assetManager:loadRes"raffle/choushenjiangTX_lizi"g.assetManager:loadRes"raffle/Bossxz_jinengming"g.assetManager:loadRes"raffle/shenjiangzhanshiTX_lizi"g.assetManager:loadRes"raffle/choushenjiangTX_lizi2"end function removeRes(a)g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/recuit"g.assetManager:removeRes"raffle/choushenjiangTX_lizi"g.assetManager:removeRes"raffle/Bossxz_jinengming"g.assetManager:removeRes"raffle/shenjiangzhanshiTX_lizi"g.assetManager:removeRes"raffle/choushenjiangTX_lizi2"end end end)
_R("game/modules/raffle/RaffleMainPanel",function()return function(...) module(...,_SU"BasePanel",_PS)RaffleProxy=_RM"raffle.RaffleProxy"RaffleConst=_RC"RaffleConst"RaffleTypeItem=_RM"raffle.RaffleTypeItem"UIEffectUtil=require"ui.UIEffectUtil"EffectSpineSprite=require"game.sprite.spineSprite.EffectSpineSprite"ActRecruitmentProxy=_RM"activity.actRecruitment.ActRecruitmentProxy"BroadcastView=_RM"main.broadcast.BroadcastView"_proxy=nil
function addNoter(a)regNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a.sucessRaffle,a)regNotification(g.noteConst.NOTE_REFRESH_RAFFLE_MAIN_PANEL,a.refreshPanel,a)regNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.NOTE_RAFFLE_RED_POINT,a.onUpdateRed,a)regNotification(g.noteConst.NOTE_VISABLE_RAFFLE_MAIN,a.setPanelVisible,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a)removeNotification(g.noteConst.NOTE_REFRESH_RAFFLE_MAIN_PANEL,a)removeNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,a)removeNotification(g.noteConst.NOTE_RAFFLE_RED_POINT,a)removeNotification(g.noteConst.NOTE_VISABLE_RAFFLE_MAIN,a)end
function dispose(a)g.guideManager:unregister(a)g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/recuit"a._proxy=nil a.act_proxy=nil if a._panel_trooper_item then a._panel_trooper_item:dispose()end a._panel_trooper_item=nil if a._panel_god_item then a._panel_god_item:dispose()end if a.spine_diaochan then a.spine_diaochan:dispose()a.spine_diaochan=nil end if a.spine_machao then a.spine_machao:dispose()a.spine_machao=nil end if a.spine_guanyu then a.spine_guanyu:dispose()a.spine_guanyu=nil end a._panel_god_item=nil a:removeRes()a:removeNoter()if a._cd_timer then g.timerManager:removeTimer(a._cd_timer)end super.dispose(a)sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)end
function ctor(a)super.ctor(a)a:loadRes()a._proxy=RaffleProxy:ins()a.act_proxy=ActRecruitmentProxy:ins()a.left_cd_time_trooper=0 a.left_recovery_time_god=0 a.visiTime=0 g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"a:initLayout()a:showReadyPanels(false)a._proxy:checkDataAvialable(function(...)a:dataReady()end)sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)end
function dataReady(a)a:showReadyPanels(true)a:updateLayout()a:panelReady()a:addNoter()g.guideManager:register(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE)end
function initBroadcastView(a)a.broadcastView=BroadcastView:new{scene=g.panelNameConst.raffleMainPanel}a.broadcastView:setPosition(ccp(218,475))a:addWidget(a.broadcastView)end
function setPanelVisible(a,b)local c=b.data if c then a.visiTime=a.visiTime-1 if a.visiTime<=0 then a._panel:setVisible(true)a.visiTime=0 end else a.visiTime=a.visiTime+1 a._panel:setVisible(false)end end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_recruit_main"a:addWidget(a._panel)a._btn_back=a._panel:getUIByName"Button_back"a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._bg=a._panel:getUIByName"Image_bg"a.tfd_trooper_xiaohao=a._panel:getUIByName"Label_word1"a.tfd_trooper_xiaohao_hd=a._panel:getUIByName"Image_useBg"a.tfd_trooper_item=a._panel:getUIByName"Label_word2"a.tfd_trooper_item_havenum=a._panel:getUIByName"Label_num"a.tfd_trooper_free=a._panel:getUIByName"Label_free"a.img_trooper_free=a._panel:getUIByName"Image_freeBg"a.tfd_trooper_time=a._panel:getUIByName"Label_time"a.tfd_trooper_quality=a._panel:getUIByName"Label_pinzhi1"a.img_trooper_bg=a._panel:getUIByName"Image_bg1"a.img_trooper_panel=a._panel:getUIByName"Panel_location1"a.pl_trooper=a._panel:getUIByName"Panel_hero1"a.img_god_gold=a._panel:getUIByName"Image_zhaoxianling"a.tfd_god_gold=a._panel:getUIByName"Label_num2"a.tfd_god_free=a._panel:getUIByName"Label_free2"a.tfd_god_time=a._panel:getUIByName"Label_time2"a.img_god_hd=a._panel:getUIByName"Image_goldBg1"a.tfd_god_quality=a._panel:getUIByName"Label_pinzhi2"a.img_god_bg=a._panel:getUIByName"Image_bg2"a.pl_god=a._panel:getUIByName"Panel_hero2"a.img_god_panel=a._panel:getUIByName"Panel_location2"a.img_act=a._panel:getUIByName"Image_jump"a.img_limit_gold=a._panel:getUIByName"Image_zhaoxianbi"a.tfd_limit_gold=a._panel:getUIByName"Label_num3"a.img_limit_hd=a._panel:getUIByName"Image_goldBg2"a.img_limit_hd2=a._panel:getUIByName"Image_freeBg3"a.tfd_limit_free=a._panel:getUIByName"Label_free3"a.tfd_limit_time=a._panel:getUIByName"Label_time3"a.tfd_limit_quality=a._panel:getUIByName"Label_pinzhi3"a.img_limit_bg=a._panel:getUIByName"Image_bg3"a.pl_limit=a._panel:getUIByName"Panel_hero3"a.img_limit_panel=a._panel:getUIByName"Panel_location3"a.tfd_trooper_quality:setText(lang"quality"..":"..lang"green".." "..lang"blue".." "..lang"purple")a.tfd_trooper_quality:setColor(ccc3(0xb0,0xf7,0xff))g.util.addLabelStrokeHex(a.tfd_trooper_quality,"1a275a")a.tfd_god_quality:setText(lang"quality"..":"..lang"blue".." "..lang"purple".." "..lang"orange")a.tfd_god_quality:setColor(ccc3(0xff,0x94,0xd5))g.util.addLabelStrokeHex(a.tfd_god_quality,"3c0e00")a.tfd_limit_quality:setText(lang"quality"..":"..lang"purple".." "..lang"orange")a.tfd_limit_quality:setColor(ccc3(0xff,0x6f,0x6f))g.util.addLabelStrokeHex(a.tfd_limit_quality,"3c0e00")g.util.addLabelStrokeHex(a.tfd_trooper_xiaohao,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_trooper_item,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_trooper_item_havenum,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_trooper_time,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_god_time,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_limit_time,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_trooper_free,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_trooper_time,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_limit_gold,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_limit_free,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_limit_time,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_god_gold,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_god_free,"4d2c0f")local b=g.mainData.userdata.vip a.isHotOpen=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_66)a.isHotShow=a._proxy:isHotShow()if a.isHotOpen==true or a.isHotShow==true then a.pl_limit:setVisible(true)else a.pl_limit:setVisible(false)a.pl_trooper:setPositionX(250)a.pl_god:setPositionX(650)end a:blackBg()a:initRedPoint()a:onUpdateRed()a:updateActState()end
function initRedPoint(a)local b={80,180}local c=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"a.icon_trooper=ImageView:create()a.icon_trooper:setAnchorPoint(CCPoint(0,0))a.icon_trooper:loadTexture(c)a.icon_trooper:setPosition(ccp(b[1],b[2]))a.img_trooper_bg:addChild(a.icon_trooper)a.icon_god=ImageView:create()a.icon_god:setAnchorPoint(CCPoint(0,0))a.icon_god:loadTexture(c)a.icon_god:setPosition(ccp(b[1],b[2]))a.img_god_bg:addChild(a.icon_god)a.icon_limit=ImageView:create()a.icon_limit:setAnchorPoint(CCPoint(0,0))a.icon_limit:loadTexture(c)a.icon_limit:setPosition(ccp(b[1],b[2]))a.img_limit_bg:addChild(a.icon_limit)end
function onUpdateRed(a)a.icon_trooper:setVisible(a._proxy:getRedStateById(RaffleConst.RAFFLE_TROOPERS_ID))a.icon_god:setVisible(a._proxy:getRedStateById(RaffleConst.RAFFLE_GOD_ID))a.icon_limit:setVisible(a._proxy:getRedStateByIdOfHot(RaffleConst.RAFFLE_VIP_ID))end
_B(_M,"blackBg",7161)
function updateLayout(a)a:updateTrooperLayer()a:updateGodLayer()a:updateLimitLayer()a:cdTimeUpdate()a:initTimer()a:addIconEvnet()end
_B(_M,"sucessRaffle",182,"refreshPanel",182,"cbRaffleSucess",182)
function updateLayer(a)a:updateTrooperLayer()a:updateGodLayer()a:updateLimitLayer()end
function initTimer(a)if not a._cd_timer then a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,nil,0,nil,nil,0)end end
function cdTimeUpdate(a)if a.left_cd_time_trooper>0 then a.left_cd_time_trooper=a.left_cd_time_trooper-1 local b=g.timeUtil:getTimeString(a.left_cd_time_trooper)a.tfd_trooper_time:setText(b..lang"raffle_after_free")elseif a.left_cd_time_trooper==-1 then else sendNotification(g.noteConst.NOTE_END_CD_TIME,RaffleConst.RAFFLE_TROOPERS_ID)a:updateTrooperLayer()end if a.left_recovery_time_god>0 then a.left_recovery_time_god=a.left_recovery_time_god-1 local c=g.timeUtil:getTimeString(a.left_recovery_time_god)elseif a.left_recovery_time_god==-1 then else a._proxy:recoveryTimeIsFinished(RaffleConst.RAFFLE_GOD_ID)sendNotification(g.noteConst.NOTE_END_RECOVERY_TIME,RaffleConst.RAFFLE_GOD_ID)a:updateGodLayer()end if a.left_recovery_time_limit>0 then a.left_recovery_time_limit=a.left_recovery_time_limit-1 local d=g.timeUtil:getTimeString(a.left_recovery_time_limit)a.tfd_limit_time:setText(d..lang"raffle_after_free")elseif a.left_recovery_time_limit==-1 then else a._proxy:recoveryTimeIsFinished(RaffleConst.RAFFLE_VIP_ID)sendNotification(g.noteConst.NOTE_END_RECOVERY_TIME,RaffleConst.RAFFLE_VIP_ID)a:updateLimitLayer()end end
function updateTrooperLayer(a)local b=a._proxy:getFreeLimitTimesById(RaffleConst.RAFFLE_TROOPERS_ID)local c=a._proxy:getFreeTimes(RaffleConst.RAFFLE_TROOPERS_ID)local d,e,f=a._proxy:getIsFree(RaffleConst.RAFFLE_TROOPERS_ID)local g=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_SIGNAL)if d then a.tfd_trooper_time:setVisible(false)local h=string.format("%s (%d/%d)",lang"raffle_free",c,b)a.tfd_trooper_free:setText(h)a.left_cd_time_trooper=-1 a.tfd_trooper_item:setVisible(false)a.tfd_trooper_item_havenum:setVisible(false)a.tfd_trooper_xiaohao:setVisible(false)a.tfd_trooper_xiaohao_hd:setVisible(false)a.img_trooper_free:setVisible(true)else a.tfd_trooper_item:setText(lang"troopers".."x"..g.cost)a.tfd_trooper_item_havenum:setText("("..g.have_num..")")a.tfd_trooper_item:setVisible(true)a.tfd_trooper_item_havenum:setVisible(true)local i,j=a.tfd_trooper_item:getPosition()local k=a.tfd_trooper_item:getSize()a.tfd_trooper_xiaohao:setPosition(ccp(i-k.width/2-a.tfd_trooper_xiaohao:getSize().width/2-2,j))i,j=a.tfd_trooper_item:getPosition()k=a.tfd_trooper_item:getSize()a.tfd_trooper_item_havenum:setPosition(ccp(i+k.width/2+a.tfd_trooper_item_havenum:getSize().width/2+2,j))a.tfd_trooper_xiaohao:setVisible(true)a.tfd_trooper_xiaohao_hd:setVisible(true)a.img_trooper_free:setVisible(false)if e then a.left_cd_time_trooper=f a.tfd_trooper_time:setVisible(true)else a.left_cd_time_trooper=-1 a.tfd_trooper_time:setVisible(false)end end end
function showReadyPanels(a,b)a._panel:getUIByName"Panel_zhanjiang":setVisible(b)a._panel:getUIByName"Label_free":setVisible(b)a._panel:getUIByName"Panel_mingjiang":setVisible(b)a._panel:getUIByName"Label_free2":setVisible(b)a._panel:getUIByName"Panel_shenjiang":setVisible(b)a._panel:getUIByName"Label_free3":setVisible(b)a.img_god_bg:setTouchEnabled(b)a.img_trooper_bg:setTouchEnabled(b)a.img_limit_bg:setTouchEnabled(b)end
function updateGodLayer(a)local b=a._proxy:getFreeLimitTimesById(RaffleConst.RAFFLE_GOD_ID)local c=a._proxy:getFreeTimes(RaffleConst.RAFFLE_GOD_ID)local d,e,f=a._proxy:getIsFree(RaffleConst.RAFFLE_GOD_ID)local g,h=a._proxy:getIsRecovery(RaffleConst.RAFFLE_GOD_ID)if d then a.tfd_god_free:setVisible(true)a.img_god_gold:setVisible(false)a.tfd_god_gold:setVisible(false)a.img_god_hd:setVisible(false)local i=lang"raffle_free"a.tfd_god_time:setVisible(false)a.tfd_god_free:setText(i)else a.tfd_god_time:setVisible(true)a.tfd_god_free:setVisible(false)a.img_god_gold:setVisible(true)a.tfd_god_gold:setVisible(true)a.img_god_hd:setVisible(true)local j=a._proxy:getRaffleSpecialCoinSingle(RaffleConst.RAFFLE_GOD_ID)a.tfd_god_gold:setText(j.cost)a.img_god_gold:loadTexture(j.pic)a.img_god_gold:setScale(j.scale)end if g then a.left_recovery_time_god=h else a.left_recovery_time_god=-1 end end
function updateLimitLayer(a)if a.isHotOpen==true then else a.img_limit_gold:setVisible(false)a.tfd_limit_gold:setVisible(false)a.tfd_limit_free:setVisible(false)a.tfd_limit_time:setVisible(false)a.img_limit_hd:setVisible(false)a.img_limit_hd2:setVisible(false)a.left_recovery_time_limit=-1 return end local b,c=a._proxy:getIsRecovery(RaffleConst.RAFFLE_VIP_ID)local d=a._proxy:getFreeLimitTimesById(RaffleConst.RAFFLE_VIP_ID)local e=a._proxy:getFreeTimes(RaffleConst.RAFFLE_VIP_ID)if e>0 then a.img_limit_gold:setVisible(false)a.tfd_limit_gold:setVisible(false)a.img_limit_hd:setVisible(false)a.tfd_limit_free:setVisible(true)a.img_limit_hd2:setVisible(true)a.tfd_limit_time:setVisible(false)a.tfd_limit_free:setText(string.format(lang"vip_free_num",e))else a.img_limit_gold:setVisible(true)a.tfd_limit_gold:setVisible(true)a.img_limit_hd:setVisible(true)a.tfd_limit_free:setVisible(false)a.img_limit_hd2:setVisible(false)a.tfd_limit_time:setVisible(true)local f=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL)a.img_limit_gold:loadTexture(f.pic)a.img_limit_gold:setScale(f.scale)a.tfd_limit_gold:setText(f.cost)end if b then a.tfd_limit_time:setVisible(true)a.left_recovery_time_limit=c else a.tfd_limit_time:setVisible(false)a.left_recovery_time_limit=-1 end end
function updateActState(a)if g.SDKUtil.getAppleReviewState()==true then a.img_act:setVisible(false)else if a.act_proxy:checkActTimeOver()==false then a.img_act:setVisible(true)else a.img_act:setVisible(false)end end end
function fixedTimeRefreshView(a)a:updateActState()end
function addIconEvnet(a)local b a.img_act:setTouchEnabled(true)a.img_act:addTouchEventListener(function(a,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif c==TOUCH_EVENT_ENDED then g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_3)elseif c==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED else if b==TOUCH_EVENT_MOVED then g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_3)end b=nil end end)a.img_trooper_bg:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)a.img_trooper_bg:setScale(.95)elseif d==TOUCH_EVENT_ENDED then a.img_trooper_bg:setScale(1)g.moduleManager.open(g.panelNameConst.raffleGetPanelTro,{RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_PER})elseif d==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED else if b==TOUCH_EVENT_MOVED then a.img_trooper_bg:setScale(1)g.moduleManager.open(g.panelNameConst.raffleGetPanelTro,{RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_PER})end b=nil end end)a.img_god_bg:setTouchEnabled(true)a.img_god_bg:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)a.img_god_bg:setScale(.95)elseif d==TOUCH_EVENT_ENDED then a.img_god_bg:setScale(1)g.guideManager:nextStep(a._guideDto)g.moduleManager.open(g.panelNameConst.raffleGetPanelGod,{RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_PER})elseif d==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED else if b==TOUCH_EVENT_MOVED then a.img_god_bg:setScale(1)g.guideManager:nextStep(a._guideDto)g.moduleManager.open(g.panelNameConst.raffleGetPanelGod,{RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_PER})end b=nil end end)a.img_limit_bg:setTouchEnabled(true)a.img_limit_bg:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)a.img_limit_bg:setScale(.95)elseif d==TOUCH_EVENT_ENDED then a.img_limit_bg:setScale(1)a:vipRaffleHandler()elseif d==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED else if b==TOUCH_EVENT_MOVED then a.img_limit_bg:setScale(1)a:vipRaffleHandler()end b=nil end end)end
function vipRaffleHandler(a)if g.mainData.raffleData:isRaffleHotOpen()==false then g.alertSuspend:showAlert(g.databaseManager.openSwitchReader:preOpenDes(g.openSwitchConst.NODE_66))else g.moduleManager.open(g.panelNameConst.raffleVipPanel)end end
function createEventTable(a)local b={}b.Button_back=function()g.guideManager:nextStep(a._guideDto)a:close()end return b end
_B(_M,"createTabSound",1817)
function getName(a)return g.panelNameConst.raffleMainPanel end
function getGuideName(a)return"RaffleMainPanel"end
function guideProcess(a,b)a._guideDto=b local c=function()g.guideManager:nextStep(b)end local d local e local f local h=0 if b.subFlag==1 then d=a._btn_back elseif b.subFlag==2 or b.subFlag==4 then if g.mainData.raffleData:getIsHaveGod()and b.subFlag==2 then g.guideManager:jump(a._guideDto)return end d=a._panel_trooper_item:getGuideIns()a._panel_trooper_item:regGuideNextStep(c)e=140 f=160 h=-20 elseif b.subFlag==3 or b.subFlag==5 then if g.mainData.raffleData:getIsHaveGod()and b.subFlag==3 then g.guideManager:jump(a._guideDto)return end if b.subFlag==3 then d=a.img_god_bg end end local i,j=d:getPosition()local k=d:getSize()if b.subFlag==3 then k.width=160 k.height=400 end local l=d:getParent():convertToWorldSpace(ccp(i,j+h))if b.subFlag==1 then l=d:getParent():convertToWorldSpace(ccp(i+k.width/2,j-k.height/2))end l=g.util:adapterPosition(l,false)if b.isLock then g.guideUIManager:lockScreen(l,e or k.width/2,f or k.height/2)if b.isBlackBg then g.guideUIManager:setBlack(l,e or k.width/2,f or k.height/2)end end g.guideUIManager:showGuideFrame(l,e or k.width/2,f or k.height/2)end
_B(_M,"guideClear",108)
if not _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleMainPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleMainPanel_lua_V1=true end if not _patchedRecheck4RaffleMainV1 then _patchedRecheck4RaffleMainV1=true function loadRes(a)g.assetManager:loadRes"raffle/choujiangjmTX_machao"g.assetManager:loadRes"raffle/choujiangjmTX_diaochan"g.assetManager:loadRes"raffle/zhaomushenjiangTX"end function removeRes(a)g.assetManager:removeRes"raffle/choujiangjmTX_machao"g.assetManager:removeRes"raffle/choujiangjmTX_diaochan"g.assetManager:removeRes"raffle/zhaomushenjiangTX"end local i=initLayout function initLayout(a)if i then i(a)end local function b(b,c,d,e,f,h)local i=a[b]if not i or tolua.isnull(i)then return end if(not a[c]or tolua.isnull(a[c]))and g.spineSpriteManager then local j,k=pcall(g.spineSpriteManager.getEffectSprite,g.spineSpriteManager,d,d,e)if j and k and not tolua.isnull(k)then a[c]=k k:setPosition(ccp(15,-200))i:addChild(k)pcall(k.playAnimation,k,"STAND",true)end end if not a[f]or tolua.isnull(a[f])then local l=CCArmature:create(h)if l and not tolua.isnull(l)then a[f]=l local m=l.getAnimation and l:getAnimation()if m and m.playWithIndex then pcall(m.playWithIndex,m,0)end if _G.__safeAttachNodeOrWidget then _G.__safeAttachNodeOrWidget(i,l,0)else i:addNode(l)end l:setPosition(ccp(15,-200))end end end b("img_trooper_panel","spine_diaochan","diaochanxj",24.5/100*.9,"arm_diaochan","choujiangjmTX_diaochan")b("img_god_panel","spine_machao","machaoxj",25.3/100*.9,"arm_machao","choujiangjmTX_machao")b("img_limit_panel","spine_guanyu","guanyuxj",23.5/100*.9,"arm_guanyu","zhaomushenjiangTX")end end end end,true)
_R("game/modules/raffle/RaffleReviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_template_id=nil
_item=nil
_size=nil
_B(_M,"dispose",2513,"ctor",3682)
function setData(a,b)
if b then
a.hero_reader=b
a:updateCell()
end
end
function updateCell(a)
if a.hero_reader then
if a._item then
a._item:removeFromParentAndCleanup(true)
a._item=nil
end
a._item=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,a.hero_reader.id,1,g.priceTypeConst.TYPE_5,false,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
local b=a.hero_reader
local c=ccc3(g.qualityColourConst.getColourByQualityId(b.init_quality))
if a._item.labelName then
a._item.labelName:setColor(c)
end
a:addChild(a._item)
local d=a._item:getContentSize()
end
end end)
_R("game/modules/raffle/RaffleReviewPanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
RaffleConst=_RC"RaffleConst"
TabButtonList=_RU"TabButtonList"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
RaffleReviewTitleCell=_RM"raffle.RaffleReviewTitleCell"
ListViewTitleDto=_RS"ListViewTitleDto"
RaffleReviewCell=_RM"raffle.RaffleReviewCell"
HeroConst=_RC"HeroConst"
_proxy=nil
_cur_raffle_id=nil
_cur_country=nil
_all_heros=nil
_list_datas=nil
function dispose(a)
a._proxy=nil
a._cur_raffle_id=nil
a._cur_country=nil
a._all_heros=nil
a._list_datas=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b)
if type(c)=="table"and c.type==2 then
a._cur_raffle_id=19
a.heroIds=c.heroIds
else
a._cur_raffle_id=c
end
a.tb_pos={0,0,0,0}
a._proxy=RaffleProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_recruit_scan")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a.img_bg=a._panel:getUIByName("Image_di")
a.img_bg2=a._panel:getUIByName("Image_bg")
a.img_bg2:setZOrder(4)
if RaffleConst.RAFFLE_TROOPERS_ID==a._cur_raffle_id then
a._panel:getUIByName("Label_title"):setText(lang("raffle_troopers_review"))
elseif a._cur_raffle_id==19 then
a._panel:getUIByName("Label_title"):setText(lang("qw_3"))
else
a._panel:getUIByName("Label_title"):setText(lang("raffle_gold_review"))
end
a._btn_wei=a._panel:getUIByName("Button_country1")
a._btn_shu=a._panel:getUIByName("Button_country2")
a._btn_wu=a._panel:getUIByName("Button_country3")
a._btn_qun=a._panel:getUIByName("Button_country4")
a._btn_wei:setTitleText(lang("country_wei"))
a._btn_shu:setTitleText(lang("country_shu"))
a._btn_wu:setTitleText(lang("country_wu"))
a._btn_qun:setTitleText(lang("country_qun"))
a.tb_btn={a._btn_wei,a._btn_shu,a._btn_wu,a._btn_qun}
a.cur_pos=1
a._btn_shu:setTitleOffsetPosition(ccp(0,2))
a._btn_wu:setTitleOffsetPosition(ccp(0,2))
a._btn_qun:setTitleOffsetPosition(ccp(0,2))
a._cur_country=HeroConst.country_wei
a.tabButtons=TabButtonList:new()
local b={}
b[a._btn_wei]=function()a:weiHandler()end
b[a._btn_shu]=function()a:shuHandler()end
b[a._btn_wu]=function()a:wuHandler()end
b[a._btn_qun]=function()a:qunHandler()end
local c={}
c[a._btn_wei]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_shu]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_wu]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_qun]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a._btn_wei)
a._list_view=a._panel:getUIByName("ListView_7")
a._list_adapter=ListViewWithTitleLineAdapter:new()
a._list_adapter:regUI(a._list_view,RaffleReviewCell,110,RaffleReviewTitleCell,30,15,6,5,125)
a:updateListView()
a:blackBg()
end
_B(_M,"blackBg",7025,"sortHeroInfo",7054,"initHeroData",8252)
function updateListView(a)
if not a._list_datas or not a._list_datas[a._cur_country]then
a:initHeroData()
end
local b=a._list_datas[a._cur_country]or{}
if b then
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(b)
end
end
function weiHandler(a)
for b,c in pairs(a.tb_btn)do
if b==a.cur_pos then
c:setTitleOffsetPosition(ccp(0,2))
elseif b==1 then
c:setTitleOffsetPosition(ccp(0,-2))
end
end
a.cur_pos=1
a._cur_country=HeroConst.country_wei
a:updateListView()
end
function shuHandler(a)
for b,c in pairs(a.tb_btn)do
if b==a.cur_pos then
c:setTitleOffsetPosition(ccp(0,2))
elseif b==2 then
c:setTitleOffsetPosition(ccp(0,-2))
end
end
a.cur_pos=2
a._cur_country=HeroConst.country_shu
a:updateListView()
end
function wuHandler(a)
for b,c in pairs(a.tb_btn)do
if b==a.cur_pos then
c:setTitleOffsetPosition(ccp(0,2))
elseif b==3 then
c:setTitleOffsetPosition(ccp(0,-2))
end
end
a.cur_pos=3
a._cur_country=HeroConst.country_wu
a:updateListView()
end
function qunHandler(a)
for b,c in pairs(a.tb_btn)do
if b==a.cur_pos then
c:setTitleOffsetPosition(ccp(0,2))
elseif b==4 then
c:setTitleOffsetPosition(ccp(0,-2))
end
end
a.cur_pos=4
a._cur_country=HeroConst.country_qun
a:updateListView()
end
_B(_M,"createEventTable",533)
function getName(a)return g.panelNameConst.raffleReviewPanel end end)
_R("game/modules/raffle/RaffleReviewTitleCell",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_recruit_scanItem")
a:addChild(a._panel)
a._label=a._panel:getUIByName("Image_hero")
a.word={"","lvse","lanse","zise","chengse","hongse","jinse","anjin","zijin","caijin"}
end
_B(_M,"setData",1849)
function updateCell(a)
if a._data then
Logger.showInfo("self._data:getData()--%s,%s",a._data:getData(),g.resPathConst.PublicSource.."choujiang/"..a.word[a._data:getData()]..".png")
a._label:loadTexture(g.resPathConst.GameImage.."choujiang/"..a.word[a._data:getData()]..".png")
end
end end)
_R("game/modules/raffle/RaffleShowPanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
RaffleConst=_RC"RaffleConst"
RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"
RaffleHighHeroPanel=_RM"raffle.RaffleHighHeroPanel"
_signal_effect_pos=nil
_proxy=nil
_cur_raffle_id=nil
_panel_type=nil
_original_data=nil
_cur_index=nil
_template_id=nil
_max_num=nil
_items=nil
_cur_pos=nil
_left_free_time=nil
_cd_timer=nil
_signal_hero=nil
_quit_call_back=nil
function addNoter(a)regNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a.againRaffleNoter,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a)end
function loadRes(a)
g.assetManager:loadRes("raffle/shilianchouTX_dandao")
g.assetManager:loadRes("raffle/shilianchouTX")
end
function removeRes(a)
g.assetManager:removeRes("raffle/shilianchouTX_dandao")
g.assetManager:removeRes("raffle/shilianchouTX")
end
function dispose(a)
g.guideManager:unregister(a)
a._proxy=nil
a._cur_raffle_id=nil
a._original_data=nil
a._cur_index=nil
a._template_id=nil
a._max_num=nil
a._items=nil
a._cur_pos=nil
a._left_free_time=nil
a._signal_hero=nil
a._signal_effect_pos=nil
a.isAgain=nil
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
if a._quit_call_back then
a._quit_call_back()
end
a._quit_call_back=nil
a:removeNoter()
a:removeRes()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=RaffleProxy:ins()
if c and type(c)=="table"then
a._cur_raffle_id=c[1]
a._panel_type=c[2]
a._original_data=c[3]
a._quit_call_back=c[4]
end
end
function showFinished(a)
super.showFinished(a)
a:loadRes()
if a._panel_type then
a:initLayout()
end
a:addNoter()
end
function initLayout(a)
a.isAgain=true
a._panel=g.baseJsonUI:new("UI_recruit_get")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_back=a._panel:getUIByName("Button_back")
a._btn_again=a._panel:getUIByName("Button_again")
a._btn_quit=a._panel:getUIByName("Button_quit")
a._btn_sure=a._panel:getUIByName("Button_confirm")
a._btn_quit:setTitleText(lang("ok"))
a._btn_sure:setTitleText(lang("ok"))
a._btn_quit:setVisible(false)
a._btn_quit:setTouchEnabled(false)
a._img_again_icon=a._panel:getUIByName("Image_icon")
a._lb_again_cost=a._panel:getUIByName("Label_cost_num")
a._lb_have_num=a._panel:getUIByName("Label_have")
a._signal_effect_pos=ccp(570,230)
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_GET_HERO)
a:readyPlayHero()
a:playHero()
a:setAllBtnEnabled(false)
end
function updateLayer(a)
if not a._cur_raffle_id then
return
end
local b=ccp(-40,46)
local c=ccp(-35,46)
local d=nil
local e=nil
local f=1
local h=true
local i=ccc3(255,255,255)
local j=ccc3(255,0,0)
if RaffleConst.RAFFLE_SIGNAL==a._panel_type then
a._btn_again:setTitleText(lang("raffle_one_again"))
a._max_num=1
local k,l,m=a._proxy:getIsFree(a._cur_raffle_id)
if k then
a._img_again_icon:setVisible(false)
a._lb_again_cost:setText(lang("raffle_free"))
a._lb_again_cost:setPosition(c)
a._lb_again_cost:setColor(i)
a._lb_have_num:setText(" ")
h=false
else
if l then
a._left_free_time=m
if not a._cd_timer then
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cdTimeFinished()end,
a._left_free_time,nil,nil,0)
end
end
end
elseif RaffleConst.RAFFLE_MULTILE==a._panel_type then
a._btn_again:setTitleText(lang("raffle_ten_again"))
a._max_num=g.databaseManager.raffleReader:getMultiRaffleNumber(a._cur_raffle_id)
end
local n=a._proxy:getCostTipsByIdAndType(a._cur_raffle_id,a._panel_type)
if n then
d=n["pic"]
e=n["cost"]
f=n["scale"]
end
if h then
a._img_again_icon:setVisible(true)
if d then
a._img_again_icon:loadTexture(d)
end
a._img_again_icon:setScale(f)
local o=ccp(0,0)
o.x=b.x-a._img_again_icon:getContentSize().width*f*0.5-5
o.y=b.y
a._img_again_icon:setPosition(o)
local p=""
if e and e>0 then
p=p..e
end
a._lb_again_cost:setText(p)
a._lb_again_cost:setPosition(b)
local q=ccp(0,0)
q.x=b.x+a._lb_again_cost:getContentSize().width+5
q.y=b.y
a._lb_have_num:setPosition(q)
local r=n["have_num"]
local s=string.format(lang("raffle_have_number"),r)
a._lb_have_num:setText(s)
if n["less_coin"]or n["less_item"]then
a._lb_again_cost:setColor(j)
else
a._lb_again_cost:setColor(i)
end
end
end
function readyPlayHero(a)
a:updateLayer()
a._cur_index=1
a._cur_pos=ccp(40,285)
a:setAllBtnEnabled(false)
a:removeAllItems()
if RaffleConst.RAFFLE_SIGNAL==a._panel_type or RaffleConst.RAFFLE_MULTILE==a._panel_type then
a._original_data=a._proxy:getRaffleData()
end
end
_B(_M,"getCurPlayData",6401)
function playHero(a)
if not a._original_data then
return
end
if not a._cur_index then
return
end
a._template_id=nil
local b=a._original_data[a._cur_index]
if not b then
a:setAllBtnEnabled(true)
g.guideManager:register(a)
if RaffleConst.RAFFLE_NEW_ITEM==a._panel_type or RaffleConst.RAFFLE_NEW_HERO==a._panel_type then
a._btn_quit:setVisible(true)
a._btn_quit:setTouchEnabled(true)
end
return
end
local c=b
local d,e,f=a:getCurPlayData(c)
a._template_id=e
if e then
local h=0
local i=nil
local j=nil
if g.priceTypeConst.HERO==d then
local k=g.databaseManager.heroReader:getInfoById(e)
i=k["draw_sound"]
h=k["init_quality"]or 0
end
if tonumber(h)>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
j=true
else
j=false
end
if RaffleConst.RAFFLE_MULTILE==a._panel_type then
if g.priceTypeConst.HERO==d then
if tonumber(h)>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
local l=function()
local function b()
a:quitFromHigh()
end
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanel,{e,f,b})
end
a:playHeroEffect(a._signal_effect_pos,l)
if i then
AudioEngine.playEffectByID(i)
end
else
local function m()
a:showMultileHero(e)
if i then
AudioEngine.playEffectByID(i)
end
end
local n=ccp(a._cur_pos.x,a._cur_pos.y)
n.x=n.x+277*0.6*0.5-10
n.y=n.y+381*0.5-150*0.5-20
a:playHeroEffect(n,m)
end
end
else
local o=function()
a:showSignalHero(e,f,d,j)
end
a:playHeroEffect(a._signal_effect_pos,o)
if i then
AudioEngine.playEffectByID(i)
end
end
end
end
function showSignalHero(a,b,c,d,e)
if e==nil then
e=false
end
a:removeSignalHero()
a._signal_hero=RaffleNewHeroItem:new()
if g.priceTypeConst.HERO==d then
a._signal_hero:setHeroData(b,c)
if c and tonumber(c)and tonumber(c)>0 then
a._signal_hero:setScanBtnVisible(true)
else
a._signal_hero:setScanBtnVisible(false)
end
elseif g.priceTypeConst.ITEM==d then
a._signal_hero:setItemTemplateId(b)
if b and tonumber(b)and tonumber(b)>0 then
a._signal_hero:setScanBtnVisible(true)
else
a._signal_hero:setScanBtnVisible(false)
end
end
local f=a._signal_hero:getSize()
local h=ccp(588-f.width*0.5-20,300-f.height*0.5)
a._signal_hero:setPosition(h)
a._panel:addChild(a._signal_hero,1)
if e==true then
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanel,{b,c,nil,false})
end
if RaffleConst.RAFFLE_MULTILE==a._panel_type then
a:setAllHeroItemVisible(false)
a._btn_quit:setVisible(true)
a._btn_quit:setTouchEnabled(true)
else
a._cur_index=a._cur_index+1
a:playHero()
end
end
function showMultileHero(a,b)
local c=RaffleNewHeroItem:new()
c:setHeroData(b)
c:setPosition(a._cur_pos)
c:setBgScale(0.6)
c:setScanBtnVisible(false)
table.insert(a._items,c)
a._panel:addChild(c,1)
a._cur_index=a._cur_index+1
if 0==(a._cur_index-1)%5 then
a._cur_pos=ccp(60,85)
else
a._cur_pos.x=a._cur_pos.x+200
end
a:setAllHeroItemVisible(true)
a:playHero()
end
function playHeroEffect(a,b,c)
local d=2
local e=CCArmature:create("shilianchouTX_dandao")
e:ignoreAnchorPointForPosition(false)
e:setAnchorPoint(ccp(1,1))
local f=e:getContentSize()
local g=ccp(568,700)
e:setPosition(g)
local h=b.y-g.y
local i=b.x-g.x
local j=math.atan2(h,i)
local k=-j/math.pi*180
local l=math.sqrt(h*h+i*i)
local m=900
local n=e:getAnimation()
e:setRotation(k)
e:setScale(0)
a._panel:addNode(e,d)
n:playWithIndex(0)
local o=f.width/l
local p=0.3
local q=0.15
local r=CCArray:create()
r:addObject(CCDelayTime:create(q))
r:addObject(CCCallFunc:create(function()
e:setScale(1)
end))
local s=CCArray:create()
s:addObject(CCSequence:create(r))
s:addObject(CCMoveTo:create(p,b))
local t=CCArray:create()
t:addObject(CCSpawn:create(s))
t:addObject(CCCallFunc:create(function()
local d=CCArmature:create("shilianchouTX")
d:setPosition(b)
local f=d:getAnimation()
local g=3
a._panel:addNode(d,g)
f:playWithIndex(0)
f:setMovementEventCallFunc(function(a,b,c)
if 1==b then
a:removeFromParentAndCleanup(true)
end
end)
e:removeFromParentAndCleanup(true)
if c then
c()
end
end))
e:runAction(CCSequence:create(t))
end
_B(_M,"setAllHeroItemVisible",3399,"removeSignalHero",3192,"removeAllItems",5152)
function setAllBtnEnabled(a,b)
local c=nil
local d=b
if RaffleConst.RAFFLE_SIGNAL==a._panel_type or RaffleConst.RAFFLE_MULTILE==a._panel_type then
c=b
else
if b then
c=not b
d=not b
end
end
a._btn_back:setVisible(d)
a._btn_back:setTouchEnabled(d)
a._btn_again:setVisible(c)
a._btn_again:setTouchEnabled(c)
a._btn_sure:setVisible(c)
a._btn_sure:setTouchEnabled(c)
end
function cdTimeUpdate(a)a._left_free_time=a._left_free_time-1 end
function cdTimeFinished(a)g.timerManager:removeTimer(a._cd_timer)a:updateLayer()end
function againRaffleNoter(a,b)
if a.isAgain==false then
return
end
a:readyPlayHero()
local function c()
a:playHero()
end
local d=CCCallFunc:create(c)
local e=CCDelayTime:create(0.5)
local f=CCSequence:createWithTwoActions(e,d)
a:runAction(f)
end
function backHandler(a)
g.guideManager:nextStep(a._guideDto)
if a._cur_raffle_id then
sendNotification(g.noteConst.NOTE_RAFFLE_OPEN_ACTION,a._cur_raffle_id)
end
g.moduleManager.close(g.panelNameConst.raffleShowPanel)
end
function quitHandler(a)
if RaffleConst.RAFFLE_MULTILE==a._panel_type then
a:removeSignalHero()
a._btn_quit:setVisible(false)
a._btn_quit:setTouchEnabled(false)
a:showMultileHero(a._template_id)
elseif RaffleConst.RAFFLE_NEW_ITEM==a._panel_type or RaffleConst.RAFFLE_NEW_HERO==a._panel_type then
a:close()
end
end
function quitFromHigh(a)a:showMultileHero(a._template_id)end
function oneMoreHandler(a)
a.isAgain=true
if RaffleConst.RAFFLE_SIGNAL==a._panel_type then
local b=a._proxy:checkRaffleServer(a._cur_raffle_id,RaffleConst.RAFFLE_SIGNAL)
if b then
a:removeSignalHero()
a:removeAllItems()
a:setAllBtnEnabled(false)
a._proxy:sendOneRaffleServer(a._cur_raffle_id)
end
elseif RaffleConst.RAFFLE_MULTILE==a._panel_type then
local c=a._proxy:checkRaffleServer(a._cur_raffle_id,RaffleConst.RAFFLE_MULTILE)
if c then
a:removeSignalHero()
a:removeAllItems()
a:setAllBtnEnabled(false)
a._proxy:sendMultiRaffleServer(a._cur_raffle_id)
end
end
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:backHandler()end
b["Button_confirm"]=function()a:backHandler()end
b["Button_quit"]=function()a:quitHandler()end
b["Button_again"]=function()a:oneMoreHandler()end
b["Button_gongshi"]=function()g.moduleManager.open(g.panelNameConst.raffleGongShiPanel,2)end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_again"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gongshi"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.raffleShowPanel end
function getGuideName(a)return"RaffleShowPanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a._btn_sure
local d,e=c:getPosition()
local f=c:getSize()
local h=c:getParent():convertToWorldSpace(ccp(d,e))
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
end
_B(_M,"guideClear",108) end)
_R("game/modules/raffle/RaffleTipsItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224)
function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new"UI_recruit_luck"a:setSize(a._panel:getSize())a._panel:setAnchorPoint(ccp(.5,.5))a._panel:setPosition(ccp(130,0))a:addChild(a._panel)a.tfd_baoji=a._panel:getUIByName"Label_baoji"a.tfd_luck=a._panel:getUIByName"Label_luck"end
function setData(a,b,c,d,e)if b==nil or c==nil then return end a.tfd_baoji:setText(lang"raffle_tip_crit_boom"..b)if e==3 then a.tfd_luck:setText(lang"raffle_tip_crit2_aixin"..c)else a.tfd_luck:setText(lang"raffle_tip_crit2"..c)end a.cb=d a._panel:runAction(CCSequence:create(a:actonScaleArray()))end
function actonScaleArray(a,b)local c=CCCallFunc:create(function()if a.cb then a.cb()end end)local d=CCArray:create()d:addObject(c)return d end end)
_R("game/modules/raffle/RaffleTitlePanel",function(...) module(...,_SU"BaseUI",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
function dispose(a)
a.countryIcon=nil
a.career_icon=nil
Logger.showInfo("title dispose==")
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")
super.dispose(a)
end
_B(_M,"createInstance",239)
function ctor(a)
super.ctor(a)
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")
a._panel=g.baseJsonUI:new("UI_recruit_heroName")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.tfd_name=a._panel:getUIByName("Label_name")
end
function setHeroData(a,b)
local c=g.databaseManager.heroReader:getInfoById(b)
local d=c["init_quality"]
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a.tfd_name:setText(c.name)
a.tfd_name:setColor(e)
end end)
_R("game/modules/raffle/RaffleTypeItem",function(...) module(...,_SU"BaseUI",_PS)
RaffleConst=_RC"RaffleConst"
RaffleProxy=_RM"raffle.RaffleProxy"
_raffle_id=nil
_proxy=nil
_left_cd_time=nil
_left_reco_time=nil
_cd_timer=nil
_reco_timer=nil
_is_free=nil
_is_first_ten=nil
function addNoter(a)
regNotification(g.noteConst.NOTE_RAFFLE_FREE_SUCESS,a.onUpdateNoter,a)
regNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a.sucessRaffle,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_RAFFLE_FREE_SUCESS,a)
removeNotification(g.noteConst.NOTE_RAFFLE_SUCESS,a)
end
_B(_M,"createInstance",239)
function dispose(a)
a._guideNextStep=nil
a._proxy=nil
a._is_free=nil
a._raffle_id=nil
a._left_cd_time=nil
a._is_first_ten=nil
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
a._cd_timer=nil
end
if a._reco_timer then
g.timerManager:removeTimer(a._reco_timer)
a._reco_timer=nil
end
a:removeNoter()
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=RaffleProxy:ins()
a._panel=g.baseJsonUI:new("UI_recruit_typeItem")
a:setContentSize(a._panel:getSize())
a._panel:addEvent(a:createEventTable())
a:addChild(a._panel)
a._lb_world_one=a._panel:getUIByName("Label_word1")
a._lb_world_one:setText(lang("raffle_tip_1"))
a._lb_world_two=a._panel:getUIByName("Label_word2")
a._lb_world_two:setText(lang("raffle_hero"))
a._panel:getUIByName("Label_25"):setText(lang("raffle_again_raffle"))
a._panel:getUIByName("Label_26"):setText(lang("raffle_aggain_must"))
local b=a._panel:getUIByName("Label_one")
b:setText(lang("raffle_one_time"))
local c=a._panel:getUIByName("Label_ten")
c:setText(lang("raffle_ten_times"))
a._lb_free_name=a._panel:getUIByName("Label_time_free")
a._lb_free_name:setText(lang("raffle_after_free"))
a._img_bg=a._panel:getUIByName("Image_bg")
a._img_name=a._panel:getUIByName("Image_title")
a._img_hero=a._panel:getUIByName("Image_hero")
a._lb_time=a._panel:getUIByName("Label_time")
a._img_first_tips=a._panel:getUIByName("Image_shouci")
a._panel_god=a._panel:getUIByName("Panel_gold")
a._lb_count=a._panel:getUIByName("Label_cishu")
a._lb_free_time=a._panel:getUIByName("Label_free_time")
a._panel_one_cost=a._panel:getUIByName("Panel_one_cost")
a._panel_ten_cost=a._panel:getUIByName("Panel_ten_cost")
a._img_one_icon=a._panel:getUIByName("Image_icon1")
a._img_ten_icon=a._panel:getUIByName("Image_icon2")
a._lb_one_cost=a._panel:getUIByName("Label_num1")
a._lb_ten_cost=a._panel:getUIByName("Label_num2")
a._lb_quality_one=a._panel:getUIByName("Label_pinzhi1")
a._lb_quality_two=a._panel:getUIByName("Label_pinzhi2")
a._pane_high_tips=a._panel:getUIByName("Panel_count")
a._lb_bide=a._panel:getUIByName("Label_bide")
a._img_discount=a._panel:getUIByName("Image_dazhe")
a._lb_high_hero=a._panel:getUIByName("Label_27")
g.util.addLabelStroke(b,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(c,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a._lb_free_time,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a._lb_one_cost,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a._lb_ten_cost,ccc3(0x5c,0x33,0x20))
a:addNoter()
end
function setRaffleId(a,b)
a._raffle_id=b
a:initLayout()
a:updateLayout()
end
function initLayout(a)
if not a._raffle_id then
return
end
local b=nil
local c=nil
local d=nil
local e=nil
local f=nil
local h=nil
local i=""
local j=""
if RaffleConst.RAFFLE_GOD_ID==a._raffle_id then
a._panel_god:setVisible(true)
d=g.resPathConst.UI_RECUIT.."recuit_word2.png"
c=g.resPathConst.UI_RECUIT.."recuit_hero1.png"
b=g.resPathConst.UI_RECUIT.."recuit_bg.png"
i=lang("quality_4")
j=lang("quality_5")
e=ccc3(0x4a,0x1a,0x1a)
f=ccc3(0xd7,0x38,0xee)
h=ccc3(0xfd,0x6c,0x1b)
else
a._panel_god:setVisible(false)
d=g.resPathConst.UI_RECUIT.."recuit_word3.png"
c=g.resPathConst.UI_RECUIT.."recuit_hero2.png"
b=g.resPathConst.UI_RECUIT.."recuit_bg2.png"
i=lang("quality_3")
j=lang("quality_4")
e=ccc3(0x1a,0x38,0x4a)
f=ccc3(0x25,0xa5,0xef)
h=ccc3(0xd7,0x38,0xee)
end
a._img_name:loadTexture(d)
a._img_bg:loadTexture(b)
a._img_hero:loadTexture(c)
a._lb_quality_one:setText(i)
a._lb_quality_two:setText(j)
a._lb_quality_one:setColor(f)
a._lb_quality_two:setColor(h)
g.util.addLabelStroke(a._lb_world_one,e)
g.util.addLabelStroke(a._lb_world_two,e)
g.util.addLabelStroke(a._lb_quality_one,e)
g.util.addLabelStroke(a._lb_quality_two,e)
if RaffleConst.RAFFLE_TROOPERS_ID==a._raffle_id then
local k=a._proxy:getCostTipsByIdAndType(a._raffle_id,RaffleConst.RAFFLE_MULTILE)
if k then
local l=k["cost"]
local m=k["pic"]
local n=k["scale"]
if m then
a._img_ten_icon:loadTexture(m)
end
a._img_ten_icon:setScale(n)
local o=""
if l>0 then
o=o..l
end
a._lb_ten_cost:setText(o)
end
a:updateCostPosition("ten")
end
end
function updateLayout(a)
if not a._raffle_id then
return
end
a._lb_time:setText(" ")
a._lb_free_time:setText(" ")
local b=ccc3(0xec,0xd7,0xb7)
local c=ccc3(255,0,0)
local d=true
local e=a._proxy:getFreeLimitTimesById(a._raffle_id)
local f,h,i=a._proxy:getIsFree(a._raffle_id)
local j=a._proxy:getFreeTimes(a._raffle_id)
a._is_free=f
if f then
a._panel_one_cost:setVisible(false)
a._lb_free_name:setVisible(false)
local k=string.format("%s (%d/%d)",lang("raffle_free"),j,e)
a._lb_free_time:setText(k)
d=false
else
a._panel_one_cost:setVisible(true)
if h then
a._lb_free_name:setVisible(true)
if not a._cd_timer then
a._left_cd_time=i
local l=g.timeUtil:getTimeString(a._left_cd_time)
a._lb_time:setText(l)
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cdTimeFinished()end,
a._left_cd_time,nil,nil,0)
end
else
a._lb_free_name:setVisible(false)
end
end
local m,n=a._proxy:getIsRecovery(a._raffle_id)
if m then
a._lb_free_name:setVisible(true)
if not a._reco_timer then
a._left_reco_time=n
local o=g.timeUtil:getTimeString(a._left_reco_time)
a._lb_time:setText(o)
a._reco_timer=g.timerManager:addTimer(1,function()a:recoveryTimeUpdate()end,
function()a:recoveryTimeFinished()end,
a._left_reco_time,nil,nil,0)
end
end
if d then
local p=a._proxy:getCostTipsByIdAndType(a._raffle_id,RaffleConst.RAFFLE_SIGNAL)
local q=p["pic"]
local r=p["scale"]
local s=p["cost"]
if q then
a._img_one_icon:loadTexture(q)
end
a._img_one_icon:setScale(r)
a._lb_one_cost:setText(tostring(s))
a:updateCostPosition("one")
end
if RaffleConst.RAFFLE_GOD_ID==a._raffle_id then
local t,u,v=a._proxy:getLeftHighTimes(a._raffle_id)
local w=" "
if t>0 then
a._pane_high_tips:setVisible(true)
w=string.format("%d",t)
a._lb_count:setText(w)
a._lb_high_hero:setText(string.format("%s%s",u,lang("raffle_hero_name")))
a._lb_high_hero:setColor(v)
a._lb_bide:setText(" ")
else
w=string.format(lang("raffle_cur_times_gettips"),u)
a._pane_high_tips:setVisible(false)
a._lb_bide:setText(w)
end
local x=g.mainData.raffleData:getFirstTenRaffle(a._raffle_id)
local y=g.mainData.userdata.vip
local z=g.databaseManager.vipReader:getOpenFirstTenGodDiscount(y)
local A=g.resPathConst.UI_RECUIT
local B=nil
local C=nil
if x and z then
B=string.format("%s%s",A,"recuit_word4.png")
C=string.format("%s%s",A,"recuit_sanzhe.png")
else
B=string.format("%s%s",A,"recuit_word5.png")
C=string.format("%s%s",A,"recuit_jiuzhe.png")
end
a._img_discount:loadTexture(C)
a._img_first_tips:loadTexture(B)
local D=a._proxy:getCostTipsByIdAndType(a._raffle_id,RaffleConst.RAFFLE_MULTILE)
if D then
local E=D["cost"]
local F=D["pic"]
local G=D["scale"]
if F then
a._img_ten_icon:loadTexture(F)
end
a._img_ten_icon:setScale(G)
local H=""
if E>0 then
H=H..E
end
a._lb_ten_cost:setText(H)
a:updateCostPosition("ten")
end
end
end
function updateCostPosition(a,b)
b=b or"one"
local c=2
if"one"==b then
if not a._is_free then
local d=a._panel:getUIByName("Button_one")
local e=d:getContentSize()
local f=CCSize(0,e.height)
local g=f.height*0.5
local h=0
local i=a._panel:getUIByName("Label_one")
i:setPosition(ccp(h,g))
local j=a._img_one_icon:getContentSize()
j.width=j.width*a._img_one_icon:getScaleX()
h=h+i:getContentSize().width+j.width*0.5+c
a._img_one_icon:setPosition(ccp(h,g))
h=h+j.width*0.5+c
a._lb_one_cost:setPosition(ccp(h,g))
f.width=h+a._lb_one_cost:getContentSize().width
a._panel_one_cost:setContentSize(f)
local k=(e.width-f.width)*0.5
k=-e.width*0.5+k
a._panel_one_cost:setPosition(ccp(k,-e.height*0.5))
end
else
local l=a._panel:getUIByName("Button_ten")
local m=l:getContentSize()
local n=CCSize(0,m.height)
local o=n.height*0.5
local p=0
local q=2
local r=a._panel:getUIByName("Label_ten")
r:setPosition(ccp(p,o))
local s=a._img_ten_icon:getContentSize()
s.width=s.width*a._img_ten_icon:getScaleX()
p=p+r:getContentSize().width+s.width*0.5+q
a._img_ten_icon:setPosition(ccp(p,o))
p=p+s.width*0.5+q
a._lb_ten_cost:setPosition(ccp(p,o))
n.width=p+a._lb_ten_cost:getContentSize().width
a._panel_ten_cost:setContentSize(n)
local t=(m.width-n.width)*0.5
t=-m.width*0.5+t
a._panel_ten_cost:setPosition(ccp(t,-m.height*0.5))
end
end
function onUpdateNoter(a,b)
local c=b["data"]
if a._raffle_id==c then
a:updateLayout()
end
end
function cdTimeUpdate(a)
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getTimeString(a._left_cd_time)
a._lb_time:setText(b)
end
function cdTimeFinished(a)
g.timerManager:removeTimer(a._cd_timer)
sendNotification(g.noteConst.NOTE_END_CD_TIME,a._raffle_id)
a._cd_timer=nil
a:updateLayout()
end
function recoveryTimeUpdate(a)
a._left_reco_time=a._left_reco_time-1
local b=g.timeUtil:getTimeString(a._left_reco_time)
a._lb_time:setText(b)
end
function sucessRaffle(a,b)
local c=b["data"]
local d=c["id"]
local e=c["type"]
if d==a._raffle_id then
a:updateLayout()
g.moduleManager.open(g.panelNameConst.raffleShowPanel,{a._raffle_id,e})
end
end
function recoveryTimeFinished(a)
g.timerManager:removeTimer(a._reco_timer)
a._proxy:recoveryTimeIsFinished(a._raffle_id)
sendNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a._raffle_id)
a._reco_timer=nil
a:updateLayout()
end
function oneRaffleHandler(a)
if a._guideNextStep then
a._guideNextStep()
end
a._proxy:sendOneRaffleServer(a._raffle_id)
end
_B(_M,"tenRaffleHandler",792,"scanHandler",1722)
function createEventTable(a)
local b={}
b["Button_chakan"]=function(...)a:scanHandler()end
b["Button_one"]=function(...)a:oneRaffleHandler()end
b["Button_ten"]=function(...)a:tenRaffleHandler()end
return b
end
function getGuideIns(a)return a._panel:getUIByName("Button_one")end
function regGuideNextStep(a,b)a._guideNextStep=b end end)
_R("game/modules/raffle/RaffleVipPanel",function(...) module(...,_SU"BasePanel",_PS)RaffleProxy=_RM"raffle.RaffleProxy"RaffleConst=_RC"RaffleConst"RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"RaffleVipRewardReviewCell=_RM"raffle.RaffleVipRewardReviewCellNormal"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"BroadcastView=_RM"main.broadcast.BroadcastView"UIEffectUtil=require"ui.UIEffectUtil"baoxiangTX_A="common/baoxiangTX_A"baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"baoxiangTX_A_2="common/baoxiangTX_A_2"RaffleMessageItem=_RM"raffle.raffleMessage.RaffleMessageItem"_proxy=nil _id=3
function addNoter(a)regNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,a.cbRaffleRefresh,a)regNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a.cbRaffleRefresh,a)regNotification(g.noteConst.NOTE_RAFFLE_END_STOP_AUDIO,a.stopAudio,a)regNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,a.updateLayer,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateToken,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,a)removeNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,a)removeNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a)removeNotification(g.noteConst.NOTE_RAFFLE_END_STOP_AUDIO,a)removeNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function dispose(a)if a._drawSoundId then AudioEngine.stopEffect(a._drawSoundId)end for b=1,4 do if a._armature[b]then a._armature[b]:removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]then a._armature_down[b]:removeFromParentAndCleanup(true)a._armature_down[b]=nil end end a.broadcastView:dispose()a._proxy=nil a._max_luck=nil a.cur_hero_id=nil a.next_hero_id=nil g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/recuit"a:removeNoter()a:clearTimer()a:removeRes()a.RaffleMessageItem:dispose()super.dispose(a)end
function clearTimer(a)if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)end if a._timerId_talk~=-1 then g.timerManager:removeTimer(a._timerId_talk)end a._timerId=nil a._timerId_talk=nil end
function clearArmature(a)if a._hero_armature then a._hero_armature:dispose()a._hero_armature:removeFromParentAndCleanup(true)a._hero_armature=nil end a._hero_motion_id=nil a._last_armature_tid=nil end
function ctor(a,b,c)super.ctor(a)a._proxy=RaffleProxy:ins()a.show_pos=1 a._proxy:checkDataAvialable(function(...)a:dataReady()end)a:loadRes()a._raffle_id=RaffleConst.RAFFLE_VIP_ID a._armature={}a._armature_down={}a._timerId=-1 a._timerId_talk=-1 end
function dataReady(a)g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"a:initData()a:initLayout()a:updateLayer()a:updateToken()a:addNoter()a:initBroadcastView()a:playAudio()a.RaffleMessageItem=RaffleMessageItem:new(a._raffle_id)a:addWidget(a.RaffleMessageItem)a.RaffleMessageItem:setPosition(ccp(816,78))end
function playAudio(a)local b=a.cur_hero_reader.draw_sound a:stopAudio()if b then a._drawSoundId=AudioEngine.playEffectByID(b)end end
function initData(a)a._max_luck=a._proxy:getMaxLuckNum(a._id)a._cur_luck=g.mainData.raffleData:getCurLuckNum()a._max_pos=g.mainData.raffleData:posNum(a._id)a._raffle_info=a._proxy:getRaffleInfo()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_recruit_limit"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._btn_back=a._panel:getUIByName"Button_back"a._btn_buy=a._panel:getUIByName"Button_buy"a._btn_refresh=a._panel:getUIByName"Button_refresh"a._btn_refresh:setVisible(false)local b=a._panel:getUIByName"Image_huodongzixun"tempPosX=b:getPositionX()b:setPositionX(tempPosX+90)a._tfd_cur_name=a._panel:getUIByName"Label_name"a._tfd_cur_name:setText" "a._tfd_next_name=a._panel:getUIByName"Label_nameNext"a._tfd_next_name:setText" "a._tfd_timer=a._panel:getUIByName"Label_time"a._tfd_timer:setText" "a._img_cost=a._panel:getUIByName"Image_gold"a._tfd_cost=a._panel:getUIByName"Label_gold"a._tfd_zhao=a._panel:getUIByName"Label_zhaomu"a._loc_hero=a._panel:getUIByName"Panel_location"a.tabListUI=a._panel:getUIByName"ListView_scan"a.tabList=ListViewWithBaseCellAdapter:new()a.tabList:regUI(a.tabListUI,RaffleVipRewardReviewCell,105)a.tabListUI:setPosition(ccp(a.tabListUI:getPositionX(),a.tabListUI:getPositionY()))a.progress_goal=a._panel:getUIByName"ProgressBar_luck"a._bg=a._panel:getUIByName"Image_bg"a._boxBtn1=a._panel:getUIByName"Button_box1"a._boxBtn2=a._panel:getUIByName"Button_box2"a._boxBtn3=a._panel:getUIByName"Button_box3"a._boxBtn4=a._panel:getUIByName"Button_box4"a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a._boxBtn3,a._boxBtn4}a.tfd_cur_luck=a._panel:getUIByName"Label_27_0"a.tfd_cur_luck:setText" "a.btn_left=a._panel:getUIByName"Button_pointLeft"a.btn_right=a._panel:getUIByName"Button_pointRight"g.util.addLabelStrokeHex(a._tfd_cur_name,"421f1b")g.util.addLabelStrokeHex(a._tfd_next_name,"421f1b")g.util.addLabelStrokeHex(a._tfd_zhao,"5c3320")g.util.addLabelStrokeHex(a._tfd_cost,"5c3320")local c=g.databaseManager.raffleReader:getRowById(3)a.tfd_left=a._panel:getUIByName"Label_left"a.max_times=g.mainData.raffleData:getFreeLimitTimesById(RaffleConst.RAFFLE_VIP_ID)a._lb_token=a._panel:getUIByName"Label_zhaoxianlingnum"g.util.addLabelStroke(a._lb_token)a.panel_hero=a._panel:getUIByName"Panel_touch"a:refreshTimer()a:updateCostState()a:blackBg()a:initBtns()a:addEventPanelHero()end
function initBtns(a)local b=g.databaseManager.raffleReader:getLuckHeroLuck(RaffleConst.RAFFLE_VIP_ID)for c,d in pairs(b)do a._panel:getUIByName("Label_box"..c):setText(d)g.util.addLabelStrokeHex(a._panel:getUIByName("Label_box"..c),"421f1b")end end
function initBroadcastView(a)a.broadcastView=BroadcastView:new{scene=g.panelNameConst.raffleMainPanel}a.broadcastView:setPosition(ccp(218,475))a._panel:addChild(a.broadcastView)end
_B(_M,"blackBg",7161)
function playTalkBg(a)if a._timerId_talk~=-1 then g.timerManager:removeTimer(a._timerId_talk)a._timerId_talk=-1 end a.talk_flag=false local b=function()UIEffectUtil:delayDoCallback(a._panel,60*5,function()a.img_talk:setVisible(false)end)end local c=function()end a._timerId_talk=g.timerManager:addTimer(11,b,c,0,a,a)end
function resetHotRefreshTimer(a)local b=g.mainData.raffleData:timeToRefreshNextHot()a._lessSec=b a._tfd_timer:setText(g.timeUtil:getTimeString(a._lessSec))if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end a._timerId=g.timerManager:addTimer(1,a._onTimer,a._infoChange,b,a,a)end
_B(_M,"_onTimer",3148,"_infoChange",1079,"refreshTimer",172,"recoveryTimeUpdate",3291)
function updateCostState(a)local b=a._proxy:getFreeLimitTimesById(a._raffle_id)local c=a._proxy:getFreeTimes(a._raffle_id)if c>0 then a._img_cost:setVisible(false)a._tfd_cost:setVisible(false)a._tfd_zhao:setPosition(ccp(0,0))a._tfd_zhao:setText(lang"raffle_free")else a._img_cost:setVisible(true)a._tfd_cost:setVisible(true)a._tfd_zhao:setPosition(ccp(-40,0))a._tfd_zhao:setText(lang"raffle_one_time")end end
function updateLayer(a,b)a.btn_left:setVisible(a.show_pos~=1)a.btn_right:setVisible(a.show_pos~=a._max_pos)a.left_num=g.mainData.raffleData:getMaxBuyTimesLimit()-g.mainData.raffleData:getCurBuyTimesLimit()a.tfd_left:setText(lang"raffle_left_num"..a.left_num)a._cur_luck=g.mainData.raffleData:getCurLuckNum()a.luck_info=a._proxy:getLuckInfoOfLimit(RaffleConst.RAFFLE_VIP_ID,a.show_pos)a.progress_goal:setPercent(a._cur_luck/a._max_luck*100)a.tfd_cur_luck:setText(a._cur_luck)local c=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL)a._img_cost:loadTexture(c.pic)a._img_cost:setScale(c.scale)a._tfd_cost:setText(c.cost)a.tb_reward=g.mainData.raffleData:getOtherHotRewardsIDs(a.show_pos)a.tabList:resetData(a.tb_reward)a:updateCurAndNextHero()a:updateArmature(b)a:resetBtn()end
function updateToken(a)local b=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL)local c=b.cost_itemtype local d=g.mainData.bagData:getNumByTempId(c)a._lb_token:setText(d)end
function openBox(a,b)local c=a.luck_info[b]local d=function()end g.moduleManager.open(g.panelNameConst.raffleBoxRewardPanel,{data=c,cb=d,pos=b,hot_pos=a.show_pos,typeid=RaffleConst.RAFFLE_VIP_ID})end
function updateCurAndNextHero(a)a.cur_hot_id,a.next_hot_id=g.mainData.raffleData:getHotIdsByHotPos(nil,a.show_pos)local b,c=g.mainData.raffleData:getHotIdsByHotPos(nil,1)local d,e=g.mainData.raffleData:getHotIdsByHotPos(nil,2)local f=g.mainData.raffleData:getMainHeroIdByHotId(c)local h=g.mainData.raffleData:getMainHeroIdByHotId(e)local i=g.databaseManager.heroReader:getInfoById(f)local j=g.databaseManager.heroReader:getInfoById(h)a.cur_hero_tid=g.mainData.raffleData:getMainHeroIdByHotId(a.cur_hot_id)a.next_hero_tid=g.mainData.raffleData:getMainHeroIdByHotId(a.next_hot_id)a.cur_hero_reader=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)local k=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)local l=g.databaseManager.heroReader:getInfoById(a.next_hero_tid)local m=k.init_quality a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(m))local n=l.init_quality a.next_color=ccc3(g.qualityColourConst.getColourByQualityId(n))a._tfd_cur_name:setText(k.name)a._tfd_cur_name:setColor(a.cur_color)a._tfd_next_name:setText(i.name.."、"..j.name)a._tfd_next_name:setColor(a.next_color)for o,p in pairs(a.tb_reward)do end end
function updateArmature(a,b)if a.cur_hero_tid then if a._hero_armature and a._last_armature_tid==a.cur_hero_tid then return end a:clearArmature()a._last_armature_tid=a.cur_hero_tid local c=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)local d=tonumber(c.country)a._hero_motion_id=c.motion_id local e=c.name local f=c.init_quality local h=ccc3(g.qualityColourConst.getColourByQualityId(f))if c.lh_id~=nil then a._hero_armature=g.spineSpriteManager:getLihuiSprite(c.lh_id)a._loc_hero:addChild(a._hero_armature)else local i={type=g.modelConst.MT_NPC,motion_id=a._hero_motion_id,npcData={},is_scale=c.is_scale}a._hero_armature=g.actionDisplayManager:getActionSprite(i)a._hero_armature:setScale(1.3)a._loc_hero:addNode(a._hero_armature)end a._hero_armature:setAnchorPoint(ccp(.5,.5))a.armature_x=0 a._hero_armature:setPosition(ccp(0,200))end end
function backHandler(a)g.moduleManager.close(g.panelNameConst.raffleVipPanel)end
function buyHandler(a)a.RaffleMessageItem:setState()local b=a._proxy:getFreeTimes(a._raffle_id)if b>0 then else if g.mainData.raffleData:getCurBuyTimesLimit()>=g.mainData.raffleData:getMaxBuyTimesLimit()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"vip_raffle_refresh_null",tip2=lang"vip_raffle_is_timeto_buyvip"})return end end a.luck_per=a._cur_luck g.stat.sendStat(g.pointConst.POINT_RAFFLE_LIMIT_ONE)a._proxy:sendLimitRaffleServer(a.show_pos-1)end
function buyHandlerTen(a)a._proxy:sendLimitTenRaffleServer()end
function refreshHandler(a)if g.mainData.raffleData:getCurRefreshNum()>=g.mainData.raffleData:getMaxRefreshTimes()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"vip_raffle_buy_null",tip2=lang"vip_raffle_is_timeto_buyvip_buy"})return end local b=g.mainData.raffleData:getMaxRefreshTimes()-g.mainData.raffleData:getCurRefreshNum()local c=g.mainData.raffleData:getRaffleLimitRefreahPrice()local d=function()a._proxy:sendLimitRefreshRaffleServer(c)end local e=string.format(lang"vip_raffle_use_goldto_buyvip",c)local f=string.format(lang"vip_raffle_surplus_refresh_times",b)local h={sureCb=d,tip1=e,tip2=f,spendNum=c}g.moduleManager.open(g.panelNameConst.spendGoldPanel,h)end
_B(_M,"buyTokenHandler",2739)
function createEventTable(a)local b={}b.Button_back=function()a:backHandler()end b.Button_buy=function()a:buyHandler()end b.Panel_touch=function()a:onTouchDetailAttrPanel()end b.Button_refresh=function()a:refreshHandler()end b.Button_box1=function()a:openBox(1)end b.Button_box2=function()a:openBox(2)end b.Button_box3=function()a:openBox(3)end b.Button_box4=function()a:openBox(4)end b.Button_pointLeft=function()a:cutHot(-1)end b.Button_pointRight=function()a:cutHot(1)end b.Image_plus=function()a:buyTokenHandler()end b.Button_gongshi=function()g.moduleManager.open(g.panelNameConst.raffleGongShiPanel,3)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_buy=g.soundConst.SOUND_CHAT_SEND_BTN b.Panel_touch=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_refresh=g.soundConst.SOUND_CHAT_SEND_BTN b.Button_box1=g.soundConst.SOUND_UI_DIANJIBAOXIANG b.Button_box2=g.soundConst.SOUND_UI_DIANJIBAOXIANG b.Button_box3=g.soundConst.SOUND_UI_DIANJIBAOXIANG b.Button_box4=g.soundConst.SOUND_UI_DIANJIBAOXIANG b.Button_pointLeft=g.soundConst.SOUND_UI_DIANJIBAOXIANG b.Button_pointRight=g.soundConst.SOUND_UI_DIANJIBAOXIANG b.Image_plus=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gongshi=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function addEventPanelHero(a)local b local c local function d(d,e)if a.can_touch_panle_hero==false then return end if e==TOUCH_EVENT_BEGAN then b=TOUCH_EVENT_BEGAN AudioEngine.playEffectByID(58)elseif e==TOUCH_EVENT_ENDED then if b==TOUCH_EVENT_BEGAN then a:onTouchPanelHero()elseif b==TOUCH_EVENT_MOVED then a:onTouchMoveEnd()end b=nil c=nil elseif e==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED local f=tolua.cast(d:getTouchMovePos(),"CCPoint")local g=0 if c then g=f.x-c a:updateArmaturePos(g)end c=f.x else if b==TOUCH_EVENT_BEGAN then a:onTouchPanelHero()elseif b==TOUCH_EVENT_MOVED then a:onTouchMoveEnd()end b=nil c=nil end end a.panel_hero:addTouchEventListener(d)end
function cutHot(a,b)a.show_pos=a.show_pos+b if a.show_pos>=a._max_pos then a.show_pos=a._max_pos elseif a.show_pos<=1 then a.show_pos=1 end a:updateLayer()a:playAudio()end
function updateArmaturePos(a,b)local c=a._hero_armature:getPosition()a._hero_armature:setPositionX(c+b)local d=a._hero_armature:getPosition()if d-a.armature_x>150 then a._hero_armature:setPositionX(150+a.armature_x)elseif d-a.armature_x<-150 then a._hero_armature:setPositionX(-150+a.armature_x)end end
function onTouchPanelHero(a)g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=a.cur_hero_tid})end
function onTouchMoveEnd(a)local b=a._hero_armature:getPosition()a._hero_armature:setPositionX(a.armature_x)if b-a.armature_x>-10 and b-a.armature_x<10 then a:onTouchPanelHero()return end if b-a.armature_x<-130 then a:cutHot(1)a:updateLayer()elseif b-a.armature_x>130 then a:cutHot(-1)a:updateLayer()end end
_B(_M,"onTouchDetailAttrPanel",4064)
function cbRaffleSucess(a,b)a:stopAudio()local c={}c=a._proxy:formatLimitCbData(b.data.reward)if not g.moduleManager:checkHasOpenPanel(g.panelNameConst.raffleVipShowPanel)then g.moduleManager.open(g.panelNameConst.raffleVipShowPanel,{items=c,luck_per=a.luck_per,tid=a.cur_hero_tid,pos=a.show_pos,typeid=RaffleConst.RAFFLE_VIP_ID})end a._cur_luck=g.mainData.raffleData:getCurLuckNum()a:updateCostState()a:refreshTimer()a:updateLayer()end
function getName(a)return g.panelNameConst.raffleVipPanel end
_B(_M,"stopAudio",1476,"cbRaffleRefresh",2861)
if not _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleVipPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleVipPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/baoxiangTX_A"g.assetManager:loadRes"common/baoxiangTX"g.assetManager:loadRes"common/baoxiangTX_A_1"g.assetManager:loadRes"common/baoxiangTX_A_2"end function removeRes(a)g.assetManager:removeRes"common/baoxiangTX_A"g.assetManager:removeRes"common/baoxiangTX"g.assetManager:removeRes"common/baoxiangTX_A_1"g.assetManager:removeRes"common/baoxiangTX_A_2"end end if not _patchedRecheck4VipBtn_scripts_game_modules_raffle_RaffleVipPanel_lua_V1 then _patchedRecheck4VipBtn_scripts_game_modules_raffle_RaffleVipPanel_lua_V1=true function resetBtn(a)if type(a.luck_info)~="table"or type(a.tb_boxbtn)~="table"then return end for b=1,4 do local c=a.tb_boxbtn[b]local d=a.luck_info[b]if c and not tolua.isnull(c)and d then if d.state==1 then c:loadTextureNormal(string.format("%sbox/public_box_%d_full.png",g.resPathConst.PublicSource,b))c:loadTextureDisabled(string.format("%sbox/public_box_%d_open.png",g.resPathConst.PublicSource,b))if not a._armature[b]or tolua.isnull(a._armature[b])then a._armature[b]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,c)a._armature_down[b]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,c,-999)if a._armature[b]then a._armature[b]:setScale(.7)end if a._armature_down[b]then a._armature_down[b]:setScale(.7)end end c:setBright(true)elseif d.state==0 then if a._armature[b]and not tolua.isnull(a._armature[b])then a._armature[b]:removeFromParentAndCleanup(true)end a._armature[b]=nil if a._armature_down[b]and not tolua.isnull(a._armature_down[b])then a._armature_down[b]:removeFromParentAndCleanup(true)end a._armature_down[b]=nil c:loadTextureNormal(string.format("%sbox/public_box_%d_close.png",g.resPathConst.PublicSource,b))elseif d.state==-1 then if a._armature[b]and not tolua.isnull(a._armature[b])then a._armature[b]:removeFromParentAndCleanup(true)end a._armature[b]=nil if a._armature_down[b]and not tolua.isnull(a._armature_down[b])then a._armature_down[b]:removeFromParentAndCleanup(true)end a._armature_down[b]=nil c:loadTextureNormal(string.format("%sbox/public_box_%d_open.png",g.resPathConst.PublicSource,b))end c:setBright(d.state~=-1)end end end end end)
_R("game/modules/raffle/RaffleVipPanelRed",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
RaffleConst=_RC"RaffleConst"
RaffleNewHeroItem=_RM"raffle.RaffleNewHeroItem"
RaffleVipRewardReviewCell=_RM"raffle.RaffleVipRewardReviewCellNormal"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BroadcastView=_RM"main.broadcast.BroadcastView"
UIEffectUtil=_RU"UIEffectUtil"
baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"
baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"
hongjiangchouquTX_bomb="common/hongjiangchouquTX_bomb"
hongjiangchouquTX_up="common/hongjiangchouquTX_up"
hongjiangchouquTX_down="common/hongjiangchouquTX_down"
hongjiangchouquTX_fire_up="common/hongjiangchouquTX_fire_up"
hongjiangchouquTX_fire_down="common/hongjiangchouquTX_fire_down"
hongjiangchouquTX_up_1="common/hongjiangchouquTX_up_1"
hongjiangchouquTX_up_2="common/hongjiangchouquTX_up_2"
RaffleMessageItem=_RM"raffle.raffleMessage.RaffleMessageItem"
_proxy=nil
_id=4
function addNoter(a)
regNotification(g.noteConst.NOTE_RED_RAFFLE_SUCESS,a.cbRaffleSucess,a)
regNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_RAFFLE_END_STOP_AUDIO,a.stopAudio,a)
regNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,a.updateLayer,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateToken,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_RED_RAFFLE_SUCESS,a)
removeNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,a)
removeNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a)
removeNotification(g.noteConst.NOTE_RAFFLE_END_STOP_AUDIO,a)
removeNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function loadRes(a)
g.assetManager:loadRes("common/hongjiangzhanshiTX_ui")
g.assetManager:loadRes(baoxiangTX_A)
g.assetManager:loadRes(baoxiangTX)
g.assetManager:loadRes(baoxiangTX_A_1)
g.assetManager:loadRes(baoxiangTX_A_2)
g.assetManager:loadRes(hongjiangchouquTX_bomb)
if g.mainData.raffleData:redActFlag()==true then
g.assetManager:loadRes(hongjiangchouquTX_up_1)
g.assetManager:loadRes(hongjiangchouquTX_up_2)
g.assetManager:loadRes(hongjiangchouquTX_down)
g.assetManager:loadRes(hongjiangchouquTX_fire_up)
g.assetManager:loadRes(hongjiangchouquTX_fire_down)
end
end
function removeRes(a)
g.assetManager:removeRes(baoxiangTX_A)
g.assetManager:removeRes(baoxiangTX)
g.assetManager:removeRes(baoxiangTX_A_1)
g.assetManager:removeRes(baoxiangTX_A_2)
g.assetManager:removeRes(hongjiangchouquTX_bomb)
if g.mainData.raffleData:redActFlag()==true then
g.assetManager:removeRes(hongjiangchouquTX_up_1)
g.assetManager:removeRes(hongjiangchouquTX_up_2)
g.assetManager:removeRes(hongjiangchouquTX_down)
g.assetManager:removeRes(hongjiangchouquTX_fire_up)
g.assetManager:removeRes(hongjiangchouquTX_fire_down)
end
g.assetManager:removeRes("common/hongjiangzhanshiTX_ui")
end
function dispose(a)
if a._drawSoundId then
AudioEngine.stopEffect(a._drawSoundId)
end
for b=1,4 do
if a._armature[b]then
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
end
a._proxy=nil
a._max_luck=nil
a.cur_hero_id=nil
a.next_hero_id=nil
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")
a:removeNoter()
a:clearTimer()
if a._cd_timer~=nil then
Logger.showInfo("1clearTimer---")
g.timerManager:removeTimer(a._cd_timer)
end
a:removeRes()
a.RaffleMessageItem:dispose()
super.dispose(a)
end
function clearTimer(a)
if a._timerId~=-1 then
Logger.showInfo("clearTimer---")
g.timerManager:removeTimer(a._timerId)
end
if a._timerId_talk~=-1 then
Logger.showInfo("clearTimer---")
g.timerManager:removeTimer(a._timerId_talk)
end
a._timerId=nil
a._timerId_talk=nil
end
_B(_M,"clearArmature",3993)
function ctor(a,b,c)
super.ctor(a)
a._proxy=RaffleProxy:ins()
a.show_pos=1
a:loadRes()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
a._raffle_id=RaffleConst.RAFFLE_RED_ID
a._armature={}
a._armature_down={}
a._timerId=-1
a._timerId_talk=-1
end
function dataReady(a)
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")
a:initData()
a:initLayout()
a:updateLayer()
a:updateToken()
a:addNoter()
a:playAudio()
a.RaffleMessageItem=RaffleMessageItem:new(a._raffle_id)
a:addWidget(a.RaffleMessageItem)
a.RaffleMessageItem:setPosition(ccp(816,78))
end
_B(_M,"playAudio",3487)
function initData(a)
a._max_luck=a._proxy:getMaxLuckNum(a._id)
a._cur_luck=g.mainData.raffleData:getCurLuckNum()
a._raffle_info=a._proxy:getRaffleInfo()
a.max_page=g.mainData.raffleData:posNum(a._id)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_recruit_redHero")
a:addWidget(a._panel)
a.pl_show=a._panel:getUIByName("Panel_show")
a.pl_show:setVisible(false)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_back=a._panel:getUIByName("Button_back")
a._btn_buy=a._panel:getUIByName("Button_buy")
a._btn_refresh=a._panel:getUIByName("Button_refresh")
a._btn_refresh:setVisible(false)
a._tfd_cur_name=a._panel:getUIByName("Label_name")
a._tfd_cur_name:setText(" ")
a._tfd_next_name=a._panel:getUIByName("Label_nameNext")
a._tfd_next_name:setText(" ")
a._tfd_timer=a._panel:getUIByName("Label_time")
a._tfd_timer:setText(" ")
local b=a._panel:getUIByName("Image_huodongzixun")
tempPosX=b:getPositionX()
b:setPositionX(tempPosX+90)
a._lb_token=a._panel:getUIByName("Label_zhaoxianlingnum")
g.util.addLabelStroke(a._lb_token)
a._img_cost=a._panel:getUIByName("Image_gold")
a._tfd_cost=a._panel:getUIByName("Label_gold")
a._tfd_zhao=a._panel:getUIByName("Label_zhaomu")
a._loc_hero=a._panel:getUIByName("Panel_location")
a.progress_goal=a._panel:getUIByName("ProgressBar_luck")
a._bg=a._panel:getUIByName("Image_bg")
a._boxBtn1=a._panel:getUIByName("Button_box1")
a._boxBtn2=a._panel:getUIByName("Button_box2")
a._boxBtn3=a._panel:getUIByName("Button_box3")
a._boxBtn4=a._panel:getUIByName("Button_box4")
a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a._boxBtn3,a._boxBtn4}
a.tfd_cur_luck=a._panel:getUIByName("Label_27_0")
a.tfd_cur_luck:setText(" ")
a.btn_left=a._panel:getUIByName("Button_pointLeft")
a.btn_right=a._panel:getUIByName("Button_pointRight")
g.uiEffectUtil:playFloat(a.btn_left,ccp(20,0),ccp(-20,0),1)
g.uiEffectUtil:playFloat(a.btn_right,ccp(-20,0),ccp(20,0),1)
a.tfd_recovery_time=a._panel:getUIByName("Label_time3")
g.util.addLabelStrokeHex(a._tfd_cur_name,"421f1b")
g.util.addLabelStrokeHex(a._tfd_next_name,"421f1b")
g.util.addLabelStrokeHex(a._tfd_zhao,"5c3320")
g.util.addLabelStrokeHex(a._tfd_cost,"5c3320")
g.util.addLabelStrokeHex(a.tfd_cur_luck,"000000")
g.util.addLabelStrokeHex(a._panel:getUIByName("Label_27"),"000000")
g.util.addLabelStrokeHex(a.tfd_recovery_time,"000000")
local c=g.databaseManager.raffleReader:getRowById(3)
a.tfd_left=a._panel:getUIByName("Label_left")
a.max_times=g.mainData.raffleData:getFreeLimitTimesById(RaffleConst.RAFFLE_RED_ID)
a.panel_hero=a._panel:getUIByName("Panel_touch")
a:refreshTimer()
a:updateCostState()
a:initBtns()
a:playEnterAct()
end
function playEnterAct(a)
if g.mainData.raffleData:redActFlag()==true then
a:playJuanzhouRed()
else
a.pl_show:setVisible(true)
end
end
function playJuanzhouRed(a,b)
local c=-22
local d=-12
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_HERE)
local e=function()
a.pl_show:setVisible(true)
a._bg:setScale(1)
a:playAudio()
end
UIEffectUtil:delayDoCallback(a._panel,0,function()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_RED1)end)
UIEffectUtil:delayDoCallback(a._panel,15+173,e)
Logger.showInfo("playJuanzhouRed====")
a.juanzhou_bomb=g.uiEffectUtil:playArmature("hongjiangchouquTX_bomb",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),160+15,a._panel,30)
local f=function()
a.juanzhou_up:removeFromParentAndCleanup(true)
a.juanzhou_up=nil
a.juanzhou_up_2:removeFromParentAndCleanup(true)
a.juanzhou_up_2=nil
end
local h=function()
a.juanzhou_down:removeFromParentAndCleanup(true)
a.juanzhou_down=nil
end
a.juanzhou_up=g.uiEffectUtil:playArmature("hongjiangchouquTX_up_1",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),15,a._panel,20,f)
a.juanzhou_up_2=g.uiEffectUtil:playArmature("hongjiangchouquTX_up_2",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),15,a._panel,20,f)
a.juanzhou_down=g.uiEffectUtil:playArmature("hongjiangchouquTX_down",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),15,a._panel,10,h)
g.uiEffectUtil:playArmature("hongjiangchouquTX_fire_up",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),15,a._panel,100)
g.uiEffectUtil:playArmature("hongjiangchouquTX_fire_down",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),15,a._panel,10)
UIEffectUtil:playScaleTo(a._bg,0.85,1,1,15)
local i="hongjiangzhanshiTX_ui"
local j=ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d)
local k=g.uiEffectUtil:playArmature(i,i,j,1,a._panel)
UIEffectUtil:playScaleTo(k,0.85,1,1,17)
UIEffectUtil:delayDoCallback(a._panel,17,function()
if k then
k:removeFromParentAndCleanup(true)
k=nil
end
end)
end
function initBtns(a)
local b=g.databaseManager.raffleReader:getLuckHeroLuck(RaffleConst.RAFFLE_RED_ID)
for c,d in pairs(b)do
a._panel:getUIByName("Label_box"..c):setText(d)
g.util.addLabelStrokeHex(a._panel:getUIByName("Label_box"..c),"421f1b")
end
end
function resetHotRefreshTimer(a)
local b=g.mainData.raffleData:timeToRefreshNextRed()
Logger.showInfo("timeToRefreshNextHot--%s",b)
a._lessSec=b
if a._lessSec<=0 then
a:_infoChange()
return
end
a._tfd_timer:setText(g.timeUtil:getTimeString(a._lessSec))
if a._timerId~=-1 then
Logger.showInfo("self._timerId--")
g.timerManager:removeTimer(a._timerId)
a._timerId=-1
end
if b<=0 then
return
end
a._timerId=g.timerManager:addTimer(1,a._onTimer,a._infoChange,b,a,a)
end
_B(_M,"_onTimer",3148,"_infoChange",1079,"refreshTimer",172,"recoveryTimeUpdate",3291)
function initTimerRecovery(a)
local b,c=a._proxy:getIsRecovery(RaffleConst.RAFFLE_RED_ID)
if b then
a.tfd_recovery_time:setVisible(true)
a.left_recovery_time_limit=c
a:updateCostState()
else
a.tfd_recovery_time:setVisible(false)
a.left_recovery_time_limit=-1
a:updateCostState()
end
if not a._cd_timer then
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cbRaffleRefresh()end,0,nil,nil,0)
end
end
function cdTimeUpdate(a)
if a.left_recovery_time_limit>0 then
a.left_recovery_time_limit=a.left_recovery_time_limit-1
local b=g.timeUtil:getTimeString(a.left_recovery_time_limit)
a.tfd_recovery_time:setText(b..lang("raffle_after_free"))
elseif a.left_recovery_time_limit==-1 then
else
a._proxy:recoveryTimeIsFinished(RaffleConst.RAFFLE_RED_ID)
a:cbRaffleRefresh()
end
end
function updateCostState(a)
local b=a._proxy:getFreeLimitTimesById(a._raffle_id)
local c=a._proxy:getFreeTimes(a._raffle_id)
Logger.showInfo("updateCostState--%s--%s",b,c)
if c>0 then
a._img_cost:setVisible(false)
a._tfd_cost:setVisible(false)
a._tfd_zhao:setPosition(ccp(0,0))
a._tfd_zhao:setText(lang("raffle_free"))
else
a._img_cost:setVisible(true)
a._tfd_cost:setVisible(true)
a._tfd_zhao:setPosition(ccp(-40,0))
a._tfd_zhao:setText(lang("raffle_one_time"))
end
end
function updateLayer(a,b)
a.btn_left:setVisible(a.show_pos~=1)
a.btn_right:setVisible(a.show_pos~=a.max_page)
a.left_num=g.mainData.raffleData:getMaxBuyTimesRed()-g.mainData.raffleData:getCurBuyTimesRed()
a.tfd_left:setText(lang("raffle_left_num")..a.left_num)
a._cur_luck=g.mainData.raffleData:getCurLuckNumRed()
a.luck_info=a._proxy:getLuckInfoOfRed(RaffleConst.RAFFLE_RED_ID,a.show_pos)
a.progress_goal:setPercent(a._cur_luck/a._max_luck*100)
a.tfd_cur_luck:setText(a._cur_luck)
local c=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_RED_ID,RaffleConst.RAFFLE_SIGNAL)
a._img_cost:loadTexture(c.pic)
a._img_cost:setScale(c.scale)
a._tfd_cost:setText(c.cost)
a.tb_reward=g.mainData.raffleData:getOtherHotRewardsIDsRed(a.show_pos)
a:updateCurAndNextHero()
a:updateArmature(b)
a:resetBtn()
a:initTimerRecovery()
end
function updateToken(a)
local b=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_RED_ID,RaffleConst.RAFFLE_SIGNAL)
local c=b["cost_itemtype"]
local d=g.mainData.bagData:getNumByTempId(c)
a._lb_token:setText(d)
end
function resetBtn(a)
Logger.showInfo("resetBtn--%s",a.luck_info)
for b=1,4 do
local c=b
if a.luck_info[b].state==1 then
picName=string.format("public_box_%d_full",c)
disPicName=string.format("public_box_%d_open",c)
a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,picName))
a.tb_boxbtn[b]:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,disPicName))
if not a._armature[b]then
a._armature[b]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a.tb_boxbtn[b])
a._armature_down[b]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a.tb_boxbtn[b],-999)
a._armature[b]:setScale(0.7)
a._armature_down[b]:setScale(0.7)
end
a.tb_boxbtn[b]:setBright(true)
elseif a.luck_info[b].state==0 then
if a._armature[b]~=nil then
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]~=nil then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",c)))
elseif a.luck_info[b].state==-1 then
Logger.showInfo("kkkkk1")
if a._armature[b]~=nil then
Logger.showInfo("kkkkk2")
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]~=nil then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
a.tb_boxbtn[b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",c)))
end
a.tb_boxbtn[b]:setBright(a.luck_info[b].state~=-1)
end
end
function openBox(a,b)
local c=a.luck_info[b]
local d=function()end
g.moduleManager.open(g.panelNameConst.raffleBoxRewardPanel,{data=c,cb=d,pos=b,hot_pos=a.show_pos,typeid=RaffleConst.RAFFLE_RED_ID})
end
function updateCurAndNextHero(a)
a.cur_hot_id,a.next_hot_id=g.mainData.raffleData:getRedIdsByHotPos(nil,a.show_pos)
local b,c=g.mainData.raffleData:getRedIdsByHotPos(nil,1)
local d,e=g.mainData.raffleData:getRedIdsByHotPos(nil,2)
local f=g.mainData.raffleData:getMainHeroIdByHotId(c)
local h=g.mainData.raffleData:getMainHeroIdByHotId(e)
local i=g.databaseManager.heroReader:getInfoById(f)
local j=g.databaseManager.heroReader:getInfoById(h)
a.cur_hero_tid=g.mainData.raffleData:getMainHeroIdByHotId(a.cur_hot_id)
a.next_hero_tid=g.mainData.raffleData:getMainHeroIdByHotId(a.next_hot_id)
a.cur_hero_reader=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)
local k=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)
local l=g.databaseManager.heroReader:getInfoById(a.next_hero_tid)
local m=k["init_quality"]
a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(m))
local n=l["init_quality"]
a.next_color=ccc3(g.qualityColourConst.getColourByQualityId(n))
a._tfd_cur_name:setText(k.name)
a._tfd_cur_name:setColor(a.cur_color)
a._tfd_next_name:setText(i.name.."、"..j.name)
a._tfd_next_name:setColor(a.next_color)
for o,p in pairs(a.tb_reward)do
end
end
function updateArmature(a,b)
if a.cur_hero_tid then
a:clearArmature()
local c=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)
local d=tonumber(c["country"])
a._hero_motion_id=c["motion_id"]
local e=c["name"]
local f=c["init_quality"]
local h=ccc3(g.qualityColourConst.getColourByQualityId(f))
if c["lh_id"]~=nil then
local i=g.databaseManager.redHeroOffsetReader
local j=i:getRowById(a.cur_hero_tid)
local k=j.spine_offset_id
local l=g.databaseManager.spineOffsetReader:getRowById(k)
a._hero_armature=g.spineSpriteManager:getLihuiOffsetSprite(k)
a._loc_hero:addChild(a._hero_armature)
else
end
a.armature_x=0
end
end
function backHandler(a)g.moduleManager.close(g.panelNameConst.raffleVipPanelRed)end
function buyHandler(a)
a.RaffleMessageItem:setState()
local b=a._proxy:getFreeTimes(a._raffle_id)
Logger.showInfo("buiii--%s",b)
if b>0 then
else
if g.mainData.raffleData:getCurBuyTimesRed()>=g.mainData.raffleData:getMaxBuyTimesRed()then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("vip_raffle_refresh_null"),tip2=lang("vip_raffle_is_timeto_buyvip")})
return
end
end
a.luck_per=a._cur_luck
a._proxy:sendRedRaffleServer(a.show_pos-1)
end
_B(_M,"buyTokenHandler",2739)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:backHandler()end
b["Button_buy"]=function()a:buyHandler()end
b["Panel_touch"]=function()a:onTouchDetailAttrPanel()end
b["Button_refresh"]=function()a:refreshHandler()end
b["Button_box1"]=function()a:openBox(1)end
b["Button_box2"]=function()a:openBox(2)end
b["Button_box3"]=function()a:openBox(3)end
b["Button_box4"]=function()a:openBox(4)end
b["Button_pointLeft"]=function()a:cutHot(-1)end
b["Button_pointRight"]=function()a:cutHot(1)end
b["Image_plus"]=function()a:buyTokenHandler()end
b["Button_gongshi"]=function()g.moduleManager.open(g.panelNameConst.raffleGongShiPanel,4)end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_buy"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_refresh"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_box1"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box2"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box3"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box4"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_pointLeft"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_pointRight"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Image_plus"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_gongshi"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
return b
end
_B(_M,"addEventPanelHero",7774)
function cutHot(a,b)
a.show_pos=a.show_pos+b
if a.show_pos>=a.max_page then
a.show_pos=a.max_page
elseif a.show_pos<=1 then
a.show_pos=1
end
a:updateLayer()
a:playAudio()
end
function updateArmaturePos(a,b)
local c=a._hero_armature:getPosition()
a._hero_armature:setPositionX(c+b)
local d=a._hero_armature:getPosition()
if(d-a.armature_x>150)then
a._hero_armature:setPositionX(150+a.armature_x)
elseif(d-a.armature_x<-150)then
a._hero_armature:setPositionX(-150+a.armature_x)
end
end
function onTouchPanelHero(a)
Logger.showInfo("Touch------open")
g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=a.cur_hero_tid})
end
function onTouchMoveEnd(a)
local b=a._hero_armature:getPosition()
a._hero_armature:setPositionX(a.armature_x)
if(b-a.armature_x>-10 and b-a.armature_x<10)then
Logger.showInfo("Touch------")
a:onTouchPanelHero()
return
end
if(b-a.armature_x<-130)then
a:cutHot(1)
a:updateLayer()
elseif(b-a.armature_x>130)then
a:cutHot(-1)
a:updateLayer()
end
end
_B(_M,"onTouchDetailAttrPanel",4064)
function cbRaffleSucess(a,b)
a:stopAudio()
local c={}
Logger.showInfo("tb_reward----%s",b.data.reward[1])
for d,e in pairs(b.data.reward[1])do
Logger.showInfo("vvvvvvv--%s",e)
local f,h,i,j=g.util:parseDrops(e)
local k=g.util:mergeTable(f,h)
local l=g.util:mergeTable(i,j)
local m=g.util:mergeTable(k,l)
g.rewardManager:addRewardsByFixTb(h,false)
local n=g.util:parseDropsToTable(e)
table.insert(c,n[1])
if type(e.hero)=="table"then
for o,p in pairs(e.hero)do
table.insert(c,{g.priceTypeConst.HERO,tonumber(o),1,tonumber(p)})
end
end
end
Logger.showInfo("tb_rewatb_rewardrd--oo-%s",c)
g.moduleManager.open(g.panelNameConst.raffleVipShowPanel,{items=c,luck_per=a.luck_per,tid=a.cur_hero_tid,pos=a.show_pos,typeid=RaffleConst.RAFFLE_RED_ID})
a._cur_luck=g.mainData.raffleData:getCurLuckNum()
a:updateCostState()
a:refreshTimer()
a:updateLayer()
end
function getName(a)return g.panelNameConst.raffleVipPanelRed end
_B(_M,"stopAudio",1476,"cbRaffleRefresh",2861) end)
_R("game/modules/raffle/RaffleVipRewardReviewCellNormal",function(...) module(...,_SU"BaseListViewCell",_PS)_size=nil
function dispose(a)
a:initLayout()
a._size=nil
super.dispose(a)
end
_B(_M,"ctor",3682)
function setData(a,b)a.reward_data=b a:updateCell()end
function updateCell(a)
a:removeAllChildrenWithCleanup(true)
sound_id=g.soundConst.SOUND_CHAT_SEND_BTN
local b=g.priceIconFactory:createIconByTable(a.reward_data,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,sound_id)
b:setPosition(ccp(20,0))
a:addChild(b)
end end)
_R("game/modules/raffle/RaffleVipShowCell",function(...) module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=require"ui.UIEffectUtil"
function ctor(a)super.ctor(a)a.txQuality={}end
function setData(a,b)super.setData(a,b)a:initItem(b)end
function initItem(a)a:initLayout()local b=g.priceIconFactory:getPriceQualityByTypeAndID(a.data[1],a.data[2])AudioEngine.playEffectByID(g.soundConst.SOUND_TX_JIANGLITUBAO)local c=g.soundConst.SOUND_CHAT_SEND_BTN local d=g.priceIconFactory:createIconById(a.data[1],a.data[2],a.data[3],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,c)a:addChild(d)d:setPosition(ccp(35,0))end
_B(_M,"initLayout",3324,"dispose",981) end)
_R("game/modules/raffle/RaffleVipShowPanel",function(...) module(...,_SM"uiModule.GainItemListInfoPanel",_PS)RaffleProxy=_RM"raffle.RaffleProxy"RaffleVipShowCell=_RM"raffle.RaffleVipShowCell"wupinhuode_baoguang_1="gainItem/wupinhuode_baoguang_1"wupinhuode_wupindonghua_1="gainItem/wupinhuode_wupindonghua_1"xingyunbx_dakai_1="common/xingyunbx_dakai_1"xingyunbx_dakai_2="common/xingyunbx_dakai_2"redianchoujiangTX_baiping="common/redianchoujiangTX_baiping"redianchoujiangTX="common/redianchoujiangTX"hongjiangchouquTX_bomb="common/hongjiangchouquTX_bomb"hongjiangchouquTX_up="common/hongjiangchouquTX_up"hongjiangchouquTX_down="common/hongjiangchouquTX_down"hongjiangchouquTX_fire_up="common/hongjiangchouquTX_fire_up"hongjiangchouquTX_fire_down="common/hongjiangchouquTX_fire_down"hongjiangchouquTX_up_1="common/hongjiangchouquTX_up_1"hongjiangchouquTX_up_2="common/hongjiangchouquTX_up_2"OpenBoxItemCell=_RM"openBox.OpenBoxItemCell"RaffleTipsItem=_RM"raffle.RaffleTipsItem"
function ctor(a,b,c)a.delayOpen=10 a._proxy=RaffleProxy:ins()a.flag_first=true a.luck_per=c.luck_per a.cur_hero_tid=c.tid a.pos=c.pos a._id=c.typeid c.notTouchOutSide=true super.ctor(a,b,c)a:setOutSideClose(true,true)end
_B(_M,"showFinished",137,"removeRes",192)
function addNoter(a)regNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.NOTE_RED_RAFFLE_SUCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a.timeendNoter,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateFragNum,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,a)removeNotification(g.noteConst.NOTE_RED_RAFFLE_SUCESS,a)removeNotification(g.noteConst.NOTE_END_RECOVERY_TIME,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function _initLayout(a)a._ui=g.baseJsonUI:new"UI_current_reward2"a:whiteBg()a.mainLayer:addChild(a._ui)a.panel_hide=a._ui:getUIByName"Panel_hide"a.img_bg=a._ui:getUIByName"Image_bg"a.img_bg:setVisible(true)a.panel_hide:setVisible(false)a.panel_hide:setZOrder(4)a.tfd_title=a._ui:getUIByName"Label_choujiang"local b,c=a._proxy:getRewardCopperByIdAndType(a._id,RaffleConst.RAFFLE_SIGNAL)a.tfd_title:setText(string.format(lang"raffle_limit_title",c))a.tfd_title:setVisible(true)a._confirmBtn=a._ui:getUIByName"Button_confirm"a.tfd_costgold=a._ui:getUIByName"Label_buyMoreNum"a.tfd_costMore=a._ui:getUIByName"Label_7"g.util.addLabelStrokeHex(a.tfd_costgold,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_costMore,"4d2c0f")a.img_buy_one=a._ui:getUIByName"Image_goldbuyMore"a.panel_7=a._ui:getUIByName"Panel_7"a.panel_again=a._ui:getUIByName"Panel_again"a.tfd_frag=a._ui:getUIByName"Label_num"a.tfd_frag:setText" "a.panel_have=a._ui:getUIByName"Panel_have"a.tfd_gold=a._ui:getUIByName"Label_haveGoldNum"a.img_have_gold=a._ui:getUIByName"Image_haveGold"a._img_titleBg=a._ui:getUIByName"Image_gongxihuode"a._itemContainerParent=a._ui:getUIByName"Panel_icon"a._itemContainer=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a._confirmBtn:setVisible(false)a._confirmBtn:setPosition(ccp(a._confirmBtn:getPositionX()+160,a._confirmBtn:getPositionY()+27))a._confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_luck=a._ui:getUIByName"Panel_luck"a.probar_luck=a._ui:getUIByName"ProgressBar_7"a.tfd_pro_luck=a._ui:getUIByName"Label_luck"a.label_luck:setVisible(false)a.openBox=a._ui:getUIByName"Panel_show"a.openBox:setPosition(ccp(a.openBox:getPositionX(),a.openBox:getPositionY()-50))a.lb_tips1=a._ui:getUIByName"Label_tips1"a.lb_tips2=a._ui:getUIByName"Label_tips2"a.lb_tips3=a._ui:getUIByName"Label_tips3"a.lb_tips3:setPosition(ccp(a.lb_tips3:getPositionX()-60,a.lb_tips3:getPositionY()))a.lb_tips2:setPosition(ccp(a.lb_tips2:getPositionX()+10,a.lb_tips2:getPositionY()))g.util.addLabelStrokeHex(a.lb_tips2,"4d2c0f")g.util.addLabelStrokeHex(a.lb_tips3,"4d2c0f")a.lb_times=a._ui:getUIByName"Label_times"a.lb_tips2:setText(lang"raffle_must_get")a.lb_tips1:setVisible(false)a.lb_tips2:setVisible(false)a.lb_tips3:setVisible(false)a.lb_times:setVisible(false)a.btn_open1=a._ui:getUIByName"Button_buyMore"a.btn_open10=a._ui:getUIByName"Button_open10"a.btn_open1:setTouchEnabled(true)a.btn_open10:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_open1:setVisible(true)a._ui:getUIByName"Button_open1":setVisible(false)a.btn_open10:setVisible(false)a.img_gold1=a._ui:getUIByName"Image_gold1"a.img_gold10=a._ui:getUIByName"Image_gold10"a.img_gold1:setVisible(false)a.img_gold10:setVisible(false)a.lb_num1=a._ui:getUIByName"Label_num1"a.lb_num10=a._ui:getUIByName"Label_num10"a.lb_num1:setVisible(false)a.lb_num10:setVisible(false)a.tabListUI=a._ui:getUIByName"ListView_4"a.tabList=ListViewWithBaseCellAdapter:new()a._ui:addEvent(a:_createEvent())a._ui:addEvent(a:_createEvent2())a._ui:addTouchBeginSoundMap(a:createTabSound())a:setBtnVisible(false)a:setOutSideClose(false)a:blackBg()a:updateLayer()if a._id==3 then else local d=g.resPathConst.PublicSource.."big/public_big_redhero.jpg"a.img_bg:loadTexture(d)a.img_bg:setPosition(ccp(a.img_bg:getPositionX()-4,a.img_bg:getPositionY()+44))end end
_B(_M,"whiteBg",7163,"playWhiteBg",5709,"playJuanzhouRed",2763,"playJuanzhou",2763,"setButtonsTouchable",2151)
function startMotion(a)a.panel_hide:setVisible(true)a:_setData(a.items)a:setButtonsTouchable(true)end
function _createEvent2(a)local b={}b.Panel_buyMore=function()a:buyHandler()end b.Button_open10=function()a:buyHandlerTen()end b.Button_confirm=function()a:backHandler()end return b end
function createTabSound(a)local b={}b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_buyMore=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"_refresh",36,"_setData",6345,"_setListView",6472)
function updateFragNum(a)if a.tfd_frag==nil then return end a.cur_frag_tid=a.cur_hero_reader.hero_fragment local b=g.mainData.bagData:getNumByTempId(a.cur_frag_tid)a.tfd_frag:setText(a.cur_hero_reader.name..lang"bag_button_fragment".."x"..b)a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(a.cur_hero_reader.init_quality))a.tfd_frag:setColor(a.cur_color)local c=a._proxy:getCostTipsByIdAndType(a._id,RaffleConst.RAFFLE_SIGNAL)local d=c.cost_itemtype local e=g.mainData.bagData:getNumByTempId(d)a.tfd_gold:setText(e)end
_B(_M,"moveMotion",5474,"showItemsByStep2",5491)
function playLuckTip(a,b,c)a:updateLuck(a._cur_luck)a.luck_per=a._cur_luck if true then return end end
function _moveRewardMotion(a,b,c,d,e,f)for h=1,#e do if e[h].initItem then if e[h].initItem and not e[h].iconItem then e[h]:initItem(e[h]._data or e[h].data)end end if e[h].setOpacity then e[h]:setOpacity(255)end end d=#e+1 if d>#e then a.tabList:setTouchMovedEnabled(true)a:setButtonsTouchable(true)f()a:setBtnVisible(true)if a.flag_first==true then a:updateLuck(a.luck_per)end a.flag_first=false local i=g.mainData.raffleData:getCurLuckAdd(a._id)local j=g.mainData.raffleData:getCurLuckBoom(a._id)a:playLuckTip(j,i)if a.setButtonsTouchable then a:setButtonsTouchable(true)end if a.setBtnVisible then a:setBtnVisible(true)end if a.setOutSideClose then a:setOutSideClose(true,true)end return end local k=e[d]local l=UIEffectUtil:playArmatureOnce("wupinhuode_wupindonghua_1",nil,ccp(85,65),1,k,nil,function()k:initItem()end)l:setScale(1.2)local m=120 local n=120 local o=k:getPositionX()local p=k:getPositionY()k:setPosition(ccp(m,n))local q=CCArray:create()q:addObject(CCMoveTo:create(c/2,ccp(o,p)))local r=CCCallFunc:create(function()local a=UIEffectUtil:playArmatureOnce("wupinhuode_uibao_1",nil,ccp(85,65),2,k,2)a:setScale(1.2)end)q:addObject(r)local s=CCCallFunc:create(function()k:setOpacity(255)if a._id==3 then AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_VIP)end local h=function()d=d+1 a:_moveRewardMotion(b,c,d,e,f)end a:checkSpecialItem(index,k,h)end)q:addObject(s)k:runAction(CCSequence:create(q))end
_B(_M,"_sortPanel",8166,"checkSpecialItem",1385,"setRewardMoveMotion",6591)
function buyHandler(a)if a._id==3 then if g.mainData.raffleData:getCurBuyTimesLimit()>=g.mainData.raffleData:getMaxBuyTimesLimit()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"vip_raffle_buy_null",tip2=lang"vip_raffle_is_timeto_buyvip_buy"})return end else if g.mainData.raffleData:getCurBuyTimesRed()>=g.mainData.raffleData:getMaxBuyTimesRed()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"vip_raffle_buy_null",tip2=lang"vip_raffle_is_timeto_buyvip_buy"})return end end if a.float_soundid then AudioEngine.stopEffect(a.float_soundid)end a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(false)if a._id==3 then a._proxy:sendLimitRaffleServer(a.pos-1)else a._proxy:sendRedRaffleServer(a.pos-1)end end
function buyHandlerTen(a)if a.float_soundid then AudioEngine.stopEffect(a.float_soundid)end a._proxy:sendLimitTenRaffleServer()end
function updateCost(a)local b=a._proxy:getFreeTimes(a._id)local c=a._proxy:getCostTipsByIdAndType(a._id,RaffleConst.RAFFLE_SIGNAL)a.tfd_costgold:setText(c.cost)if c.pic then a.img_buy_one:loadTexture(c.pic)a.img_have_gold:loadTexture(c.pic)end local d=c.cost_itemtype local e=g.mainData.bagData:getNumByTempId(d)a.tfd_gold:setText(e)if e<c.cost then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xec,0xd7,0xb7))end end
_B(_M,"timeendNoter",597)
function cbRaffleSucess(a,b)AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)a.rewards={}a.items={}for c,d in pairs(b.data.reward[1])do local e,f,h,i=g.util:parseDrops(d)local j=g.util:mergeTable(e,f)local k=g.util:mergeTable(h,i)local l=g.util:mergeTable(j,k)g.rewardManager:addRewardsByFixTb(f,false)local m=g.util:parseDropsToTable(d)table.insert(a.rewards,m[1])table.insert(a.items,m[1])if type(d.hero)=="table"then for n,o in pairs(d.hero)do table.insert(a.items,{g.priceTypeConst.HERO,tonumber(n),1,tonumber(o)})table.insert(a.rewards,{g.priceTypeConst.HERO,tonumber(n),1,tonumber(o)})end end end a:resetLayer()end
_B(_M,"resetLayer",821,"removeAllItems",5152)
function updateLuck(a,b,c)local d=b if b>=a._max_luck then d=a._max_luck end a.probar_luck:setPercent(d/a._max_luck*100)a.tfd_pro_luck:setText(b.."/"..a._max_luck)a.label_luck:setVisible(true)a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(false)end
function updateLayer(a)a._max_luck=a._proxy:getMaxLuckNum(a._id)if a._id==3 then a._cur_luck=g.mainData.raffleData:getCurLuckNum()a.cur_hot_id,a.next_hot_id=g.mainData.raffleData:getHotIdsByHotPos(nil,a.pos)else a._cur_luck=g.mainData.raffleData:getCurLuckNumRed()a.cur_hot_id,a.next_hot_id=g.mainData.raffleData:getRedIdsByHotPos(nil,a.pos)end a.cur_hero_tid=g.mainData.raffleData:getMainHeroIdByHotId(a.cur_hot_id)a.cur_hero_reader=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)local b=a.cur_hero_reader.init_quality a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(b))if#a.items<=6 then a.tabListUI:setSize(CCSize(700,310))a.tabListUI:setPosition(ccp(-220,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,3,130,20)else a.tabListUI:setSize(CCSize(800,310))a.tabListUI:setPosition(ccp(-390,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,5,130,20)end local c=function()a:startMotion()end if a.flag_first==true then if a._id==3 then a:playJuanzhou(c)else a:playJuanzhouRed(c)end else c()end a:updateCost()end
_B(_M,"blackBg",7024,"setBtnVisible",4114)
function getName(a)return g.panelNameConst.raffleVipShowPanel end
function backHandler(a)g.moduleManager.close(g.panelNameConst.raffleVipShowPanel)end
_B(_M,"dispose",6940)
if not _patchedDeepAudit3V1_scripts_game_modules_raffle_RaffleVipShowPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_raffle_RaffleVipShowPanel_lua=true pcall(function()if RaffleProxy and not RaffleProxy._patchedAudit3RaffleProxy then RaffleProxy._patchedAudit3RaffleProxy=true local a=RaffleProxy.onResponseOneRaffle function RaffleProxy.onResponseOneRaffle(b,c,d,e)if type(c)~="table"or not c.reward then sendNotification"NOTE_AUDIT3_RAFFLE_RECOVER"return end return a(b,c,d,e)end local b=RaffleProxy.onResponseMultiRaffle function RaffleProxy.onResponseMultiRaffle(a,c,d,e,f)if type(c)~="table"or not c.reward then sendNotification"NOTE_AUDIT3_RAFFLE_RECOVER"return end return b(a,c,d,e,f)end if RaffleProxy.onQuickBuy then local c=RaffleProxy.onQuickBuy function RaffleProxy.onQuickBuy(a,b,d)if type(b)~="table"or type(b.reward)~="table"then return end return c(a,b,d)end end if RaffleProxy.sendBuyToken then function RaffleProxy.sendBuyToken(a,b,c,d,e)if not b or not c then return end g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(f)if f=="err"or f=="fail"or f==false then return end a._cost_items=a._cost_items or{}a._cost_items[b]=(g.mainData.bagData:getNumByTempId(b)or 0)if a._cost_items[b]<c then a._cost_items[b]=c end a:updateCostTokenCostTips()g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,d}local h={g.priceTypeConst.ITEM,b,c}g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h})if e then e()end end,{c})end end if RaffleProxy.openSureBuyTokenPanel then function RaffleProxy.openSureBuyTokenPanel(a,b,c,d)local e=b.cost_itemtype local f=(a._cost_items and a._cost_items[e])or g.mainData.bagData:getNumByTempId(e)or 0 local h=b.cost or 1 local i=g.databaseManager.currentConfigReader:getBuyTokenCost()local j=math.max(1,h-f)local k=j*i local l=function()if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(b)if b=="err"or b=="fail"or b==false then sendNotification"NOTE_AUDIT3_RAFFLE_RECOVER"return end a._cost_items=a._cost_items or{}a._cost_items[e]=math.max((a._cost_items[e]or 0)+j,g.mainData.bagData:getNumByTempId(e)or 0)a:resetAllCostTips()g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,k}if c then c(d)end end,{j})end end local m=function(a)g.mainData.raffleData:setShowBuyFlag(a)end if g.mainData.raffleData:getShowBuyFlag()then l()else g.moduleManager.open(g.panelNameConst.spendGoldPanel,{cancelCb=nil,sureCb=l,tip1=string.format(lang"translate_1141",k,j),tip2="",spendNum=0,title=lang"prompt",cancelBtnText=lang"cancel",sureBtnText=lang"ok",alertType=1,selecteCb=m})end end end end end)function updateFragNum(a)if a._proxy then a._proxy._cost_items={}if a._proxy.resetAllCostTips then a._proxy:resetAllCostTips()end end if a.tfd_frag~=nil and a.cur_hero_reader then a.cur_frag_tid=a.cur_hero_reader.hero_fragment local b=g.mainData.bagData:getNumByTempId(a.cur_frag_tid)a.tfd_frag:setText(a.cur_hero_reader.name..lang"bag_button_fragment".."x"..b)a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(a.cur_hero_reader.init_quality))a.tfd_frag:setColor(a.cur_color)end a:updateCost()end function buyHandler(a)local b=(a._proxy and a._proxy.getFreeTimes and tonumber(a._proxy:getFreeTimes(a._id)))or 0 if b<=0 then if a._id==3 then if g.mainData.raffleData:getCurBuyTimesLimit()>=g.mainData.raffleData:getMaxBuyTimesLimit()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"vip_raffle_buy_null",tip2=lang"vip_raffle_is_timeto_buyvip_buy"})return end else if g.mainData.raffleData:getCurBuyTimesRed()>=g.mainData.raffleData:getMaxBuyTimesRed()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"vip_raffle_buy_null",tip2=lang"vip_raffle_is_timeto_buyvip_buy"})return end end end if a.float_soundid then AudioEngine.stopEffect(a.float_soundid)end a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(false)if a._id==3 then a._proxy:sendLimitRaffleServer(a.pos-1)else a._proxy:sendRedRaffleServer(a.pos-1)end end end if not _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleVipShowPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_raffle_RaffleVipShowPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"gainItem/wupinhuode_baoguang_1"g.assetManager:loadRes"gainItem/wupinhuode_wupindonghua_1"g.assetManager:loadRes"common/xingyunbx_dakai_1"g.assetManager:loadRes"common/xingyunbx_dakai_2"g.assetManager:loadRes"common/redianchoujiangTX"g.assetManager:loadRes"common/redianchoujiangTX_baiping"g.assetManager:loadRes"common/hongjiangchouquTX_bomb"g.assetManager:loadRes"common/hongjiangchouquTX_up_1"g.assetManager:loadRes"common/hongjiangchouquTX_up_2"g.assetManager:loadRes"common/hongjiangchouquTX_down"g.assetManager:loadRes"common/hongjiangchouquTX_fire_up"g.assetManager:loadRes"common/hongjiangchouquTX_fire_down"super.loadRes(a)end function removeRes(a)g.assetManager:removeRes"gainItem/wupinhuode_baoguang_1"g.assetManager:removeRes"gainItem/wupinhuode_wupindonghua_1"g.assetManager:removeRes"common/xingyunbx_dakai_1"g.assetManager:removeRes"common/xingyunbx_dakai_2"g.assetManager:removeRes"common/redianchoujiangTX"g.assetManager:removeRes"common/redianchoujiangTX_baiping"g.assetManager:removeRes"common/hongjiangchouquTX_bomb"g.assetManager:removeRes"common/hongjiangchouquTX_up_1"g.assetManager:removeRes"common/hongjiangchouquTX_up_2"g.assetManager:removeRes"common/hongjiangchouquTX_down"g.assetManager:removeRes"common/hongjiangchouquTX_fire_up"g.assetManager:removeRes"common/hongjiangchouquTX_fire_down"super.removeRes(a)end end end)
_A("game/modules/raffle/book/RaffleBookCell","game/modules/raffle/RaffleReviewCell")
_R("game/modules/raffle/book/RaffleBookPanel",function(...) module(...,_SU"BaseUI",_PS)
RaffleConst=_RC"RaffleConst"
TabButtonList=_RU"TabButtonList"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
RaffleReviewTitleCell=_RM"raffle.book.RaffleBookTitleCell"
ListViewTitleDto=_RS"ListViewTitleDto"
RaffleReviewCell=_RM"raffle.book.RaffleBookCell"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
HeroConst=_RC"HeroConst"
_proxy=nil
_cur_raffle_id=nil
_cur_country=nil
_all_heros=nil
_list_datas=nil
function dispose(a)
a._cur_raffle_id=nil
a._cur_country=nil
a._all_heros=nil
a._list_datas=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b)
a._cur_raffle_id=19
a.heroIds=g.mainData.heroBookData:getRecoIds()
a.tb_pos={0,0,0,0}
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_illustrated_handbook_hero")
a:addChild(a._panel)
a._panel:addEvent(a:createEventTable())
a._cur_country=HeroConst.country_wei
a.cur_pos=1
a._btn_wei=a._panel:getUIByName("Image_country1")
a._btn_wei:setTouchEnabled(true)
a:addCountryIcon(a._btn_wei,1)
a._btn_shu=a._panel:getUIByName("Image_country2")
a._btn_shu:setTouchEnabled(true)
a:addCountryIcon(a._btn_shu,2)
a._btn_wu=a._panel:getUIByName("Image_country3")
a._btn_wu:setTouchEnabled(true)
a:addCountryIcon(a._btn_wu,3)
a._btn_qun=a._panel:getUIByName("Image_country4")
a._btn_qun:setTouchEnabled(true)
a:addCountryIcon(a._btn_qun,4)
a.tabButtons=TabButtonList:new()
local b={}
b[a._btn_wei]=function()a:weiHandler()end
b[a._btn_shu]=function()a:shuHandler()end
b[a._btn_wu]=function()a:wuHandler()end
b[a._btn_qun]=function()a:qunHandler()end
local c={}
c[a._btn_wei]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_shu]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_wu]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_qun]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a._btn_wei)
a.tab_map={}
for d=1,4 do
a.tab_map[d]=a._panel:getUIByName("Image_countryBg"..d)
end
a._list_view=a._panel:getUIByName("ListView_7")
a._list_adapter=ListViewWithTitleLineAdapter:new()
a._list_adapter:regUI(a._list_view,RaffleReviewCell,110,RaffleReviewTitleCell,30,15,7,5,115)
a:updateListView()
a.tab_map[1]:setVisible(true)
end
_B(_M,"addCountryIcon",4227,"sortHeroInfo",7054,"initHeroData",8252)
function updateListView(a)
if not a._list_datas or not a._list_datas[a._cur_country]then
a:initHeroData()
end
for b=1,4 do
a.tab_map[b]:setVisible(false)
end
local c=a._list_datas[a._cur_country]or{}
Logger.showInfo("cur_data--%s",c)
if c then
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(c)
end
end
function weiHandler(a)
a._cur_country=HeroConst.country_wei
a.cur_pos=1
a:updateListView()
a.tab_map[1]:setVisible(true)
end
function shuHandler(a)
a._cur_country=HeroConst.country_shu
a.cur_pos=2
a:updateListView()
a.tab_map[2]:setVisible(true)
end
function wuHandler(a)
a._cur_country=HeroConst.country_wu
a.cur_pos=3
a:updateListView()
a.tab_map[3]:setVisible(true)
end
function qunHandler(a)
a._cur_country=HeroConst.country_qun
a.cur_pos=4
a:updateListView()
a.tab_map[4]:setVisible(true)
end
_B(_M,"createEventTable",533,"createInstance",239) end)
_R("game/modules/raffle/book/RaffleBookTitleCell",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_illustrated_handbook_hero_cell")
a:addChild(a._panel)
a._label=a._panel:getUIByName("Image_hero")
a.word={"","lvse","lanse","zise","chengse","hongse","jinse","anjin","zijin","caijin","panjin","liujin","xuanjin"}
end
_B(_M,"setData",1849)
function updateCell(a)
if a._data then
Logger.showInfo("self._data:getData()--%s,%s",a._data:getData(),g.resPathConst.GameImage.."choujiang/"..a.word[a._data:getData()]..".png")
a._label:loadTexture(g.resPathConst.GameImage.."choujiang/"..a.word[a._data:getData()]..".png")
end
end end)
_R("game/modules/raffle/raffleChildPanel/RaffleGetPanelGod",function()return function(...) module(...,_SM"raffle.RaffleGetPanel",_PS)RaffleProxy=_RM"raffle.RaffleProxy"RaffleConst=_RC"RaffleConst"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function dispose(a)for b=1,#(a.luck_info)do if a.sprite[b]~=nil then a.sprite[b]:dispose()a.sprite[b]:removeFromParentAndCleanup(true)a.sprite[b]=nil end end g.numberUtil:killAllMotions()super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b,c)a.sprite={}a.img_dazhe:setVisible(true)a.pro_luck:setVisible(false)a.tfd_pro_luck:setVisible(false)a.img_token_bg:setVisible(true)a.quickBtn:setVisible(false)a.tb_img_head={}a.tb_tfd_luck={}a.tb_img_received={}for d=1,3 do a.tb_img_head[d]=a._panel:getUIByName("Image_headBg"..d)a.tb_tfd_luck[d]=a._panel:getUIByName("Label_luck"..d)a.tb_img_received[d]=a._panel:getUIByName("Image_yilingqu"..d)g.util.addLabelStrokeHex(a.tb_tfd_luck[d],"4d2c0f")a.tb_img_received[d]:setZOrder(10)end a.tfd_cur_luck=a._panel:getUIByName"Label_luckTotal"g.util.addLabelStrokeHex(a.tfd_cur_luck,"4d2c0f")a:setLuckInfo()end
function setLuckInfo(a)a.cur_luck_num=a._proxy:getCurLuckNumOfGod(a._raffle_id)a.max_luck_num=a._proxy:getMaxLuckNumOfGod(a._raffle_id)a.luck_info=a._proxy:getLuckInfo(a._raffle_id)for b=1,#(a.luck_info)do local c=a.luck_info[b]a.tb_tfd_luck[b]:setText(c.need_luck)local d=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,c.tid,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)d:setPosition(ccp(0,0))d:setAnchorPoint(ccp(.5,.5))a.tb_img_head[b]:addChild(d)d:setZOrder(1)local e=BaseHeroIcon:new()e:setHtid(c.dbItem.head_pic_tid,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)e:setPosition(ccp(0,0))e:setAnchorPoint(ccp(.5,.5))a.tb_img_head[b]:addChild(e)e:setZOrder(2)a.tb_img_received[b]:setVisible(false)a:regNode(d,c)if c.receive_st==0 then a.tb_img_received[b]:setVisible(false)g.util:shader(d,1,true)g.util:shader(e,1,true)if a.sprite[b]~=nil then a.sprite[b]:setVisible(false)end elseif c.receive_st==1 then a.tb_img_received[b]:setVisible(false)g.util:shader(d,0,true)g.util:shader(e,0,true)elseif c.receive_st==2 then a.tb_img_received[b]:setVisible(true)g.util:shader(d,0,true)if a.sprite[b]~=nil then a.sprite[b]:setVisible(false)end end end a.tfd_cur_luck:setText(a.cur_luck_num)end
function updateLuck(a,b,c)if b==nil then b=0 end if b>=a.max_luck_num then b=a.max_luck_num end a.probar_luck:setPercent(b/a.max_luck_num*100)a.tfd_luck:setText(b.."/"..a.max_luck_num)end
function regNode(a,b,c)local d=function(b,d)if d==TOUCH_EVENT_BEGAN then if c.receive_st==1 or c.receive_st==0 then a.cur_sel_lucknum=c.need_luck a.cur_sel_choose=c.dbItem.choose local function e()end AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(g.panelNameConst.raffleItemChoosePanel,{data=c.dbItem.choose,cb=funCb,st=c.receive_st})else g.alertSuspend:showAlert(lang"have_get_reward")end elseif d==TOUCH_EVENT_ENDED or d==TOUCH_EVENT_CANCELED then end end b:setTouchEnabled(true)b:addTouchEventListener(d)end
function onChooseCall(a,b)a._proxy:sendReceiveLuckHero(a.cur_sel_lucknum,b.data.index-1)end
function oneRaffleHandler(a)a.luck_per=a._proxy:getCurLuckNumOfGod(a._raffle_id)if a._effectSoundId~=nil then AudioEngine.stopEffect(a._effectSoundId)end g.guideManager:nextStep(a._guideDto)a._proxy:sendOneRaffleServer(a._raffle_id)end
function cbReceiveSucess(a,b)local c={}table.insert(c,a.cur_sel_choose[b.data[2]+1])g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)a:setLuckInfo()end
_B(_M,"tenRaffleHandler",1393)
function backHandler(a)g.guideManager:nextStep(a._guideDto)g.moduleManager.close(g.panelNameConst.raffleGetPanelGod)end
function getName(a)return g.panelNameConst.raffleGetPanelGod end
function updateCost(a)local b=a._proxy:getFreeLimitTimesById(RaffleConst.RAFFLE_GOD_ID)local c=a._proxy:getFreeTimes(RaffleConst.RAFFLE_GOD_ID)local d,e,f=a._proxy:getIsFree(RaffleConst.RAFFLE_GOD_ID)local h=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_SIGNAL)if d then a.tfd_cost_free:setVisible(true)a.img_cost_left:setVisible(false)a.tfd_cost_left:setVisible(false)else a.tfd_cost_free:setVisible(false)a.img_cost_left:setVisible(true)a.tfd_cost_left:setVisible(true)a.img_cost_left:loadTexture(h.pic)a.img_cost_left:setScale(h.scale)if g.priceTypeConst.GOLD==h.cost_type then a.tfd_cost_left:setText(h.cost)else a.tfd_cost_left:setText("x"..h.cost)end if h.less_item==true and h.less_coin then a.tfd_cost_left:setColor(ccc3(0xdc,0x37,0x37))else a.tfd_cost_left:setColor(ccc3(0xec,0xd7,0xb7))end end local i=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_MULTILE)a.img_cost_right:loadTexture(i.pic)a.img_cost_right:setScale(i.scale)if g.priceTypeConst.GOLD==i.cost_type then a.tfd_cost_right:setText(i.cost)else a.tfd_cost_right:setText("x"..i.cost)end if i.less_item==true and i.less_coin then a.tfd_cost_right:setColor(ccc3(0xdc,0x37,0x37))else a.tfd_cost_right:setColor(ccc3(0xec,0xd7,0xb7))end local j=g.mainData.raffleData:getFirstTenRaffle(a._raffle_id)local k=g.mainData.userdata.vip local l=g.databaseManager.vipReader:getOpenFirstTenGodDiscount(k)if j==true and l==true then a.tfd_dazhe:setText(lang"raffle_sanzhe")else a.tfd_dazhe:setText(lang"raffle_chaozhi")end a.costTypeTen=i.cost_itemtype local m,n=g.databaseManager.currentConfigReader:getBuyTokenCost()local o=g.mainData.bagData:getNumByTempId(n)a.lb_have_token:setText(o)end
function updateGoal(a)local b,c,d=a._proxy:getLeftHighTimes(RaffleConst.RAFFLE_GOD_ID)local e=" "if b>0 then a.tfd_word3:setVisible(true)a.tfd_word4:setVisible(true)a.tfd_times:setVisible(true)a.tfd_pinzhi:setVisible(true)a.tfd_times:setText(b)a.tfd_pinzhi:setText(string.format(lang"raffle_again_color_str",c))a.tfd_pinzhi:setColor(d)a.tfd_word3:setPositionX(466)a.tfd_word3:setText(lang"raffle_to_get")else a.tfd_word3:setPositionX(520)a.tfd_word3:setText(lang"raffle_must_get")a.tfd_word4:setVisible(false)a.tfd_times:setVisible(false)end end
function updateRewardCopper(a)local b,c=a._proxy:getRewardCopperByIdAndType(RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_SIGNAL)a.tfd_price:setText(string.format(lang"raffle_limit_title",c))end
function openResultPanel(a)if g.moduleManager:checkHasOpenPanel(g.panelNameConst.raffleGetPanelGodResult)then return end g.moduleManager.open(g.panelNameConst.raffleGetPanelGodResult,{RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_RESULT})end
function initResources(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{{g.priceTypeConst.ITEM,g.priceTypeConst.ITEM_GOD_ID},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:addChild(a._resourcesUI,10)end
function getGuideName(a)return"RaffleGetPanelGod"end
_B(_M,"createTabSound",6467,"setAllChildPanelVisible",945,"playLuckTip",2)
function sendStatOnce(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE_GOD_ONE)end
function sendStatAgain(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE_GOD_AGAIN)end
function sendStatTen(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE_GOD_TEN)end
_B(_M,"buyTokenHandler",2739)
if not _patchedDeepAudit3V1_scripts_game_modules_raffle_raffleChildPanel_RaffleGetPanelGod_lua then _patchedDeepAudit3V1_scripts_game_modules_raffle_raffleChildPanel_RaffleGetPanelGod_lua=true pcall(function()if RaffleProxy and not RaffleProxy._patchedAudit3RaffleProxy then RaffleProxy._patchedAudit3RaffleProxy=true local a=RaffleProxy.onResponseOneRaffle function RaffleProxy.onResponseOneRaffle(b,c,d,e)if type(c)~="table"or not c.reward then sendNotification"NOTE_AUDIT3_RAFFLE_RECOVER"return end return a(b,c,d,e)end local b=RaffleProxy.onResponseMultiRaffle function RaffleProxy.onResponseMultiRaffle(a,c,d,e,f)if type(c)~="table"or not c.reward then sendNotification"NOTE_AUDIT3_RAFFLE_RECOVER"return end return b(a,c,d,e,f)end if RaffleProxy.onQuickBuy then local c=RaffleProxy.onQuickBuy function RaffleProxy.onQuickBuy(a,b,d)if type(b)~="table"or type(b.reward)~="table"then return end return c(a,b,d)end end if RaffleProxy.sendBuyToken then function RaffleProxy.sendBuyToken(a,b,c,d,e)if not b or not c then return end g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(f)if f=="err"or f=="fail"or f==false then return end a._cost_items=a._cost_items or{}a._cost_items[b]=(g.mainData.bagData:getNumByTempId(b)or 0)if a._cost_items[b]<c then a._cost_items[b]=c end a:updateCostTokenCostTips()g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,d}local h={g.priceTypeConst.ITEM,b,c}g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h})if e then e()end end,{c})end end if RaffleProxy.openSureBuyTokenPanel then function RaffleProxy.openSureBuyTokenPanel(a,b,c,d)local e=b.cost_itemtype local f=(a._cost_items and a._cost_items[e])or g.mainData.bagData:getNumByTempId(e)or 0 local h=b.cost or 1 local i=g.databaseManager.currentConfigReader:getBuyTokenCost()local j=math.max(1,h-f)local k=j*i local l=function()if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(b)if b=="err"or b=="fail"or b==false then sendNotification"NOTE_AUDIT3_RAFFLE_RECOVER"return end a._cost_items=a._cost_items or{}a._cost_items[e]=math.max((a._cost_items[e]or 0)+j,g.mainData.bagData:getNumByTempId(e)or 0)a:resetAllCostTips()g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,k}if c then c(d)end end,{j})end end local m=function(a)g.mainData.raffleData:setShowBuyFlag(a)end if g.mainData.raffleData:getShowBuyFlag()then l()else g.moduleManager.open(g.panelNameConst.spendGoldPanel,{cancelCb=nil,sureCb=l,tip1=string.format(lang"translate_1141",k,j),tip2="",spendNum=0,title=lang"prompt",cancelBtnText=lang"cancel",sureBtnText=lang"ok",alertType=1,selecteCb=m})end end end end end)local f=setLuckInfo function setLuckInfo(a)if a._luckHeadNodes then for b,c in pairs(a._luckHeadNodes)do for d,e in ipairs(c)do if e and not tolua.isnull(e)then e:removeFromParentAndCleanup(true)end end end end a._luckHeadNodes={}a.cur_luck_num=a._proxy:getCurLuckNumOfGod(a._raffle_id)a.max_luck_num=a._proxy:getMaxLuckNumOfGod(a._raffle_id)a.luck_info=a._proxy:getLuckInfo(a._raffle_id)or{}for f=1,#a.luck_info do local h=a.luck_info[f]a.tb_tfd_luck[f]:setText(h.need_luck)local i=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,h.tid,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)i:setPosition(ccp(0,0))i:setAnchorPoint(ccp(.5,.5))a.tb_img_head[f]:addChild(i)i:setZOrder(1)local j=BaseHeroIcon:new()j:setHtid(h.dbItem.head_pic_tid,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)j:setPosition(ccp(0,0))j:setAnchorPoint(ccp(.5,.5))a.tb_img_head[f]:addChild(j)j:setZOrder(2)a._luckHeadNodes[f]={i,j}a.tb_img_received[f]:setVisible(false)a:regNode(i,h)if h.receive_st==0 then a.tb_img_received[f]:setVisible(false)g.util:shader(i,1,true)g.util:shader(j,1,true)if a.sprite[f]~=nil then a.sprite[f]:setVisible(false)end elseif h.receive_st==1 then a.tb_img_received[f]:setVisible(false)g.util:shader(i,0,true)g.util:shader(j,0,true)elseif h.receive_st==2 then a.tb_img_received[f]:setVisible(true)g.util:shader(i,0,true)if a.sprite[f]~=nil then a.sprite[f]:setVisible(false)end end end a.tfd_cur_luck:setText(a.cur_luck_num)end end if not _patchedRecheck4RaffleGetGodLuckV1 then _patchedRecheck4RaffleGetGodLuckV1=true local e=setLuckInfo function setLuckInfo(a)if e then e(a)end if type(a.luck_info)~="table"or type(a.tb_img_head)~="table"then return end a.sprite=a.sprite or{}for b=1,#a.luck_info do local c=a.luck_info[b]local d=a.tb_img_head[b]if c and d and not tolua.isnull(d)then if c.receive_st==1 then if a.sprite[b]==nil or tolua.isnull(a.sprite[b])then local f,h=pcall(function()local a={type=g.modelConst.MT_NORMALEFFECT,motion_id="wupinhuode_uihuang_1",path="gainItem/"}local b=g.actionDisplayManager:getActionSprite(a)d:addNode(b)b:setPosition(ccp(0,0))b:play()return b end)if f and h then a.sprite[b]=h end else a.sprite[b]:setVisible(true)end elseif a.sprite[b]and not tolua.isnull(a.sprite[b])then a.sprite[b]:setVisible(false)end end end end end end end,true)
_R("game/modules/raffle/raffleChildPanel/RaffleGetPanelGodResult",function(...) module(...,_SM"raffle.raffleChildPanel.RaffleGetPanelGod",_PS)RaffleProxy=_RM"raffle.RaffleProxy"RaffleConst=_RC"RaffleConst"
_B(_M,"dispose",224)
function ctor(a,b,c)super.ctor(a,b,c)a._original_data=a._proxy:getRaffleData()a:playHero()a.img_bg:loadTexture(a.bg_path_arm)a.img_light:setVisible(false)a.btn_back:setVisible(false)a.btn_review:setVisible(false)a.img_dazhe:setVisible(false)a.img_luck:setVisible(false)a.pro_luck:setVisible(true)a.tfd_pro_luck:setVisible(true)a.img_token_bg:setVisible(false)a:updateRewardCopper()a.luck_per=g.mainData.raffleData:getPerLuckNumOfGod(a._raffle_id)a.cur_luck_num=a._proxy:getCurLuckNumOfGod(a._raffle_id)a:updateLuck(a.cur_luck_num)end
function backHandler(a)if g.guideManager:getCurStepName()=="RaffleGetPanelGodResult"then g.moduleManager.close(g.panelNameConst.raffleGetPanelGod)g.moduleManager.close(g.panelNameConst.raffleMainPanel)end if a._effectSoundId~=nil then AudioEngine.stopEffect(a._effectSoundId)end g.guideManager:nextStep(a._guideDto)g.moduleManager.close(g.panelNameConst.raffleGetPanelGodResult)g.moduleManager.close(g.panelNameConst.raffleGetPanelGod)end
function getName(a)return g.panelNameConst.raffleGetPanelGodResult end
function openResultPanel(a)a:playHero()end
function getGuideName(a)return"RaffleGetPanelGodResult"end
_B(_M,"initResources",2,"createTabSound",6467,"setAllChildPanelVisible",945)
function playLuckTip(a,b,c)a.cur_luck_num=a._proxy:getCurLuckNumOfGod(a._raffle_id)a:updateLuck(a.cur_luck_num)end end)
_R("game/modules/raffle/raffleChildPanel/RaffleGetPanelTro",function(...) module(...,_SM"raffle.RaffleGetPanel",_PS)RaffleProxy=_RM"raffle.RaffleProxy"RaffleConst=_RC"RaffleConst"
_B(_M,"dispose",224)
function ctor(a,b,c)super.ctor(a,b,c)a.img_title:loadTexture(g.resPathConst.PublicSource..a.Img_title_tro)a.img_luck:setVisible(false)a.btn_act:setVisible(false)a.pro_luck:setVisible(false)a.tfd_pro_luck:setVisible(false)end
function oneRaffleHandler(a)if a._effectSoundId~=nil then AudioEngine.stopEffect(a._effectSoundId)end a._proxy:sendOneRaffleServer(a._raffle_id)end
function quickBuy(a)a._proxy:quickBuy(a._raffle_id)end
_B(_M,"tenRaffleHandler",792)
function backHandler(a)g.moduleManager.close(g.panelNameConst.raffleGetPanelTro)end
function getName(a)return g.panelNameConst.raffleGetPanelTro end
function updateCost(a)local b=a._proxy:getFreeLimitTimesById(RaffleConst.RAFFLE_TROOPERS_ID)local c=a._proxy:getFreeTimes(RaffleConst.RAFFLE_TROOPERS_ID)local d,e,f=a._proxy:getIsFree(RaffleConst.RAFFLE_TROOPERS_ID)local h=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_SIGNAL)local i=g.mainData.userdata if d then if i.level>i.currentConfig.quickRaffle_lv then a.btn_one:setVisible(false)a.quickBtn:setVisible(true)a.tfd_cost_free:setVisible(true)a.img_cost_left:setVisible(false)a.tfd_cost_left:setVisible(false)else a.btn_one:setVisible(true)a.quickBtn:setVisible(false)a.tfd_cost_free:setVisible(true)a.img_cost_left:setVisible(false)a.tfd_cost_left:setVisible(false)end else a.btn_one:setVisible(true)a.quickBtn:setVisible(false)a.tfd_cost_free:setVisible(false)a.img_cost_left:setVisible(true)a.tfd_cost_left:setVisible(true)a.img_cost_left:loadTexture(h.pic)a.img_cost_left:setScale(h.scale)if g.priceTypeConst.GOLD==h.cost_type then a.tfd_cost_left:setText(h.cost)else a.tfd_cost_left:setText("x"..h.cost)end if h.less_item==true then a.tfd_cost_left:setColor(ccc3(0xdc,0x37,0x37))else a.tfd_cost_left:setColor(ccc3(0xec,0xd7,0xb7))end end local j=a._proxy:getCostTipsByIdAndType(RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_MULTILE)a.img_cost_right:loadTexture(j.pic)a.img_cost_right:setScale(j.scale)if g.priceTypeConst.GOLD==j.cost_type then a.tfd_cost_right:setText(j.cost)else a.tfd_cost_right:setText("x"..j.cost)end if j.less_item==true then a.tfd_cost_right:setColor(ccc3(0xdc,0x37,0x37))else a.tfd_cost_right:setColor(ccc3(0xec,0xd7,0xb7))end end
function updateGoal(a)a.tfd_word3:setVisible(false)a.tfd_word4:setVisible(false)a.tfd_times:setVisible(false)a.tfd_pinzhi:setVisible(false)end
function updateRewardCopper(a)local b,c=a._proxy:getRewardCopperByIdAndType(RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_SIGNAL)a.tfd_price:setText(string.format(lang"raffle_limit_title",c))end
function openResultPanel(a)if g.moduleManager:checkHasOpenPanel(g.panelNameConst.raffleGetPanelTroResult)then return end g.moduleManager.open(g.panelNameConst.raffleGetPanelTroResult,{RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_RESULT})end
function initResources(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{{g.priceTypeConst.ITEM,g.priceTypeConst.ITEM_TROOPERS_ID},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a._resourcesUI:setZOrder(10)a:addChild(a._resourcesUI)end
_B(_M,"createTabSound",6467)
function sendStatOnce(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE_TRO_ONE)end
function sendStatAgain(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE_TRO_AGAIN)end
function sendStatTen(a)g.stat.sendStat(g.pointConst.POINT_RAFFLE_TRO_TEN)end end)
_R("game/modules/raffle/raffleChildPanel/RaffleGetPanelTroResult",function(...) module(...,_SM"raffle.raffleChildPanel.RaffleGetPanelTro",_PS)
RaffleProxy=_RM"raffle.RaffleProxy"
RaffleConst=_RC"RaffleConst"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a._original_data=a._proxy:getRaffleData()
a:playHero()
a.img_bg:loadTexture(a.bg_path_arm)
a.img_light:setVisible(false)
a.btn_back:setVisible(false)
a.btn_review:setVisible(false)
a:updateRewardCopper()
end
function backHandler(a)
if a._effectSoundId~=nil then
AudioEngine.stopEffect(a._effectSoundId)
end
g.moduleManager.close(g.panelNameConst.raffleGetPanelTroResult)
g.moduleManager.close(g.panelNameConst.raffleGetPanelTro)
end
function getName(a)return g.panelNameConst.raffleGetPanelTroResult end
function openResultPanel(a)a:playHero()end
_B(_M,"initResources",2)
function createTabSound(a)
local b={}
b["Button_again"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_one"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ten"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chakanxinxi"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanxiannashi"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/raffle/raffleItemChoose/RaffleChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
RaffleChooseProxy=_RM"raffle.raffleItemChoose.RaffleChooseProxy"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_isSelect=nil
_index=nil
_data=nil
function addNoter(a)regNotification(g.noteConst.NOTE_RAFFLE_SELECT_GUOJIA,a.chooseGuojia,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_RAFFLE_SELECT_GUOJIA,a)end
function ctor(a)
super.ctor(a)
a.proxy=RaffleChooseProxy:ins()
a:addNoter()
a.panel=g.baseJsonUI:new("UI_recruit_chooseBagItem")
a.img_icon=a.panel:getUIByName("Image_1")
a.lb_name=a.panel:getUIByName("Label_2")
a._btn_select=a.panel:getUIByName("CheckBox_5")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._isSelect=false
g.util.addLabelStroke(a.lb_name,ccc3(0x00,0x00,0x00))
local b=function(b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
a:selected(b,c)
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a:cancleSelect()
Logger.showInfo("selected======CHECKBOX_STATE_EVENT_UNSELECTED")
end
end
a:cancleSelect()
Logger.showInfo("selected======ctor")
a._btn_select:addEventListenerCheckBox(b)
end
function selected(a,b,c)
Logger.showInfo("selected======")
if a._isSelect==false then
if a.proxy.itemChoose.currentSelected then
a.proxy.itemChoose.currentSelected:cancleSelect()
end
a.proxy.itemChoose.currentSelected=a
a.proxy.itemChoose.index=a._data.idx
a._isSelect=true
sendNotification(g.noteConst.NOTE_RAFFLE_SELECT_HERO,{idx=a._index})
else
a:cancleSelect()
end
end
function chooseGuojia(a)a:cancleSelect()end
function cancleSelect(a)
Logger.showInfo("cancleSelect---%s",a._isSelect)
if a.proxy.itemChoose.index~=nil then
Logger.showInfo("self.proxy.itemChoose.index--%s",a.proxy.itemChoose.index)
end
a._isSelect=false
if a.proxy.itemChoose.currentSelected~=nil then
a.proxy.itemChoose.currentSelected:setSelectState(a._isSelect)
end
a._btn_select:setSelectedState(false)
a.proxy.itemChoose.currentSelected=nil
a.proxy.itemChoose.index=nil
end
function setSelectState(a,b)a._isSelect=b end
function setButtonState(a,b)a._btn_select:setSelectedState(b)end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
local d={}
d[1]=b.fragtype
d[2]=b.fragid
d[3]=b.fragnum
Logger.showInfo("setData-111--%s--self._index",a._isSelect,a._index)
a:addItemIcon(d)
if a.proxy.itemChoose.chooseCountryFlag==true then
a:cancleSelect()
end
a._btn_select:setSelectedState(a._isSelect)
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_FLOAT,false,true)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a.itemIcon)
a:regNode(a.itemIcon,info)
a.lb_name:setText(a._data.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.init_quality)))
else
a:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
function regNode(a,b,c)
local d=function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
a:selected(b,c)
a._btn_select:setSelectedState(true)
elseif c==TOUCH_EVENT_ENDED or c==TOUCH_EVENT_CANCELED then
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(d)
end
_B(_M,"setSelected",2,"cancelSelected",2)
function dispose(a)a:removeNoter()a._isSelect=nil end end)
_R("game/modules/raffle/raffleItemChoose/RaffleChooseProxy",function(...) module(...,_SC"BaseProxy",_PS)itemChoose=nil _ins=nil
_B(_M,"ins",951,"ctor",1205) end)
_R("game/modules/raffle/raffleItemChoose/RaffleItemChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RaffleChooseCell=_RM"raffle.raffleItemChoose.RaffleChooseCell"
RaffleChooseProxy=_RM"raffle.raffleItemChoose.RaffleChooseProxy"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
HeroConst=_RC"HeroConst"
TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=RaffleChooseProxy:ins()
a._data=c.data
a._cb=c.cb
a._st=c.st
a:init()
a:addNoter()
end
function addNoter(a)
regNotification(g.noteConst.NOTE_RAFFLE_SELECT_HERO,a.updateListChoose,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_RAFFLE_SELECT_HERO,a)end
function init(a)
a.panel=g.baseJsonUI:new("UI_recruit_chooseBag")
a.listview=a.panel:getUIByName("ListView_7")
a.bt=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
if a._st==0 then
a.bt:setTouchEnabled(false)
g.util:shader(a.bt,1,true)
end
a.bt:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,RaffleChooseCell,155,10,4,154,0)
a.panel:setTouchEnabled(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_wei=a.panel:getUIByName("Image_country1")
a._btn_wei:setTouchEnabled(true)
a:addCountryIcon(a._btn_wei,1)
a._btn_shu=a.panel:getUIByName("Image_country2")
a._btn_shu:setTouchEnabled(true)
a:addCountryIcon(a._btn_shu,2)
a._btn_wu=a.panel:getUIByName("Image_country3")
a._btn_wu:setTouchEnabled(true)
a:addCountryIcon(a._btn_wu,3)
a._btn_qun=a.panel:getUIByName("Image_country4")
a._btn_qun:setTouchEnabled(true)
a:addCountryIcon(a._btn_qun,4)
a.tabButtons=TabButtonList:new()
local b={}
b[a._btn_wei]=function()a:weiHandler()end
b[a._btn_shu]=function()a:shuHandler()end
b[a._btn_wu]=function()a:wuHandler()end
b[a._btn_qun]=function()a:qunHandler()end
local c={}
c[a._btn_wei]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_shu]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_wu]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a._btn_qun]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a._btn_wei)
a.tab_map={}
for d=1,4 do
a.tab_map[d]=a.panel:getUIByName("Image_countryBg"..d)
end
a:initHeroData()
a._cur_country=HeroConst.country_wei
a:setListViewPos(a._all_heros[a._cur_country])
a:updateListView()
a.tab_map[1]:setVisible(true)
end
function updateListChoose(a,b)
for c,d in ipairs(a._listViewAdapter:getShowAllCell())do
if a.proxy.itemChoose.index~=nil then
Logger.showInfo("self.proxy.itemChoose.index--%s--%s--%s",a.proxy.itemChoose.index,b.data.idx,c)
end
if b.data.idx~=c then
d:setButtonState(false)
end
end
end
function weiHandler(a)
a._cur_country=HeroConst.country_wei
a.proxy.itemChoose.chooseCountryFlag=true
a:updateListView()
a.tab_map[1]:setVisible(true)
a.proxy.itemChoose.chooseCountryFlag=false
end
function shuHandler(a)
a._cur_country=HeroConst.country_shu
a.proxy.itemChoose.chooseCountryFlag=true
a:updateListView()
a.tab_map[2]:setVisible(true)
a.proxy.itemChoose.chooseCountryFlag=false
end
function wuHandler(a)
a._cur_country=HeroConst.country_wu
a.proxy.itemChoose.chooseCountryFlag=true
a:updateListView()
a.tab_map[3]:setVisible(true)
a.proxy.itemChoose.chooseCountryFlag=false
end
function qunHandler(a)
a._cur_country=HeroConst.country_qun
a.proxy.itemChoose.chooseCountryFlag=true
a:updateListView()
a.tab_map[4]:setVisible(true)
a.proxy.itemChoose.chooseCountryFlag=false
end
function initHeroData(a)
local b=a._data
a._all_heros={}
a._list_datas={}
if not b then
return
end
for c,d in pairs(b)do
local e=d[2]
if e then
local f=g.databaseManager.heroReader:getRowById(e)
local h={}
h.id=e
h.country=f.country
h.name=f.name
h.init_quality=f.init_quality
h.init_star=f.init_star
h.fragid=d[2]
h.idx=c
h.fragtype=d[1]
h.fragnum=d[3]
local i=tonumber(f["country"])
if i then
if not a._all_heros[i]then
a._all_heros[i]={}
end
table.insert(a._all_heros[i],h)
end
end
end
for j,k in pairs(a._all_heros)do
table.sort(k,a.sortHeroInfo)
end
end
_B(_M,"sortHeroInfo",7054)
function updateListView(a)
if not a._all_heros or not a._all_heros[a._cur_country]then
a:initHeroData()
end
local b=a._all_heros[a._cur_country]or{}
for c=1,4 do
a.tab_map[c]:setVisible(false)
end
if b then
a._listViewAdapter:resetData(b)
end
end
_B(_M,"addCountryIcon",4227)
function setListViewPos(a,b)
if#b<=4 then
a.listview:setPositionY(a.listview:getPositionY()-100)
end
end
_B(_M,"createTabEvent",2612,"createTabSound",1933)
function chooseItem(a)
if a.proxy.itemChoose.currentSelected==nil then
a:close()
else
local b={}
b.index=a.proxy.itemChoose.index
sendNotification(g.noteConst.RAFFLE_CHOOSECELLCALL,b)
a:close()
end
end
function dispose(a)
if a._cb~=nil then
a._cb()
end
a:removeNoter()
a.proxy.itemChoose={}
a.proxy=nil
end
function getName(a)return g.panelNameConst.raffleItemChoosePanel end end)
_R("game/modules/raffle/raffleMessage/RaffleMessageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.raffle_type={}
a.raffle_type[1]=lang("raffle_low_buy")
a.raffle_type[2]=lang("translate_1069")
a.raffle_type[3]=lang("raffle_high_buy")
a.raffle_type[4]=lang("translate_1070")
a.raffle_type[5]=lang("translate_2877")
a.raffle_type[6]=lang("translate_3674")
a.raffle_type[7]=lang("translate_4533")
a:initlayout()
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_recruit_message_show_cell")
a:addChild(a._panel)
a._label_message=a._panel:getUIByName("Label_message")
a._label_time=a._panel:getUIByName("Label_time")
end
function setData(a,b,c)
local d=g.priceIconFactory:getNameByTable(b["item"])
local e=string.format("%s",os.date("%m/%d %H:%M",b["time"]))
a._label_time:setText(e)
a._label_message:setText(string.format(lang("translate_1071"),c,b["uname"],a.raffle_type[b["raffle_type"]],d))
end
_B(_M,"dispose",224) end)
_R("game/modules/raffle/raffleMessage/RaffleMessageItem",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
RaffleMessageCell=_RM"raffle.raffleMessage.RaffleMessageCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b)
super.ctor(a)
a.listData={}
a.offset=0
a.isOver=false
a.typeFilter=b
a:initlayout()
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_recruit_message_show")
a:addChild(a._panel)
a._panel:addEvent(a:createEventTable())
a._btn_close=a._panel:getUIByName("Button_guanbi")
a._btn_open=a._panel:getUIByName("Button_zhankai")
a._img_bg=a._panel:getUIByName("Image_bg")
a._listView_show=a._panel:getUIByName("ListView_show")
a._label_Des=a._panel:getUIByName("Label_des")
a._img_bg:setPosition(ccp(455,460))
a._img_bg:setVisible(false)
a:initList()
end
function setState(a,b)
if b then
a._img_bg:setPosition(ccp(167,460))
a._img_bg:setVisible(true)
a._btn_open:setVisible(false)
else
a._img_bg:setPosition(ccp(455,460))
a._img_bg:setVisible(false)
a._btn_open:setVisible(true)
a.curState=nil
end
end
function createEventTable(a)
local b={}
b["Button_guanbi"]=function()a:moveItem(false)end
b["Button_zhankai"]=function()a:moveItem(true)end
return b
end
function moveItem(a,b)
if a.curState==b then return end
a.curState=b
if b then
local c=function(b,c)
a._img_bg:setVisible(true)
a._btn_open:setVisible(false)
UIEffectUtil:playMoveTo(a._img_bg,0,10,ccp(167,460),function()end)
a:setLastMainPop(b,c)
end
a:getLastMainPop(c)
else
UIEffectUtil:playMoveTo(a._img_bg,0,10,ccp(455,460),function()a._img_bg:setVisible(false)a._btn_open:setVisible(true)end)
end
end
function getLastMainPop(a,b)
local c=function(a,c)
if b then b(a,c)end
end
g.network:sendMsg("chat.getLastMainPop",c,{a.offset,20})
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_show,RaffleMessageCell,50,5,1,270,0)
a._listViewAdapter:regScorllViewEventCb(a.scrollingEvent,a)
end
function setLastMainPop(a,b,c)
if#b==0 then a.isOver=true end
a:addDataToList(a.listData,b)
a.offset=a.offset+20
a:resetList()
end
function addDataToList(a,b,c)
for d,e in ipairs(c)do
table.insert(b,e)
end
end
_B(_M,"resetList",1804)
function scrollingEvent(a,b,c)
if a.isOver then return end
local d=a._listView_show:getScrollToPercentVertical()or 0
if d and d>=80 and not a.isSend then
a.isSend=true
local e=function(b,c)
a:setLastMainPop(b,c)
a.isSend=false
end
a:getLastMainPop(e)
end
end
function getListData(a)
local b={}
for c,d in ipairs(a.listData)do
for e,f in pairs(d["va_item"])do
for h,i in ipairs(f)do
local j=nil
if e=="1"then
j={g.priceTypeConst.HERO,i,1}
elseif e=="2"then
j={g.priceTypeConst.ITEM,i,1}
end
local k={}
k["id"]=d["id"]
k["uname"]=d["uname"]
k["time"]=d["time"]
k["raffle_type"]=d["raffle_type"]
k["item"]=j
if not a.typeFilter or k["raffle_type"]==a.typeFilter then
table.insert(b,k)end
end
end
end
return b
end
_B(_M,"createInstance",239)
function dispose(a)
a.isOver=false
a.offset=0
a._listViewAdapter:dispose()
super.dispose(a)
end end)
