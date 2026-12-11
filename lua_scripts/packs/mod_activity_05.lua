local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/activity/actSixyear/actSixYearBoss/ActSixYearBossProxy",function(...)module(...,_SC"BaseProxy",_PS)fightProxy=
require("game.battle.fight.FightProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"_B(_M,"ins",951,"ctor",223)isBeforeDialog
=true isAfterDialog=true timeRefreshFlag=false function essentialData(a)return{g.mainData.sixYearBossData}end function
getSixYearBossCopyReader(a,b)return g.mainData.sixYearBossData:getBossData()end _B(_M,"getSixYearBossConfigReader",888)
function _moduleRequestMethodName(a)return"activityAnniversary6Boss.getInfo"end function parseData(a,b)g.mainData.
sixYearBossData:setData(b)if a.timeRefreshFlag then a.timeRefreshFlag=false end a.isBeforeDialog=g.mainData.configData:
getConfig("isSixYearBossBeforeDialog")a.isAfterDialog=g.mainData.configData:getConfig("isSixYearBossAfterDialog")a.
isQuickAttack=g.mainData.configData:getConfig("isSixYearBossQuickAttack")end function setBeforeDialog(a,b)a.isBeforeDialog=b
g.mainData.configData:setConfig("isSixYearBossBeforeDialog",a.isBeforeDialog)end function setAfterDialog(a,b)a.isAfterDialog=
b g.mainData.configData:setConfig("isSixYearBossAfterDialog",a.isAfterDialog)end function setDevilCopyQuickAttack(a,b)a.
isQuickAttack=b g.mainData.configData:setConfig("isSixYearBossQuickAttack",a.isQuickAttack)end function checkQuickAttack(a,b)
local c=a:getSixYearBossConfigReader()if g.mainData.userdata.vip>=c["skip_VIP_level"]or g.mainData.userdata.level>=c[
"skip_player_level"]then return true end if not b then if c["skip_player_level"]>=999 then g.alertSuspend:showAlert(string.
format(lang("translate_2687"),c["skip_VIP_level"]))else g.alertSuspend:showAlert(string.format(lang("translate_2688"),c[
"skip_VIP_level"],c["skip_player_level"]))end end return false end function getCurHpById(a,b)local c=g.mainData.
sixYearBossData.va_copy["va_cur_hp"]local d=0 for e,f in pairs(c)do d=d+f end return d end function getMonsterHpById(a,b,c)
local d=g.mainData.sixYearBossData.va_copy["va_cur_hp"]return d[tostring(c)]end function getMaxHpById(a,b)local c=g.mainData.
sixYearBossData.va_copy["va_max_hp"]local d=0 for e,f in pairs(c)do d=d+f end return d end function getPlayerInfoById(a,b)
local c=g.mainData.sixYearBossData.va_copy["va_player_extra"]return c end _B(_M,"checkHeroIsOpenByPreId",3508)function
getCopyDataByLayer(a,b)local c=g.mainData.sixYearBossData:getBossData()return{c}end function defeatTimes(a)return g.mainData.
sixYearBossData:defeatTimes()end function getfightNumPriceByConst(a,b)local c=a:getSixYearBossConfigReader().fight_num_price
return g.util.getCostByTimes(c,b)end function getCanBuyTimes(a)return a:getSixYearBossTimesBuyMax()-g.mainData.
sixYearBossData.buy_num end function getSixYearBossTimesBuyMax(a)local b=a:getSixYearBossConfigReader()local c=b.vip_num[1][2
]local d=g.mainData.userdata.vip for e,f in pairs(b.vip_num)do if d>=f[1]then c=f[2]else break end end return c end function
getCopy(a,b,c)a:onGetCopy(nil,nil,b,c)end function onGetCopy(a,b,c,d,e)local f=a:getSixYearBossCopyReader(d)a.pvpData={myInfo
={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData
:getFc(),htid=g.mainData.userdata.utid},oppoInfo={name=f.name,quality=21,fc=2,},}if e then e(b,c,d)end end function
buyAttackTimes(a,b,c,d)local e,f=g.mainData.sixYearBossData:checkIsShow()if e then local h=function(e,f)a:onBuyAttackTimes(e,
f,b,c,d)end g.network:sendMsg("activityAnniversary6Boss.buyAttackTimes",h,{b})else g.alertSuspend:showAlert(f)end end
function onBuyAttackTimes(a,b,c,d,e,f)if b=="ok"then g.costManager:spend({g.priceTypeConst.GOLD,0,e})g.mainData.
sixYearBossData:addBuyNum(d)sendNotification(g.noteConst.NOTE_SIXBOSSCOPY_ATTACKTIMES_UPDATE)end if f then f()end end
function quickAttack(a,b,c)local d=function(d,e)a:onQuickAttack(d,e,b,c)end g.network:sendMsg(
"activityAnniversary6Boss.quickAttack",d,{b})end function onQuickAttack(a,b,c,d,e)if b["code"]and b["code"]=="forward"then a:
checkDataAvialable(function()sendNotification(g.noteConst.NOTE_SIXBOSSCOPY_SCENE_UPDATE)end)if e then e()end return end
fightProxy:clearData()local f=b["battle_result"]g.mainData.sixYearBossData.va_copy["va_cur_hp"]=b["va_cur_hp"]if b.
passCopyReward and#b.passCopyReward>0 then g.rewardManager:addRewardsByFixTb(b["passCopyReward"],false)end if f==1 then if b.
drop and#b.drop>0 then g.rewardManager:addRewardsByFixTb(b["drop"],false)end a:quickAttackSuccessPanel(b,d,e)else a:
quickAttackFailPanel(b,d,e)end if next(b["va_copy"])then g.mainData.sixYearBossData.va_copy=b["va_copy"]end end function
quickAttackFailPanel(a,b,c,d)local e=a:getSixYearBossCopyReader(c)g.mainData.sixYearBossData:addDefeatNum()sendNotification(g
.noteConst.NOTE_SIXBOSSCOPY_ATTACKTIMES_UPDATE)local f=CopyAccountDto:new()f.type=CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE f.
fightReport=b["fightReport"]f.isHideReplay=true f.isHideShowData=true f.reward=b["passCopyReward"]if b["drop"]and#b["drop"]>0
then f.drop=g.util:parseDropsToTable(b["drop"])end f.myInfo=a.pvpData["myInfo"]f.friendInfo=a.pvpData["oppoInfo"]f.battle_bg=
{e["ground_id"]}f.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel)sendNotification(g.noteConst.
NOTE_SIXBOSSCOPY_SCENE_UPDATE)if d then d(b)end end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})end function
quickAttackSuccessPanel(a,b,c,d)local e={}e[1]=CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE e[2]=CopyAccountDto.
TYPE_SIXYEARBOSS_COPY_PVE e[3]=CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE local f=a:getSixYearBossCopyReader(c)g.mainData.
sixYearBossData:addDefeatNum()sendNotification(g.noteConst.NOTE_SIXBOSSCOPY_ATTACKTIMES_UPDATE)local h=CopyAccountDto:new()h.
type=e[f["type"]]h.drop=b["passCopyReward"]if b["drop"]and#b["drop"]>0 then for i,j in pairs(b["drop"])do table.insert(h.drop
,j)end end h.myInfo=a.pvpData["myInfo"]h.friendInfo=a.pvpData["oppoInfo"]h.fightReport=b["fightReport"]h.battle_bg={f[
"ground_id"]}h.isHideShowData=true h.isHideReplay=true h.backCb=function()g.moduleManager.close(g.panelNameConst.
copySuccessPanel)sendNotification(g.noteConst.NOTE_SIXBOSSCOPY_SCENE_UPDATE)if d then d(b)end end g.moduleManager.open(g.
panelNameConst.copySuccessPanel,{dto=h})end function attack(a,b,c)local d,e=g.mainData.sixYearBossData:checkIsShow()if d then
local f=function(d,e)a:onAttack(d,b,c)end g.network:sendMsg("activityAnniversary6Boss.attack",f,{b})else g.alertSuspend:
showAlert(e)end end function onAttack(a,b,c,d)if d then d()end if b["code"]and b["code"]=="forward"then a:checkDataAvialable(
function()sendNotification(g.noteConst.NOTE_SIXBOSSCOPY_SCENE_UPDATE)end)return end if not b or not b["battleInfo"]then
return end fightProxy:clearData()fightProxy:setFightData(b)local e=false local f=nil local h=nil local i=a:
getSixYearBossConfigReader()local j=g.mainData.userdata.vip local k=g.mainData.userdata.level e=true if j>=i["skip_VIP_level"
]or k>=i["skip_player_level"]then else h=i["skip_round"]if i["skip_player_level"]>=999 then f=string.format(lang(
"translate_2689"),i["skip_VIP_level"],g.util:getChineseByNum(h))else f=string.format(lang("translate_2690"),i[
"skip_VIP_level"],i["skip_player_level"],g.util:getChineseByNum(h))end end local l=a:getSixYearBossCopyReader(c)local m=l.
_fightInfo local n=l.attackControls local o={bgPic={l["ground_id"]},isJump=true,jumpRound=h,jumpConditionStr=f,
isShowBarrageBtn=true,fightCondition={{1,l["round_limit"]}}}fightProxy:setFightBaseData(o)g.battleManager:creatFight(g.
fightConst.SIXYEAR_BOSS_COPY_FIGHT,{copyId=c})end function pass(a,b,c,d)local e=function(e,f)a:onPass(e,f,b,c,d)end g.network
:sendMsg("activityAnniversary6Boss.pass",e,{c})end function onPass(a,b,c,d,e,f)local h=b["battle_result"]g.mainData.
sixYearBossData.va_copy["va_cur_hp"]=b["va_cur_hp"]if b["passCopyReward"]and#b["passCopyReward"]>0 then g.rewardManager:
addRewardsByFixTb(b["passCopyReward"],false)end g.mainData.sixYearBossData:addDefeatNum()sendNotification(g.noteConst.
NOTE_SIXBOSSCOPY_ATTACKTIMES_UPDATE)if b["va_copy"]then if next(b["va_copy"])then g.mainData.sixYearBossData.va_copy=b[
"va_copy"]end end if f then f(b,c)end end function fightSuccess(a,b,c)local d={}d[1]=CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE
d[2]=CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE d[3]=CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE local e=a:
getSixYearBossCopyReader(c)local f=function(c,f)local h=CopyAccountDto:new()h.type=d[e["type"]]h.drop=c["passCopyReward"]if c
["drop"]and#c["drop"]>0 then for i,j in pairs(c["drop"])do table.insert(h.drop,j)end end if c["drop"]and#c["drop"]>0 then g.
rewardManager:addRewardsByFixTb(c["drop"],false)end h.myInfo=a.pvpData["myInfo"]h.friendInfo=a.pvpData["oppoInfo"]h.battle_bg
={e["ground_id"]}h.fightReport=b g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=h})end a:pass(c,b,f)end function
fightFailed(a,b,c)local d=a:getSixYearBossCopyReader(c)local e=function(c,e)local f=CopyAccountDto:new()f.type=CopyAccountDto
.TYPE_SIXYEARBOSS_COPY_PVE f.battle_bg={d["ground_id"]}f.reward=c["passCopyReward"]if c["drop"]and#c["drop"]>0 then f.drop=g.
util:parseDropsToTable(c["drop"])g.rewardManager:addRewardsByFixTb(f.drop,false)end f.myInfo=a.pvpData["myInfo"]f.friendInfo=
a.pvpData["oppoInfo"]f.battle_bg={d["ground_id"]}f.fightReport=b g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})
end a:pass(c,b,e)end end)_R("game/modules/activity/actSixyear/actSixYearBoss/component/ActSixYearBossCopyBoss",function(...
)module(...,_SU"BaseUI",_PS)ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"SixYearBossCopyProxy=_RM
"activity.actSixyear.actSixYearBoss.ActSixYearBossProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"_B(_M,"dispose",3555)
function ctor(a)super.ctor(a)a.proxy=SixYearBossCopyProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:
new("UI_activity_6years_bossplace")a:addChild(a.panel)a.Label_hpNum=a.panel:getUIByName("Label_hpNum")a.ProgressBar_HP=a.
panel:getUIByName("ProgressBar_HP")a.Panel_player=a.panel:getUIByName("Panel_player")a.Panel_fire=a.panel:getUIByName(
"Panel_fire")a.Panel_hit=a.panel:getUIByName("Panel_hit")a.Label_timeshow=a.panel:getUIByName("Label_timeshow")a.
Image_progressBg=a.panel:getUIByName("Image_progressBg")a.Panel_seal=a.panel:getUIByName("Panel_seal")a.label_time_num=a.
panel:getUIByName("Label_timeshow")a.Panel_seal:setVisible(false)a.dotWidget=a.panel:getUIByName("Image_jindutiao")a.
dotWidget:setAnchorPoint(ccp(.8,0.5))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.
_bar=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_HP"),a.dotWidget)g.util.addLabelStrokeHex(a.Label_hpNum,"000000",
1)end _B(_M,"setData",7347,"creatLessTime",4846,"getActOverTime",3331,"_lessTimerChangeFunc",2692,"_lessTimerComplete",523,
"addMonster",7220,"createTabEvent",2757,"createTabSound",2003)function chllageBoss(a)if a.proxy.timeRefreshFlag then a.proxy:
checkDataAvialable(function()sendNotification(g.noteConst.NOTE_SIXBOSSCOPY_SCENE_UPDATE)end)return end local b=a.proxy:
getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(lang("translate_2686"))return end local c,d=g.mainData.
sixYearBossData:checkIsShow()if not c then g.alertSuspend:showAlert(d)return end local e=a.record.id local f=function(b,c)g.
moduleManager.open(g.panelNameConst.actSixYearBossChallageBOSS,{record=a.record})end a.proxy:getCopy(e,f)end _B(_M,
"createInstance",239)end)_R("game/modules/activity/actSixyear/actSixYearBoss/panel/ActSixYearBossCopyBuyNumPanel",function(
...)module(...,_SU"BasePanel",_PS)SixYearBossCopyProxy=_RM"activity.actSixyear.actSixYearBoss.ActSixYearBossProxy"_B(_M,
"dispose",965)function ctor(a)super.ctor(a)a.num=1 a.cost=0 a.proxy=SixYearBossCopyProxy:ins()a.buyNum=g.mainData.
sixYearBossData.buy_num a:initLayout()a:setOutSideClose(true)end _B(_M,"initLayout",7393,"createTabEvent",7008)function
onConfirm(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.noteConst.
NOTE_SIXBOSSCOPY_SCENE_UPDATE)if a.close then a:close()end end)return end if a.proxy:getCanBuyTimes()<=0 then if g.mainData.
userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang("translate_2680"))return end
local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local c={cancelCb=nil,sureCb=b,tip1=lang(
"dota_buy_attack_tip4"),tip2=string.format(lang("dota_buy_vip")),cancelBtnText=lang("dota_buy_vip_think"),sureBtnText=lang(
"dota_buy_vip_recharge")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)return end if a.num==0 then g.alertSuspend
:showAlert(lang("translate_2681"))return end local d=a:getPriceByNum(a.num)if not g.costManager:isCostEnough({g.
priceTypeConst.GOLD,0,d},true)then return end local e=function()g.alertSuspend:showAlert(lang("qw_33"))AudioEngine.
playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)a:close()end a.proxy:buyAttackTimes(a.num,d,e)end _B(_M,"getPriceByNum",4879,
"reduceNum",5231,"addNum",5809,"createTabSound",6066)function getName(a)return g.panelNameConst.actSixYearBossBuyNumPanel end
end)_R("game/modules/activity/actSixyear/actSixYearBoss/panel/ActSixYearBossCopyChallageBoss",function(...)module(...,_SU
"BasePanel",_PS)SixYearBossCopyProxy=_RM"activity.actSixyear.actSixYearBoss.ActSixYearBossProxy"lastY_init=0 _B(_M,"dispose",
965)function ctor(a,b,c)super.ctor(a)a.proxy=SixYearBossCopyProxy:ins()a:initLayout()a:setData(c)a:setOutSideClose(true)end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_6years_boss_challage")a:addWidget(a.panel)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.pl_bossPosition=a.panel:getUIByName("Panel_BossPosition")
a._container=a.panel:getUIByName("Panel_skill_des")a.lb_reward1=a.panel:getUIByName("Label_reward1")a.lb_reward2=a.panel:
getUIByName("Label_reward2")a.pl_rewardIcon1=a.panel:getUIByName("Panel_rewardIcon1")a.pl_rewardIcon2=a.panel:getUIByName(
"Panel_rewardIcon2")a.lb_killreward1=a.panel:getUIByName("Label_killreward1")a.lb_killreward2=a.panel:getUIByName(
"Label_killreward2")a.pl_killrewardIcon1=a.panel:getUIByName("Panel_killrewardIcon1")a.pl_killrewardIcon2=a.panel:
getUIByName("Panel_killrewardIcon2")a.checkBox_tiaoguo=a.panel:getUIByName("CheckBox_tiaoguo")local function b(b,c)if c==
CHECKBOX_STATE_EVENT_SELECTED then if a.proxy:checkQuickAttack()then a.proxy.isQuickAttack=true a.proxy:
setDevilCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)else a.checkBox_tiaoguo:
setSelectedState(a.proxy.isQuickAttack)end elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.isQuickAttack=false a.proxy
:setDevilCopyQuickAttack(a.proxy.isQuickAttack)AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)end end a.
checkBox_tiaoguo:setSelectedState(a.proxy.isQuickAttack)a.checkBox_tiaoguo:addEventListenerCheckBox(b)end function setData(a,
b)if type(b)~="table"or type(b["record"])~="table"then return end a.data=b a.record=b["record"]if a.record.monster then local
c=g.databaseManager.monsterTmplReader:getRowById(a.record.monster)a:_initSkill(c)a:addArmature(a.record.monster)end a.
lb_reward1:setText(a.record["reward"][1][3])a.lb_reward2:setText(a.record["reward"][2][3])local d=g.priceIconFactory:
createIconByTable(a.record["reward"][1],g.priceTypeConst.TYPE_6,false)d:setBgVisible(false)a.pl_rewardIcon1:addChild(d)local
e=g.priceIconFactory:createIconByTable(a.record["reward"][2],g.priceTypeConst.TYPE_6,false)e:setBgVisible(false)a.
pl_rewardIcon2:addChild(e)for f,h in pairs(a.record["kill_reward"])do local i=g.priceIconFactory:createIconByTable(h,g.
priceTypeConst.TYPE_6,false)i:setBgVisible(false)a["pl_killrewardIcon"..f]:addChild(i)a["lb_killreward"..f]:setText(h[3])end
a.pl_bossPosition:setScaleX(a.record["tips_scale"][1])a.pl_bossPosition:setScaleY(a.record["tips_scale"][2])end _B(_M,
"addArmature",6531,"_initSkill",8384,"getSkillDes",6081,"getSkillValue",6263,"createTabEvent",2750,"createTabSound",1926)
function onChallenge(a)if a.proxy.timeRefreshFlag then a.proxy:checkDataAvialable(function()sendNotification(g.noteConst.
NOTE_SIXBOSSCOPY_SCENE_UPDATE)if a.close then a:close()end end)return end if a.proxy:defeatTimes()<=0 then if a.proxy:
getCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.actSixYearBossBuyNumPanel)else g.alertSuspend:showAlert(lang(
"translate_2678"))end return end local b=a.proxy:getCurHpById(a.record.id)if b<=0 then g.alertSuspend:showAlert(lang(
"translate_2679"))return end local c=function(b)if a.close then a:close()end end if a.proxy.isQuickAttack then a.proxy:
quickAttack(a.record["id"],c)else a.proxy:attack(a.record["id"],c)end end function getName(a)return g.panelNameConst.
actSixYearBossChallageBOSS end end)_R("game/modules/activity/actSixyear/actSixYearFund/ActSixYearFundMainPanel",function(...
)module(...,_SU"BasePanel",_PS)ActSixYearFundProxy=_RM"activity.actSixyear.actSixYearFund.ActSixYearFundProxy"
ActSixYearFundCell=_RM"activity.actSixyear.actSixYearFund.components.ActSixYearFundCell"ActivityItemCell=_RM
"activity.cell.ActivityItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"TabButtonList=_RU"TabButtonList"UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b,c)super.ctor(a)a._data=
c a._proxy=ActSixYearFundProxy:ins()a._proxy:checkDataAvialable(function(...)a:dataReady()end)end function dataReady(a)a.
items={}a._cur_type=nil a:loadRes()a:addNoter()a:panelReady()a:initLayout()a:updateLayout()end function addNoter(a
)regNotification(g.noteConst.NOTE_SIX_YEAR_FUND_UPDATE_RED,a.updateLayout,a)end function removeNoter(a)if hasNotification(g.
noteConst.NOTE_SIX_YEAR_FUND_UPDATE_RED,a)then removeNotification(g.noteConst.NOTE_SIX_YEAR_FUND_UPDATE_RED,a)end end _B(_M,
"loadRes",1699)function getName(a)return g.panelNameConst.actSixYearFundMainPanel end _B(_M,"removeRes",1706)function
initLayout(a)a._panel=g.baseJsonUI:new("UI_activity_6years_weekfund_bg")a:initWidgetVariables(a._panel)a:addWidget(a._panel)a
._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_time=a._panel:getUIByName(
"Label_time")a._img_bg=a._panel:getUIByName("Image_person")g.util.addLabelStroke(a._lb_time,ccc3(0,0,0))a._panel_charge=a.
_panel:getUIByName("Panel_16")a._panel_reward=a._panel:getUIByName("Panel_13")a._btn_buy_reward=a._panel:getUIByName(
"Button_allbuygift")for b=1,8 do local c=a._panel:getUIByName("Label_"..b)g.util.addLabelStroke(c,ccc3(0,0,0))end a:
initCdTimer()a:initRechargeLabel()a:initBtnLabel()a:initTabBtns()a:initListView()a._cur_type=1 a:initLihui()end function
initRechargeLabel(a)local b=g.mainData.actSixYearFundData:getGearNum()for c=1,5 do a._panel:getUIByName("Label_"..(c+1)):
setVisible(false)end end function initBtnLabel(a)local b=g.mainData.actSixYearFundData:getAllDbData()for c,d in ipairs(b)do
local e=a["Label_purchase"..c]e:setText(string.format(lang("translate_2178"),d["price"]*10))local f=a._panel:getUIByName(
"Panel_"..c)if f then local h=g.baseNumberImage:new(g.numberImageConst.FIGHT_BAOJI,0)h:setText(d["price"])h:setScale(0.8)h:
setPosition(ccp(0,-5))f:addChild(h)end end local i=g.mainData.actSixYearFundData:getGearNum()for j=1,5 do a["Button_purchase"
..j]:setVisible(j<=i)end end function initTabBtns(a)local b=g.mainData.actSixYearFundData:getGearNum()a.tabButtons=
TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),
ccc3(0x5c,0x33,0x20))local c={}a.buttonList={}for d=1,b do c[a["Button_purchase"..d]]=function()a:onClickTabButton(d)end
table.insert(a.buttonList,a["Button_purchase"..d])end a.tabButtons:setAllDefaultSound()a.tabButtons:setBtnList(a.buttonList)a
.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.Button_purchase1)end function initListView(a)local b=a._panel:
getUIByName("ListView_reward")a._list_reward_adapter=ListViewWithBaseCellAdapter:new()a._list_reward_adapter:regUI(b,
ActSixYearFundCell,160,5)local c=a._panel:getUIByName("ListView_reward1")a._list_show_adapter=ListViewWithBaseCellAdapter:
new()a._list_show_adapter:regUI(c,ActivityItemCell,125,10,5,120,20)end function initLihui(a)local b=g.mainData.actSixYearData
:getLhIdByName(g.actSixYearConst.ACTIVITY_SIXYEAR_FUND)a.spine=g.spineSpriteManager:getLihuiSprite(b)a["Panel_person2"]:
addChild(a.spine)a.spine:setPosition(ccp(0,0))a.spine:setFlipX(true)a.spine:setScale(1.3)a.spine:getSprite():playAnimation(g.
spineConst.LIHUI,true)end function updateLayout(a)if a._proxy:getIsRechargedByType(a._cur_type)then a._panel_reward:
setVisible(true)a._panel_charge:setVisible(false)a:updateRewardList()else a._panel_reward:setVisible(false)a._panel_charge:
setVisible(true)a:updateRechargeList()end a:updateRed()a:updateBox()end function updateBox(a)if a._box_close_armature then a.
_box_close_armature:removeFromParentAndCleanup(true)a._box_close_armature=nil end if a._box_open_armature then a.
_box_open_armature:removeFromParentAndCleanup(true)a._box_open_armature=nil end local b=""local c=a._proxy:getBoxRewardIsGet(
)local d=a._proxy:checkCanGetBoxReward()if c then b="activity_6years_allbag.png"g.util:shader(a._btn_buy_reward,1)else if d
then b="activity_6years_allbag.png"a._box_open_armature=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a.
_btn_buy_reward)else b="activity_6years_allbag.png"local e=ccp(a._btn_buy_reward:getPosition())end end local f=g.resPathConst
.UiSource.."activity_6years/"..b a._btn_buy_reward:loadTextures(f,f,f)end _B(_M,"updateRed",5698,"initCdTimer",7433)function
getLessTime(a)local b=0 local c=a._proxy:getDbReader()local d=c:getRowById(1)local e=d["charge_time"]local f=a._proxy:
getOpenTime()local h=g.timeManager:getServerTime()b=e*86400+g.timeUtil:getToday0AmTimeStamp(f)-h local i=lang(
"translate_1829")local j=false local k=c:getAllIds()for l,m in pairs(k)do if not a._proxy:getIsRechargedByType(m)then j=true
break end end if not j then i=lang("ui_3101")b=a._proxy:getEndTime()-h end if b<=0 then b=a._proxy:getEndTime()-h i=lang(
"ui_3101")end return b,i end _B(_M,"updateRechargeList",5797)function getShowReviewList(a)local b={}local c=a._proxy:
getDbReader()local d=c:getRowById(a._cur_type)local e={}local f={}for h=1,d["time"]do local i=d["reward"..h]for j,k in
ipairs(i)do if k[1]==g.priceTypeConst.ITEM then local l=k[2]e[l]=(e[l]or 0)+k[3]else local m=k[1]f[m]=(f[m]or 0)+k[3]end end
end local n={}for o,p in pairs(e)do local q={g.priceTypeConst.ITEM,o,p}q.quality=g.priceIconFactory:
getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,o)table.insert(n,q)end table.sort(n,function(a,b)return a.quality>b.quality
end)local r={}for s,t in pairs(f)do local u={s,0,t}table.insert(r,u)end table.sort(r,function(a,b)return a[1]<b[1]end)for v,w
in ipairs(r)do table.insert(b,w)end for x,y in ipairs(n)do table.insert(b,y)end local z={}for A,B in ipairs(b)do local C={B[1
],B[2],B[3],icon_type=g.priceTypeConst.TYPE_5}local D={reward=C,max=#b,type=1,isShowName=true}table.insert(z,D)end return z
end _B(_M,"updateRewardList",1805,"getListData",7381,"sortRewardDataList",5232,"rewardSuccess",189)function onClickTabButton(
a,b)a._cur_type=b a:updateLayout()end function checkReward(a)g.moduleManager.open(g.panelNameConst.actSixYearFundPreviewPanel
,a._cur_type)end _B(_M,"gotoBuy",6750)function buyRewardHandler(a)local b=a._proxy:getDbReader()local c=b:getRowById(1)local
d=c["allbuy_reward"]local e=c["allbuy_type"]if g.util:checkBagsFullByRewards(d)then return end local f={}f["reward"]=d f[
"can_get"]=a._proxy:checkCanGetBoxReward()f["is_receive"]=a._proxy:getBoxRewardIsGet()f["allbuy_type"]=e f["call_back"]=
function()if e==2 then g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=d,sureCb=function(b)a:onChooseCall({
data=b})end})else a._proxy:sendGetBoxReward(function()g.moduleManager.close(g.panelNameConst.actSixYearFundBuyBoxPanel)g.
rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)a:updateBox()end,-1)end
end g.moduleManager.open(g.panelNameConst.actSixYearFundBuyBoxPanel,f)end function onChooseCall(a,b)local c=b.data local d=c.
index local e=a._proxy:getDbReader()local f=e:getRowById(1)local h=f["allbuy_reward"]local i=f["allbuy_type"]local j=function
()g.moduleManager.close(g.panelNameConst.actSixYearFundBuyBoxPanel)g.rewardManager:addRewardsByFixTb({h[d]},false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h[d]})a:updateBox()end a._proxy:sendGetBoxReward(j,d)end _B(_M,
"getReward",6275)function createTabEvent(a)local b={}b["Button_check"]=function()a:checkReward()end b["Button_buy"]=function(
)a:gotoBuy()end b["Button_allbuygift"]=function()a:buyRewardHandler()end b["Button_close"]=function()a:close()end return b
end function createTabSound(a)local b={}b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_buy"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_allbuygift"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_close"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end _B(_M,"removeCdTimer",2562,"clearSpine",4269)function dispose(a)a:removeNoter()a:
removeCdTimer()if a._list_show_adapter then a._list_show_adapter:dispose()end a._list_show_adapter=nil if a.
_list_reward_adapter then a._list_reward_adapter:dispose()end a._list_reward_adapter=nil a._show_list=nil a:clearSpine()a.
_cur_type=nil a._proxy=nil a.datas=nil a:removeRes()super.dispose(a)end end)_R(
"game/modules/activity/actSixyear/actSixYearFund/ActSixYearFundProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",
951,"ctor",223)function essentialData(a)return{g.mainData.actSixYearFundData}end _B(_M,"_moduleRequestMethodName",2,
"_moduleRequestArgs",37)function getOpenTime(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEAR_FUND).
startTime end function getEndTime(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEAR_FUND).endTime end
function getDbReader(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEAR_FUND)end function
getRechargeTimeByType(a,b)local c=g.mainData.actSixYearFundData if not c["recharge"]then return 0 end return c["recharge"][
tostring(b)]or 0 end _B(_M,"getIsRechargedByType",2681)function getRewardDataByType(a,b)local c=g.mainData.actSixYearFundData
return c["rewardRecInfo"][tostring(b)]end function getIsReceiveByTypeAndDay(a,b,c)local d=a:getRewardDataByType(b)local e=
function(a,b)for c,d in ipairs(a)do if d==b then return true end end end if d then local f=e(d,tonumber(c))return f end
return false end function getIsCanReceiveByTypeAndDay(a,b,c)local d=a:getIsRechargedByType(b)if not d then return end local e
=a:getIsReceiveByTypeAndDay(b,c)if e then return end local f=a:getRechargeTimeByType(b)local h=g.mainData.actSixYearFundData
local i=g.timeUtil:getToday0AmTimeStamp(a:getOpenTime())local j=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime()
)if math.ceil((j+1-i)/86400)>=c then return true end end _B(_M,"getCanGetRewardByType",5868)function getBoxRewardIsGet(a)
local b=g.mainData.actSixYearFundData local c=b["recAllBuyReward"]return c end function checkCanGetBoxReward(a,b)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_SIXYEAR_FUND)then if b then g.alertSuspend:showAlert(lang("newYear_5"))end
return end if a:getBoxRewardIsGet()then if b then g.alertSuspend:showAlert(lang("activity_binding_reward"))end return false
end local c=a:getDbReader()local d=c:getAllIds()for e,f in pairs(d)do if not a:getIsRechargedByType(f)then return false end
end return true end function sendGetBoxReward(a,b,c)if not a:checkCanGetBoxReward(true)then return end g.network:sendMsg(g.
netConst.CS_SIXYEAR_FUND_RECALLBUYREWARD,function(a,c)if a=="ok"then g.mainData.actSixYearFundData["recAllBuyReward"]=true if
g.mainData.actSixYearFundData.rpNode_all_reward then g.mainData.actSixYearFundData.rpNode_all_reward:clearState()end
sendNotification(g.noteConst.NOTE_SIX_YEAR_FUND_UPDATE_RED)if b then b()end end end,{c})end function getReward(a,b,c,d,e)if
not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIXYEAR_FUND)then g.alertSuspend:showAlert(lang("newYear_5"))return end
local f=function(d,f)a:onGetReward(d,b,c,e)end g.network:sendMsg(g.netConst.CS_SIXYEAR_FUND_RECREWARD,f,{b,c,d})end function
onGetReward(a,b,c,d,e)local f=a:getRewardDataByType(c)local h=g.timeManager:getServerTime()local i=a:getOpenTime()local j=g.
timeUtil:getToday0AmTimeStamp(i)local k=g.mainData.actSixYearFundData if not f then k["rewardRecInfo"][tostring(c)]={}table.
insert(k["rewardRecInfo"][tostring(c)],d)else table.insert(k["rewardRecInfo"][tostring(c)],d)end if g.mainData.
actSixYearFundData["rpNode_"..c]then g.mainData.actSixYearFundData["rpNode_"..c]:clearState()end if e then e()end
sendNotification(g.noteConst.NOTE_SIX_YEAR_FUND_UPDATE_RED)end end)_R(
"game/modules/activity/actSixyear/actSixYearFund/components/ActSixYearFundBuyBoxPanel",function(...)module(...,_SU"BasePanel"
,_PS)ActivityItemCell=_RM"activity.cell.ActivityItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,
"dispose",994)function clearData(a)a._data=nil a.items={}a.rewardList:removeAllItems()end _B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c a.items={}a:initLayout()a:setOutSideClose(true)a:addNoter()end function
initLayout(a)a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")a:addWidget(a._panel)a._panel:addEvent(a:createEventTab())a.
_panel:addTouchBeginSoundMap(a:createTabSound())a.rewardList=a._panel:getUIByName("Panel_mid")a:_initItemContainer(a.
rewardList)local b=a._panel:getUIByName("Label_title")b:setText(a._data.title or lang("translate_1827"))a._btn_reward=a.
_panel:getUIByName("Button_confirm")local c=0 if a._data["allbuy_type"]==2 then c=20 end for d,e in ipairs(a._data["reward"])
do local f=ActivityItemCell:new()local h={reward=e,max=#a._data["reward"],type=a._data["allbuy_type"],icon_type=g.
priceTypeConst.TYPE_4}f:setData(h,d)a._itemContainer:addChild(f)local i=5+((110+c)*(d-1))f:setPosition(ccp(i,5))a.items[d]=f
end a._itemContainer:setSize(CCSizeMake(10+((110+c)*#a._data["reward"])-c,110))local j=a._panel:getUIByName(
"Label_information")local k=a._panel:getUIByName("Label_num")local l=a._panel:getUIByName("Label_information2")j:setText("")l
:setText("")local m=a._data["tips"]or lang("translate_1828")k:setText(m)local n=a._data["can_get"]local o=a._data[
"is_receive"]if o then a._btn_reward:setTitleText(lang("have_get_reward"))a._btn_reward:setTouchEnabled(false)g.util:shader(a
._btn_reward,1)else if n then a._btn_reward:setTitleText(lang("get_reward"))a._btn_reward:setTouchEnabled(true)g.util:shader(
a._btn_reward,0)else a._btn_reward:setTitleText(lang("get_reward"))a._btn_reward:setTouchEnabled(false)g.util:shader(a.
_btn_reward,1)end end a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)end _B(_M,"_initItemContainer",2289,"getReward",1799
,"createEventTab",2616,"createTabSound",1933)function getName(a)return g.panelNameConst.actSixYearFundBuyBoxPanel end end)_R(
"game/modules/activity/actSixyear/actSixYearFund/components/ActSixYearFundCell",function(...)module(...,_SU"BaseListViewCell"
,_PS)ActSixYearFundProxy=_RM"activity.actSixyear.actSixYearFund.ActSixYearFundProxy"ActivityItemCell=_RM
"activity.cell.ActivityItemCell"_B(_M,"dispose",1871,"ctor",3908)function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_6years_weekfund_days_show")a:addChild(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:
addTouchBeginSoundMap(a:createTabSound())a._lb_day=a._panel:getUIByName("Label_day")a._btn_reward=a._panel:getUIByName(
"Button_get")a._lb_reward=a._panel:getUIByName("Label_get")a.rewardLV=a._panel:getUIByName("ListView_reward")a.rewardLV:
setBounceEnabled(false)g.util.addLabelStroke(a._lb_reward,ccc3(179,42,0))a._img_get=a._panel:getUIByName("Image_get")end _B(
_M,"setData",8113,"clearData",1073,"setBtnState",7810,"onChooseCall",3746)function onGet(a,b)local c=function()if b==nil then
g.rewardManager:addRewardsByFixTb(a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)else g.
rewardManager:addRewardsByFixTb({a.reward[b]},false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[b]}
)end if a.cbFn then a.cbFn()end end if b==nil then a._proxy:getReward(a.recharge_type,a.id,-1,c)else a._proxy:getReward(a.
recharge_type,a.id,b,c)end end _B(_M,"getReward",6275,"createTabEvent",2624,"createTabSound",1945)end)_R(
"game/modules/activity/actSixyear/actSixYearFund/components/ActSixYearFundPreviewPanel",function(...)module(...,_SU
"BasePanel",_PS)ActSixYearFundProxy=_RM"activity.actSixyear.actSixYearFund.ActSixYearFundProxy"ActSixYearFundReviewCell=_RM
"activity.actSixyear.actSixYearFund.components.ActSixYearFundReviewCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"dispose",4071)function ctor(a,b,c)super.ctor(a)a._proxy=ActSixYearFundProxy:ins()a.
_recharge_id=c a:initLayout()a:setOutSideClose(true)a:panelReady()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_6years_weekfund_reward")a:addWidget(a._panel)g.util.addLabelStroke(a._panel:getUIByName("Label_showtitle"),ccc3(
79,32,0))local b=a._panel:getUIByName("ListView_rewardshow")a._list_apapter=ListViewWithBaseCellAdapter:new()a._list_apapter:
regUI(b,ActSixYearFundReviewCell,160,5)local c=a:getListData()a._list_apapter:resetData(c)end _B(_M,"getListData",6723)
function getName(a)return g.panelNameConst.actSixYearFundPreviewPanel end end)_R(
"game/modules/activity/actSixyear/actSixYearFund/components/ActSixYearFundReviewCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActSixYearFundProxy=_RM"activity.actSixyear.actSixYearFund.ActSixYearFundProxy"ActivityItemCell=_RM
"activity.cell.ActivityItemCell"_B(_M,"dispose",1871,"ctor",3908)function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_6years_weekfund_days")a:addChild(a._panel)a._lb_day=a._panel:getUIByName("Label_day")a._btn_reward=a._panel:
getUIByName("Button_get")a._lb_reward=a._panel:getUIByName("Label_get")a.rewardLV=a._panel:getUIByName("ListView_reward")a.
rewardLV:setBounceEnabled(false)a.rewardLV:setSize(CCSizeMake(550,110))g.util.addLabelStroke(a._lb_reward,ccc3(179,42,0))a.
_img_get=a._panel:getUIByName("Image_get")end _B(_M,"setData",8119,"clearData",1073)end)_R(
"game/modules/activity/actSixyear/actSixYearShop/ActSixYearShopBuyPanel",function(...)module(...,_SU"BasePanel",_PS)
ActSixYearShopProxy=_RM"activity.actSixyear.actSixYearShop.ActSixYearShopProxy"PageNavigator=_RU"PageNavigatorUI"function
ctor(a,b,...)super.ctor(a,b,...)a.proxy=ActSixYearShopProxy:ins()a:_addNoter()a:initLayout()local c={...} if not c[1] then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.iteminfo=c[1]a:
setBuyInfo(a.iteminfo)end function _addNoter(a)if not hasNotification(g.noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a)then
regNotification(g.noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a.close,a)end end function _removeNoter(a)if hasNotification(g.
noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a)then removeNotification(g.noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a)end end _B(_M,
"initLayout",8357)function setBuyInfo(a,b)a.icon=g.priceIconFactory:createIconByTable(b.rewardFormat,g.priceTypeConst.TYPE_5,
true)a.image_icon:addChild(a.icon)if b.item_type==g.priceTypeConst.ITEM then a.label_name:setText(b.itemData.dbItem.name)a.
label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.dbItem.quality)))a.label_ownNum:setText(g.
mainData.bagData:getNumByTempId(b.itemData.templateId))elseif b.item_type==g.priceTypeConst.HERO then a.label_name:setText(b.
itemData.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.init_quality)))a.label_ownNum:
setText(g.mainData.herosData:getHtidNum(b.itemData.id))elseif b.item_type==g.priceTypeConst.FASHION then a.label_name:
setText(b.itemData.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.itemData.quality)))local c=0
if g.mainData.userdata.dress_info[b.itemData.id]then c=1 end a.label_ownNum:setText(c)else a.label_name:setText(g.
priceIconFactory:getPriceNameByTypeAndID(b.item_type,0))local d,e=g.spendManager:checkIsEnoughByInfo(b.item_type,0,false)a.
label_ownNum:setText(e)end if b:getCanExchangeNum()<=0 then a.label_today:setVisible(false)else a.label_today:setVisible(true
)local f if b.itemDb.refresh_type==1 then f=""elseif b.itemDb.refresh_type==2 then f=lang("ui_259")elseif b.itemDb.
refresh_type==3 then f=lang("shop_item_ui_status_tip3")elseif b.itemDb.refresh_type==4 then f=lang("translate_3455")end a.
label_today:setText(string.format(lang("translate_3456"),f,b:getCanExchangeNum(),b.itemDb.exchange_num))end a._pageNavigator:
regPageInfo(a:getBuyTimes(),1)a._pageNavigator:setCurrentPage(1)local h=function(c)a:setPriceStatus(b,c)end a._pageNavigator:
addPageChangeCb(h)a:setPriceStatus(b,1)end function getBuyTimes(a)local b=a.iteminfo:getCostItemMap()local c=1 for d,e in
ipairs(b)do if e["priceType"]and e["priceType"]==g.priceTypeConst.ITEM then local f=0 if g.itemFactory:getItemTypeByTid(e[
"priceId"])==g.itemConsts.ITEM_TYPE_ARM then f=g.mainData.bagData:getArmNumByTempId(e["priceId"])elseif g.itemFactory:
getItemTypeByTid(e["priceId"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then f=g.mainData.bagData:getGodAnimalNumByTempId(e[
"priceId"])else f=g.mainData.bagData:getNumByTempId(e["priceId"])end local h=math.floor(f/e["price"])if d==1 then c=h else if
h<c then c=h end end end end local i=a.iteminfo:getCanExchangeNum()if i<c then c=i end return c end function setPriceStatus(a
,b,c)a.label_num:setText(c)local d=b:getCostItemMap()if d[1]then local e=d[1]a["label_costNum".. 1]:setText(e["price"]*c)a[
"img_smallIcon".. 1]:loadTexture(e["goldTypeIconPath"])end if d[2]then local f=d[2]a.panel_price2:setVisible(true)a[
"label_costNum".. 2]:setText(f["price"]*c)a["img_smallIcon".. 2]:loadTexture(f["goldTypeIconPath"])else a.panel_price2:
setVisible(false)a.label_cost:setPositionY(a._labelposY-20)a["label_costNum".. 2]:setPositionY(a._labelposY-20)a[
"img_smallIcon".. 2]:setPositionY(a._labelposY-40)end if#d==1 then a.label_cost:setPositionY(a.label_costNum1:getPositionY())
end end _B(_M,"createTabEvent",6866,"createTabSound",6065)function min(a)a._pageNavigator:setCurrentPage(1)a:setPriceStatus(a
.iteminfo,a._pageNavigator:getCurrentPage())end function max(a)a._pageNavigator:setCurrentPage(a:getBuyTimes(a.iteminfo))a:
setPriceStatus(a.iteminfo,a._pageNavigator:getCurrentPage())end function shopBuy(a)local b=a._pageNavigator:getCurrentPage()a
.proxy:shopBuy(a.iteminfo,b)a:close()end function addTen(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+
10)a:setPriceStatus(a.iteminfo,a._pageNavigator:getCurrentPage())end function reduceTen(a)a._pageNavigator:setCurrentPage(a.
_pageNavigator:getCurrentPage()-10)a:setPriceStatus(a.iteminfo,a._pageNavigator:getCurrentPage())end function dispose(a)a.
panel=nil a._pageNavigator=nil a:_removeNoter()super.dispose(a)end function getName(a)return g.panelNameConst.
actSixYearShopBuyPanel end end)_R("game/modules/activity/actSixyear/actSixYearShop/ActSixYearShopMainPanel",function(...
)module(...,_SU"BasePanel",_PS)ActSixYearShopProxy=_RM"activity.actSixyear.actSixYearShop.ActSixYearShopProxy"ShopItemUI=_RM
"activity.actSixyear.actSixYearShop.shopCell.ShopItemUI"ResourceItem=_RM
"activity.actSixyear.actSixYearShop.components.ResourceItem"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function ctor(a,b,c)
super.ctor(a)a.proxy=ActSixYearShopProxy:ins()a._data=c AudioEngine.playEffectByID(g.soundConst.SOUND_ACT_SIX_SHOP_ENTER)a.
proxy:checkDataAvialable(function(...)a:dataReady()end)end function dataReady(a)if g.mainData.shopActSixYearData:isOpen()==
false then return end if g.mainData.shopActSixYearData:showRedPoint()and g.mainData.shopActSixYearData.isNotShowRed==false
then g.mainData.shopActSixYearData.isNotShowRed=true end g.mainData.shopActSixYearData:refreshStage()a:addNoter()a:
panelReady()a:_initLayout()a:_initLastTimer()end function addNoter(a)regNotification(g.noteConst.ACT_SIX_YEAR_SHOP_BUY,a._buy
,a)regNotification(g.noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a._refresh,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.
regBagDataChange,a)end function removeNoter(a)if hasNotification(g.noteConst.ACT_SIX_YEAR_SHOP_BUY,a)then removeNotification(
g.noteConst.ACT_SIX_YEAR_SHOP_BUY,a)end if hasNotification(g.noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a)then removeNotification(g.
noteConst.ACT_SIX_YEAR_SHOP_REFRESH,a)end if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then removeNotification(g.
noteConst.BAG_DATA_CHANGE,a)end end function getName(a)return g.panelNameConst.actSixYearShopMainPanel end _B(_M,
"createTabEvent",2609,"createTabSound",1930)function _initLayout(a)g.assetManager:addSpriteFrameByName("shop")a.panel=g.
baseJsonUI:new("UI_activity_6years_exchange")a:initWidgetVariables(a.panel)a:addWidget(a.panel)local b=a:createTabEvent()a.
panel:addEvent(b)a.panel:addTouchBeginSoundMap(a:createTabSound())a.Panel_location=a.panel:getUIByName("Panel_location")a.
img_mainBg=a.panel:getUIByName("Image_mainBg")a.img_title=a.panel:getUIByName("Image_word_title")a.panel_note=a.panel:
getUIByName("Panel_free")a.lb_note=a.panel:getUIByName("Label_autoDes")g.util.addLabelStrokeHex(a.lb_note,"421f1b",2)a.
lb_time=a.panel:getUIByName("Label_timeshow")g.util.addLabelStrokeHex(a.lb_time,"421f1b",2)a.Label_tips=a.panel:getUIByName(
"Label_tips")g.util.addLabelStrokeHex(a.Label_tips,"9a321e")a.listview=a.panel:getUIByName("ListView_show")a.img_talk=a.panel
:getUIByName("Image_talk")a.lb_talk=a.panel:getUIByName("Label_talk")a.img_pic=a.panel:getUIByName("Image_picture")a:
_initListView()a:_refreshListView()a:refreshCost()a:initLihui()end function initLihui(a)local b=g.mainData.actSixYearData:
getLhIdByName(g.actSixYearConst.ACTIVITY_SIXYEAR_SHOP)a.spine=g.spineSpriteManager:getLihuiSprite(b)a["Panel_person1"]:
addChild(a.spine)a.spine:setPosition(ccp(0,0))a.spine:setScale(1.0)a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end function _initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,nil,265,
3,3,214,13)a._listViewAdapter:regCellCreater(a.cellCreater,a)end function _refreshListView(a)local b=a.proxy:getItemsData()a.
_listViewAdapter:resetData(b)a:_startMotion(a._listViewAdapter,0.06)end _B(_M,"cellCreater",5484)function _shopSelect(a,b)a.
buyPanel=g.panelNameConst.actSixYearShopBuyPanel g.moduleManager.open(g.panelNameConst.actSixYearShopBuyPanel,b)end function
_startMotion(a,b,c)if c==nil then c=0.03 end b:setTouchMovedEnabled(false)local function d()b:setTouchMovedEnabled(true)end g
.motionManager:showItemsByStep(b:getShowAllCell(),d,c)end function _initLastTimer(a)a:_initCloseTime()a:_initRefreshTime()end
_B(_M,"_initCloseTime",4446,"_lessTimerChangeFunc",1379,"_lessTimerCloseComplete",2057)function getCloseLessTime(a)local b=g.
timeManager:getServerTime()local c=g.mainData.shopActSixYearData.end_time-b if c>0 then return c else return 0 end end
function _initRefreshTime(a)a.lb_note:setText(lang("ui_3986"))a._timeCloseLblAdapter:setLessTime(a:getCloseLessTime())end
function _refresh(a,b)local c=a.proxy:getItemsData()a._listViewAdapter:resetData(c)a:_startMotion(a._listViewAdapter)end
function _buy(a,b)if a.buyPanel then g.moduleManager.close(a.buyPanel)end local c=b.data.buyNum local d=b.data.itemInfo local
e={d.rewardFormat[1],d.rewardFormat[2],d.rewardFormat[3]*c}AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.
rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)g.rewardManager:addRewardByFixSingleData(e,false)
local f=a.proxy:getItemsData()a._listViewAdapter:resetData(f)end function refreshCost(a)local b=g.mainData.shopActSixYearData
:getAllCostItem()if a.resourceItems and next(a.resourceItems)then for c,d in ipairs(a.resourceItems)do if d then d:
removeFromParentAndCleanup(true)end end end a.resourceItems={}local e=-50 local f=20 for h,i in ipairs(b)do local j=
ResourceItem:new()j:setData(i)j:setPosition(ccp(e,0))a.Panel_location:addChild(j)e=e-j.panel:getContentSize().width-f table.
insert(a.resourceItems,j)end end function regBagDataChange(a)a:refreshCost()end function dispose(a)a.proxy=nil if a.
resourceItems and next(a.resourceItems)then for b,c in ipairs(a.resourceItems)do if c then c:dispose()c:
removeFromParentAndCleanup(true)end end end a.resourceItems=nil if a._listViewAdapter then a._listViewAdapter:dispose()a.
_listViewAdapter=nil end if a._timeCloseLblAdapter then a._timeCloseLblAdapter:dispose()a._timeCloseLblAdapter=nil end a:
removeNoter()super.dispose(a)end end)_R("game/modules/activity/actSixyear/actSixYearShop/ActSixYearShopProxy",function(...
)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223)function essentialData(a)return{g.mainData.shopActSixYearData}end
function _moduleRequestMethodName(a)return g.netConst.CS_SIXYEAR_SHOP_GETINFO end _B(_M,"_moduleRequestArgs",37)function
parseData(a,b)g.mainData.shopActSixYearData:parseData(b)end function getItemsData(a)table.sort(g.mainData.shopActSixYearData.
itemData,function(a,b)return a.item_id<b.item_id end)return g.mainData.shopActSixYearData.itemData end function shopBuy(a,b,c
)if not b:checkMoney(c)then return end if b:getCanExchangeNum()<=0 then return end local d=b.rewardFormat if g.mainData.
bagData:bagIsFullByBagReward({{d[1],d[2],d[3]*c}})then return end g.network:sendMsg(g.netConst.CS_SIXYEAR_SHOP_BUY,function(a
,d)if a=='not open'then return end b:updateStatus(c)sendNotification(g.noteConst.ACT_SIX_YEAR_SHOP_BUY,{buyNum=c,itemInfo=b})
end,{b.item_id,c})end end)_R("game/modules/activity/actSixyear/actSixYearShop/components/ResourceItem",function(...)module(
...,_SU"BaseUI",_PS)_B(_M,"createInstance",239,"ctor",722)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_6years_exchange_resource")a:initWidgetVariables(a.panel)a:addChild(a.panel)a:setSize(a.panel:getSize())end
function setData(a,b)a.data=b a.Image_huobi_icon:loadTexture(a.data.goldTypeIconPath)a.Label_huobi_num:setText(a.data.price)
end _B(_M,"dispose",224)end)_R("game/modules/activity/actSixyear/actSixYearShop/dto/ShopItemDto",function()return function(
...)module(...,seeall("lib.Class"),package.seeall)TemplateItem=require("game.struct.item.TemplateItem")function ctor(self,...
)super.ctor(self,...)end function initData(self,item_data)self.item_id=item_data.item_id self.buy_num=item_data.buy_num self.
itemDb=item_data.itemDb self.rewardFormat=self.itemDb.exchange_item[1]self.item_type=self.rewardFormat[1]self:initDbData(self
)end function initDbData(self)if self.item_type==g.priceTypeConst.ITEM then self.itemData=TemplateItem:new(self.rewardFormat[
2],self.rewardFormat[3])if self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or self.itemData.tempItemType==g.
itemConsts.ITEM_TYPE_TREASUREFRAGMENT or self.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT or self.itemData.
tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then self.fragmentCount=self.itemData.dbItem.frag_count elseif self
.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then if self.itemData.dbItem.composit_hero_id==nil then Logger.
showFatal(string.format("英雄碎片没有对应合成的英雄 碎片id %s",self.itemData.dbItem.id))end self.fragmentCount
=g.databaseManager.heroReader:getRowById(self.itemData.dbItem.composit_hero_id).frag_count end elseif self.item_type==g.
priceTypeConst.HERO then self.itemData=g.databaseManager.heroReader:getRowById(self.rewardFormat[2])self.itemData.num=self.
rewardFormat[3]elseif self.item_type==g.priceTypeConst.FASHION then self.itemData=g.databaseManager.fashionReader:getRowById(
self.rewardFormat[2])self.itemData.num=self.rewardFormat[3]else print("其他资源")end end function getCostItemMap(self)
self.cost_item={}for index,item in ipairs(self.itemDb.need_item)do local price_arr={}price_arr["priceType"]=item[1]price_arr[
"price"]=item[3]price_arr["priceId"]=item[2]local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(item
[2])if(type(path)~="string"or path=="")and item[1]~=g.priceTypeConst.ITEM and g.priceIconFactory then path=g.priceIconFactory
:getPriceIconPath(item[1])end price_arr["goldTypeIconPath"]=path or""table.insert(self.cost_item,price_arr)end return self.
cost_item end function checkMoney(self,num,notTips)local cost_item=self:getCostItemMap()for k,item in ipairs(cost_item)do if
item["priceType"]and item["priceType"]==g.priceTypeConst.ITEM then local itemNum=0 if g.itemFactory:getItemTypeByTid(item[
"priceId"])==g.itemConsts.ITEM_TYPE_ARM then itemNum=g.mainData.bagData:getArmNumByTempId(item["priceId"])elseif g.
itemFactory:getItemTypeByTid(item["priceId"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then itemNum=g.mainData.bagData:
getGodAnimalNumByTempId(item["priceId"])else itemNum=g.mainData.bagData:getNumByTempId(item["priceId"])end if itemNum<num*
item["price"]then if not notTips then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=item["priceId"]})
end return false end elseif item["priceType"]and item["priceType"]==g.priceTypeConst.HERO then local heroNum=g.mainData.
herosData:getProgressHeroNum(item["priceId"])if heroNum<num*item["price"]then if not notTips then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="hero",data=item["priceId"]})end return false end end end return true end function
getCanExchangeNum(self)return self.itemDb.exchange_num-self.buy_num end function updateStatus(self,buyNum)self.buy_num=self.
buy_num+buyNum end function sortLevel(self)local level=0 if self:checkMoney(1,true)and(self:getCanExchangeNum()>0)then level=
100 elseif not self:checkMoney(1,true)and(self:getCanExchangeNum()>0)then level=90 else level=0 end return level end function
isShowRedPoint(self)if self:checkMoney(1,true)and(self:getCanExchangeNum()>0)then return true end return false end end end,
true)_R("game/modules/activity/actSixyear/actSixYearShop/shopCell/ShopItemUI",function(...)module(...,_SU"BaseListViewCell",
_PS)ShopItemIcon=_RS"itemIcon.ShopItemIcon"function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_activity_6years_exchange_cell")a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())a.panel
:addTouchBeginSoundMap(a:createTabSound())a.img_slot=a.panel:getUIByName("Image_slot")a.Panel_cut=a.panel:getUIByName(
"Panel_cut")a.lb_name=a.panel:getUIByName("Label_name")a.img_coin1=a.panel:getUIByName("Image_coin1")a.lb_coinNum1=a.panel:
getUIByName("Label_coin_num1")a.lb_note=a.panel:getUIByName("Label_note")a.lb_times=a.panel:getUIByName("Label_times")a.
lb_own=a.panel:getUIByName("Label_own")a.bt_buy=a.panel:getUIByName("Button_buy")a.img_line1=a.panel:getUIByName("Image_line"
)a.img_line2=a.panel:getUIByName("Image_line2")a.img_coin2=a.panel:getUIByName("Image_coin2")a.lb_coinNum2=a.panel:
getUIByName("Label_coin_num2")a.panel_coin1=a.panel:getUIByName("Panel_coin1")a.panel_coin2=a.panel:getUIByName("Panel_coin2"
)a.panel_noMore=a.panel:getUIByName("Panel_noMore")a.img_line2:setVisible(false)a.bt_buy:setVisible(true)a.lb_own:setVisible(
false)a._panel1_posX,a._panel1_posY=a.panel_coin1:getPosition()a._panel2_posX,a._panel2_posY=a.panel_coin2:getPosition()end
function createTabEvent(a)local b={}b["Button_buy"]=function()a:selected()end return b end _B(_M,"createTabSound",1923,
"_addNoter",3451,"_removeNoter",5037)function setData(a,b,c)super.setData(a,b)a._data=b a.dbData=a._data.itemDb a:
setCellInfo()a:_addNoter()end _B(_M,"clearData",779)function setCellInfo(a)a:addIcon()a:_updateHasNum()a:_updateCostItem()a:
setBuyTimesStatus()a:checkBuy(a._data)end function _updateCostItem(a)local b=a._data:getCostItemMap()for c=1,2 do local d=b[c
]if d then a["lb_coinNum"..c]:setText(d["price"])a["img_coin"..c]:loadTexture(d["goldTypeIconPath"])a["panel_coin"..c]:
setPosition(ccp(a["_panel"..c.."_posX"],a["_panel"..c.."_posY"]))a["panel_coin"..c]:setVisible(true)else a["panel_coin"..c]:
setVisible(false)end end if not b[2]then local e=a.panel:getContentSize().width/2-a.panel_coin1:getContentSize().width/2 a.
panel_coin1:setPosition(ccp(e,a._panel1_posY))end end _B(_M,"createArmature",5072,"addArmature",7434,"removeArmature",2235)
function addIcon(a)if a.icon==nil then a.icon=ShopItemIcon:new()a.icon:setIconInfoByTb(a._data.rewardFormat,nil)a.img_slot:
addChild(a.icon)else a.icon:setIconInfoByTb(a._data.rewardFormat,nil)end a:addArmature()end function _updateHasNum(a)if a.
_data.item_type==g.priceTypeConst.ITEM then a.lb_name:setText(a._data.itemData.dbItem.name)a.lb_name:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(a._data.itemData.dbItem.quality)))if a._data.itemData.tempItemType==g.itemConsts.
ITEM_TYPE_FRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT or a._data.itemData.tempItemType==g.
itemConsts.ITEM_TYPE_TREASUREFRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT or a._data.
itemData.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then a.lb_own:setVisible(true)a.lb_own:setText(string.
format("(%s/%s)",g.mainData.bagData:getNumByTempId(a._data.itemData.templateId),a._data.fragmentCount))end elseif a._data.
item_type==g.priceTypeConst.HERO then a.lb_name:setText(a._data.itemData.name)a.lb_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a._data.itemData.init_quality)))elseif a._data.item_type==g.priceTypeConst.FASHION then a.lb_name:
setText(a._data.itemData.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.itemData.quality)))
else a.lb_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a._data.item_type,0))a.lb_name:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(1)))end g.util.addLabelStrokeHex(a.lb_name,"000000",1)a:_textMoveAction()end function
setBuyTimesStatus(a)a.lb_note:setVisible(false)a.lb_times:setVisible(true)a.panel_noMore:setVisible(false)local b if a.dbData
.refresh_type==1 then b=""elseif a.dbData.refresh_type==2 then b=lang("ui_259")elseif a.dbData.refresh_type==3 then b=lang(
"shop_item_ui_status_tip3")elseif a.dbData.refresh_type==4 then b=lang("translate_3455")end a.lb_times:setText(string.format(
lang("translate_3456"),b,a._data:getCanExchangeNum(),a._data.itemDb.exchange_num))a.panel_noMore:setVisible(a._data:
getCanExchangeNum()<=0)end function checkBuy(a,b)if b:getCanExchangeNum()>0 then a.bt_buy:setTouchEnabled(true)g.util:shader(
a.bt_buy,0,true)else a.bt_buy:setTouchEnabled(false)g.util:shader(a.bt_buy,1,true)end end function _textMoveAction(a)if not a
.lb_name then return end if a._RepeatAction then a.lb_name:stopAction(a._RepeatAction)a.lb_name:setAnchorPoint(ccp(0.5,0.5))
local b=a.Panel_cut:getContentSize()a.lb_name:setPosition(ccp(b.width/2,b.height/2))end if a.lb_name:getContentSize().width>a
.Panel_cut:getContentSize().width then a.lb_name:setAnchorPoint(ccp(0,0))a.lb_name:setPosition(ccp(0,0))local c=a.Panel_cut:
getContentSize().width local d=a.lb_name:getContentSize().width local e=a.Panel_cut:getContentSize().width-a.lb_name:
getContentSize().width local f=CCArray:create()f:addObject(CCDelayTime:create(0.75))f:addObject(CCMoveBy:create((-e)/40,ccp(e
,0)))f:addObject(CCDelayTime:create(0.75))f:addObject(CCCallFunc:create(function()a.lb_name:setPosition(ccp(0,0))end))local g
=CCSequence:create(f)a._RepeatAction=CCRepeatForever:create(g)a.lb_name:runAction(a._RepeatAction)end end function
_updateCell(a,b)local c=b.data.send_data if a._data.itemData==nil then return end local d=c["modfiy"][a._data.itemData.
tempItemType]local e=c["add"][a._data.itemData.tempItemType]if e then if e[a._data.itemData.templateId]==nil then return end
elseif d then if d[a._data.itemData.templateId]==nil then return end else return end if a.icon then a.icon:setIconInfoByTb(a.
_data.rewardFormat,nil)end a:_updateHasNum()a:_updateCostItem()a:setBuyTimesStatus()end function _updateHeroCell(a)a:
setBuyTimesStatus()a:checkBuy(a._data)if a.icon then a.icon:setIconInfoByTb(a._data.rewardFormat,nil)end end function
selected(a)if not a._data:checkMoney(1)then return end if a._data:getCanExchangeNum()<=0 then g.alertSuspend:showAlert(lang(
"translate_3457"))return end if g.mainData.bagData:bagIsFullByBagReward({a._data.rewardFormat})then return end a.callBack(a.
_data)end _B(_M,"setCallBack",573,"dispose",1655)end)_R("game/modules/activity/actSixyear/actSixYearSign/ActSixYearSignCell",
function(...)module(...,_SU"BaseListViewCell",_PS)ActSixYearSignProxy=_RM
"activity.actSixyear.actSixYearSign.ActSixYearSignProxy"DropItemCell=_RM"copy.common.DropItemCell_noName"CharItem=_RM
"activity.actSixyear.actSixYearSign.ActSixYearSignCell2"REC_STATE={NOT_ACH=1,CAN_REC=2,HAS_REC=3,CAN_REG=4}function ctor(a,b,
c)super.ctor(a,b)a.proxy=ActSixYearSignProxy:ins()a:initData()a:initLayout(c)end _B(_M,"initData",2)function initLayout(a,b)a
._panel=g.baseJsonUI:new("UI_activity_6years_login_cell")a:addChild(a._panel)a.image_bgDay=a._panel:getUIByName("Image_bgDay"
)a._image_gold=a._panel:getUIByName("Image_yuanbao")a._label_goldnum=a._panel:getUIByName("Label_5")a._button_get=a._panel:
getUIByName("Button_get")a._button_relogin=a._panel:getUIByName("Button_relogin")a._image_finish=a._panel:getUIByName(
"Image_finish")a._listView=a._panel:getUIByName("ListView_reward")a.dayImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0
)a.dayImg:setPosition(ccp(1,0))a.dayImg:setAnchorPoint(CCPoint(0.5,0.5));a.dayImg:setScale(0.8)a.image_bgDay:addChild(a.
dayImg)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"setData",2319)
function updateView(a)a:updateListView()a.dayImg:setText(a.data.days)local b=g.mainData.sixYearSignData:getCurCost()a.
_label_goldnum:setText(b==0 and""or b)a._image_gold:setVisible(a.data.recState==REC_STATE.CAN_REG)a._image_finish:setVisible(
a.data.recState==REC_STATE.HAS_REC)a._button_get:setVisible(a.data.recState==REC_STATE.CAN_REC or a.data.recState==REC_STATE.
NOT_ACH)a._button_get:setTouchEnabled(a.data.recState~=REC_STATE.NOT_ACH)g.util:shader(a._button_get,a.data.recState==
REC_STATE.NOT_ACH and 1 or 0,true)a._button_relogin:setVisible(a.data.recState==REC_STATE.CAN_REG)end function
updateListView(a)if g.util:tableIsNil(a.data)then return end a:removeItem()local b=#a.data.reward local c=Layout:create()
local d=10 local e=0 for f,h in ipairs(a.data.reward)do local i=DropItemCell:new()i:setData(h)i:setSize(CCSize(100,140))c:
addChild(i)local j=5+((80+d)*(f-1))+30*e i:setPosition(ccp(j,40))if a.data.reward_type==2 and f<=b-1 then e=e+1 local k=
CharItem:new()k:setData()c:addChild(k)k:setPosition(ccp(j+85,0))end end c:setSize(CCSizeMake(10+((110+d)*#a.data.reward)-d,
140))a._listView:pushBackCustomItem(c)end _B(_M,"removeItem",1300)function getHandle(a)if a.data.recState==REC_STATE.CAN_REG
then local b=g.mainData.sixYearSignData:getCurCost()local c=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b)if not
c then g.alertSuspend:showAlert(lang("translate_3459"))return end end local d=function()g.moduleManager.open(g.panelNameConst
.gainItemListInfoPanel,a.data["reward"])end if a.data.recState==REC_STATE.CAN_REG then local e=g.mainData.actSixYearData:
getNotShowTipsName(g.festivalConst.ACTIVITY_SIXYEARSIGN)if not e then local f=function()if a.data.reward_type==1 then a.proxy
:recReward(a.data,1,d)elseif a.data.reward_type==2 then g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.data
.reward,id=a.data.id,sureCb=function(b)local c=function()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.data[
"reward"][b.index]})end a.proxy:recReward(a.data,b.index,c)end})end end local h=g.mainData.sixYearSignData:getCurCost()g.
moduleManager.open(g.panelNameConst.actSixYearBuyTips,{name=g.festivalConst.ACTIVITY_SIXYEARSIGN,txt=lang("ui_271")..h..lang(
"translate_3460"),cb=f})return end end if a.data.reward_type==1 then a.proxy:recReward(a.data,1,d)elseif a.data.reward_type==
2 then g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.data.reward,id=a.data.id,sureCb=function(b)local c=
function()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.data["reward"][b.index]})end a.proxy:recReward(a.
data,b.index,c)end})end end function createEventTable(a)local b={}b["Button_get"]=function()a:getHandle()end b[
"Button_relogin"]=function()a:getHandle()end return b end function createTabSound(a)local b={}b["Button_get"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_relogin"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"dispose",224)end)_R(
"game/modules/activity/actSixyear/actSixYearSign/ActSixYearSignCell2",function(...)module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)a:initLayout()a:setSize(CCSize(40,140))local d=Label:create()d:setFontSize(20)d:setColor(ccc3(255,200,
95))d:setPosition(ccp(20,70))d:setText(lang("translate_666"))a:addChild(d)super.setData(a,b,c)end _B(_M,"initLayout",212)end
)_R("game/modules/activity/actSixyear/actSixYearSign/ActSixYearSignMainPanel",function(...)module(...,_SU"BasePanel",_PS)
ActSixYearSignProxy=_RM"activity.actSixyear.actSixYearSign.ActSixYearSignProxy"ActSixYearSignCell=_RM
"activity.actSixyear.actSixYearSign.ActSixYearSignCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"LihuiSprite=_RU"lihui.LihuiSprite"function ctor(a,b,c)super.ctor(a)a._data=c a:
setBlackBg(false)a.proxy=ActSixYearSignProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end _B(_M,"loadRes",2
,"removeRes",2)function dataReady(a)a:loadRes()a:initData()a:initlayout()a:addNoter()a:refreshUI()end function initData(a)a.
db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEARSIGN)end function initlayout(a)a.layout=g.baseJsonUI:new(
"UI_activity_6years_login_bg")a:addWidget(a.layout)a._label_time=a.layout:getUIByName("Label_count_time")a._label_time:
setText("")a._listView=a.layout:getUIByName("ListView_daynum")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a._listView,nil,140,5,1,100,0)a._listViewAdapter:regCellCreater(a.cellCreater,a)a._panel_lh=a.layout:
getUIByName("Panel_person3")a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a._label_time,a.
_lessTimerChangeFunc1,a,a._lessTimerComplete1,a)a:initHeroLH()a.layout:addEvent(a:createEventTable())a.layout:
addTouchBeginSoundMap(a:createTabSound())a:updateView()end function initHeroLH(a)a.armature=LihuiSprite:new()local b=g.
mainData.actSixYearData:getLhIdByName(a._data.panelName)a.armature:setId(b)a.armature:setScale(1.4)a._panel_lh:addChild(a.
armature)end function updateView(a)a:updateListView()a:updateTime()end function updateListView(a)local b=g.mainData.
sixYearSignData._data a._listViewAdapter:resetData(b)end function cellCreater(a)local b=a._listViewAdapter:
getCellByCellTypeFromPool("ActSixYearSignCell")if b~=nil then return b end b=ActSixYearSignCell:new()b:setCellType(
"ActSixYearSignCell")return b end function updateTime(a)local b=a.db.endTime-g.timeManager:getServerTime()a._label_time:
setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))a._timeLblAdapter:setLessTime(b)end _B(_M,
"_lessTimerChangeFunc1",1858,"_lessTimerComplete1",523,"refreshUI",2,"refreshRedPoint",2)function addNoter(a)regNotification(
g.noteConst.ACT_SIXYEAR_SIGN,a.updateListView,a)end function removeNoter(a)removeNotification(g.noteConst.ACT_SIXYEAR_SIGN,a)
end _B(_M,"createTabSound",1930,"createEventTable",2609)function getName(a)return g.panelNameConst.actSixYearSignMainPanel
end _B(_M,"removeHeroArmature",5156)function dispose(a)a:removeNoter()a:removeRes()a:removeHeroArmature()a._timeLblAdapter:
dispose()a._listViewAdapter:dispose()super.dispose(a)end end)_R(
"game/modules/activity/actSixyear/actSixYearSign/ActSixYearSignProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",
951)function essentialData(a)return{g.mainData.sixYearSignData}end _B(_M,"ctor",223)function recReward(a,b,c,d)g.network:
sendMsg(g.netConst.CS_SIXYEAR_SIGN_RECEIVE,function(a,c)if not g.util:tableIsNil(a)then local e=0 if b.recState==4 then e=g.
mainData.sixYearSignData:getCurCost()g.mainData.sixYearSignData._counterSignNum=g.mainData.sixYearSignData._counterSignNum+1
end if d then d()end g.rewardManager:addRewardsByFixTb(b["reward"],false)g.mainData.userdata:delGoldRecharge(e)g.mainData.
sixYearSignData:recSignData(b)g.mainData.sixYearSignData:refreshStage()sendNotification(g.noteConst.ACT_SIXYEAR_SIGN)end end,
{b.id,c})end end)_R("game/modules/activity/actSixyear/actSixYearVip/ActSixYearVipMainPanel",function(...)module(...,_SU
"BasePanel",_PS)ActSixYearVipProxy=_RM"activity.actSixyear.actSixYearVip.ActSixYearVipProxy"ActSixYearVipCell=_RM
"activity.actSixyear.actSixYearVip.components.ActSixYearVipCell"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b,c
)super.ctor(a)a._data=c a._proxy=ActSixYearVipProxy:ins()a._proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)a:loadRes()a:addNoter()a:panelReady()a:initLayout()end function addNoter(a)regNotification(g.noteConst.
ACT_SIX_YEAR_VIP_REFRESH,a.updateUI,a)end function removeNoter(a)if hasNotification(g.noteConst.ACT_SIX_YEAR_VIP_REFRESH,a)
then removeNotification(g.noteConst.ACT_SIX_YEAR_VIP_REFRESH,a)end end _B(_M,"loadRes",2,"removeRes",2)function getName(a)
return g.panelNameConst.actSixYearVipMainPanel end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_6years_vipbenefit_bg")a:initWidgetVariables(a._panel)a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a
._panel:addTouchBeginSoundMap(a:createTabSound())a:initListView()a:refreshList()a:initCdTimer()a:initLihui()a:
initResourceBar()end function initResourceBar(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo({g.
priceTypeConst.GOLD})a:addChild(a._resourcesUI)end _B(_M,"updateUI",158)function initListView(a)local b=a._panel:getUIByName(
"ListView_daynum")a._list_reward_adapter=ListViewWithBaseCellAdapter:new()a._list_reward_adapter:regUI(b,ActSixYearVipCell,
244,0)end function refreshList(a)local b=a._proxy:getListData()a._list_reward_adapter:resetData(b)end function initCdTimer(a)
a:removeCdTimer()local b,c=a:getLessTime()a._left_cd_time=b if a._left_cd_time>0 then local d=function()a._left_cd_time=a.
_left_cd_time-1 local b=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)a.Label_count_time:setText(b)end local e=
function()a:removeCdTimer()a:initCdTimer()end a._cd_timer=g.timerManager:addTimer(1,d,e,a._left_cd_time)local f=g.timeUtil:
getDayTimeStringBySecond(a._left_cd_time,true)a.Label_count_time:setText(c..f)end end function getLessTime(a)local b=0 local
c=a._proxy:getOpenTime()local d=g.timeManager:getServerTime()local e=lang("ui_3101")b=a._proxy:getEndTime()-d if b<=0 then b=
0 end return b,e end function initLihui(a)a:removeHero()local b=g.mainData.actSixYearData:getLhIdByName(g.actSixYearConst.
ACTIVITY_SIXYEAR_VIP)a.spine=g.spineSpriteManager:getLihuiSprite(b)a["Panel_person5"]:addChild(a.spine)a.spine:setPosition(
ccp(0,0))a.spine:setScale(1.0)a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)end function removeHero(a)if a.
heroArmature then a.heroArmature:removeFromParentAndCleanup(true)a.heroArmature:dispose()end end _B(_M,"createTabEvent",2609,
"createTabSound",1931,"removeCdTimer",2562,"clearSpine",4269)function dispose(a)a:removeNoter()a:removeCdTimer()a:clearSpine(
)a:removeRes()if a._list_reward_adapter then a._list_reward_adapter:dispose()end if a._resourcesUI then a._resourcesUI:
dispose()end a._list_reward_adapter=nil a._proxy=nil super.dispose(a)end end)_R(
"game/modules/activity/actSixyear/actSixYearVip/ActSixYearVipProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",
951,"ctor",223)function essentialData(a)return{g.mainData.actSixYearVipData}end _B(_M,"_moduleRequestMethodName",2,
"_moduleRequestArgs",37)function getOpenTime(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEAR_VIP).startTime
end function getEndTime(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEAR_VIP).endTime end function
getDbReader(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEAR_VIP)end function getListData(a)table.sort(g.
mainData.actSixYearVipData.vipDtos,function(a,b)if a:sortLevel()==b:sortLevel()then return a.item_id<b.item_id else return a:
sortLevel()>b:sortLevel()end end)return g.mainData.actSixYearVipData.vipDtos end function sendBuy(a,b)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_SIXYEAR_VIP)then g.alertSuspend:showAlert(lang("newYear_5"))return end local
c=function(a,c)g.rewardManager:addRewardByFixSingleData(b.itemDb.vip_package[1],false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,{b.itemDb.vip_package[1]})local d=b:getCostItemMap()g.spendManager:spendByInfo(d["priceType"],d["price"
])b.buy_num=b.buy_num+1 g.mainData.actSixYearVipData:refreshStage()sendNotification(g.noteConst.ACT_SIX_YEAR_VIP_REFRESH)end
g.network:sendMsg(g.netConst.CS_SIXYEAR_VIP_BUY,c,{b.item_id})end end)_R(
"game/modules/activity/actSixyear/actSixYearVip/components/ActSixYearVipCell",function(...)module(...,_SU"BaseListViewCell",
_PS)ActSixYearVipProxy=_RM"activity.actSixyear.actSixYearVip.ActSixYearVipProxy"_B(_M,"dispose",959)function ctor(a)super.
ctor(a)a._proxy=ActSixYearVipProxy:ins()a:initLayout()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_6years_vipbenefit_cell")a:initWidgetVariables(a._panel)a:addChild(a._panel)a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)a.data=b a.itemDb=a.data.itemDb a.index=c a:
refreshCell()end function refreshCell(a)a.Label_introduction:setText(a.itemDb.des)a.Label_title:setText(a.itemDb.title)if a.
data:isShowdiscount()then a.Image_discount:setVisible(true)a.Label_discount_num:setText(string.format(lang("armRecuit_10"),a.
itemDb.price))else a.Image_discount:setVisible(false)end a:addIcon()a:updatePrice()a:refreshBtnSt()end function addIcon(a)a.
Panel_frame:removeAllChildren()a._icon=g.priceIconFactory:createIconByTable(a.itemDb.vip_package[1],g.priceTypeConst.TYPE_8,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)local b=a.Panel_frame:getContentSize()a._icon:setAnchorPoint(ccp(0.5,0.5))a.
_icon:setPosition(ccp(0,0))a.Panel_frame:addChild(a._icon)local c=g.priceIconFactory:getNameByTable(a.itemDb.vip_package[1])
local d=g.priceIconFactory:getPriceQualityByTypeAndID(a.itemDb.vip_package[1][1],a.itemDb.vip_package[1][2])local e=ccc3(g.
qualityColourConst.getColourByQualityId(d))a.Label_itemname:setText(c)a.Label_itemname:setColor(e)end function updatePrice(a)
local b=a.data:getCostItemMap()a["Label_goldnum"]:setText(b["price"])g.util.addLabelStrokeHex(a.Label_goldnum,"9a321e")end
function refreshBtnSt(a)a.Label_limit_num:setText(string.format("%s/%s",a.data.buy_num,a.itemDb.limit))if a.data:isShowBuy()
then a.Image_noMoreIcon:setVisible(false)a.Button_go:setVisible(true)a.Label_goldnum:setVisible(true)a.Image_gold:setVisible(
true)if a.data:isCanBuy()then a.Button_go:setTouchEnabled(true)g.util:shader(a.Button_go,0,true)else a.Button_go:
setTouchEnabled(false)g.util:shader(a.Button_go,1,true)end else a.Image_noMoreIcon:setVisible(true)a.Button_go:setVisible(
false)a.Label_goldnum:setVisible(false)a.Image_gold:setVisible(false)end end function onBuy(a,b)if not a.data:isShowBuy()then
return end local c=a.data:getCostItemMap()local d=function()if not g.spendManager:checkIsEnoughByInfo(c["priceType"],c[
"price"],true)then return end a._proxy:sendBuy(a.data)end local e=g.mainData.actSixYearData:getNotShowTipsName(g.
festivalConst.ACTIVITY_SIXYEAR_VIP)if not e then g.moduleManager.open(g.panelNameConst.actSixYearBuyTips,{name=g.
festivalConst.ACTIVITY_SIXYEAR_VIP,txt=lang("ui_271")..c["price"]..lang("translate_3461"),cb=d})else d()end end function
createTabEvent(a)local b={}b["Button_go"]=function()a:onBuy()end return b end _B(_M,"createTabSound",1950)end)_R(
"game/modules/activity/actSixyear/actSixYearVip/dto/VipGearDto",function(...)module(...,seeall("lib.Class"),_PS)TemplateItem=
_RS"item.TemplateItem"_B(_M,"ctor",950)function initData(a,b)a.item_id=b.item_id a.buy_num=b.buy_num a.itemDb=b.itemDb end
function isShowBuy(a)return a.itemDb.limit-a.buy_num>0 end function isCanBuy(a)if not g.mainData.userdata.vip then return
false end return g.mainData.userdata.vip>=a.itemDb.vip_level end function getCostItemMap(a)local b=a.itemDb.sale_price[1]
local c={}c["priceType"]=b[1]c["price"]=b[3]c["priceId"]=b[2]return c end function isShowdiscount(a)return a.itemDb.price end
function sortLevel(a)local b=10 if a:isShowBuy()then if a:isCanBuy()then b=100 else b=90 end else b=0 end return b end
function isShowRedPoint(a)if not a:isShowBuy()then return false end local b=false if a:isCanBuy()then local c=a:
getCostItemMap()if g.spendManager:checkIsEnoughByInfo(c["priceType"],c["price"],false)then b=true end end return b end end
)_R("game/modules/activity/actTimeLimitGift/ActTimeLimitGiftPanel",function(...)module(...,_SU"BasePanel",_PS)
ActTimeLimitGiftProxy=_RM"activity.actTimeLimitGift.ActTimeLimitGiftProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListItem=_RM"reward.cell.RewardItem"ListItemMore=
_RM"activity.actLanternRiddles.RewardLanternItem"ActTimeLimitGiftTabCell=_RM
"activity.actTimeLimitGift.ActTimeLimitGiftTabCell"function ctor(a,b,c)super.ctor(a)a:setBlackBg(false)a.init_data=c a.proxy=
ActTimeLimitGiftProxy:ins()a:loadRes()a.proxy:checkDataAvialable(function()a:dataReady()end)end _B(_M,"dataReady",3666)
function initlayout(a)a.layout=g.baseJsonUI:new("UI_time_limit_gift_main")a:addWidget(a.layout)a.label_desc=a.layout:
getUIByName("Label_title_small")a.label_time=a.layout:getUIByName("Label_time")a.panel_lihui=a.layout:getUIByName(
"Panel_lihui")a.panel_value=a.layout:getUIByName("Panel_value")a.btn_recharge=a.layout:getUIByName("Button_recharge")a.
label_recharge=a.layout:getUIByName("Label_recharge")a.btn_get=a.layout:getUIByName("Button_get")a.listView_recharge_tab=a.
layout:getUIByName("ListView_gears")a.listView_reward_more=a.layout:getUIByName("ListView_reward")a.listView_reward_big=a.
layout:getUIByName("ListView_big")a.head=a.layout:getUIByName("Image_bg2")a.tail=a.layout:getUIByName("Image_bg3")a.
image_title_percent=a.layout:getUIByName("Image_title_percent")a.tail.init_pos_y=a.tail:getPositionY()a.label_value=g.
baseNumberImage:new(g.numberImageConst.LICAI_NUM,0)a.label_value:setAnchorPoint(0,0)a.panel_value:addChild(a.label_value)a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_recharge_tab,ActTimeLimitGiftTabCell,
110,0,1,110,0)a._listViewAdapterMore=ListViewWithBaseCellAdapter:new()a._listViewAdapterMore:regUI(a.listView_reward_more,
ListItemMore,80,5,1,80,0)a._listViewAdapterBig=ListViewWithBaseCellAdapter:new()a._listViewAdapterBig:regUI(a.
listView_reward_big,ListItem,100,5,1,100,0)a:initLihui()a.layout:addEvent(a:createEventTable())a.layout:
addTouchBeginSoundMap(a:createTabSound())end function refreshUI(a)local b=a.proxy:getInfoForView()if#b<=0 then a:close()
return end a.choose_info=b[1]if a.init_data then for c,d in ipairs(b)do if a.init_data.cfg_index==d.cfg_index and a.init_data
.recharge_index==d.recharge_index then a.choose_info=d break end end end a.proxy:setChooseInfo(a.choose_info)a:
refreshUIRight(b)a:refreshUILeft(a.choose_info)end function refreshUIRight(a,b)a._listViewAdapter:resetData(b)a.tail:
setPositionY(a.tail.init_pos_y)local c=#b if c<5 then local d=a.head:getPositionY()a.tail:setPositionY(d-105*c)end end
function refreshUILeft(a,b)local c=a.proxy:getChooseForLeftTime(b)if(not c)or(c<=0)then a:refreshUI()return end local d=a.
proxy:getDBReaderRowById(b.cfg_index)a.label_desc:setText(d["world_for_show"..b.recharge_index])a.label_value:setText(d[
"value_for_show"..b.recharge_index])a._listViewAdapterBig:resetData(d["big_gift"..b.recharge_index])a._listViewAdapterMore:
resetData(d["small_gift"..b.recharge_index])a.label_time:setText(g.timeUtil:getTimeString(c))a.label_recharge:setText(lang(
"translate_2496")..d["recharge"..b.recharge_index]..lang("ui_49"))a.image_title_percent:loadTexture(string.format("%s%s.png",
g.resPathConst.PublicSource,"word/"..d["percent"..b.recharge_index]))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:
new()a._timeLblAdapter:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(c)
if b.recharge_time>0 then a.btn_recharge:setVisible(false)a.btn_get:setVisible(true)else a.btn_recharge:setVisible(true)a.
btn_get:setVisible(false)end end function _lessTimerChangeFunc(a,b)local c=lang("ui_1730")if a.choose_info.recharge_time~=0
then c=lang("translate_2387")end return(c..g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,"_lessTimerComplete",168)function
changeUILeft(a,b)a.choose_info=b.data a:refreshUILeft(a.choose_info)end _B(_M,"removeTime",2120,"loadRes",2,"removeRes",2,
"refreshRedpoint",2)function addNoter(a)if not hasNotification(g.noteConst.NOTE_CHOOSE_TIME_LIMIT_GIFT,a)then
regNotification(g.noteConst.NOTE_CHOOSE_TIME_LIMIT_GIFT,a.changeUILeft,a)end a.proxy:bindSetter("info_changed",a.refreshUI,a)
a.proxy:bindSetter("info",a.refreshUI,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_CHOOSE_TIME_LIMIT_GIFT
,a)a.proxy:unbindSetter("info_changed",a)a.proxy:unbindSetter("info",a)end function recharge(a)if not a.proxy:
actTimeLimitGiftIsOpen()then g.alertSuspend:showAlert(lang("translate_2384"))return end local b=g.timeManager:getServerTime()local ch=a.proxy:getChooseInfo()or a.choose_info
if not ch or b<=ch.open_time or b>=ch.over_time then g.alertSuspend:showAlert(lang(
"translate_2384"))return end local row=a.proxy:getDBReaderRowById(ch.cfg_index)local nb=tonumber(row and row["recharge"..ch.recharge_index])or 80 local encId=(tonumber(ch.cfg_index)or 1)*10+(tonumber(ch.recharge_index)or 1)g.SDKUtil.pay(tostring(encId),tostring(nb),"04",tostring(row and row["world_for_show"..ch.recharge_index]or"TimeLimitGift"),"NB","",{36,encId,nb})end function getReward(a)if not a.proxy:
actTimeLimitGiftIsOpen()then g.alertSuspend:showAlert(lang("translate_2384"))return end local b=a.choose_info local c=g.
timeManager:getServerTime()if c<=b.recharge_time or c>=b.recv_over_time then g.alertSuspend:showAlert(lang("translate_2384"))
return end g.network:sendMsg(g.netConst.CS_ACTIVITY_TIME_LIMIT_GIFT_RECEIVE_REWARD,function(c,d)if c.ret=="ok"then local e=a.
proxy:mergeAllReward()g.rewardManager:addRewardsByFixTb(e,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e
)a:setInfo(b)end end,{tonumber(b.cfg_index),tonumber(b.recharge_index)})end function setInfo(a,b)local c=a.proxy:getInfo()
local d={}for e,f in ipairs(c)do if b.cfg_index==f.cfg_index and b.recharge_index==f.recharge_index then c[e].recv_time=g.
timeManager:getServerTime()break end end a.proxy:setInfo(c)end function createTabSound(a)local b={}b["Button_return"]=g.
soundConst.SOUND_UI_NORMAL_BACK b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_get"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_instruction"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)
local b={}b["Button_return"]=function()a:close()end b["Button_recharge"]=function()a:recharge()end b["Button_get"]=function()
a:getReward()end b["Button_instruction"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,91)end return b
end function getName(a)return g.panelNameConst.actTimeLimitGiftPanel end _B(_M,"initLihui",2)function removeListView(a)a.
_listViewAdapter:dispose()a._listViewAdapter=nil a._listViewAdapterMore:dispose()a._listViewAdapterMore=nil a.
_listViewAdapterBig:dispose()a._listViewAdapterBig=nil end _B(_M,"dispose",3163)end)_R(
"game/modules/activity/actTimeLimitGift/ActTimeLimitGiftProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,
"ctor",223)function essentialData(a)return{g.mainData.actTimeLimitGiftData}end function _moduleRequestMethodName(a)return g.
netConst.CS_ACTIVITY_TIME_LIMIT_GIFT_GETINFO end function parseData(a,b)g.mainData.actTimeLimitGiftData:parseData(b)end
function getInfo(a)return g.mainData.actTimeLimitGiftData:getInfo()end function setInfo(a,b)g.mainData.actTimeLimitGiftData:
setInfo(b)end function getChooseInfo(a)return g.mainData.actTimeLimitGiftData:getChooseInfo()end function setChooseInfo(a,b)g
.mainData.actTimeLimitGiftData:setChooseInfo(b)end function getInfoForView(a)return g.mainData.actTimeLimitGiftData:
getInfoForView()end function getInfoChanged(a)return g.mainData.actTimeLimitGiftData:getInfoChanged()end function bindSetter(
a,b,c,d)g.mainData.actTimeLimitGiftData:bindSetter(b,c,d)end function unbindSetter(a,b,c)g.mainData.actTimeLimitGiftData:
unbindSetter(b,c)end function getDBReaderRowById(a,b)return g.mainData.actTimeLimitGiftData:getDBReaderRowById(b)end function
rechargePriceIndexTab(a,b)return g.mainData.actTimeLimitGiftData:rechargePriceIndexTab(b)end function mergeAllReward(a)local
b=a:getChooseInfo()local c=a:getDBReaderRowById(b.cfg_index)local d=c["big_gift"..b.recharge_index]local e=c["small_gift"..b.
recharge_index]local f={}for g,h in ipairs(d)do table.insert(f,h)end for i,j in ipairs(e)do table.insert(f,j)end return f end
function getChooseForLeftTime(a,b)local c=g.timeManager:getServerTime()if b.recharge_time==0 then if b.open_time<=c and c<b.
over_time then local d=b.over_time-c return(d<=0)and 0 or d end else if b.recv_time==0 and b.recharge_time<=c and c<b.
recv_over_time then local e=b.recv_over_time-c return(e<=0)and 0 or e end end end function getLeftTimeLeast(a)local b=a:
getInfoForView()if#b<=0 then return 0 end local c={}local d=g.timeManager:getServerTime()for e,f in ipairs(b)do if f.
recharge_time==0 then if f.open_time<=d and d<f.over_time then local h=f.over_time-d table.insert(c,(h<=0)and 0 or h)end else
if f.recv_time==0 and f.recharge_time<=d and d<f.recv_over_time then local i=f.recv_over_time-d table.insert(c,(i<=0)and 0 or
i)end end end table.sort(c,function(a,b)return a<b end)return c[1]end function hasReward(a)local b=a:getInfoForView()if#b<=0
then return false end local c={}local d=g.timeManager:getServerTime()for e,f in ipairs(b)do if f.recharge_time~=0 then if f.
recv_time==0 and f.recharge_time<=d and d<f.recv_over_time then return true end end end return false end function
actTimeLimitGiftIsOpen(a)return g.mainData.actTimeLimitGiftData:actTimeLimitGiftIsOpen()end end)_R(
"game/modules/activity/actTimeLimitGift/ActTimeLimitGiftTabCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActTimeLimitGiftProxy=_RM"activity.actTimeLimitGift.ActTimeLimitGiftProxy"_B(_M,"ctor",980)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_time_limit_gift_gears_cell")a:addChild(a.panel)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function setData(a,b)super.setData(a,b)a.proxy=ActTimeLimitGiftProxy:ins()a.data
=b local c=a.proxy:getDBReaderRowById(a.data.cfg_index)local d=c["recharge"..a.data.recharge_index]a.label_cost=a.panel:
getUIByName("Label_cost")a.button_cost=a.panel:getUIByName("Button_cost")a.label_cost:setText(d)if not hasNotification(g.
noteConst.NOTE_CHOOSE_TIME_LIMIT_GIFT_FOR_CELL,a)then regNotification(g.noteConst.NOTE_CHOOSE_TIME_LIMIT_GIFT_FOR_CELL,a.
changeUI,a)end a:changeUI()end function changeUI(a)if not a.data then return end local b=a.proxy:getChooseInfo()a.button_cost
:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"bg/public_bg_tianjianghongfu_yeqian1"))if b.
cfg_index==a.data.cfg_index and b.recharge_index==a.data.recharge_index then a.button_cost:loadTextureNormal(string.format(
"%s%s.png",g.resPathConst.PublicSource,"bg/public_bg_tianjianghongfu_yeqian2"))end end _B(_M,"createTabSound",1934)function
createEventTable(a)local b={}b["Button_cost"]=function()a:btnChoose()end return b end function btnChoose(a)a.proxy:
setChooseInfo(a.data)sendNotification(g.noteConst.NOTE_CHOOSE_TIME_LIMIT_GIFT_FOR_CELL)sendNotification(g.noteConst.
NOTE_CHOOSE_TIME_LIMIT_GIFT,a.data)end _B(_M,"dispose",224)end)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRaffleAchievePanel",function()return function(...)module(...,_SU
"BasePanel",_PS)RaffleProxy=_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRaffleProxy"ShelfItem=_RM
"activity.actTopAnimalRaffle.ActivityTopAnimalShelfCell"RewardItem=_RM
"activity.actTopAnimalRaffle.ActivityTopAnimalRewardCell"RechargeItem=_RM
"activity.actTopAnimalRaffle.ActivityTopAnimalRewardCell2"TabButtonList=_RU"TabButtonList"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"local MAX_RECHARGE_NUM=5 _B(_M,"ctor",6084)function addNoter(a)regNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_CHANGE_TYPE,a.changeTypeIndex,a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REFRESH,a.
cbRaffleRefresh,a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_RECHARGE,a.cbRaffleRefresh,a)regNotification(g.
noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_DAILY,a.cbRaffleRefresh,a)regNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT,a.refreshRedPoint,a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REWARD_REC,a.
cbRecSuccess,a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH,a.updateLayer,a)end function removeNoter(a
)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_CHANGE_TYPE,a)removeNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_REFRESH,a)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_RECHARGE,a)removeNotification(g.
noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_DAILY,a)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT,a
)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REWARD_REC,a)removeNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH,a)end _B(_M,"dataReady",2354)function initData(a)a._allTypeData=g.mainData.
activityTopAnimalRaffleData:getAllType()a._allTaskStatus=g.mainData.activityTopAnimalRaffleData:getDataByStr(
"taskRewardStatus")if not a._allTaskStatus then local b=g.mainData.activityTopAnimalRaffleData:getInsideRewardDb():getAllIds(
)for c,d in pairs(b)do a._allTaskStatus[d]=false end end end _B(_M,"getTypeDataByIndex",751,"getInfoDataByIndex",2727)
function _initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_topAnimal_recruit_mission")a:addWidget(a.panel)a.panel:addEvent(
a:_createEventTab())a._label_time=a.panel:getUIByName("Label_time")g.util.addLabelStroke(a._label_time,ccc3(0x83,0x00,0x92))a
._panel_leftoption=a.panel:getUIByName("Panel_leftoption")a._panel_buttons=a.panel:getUIByName("Panel_buttons")a.
_img_missionbg=a.panel:getUIByName("Image_missionbg")a._btn_buy=a.panel:getUIByName("Button_get")a._lab_leftNum=a.panel:
getUIByName("Label_limitnum")a._lab_recharge=a.panel:getUIByName("Label_quest")a._img_box1=a.panel:getUIByName("Image_box1")a
._img_box2=a.panel:getUIByName("Image_box2")a._img_box3=a.panel:getUIByName("Image_box3")a._img_redPoint=a.panel:getUIByName(
"Image_reddot")a._img_redPoint:setVisible(false)a._listreward=a.panel:getUIByName("ListView_cellintro")a.Label_chongzhi=a.
panel:getUIByName("Label_chongzhi")a._listreward:setDirection(SCROLLVIEW_DIR_VERTICAL)a._listreward:setTouchEnabled(true)a.
_listView_reward=ListViewWithBaseCellAdapter:new()a._listView_reward:regUI(a._listreward,RewardItem,130,0,1,120)a.
listView_recharge=a.panel:getUIByName("ListView_reward")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a.listView_recharge,nil,100,5,1,100,0)a._listViewAdapter:regCellCreater(a.cellCreater,a)for b=1,6 do a
["_lab_cost"..b]=a.panel:getUIByName("Label_cost_"..b)a["_img_box_red"..b]=a.panel:getUIByName("Image_button"..b.."red")a[
"Button_activity"..b]=a.panel:getUIByName("Button_cost_"..b)end a.tabButtons=TabButtonList:new()a.tabButtons:
setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons
:setAllDefaultSound()local c={}c[a.Button_activity1]=function()a:listButtonCallback(1)end c[a.Button_activity2]=function()a:
listButtonCallback(2)end c[a.Button_activity3]=function()a:listButtonCallback(3)end c[a.Button_activity4]=function()a:
listButtonCallback(4)end c[a.Button_activity5]=function()a:listButtonCallback(5)end c[a.Button_activity6]=function()a:
listButtonCallback(6)end a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.Button_activity1)a:initBtnTypeList()a:
btnTypeClickFunc()end _B(_M,"updateLayer",189)function initBtnTypeList(a)local b=0 local c=285-40 local d=50 for e=1,3 do
local f=a._allTypeData[e]or{{reward_name=lang("translate_4523"),type=e}}local g=f[1]local h=ShelfItem:new(g)a._btnList[g.type
]=h h:setPosition(ccp(b,c-d*(#a._btnList-1)))local i=function()a:btnTypeClickFunc(g.type)end h:setClickCallBack(i)a.
_panel_leftoption:addChild(h)end a:refreshRedPoint()end _B(_M,"btnTypeClickFunc",5465,"setNodeVisibleByCurType",5727)function
listButtonCallback(a,b)a:setCurIndex(b)a:updateRechargeList()local c=g.mainData.activityTopAnimalRaffleData:getInfoById(b)
local d=g.mainData.activityTopAnimalRaffleData:getBuyStatusById(c.id)a._lab_leftNum:setText(lang("ui_113")..(d[2]-d[1]).."/"
..d[2])if d[1]>=d[2]then g.util:shader(a._btn_buy,1,true)else g.util:shader(a._btn_buy,0,true)end a.Label_chongzhi:
setVisible(c.charge_daily_refresh==1)a._img_box1:setVisible(a._cur_index==1)a._img_box2:setVisible(a._cur_index==2)a.
_img_box3:setVisible(a._cur_index>2)end function updateRewardList(a)if a._cur_type_index==1 or a._cur_type_index==3 then
local b=a:getInfoDataByIndex()table.sort(b,function(a,b)local c=g.mainData.activityTopAnimalRaffleData:getTaskStatusByTaskId(
a.id)local d=g.mainData.activityTopAnimalRaffleData:getTaskStatusByTaskId(b.id)if(c.status==3)~=(d.status==3)then return c.
status~=3 else return a.id<b.id end end)a._listView_reward:resetData(b)else a:updateRechargeInfo()end end function
updateRechargeList(a)local b=g.mainData.activityTopAnimalRaffleData:getInfoById(a._cur_index)a._listViewAdapter:resetData(b.
charge_reward_content)a._lab_recharge:setText(b.charge_reward_des)end _B(_M,"refreshRedPoint",2483,"cellCreater",4086)
function updateRechargeInfo(a,b)local c=g.mainData.activityTopAnimalRaffleData:getInfoById()local d=c.num for e=1,d do local
f=g.mainData.activityTopAnimalRaffleData:getInfoById(e)local h=tostring(f.charge_reward_des)local i=f.price local j=string.
format(lang("translate_3118"),i)a["_lab_cost"..e]:setText(j)a["_lab_cost"..e]:setVisible(true)g.util.addLabelStroke(a[
"_lab_cost"..e],ccc3(0xb5,0x5f,0x4b))a["_img_box_red"..e]:setVisible(false)end a:listButtonCallback(a._cur_index)end function
changeTypeIndex(a,b)local c=b.data.typeIndex a:btnTypeClickFunc(c)end _B(_M,"_createEventTab",4203,"_createTabSound",4375)
function _buyHandler(a,b)if not g.mainData.activityTopAnimalRaffleData:getInsideRewardIsOpen()then g.alertSuspend:showAlert(
lang("activity_2"))return end local c=g.mainData.activityTopAnimalRaffleData:getInfoById(a._cur_index)if c then local d=g.
mainData.activityTopAnimalRaffleData:getBuyStatusById(c.id)local e="04"local f=c[g.SDKUtil.getPL()]local h=33 local i=g.
databaseManager.payReader:getRowById(f)if d[1]<d[2]then local j=function()if g.mainData.bagData:getNumByTempId(i.
moneytransferticket)>0 then return a._proxy:useVoucher(c.id)end g.SDKUtil.pay(tostring(i.id),tostring(i.consume_money),e,i.
title,i.currency_name,i.des,{h,c.id,f})end j()elseif d[3]then g.alertSuspend:showAlert(lang("translate_3599"))else g.
alertSuspend:showAlert(lang("translate_3600"))end end end _B(_M,"cbRecSuccess",4555,"cbRaffleRefresh",4300,"setCurIndex",554)
function getName(a)return g.panelNameConst.activityTopAnimalRaffleAchievePanel end _B(_M,"dispose",3062)end end,true)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRaffleHeroCell",function(...)module(...,_SU"BaseListViewCell",_PS
)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_topAnimal_recruit_main_cell")a:addChild(a.panel
)a:setSize(a.panel:getSize())a._loc_hero=a.panel:getUIByName("Panel_hero_lihui")end _B(_M,"updateLayer",7800,"clearArmature",
3993,"setData",2324,"createTabSound",533,"createEventTable",533,"dispose",974)end)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRafflePanel",function(...)module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRaffleProxy"RaffleConst=_RC"RaffleConst"UIEffectUtil=_RU
"UIEffectUtil"baoxiangTX_A="common/baoxiangTX_A"baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"RaffleMessageItem=_RM"raffle.raffleMessage.RaffleMessageItem"TopAnimalRaffleHeroCell=
_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRaffleHeroCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_id=4 MAX_HERO_NUM=4 function addNoter(a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_SUCCESS,a.successRaffle,a
)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REFRESH,a.cbRaffleRefresh,a)regNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_BOX_REFRESH,a.updateLayer,a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH,a.
cbRaffleRefresh,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateToken,a)regNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT,a.refreshRedPoint,a)end function removeNoter(a)removeNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_SUCCESS,a)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REFRESH,a)removeNotification(g.noteConst
.NOTE_TOPANIMAL_RAFFLE_BOX_REFRESH,a)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH,a)removeNotification(g
.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT,a)end _B(_M,"loadRes",3903,
"removeRes",3904)function dispose(a)if a._drawSoundId then AudioEngine.stopEffect(a._drawSoundId)end for b=1,5 do if a.
_armature[b]then a._armature[b]:removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]then a.
_armature_down[b]:removeFromParentAndCleanup(true)a._armature_down[b]=nil end end a._loc_hero:removeAllChildrenWithCleanup(
true)a._proxy=nil a:removeNoter()a:clearTimer()a:removeRes()a.RaffleMessageItem:dispose()super.dispose(a)end function
clearTimer(a)if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)end a._timerId=nil end _B(_M,"ctor",6553)function
dataReady(a)a:initData()a:initLayout()a:updateLayer()a:updateToken()a:addNoter()a:playAudio()a.RaffleMessageItem=
RaffleMessageItem:new(7)a:addWidget(a.RaffleMessageItem)a.RaffleMessageItem:setPosition(ccp(816,78))end function updateToken(
a)local b=g.mainData.activityTopAnimalRaffleData:getCostDataByType(2)local c=b[2]local d=g.mainData.bagData:getNumByTempId(c)
a._lb_choukatoken:setText(d)end _B(_M,"stopAudio",1476,"playAudio",2)function getName(a)return g.panelNameConst.
activityTopAnimalRafflePanel end function initData(a)a._raffle_info=g.mainData.activityTopAnimalRaffleData:getRaffleInfo()a.
_max_luck=a._raffle_info.luckTop a._cur_luck=a._raffle_info.curScore a._hero_list=a._raffle_info.heroList a._hero_list_name=a
._raffle_info.heroListName a.max_page=0 end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_topAnimal_recruit_main")a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:
addTouchBeginSoundMap(a:createTabSound())a.pl_spine=a._panel:getUIByName("Panel_spine")a._btn_back=a._panel:getUIByName(
"Button_back")a._btn_buy=a._panel:getUIByName("Button_buy")a._btn_token_one=a._panel:getUIByName("Button_recruit1")a.
_btn_token_ten=a._panel:getUIByName("Button_recruit10")a._btn_refresh=a._panel:getUIByName("Button_refresh")a._btn_refresh:
setVisible(false)a._tfd_cur_name=a._panel:getUIByName("Label_name")a._tfd_cur_name:setText(" ")a._tfd_timer=a._panel:
getUIByName("Label_time")a._tfd_timer:setText(" ")a._lb_choukatoken=a._panel:getUIByName("Label_choukalingnum")g.util.
addLabelStroke(a._lb_choukatoken)a._btn_task=a._panel:getUIByName("Button_10")a._lb_jifen_num=a._panel:getUIByName(
"Label_jifencishu")a._loc_hero=a._panel:getUIByName("Panel_location")a._panelMainNew=a._panel:getUIByName("Panel_mainnew")a.
_panel_left_hero=a._panel:getUIByName("Panel_left_heropos")a._panel_right_hero=a._panel:getUIByName("Panel_right_heropos")a.
_panel_hero_tb[1]=a._panel_left_hero a._panel_hero_tb[2]=a._panel_right_hero a._panel_click1=a._panel:getUIByName(
"Panel_left_heroclick")a._panel_click2=a._panel:getUIByName("Panel_right_heroclick")a.progress_goal=a._panel:getUIByName(
"ProgressBar_luck")a._lab_box1=a._panel:getUIByName("Label_box1")a._lab_box2=a._panel:getUIByName("Label_box2")a._lab_box3=a.
_panel:getUIByName("Label_box3")a._lab_box4=a._panel:getUIByName("Label_box4")a._lab_box5=a._panel:getUIByName("Label_box5")a
.tb_lab_box={a._lab_box1,a._lab_box2,a._lab_box3,a._lab_box4,a._lab_box5}a._boxBtn1=a._panel:getUIByName("Button_box1")a.
_boxBtn2=a._panel:getUIByName("Button_box2")a._boxBtn3=a._panel:getUIByName("Button_box3")a._boxBtn4=a._panel:getUIByName(
"Button_box4")a._boxBtn5=a._panel:getUIByName("Button_box5")a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a._boxBtn3,a._boxBtn4,a.
_boxBtn5}a.btn_left=a._panel:getUIByName("Button_pointLeft")a.btn_right=a._panel:getUIByName("Button_pointRight")g.
uiEffectUtil:playFloat(a.btn_left,ccp(20,0),ccp(-20,0),1)g.uiEffectUtil:playFloat(a.btn_right,ccp(-20,0),ccp(20,0),1)a.
tfd_recovery_time=a._panel:getUIByName("Label_time3")a.labelRound=a._panel:getUIByName("Label_lunci_now")a.labelRoundAll=a.
_panel:getUIByName("Label_lunci_limit")g.util.addLabelStrokeHex(a._tfd_cur_name,"421f1b")g.util.addLabelStrokeHex(a.
tfd_recovery_time,"000000")local b=g.databaseManager.raffleReader:getRowById(3)a.tfd_left=a._panel:getUIByName("Label_left")g
.util.addLabelStrokeHex(a.tfd_left,"970c0c")g.util.addLabelStrokeHex(a.labelRoundAll,"970c0c")g.util.addLabelStrokeHex(a.
labelRound,"970c0c")g.util.addLabelStrokeHex(a._panel:getUIByName("Label_left"),"970c0c")a.panel_hero=a._panel:getUIByName(
"Panel_touch")a.panelReward=a._panel:getUIByName("Panel_hunshi_haoli")a:initRedPoint()a:refreshTimer()a:initBtns()a:
initLihui()end function initLihui(a)local b=a._raffle_info.spine_id a.spine=g.spineSpriteManager:getLihuiSprite(b)a.pl_spine:
addChild(a.spine)end function initRedPoint(a)local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"a.icon=
ImageView:create()a.icon:setAnchorPoint(CCPoint(0.5,0.5));a.icon:loadTexture(b)a.icon:setPosition(ccp(29,25))a._btn_task:
addChild(a.icon)a.icon:setVisible(g.mainData.activityTopAnimalRaffleData:checkIsShowRedPoint())end function refreshRedPoint(a
)a.icon:setVisible(g.mainData.activityTopAnimalRaffleData:checkIsShowRedPoint())end function createEventTable(a)local b={}b[
"Button_back"]=function()a:backHandler()end b["Button_buy"]=function()a:buyHandler(1)end b["Button_recruit1"]=function()a:
buyHandler(2)end b["Button_recruit10"]=function()a:buyHandler(3)end b["Panel_touch"]=function()a:onTouchDetailAttrPanel()end
b["Button_box1"]=function()a:openBox(1)end b["Button_box2"]=function()a:openBox(2)end b["Button_box3"]=function()a:openBox(3)
end b["Button_box4"]=function()a:openBox(4)end b["Button_box5"]=function()a:openBox(5)end b["Button_pointLeft"]=function()a:
cutNewHero(-1)end b["Button_pointRight"]=function()a:cutNewHero(1)end b["Image_plus1"]=function()a:butTicketHandler()end b[
"Button_10"]=function()a:showTaskPanel()end b["Button_recruitdetail"]=function()a:showRecruitDetail()end return b end
function updateLayer(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TOPANIMAL_RECRUIT)then return end a.
_raffle_info=g.mainData.activityTopAnimalRaffleData:getRaffleInfo()a.btn_left:setVisible(false)a.btn_right:setVisible(false)a
.tfd_left:setText("")a._cur_luck=a._raffle_info.curScore or 0 a._lb_jifen_num:setText(a._cur_luck)a.luck_info=a._raffle_info.
boxList local b=a._cur_luck/a._max_luck*100 if b>100 then b=100 end a.progress_goal:setPercent(b)a:resetBtn()end function
createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_buy"]=g.soundConst.
SOUND_CHAT_SEND_BTN b["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Button_refresh"]=g.soundConst.SOUND_CHAT_SEND_BTN b[
"Button_box1"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box2"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box3"]=g.
soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box4"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_box5"]=g.soundConst.
SOUND_UI_DIANJIBAOXIANG b["Button_pointLeft"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG b["Button_pointRight"]=g.soundConst.
SOUND_UI_DIANJIBAOXIANG b["Image_plus1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recruit1"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Button_recruit10"]=g.soundConst.SOUND_CHAT_SEND_BTN b[
"Button_recruitdetail"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"refreshTimer",172)function
resetHotRefreshTimer(a)local b=g.mainData.activityTopAnimalRaffleData:getLeftRaffleTime()a._lessSec=b a._tfd_timer:setText(g.
timeUtil:getDayTimeStringBySecond(a._lessSec))if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end
if b<=0 then return end a._timerId=g.timerManager:addTimer(1,a._onTimer,a._infoChange,b,a,a)end function _onTimer(a)a.
_lessSec=a._lessSec-1 a._tfd_timer:setText(g.timeUtil:getDayTimeStringBySecond(a._lessSec))end function _infoChange(a)a:
clearTimer()a.panelReward:setVisible(false)a:close()g.moduleManager.close(g.panelNameConst.
activityTopAnimalRaffleAchievePanel)end _B(_M,"initBtns",5507,"getHeroIdsByPos",2179,"updateCurAndNextHero",7569)function
resetBtn(a)Logger.showInfo("resetBtn--%s",a.luck_info)local b=g.mainData.activityTopAnimalRaffleData._raffle_info.gotNum+1
local c=g.mainData.activityTopAnimalRaffleData._raffle_info.boxNumLimit a.labelRound:setText(b)a.labelRoundAll:setText("/"..c
)for d=1,5 do local e=d if e==5 then e=6 end if a.luck_info[d].state==1 then picName=string.format("public_box_%d_full",e)
disPicName=string.format("public_box_%d_open",e)a.tb_boxbtn[d]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.
PublicSource,picName))a.tb_boxbtn[d]:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,disPicName)
)if not a._armature[d]then a._armature[d]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a.tb_boxbtn[d])a.
_armature_down[d]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a.tb_boxbtn[d],-999)a._armature[d]:setScale(0.7)a
._armature_down[d]:setScale(0.7)end a.tb_boxbtn[d]:setBright(true)elseif a.luck_info[d].state==0 then if a._armature[d]~=nil
then a._armature[d]:removeFromParentAndCleanup(true)a._armature[d]=nil end if a._armature_down[d]~=nil then a._armature_down[
d]:removeFromParentAndCleanup(true)a._armature_down[d]=nil end a.tb_boxbtn[d]:loadTextureNormal(string.format("%sbox/%s.png",
g.resPathConst.PublicSource,string.format("public_box_%d_close",e)))elseif a.luck_info[d].state==-1 then Logger.showInfo(
"kkkkk1")if a._armature[d]~=nil then Logger.showInfo("kkkkk2")a._armature[d]:removeFromParentAndCleanup(true)a._armature[d]=
nil end if a._armature_down[d]~=nil then a._armature_down[d]:removeFromParentAndCleanup(true)a._armature_down[d]=nil end a.
tb_boxbtn[d]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",e)
))end a.tb_boxbtn[d]:setBright(a.luck_info[d].state~=-1)a.tb_lab_box[d]:setText(a.luck_info[d].needScore)end end _B(_M,
"backHandler",143,"onTouchDetailAttrPanel",2,"heroClickHandler",36,"cutNewHero",5335)function openBox(a,b)local c=a.luck_info
[b]local d=function()end g.moduleManager.open(g.panelNameConst.activityTopAnimalRaffleRewardPanel,{data=c,cb=d,pos=b,hot_pos=
a.show_pos})end _B(_M,"buyTokenHandler",2432,"openBuyTokenPanel",7746)function butTicketHandler(a)local b=g.mainData.
activityTopAnimalRaffleData:getCostDataByType(2)local c=b[2]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",
data=c})end _B(_M,"buyHandler",5325)function showTaskPanel(a)if g.mainData.activityTopAnimalRaffleData:checkIsOpen()then g.
moduleManager.open(g.panelNameConst.activityTopAnimalRaffleAchievePanel,{})else g.alertSuspend:showAlert(lang("activity_2"))
end end function showRecruitDetail(a)g.moduleManager.open(g.panelNameConst.introductionPanel,166)end function successRaffle(a
,b)a:stopAudio()local c=b.data.reward local d=b.data._tp local e=g.mainData.activityTopAnimalRaffleData:getDataByStr(
"eachScore")local f=g.mainData.activityTopAnimalRaffleData:getDataByStr("curScore")-(d==3 and 10 or 1)*e g.moduleManager.
open(g.panelNameConst.activityTopAnimalRewardPanel,{items=c,luck_per=f,tid=a.cur_hero_tid,pos=a.show_pos,typeid=d})a.
_cur_luck=a._raffle_info["curScore"]a:updateLayer()end _B(_M,"cbRaffleRefresh",2164)end)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRaffleProxy",function(...)module(...,_SC"BaseProxy",_PS)
TemplateItem=_RS"item.TemplateItem"_raffle_info={}_cost_items={}RAFFLE_TYPE={TICKET=1,TOKEN=2,TOKEN_TEN=3}_B(_M,"ins",951,
"ctor",223)function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_TOPANIMAL_RAFFLE_GETINFO end _B(_M,
"_moduleRequestArgs",37)function essentialData(a)return{g.mainData.activityTopAnimalRaffleData}end function parseData(a,b)a.
_raffle_info={}a._cost_items={}a._cost_tips={}if b then g.mainData.activityTopAnimalRaffleData:setRaffleInfo(b)a._raffle_info
=g.mainData.activityTopAnimalRaffleData:getRaffleInfo()end end function initRaffleCsvInfo(a)g.mainData.
activityTopAnimalRaffleData:setRaffleInfo()end function resetHotData(a)if g.mainData.activityTopAnimalRaffleData:checkIsOpen(
)then g.network:sendMsg(g.netConst.CS_ACTIVITY_TOPANIMAL_RAFFLE_GETINFO,function(b,c)a:onResponseRefreshHotDataRaffle(b,c)end
)else g.alertSuspend:showAlert(lang("activity_2"))end end function onResponseRefreshHotDataRaffle(a,b,c)g.mainData.
activityTopAnimalRaffleData:setRaffleInfo(b)a._raffle_info=g.mainData.activityTopAnimalRaffleData:getRaffleInfo(
)sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REFRESH,nil)end _B(_M,"getRaffleInfo",66,"getRaffleData",65)function
getMaxLuckNum(a)return g.mainData.activityTopAnimalRaffleData:getDataByStr("luckTop")end function getCostItemIdByIndex(a)g.
mainData.activityTopAnimalRaffleData:getCostTicketByType(a)end function updateCosetItemList(a,b)local c=g.mainData.
activityTopAnimalRaffleData:getCostDataByType(b)if c and a._cost_items[c[2]]then local d=c[3]a._cost_items[c[2]]=a.
_cost_items[c[2]]-d end end _B(_M,"sendBuyToken",7391)function sendTicketRaffleServer(a,b,c)local d=function()a.
_curRaffleType=c g.network:sendMsg(g.netConst.CS_ACTIVITY_TOPANIMAL_RAFFLE_RAFFLE,function(b,d)a:onResponseRedRaffle(b,d,c)
end,{b,(c==3)})end if not g.mainData.activityTopAnimalRaffleData:checkIsOpen()then g.alertSuspend:showAlert(lang("activity_2"
))return end if not a:checkRaffleServer(c,d)then return end d()end function sendReceiveNewHero(a,b,c)if g.mainData.
activityTopAnimalRaffleData:getInsideRewardIsOpen()then g.network:sendMsg(g.netConst.CS_ACTIVITY_TOPANIMAL_RAFFLE_OPENBOX,
function(d,e)a:onResponseReceiveLuckHeroRed(d,e,b.needScore,b.id,c)end,{boxId=b.id})else g.alertSuspend:showAlert(lang(
"activity_2"))end end function onResponseReceiveLuckHeroRed(a,b,c,d,e,f)Logger.showInfo("ret,argslimit--%s,%s",b,c)g.mainData
.activityTopAnimalRaffleData:updateBoxDataAfterRec(d,e)sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_BOX_REFRESH,c)if f
~=nil then f()end g.mainData.activityTopAnimalRaffleData:refreshRedpoint()end function checkRaffleServer(a,b,c,d)local e=g.
mainData.activityTopAnimalRaffleData:getCostDataByType(b)local f=function(b)if not b then return end local c=0 local d=false
local e={}local f=tonumber(b[1])local h=tonumber(b[2])if#b==3 then f=tonumber(b[2])h=tonumber(b[3])end local i=g.mainData.
bagData:getNumByTempId(f)local j=i a._cost_items[f]=i c=j if j and j>=h then d=true e["less_item"]=false else e["less_item"]=
true end local k=TemplateItem:new(f)local l=k:getDBTable()e["pic"]=k.small_pic e["scale"]=0.4 e["cost"]=h e["cost_itemtype"]=
f e["name"]=l["name"]e["have_num"]=c return e,d end local h={}if e then h["less_item"]=false h["less_coin"]=false h[
"less_token"]=false local i=false if e and type(e)=="table"and e[1]then local j,k=f(e)for l,m in pairs(j)do h[l]=m end i=k
end if not i then h["less_item"]=true end if b==RAFFLE_TYPE.TICKET and not i then h["less_token"]=true end h=h end if b then
Logger.showInfo("back_data--%s",h)if h then local n=true if h["less_token"]then n=false a:openSureBuyTokenPanel(h,c,d)return
end if h["less_item"]then n=false local o=h["name"]or""o=o..lang("raffle_less")g.alertSuspend:showAlert(o)end return n end
end end function openSureBuyTokenPanel(a,b,c,d)local e=b["cost_itemtype"]local f=a._cost_items[e]local h=b.cost local i=g.
databaseManager.currentConfigReader:getBuyTokenCost()local j=h-f local k=j*i local l=function()if g.spendManager:
checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(b,f)a.
_cost_items[e]=(a._cost_items[e]or 0)+j g.spendManager:spendByFixSingleData({g.priceTypeConst.GOLD,k})if c then c(d)end end,{
j})end end local m=function(a)g.mainData.activityTopAnimalRaffleData:setShowBuyFlag(a)end local n=g.mainData.
activityTopAnimalRaffleData:getShowBuyFlag()if n then l()else local o={cancelCb=nil,sureCb=l,tip1=string.format(lang(
"translate_1141"),k,j),tip2="",spendNum=0,title=lang("prompt"),cancelBtnText=lang("cancel"),sureBtnText=lang("ok"),alertType=
1,selecteCb=m}g.moduleManager.open(g.panelNameConst.spendGoldPanel,o)end end function onResponseRedRaffle(a,b,c,d)a:
updateCosetItemList(d)local e={}e.reward={}for f,h in pairs(b)do local i=g.util:parseDropsToTable(h)table.insert(e.reward,i[1
])end e._tp=d if d==1 then g.mainData.activityTopAnimalRaffleData:addGoldRaffleNum()end g.mainData.
activityTopAnimalRaffleData:addCurScore((a._curRaffleType==3 and 10)or 1)g.mainData.activityTopAnimalRaffleData:
updateBoxList()sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_SUCCESS,e)end _B(_M,"formatLimitCbData",7173)function
receiveReward(a,b,c)if g.mainData.activityTopAnimalRaffleData:getInsideRewardIsOpen()then g.network:sendMsg(g.netConst.
CS_ACTIVITY_TOPANIMAL_RAFFLE_TASK,function(c,d)a:onResponseRaffleReward(c,d,b)end,{b.id})else g.alertSuspend:showAlert(lang(
"activity_2"))end end function onResponseRaffleReward(a,b,c,d)local e={}e._rewardData=b e._taskid=d.id g.mainData.
activityTopAnimalRaffleData:updateTaskStatusByTaskId(d,1)sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REWARD_REC,e
)sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TASK_REDPOINT)g.mainData.activityTopAnimalRaffleData:refreshRedpoint()end
function useVoucher(a,b)if not g.mainData.activityTopAnimalRaffleData:getInsideRewardIsOpen()then return end g.network:
sendMsg(g.netConst.CS_ACTIVITY_TOPANIMAL_RAFFLE_VOUCHER,function(a,b)end,{b})end end)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRaffleRewardPanel",function(...)module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRaffleProxy"DropItemCell=_RM"copy.common.DropItemCell"
RaffleConst=_RC"RaffleConst"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,"ctor",6174,"addNoter",2,
"removeNoter",2,"_initLayout",8344,"_setItemContainerData",7517,"_initItemContainer",2289,"_createEventTab",2610,
"_createTabSound",1933,"_getReward",4770,"cbRaffleRefresh",2)function getName(a)return g.panelNameConst.
activityTopAnimalRaffleRewardPanel end _B(_M,"dispose",1025)end)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRewardCell",function()return function(...)module(...,_SU
"BaseListViewCell",_PS)RaffleProxy=_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRaffleProxy"ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"RewardItem=_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRewardCell2"UIEffectUtil=_RU
"UIEffectUtil"local TASK_STATUS={LUCK=1,CAN_REC=2,HAS_REC=3}function ctor(a)a._status=TASK_STATUS.CAN_REC a._proxy=
RaffleProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_topAnimal_recruit_missioncell2")a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._Lab_des=a.panel:getUIByName("Label_des")a._Lab_times=a
.panel:getUIByName("Label_times")a._Btn_rec=a.panel:getUIByName("Button_receive")a.listView_list=a.panel:getUIByName(
"ListView_reward")a._label_totalrecharge=a.panel:getUIByName("Label_totalrecharge")a.Image_received=a.panel:getUIByName(
"Image_received")a:initList()end function updateLayer(a)a._Lab_des:setText(a.data.reward_des)a._listViewAdapter:resetData(a.
data.reward_content)local b=g.mainData.activityTopAnimalRaffleData:getTaskStatusByTaskId(a.data.id)a._status=b.status a.
_Lab_times:setText((a.data.dailybuy_times-b.taskFinishNum).."/"..a.data.dailybuy_times)if a.data.type==3 then a.
_label_totalrecharge:setVisible(true)local c="todayRechargeNum"if a.data.daily_refresh~=1 then c="rechargeNum"end local d=
tostring(a.data.reward_des)local e=a.data.mission_requirements local f=1 local h=g.mainData.activityTopAnimalRaffleData:
getDataByStr(c)/f a._label_totalrecharge:setText(h.."/"..e)else a._Lab_times:setText(g.mainData.activityTopAnimalRaffleData.
_raffle_info.totalActivePoint.."/"..a.data.mission_requirements)a._label_totalrecharge:setVisible(false)end a:
setBtnSelectOrNor(b.status==2)a._Btn_rec:setVisible(b.status~=3)a.Image_received:setVisible(b.status==3)end _B(_M,"initList",
4840,"cellCreater",4088,"setData",2324)function setBtnSelectOrNor(a,b)if b==true then g.util:shader(a._Btn_rec,0,true)else g.
util:shader(a._Btn_rec,1,true)end a._Btn_rec:setTouchEnabled(true)end function setSelected(a,b)if not a.data then return end
if a.data.type==3 and a._status==1 then sendNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_CHANGE_TYPE,{typeIndex=2})end if a
.data.type==1 and a._status==1 then g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_DAYTASK)end if a._status~=2
then return end a._proxy:receiveReward(a.data)end _B(_M,"cancelSelected",601,"createTabSound",1962,"createEventTable",2631,
"dispose",1271)end end,true)_A("game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRewardCell2",
"game/modules/activity/actHunshiRaffle/ActivityHunshiRewardCell2")_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalRewardPanel",function(...)module(...,_SM
"uiModule.GainItemListInfoPanel",_PS)RaffleProxy=_RM"activity.actTopAnimalRaffle.ActivityTopAnimalRaffleProxy"
RaffleVipShowCell=_RM"raffle.RaffleVipShowCell"TemplateItem=_RS"item.TemplateItem"wupinhuode_baoguang_1=
"gainItem/wupinhuode_baoguang_1"wupinhuode_wupindonghua_1="gainItem/wupinhuode_wupindonghua_1"xingyunbx_dakai_1=
"common/xingyunbx_dakai_1"xingyunbx_dakai_2="common/xingyunbx_dakai_2"redianchoujiangTX_baiping=
"common/redianchoujiangTX_baiping"redianchoujiangTX="common/redianchoujiangTX"hongjiangchouquTX_bomb=
"common/hongjiangchouquTX_bomb"hongjiangchouquTX_up="common/hongjiangchouquTX_up"hongjiangchouquTX_down=
"common/hongjiangchouquTX_down"hongjiangchouquTX_fire_up="common/hongjiangchouquTX_fire_up"hongjiangchouquTX_fire_down=
"common/hongjiangchouquTX_fire_down"hongjiangchouquTX_up_1="common/hongjiangchouquTX_up_1"hongjiangchouquTX_up_2=
"common/hongjiangchouquTX_up_2"OpenBoxItemCell=_RM"openBox.OpenBoxItemCell"RaffleTipsItem=_RM"raffle.RaffleTipsItem"_B(_M,
"ctor",6432,"showFinished",137,"loadRes",7029,"removeRes",7030)function addNoter(a)regNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_SUCCESS,a.cbRaffleSuccess,a)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REFRESH,a.timeendNoter,a
)regNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH,a.timeendNoter,a)regNotification(g.noteConst.BAG_DATA_CHANGE,
a.updateFragNum,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_SUCCESS,a
)removeNotification(g.noteConst.NOTE_TOPANIMAL_RAFFLE_REFRESH,a)removeNotification(g.noteConst.
NOTE_TOPANIMAL_RAFFLE_TIME_REFRESH,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end function _initLayout(a)a._ui=g.
baseJsonUI:new("UI_current_reward2")a:whiteBg()a.mainLayer:addChild(a._ui)a.panel_hide=a._ui:getUIByName("Panel_hide")a.
img_bg=a._ui:getUIByName("Image_bg")a.img_bg:setVisible(true)a.panel_hide:setVisible(false)a.panel_hide:setZOrder(4)a.
tfd_title=a._ui:getUIByName("Label_choujiang")a.tfd_title:setVisible(false)a._confirmBtn=a._ui:getUIByName("Button_confirm")a
.tfd_costgold=a._ui:getUIByName("Label_buyMoreNum")a.tfd_costMore=a._ui:getUIByName("Label_7")g.util.addLabelStrokeHex(a.
tfd_costgold,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_costMore,"4d2c0f")a.tfd_costMore:setText((a._tp==3 and lang(
"raffle_ten_times")or lang("raffle_one_time")))a.img_buy_one=a._ui:getUIByName("Image_goldbuyMore")a.panel_7=a._ui:
getUIByName("Panel_7")a.panel_again=a._ui:getUIByName("Panel_again")a.tfd_frag=a._ui:getUIByName("Label_num")a.tfd_frag:
setText(" ")a.tfd_frag:setVisible(false)a._label_yongyou=a._ui:getUIByName("Label_yongyou")a._label_yongyou:setVisible(false)
a.panel_have=a._ui:getUIByName("Panel_have")a.tfd_gold=a._ui:getUIByName("Label_haveGoldNum")a.img_have_gold=a._ui:
getUIByName("Image_haveGold")a._img_titleBg=a._ui:getUIByName("Image_gongxihuode")a._itemContainerParent=a._ui:getUIByName(
"Panel_icon")a._itemContainer=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a._confirmBtn:setVisible(false)
a._confirmBtn:setPosition(ccp(a._confirmBtn:getPositionX()+160,a._confirmBtn:getPositionY()+27))a._confirmBtn:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_luck=a._ui:getUIByName("Panel_luck")a.probar_luck=a._ui:getUIByName(
"ProgressBar_7")a.tfd_pro_luck=a._ui:getUIByName("Label_luck")a.label_luck:setVisible(false)a.openBox=a._ui:getUIByName(
"Panel_show")a.openBox:setPosition(ccp(a.openBox:getPositionX(),a.openBox:getPositionY()-50))a.lb_tips1=a._ui:getUIByName(
"Label_tips1")a.lb_tips2=a._ui:getUIByName("Label_tips2")a.lb_tips3=a._ui:getUIByName("Label_tips3")a.lb_tips3:setPosition(
ccp(a.lb_tips3:getPositionX()-60,a.lb_tips3:getPositionY()))a.lb_tips2:setPosition(ccp(a.lb_tips2:getPositionX()+10,a.
lb_tips2:getPositionY()))g.util.addLabelStrokeHex(a.lb_tips2,"4d2c0f")g.util.addLabelStrokeHex(a.lb_tips3,"4d2c0f")a.lb_times
=a._ui:getUIByName("Label_times")a.lb_tips2:setText(lang("raffle_must_get"))a.lb_tips1:setVisible(false)a.lb_tips2:
setVisible(false)a.lb_tips3:setVisible(false)a.lb_times:setVisible(false)a.btn_open1=a._ui:getUIByName("Button_buyMore")a.
btn_open10=a._ui:getUIByName("Button_open10")a.btn_open1:setTouchEnabled(true)a.btn_open10:enableTitleStroke(ccc3(0x5c,0x33,
0x20),1,true)a.btn_open1:setVisible(true)a._ui:getUIByName("Button_open1"):setVisible(false)a.btn_open10:setVisible(false)a.
img_gold1=a._ui:getUIByName("Image_gold1")a.img_gold10=a._ui:getUIByName("Image_gold10")a.img_gold1:setVisible(false)a.
img_gold10:setVisible(false)a.lb_num1=a._ui:getUIByName("Label_num1")a.lb_num10=a._ui:getUIByName("Label_num10")a.lb_num1:
setVisible(false)a.lb_num10:setVisible(false)a._btn_buyAgain=a._ui:getUIByName("Panel_buyMore")a.tabListUI=a._ui:getUIByName(
"ListView_4")a.tabList=ListViewWithBaseCellAdapter:new()a._ui:addEvent(a:_createEvent())a._ui:addEvent(a:_createEvent2())a.
_ui:addTouchBeginSoundMap(a:createTabSound())a:setBtnVisible(false)a:setOutSideClose(false)a:blackBg()a:updateLayer()local b=
g.resPathConst.PublicSource.."big/public_big_redhero.jpg"a.img_bg:loadTexture(b)a.img_bg:setPosition(ccp(a.img_bg:
getPositionX()-4,a.img_bg:getPositionY()+44))end _B(_M,"whiteBg",7163,"playWhiteBg",5709)function playJuanzhouRed(a,b)local c
=-22 local d=-12 local e=function()a.panel_hide:setVisible(true)b()end local f=function()a.juanzhou_up:
removeFromParentAndCleanup(true)a.juanzhou_up=nil a.juanzhou_up_2:removeFromParentAndCleanup(true)a.juanzhou_up_2=nil end
local h=function()a.juanzhou_down:removeFromParentAndCleanup(true)a.juanzhou_down=nil end UIEffectUtil:delayDoCallback(a._ui,
0,function()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_RED1)end)UIEffectUtil:delayDoCallback(a._ui,165,function()a:
playWhiteBg()end)UIEffectUtil:delayDoCallback(a._ui,155,e)a.juanzhou_bomb=g.uiEffectUtil:playArmature(
"hongjiangchouquTX_bomb",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),160,a._ui,30,cb3)a.
juanzhou_up=g.uiEffectUtil:playArmature("hongjiangchouquTX_up_1",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.
height/2+d),1,a._ui,20,f)a.juanzhou_up_2=g.uiEffectUtil:playArmature("hongjiangchouquTX_up_2",nil,ccp(g.config.visibleSize.
width/2+c,g.config.visibleSize.height/2+d),1,a._ui,20,f)a.juanzhou_down=g.uiEffectUtil:playArmature("hongjiangchouquTX_down",
nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,10,h)g.uiEffectUtil:playArmature(
"hongjiangchouquTX_fire_up",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,100)g.
uiEffectUtil:playArmature("hongjiangchouquTX_fire_down",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+
d),1,a._ui,10)end _B(_M,"playJuanzhou",8105,"setButtonsTouchable",2151,"startMotion",7780,"_createEvent2",5226,
"createTabSound",3350,"_refresh",36,"_setData",6601,"_setListView",6472)function updateFragNum(a)if a.tfd_frag==nil then
return end local b=g.mainData.activityTopAnimalRaffleData:getCostDataByType(a._tp)local c=b[2]local d=g.mainData.bagData:
getNumByTempId(c)a.tfd_gold:setText(d)end _B(_M,"moveMotion",5475,"showItemsByStep2",5878)function playLuckTip(a,b,c)if not g
.mainData.activityTopAnimalRaffleData:getInsideRewardIsOpen()then a.label_luck:setVisible(false)return end if a.item_tip~=nil
then a.item_tip:dispose()a.item_tip:removeFromParentAndCleanup(true)a.item_tip=nil end a.item_tip=RaffleTipsItem:new()local d
=ccp(g.config.designSize.width/2,g.config.designSize.height/2)local e,f=a.label_luck:getPosition()local h=a.label_luck:
getSize()local i=a.label_luck:getParent():convertToWorldSpace(ccp(e+h.width/2,f+h.height*2))i=a._ui:convertToNodeSpace(i)a.
item_tip:setAnchorPoint(ccp(0.5,0.5))a.item_tip:setPosition(d)a.item_tip:setZOrder(100)a._ui:addChild(a.item_tip)local j=
function()UIEffectUtil:playMoveTo(a.item_tip,1,20,i,function()a.float_soundid=AudioEngine.playEffectByID(g.soundConst.
SOUND_RAFFLE_FLOAT)a.item_tip:dispose()a.item_tip:removeFromParentAndCleanup(true)a.item_tip=nil a:updateLuck(a._cur_luck,a.
luck_per)a.luck_per=a._cur_luck end)end a.item_tip.tfd_baoji:setVisible(false)a.item_tip:setData(b,c,j,1)end function
_moveRewardMotion(a,b,c,d,e,f)if d>#e then a.tabList:setTouchMovedEnabled(true)a:setButtonsTouchable(true)f()a:setBtnVisible(
true)if a.flag_first==true then a:updateLuck(a.luck_per)end a.flag_first=false local h=g.mainData.activityTopAnimalRaffleData
:getDataByStr("eachScore")*(a._tp==3 and 10 or 1)local i=1 a:playLuckTip(i,h)Logger.showInfo("cur_boom--%s,%s",i,h)return end
local j=e[d]local k=UIEffectUtil:playArmatureOnce("wupinhuode_wupindonghua_1",nil,ccp(85,65),1,j,nil,function()j:initItem()
end)k:setScale(1.2)local l=120 local m=120 local n=j:getPositionX()local o=j:getPositionY()j:setPosition(ccp(l,m))local p=
CCArray:create()p:addObject(CCMoveTo:create(c/2,ccp(n,o)))local q=CCCallFunc:create(function()local a=UIEffectUtil:
playArmatureOnce("wupinhuode_uibao_1",nil,ccp(85,65),2,j,2)a:setScale(1.2)end)p:addObject(q)local r=CCCallFunc:create(
function()j:setOpacity(255)Logger.showInfo("celldatak--%s,%s",#e,j["data"])local g=function()d=d+1 a:_moveRewardMotion(b,c,d,
e,f)end a:checkSpecialItem(index,j,g)end)p:addObject(r)j:runAction(CCSequence:create(p))end _B(_M,"_sortPanel",8167,
"checkSpecialItem",3771,"setRewardMoveMotion",7306)function buyHandler(a)if a._tp==1 then if g.mainData.
activityTopAnimalRaffleData:getCurGoldNum()+1>=g.mainData.activityTopAnimalRaffleData:getDaliyGoldCostMaxNum()then local b=
lang("gold_num_useup")g.alertSuspend:showAlert(b)return end end if a.float_soundid then AudioEngine.stopEffect(a.
float_soundid)end a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(false)a._proxy:sendTicketRaffleServer(a.pos,a._tp)end
function updateCost(a)local b=g.mainData.activityTopAnimalRaffleData:getCostDataByType(a._tp)a.tfd_costgold:setText(b[3])
local c=TemplateItem:new(b[2])if c.small_pic then a.img_buy_one:loadTexture(c.small_pic)a.img_have_gold:loadTexture(c.
small_pic)end local d=g.mainData.bagData:getNumByTempId(b[2])a.tfd_gold:setText(d)if d<b[3]then a.lb_num1:setColor(ccc3(0xdc,
0x37,0x37))else a.lb_num1:setColor(ccc3(0xec,0xd7,0xb7))end end function updateBtnInfo(a)if a._tp==1 then local b=g.mainData.
activityTopAnimalRaffleData:getCurGoldNum()local c=g.mainData.activityTopAnimalRaffleData:getDaliyGoldCostMaxNum()a.
_btn_buyAgain:setTouchEnabled(c>b)end end _B(_M,"timeendNoter",597,"cbRaffleSuccess",4503,"resetLayer",821,"removeAllItems",
5152)function updateLuck(a,b,c)if not g.mainData.activityTopAnimalRaffleData:getInsideRewardIsOpen()then a.label_luck:
setVisible(false)return end local d=b Logger.showInfo("updateLuck--%s,%s",b,a._max_luck)if b>=a._max_luck then d=a._max_luck
end a.probar_luck:setPercent(d/a._max_luck*100)a.tfd_pro_luck:setText(b.."/"..a._max_luck)if c~=nil then local e={["label"]=a
.tfd_pro_luck,["startNumber"]=c,["endNumber"]=b,["motionTime"]=0.5,["motionSection"]=10,["maxScale"]=1.3,["strfmt"]="%d".."/"
..a._max_luck}g.numberUtil:numberMotion(e)end a.label_luck:setVisible(true)a.lb_tips3:setVisible(false)a.lb_tips2:setVisible(
false)end function updateLayer(a)a._max_luck=a._proxy:getMaxLuckNum()a._cur_luck=(g.mainData.activityTopAnimalRaffleData:
getDataByStr("curScore")or a._per_luck)if#a.items<=6 then a.tabListUI:setSize(CCSize(700,310))a.tabListUI:setPosition(ccp(-
220,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,3,130,20)else a.tabListUI:setSize(CCSize(800,310))a.tabListUI:
setPosition(ccp(-390,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,5,130,20)end local b=function()a:startMotion(
)end if a.flag_first==true then a:playJuanzhouRed(b)else b()end a:updateCost()a:updateBtnInfo()end _B(_M,"blackBg",7026,
"setBtnVisible",4114)function getName(a)return g.panelNameConst.activityTopAnimalRewardPanel end function backHandler(a)g.
moduleManager.close(g.panelNameConst.activityTopAnimalRewardPanel)end _B(_M,"dispose",6940)end)_R(
"game/modules/activity/actTopAnimalRaffle/ActivityTopAnimalShelfCell",function(...)module(...,_SU"BaseUI",_PS)playerTitleData
=g.mainData.playerTitleData UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",3614,"createInstance",239,"initData",575,"getItemType"
,256,"setClickCallBack",549)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_topAnimal_recruit_missoncell")a:
addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a._lab_type=a.panel:getUIByName("Label_6")a._btn_click=a.panel:getUIByName("Button_5")a._red_point=a.panel:
getUIByName("Image_buttonred_select")a._lab_type:setText(a.data.reward_name)a:refreshRedPoint()end function refreshRedPoint(a
)a._red_point:setVisible(g.mainData.activityTopAnimalRaffleData:checkTaskRedPointByType(a.data.type))end _B(_M,
"setBtnSelectOrNor",3095,"setSelected",3956,"createTabSound",1913,"createEventTable",2594,"dispose",224)end)_R(
"game/modules/activity/actTreasureBowl/ActTreasureBowlCell",function(...)module(...,_SU"BaseListViewCell",_PS)ListItem=_RM
"activity.actTreasureBowl.TreasureBowlRewardItem"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActTreasureBowlProxy=_RM"activity.actTreasureBowl.ActTreasureBowlProxy"_B(_M,"ctor",2348)function refreshUI(a)if not a.data
then return end local b=a.proxy:getActStage()local c=a.proxy:rechargeTypeInfo()[tonumber(a.data.recharge_type)]a.btn_recharge
:setVisible(b==g.actTreasureBowlConst.BUY_STAGE)a.label_recharge:setVisible(b==g.actTreasureBowlConst.BUY_STAGE)if b==g.
actTreasureBowlConst.BUY_STAGE then if c==g.actTreasureBowlConst.NOT_BUY then a.btn_get:setVisible(false)a.label_get:
setVisible(false)a.btn_recharge:setVisible(true)a.label_recharge:setVisible(true)end end if b==g.actTreasureBowlConst.
GET_REWARD_STAGE then if c==g.actTreasureBowlConst.NOT_BUY then a.btn_get:setVisible(false)a.label_get:setVisible(false)end
end if c==g.actTreasureBowlConst.ALREADY_BUY then local d=a.proxy:dayPassByRequireRecharge(a.data.recharge_type)a.
btn_recharge:setVisible(false)a.label_recharge:setVisible(false)a.btn_get:setVisible(d>=a.data.day)a.label_get:setVisible(d>=
a.data.day)if a.proxy:rewardAlreadyGet(a.data.recharge_type,a.data.day)then a.label_get:setText(lang("have_get_reward"))a.
btn_get:setTouchEnabled(false)g.util:shader(a.btn_get,1)else a.label_get:setText(lang("get_reward"))a.btn_get:
setTouchEnabled(true)g.util:shader(a.btn_get,0)end end end function setData(a,b)super.setData(a,b)a.data=b a._label_day:
setText(string.format(lang("translate_70"),b.day))a.data.reward[1].effect=true a._listViewAdapter:resetData(b.reward)a:
refreshUI()if not hasNotification(g.noteConst.NOTE_TREASURE_BOWL_CHANGE,a)then regNotification(g.noteConst.
NOTE_TREASURE_BOWL_CHANGE,a.refreshUI,a)end end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_jubaopen_cell")a:
addChild(a.panel)a._listView_item=a.panel:getUIByName("ListView_reward")a._label_day=a.panel:getUIByName("Label_day")g.util.
addLabelStroke(a._label_day,ccc3(00,00,00))a.btn_get=a.panel:getUIByName("Button_get")a.label_get=a.panel:getUIByName(
"Label_get")a.btn_recharge=a.panel:getUIByName("Button_recharge")a.label_recharge=a.panel:getUIByName("Label_recharge")a.
panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initListView()end _B(_M,
"createTabSound",3361)function createEventTable(a)local b={}b["Button_get"]=function()a:getReward()end b["Button_recharge"]=
function()a:goRecharge()end return b end function goRecharge(a)local idx=tonumber(a.data and a.data.recharge_type)or 1 local db=a.proxy:getDbData()local req=tonumber(db and db[idx]and db[idx].recharge)or 600 local cur=tonumber(a.proxy:getInfo()and a.proxy:getInfo().gold_num)or 0 local nb=math.max(10,req-cur)g.SDKUtil.pay(tostring(idx),tostring(nb),"04","TreasureBowl","NB","",{42,idx,nb})end function getReward(a)if not g.festivalManager:isOpen(g.
festivalConst.ACTIVITY_JUBAOPEN)then g.alertSuspend:showAlert(lang("translate_2384"))return end g.network:sendMsg(g.netConst.
CS_ACTIVITY_TREASURE_BOWL_RECIEVE_REWARD,function(b,c)if b=="ok"then g.rewardManager:addRewardsByFixTb(a.data.reward,false)g.
util:performWithDelay(a,function(...)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.reward)end,0)a:
setInfo()end end,{tonumber(a.data.recharge_type),tonumber(a.data.day)})end function setInfo(a)local b=a.proxy:getInfo()if not
b.va_reward[tostring(a.data.recharge_type)]then b.va_reward[tostring(a.data.recharge_type)]={}end table.insert(b.va_reward[
tostring(a.data.recharge_type)],a.data.day)a.proxy:setInfo(b)end _B(_M,"initListView",3778,"dispose",2062)end)_R(
"game/modules/activity/actTreasureBowl/ActTreasureBowlIconCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActTreasureBowlProxy=_RM"activity.actTreasureBowl.ActTreasureBowlProxy"_B(_M,"ctor",2348)function setData(a,b,c)super.
setData(a,b)a.data=b a.index=c a.Panel_down:removeAllChildrenWithCleanup(true)a.Panel_up:removeAllChildrenWithCleanup(true)a.
Panel_down:setVisible(false)a.Panel_up:setVisible(false)g.uiEffectUtil:playArmature(string.format("%s_down",a.data.
special_effects),nil,ccp(0,0),0,a.Panel_down,0)g.uiEffectUtil:playArmature(string.format("%s_up",a.data.special_effects),nil,
ccp(0,0),0,a.Panel_up,0)a.Label_recharge:setText(string.format("%dNB",a.data.recharge))local d=string.format("%sbg/%s",g.
resPathConst.PublicSource,a.data.image_resources)a.Button_recharge:loadTextures(d,d,d)end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_activity_jubaopenCell")a:addChild(a.panel)a.Label_recharge=a.panel:getUIByName("Label_recharge")a.
Panel_down=a.panel:getUIByName("Panel_down")a.Panel_up=a.panel:getUIByName("Panel_up")a.Button_recharge=a.panel:getUIByName(
"Button_recharge")g.util.addLabelStroke(a.Label_recharge,ccc3(0x42,0x1f,0x1b))a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createTabSound",1963)function createEventTable(a)local b={}b[
"Button_recharge"]=function()a:cellSelectedBySelf()end return b end function setSelected(a)if a.isSelect then return end a.
isSelect=true a.Panel_down:setVisible(true)a.Panel_up:setVisible(true)sendNotification(g.noteConst.
NOTE_TREASURE_BOWL_LIST_CHANGE,{index=a.index})end function cancelSelected(a)a.isSelect=false a.Panel_down:setVisible(false)a
.Panel_up:setVisible(false)end _B(_M,"dispose",224)end)_R("game/modules/activity/actTreasureBowl/ActTreasureBowlPanel",
function(...)module(...,_SU"BaseUI",_PS)ActTreasureBowlProxy=_RM"activity.actTreasureBowl.ActTreasureBowlProxy"ListItem=_RM
"activity.actTreasureBowl.ActTreasureBowlCell"ActTreasureBowlIconCell=_RM"activity.actTreasureBowl.ActTreasureBowlIconCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a)
super.ctor(a)a.proxy=ActTreasureBowlProxy:ins()a:loadRes()a.proxy:checkDataAvialable(function()a:dataReady()end)end _B(_M,
"dataReady",3665)function initlayout(a)a.layout=g.baseJsonUI:new("UI_activity_jubaopen")a:addChild(a.layout)a.ListView_reward
=a.layout:getUIByName("ListView_reward")a.ListView_task=a.layout:getUIByName("ListView_14")a.Label_time=a.layout:getUIByName(
"Label_time")a.Label_have_recharge=a.layout:getUIByName("Label_have_recharge")g.util.addLabelStroke(a.Label_time,ccc3(00,00,
00))g.util.addLabelStroke(a.Label_have_recharge,ccc3(00,00,00))a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewTaskAdapter:regUI(a.ListView_task,ActTreasureBowlIconCell,200,5,1,195,0)a._listViewTaskAdapter:resetData(a.proxy:
getDbData())a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_reward,ListItem,130,5,1,
185,0)a:setListViewByType(1)a:selectedIndex(1)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:
createTabSound())end function setListViewByType(a,b)local c={}local d=a.proxy:getDbData()[b].rewardtime for e=1,d do table.
insert(c,{recharge_type=b,day=e,reward=a.proxy:getDbData()[b]["reward"..e]})end a._listViewAdapter:resetData(c)end function
selectedIndex(a,b)a._listViewTaskAdapter:selectedIndex(b)end function initTimer(a)local b=a.proxy:getActStageForLeftTime()a.
Label_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:
regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end function
_lessTimerChangeFunc(a,b)local c=lang("newYear_5")if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_JUBAOPEN)then
return c end if a.proxy:getActStage()==g.actTreasureBowlConst.BUY_STAGE then c=lang("translate_2386")end if a.proxy:
getActStage()==g.actTreasureBowlConst.GET_REWARD_STAGE then c=lang("translate_2387")end return(c..g.timeUtil:
getDayTimeStringBySecond(b))end _B(_M,"_lessTimerComplete",168,"removeTime",2120)function refreshUI(a)a:initTimer()local b=a.
proxy:getDbData()[#a.proxy:getDbData()].recharge local c=math.min(a.proxy:getInfo().gold_num,b)a.Label_have_recharge:setText(
lang("translate_2469")..c.."/"..b)end function loadRes(a)g.assetManager:loadRes("common/jubaopenTX_jin_down")g.assetManager:
loadRes("common/jubaopenTX_jin_up")g.assetManager:loadRes("common/jubaopenTX_tong_down")g.assetManager:loadRes(
"common/jubaopenTX_tong_up")g.assetManager:loadRes("common/jubaopenTX_yin_down")g.assetManager:loadRes(
"common/jubaopenTX_yin_up")end function removeRes(a)g.assetManager:removeRes("common/jubaopenTX_jin_down")g.assetManager:
removeRes("common/jubaopenTX_jin_up")g.assetManager:removeRes("common/jubaopenTX_tong_down")g.assetManager:removeRes(
"common/jubaopenTX_tong_up")g.assetManager:removeRes("common/jubaopenTX_yin_down")g.assetManager:removeRes(
"common/jubaopenTX_yin_up")end _B(_M,"createTabSound",533,"createEventTable",533)function treasureBowlClick(a,b)if b and b.
data then a:setListViewByType(b.data.index)end end function infoChanged(a)if not a.proxy:getInfoChanged()then return end a.
proxy:checkDataAvialable(function()a:notifyChangeUI()end)end function notifyChangeUI(a)sendNotification(g.noteConst.
NOTE_TREASURE_BOWL_CHANGE)a:refreshUI()a:refreshRedpoint()end function refreshRedpoint(a)g.mainData.configData:setConfig(
"open_treasure_bowl_time",g.timeManager:getServerTime())g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_60]:clearState(
)g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_60)end function removeListView(a)a._listViewTaskAdapter:dispose()a
._listViewTaskAdapter=nil a._listViewAdapter:dispose()a._listViewAdapter=nil end function addNoter(a)a.proxy:bindSetter(
"info_changed",a.infoChanged,a)a.proxy:bindSetter("info",a.notifyChangeUI,a)if not hasNotification(g.noteConst.
NOTE_TREASURE_BOWL_LIST_CHANGE,a)then regNotification(g.noteConst.NOTE_TREASURE_BOWL_LIST_CHANGE,a.treasureBowlClick,a)end
end function removeNoter(a)a.proxy:unbindSetter("info_changed",a)a.proxy:unbindSetter("info",a)removeNotification(g.noteConst
.NOTE_TREASURE_BOWL_LIST_CHANGE,a)end _B(_M,"createInstance",239,"dispose",3163)end)_R(
"game/modules/activity/actTreasureBowl/ActTreasureBowlProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,
"ctor",223)function essentialData(a)return{g.mainData.actTreasureBowlData}end function _moduleRequestMethodName(a)return g.
netConst.CS_ACTIVITY_TREASURE_BOWL_GETINFO end function parseData(a,b)g.mainData.actTreasureBowlData:parseData(b)end function
getData(a)return g.mainData.actTreasureBowlData:getData()end function actTreasureBowlIsOpen(a)return g.mainData.
actTreasureBowlData:actTreasureBowlIsOpen()end function getDbData(a)return g.mainData.actTreasureBowlData:getDbData()end
function getActStartTime(a)return g.mainData.actTreasureBowlData:getActStartTime()end function getActEndTime(a)return g.
mainData.actTreasureBowlData:getActEndTime()end function getRechargeEndTime(a)local b=a:getDbData()local c=a:getActStartTime(
)return c+b[1].buytime*86400 end function checkActTreasureBowlRP(a)return g.mainData.actTreasureBowlData:
checkActTreasureBowlRP()end function getActStage(a)return g.mainData.actTreasureBowlData:getActStage()end function
getRechargeTimeLeft(a)local b=a:getDbData()local c=a:getActStartTime()local d=g.timeManager:getServerTime()local e=c+b[1].
buytime*86400 return e-d end _B(_M,"getRewardTimeLeft",2746)function getActStageForLeftTime(a)local b=a:getActStage()if b==g.
actTreasureBowlConst.BUY_STAGE then return a:getRechargeTimeLeft()end if b==g.actTreasureBowlConst.GET_REWARD_STAGE then
return a:getRewardTimeLeft()end return 0 end function getInfo(a)return g.mainData.actTreasureBowlData:getInfo()end function
setInfo(a,b)g.mainData.actTreasureBowlData:setInfo(b)end function getInfoChanged(a)return g.mainData.actTreasureBowlData:
getInfoChanged()end function rechargeTypeInfo(a)return g.mainData.actTreasureBowlData:rechargeTypeInfo()end function
bindSetter(a,b,c,d)g.mainData.actTreasureBowlData:bindSetter(b,c,d)end function unbindSetter(a,b,c)g.mainData.
actTreasureBowlData:unbindSetter(b,c)end function rewardAlreadyGet(a,b,c)return g.mainData.actTreasureBowlData:
rewardAlreadyGet(b,c)end function dayPassInRewardStage(a)return g.mainData.actTreasureBowlData:dayPassInRewardStage()end
function dayPassByRequireRecharge(a,b)return g.mainData.actTreasureBowlData:dayPassByRequireRecharge(b)end end)_R(
"game/modules/activity/actTreasureBowl/TreasureBowlRewardItem",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor"
,982,"initlayout",2)function setData(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst
.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)if b.effect then local c={}c.type=g.modelConst.
MT_NORMALEFFECT c.motion_id="touxiangkuang_up"c.path="MagicEffect/"a.effectSprite=g.actionDisplayManager:getActionSprite(c)a.
effectSprite:playArmature("touxiangkuang_up")a.effectSprite:playArmatureWithIndex(0)a.effectSprite:play()a.effectSprite:
setAnchorPoint(ccp(0.5,0.5))a.effectSprite:setScale(0.8)a._icon:addNode(a.effectSprite)a.effectSprite:setPosition(ccp(a._icon
:getSize().width/2,a._icon:getSize().height/2))end else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:setData(b)end
end _B(_M,"dispose",224)end)_R("game/modules/activity/actVip/ActivityVipBenefitCell",function(...)module(...,_SM
"activity.cell.ActivityRewardCell",_PS)ActivityVipBenefitProxy=_RM"activity.actVip.ActivityVipBenefitProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityVipItem=_RM"activity.actVip.ActivityVipItem"_B(_M,"ctor",
1572)function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_vipCell")a:addChild(a.panel)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.panel_vip=a.panel:getUIByName("Panel_vip")a.button_get=a.
panel:getUIByName("Button_get")a.panel_recharge=a.panel:getUIByName("Panel_recharge")a.label_tips1=a.panel:getUIByName(
"Label_tips1")a.button_recharge=a.panel:getUIByName("Button_recharge")a.listview=a.panel:getUIByName("ListView_reward")local
b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"a.icon=ImageView:create()a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)a.icon:setPosition(ccp(789,66))a:addChild(a.icon)a.icon:setVisible(false)a.vipNumber=g.baseNumberImage:
new(g.numberImageConst.VIP_TYPE,-3)a.vipNumber:setPosition(ccp(0,0))a.panel_vip:addChild(a.vipNumber)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,ActivityVipItem,100,5,1,100,0)end function
createTabEvent(a)local b={}b["Button_get"]=function()a:getReward()end b["Button_recharge"]=function()a:recharge()end return b
end function createTabSound(a)local b={}b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_recharge"]=g.soundConst.
SOUND_CHAT_SEND_BTN return b end _B(_M,"recharge",3719)function getReward(a)if g.util:checkBagsFullByRewards(a.reward)then
return end local b=function()a:setItemState()g.rewardManager:addRewardsByFixTb(a.reward,false)g.moduleManager.open(g.
panelNameConst.gainItemListInfoPanel,a.reward)end a.proxy:makeDailyBenefit(a.vip_level,b)end function setData(a,b)a.title=b[
"title"]a.des=b["des"]a.vip_level=b["vip_level"]a.reward=b["vip_benefit"]local c=a.proxy:getChargeRequire(a.vip_level)local d
=a.proxy:getRechargeAccumAll()a.label_tips1:setText(string.format(lang("activity_actVIP_1"),c-d))a.vipNumber:setText(a.
vip_level)a:setItemState()a:setListView()end _B(_M,"setListView",783)function setItemState(a)local b=a.proxy:vipBenefitData()
a.panel_recharge:setVisible(false)a.icon:setVisible(false)for c,d in pairs(b)do if a.vip_level==d then a.button_get:
setVisible(false)a.button_recharge:setVisible(false)a.icon:setVisible(true)return end end a.button_recharge:setVisible(true)
local e=g.mainData.userdata.vip if a.vip_level<=e then a.button_get:setVisible(true)a.button_recharge:setVisible(false)else a
.panel_recharge:setVisible(true)a.button_recharge:setVisible(true)a.button_get:setVisible(false)end end _B(_M,"dispose",2078)
end)_R("game/modules/activity/actVip/ActivityVipBenefitItem",function(...)module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityVipBenefitProxy=_RM
"activity.actVip.ActivityVipBenefitProxy"ActivityVipBenefitCell=_RM"activity.actVip.ActivityVipBenefitCell"_B(_M,"ctor",3909)
function dataReady(a)a:initlayout()a:initList()end _B(_M,"initlayout",3883)function initList(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_gold,ActivityVipBenefitCell,166,5,1,618,0)local b=a:
getListData()a._listViewAdapter:resetData(b)end function getListData(a)local b=g.databaseManager.activityVipBenefitReader:
getAllIds()local c=g.mainData.userdata.vip local d={}local e=a.proxy:vipBenefitData()for f,h in ipairs(b)do local i=g.
databaseManager.activityVipBenefitReader:getRowById(h)local j=i["vip_level"]if c+5>=j then local k=false for l,m in pairs(e)
do if j==tonumber(m)then k=true end end if not k then table.insert(d,i)end if c==j and k then table.insert(d,i)end end end
return d end function refreshList(a)if a._listViewAdapter then a._listViewAdapter:resetData(a:getListData())end end _B(_M,"createInstance",239,"dispose",224)end)_R("game/modules/activity/actVip/ActivityVipBenefitProxy",function(
...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223)function vipBenefitData(a)return g.mainData.actVipBenefitData.
vipBenefitData end function makeDailyBenefit(a,b,c)local d=function(d,e)a:onMakeDailyBenefit(d,e,b,c)end g.network:sendMsg(g.
netConst.CS_ACTIVITY_VIP_MAKE_DAILY_BENEFIT,d,{b})end function onMakeDailyBenefit(a,b,c,d,e)table.insert(a:vipBenefitData(),d
)g.actRedPointManager.rpNode_vip1:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_8)sendNotification(g.
noteConst.ACTIVITY_VIP_RED_POINT_SHOW_1)if e then e()end end function makeAllDailyBenefit(a,b)local c=function(c,d)a:onMakeAllDailyBenefit(c,d,b)end g.network:sendMsg("vipBenefit.makeAllDailyBenefit",c,{})end function onMakeAllDailyBenefit(a,b,c,d)local list=(type(b)=="table"and type(b.claimed)=="table")and b.claimed or nil local vd=a:vipBenefitData()if type(vd)~="table"then vd={}g.mainData.actVipBenefitData.vipBenefitData=vd end local seen={}for _,v in pairs(vd)do seen[tonumber(v)]=true end if list then for _,lv in ipairs(list)do local n=tonumber(lv)if n~=nil and not seen[n]then seen[n]=true table.insert(vd,n)end end else local mv=tonumber(g.mainData.userdata.vip)or 0 for lv=0,mv do if not seen[lv]then seen[lv]=true table.insert(vd,lv)end end end g.actRedPointManager.rpNode_vip1:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_8)sendNotification(g.noteConst.ACTIVITY_VIP_RED_POINT_SHOW_1)if d then d(list)end end function buy(a,b,c)local d=function(d,e)a:onBuy(d,e,b,c)end g.
network:sendMsg(g.netConst.CS_ACTIVITY_VIP_WEEKGIFT_BUY,d,{b})end function onBuy(a,b,c,d,e)local f=g.mainData.
actVipBenefitData.weekGiftData["buyInfo"]local h=f[tostring(d)]or 0 f[tostring(d)]=h+1 if e then e()end end _B(_M,
"getChargeRequire",1359)function getRechargeAccumAll(a)return g.mainData.userdata.vip_exp or 0 end end)_R(
"game/modules/activity/actVip/ActivityVipGoodsCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",982)
function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_vipButton")a:addChild(a.panel)a.panel:addTouchBeginSoundMap(a:
createTabSound())a.panel:addEvent(a:createTabEvent())a.button_vip=a.panel:getUIByName("Button_vip")a.panel_vip=a.panel:
getUIByName("Panel_vip")a.panel_vip:setTouchEnabled(false)a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)a.
vipNumber:setPosition(ccp(0,0))a.panel_vip:addChild(a.vipNumber)end function createTabEvent(a)local b={}b["Button_vip"]=
function()a:cellSelectedBySelf()end return b end function createTabSound(a)local b={}b["Button_vip"]=g.soundConst.
SOUND_UI_NORMAL_TABBUTTON return b end function getReward(a)if a.cbFun then a.cbFun(a.data)end end function setData(a,b,c)
super.setData(a,b,c)a.cbFun=b["cbFun"]a.id=b["id"]a.vip_package=b["vip_package"]a.vip_level=b["vip_level"]a.vipNumber:
setText(a.vip_level)end function setSelected(a)a.button_vip:setBright(false)a:getReward()end function cancelSelected(a)a.
button_vip:setBright(true)end _B(_M,"dispose",965)end)_R("game/modules/activity/actVip/ActivityVipGoodsItem",function(...
)module(...,_SU"BaseUI",_PS)ActivityVipGoodsCell=_RM"activity.actVip.ActivityVipGoodsCell"ActivityVipGoodsProxy=_RM
"activity.actVip.ActivityVipGoodsProxy"ListViewWithPageNavigatorAdapter=_RU
"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"PageNavigator=_RU"PageNavigatorUI"function
ctor(a)a.items={}a.proxy=ActivityVipGoodsProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function
dataReady(a)a:initlayout()a.index=1 a.datas=a:getListData()a:setItemData(a.datas[a.index])end function initlayout(a)a.panel=g
.baseJsonUI:new("UI_activity_vipGoodsMenu")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.image_item=a.panel:getUIByName("Image_item")a.label_des1=a.panel:getUIByName(
"Label_des1")a.Button_buy=a.panel:getUIByName("Button_buy")a.label_des=a.panel:getUIByName("Label_des2")a.Label_tips1=a.panel
:getUIByName("Label_tips1")a.Label_tips2=a.panel:getUIByName("Label_tips2")a.label_price1=a.panel:getUIByName("Label_price1")
a.label_price2=a.panel:getUIByName("Label_price2")a.panel_vip_small=a.panel:getUIByName("Panel_vip_small")a.panel_vip_big=a.
panel:getUIByName("Panel_vip_big")a.image_title=a.panel:getUIByName("Image_title")a.button_left=a.panel:getUIByName(
"Button_left")a.button_right=a.panel:getUIByName("Button_right")a.button_left:setVisible(false)g.util.addLabelStroke(a.
Label_tips1,ccc3(0,0,0))g.util.addLabelStroke(a.Label_tips2,ccc3(0,0,0))g.util.addLabelStroke(a.label_price1,ccc3(0,0,0))g.
util.addLabelStroke(a.label_price2,ccc3(0,0,0))g.util.addLabelStroke(a.label_des1,ccc3(0,0,0))g.util.addLabelStroke(a.
label_des,ccc3(0,0,0))a.Button_buy:enableTitleStroke(ccc3(0xa1,0x03,0),2,true)a.vipBigNumber=g.baseNumberImage:new(g.
numberImageConst.BIG_VIP,0)a.vipBigNumber:setPosition(ccp(-8,0))a.panel_vip_big:addChild(a.vipBigNumber)a.vipNumber=g.
baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)a.vipNumber:setPosition(ccp(0,0))a.panel_vip_small:addChild(a.vipNumber)a.
vipNumber:setText(g.mainData.userdata.vip)end function createTabEvent(a)local b={}b["Button_buy"]=function()a:buyVipGoods()
end b["Button_left"]=function()a:resetItem(-1)end b["Button_right"]=function()a:resetItem(1)end return b end _B(_M,
"createTabSound",1923)function resetItem(a,b)a.button_left:setVisible(true)a.button_right:setVisible(true)a.index=a.index+b
if a.index<=0 then a.index=1 a.button_left:setVisible(false)return elseif a.index>#a.datas then a.index=#a.datas a.
button_right:setVisible(false)return end if a.datas[a.index]then a:setItemData(a.datas[a.index])end end function buyVipGoods(
a)local b=g.mainData.userdata.vip if a.indexData["vip_level"]>b then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,
{tip1=lang("activity_actVIP_4")..a.indexData["vip_level"],tip2=lang("activity_actVIP_5")})return end local c=a.indexData[
"sale_price"][1]if not g.spendManager:checkIsEnoughByFixSingleData(c,true)then return end local d=function()a.Button_buy:
setTitleText(lang("activity_actVIP_6"))g.util:shader(a.Button_buy,1)a.Button_buy:setTouchEnabled(false)a.Button_buy:
disableTitleStroke(true)a.indexData["isGet"]=true g.rewardManager:addRewardsByFixTb(a.indexData["vip_package"],false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.indexData["vip_package"])g.spendManager:spendByFixSingleData(c)
end a.proxy:makeWeeklyBenefit(a.indexData["vip_level"],d)end function getListData(a)local b=g.databaseManager.
activityVipBenefitReader:getAllIds()local c={}local d=a.proxy:weeklyBenefitData()for e,f in ipairs(b)do local h=g.
databaseManager.activityVipBenefitReader:getRowById(f)local i=function(b)a:setItemData(b)end h["cbFun"]=i local j=h[
"vip_level"]for k,l in ipairs(d)do if j==l then h["isGet"]=true end end table.insert(c,h)end return c end function
setItemData(a,b)a.indexData=b a.label_des:setText(b["des"])a.label_price1:setText(b["sale_price"][1][2])a.label_price2:
setText(b["price"][1][2])a.vipBigNumber:setText(a.indexData["vip_level"])local c=g.mainData.userdata.vip if a.indexData[
"vip_level"]>c then a.Button_buy:setTitleText(lang("activity_8"))else a.Button_buy:setTitleText(lang("ui_121"))end if b[
"isGet"]then a.Button_buy:setTitleText(lang("ui_4722"))g.util:shader(a.Button_buy,1)a.Button_buy:setTouchEnabled(false)a.
Button_buy:disableTitleStroke(true)else g.util:shader(a.Button_buy,0)a.Button_buy:setTouchEnabled(true)a.Button_buy:
enableTitleStroke(ccc3(0xa1,0x03,0),2,true)end a:setItem(b)if a.indexData["vip_level"]<10 then a.image_title:setPosition(ccp(
350,301))else a.image_title:setPosition(ccp(372,301))end end function setItem(a,b)a:closeItems()for c=1,#b["vip_package"]do
local d=g.priceIconFactory:createIconByTable(b["vip_package"][c],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.
TIPS_TYPE_CLICK,false,true)a.image_item:addChild(d)d:setAnchorPoint(CCPoint(0,0))a.items[c]=d end end _B(_M,"closeItems",4346
,"createInstance",239)function dispose(a)a:closeItems()a.panel=nil a.proxy=nil super.dispose(a)end end)_R(
"game/modules/activity/actVip/ActivityVipGoodsProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223)
function weeklyBenefitData(a)return g.mainData.actVipBenefitData.weeklyBenefitData end function makeWeeklyBenefit(a,b,c)local
d=function(d,e)a:onMakeWeeklyBenefit(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_VIP_MAKE_WEEKLY_BENEFIT,d,{b})end
function onMakeWeeklyBenefit(a,b,c,d,e)table.insert(g.mainData.actVipBenefitData.weeklyBenefitData,d)sendNotification(g.
noteConst.ACTIVITY_VIP_RED_POINT_SHOW_2)if e then e()end end function getWeeklyRefreshTime(a)local b=g.timeManager:
getServerTime()local c=os.date("%w",b)local d=a:futureDays(c)local e=24*60*60 local f=b+e*d local h=os.date("*t",f)local i=os
.time({year=h.year,month=h.month,day=h.day,hour=0})return i-b+g.config.startSecondPerDay end function futureDays(a,b)local c=
8 if b==0 then b=7 end return c-b end end)_A("game/modules/activity/actVip/ActivityVipItem",
"game/modules/activity/actBinding/components/ActtivityRewardtemCell")_R("game/modules/activity/actVip/ActivityVipWelfareItem"
,function(...)module(...,_SM"activity.item.ActivityCommonItem",_PS)TabButtonList=_RU"TabButtonList"ActivityVipGoodsItem=_RM
"activity.actVip.ActivityVipGoodsItem"ActivityVipBenefitItem=_RM"activity.actVip.ActivityVipBenefitItem"
ActivityVipBenefitProxy=_RM"activity.actVip.ActivityVipBenefitProxy"ActivityWeeklyGiftItem=_RM"activity.actVip.ActivityWeeklyGiftItem"ActivityVipGoodsProxy=_RM
"activity.actVip.ActivityVipGoodsProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"TYPE_WELF=1 TYPE_GOODS=2 function ctor(a
,b)super.ctor(a,b)a.proxy=ActivityVipGoodsProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function
dataReady(a)a:initlayout()a:addNoter()end function addNoter(a)regNotification(g.noteConst.ACTIVITY_VIP_RED_POINT_SHOW_1,a.
showRedPoint1,a)regNotification(g.noteConst.ACTIVITY_VIP_RED_POINT_SHOW_2,a.showRedPoint2,a)end function removeNoter(a
)removeNotification(g.noteConst.ACTIVITY_VIP_RED_POINT_SHOW_1,a)removeNotification(g.noteConst.ACTIVITY_VIP_RED_POINT_SHOW_2,
a)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_vipTitle")a:addChild(a.panel)a.panel_show=a.panel:
getUIByName("Panel_show")a.button_welf=a.panel:getUIByName("Button_benefit")a.button_goods=a.panel:getUIByName("Button_goods"
)a.image_red1=a.panel:getUIByName("Image_red1")a.image_red2=a.panel:getUIByName("Image_red2")a.label_time=a.panel:
getUIByName("Label_time")g.util.addLabelStroke(a.label_time,ccc3(0x3b,0x1b,0x34))a.tabButtons=TabButtonList:new()a.tabButtons
:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}b
[a.button_welf]=function()a:tabsHandler(TYPE_WELF)end b[a.button_goods]=function()a:tabsHandler(TYPE_GOODS)end a.tabButtons:
setButtons(b)a.tabButtons:setDefaultSelect(a.button_welf)local c={a.button_welf,a.button_goods}a.tabButtons:setBtnList(c)
local d={}a.tabButtons:resetBtnVisible()if g.mainData.actVipBenefitData:getOpenServerDay()<=7 then d[2]=true end if a.
tabButtons and next(d)then a.tabButtons:setBtnVisible(d)end local e={}e[a.button_welf]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
e[a.button_goods]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(e)a.button_welf:
setTitleOffsetPosition(ccp(0,-2))a.button_goods:setTitleOffsetPosition(ccp(0,-2))a.btn_claim_all=Button:create()a.btn_claim_all:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")a.btn_claim_all:setName("Button_claimAll")a.btn_claim_all:setScale(0.88)a.btn_claim_all:setPosition(ccp(825,455))a.btn_claim_all:setTitleText("Nhận hết")a.btn_claim_all:setTitleFontSize(22)a.btn_claim_all:setTitleColor(ccc3(255,255,255))if a.btn_claim_all.enableTitleStroke then a.btn_claim_all:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end a.btn_claim_all:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:claimAllDailyBenefits()end end)a.panel:addChild(a.btn_claim_all,60)a:tabsHandler(TYPE_WELF)local f=g.mainData.
actVipBenefitData:checkShowRedPoint1()a.image_red1:setVisible(f)f=g.mainData.actVipBenefitData:checkShowRedPoint2()a.
image_red2:setVisible(f)local h=a.proxy:getWeeklyRefreshTime()a.label_time:setText(g.timeUtil:getDayTimeStringBySecond(h,true
))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_time,a._lessTimerChangeFunc,a,a.
_lessTimerComplete,a)a._timeLblAdapter:setLessTime(h)end function _getUnclaimedVipBenefitRows(a)local out={}local rdr=g.databaseManager and g.databaseManager.activityVipBenefitReader local vd=g.mainData and g.mainData.actVipBenefitData local mv=tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.vip)or 0 if not rdr or not vd then return out end for _,id in ipairs(rdr:getAllIds())do local row=rdr:getRowById(id)local lv=row and tonumber(row["vip_level"])if lv~=nil and lv<=mv and not vd:checkIsGetRewardByVip(lv)then table.insert(out,row)end end return out end function _updateClaimAllBtn(a)if not a.btn_claim_all or tolua.isnull(a.btn_claim_all)then return end local show=(a._curTab==TYPE_WELF)a.btn_claim_all:setVisible(show)if show then local has=#a:_getUnclaimedVipBenefitRows()>0 a.btn_claim_all:setTouchEnabled(has)g.util:shader(a.btn_claim_all,has and 0 or 1,true)end end function claimAllDailyBenefits(a)if a._claimingAll then return end local rows=a:_getUnclaimedVipBenefitRows()if#rows==0 then a:_updateClaimAllBtn()return end local allRw={}local byLv={}for _,r in ipairs(rows)do byLv[tonumber(r["vip_level"])]=r["vip_benefit"]for _,it in ipairs(r["vip_benefit"]or{})do table.insert(allRw,it)end end if g.util:checkBagsFullByRewards(allRw)then return end a._claimingAll=true ActivityVipBenefitProxy:ins():makeAllDailyBenefit(function(claimed)a._claimingAll=false local rw={}if type(claimed)=="table"and#claimed>0 then for _,lv in ipairs(claimed)do local tb=byLv[tonumber(lv)]if tb then for _,it in ipairs(tb)do table.insert(rw,it)end end end else rw=allRw end local merged=(#rw>0 and g.util:mergeRewards(rw))or rw if#merged>0 then g.rewardManager:addRewardsByFixTb(merged,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,merged)end if a.item and not tolua.isnull(a.item)and a.item.refreshList then a.item:refreshList()end a:_updateClaimAllBtn()end)end function resetItem(a)a.tabButtons:setDefaultSelect(a.button_welf)a:
tabsHandler(TYPE_WELF)end function _lessTimerChangeFunc(a,b)return string.format(lang("activity_actVIP_2"),g.timeUtil:
getTimeString(b,true))end _B(_M,"_lessTimerComplete",2120)function showRedPoint1(a)local b=g.actRedPointManager.rpNode_vip1:
getState()a.image_red1:setVisible(b)a:_updateClaimAllBtn()end function showRedPoint2(a)local b=g.actRedPointManager.rpNode_vip2:getState()a.
image_red2:setVisible(b)end function tabsHandler(a,b)a._curTab=b a:closeItem()if b==TYPE_WELF then a.item=ActivityVipBenefitItem:new()a.
label_time:setVisible(false)else a.item=ActivityWeeklyGiftItem:new()a.label_time:setVisible(true)if g.mainData.actVipBenefitData.showRedPoint2 then g.
mainData.actVipBenefitData.showRedPoint2=false g.actRedPointManager.rpNode_vip2:clearState()a.image_red2:setVisible(g.
actRedPointManager.rpNode_vip2:getState())g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_8)end end a.panel_show:
addChild(a.item)a:_updateClaimAllBtn()end function closeItem(a)if a.item then if tolua.isnull(a.item)then return end a.item:dispose()a.item:
removeFromParentAndCleanup(true)a.item=nil end end function dispose(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a.
_timeLblAdapter=nil end a.proxy=nil a.btn_claim_all=nil a._claimingAll=nil a:removeNoter()a:closeItem()super.dispose(a)end end)_R(
"game/modules/activity/actVip/ActivityWeeklyGiftCell",function(...)module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityVipBenefitProxy=_RM"activity.actVip.ActivityVipBenefitProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActivityVipItem=_RM"activity.actVip.ActivityVipItem"_B(_M,"ctor",1572)function initlayout(a)a.
panel=g.baseJsonUI:new("UI_activity_vipweekCell")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName("Label_name")a.label_discount=a.panel:getUIByName(
"Label_discount")a.label_price=a.panel:getUIByName("Label_price")a.button_get=a.panel:getUIByName("Button_get")a.
label_buyName=a.panel:getUIByName("Label_buyName")a.listview=a.panel:getUIByName("ListView_reward")a.label_des1=a.panel:
getUIByName("Label_des1")a.label_des2=a.panel:getUIByName("Label_des2")a.label_des3=a.panel:getUIByName("Label_des3")a.
panel_vip=a.panel:getUIByName("Panel_vip")a.panel_vipBuy=a.panel:getUIByName("Panel_vipBuy")a.panel_price=a.panel:
getUIByName("Panel_priceBg")local b=g.resPathConst.PublicSource.."icon/public_icon_goumai.png"a.icon=ImageView:create()a.icon
:setAnchorPoint(CCPoint(0.5,0.5));a.icon:loadTexture(b)a.icon:setPosition(ccp(789,78))a:addChild(a.icon)a.icon:setVisible(
false)a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)a.vipNumber:setPosition(ccp(0,0))a.panel_vip:addChild(
a.vipNumber)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,ActivityVipItem,100,5,1,
100,0)end _B(_M,"createTabEvent",2624,"createTabSound",1945,"recharge",3719)function getReward(a)if a.vip_lv>g.mainData.
userdata.vip then local vRow=g.databaseManager.vipReader and g.databaseManager.vipReader:getRowById(a.vip_lv)local reqExp=tonumber(vRow and(vRow.rechargeGold or vRow.exp or vRow.need_exp))or((tonumber(a.vip_lv)or 1)*100)local curExp=tonumber(g.mainData.userdata.gold_recharge_accum_all)or 0 local nb=math.max(60,reqExp-curExp)g.SDKUtil.pay(tostring(a.id or 1),tostring(nb),"04","VipWeeklyGift","NB","",{42,tonumber(a.id)or 1,nb})return end if g.util:checkBagsFullByRewards(a.reward)then
return end if not g.spendManager:checkIsEnoughByFixTb(a.price,true)then return end local b=function()a:setItemState()g.
rewardManager:addRewardsByFixTb(a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)g.
spendManager:spendByFixTb(a.price)end a.proxy:buy(a.id,b)end function setData(a,b)a.id=b["id"]a.title=b["name"]a.discount=b[
"discount"]a.num=b["num"]a.price=b["price"]a.reward=b["item"]a.vip_lv=b["vip_lv"]a.vipNumber:setText(a.vip_lv)a.label_name:
setText(a.title)a.label_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))a.label_price:setText(a.price[1]
[2])a:setItemState()a:setListView()local c=24 local d=a.label_name:getSize()c=c+d.width+1 a.panel_vipBuy:setPosition(ccp(c,
130))local e=740 local f=a.label_des1:getSize()e=e+f.width+1 a.label_buyName:setPosition(ccp(e,31))local g=a.label_buyName:
getSize()e=e+g.width+1 a.label_des2:setPosition(ccp(e,31))if a.vip_lv<10 then a.label_des3:setPosition(ccp(69,1))else a.
label_des3:setPosition(ccp(75,1))end end _B(_M,"setListView",783)function setItemState(a)local b=g.mainData.actVipBenefitData
.weekGiftData["buyInfo"]local c=a.num-(b[tostring(a.id)]or 0)if c>0 then a.button_get:setVisible(true)a.icon:setVisible(false
)a.panel_price:setVisible(true)else a.button_get:setVisible(false)a.icon:setVisible(true)a.panel_price:setVisible(false)end
if a.vip_lv<=g.mainData.userdata.vip then else end a.label_buyName:setText(c)end function dispose(a)a.proxy=nil a.
_listViewAdapter:dispose()if a.icon then a.icon:removeFromParentAndCleanup(true)a.icon=nil end super.dispose(a)end end)_R(
"game/modules/activity/actVip/ActivityWeeklyGiftItem",function(...)module(...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActivityVipBenefitProxy=_RM"activity.actVip.ActivityVipBenefitProxy"ActivityWeeklyGiftCell=_RM
"activity.actVip.ActivityWeeklyGiftCell"_B(_M,"ctor",3909)function dataReady(a)a:initlayout()a:initList()end _B(_M,
"initlayout",3883)function initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
ListView_gold,ActivityWeeklyGiftCell,166,5,1,618,0)local b=a:getListData()a._listViewAdapter:resetData(b)end function
getListData(a)local b=g.databaseManager.activityVipWeeklyGiftReader:getAllIds()local c={}for d,e in ipairs(b)do local f=g.
databaseManager.activityVipWeeklyGiftReader:getRowById(e)if f["lv"]<=g.mainData.userdata.level then table.insert(c,f)end end
return c end _B(_M,"createInstance",239,"dispose",224)end)_R("game/modules/activity/actWebActivity/ActivityWebActivityPanel",
function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",1613,"loadRes",2,"removeRes",2)function dataReady(a)a:loadRes()a:
updateData()a:initlayout()a:addNoter()end _B(_M,"updateData",2)function initlayout(a)a.layout=g.baseJsonUI:new(
"UI_activity_webactivity_main")a:addWidget(a.layout)a.imgPanel=a.layout:getUIByName("Panel_image")a.layout:addEvent(a:
createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())end function updateView(a)local b=a.layout:getUIByName(
"Button_quick_open")local c=a.layout:getUIByName("Button_yulan")b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)b:
setTitleOffsetPosition(ccp(1,2))c:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)c:setTitleOffsetPosition(ccp(1,2))local d={}
local e=g.config.screenSize local f=g.config.logicSSize local h=g.config.designSize local i=CCSize(g.config.fixSize.width,g.
config.fixSize.height)local j=a.imgPanel:getContentSize()d.url="https://sg2.zuiyouxi.com/web/activity/publicity.html"local k,
l,m,n=j.width,j.height,65,60 if(g.layerManager.is_need_selfAdaptation_bg)then k=k/g.layerManager.selfAdaptation_scaleX l=l/g.
layerManager.selfAdaptation_scaleX local o=CCEGLView:sharedOpenGLView():getDesignResolutionSize()local p=(o.width-g.config.
fixSize.width/g.layerManager.selfAdaptation_scaleX)/2 local q=(o.height-g.config.fixSize.height/g.layerManager.
selfAdaptation_scaleX)/2 m=p+m/g.layerManager.selfAdaptation_scaleX end d.webW=tostring(k*e.width/f.width)d.webH=tostring(l*e
.height/f.height)d.webPx=tostring((m+(h.width-i.width)/2+(f.width-h.width)/2)*e.width/f.width)if(g.layerManager.
is_need_selfAdaptation_bg)then d.webPy=tostring(n*e.height/f.height)else d.webPy=tostring((n+(h.height-i.height)/2+(f.height-
h.height)/2)*e.height/f.height)end d.showCloseBtn="0"d.showBg="0"g.SDKUtil.openCustomWebView(d)local r={Button_quick_open=
function()local b=a:getShowTips()if b then g.moduleManager.open(g.panelNameConst.webActivityTip)a:close()else a:
freeWebActivity()a:close()end end}a.layout:addEvent(r)end function getShowTips(a)local b=true local c=g.pid..
"wangyehuodong_showtips"local d=CCUserDefault:sharedUserDefault():getStringForKey(c)if d and d~=""then local e=g.timeUtil:
getFormatPassDay(d)local f=g.timeManager:getServerTime()local h=g.timeUtil:getFormatPassDay(f)b=h~=e end return b end _B(_M,
"freeWebActivity",3387,"makeActUrl",6552,"upToTopLayer",2,"addNoter",2,"removeNoter",2,"createTabSound",533,
"createEventTable",2599)function getName(a)return g.panelNameConst.webActivityPanel end function dispose(a)a:removeNoter()a:
removeRes()g.SDKUtil.closeCustomWebView()super.dispose(a)end end)_R(
"game/modules/activity/actWebActivity/ActivityWebActivityTip",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)
super.ctor(a)a:initData(c)a:initlayout()end function initData(a,b)a._isShow=true end function initlayout(a)a.layout=g.
baseJsonUI:new("UI_activity_webactivity_tips")a:addWidget(a.layout)a._image_duigou=a.layout:getUIByName("Image_gou1")a.
_image_duigou:setVisible(false)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"createTabSound",533)function createEventTable(a)local b={}b["Image_choose1"]=function()a._isShow=not a._isShow a.
_image_duigou:setVisible(not a._isShow)end b["Button_cancel"]=function()a:close()end b["Button_sure"]=function()if not a.
_isShow then local b=g.pid.."wangyehuodong_showtips"CCUserDefault:sharedUserDefault():setStringForKey(b,g.timeManager:
getServerTime())end a:freeWebActivity()a:close()end return b end function getName(a)return g.panelNameConst.webActivityTip
end _B(_M,"freeWebActivity",3387,"makeActUrl",6552,"dispose",224)end)_R("game/modules/activity/actWeekFund/actWeekFundPanel",
function(...)module(...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"actWeekFundProxy=_RM"activity.actWeekFund.actWeekFundProxy"actWeekFundCell=_RM
"activity.actWeekFund.components.actWeekFundCell"ActivityItemCell=_RM"activity.cell.ActivityItemCell"_B(_M,"createInstance",
239)function ctor(a,b,c)super.ctor(a,b)a.proxy=actWeekFundProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end
)end function dataReady(a)a.items={}a._timeLblAdapter=nil a:initPanel()a:initLihui()regNotification(g.noteConst.
NOTE_ACT_WEEKFUND_UPDATE_LAYER,a.showPanel,a)end function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_activity_TheFirstWeek_title")a:addChild(a.panel)a.uiLabelTime=a.panel:getUIByName("Label_time")a.uiLabelTitle1=a.panel:
getUIByName("Label_16_1")a.uiLabelTitle2=a.panel:getUIByName("Label_16_2")a.uiLabelshuoming=a.panel:getUIByName(
"Label_shuoming")a.uiheropos=a.panel:getUIByName("Image_bg")a.uiRechangePanel=a.panel:getUIByName("Panel_16")a.
uiLabelRechange=a.panel:getUIByName("Label_10")a.uiLabelCheck=a.panel:getUIByName("Label_check")a.uiItemPanel=a.panel:
getUIByName("Image_cellbg")a.uiListPanel=a.panel:getUIByName("Panel_13")a.uiCellList=a.panel:getUIByName("ListView_reward")a.
panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.uiLabelTime,ccc3(0
,0,0))g.util.addLabelStroke(a.uiLabelshuoming,ccc3(0,0,0))g.util.addLabelStroke(a.uiLabelTitle1,ccc3(0,0,0))g.util.
addLabelStroke(a.uiLabelTitle2,ccc3(0,0,0))g.util.addLabelStroke(a.uiLabelCheck,ccc3(0,0,0))g.util.addLabelStroke(a.
uiLabelRechange,ccc3(179,42,0))a:showPanel()end function initLihui(a)local b=1138 a.spine=g.spineSpriteManager:
getLihuiSprite(b)a.uiheropos:addChild(a.spine)a.spine:setBgVisible(false)a.spine:setPosition(ccp(180,70))a.spine:setScale(
1.25)a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)end function createTabEvent(a)local b={}b["Button_check"]=
function(...)a:checkReward()end b["Button_buy"]=function(...)a:gotoBuy()end return b end function createTabSound(a)local b={}
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function
checkReward(a)g.moduleManager.open(g.panelNameConst.actWeekFundPreviewPanel)end function gotoBuy(a)if a.proxy:getIsExpired()
then local nb=math.max(10,(tonumber(a.proxy and a.proxy.tabledata and a.proxy.tabledata.price)or 30)*10)g.SDKUtil.pay("1",tostring(nb),"04","FirstWeekFund","NB","",{42,1,nb})else g.alertSuspend:showAlert(lang("newYear_5"))end end _B(_M,
"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",2120)function showPanel(a)if a.proxy:getIsReached()then a.uiListPanel:
setVisible(true)a.uiRechangePanel:setVisible(false)a.uiLabelTime:setVisible(false)a.listViewAdapter=a.listViewAdapter or
ListViewWithBaseCellAdapter:new()a.listViewAdapter:regUI(a.uiCellList,actWeekFundCell,160,5,1,570,0)a:refreshList()else a.
uiListPanel:setVisible(false)a.uiRechangePanel:setVisible(true)a.uiLabelTime:setVisible(true)if not a._timeLblAdapter then a.
_timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.uiLabelTime,a._lessTimerChangeFunc1,a,a.
_lessTimerComplete1,a)end local b=a.proxy:getActOpenDay()*86400+g.timeUtil:getToday0AmTimeStamp(a.proxy:getBeginTime())-g.
timeManager:getServerTime()a._timeLblAdapter:setLessTime(b)if#a.items==0 then for c,d in ipairs(a.proxy.tabledata.showid)do
local e=ActivityItemCell:new()local f={reward=d,max=#a.proxy.tabledata.showid,type=1,isShowName=true}e:setData(f,c)a.
uiItemPanel:addChild(e)local h=10+((130)*(c-1))-250 e:setPosition(ccp(h,13-70))a.items[c]=e end end end a.uiLabelTime:
setVisible(not g.SDKUtil.getAppleReviewState())end _B(_M,"refreshList",1806)function getListData(a)local b={}local c=g.
mainData.userdata:checkActRewardIsChange()for d=1,a.proxy:getRewardCount()do b[d]={id=d,canRecive=a.proxy:
getIsCanReceiveByNum(d),items=a.proxy.tabledata["reward"..d..c],isRecive=a.proxy:getIsReceiveByNum(d),recivetype=a.proxy.
tabledata.type[d],}b[d].fn=function()a:rewardSuccess()end end a:sortRewardDataList(b)return b end _B(_M,"sortRewardDataList",
5232,"rewardSuccess",158,"closeItems",4346,"clearSpine",4269)function dispose(a)removeNotification(g.noteConst.
NOTE_ACT_WEEKFUND_UPDATE_LAYER,a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end a.
listViewAdapter=nil a.proxy=nil a:closeItems()a:clearSpine()a.datas=nil super.dispose(a)end end)_R(
"game/modules/activity/actWeekFund/actWeekFundProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function
ctor(a)super.ctor(a)a.tabledata=nil a:inittabledata()end function inittabledata(a)a.tabledata=g.mainData.actWeekFundData:
getDbData()end function getReward(a,b,c,d)local e=function(c,e)a:onGetReward(c,e,b,d)end g.network:sendMsg(g.netConst.
CS_ACTIVITY_WEEKFUND_RECREWARD,e,{1,b,c})end function onGetReward(a,b,c,d,e)g.mainData.actWeekFundData:saveGetReward(d)g.
actRedPointManager.rpNodes[g.activityConst.ACTIVITY_47]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.
ACTIVITY_47)if e then e()end end function getIsReached(a)return g.mainData.actWeekFundData:getIsReached()end function
getIsCanReceiveByNum(a,b)return g.mainData.actWeekFundData:getIsCanReceiveByNum(b)end function getIsReceiveByNum(a,b)return g
.mainData.actWeekFundData:getIsReceiveByNum(b)end function getBeginTime(a)return g.mainData.actWeekFundData.opentime end
function getRewardCount(a)return g.mainData.actWeekFundData.dbDatas.time[3]end function getActOpenDay(a)return g.mainData.
actWeekFundData.dbDatas.time[2]end function getIsExpired(a)return g.mainData.actWeekFundData:getIsExpired()end function
essentialData(a)return{g.mainData.actWeekFundData,g.mainData.activityData}end end)_R(
"game/modules/activity/actWeekFund/components/actWeekFundCell",function(...)module(...,_SU"BaseListViewCell",_PS)
actWeekFundProxy=_RM"activity.actWeekFund.actWeekFundProxy"ActivityItemCell=_RM"activity.cell.ActivityItemCell"function ctor(
a)super.ctor(a)a.items={}a.reward={}a.proxy=actWeekFundProxy:ins()a:initlayout()end function initlayout(a)a.panel=g.
baseJsonUI:new("UI_activity_TheFirstWeek_list")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.Label_Day=a.panel:getUIByName("Label_day")a.Button_recieve=a.panel:getUIByName(
"Button_get")a.Label_recieve=a.panel:getUIByName("Label_get")g.util.addLabelStroke(a.Label_recieve,ccc3(179,42,0))a.
Image_recieveover=a.panel:getUIByName("Image_get")end _B(_M,"createTabEvent",2754,"createTabSound",1945,"getReward",6275,
"onChooseCall",3746,"onGet",7430)function setData(a,b,c)a.index=c a.id=b.id a.cbFn=b.fn a.reward=b.items a.ware_buy_type=b.
recivetype a.Label_Day:setText(string.format(lang("ui_4345"),a.id))g.util.addLabelStroke(a.Label_Day,ccc3(150,56,0))local d=0
if a.ware_buy_type==2 then d=20 end a:closeItems()for e,f in ipairs(a.reward)do local h=ActivityItemCell:new()local i={reward
=f,max=#a.reward,type=a.ware_buy_type}h:setData(i,e)a:addChild(h)local j=30+((110+d)*(e-1))h:setPosition(ccp(j,13))a.items[e]
=h end a:setBtnState(b)end function setBtnState(a,b)if b.isRecive then a.Image_recieveover:setVisible(true)a.Button_recieve:
setVisible(false)elseif b.canRecive then a.Image_recieveover:setVisible(false)a.Button_recieve:setVisible(true)a.
Button_recieve:setTouchEnabled(true)g.util:shader(a.Button_recieve,0,false)a.Label_recieve:setColor(ccc3(255,248,208))g.util.
addLabelStroke(a.Label_recieve,ccc3(179,42,0))else a.Image_recieveover:setVisible(false)a.Button_recieve:setVisible(true)a.
Button_recieve:setTouchEnabled(false)g.util:shader(a.Button_recieve,1,false)a.Label_recieve:setColor(ccc3(255,255,255))g.util
.addLabelStroke(a.Label_recieve,ccc3(72,72,72))end end _B(_M,"closeItems",4346,"dispose",2709)end)_R(
"game/modules/activity/actWeekFund/components/actWeekFundPreview",function(...)module(...,_SU"BasePanel",_PS)
actWeekFundPreviewCell=_RM"activity.actWeekFund.components.actWeekFundPreviewCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"actWeekFundProxy=_RM"activity.actWeekFund.actWeekFundProxy"function ctor(a)super.ctor(a)a.
listViewAdapter=nil a.proxy=actWeekFundProxy:ins()a:initlayout()a:initList()a:setOutSideClose(true)a:panelReady()end function
initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_TheFirstWeek_dialog")a:addWidget(a.panel)a.label_title=a.panel:
getUIByName("Label_showtitle")a.listView_list=a.panel:getUIByName("ListView_rewardshow")g.util.addLabelStroke(a.label_title,
ccc3(79,32,0))end function initList(a)a.listViewAdapter=a.listViewAdapter or ListViewWithBaseCellAdapter:new()a.
listViewAdapter:regUI(a.listView_list,actWeekFundPreviewCell,80,15,5,80,15)local b=a:getListData()a.listViewAdapter:
resetData(b)end function getListData(a)local b={}local c=false for d=1,#a.proxy.tabledata.type do for e,f in ipairs(a.proxy.
tabledata["reward"..d])do c=false for g,h in ipairs(b)do if h[1]==f[1]and h[2]==f[2]then h[3]=h[3]+f[3]c=true end end if not
c then local i={}for j,k in ipairs(f)do i[j]=k end table.insert(b,i)end end end a:sortListData(b)return b end function
sortListData(a,b)for c,d in ipairs(b)do d.quality=g.priceIconFactory:getPriceQualityByTypeAndID(d[1],d[2])end table.sort(b,
function(a,b)return a.quality>b.quality end)return b end function getName(a)return g.panelNameConst.actWeekFundPreviewPanel
end function dispose(a)a.listViewAdapter=nil a.proxy=nil super.dispose(a)end end)_R(
"game/modules/activity/actWeekFund/components/actWeekFundPreviewCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M
,"ctor",1019,"initlayout",2)function setData(a,b,c)a:createIcon(b)end _B(_M,"createIcon",6116)function dispose(a)if a._icon
then a._icon:removeFromParentAndCleanup(true)end super.dispose(a)end end)_R(
"game/modules/activity/actWeekGift/ActWeekGiftCell",function(...)module(...,_SU"BaseListViewCell",_PS)ListItem=_RM
"activity.actTreasureBowl.TreasureBowlRewardItem"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActWeekGiftProxy
=_RM"activity.actWeekGift.ActWeekGiftProxy"function ctor(a)a.proxy=ActWeekGiftProxy:ins()a:initLayout()super.ctor(a)end
function refreshUI(a)if not a.data then return end a.image:loadTexture(string.format("%s%s",g.resPathConst.Icon,a.data.icon..
".png"))a.name:setText(a.data.name)a.proportion:setText("")if a.data.proportion then a.proportion:setText(lang(
"translate_2542")..a.data.proportion.."%")end a.gold_cost:setVisible(a.data.type==g.actWeekGiftConst.BUY_TYPE_GOLD)a.
label_free:setVisible(a.data.type==g.actWeekGiftConst.BUY_TYPE_GOLD)a.recharge_cost:setVisible(a.data.type==g.
actWeekGiftConst.BUY_TYPE_RECHARGE)if a.data.type==g.actWeekGiftConst.BUY_TYPE_GOLD then if a.data.gold==0 then a.gold_cost:
setVisible(false)a.label_free:setVisible(true)else a.gold_cost:setVisible(true)a.label_free:setVisible(false)a.gold_cost:
setText(a.data.gold)end end if a.data.type==g.actWeekGiftConst.BUY_TYPE_RECHARGE then a.recharge_cost:setText(a.data.recharge
)end a.image_get:setVisible(a.proxy:giftGetAlreadyByData(a.data))a:refreshRP()end function refreshRP(a)a.rp_icon:setVisible(
false)local b,c=g.mainData.actWeekGiftData:getDayGiftInfoById(a.data.id)local d,e=g.mainData.actWeekGiftData:
getWeekGiftInfoById(a.data.id)if(b<c)or(d<e)then a.rp_icon:setVisible(true)end end function setData(a,b)super.setData(a,b)a.
data=b a:refreshUI()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_week_gift_cell")a:addChild(a.panel)a.bg=a
.panel:getUIByName("Image_bg2")a.image=a.panel:getUIByName("Image_icon")a.name=a.panel:getUIByName("Label_name")a.proportion=
a.panel:getUIByName("Label_proportion")a.gold_cost=a.panel:getUIByName("Label_gold_cost")a.recharge_cost=a.panel:getUIByName(
"Label_recharge_cost")a.image_get=a.panel:getUIByName("Image_get")a.label_free=a.panel:getUIByName("Label_free")a.panel:
addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.name,ccc3(00,00,00))g.
util.addLabelStroke(a.proportion,ccc3(00,00,00))g.util.addLabelStroke(a.gold_cost,ccc3(00,00,00))g.util.addLabelStroke(a.
recharge_cost,ccc3(00,00,00))g.util.addLabelStroke(a.label_free,ccc3(00,00,00))a:initActWeekGiftCellRP()end function
initActWeekGiftCellRP(a)local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"a.rp_icon=ImageView:create()a.
rp_icon:setAnchorPoint(CCPoint(0,0));a.rp_icon:loadTexture(b)local c=a.panel:getSize()a.rp_icon:setPosition(ccp(c.width-25,c.
height-45))a.panel:addChild(a.rp_icon)end function createEventTable(a)local b={}b["Panel_7"]=function()a:cellSelectedBySelf()
end return b end function createTabSound(a)local b={}b["Panel_7"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end function
setSelected(a)sendNotification(g.noteConst.NOTE_ACT_WEEK_GIFT_CELL_SELECTED,a.data)a.bg:setVisible(true)end function
cancelSelected(a)a.bg:setVisible(false)end _B(_M,"dispose",224)end)_R("game/modules/activity/actWeekGift/ActWeekGiftItem",
function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",982,"initlayout",2)function setData(a,b)if a._icon==nil then a
._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_9,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:
addChild(a._icon)if b.effect then local c={}c.type=g.modelConst.MT_NORMALEFFECT c.motion_id="touxiangkuang_up"c.path=
"MagicEffect/"a.effectSprite=g.actionDisplayManager:getActionSprite(c)a.effectSprite:playArmature("touxiangkuang_up")a.
effectSprite:playArmatureWithIndex(0)a.effectSprite:play()a.effectSprite:setAnchorPoint(ccp(0.5,0.5))a.effectSprite:setScale(
0.8)a._icon:addNode(a.effectSprite)a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))end
else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:setData(b)end end _B(_M,"dispose",224)end)_R(
"game/modules/activity/actWeekGift/ActWeekGiftPanel",function(...)module(...,_SU"BaseUI",_PS)ActWeekGiftProxy=_RM
"activity.actWeekGift.ActWeekGiftProxy"ActWeekGiftCell=_RM"activity.actWeekGift.ActWeekGiftCell"ListItem=_RM
"activity.actWeekGift.ActWeekGiftItem"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"function ctor(a)super.ctor(a)a.proxy=ActWeekGiftProxy:ins()a:loadRes()a.proxy:checkDataAvialable(
function()a:dataReady()end)end function dataReady(a)a:loadRes()a:initlayout()a:addNoter()a:initUI()a:refreshUI()a:
refreshRedpoint()end function initlayout(a)a.layout=g.baseJsonUI:new("UI_activity_week_gift")a:addChild(a.layout)a.
label_surplus=a.layout:getUIByName("Label_surplus")a.gold_cost=a.layout:getUIByName("Label_gold_cost")a.recharge_cost=a.
layout:getUIByName("Label_recharge_cost")a.Label_time=a.layout:getUIByName("Label_time")a.Button_get=a.layout:getUIByName(
"Button_get")a.label_get=a.layout:getUIByName("Label_get")a.Button_sure=a.layout:getUIByName("Button_sure")a.Button_daygift=a
.layout:getUIByName("Button_daygift")a.Button_weekgift=a.layout:getUIByName("Button_weekgift")a.weekgift_red=a.layout:
getUIByName("Image_weekgift_red")a.daygift_red=a.layout:getUIByName("Image_daygift_red")a.label_daygift=a.layout:getUIByName(
"Label_daygift")a.label_weekgift=a.layout:getUIByName("Label_weekgift")a.ListView_gift=a.layout:getUIByName("ListView_big")a.
ListView_reward=a.layout:getUIByName("ListView_small")a.image_slogan_day=a.layout:getUIByName("Image_slogan_day")a.
image_slogan_week=a.layout:getUIByName("Image_slogan_week")a._listViewGiftAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewGiftAdapter:regUI(a.ListView_gift,ActWeekGiftCell,202,5,1,0,0)a._listViewRewardAdapter=ListViewWithBaseCellAdapter:
new()a._listViewRewardAdapter:regUI(a.ListView_reward,ListItem,125,0,1,185,0)a.layout:addEvent(a:createEventTable())a.layout:
addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.label_surplus,ccc3(00,00,00))g.util.addLabelStroke(a.
gold_cost,ccc3(00,00,00))g.util.addLabelStroke(a.recharge_cost,ccc3(00,00,00))g.util.addLabelStroke(a.Label_time,ccc3(00,00,
00))g.util.addLabelStroke(a.label_get,ccc3(00,00,00))end function initUI(a)local b=g.mainData.actWeekGiftData:
getWeekGiftData()a.Button_weekgift:setVisible(#b>0)end function getSelectIndex(a)if not a.selected_index then a.
selected_index=1 end if a.proxy:getInfo().info_changed_type=="normal"then a.selected_index=1 return a.selected_index end if a
.data and a.proxy:singleGiftCanGet(a.data)then return a.selected_index end if a.data and a.proxy:giftGetAlreadyByData(a.data)
then a.selected_index=1 return a.selected_index end local b=a.proxy:getInfo()[a.gift_type]if a.proxy:hasCanGetGift(b)then a.
selected_index=1 else local c=g.mainData.actWeekGiftData:getViewData(a.gift_type)for d,e in ipairs(c)do if e.id==a.data.id
then a.selected_index=e.client_index break end end end return a.selected_index end function refreshUI(a)if not a.gift_type
then a.gift_type=g.actWeekGiftConst.DAY_GIFT end a:initTimer()local b=g.mainData.actWeekGiftData:getViewData(a.gift_type)a.
_listViewGiftAdapter:resetData(b)a._listViewGiftAdapter:selectedIndex(a:getSelectIndex())a:sloganState()a:buttonState()a:
refreshRedpoint()end function sloganState(a)a.image_slogan_day:setVisible(a.gift_type==g.actWeekGiftConst.DAY_GIFT)a.
image_slogan_week:setVisible(a.gift_type==g.actWeekGiftConst.WEEK_GIFT)end function buttonState(a)a.Button_daygift:
loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_weekgift_tab2"))a.
Button_weekgift:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_weekgift_tab1"))
if a.gift_type==g.actWeekGiftConst.WEEK_GIFT then a.Button_daygift:loadTextureNormal(string.format("%s%s.png",g.resPathConst.
PublicSource,"button/public_button_weekgift_tab1"))a.Button_weekgift:loadTextureNormal(string.format("%s%s.png",g.
resPathConst.PublicSource,"button/public_button_weekgift_tab2"))end local b=0 local c=0 local d=a.proxy:getInfo()[a.gift_type
][tostring(a.data.id)]if d then b=d.received_num c=d.total end local e=a.data.buy_times a.label_surplus:setText(lang(
"ui_2407")..(e-b).."/"..e)if b>=e and c>=e then a.Button_sure:setVisible(false)a.Button_get:setVisible(true)a.Button_get:
setTouchEnabled(false)g.util:shader(a.Button_get,1,true)a.label_get:setText(lang("ui_627"))else a.Button_sure:setVisible(true
)a.Button_get:setVisible(false)if b<c then a.Button_sure:setVisible(false)a.Button_get:setVisible(true)a.Button_get:
setTouchEnabled(true)g.util:shader(a.Button_get,0,true)a.label_get:setText(lang("friend_5"))end end end function onSelected(a
,b)local c=b.data a.data=c a.selected_index=c.client_index a.gold_cost:setVisible(c.type==g.actWeekGiftConst.BUY_TYPE_GOLD)a.
recharge_cost:setVisible(c.type==g.actWeekGiftConst.BUY_TYPE_RECHARGE)if c.type==g.actWeekGiftConst.BUY_TYPE_GOLD then a.
gold_cost:setText(c.gold)end if c.type==g.actWeekGiftConst.BUY_TYPE_RECHARGE then a.recharge_cost:setText(c.recharge)end a.
_listViewRewardAdapter:resetData(c.reward)a:buttonState()end function initTimer(a)local b=a.proxy:getWeekGiftLeftTime(a.
gift_type)a.Label_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a.
_timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end
function _lessTimerChangeFunc(a,b)return(lang("translate_2543")..g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,
"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2)function createTabSound(a)local b={}b["Button_sure"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_daygift"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_weekgift"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local
b={}b["Button_sure"]=function()a:buyGift()end b["Button_get"]=function()if not a._timeLblAdapter then g.alertSuspend:
showAlert(lang("translate_2544"))return end a.proxy:getGiftByRecharge(a.data.id,a.data.reward,a.gift_type)end b[
"Button_daygift"]=function()a:dayGift()end b["Button_weekgift"]=function()a:weekGift()end return b end function dayGift(a)a.
gift_type=g.actWeekGiftConst.DAY_GIFT a.selected_index=1 a:refreshUI()end function weekGift(a)a.gift_type=g.actWeekGiftConst.
WEEK_GIFT a.selected_index=1 a:refreshUI()end function buyGift(a)if not a._timeLblAdapter then g.alertSuspend:showAlert(lang(
"translate_2544"))return end if a.data.type==g.actWeekGiftConst.BUY_TYPE_GOLD then if g.mainData.userdata.gold<a.data.gold
then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})return end local
b=string.format(lang("translate_2545"),a.data.gold,a.data.name)local c=function()a.proxy:buyGiftByGold(a.data.id,a.data.
reward,a.data.gold,a.gift_type)end g.alertManager:showAlert(b,c,lang("buyCoin_7"),nil,lang("buyCoin_8"),lang("buyCoin_9"))end
if a.data.type==g.actWeekGiftConst.BUY_TYPE_RECHARGE then local nb=(tonumber(a.data.recharge)or 6)*10 g.SDKUtil.pay(tostring(a.data.id),tostring(nb),"04",tostring(a.data.name or"WeekGift"),"NB","",{35,tonumber(a.data.id)or 1,nb})end end function
refreshRedpoint(a)g.mainData.actWeekGiftData:refreshRedpoint()a:refreshTabsRedpoint()end function refreshTabsRedpoint(a)a.
daygift_red:setVisible(g.mainData.actWeekGiftData:checkDayGiftTabRp())a.weekgift_red:setVisible(g.mainData.actWeekGiftData:
checkWeekGiftTabRp())end function addNoter(a)a.proxy:bindSetter("info",a.refreshUI,a)a.proxy:bindSetter("info_changed",a.
refreshUI,a)if not hasNotification(g.noteConst.NOTE_ACT_WEEK_GIFT_CELL_SELECTED,a)then regNotification(g.noteConst.
NOTE_ACT_WEEK_GIFT_CELL_SELECTED,a.onSelected,a)end end function removeNoter(a)a.proxy:unbindSetter("info",a)a.proxy:
unbindSetter("info_changed",a)if hasNotification(g.noteConst.NOTE_ACT_WEEK_GIFT_CELL_SELECTED,a)then removeNotification(g.
noteConst.NOTE_ACT_WEEK_GIFT_CELL_SELECTED,a)end end _B(_M,"createInstance",239)function removeListView(a)if a.
_listViewGiftAdapter then a._listViewGiftAdapter:dispose()a._listViewGiftAdapter=nil end if a._listViewRewardAdapter then a.
_listViewRewardAdapter:dispose()a._listViewRewardAdapter=nil end end _B(_M,"dispose",3162)end)_R(
"game/modules/activity/actWeekGift/ActWeekGiftProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actWeekGiftData}end _B(_M,"_moduleRequestMethodName",284)function parseData(a,b)g.
mainData.actWeekGiftData:parseData(b)end function getData(a)return g.mainData.actWeekGiftData:getData()end function
actWeekGiftIsOpen(a)return g.mainData.actWeekGiftData:actWeekGiftIsOpen()end function getDbData(a)return g.mainData.
actWeekGiftData:getDbData()end function checkActWeekGiftRP(a)return g.mainData.actWeekGiftData:checkActWeekGiftRP()end
function getInfo(a)return g.mainData.actWeekGiftData:getInfo()end function setInfo(a,b)g.mainData.actWeekGiftData:setInfo(b)
end function getWeekGiftLeftTime(a,b)local c=0 local d=g.timeManager:getServerTime()local e=g.timeUtil:getDateByTime(d)local
f=g.timeUtil:getTimeByDate({day=e.day+1,hour=0,isdst=false,min=0,month=e.month,sec=0,wday=e.wday,yday=e.yday,year=e.year})if
b==g.actWeekGiftConst.DAY_GIFT then c=f-d end if b==g.actWeekGiftConst.WEEK_GIFT then local h=tonumber(os.date("%w",d))h=h==0
and 7 or h local i=7-h c=i*24*60*60+(f-d)+g.config.startSecondPerDay end return c end function bindSetter(a,b,c,d)g.mainData.
actWeekGiftData:bindSetter(b,c,d)end function unbindSetter(a,b,c)g.mainData.actWeekGiftData:unbindSetter(b,c)end function
buyGiftByGold(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_ACTIVITY_WEEK_GIFT_BUY_GIFT,function(f,h)if f=="ok"then g.mainData.
userdata:delGoldRecharge(d)g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,c)local i=g.mainData.actWeekGiftData:getInfo()local j=i[e]local k=0 local l=0 if j[tostring(b)]then k=j
[tostring(b)].total l=j[tostring(b)].received_num else j[tostring(b)]={}end j[tostring(b)].received_num=l+1 j[tostring(b)].
total=k+1 i.flag_for_client=(not i.flag_for_client)and true or false i.info_changed_type="get"a:setInfo(i)end if f=="close"
then g.alertSuspend:showAlert(lang("translate_2430"))end end,{tonumber(b)})end function getGiftByRecharge(a,b,c,d)g.network:
sendMsg(g.netConst.CS_ACTIVITY_WEEK_GIFT_RECIEVE_REWARD,function(e,f)if e=="ok"then g.rewardManager:addRewardsByFixTb(c,false
)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)local h=0 local i=g.mainData.actWeekGiftData:getInfo()local j=
i[d]local k=j[tostring(b)]h=k.received_num k.received_num=h+1 i.flag_for_client=(not i.flag_for_client)and true or false i.
info_changed_type="get"a:setInfo(i)end if e=="close"then g.alertSuspend:showAlert(lang("translate_2430"))end end,{tonumber(b)
})end function giftGetAlreadyByData(a,b)local c,d=g.mainData.actWeekGiftData:getDayGiftInfoById(b.id)local e,f=g.mainData.
actWeekGiftData:getWeekGiftInfoById(b.id)if(d==c and d==b.buy_times)or(f==e and f==b.buy_times)then return true end return
false end function hasCanGetGift(a,b)for c,d in pairs(b)do if d.received_num<d.total then return true end end return false
end function singleGiftCanGet(a,b)local c,d=g.mainData.actWeekGiftData:getDayGiftInfoById(b.id)local e,f=g.mainData.
actWeekGiftData:getWeekGiftInfoById(b.id)if(d>c)or(f>e)then return true end return false end end)_R(
"game/modules/activity/actWeekly/ActBeautyCell",function(...)module(...,_SM"activity.actWeekly.ActWeeklyCell",_PS)
ActBeautyProxy=_RM("activity.actWeekly.ActBeautyProxy"):ins()ActBeautyDailyRewardCell=_RM
"activity.actWeekly.ActBeautyDailyRewardCell"_B(_M,"getProxy",231)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_beauty_daily_reward")a:addChild(a.panel)a._listView_item=a.panel:getUIByName("ListView")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView_item,ActBeautyDailyRewardCell,70,6,1,70,0)a.btn_get=a.
panel:getUIByName("Button")a.have_get=a.panel:getUIByName("Image")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createTitle(a,b)b:removeAllChildren()local c={["type"]=2,["fontSize"]=
20,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}local d=a:getTitleStr()local e,f=g.richTextUtil:
hypertextToTable(d)local h=g.richTextUtil:createRichTextFromTable(e,nil,c)h:setAnchorPoint(CCPoint(0,0))b:addChild(h)end
function getTitleStr(a)return string.format(lang("translate_3868"),a.data.day,a.data.num)end end)_R(
"game/modules/activity/actWeekly/ActBeautyDailyRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",223
,"setData",2506)function createIcon(a,b)if a._icon==nil then local c=g.priceTypeConst.TYPE_3 a._icon=g.priceIconFactory:
createIconByTable(b,c,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)a._icon:setPosition(ccp(0,0))else a
._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b,false)end end _B(_M,"dispose",3070)end)_R(
"game/modules/activity/actWeekly/ActBeautyPanel",function(...)module(...,_SM"activity.actWeekly.ActWeeklyPanel",_PS)
ActBeautyProxy=_RM("activity.actWeekly.ActBeautyProxy"):ins()ActBeautyCell=_RM"activity.actWeekly.ActBeautyCell"
ActBeautyRewardCell=_RM"activity.actWeekly.ActBeautyRewardCell"ActBeautyDailyRewardCell=_RM
"activity.actWeekly.ActBeautyDailyRewardCell"function resetState(a)g.mainData.actBeautyData:resetState()end _B(_M,"getProxy",
231)function getJosnName(a)return"UI_activity_beauty_main"end function initlayout(a)a.layout=g.baseJsonUI:new(a:getJosnName()
)a:addChild(a.layout)a.Ima_bigBg=a.layout:getUIByName("Image_bg_1")a.Ima_bigBg:loadTexture(
"res/jsonUI/uiSource/weekly_and_monthly/big_bg_monthly.png")a.Ima_bg=a.layout:getUIByName("Image_7")a.Ima_bg:loadTexture(
"res/jsonUI/uiSource/weekly_and_monthly/beauty_right_bg2.png")a.Ima_title=a.layout:getUIByName("Image_2")a.Ima_title:
loadTexture("res/jsonUI/uiSource/weekly_and_monthly/public_word_monthly.png")a.Ima_tip=a.layout:getUIByName("Image")a.Ima_tip
:loadTexture("res/jsonUI/uiSource/weekly_and_monthly/beauty_jifen2.png")a.Label_time=a.layout:getUIByName("Label")a.
Label_score=a.layout:getUIByName("Label_4")a.Label_taskNum=a.layout:getUIByName("Label_2")a.Btn_recharge=a.layout:
getUIByName("Button_1")a.Ima_recharge=a.layout:getUIByName("Image_1")g.util:shader(a.Ima_recharge,1,true)a.Label_tip=a.layout
:getUIByName("Label_3")a.Label_week=a.layout:getUIByName("Label_week")a.Label_month=a.layout:getUIByName("Label_month")a.
Label_week_1=a.layout:getUIByName("Label_week_1")a.Label_month_1=a.layout:getUIByName("Label_month_1")a.Label_week:
setVisible(false)a.Label_month:setVisible(true)a.tip1=a.layout:getUIByName("Label_tip_1")a.tip2=a.layout:getUIByName(
"Label_tip_2")a.tip1:setVisible(false)a.tip2:setVisible(true)a.ProgressBar_jifen=a.layout:getUIByName("ProgressBar_jifen")a.
Label_taskNum:setText(lang("ui_4494"))local b={{a.Label_week,"823D0F"},{a.Label_month,"823D0F"},{a.Label_tip,"4F2000"},{a.
tip1,"511302"},{a.tip2,"511302"},{a.Label_week_1,"823D0F"},}for c,d in ipairs(b)do g.util.addLabelStrokeHex(d[1],d[2])end a.
layout:getUIByName("Button_2"):enableTitleStroke(ccc3(130,61,15),1,true)a.layout:addEvent(a:createEventTable())a.layout:
addTouchBeginSoundMap(a:createTabSound())end function setListView(a)a.ListView_task=a.layout:getUIByName("ListView")a.
_listViewTaskAdapter=ListViewWithBaseCellAdapter:new()a._listViewTaskAdapter:regUI(a.ListView_task,ActBeautyCell,111,5,1,385,
0)a.ListView_score=a.layout:getUIByName("ListView_2")a._listViewScoreAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewScoreAdapter:regUI(a.ListView_score,ActBeautyRewardCell,64,12,1,110,0)a.ListView_buy=a.layout:getUIByName(
"ListView_1")a._listViewBuyAdapter=ListViewWithBaseCellAdapter:new()a._listViewBuyAdapter:regUI(a.ListView_buy,
ActBeautyDailyRewardCell,70,12,1,70,0)end function refreshUI(a)super.refreshUI(a)local b=a.proxy:getPlayScore()a.Label_score:
setText(b)a.ProgressBar_jifen:setPercent(b/a.proxy:getTotalScore()*100)a.Label_month_1:setVisible(true)end function
_lessTimerChangeFunc(a,b)local c=""if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BEAUTY)then return c end return(c
..g.timeUtil:getDayTimeStringBySecond(b))end function addNoter(a)regNotification(g.noteConst.NOTE_BEAUTY_REFRESH,a.refreshUI,
a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_BEAUTY_REFRESH,a)end function getIntroducId(a)return 119 end
end)_R("game/modules/activity/actWeekly/ActBeautyProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",
1207)function essentialData(a)return{g.mainData.actBeautyData}end _B(_M,"_moduleRequestMethodName",2,"parseData",36)function
getRecharge(a)return g.mainData.actBeautyData:getRecharge()end function getPlayScore(a)return g.mainData.actBeautyData:
getPlayScore()end function getRecharge(a)return g.mainData.actBeautyData:getRecharge()end function updateTaskNum(a)if not g.
mainData.actBeautyData:isOpen(true)then return end g.network:sendMsg(g.netConst.CS_BEAUTY_REC_GET_ACTIVITY,function(b,c)g.
mainData.actBeautyData:setTaskNum(b)a:updataRedPoint()sendNotification(g.noteConst.NOTE_BEAUTY_REFRESH)end,{})end function
getBuyType(a)return 15 end function getDbData(a)return g.mainData.actBeautyData:getData()end function getScoreState(a,b)if g.
mainData.actBeautyData:getVaScore()[tostring(b.id)]then return 3 end if g.mainData.actBeautyData:getPlayScore()>=b.num and g.
mainData.actBeautyData:getRecharge()then return 2 end return 1 end function getTaskState(a,b)if g.mainData.actBeautyData:
getVaTask()[tostring(b.id)]then return 0 end if a:isCanReceive(b)then return 2 end return 1 end function isCanReceive(a,b)
local c=0 for d,e in ipairs(g.mainData.actBeautyData:getTaskNum())do if e>=b.num then c=c+1 end end if c>=b.day then return
true end return false end function getTotalScore(a)if a.TotalScore then return a.TotalScore end local b=a:getDbData()a.
TotalScore=b.accumulates[#b.accumulates]return a.TotalScore end _B(_M,"getRewardDB",6448,"_getTaskDB",7608)function
getReardBuy(a)local b={}for c,d in ipairs(a:getDbData().allbuy_reward1)do local e={}e.id=c e.kind=3 e.reward={d}b[#b+1]=e end
return a:getDbData().allbuy_reward1 end function getOneKeyReward(a)local b={}local c={}local d=a:getDbData()local e=g.
mainData.actBeautyData:getVaTask()local f=g.mainData.actBeautyData:getVaScore()local h=g.mainData.actBeautyData:getPlayScore(
)local i=g.mainData.actBeautyData:getRecharge()for j=1,2 do c[j]={}end for k,l in ipairs(d.task_activity)do if a:
isCanReceive({num=l[2],day=l[1]})and not e[tostring(k)]then for m,n in ipairs(d[string.format("giftID%d",k)])do b[#b+1]=n end
c[1][#c[1]+1]=k end end local o=0 for p,q in ipairs(b)do if q[1]==g.priceTypeConst.BEAUTY_COIN then o=o+q[3]end end for r,s
in ipairs(d.accumulates)do if h+o>=s and not f[tostring(r)]and i then for t,u in ipairs(d[string.format("reward%d",r)])do b[#
b+1]=u end c[2][#c[2]+1]=r end end return b,c end function getActStageForTime(a)local b=g.timeManager:getServerTime()local c=
g.mainData.actBeautyData:getDbData().endTime return c-b end function sendOneKeyGet(a)if not g.mainData.actBeautyData:isOpen()
then return end local b,c=a:getOneKeyReward()if g.util:checkBagsFullByRewards(b)then g.alertSuspend:showAlert(lang(
"translate_1714"))return end if#b<=0 then g.alertSuspend:showAlert(lang("translate_3089"))return end g.network:sendMsg(g.
netConst.CS_BEAUTY_REC_KEY_REWARD,function(d,e)if d=="fail"then g.alertSuspend:showAlert(lang("translate_3089"))return end if
d=="ok"then for f=1,2 do for h,i in ipairs(c[f])do if f==1 then g.mainData.actBeautyData:setVaTask(i)else g.mainData.
actBeautyData:setVaScore(i)end end end g.rewardManager:addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,g.util:mergeRewards(b))sendNotification(g.noteConst.NOTE_BEAUTY_REFRESH)a:updataRedPoint()end end,{})
end function sendTaskReward(a,b)if not g.mainData.actBeautyData:isOpen()then return end if g.util:checkBagsFullByRewards(b.
reward)then g.alertSuspend:showAlert(lang("translate_1714"))return end g.network:sendMsg(g.netConst.CS_BEAUTY_REC_TASK_REWARD
,function(c,d)if c=="ok"then g.mainData.actBeautyData:setVaTask(b.id)g.rewardManager:addRewardsByFixTb(b.reward,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward)sendNotification(g.noteConst.NOTE_BEAUTY_REFRESH)a:
updataRedPoint()end end,{tonumber(b.id)})end function sendScorekReward(a,b)if not g.mainData.actBeautyData:isOpen()then
return end if g.util:checkBagsFullByRewards(b.reward)then g.alertSuspend:showAlert(lang("translate_1714"))return end g.
network:sendMsg(g.netConst.CS_BEAUTY_REC_SCORE_REWARD,function(c,d)if c=="ok"then g.mainData.actBeautyData:setVaScore(b.id)g.
rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward
)sendNotification(g.noteConst.NOTE_BEAUTY_REFRESH)a:updataRedPoint()end end,{tonumber(b.id)})end function useVoucher(a)if not
g.mainData.actBeautyData:isOpen()then return end g.network:sendMsg(g.netConst.CS_BEAUTY_USRE_VOUCHER,function(a,b)end,{})end
function updataRedPoint(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_71]:clearState()g.actRedPointManager:
setActBtnRp(g.activityConst.ACTIVITY_71)end function getRedPoint(a)if not g.mainData.actBeautyData:isOpen(true)then return
false end if#a:getOneKeyReward()>0 then return true end return false end end)_R(
"game/modules/activity/actWeekly/ActBeautyRewardCell",function(...)module(...,_SM"activity.actWeekly.ActWeeklyRewardCell",_PS
)ActBeautyProxy=_RM("activity.actWeekly.ActBeautyProxy"):ins()_B(_M,"getProxy",231)function getJosnName(a)return
"UI_activity_beauty_reward"end function initLayout(a)super.initLayout(a)a.iconGold:loadTexture(
"gameImage/priceIcon/beauty_coin_6.png")end end)_R("game/modules/activity/actWeekly/ActMonthlyCell",function(...)module(...,
_SM"activity.actWeekly.ActWeeklyCell",_PS)ActMonthlyProxy=_RM"activity.actWeekly.ActMonthlyProxy"_B(_M,"getProxy",234)
function getTitleStr(a)return string.format(lang("translate_3149"),a.data.day,a.data.num)end end)_R(
"game/modules/activity/actWeekly/ActMonthlyPanel",function(...)module(...,_SM"activity.actWeekly.ActWeeklyPanel",_PS)
ActMonthlyProxy=_RM"activity.actWeekly.ActMonthlyProxy"ActMonthlyCell=_RM"activity.actWeekly.ActMonthlyCell"
ActMonthlyRewardCell=_RM"activity.actWeekly.ActMonthlyRewardCell"function resetState(a)g.mainData.actMonthlyData:resetState()
end _B(_M,"getProxy",234)function initlayout(a)super.initlayout(a)a.Ima_bigBg:loadTexture(
"res/jsonUI/uiSource/weekly_and_monthly/big_bg_monthly.png")a.Ima_bg:loadTexture(
"res/jsonUI/uiSource/weekly_and_monthly/public_icon_monthly.png")a.Ima_title:loadTexture(
"res/jsonUI/uiSource/weekly_and_monthly/public_word_monthly.png")a.Ima_tip:loadTexture(
"res/jsonUI/uiSource/weekly_and_monthly/public_title_jifenlan.png")a.Label_week:setVisible(false)a.Label_month:setVisible(
true)a.tip1:setVisible(false)a.tip2:setVisible(true)a.Label_taskNum:setText(lang("ui_4494"))end function setListView(a)a.
ListView_task=a.layout:getUIByName("ListView")a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()a._listViewTaskAdapter:
regUI(a.ListView_task,ActMonthlyCell,128,5,1,438,0)a.ListView_score=a.layout:getUIByName("ListView_2")a._listViewScoreAdapter
=ListViewWithBaseCellAdapter:new()a._listViewScoreAdapter:regUI(a.ListView_score,ActMonthlyRewardCell,60,12,1,60,0)a.
ListView_buy=a.layout:getUIByName("ListView_1")a._listViewBuyAdapter=ListViewWithBaseCellAdapter:new()a._listViewBuyAdapter:
regUI(a.ListView_buy,ActMonthlyRewardCell,60,12,1,60,0)end function _lessTimerChangeFunc(a,b)local c=lang("ui_1730")if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_MONTHLY)then return c end return(c..g.timeUtil:getDayTimeStringBySecond(b))
end function addNoter(a)regNotification(g.noteConst.NOTE_MONTHLY_REFRESH,a.refreshUI,a)end function removeNoter(a
)removeNotification(g.noteConst.NOTE_MONTHLY_REFRESH,a)end function getIntroducId(a)return 88 end end)_R(
"game/modules/activity/actWeekly/ActMonthlyProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",1207)
function essentialData(a)return{g.mainData.actMonthlyData}end _B(_M,"_moduleRequestMethodName",2,"parseData",36)function
getRecharge(a)return g.mainData.actMonthlyData:getRecharge()end function getPlayScore(a)return g.mainData.actMonthlyData:
getPlayScore()end function getRecharge(a)return g.mainData.actMonthlyData:getRecharge()end function updateTaskNum(a)if not g.
mainData.actMonthlyData:isOpen(true)then return end g.network:sendMsg(g.netConst.CS_MONTHLY_REC_GET_ACTIVITY,function(b,c)g.
mainData.actMonthlyData:setTaskNum(b)a:updataRedPoint()sendNotification(g.noteConst.NOTE_MONTHLY_REFRESH)end,{})end function
getBuyType(a)return 2 end function getDbData(a)return g.mainData.actMonthlyData:getData()end function getScoreState(a,b)if g.
mainData.actMonthlyData:getVaScore()[tostring(b.id)]then return 3 end if g.mainData.actMonthlyData:getPlayScore()>=b.num and
g.mainData.actMonthlyData:getRecharge()then return 2 end return 1 end function getTaskState(a,b)if g.mainData.actMonthlyData:
getVaTask()[tostring(b.id)]then return 0 end if a:isCanReceive(b)then return 2 end return 1 end function isCanReceive(a,b)
local c=0 for d,e in ipairs(g.mainData.actMonthlyData:getTaskNum())do if e>=b.num then c=c+1 end end if c>=b.day then return
true end return false end function getTotalScore(a)if a.TotalScore then return a.TotalScore end a.TotalScore=0 local b=a:
getDbData()for c,d in ipairs(b.task_activity)do a.TotalScore=a.TotalScore+b[string.format("giftID%d",c)][1][3]end return a.
TotalScore end _B(_M,"getRewardDB",6448,"_getTaskDB",7608,"getReardBuy",5513)function getOneKeyReward(a)local b={}local c={}
local d=a:getDbData()local e=g.mainData.actMonthlyData:getVaTask()local f=g.mainData.actMonthlyData:getVaScore()local h=g.
mainData.actMonthlyData:getPlayScore()local i=g.mainData.actMonthlyData:getRecharge()for j=1,2 do c[j]={}end for k,l in
ipairs(d.task_activity)do if a:isCanReceive({num=l[2],day=l[1]})and not e[tostring(k)]then for m,n in ipairs(d[string.format(
"giftID%d",k)])do b[#b+1]=n end c[1][#c[1]+1]=k end end local o=0 for p,q in ipairs(b)do if q[1]==g.priceTypeConst.
MONTHLY_COIN then o=o+q[3]end end for r,s in ipairs(d.accumulates)do if h+o>=s and not f[tostring(r)]and i then for t,u in
ipairs(d[string.format("reward%d",r)])do b[#b+1]=u end c[2][#c[2]+1]=r end end return b,c end function getActStageForTime(a)
local b=g.timeManager:getServerTime()local c=g.mainData.actMonthlyData:getDbData().endTime return c-b end function
sendOneKeyGet(a)if not g.mainData.actMonthlyData:isOpen()then return end local b,c=a:getOneKeyReward()if g.util:
checkBagsFullByRewards(b)then g.alertSuspend:showAlert(lang("translate_1714"))return end if#b<=0 then g.alertSuspend:
showAlert(lang("translate_3089"))return end g.network:sendMsg(g.netConst.CS_MONTHLY_REC_KEY_REWARD,function(d,e)if d=="fail"
then g.alertSuspend:showAlert(lang("translate_3089"))return end if d=="ok"then for f=1,2 do for h,i in ipairs(c[f])do if f==1
then g.mainData.actMonthlyData:setVaTask(i)else g.mainData.actMonthlyData:setVaScore(i)end end end g.rewardManager:
addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.util:mergeRewards(b
))sendNotification(g.noteConst.NOTE_MONTHLY_REFRESH)a:updataRedPoint()end end,{})end function sendTaskReward(a,b)if not g.
mainData.actMonthlyData:isOpen()then return end if g.util:checkBagsFullByRewards(b.reward)then g.alertSuspend:showAlert(lang(
"translate_1714"))return end g.network:sendMsg(g.netConst.CS_MONTHLY_REC_TASK_REWARD,function(c,d)if c=="ok"then g.mainData.
actMonthlyData:setVaTask(b.id)g.rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,b.reward)sendNotification(g.noteConst.NOTE_MONTHLY_REFRESH)a:updataRedPoint()end end,{tonumber(b.id)})
end function sendScorekReward(a,b)if not g.mainData.actMonthlyData:isOpen()then return end if g.util:checkBagsFullByRewards(b
.reward)then g.alertSuspend:showAlert(lang("translate_1714"))return end g.network:sendMsg(g.netConst.
CS_MONTHLY_REC_SCORE_REWARD,function(c,d)if c=="ok"then g.mainData.actMonthlyData:setVaScore(b.id)g.rewardManager:
addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward)sendNotification(g.
noteConst.NOTE_MONTHLY_REFRESH)a:updataRedPoint()end end,{tonumber(b.id)})end function useVoucher(a)if not g.mainData.
actMonthlyData:isOpen()then return end g.network:sendMsg(g.netConst.CS_MONTHLY_USRE_VOUCHER,function(a,b)end,{})end function
updataRedPoint(a)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_65]:clearState()g.actRedPointManager:setActBtnRp(g.
activityConst.ACTIVITY_65)end function getRedPoint(a)if not g.mainData.actMonthlyData:isOpen(true)then return false end if#a:
getOneKeyReward()>0 then return true end return false end end)_R("game/modules/activity/actWeekly/ActMonthlyRewardCell",
function(...)module(...,_SM"activity.actWeekly.ActWeeklyRewardCell",_PS)ActMonthlyProxy=_RM
"activity.actWeekly.ActMonthlyProxy"_B(_M,"getProxy",234)function initLayout(a)super.initLayout(a)a.iconGold:loadTexture(
"gameImage/priceIcon/monthly_gold_6.png")end end)_R("game/modules/activity/actWeekly/ActWeeklyCell",function(...)module(...,
_SU"BaseListViewCell",_PS)ActWeeklyRewardCell=_RM"activity.actWeekly.ActWeeklyRewardCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActWeeklyProxy=_RM"activity.actWeekly.ActWeeklyProxy"_B(_M,"ctor",2352,"getProxy",235)function
setData(a,b)super.setData(a,b)a.data=b local c=a.proxy:getTaskState(a.data)a.btn_get:setTouchEnabled(c==2)a.btn_get:
setVisible(c~=0)a.have_get:setVisible(c==0)local d=0 if c==1 then d=1 end g.util:shader(a.btn_get,d,true)a._listViewAdapter:
resetData(a.data.reward)a:createTitle(a.panel:getUIByName("Panel_1"))end _B(_M,"createTitle",7013)function getTitleStr(a)
return string.format(lang("translate_3090"),a.data.num)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_weekly_and_monthly_daily_reward")a:addChild(a.panel)a._listView_item=a.panel:getUIByName("ListView")a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView_item,ActWeeklyRewardCell,70,6,1,70,0)a
.btn_get=a.panel:getUIByName("Button")a.have_get=a.panel:getUIByName("Image")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createTabSound(a)local b={}b["Button"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Button"]=function()a.proxy:sendTaskReward(a.data)
end return b end _B(_M,"dispose",2062)end)_R("game/modules/activity/actWeekly/ActWeeklyPanel",function(...)module(...,_SU
"BaseUI",_PS)ActWeeklyProxy=_RM"activity.actWeekly.ActWeeklyProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ActWeeklyCell=_RM
"activity.actWeekly.ActWeeklyCell"ActWeeklyRewardCell=_RM"activity.actWeekly.ActWeeklyRewardCell"function ctor(a)super.ctor(a
)a:resetState()a.proxy=a:getProxy()a.proxy:checkDataAvialable(function()a:dataReady()end)end function resetState(a)g.mainData
.actWeeklyData:resetState()end _B(_M,"getProxy",235,"dataReady",3041)function getJosnName(a)return
"UI_activity_weekly_and_monthly_main"end function initlayout(a)a.layout=g.baseJsonUI:new(a:getJosnName())a:addChild(a.layout)local bg0=a.layout:getUIByName("Image_bg")if bg0 and bg0.setScale9Enabled then local sz=bg0:getSize()bg0:setScale9Enabled(true)if sz and sz.width>0 and sz.height>0 then bg0:setSize(sz)end end
a.Ima_bigBg=a.layout:getUIByName("Image_bg_1")a.Ima_bigBg:loadTexture("jsonUI/uiSource/weekly_and_monthly/big_bg_weekly.png")
a.Ima_bg=a.layout:getUIByName("Image_7")a.Ima_bg:loadTexture("jsonUI/uiSource/weekly_and_monthly/public_icon_weekly.png")a.
Ima_title=a.layout:getUIByName("Image_2")a.Ima_title:loadTexture("jsonUI/uiSource/weekly_and_monthly/public_word_weekly.png")
a.Ima_tip=a.layout:getUIByName("Image")a.Ima_tip:loadTexture("jsonUI/uiSource/weekly_and_monthly/public_bg_jianbian.png")a.
Label_time=a.layout:getUIByName("Label")a.Label_score=a.layout:getUIByName("Label_4")a.Label_taskNum=a.layout:getUIByName(
"Label_2")a.Btn_recharge=a.layout:getUIByName("Button_1")a.Ima_recharge=a.layout:getUIByName("Image_1")g.util:shader(a.
Ima_recharge,1,true)a.Label_tip=a.layout:getUIByName("Label_3")a.Label_week=a.layout:getUIByName("Label_week")a.Label_month=a
.layout:getUIByName("Label_month")a.Label_week_1=a.layout:getUIByName("Label_week_1")a.Label_month_1=a.layout:getUIByName(
"Label_month_1")a.Label_week:setVisible(true)a.Label_month:setVisible(false)a.tip1=a.layout:getUIByName("Label_tip_1")a.tip2=
a.layout:getUIByName("Label_tip_2")a.tip1:setVisible(true)a.tip2:setVisible(false)local b={{a.Label_week,"823D0F"},{a.
Label_month,"823D0F"},{a.Label_time,"000000"},{a.Label_tip,"4F2000"},{a.Label_week_1,"823D0F"},{a.Label_month_1,"823D0F"},{a.
Label_taskNum,"000000"},}for c,d in ipairs(b)do g.util.addLabelStrokeHex(d[1],d[2])end a.layout:getUIByName("Button_2"):
enableTitleStroke(ccc3(130,61,15),1,true)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:
createTabSound())end function setListView(a)a.ListView_task=a.layout:getUIByName("ListView")a._listViewTaskAdapter=
ListViewWithBaseCellAdapter:new()a._listViewTaskAdapter:regUI(a.ListView_task,ActWeeklyCell,128,5,1,438,0)a.ListView_score=a.
layout:getUIByName("ListView_2")a._listViewScoreAdapter=ListViewWithBaseCellAdapter:new()a._listViewScoreAdapter:regUI(a.
ListView_score,ActWeeklyRewardCell,60,12,1,60,0)a.ListView_buy=a.layout:getUIByName("ListView_1")a._listViewBuyAdapter=
ListViewWithBaseCellAdapter:new()a._listViewBuyAdapter:regUI(a.ListView_buy,ActWeeklyRewardCell,60,12,1,60,0)end function
refreshUI(a)a.Label_score:setText(string.format(lang("translate_3091"),a.proxy:getPlayScore()))a.Btn_recharge:setVisible(not
a.proxy:getRecharge())a.Ima_recharge:setVisible(a.proxy:getRecharge())a.Label_week_1:setVisible(not a.proxy:getRecharge())a.
Label_month_1:setVisible(not a.proxy:getRecharge())a._listViewTaskAdapter:resetData(a.proxy:getRewardDB(1))a.
_listViewScoreAdapter:resetData(a.proxy:getRewardDB(2))a._listViewBuyAdapter:resetData(a.proxy:getReardBuy())end _B(_M,
"initTimer",6154)function _lessTimerChangeFunc(a,b)local c=lang("ui_1730")if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_WEEKLY)then return c end return(c..g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,"_lessTimerComplete",168,
"removeTime",2120)function createTabSound(a)local b={}b["Button"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_1"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function purchaseCallF(a)if
false then ConsoleProxy=require("game.modules.console.ConsoleProxy")local b=string.format("forwardPurchase %s",a.proxy:
getBuyType())ConsoleProxy:ins():sendCommand(b)else local c="04"local d=a.proxy:getDbData()[g.SDKUtil.getPL()]local e=a.proxy:
getBuyType()local f=g.databaseManager.payReader:getRowById(d)if g.mainData.bagData:getNumByTempId(f.moneytransferticket)>0 or
g.mainData.bagData:getNumByTempId(f.moneytransferticket2)>0 then return a.proxy:useVoucher()end g.SDKUtil.pay(tostring(f.id),
tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,1,d})end end function createEventTable(a)local b={}b["Button"]=
function()g.moduleManager.open(g.panelNameConst.taskPanel)end b["Button_1"]=function()a:purchaseCallF()end b["Button_2"]=
function()a.proxy:sendOneKeyGet()end b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.
introductionPanel,a:getIntroducId())end return b end function getIntroducId(a)return 87 end function addNoter(a
)regNotification(g.noteConst.NOTE_WEEKLY_REFRESH,a.refreshUI,a)end function removeNoter(a)removeNotification(g.noteConst.
NOTE_WEEKLY_REFRESH,a)end function removeListView(a)a._listViewTaskAdapter:dispose()a._listViewAdapter=nil a.
_listViewScoreAdapter:dispose()a._listViewScoreAdapter=nil a._listViewBuyAdapter:dispose()a._listViewBuyAdapter=nil end _B(_M
,"createInstance",239,"dispose",2536)end)_R("game/modules/activity/actWeekly/ActWeeklyProxy",function(...)module(...,_SC
"BaseProxy",_PS)_B(_M,"ins",951,"ctor",1207)function essentialData(a)return{g.mainData.actWeeklyData}end _B(_M,
"_moduleRequestMethodName",2,"parseData",36)function getRecharge(a)return g.mainData.actWeeklyData:getRecharge()end function
getPlayScore(a)return g.mainData.actWeeklyData:getPlayScore()end function getRecharge(a)return g.mainData.actWeeklyData:
getRecharge()end function updateTaskNum(a)if not g.mainData.actWeeklyData:isOpen(true)then return end g.network:sendMsg(g.
netConst.CS_WEEKLY_GET_TASK_NUM,function(b,c)g.mainData.actWeeklyData:setTaskNum(b)a:updataRedPoint()sendNotification(g.
noteConst.NOTE_WEEKLY_REFRESH)end,{})end function getDbData(a)return g.mainData.actWeeklyData:getData()end function
getScoreState(a,b)if g.mainData.actWeeklyData:getVaScore()[tostring(b.id)]then return 3 end if g.mainData.actWeeklyData:
getPlayScore()>=b.num and g.mainData.actWeeklyData:getRecharge()then return 2 end return 1 end function getTaskState(a,b)if g
.mainData.actWeeklyData:getVaTask()[tostring(b.id)]then return 0 end if g.mainData.actWeeklyData:getTaskNum()>=b.num then
return 2 end return 1 end _B(_M,"getBuyType",10,"getRewardDB",6448)function _getTaskDB(a,b)if a.taskDB[b]then return end a.
taskDB[b]={}local c=a:getDbData()local d={"giftID%d","reward%d"}local e={c.task_score,c.accumulates}for f,g in ipairs(e[b])do
local h={}h.num=g h.id=f h.kind=b h.reward=c[string.format(d[b],f)]a.taskDB[b][#a.taskDB[b]+1]=h end end _B(_M,"getReardBuy",
5513)function getTotalScore(a)if a.TotalScore then return a.TotalScore end a.TotalScore=0 local b=a:getDbData()for c,d in
ipairs(b.task_score)do a.TotalScore=a.TotalScore+b[string.format("giftID%d",c)][1][3]end return a.TotalScore end function
getOneKeyReward(a)local b={}local c={}local d=a:getDbData()local e=g.mainData.actWeeklyData:getVaTask()local f=g.mainData.
actWeeklyData:getVaScore()local h=g.mainData.actWeeklyData:getTaskNum()local i=g.mainData.actWeeklyData:getPlayScore()local j
=g.mainData.actWeeklyData:getRecharge()for k=1,2 do c[k]={}end for l,m in ipairs(d.task_score)do if h>=m and not e[tostring(l
)]then for n,o in ipairs(d[string.format("giftID%d",l)])do b[#b+1]=o end c[1][#c[1]+1]=l end end local p=0 for q,r in ipairs(
b)do if r[1]==g.priceTypeConst.WEELY_COIN then p=p+r[3]end end for s,t in ipairs(d.accumulates)do if i+p>=t and not f[
tostring(s)]and j then for u,v in ipairs(d[string.format("reward%d",s)])do b[#b+1]=v end c[2][#c[2]+1]=s end end return b,c
end function getActStageForTime(a)local b=g.timeManager:getServerTime()local c=g.mainData.actWeeklyData:getDbData().endTime
return c-b end function sendOneKeyGet(a)if not g.mainData.actWeeklyData:isOpen()then return end local b,c=a:getOneKeyReward()
if g.util:checkBagsFullByRewards(b)then g.alertSuspend:showAlert(lang("translate_1714"))return end if#b<=0 then g.
alertSuspend:showAlert(lang("translate_3089"))return end g.network:sendMsg(g.netConst.CS_WEEKLY_REC_KEY_REWARD,function(d,e)
if d=="fail"then g.alertSuspend:showAlert(lang("translate_3089"))return end if d=="ok"then for f=1,2 do for h,i in ipairs(c[f
])do if f==1 then g.mainData.actWeeklyData:setVaTask(i)else g.mainData.actWeeklyData:setVaScore(i)end end end g.rewardManager
:addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.util:mergeRewards(b
))sendNotification(g.noteConst.NOTE_WEEKLY_REFRESH)a:updataRedPoint()end end,{})end function sendTaskReward(a,b)if not g.
mainData.actWeeklyData:isOpen()then return end if g.util:checkBagsFullByRewards(b.reward)then g.alertSuspend:showAlert(lang(
"translate_1714"))return end g.network:sendMsg(g.netConst.CS_WEEKLY_REC_TASK_REWARD,function(c,d)if c=="can not receive"then
g.alertSuspend:showAlert(lang("translate_3089"))return end if c=="ok"then g.rewardManager:addRewardsByFixTb(b.reward,false)g.
mainData.actWeeklyData:setVaTask(b.id)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward)sendNotification(g
.noteConst.NOTE_WEEKLY_REFRESH)a:updataRedPoint()end end,{tonumber(b.id)})end function sendScorekReward(a,b)if not g.mainData
.actWeeklyData:isOpen()then return end if g.util:checkBagsFullByRewards(b.reward)then g.alertSuspend:showAlert(lang(
"translate_1714"))return end g.network:sendMsg(g.netConst.CS_WEEKLY_REC_SCORE_REWARD,function(c,d)if c=="ok"then g.mainData.
actWeeklyData:setVaScore(b.id)g.rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,b.reward)sendNotification(g.noteConst.NOTE_WEEKLY_REFRESH)a:updataRedPoint()end end,{tonumber(b.id)})
end function useVoucher(a)if not g.mainData.actWeeklyData:isOpen()then return end g.network:sendMsg(g.netConst.
CS_WEEKLY_USRE_VOUCHER,function(a,b)end,{})end function updataRedPoint(a)g.actRedPointManager.rpNodes[g.activityConst.
ACTIVITY_64]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_64)end function getRedPoint(a)if not g.
mainData.actWeeklyData:isOpen(true)then return false end if#a:getOneKeyReward()>0 then return true end return false end end
)_R("game/modules/activity/actWeekly/ActWeeklyRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)ActWeeklyProxy=
_RM"activity.actWeekly.ActWeeklyProxy"_B(_M,"ctor",2352,"getProxy",235)function setData(a,b)super.setData(a,b)a.data=b local
c=a.data local d=""if a.data.reward then c=a.data.reward[1]d=a.data.num end a.iconPanel:removeAllChildren()local e=a.
iconPanel:getContentSize()local f=g.priceTypeConst.TYPE_3 if a.data.kind then f=g.priceTypeConst.TYPE_2 end local h=g.
priceIconFactory:createIconByTable(c,f,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)h:setAnchorPoint(ccp(0.5,0.5))h:
setPosition(ccp(e.width/2,e.height/2))a.iconPanel:addChild(h)a.armature:setVisible(false)a.lockScore:setText(d)local i=a.data
.kind and a.data.kind==2 a.iconStatePanel:setVisible(i)a.iconGold:setVisible(i)a.backImage:setVisible(i)a.iconStatePanel:
setTouchEnabled(i)if i then local j=a.proxy:getScoreState(a.data)a.iconStatePanel:setTouchEnabled(j==2)a.armature:setVisible(
j==2)a.lockImage:setVisible(j==1)a.havedImage:setVisible(j==3)end end function getJosnName(a)return
"UI_activity_weekly_and_monthly_reward"end function initLayout(a)a.panel=g.baseJsonUI:new(a:getJosnName())a:addChild(a.panel)
a.lockScore=a.panel:getUIByName("Label")a.iconPanel=a.panel:getUIByName("Panel_3")a.actionPanel=a.panel:getUIByName("Panel_4"
)a.iconStatePanel=a.panel:getUIByName("Panel_2")a.lockImage=a.panel:getUIByName("Image_1")a.havedImage=a.panel:getUIByName(
"Image")a.backImage=a.panel:getUIByName("Image_6")a.iconGold=a.panel:getUIByName("Image_2")a.iconGold:loadTexture(
"gameImage/priceIcon/weekly_gold_6.png")local b=a.actionPanel:getSize()a.armature=a:createArmature()a.armature:setPosition(
ccp(b.width/2,b.height/2))a.actionPanel:addNode(a.armature)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"removeArmature",2235,"createArmature",6204)function createTabSound(a)
local b={}b["Panel_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Panel_2"]=
function()a.proxy:sendScorekReward(a.data)end return b end _B(_M,"dispose",984)end)
