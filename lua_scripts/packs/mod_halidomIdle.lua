local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/halidomIdle/HalidomIdlePanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
DragManager=require("game.manager.DragManager")
TabButtonList=_RU"TabButtonList"
HalidomIdleProxy=_RM"halidomIdle.HalidomIdleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HalidomIdleDragSlot=_RM"halidomIdle.component.HalidomIdleDragSlot"
HalidomIdleDragSlotItem=_RM"halidomIdle.component.HalidomIdleDragSlotItem"
HalidomIdleRewardCell=_RM"halidomIdle.cell.HalidomIdleRewardCell"
HalidomIdleListCell=_RM"halidomIdle.cell.HalidomIdleListCell"
HalidomIdleBagCell=_RM"halidomIdle.cell.HalidomIdleBagCell"
HalidomIdleSlotItem=_RM"halidomIdle.cell.HalidomIdleSlotItem"
HalidomIdlePreviewUI=_RM"halidomIdle.HalidomIdlePreviewUI"
function dispose(a)
a:_clearTimer()
g.mainData.halidomIdleData.isAutoRecvRewardTips=false
if a.proxy.checkRedPoint then
sendNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_RED_POINT)
end
for b,c in pairs(a.proxy.qualityEffectList)do
g.assetManager:removeRes("common/"..c)
end
g.assetManager:removeRes("common/halidom_idle_slot_effect")
g.assetManager:removeRes("common/frame_9")
g.assetManager:removeRes("common/frame_10")
g.assetManager:removeRes("common/frame_11")
g.assetManager:removeRes("common/frame_12")
a.proxy=nil
a:removeSlot()
a:removeNoter()
a:removeBindable()
a:removePreviewUI()
a.tab_listViewAdapter:dispose()
a.bag_listViewAdapter:dispose()
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a.proxy=HalidomIdleProxy:ins()
for c,d in pairs(a.proxy.qualityEffectList)do
g.assetManager:loadRes("common/"..d)
end
g.assetManager:loadRes("common/halidom_idle_slot_effect")
g.assetManager:loadRes("common/frame_9")
g.assetManager:loadRes("common/frame_10")
g.assetManager:loadRes("common/frame_11")
g.assetManager:loadRes("common/frame_12")
local e=1
a.proxy:checkDataAvialable(function()a:run(e)end)
end
function run(a,b)
a.lastReward=nil
a:initLayout()
a:selectedTabIndex(b)
a:resetBagList()
a:addPreviewUI()
a:addNoter()
a:addBindable()
a:_fastRecvChange()
a:panelReady()
g.mainData.halidomIdleData.isAutoRecvRewardTips=true
end
function addPreviewUI(a)
a.previewUI=HalidomIdlePreviewUI:new()
a:addWidget(a.previewUI)
a.previewUIIsShow=false
a.previewUI:setVisible(a.previewUIIsShow)
a.previewUI:setPosition(ccp(460,200))
a._previewLayout=Layout:create()
a._previewLayout:setSize(g.config.designSize)
g.selfAdaptationBgUtil.setLayoutScaleX(a._previewLayout)
a._previewLayout:setTouchEnabled(true)
a._previewLayout:addTouchEventListener(function(b,c)
if c==0 then
elseif c==2 then
a:clickPreviewHideHandler()
end
end)
a.previewUI:addChild(a._previewLayout)
a._previewLayout:setPosition(ccp(-460,-200))
a._previewLayout:setZOrder(-1);
end
function clickPreviewHideHandler(a)
a.previewUIIsShow=not a.previewUIIsShow
a.previewUI:setVisible(a.previewUIIsShow)
end
function removePreviewUI(a)
if a.previewUI then
a.previewUI:dispose()
a.previewUI:removeFromParentAndCleanup(true)
a.previewUI=nil
end
end
function addNoter(a)regNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_ITEM,a.resetItem,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_ITEM,a)end
function addBindable(a)
g.mainData.halidomIdleData:bindSetter("fast_recv",a._fastRecvChange,a)
g.mainData.halidomIdleData:bindSetter("card_end_time",a.resetWeekCradRed,a)
end
function removeBindable(a)
g.mainData.halidomIdleData:unbindSetter("fast_recv",a)
g.mainData.halidomIdleData:unbindSetter("card_end_time",a)
end
function _fastRecvChange(a)
local b=g.mainData.halidomIdleData.fast_recv
local c=a.proxy:fastRecvMaxNum()
a.Label_fast_returns_num:setText(string.format("%s/%s",b,c))
a.Image_fast_returns_red:setVisible(g.mainData.halidomIdleData:isFastRecvNumRp())
end
function resetItem(a,b)
local c=b.data
if a.tabId==c["id"]then return end
a:selectedTabIndex(c["id"])
end
function selectedTabIndex(a,b)
a.tabId=b
a:resetPage()
a.tab_listViewAdapter:selectedIndex(b)
a:addArmature(a.proxy:getTabList()[b])
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_bg")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_tab=a.panel:getUIByName("ListView_tab")
a.ListView_bag_show=a.panel:getUIByName("ListView_bag_show")
a.checkBox_btn=a.panel:getUIByName("CheckBox_tips_btn")
a.panel_bag=a.panel:getUIByName("Panel_bag")
a.panel_page=a.panel:getUIByName("Panel_page")
a.image_page_bg=a.panel:getUIByName("Image_page_bg")
a.Image_get_red=a.panel:getUIByName("Image_get_red")
a.Image_fast_returns_red=a.panel:getUIByName("Image_fast_returns_red")
a.Image_weekCrad_red=a.panel:getUIByName("Image_weekCrad_red")
a.Label_limit_time_des=a.panel:getUIByName("Label_limit_time_des")
a.Label_limit_time=a.panel:getUIByName("Label_limit_time")
a.Label_total_des=a.panel:getUIByName("Label_total_des")
a.Label_total_num=a.panel:getUIByName("Label_total_num")
a.Label_fast_returns=a.panel:getUIByName("Label_fast_returns")
a.Label_fast_returns_num=a.panel:getUIByName("Label_fast_returns_num")
a.ListView_reward_show=a.panel:getUIByName("ListView_reward_show")
a.Label_fast_returns_bt=a.panel:getUIByName("Label_fast_returns_bt")
a.Label_get_bt=a.panel:getUIByName("Label_get_bt")
local b=a.proxy:getConfigReader()
a.Label_limit_time:setText(string.format(lang("translate_4507"),math.floor((b.limit_time/3600)%3600)))
g.util.addLabelStroke(a.Label_fast_returns,ccc3(0x17,0x17,0x20))
g.util.addLabelStroke(a.Label_fast_returns_num,ccc3(0x17,0x17,0x20))
g.util.addLabelStroke(a.Label_fast_returns_bt,ccc3(0x4c,0x02,0x02))
g.util.addLabelStroke(a.Label_get_bt,ccc3(0x4c,0x02,0x02))
local function c(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
a.proxy.isShowEquipped=false
a:resetBagList()
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a.proxy.isShowEquipped=true
a:resetBagList()
end
end
a.checkBox_btn:setSelectedState(not a.proxy.isShowEquipped)
a.checkBox_btn:addEventListenerCheckBox(c)
a.tab_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.tab_listViewAdapter:regUI(a.ListView_tab,HalidomIdleListCell,137,37,1,137,0)
a.bag_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.bag_listViewAdapter:regUI(a.ListView_bag_show,HalidomIdleBagCell,80,15,2,80,15)
a.bag_listViewAdapter:regCellTouchCallBack(function(b,c)a:bagCellTouchCallBack(b,c)end)
a.reward_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.reward_listViewAdapter:regUI(a.ListView_reward_show,HalidomIdleRewardCell,70,0,1,70,0)
a:resetWeekCradRed()
a.rewardChange=true
a:_onTimerHandler()
a._timerId=g.timerManager:addTimer(1,a._onTimerHandler,nil,0,a)
end
_B(_M,"_clearTimer",3075,"_onTimerHandler",6909,"resetRewardList",6481)
function resetWeekCradRed(a)
local b=g.mainData.halidomIdleData:isGetCardDailyReward()
a.Image_weekCrad_red:setVisible(b)
end
function resetPage(a)a.tab_listViewAdapter:resetData(a.proxy:getTabList())a:resetSlot()end
_B(_M,"resetBagList",1874)
function resetSlot(a)
a:clearDragSlot()
a:removeSlot()
a.slotTab={}
local b=a.proxy:getSlotById(a.tabId)
for c,d in pairs(b)do
a.slotTab[c]=HalidomIdleSlotItem:new()
a.slotTab[c]:setIndex(a.tabId,c)
a.slotTab[c]:setData(d)
a.slotTab[c]:setScale(d["scale"]or 1)
a.slotTab[c]:setRefreshFun(function(b)a:refreshPagePanel(b)end)
a.panel_page:addChild(a.slotTab[c])
a:_addSlotEventFunc(a.slotTab[c])
a.slotTab[c]:setPosition(ccp(d["grid"][1],d["grid"][2]))
a.dragSlot[c]=a:creatDragSlot(a.slotTab[c],c)
end
local e=a:creatDragSlot(a.panel_bag,99999)
table.insert(a.dragSlot,e)
end
_B(_M,"refreshPagePanel",2027)
function refreshSlot(a)
local b=a.proxy:getSlotById(a.tabId)
for c,d in pairs(b)do
a.slotTab[c]:setData(d)
end
end
_B(_M,"clearDragSlot",5043,"_addSlotEventFunc",8255)
function creatDragSlot(a,b,c)
local d=HalidomIdleDragSlot:new()
local e=a.panel:convertToWorldSpace(ccp(0,0))
d:setOffset(e.x>0)
d:regUI(b)
d:setIndex(a.tabId,c)
return d
end
_B(_M,"removeSlot",4177)
function bagCellTouchCallBack(a,b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
a.isTips=false
if b.data:isEquipped()then
a.isTips=true
g.alertSuspend:showAlert(lang("translate_4508"))
return
end
a.fix=b:convertToNodeSpace(tolua.cast(b:getTouchStartPos(),"CCPoint"))
local d=a:creatDragTemp(b.data)
DragManager:ins():setSourceUI(b)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(b:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a.bag_listViewAdapter:setTouchMovedEnabled(false)
elseif c==TOUCH_EVENT_ENDED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
elseif c==TOUCH_EVENT_MOVED then
if a.isTips then return end
local e=tolua.cast(b:getTouchMovePos(),"CCPoint")
local f=ccp(e.x-a.fix.x,e.y-a.fix.y)
DragManager:ins():moveItem(f)
DragManager:ins():checkTouchOverSlot()
elseif c==TOUCH_EVENT_CANCELED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
end
end
function creatDragTemp(a,b)
local c=HalidomIdleDragSlotItem:new()
c:setData(b)
c:setAnchorPoint(CCPoint(0,0))
return c
end
_B(_M,"showAttrTips",2,"recvReward",5963)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_state"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,162)end
b["Button_weekCrad"]=function()g.moduleManager.open(g.panelNameConst.halidomIdleWeekCradPanel,{cbFun=function()a:resetWeekCradRed()end})end
b["Button_preview"]=function()
a.previewUI:resetData()
a.previewUIIsShow=not a.previewUIIsShow
a.previewUI:setVisible(a.previewUIIsShow)
end
b["Button_fast_returns"]=function()a.proxy:quickRecvReward()end
b["Button_get"]=function()a:recvReward()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_state"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_weekCrad"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fast_returns"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"addArmature",3750)
function getName(a)return g.panelNameConst.halidomIdlePanel end end)
_R("game/modules/halidomIdle/HalidomIdlePreviewUI",function(...) module(...,_SU"BaseUI",_PS)
HalidomIdleProxy=_RM"halidomIdle.HalidomIdleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HalidomIdlePreviewUICell=_RM"halidomIdle.cell.HalidomIdlePreviewUICell"
function dispose(a)
a.listViewAdapter:dispose()
a.proxy=nil
super.dispose(a)
end
function ctor(a)a.proxy=HalidomIdleProxy:ins()a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_output_preview")
a:addChild(a.panel)
a.ListView_output_show=a.panel:getUIByName("ListView_output_show")
a.Image_weekCrad_buff=a.panel:getUIByName("Image_weekCrad_buff")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.ListView_output_show,HalidomIdlePreviewUICell,60,0,1,60,0)
end
function resetData(a)
local b=g.mainData.halidomIdleData.card_end_time
a.isWeekCrad=b and b>0
a.Image_weekCrad_buff:setVisible(a.isWeekCrad)
a.privilegeAdd=a.proxy:getPrivilege2()
local c=a.proxy:getConfigReader()
local d=c.add_reward
local e={}
for f,h in ipairs(c.output_reward1)do
e[f]={}
e[f]["item"]=h
e[f]["num"]=a:getRewardNum(h,d[f])
e[f]["time"]=c.output_rewardTime[f]
end
a.listViewAdapter:resetData(e)
end
function getRewardNum(a,b,c)
local d=a.proxy:getEquippedNum()
local e=b[3]
local f=c[3]
local g=e+f*d
if a.isWeekCrad then
g=g*a.privilegeAdd
end
return g/100
end
_B(_M,"createInstance",239) end)
_R("game/modules/halidomIdle/HalidomIdleProxy",function(...) module(...,_SC"BaseProxy",_PS)
BagItemDTO=_RM"halidomIdle.dto.BagItemDTO"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._dbWeeklyReader=g.databaseManager.halidomIdleWeeklyPlanReader:getRowById(1)
a._dbConfigReader=g.databaseManager.halidomIdleConfigReader:getRowById(1)
a.qualityEffectList={}
a.qualityEffectList[5]="bright_book_cheng"
a.qualityEffectList[6]="bright_book_hong"
a.qualityEffectList[7]="bright_book_jin"
a.qualityEffectList[8]="bright_book_anjin"
a.qualityEffectList[9]="bright_book_zijin"
a.qualityEffectList[10]="bright_book_caijin_down"
a.qualityEffectList[11]="bright_book_panjin"
a.qualityEffectList[12]="bright_book_liujin"
end
function getConfigReader(a)return a._dbConfigReader end
function essentialData(a)return{g.mainData.halidomIdleData}end
function getTabList(a)
if a.allTab then return a.allTab end
a.allTab={}
local b=g.databaseManager.halidomIdleTabReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.halidomIdleTabReader:getRowById(d)
table.insert(a.allTab,e)
end
return a.allTab
end
function getHalidomMap(a)return g.mainData.halidomData.halidomMap end
function bagListByTabId(a,b)
local c=a:getTabList()
local d={}
local e=c[b]["quality"]
for f,g in pairs(a:getHalidomMap())do
local h=g["dbItem"]
if g.isActivate and h.quality>=e then
local i=BagItemDTO:new()
i:setRecord(g)
local j=i:isEquipped()
if a.isShowEquipped then
table.insert(d,i)
elseif not j then
table.insert(d,i)
end
end
end
return d
end
function getEquippedNum(a)
local b=g.mainData.halidomIdleData.slotData
local c=0
for d,e in pairs(b)do
for f,h in pairs(e)do
if h.slot_id~=0 then
c=c+1
end
end
end
return c
end
function getSlotById(a,b)return g.mainData.halidomIdleData.slotData[b]end
function addPageSlotData(a,b,c,d)
local e=g.mainData.halidomIdleData.slotData[b][c]
e:setData(d)
end
function delPageSlotData(a,b,c)local d=g.mainData.halidomIdleData.slotData[b][c]d:setData(0)end
function getPageSlotData(a,b,c)return g.mainData.halidomIdleData.slotData[b][c]end
function resetLastCalcuTime(a)
local b=g.timeManager:getServerTime()
g.mainData.halidomIdleData.last_calcu_time=b
end
function equipHalidom(a,b,c,d,e)
local f=function(b,c)a:onEquipHalidom(b,c,e)end
g.network:sendMsg(g.netConst.CS_HALIDOMCOLLECTION_EQUIPHALIDOM,f,{b,c,d})
end
function onEquipHalidom(a,b,c,d)
a:addPageSlotData(c[1],c[2],c[3])
a:resetLastCalcuTime()
g.mainData.halidomIdleData.cur_reward=b["reward"]
if d then d()end
sendNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_TABICON,c[1])
local e=g.qualityColourConst.getColorStrByQid(2)
local f=string.format(lang("translate_4504"),e)
g.alertSuspend:showRichTextAlert(f)
a.checkRedPoint=true
end
function unloadHalidom(a,b,c,d)
local e=function(b,c)a:onUnloadHalidom(b,c,d)end
g.network:sendMsg(g.netConst.CS_HALIDOMCOLLECTION_UNLOADHALIDOM,e,{b,c})
end
function onUnloadHalidom(a,b,c,d)
a:delPageSlotData(c[1],c[2])
a:resetLastCalcuTime()
g.mainData.halidomIdleData.cur_reward=b["reward"]
if d then d()end
sendNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_TABICON,c[1])
local e=g.qualityColourConst.getColorStrByQid(6)
local f=string.format(lang("translate_4505"),e)
g.alertSuspend:showRichTextAlert(f)
a.checkRedPoint=true
end
function recvReward(a,b,c)
local d=function(d,e)a:onRecvReward(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_HALIDOMCOLLECTION_RECVREWARD,d,{})
end
function onRecvReward(a,b,c,d,e)
g.mainData.halidomIdleData.last_recv_time=b["last_recv_time"]
g.mainData.halidomIdleData.last_calcu_time=b["last_calcu_time"]
g.mainData.halidomIdleData.cur_reward=b["remain_reward"]
if d then d(b["send_reawrd"])end
a.checkRedPoint=true
end
function recvCardDailyReward(a,b)
local c=function(c,d)a:onRecvCardDailyReward(c,d,b)end
g.network:sendMsg(g.netConst.CS_HALIDOMCOLLECTION_RECVCARDDAILYREWARD,c,{})
end
function onRecvCardDailyReward(a,b,c,d)
if b=="ok"then
g.rewardManager:addRewardsByFixTb(a._dbWeeklyReader.daily_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._dbWeeklyReader.daily_reward)
g.mainData.halidomIdleData.card_daily_reward=true
a.checkRedPoint=true
if d then d()end
else
g.alertSuspend:showAlert(lang("translate_3373"))
end
end
function quickRecvReward(a)
local b=g.mainData.halidomIdleData.fast_recv
if b<1 then
g.alertSuspend:showAlert(lang("translate_4506"))
return
end
local c=function(b,c)a:onQuickRecvReward(b,c)end
g.network:sendMsg(g.netConst.CS_HALIDOMCOLLECTION_QUICKRECVREWARD,c)
end
function onQuickRecvReward(a,b,c)
g.mainData.halidomIdleData.fast_recv=g.mainData.halidomIdleData.fast_recv-1
a.checkRedPoint=true
g.rewardManager:addRewardsByFixTb(b["reward"],false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b["reward"])
end
function useVoucher(a,b,c)
local d=function(b,d)a:onUseVoucher(b,d,c)end
g.network:sendMsg(g.netConst.CS_HALIDOMCOLLECTION_USEVOUCHER,d,{b})
end
_B(_M,"onUseVoucher",519)
function fastRecvMaxNum(a)
local b=a._dbConfigReader.initial_num
if g.mainData.halidomIdleData.card_end_time~=0 then
b=b+a._dbWeeklyReader.privilege1
end
return b
end
function getPrivilege2(a)
local b=g.mainData.halidomIdleData.card_end_time
a.isWeekCrad=b and b>0
local c=1
if a.isWeekCrad then
c=1+a._dbWeeklyReader.privilege2/10000
end
return c
end
function getPrivilege3(a)
local b=g.mainData.halidomIdleData.card_end_time
a.isWeekCrad=b and b>0
local c=1
if a.isWeekCrad then
c=1+a._dbWeeklyReader.privilege3/10000
end
return c
end
function getOutputReward(a)
a.outputReward={}
local b=g.timeManager:getServerTime()
local c=a:getPrivilege2()
local d=a:getEquippedNum()
local e=a._dbConfigReader.output_reward1
local f=a._dbConfigReader.add_reward
local h=a._dbConfigReader.output_rewardTime
a.cur_reward=g.mainData.halidomIdleData.cur_reward
local i=a._dbConfigReader.output_rewardTime
for j,k in ipairs(a.cur_reward)do
k[3]=k[3]+(e[j][3]+f[j][3]*d)*c*(b-g.mainData.halidomIdleData.last_calcu_time)*i[j]/h[j]
end
return a.cur_reward
end
function getPanelShowReward(a,b)
local c={}
if b then
c=g.mainData.halidomIdleData.cur_reward
else
c=a:getOutputReward()
end
local d=a._dbConfigReader.output_rewardTime
local e={}
for f,h in ipairs(c)do
local i=h[3]/d[f]/100
if i>1 then
local j={}
j[1]=h[1]
j[2]=h[2]
j[3]=math.floor(i)
table.insert(e,j)
end
end
return e
end end)
_R("game/modules/halidomIdle/HalidomIdleWeekCradPanel",function(...) module(...,_SU"BasePanel",_PS)
HalidomIdleProxy=_RM"halidomIdle.HalidomIdleProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HalidomIdleWeekCradCell=_RM"halidomIdle.cell.HalidomIdleWeekCradCell"
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=HalidomIdleProxy:ins()
a._dataClass=g.mainData.halidomIdleData
a._dbReader=g.databaseManager.halidomIdleWeeklyPlanReader:getRowById(1)
a:initLayout()
a.cbFun=type(c)=="table"and c.cbFun or nil
a:setOutSideClose(true)
a:initData()
a:addBindable()
end
function addBindable(a)
g.mainData.halidomIdleData:bindSetter("card_end_time",a._cardEndTimeChange,a)
end
function removeBindable(a)g.mainData.halidomIdleData:unbindSetter("card_end_time",a)end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_weekCrad")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_noOpen=a.panel:getUIByName("Panel_noOpen")
a.Panel_open=a.panel:getUIByName("Panel_open")
a.Image_yilingqu=a.panel:getUIByName("Image_yilingqu")
a.ListView_buyGet=a.panel:getUIByName("ListView_buyGet")
a.ListView_dailyGet=a.panel:getUIByName("ListView_dailyGet")
a.Button_confirm=a.panel:getUIByName("Button_confirm")
a.Label_nodes4=a.panel:getUIByName("Label_nodes4")
a.Label_openDes=a.panel:getUIByName("Label_openDes")
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_nodes=a.panel:getUIByName("Label_nodes")
a.Label_nodes2=a.panel:getUIByName("Label_nodes2")
a.Label_nodes3=a.panel:getUIByName("Label_nodes3")
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_8=a.panel:getUIByName("Label_8")
g.util.addLabelStroke(a.Label_nodes4,ccc3(0x5e,0x1c,0x04))
g.util.addLabelStroke(a.Label_openDes,ccc3(0x86,0x62,0x2f))
g.util.addLabelStroke(a.Label_time,ccc3(0x86,0x62,0x2f))
g.util.addLabelStroke(a.Label_nodes,ccc3(0x86,0x62,0x2f))
g.util.addLabelStroke(a.Label_nodes2,ccc3(0x86,0x62,0x2f))
g.util.addLabelStroke(a.Label_nodes3,ccc3(0x86,0x62,0x2f))
g.util.addLabelStroke(a.Label_des,ccc3(0x76,0x55,0x15))
g.util.addLabelStroke(a.Label_des2,ccc3(0x76,0x55,0x15))
g.util.addLabelStroke(a.Label_8,ccc3(0x76,0x55,0x15))
for b=1,4 do
a["Label_con"..b]=a.panel:getUIByName("Label_con"..b)
end
a.Label_time=a.panel:getUIByName("Label_time")
a._listView_buyGet=ListViewWithBaseCellAdapter:new()
a._listView_buyGet:regUI(a.ListView_buyGet,HalidomIdleWeekCradCell,80,5,1,80,0)
a._listView_dailyGet=ListViewWithBaseCellAdapter:new()
a._listView_dailyGet:regUI(a.ListView_dailyGet,HalidomIdleWeekCradCell,80,5,1,80,0)
a.weekCardTimerAdapter=LessTimeLabelAdapter:new()
a.weekCardTimerAdapter:regInfo(a.Label_time,a.timerChangeFunc,a,a.weekCardTimeEndCallback,a)
end
_B(_M,"timerChangeFunc",1052)
function weekCardTimeEndCallback(a)a._dataClass.card_end_time=0 a:close()end
_B(_M,"_cardEndTimeChange",149)
function initData(a)
if a._dataClass.card_end_time==0 then
a.btnState=1
elseif not a._dataClass.card_daily_reward then
a.btnState=2
else
a.btnState=3
end
a:setBuyGetList()
a:setDailyGetList()
a:setBtnState()
local b=g.timeManager:getServerTime()
local c=(tonumber(a._dataClass.card_end_time)or 0)-b
for d=1,4 do
if c<1 then
a["Label_con"..d]:setColor(ccc3(0x6b,0x37,0x18))
else
a["Label_con"..d]:setColor(ccc3(0x16,0x86,0x07))
end
end
if c<1 then
a.Label_time:setText(g.timeUtil:getTimeStringLongTime(0))
return
end
a.weekCardTimerAdapter:setLessTime(c)
end
function setBtnState(a)
if a.btnState==1 then
a.Button_confirm:setTitleText(string.format(lang("translate_3118"),a._dbReader["price"]))
a.Panel_noOpen:setVisible(true)
a.Panel_open:setVisible(false)
a.Image_yilingqu:setVisible(false)
elseif a.btnState==2 then
a.Button_confirm:setTitleText(lang("friend_5"))
a.Panel_noOpen:setVisible(false)
a.Panel_open:setVisible(true)
a.Image_yilingqu:setVisible(false)
else
a.Panel_noOpen:setVisible(false)
a.Panel_open:setVisible(true)
a.Image_yilingqu:setVisible(true)
a.Button_confirm:setVisible(false)
end
end
_B(_M,"setBuyGetList",5752)
function setDailyGetList(a)
local b={}
for c,d in ipairs(a._dbReader["daily_reward"])do
table.insert(b,{item=d,isGetState=a.btnState})
end
a._listView_dailyGet:resetData(b)
end
_B(_M,"onConfirm",2237)
function getReward(a)
local b=a._dbReader
local c=function()
a:initData()
if a.cbFun then a.cbFun()end
end
a._proxy:recvCardDailyReward(c)
end
function buyCallback(a)
local b=a._dbReader
local c="04"
local d=32
local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)
local h=g.mainData.bagData:getNumByTempId(f.moneytransferticket)
if h>0 then
return a._proxy:useVoucher(1)
end
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,1,e}
)
end
function _creatEventTb(a)
local b={}
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,163)end
b["Button_confirm"]=function()a:onConfirm()end
return b
end
_B(_M,"createTabSound",3374)
function getName(a)return g.panelNameConst.halidomIdleWeekCradPanel end
function dispose(a)
a:removeBindable()
a._listView_buyGet:dispose()
a._listView_dailyGet:dispose()
a.weekCardTimerAdapter:dispose()
super.dispose(a)
end end)
_R("game/modules/halidomIdle/cell/HalidomIdleBagCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"getName",33,"ctor",2722)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_item")
a:addChild(a.panel)
a.image_equip_icon=a.panel:getUIByName("Image_equip_icon")
a.image_equip_icon:setVisible(false)
a.image_frame=a.panel:getUIByName("Image_frame")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.image_frame:setTouchEnabled(false)
a.Panel_touch:setTouchEnabled(false)
a.image_equip_icon:setTouchEnabled(false)
a.panel:setTouchEnabled(false)
end
function setData(a,b,c)
super.setData(a,b,c)
a.image_equip_icon:setVisible(b:isEquipped())
a:createIcon()
end
function createIcon(a)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
if a.armature_tubiao then
a.armature_tubiao:removeFromParentAndCleanup(true)
a.armature_tubiao=nil
end
local b=a.data.record
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.dbItem.small_pic))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(68,68))
a.icon:setTouchEnabled(false)
a.image_frame:addChild(a.icon)
local c=g.resPathConst.Frame..string.format("frame_%s.png",a.data.quality)
a.image_frame:loadTexture(c)
local d=70
local e=ccp(d/2,d/2)
if a.data.quality>8 then
a.armature_tubiao=g.uiEffectUtil:playArmature("frame_"..a.data.quality,nil,e,0,a.image_frame)
a.armature_tubiao:setScale(0.8)
end
end end)
_R("game/modules/halidomIdle/cell/HalidomIdleListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
function dispose(a)
removeNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_TABICON,a)
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a.proxy=FashionBrightBookProxy:ins()
a:initLayout()
regNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_TABICON,a.resetArmatureShow,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_cell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.img_frame=a.panel:getUIByName("Image_frame")
a.img_choose=a.panel:getUIByName("Image_choose")
a.panel_position=a.panel:getUIByName("Panel_position")
a.panel_icon_effect=a.panel:getUIByName("Panel_icon_effect")
a.img_red=a.panel:getUIByName("Image_red")
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.img_frame:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.icon))
a.label_name:setText(b.name)
a:resetArmatureShow({data=b["id"]})
end
function resetArmatureShow(a,b)
local c=g.mainData.halidomIdleData:IsCanEquippedRpByIndex(a.data["id"])
a.img_red:setVisible(c)
end
_B(_M,"removeArmature",2236,"addArmature",3921,"createTabEvent",2665,"createTabSound",2007)
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
sendNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_ITEM,a.data)
a.img_choose:setVisible(true)
end
_B(_M,"cancelSelected",1279) end)
_R("game/modules/halidomIdle/cell/HalidomIdlePreviewUICell",function(...) module(...,_SU"BaseListViewCell",_PS)
HalidomIdleProxy=_RM"halidomIdle.HalidomIdleProxy"
_B(_M,"dispose",965)
function ctor(a)
super.ctor(a)
a.proxy=HalidomIdleProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_output_preview_cell")
a:addChild(a.panel)
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Label_output_num=a.panel:getUIByName("Label_output_num")
a.Label_output_time=a.panel:getUIByName("Label_output_time")
end
function setData(a,b,c)
local d=g.mainData.halidomIdleData.card_end_time
if d and d>0 then
a.Label_output_num:setColor(ccc3(0x16,0x86,0x07))
end
local e=a.proxy:getConfigReader()
a.Label_output_time:setText(string.format(lang("translate_4511"),math.floor((e.output_rewardTime[c]/3600)%3600)))
a.Label_output_num:setText(b.num)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b.item,g.priceTypeConst.TYPE_2,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_icon:addChild(a._icon)
end end)
_R("game/modules/halidomIdle/cell/HalidomIdleRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
end end)
_R("game/modules/halidomIdle/cell/HalidomIdleSlotItem",function(...) module(...,_SU"BaseUI",_PS)
HalidomIdleDragSlotItem=_RM"halidomIdle.component.HalidomIdleDragSlotItem"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"getName",35,"ctor",2721)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_slot_cell")
a:addChild(a.panel)
a.panel_touch=a.panel:getUIByName("Panel_touch")
a.image_frame=a.panel:getUIByName("Image_slot")
a.image_zijin_bg=a.panel:getUIByName("Image_zijin_bg")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.Image_add=a.panel:getUIByName("Image_add")
a.bg_nomalX,a.bg_nomalY=a.image_zijin_bg:getPosition()
end
_B(_M,"setRefreshFun",585,"addItem",5000,"changeItem",698,"removeItem",2584)
function _creatItem(a,b)
local c=HalidomIdleDragSlotItem:new()
c:setData(b)
return c
end
_B(_M,"runRefreshFun",1512)
function setData(a,b)
a.data=b
a.isActivate=a.data:isActivate()
a.Image_add:setVisible(not a.isActivate)
if a.isActivate then
a:addItem(a.data)
else
a:removeItem()
end
a.panel_icon:setScale(a.data["halidom_scale"]or 1)
local c=g.resPathConst.Icon..string.format("bright_book/bright_frame_%s.png",a.data["quality"])
a.image_frame:loadTexture(c)
a:addArmature()
a.armature_tubiao:setScale(a.data["slot_effect_scale"]or 1)
end
_B(_M,"removeArmature",2236,"addArmature",5153)
function setIndex(a,b,c)a.index=c a.page=b end
function chackQualityByData(a,b,c)
if a.data.quality==b["record"].quality then
return true
end
if c then g.alertSuspend:showAlert(string.format(lang("translate_4512"),g.qualityColourConst.getQualityNameById(a.data.quality)))end
return false
end
_B(_M,"dispose",984,"createInstance",239) end)
_R("game/modules/halidomIdle/cell/HalidomIdleWeekCradCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_weekCrad_cell")
a:addChild(a.panel)
a.Image_mask=a.panel:getUIByName("Image_mask")
a.Panel_effect=a.panel:getUIByName("Panel_effect")
a.Image_icon=a.panel:getUIByName("Image_icon")
end
function setData(a,b,c)
super.setData(a,b,c)
a.isGetState=b.isGetState
a.Image_mask:setVisible(a.isGetState==3)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id="touxiangkuang_up"
d.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(d)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setScale(0.8)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b.item,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._icon:setAnchorPoint(ccp(0.5,0.5))
a.Image_icon:addChild(a._icon)
a.Image_icon:addNode(a.effectSprite)
a.effectSprite:setVisible(a.isGetState==2)
end
_B(_M,"dispose",5311) end)
_R("game/modules/halidomIdle/component/HalidomIdleDragSlot",function(...) module(...,_SU"DragSlot",_PS)
HalidomIdleProxy=_RM"halidomIdle.HalidomIdleProxy"
function ctor(a)super.ctor(a)a.proxy=HalidomIdleProxy:ins()end
function setIndex(a,b,c)a.page=b a.slot_id=c end
_B(_M,"onTouchOver",36,"onTouchOverEnd",3645)
function DragToBag(a,b,c)
if a.proxy.isShowAttrPanel then
return
end
local d=b.data
if c:getName()=="bagItem"then
return
end
local e=function()c:runRefreshFun()end
a.proxy:unloadHalidom(a.page,d["id"],e)
end
function DragToSlot(a,b,c)
local d=a.proxy:getPageSlotData(a.page,a.slot_id)
local e=b.data
if c:getName()=="bagItem"then
if d.slot_id~=0 then
g.alertSuspend:showAlert(lang("translate_4510"))
else
local f=function()a.ui:runRefreshFun(true)end
a.proxy:equipHalidom(a.page,a.slot_id,e["id"],f)
end
else
if d.slot_id~=0 then
g.alertSuspend:showAlert(lang("translate_4510"))
end
end
end end)
_R("game/modules/halidomIdle/component/HalidomIdleDragSlotItem",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"dispose",962,"ctor",1892,"initLayout",2)
function setData(a,b,c)
a.data=b
a.index=c
a:setRecord(b["record"])
end
function setRecord(a,b)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.dbItem.small_pic))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(142,142))
a.icon:setTouchEnabled(false)
a:addChild(a.icon)
end end)
_R("game/modules/halidomIdle/dto/BagItemDTO",function(...) module(...,seeall("lib.Class"),_PS)quality=nil attr=nil line_link_square=nil
function ctor(a)a.equipped=nil end
function setRecord(a,b)
a.record=b
a.id=b["dbItem"].id
a.quality=b["dbItem"].quality
end
function isEquipped(a)
for b,c in pairs(g.mainData.halidomIdleData.slotData)do
for d,e in pairs(c)do
if a.id==e.slot_id then
a.equipped=true
return true
end
end
end
a.equipped=false
return false
end end)
_R("game/modules/halidomIdle/dto/SlotDTO",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
book_id=nil
type=nil
quality=nil
grid=nil
scale=nil
slot_effect=nil
_B(_M,"setRecord",2298)
function setData(a,b)
a.slot_id=b or 0
if a.slot_id~=0 then
a.record=g.mainData.halidomData.halidomMap[a.slot_id]
end
end
function isActivate(a)return a.slot_id>0 end end)
