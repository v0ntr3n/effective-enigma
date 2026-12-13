local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/rebel/EnRebelProxy",function(...)module(...,
seeall("lib.Class"),_PS)rebelProxy=_RM("rebel.RebelProxy"):ins()_B(_M,"ins",951)function onFindRebel(a,b,c)rebelProxy:onFindRebel(
b,c)end function sweepRebel(a,b,c,d)return rebelProxy:sweepRebel(b,c,d)end function checkRebelItem(a)return rebelProxy:checkRebelItem()
end end)_R("game/modules/rebel/RebelAllRebelRewardFindItem",function(...)module(...,_SM"rebel.RebelAllRebelRewardItem",
_PS)function getMainJson(a)return"UI_rebel_fetch_all_reward_item_find"end end)_R(
"game/modules/rebel/RebelAllRebelRewardItem",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a,b)super.ctor(
a,b)a.panel=g.baseJsonUI:new(a:getMainJson())a:addChild(a.panel)a.headPnl=a.panel:getUIByName("Panel_icon")a.nameLab=a.panel:getUIByName(
"Label_name")a.guildLab=a.panel:getUIByName("Label_guild")a.rewardPnl=a.panel:getUIByName("Panel_reward")a.rebelName=a.panel:getUIByName(
"Label_rebelName")a.rebelLevel=a.panel:getUIByName("Label_rebelLevel")end _B(_M,"getMainJson",13)function setData(a,b,c)
super.setData(a,b,c)local d=g.databaseManager.rebelReader:getRowById(b.tid)a.rebelName:setText(d.name)a.rebelName:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))a.rebelLevel:setText(string.format(lang("rebel_13"),b.level))
local e=g.databaseManager.heroReader:getRowById(b.utid).init_quality a.headImg=g.userHeadManager:failedGet(b.utid,60,60,
e,b.dress_id)a.headImg:setAnchorPoint(ccp(0,0))a.headPnl:addNode(a.headImg)a.nameLab:setText(b.uname)if b.guild_name
then a.guildLab:setText(string.format("【%s】",b.guild_name))else a.guildLab:setText("")end for f,h in ipairs(b.reward)do
icon=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,
g.soundConst.SOUND_CHAT_SEND_BTN)icon:setPosition(ccp(100*(f-1),0))a.rewardPnl:addChild(icon)end end function clearData(
a)if a.headImg then a.headImg:removeFromParentAndCleanup(true)a.headImg=nil end end _B(_M,"dispose",3078)end)_R(
"game/modules/rebel/RebelAllRebelRewardKillItem",function(...)module(...,_SM"rebel.RebelAllRebelRewardItem",_PS)function
getMainJson(a)return"UI_rebel_fetch_all_reward_item_kill"end end)_R("game/modules/rebel/RebelAllRebelRewardPanel",
function(...)module(...,_SU"BasePanel",_PS)RebelProxy=_RM"rebel.RebelProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RebelAllRebelRewardFindItem=_RM"rebel.RebelAllRebelRewardFindItem"
RebelAllRebelRewardKillItem=_RM"rebel.RebelAllRebelRewardKillItem"_B(_M,"ctor",3270)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_rebel_fetch_all_reward_panel")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true)end function initComp(a)local b
=a.panel:getUIByName("ListView_reward")b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)a.rewardLVA=
ListViewWithBaseCellAdapter:new()a.rewardLVA:regUI(b,ArenaDuelItem,200,10,1,730,0)a.rewardLVA:regCellCreater(a.createListViewItem,
a)a.rewardLVA:resetData(a.rebelProxy._tmpData.allRebelReward)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function createTabEvent(a)local b={}b["Button_allRebelReward"]=function()a.rebelProxy:fetchAllRebelReward()
end return b end function createTabSound(a)local b={}b["Button_allRebelReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function createListViewItem(a,b,c)local d if c.type=="find"then d=RebelAllRebelRewardFindItem type=1 else d
=RebelAllRebelRewardKillItem type=2 end local e=a.rewardLVA:getCellByCellTypeFromPool("AllRebelRewardType_"..type)if e~=
nil then return e end e=d:new()e:setCellType("AllRebelRewardType_"..type)return e end function getName(a)return g.panelNameConst.rebelAllRebelRewardPanel
end _B(_M,"clear",2254)end)_R("game/modules/rebel/RebelAppearPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)UIEffectUtil=require("ui.UIEffectUtil")RES_PATH="rebel/"REBEL_SHOW_DOWN_ARMA=
"bosschuxianTX_down"REBEL_SHOW_UP_ARMA="bosschuxianTX_up"WARNING_ARMA="panjunbossTX_weixian"FRAMERATE=UIEffectUtil.FrameRate
function onMotionEnd(self)end function setInitData(self,data)self.initData=data self.playIds={}self.rebelData=g.databaseManager.rebelReader:getRowById(
data.tid)end function createTabEvent(self)local tab={}tab["Button_wait"]=function()local backCb=self.initData and self.initData.backCb
self:close()if backCb then backCb()end end tab["Button_go"]=function()self:close()g.moduleManager.close(g.panelNameConst.copySweepPanel)
g.moduleManager.close(g.panelNameConst.copyInfo)g.moduleManager.open(g.sceneNameConst.rebelScene,nil,true)end return tab
end function _getWordResConst(self)return{path="rebel/",name="panjunbossTX_zi"}end function ctor(self,options,data)super.ctor(
self,options)if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end
self:setInitData(data)self:run()end function run(self)self:initPanel()self:initStartMotion()self:runStartMotion()end
function initPanel(self)self.panel=g.baseJsonUI:new("UI_current_appear_panel")self:addWidget(self.panel)self:initComp()
end function initComp(self)self.waitBtn=self.panel:getUIByName("Button_wait")self.goBtn=self.panel:getUIByName(
"Button_go")self.shadowImg=self.panel:getUIByName("Image_shadow")self.blackBg=self.panel:getUIByName("Image_blackBarBg")
self.waitBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)self.goBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)self:addArmature()
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())end function
addArmature(self)local heroData=g.databaseManager.heroReader:getInfoById(self.rebelData.htid)self.armature=g.spineSpriteManager:getLihuiSprite(
heroData.lh_id)self.armature:setScaleX(-1)self.armature:setPosition(ccp(0,0))self.shadowImg:addChild(self.armature,1)end
function createTabSound(self)local tab={}tab["Button_wait"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function getName(self)return g.panelNameConst.RebelAppearPanel end function clear(self)for k,v in ipairs(
self.playIds)do AudioEngine.stopEffect(v)end self.armature:dispose()self:removeRes()super.clear(self)end function
loadRes(self)g.assetManager:loadRes(string.format("%s%s",RES_PATH,REBEL_SHOW_DOWN_ARMA))g.assetManager:loadRes(string.format(
"%s%s",RES_PATH,REBEL_SHOW_UP_ARMA))g.assetManager:loadRes(string.format("%s%s",RES_PATH,WARNING_ARMA))local resConst=
self:_getWordResConst()g.assetManager:loadRes(string.format("%s%s",resConst.path,resConst.name))end function removeRes(
self)g.assetManager:removeRes(string.format("%s%s",RES_PATH,REBEL_SHOW_DOWN_ARMA))g.assetManager:removeRes(string.format(
"%s%s",RES_PATH,REBEL_SHOW_UP_ARMA))g.assetManager:removeRes(string.format("%s%s",RES_PATH,WARNING_ARMA))local resConst=
self:_getWordResConst()g.assetManager:removeRes(string.format("%s%s",resConst.path,resConst.name))end function
initStartMotion(self)self.waitBtn:setVisible(false)self.goBtn:setVisible(false)self.shadowImg:setVisible(false)self.blackBg:setVisible(
false)self:loadRes()end function runStartMotion(self)UIEffectUtil:playArmatureOnce(WARNING_ARMA,nil,ccp(568,320),1,self.panel)
UIEffectUtil:playArmatureOnce(REBEL_SHOW_UP_ARMA,nil,ccp(0,0),68,self.shadowImg,2)UIEffectUtil:playArmatureOnce(
REBEL_SHOW_DOWN_ARMA,nil,ccp(0,0),68,self.shadowImg,0)local callback=function()g.motionManager:shakeScreen(self,5)end
UIEffectUtil:delayDoCallback(self.panel,72,callback)AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_WARNING)local arr
=CCArray:create()local MotionFunc,t_motion t_motion=CCDelayTime:create(72/FRAMERATE)arr:addObject(t_motion)MotionFunc=
function()table.insert(self.playIds,AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_BOSS_SHOW))table.insert(self.playIds,
AudioEngine.playEffectByID(self.rebelData.sound_id))self.shadowImg:setVisible(true)end t_motion=CCCallFunc:create(
MotionFunc)arr:addObject(t_motion)t_motion=CCDelayTime:create(40/FRAMERATE)arr:addObject(t_motion)MotionFunc=function()
self.blackBg:setVisible(true)end t_motion=CCCallFunc:create(MotionFunc)arr:addObject(t_motion)t_motion=CCDelayTime:create(
4/FRAMERATE)arr:addObject(t_motion)MotionFunc=function()table.insert(self.playIds,AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_WORD_SHOW))
self.waitBtn:setVisible(true)self.goBtn:setVisible(true)self:addWordArma()end t_motion=CCCallFunc:create(MotionFunc)arr:addObject(
t_motion)t_motion=CCDelayTime:create(120/FRAMERATE)arr:addObject(t_motion)MotionFunc=function()self:onMotionEnd()end
t_motion=CCCallFunc:create(MotionFunc)arr:addObject(t_motion)self:runAction(CCSequence:create(arr))end function
addWordArma(self)local resConst=self:_getWordResConst()self.wordArma=CCArmature:create(resConst.name)local temp=self.wordArma:getAnimation()
temp:setMovementEventCallFunc(function(key,type)if tonumber(type)==1 then temp:play(string.format("%s_changtai",resConst.name))
end end)temp:play(string.format("%s_dongtai",resConst.name))self.panel:addNode(self.wordArma)self.wordArma:setPosition(
ccp(618,320))end function getName(self)return g.panelNameConst.rebelAppearPanel end end end,true)_R(
"game/modules/rebel/RebelCoinRewardItem",function(...)module(...,_SU"BaseListViewCell",_PS)RebelProxy=_RM
"rebel.RebelProxy"RebelData=g.mainData.rebelData POS_CONST={60,66}function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new(
"UI_rebel_reward_item")a:addChild(a.panel)a.bgImg=a.panel:getUIByName("Image_bg")a.nameLab=a.panel:getUIByName(
"Label_name")a.explainLab=a.panel:getUIByName("Label_explain")a.getBtn=a.panel:getUIByName("Button_get")a.gottenImg=a.panel:getUIByName(
"Image_gotten")a.getBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a.rebelProxy=RebelProxy:ins()end function setData(
a,b,c)super.setData(a,b,c)a.index=c local d=g.databaseManager.rebelRewardReader:getRowById(b[1])local e=RebelData:getDRewardLevel()
local f=d.reward[e]a.rewardIcon=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local h=g.priceIconFactory:getNameByTable(f)local i=g.priceIconFactory:getPriceQualityByTypeAndID(
f[1],f[2])a.rewardIcon:setAnchorPoint(ccp(0.5,0.5))a.rewardIcon:setPosition(ccp(POS_CONST[1],POS_CONST[2]))a.bgImg:addChild(
a.rewardIcon)a.nameLab:setText(h)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i)))if b[2]==1 then a.gottenImg:setVisible(
true)a.getBtn:setVisible(false)else a.gottenImg:setVisible(false)a.getBtn:setVisible(true)if RebelData:canGetDamageReward(
d.id)then g.util:shader(a.getBtn,0,true)a.getBtn:setTouchEnabled(true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())else g.util:shader(a.getBtn,1,true)a.getBtn:setTouchEnabled(false)end end a.explainLab:setText(string.format(
d.condition,g.util.dealNumToWanStr(d.condition_number[e])))end function createTabEvent(a)local b={}b["Button_get"]=
function()a.rebelProxy:getDamageReward(a.data[1],a.index)end return b end _B(_M,"createTabSound",1945,"clearData",3323)
function dispose(a)if a.rewardIcon~=nil then a.rewardIcon:removeFromParentAndCleanup(true)a.rewardIcon=nil end super.dispose(
a)end end)_R("game/modules/rebel/RebelCoinRewardPanel",function(...)module(...,_SU"BasePanel",_PS)RebelProxy=_RM
"rebel.RebelProxy"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"RebelCoinRewardItem=_RM"rebel.RebelCoinRewardItem"RebelData=g.mainData.rebelData _B(_M,
"ctor",3270)function initPanel(a)a.panel=g.baseJsonUI:new"UI_rebel_reward_panel"a:addWidget(a.panel)regNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD,
a.onGetDamageReward,a)regNotification(g.noteConst.REBEL_REFRESH_REWARD_PANEL,a.onRefreshRewardPanel,a)a:initComp()a:setOutSideClose(
true)end function initComp(a)a.rewardProcess=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_reward")a.damageLab=a.panel:getUIByName
"Label_damage"a.rewardProLab=a.panel:getUIByName"Label_progress"a.allDamageRewardBtn=a.panel:getUIByName
"Button_allDamageReward"local b=a.panel:getUIByName"Label_lDamage"local c=b:getSize()local d=b:getPositionX()a.damageLab:setPositionX(
d+c.width/2+10)local e=a.panel:getUIByName"ListView_reward"e:setDirection(SCROLLVIEW_DIR_VERTICAL)e:setTouchEnabled(true)
e:setBounceEnabled(true)a.rewardLVA=ListViewWithBaseCellAdapter:new()a.rewardLVA:regUI(e,RebelCoinRewardItem,134,10,1,
760,0)a:onRefreshRewardPanel()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b.Button_allDamageReward=function()a.rebelProxy:fetchAllDamageReward()end return b
end function createTabSound(a)local b={}b.Button_allDamageReward=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function onRefreshRewardPanel(a)a:onGetDamageReward()a.damageLab:setText(g.util.dealNumToWanStr(RebelData.damage))end
function onGetDamageReward(a,b)local c=RebelData.damageRewardData local d=#c local e=0 for f=1,d do if c[f][2]==1 then e
=e+1 end end a.rewardProcess:setPercent(e/d*100)a.rewardProLab:setText(string.format("%d/%d",e,d))a.rewardLVA:resetData(
RebelData.damageRewardData)a.rebelProxy._tmpData.enableOrders=RebelData:getEnableDamageRewardOrders()if false then a.allDamageRewardBtn:setVisible(
false)else a.allDamageRewardBtn:setVisible(true)if#a.rebelProxy._tmpData.enableOrders>0 then g.util:shader(a.allDamageRewardBtn,
0,true)a.allDamageRewardBtn:setTouchEnabled(true)else g.util:shader(a.allDamageRewardBtn,1,true)a.allDamageRewardBtn:setTouchEnabled(
false)end end end function getName(a)return g.panelNameConst.rebelCoinRewardPanel end function clear(a)
removeNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD,a)removeNotification(g.noteConst.REBEL_REFRESH_REWARD_PANEL,a)if
a.rewardLVA then a.rewardLVA:dispose()end super.clear(a)end end)_R("game/modules/rebel/RebelFetchRewardPanel",function(
...)module(...,_SU"BasePanel",_PS)RebelProxy=_RM"rebel.RebelProxy"MODE_REWARD=1 MODE_THANK=2 function ctor(a,b,c)super.ctor(
a,b)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.order=c a.rebelProxy=
RebelProxy:ins()a.initData=a.rebelProxy._mainData.rebel[c]a:initPanel()a:setOutSideClose(true)end function initPanel(a)a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_rebel_fetch_reward_panel")a:addWidget(a.panel)regNotification(g.noteConst.REBEL_GET_FIND_REWARD,
onGetFindReward,a)regNotification(g.noteConst.REBEL_GET_KILL_REWARD,onGetKillReward,a)regNotification(g.noteConst.REBEL_THANK_FRIEND,
onThankFriend,a)regNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN,refreshBothRewardBtn,a)a:initComp()end
function initComp(a)local b=a.initData local c=g.databaseManager.rebelReader:getRowById(b.tid)a.finderHeadPnl=a.panel:getUIByName(
"Panel_icon_finder")a.finderName=a.panel:getUIByName("Label_finderName")a.finderGuild=a.panel:getUIByName(
"Label_finderGuild")a.finderRewardPnl=a.panel:getUIByName("Panel_finderReward")a.finderRewardBtn=a.panel:getUIByName(
"Button_getFinderReward")a.killerHeadPnl=a.panel:getUIByName("Panel_icon_killer")a.killerName=a.panel:getUIByName(
"Label_killerName")a.killerGuild=a.panel:getUIByName("Label_killerGuild")a.killerRewardPnl=a.panel:getUIByName(
"Panel_killerReward")a.killerRewardBtn=a.panel:getUIByName("Button_getKillerReward")a.thankFriendBtn=a.panel:getUIByName(
"Button_thankFriend")a.bothRewardBtn=a.panel:getUIByName("Button_fetchBothReward")local d=g.databaseManager.heroReader:getRowById(
b.finder_utid).init_quality a.finderHead=g.userHeadManager:failedGet(b.finder_utid,60,60,d,b.finder_dress_id)a.finderHead:setAnchorPoint(
ccp(0,0))a.finderHeadPnl:addNode(a.finderHead)a.finderName:setText(b.finder_uname)if b.finder_guild_name then a.finderGuild:setText(
string.format("【%s】",b.finder_guild_name))else a.finderGuild:setText("")end local e=g.databaseManager.heroReader:getRowById(
b.killer_utid).init_quality a.killerHead=g.userHeadManager:failedGet(b.killer_utid,60,60,e,b.killer_dress_id)a.killerHead:setAnchorPoint(
ccp(0,0))a.killerHeadPnl:addNode(a.killerHead)a.killerName:setText(b.killer_uname)if b.killer_guild_name then a.killerGuild:setText(
string.format("【%s】",b.killer_guild_name))else a.killerGuild:setText("")end if a.initData.killer_uid==g.mainData.userdata.uid
and a.initData.kill_reward_time==0 then a.mode=MODE_REWARD a:onGetKillReward()else if b.can_thank==1 then a.mode=
MODE_THANK a:onThankFriend()else a.mode=MODE_REWARD a:onGetKillReward()end end if a.mode==MODE_REWARD then a.bThank=
false a.killerRewardBtn:setVisible(true)a.thankFriendBtn:setVisible(false)else a.bFetchKill=false a.killerRewardBtn:setVisible(
false)a.thankFriendBtn:setVisible(true)end a:onGetFindReward()a:refreshBothRewardBtn()local f local h={}for i,j in
ipairs(c.find_reward)do table.insert(h,j)end for k,l in ipairs(b.find_drop)do table.insert(h,l)end for m,n in ipairs(h)
do f=g.priceIconFactory:createIconByTable(n,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,
g.soundConst.SOUND_CHAT_SEND_BTN)f:setPosition(ccp(100*(m-1),0))a.finderRewardPnl:addChild(f)end for o,p in ipairs(c.kill_reward)
do f=g.priceIconFactory:createIconByTable(p,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,
g.soundConst.SOUND_CHAT_SEND_BTN)f:setPosition(ccp(100*(o-1),0))a.killerRewardPnl:addChild(f)end a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b=a.initData local c=a.order local
d={}d["Button_getFinderReward"]=function()a.rebelProxy:getFindReward(b.id,c)end d["Button_getKillerReward"]=function()a.rebelProxy:getKillReward(
b.id,c)end d["Button_thankFriend"]=function()a.rebelProxy:thankFriend(b.id,c)end d["Button_fetchBothReward"]=function()
local d={bFetchFind=a.bFetchFind,bFetchKill=a.bFetchKill,bThank=a.bThank,}a.rebelProxy:sendFetchBothReward(b.id,c,d)end
return d end function createTabSound(a)local b={}b["Button_getFinderReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_getKillerReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_thankFriend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fetchBothReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function onGetFindReward(a)if a.initData.finder_uid
==g.mainData.userdata.uid and a.initData.find_reward_time==0 then a.bFetchFind=true a.finderRewardBtn:setTouchEnabled(
true)g.util:shader(a.finderRewardBtn,0,true)else a.bFetchFind=false a.finderRewardBtn:setTouchEnabled(false)g.util:shader(
a.finderRewardBtn,1,true)end end function onGetKillReward(a)if a.initData.killer_uid==g.mainData.userdata.uid and a.initData.kill_reward_time
==0 then a.bFetchKill=true a.killerRewardBtn:setTouchEnabled(true)g.util:shader(a.killerRewardBtn,0,true)else a.bFetchKill
=false a.killerRewardBtn:setTouchEnabled(false)g.util:shader(a.killerRewardBtn,1,true)end end function onThankFriend(a)
if a.initData.thank_time==0 then a.bThank=true a.thankFriendBtn:setTouchEnabled(true)g.util:shader(a.thankFriendBtn,0,
true)else a.bThank=false a.thankFriendBtn:setTouchEnabled(false)g.util:shader(a.thankFriendBtn,1,true)end end function
refreshBothRewardBtn(a)if a.bFetchFind or a.bFetchKill or a.bThank then a.bothRewardBtn:setTouchEnabled(true)g.util:shader(
a.bothRewardBtn,0,true)else a.bothRewardBtn:setTouchEnabled(false)g.util:shader(a.bothRewardBtn,1,true)end end function
clear(a)if a.finderHead then a.finderHead:removeFromParentAndCleanup(true)a.finderHead=nil end if a.killerHead then a.killerHead:removeFromParentAndCleanup(
true)a.killerHead=nil end removeNotification(g.noteConst.REBEL_GET_FIND_REWARD,a)removeNotification(g.noteConst.REBEL_GET_KILL_REWARD,
a)removeNotification(g.noteConst.REBEL_THANK_FRIEND,a)removeNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN,a)
super.clear(a)end function getName(a)return g.panelNameConst.rebelFetchRewardPanel end end)_R(
"game/modules/rebel/RebelPropPanel",function(...)module(...,_SU"BasePanel",_PS)LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"RebelProxy=_RM"rebel.RebelProxy"RebelData=g.mainData.rebelData
function ctor(a,b,c)super.ctor(a,b)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end
return end a.order=c a.rebelProxy=RebelProxy:ins()a:initPanel()a:setOutSideClose(true)end function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_rebel_prop_panel")a:addWidget(a.panel)regNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a.onRebelInfoUpdate,a)
regNotification(g.noteConst.REBEL_ATTACK_NUM_CHG,onAttackNumChg,a)regNotification(g.noteConst.REBEL_SPECIAL_TIME_COST_CHG,
onSpecialTimeCostChg,a)a:initComp()end function initComp(a)local b=a.rebelProxy._mainData.rebel[a.order]local c=g.databaseManager.rebelReader:getRowById(
b.tid)a.titleLab=a.panel:getUIByName("Label_title")a.platformImg=a.panel:getUIByName("Image_platform")a.rebelPicture=a.panel:getUIByName(
"Image_rebelPicture")a.levelLab=a.panel:getUIByName("Label_level")a.attackNumLab=a.panel:getUIByName("Label_attackNum")a.specialTime1Lab
=a.panel:getUIByName("Label_specialTime1")a.specialTime2Lab=a.panel:getUIByName("Label_specialTime2")a.specialTime3Lab=a.panel:getUIByName(
"Label_specialTime3")a.evolveLevelLab=a.panel:getUIByName("Label_evolveLevel")a.multiDamageLab=a.panel:getUIByName(
"Label_multiDamage")a.damage2p5TagImg=a.panel:getUIByName("Image_damage2p5Tag")a.damage2p5Lab=a.panel:getUIByName(
"Label_damage2p5")a.addBtn=a.panel:getUIByName("Button_add")a.fleeLab=a.panel:getUIByName("Label_fleeTime")a.hpProgress=
ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_hp"))a.hpProLabel=a.panel:getUIByName("Label_progress")a.fightBtn1
=a.panel:getUIByName("Button_fight1")a.fightCost1=a.panel:getUIByName("Label_cost1")a.fightBtn2=a.panel:getUIByName(
"Button_fight2")a.fightCost2=a.panel:getUIByName("Label_cost2")g.util.addLabelStrokeHex(a.hpProLabel,"000000",1)g.util.addLabelStrokeHex(
a.damage2p5Lab,"940b00",1)a.fightBtn1:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a.fightBtn2:enableTitleStroke(ccc3(
0x82,0x24,0x0f),2,true)a.playId=AudioEngine.playEffectByID(c.sound_id)local d=CCScaleBy:create(1,1.06,1.06)local e=d:reverse()
a.damage2p5TagImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(d,e)))local f,h=a.rebelProxy:getEvolveLevelBuff()
a.evolveLevelLab:setText(string.format("%d",f))a.multiDamageLab:setText(string.format("%.1f",h))a.titleLab:setText(c.name)
a.titleLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))a:addRebelPicture(c.picture_id)a.fleeTimerLab
=LessTimeLabelAdapter:new()a.fleeTimerLab:regInfo(a.fleeLab)a.levelLab:setText(b.level)a:onAttackNumChg()a:onRebelInfoUpdate()
a:onSpecialTimeCostChg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b=a.rebelProxy._mainData.rebel[a.order]local c={}c["Button_add"]=function()a.rebelProxy:openUseNumItemPanel()
end c["Button_fight1"]=function()a.rebelProxy:attack(b.id,1,a.order)end c["Button_fight2"]=function()a.rebelProxy:attack(
b.id,2,a.order)end return c end function createTabSound(a)local b={}b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_fight1"]=g.soundConst.SOUND_TX_UI_FUBEN b["Button_fight2"]=g.soundConst.SOUND_TX_UI_FUBEN return b end function
onRebelInfoUpdate(a)local b=a.rebelProxy._mainData.rebel[a.order]local c=b.hp local d=b.maxHp if b.killer_uid~=0 then a.fleeTimerLab:setLessTime(
0)else a.fleeTimerLab:setLessTime(a.rebelProxy:getRebelRestTime(b.tid,b.begin_time))end a.hpProgress:setPercent(c/d*100)
a.hpProLabel:setText(string.format("%s/%s",g.util.dealNumToWanStr(c),g.util.dealNumToWanStr(d)))end function
onAttackNumChg(a)a.attackNumLab:setText(string.format("%d/%d",RebelData.atk_count,RebelData.maxNum))a:refreshCostColor()
end function onSpecialTimeCostChg(a)local b=a.rebelProxy._mainData.specialTimeIndex if b%2==0 then a.fightCost2:setText(
string.format("X%d",1))local c=b/2 for d=1,3 do if d==c then a["specialTime"..d.."Lab"]:setScale(1.2)a["specialTime"..d
.."Lab"]:setColor(ccc3(0xff,0xc8,0x5c))else a["specialTime"..d.."Lab"]:setScale(1)a["specialTime"..d.."Lab"]:setColor(
ccc3(0xbf,0xa2,0x75))end end else a.fightCost2:setText(string.format("X%d",2))for e=1,3 do a["specialTime"..e.."Lab"]:setScale(
1)a["specialTime"..e.."Lab"]:setColor(ccc3(0xbf,0xa2,0x75))end end a:refreshCostColor()end function clear(a)AudioEngine.stopEffect(
a.playId)removeNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a)removeNotification(g.noteConst.REBEL_ATTACK_NUM_CHG,a)
removeNotification(g.noteConst.REBEL_SPECIAL_TIME_COST_CHG,a)if a.fleeTimerLab then a.fleeTimerLab:dispose()a.fleeTimerLab
=nil end super.clear(a)end function getName(a)return g.panelNameConst.rebelPropPanel end function addRebelPicture(a,b)
local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(b)a.rebelPicture:loadTexture(c.url)size=a.rebelPicture:getSize()
a.rebelPicture:setScaleX(c.scaleX)a.rebelPicture:setScaleY(c.scaleY)a.rebelPicture:setPosition(ccp(c.x,c.y))if c.flip==2
then a.rebelPicture:setFlipX(true)else a.rebelPicture:setFlipX(false)end if(c.anchorOffset)then local d=ccp(c.anchorOffset[
1]/size.width,c.anchorOffset[2]/size.height)a.rebelPicture:setAnchorPoint(d)end end function refreshCostColor(a)local b=
RebelData.atk_count if a.rebelProxy._mainData.specialTimeIndex%2==0 then if b<1 then a.fightCost1:setColor(ccc3(0xF1,
0x2f,0x0E))a.fightCost2:setColor(ccc3(0xF1,0x2f,0x0E))else a.fightCost1:setColor(ccc3(0xFF,0xFF,0xFF))a.fightCost2:setColor(
ccc3(0xFF,0xFF,0xFF))end else if b<2 then a.fightCost2:setColor(ccc3(0xF1,0x2f,0x0E))else a.fightCost2:setColor(ccc3(
0xFF,0xFF,0xFF))end if b<1 then a.fightCost1:setColor(ccc3(0xF1,0x2f,0x0E))else a.fightCost1:setColor(ccc3(0xFF,0xFF,
0xFF))end end end end)_R("game/modules/rebel/RebelProxy",function()return function(...)module(...,seeall(
"core.BaseProxy"),package.seeall)FightProxy=require("game.battle.fight.FightProxy"):ins()TemplateItem=require(
"game.struct.item.TemplateItem")CopyAccountDto=require("game.struct.copy.CopyAccountDto")RebelData=g.mainData.rebelData
CONFIG=RebelData.CONFIG function ins(self)_ins=_ins or self:new()return _ins end function ctor(self)super.ctor(self)self._tmpData
={}self.bFirstInit=true self.canSweep=false self.first_share=false self.first_attack_other=false end function
essentialData(self)return{g.mainData.userdata,g.mainData.rebelData,g.mainData.bagData,g.mainData.shopAwakeData,g.mainData.heroFormationData}
end function _isModuleRequestRepeat(self)return true end function _moduleRequestMethodName(self)return g.netConst.CS_REBEL_ENTER_REBEL
end function parseData(self,ret)self._mainData=ret local rebelData={}if self._mainData and self._mainData.rebel then for
k,v in pairs(self._mainData.rebel)do table.insert(rebelData,v)v.hp=tonumber(v.hp)v.maxHp=tonumber(v.maxHp)end end local
extendInfo=(self._mainData and self._mainData.extendInfo)or{}for k,v in ipairs(rebelData)do v.finder_uid=v.uid local
finderInfo=extendInfo[tostring(v.uid)]if finderInfo then v.finder_uname=finderInfo.uname v.finder_utid=finderInfo.utid v.finder_dress_id
=finderInfo.dress_id v.finder_guild_name=finderInfo.guild_name end v.killer_uid=v.killer if v.killer and v.killer~=0
then local killerInfo=extendInfo[tostring(v.killer)]if killerInfo then v.killer_uname=killerInfo.uname v.killer_utid=
killerInfo.utid v.killer_dress_id=killerInfo.dress_id v.killer_guild_name=killerInfo.guild_name end end local va_reward=
v.va_reward v.find_drop=g.util:parseDropsToTable(va_reward.find_drop)v.kill_drop=g.util:parseDropsToTable(va_reward.kill_drop)
v.va_reward=nil v.isReward=self:checkOneFKReward(v)end local rebelSortFunc=function(a,b)if a.isReward==true and b.isReward
==false then return true elseif a.isReward==false and b.isReward==true then return false else if a.id>b.id then return
true else return false end end end table.sort(rebelData,rebelSortFunc)self._mainData.rebel=rebelData local len=#self._mainData.rebel
table.insert(self._mainData.rebel,1,{})if len<3 then local add=3-len for i=1,add do self._mainData.rebel[5-i]={}end end
self:initSpecialCostTimeTimer()RebelData:setRebelNotice(false)self.isEntered=true if self.bFirstInit then RebelData._redPoint.FKReward:setLeafCheckCallback(
function()return self:checkAllFKReward()end)self.bFirstInit=false end end function openUseNumItemPanel(self)local item=
CONFIG.atkNumItem if g.mainData.bagData:getNumByTempId(item)>0 then local callback=function(currentNum)self:buyAtkNum(
currentNum)end g.moduleManager.open(g.panelNameConst.baseItemBatchUsePanel,{data=item,cb=callback,initNum=1})else local
bAutoUse,rebelAutoUse rebelAutoUse=g.localDataManager:getNumber(g.localDataConst.rebelAutoUse)if rebelAutoUse then if
rebelAutoUse==1 then bAutoUse=true else bAutoUse=false end else bAutoUse=false end local onBoughtCB=function(num,bUse)if
bUse then g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,1)self:buyAtkNum(num)else g.localDataManager:setNumber(
g.localDataConst.rebelAutoUse,0)end end g.moduleManager.open(g.panelNameConst.buyItemBatchUsePanel,{id=item,callback=
onBoughtCB,isFlag=bAutoUse})end end function sweepRebel(self,cb,is_spend_item,is_auto_share)local type=2 if not self.canSweep
then return 0 end local configData=g.databaseManager.rebelConfigReader:getRowById(1)local isNumEnough=true local data=
RebelData.self_rebel local rebelId=data.id local tData=g.databaseManager.rebelReader:getRowById(data.tid)local
cost_times=0 if self:getSpecialTimeTableIndex()%2==0 then if RebelData.atk_count<1 then isNumEnough=false end cost_times
=1 else if RebelData.atk_count<2 then isNumEnough=false end cost_times=2 end local now=g.timeManager:getServerTime()if g.mainData.bagData:bagIsFullByBagTb(
configData.use_bag_ids)then g.alertSuspend:showAlert(lang("rebel_1"))return-1 elseif(now-data.begin_time)>tData.time
then data.isFlee=true g.alertSuspend:showAlert(lang("rebel_2"))return-1 elseif not isNumEnough then if is_spend_item
then local item=CONFIG.atkNumItem local bag_num=g.mainData.bagData:getNumByTempId(item)if bag_num<cost_times then g.alertSuspend:showAlert(
lang("translate_1503"))return-1 else local need_num=cost_times-RebelData.atk_count local is_send=self:sweepSpendItem(
need_num,function()if is_auto_share and(not self:checkCanShare())then is_auto_share=false end g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,
function(ret,args)self:onQuickAttack(ret,type,cb)end,{rebelId,type,is_auto_share})end)return is_send end else g.alertSuspend:showAlert(
lang("translate_1202"))return-1 end else g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,function(ret,args)self:onQuickAttack(
ret,type,cb)end,{rebelId,type,is_auto_share})return 1 end end function sweepSpendItem(self,num,cb)if not num or num<=0
then return-1 end g.network:sendMsg(g.netConst.CS_REBEL_BUY_ATK_NUM,function(ret,args)RebelData:setAtkCount(RebelData.atk_count
+num)RebelData.use_count=RebelData.use_count+num RebelData:onShopRedPointChg()g.tipsManager:showTextTips(string.format(
lang("translate_1504"),num))if cb then cb()end end,{num})return 1 end function checkRebelItem(self)local isNumEnough=
true if self:getSpecialTimeTableIndex()%2==0 then if RebelData.atk_count<1 then isNumEnough=false end else if RebelData.atk_count
<2 then isNumEnough=false end end if isNumEnough then return true end local item=CONFIG.atkNumItem if g.mainData.bagData:getNumByTempId(
item)>0 then return true end local bAutoUse,rebelAutoUse rebelAutoUse=g.localDataManager:getNumber(g.localDataConst.rebelAutoUse)
if rebelAutoUse then if rebelAutoUse==1 then bAutoUse=true else bAutoUse=false end else bAutoUse=false end local
onBoughtCB=function(num,bUse)if bUse then g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,1)self:buyAtkNum(
num)else g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,0)end end g.moduleManager.open(g.panelNameConst.buyItemBatchUsePanel,{
id=item,callback=onBoughtCB,isFlag=bAutoUse})end function onQuickAttack(self,ret,type,cb)local myRebelData=RebelData.self_rebel
local tData=g.databaseManager.rebelReader:getRowById(myRebelData.tid)local retRebelData=ret.rebel myRebelData.killer_uid
=retRebelData.killer myRebelData.hp=tonumber(retRebelData.hp)myRebelData.atk_count=retRebelData.atk_count myRebelData.die_time
=retRebelData.die_time local t_drop={}if myRebelData.killer_uid~=0 then self.canSweep=false myRebelData.killer_uname=g.mainData.userdata.uname
myRebelData.killer_utid=g.mainData.userdata.utid myRebelData.killer_dress_id=g.mainData.userdata.dress_id myRebelData.killer_guild_name
=g.mainData.legionData:getGuildName()g.rewardManager:addRewardsByFixTb(myRebelData.kill_drop,false)t_drop=myRebelData.kill_drop
end if ret.festivalDrop then t_drop=g.util:mergeTable(t_drop,g.util:parseDropsToTable(ret.festivalDrop))end if ret.eggDrop
then t_drop=g.util:mergeTable(t_drop,g.util:parseDropsToTable(ret.eggDrop))end if ret.cakeDrop then t_drop=g.util:mergeTable(
t_drop,g.util:parseDropsToTable(ret.cakeDrop))end RebelData:setAtkCount(RebelData.atk_count-ret.cost_count)local coinMDF
=1 if type==2 then coinMDF=tData.reward_full end local rebelCoinReward=coinMDF*(tData.reward_base[1][3]+tData.reward_growUp[
1][3]*myRebelData.level)g.mainData.userdata.rebel_coin=g.mainData.userdata.rebel_coin+rebelCoinReward if ret.damage>
RebelData.max_damage then RebelData.max_damage=ret.damage end RebelData.damage=RebelData.damage+ret.damage RebelData._redPoint.damageReward:clearState()
local sweepReward=clone(tData.reward_base,true)sweepReward[1][3]=rebelCoinReward local allReward=g.util:mergeTable(
sweepReward,t_drop)cb({rewards=allReward})end function attack(self,rebelId,attackType,order)local configData=g.databaseManager.rebelConfigReader:getRowById(
1)local isNumEnough=true local data=self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(data.tid)
if self._mainData.specialTimeIndex%2==0 then if RebelData.atk_count<1 then isNumEnough=false end else if attackType==1
and RebelData.atk_count<1 then isNumEnough=false elseif attackType==2 and RebelData.atk_count<2 then isNumEnough=false
end end local now=g.timeManager:getServerTime()if not isNumEnough then self:openUseNumItemPanel()elseif g.mainData.bagData:bagIsFullByBagTb(
configData.use_bag_ids)then g.alertSuspend:showAlert(lang("rebel_1"))elseif(now-data.begin_time)>tData.time then data.isFlee
=true g.alertSuspend:showAlert(lang("rebel_2"))else local eLevelSum,eLevelBuff=self:getEvolveLevelBuff()local
sAttackBuff if attackType==1 then sAttackBuff=1 else sAttackBuff=2.5 end g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,
function(ret,args)self:onAttack(ret,attackType,order,{eLevelSum=eLevelSum,eLevelBuff=eLevelBuff,sAttackBuff=sAttackBuff})
end,{rebelId,attackType})end end function getDamageReward(self,damageRewardId,order)tData=g.databaseManager.rebelRewardReader:getRowById(
damageRewardId)local rLevel=RebelData:getDRewardLevel()if g.util:checkBagsFullByRewards({tData.reward[rLevel]})then
return end if not RebelData:canGetDamageReward(damageRewardId)then g.alertSuspend:showAlert(lang("rebel_3"))else g.network:sendMsg(
g.netConst.CS_REBEL_GET_DAMAGE_REWARD,function(ret,args)self:onGetDamageReward(ret,damageRewardId,order)end,{
damageRewardId})end end function getFindReward(self,rebelId,order)local data=self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(
data.tid)local t_reward=g.util:mergeTable(data.find_drop,tData.find_reward)if g.util:checkBagsFullByRewards(t_reward)
then return end g.network:sendMsg(g.netConst.CS_REBEL_GET_FIND_REWARD,function(ret,args)self:onGetFindReward(ret,order)
end,{rebelId})end function getKillReward(self,rebelId,order)local data=self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(
data.tid)if g.util:checkBagsFullByRewards(tData.kill_reward)then return end g.network:sendMsg(g.netConst.CS_REBEL_GET_KILL_REWARD,
function(ret,args)self:onGetKillReward(ret,order)end,{rebelId})end function thankFriend(self,rebelId,order)local data=
self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(data.tid)if g.util:checkBagsFullByRewards(
tData.thanks_reward)then return end g.network:sendMsg(g.netConst.CS_REBEL_THANK_FRIEND,function(ret,args)self:onThankFriend(
ret,order)end,{rebelId})end function sendFetchBothReward(self,rebelId,order,funcs)local data=self._mainData.rebel[order]
local tData=g.databaseManager.rebelReader:getRowById(data.tid)local t_reward=g.util:mergeTable(g.util:mergeTable(g.util:mergeTable(
data.find_drop,tData.find_reward),tData.kill_reward),tData.thanks_reward)if g.util:checkBagsFullByRewards(t_reward)then
return end g.network:sendMsg(g.netConst.CS_REBEL_FETCH_BOTH_REWARD,function(ret,args)self:onFetchBothReward(ret,order,
funcs)end,{rebelId})end function share(self,rebelId,order)g.network:sendMsg(g.netConst.CS_REBEL_SHARE,function(ret,args)
self:onShare(ret,order)end,{rebelId})end function buyAtkNum(self,num)if not num then Logger.showFatal(
"rebel.buyAtkNum num is nil")end g.network:sendMsg(g.netConst.CS_REBEL_BUY_ATK_NUM,function(ret,args)self:onBuyAtkNum(
ret,num)end,{num})end function fetchAllDamageReward(self)local rLevel=RebelData:getDRewardLevel()local allReward={}local
id for k,order in ipairs(self._tmpData.enableOrders)do id=RebelData.damageRewardData[order][1]tData=g.databaseManager.rebelRewardReader:getRowById(
id)table.insert(allReward,tData.reward[rLevel])end allReward=g.util:mergeRewards(allReward)if g.util:checkBagsFullByRewards(
allReward)then g.alertSuspend:showAlert(lang("rebel_1"))return end g.network:sendMsg(g.netConst.CS_REBEL_GET_ALL_DAMAGE_REWARD,
function(ret,args)self:onFetchAllDamageReward(ret,allReward)end,{})end function onFetchAllDamageReward(self,ret,
allReward)local rLevel=RebelData:getDRewardLevel()for k,order in ipairs(self._tmpData.enableOrders)do RebelData.damageRewardData[
order][2]=1 end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,allReward)g.rewardManager:addRewardsByFixTb(
allReward,false)RebelData:rewardDataSort()RebelData._redPoint.damageReward:clearState()sendNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD)
sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)end function fetchAllRebelReward(self)local list=self._tmpData and self._tmpData.allRebelReward if type(list)~="table"or#list==0 then return end local allReward={}for k,v in
ipairs(list)do allReward=g.util:mergeTable(allReward,v.reward)end allReward=g.util:mergeRewards(
allReward)if g.util:checkBagsFullByRewards(allReward)then g.alertSuspend:showAlert(lang("rebel_1"))return end local
involveRebelIndex=(self._tmpData and self._tmpData.involveRebelIndex)or{}local involveIds={}for i=1,#involveRebelIndex do local rb=self._mainData.rebel[involveRebelIndex[i]]if rb and rb.id then table.insert(
involveIds,rb.id)end end g.network:sendMsg(g.netConst.CS_REBEL_GET_ALL_REBEL_REWARD,
function(ret,args)self:onFetchAllRebelReward(ret,allReward)end,{involveIds})end function onFetchAllRebelReward(self,ret,
allReward)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,allReward)g.rewardManager:addRewardsByFixTb(
allReward,false)local involveRebelIndex=self._tmpData.involveRebelIndex for i=#involveRebelIndex,1,-1 do table.remove(
self._mainData.rebel,involveRebelIndex[i])end if#self._mainData.rebel<4 then for i=1,4-#self._mainData.rebel do table.insert(
self._mainData.rebel,{})end end sendNotification(g.noteConst.REBEL_ADD_REBEL)g.moduleManager.close(g.panelNameConst.rebelAllRebelRewardPanel)
end function onAttack(self,ret,type,order,buff)if ret.ret=="ok"then local myRebelData=self._mainData.rebel[order]local
tData=g.databaseManager.rebelReader:getRowById(myRebelData.tid)self._mainData.battleCB=function()self:fightEndProcess(
ret,type,order,buff)end FightProxy:decodeFightReport(ret.battle_record)FightProxy:setFightOperateType({1})FightProxy:setFightBaseData({
bgPic=tData.background,isJump=true})g.battleManager:creatFight(g.fightConst.REBEL,buff)else if ret.ret=="lock"then g.alertSuspend:showAlert(
lang("rebel_4"))elseif ret.ret=="dead"then g.alertSuspend:showAlert(lang("rebel_5"))local myRebelData=self._mainData.rebel[
order]local retRebelData=ret.rebel myRebelData.killer_uid=retRebelData.killer myRebelData.killer_uname=ret.killer_name
myRebelData.killer_utid=ret.killer_utid myRebelData.killer_dress_id=ret.killer_dress_id myRebelData.killer_guild_name=
ret.killer_guild_name myRebelData.hp=tonumber(retRebelData.hp)myRebelData.atk_count=retRebelData.atk_count myRebelData.die_time
=retRebelData.die_time myRebelData.can_thank=retRebelData.can_thank g.moduleManager.close(g.panelNameConst.rebelPropPanel)
sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,order)end end end function fightEndProcess(self,ret,type,order,buff)
local bShowShare=false local myRebelData=self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(
myRebelData.tid)local retRebelData=ret.rebel local dto=CopyAccountDto:new()dto.type=CopyAccountDto.TYPE_COPY_REBEL
myRebelData.killer_uid=retRebelData.killer myRebelData.hp=tonumber(retRebelData.hp)myRebelData.atk_count=retRebelData.atk_count
myRebelData.die_time=retRebelData.die_time local t_drop={}if myRebelData.killer_uid~=0 then myRebelData.killer_uname=g.mainData.userdata.uname
myRebelData.killer_utid=g.mainData.userdata.utid myRebelData.killer_dress_id=g.mainData.userdata.dress_id myRebelData.killer_guild_name
=g.mainData.legionData:getGuildName()if myRebelData.finder_uid~=g.mainData.userdata.uid then RebelData.attack_other_times
=RebelData.attack_other_times+1 end g.rewardManager:addRewardsByFixTb(myRebelData.kill_drop,false)t_drop=myRebelData.kill_drop
else if myRebelData.finder_uid==g.mainData.userdata.uid and myRebelData.is_share==0 then bShowShare=true end end if ret.festivalDrop
then t_drop=g.util:mergeTable(t_drop,g.util:parseDropsToTable(ret.festivalDrop))end if ret.eggDrop then t_drop=g.util:mergeTable(
t_drop,g.util:parseDropsToTable(ret.eggDrop))end if ret.cakeDrop then t_drop=g.util:mergeTable(t_drop,g.util:parseDropsToTable(
ret.cakeDrop))end dto.drop=t_drop local rankUp={}rankUp.oldMaxDmgRank=self._mainData.max_damage_rank rankUp.newMaxDmgRank
=ret.max_damage_rank rankUp.oldDmgRank=self._mainData.damage_rank rankUp.newDmgRank=ret.damage_rank self._mainData.max_damage_rank
=ret.max_damage_rank self._mainData.damage_rank=ret.damage_rank RebelData:setAtkCount(RebelData.atk_count-ret.cost_count)
local coinMDF=1 if type==2 then coinMDF=tData.reward_full end local rebelCoinReward=coinMDF*(tData.reward_base[1][3]+
tData.reward_growUp[1][3]*myRebelData.level)g.mainData.userdata.rebel_coin=g.mainData.userdata.rebel_coin+
rebelCoinReward if ret.damage>RebelData.max_damage then RebelData.max_damage=ret.damage end RebelData.damage=RebelData.damage
+ret.damage RebelData._redPoint.damageReward:clearState()if myRebelData.hp==0 then g.moduleManager.close(g.panelNameConst.rebelPropPanel)
end sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)sendNotification(g.noteConst.REBEL_SELF_INFO_CHG)
sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,order)dto.backCbInstance=self dto.rebel_coin=rebelCoinReward dto.damage
=g.util.dealNumToWanStr(ret.damage)dto.backCb=function()local rankUpPanelcallback local showRankUpPanel=false if rankUp.newMaxDmgRank
~=-1 and(rankUp.newMaxDmgRank<rankUp.oldMaxDmgRank)then showRankUpPanel=true elseif rankUp.newDmgRank~=-1 and(rankUp.newDmgRank
<rankUp.oldDmgRank)then showRankUpPanel=true end if showRankUpPanel then rankUpPanelcallback=function(...)require(
"game.modules.rebel.RebelRankUpUI"):new(rankUp)end else rankUpPanelcallback=function(...)end end g.moduleManager.backScene()
if bShowShare then local str=lang("rebel_6")local sharePanelCB=function()if self:checkCanShare()then self:share(
myRebelData.id,order)rankUpPanelcallback()else self.first_share=true g.alertSuspend:showAlert(lang("translate_2061"))end
end if not self.first_share then g.alertManager:showAlert(str,sharePanelCB,lang("rebel_7"),rankUpPanelcallback,lang(
"rebel_8"),lang("rebel_7"))else rankUpPanelcallback()end else rankUpPanelcallback()end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{
dto=dto})end function checkCanShare(self)local max_share_times=g.databaseManager.rebelConfigReader:getRowById(1)[
"share_times"]if RebelData.share_times<max_share_times then return true else return false end end function
checkCanAttackOther(self)local max_attack_other_times=g.databaseManager.rebelConfigReader:getRowById(1)[
"attack_share_times"]if RebelData.attack_other_times<max_attack_other_times then return true else return false end end
function onGetDamageReward(self,ret,damageRewardId,order)tData=g.databaseManager.rebelRewardReader:getRowById(
damageRewardId)local rLevel=RebelData:getDRewardLevel()g.rewardListInfoManager:showInfo({tData.reward[rLevel]})g.rewardManager:addRewardsByFixTb({
tData.reward[rLevel]},false)RebelData.damageRewardData[order][2]=1 RebelData:rewardDataSort()RebelData._redPoint.damageReward:clearState()
sendNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD,damageRewardId)sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)
end function onGetFindReward(self,ret,order)local data=self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(
data.tid)local delete local uid=g.mainData.userdata.uid data.find_reward_time=g.timeManager:getServerTime()local
allFindReward={}for k,v in ipairs(tData.find_reward)do table.insert(allFindReward,v)end for k,v in ipairs(data.find_drop)
do table.insert(allFindReward,v)end g.rewardManager:addRewardsByFixTb(allFindReward,false)if data.killer_uid==uid and
data.kill_reward_time==0 then delete=false elseif data.can_thank==1 and data.thank_time==0 then delete=false else delete
=true self:removeRebelTable(order)end g.rewardListInfoManager:showInfo(allFindReward)sendNotification(g.noteConst.REBEL_GET_FIND_REWARD,
order)sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)end function onGetKillReward(self,ret,order)local data=
self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(data.tid)local delete local uid=g.mainData.userdata.uid
data.kill_reward_time=g.timeManager:getServerTime()g.rewardManager:addRewardsByFixTb(tData.kill_reward,false)if data.finder_uid
==uid and data.find_reward_time==0 then delete=false else delete=true self:removeRebelTable(order)end g.rewardListInfoManager:showInfo(
tData.kill_reward)sendNotification(g.noteConst.REBEL_GET_KILL_REWARD,order)sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)
end function onThankFriend(self,ret,order)local data=self._mainData.rebel[order]local delete data.thank_time=g.timeManager:getServerTime()
if data.find_reward_time==0 then delete=false else delete=true self:removeRebelTable(order)end g.alertSuspend:showAlert(
lang("rebel_9"))sendNotification(g.noteConst.REBEL_THANK_FRIEND,order)sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)
end function onFetchBothReward(self,ret,order,funcs)local data=self._mainData.rebel[order]local tData=g.databaseManager.rebelReader:getRowById(
data.tid)local uid=g.mainData.userdata.uid local now=g.timeManager:getServerTime()local allReward={}if funcs.bFetchFind
then data.find_reward_time=now for k,v in ipairs(tData.find_reward)do table.insert(allReward,v)end for k,v in ipairs(
data.find_drop)do table.insert(allReward,v)end end if funcs.bFetchKill then data.kill_reward_time=now for k,v in ipairs(
tData.kill_reward)do table.insert(allReward,v)end end if funcs.bThank then data.thank_time=now end g.rewardManager:addRewardsByFixTb(
allReward,false)if funcs.bFetchFind or funcs.bFetchKill then g.rewardListInfoManager:showInfo(allReward)else g.alertSuspend:showAlert(
lang("rebel_10"))end self:removeRebelTable(order)if funcs.bFetchFind then sendNotification(g.noteConst.REBEL_GET_FIND_REWARD,
order)end if funcs.bFetchKill then sendNotification(g.noteConst.REBEL_GET_KILL_REWARD,order)end if funcs.bThank then
sendNotification(g.noteConst.REBEL_THANK_FRIEND,order)end sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)end
function onShare(self,ret,order)self._mainData.rebel[order].is_share=1 RebelData.share_times=RebelData.share_times+1 g.alertSuspend:showAlert(
lang("rebel_11"))end function onBuyAtkNum(self,ret,num)g.moduleManager.close(g.panelNameConst.baseItemBatchUsePanel)
RebelData:setAtkCount(RebelData.atk_count+num)RebelData.use_count=RebelData.use_count+num g.alertSuspend:showAlert(lang(
"rebel_12"),nil,1)RebelData:onShopRedPointChg()end function leaveRebel(self)g.timerManager:removeTimer(self._specialTimeTimer)
self._specialTimeTimer=nil self.isEntered=false RebelData._redPoint.FKReward:clearState()g.moduleManager.backScene()end
function onFindRebel(self,data,isSweep)if data and data.id then if isSweep==true then self.canSweep=true end local
t_data=RebelData:processMyRebel(data)RebelData:setSelfRebel(clone(t_data,true))if self.isEntered then local rebelNum=
self:getTrueRebelNum()if rebelNum<3 then self._mainData.rebel[rebelNum+2]=t_data else table.insert(self._mainData.rebel,
t_data)end sendNotification(g.noteConst.REBEL_ADD_REBEL)end else if isSweep==true then self.canSweep=false end end end
function openAllRebelRewardPanel(self)local allReward={}local involveRebelIndex={}local uid=g.mainData.userdata.uid
local bFetchReward=false for index,data in ipairs(self._mainData.rebel)do if data.id then local tData=g.databaseManager.rebelReader:getRowById(
data.tid)if data.killer_uid~=0 then if data.finder_uid==g.mainData.userdata.uid and data.find_reward_time==0 then local
findReward=g.util:mergeTable(data.find_drop,tData.find_reward)local t_data={type="find",utid=data.finder_utid,dress_id=
data.finder_dress_id,uname=data.finder_uname,guild_name=data.finder_guild_name,tid=data.tid,level=data.level,reward=
findReward,}table.insert(allReward,t_data)end if data.killer_uid==g.mainData.userdata.uid and data.kill_reward_time==0
then local findReward=g.util:mergeTable(data.find_drop,tData.find_reward)local t_data={type="kill",utid=data.killer_utid,
dress_id=data.killer_dress_id,uname=data.killer_uname,guild_name=data.killer_guild_name,tid=data.tid,level=data.level,
reward=tData.find_reward,}table.insert(allReward,t_data)end table.insert(involveRebelIndex,index)end end end self._tmpData.allRebelReward
=allReward self._tmpData.involveRebelIndex=involveRebelIndex g.moduleManager.open(g.panelNameConst.rebelAllRebelRewardPanel)
end function getSpecialTimeTableIndex(self)local timeTb=os.date("*t",g.timeManager:getServerTime())local specialTime=
CONFIG.specialTime for k,v in ipairs(specialTime)do if timeTb.hour<v then return k end end return 1 end function
getRebelRestTime(self,tid,startTime)local now=g.timeManager:getServerTime()local tData=g.databaseManager.rebelReader:getRowById(
tid)return startTime+tData.time-now end function initSpecialCostTimeTimer(self)local nextTimeP=nil self._mainData.specialTimeIndex
=self:getSpecialTimeTableIndex()nextTimeP=CONFIG.specialTime[self._mainData.specialTimeIndex]local timeMana=g.timeManager
local nowTime=timeMana:getServerTime()local date=os.date("*t",nowTime)local newDate={year=date.year,month=date.month,day
=date.day,hour=nextTimeP,min=0}specialTime=os.time(newDate)if specialTime<=nowTime then specialTime=specialTime+3600*24
end self._specialTimeTimer=g.timerManager:addTimer(specialTime-nowTime,nil,onSpecialCostTime,1,nil,self)end function
onSpecialCostTime(self)local timeRange=nil g.timerManager:removeTimer(self._specialTimeTimer)local specialTime=CONFIG.specialTime
local specialTimeIndex=(self._mainData.specialTimeIndex)%(#specialTime)+1 self._mainData.specialTimeIndex=
specialTimeIndex if specialTimeIndex==1 then timeRange=24+specialTime[specialTimeIndex]-specialTime[#specialTime]else
timeRange=specialTime[specialTimeIndex]-specialTime[specialTimeIndex-1]end sendNotification(g.noteConst.REBEL_SPECIAL_TIME_COST_CHG)
self._specialTimeTimer=g.timerManager:addTimer(timeRange*3600,nil,onSpecialCostTime,1,nil,self)end function
getTrueRebelNum(self)local number=0 for k,v in ipairs(self:getRebelDatas())do if v.id then number=number+1 end end
return number end function removeRebelTable(self,order)local bAdd=false table.remove(self._mainData.rebel,order)if#self._mainData.rebel
==3 then table.insert(self._mainData.rebel,{})bAdd=true end sendNotification(g.noteConst.REBEL_REMOVE_REBEL,{order=order,
bAdd=bAdd})end function checkOneFKReward(self,data)local uid=g.mainData.userdata.uid if data.killer_uid~=0 and(data.finder_uid
==uid or data.killer_uid==uid)then return true else return false end end function checkAllFKReward(self)for k,v in
ipairs(self._mainData.rebel)do if v.id then if self:checkOneFKReward(v)==true then return true end end end return false
end function getEvolveLevelBuff(self)local allHeroData=g.mainData.heroFormationData:getAllHeroInfo()local evolveLevelSum
=0 for k,v in ipairs(allHeroData)do evolveLevelSum=evolveLevelSum+v.evolve_level end local configData=g.databaseManager.rebelConfigReader:getRowById(
1)local mdf=configData.improve[1][2]/10000 return evolveLevelSum,(1+mdf*evolveLevelSum)end function getRankRange(self,
rank)local rewardIds=g.databaseManager.rebelRankRewardReader:getAllIds()if rank==-1 or rank==0 then return#rewardIds+1,
true end local outOfRange=false local range=0 for k,v in ipairs(rewardIds)do local tData=g.databaseManager.rebelRankRewardReader:getRowById(
v)if rank>=tData.rank[1]and rank<=tData.rank[2]then range=k break end end if range==0 then range=#rewardIds+1 outOfRange
=true end return range,outOfRange end function checkHaveRebelReward(self,data)local uid=g.mainData.userdata.uid local
bFetchReward=false if data.killer_uid~=0 then if data.finder_uid==uid or data.killer_uid==uid then bFetchReward=true end
end return bFetchReward end function getRebelDatas(self)local _data={}local sort=false for _,rebel in ipairs(self._mainData.rebel)
do if self:checkCanAttackOther()or self.first_attack_other==false then table.insert(_data,rebel)else if rebel.finder_uid
==g.mainData.userdata.uid then table.insert(_data,rebel)sort=true end end end if sort then self:sortRebel(_data)end
return _data end function sortRebel(self,_data)local len=#_data table.insert(_data,1,{})if len<3 then local add=3-len
for i=1,add do _data[5-i]={}end end end
local n=ctor
function ctor(a,...)if n then n(a,...)end if a._skipFightScene==nil then a._skipFightScene=(_G.__GLOBAL_ZERO_SCENE_SKIP~=false)end if a._autoRebel==nil then a._autoRebel=false end end
function isSkipFightScene(a)return a._skipFightScene~=false end
function setSkipFightScene(a,b)a._skipFightScene=(b~=false)if a._skipFightScene then _G.__GLOBAL_ZERO_SCENE_SKIP=true end a:syncAutoRebelBtnUI()end
function syncAutoRebelBtnUI(a)pcall(function()local a=g.moduleManager and g.moduleManager.moduleManagerController and(g.moduleManager.moduleManagerController.curScene or(g.moduleManager.moduleManagerController.sceneManager and g.moduleManager.moduleManagerController.sceneManager:getCurrentScene()))if a and a._updateAutoRebelBtn then a:_updateAutoRebelBtn()end end)end
function onFetchAllDamageReward(a,b,c)a._isFetchingAllDamage=false if a._tmpData and a._tmpData.enableOrders then for d,e in ipairs(a._tmpData.enableOrders)do if RebelData.damageRewardData and RebelData.damageRewardData[e]then RebelData.damageRewardData[e][2]=1 end end end if c and#c>0 then g.rewardManager:addRewardsByFixTb(c,false)if a._autoRebel or a:isSkipFightScene()then pcall(function()g.rewardListInfoManager:showInfo(c)end)else g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)end end RebelData:rewardDataSort()RebelData._redPoint.damageReward:clearState()sendNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD)sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)end
function onFetchAllRebelReward(a,b,c)a._isFetchingAllRebel=false if c and#c>0 then g.rewardManager:addRewardsByFixTb(c,false)if a._autoRebel or a:isSkipFightScene()then pcall(function()g.rewardListInfoManager:showInfo(c)end)else g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)end end local d=a._tmpData and a._tmpData.involveRebelIndex or{}for e=#d,1,-1 do table.remove(a._mainData.rebel,d[e])end if#a._mainData.rebel<4 then for f=1,4-#a._mainData.rebel do table.insert(a._mainData.rebel,{})end end sendNotification(g.noteConst.REBEL_ADD_REBEL)g.moduleManager.close(g.panelNameConst.rebelAllRebelRewardPanel)end
function onFight(a,b,c,d,e)return a:onAttack(b,c,d,e)end
function onAttack(a,b,c,d,e)if b and b.ret=="ok"then local f=a._mainData.rebel[d]local h=g.databaseManager.rebelReader:getRowById(f.tid)if not e then local i,j=0,0 pcall(function()i,j=a:getEvolveLevelBuff()end)local k=(c==1)and 1 or 2.5 e={eLevelSum=i,eLevelBuff=j,sAttackBuff=k}end a._mainData.battleCB=function()a:fightEndProcess(b,c,d,e)end FightProxy:decodeFightReport(b.battle_record)FightProxy:setFightOperateType{1}FightProxy:setFightBaseData{bgPic=h.background,isJump=true}if a:isSkipFightScene()then local l=a._mainData.battleCB a._mainData.battleCB=nil g.timerManager:addTimer(.02,nil,function()if l then l()end end,1)else a._autoRebelBusyUntil=CCDirector:getCurrentTime()+60.0 g.battleManager:creatFight(g.fightConst.REBEL,e)end else if b and b.ret=="lock"then g.alertSuspend:showAlert(lang"rebel_4")elseif b and b.ret=="dead"then g.alertSuspend:showAlert(lang"rebel_5")local m=a._mainData.rebel[d]local n=b.rebel if m and n then m.killer_uid=n.killer m.killer_uname=b.killer_name m.killer_utid=b.killer_utid m.killer_dress_id=b.killer_dress_id m.killer_guild_name=b.killer_guild_name m.hp=tonumber(n.hp)m.atk_count=n.atk_count m.die_time=n.die_time m.can_thank=n.can_thank end g.moduleManager.close(g.panelNameConst.rebelPropPanel)sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,d)else if a._mainData and a._mainData.rebel and a._mainData.rebel[d]then a._mainData.rebel[d].isFlee=true end end if a._autoRebel then a._autoRebelBusyUntil=0 g.timerManager:addTimer(.25,nil,function()if a._autoRebel then a:startAutoRebel()end end,1)end end end
function fightEndProcess(a,b,c,d,e)local f=false local h=a._mainData.rebel[d]if not h or not h.tid then if a._autoRebel then a._autoRebelBusyUntil=0 g.timerManager:addTimer(.2,nil,function()if a._autoRebel then a:startAutoRebel()end end,1)end return end local i=g.databaseManager.rebelReader:getRowById(h.tid)local j=b.rebel local k=CopyAccountDto:new()k.type=CopyAccountDto.TYPE_COPY_REBEL h.killer_uid=j.killer h.hp=tonumber(j.hp)h.atk_count=j.atk_count h.die_time=j.die_time local l={}if h.killer_uid~=0 then h.killer_uname=g.mainData.userdata.uname h.killer_utid=g.mainData.userdata.utid h.killer_dress_id=g.mainData.userdata.dress_id h.killer_guild_name=g.mainData.legionData:getGuildName()if h.finder_uid~=g.mainData.userdata.uid then RebelData.attack_other_times=RebelData.attack_other_times+1 end g.rewardManager:addRewardsByFixTb(h.kill_drop,false)l=h.kill_drop else if h.finder_uid==g.mainData.userdata.uid and h.is_share==0 then f=true end end if b.festivalDrop then l=g.util:mergeTable(l,g.util:parseDropsToTable(b.festivalDrop))end if b.eggDrop then l=g.util:mergeTable(l,g.util:parseDropsToTable(b.eggDrop))end if b.cakeDrop then l=g.util:mergeTable(l,g.util:parseDropsToTable(b.cakeDrop))end k.drop=l local m={}m.oldMaxDmgRank=a._mainData.max_damage_rank m.newMaxDmgRank=b.max_damage_rank m.oldDmgRank=a._mainData.damage_rank m.newDmgRank=b.damage_rank a._mainData.max_damage_rank=b.max_damage_rank a._mainData.damage_rank=b.damage_rank RebelData:setAtkCount(RebelData.atk_count-b.cost_count)local n=1 if c==2 then n=i.reward_full end local o=n*(i.reward_base[1][3]+i.reward_growUp[1][3]*h.level)g.mainData.userdata.rebel_coin=g.mainData.userdata.rebel_coin+o if b.damage>RebelData.max_damage then RebelData.max_damage=b.damage end RebelData.damage=RebelData.damage+b.damage RebelData._redPoint.damageReward:clearState()if h.hp==0 or a._autoRebel or a:isSkipFightScene()then g.moduleManager.close(g.panelNameConst.rebelPropPanel)end sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)sendNotification(g.noteConst.REBEL_SELF_INFO_CHG)sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,d)local p=((g.moduleManager.getCurrentSceneName and g.moduleManager:getCurrentSceneName()or(g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController:getCurSceneName()))==g.sceneNameConst.rebelFightScene)if a._autoRebel or(a:isSkipFightScene()and not p)then if p then g.moduleManager.backScene()end local q={}if l and#l>0 then for r,s in ipairs(l)do table.insert(q,s)end end if#q>0 then pcall(function()g.rewardListInfoManager:showInfo(q)end)end if a._autoRebel then if f and a:checkCanShare()then pcall(function()a:share(h.id,d)end)end a._autoRebelBusyUntil=0 g.timerManager:addTimer(.2,nil,function()if a._autoRebel then a._autoRebelBusyUntil=0 a:startAutoRebel()end end,1)return else if f and not a.first_share and a:checkCanShare()then local t=lang"rebel_6"local u=function()if a:checkCanShare()then a:share(h.id,d)else a.first_share=true g.alertSuspend:showAlert(lang"translate_2061")end end g.alertManager:showAlert(t,u,lang"rebel_7",function()end,lang"rebel_8",lang"rebel_7")end return end end k.backCbInstance=a k.rebel_coin=o k.damage=g.util.dealNumToWanStr(b.damage)k.auto_close=true k.delay_close_time=.25 k.backCb=function()local b=function()end local c=false if m.newMaxDmgRank~=-1 and(m.newMaxDmgRank<m.oldMaxDmgRank)then c=true elseif m.newDmgRank~=-1 and(m.newDmgRank<m.oldDmgRank)then c=true end if c and not a._autoRebel then b=function()require"game.modules.rebel.RebelRankUpUI":new(m)end end if(g.moduleManager.getCurrentSceneName and g.moduleManager:getCurrentSceneName()or(g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController:getCurSceneName()))==g.sceneNameConst.rebelFightScene then g.moduleManager.backScene()else g.moduleManager.close(g.panelNameConst.copySuccessPanel)end if a._autoRebel then if f and a:checkCanShare()then pcall(function()a:share(h.id,d)end)end a._autoRebelBusyUntil=0 g.timerManager:addTimer(.25,nil,function()if a._autoRebel then a:startAutoRebel()end end,1)return end if f then local e=lang"rebel_6"local i=function()if a:checkCanShare()then a:share(h.id,d)b()else a.first_share=true g.alertSuspend:showAlert(lang"translate_2061")end end if not a.first_share then g.alertManager:showAlert(e,i,lang"rebel_7",b,lang"rebel_8",lang"rebel_7")else b()end else b()end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=k})end
function _stopAutoRebel(a,b)a._autoRebel=false a._autoRebelBusyUntil=0 if a._autoRebelTimerId then pcall(function()g.timerManager:removeTimer(a._autoRebelTimerId)end)a._autoRebelTimerId=nil end a:syncAutoRebelBtnUI()if b then g.alertSuspend:showAlert(b)end end
function _ensureAutoRebelTimer(a)if a._autoRebelTimerId then return end a._autoRebelTimerId=g.timerManager:addTimer(.85,function()if not a._autoRebel then if a._autoRebelTimerId then pcall(function()g.timerManager:removeTimer(a._autoRebelTimerId)end)a._autoRebelTimerId=nil end a:syncAutoRebelBtnUI()return end local b=(g.moduleManager.getCurrentSceneName and g.moduleManager:getCurrentSceneName()or(g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController:getCurSceneName()))if b==g.sceneNameConst.rebelFightScene then return end if b~=g.sceneNameConst.rebelScene then a:_stopAutoRebel()return end local c=CCDirector:getCurrentTime()if a._autoRebelBusyUntil and c<a._autoRebelBusyUntil then return end a:startAutoRebel()end,nil,0)end
function autoClaimAllRebelAndDamageRewards(a,b)if not a._mainData then if b then b()end return end a._tmpData=a._tmpData or{}local c={}if RebelData and RebelData.damageRewardData then for d,e in ipairs(RebelData.damageRewardData)do if e and e[2]==0 then local f=g.databaseManager.rebelRewardReader:getRowById(e[1])if f and RebelData.damage>=f.damage then table.insert(c,d)end end end end if#c>0 and not a._isFetchingAllDamage then a._tmpData.enableOrders=c pcall(function()a:fetchAllDamageReward()end)end local h=false if a._mainData.rebel then local i={}local j={}local k=g.mainData.userdata.uid for l,m in ipairs(a._mainData.rebel)do if m and m.id and a:checkHaveRebelReward(m)then h=true table.insert(j,l)local n=g.databaseManager.rebelReader:getRowById(m.tid)local o={}if m.finder_uid==k and m.find_reward_time==0 then if n and n.find_reward then for p,q in ipairs(n.find_reward)do table.insert(o,q)end end if m.find_drop then for r,s in ipairs(m.find_drop)do table.insert(o,s)end end end if m.killer_uid==k and m.kill_reward_time==0 then if n and n.kill_reward then for t,u in ipairs(n.kill_reward)do table.insert(o,u)end end end table.insert(i,{reward=o})end end if h and not a._isFetchingAllRebel then a._tmpData.allRebelReward=i a._tmpData.involveRebelIndex=j pcall(function()a:fetchAllRebelReward()end)end end if b then b()end end
function startAutoRebel(a)if not a._autoRebel then a:syncAutoRebelBtnUI()return end local b=(g.moduleManager.getCurrentSceneName and g.moduleManager:getCurrentSceneName()or(g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController:getCurSceneName()))if b==g.sceneNameConst.rebelFightScene then return end if b~=g.sceneNameConst.rebelScene then a:_stopAutoRebel()return end a:_ensureAutoRebelTimer()local c=CCDirector:getCurrentTime()if a._autoRebelBusyUntil and c<a._autoRebelBusyUntil then return end a._autoRebelBusyUntil=c+2.5 a:autoClaimAllRebelAndDamageRewards(function()if not a._autoRebel then return end if not a._mainData or not a._mainData.rebel then a:_stopAutoRebel()return end local b=g.timeManager:getServerTime()local c local d for e,f in ipairs(a._mainData.rebel)do if f and f.id and(tonumber(f.hp)or 0)>0 and(tonumber(f.killer_uid)or 0)==0 and not f.isFlee then local h=g.databaseManager.rebelReader:getRowById(f.tid)if h then local i=tonumber(f.begin_time)or 0 if i>0 and(b-i)>h.time then f.isFlee=true sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,e)else c=e d=f break end end end end if not c or not d then a:_stopAutoRebel"Đã đánh hết Phiến Quân và nhận toàn bộ thưởng!"return end local j=g.databaseManager.rebelConfigReader:getRowById(1)if j and g.mainData.bagData:bagIsFullByBagTb(j.use_bag_ids)then a:_stopAutoRebel(lang"rebel_1")return end local k=(a:getSpecialTimeTableIndex()%2==0)local l=2 local m=k and 1 or 2 if RebelData.atk_count<m then local n=CONFIG and CONFIG.atkNumItem or 10202 local o=g.mainData.bagData:getNumByTempId(n)local p=m-RebelData.atk_count if o>=p then a._autoRebelBusyUntil=CCDirector:getCurrentTime()+4.0 a:sweepSpendItem(p,function()a._autoRebelBusyUntil=0 if a._autoRebel then a:startAutoRebel()end end)return elseif RebelData.atk_count>=1 then l=1 m=1 else a:_stopAutoRebel(lang"translate_1202")return end end a._autoRebelBusyUntil=CCDirector:getCurrentTime()+4.5 a._tmpData=a._tmpData or{}a._tmpData.selectRebelOrder=c local q,r=0,0 pcall(function()q,r=a:getEvolveLevelBuff()end)local s=(l==1)and 1 or 2.5 local t={eLevelSum=q,eLevelBuff=r,sAttackBuff=s}g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,function(b,d)a:onFight(b,l,c,t)end,{d.id,l})end)end
local d=leaveRebel
function leaveRebel(a,...)if a._stopAutoRebel then a:_stopAutoRebel()end if d then return d(a,...)end end
do local h=parseData function parseData(a,b)b=type(b)=="table"and b or{}b.rebel=type(b.rebel)=="table"and b.rebel or{}b.extendInfo=type(b.extendInfo)=="table"and b.extendInfo or{}b.max_damage_rank=tonumber(b.max_damage_rank)or-1 b.damage_rank=tonumber(b.damage_rank)or-1 b.specialTimeIndex=tonumber(b.specialTimeIndex)or 1 for c,d in pairs(b.rebel)do if type(d)=="table"then local e=tostring(d.uid or 0)b.extendInfo[e]=b.extendInfo[e]or{uname="",utid=1,dress_id=1,guild_name=""}if d.killer and d.killer~=0 then local f=tostring(d.killer)b.extendInfo[f]=b.extendInfo[f]or{uname="",utid=1,dress_id=1,guild_name=""}end d.va_reward=type(d.va_reward)=="table"and d.va_reward or{find_drop={},kill_drop={}}end end if RebelData and not RebelData._redPoint then a.bFirstInit=false end local g,i=pcall(h,a,b)if not a._mainData or type(a._mainData.rebel)~="table"then a._mainData={rebel={{},{},{},{}},extendInfo={},max_damage_rank=-1,damage_rank=-1,specialTimeIndex=1}end if g then return i end end function checkCanAttackOther(a)local b=g.databaseManager and g.databaseManager.rebelConfigReader and g.databaseManager.rebelConfigReader:getRowById(1)local c=tonumber(b and b.attack_share_times)or 0 local d=tonumber(RebelData and RebelData.attack_other_times)or 0 return d<c end local b=getRebelDatas if b then function getRebelDatas(a)a._mainData=a._mainData or{rebel={{},{},{},{}},extendInfo={},max_damage_rank=-1,damage_rank=-1,specialTimeIndex=1}a._mainData.rebel=type(a._mainData.rebel)=="table"and a._mainData.rebel or{}return b(a)end end end 
end end,true)_R("game/modules/rebel/RebelRankUpUI",function(...)module(...,
seeall"lib.Class",_PS)POS_CONST={{{-174,-30}},{{-174,0},{-174,-60}}}UIEffectUtil=require"ui.UIEffectUtil"function ctor(a,
b)super.ctor(a,options)a.initData=b a:initPanel()end function initPanel(a)a.panel=g.baseJsonUI:new"UI_rebel_rank_up"g.layerManager.alertLayer:addChild(
a.panel,99)a:initComp()end function initComp(a)a.bgImg=a.panel:getUIByName"Image_bg"a.maxDmgPnl=a.panel:getUIByName
"Panel_lMaxDamage"a.maxDmgRankLabel=a.panel:getUIByName"Label_rank_maxDamage"a.maxDmgRankUpLabel=a.panel:getUIByName
"Label_rank_maxDamage_up"a.dmgPnl=a.panel:getUIByName"Panel_lDamage"a.dmgRankLabel=a.panel:getUIByName
"Label_rank_damage"a.dmgRankUpLabel=a.panel:getUIByName"Label_rank_damage_up"a.maxDmgPnl:setVisible(false)a.dmgPnl:setVisible(
false)local b={}local c=a.initData if c.newMaxDmgRank~=-1 then if c.newMaxDmgRank<c.oldMaxDmgRank or c.oldMaxDmgRank==-1
then a.maxDmgRankLabel:setText(c.newMaxDmgRank)a.maxDmgRankUpLabel:setText(c.oldMaxDmgRank-c.newMaxDmgRank)a.maxDmgPnl:setVisible(
true)table.insert(b,a.maxDmgPnl)end end if c.newDmgRank~=-1 then if c.newDmgRank<c.oldDmgRank or c.oldDmgRank==-1 then a.dmgRankLabel:setText(
c.newDmgRank)a.dmgRankUpLabel:setText(c.oldDmgRank-c.newDmgRank)a.dmgPnl:setVisible(true)table.insert(b,a.dmgPnl)end end
local d=#b for e=1,d do local f=POS_CONST[d][e]b[e]:setPosition(ccp(f[1],f[2]))end a:startMotion()end function
startMotion(a)AudioEngine.playEffectByID(g.soundConst.SOUND_REBEL_RANK_UP)UIEffectUtil:playFadeInAndMoveBy(a.bgImg,0,20,
0,200)UIEffectUtil:playFadeOutAndMoveBy(a.bgImg,120,140,0,200)callback=function()a.panel:removeFromParentAndCleanup(true)
end g.util:performWithDelay(a.panel,callback,1.2)end _B(_M,"clear",221)end)_R("game/modules/rebel/RebelRebelItem",
function(...)module(...,_SU"BaseListViewCell",_PS)ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"RebelProxy=_RM
"rebel.RebelProxy"POS_CONST={x=0,y={150,300}}REBEL_CHEST_ARM_TB={type=g.modelConst.MT_NORMALEFFECT,motion_id=
"jianglidonghuaTX",path="main/"}function ctor(a,b)super.ctor(a,b)a.RebelProxy=RebelProxy:ins()a.panel=g.baseJsonUI:new(
"UI_rebel_rebel_item")a:addChild(a.panel)a.rebelComp=g.baseJsonUI:new("UI_rebel_rebel_comp")a:addChild(a.rebelComp)a.chestPnl
=a.rebelComp:getUIByName("Panel_chest")a.modulePnl=a.rebelComp:getUIByName("Panel_module")a.fleeImg=a.rebelComp:getUIByName(
"Image_flee")a.defeatImg=a.rebelComp:getUIByName("Image_defeat")a.nameLab=a.rebelComp:getUIByName("Label_name")a.levelLab
=a.rebelComp:getUIByName("Label_level")a.finderLab=a.rebelComp:getUIByName("Label_finder")a.attackNumLab=a.rebelComp:getUIByName(
"Label_attacker_num")a.hpProgress=ProgressBarWithUI:new(a.rebelComp:getUIByName("ProgressBar_hp"))g.util.addLabelStrokeHex(
a.nameLab,"261717",1)g.util.addLabelStrokeHex(a.attackNumLab,"261717",1)g.util.addLabelStrokeHex(a.levelLab,"261717",1)a.rebelProxy
=RebelProxy:ins()end function setData(a,b,c)super.setData(a,b,c)if not b.id then a.rebelComp:setVisible(false)return
else a.rebelComp:setVisible(true)end local d=g.databaseManager.rebelReader:getRowById(b.tid)a.rebelComp:setPosition(ccp(
POS_CONST.x,POS_CONST.y[c%2+1]))a.nameLab:setText(d.name)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
d.quality)))a.levelLab:setText(string.format(lang("rebel_13"),b.level))a.finderLab:setText(string.format(lang("rebel_14"),
b.finder_uname))a.attackNumLab:setText(string.format(lang("rebel_15"),b.atk_count))local e=g.databaseManager.heroReader:getInfoById(
d.htid)a:addRebelArmature(e.motion_id)a.hpProgress:setPercent(b.hp/b.maxHp*100)local f=true local h=false local i=g.mainData.userdata.uid
if b.killer_uid~=0 then a.defeatImg:setVisible(true)a.fleeImg:setVisible(false)f=false if b.finder_uid==i or b.killer_uid
==i then a:addChestArma()h=true end else a.defeatImg:setVisible(false)if a.rebelProxy:getRebelRestTime(b.tid,b.begin_time)
>=0 then a.fleeImg:setVisible(false)else a.fleeImg:setVisible(true)f=false end end a.rebelComp:setTouchEnabled(f)a.rebelComp:addTouchEventListener(
function(d,e)if e==TOUCH_EVENT_ENDED then if a.RebelProxy:checkCanAttackOther()or b.finder_uid==g.mainData.userdata.uid
then g.moduleManager.open(g.panelNameConst.rebelPropPanel,c)else a.RebelProxy.first_attack_other=true g.alertSuspend:showAlert(
lang("translate_2060"))sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE)end end end)a.chestPnl:setTouchEnabled(h)a.chestPnl:addTouchEventListener(
function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)elseif b==
TOUCH_EVENT_ENDED then g.moduleManager.open(g.panelNameConst.rebelFetchRewardPanel,c)end end)end function
addRebelArmature(a,b)local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}a.rebelArma=g.actionDisplayManager:getActionSprite(
c)a.rebelArma:setPosition(ccp(100,80))a.modulePnl:addNode(a.rebelArma)if a.data.killer_uid~=0 then a.rebelArma:setGray()
a.rebelArma:stop()end end function addChestArma(a)a.chestArma=g.actionDisplayManager:getActionSprite(REBEL_CHEST_ARM_TB)
a.chestPnl:addNode(a.chestArma)a.chestArma:setAnchorPoint(ccp(0,0))a.chestArma:play()end function clearData(a)if a.chestArma
~=nil then a.chestArma:dispose()a.chestArma:removeFromParentAndCleanup(true)a.chestArma=nil end if a.rebelArma~=nil then
a.rebelArma:dispose()a.rebelArma:removeFromParentAndCleanup(true)a.rebelArma=nil end super.clearData(a)end function
dispose(a)if a.chestArma~=nil then a.chestArma:dispose()a.chestArma=nil end if a.rebelArma~=nil then a.rebelArma:dispose()
a.rebelArma:removeFromParentAndCleanup(true)a.rebelArma=nil end super.dispose(a)end end)_R(
"game/modules/rebel/RebelScene",function()return function(...)module(...,_SU"BaseScene",_PS)RebelProxy=_RM
"rebel.RebelProxy"BarrageProxy=_RM("barrage.BarrageProxy"):ins()ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"BroadcastView=_RM"main.broadcast.BroadcastView"RebelRebelItem=_RM"rebel.RebelRebelItem"
RebelData=g.mainData.rebelData Counter=_RS"counter.Counter"LihuiOffsetSprite=require"ui.lihui.LihuiOffsetSprite"
UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate MAX_RANK=2000 CONFIG={introPictureId=1000}function
ctor(a,b)super.ctor(a,options)a.rebelProxy=RebelProxy:ins()a.counter=Counter:new()a.counter:init(2,function()a:setDataToUI()
end)a.rebelProxy:checkDataAvialable(function(...)a.counter:getReady()end)a:initUI()end function initUI(a)g.assetManager:addSpriteFrame
"jsonUI/uiSourcePkg/rebel"a.panel=g.baseJsonUI:new"UI_rebel_main"a:addWidget(a.panel)a:initComp()a.counter:getReady()end
function initComp(a)a.frontBgPnl=a.panel:getUIByName"Panel_bg_front"a.emptyPnl=a.panel:getUIByName"Panel_empty"a.introBgImg
=a.panel:getUIByName"Image_intro_bg"a.introLab=a.panel:getUIByName"Label_intro"a.introPnl=a.panel:getUIByName
"Panel_intro"a.introHeroPnl=a.panel:getUIByName"Panel_introHero"a.goBtn=a.panel:getUIByName"Button_go"a.rebelLV=a.panel:getUIByName
"ListView_rebel"a.barrageBtn=a.panel:getUIByName"Button_barrage"a.barrageBtn:setTouchEnabled(false)a.allRebelRewardBtn=a.panel:getUIByName
"Button_allRebelReward"a.myRebelCoinLab=a.panel:getUIByName"Label_myRebelCoin"a.maxDamageRankLab=a.panel:getUIByName
"Label_rank_maxDamage"a.tMaxDamageRankLab=a.panel:getUIByName"Label_rank_maxDamage_target"a.maxDamageRewardLab=a.panel:getUIByName
"Label_reward_maxDamage"a.tMaxDamageRewardLab=a.panel:getUIByName"Label_reward_maxDamage_target"a.damageRankLab=a.panel:getUIByName
"Label_rank_damage"a.tDamageRankLab=a.panel:getUIByName"Label_rank_damage_target"a.damageRewardLab=a.panel:getUIByName
"Label_reward_damage"a.tDamageRewardLab=a.panel:getUIByName"Label_reward_damage_target"a.damageRewardRP=a.panel:getUIByName
"Image_damageRewardRedP"a.shopRP=a.panel:getUIByName"Image_shopRedP"a.rebelLV:setDirection(SCROLLVIEW_DIR_HORIZONTAL)a.rebelLV:setTouchEnabled(
true)a.rebelLV:setBounceEnabled(false)end function setDataToUI(a)local b=function()if not tolua.isnull(a.barrageBtn)then
a.barrageBtn:setTouchEnabled(true)end end BarrageProxy:enterRoom(1,b)a.rebelLVA=ListViewWithBaseCellAdapter:new()a.rebelLVA:regUI(
a.rebelLV,RebelRebelItem,284,0,1,768,0)a:onRefreshRebel()local c=function(b,c)if c==SCROLLVIEW_EVENT_SCROLLING then a:processMidBg()
end end a.rebelLVA:regScorllViewEventCb(c)a:checkAllRebelRewardBtn()a.broadcastView=BroadcastView:new{scene=g.sceneNameConst.rebelScene}
a.broadcastView:setPosition(ccp(218,475))a.panel:addChild(a.broadcastView)a:addIntroPicture(CONFIG.introPictureId)a:runIntroTalk()
a:onRebelSelfInfoChg()a:onDamageRewardRp()a:onShopRedPointChg()a:onRebelCoinChange()a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.counter=nil a:regNote()a:sceneReady()end function createTabEvent(a)
local b={}b.Button_back=function()a.rebelProxy:leaveRebel()end b.Button_barrage=function()g.moduleManager.open(g.panelNameConst.barragePanel)
end b.Button_shop=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_AWAKE)end b.Button_damageReward=function()g.moduleManager.open(
g.panelNameConst.rebelCoinRewardPanel)end b.Button_rank=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.REBEL,
g.ranklistConst.REBEL_MAX_DAMAGE})end b.Button_friend=function()g.moduleManager.open(g.panelNameConst.friendRecommendItem)
end b.Button_allRebelReward=function()a.rebelProxy:openAllRebelRewardPanel()end return b end function createTabSound(a)
local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_shop=g.soundConst.SOUND_SHOP b.Button_barrage=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_damageReward=g.soundConst.SOUND_REBEL_DAMAGEREWARD_BTN b.Button_rank=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_friend
=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_allRebelReward=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,
"backScene",1203)function getName(a)return g.sceneNameConst.rebelScene end function clear(a)if a.rebelLVA then a.rebelLVA:dispose()
end BarrageProxy:leaveRoom()a.introHero:dispose()a.broadcastView:dispose()g.assetManager:removeSpriteFrame
"jsonUI/uiSourcePkg/rebel"a:removeNote()super.clear(a)end function regNote(a)regNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,
a.onRebelInfoUpdate,a)regNotification(g.noteConst.REBEL_SELF_INFO_CHG,a.onRebelSelfInfoChg,a)regNotification(g.noteConst.REBEL_REMOVE_REBEL,
a.onRemoveRebel,a)regNotification(g.noteConst.REBEL_ADD_REBEL,a.onRefreshRebel,a)regNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP,
a.onDamageRewardRp,a)regNotification(g.noteConst.REBEL_SHOP_RED_POINT,a.onShopRedPointChg,a)g.mainData.userdata:bindSetter(
"rebel_coin",a.onRebelCoinChange,a)end function removeNote(a)removeNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a)
removeNotification(g.noteConst.REBEL_SELF_INFO_CHG,a)removeNotification(g.noteConst.REBEL_REMOVE_REBEL,a)
removeNotification(g.noteConst.REBEL_ADD_REBEL,a)removeNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP,a)
removeNotification(g.noteConst.REBEL_SHOP_RED_POINT,a)g.mainData.userdata:unbindSetter("rebel_coin",a)end function
onRebelInfoUpdate(a,b)a.rebelLVA:resetData(a.rebelProxy:getRebelDatas())a:checkRebelNum()a:checkAllRebelRewardBtn()end
function onRebelSelfInfoChg(a)local b=a.rebelProxy._mainData.max_damage_rank local c=a.rebelProxy._mainData.damage_rank
local d,e=a.rebelProxy:getRankRange(b)local f,h=a.rebelProxy:getRankRange(c)local i if b==-1 then a.maxDamageRankLab:setText(
lang"rebel_16")else a.maxDamageRankLab:setText(b..lang"rebel_17")end if c==-1 then a.damageRankLab:setText(lang
"rebel_16")else a.damageRankLab:setText(c..lang"rebel_17")end if e then a.maxDamageRewardLab:setText(0)else i=g.databaseManager.rebelRankRewardReader:getRowById(
d)a.maxDamageRewardLab:setText(i.max_damage_rank_reward[1][3])end if h then a.damageRewardLab:setText(0)else i=g.databaseManager.rebelRankRewardReader:getRowById(
f)a.damageRewardLab:setText(i.damage_rank_reward[1][3])end if d==1 then i=g.databaseManager.rebelRankRewardReader:getRowById(
1)a.tMaxDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tMaxDamageRewardLab:setText(i.max_damage_rank_reward[1][3])
else i=g.databaseManager.rebelRankRewardReader:getRowById(d-1)a.tMaxDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tMaxDamageRewardLab:setText(
i.max_damage_rank_reward[1][3])end if f==1 then i=g.databaseManager.rebelRankRewardReader:getRowById(1)a.tDamageRankLab:setText(
i.rank[2]..lang"rebel_17")a.tDamageRewardLab:setText(i.damage_rank_reward[1][3])else i=g.databaseManager.rebelRankRewardReader:getRowById(
f-1)a.tDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tDamageRewardLab:setText(i.damage_rank_reward[1][3])end end
function onRemoveRebel(a,b)a.rebelLVA:resetData(a.rebelProxy:getRebelDatas())a:checkRebelNum()a:checkAllRebelRewardBtn()
end function onRefreshRebel(a)a.rebelLVA:resetData(a.rebelProxy:getRebelDatas())a:checkRebelNum()a:checkAllRebelRewardBtn()
end function onRebelCoinChange(a)local b=g.mainData.userdata.rebel_coin a.myRebelCoinLab:setText(g.util.convertNumToShortStr(
b))end function runIntroTalk(a)a.introId=3 local b=function()a:refreshIntroState()end local c=CCArray:create()c:addObject(
CCCallFunc:create(b))c:addObject(CCDelayTime:create(5))a.emptyPnl:runAction(CCRepeatForever:create(CCSequence:create(c)))
end function refreshIntroState(a)a.introId=a.introId%3+1 if a.introId==1 then a.introLab:setVisible(false)a.introPnl:setVisible(
true)a.goBtn:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
elseif b==TOUCH_EVENT_ENDED then g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_COPY_SELECT)end end)elseif a.introId
==2 then a.introLab:setVisible(true)a.introPnl:setVisible(false)a.introLab:setText(lang"rebel_18")a.goBtn:addTouchEventListener(
function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif b==
TOUCH_EVENT_ENDED then g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_COPY_SELECT)end end)else a.introLab:setVisible(
true)a.introPnl:setVisible(false)a.introLab:setText(lang"rebel_19")a.goBtn:addTouchEventListener(function(a,b)if b==
TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif b==TOUCH_EVENT_ENDED then g.moduleManager.open(
g.panelNameConst.friendRecommendItem)end end)end local b=CCArray:create()local c c=CCScaleTo:create(.25,1)b:addObject(c)
c=CCDelayTime:create(4.5)b:addObject(c)c=CCScaleTo:create(.25,0)b:addObject(c)a.introBgImg:runAction(CCSequence:create(b))
end _B(_M,"stopIntroTalk",2)function checkRebelNum(a)if a.rebelProxy:getTrueRebelNum()==0 then a.emptyPnl:setVisible(
true)else a.emptyPnl:setVisible(false)end end function processMidBg(a)local b=a.rebelLV:getScrollToPercentHorizontal()
local c=#a.rebelProxy:getRebelDatas()if c>4 then local d=(c-4)*284 local e=d*b/100 e=e%g.config.fixSize.width a.frontBgPnl:setPosition(
ccp(-e,-64))else a.frontBgPnl:setPosition(ccp(0,-64))end end function addIntroPicture(a,b)a.introHero=LihuiOffsetSprite:new()
a.introHero:setId(b)a.introHeroPnl:addChild(a.introHero)end function checkAllRebelRewardBtn(a)if false then a.allRebelRewardBtn:setVisible(
false)else local b=false for c,d in ipairs(a.rebelProxy:getRebelDatas())do if d.id then if a.rebelProxy:checkHaveRebelReward(
d)then b=true break end end end a.allRebelRewardBtn:setVisible(b)end end function _initAutoRebelBtn(a)if a._autoRebelBtn
and not tolua.isnull(a._autoRebelBtn)and a._skipRebelSceneBtn and not tolua.isnull(a._skipRebelSceneBtn)then a:_updateAutoRebelBtn()
return end if not a.panel or tolua.isnull(a.panel)then return end if not a._autoRebelBtn or tolua.isnull(a._autoRebelBtn)
then local b=Layout:create()b:setSize(CCSize(265,42))b:setBackGroundColorType(LAYOUT_COLOR_SOLID)b:setBackGroundColor(
ccc3(22,28,42))b:setBackGroundColorOpacity(235)b:setTouchEnabled(true)b:setPosition(ccp(260,580))b:setZOrder(999)local c
=CCLayerColor:create(ccc4(235,190,60,240),269,46)c:setPosition(ccp(-2,-2))c:setZOrder(-2)b:addNode(c,-2)local d=
CCLayerColor:create(ccc4(22,28,42,235),265,42)d:setPosition(ccp(0,0))d:setZOrder(-1)b:addNode(d,-1)local e=Label:create()
e:setFontSize(18)e:setAnchorPoint(ccp(.5,.5))e:setPosition(ccp(132,21))e:setZOrder(10)pcall(function()g.util.addLabelStroke(
e,ccc3(0,0,0))end)b:addChild(e)a._autoRebelBtn=b a._autoRebelLbl=e a._autoRebelBgNode=d a._autoRebelBorderNode=c a.panel:addChild(
b)b:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a.rebelProxy._autoRebel=not a.rebelProxy._autoRebel a.rebelProxy._autoRebelBusyUntil=0 a:_updateAutoRebelBtn()if a.rebelProxy._autoRebel
then a.rebelProxy:startAutoRebel()elseif a.rebelProxy._stopAutoRebel then a.rebelProxy:_stopAutoRebel()end end end)end
if not a._skipRebelSceneBtn or tolua.isnull(a._skipRebelSceneBtn)then local f=Layout:create()f:setSize(CCSize(225,42))f:setBackGroundColorType(
LAYOUT_COLOR_SOLID)f:setBackGroundColor(ccc3(22,28,42))f:setBackGroundColorOpacity(235)f:setTouchEnabled(true)f:setPosition(
ccp(535,580))f:setZOrder(999)local h=CCLayerColor:create(ccc4(90,210,255,240),229,46)h:setPosition(ccp(-2,-2))h:setZOrder(
-2)f:addNode(h,-2)local i=CCLayerColor:create(ccc4(18,48,68,235),225,42)i:setPosition(ccp(0,0))i:setZOrder(-1)f:addNode(
i,-1)local j=Label:create()j:setFontSize(18)j:setAnchorPoint(ccp(.5,.5))j:setPosition(ccp(112,21))j:setZOrder(10)pcall(
function()g.util.addLabelStroke(j,ccc3(0,0,0))end)f:addChild(j)a._skipRebelSceneBtn=f a._skipRebelSceneLbl=j a._skipRebelSceneBgNode
=i a._skipRebelSceneBorderNode=h a.panel:addChild(f)f:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)local d=true if a.rebelProxy.isSkipFightScene then d=a.rebelProxy:isSkipFightScene()
end local e=not d if a.rebelProxy.setSkipFightScene then a.rebelProxy:setSkipFightScene(e)else a.rebelProxy._skipFightScene
=e end a:_updateAutoRebelBtn()end end)end a:_updateAutoRebelBtn()end function _updateAutoRebelBtn(a)if a._autoRebelLbl
and not tolua.isnull(a._autoRebelLbl)then if a.rebelProxy and a.rebelProxy._autoRebel then a._autoRebelLbl:setText
"[Auto Đánh Phiến Quân: BẬT]"a._autoRebelLbl:setColor(ccc3(80,255,80))if a._autoRebelBgNode and not tolua.isnull(a._autoRebelBgNode)
then a._autoRebelBgNode:setColor(ccc3(15,75,25))end if a._autoRebelBorderNode and not tolua.isnull(a._autoRebelBorderNode)
then a._autoRebelBorderNode:setColor(ccc3(80,255,80))end else a._autoRebelLbl:setText"[Auto Đánh Phiến Quân: TẮT]"a._autoRebelLbl:setColor(
ccc3(255,225,60))if a._autoRebelBgNode and not tolua.isnull(a._autoRebelBgNode)then a._autoRebelBgNode:setColor(ccc3(22,
28,42))end if a._autoRebelBorderNode and not tolua.isnull(a._autoRebelBorderNode)then a._autoRebelBorderNode:setColor(
ccc3(235,190,60))end end end if a._skipRebelSceneLbl and not tolua.isnull(a._skipRebelSceneLbl)then local b=true if a.rebelProxy
and a.rebelProxy.isSkipFightScene then b=a.rebelProxy:isSkipFightScene()end if b then a._skipRebelSceneLbl:setText
"[Skip Màn Đánh 0s: BẬT]"a._skipRebelSceneLbl:setColor(ccc3(100,240,255))if a._skipRebelSceneBgNode and not tolua.isnull(
a._skipRebelSceneBgNode)then a._skipRebelSceneBgNode:setColor(ccc3(16,62,84))end if a._skipRebelSceneBorderNode and not
tolua.isnull(a._skipRebelSceneBorderNode)then a._skipRebelSceneBorderNode:setColor(ccc3(90,220,255))end else a._skipRebelSceneLbl:setText
"[Skip Màn Đánh 0s: TẮT]"a._skipRebelSceneLbl:setColor(ccc3(210,210,210))if a._skipRebelSceneBgNode and not tolua.isnull(
a._skipRebelSceneBgNode)then a._skipRebelSceneBgNode:setColor(ccc3(36,36,44))end if a._skipRebelSceneBorderNode and not
tolua.isnull(a._skipRebelSceneBorderNode)then a._skipRebelSceneBorderNode:setColor(ccc3(140,140,155))end end end end
local b=initComp function initComp(a,...)if b then b(a,...)end a:_initAutoRebelBtn()end local c=setDataToUI function
setDataToUI(a,...)if c then c(a,...)end a:_initAutoRebelBtn()a:_updateAutoRebelBtn()end local d=onRebelInfoUpdate
function onRebelInfoUpdate(a,b,...)if d then d(a,b,...)end a:_updateAutoRebelBtn()end local h=clear do local f=
setDataToUI function setDataToUI(a,...)if a._isDisposed or tolua.isnull(a)or not a.panel or tolua.isnull(a.panel)then
return end if a.rebelProxy then a.rebelProxy._mainData=a.rebelProxy._mainData or{rebel={{},{},{},{}},extendInfo={},
max_damage_rank=-1,damage_rank=-1,specialTimeIndex=1}end return f(a,...)end function onDamageRewardRp(a)if not a.damageRewardRP
or tolua.isnull(a.damageRewardRP)then return end local b=RebelData and RebelData._redPoint and RebelData._redPoint.damageReward
a.damageRewardRP:setVisible((b and b:getState())and true or false)end function onShopRedPointChg(a)if not a.shopRP or
tolua.isnull(a.shopRP)then return end local b=RebelData and RebelData._redPoint and RebelData._redPoint.shop a.shopRP:setVisible((
b and b:getState())and true or false)end function clear(a,...)if a.rebelProxy and a.rebelProxy._stopAutoRebel then a.rebelProxy:_stopAutoRebel()
end a._autoRebelBtn=nil a._autoRebelLbl=nil a._autoRebelBgNode=nil a._autoRebelBorderNode=nil a._skipRebelSceneBtn=nil a._skipRebelSceneLbl
=nil a._skipRebelSceneBgNode=nil a._skipRebelSceneBorderNode=nil if a.rebelLVA then pcall(a.rebelLVA.dispose,a.rebelLVA)
a.rebelLVA=nil end pcall(function()BarrageProxy:leaveRoom()end)if a.introHero then pcall(a.introHero.dispose,a.introHero)
a.introHero=nil end if a.broadcastView then pcall(a.broadcastView.dispose,a.broadcastView)a.broadcastView=nil end pcall(
function()g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/rebel"end)pcall(a.removeNote,a)return super.clear(a,...)
end end end end,true)_R("game/modules/rebel/rankList/RebelRankListComp",function(...)module(...,_SU"BaseUI",_PS)
RebelProxy=_RM("rebel.RebelProxy"):ins()MAX_RANK=2000 function ctor(a,b)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_rankList_rebel")a:addChild(a.panel)a.shuomingLab=a.panel:getUIByName("Label_shuoMing")a.targetPnl=a.panel:getUIByName(
"Panel_target")a.targetRankLab=a.panel:getUIByName("Label_targetRank")a.myRankLab=a.panel:getUIByName("Label_myRank")a.targetRewardLab
=a.panel:getUIByName("Label_targetRewardNum")a.myRewardLab=a.panel:getUIByName("Label_myRewardNum")a.myRewardPnl=a.panel:getUIByName(
"Panel_myReward")a.myRewardOutLab=a.panel:getUIByName("Label_myRewardDes")end function setData(a,b,c)if c.rank_num==0
then c.rank_num=MAX_RANK+1 end if b==g.ranklistConst.REBEL_REWARD then a.shuomingLab:setVisible(true)a.targetPnl:setVisible(
false)else a.shuomingLab:setVisible(false)a.targetPnl:setVisible(true)local d,e=RebelProxy:getRankRange(c.rank_num)local
f if d==1 then f=1 else f=d-1 end local h=g.databaseManager.rebelRankRewardReader:getRowById(f)a.targetRankLab:setText(h.rank[
2])if c.rank_num>MAX_RANK then a.myRankLab:setText(lang("rebel_16"))else a.myRankLab:setText(c.rank_num)end if e then a.myRewardPnl:setVisible(
false)a.myRewardOutLab:setVisible(true)else local i=g.databaseManager.rebelRankRewardReader:getRowById(d)if b==g.ranklistConst.REBEL_MAX_DAMAGE
then a.myRewardLab:setText(i.max_damage_rank_reward[1][3])else a.myRewardLab:setText(i.damage_rank_reward[1][3])end a.myRewardPnl:setVisible(
true)a.myRewardOutLab:setVisible(false)end if b==g.ranklistConst.REBEL_MAX_DAMAGE then a.targetRewardLab:setText(h.max_damage_rank_reward[
1][3])else a.targetRewardLab:setText(h.damage_rank_reward[1][3])end end end _B(_M,"createInstance",199)end)_R(
"game/modules/rebel/rankList/RebelRankListRewardItem",function(...)module(...,_SM
"ranklist.components.RanklistBaseContentCell",_PS)RanklistProxy=_RM"ranklist.RanklistProxy"function ctor(a,b)super.ctor(
a)a.rewardRank=a.contentPanel:getUIByName("Label_rewardRank")a.maxDamageReward=a.contentPanel:getUIByName(
"Label_rewardMaxDamage")a.damageReward=a.contentPanel:getUIByName("Label_rewardDamage")end function getContentPanel(a)
return g.baseJsonUI:new("UI_rankList_rebel_ranking")end function refreshContent(a)if a.contentIndex<4 then a.rewardRank:setVisible(
false)else a.rewardRank:setVisible(true)a.rankBgIcon:setVisible(false)end a.rankLabel:setText("")a.rewardRank:setText(
string.format("%d~%d",a.data.rank[1],a.data.rank[2]))a.maxDamageReward:setText(a.data.max_damage_rank_reward[1][3])a.damageReward:setText(
a.data.damage_rank_reward[1][3])end end)
