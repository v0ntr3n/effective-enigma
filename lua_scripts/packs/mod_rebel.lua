local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/rebel/EnRebelProxy",function(...) module(...,seeall("lib.Class"),_PS)
rebelProxy=_RM("rebel.RebelProxy"):ins()
_ins=nil
_B(_M,"ins",951)
function onFindRebel(a,b,c)rebelProxy:onFindRebel(b,c)end
function sweepRebel(a,b,c,d)return rebelProxy:sweepRebel(b,c,d)end
function checkRebelItem(a)return rebelProxy:checkRebelItem()end end)
_R("game/modules/rebel/RebelAllRebelRewardFindItem",function(...) module(...,_SM"rebel.RebelAllRebelRewardItem",_PS)
function getMainJson(a)return"UI_rebel_fetch_all_reward_item_find"end end)
_R("game/modules/rebel/RebelAllRebelRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new(a:getMainJson())
a:addChild(a.panel)
a.headPnl=a.panel:getUIByName("Panel_icon")
a.nameLab=a.panel:getUIByName("Label_name")
a.guildLab=a.panel:getUIByName("Label_guild")
a.rewardPnl=a.panel:getUIByName("Panel_reward")
a.rebelName=a.panel:getUIByName("Label_rebelName")
a.rebelLevel=a.panel:getUIByName("Label_rebelLevel")
end
_B(_M,"getMainJson",13)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.rebelReader:getRowById(b.tid)
a.rebelName:setText(d.name)
a.rebelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a.rebelLevel:setText(string.format(lang("rebel_13"),b.level))
local e=g.databaseManager.heroReader:getRowById(b.utid).init_quality
a.headImg=g.userHeadManager:failedGet(b.utid,60,60,e,b.dress_id)
a.headImg:setAnchorPoint(ccp(0,0))
a.headPnl:addNode(a.headImg)
a.nameLab:setText(b.uname)
if b.guild_name then
a.guildLab:setText(string.format("【%s】",b.guild_name))
else
a.guildLab:setText("")
end
for f,h in ipairs(b.reward)do
icon=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
icon:setPosition(ccp(100*(f-1),0))
a.rewardPnl:addChild(icon)
end
end
function clearData(a)
if a.headImg then
a.headImg:removeFromParentAndCleanup(true)
a.headImg=nil
end
end
_B(_M,"dispose",3078) end)
_R("game/modules/rebel/RebelAllRebelRewardKillItem",function(...) module(...,_SM"rebel.RebelAllRebelRewardItem",_PS)
function getMainJson(a)return"UI_rebel_fetch_all_reward_item_kill"end end)
_R("game/modules/rebel/RebelAllRebelRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
RebelProxy=_RM"rebel.RebelProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RebelAllRebelRewardFindItem=_RM"rebel.RebelAllRebelRewardFindItem"
RebelAllRebelRewardKillItem=_RM"rebel.RebelAllRebelRewardKillItem"
_B(_M,"ctor",3270)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_rebel_fetch_all_reward_panel")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_reward")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,ArenaDuelItem,200,10,1,730,0)
a.rewardLVA:regCellCreater(a.createListViewItem,a)
a.rewardLVA:resetData(a.rebelProxy._tmpData.allRebelReward)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_allRebelReward"]=
function()
a.rebelProxy:fetchAllRebelReward()
end
return b
end
function createTabSound(a)
local b={}
b["Button_allRebelReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createListViewItem(a,b,c)
local d
if c.type=="find"then
d=RebelAllRebelRewardFindItem
type=1
else
d=RebelAllRebelRewardKillItem
type=2
end
local e=a.rewardLVA:getCellByCellTypeFromPool("AllRebelRewardType_"..type)
if e~=nil then
return e
end
e=d:new()
e:setCellType("AllRebelRewardType_"..type)
return e
end
function getName(a)return g.panelNameConst.rebelAllRebelRewardPanel end
_B(_M,"clear",2254) end)
_R("game/modules/rebel/RebelAppearPanel",function(...) module(...,_SU"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"RES_PATH="rebel/"REBEL_SHOW_DOWN_ARMA="bosschuxianTX_down"REBEL_SHOW_UP_ARMA="bosschuxianTX_up"WARNING_ARMA="panjunbossTX_weixian"FRAMERATE=UIEffectUtil.FrameRate
_B(_M,"onMotionEnd",2)
function setInitData(a,b)a.initData=b a.playIds={}a.rebelData=g.databaseManager.rebelReader:getRowById(b.tid)end
function createTabEvent(a)local b={}b.Button_wait=function()a:close()if a.initData.backCb then a.initData.backCb()end end b.Button_go=function()a:close()g.moduleManager.close(g.panelNameConst.copySweepPanel)g.moduleManager.close(g.panelNameConst.copyInfo)g.moduleManager.open(g.sceneNameConst.rebelScene,nil,true)end return b end
function _getWordResConst(a)return{path="rebel/",name="panjunbossTX_zi"}end
function ctor(a,b,c)super.ctor(a,b)a:setInitData(c)a:run()end
_B(_M,"run",1560)
function initPanel(a)a.panel=g.baseJsonUI:new"UI_current_appear_panel"a:addWidget(a.panel)a:initComp()end
function initComp(a)a.waitBtn=a.panel:getUIByName"Button_wait"a.goBtn=a.panel:getUIByName"Button_go"a.shadowImg=a.panel:getUIByName"Image_shadow"a.blackBg=a.panel:getUIByName"Image_blackBarBg"a.waitBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.goBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a:addArmature()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function addArmature(a)local b=g.databaseManager.heroReader:getInfoById(a.rebelData.htid)a.armature=g.spineSpriteManager:getLihuiSprite(b.lh_id)a.armature:setScaleX(-1)a.armature:setPosition(ccp(0,0))a.shadowImg:addChild(a.armature,1)end
function createTabSound(a)local b={}b.Button_wait=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_go=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.rebelAppearPanel end
function clear(a)for b,c in ipairs(a.playIds)do AudioEngine.stopEffect(c)end a.armature:dispose()a:removeRes()super.clear(a)end
_B(_M,"loadRes",6492,"removeRes",6493,"initStartMotion",4333)
function runStartMotion(a)a.shadowImg:setVisible(true)a.blackBg:setVisible(true)a.waitBtn:setVisible(true)a.goBtn:setVisible(true)a:onMotionEnd()if true then return end end
function addWordArma(a)local b=a:_getWordResConst()a.wordArma=CCArmature:create(b.name)local c=a.wordArma:getAnimation()c:setMovementEventCallFunc(function(a,d)if tonumber(d)==1 then c:play(string.format("%s_changtai",b.name))end end)c:play(string.format("%s_dongtai",b.name))a.panel:addNode(a.wordArma)a.wordArma:setPosition(ccp(618,320))end end)
_R("game/modules/rebel/RebelCoinRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
RebelProxy=_RM"rebel.RebelProxy"
RebelData=g.mainData.rebelData
POS_CONST={60,66}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_rebel_reward_item")
a:addChild(a.panel)
a.bgImg=a.panel:getUIByName("Image_bg")
a.nameLab=a.panel:getUIByName("Label_name")
a.explainLab=a.panel:getUIByName("Label_explain")
a.getBtn=a.panel:getUIByName("Button_get")
a.gottenImg=a.panel:getUIByName("Image_gotten")
a.getBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.rebelProxy=RebelProxy:ins()
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=g.databaseManager.rebelRewardReader:getRowById(b[1])
local e=RebelData:getDRewardLevel()
local f=d.reward[e]
a.rewardIcon=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local h=g.priceIconFactory:getNameByTable(f)
local i=g.priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])
a.rewardIcon:setAnchorPoint(ccp(0.5,0.5))
a.rewardIcon:setPosition(ccp(POS_CONST[1],POS_CONST[2]))
a.bgImg:addChild(a.rewardIcon)
a.nameLab:setText(h)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i)))
if b[2]==1 then
a.gottenImg:setVisible(true)
a.getBtn:setVisible(false)
else
a.gottenImg:setVisible(false)
a.getBtn:setVisible(true)
if RebelData:canGetDamageReward(d.id)then
g.util:shader(a.getBtn,0,true)
a.getBtn:setTouchEnabled(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
else
g.util:shader(a.getBtn,1,true)
a.getBtn:setTouchEnabled(false)
end
end
a.explainLab:setText(string.format(d.condition,g.util.dealNumToWanStr(d.condition_number[e])))
end
function createTabEvent(a)
local b={}
b["Button_get"]=
function()
a.rebelProxy:getDamageReward(a.data[1],a.index)
end
return b
end
_B(_M,"createTabSound",1945,"clearData",3323)
function dispose(a)
if a.rewardIcon~=nil then
a.rewardIcon:removeFromParentAndCleanup(true)
a.rewardIcon=nil
end
super.dispose(a)
end end)
_R("game/modules/rebel/RebelCoinRewardPanel",function(...) module(...,_SU"BasePanel",_PS)RebelProxy=_RM"rebel.RebelProxy"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"RebelCoinRewardItem=_RM"rebel.RebelCoinRewardItem"RebelData=g.mainData.rebelData
_B(_M,"ctor",3270)
function initPanel(a)a.panel=g.baseJsonUI:new"UI_rebel_reward_panel"a:addWidget(a.panel)regNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD,a.onGetDamageReward,a)regNotification(g.noteConst.REBEL_REFRESH_REWARD_PANEL,a.onRefreshRewardPanel,a)a:initComp()a:setOutSideClose(true)end
function initComp(a)a.rewardProcess=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_reward")a.damageLab=a.panel:getUIByName"Label_damage"a.rewardProLab=a.panel:getUIByName"Label_progress"a.allDamageRewardBtn=a.panel:getUIByName"Button_allDamageReward"local b=a.panel:getUIByName"Label_lDamage"local c=b:getSize()local d=b:getPositionX()a.damageLab:setPositionX(d+c.width/2+10)local e=a.panel:getUIByName"ListView_reward"e:setDirection(SCROLLVIEW_DIR_VERTICAL)e:setTouchEnabled(true)e:setBounceEnabled(true)a.rewardLVA=ListViewWithBaseCellAdapter:new()a.rewardLVA:regUI(e,RebelCoinRewardItem,134,10,1,760,0)a:onRefreshRewardPanel()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b.Button_allDamageReward=function()a.rebelProxy:fetchAllDamageReward()end return b end
function createTabSound(a)local b={}b.Button_allDamageReward=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function onRefreshRewardPanel(a)a:onGetDamageReward()a.damageLab:setText(g.util.dealNumToWanStr(RebelData.damage))end
function onGetDamageReward(a,b)local c=RebelData.damageRewardData local d=#c local e=0 for f=1,d do if c[f][2]==1 then e=e+1 end end a.rewardProcess:setPercent(e/d*100)a.rewardProLab:setText(string.format("%d/%d",e,d))a.rewardLVA:resetData(RebelData.damageRewardData)a.rebelProxy._tmpData.enableOrders=RebelData:getEnableDamageRewardOrders()if false then a.allDamageRewardBtn:setVisible(false)else a.allDamageRewardBtn:setVisible(true)if#a.rebelProxy._tmpData.enableOrders>0 then g.util:shader(a.allDamageRewardBtn,0,true)a.allDamageRewardBtn:setTouchEnabled(true)else g.util:shader(a.allDamageRewardBtn,1,true)a.allDamageRewardBtn:setTouchEnabled(false)end end end
function getName(a)return g.panelNameConst.rebelCoinRewardPanel end
function clear(a)removeNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD,a)removeNotification(g.noteConst.REBEL_REFRESH_REWARD_PANEL,a)if a.rewardLVA then a.rewardLVA:dispose()end super.clear(a)end end)
_R("game/modules/rebel/RebelFetchRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
RebelProxy=_RM"rebel.RebelProxy"
MODE_REWARD=1
MODE_THANK=2
function ctor(a,b,c)
super.ctor(a,b)
a.order=c
a.rebelProxy=RebelProxy:ins()
a.initData=a.rebelProxy._mainData.rebel[c]
a:initPanel()
a:setOutSideClose(true)
end
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_rebel_fetch_reward_panel")
a:addWidget(a.panel)
regNotification(g.noteConst.REBEL_GET_FIND_REWARD,onGetFindReward,a)
regNotification(g.noteConst.REBEL_GET_KILL_REWARD,onGetKillReward,a)
regNotification(g.noteConst.REBEL_THANK_FRIEND,onThankFriend,a)
regNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN,refreshBothRewardBtn,a)
a:initComp()
end
function initComp(a)
local b=a.initData
local c=g.databaseManager.rebelReader:getRowById(b.tid)
a.finderHeadPnl=a.panel:getUIByName("Panel_icon_finder")
a.finderName=a.panel:getUIByName("Label_finderName")
a.finderGuild=a.panel:getUIByName("Label_finderGuild")
a.finderRewardPnl=a.panel:getUIByName("Panel_finderReward")
a.finderRewardBtn=a.panel:getUIByName("Button_getFinderReward")
a.killerHeadPnl=a.panel:getUIByName("Panel_icon_killer")
a.killerName=a.panel:getUIByName("Label_killerName")
a.killerGuild=a.panel:getUIByName("Label_killerGuild")
a.killerRewardPnl=a.panel:getUIByName("Panel_killerReward")
a.killerRewardBtn=a.panel:getUIByName("Button_getKillerReward")
a.thankFriendBtn=a.panel:getUIByName("Button_thankFriend")
a.bothRewardBtn=a.panel:getUIByName("Button_fetchBothReward")
local d=g.databaseManager.heroReader:getRowById(b.finder_utid).init_quality
a.finderHead=g.userHeadManager:failedGet(b.finder_utid,60,60,d,b.finder_dress_id)
a.finderHead:setAnchorPoint(ccp(0,0))
a.finderHeadPnl:addNode(a.finderHead)
a.finderName:setText(b.finder_uname)
if b.finder_guild_name then
a.finderGuild:setText(string.format("【%s】",b.finder_guild_name))
else
a.finderGuild:setText("")
end
local e=g.databaseManager.heroReader:getRowById(b.killer_utid).init_quality
a.killerHead=g.userHeadManager:failedGet(b.killer_utid,60,60,e,b.killer_dress_id)
a.killerHead:setAnchorPoint(ccp(0,0))
a.killerHeadPnl:addNode(a.killerHead)
a.killerName:setText(b.killer_uname)
if b.killer_guild_name then
a.killerGuild:setText(string.format("【%s】",b.killer_guild_name))
else
a.killerGuild:setText("")
end
if a.initData.killer_uid==g.mainData.userdata.uid and a.initData.kill_reward_time==0 then
a.mode=MODE_REWARD
a:onGetKillReward()
else
if b.can_thank==1 then
a.mode=MODE_THANK
a:onThankFriend()
else
a.mode=MODE_REWARD
a:onGetKillReward()
end
end
if a.mode==MODE_REWARD then
a.bThank=false
a.killerRewardBtn:setVisible(true)
a.thankFriendBtn:setVisible(false)
else
a.bFetchKill=false
a.killerRewardBtn:setVisible(false)
a.thankFriendBtn:setVisible(true)
end
a:onGetFindReward()
a:refreshBothRewardBtn()
local f
local h={}
for i,j in ipairs(c.find_reward)do
table.insert(h,j)
end
for k,l in ipairs(b.find_drop)do
table.insert(h,l)
end
for m,n in ipairs(h)do
f=g.priceIconFactory:createIconByTable(n,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
f:setPosition(ccp(100*(m-1),0))
a.finderRewardPnl:addChild(f)
end
for o,p in ipairs(c.kill_reward)do
f=g.priceIconFactory:createIconByTable(p,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
f:setPosition(ccp(100*(o-1),0))
a.killerRewardPnl:addChild(f)
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b=a.initData
local c=a.order
local d={}
d["Button_getFinderReward"]=
function()
a.rebelProxy:getFindReward(b.id,c)
end
d["Button_getKillerReward"]=
function()
a.rebelProxy:getKillReward(b.id,c)
end
d["Button_thankFriend"]=
function()
a.rebelProxy:thankFriend(b.id,c)
end
d["Button_fetchBothReward"]=
function()
local d={
bFetchFind=a.bFetchFind,
bFetchKill=a.bFetchKill,
bThank=a.bThank,
}
a.rebelProxy:sendFetchBothReward(b.id,c,d)
end
return d
end
function createTabSound(a)
local b={}
b["Button_getFinderReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_getKillerReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_thankFriend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fetchBothReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onGetFindReward(a)
if a.initData.finder_uid==g.mainData.userdata.uid and a.initData.find_reward_time==0 then
a.bFetchFind=true
a.finderRewardBtn:setTouchEnabled(true)
g.util:shader(a.finderRewardBtn,0,true)
else
a.bFetchFind=false
a.finderRewardBtn:setTouchEnabled(false)
g.util:shader(a.finderRewardBtn,1,true)
end
end
function onGetKillReward(a)
if a.initData.killer_uid==g.mainData.userdata.uid and a.initData.kill_reward_time==0 then
a.bFetchKill=true
a.killerRewardBtn:setTouchEnabled(true)
g.util:shader(a.killerRewardBtn,0,true)
else
a.bFetchKill=false
a.killerRewardBtn:setTouchEnabled(false)
g.util:shader(a.killerRewardBtn,1,true)
end
end
function onThankFriend(a)
if a.initData.thank_time==0 then
a.bThank=true
a.thankFriendBtn:setTouchEnabled(true)
g.util:shader(a.thankFriendBtn,0,true)
else
a.bThank=false
a.thankFriendBtn:setTouchEnabled(false)
g.util:shader(a.thankFriendBtn,1,true)
end
end
function refreshBothRewardBtn(a)
if a.bFetchFind or a.bFetchKill or a.bThank then
a.bothRewardBtn:setTouchEnabled(true)
g.util:shader(a.bothRewardBtn,0,true)
else
a.bothRewardBtn:setTouchEnabled(false)
g.util:shader(a.bothRewardBtn,1,true)
end
end
function clear(a)
if a.finderHead then
a.finderHead:removeFromParentAndCleanup(true)
a.finderHead=nil
end
if a.killerHead then
a.killerHead:removeFromParentAndCleanup(true)
a.killerHead=nil
end
removeNotification(g.noteConst.REBEL_GET_FIND_REWARD,a)
removeNotification(g.noteConst.REBEL_GET_KILL_REWARD,a)
removeNotification(g.noteConst.REBEL_THANK_FRIEND,a)
removeNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN,a)
super.clear(a)
end
function getName(a)return g.panelNameConst.rebelFetchRewardPanel end end)
_R("game/modules/rebel/RebelPropPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
RebelProxy=_RM"rebel.RebelProxy"
RebelData=g.mainData.rebelData
function ctor(a,b,c)
super.ctor(a,b)
a.order=c
a.rebelProxy=RebelProxy:ins()
a:initPanel()
a:setOutSideClose(true)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_rebel_prop_panel")
a:addWidget(a.panel)
regNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a.onRebelInfoUpdate,a)
regNotification(g.noteConst.REBEL_ATTACK_NUM_CHG,onAttackNumChg,a)
regNotification(g.noteConst.REBEL_SPECIAL_TIME_COST_CHG,onSpecialTimeCostChg,a)
a:initComp()
end
function initComp(a)
local b=a.rebelProxy._mainData.rebel[a.order]
local c=g.databaseManager.rebelReader:getRowById(b.tid)
a.titleLab=a.panel:getUIByName("Label_title")
a.platformImg=a.panel:getUIByName("Image_platform")
a.rebelPicture=a.panel:getUIByName("Image_rebelPicture")
a.levelLab=a.panel:getUIByName("Label_level")
a.attackNumLab=a.panel:getUIByName("Label_attackNum")
a.specialTime1Lab=a.panel:getUIByName("Label_specialTime1")
a.specialTime2Lab=a.panel:getUIByName("Label_specialTime2")
a.specialTime3Lab=a.panel:getUIByName("Label_specialTime3")
a.evolveLevelLab=a.panel:getUIByName("Label_evolveLevel")
a.multiDamageLab=a.panel:getUIByName("Label_multiDamage")
a.damage2p5TagImg=a.panel:getUIByName("Image_damage2p5Tag")
a.damage2p5Lab=a.panel:getUIByName("Label_damage2p5")
a.addBtn=a.panel:getUIByName("Button_add")
a.fleeLab=a.panel:getUIByName("Label_fleeTime")
a.hpProgress=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_hp"))
a.hpProLabel=a.panel:getUIByName("Label_progress")
a.fightBtn1=a.panel:getUIByName("Button_fight1")
a.fightCost1=a.panel:getUIByName("Label_cost1")
a.fightBtn2=a.panel:getUIByName("Button_fight2")
a.fightCost2=a.panel:getUIByName("Label_cost2")
g.util.addLabelStrokeHex(a.hpProLabel,"000000",1)
g.util.addLabelStrokeHex(a.damage2p5Lab,"940b00",1)
a.fightBtn1:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.fightBtn2:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)
a.playId=AudioEngine.playEffectByID(c.sound_id)
local d=CCScaleBy:create(1,1.06,1.06)
local e=d:reverse()
a.damage2p5TagImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(d,e)))
local f,h=a.rebelProxy:getEvolveLevelBuff()
a.evolveLevelLab:setText(string.format("%d",f))
a.multiDamageLab:setText(string.format("%.1f",h))
a.titleLab:setText(c.name)
a.titleLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))
a:addRebelPicture(c.picture_id)
a.fleeTimerLab=LessTimeLabelAdapter:new()
a.fleeTimerLab:regInfo(a.fleeLab)
a.levelLab:setText(b.level)
a:onAttackNumChg()
a:onRebelInfoUpdate()
a:onSpecialTimeCostChg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b=a.rebelProxy._mainData.rebel[a.order]
local c={}
c["Button_add"]=
function()
a.rebelProxy:openUseNumItemPanel()
end
c["Button_fight1"]=
function()
a.rebelProxy:attack(b.id,1,a.order)
end
c["Button_fight2"]=
function()
a.rebelProxy:attack(b.id,2,a.order)
end
return c
end
function createTabSound(a)
local b={}
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fight1"]=g.soundConst.SOUND_TX_UI_FUBEN
b["Button_fight2"]=g.soundConst.SOUND_TX_UI_FUBEN
return b
end
function onRebelInfoUpdate(a)
local b=a.rebelProxy._mainData.rebel[a.order]
local c=b.hp
local d=b.maxHp
if b.killer_uid~=0 then
a.fleeTimerLab:setLessTime(0)
else
a.fleeTimerLab:setLessTime(a.rebelProxy:getRebelRestTime(b.tid,b.begin_time))
end
a.hpProgress:setPercent(c/d*100)
a.hpProLabel:setText(string.format("%s/%s",g.util.dealNumToWanStr(c),g.util.dealNumToWanStr(d)))
end
function onAttackNumChg(a)
a.attackNumLab:setText(string.format("%d/%d",RebelData.atk_count,RebelData.maxNum))
a:refreshCostColor()
end
function onSpecialTimeCostChg(a)
local b=a.rebelProxy._mainData.specialTimeIndex
if b%2==0 then
a.fightCost2:setText(string.format("X%d",1))
local c=b/2
for d=1,3 do
if d==c then
a["specialTime"..d.."Lab"]:setScale(1.2)
a["specialTime"..d.."Lab"]:setColor(ccc3(0xff,0xc8,0x5c))
else
a["specialTime"..d.."Lab"]:setScale(1)
a["specialTime"..d.."Lab"]:setColor(ccc3(0xbf,0xa2,0x75))
end
end
else
a.fightCost2:setText(string.format("X%d",2))
for e=1,3 do
a["specialTime"..e.."Lab"]:setScale(1)
a["specialTime"..e.."Lab"]:setColor(ccc3(0xbf,0xa2,0x75))
end
end
a:refreshCostColor()
end
function clear(a)
AudioEngine.stopEffect(a.playId)
removeNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a)
removeNotification(g.noteConst.REBEL_ATTACK_NUM_CHG,a)
removeNotification(g.noteConst.REBEL_SPECIAL_TIME_COST_CHG,a)
if a.fleeTimerLab then
a.fleeTimerLab:dispose()
a.fleeTimerLab=nil
end
super.clear(a)
end
function getName(a)return g.panelNameConst.rebelPropPanel end
function addRebelPicture(a,b)
local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(b)
a.rebelPicture:loadTexture(c.url)
size=a.rebelPicture:getSize()
a.rebelPicture:setScaleX(c.scaleX)
a.rebelPicture:setScaleY(c.scaleY)
a.rebelPicture:setPosition(ccp(c.x,c.y))
if c.flip==2 then
a.rebelPicture:setFlipX(true)
else
a.rebelPicture:setFlipX(false)
end
if(c.anchorOffset)then
local d=ccp(c.anchorOffset[1]/size.width,c.anchorOffset[2]/size.height)
a.rebelPicture:setAnchorPoint(d)
end
end
function refreshCostColor(a)
local b=RebelData.atk_count
if a.rebelProxy._mainData.specialTimeIndex%2==0 then
if b<1 then
a.fightCost1:setColor(ccc3(0xF1,0x2f,0x0E))
a.fightCost2:setColor(ccc3(0xF1,0x2f,0x0E))
else
a.fightCost1:setColor(ccc3(0xFF,0xFF,0xFF))
a.fightCost2:setColor(ccc3(0xFF,0xFF,0xFF))
end
else
if b<2 then
a.fightCost2:setColor(ccc3(0xF1,0x2f,0x0E))
else
a.fightCost2:setColor(ccc3(0xFF,0xFF,0xFF))
end
if b<1 then
a.fightCost1:setColor(ccc3(0xF1,0x2f,0x0E))
else
a.fightCost1:setColor(ccc3(0xFF,0xFF,0xFF))
end
end
end end)
_R("game/modules/rebel/RebelProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)FightProxy=require"game.battle.fight.FightProxy":ins()TemplateItem=_RS"item.TemplateItem"CopyAccountDto=_RS"copy.CopyAccountDto"RebelData=g.mainData.rebelData CONFIG=RebelData.CONFIG _ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._tmpData={}a.bFirstInit=true a.canSweep=false a.first_share=false a.first_attack_other=false end
function essentialData(a)return{g.mainData.userdata,g.mainData.rebelData,g.mainData.bagData,g.mainData.shopAwakeData,g.mainData.heroFormationData}end
_B(_M,"_isModuleRequestRepeat",8)
function _moduleRequestMethodName(a)return g.netConst.CS_REBEL_ENTER_REBEL end
function parseData(a,b)a._mainData=b local c={}for d,e in pairs(a._mainData.rebel)do table.insert(c,e)e.hp=tonumber(e.hp)e.maxHp=tonumber(e.maxHp)end for f,h in ipairs(c)do h.finder_uid=h.uid h.finder_uname=a._mainData.extendInfo[tostring(h.uid)].uname h.finder_utid=a._mainData.extendInfo[tostring(h.uid)].utid h.finder_dress_id=a._mainData.extendInfo[tostring(h.uid)].dress_id h.finder_guild_name=a._mainData.extendInfo[tostring(h.uid)].guild_name h.killer_uid=h.killer if h.killer~=0 then h.killer_uname=a._mainData.extendInfo[tostring(h.killer)].uname h.killer_utid=a._mainData.extendInfo[tostring(h.killer)].utid h.killer_dress_id=a._mainData.extendInfo[tostring(h.killer)].dress_id h.killer_guild_name=a._mainData.extendInfo[tostring(h.killer)].guild_name end local i=h.va_reward h.find_drop=g.util:parseDropsToTable(i.find_drop)h.kill_drop=g.util:parseDropsToTable(i.kill_drop)h.va_reward=nil h.isReward=a:checkOneFKReward(h)end local j=function(a,b)if a.isReward==true and b.isReward==false then return true elseif a.isReward==false and b.isReward==true then return false else if a.id>b.id then return true else return false end end end table.sort(c,j)a._mainData.rebel=c local k=#a._mainData.rebel table.insert(a._mainData.rebel,1,{})if k<3 then local l=3-k for m=1,l do a._mainData.rebel[5-m]={}end end a:initSpecialCostTimeTimer()RebelData:setRebelNotice(false)a.isEntered=true if a.bFirstInit then RebelData._redPoint.FKReward:setLeafCheckCallback(function()return a:checkAllFKReward()end)a.bFirstInit=false end end
function openUseNumItemPanel(a)local b=CONFIG.atkNumItem if g.mainData.bagData:getNumByTempId(b)>0 then local c=function(b)a:buyAtkNum(b)end g.moduleManager.open(g.panelNameConst.baseItemBatchUsePanel,{data=b,cb=c,initNum=1})else local d,e e=g.localDataManager:getNumber(g.localDataConst.rebelAutoUse)if e then if e==1 then d=true else d=false end else d=false end local f=function(b,c)if c then g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,1)a:buyAtkNum(b)else g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,0)end end g.moduleManager.open(g.panelNameConst.buyItemBatchUsePanel,{id=b,callback=f,isFlag=d})end end
function sweepRebel(a,b,c,d)local e=2 if not a.canSweep then return 0 end local f=g.databaseManager.rebelConfigReader:getRowById(1)local h=true local i=RebelData.self_rebel local j=i.id local k=g.databaseManager.rebelReader:getRowById(i.tid)local l=0 if a:getSpecialTimeTableIndex()%2==0 then if RebelData.atk_count<1 then h=false end l=1 else if RebelData.atk_count<2 then h=false end l=2 end local m=g.timeManager:getServerTime()if g.mainData.bagData:bagIsFullByBagTb(f.use_bag_ids)then g.alertSuspend:showAlert(lang"rebel_1")return-1 elseif(m-i.begin_time)>k.time then i.isFlee=true g.alertSuspend:showAlert(lang"rebel_2")return-1 elseif not h then if c then local n=CONFIG.atkNumItem local o=g.mainData.bagData:getNumByTempId(n)if o<l then g.alertSuspend:showAlert(lang"translate_1503")return-1 else local p=l-RebelData.atk_count local q=a:sweepSpendItem(p,function()if d and(not a:checkCanShare())then d=false end g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,function(c,d)a:onQuickAttack(c,e,b)end,{j,e,d})end)return q end else g.alertSuspend:showAlert(lang"translate_1202")return-1 end else g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,function(c,d)a:onQuickAttack(c,e,b)end,{j,e,d})return 1 end end
function sweepSpendItem(a,b,c)if not b or b<=0 then return-1 end g.network:sendMsg(g.netConst.CS_REBEL_BUY_ATK_NUM,function(a,d)RebelData:setAtkCount(RebelData.atk_count+b)RebelData.use_count=RebelData.use_count+b RebelData:onShopRedPointChg()g.tipsManager:showTextTips(string.format(lang"translate_1504",b))if c then c()end end,{b})return 1 end
function checkRebelItem(a)local b=true if a:getSpecialTimeTableIndex()%2==0 then if RebelData.atk_count<1 then b=false end else if RebelData.atk_count<2 then b=false end end if b then return true end local c=CONFIG.atkNumItem if g.mainData.bagData:getNumByTempId(c)>0 then return true end local d,e e=g.localDataManager:getNumber(g.localDataConst.rebelAutoUse)if e then if e==1 then d=true else d=false end else d=false end local f=function(b,c)if c then g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,1)a:buyAtkNum(b)else g.localDataManager:setNumber(g.localDataConst.rebelAutoUse,0)end end g.moduleManager.open(g.panelNameConst.buyItemBatchUsePanel,{id=c,callback=f,isFlag=d})end
function onQuickAttack(a,b,c,d)local e=RebelData.self_rebel local f=g.databaseManager.rebelReader:getRowById(e.tid)local h=b.rebel e.killer_uid=h.killer e.hp=tonumber(h.hp)e.atk_count=h.atk_count e.die_time=h.die_time local i={}if e.killer_uid~=0 then a.canSweep=false e.killer_uname=g.mainData.userdata.uname e.killer_utid=g.mainData.userdata.utid e.killer_dress_id=g.mainData.userdata.dress_id e.killer_guild_name=g.mainData.legionData:getGuildName()g.rewardManager:addRewardsByFixTb(e.kill_drop,false)i=e.kill_drop end if b.festivalDrop then i=g.util:mergeTable(i,g.util:parseDropsToTable(b.festivalDrop))end if b.eggDrop then i=g.util:mergeTable(i,g.util:parseDropsToTable(b.eggDrop))end if b.cakeDrop then i=g.util:mergeTable(i,g.util:parseDropsToTable(b.cakeDrop))end RebelData:setAtkCount(RebelData.atk_count-b.cost_count)local j=1 if c==2 then j=f.reward_full end local k=j*(f.reward_base[1][3]+f.reward_growUp[1][3]*e.level)g.mainData.userdata.rebel_coin=g.mainData.userdata.rebel_coin+k if b.damage>RebelData.max_damage then RebelData.max_damage=b.damage end RebelData.damage=RebelData.damage+b.damage RebelData._redPoint.damageReward:clearState()local l=clone(f.reward_base,true)l[1][3]=k local m=g.util:mergeTable(l,i)d{rewards=m}end
function attack(a,b,c,d)local e=g.databaseManager.rebelConfigReader:getRowById(1)local f=true local h=a._mainData.rebel[d]local i=g.databaseManager.rebelReader:getRowById(h.tid)if a._mainData.specialTimeIndex%2==0 then if RebelData.atk_count<1 then f=false end else if c==1 and RebelData.atk_count<1 then f=false elseif c==2 and RebelData.atk_count<2 then f=false end end local j=g.timeManager:getServerTime()if not f then a:openUseNumItemPanel()elseif g.mainData.bagData:bagIsFullByBagTb(e.use_bag_ids)then g.alertSuspend:showAlert(lang"rebel_1")elseif(j-h.begin_time)>i.time then h.isFlee=true g.alertSuspend:showAlert(lang"rebel_2")else local k,l=a:getEvolveLevelBuff()local m if c==1 then m=1 else m=2.5 end g.network:sendMsg(g.netConst.CS_REBEL_ATTACK,function(b,e)a:onAttack(b,c,d,{eLevelSum=k,eLevelBuff=l,sAttackBuff=m})end,{b,c})end end
function getDamageReward(a,b,c)tData=g.databaseManager.rebelRewardReader:getRowById(b)local d=RebelData:getDRewardLevel()if g.util:checkBagsFullByRewards{tData.reward[d]}then return end if not RebelData:canGetDamageReward(b)then g.alertSuspend:showAlert(lang"rebel_3")else g.network:sendMsg(g.netConst.CS_REBEL_GET_DAMAGE_REWARD,function(d,e)a:onGetDamageReward(d,b,c)end,{b})end end
function getFindReward(a,b,c)local d=a._mainData.rebel[c]local e=g.databaseManager.rebelReader:getRowById(d.tid)local f=g.util:mergeTable(d.find_drop,e.find_reward)if g.util:checkBagsFullByRewards(f)then return end g.network:sendMsg(g.netConst.CS_REBEL_GET_FIND_REWARD,function(b,d)a:onGetFindReward(b,c)end,{b})end
function getKillReward(a,b,c)local d=a._mainData.rebel[c]local e=g.databaseManager.rebelReader:getRowById(d.tid)if g.util:checkBagsFullByRewards(e.kill_reward)then return end g.network:sendMsg(g.netConst.CS_REBEL_GET_KILL_REWARD,function(b,d)a:onGetKillReward(b,c)end,{b})end
function thankFriend(a,b,c)local d=a._mainData.rebel[c]local e=g.databaseManager.rebelReader:getRowById(d.tid)if g.util:checkBagsFullByRewards(e.thanks_reward)then return end g.network:sendMsg(g.netConst.CS_REBEL_THANK_FRIEND,function(b,d)a:onThankFriend(b,c)end,{b})end
function sendFetchBothReward(a,b,c,d)local e=a._mainData.rebel[c]local f=g.databaseManager.rebelReader:getRowById(e.tid)local h=g.util:mergeTable(g.util:mergeTable(g.util:mergeTable(e.find_drop,f.find_reward),f.kill_reward),f.thanks_reward)if g.util:checkBagsFullByRewards(h)then return end g.network:sendMsg(g.netConst.CS_REBEL_FETCH_BOTH_REWARD,function(b,e)a:onFetchBothReward(b,c,d)end,{b})end
function share(a,b,c)g.network:sendMsg(g.netConst.CS_REBEL_SHARE,function(b,d)a:onShare(b,c)end,{b})end
function buyAtkNum(a,b)if not b then end g.network:sendMsg(g.netConst.CS_REBEL_BUY_ATK_NUM,function(c,d)a:onBuyAtkNum(c,b)end,{b})end
function _seqFetchAllDamageReward(a,b)local c=clone(a._tmpData.enableOrders or{},true)if#c==0 then return end a._isFetchingAllDamage=true local d={}for e,f in ipairs(c)do if RebelData.damageRewardData[f]and RebelData.damageRewardData[f][2]==0 then table.insert(d,RebelData.damageRewardData[f][1])end end local h=1 local i=false local function j()if h>#d then a._isFetchingAllDamage=false if i then a:onFetchAllDamageReward("ok",b)end return end local c=d[h]h=h+1 g.network:sendMsg(g.netConst.CS_REBEL_GET_DAMAGE_REWARD,function(a)if a=="ok"then i=true end j()end,{c},true)end j()end
function fetchAllDamageReward(a)if a._isFetchingAllDamage then return end if not a._tmpData.enableOrders or#a._tmpData.enableOrders==0 then return end local b=RebelData:getDRewardLevel()local c={}local d for e,f in ipairs(a._tmpData.enableOrders)do d=RebelData.damageRewardData[f][1]tData=g.databaseManager.rebelRewardReader:getRowById(d)table.insert(c,tData.reward[b])end c=g.util:mergeRewards(c)if g.util:checkBagsFullByRewards(c)then g.alertSuspend:showAlert(lang"rebel_1")return end local h=g.databaseManager.rebelConfigReader:getRowById(1)local i=(h and h.quick_damage_reward_level)or 65 if g.mainData.userdata.level<i then a:_seqFetchAllDamageReward(c)return end a._isFetchingAllDamage=true g.network:sendMsg(g.netConst.CS_REBEL_GET_ALL_DAMAGE_REWARD,function(b,d)a._isFetchingAllDamage=false if b=="ok"then a:onFetchAllDamageReward(b,c)else a:_seqFetchAllDamageReward(c)end end,{})end
function _seqFetchAllRebelReward(a,b)local c=a._tmpData.involveRebelIndex or{}if#c==0 then return end a._isFetchingAllRebel=true local d=g.mainData.userdata.uid local e={}for f,h in ipairs(c)do local i=a._mainData and a._mainData.rebel and a._mainData.rebel[h]if i and i.id then local j=(i.finder_uid==d and i.find_reward_time==0)local k=(i.killer_uid==d and i.kill_reward_time==0)local l=(i.can_thank==1 and i.thank_time==0)if j and(k or l)then table.insert(e,{cmd=g.netConst.CS_REBEL_FETCH_BOTH_REWARD,id=i.id})else if j then table.insert(e,{cmd=g.netConst.CS_REBEL_GET_FIND_REWARD,id=i.id})end if k then table.insert(e,{cmd=g.netConst.CS_REBEL_GET_KILL_REWARD,id=i.id})end end end end local m=1 local n=false local function o()if m>#e then a._isFetchingAllRebel=false if n then a:onFetchAllRebelReward("ok",b)else g.moduleManager.close(g.panelNameConst.rebelAllRebelRewardPanel)end return end local c=e[m]m=m+1 g.network:sendMsg(c.cmd,function(a)if a=="ok"then n=true end o()end,{c.id},true)end o()end
function fetchAllRebelReward(a)if a._isFetchingAllRebel then return end local b={}for c,d in ipairs(a._tmpData.allRebelReward)do b=g.util:mergeTable(b,d.reward)end b=g.util:mergeRewards(b)if g.util:checkBagsFullByRewards(b)then g.alertSuspend:showAlert(lang"rebel_1")return end local e=a._tmpData.involveRebelIndex local f={}for h=1,#e do table.insert(f,a._mainData.rebel[e[h]].id)end local i=g.databaseManager.rebelConfigReader:getRowById(1)local j=(i and i.quick_chest_reward_level)or 65 if g.mainData.userdata.level<j then a:_seqFetchAllRebelReward(b)return end a._isFetchingAllRebel=true g.network:sendMsg(g.netConst.CS_REBEL_GET_ALL_REBEL_REWARD,function(c,d)a._isFetchingAllRebel=false if c=="ok"then a:onFetchAllRebelReward(c,b)else a:_seqFetchAllRebelReward(b)end end,{f})end
function checkCanShare(a)local b=g.databaseManager.rebelConfigReader:getRowById(1).share_times if RebelData.share_times<b then return true else return false end end
function onGetDamageReward(a,b,c,d)tData=g.databaseManager.rebelRewardReader:getRowById(c)local e=RebelData:getDRewardLevel()g.rewardListInfoManager:showInfo{tData.reward[e]}g.rewardManager:addRewardsByFixTb({tData.reward[e]},false)RebelData.damageRewardData[d][2]=1 RebelData:rewardDataSort()RebelData._redPoint.damageReward:clearState()sendNotification(g.noteConst.REBEL_GET_DAMAGE_REWARD,c)sendNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP)end
function onGetFindReward(a,b,c)local d=a._mainData.rebel[c]local e=g.databaseManager.rebelReader:getRowById(d.tid)local f local h=g.mainData.userdata.uid d.find_reward_time=g.timeManager:getServerTime()local i={}for j,k in ipairs(e.find_reward)do table.insert(i,k)end for l,m in ipairs(d.find_drop)do table.insert(i,m)end g.rewardManager:addRewardsByFixTb(i,false)if d.killer_uid==h and d.kill_reward_time==0 then f=false elseif d.can_thank==1 and d.thank_time==0 then f=false else f=true a:removeRebelTable(c)end g.rewardListInfoManager:showInfo(i)sendNotification(g.noteConst.REBEL_GET_FIND_REWARD,c)sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)end
function onGetKillReward(a,b,c)local d=a._mainData.rebel[c]local e=g.databaseManager.rebelReader:getRowById(d.tid)local f local h=g.mainData.userdata.uid d.kill_reward_time=g.timeManager:getServerTime()g.rewardManager:addRewardsByFixTb(e.kill_reward,false)if d.finder_uid==h and d.find_reward_time==0 then f=false else f=true a:removeRebelTable(c)end g.rewardListInfoManager:showInfo(e.kill_reward)sendNotification(g.noteConst.REBEL_GET_KILL_REWARD,c)sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)end
function onThankFriend(a,b,c)local d=a._mainData.rebel[c]local e d.thank_time=g.timeManager:getServerTime()if d.find_reward_time==0 then e=false else e=true a:removeRebelTable(c)end g.alertSuspend:showAlert(lang"rebel_9")sendNotification(g.noteConst.REBEL_THANK_FRIEND,c)sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)end
function onFetchBothReward(a,b,c,d)local e=a._mainData.rebel[c]local f=g.databaseManager.rebelReader:getRowById(e.tid)local h=g.mainData.userdata.uid local i=g.timeManager:getServerTime()local j={}if d.bFetchFind then e.find_reward_time=i for k,l in ipairs(f.find_reward)do table.insert(j,l)end for m,n in ipairs(e.find_drop)do table.insert(j,n)end end if d.bFetchKill then e.kill_reward_time=i for o,p in ipairs(f.kill_reward)do table.insert(j,p)end end if d.bThank then e.thank_time=i end g.rewardManager:addRewardsByFixTb(j,false)if d.bFetchFind or d.bFetchKill then g.rewardListInfoManager:showInfo(j)else g.alertSuspend:showAlert(lang"rebel_10")end a:removeRebelTable(c)if d.bFetchFind then sendNotification(g.noteConst.REBEL_GET_FIND_REWARD,c)end if d.bFetchKill then sendNotification(g.noteConst.REBEL_GET_KILL_REWARD,c)end if d.bThank then sendNotification(g.noteConst.REBEL_THANK_FRIEND,c)end sendNotification(g.noteConst.REBEL_REFRESH_BOTH_REWARD_BTN)end
function onShare(a,b,c)a._mainData.rebel[c].is_share=1 RebelData.share_times=RebelData.share_times+1 g.alertSuspend:showAlert(lang"rebel_11")end
function onBuyAtkNum(a,b,c)g.moduleManager.close(g.panelNameConst.baseItemBatchUsePanel)RebelData:setAtkCount(RebelData.atk_count+c)RebelData.use_count=RebelData.use_count+c g.alertSuspend:showAlert(lang"rebel_12",nil,1)RebelData:onShopRedPointChg()end
function leaveRebel(a)g.timerManager:removeTimer(a._specialTimeTimer)a._specialTimeTimer=nil a.isEntered=false RebelData._redPoint.FKReward:clearState()g.moduleManager.backScene()end
function onFindRebel(a,b,c)if b and b.id then if c==true then a.canSweep=true end local d=RebelData:processMyRebel(b)RebelData:setSelfRebel(clone(d,true))if a.isEntered then local e=a:getTrueRebelNum()if e<3 then a._mainData.rebel[e+2]=d else table.insert(a._mainData.rebel,d)end sendNotification(g.noteConst.REBEL_ADD_REBEL)end else if c==true then a.canSweep=false end end end
function openAllRebelRewardPanel(a)local b={}local c={}local d=g.mainData.userdata.uid local e=false for f,h in ipairs(a._mainData.rebel)do if h.id then local i=g.databaseManager.rebelReader:getRowById(h.tid)if h.killer_uid~=0 then if h.finder_uid==g.mainData.userdata.uid and h.find_reward_time==0 then local j=g.util:mergeTable(h.find_drop,i.find_reward)local k={type="find",utid=h.finder_utid,dress_id=h.finder_dress_id,uname=h.finder_uname,guild_name=h.finder_guild_name,tid=h.tid,level=h.level,reward=j}table.insert(b,k)end if h.killer_uid==g.mainData.userdata.uid and h.kill_reward_time==0 then local l=g.util:mergeTable(h.find_drop,i.find_reward)local m={type="kill",utid=h.killer_utid,dress_id=h.killer_dress_id,uname=h.killer_uname,guild_name=h.killer_guild_name,tid=h.tid,level=h.level,reward=i.kill_reward or i.find_reward}table.insert(b,m)end table.insert(c,f)end end end a._tmpData.allRebelReward=b a._tmpData.involveRebelIndex=c g.moduleManager.open(g.panelNameConst.rebelAllRebelRewardPanel)end
function getSpecialTimeTableIndex(a)local b=os.date("*t",g.timeManager:getServerTime())local c=CONFIG.specialTime for d,e in ipairs(c)do if b.hour<e then return d end end return 1 end
function getRebelRestTime(a,b,c)local d=g.timeManager:getServerTime()local e=g.databaseManager.rebelReader:getRowById(b)return c+e.time-d end
function initSpecialCostTimeTimer(a)local b a._mainData.specialTimeIndex=a:getSpecialTimeTableIndex()b=CONFIG.specialTime[a._mainData.specialTimeIndex]local c=g.timeManager local d=c:getServerTime()local e=os.date("*t",d)local f={year=e.year,month=e.month,day=e.day,hour=b,min=0}specialTime=os.time(f)if specialTime<=d then specialTime=specialTime+3600*24 end a._specialTimeTimer=g.timerManager:addTimer(specialTime-d,nil,onSpecialCostTime,1,nil,a)end
function onSpecialCostTime(a)local b g.timerManager:removeTimer(a._specialTimeTimer)local c=CONFIG.specialTime local d=(a._mainData.specialTimeIndex)%(#c)+1 a._mainData.specialTimeIndex=d if d==1 then b=24+c[d]-c[#c]else b=c[d]-c[d-1]end sendNotification(g.noteConst.REBEL_SPECIAL_TIME_COST_CHG)a._specialTimeTimer=g.timerManager:addTimer(b*3600,nil,onSpecialCostTime,1,nil,a)end
function getTrueRebelNum(a)local b=0 for c,d in ipairs(a:getRebelDatas())do if d.id then b=b+1 end end return b end
function removeRebelTable(a,b)local c=false table.remove(a._mainData.rebel,b)if#a._mainData.rebel==3 then table.insert(a._mainData.rebel,{})c=true end sendNotification(g.noteConst.REBEL_REMOVE_REBEL,{order=b,bAdd=c})end
function checkOneFKReward(a,b)local c=g.mainData.userdata.uid if b.killer_uid~=0 and(b.finder_uid==c or b.killer_uid==c)then return true else return false end end
function checkAllFKReward(a)for b,c in ipairs(a._mainData.rebel)do if c.id then if a:checkOneFKReward(c)==true then return true end end end return false end
function getEvolveLevelBuff(a)local b=g.mainData.heroFormationData:getAllHeroInfo()local c=0 for d,e in ipairs(b)do c=c+e.evolve_level end local f=g.databaseManager.rebelConfigReader:getRowById(1)local h=f.improve[1][2]/10000 return c,(1+h*c)end
function getRankRange(a,b)local c=g.databaseManager.rebelRankRewardReader:getAllIds()if b==-1 or b==0 then return#c+1,true end local d=false local e=0 for f,h in ipairs(c)do local i=g.databaseManager.rebelRankRewardReader:getRowById(h)if b>=i.rank[1]and b<=i.rank[2]then e=f break end end if e==0 then e=#c+1 d=true end return e,d end
function checkHaveRebelReward(a,b)local c=g.mainData.userdata.uid local d=false if b.killer_uid~=0 then if b.finder_uid==c or b.killer_uid==c then d=true end end return d end
function getRebelDatas(a)local b={}local c=false for d,e in ipairs(a._mainData.rebel)do if a:checkCanAttackOther()or a.first_attack_other==false then table.insert(b,e)else if e.finder_uid==g.mainData.userdata.uid then table.insert(b,e)c=true end end end if c then a:sortRebel(b)end return b end
function sortRebel(a,b)local c=#b table.insert(b,1,{})if c<3 then local d=3-c for e=1,d do b[5-e]={}end end end
local n=ctor
function ctor(a,...)if n then n(a,...)end if a._skipFightScene==nil then a._skipFightScene=(_G.__GLOBAL_ZERO_SCENE_SKIP~=false)end if a._autoRebel==nil then a._autoRebel=false end end
_B(_M,"isSkipFightScene",2730)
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
if not _patchedRecheck5RebelProxyV1 then _patchedRecheck5RebelProxyV1=true local h=parseData function parseData(a,b)b=type(b)=="table"and b or{}b.rebel=type(b.rebel)=="table"and b.rebel or{}b.extendInfo=type(b.extendInfo)=="table"and b.extendInfo or{}b.max_damage_rank=tonumber(b.max_damage_rank)or-1 b.damage_rank=tonumber(b.damage_rank)or-1 b.specialTimeIndex=tonumber(b.specialTimeIndex)or 1 for c,d in pairs(b.rebel)do if type(d)=="table"then local e=tostring(d.uid or 0)b.extendInfo[e]=b.extendInfo[e]or{uname="",utid=1,dress_id=1,guild_name=""}if d.killer and d.killer~=0 then local f=tostring(d.killer)b.extendInfo[f]=b.extendInfo[f]or{uname="",utid=1,dress_id=1,guild_name=""}end d.va_reward=type(d.va_reward)=="table"and d.va_reward or{find_drop={},kill_drop={}}end end if RebelData and not RebelData._redPoint then a.bFirstInit=false end local g,i=pcall(h,a,b)if not a._mainData or type(a._mainData.rebel)~="table"then a._mainData={rebel={{},{},{},{}},extendInfo={},max_damage_rank=-1,damage_rank=-1,specialTimeIndex=1}end if g then return i end end function checkCanAttackOther(a)local b=g.databaseManager and g.databaseManager.rebelConfigReader and g.databaseManager.rebelConfigReader:getRowById(1)local c=tonumber(b and b.attack_share_times)or 0 local d=tonumber(RebelData and RebelData.attack_other_times)or 0 return d<c end local b=getRebelDatas if b then function getRebelDatas(a)a._mainData=a._mainData or{rebel={{},{},{},{}},extendInfo={},max_damage_rank=-1,damage_rank=-1,specialTimeIndex=1}a._mainData.rebel=type(a._mainData.rebel)=="table"and a._mainData.rebel or{}return b(a)end end end end end,true)
_R("game/modules/rebel/RebelRankUpUI",function(...) module(...,seeall"lib.Class",_PS)POS_CONST={{{-174,-30}},{{-174,0},{-174,-60}}}UIEffectUtil=require"ui.UIEffectUtil"
function ctor(a,b)super.ctor(a,options)a.initData=b a:initPanel()end
function initPanel(a)a.panel=g.baseJsonUI:new"UI_rebel_rank_up"g.layerManager.alertLayer:addChild(a.panel,99)a:initComp()end
function initComp(a)a.bgImg=a.panel:getUIByName"Image_bg"a.maxDmgPnl=a.panel:getUIByName"Panel_lMaxDamage"a.maxDmgRankLabel=a.panel:getUIByName"Label_rank_maxDamage"a.maxDmgRankUpLabel=a.panel:getUIByName"Label_rank_maxDamage_up"a.dmgPnl=a.panel:getUIByName"Panel_lDamage"a.dmgRankLabel=a.panel:getUIByName"Label_rank_damage"a.dmgRankUpLabel=a.panel:getUIByName"Label_rank_damage_up"a.maxDmgPnl:setVisible(false)a.dmgPnl:setVisible(false)local b={}local c=a.initData if c.newMaxDmgRank~=-1 then if c.newMaxDmgRank<c.oldMaxDmgRank or c.oldMaxDmgRank==-1 then a.maxDmgRankLabel:setText(c.newMaxDmgRank)a.maxDmgRankUpLabel:setText(c.oldMaxDmgRank-c.newMaxDmgRank)a.maxDmgPnl:setVisible(true)table.insert(b,a.maxDmgPnl)end end if c.newDmgRank~=-1 then if c.newDmgRank<c.oldDmgRank or c.oldDmgRank==-1 then a.dmgRankLabel:setText(c.newDmgRank)a.dmgRankUpLabel:setText(c.oldDmgRank-c.newDmgRank)a.dmgPnl:setVisible(true)table.insert(b,a.dmgPnl)end end local d=#b for e=1,d do local f=POS_CONST[d][e]b[e]:setPosition(ccp(f[1],f[2]))end a:startMotion()end
function startMotion(a)AudioEngine.playEffectByID(g.soundConst.SOUND_REBEL_RANK_UP)UIEffectUtil:playFadeInAndMoveBy(a.bgImg,0,20,0,200)UIEffectUtil:playFadeOutAndMoveBy(a.bgImg,120,140,0,200)callback=function()a.panel:removeFromParentAndCleanup(true)end g.util:performWithDelay(a.panel,callback,1.2)end
_B(_M,"clear",221) end)
_R("game/modules/rebel/RebelRebelItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
RebelProxy=_RM"rebel.RebelProxy"
POS_CONST={x=0,y={150,300}}
REBEL_CHEST_ARM_TB={type=g.modelConst.MT_NORMALEFFECT,motion_id="jianglidonghuaTX",path="main/"}
function ctor(a,b)
super.ctor(a,b)
a.RebelProxy=RebelProxy:ins()
a.panel=g.baseJsonUI:new("UI_rebel_rebel_item")
a:addChild(a.panel)
a.rebelComp=g.baseJsonUI:new("UI_rebel_rebel_comp")
a:addChild(a.rebelComp)
a.chestPnl=a.rebelComp:getUIByName("Panel_chest")
a.modulePnl=a.rebelComp:getUIByName("Panel_module")
a.fleeImg=a.rebelComp:getUIByName("Image_flee")
a.defeatImg=a.rebelComp:getUIByName("Image_defeat")
a.nameLab=a.rebelComp:getUIByName("Label_name")
a.levelLab=a.rebelComp:getUIByName("Label_level")
a.finderLab=a.rebelComp:getUIByName("Label_finder")
a.attackNumLab=a.rebelComp:getUIByName("Label_attacker_num")
a.hpProgress=ProgressBarWithUI:new(a.rebelComp:getUIByName("ProgressBar_hp"))
g.util.addLabelStrokeHex(a.nameLab,"261717",1)
g.util.addLabelStrokeHex(a.attackNumLab,"261717",1)
g.util.addLabelStrokeHex(a.levelLab,"261717",1)
a.rebelProxy=RebelProxy:ins()
end
function setData(a,b,c)
super.setData(a,b,c)
if not b.id then
a.rebelComp:setVisible(false)
return
else
a.rebelComp:setVisible(true)
end
local d=g.databaseManager.rebelReader:getRowById(b.tid)
a.rebelComp:setPosition(ccp(POS_CONST.x,POS_CONST.y[c%2+1]))
a.nameLab:setText(d.name)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a.levelLab:setText(string.format(lang("rebel_13"),b.level))
a.finderLab:setText(string.format(lang("rebel_14"),b.finder_uname))
a.attackNumLab:setText(string.format(lang("rebel_15"),b.atk_count))
local e=g.databaseManager.heroReader:getInfoById(d.htid)
a:addRebelArmature(e.motion_id)
a.hpProgress:setPercent(b.hp/b.maxHp*100)
local f=true
local h=false
local i=g.mainData.userdata.uid
if b.killer_uid~=0 then
a.defeatImg:setVisible(true)
a.fleeImg:setVisible(false)
f=false
if b.finder_uid==i or b.killer_uid==i then
a:addChestArma()
h=true
end
else
a.defeatImg:setVisible(false)
if a.rebelProxy:getRebelRestTime(b.tid,b.begin_time)>=0 then
a.fleeImg:setVisible(false)
else
a.fleeImg:setVisible(true)
f=false
end
end
a.rebelComp:setTouchEnabled(f)
a.rebelComp:addTouchEventListener(
function(d,e)
if e==TOUCH_EVENT_ENDED then
if a.RebelProxy:checkCanAttackOther()or b.finder_uid==g.mainData.userdata.uid then
g.moduleManager.open(g.panelNameConst.rebelPropPanel,c)
else
a.RebelProxy.first_attack_other=true
g.alertSuspend:showAlert(lang("translate_2060"))
sendNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE)
end
end
end
)
a.chestPnl:setTouchEnabled(h)
a.chestPnl:addTouchEventListener(
function(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif b==TOUCH_EVENT_ENDED then
g.moduleManager.open(g.panelNameConst.rebelFetchRewardPanel,c)
end
end
)
end
function addRebelArmature(a,b)
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a.rebelArma=g.actionDisplayManager:getActionSprite(c)
a.rebelArma:setPosition(ccp(100,80))
a.modulePnl:addNode(a.rebelArma)
if a.data.killer_uid~=0 then
a.rebelArma:setGray()
a.rebelArma:stop()
end
end
function addChestArma(a)
a.chestArma=g.actionDisplayManager:getActionSprite(REBEL_CHEST_ARM_TB)
a.chestPnl:addNode(a.chestArma)
a.chestArma:setAnchorPoint(ccp(0,0))
a.chestArma:play()
end
function clearData(a)
if a.chestArma~=nil then
a.chestArma:dispose()
a.chestArma:removeFromParentAndCleanup(true)
a.chestArma=nil
end
if a.rebelArma~=nil then
a.rebelArma:dispose()
a.rebelArma:removeFromParentAndCleanup(true)
a.rebelArma=nil
end
super.clearData(a)
end
function dispose(a)
if a.chestArma~=nil then
a.chestArma:dispose()
a.chestArma=nil
end
if a.rebelArma~=nil then
a.rebelArma:dispose()
a.rebelArma:removeFromParentAndCleanup(true)
a.rebelArma=nil
end
super.dispose(a)
end end)
_R("game/modules/rebel/RebelScene",function()return function(...) module(...,_SU"BaseScene",_PS)RebelProxy=_RM"rebel.RebelProxy"BarrageProxy=_RM("barrage.BarrageProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"BroadcastView=_RM"main.broadcast.BroadcastView"RebelRebelItem=_RM"rebel.RebelRebelItem"RebelData=g.mainData.rebelData Counter=_RS"counter.Counter"LihuiOffsetSprite=require"ui.lihui.LihuiOffsetSprite"UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate MAX_RANK=2000 CONFIG={introPictureId=1000}
function ctor(a,b)super.ctor(a,options)a.rebelProxy=RebelProxy:ins()a.counter=Counter:new()a.counter:init(2,function()a:setDataToUI()end)a.rebelProxy:checkDataAvialable(function(...)a.counter:getReady()end)a:initUI()end
function initUI(a)g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/rebel"a.panel=g.baseJsonUI:new"UI_rebel_main"a:addWidget(a.panel)a:initComp()a.counter:getReady()end
function initComp(a)a.frontBgPnl=a.panel:getUIByName"Panel_bg_front"a.emptyPnl=a.panel:getUIByName"Panel_empty"a.introBgImg=a.panel:getUIByName"Image_intro_bg"a.introLab=a.panel:getUIByName"Label_intro"a.introPnl=a.panel:getUIByName"Panel_intro"a.introHeroPnl=a.panel:getUIByName"Panel_introHero"a.goBtn=a.panel:getUIByName"Button_go"a.rebelLV=a.panel:getUIByName"ListView_rebel"a.barrageBtn=a.panel:getUIByName"Button_barrage"a.barrageBtn:setTouchEnabled(false)a.allRebelRewardBtn=a.panel:getUIByName"Button_allRebelReward"a.myRebelCoinLab=a.panel:getUIByName"Label_myRebelCoin"a.maxDamageRankLab=a.panel:getUIByName"Label_rank_maxDamage"a.tMaxDamageRankLab=a.panel:getUIByName"Label_rank_maxDamage_target"a.maxDamageRewardLab=a.panel:getUIByName"Label_reward_maxDamage"a.tMaxDamageRewardLab=a.panel:getUIByName"Label_reward_maxDamage_target"a.damageRankLab=a.panel:getUIByName"Label_rank_damage"a.tDamageRankLab=a.panel:getUIByName"Label_rank_damage_target"a.damageRewardLab=a.panel:getUIByName"Label_reward_damage"a.tDamageRewardLab=a.panel:getUIByName"Label_reward_damage_target"a.damageRewardRP=a.panel:getUIByName"Image_damageRewardRedP"a.shopRP=a.panel:getUIByName"Image_shopRedP"a.rebelLV:setDirection(SCROLLVIEW_DIR_HORIZONTAL)a.rebelLV:setTouchEnabled(true)a.rebelLV:setBounceEnabled(false)end
function setDataToUI(a)local b=function()if not tolua.isnull(a.barrageBtn)then a.barrageBtn:setTouchEnabled(true)end end BarrageProxy:enterRoom(1,b)a.rebelLVA=ListViewWithBaseCellAdapter:new()a.rebelLVA:regUI(a.rebelLV,RebelRebelItem,284,0,1,768,0)a:onRefreshRebel()local c=function(b,c)if c==SCROLLVIEW_EVENT_SCROLLING then a:processMidBg()end end a.rebelLVA:regScorllViewEventCb(c)a:checkAllRebelRewardBtn()a.broadcastView=BroadcastView:new{scene=g.sceneNameConst.rebelScene}a.broadcastView:setPosition(ccp(218,475))a.panel:addChild(a.broadcastView)a:addIntroPicture(CONFIG.introPictureId)a:runIntroTalk()a:onRebelSelfInfoChg()a:onDamageRewardRp()a:onShopRedPointChg()a:onRebelCoinChange()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.counter=nil a:regNote()a:sceneReady()end
function createTabEvent(a)local b={}b.Button_back=function()a.rebelProxy:leaveRebel()end b.Button_barrage=function()g.moduleManager.open(g.panelNameConst.barragePanel)end b.Button_shop=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_AWAKE)end b.Button_damageReward=function()g.moduleManager.open(g.panelNameConst.rebelCoinRewardPanel)end b.Button_rank=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.REBEL,g.ranklistConst.REBEL_MAX_DAMAGE})end b.Button_friend=function()g.moduleManager.open(g.panelNameConst.friendRecommendItem)end b.Button_allRebelReward=function()a.rebelProxy:openAllRebelRewardPanel()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_shop=g.soundConst.SOUND_SHOP b.Button_barrage=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_damageReward=g.soundConst.SOUND_REBEL_DAMAGEREWARD_BTN b.Button_rank=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_friend=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_allRebelReward=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"backScene",1203)
function getName(a)return g.sceneNameConst.rebelScene end
function clear(a)if a.rebelLVA then a.rebelLVA:dispose()end BarrageProxy:leaveRoom()a.introHero:dispose()a.broadcastView:dispose()g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/rebel"a:removeNote()super.clear(a)end
function regNote(a)regNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a.onRebelInfoUpdate,a)regNotification(g.noteConst.REBEL_SELF_INFO_CHG,a.onRebelSelfInfoChg,a)regNotification(g.noteConst.REBEL_REMOVE_REBEL,a.onRemoveRebel,a)regNotification(g.noteConst.REBEL_ADD_REBEL,a.onRefreshRebel,a)regNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP,a.onDamageRewardRp,a)regNotification(g.noteConst.REBEL_SHOP_RED_POINT,a.onShopRedPointChg,a)g.mainData.userdata:bindSetter("rebel_coin",a.onRebelCoinChange,a)end
function removeNote(a)removeNotification(g.noteConst.REBEL_REBEL_INFO_UPDATE,a)removeNotification(g.noteConst.REBEL_SELF_INFO_CHG,a)removeNotification(g.noteConst.REBEL_REMOVE_REBEL,a)removeNotification(g.noteConst.REBEL_ADD_REBEL,a)removeNotification(g.noteConst.REBEL_DAMAGE_REWARD_RP,a)removeNotification(g.noteConst.REBEL_SHOP_RED_POINT,a)g.mainData.userdata:unbindSetter("rebel_coin",a)end
function onRebelInfoUpdate(a,b)a.rebelLVA:resetData(a.rebelProxy:getRebelDatas())a:checkRebelNum()a:checkAllRebelRewardBtn()end
function onRebelSelfInfoChg(a)local b=a.rebelProxy._mainData.max_damage_rank local c=a.rebelProxy._mainData.damage_rank local d,e=a.rebelProxy:getRankRange(b)local f,h=a.rebelProxy:getRankRange(c)local i if b==-1 then a.maxDamageRankLab:setText(lang"rebel_16")else a.maxDamageRankLab:setText(b..lang"rebel_17")end if c==-1 then a.damageRankLab:setText(lang"rebel_16")else a.damageRankLab:setText(c..lang"rebel_17")end if e then a.maxDamageRewardLab:setText(0)else i=g.databaseManager.rebelRankRewardReader:getRowById(d)a.maxDamageRewardLab:setText(i.max_damage_rank_reward[1][3])end if h then a.damageRewardLab:setText(0)else i=g.databaseManager.rebelRankRewardReader:getRowById(f)a.damageRewardLab:setText(i.damage_rank_reward[1][3])end if d==1 then i=g.databaseManager.rebelRankRewardReader:getRowById(1)a.tMaxDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tMaxDamageRewardLab:setText(i.max_damage_rank_reward[1][3])else i=g.databaseManager.rebelRankRewardReader:getRowById(d-1)a.tMaxDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tMaxDamageRewardLab:setText(i.max_damage_rank_reward[1][3])end if f==1 then i=g.databaseManager.rebelRankRewardReader:getRowById(1)a.tDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tDamageRewardLab:setText(i.damage_rank_reward[1][3])else i=g.databaseManager.rebelRankRewardReader:getRowById(f-1)a.tDamageRankLab:setText(i.rank[2]..lang"rebel_17")a.tDamageRewardLab:setText(i.damage_rank_reward[1][3])end end
function onRemoveRebel(a,b)a.rebelLVA:resetData(a.rebelProxy:getRebelDatas())a:checkRebelNum()a:checkAllRebelRewardBtn()end
function onRefreshRebel(a)a.rebelLVA:resetData(a.rebelProxy:getRebelDatas())a:checkRebelNum()a:checkAllRebelRewardBtn()end
function onRebelCoinChange(a)local b=g.mainData.userdata.rebel_coin a.myRebelCoinLab:setText(g.util.convertNumToShortStr(b))end
function runIntroTalk(a)a.introId=3 local b=function()a:refreshIntroState()end local c=CCArray:create()c:addObject(CCCallFunc:create(b))c:addObject(CCDelayTime:create(5))a.emptyPnl:runAction(CCRepeatForever:create(CCSequence:create(c)))end
function refreshIntroState(a)a.introId=a.introId%3+1 if a.introId==1 then a.introLab:setVisible(false)a.introPnl:setVisible(true)a.goBtn:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif b==TOUCH_EVENT_ENDED then g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_COPY_SELECT)end end)elseif a.introId==2 then a.introLab:setVisible(true)a.introPnl:setVisible(false)a.introLab:setText(lang"rebel_18")a.goBtn:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif b==TOUCH_EVENT_ENDED then g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_COPY_SELECT)end end)else a.introLab:setVisible(true)a.introPnl:setVisible(false)a.introLab:setText(lang"rebel_19")a.goBtn:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif b==TOUCH_EVENT_ENDED then g.moduleManager.open(g.panelNameConst.friendRecommendItem)end end)end local b=CCArray:create()local c c=CCScaleTo:create(.25,1)b:addObject(c)c=CCDelayTime:create(4.5)b:addObject(c)c=CCScaleTo:create(.25,0)b:addObject(c)a.introBgImg:runAction(CCSequence:create(b))end
_B(_M,"stopIntroTalk",2)
function checkRebelNum(a)if a.rebelProxy:getTrueRebelNum()==0 then a.emptyPnl:setVisible(true)else a.emptyPnl:setVisible(false)end end
function processMidBg(a)local b=a.rebelLV:getScrollToPercentHorizontal()local c=#a.rebelProxy:getRebelDatas()if c>4 then local d=(c-4)*284 local e=d*b/100 e=e%g.config.fixSize.width a.frontBgPnl:setPosition(ccp(-e,-64))else a.frontBgPnl:setPosition(ccp(0,-64))end end
function addIntroPicture(a,b)a.introHero=LihuiOffsetSprite:new()a.introHero:setId(b)a.introHeroPnl:addChild(a.introHero)end
function checkAllRebelRewardBtn(a)if false then a.allRebelRewardBtn:setVisible(false)else local b=false for c,d in ipairs(a.rebelProxy:getRebelDatas())do if d.id then if a.rebelProxy:checkHaveRebelReward(d)then b=true break end end end a.allRebelRewardBtn:setVisible(b)end end
function _initAutoRebelBtn(a)if a._autoRebelBtn and not tolua.isnull(a._autoRebelBtn)and a._skipRebelSceneBtn and not tolua.isnull(a._skipRebelSceneBtn)then a:_updateAutoRebelBtn()return end if not a.panel or tolua.isnull(a.panel)then return end if not a._autoRebelBtn or tolua.isnull(a._autoRebelBtn)then local b=Layout:create()b:setSize(CCSize(265,42))b:setBackGroundColorType(LAYOUT_COLOR_SOLID)b:setBackGroundColor(ccc3(22,28,42))b:setBackGroundColorOpacity(235)b:setTouchEnabled(true)b:setPosition(ccp(260,580))b:setZOrder(999)local c=CCLayerColor:create(ccc4(235,190,60,240),269,46)c:setPosition(ccp(-2,-2))c:setZOrder(-2)b:addNode(c,-2)local d=CCLayerColor:create(ccc4(22,28,42,235),265,42)d:setPosition(ccp(0,0))d:setZOrder(-1)b:addNode(d,-1)local e=Label:create()e:setFontSize(18)e:setAnchorPoint(ccp(.5,.5))e:setPosition(ccp(132,21))e:setZOrder(10)pcall(function()g.util.addLabelStroke(e,ccc3(0,0,0))end)b:addChild(e)a._autoRebelBtn=b a._autoRebelLbl=e a._autoRebelBgNode=d a._autoRebelBorderNode=c a.panel:addChild(b)b:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)a.rebelProxy._autoRebel=not a.rebelProxy._autoRebel a.rebelProxy._autoRebelBusyUntil=0 a:_updateAutoRebelBtn()if a.rebelProxy._autoRebel then a.rebelProxy:startAutoRebel()elseif a.rebelProxy._stopAutoRebel then a.rebelProxy:_stopAutoRebel()end end end)end if not a._skipRebelSceneBtn or tolua.isnull(a._skipRebelSceneBtn)then local f=Layout:create()f:setSize(CCSize(225,42))f:setBackGroundColorType(LAYOUT_COLOR_SOLID)f:setBackGroundColor(ccc3(22,28,42))f:setBackGroundColorOpacity(235)f:setTouchEnabled(true)f:setPosition(ccp(535,580))f:setZOrder(999)local h=CCLayerColor:create(ccc4(90,210,255,240),229,46)h:setPosition(ccp(-2,-2))h:setZOrder(-2)f:addNode(h,-2)local i=CCLayerColor:create(ccc4(18,48,68,235),225,42)i:setPosition(ccp(0,0))i:setZOrder(-1)f:addNode(i,-1)local j=Label:create()j:setFontSize(18)j:setAnchorPoint(ccp(.5,.5))j:setPosition(ccp(112,21))j:setZOrder(10)pcall(function()g.util.addLabelStroke(j,ccc3(0,0,0))end)f:addChild(j)a._skipRebelSceneBtn=f a._skipRebelSceneLbl=j a._skipRebelSceneBgNode=i a._skipRebelSceneBorderNode=h a.panel:addChild(f)f:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)local d=true if a.rebelProxy.isSkipFightScene then d=a.rebelProxy:isSkipFightScene()end local e=not d if a.rebelProxy.setSkipFightScene then a.rebelProxy:setSkipFightScene(e)else a.rebelProxy._skipFightScene=e end a:_updateAutoRebelBtn()end end)end a:_updateAutoRebelBtn()end
function _updateAutoRebelBtn(a)if a._autoRebelLbl and not tolua.isnull(a._autoRebelLbl)then if a.rebelProxy and a.rebelProxy._autoRebel then a._autoRebelLbl:setText"[Auto Đánh Phiến Quân: BẬT]"a._autoRebelLbl:setColor(ccc3(80,255,80))if a._autoRebelBgNode and not tolua.isnull(a._autoRebelBgNode)then a._autoRebelBgNode:setColor(ccc3(15,75,25))end if a._autoRebelBorderNode and not tolua.isnull(a._autoRebelBorderNode)then a._autoRebelBorderNode:setColor(ccc3(80,255,80))end else a._autoRebelLbl:setText"[Auto Đánh Phiến Quân: TẮT]"a._autoRebelLbl:setColor(ccc3(255,225,60))if a._autoRebelBgNode and not tolua.isnull(a._autoRebelBgNode)then a._autoRebelBgNode:setColor(ccc3(22,28,42))end if a._autoRebelBorderNode and not tolua.isnull(a._autoRebelBorderNode)then a._autoRebelBorderNode:setColor(ccc3(235,190,60))end end end if a._skipRebelSceneLbl and not tolua.isnull(a._skipRebelSceneLbl)then local b=true if a.rebelProxy and a.rebelProxy.isSkipFightScene then b=a.rebelProxy:isSkipFightScene()end if b then a._skipRebelSceneLbl:setText"[Skip Màn Đánh 0s: BẬT]"a._skipRebelSceneLbl:setColor(ccc3(100,240,255))if a._skipRebelSceneBgNode and not tolua.isnull(a._skipRebelSceneBgNode)then a._skipRebelSceneBgNode:setColor(ccc3(16,62,84))end if a._skipRebelSceneBorderNode and not tolua.isnull(a._skipRebelSceneBorderNode)then a._skipRebelSceneBorderNode:setColor(ccc3(90,220,255))end else a._skipRebelSceneLbl:setText"[Skip Màn Đánh 0s: TẮT]"a._skipRebelSceneLbl:setColor(ccc3(210,210,210))if a._skipRebelSceneBgNode and not tolua.isnull(a._skipRebelSceneBgNode)then a._skipRebelSceneBgNode:setColor(ccc3(36,36,44))end if a._skipRebelSceneBorderNode and not tolua.isnull(a._skipRebelSceneBorderNode)then a._skipRebelSceneBorderNode:setColor(ccc3(140,140,155))end end end end
local b=initComp
function initComp(a,...)if b then b(a,...)end a:_initAutoRebelBtn()end
local c=setDataToUI
function setDataToUI(a,...)if c then c(a,...)end a:_initAutoRebelBtn()a:_updateAutoRebelBtn()end
local d=onRebelInfoUpdate
function onRebelInfoUpdate(a,b,...)if d then d(a,b,...)end a:_updateAutoRebelBtn()end
local h=clear if not _patchedRecheck5RebelSceneV1 then _patchedRecheck5RebelSceneV1=true local f=setDataToUI function setDataToUI(a,...)if a._isDisposed or tolua.isnull(a)or not a.panel or tolua.isnull(a.panel)then return end if a.rebelProxy then a.rebelProxy._mainData=a.rebelProxy._mainData or{rebel={{},{},{},{}},extendInfo={},max_damage_rank=-1,damage_rank=-1,specialTimeIndex=1}end return f(a,...)end function onDamageRewardRp(a)if not a.damageRewardRP or tolua.isnull(a.damageRewardRP)then return end local b=RebelData and RebelData._redPoint and RebelData._redPoint.damageReward a.damageRewardRP:setVisible((b and b:getState())and true or false)end function onShopRedPointChg(a)if not a.shopRP or tolua.isnull(a.shopRP)then return end local b=RebelData and RebelData._redPoint and RebelData._redPoint.shop a.shopRP:setVisible((b and b:getState())and true or false)end function clear(a,...)if a.rebelProxy and a.rebelProxy._stopAutoRebel then a.rebelProxy:_stopAutoRebel()end a._autoRebelBtn=nil a._autoRebelLbl=nil a._autoRebelBgNode=nil a._autoRebelBorderNode=nil a._skipRebelSceneBtn=nil a._skipRebelSceneLbl=nil a._skipRebelSceneBgNode=nil a._skipRebelSceneBorderNode=nil if a.rebelLVA then pcall(a.rebelLVA.dispose,a.rebelLVA)a.rebelLVA=nil end pcall(function()BarrageProxy:leaveRoom()end)if a.introHero then pcall(a.introHero.dispose,a.introHero)a.introHero=nil end if a.broadcastView then pcall(a.broadcastView.dispose,a.broadcastView)a.broadcastView=nil end pcall(function()g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/rebel"end)pcall(a.removeNote,a)return super.clear(a,...)end end end end,true)
_R("game/modules/rebel/rankList/RebelRankListComp",function(...) module(...,_SU"BaseUI",_PS)
RebelProxy=_RM("rebel.RebelProxy"):ins()
MAX_RANK=2000
function ctor(a,b)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_rankList_rebel")
a:addChild(a.panel)
a.shuomingLab=a.panel:getUIByName("Label_shuoMing")
a.targetPnl=a.panel:getUIByName("Panel_target")
a.targetRankLab=a.panel:getUIByName("Label_targetRank")
a.myRankLab=a.panel:getUIByName("Label_myRank")
a.targetRewardLab=a.panel:getUIByName("Label_targetRewardNum")
a.myRewardLab=a.panel:getUIByName("Label_myRewardNum")
a.myRewardPnl=a.panel:getUIByName("Panel_myReward")
a.myRewardOutLab=a.panel:getUIByName("Label_myRewardDes")
end
function setData(a,b,c)
if c.rank_num==0 then
c.rank_num=MAX_RANK+1
end
if b==g.ranklistConst.REBEL_REWARD then
a.shuomingLab:setVisible(true)
a.targetPnl:setVisible(false)
else
a.shuomingLab:setVisible(false)
a.targetPnl:setVisible(true)
local d,e=RebelProxy:getRankRange(c.rank_num)
local f
if d==1 then
f=1
else
f=d-1
end
local h=g.databaseManager.rebelRankRewardReader:getRowById(f)
a.targetRankLab:setText(h.rank[2])
if c.rank_num>MAX_RANK then
a.myRankLab:setText(lang("rebel_16"))
else
a.myRankLab:setText(c.rank_num)
end
if e then
a.myRewardPnl:setVisible(false)
a.myRewardOutLab:setVisible(true)
else
local i=g.databaseManager.rebelRankRewardReader:getRowById(d)
if b==g.ranklistConst.REBEL_MAX_DAMAGE then
a.myRewardLab:setText(i.max_damage_rank_reward[1][3])
else
a.myRewardLab:setText(i.damage_rank_reward[1][3])
end
a.myRewardPnl:setVisible(true)
a.myRewardOutLab:setVisible(false)
end
if b==g.ranklistConst.REBEL_MAX_DAMAGE then
a.targetRewardLab:setText(h.max_damage_rank_reward[1][3])
else
a.targetRewardLab:setText(h.damage_rank_reward[1][3])
end
end
end
_B(_M,"createInstance",199) end)
_R("game/modules/rebel/rankList/RebelRankListRewardItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy";
function ctor(a,b)
super.ctor(a)
a.rewardRank=a.contentPanel:getUIByName("Label_rewardRank")
a.maxDamageReward=a.contentPanel:getUIByName("Label_rewardMaxDamage")
a.damageReward=a.contentPanel:getUIByName("Label_rewardDamage")
end
function getContentPanel(a)return g.baseJsonUI:new("UI_rankList_rebel_ranking")end
function refreshContent(a)
if a.contentIndex<4 then
a.rewardRank:setVisible(false)
else
a.rewardRank:setVisible(true)
a.rankBgIcon:setVisible(false)
end
a.rankLabel:setText("")
a.rewardRank:setText(string.format("%d~%d",a.data.rank[1],a.data.rank[2]))
a.maxDamageReward:setText(a.data.max_damage_rank_reward[1][3])
a.damageReward:setText(a.data.damage_rank_reward[1][3])
end end)
