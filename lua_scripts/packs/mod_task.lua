local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/task/TaskBoxRewardListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",212) end)
_R("game/modules/task/TaskBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
proxy=_RM("copy.CopyProxy"):ins()
ListItem=_RM"task.TaskBoxRewardListItem"
TaskConsts=_RM"task.TaskConsts"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AchievementProxy=_RM"achievement.AchievementProxy"
TaskProxy=_RM"task.TaskProxy"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
_info=nil
function ctor(a,b,c)
super.ctor(a)
if c.type==TaskConsts.ACHIEVEMENT_TYPE then
a._proxy=AchievementProxy:ins()
else
a._proxy=TaskProxy:ins()
end
a._data=c
a._info=c.info
a._type=c.type
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_task_boxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_show"),ListItem,95,27)
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._info.reward
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
a._scoreLbl=a._panel:getUIByName("Label_score")
a._scoreLbl:setText(a._info.score)
local c=a._panel:getUIByName("Label_title")
local d=a._panel:getUIByName("Label_tips1")
if a._type==TaskConsts.ACHIEVEMENT_TYPE then
c:setText(lang("shen_99"))
d:setText(lang("shen_100"))
else
c:setText(lang("shen_101"))
d:setText(lang("shen_102"))
end
local e=a._panel:getUIByName("Button_gain")
e:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)
if a._proxy:isBoxGotRewards(a._info.id)then
local f=ImageView:create()
f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
f:setScale(0.75)
e:getParent():addChild(f)
f:setPosition(ccp(e:getPositionX(),e:getPositionY()))
e:setVisible(false)
a._scoreLbl:setColor(ccc3(0,255,0))
else
local h=a._proxy:getScore()
if h>=a._info.score then
e:setTouchEnabled(true)
g.util:shader(e,0)
a._scoreLbl:setColor(ccc3(0,255,0))
else
e:setTouchEnabled(false)
g.util:shader(e,1)
a._scoreLbl:setColor(ccc3(255,0,0))
end
end
end
_B(_M,"_createEventTab",2623,"_createTabSound",1943)
function _getReward(a)
local b=function()
if a._data and a._data.cb then a._data.cb()end
a:close()
end
a._proxy:getBoxReward(a._info,b)
end
function getName(a)return g.panelNameConst.taskBoxRewardPanel end
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7518) end)
_R("game/modules/task/TaskConsts",function(...) module(...,const)
DAILY_TASK_TYPE=0
MAIN_TASK_TYPE=1
ACHIEVEMENT_TYPE=2
STATUS_CAN_ACCEPT=1
STATUS_ACCEPT=2
STATUS_CAN_SUBMIT=3
STATUS_COMPLETE=4 end)
_R("game/modules/task/TaskLinkManager",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"link",1251,"getLinkType",737) end)
_R("game/modules/task/TaskListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
Dialog=_RM("dialog.EnDialogProxy"):ins()
TaskProxy=_RM"task.TaskProxy"
TaskConsts=_RM"task.TaskConsts"
LinkTargetTypeConst=_RC"LinkTargetTypeConst"
TaskNote=_RC"TaskNote"
TaskLinkManager=_RM"task.TaskLinkManager"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"task.TaskRewardListItem"
_proxy=nil
_taskDto=nil
_template=nil
_imgBg=nil
_imgIcon=nil
_lblTitle=nil
_lblDesc=nil
_lblProgress_num=nil
_btnGain=nil
_lblProgress=nil
_btnLink=nil
_removeItemCb=nil
_scoreLbl=nil
function ctor(a,b,...)
a.items={}
a._proxy=TaskProxy:ins()
a._template=nil
a._taskDto=nil
a._removeItemCb=nil
a._imgBg=nil
a._imgIcon=nil
a._lblTitle=nil
a._lblDesc=nil
a._lblProgress_num=nil
a._btnGain=nil
a._lblProgress=nil
a._progressTitleLbl=nil
a._btnLink=nil
a._scoreLbl=nil
super.ctor(a,b,...)
a:setSize(CCSize(695,125));
end
function dataChange(a)
local b=a._taskDto.completeNum
if a._taskDto.targetNum~=0 and a._taskDto.targetNum~=nil then
if b>a._taskDto.targetNum then
b=a._taskDto.targetNum
end
a._lblProgress_num:setText(string.format("(%d/",b))
a._lblProgress:setText(string.format("%d)",a._taskDto.targetNum))
else
a._lblProgress:setText(" ")
a._lblProgress_num:setText(" ")
end
local c=nil
if a._taskDto.completeNum>=a._taskDto.targetNum then
a._btnLink:setVisible(false)
a._btnGain:setVisible(true)
else
a._btnLink:setVisible(a:_isShowLinkBtn())
a._btnGain:setVisible(false)
end
if a._gotImg then
a._gotImg:setVisible(false)
end
if a._taskDto.status==TaskConsts.STATUS_COMPLETE then
a._btnLink:setVisible(false)
a._btnGain:setVisible(false)
if a._gotImg then
a._gotImg:setVisible(true)
else
a._gotImg=ImageView:create()
a._gotImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
a._gotImg:setScale(0.75)
a._btnGain:getParent():addChild(a._gotImg)
a._gotImg:setPosition(ccp(a._btnGain:getPositionX(),a._btnGain:getPositionY()))
end
g.util:shader(a._template,1,true)
else
g.util:shader(a._template,0,true)
end
end
function setData(a,b,c)
super.setData(a,b,c)
a:_initTemplate(b)
a._taskDto=a._proxy:getTaskDto(b)
a.rewards={}
a._lblTitle:setText(a._taskDto.name)
if a._taskDto.icon then a:createIcon(a._taskDto.icon[1])end
a._scoreLbl:setText(a._taskDto.score)
a._listViewAdapter:resetData(a._taskDto.rewards)
a:_dealRewardLbl()
a:dataChange()
end
_B(_M,"createIcon",6788)
function _dealRewardLbl(a)
a:removeItems()
local b=a._template:getUIByName("Label_reward")
local c=lang("shen_6")
local d={24,0,a._taskDto.score}
local e=a:getRewardIcon(d)
a:addChild(e)
e:setPosition(ccp(230,20))
table.insert(a.items,e)
table.insert(a.rewards,d)
local f=0
for h,i in ipairs(a._taskDto.rewards)do
local j=a:getRewardIcon(i)
table.insert(a.rewards,i)
a:addChild(j)
table.insert(a.items,j)
f=230+h*130
j:setPosition(ccp(f,20))
end
d={g.priceTypeConst.EXP,0,a._taskDto:getExpRewardByLevel(g.mainData.userdata.level)}
table.insert(a.rewards,d)
e=a:getRewardIcon(d)
a:addChild(e)
f=f+130
e:setPosition(ccp(f,20))
table.insert(a.items,e)
local k=a._taskDto.superCheckInScore
if true and k then
d={g.priceTypeConst.SUPER_CHECK_IN_SCORE,0,a._taskDto.superCheckInScore}
table.insert(a.rewards,d)
e=a:getRewardIcon(d)
a:addChild(e)
f=f+130
e:setPosition(ccp(f,20))
table.insert(a.items,e)
end
b:setText(c)
end
_B(_M,"removeItems",4763)
function getRewardIcon(a,b)
local c=a:createLayer()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_6,false)
c:addChild(d)
d:setBgVisible(false)
local e=Label:create()
e:setAnchorPoint(CCPoint(0,0));
e:setFontSize(22)
e:setColor(ccc3(0xec,0xd7,0xb7));
e:setText(b[3])
e:setPosition(ccp(52,5))
c:addChild(e)
return c
end
_B(_M,"createLayer",1857)
function _isShowLinkBtn(a)
local b=TaskLinkManager.getLinkType(a._taskDto.linkId)
if b then return true end
return false
end
function _initTemplate(a)
if a._template then return end
a._template=g.baseJsonUI:new("UI_task_listItem")
a._lblTitle=a._template:getUIByName("Label_title")
a._lblProgress=a._template:getUIByName("Label_progress")
a._lblProgress_num=a._template:getUIByName("Label_progress_num");
a._progressPanel=a._template:getUIByName("Panel_progress")
a._imgScore=a._template:getUIByName("Image_score")
a._imgScore:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_xin"))
a._imgBg=a._template:getUIByName("Image_bg")
a._imgIcon=a._template:getUIByName("Panel_position")
a._scoreLbl=a._template:getUIByName("Label_score")
a._btnLink=a._template:getUIByName("Button_link")
a._btnGain=a._template:getUIByName("Button_gain")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._template:getUIByName("ListView_reward"),ListItem,60,27)
a._template:addEvent(a:createTabEvent())
a._template:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a._template)
end
_B(_M,"_dialogCb",218)
function _taskComplete(a)a._proxy:completeTask(a._taskDto,function()a:_completeCb()end)end
function _completeCb(a)
g.rewardListInfoManager:showInfo(a.rewards)
if a._taskDto.openCopyChapters~=nil then
g.mainData.copyData:openChapters(a._taskDto.openCopyChapters)
end
if a._taskDto.openDialogId~=nil then
Dialog:showDialog(a._taskDto.openDialogId,function()a:_dialogCb()end)
else
a:_dialogCb()
end
end
function dispose(a)
a._proxy=nil
a._template=nil
a._taskDto=nil
a._removeItemCb=nil
a._imgBg=nil
a._imgIcon=nil
a._lblTitle=nil
a._lblDesc=nil
a._lblProgress=nil
a._btnLink=nil
super.dispose(a)
end
function createTabEvent(a)
local b={}
b["Button_link"]=function(...)TaskLinkManager.link(a._taskDto.linkId,a._taskDto.linkData)end
b["Button_gain"]=function(...)a:_taskComplete()end
return b
end
_B(_M,"createTabSound",3367) end)
_R("game/modules/task/TaskPanel",function()return function(...) module(...,_SU"BasePanel",_PS)ListItem=_RM"task.TaskListItem"AchievementListItem=_RM"achievement.AchievementListItem"TabButtonList=require"ui.TabButtonList"TaskConsts=_RM"task.TaskConsts"TaskProxy=_RM"task.TaskProxy"achievementProxy=_RM("achievement.AchievementProxy"):ins()TaskNote=_RC"TaskNote"ActWeeklyProxy=_RM("activity.actWeekly.ActWeeklyProxy"):ins()ActMonthlyProxy=_RM("activity.actWeekly.ActMonthlyProxy"):ins()ActBeautyProxy=_RM("activity.actWeekly.ActBeautyProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"TaskScoreProgressUI=_RM"task.TaskScoreProgressUI"COPY_BOX_ARMATURE_URL_MU="common/baoxiangTX_A_1"_proxy=nil _panel=nil _listView=nil _lblTitle=nil _tab1=nil _tab2=nil _tabButtons=nil _progressController=nil _scoreLbl=nil
function ctor(a,b,c)g.assetManager:loadRes(COPY_BOX_ARMATURE_URL_MU)sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)super.ctor(a,b)a._proxy=TaskProxy:ins()a._panel=nil a._listView=nil a._lblTitle=nil a._tab1=nil a._tab2=nil a._taskIndex=nil a._achievementIndex=nil a._tabButtons=nil a._progressController=nil a._selectedType=nil a._scoreLbl=nil a:_initLayout()a._proxy:checkDataAvialable(function(...)a:_dataReady()a:reOpen(c)a:addNoter()end)end
function _initLayout(a)g.stat.sendStat(g.pointConst.POINT_TASK)a._panel=g.baseJsonUI:new"UI_task"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._scrollView=a._panel:getUIByName"ScrollView_progress"a._listView=a._panel:getUIByName"ListView_show"a._tab1=a._panel:getUIByName"Button_tab1"a._tab1:setTitleText(lang"task")a._tab2=a._panel:getUIByName"Button_tab2"a._tab2:setTitleText(lang"achievement")a._imgScore=a._panel:getUIByName"Image_score"a._scoreLbl=a._panel:getUIByName"Label_score"a._titleImg=a._panel:getUIByName"Image_title"a.superCheckComp=a._panel:getUIByName"Panel_superCheckComp"a.quickFetchBtn=a._panel:getUIByName"Button_quickFetch"a.superCheckInBtn=a._panel:getUIByName"Button_superCheckIn"a.superRedPImg=a._panel:getUIByName"Image_superRedP"a.superScoreLab=a._panel:getUIByName"Label_superScore"a._progressController=TaskScoreProgressUI:new()a._progressController:regProgressBar(a._panel:getUIByName"ProgressBar_progress")a._progressController:regProgressBarBg(a._panel:getUIByName"Image_progress_bg")a._progressController:regBoxContainer(a._panel:getUIByName"Panel_box")a._progressController:regProgressLbl(a._panel:getUIByName"Label_progress")a._tabButtons=TabButtonList:new()local b={}b[a._tab1]=function()a:_taskTabsHandler(TaskConsts.DAILY_TASK_TYPE)end b[a._tab2]=function()a:_achievementHandler()end a._tabButtons:setButtons(b)a._tabButtons:setAllDefaultSound()a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,115,10)a._listViewAdapter:setBoundariesGap(12,10)a._listViewAdapter:regCellCreater(a._cellCreater,a)a._lblScoreTitle=a._panel:getUIByName"Label_tips1"a.pl_position=a._panel:getUIByName"Panel_position"g.util.addLabelStroke(a._scoreLbl)a:setBlackBg()a:panelReady()end
function _initRedPoint(a)local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"local c=a._tab1:getSize()local d=ccp(c.width/2-5,c.height/2-20)a._redPoint1=ImageView:create()a._redPoint1:loadTexture(b)a._redPoint1:setPosition(d)a._tab1:addChild(a._redPoint1)a._redPoint2=ImageView:create()a._redPoint2:loadTexture(b)a._redPoint2:setPosition(d)a._tab2:addChild(a._redPoint2)end
function reOpen(a,b)if b and b.page==2 then a:_achievementHandler()a._tabButtons:setDefaultSelect(a._tab2)else a:_taskTabsHandler(TaskConsts.DAILY_TASK_TYPE)a._tabButtons:setDefaultSelect(a._tab1)end end
function _dataReady(a)a:_initRedPoint()a:_resetRedPoint()end
function _resetRedPoint(a)if a._redPoint1 then a._redPoint1:setVisible(g.mainData.dayTaskData.dayTaskRedP:getState())a._redPoint2:setVisible(g.mainData.achievementData.achievementRedP:getState())if g.mainData.superCheckInData:getIsOk()then a.superRedPImg:setVisible(g.mainData.superCheckInData.superCheckInRedP:getState())else a.superRedPImg:setVisible(false)end end end
function _achievementHandler(a)local function b()achievementProxy:checkScoreInfo(function()a:_taskTabsHandler(TaskConsts.ACHIEVEMENT_TYPE)end)end achievementProxy:checkDataAvialable(b)end
function _taskTabsHandler(a,b)if a._selectedType==b then return end a._selectedType=b if a.tempIcon then a.tempIcon:removeAllChildrenWithCleanup(true)a.tempIcon=nil end local c={25,0,1}if b==TaskConsts.ACHIEVEMENT_TYPE then a.quickFetchBtn:setVisible(true)a._taskIndex=a._listViewAdapter:getCurShowIndex()or 1 a._tab1:setTitleColor(ccc3(0xbf,0xa2,0x75))a._tab1:enableTitleStroke(ccc3(0x26,0x17,0x17),2,true)a._tab2:setTitleColor(ccc3(0xff,0xff,0xff))a._tab2:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a._imgScore:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_achievement_1"))a._progressController:resetType(b)a:_achievementChange(not a._achievementMotionComplete)a._lblScoreTitle:setText(lang"shen_103")if not a._achievementMotionComplete then a._achievementMotionComplete=true a:_startMotion()end a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_chengjiu"))else local d=g.mainData.userdata if true then a.quickFetchBtn:setVisible(true)else a.quickFetchBtn:setVisible(false)end c=nil a._achievementIndex=a._listViewAdapter:getCurShowIndex()or 1 a._tab2:setTitleColor(ccc3(0xbf,0xa2,0x75))a._tab2:enableTitleStroke(ccc3(0x26,0x17,0x17),2,true)a._tab1:setTitleColor(ccc3(0xff,0xff,0xff))a._tab1:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a._imgScore:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_xin_1"))a._proxy:selectedTaskTypeChange(b)a._progressController:resetType(b)a:_taskChange(not a._taskMotionComplete)a._lblScoreTitle:setText(lang"shen_104")if not a._taskMotionComplete then a._taskMotionComplete=true a:_startMotion()end a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_renwu"))a._scoreLbl:setPositionX(a.pl_position:getPositionX()-18)end a:refreshSuperCheckInUI()if c then a.tempIcon=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_6,false)a.tempIcon:setBgVisible(false)a.tempIcon:setAnchorPoint(CCPoint(.5,.5))a.pl_position:addChild(a.tempIcon)a._scoreLbl:setPositionX(a.pl_position:getPositionX()+25)end end
function refreshSuperCheckInUI(a)if a._selectedType==TaskConsts.DAILY_TASK_TYPE then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_122)then a.superCheckComp:setVisible(true)else a.superCheckComp:setVisible(false)end local b=g.mainData.userdata.level if false and b<g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_122).require_lv-5 then a.superCheckInBtn:setVisible(false)else a.superCheckInBtn:setVisible(true)end else a.superCheckComp:setVisible(false)a.superCheckInBtn:setVisible(false)end end
function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("TaskPanelCellType_"..a._selectedType)if d~=nil then return d end if a._selectedType==TaskConsts.ACHIEVEMENT_TYPE then d=AchievementListItem:new()else d=ListItem:new()end d:setCellType("TaskPanelCellType_"..a._selectedType)return d end
function backPanel(a)super.backPanel(a)a:_achievementChange()a:_taskChange()a:_resetRedPoint()end
function _achievementChange(a,b)local c=0 if a._selectedType==TaskConsts.ACHIEVEMENT_TYPE then local d=achievementProxy:getAchievementIds()a._listViewAdapter:resetData(d,nil,b)a._listViewAdapter:selectedIndex(1)c=achievementProxy:getScore()a._scoreLbl:setText(c)a._progressController:resetAchievement(c)local e=achievementProxy.canQuickFetch and achievementProxy:canQuickFetch()or false a.quickFetchBtn:setVisible(true)g.util:shader(a.quickFetchBtn,e and 0 or 1,true)a.quickFetchBtn:setTouchEnabled(e)end end
function _taskChange(a,b)local c=0 if a._selectedType~=TaskConsts.ACHIEVEMENT_TYPE then if not a._proxy._taskData then a._proxy:selectedTaskTypeChange(TaskConsts.DAILY_TASK_TYPE)end local d=false local e=a._proxy:getTaskIds()for f,h in ipairs(e)do local i=a._proxy:getTaskDto(h)if i and i.completeNum>=i.targetNum and i.status~=TaskConsts.STATUS_COMPLETE then d=true break end end c=a._proxy:getScore()local j=g.databaseManager.dayTaskPointReader local k=g.mainData.dayTaskData:getRefreshUserLevel()for l,m in ipairs(j:getAllIds())do local n=j:getInfoById(m,k)if n and n.reward and#n.reward>0 and not g.mainData.dayTaskData:isBoxGotReward(n.id)and c>=n.score then d=true end end a.quickFetchBtn:setVisible(true)if d then g.util:shader(a.quickFetchBtn,0,true)a.quickFetchBtn:setTouchEnabled(true)else g.util:shader(a.quickFetchBtn,1,true)a.quickFetchBtn:setTouchEnabled(false)end local o=a._proxy:getTaskIds()a._listViewAdapter:resetData(o,nil,b)a._listViewAdapter:selectedIndex(1)a._scoreLbl:setText(c)a._progressController:resetTotalScore(c)local p=g.mainData.dayTaskData.super_checkin_score local q=g.databaseManager.superCheckInConfigReader:getRowById(1).require_activePoint a.superScoreLab:setText(string.format("%d/%d",p,q))if p<q then a.superScoreLab:setColor(ccc3(0xff,0x0,0x05))else a.superScoreLab:setColor(ccc3(0xff,0xf8,0xd0))end end end
_B(_M,"_startMotion",605)
function _removeListItem(a,b)g.tipsManager:showTextTips(lang"shen_105")a._listView:removeItem(a._listView:getIndex(b))end
function createTabEvent(a)local b={}b.Button_exit=function(...)ActWeeklyProxy:updateTaskNum()ActMonthlyProxy:updateTaskNum()ActBeautyProxy:updateTaskNum()a:close()end b.Button_quickFetch=function(...)if a._selectedType==TaskConsts.ACHIEVEMENT_TYPE then if achievementProxy.quickFetch then achievementProxy:quickFetch()end else a._proxy:quickFetch()end end b.Button_superCheckIn=function(...)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_122,true)then g.moduleManager.open(g.panelNameConst.superCheckInPanel)end end return b end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_tab1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_tab2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_quickFetch=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_superCheckIn=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function addNoter(a)regNotification(TaskNote.TASK_UPDATE_NOTE,a._taskChange,a)regNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE,a._achievementChange,a)regNotification(TaskNote.RED_POINT_UPDATE_NOTE,function(b)a:_resetRedPoint()end,a)end
function removeNoter(a)removeNotification(TaskNote.TASK_UPDATE_NOTE,a)removeNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE,a)removeNotification(TaskNote.RED_POINT_UPDATE_NOTE,a)end
function clear(a)g.assetManager:removeRes(COPY_BOX_ARMATURE_URL_MU)sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)a:removeNoter()a._proxy=nil a._panel=nil a._listView=nil a._lblTitle=nil a._tab1=nil a._tab2=nil a._tabButtons=nil super.clear(a)end
function getName(a)return g.panelNameConst.taskPanel end
_B(_M,"isNeedBlackBg",8)
pcall(function()if ListItem then function ListItem.dataChange(a)local b=a._taskDto.completeNum if a._taskDto.targetNum~=0 and a._taskDto.targetNum~=nil then if b>a._taskDto.targetNum then b=a._taskDto.targetNum end a._lblProgress_num:setText(string.format("(%d/",tonumber(b)or 0))a._lblProgress:setText(string.format("%d)",tonumber(a._taskDto.targetNum)or 0))else a._lblProgress:setText" "a._lblProgress_num:setText" "end if a._taskDto.completeNum>=a._taskDto.targetNum then a._btnLink:setVisible(false)a._btnLink:setTouchEnabled(false)a._btnGain:setVisible(true)a._btnGain:setTouchEnabled(true)else local c=a:_isShowLinkBtn()a._btnLink:setVisible(c)a._btnLink:setTouchEnabled(c)a._btnGain:setVisible(false)a._btnGain:setTouchEnabled(false)end if a._gotImg then a._gotImg:setVisible(false)end if a._taskDto.status==TaskConsts.STATUS_COMPLETE then a._btnLink:setVisible(false)a._btnLink:setTouchEnabled(false)a._btnGain:setVisible(false)a._btnGain:setTouchEnabled(false)if a._gotImg then a._gotImg:setVisible(true)else a._gotImg=ImageView:create()a._gotImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))a._gotImg:setScale(.75)a._btnGain:getParent():addChild(a._gotImg)a._gotImg:setPosition(ccp(a._btnGain:getPositionX(),a._btnGain:getPositionY()))end g.util:shader(a._template,1,true)else g.util:shader(a._template,0,true)end end function ListItem._completeCb(a)pcall(function()g.rewardListInfoManager:showInfo(a.rewards)end)if a._taskDto.openCopyChapters~=nil then g.mainData.copyData:openChapters(a._taskDto.openCopyChapters)end if a._taskDto.openDialogId~=nil and ListItem.Dialog then ListItem.Dialog:showDialog(a._taskDto.openDialogId,function()a:_dialogCb()end)else a:_dialogCb()end end end if AchievementListItem then function AchievementListItem.dataChange(a)local b=g.mainData.achievementData:getCompleteNum(a._dto.id)if a._dto.targetNum~=0 and a._dto.targetNum~=nil then if b>a._dto.targetNum then b=a._dto.targetNum end a._lblProgress_num:setText(string.format("(%d/",tonumber(b)or 0))a._lblProgress:setText(string.format("%d)",tonumber(a._dto.targetNum)or 0))else a._lblProgress:setText" "a._lblProgress_num:setText" "end if b>=a._dto.targetNum then a._btnLink:setVisible(false)a._btnLink:setTouchEnabled(false)a._btnGain:setVisible(true)a._btnGain:setTouchEnabled(true)else local c=a:_isShowLinkBtn()a._btnLink:setVisible(c)a._btnLink:setTouchEnabled(c)a._btnGain:setVisible(false)a._btnGain:setTouchEnabled(false)end if a._gotImg then a._gotImg:setVisible(false)end if a._proxy:getDtoStatus(a._dto)==TaskConsts.STATUS_COMPLETE then a._btnLink:setVisible(false)a._btnLink:setTouchEnabled(false)a._btnGain:setVisible(false)a._btnGain:setTouchEnabled(false)if a._gotImg then a._gotImg:setVisible(true)else a._gotImg=ImageView:create()a._gotImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))a._gotImg:setScale(.75)a._btnGain:getParent():addChild(a._gotImg)a._gotImg:setPosition(ccp(a._btnGain:getPositionX(),a._btnGain:getPositionY()))end g.util:shader(a._template,1,true)else g.util:shader(a._template,0,true)end end function AchievementListItem._completeCb(a)pcall(function()g.rewardListInfoManager:showInfo(a.rewards)end)if a._dto.openCopyChapters~=nil then g.mainData.copyData:openChapters(a._dto.openCopyChapters)end if a._dto.openDialogId~=nil and AchievementListItem.Dialog then AchievementListItem.Dialog:showDialog(a._dto.openDialogId,function()a:_dialogCb()end)else a:_dialogCb()end end end local a=_RM"task.TaskBoxRewardPanel"if a then function a._getReward(a)if a._isClaiming then return end if a._proxy:isBoxGotRewards(a._info.id)then a:close()return end a._isClaiming=true local b=function()a._isClaiming=false if a._data and a._data.cb then a._data.cb()end a:close()end a._proxy:getBoxReward(a._info,b)end end end)if not _patchedDeepAudit3V1_scripts_game_modules_task_TaskPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_task_TaskPanel_lua=true pcall(function()local a,b=pcall(require,"game.modules.task.TaskBoxRewardPanel")if a and type(b)=="table"then function b._getReward(a)local b=os.time()if a._isClaiming and a._claimingUntil and b<a._claimingUntil then return end if not a._info or not a._proxy then return end if a._proxy:isBoxGotRewards(a._info.id)then a._isClaiming=false a._claimingUntil=nil a:close()return end a._isClaiming=true a._claimingUntil=b+4 local c=function()a._isClaiming=false a._claimingUntil=nil if a._data and a._data.cb then a._data.cb()end a:close()end local d=function()a._isClaiming=false a._claimingUntil=nil end local e=a._proxy:getBoxReward(a._info,c,d)if e==false then a._isClaiming=false a._claimingUntil=nil end end local c=b.reOpen function b.reOpen(a,b)a._isClaiming=false a._claimingUntil=nil if c then return c(a,b)end end end end)end if not _patchedRecheck5TaskPanelV1 then _patchedRecheck5TaskPanelV1=true local e=_dataReady function _dataReady(a,...)if a._isDisposed or tolua.isnull(a)then return end return e(a,...)end local f=reOpen function reOpen(a,b)if a._isDisposed or tolua.isnull(a)or not a._tabButtons then return end return f(a,b)end function _resetRedPoint(a)if a._isDisposed or tolua.isnull(a)or not a._redPoint1 then return end local b=g.mainData and g.mainData.dayTaskData local c=g.mainData and g.mainData.achievementData local d=g.mainData and g.mainData.superCheckInData a._redPoint1:setVisible((b and b.dayTaskRedP and b.dayTaskRedP.getState and b.dayTaskRedP:getState())and true or false)if a._redPoint2 then a._redPoint2:setVisible((c and c.achievementRedP and c.achievementRedP.getState and c.achievementRedP:getState())and true or false)end if a.superRedPImg then if d and d.getIsOk and d:getIsOk()and d.superCheckInRedP then a.superRedPImg:setVisible(d.superCheckInRedP:getState()and true or false)else a.superRedPImg:setVisible(false)end end end local c=_taskChange function _taskChange(a,b)if a._isDisposed or tolua.isnull(a)or not a._proxy then return end if g.mainData and g.mainData.dayTaskData and g.mainData.dayTaskData.super_checkin_score==nil then g.mainData.dayTaskData.super_checkin_score=0 end local d=g.databaseManager and g.databaseManager.superCheckInConfigReader and g.databaseManager.superCheckInConfigReader:getRowById(1)if d and tonumber(d.require_activePoint)==nil then d.require_activePoint=100 end return c(a,b)end local b=_achievementHandler function _achievementHandler(a)if a._isDisposed or tolua.isnull(a)then return end achievementProxy:checkDataAvialable(function()if a._isDisposed or tolua.isnull(a)then return end achievementProxy:checkScoreInfo(function()if a._isDisposed or tolua.isnull(a)then return end a:_taskTabsHandler(TaskConsts.ACHIEVEMENT_TYPE)end)end)end end end end,true)
_R("game/modules/task/TaskProxy",function(...) module(...,_SC"BaseProxy",_PS)TaskDto=_RS"task.TaskDto"TaskConsts=_RM"task.TaskConsts"TaskNote=_RC"TaskNote"superCheckInData=nil _taskData=nil _selectedType=nil
function ctor(a)a._selectedType=TaskConsts.DAILY_TASK_TYPE a._taskData=g.mainData.dayTaskData a._quickFetchLockUntil=nil local function b(b)a:_taskUpdate(TaskConsts.MAIN_TASK_TYPE,b)end local function c(b)a:_taskUpdate(TaskConsts.DAILY_TASK_TYPE,b)end g.mainData.dayTaskData:bindSetter("isTaskDataChange",a._dayTaskOpen,a)super.ctor(a)end
_B(_M,"_dayTaskOpen",218)
function _taskUpdate(a,b,c)local d=a:_getTaskDataByType(b)d:taskUpdate(c)sendNotification(TaskNote.TASK_UPDATE_NOTE)end
function _getTaskDataByType(a,b)if b==TaskConsts.MAIN_TASK_TYPE then return g.mainData.taskData end return g.mainData.dayTaskData end
function selectedTaskTypeChange(a,b)a._selectedType=b a._taskData=a:_getTaskDataByType(b)end
function getScore(a)local b=a._taskData or g.mainData.dayTaskData return(b and b.score)or 0 end
function essentialData(a)return{g.mainData.userdata,g.mainData.dayTaskData}end
function _completeCb(a,b,c,d)local e=a._taskData or g.mainData.dayTaskData c:updateStatus(TaskConsts.STATUS_COMPLETE)if e and e.addScore then e:addScore(c.score)end g.mainData.heroFormationData:addExp2MajorHero(c:getExpRewardByLevel(g.mainData.userdata.level))g.rewardManager:addRewardsByFixTb(c.rewards,false)local f=c.superCheckInScore if f then g.rewardManager:addRewardsByFixTb({{g.priceTypeConst.SUPER_CHECK_IN_SCORE,0,c.superCheckInScore}},false)end AudioEngine.playEffectByID(428)if g.mainData and g.mainData.superCheckInData and g.mainData.superCheckInData:getIsOk()and g.mainData.superCheckInData.superCheckInRedP then g.mainData.superCheckInData.superCheckInRedP:refreshState()end if d~=nil then d()end sendNotification(TaskNote.TASK_UPDATE_NOTE)end
function quickFetch(a)if not a._taskData then a._selectedType=TaskConsts.DAILY_TASK_TYPE a._taskData=g.mainData.dayTaskData end local b=os.time()if a._quickFetchLockUntil and b<a._quickFetchLockUntil then return end local c={}local d={}local e=0 local f=a:getTaskIds()for h,i in ipairs(f)do local j=a:getTaskDto(i)if j and j.completeNum>=j.targetNum and j.status~=TaskConsts.STATUS_COMPLETE then table.insert(d,j)local k={}table.insert(k,{24,0,j.score})e=e+j.score for l,m in ipairs(j.rewards or{})do table.insert(k,m)end table.insert(k,{g.priceTypeConst.EXP,0,j:getExpRewardByLevel(g.mainData.userdata.level)})local n=j.superCheckInScore if n then table.insert(k,{g.priceTypeConst.SUPER_CHECK_IN_SCORE,0,j.superCheckInScore})end c=g.util:mergeTable(c,k)end end local o=g.databaseManager.dayTaskPointReader local p=e+a:getScore()local q={}local r=g.mainData.dayTaskData:getRefreshUserLevel()for s,t in ipairs(o:getAllIds())do local u=o:getInfoById(t,r)if u and u.reward and#u.reward>0 and not g.mainData.dayTaskData:isBoxGotReward(u.id)and p>=u.score then table.insert(q,u.id)c=g.util:mergeTable(c,u.reward)end end if#d==0 and#q==0 then return end c=g.util:mergeRewards(c)if g.util:checkBagsFullByRewards(c)then g.alertSuspend:showAlert(lang"translate_1714")return end local v=g.databaseManager.currentConfigReader.getRawConfig and g.databaseManager.currentConfigReader:getRawConfig()or nil local w=(v and v.missionDaily_QuickGet)or 35 if g.mainData.userdata.level<w then a:_seqQuickFetch(d,c,q)return end a._quickFetchLockUntil=b+3 g.network:sendMsg(g.netConst.CS_DAYTASK_QUICK_FETCH,function(b)a._quickFetchLockUntil=nil if b=="fail"or b=="err"or b==false or(type(b)=="table"and(b.err=="fail"or b.err=="err"))then a:_seqQuickFetch(d,c,q)else a:onQuickFetch(b,d,c,q)end end,{})end
function getTaskDto(a,b)local c=a._taskData or g.mainData.dayTaskData return c and c.taskList and c.taskList[b]or nil end
function isBoxGotRewards(a,b)local c=a._taskData or g.mainData.dayTaskData return c and c:isBoxGotReward(b)or false end
function checkIsReachScore(a,b)return b<=a:getScore()end
function getTaskIds(a)local b=a._taskData.taskList local c={}local d for e,f in pairs(b)do d=f if a:_isTaskCanShow(d)then table.insert(c,e)end end local function g(a,c)local d=b[a]local e=b[c]if d.status==e.status then return d.priority<e.priority end local f=d.status local g=e.status if f==TaskConsts.STATUS_COMPLETE then f=0 end if g==TaskConsts.STATUS_COMPLETE then g=0 end return f>g end table.sort(c,g)return c end
function _isTaskCanShow(a,b)return a._taskData:isTaskCanShow(b)end
_ins=nil
_B(_M,"ins",951)
function canQuickFetch(a)local b=a:getTaskIds()for c,d in ipairs(b)do local e=a:getTaskDto(d)if e and e.completeNum>=e.targetNum and e.status~=TaskConsts.STATUS_COMPLETE then return true end end local f=a:getScore()local h=g.databaseManager.dayTaskPointReader if h then local i=g.mainData.dayTaskData:getRefreshUserLevel()for j,k in ipairs(h:getAllIds())do local l=h:getInfoById(k,i)if l and l.reward and#l.reward>0 and not g.mainData.dayTaskData:isBoxGotReward(l.id)and f>=l.score then return true end end end return false end
if not _patchedDeepAudit3V1_scripts_game_modules_task_TaskProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_task_TaskProxy_lua=true function completeTask(a,b,c)if b==nil then return end a._completingTaskMap=a._completingTaskMap or{}local d=os.time()if a._completingTaskMap[b.id]and d<a._completingTaskMap[b.id]then return end if b.closeTime~=nil and b.closeTime<g.timeManager:getServerTime()then g.alertSuspend:showAlert(lang"shen_118")return end if g.util:checkBagsFullByRewards(b.rewards)then return end if b.completeNum<b.targetNum then g.alertSuspend:showAlert(lang"shen_119")return end if b.status==TaskConsts.STATUS_COMPLETE then return end local e=g.netConst.CS_DAYTASK_COMPLETE if a._selectedType==TaskConsts.MAIN_TASK_TYPE and not(g.mainData.dayTaskData and g.mainData.dayTaskData.taskList and g.mainData.dayTaskData.taskList[b.id]==b)then e=g.netConst.CS_TASK_COMPLETE end a._completingTaskMap[b.id]=d+3 g.network:sendMsg(e,function(d)a._completingTaskMap[b.id]=nil if d=="fail"or d=="err"or d==false or(type(d)=="table"and(d.err=="fail"or d.err=="err"))then return end a:_completeCb(d,b,c)end,{b.id})end function getBoxReward(a,b,c,d)if not b then if d then d()end return false end if not a._taskData then a._selectedType=TaskConsts.DAILY_TASK_TYPE a._taskData=g.mainData.dayTaskData end if a:isBoxGotRewards(b.id)then if d then d()end return false end local e=tonumber(b.score)or 0 if e>a:getScore()then g.alertSuspend:showAlert(string.format(lang"shen_106",e))if d then d()end return false end if g.util:checkBagsFullByRewards(b.reward)then if d then d()end return false end g.network:sendMsg(g.netConst.CS_DAYTASK_RECEIVE_ACTIVE_POINT,function(e)if e=="fail"or e=="err"or e==false or(type(e)=="table"and(e.err=="fail"or e.err=="err"))then if d then d()end return end g.rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=b.reward,noTouch=true})a._taskData:setBoxRewardGot(b.id)if c then c()end sendNotification(TaskNote.TASK_UPDATE_NOTE)end,{b.score})return true end function _seqQuickFetch(a,b,c,d)if#b==0 and#d==0 then return end a._quickFetchLockUntil=os.time()+5 local e=g.databaseManager.dayTaskPointReader local f=g.mainData.dayTaskData:getRefreshUserLevel()local h=g.mainData.userdata.level local i=1 local j=1 local k=a._taskData or g.mainData.dayTaskData local l={}local function m()a._quickFetchLockUntil=nil if#l>0 then local b=g.util:mergeRewards(l)g.rewardManager:addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=b,noTouch=true})AudioEngine.playEffectByID(428)end if g.mainData and g.mainData.superCheckInData and g.mainData.superCheckInData:getIsOk()and g.mainData.superCheckInData.superCheckInRedP then g.mainData.superCheckInData.superCheckInRedP:refreshState()end sendNotification(TaskNote.TASK_UPDATE_NOTE)end local function n()if j>#d then m()return end local b=d[j]j=j+1 local c=e:getInfoById(b,f)if not c or g.mainData.dayTaskData:isBoxGotReward(c.id)or a:getScore()<c.score then n()return end g.network:sendMsg(g.netConst.CS_DAYTASK_RECEIVE_ACTIVE_POINT,function(a)if a~="fail"and a~="err"and a~=false and not(type(a)=="table"and(a.err=="fail"or a.err=="err"))then g.mainData.dayTaskData:setBoxRewardGot(c.id)l=g.util:mergeTable(l,c.reward or{})end n()end,{c.score})end local function o()if i>#b then n()return end local a=b[i]i=i+1 if not a or a.status==TaskConsts.STATUS_COMPLETE then o()return end g.network:sendMsg(g.netConst.CS_DAYTASK_COMPLETE,function(b)if b~="fail"and b~="err"and b~=false and not(type(b)=="table"and(b.err=="fail"or b.err=="err"))then a:updateStatus(TaskConsts.STATUS_COMPLETE)if k and k.addScore then k:addScore(a.score)end local c=a:getExpRewardByLevel(h)g.mainData.heroFormationData:addExp2MajorHero(c)if a.openCopyChapters~=nil then g.mainData.copyData:openChapters(a.openCopyChapters)end table.insert(l,{24,0,a.score})for d,e in ipairs(a.rewards or{})do table.insert(l,e)end table.insert(l,{g.priceTypeConst.EXP,0,c})if a.superCheckInScore then table.insert(l,{g.priceTypeConst.SUPER_CHECK_IN_SCORE,0,a.superCheckInScore})end end o()end,{a.id})end o()end function onQuickFetch(a,b,c,d,e)a._quickFetchLockUntil=nil local f=a._taskData or g.mainData.dayTaskData local h=g.mainData.userdata.level for i,j in ipairs(c or{})do if j.status~=TaskConsts.STATUS_COMPLETE then j:updateStatus(TaskConsts.STATUS_COMPLETE)if f and f.addScore then f:addScore(j.score)end g.mainData.heroFormationData:addExp2MajorHero(j:getExpRewardByLevel(h))if j.openCopyChapters~=nil then g.mainData.copyData:openChapters(j.openCopyChapters)end end end for k,l in ipairs(e or{})do g.mainData.dayTaskData:setBoxRewardGot(l)end g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=d,noTouch=true})AudioEngine.playEffectByID(428)if g.mainData and g.mainData.superCheckInData and g.mainData.superCheckInData:getIsOk()and g.mainData.superCheckInData.superCheckInRedP then g.mainData.superCheckInData.superCheckInRedP:refreshState()end sendNotification(TaskNote.TASK_UPDATE_NOTE)end end _patchedStuck99TaskProxyV1=true end)
_A("game/modules/task/TaskRewardListItem","game/modules/achievement/AchievementRewardListItem")
_R("game/modules/task/TaskScorePointRewardBoxItem",function(...) module(...,_SU"BaseUI",_PS)TaskConsts=_RM"task.TaskConsts"TaskProxy=_RM"task.TaskProxy"AchievementProxy=_RM"achievement.AchievementProxy"
function ctor(a)a._template=g.baseJsonUI:new"UI_task_boxItem"a:addChild(a._template)a._template:setScale(.8)a._rewardBtn=a._template:getUIByName"Button_box"a._scoreLbl=a._template:getUIByName"Label_score"g.util.addLabelStroke(a._scoreLbl)a._scoreLbl:setPositionX(a._scoreLbl:getPositionX()-15)a._template:addEvent(a:_createEvents())a._template:addTouchBeginSoundMap(a:createTabSound())end
function _createEvents(a)local b={}b.Button_box=function()a:_boxHandler()end return b end
function createTabSound(a)local b={}b.Button_box=73 return b end
function _boxHandler(a)if not a._info or not a._info.reward or#a._info.reward==0 then return end if a._proxy:checkIsReachScore(a._info.score)and not a._proxy:isBoxGotRewards(a._info.id)then a._proxy:getBoxReward(a._info,function()a:update()end)return end g.moduleManager.open(g.panelNameConst.taskBoxRewardPanel,{type=a._type,info=a._info,cb=function()a:update()end})end
function setData(a,b,c,d)a._index=d if c==TaskConsts.DAILY_TASK_TYPE then a._isTask=true a._proxy=TaskProxy:ins()a._scoreLbl:setText(string.format(lang"shen_107",b.score))if#b.reward==0 then a:setVisible(false)else a:setVisible(true)end else a._isTask=false a._proxy=AchievementProxy:ins()a._scoreLbl:setText(string.format(lang"shen_108",b.score))end a._info=b a._type=c end
function update(a)if not a._info or not a._proxy then return end local b=a._proxy:checkIsReachScore(a._info.score)local c=a._proxy:isBoxGotRewards(a._info.id)a:_clearArmatureByIndex(1)if b then local d="public_box_4_full"local e="public_box_4_open"if a._isTask and a._index then d=string.format("public_box_%d_full",a._index)e=string.format("public_box_%d_open",a._index)end a._rewardBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,d))a._rewardBtn:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,e))if not c then pcall(function()a._armature1=CCArmature:create"baoxiangTX_A_1"if a._armature1 then a._armature1:setPosition(ccp(0,a._rewardBtn:getSize().height/2))local b=a._armature1:getAnimation()if b then b:play("baoxiangTX_A_1",-1,-1,1)end a._armature1:setScale(.8)a._rewardBtn:addNode(a._armature1)end end)end else local f="public_box_4_close"local h="public_box_4_open"if a._isTask and a._index then f=string.format("public_box_%d_close",a._index)h=string.format("public_box_%d_open",a._index)end a._rewardBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,f))a._rewardBtn:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,h))end a._rewardBtn:setBright(not c)a._rewardBtn:setTouchEnabled(true)end
function _clearArmatureByIndex(a,b)local c=string.format("_armature%d",b)local d=a[c]if d then if not tolua.isnull(d)then d:removeFromParentAndCleanup(true)end a[c]=nil end end
_B(_M,"createInstance",239)
function dispose(a)a:_clearArmatureByIndex(1)end end)
_R("game/modules/task/TaskScoreProgressUI",function(...) module(...,seeall("lib.Class"),_PS)
TaskScorePointRewardBoxItem=_RM"task.TaskScorePointRewardBoxItem"
TaskConsts=_RM"task.TaskConsts"
AchievementProxy=_RM"achievement.AchievementProxy"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
_maxScore=nil
function ctor(a)
super.ctor(a)
a._bar=nil
a._barBg=nil
a._boxContainer=nil
a._data=nil
a._items={}
a._maxScore=nil
end
function regProgressBar(a,b,c)a._bar=ProgressBarWithUI:new(b,c)end
function regProgressLbl(a,b)a._progressLbl=b end
_B(_M,"regProgressBarBg",547,"regBoxContainer",548)
function resetType(a,b)
a._type=b
if b==TaskConsts.ACHIEVEMENT_TYPE then
a._reader=g.databaseManager.achievementPointReader
a._maxScore=nil
a:_initAchievement()
else
if a._progressLbl then
a._progressLbl:setText("")
end
a._reader=g.databaseManager.dayTaskPointReader
a._maxScore=g.databaseManager.currentConfigReader:getMaxDailyTaskScore()
a:_init()
end
end
function _initAchievement(a)
a._data=a._reader:getAllIds()
local b=g.mainData.userdata.level
local c=a._reader:getInfoById(a._data[#a._data],b)
local d=560
local e=d/2+12
for f,h in ipairs(a._items)do
h:setVisible(false)
h:setPositionX(10000)
end
for i,j in ipairs(a._data)do
if i==#a._data or(not AchievementProxy:ins():isBoxGotRewards(j))then
local k=nil
if a._items[1]then
k=a._items[1]
k:setVisible(true)
else
k=TaskScorePointRewardBoxItem:new()
a._boxContainer:addChild(k)
a._items[i]=k
end
k:setData(a._reader:getInfoById(j,g.mainData.dayTaskData:getRefreshUserLevel()),a._type,i)
k:setPosition(ccp(d/2,0))
break
end
end
end
function resetAchievement(a,b)
local c=0
local d=0
for e,f in ipairs(a._data)do
local h=a._reader:getInfoById(f,g.mainData.userdata.level)
if e==#a._data or(not AchievementProxy:ins():isBoxGotRewards(f))then
d=h.score
local i=nil
i=a._items[1]
i:setData(h,a._type)
i:update()
break
else
c=h.score
end
end
local j=0
if b>=d then
j=100
else
j=(b-c)/(d-c)*100
end
a._bar:setPercent(j)
if a._progressLbl then a._progressLbl:setText(string.format("%d/%d",b,d))end
end
function getWidth(a)return 731 end
function _init(a)
a._data=a._reader:getAllIds()
local b=g.mainData.userdata.level
if a._type==TaskConsts.DAILY_TASK_TYPE then
b=g.mainData.dayTaskData:getRefreshUserLevel()
end
local c=a._reader:getInfoById(a._data[#a._data],b)
local d=700
a.hide_box_num=0
for e,f in ipairs(a._data)do
local h=a._reader:getInfoById(f,g.mainData.dayTaskData:getRefreshUserLevel())
if(#h["reward"]==0)then
a.hide_box_num=a.hide_box_num+1
end
end
local i=d/(#a._data+1-a.hide_box_num)
for j,k in ipairs(a._items)do
k:setVisible(false)
end
for l,m in ipairs(a._data)do
local n=nil
if a._items[l]then
n=a._items[l]
n:setVisible(true)
else
n=TaskScorePointRewardBoxItem:new()
a._boxContainer:addChild(n)
a._items[l]=n
end
n:setData(a._reader:getInfoById(m,g.mainData.dayTaskData:getRefreshUserLevel()),a._type,l)
local o=i*l-350
n:setPosition(ccp(o,0))
end
end
function resetTotalScore(a,b)
local c=a._reader:getIndexByScore(b)
local d
if c>#a._data and a._maxScore then
d=a._maxScore
else
d=a._reader:getScoreById(a._data[c])
end
local e=#a._data-a.hide_box_num
if a._maxScore and a._maxScore~=a._reader:getScoreById(a._data[#a._data])then
e=e+1
end
local f=0
if c~=1 then
f=a._reader:getScoreById(a._data[c-1])
end
local g=d-f
local h=b-f
local i=(h/g+c-1)/e*100
if i>100 then i=100 end
a._bar:setPercent(i)
a:updata()
end
function updata(a)
for b in ipairs(a._data)do
local c=a._items[b]
if c then
c:update()
end
end
end end)
