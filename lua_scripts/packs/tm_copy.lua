local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local
_SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/game_TM/modules_TM/copy/CopyConsts",function(...)module(...,const)COPY_KIND_NORMAL=2 COPY_KIND_ELITE=1 COPY_GOFOOD
=4 COPY_KIND_DAILY=3 COPY_KIND_GUILD=99 COPY_KIND_DISCOVER=100 COPY_KIND_PILL=101 COPY_KIND_JOINTSKILL=102
COPY_KIND_DARK_GOLD=103 COPY_TYPE_1=1 COPY_TYPE_2=2 COPY_TYPE_3=3 COPY_EMBATTLE_POS1=1 COPY_EMBATTLE_POS2=2
COPY_EMBATTLE_POS3=3 COPY_EMBATTLE_POS4=4 COPY_GOT_BOX_REWARD="copy.copy_got_box_reward"COPY_SWEEP_CHANGE=
"copy.copy_sweep_change"COPY_PROCESS_CHANGE="copy.copy_process_change"COPY_GET_FRESHER_REWARD=
"copy.copy_get_fresher_reward"COPY_DEGREE_TYPE_1=1 COPY_DEGREE_TYPE_2=2 COPY_DEGREE_TYPE_3=3 end)_R(
"game/game_TM/modules_TM/copy/CopyEndGetFragmentPanel",function(...)module(...,_SM"copy.CopyEndGetFragmentPanel",_PS)
function dispose(a)a:_clearRes()super.super.dispose(a)end end)_R("game/game_TM/modules_TM/copy/CopyFightProxy",function(
...)module(...,_SM"copy.CopyFightProxy",_PS)super=super.super _B(_M,"ins",1057)_callback=nil _callbackparam=nil _drops=
nil _BT(_M,"essentialData",1492)_B(_M,"copyfightDataByType",2328)fightCallback=nil fightCallbackArgs=nil function
getAttackDataFromServer(a,b,c,d)if d==nil or type(d)~="function"then Logger.showFatal(
"getAttackDataFromServer中的cb只能是function");return end if c==GuideConst.FIRST_COPY_ID then g.network:sendMsg(g.netConst.CS_USER_BEFORE_LOGIN_FIGHT,
function(b)a._drops=b["drop"];d(b)end,{})else g.network:sendMsg(g.netConst_TM.CS_COPY_ATTACK,function(b)a._drops=b[
"drop"];d(b)end,{b,c})end end _BT(_M,"getFormationHeros",5211)end)_R(
"game/game_TM/modules_TM/copy/CopyFresherRewardPanel",function(...)module(...,_SU"BasePanel",_PS)CopyConsts=_RT
"copy.CopyConsts"_copyProxy=_RT("copy.CopyProxy"):ins()TemplateItem=_RS"item.TemplateItem"TemplateItemFullScreenTips=_RU
"fullScreenTips.TemplateItemFullScreenTips"UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b)super.ctor(a,b)a:initPanel()
end _B(_M,"initPanel",4242,"initComp",7936)function onFetchFresherReward(a)local b=g.mainData_TM.copyData local c=(b and b:getPassCopyNum())or 0
local d=b and b.fresherRewardIndex local e=g.databaseManager_TM.currentConfigReader:getRowById(1)e=e and e.copy_fresher_reward if not d or not e or d>#e or not e[d]
then a:close()else nextRewardData=e[d]local f=g.itemFactory_TM:getRecord(nextRewardData[2])if not f then a:close()return end local h,i i=nextRewardData[1]or 0
if c>i then h=i else h=c end h=math.max(0,h-2)i=math.max(1,i-2)local j=i-h if j==0 then a.intro1Lab:setVisible(true)a.intro2Pnl:setVisible(
false)local k=function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif b==TOUCH_EVENT_ENDED then _copyProxy:fetchFresherReward()end end a.itemBtn:addTouchEventListener(k)else a.intro1Lab:setVisible(
false)a.intro2Pnl:setVisible(true)a.intro22Lab:setText(string.format(lang("shen_79"),f.name))a.copyNumImg:setText(j)
local l=TemplateItem:new()l:initData(nextRewardData[2],1)local m={item=l,isShowInfoTips=true}local n=function(a,b)if b==
TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)elseif b==TOUCH_EVENT_ENDED then
local c=TemplateItemFullScreenTips:new(m,a)g.layerManager.tipsLayer:addChild(c)end end a.itemBtn:addTouchEventListener(n)
end a.itemBtn:loadTextureNormal(string.format("%sfresherReward/fresherReward_%d.png",g.resPathConst.GameImage,
nextRewardData[3]))a.itemNameLab:setText(f.name)a.itemNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.quality)))
a.jinduLab:setText(string.format("%d/%d",h,i))a.jinduProg:setPercent(h/i*100)end end _BT(_M,"getName",388)_B(_M,
"_createSoundTab",1953,"_createEventTab",533,"clear",992,"regNote",1198,"removeNote",638)end)_R(
"game/game_TM/modules_TM/copy/CopyProxy",function()return function(...)module(...,_SM"copy.CopyProxy",_PS)_M=getfenv(1)
local _BaseProxy_TM=require("core.BaseProxy_TM")_getMainData=_BaseProxy_TM._getMainData _getDatabaseManager=
_BaseProxy_TM._getDatabaseManager _getNetwork=_BaseProxy_TM._getNetwork _getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData
_B(_M,"ins",3539)CopyConsts=_RT"copy.CopyConsts"copyFightProxy=_RT("copy.CopyFightProxy"):ins()CopyNote=require(
"game.game_TM.consts_TM.CopyNote")function fightFailed(a,b)a._isFightSuccess=false local c=CopyAccountDto:new()c.type=
CopyAccountDto.TYPE_COPY c.fightReport=b c.battle_bg=a.battleInfo.pic c.refightCb=function()g.moduleManager.backScene()a:fightById(
a.curCopyId,nil,true,true)end g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=c})a:_fightFailedToServer()end
function _fightFailedToServer(a)g.network:sendMsg(g.netConst_TM.CS_COPY_FAIL,function()end,{a.curCopyChapterId,a.curCopyId})
sendNotification(g.noteConst.NOTE_FIGHT_PASS_SUCCESS)end function firstCopyFightEndLogic(a)local b=g.databaseManager.storyBattleReader:getRowById(
2)local c=b.content local d=string.gsub(c,"\\n","\n")local e={d}local f=0 local h=3 if b.endDelay then h=b.endDelay/1000
end local function i()f=f+1 if f>#e then g.moduleManager.open(g.sceneNameConst.createUserScene)else g.moduleManager.close(
g.panelNameConst.storySpecialTextPanel)local a=SpecialTextEventDto:new()a.text=e[f]a.endDelay=h g.moduleManager.open(g.panelNameConst.storySpecialTextPanel,{
dto=a,cb=i})end end end function setJumpGuideFight(a)if g.isNewPlayer then end end function playGuideFightVideo(a,b,c)if
a._isPlayedGuideFightVideo then if b then b()end return end if not c then g.moduleManager.open(g.panelNameConst.firstFightVideoSoundPanel)
end local d=CCFileUtils:sharedFileUtils():fullPathForFilename(g.SDKUtil.getPlatformDir().."platform_tiaoguodonghua.png")
local e={path=CCFileUtils:sharedFileUtils():fullPathForFilename("movie/openingFilm.mp4"),orientation="2",icon=d}local
function f()g.moduleManager.close(g.panelNameConst.firstFightVideoSoundPanel)if b then b()end end g.SDKUtil.playVideo(e,
f)end function fightSuccess(a,b,c)local d=false local e=CopyAccountDto:new()local f=function()if not d then g.moduleManager.open(
g.panelNameConst_TM.copySuccessPanel,{dto=e})end end local h=function()d=true local function b()d=false
removeNotification(g.noteConst_TM.LEVEL_UP_PANEL_CLOSE,a)f()end regNotification(g.noteConst_TM.LEVEL_UP_PANEL_CLOSE,b,a)
end if not b then Logger.showFatal("战报为nil，章节为："..a.curCopyChapterId.."，据点ID是："..a.curCopyId)end a:fightEnd(b,function(c,
d,h,i,j)a._isFightSuccess=true e.type=CopyAccountDto.TYPE_COPY local k=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
a.curCopyChapterId)if k.copyType==CopyConsts.COPY_TYPE_2 then e.type=CopyAccountDto.TYPE_COPY_ELITE end e.fightReport=b
e.battle_bg=a.battleInfo.pic e.starNum=c e.starBitArray=h _,e.exp=a:getCopyExp()local l=copyFightProxy:getAttackDrops()e.drop,
e.copper=a:groupDrops(l)local m=i.star_fragment if m then for n,o in pairs(m)do table.insert(e.drop,{g.priceTypeConst.ITEM,
tonumber(n),tonumber(o)})end end e.backCb=function()local function b()g.moduleManager.backScene()end a:checkFightEndPlot(
b)end e.motionEndCb=function()g.mainData_TM.heroFormationData:addExp2MajorHero(d)if j==0 and c>0 then local b=a:getCopyFundExp()
g.mainData_TM.timeMachineTraderShopData:addFundExpNum(b)end end f()end,true,true)end function checkFightEndPlot(a,b)
local function c()if b then b()end end if not a._isNeedCheckFightEndPlot then c()return end local d=g.databaseManager_TM.copyReader:getCopyInfoById(
a.curCopyId)c()end function checkFightBackToCopyEndDialog(a,b)local function c()g.moduleManager.close(g.panelNameConst_TM.copyEndGetFragmentPanel)
if b then b()end end if not a._isCopyEndDialog then c();return end a._isCopyEndDialog=false local d=g.databaseManager_TM.copyReader:getCopyInfoById(
a.curCopyId)local function e()if a._isFightSuccess and d.dialogSuccess then a:_checkFightEndFragmentMotion(d,c,true,a._isFightSuccess)
elseif(not a._isFightSuccess)and d.dialogFail then a:_checkFightEndFragmentMotion(d,c,true,a._isFightSuccess)else a:_checkFightEndFragmentMotion(
d,c,true,a._isFightSuccess)end end a:_checkFightEndFragmentMotion(d,e,false,a._isFightSuccess)end function
checkFightEndDialog(a,b,c)local function d()if b then b()end end if not a:isFirstFight(a.curCopyId)then d();return end
local e=g.databaseManager_TM.copyReader:getCopyInfoById(a.curCopyId)if c and e.dialogSuccess then d()elseif(not c)and e.dialogFail
then d()else d()end end function _getChapterStarRewardCb(a,b,c,d,e)local f=g.mainData_TM.copyData:getChapterInfoDtoById(
c)f.gotRewards:addDecimal(2^(d-1))local h=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(c)g.rewardManager_TM:addRewardsByFixTb(
h:getRewardByBoxIndex(d),false)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,h:getRewardByBoxIndex(d))
sendNotification(CopyConsts.COPY_GOT_BOX_REWARD)if e~=nil then e()end end function fightEnd(a,b,c,d,e)d=d or false if d
==true then local function f(f)if tonumber(f.battle_result)==0 then if a._inAutoTmCopySkip then a._inAutoTmCopySkip=
false a:_fightFailedToServer()sendNotification("AUTO_TM_COPY_SKIP_DONE",{success=false,chapterId=a.curCopyChapterId,
copyId=a.curCopyId})return end a:fightFailed(b)return end local h=f["addHero"]if h and h.pos then g.mainData_TM.herosData:addNewHeroAndSet2Position(
h.pos,h.heroInfo)end copyFightProxy:setAttackDrops(f["drop"])a:_copyFightEndCb(d,f,c,f['drop'],e)end g.network:sendMsg(g.netConst_TM.CS_COPY_PASS,
f,{a.curCopyChapterId,a.curCopyId,b or{}})sendNotification(g.noteConst.NOTE_FIGHT_PASS_SUCCESS)else a:_copyFightEndCb(d,
nil,c)end end function _copyFightEndCb(a,b,c,d,e,f)local h=g.databaseManager_TM.copyReader:getCopyInfoById(a.curCopyId)
local i,j,k local l=nil local m=c.star or 3 local n=false local o=nil if b==true then o=g.mainData_TM.copyData:getCopyInfoDto(
a.curCopyId)k=o.starNum local p=tonumber(c.star_status)or 0 if p>0 then l=o:addStarNumByBitDecimal(p)m=o.starNum n=m>k
else o:resetStarNum(m)a:_addChapterPassNum(h.chapterId)sendNotification(CopyConsts.COPY_PROCESS_CHANGE)end a:_addChapterStarNum(
h.chapterId,m-k)a:_reduceExecution(h.executionSpendSuccess-h.executionSpendFailed)a._newCanFightCopyIds=g.mainData_TM.copyData:caleNextCopyByCopyId(
a.curCopyId)i,j=a:getCopyExp()a._newPassCopyId=a.curCopyId a:sendNewPassCopyId()if not f then g.mainData_TM.heroFormationData:addExp2MajorHero(
j)end else end a:reduceCopyLessTimes(a.curCopyId,1)if e then local q=a:caleDropsCopperNum(e)g.mainData_TM.userdata:addCopper(
q)end local r=function()if d then if l then m=0 for a=1,3 do m=m+l:getBitValueByIndex(a)end end d(m,j,l,c,k)end end if n
then a:_dealEliteStarReward(h,o)if g._autoTmCopyEnabled then r()else g.moduleManager.open(g.panelNameConst_TM.copyStarRewardPanel,{
id=a.curCopyId,backCb=r})end else r()end end function getCopyExp(a)local b=g.databaseManager_TM.copyReader:getCopyInfoById(
a.curCopyId)return b["exp_1"],b["exp_1_hero"]end function getCopyFundExp(a)local b=g.databaseManager_TM.copyReader:getCopyInfoById(
a.curCopyId)return b["fund_exp"]end function _copySweepCb(a,b,c,d,e)local function f()if not a._breakSweepCb and d~=nil
then d(b)end end local h=g.mainData_TM.copyData:getCopyInfoDto(a.curCopyId)local i=g.databaseManager_TM.copyReader:getCopyInfoById(
a.curCopyId)a:_reduceExecution(i.executionSpendSuccess*c)a:reduceCopyLessTimes(a.curCopyId,c)local j=true if(not g.moduleManager:checkHasOpenPanel(
g.panelNameConst_TM.copySweepPanel))and(not g.moduleManager:checkHasOpenPanel(g.panelNameConst_TM.copyOneKeySweepPanel))
then j=false f()else end local k,l=a:getCopyExp()g.mainData_TM.heroFormationData:addExp2MajorHero(l*c)local m=0 for n,o
in pairs(b)do m=m+a:caleDropsCopperNum(o)end g.mainData_TM.userdata:addCopper(m)sendNotification(CopyConsts.COPY_SWEEP_CHANGE)
if j then f()end end function resetAtkNum(a,b,c)local d=g.databaseManager_TM.copyReader:getCopyInfoById(b)local e=g.mainData_TM.copyData:getCopyInfoDto(
b)local f=99 if e.resetNum>=f then g.alertSuspend:showAlert(lang("shen_80"))return end local h=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
d.chapterId)local i=a:getResetAtkNumPrice(h.copyType,e.resetNum+1)local function j()g.network:sendMsg(g.netConst_TM.CS_COPY_RESET_ATK_NUM,
function(d)a:_resetAtkNumCb(d,b,i,c)end,{d.chapterId,b})end local k={sureCb=j,tip1=lang("translate_4298"),tip2=string.format(
lang("shen_83"),f-e.resetNum),spendNum=i}g.moduleManager.open(g.panelNameConst.spendGoldPanel,k)end function
resetCopyListAtkNum(a,b,c)local d={}local e=0 local f=99 for h,i in ipairs(b)do if g.mainData_TM.copyData:checkCopyHasOpen(
i)then if g.mainData_TM.copyData:getCopyCanDefeatNum(i)==0 then local j=g.databaseManager_TM.copyReader:getCopyInfoById(
i)local k=g.mainData_TM.copyData:getCopyInfoDto(i)local l=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
j.chapterId)local m=g.mainData_TM.copyData:getCopyMaxNum(i)if k.resetNum<f then local n=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
j.chapterId)e=e+a:getResetAtkNumPrice(n.copyType,k.resetNum+1)table.insert(d,{j.chapterId,i})end end end end if#d==0
then g.alertSuspend:showAlert(lang("translate_1184"))else local function o()g.network:sendMsg(g.netConst_TM.CS_COPY_ONE_KEY_RESET_ATK,
function(b)a:onResetCopyListAtkNum(b,d,e,c)end,{d})end local p={sureCb=o,tip1=string.format(lang("shen_82"),e),spendNum=
e}g.moduleManager.open(g.panelNameConst.spendGoldPanel,p)end end function fightById(a,b,c,d,e)local f=a._lastAttackTime
or 0 if a:getCopyStarNum(b)==0 and a._lastAttackId~=b then local h=g.databaseManager_TM.currentConfigReader:getCopyFightCd()
if g.mainData_TM.userdata.level<=h[1][1]and g.timeManager:getServerTime()-f<h[1][2]then if g._autoTmCopyEnabled then
sendNotification("AUTO_TM_COPY_SKIP_DONE",{retry=true,chapterId=a.curCopyChapterId,copyId=b})return end a:_attackCdAlert()
return end end if(not a:checkFightByIdCondition(b))then if g._autoTmCopyEnabled then sendNotification(
"AUTO_TM_COPY_SKIP_DONE",{success=false,stopped=true,chapterId=a.curCopyChapterId,copyId=b})end return end local i=g.databaseManager_TM.copyReader:getCopyInfoById(
b)local j=false a.curCopyId=b a.curCopyChapterId=i.chapterId a._isCopyFirstFight=a:isFirstFight(a.curCopyId)a._isCopyEndDialog
=(not g._autoTmCopyEnabled)and a._isCopyFirstFight local function k(d)if d=="cd"then g.loadingManager:hideDataLoading(
"copyProxyFightById")g.loadingManager:hideSwitchLoading()if g._autoTmCopyEnabled then sendNotification(
"AUTO_TM_COPY_SKIP_DONE",{retry=true,chapterId=a.curCopyChapterId,copyId=b})return end a:_attackCdAlert()return end if a:getCopyStarNum(
b)==0 then a._lastAttackTime=g.timeManager:getServerTime()a._lastAttackId=a.curCopyId end if c then c()end fightProxy:clearData()
fightProxy:setFightData(d)local f=i._fightInfo local h=i.attackControls if a:isFirstFight(a.curCopyId)then f=i._firstFightInfo
h=i.attackControls_first end a.battleInfo=f local j=false local k=nil local l=nil j=not a:isFirstFight(a.curCopyId)if(
not j)then local m=g.mainData_TM.userdata.level local n=g.mainData_TM.userdata.vip local o=g.databaseManager_TM.currentConfigReader:getCopyDircetJumpVipLimit()
if m>=o[2]then j=true l=o[1]-1 if l and l>0 then k=string.format(lang("translate_1185"),g.util:getChineseByNum(l))else l
=nil end else local p=g.databaseManager_TM.currentConfigReader:getCopyJumpCondition()if m>=p[2]then j=true l=p[1]-1 if l
and l>0 then k=string.format(lang("translate_4299"),g.util:getChineseByNum(l))else l=nil end else local q=g.databaseManager_TM.currentConfigReader:getCopyShowJumpBtnLimit()
if m>=q[2]then j=true l=q[1]-1 k=string.format(lang("translate_4300"),p[2],g.util:getChineseByNum(p[1]))else j=false end
end end end local r={bgPic=f.pic,bgSound=f.music,appearance_type=f.appearance_type,dialog=f.dialog,fightCondition=f.judge,
hideFightEffect=not i.isStartFightMotion,isDialog=f.isDialog,isJump=true,jumpRound=l,jumpConditionStr=k,showHero=f.fightShowHero,
isShowBarrageBtn=false,isTimeMachineAtt=true,isJumpRound=true}fightProxy:setFightBaseData(r)fightProxy:setFightOperateType(
h)a:reduceFailedExecution()if g._autoTmCopyEnabled then local adh=require("core.AutoDungeonHelper")local simOk,simRep,
simZip,isWin=adh.simulateBattleInPlace(fightProxy,d,r,h)g.moduleManager.close(g.panelNameConst_TM.copyInfo)if e then g.loadingManager:hideDataLoading(
"copyProxyFightById")end g.loadingManager:hideSwitchLoading()if simOk and simRep and simZip then if isWin then a._inAutoTmCopySkip
=true a:fightEnd(simZip,function(starNum,expGain,starBits,passRet)a._inAutoTmCopySkip=false a._isFightSuccess=true a._isCopyFirstFight
=false a._isCopyEndDialog=false local rawDrops=copyFightProxy:getAttackDrops()local dropItems=rawDrops and a:groupDrops(
rawDrops)or{}if dropItems and#dropItems>0 and g.rewardListInfoManager_TM then pcall(function()g.rewardListInfoManager_TM:showInfo(
dropItems)end)end sendNotification("AUTO_TM_COPY_SKIP_DONE",{success=true,chapterId=a.curCopyChapterId,copyId=a.curCopyId})
end,true,false)return else a._isFightSuccess=false a:_fightFailedToServer()sendNotification("AUTO_TM_COPY_SKIP_DONE",{
success=false,chapterId=a.curCopyChapterId,copyId=a.curCopyId})return end end end g.battleManager_TM:creatFight(g.fightConst.COPY_NORMAL,{
id=a.curCopyId,isFirstFight=a:isFirstFight(a.curCopyId)})g.moduleManager.close(g.panelNameConst_TM.copyInfo)if e then g.loadingManager:hideDataLoading(
"copyProxyFightById")end end local function l()if not d then g.loadingManager:showSwitchLoading()end if e then g.loadingManager:showDataLoading(
"copyProxyFightById")end copyFightProxy:getAttackDataFromServer(a.curCopyChapterId,a.curCopyId,k)end a:setNeedCheckFightEndPlot(
false)l()end function _getCopyPointBoxRewardCb(a,b,c,d,e)if b=="ok"then local f=g.mainData_TM.copyData:getCopyInfoDto(c.id)
f.boxRewardIsGot=true g.rewardManager_TM:addRewardsByFixTb(c.boxReward,false)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,
c.boxReward)if d then d(e)end end end function essentialData(a)return{g.mainData_TM.userdata,g.mainData_TM.copyData}end
function autoAttack(a,b)local c,d=g.mainData_TM.copyData:getAutoAtkNextCopyId(a.curCopyId)if not c then g.alertSuspend:showAlert(
lang("translate_4481"))g.mainData_TM.copyData._autoAtk=false return end local e=true local f=a:getExecution()local h=g.databaseManager_TM.copyReader:getCopyInfoById(
c)if f<h.executionSpendSuccess then e=false end if d then sendNotification(CopyNote.COPY_TM_COPY_CHAPTER_CHANGE,{
newChapterId=h.chapterId})end if not e then g.alertSuspend:showAlert(lang("translate_4344"))g.mainData_TM.copyData._autoAtk
=false else a:fightById(c,nil,true,true)end end function oneKeyPass(a,b)g.network:sendMsg(g.netConst_TM.CS_COPY_ONEKEYPASS,
function(c)a:onOneKeyPass(c,b)end,{})end function onOneKeyPass(a,b)local c=g.util:parseDropsToTable(b.drop)for d,e in
pairs(b.reward)do table.insert(c,e)end c=g.util:mergeRewards(c)local f=a.curCopyChapterId for h,i in pairs(b.list.copyData)
do f=math.max(f,tonumber(h))end local j={type=1,starNum=0,backCb=function()g.mainData_TM.copyData:setIgnoreTmNode(false)
g.mainData_TM.openSwitchData:openSwitchFunction(b.functionIds)sendNotification(CopyNote.COPY_TM_COPY_ONEKEY_PASS,{
newChapterId=f,beforeChapterId=a.curCopyChapterId})end,exp=b.exp,motionEndCb=function()g.mainData_TM.heroFormationData:addExp2MajorHero(
b.exp)g.mainData_TM.timeMachineTraderShopData:addFundExpNum(b.trader_exp)end,drop=c,strongh_num=b.strongh_num,stamina=b.stamina}
a:_reduceExecution(b.stamina)g.mainData_TM.copyData:setIgnoreTmNode(true)g.mainData_TM.copyData:parseSweepCopyInfo(b.list,
CopyConsts.COPY_TYPE_1,true,f~=a.curCopyChapterId)local k=a:caleDropsCopperNum(b.drop)g.mainData_TM.userdata:addCopper(k)
g.moduleManager.open(g.panelNameConst_TM.copyOneKeyPassPanel,j)end end end,true)_R(
"game/game_TM/modules_TM/copy/copyEnd/CopyEndButton",function(...)module(...,_SU"BaseUI",_PS)Button=_RU"Button"
FormationProxy=_RT"formation.FormationProxy"EnChatProxy=_RM"chat.EnChatProxy"CopyAccountDto=_RS"copy.CopyAccountDto"
FightProxy=require("game.battle.fight.FightProxy"):ins()FightReportCreater=require(
"game.battle.fight.FightReportCreater"):ins()LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"AUTO_ATK_TIME={[1]=1,[6]=2,}
_B(_M,"createInstance",199,"ctor",223)function setData(a,b,c,d)a._dto=c a._isSuccess=d or false local e,f,h if b==1 then
e=string.format("%sbutton/public_button_fasongzhanbao.png",g.resPathConst.PublicSource)if c.battleBtCb then f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)c.battleBtCb()end else f=function()AudioEngine.playEffectByID(
g.soundConst.SOUND_CHAT_SEND_BTN)EnChatProxy:ins():fightReportSend({fightReportId=c.fightReportId,battleBg=c.battle_bg,
myInfo={name=c.myInfo.name},friendInfo={name=c.friendInfo.name}})g.alertSuspend:showAlert(lang("shen_43"))a._button:setTouchEnabled(
false)g.util:shader(a._button,1)end end h=false elseif b==2 then e=string.format(
"%sbutton/public_button_duifangzhengrong.png",g.resPathConst.PublicSource)f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
if c.isInterService then FormationProxy:ins():sendGetOtherPositionInfoByMethod(c.formationMsgMethod,c.formationMsgData)
else FormationProxy:ins():sendGetOtherPositionInfo(c.otherUid)end end h=c.isRobot elseif b==3 then if FightProxy:getIsDialog()
then h=true else h=false end e=string.format("%sbutton/public_button_zhandoushuju.png",g.resPathConst.PublicSource)f=
function()AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)g.moduleManager.open(g.panelNameConst_TM.statisticsPanel,{
statisticalInfo=FightProxy:getStatisticalDataInfo(),userInfo=FightProxy:getUserInfo()})end elseif b==4 then e=string.format(
"%sbutton/public_button_chongbo.png",g.resPathConst.PublicSource)f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
a:_replayHandler()end h=c.isRobot elseif b==5 then e=string.format("%sbutton/public_button_chongbo.png",g.resPathConst.PublicSource)
f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)local b=GameUtil:zipData(FightProxy:getLoseData())
local c={}c["fightReport"]=b c["battle_bg"]=FightProxy._fightBaseData.bgPic c["dto"]=a._dto c["isSuccess"]=false g.moduleManager.backScene()
g.battleManager_TM:creatFight(g.fightConst.COPY_LOSE_REPORT,c)end h=c.isRobot elseif b==6 then e=string.format(
"%sicon/public_icon_zhanhun_strengh.png",g.resPathConst.PublicSource)f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
local b=a:changeCurAtkState()a:changeBtnState(b)end h=c.isRobot end a._button=Button:new{title="",onClick=function()f()
end,bgs={e}}a:setSize(a._button:getContentSize())a:addChild(a._button)if h==true then a._button:setTouchEnabled(false)g.util:shader(
a._button,1)end a:updateAutoAtk(b)end _BT(_M,"_replayHandler",6370)_B(_M,"setSelected",2482)function updateAutoAtk(a,b)
if b~=6 then return end a._button:setScale(0.4)if not a.chooseImage then a.chooseImage=ImageView:create()a.chooseImage:loadTexture(
g.resPathConst.PublicSource.."icon/public_icon_gou.png")local c=a._button:getSize()local d=ccp(0,0)a.chooseImage:setPosition(
d)a._button:addChild(a.chooseImage)end if not a.labelNext then a.labelNext=Label:create()a.labelNext:setFontSize(50)a.labelNext:setText(
lang("translate_4345"))a.labelNext:setColor(ccc3(252,230,74))a._button:addChild(a.labelNext)local e=a._button:getSize()
local f=ccp(e.width*.5-220,0)a.labelNext:setPosition(f)end if not a.labelCountDown then a.labelCountDown=Label:create()a.labelCountDown:setFontSize(
45)a.labelCountDown:setText(lang("translate_4346"))a.labelCountDown:setColor(ccc3(255,255,255))a._button:addChild(a.labelCountDown)
local h=a._button:getSize()local i=ccp(h.width*.5-160,-90)a.labelCountDown:setPosition(i)end local j=a:getCurAtkState()a:updateCountDown(
j)a.chooseImage:setVisible(j)end function changeBtnState(a,b)a.chooseImage:setVisible(b)a:updateCountDown(b)end function
setAutoAtkCall(a,b,c)if c and type(c)=="function"then a._callInstance=b a._autoAtk=c end end function doAutoAtk(a)if a._autoAtk
and type(a._autoAtk)=="function"then a._autoAtk(a._callInstance)end end function getCurAtkState(a)local b=false if a._dto.type
==CopyAccountDto.TYPE_TOWER then b=g.mainData_TM.dotaData:getCurAtkState()elseif a._dto.type==CopyAccountDto.TYPE_COPY
then b=g.mainData_TM.copyData:getCurAtkState()end return b end function changeCurAtkState(a)local b=false if a._dto.type
==CopyAccountDto.TYPE_TOWER then b=g.mainData_TM.dotaData:changeAutoAtk()elseif a._dto.type==CopyAccountDto.TYPE_COPY
then b=g.mainData_TM.copyData:changeAutoAtk()end return b end function updateCountDown(a,b)if a.labelCountDown and b
then a.labelCountDown:setVisible(true)a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.labelCountDown,
a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a:getLessTime())else a.labelCountDown:setVisible(
false)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end end end function getLessTime(a)
return g.databaseManager_TM.currentConfigReader:getConfig()["auto_time"][AUTO_ATK_TIME[a._dto.type]]end function
_lessTimerChangeFunc(a,b)return string.format(lang("translate_4347"),b)end function _lessTimerComplete(a)if a._timeLblAdapter
then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end if a.doAutoAtk then a:doAutoAtk()end end _B(_M,"dispose",2950)
end)_R("game/game_TM/modules_TM/copy/copyEnd/CopyFailPanel",function(...)module(...,_SM"copy.copyEnd.CopyFailPanel",_PS)
_M=getfenv(1)CopyFailCell=_RT"copy.copyEnd.CopyFailCell"ArenaFailSprite=_RT"copy.copyEnd.fail.ArenaFailSprite"
UnifyWorldFailSprite=_RT"copy.copyEnd.fail.UnifyWorldFailSprite"FirstRideFailSprite=_RT
"copy.copyEnd.fail.FirstRideFailSprite"TmArenaFailSprite=_RT"copy.copyEnd.fail.TmArenaFailSprite"ArenaCsFailSprite=_RT
"copy.copyEnd.fail.ArenaCsFailSprite"RobTreasureFailSprite=_RT"copy.copyEnd.fail.RobTreasureFailSprite"FriendFailSprite=
_RT"copy.copyEnd.fail.FriendFailSprite"TmFriendFailSprite=_RT"copy.copyEnd.fail.FriendFailSprite"FightReportFailSprite=
_RT"copy.copyEnd.fail.FightReportFailSprite"LegionManFailSprite=_RT"copy.copyEnd.fail.LegionManFailSprite"
CrossBattleFailSprite=_RT"copy.copyEnd.fail.CrossBattleFailSprite"DropItemCell=_RT"copy.common.DropItemCell_CopyEnd"
WorldTeamSuccessPanel=_RT"copy.copyEnd.success.WorldTeamSuccessPanel"NationalWarSuccessPanel=_RT
"copy.copyEnd.success.NationalWarSuccessPanel"TeamBattleCSSuccessSprite=_RT
"copy.copyEnd.success.TeamBattleCSSuccessSprite"TopKingFailSprite=_RT"copy.copyEnd.fail.TopKingFailSprite"
DiscoverEliteFailSprite=_RT"copy.copyEnd.fail.DiscoverEliteFailSprite"TwinsBattleFailSprite=_RT
"copy.copyEnd.fail.TwinsBattleFailSprite"ActSixYearFailSprite=_RT"copy.copyEnd.fail.ActSixYearFailSprite"
CSFreightRobFailSprite=_RT"copy.copyEnd.fail.CSFreightRobFailSprite"CopyEndButton=_RT"copy.copyEnd.CopyEndButton"proxy=
_RT("copy.copyEnd.CopyFailProxy"):ins()function getName(a)return(g.panelNameConst_TM and g.panelNameConst_TM.copyFailPanel)
or g.panelNameConst.copyFailPanel end function _heroIconMotion(a)if a._dto and a._dto.htid==nil then local md=g.mainData_TM
or g.mainData a._dto.htid=md and md.userdata and md.userdata.utid end return super._heroIconMotion(a)end function
_linkListMotion(a)local dbMgr=g.databaseManager_TM or g.databaseManager local ids=(dbMgr and dbMgr.copyDefeatLinkReader
and dbMgr.copyDefeatLinkReader:getAllIds())or{}a._listViewAdapter:resetData((a._dto and a._dto.isHideLinkListMotion)and{}
or ids)local temp=a._panel:getUIByName("ListView_link")if#ids<5 then temp:setTouchEnabled(false)end temp:setVisible(true)
temp:setOpacity(255)a:_nextSpriteMotion()end function _showClickBlankMotion(a)a:setOutSideClose(true,true)if a._dto.motionEndCb
then a._dto.motionEndCb()end end function _backHandler(a)if a._dto.backCb then a:_doCb(a._dto.backCb,a._dto.backCbInstance)
return else local curSc=(g and g.moduleManager and type(g.moduleManager.getCurrentSceneName)=="function")and g.moduleManager:getCurrentSceneName()
or nil if curSc and((g.sceneNameConst and curSc==g.sceneNameConst.mainScene_TM)or(g.sceneNameConst_TM and curSc==g.sceneNameConst_TM.mainScene))
then g.moduleManager.close(a:getName())else g.moduleManager.backScene()end end end function _createFailSprite(a,b)local
c={}c[CopyAccountDto.TYPE_ARENA]=ArenaFailSprite c[CopyAccountDto.TYPE_UNIFY_WORLD]=UnifyWorldFailSprite c[
CopyAccountDto.TYPE_FIRST_RIDE_COPY]=FirstRideFailSprite c[CopyAccountDto.TYPE_TM_ARENA_COPY]=TmArenaFailSprite c[
CopyAccountDto.TYPE_ARENACS]=ArenaCsFailSprite c[CopyAccountDto.TYPE_LEGION_MAN]=LegionManFailSprite c[CopyAccountDto.TYPE_WORLD_CROSS_BATTLE]
=CrossBattleFailSprite c[CopyAccountDto.TYPE_FRIEND]=FriendFailSprite c[CopyAccountDto.TYPE_TM_FRIEND]=
TmFriendFailSprite c[CopyAccountDto.TYPE_FIGHT_REPORT]=FightReportFailSprite c[CopyAccountDto.TYPE_WORLD_TEAM]=
WorldTeamSuccessPanel c[CopyAccountDto.TYPE_NATIOINAL_WAR]=NationalWarSuccessPanel c[CopyAccountDto.TYPE_CLASSICS_WAR]=
WorldTeamSuccessPanel c[CopyAccountDto.TYPE_TEAM_BATTLE_CS]=TeamBattleCSSuccessSprite c[CopyAccountDto.TYPE_TOP_KING]=
TopKingFailSprite c[CopyAccountDto.TYPE_DISCOVER_ELITE]=DiscoverEliteFailSprite c[CopyAccountDto.TYPE_TWINS_BATTLE]=
TwinsBattleFailSprite c[CopyAccountDto.TYPE_SIXYEARBOSS_COPY_PVE]=ActSixYearFailSprite c[CopyAccountDto.TYPE_LEGION_CROSS_FREIGHT_ROB]
=CSFreightRobFailSprite local d=c[b]if not d then return nil end return d:new()end function dispose(a)g.assetManager:removeSpriteFrameByName(
"UI_cuplicate")g.assetManager:removeRes(COPY_FAIL_1)g.assetManager:removeRes(COPY_FAIL_2)g.assetManager:removeRes(
COPY_FAIL_3)g.assetManager:removeRes(COPY_SUCCESS_WIN_ITEM)super.super.dispose(a)end end)_R(
"game/game_TM/modules_TM/copy/copyEnd/CopySuccessPanel",function(...)module(...,_SM"copy.copyEnd.CopySuccessPanel",_PS)
_M=getfenv(1)DropItemCell=_RT"copy.common.DropItemCell_CopyEnd"HeroHeadCell=_RT"copy.common.HeroHeadCell"CopyConsts=_RT
"copy.CopyConsts"NormalFightSuccessSprite=_RT"copy.copyEnd.success.NormalFightSuccessSprite"ArenaSuccessSprite=_RT
"copy.copyEnd.success.ArenaSuccessSprite"ArenaCsSuccessSprite=_RT"copy.copyEnd.success.ArenaCsSuccessSprite"
MineSuccessSprite=_RT"copy.copyEnd.success.MineSuccessSprite"MineCsSuccessSprite=_RT
"copy.copyEnd.success.MineCsSuccessSprite"RobTreasureSuccessSprite=_RT"copy.copyEnd.success.RobTreasureSuccessSprite"
DailyCopySuccessSprite=_RT"copy.copyEnd.success.DailyCopySuccessSprite"TowerSuccessPanel=_RT
"copy.copyEnd.success.TowerSuccessPanel"WorldBossSuccessSprite=_RT"copy.copyEnd.success.WorldBossSuccessSprite"
RebelSuccessSprite=_RT"copy.copyEnd.success.RebelSuccessSprite"GuildFightSuccessSprite=_RT
"copy.copyEnd.success.GuildFightSuccessSprite"FriendSuccessSprite=_RT"copy.copyEnd.success.FriendSuccessSprite"
TmFriendSuccessSprite=_RT"copy.copyEnd.success.FriendSuccessSprite"TowerEliteSuccessSprite=_RT
"copy.copyEnd.success.TowerEliteSuccessSprite"FightReportSuccessSprite=_RT
"copy.copyEnd.success.FightReportSuccessSprite"FirstRideSuccessSprite=_RT"copy.copyEnd.success.FirstRideSuccessSprite"
TmArenaSuccessSprite=_RT"copy.copyEnd.success.TmArenaSuccessSprite"LegionManSuccessSprite=_RT
"copy.copyEnd.success.LegionManSuccessSprite"PassCitySuccessPanel=_RT"copy.copyEnd.success.PassCitySuccessPanel"
WorldTeamSuccessPanel=_RT"copy.copyEnd.success.WorldTeamSuccessPanel"NationalWarSuccessPanel=_RT
"copy.copyEnd.success.NationalWarSuccessPanel"TeamBattleCSSuccessSprite=_RT
"copy.copyEnd.success.TeamBattleCSSuccessSprite"CrossBattleSuccessSprite=_RT
"copy.copyEnd.success.CrossBattleSuccessSprite"AwakeCopySuccessSprite=_RT"copy.copyEnd.success.AwakeCopySuccessSprite"
TopKingSuccessSprite=_RT"copy.copyEnd.success.TopKingSuccessSprite"GodAnimalTowerSuccessSprite=_RT
"copy.copyEnd.success.GodAnimalTowerSuccessSprite"KingRoadFightSuccessSprite=_RT
"copy.copyEnd.success.KingRoadFightSuccessSprite"RobGrainSuccessSprite=_RT"copy.copyEnd.success.RobGrainSuccessSprite"
LegionCrossBattleReportSuccessSprite=_RT"copy.copyEnd.success.LegionCrossBattleReportSuccessSprite"BrochureSuccessSprite
=_RT"copy.copyEnd.success.BrochureSuccessSprite"HuntDeerSuccessSprite=_RT"copy.copyEnd.success.HuntDeerSuccessSprite"
SoulGeneralSuccessSprite=_RT"copy.copyEnd.success.SoulGeneralSuccessSprite"BabelTowerSuccessSprite=_RT
"copy.copyEnd.success.BabelTowerSuccessSprite"BabelTowerSuccessPVE=_RT"copy.copyEnd.success.BabelTowerSuccessPVE"
DiscoverEliteSuccessSprite=_RT"copy.copyEnd.success.DiscoverEliteSuccessSprite"TwinsBattleSuccessSprite=_RT
"copy.copyEnd.success.TwinsBattleSuccessSprite"ChickenCitySuccessSprite=_RT
"copy.copyEnd.success.ChickenCitySuccessSprite"RoyalCitySuccessSprite=_RT"copy.copyEnd.success.RoyalCitySuccessSprite"
DevilCopyPVESuccessSprite=_RT"copy.copyEnd.success.DevilCopyPVESuccessSprite"DevilCopyPVPSuccessSprite=_RT
"copy.copyEnd.success.DevilCopyPVPSuccessSprite"SoaringCopyPVESuccessSprite=_RT
"copy.copyEnd.success.SoaringCopyPVESuccessSprite"SoaringCopyPVPSuccessSprite=_RT
"copy.copyEnd.success.SoaringCopyPVPSuccessSprite"SixYearBossPVESuccessSprite=_RT
"copy.copyEnd.success.SixYearBossCopyPVESuccessSprite"CSFreightRobPersonalSuccessSprite=_RT
"copy.copyEnd.success.CSFreightRobPersonalSuccessSprite"UnifyWorldSuccessSprite=_RT
"copy.copyEnd.success.UnifyWorldSuccessSprite"ClanBattleBossSuccessSprite=_RT
"copy.copyEnd.success.ClanBattleBossSuccessSprite"CopyEndButton=_RT"copy.copyEnd.CopyEndButton"function
_initEndNextButton(a)if a:isShowEndNextButton()then a._statisticalCell=CopyEndButton:new()a:addWidget(a._statisticalCell)
a._statisticalCell:setTouchEnabled(true)a._statisticalCell:setPosition(ccp(1000,100))a._statisticalCell:setAutoAtkCall(a,
a.autoAtkCall)a._statisticalCell:setData(6,a._dto)end end function isShowEndNextButton(a)if a._dto.isHideShowData==true
then return false end if a._dto.type==CopyAccountDto.TYPE_TOWER then return true elseif a._dto.type==CopyAccountDto.TYPE_COPY
then return true else return false end end function autoAtkCall(a)local b=nil if a._dto.type==CopyAccountDto.TYPE_TOWER
then b=require("game.game_TM.modules_TM.dota.DotaProxy"):ins()elseif a._dto.type==CopyAccountDto.TYPE_COPY then b=
require("game.game_TM.modules_TM.copy.CopyProxy"):ins()end g.moduleManager.backScene()b:autoAttack()end function
_resetAutoAtk(a)if a._dto.type==CopyAccountDto.TYPE_TOWER then g.mainData_TM.dotaData:resetAutoAtk()elseif a._dto.type==
CopyAccountDto.TYPE_COPY then g.mainData_TM.copyData:resetAutoAtk()end end function _startSpriteMotion(a)local b=g.mainData_TM.copyData:getCurAtkState()
if b then if a._dto.motionEndCb then a._dto.motionEndCb()end end a._successSprite=a:_createSuccessSprite(a._dto.type)a._successSpritePanel:addChild(
a._successSprite)a._successSprite:setMotionEndCb(a._dropsMotion,a)a._successSprite:setData(a._dto)end function
_showClickBlankMotion(a)a:setOutSideClose(true,true)local b=g.mainData_TM.copyData:getCurAtkState()if not b then if a._dto.motionEndCb
then a._dto.motionEndCb()end end end function _backHandler(a)Logger.showTrace("关闭")g.guideManager:nextStep(a._guideDto)a:_resetAutoAtk()
if a._dto.backCb then a:_doCb(a._dto.backCb,a._dto.backCbInstance)return else g.moduleManager.backScene()end end end)_R(
"game/game_TM/modules_TM/copy/copyEnd/fail/CSFreightRobFailSprite",function(...)module(...,_SM
"copy.copyEnd.fail.CSFreightRobFailSprite",_PS)_M=getfenv(1)CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"
CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell4"CopyEndButton=_RT"copy.copyEnd.CopyEndButton"LegionCrossFreightProxy=
_RT("legionCrossFreight.LegionCrossFreightProxy"):ins()TeamRobReportProxy=_RT(
"legionCrossFreight.rob.TeamRobReportProxy"):ins()function setData(a,b)a._dto=b if a._dto.needReplay then a:_replayTitleCellMotion()
a:_replayButtonMotion()end a:_allMotionEnd()end end)_R("game/game_TM/modules_TM/copy/copyEnd/statistics/StatisticsCell2",
function(...)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"ProgressBarWithUI=
_RU"progressBar.ProgressBarWithUI"module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",199,"ctor",6965,"setData",8134,
"addHeroIcon",7435,"dispose",2074)_BT(_M,"getDressPic",5164)end)_R(
"game/game_TM/modules_TM/copy/copyEnd/statistics/StatisticsPanel",function(...)StatisticsCell1=_RT
"copy.copyEnd.statistics.StatisticsCell1"StatisticsCell2=_RT"copy.copyEnd.statistics.StatisticsCell2"module(...,_SU
"BasePanel",_PS)_B(_M,"ctor",6898,"getDataByType",7039,"sortData",4127)function getDressPic(a,b,c,d,e,f)if not g.heroConst.isHero(
b)then return end local h=g.databaseManager.heroReader:getRowById(b)if h["isProtagonist"]==1 then if#a._userInfo>0 and a._userInfo[
f]and a._userInfo[f]["dress_id"]and a._userInfo[f]["dress_id"]~=0 then c=a._userInfo[f]["dress_id"]else if f==1 then c=g.mainData_TM.userdata.dress_id
else return end end local i=g.databaseManager.fashionReader:getRowById(c)return i["head_pic"][h.sex]else if(c and c>0)
then local j=g.databaseManager.heroDressReader:getRowById(c)return j["head_pic"]end if(d and e)then local k=(d>=g.mainData_TM.userdata.currentConfig[
"awake_change_level"])if(k)then return h["awake_head_pic"]end end end end _B(_M,"getDamage",6823,"initData",7261,
"clearCells",3702,"dispose",1765)_BT(_M,"getName",474)end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/CSFreightRobPersonalSuccessSprite",function(...)module(...,_SM
"copy.copyEnd.success.CSFreightRobPersonalSuccessSprite",_PS)_M=getfenv(1)CopyAccountTitleCell=_RT
"copy.copyEnd.CopyAccountTitleCell"CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell4"CopyEndButton=_RT
"copy.copyEnd.CopyEndButton"LegionCrossFreightProxy=_RT("legionCrossFreight.LegionCrossFreightProxy"):ins()
TeamRobReportProxy=_RT("legionCrossFreight.rob.TeamRobReportProxy"):ins()FriendCommonCell=_RT
"copy.copyEnd.FriendCommonCell"function _replayTitleCellMotion(a)a._rewardTitleCell=CopyAccountTitleCell:new()a:addChild(
a._rewardTitleCell)a._rewardTitleCell:setData(6)local b=a._rewardTitleCell local c=400 local d=222-100 b:setPositionX(c-
80)b:setPositionY(d)b:setVisible(true)b:setOpacity(0)local e=CCArray:create()local f=CCMoveTo:create(8/60,ccp(c+20,d))
local g=CCFadeIn:create(8/60)e:addObject(CCSpawn:createWithTwoActions(g,f))e:addObject(CCMoveTo:create(2/60,ccp(c,d)))b:runAction(
CCSequence:create(e))end function _replayButtonMotion(a)a._replayDataCell=CopyEndButton:new()a._replayDataCell:setData(4,
a._dto,true)a:addChild(a._replayDataCell)a._replayDataCell._replayHandler=function()a:replayHandler()end local b=a._replayDataCell
local c=480 local d=167-100 b:setPositionX(c-80)b:setPositionY(d)b:setVisible(true)b:setOpacity(0)local e=CCArray:create()
e:addObject(CCDelayTime:create(5/60))local f=CCMoveTo:create(8/60,ccp(c+20,d))local g=CCFadeIn:create(8/60)e:addObject(
CCSpawn:createWithTwoActions(g,f))e:addObject(CCMoveTo:create(2/60,ccp(c,d)))b:runAction(CCSequence:create(e))end end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/ClanBattleBossSuccessSprite",function(...)module(...,_SM
"copy.copyEnd.success.ClanBattleBossSuccessSprite",_PS)_M=getfenv(1)CopyAccountTitleCell=_RT
"copy.copyEnd.CopyAccountTitleCell"CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell4"CopyEndButton=_RT
"copy.copyEnd.CopyEndButton"function setData(a,b)a._dto=b a:_challengeResultTitleMotion()a:_challengeResultLabelMotion()
a:_allMotionEnd()end end)_R("game/game_TM/modules_TM/copy/copyEnd/success/CrossBattleSuccessSprite",function(...)module(
...,_SM"copy.copyEnd.success.CrossBattleSuccessSprite",_PS)CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell"
CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"CopyAccountExpProgressCell=_RT
"copy.copyEnd.CopyAccountExpProgressCell"function _rewardMotion(a)a._rewardPanel=Layout:create()a:addChild(a._rewardPanel)
for b,c in ipairs(a._dto.resource)do local d=CopyAccountCell:new()d:setData(c[1],c[3])d:setPositionX((b-1)*150)a._rewardPanel:addChild(
d)end local e=a._rewardPanel local f=400 local g=150 if not(a._dto.drop and#a._dto.drop>0)then g=g-80 end e:setPositionX(
f-80)e:setPositionY(g)e:setVisible(true)e:setOpacity(0)local h=CCArray:create()h:addObject(CCDelayTime:create(5/60))
local i=CCMoveTo:create(8/60,ccp(f+20,g))local j=CCFadeIn:create(8/60)h:addObject(CCSpawn:createWithTwoActions(j,i))h:addObject(
CCMoveTo:create(2/60,ccp(f,g)))e:runAction(CCSequence:create(h))end end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/DailyCopySuccessSprite",function(...)module(...,_SM
"copy.copyEnd.success.DailyCopySuccessSprite",_PS)_M=getfenv(1)CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell"
CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"function _itemMotion(a,b)if a._dto.drop and#a._dto.drop>0
then a._itemCell=CopyAccountTitleCell:new()a:addChild(a._itemCell)a._itemCell:setData(1)local c=a._itemCell local d=400
local e=270 if b then e=e+100 end c:setPositionX(d-80)c:setPositionY(e)c:setVisible(true)c:setOpacity(0)local f=CCArray:create()
local g=CCMoveTo:create(8/60,ccp(d+20,e))local h=CCFadeIn:create(8/60)f:addObject(CCSpawn:createWithTwoActions(h,g))
local i=CCCallFunc:create(function()a:_allMotionEnd()end)f:addObject(i)f:addObject(CCMoveTo:create(2/60,ccp(d,e)))c:runAction(
CCSequence:create(f))else a:_allMotionEnd()end end end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/GodAnimalTowerSuccessSprite",function(...)module(...,_SM
"copy.copyEnd.success.GodAnimalTowerSuccessSprite",_PS)_M=getfenv(1)_skipRewardBackLabel=true end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/NationalWarSuccessPanel",function(...)module(...,_SM
"copy.copyEnd.success.NationalWarSuccessPanel",_PS)_M=getfenv(1)CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell"
CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"WorldTeamRewardCell=_RT"copy.copyEnd.WorldTeamRewardCell"
NationalWarBattleRankCell=_RT"copy.copyEnd.NationalWarBattleRankCell"_B(_M,"_rewardTitleCellMotion",2707)end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/SoaringCopyPVESuccessSprite",function(...)module(...,_SM
"copy.copyEnd.success.SoaringCopyPVESuccessSprite",_PS)function _rewardMotion(a)a._rewardPanel=Layout:create()a:addChild(
a._rewardPanel)a._soaringCell=CopyAccountCell:new()a._soaringCell:setData(g.priceTypeConst.SOARING_COIN,a._dto.soaring_coin)
a._rewardPanel:addChild(a._soaringCell)if a._dto.drop_item then a._itemCell=CopyAccountCell3:new()local b=nil if a._dto.drop_item
then local c=g.itemFactory_TM:getItemTypeByTid(a._dto.drop_item[2])local d=g.itemFactory_TM:getReadMap()[c]local e=d:getRowById(
a._dto.drop_item[2])b=g.resPathConst.Icon..e.small_pic..".png"end a._itemCell:setData(a._dto.drop_item[1],a._dto.drop_item[
3],b)a._itemCell:setPositionX(150)a._itemCell:setPositionY(-10)a._rewardPanel:addChild(a._itemCell)end local f=a._rewardPanel
local h=400 local i=322 f:setPositionX(h-80)f:setPositionY(i)f:setVisible(true)f:setOpacity(0)local j=CCArray:create()j:addObject(
CCDelayTime:create(5/60))local k=CCMoveTo:create(8/60,ccp(h+20,i))local l=CCFadeIn:create(8/60)j:addObject(CCSpawn:createWithTwoActions(
l,k))j:addObject(CCMoveTo:create(2/60,ccp(h,i)))local m=CCCallFunc:create(function()a:_itemMotion()end)j:addObject(m)f:runAction(
CCSequence:create(j))end end)_R("game/game_TM/modules_TM/copy/copyEnd/success/SoaringCopyPVPSuccessSprite",function(...)
module(...,_SM"copy.copyEnd.success.SoaringCopyPVPSuccessSprite",_PS)function _rewardMotion(a)a._rewardPanel=Layout:create()
a:addChild(a._rewardPanel)a._soaringCell=CopyAccountCell:new()a._soaringCell:setData(g.priceTypeConst.SOARING_COIN,a._dto.soaring_coin)
a._rewardPanel:addChild(a._soaringCell)if a._dto.drop_item then a._itemCell=CopyAccountCell3:new()local b=nil if a._dto.drop_item
then local c=g.itemFactory_TM:getItemTypeByTid(a._dto.drop_item[2])local d=g.itemFactory_TM:getReadMap()[c]local e=d:getRowById(
a._dto.drop_item[2])b=g.resPathConst.Icon..e.small_pic..".png"end a._itemCell:setData(a._dto.drop_item[1],a._dto.drop_item[
3],b)a._itemCell:setPositionX(150)a._itemCell:setPositionY(-10)a._rewardPanel:addChild(a._itemCell)end local f=a._rewardPanel
local h=400 local i=177 if a._dto.drop and#a._dto.drop>0 then i=i+50 end f:setPositionX(h-80)f:setPositionY(i)f:setVisible(
true)f:setOpacity(0)local j=CCArray:create()j:addObject(CCDelayTime:create(5/60))local k=CCMoveTo:create(8/60,ccp(h+20,i))
local l=CCFadeIn:create(8/60)j:addObject(CCSpawn:createWithTwoActions(l,k))j:addObject(CCMoveTo:create(2/60,ccp(h,i)))f:runAction(
CCSequence:create(j))end end)_R("game/game_TM/modules_TM/copy/copyEnd/success/TowerEliteSuccessSprite",function(...)
module(...,_SM"copy.copyEnd.success.TowerEliteSuccessSprite",_PS)_M=getfenv(1)CopyAccountCell=_RT
"copy.copyEnd.CopyAccountCell"CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"function _itemMotion(a,b)if a._dto.drop
and#a._dto.drop>0 then a._itemCell=CopyAccountTitleCell:new()a:addChild(a._itemCell)a._itemCell:setData(1)local c=a._itemCell
local d=400 local e=170+60 if b then e=e+100 end c:setPositionX(d-80)c:setPositionY(e)c:setVisible(true)c:setOpacity(0)
local f=CCArray:create()local g=CCMoveTo:create(8/60,ccp(d+20,e))local h=CCFadeIn:create(8/60)f:addObject(CCSpawn:createWithTwoActions(
h,g))local i=CCCallFunc:create(function()a:_allMotionEnd()end)f:addObject(i)f:addObject(CCMoveTo:create(2/60,ccp(d,e)))c:runAction(
CCSequence:create(f))else a:_allMotionEnd()end end end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/TowerSuccessPanel",function(...)module(...,_SM
"copy.copyEnd.success.TowerSuccessPanel",_PS)_M=getfenv(1)CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell"
CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"CopyAccountExpProgressCell=_RT
"copy.copyEnd.CopyAccountExpProgressCell"_skipRewardLabel=true end)_R(
"game/game_TM/modules_TM/copy/copyEnd/success/WorldTeamSuccessPanel",function(...)module(...,_SM
"copy.copyEnd.success.WorldTeamSuccessPanel",_PS)_B(_M,"_rewardTitleCellMotion",2707)end)_R(
"game/game_TM/modules_TM/copy/copyInfo/BaseCopyInfoSprite",function(...)module(...,_SM"copy.copyInfo.BaseCopyInfoSprite",
_PS)_M=getfenv(1)DropItemCell=_RT"copy.common.DropItemCell_noName"proxy=_RT("copy.CopyProxy"):ins()function ctor(a)a.layout
=g.baseJsonUI:new(a:getJsonUIName())a:addChild(a.layout)local b=nil b=a.layout:getUIByName("Label_spendExecution")b:setText(
lang("shen_45"))b=a.layout:getUIByName("Label_gainPrice")b:setText(lang("shen_46"))a._lessNumTitleLbl=a.layout:getUIByName(
"Label_lessNumTitle")a._executionLbl=a.layout:getUIByName("Label_executionNum")a._copperLbl=a.layout:getUIByName(
"Label_gainPriceNum")a._expLbl=a.layout:getUIByName("Label_gainExpNum")a._lessNumLbl=a.layout:getUIByName(
"Label_lessNum")a._sweep1Btn=a.layout:getUIByName("Button_sweep1")a._sweep10Btn=a.layout:getUIByName("Button_sweep")a._sweep10Btn:enableTitleStroke(
ccc3(0x81,0x3a,0),2,true)if a._sweep10Btn and a._sweep10Btn.clone then local sb=a._sweep10Btn:clone()local sx,sy=a._sweep10Btn:getPosition()sb:setName("Button_sweep100")sb:setPosition(ccp(sx,sy+64))sb:setTitleText(string.format(lang("shen_49"),10000))sb:enableTitleStroke(ccc3(0x81,0x3a,0),2,true)sb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._sweep100Cb then a._sweep100Cb()end end)a._sweep10Btn:getParent():addChild(sb,10)a._sweep100Btn=sb end a._buyNumBtn=a.layout:getUIByName("Button_buyNum")a._buyNumBtn:setTitleText(lang("reset"))a._buyNumBtn:enableTitleStroke(
ccc3(0x81,0x3a,0),2,true)a._dropListView=ListViewWithBaseCellAdapter:new()a._dropListView:regUI(a.layout:getUIByName(
"ListView_drop"),DropItemCell,90,5)g.mainData_TM.userdata:bindSetter("execution",a.refreshUI,a)a.layout:addEvent(a:createTabEvent())
a.layout:addTouchBeginSoundMap(a:_createTabSound())end function refreshUI(a)if a._copperLbl then a._copperLbl:setText((a._copyDto[
"copper_1_base"])*(1))end if a._expLbl then a._expLbl:setText(a._copyDto["exp_1_hero"])end local b=g.mainData_TM.userdata:getExecution()
if a._executionLbl then a._executionLbl:setText(a._copyDto.executionSpendSuccess)end a:_refreshAddTimes()end function
_resetBuyNumLbl(a)local b=g.databaseManager_TM.copyReader:getCopyInfoById(a._copyId)local c=g.mainData_TM.copyData:getCopyInfoDto(
a._copyId)local d=99-c.resetNum a._lessNumLbl:setText(string.format("%d/%d",d,99))end end)_R(
"game/game_TM/modules_TM/copy/copyInfo/CopyInfo",function(...)module(...,_SU"BasePanel",_PS)CopyConsts=_RT
"copy.CopyConsts"CopyProxy=_RT"copy.CopyProxy"copyFightProxy=_RT("copy.CopyFightProxy"):ins()ResourcesFreeCombineUI=_RT
"uiModule.ResourcesFreeCombineUI"copyInfoDataController=_RT("copy.copyPanel.CopyInfoDataController"):ins()fightProxy=
require("game.battle.fight.FightProxy"):ins()CopyBgSprite=_RT"copy.copyPanel.CopyBgSprite"CopyDialog=_RT
"copy.common.CopyDialog"EliteCopyInfoSprite=_RT"copy.copyInfo.EliteCopyInfoSprite"NormalCopyInfoSprite=_RT
"copy.copyInfo.NormalCopyInfoSprite"function ctor(a,b,c)super.ctor(a,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a._proxy=CopyProxy:ins()a._copyId=c["copyId"]a._proxy.curCopyId=a._copyId a._copyDto
=g.databaseManager_TM.copyReader:getCopyInfoById(a._copyId)if a._copyDto.enterEffectId then a._soundId=AudioEngine.playEffectByID(
a._copyDto.enterEffectId)end a:_initLayout()a:setBlackBg()regNotification(CopyConsts.COPY_SWEEP_CHANGE,a._refreshUI,a)g.mainData_TM.userdata:bindSetter(
"execution",a._refreshUI,a)a._bgPanel=a._panel:getUIByName("Panel_bg")a:_initBgSprite()local d=a._panel:getUIByName(
"Image_bg")g.motionManager:popupItem(d,function()a:_motionEnd();a:_fillDialog()end,.1,.1)end function _motionEnd(a)a:setOutSideClose(
true)end _B(_M,"_initBgSprite",4972)function _initLayout(a)a._panel=g.baseJsonUI:new("UI_cuplicate_InfoPanel")a:addWidget(
a._panel)a._panel:addEvent(a:createTabEvent())a._titleLbl=a._panel:getUIByName("Label_title")a._headImg=a._panel:getUIByName(
"Image_head")a._lightImg=a._panel:getUIByName("Image_judianLight")a._infoSpPanel=a._panel:getUIByName("Panel_fuben")a:_createInfoSprite()
a._infoSp:resetData(a._copyDto)a:_refreshUI()a:_initPriceDataInfo()a:_initHead()a:_initDialog()a:panelReady()end _BT(_M,
"_createInfoSprite",7299)function _initHead(a)if a._copyDto.infoHeroHalfPic then a._lightImg:setVisible(true)a._headImg:setVisible(
true)local b=a._headImg:getContentSize()local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._copyDto.infoHeroHalfPic)
a._headImg:setTextureRect(CCRect(0,0,b.width,b.height))a._headImg:loadTexture(c.url)local d=a._headImg:getContentSize()
if c.anchorOffset then a._headImg:setAnchorPoint(ccp(c.anchorOffset[1]/d.width,c.anchorOffset[2]/d.height))else a._headImg:setAnchorPoint(
ccp(0.5,0))end a._headHeight=(d.height-c.y)*c.scaleY a._headImg:setTextureRect(CCRect(c.x,0,d.width-c.x,d.height-c.y))a._headImg:setScaleX(
c.scaleX)a._headImg:setScaleY(c.scaleY)else a._headHeight=100 a._lightImg:setVisible(false)a._headImg:setVisible(false)
end end _B(_M,"_initDialog",6516,"_fillDialog",3473,"_clearCopyDialog",3187,"_initPriceDataInfo",4326)function
_refreshUI(a)if a._titleLbl then a._titleLbl:setText(a._copyDto.name)end a:_refreshStar()if a._infoSp then a._infoSp:refreshUI()
end end _B(_M,"fixedTimeRefreshView",969)function _refreshStar(a)if not a._panel then return end a._star1=a._panel:getUIByName(
"Image_star1")a._star2=a._panel:getUIByName("Image_star2")a._star3=a._panel:getUIByName("Image_star3")a._star1:setVisible(
false)a._star2:setVisible(false)a._star3:setVisible(false)local b=a._proxy:getCopyStarNum(a._copyId)local c=1 while c<=b
do local d=a["_star"..c]d:setVisible(true)c=c+1 end end _B(_M,"_resetAtkNum",2706,"createTabEvent",533,"_createTabSound",
5114)_BT(_M,"_sweep10",3597)function _sweepByNum(a,b,c)c=c or false if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_45,
true)then return end if not a:_checkFightByNum(1)then return end if a._proxy:getCopyLessTimes(a._copyId)<b then b=a._proxy:getCopyLessTimes(
a._copyId)end local d=a._proxy:getCopyStarNum(a._copyId)if d<3 then g.alertSuspend:showAlert(lang("shen_50"))return end
local e,f=g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.EXECUTION,0,false)local h=a._copyDto.executionSpendSuccess
local i=math.floor(f/h)if b>i and i~=0 then b=i end if b<1 then g.alertSuspend:showAlert(lang("shen_51"));return end
local j=1 local k=g.databaseManager_TM.currentConfigReader:getSweepItemId()if k then local l=g.mainData_TM.bagData:getNumByTempId(
k)if l<j then g.alertSuspend:showAlert(lang("shen_52"));return end end local function m(c)a:_refreshUI()g.moduleManager.open(
g.panelNameConst_TM.copySweepPanel,{data=c,needAddNum=b-j,copyId=a._copyId,isSweepAll=g.databaseManager_TM.currentConfigReader:getSweepNotEffectLevel()
<g.mainData_TM.userdata.level})end a._proxy:fightSweep(j,m,nil,c)end function _sweep100(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_46,true)then return end local d=a._proxy:getCopyStarNum(a._copyId)if d<3 then g.alertSuspend:showAlert(lang("shen_50"))return end local h=a._copyDto.executionSpendSuccess local exec=a._proxy:getExecution()if exec<h then g.moduleManager.open(g.panelNameConst_TM.buyItemUsePanel,{id=22102})return end local b=math.min(10000,math.floor(exec/h))if b<1 then g.alertSuspend:showAlert(lang("shen_51"))return end local function m(c)a:_refreshUI()if type(c)~="table"or not c[1]then return end g.moduleManager.open(g.panelNameConst_TM.copySweepPanel,{data=c,needAddNum=0,copyId=a._copyId,isSweepAll=true})end a._proxy:fightSweep(b,m,nil,true,nil,true)end _BT(_M,"_formationBtnHandler",1144)function
_fightHandler(a)local b,c=a:_checkFightByNum(1)if not b then if not c then a:_resetAtkNum()end return end if a:checkOneKeyPass()
then local function d()a._proxy:oneKeyPass()a:close()end local function e()a._proxy:fightById(a._proxy.curCopyId,nil,
true,true)a:close()end local f={cancelCb=e,sureCb=d,tip1=lang("translate_4427"),tip2=lang("translate_4428"),spendNum=0,
title=lang("friend_20"),cancelBtnText=lang("ui_474"),sureBtnText=lang("translate_4429")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,
f)else a._proxy:fightById(a._proxy.curCopyId,nil,true,true)end end function _checkFightByNum(a,b)local c=a._proxy:getExecution()
if c<a._copyDto.executionSpendSuccess*b then g.moduleManager.open(g.panelNameConst_TM.buyItemUsePanel,{id=22102})return
false,true end if a._proxy:getCopyLessTimes(a._copyId)<1 then g.alertSuspend:showAlert(lang("shen_53"));return false end
return true end function checkOneKeyPass(a)local b=a._copyDto.combat or 0 local c=g.mainData_TM.heroFormationData:getFc()
local d=g.databaseManager_TM.currentConfigReader:getOneKeyPassPer(1)/10000 if c>b*(1+d)and not g.mainData_TM.copyData:checkCopyIsFighted(
a._copyId)then return true end return false end _B(_M,"backPanel",2219,"_clearInfoSprite",2113)function clear(a)if a._soundId
then AudioEngine.stopEffect(a._soundId)a._soundId=nil end a:_clearInfoSprite()a:_clearCopyDialog()if a._resourcesUI then
a._resourcesUI:dispose()end g.mainData_TM.userdata:unbindSetter("execution",a)if a._priceInfo then a._priceInfo:dispose()
end removeNotification(CopyConsts.COPY_SWEEP_CHANGE,a)super.clear(a)copyInfoDataController:clearRecordInfo()end function
getName(a)return g.panelNameConst_TM.copyInfo end function getGuideName(a)return"CopyInfo"end function guideProcess(a,b)
a._guideDto=b if b.subFlag==2 then local c=a._panel:getUIByName("Button_fight")local d,e=c:getPosition()local f=c:getSize()
local h=c:getParent():convertToWorldSpace(ccp(d,e))h=g.util:adapterPosition(h,false)if b.isLock then g.guideUIManager:lockScreen(
h,f.width/2,f.height/2)if b.isBlackBg then g.guideUIManager:setBlack(h,f.width/2,f.height/2)end end g.guideUIManager:showGuideFrame(
h,f.width/2,f.height/2)elseif b.subFlag==3 and a._copyId==100201 then local i=a._panel:getUIByName("Button_fight")local
j,k=i:getPosition()local l=i:getSize()local m=i:getParent():convertToWorldSpace(ccp(j,k))m=g.util:adapterPosition(m,
false)if b.isLock then g.guideUIManager:lockScreen(m,l.width/2,l.height/2)if b.isBlackBg then g.guideUIManager:setBlack(
m,l.width/2,l.height/2)end end g.guideUIManager:showGuideFrame(m,l.width/2,l.height/2)end end _B(_M,"guideClear",108)end)
_R("game/game_TM/modules_TM/copy/copyPanel/BaseCopyOneKeySprite",function(...)module(...,seeall(
"game.game_TM.modules_TM.copy.copyEnd.CopyAccountBaseSprite"),_PS)CopyAccountCell=_RT"copy.copyEnd.CopyAccountCell"
CopyAccountTitleCell=_RT"copy.copyEnd.CopyAccountTitleCell"CopyAccountExpProgressCell=_RT
"copy.copyEnd.CopyAccountExpProgressCell"_BT(_M,"getMajorHeroInfo",895)function _createStarNumTipsLabel(a,b)a._starNumTipsLabel
=Label:create()a._starNumTipsLabel:setAnchorPoint(ccp(0.5,0.5))a._starNumTipsLabel:setFontSize(22)a._starNumTipsLabel:setColor(
ccc3(0xEC,0xD7,0xB7))a:addChild(a._starNumTipsLabel)a._starNumTipsLabel:setPosition(ccp(577,b))a._starNumTipsLabel:setText(
string.format(lang("translate_4430"),a._dto.strongh_num))return a._starNumTipsLabel end function _slideInNode(a,b,c,d,e,
f,g)b:setPositionX(c-80)b:setPositionY(d)b:setVisible(true)b:setOpacity(0)local h=CCArray:create()if e and e>0 then h:addObject(
CCDelayTime:create(e/60))end h:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(8/60),CCMoveTo:create(8/60,ccp(c+
20,d))))if g and f then h:addObject(CCCallFunc:create(f))end h:addObject(CCMoveTo:create(2/60,ccp(c,d)))if not g and f
then h:addObject(CCCallFunc:create(f))end b:runAction(CCSequence:create(h))end function _runExpProCell(a,b,c)a._expProCell
=a.CopyAccountExpProgressCell:new()a:addChild(a._expProCell)a._majorHero=a:getMajorHeroInfo()local d,e,f=a._majorHero:getExpInfo()
a._expProCell:setData({level=d,percent=math.floor(e/f*100)})a:_slideInNode(a._expProCell,400,b,0,c)end end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyBgCell",function(...)module(...,_SU"BaseUI",_PS)function resetData(a,b)local
c=g.databaseManager.backgroundReader:getInfoById(b)local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(
string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*0.5)a:addChild(d)a._width=d:getContentSize().width
a._height=d:getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds)do local h=g.databaseManager.backgroundEffectReader:getRowById(
f.id)local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:loadRes(i)local j=CCArmature:create(
h.name)j:setPosition(ccp(f.x,f.y))local k=j:getAnimation()k:play(h.name,-1,-1,1)a:addNode(j)end end _B(_M,"getWidth",76,
"getHeight",52,"createInstance",239,"_removeArmatureRes",2553,"dispose",2205)end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyBoxRewardPanel",function(...)module(...,_SU"BasePanel",_PS)proxy=_RT(
"copy.CopyProxy"):ins()DropItemCell=_RT"copy.common.DropItemCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"ctor",3262)_BT(_M,"_initLayout",8401)_B(_M,"_setItemContainerData",7517,
"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933,"_getReward",7069)_BT(_M,"getName",387)_B(_M,
"dispose",224)end)_R("game/game_TM/modules_TM/copy/copyPanel/CopyChapterFirstInPanel",function(...)module(...,_SM
"copy.copyPanel.CopyChapterFirstInPanel",_PS)function _initLayout(a)a._layout=g.baseJsonUI:new("UI_cuplicate_chapter")a:addWidget(
a._layout)a._titlePanel=a._layout:getUIByName("Panel_icon")a._topImg=a._layout:getUIByName("Image_top")a._bottomImg=a._layout:getUIByName(
"Image_bottom")a._chapterNameLblUI=a._layout:getUIByName("Label_chapter")a._chapterNameLblUI:setText("")a._chapterNameLbl
=DialogTyper:new()a._chapterNameLbl:regLabel(a._chapterNameLblUI,function()a:_motionEnd()end,4)end function clear(a)g.assetManager:removeRes(
COPY_FIRST_IN_URL)if a._chapterNameLbl then a._chapterNameLbl:dispose()end super.clear(a)end end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyInfoDataController",function(...)module(...,seeall"lib.Class",_PS)proxy=_RT(
"copy.CopyProxy"):ins()_B(_M,"ins",1573)_B(_M,"ctor",2060)_BT(_M,"checkChapterDataReadyByCopyId",4233)function
checkChapterDataReady(a,b,c,d)b=tonumber(b)or b if not g.mainData_TM.copyData:checkCopyChapterHasOpen(b)then if c then c(
d)end return end if a._chapterIdMap[b]then a:_dataReady(c,d)return end a._pendingCallbacks=a._pendingCallbacks or{}if a._pendingCallbacks[
b]then table.insert(a._pendingCallbacks[b],{cb=c,cbInstance=d})return end a._pendingCallbacks[b]={{cb=c,cbInstance=d}}
local e=false local f=g.timerManager and g.timerManager:addTimer(3.0,function()if e then return end e=true local c=a._pendingCallbacks
and a._pendingCallbacks[b]or{}if a._pendingCallbacks then a._pendingCallbacks[b]=nil end for d,f in ipairs(c)do a:_dataReady(
f.cb,f.cbInstance)end end,nil,1)g.network:sendMsg(g.netConst_TM.CS_COPY_CHAPTERINFO,function(c)if f and g.timerManager
then pcall(function()g.timerManager:removeTimer(f)end)end if e then return end e=true pcall(function()a:_initChapterData(
c,b)end)a._chapterIdMap[b]=true local d=a._pendingCallbacks and a._pendingCallbacks[b]or{}if a._pendingCallbacks then a._pendingCallbacks[
b]=nil end for h,i in ipairs(d)do a:_dataReady(i.cb,i.cbInstance)end end,{b},true)end function resetChapterStatus(a,b,c,
d)a._chapterIdMap[b]=false end function checkChapterDataReadyForce(a,b,c,d)g.network:sendMsg(g.netConst_TM.CS_COPY_CHAPTERINFO,
function(e)a:_initChapterData(e,b)a:_dataReady(c,d)end,{b})end _B(_M,"_dataReady",1266)_BT(_M,"_initChapterData",8421)
function checkRecordReady(a,b,c,d)if a._recordMap[b]then a:_dataReady(c,d)return end g.network:sendMsg(g.netConst_TM.CS_COPY_GET_FIGHT_RECORD,
function(e)a:_saveRecord(e,b)a:_dataReady(c,d)end,{proxy.curCopyChapterId,b})end function _saveRecord(a,b,c)a._recordMap[
c]=b end function getRecordByCopyId(a,b)return a._recordMap[b]end function clearRecordInfo(a)a._recordMap={}end pcall(
function()local a=require"game.game_TM.gamedata_TM.CopyData"require("packs.init").once(a,"hook_CopyDataAuditV3",function()
function a.getCopyInfoDto(b,c)c=tonumber(c)or c if not c then return nil end b._copyList=b._copyList or{}if not b._copyList[
c]then local d=a.CopyInfoDto or _RS"copy.CopyInfoDto"local e=d:new()e.id=tonumber(c)local f=g.databaseManager_TM and g.databaseManager_TM.copyReader
and g.databaseManager_TM.copyReader:getCopyInfoById(c)local h=(f and tonumber(f.chanllengeTimesLimit)and tonumber(f.chanllengeTimesLimit)
>0)and tonumber(f.chanllengeTimesLimit)or 99 e.canDefeatNum=h e.resetNum=0 e.starNum=0 b._copyList[c]=e end return b._copyList[
c]end function a.getCopyCanDefeatNum(a,b)local c=a:getCopyInfoDto(b)if c then local d=tonumber(c.canDefeatNum)if(not d
or d<1)and(tonumber(c.starNum)or 0)==0 then local e=g.databaseManager_TM and g.databaseManager_TM.copyReader and g.databaseManager_TM.copyReader:getCopyInfoById(
b)return(e and tonumber(e.chanllengeTimesLimit)and tonumber(e.chanllengeTimesLimit)>0)and tonumber(e.chanllengeTimesLimit)
or 99 end return d or 0 end return 0 end function a:checkCopyChapterLevelLimit(a)a=tonumber(a)local b=a and g.databaseManager_TM
and g.databaseManager_TM.copyChapterReader and g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(a)if not b
then return false end return(tonumber(b.level_limit)or 0)<=(tonumber(g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.level)
or 0)end function a:checkCopyChapterFcLimit(a)a=tonumber(a)local b=a and g.databaseManager_TM and g.databaseManager_TM.copyChapterReader
and g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(a)if not b or b.fc_require==nil or b.fc_require==0
then return false end return(tonumber(b.fc_require)or 0)<=(tonumber(g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.fight_force_max)
or 0)end function a.checkCopyChapterHasOpen(a,b)b=tonumber(b)if not b then return false end local c=g.databaseManager_TM
and g.databaseManager_TM.copyChapterReader and g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(b)if not c
then return false end if c.requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)do if not a:checkCopyChapterIsFinished(
e)then return false end end end if not a.normalChapterList and not a.eliteChapterList then return true end if(a.normalChapterList
and a.normalChapterList[b])or(a.eliteChapterList and a.eliteChapterList[b])then return a:checkCopyChapterLevelLimit(b)or
a:checkCopyChapterFcLimit(b)else return false end end function a.openChapter(a,b)if b==nil then return end b=tonumber(b)
local c=g.databaseManager_TM and g.databaseManager_TM.copyChapterReader and g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
b)if not c then return end if c.requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)do if
not a:checkCopyChapterIsFinished(e)then return end end end local f=a:_getOrCreateChapterInfo(b)local h=tonumber(c.copyIds
and c.copyIds[1])if h and not f.copyIdMap[h]then local i=a:getCopyInfoDto(h)table.insert(f.copyIds,i.id)f.copyIdMap[i.id]
=true end end function a.getPassCopyNum(a)local b=0 if not a.normalChapterList then return 0 end for c,d in pairs(a.normalChapterList)
do if a:checkCopyChapterIsFinished(c)then b=b+1 end end return b end function a.rebuildChapterCopyIds(a,b)b=tonumber(b)
if not b then return nil end local c=a:getChapterInfoDtoById(b)if not c then return nil end local d=g.databaseManager_TM
and g.databaseManager_TM.copyChapterReader and g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(b)if not d
or not d.copyIds then return c.copyIds end local e=false for f,h in ipairs(d.copyIds)do local i=a:getCopyInfoDto(
tonumber(h))if i and(tonumber(i.starNum)or 0)>0 then e=true break end end if not c._hasServerChapterInfo and not e then
return c.copyIds end local j={}local k={}local l=0 local m=0 local n=false for o,p in ipairs(d.copyIds)do local q=
tonumber(p)local r=a:getCopyInfoDto(q)local s=(r and tonumber(r.starNum))or 0 if s>0 then l=l+s m=m+1 if not k[q]then
table.insert(j,q)k[q]=true end elseif not n then n=true if not k[q]then table.insert(j,q)k[q]=true end if(tonumber(r.canDefeatNum)
or 0)<1 then local t=g.databaseManager_TM and g.databaseManager_TM.copyReader and g.databaseManager_TM.copyReader:getCopyInfoById(
q)r.canDefeatNum=(t and tonumber(t.chanllengeTimesLimit)and tonumber(t.chanllengeTimesLimit)>0)and tonumber(t.chanllengeTimesLimit)
or 99 end end end c.copyIds=j c.copyIdMap=k c.starNum=l c.passStronghNum=m if m>=#d.copyIds and#d.copyIds>0 then local u
=tonumber(d.copyIds[#d.copyIds])local v=g.databaseManager_TM and g.databaseManager_TM.copyReader and g.databaseManager_TM.copyReader:getCopyInfoById(
u)if v and a._checkOpenNextChapter then a:_checkOpenNextChapter(v)end end return c.copyIds end end)end)end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyOneKeyPassPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell=_RT"copy.common.DropItemCell_CopyEnd"
HeroHeadCell=_RT"copy.common.HeroHeadCell"CopyConsts=_RT"copy.CopyConsts"NormalFightSuccessSprite=_RT
"copy.copyPanel.CopyOneKeyPassSprite"TowerSuccessPanel=_RT"copy.copyPanel.CopyTowerOneKeySprite"CopyAccountDto=_RS
"copy.CopyAccountDto"CopyEndButton=_RT"copy.copyEnd.CopyEndButton"copyProxy=_RT("copy.CopyProxy"):ins()
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"COPY_SUCCESS_WIN_STAR="copy/zhandoushengliTX_xingluo"
COPY_SUCCESS_WIN_HERO="copy/zhandoushengliTX"COPY_SUCCESS_WIN_HERO_BACK="copy/zhandoushengliTX_fazhen"
COPY_SUCCESS_WIN_HERO_STAR="copy/zhandoushengliTX_hengfu_star"COPY_SUCCESS_WIN_LVUP_STAR="copy/zhandoushengliTX_shengji"
COPY_SUCCESS_WIN_LVUP_EXP="copy/zhandoushengliTX_shengji_jingyantiao"COPY_SUCCESS_WIN_LVUP_EXP_UP=
"copy/jingyanshengjiTX_up"COPY_SUCCESS_WIN_LVUP_EXP_DOWN="copy/jingyanshengjiTX_down"COPY_SUCCESS_WIN_ITEM=
"copy/diaoluowupinTX"ONE_KEY_PASS_TYPE={TYPE_COPY=1,TYPE_TOWER=2,}function ctor(a,b,c)g.assetManager:addSpriteFrameByName(
"UI_cuplicate")super.ctor(a)a._data=c end _B(_M,"showFinished",129)function _initLayout(a)local b=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
local c=(b-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()local okT,tmc=pcall(require,"core.TMContext")local nc=(okT and type(tmc)=="table"and type(tmc.getMain)=="function"and tmc.getMain("noteConst"))or g.noteConst local d=g.localDataManager:getNumber(g.pid..((type(nc)=="table"and nc.NOTE_TIME_SCALE)or"note_time_scale"))
or 0 d=d<=0 and(1+c)or d local e=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..((type(nc)=="table"and nc.NOTE_QUICK_OPEN)or"note_quick_open"))
if e then CCDirector:sharedDirector():getScheduler():setTimeScale(d)else CCDirector:sharedDirector():getScheduler():setTimeScale(
1)end g.assetManager:loadRes(COPY_SUCCESS_WIN_TITLE)g.assetManager:loadRes(COPY_SUCCESS_WIN_STAR)g.assetManager:loadRes(
COPY_SUCCESS_WIN_HERO)g.assetManager:loadRes(COPY_SUCCESS_WIN_HERO_BACK)g.assetManager:loadRes(
COPY_SUCCESS_WIN_HERO_STAR)g.assetManager:loadRes(COPY_SUCCESS_WIN_LVUP_STAR)g.assetManager:loadRes(
COPY_SUCCESS_WIN_LVUP_EXP)g.assetManager:loadRes(COPY_SUCCESS_WIN_LVUP_EXP_DOWN)g.assetManager:loadRes(
COPY_SUCCESS_WIN_LVUP_EXP_UP)g.assetManager:loadRes(COPY_SUCCESS_WIN_ITEM)a._panel=g.baseJsonUI:new(
"UI_cuplicate_JieSuan")a:addWidget(a._panel)g.util.dump(debug.traceback(),"debug.tracebackdebug.traceback")a._successSpritePanel
=a._panel:getUIByName("Panel_cell")a._list=a._panel:getUIByName("ListView_itemList")local f=a._list:getPositionY()a._data
=a._data or{}if a._data.type==ONE_KEY_PASS_TYPE.TYPE_DAILY_COPY then f=f+80 end a._list:setPositionY(f)a._listViewAdapter_item
=ListViewWithBaseCellAdapter:new()a._listViewAdapter_item:regUI(a._panel:getUIByName("ListView_itemList"),DropItemCell,
80,15)a._blackBg=a._panel:getUIByName("Image_bgBlack")a._heroIconPanel=a._panel:getUIByName("Panel_hero")a._heroIconPanel:removeAllChildrenWithCleanup(
true)a._titlePanel=a._panel:getUIByName("Panel_title")a._titleMask=a._panel:getUIByName("ScrollView_titleMask")a._titleImg
=a._panel:getUIByName("Image_titleBg")a._winImg=a._panel:getUIByName("Image_wordWin")a._starBg=a._panel:getUIByName(
"Image_star_bg")a._starPanel1=a._panel:getUIByName("Panel_star1")a._starPanel1:removeAllChildrenWithCleanup(true)a._starPanel2
=a._panel:getUIByName("Panel_star2")a._starPanel2:removeAllChildrenWithCleanup(true)a._starPanel3=a._panel:getUIByName(
"Panel_star3")a._starPanel3:removeAllChildrenWithCleanup(true)a._listViewAdapter_item:resetData({})a._itemIndex=0 a._starIndex
=0 local h=a._panel:getUIByName("ListView_itemList")if not a._data.drop or#a._data.drop<6 then h:setTouchEnabled(false)
end a:_clearSuccessSprite()a:_startMotion()end _B(_M,"_clearSuccessSprite",3825)function _startMotion(a)a:_blackBgMotion()
a:_heroIconMotion()a:_titleMotion()a:_initStarBg()if a._data.auto_close then local b=a._data.delay_close_time or 4 g.uiEffectUtil:delayDoCallback(
a._panel,b*60,function()a:_backHandler()end)end end _B(_M,"_blackBgMotion",1420)function _heroIconMotion(a)a._heroIconPanel:setVisible(
true)if(a._data.htid==nil and(not a._data.htids))then a._data.htid=g.mainData_TM.userdata.utid end local b=
"zhandoushengliTX_dongtai"local c=CCArmature:create("zhandoushengliTX")local d=c:getAnimation()local e=false d:setMovementEventCallFunc(
function(a,b)if tonumber(b)==1 and(not e)then d:setSpeedScale(1)d:play("zhandoushengliTX_changtai",-1,-1,1)e=true end end)d:setSpeedScale(g.uiEffectUtil.getSpeedScale())d:play(b,-1,-1,0)
c:setPosition(ccp(-50,120))a._heroIconPanel:addNode(c)local f=CCArray:create()f:addObject(CCDelayTime:create(g.uiEffectUtil.effSec(1)))local
h=CCCallFunc:create(function()AudioEngine.playEffectByID(87)end)f:addObject(h)f:addObject(CCDelayTime:create(g.uiEffectUtil.effSec(34)))
local i=CCCallFunc:create(function()a:_createHero()end)f:addObject(i)a._heroIconPanel:runAction(CCSequence:create(f))g.uiEffectUtil:playArmature(
"zhandoushengliTX_fazhen","zhandoushengliTX_fazhen",ccp(-50,120),35,a._heroIconPanel,-2)g.uiEffectUtil:playArmatureOnce(
"zhandoushengliTX_hengfu_star","zhandoushengliTX_hengfu_star",ccp(-50,120),46,a._heroIconPanel)end function _createHero(
a)local function b(b,c)local d=nil if c then local e=g.databaseManager.fashionReader:getRowById(c)local f=g.databaseManager.heroReader:getRowById(
b)d=e["model"][f["sex"]]else if g.mainData_TM.userdata.utid==b then local h=g.mainData_TM.herosData:getMajorHeroInfo()d=
h:getMotionId()else local i=g.databaseManager.heroReader:getRowById(b)if i.motion_id==nil then Logger.showFatal(
"StoryNpc.regNpcId注册英雄出错了，没有找到英雄的motion_id，npcId是："..a._data.htid)end d=i.motion_id end end local j={type=g.modelConst.MT_USERSPRITE,
motion_id=d}j.name=""local k=g.actionDisplayManager:getActionSprite(j)k:setPositionX(-50)k:setPositionY(5)k:setScale(
1.15)a:_replayVictory(k)return k end a._npcSpArr={}if a._data.htids then for c,d in ipairs(a._data.htids)do local e=b(d)
a._npcSpArr[c]=e if c==2 then e:setDirection(-1)e:setPositionX(-160)elseif c==3 then e:setPositionX(60)end a._heroIconPanel:addNode(
e,-c)end else local f=b(a._data.htid,a._data.dressId)a._npcSpArr[1]=f a._heroIconPanel:addNode(f,-1)end end _B(_M,
"_replayVictory",3617,"_titleMotion",2812)function _winTitleMotion(a)local b="zhandoushengliTX_hengfu_guang"local c=
CCArray:create()c:addObject(CCDelayTime:create(g.uiEffectUtil.effSec(48)))local d=CCCallFunc:create(function()AudioEngine.playEffectByID(88)
end)c:addObject(d)a:runAction(CCSequence:create(c))g.uiEffectUtil:playArmature(b,b,ccp(a._titleMask:getSize().width*.5,0),
48,a._titleMask)end function _initStarBg(a)a._starBg:setVisible(false)local b=CCArray:create()b:addObject(CCDelayTime:create(
g.uiEffectUtil.effSec(49)))local c=function()a:_startSpriteMotion()end b:addObject(CCCallFunc:create(c))b:addObject(CCDelayTime:create(g.uiEffectUtil.effSec(12)))
a._starBg:runAction(CCSequence:create(b))end function _startSpriteMotion(a)a._successSprite=a:_createSuccessSprite(a._data.type)
a._successSpritePanel:addChild(a._successSprite)a._successSprite:setMotionEndCb(a._dropsMotion,a)a._successSprite:setData(
a._data)end function _dropsMotion(a)if not a._data.drop then a:_dropsMotionEnd()return end if a._data.is_legendCopy then
local b=a._list:getPositionY()a._list:setPositionY(b+40)end a._listViewAdapter_item:resetData(a._data.drop)local c=a._listViewAdapter_item:getShowAllCell()
local d=#c local e=0 for f,h in ipairs(c)do h:setOpacity(0)end local function i()e=e+1 if e>d then a:_dropsMotionEnd()
return end AudioEngine.playEffectByID(90)local b=c[e]local f,h=b:getPosition()b:setPositionX(f-65)local j=CCArray:create()
local k=CCMoveTo:create(8/60,ccp(f+10,h))local l=CCFadeIn:create(8/60)j:addObject(CCSpawn:createWithTwoActions(l,k))k=
CCMoveTo:create(2/60,ccp(f,h))local m=CCCallFunc:create(function()g.uiEffectUtil:playArmatureOnce("diaoluowupinTX",
"diaoluowupinTX",ccp(40,40),1,b)i()end)j:addObject(CCSpawn:createWithTwoActions(CCSequence:createWithTwoActions(
CCDelayTime:create(1/60),m),k))b:runAction(CCSequence:create(j))end i()end function _dropsMotionEnd(a)if a._data.type==
ONE_KEY_PASS_TYPE.TYPE_COPY then a._successSprite:setMotionEndCb(a._showClickBlankMotion,a)a._successSprite:playExpProgressMotion(
a._data.exp)elseif a._data.type==ONE_KEY_PASS_TYPE.TYPE_TOWER then a._successSprite:setMotionEndCb(a._showClickBlankMotion,
a)a._successSprite:playAllActionEnd()else a:_showClickBlankMotion()end end function _showClickBlankMotion(a)a:setOutSideClose(
true,true)if a._data.motionEndCb then a._data.motionEndCb()end end _B(_M,"clickOutSideHandler",120,"_doCb",1266)function
_backHandler(a)Logger.showTrace("关闭")if a._data.backCb then a:_doCb(a._data.backCb,a._data.backCbInstance)a:close()else
a:close()end end function getName(a)return g.panelNameConst_TM.copyOneKeyPassPanel end function dispose(a)g.assetManager:removeSpriteFrameByName(
"UI_cuplicate")g.assetManager:removeRes(COPY_SUCCESS_WIN_TITLE)g.assetManager:removeRes(COPY_SUCCESS_WIN_STAR)g.assetManager:removeRes(
COPY_SUCCESS_WIN_HERO)g.assetManager:removeRes(COPY_SUCCESS_WIN_HERO_BACK)g.assetManager:removeRes(
COPY_SUCCESS_WIN_HERO_STAR)g.assetManager:removeRes(COPY_SUCCESS_WIN_LVUP_STAR)g.assetManager:removeRes(
COPY_SUCCESS_WIN_LVUP_EXP)g.assetManager:removeRes(COPY_SUCCESS_WIN_LVUP_EXP_DOWN)g.assetManager:removeRes(
COPY_SUCCESS_WIN_LVUP_EXP_UP)g.assetManager:removeRes(COPY_SUCCESS_WIN_ITEM)if a._npcSpArr then for b,c in ipairs(a._npcSpArr)
do c:dispose()end a._npcSpArr=nil end a:_clearSuccessSprite()if a._listViewAdapter_item then a._listViewAdapter_item:dispose()
a._listViewAdapter_item=nil end if a._listViewAdapter_hero then a._listViewAdapter_hero:dispose()a._listViewAdapter_hero
=nil end end function _createSuccessSprite(a,b)local c={}c[ONE_KEY_PASS_TYPE.TYPE_COPY]=NormalFightSuccessSprite c[
ONE_KEY_PASS_TYPE.TYPE_TOWER]=TowerSuccessPanel local d=c[b]if not d then Logger.showFatal(
"CopySuccessPanel:_createSuccessSprite没有实现的类型："..b)end return d:new()end end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyOneKeyPassSprite",function(...)module(...,seeall(
"game.game_TM.modules_TM.copy.copyPanel.BaseCopyOneKeySprite"),_PS)function setData(a,b)a._dto=b a:_starNumTipsMotion()
end function _eliteOffset(a)return(a._dto.type==a._dto.TYPE_COPY_ELITE)and 40 or 0 end function _starNumTipsMotion(a)
local b=a:_createStarNumTipsLabel(410)b:setOpacity(0)local c=CCArray:create()c:addObject(CCFadeIn:create(0.1))c:addObject(
CCCallFunc:create(function()a:_rewardTitleCellMotion()a:_rewardMotion()end))b:runAction(CCSequence:create(c))end
function _rewardTitleCellMotion(a)a._rewardTitleCell=a.CopyAccountTitleCell:new()a:addChild(a._rewardTitleCell)a._rewardTitleCell:setData(
2)a:_slideInNode(a._rewardTitleCell,400,342+a:_eliteOffset(),0,function()a:_expProMotion()end)end function _rewardMotion(
a)a._rewardPanel=Layout:create()a:addChild(a._rewardPanel)a._expCell=a.CopyAccountCell:new()a._expCell:setData(g.priceTypeConst.EXP,
a._dto.exp)a._rewardPanel:addChild(a._expCell)if a._dto.legend_coin then a._legendCoinCell=a.CopyAccountCell:new()a._legendCoinCell:setData(
g.priceTypeConst.HERO_LEGEND_COIN,a._dto.legend_coin)a._rewardPanel:addChild(a._legendCoinCell)a._legendCoinCell:setPositionX(
300)end if a._dto.is_legendCopy then a._legendCoinCell:setPositionX(0)a._expCell:setVisible(false)end a:_slideInNode(a._rewardPanel,
400,282+a:_eliteOffset(),5,function()a:_itemMotion()end)end function _expProMotion(a)a:_runExpProCell(222+a:_eliteOffset(),
function()a:_allMotionEnd()end)if a._dto.is_legendCopy then a._expProCell:setVisible(false)end end function _itemMotion(
a)a._itemTitleCell=a.CopyAccountTitleCell:new()a:addChild(a._itemTitleCell)a._itemTitleCell:setData(1)local b=172+a:_eliteOffset()
+(a._dto.is_legendCopy and 40 or 0)a:_slideInNode(a._itemTitleCell,400,b,0)end _BT(_M,"playExpProgressMotion",7237)_B(_M,
"dispose",2221)end)_R("game/game_TM/modules_TM/copy/copyPanel/CopyPanel",function(...)module(...,_SM
"copy.copyPanel.CopyPanel",_PS)_M=getfenv(1)CopyConsts=_RT"copy.CopyConsts"PriceDataInfoItem=_RT
"copy.common.PriceDataInfoItem"CopyRoadSprite=_RT"copy.copyPanel.CopyRoadSprite"CopyPointBoxesSprite=_RT
"copy.copyPanel.CopyPointBoxesSprite"CopyBgSprite=_RT"copy.copyPanel.CopyBgSprite"CopyStarInfo=_RT
"copy.copyPanel.CopyStarInfo"copyProxy=_RT("copy.CopyProxy"):ins()CopyNote=require("game.game_TM.consts_TM.CopyNote")
FormationUtil=_RT"heroFormation.FormationUtil"CopyPanelBtnAdapter=_RT"copy.copyPanel.CopyPanelBtnAdapter"
copyInfoDataController=_RT("copy.copyPanel.CopyInfoDataController"):ins()ResourcesFreeCombineUI=_RT
"uiModule.ResourcesFreeCombineUI"function ctor(a,b,c)g.assetManager:addSpriteFrameByName("UI_cuplicate")super.super.ctor(
a,b)a._openCopyId=nil if c then a._openCopyId=c.copyId a._backBtnCb=c.backBtnCb end a._tb=c a._panel=nil a._road=nil a._priceInfoItem
=nil a._starInfo=nil a._bg=nil a._motionContainer=nil a._pageNavigator=nil a._chapters=nil a._barrageProxy=BarrageProxy:ins()
regNotification(CopyNote.COPY_LOCK_ROAD_MOVE,a._lockRoadMove,a)regNotification(CopyNote.COPY_UNLOCK_ROAD_MOVE,a._unlockRoadMove,
a)regNotification(CopyNote.COPY_TM_COPY_CHAPTER_CHANGE,a.chapterChangeHandle,a)regNotification(CopyNote.COPY_TM_COPY_ONEKEY_PASS,
a.oneKeyPassHandle,a)end function _initLayout(a)a._dataIsReady=true a._panel=g.baseJsonUI:new(
"UI_timeMachine_cuplicate_main")a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(
a:_createTabSound())a._panelBtnAdapter=CopyPanelBtnAdapter:new()a._panelBtnAdapter:regLayout(a._panel)a._backBtn=a._panel:getUIByName(
"Button_back")a._systemNameImg=a._panel:getUIByName("Image_systemName")a._bgPanel=a._panel:getUIByName("Panel_bg")a._motionContainer
=a._panel:getUIByName("ScrollView_4")a._nameLbl=a._panel:getUIByName("Label_name")a._formationTipImg=a._panel:getUIByName(
"Image_tag")a._btnChat=a._panel:getUIByName("Button_chat")a._btnChat:setVisible(false)a._formationTipImg:setScaleX(1)a._formationTipImg:setScaleY(
1)local b=CCScaleBy:create(1.1,1.05,1.05)local c=b:reverse()a._formationTipImg:stopAllActions()a._formationTipImg:runAction(
CCRepeatForever:create(CCSequence:createWithTwoActions(b,c)))a._formationTipLbl=a._panel:getUIByName("Label_tag")a:_initRedPoint()
a.btn_formation=a._panel:getUIByName("Button_formation")g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))g.assetManager:loadRes(
baoxiangTX_A)g.assetManager:loadRes(baoxiangTX)g.assetManager:loadRes(baoxiangTX_A_1)g.assetManager:loadRes(
baoxiangTX_A_2)a._bgSprite=CopyBgSprite:new()a._bgPanel:addChild(a._bgSprite)a._road=CopyRoadSprite:new()a._road:setPositionY(
-g.config.fixSize.height/2)a._bgPanel:addChild(a._road)a._boxes=CopyPointBoxesSprite:new()a._boxes:setPositionY(-g.config.fixSize.height
/2)a._bgPanel:addChild(a._boxes)a.image_boss=a._panel:getUIByName("Image_bossBg")a.image_jiaofei=a._panel:getUIByName(
"Image_jiaofeiBg")a.image_panjun=a._panel:getUIByName("Image_panjunBg")a.image_boss:setVisible(false)a.image_jiaofei:setVisible(
false)a.image_panjun:setVisible(false)a:_initStarInfo()a:_jump2DesCopy()a:_initAutoTmCopyBtn()regNotification(g.noteConst_TM.OPENSWITCH_OPEN_NOTE,
a._openSwitchHandler,a)regNotification("AUTO_TM_COPY_SKIP_DONE",a._onAutoTmCopySkipDone,a)a:_checkFormationStatus()a:panelReady()
a:addNoter()a.button_next=a._panel:getUIByName("Button_next")a.button_last=a._panel:getUIByName("Button_last")a.button_next_x
=a.button_next:getPositionX()a.button_last_x=a.button_last:getPositionX()a:updateButtonNext()a:updateButtonLast()end
function updateButtonNext(a)a.button_next=a._panel:getUIByName("Button_next")a.button_next:stopAllActions()a.button_next:setPositionX(
a.button_next_x)local b=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(copyProxy.curCopyChapterId)local c
=true if(b.nextChapterId and g.mainData_TM.copyData:checkCopyChapterHasOpen(b.nextChapterId)and c)then a.button_next:setVisible(
true)g.uiEffectUtil:playFloat(a.button_next,ccp(-10,0),ccp(10,0),0.5)else a.button_next:setVisible(false)end end
function updateButtonNextSta(a)if not a.button_next then return end local b=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
copyProxy.curCopyChapterId)local c=true if(b.nextChapterId and g.mainData_TM.copyData:checkCopyChapterHasOpen(b.nextChapterId)
and c)then a.button_next:setVisible(true)g.uiEffectUtil:playFloat(a.button_next,ccp(-10,0),ccp(10,0),0.5)else a.button_next:setVisible(
false)end end function updateButtonLast(a)a.button_last=a._panel:getUIByName("Button_last")a.button_last:stopAllActions()
a.button_last:setPositionX(a.button_last_x)local b=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
copyProxy.curCopyChapterId)local c=true if(b.preChapterId and g.mainData_TM.copyData:checkCopyChapterHasOpen(b.preChapterId)
and c)then a.button_last:setVisible(true)g.uiEffectUtil:playFloat(a.button_last,ccp(-10,0),ccp(10,0),0.5)else a.button_last:setVisible(
false)end end function _checkFormationStatus(a,b)local c=true if FormationUtil:isFormationHaveArmToFit()then a._formationTipLbl:setText(
lang("shen_56"))elseif g.mainData_TM.heroFormationData:isHavePositionToOn()then a._formationTipLbl:setText(lang(
"shen_57"))else c=false end a._formationTipImg:setVisible(c)if not c then if b==nil then local d=g.mainRedPointManager:checkRedPointTypeById(
g.menuConst_TM.MAIN_MENU_ZHENRONG)b=d.isShow or false end a._redPointFormation:setVisible(b)else a._redPointFormation:setVisible(
false)end end function _openSwitchHandler(a)if a._isHide then return end if g.mainData_TM.copyData:getIgnoreTmNode()then
return end a:_refreshData(copyProxy.curCopyChapterId)end function _refreshData(a,b)copyProxy.curCopyChapterId=b a._copyChapterDto
=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(copyProxy.curCopyChapterId)g.bindableDataChecker:checkDataAvialable(
function()a:_resetBtnStatus()end,{g.mainData_TM.rebelData,g.mainData_TM.shopWorldBossData,g.mainData_TM.fiendData})local
c=""if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_2 then c=string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_title_jingyingfuben")else c=string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_title_putongfuben")end a._systemNameImg:loadTexture(c)local d=a._copyChapterDto.background_pic or
"sceneBg1.jpg"a._nameLbl:setText(a._copyChapterDto.name)local e=a._copyChapterDto.id a._bgSprite:resetData(e)a._bgHeightGap
=a._bgSprite:getHeight()-768 a._road:setBgHeightGap(a._bgHeightGap)a._road:refreshData(e)a._boxes:setBgHeightGap(a._bgHeightGap)
a._boxes:resetData(e)a._starInfo:resetData(a._copyChapterDto)a:_checkFormationStatus()local f=a._road:getMaxSize()local
h=a._boxes:getMaxSize()local i=copyProxy:getCopyIDs(e)local j=a._copyChapterDto.copyIds if#i==#j then a._motionContainer:setInnerContainerSize(
CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))else local k=a:_caleMaxNum(f[1]+250,h[1]+250,g.config.visibleSize.width)
if k>a._bgSprite:getWidth()then k=a._bgSprite:getWidth()end local l=a:_caleMaxNum(f[2]+400,h[2]+400,g.config.visibleSize.height)
if l>a._bgSprite:getHeight()then l=a._bgSprite:getHeight()end a._motionContainer:setInnerContainerSize(CCSize(k,l))end a:_refreshAutoTmCopyBtn()
a:_scheduleAutoTmCopy()if e~=1001 then if(not copyProxy:checkHasOpenedByChapterId(e))then if g._autoTmCopyEnabled then
copyProxy:saveOpenedCopyChapter(e)a._road:reloadSceneArmature()else local function m()copyProxy:saveOpenedCopyChapter(e)
a._road:reloadSceneArmature()if a._copyChapterDto.firstDialogId then end end local function n()if#a._copyChapterDto.transferEffects
>1 then g.moduleManager.open(g.panelNameConst_TM.copyChangeSceneEffectPanel,{effects=a._copyChapterDto.transferEffects,
backCb=m,soundEffects={701}})else m()end end local function o()if a._copyChapterDto.hasTransferEffect==1 then if a._copyChapterDto.transferDialogId
then n()else n()end else m()end end if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_1 then g.moduleManager.open(g.panelNameConst_TM.copyChapterFirstInPanel,{
id=e,backCb=o})else o()end end elseif copyProxy:checkIsFirstInNormalCopy(e)then if g._autoTmCopyEnabled then copyProxy:changeIsFirstInNormalCopy()
else local function p()copyProxy:changeIsFirstInNormalCopy()end if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_1
then g.moduleManager.open(g.panelNameConst_TM.copyChapterFirstInPanel,{id=e,backCb=p})end end end end a:_playBgMusic()a:_playBgEffectSound()
a:updateButtonNextSta()end function createTabEvent(a)local b={}b["Button_back"]=function(...)a:_backBtnHandler()end b[
"Button_formation"]=function(...)a:_formationBtnHandler()end b["Button_rank"]=function(...)a:_rankBtnHandler()end b[
"Button_next"]=function()a:onButtonNext()end b["Button_last"]=function()a:onButtonLast()end return b end function
_createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
b["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG b["Button_next"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_last"]=
g.soundConst.SOUND_UI_NORMAL_CLICK return b end function _backBtnHandler(a)g._autoTmCopyEnabled=false a._autoCopyInFlight
=false if a._backBtnCb then a._backBtnCb()end sendNotification(CopyNote.COPY_PANEL_CLOSE)a:close()end function
_rankBtnHandler(a)g.moduleManager.open(g.panelNameConst_TM.ranklistPanel,{2001,7})end function clear(a)if not g.moduleManager:checkHasOpenPanel(
g.panelNameConst_TM.copySelectPanel)then end a._dataIsReady=nil if a._panelBtnAdapter then a._panelBtnAdapter:dispose()a._panelBtnAdapter
=nil end g.assetManager:removeSpriteFrameByName("UI_cuplicate")a:_pauseEffect()if a._resourcesUI and a._resourcesUI.dispose
then a._resourcesUI:dispose()end a._resourcesUI=nil removeNotification(CopyNote.COPY_LOCK_ROAD_MOVE,a)removeNotification(
CopyNote.COPY_UNLOCK_ROAD_MOVE,a)removeNotification(CopyNote.COPY_TM_COPY_CHAPTER_CHANGE,a)removeNotification(CopyNote.COPY_TM_COPY_ONEKEY_PASS,
a)a:removeNoter()a._copyType=nil if a._bgSprite~=nil then a._bgSprite:dispose()end a._bgSprite=nil if a._road~=nil then
a._road:dispose()end a._road=nil if a._boxes~=nil then a._boxes:dispose()end a._boxes=nil if a._priceInfoItem~=nil then
a._priceInfoItem:dispose()end a._priceInfoItem=nil if a._starInfo then a._starInfo:dispose()end a._starInfo=nil if a._panel:getParent()
then a._panel:removeFromParentAndCleanup(true)end a._panel=nil removeNotification(g.noteConst_TM.OPENSWITCH_OPEN_NOTE,a)
removeNotification("AUTO_TM_COPY_SKIP_DONE",a)a._autoCopyInFlight=false g.assetManager:removeRes(baoxiangTX_A)g.assetManager:removeRes(
baoxiangTX)g.assetManager:removeRes(baoxiangTX_A_1)g.assetManager:removeRes(baoxiangTX_A_2)super.super.clear(a)end
function backPanel(a)super.super.backPanel(a)a:_checkFormationStatus()a._isHide=false a._chapters=copyProxy:getChapterIds(
a._copyType,false)a:_refreshData(copyProxy.curCopyChapterId)if a._road:checkHasMotionItem()then local b,c=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(b,c)a._road:changeHasMotionShowItem()end end function showFinished(a)local function b()if
tolua.isnull(a)or type(a._initLayout)~="function"then return end a:_initLayout()if a._openCopyId and a._tb and a._openCopyId
==a._tb.copyId and not copyProxy:isFirstFight(a._openCopyId)then g.moduleManager.open(g.panelNameConst_TM.copyInfo,{
copyId=a._openCopyId})end a:_scheduleAutoTmCopy()end copyProxy:setMotionContainerXFunc(function()if tolua.isnull(a)or
type(a._getMotionContainerX)~="function"then return 0 end return a:_getMotionContainerX()end)copyProxy:checkDataAvialable(
function(...)if tolua.isnull(a)or type(a._groupOpenInfoTb)~="function"then return end a._tb=a:_groupOpenInfoTb(a._tb)if
a._tb and a._tb.copyChapterId then copyProxy.curCopyChapterId=a._tb.copyChapterId end if a._tb and a._tb.copyChapterId
then copyInfoDataController:checkChapterDataReady(a._tb.copyChapterId,b,a)end end)end function playTheSameTime(a)local b
=TouchGroup:create()local c=a:createLayer1()a.lay_bg=CCLayerColor:create(ccc4(0,0,0,1*255),g.config.designSize.width+500,
g.config.designSize.height+1500)a.lay_bg:setPosition(ccp(-100,-500))a.lay_bg:setAnchorPoint(ccp(0,0))a.lay_bg:setColor(
ccc3(0,0,0))c:addNode(a.lay_bg)b:addWidget(c)g.layerManager.guideLayer:addChild(b)b:setTouchPriority(-9999)local d=a:createLable()
d:setPosition(ccp(250,350))d:setAnchorPoint(ccp(0,0))c:addChild(d)local function e()end a._lbl_dingwei_des=
LabelTyperDecorate:new()a._lbl_dingwei_des:regLabel(d,e,3)a._lbl_dingwei_des:setText(lang("the_same_time"))UIEffectUtil:delayDoCallback(
c,80,function()c:removeFromParentAndCleanup(true)b:removeFromParentAndCleanup(true)end)end function chapterChangeHandle(
a,b)local c=b.data local function d()a:_refreshData(c.newChapterId)local b,d=a:_getRoadJumpPercent()a:_jumpToPercentBothDirection(
b,d)a:updateButtonNext()a:updateButtonLast()end copyInfoDataController:checkChapterDataReady(c.newChapterId,d)end
function oneKeyPassHandle(a,b)local c=b.data local function d()a:_refreshData(c.newChapterId)local b,d=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(b,d)a:updateButtonNext()a:updateButtonLast()end copyInfoDataController:checkChapterDataReadyForce(
c.newChapterId,d,nil)if c.beforeChapterId~=c.newChapterId then copyInfoDataController:resetChapterStatus(c.beforeChapterId,
nil,nil)end end function reOpen(a,args)a._autoCopyInFlight=false a._tb=a:_groupOpenInfoTb(args)if a._tb and a._tb.copyChapterId
then copyProxy.curCopyChapterId=a._tb.copyChapterId end local targetChap=(a._tb and a._tb.copyChapterId)or copyProxy.curCopyChapterId
copyInfoDataController:checkChapterDataReady(targetChap,function()if not a or(tolua and tolua.isnull and tolua.isnull(a))
or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end a._chapters=copyProxy:getChapterIds(
a._copyType,false)a:_refreshData(copyProxy.curCopyChapterId)a:updateButtonNext()a:updateButtonLast()a:_jump2DesCopy()a._tb
=nil a:_scheduleAutoTmCopy(0.25)end,a)end function showPanel(a)super.super.showPanel(a)a._autoCopyInFlight=false a:_refreshAutoTmCopyBtn()
a:_scheduleAutoTmCopy()end function _initAutoTmCopyBtn(a)if a._autoCopyBtn and(not(tolua and tolua.isnull and tolua.isnull(
a._autoCopyBtn)))then a:_refreshAutoTmCopyBtn()return end local adh=require("core.AutoDungeonHelper")a._autoCopyBtn,a._autoCopyLbl,
a._autoCopyRefreshFn=adh.createToggleButton(a._panel,{name="Button_autoCopy",x=368,y=598,width=148,height=32,zOrder=99,
labelOn="Auto PB: BẬT",labelOff="Auto PB: TẮT",getState=function()return g._autoTmCopyEnabled==true end,onToggle=
function(nv)g._autoTmCopyEnabled=nv a._autoCopyInFlight=false if nv then g.alertSuspend:showAlert(
"Đã BẬT Auto Phó Bản TM (Tự mở chương & đánh tiếp)")a:_scheduleAutoTmCopy(0.15)else g.alertSuspend:showAlert(
"Đã TẮT Auto Phó Bản TM")end end})end function _refreshAutoTmCopyBtn(a)if a._autoCopyRefreshFn then a._autoCopyRefreshFn()
end end function _onAutoTmCopySkipDone(a,note)a._autoCopyInFlight=false if not a or(tolua and tolua.isnull and tolua.isnull(
a))or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end local data=note and note.data or{}
if data.retry then a:_scheduleAutoTmCopy(1.0)return end if not data.success then g._autoTmCopyEnabled=false a:_refreshAutoTmCopyBtn()
if not data.stopped then g.alertSuspend:showAlert("Auto PB TM dừng: Khiêu chiến thất bại!")end return end a._chapters=
copyProxy:getChapterIds(a._copyType,false)a:_refreshData(copyProxy.curCopyChapterId)a:updateButtonNext()a:updateButtonLast()
if a._road and a._road:checkHasMotionItem()then local h,v=a:_getRoadJumpPercent()a:_jumpToPercentBothDirection(h,v)a._road:changeHasMotionShowItem()
end a:_scheduleAutoTmCopy(0.2)end function _scheduleAutoTmCopy(a,delay)if not g._autoTmCopyEnabled or a._autoCopyInFlight
then return end if not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end if a._autoCopyScheduled
then return end a._autoCopyScheduled=true g.util:performWithDelay(a._panel,function()a._autoCopyScheduled=false if not g._autoTmCopyEnabled
or a._autoCopyInFlight then return end if not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return
end if not a:isVisible()then return end a:_runAutoTmCopyStep()end,delay or 0.25)end function _autoClaimTmChapterBoxes(a,
chapterId,copys)if copys then for _,cid in ipairs(copys)do local cDto=g.databaseManager_TM.copyReader:getCopyInfoById(
cid)local cInfo=g.mainData_TM.copyData:getCopyInfoDto(cid)if cDto and cDto.boxReward and#cDto.boxReward>0 and g.mainData_TM.copyData:checkCopyIsFighted(
cid)and cInfo and(not cInfo.boxRewardIsGot)then if not g.mainData_TM.bagData:bagIsFullByBagReward(cDto.boxReward)then a._autoCopyInFlight
=true copyProxy:getCopyPointBoxReward(cid,function()if a and(not(tolua and tolua.isnull and tolua.isnull(a)))then a._autoCopyInFlight
=false if a._boxes then a._boxes:resetData(chapterId)end g.moduleManager.close(g.panelNameConst_TM.gainItemListInfoPanel)
a:_scheduleAutoTmCopy(0.15)end end)return true end end end end local chapterInfo=g.mainData_TM.copyData:getChapterInfoDtoById(
chapterId)local chDto=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(chapterId)or a._copyChapterDto if
chapterInfo and chapterInfo.gotRewards and chDto then local starNum=chapterInfo.starNum or 0 for boxIdx=1,3 do local
reqScore=chDto:getScoreByBoxIndex(boxIdx)if reqScore and reqScore>0 and reqScore<=starNum and chapterInfo.gotRewards:getBitValueByIndex(
boxIdx)==0 then a._autoCopyInFlight=true copyProxy:getChapterStarReward(chapterId,boxIdx,function()if a and(not(tolua
and tolua.isnull and tolua.isnull(a)))then a._autoCopyInFlight=false if a._starInfo then a._starInfo:resetData(a._copyChapterDto)
end g.moduleManager.close(g.panelNameConst_TM.gainItemListInfoPanel)a:_scheduleAutoTmCopy(0.15)end end)return true end
end end return false end function _switchAutoTmChapter(a,nextChap)a._autoCopyInFlight=true copyProxy.curCopyChapterId=
nextChap copyInfoDataController:checkChapterDataReady(nextChap,function()if not a or(tolua and tolua.isnull and tolua.isnull(
a))or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end a._autoCopyInFlight=false a._chapters
=copyProxy:getChapterIds(a._copyType,false)a:_refreshData(nextChap)a:updateButtonNext()a:updateButtonLast()local h,v=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(h,v)a:_scheduleAutoTmCopy(0.2)end,a)end function _tmChapterHasPendingWork(a,chapId)local
chInfo=g.mainData_TM.copyData:getChapterInfoDtoById(chapId)if not chInfo then return true end local cids=copyProxy:getCopyIDs(
chapId)or{}for _,cid in ipairs(cids)do if g.mainData_TM.copyData:checkCopyHasOpen(cid)and(not g.mainData_TM.copyData:checkCopyIsFighted(
cid))then return true end local cDto=g.databaseManager_TM.copyReader:getCopyInfoById(cid)local cInfo=g.mainData_TM.copyData:getCopyInfoDto(
cid)if cDto and cDto.boxReward and#cDto.boxReward>0 and g.mainData_TM.copyData:checkCopyIsFighted(cid)and cInfo and(not
cInfo.boxRewardIsGot)and(not g.mainData_TM.bagData:bagIsFullByBagReward(cDto.boxReward))then return true end end local
chDto=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(chapId)if chDto and chInfo.gotRewards then local
sNum=chInfo.starNum or 0 for bIdx=1,3 do local req=chDto:getScoreByBoxIndex(bIdx)if req and req>0 and req<=sNum and
chInfo.gotRewards:getBitValueByIndex(bIdx)==0 then return true end end end return false end function _runAutoTmCopyStep(
a)if not g._autoTmCopyEnabled or a._autoCopyInFlight or not a._copyChapterDto then return end local chapterId=a._copyChapterDto.id
local copys=copyProxy:getCopyIDs(chapterId)if a:_autoClaimTmChapterBoxes(chapterId,copys)then return end local targetId=
nil if copys then for _,cid in ipairs(copys)do if g.mainData_TM.copyData:checkCopyHasOpen(cid)and(not g.mainData_TM.copyData:checkCopyIsFighted(
cid))then targetId=cid break end end end if not targetId then local probeDto=a._copyChapterDto local guard=0 local
blockedLv=nil while probeDto and probeDto.nextChapterId and guard<160 do guard=guard+1 local nxt=probeDto.nextChapterId
if g.mainData_TM.copyData:checkCopyChapterHasOpen(nxt)then local nxtDto=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
nxt)if a:_tmChapterHasPendingWork(nxt)or not(nxtDto and nxtDto.nextChapterId and g.mainData_TM.copyData:checkCopyChapterHasOpen(
nxtDto.nextChapterId))then a:_switchAutoTmChapter(nxt)return end probeDto=nxtDto else local nxtDto=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(
nxt)if nxtDto and nxtDto.level_limit and nxtDto.level_limit>(tonumber(g.mainData_TM.userdata.level)or 0)then blockedLv=
nxtDto.level_limit end break end end g._autoTmCopyEnabled=false a:_refreshAutoTmCopyBtn()if blockedLv then g.alertSuspend:showAlert(
string.format("Auto PB TM dừng: Chương kế cần đạt cấp %d!",blockedLv))else g.alertSuspend:showAlert(
"Auto PB TM: Đã hoàn thành toàn bộ chương & ải đã mở!")end return end local dto=g.databaseManager_TM.copyReader:getCopyInfoById(
targetId)if dto and dto.levelLimit and dto.levelLimit>g.mainData_TM.userdata.level then g._autoTmCopyEnabled=false a:_refreshAutoTmCopyBtn()
g.alertSuspend:showAlert(string.format("Auto PB TM dừng: Cần đạt cấp %d",dto.levelLimit))return end local srvExec=(a._copyChapterDto
and a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_2)and 12 or 6 local needExec=math.max((dto and tonumber(dto.executionSpendSuccess))
or 5,srvExec)local curExec=tonumber(g.mainData_TM.userdata.execution)or 0 if curExec<needExec then g._autoTmCopyEnabled=
false a:_refreshAutoTmCopyBtn()g.alertSuspend:showAlert("Auto PB TM dừng: Hết thể lực!")return end if not copyProxy:checkFightByIdCondition(
targetId)then g._autoTmCopyEnabled=false a:_refreshAutoTmCopyBtn()return end a._autoCopyInFlight=true copyProxy:fightById(
targetId,nil,true,true)end end)_R("game/game_TM/modules_TM/copy/copyPanel/CopyPanelBtnAdapter",function(...)module(...,
seeall("lib.Class"),_PS)CopyConsts=_RT"copy.CopyConsts"ActGrowUpCopyBtn=_RM"activity.actGrowUp.ActGrowUpCopyBtn"
SteryShopOpenBtn=_RM"shop.steryShop.steryOpen.SteryShopOpenBtn"copyProxy=_RT("copy.CopyProxy"):ins()POS_CONST={x=1189,y=
51,diff=110,}function regLayout(a,b)a._panel=b a._bossBgImg=a._panel:getUIByName("Image_bossBg")a._panjunBgImg=a._panel:getUIByName(
"Image_panjunBg")a._jiaofeiBgImg=a._panel:getUIByName("Image_jiaofeiBg")a._jiaofeiImg=a._panel:getUIByName(
"Image_jiaofei")a._panjunPnl=a._panel:getUIByName("Panel_panjun")a._panjunLab=a._panel:getUIByName("Label_panjun")a._jiaofeiLab
=a._panel:getUIByName("Label_jiaofei")a._topPan=a._panel:getUIByName("Panel_top")g.util.addLabelStroke(a._panel:getUIByName(
"Label_boss"),ccc3(00,00,00))g.util.addLabelStroke(a._panjunLab,ccc3(00,00,00))g.util.addLabelStroke(a._jiaofeiLab,ccc3(
00,00,00))a:_initActGrowUpBtn()a:_initSteryShopBtn()end _B(_M,"_initSteryShopBtn",2,"_initActGrowUpBtn",2)function
refreshBtnStaus(a,b)a._copyChapterDto=b a._lastBtnX=1080 end _B(_M,"_positionJumpIcon",8309,"_flyToFixPos",5967)_BT(_M,
"dispose",5551)end)_R("game/game_TM/modules_TM/copy/copyPanel/CopyPointBoxItem",function(...)module(...,_SU"BaseUI",_PS)
proxy=_RT("copy.CopyProxy"):ins()CopyNote=_RC"CopyNote"_B(_M,"ctor",6795,"_initBoxArmature",7361,"_createEvents",2602,
"_createTabSound",1922)function _boxHandler(a)g.moduleManager.open(g.panelNameConst_TM.copyPointBoxRewardPanel,{copyId=a._copyId,
cb=function()a:_refreshLayout()end})end function _refreshLayout(a)a._boxArmaturePanel:setVisible(false)a._boxBtn:setVisible(
true)a._shadowImg:setVisible(true)if proxy:getCopyPointBoxRewardIsGot(a._copyId)then a._boxBtn:loadTextureNormal(string.format(
"%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_open"))a:_clearArmatureByIndex(1)else if proxy:getCopyStarNum(a._copyId)
>0 then a._boxArmaturePanel:setVisible(true)a._boxBtn:setVisible(false)a._shadowImg:setVisible(false)else a._boxBtn:loadTextureNormal(
string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_close"))a:_clearArmatureByIndex(1)end end end _B(
_M,"_clearArmatureByIndex",4800)function setData(a,b)a._copyId=b a:_refreshLayout()end _B(_M,"createInstance",239,
"dispose",224)end)_R("game/game_TM/modules_TM/copy/copyPanel/CopyPointBoxRewardPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell=_RT"copy.common.DropItemCell"
proxy=_RT("copy.CopyProxy"):ins()_BT(_M,"ctor",5340)_B(_M,"showFinished",2,"_refreshLayout",8051,"_setItemContainerData",
7517,"_initItemContainer",2289,"_initLayout",8205,"_createEvents",2611,"_createTabSound",1933)function _getRewardHandler(
a)proxy:getCopyPointBoxReward(a._dto.id,function()a:_refreshLayout()if a._gotRewardCb then a._gotRewardCb()end a:close()
end)end _B(_M,"addNoter",2,"removeNoter",2,"clear",2)_BT(_M,"getName",389)end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyPointItem",function(...)module(...,_SM"copy.copyPanel.CopyPointItem",_PS)
super=super.super proxy=_RT("copy.CopyProxy"):ins()CopyProxy=_RT"copy.CopyProxy"CopyDialog=_RT"copy.common.CopyDialog"_B(
_M,"addNoter",2,"removeNoter",2,"updateGuide",2)function _initLayout(a)a._jsonUI=g.baseJsonUI:new(
"UI_timeMachine_cuplicate_judian")a:addChild(a._jsonUI)a._nameLbl=a._jsonUI:getUIByName("Label_name")g.util.addLabelStroke(
a._nameLbl)a._headPanel=a._jsonUI:getUIByName("Panel_army")a._headImg=ImageView:create()a._headPanel:addChild(a._headImg)
a._swordPanel=a._jsonUI:getUIByName("Panel_sword")a._starPanel=a._jsonUI:getUIByName("Panel_star")a._image_shadow=a._jsonUI:getUIByName(
"Image_shadow")a.lb_combat_num=a._jsonUI:getUIByName("Label_combat_num")a._headImg:setTouchEnabled(true)a._headImg:addTouchEventListener(
function(b,c)if c==TOUCH_EVENT_BEGAN then a:_runHeadClickAction()elseif c==TOUCH_EVENT_ENDED then if a._dto.levelLimit>g.mainData_TM.userdata.level
then g.alertSuspend:showAlert(string.format(lang("shen_60"),a._dto.levelLimit))return end a:_runHeadNormalAction()a:_backupFragmentPos()
if a._proxy:isFirstFight(a._copyId)and a._dto.dialogPrefight then if not a._proxy:checkFightByIdCondition(a._copyId)then
return end local function d()a._proxy:fightById(a._copyId,nil,true,true)end if a:checkOneKeyPass()then local function e()
a._proxy:oneKeyPass()end local f={cancelCb=d,sureCb=e,tip1=lang("translate_4427"),tip2=lang("translate_4428"),spendNum=0,
title=lang("friend_20"),cancelBtnText=lang("ui_474"),sureBtnText=lang("translate_4429")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,
f)else d()end else g.moduleManager.open(g.panelNameConst_TM.copyInfo,{copyId=a._copyId})end elseif c==TOUCH_EVENT_CANCELED
then a:_runHeadNormalAction()end end)end function setData(a,b)a:_showNodes(false)a._copyId=b a._dto=g.databaseManager_TM.copyReader:getCopyInfoById(
b)a:_initFragmantLayout()a._nameLbl:setText(a._dto.name)local _lblCombatTitle=a._jsonUI and(UIHelper:seekWidgetByName(a._jsonUI,
"Label_combat")or UIHelper:seekWidgetByName(a._jsonUI,"Label_combat_des"))if _lblCombatTitle and _lblCombatTitle.setText
then _lblCombatTitle:setAnchorPoint(ccp(0.5,0.5))_lblCombatTitle:setPositionX(0)_lblCombatTitle:setFontSize(16)
_lblCombatTitle:setText(string.format("LC: %s",tostring(a._dto.combat or 0)))a.lb_combat_num:setText("")a.lb_combat_num:setVisible(
false)else a.lb_combat_num:setText(tostring(a._dto.combat or 0))end a._headHeight=0 a._headScale=1 if a._dto.icon and a._dto.icon
~=""then a:_refreshHead()end a:_refreshStarLbl()if a._dto.stronghType==3 then a._nameLbl:setColor(ccc3(0xD7,0x38,0xEE))
elseif a._dto.stronghType==2 then a._nameLbl:setColor(ccc3(0x25,0xa5,0xEF))else a._nameLbl:setColor(ccc3(0xFF,0xFC,0xED))
end local c=a._headHeight+a._headImg:getPositionY()+40 a._nameLbl:setPositionY(c)a._starPanel:setPositionY(c+15)a._swordPanel:setPositionY(
a._nameLbl:getPositionY()+80)a:_headImageRunAction()end function dispose(a)a:_clearFragmentRes()g.assetManager:removeRes(
"common/fubenrenchuxianTX")a:_clearCopyDialog()a:_clearSwordArmature()a._headImg:stopAllActions()a._jsonUI=nil a:removeNoter()
super.dispose(a)end function checkOneKeyPass(a)local b=g.databaseManager_TM.copyReader:getCopyInfoById(a._copyId)local c=b.combat
or 0 local d=g.mainData_TM.heroFormationData:getFc()local e=g.databaseManager_TM.currentConfigReader:getOneKeyPassPer(1)/10000
if d>c*(1+e)and not g.mainData_TM.copyData:checkCopyIsFighted(a._copyId)then return true end return false end end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyRoadSprite",function(...)module(...,_SM"copy.copyPanel.CopyRoadSprite",_PS)
CopyPointItem=_RT"copy.copyPanel.CopyPointItem"CopyProxy=_RT"copy.CopyProxy"end)_R(
"game/game_TM/modules_TM/copy/copyPanel/CopyStarInfo",function()return function(...)module(...,seeall("lib.Class"),_PS)
proxy=_RT("copy.CopyProxy"):ins()CopyConsts=_RT"copy.CopyConsts"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
UIEffectUtil=_RU"UIEffectUtil"local _gotStarNumLbl=nil local _totalStarNumLbl=nil local _starNumLbl1=nil local
_starNumLbl2=nil local _starNumLbl3=nil local _boxBtn1=nil local _boxBtn2=nil local _boxBtn3=nil local _panel1=nil local
_panel2=nil local _panel3=nil local _chapterDto=nil local _scorePro=nil _B(_M,"new",544)function regInfo(a,b)a._template
=b a._gotStarNumLbl=b:getUIByName("Label_starNow")a._totalStarNumLbl=b:getUIByName("Label_starTotal")a._gotStarImg=b:getUIByName(
"Image_starNow")a._panel1=b:getUIByName("Panel_star1")a._panel2=b:getUIByName("Panel_star2")a._panel3=b:getUIByName(
"Panel_star3")a._starNumLbl1=b:getUIByName("Label_star1")a._starNumLbl2=b:getUIByName("Label_star2")a._starNumLbl3=b:getUIByName(
"Label_star3")a._boxBtn1=b:getUIByName("Button_box1")a._boxBtn2=b:getUIByName("Button_box2")a._boxBtn3=b:getUIByName(
"Button_box3")a._star1=b:getUIByName("Image_star1")a._star2=b:getUIByName("Image_star2")a._star3=b:getUIByName(
"Image_star3")a._scorePro=ProgressBarWithUI:new(b:getUIByName("ProgressBar_bar16"))g.util.addLabelStroke(a._gotStarNumLbl)
g.util.addLabelStroke(a._totalStarNumLbl)g.util.addLabelStroke(a._starNumLbl1)g.util.addLabelStroke(a._starNumLbl2)g.util.addLabelStroke(
a._starNumLbl3)local function c(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
end if c~=TOUCH_EVENT_ENDED then return end if b==a._boxBtn1 then a:_getRewardHandler(1)elseif b==a._boxBtn2 then a:_getRewardHandler(
2)else a:_getRewardHandler(3)end end a._boxBtn1:addTouchEventListener(c)a._boxBtn2:addTouchEventListener(c)a._boxBtn3:addTouchEventListener(
c)regNotification(CopyConsts.COPY_GOT_BOX_REWARD,a.refreshDynamicData,a)end _B(_M,"resetData",8434,
"_clearArmatureByIndex",6547,"refreshDynamicData",5748)_BT(_M,"_getRewardHandler",4806)function dispose(a)
removeNotification(CopyConsts.COPY_GOT_BOX_REWARD,a)for b=1,3 do a:_clearArmatureByIndex(b)end end _B(_M,
"checkIsGotBoxReward",2998)end end,true)_R("game/game_TM/modules_TM/copy/copyPanel/CopyTowerOneKeySprite",function(...)
module(...,seeall("game.game_TM.modules_TM.copy.copyPanel.BaseCopyOneKeySprite"),_PS)_B(_M,"setData",2013,"_hasDrop",
1588)function _rewardTitleCellMotion(a)a:_createStarNumTipsLabel(460)a._rewardTitleCell=a.CopyAccountTitleCell:new()a:addChild(
a._rewardTitleCell)a._rewardTitleCell:setData(a._dto.isFirstReward and 3 or 2)local b=a:_hasDrop()and 370 or 290 a:_slideInNode(
a._rewardTitleCell,400,b,0,function()a:_itemMotion()end)end function _rewardMotion(a)a._rewardPanel=Layout:create()a:addChild(
a._rewardPanel)for b,c in ipairs(a._dto.resource)do local d=a.CopyAccountCell:new()d:setData(c[1],c[3])d:setPositionX((b
-1)*150)a._rewardPanel:addChild(d)end local e=a:_hasDrop()and 305 or 225 a:_slideInNode(a._rewardPanel,400,e,5)end
function _expProMotion(a)a:_runExpProCell(198,function()a:_itemMotion()end)end function _itemMotion(a)if a:_hasDrop()
then a._itemCell=a.CopyAccountTitleCell:new()a:addChild(a._itemCell)a._itemCell:setData(1)a:_slideInNode(a._itemCell,400,
200,0,function()a:_allMotionEnd()end,true)else a:_allMotionEnd()end end function playAllActionEnd(a)a:_allMotionEnd()end
function createLabel(a)if not g.mainData.activityBackData:isBackOpen()then return end a.label=Label:create()a.label:setFontSize(
24)a.label:setPosition(ccp(450,16))a.label:setColor(ccc3(g.qualityColourConst.getColourByQualityId(6)))a._rewardPanel:addChild(
a.label)a.label:setText(g.mainData.activityBackData:getBackPrivilegeDesById(g.activityBackConst.ACTIVITY_BACK_2))g.util.addLabelStroke(
a.label,ccc3(0x5c,0x33,0x20))end end)_R("game/game_TM/modules_TM/copy/copySelectPanel/CopySelectPanel",function(...)
module(...,_SM"copy.copySelectPanel.CopySelectPanel",_PS)_M=getfenv(1)CopyConsts=_RT"copy.CopyConsts"
NormalCopySelectSprite=_RT"copy.copySelectPanel.NormalCopySelectSprite"DailyCopySelectSprite=_RT
"copy.copySelectPanel.DailyCopySelectSprite"CopyNote=require("game.game_TM.consts_TM.CopyNote")_copyProxy=_RT(
"copy.CopyProxy"):ins()function ctor(a,b,c)g.assetManager:loadRes(LINE_ARMATURE_1)g.assetManager:loadRes(LINE_ARMATURE_2)
g.assetManager:loadRes(LINE_ARMATURE_3)g.assetManager:loadRes(LINE_ARMATURE_4)g.assetManager:loadRes(LINE_ARMATURE_5)g.assetManager:loadRes(
CHAPTER_ARMATURE_1)g.assetManager:loadRes(CHAPTER_ARMATURE_2)g.assetManager:loadRes(CHAPTER_ARMATURE_3)g.assetManager:loadRes(
CHAPTER_ARMATURE_4)g.assetManager:loadRes(CHAPTER_ARMATURE_5)g.assetManager:loadRes(CHAPTER_ARMATURE_6)g.assetManager:loadRes(
CHAPTER_ARMATURE_7)g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)g.assetManager:loadRes(string.format("%s%s",
CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,
CHAPTER_FRESHER_REWARD_DOWN_TX))g.assetManager:loadRes(POINT_ARMATURE)g.assetManager:addSpriteFrameByName("UI_cuplicate")
a._args=c a._lastBtn=nil a._selectSp=nil a._selectSpContainer=nil super.super.ctor(a)g.mainData_TM.userdata:bindSetter(
"level",a._levelChange,a)end function showFinished(a)_copyProxy:checkDataAvialable(function()if tolua.isnull(a)then
return end a:_initLayout()a:_jumpToShow()end)end function _initLayout(a)g.stat.sendStat(g.pointConst.POINT_COPYSELECT)
sendNotification(g.noteConst_TM.MAIN_UI_VISIBLE,false)a._panel=g.baseJsonUI:new("UI_timeMachine_cuplicate_choose")a:addWidget(
a._panel)a._selectSpContainer=a._panel:getUIByName("Panel_bg")a._btnElite=a._panel:getUIByName("Button_elite")a._btnNormal
=a._panel:getUIByName("Button_normal")a._btnDaily=a._panel:getUIByName("Button_daily")a._btnBack=a._panel:getUIByName(
"Button_back")a._btnRelax=a._panel:getUIByName("Button_relax")a._titleImg=a._panel:getUIByName("Image_titleWord")a._fresherRewardBgImg
=a._panel:getUIByName("Image_boxBg")a._fresherRewardBgImg:setVisible(false)a._boxBtn=a._panel:getUIByName("Button_box")a._jinduLab
=a._panel:getUIByName("Label_jindu")a._jinduProg=a._panel:getUIByName("ProgressBar_jindu")a:addFresherRewardTX()a._tabButtons
=TabButtonList:new()local b={}b[a._btnElite]=function()a:_copyTabsHandler(CopyConsts.COPY_KIND_ELITE)end b[a._btnNormal]
=function()a:_copyTabsHandler(CopyConsts.COPY_KIND_NORMAL)end b[a._btnDaily]=function()a:_copyTabsHandler(CopyConsts.COPY_KIND_DAILY)
end a._tabButtons:setButtons(b)a._tabButtons:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_CLICK)a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createSoundTab())if not hasNotification(CopyConsts.COPY_PROCESS_CHANGE,a)then
regNotification(CopyConsts.COPY_PROCESS_CHANGE,a.addData2RewardImg,a)end if not hasNotification(CopyConsts.COPY_GET_FRESHER_REWARD,
a)then regNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a.addData2RewardImg,a)end a:_initMapAutoTmCopyBtn()a:addNoter()
a:panelReady()end function _findBestAutoTmChapter(a,copyType)local chList=_copyProxy:getChapterIds(copyType,false)or{}if
#chList==0 then return(copyType==CopyConsts.COPY_TYPE_2)and 2001 or 1001 end for _,chid in ipairs(chList)do local chInfo
=g.mainData_TM.copyData:getChapterInfoDtoById(chid)if not chInfo then return chid end if not g.mainData_TM.copyData:checkCopyChapterIsFinished(
chid)then return chid end local chDto=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(chid)if chDto and
chInfo.gotRewards then local sNum=chInfo.starNum or 0 for bIdx=1,3 do local req=chDto:getScoreByBoxIndex(bIdx)if req and
req>0 and req<=sNum and chInfo.gotRewards:getBitValueByIndex(bIdx)==0 then return chid end end end end return chList[#
chList]end function _initMapAutoTmCopyBtn(a)local adh=require("core.AutoDungeonHelper")a._mapAutoBtn,a._mapAutoLbl,a._refreshMapAutoBtn
=adh.createToggleButton(a._panel,{name="Button_autoCopyMap",x=430,y=598,width=156,height=34,zOrder=120,labelOn=
"Auto PB: BẬT",labelOff="Auto PB: TẮT",getState=function()return g._autoTmCopyEnabled==true end,onToggle=function(nv)g._autoTmCopyEnabled
=nv if nv then local ctype=(a._lastTabIndex==CopyConsts.COPY_KIND_ELITE)and CopyConsts.COPY_TYPE_2 or CopyConsts.COPY_TYPE_1
local targetChap=a:_findBestAutoTmChapter(ctype)g.alertSuspend:showAlert(
"Đã BẬT Auto Phó Bản TM — Tự mở chương & đánh tiếp!")g.moduleManager.open(g.panelNameConst_TM.copyPanel,{copyChapterId=
targetChap})else g.alertSuspend:showAlert("Đã TẮT Auto Phó Bản TM")end end})end function _copyTabsHandler(a,b)local c=
true if b~=a._lastTabIndex then c=false if b==CopyConsts.COPY_KIND_NORMAL then a._lastBtn=a._btnNormal a:_initNormalSelectSp({
type=CopyConsts.COPY_TYPE_1})a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_title_putongfuben"))a._fresherRewardBgImg:setVisible(false)elseif b==CopyConsts.COPY_KIND_ELITE then if not
g.mainData_TM.openSwitchData:isAlreadyOpen((g.openSwitchConst_TM and g.openSwitchConst_TM.NODE_21 or g.openSwitchConst.NODE_21),
true)then if a._lastBtn==nil then a._lastBtn=a._btnNormal a:_copyTabsHandler(CopyConsts.COPY_KIND_NORMAL)end a._tabButtons:setDefaultSelect(
a._lastBtn)return else a:_initNormalSelectSp({type=CopyConsts.COPY_TYPE_2})a._lastBtn=a._btnElite a._titleImg:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_jingyingfuben"))end a._fresherRewardBgImg:setVisible(
false)elseif b==CopyConsts.COPY_KIND_DAILY then if not g.mainData_TM.openSwitchData:isAlreadyOpen((g.openSwitchConst_TM
and g.openSwitchConst_TM.NODE_27 or g.openSwitchConst.NODE_27),true)then if a._lastBtn==nil then a._lastBtn=a._btnNormal
a:_copyTabsHandler(CopyConsts.COPY_KIND_NORMAL)end a._tabButtons:setDefaultSelect(a._lastBtn)return else a:_initDailySelectSp()
a._lastBtn=a._btnDaily a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_title_richangfuben"))end a._fresherRewardBgImg:setVisible(false)else Logger.showTrace(
"CopySelectPanel._copyTabsHandler没有找到的类型"..b)return end a._lastTabIndex=b if a._mapAutoBtn and not(tolua and tolua.isnull
and tolua.isnull(a._mapAutoBtn))then a._mapAutoBtn:setVisible(b~=CopyConsts.COPY_KIND_DAILY)if a._refreshMapAutoBtn then
a._refreshMapAutoBtn()end end end local d=function()sendNotification(g.noteConst_TM.NOTE_ENTER_COPY_SELECT_ARM)end if a._openChapterInfo
then local e=a._openChapterInfo a._openChapterInfo=nil a._normalSp:runOpenChapterMotion(e,d)else if c then d()else g.moduleManager.open(
g.panelNameConst_TM.copyEnterPanel,{kind=a._lastTabIndex,cb=d})end end end _B(_M,"_createSoundTab",1920,
"_createEventTab",2599)function backPanel(a)super.super.backPanel(a)if a._selectSp then a._selectSp:recheckData()end end
function hidePanel(a)super.super.hidePanel(a)end function clear(a)g.mainData_TM.userdata:unbindSetter("level",a)
sendNotification(g.noteConst_TM.MAIN_UI_VISIBLE,true)a._lastTabIndex=nil a:_clearSp()g.assetManager:removeRes(
LINE_ARMATURE_1)g.assetManager:removeRes(LINE_ARMATURE_2)g.assetManager:removeRes(LINE_ARMATURE_3)g.assetManager:removeRes(
LINE_ARMATURE_4)g.assetManager:removeRes(LINE_ARMATURE_5)g.assetManager:removeRes(CHAPTER_ARMATURE_1)g.assetManager:removeRes(
CHAPTER_ARMATURE_2)g.assetManager:removeRes(CHAPTER_ARMATURE_3)g.assetManager:removeRes(CHAPTER_ARMATURE_4)g.assetManager:removeRes(
CHAPTER_ARMATURE_5)g.assetManager:removeRes(CHAPTER_ARMATURE_6)g.assetManager:removeRes(CHAPTER_ARMATURE_7)g.assetManager:removeRes(
COPY_SWORD_ARMATURE_URL)g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))g.assetManager:removeRes(
string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))g.assetManager:removeRes(POINT_ARMATURE)g.assetManager:removeSpriteFrameByName(
"UI_cuplicate")if hasNotification(CopyConsts.COPY_PROCESS_CHANGE,a)then removeNotification(CopyConsts.COPY_PROCESS_CHANGE,
a)end if hasNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a)then removeNotification(CopyConsts.COPY_GET_FRESHER_REWARD,
a)end if hasNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)then removeNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,
a)end if hasNotification(g.noteConst_TM.NOTE_MULTIPLEFUNDS_UPDATE,a)then removeNotification(g.noteConst_TM.NOTE_MULTIPLEFUNDS_UPDATE,
a)end sendNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst_TM.MAIN_MENU_TM_DAILY_COPY})
sendNotification(g.noteConst_TM.DAILY_COPY_LEVEL_PANEL)a:removeNoter()end function addNoter(a)if not hasNotification(g.noteConst_TM.NOTE_COPY_SELECT_MOVE_ENABLE,
a)then regNotification(g.noteConst_TM.NOTE_COPY_SELECT_MOVE_ENABLE,a.setListViewMoveEnable,a)end if not hasNotification(
CopyNote.COPY_TM_COPY_ONEKEY_PASS,a)then regNotification(CopyNote.COPY_TM_COPY_ONEKEY_PASS,a.oneSweepHandle,a)end end
function removeNoter(a)if hasNotification(g.noteConst_TM.NOTE_COPY_SELECT_MOVE_ENABLE,a)then removeNotification(g.noteConst_TM.NOTE_COPY_SELECT_MOVE_ENABLE,
a)end if hasNotification(CopyNote.COPY_TM_COPY_ONEKEY_PASS,a)then removeNotification(CopyNote.COPY_TM_COPY_ONEKEY_PASS,a)
end if hasNotification(CopyNote.COPY_PANEL_CLOSE,a)then removeNotification(CopyNote.COPY_PANEL_CLOSE,a)end end function
oneSweepHandle(a)a:_initNormalSelectSp({type=CopyConsts.COPY_TYPE_1})end end)_R(
"game/game_TM/modules_TM/copy/copySelectPanel/DailyCopySelectSprite",function(...)module(...,_SM
"copy.copySelectPanel.DailyCopySelectSprite",_PS)super=super.super _M=getfenv(1)ListItem=_RT
"copy.dailyCopy.DailyCopySelectListItem"DailyCopyListItem=_RT"copy.dailyCopy.DailyCopyListItem"proxy=_RT(
"copy.dailyCopy.DailyCopyProxy"):ins()ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"CopyNote=require(
"game.game_TM.consts_TM.CopyNote")function ctor(a,b)super.ctor(a,b)g.assetManager:loadRes(DAILY_COPY_OPEN_ARMATURE)a._options
=b a.btnTouchTag=false a._layout=g.baseJsonUI:new("UI_timeMachine_cuplicate_dailyMenu")a._layout:addEvent(a:createTabEvent())
a:addChild(a._layout)a:initButtonOneKeySweep()g.mainData_TM.dailyCopyData:checkAllDailyCopyData(function()local b=proxy:getAllDailyCopyDto()
proxy:checkDataAvialable(function()g.mainData_TM.dailyCopyData:getDataFromServer(b[1].id,a.firstDataCb,a)end)end)end
function _initLayout(a)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(a._layout:getUIByName(
"Button_left_menu"),a._layout:getUIByName("Button_right_menu"),nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)a._chapterAdapter
=ListViewWithPageNavigatorAdapter:new()a._chapterAdapter:regInfo(a._layout:getUIByName("ListView_menu"),a._pageNavigator,
5,ListItem,125,15)a._listPanel=a._layout:getUIByName("Panel_list")a._dailyCopyListItemAdapter=BaseRotateList:new(a._options.priority,{
240,125,568,568})a._listPanel:addChild(a._dailyCopyListItemAdapter)a._dailyCopyListItemAdapter:regUI(DailyCopyListItem,
70,400,130)a._dailyCopyListItemAdapter:setScrollingScale(0.1,1)a._dailyCopyListItemAdapter:setScrollingReSpeed(10)a._dailyCopyListItemAdapter:setScrollingMoveMultipleAngle(
true)a._dailyCopyListItemAdapter:setVisibleAngle(65,65,70,70)a._lb_cur_des=a._layout:getUIByName("Label_now")a._lb_next_des
=a._layout:getUIByName("Label_next")end function recheckData(a)proxy:checkHasNewPass(function(b)if a.backPanel then a:backPanel(
not b)end end)end end)_R("game/game_TM/modules_TM/copy/copySweep/CopySweepItem",function(...)module(...,_SU
"BaseListViewCell",_PS)proxy=_RT("copy.CopyProxy"):ins()ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RT"copy.common.DropItemCell_sweep"_B(_M,"ctor",7115)function setData(
a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(
a,b,c)a._curIndex=c local d=g.databaseManager_TM.copyReader:getCopyInfoById(proxy.curCopyId)local e=(d and d.exp_1_hero
or 0)a._expNumLbl:setText(tostring(e))a._timesLbl:setText(string.format(lang"shen_63",tostring(c)))local f,h=proxy:groupDrops(
b)a._noDropLbl:setVisible(#f==0)a._listViewAdapter:resetData(f)a._copperNumLbl:setText(tostring(h or 0))local i=a._listViewAdapter:getShowAllCell()
for j,k in ipairs(i or{})do local l=k and k:getItemContainer()if l then l:setVisible(true)l:stopAllActions()end end end
_B(_M,"showMotion",558,"dispose",224)pcall(function()require("packs.init").once(DropItemCell_sweep,"hook_FastIconReuse",
function()function DropItemCell_sweep.initLayout(a)if a._itemContainer and not a._keepCachedIcon then a._itemContainer:removeAllChildrenWithCleanup(
true)a._cachedIcon=nil a._cachedType=nil a._cachedId=nil end end function DropItemCell_sweep.setData(a,b,c)if type(b)==
"table"and a._cachedIcon and not tolua.isnull(a._cachedIcon)and a._cachedType==b[1]and a._cachedId==b[2]then if a._cachedIcon.updateNums
then a._cachedIcon:updateNums(b[3]or 1)end a._cachedIcon:setVisible(true)a.data=b a.index=c return end a._keepCachedIcon
=false a:initLayout()local d=g.priceIconFactory_TM:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a._itemContainer:addChild(d)d:setAnchorPoint(ccp(.5,.5))a._cachedIcon=d
a._cachedType=type(b)=="table"and b[1]or nil a._cachedId=type(b)=="table"and b[2]or nil a._keepCachedIcon=true a.data=b
a.index=c end end)end)_B(_M,"clearData",2342)end)_R("game/game_TM/modules_TM/copy/copySweep/CopySweepItem_total",
function(...)module(...,_SU"BaseListViewCell",_PS)proxy=_RT("copy.CopyProxy"):ins()ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RT"copy.common.DropItemCell_sweep"_B(_M,"ctor",7282,"showMotion",558,
"dispose",224,"clearData",2337)function setData(a,b,c)if a._lastDataRef==b and b~=nil then return end a._lastDataRef=b
super.setData(a,b,c)local d=(type(b)=="table"and b.data)or b or{}local e=string.find(_NAME or"","game_TM",1,true)~=nil
local f=e and(g.databaseManager_TM or g.databaseManager)or g.databaseManager local h=d.copyId or(proxy and proxy.curCopyId)
local i=(h and f and f.copyReader and f.copyReader:getCopyInfoById(h))or nil local j=tonumber(i and i.exp_1_hero)or 0
local k=e and 1 or(tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.level)or 1)local l=j*k*(tonumber(
d.totalNum)or 0)a._expNumLbl:setText(tostring(l))local m,n=proxy:groupDrops(d)m=type(m)=="table"and m or{}a._noDropLbl:setVisible(
#m==0)a._listViewAdapter:resetData(m)a._copperNumLbl:setText(tostring(n or 0))if a._bgImg then a._bgImg:stopAllActions()
a._bgImg:setOpacity(255)a._bgImg:setVisible(true)end local o=a._listViewAdapter:getShowAllCell()for p,q in ipairs(o or{})
do local r=q and q:getItemContainer()if r then r:setVisible(true)r:stopAllActions()end end end end)_R(
"game/game_TM/modules_TM/copy/copySweep/CopySweepPanel",function(...)module(...,_SM"copy.copySweep.CopySweepPanel",_PS)
super=super.super _M=getfenv(1)CopySweepItem=_RT"copy.copySweep.CopySweepItem"CopySweepItem_total=_RT
"copy.copySweep.CopySweepItem_total"CopyProxy=_RT"copy.CopyProxy"function ctor(a,b,c)g.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(
wupinhuode_huodejiangli_down1)a._proxy=CopyProxy:ins()super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a._panel=nil a._needAddNum=c.needAddNum a._isSweepAll=c.isSweepAll a._data=
c.data a._copyId=c.copyId a:_initLayout()a:setBlackBg()a:addNoter()end function _recircleTimer(a)a:_clearTimer()if a._pauseSweep
then return end local b=function()if a._needAddNum==nil then a._needAddNum=0 end if a._needAddNum>0 then local b=0.1 if
a._isSweepAll then b=0.1 end a:_reSweep()else if a._sweepEnd then a:_sweepEnd()end end if not(a and a.setVisible)then
return end a:setVisible(true)end a:setVisible(false)b()end function clear(a)g.assetManager:removeRes(TX_URL1)g.assetManager:removeRes(
wupinhuode_huodejiangli_down1)a:removeNoter()a._proxy:breakSweepCb()a:_clearTimer()if a._listViewAdapter then a._listViewAdapter:dispose()
end a._listViewAdapter=nil a._panel=nil super.clear(a)end end)_R("game/game_TM/modules_TM/copy/dailyCopy/DailyCopyProxy",
function()return function(...)module(...,_SM"copy.dailyCopy.DailyCopyProxy",_PS)_M=getfenv(1)local _BaseProxy_TM=require(
"core.BaseProxy_TM")_getMainData=_BaseProxy_TM._getMainData _getDatabaseManager=_BaseProxy_TM._getDatabaseManager
_getNetwork=_BaseProxy_TM._getNetwork _getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData _B(_M,"ins",3539)function
checkCanOneKeySweep(a,b)local c=g.databaseManager_TM.currentConfigReader:getConfig()["dailycopy_oneKeySweep_lv"]local d,
e=c[1],c[2]if(g.mainData_TM.userdata.level<d)then if not b then g.alertSuspend:showAlert(string.format(lang(
"translate_4302"),d,e))end return end if g.mainData_TM.bagData:checkBagIsFull()then if not b then g.alertSuspend:showAlert(
lang("translate_1523"))end return end local f=0 local h=a:getAllDailyCopyDto()for i,j in ipairs(h)do if a:checkHasOnWeekDay(
j.openDays)then if g.mainData_TM.dailyCopyData:checkCopyPointHasPass(j.id,j.copyIds[1])then f=f+a:getLastNumById(j.id)
end end end if(f==0)then if not b then g.alertSuspend:showAlert(lang("translate_1787"))end return end return true end
function sendOneKeySweep(a,b)g.network:sendMsg("tmCopyDaily.oneKeySweep",function(c)a:onOneKeySweep(c,b)end,{})end
function _fightCb(a,b,c,d,e,f,h,i)fightProxy:clearData()fightProxy:setFightData(c)a:_reduceFightFailedSpend(b.id)local
function j(c,i,j)g.network:sendMsg(g.netConst_TM.CS_DAILY_COPY_PASS,function(g)a:_fightSuccess(g,b,d,c,e,f,h,j)end,{b.id,
e,i})end local k=g.databaseManager_TM.dailyCopyReader:getDailyCopyPointDto(e)local l=g.databaseManager_TM.copyReader:getCopyInfoById(
k.copyId)local m=l._fightInfo local n=l.attackControls fightProxy:setFightBaseData({bgPic=m.pic,bgSound=m.music,
appearance_type=m.appearance_type,dialog=m.dialog,fightCondition=m.judge,isJump=i,isShowBarrageBtn=false,
isTimeMachineAtt=true})fightProxy:setFightOperateType(n)g.battleManager_TM:creatFight(g.fightConst.COPY_DAILY,{dto=b,
index=d,copyId=k.copyId,successCb=j,isJump=i})end function _dealPetBookCopperRate(a,b)local c=1 local d={}for e,f in
ipairs(b)do if f[1]==g.priceTypeConst.COPPER then d[e]={f[1],f[2],f[3]*c}else d[e]={f[1],f[2],f[3]}end end return d end
function getRewardAddPercent(a,b)local c=0 local d=0 local e=0 if d>0 then c=d+e else c=e+1 end local f={}if c>0 then
for g,h in ipairs(b)do f[g]={h[1],h[2],math.floor(h[3]*c)}end else f=b end return f end end end,true)_R(
"game/game_TM/modules_TM/copy/dailyCopy/DailyCopySweepPanel",function(...)module(...,_SM
"copy.dailyCopy.DailyCopySweepPanel",_PS)end)_R("game/game_TM/modules_TM/copy/dailyCopy/DailyCopyPanel",function(...)
module(...,seeall("ui.BasePanel"),package.seeall)ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")
ListItem=require("game.game_TM.modules_TM.copy.dailyCopy.DailyCopyListItem")proxy=require(
"game.game_TM.modules_TM.copy.dailyCopy.DailyCopyProxy"):ins()function ctor(self,options,args)super.ctor(self,options)if
type(args)~="table"or not args.dto then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end
return end self._dto=args.dto proxy:checkDataAvialable(function()g.mainData_TM.dailyCopyData:getDataFromServer(self._dto.id,
self._dataReady,self)end)self:setOutSideClose(true)end function _dataReady(self)self:_initLayout()self:_refreshLayout()
end function _initLayout(self)self._layout=g.baseJsonUI:new("UI_cuplicate_select")self:addWidget(self._layout)self._titleLbl
=self._layout:getUIByName("Label_title")self._lessNumLbl=self._layout:getUIByName("Label_times")self._listView=self._layout:getUIByName(
"ListView_show")self._listViewAdapter=ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self._listView,
ListItem,139)self._buyBtn=self._layout:getUIByName("Button_add")local temp=self._layout:getUIByName("Label_tips")temp:setText(
lang("shen_73"))self._layout:addEvent(self:_createEvents())end function _createEvents(self)local tb={}tb["Button_add"]=
function()self:_buyFightNum()end return tb end function _buyFightNum(self)g.mainData_TM.dailyCopyData:buyFightNum(self._dto,
self._refreshLayout,self)end function _refreshLayout(self)local tb={}for i=1,#self._dto.copyIds do tb[i]={dto=self._dto,
index=i}end self._listViewAdapter:resetData(tb)self._titleLbl:setText(self._dto.name)self._lessNumLbl:setText(string.format(
"%d/%d",proxy:getLastNumById(self._dto.id),self._dto.maxNum))self._buyBtn:setVisible(self._dto.maxBoughtNumVipKey~="")
end function backPanel(self)super.backPanel(self)self:_refreshLayout()end function clear(self)end function getName(self)
return g.panelNameConst_TM.dailyCopyPanel end end)_R("game/game_TM/modules_TM/copy/dailyCopy/DailyCopySelectPanel",
function(...)module(...,seeall("ui.BasePanel"),package.seeall)ListViewWithPageNavigatorAdapter=require(
"ui.listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter")ListItem=require(
"game.game_TM.modules_TM.copy.dailyCopy.DailyCopySelectListItem")PageNavigator=require("ui.PageNavigatorUI")proxy=
require("game.game_TM.modules_TM.copy.dailyCopy.DailyCopyProxy"):ins()ResourcesFreeCombineUI=require(
"game.game_TM.modules_TM.uiModule.ResourcesFreeCombineUI")CopyNote=require("game.game_TM.consts_TM.CopyNote")function
ctor(self,options,args)super.ctor(self,options)g.mainData_TM.dailyCopyData:checkAllDailyCopyData(function()self:_initLayout()
self:_resetData()self:addNoter()end)end function addNoter(self)if not hasNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,
self)then regNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,self._redPointChange,self)end end function removeNoter(
self)if hasNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,self)then removeNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,
self)end end function _redPointChange(self)self:_resetData()end function _initLayout(self)self._layout=g.baseJsonUI:new(
"UI_timeMachine_cuplicate_dailyMenu")self:addWidget(self._layout)self._pageNavigator=PageNavigator:new()local btnL=self._layout:getWidgetByName(
"Button_left_menu")or self._layout:getWidgetByName("Button_left")local btnR=self._layout:getWidgetByName(
"Button_right_menu")or self._layout:getWidgetByName("Button_right")local lv=self._layout:getWidgetByName("ListView_menu")
or self._layout:getWidgetByName("ListView_show")self._pageNavigator:regUI(btnL,btnR)self._chapterAdapter=
ListViewWithPageNavigatorAdapter:new()self._chapterAdapter:regInfo(lv,self._pageNavigator,4,ListItem,215,30)self._layout:addEvent(
self:_createEvents())self._lb_cur_des=self._layout:getUIByName("Label_now")self._lb_next_des=self._layout:getUIByName(
"Label_next")self:_initResourcesUI()end function _initResourcesUI(self)self._resourcesUI=ResourcesFreeCombineUI:new()
self:addChild(self._resourcesUI)self._resourcesUI:regInfo()end function _resetData(self)local dtos=proxy:getAllDailyCopyDto()
self._chapterAdapter:refreshData(dtos)end function _createEvents(self)local tb={}if self._layout and self._layout:getWidgetByName(
"Button_exit")then tb["Button_exit"]=function()self:close()end end return tb end function backPanel(self)super.backPanel(
self)self:_resetData()if self._resourcesUI then self._resourcesUI:backShow()end end function clear(self)if self._resourcesUI
then self._resourcesUI:dispose()self._resourcesUI=nil end if self._chapterAdapter then self._chapterAdapter:dispose()
self._chapterAdapter=nil end self:removeNoter()end function getName(self)return g.panelNameConst_TM.dailyCopySelectPanel
end end)
