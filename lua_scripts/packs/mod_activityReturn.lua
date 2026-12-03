local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/activityReturn/ActReturnPanel",function(...) module(...,_SU"BasePanel",_PS)
ActReturnProxy=_RM"activityReturn.ActReturnProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell=_RM"activityReturn.cell.ActReturnDropItemCell"
DayItemCell=_RM"activityReturn.cell.ActReturnDayCell"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
function ctor(a,b)
super.ctor(a,b)
a._proxy=ActReturnProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a.isopen,a.sec=g.mainData.actReturnData:isopen()
a.items={}
a:initlayout()
a:initTimer()
a:addNoter()
a:addBindable()
end
function addNoter(a)regNotification(g.noteConst.ACT_RETURN_CHOOSE_DAY,a.updateLayer,a)end
function removeNoter(a)removeNotification(g.noteConst.ACT_RETURN_CHOOSE_DAY,a)end
_B(_M,"addBindable",2,"removeBindable",2)
function initlayout(a)
a.cur_day,a._proxy.itemChoose.id=g.mainData.actReturnData:isCanReceive()
a.panel=g.baseJsonUI:new("UI_activity_festival_return")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.reward_btn=a.panel:getUIByName("Button_29")
a.reward_btn:setTitleOffsetPosition(ccp(0,3))
a.tfd_time=a.panel:getUIByName("Label_time")
a.img_title=a.panel:getUIByName("Image_begin")
a.img_title1=a.panel:getUIByName("Image_title1")
a.img_bg2=a.panel:getUIByName("Image_bg_2")
a.pl_lihui=a.panel:getUIByName("Panel_lihui")
a.btn_right=a.panel:getUIByName("Button_move")
a.btn_left=a.panel:getUIByName("Button_move1")
g.util.addLabelStrokeHex(a.tfd_time,"000000")
a.reward_btn:enableTitleStroke(ccc3(0x9a,0x32,0x1e),2,true)
a.listview=a.panel:getUIByName("ListView_reward")
a._listViewAdapter_day=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_day:regUI(a.panel:getUIByName("ListView_lable"),DayItemCell,234,15,nil,306)
a._listViewAdapter_day:setTouchMovedEnabled(true)
a._listViewAdapter_day:regScorllViewEventCb(a.scrollHandler,a)
a.armature=g.spineSpriteManager:getLihuiSprite(1108)
a.armature:setScale(1.2)
a.pl_lihui:addChild(a.armature)
a:updateLayer()
a._listViewAdapter_day:jumpToIndex(a._proxy.itemChoose.id)
a:blackBg()
g.uiEffectUtil:playFloat(a.btn_right,ccp(-20,0),ccp(20,0),1)
g.uiEffectUtil:playFloat(a.btn_left,ccp(20,0),ccp(-20,0),1)
end
function scrollHandler(a)
local b=a._listViewAdapter_day:getCurrentScrollPercent()
Logger.showInfo("percent--%s",b)
if b and tonumber(b)==0 then
a.btn_left:setVisible(false)
a.btn_right:setVisible(true)
elseif b and tonumber(b)==100 then
a.btn_left:setVisible(true)
a.btn_right:setVisible(false)
else
a.btn_left:setVisible(true)
a.btn_right:setVisible(true)
end
end
function updateLayer(a)
a:closeItems()
a.daydata=g.mainData.actReturnData.daydata
Logger.showInfo("poiii--%s",string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,a.daydata[1].background))
a.img_bg2:loadTexture(string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,a.daydata[1].background))
a._listViewAdapter_day:resetData(a.daydata)
a.ware_buy_type=a.daydata[a._proxy.itemChoose.id].ware_buy_type
a.rewards=a._proxy:getRewardByDay(a._proxy.itemChoose.id)
local b=0
if a.ware_buy_type==2 then
b=20
end
for c,d in ipairs(a.rewards)do
local e=ActivityItemCell:new()
local f={reward=d,max=#a.rewards,type=a.ware_buy_type}
e:setData(f,c)
a.panel:addChild(e)
local h=309+((110+b)*(c-1))
e:setPosition(ccp(h,50))
a.items[c]=e
end
if a.daydata[a._proxy.itemChoose.id].state~=1 then
a.reward_btn:setTouchEnabled(false)
g.util:shader(a.reward_btn,1,true)
else
a.reward_btn:setTouchEnabled(true)
g.util:shader(a.reward_btn,0,true)
end
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,a.daydata[1].title))
a.img_title1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,a.daydata[1].des_top))
end
_B(_M,"closeItems",4346,"updateReward",2,"updateDay",2)
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_move"]=function()a:listMove()end
b["Button_move1"]=function()a:listMove(1)end
b["Button_29"]=function()
local b=function(b)a:received(b)end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.rewards,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a._proxy:receiveReward(a._proxy.itemChoose.id,b,a.rewards)
end
end
return b
end
function onChooseCall(a,b)
local c=b.data
local d=c.index
local e=function(b)a:received(b)end
Logger.showInfo("onChooseCall--%s--%s",a.rewards[d],a.rewards)
a._proxy:receiveReward(a._proxy.itemChoose.id,e,{a.rewards[d]},d)
end
function listMove(a,b)
if b==1 then
a._listViewAdapter_day:jumpToIndex(1)
a.btn_left:setVisible(false)
a.btn_right:setVisible(true)
else
a._listViewAdapter_day:jumpToIndex(7)
a.btn_left:setVisible(true)
a.btn_right:setVisible(false)
end
end
function received(a,b)
Logger.showInfo("self.rewards[id]--%s",b)
g.rewardManager:addRewardsByFixTb(b,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
a:updateLayer()
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_29"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_move"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_move1"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
return b
end
function getName(a)return g.panelNameConst.actReturnPanel end
function initTimer(a)
a.tfd_time:setText(lang("act_star_daojishi")..string.format("%s",g.timeUtil:getDayTimeStringBySecond(a.sec)))
if not a._cd_timer then
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cdTimerClose()end,a.sec,nil,nil,0)
end
end
function cdTimeUpdate(a)
a.tfd_time:setText(lang("act_star_daojishi")..string.format("%s",g.timeUtil:getDayTimeStringBySecond(a.sec)))
a.sec=a.sec-1
end
_B(_M,"cdTimerClose",143)
function blackBg(a)
a.lay_bg=CCLayerColor:create(ccc4(0,0,0,0.6*225),g.config.designSize.width+1500,g.config.designSize.height+1000)
a.lay_bg:setColor(ccc3(0,0,0))
a.lay_bg:setPosition(ccp(-1500,-1000))
a.lay_bg:setAnchorPoint(ccp(0,0))
a.panel:addNode(a.lay_bg)
a.lay_bg:setZOrder(-1)
end
function dispose(a)
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a.armature:dispose()
a:removeNoter()
a:removeBindable()
a.panel=nil
a._proxy=nil
super.dispose(a)
end end)
_R("game/modules/activityReturn/ActReturnProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
_ins=nil
itemChoose=nil
_B(_M,"ins",951,"ctor",1205)
function toString()return"ActReturnProxy"end
function essentialData(a)return{g.mainData.actReturnData}end
function enterActReturn(a)
if g.mainData.actReturnData:isopen()==true then
g.moduleManager.open(g.panelNameConst.actReturnPanel)
else
if g.mainData.actReturnData:isshow()==true then
local b,c=g.mainData.actReturnData:isshow()
local d=g.timeUtil:getDateByTime(c)
g.alertSuspend:showAlert(d.month..lang("qw_30")..d.day..lang("qw_31"))
end
end
end
function getRewardByDay(a,b)return g.mainData.actReturnData:getGift(b)end
function receiveReward(a,b,c,d,e)
if g.mainData.actReturnData:isopen()==false then
g.alertSuspend:showAlert(lang("shen_118"))
return
end
local f=function(e,f)a:onReceiveReward(e,f,data,c,d,b)end
if e==nil then
g.network:sendMsg(g.netConst.CS_ACTIVITY_RETURN_RECEIVE,f,{b})
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_RETURN_RECEIVE,f,{b,e-1})
end
end
function onReceiveReward(a,b,c,d,e,f,h)
Logger.showInfo("onReceiveReward--%s",b)
if b.ret=="ok"then
g.mainData.actReturnData:receive(h)
if e then e(f)end
end
end end)
_R("game/modules/activityReturn/EnActReturnProxy",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ins",951)
function enter(a)
ActReturnProxy=require("game.modules.activityReturn.ActReturnProxy")
ActReturnProxy:ins():checkDataAvialable(function(...)ActReturnProxy:ins():enterActReturn()end)
end end)
_R("game/modules/activityReturn/cell/ActReturnDayCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActReturnProxy=_RM"activityReturn.ActReturnProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActReturnProxy:ins()
a.items={}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_festival_return_cell")
a:addChild(a.panel)
a.img_return=a.panel:getUIByName("Image_1")
a.tfd_day=a.panel:getUIByName("Label_top")
a.tfd_des=a.panel:getUIByName("Label_bottom")
a.img_light=a.panel:getUIByName("Image_light")
a.img_received=a.panel:getUIByName("Image_yilingqu")
g.util.addLabelStrokeHex(a.tfd_des,"000000")
g.util.addLabelStrokeHex(a.tfd_day,"000000")
a.proxy.itemChoose.currentSelected=nil
a.img_return:setTouchEnabled(true)
a:regNode(a.img_return)
end
function regNode(a,b,c)
local d=function(b,c)
if c==TOUCH_EVENT_BEGAN then
elseif c==TOUCH_EVENT_ENDED then
Logger.showInfo("TOUCH_EVENT_ENDED---")
if a._isSelect==false then
if a.proxy.itemChoose.currentSelected~=nil then
a.proxy.itemChoose.currentSelected:cancleSelect()
end
a.proxy.itemChoose.currentSelected=a
Logger.showInfo("self.proxy.itemChoose.id--%s",a.data.id)
a.proxy.itemChoose.id=a.data.id
a._isSelect=true
a:updateLight()
sendNotification(g.noteConst.ACT_RETURN_CHOOSE_DAY)
else
return
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
end
b:addTouchEventListener(d)
end
function cancleSelect(a)
a._isSelect=false
a.img_light:setVisible(false)
a.proxy.itemChoose.currentSelected=nil
end
_B(_M,"createTabSound",1945)
function setData(a,b)
a._isSelect=a.proxy.itemChoose.id==b.id
a.data=b
a.tfd_des:setText(a.data.des_login)
a.tfd_day:setText(a.data.day)
a.img_return:loadTexture(string.format("%sactivity/%s.png",g.resPathConst.UiSource,a.data.show))
if b.state==-1 then
a:gary(0)
a.img_received:setVisible(true)
elseif b.state==0 then
a:gary(1)
a.img_received:setVisible(false)
else
a:gary(0)
a.img_received:setVisible(false)
end
a:updateLight()
end
function gary(a,b)g.util:shader(a.panel,b,true)end
function updateLight(a)a.img_light:setVisible(a._isSelect)end
function dispose(a)
a.panel=nil
a._isSelect=nil
a.proxy.itemChoose.currentSelected=nil
super.dispose(a)
end end)
_R("game/modules/activityReturn/cell/ActReturnDropItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",212) end)
