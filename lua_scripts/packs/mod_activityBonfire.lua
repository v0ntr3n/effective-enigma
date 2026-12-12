local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/activityBonfire/ActivityBonfireAccessCell",function(...)module(...,_SU
"BaseGuideCell",_PS)function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_activity_4year_bonfire_accessCell")a.icon=a.
panel:getUIByName("Image_access_icon")a.lb_copyName=a.panel:getUIByName("Label_access_name")a.lb_copyName=a.panel:
getUIByName("Label_access_name")a.img_lock=a.panel:getUIByName("Image_access_lock")a.img_go=a.panel:getUIByName(
"Image_access_go")a:addChild(a.panel)if g.guideManager:getCurStepName()=="HeroUnionPanel"then a.panel:setTouchEnabled(false)
else a.panel:setTouchEnabled(true)end a:setSize(a.panel:getSize())a.panel:addTouchEventListener(function(b,c)a:selected(b,c)
end)end function setFunction(a)a.lb_copyName:setText(a._linkData.linkDb.name)if a._linkData.linkDb.link_type==g.
linkGuideConst.LINK_NOT_JUMP then a.img_lock:setVisible(false)a.img_go:setVisible(false)else if a._linkData.isOpen==false
then a.img_lock:setVisible(true)a.img_go:setVisible(false)else a.img_lock:setVisible(false)a.img_go:setVisible(true)end end
end function selected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)if a.
_linkData.isOpen==true then if a._linkData.linkDb.link_type==g.linkGuideConst.LINK_COPY then g.moduleManager.open(g.
panelNameConst.copyPanel,{copyId=a._linkData.id})elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_SHOP then g.
shopManager:openShopById(a._linkData.linkDb.link_id[1])elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION
then if a._linkData.linkDb.link_id[1]>0 then g.linkTargetManager:linkById(a._linkData.linkDb.link_id[1],a._linkData.linkDb.
link_id[2])g.moduleManager.close(g.panelNameConst.activityBonfireAccessPanel)else g.alertSuspend:showAlert(lang("zyl_bag_62")
)return end elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_OPEN then g.alertSuspend:showAlert(lang(
"zyl_bag_62"))return elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP then return elseif a._linkData.
linkDb.link_type==g.linkGuideConst.LINK_HERO_LEGEND then local d=a._linkData.copyHeroLegendData.pageInfo local e={
copyChapterId=d.id,copyId=a._linkData.id,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst.heroLegendStronghScene
,e,true)elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_HERO_PILL then local f=a._linkData.copyHeroPillData.
pageInfo local h=a._linkData.id local i={copyChapterId=f.id,copyId=h,backBtnCb=function()end}g.moduleManager.open(g.
sceneNameConst.pillCopyStronghScene,i,true)end else g.alertSuspend:showAlert(lang("zyl_bag_63"))end end end end)_R(
"game/modules/activityBonfire/ActivityBonfireAccessPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ListItem=_RM"activityBonfire.ActivityBonfireAccessCell"LinkDto=
_RS"link.LinkDto"function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.data=c.data a.des=c.des a:initLayout()a:setOutSideClose(true)end function
initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_4year_bonfire_access")a:addWidget(a.panel)a.label_des=a.panel:getUIByName(
"Label_des")if a.des then a.label_des:setText(a.des)end local b={}for c,d in ipairs(a.data)do local e=LinkDto:new({linkType=g
.linkGuideConst.LINK_TYPE1,id=d})table.insert(b,e)end a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewWithBaseCellAdapter:regUI(a.panel:getUIByName("ListView_18"),ListItem,75,5,2,218,20)a._listViewWithBaseCellAdapter:
resetData(b)end function dispose(a)a._listViewWithBaseCellAdapter:dispose()super.dispose(a)end function getName(a)return g.
panelNameConst.activityBonfireAccessPanel end end)_R("game/modules/activityBonfire/ActivityBonfireBoxItem",function(...
)module(...,_SU"BaseUI",_PS)ActivityBonfireProxy=_RM"activityBonfire.ActivityBonfireProxy"function dispose(a)a.proxy=nil end
function ctor(a)a.proxy=ActivityBonfireProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_4year_bonfire_boxItem")a:addChild(a.panel)a.button_box=a.panel:getUIByName("Button_box")a.button_box:setScale(
0.8)a.label_number=a.panel:getUIByName("Label_number")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())end function setData(a,b)local c=a.proxy:getServerRewardById(b.id)a._info={id=b.id,score=b.score,reward=c}a.
label_number:setText(b.score..lang("translate_2642"))end function upData(a,b,c)a.id=b local d=a.proxy:checkIsFinishById(b)
local e="public_box_5_full"local f="public_box_5_open"if d then e="public_box_5_full"f="public_box_5_open"if c then e=string.
format("public_box_%d_full",c)f=string.format("public_box_%d_open",c)end else e="public_box_5_close"f="public_box_5_open"if c
then e=string.format("public_box_%d_close",c)f=string.format("public_box_%d_open",c)end end a.button_box:loadTextureNormal(
string.format("%sbox/%s.png",g.resPathConst.PublicSource,e))a.button_box:loadTextureDisabled(string.format("%sbox/%s.png",g.
resPathConst.PublicSource,f))a.button_box:setBright(not a.proxy:isBoxGotRewards(b))end function createTabEvent(a)local b={}b[
"Button_box"]=function()g.moduleManager.open(g.panelNameConst.activityBonfireWorldRewardPanel,{info=a._info,cb=function()a:
update(a.id)end})end return b end function createTabSound(a)local b={}b["Button_box"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end _B(_M,"createInstance",199)end)_R("game/modules/activityBonfire/ActivityBonfireDrumPanel",function()return
function(...)module(...,seeall("ui.BasePanel"),package.seeall)UIEffectUtil=require("ui.UIEffectUtil")function ctor(self,
options,args)super.ctor(self) if type(args)~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self.index=1 self.dbdata=g.festivalManager:getDb(g.festivalConst.ACTIVITY_4YEAR_BONFIRE):
getRowById(1)self.num=args.num self.closeCb=args.closeCb self:initLayout()self:animation()self:setBlackBg()end function
initLayout(self)self.panel=g.baseJsonUI:new("UI_activity_4year_bonfire_process")self:addWidget(self.panel)self.panel_playDrum
=self.panel:getUIByName("Panel_playDrum")self.panel_playDrum_num=self.panel:getUIByName("Panel_playDrum_num")self.
bonfireNumber=g.baseNumberImage:new(g.numberImageConst.BONFIRE)self.bonfireNumber:setPosition(ccp(-40,-60))self.
panel_playDrum_num:addChild(self.bonfireNumber)self.armature=UIEffectUtil:playArmature("jierigouhuoTX_jigu",
"jierigouhuoTX_jigu",ccp(0,0),1,self.panel_playDrum,nil)AudioEngine.playEffectByID(560)end function animation(self)self.
_timerId=g.timerManager:addTimer(0.03,self._onTimerHandler,self._onTimerComplete,25,self,self)end function _onTimerHandler(
self)if#self.dbdata["roll_number"]<self.index then self.index=0 end self.bonfireNumber:setText(self.dbdata["roll_number"][
self.index])self.index=self.index+1 end function _onTimerComplete(self)self.bonfireNumber:setText(self.num)local temp=self.
armature:getAnimation()temp:play("jierigouhuoTX_jigu_2")g.uiEffectUtil:delayDoCallback(self.panel,60,function()local closeCb=
self.closeCb local num=self.num self:close()if closeCb then closeCb(num)end end)end function _clearTimer(self)if self.
_timerId~=-1 then g.timerManager:removeTimer(self._timerId)end self._timerId=-1 end function getName(self)return g.
panelNameConst.activityBonfireDrumPanel end function dispose(self)self:_clearTimer()super.dispose(self)end end end,true)_R(
"game/modules/activityBonfire/ActivityBonfireHero",function(...)module(...,_SU"BaseUI",_PS)function ctor(a)a.m_checkRect=
CCRect(50,0,1360,720)a.m_speed=300 a.heroInfo=g.mainData.heroFormationData:getHeroInfo(1)a.motion_id_map={}a:addUserHero()end
function addUserHero(a)a.armature=a:newHero(a.heroInfo)a:addNode(a.armature,-4)a.armature:setScale(0.7)end function newHero(a
,b)local c=a.heroInfo:getMotionId()a:loadArmatureRes(c)local d=a.heroInfo:getIsDress()local e=a.heroInfo["record"][
"spine_effect"]local f=a.heroInfo:getMotionEffect()if d then e=nil end local h={type=g.modelConst.MT_NPC,motion_id=c,npcData=
{},is_scale=a.heroInfo["record"]["is_scale"],body_effect=e,motion_effect=f}local i=g.actionDisplayManager:creatActionSprite(h
)return i end _B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556)function walkHeroToPos(a,b,c)if not a.isGoOnWalk then a.
isGoOnWalk=true end if a.isRun then a:stopActionByTag(723)end local d=ccp(a:getPositionX(),a:getPositionY());local e=a:
checkHeroPos(a.m_checkRect,b);local f=ccpSub(e,d);local g=ccpDistance(e,d);local h=math.abs(g)/a.m_speed;local function i(b)a
.isGoOnWalk=false;a.isRun=false;if c then c()end end local j=CCCallFuncN:create(i);local k=CCMoveBy:create(h,f);local l=
CCSequence:createWithTwoActions(k,j);l:setTag(723)a:runAction(l)a.isRun=true end _B(_M,"checkHeroPos",7964,"setDirection",707
)function dispose(a)a:clearArmatureRes()end _B(_M,"createInstance",199)end)_R(
"game/modules/activityBonfire/ActivityBonfirePanel",function(...)module(...,_SU"BasePanel",_PS)ActivityBonfireProxy=_RM
"activityBonfire.ActivityBonfireProxy"ActivityBonfireHero=_RM"activityBonfire.ActivityBonfireHero"BonfireScoreProgressUI=_RM
"activityBonfire.BonfireScoreProgressUI"UIEffectUtil=_RU"UIEffectUtil"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")COLOR_NAME_LIST={"zhounianqing_yanhuaTX_hong",
"zhounianqing_yanhuaTX_huang","zhounianqing_yanhuaTX_lan","zhounianqing_yanhuaTX_zi"}POS_LIST={}function dispose(a)super.
dispose(a)a.proxy=nil if a._timeLblAdapter then a._timeLblAdapter:dispose()end if a.scoreProgress then a.scoreProgress:dispose()end g.assetManager:removeRes(
"common/jierigouhuoTX_yanhua_1")g.assetManager:removeRes("common/jierigouhuoTX_yanhua_2")g.assetManager:removeRes(
"common/jierigouhuoTX_yanhua_3")g.assetManager:removeRes("common/jierigouhuoTX_yanhua_4")g.assetManager:removeRes(
"common/jierigouhuoTX_jigu")g.assetManager:removeRes("common/jierigouhuoTX_huode")g.assetManager:removeRes(
"common/zhounianqing_yanhuaTX_hong")g.assetManager:removeRes("common/zhounianqing_yanhuaTX_huang")g.assetManager:removeRes(
"common/zhounianqing_yanhuaTX_lan")g.assetManager:removeRes("common/zhounianqing_yanhuaTX_zi")g.assetManager:removeRes(
"common/jierigouhuoTX_fire")g.network:removePushCallback("activity4yearBonfire.updateScore")g.network:removePushCallback(
"activity4YearBonFire.refreshTotalNum")g.act4YearMainManager:checkAct4YearRp(g.act4YearConst.ACT_4YEAR_BONFIRE
)removeNotification(g.noteConst.FIXED_TIME_REACH,a)removeNotification("activity4YearBonFire.receiveServerReward",a)end
function ctor(a)super.ctor(a)g.assetManager:loadRes("common/jierigouhuoTX_yanhua_1")g.assetManager:loadRes(
"common/jierigouhuoTX_yanhua_2")g.assetManager:loadRes("common/jierigouhuoTX_yanhua_3")g.assetManager:loadRes(
"common/jierigouhuoTX_yanhua_4")g.assetManager:loadRes("common/jierigouhuoTX_jigu")g.assetManager:loadRes(
"common/jierigouhuoTX_huode")g.assetManager:loadRes("common/zhounianqing_yanhuaTX_hong")g.assetManager:loadRes(
"common/zhounianqing_yanhuaTX_huang")g.assetManager:loadRes("common/zhounianqing_yanhuaTX_lan")g.assetManager:loadRes(
"common/zhounianqing_yanhuaTX_zi")g.assetManager:loadRes("common/jierigouhuoTX_fire")a.proxy=ActivityBonfireProxy:ins()if not a.proxy or not a.proxy.dbdata then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
proxy:checkDataAvialable(function(...)a:dataAvialable()a:regPushCallback()end)end function regPushCallback(a)local b=function
(b)g.mainData.activityBonfireData.score=b.score a.label_integral_num:setText(g.mainData.activityBonfireData.score)end g.
network:regPushCallback("activity4yearBonfire.updateScore",b)local c=function(b)g.mainData.activityBonfireData.total_num=b if
not a.label_progress_num then return end a.label_progress_num:setText(g.mainData.activityBonfireData.total_num)a.
scoreProgress:resetPercent(g.mainData.activityBonfireData.total_num)end g.network:regPushCallback(
"activity4YearBonFire.refreshTotalNum",c)regNotification("activity4YearBonFire.receiveServerReward",a._onReceiveServerReward,
a)regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)end function dataAvialable(a)a.curPosition=a.proxy:
getPosition()a.tempReward={}a:initlayout()a:creatUserHero()a:creatBonfireReward()a:creatScoreProgressUI()a:creatLessTime()a:
resetLabel()a:playArmature()a:_initPoints()a:panelReady()end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_4year_bonfire_main")a:addWidget(a.panel)a.label_progress_num=a.panel:getUIByName("Label_progress_num")a.
panel_top=a.panel:getUIByName("Panel_top")a.Panel_location=a.panel:getUIByName("Panel_location")a.Panel_bonfire=a.panel:
getUIByName("Panel_bonfire")a.label_time_num=a.panel:getUIByName("Label_time_num")a.label_integral_num=a.panel:getUIByName(
"Label_integral_num")a.label_reset_num=a.panel:getUIByName("Label_reset_num")a.label_playDrum_des=a.panel:getUIByName(
"Label_playDrum_des")a.label_playDrum_des:setText(string.format(lang("translate_2640"),a.proxy:getPlayDrumCost()))for b=0,20
do a["Panel_location"..b]=a.panel:getUIByName("Panel_location"..b)if b<8 then a["Panel_location"..b]:setZOrder(20)else a[
"Panel_location"..b]:setZOrder(b)end end a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound()
)a.panel_yanhua_down1=a.panel:getUIByName("Panel_yanhua_down1")a.panel_hero1=a.panel:getUIByName("Panel_hero1")a.panel_hero2=
a.panel:getUIByName("Panel_hero2")a.button_introduction=a.panel:getUIByName("Button_introduction")a.img_information_bg=a.
panel:getUIByName("Image_information_bg")local c=EffectSpineSprite:new("bonfire_01","bonfire_01")a.panel_hero1:addChild(c)c:
playAnimation("LIHUI",true)local d=EffectSpineSprite:new("bonfire_02","bonfire_02")a.panel_hero2:addChild(d)d:playAnimation(
"LIHUI",true)a.panel_hero1:setZOrder(18)a.Panel_bonfire:setZOrder(17)a.panel_hero2:setZOrder(16)UIEffectUtil:playArmature(
"jierigouhuoTX_fire",nil,ccp(0,0),1,a.Panel_bonfire,nil)end function _fixedTimeRefreshData(a)a:resetLabel()end function
_onReceiveServerReward(a)a.scoreProgress:upData()end function visibleUI(a,b)a.button_introduction:setVisible(b)a.
img_information_bg:setVisible(b)a.panel_top:setVisible(b)end _B(_M,"playArmature",2)function resetLabel(a)a.
label_integral_num:setText(g.mainData.activityBonfireData.score)a.label_progress_num:setText(g.mainData.activityBonfireData.
total_num)a.label_reset_num:setText(a.proxy:getResetNum())end function createTabEvent(a)local b={}b["Button_exit"]=function()
a:close()end b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,72)end b[
"Button_playDrum"]=function()if a.isRun then return end if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_4YEAR_BONFIRE)then g.alertSuspend:showAlert(lang("newYear_5"))return end if g.mainData.activityBonfireData.score-a.
proxy.dbdata["roll_expend_integral"]<0 then local b=a.proxy:getAccessData()g.moduleManager.open(g.panelNameConst.
activityBonfireAccessPanel,{data=b})return end if a.proxy:getResetNum()<=0 then g.alertSuspend:showAlert(lang(
"translate_2641"))return end a.proxy:random(function(b)a:resetLabel()a.isRewardChange=b.next_reward~=nil g.moduleManager.
open(g.panelNameConst.activityBonfireDrumPanel,{num=b.step,closeCb=function(b)a:resetLabel()a:heroRun(b)end})end)end return b
end function creatLessTime(a)a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_time_num,a.
_lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a.proxy:getActOverTime())end _B(_M,
"_lessTimerChangeFunc",1858,"_lessTimerComplete",523)function heroRun(a,b)local c=a.curPosition a.curPosition=a.curPosition+b
if a.curPosition>20 then a.curPosition=20 end a:heroMove(c+1)end function createTabSound(a)local b={}b["Button_exit"]=g.
soundConst.SOUND_UI_NORMAL_BACK b["Button_playDrum"]=559 b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b
end function creatBonfireReward(a)a.bonfireRewardItem={}a.bonfireReward=a.proxy:getBonfireReward()for b,c in ipairs(a.
bonfireReward)do a.bonfireRewardItem[b]=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_2,false,g.priceTypeConst
.TIPS_TYPE_CLICK,false,true)a.bonfireRewardItem[b]:setBgVisible(false)if b<=a.curPosition or a.proxy:getResetNum()==0 then a.
bonfireRewardItem[b]:setVisible(false)end a["Panel_location"..b]:addChild(a.bonfireRewardItem[b])a.bonfireRewardItem[b]:
setPosition(ccp(20,-15))UIEffectUtil:playFloat(a.bonfireRewardItem[b],ccp(0,15),ccp(0,-15),2)end end function
creatScoreProgressUI(a)a.scoreProgress=BonfireScoreProgressUI:new()a.scoreProgress:regProgressBar(a.panel:getUIByName(
"ProgressBar_worldNum"))a.scoreProgress:regBoxContainer(a.panel:getUIByName("Panel_box"))a.scoreProgress:initProgressUI()a.
scoreProgress:resetPercent(g.mainData.activityBonfireData.total_num)end function creatUserHero(a)a.userHero=
ActivityBonfireHero:new()a.Panel_location:addChild(a.userHero)local b,c=a["Panel_location"..a.curPosition]:getPosition()a.
userHero:setPosition(ccp(b+50,c))a.userHero:setDirection(-1)if a.curPosition>8 and a.curPosition<19 then a.userHero:
setDirection(1)end if a.curPosition<8 then a.userHero:setZOrder(21)else a.userHero:setZOrder(22-a.curPosition)end end
function heroMove(a,b)a.isRun=true if b<8 then a.userHero:setZOrder(21)else a.userHero:setZOrder(22-b)end if b==9 then a.
userHero:setDirection(1)end if b==19 then a.userHero:setDirection(-1)end if b==21 then a.proxy:addNum()a:resetLabel()g.
rewardManager:addRewardsByFixTb(a.tempReward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a.
tempReward,closeCb=function()a.tempReward={}a:panelMove()a:delayResetPanel()end})a.userHero.armature:playArmature(g.
fightConst.STAND_)return end local c,d=a["Panel_location"..b]:getPosition()if b<=a.curPosition then a.userHero:walkHeroToPos(
ccp(c+50,d),function()a.bonfireRewardItem[b]:setVisible(false)UIEffectUtil:playArmatureOnce("jierigouhuoTX_huode",nil,ccp(50,
0),1,a["Panel_location"..b])table.insert(a.tempReward,a.bonfireReward[b])a.isRun=false a:heroMove(b+1)end)a.userHero.armature
:playArmature(g.fightConst.MOVE_)else g.rewardManager:addRewardsByFixTb(a.tempReward,false)g.moduleManager.open(g.
panelNameConst.gainItemListInfoPanel,{items=a.tempReward,closeCb=function()a.tempReward={}print("一段结束")end})a.isRun=
false a.userHero.armature:playArmature(g.fightConst.STAND_)end end function delayResetPanel(a)a.curPosition=0 local b,c=a[
"Panel_location"..a.curPosition]:getPosition()UIEffectUtil:delayDoCallback(a,80,function()if a.isRewardChange then for d,e in
ipairs(a.bonfireRewardItem)do e:removeFromParentAndCleanup(true)end a:creatBonfireReward()else for f,g in ipairs(a.
bonfireRewardItem)do g:setVisible(true)end end a.userHero:setPosition(ccp(b+50,c))a.isRun=false end)end function panelMove(a)
UIEffectUtil:playArmature("jierigouhuoTX_yanhua_1",nil,ccp(0,0),1,a.panel_yanhua_down1,nil)UIEffectUtil:playArmature(
"jierigouhuoTX_yanhua_2",nil,ccp(0,0),1,a.panel_yanhua_down1,nil)UIEffectUtil:playArmature("jierigouhuoTX_yanhua_3",nil,ccp(0
,0),1,a.panel_yanhua_down1,nil)UIEffectUtil:playArmature("jierigouhuoTX_yanhua_4",nil,ccp(0,0),1,a.panel_yanhua_down1,nil)
AudioEngine.playEffectByID(558)a:visibleUI(false)UIEffectUtil:delayDoCallback(a,35,function()a.num=8 a.ifTo=true a:
_watchFirework()AudioEngine.playEffectByID(546)end)UIEffectUtil:playMoveTo(a,31,61,ccp(0,-720),function()end)UIEffectUtil:
playMoveTo(a,156,190,ccp(0,0),function()a:visibleUI(true)end)end function _initPoints(a)for b,c in ipairs(a.proxy.dbdata[
"point"])do POS_LIST[b]=ccp(c[1]-568,c[2]-320)end a._pointStatusTab={}for d=1,#POS_LIST do a._pointStatusTab[d]=true end a.
_pointAvailable=#POS_LIST end function _watchFirework(a)local b=nil local c=math.random(a._pointAvailable)for d=1,#POS_LIST
do if a._pointStatusTab[d]then c=c-1 if c==0 then b=d break end end end if not b then print("找点失败了")return end a.
_pointAvailable=a._pointAvailable-1 a._pointStatusTab[b]=false if a.num>0 then a:_watchFirework()end a:_watchFireworkAtPos(
POS_LIST[b],function()a._pointStatusTab[b]=true a._pointAvailable=a._pointAvailable+1 a.num=a.num-1 if a.ifTo then a.ifTo=
false a.num=8 else AudioEngine.stopEffectByID(546)end a:_watchFirework()end)end function _watchFireworkAtPos(a,b,c)local d=
math.random(4)local e=COLOR_NAME_LIST[d]local f=math.random(60)local g=math.random(2)*0.9 UIEffectUtil:playArmatureOnce(e,nil
,b,f,a.panel_hero1,nil,c,nil,g)end function getName(a)return g.panelNameConst.activityBonfirePanel end end)_R(
"game/modules/activityBonfire/ActivityBonfireProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function ctor(
a)super.ctor(a)a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_4YEAR_BONFIRE)a.dbdata=a.db and a.db:getRowById(1)or nil end function getPlayDrumCost(a)return a.dbdata and a.dbdata["roll_expend_integral"]or 0 end
_B(_M,"_moduleRequestMethodName",32)function parseData(a,b)g.mainData.activityBonfireData:parseData(b)a.server_reward={}for c
,d in pairs(g.mainData.activityBonfireData.va_server_reward)do a.server_reward[tostring(d)]=true end end function
getAccessData(a)return a.dbdata["integral_access"]end function getBonfireReward(a)return g.mainData.activityBonfireData.
va_reward end function getPosition(a)return g.mainData.activityBonfireData.position end function getResetNum(a)local b=g.
timeManager:getServerTime()-g.timeUtil:getToday0AmTimeStamp(a.db.startTime)local c=math.ceil(b/86400)return a.dbdata[
"everyday_reset_times"]*c-g.mainData.activityBonfireData.num end function random(a,b)local c=function(c,d)a:onRandom(c,d,b)
end g.network:sendMsg("activity4YearBonFire.random",c)end function onRandom(a,b,c,d)a:delScore()if b.next_reward then g.
mainData.activityBonfireData.va_reward=b.next_reward end d(b,c)end function delScore(a)g.mainData.activityBonfireData.score=g
.mainData.activityBonfireData.score-a.dbdata["roll_expend_integral"]end function addNum(a)g.mainData.activityBonfireData.num=
g.mainData.activityBonfireData.num+1 end function receiveServerReward(a,b,c)local d=function(d,e)table.insert(g.mainData.
activityBonfireData.va_server_reward,b)a.server_reward[tostring(b)]=true sendNotification(
"activity4YearBonFire.receiveServerReward")c(d,e)end g.network:sendMsg("activity4YearBonFire.receiveServerReward",d,{b})end
function getActOverTime(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_4YEAR_BONFIRE)then return 0 end local b=a.
db.endTime-g.timeManager:getServerTime()return b end function getServerRewardLevel(a)for b,c in ipairs(a.dbdata[
"world_reward_level_group"])do if g.mainData.userdata.level<=c[2]then return c[1]end end return nil end function
getServerRewardById(a,b)local c=a:getServerRewardLevel()return a.dbdata[string.format("level%d_world_reward%d",c,b)]end
function isBoxGotRewards(a,b)return a.server_reward[tostring(b)]end function checkIsFinishById(a,b)if g.mainData.
activityBonfireData.total_num>=a.dbdata["world_reward_condition"][b]then return true end return false end end)_R(
"game/modules/activityBonfire/ActivityBonfireWorldRewardPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ListItem=_RM"task.TaskBoxRewardListItem"ActivityBonfireProxy=_RM
"activityBonfire.ActivityBonfireProxy"_B(_M,"dispose",965)function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c a._info=c.info a.proxy=
ActivityBonfireProxy:ins()a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_4year_bonfire_worldReward")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewWithBaseCellAdapter:regUI(a.panel:getUIByName("ListView_show"),ListItem,95,27)a:_initItemContainer(a.panel:
getUIByName("Panel_mid"))a._scoreLbl=a.panel:getUIByName("Label_score")a._scoreLbl:setText(a._info.score)local b=a._info.
reward if#b>4 then a._listViewWithBaseCellAdapter:resetData(b)else a:_setItemContainerData(b)a._listViewWithBaseCellAdapter:
resetData({})end local c=a.panel:getUIByName("Button_gain")if a.proxy:isBoxGotRewards(a._info.id)then local d=ImageView:
create()d:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))d:setScale(0.75)c:
getParent():addChild(d)d:setPosition(ccp(c:getPositionX(),c:getPositionY()))c:setVisible(false)a._scoreLbl:setColor(ccc3(0,
255,0))else local e=g.mainData.activityBonfireData.total_num if e>=a._info.score then c:setTouchEnabled(true)g.util:shader(c,
0)a._scoreLbl:setColor(ccc3(0,255,0))else c:setTouchEnabled(false)g.util:shader(c,1)a._scoreLbl:setColor(ccc3(255,0,0))end
end end _B(_M,"_setItemContainerData",7518,"_initItemContainer",2289)function createTabEvent(a)local b={}b["Button_gain"]=
function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_4YEAR_BONFIRE)then g.alertSuspend:showAlert(lang(
"newYear_5"))return end local b=function()a:onReceiveServerReward()end a.proxy:receiveServerReward(a._info.id,b)end return b
end _B(_M,"createTabSound",1943)function onReceiveServerReward(a)g.rewardManager:addRewardsByFixTb(a._info["reward"],false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._info["reward"])if a._info.cb then a._info.cb()end a:close()end
function getName(a)return g.panelNameConst.activityBonfireWorldRewardPanel end end)_R(
"game/modules/activityBonfire/BonfireScoreProgressUI",function(...)module(...,seeall("lib.Class"),_PS)ActivityBonfireBoxItem=
_RM"activityBonfire.ActivityBonfireBoxItem"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"ActivityBonfireProxy=_RM
"activityBonfire.ActivityBonfireProxy"function dispose(a)for b,c in ipairs(a.boxArray)do c:dispose()end a.boxArray=nil end
function ctor(a)a._bar=nil a._barBg=nil a._boxContainer=nil a._data=nil a._items={}a._maxScore=nil a.proxy=
ActivityBonfireProxy:ins()end function regProgressBar(a,b,c)a._bar=ProgressBarWithUI:new(b,c)a._data=a.proxy.dbdata[
"world_reward_condition"]a._maxScore=a._data[#a._data]end _B(_M,"regBoxContainer",548)function initProgressUI(a)a:
creatBoxItem()end function creatBoxItem(a)a.boxArray={}for b,c in ipairs(a.proxy.dbdata["world_reward_condition"])do a.
boxArray[b]=ActivityBonfireBoxItem:new()a._boxContainer:addChild(a.boxArray[b])a.boxArray[b]:upData(b)a.boxArray[b]:setData({
id=b,score=c})a.boxArray[b]:setPosition(ccp(-400+150*b,-30))end end function resetPercent(a,b)local c=a:getIndexByScore(b)
local d if c>#a._data and a._maxScore then d=a._maxScore else d=a._data[c]end local e=#a._data if a._maxScore and a._maxScore
~=a._data[#a._data]then e=e+1 end local f=0 if c~=1 then f=a._data[c-1]end local g=d-f local h=b-f local i=(h/g+c-1)/e*100 if
i>100 then i=100 end a._bar:setPercent(i)end function upData(a)for b,c in ipairs(a.boxArray)do if c then c:upData(b)end end
end function getIndexByScore(a,b)b=tonumber(b)for c,d in ipairs(a.proxy.dbdata["world_reward_condition"])do if b<d then
return c,d end end return#a.proxy.dbdata["world_reward_condition"]+1,0 end end)
