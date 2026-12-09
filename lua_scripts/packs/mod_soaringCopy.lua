local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/soaringCopy/SoaringCopyProxy",function(...)module(...,
_SC"BaseProxy",_PS)fightProxy=require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"_B(_M,"ins",
951)MAX_LAYER=4 isBeforeDialog=true isAfterDialog=true timeRefreshFlag=false function essentialData(a)return{g.mainData.
soaringCopyData}end function getSoaringCopyReader(a,b)return g.databaseManager.soaringCopyReader:getRowById(b)end function
getSoaringConfigReader(a)return g.databaseManager.soaringConfigReader:getRowById(1)end function _moduleRequestMethodName(a)
return"soaringCopy.getInfo"end function parseData(a,b)if b=="not open"then return end g.mainData.soaringCopyData:setData(b)if
a.timeRefreshFlag then a.timeRefreshFlag=false end a.isBeforeDialog=false a.isAfterDialog=false a.isQuickAttack=g.mainData.
configData:getConfig"isSoaringCopyQuickAttack"if a.isQuickAttack==nil then a.isQuickAttack=true end end function
setBeforeDialog(a,b)a.isBeforeDialog=b g.mainData.configData:setConfig("isSoaringCopyBeforeDialog",a.isBeforeDialog)end
function setAfterDialog(a,b)a.isAfterDialog=b g.mainData.configData:setConfig("isSoaringCopyAfterDialog",a.isAfterDialog)end
function setSoaringCopyQuickAttack(a,b)a.isQuickAttack=b g.mainData.configData:setConfig("isSoaringCopyQuickAttack",a.
isQuickAttack)end _B(_M,"checkQuickAttack",710)function curChapter(a)local b=g.mainData.soaringCopyData.win_chapter+1 if b>
MAX_LAYER then b=MAX_LAYER end return b end function getCurHpById(a,b)local c=g.mainData.soaringCopyData.va_copy[tostring(b)]
.va_curhp local d=0 for e,f in pairs(c)do d=d+f end return d end function getMonsterHpById(a,b,c)local d=g.mainData.
soaringCopyData.va_copy[tostring(b)].va_curhp return d[tostring(c)]end function getMaxHpById(a,b)local c=g.mainData.
soaringCopyData.va_copy[tostring(b)].va_maxhp local d=0 for e,f in pairs(c)do d=d+f end return d end function
getPlayerInfoById(a,b)local c=g.mainData.soaringCopyData.va_copy[tostring(b)].va_player_extra return c end _B(_M,
"checkHeroIsOpenByPreId",3508)function getCopyDataByLayer(a,b)local c=g.databaseManager.soaringCopyReader:
getIdsByConditionStr(string.format('chapter = "%d"',b))local d={}for e,f in ipairs(c)do local h=a:getSoaringCopyReader(f)
table.insert(d,h)end return d end function defeatTimes(a)return g.mainData.soaringCopyData:defeatTimes()end function
getfightNumPriceByConst(a,b)local c=a:getSoaringConfigReader().fight_num_price return g.util.getCostByTimes(c,b)end function
getCanBuyTimes(a)return a:getSoaringCopyTimesBuyMax()-g.mainData.soaringCopyData.buy_num end function
getSoaringCopyTimesBuyMax(a)return g.databaseManager.vipReader:getSoaringCopyTimesBuyMax(g.mainData.userdata.vip)end function
getCopy(a,b,c)local d=function(d,e)a:onGetCopy(d,e,b,c)end g.network:sendMsg("soaringCopy.getCopy",d,{b})end _B(_M,
"onGetCopy",7097)function buyAttackTimes(a,b,c,d)local e=function(e,f)a:onBuyAttackTimes(e,f,b,c,d)end g.network:sendMsg(
"soaringCopy.buyAttackTimes",e,{b})end function onBuyAttackTimes(a,b,c,d,e,f)if b=="ok"then g.costManager:spend{g.
priceTypeConst.GOLD,0,e}g.mainData.soaringCopyData:addBuyNum(d)sendNotification(g.noteConst.
NOTE_SOARINGCOPY_ATTACKTIMES_UPDATE)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
CAMPAIGN_SOARINGCOPY})end if f then f()end end function quickAttack(a,b,c)local d=function(d,e)a:onQuickAttack(d,e,b,c)end
local e=a:getSoaringConfigReader()if e and tonumber(g.mainData.userdata.vip or 0)<(e.skip_VIP_level or 99)and tonumber(g.
mainData.userdata.level or 0)<(e.skip_player_level or 999)then a:attack(b,c)return end g.network:sendMsg(
"soaringCopy.quickAttack",d,{b})end function onQuickAttack(a,b,c,d,e)if b.code and b.code=="forward"then a:
checkDataAvialable(function()sendNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE)end)if e then e()end return end
fightProxy:clearData()local f=b.battle_result g.mainData.soaringCopyData.va_copy[tostring(d)].va_curhp=b.va_curhp if f==1
then g.rewardManager:addRewardsByFixTb(b.passCopyReward,false)a:quickAttackSuccessPanel(b,d,e)if d==10 and a:getCurHpById(d)
==0 then g.mainData.soaringCopyData.win_chapter=g.mainData.soaringCopyData.win_chapter+1 sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_SOARINGCOPY})end else a:quickAttackFailPanel(b,d,e)end if next(b.va_copy)
then g.mainData.soaringCopyData.va_copy=b.va_copy g.mainData.soaringCopyData.win_chapter=g.mainData.soaringCopyData.
win_chapter+1 end end function quickAttackFailPanel(a,b,c,d)g.mainData.soaringCopyData:addDefeatNum()local e=CopyAccountDto:
new()e.type=CopyAccountDto.TYPE_KING_ROAD e.fightReport=b.fightReport e.isHideReplay=true e.isHideShowData=true e.backCb=
function()g.moduleManager.close(g.panelNameConst.copyFailPanel)sendNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE
)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_SOARINGCOPY})if d then d(b)end end g.
moduleManager.open(g.panelNameConst.copyFailPanel,{dto=e})end function quickAttackSuccessPanel(a,b,c,d)local e={}e[1]=
CopyAccountDto.TYPE_SOARING_COPY_PVE e[2]=CopyAccountDto.TYPE_SOARING_COPY_PVP e[3]=CopyAccountDto.TYPE_SOARING_COPY_PVE
local f=a:getSoaringCopyReader(c)local h=CopyAccountDto:new()h.type=e[f.type]h.soaring_coin=b.passCopyReward[1][3]h.drop_item
=b.passCopyReward[2]if b.drop then h.drop=g.util:parseDropsToTable(b.drop)g.rewardManager:addRewardsByFixTb(h.drop,false)end
h.myInfo=a.pvpData.myInfo h.friendInfo=a.pvpData.oppoInfo h.fightReport=b.fightReport h.battle_bg={f.ground_id}h.
isHideShowData=true h.isHideReplay=true h.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel
)sendNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE)if d then d(b)end end g.moduleManager.open(g.panelNameConst.
copySuccessPanel,{dto=h})end function attack(a,b,c)local d=function(d,e)a:onAttack(d,b,c)end g.network:sendMsg(
"soaringCopy.attack",d,{b})end function onAttack(a,b,c,d)if d then d()end if b.code and b.code=="forward"then a:
checkDataAvialable(function()sendNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE)end)return end fightProxy:clearData()
fightProxy:setFightData(b)local e=false local f local h local i=a:getSoaringConfigReader()local j=g.mainData.userdata.vip
local k=g.mainData.userdata.level e=true if j>=i.skip_VIP_level or k>=i.skip_player_level then else h=i.skip_round if i.
skip_player_level>=999 then f=string.format(lang"translate_2689",i.skip_VIP_level,g.util:getChineseByNum(h))else f=string.
format(lang"translate_2690",i.skip_VIP_level,i.skip_player_level,g.util:getChineseByNum(h))end end local l=a:
getSoaringCopyReader(c)local m=l._fightInfo local n=l.attackControls local o={bgPic={l.ground_id},isJump=true,jumpRound=nil,
jumpConditionStr=nil,isShowBarrageBtn=true,fightCondition={{1,l.round_limit}}}fightProxy:setFightBaseData(o)g.battleManager:
creatFight(g.fightConst.SOARING_COPY_FIGHT,{copyId=c})end function pass(a,b,c,d)local e=function(e,f)a:onPass(e,f,b,c,d)end g
.network:sendMsg("soaringCopy.pass",e,{b,c})end function onPass(a,b,c,d,e,f)local h=b.battle_result g.mainData.
soaringCopyData.va_copy[tostring(d)].va_curhp=b.va_curhp if h==1 then g.rewardManager:addRewardsByFixTb(b.passCopyReward,
false)if d==10 and a:getCurHpById(d)==0 then g.mainData.soaringCopyData.win_chapter=g.mainData.soaringCopyData.win_chapter+1
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_SOARINGCOPY})end else g.mainData.
soaringCopyData:addDefeatNum()end if next(b.va_copy)then g.mainData.soaringCopyData.va_copy=b.va_copy g.mainData.
soaringCopyData.win_chapter=g.mainData.soaringCopyData.win_chapter+1 end if f then f(b,c)end end function fightSuccess(a,b,c)
local d={}d[1]=CopyAccountDto.TYPE_SOARING_COPY_PVE d[2]=CopyAccountDto.TYPE_SOARING_COPY_PVP d[3]=CopyAccountDto.
TYPE_SOARING_COPY_PVE local e=a:getSoaringCopyReader(c)local f=function(c,f)local h=CopyAccountDto:new()h.type=d[e.type]h.
soaring_coin=c.passCopyReward[1][3]h.drop_item=c.passCopyReward[2]if c.drop then h.drop=g.util:parseDropsToTable(c.drop)g.
rewardManager:addRewardsByFixTb(h.drop,false)end h.myInfo=a.pvpData.myInfo h.friendInfo=a.pvpData.oppoInfo h.battle_bg={e.
ground_id}h.fightReport=b g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=h})end a:pass(c,b,f)end function
fightFailed(a,b,c)local d=a:getSoaringCopyReader(c)local e=function()local a=CopyAccountDto:new()a.type=CopyAccountDto.
TYPE_KING_ROAD a.battle_bg={d.ground_id}sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
CAMPAIGN_SOARINGCOPY})g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=a})end a:pass(c,b,e)end end)_R(
"game/modules/soaringCopy/SoaringCopyScene",function(...)module(...,_SU"BaseScene",_PS)SoaringCopyDialog=_RM(
"dialog.EnDialogProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"SoaringCopyProxy=_RM"soaringCopy.SoaringCopyProxy"
SoaringCopyMan=_RM"soaringCopy.component.SoaringCopyMan"SoaringCopyBoss=_RM"soaringCopy.component.SoaringCopyBoss"
ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"MAX_LAYER=4 MOHUA_EFFECT=
"MagicEffect/effect_buffer_last_soaring_1"ARROW_EFFECT1="common/effect_deviCopy_bg_01_01"ARROW_EFFECT2=
"common/effect_deviCopy_bg_01_02"ARROW_EFFECT3="common/effect_deviCopy_bg_01_03"BG_EFFECT1="common/effect_deviCopy_bg_01_04"
BOSSBG_EFFECT1="common/effect_deviCopy_bg_02_01"BOSSBG_EFFECT2="common/effect_deviCopy_bg_02_02"UIEffectUtil=require
"ui.UIEffectUtil"BarrageProxy=_RM("barrage.BarrageProxy"):ins()function dispose(a)a.proxy=nil a:unloadEffect()a:
removeBindable()a:removeNoter()a:removeSoaringMan()a:removeSoaringBoss()super.dispose(a)end function ctor(a)super.ctor(a)a.
proxy=SoaringCopyProxy:ins()a:loadEffect()end _B(_M,"loadEffect",5541,"unloadEffect",5543)function addBindable(a)g.mainData.
userdata:bindSetter("soaring_coin",a._soaringCoinChange,a)g.mainData.soaringCopyData:bindSetter("isTimeRefresh",a.
fixedTimeRefresh,a)end function removeBindable(a)g.mainData.userdata:unbindSetter("soaring_coin",a)g.mainData.soaringCopyData
:unbindSetter("isTimeRefresh",a)end function addNoter(a)regNotification(g.noteConst.NOTE_SOARINGCOPY_ATTACKTIMES_UPDATE,a.
_updateAttackTimes,a)regNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE,a.updateScene,a)end function removeNoter(a
)removeNotification(g.noteConst.NOTE_SOARINGCOPY_ATTACKTIMES_UPDATE,a)removeNotification(g.noteConst.
NOTE_SOARINGCOPY_SCENE_UPDATE,a)end _B(_M,"enterShow",2161)function dataReady(a)BarrageProxy:enterRoom(1,function()end)a:
initLayout()a:updateScene()a:addBindable()a:addNoter()a.lb_soaringNum:setText(g.mainData.userdata.soaring_coin)a.
lb_challengeNum:setText(a.proxy:defeatTimes())a:sceneReady()if a.proxy.isBeforeDialog then local b=a.proxy:
getSoaringConfigReader().dialoggroup_before_id SoaringCopyDialog:showDialog(b,function()a:_dialogCb()end)a.proxy:
setBeforeDialog(false)end end _B(_M,"_dialogCb",2)function initLayout(a)a.panel=g.baseJsonUI:new"UI_soaringCopy_scene"a:
addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.pl_boss1=a.panel:
getUIByName"Panel_boss1"a.pl_boss2=a.panel:getUIByName"Panel_boss2"a.pl_boss3=a.panel:getUIByName"Panel_boss3"a.
pl_boss_mowang=a.panel:getUIByName"Panel_boss_mowang"a.panel_bottom=a.panel:getUIByName"Panel_bottom"a.lb_soaringNum=a.panel:
getUIByName"Label_itemNum"a.lb_itemName=a.panel:getUIByName"Label_itemName"a.lb_challengeNum=a.panel:getUIByName
"Label_challengeNum"a.Label_challengeDes=a.panel:getUIByName"Label_challengeDes"a.pl_progress1=a.panel:getUIByName
"Panel_progress1"a.pl_progress2=a.panel:getUIByName"Panel_progress2"a.pl_progress3=a.panel:getUIByName"Panel_progress3"a.
pl_effect_Boss1=a.panel:getUIByName"Panel_effect_Boss1"a.pl_effect_Boss2=a.panel:getUIByName"Panel_effect_Boss2"a.
pl_effect_normal1=a.panel:getUIByName"Panel_effect_normal1"a.pl_button=a.panel:getUIByName"Panel_button"a.img_bg_di=a.panel:
getUIByName"Image_bg_di4"a.img_bg=a.panel:getUIByName"Image_bg1"for b=1,4 do a["lb_layer"..b]=a.panel:getUIByName(
"Label_layer"..b)a["Image_layerBg"..b]=a.panel:getUIByName("Image_layerBg"..b)a["lb_layer"..b]:setText(string.format(lang
"translate_1134",b))g.util.addLabelStroke(a["lb_layer"..b],ccc3(0,0,0))end a._bar=ProgressBarWithUI:new(a.panel:getUIByName
"ProgressBar_progress")local c=g.priceTypeConst.SOARING_COIN local d=g.mainData.userdata.soaring_coin g.fullScreenTipsManager
:regNode(a.pl_button,g.fullScreenTipsManager.NORMAL_TYPE,{rewardType=c,num=d})a:_createArrows()g.util.addLabelStrokeHex(a.
lb_soaringNum,"5c3320",1)g.util.addLabelStrokeHex(a.lb_itemName,"5c3320",1)UIEffectUtil:playArmature(
"effect_deviCopy_bg_01_04",nil,ccp(0,0),1,a.pl_effect_normal1,nil)UIEffectUtil:playArmature("effect_deviCopy_bg_02_01",nil,
ccp(0,0),1,a.pl_effect_Boss1,nil)UIEffectUtil:playArmature("effect_deviCopy_bg_02_02",nil,ccp(0,0),1,a.pl_effect_Boss2,nil)
end _B(_M,"_effect_bar",5032)function _soaringCoinChange(a)a.lb_soaringNum:setText(g.mainData.userdata.soaring_coin)local b=g
.priceTypeConst.SOARING_COIN local c=g.mainData.userdata.soaring_coin g.fullScreenTipsManager:regNode(a.pl_button,g.
fullScreenTipsManager.NORMAL_TYPE,{rewardType=b,num=c})end _B(_M,"_updateAttackTimes",1399,"backScene",4252,
"fixedTimeRefresh",527)function updateScene(a)a.curLayer=a.proxy:curChapter()local b=a.proxy:getCopyDataByLayer(a.curLayer)a:
removeSoaringMan()a:removeSoaringBoss()local c=false local d=false if a.curLayer==MAX_LAYER then a:updateSoaringBoss(b)c=true
local e=a.proxy:getCurHpById(10)d=e<=0 else a:updateSoaringMan(b)end a.img_bg:setVisible(not c)a.img_bg_di:setVisible(c)a.
lb_challengeNum:setText(a.proxy:defeatTimes())if d then a._bar:setPercent(100)else a.progressNum=10 local f=g.mainData.
soaringCopyData.win_chapter*27+a.progressNum a._bar:setPercent(f)end a:setProgressState()end function setProgressState(a)for
b=1,4 do if a.curLayer==b then a["Image_layerBg"..b]:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,
"soaring_copy/progress_light"))elseif a.curLayer>b then a["Image_layerBg"..b]:loadTexture(string.format("%s%s.png",g.
resPathConst.UiSource,"soaring_copy/progress_normal"))else a["Image_layerBg"..b]:loadTexture(string.format("%s%s.png",g.
resPathConst.UiSource,"soaring_copy/progress_dark"))end end end function updateSoaringMan(a,b)a.soaringMan={}for c=1,#b do a.
soaringMan[c]=SoaringCopyMan:new()a.soaringMan[c]:setData(b[c])a["pl_boss"..c]:addChild(a.soaringMan[c])a["pl_boss"..c]:
setVisible(true)end end function updateSoaringBoss(a,b)a.soaringBoss={}for c=1,#b do a.soaringBoss[c]=SoaringCopyBoss:new()a.
soaringBoss[c]:setData(b[c])a.pl_boss_mowang:addChild(a.soaringBoss[c])end end function removeSoaringBoss(a)if a.soaringBoss
then for b,c in ipairs(a.soaringBoss)do if c and not(tolua and tolua.isnull and tolua.isnull(c))then if c.dispose then pcall(
c.dispose,c)end pcall(c.removeFromParentAndCleanup,c,true)end end end a.soaringBoss=nil end function removeSoaringMan(a)if a.
soaringMan then for b,c in ipairs(a.soaringMan)do if c and not(tolua and tolua.isnull and tolua.isnull(c))then if c.dispose
then pcall(c.dispose,c)end pcall(c.removeFromParentAndCleanup,c,true)end end end a.soaringMan=nil end _B(_M,"_createArrows",
3663,"_updateArrows",6083,"_createArrow",4895,"_hideArrows",2906)function createTabEvent(a)local b={}b.Button_back=function(
...)BarrageProxy:leaveRoom(function()g.moduleManager.backScene()end)end b.Button_explain=function(...)g.moduleManager.open(g.
panelNameConst.introductionPanel,99)end b.Button_shop=function(...)g.shopManager:openShopById(g.shopConst.
SHOP_TYPE_SOARINGCOPY)end b.Button_addtimes=function(...)a:soaringCopyBuyNum()end return b end function soaringCopyBuyNum(a)
if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()a:updateScene()end)else if a.proxy:getCanBuyTimes()<=0
then if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang
"translate_2680")return end local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local c={cancelCb=nil,sureCb
=b,tip1=lang"dota_buy_attack_tip4",tip2=string.format(lang"dota_buy_vip"),cancelBtnText=lang"dota_buy_vip_think",sureBtnText=
lang"dota_buy_vip_recharge"}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)return end g.moduleManager.open(g.
panelNameConst.soaringCopyBuyNumPanel)end end _B(_M,"createTabSound",4873)end)_R(
"game/modules/soaringCopy/component/SoaringCopyBoss",function(...)module(...,_SU"BaseUI",_PS)ProgressBarWithUI=_RU
"progressBar.ProgressBarWithUI"SoaringCopyProxy=_RM"soaringCopy.SoaringCopyProxy"LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"_B(_M,"dispose",3555)function ctor(a)super.ctor(a)a.proxy=SoaringCopyProxy:ins()a:initLayout()end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_soaringCopy_boss")a:addChild(a.panel)a.Label_hpNum=a.panel:getUIByName(
"Label_hpNum")a.ProgressBar_HP=a.panel:getUIByName("ProgressBar_HP")a.Panel_player=a.panel:getUIByName("Panel_player")a.
Panel_fire=a.panel:getUIByName("Panel_fire")a.Panel_hit=a.panel:getUIByName("Panel_hit")a.Label_timeshow=a.panel:getUIByName(
"Label_timeshow")a.Image_progressBg=a.panel:getUIByName("Image_progressBg")a.Panel_seal=a.panel:getUIByName("Panel_seal")a.
label_time_num=a.panel:getUIByName("Label_timeshow")a.Panel_seal:setVisible(false)a.dotWidget=a.panel:getUIByName(
"Image_jindutiao")a.dotWidget:setAnchorPoint(ccp(.8,0.5))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a._bar=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_HP"),a.dotWidget)g.util.addLabelStrokeHex(a.
Label_hpNum,"000000",1)end _B(_M,"setData",7347,"creatLessTime",4846,"getActOverTime",3331,"_lessTimerChangeFunc",2692,
"_lessTimerComplete",523,"addMonster",7220,"createTabEvent",2757,"createTabSound",2003)function chllageBoss(a)if a.proxy.
timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE)end)
return end local b=a.proxy:getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(lang("translate_2686"))return end
local c=a.record.id local d=function(b,c)g.moduleManager.open(g.panelNameConst.soaringCopyChallageBOSS,{record=a.record})end
a.proxy:getCopy(c,d)end _B(_M,"createInstance",239)end)_R("game/modules/soaringCopy/component/SoaringCopyMan",function(...
)module(...,_SU"BaseUI",_PS)ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"SoaringCopyProxy=_RM
"soaringCopy.SoaringCopyProxy"UIEffectUtil=_RU"UIEffectUtil"_B(_M,"dispose",965)function ctor(a)super.ctor(a)a.proxy=
SoaringCopyProxy:ins()a:initTypeFun()a:initLayout()a:addArmature()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_soaringCopy_man")a:addChild(a.panel)a.panel:addTouchBeginEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.Label_hpNum=a.panel:getUIByName("Label_hpNum")a.Label_name=a.panel:getUIByName("Label_name")a.
ProgressBar_HP=a.panel:getUIByName("ProgressBar_HP")a.Panel_player=a.panel:getUIByName("Panel_player")a.Panel_fire=a.panel:
getUIByName("Panel_fire")a.Panel_hit=a.panel:getUIByName("Panel_hit")a.Image_defeat=a.panel:getUIByName("Image_defeat")a.
Image_progressBg=a.panel:getUIByName("Image_progressBg")a._bar=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_HP"))g.
util.addLabelStrokeHex(a.Label_hpNum,"000000",1)g.util.addLabelStrokeHex(a.Label_name,"000000",1)end function addArmature(a)a
.armature=UIEffectUtil:playArmature("effect_buffer_last_soaring_1",nil,ccp(0,0),1,a.Panel_fire,nil)end _B(_M,"initTypeFun",
4596)function chllagePve(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.noteConst.
NOTE_SOARINGCOPY_SCENE_UPDATE)end)return end local b=a.proxy:getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(
lang("translate_2683"))return end local c=a.record.id local d=function(b,c)g.moduleManager.open(g.panelNameConst.
soaringCopyChallagePVE,{record=a.record,copyData=b})end a.proxy:getCopy(c,d)end function setGray(a,b)a.heroSprite:setGray(b)
end _B(_M,"setHp",6277,"setDefeatState",5423)function chllagePvP(a)if not a.proxy:checkHeroIsOpenByPreId(a.record["pre_id"])
then g.alertSuspend:showAlert(lang("translate_2684"))return end local b=a.proxy:getCurHpById(a.record.id)if b<=0 then g.
alertSuspend:showAlert(lang("translate_2683"))return end local c=a.record.id local d=function(b,c)g.moduleManager.open(g.
panelNameConst.soaringCopyChallagePVP,{record=a.record,copyData=b})end a.proxy:getCopy(c,d)end _B(_M,"chllageBoss",2,
"addMonster",6890,"setData",7606,"setMonsterState",5508,"addHero",7866,"createTabEvent",2758,"onClick",2581,"createTabSound",
2002,"createInstance",239)end)_R("game/modules/soaringCopy/panel/SoaringCopyBuyNumPanel",function(...)module(...,_SU
"BasePanel",_PS)SoaringCopyProxy=_RM"soaringCopy.SoaringCopyProxy"_B(_M,"dispose",965)function ctor(a)super.ctor(a)a.num=1 a.
cost=0 a.proxy=SoaringCopyProxy:ins()a.buyNum=g.mainData.soaringCopyData.buy_num a:initLayout()a:setOutSideClose(true)end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_soaringCopy_buyNum")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent(
))a.panel:addTouchBeginSoundMap(a:createTabSound())a.lb_num=a.panel:getUIByName("Label_num")a.lb_cost=a.panel:getUIByName(
"Label_cost")a.lb_content2=a.panel:getUIByName("Label_content2")a.lb_num:setText(a.num)a.lb_cost:setText(a:getPriceByNum(1))a
.lb_content2:setText(string.format(lang("arena_22"),a.proxy:getCanBuyTimes()))end _B(_M,"createTabEvent",7008)function
onConfirm(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.noteConst.
NOTE_SOARINGCOPY_SCENE_UPDATE)if a.close then a:close()end end)return end if a.proxy:getCanBuyTimes()<=0 then if g.mainData.
userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang("translate_2680"))return end
local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local c={cancelCb=nil,sureCb=b,tip1=lang(
"dota_buy_attack_tip4"),tip2=string.format(lang("dota_buy_vip")),cancelBtnText=lang("dota_buy_vip_think"),sureBtnText=lang(
"dota_buy_vip_recharge")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)return end if a.num==0 then g.alertSuspend
:showAlert(lang("translate_2681"))return end local d=a:getPriceByNum(a.num)if not g.costManager:isCostEnough({g.
priceTypeConst.GOLD,0,d},true)then return end local e=function()g.alertSuspend:showAlert(lang("qw_33"))AudioEngine.
playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)a:close()end a.proxy:buyAttackTimes(a.num,d,e)end _B(_M,"getPriceByNum",4879,
"reduceNum",5231,"addNum",5809,"createTabSound",6066)function getName(a)return g.panelNameConst.soaringCopyBuyNumPanel end
end)_R("game/modules/soaringCopy/panel/SoaringCopyChallageBOSS",function(...)module(...,_SU"BasePanel",_PS)SoaringCopyProxy=
_RM"soaringCopy.SoaringCopyProxy"lastY_init=0 _B(_M,"dispose",965)function ctor(a,b,c)super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=SoaringCopyProxy:
ins()a:initLayout()a:setData(c)a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_soaringCopy_challage_boss")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.pl_bossPosition=a.panel:getUIByName("Panel_BossPosition")a._container=a.panel:getUIByName(
"Panel_skill_des")a.lb_reward1=a.panel:getUIByName("Label_reward1")a.lb_reward2=a.panel:getUIByName("Label_reward2")a.
pl_rewardIcon2=a.panel:getUIByName("Panel_rewardIcon2")a.checkBox_tiaoguo=a.panel:getUIByName("CheckBox_tiaoguo")local
function b(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then if a.proxy:checkQuickAttack()then a.proxy.isQuickAttack=true a.proxy:
setSoaringCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)else a.
checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)end elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.
isQuickAttack=false a.proxy:setSoaringCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.soundConst.
SOUND_SELECTED)end end a.checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)a.checkBox_tiaoguo:addEventListenerCheckBox(
b)end function setData(a,b)a.data=b a.record=b["record"]if a.record.monster then local c=g.databaseManager.monsterTmplReader:
getRowById(a.record.monster)a:_initSkill(c)a:addArmature(a.record.monster)end a.lb_reward1:setText(a.record["reward"][1][3])a
.lb_reward2:setText(a.record["reward"][2]and a.record["reward"][2][3]or"")if a.record["reward"][2]then local d=g.
priceIconFactory:createIconByTable(a.record["reward"][2],g.priceTypeConst.TYPE_6,false)d:setBgVisible(false)a.pl_rewardIcon2:
addChild(d)end a.pl_bossPosition:setScaleX(a.record["tips_scale"][1])a.pl_bossPosition:setScaleY(a.record["tips_scale"][2])
end _B(_M,"addArmature",6531,"_initSkill",8384,"getSkillDes",6081,"getSkillValue",6263,"createTabEvent",2750,"createTabSound"
,1926)function onChallenge(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.
noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE)if a.close then a:close()end end)return end if a.proxy:defeatTimes()<=0 then if a.
proxy:getCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.soaringCopyBuyNumPanel)else g.alertSuspend:showAlert(
lang("translate_2678"))end return end local b=a.proxy:getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(lang(
"translate_2679"))return end local c=function(b)if a.close then a:close()end end if a.proxy.isQuickAttack then a.proxy:
quickAttack(a.record["id"],c)else a.proxy:attack(a.record["id"],c)end end function getName(a)return g.panelNameConst.
soaringCopyChallageBOSS end end)_R("game/modules/soaringCopy/panel/SoaringCopyChallagePVE",function(...)module(...,_SU
"BasePanel",_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"SoaringCopyProxy=_RM"soaringCopy.SoaringCopyProxy"lastY_init=0
tiaoguoState=false _B(_M,"dispose",965)function ctor(a,b,c)super.ctor(a)if type(c)~="table"then a:abortCtor()return end a.proxy=SoaringCopyProxy:ins()a:initLayout()a:
setData(c)a:setOutSideClose(true)a:panelReady()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_soaringCopy_challage_pve")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.pl_heroPosition=a.panel:getUIByName("Panel_heroPosition")for b=1,5 do a["lb_heroName"..b]=a.panel:
getUIByName("Label_heroName"..b)a["image_hero"..b]=a.panel:getUIByName("Image_hero"..b)a["image_zhenwang"..b]=a.panel:
getUIByName("Image_zhenwang"..b)end a.pl_skill=a.panel:getUIByName("Panel_skill")a._container=a.panel:getUIByName(
"Panel_skill_des")a.lb_reward1=a.panel:getUIByName("Label_reward1")a.lb_reward2=a.panel:getUIByName("Label_reward2")a.lb_des=
a.panel:getUIByName("Label_des")a.pl_rewardIcon2=a.panel:getUIByName("Panel_rewardIcon2")a.checkBox_tiaoguo=a.panel:
getUIByName("CheckBox_tiaoguo")local function c(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then if a.proxy:checkQuickAttack()
then a.proxy.isQuickAttack=true a.proxy:setSoaringCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.
soundConst.SOUND_SELECTED)else a.checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)end elseif c==
CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.isQuickAttack=false a.proxy:setSoaringCopyQuickAttack(a.proxy.isQuickAttack)
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)end end a.checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)a.
checkBox_tiaoguo:addEventListenerCheckBox(c)g.util.addLabelStrokeHex(a.lb_des,"963800",1)end _B(_M,"createTabEvent",2750,
"createTabSound",1926)function onChallenge(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function(
)sendNotification(g.noteConst.NOTE_SOARINGCOPY_SCENE_UPDATE)if a.close then a:close()end end)return end local b=a.proxy:
getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(lang("translate_2682"))return end if a.proxy:defeatTimes()<=0
then if a.proxy:getCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.soaringCopyBuyNumPanel)else g.alertSuspend:
showAlert(lang("translate_2678"))end return end local c=function(b)if a.close then a:close()end end if a.proxy.isQuickAttack
then a.proxy:quickAttack(a.record["id"],c)else a.proxy:attack(a.record["id"],c)end end function setData(a,b)a.data=b a.record
=b["record"]if a.record.monster then a:setMonsterid(a.record.monster)end a.teamInfo=g.databaseManager.teamReader:getRowById(a
.record["monster_team_id"])a.lb_reward1:setText(a.record["reward"][1][3])a.lb_reward2:setText(a.record["reward"][2]and a.
record["reward"][2][3]or"")if a.record["reward"][2]then local c=g.priceIconFactory:createIconByTable(a.record["reward"][2],g.
priceTypeConst.TYPE_6,false)c:setBgVisible(false)a.pl_rewardIcon2:addChild(c)end a:initNpcItem()a.pl_heroPosition:setScaleX(a
.record["tips_scale"][1])a.pl_heroPosition:setScaleY(a.record["tips_scale"][2])end _B(_M,"initNpcItem",8138,"updateNpcState",
6980,"setMonsterid",5075,"addArmature",6532,"setHeroInfo",1834,"_initSkill",8384,"getSkillDes",6081,"getSkillValue",6263)
function getName(a)return g.panelNameConst.soaringCopyChallagePVE end end)_R(
"game/modules/soaringCopy/panel/SoaringCopyChallagePVP",function(...)module(...,_SU"BasePanel",_PS)SoaringCopyProxy=_RM
"soaringCopy.SoaringCopyProxy"GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"function ctor(a,b,c)super.ctor(a)if type(c)~="table"then a:abortCtor()return end a.proxy=SoaringCopyProxy:ins()a:initLayout()a:
setHeroData(c)a:setOutSideClose(true)a:panelReady()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_soaringCopy_challage_pvp")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.lb_reward1=a.panel:getUIByName("Label_reward1")a.lb_reward2=a.panel:getUIByName("Label_reward2")a.
pl_rewardIcon2=a.panel:getUIByName("Panel_rewardIcon2")a.lb_godAnimal=a.panel:getUIByName("Label_godAnimal")a.img_godAnimal=a
.panel:getUIByName("Image_godAnimal")a.pl_heroPosition=a.panel:getUIByName("Panel_heroPosition")a.pl_fighting=a.panel:
getUIByName("Panel_fighting")a.lb_name=a.panel:getUIByName("Label_name")a.lb_lv=a.panel:getUIByName("Label_lv")a.lb_sever=a.
panel:getUIByName("Label_sever")a.lb_des=a.panel:getUIByName("Label_des")a.vipNumber=g.baseNumberImage:new(g.numberImageConst
.VIP_TYPE,-3)a.pl_fighting:addChild(a.vipNumber)a.vipNumber:setAnchorPoint(ccp(0,0))a.checkBox_tiaoguo=a.panel:getUIByName(
"CheckBox_tiaoguo")local function b(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then if a.proxy:checkQuickAttack()then a.proxy.
isQuickAttack=true a.proxy:setSoaringCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.soundConst.
SOUND_SELECTED)else a.checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)end elseif c==CHECKBOX_STATE_EVENT_UNSELECTED
then a.proxy.isQuickAttack=false a.proxy:setSoaringCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.
soundConst.SOUND_SELECTED)end end a.checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)a.checkBox_tiaoguo:
addEventListenerCheckBox(b)g.util.addLabelStrokeHex(a.lb_name,"000000",1)g.util.addLabelStrokeHex(a.lb_des,"963800",1)end
function setHeroData(a,b)a.record=b["record"]a.copyData=b["copyData"]["va_team"]a:addArmature(a.copyData)a.lb_lv:setText(a.
copyData.level)a.lb_sever:setText(string.format("S.%s",a.copyData.server_id%10000))a.lb_name:setText(a.copyData.name)a.
vipNumber:setText(a.copyData.fight_force)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.copyData.quality
)))a.lb_reward1:setText(a.record["reward"][1][3])a.lb_reward2:setText(a.record["reward"][2]and a.record["reward"][2][3]or"")
if a.record["reward"][2]then local c=g.priceIconFactory:createIconByTable(a.record["reward"][2],g.priceTypeConst.TYPE_6,false
)c:setBgVisible(false)a.pl_rewardIcon2:addChild(c)end local d=a.copyData.godAnimalInfo if d then a.img_godAnimal:setVisible(
true)a:addGodAnimalIcon(d["item_template_id"],d["va_item_text"]["star_level"],a.img_godAnimal)local e=g.itemFactory:
getRecord(d.item_template_id)a.lb_godAnimal:setText(string.format("%s%s",e.name,(d["va_item_text"].progress_level>0)and"+"..d
["va_item_text"].progress_level or""))a.lb_godAnimal:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e.quality)))else
a.img_godAnimal:setVisible(false)a.lb_godAnimal:setText("")end a:initHeros()a.pl_heroPosition:setScaleX(a.record["tips_scale"
][1])a.pl_heroPosition:setScaleY(a.record["tips_scale"][2])end _B(_M,"initHeros",8183,"updateNpcState",6979,"createTabEvent",
2750)function onChallenge(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.noteConst
.NOTE_SOARINGCOPY_SCENE_UPDATE)if a.close then a:close()end end)return end if a.proxy:defeatTimes()<=0 then if a.proxy:
getCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.soaringCopyBuyNumPanel)else g.alertSuspend:showAlert(lang(
"translate_2678"))end return end local b=a.proxy:getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(lang(
"translate_2682"))return end local c=function(b)if a.close then a:close()end end if a.proxy.isQuickAttack then a.proxy:
quickAttack(a.record["id"],c)else a.proxy:attack(a.record["id"],c)end end _B(_M,"createTabSound",1926,"addArmature",6259,
"addGodAnimalIcon",6354,"getMotionId",6030)function getName(a)return g.panelNameConst.soaringCopyChallagePVP end _B(_M,
"dispose",3992)end)_R("game/modules/soaringCopy/shop/SoaringCopyShopBuyPanel",function(...)module(...,_SM
"shop.components.shopBuy.ShopBuyPanel",_PS)SoaringCopyShopProxy=_RM"soaringCopy.shop.SoaringCopyShopProxy"function ctor(a,b,
...)super.ctor(a,b,...)a.proxy=SoaringCopyShopProxy:ins()a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)
end _B(_M,"dispose",1024,"showFinished",229)function getName(a)return g.panelNameConst.soaringCopyShopBuyPanel end end)_R(
"game/modules/soaringCopy/shop/SoaringCopyShopPanel",function(...)module(...,_SM"shop.BaseShopPanel",_PS)SoaringCopyShopView=
_RM"soaringCopy.shop.SoaringCopyShopView"function ctor(a,b)super.ctor(a,b)a.panel=SoaringCopyShopView:new({closeCb=function()
a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:panelReady()end _B(_M,"showFinished",2,"dispose"
,2076)function getName(a)return g.panelNameConst.soaringCopyShopPanel end end)_R(
"game/modules/soaringCopy/shop/SoaringCopyShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_SOARINGCOPY a.bindableData=g.mainData.shopSoaringCopyData a:
readCommonQuickBuyData()end end)_R("game/modules/soaringCopy/shop/SoaringCopyShopView",function(...)module(...,_SM
"shop.BaseShopView",_PS)SoaringCopyShopProxy=_RM"soaringCopy.shop.SoaringCopyShopProxy"function ctor(a,b)super.ctor(a,b)a.
proxy=SoaringCopyShopProxy:ins()a:_initShopConfig()a:_initLayout()a:check()a.proxy:checkDataAvialable(function(...)a:init();
end)end function _addNoter(a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_SOARINGCOPY_BUY,a._buy,a
)regNotification(g.shopConst.NOTE_SHOP_SOARINGCOPY_REFRESH,a._refresh,a)end function _removeNoter(a)super._removeNoter(a
)removeNotification(g.shopConst.NOTE_SHOP_SOARINGCOPY_BUY,a)removeNotification(g.shopConst.NOTE_SHOP_SOARINGCOPY_REFRESH,a)
end end)
