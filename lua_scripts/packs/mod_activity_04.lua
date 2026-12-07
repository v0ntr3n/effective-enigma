local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/activity/actPhoto/ActPhotoRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListItem=_RM"reward.cell.RewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",980)
function setData(a,b)
super.setData(a,b)
a.Label_reward:setText(b.title)
a.Label_detail:setText(b.detail)
a._listViewAdapter:resetData(b.reward_data)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_photo_cell3")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_2")
a.Label_reward=a.panel:getUIByName("Label_reward")
a.Label_detail=a.panel:getUIByName("Label_detail")
a:initListView()
end
_B(_M,"initListView",3778,"dispose",2062) end)
_R("game/modules/activity/actPhoto/ActPhotoRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListItem=_RM"activity.actPhoto.ActPhotoRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3265)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_4year_photo_cell2")
a:addWidget(a.panel)
a.ListView_list=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ListItem,160,5,1,160,0)
a._listViewAdapter:resetData(a.data)
end
function getName(a)return g.panelNameConst.actPhotoRewardPanel end
_B(_M,"dispose",1878) end)
_R("game/modules/activity/actPhoto/ActPhotoShowPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a.img=c
a:setOutSideClose(true)
a:initLayout()
end
function initLayout(a)
local b=ImageView:create()
b:loadTexture(string.format("res/gameImage/Photo/%s",a.img))
b:setAnchorPoint(ccp(0.5,0.5))
b:setPosition(ccp(g.config.designSize.width*.5,g.config.designSize.height*.5))
a:addChild(b)
end
function getName(a)return g.panelNameConst.actPhotoShowPanel end
_B(_M,"dispose",118) end)
_R("game/modules/activity/actPhoto/ActPhotoWallPanel",function(...) module(...,_SU"BasePanel",_PS)
TaskNote=_RC"TaskNote"
ActPhotoProxy=_RM"activity.actPhoto.ActPhotoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a.photo_id=c
a.proxy=ActPhotoProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:loadRes()
a:initlayout()
a:checkPhoto()
a:addNoter()
a:refreshUI()
a:panelReady()
end
function loadRes(a)g.assetManager:loadRes("common/paizhaoTX_shanbai")end
function removeRes(a)g.assetManager:removeRes("common/paizhaoTX_shanbai")end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_4year_photo_wall")
a.init_layout_pos_y=a.layout:getPositionY()
a.layout:setPositionY(2000)
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
for b=1,g.mainData.actPhotoData:getDbData()[1].photolimits do
a["panel_photo"..b]=a.layout:getUIByName("Panel_photo"..b)
end
for c=1,g.mainData.actPhotoData:getDbData()[1].allphotolimits do
a["panel_photo_bottom"..c]=a.layout:getUIByName("Panel_photobottom"..c)
end
a.button_received_10pieces=a.layout:getUIByName("Button_received_10pieces")
a.button_received_7days=a.layout:getUIByName("Button_received_7days")
a.rp_received_10pieces=a.layout:getUIByName("Image_reddot1")
a.rp_received_7days=a.layout:getUIByName("Image_reddot2")
a.image_paper=a.layout:getUIByName("Image_paper")
a.image_paper_init_pos_y=a.image_paper:getPositionY()
a.image_paper:setPositionY(a.image_paper_init_pos_y+500)
if not a.photo_id then
AudioEngine.playEffectByID(409)
end
g.uiEffectUtil:playMoveTo(a.image_paper,1,20,ccp(a.image_paper:getPositionX(),a.image_paper_init_pos_y))
end
function refreshUI(a)
a:photoWall()
a:photoServer()
a:setButtons()
a:timer()
end
function photoWall(a)
local b=g.mainData.actPhotoData:getInfo().va_photo
for c,d in ipairs(b)do
if a["image_wall"..c]then
a["image_wall"..c]:removeFromParentAndCleanup(true)
end
a["image_wall"..c]=ImageView:create()
a["image_wall"..c]:loadTexture(string.format("res/gameImage/Photo/Sphoto%s.png",d))
a["image_wall"..c]:setAnchorPoint(ccp(0,0))
a["image_wall"..c]:setPosition(ccp(0,0))
a["panel_photo"..c]:addChild(a["image_wall"..c])
local function e(b,e)
if e==TOUCH_EVENT_ENDED and b==a["image_wall"..c]then
AudioEngine.playEffectByID(58)
a:showImage(string.format("photo%s.jpg",d))
end
end
a["image_wall"..c]:setTouchEnabled(true)
a["image_wall"..c]:addTouchEventListener(e)
end
end
function photoServer(a)
local b=g.mainData.actPhotoData:getInfo().server_photo
for c,d in ipairs(b)do
if a["img_server"..c]then
a["img_server"..c]:removeFromParentAndCleanup(true)
end
a["img_server"..c]=ImageView:create()
a["img_server"..c]:loadTexture(string.format("res/gameImage/Photo/Slogin%s.png",d))
a["img_server"..c]:setAnchorPoint(ccp(0,0))
a["img_server"..c]:setPosition(ccp(0,0))
a["panel_photo_bottom"..c]:addChild(a["img_server"..c])
local function e(b,e)
if e==TOUCH_EVENT_ENDED and b==a["img_server"..c]then
a:showImage(string.format("login%s.jpg",d))
end
end
a["img_server"..c]:setTouchEnabled(true)
a["img_server"..c]:addTouchEventListener(e)
end
end
function setButtons(a)
local b=#(g.mainData.actPhotoData:getInfo().va_photo)
local c=#(g.mainData.actPhotoData:getInfo().server_photo)
local d=g.mainData.actPhotoData:getDbData()[1].photolimits
local e=g.mainData.actPhotoData:getDbData()[1].allphotolimits
a.rp_received_10pieces:setVisible(b>=d and g.mainData.actPhotoData:getInfo().self_reward_time==0)
a.rp_received_7days:setVisible(c>=e and g.mainData.actPhotoData:getInfo().server_reward_time==0)
end
function timer(a)
a:closeTimer()
local b=function()a.proxy:setServerPhoto()end
a.timeId=g.timerManager:addTimer(1,b)
end
_B(_M,"closeTimer",3594)
function addNoter(a)
if not hasNotification(TaskNote.TASK_UPDATE_NOTE,a)then
regNotification(TaskNote.TASK_UPDATE_NOTE,a.refreshUI,a)
end
g.mainData.actPhotoData:bindSetter("info_changed",a.refreshUI,a)
g.mainData.actPhotoData:bindSetter("info",a.refreshUI,a)
end
function removeNoter(a)
removeNotification(TaskNote.TASK_UPDATE_NOTE,a)
g.mainData.actPhotoData:unbindSetter("info_changed",a)
g.mainData.actPhotoData:unbindSetter("info",a)
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_received_10pieces"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_received_7days"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()
g.uiEffectUtil:playMoveTo(a.image_paper,1,20,ccp(a.image_paper:getPositionX(),a.image_paper_init_pos_y+500),function()
a:close()
sendNotification(g.noteConst.NOTE_ACT_PHOTO_PANEL_REFRESH)
end)
end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,71)end
b["Button_received_10pieces"]=function()a:getRewardPhotoWall()end
b["Button_received_7days"]=function()a:getRewardAllServer()end
return b
end
function showRewardDetail(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
g.moduleManager.open(g.panelNameConst.actPhotoRewardPanel,{[1]=g.mainData.actPhotoData:getPhotoWallRewardDetailData()[1]})
end
function getRewardPhotoWall(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
local b=#(g.mainData.actPhotoData:getInfo().va_photo)
local c=g.mainData.actPhotoData:getDbData()[1].photolimits
if b<c then
g.moduleManager.open(g.panelNameConst.actPhotoRewardPanel,{[1]=g.mainData.actPhotoData:getPhotoWallRewardDetailData()[1]})
return
end
if g.mainData.actPhotoData:getInfo().self_reward_time~=0 then
g.alertSuspend:showAlert(lang("translate_2648"))
return
end
a.proxy:getPhotoWallReward()
end
function getRewardAllServer(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
local b=#(g.mainData.actPhotoData:getInfo().server_photo)
local c=g.mainData.actPhotoData:getDbData()[1].allphotolimits
if b<c then
g.moduleManager.open(g.panelNameConst.actPhotoRewardPanel,{[1]=g.mainData.actPhotoData:getPhotoWallRewardDetailData()[2]})
return
end
if g.mainData.actPhotoData:getInfo().server_reward_time~=0 then
g.alertSuspend:showAlert(lang("translate_2648"))
return
end
a.proxy:getPhotoAllServerReward()
end
function getName(a)return g.panelNameConst.actPhotoWallPanel end
function checkPhoto(a)
if not a.photo_id then
a.layout:setPositionY(a.init_layout_pos_y)
return
end
a:whiteBlink()
end
function whiteBlink(a,b)
AudioEngine.playEffectByID(557)
g.uiEffectUtil:playArmatureOnce("paizhaoTX_shanbai","paizhaoTX_shanbai",ccp(g.config.fixSize.width/2,g.config.fixSize.height/2-2000),1,a.layout,999,function()
a:showImage(string.format("photo%s.jpg",a.photo_id))
a.layout:setPositionY(a.init_layout_pos_y)
end)
end
function showImage(a,b)g.moduleManager.open(g.panelNameConst.actPhotoShowPanel,b)end
function dispose(a)
a:removeRes()
a:closeTimer()
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/activity/actPowerImprove/PowerImprovePanel",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
PowerImproveProxy=_RM"activity.actPowerImprove.PowerImproveProxy"
PowerImproveItemUI=_RM"activity.actPowerImprove.components.PowerImproveItemUI"
listViewAdapter=nil
lvlInterval=nil
_B(_M,"createInstance",239)
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=PowerImproveProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_POWER,function()a:dataReady()end)
end)
end
function dataReady(a)a:initPanel()a:addBindable()end
function addBindable(a)a.isBindable=true g.mainData.userdata:bindSetter("fc",a._fcChange,a)end
function removeBindable(a)
if a.isBindable then
a.isBindable=false
g.mainData.userdata:unbindSetter("fc",a)
end
end
_B(_M,"_fcChange",158)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_activity_power")
a:addChild(a.panel)
a.uiCellList=a.panel:getUIByName("ListView_reward")
a.uiImageTitle=a.panel:getUIByName("Image_title")
a.uiLabelTitle1=a.panel:getUIByName("Label_title1")
a.uiLabelTitle2=a.panel:getUIByName("Label_title2")
a.uiLabelTitle3=a.panel:getUIByName("Label_title3")
a.uiLabelLevel=a.panel:getUIByName("Label_level")
a.uiLabelTime=a.panel:getUIByName("Label_time")
a.uiLabelHistory=a.panel:getUIByName("Label_history")
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_POWER)
local c=b:getAllIds()
a.datas={}
for d,e in ipairs(c)do
local f=b:getRowById(e)
table.insert(a.datas,f)
end
local h,i=0,0
for j,k in ipairs(a.datas)do
if k.level[1]<=a.proxy:getPlayerLevel()and k.level[2]>=a.proxy:getPlayerLevel()then
h=k.level[1]
i=k.level[2]
a.lvlInterval=k
break
end
end
g.util.addLabelStroke(a.uiLabelTitle1,ccc3(104,13,0))
g.util.addLabelStroke(a.uiLabelTitle2,ccc3(104,13,0))
g.util.addLabelStroke(a.uiLabelTitle3,ccc3(104,13,0))
a.uiLabelLevel:setText(string.format(lang("translate_935"),h,i))
g.util.addLabelStroke(a.uiLabelLevel,ccc3(104,13,0))
g.util.addLabelStroke(a.uiLabelTime,ccc3(0,0,0))
g.util.addLabelStroke(a.uiLabelHistory,ccc3(0,0,0))
a.uiLabelHistory:setText(string.format(lang("translate_936"),a.proxy:getHistoryPower()))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.uiLabelTime,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
local l=b.endTime-g.timeManager:getServerTime()
a._timeLblAdapter:setLessTime(l)
a.listViewAdapter=a.listViewAdapter or ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.uiCellList,PowerImproveItemUI,160,5,1,900,0)
a:refreshList()
end
function _lessTimerChangeFunc1(a,b)
return string.format(lang("translate_937"),g.timeUtil:getDayTimeStringBySecond(b))
end
_B(_M,"_lessTimerComplete1",2120,"refreshList",1806)
function getListData(a)
local b={}
for c=1,a.lvlInterval.quantity do
b[c]={
id=c,
needpower=a.lvlInterval.power[c],
items=a.lvlInterval["giftID"..c],
isRecive=a.proxy:getIsRecive(c),
recivetype=a.lvlInterval.type[c],
}
b[c].fn=function()a:rewardSuccess()end
end
a:sortRewardDataList(b)
return b
end
_B(_M,"sortRewardDataList",5232,"rewardSuccess",158)
function dispose(a)
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
a:removeBindable()
a.listViewAdapter=nil
a.proxy=nil
a.lvlInterval=nil
super.dispose(a)
end end)
_R("game/modules/activity/actPowerImprove/PowerImproveProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_POWERIMPROVE_RECREWARD,e,{b,c})
end
function onGetReward(a,b,c,d,e)
g.mainData.actPowerImproveData:saveGetReward(d)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_46]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_46)
if e then e()end
end
function getIsRecive(a,b)return g.mainData.actPowerImproveData:checkGetRewardByNum(b)end
function getAddPower(a)
local b=g.mainData.userdata.fc-g.mainData.actPowerImproveData.powernum
if b<0 then b=0 end
return b
end
function getPlayerLevel(a)return g.mainData.actPowerImproveData.level end
function getHistoryPower(a)return g.mainData.actPowerImproveData.powernum end
function getIntervalPowerList(a)return g.mainData.actPowerImproveData.intervalpowerlist end
function essentialData(a)return{g.mainData.actPowerImproveData,g.mainData.activityData}end end)
_R("game/modules/activity/actPowerImprove/components/PowerImproveItemUI",function(...) module(...,_SU"BaseListViewCell",_PS)
PowerImproveProxy=_RM"activity.actPowerImprove.PowerImproveProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
items=nil
reward=nil
function ctor(a)
super.ctor(a)
a.items={}
a.reward={}
a.proxy=PowerImproveProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_power_list")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_PowerNeed=a.panel:getUIByName("Label_powerneed")
a.Label_PowerNeedNum=a.panel:getUIByName("Label_powerneednumber")
a.Label_CompletePower=a.panel:getUIByName("Label_powernumber")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.Label_recieve=a.panel:getUIByName("Label_get")
g.util.addLabelStroke(a.Label_recieve,ccc3(130,36,15))
a.Button_gotoStrong=a.panel:getUIByName("Button_growup")
a.Label_gotoStrong=a.panel:getUIByName("Label_growup")
g.util.addLabelStroke(a.Label_gotoStrong,ccc3(130,61,15))
a.Image_recieveover=a.panel:getUIByName("Image_finish")
end
function createTabEvent(a)
local b={}
b["Button_get"]=function(...)a:getReward()end
b["Button_growup"]=function(...)a:gotoStrong()end
return b
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_growup"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getReward(a)
if a.proxy:getIntervalPowerList()[a.id]>a.proxy:getAddPower()then
g.alertSuspend:showAlert(string.format(lang("translate_933"),tostring(a.proxy:getIntervalPowerList()[a.id])))
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_POWER)then
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=a.id,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:onGet()
end
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
_B(_M,"onChooseCall",3746,"onGet",7430)
function gotoStrong(a)g.moduleManager.open(g.panelNameConst.strengthenPowerPanel)end
function setData(a,b,c)
a.index=c
a.id=b.id
a.cbFn=b.fn
a.reward=b.items
a.ware_buy_type=b.recivetype
local d=0
if a.ware_buy_type==2 then
d=20
end
a:closeItems()
for e,f in ipairs(a.reward)do
local g=ActivityItemCell:new()
local h={reward=f,max=#a.reward,type=a.ware_buy_type}
g:setData(h,e)
a:addChild(g)
local i=30+((110+d)*(e-1))
g:setPosition(ccp(i,13))
a.items[e]=g
end
a.Label_PowerNeedNum:setText(b.needpower)
a.Label_CompletePower:setText(string.format(lang("translate_934"),tostring(a.proxy:getAddPower()),tostring(b.needpower)))
a:setBtnState(b)
end
function setBtnState(a,b)
if b.isRecive then
a.Image_recieveover:setVisible(true)
a.Button_recieve:setVisible(false)
a.Button_gotoStrong:setVisible(false)
elseif a.proxy:getAddPower()>=b.needpower then
a.Image_recieveover:setVisible(false)
a.Button_recieve:setVisible(true)
a.Button_gotoStrong:setVisible(false)
else
a.Image_recieveover:setVisible(false)
a.Button_recieve:setVisible(false)
a.Button_gotoStrong:setVisible(true)
end
end
_B(_M,"closeItems",4346,"dispose",2709) end)
_R("game/modules/activity/actQuarter/ActQuarterAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActQuarterProxy=_RM"activity.actQuarter.ActQuarterProxy"
_B(_M,"ctor",2347)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_quarter_attr")
a:addChild(a.panel)
a._label=a.panel:getUIByName("Label_attr_tips")
end
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.data=b
local c=g.databaseManager.herogiftReader:getRowById(a.data)
a._label:setText(c.des)
if g.mainData.actQuarterData:actQuarterIsActive()then
g.util.addLabelStroke(a._label,ccc3(00,00,00),1)
a._label:setColor(ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e)))
else
g.util.addLabelStroke(a._label,ccc3(00,00,00),0)
a._label:setColor(ccc3(60,31,18))
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actQuarter/ActQuarterPanel",function(...) module(...,_SU"BaseUI",_PS)
ActQuarterProxy=_RM"activity.actQuarter.ActQuarterProxy"
ActQuarterRewardCell=_RM"activity.actQuarter.ActQuarterRewardCell"
ActQuarterAttrCell=_RM"activity.actQuarter.ActQuarterAttrCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActQuarterProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",3665)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_quarter_main")
a:addChild(a.layout)
a.ListView_show=a.layout:getUIByName("ListView_show")
a.ListView_attr_show=a.layout:getUIByName("ListView_attr_show")
a.Panel_attr_effect=a.layout:getUIByName("Panel_attr_effect")
a.Panel_effect1=a.layout:getUIByName("Panel_effect1")
a.Label_title=a.layout:getUIByName("Label_title")
a.Label_time_tips=a.layout:getUIByName("Label_time_tips")
a.Label_time=a.layout:getUIByName("Label_time")
a.Label_buy_num=a.layout:getUIByName("Label_buy_num")
a.Button_buy=a.layout:getUIByName("Button_buy")
a.Image_already_buy=a.layout:getUIByName("Image_already_buy")
a.Button_introduction=a.layout:getUIByName("Button_introduction")
a.attr_effect=g.uiEffectUtil:playArmature("activity_quarter_attr",nil,ccp(0,0),0,a.Panel_attr_effect,0)
a.attr_effect:setVisible(false)
a.effect=g.uiEffectUtil:playArmature("activity_quarter_zhizunling",nil,ccp(0,0),0,a.Panel_effect1,0)
a.effect:setVisible(false)
local b=a.proxy:getDbData()[1].button_name
a.Label_buy_num:setText(b.."VND")
g.util.addLabelStroke(a.Label_title,ccc3(60,31,18))
g.util.addLabelStroke(a.Label_time,ccc3(00,00,00))
g.util.addLabelStroke(a.Label_buy_num,ccc3(0x82,0x3d,0x0f))
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function initTimer(a)
local b=g.mainData.actQuarterData:getActiveLeftTime()
a.Label_time_tips:setVisible(true)
a.Label_time:setVisible(true)
if b<=0 then
a.Label_time_tips:setVisible(false)
a.Label_time:setVisible(false)
return
end
a.Label_time:setText(g.timeUtil:getTimeString(b))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120)
function refreshUI(a)
a.Button_buy:setVisible(not g.mainData.actQuarterData:actQuarterIsActive())
a.Image_already_buy:setVisible(false)
a.attr_effect:setVisible(g.mainData.actQuarterData:actQuarterIsActive())
a.effect:setVisible(g.mainData.actQuarterData:actQuarterIsActive())
a:removeAttrList()
a._listViewAdapter_attr=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_attr:regUI(a.ListView_attr_show,ActQuarterAttrCell,30,5,1,30,0)
local b=g.mainData.actQuarterData:getDbData()[1].attr
a._listViewAdapter_attr:resetData(b)
a:removeRewardList()
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,ActQuarterRewardCell,125,5,1,125,0)
a._listViewAdapter:resetData(g.mainData.actQuarterData:getReward())
end
function dataChange(a)a:initTimer()a:refreshUI()end
function loadRes(a)
g.assetManager:loadRes("common/activity_quarter_attr")
g.assetManager:loadRes("common/activity_quarter_zhizunling")
end
function removeRes(a)
g.assetManager:removeRes("common/activity_quarter_attr")
g.assetManager:removeRes("common/activity_quarter_zhizunling")
end
function createTabSound(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_buy"]=function()a:purchaseCallF()end
b["Button_introduction"]=function()a:introduction()end
return b
end
function introduction(a)g.moduleManager.open(g.panelNameConst.introductionPanel,103)end
function purchaseCallF(a)
if not g.mainData.actQuarterData:actQuarterIsOpen()then
g.alertSuspend:showAlert(lang("translate_3473"))
return
end
if false then
local b=g.databaseManager.payReader:getRowById(1619)
if g.mainData.bagData:getNumByTempId(b.moneytransferticket)>0 then
return a.proxy:useVoucher()
end
ConsoleProxy=require("game.modules.console.ConsoleProxy")
ConsoleProxy:ins():sendCommand("rechargeQuarter")
else
local c="04"
local d=a.proxy:getDbData()[1][g.SDKUtil.getPL()]
local e=g.rechargeTypeConst.ACT_QUARTER_RECHARGE_TYPE
local f=g.databaseManager.payReader:getRowById(d)
if g.mainData.bagData:getNumByTempId(f.moneytransferticket)>0 or g.mainData.bagData:getNumByTempId(f.moneytransferticket2)>0 then
return a.proxy:useVoucher()
end
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,1,d})
end
end
function refreshRedpoint(a)
local b=g.mainData.configData:getConfig("actQuarterAlreadyOpen")
if not b then
g.mainData.configData:setConfig("actQuarterAlreadyOpen",true)
end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_67]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_67)
end
function addNoter(a)
if not hasNotification(g.noteConst.ACT_QUARTER_REFRESH,a)then
regNotification(g.noteConst.ACT_QUARTER_REFRESH,a.dataChange,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.ACT_QUARTER_REFRESH,a)then
removeNotification(g.noteConst.ACT_QUARTER_REFRESH,a)
end
end
_B(_M,"createInstance",239,"removeRewardList",2114)
function removeAttrList(a)
if a._listViewAdapter_attr then
a._listViewAdapter_attr:dispose()
a._listViewAdapter_attr=nil
end
end
function dispose(a)
a:removeAttrList()
a:removeRewardList()
a:removeTime()
a:removeNoter()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activity/actQuarter/ActQuarterProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actQuarterData}end
_B(_M,"_moduleRequestMethodName",285)
function parseData(a,b)g.mainData.actQuarterData:parseData(b)end
function getData(a)return g.mainData.actQuarterData:getData()end
function actQuarterIsOpen(a)return g.mainData.actQuarterData:actQuarterIsOpen()end
function getDbData(a)return g.mainData.actQuarterData:getDbData()end
function checkActQuarterRP(a)return g.mainData.actQuarterData:checkActQuarterRP()end
function getInfo(a)return g.mainData.actQuarterData:getInfo()end
function setInfo(a,b)g.mainData.actQuarterData:setInfo(b)end
function receiveRandomReward(a,b,c)
if not g.mainData.actQuarterData:actQuarterIsOpen()then
g.alertSuspend:showAlert(lang("translate_3474"))
return
end
local d=nil
local e=g.mainData.actQuarterData:actQuarterIsActive()
local f=g.mainData.actQuarterData:actWeeklyIsActive()
local h=g.mainData.actQuarterData:actMonthlyIsActive()
if b==1 then
d=e
elseif b==2 then
d=e and f and h
elseif b==3 then
d=e and h
elseif b==4 then
d=e and f
end
if not d then
g.alertSuspend:showAlert(lang("translate_3475"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_QUARTER_REC_REWARD,function(a,d)
local e=g.mainData.actQuarterData:getReward()[b].day_data
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
g.mainData.actQuarterData.info=a
local f=g.timeManager:getServerTime()
g.mainData.actQuarterData["quarter_reward_time"..b]=g.timeUtil:getToday0AmTimeStamp(f)
sendNotification(g.noteConst.ACT_QUARTER_REFRESH)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_67]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_67)
if c then
c(a)
end
end,{b})
end
function useVoucher(a)
if not g.mainData.actQuarterData:actQuarterIsOpen()then
g.alertSuspend:showAlert(lang("translate_3474"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_QUARTER_USE_VOUCHER,function(a,b)
if a=="ok"then
g.alertSuspend:showAlert(lang("translate_3398"))
end
end,{})
end end)
_R("game/modules/activity/actQuarter/ActQuarterRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListItem=_RM"activity.actQuarter.ActQuarterRewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActQuarterProxy=_RM"activity.actQuarter.ActQuarterProxy"
_B(_M,"ctor",2347)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_quarter_daily_reward")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_card1=a.panel:getUIByName("Label_card1")
a.Image_add_2=a.panel:getUIByName("Image_20")
a.Label_card2=a.panel:getUIByName("Label_card2")
a.Image_add_3=a.panel:getUIByName("Image_21")
a.Label_card3=a.panel:getUIByName("Label_card3")
a.Label_acttive=a.panel:getUIByName("Label_4")
a.ListView_reward_show=a.panel:getUIByName("ListView_reward_show")
a.Image_no_activation=a.panel:getUIByName("Image_no_activation")
a.Image_activation=a.panel:getUIByName("Image_activation")
a.Button_get=a.panel:getUIByName("Button_get")
a.Image_get=a.panel:getUIByName("Image_get")
g.util.addLabelStroke(a.Label_card1,ccc3(00,00,00))
g.util.addLabelStroke(a.Label_card2,ccc3(00,00,00))
g.util.addLabelStroke(a.Label_card3,ccc3(00,00,00))
g.util.addLabelStroke(a.Label_acttive,ccc3(00,00,00))
a.Label_acttive:setColor(ccc3(141,82,47))
a:initListView()
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward_show,ListItem,70,5,1,70,0)
end
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.data=b
a.index=a.data.index
a.day_data=a.data.day_data
a.Label_card1:setVisible(true)
a.Image_add_2:setVisible(true)
a.Label_card2:setVisible(true)
a.Image_add_3:setVisible(true)
a.Label_card3:setVisible(true)
local c=g.mainData.actQuarterData:actQuarterIsActive()
local d=g.mainData.actQuarterData:actWeeklyIsActive()
local e=g.mainData.actQuarterData:actMonthlyIsActive()
local f=g.mainData.actQuarterData:getInfo().rewardStatus
local h=false
a.Label_card1:setColor(c and ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))or ccc3(141,82,47))
a.Label_card2:setColor(e and ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))or ccc3(141,82,47))
a.Label_card3:setColor(d and ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))or ccc3(141,82,47))
if a.index==1 then
a.Image_add_2:setVisible(false)
a.Label_card2:setVisible(false)
a.Image_add_3:setVisible(false)
a.Label_card3:setVisible(false)
h=c
elseif a.index==2 then
h=c and d and e
elseif a.index==3 then
a.Image_add_2:setVisible(false)
a.Label_card3:setVisible(false)
h=c and e
elseif a.index==4 then
a.Image_add_2:setVisible(false)
a.Label_card3:setVisible(false)
a.Label_card2:setText(lang("ui_4062"))
a.Label_card2:setColor(d and ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))or ccc3(141,82,47))
h=c and d
end
if h then
a.Image_no_activation:setVisible(false)
a.Image_activation:setVisible(true)
a.Button_get:setTouchEnabled(true)
g.util:shader(a.Button_get,0)
if f[tostring(a.index)]==3 then
a.Button_get:setVisible(true)
a.Image_get:setVisible(false)
else
a.Button_get:setVisible(false)
a.Image_get:setVisible(true)
end
else
a.Button_get:setTouchEnabled(false)
g.util:shader(a.Button_get,1,true)
a.Button_get:setVisible(true)
a.Image_get:setVisible(false)
a.Image_no_activation:setVisible(true)
a.Image_activation:setVisible(false)
end
a._listViewAdapter:resetData(a.day_data)
end
function getReward(a)a.proxy:receiveRandomReward(a.index,function(...)end)end
_B(_M,"createTabSound",1945,"createEventTable",2624,"dispose",2062) end)
_R("game/modules/activity/actQuarter/ActQuarterRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",982,"initlayout",2)
function setData(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
if b.effect then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="touxiangkuang_up"
c.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.effectSprite:setScale(0.8)
a._icon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actRareTreasure/ActRareTreasureAddCoinPanel",function(...) module(...,_SU"BasePanel",_PS)
ActRareTreasureProxy=_RM"activity.actRareTreasure.ActRareTreasureProxy"
function _addNote(a)
if not hasNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a)then
regNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a.refreshUI,a)
end
end
function _removeNote(a)
if hasNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a)then
removeNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a)
end
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a.proxy=ActRareTreasureProxy:ins()
a:_addNote()
a:initLayout()
a:refreshUI()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_rare_treasure_get_icon")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_position1=a.panel:getUIByName("Panel_position1")
a.Panel_position2=a.panel:getUIByName("Panel_position2")
a.Label_yuanbao_num=a.panel:getUIByName("Label_yuanbao_num")
a.Label_already_get_num=a.panel:getUIByName("Label_already_get_num")
a.Label_now_get_num=a.panel:getUIByName("Label_now_get_num")
a.Label_integral_num=a.panel:getUIByName("Label_integral_num")
a.Label_need_num=a.panel:getUIByName("Label_need_num")
a.Button_recharge_sure=a.panel:getUIByName("Button_recharge_sure")
a.Button_free_sure=a.panel:getUIByName("Button_free_sure")
a.icon_recharge=g.priceIconFactory:createIconByTable({79,0,0},g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Panel_position1:addChild(a.icon_recharge)
a.icon_free=g.priceIconFactory:createIconByTable({79,0,0},g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Panel_position2:addChild(a.icon_free)
end
function refreshUI(a)
local b=g.mainData.actRareTreasureData.info.recharge
local c=g.mainData.actRareTreasureData.info.recharge_use
local d=g.mainData.actRareTreasureData:getDbData()[1].price_exchange
local e=g.mainData.actRareTreasureData.info.daily_score
local f=g.mainData.actRareTreasureData.info.daily_score_pos
local h=g.mainData.actRareTreasureData:getDbData()[1].integral_exchange
if g.mainData.actRareTreasureData.info.daily_score_pos<(#h)then
f=f+1
end
local i=math.floor((b-c)/d)
local j=h[f][1]
a.Label_yuanbao_num:setText(b)
a.Label_already_get_num:setText(math.floor(c/d))
a.Label_now_get_num:setText(i)
a.Label_integral_num:setText(e)
a.Label_need_num:setText(j)
if i<=0 then
a.Button_recharge_sure:setTouchEnabled(false)
g.util:shader(a.Button_recharge_sure,1,true)
else
a.Button_recharge_sure:setTouchEnabled(true)
g.util:shader(a.Button_recharge_sure,0,true)
end
local k=g.mainData.actRareTreasureData:canGetFreeCoinPos()
if k and k>g.mainData.actRareTreasureData.info.daily_score_pos then
a.Button_free_sure:setTouchEnabled(true)
g.util:shader(a.Button_free_sure,0,true)
else
a.Button_free_sure:setTouchEnabled(false)
g.util:shader(a.Button_free_sure,1,true)
end
end
_B(_M,"recargeCoin",1189)
function getRechargeCoin(a)
a.proxy:csExchangeByRecharge(function(...)
a:refreshUI()
end)
end
_B(_M,"freeCoin",2103)
function getFreeCoin(a)
a.proxy:csExchangeByDailyScore(function(...)
a:refreshUI()
end)
end
function _creatEventTb(a)
local b={}
b.Button_recharge_cancel=function()a:recargeCoin()end
b.Button_recharge_sure=function()a:getRechargeCoin()end
b.Button_free_cancel=function()a:freeCoin()end
b.Button_free_sure=function()a:getFreeCoin()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_recharge_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_recharge_sure=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_free_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_free_sure=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.actRareTreasureAddCoinPanel end
_B(_M,"dispose",972) end)
_R("game/modules/activity/actRareTreasure/ActRareTreasureCard",function(...) ARM_PATH="turnCard/"
TURNCARD_UP_ARM="fanpaiTX_up"
TURNCARD_DOWN_ARM="fanpaiTX_down"
TURNCARD_DOWN_CIRCLE_ARM="fanpaiTX_down_xunhuan"
ActRareTreasureProxy=_RM"activity.actRareTreasure.ActRareTreasureProxy"
module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239)
function ctor(a,b,...)
super.ctor(a,b)
a.proxy=ActRareTreasureProxy:ins()
a.index=b
a:addNoter()
a:_initLayout()
a:refreshUI()
end
function _initLayout(a,b)
a.panel=g.baseJsonUI:new("UI_activity_rare_treasure_lottery_draw_cell")
a:addChild(a.panel)
a.Panel_card=a.panel:getUIByName("Panel_card")
a.Image_turnCard_front=a.panel:getUIByName("Image_turnCard_front")
a.Image_turnCard_back=a.panel:getUIByName("Image_turnCard_back")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.Label_use_num=a.panel:getUIByName("Label_use_num")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a)
a:refreshUseNum()
if g.mainData.actRareTreasureData.info.pool[tostring(a.index)]then
a.Image_turnCard_back:setVisible(false)
a["Panel_touch"]:setTouchEnabled(false)
a:addItem(g.mainData.actRareTreasureData.info.pool[tostring(a.index)])
end
end
function refreshUseNum(a)
if not a.Label_use_num then
return
end
local b=g.mainData.actRareTreasureData:getDbData()[1].consume
local c=g.mainData.actRareTreasureData:getDrawNum()
local d=g.mainData.actRareTreasureData:getDrawLimitNum()
if c>=d then
a.Label_use_num:setText(b[d])
else
a.Label_use_num:setText(b[c+1])
end
end
function beginPlay(a)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3490"))
return
end
local b=g.mainData.actRareTreasureData:getDbData()[1].consume
local c=g.mainData.actRareTreasureData:getDrawNum()
local d=g.mainData.actRareTreasureData:getDrawLimitNum()
local e=nil
if c>=d then
e=b[d]
else
e=b[c+1]
end
if g.mainData.actRareTreasureData.rare_treasure_coin<e then
g.alertSuspend:showAlert(lang("translate_3491"))
return
end
a.proxy:csReceiveReward(a.index,function(b)
a:draw(b)
end)
end
function draw(a,b)
local c=a:createDrawAction(CCCallFunc:create(function()
local c=a["Image_turnCard_back"]
c:setVisible(false)
a:addItem(b.reward)
a:addCardUpArm()
end),CCCallFunc:create(function()
a:addCardDownCircleArm()
a:addReward(b)
AudioEngine.playEffectByID(426)
end),nil)
local d=a["Panel_card"]
d:runAction(c)
if(d.cardDownCircleArm)then
d.cardDownCircleArm:removeFromParentAndCleanup(true)
d.cardDownCircleArm=nil
end
d=a["Panel_touch"]
d:setTouchEnabled(false)
end
function autoDraw(a,b)
local c=a:createDrawAction(CCCallFunc:create(function()
local c=a["Image_turnCard_back"]
c:setVisible(false)
a:addItem(b.reward)
a:addCardUpArm()
end),CCCallFunc:create(function()
a:addCardDownCircleArm()
AudioEngine.playEffectByID(426)
end),nil)
local d=a["Panel_card"]
d:runAction(c)
if(d.cardDownCircleArm)then
d.cardDownCircleArm:removeFromParentAndCleanup(true)
d.cardDownCircleArm=nil
end
d=a["Panel_touch"]
d:setTouchEnabled(false)
end
function addReward(a,b)
local c={}
local d=g.mainData.actRareTreasureData:getPoolReward(b.reward[1],b.reward[2])
table.insert(c,d)
if next(b.extra)then
for e,f in pairs(b.extra)do
table.insert(c,f)
end
end
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
end
function addItem(a,b)
local c=g.mainData.actRareTreasureData:getPoolReward(b[1],b[2])
local d=a["Image_turnCard_front"]
if(d.icon)then
d.icon:removeFromParentAndCleanup(true)
end
d.icon=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.t_itemName=g.priceIconFactory:getNameByTable(c)
local e=g.priceIconFactory:getPriceQualityByTypeAndID(c[1],c[2])
a.t_itemColor=ccc3(g.qualityColourConst.getColourByQualityId(e))
d:addChild(d.icon)
d.icon:setPositionY(10)
d.icon:setAnchorPoint(ccp(0.5,0.5))
local f=a.panel:getUIByName("Label_name")
f:setText(a.t_itemName)
f:setColor(a.t_itemColor)
g.util.addLabelStroke(f,ccc3(0x00,0x00,0x00))
end
function addCardUpArm(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id=TURNCARD_UP_ARM
b.path=ARM_PATH
local c=g.actionDisplayManager:creatActionSprite(b)
c:setZOrder(-1)
c:setScale(0.5)
c:setCallBack(function()
c:removeFromParentAndCleanup(true)
end)
c:play()
local d=a.Panel_card
d:addNode(c)
end
function addCardDownArm(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=TURNCARD_DOWN_ARM
c.path=ARM_PATH
local d=g.actionDisplayManager:creatActionSprite(c)
d:setZOrder(-1)
d:setScale(0.4)
d:setCallBack(function()
d:removeFromParentAndCleanup(true)
end)
d:play()
local e=a.Panel_card
e:addNode(d)
end
function addCardDownCircleArm(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id=TURNCARD_DOWN_CIRCLE_ARM
b.path=ARM_PATH
local c=g.actionDisplayManager:creatActionSprite(b)
c:play()
c:setZOrder(-1)
c:setScale(0.4)
local d=a.Panel_card
d:addNode(c)
d.cardDownCircleArm=c
end
function createDrawAction(a,b,c,d)
local e=CCArray:create()
if(d)then
e:addObject(CCDelayTime:create(d))
end
e:addObject(CCCallFunc:create(function()AudioEngine.playEffectByID(409)end))
e:addObject(CCScaleTo:create(0.25,0,1))
e:addObject(b)
e:addObject(CCScaleTo:create(0.25,1,1))
e:addObject(c)
return CCSequence:create(e)
end
function createTabEvent(a)
local b={}
b["Panel_touch"]=function(...)a:beginPlay()end
return b
end
_B(_M,"createTabSound",2006)
function addNoter(a)
if not hasNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a)then
regNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a.refreshUseNum,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a)then
removeNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a)
end
end
_B(_M,"dispose",994) end)
_R("game/modules/activity/actRareTreasure/ActRareTreasurePanel",function(...) module(...,_SU"BaseUI",_PS)
ARM_PATH="turnCard/"
TURNCARD_UP_ARM="fanpaiTX_up"
TURNCARD_DOWN_ARM="fanpaiTX_down"
TURNCARD_DOWN_CIRCLE_ARM="fanpaiTX_down_xunhuan"
ActRareTreasureProxy=_RM"activity.actRareTreasure.ActRareTreasureProxy"
ActRareTreasureCard=_RM"activity.actRareTreasure.ActRareTreasureCard"
ActRareTreasureSelectUnit=_RM"activity.actRareTreasure.ActRareTreasureSelectUnit"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
for b=1,g.mainData.actRareTreasureData:getSelectNumLimit()do
a["card"..b]=nil
end
a.proxy=ActRareTreasureProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",3665)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_rare_treasure_main")
a:addChild(a.layout)
a.ListView_reward=a.layout:getUIByName("ListView_reward_show")
a.Panel_select=a.layout:getUIByName("Panel_main")
a.Panel_draw=a.layout:getUIByName("Panel_lottery_draw")
a.Button_create=a.layout:getUIByName("Button_create")
a.Label_create=a.layout:getUIByName("Label_create")
a.Button_mibao_create=a.layout:getUIByName("Button_mibao_create")
a.Label_num=a.layout:getUIByName("Label_num")
a.Button_star=a.layout:getUIByName("Button_star")
a.Label_star=a.layout:getUIByName("Label_star")
a.Button_automatic=a.layout:getUIByName("Button_automatic")
a.Label_automatic=a.layout:getUIByName("Label_automatic")
a.Label_time_title=a.layout:getUIByName("Label_time_title")
a.Label_time=a.layout:getUIByName("Label_activity_time")
a.Image_red=a.layout:getUIByName("Image_red")
a.Button_log=a.layout:getUIByName("Button_log")
a.Button_log:setVisible(false)
g.util.addLabelStroke(a.Label_time_title,ccc3(0x5a,0x18,0x2f))
g.util.addLabelStroke(a.Label_time,ccc3(0x5a,0x18,0x2f))
g.util.addLabelStroke(a.Label_star,ccc3(0x5a,0x18,0x2f))
g.util.addLabelStroke(a.Label_create,ccc3(0x5a,0x18,0x2f))
g.util.addLabelStroke(a.Label_automatic,ccc3(0x5a,0x18,0x2f))
for b=1,9 do
a["Panel_reward"..b]=a.layout:getUIByName("Panel_reward"..b)
end
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a)
a.Panel_select:setVisible(false)
a.Panel_draw:setVisible(false)
if g.mainData.actRareTreasureData:alreadyCreatedReward()then
a.Panel_select:setVisible(false)
a.Panel_draw:setVisible(true)
a:refreshDrawUI()
else
a.Panel_select:setVisible(true)
a.Panel_draw:setVisible(false)
a:refreshSelectUI()
a:refreshCreateBtn()
end
a:refreshCoin()
end
function refreshSelectUI(a)
a:removeListView()
local b={}
local c=g.mainData.actRareTreasureData:getDbData()[1].unit
for d=1,c do
table.insert(b,d)
end
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ActRareTreasureSelectUnit,300,5,1,300,0)
a._listViewAdapter:resetData(b)
end
function refreshDrawUI(a)
for b=1,g.mainData.actRareTreasureData:getSelectNumLimit()do
if a["card"..b]then
a["card"..b]:removeFromParentAndCleanup(true)
a["card"..b]=nil
a["card"..b]=ActRareTreasureCard:new(b)
a["Panel_reward"..b]:addChild(a["card"..b])
else
a["card"..b]=ActRareTreasureCard:new(b)
a["Panel_reward"..b]:addChild(a["card"..b])
end
end
a:refreshResetBtn()
end
function refreshCoin(a)
a.Label_num:setText(g.mainData.actRareTreasureData.rare_treasure_coin)
end
function refreshResetBtn(a)
local b=g.mainData.actRareTreasureData:getSelectNumLimit()
local c=g.mainData.actRareTreasureData:getDrawNum()
a.Button_star:setVisible(c>=b)
a.Button_automatic:setVisible(c<b)
end
function initTimer(a)
local b=g.mainData.actRareTreasureData:getActRareTreasureTimeLeft()
a.Label_time:setText(g.timeUtil:getTimeString(b))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
function _lessTimerChangeFunc(a,b)
local c=lang("newYear_5")
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RARE_TREASURE)then
return c
end
c=""
return(c..g.timeUtil:getDayTimeStringBySecond(b))
end
_B(_M,"_lessTimerComplete",168,"removeTime",2120,"loadRes",5303,"removeRes",5305)
function createTabSound(a)
local b={}
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_create"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_star"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_mibao_create"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_automatic"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,105)end
b["Button_create"]=function()a:createReward()end
b["Button_star"]=function()a:reset()end
b["Button_mibao_create"]=function()a:btnAddCoin()end
b["Button_automatic"]=function()a:btnAutomatic()end
return b
end
function btnAutomatic(a)
local b=a:getMinPool()
local c=nil
local d={}
c=function()
if g.mainData.actRareTreasureData:getSelectNumLimit()>=b and a:checkIsGetReward()then
a.proxy:csReceiveReward(b,function(e)
a["card"..b]:autoDraw(e)
b=a:getMinPool()
local f=g.mainData.actRareTreasureData:getPoolReward(e.reward[1],e.reward[2])
table.insert(d,f)
if next(e.extra)then
for h,i in pairs(e.extra)do
table.insert(d,i)
end
end
c()
end)
elseif d[1]~=nil then
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
end
end
c()
end
function getMinPool(a)
local b=a.proxy:getInfo()
for c=1,10 do
if b.pool[tostring(c)]==nil then
return c
end
end
return 11
end
function checkIsGetReward(a,b)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3490"))
return false
end
local c=g.mainData.actRareTreasureData:getDbData()[1].consume
local d=g.mainData.actRareTreasureData:getDrawNum()
local e=g.mainData.actRareTreasureData:getDrawLimitNum()
local f=nil
if d>=e then
f=c[e]
else
f=c[d+1]
end
if g.mainData.actRareTreasureData.rare_treasure_coin<f then
g.alertSuspend:showAlert(lang("translate_3491"))
return false
end
return true
end
function btnAddCoin(a)g.moduleManager.open(g.panelNameConst.actRareTreasureAddCoinPanel)end
function reset(a)a.proxy:csReset(function(...)end)end
function createReward(a)
g.alertManager:showAlert(lang("translate_3501"),function(...)
a.proxy:csGeneratePool(function(...)
end)
end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"),false)
end
function refreshRedpoint(a)
local b=g.mainData.configData:getConfig("actRareTreasureAlreadyOpen")
if not b then
g.mainData.configData:setConfig("actRareTreasureAlreadyOpen",true)
end
a:refreshAddRp()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_68]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)
end
function refreshCreateBtn(a)
local b=g.mainData.actRareTreasureData:getSelectNum()
local c=g.mainData.actRareTreasureData:getSelectNumLimit()
if b<c then
a.Button_create:setTouchEnabled(false)
g.util:shader(a.Button_create,1,true)
else
a.Button_create:setTouchEnabled(true)
g.util:shader(a.Button_create,0,true)
end
end
function refreshAddRp(a)
local b=false
local c=g.mainData.actRareTreasureData.info.recharge
local d=g.mainData.actRareTreasureData.info.recharge_use
local e=g.mainData.actRareTreasureData:getDbData()[1].price_exchange
local f=math.floor((c-d)/e)
if f>0 then
b=true
end
local h=g.mainData.actRareTreasureData:canGetFreeCoinPos()
if h and h>g.mainData.actRareTreasureData.info.daily_score_pos then
b=true
end
a.Image_red:setVisible(b)
end
function addNoter(a)
g.mainData.actRareTreasureData:bindSetter("rare_treasure_coin",a.refreshCoin,a)
if not hasNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a)then
regNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a.refreshCreateBtn,a)
end
if not hasNotification(g.noteConst.ACT_RARE_TREASURE_REFRESH,a)then
regNotification(g.noteConst.ACT_RARE_TREASURE_REFRESH,a.refreshUI,a)
end
if not hasNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a)then
regNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a.refreshResetBtn,a)
end
if not hasNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a)then
regNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a.refreshAddRp,a)
end
end
function removeNoter(a)
g.mainData.actRareTreasureData:unbindSetter("rare_treasure_coin",a)
if hasNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a)then
removeNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a)
end
if hasNotification(g.noteConst.ACT_RARE_TREASURE_REFRESH,a)then
removeNotification(g.noteConst.ACT_RARE_TREASURE_REFRESH,a)
end
if hasNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a)then
removeNotification(g.noteConst.ACT_RARE_CARD_REFRESH,a)
end
if hasNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a)then
removeNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH,a)
end
end
_B(_M,"createInstance",239)
function removeCard(a)
for b=1,g.mainData.actRareTreasureData:getSelectNumLimit()do
if a["card"..b]then
a["card"..b]:removeFromParentAndCleanup(true)
a["card"..b]=nil
end
end
end
_B(_M,"removeListView",2114)
function dispose(a)
a:removeTime()
a:removeNoter()
a:removeRes()
a:removeCard()
super.dispose(a)
end end)
_R("game/modules/activity/actRareTreasure/ActRareTreasureProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actRareTreasureData}end
function _moduleRequestMethodName(a)return g.netConst.CS_ACT_RARE_TREASURE_GET_INFO end
function parseData(a,b)g.mainData.actRareTreasureData:parseData(b)end
function getData(a)return g.mainData.actRareTreasureData:getData()end
function getDbData(a)return g.mainData.actRareTreasureData:getDbData()end
function getActStartTime(a)return g.mainData.actRareTreasureData:getActStartTime()end
function getActEndTime(a)return g.mainData.actRareTreasureData:getActEndTime()end
function getInfo(a)return g.mainData.actRareTreasureData:getInfo()end
function setInfo(a,b)g.mainData.actRareTreasureData:setInfo(b)end
function csGeneratePool(a,b)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3474"))
return
end
local c={}
local d=a:getDbData()[1].unit
for e=1,d do
for f,h in pairs(g.mainData.actRareTreasureData.select_data[e])do
table.insert(c,h)
end
end
g.network:sendMsg(g.netConst.CS_ACT_RARE_TREASURE_GENERATEPOOL,function(c,d)
if c=="param"then
g.alertSuspend:showAlert(lang("translate_3492"))
return
end
if c=="generated"then
g.alertSuspend:showAlert(lang("translate_3493"))
return
end
local e=a:getInfo()
e.pool_generate=true
sendNotification(g.noteConst.ACT_RARE_TREASURE_REFRESH)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_68]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)
if b then
b(c)
end
end,{c})
end
function csReceiveReward(a,b,c)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3474"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_RARE_TREASURE_RECEIVE_REWARD,function(d,e)
if d=="param"then
g.alertSuspend:showAlert(lang("translate_3492"))
return
end
if d=="pool"then
g.alertSuspend:showAlert(lang("translate_3494"))
return
end
if d=="received"then
g.alertSuspend:showAlert(lang("translate_3495"))
return
end
local f=g.mainData.actRareTreasureData:getDbData()[1].consume
local h=g.mainData.actRareTreasureData:getDrawNum()
local i=g.mainData.actRareTreasureData:getDrawLimitNum()
local j=nil
if h>=i then
j=f[i]
else
j=f[h+1]
end
g.mainData.actRareTreasureData.rare_treasure_coin=g.mainData.actRareTreasureData.rare_treasure_coin-j
if next(d.extra)then
for k,l in pairs(d.extra)do
if l[1]==g.priceTypeConst.RARE_TREASURE_COIN then
g.mainData.actRareTreasureData.rare_treasure_coin=g.mainData.actRareTreasureData.rare_treasure_coin+l[3]
end
end
end
local m=a:getInfo()
m.pool[tostring(b)]=d.reward
sendNotification(g.noteConst.ACT_RARE_CARD_REFRESH)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_68]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)
if c then
c(d)
end
end,{b})
end
function csReset(a,b)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3496"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_RARE_TREASURE_RESET,function(c,d)
if c=="unreceived"then
g.alertSuspend:showAlert(lang("translate_3497"))
return
end
local e=a:getInfo()
e.pool={}
e.pool_generate=false
sendNotification(g.noteConst.ACT_RARE_TREASURE_REFRESH)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_68]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)
if b then
b(c)
end
end,{pos})
end
function csExchangeByRecharge(a,b)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3498"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_RARE_TREASURE_EXCHANGE_BY_RECHARGE,function(c,d)
if c=="recharge"then
g.alertSuspend:showAlert(lang("translate_3499"))
return
end
local e=a:getInfo()
local f=g.mainData.actRareTreasureData:getDbData()[1].price_exchange
local h=math.floor((e.recharge-e.recharge_use)/f)
g.mainData.actRareTreasureData.rare_treasure_coin=g.mainData.actRareTreasureData.rare_treasure_coin+h
local i={79,0,h}
g.rewardManager:addRewardsByFixTb({i},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{i})
e.recharge_use=e.recharge
sendNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_68]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)
if b then
b(c)
end
end,{})
end
function csExchangeByDailyScore(a,b)
if not g.mainData.actRareTreasureData:actRareTreasureIsOpen()then
g.alertSuspend:showAlert(lang("translate_3498"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_RARE_TREASURE_EXCHANGE_BY_DAILY_SCORE,function(c,d)
if c=="score"then
g.alertSuspend:showAlert(lang("translate_3500"))
return
end
local e=a:getInfo()
local f=g.mainData.actRareTreasureData:getDbData()[1].integral_exchange[e.daily_score_pos+1][2]
g.mainData.actRareTreasureData.rare_treasure_coin=g.mainData.actRareTreasureData.rare_treasure_coin+f
local h={79,0,f}
g.rewardManager:addRewardsByFixTb({h},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h})
e.daily_score_pos=e.daily_score_pos+1
sendNotification(g.noteConst.ACT_RARE_COIN_ADD_REFRESH)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_68]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_68)
if b then
b(c)
end
end,{pos})
end end)
_R("game/modules/activity/actRareTreasure/ActRareTreasureSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
TemplateItem=_RS"item.TemplateItem"
NORMAL_TYPE=1
ITEM_TYPE=2
HERO_TYPE=3
MONSTER_TYPE=5
HERO_LEGEND_ITEM=6
_B(_M,"ctor",982)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_rare_treasure_reward")
a:addChild(a.panel)
a.Panel_position=a.panel:getUIByName("Panel_position")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.Panel_select=a.panel:getUIByName("Panel_select")
a.Image_mask=a.panel:getUIByName("Image_mask")
a.Image_mask:setScale(1.1)
a.Image_select_icon=a.panel:getUIByName("Image_select_icon")
end
function setData(a,b)
if not b then
return
end
a.data=b
a.item_data=b.item_data
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b.item_data,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true)
a.Panel_position:addChild(a._icon)
g.fullScreenTipsManager:regTouchListenerEx(a.Panel_touch,function()a:clickHandler()end,function()a:longClickHandler()end)
if b.effect then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="touxiangkuang_up"
c.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.effectSprite:setScale(0.8)
a._icon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
a:setCurSelectData()
end
function setCurSelectData(a)
local b=a.data.unit
local c=a.data.index
local d=g.mainData.actRareTreasureData.select_data[b]
if d["item"..c]then
a.Panel_select:setVisible(true)
else
a.Panel_select:setVisible(false)
end
end
function clickHandler(a)
local b=a.data.unit
local c=a.data.index
local d=g.mainData.actRareTreasureData:getDbData()[1]["reward"..b.."_num"]
local e=g.mainData.actRareTreasureData.select_data[b]
if e["item"..c]then
e["item"..c]=nil
g.mainData.actRareTreasureData.select_data[b]=e
a.Panel_select:setVisible(false)
else
if g.util:getTblLen(e)>=d then
g.alertSuspend:showAlert(lang("translate_3502"))
else
e["item"..c]=c
g.mainData.actRareTreasureData.select_data[b]=e
a.Panel_select:setVisible(true)
end
end
sendNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN)
end
function longClickHandler(a)
local b=nil
local c=nil
local d={}
d[NORMAL_TYPE]=require("ui.fullScreenTips.TemplateNormalFullScreenTips")
d[ITEM_TYPE]=require("ui.fullScreenTips.TemplateItemFullScreenTips")
d[HERO_TYPE]=require("ui.fullScreenTips.TemplateHeroFullScreenTips")
d[MONSTER_TYPE]=require("ui.fullScreenTips.TemplateMonsterFullScreenTips")
d[HERO_LEGEND_ITEM]=require("ui.fullScreenTips.TemplateHeroLegendFullScreenTips")
local e=a.item_data[1]
local f=a.item_data[2]
local h=a.item_data[3]
if e==g.priceTypeConst.ITEM or e==g.priceTypeConst.ITEM_11 then
local i=TemplateItem:new()
i:initData(f,h)
c=g.fullScreenTipsManager.ITEM_TYPE
b={item=i,isShowInfoTips=true,isNotOpenOtherModule=false}
elseif e==g.priceTypeConst.HERO then
c=g.fullScreenTipsManager.HERO_TYPE
b={hid=f,isShowInfoTips=true,isNotOpenOtherModule=false}
elseif e==g.priceTypeConst.FASHION then
c=g.fullScreenTipsManager.ITEM_TYPE
b={fashionId=f,num=h}
else
c=g.fullScreenTipsManager.NORMAL_TYPE
b={rewardType=e,num=h}
end
local j=d[c]
if j==nil then return end
if b.item then
if b.item.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
g.moduleManager.open(g.panelNameConst.heroFragmentTips,b)
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT and b.item.dbItem.is_able_preview==2 then
if isOpenflag then
g.moduleManager.open(g.panelNameConst.itemChooseTips2,b.item)
else
g.moduleManager.open(g.panelNameConst.itemChooseTips,b.item)
end
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then
g.moduleManager.open(g.panelNameConst.spiritPopPanel,{tid=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE then
g.moduleManager.open(g.panelNameConst.brochureInfoTips,{brochureId=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
g.moduleManager.open(g.panelNameConst.brochureFragmentTips,{brochureFragmentId=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_PET then
g.moduleManager.open(g.panelNameConst.petInfoTips,{petId=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
g.moduleManager.open(g.panelNameConst.petFragmentTips,b)
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
g.moduleManager.open(g.panelNameConst.godAnimalPanel,{godAnimalId=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
g.moduleManager.open(g.panelNameConst.godAnimalFragmentPanel,{godAnimalFragmentId=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_GOD then
g.moduleManager.open(g.panelNameConst.godPopPanel,{godId=b.item.dbItem.id})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_GEM then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("translate_1566")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("translate_1566")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_PILL then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("translate_2064")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("ui_2601")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("translate_2101")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("translate_2636")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_BINGSHU_FRAGMENT then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("ui_3375")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT then
g.moduleManager.open(g.panelNameConst.halidomAndGemTip,{item=b.item,title=lang("translate_2730")})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND or b.item.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
g.moduleManager.open(g.panelNameConst.heroLegendItemPanel,{item=b.item,is_tempalte_item=true})
return
elseif b.item.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_SKILL then
g.moduleManager.open(g.panelNameConst.soulSkillPreviewPanel,b.item)
return
else
local k=j:new(b,sender)
g.layerManager.tipsLayer:addChild(k)
end
elseif b.hid then
local l=g.databaseManager.heroReader:getRowById(b.hid)
if l.is_show==1 then
g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=b.hid,isNotOpenOtherModule=b.isNotOpenOtherModule})
else
g.alertSuspend:showAlert(lang("hero_no_open"))
end
return
elseif b.rewardType then
local m=j:new(b,sender)
g.layerManager.tipsLayer:addChild(m)
elseif b.fashionId then
g.moduleManager.open(g.panelNameConst.fashionInfoPanel,b.fashionId)
elseif b.heroDressId then
if g.databaseManager.heroDressReader:getRowById(b.heroDressId).is_heroStory==1 then
g.moduleManager.open(g.panelNameConst.heroStoryDressInfoPanel,b.heroDressId)
else
g.moduleManager.open(g.panelNameConst.heroDressInfoPanel,b.heroDressId)
end
elseif b.heroTitleId then
g.moduleManager.open(g.panelNameConst.heroTitleInfoPanel,b.heroTitleId)
elseif b.babelTowerItemId then
g.moduleManager.open(g.panelNameConst.bagTowerItemTip,{tid=b.babelTowerItemId})
elseif b.twinsBattleItem then
g.moduleManager.open(g.panelNameConst.twinsBattleItemTipsInfoPanel,{item=b.twinsBattleItem})
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actRareTreasure/ActRareTreasureSelectUnit",function(...) module(...,_SU"BaseListViewCell",_PS)
ActRareTreasureSelectItem=_RM"activity.actRareTreasure.ActRareTreasureSelectItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActRareTreasureProxy=_RM"activity.actRareTreasure.ActRareTreasureProxy"
function ctor(a)
a.proxy=ActRareTreasureProxy:ins()
a:addNoter()
a:initLayout()
super.ctor(a)
end
function setData(a,b)
super.setData(a,b)
a.unit=b
if not a.unit then
return
end
local c=g.mainData.actRareTreasureData:getDbData()[1]["reward"..a.unit]
a.Image_bg:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"activity_rare_treasure/"..g.mainData.actRareTreasureData:getDbData()[1]["reward"..a.unit.."_bg"]))
a.Image_reward_name:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"activity_rare_treasure/"..g.mainData.actRareTreasureData:getDbData()[1]["reward"..a.unit.."_name_pic"]))
a.Label_tips_num:setText(g.mainData.actRareTreasureData:getDbData()[1]["reward"..a.unit.."_num"])
a.Label_num_limit:setText("/"..g.mainData.actRareTreasureData:getDbData()[1]["reward"..a.unit.."_num"])
local d=g.mainData.actRareTreasureData.select_data[a.unit]
a.Label_num_now:setText(g.util:getTblLen(d))
a._listViewAdapter:resetData(g.mainData.actRareTreasureData:dealSelectData(c,a.unit))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_rare_treasure_main_cell")
a:addChild(a.panel)
a.ListView_reward_show=a.panel:getUIByName("ListView_reward_show")
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_reward_name=a.panel:getUIByName("Image_reward_name")
a.Label_tips_num=a.panel:getUIByName("Label_tips_num")
a.Label_num_limit=a.panel:getUIByName("Label_num_limit")
a.Label_num_now=a.panel:getUIByName("Label_num_now")
g.util.addLabelStroke(a.Label_tips_num,ccc3(00,00,00))
a:initListView()
end
function refresCount(a)
if a.Label_num_now and a.unit then
local b=g.mainData.actRareTreasureData.select_data[a.unit]
a.Label_num_now:setText(g.util:getTblLen(b))
end
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward_show,ActRareTreasureSelectItem,63,5,3,63,0)
end
function addNoter(a)
if not hasNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a)then
regNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a.refresCount,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a)then
removeNotification(g.noteConst.ACT_RARE_TREASURE_CREATE_BTN,a)
end
end
_B(_M,"dispose",2809) end)
_R("game/modules/activity/actRecharge/ActivityRechargeCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityRechargeProxy=_RM"activity.actRecharge.ActivityRechargeProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2409,"initlayout",7612,"createTabEvent",4379,"createTabSound",3361,"onChooseCall",4405)
function getReward(a)
local b=a.proxy:getRechargeNumGold()
if b<a.recharge then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actRecharge_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:onGet()
end
end
g.festivalManager:updateRemoteCsv(c)
end
_B(_M,"onGet",7431,"initIcon",6159,"setData",8184,"setBtnState",7374,"dispose",2911) end)
_R("game/modules/activity/actRecharge/ActivityRechargeItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityRechargeCell=_RM"activity.actRecharge.ActivityRechargeCell"
ActivityRechargeProxy=_RM"activity.actRecharge.ActivityRechargeProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityRechargeProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.RECHARGE,function()a:dataReady()end)
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.RECHARGE)
a:initlayout()
a:initList()
a:setData()
local b=function()a:resetListData()end
a.proxy:setUpdateListFun(b)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_recharge")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
local b=g.festivalManager:getDb(g.festivalConst.RECHARGE):getAllIds()
a.datas={}
for c,d in ipairs(b)do
local e=g.festivalManager:getDb(g.festivalConst.RECHARGE):getRowById(d)
table.insert(a.datas,e)
end
end
function resetItem(a)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.RECHARGE,function()
if a._listViewAdapter then
a._listViewAdapter:selectedIndex(1)
end
end)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",523,"initList",4235,"resetListData",1804,"getListData",5962,"sortByGet",6286,"setData",5591,"createInstance",239,"dispose",3973) end)
_R("game/modules/activity/actRecharge/ActivityRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",3054,"onFestivalUpData",163,"parseData",591,"regBind",6966)
function _goldAllChange(a,b)
if a.gold_all<g.mainData.userdata.gold_recharge_accum_all then
a.rechargeData["recharge_gold"]=(g.mainData.userdata.gold_recharge_accum_all-a.gold_all)/10+a.rechargeData["recharge_gold"]
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_5]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_5)
if a.updateFun then
a.updateFun()
end
end
function onRechargeAccum(a,b)
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE)then
return
end
local c=b.data["num"]
a.rechargeData["recharge_gold"]=c+a.rechargeData["recharge_gold"]
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_5]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_5)
if a.updateFun then
a.updateFun()
end
end
_B(_M,"setUpdateListFun",587,"essentialData",678,"getRechargeNumGold",538,"getGotRewards",1905,"getGotRewardsLength",3220)
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGE_GET_REWARD,e,{b,c})
end
function onGetReward(a,b,c,d,e)
local f=a:getGotRewards()
f[tostring(d)]=true
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_5]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_5)
if e then e()end
end
function showRechargePoint(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_5)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE)then
return false
end
local c=g.festivalManager:getDb(g.festivalConst.RECHARGE)
if not a.rechargeData or not a.rechargeData["recharge_gold"]or not c then
return false
end
local d=c:getAllIds()
for e,f in ipairs(d)do
local h=c:getRowById(f)
local i=tostring(h["recharge"])
if h["recharge"]<=a.rechargeData["recharge_gold"]then
if a:checkGetRewardByNum(h["recharge"])==nil then
return true
end
end
end
return false
end
_B(_M,"checkGetRewardByNum",1518) end)
_R("game/modules/activity/actRecharge2/ActivityRechargeCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityRechargeProxy=_RM"activity.actRecharge2.ActivityRechargeProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2409,"initlayout",7612,"createTabEvent",4379,"createTabSound",3361,"onChooseCall",4405)
function getReward(a)
local b=a.proxy:getRechargeNumGold()
if b<a.recharge then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE_2)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actRecharge_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:onGet()
end
end
g.festivalManager:updateRemoteCsv(c)
end
_B(_M,"onGet",7431,"initIcon",6159)
function setData(a,b,c)
a.index=c
a.recharge=b["recharge"]
a.reward=b["reward"]
a.Label_des1:setText(b["des"])
a.discount=b["discount"]
a.ware_buy_type=b["ware_buy_type"]
a.fn=b["fn"]
local d=a.proxy:getRechargeNumGold()
if a.proxy:getRechargeNumGold()>a.recharge then
d=a.recharge
end
a.Label_schedule:setText(string.format("%s/%s",d,a.recharge))
a:closeItems()
if a.ware_buy_type==2 then
a._listViewAdapter:regUI(a.ListView_reward,ActivityItemCell,125,5,1,105,0)
else
a._listViewAdapter:regUI(a.ListView_reward,ActivityItemCell,100,5,1,105,0)
end
local e={}
for f=1,#a.reward do
e[f]={reward=a.reward[f],max=#a.reward,type=a.ware_buy_type,isShowName=true}
end
a._listViewAdapter:resetData(e)
a:setBtnState()
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
local g=a.discount>0
a.img_discount:setVisible(g)
a.lb_discount:setVisible(g)
end
_B(_M,"setBtnState",7374,"dispose",2911) end)
_R("game/modules/activity/actRecharge2/ActivityRechargeItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityRechargeCell=_RM"activity.actRecharge2.ActivityRechargeCell"
ActivityRechargeProxy=_RM"activity.actRecharge2.ActivityRechargeProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityRechargeProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.RECHARGE_2,function()a:dataReady()end)
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.RECHARGE_2)
a:initlayout()
a:initList()
a:setData()
local b=function()a:resetListData()end
a.proxy:setUpdateListFun(b)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_recharge")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
local b=g.festivalManager:getDb(g.festivalConst.RECHARGE_2):getAllIds()
a.datas={}
for c,d in ipairs(b)do
local e=g.festivalManager:getDb(g.festivalConst.RECHARGE_2):getRowById(d)
table.insert(a.datas,e)
end
end
function resetItem(a)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.RECHARGE_2,function()
if a._listViewAdapter then
a._listViewAdapter:selectedIndex(1)
end
end)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",523,"initList",4235,"resetListData",1804,"getListData",5962,"sortByGet",6286,"setData",5591,"createInstance",239,"dispose",3973) end)
_R("game/modules/activity/actRecharge2/ActivityRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",3054,"onFestivalUpData",163,"parseData",591)
function regBind(a)
if a.isBind then return end
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE_2)then
return
end
a.rechargeData=g.mainData.activityData:getRechargeData2()
if not a.rechargeData or not a.rechargeData["recharge_gold"]then
return
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._goldAllChange,a)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
a.isBind=true
end
function _goldAllChange(a,b)
if a.gold_all<g.mainData.userdata.gold_recharge_accum_all then
a.rechargeData["recharge_gold"]=(g.mainData.userdata.gold_recharge_accum_all-a.gold_all)/10+a.rechargeData["recharge_gold"]
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_73]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_73)
if a.updateFun then
a.updateFun()
end
end
function onRechargeAccum(a,b)
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE_2)then
return
end
local c=b.data["num"]
a.rechargeData["recharge_gold"]=c+a.rechargeData["recharge_gold"]
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_73]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_73)
if a.updateFun then
a.updateFun()
end
end
_B(_M,"setUpdateListFun",587,"essentialData",678)
function getRechargeNumGold(a)return a.rechargeData["recharge_gold"]or 0 end
function getGotRewards(a)
local b=g.mainData.activityData:getRechargeData2()
return b["got_rewards"]
end
_B(_M,"getGotRewardsLength",3220)
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGE_GET_REWARD_2,e,{b,c})
end
function onGetReward(a,b,c,d,e)
local f=a:getGotRewards()
f[tostring(d)]=true
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_73]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_73)
if e then e()end
end
function showRechargePoint(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_73)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE_2)then
return false
end
local c=g.festivalManager:getDb(g.festivalConst.RECHARGE_2)
if not a.rechargeData or not a.rechargeData["recharge_gold"]or not c then
return false
end
local d=c:getAllIds()
for e,f in ipairs(d)do
local h=c:getRowById(f)
local i=tostring(h["recharge"])
if h["recharge"]<=a.rechargeData["recharge_gold"]then
if a:checkGetRewardByNum(h["recharge"])==nil then
return true
end
end
end
return false
end
_B(_M,"checkGetRewardByNum",1518) end)
_R("game/modules/activity/actRechargeCustomize/ActRechargeCustomizeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActRechargeCustomizeProxy=_RM"activity.actRechargeCustomize.ActRechargeCustomizeProxy"
ActRechargeCustomizeCellItem=_RM"activity.actRechargeCustomize.ActRechargeCustomizeCellItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)a.proxy=ActRechargeCustomizeProxy:ins()a:initlayout()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_customizeRechargeCell")
a:addChild(a.panel)
a.image_line=a.panel:getUIByName("Image_line")
a.button_recharge=a.panel:getUIByName("Button_recharge")
a.button_get=a.panel:getUIByName("Button_get")
a.labelNum=a.panel:getUIByName("Label_num")
a.labelProgress=a.panel:getUIByName("Label_rechargeNum")
a.listView=a.panel:getUIByName("ListView_2")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a._listViewAdapter:regUI(a.listView,nil,110,20,1,110,0)
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(796,60))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function _cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ActRechargeCustomizeCellItem")
if d~=nil then
return d
end
d=ActRechargeCustomizeCellItem:new()
d:setCellType("ActRechargeCustomizeCellItem")
return d
end
_B(_M,"createTabSound",3371,"createTabEvent",4201)
function setData(a,b,c)
super.setData(a,b,c)
a.rechargeId=b["id"]
a.record=b
a.rewardInfo=a.proxy:getRewardInfoById(a.rechargeId)
a:initRewards()
a:setCellState()
a:updateListView()
end
function initRewards(a)
a.rewards={}
a.limits={}
for b=1,a.record.group_num do
a.rewards[b]=a.record["reward_group_"..b]
a.limits[b]=a.record["group_lv_limit_"..b]
end
end
function updateListView(a)
local b=function(b)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(g.panelNameConst.itemGroupChoosePanel,{rewards=a.rewards,limits=a.limits,result=g.mainData.actRechargeCustomizeData:getSelectedById(a.rechargeId),id=b,cb=function(b)
if b then
g.mainData.actRechargeCustomizeData:setSelectedById(a.rechargeId,b)
a.proxy:chooseReward(a.rechargeId,b)
end
a:updateListView()
end})
end
local c={record=a.record,flag=a.state~=3,cb=b}
local d={}
for e=1,a.record.group_num do
d[e]=c
end
a._listViewAdapter:resetData(d)
end
function setCellState(a)
a.button_recharge:setVisible(true)
a.button_get:setVisible(true)
a.state=1
if a.rewardInfo["recharge_num"]>0 and a.rewardInfo["recieve_num"]<a.rewardInfo["recharge_num"]then
a.state=2
end
if a.rewardInfo["recieve_num"]>=a.record["reward_num"]then
a.state=3
end
if a.state==3 then
a.icon:setVisible(true)
a.button_recharge:setVisible(false)
a.button_recharge:setTouchEnabled(false)
a.button_get:setVisible(false)
else
a.icon:setVisible(false)
a.button_recharge:setTouchEnabled(true)
a.button_get:setVisible(a.state==2)
a.button_recharge:setVisible(a.state==1)
end
a.labelNum:setText(a.record.charge_require*10)
local b=a.record.reward_num-a.rewardInfo.recieve_num
a.labelProgress:setText(b.."/"..a.record.reward_num)
end
function onRecharge(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
function onGetReward(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local b=g.mainData.actRechargeCustomizeData:getSelectedById(a.rechargeId)
local c=0
for d,e in pairs(b)do
c=c+1
end
if c~=a.record.group_num then
g.alertSuspend:showAlert(lang("translate_2484"))
return
end
local f=function()
local c={}
for d=1,a.record.group_num do
table.insert(c,a.record["reward_group_"..d][b[d]])
end
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ACT_RECHARGE_CUSTOMIZE_REFRESH)
end
a.proxy:recieveReward(a.rechargeId,f)
end
_B(_M,"dispose",965) end)
_R("game/modules/activity/actRechargeCustomize/ActRechargeCustomizeCellItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActRechargeCustomizeProxy=_RM"activity.actRechargeCustomize.ActRechargeCustomizeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
a.proxy=ActRechargeCustomizeProxy:ins()
a.items={}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_customizeItem")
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
a.rechargeId=a.record.id
a.selectId=g.mainData.actRechargeCustomizeData:getSelectedById(a.rechargeId)[c]
a.index=c
a.flag=b.flag
a:createIcon()
end
function createIcon(a,b)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if a.selectId then
local c=a.record["reward_group_"..a.index][a.selectId]
if a.flag then
a._icon=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_5,true)
a.imageChange:setVisible(true)
else
a._icon=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.imageChange:setVisible(false)
end
else
a._icon=a:_creatIconPlus()
a.imageChange:setVisible(false)
end
a.imageIcon:addChild(a._icon,1)
end
_B(_M,"_creatIconPlus",5158)
function onIcon(a)
if a.cb and a.flag then
a.cb(a.index)
end
end end)
_R("game/modules/activity/actRechargeCustomize/ActRechargeCustomizeItem",function(...) module(...,_SU"BaseUI",_PS)
ActRechargeCustomizeCell=_RM"activity.actRechargeCustomize.ActRechargeCustomizeCell"
ActRechargeCustomizeProxy=_RM"activity.actRechargeCustomize.ActRechargeCustomizeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)a.proxy=ActRechargeCustomizeProxy:ins()a:dataReady()end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)
a:initPanel()
a:resetList()
regNotification(g.noteConst.NOTE_ACT_RECHARGE_CUSTOMIZE_REFRESH,a.resetList,a)
g.mainData.actRechargeCustomizeData:bindSetter("isRechargeChange",a._rechargeChange,a)
end
_B(_M,"_rechargeChange",173)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_activity_customizeRecharge")
a:addChild(a.panel)
a.listView_reward=a.panel:getUIByName("ListView_reward")
a.label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.label_time,ccc3(0,0,0))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_reward,ActRechargeCustomizeCell,166,5,1,900,0)
local b=a.db.endTime-g.timeManager:getServerTime()
a.label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter1:setLessTime(b)
a.panel:addEvent({Button_desc=function()g.moduleManager.open(g.panelNameConst.introductionPanel,66)end})
a.panel:addTouchBeginSoundMap({Button_desc=g.soundConst.SOUND_UI_NORMAL_CLICK})
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",524)
function resetList(a)local b=a.proxy:getSortedDbdata()a._listViewAdapter:resetData(b)end
function dispose(a)
g.mainData.actRechargeCustomizeData:unbindSetter("isRechargeChange",a)
removeNotification(g.noteConst.NOTE_ACT_RECHARGE_CUSTOMIZE_REFRESH,a)
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a._timeLblAdapter1:dispose()
a._timeLblAdapter1=nil
end
_B(_M,"createInstance",239) end)
_R("game/modules/activity/actRechargeCustomize/ActRechargeCustomizeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",2)
function getSortedDbdata(a)
if not a.dateTab then
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_CUSTOMIZE)
local b=a.db:getAllIds()
a.dateTab={}
for c,d in ipairs(b)do
a.dateTab[c]=a.db:getRowById(d)
end
end
local e={}
for f,h in ipairs(a.dateTab)do
local i=a:getRewardInfoById(h.id)
if h.reward_num>i.recieve_num and i.recieve_num<i.recharge_num then
table.insert(e,h)
end
end
for j,k in ipairs(a.dateTab)do
local l=a:getRewardInfoById(k.id)
if k.reward_num>l.recieve_num and l.recieve_num>=l.recharge_num then
table.insert(e,k)
end
end
for m,n in ipairs(a.dateTab)do
local o=a:getRewardInfoById(n.id)
if n.reward_num<=o.recieve_num then
table.insert(e,n)
end
end
return e
end
function recieveReward(a,b,c)
local d=function(d,e)a:onReceiveReward(d,e,b,c)end
g.network:sendMsg("activityRechargeCustomize.receiveReward",d,{b})
end
function onReceiveReward(a,b,c,d,e)
g.mainData.actRechargeCustomizeData:setRecieveNumById(d)
if e then e()end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_61]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_61)
end
function chooseReward(a,b,c,d)
local e={}
for f,h in pairs(c)do
e[tostring(f)]=h
end
g.network:sendMsg("activityRechargeCustomize.chooseRewardGift",function(a,b)
if d then d()end
end,{b,e})
end
function getRewardInfoById(a,b)
return g.mainData.actRechargeCustomizeData:getRewardInfoById(b)
end end)
_R("game/modules/activity/actRechargeDouble/ActRechargeDoubleItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239)
function ctor(a)
super.ctor(a)
a:initlayout()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_45]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_45)
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_activity_recharge_double")
a:addChild(a._panel)
a.panel_pos=a._panel:getUIByName("Panel_position")
a.label_word=a._panel:getUIByName("Label_word")
a.label_des=a._panel:getUIByName("Label_des")
a.label_des2=a._panel:getUIByName("Label_des2")
a.armature=g.spineSpriteManager:getLihuiSprite(1102)
a.panel_pos:addChild(a.armature)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_go"]=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
return b
end
_B(_M,"createTabSound",1950)
function dispose(a)
a._panel=nil
a.armature:dispose()
super.dispose(a)
end end)
_R("game/modules/activity/actRechargeDouble/ActRechargeDoubleProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.isActOpen=nil end
function getActOverTime(a)
local b=g.databaseManager.currentConfigReader:getConfig()
a.openTime=a.openTime or a:getOpenTime()
local c=tonumber(a.openTime)+b["recharge_double_ui_continue"]
return c
end
function checkActIsOpen(a)
local b=g.databaseManager.currentConfigReader:getConfig()
a.openTime=a.openTime or a:getOpenTime()
local c=tonumber(a.openTime)+b["recharge_double_ui_continue"]
local d=g.timeManager:getServerTime()
local e=tonumber(a.openTime)<=d and c>d
if a.isActOpen and not e then
a.isActOpen=false
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_45]:clearState()
end
a.isActOpen=e
return e
end
function getOpenTime(a)
local b=g.databaseManager.currentConfigReader:getConfig()
local c=g.timeManager:getServerTime()
local d=0
for e,f in ipairs(b["recharge_double_begin_time"])do
local h=g.timeUtil:getSecondByString(string.sub(f,3,14))
if h>c then
return d
end
d=h
end
return d
end
function getRpNodeIsShow(a)
if not a:checkActIsOpen()then
return false
end
local b=g.mainData.configData:getConfig("actRechargeDoubleEndStamp")
if b~=nil and g.timeUtil:checkTimeIsToday(b)then
return false
else
g.mainData.configData:setConfig("actRechargeDoubleEndStamp",g.timeManager:getServerTime())
return true
end
end end)
_R("game/modules/activity/actRechargeFund/ActRechargeFundPanel",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)ActRechargeFundProxy=require("game.modules.activity.actRechargeFund.ActRechargeFundProxy")
LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")ActRechargeFundUnit=require("game.modules.activity.actRechargeFund.ActRechargeFundUnit")
function removeRes(self)end function loadRes(self)end
function addNoter(self)self.proxy:bindSetter("info",self.infoChanged,self)end
function removeNoter(self)self.proxy:unbindSetter("info",self)end
function ctor(self)super.ctor(self)self.proxy=ActRechargeFundProxy:ins()self:loadRes()self.proxy:checkDataAvialable(function()
self:dataReady()end)end function dataReady(self)self.dbdata=self.proxy:getDbData()self.act_stage=self.proxy:getActStage()
self:refreshRedpoint()self:initlayout()self:addNoter()end
function initlayout(self)self.layout=g.baseJsonUI:new("UI_activity_recharge_fund_main")self:addChild(self.layout)
self:buyTimePerformWithDelay()self:initTop()self:initMiddle()self:initBottom()end
function buyTimePerformWithDelay(self)if self.act_stage==g.actRechargeFundConst.BUY_STAGE then local time=self.proxy:getActStageForLeftTime()
g.util:performWithDelay(self,function(...)self:removeTime()self:initTimer()self:refreshRedpoint()
sendNotification(g.actRechargeFundConst.BUY_STAGE_OVER)end,time)end end
function initTop(self)self.ui_num_1=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)self.ui_num_1:setScale(0.6)
self.ui_num_1:setAnchorPoint(0,0)self.layout:getUIByName("Panel_num1"):addChild(self.ui_num_1)self.ui_num_2=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
self.ui_num_2:setScale(0.6)self.ui_num_2:setAnchorPoint(0,0)self.layout:getUIByName("Panel_num2"):addChild(self.ui_num_2)
self.ui_num_3=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)self.ui_num_3:setScale(0.6)self.ui_num_3:setAnchorPoint(0,0)
self.layout:getUIByName("Panel_num3"):addChild(self.ui_num_3)self.ui_num_1:setText(self.dbdata[1].price*10)
self.ui_num_2:setText(self.dbdata[2].price*10)self.ui_num_3:setText(self.dbdata[3].price*10)self.totalGoldTab={}
local init_pos_x=self.layout:getUIByName("Panel_totalGold"):getPositionX()for i=1,7 do self.totalGoldTab[i]=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,8)
self.totalGoldTab[i]:setScale(0.65)self.totalGoldTab[i]:setAnchorPoint(0.5,0.5)self.totalGoldTab[i]:setPositionX(0-(7-i)*33)
self.layout:getUIByName("Panel_totalGold"):addChild(self.totalGoldTab[i])end g.util.addLabelStroke(self.layout:getUIByName("Label_des1"),ccc3(0,0,0))
g.util.addLabelStroke(self.layout:getUIByName("Label_des2"),ccc3(0,0,0))g.util.addLabelStroke(self.layout:getUIByName("Label_des3"),ccc3(0,0,0))
g.util.addLabelStroke(self.layout:getUIByName("Label_des4"),ccc3(0,0,0))g.util.addLabelStroke(self.layout:getUIByName("Label_6"),ccc3(0x45,0x03,0x0d))
g.util.addLabelStroke(self.layout:getUIByName("Label_time"),ccc3(0,0,0))self:setTotalGold()self:initTimer()
end function infoChanged(self)self:setTotalGold()self:refreshRedpoint()self:setBottomLabel()end
function setTotalGold(self)local va_buy=self.proxy:getInfo().va_buy or{}local totalGold=0 for k,times in pairs(va_buy)do
local gold=0 for _,gold_per in ipairs(self.dbdata[tonumber(k)].way)do gold=gold+gold_per[3]end totalGold=totalGold+times*gold
end local len=#g.stringUtil.utfStrToTable(totalGold)local left_len=7-len local s=""if left_len>=1 then
for i=1,left_len do s=s.."0"end end local str=s..totalGold local tab=g.stringUtil.utfStrToTable(str)for i,v in ipairs(self.totalGoldTab)do
v:setText(tab[i])end end function initTimer(self)local time=self.proxy:getActStageForLeftTime()self.Label_time=self.layout:getUIByName("Label_time")
self.Label_time:setText(g.timeUtil:getTimeString(time))self._timeLblAdapter=LessTimeLabelAdapter:new()
self._timeLblAdapter:regInfo(self.Label_time,self._lessTimerChangeFunc,self,self._lessTimerComplete,self)
self._timeLblAdapter:setLessTime(time)end
function _lessTimerChangeFunc(self,sec)local str=lang("translate_2386")if self.proxy:getActStage()==g.actRechargeFundConst.GET_REWARD_STAGE then
str=lang("translate_2387")end return(str..g.timeUtil:getDayTimeStringBySecond(sec))end
function _lessTimerComplete(self)self:removeTime()end
function removeTime(self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil
end end function initMiddle(self)self.units={}for i,v in ipairs(self.dbdata)do self["unit_node"..i]=self.layout:getUIByName("Panel_cell"..i)
local unit=ActRechargeFundUnit:new(v)self["unit_node"..i]:addChild(unit)self.units[i]=unit end end
function initBottom(self)self.Label_bottom=self.layout:getUIByName("Label_1")g.util.addLabelStroke(self.Label_bottom,ccc3(0,0,0))
self:setBottomLabel()end function setBottomLabel(self)local data=self.proxy:getDbData()local recive_day=#data[1].way
self.Label_bottom:setText(string.format(lang("translate_2388"),recive_day))end
function refreshRedpoint(self)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_57]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_57)
end function createTabEvent(self)end
function createTabSound(self)end
function createInstance(self)return Layout:create()end
function dispose(self)if type(self.units)=="table"then for k,v in ipairs(self.units)do if v and v.dispose then
v:dispose()end end end self.units=nil self:removeTime()self:removeNoter()self:removeRes()super.dispose(self)
end
end end,true)
_R("game/modules/activity/actRechargeFund/ActRechargeFundProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actRechargeFundData}end
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_RECHARGE_FUND_GETINFO end
function parseData(a,b)g.mainData.actRechargeFundData:parseData(b)end
_B(_M,"recReward",519)
function getData(a)return g.mainData.actRechargeFundData:getData()end
function getDbData(a)return g.mainData.actRechargeFundData:getDbData()end
function getActStartTime(a)return g.mainData.actRechargeFundData:getActStartTime()end
function getActEndTime(a)return g.mainData.actRechargeFundData:getActEndTime()end
function getRechargeEndTime(a)
local b=a:getDbData()
local c=a:getActStartTime()
return c+b[1].buy_time*86400
end
function checkShowRedPoint(a)
local b=a:getDbData()
local c=a:getActStartTime()
local d=c+b[1].buy_time*86400
local e=a:getActEndTime()
local f=g.timeManager:getServerTime()
if c<=f and f<=d then
local h=g.mainData.userdata:checkIsTodayFirstLogin()
return h
end
local i=g.timeManager:getServerTime()-g.timeUtil:getToday0AmTimeStamp(d)
local j=math.ceil(i/86400)
j=math.min(j,a:getReciveDays())
local k=g.mainData.actRechargeFundData.info.va_receive
local l=g.mainData.actRechargeFundData.info.va_buy
if d<f and f<e then
if g.util:getTblLen(l)<=0 then
return false
end
for m,n in pairs(l)do
if not k[m]then
return true
end
if k[m]<j then
return true
end
end
end
return false
end
function getReciveDays(a)local b=a:getDbData()return b[1].total_time-b[1].buy_time end
function getActStage(a)return g.mainData.actRechargeFundData:getActStage()end
function getRechargeTimeLeft(a)
local b=a:getDbData()
local c=a:getActStartTime()
local d=g.timeManager:getServerTime()
local e=c+b[1].buy_time*86400
return e-d
end
_B(_M,"getRewardTimeLeft",2746)
function getActStageForLeftTime(a)
local b=a:getActStage()
if b==g.actRechargeFundConst.BUY_STAGE then
return a:getRechargeTimeLeft()
end
if b==g.actRechargeFundConst.GET_REWARD_STAGE then
return a:getRewardTimeLeft()
end
return 0
end
function getInfo(a)return g.mainData.actRechargeFundData.info end
function setInfo(a,b)g.mainData.actRechargeFundData.info=b end
function bindSetter(a,b,c,d)g.mainData.actRechargeFundData:bindSetter(b,c,d)end
function unbindSetter(a,b,c)g.mainData.actRechargeFundData:unbindSetter(b,c)end
function actIsOpen(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_FUND)then
return false
end
if a:getActStage()==g.actRechargeFundConst.GET_REWARD_STAGE and g.util:getTblLen(a:getInfo().va_buy)<=0 then
return false
end
return true
end end)
_R("game/modules/activity/actRechargeFund/ActRechargeFundRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListItem=_RM"reward.cell.RewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",980)
function setData(a,b)
super.setData(a,b)
a._label_day:setText(string.format(lang("translate_70"),b.day))
a._listViewAdapter:resetData(b.reward)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_recharge_fund_list")
a:addChild(a.panel)
a._listView_item=a.panel:getUIByName("ListView_reward")
a._label_day=a.panel:getUIByName("Label_day")
a:initListView()
end
_B(_M,"initListView",3778,"dispose",2062) end)
_R("game/modules/activity/actRechargeFund/ActRechargeFundRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListItem=_RM"activity.actRechargeFund.ActRechargeFundRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3265)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_recharge_fund_rewardShow")
a:addWidget(a.panel)
a.ListView_list=a.panel:getUIByName("ListView_rewardshow")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ListItem,160,5,1,185,0)
local b={}
for c,d in ipairs(a.data.way)do
local e={}
e[1]=d
table.insert(b,{day=c,reward=e})
end
a._listViewAdapter:resetData(b)
end
function getName(a)return g.panelNameConst.actRechargeFundRewardPanel end
_B(_M,"dispose",1878) end)
_R("game/modules/activity/actRechargeFund/ActRechargeFundUnit",function(...) module(...,_SU"BaseUI",_PS)
ActRechargeFundProxy=_RM"activity.actRechargeFund.ActRechargeFundProxy"
function ctor(a,b)
super.ctor(a)
a.proxy=ActRechargeFundProxy:ins()
a.data=b
a:loadRes()
a:initlayout()
a:addNoter()
end
function initlayout(a)
a:initBuy()
a:initReward()
a:refreshUI()
end
function initBuy(a)
a.layout_buy=g.baseJsonUI:new("UI_activity_recharge_fund_buyCell")
a:addChild(a.layout_buy)
a.Image_boughtBg=a.layout_buy:getUIByName("Image_boughtBg")
a.Label_bought=a.layout_buy:getUIByName("Label_bought")
a.Label_bought1=a.layout_buy:getUIByName("Label_bought1")
a.Label_bought2=a.layout_buy:getUIByName("Label_bought2")
g.util.addLabelStroke(a.Label_bought,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_bought1,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_bought2,ccc3(0,0,0))
a.Label_vipLimit=a.layout_buy:getUIByName("Label_buyLimit")
a.Image_shadow=a.layout_buy:getUIByName("Image_shadow")
a.Image_shadow:setVisible(false)
a.Image_shadow:setZOrder(2)
a.layout_buy:addEvent(a:createLayoutBuyEventTab())
a.layout_buy:addTouchBeginSoundMap(a:createLayoutBuyTabSound())
local b=a.layout_buy:getUIByName("Label_name")
b:setVisible(false)
a.fund_num=g.baseNumberImage:new(g.numberImageConst.LICAI_NUM,0)
a.fund_num:setAnchorPoint(0.75,0.5)
a.fund_num:setPosition(ccp(b:getPosition()))
a.layout_buy:addChild(a.fund_num)
a.fund_num:setText(a.data.price*10)
local c=a.layout_buy:getUIByName("Label_goldNum")
local d=0
for e,f in ipairs(a.data.way)do
d=d+f[3]
end
c:setText(d)
local h=a.layout_buy:getUIByName("Image_gold")
h:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"icon/public_icon_goldBasket"..a.data.id))
end
function createLayoutBuyEventTab(a)
local b={}
b["Button_buy"]=function()a:buy()end
b["Button_rewardShow"]=function()a:rewardShow()end
return b
end
function createLayoutRewardEventTab(a)
local b={}
b["Button_get"]=function()a:getReward()end
b["Button_rewardShow_0"]=function()a:rewardShow()end
return b
end
function createLayoutBuyTabSound(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardShow"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createLayoutRewardTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardShow_0"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function buy(a)
print("BuyvBuyBuyBuyBuyBuyBuyBuyBuy")
local b=a.proxy:getInfo().va_buy[tostring(a.data.id)]or 0
if b>=a.data.maxBuy_times then
g.alertSuspend:showAlert(lang("translate_2383"))
return
end
g.moduleManager.open(g.panelNameConst.vipPanel)
end
function getReward(a)
local b=a.proxy:getActEndTime()
local c=g.timeManager:getServerTime()
if c>b then
g.alertSuspend:showAlert(lang("translate_2384"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGE_FUND_RECREWARD,function(b,c)
if b=="ok"then
a:addGold()
a:setInfo()
end
end,{a.data.id})
end
function setInfo(a)
local b=a.proxy:getInfo()
b.va_receive[tostring(a.data.id)]=b.va_receive[tostring(a.data.id)]or 0
b.va_receive[tostring(a.data.id)]=b.va_receive[tostring(a.data.id)]+1
a.proxy:setInfo(b)
end
function addGold(a)
local b=a.proxy:getInfo().va_receive[tostring(a.data.id)]or 0
local c=a.proxy:getInfo().va_buy[tostring(a.data.id)]
local d=a.data.way[b+1]
g.rewardManager:addRewardByInfo(d[1],d[2],d[3]*c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{d[1],d[2],d[3]*c}})
end
function rewardShow(a)
print("RewardShowRewardShowRewardShow")
g.moduleManager.open(g.panelNameConst.actRechargeFundRewardPanel,a.data)
end
function initReward(a)
a.layout_reward=g.baseJsonUI:new("UI_activity_recharge_fund_returnCell")
a:addChild(a.layout_reward)
a.Image_boughtBg_re=a.layout_reward:getUIByName("Image_boughtBg")
a.Label_bought_re=a.layout_reward:getUIByName("Label_bought")
a.Label_bought_re1=a.layout_reward:getUIByName("Label_bought1")
a.Label_bought_re2=a.layout_reward:getUIByName("Label_bought2")
g.util.addLabelStroke(a.Label_bought_re,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_bought_re1,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_bought_re2,ccc3(0,0,0))
a.Label_day_re=a.layout_reward:getUIByName("Label_day")
a.Button_get=a.layout_reward:getUIByName("Button_get")
a.Label_goldNum_re=a.layout_reward:getUIByName("Label_goldNum_0")
a.layout_reward:addEvent(a:createLayoutRewardEventTab())
a.layout_reward:addTouchBeginSoundMap(a:createLayoutRewardTabSound())
end
function refreshUI(a)
local b=a.proxy:getInfo().va_buy[tostring(a.data.id)]or 0
a.Label_vipLimit:setText(string.format(lang("translate_2483"),(a.data.maxBuy_times-b),a.data.maxBuy_times))
local c=a.proxy:getActStage()
a.layout_buy:setVisible(c==g.actRechargeFundConst.BUY_STAGE)
a.layout_reward:setVisible(c==g.actRechargeFundConst.GET_REWARD_STAGE)
local d=a.proxy:getInfo().va_buy[tostring(a.data.id)]
local e=a.proxy:getInfo().va_receive[tostring(a.data.id)]
if d then
a.Image_boughtBg:setVisible(true)
a.Label_bought:setVisible(true)
a.Label_bought1:setVisible(true)
a.Label_bought2:setVisible(true)
a.Label_bought:setText(d)
a.Image_boughtBg_re:setVisible(true)
a.Label_bought_re:setVisible(true)
a.Label_bought_re1:setVisible(true)
a.Label_bought_re2:setVisible(true)
a.Label_bought_re:setText(d)
local f=g.timeUtil:getToday0AmTimeStamp(a.proxy:getRechargeEndTime())
local h=g.timeManager:getServerTime()-f
local i=math.ceil(h/86400)
i=math.min(i,a.proxy:getReciveDays())
local j=0
if not e then
j=1
else
if i>e then
j=e+1
else
j=e
end
end
a.Label_day_re:setText(string.format(lang("translate_2385"),j))
a.Label_goldNum_re:setText(a.data.way[j][3]*d)
a.Button_get:setVisible(true)
if e then
a.Button_get:setVisible(i>e)
end
else
a.Image_boughtBg:setVisible(false)
a.Label_bought:setVisible(false)
a.Label_bought1:setVisible(false)
a.Label_bought2:setVisible(false)
a.Image_boughtBg_re:setVisible(false)
a.Label_bought_re:setVisible(false)
a.Label_bought_re1:setVisible(false)
a.Label_bought_re2:setVisible(false)
if c==g.actRechargeFundConst.GET_REWARD_STAGE then
a.layout_reward:setVisible(false)
a.layout_buy:setVisible(true)
a.layout_buy:getUIByName("Button_rewardShow"):setVisible(false)
a.layout_buy:getUIByName("Button_buy"):setVisible(false)
a.Image_shadow:setVisible(true)
end
end
end
_B(_M,"createInstance",239,"dispose",1689)
function addNoter(a)
a.proxy:bindSetter("info",a.refreshUI,a)
regNotification(g.actRechargeFundConst.BUY_STAGE_OVER,a.refreshUI,a)
end
function removeNoter(a)
a.proxy:unbindSetter("info",a)
if hasNotification(g.actRechargeFundConst.BUY_STAGE_OVER,a)then
removeNotification(g.actRechargeFundConst.BUY_STAGE_OVER,a)
end
end
_B(_M,"loadRes",2,"removeRes",2) end)
_R("game/modules/activity/actRechargeGift/ActivityRechargeGiftBtnCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1019)
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_activity_recharge_gift_item")
a:addChild(a._panel)
a.Button_title=a._panel:getUIByName("Button_title")
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_title:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
function createTabEvent(a)
local b={}
b["Button_title"]=function()a:titbleHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_title"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return b
end
function titbleHandler(a)
if a.isSelect then return end
a:cellSelectedBySelf()
if a.cbFun then a.cbFun(a.day)end
end
function setData(a,b,c)
super.setData(a,b,c)
a.day=b["id"]
a.cbFun=b["fun"]
a.Button_title:setTitleText(string.format(lang("activity_6"),a.day))
end
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
a.Button_title:setBright(false)
end
function cancelSelected(a)a.isSelect=false a.Button_title:setBright(true)end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actRechargeGift/ActivityRechargeGiftItem",function(...) module(...,_SU"BaseUI",_PS)
ActivityRechargeGiftProxy=_RM"activity.actRechargeGift.ActivityRechargeGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityRechargeGiftItemCell=_RM"activity.actRechargeGift.ActivityRechargeGiftItemCell"
ActivityRechargeGiftBtnCell=_RM"activity.actRechargeGift.ActivityRechargeGiftBtnCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function dispose(a)
if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
a:removeBindable()
super.dispose(a)
end
function addBindable(a)
g.mainData.activityData:bindSetter("rechargeGiftDataChange",a.rechargeGiftDataChange,a)
end
function removeBindable(a)g.mainData.activityData:unbindSetter("rechargeGiftDataChange",a)end
function ctor(a,b)
a.actId=b
a.proxy=ActivityRechargeGiftProxy:ins()
a.proxy:checkDataAvialable(function()
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_RECHARGE_GIFT,function()a:init()end)
end)
end
function init(a)
a.dbData=a.proxy:getDbData()
a.netData=a.proxy:getNetData()
a.day=a.proxy:getActOpenDay()
a:initlayout()
a:addBindable()
a:resetItem()
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_activity_recharge_gift")
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_need_gold=a._panel:getUIByName("Label_recharge_conditon")
a.Label_des1=a._panel:getUIByName("Label_des1")
a.Label_des3=a._panel:getUIByName("Label_des3")
a.Label_time=a._panel:getUIByName("Label_time")
a.Label_reward_name=a._panel:getUIByName("Label_reward_name")
a.Label_50=a._panel:getUIByName("Label_50")
a.Label_recharge_conditon=a._panel:getUIByName("Label_recharge_conditon")
a.Label_51=a._panel:getUIByName("Label_51")
a.Label_52=a._panel:getUIByName("Label_52")
a.Label_recharge_num=a._panel:getUIByName("Label_recharge_num")
a.Label_condition=a._panel:getUIByName("Label_condition")
a.ListView_yeqian=a._panel:getUIByName("ListView_yeqian")
a.ListView_reward=a._panel:getUIByName("ListView_reward")
a.Image_yiguoqi=a._panel:getUIByName("Image_yiguoqi")
a.Button_recharge=a._panel:getUIByName("Button_recharge")
a.Button_reward=a._panel:getUIByName("Button_reward")
a.img_discount=a._panel:getUIByName("Image_discountBg")
a.lb_discount=a._panel:getUIByName("Label_discount")
g.util.addLabelStroke(a.Label_des1,ccc3(0x0c,0x16,0x35))
g.util.addLabelStroke(a.Label_des3,ccc3(0x0c,0x16,0x35))
g.util.addLabelStroke(a.Label_reward_name,ccc3(0x60,0x1b,0))
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_50,ccc3(0x5c,0x22,0x12))
g.util.addLabelStroke(a.Label_recharge_conditon,ccc3(0x5c,0x22,0x12))
g.util.addLabelStroke(a.Label_51,ccc3(0x5c,0x22,0x12))
g.util.addLabelStroke(a.Label_52,ccc3(0x49,0x06,0x06))
g.util.addLabelStroke(a.Label_recharge_num,ccc3(0x49,0x06,0x06))
g.util.addLabelStroke(a.Label_condition,ccc3(0x49,0x06,0x06))
a.Button_recharge:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a.Button_reward:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
local b=a.dbData.endTime-g.timeManager:getServerTime()
if b>0 then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
else
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(0)))
end
a:initList()
a:initBtnList()
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",2120,"initBtnList",6959,"initList",4739)
function rechargeGiftDataChange(a)a:resetItem()end
_B(_M,"resetItem",3548)
function updateLayer(a,b)
if not a.dbData then return end
local c=a.dbData:getRowById(b)
if not c then return end
local d=a.netData[tostring(b)]
a.recharge_gold=0
if d then
a.recharge_gold=d["recharge_gold"]
a.isMake=d["isMake"]
end
a.charge_require=c["charge_require"]
a.day=b
a.type=c["ware_buy_type"]
a.rewards=c["rewards"]
a.discount=c["discount"]
a.Label_reward_name:setText(string.format(lang("activity_actRechargeGift_1"),b))
a.Label_recharge_conditon:setText(string.format(lang("activity_actRechargeGift_2"),a.charge_require))
if a.recharge_gold>a.charge_require then
a.recharge_gold=a.charge_require
end
a.Label_recharge_num:setText(a.recharge_gold)
a.Label_condition:setText(string.format("/%s",a.charge_require))
a._listViewAdapter:resetData(a.rewards)
a:setBtnState()
a:setListViewPos(a.rewards)
if not a.discount then
a.discount=0
end
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
local e=a.discount>0
a.img_discount:setVisible(e)
a.lb_discount:setVisible(e)
end
_B(_M,"setListViewPos",5661,"setBtnState",8240,"rehcargeHandler",6641,"onChooseCall",2495,"getReward",7364,"createTabEvent",4202,"createTabSound",3370,"createInstance",239) end)
_A("game/modules/activity/actRechargeGift/ActivityRechargeGiftItemCell","game/modules/activity/actBinding/components/ActtivityRewardtemCell")
_R("game/modules/activity/actRechargeGift/ActivityRechargeGiftProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getDbData(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_GIFT)end
function getNetData(a)return g.mainData.activityData:getRechargeGiftData()end
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGE_GIFT_GET_REWARD,e,{b,c})
end
function onGetReward(a,b,c,d,e)
local f=a:getNetData()
f[tostring(d)]["isMake"]=true
if e then e()end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_23]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_23)
end
function getActOpenDay(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_GIFT)then
return 1
end
local b=a:getDbData()
local c=g.timeUtil:getToday0AmTimeStamp(b.startTime)
local d=g.timeManager:getServerTime()-c
local e=math.ceil(d/(24*3600))
return e
end
_B(_M,"essentialData",37) end)
_A("game/modules/activity/actRechargeGiftOpen/ActivityRechargeGiftBtnCell","game/modules/activity/actRechargeGift/ActivityRechargeGiftBtnCell")
_R("game/modules/activity/actRechargeGiftOpen/ActivityRechargeGiftItem",function(...) module(...,_SU"BaseUI",_PS)
ActivityRechargeGiftProxy=_RM"activity.actRechargeGiftOpen.ActivityRechargeGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityRechargeGiftItemCell=_RM"activity.actRechargeGiftOpen.ActivityRechargeGiftItemCell"
ActivityRechargeGiftBtnCell=_RM"activity.actRechargeGiftOpen.ActivityRechargeGiftBtnCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"dispose",2950)
function addNoter(a)
regNotification(g.noteConst.NOTE_RECHARGE_GIFT_OPEN_CHANGE,a.rechargeGiftDataChange,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_RECHARGE_GIFT_OPEN_CHANGE,a)end
function ctor(a,b)
a.actId=b
a.proxy=ActivityRechargeGiftProxy:ins()
a.proxy:checkDataAvialable(function()a:init()end)
end
function init(a)
a.second=g.timeUtil:getSecondByString(g.openServerTime)
a.open0AmTimeStamp=g.timeUtil:getToday0AmTimeStamp(a.second)
a.dbData=a.proxy:getDbData()
a.netData=a.proxy:getNetData()
a.day=a.proxy:getActOpenDay()
a:initlayout()
a:resetItem()
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_activity_recharge_gift")
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_need_gold=a._panel:getUIByName("Label_recharge_conditon")
a.Label_des1=a._panel:getUIByName("Label_des1")
a.Label_des3=a._panel:getUIByName("Label_des3")
a.Label_time=a._panel:getUIByName("Label_time")
a.Label_reward_name=a._panel:getUIByName("Label_reward_name")
a.Label_50=a._panel:getUIByName("Label_50")
a.Label_recharge_conditon=a._panel:getUIByName("Label_recharge_conditon")
a.Label_51=a._panel:getUIByName("Label_51")
a.Label_52=a._panel:getUIByName("Label_52")
a.Label_recharge_num=a._panel:getUIByName("Label_recharge_num")
a.Label_condition=a._panel:getUIByName("Label_condition")
a.ListView_yeqian=a._panel:getUIByName("ListView_yeqian")
a.ListView_reward=a._panel:getUIByName("ListView_reward")
a.Image_yiguoqi=a._panel:getUIByName("Image_yiguoqi")
a.Button_recharge=a._panel:getUIByName("Button_recharge")
a.Button_reward=a._panel:getUIByName("Button_reward")
a.img_discount=a._panel:getUIByName("Image_discountBg")
a.lb_discount=a._panel:getUIByName("Label_discount")
g.util.addLabelStroke(a.Label_des1,ccc3(0x0c,0x16,0x35))
g.util.addLabelStroke(a.Label_des3,ccc3(0x0c,0x16,0x35))
g.util.addLabelStroke(a.Label_reward_name,ccc3(0x60,0x1b,0))
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_50,ccc3(0x5c,0x22,0x12))
g.util.addLabelStroke(a.Label_recharge_conditon,ccc3(0x5c,0x22,0x12))
g.util.addLabelStroke(a.Label_51,ccc3(0x5c,0x22,0x12))
g.util.addLabelStroke(a.Label_52,ccc3(0x49,0x06,0x06))
g.util.addLabelStroke(a.Label_recharge_num,ccc3(0x49,0x06,0x06))
g.util.addLabelStroke(a.Label_condition,ccc3(0x49,0x06,0x06))
a.Button_recharge:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a.Button_reward:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
local b=a.dbData:getAllIds()
local c=a.open0AmTimeStamp+86400*#b-g.timeManager:getServerTime()
if c>0 then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(c)
else
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(0)))
end
a:initList()
a:initBtnList()
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",2120,"initBtnList",6959,"initList",4739)
function rechargeGiftDataChange(a)a:resetItem()end
_B(_M,"resetItem",3548)
function updateLayer(a,b)
if not a.dbData then return end
local c=a.dbData:getRowById(b)
if not c then return end
local d=a.netData[tostring(b)]
a.recharge_gold=0
if d then
a.recharge_gold=d["recharge_gold"]
a.isMake=d["isMake"]
end
a.charge_require=c["charge_require"]
a.day=b
a.type=c["type"]
a.rewards=c["rewards"]
a.discount=c["discount"]
a.Label_reward_name:setText(string.format(lang("activity_actRechargeGift_1"),b))
a.Label_recharge_conditon:setText(string.format(lang("activity_actRechargeGift_2"),a.charge_require))
if a.recharge_gold>a.charge_require then
a.recharge_gold=a.charge_require
end
a.Label_recharge_num:setText(a.recharge_gold)
a.Label_condition:setText(string.format("/%s",a.charge_require))
a._listViewAdapter:resetData(a.rewards)
a:setBtnState()
a:setListViewPos(a.rewards)
if not a.discount then
a.discount=0
end
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
local e=a.discount>0
a.img_discount:setVisible(e)
a.lb_discount:setVisible(e)
end
_B(_M,"setListViewPos",5661,"setBtnState",8240,"rehcargeHandler",6641,"onChooseCall",2495,"getReward",7364,"createTabEvent",4202,"createTabSound",3370,"createInstance",239) end)
_A("game/modules/activity/actRechargeGiftOpen/ActivityRechargeGiftItemCell","game/modules/activity/actBinding/components/ActtivityRewardtemCell")
_R("game/modules/activity/actRechargeGiftOpen/ActivityRechargeGiftProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)a.rechargeGiftOpenData={}super.ctor(a)end
_B(_M,"setCurRechargeGoldNum",574,"regBind",4929)
function onRechargeAccum(a,b)
local c=a:getActOpenDay()
if c==0 then return end
local d=b.data["num"]*10
a:addRechargeGiftNum(d,c)
end
function _rechargeChange(a)
local b=a:getActOpenDay()
if b==0 then return end
local c=(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)
a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)
a:addRechargeGiftNum(c,b)
end
function addRechargeGiftNum(a,b,c)
local d=a:getDbData()
local e=a:getNetData()or{}
e[tostring(c)]=e[tostring(c)]or{}
e[tostring(c)]["recharge_gold"]=e[tostring(c)]["recharge_gold"]or 0
e[tostring(c)]["recharge_gold"]=e[tostring(c)]["recharge_gold"]+b
if e[tostring(c)]["isMake"]==nil then
if e[tostring(c)]["recharge_gold"]>=d:getRowById(c)["charge_require"]then
e[tostring(c)]["isMake"]=false
end
end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_30]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_30)
sendNotification(g.noteConst.NOTE_RECHARGE_GIFT_OPEN_CHANGE)
end
function _moduleRequestMethodName(a)
return g.netConst.CS_ACTIVITY_RECHARGE_GIFT_OPEN_GETINFO
end
_B(_M,"_isModuleRequestRepeat",6)
function parseData(a,b)
if b then
a.rechargeGiftOpenData=b
end
a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)
a:regBind()
end
function getDbData(a)return g.databaseManager.actRechargeGiftOpen end
function getNetData(a)return a.rechargeGiftOpenData end
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGE_GIFT_OPEN_GET_REWARD,e,{b,c})
end
function onGetReward(a,b,c,d,e)
local f=a:getNetData()
f[tostring(d)]["isMake"]=true
if e then e()end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_30]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_30)
end
function getActOpenDay(a)
local b=g.timeManager:getServerTime()-a.open0AmTimeStamp
local c=math.ceil(b/(24*3600))
if c<=0 then
c=1
end
return c
end
function checkActTimeOver(a)
local b=g.timeUtil:getSecondByString(g.openServerTime)
a.open0AmTimeStamp=g.timeUtil:getToday0AmTimeStamp(b)
local c=a:getDbData():getAllIds()
local d=a.open0AmTimeStamp+86400*#c-g.timeManager:getServerTime()
return d<=0
end
function checkRechargeGiftRpShow(a)
local b=a:getDbData()
if not b then return false end
if a:checkActTimeOver()then return false end
local c=a:getActOpenDay()
if c==0 then return false end
local d=a:getNetData()or{}
local e=d[tostring(c)]or{}
local f=b:getRowById(c)
if e and e["isMake"]==false then
return e["recharge_gold"]>=f["charge_require"]
end
return false
end
_B(_M,"essentialData",37) end)
_R("game/modules/activity/actRecruitment/ActRecruitmentCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActLimitItemCell=_RM"activity.actLimit.ActLimitItemCell"
ActRecruitmentProxy=_RM"activity.actRecruitment.ActRecruitmentProxy"
function ctor(a)a.proxy=ActRecruitmentProxy:ins()a:initlayout()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_recruitmentCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.lb_title=a.panel:getUIByName("Label_des1")
a.lb_now=a.panel:getUIByName("Label_progress")
a.panel_num=a.panel:getUIByName("Panel_num")
a.btn_have=a.panel:getUIByName("Button_get")
a.btn_goto=a.panel:getUIByName("Button_goto")
local b=a.panel_num:getPositionX()
a.panel_num:setPositionX(b+33)
local c=a.panel:getUIByName("Label_des2")
b=c:getPositionX()
c:setPositionX(b+40)
a.numImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.numImg:setPosition(ccp(1,0))
a.numImg:setAnchorPoint(CCPoint(0.5,0.5));
a.numImg:setScale(0.8)
a.panel_num:addChild(a.numImg)
a:initIcon()
a.items={}
end
function initIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(790,60))
a:addChild(a.icon)
a.icon:setVisible(false)
end
_B(_M,"createTabEvent",4198,"createTabSound",3359)
function onGoto(a)
if a.proxy:checkActTimeOver()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.linkTargetManager:linkById(a.linkId,a.linkData,function()
g.moduleManager.close(g.panelNameConst.activityPanel)end)
end
_B(_M,"setData",7980,"closeItems",4346)
function onClick(a)
if a.proxy:checkActTimeOver()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.curNum==a.condition then
local b=function()
a:setBtnState()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
g.rewardManager:addRewardsByFixTb(a.reward,false)
if a.cbFn then a.cbFn()end
end
a.proxy:getReward(a.id,b)
else
g.linkTargetManager:linkById(a.linkId,a.linkData,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
end
function setBtnState(a)
if a.proxy:checkRewardIsGetByConditionId(a.id)then
a.icon:setVisible(true)
a.btn_have:setVisible(false)
else
a.icon:setVisible(false)
a.btn_have:setVisible(true)
end
if a.curNum==a.condition then
a.btn_goto:setVisible(false)
else
a.btn_have:setVisible(false)
a.btn_goto:setVisible(true)
end
end
_B(_M,"dispose",1671) end)
_R("game/modules/activity/actRecruitment/ActRecruitmentItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActRecruitmentCell=_RM"activity.actRecruitment.ActRecruitmentCell"
ActRecruitmentProxy=_RM"activity.actRecruitment.ActRecruitmentProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
a.actId=b
a.proxy=ActRecruitmentProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function addNoter(a)regNotification(g.netConst.SC_RECRUITMENT_ADDNUM,a.resetLimitNum,a)end
function removeNoter(a)removeNotification(g.netConst.SC_RECRUITMENT_ADDNUM,a)end
_B(_M,"resetLimitNum",595)
function dataReady(a)
a:initlayout()
a:initList()
a:addNoter()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_recruitment")
a:addChild(a.panel)
a.label_des1=a.panel:getUIByName("Label_des1")
a.label_des2=a.panel:getUIByName("Label_des2")
a.label_des3=a.panel:getUIByName("Label_des3")
a.lb_time=a.panel:getUIByName("Label_time")
a.listView_show=a.panel:getUIByName("ListView_reward")
g.util.addLabelStroke(a.lb_time,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_des1,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_des2,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_des3,ccc3(0x5c,0x33,0x20))
local b=a.label_des1:getPositionX()
local c=a.label_des1:getSize()
local d=a.panel:getUIByName("Image_des")
local e=a.label_des1:getSize()
d:setPositionX(b+c.width/2+e.width/2+40)
b=d:getPositionX()
c=a.label_des2:getSize()
a.label_des2:setPositionX(b+c.width/2+e.width/2+45)
b=a.label_des3:getPositionX()
c=a.label_des3:getSize()
d=a.panel:getUIByName("Image_des2")
e=d:getSize()
d:setPositionX(b+c.width/2+e.width/2+5)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
end
function getLessTime(a)
local b=a.proxy:getOverTime()
if b<=0 then
b=1
end
return b
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",1302)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_show,ActRecruitmentCell,166,5,1,730,0)
a:setList()
end
_B(_M,"setList",1804,"resetItem",604)
function getListData(a)
local b={}
local c=a.proxy.dbData
local d=c["title"]
local e=c["condition"]
local f=function()a:setList()end
local h=g.mainData.userdata:checkActRewardIsChange()
for i,j in ipairs(e)do
local k={}
k["id"]=i
k["type"]=a.type
k["title"]=d[i]
k["condition"]=j
k["reward"]=c["reward"..i..h]
k["link_target_id"]=c["link_target_id"]
k["link_target_data"]=c["link_target_data"]
k.isGet=a.proxy:checkRewardIsGetByConditionId(i)
k.cbFn=f
b[i]=k
end
a:sortByGet(b)
return b
end
_B(_M,"sortByGet",6286,"createInstance",239)
function dispose(a)
a.proxy=nil
a:removeNoter()
if a._timeLblAdapter then a._timeLblAdapter:dispose()end
super.dispose(a)
end end)
_R("game/modules/activity/actRecruitment/ActRecruitmentProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.reward={}
a.num=1
a.dbData=g.databaseManager.actRecruitmentReader:getRowById(1)
local b=function(b)a:onAddNum(b)end
g.network:ins():regPushCallback(g.netConst.SC_RECRUITMENT_ADDNUM,b)
end
function onAddNum(a,b)
local c=a.info
if not c then return end
c.num=c.num+b
a.num=c.num
a:resetRpState()
sendNotification(g.netConst.SC_RECRUITMENT_ADDNUM)
end
function checkActTimeOver(a)
if type(a.dbData)~="table"or not tonumber(a.dbData["active_end_time"])then return true end
a.second=g.timeUtil:getSecondByString(g.openServerTime)
local b=tonumber(a.dbData["active_end_time"])
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(a.second)
local e=c-d
return math.ceil(e/(24*60*60))>b
end
function getOverTime(a)
a.second=g.timeUtil:getSecondByString(g.openServerTime)
local b=a.dbData["active_end_time"]
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(a.second)
local e=d+(b*(24*60*60))-c
return e
end
function _moduleRequestMethodName(a)return g.netConst.CS_RECRUITMENT_GETINFO end
_B(_M,"_isModuleRequestRepeat",6)
function parseData(a,b)
if not b then return end
a.info=b
a.reward=b["reward"]
a.num=b["num"]
end
function getReward(a,b,c)
local d=function(d,e)a:getRewardHandler(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_RECRUITMENT_RECEIVEACTIVEREWARD,d,{b})
end
function getRewardHandler(a,b,c,d,e)
if b=="ok"then
table.insert(a.reward,d)
a:resetRpState()
if e then e()end
end
end
function resetRpState(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_3]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_3)
end
_B(_M,"getCurNum",93)
function checkRewardIsGetByConditionId(a,b)
local c=a.reward
for d,e in pairs(c)do
if e==b then
return true
end
end
return false
end
function checkShowRedPoint(a)
if a:checkActTimeOver()then return false end
local b=a.dbData
for c,d in ipairs(b["condition"])do
if a.num>=d and not a:checkIsGetByConditionId(c)then
return true
end
end
return false
end
function checkIsGetByConditionId(a,b)
if not a.reward then return false end
for c,d in pairs(a.reward)do
if d==b then
return true
end
end
return false
end end)
_R("game/modules/activity/actSevenStar/ActSevenStarItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ActSevenProxy=_RM"activity.actSevenStar.ActSevenStarProxy"
function ctor(a,b)super.ctor(a,b)a:addNoter()a:loadRes()a._proxy=ActSevenProxy:ins()if g.mainData.actSevenStarData.dbItem==nil then g.mainData.actSevenStarData=require"game.gamedata.ActSevenStarData":new()end a._proxy:checkDataAvialable(function()a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SEVENSTAR)a.beishu=g.mainData.actSevenStarData:getBeishu()a:initlayout()end)end
function loadRes(a)g.assetManager:loadRes"common/qixingpanTX_huoxingbao"g.assetManager:loadRes"common/qixingpanTX_luxian_1"g.assetManager:loadRes"common/qixingpanTX_luxian_2"g.assetManager:loadRes"common/qixingpanTX_luxian_3"g.assetManager:loadRes"common/qixingpanTX_luxian_4"g.assetManager:loadRes"common/qixingpanTX_luxian_5"g.assetManager:loadRes"common/qixingpanTX_luxian_6"end
function removeRes(a)g.assetManager:removeRes"common/qixingpanTX_huoxingbao"g.assetManager:removeRes"common/qixingpanTX_luxian_1"g.assetManager:removeRes"common/qixingpanTX_luxian_2"g.assetManager:removeRes"common/qixingpanTX_luxian_3"g.assetManager:removeRes"common/qixingpanTX_luxian_4"g.assetManager:removeRes"common/qixingpanTX_luxian_5"g.assetManager:removeRes"common/qixingpanTX_luxian_6"end
function addNoter(a)regNotification(g.noteConst.NOTE_SEVEN_STAR_GETINFO,a.playGuiWei,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_SEVEN_STAR_GETINFO,a)end
function initlayout(a)a.panel=g.baseJsonUI:new"UI_activity_sevenstar"a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.tfd_time=a.panel:getUIByName"Label_deadline"a.tb_btn={}a.tb_double={}for b=1,7 do a.tb_btn[b]=a.panel:getUIByName("Button_"..b)a.panel:getUIByName("Button_"..b):setZOrder(50)a.tb_double[b]=a.panel:getUIByName("Image_treble_"..b)a.panel:getUIByName("Image_treble_"..b):setZOrder(100)a.tb_double[b]:setVisible(false)end a.tb_icon={}local c=a.db.endTime-g.timeManager:getServerTime()a._timeLblAdapter1=LessTimeLabelAdapter:new()a._timeLblAdapter1:regInfo(a.tfd_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)a._timeLblAdapter1:setLessTime(c)if g.mainData.actSevenStarData.isReceived==true then a:playAllShow()end end
function _lessTimerChangeFunc1(a,b)return string.format(lang"activity_3",g.timeUtil:getDayTimeStringBySecond(b))end
_B(_M,"_lessTimerComplete1",524)
function createTabEvent(a)local b={}b.Button_1=function(...)a:open(1)end b.Button_2=function(...)a:open(2)end b.Button_3=function(...)a:open(3)end b.Button_4=function(...)a:open(4)end b.Button_5=function(...)a:open(5)end b.Button_6=function(...)a:open(6)end b.Button_7=function(...)a:open(7)end b.Button_shuoming=function()g.moduleManager.open(g.panelNameConst.introductionPanel,14)end return b end
function createTabSound(a)local b={}b.Button_1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_3=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_4=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_5=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_6=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_7=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function open(a,b)local c=function()a.choose=b a:playLine(b)end a._proxy:sendReceive(b,c)end
function playLine(a,b)a:playBao(b)end
function playBao(a,b)local c=g.mainData.actSevenStarData:getRewardData()local d=1 local e=c[a.choose].double if e==true then a.tb_double[b]:setVisible(true)d=a.beishu end local f={}for h,i in pairs(c[a.choose].reward)do f[h]=i end f[3]=f[3]*d g.rewardManager:addRewardsByFixTb({f},false)local j=g.priceIconFactory:createIconByTable(c[a.choose].reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)j:setPosition(ccp(-50,-30))a.tb_btn[b]:addChild(j)a.tb_icon[b]=j g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{f})a:playAllShow(b)end
function playAllShow(a,b)local c=g.mainData.actSevenStarData:getRewardData()for d,e in pairs(c)do if b~=d then local f=e.double local h=1 if f==true then a.tb_double[d]:setVisible(true)h=a.beishu end local i=g.priceIconFactory:createIconByTable(e.reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)i:setPosition(ccp(-50,-30))a.tb_btn[d]:addChild(i)a.tb_icon[d]=i end end end
function playGuiWei(a)a.choose=nil if a.tb_icon==nil or next(a.tb_icon)==nil then return end for b,c in pairs(a.tb_icon)do c:removeFromParentAndCleanup(true)c=nil end for d,e in pairs(a.tb_double)do e:setVisible(false)end if g.mainData.actSevenStarData.isReceived==true then a:playAllShow()end end
function dispose(a)a._timeLblAdapter1:dispose()a:removeNoter()a:removeRes()super.dispose(a)end end)
_R("game/modules/activity/actSevenStar/ActSevenStarProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actSevenStarData}end
function sendReceive(a,b,c)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SEVENSTAR)==false then
g.alertSuspend:showAlert(lang("arenaCs_3"))
return
end
if g.mainData.actSevenStarData.isReceived==true then
return
end
local d=function(b,d)a:responseReceive(b,d,c,data)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_SEVENSTAR_REC,d,{b})
end
function responseReceive(a,b,c,d,e)
if b=="ok"then
g.mainData.actSevenStarData.isReceived=true
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_44]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_44)
if d then
d()
end
end
end end)
_R("game/modules/activity/actShare/ActivityShareCell",function(...) module(...,_SU"BaseListViewCell",_PS)
AchievementDto=_RS"achievement.AchievementDto"
ActivityShareProxy=_RM"activity.actShare.ActivityShareProxy"
function ctor(a)
super.ctor(a)
a.items={}
a.proxy=ActivityShareProxy:ins()
a.firstReward=a.proxy:getFirstShareReward()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_shareCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_condition=a.panel:getUIByName("Label_condition")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.Button_share=a.panel:getUIByName("Button_share")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5));
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(817,45))
a:addChild(a.getIcon)
a.getIcon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function(...)a:getReward()end
b["Button_share"]=function(...)a:share()end
return b
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_share"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function getReward(a)
if a.shareType==g.shareConst.SHARE_TYPE_GIFT then
local b=function()
local b={}
if g.mainData.actShareData.isFirst==1 then
g.mainData.actShareData.isFirst=0
for c,d in ipairs(a.firstReward)do
table.insert(b,d)
end
for e,f in ipairs(a.reward)do
table.insert(b,f)
end
else
b=a.reward
end
g.rewardManager:addRewardsByFixTb(b,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
if a.cbFn then a.cbFn()end
end
a.proxy:receive(a.shareType,a.shareId,b)
elseif a.shareType==g.shareConst.SHARE_TYPE_DAILY then
local c=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.cbFn then a.cbFn()end
end
a.proxy:receive(a.shareType,a.shareId,c)
end
end
function share(a)g.moduleManager.open(g.panelNameConst.activitySharePopup,a.data)end
function setData(a,b,c)
super.setData(a,b,c)
a.shareId=b["id"]
a.recharge=b["des"]
a.reward=b["reward"]
a.label_condition:setText(b["des"])
a.achivement_id=b["achivement_id"]
a.state=b["state"]
a.shareType=b["shareType"]
a.cbFn=b["fn"]
a.data=b
a:closeItems()
for d=1,#a.reward do
local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(e)
local f=30+(110*(d-1))
e:setPosition(ccp(f,8))
a.items[d]=e
end
a:setBtnState()
if not a.achivement_id then return end
local h=AchievementDto:new(a.achivement_id)
a:removeIcon()
end
function setBtnState(a)
a.getIcon:setVisible(false)
a.Button_recieve:setVisible(true)
if a.state==0 then
a.Button_recieve:setVisible(false)
a.Button_share:setTouchEnabled(false)
a.Button_share:setVisible(true)
g.util:shader(a.Button_share,1)
elseif a.state==1 then
a.Button_share:setTouchEnabled(true)
a.Button_recieve:setVisible(false)
a.Button_share:setVisible(true)
g.util:shader(a.Button_share,0)
elseif a.state==2 then
a.Button_share:setVisible(false)
a.Button_recieve:setVisible(false)
a.getIcon:setVisible(true)
elseif a.state==3 then
a.Button_share:setVisible(true)
a.Button_recieve:setVisible(true)
end
end
function removeIcon(a)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
end
end
_B(_M,"closeItems",4346)
function dispose(a)
a:removeIcon()
a:closeItems()
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/activity/actShare/ActivityShareItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityShareProxy=_RM"activity.actShare.ActivityShareProxy"
ActivityShareCell=_RM"activity.actShare.ActivityShareCell"
TabButtonList=_RU"TabButtonList"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityShareProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initlayout()
a:initRedPoint()
a:initList()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_share")
a:addChild(a.panel)
a.listView_show=a.panel:getUIByName("ListView_fbShare")
a.shareGiftBtn=a.panel:getUIByName("Button_paiming_0")
a.dailyShareBtn=a.panel:getUIByName("Button_yulan_0")
a.image_title=a.panel:getUIByName("Image_word")
local b,c=a.image_title:getPosition()
a.image_title:setPosition(ccp(b,c+25))
a.nowShareType=g.shareConst.SHARE_TYPE_GIFT
local d=a.proxy:getIsOpenDailyShare()
if d then
a:initTabBtn()
end
a.shareGiftBtn:setVisible(d)
a.dailyShareBtn:setVisible(d)
end
function tabClickHandler(a,b)
if b==1 then
a.nowShareType=g.shareConst.SHARE_TYPE_GIFT
elseif b==2 then
a.nowShareType=g.shareConst.SHARE_TYPE_DAILY
end
a:refreshList()
end
function initRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.giftRedPoint=ImageView:create()
a.giftRedPoint:setAnchorPoint(CCPoint(0.5,0.5))
a.giftRedPoint:loadTexture(b)
a.giftRedPoint:setPosition(ccp(55,55))
a.shareGiftBtn:addChild(a.giftRedPoint)
a.dailyRedPoint=ImageView:create()
a.dailyRedPoint:setAnchorPoint(CCPoint(0.5,0.5))
a.dailyRedPoint:loadTexture(b)
a.dailyRedPoint:setPosition(ccp(55,55))
a.dailyShareBtn:addChild(a.dailyRedPoint)
end
function initList(a)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView_show,ActivityShareCell,140,5,1,140,0)
a:refreshList()
end
function initTabBtn(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
local c={}
local d=nil
for e,f in ipairs(a.proxy.tablist)do
local h=a.panel:getUIByName(f)
if e==1 then d=h end
b[h]=function()a:tabClickHandler(e)end
h:setTitleOffsetPosition(ccp(2,5))
c[h]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
end
a.tabButtons:setButtons(b)
a.tabButtons:setTouchBeginSoundMap(c)
a.tabButtons:setDefaultSelect(d)
end
function refreshList(a)
local b=a:getList()
a.listViewAdapter:resetData(b)
a.listViewAdapter:selectedIndex(1)
a:_startMotion()
a:refreshRedTag()
end
_B(_M,"_startMotion",4425)
function refreshRedTag(a)
a.giftRedPoint:setVisible(a.proxy:getIsGiftShareRed())
a.dailyRedPoint:setVisible(a.proxy:getIsDailyShareRed())
end
function getList(a)
local b={}
b=a.proxy:getShareListDataByType(a.nowShareType)
for c,d in ipairs(b)do
d.fn=function()a:refreshList()end
d.state=a.proxy:getShareStateById(a.nowShareType,d["id"])
if d.state==1 then
d.sorttype=2
elseif d.state==2 then
d.sorttype=4
elseif d.state==3 then
d.sorttype=1
else
d.sorttype=3
end
if a.nowShareType==g.shareConst.SHARE_TYPE_DAILY then
d.des=lang("translate_783")
end
d.shareType=a.nowShareType
end
a:sortByGet(b)
return b
end
function sortByGet(a,b)
table.sort(b,function(a,b)
if a.sorttype~=b.sorttype then
return a.sorttype<b.sorttype
end
return a.id<b.id
end)
end
_B(_M,"createInstance",239)
function dispose(a)
a.listViewAdapter=nil
a.nowShareType=nil
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/activity/actShare/ActivitySharePopup",function(...) module(...,_SU"BasePanel",_PS)
ActivityShareProxy=_RM"activity.actShare.ActivityShareProxy"
function ctor(a,b,c)
super.ctor(a)
a.data=c
a:setOutSideClose(true)
a.proxy=ActivityShareProxy:ins()
a.firstReward=a.proxy:getFirstShareReward()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_shareConfirm")
a:addWidget(a.panel)
a.lb_itemNum=a.panel:getUIByName("Label_itemNum")
a.btn_weixin=a.panel:getUIByName("Button_weixin")
a.label_des1=a.panel:getUIByName("Label_weixin")
a.label_des1:setText(lang("translate_784"))
a.image_gold=a.panel:getUIByName("Image_item")
a.image_item=a.panel:getUIByName("Image_2")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if a.data["reward"][1][1]==g.priceTypeConst.GOLD then
a.image_gold:setVisible(true)
a.image_item:setVisible(false)
elseif a.data["reward"][1][1]==g.priceTypeConst.ITEM then
a.image_gold:setVisible(false)
a.image_item:setVisible(true)
local b=a.data["reward"][1]
local c=g.itemFactory:getRecord(b[2])
a.image_item:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c["small_pic"]))
a.image_item:setScale(0.4)
end
a.lb_itemNum:setText(string.format("x%s",a.data["reward"][1][3]))
end
function createTabEvent(a)
local b={}
b["Button_weixin"]=function()
local b=function(b,c)a:shareOk(b,c)end
a.proxy:share(a.data["shareType"],b)
end
return b
end
function createTabSound(a)
local b={}
b["Button_weixin"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function shareOk(a,b,c)
if b["errornu"]~="0"then
return
end
if a.data["shareType"]==g.shareConst.SHARE_TYPE_DAILY then
g.mainData.actShareInviteData:setShareConfigState()
elseif a.data["shareType"]==g.shareConst.SHARE_TYPE_GIFT then
local d=g.mainData.configData:getConfig("shareTimeList")
d["gift"][tostring(a.data["id"])]=g.timeManager:getServerTime()
g.mainData.configData:setConfig("shareTimeList",d)
g.mainData.actShareData.shareDatas[tostring(a.data["id"])]=3
end
if a.data["fn"]then
a.data["fn"]()
end
a:close()
end
function getName(a)return g.panelNameConst.activitySharePopup end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actShare/ActivityShareProxy",function(...) module(...,_SC"BaseProxy",_PS)
tablist={"Button_paiming_0","Button_yulan_0"}
_B(_M,"ctor",223)
_ins=nil
_B(_M,"ins",951)
function getShareListDataByType(a,b)
local c={}
if b==g.shareConst.SHARE_TYPE_GIFT then
local d=g.databaseManager.activityShareReader:getAllIds()
for e,f in ipairs(d)do
local h=g.databaseManager.activityShareReader:getRowById(f)
table.insert(c,h)
end
elseif b==g.shareConst.SHARE_TYPE_DAILY then
local i=g.databaseManager.actShareInviteReader:getAllIds()
for j,k in ipairs(i)do
local l=g.databaseManager.actShareInviteReader:getRowById(k)
if l.type==2 then
table.insert(c,l)
end
end
end
return c
end
function getShareStateById(a,b,c)
if b==g.shareConst.SHARE_TYPE_GIFT then
return g.mainData.actShareData:getShareStateByShareId(c)
elseif b==g.shareConst.SHARE_TYPE_DAILY then
return g.mainData.actShareInviteData:getShareStateByShareId(c)
end
return 0
end
function share(a,b,c)g.shareManager:share(b,c)end
function receive(a,b,c,d)
local e=function(e,f)a:onReceive(e,f,b,c,d)end
if b==g.shareConst.SHARE_TYPE_GIFT then
g.network:sendMsg(g.netConst.CS_ACTIVITY_SHARE_RECEIVE,e,{c})
elseif b==g.shareConst.SHARE_TYPE_DAILY then
g.network:sendMsg(g.netConst.CS_ACTIVITY_SHAREINVITE_SHARE_RECEIVE,e,{c})
end
end
function onReceive(a,b,c,d,e,f)
if d==g.shareConst.SHARE_TYPE_GIFT then
g.mainData.actShareData.shareDatas[tostring(e)]=2
elseif d==g.shareConst.SHARE_TYPE_DAILY then
g.mainData.actShareInviteData:setShareStateByShareId(e)
end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_7]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_7)
if f then f()end
end
function getIsOpenDailyShare(a)return g.mainData.actShareData.isOpenDailyShare end
function getIsDailyShareRed(a)return g.mainData.actShareInviteData:getDailyShareRpState()end
function getIsGiftShareRed(a)return g.mainData.actShareData:getGiftRpState()end
function getFirstShareReward(a)
local b=g.databaseManager.activityShareReader:getRowById(1)
return b["extra_reward"]
end end)
_R("game/modules/activity/actSignIn/ActivitySignInCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivitySignInProxy=_RM"activity.actSignIn.ActivitySignInProxy"
SignInItem=_RM"activity.actSignIn.SignInItem"
TYPE_1="type_1"
TYPE_2="type_2"
TYPE_3="type_3"
TYPE_4="type_4"
function ctor(a)
super.ctor(a)
a.items={}
a.proxy=ActivitySignInProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signinCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_get=a.panel:getUIByName("Button_get")
a.Image_double=a.panel:getUIByName("Image_double")
a.image_bgDay=a.panel:getUIByName("Image_bgDay")
a.dayImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.dayImg:setPosition(ccp(1,0))
a.dayImg:setAnchorPoint(CCPoint(0.5,0.5));
a.dayImg:setScale(0.8)
a.image_bgDay:addChild(a.dayImg)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(792,66))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:onGet()end
return b
end
_B(_M,"createTabSound",1945)
function onGet(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()a:setBtnState()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
local c=a.proxy:checkLastSignTimeIsToday()
local d=a.proxy:getLastSignVipMulti()==0
if a.proxy:checkLastSignTimeIsToday()and a.proxy:getLastSignVipMulti()==0 then
if g.mainData.userdata.vip>=a.vip_lv then
a.proxy:gainVipSignReward(b,a.reward)
else
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=string.format(lang("activity_actSignIn_1"),g.mainData.userdata.vip),tip2=string.format(lang("activity_12"),a.vip_lv)})
end
else
a.proxy:signToday(b,a.reward)
end
end
function setData(a,b)
super.setData(a,b)
a.sign=b["sign"]
a.vip_lv=b["vip_lv"]
if a.vip_lv then
else
end
a.vip_factor=b["vip_factor"]
a.reward=b["reward"]
a.dayImg:setText(b["sign"])
a:closeItems()
for c=1,#a.reward do
local d=SignInItem:new()
d:setData(a.reward[c],a.vip_lv)
a:addChild(d)
local e=150+(120*(c-1))
d:setPosition(ccp(e,18))
a.items[c]=d
end
a:setBtnState()
end
function setBtnState(a)
local b=a:getType()
a.icon:setVisible(false)
a.button_get:setVisible(true)
a.Image_double:setVisible(false)
if TYPE_1==b then
g.util:shader(a.button_get,0)
a.button_get:setTouchEnabled(true)
elseif TYPE_2==b then
a.Image_double:setVisible(true)
g.util:shader(a.button_get,0)
a.button_get:setTouchEnabled(true)
elseif TYPE_3==b then
a.icon:setVisible(true)
a.button_get:setVisible(false)
elseif TYPE_4==b then
g.util:shader(a.button_get,1)
a.button_get:setTouchEnabled(false)
end
end
function getType(a)
if a.proxy:checkLastSignTimeIsToday()then
if a.sign==a.proxy:getSignNum()then
if a.vip_lv and a.proxy:getLastSignVipMulti()==0 and a.vip_lv<=g.mainData.userdata.vip then
return TYPE_2
else
return TYPE_3
end
end
else
if a.sign==a.proxy:getSignNum()+1 then
return TYPE_1
end
end
if a.sign<=a.proxy:getSignNum()then
return TYPE_3
end
return TYPE_4
end
_B(_M,"closeItems",4346,"dispose",978) end)
_R("game/modules/activity/actSignIn/ActivitySignInItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
TYPE_NOTMAL=1
TYPE_RECHARGE=2
TabButtonList=_RU"TabButtonList"
ActivitySignInCell=_RM"activity.actSignIn.ActivitySignInCell"
ActivitySignInProxy=_RM"activity.actSignIn.ActivitySignInProxy"
function ctor(a,b)
super.ctor(a,b)
a.rechargeItem=nil
a.proxy=ActivitySignInProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initlayout()
a:initList()
a:addNoter()
a:tabsHandler(TYPE_NOTMAL)
end
function resetItem(a)a:tabsHandler(TYPE_NOTMAL)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signin")
a:addChild(a.panel)
a.listView_reward=a.panel:getUIByName("ListView_reward")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_deco=a.panel:getUIByName("Image_deco")
end
_B(_M,"addNoter",2,"removeNoter",2,"refreshSignTips",2)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_reward,ActivitySignInCell,140,5,1,625,0)
end
function tabsHandler(a,b)
local c=a:getSignInListData()
local d=1
if a.proxy:checkLastSignTimeIsToday()then
d=a.proxy:getSignNum()
else
d=a.proxy:getSignNum()+1
end
a.image_deco:setVisible(true)
a._listViewAdapter:resetData(c)
a._listViewAdapter:selectedIndex(d)
end
function getSignInListData(a)return a.proxy:getSignInData()end
function dispose(a)
a.panel=nil
a:removeNoter()
a._listViewAdapter:dispose()
super.dispose(a)
end end)
_R("game/modules/activity/actSignIn/ActivitySignInProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)a.maxNum=#a:getSigninListIds()local b=g.databaseManager.activitySignInRechargeReader:getRowById(1)a.rechargeSignLV=b.recharge_class super.ctor(a)end
function essentialData(a)return{g.mainData.signInData}end
function getSigninListIds(a)local b=g.databaseManager.activitySignInReader:getAllIds()return b end
function getRechargeSignIds(a)local b=g.databaseManager.activitySignInRechargeReader:getAllIds()return b end
function getSignNum(a)local b=g.mainData.signInData.sign_num%a.maxNum if a:checkLastSignTimeIsToday()and b==0 then return a.maxNum end return b end
function getLastSignTime(a)return g.mainData.signInData.last_sign_time end
function getLastSignVipMulti(a)return g.mainData.signInData.last_sign_vip_multi end
function getLastRechargeSignTime(a)return g.mainData.signInData.last_recharge_sign_time end
function checkLastSignTimeIsToday(a)return g.timeUtil:checkTimeIsToday(a:getLastSignTime())end
function getRechargeSignTimeIsToday(a)return g.timeUtil:checkTimeIsToday(a:getLastRechargeSignTime())end
function getTodayGoldAll(a)return g.mainData.signInData.today_gold_all end
function getSignInData(a)local b=g.mainData.signInData.level_sign local c={}local d=g.mainData.userdata:checkActRewardIsChange()for e,f in ipairs(a:getSigninListIds())do local h=g.databaseManager.activitySignInReader:getRowById(f)local i=a:getGradeByLevelAndArray(h.lv_range,b)local j=string.format("sign_in_reward_%s",i..d)local k=h[j]local l={sign=h.sign,vip_lv=h.vip_lv,vip_factor=h.vip_factor,reward=k}table.insert(c,l)end return c end
function getRechargeSignInData(a)local b=g.mainData.signInData.recharge_sign_num local c=g.mainData.signInData.level_recharge local d=b%#a:getRechargeSignIds()local e=g.databaseManager.activitySignInRechargeReader:getRowById(d+1)local f=a:getGradeByLevelAndArray(e.lv_range,c)local h={}if a.rechargeSignLV[f]then for i,j in ipairs(a.rechargeSignLV[f])do local k=string.format("sign_in_reward_%s",j)local l=e[k]h[i]=l end end local m={charge_require=e.charge_require,reward=h}return m end
_B(_M,"getGradeByLevelAndArray",3964)
function signToday(a,b,c)local d=function(d,e)a:onSignToday(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_SIGN_SIGNTODAY,d,nil,true)end
function gainVipSignReward(a,b,c)local d=function(d,e)a:onGainVipSignReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_SIGN_GAIN_VIP_SIGN_REWARD,d,nil,true)end
function gainRechargeSignReward(a,b,c)local d=function(d,e)a:onGainRechargeSignReward(d,e,c,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_SIGN_GAIN_RECHARGE_SIGN_REWARD,d,{b},true)end
function getRechargeSignStateByNum(a,b)return g.mainData.signInData.va_recharge_sign[tostring(b)]end
if not _patchedDeepAudit3V1_scripts_game_modules_activity_actSignIn_ActivitySignInProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_activity_actSignIn_ActivitySignInProxy_lua=true function onSignToday(a,b,c,d,e)if type(b)~="table"or b.ret~="ok"then return end local f=0 if b.vip_multi==false then f=0 g.rewardManager:addRewardsByFixTb(e,false)else f=1 local h={}for i,j in pairs(e or{})do if type(j)=="table"then h[i]={j[1],j[2],(tonumber(j[3])or 0)*2}end end g.rewardManager:addRewardsByFixTb(h,false)end g.mainData.signInData.last_sign_vip_multi=f g.mainData.signInData.last_sign_time=g.timeManager:getServerTime()g.mainData.signInData.sign_num=g.mainData.signInData.sign_num+1 g.actRedPointManager.rpNode_signIn1:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_11)sendNotification(g.netConst.CS_ACTIVITY_SIGN_SIGNTODAY)if d then d()end end function onGainVipSignReward(a,b,c,d,e)if b=="err"or b=="fail"or b==false or(type(b)=="table"and b.ret~=nil and b.ret~="ok")then return end g.rewardManager:addRewardsByFixTb(e,false)g.mainData.signInData.last_sign_vip_multi=1 if d then d()end end function onGainRechargeSignReward(a,b,c,d,e)if b=="err"or b=="fail"or b==false or(type(b)=="table"and b.ret~=nil and b.ret~="ok")then return end g.mainData.signInData.va_recharge_sign[tostring(e)]=true g.mainData.signInData.last_recharge_sign_time=g.timeManager:getServerTime()g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_19]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_19)if d then d()end end end end)
_R("game/modules/activity/actSignIn/SignInItem",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
super.ctor(a)
a:initLayer()
a:initLayout()
end
_B(_M,"initLayer",5302,"createLayer",1857)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signIcon")
a:addChild(a.panel)
a.image_icon=a.panel:getUIByName("Image_icon")
a.image_signBg=a.panel:getUIByName("Image_signBg")
a.panel_vip=a.panel:getUIByName("Panel_vip")
a.image_vip=a.panel:getUIByName("Image_vip")
a.label_double=a.panel:getUIByName("Label_double")
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.vipNumber:setPosition(ccp(0,-2))
a.panel_vip:addChild(a.vipNumber)
end
function setData(a,b,c)
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.image_icon:addChild(d)
if c then
a.image_signBg:setVisible(true)
a.vipNumber:setText(c)
if c>9 then
a.vipNumber:setPosition(ccp(-6,0))
a.image_vip:setPosition(ccp(-40,-9))
a.label_double:setPosition(ccp(8,-9))
else
a.vipNumber:setPosition(ccp(-2,0))
a.image_vip:setPosition(ccp(-35,-9))
a.label_double:setPosition(ccp(-2,-9))
end
else
a.image_signBg:setVisible(false)
end
end
_B(_M,"createInstance",239,"dispose",224) end)
_R("game/modules/activity/actSignInJoy/ActivitySignInJoyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
GET_ALL_REWARD_TYPE=1
ActivitySignInJoyProxy=_RM"activity.actSignInJoy.ActivitySignInJoyProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivitySignInJoyRewardItem=_RM"activity.actSignInJoy.ActivitySignInJoyRewardItem"
function ctor(a)
super.ctor(a)
a._proxy=ActivitySignInJoyProxy:ins()
a:_initlayout()
end
function _initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signinJoy_cell")
a:addChild(a.panel)
a._bgDayImg=a.panel:getUIByName("Image_bgDay")
a._addUpPanel=a.panel:getUIByName("Panel_buqian")
a._signUpBtn=a.panel:getUIByName("Button_get")
a._addUpBtn=a.panel:getUIByName("Button_buqian")
a._listView=ListViewWithBaseCellAdapter:new()
a._dayImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a._dayImg:setPosition(ccp(1,0))
a._dayImg:setAnchorPoint(CCPoint(0.5,0.5))
a._dayImg:setScale(0.8)
a._bgDayImg:addChild(a._dayImg)
a._bgDayImg=a.panel:getUIByName("Image_bgDay")
a._goldLbl=a.panel:getUIByName("Label_gold")
a._goldImg=a.panel:getUIByName("Image_gold")
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
end
function _createListViewCell(a,b,c)
local d=1
local e=ActivitySignInJoyRewardItem
local f=a._listView:getCellByCellTypeFromPool("ActivitySignInJoyCellType")
if f==nil then
f=e:new()
f:setCellType("ActivitySignInJoyCellType")
end
f:setTextCanShow(a._rewardType~=GET_ALL_REWARD_TYPE and b~=#a._rewards)
return f
end
function _createTabEvent(a)
local b={}
b["Button_get"]=function()a:_signInClick()end
b["Button_buqian"]=function()a:_addUpSignInClick()end
return b
end
function _createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buqian"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _addUpSignInClick(a)
local function b(b)
a._proxy:addUpSignIn(a._id,a._rewards,function()
if a._data["cbFn"]then
a._data["cbFn"]()
end
end,b)
end
a:_openItemChoosePanel(b)
end
function _signInClick(a)
local function b(b)
a._proxy:signIn(a._id,a._rewards,function()a:refreshUI()end,b)
end
a:_openItemChoosePanel(b)
end
function _openItemChoosePanel(a,b)
if a._rewardType==GET_ALL_REWARD_TYPE then
if b then b()end
return
end
a._chooseCb=b
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a._rewards,id=string.format("ActivitySignInJoyCell_%s",a._index),sureCb=function(b)
a:_onChooseCall(b)
end})
end
function _onChooseCall(a,b)
local c=b
local d=c.index
if c.id==string.format("ActivitySignInJoyCell_%s",a._index)then
if a._chooseCb then
a._chooseCb(d)
end
end
end
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a._data=b
a._id=a._data["id"]
a._day=a._data["day"]
a._rewards=a._data["rewards"]
a._rewardType=a._data["rewardType"]
local d=100
local e=20
if a._rewardType~=GET_ALL_REWARD_TYPE then
d=140
e=0
end
a._listView:regUI(a.panel:getUIByName("ListView_5"),ActivitySignInJoyRewardItem,d,e)
a._listView:regCellCreater(a._createListViewCell,a)
a._dayImg:setText(a._day)
a._listView:resetData(a._rewards)
a:refreshUI()
end
function refreshUI(a)
local b=a._proxy:checkIsSigned(a._day)
if a._gotImg then
a._gotImg:setVisible(false)
end
if b then
a._addUpPanel:setVisible(false)
a._signUpBtn:setVisible(false)
if a._gotImg then
a._gotImg:setVisible(true)
else
a._gotImg=ImageView:create()
a._gotImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
a._signUpBtn:getParent():addChild(a._gotImg)
a._gotImg:setPosition(ccp(a._signUpBtn:getPositionX(),a._signUpBtn:getPositionY()))
end
else
local c=a._proxy:checkIsSignDay(a._day)
if c then
a._addUpPanel:setVisible(false)
a._signUpBtn:setVisible(true)
g.util:shader(a._signUpBtn,0)
a._signUpBtn:setTouchEnabled(true)
else
if a._proxy:checkIsAddUpDay(a._day)then
a:_refreshAddUpLayout()
a._goldLbl:setVisible(true)
a._goldImg:setVisible(true)
g.util:shader(a._addUpBtn,0)
a._addUpBtn:setTouchEnabled(true)
else
if a._proxy:isOverSignDay(a._day)then
a._addUpPanel:setVisible(false)
a._signUpBtn:setVisible(true)
g.util:shader(a._signUpBtn,1)
a._signUpBtn:setTouchEnabled(false)
else
a._addUpPanel:setVisible(true)
a._signUpBtn:setVisible(false)
a._goldLbl:setVisible(false)
a._goldImg:setVisible(false)
g.util:shader(a._addUpBtn,1)
a._addUpBtn:setTouchEnabled(false)
end
end
end
end
end
function _refreshAddUpLayout(a)
a._addUpPanel:setVisible(true)
a._signUpBtn:setVisible(false)
if not a._priceLbl then
a._priceLbl=a.panel:getUIByName("Label_gold")
end
local b=a._proxy:getAddUpSignInPrice()
a._priceLbl:setText(b)
end
_B(_M,"dispose",2940) end)
_R("game/modules/activity/actSignInJoy/ActivitySignInJoyItem",function(...) module(...,_SU"BaseUI",_PS)
ActivitySignInJoyProxy=_RM"activity.actSignInJoy.ActivitySignInJoyProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivitySignInJoyCell=_RM"activity.actSignInJoy.ActivitySignInJoyCell"
DB_NAME=g.festivalConst.ACTIVITY_SIGN_IN_JOY
function ctor(a,b)
super.ctor(a,b)
a._db=g.festivalManager:getDb(DB_NAME)
a._proxy=ActivitySignInJoyProxy:ins()
a._proxy:checkDataAvialable(function()a:_dataReady()end)
end
_B(_M,"_dataReady",130)
function _initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signinJoy")
a:addChild(a.panel)
a._listView=ListViewWithBaseCellAdapter:new()
local b=a.panel:getUIByName("ListView_reward")
a._listView:regUI(b,ActivitySignInJoyCell,140,5)
local c,d=a:getListData()
local e=145
a._listView:setDataAndJumpToPercent(c,(d-1)*e/(#c*e-b:getSize().height)*100)
g.mainData.activitySignInJoyData:regRefreshDataCb(function()a:_refreshUI()end)
end
function _refreshUI(a)
local b=a._listView:getShowAllCell()
for c,d in pairs(b)do
d:refreshUI()
end
end
function getListData(a)
local b={}
local c=a._db:getAllIds()
table.sort(c)
local d=function()
a:_refreshUI()
end
local e=1
local f=g.mainData.activitySignInJoyData:getCurentDay()
local h=1
for i,j in ipairs(c)do
local k={}
local l=a._db:getRowById(j)
local m=a:_getRewardByLevel(g.mainData.activitySignInJoyData:getActLevel(),l["lv_range"])
k["id"]=j
k["rewards"]=l[string.format("sign_in_reward_%d",m)]
k["day"]=j
k["db"]=a._db
k["cbFn"]=d
k["rewardType"]=l["ware_buy_type"]
b[e]=k
e=e+1
if j==f then
h=i
end
end
return b,h
end
function _getRewardByLevel(a,b,c)
local d=1
for e,f in ipairs(c)do
if b<f then
break
end
d=e
end
return d
end
function dispose(a)
g.mainData.activitySignInJoyData:regRefreshDataCb(nil)
if a._listView then
a._listView:dispose()
a._listView=nil
end
super.dispose(a)
end
_B(_M,"createInstance",239) end)
_R("game/modules/activity/actSignInJoy/ActivitySignInJoyProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function checkIsSigned(a,b)return g.mainData.activitySignInJoyData:checkIsSigned(b)end
function checkIsAddUpDay(a,b)return g.mainData.activitySignInJoyData:checkIsAddUpDay(b)end
function checkIsSignDay(a,b)return g.mainData.activitySignInJoyData:checkIsSignDay(b)end
function isOverSignDay(a,b)return b>g.mainData.activitySignInJoyData:getCurentDay()end
function getAddUpSignInPrice(a)return g.mainData.activitySignInJoyData:getAddUpSignInPrice()end
function signIn(a,b,c,d,e)
if e then
c={c[e]}
e=e-1
end
local f=function()
local f=g.festivalConst.ACTIVITY_SIGN_IN_JOY
if not g.festivalManager:isOpen(f)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if g.util:checkBagsFullByRewards(c)then
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_SIGN_IN_JOY_SIGN,function(e)a:_signInCb(e,b,c,d)end,{e})
end
g.festivalManager:updateRemoteCsv(f)
end
function _signInCb(a,b,c,d,e)
if b=="ok"then
g.mainData.activitySignInJoyData:signIn(c)
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
a:doCallback(e)
end
end
function addUpSignIn(a,b,c,d,e)
if e then
c={c[e]}
e=e-1
end
local f=function()
local f=g.festivalConst.ACTIVITY_SIGN_IN_JOY
if not g.festivalManager:isOpen(f)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if g.util:checkBagsFullByRewards(c)then
return
end
local h=a:getAddUpSignInPrice()
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,h,true)then
g.network:sendMsg(g.netConst.CS_ACTIVITY_SIGN_IN_JOY_ADDUP_SIGN,function(e)a:_addUpSignInCb(e,b,c,h,d)end,{b,e})
end
end
g.festivalManager:updateRemoteCsv(f)
end
function _addUpSignInCb(a,b,c,d,e,f)
if b=="ok"then
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)
g.mainData.activitySignInJoyData:addUp(c)
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
a:doCallback(f)
end
end
_B(_M,"doCallback",1266)
function essentialData(a)return{g.mainData.activitySignInJoyData}end end)
_R("game/modules/activity/actSignInJoy/ActivitySignInJoyRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a._text=Label:create()
a._text:setFontSize(20)
a._text:setColor(ccc3(0xff,0xc8,0x5c))
a._text:setAnchorPoint(CCPoint(0,0))
a._text:setText(lang("shen_136"))
a._text:setPosition(ccp(110,35))
a:addChild(a._text)
a:setSize(CCSize(140,100))
a._itemContainer=Layout:create()
a:addChild(a._itemContainer)
end
function setTextCanShow(a,b)a._text:setVisible(b)end
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._itemContainer:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",602) end)
_R("game/modules/activity/actSignInRecharge/ActivitySignInRechargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivitySignInProxy=_RM"activity.actSignIn.ActivitySignInProxy"
function ctor(a)
a.proxy=ActivitySignInProxy:ins()
a.items={}
super.ctor(a)
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signinRechargeCell")
a:addChild(a.panel)
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a.button_get=a.panel:getUIByName("Button_get")
a.button_recharge=a.panel:getUIByName("Button_recharge")
a.label_num=a.panel:getUIByName("Label_num")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(796,60))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:onGet()end
b["Button_recharge"]=function()a:onGet()end
return b
end
_B(_M,"createTabSound",3361)
function onGet(a)
local b=a.proxy:getRechargeSignStateByNum(a.charge_require)
if b~=nil then
if b==false then
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local c=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
a:setBtnState()
if a.cbFn then a.cbFn()end
end
a.proxy:gainRechargeSignReward(a.charge_require,c)
end
else
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
g.moduleManager.close(g.panelNameConst.activityPanel)
end
end
_B(_M,"checkTodayRechargeIsFullNum",8)
function setData(a,b,c)
super.setData(a,b,c)
a.reward=b["reward"]
a.charge_require=b["charge_require"]
a.cbFn=b["cbFn"]
a.label_num:setText(a.charge_require*10)
a:closeItems()
for d,e in ipairs(a.reward)do
local f=g.priceIconFactory:createIconByTable(e,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(f)
local h=30+(120*(d-1))
f:setPosition(ccp(h,13))
a.items[d]=f
end
a:setBtnState()
end
function setBtnState(a)
a.icon:setVisible(false)
local b=a.proxy:getRechargeSignStateByNum(a.charge_require)
if b==nil then
a.button_recharge:setVisible(true)
a.button_get:setVisible(false)
elseif b then
a.icon:setVisible(true)
a.button_get:setVisible(false)
a.button_recharge:setVisible(false)
else
a.button_recharge:setVisible(false)
a.button_get:setVisible(true)
end
end
_B(_M,"closeItems",4346)
function dispose(a)
a:closeItems()
a.proxy=nil
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/activity/actSignInRecharge/ActivitySignInRechargeItem",function(...) module(...,_SU"BaseUI",_PS)
ActivitySignInProxy=_RM"activity.actSignIn.ActivitySignInProxy"
ActivitySignInRechargeCell=_RM"activity.actSignInRecharge.ActivitySignInRechargeCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
a.proxy=ActivitySignInProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initlayout()
a:initList()
a:setData(a.proxy:getRechargeSignInData())
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_19]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_19)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_signinRecharge")
a:addChild(a.panel)
a.listView_reward=a.panel:getUIByName("ListView_reward")
a:addBindable()
end
function addBindable(a)
g.mainData.signInData:bindSetter("rechargeChange",a.goldRechargeAccumAllChange,a)
end
function removeBindable(a)g.mainData.signInData:unbindSetter("rechargeChange",a)end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_reward,ActivitySignInRechargeCell,166,5,1,900,0)
end
_B(_M,"goldRechargeAccumAllChange",173)
function setData(a,b)
a.data=b
a.charge_require=b["charge_require"]
a.reward=b["reward"]
a:resetList()
end
function resetList(a)
local b={}
for c=1,#a.charge_require do
local d=a.proxy:getRechargeSignStateByNum(a.charge_require[c])
local e=function()a:resetList()end
local f=0
local g=0
if d==true then
f=0
elseif d==false then
f=1
elseif d==nil then
f=0
g=1
end
b[c]={id=c,reward=a.reward[c],charge_require=a.charge_require[c],cbFn=e,isReceive=f,status=g}
end
a:sortByGet(b)
a._listViewAdapter:resetData(b)
end
_B(_M,"sortByGet",5759,"createInstance",239)
function dispose(a)
a.proxy=nil
a:removeBindable()
super.dispose(a)
end end)
_R("game/modules/activity/actSingleRecharge/ActSingleRechargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSingleRechargeProxy=_RM"activity.actSingleRecharge.ActSingleRechargeProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3795,"initlayout",8018,"initList",3779,"onChooseCall",4406,"createTabSound",3361,"createTabEvent",4776)
function onGet(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actSingleRecharge_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:getReward()
end
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"getReward",7385)
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=a.proxy:getNetData()
a.reward=b["reward"]
a.charge_require=b["charge_require"]
a.recharge_num=b["recharge_num"]
a.ware_buy_type=b["ware_buy_type"]
a.discount=b["discount"]
a.cbFn=b["cbFn"]
a.Label_num:setText(a.charge_require*10)
local e=d[tostring(a.charge_require)]["now_num"]
a.Label_rechargeNum:setText(string.format("%s/%s",a.recharge_num-e,a.recharge_num))
a.items={}
for f,g in ipairs(a.reward)do
local h={reward=g,max=#a.reward,type=a.ware_buy_type}
a.items[f]=h
end
a._listViewAdapter:resetData(a.items)
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
a:setBtnState()
local i=a.discount>0
a.img_discount:setVisible(i)
a.lb_discount:setVisible(i)
end
_B(_M,"setBtnState",6744,"dispose",2077) end)
_R("game/modules/activity/actSingleRecharge/ActSingleRechargeItem",function(...) module(...,_SU"BaseUI",_PS)
ActSingleRechargeProxy=_RM"activity.actSingleRecharge.ActSingleRechargeProxy"
ActSingleRechargeCell=_RM"activity.actSingleRecharge.ActSingleRechargeCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActSingleRechargeProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_RECHARGE_REWARD,function()a:dataReady()end)
end)
end
_B(_M,"dataReady",4422,"initlayout",7554,"_lessTimerChangeFunc",2689,"_lessTimerComplete",2121,"addBindable",1709,"removeBindable",1087,"initList",3781,"singleRechargeChange",173,"setData",5618,"resetList",7762,"sortByGet",5759,"createInstance",239,"dispose",4043) end)
_R("game/modules/activity/actSingleRecharge/ActSingleRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1206)
function getNetData(a)return g.mainData.activityData:getRechargeRewardData()end
function getDbData(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD)then
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD)
a.rechargeLV=b:getRowById(1)["recharge_class"]
return b
end
return{}
end
function getReward(a,b,c,d)
local e=function(c,e)a:getRewardHandler(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGEREWARD_RECIEVEREWARD,e,{b,c})
end
_B(_M,"getRewardHandler",6323)
function resetRpState(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_33]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_33)
end
function getRedPointIsShow(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD)then return false end
a:refreshCurrentDay()
local b=a:getRechargeRewardData()
for c,d in ipairs(b["charge_require"])do
local e=a:getSingleRechargeStateByNum(d,b["recharge_num"][c])
if e==false then
return true
end
end
return false
end
_B(_M,"getRechargeRewardData",7748)
function refreshCurrentDay(a)
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD).startTime
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeManager:getServerTime()
local e=d-c
local f=math.floor(e/(86400))
a._curDay=f
end
_B(_M,"getGradeByLevelAndArray",3964,"getSingleRechargeStateByNum",7092) end)
_R("game/modules/activity/actSingleRecharge2/ActSingleRechargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSingleRechargeProxy=_RM"activity.actSingleRecharge2.ActSingleRechargeProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3795,"initlayout",8018,"initList",3779,"onChooseCall",4406,"createTabSound",3361,"createTabEvent",4776)
function onGet(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actSingleRecharge_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:getReward()
end
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"getReward",7385,"setData",8061,"setBtnState",6744,"dispose",2077) end)
_R("game/modules/activity/actSingleRecharge2/ActSingleRechargeItem",function(...) module(...,_SU"BaseUI",_PS)
ActSingleRechargeProxy=_RM"activity.actSingleRecharge2.ActSingleRechargeProxy"
ActSingleRechargeCell=_RM"activity.actSingleRecharge2.ActSingleRechargeCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActSingleRechargeProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2,function()a:dataReady()end)
end)
end
_B(_M,"dataReady",4422,"initlayout",7554,"_lessTimerChangeFunc",2689,"_lessTimerComplete",2121,"addBindable",1709,"removeBindable",1087,"initList",3781,"singleRechargeChange",173,"setData",5618,"resetList",7762,"sortByGet",5759,"createInstance",239,"dispose",4043) end)
_R("game/modules/activity/actSingleRecharge2/ActSingleRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1206)
function getNetData(a)return g.mainData.activityData:getRechargeRewardData2()end
function getDbData(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)then
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)
a.rechargeLV=b:getRowById(1)["recharge_class"]
return b
end
return{}
end
function getReward(a,b,c,d)
local e=function(c,e)a:getRewardHandler(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGEREWARD_RECIEVEREWARD_2,e,{b,c})
end
_B(_M,"getRewardHandler",6323)
function resetRpState(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_72]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_72)
end
function getRedPointIsShow(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2)then return false end
a:refreshCurrentDay()
local b=a:getRechargeRewardData()
for c,d in ipairs(b["charge_require"])do
local e=a:getSingleRechargeStateByNum(d,b["recharge_num"][c])
if e==false then
return true
end
end
return false
end
_B(_M,"getRechargeRewardData",7748)
function refreshCurrentDay(a)
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REWARD_2).startTime
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeManager:getServerTime()
local e=d-c
local f=math.floor(e/(86400))
a._curDay=f
end
_B(_M,"getGradeByLevelAndArray",3964,"getSingleRechargeStateByNum",7092) end)
_R("game/modules/activity/actSingleRechargeNew/ActSingleRechargeNewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSingleRechargeProxy=_RM"activity.actSingleRechargeNew.ActSingleRechargeNewProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3795)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_singleRechargeCell_new")
a:addChild(a.panel)
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a.listView_Item=a.panel:getUIByName("ListView_2")
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_rechargeNum=a.panel:getUIByName("Label_rechargeNum")
a.button_get=a.panel:getUIByName("Button_get")
a.button_recharge=a.panel:getUIByName("Button_recharge")
a.img_discount=a.panel:getUIByName("Image_discountBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(796,60))
a:addChild(a.icon)
a.icon:setVisible(false)
end
_B(_M,"initList",3779,"onChooseCall",4406,"createTabSound",3361,"createTabEvent",4776)
function onGet(a)
if not a.proxy:actSingleRechargeNewIsOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actSingleRecharge_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:getReward()
end
end
function getReward(a,b)
local c=function()
if a.cbFn then a.cbFn()end
end
if b then
a.proxy:getReward(a.charge_require,b-1,c,a.reward)
else
a.proxy:getReward(a.charge_require,nil,c,a.reward)
end
end
_B(_M,"setData",8061,"setBtnState",6744,"dispose",2077) end)
_R("game/modules/activity/actSingleRechargeNew/ActSingleRechargeNewItem",function(...) module(...,_SU"BaseUI",_PS)
ActSingleRechargeProxy=_RM"activity.actSingleRechargeNew.ActSingleRechargeNewProxy"
ActSingleRechargeCell=_RM"activity.actSingleRechargeNew.ActSingleRechargeNewCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActSingleRechargeProxy:ins()
a.proxy:checkDataAvialable(function(...)
a:dataReady()
end)
end
_B(_M,"dataReady",4422)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_singleRecharge_new")
a:addChild(a.panel)
a.listView_reward=a.panel:getUIByName("ListView_reward")
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
local b=g.mainData.actSingleRechargeNewData:getActEndTime()-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",2121)
function addBindable(a)
g.mainData.actSingleRechargeNewData:bindSetter("singleRechargeChange",a.singleRechargeChange,a)
end
function removeBindable(a)
g.mainData.actSingleRechargeNewData:unbindSetter("singleRechargeChange",a)
end
_B(_M,"initList",3781,"singleRechargeChange",173,"setData",5618,"resetList",7762,"sortByGet",5759,"createInstance",239,"dispose",4043) end)
_R("game/modules/activity/actSingleRechargeNew/ActSingleRechargeNewProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1206)
function essentialData(a)return{g.mainData.actSingleRechargeNewData}end
function _moduleRequestMethodName(a)
return g.netConst.CS_ACTIVITY_RECHARGEREWARD_GETINFO_NEW
end
function parseData(a,b)g.mainData.actSingleRechargeNewData:parseData(b)end
function actSingleRechargeNewIsOpen(a)
return g.mainData.actSingleRechargeNewData:actSingleRechargeNewIsOpen()
end
function getNetData(a)return g.mainData.actSingleRechargeNewData:getInfo()end
function getDbData(a)
if a:actSingleRechargeNewIsOpen()then
local b=g.databaseManager.actSingleRechargeNewReader
a.rechargeLV=b:getRowById(1)["recharge_class"]
return b
end
return{}
end
function getReward(a,b,c,d,e)
local f=function(f,g)a:getRewardHandler(f,g,b,d,c,e)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGEREWARD_RECIEVEREWARD_NEW,f,{b,c})
end
function getRewardHandler(a,b,c,d,e,f,h)
if b=="ok"then
if f then
g.rewardManager:addRewardsByFixTb({h[f]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h[f]})
else
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
end
local i=a:getNetData()
i[tostring(d)]["now_num"]=i[tostring(d)]["now_num"]+1
g.mainData.actSingleRechargeNewData.singleRechargeChange=not g.mainData.actSingleRechargeNewData.singleRechargeChange
if e then e()end
a:resetRpState()
elseif b=="over_time"then
g.alertSuspend:showAlert(lang("translate_2596"))
elseif b=="'times_limit"then
g.alertSuspend:showAlert(lang("translate_2597"))
end
end
function resetRpState(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_63]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_63)
end
function getRedPointIsShow(a)
if not g.mainData.actSingleRechargeNewData:actSingleRechargeNewIsOpen()then return false end
a:refreshCurrentDay()
local b=a:getRechargeRewardData()
for c,d in ipairs(b["charge_require"])do
local e=a:getSingleRechargeStateByNum(d,b["recharge_num"][c])
if e==false then
return true
end
end
return false
end
_B(_M,"getRechargeRewardData",7748)
function refreshCurrentDay(a)
local b=g.mainData.actSingleRechargeNewData:getActStartTime()
local c=g.timeManager:getServerTime()
local d=c-b
local e=math.floor(d/(86400))
a._curDay=e
end
_B(_M,"getGradeByLevelAndArray",3964,"getSingleRechargeStateByNum",7092) end)
_R("game/modules/activity/actSixyear/ActSixYearBuyTips",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a._data=c
a.name=c.name
a._txt=c.txt
a._cb=c.cb
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_BuyTips")
a.label_tip1=a.panel:getUIByName("Label_tips1")
a.label_tip2=a.panel:getUIByName("Label_tips2")
a.img_choose=a.panel:getUIByName("Image_choose")
a.bt_cancle=a.panel:getUIByName("Button_back")
a.bt_confirm=a.panel:getUIByName("Button_use")
a.bt_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.bt_cancle:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._isSelect=false
a.label_tip1:setText(a._txt)
end
function selected(a)
if a._isSelect==false then
a._isSelect=true
a.img_choose:setVisible(true)
g.mainData.actSixYearData:setNotShowTipsByName(a.name,true)
else
a._isSelect=false
a.img_choose:setVisible(false)
g.mainData.actSixYearData:setNotShowTipsByName(a.name,false)
end
end
_B(_M,"createTabEvent",5224,"createTabSound",4393)
function setTipStatus(a)a._cb()a:close()end
_B(_M,"dispose",1764)
function getName(a)return g.panelNameConst.actSixYearBuyTips end end)
_R("game/modules/activity/actSixyear/ActSixYearMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActSixYearFundProxy=_RM("activity.actSixyear.actSixYearFund.ActSixYearFundProxy"):ins()
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TAB_ALLACT={
["login"]=g.festivalConst.ACTIVITY_SIXYEARSIGN,
["copy"]=g.festivalConst.ACTIVITY_SIXYEARBOSS,
["fund"]=g.festivalConst.ACTIVITY_SIXYEAR_FUND,
["vipbenefit"]=g.festivalConst.ACTIVITY_SIXYEAR_VIP,
["exchange"]=g.festivalConst.ACTIVITY_SIXYEAR_SHOP,
}
PANEL_CLICK_FUNC={
["login"]=function()
local a,b=g.mainData.sixYearSignData:checkIsShow()
if a then
g.moduleManager.open(g.panelNameConst.actSixYearSignMainPanel,{panelName="login"})
else
g.alertSuspend:showAlert(b)
end
end,
["copy"]=function()
local a,b=g.mainData.sixYearBossData:checkIsShow()
if a then
g.moduleManager.open(g.sceneNameConst.sixYearBossCopyScene,{panelName="copy"},true)
else
g.alertSuspend:showAlert(b)
end
end,
["fund"]=function()
local a,b=g.mainData.actSixYearFundData:checkIsShow()
if a then
g.moduleManager.open(g.panelNameConst.actSixYearFundMainPanel,{panelName="fund"})
else
g.alertSuspend:showAlert(b)
end
end,
["vipbenefit"]=function()
local a,b=g.mainData.actSixYearVipData:checkIsShow()
if a then
g.moduleManager.open(g.panelNameConst.actSixYearVipMainPanel,{panelName="vipbenefit"})
else
g.alertSuspend:showAlert(b)
end
end,
["exchange"]=function()
local a,b=g.mainData.shopActSixYearData:checkIsShow()
if a then
g.moduleManager.open(g.panelNameConst.actSixYearShopMainPanel,{panelName="exchange"})
else
g.alertSuspend:showAlert(b)
end
end,
}
function ctor(a,b,c)
super.ctor(a)
local d=function()
if not g.mainData.actSixYearData:isOpen()then
g.alertSuspend:showAlert(lang(lang("ui_1718")))
return
end
a:dataReady()
end
g.festivalManager:updateRemoteCsv(d)
end
function loadRes(a)
g.assetManager:loadRes("common/activityTX_6yearscopy")
g.assetManager:loadRes("common/activityTX_6yearscopy")
end
function removeRes(a)
g.assetManager:removeRes("common/activityTX_6yearscopy")
g.assetManager:removeRes("common/activityTX_6yearscopy")
end
function dataReady(a)
a:loadRes()
a:_addNoter()
a:initlayout()
a:panelReady()
end
function _addNoter(a)
if not hasNotification(g.noteConst.ACT_SIX_YEAR_PANEL_RP,a)then
regNotification(g.noteConst.ACT_SIX_YEAR_PANEL_RP,a.regRedPointChange,a)
end
end
function _removeNoter(a)removeNotification(g.noteConst.ACT_SIX_YEAR_PANEL_RP,a)end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_6years_main")
a:initWidgetVariables(a.layout)
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._label_time=a.layout:getUIByName("Label_lock")
g.util.addLabelStrokeHex(a._label_time,"2b1810",2)
for b=1,5 do
local c=a.layout:getUIByName("Label_title"..b)
g.util.addLabelStrokeHex(c,"860d00",2)
end
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a._label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
for d=1,5 do
a["Panel_person"..d]=a.layout:getUIByName("Panel_person"..d)
end
a._Panel_bg_effect=a.layout:getUIByName("Panel_bg_effect")
local e=a._Panel_bg_effect:getContentSize()
a.tx=g.uiEffectUtil:playArmature("activityTX_6yearscopy","activityTX_6yearscopy",ccp(e.width*0.5,e.height*0.5),0,a._Panel_bg_effect)
a:addHero()
a:initRedPoint()
a:refreshRedUI()
a:updateTime()
end
function initRedPoint(a)
a.rpNodes={}
local b=g.mainData.actSixYearData:getConfigData().motion_id
local c={}
for d,e in pairs(b)do
c[e[4]]=e
end
for f,h in pairs(TAB_ALLACT)do
a.rpNodes[h]=a["Image_redPoint"..c[f][1]]
end
end
function updateTime(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEARSIGN)
local b=a.db.endTime-g.timeManager:getServerTime()
a._label_time:setText(string.format(lang(lang("translate_3458")),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",1858,"_lessTimerComplete1",1302)
function addHero(a)
a:removeHero()
local b=g.mainData.actSixYearData:getConfigData().motion_id
for c,d in pairs(b)do
local e={type=g.modelConst.MT_NPC,motion_id=d[2],npcData={},is_scale=1.15}
local f=g.actionDisplayManager:getActionSprite(e)
a.heroArmatureList[d[1]]=f
f:setScale(1.5)
a["Panel_person"..d[1]]:addNode(f)
local h=a["Panel_person"..d[1]]:getContentSize()
f:setPosition(h.width*0.5,0)
a["Panel_person"..d[1]]:setScaleX(d[3]==1 and-1 or 1)
end
end
function refreshRedUI(a)
for b,c in pairs(a.rpNodes)do
local d=g.actSixYearRedPointManager:getActBtnStateBykey(b)
c:setVisible(d)
end
end
function regRedPointChange(a,b)
local c=b.data
if c and a.rpNodes[c.key]then
a.rpNodes[c.key]:setVisible(c.isShow)
else
a:refreshRedUI()
end
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
for c=1,5 do
b["Panel_person"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
b["Button_close"]=function()a:close()end
local c=g.mainData.actSixYearData:getConfigData().motion_id
for d,e in pairs(c)do
b["Panel_person"..e[1]]=PANEL_CLICK_FUNC[e[4]]
end
return b
end
function getName(a)return g.panelNameConst.actSixYearMainPanel end
function removeHero(a)
if a.heroArmatureList and#a.heroArmatureList>0 then
for b,c in pairs(a.heroArmatureList)do
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
end
a.heroArmatureList={}
end
function dispose(a)
a:_removeNoter()
a:removeRes()
a:removeHero()
a:_lessTimerComplete1()
super.dispose(a)
end end)
_R("game/modules/activity/actSixyear/ActSixYearProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"essentialData",2)
function isOpen(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_196)then
return false
end
return true
end
function openFestivalPanel(a)
if a:isOpen()then
g.moduleManager.open(g.panelNameConst.actSixYearMainPanel)
end
end
_B(_M,"ctor",223) end)
_R("game/modules/activity/actSixyear/actSixYearBoss/ActSixYearBossMainScene",function(...) module(...,_SU"BaseScene",_PS)
SixYearBossCopyDialog=_RM("dialog.EnDialogProxy"):ins()
SixYearBossCopyProxy=_RM"activity.actSixyear.actSixYearBoss.ActSixYearBossProxy"
SixYearBossCopyBoss=_RM"activity.actSixyear.actSixYearBoss.component.ActSixYearBossCopyBoss"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell=_RM"copy.common.DropItemCell_noName"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
MOHUA_EFFECT="MagicEffect/effect_buffer_last_mohua_1"
BG_EFFECT1="common/effect_deviCopy_bg_01_04"
BOSSBG_EFFECT1="common/effect_deviCopy_bg_02_01"
BOSSBG_EFFECT2="common/effect_deviCopy_bg_02_02"
UIEffectUtil=_RU"UIEffectUtil"
function dispose(a)
a.proxy=nil
a:unloadEffect()
a:removeBindable()
a:_removeNoter()
a:removeBoss()
a._timeLblAdapter:dispose()
a._listViewAdapter:dispose()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._data=c
a.proxy=SixYearBossCopyProxy:ins()
a:loadEffect()
end
function loadEffect(a)
g.assetManager:loadRes(MOHUA_EFFECT)
g.assetManager:loadRes(BG_EFFECT1)
g.assetManager:loadRes(BOSSBG_EFFECT1)
g.assetManager:loadRes(BOSSBG_EFFECT2)
g.assetManager:loadRes("common/activityTX_6yearscopy")
g.assetManager:loadRes("common/activityTX_6yearscopy")
end
function unloadEffect(a)
g.assetManager:removeRes(MOHUA_EFFECT)
g.assetManager:removeRes(BG_EFFECT1)
g.assetManager:removeRes(BOSSBG_EFFECT1)
g.assetManager:removeRes(BOSSBG_EFFECT2)
g.assetManager:removeRes("common/activityTX_6yearscopy")
g.assetManager:removeRes("common/activityTX_6yearscopy")
end
function addBindable(a)
g.mainData.sixYearBossData:bindSetter("isTimeRefresh",a.fixedTimeRefresh,a)
end
function removeBindable(a)g.mainData.sixYearBossData:unbindSetter("isTimeRefresh",a)end
function _addNoter(a)
regNotification(g.noteConst.NOTE_SIXBOSSCOPY_ATTACKTIMES_UPDATE,a._updateAttackTimes,a)
regNotification(g.noteConst.NOTE_SIXBOSSCOPY_SCENE_UPDATE,a.updateScene,a)
end
function _removeNoter(a)
removeNotification(g.noteConst.NOTE_SIXBOSSCOPY_ATTACKTIMES_UPDATE,a)
removeNotification(g.noteConst.NOTE_SIXBOSSCOPY_SCENE_UPDATE,a)
end
_B(_M,"enterShow",2161)
function dataReady(a)
a:initLayout()
a:updateScene()
a:addBindable()
a:_addNoter()
a.lb_challengeNum:setText(a.proxy:defeatTimes())
a:sceneReady()
if a.proxy.isBeforeDialog then
end
end
_B(_M,"_dialogCb",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_6years_bossscene")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.pl_boss_mowang=a.panel:getUIByName("Panel_boss_mowang")
a.panel_bottom=a.panel:getUIByName("Panel_bottom")
a.lb_itemName=a.panel:getUIByName("Label_itemName")
a.lb_challengeNum=a.panel:getUIByName("Label_challengeNum")
a.Label_challengeDes=a.panel:getUIByName("Label_challengeDes")
a.pl_progress1=a.panel:getUIByName("Panel_progress1")
a.pl_progress2=a.panel:getUIByName("Panel_progress2")
a.pl_progress3=a.panel:getUIByName("Panel_progress3")
a.pl_effect_Boss1=a.panel:getUIByName("Panel_effect_Boss1")
a.pl_effect_Boss2=a.panel:getUIByName("Panel_effect_Boss2")
a.pl_effect_normal1=a.panel:getUIByName("Panel_effect_normal1")
a.pl_button=a.panel:getUIByName("Panel_button")
a.img_bg=a.panel:getUIByName("Image_bg1")
a.btn_shop=a.panel:getUIByName("Button_shop")
a._listView_preview=a.panel:getUIByName("ListView_itemshow")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_preview,nil,70,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a.img_bg:setVisible(false)
a._label_time=a.panel:getUIByName("Label_lock")
a._label_time:setText("")
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a._label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
local b=g.priceTypeConst.DEVIL_COIN
local c=g.mainData.userdata.devil_coin
g.fullScreenTipsManager:regNode(a.pl_button,g.fullScreenTipsManager.NORMAL_TYPE,{rewardType=b,num=c})
a._Panel_bg_effect=a.panel:getUIByName("Panel_bg_effect")
local d=a._Panel_bg_effect:getContentSize()
a.tx=g.uiEffectUtil:playArmature("activityTX_6yearscopy","activityTX_6yearscopy",ccp(d.width*0.5,d.height*0.5),0,a._Panel_bg_effect)
g.util.addLabelStrokeHex(a.lb_itemName,"5c3320",1)
a:updateTime()
end
function updateTime(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIXYEARBOSS)
local b=a.db.endTime-g.timeManager:getServerTime()
a._label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",1858,"_lessTimerComplete1",523)
function updatePreView(a)
local b=g.mainData.sixYearBossData:getBossData()
local c={}
for d,e in pairs(b.reward)do
table.insert(c,e)
end
for f,h in pairs(b.kill_reward)do
table.insert(c,h)
end
a._listViewAdapter:resetData(c)
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("DropItemCell")
if b~=nil then
return b
end
b=DropItemCell:new()
b:setScale(0.8)
b:setCellType("DropItemCell")
return b
end
function _updateAttackTimes(a)
g.mainData.sixYearBossData:refreshStage()
a.lb_challengeNum:setText(a.proxy:defeatTimes())
end
_B(_M,"backScene",4252,"fixedTimeRefresh",527)
function updateScene(a)
a:removeBoss()
local b=true
local c=false
local d,e=g.mainData.sixYearBossData:checkIsShow()
if d then
local f=a.proxy:getCopyDataByLayer()
a:updateBoss(f)
a.lb_challengeNum:setText(a.proxy:defeatTimes())
a:updatePreView(a)
else
g.moduleManager.backScene()
end
end
function updateBoss(a,b)
a.devilBoss={}
for c=1,#b do
a.devilBoss[c]=SixYearBossCopyBoss:new()
a.devilBoss[c]:setData(b[c])
a.pl_boss_mowang:addChild(a.devilBoss[c])
end
end
_B(_M,"removeBoss",4172)
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)g.moduleManager.backScene()end
b["Button_explain"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,102)end
b["Button_shop"]=function(...)
local a,b=g.mainData.shopActSixYearData:checkIsShow()
if a then
g.moduleManager.open(g.panelNameConst.actSixYearShopMainPanel)
else
g.alertSuspend:showAlert(b)
end
end
b["Button_addtimes"]=function(...)
local b,c=g.mainData.sixYearBossData:checkIsShow()
if b then
a:devilCopyBuyNum()
else
g.alertSuspend:showAlert(c)
g.moduleManager.backScene()
end
end
return b
end
function devilCopyBuyNum(a)
if a.proxy.timeRefreshFlag then
a.proxy:checkDataAvialable(function()a:updateScene()end)
else
if a.proxy:getCanBuyTimes()<=0 then
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then
g.alertSuspend:showAlert(lang("translate_2680"))
return
end
local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local c={
cancelCb=nil,
sureCb=b,
tip1=lang("dota_buy_attack_tip4"),
tip2=string.format(lang("dota_buy_vip")),
cancelBtnText=lang("dota_buy_vip_think"),
sureBtnText=lang("dota_buy_vip_recharge")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)
return
end
g.moduleManager.open(g.panelNameConst.actSixYearBossBuyNumPanel)
end
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shop"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addtimes"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
return b
end end)
