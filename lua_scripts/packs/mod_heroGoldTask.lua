local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroGoldTask/HeroGoldTaskDailyItem",function(...) module(...,_SU"BaseUI",_PS)
heroGoldTaskData=g.mainData.heroGoldTaskData
heroGoldTaskProxy=_RM("heroGoldTask.HeroGoldTaskProxy"):ins()
COLOR_TABLE={
{0x08,0x8F,0x21},
{0x08,0x8F,0x21},
{0x09,0x7E,0xB5},
{0x9C,0x15,0xBE},
{0xB7,0x5A,0x00},
{0xCB,0x00,0x00},
}
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)a.parent=b a:initLayout()end
_B(_M,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroGoldTask_dailyItem")
a:addChild(a.panel)
a.panel:setPosition(ccp(-213,-215))
a:setSize(a.panel:getSize())
a.bgImg=a.panel:getUIByName("Image_bg")
a.iconImg=a.panel:getUIByName("Image_icon")
a.frameImg=a.panel:getUIByName("Image_frame")
a.titleLab=a.panel:getUIByName("Label_title")
a.desLab=a.panel:getUIByName("Label_des")
a.progressLab=a.panel:getUIByName("Label_progress")
a.acceptBtn=a.panel:getUIByName("Button_accept")
a.gotoBtn=a.panel:getUIByName("Button_goto")
a.donateBtn=a.panel:getUIByName("Button_donate")
a.donateLab=a.panel:getUIByName("Label_donateItemNum")
a.getRewardBtn=a.panel:getUIByName("Button_getReward")
a.gottenImg=a.panel:getUIByName("Image_gotten")
a.score=a.panel:getUIByName("Label_rewardNum1")
a.rewardNum2=a.panel:getUIByName("Label_rewardNum2")
a.rewardImg2=a.panel:getUIByName("Image_reward2")
a.chooseWidget={}
a.chooseWidget[1]=a.acceptBtn
a.chooseWidget[2]=a.gotoBtn
a.chooseWidget[3]=a.donateBtn
a.chooseWidget[4]=a.getRewardBtn
a.chooseWidget[5]=a.gottenImg
a.rewardArm=UIEffectUtil:playArmature("xuanshangrenwuTX_lingqu",nil,ccp(0,0),0,a.getRewardBtn)
a.lanternArm=UIEffectUtil:playArmature("xuanshangrenwuTX_cheng",nil,ccp(0,0),0,a.bgImg)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=function(b,c)
if c==TOUCH_EVENT_BEGAN then
a.rewardArm:setScale(1.1)
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif c==TOUCH_EVENT_ENDED then
a.rewardArm:setScale(1)
heroGoldTaskProxy:getReward(a.data,1)
elseif c==TOUCH_EVENT_MOVED then
elseif c==TOUCH_EVENT_CANCELED then
a.rewardArm:setScale(1)
end
end
a.getRewardBtn:addTouchEventListener(b)
end
function setData(a,b,c)
a.index=c
a.data=b
local d=b.id
local e=g.databaseManager.heroGoldTaskDailyTaskReader:getRowById(d)
a.config=e
a.titleLab:setText(e.name)
a.desLab:setText(e.module_name)
a.desLab:setColor(ccc3(unpack(COLOR_TABLE[e.quality])))
a.score:setText(e.integral)
a.iconImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,e.task_icon))
a.frameImg:loadTexture(string.format("%sframe_%d.png",g.resPathConst.Frame,e.quality))
a.bgImg:loadTexture(string.format("%sheroGoldTask/dailyItemBg_%d.png",g.resPathConst.GameImage,e.quality))
if e.quality>4 then
a.lanternArm:setVisible(true)
else
a.lanternArm:setVisible(false)
end
if e.task_reward[1]then
a.rewardNum2:setVisible(true)
local f=g.itemFactory:getRecord(e.task_reward[1][2])
a.rewardImg2:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,f.small_pic))
a.rewardNum2:setText(e.task_reward[1][3])
else
a.rewardNum2:setVisible(false)
end
local h=b.progress
if b.progress>e.target_num then
h=e.target_num
end
a.progressLab:setText(string.format("%d/%d",h,e.target_num))
if a.index==heroGoldTaskData.currentIndex then
if b.progress>=e.target_num then
a:refreshChooseWidget(4)
else
if e.task_type==1 then
a:refreshChooseWidget(3)
else
a:refreshChooseWidget(2)
end
end
else
if b.isGottenReward==0 then
a:refreshChooseWidget(1)
if heroGoldTaskData.currentIndex then
a.acceptBtn:setTouchEnabled(false)
g.util:shader(a.acceptBtn,1,true)
else
a.acceptBtn:setTouchEnabled(true)
g.util:shader(a.acceptBtn,0,true)
end
else
a:refreshChooseWidget(5)
end
end
if e.task_type==1 then
a.donateLab:setVisible(true)
a.donateLab:setText(string.format(lang("translate_1723"),g.mainData.bagData:getNumByTempId(e.type_id[1])))
if g.mainData.bagData:getNumByTempId(e.type_id[1])<e.type_data[1]and(a.chooseState~=5)then
a.donateLab:setColor(ccc3(0xf8,0x1F,0x08))
else
a.donateLab:setText(string.format(lang("translate_1723"),g.mainData.bagData:getNumByTempId(e.type_id[1])))
a.donateLab:setColor(ccc3(0x6F,0x42,0x08))
end
else
a.donateLab:setVisible(false)
end
end
function refreshChooseWidget(a,b)
a.chooseState=b
for c,d in ipairs(a.chooseWidget)do
if c~=b then
d:setVisible(false)
else
d:setVisible(true)
end
end
end
function createTabSound(a)
local b={}
b["Button_accept"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_donate"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_accept"]=
function()
heroGoldTaskProxy:acceptTask(a.data,a.index)
end
b["Button_goto"]=
function()
g.linkTargetManager:linkById(a.config.link_target_id)
end
b["Button_donate"]=
function()
heroGoldTaskProxy:contribute(a.data)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/heroGoldTask/HeroGoldTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroGoldTaskDailyItem=_RM"heroGoldTask.HeroGoldTaskDailyItem"
HeroGoldTaskPlayerItem=_RM"heroGoldTask.HeroGoldTaskPlayerItem"
heroGoldTaskData=g.mainData.heroGoldTaskData
heroGoldTaskProxy=_RM("heroGoldTask.HeroGoldTaskProxy"):ins()
COLOR_NAME_TABLE={}
COLOR_NAME_TABLE[3]=lang("ui_1053")
COLOR_NAME_TABLE[4]=lang("ui_1054")
COLOR_NAME_TABLE[5]=lang("ui_1057")
function ctor(a,b,c)
super.ctor(a,b)
if heroGoldTaskData.state==heroGoldTaskData.STATE_WEEKEND and not heroGoldTaskData.top3List then
heroGoldTaskProxy:getTop3(function(...)a:initLayout()end)
else
a:initLayout()
end
end
_B(_M,"initLayout",2360)
function initPanel(a)
a.typeMap={}
a.panel=g.baseJsonUI:new("UI_heroGoldTask_main")
a:addWidget(a.panel)
a.dailyTaskPnl=a.panel:getUIByName("Panel_dailyTask")
a.top3Pnl=a.panel:getUIByName("Panel_top3")
a.weeklyRedP=a.panel:getUIByName("Image_weeklyTaskRedP")
a.taskLimitLab=a.panel:getUIByName("Label_taskLimit")
a.refreshBtn=a.panel:getUIByName("Button_refresh")
a.refreshFreeLab=a.panel:getUIByName("Label_refreshFree")
a.refreshCostLab=a.panel:getUIByName("Label_refreshCost")
a.ensureNumLab=a.panel:getUIByName("Label_ensureNum")
a.ensureQualityLab=a.panel:getUIByName("Label_ensureQuality")
a.lockLab=a.panel:getUIByName("Label_lock")
a.top3DesLab=a.panel:getUIByName("Label_end")
a.taskTb={}
for b=1,3 do
a.taskTb[b]=HeroGoldTaskDailyItem:new(a)
a.panel:getUIByName("Panel_dailyTask"..b):addChild(a.taskTb[b])
end
a.playerTb={}
for c=1,3 do
a.playerTb[c]=HeroGoldTaskPlayerItem:new(a)
a.panel:getUIByName("Panel_player"..c):addChild(a.playerTb[c])
end
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_weeklyTask"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_close"]=function()a:close()end
b["Button_rank"]=function()g.moduleManager.open(g.panelNameConst.heroGoldTaskRankListPanel)end
b["Button_intro"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,46)end
b["Button_weeklyTask"]=function()a:weeklyTaskHandler()end
b["Button_refresh"]=function()a:refreshHandler()end
return b
end
function weeklyTaskHandler(a)
if heroGoldTaskData.state~=heroGoldTaskData.STATE_NORMAL then
g.alertSuspend:showAlert(lang("translate_1717"))
else
g.moduleManager.open(g.panelNameConst.heroGoldTaskWeeklyPanel)
end
end
function refreshHandler(a)
local b=function()
a:setDataToUI()
end
if heroGoldTaskData.currentIndex then
g.alertManager:showAlert(lang("translate_1718"),function()heroGoldTaskProxy:refreshTask(b)end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))
else
local c=heroGoldTaskData.taskTable
local d=false
for e=1,3 do
local f=g.databaseManager.heroGoldTaskDailyTaskReader:getRowById(c[e].id)
if f.quality>4 and c[e].isGottenReward==0 then
d=true
break
end
end
if d then
g.alertManager:showAlert(lang("translate_1719"),function()heroGoldTaskProxy:refreshTask(b)end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))
else
heroGoldTaskProxy:refreshTask(b)
end
end
end
function setDataToUI(a)
local b=g.databaseManager.heroGoldTaskReader:getRowById(1)
if heroGoldTaskData.state==heroGoldTaskData.STATE_WEEKEND then
if not heroGoldTaskData.top3List then
return
end
a.dailyTaskPnl:setVisible(false)
a.top3Pnl:setVisible(true)
g.util.addLabelStroke(a.top3DesLab,ccc3(0x9c,0x31,0x01))
for c=1,3 do
local d=heroGoldTaskData.top3List or{}
a.playerTb[c]:setData(d[c],c)
end
else
local compNum=tonumber(heroGoldTaskData.completeNum)or 0
local freeRef=tonumber(heroGoldTaskData.freeRefreshNum)or 0
local normRef=tonumber(heroGoldTaskData.normalRefreshNum)or 0
local ensRef=tonumber(heroGoldTaskData.ensureRefreshNum)or 0
a.taskLimitLab:setText(string.format(lang("translate_1720"),compNum,b.task_limit))
if freeRef>=b.free_fresh then
a.refreshFreeLab:setVisible(false)
a.refreshCostLab:setVisible(true)
local e=g.util.getYByX(b.gold_fresh,normRef+1)[2]
a.refreshCostLab:setText(e)
else
a.refreshFreeLab:setVisible(true)
a.refreshCostLab:setVisible(false)
a.refreshFreeLab:setText(string.format(lang("translate_1721"),b.free_fresh-freeRef,b.free_fresh))
end
a.ensureNumLab:setText(math.max(0,b.ensure-ensRef))
a.dailyTaskPnl:setVisible(true)
a.top3Pnl:setVisible(false)
for f=1,3 do
a.taskTb[f]:setData(heroGoldTaskData.taskTable[f],f)
end
if heroGoldTaskData.state==heroGoldTaskData.STATE_REST then
a.lockLab:setVisible(true)
else
a.lockLab:setVisible(false)
end
end
local h=b.quality[1]
local i=ccc3(g.qualityColourConst.getColourByQualityId(h))
a.ensureNumLab:setColor(i)
a.ensureQualityLab:setColor(i)
a.ensureQualityLab:setText(string.format(lang("translate_1722"),COLOR_NAME_TABLE[h]))
a:refreshWeekRedP()
end
function refreshWeekRedP(a)
a.weeklyRedP:setVisible((heroGoldTaskData.state==heroGoldTaskData.STATE_NORMAL)and heroGoldTaskData.redPoint.weekRedP:getState())
end
function getName(a)return g.panelNameConst.heroGoldTaskPanel end
function regNote(a)
regNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_PANEL,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_HERO_GOLD_TASK_WEEKLY_REDP,a.refreshWeekRedP,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_PANEL,a)
removeNotification(g.noteConst.NOTE_HERO_GOLD_TASK_WEEKLY_REDP,a)
end
function loadRes(a)
g.assetManager:loadRes("common/xuanshangrenwuTX_cheng")
g.assetManager:loadRes("common/xuanshangrenwuTX_lingqu")
end
function removeRes(a)
g.assetManager:removeRes("common/xuanshangrenwuTX_cheng")
g.assetManager:removeRes("common/xuanshangrenwuTX_lingqu")
end
_B(_M,"clear",1687) end)
_R("game/modules/heroGoldTask/HeroGoldTaskPlayerItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroGoldTask_playerItem")
a:addChild(a.panel)
a.panel:setPosition(ccp(-155,0))
a:setSize(a.panel:getSize())
a.emptyLab=a.panel:getUIByName("Label_empty")
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.rankImg=a.panel:getUIByName("Image_rank")
a.heroSpinePnl=a.panel:getUIByName("Panel_hero_position")
a.nameLab=a.panel:getUIByName("Label_name")
a.scoreLab=a.panel:getUIByName("Label_jifen")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
a.index=c
a.data=b
a.rankImg:loadTexture(string.format("%sheroGoldTask/heroGoldTask_rank%d.png",g.resPathConst.GameImage,c))
if b then
a.emptyLab:setVisible(false)
a.heroPnl:setVisible(true)
a.nameLab:setText(string.format("%s.s%d",b.uname,b.server_id%10000))
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.scoreLab:setText(b.score)
a:removeSpine()
local d=b["dress_id"]
local e=b["utid"]
local f=g.databaseManager.heroReader:getInfoById(e)
local h=nil
local i=f["sex"]
if d then
local j=g.databaseManager.fashionReader:getRowById(d)
h=j["lihui_id"][i]
else
h=f["lh_id"]
end
if h then
a.heroSpine=g.spineSpriteManager:getLihuiSprite(h)
a.heroSpine:setAnchorPoint(ccp(0.5,0))
a.heroSpine:setScale(0.6)
a.heroSpinePnl:addChild(a.heroSpine)
end
else
a.emptyLab:setVisible(true)
a.heroPnl:setVisible(false)
end
end
function removeSpine(a)
if a.heroSpine then
a.heroSpine:dispose()
a.heroSpine:removeFromParentAndCleanup(true)
end
a.heroSpine=nil
end
_B(_M,"createTabSound",533,"createEventTable",533)
function dispose(a)a:removeSpine()super.dispose(a)end end)
_R("game/modules/heroGoldTask/HeroGoldTaskProxy",function(...) module(...,_SC"BaseProxy",_PS)
HeroGoldTaskUtil=_RM"heroGoldTask.HeroGoldTaskUtil"
heroGoldTaskData=g.mainData.heroGoldTaskData
_ins=nil;
_B(_M,"ins",1057)
function ctor(a)super.ctor(a)a.refreshCostChoose=false end
function getRankList(a,b)
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_GET_RANK_LIST,function(c,d)a:onGetRankList(c,b)end,{})
end
function onGetRankList(a,b,c)
for d,e in ipairs(b.rankList)do
e.rank_num=d
end
a.rankData=b.my
a.rankList=b.rankList
c()
end
function refreshTask(a,b)
local c=g.mainData.userdata
local d=g.databaseManager.heroGoldTaskReader:getRowById(1)
local e,f
if heroGoldTaskData.freeRefreshNum<d.free_fresh then
e=true
f=0
else
e=false
if heroGoldTaskData.normalRefreshNum<g.util.getYByX(d.gold_fresh_limit,c.vip)[2]then
f=g.util.getYByX(d.gold_fresh,heroGoldTaskData.normalRefreshNum+1)[2]
if f>c.gold then
g.alertSuspend:showAlert(lang("world_team_23"))
return
end
else
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("translate_1707"),tip2=lang("translate_1708")})
return
end
end
if heroGoldTaskData.completeNum>=d.task_limit then
g.alertSuspend:showAlert(lang("translate_1709"))
return
end
if e then
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_REFRESH_TASK,function(c,d)a:onRefreshTask(c,e,f,b)end,{})
else
if a.refreshCostChoose then
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_REFRESH_TASK,function(c,d)a:onRefreshTask(c,e,f,b)end,{})
else
local h={
title=lang("ui_1159"),
des=string.format(lang("translate_1710"),f),
choose=a.refreshCostChoose,
confirmFunc=function(c)
a.refreshCostChoose=c
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_REFRESH_TASK,function(c,d)a:onRefreshTask(c,e,f,b)end,{})
end,
}
g.alertManager:showChooseAlert(h)
end
end
end
function onRefreshTask(a,b,c,d,e)
local f=g.databaseManager.heroGoldTaskReader:getRowById(1)
heroGoldTaskData.taskTable=b.taskTable
heroGoldTaskData.currentIndex=nil
if c then
heroGoldTaskData.freeRefreshNum=heroGoldTaskData.freeRefreshNum+1
else
heroGoldTaskData.normalRefreshNum=heroGoldTaskData.normalRefreshNum+1
g.mainData.userdata:delAllGold(d)
end
heroGoldTaskData.ensureRefreshNum=heroGoldTaskData.ensureRefreshNum+1
if heroGoldTaskData.ensureRefreshNum>=f.ensure then
heroGoldTaskData.ensureRefreshNum=0
end
AudioEngine.playEffectByID(72)
e()
end
function acceptTask(a,b,c)
local d=g.databaseManager.heroGoldTaskReader:getRowById(1)
if heroGoldTaskData.currentIndex then
g.alertSuspend:showAlert(lang("translate_1711"))
elseif heroGoldTaskData.completeNum>=d.task_limit then
g.alertSuspend:showAlert(lang("translate_1709"))
else
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_ACCEPT_TASK,function(b,d)a:onAcceptTask(b,c)end,{b.id})
end
end
function onAcceptTask(a,b,c)
heroGoldTaskData.currentIndex=c
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("translate_1712"))
sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_PANEL)
end
function getReward(a,b,c)
if heroGoldTaskData.state~=heroGoldTaskData.STATE_NORMAL then
g.alertSuspend:showAlert(lang("translate_1713"))
return
end
local d=HeroGoldTaskUtil.getConfigById(b.id)
local e=d.task_reward
if g.util:checkBagsFullByRewards(e)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
else
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_GET_REWARD,function(d,f)a:onGetReward(d,b,c,e)end,{b.id})
end
end
function onGetReward(a,b,c,d,e)
local f=HeroGoldTaskUtil.getConfigById(c.id)
if d==1 then
heroGoldTaskData.currentIndex=nil
c.isGottenReward=1
local h=true
for i,j in ipairs(heroGoldTaskData.taskTable)do
if j.isGottenReward==0 then
h=false
break
end
end
if h then
heroGoldTaskData.taskTable=b.taskTable
end
heroGoldTaskData.completeNum=heroGoldTaskData.completeNum+1
else
c.isGottenReward=1
end
if e[1]then
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
else
g.alertSuspend:showAlert(string.format(lang("translate_1715"),f.integral))
end
if d==1 then
heroGoldTaskData.redPoint.dayRedP:refreshState()
sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_PANEL)
else
heroGoldTaskData.redPoint.weekRedP:refreshState()
sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_WEEKLY)
end
end
function contribute(a,b)
local c=HeroGoldTaskUtil.getConfigById(b.id)
if g.mainData.bagData:getNumByTempId(c.type_id[1])<c.type_data[1]then
g.alertSuspend:showAlert(lang("dzj_str_11"))
else
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_CONTRIBUTE,function(b,c)a:onContribute(b)end,{b.id})
g.loadingManager:showDataLoading("heroGoldTaskContribute")
end
end
function onContribute(a,b)
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("translate_1716"))
end
function getTop3(a,b)
g.network:sendMsg(g.netConst.CS_HERO_GOLD_TASK_GET_TOP3,function(c,d)a:onGetTop3(c,b)end,{})
end
function onGetTop3(a,b,c)
for d,e in ipairs(b.rankList)do
e.rank_num=d
end
heroGoldTaskData.top3List=b.rankList
c()
end
function enterPanel(a)
if g.mainData.heroGoldTaskData.err_code=="no team"then
g.alertSuspend:showAlert(lang("translate_3099"))
else
g.moduleManager.open(g.panelNameConst.heroGoldTaskPanel)
end
end end)
_R("game/modules/heroGoldTask/HeroGoldTaskRankListPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroGoldTaskRankListPersonalItem=_RM"heroGoldTask.HeroGoldTaskRankListPersonalItem"
HeroGoldTaskRankListRewardItem=_RM"heroGoldTask.HeroGoldTaskRankListRewardItem"
TabButtonList=_RU"TabButtonList"
heroGoldTaskProxy=_RM("heroGoldTask.HeroGoldTaskProxy"):ins()
function dispose(a)
if a.showLVA then
a.showLVA:dispose()
end
a.showLVA=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b)
heroGoldTaskProxy:getRankList(function()a:initLayout()end)
end
function initLayout(a)
a:initPanel()
a:setDataToUI()
a:setOutSideClose(true)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_heroGoldTask_rankList")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.personalBtn=a.panel:getUIByName("Button_personal")
a.rewardBtn=a.panel:getUIByName("Button_reward")
a.scoreLab=a.panel:getUIByName("Label_jifenNum")
a.rankLab=a.panel:getUIByName("Label_rankNum")
a.rankTLab=a.panel:getUIByName("Label_rankNum_target")
a.tabButtons=TabButtonList:new()
local b={a.personalBtn,a.rewardBtn}
local c={}
c[a.personalBtn]=function()a:swithHanlder(1)end
c[a.rewardBtn]=function()a:swithHanlder(2)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLV=a.panel:getUIByName("ListView_show")
a.cellTb={HeroGoldTaskRankListPersonalItem,HeroGoldTaskRankListRewardItem}
a.hightTb={140,168}
end
function setDataToUI(a)
local b=g.databaseManager.heroGoldTaskRankReader:getAllIds()
local c={}
for d=1,#b do
c[d]=g.databaseManager.heroGoldTaskRankReader:getRowById(b[d])
end
a.rewardData=c
a.tabButtons:setDefaultSelect(a.personalBtn)
a:swithHanlder(1)
local e=heroGoldTaskProxy.rankData
a.scoreLab:setText(e.score)
a.rankLab:setText(e.rank)
local f=g.util:getRankSection(g.databaseManager.heroGoldTaskRankReader,e.rank)-1
if f==0 then
f=1
end
a.rankTLab:setText(g.databaseManager.heroGoldTaskRankReader:getRowById(f).rank[2])
end
function swithHanlder(a,b)
local c=a.cellTb[b]
local d=a.hightTb[b]
a.showLVA:regUI(a.showLV,c,d,5,1,750)
if b==1 then
a.showLVA:resetData(heroGoldTaskProxy.rankList)
else
a.showLVA:resetData(a.rewardData)
end
end
_B(_M,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.heroGoldTaskRankListPanel end end)
_R("game/modules/heroGoldTask/HeroGoldTaskRankListPersonalItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
function dispose(a)
a._panel=nil
a:removeHeadIcon()
super.dispose(a)
end
_B(_M,"removeHeadIcon",2228)
function getContentPanel(a)return g.baseJsonUI:new("UI_heroGoldTask_rankListPersonalCell")end
function ctor(a,b,...)super.ctor(a)a:initLayout()end
_B(_M,"initLayout",7020)
function refreshContent(a)
a._img_legion_head:setVisible(false)
a:removeHeadIcon()
local b=ccc3(0x1d,0xd7,0xfd)
local c=string.format(".s%s",(tonumber(a.data.server_id)or 1)%10000)
a._lb_name:setText(a.data.uname..c)
b=ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality))
a._lb_score:setText(a.data.score)
a._lb_fighting:setText(a.data.fight_force)
a:addHeadIcon()
a._lb_name:setColor(b)
end
_B(_M,"addHeadIcon",6269) end)
_R("game/modules/heroGoldTask/HeroGoldTaskRankListRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroGoldTask_rankListRewardCell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.rankLab=a.panel:getUIByName("Label_rank")
g.util.addLabelStroke(a.rankLab)
a.rewardLV=a.panel:getUIByName("ListView_rewards")
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
if not a._data then
return
end
local d=a._data["rank"]
if d then
local e=d[1]
local f=d[2]
if e==f then
a.rankLab:setText(lang("ui_71")..e..lang("ui_142"))
else
a.rankLab:setText(lang("ui_71")..e.."-"..f..lang("ui_142"))
end
end
a.rewardLV:removeAllItems()
a.rewardLV:setItemsMargin(20)
for h,i in ipairs(a._data["reward"])do
local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.rewardLV:pushBackCustomItem(j)
end
end
_B(_M,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/heroGoldTask/HeroGoldTaskUtil",function(...) module(...,seeall("lib.Class"),_PS)DAILYTASK=1 WEEKLYTASK=2
function getTypeById(a)
if a>=500000000 and a<600000000 then
return DAILYTASK
elseif a>=600000000 and a<700000000 then
return WEEKLYTASK
end
end
function getConfigById(a)
if getTypeById(a)==DAILYTASK then
return g.databaseManager.heroGoldTaskDailyTaskReader:getRowById(a)
else
return g.databaseManager.heroGoldTaskWeeklyTaskReader:getRowById(a)
end
end end)
_R("game/modules/heroGoldTask/HeroGoldTaskWeeklyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
heroGoldTaskData=g.mainData.heroGoldTaskData
heroGoldTaskProxy=_RM("heroGoldTask.HeroGoldTaskProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroGoldTask_weeklyItem")
a:addChild(a.panel)
a.iconImg=a.panel:getUIByName("Image_icon")
a.desLab=a.panel:getUIByName("Label_des")
a.progressLab=a.panel:getUIByName("Label_progress")
a.getBtn=a.panel:getUIByName("Button_get")
a.gotoBtn=a.panel:getUIByName("Button_goto")
a.gottenImg=a.panel:getUIByName("Image_gotten")
a.score=a.panel:getUIByName("Label_rewardNum1")
a.rewardNum2=a.panel:getUIByName("Label_rewardNum2")
a.rewardImg2=a.panel:getUIByName("Image_reward2")
a.chooseWidget={}
a.chooseWidget[1]=a.gotoBtn
a.chooseWidget[2]=a.getBtn
a.chooseWidget[3]=a.gottenImg
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=b.id
local e=g.databaseManager.heroGoldTaskWeeklyTaskReader:getRowById(d)
a.config=e
a.desLab:setText(e.module_name)
a.score:setText(e.integral)
if e.task_reward[1]then
a.rewardNum2:setVisible(true)
local f=g.itemFactory:getRecord(e.task_reward[1][2])
a.rewardImg2:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,f.small_pic))
a.rewardNum2:setText(e.task_reward[1][3])
else
a.rewardNum2:setVisible(false)
end
local h=b.progress
if b.progress>e.target_num then
h=e.target_num
end
a.progressLab:setText(string.format("%d/%d",h,e.target_num))
a.iconImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,e.task_icon))
if b.progress>=e.target_num then
if b.isGottenReward==0 then
a:refreshChooseWidget(2)
else
a:refreshChooseWidget(3)
end
else
a:refreshChooseWidget(1)
end
end
_B(_M,"refreshChooseWidget",4128,"createTabSound",3363)
function createEventTable(a)
local b={}
b["Button_goto"]=
function()
g.linkTargetManager:linkById(a.config.link_target_id)
end
b["Button_get"]=
function()
heroGoldTaskProxy:getReward(a.data,2)
end
return b
end
_B(_M,"clearData",222,"dispose",224) end)
_R("game/modules/heroGoldTask/HeroGoldTaskWeeklyPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroGoldTaskWeeklyItem=_RM"heroGoldTask.HeroGoldTaskWeeklyItem"
heroGoldTaskData=g.mainData.heroGoldTaskData
_B(_M,"ctor",4520)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_heroGoldTask_weekly")
a:addWidget(a.panel)
a.titleLab=a.panel:getUIByName("Label_title")
local b=a.panel:getUIByName("ListView_main")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.mainLVA=ListViewWithBaseCellAdapter:new()
a.mainLVA:regUI(b,HeroGoldTaskWeeklyItem,102,5,1,760)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
local b=g.databaseManager.heroGoldTaskWeeklyTaskReader:getAllIds()
local c=heroGoldTaskData.weeklyTask
local d={}
for e=1,#b do
d[e]=c[b[e]]
end
a.weekData=d
a:resetData()
end
function resetData(a)
local b=function(a,b)
if a.isGottenReward==b.isGottenReward then
if a.isGottenReward==1 then
return a.id<b.id
else
local c=(a.progress>=g.databaseManager.heroGoldTaskWeeklyTaskReader:getRowById(a.id).target_num)
local d=(b.progress>=g.databaseManager.heroGoldTaskWeeklyTaskReader:getRowById(b.id).target_num)
if c==d then
return a.id<b.id
elseif c then
return true
else
return false
end
end
else
return a.isGottenReward<b.isGottenReward
end
end
table.sort(a.weekData,b)
a.mainLVA:resetData(a.weekData)
end
_B(_M,"createTabSound",533,"createEventTable",533)
function getName(a)return g.panelNameConst.heroGoldTaskWeeklyPanel end
function regNote(a)
regNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_WEEKLY,a.setDataToUI,a)
end
function removeNote(a)removeNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_WEEKLY,a)end
_B(_M,"loadRes",2,"removeRes",2,"clear",3560) end)
