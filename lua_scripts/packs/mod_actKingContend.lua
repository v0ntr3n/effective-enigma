local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/actKingContend/ActKingContendPanel",function(...) module(...,_SU"BasePanel",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
StageComponent=_RM"actKingContend.component.StageComponent"
AchivementComponent=_RM"actKingContend.component.AchivementComponent"
TaskComponent=_RM"actKingContend.component.TaskComponent"
GiftComponent=_RM"actKingContend.component.GiftComponent"
RankComponent=_RM"actKingContend.component.RankComponent"
PosComponent=_RM"actKingContend.component.PosComponent"
AchivementCell=_RM"actKingContend.cell.AchivementCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TabButtonList=_RU"TabButtonList"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,c)
super.ctor(a)
g.mainData.actKingContendData:resetState()
a.proxy=ActKingContendProxy:ins()
a.stageUnit=g.mainData.actKingContendData:getStageUnit()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"loadRes",2,"removeRes",2,"initData",2)
function addNoter_(a)
regNotification(g.noteConst.NOTE_KC_ACHIVEMENT_REFRESH_LIST,a.onRefreshCurDetailTab,a)
regNotification(g.noteConst.NOTE_KC_TASK_REFRESH_LIST,a.onRefreshCurDetailTab,a)
regNotification(g.noteConst.NOTE_KC_REFRESH_PERCENT,a.onRefreshCurDetailTab,a)
regNotification(g.noteConst.NOTE_KC_GIFT_REFRESH_LIST,a.onRefreshCurDetailTab,a)
regNotification(g.noteConst.NOTE_KC_REFRESH_SCORE,a.onRefreshScore,a)
regNotification(g.noteConst.NOTE_KC_GO_GIFT,a.goGiftTab,a)
regNotification(g.noteConst.NOTE_KC_REFRESH_REDPOINT,a.updateRed,a)
regNotification(g.noteConst.NOTE_KC_STAGE_CHANGE,a.onStageChange,a)
end
function removeNoter_(a)
removeNotification(g.noteConst.NOTE_KC_ACHIVEMENT_REFRESH_LIST,a)
removeNotification(g.noteConst.NOTE_KC_TASK_REFRESH_LIST,a)
removeNotification(g.noteConst.NOTE_KC_REFRESH_PERCENT,a)
removeNotification(g.noteConst.NOTE_KC_GIFT_REFRESH_LIST,a)
removeNotification(g.noteConst.NOTE_KC_REFRESH_SCORE,a)
removeNotification(g.noteConst.NOTE_KC_GO_GIFT,a)
removeNotification(g.noteConst.NOTE_KC_REFRESH_REDPOINT,a)
removeNotification(g.noteConst.NOTE_KC_STAGE_CHANGE,a)
end
_B(_M,"upToTopLayer",2)
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_des"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()
a:close()
end
b["Button_des"]=function()
local b=a.stageUnit:getCurClientStage()
if b==g.actKingContendConst.ACT_OVER then
g.alertSuspend:showAlert(lang("translate_1083"))
return
end
g.moduleManager.open(g.panelNameConst.introductionPanel,106)
end
return b
end
function getName(a)return g.panelNameConst.actKingContendPanel end
function dataReady(a)
a:loadRes()
a:initData()
a:addNoter_()
a:initlayout()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_web_csrank_main")
a:initWidgetVariables(a.layout)
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a.Image_bg:setTouchEnabled(true)
a:initUI()
end
function initUI(a)
a:initUIData()
a:addStageComponent()
a:initStageTabBtns()
a:initDetailTabBtns()
a:checkStageTabsBtn(a.cur_stage_index)
g.mainData.actKingContendData:refreshStage()
end
function addStageComponent(a)
a.stageComponent=StageComponent:new()
local b={lb=a.Label_state}
a.stageComponent:setData(b)
a.Panel_left_des:addNode(a.stageComponent)
end
function initUIData(a)
a.detail_order={
g.actKingContendConst.DETAIL_TAB.ARCHIVEMENT,
g.actKingContendConst.DETAIL_TAB.TASK,
g.actKingContendConst.DETAIL_TAB.GIFT,
g.actKingContendConst.DETAIL_TAB.RANK,
g.actKingContendConst.DETAIL_TAB.POS,
}
a.detail_btns={
a["Button_reward"],
a["Button_task"],
a["Button_bag"],
a["Button_ranklist"],
a["Button_place"]
}
a.detail_note={
g.actKingContendConst.ACHIEVEMENT_ENTERTIME,
g.actKingContendConst.TASK_ENTERTIME,
g.actKingContendConst.GIFT_ENTERTIME,
}
a._top_two_pos={}
for b=1,2 do
local c=ccp(a.detail_btns[b]:getPosition())
table.insert(a._top_two_pos,c)
end
a._last_two_pos={}
for d=#a.detail_btns-1,#a.detail_btns do
local e=ccp(a.detail_btns[d]:getPosition())
table.insert(a._last_two_pos,e)
end
a._list_data={
AchivementComponent,
TaskComponent,
GiftComponent,
RankComponent,
PosComponent
}
a.detail_component={}
end
function initStageTabBtns(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
a.buttonList={}
local c=4
local d=a.stageUnit:getStageCound()-1
for e=1,c do
if d>=e then
b[a["Button_quality_"..e]]=function()
a:checkStageTabsBtn(e)
end
table.insert(a.buttonList,a["Button_quality_"..e])
else
a["Button_quality_"..e]:setVisible(false)
end
end
b[a["Button_quality_99"]]=function()
a:checkStageTabsBtn(99)
end
table.insert(a.buttonList,a["Button_quality_99"])
a.tabButtons:setAllDefaultSound()
a.tabButtons:setBtnList(a.buttonList)
a.tabButtons:setButtons(b)
local f=a.stageUnit:getCurClientStage()
if f==g.actKingContendConst.TURN_OVER then
f=99
end
a.cur_stage_index=tonumber(f)
a.proxy:setCurStageIndex(tonumber(f))
end
function checkStageTabsBtn(a,b)
local c=a.stageUnit:getCurClientStage()
if c==g.actKingContendConst.ACT_OVER then
g.alertSuspend:showAlert(lang("translate_1083"))
if a.cur_stage_index==99 then
a.tabButtons:setDefaultSelect(a.buttonList[#a.buttonList])
else
a.tabButtons:setDefaultSelect(a.buttonList[a.cur_stage_index])
end
return
end
if b==99 then
a.cur_stage_index=b
a.proxy:setCurStageIndex(b)
a.tabButtons:setDefaultSelect(a.buttonList[#a.buttonList])
a:onClickStageTabSpecialBtn(99)
return
end
if c<b then
g.alertSuspend:showAlert(lang("translate_3550"))
if a.cur_stage_index==99 then
a.tabButtons:setDefaultSelect(a.buttonList[#a.buttonList])
a:onClickStageTabSpecialBtn(99)
else
a.tabButtons:setDefaultSelect(a.buttonList[a.cur_stage_index])
a:onClickStageTabBtn(a.cur_stage_index)
end
else
a.cur_stage_index=b
a.proxy:setCurStageIndex(b)
a.tabButtons:setDefaultSelect(a.buttonList[a.cur_stage_index])
a:onClickStageTabBtn(a.cur_stage_index)
end
end
function onClickStageTabSpecialBtn(a,b)
local c=#a._top_two_pos
if b==99 then
local d=#a.detail_btns-c+1
for e=1,c do
a.detail_btns[d]:setPosition(a._top_two_pos[e])
d=d+1
end
for f=1,#a.detail_btns-c do
a.detail_btns[f]:setVisible(false)
end
end
a.stageComponent:switchStageTab(b)
local g=#a.detail_btns-c+1
a.tabButtons_detail:setDefaultSelect(a.buttonList_detail[g])
a:onClickDetailTabBtn(g)
end
function onClickStageTabBtn(a,b)
local c=a.stageUnit:getCurClientStage()
if c<b then
g.alertSuspend:showAlert(lang("translate_3551"))
return
end
a.stageComponent:switchStageTab(b)
local d=#a._last_two_pos
local e=#a.detail_btns-d+1
for f=1,d do
a.detail_btns[e]:setPosition(a._last_two_pos[f])
e=e+1
end
for h=1,#a.detail_btns-d do
a.detail_btns[h]:setVisible(true)
end
a.tabButtons_detail:setDefaultSelect(a.buttonList_detail[1])
a:onClickDetailTabBtn(1)
end
function initDetailTabBtns(a)
a.tabButtons_detail=TabButtonList:new()
a.tabButtons_detail:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
a.buttonList_detail={}
for c,d in ipairs(a.detail_btns)do
b[d]=function()
a:onClickDetailTabBtn(c)
end
table.insert(a.buttonList_detail,d)
end
a.tabButtons_detail:setAllDefaultSound()
a.tabButtons_detail:setBtnList(a.buttonList_detail)
a.tabButtons_detail:setButtons(b)
end
function onClickDetailTabBtn(a,b)
local c=a.stageUnit:getCurClientStage()
if c==g.actKingContendConst.ACT_OVER then
g.alertSuspend:showAlert(lang("translate_1083"))
a.tabButtons_detail:setDefaultSelect(a.buttonList_detail[a.cur_detail_index])
return
end
if a.detail_note[b]then
g.mainData.configData:setConfig(a.detail_note[b],g.timeManager:getServerTime())
g.mainData.actKingContendData:refreshStage()
end
if a.cur_detail_index and a.cur_detail_index~=b then
if a.detail_component[a.cur_detail_index]then
a.detail_component[a.cur_detail_index]:setShow(false)
end
end
a.cur_detail_index=b
local d=function()
a:refreshListView(b)
a:refreshScore(a.cur_stage_index)
a:refreshPercent(a.cur_stage_index)
a:refreshPos(a.cur_stage_index)
a:refreshDesc(a.cur_stage_index,a.cur_detail_index)
a:updateRed()
end
if a.detail_order[b]==g.actKingContendConst.DETAIL_TAB.POS then
a.proxy:sendGetPosList(a.cur_stage_index,d)
elseif a.detail_order[b]==g.actKingContendConst.DETAIL_TAB.RANK then
a.proxy:sendGetRankList(a.cur_stage_index,d)
else
d()
end
end
function refreshListView(a,b)
local c={}
c=a.proxy:getDetailData(a.cur_stage_index,a.detail_order[b])
if a.detail_component[b]then
a.detail_component[b]:updateData(c,a.cur_stage_index)
a.detail_component[b]:setShow(true)
else
a.detail_component[b]=a._list_data[b]:new()
a.Panel_listview:addChild(a.detail_component[b].panel)
a.detail_component[b]:setData(c,a.cur_stage_index)
end
end
function refreshScore(a,b)local c=a.proxy:getCurScoreByStageId(b)a.Label_scorenum:setText(c)end
function refreshPercent(a,b)
local c=function(c)
local d=a.proxy:getCurPosByStageId(b)
local e=""
if d==0 then
e=lang("armRecuit_9")
else
e=c.."%"
end
a.Label_ranknum:setText(e)
end
local d=g.mainData.actKingContendData.root
local e=d:get(b)
c(e.percent)
end
function refreshPos(a,b)
local c=a.proxy:getCurPosByStageId(b)
local d=""
if c==0 then
d=lang("armRecuit_9")
else
d=c
end
a.Label_placenum:setText(d)
end
function refreshDesc(a,b,c)
local d=a.proxy:getDescByIndex(b,c)
if#d==1 then
a["Label_bottom_des3"]:setVisible(true)
a["Label_bottom_des3"]:setText(d[1])
for e=1,2 do
a["Label_bottom_des"..e]:setVisible(false)
end
else
a["Label_bottom_des3"]:setVisible(false)
for f=1,2 do
a["Label_bottom_des"..f]:setVisible(true)
a["Label_bottom_des"..f]:setText(d[f])
end
end
end
function onRefreshCurDetailTab(a)
a:refreshListView(a.cur_detail_index)
a:refreshScore(a.cur_stage_index)
a:updateRed()
end
function onRefreshScore(a)a:refreshScore(a.cur_stage_index)a:updateRed()end
function onStageChange(a)local b=a.stageUnit:getCurClientStage()a:checkStageTabsBtn(b)end
function goDetailTab(a,b)
local c=1
for d,e in ipairs(a.detail_order)do
if e==b then
c=d
end
end
a.tabButtons_detail:setDefaultSelect(a.buttonList_detail[c])
a:onClickDetailTabBtn(c)
end
function goGiftTab(a)a:goDetailTab(g.actKingContendConst.DETAIL_TAB.GIFT)end
function updateRed(a)
local b=4
local c=a.stageUnit:getStageCound()-1
for d=1,c do
a["Image_redpoint"..d]:setVisible(false)
end
a.Image_redpoint_reward:setVisible(false)
a.Image_redpoint_task:setVisible(false)
a.Image_redpoint_bag:setVisible(false)
local e=g.mainData.actKingContendData.rpNode_root:getState()
local f=g.mainData.actKingContendData.rpNode_1:getState()
local h=g.mainData.actKingContendData.rpNode_2:getState()
local i=g.mainData.actKingContendData.rpNode_3:getState()
local j,k=a.stageUnit:getCurClientStage()
if j>=g.actKingContendConst.TURN_OVER then
return false
end
if a.proxy:getCurStageIndex()~=j then
return false
end
local l=a["Image_redpoint"..j]
l:setVisible(e)
if k==g.actKingContendConst.STATUS_STAT then
return false
end
a.Image_redpoint_reward:setVisible(f)
a.Image_redpoint_task:setVisible(i)
a.Image_redpoint_bag:setVisible(h)
end
function disposeComponent(a)
if a.detail_component then
for b,c in ipairs(a.detail_component)do
if a.detail_component then
a.detail_component[b]:dispose()
end
end
end
end
function dispose(a)
a:removeNoter_()
a:removeRes()
if a.stageComponent then a.stageComponent:dispose()end
if a.tabButtons then a.tabButtons:dispose()end
if a.tabButtons_detail then a.tabButtons_detail:dispose()end
a:disposeComponent()
super.dispose(a)
end end)
_R("game/modules/actKingContend/ActKingContendProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.stageUnit=g.mainData.actKingContendData:getStageUnit()end
function essentialData(a)return{g.mainData.actKingContendData}end
function getActStageForTime(a)
local b=g.timeManager:getServerTime()
local c=g.mainData.actKingContendData:getWebDbData().endTime
return c-b
end
function getDetailData(a,b,c)
if c==g.actKingContendConst.DETAIL_TAB.POS then
if g.mainData.actKingContendData.posRoot then
return g.mainData.actKingContendData.posRoot.member
else
return{}
end
else
local d=g.mainData.actKingContendData.root:get(b)
local e=d:get(c)
return e.member
end
end
function sendGetRankList(a,b,c)
g.network:sendMsg(
g.netConst.CS_KINGCONTEND_GET_RANKLIST,
function(a,d)
local e=g.mainData.actKingContendData.root
local f=e:get(b)
f.percent=a.percent
f.rank=a.rank
sendNotification(g.noteConst.NOTE_KC_REFRESH_PERCENT)
if c then
c(a.percent)
end
end,
{b}
)
end
function sendGetPosList(a,b,c)
g.network:sendMsg(
g.netConst.CS_KINGCONTEND_GET_POSLIST,
function(a,d)
g.mainData.actKingContendData:addPosDto(b,a)
if c then
c()
end
end,
{b}
)
end
function sendGetAchivement(a,b,c,d)
g.network:sendMsg(
g.netConst.CS_KINGCONTEND_GET_ACHIVEMENT,
function(a,b)
if a=="ok"then
c:setReceive(true)
g.rewardManager:addRewardsByFixTb(c.dbData.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c.dbData.reward)
g.mainData.actKingContendData:refreshStage()
elseif a=="out"then
g.alertSuspend:showAlert(lang("translate_3547"))
else
end
if d then
d()
end
end,
{b,c.achive_id}
)
end
function sendGetGiftReward(a,b,c,d,e)
g.network:sendMsg(
g.netConst.CS_KINGCONTEND_GET_GIFTREWARD,
function(a,b)
if a=="ok"then
local d=c:getGainNum()
c:setGainNum(d+1)
if e then e()end
end
end,
{b,c.gift_id,d}
)
end
function sendChooseRewardGift(a,b,c,d,e)
g.network:sendMsg(
g.netConst.CS_KINGCONTEND_CHOOSE_REWARDGIFT,
function(a,b)
if a=="ok"then
if e then e()end
end
end,
{b,c.gift_id,d}
)
end
function getCurScoreByStageId(a,b)
local c=g.mainData.actKingContendData.root
local d=c:get(b)
local e=d.score
if b==99 then
e=g.mainData.actKingContendData:getCoin()
end
return e
end
function getCurPercentByStageId(a,b)
local c=g.mainData.actKingContendData.root
local d=c:get(b)
return d.percent
end
function getCurPosByStageId(a,b)
local c=g.mainData.actKingContendData.root
local d=c:get(b)
return d.rank
end
function getShowPercentId(a,b)
local c=g.mainData.actKingContendData.root
local d=c:get(b)
local e=d:get("rank")
local f=0
for h,i in ipairs(e.member)do
if d.percent<=i.dbData.rank/100 then
f=i.dbData.id
break
end
end
return f
end
function setCurStageIndex(a,b)g.mainData.actKingContendData:setSelectStageIndex(b)end
function getCurStageIndex(a)return g.mainData.actKingContendData:getSelectStageIndex()end
function sortAchiveListData(a,b,c)
local d=g.mainData.actKingContendData.root
local e=d:get(c)
local f=e:get("achivement")
table.sort(b,function(a,b)
if a.isGet==b.isGet then
if a.dbData.request>=e.score and a.dbData.request<e.score then
return true
elseif a.dbData.request<e.score and a.dbData.request>=e.score then
return false
else
return a.achive_id<b.achive_id
end
elseif a.isGet==false and b.isGet==true then
return true
elseif a.isGet==true and b.isGet==false then
return false
end
end)
return b
end
function sortTaskListData(a,b,c)
local d=function(a)
local b=2
if a.num>=a.dbData.limit then b=1 end
return b
end
table.sort(b,function(a,b)
if d(a)==d(b)then
return a.task_id<b.task_id
else
return d(a)>d(b)
end
end)
return b
end
function sortGiftListData(a,b,c)
local d=function(a)
local b=2
if a.buy_num>0 and a.gain_num<a.buy_num then
b=3
elseif a.buy_num>=a.dbData.limit then
b=1
end
return b
end
table.sort(b,function(a,b)
if d(a)==d(b)then
return a.gift_id<b.gift_id
else
return d(a)>d(b)
end
end)
return b
end
function checkStageTips(a,b)
local c,d=a.stageUnit:getCurClientStage()
if b<c then
g.alertSuspend:showAlert(lang("translate_3548"))
return false
elseif b==c and d==g.actKingContendConst.STATUS_STAT then
g.alertSuspend:showAlert(lang("translate_3549"))
return false
end
return true
end
function checkHeadCanClicked(a,b)
if g.mainData.userdata.uid==b.uid then
return false
end
return true
end
function getFriendMoreData(a,b)
local c=b
local d={}
d.uname=c.name
d.utid=c.utid
d.guild_name=c.guildName
d.fight_force=c.fightForce
d.level=c.level
d.uid=c.uid
d.pid=c.pid or 0
d.htid=c.htid
d.vip=c.vip or 0
d.dress_id=c.dressId
d.quality=c.quality
d.avatar_id=c.avatorId or 0
d.title_id=c.titleId or 0
d.server_id=c.serverId or 0
d.plat=c.plat
return d
end
function getDescByIndex(a,b,c)
local d=g.mainData.actKingContendData.descReader
local e=g.mainData.actKingContendData.webDbReader:getRowById(b)
local f={}
for h,i in ipairs(e.bottom_desc)do
if h==c then
if type(i)~="table"then
local j=d:getRowById(i).desc
table.insert(f,j)
else
for k,l in ipairs(i)do
local m=d:getRowById(l).desc
table.insert(f,m)
end
end
end
end
return f
end end)
_R("game/modules/actKingContend/cell/AchivementCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
RewardItemCell=_RM"actKingContend.cell.RewardItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2352,"getProxy",233)
function createEventTable(a)
local b={}
b["Button_have"]=function()
if not a.proxy:checkStageTips(a.cur_stage_index)then return end
local b=function()
g.mainData.actKingContendData:refreshStage()
sendNotification(g.noteConst.NOTE_KC_ACHIVEMENT_REFRESH_LIST)
end
a.proxy:sendGetAchivement(a.cur_stage_index,a.data,b)
end
b["Button_go"]=function()
if not a.proxy:checkStageTips(a.cur_stage_index)then return end
sendNotification(g.noteConst.NOTE_KC_GO_GIFT)
end
return b
end
_B(_M,"createTabSound",3364)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_reward_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",5004)
function initCell(a)
a.Label_intro:setText(a.data.dbData.desc)
a.Label_num:setText(string.format("%s/%s",a.cur_stage_score,a.data.dbData.request))
a:initBtnSt()
a:initRewardList()
end
_B(_M,"initRewardList",7828,"initBtnSt",6265,"removeItem",1297,"dispose",987) end)
_R("game/modules/actKingContend/cell/GiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
GiftCellItem1=_RM"actKingContend.cell.GiftCellItem1"
GiftCellItem2=_RM"actKingContend.cell.GiftCellItem2"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3029,"getProxy",233,"addNoter",2,"removeNoter",2)
function createEventTable(a)
local b={}
b["Button_have"]=function()
if not a.proxy:checkStageTips(a.cur_stage_index)then return end
a:onGetReward()
end
b["Button_recharge"]=function()
if not a.proxy:checkStageTips(a.cur_stage_index)then return end
a:onRecharge()
end
return b
end
_B(_M,"createTabSound",3365)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_bag_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.cur_stage_index=a.proxy:getCurStageIndex()
a:initCell()
end
function initCell(a)
a:initRewards()
a:refreshBtn()
a:initRewardGroupList()
a:initLab()
end
function initRewards(a)
a.rewards={}
a.limits={}
for b,c in ipairs(a.data.dbData.group_type)do
a.rewards[b]=a.data.dbData["reward_group_"..b]
local d={}
for e=1,#a.rewards[b]do
d[e]=6
a.limits[b]=d
end
end
end
function initRewardGroupList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_showreward,GiftCellItem2,100,5,1,100,0)
a:refreshRewardGroupList()
end
function refreshRewardGroupList(a)
local b=function(b)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGCONTEND)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(
g.panelNameConst.itemGroupChoosePanel,
{
rewards=a.rewards,
limits=a.limits,
result=a.data:getSelectIds(),
id=b,
cb=function(b)
if b then
a.data:setSelectIds(b)
a.proxy:sendChooseRewardGift(a.cur_stage_index,a.data,b)
end
a:refreshRewardGroupList()
end
})
end
local c={}
for d,e in ipairs(a.data.dbData.group_type)do
local f={}
f.record=a.data
f.flag=a.state~=3
f.type=e
f.cb=b
table.insert(c,f)
end
a._listViewAdapter:resetData(c)
end
function cellCreaterFunc(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("GiftCellItem2")
if d~=nil then
return d
end
local e=GiftCellItem2:new()
e:setCellType("GiftCellItem2")
return e
end
function initLab(a)
a.Label_intro:setText(a.data.dbData.desc)
local b=a.data.dbData.limit-a.data.gain_num
a.Label_num:setText(string.format("%s/%s",b,a.data.dbData.limit))
end
function refreshBtn(a)
a.state=1
if a.data.buy_num>0 and a.data.gain_num<a.data.buy_num then
a.state=2
elseif a.data.buy_num>=a.data.dbData.limit then
a.state=3
end
if a.state==3 then
a.Button_recharge:setVisible(false)
a.Button_recharge:setTouchEnabled(false)
a.Button_have:setVisible(false)
else
a.Button_recharge:setTouchEnabled(true)
a.Button_have:setVisible(a.state==2)
a.Button_recharge:setVisible(a.state==1)
end
local b=a.data.dbData.limit-a.data.gain_num
a.Label_num:setText(string.format("%s/%s",b,a.data.dbData.limit))
end
function onRecharge(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGCONTEND)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
function onGetReward(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGCONTEND)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local b=g.mainData.actKingContendData:getSelectedById(a.cur_stage_index,a.data.gift_id)
local c=0
for d,e in pairs(b)do
c=c+1
end
if c~=#a.data.dbData.group_type then
g.alertSuspend:showAlert(lang("translate_2484"))
return
end
local f=function()
local c={}
for d,e in ipairs(a.data.dbData.group_type)do
table.insert(c,a.data.dbData["reward_group_"..d][b[d]])
end
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
g.mainData.actKingContendData:refreshStage()
sendNotification(g.noteConst.NOTE_KC_GIFT_REFRESH_LIST)
sendNotification(g.noteConst.NOTE_KC_REFRESH_SCORE)
end
a.proxy:sendGetGiftReward(a.cur_stage_index,a.data,b,f)
end
function dispose(a)
a:removeNoter()
if a._listViewAdapter then
a._listViewAdapter:dispose()
end
super.dispose(a)
end end)
_R("game/modules/actKingContend/cell/GiftCellItem1",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
_B(_M,"ctor",3029,"getProxy",233,"addNoter",2,"removeNoter",2,"createEventTable",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_bag_item")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b)
a.data=b
a:initCell()
end
function initCell(a)a:createIcon(a.data.reward,false)end
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
local e=g.priceTypeConst.TYPE_6
a._icon=g.priceIconFactory:createIconByTable(b.reward,e,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a.Image_itembg:addChild(a._icon)
a._icon:setPosition(ccp(0,0))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b.reward,c)
end
end
_B(_M,"dispose",3669) end)
_R("game/modules/actKingContend/cell/GiftCellItem2",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
a.proxy=ActKingContendProxy:ins()
a.items={}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_bag_item")
a:addChild(a.panel)
a.panel:setTouchEnabled(false)
a.imageIcon=a.panel:getUIByName("Image_itembg")
a.imageIcon:setTouchEnabled(true)
a.imageChange=a.panel:getUIByName("Image_changePeg")
a.imageChange:setVisible(false)
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
_B(_M,"createTabSound",1988,"createTabEvent",2658)
function setData(a,b,c)
super.setData(a,b,c)
a.cb=b.cb
a.record=b.record
a.rechargeId=a.record.gift_id
a.cur_stage_index=a.proxy:getCurStageIndex()
a.selectId=g.mainData.actKingContendData:getSelectedById(a.cur_stage_index,a.rechargeId)[c]
a.index=c
a.flag=b.flag
a.type=b.type
a:createIcon()
Logger.showDebug("GiftCellItem2==========:setData")
end
function createIcon(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if a.selectId then
local b=a.record.dbData["reward_group_"..a.index][a.selectId]
Logger.showDebug("GiftCellItem2==========:%s",b)
if a.type~=1 and a.flag then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true)
a.imageChange:setVisible(true)
else
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.imageChange:setVisible(false)
end
else
a._icon=a:_creatIconPlus()
a.imageChange:setVisible(false)
end
a.imageIcon:addChild(a._icon,1)
end
function _creatIconPlus(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(15,15))
b:loadTexture("jsonUI/publicSource/icon/public_icon_plus.png")
UIEffectUtil:playFadeOutAndFadeIn(b,1.5,1.5)
return b
end
function onIcon(a)
if not a.proxy:checkStageTips(a.cur_stage_index)then return end
if a.cb and a.type~=1 and a.flag then
a.cb(a.index)
end
end end)
_R("game/modules/actKingContend/cell/PosCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
HeadIcon=_RU"headIcon.headIcon"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2352,"getProxy",233)
function createEventTable(a)
local b={}
b["Image_iconBg"]=function()
function headHanlder()
if a.proxy:checkHeadCanClicked(a.data)then
local b=a.proxy:getFriendMoreData(a.data)
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,b)
end
end
headHanlder()
end
return b
end
_B(_M,"createTabSound",1987)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_place_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",3844)
function initCell(a)
local b=string.format(".s%s",a.data["serverId"]%10000)
a.Label_name:setText(string.format("%s%s",a.data["name"],b))
a.Label_integral:setText(a.data.score)
a:setPosPic()
a:setHeadImage()
end
function getTextureBgPath(a,b)
local c={"public_bg_l2_di","public_bg_l2_di","public_bg_l2_di","public_bg_l2_di"}
return string.format("%sbg/%s.png",g.resPathConst.PublicSource,c[b])
end
function getTextureIconPath(a,b)
local c={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
return string.format("%s%s.png",g.resPathConst.PublicSourceIcon,c[b])
end
function setPosPic(a)
if a.data.pos_id<=3 and a.data.pos_id>0 then
a.Image_place2:setVisible(false)
a.Image_place:loadTexture(a:getTextureIconPath(a.data.pos_id))
a.Image_place:setVisible(true)
a.Label_place_num:setVisible(false)
else
a.Image_place2:setVisible(true)
a.Image_place:loadTexture(a:getTextureIconPath(4))
a.Image_place:setVisible(false)
a.Label_place_num:setText(a.data.pos_id)
a.Label_place_num:setVisible(true)
end
end
function setHeadImage(a)
a:removeHeadImage()
local b=a.data.utid
local c=a.data.dressId
local d=a.data.avatorId
local e=a.data.name
local f=a.data.score
local g=a.data.quality
local h=a.data.titleId
a._img_head=HeadIcon:new()
local i={
utid=b,
size=110,
quality=g,
fashionId=c,
frameId=d,
title_id=h,
}
a._img_head:setData(i)
a.Image_iconBg:addChild(a._img_head)
end
_B(_M,"removeHeadImage",2230,"dispose",986) end)
_R("game/modules/actKingContend/cell/RankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
RewardItemCell=_RM"actKingContend.cell.RewardItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3029,"getProxy",233,"addNoter",2,"removeNoter",2,"createEventTable",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_ranklist_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",5004)
function initCell(a)
a.Label_intro:setText(a.data.dbData.title)
a:initRewardList()
a:initPercent()
a:refreshPercent()
end
_B(_M,"initRewardList",7828,"initBtnSt",6265)
function initPercent(a)
a.Label_myplace:setVisible(false)
a.Label_num:setVisible(false)
a.Image_myplace:setVisible(false)
end
function refreshPercent(a)
if a.data.dbData.id==a.proxy:getShowPercentId(a.cur_stage_index)then
local b=a.proxy:getCurPosByStageId(a.cur_stage_index)
local c=a.proxy:getCurPercentByStageId(a.cur_stage_index)
a.Label_myplace:setVisible(not(b==0))
a.Image_myplace:setVisible(not(b==0))
a.Label_num:setVisible(not(b==0))
local d=""
if b==0 then
d=lang("armRecuit_9")
else
d=c.."%"
end
a.Label_num:setText(d)
end
end
_B(_M,"removeItem",1297,"dispose",1682) end)
_R("game/modules/actKingContend/cell/RewardItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",6817)
function setData(a,b,c)
super.setData(a,b,c)
a:createIcon(b,b.isShowName)
a._text:setVisible(false)
if b.max then
if b.type~=1 and c~=b.max then
a._text:setVisible(true)
end
end
end
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
local e=b.icon_type or g.priceTypeConst.TYPE_5
a._icon=g.priceIconFactory:createIconByTable(b.reward,e,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(0,5))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b.reward,c)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/actKingContend/cell/TaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
RewardItemCell=_RM"actKingContend.cell.RewardItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3060,"getProxy",233,"addNoter",2,"removeNoter",2)
function createEventTable(a)
local b={}
b["Button_go"]=function()
if not a.proxy:checkStageTips(a.cur_stage_index)then return end
local b=g.linkTargetTypeConst.TARGET_TYPE_IDS[a.data.dbData.go]
if b then
g.linkTargetManager:link(b)
else
Logger.showFatal(string.format("跳转链接不存在:%s",a.data.dbData.go))
end
end
return b
end
_B(_M,"createTabSound",1950)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_web_csrank_task_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",3844)
function initCell(a)a:initLb()a:initIcon()end
function initLb(a)a.Label_name:setText(a.data.dbData.desc)a:refreshLb()end
_B(_M,"initIcon",2)
function refreshLb(a)
if a.data.num>=a.data.dbData.limit then
a.Button_go:setVisible(false)
a.Image_finished:setVisible(true)
a.Label_progress:setText(string.format(lang("translate_3545"),a.data.dbData.item_num,a.data.dbData.item_num))
else
a.Button_go:setVisible(true)
a.Image_finished:setVisible(false)
a.Label_progress:setText(string.format(lang("translate_3545"),a.data.progress,a.data.dbData.item_num))
end
a.Label_finish:setText(string.format(lang("translate_3546"),a.data.num,a.data.dbData.limit))
end
_B(_M,"dispose",994) end)
_R("game/modules/actKingContend/component/AchivementComponent",function(...) module(...,seeall("lib.Class"),_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
AchivementCell=_RM"actKingContend.cell.AchivementCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3055,"addNoter",2,"removeNoter",2,"dispose",994,"initLayout",2902,"initUI",153)
function initListView(a)
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_cell,AchivementCell,140,5,1,870,0)
end
_B(_M,"setData",3000,"updateData",1245,"setShow",938)
function refreshListView(a)
local b=a.proxy:sortAchiveListData(a.listData,a.stage_id)
a._listViewTaskAdapter:resetData(b)
a._listViewTaskAdapter:jumpToIndex(1)
end end)
_R("game/modules/actKingContend/component/GiftComponent",function(...) module(...,seeall("lib.Class"),_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
GiftCell=_RM"actKingContend.cell.GiftCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3055,"addNoter",2,"removeNoter",2,"dispose",994,"initLayout",2902)
function initListView(a)
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_cell,GiftCell,140,5,1,870,0)
end
_B(_M,"setData",3000,"initUI",153,"updateData",1245,"setShow",938)
function refreshListView(a)
a.proxy:sortGiftListData(a.listData,a.stage_id)
a._listViewTaskAdapter:resetData(a.listData)
a._listViewTaskAdapter:jumpToIndex(1)
end end)
_R("game/modules/actKingContend/component/PosComponent",function(...) module(...,seeall("lib.Class"),_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
PosCell=_RM"actKingContend.cell.PosCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3055,"addNoter",2,"removeNoter",2,"dispose",994,"initLayout",2902,"initUI",153)
function initListView(a)
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_cell,PosCell,140,5,1,870,0)
end
_B(_M,"setData",2026,"updateData",1245,"setShow",938,"refreshListView",2065) end)
_R("game/modules/actKingContend/component/RankComponent",function(...) module(...,seeall("lib.Class"),_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
RankCell=_RM"actKingContend.cell.RankCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3055,"addNoter",2,"removeNoter",2,"dispose",994,"initLayout",2902,"initUI",153)
function initListView(a)
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_cell,RankCell,140,5,1,870,0)
end
_B(_M,"setData",2026,"updateData",1245,"setShow",938,"refreshListView",2065) end)
_R("game/modules/actKingContend/component/StageComponent",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
super.ctor(a)
a._timeUnit=g.mainData.actKingContendData:getStageUnit()
a._last_stage,a.last_st=a._timeUnit:getCurClientStage()
a:addNoter()
a:initLayout()
end
_B(_M,"addNoter",2,"removeNoter",2)
function dispose(a)
a:removeNoter()
if a._openTimeTicker then
g.timerManager:removeTimer(a._openTimeTicker)
a._openTimeTicker=nil
end
super.dispose(a)
end
function initLayout(a)
a.component=g.baseJsonUI:new("UI_activity_web_csrank_left_des")
a:initWidgetVariables(a.component)
a:addChild(a.component)
end
function setData(a,b)a.data=b a:initUI()end
function initUI(a)
a:initLab()
a:_tickTimeText()
a:openTimer()
end
function initLab(a)
local b=a._timeUnit:getOpenTime()
local c=a._timeUnit:getEndTime()
local d=string.format("%s",os.date("%m.%d",b))
local e=string.format("%s",os.date("%m.%d",c))
a.Label_time2:setText(string.format("%s-%s",d,e))
end
_B(_M,"openTimer",5042)
function _tickTimeText(a)
a._stage,a.st=a._timeUnit:getCurClientStage()
if a._stage==g.actKingContendConst.ACT_OVER then
a.Label_remainingtime2:setText(lang("finished"))
a.Label_stage2:setText(lang("finished"))
a.Label_stage_time2:setText(lang("finished"))
a.data.lb:setText(lang("finished"))
return
end
local b=a._timeUnit:getEndTime()
local c=a._timeUnit:getSurPlusTimeFormat(b)
if a._stage==g.actKingContendConst.TURN_OVER then
a.Label_stage2:setText(lang("finished"))
a.Label_stage_time2:setText(lang("finished"))
a.data.lb:setText(lang("finished"))
a.Label_remainingtime2:setText(c)
return
end
local d=a._timeUnit:getStageTimeTb()
local e=d[a._stage]
local f=e.end_time
local h=a._timeUnit:getSurPlusTimeFormat(f)
a.Label_remainingtime2:setText(c)
a.Label_stage2:setText(string.format(lang("translate_3543"),a._stage))
a.Label_stage_time2:setText(h)
a:checkStageChange()
if a.cur_stage_index==a._stage then
a:refreshStageSt()
end
end
function refreshStageSt(a)
a.data.lb:setVisible(true)
if a.cur_stage_index==99 then
a.data.lb:setVisible(false)
elseif a._stage>a.cur_stage_index then
a.data.lb:setText(lang("finished"))
elseif a._stage==a.cur_stage_index then
if a.st==g.actKingContendConst.STATUS_NORMAL then
a.data.lb:setText(lang("ui_4171"))
elseif a.st==g.actKingContendConst.STATUS_STAT then
a.data.lb:setText(lang("translate_3544"))
end
else
Logger.showFatal("error:当前选中的页签比当前的阶段还要大")
end
end
function checkStageChange(a)
a._stage,a.st=a._timeUnit:getCurClientStage()
if a._stage~=a._last_stage then
sendNotification(g.noteConst.NOTE_KC_STAGE_CHANGE)
a._last_stage=a._stage
end
if a.last_st~=a.st then
sendNotification(g.noteConst.NOTE_KC_REFRESH_REDPOINT)
a.last_st=a.st
end
end
function switchStageTab(a,b)a.cur_stage_index=b a:refreshStageSt()end end)
_R("game/modules/actKingContend/component/TaskComponent",function(...) module(...,seeall("lib.Class"),_PS)
ActKingContendProxy=_RM"actKingContend.ActKingContendProxy"
TaskCell=_RM"actKingContend.cell.TaskCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3055,"addNoter",2,"removeNoter",2,"dispose",994,"initLayout",2902,"initUI",153)
function initListView(a)
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_cell,TaskCell,134,5,1,760,0)
end
_B(_M,"setData",2026,"updateData",1245,"setShow",938)
function refreshListView(a)
a.proxy:sortTaskListData(a.listData,a.stage_id)
a._listViewTaskAdapter:resetData(a.listData)
a._listViewTaskAdapter:jumpToIndex(1)
end end)
_R("game/modules/actKingContend/struct/CompStageInfo",function(...) module(...,_SM"actKingContend.struct.base.Composite",_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.stage_id=b.stage_id
a.score=b.score
a.percent=b.percent
a.rank=b.rank
end
function addScore(a,b)a.score=a.score+b end end)
_R("game/modules/actKingContend/struct/LeafAchivementDto",function(...) module(...,_SM"actKingContend.struct.base.Leaf",_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.achive_id=b.achive_id
a.dbData=b.dbData
a.isGet=b.isGet
end
function setReceive(a,b)a.isGet=b end
function getReceive(a)return a.isGet end
function getRecieveSt(a,b)
local c=2
if a.isGet then
c=g.actKingContendConst.RECEIVED
elseif b>=a.dbData.request then
c=g.actKingContendConst.ACHIVE_GAIN_ST.CAN_RECEIVE
else
c=g.actKingContendConst.ACHIVE_GAIN_ST.NOT_ACHIVED
end
return c
end end)
_R("game/modules/actKingContend/struct/LeafGiftDto",function(...) module(...,_SM"actKingContend.struct.base.Leaf",_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.gift_id=b.gift_id
a.dbData=b.dbData
a.buy_num=b.buy_num
a.gain_num=b.gain_num
a.ids=b.ids or{}
a.select_ids={}
a:initSelectIds()
end
function initSelectIds(a)
local b={}
for c,d in ipairs(a.dbData.group_type)do
if d==1 then
b[c]=1
else
b[c]=a.ids[c]
end
end
a.select_ids=b
end
function setSelectIds(a,b)a.select_ids=b end
function getSelectIds(a)return a.select_ids end
function getBuyNum(a)return a.buy_num end
function setBuyNum(a,b)if b>a.dbData.limit then b=a.dbData.limit end a.buy_num=b end
function getGainNum(a)return a.gain_num end
function setGainNum(a,b)a.gain_num=b end end)
_R("game/modules/actKingContend/struct/LeafPosDto",function(...) module(...,_SM"actKingContend.struct.base.Leaf",_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.pos_id=b.pos_id
a.serverId=b.serverId
a.pid=b.pid
a.utid=b.utid
a.dressId=b.dressId
a.avatorId=b.avatorId
a.name=b.name
a.score=b.score
a.quality=b.quality
a.titleId=b.titleId
a.fightForce=b.fightForce
a.vip=b.vip
a.plat=b.plat
a.guildName=b.guildName
a.level=b.level
a.htid=b.htid
a.uid=b.uid
end end)
_R("game/modules/actKingContend/struct/LeafRankDto",function(...) module(...,_SM"actKingContend.struct.base.Leaf",_PS)
_B(_M,"ctor",950)
function initData(a,b)a.rank_id=b.rank_id a.dbData=b.dbData end end)
_R("game/modules/actKingContend/struct/LeafTaskDto",function(...) module(...,_SM"actKingContend.struct.base.Leaf",_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.task_id=b.task_id
a.dbData=b.dbData
a.progress=b.progress
a.num=b.num
end
function getProgress(a)return a.progress end
function setProgress(a,b)a.progress=b end
_B(_M,"getNum",93)
function setNum(a,b)a.num=b end end)
_R("game/modules/actKingContend/struct/TotalListInfo",function(...) module(...,_SM"actKingContend.struct.base.Composite",_PS)
_B(_M,"ctor",950)
function initData(a,b)a.stage_id=b.stage_id a.percent=b.percent end end)
_R("game/modules/actKingContend/struct/base/Component",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950) end)
_R("game/modules/actKingContend/struct/base/Composite",function(...) module(...,_SM"actKingContend.struct.base.Component",_PS)
children=nil
member=nil
function ctor(a,...)
super.ctor(a,...)
a.children={}
a.member={}
end
function add(a,b,c)a.children[b]=c end
function remove(a,b)
if a.children[b]then
a.children[b]:dispose()
a.children[b]=nil
end
end
function get(a,b)return a.children[b]end
function addMember(a,b)table.insert(a.member,b)end
function removeMember(a,b)table.remove(a.member,b)end
function clearMember(a)a.member={}end
function getMember(a,b)return a.member[b]end end)
_R("game/modules/actKingContend/struct/base/Leaf",function(...) module(...,_SM"actKingContend.struct.base.Component",_PS)
_B(_M,"ctor",950,"initData",2) end)
_R("game/modules/actKingContend/unit/FestivalConfigUnit",function(...) module(...,seeall("lib.Class"),_PS)
function ctor(a)super.ctor(a)a._reader=g.festivalManager:getDb(a:getActivityName())end
_B(_M,"getActivityName",277)
function getReader(a)return a._reader or g.festivalManager:getDb(a:getActivityName())end
function getDbData(a,b)
if a._reader then
local c=a._reader:getRowById(tonumber(b))
return c
else
Logger.showWarning("g.festivalConst.ACTIVITY_KINGCONTEND web配置不存在")
return nil
end
end
function getAllIds(a)return a._reader and a._reader:getAllIds()or{}end
function getAllDbData(a)
if a._tDBData then
return a._tDBData
end
a._tDBData={}
if a._reader then
local b=a._reader:getAllIds()
for c,d in ipairs(b)do
a._tDBData[#a._tDBData+1]=a._reader:getRowById(d)
end
return a._tDBData
else
Logger.showFatal("g.festivalConst.ACTIVITY_KINGCONTEND web配置不存在")
end
end
function getDbByKey(a,b,c)
local d=a:getDbData(b)
local e=d[c]
return e
end
function getWebValueByKey(a,b)
if a._reader then
if a._reader[b]then
return a._reader[b]
else
Logger.showWarning(string.format("Web表:lordwar 中不存在%s字段",tostring(b)))
return nil
end
else
Logger.showWarning("CrossServerArenaConUnit self._reader不存在")
return nil
end
end end)
_R("game/modules/actKingContend/unit/StageUnit",function(...) module(...,seeall("lib.Class"),_PS)
FestivalConfigUnit=_RM"actKingContend.unit.FestivalConfigUnit"
OND_DAY=86400
_ins=nil
function ctor(a)super.ctor(a)a.festivalUnit=FestivalConfigUnit:new()end
function getNeedOpenTime(a)return a.festivalUnit:getWebValueByKey("needOpenTime")end
function getOpenTime(a)return a.festivalUnit:getWebValueByKey("startTime")end
function getEndTime(a)return a.festivalUnit:getWebValueByKey("endTime")end
function getSurPlusTimeFormat(a,b)
local c=g.timeManager:getServerTime()
local d=b-c
if d<0 then d=0 end
return g.timeUtil:getTimeStringBySecond(d)
end
function getStageCound(a)return#a.festivalUnit:getAllIds()end
function getStageTimeTb(a)
if a.stage_time_tb then return a.stage_time_tb end
local b=g.timeManager:getServerTime()
local c=a:getOpenTime()
local d=0
local e=a.festivalUnit:getAllIds()
local f=a.festivalUnit:getAllDbData()
a.stage_time_tb={}
a.stage_time_tb[e[1]]={}
a.stage_time_tb[e[1]].start_time=c
a.stage_time_tb[e[1]].stat_time=c+f[1].time_1
a.stage_time_tb[e[1]].end_time=a.stage_time_tb[e[1]].stat_time+f[1].time_2
for h=1,#e-2 do
local i={}
i.start_time=a.stage_time_tb[e[h]].end_time
i.stat_time=i.start_time+f[h+1].time_1
i.end_time=i.stat_time+f[h+1].time_2
a.stage_time_tb[e[h+1]]=i
end
return a.stage_time_tb
end
function getCurClientStage(a)
local b=g.timeManager:getServerTime()
local c=a:getStageTimeTb()
local d=a.festivalUnit:getAllIds()
if b>a:getEndTime()then
return g.actKingContendConst.ACT_OVER
end
if b>c[#c].end_time then
return g.actKingContendConst.TURN_OVER
end
for e=#d-1,1,-1 do
local f=d[e]
local h=g.actKingContendConst.STATUS_NORMAL
if b>=c[f].start_time then
if b>=c[f].stat_time then
h=g.actKingContendConst.STATUS_STAT
end
return f,h
end
end
end end)
