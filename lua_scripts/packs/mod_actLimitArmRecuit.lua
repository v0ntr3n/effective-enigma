local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/actLimitArmRecuit/ActArmRecuitIntroductionPanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActArmRecuitDropCell=_RM
"actLimitArmRecuit.cell.ActArmRecuitDropCell"function ctor(a)super.ctor(a)a.dbdata=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_LIMIT_ARMRECUIT_CONFIG)if not a.dbdata then a:abortCtor()return end a.db=a.dbdata:getRowById(1)a:initlayout()a:setOutSideClose(a)a:panelReady()end function
initlayout(a)a.panel=g.baseJsonUI:new("UI_armRecuit_introduction")a:addWidget(a.panel)a.ListView_scan=a.panel:getUIByName(
"ListView_content")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_scan,nil,111,10,6,
111,0)a._listViewAdapter:regCellCreater(a.cellDropCreater,a)a._listViewAdapter:resetData(a.db["drop_item"])end function
cellDropCreater(a)local b=a._listViewAdapter:getCellByCellTypeFromPool("dropItem")if b~=nil then return b end b=
ActArmRecuitDropCell:new()b:setCellType("dropItem")return b end function getName(a)return g.panelNameConst.
actArmRecuitIntroductionPanel end _B(_M,"dispose",224)end)_R("game/modules/actLimitArmRecuit/ActArmRecuitPanel",function(...
)module(...,_SU"BasePanel",_PS)BagConsts=_RM"bag.BagConst.BagConsts"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"ActArmRecuitRewardCell=_RM"actLimitArmRecuit.cell.ActArmRecuitRewardCell"ActArmRecuitRankCell
=_RM"actLimitArmRecuit.cell.ActArmRecuitRankCell"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ActArmRecuitProxy=_RM
"actLimitArmRecuit.ActArmRecuitProxy"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"ActArmRecuitScanItemCell=_RM"actLimitArmRecuit.cell.ActArmRecuitScanItemCell"UIEffectUtil=
require"ui.UIEffectUtil"chouzhuangbeiTX_Bg="common/chouzhuangbeiTX_Bg"chouzhuangbeiTX_fengling=
"common/chouzhuangbeiTX_fengling"chouzhuangbeiTX_qihuangdao="common/chouzhuangbeiTX_qihuangdao"chouzhuangbeiTX_tengyunkai=
"common/chouzhuangbeiTX_tengyunkai"chouzhuangbeiTX_wuxiangkui="common/chouzhuangbeiTX_wuxiangkui"baoxiangTX_A_1=
"common/baoxiangTX_A_1"baoxiangTX_A_2="common/baoxiangTX_A_2"function ctor(a)super.ctor(a)a.proxy=ActArmRecuitProxy:ins()a.
proxy:checkDataAvialable(function(...)g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.
ACTIVITY_LIMIT_ARMRECUIT_CONFIG,function()a.proxy:getInfo(function()a:dataReady()end)end)end)a._armature={}a._armature_down={
}g.assetManager:loadRes(baoxiangTX_A_1)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes(chouzhuangbeiTX_Bg)g.
assetManager:loadRes(chouzhuangbeiTX_fengling)g.assetManager:loadRes(chouzhuangbeiTX_qihuangdao)g.assetManager:loadRes(
chouzhuangbeiTX_tengyunkai)g.assetManager:loadRes(chouzhuangbeiTX_wuxiangkui)end function dataReady(a)a.dbdata=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG)a.db=a.dbdata:getRowById(1)a.boxMaxScore=a.db.box_score
[#a.db.box_score]a.buyMax=g.databaseManager.vipReader:getRecuitArmBuyLifeNum(g.mainData.userdata.vip)a:initLayout()a:
initRewardList()a:initRankList()a:setData()a:panelReady()a:initResources()a:initListScan()end _B(_M,"initResources",2898)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_armRecuit_main"a:addWidget(a.panel)a.ListView_rewardList=a.panel:
getUIByName"ListView_reward"a.ListView_rankList=a.panel:getUIByName"ListView_rank"a.ListView_scan=a.panel:getUIByName
"ListView_scan"a.image_arm=a.panel:getUIByName"Image_arm"a.label_time=a.panel:getUIByName"Label_time"a.label_recuitTimes=a.
panel:getUIByName"Label_recuitTimes"a.panel_hide=a.panel:getUIByName"Panel_hide"a.label_close=a.panel:getUIByName
"Label_close"a.button_one=a.panel:getUIByName"Button_one"a.button_ten=a.panel:getUIByName"Button_ten"a.img_gold1=a.panel:
getUIByName"Image_gold1"a.label_buyOne=a.panel:getUIByName"Label_buyOne"a.label_buyTen=a.panel:getUIByName"Label_buyTen"a.
label_leftTime=a.panel:getUIByName"Label_leftTime"a.label_score=a.panel:getUIByName"Label_score"a.label_rank=a.panel:
getUIByName"Label_rank"a.label_score=a.panel:getUIByName"Label_score"a.label_score1=a.panel:getUIByName"Label_jifen"a.
label_tips=a.panel:getUIByName"Label_tips"a.label_tips:setText(string.format(lang"armRecuit_7",a.db.basic_score))for b,c in
ipairs(a.db.box_score)do a["Button_box"..b]=a.panel:getUIByName("Button_box"..b)a["label_box1"..b]=a.panel:getUIByName(
"Label_box"..b)a["label_box1"..b]:setText(c)end a.label_free=a.panel:getUIByName"Label_free"a.progressBar_box=a.panel:
getUIByName"ProgressBar_box"a.Image_zhekou=a.panel:getUIByName"Image_zhekou"a.label_zhekou=a.panel:getUIByName"Label_zhekou"a
.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())local d=a.dbdata.endTime-a.proxy:
delayShowTime()-g.timeManager:getServerTime()a.label_leftTime:setText(g.timeUtil:getDayTimeStringBySecond(d))a.
_timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_leftTime,a._lessTimerChangeFunc,a,a.
_lessTimerComplete,a)a._timeLblAdapter:setLessTime(d)local e=string.format("%s-%s",os.date(lang"armRecuit_8",a.dbdata.
startTime),os.date(lang"armRecuit_8",a.dbdata.endTime-a.proxy:delayShowTime()))a.label_time:setText(e)if d<=0 then a.
panel_hide:setVisible(false)a.label_close:setVisible(true)d=a.dbdata.endTime-g.timeManager:getServerTime()a._timeLblAdapter:
regInfo(a.label_close,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)a._timeLblAdapter:setLessTime(d)a.label_leftTime:
setText(lang"activity_2")else a.panel_hide:setVisible(true)a.label_close:setVisible(false)end a.panel_bg=a.panel:getUIByName
"Panel_bg"a.panel_name=a.panel:getUIByName"Panel_name"end function setData(a)a._arm_big_icon=BaseItemBigIcon:new()a.
_arm_big_icon:setTemplateId(a.db.arm_id)a.image_arm:addChild(a._arm_big_icon)local b if a.proxy:getRaffleArmData().myRank==-1
then b=lang"armRecuit_9"else b=string.format("%s",a.proxy:getRaffleArmData().myRank)end a.label_rank:setText(b)a.label_score:
setText(a.proxy:getRaffleArmData().point)a.label_score1:setText(a.proxy:getRaffleArmData().point)local c,d=a:
getAllCostByTimes(1)local e,f=a:getAllCostByTimes(10)a.Image_zhekou:setVisible(d>0)a.Image_zhekou:setVisible(false)a.
label_zhekou:setText(string.format(lang"armRecuit_10",d))local g=c==0 a.label_free:setVisible(g)a.img_gold1:setVisible(not g)
a.label_buyOne:setVisible(not g)a.label_buyOne:setText(c)a.label_buyTen:setText(e)local h,i,j=a.proxy:checkLimit()if h then a
.label_recuitTimes:setText(string.format(lang"armRecuit_11",j-a.proxy:getRaffleArmData().count,j))else a.label_recuitTimes:
setText(string.format(lang"armRecuit_11",a.buyMax-a.proxy:getRaffleArmData().count,a.buyMax))end a:setPercent()a:
resetBoxState()end function resetBoxState(a)for b,c in ipairs(a.db.box_score)do if a._armature[b]~=nil then a._armature[b]:
removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]~=nil then a._armature_down[b]:
removeFromParentAndCleanup(true)a._armature_down[b]=nil end if c<=a.proxy:getRaffleArmData().point then if a.proxy:
checkBoxRewardIsGetByIndex(b)then a["Button_box"..b]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.
PublicSource,string.format("public_box_%d_open",b)))else a["Button_box"..b]:loadTextureNormal(string.format("%sbox/%s.png",g.
resPathConst.PublicSource,string.format("public_box_%d_full",b)))end else a["Button_box"..b]:loadTextureNormal(string.format(
"%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",b)))end end end function resetData(a)a.
label_score:setText(string.format("%s",a.proxy:getRaffleArmData().point))local b if a.proxy:getRaffleArmData().myRank==-1
then b=lang"armRecuit_9"else b=string.format("%s",a.proxy:getRaffleArmData().myRank)end a.label_rank:setText(b)a.label_score:
setText(a.proxy:getRaffleArmData().point)a.label_score1:setText(a.proxy:getRaffleArmData().point)local c,d=a:
getAllCostByTimes(1)local e,f=a:getAllCostByTimes(10)local g,h,i=a.proxy:checkLimit()if g then a.label_recuitTimes:setText(
string.format(lang"armRecuit_11",i-a.proxy:getRaffleArmData().count,i))else a.label_recuitTimes:setText(string.format(lang
"armRecuit_11",a.buyMax-a.proxy:getRaffleArmData().count,a.buyMax))end a.Image_zhekou:setVisible(d>0)a.Image_zhekou:
setVisible(false)a.label_zhekou:setText(string.format(lang"armRecuit_10",d))local j=c==0 a.label_free:setVisible(j)a.
img_gold1:setVisible(not j)a.label_buyOne:setVisible(not j)a.label_buyOne:setText(c)a.label_buyTen:setText(e)local k=a:
getRankListData()a._listRankViewAdapter:resetData(k)a:resetBoxState()a:setPercent()end function setPercent(a)local b=a.proxy:
getRaffleArmData().point local c=a:getIndexByScore()local d if c>#a.db.box_score then d=a.boxMaxScore c=c-1 else d=a.db.
box_score[c]end local e=#a.db.box_score local f=0 if c~=1 then f=a.db.box_score[c-1]end local g=d-f local h=b-f local i=(h/g+
c-1)/e*100 a.progressBar_box:setPercent(i)end function getIndexByScore(a)local b=1 for c,d in ipairs(a.db.box_score)do if d<a
.proxy:getRaffleArmData().point then b=b+1 end end return b end _B(_M,"_lessTimerChangeFunc",1049)function
_lessTimerComplete(a)a._timeLblAdapter:dispose()local b=a.dbdata.endTime-g.timeManager:getServerTime()a.label_close:setText(
string.format(lang"armRecuit_14",g.timeUtil:getDayTimeStringBySecond(b)))a._timeLblAdapter:regInfo(a.label_close,a.
_lessTimerChangeFunc1,a,a._lessTimerComplete1,a)a._timeLblAdapter:setLessTime(b)a.panel_hide:setVisible(false)a.label_close:
setVisible(true)a.label_leftTime:setText(lang"activity_2")end function _lessTimerChangeFunc1(a,b)return string.format(lang
"armRecuit_14",g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,"_lessTimerComplete1",523)function createTabEvent(a)local b={
}b.Button_back=function(...)a:close()end b.Panel_touch=function(...)g.moduleManager.open(g.panelNameConst.armInfoPopPanel,{
tid=a.db.arm_id})end b.Button_one=function(...)a:recuit(1)end b.Button_ten=function(...)a:recuit(10)end b.Button_scan=
function(...)g.moduleManager.open(g.panelNameConst.actArmRecuitIntroductionPanel)end b.Button_shuoming=function(...)local a={
}a.id=7 a.show_check=false a.call_back=function(a)end g.moduleManager.open(g.panelNameConst.imageIntroductionTagPanel,a)end b
.Button_box1=function(...)a:getBoxReward(1)end b.Button_box2=function(...)a:getBoxReward(2)end b.Button_box3=function(...)a:
getBoxReward(3)end b.Button_box4=function(...)a:getBoxReward(4)end b.Button_more=function()g.moduleManager.open(g.
panelNameConst.introductionPanel,95)end return b end function createTabSound(a)local b={}b.Button_back=g.soundConst.
SOUND_UI_NORMAL_BACK b.Button_one=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ten=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_scan=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box1=g.
soundConst.SOUND_UI_NORMAL_CLICK b.Button_box2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box3=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_box4=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_touch=g.soundConst.SOUND_CHAT_SEND_BTN b.
Button_more=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getBoxReward(a,b)if g.mainData.bagData:
bagIsFullByBagType(BagConsts.BAG_ARM)then return end local c=function()a:resetBoxState()end local d={type=b,info={id=b,score=
a.db.box_score[b],reward=a.db["box_reward"..b]},cb=c}g.moduleManager.open(g.panelNameConst.actArmRecuitRewardViewPanel,d)g.
rewardManager:addRewardsByFixTb(a.db["box_reward"..b],false)end function recuit(a,b)if not a.proxy:isOpen()then g.
alertSuspend:showAlert(lang"activity_2")return end local c=a.proxy:getRaffleArmData().count local d=0 local e,f,h=a.proxy:
checkLimit()if e then d=h-c if d<=0 then g.alertSuspend:showAlert(f)return end else d=a.buyMax-c end if c>=a.buyMax then
local i=function()g.moduleManager.open(g.panelNameConst.vipPanel)g.moduleManager.close(g.panelNameConst.actArmRecuitPanel)end
local j={cancelCb=nil,sureCb=i,tip1=lang"armRecuit_12",tip2=lang"armRecuit_13",cancelBtnText=lang"shop_item_ui_bt_tip1",
sureBtnText=lang"shop_item_ui_bt_tip2"}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,j)return end if b==10 and d<10
then b=d end if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)then return end local k=a:getAllCostByTimes(b)if not
g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,k},true)then return end local l=function()g.mainData.
userdata:delGoldRecharge(k)a.proxy:getRaffleArmData().point=a.proxy:getRaffleArmData().point+a.db.score*b a:resetData()end a.
proxy:raffle(b,l)end function getAllCostByTimes(a,b)local c=0 local d=a.proxy:getRaffleArmData().count local e=0 local f=0
for g=1,b do f,e=a:getCostByTimes(d)c=c+f d=d+1 end return c,e end function getCostByTimes(a,b)for c,d in ipairs(a.db.extract
)do if b<d[1]then return d[2],d[3]end end return nil end function initRewardList(a)a._listRewardViewAdapter=
ListViewWithBaseCellAdapter:new()a._listRewardViewAdapter:regUI(a.ListView_rewardList,ActArmRecuitRewardCell,45,5,1,300,0)
local b=a:getRewardListData()a._listRewardViewAdapter:resetData(b)end function getRewardListData(a)local b={}for c,d in
ipairs(a.db.rank)do b[c]={rank=d,reward=a.db["rank_reward"..c]}end return b end function initRankList(a)a.
_listRankViewAdapter=ListViewWithBaseCellAdapter:new()a._listRankViewAdapter:regUI(a.ListView_rankList,ActArmRecuitRankCell,
30,5,1,300,0)local b=a:getRankListData()a._listRankViewAdapter:resetData(b)end function initListScan(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_scan,nil,60,5,1,60,0)a._listViewAdapter:regCellCreater(a
.cellScanCreater,a)a._listViewAdapter:resetData(a.db.drop_scan)end function cellScanCreater(a)local b=a._listViewAdapter:
getCellByCellTypeFromPool"ScanItem"if b~=nil then return b end b=ActArmRecuitScanItemCell:new()b:setCellType"ScanItem"return
b end function getRankListData(a)return a.proxy:getRaffleArmData().rank end function getName(a)return g.panelNameConst.
actArmRecuitPanel end function dispose(a)g.assetManager:removeRes(baoxiangTX_A_1)g.assetManager:removeRes(baoxiangTX_A_2)g.
assetManager:removeRes(chouzhuangbeiTX_Bg)g.assetManager:removeRes(chouzhuangbeiTX_fengling)g.assetManager:removeRes(
chouzhuangbeiTX_qihuangdao)g.assetManager:removeRes(chouzhuangbeiTX_tengyunkai)g.assetManager:removeRes(
chouzhuangbeiTX_wuxiangkui)a._arm_big_icon:dispose()a._timeLblAdapter:dispose()a._listViewAdapter:dispose()a.
_listRewardViewAdapter:dispose()a._listRankViewAdapter:dispose()super.dispose(a)end end)_R(
"game/modules/actLimitArmRecuit/ActArmRecuitProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"essentialData"
,678)function ctor(a)super.ctor(a)a.timer=-1 local b=function(b)a.timer=g.timerManager:removeTimer(a.timer)a.timer=g.
timerManager:addTimer(math.random(100),nil,a.sendReward,1,nil,a)end g.network:regPushCallback("re.raffleArmBroadCast",b)end
function sendReward(a)a.timer=g.timerManager:removeTimer(a.timer)a:onRaffleArm()end function onRaffleArm(a)local b=function(a
,b)end g.network:sendMsg("raffleArm.reciveRankReward",b)end function raffle(a,b,c)local d=function(d,e)a:onRaffle(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_RAFFLEARM_RAFFLE,d,{b})end function onRaffle(a,b,c,d,e)a:getRaffleArmData()["count"]=a:
getRaffleArmData()["count"]+d a:getRaffleArmData()["myRank"]=b["myRank"]a:getRaffleArmData()["rank"]=b["rank"]local f=g.util:
parseDropsToTable(b["drop"])g.rewardManager:addRewardsByFixTb(f,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoSpecialPanel,{id=6,items=f})if e then e()end a:getRpState()end function getRaffleArmData(a)return g.mainData.
activityData:getRaffleArmData()end function getBoxReward(a,b,c)local d=function(d,e)a:onGetBoxReward(d,e,b,c)end g.network:
sendMsg(g.netConst.CS_RAFFLEARM_GETBOXREWARD,d,{b-1})end function onGetBoxReward(a,b,c,d,e)table.insert(a:getRaffleArmData()[
"boxReward"],d-1)a:getRpState()if e then e()end end function checkBoxRewardIsGetByIndex(a,b)for c,d in ipairs(a:
getRaffleArmData()["boxReward"]or{})do if b-1==d then return true end end return false end function getInfo(a,b)local c=
function(c,d)a:onGetInfo(c,d,b)end g.network:sendMsg(g.netConst.CS_RAFFLEARM_GETINFO,c)end function onGetInfo(a,b,c,d)g.
mainData.activityData.fData[g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG]=b if d then d()end end function isOpen(a)local b
=g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG)if not b then return false end local c=g.timeUtil:
getSecondByString(g.openServerTime)if b.needOpenTime<c then return false end local d=g.timeManager:getServerTime()if b.
startTime>d then return false end if b.endTime-a:delayShowTime()<=d then return false end return true end function
delayShowTime(a)a.dbdata=a.dbdata or g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT_ARMRECUIT_CONFIG):getRowById(1)
return a.dbdata["delay_time"]*86400 end function _checkRpShow(a)a.dbdata=a.dbdata or g.festivalManager:getDb(g.festivalConst.
ACTIVITY_LIMIT_ARMRECUIT_CONFIG):getRowById(1)for b,c in ipairs(a.dbdata["box_score"])do if c<=a:getRaffleArmData()["point"]
then if not a:checkBoxRewardIsGetByIndex(b)then return true end end end return false end function getRpState(a
)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CHOUZHUANGBEI,isShow=a:_checkRpShow(),
isAct=true})end function checkLimit(a)a.dbdata=a.dbdata or g.festivalManager:getDb(g.festivalConst.
ACTIVITY_LIMIT_ARMRECUIT_CONFIG):getRowById(1)local b=g.mainData.userdata.level local c=g.mainData.userdata.vip if b<a.dbdata
["extract_lvLimit"]and c<a.dbdata["extract_vipLimit"]then return true,a.dbdata["extract_limitHint"],a.dbdata[
"extract_numLimit"]else return false end end end)_R("game/modules/actLimitArmRecuit/ActArmRecuitRewardViewPanel",function(...
)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActCheckNewYearItemCell=_RM
"actNewYear.ActCheckNewYearItemCell"ActArmRecuitProxy=_RM"actLimitArmRecuit.ActArmRecuitProxy"function ctor(a,b,c)super.ctor(
a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=ActArmRecuitProxy:ins()a.type=c["type"]a.info=c["info"]a.id=c["info"]["id"]a.score=c["info"]["score"]a.reward=c
["info"]["reward"]a.cbFun=c["cb"]a:initlayout()a:initList()a:setBtnState()a:setOutSideClose(true)end _B(_M,"dispose",965)
function getName(a)return g.panelNameConst.actArmRecuitRewardViewPanel end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_armRecuit_reward")a:addWidget(a.panel)a.ListView_list=a.panel:getUIByName("ListView_show")a.Label_score=a.panel:
getUIByName("Label_score")a.Button_gain=a.panel:getUIByName("Button_gain")a.label_reward_title=a.panel:getUIByName(
"Label_reward_title")a.label_tips1=a.panel:getUIByName("Label_tips1")a.label_tips2=a.panel:getUIByName("Label_tips2")a.
label_reward_title:setText(lang("armRecuit_1"))a.label_tips1:setText(lang("armRecuit_2"))a.label_tips2:setText(lang(
"armRecuit_3"))a.Button_gain:setTitleText(lang("armRecuit_4"))a.Button_gain:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.
panel:addEvent(a:_createEventTab())a.panel:addTouchBeginSoundMap(a:_createTabSound())a.Label_score:setText(a.score)end _B(_M,
"_createEventTab",2623,"_createTabSound",1943,"_getReward",6570)function setBtnState(a)if a.proxy:checkBoxRewardIsGetByIndex(
a.id)then a.Button_gain:setTouchEnabled(false)g.util:shader(a.Button_gain,1)return end if a.proxy:getRaffleArmData()["point"]
>=a.score then a.Button_gain:setTouchEnabled(true)g.util:shader(a.Button_gain,0)else a.Button_gain:setTouchEnabled(false)g.
util:shader(a.Button_gain,1)end end _B(_M,"initList",5726,"setListViewPos",6603)end)_R(
"game/modules/actLimitArmRecuit/cell/ActArmRecuitDropCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"setData",
2506)function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)else a._icon:removeFromParentAndCleanup(true)a._icon=nil
a:createIcon(b)end end _B(_M,"dispose",3070)end)_R("game/modules/actLimitArmRecuit/cell/ActArmRecuitRankCell",function(...
)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_armRecuit_rankItem"
)a:addChild(a.panel)a.label_rank=a.panel:getUIByName("Label_rank")a.label_name=a.panel:getUIByName("Label_name")a.Label_score
=a.panel:getUIByName("Label_score")end function setData(a,b,c)a.label_rank:setText(c..".")local d=string.format("%s.s%s",b[
"uname"],b["server_id"]%10000)a.label_name:setText(d)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b[
"quality"]or 1)))a.Label_score:setText(b["point"])end _B(_M,"dispose",224)end)_R(
"game/modules/actLimitArmRecuit/cell/ActArmRecuitRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(
a)a.itmes={}a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_armRecuit_rewardItem")a:addChild(a.panel)a.
label_rank=a.panel:getUIByName("Label_rank")a.panel_item=a.panel:getUIByName("Panel_item")end function setData(a,b,c)super.
setData(a,b,c)if b["rank"][1]==b["rank"][2]then a.label_rank:setText(string.format(lang("armRecuit_5"),b["rank"][1]))else a.
label_rank:setText(string.format(lang("armRecuit_6"),b["rank"][1],b["rank"][2]))end a:removeItems()for d,e in ipairs(b[
"reward"])do local f=g.priceIconFactory:createIconByTable(e,g.priceTypeConst.TYPE_6,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a.panel_item:addChild(f)f:setAnchorPoint(CCPoint(0,0.5))f:setPosition(ccp(45*(d-1)-17.5,0))a.itmes[d]=f end end
function removeItems(a)for b,c in ipairs(a.itmes)do c:removeFromParentAndCleanup(true)end a.itmes={}end function dispose(a)a:
removeItems()super.dispose(a)end end)_R("game/modules/actLimitArmRecuit/cell/ActArmRecuitScanItemCell",function(...)module(
...,_SU"BaseListViewCell",_PS)_B(_M,"setData",2506)function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:
createIconByTable(b,g.priceTypeConst.TYPE_2,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)else a._icon
:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end _B(_M,"dispose",3070)end)
