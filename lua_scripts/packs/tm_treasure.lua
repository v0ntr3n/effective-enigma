local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/treasure/TreasurePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
TreasureProxy=_RT"treasure.TreasureProxy"
TreasureFcCell=_RT"treasure.cell.TreasureFcCell"
TreasureCopyCell=_RT"treasure.cell.TreasureCopyCell"
TreasureMHTCell=_RT"treasure.cell.TreasureMHTCell"
TreasureConst=_RT"treasure.const.TreasureConst"
function getName(a)return g.panelNameConst_TM.treasurePanel end
function ctor(a,b,c)
super.ctor(a)
a.proxy=TreasureProxy:ins()
g.mainData_TM.treasureData:resetState()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:loadRes()
a:initData()
a:_initLayout()
a:panelReady()
a:_addNoter()
end
function _addNoter(a)
regNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESHFREE,a.refreshPanel,a)
regNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESH_REDPOINT,a.refreshPanel,a)
end
function _removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESHFREE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESHFREE,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESH_REDPOINT,a)then
removeNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESH_REDPOINT,a)
end
end
_B(_M,"loadRes",2,"removeRes",2,"createTabEvent",2621,"createTabSound",1938)
function initData(a)a.curType=TreasureConst.TREASURE_TYPE_FC end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_tm_progress_reward_main")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
end
function initPanel(a)
a:initListView()
a:initTabBtns()
a:refreshRedPoint()
end
function refreshPanel(a)
a:refreshLabel()
a:refreshRedPoint()
a:refreshListView()
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_button,nil,122,8,1)
end
function initTabBtns(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0x95,0x56,0x18),ccc3(0x5c,0x33,0x20))
local b={}
b[a.Button_battle]=function()
a.curType=TreasureConst.TREASURE_TYPE_FC
a:showSubPanel()
end
b[a.Button_copy]=function()
a.curType=TreasureConst.TREASURE_TYPE_COPY
a:showSubPanel()
end
b[a.Button_dota]=function()
a.curType=TreasureConst.TREASURE_TYPE_MHT
a:showSubPanel()
end
a.buttonList={a.Button_battle,a.Button_copy,a.Button_dota}
a.tabButtons:setAllDefaultSound()
a.tabButtons:setBtnList(a.buttonList)
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.buttonList[a.curType])
a:showSubPanel()
end
function showSubPanel(a)
a:refreshSelectLabel()
a:refreshLabel()
a:refreshListView()
end
function refreshSelectLabel(a)
a.Label_battle_select:setVisible(a.curType==TreasureConst.TREASURE_TYPE_FC)
a.Label_copy_select:setVisible(a.curType==TreasureConst.TREASURE_TYPE_COPY)
a.Label_dota_select:setVisible(a.curType==TreasureConst.TREASURE_TYPE_MHT)
a.Label_battle:setVisible(a.curType~=TreasureConst.TREASURE_TYPE_FC)
a.Label_copy:setVisible(a.curType~=TreasureConst.TREASURE_TYPE_COPY)
a.Label_dota:setVisible(a.curType~=TreasureConst.TREASURE_TYPE_MHT)
end
function refreshLabel(a)
if a.curType==TreasureConst.TREASURE_TYPE_FC then
a.Label_now_title:setText(lang("translate_4348"))
a.Label_nowNum:setText(g.mainData_TM.treasureData.taskData[TreasureConst.TREASURE_TYPE_FC])
elseif a.curType==TreasureConst.TREASURE_TYPE_COPY then
a.Label_now_title:setText(lang("translate_4349"))
local b=g.mainData_TM.treasureData.taskData[TreasureConst.TREASURE_TYPE_COPY]
if not b or b==0 then
a.Label_nowNum:setText(lang("ui_2017"))
return
end
local c=g.databaseManager_TM.copyReader:getCopyInfoById(b)
local d=g.databaseManager_TM.copyChapterReader:getCopyChapterInfoById(c.chapterId)
a.Label_nowNum:setText(string.format("%s %s",d.chapterName,c.name))
elseif a.curType==TreasureConst.TREASURE_TYPE_MHT then
local e=g.mainData_TM.treasureData.taskData[TreasureConst.TREASURE_TYPE_MHT]
a.Label_now_title:setText(lang("translate_4350"))
if not e or e==0 then
a.Label_nowNum:setText(0)
return
end
local f=g.mainData_TM.treasureData.taskData[TreasureConst.TREASURE_TYPE_MHT]-10000
a.Label_nowNum:setText(f)
end
end
function refreshListView(a)
local b=g.mainData_TM.treasureData:getDataByType(a.curType)
table.sort(b,function(a,b)
return a:getSortValue()>b:getSortValue()
end)
a._listViewAdapter:regCellCreater(a:creaCell(),a)
a._listViewAdapter:resetData(b)
end
function creaCell(a)
if a.curType==TreasureConst.TREASURE_TYPE_FC then
return a.cellCreaterFcFunc
elseif a.curType==TreasureConst.TREASURE_TYPE_COPY then
return a.cellCreaterCopyFunc
elseif a.curType==TreasureConst.TREASURE_TYPE_MHT then
return a.cellCreaterMHTFunc
end
end
function cellCreaterFcFunc(a)
local b=TreasureFcCell:new()
b:setCellType("TreasureFcCell")
return b
end
function cellCreaterCopyFunc(a)
local b=TreasureCopyCell:new()
b:setCellType("TreasureCopyCell")
return b
end
function cellCreaterMHTFunc(a)
local b=TreasureMHTCell:new()
b:setCellType("TreasureMHTCell")
return b
end
function refreshRedPoint(a)
a.Image_red_battle:setVisible(g.mainData_TM.treasureData:checkRpNode1())
a.Image_red_copy:setVisible(g.mainData_TM.treasureData:checkRpNode2())
a.Image_red_dota:setVisible(g.mainData_TM.treasureData:checkRpNode3())
end
function dispose(a)
a:_removeNoter()
a:removeRes()
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/treasure/TreasureProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.treasureData}end
function sendRecReward(a,b,c)
g.network:sendMsg(
g.netConst_TM.CS_TREASURE_RECREWARD,
function(a,d)
if a=="ok"then
b.isRec=true
local e=g.databaseManager_TM.treasureProgresRewardReader:getRowById(b.id).reward
g.rewardManager_TM:addRewardsByFixTb(e,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager_TM:showInfo(e)
g.mainData_TM.treasureData:refreshStage()
sendNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESHFREE)
if c then c()end
elseif a=="received"then
g.alertSuspend:showAlert(lang("activity_binding_reward"))
end
end,
{b.id}
)
end end)
_R("game/game_TM/modules_TM/treasure/cell/RewardCell",function(...) module(...,_SM"activity.actVip.ActivityVipItem",_PS)
_B(_M,"ctor",223)
function createIcon(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory_TM:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(10,0))
if a._icon.setNumFontSize then
a._icon:setNumFontSize(14)
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end end)
_R("game/game_TM/modules_TM/treasure/cell/TreasureCopyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TreasureProxy=_RT"treasure.TreasureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"treasure.cell.RewardCell"
_B(_M,"ctor",2417,"getProxy",247)
_BT(_M,"createEventTable",5216)
_B(_M,"createTabSound",3363)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_tm_progress_reward_copy")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",4580)
function initCell(a)a:initView()end
_B(_M,"initView",4536,"cellCreater",4099,"updateCell",7181,"refreshList",1391,"setReNodeState",2,"dispose",224) end)
_R("game/game_TM/modules_TM/treasure/cell/TreasureFcCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TreasureProxy=_RT"treasure.TreasureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"treasure.cell.RewardCell"
_B(_M,"ctor",2417,"getProxy",247)
function createEventTable(a)
local b={}
b["Button_get"]=function()
a.proxy:sendRecReward(a.dto)
end
return b
end
_B(_M,"createTabSound",1945)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_tm_progress_reward_battle")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",4580)
function initCell(a)a:initView()end
_B(_M,"initView",4536,"cellCreater",4099)
function updateCell(a)
a.Label_des:setText(a.dto.dbData.desc)
if a.dto.isRec then
a.Image_get:setVisible(true)
a.Image_not_done:setVisible(false)
a.Button_get:setVisible(false)
else
a.Image_get:setVisible(false)
if a.dto:canRec()then
a.Button_get:setVisible(true)
a.Image_not_done:setVisible(false)
else
a.Button_get:setVisible(false)
a.Image_not_done:setVisible(true)
end
end
a:refreshList()
end
_B(_M,"refreshList",1391,"setReNodeState",2,"dispose",224) end)
_R("game/game_TM/modules_TM/treasure/cell/TreasureMHTCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TreasureProxy=_RT"treasure.TreasureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RT"treasure.cell.RewardCell"
_B(_M,"ctor",2417,"getProxy",247)
_BT(_M,"createEventTable",5216)
_B(_M,"createTabSound",3363)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_tm_progress_reward_dota")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",4580)
function initCell(a)a:initView()end
_B(_M,"initView",4536,"cellCreater",4099,"updateCell",7181,"refreshList",1391,"setReNodeState",2,"dispose",224) end)
_R("game/game_TM/modules_TM/treasure/const/TreasureConst",function(...) module(...,const,_PS)TREASURE_TYPE_FC=1 TREASURE_TYPE_COPY=2 TREASURE_TYPE_MHT=3 end)
