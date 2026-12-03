local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/activityStar/ActStarBtn",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,...)
super.ctor(a,...)
a.type=nil
a.cbFun=nil
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_starPlay_tag")
a:addChild(a.panel)
a.tfd_title=a.panel:getUIByName("Label_title")
a.btn=a.panel:getUIByName("Button_activity")
a.Panel_item=a.panel:getUIByName("Image_icon")
a.Image_red=a.panel:getUIByName("Image_red")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"showRedPoint",927)
function initIcon(a)
a.Panel_item:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.config.icon))
end
function setData(a,b)
a.type=b["type"]
a.cbFun=b["cbFun"]
a.config=b["config"]
a.tfd_title:setText(a.config.name)
a:initIcon()
end
function createTabEvent(a)
local b={}
b["Button_activity"]=function()if a.cbFun then Logger.showInfo("self.cbFun")a.cbFun(a.type)end end
return b
end
_B(_M,"createTabSound",1916)
function setSelected(a)
Logger.showTrace("select=================")
a.btn:setBright(false)
a.btn:setTouchEnabled(false)
end
function cancelSelected(a)
Logger.showTrace("cancel select=-==============")
a.btn:setBright(true)
a.btn:setTouchEnabled(true)
end
_B(_M,"createInstance",239)
function dispose(a)a.typeNumber:dispose()super.dispose(a)end
_B(_M,"setTitleOffsetPosition",2) end)
_R("game/modules/activityStar/ActStarPanel",function(...) module(...,_SU"BasePanel",_PS)
ActStarProxy=_RM"activityStar.ActStarProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActCodeItem=_RM"activityStar.component.ActCodeItem"
ActLevelGiftItem=_RM"activityStar.component.ActLevelGiftItem"
ActRainItem=_RM"activityStar.component.ActRainItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
BaseCareerIcon=_RM"activityStar.ActStarBtn"
TabButtonList=_RU"TabButtonList"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActStarProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a.dayIndex=1
a.starLevelData=g.mainData.starLevelData
a.starRainData=g.mainData.starRainData
a.starCodeData=g.mainData.starCodeData
a:initlayout()
a:addNoter()
a:addBindable()
a:updateRed()
end
function addNoter(a)regNotification(g.noteConst.NOTE_STAR_RECEIVE_LEVEL_GIFT,a.updateRed,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_STAR_RECEIVE_LEVEL_GIFT,a)end
function addBindable(a)g.mainData.starRainData:bindSetter("isRain",a.updateRed,a)end
_B(_M,"removeBindable",1094)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_starPlay_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.pl_btn=a.panel:getUIByName("Panel_show2")
a.panel_show=a.panel:getUIByName("Panel_show")
a.btn_bagrain=BaseCareerIcon:new()
a.btn_lvgift=BaseCareerIcon:new()
a.btn_codegift=BaseCareerIcon:new()
local b=a.pl_btn:getContentSize()
local c=76
local d=10
a.pl_btn:addChild(a.btn_bagrain)
Logger.showInfo("self.starLevelData:getActPriority()--%s,%s,%s",a.starLevelData:getActConfig(),a.starRainData:getActConfig(),a.starCodeData:getActConfig())
a.btn_bagrain:setPosition(ccp(0,b.height-(a.starRainData:getActConfig().arrange_priority-0)*(d+c)))
local e={}
e["type"]=g.activityStarConst.ACTIVITY_RAIN
e["config"]=a.starRainData:getActConfig()
e["cbFun"]=function()a:selectTabsHandler(g.activityStarConst.ACTIVITY_RAIN)end
a.btn_bagrain:setData(e)
a.pl_btn:addChild(a.btn_lvgift)
a.btn_lvgift:setPosition(ccp(0,b.height-(a.starLevelData:getActConfig().arrange_priority-0)*(d+c)))
local f={}
f["type"]=g.activityStarConst.ACTIVITY_LEVEL
f["config"]=a.starLevelData:getActConfig()
f["cbFun"]=function()a:selectTabsHandler(g.activityStarConst.ACTIVITY_LEVEL)end
a.btn_lvgift:setData(f)
a.pl_btn:addChild(a.btn_codegift)
a.btn_codegift:setPosition(ccp(0,b.height-(a.starCodeData:getActConfig().arrange_priority-0)*(d+c)))
local h={}
h["type"]=g.activityStarConst.ACTIVITY_CODE
h["config"]=a.starCodeData:getActConfig()
h["cbFun"]=function()a:selectTabsHandler(g.activityStarConst.ACTIVITY_CODE)end
a.btn_codegift:setData(h)
a:initTabButton_select()
a:selectTabsHandler(g.activityStarConst.ACTIVITY_LEVEL)
end
function initTabButton_select(a)
a.tabSelectButtons=TabButtonList:new()
local b={}
b[a.btn_bagrain]=function()a:selectTabsHandler(g.activityStarConst.ACTIVITY_RAIN)end
b[a.btn_lvgift]=function()a:selectTabsHandler(g.activityStarConst.ACTIVITY_LEVEL)end
b[a.btn_codegift]=function()a:selectTabsHandler(g.activityStarConst.ACTIVITY_CODE)end
local c={}
c[a.btn_bagrain]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.btn_lvgift]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.btn_codegift]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabSelectButtons:setTouchBeginSoundMap(c)
a.tabSelectButtons:setButtons(b)
a.tabSelectButtons:setDefaultSelect(a.btn_bagrain)
end
function selectTabsHandler(a,b)a.curIndex=b a:setListData()end
_B(_M,"createTabEvent",2621,"createTabSound",1938,"initList",3780)
function setListData(a)
Logger.showInfo("setListData--%s",a.curIndex)
a.btn_bagrain:cancelSelected()
a.btn_codegift:cancelSelected()
a.btn_lvgift:cancelSelected()
if a.actLevelGiftItem then
a.actLevelGiftItem:setVisible(false)
end
if a.actCodeItem then
a.actCodeItem:setVisible(false)
end
if a.actRainItem then
a.actRainItem:setVisible(false)
end
if a.curIndex==g.activityStarConst.ACTIVITY_LEVEL then
a.btn_lvgift:setSelected()
if a.actLevelGiftItem then
a.actLevelGiftItem:setVisible(true)
else
a.actLevelGiftItem=ActLevelGiftItem:new()
a.panel_show:addChild(a.actLevelGiftItem)
end
elseif a.curIndex==g.activityStarConst.ACTIVITY_RAIN then
a.btn_bagrain:setSelected()
if a.actRainItem then
a.actRainItem:setVisible(true)
else
a.actRainItem=ActRainItem:new()
a.panel_show:addChild(a.actRainItem)
end
elseif a.curIndex==g.activityStarConst.ACTIVITY_CODE then
a.btn_codegift:setSelected()
if a.actCodeItem then
a.actCodeItem:setVisible(true)
else
a.actCodeItem=ActCodeItem:new()
a.panel_show:addChild(a.actCodeItem)
end
end
end
function updateRed(a)
a.btn_lvgift:showRedPoint(g.mainData.starLevelData:showRedPoint())
a.btn_bagrain:showRedPoint(g.mainData.starRainData:showRedPoint())
a.btn_codegift:showRedPoint(g.mainData.starCodeData:showRedPoint())
end
function getName(a)return g.panelNameConst.actStarPanel end
function dispose(a)
if a.actCodeItem~=nil then
a.actCodeItem:dispose()
end
if a.actRainItem~=nil then
a.actRainItem:dispose()
end
if a.actLevelGiftItem~=nil then
a.actLevelGiftItem:dispose()
end
a:removeNoter()
a:removeBindable()
a.panel=nil
if a.tabSelectButtons~=nil then
a.tabSelectButtons:dispose()
a.tabSelectButtons=nil
end
a.proxy=nil
g.assetManager:removeSpriteFrameByName("UI_sevendayActivity")
super.dispose(a)
end end)
_R("game/modules/activityStar/ActStarProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
regNotification(g.noteConst.NOTE_ACTIVITY_CSV_NEED_UPDATE,a.actUpdate,a)
g.mainData.userdata:bindSetter("level",a.actUpdateLevel,a)
end
function toString()return"ActStarProxy"end
function essentialData(a)
return{g.mainData.starRainData,g.mainData.starLevelData,g.mainData.starCodeData}
end
function getStarRainData(a)return g.mainData.starRainData.rainData end
function receiveLevelReward(a,b,c)
if g.mainData.starLevelData:isopen()==false then
g.alertSuspend:showAlert(lang("shen_118"))
return
end
local d=function(d,e)a:onReceiveLevelReward(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_STAR_LEVEL_OPEN_RECEIVE,d,{b.lv})
end
function onReceiveLevelReward(a,b,c,d,e)
g.mainData.starLevelData:setReceiedState(d)
if e then e()end
sendNotification(g.noteConst.NOTE_STAR_RECEIVE_LEVEL_GIFT)
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_LEVEL]:clearState()
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_LEVEL]:setState(g.mainData.starLevelData:showRedPoint())
end
function receiveCodeReward(a,b,c)
if g.mainData.starLevelData:isopen()==false then
g.alertSuspend:showAlert(lang("shen_118"))
return
end
local d=function(d,e)a:onReceiveCodeReward(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_STAR_CODE_OPEN_RECEIVE,d,{b.id})
end
function onReceiveCodeReward(a,b,c,d,e)
g.mainData.starCodeData:setReceiedState(d)
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_CODE]:clearState()
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_CODE]:setState(g.mainData.starCodeData:showRedPoint())
if e then e()end
sendNotification(g.noteConst.NOTE_STAR_RECEIVE_LEVEL_GIFT)
end
_B(_M,"getRainDataById",1355)
function getIsRain(a)return g.mainData.starRainData.isRain end
function rain(a,b)
if g.mainData.starLevelData:isopen()==false then
g.alertSuspend:showAlert(lang("shen_118"))
return
end
local c=a:getIsRain()
if c==false then
g.alertSuspend:showAlert(lang("act_star_out_time"))
return
end
local d=function(c,d)a:onRain(c,d,b)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_STAR_RAIN,d)
end
function onRain(a,b,c,d)
g.mainData.starRainData.isRain=false
g.mainData.starRainData:closeTimer()
g.mainData.starRainData:initTime()
if b=="timeError"then
g.alertSuspend:showAlert(lang("act_star_rain_out_time"))
return
end
if b~=nil then
local e={{2,0,b}}
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
g.rewardManager:addRewardsByFixTb(e,false)
end
if d then d()end
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_RAIN]:clearState()
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_RAIN]:setState(g.mainData.starRainData:showRedPoint())
end
function getStartTimeAndEnd(a)local b,c,d=g.mainData.starLevelData:isopen()return c,d end
function actUpdate(a)
Logger.showInfo("chongshua")
g.mainData.starRainData:resetState()
g.mainData.starCodeData:resetState()
g.mainData.starLevelData:resetState()
end
function actUpdateLevel(a)
g.mainData.starCodeData:resetLevelStat()
g.mainData.starLevelData:resetLevelStat()
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_CODE]:clearState()
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_CODE]:setState(g.mainData.starCodeData:showRedPoint())
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_LEVEL]:clearState()
g.actStarRedPointManager.rpNodes[g.activityStarConst.ACTIVITY_LEVEL]:setState(g.mainData.starLevelData:showRedPoint())
end end)
_R("game/modules/activityStar/cell/ActCodeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActStarProxy=_RM"activityStar.ActStarProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActStarProxy:ins()
a.items={}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_starPlay_giftCell")
a:addChild(a.panel)
a.img_star=a.panel:getUIByName("Image_star")
a.img_star_name=a.panel:getUIByName("Image_name")
a.btn_get=a.panel:getUIByName("Button_get")
a.btn_get:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)
a.btn_get:setTitleOffsetPosition(ccp(0,2))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(120,40))
a:addChild(a.icon)
a.icon:setVisible(true)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()
if a.data["receive_stat"]==0 then
g.alertSuspend:showAlert(a.data["lv"]..lang("act_star_lv_canreceived"))
return
end
local b=function(b)
Logger.showInfo("setBtnState--")
a.data["receive_stat"]=-1
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
a.proxy:receiveCodeReward(a.data,b)end
return b
end
_B(_M,"createTabSound",1945)
function setData(a,b)
Logger.showInfo("codedataset--%s",b)
a.data=b
local c=g.mainData.userdata:checkActRewardIsChange()
a.reward=b["award"..c]
a.img_star:loadTexture(b.path)
a.img_star_name:loadTexture(b.name_path)
a:setBtnState()
end
_B(_M,"closeItems",4346)
function setBtnState(a)
if a.data["receive_stat"]==1 or a.data["receive_stat"]==0 then
a.btn_get:setVisible(true)
a.icon:setVisible(false)
a.btn_get:setTouchEnabled(true)
g.util:shader(a.btn_get,0,true)
else
a.btn_get:setVisible(false)
a.icon:setVisible(true)
end
end
_B(_M,"dispose",1659) end)
_R("game/modules/activityStar/cell/ActSignCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActStarProxy=_RM"activityStar.ActStarProxy"
function ctor(a)
super.ctor(a)
a.items={}
a.proxy=ActStarProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_starPlay_signCell")
a:addChild(a.panel)
a.tfd_lv=a.panel:getUIByName("Label_name")
a.tfd_des1=a.panel:getUIByName("Label_des1")
a.tfd_des2=a.panel:getUIByName("Label_giftDes")
a.tfd_gift_des=a.panel:getUIByName("Label_des2")
a.btn_get=a.panel:getUIByName("Button_get")
a.tfd_schedule=a.panel:getUIByName("Label_schedule")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(780,70))
a:addChild(a.icon)
a.icon:setVisible(true)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()
local b=function(b)
Logger.showInfo("setBtnState--")
a.data["receive_stat"]=-1
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
a.proxy:receiveLevelReward(a.data,b)end
return b
end
_B(_M,"createTabSound",1945)
function setData(a,b)
local c=g.mainData.userdata.level
a.data=b
a.reward=b.reward
Logger.showInfo("setdat---%s",b)
a.tfd_lv:setText(b.lv..lang("act_star_lv"))
a.tfd_des2:setText(b.des)
a.tfd_schedule:setText(c.."/"..b.lv)
a.icon_1=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a.reward[1][2],num,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.icon_1:setPosition(ccp(70,70))
a.icon_1:setAnchorPoint(CCPoint(0.5,0.5));
a:addChild(a.icon_1)
a:setBtnState()
end
_B(_M,"closeItems",4346)
function setBtnState(a)
if a.data["receive_stat"]==0 then
a.icon:setVisible(false)
a.btn_get:setVisible(true)
a.btn_get:setTouchEnabled(false)
g.util:shader(a.btn_get,1,true)
elseif a.data["receive_stat"]==1 then
a.btn_get:setVisible(true)
a.icon:setVisible(false)
a.btn_get:setTouchEnabled(true)
g.util:shader(a.btn_get,0,true)
else
a.btn_get:setVisible(false)
a.icon:setVisible(true)
end
end
_B(_M,"dispose",1659) end)
_R("game/modules/activityStar/component/ActCodeItem",function(...) module(...,_SU"BaseUI",_PS)
ActCodeCell=_RM"activityStar.cell.ActCodeCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActStarProxy=_RM"activityStar.ActStarProxy"
_B(_M,"ctor",2666)
function init(a)
a.starCodeData=g.mainData.starCodeData
a:initlayout()
a:initTimer()
end
function initlayout(a)
a.cur_per=1
a.to_per=#(a.starCodeData:getCodeData())
a.start_time,a.end_time=a.proxy:getStartTimeAndEnd()
a.cur_time=g.timeManager:getServerTime()
a.sec=a.end_time-a.cur_time
a.panel=g.baseJsonUI:new("UI_starPlay_gift")
a:addChild(a.panel)
a.panel:getUIByName("Panel_show"):setVisible(false)
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a.tfd_time=a.panel:getUIByName("Label_time")
g.util.addLabelStrokeHex(a.tfd_time,"000000")
a.btn_left=a.panel:getUIByName("Button_left")
a.btn_right=a.panel:getUIByName("Button_right")
a._listViewAdapter:regUI(a.ListView_rewardList,ActCodeCell,266,5,1,266,0)
a._listViewAdapter:setTouchMovedEnabled(true)
a:refreshList()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:adjustPos()
a.tfd_time=a.panel:getUIByName("Label_time")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_des"),"330666")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_des2"),"330666")
end
function adjustPos(a)if a.to_per<3 then end end
function createTabEvent(a)
local b={}
b["Button_left"]=function()a:jump(-1)end
b["Button_right"]=function()a:jump(1)end
return b
end
_B(_M,"createTabSound",3366)
function jump(a,b)a._listViewAdapter:jumpToIndex(a._listViewAdapter:getCurShowIndex()+3*b)end
function refreshList(a)local b=a.starCodeData:getCodeData()a._listViewAdapter:resetData(b)end
_B(_M,"createInstance",239,"initTimer",5205,"cdTimeUpdate",4429,"cdTimerClose",2)
function dispose(a)
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
if a.sprite then a.sprite:dispose()a.sprite=nil end
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/activityStar/component/ActLevelGiftItem",function(...) module(...,_SU"BaseUI",_PS)
ActSignCell=_RM"activityStar.cell.ActSignCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActStarProxy=_RM"activityStar.ActStarProxy"
_B(_M,"ctor",2666)
function init(a)
a.starLevelData=g.mainData.starLevelData:getStarLevelData()
a.start_time,a.end_time=a.proxy:getStartTimeAndEnd()
a.cur_time=g.timeManager:getServerTime()
a.sec=a.end_time-a.cur_time
Logger.showInfo("self.start_time,self.end_time--%s,%s",a.start_time,a.end_time)
a:initlayout()
a:initTimer()
end
_B(_M,"initTimer",5205,"cdTimeUpdate",4429,"cdTimerClose",2)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_starPlay_sign")
a:addChild(a.panel)
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
a.tfd_time=a.panel:getUIByName("Label_time")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActSignCell,166,5,1,166,0)
g.util.addLabelStrokeHex(a.tfd_time,"000000")
a:refreshList()
end
function refreshList(a)
local b=a.starLevelData
a:sortByGet(b)
a._listViewAdapter:resetData(b)
end
function sortByGet(a,b)
table.sort(b,function(a,b)
if a.receive_stat>b.receive_stat then
return true
elseif a.receive_stat==b.receive_stat then
if a.lv<b.lv then
return true
else
return false
end
else
return false
end
end)
end
_B(_M,"createInstance",239)
function dispose(a)
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/activityStar/component/ActRainItem",function(...) module(...,_SU"BaseUI",_PS)
ActSignCell=_RM"activityStar.cell.ActSignCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActStarProxy=_RM"activityStar.ActStarProxy"
function ctor(a,b)
a.actId=b
a.proxy=ActStarProxy:ins()
a.proxy:checkDataAvialable(function()a:init()end)
end
function init(a)
a:initlayout()
g.mainData.starRainData:resetState()
a:setRain()
a:addBindable()
end
function addBindable(a)g.mainData.starRainData:bindSetter("isRain",a.setRain,a)end
_B(_M,"removeBindable",1094)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_starPlay_hongbaoyu")
a:addChild(a.panel)
a.pl_left=a.panel:getUIByName("Panel_left")
a.tfd_left_des=a.panel:getUIByName("Label_17")
a.tfd_left_time=a.panel:getUIByName("Label_timeLeft")
a.tfd_left_time:setVisible(false)
a.tfd_time=a.panel:getUIByName("Label_time")
a.btn_get=a.panel:getUIByName("Button_have")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.start_time,a.end_time=a.proxy:getStartTimeAndEnd()
local b=g.timeUtil:getDateByTime(a.start_time)
local c=lang("act_star_time")
local d=string.format(c,b.year,b.month,b.day)
local e=g.timeUtil:getDateByTime(a.end_time)
Logger.showInfo("timeTab2--%s",d)
local f=string.format(c,e.year,e.month,e.day)
a.tfd_time:setText(string.format(lang("act_star_act_time"),d,f))
a.pl_left:setVisible(false)
a.btn_get:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_have"]=function()a:rain()end
return b
end
function createTabSound(a)
local b={}
b["Button_have"]=g.soundConst.SOUND_CHICKKEN_BTN
return b
end
function rain(a)
a.proxy:rain(function()
a:setRain()
end)
end
function setRain(a)
local b=a.proxy:getIsRain()
a.rainId=g.mainData.starRainData:getCurRainStartAndEndTimeTimeItem()
local c=a.proxy:getRainDataById(a.rainId)
Logger.showInfo("setrain--%s,%s",c,b)
if b==true then
a.pl_left:setVisible(false)
a.btn_get:setVisible(true)
else
a:initTimerRain(c)
a.pl_left:setVisible(true)
a.btn_get:setVisible(false)
end
end
function initTimerRain(a,b)
a.cur_time=g.timeManager:getServerTime()
a.lasttime=g.mainData.starRainData:getNextInterval()
a:cdTimeUpdateRain()
a.tfd_left_time:setVisible(true)
Logger.showInfo("self.lasttime--%s",a.lasttime)
if not a._cd_timer_rain then
a._cd_timer_rain=g.timerManager:addTimer(1,function()a:cdTimeUpdateRain()end,
function()a:cdTimerCloseRain()end,a.lasttime,nil,nil,0)
end
end
function cdTimeUpdateRain(a)
a.tfd_left_time:setText(string.format("%s",g.timeUtil:getTimeString(a.lasttime)))
a.lasttime=a.lasttime-1
end
function cdTimerCloseRain(a)
g.timerManager:removeTimer(a._cd_timer_rain)
a._cd_timer_rain=nil
end
_B(_M,"createInstance",239)
function dispose(a)
if a._cd_timer_rain then
g.timerManager:removeTimer(a._cd_timer_rain)
end
a._cd_timer_rain=nil
if a.sprite then a.sprite:dispose()a.sprite=nil end
a.panel=nil
a:removeBindable()
super.dispose(a)
end end)
