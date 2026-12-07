local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/activity/actGrowUp/ActivityGrowUpItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityGrowUpCell=_RM"activity.actGrowUp.ActivityGrowUpCell"
ActivityGrowUpProxy=_RM"activity.actGrowUp.ActivityGrowUpProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityGrowUpProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initlayout()
a:initList()
a:refreshList()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_levelGift")
a:addChild(a.panel)
a.ListView_rewardList=a.panel:getUIByName("ListView_reward")
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActivityGrowUpCell,166,5,1,166,0)
end
_B(_M,"resetItem",604)
function getListData(a)
local b=g.databaseManager.activityGrowUpReader:getAllIds()
local c={}
local d=function()a:refreshList()end
for e,f in ipairs(b)do
local h=g.databaseManager.activityGrowUpReader:getRowById(f)
if g.mainData.userdata.level>=h["open_lv"]then
h.cbFn=d
h.isGet=a.proxy:checkIsGetByLv(h["lv"])
table.insert(c,h)
end
end
a:sortByGet(c)
return c
end
_B(_M,"sortByGet",6286,"refreshList",1804,"dispose",2078) end)
_R("game/modules/activity/actGrowUp/ActivityGrowUpProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function toString()return"ActivityGrowUpProxy"end
function essentialData(a)return{g.mainData.actGrowUpData}end
function getGrowUpData(a)return g.mainData.actGrowUpData.growUpData end
function make(a,b,c)
local d=function(d,e)a:onMake(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_GROW_UP_MAKE,d,{b})
end
function onMake(a,b,c,d,e)
local f=a:getGrowUpData()
table.insert(f,d)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_2]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_2)
if e then
e()
end
end
function checkIsGetByLv(a,b)
local c=a:getGrowUpData()
for d=1,#c do
if b==c[d]then
return true
end
end
return false
end end)
_R("game/modules/activity/actGrowth/ActivityGrowthGoldCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityGrowthProxy=_RM"activity.actGrowth.ActivityGrowthProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActivityGrowthProxy:ins()
a.items={}
a:initIcon()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_levelGiftCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_3=a.panel:getUIByName("Label_3")
a.label_4=a.panel:getUIByName("Label_4")
a.Panel_level=a.panel:getUIByName("Panel_level")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.lvImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.lvImg:setPosition(ccp(1,0))
a.lvImg:setAnchorPoint(CCPoint(0.5,0.5));
a.lvImg:setScale(0.8)
a.Panel_level:addChild(a.lvImg)
end
function getReward(a)
if a.proxy:isBuy()then
if g.util:checkBagsFullByRewards(a.reward)then
return
end
a.proxy:receiveGold(a.id,function()a:setBtnState()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
g.rewardManager:addRewardsByFixTb(a.reward,false)end)
else
g.alertSuspend:showAlert(lang("activity_actGrowth_1"))
end
end
function initIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(796,60))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function setData(a,b)
a.id=b["id"]
a.need_level=b["need_level"]
a.lvImg:setText(a.need_level)
a.reward=b["reward"]
a:closeItems()
for c=1,#a.reward do
local d=g.priceIconFactory:createIconByTable(a.reward[c],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(d)
local e=30+(100*(c-1))
d:setPosition(ccp(e,13))
a.items[c]=d
end
a:setBtnState()
end
_B(_M,"closeItems",4346)
function setBtnState(a)
if a.proxy:isBuy()==false then
a.Button_recieve:setTouchEnabled(false)
g.util:shader(a.Button_recieve,1,true)
return
end
local b=a.proxy:getGoldList()
if b and 1==b[tostring(a.id)]then
a.Button_recieve:setVisible(false)
g.util:shader(a.Button_recieve,1,true)
a.icon:setVisible(true)
return
end
a.icon:setVisible(false)
a.Button_recieve:setVisible(true)
local c=g.mainData.userdata.level
if a.need_level>c then
a.Button_recieve:setTouchEnabled(false)
g.util:shader(a.Button_recieve,1,true)
else
a.Button_recieve:setTouchEnabled(true)
g.util:shader(a.Button_recieve,0,true)
end
end
_B(_M,"dispose",965) end)
_R("game/modules/activity/actGrowth/ActivityGrowthItem",function()return function(...)
module(...,seeall("game.modules.activity.item.ActivityCommonItem"),package.seeall)ActivityGrowthProxy=require("game.modules.activity.actGrowth.ActivityGrowthProxy")
ActivityGrowthGoldCell=require("game.modules.activity.actGrowth.ActivityGrowthGoldCell")
function ctor(self,actId)super.ctor(self,actId)self.tabIndex=1 self.item=nil self.goldListDatas=nil self.benefitListDatas=nil
self.proxy=ActivityGrowthProxy:ins()self.proxy:checkDataAvialable(function(...)self:dataReady()end)end
function dataReady(self)if self._disposed or tolua.isnull(self)then return end self:initlayout()self:initList()
self:setData()self:addNoter()end
function addNoter(self)regNotification(g.netConst.CS_ACTIVITY_GROWTH_RECEIVE_REWARD,self.refreshList,self)
end function removeNoter(self)removeNotification(g.netConst.CS_ACTIVITY_GROWTH_RECEIVE_REWARD,self)end
function initlayout(self)self.panel=g.baseJsonUI:new("UI_activity_grow")self:addChild(self.panel)self.panel:addEvent(self:createTabEvent())
self.panel:addTouchBeginSoundMap(self:createTabSound())self.ListView_rewardList=self.panel:getUIByName("ListView_reward")
self.button_buy=self.panel:getUIByName("Button_buy")self.listView_reward=self.panel:getUIByName("ListView_reward")
self.label_13=self.panel:getUIByName("Label_13")self.label_18=self.panel:getUIByName("Label_18")self.panel_vip2=self.panel:getUIByName("Panel_vip2")
g.util.addLabelStroke(self.label_13,ccc3(0x5c,0x33,0x20))g.util.addLabelStroke(self.label_18,ccc3(0x5c,0x33,0x20))
self.button_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.vipImg2=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,0)
self.vipImg2:setPosition(ccp(1,0))self.vipImg2:setAnchorPoint(CCPoint(0,0));self.panel_vip2:addChild(self.vipImg2)
self.vipImg2:setText(g.mainData.userdata.vip)self.label_13:setText(string.format(lang("activity_actGrowth_2"),self.proxy:getNeedVipLevel()))
self.dbdata=self.dbdata or g.databaseManager.activityGrowthConfigReader:getRowById(1)if not self.proxy:isBuy()and self.dbdata["vip_level"]<=g.mainData.userdata.vip then
g.mainData.actGrowthData.initPoint=false end self:setRedPointTips()self:setButtonState()end
function createTabEvent(self)local tab={}tab["Button_buy"]=function(...)self:buy()end return tab end
function buy(self)if not self.proxy:isBuy()then if self.proxy:getNeedVipLevel()<=g.mainData.userdata.vip then
local price=self.proxy:buyPrice()if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,price,false)then
g.alertSuspend:showAlert(string.format(lang("activity_actGrowth_3"),self.proxy:buyPrice()-g.mainData.userdata.gold))
return end local cbFun=function()g.mainData.userdata:delGoldRecharge(price)g.tipsManager:showTextTips(lang("activity_actGrowth_4"))
self:setButtonState()self:setRedPointTips()local datas=self:getGoldListData()self._listViewAdapter:resetData(datas)
end self.proxy:buy(cbFun)else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("activity_actGrowth_5"),tip2=lang("activity_actGrowth_6")})
end end end function setButtonState(self)if self.proxy:isBuy()then self.button_buy:setTouchEnabled(false)
g.util:shader(self.button_buy,1,true)else self.button_buy:setTouchEnabled(true)g.util:shader(self.button_buy,0,true)
end end function createTabSound(self)local tab={}tab["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function initList(self)self._listViewAdapter=ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.ListView_rewardList,nil,166,5,1,740,0)
end function setRedPointTips(self)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_6]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_6)
end function setData(self)self._listViewAdapter:regCellCreater(self.cellGoldCreater,self)local datas=self:getGoldListData()
self._listViewAdapter:resetData(datas)end
function refreshList(self,note)local id=note.data local datas=self:getGoldListData()for k,v in ipairs(datas)do
if v.id==id then v["isGet"]=true end end self:sortByGet(datas)self._listViewAdapter:resetData(datas)self:setRedPointTips()
end function sortByGet(self,tab)table.sort(tab,function(target1,target2)if target1 .isGet~=target2 .isGet then
if target2 .isGet then return true end if target1 .isGet then return false end end if tonumber(target1 .id)~=tonumber(target2 .id)then
return tonumber(target1 .id)<tonumber(target2 .id)end end)end
function cellGoldCreater(self)local cell=self._listViewAdapter:getCellByCellTypeFromPool("gold")if cell~=nil then
return cell end cell=ActivityGrowthGoldCell:new()cell:setCellType("gold")return cell end
function cellBenefitCreater(self)local cell=self._listViewAdapter:getCellByCellTypeFromPool("benefit")if cell~=nil then
return cell end cell=ActivityGrowthBenefitCell:new()cell:setCellType("benefit")return cell end
function getGoldListData(self)if self.goldListDatas then return self.goldListDatas end local ids=g.databaseManager.activityGrowthGoldReader:getAllIds()
local datas={}local d=self.proxy:getGoldList()for k,v in ipairs(ids)do local data=g.databaseManager.activityGrowthGoldReader:getRowById(v)
if d[tostring(k)]==1 then data["isGet"]=true end table.insert(datas,data)end self:sortByGet(datas)self.goldListDatas=datas
return datas end function dispose(self)self._disposed=true self:removeNoter()if self._listViewAdapter then
self._listViewAdapter:dispose()self._listViewAdapter=nil end super.dispose(self)end
end end,true)
_R("game/modules/activity/actGrowth/ActivityGrowthProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getGoldList(a)
if not g.mainData.actGrowthData.growthData["va_gold"]then g.mainData.actGrowthData.growthData["va_gold"]={}end
return g.mainData.actGrowthData.growthData["va_gold"]
end
function isBuy(a)
if not g.mainData.actGrowthData.growthData then
return false
end
return g.mainData.actGrowthData.growthData["is_buy"]==1
end
function buy(a,b)
local c=function(c,d)a:onBuy(c,d,b)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_GROWTH_BUY,c)
end
function onBuy(a,b,c,d)
g.mainData.actGrowthData.growthData["is_buy"]=1
g.mainData.actGrowthData.growthData["userNum"]=b
if d then d()end
end
function receiveGold(a,b,c)
local d=1
local e=function(d,e)a:onReceiveGold(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_GROWTH_RECEIVE_REWARD,e,{d,b})
end
function onReceiveGold(a,b,c,d,e)
a:getGoldList()[tostring(d)]=1
if e then e()end
sendNotification(g.netConst.CS_ACTIVITY_GROWTH_RECEIVE_REWARD,d)
end
function getNeedVipLevel(a)
local b=g.databaseManager.activityGrowthConfigReader:getRowById(1)
return b["vip_level"]
end
function getMaxGold(a)
local b=g.databaseManager.activityGrowthConfigReader:getRowById(1)
return b["max_gold"]
end
function buyPrice(a)
return g.databaseManager.activityGrowthConfigReader:getRowById(1)["price"]
end
function getGoldSum(a)
local b=0
local c=a:getGoldList()
if c then
for d,e in pairs(c)do
local f=g.databaseManager.activityGrowthGoldReader:getRowById(tonumber(d))
b=b+f["num"]
end
end
return b
end
function essentialData(a)return{g.mainData.actGrowthData}end end)
_R("game/modules/activity/actHeroGift/ActHeroGiftComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
actHeroGiftData=g.mainData.actHeroGiftData
ActHeroGiftReportItem=_RM"activity.actHeroGift.ActHeroGiftReportItem"
ActHeroGiftHeroItem=_RM"activity.actHeroGift.ActHeroGiftHeroItem"
BaseRotateList=_RU"rotateList.BaseRotateList"
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=60
_B(_M,"createInstance",239)
function ctor(a,b,c)
super.ctor(a,b)
a.parent=c.parent
a.extendInfo=true
actHeroGiftData:enter(function(...)a:dataReady()end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT)
a:initLayout()
a:setDataToUI()
a:regNote()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_hero_gift")
a:addChild(a.panel)
a.activityTime=a.panel:getUIByName("Label_activityTime")
a.getBtn=a.panel:getUIByName("Button_get")
a.timeBar=a.panel:getUIByName("ProgressBar_time")
a.listPnl=a.panel:getUIByName("Panel_heroList")
a.arrowBtn=a.panel:getUIByName("Button_arrow")
a.reportBg=a.panel:getUIByName("Image_reportBg")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_des1"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_des2"),"000000",1)
for b=1,5 do
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_time"..b),"000000",1)
end
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_time"),"000000",1)
g.util.addLabelStrokeHex(a.activityTime,"000000",1)
a.getBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.heroesComp={}
for c=1,4 do
local d={}
d.frame=a.panel:getUIByName("Image_hero_frame"..c)
d.hero=a.panel:getUIByName("Image_hero"..c)
d.shade=a.panel:getUIByName("Image_shade"..c)
a.heroesComp[c]=d
end
local e=a.panel:getUIByName("ListView_show")
e:setTouchEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(e,ActHeroGiftReportItem,40,5,1,216,0)
a:initRotateList()
a:initExtendComp()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function initExtendComp(a)
if a.extendInfo then
a.arrowBtn:setPosition(ccp(693,307))
a.reportBg:setScaleX(1)
a.arrowBtn:setScaleY(1)
else
a.arrowBtn:setPosition(ccp(910,307))
a.reportBg:setScaleX(0)
a.arrowBtn:setScaleY(-1)
end
end
function setDataToUI(a)
local b=a.db.endTime-g.timeManager:getServerTime()
a.activityTime:setText(g.timeUtil:getDayTimeStringBySecond(b))
a.activityTimer=g.timerManager:addTimer(1,a.normalTimerCb,nil,b,a)
a.activityLessTime=b
a:resetReportListData()
a:resetHeroData()
end
function normalTimerCb(a)
a.activityLessTime=a.activityLessTime-1
a.activityTime:setText(g.timeUtil:getDayTimeStringBySecond(a.activityLessTime))
end
function resetReportListData(a)
a.reportLVA:resetData(actHeroGiftData.receiveList)
a.reportLVA:scrollToPercent(100,0.4)
end
function resetHeroData(a)
local b=false
for c=1,4 do
local d=a.heroesComp[c]
local e=a.db:getRowById(c)
if c==actHeroGiftData.stateId-1 then
d.frame:setVisible(false)
d.hero:loadTexture(string.format("gameImage/icon/%s.png",e["resource_2"]))
d.hero:ignoreContentAdaptWithSize(true)
d.shade:setVisible(false)
a.heroLVA:jumpToIndex(c)
a.heroLVA:getCellByIndex(c):playDialogMotion()
a.heroLVA:getCellByIndex((c-1-1)%4+1):stopDialogMotion()
if actHeroGiftData:getGottenRewardById(c)then
a.getBtn:setTitleText(lang("translate_1395"))
g.util:shader(a.getBtn,1,true)
a.getBtn:setTouchEnabled(false)
else
a.getBtn:setTitleText(string.format(lang("translate_1396"),e.hero_name))
g.util:shader(a.getBtn,0,true)
a.getBtn:setTouchEnabled(true)
end
b=true
else
d.frame:setVisible(true)
d.hero:loadTexture(string.format("gameImage/icon/%s.png",e["resource_1"]))
d.hero:ignoreContentAdaptWithSize(false)
d.shade:setVisible(true)
end
end
a.timeBar:setPercent((actHeroGiftData.stateId-1)*25-12.5)
if not b then
a.getBtn:setTitleText(string.format(lang("translate_1397")))
g.util:shader(a.getBtn,1,true)
a.getBtn:setTouchEnabled(false)
a.heroLVA:getCellByIndex(4):stopDialogMotion()
end
end
function initRotateList(a)
local b=4
a.heroLVA=BaseRotateList:new(a.parent:getTouchPriority()+1,{200,120,300,300})
a.heroLVA:setPerspective(35)
a.listPnl:addChild(a.heroLVA)
local c={0,0}
a.heroLVA:setPosition(ccp(c[1],c[2]))
local d={0.25,1}
a.heroLVA:setScrollingScale(d[1],d[2])
a.heroLVA:setScrollingReSpeed(10)
a.heroLVA:setScrollingMoveMultipleAngle(true)
a.heroLVA:setIsCirculation(true)
a.heroLVA:setVisibleAngle(0,0,180,180)
local e={0.7,1}
a.heroLVA:setMinAndMaxAlpha(e[1],e[2])
a.heroLVA:regCb(a._moveCb,a,a._moveEndCb,a)
local f={300,95}
a.heroLVA:regUI(ActHeroGiftHeroItem,360/b,f[1],f[2])
local h={}
local i=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT)
for j=1,4 do
h[j]=i:getRowById(j)
end
a.heroLVA:resetData(h)
end
function regNote(a)
regNotification(g.noteConst.ACTIVITY_HEROGIFT_RECEIVE_REPORT,a.resetReportListData,a)
regNotification(g.noteConst.ACTIVITY_HEROGIFT_STATE_CHANGE,a.resetHeroData,a)
end
function removeNote(a)
removeNotification(g.noteConst.ACTIVITY_HEROGIFT_RECEIVE_REPORT,a)
removeNotification(g.noteConst.ACTIVITY_HEROGIFT_STATE_CHANGE,a)
end
function createTabEvent(a)
local b={}
b["Button_reward_preview"]=
function()
g.moduleManager.open(g.panelNameConst.actHeroGiftPreviewPanel)
end
b["Button_get"]=
function()
local b=function(...)
local b=a.db:getRowById(actHeroGiftData.stateId-1)
a.getBtn:setTitleText(lang("translate_1395"))
g.util:shader(a.getBtn,1,true)
a.getBtn:setTouchEnabled(false)
end
actHeroGiftData:receiveGift(b)
end
b["Button_arrow"]=
function()
a:extendInfoHandler()
end
return b
end
function createTabSound(a)
local b={}
b["Button_reward_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_arrow"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function extendInfoHandler(a)
if a.extendInfo then
a.reportBg:runAction(CCScaleTo:create(20/FrameRate,0,1))
a.arrowBtn:runAction(CCMoveBy:create(20/FrameRate,ccp(217,0)))
a.arrowBtn:setTouchEnabled(false)
a.arrowBtn:setScaleY(-1)
local b=function(...)
a.arrowBtn:setTouchEnabled(true)
end
UIEffectUtil:delayDoCallback(a.arrowBtn,20,b)
a.extendInfo=false
else
a.reportBg:runAction(CCScaleTo:create(20/FrameRate,1,1))
a.arrowBtn:runAction(CCMoveBy:create(20/FrameRate,ccp(-217,0)))
a.arrowBtn:setTouchEnabled(false)
a.arrowBtn:setScaleY(1)
local c=function(...)
a.arrowBtn:setTouchEnabled(true)
end
UIEffectUtil:delayDoCallback(a.arrowBtn,20,c)
a.extendInfo=true
end
end
function dispose(a)
a.heroLVA:dispose()
actHeroGiftData:leave()
a:removeNote()
if a.activityTimer then
g.timerManager:removeTimer(a.activityTimer)
a.activityTimer=nil
end
a.reportLVA:dispose()
super.dispose(a)
end end)
_R("game/modules/activity/actHeroGift/ActHeroGiftHeroItem",function(...) module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a.armature=nil
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_hero_gift_hero_item")
a:addChild(a.panel)
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.dialogImg=a.panel:getUIByName("Image_dialog")
a.dialogLab=a.panel:getUIByName("Label_dialog")
a.dialogImg:setScale(0)
end
function setData(a,b,c)
super.setData(a,b,c)
a.dialogLab:setText(string.format(lang("translate_1394"),b.hero_name))
a.armature=g.spineSpriteManager:getLihuiSprite(b.spine_lh)
a.heroPnl:addChild(a.armature)
a.armature:setScale(0.8)
end
function playDialogMotion(a)
local b=CCArray:create()
b:addObject(CCScaleTo:create(0.5,1))
b:addObject(CCDelayTime:create(8))
b:addObject(CCScaleTo:create(0.5,0))
b:addObject(CCDelayTime:create(2))
a.dialogImg:runAction(CCRepeatForever:create(CCSequence:create(b)))
end
function stopDialogMotion(a)a.dialogImg:stopAllActions()a.dialogImg:setScale(0)end
_B(_M,"clearData",222)
function dispose(a)a.armature:dispose()super.dispose(a)end end)
_R("game/modules/activity/actHeroGift/ActHeroGiftPreviewItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a.panel=Layout:create()
a.panel:setSize(CCSize(128,128))
a:addChild(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.panel:addChild(d)
d:setPosition(ccp(14,14))
a.itemIcon=d
end
_B(_M,"clearData",3079,"dispose",224) end)
_R("game/modules/activity/actHeroGift/ActHeroGiftPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActHeroGiftPreviewItem=_RM"activity.actHeroGift.ActHeroGiftPreviewItem"
actHeroGiftData=g.mainData.actHeroGiftData
_B(_M,"ctor",2790)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_activity_hero_gift_reward_preview")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_show")
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLVA:regUI(b,ActHeroGiftPreviewItem,128,0,4,128,0)
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT)
local d=c:getRowById(1).reward_preview
a.showLVA:resetData(d)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.actHeroGiftPreviewPanel end
_B(_M,"clear",2255) end)
_R("game/modules/activity/actHeroGift/ActHeroGiftReportItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a.panel=Layout:create()
a.panel:setSize(CCSize(216,40))
a:addChild(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b.va_log
local e=g.richTextConst
local f=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT):getRowById(d.idx)
local h={}
local i
i={
type=e.TYPE_NORMAL_TEXT,
text=d.uname,
color=ccc3(g.qualityColourConst.getColourByQualityId(d.quality))
}
table.insert(h,i)
i={
type=e.TYPE_NORMAL_TEXT,
text=lang("translate_263")
}
table.insert(h,i)
i={
type=e.TYPE_NORMAL_TEXT,
text=f.hero_name,
color=ccc3(g.qualityColourConst.getColourByQualityId(f.quality))
}
table.insert(h,i)
i={
type=e.TYPE_NORMAL_TEXT,
text=lang("translate_1393")
}
table.insert(h,i)
i={
type=e.TYPE_NORMAL_TEXT,
text=string.format("%sX%d",g.priceIconFactory:getNameByTable({d.reward[1],d.reward[2]}),d.reward[3]),
color=ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(d.reward[1],d.reward[2])))
}
table.insert(h,i)
local j={fontSize=18,color=color,isStroke=false,StrokeColor=strokeColor,StrokeSize=1}
local k=g.richTextUtil:createRichTextFromTable(h,CCSize(216,40),j)
k:setAnchorPoint(ccp(0,0))
a.panel:addChild(k)
a.richText=k
end
function clearData(a)
if a.richText then
a.richText:removeFromParentAndCleanup(true)
a.richText=nil
end
super.clearData(a)
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardPreviewCell2=_RM"activity.actHeroesTreasure.ActHeroesTreasureChooseItem"
_B(_M,"ctor",2186)
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_rewardchoose_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._label_floor=a._panel:getUIByName("Label_round")
a._listView=a._panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,100,5,1,50,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
end
_B(_M,"_cellCreater",4090,"setData",7056,"dispose",2941) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureChooseCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardPreviewCell2=_RM"activity.actHeroesTreasure.ActHeroesTreasureChooseItem2"
_B(_M,"ctor",2186)
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_chooseitem_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._label_floor=a._panel:getUIByName("Label_round")
a._listView=a._panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,100,5,1,50,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
end
_B(_M,"_cellCreater",4090,"setData",7056,"dispose",2941) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
REC_STATE={
NOT_ACH=1,
CAN_REC=2,
HAS_REC=3,
}
_B(_M,"ctor",1407,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_heroesTreasure_item_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._clickPanel=a.panel:getUIByName("Panel_1")
a._image_item=a.panel:getUIByName("Image_item")
a._image_item:setVisible(false)
a._label_num=a.panel:getUIByName("Label_item_num")
a._label_num:setVisible(false)
a._image_zhezhao=a.panel:getUIByName("Image_zhezhao")
a._image_zhezhao:setVisible(false)
a._image_duigou=a.panel:getUIByName("Image_duigou")
a._image_duigou:setVisible(false)
a._panel_item=a.panel:getUIByName("Panel_item")
a._image_di=a.panel:getUIByName("Image_itemdi")
a._image_di:setVisible(false)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",2319)
function updateView(a)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory:createIconByTable(a.data,a.data.boxSize or g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._panel_item:addChild(a.itemIcon)
a._image_zhezhao:setVisible(a.data.layerNum~=g.mainData.actHeroesTreasureData._curIndex)
a._image_duigou:setVisible(false)
end
_B(_M,"createTabSound",2004)
function createEventTable(a)
local b={}
b["Panel_item"]=function(...)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureChooseItem2",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
TemplateItem=_RS"item.TemplateItem"
REC_STATE={
NOT_ACH=1,
CAN_REC=2,
HAS_REC=3,
}
_B(_M,"ctor",1407,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_heroesTreasure_itemchoose_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._image_item=a.panel:getUIByName("Image_icon")
a._Label_name=a.panel:getUIByName("Label_item_name")
a._image_choose=a.panel:getUIByName("Image_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",2319)
function updateView(a)
local b=TemplateItem:new(a.data[2])
a._Label_name:setText(b.dbItem.name)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory:createIconByTable(a.data,a.data.boxSize or g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._image_item:addChild(a.itemIcon)
a._image_choose:setVisible(false)
if a.data.layerNum==g.mainData.actHeroesTreasureData._curIndex then
if g.mainData.actHeroesTreasureData._aimTmpRewardIndex>0 then
if a.data.itemIndex==g.mainData.actHeroesTreasureData._aimTmpRewardIndex then
a._image_choose:setVisible(true)
end
elseif a.data.itemIndex==g.mainData.actHeroesTreasureData._aimRewardIndex then
a._image_choose:setVisible(true)
end
end
end
function createTabSound(a)
local b={}
b["Image_chooseBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Image_chooseBg"]=function(...)
if a.data.layerNum==g.mainData.actHeroesTreasureData._curIndex then
g.mainData.actHeroesTreasureData:setTmpAimReward(a.data.itemIndex)
sendNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_SELECT,a.data)
if type(a.data.chooseHandle)=="function"then
a.data.chooseHandle()
end
end
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardPreviewCell=_RM"activity.actHeroesTreasure.ActHeroesTreasureChooseCell"
RewardPreviewCell2=_RM"activity.actHeroesTreasure.ActHeroesTreasureChooseCell2"
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
TemplateItem=_RS"item.TemplateItem"
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=ActHeroesTreasureProxy:ins()
a:initLayout(c)
a:_initData(c)
a:addNoter()
a:setOutSideClose(true)
end
function getName(a)return g.panelNameConst.actHeroesTreasureChoosePanel end
function addNoter(a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_SELECT,a.updateAimReward,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_SELECT,a)
end
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_supreward")
a:addWidget(a._panel)
a._title=a._panel:getUIByName("Label_title")
a._title:setText(lang("ui_236"))
a._image_icon=a._panel:getUIByName("Image_icon")
a._item_name=a._panel:getUIByName("Label_item_name")
a._icon=a:_creatIconPlus()
a._image_icon:addChild(a._icon)
a._label_floorNum=a._panel:getUIByName("Label_floor_num")
a._label_floorNum:setText(lang("translate_3454")..g.mainData.actHeroesTreasureData._curIndex)
a._listView=a._panel:getUIByName("ListView_show")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatIconPlus",5158)
function _initData(a)
g.mainData.actHeroesTreasureData:setTmpAimReward(0)
local b=clone(g.mainData.actHeroesTreasureData._allSpecialReward,true)
a:updateListView(b)
a:updateAimReward()
end
function updateListView(a,b)
a:removeItem()
a._curSizeHeight=0
a._totalSizeHeight=0
for c,d in pairs(b)do
if d.layerNum==g.mainData.actHeroesTreasureData._curIndex then
a.FloorSpecialReward[d.layerNum]=RewardPreviewCell2:new()
a.FloorSpecialReward[d.layerNum]:setData(d)
a._listView:pushBackCustomItem(a.FloorSpecialReward[d.layerNum])
a._totalSizeHeight=a._totalSizeHeight+a.FloorSpecialReward[d.layerNum]:getSize().height+17
else
a.FloorSpecialReward[d.layerNum]=RewardPreviewCell:new()
a.FloorSpecialReward[d.layerNum]:setData(d)
a._listView:pushBackCustomItem(a.FloorSpecialReward[d.layerNum])
if d.layerNum<g.mainData.actHeroesTreasureData._curIndex then
a._curSizeHeight=a._curSizeHeight+a.FloorSpecialReward[d.layerNum]:getSize().height+17
end
a._totalSizeHeight=a._totalSizeHeight+a.FloorSpecialReward[d.layerNum]:getSize().height+17
end
end
local e=a._listView:getInnerContainerSize()
a._listView:setInnerContainerSize(CCSize(480,a._totalSizeHeight))
a._listView:jumpToPercentVertical(a._curSizeHeight/a._totalSizeHeight*100)
end
function removeItem(a)
if a._listView then
a._listView:removeAllItems()
a.FloorSpecialReward={}
end
end
function updateAimReward(a,b)
if a._aimRewardItem then
a._aimRewardItem:removeFromParentAndCleanup(true)
a._aimRewardItem=nil
end
local c={}
if not g.util:tableIsNil(b)and not g.util:tableIsNil(b.data)then
c=b.data
a._aimRewardData=c
else
c=g.mainData.actHeroesTreasureData:getAimReward()
end
if not g.util:tableIsNil(c)then
a._aimRewardItem=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._image_icon:addChild(a._aimRewardItem)
a._icon:setVisible(false)
local d=TemplateItem:new(c[2])
a._item_name:setText(d.dbItem.name)
a._item_name:setVisible(true)
else
a._icon:setVisible(true)
a._item_name:setVisible(false)
end
end
_B(_M,"createTabSound",1933)
function createEventTable(a)
local b={}
b["Button_confirm"]=function()
if not g.util:tableIsNil(a._aimRewardData)then
a.proxy:chooseAimItem(a._aimRewardData.itemIndex)
end
a:close()
end
return b
end
_B(_M,"dispose",1682) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureCostSurePanel",function(...) module(...,_SU"BasePanel",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
_B(_M,"ctor",5182)
function getName(a)return g.panelNameConst.actHeroesTreasureCostSurePanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_open")
a:addWidget(a._panel)
a._image_choose1=a._panel:getUIByName("Image_choose1")
a._image_gou1=a._panel:getUIByName("Image_gou1")
a._label_choose1=a._panel:getUIByName("Label_choose1")
a._image_choose2=a._panel:getUIByName("Image_choose2")
a._image_gou2=a._panel:getUIByName("Image_gou2")
a._label_choose2=a._panel:getUIByName("Label_choose2")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:updateView()
end
function _initData(a,b)a._data=b end
function checkBoxHandle(a,b)
if b==1 then
if a._choose2 then
a._costType=1
a._choose1=true
a._choose2=false
a._image_gou1:setVisible(true)
a._image_gou2:setVisible(false)
end
else
if a._choose1 then
a._costType=2
a._choose1=false
a._choose2=true
a._image_gou1:setVisible(false)
a._image_gou2:setVisible(true)
end
end
end
function updateView(a)
local b=a._proxy:checkRes(true)
a._image_gou1:setVisible(b==1)
a._image_gou2:setVisible(b==2 or b==3 or b==4)
a._choose1=b==1
a._choose2=b==2 or b==3 or b==4
a._costType=b
local c=g.mainData.actHeroesTreasureData:getHeroesTreasureData()
local d=g.mainData.bagData:getNumByTempId(c[2])
a._label_choose1:setText(string.format(lang("translate_3446"),math.floor(d/c[3])))
a._label_choose2:setText(string.format(lang("translate_3447"),g.mainData.actHeroesTreasureData._maxGoldCostNum-g.mainData.actHeroesTreasureData._goldCostNum))
end
function createTabSound(a)
local b={}
b["Image_choose1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_choose2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yes"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Image_choose1"]=function()
a:checkBoxHandle(1)
end
b["Image_choose2"]=function()
a:checkBoxHandle(2)
end
b["Button_cancel"]=function()
a:close()
end
b["Button_yes"]=function()
local b=g.mainData.actHeroesTreasureData._goldCostNum<g.mainData.actHeroesTreasureData._maxGoldCostNum
if not b and a._costType==2 then
g.alertSuspend:showAlert(lang("translate_3448"))
a:close()
return
end
if a._costType==4 then
g.alertSuspend:showAlert(lang("translate_3448"))
a:close()
return
end
if a._costType==3 then
local c={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)
a:close()
return
end
if a._data.boxIndex and a._data.boxIndex==0 and a._data.isAuto then
local d=g.mainData.actHeroesTreasureData:getHeroesTreasureData()
local e=g.mainData.bagData:getNumByTempId(d[2])
if a._costType==1 then
if d[3]<=e then
a._proxy:butMultiHandle(a._costType)
else
g.alertSuspend:showAlert(lang("translate_3449"))
end
else
local f=g.mainData.actHeroesTreasureData:getGoldCostList()
local h=f[g.mainData.actHeroesTreasureData._goldCostNum+1<g.mainData.actHeroesTreasureData._maxGoldCostNum and g.mainData.actHeroesTreasureData._goldCostNum+1 or g.mainData.actHeroesTreasureData._maxGoldCostNum]
local i=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,h)
local j=g.mainData.actHeroesTreasureData._goldCostNum<g.mainData.actHeroesTreasureData._maxGoldCostNum
if i and j then
a._proxy:butMultiHandle(a._costType)
else
if not j then
g.alertSuspend:showAlert(lang("translate_3448"))
else
if not i then
local k={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,k)
end
end
end
end
else
a._proxy:buyOneHandle({boxIndex=a._data.boxIndex,costType=a._costType})
end
a:close()
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
REC_STATE={
NOT_ACH=1,
CAN_REC=2,
HAS_REC=3,
}
function ctor(a)
a.proxy=ActHeroesTreasureProxy:ins()
a._curType=2
a:initLayout()
end
_B(_M,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_heroesTreasure_item_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._clickPanel=a.panel:getUIByName("Panel_1")
a._image_item=a.panel:getUIByName("Image_item")
a._label_num=a.panel:getUIByName("Label_item_num")
a._label_num:setVisible(false)
a._image_zhezhao=a.panel:getUIByName("Image_zhezhao")
a._image_zhezhao:setVisible(false)
a._image_duigou=a.panel:getUIByName("Image_duigou")
a._image_duigou:setVisible(false)
a._image_di=a.panel:getUIByName("Image_itemdi")
a._image_di:setVisible(false)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setBoxIndex(a,b)a._boxIndex=b end
function setData(a,b,c)
a.index=c
a.data=b
a._curType=b.boxType or 2
a._image_item:setVisible(b.recState==REC_STATE.NOT_ACH and a._curType==1)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a._label_num:setVisible(false)
a._image_zhezhao:setVisible(false)
a._image_duigou:setVisible(false)
a._image_di:setVisible(false)
if a._curType==1 then
if b.recState==REC_STATE.HAS_REC then
a.itemIcon=g.priceIconFactory:createIconByTable(b.itemData,b.boxSize or g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a.itemIcon:setBgVisible(false)
a.panel:addChild(a.itemIcon)
a._image_di:setVisible(true)
end
elseif a._curType==2 or a._curType==3 then
a.itemIcon=g.priceIconFactory:createIconByTable(b.itemData,b.boxSize or g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a.itemIcon:setBgVisible(a._curType==3)
a.itemIcon:setScale(a._curType==2 and 0.9 or 1)
a.panel:addChild(a.itemIcon)
a._image_di:setVisible(a._curType~=3)
end
end
_B(_M,"createTabSound",533)
function createEventTable(a)
local b={}
b["Panel_item"]=function(...)
if a._curType==2 then
return
end
if a._curType==1 then
if not g.mainData.actHeroesTreasureData._aimRewardIndex
or g.mainData.actHeroesTreasureData._aimRewardIndex==0 then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.actHeroesTreasureChoosePanel)end,
tip1=lang("translate_3443"),
tip2=lang("translate_3444"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("translate_3445")
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,b)
return
end
if g.mainData.actHeroesTreasureData._hasRecAim then
g.moduleManager.open(g.panelNameConst.actHeroesTreasureSurePanel,{boxIndex=a._boxIndex,costType=a._costType})
else
g.moduleManager.open(g.panelNameConst.actHeroesTreasureCostSurePanel,{boxIndex=a._boxIndex,isAuto=false})
end
end
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureOneKeyTips",function(...) module(...,_SU"BasePanel",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
_B(_M,"ctor",5182)
function getName(a)return g.panelNameConst.actHeroesTreasureOneKeySurePanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_tips_onekey")
a:addWidget(a._panel)
a._image_choose1=a._panel:getUIByName("Image_choose1")
a._image_duigou=a._panel:getUIByName("Image_gou1")
a._image_duigou:setVisible(false)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:updateView()
end
function _initData(a,b)a._data=b a._isShow=true end
_B(_M,"checkBoxHandle",36,"updateView",2,"createTabSound",3343)
function createEventTable(a)
local b={}
b["Image_choose1"]=function()
a._isShow=not a._isShow
a._image_duigou:setVisible(not a._isShow)
end
b["Button_cancel"]=function()
a:close()
end
b["Button_sure"]=function()
if not a._isShow then
a._proxy:setShowTips()
end
g.moduleManager.open(g.panelNameConst.actHeroesTreasureCostSurePanel,{boxIndex=0,isAuto=true})
a:close()
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasurePanel",function(...) module(...,_SU"BasePanel",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ActHeroesTreasureItem=_RM"activity.actHeroesTreasure.ActHeroesTreasureItem"
TemplateItem=_RS"item.TemplateItem"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,c)
super.ctor(a)
g.mainData.actHeroesTreasureData:resetState()
a.proxy=ActHeroesTreasureProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"loadRes",2,"removeRes",2)
function dataReady(a)
a:loadRes()
a:updateData()
a:initlayout()
a:initTimer()
a:addNoter()
end
function updateData(a)
a._gridNum=g.mainData.actHeroesTreasureData:getGridNum()
a._maxGridNum=g.mainData.actHeroesTreasureData._maxGridNum
a._curFloorNum=g.mainData.actHeroesTreasureData:getCurFloorNum()
a._coinCostItem=g.mainData.actHeroesTreasureData:getHeroesTreasureData()
a._goldCostArray=g.mainData.actHeroesTreasureData:getGoldCostList()
end
function initlayout(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,a._coinCostItem[2]}})
a:addChild(a._resourcesUI)
a.layout=g.baseJsonUI:new("UI_activity_heroesTreasure_main")
a:addWidget(a.layout)
a._button_next=a.layout:getUIByName("Button_next")
a._button_quick=a.layout:getUIByName("Button_quick_open")
a._lab_gold_cost=a.layout:getUIByName("Label_goldtime_num")
a._lab_cost=a.layout:getUIByName("Label_goldtime")
a._gold_progress_goal=a.layout:getUIByName("ProgressBar_progress")
a.Label_time=a.layout:getUIByName("Label_deadline2")
g.util.addLabelStrokeHex(a.Label_time,"9a321e")
a._panel_aimReward=a.layout:getUIByName("Panel_reward_click")
a._image_aimBg=a.layout:getUIByName("Image_itembg")
a._icon=a:_creatIconPlus()
a._image_aimBg:addChild(a._icon)
a._Label_superReward=a.layout:getUIByName("Label_super_reward")
g.util.addLabelStrokeHex(a._Label_superReward,"992424")
a._chooseRedPoint=a.layout:getUIByName("Image_supreward_red")
a._image_redpoint=a.layout:getUIByName("Image_recharge_red")
a._one_open_redPoint=a.layout:getUIByName("Image_choujiang_red")
a._panelList={}
a._boxList={}
for b=1,a._maxGridNum do
a._panelList[b]=a.layout:getUIByName("Panel_box"..b)
a._boxList[b]=ActHeroesTreasureItem:new({boxType=1,recState=1,boxIndex=b})
a._boxList[b]:setBoxIndex(b)
a._panelList[b]:addChild(a._boxList[b])
end
a._label_num=a.layout:getUIByName("Label_floor_name")
a._label_coin=a.layout:getUIByName("Label_open_num")
g.util.addLabelStrokeHex(a._label_coin,"992424")
a._label_cost=a.layout:getUIByName("Label_cost_open_num")
g.util.addLabelStrokeHex(a._label_cost,"992424")
a._imageKey=a.layout:getUIByName("Image_keyicon")
local c=TemplateItem:new(a._coinCostItem[2])
a._imageKey:loadTexture(c.small_pic)
a._imageKey:setScale(0.3)
a._label_coincost=a.layout:getUIByName("Label_open_num")
a._label_coincost:setText(a._coinCostItem[3])
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a:updateView()
end
function updateView(a)
a:updateData()
a._label_num:setText(lang("ui_71")..a._curFloorNum..lang("ranklist_tower_cell"))
a:updateBoxList(a)
a:updateAimReward()
a:updateBtnNext()
a:updateRes()
a:refreshRedPoint()
end
function updateAimReward(a)
local b=g.mainData.actHeroesTreasureData:getAimReward()
if a._aimRewardItem then
a._aimRewardItem:removeFromParentAndCleanup(true)
a._aimRewardItem=nil
end
if not g.util:tableIsNil(b)then
a._aimRewardItem=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_NONE,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._image_aimBg:addChild(a._aimRewardItem)
a._icon:setVisible(false)
else
a._icon:setVisible(true)
end
a:refreshRedPoint()
end
function updateBoxList(a)
for b=1,a._maxGridNum do
a._boxList[b]:setVisible(false)
end
for c,d in pairs(g.mainData.actHeroesTreasureData._curGridData[a._curFloorNum])do
a._boxList[d]:setVisible(true)
if g.mainData.actHeroesTreasureData._gridInfo[d..""]then
a._boxList[d]:setData({itemData=g.mainData.actHeroesTreasureData._gridInfo[d..""].info,boxType=2,recState=1,itemIndex=1,boxSize=g.priceTypeConst.TYPE_4})
else
a._boxList[d]:setData({itemData=nil,boxType=1,recState=1,itemIndex=1})
end
end
end
function updateBoxById(a,b)
if not g.util:tableIsNil(b)and not g.util:tableIsNil(b.data)then
a._boxList[b.data.boxIndex]:setData({itemData=b.data.itemData,boxType=2,recState=1,itemIndex=1,boxSize=g.priceTypeConst.TYPE_4})
a:updateBtnNext()
a:updateRes()
end
end
function updateBoxByIds(a,b)
if not g.util:tableIsNil(b)and not g.util:tableIsNil(b.data)then
for c,d in pairs(b.data)do
a._boxList[d.location]:setData({itemData=d.info,boxType=2,recState=1,itemIndex=1,boxSize=g.priceTypeConst.TYPE_4})
end
a:updateBtnNext()
a:updateRes()
end
end
function updateBtnNext(a)
local b=lang("ui_3991")
local c=0
if g.mainData.actHeroesTreasureData._curIndex==g.mainData.actHeroesTreasureData._maxFloor then
b=lang("translate_3451")
end
if not g.mainData.actHeroesTreasureData._hasRecAim then
c=1
end
a._button_next:setTitleText(b)
a._button_next:setTouchEnabled(c~=1)
g.util:shader(a._button_next,c,true)
end
function updateRes(a)
a._lab_gold_cost:setText(a._goldCostArray[g.mainData.actHeroesTreasureData._goldCostNum+1<g.mainData.actHeroesTreasureData._maxGoldCostNum and g.mainData.actHeroesTreasureData._goldCostNum+1 or g.mainData.actHeroesTreasureData._maxGoldCostNum])
a._lab_cost:setText(g.mainData.actHeroesTreasureData._goldCostNum.."/"..g.mainData.actHeroesTreasureData._maxGoldCostNum)
a._gold_progress_goal:setPercent(g.mainData.actHeroesTreasureData._goldCostNum/g.mainData.actHeroesTreasureData._maxGoldCostNum*100)
end
_B(_M,"initTimer",6243,"_lessTimerChangeFunc",4517,"_lessTimerComplete",168,"removeTime",2120)
function upToTopLayer(a)a:updateRes()end
function refreshRedPoint(a)
a._chooseRedPoint:setVisible(tonumber(g.mainData.actHeroesTreasureData._aimRewardIndex)<=0)
local b=g.mainData.actHeroesTreasureData:checkTaskRed()
if not b then
b=g.mainData.actHeroesTreasureData:checkRechargeRed()
end
a._image_redpoint:setVisible(b)
local c=g.mainData.actHeroesTreasureData:checkCoinRed()
a._one_open_redPoint:setVisible(c)
end
_B(_M,"_creatIconPlus",5158)
function addNoter(a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH,a.updateAimReward,a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_ALL_REFRESH,a.updateView,a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_BOX,a.updateBoxById,a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_BOXES,a.updateBoxByIds,a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_RED,a.refreshRedPoint,a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_TASK,a.refreshRedPoint,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshRedPoint,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH,a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_ALL_REFRESH,a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_BOX,a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_BOXES,a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_RED,a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_TASK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"createTabSound",533)
function createEventTable(a)
local b={}
b["Button_back"]=function()
a:close()
end
b["Panel_reward_click"]=function()
g.moduleManager.open(g.panelNameConst.actHeroesTreasureChoosePanel)
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,101)
end
b["Button_yulan"]=function()
g.moduleManager.open(g.panelNameConst.actHeroesTreasurePrePanel)
end
b["Button_next"]=function()
if g.mainData.actHeroesTreasureData._curIndex>=g.mainData.actHeroesTreasureData._maxFloor then
a.proxy:resetFloorHandle()
else
a.proxy:goNextHandle()
end
end
b["Button_quick_open"]=function()
if not g.mainData.actHeroesTreasureData._aimRewardIndex
or g.mainData.actHeroesTreasureData._aimRewardIndex==0 then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.actHeroesTreasureChoosePanel)end,
tip1=lang("translate_3443"),
tip2=lang("translate_3444"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("translate_3445")
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,b)
return
end
local c=a.proxy:getShowTips()
if g.mainData.actHeroesTreasureData._hasRecAim then
g.alertSuspend:showAlert(lang("translate_3452"))
else
if c then
g.moduleManager.open(g.panelNameConst.actHeroesTreasureOneKeySurePanel)
else
g.moduleManager.open(g.panelNameConst.actHeroesTreasureCostSurePanel,{boxIndex=0,isAuto=true})
end
end
end
b["Button_recharge"]=function()
g.moduleManager.open(g.panelNameConst.actHeroesTreasureTaskPanel)
end
return b
end
function getName(a)return g.panelNameConst.actHeroesTreasurePanel end
_B(_M,"removeResourcesUI",2118)
function dispose(a)
a:removeTime()
a:removeResourcesUI()
a:removeNoter()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasurePreRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
DropItemCell=_RM"copy.common.DropItemCell"
_B(_M,"ctor",2186)
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_reward_cell")
a:addChild(a._panel)
a._label_floor=a._panel:getUIByName("Label_round")
a._listView=a._panel:getUIByName("ListView_reward")
end
function setData(a,b,c)
a.index=c
a.data=b
a._label_floor:setText(lang("ui_71")..a.data.layerNum..lang("ranklist_tower_cell"))
a:udateListView()
end
function udateListView(a)
a:removeItem()
local b=Layout:create()
local c=10
for d,e in ipairs(a.data.itemData)do
local f=DropItemCell:new()
f:setData(e)
b:addChild(f)
local g=5+((80+c)*(d-1))
f:setPosition(ccp(g,5))
f:setScale(0.8)
end
b:setSize(CCSizeMake(10+((110+c)*#a.data.itemData)-c,110))
a._listView:pushBackCustomItem(b)
end
_B(_M,"removeItem",1300,"dispose",987) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasurePreRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardPreviewCell=_RM"activity.actHeroesTreasure.ActHeroesTreasurePreRewardCell"
_B(_M,"ctor",3755)
function getName(a)return g.panelNameConst.actHeroesTreasurePrePanel end
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_reward")
a:addWidget(a._panel)
a._listView=a._panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,150,0,1,0,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
end
_B(_M,"_cellCreater",4089)
function _initData(a)
local b=g.mainData.actHeroesTreasureData:getMergeNormalReward()
a._listViewAdapter:resetData(b)
local c=g.mainData.actHeroesTreasureData._curIndex-1
local d=(c+c*0.14)/g.mainData.actHeroesTreasureData._maxFloor*100
a._listViewAdapter:scrollToPercent(d,0.2,false)
end
_B(_M,"dispose",2941) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1014)
function essentialData(a)return{g.mainData.actHeroesTreasureData}end
_B(_M,"_moduleRequestMethodName",2,"parseData",36)
function initData(a)a._allNormalReward=g.mainData.actHeroesTreasureData:getNormalReward()a._allSpecialReward=g.mainData.actHeroesTreasureData:getAimReward()a._heroesTreasureCoinCostData=g.mainData.actHeroesTreasureData:getHeroesTreasureData()a._heroesTreasureCostId=a._heroesTreasureCoinCostData[1]a._heroesTreasureCostNum=a._heroesTreasureCoinCostData[2]a._goldCostList=g.mainData.actHeroesTreasureData:getGoldCostList()end
function checkRes(a,b,c)local d=1 local e=g.mainData.actHeroesTreasureData:getHeroesTreasureData()local f=g.mainData.bagData:getNumByTempId(e[2])local h=e[3]<=f local i=g.mainData.actHeroesTreasureData:getGoldCostList()local j=i[g.mainData.actHeroesTreasureData._goldCostNum+1<g.mainData.actHeroesTreasureData._maxGoldCostNum and g.mainData.actHeroesTreasureData._goldCostNum+1 or g.mainData.actHeroesTreasureData._maxGoldCostNum]local k=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,j)local l=g.mainData.actHeroesTreasureData._goldCostNum<g.mainData.actHeroesTreasureData._maxGoldCostNum if b then if h then d=1 else if k and g.mainData.actHeroesTreasureData._maxGoldCostNum-g.mainData.actHeroesTreasureData._goldCostNum>0 then d=2 else if g.mainData.actHeroesTreasureData._maxGoldCostNum-g.mainData.actHeroesTreasureData._goldCostNum<=0 then d=4 else d=3 end end end return d else if c==1 and h then return true elseif c==2 and k and l then return true else local m=c==1 and lang"translate_3449"or lang"world_team_23"if not l and c==2 then m=lang"translate_3448"end return false,m end end return false end
function getShowTips(a)if true then return false end end
function setShowTips(a)local b=g.pid.."qunxiongbaozang_showtips"CCUserDefault:sharedUserDefault():setStringForKey(b,g.timeManager:getServerTime())end
function chooseAimItem(a,b)if g.mainData.actHeroesTreasureData._hasRecAim then g.alertSuspend:showAlert(lang"translate_3453")return end if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(g.netConst.CS_HEROES_TREASURE_SETAIMREWARD,function(a,c)g.mainData.actHeroesTreasureData:setAimReward(b)sendNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH)end,{g.mainData.actHeroesTreasureData:getCurFloorNum(),tonumber(b)},true)end
function buyOneHandle(a,b)local c=b.costType==1 and g.netConst.CS_HEROES_TREASURE_OPENBYKEY or g.netConst.CS_HEROES_TREASURE_OPENBYGOLD local d,e=a:checkRes(false,b.costType)if not d then local f=b.costType==1 and lang"translate_3449"or lang"world_team_23"g.alertSuspend:showAlert(e and e or f)return end if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(c,function(a,c)if not g.util:tableIsNil(a)then if b.costType==2 then g.mainData.actHeroesTreasureData._goldCostNum=g.mainData.actHeroesTreasureData._goldCostNum+1 local d=g.mainData.actHeroesTreasureData:getGoldCostList()g.mainData.userdata:delGoldRecharge(d[g.mainData.actHeroesTreasureData._goldCostNum])end g.mainData.actHeroesTreasureData._gridInfo[a.location..""]=a if a.is_ultimate then g.mainData.actHeroesTreasureData._hasRecAim=true end sendNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_BOX,{boxIndex=a.location,itemData=a.info})g.mainData.actHeroesTreasureData:refreshRedpoint()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.info})end end,{g.mainData.actHeroesTreasureData:getCurFloorNum(),b.boxIndex},true)end
function butMultiHandle(a,b)if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(g.netConst.CS_HEROES_TREASURE_QUICKOPEN,function(a,c)if not g.util:tableIsNil(a)then local d={}local e=false local f=g.mainData.actHeroesTreasureData:getGoldCostList()for h,i in pairs(a)do table.insert(d,i.info)if i.is_ultimate then g.mainData.actHeroesTreasureData._hasRecAim=true end g.mainData.actHeroesTreasureData._gridInfo[i.location]=i if b==2 then g.mainData.actHeroesTreasureData._goldCostNum=g.mainData.actHeroesTreasureData._goldCostNum+1 g.mainData.userdata:delGoldRecharge(f[g.mainData.actHeroesTreasureData._goldCostNum])end end sendNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_BOXES,a)g.mainData.actHeroesTreasureData:refreshRedpoint()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)end end,{g.mainData.actHeroesTreasureData._curIndex,b},true)end
function goNextHandle(a,b)if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(g.netConst.CS_HEROES_TREASURE_NEXTFLOOR,function(a,b)if a=="ok"then g.mainData.actHeroesTreasureData:setNextFloor()sendNotification(g.noteConst.ACT_HEROES_TREASURE_ALL_REFRESH)end end,{})end
function resetFloorHandle(a,b)if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(g.netConst.CS_HEROES_TREASURE_RESETCURFLOOR,function(a,b)g.mainData.actHeroesTreasureData:setNextFloor()sendNotification(g.noteConst.ACT_HEROES_TREASURE_ALL_REFRESH)end,{})end
function getTaskHandle(a,b)if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(g.netConst.CS_HEROES_TREASURE_RECEIVETASK,function(a,c)if a=="ok"then g.mainData.actHeroesTreasureData:receiveTaskReward(b)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.task_reward_item)sendNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_TASK)g.mainData.actHeroesTreasureData:refreshRedpoint()end end,{b.id},true)end
function getRechargeHandle(a,b)if not g.mainData.actHeroesTreasureData:isOpen()then g.alertSuspend:showAlert(lang"newYear_5")return end g.network:sendMsg(g.netConst.CS_HEROES_TREASURE_RECEIVERECHARGE,function(a,c)if a=="ok"then g.mainData.actHeroesTreasureData:receieveRecharge(b)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward2)sendNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_TASK)g.mainData.actHeroesTreasureData:refreshRedpoint()end end,{b.id},true)end end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureSureTips",function(...) module(...,_SU"BasePanel",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ActHeroesTreasureProxy:ins()
a:initLayout()
a:_initData(c)
a:updateView()
a:setOutSideClose(true)
end
function getName(a)return g.panelNameConst.actHeroesTreasureSurePanel end
function _initData(a,b)a._data=b end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_tips")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
end
_B(_M,"updateView",2)
function createEventTable(a)
local b={}
b["Button_confirm"]=function()
if g.mainData.actHeroesTreasureData._curIndex>=g.mainData.actHeroesTreasureData._maxFloor then
a._proxy:resetFloorHandle()
else
a._proxy:goNextHandle()
end
a:close()
end
b["Button_wait"]=function()
g.moduleManager.open(g.panelNameConst.actHeroesTreasureCostSurePanel,{boxIndex=a._data.boxIndex,isAuto=false})
a:close()
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
RewardPreviewCell2=_RM"activity.actHeroesTreasure.ActHeroesTreasureItem"
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ActHeroesTreasureProxy:ins()
a:initLayout(c)
end
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_heroesTreasure_gain_taskcell")
a:addChild(a._panel)
a._label_desc=a._panel:getUIByName("Label_introduction")
a._label_tips=a._panel:getUIByName("Label_tips2")
a._label_number=a._panel:getUIByName("Label_number")
a._button_get=a._panel:getUIByName("Button_get")
a._image_rec=a._panel:getUIByName("Image_finish")
a._listView=a._panel:getUIByName("ListView_main")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,100,5,1,50,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_cellCreater",4090)
function setData(a,b,c)
a.index=c
a.data=b
local d={}
a._image_rec:setVisible(a.data.taskState==3)
a._button_get:setTouchEnabled(a.data.taskState==2)
a._button_get:setVisible(a.data.taskState~=3)
if a.data.curTaskType==1 then
for e,f in pairs(a.data.task_reward_item)do
d[e]={}
d[e].itemData=f
d[e].boxType=3
d[e].boxSize=g.priceTypeConst.TYPE_4
end
local h=string.gsub(a.data.name,"X",a.data.num[1])
a._label_desc:setText(h)
a._label_tips:setText(lang("ui_4011"))
a._label_number:setText(math.min(a.data.achNum,a.data.num[1]).."/"..a.data.num[1])
g.util:shader(a._button_get,a.data.taskState==1 and 1 or 0,true)
else
for i,j in pairs(a.data.reward2)do
d[i]={}
d[i].itemData=j
d[i].boxType=3
d[i].boxSize=g.priceTypeConst.TYPE_4
end
a._label_desc:setText(a.data.name_des)
a._label_tips:setText(lang("translate_3450"))
a._label_number:setText((g.mainData.actHeroesTreasureData._goldRechargeNum>a.data.charge_requir and a.data.charge_requir or g.mainData.actHeroesTreasureData._goldRechargeNum).." / "..a.data.charge_requir)
g.util:shader(a._button_get,a.data.taskState==1 and 1 or 0,true)
end
a._listViewAdapter:resetData(d)
end
function createEventTable(a)
local b={}
b["Button_get"]=function()
if a.data.curTaskType==1 then
a._proxy:getTaskHandle(a.data)
else
a._proxy:getRechargeHandle(a.data)
end
end
return b
end
_B(_M,"createTabSound",1945,"dispose",224) end)
_R("game/modules/activity/actHeroesTreasure/ActHeroesTreasureTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
ActHeroesTreasureProxy=_RM"activity.actHeroesTreasure.ActHeroesTreasureProxy"
TaskCell=_RM"activity.actHeroesTreasure.ActHeroesTreasureTaskCell"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._btnList={}
a._curIndex=1
a._proxy=ActHeroesTreasureProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
Logger.showInfo("self._data---%s",a._data)
a:addNoter()
a:setBlackBg()
end
function addNoter(a)
regNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_TASK,a.updateListView,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ACT_HEROES_TREASURE_AIM_REFRESH_TASK,a)
end
function dataReady(a)
a:initData()
a:_initLayout()
a:updateView()
a:initTimer()
end
_B(_M,"initData",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_heroesTreasure_gain")
a:addWidget(a.panel)
a.panel:addEvent(a:_createEventTab())
a.Label_time=a.panel:getUIByName("Label_activity_time")
g.util.addLabelStrokeHex(a.Label_time,"9a321e")
a.listView_recharge=a.panel:getUIByName("ListView_item")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_recharge,nil,130,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a._btn_task=a.panel:getUIByName("Button_task")
a._task_redpoint=a.panel:getUIByName("Image_taskred")
a._btn_recharge=a.panel:getUIByName("Button_recharge")
a._recharge_redpoint=a.panel:getUIByName("Image_rechargered")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a._btn_task]=function()a:listButtonCallback(1)end
b[a._btn_recharge]=function()a:listButtonCallback(2)end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a._btn_task)
end
function listButtonCallback(a,b)
if b==1 then
a._curIndex=1
local c=g.mainData.actHeroesTreasureData._taskData
table.sort(c,function(a,b)
if a.taskState==2 and b.taskState~=2 then
return true
elseif a.taskState~=2 and b.taskState==2 then
return false
elseif a.taskState~=b.taskState then
return a.taskState<b.taskState
else
return a.id<b.id
end
end)
a._listViewAdapter:resetData(c)
a._listViewAdapter:scrollToPercent(0,0.2,false)
elseif b==2 then
a._curIndex=2
local d=g.mainData.actHeroesTreasureData._rechargeData
table.sort(d,function(a,b)
if a.taskState==2 and b.taskState~=2 then
return true
elseif a.taskState~=2 and b.taskState==2 then
return false
elseif a.taskState~=b.taskState then
return a.taskState<b.taskState
else
return a.id<b.id
end
end)
a._listViewAdapter:resetData(d)
a._listViewAdapter:scrollToPercent(0,0.2,false)
end
end
function updateListView(a)a:listButtonCallback(a._curIndex)a:refreshRedPoint()end
_B(_M,"updateView",185,"initTimer",6243,"_lessTimerChangeFunc",4517,"_lessTimerComplete",168,"removeTime",2120)
function refreshRedPoint(a,b)
local c=g.mainData.actHeroesTreasureData:checkTaskRed()
a._task_redpoint:setVisible(c)
local d=g.mainData.actHeroesTreasureData:checkRechargeRed()
a._recharge_redpoint:setVisible(d)
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("TaskCell")
if b~=nil then
return b
end
b=TaskCell:new()
b:setCellType("TaskCell")
return b
end
_B(_M,"updateRechargeInfo",36,"_createEventTab",2599,"_createTabSound",1921,"_buyHandler",36)
function getName(a)return g.panelNameConst.actHeroesTreasureTaskPanel end
function dispose(a)
super.dispose(a)
a:removeTime()
a._listViewAdapter:dispose()
a:removeNoter()
end end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRaffleAchievePanel",function()return function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actHunshiRaffle.ActivityHunshiRaffleProxy"
ShelfItem=_RM"activity.actHunshiRaffle.ActivityHunshiShelfCell"
RewardItem=_RM"activity.actHunshiRaffle.ActivityHunshiRewardCell"
RechargeItem=_RM"activity.actHunshiRaffle.ActivityHunshiRewardCell2"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
local MAX_RECHARGE_NUM=5
_B(_M,"ctor",6084)
function addNoter(a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_RECHARGE,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_DAILY,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_REDPOINT,a.refreshRedPoint,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REWARD_REC,a.cbRecSuccess,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TIME_REFRESH,a.updateLayer,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_RECHARGE,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_DAILY,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_REDPOINT,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REWARD_REC,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TIME_REFRESH,a)
end
_B(_M,"dataReady",2354)
function initData(a)
a._allTypeData=g.mainData.activityHunshiRaffleData:getAllType()
a._allTaskStatus=g.mainData.activityHunshiRaffleData:getDataByStr("taskRewardStatus")
if not a._allTaskStatus then
local b=g.mainData.activityHunshiRaffleData:getInsideRewardDb():getAllIds()
for c,d in pairs(b)do
a._allTaskStatus[d]=false
end
end
end
_B(_M,"getTypeDataByIndex",751,"getInfoDataByIndex",2727)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshi_recruit_mission")
a:addWidget(a.panel)
a.panel:addEvent(a:_createEventTab())
a._label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a._label_time,ccc3(0x83,0x00,0x92))
a._panel_leftoption=a.panel:getUIByName("Panel_leftoption")
a._panel_buttons=a.panel:getUIByName("Panel_buttons")
a._img_missionbg=a.panel:getUIByName("Image_missionbg")
a._btn_buy=a.panel:getUIByName("Button_get")
a._lab_leftNum=a.panel:getUIByName("Label_limitnum")
a._lab_recharge=a.panel:getUIByName("Label_quest")
a._img_box1=a.panel:getUIByName("Image_box1")
a._img_box2=a.panel:getUIByName("Image_box2")
a._img_box3=a.panel:getUIByName("Image_box3")
a._img_redPoint=a.panel:getUIByName("Image_reddot")
a._img_redPoint:setVisible(false)
a._listreward=a.panel:getUIByName("ListView_cellintro")
a._listreward:setDirection(SCROLLVIEW_DIR_VERTICAL)
a._listreward:setTouchEnabled(true)
a._listreward:setBounceEnabled(true)
a._listView_reward=ListViewWithBaseCellAdapter:new()
a._listView_reward:regUI(a._listreward,RewardItem,130,0,1,120)
a.listView_recharge=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_recharge,nil,100,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
for b=1,5 do
a["_lab_cost"..b]=a.panel:getUIByName("Label_cost_"..b)
a["_img_box_red"..b]=a.panel:getUIByName("Image_button"..b.."red")
a["Button_activity"..b]=a.panel:getUIByName("Button_cost_"..b)
end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local c={}
c[a.Button_activity1]=function()a:listButtonCallback(1)end
c[a.Button_activity2]=function()a:listButtonCallback(2)end
c[a.Button_activity3]=function()a:listButtonCallback(3)end
c[a.Button_activity4]=function()a:listButtonCallback(4)end
c[a.Button_activity5]=function()a:listButtonCallback(5)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.Button_activity1)
a:initBtnTypeList()
a:btnTypeClickFunc()
end
_B(_M,"updateLayer",189)
function initBtnTypeList(a)
local b=0
local c=285-40
local d=50
for e=1,3 do
local f=a._allTypeData[e]or{{reward_name=lang("translate_3598"),type=e}}
local g=f[1]
local h=ShelfItem:new(g)
a._btnList[g.type]=h
h:setPosition(ccp(b,c-d*(#a._btnList-1)))
local i=function()
a:btnTypeClickFunc(g.type)
end
h:setClickCallBack(i)
a._panel_leftoption:addChild(h)
end
a:refreshRedPoint()
end
_B(_M,"btnTypeClickFunc",5465,"setNodeVisibleByCurType",5727)
function listButtonCallback(a,b)
a:setCurIndex(b)
a:updateRechargeList()
local c=g.mainData.activityHunshiRaffleData:getInfoById(b)
local d=g.mainData.activityHunshiRaffleData:getBuyStatusById(c.id)
a._lab_leftNum:setText(lang("ui_113")..(d[2]-d[1]).."/"..d[2])
if d[1]>=d[2]then
g.util:shader(a._btn_buy,1,true)
else
g.util:shader(a._btn_buy,0,true)
end
a._img_box1:setVisible(a._cur_index==1)
a._img_box2:setVisible(a._cur_index==2)
a._img_box3:setVisible(a._cur_index>2)
end
function updateRewardList(a)
if a._cur_type_index==1 or a._cur_type_index==3 then
local b=a:getInfoDataByIndex()
table.sort(b,function(a,b)
local c=g.mainData.activityHunshiRaffleData:getTaskStatusByTaskId(a.id)
local d=g.mainData.activityHunshiRaffleData:getTaskStatusByTaskId(b.id)
if(c.status==3)~=(d.status==3)then
return c.status~=3
else
return a.id<b.id
end
end)
a._listView_reward:resetData(b)
else
a:updateRechargeInfo()
end
end
function updateRechargeList(a)
local b=g.mainData.activityHunshiRaffleData:getInfoById(a._cur_index)
a._listViewAdapter:resetData(b.charge_reward_content)
a._lab_recharge:setText(b.charge_reward_des)
end
_B(_M,"refreshRedPoint",2483,"cellCreater",4086)
function updateRechargeInfo(a,b)
local c=g.mainData.activityHunshiRaffleData:getInfoById()
local d=c.num
for e=1,d do
local f=g.mainData.activityHunshiRaffleData:getInfoById(e)
local h=tostring(f.charge_reward_des)
local i=f.price
local j=i..lang("currency")
a["_lab_cost"..e]:setText(j)
a["_lab_cost"..e]:setVisible(true)
g.util.addLabelStroke(a["_lab_cost"..e],ccc3(0xb5,0x5f,0x4b))
a["_img_box_red"..e]:setVisible(false)
end
a:listButtonCallback(a._cur_index)
end
_B(_M,"_createEventTab",4203,"_createTabSound",4375)
function _buyHandler(a,b)
if not g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local c=g.mainData.activityHunshiRaffleData:getInfoById(a._cur_index)
if c then
local d=g.mainData.activityHunshiRaffleData:getBuyStatusById(c.id)
local e="04"
local f=c[g.SDKUtil.getPL()]
local h=11
local i=g.databaseManager.payReader:getRowById(f)
if d[1]<d[2]then
local j=function()
if g.mainData.bagData:getNumByTempId(i.moneytransferticket)>0 then
return a._proxy:useVoucher(c.id)
end
g.SDKUtil.pay(tostring(i.id),tostring(i.consume_money),e,i.title,i.currency_name,i.des,{h,c.id,f})
end
j()
elseif d[3]then
g.alertSuspend:showAlert(lang("translate_3599"))
else
g.alertSuspend:showAlert(lang("translate_3600"))
end
end
end
_B(_M,"cbRecSuccess",4555,"cbRaffleRefresh",4300,"setCurIndex",554)
function getName(a)return g.panelNameConst.activityHunshiRaffleAchievePanel end
_B(_M,"dispose",3062) end end,true)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRaffleHeroCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshi_recruit_main_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._loc_hero=a.panel:getUIByName("Panel_hero_lihui")
end
_B(_M,"updateLayer",7800,"clearArmature",3993,"setData",2324,"createTabSound",533,"createEventTable",533,"dispose",974) end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRafflePanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actHunshiRaffle.ActivityHunshiRaffleProxy"
RaffleConst=_RC"RaffleConst"
UIEffectUtil=_RU"UIEffectUtil"
baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"
baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"
RaffleMessageItem=_RM"raffle.raffleMessage.RaffleMessageItem"
HunshiRaffleHeroCell=_RM"activity.actHunshiRaffle.ActivityHunshiRaffleHeroCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_listViewWithBaseCellAdapter=nil
_proxy=nil
_id=4
MAX_HERO_NUM=4
function addNoter(a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_SUCCESS,a.successRaffle,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,a.cbRaffleRefresh,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_BOX_REFRESH,a.updateLayer,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TIME_REFRESH,a.cbRaffleRefresh,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateToken,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_REDPOINT,a.refreshRedPoint,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_SUCCESS,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_BOX_REFRESH,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TIME_REFRESH,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_REDPOINT,a)
end
_B(_M,"loadRes",3903,"removeRes",3904)
function dispose(a)
if a._drawSoundId then
AudioEngine.stopEffect(a._drawSoundId)
end
for b=1,5 do
if a._armature[b]then
a._armature[b]:removeFromParentAndCleanup(true)
a._armature[b]=nil
end
if a._armature_down[b]then
a._armature_down[b]:removeFromParentAndCleanup(true)
a._armature_down[b]=nil
end
end
a._loc_hero:removeAllChildrenWithCleanup(true)
a._listView_hero:removeAllChildrenWithCleanup(true)
a._proxy=nil
a:removeNoter()
a:clearTimer()
a:removeRes()
a.RaffleMessageItem:dispose()
super.dispose(a)
end
_B(_M,"clearTimer",3695,"ctor",6553)
function dataReady(a)
a:initData()
a:initLayout()
a:updateLayer()
a:updateToken()
a:addNoter()
a:playAudio()
a.RaffleMessageItem=RaffleMessageItem:new(6)
a:addWidget(a.RaffleMessageItem)
a.RaffleMessageItem:setPosition(ccp(816,78))
end
function updateToken(a)
local b=g.mainData.activityHunshiRaffleData:getCostDataByType(2)
local c=b[2]
local d=g.mainData.bagData:getNumByTempId(c)
a._lb_choukatoken:setText(d)
end
_B(_M,"stopAudio",1476,"playAudio",2)
function getName(a)return g.panelNameConst.activityHunshiRafflePanel end
function initData(a)
a._raffle_info=g.mainData.activityHunshiRaffleData:getRaffleInfo()
a._max_luck=a._raffle_info.luckTop
a._cur_luck=a._raffle_info.curScore
a._hero_list=a._raffle_info.heroList
a._hero_list_name=a._raffle_info.heroListName
a.max_page=0
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_hunshi_recruit_main")
a:addWidget(a._panel)
a.pl_show=a._panel:getUIByName("Panel_show")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_back=a._panel:getUIByName("Button_back")
a._btn_buy=a._panel:getUIByName("Button_buy")
a._btn_token_one=a._panel:getUIByName("Button_recruit1")
a._btn_token_ten=a._panel:getUIByName("Button_recruit10")
a._btn_refresh=a._panel:getUIByName("Button_refresh")
a._btn_refresh:setVisible(false)
a._tfd_cur_name=a._panel:getUIByName("Label_name")
a._tfd_cur_name:setText(" ")
a._tfd_timer=a._panel:getUIByName("Label_time")
a._tfd_timer:setText(" ")
a._lb_choukatoken=a._panel:getUIByName("Label_choukalingnum")
g.util.addLabelStroke(a._lb_choukatoken)
a._btn_task=a._panel:getUIByName("Button_10")
a._lb_btnLeftNum=a._panel:getUIByName("Label_times")
a._lb_jifen_num=a._panel:getUIByName("Label_jifencishu")
a._loc_hero=a._panel:getUIByName("Panel_location")
a._listView_hero=a._panel:getUIByName("ListView_hero_pic")
a._listView_hero:setVisible(false)
a._panelMainNew=a._panel:getUIByName("Panel_mainnew")
a._panel_left_hero=a._panel:getUIByName("Panel_left_heropos")
a._panel_right_hero=a._panel:getUIByName("Panel_right_heropos")
a._panel_hero_tb[1]=a._panel_left_hero
a._panel_hero_tb[2]=a._panel_right_hero
a._panel_click1=a._panel:getUIByName("Panel_left_heroclick")
a._panel_click2=a._panel:getUIByName("Panel_right_heroclick")
a.progress_goal=a._panel:getUIByName("ProgressBar_luck")
a._lab_box1=a._panel:getUIByName("Label_box1")
a._lab_box2=a._panel:getUIByName("Label_box2")
a._lab_box3=a._panel:getUIByName("Label_box3")
a._lab_box4=a._panel:getUIByName("Label_box4")
a._lab_box5=a._panel:getUIByName("Label_box5")
a.tb_lab_box={a._lab_box1,a._lab_box2,a._lab_box3,a._lab_box4,a._lab_box5}
a._boxBtn1=a._panel:getUIByName("Button_box1")
a._boxBtn2=a._panel:getUIByName("Button_box2")
a._boxBtn3=a._panel:getUIByName("Button_box3")
a._boxBtn4=a._panel:getUIByName("Button_box4")
a._boxBtn5=a._panel:getUIByName("Button_box5")
a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a._boxBtn3,a._boxBtn4,a._boxBtn5}
a.btn_left=a._panel:getUIByName("Button_pointLeft")
a.btn_right=a._panel:getUIByName("Button_pointRight")
g.uiEffectUtil:playFloat(a.btn_left,ccp(20,0),ccp(-20,0),1)
g.uiEffectUtil:playFloat(a.btn_right,ccp(-20,0),ccp(20,0),1)
a.tfd_recovery_time=a._panel:getUIByName("Label_time3")
a.labelRound=a._panel:getUIByName("Label_lunci_now")
a.labelRoundAll=a._panel:getUIByName("Label_lunci_limit")
g.util.addLabelStrokeHex(a._tfd_cur_name,"421f1b")
g.util.addLabelStrokeHex(a.tfd_recovery_time,"000000")
local b=g.databaseManager.raffleReader:getRowById(3)
a.tfd_left=a._panel:getUIByName("Label_left")
g.util.addLabelStrokeHex(a.tfd_left,"970c0c")
g.util.addLabelStrokeHex(a.labelRoundAll,"970c0c")
g.util.addLabelStrokeHex(a.labelRound,"970c0c")
g.util.addLabelStrokeHex(a._panel:getUIByName("Label_left"),"970c0c")
a.panel_hero=a._panel:getUIByName("Panel_touch")
a.panelReward=a._panel:getUIByName("Panel_hunshi_haoli")
a:initRedPoint()
a:refreshTimer()
a:initBtns()
end
function initHeroList(a)
local b=#a._hero_list
if b<=0 then
return
end
if b<2 then
a._panelMainNew:setVisible(false)
a._loc_hero:setVisible(true)
a.panel_hero:setVisible(true)
a:updateArmature()
elseif b==2 then
a._panelMainNew:setVisible(true)
a._loc_hero:setVisible(false)
a.panel_hero:setVisible(false)
a:clearArmature()
for c=1,2 do
local d=a._hero_list[c]
local e=g.databaseManager.heroReader:getInfoById(d)
if e["lh_id"]~=nil then
local f=g.databaseManager.redHeroOffsetReader
local h=f:getRowById(d)
local i=h.spine_offset_id
local j=h.raffle_location
local k=string.split(j,",")
local l=h.lh_percent/100
a._heroarmature[c]=g.spineSpriteManager:getLihuiOffsetSprite(i)
a._heroarmature[c]:setPosition(ccp(k[1],k[2]))
a._heroarmature[c]:setScale(l)
a._panel_hero_tb[c]:addChild(a._heroarmature[c])
local function m(b,c)
if c==TOUCH_EVENT_ENDED then
a:heroClickHandler(d)
end
end
a["_panel_click"..c]:addTouchEventListener(m)
end
end
end
end
function initRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(29,25))
a._btn_task:addChild(a.icon)
a.icon:setVisible(g.mainData.activityHunshiRaffleData:checkIsShowRedPoint())
end
function refreshRedPoint(a)
a.icon:setVisible(g.mainData.activityHunshiRaffleData:checkIsShowRedPoint())
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:backHandler()end
b["Button_buy"]=function()a:buyHandler(1)end
b["Button_recruit1"]=function()a:buyHandler(2)end
b["Button_recruit10"]=function()a:buyHandler(3)end
b["Panel_touch"]=function()a:onTouchDetailAttrPanel()end
b["Button_box1"]=function()a:openBox(1)end
b["Button_box2"]=function()a:openBox(2)end
b["Button_box3"]=function()a:openBox(3)end
b["Button_box4"]=function()a:openBox(4)end
b["Button_box5"]=function()a:openBox(5)end
b["Button_pointLeft"]=function()a:cutNewHero(-1)end
b["Button_pointRight"]=function()a:cutNewHero(1)end
b["Image_plus"]=function()a:buyTokenHandler()end
b["Image_plus1"]=function()a:butTicketHandler()end
b["Button_10"]=function()a:showTaskPanel()end
b["Button_recruitdetail"]=function()a:showRecruitDetail()end
b["Panel_video_touch"]=function()a:showVideo()end
return b
end
function updateLayer(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HUNSHI_INSIDE_REWARD)then
return
end
a._raffle_info=g.mainData.activityHunshiRaffleData:getRaffleInfo()
a.btn_left:setVisible(false)
a.btn_right:setVisible(false)
a.tfd_left:setText("")
a._lb_btnLeftNum:setText("")
a._cur_luck=a._raffle_info.curScore or 0
a._lb_jifen_num:setText(a._cur_luck)
a.luck_info=a._raffle_info.boxList
local b=a._cur_luck/a._max_luck*100
if b>100 then
b=100
end
a.progress_goal:setPercent(b)
a:resetBtn()
end
_B(_M,"addEventPanelHero",7774)
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_buy"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_refresh"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_box1"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box2"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box3"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box4"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_box5"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_pointLeft"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_pointRight"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Image_plus"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Image_plus1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recruit1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_recruit10"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_recruitdetail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_video_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"refreshTimer",172)
function showVideo(a)
local b=g.mainData.activityHunshiRaffleData:getWebData()[1].skill_preview
if not next(b)then return end
local c=b[math.random(#b)]
local d={
mode="MODE_CENTER_INSIDE",
path=CCFileUtils:sharedFileUtils():fullPathForFilename("movie/"..c),
orientation="2",
icon=CCFileUtils:sharedFileUtils():fullPathForFilename(g.SDKUtil.getPlatformDir().."platform_tiaoguodonghua.png")
}
g.SDKUtil.playVideo(d,callback)
end
function resetHotRefreshTimer(a)
local b=g.mainData.activityHunshiRaffleData:getLeftRaffleTime()
Logger.showInfo("timeToRefreshNextHot--%s",b)
a._lessSec=b
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HUNSHI_INSIDE_REWARD)or a._lessSec<=0 then
a.panelReward:setVisible(false)
return
end
a.panelReward:setVisible(true)
a._tfd_timer:setText(g.timeUtil:getTimeString(a._lessSec))
if a._timerId~=-1 then
Logger.showInfo("self._timerId--")
g.timerManager:removeTimer(a._timerId)
a._timerId=-1
end
if b<=0 then
return
end
a._timerId=g.timerManager:addTimer(1,a._onTimer,a._infoChange,b,a,a)
end
_B(_M,"_onTimer",3148)
function _infoChange(a)a:clearTimer()a.panelReward:setVisible(false)end
_B(_M,"initBtns",5507,"getHeroIdsByPos",2179,"updateCurAndNextHero",7569,"updateArmature",7622,"clearArmature",6822)
function resetBtn(a)
Logger.showInfo("resetBtn--%s",a.luck_info)
local b=g.mainData.activityHunshiRaffleData._raffle_info.gotNum+1
local c=g.mainData.activityHunshiRaffleData._raffle_info.boxNumLimit
a.labelRound:setText(b)
a.labelRoundAll:setText("/"..c)
for d=1,5 do
local e=d
if e==5 then
e=6
end
if a.luck_info[d].state==1 then
picName=string.format("public_box_%d_full",e)
disPicName=string.format("public_box_%d_open",e)
a.tb_boxbtn[d]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,picName))
a.tb_boxbtn[d]:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,disPicName))
if not a._armature[d]then
a._armature[d]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a.tb_boxbtn[d])
a._armature_down[d]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a.tb_boxbtn[d],-999)
a._armature[d]:setScale(0.7)
a._armature_down[d]:setScale(0.7)
end
a.tb_boxbtn[d]:setBright(true)
elseif a.luck_info[d].state==0 then
if a._armature[d]~=nil then
a._armature[d]:removeFromParentAndCleanup(true)
a._armature[d]=nil
end
if a._armature_down[d]~=nil then
a._armature_down[d]:removeFromParentAndCleanup(true)
a._armature_down[d]=nil
end
a.tb_boxbtn[d]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",e)))
elseif a.luck_info[d].state==-1 then
Logger.showInfo("kkkkk1")
if a._armature[d]~=nil then
Logger.showInfo("kkkkk2")
a._armature[d]:removeFromParentAndCleanup(true)
a._armature[d]=nil
end
if a._armature_down[d]~=nil then
a._armature_down[d]:removeFromParentAndCleanup(true)
a._armature_down[d]=nil
end
a.tb_boxbtn[d]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",e)))
end
a.tb_boxbtn[d]:setBright(a.luck_info[d].state~=-1)
a.tb_lab_box[d]:setText(a.luck_info[d].needScore)
end
end
function backHandler(a)g.moduleManager.close(g.panelNameConst.activityHunshiRafflePanel)end
_B(_M,"onTouchDetailAttrPanel",2,"heroClickHandler",36,"cutNewHero",5335)
function openBox(a,b)
if type(a.luck_info)~="table"or not a.luck_info[b]then return end
local c=a.luck_info[b]
local d=function()end
g.moduleManager.open(g.panelNameConst.activityHunshiRaffleRewardPanel,{data=c,cb=d,pos=b,hot_pos=a.show_pos})
end
_B(_M,"buyTokenHandler",2432,"openBuyTokenPanel",7746)
function butTicketHandler(a)
local b=g.mainData.activityHunshiRaffleData:getCostDataByType(2)
local c=b[2]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})
end
_B(_M,"buyHandler",5325)
function showTaskPanel(a)
if g.mainData.activityHunshiRaffleData:checkIsOpen()then
g.moduleManager.open(g.panelNameConst.activityHunshiRaffleAchievePanel,{})
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function showRecruitDetail(a)g.moduleManager.open(g.panelNameConst.introductionPanel,110)end
function successRaffle(a,b)
a:stopAudio()
local c=b.data.reward
local d=b.data._tp
local e=g.mainData.activityHunshiRaffleData:getDataByStr("eachScore")
local f=g.mainData.activityHunshiRaffleData:getDataByStr("curScore")-(d==3 and 10 or 1)*e
g.moduleManager.open(g.panelNameConst.activityHunshiRewardPanel,{items=c,luck_per=f,tid=a.cur_hero_tid,pos=a.show_pos,typeid=d})
a._cur_luck=a._raffle_info["curScore"]
a:updateLayer()
end
_B(_M,"cbRaffleRefresh",2164) end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRaffleProxy",function(...) module(...,_SC"BaseProxy",_PS)
TemplateItem=_RS"item.TemplateItem"
_ins=nil
_raffle_info={}
_raffle_data=nil
_cost_items={}
_cost_tips=nil
_curRaffleType=nil
RAFFLE_TYPE={
TICKET=1,
TOKEN=2,
TOKEN_TEN=3
}
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_HUNSHI_RAFFLE_GETINFO end
_B(_M,"_moduleRequestArgs",37)
function essentialData(a)return{g.mainData.activityHunshiRaffleData}end
function parseData(a,b)
a._raffle_info={}
a._cost_items={}
a._cost_tips={}
if b then
g.mainData.activityHunshiRaffleData:setRaffleInfo(b)
a._raffle_info=g.mainData.activityHunshiRaffleData:getRaffleInfo()
end
end
function initRaffleCsvInfo(a)g.mainData.activityHunshiRaffleData:setRaffleInfo()end
function resetHotData(a)
if g.mainData.activityHunshiRaffleData:checkIsOpen()then
g.network:sendMsg(g.netConst.CS_ACTIVITY_HUNSHI_RAFFLE_GETINFO,function(b,c)
a:onResponseRefreshHotDataRaffle(b,c)
end)
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function onResponseRefreshHotDataRaffle(a,b,c)
g.mainData.activityHunshiRaffleData:setRaffleInfo(b)
a._raffle_info=g.mainData.activityHunshiRaffleData:getRaffleInfo()
sendNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,nil)
end
_B(_M,"getRaffleInfo",66,"getRaffleData",65)
function getMaxLuckNum(a)return g.mainData.activityHunshiRaffleData:getDataByStr("luckTop")end
function getCostItemIdByIndex(a)g.mainData.activityHunshiRaffleData:getCostTicketByType(a)end
function updateCosetItemList(a,b)
local c=g.mainData.activityHunshiRaffleData:getCostDataByType(b)
if c and a._cost_items[c[2]]then
local d=c[3]
a._cost_items[c[2]]=a._cost_items[c[2]]-d
end
end
_B(_M,"sendBuyToken",7391)
function sendTicketRaffleServer(a,b,c)
local d=function()
a._curRaffleType=c
g.network:sendMsg(g.netConst.CS_ACTIVITY_HUNSHI_RAFFLE_RAFFLE,
function(b,d)
a:onResponseRedRaffle(b,d,c)
end,
{b,(c==3)})
end
if not g.mainData.activityHunshiRaffleData:checkIsOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if not a:checkRaffleServer(c,d)then
return
end
d()
end
function sendReceiveNewHero(a,b,c)
if g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()then
g.network:sendMsg(g.netConst.CS_ACTIVITY_HUNSHI_RAFFLE_OPENBOX,function(d,e)
a:onResponseReceiveLuckHeroRed(d,e,b.needScore,b.id,c)
end,{boxId=b.id})
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function onResponseReceiveLuckHeroRed(a,b,c,d,e,f)
Logger.showInfo("ret,argslimit--%s,%s",b,c)
g.mainData.activityHunshiRaffleData:updateBoxDataAfterRec(d,e)
sendNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_BOX_REFRESH,c)
if f~=nil then
f()
end
g.mainData.activityHunshiRaffleData:refreshRedpoint()
end
function checkRaffleServer(a,b,c,d)
local e=g.mainData.activityHunshiRaffleData:getCostDataByType(b)
local f=function(b)
if not b then
return
end
local c=0
local d=false
local e={}
local f=tonumber(b[1])
local h=tonumber(b[2])
if#b==3 then
f=tonumber(b[2])
h=tonumber(b[3])
end
local i=g.mainData.bagData:getNumByTempId(f)
local j=i
a._cost_items[f]=i
c=j
if j and j>=h then
d=true
e["less_item"]=false
else
e["less_item"]=true
end
local k=TemplateItem:new(f)
local l=k:getDBTable()
e["pic"]=k.small_pic
e["scale"]=0.4
e["cost"]=h
e["cost_itemtype"]=f
e["name"]=l["name"]
e["have_num"]=c
return e,d
end
local h={}
if e then
h["less_item"]=false
h["less_coin"]=false
h["less_token"]=false
local i=false
if e and type(e)=="table"and e[1]then
local j,k=f(e)
for l,m in pairs(j)do
h[l]=m
end
i=k
end
if not i then
h["less_item"]=true
end
if b==RAFFLE_TYPE.TICKET and not i then
h["less_token"]=true
end
h=h
end
if b then
Logger.showInfo("back_data--%s",h)
if h then
local n=true
if h["less_token"]then
n=false
a:openSureBuyTokenPanel(h,c,d)
return
end
if h["less_item"]then
n=false
local o=h["name"]or""
o=o..lang("raffle_less")
g.alertSuspend:showAlert(o)
end
return n
end
end
end
function openSureBuyTokenPanel(a,b,c,d)
local e=b["cost_itemtype"]
local f=a._cost_items[e]
local h=b.cost
local i=g.databaseManager.currentConfigReader:getBuyTokenCost()
local j=h-f
local k=j*i
local l=function()
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then
g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(b,f)
a._cost_items[e]=(a._cost_items[e]or 0)+j
g.spendManager:spendByFixSingleData({g.priceTypeConst.GOLD,k})
if c then
c(d)
end
end,{j})
end
end
local m=function(a)
g.mainData.activityHunshiRaffleData:setShowBuyFlag(a)
end
local n=g.mainData.activityHunshiRaffleData:getShowBuyFlag()
if n then
l()
else
local o={
cancelCb=nil,
sureCb=l,
tip1=string.format(lang("translate_1141"),k,j),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
alertType=1,
selecteCb=m}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,o)
end
end
function onResponseRedRaffle(a,b,c,d)
a:updateCosetItemList(d)
local e={}
e.reward={}
for f,h in pairs(b)do
local i=g.util:parseDropsToTable(h)
table.insert(e.reward,i[1])
end
e._tp=d
if d==1 then
g.mainData.activityHunshiRaffleData:addGoldRaffleNum()
end
g.mainData.activityHunshiRaffleData:addCurScore((a._curRaffleType==3 and 10)or 1)
g.mainData.activityHunshiRaffleData:updateBoxList()
sendNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_SUCCESS,e)
end
_B(_M,"formatLimitCbData",7173)
function receiveReward(a,b,c)
if g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()then
g.network:sendMsg(g.netConst.CS_ACTIVITY_HUNSHI_RAFFLE_TASK,
function(c,d)
a:onResponseRaffleReward(c,d,b)
end,{b.id})
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function onResponseRaffleReward(a,b,c,d)
local e={}
e._rewardData=b
e._taskid=d.id
g.mainData.activityHunshiRaffleData:updateTaskStatusByTaskId(d,1)
sendNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REWARD_REC,e)
sendNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TASK_REDPOINT)
g.mainData.activityHunshiRaffleData:refreshRedpoint()
end
function useVoucher(a,b)
if not g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()then
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITY_HUNSHI_RAFFLE_VOUCHER,function(a,b)
end,{b})
end end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRaffleRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
RaffleProxy=_RM"activity.actHunshiRaffle.ActivityHunshiRaffleProxy"
DropItemCell=_RM"copy.common.DropItemCell"
RaffleConst=_RC"RaffleConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
_B(_M,"ctor",6174,"addNoter",2,"removeNoter",2,"_initLayout",8344,"_setItemContainerData",7517,"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933,"_getReward",4770,"cbRaffleRefresh",2)
function getName(a)return g.panelNameConst.activityHunshiRaffleRewardPanel end
_B(_M,"dispose",1025) end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRewardCell",function()return function(...) module(...,_SU"BaseListViewCell",_PS)
RaffleProxy=_RM"activity.actHunshiRaffle.ActivityHunshiRaffleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardItem=_RM"activity.actHunshiRaffle.ActivityHunshiRewardCell2"
UIEffectUtil=_RU"UIEffectUtil"
local TASK_STATUS={
LUCK=1,
CAN_REC=2,
HAS_REC=3
}
function ctor(a)
a._status=TASK_STATUS.CAN_REC
a._proxy=RaffleProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshi_recruit_missioncell2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._Lab_des=a.panel:getUIByName("Label_des")
a._Lab_times=a.panel:getUIByName("Label_times")
a._Btn_rec=a.panel:getUIByName("Button_receive")
a.listView_list=a.panel:getUIByName("ListView_reward")
a._label_totalrecharge=a.panel:getUIByName("Label_totalrecharge")
a:initList()
end
function updateLayer(a)
a._Lab_des:setText(a.data.reward_des)
a._listViewAdapter:resetData(a.data.reward_content)
local b=g.mainData.activityHunshiRaffleData:getTaskStatusByTaskId(a.data.id)
a._status=b.status
a._Lab_times:setText((a.data.dailybuy_times-b.taskFinishNum).."/"..a.data.dailybuy_times)
if a.data.type==3 then
a._label_totalrecharge:setVisible(true)
local c="todayRechargeNum"
if a.data.daily_refresh~=1 then
c="rechargeNum"
end
local d=tostring(a.data.reward_des)
local e,f=a.data.mission_requirements
local h=1
local i=g.mainData.activityHunshiRaffleData:getDataByStr(c)/h
a._label_totalrecharge:setText(i.."/"..e)
else
a._label_totalrecharge:setVisible(false)
end
a:setBtnSelectOrNor(b.status==2)
end
_B(_M,"initList",4840,"cellCreater",4088,"setData",2324,"setBtnSelectOrNor",5936,"setSelected",6886,"cancelSelected",601,"createTabSound",1962,"createEventTable",2631,"dispose",1271) end end,true)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRewardCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._icon:setScale(0.75)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiRewardPanel",function(...) module(...,_SM"uiModule.GainItemListInfoPanel",_PS)
RaffleProxy=_RM"activity.actHunshiRaffle.ActivityHunshiRaffleProxy"
RaffleVipShowCell=_RM"raffle.RaffleVipShowCell"
TemplateItem=_RS"item.TemplateItem"
wupinhuode_baoguang_1="gainItem/wupinhuode_baoguang_1"
wupinhuode_wupindonghua_1="gainItem/wupinhuode_wupindonghua_1"
xingyunbx_dakai_1="common/xingyunbx_dakai_1"
xingyunbx_dakai_2="common/xingyunbx_dakai_2"
redianchoujiangTX_baiping="common/redianchoujiangTX_baiping"
redianchoujiangTX="common/redianchoujiangTX"
hongjiangchouquTX_bomb="common/hongjiangchouquTX_bomb"
hongjiangchouquTX_up="common/hongjiangchouquTX_up"
hongjiangchouquTX_down="common/hongjiangchouquTX_down"
hongjiangchouquTX_fire_up="common/hongjiangchouquTX_fire_up"
hongjiangchouquTX_fire_down="common/hongjiangchouquTX_fire_down"
hongjiangchouquTX_up_1="common/hongjiangchouquTX_up_1"
hongjiangchouquTX_up_2="common/hongjiangchouquTX_up_2"
OpenBoxItemCell=_RM"openBox.OpenBoxItemCell"
RaffleTipsItem=_RM"raffle.RaffleTipsItem"
_B(_M,"ctor",6432,"showFinished",137,"loadRes",7029,"removeRes",7030)
function addNoter(a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_SUCCESS,a.cbRaffleSuccess,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,a.timeendNoter,a)
regNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TIME_REFRESH,a.timeendNoter,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateFragNum,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_SUCCESS,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_REFRESH,a)
removeNotification(g.noteConst.NOTE_HUNSHI_RAFFLE_TIME_REFRESH,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function _initLayout(a)
Logger.showInfo("self.items--%s",a.items)
a._ui=g.baseJsonUI:new("UI_current_reward2")
a:whiteBg()
a.mainLayer:addChild(a._ui)
a.panel_hide=a._ui:getUIByName("Panel_hide")
a.img_bg=a._ui:getUIByName("Image_bg")
a.img_bg:setVisible(true)
a.panel_hide:setVisible(false)
a.panel_hide:setZOrder(4)
a.tfd_title=a._ui:getUIByName("Label_choujiang")
a.tfd_title:setVisible(false)
a._confirmBtn=a._ui:getUIByName("Button_confirm")
a.tfd_costgold=a._ui:getUIByName("Label_buyMoreNum")
a.tfd_costMore=a._ui:getUIByName("Label_7")
g.util.addLabelStrokeHex(a.tfd_costgold,"4d2c0f")
g.util.addLabelStrokeHex(a.tfd_costMore,"4d2c0f")
a.tfd_costMore:setText((a._tp==3 and lang("raffle_ten_times")or lang("raffle_one_time")))
a.img_buy_one=a._ui:getUIByName("Image_goldbuyMore")
a.panel_7=a._ui:getUIByName("Panel_7")
a.panel_again=a._ui:getUIByName("Panel_again")
a.tfd_frag=a._ui:getUIByName("Label_num")
a.tfd_frag:setText(" ")
a.tfd_frag:setVisible(false)
a._label_yongyou=a._ui:getUIByName("Label_yongyou")
a._label_yongyou:setVisible(false)
a.panel_have=a._ui:getUIByName("Panel_have")
a.tfd_gold=a._ui:getUIByName("Label_haveGoldNum")
a.img_have_gold=a._ui:getUIByName("Image_haveGold")
a._img_titleBg=a._ui:getUIByName("Image_gongxihuode")
a._itemContainerParent=a._ui:getUIByName("Panel_icon")
a._itemContainer=Layout:create()
a._itemContainerParent:addChild(a._itemContainer)
a._confirmBtn:setVisible(false)
a._confirmBtn:setPosition(ccp(a._confirmBtn:getPositionX()+160,a._confirmBtn:getPositionY()+27))
a._confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_luck=a._ui:getUIByName("Panel_luck")
a.probar_luck=a._ui:getUIByName("ProgressBar_7")
a.tfd_pro_luck=a._ui:getUIByName("Label_luck")
a.label_luck:setVisible(false)
a.openBox=a._ui:getUIByName("Panel_show")
a.openBox:setPosition(ccp(a.openBox:getPositionX(),a.openBox:getPositionY()-50))
a.lb_tips1=a._ui:getUIByName("Label_tips1")
a.lb_tips2=a._ui:getUIByName("Label_tips2")
a.lb_tips3=a._ui:getUIByName("Label_tips3")
a.lb_tips3:setPosition(ccp(a.lb_tips3:getPositionX()-60,a.lb_tips3:getPositionY()))
a.lb_tips2:setPosition(ccp(a.lb_tips2:getPositionX()+10,a.lb_tips2:getPositionY()))
g.util.addLabelStrokeHex(a.lb_tips2,"4d2c0f")
g.util.addLabelStrokeHex(a.lb_tips3,"4d2c0f")
a.lb_times=a._ui:getUIByName("Label_times")
a.lb_tips2:setText(lang("raffle_must_get"))
a.lb_tips1:setVisible(false)
a.lb_tips2:setVisible(false)
a.lb_tips3:setVisible(false)
a.lb_times:setVisible(false)
a.btn_open1=a._ui:getUIByName("Button_buyMore")
a.btn_open10=a._ui:getUIByName("Button_open10")
a.btn_open1:setTouchEnabled(true)
a.btn_open10:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_open1:setVisible(true)
a._ui:getUIByName("Button_open1"):setVisible(false)
a.btn_open10:setVisible(false)
a.img_gold1=a._ui:getUIByName("Image_gold1")
a.img_gold10=a._ui:getUIByName("Image_gold10")
a.img_gold1:setVisible(false)
a.img_gold10:setVisible(false)
a.lb_num1=a._ui:getUIByName("Label_num1")
a.lb_num10=a._ui:getUIByName("Label_num10")
a.lb_num1:setVisible(false)
a.lb_num10:setVisible(false)
a._btn_buyAgain=a._ui:getUIByName("Panel_buyMore")
a.tabListUI=a._ui:getUIByName("ListView_4")
a.tabList=ListViewWithBaseCellAdapter:new()
a._ui:addEvent(a:_createEvent())
a._ui:addEvent(a:_createEvent2())
a._ui:addTouchBeginSoundMap(a:createTabSound())
a:setBtnVisible(false)
a:setOutSideClose(false)
a:blackBg()
a:updateLayer()
local b=g.resPathConst.PublicSource.."big/public_big_redhero.jpg"
a.img_bg:loadTexture(b)
a.img_bg:setPosition(ccp(a.img_bg:getPositionX()-4,a.img_bg:getPositionY()+44))
end
_B(_M,"whiteBg",7163,"playWhiteBg",5709)
function playJuanzhouRed(a,b)
local c=-22
local d=-12
local e=function()
a.panel_hide:setVisible(true)
b()
end
local f=function()
a.juanzhou_up:removeFromParentAndCleanup(true)
a.juanzhou_up=nil
a.juanzhou_up_2:removeFromParentAndCleanup(true)
a.juanzhou_up_2=nil
end
local h=function()
a.juanzhou_down:removeFromParentAndCleanup(true)
a.juanzhou_down=nil
end
UIEffectUtil:delayDoCallback(a._ui,0,function()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_RED1)end)
UIEffectUtil:delayDoCallback(a._ui,165,function()a:playWhiteBg()end)
UIEffectUtil:delayDoCallback(a._ui,155,e)
Logger.showInfo("playJuanzhouRed====")
a.juanzhou_bomb=g.uiEffectUtil:playArmature("hongjiangchouquTX_bomb",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),160,a._ui,30,cb3)
a.juanzhou_up=g.uiEffectUtil:playArmature("hongjiangchouquTX_up_1",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,20,f)
a.juanzhou_up_2=g.uiEffectUtil:playArmature("hongjiangchouquTX_up_2",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,20,f)
a.juanzhou_down=g.uiEffectUtil:playArmature("hongjiangchouquTX_down",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,10,h)
g.uiEffectUtil:playArmature("hongjiangchouquTX_fire_up",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,100)
g.uiEffectUtil:playArmature("hongjiangchouquTX_fire_down",nil,ccp(g.config.visibleSize.width/2+c,g.config.visibleSize.height/2+d),1,a._ui,10)
end
_B(_M,"playJuanzhou",8105,"setButtonsTouchable",2151,"startMotion",7780,"_createEvent2",5226,"createTabSound",3350,"_refresh",36,"_setData",6601,"_setListView",6472)
function updateFragNum(a)
if a.tfd_frag==nil then
return
end
local b=g.mainData.activityHunshiRaffleData:getCostDataByType(a._tp)
local c=b[2]
local d=g.mainData.bagData:getNumByTempId(c)
a.tfd_gold:setText(d)
end
_B(_M,"moveMotion",5475,"showItemsByStep2",5878)
function playLuckTip(a,b,c)
if not g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()then
a.label_luck:setVisible(false)
return
end
if a.item_tip~=nil then
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
end
a.item_tip=RaffleTipsItem:new()
local d=ccp(g.config.designSize.width/2,g.config.designSize.height/2)
local e,f=a.label_luck:getPosition()
local h=a.label_luck:getSize()
local i=a.label_luck:getParent():convertToWorldSpace(ccp(e+h.width/2,f+h.height*2))
i=a._ui:convertToNodeSpace(i)
a.item_tip:setAnchorPoint(ccp(0.5,0.5))
a.item_tip:setPosition(d)
a.item_tip:setZOrder(100)
a._ui:addChild(a.item_tip)
local j=function()
UIEffectUtil:playMoveTo(a.item_tip,1,20,i,function()
a.float_soundid=AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_FLOAT)
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
a:updateLuck(a._cur_luck,a.luck_per)
a.luck_per=a._cur_luck
end)
end
a.item_tip.tfd_baoji:setVisible(false)
a.item_tip:setData(b,c,j,1)
end
function _moveRewardMotion(a,b,c,d,e,f)
if d>#e then
a.tabList:setTouchMovedEnabled(true)
a:setButtonsTouchable(true)
f()
a:setBtnVisible(true)
if a.flag_first==true then
a:updateLuck(a.luck_per)
end
a.flag_first=false
local h=g.mainData.activityHunshiRaffleData:getDataByStr("eachScore")*(a._tp==3 and 10 or 1)
local i=1
a:playLuckTip(i,h)
Logger.showInfo("cur_boom--%s,%s",i,h)
return
end
local j=e[d]
local k=UIEffectUtil:playArmatureOnce("wupinhuode_wupindonghua_1",nil,ccp(85,65),1,j,nil,
function()
j:initItem()
end)
k:setScale(1.2)
local l=120
local m=120
local n=j:getPositionX()
local o=j:getPositionY()
j:setPosition(ccp(l,m))
local p=CCArray:create()
p:addObject(CCMoveTo:create(c/2,ccp(n,o)))
local q=CCCallFunc:create(function()
local a=UIEffectUtil:playArmatureOnce("wupinhuode_uibao_1",nil,ccp(85,65),2,j,2)
a:setScale(1.2)
end)
p:addObject(q)
local r=CCCallFunc:create(function()
j:setOpacity(255)
Logger.showInfo("celldatak--%s,%s",#e,j["data"])
local g=function()
d=d+1
a:_moveRewardMotion(b,c,d,e,f)
end
a:checkSpecialItem(index,j,g)
end)
p:addObject(r)
j:runAction(CCSequence:create(p))
end
_B(_M,"_sortPanel",8167,"checkSpecialItem",3771,"setRewardMoveMotion",7306)
function buyHandler(a)
if a._tp==1 then
if g.mainData.activityHunshiRaffleData:getCurGoldNum()+1>=g.mainData.activityHunshiRaffleData:getDaliyGoldCostMaxNum()then
local b=lang("gold_num_useup")
g.alertSuspend:showAlert(b)
return
end
end
if a.float_soundid then
AudioEngine.stopEffect(a.float_soundid)
end
a.lb_tips3:setVisible(false)
a.lb_tips2:setVisible(false)
a._proxy:sendTicketRaffleServer(a.pos,a._tp)
end
function updateCost(a)
local b=g.mainData.activityHunshiRaffleData:getCostDataByType(a._tp)
a.tfd_costgold:setText(b[3])
local c=TemplateItem:new(b[2])
if c.small_pic then
a.img_buy_one:loadTexture(c.small_pic)
a.img_have_gold:loadTexture(c.small_pic)
end
local d=g.mainData.bagData:getNumByTempId(b[2])
a.tfd_gold:setText(d)
if d<b[3]then
a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num1:setColor(ccc3(0xec,0xd7,0xb7))
end
end
function updateBtnInfo(a)
if a._tp==1 then
local b=g.mainData.activityHunshiRaffleData:getCurGoldNum()
local c=g.mainData.activityHunshiRaffleData:getDaliyGoldCostMaxNum()
a._btn_buyAgain:setTouchEnabled(c>b)
end
end
_B(_M,"timeendNoter",597,"cbRaffleSuccess",4503,"resetLayer",821,"removeAllItems",5152)
function updateLuck(a,b,c)
if not g.mainData.activityHunshiRaffleData:getInsideRewardIsOpen()then
a.label_luck:setVisible(false)
return
end
local d=b
Logger.showInfo("updateLuck--%s,%s",b,a._max_luck)
if b>=a._max_luck then
d=a._max_luck
end
a.probar_luck:setPercent(d/a._max_luck*100)
a.tfd_pro_luck:setText(b.."/"..a._max_luck)
if c~=nil then
local e={["label"]=a.tfd_pro_luck,["startNumber"]=c,["endNumber"]=b,["motionTime"]=0.5
,["motionSection"]=10,["maxScale"]=1.3,["strfmt"]="%d".."/"..a._max_luck}
g.numberUtil:numberMotion(e)
end
a.label_luck:setVisible(true)
a.lb_tips3:setVisible(false)
a.lb_tips2:setVisible(false)
end
function updateLayer(a)
a._max_luck=a._proxy:getMaxLuckNum()
a._cur_luck=(g.mainData.activityHunshiRaffleData:getDataByStr("curScore")or a._per_luck)
if#a.items<=6 then
a.tabListUI:setSize(CCSize(700,310))
a.tabListUI:setPosition(ccp(-220,-150))
a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,3,130,20)
else
a.tabListUI:setSize(CCSize(800,310))
a.tabListUI:setPosition(ccp(-390,-150))
a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,5,130,20)
end
local b=function()
a:startMotion()
end
if a.flag_first==true then
a:playJuanzhouRed(b)
else
b()
end
a:updateCost()
a:updateBtnInfo()
end
_B(_M,"blackBg",7026,"setBtnVisible",4114)
function getName(a)return g.panelNameConst.activityHunshiRewardPanel end
function backHandler(a)g.moduleManager.close(g.panelNameConst.activityHunshiRewardPanel)end
_B(_M,"dispose",6940) end)
_R("game/modules/activity/actHunshiRaffle/ActivityHunshiShelfCell",function(...) module(...,_SU"BaseUI",_PS)
playerTitleData=g.mainData.playerTitleData
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",3614,"createInstance",239,"initData",575,"getItemType",256,"setClickCallBack",549)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshi_recruit_missoncell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._lab_type=a.panel:getUIByName("Label_6")
a._btn_click=a.panel:getUIByName("Button_5")
a._red_point=a.panel:getUIByName("Image_buttonred_select")
a._lab_type:setText(a.data.reward_name)
a:refreshRedPoint()
end
function refreshRedPoint(a)
a._red_point:setVisible(g.mainData.activityHunshiRaffleData:checkTaskRedPointByType(a.data.type))
end
_B(_M,"setBtnSelectOrNor",3095,"setSelected",3956,"createTabSound",1913,"createEventTable",2594,"dispose",224) end)
_R("game/modules/activity/actIntegralExchange/ActIntegralExchangeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActIntegralExchangeProxy=_RM"activity.actIntegralExchange.ActIntegralExchangeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityNameItemCell=_RM"activity.cell.ActivityNameItemCell"
function ctor(a)a.proxy=ActIntegralExchangeProxy:ins()a:initlayour()end
function initlayour(a)
a.panel=g.baseJsonUI:new("UI_activity_integral_exchange_cell")
a:addChild(a.panel)
a.Label_gold_des1=a.panel:getUIByName("Label_gold_des1")
a.Label_goldNum=a.panel:getUIByName("Label_goldNum")
a.Label_gold_des2=a.panel:getUIByName("Label_gold_des2")
a.Label_tips2=a.panel:getUIByName("Label_tips2")
a.Label_integral_num=a.panel:getUIByName("Label_integral_num")
a.Label_number=a.panel:getUIByName("Label_number")
a.Button_get=a.panel:getUIByName("Button_get")
a.ListView_discount=a.panel:getUIByName("ListView_discount")
a.Label_tips2=a.panel:getUIByName("Label_tips2")
g.util.addLabelStroke(a.Label_gold_des1,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_goldNum,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_gold_des2,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_integral_num,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_number,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_tips2,ccc3(0,0,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_discount,ActivityNameItemCell,100,5,1,140,0)
end
_B(_M,"createTabEvent",2754,"createTabSound",1945)
function getReward(a)
if g.mainData.bagData:bagIsFullByBagReward(a.reward)then return end
local b=a.proxy:getVaRewardData()
local c=a.proxy:getCurIntegral()
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)then
local d=a:getCanBuyNum()
if d>1 then
local e=function(b)a:buyGift(b.num)end
g.moduleManager.open(g.panelNameConst.batchBuyPanel2,{id=a.id,rewardData=a.reward[1],
tips=string.format(lang("translate_1231"),d),maxNum=d,sureCb=e,title=lang("translate_1232")
})
else
a:buyGift(1)
end
else
g.alertSuspend:showAlert(lang("activity_2"))
end
end
function buyGift(a,b)
local c=function()
local c={}
for d,e in ipairs(a.reward)do
table.insert(c,{e[1],e[2],e[3]*b})
end
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
a:setBtnState()
a.fn()
end
a.proxy:integralExchange(a.id,c,a.integral,b)
end
function getCanBuyNum(a)
local b=a.proxy:getVaRewardData()or{}
local c=b[tostring(a.id)]
if not c then c=0 end
local d=a.exchange_num-c
local e=a.proxy:getCurIntegral()
local f=math.floor(e/a.integral)
if f>d then
return d
end
return f
end
function setData(a,b,c)
super.setData(a,b,c)
a.id=b["id"]
a.integral=b["integral"]
a.exchange_num=b["exchange_num"]
a.exchange_limit=b["exchange_limit"]
a.fn=b["fn"]
a.Label_integral_num:setText(a.integral)
a.Label_goldNum:setText(a.exchange_limit)
local d=a.proxy:getVaRewardData()or{}
local e=d[tostring(a.id)]
if not e then e=0 end
a.Label_number:setText(a.exchange_num-e.."/"..a.exchange_num)
a.reward=b["exchange_item"]
local f={}
for g=1,#a.reward do
f[g]={reward=a.reward[g],max=#a.reward,type=1,isShowName=true}
end
a._listViewAdapter:resetData(f)
a:setBtnState()
end
function setBtnState(a)
local b=a.proxy:getVaRewardData()
local c=a.proxy:getRechargeNum()
if b[tostring(a.id)]>=a.exchange_num or c<a.exchange_limit then
a.Button_get:setTouchEnabled(false)
g.util:shader(a.Button_get,1,true)
else
a.Button_get:setTouchEnabled(true)
g.util:shader(a.Button_get,0,true)
end
local d=a.proxy:getCurIntegral()
if d<a.integral then
a.Button_get:setTouchEnabled(false)
g.util:shader(a.Button_get,1,true)
end
end
_B(_M,"dispose",965) end)
_R("game/modules/activity/actIntegralExchange/ActIntegralExchangeItem",function(...) module(...,_SU"BaseUI",_PS)
ActIntegralExchangeCell=_RM"activity.actIntegralExchange.ActIntegralExchangeCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActIntegralExchangeProxy=_RM"activity.actIntegralExchange.ActIntegralExchangeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
a.proxy=ActIntegralExchangeProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initlayout()
a:initList()
a:setData()
g.mainData.actIntegralExchangeData:bindSetter("isrecharge",a._rechargeChange,a)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_integral_exchange")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_exchangeTimeDes=a.panel:getUIByName("Label_exchange_timeDes")
a.Label_exchange_time=a.panel:getUIByName("Label_exchange_time")
a.Label_activityTime=a.panel:getUIByName("Label_activityTime")
a.Button_explain=a.panel:getUIByName("Button_explain")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.Label_addUp_gold=a.panel:getUIByName("Label_addUp_gold")
a.Label_integralDes=a.panel:getUIByName("Label_integralDes")
a.Label_addUp_goldNum=a.panel:getUIByName("Label_addUp_goldNum")
a.Label_integral=a.panel:getUIByName("Label_integral")
a.ListView_rewardList=a.panel:getUIByName("ListView_discount")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.Label_addUp_gold,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_integralDes,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_activityTime,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_addUp_goldNum,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_integral,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_exchangeTimeDes,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_exchange_time,ccc3(0,0,0))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_activityTime,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_exchange_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
end
_B(_M,"_lessTimerChangeFunc1",1049)
function _lessTimerComplete1(a)
a._timeLblAdapter1:dispose()
a.Button_recharge:setTouchEnabled(false)
g.util:shader(a.Button_recharge,1,true)
end
function createTabEvent(a)
local b={}
b["Button_explain"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,28)end
b["Button_recharge"]=function(...)g.moduleManager.open(g.panelNameConst.vipPanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)
local b=a.proxy:getVaRewardData()
local c=a.db:getAllIds()
a.listDatas={}
for d,e in ipairs(c)do
local f=a.db:getRowById(e)
table.insert(a.listDatas,f)
if not b[tostring(f.id)]then
g.mainData.actIntegralExchangeData.va_reward[tostring(e)]=0
end
end
a._listViewAdapter:selectedIndex(1)
local h=a.db.endTime-g.timeManager:getServerTime()
a.Label_activityTime:setText(g.timeUtil:getDayTimeStringBySecond(h))
a._timeLblAdapter:setLessTime(h)
local i=a.db.endTime-86400-g.timeManager:getServerTime()
if i<0 then i=0 end
if i==0 then
a.Button_recharge:setTouchEnabled(false)
g.util:shader(a.Button_recharge,1,true)
else
a.Button_recharge:setTouchEnabled(true)
g.util:shader(a.Button_recharge,0,true)
end
a._timeLblAdapter1:setLessTime(i)
a:resetLabel()
a:resetListData()
end
function _rechargeChange(a)a:resetLabel()a:resetListData()end
function resetLabel(a)
a.Label_addUp_goldNum:setText(a.proxy:getRechargeNum())
a.Label_integral:setText(a.proxy:getCurIntegral())
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",523)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActIntegralExchangeCell,186,5,1,900,0)
end
_B(_M,"resetListData",1804)
function getListData(a)
local b=a.proxy:getVaRewardData()
for c,d in ipairs(a.listDatas)do
if d then
d.isGet=b[tostring(d.id)]>=d.exchange_num
d.fn=function()
a:resetLabel()
a:resetListData()end
end
end
a:sortByGet(a.listDatas)
return a.listDatas
end
_B(_M,"sortByGet",6286)
function dispose(a)
a.proxy=nil
if a._listViewAdapter then a._listViewAdapter:dispose()end
if a._timeLblAdapter then a._timeLblAdapter:dispose()end
if a._timeLblAdapter1 then a._timeLblAdapter1:dispose()end
g.mainData.actIntegralExchangeData:unbindSetter("isrecharge",a)
super.dispose(a)
end
_B(_M,"createInstance",239) end)
_R("game/modules/activity/actIntegralExchange/ActIntegralExchangeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function getCurIntegral(a)return g.mainData.actIntegralExchangeData.integral end
function getVaRewardData(a)return g.mainData.actIntegralExchangeData.va_reward end
function getRechargeNum(a)return g.mainData.actIntegralExchangeData.recharge end
function integralExchange(a,b,c,d,e)
local f=function(f,g)a:onIntegralExchange(f,g,b,c,d,e)end
g.network:sendMsg("activityIntegralExchange.integralExchange",f,{b,e})
end
function onIntegralExchange(a,b,c,d,e,f,h)
g.mainData.actIntegralExchangeData.integral=g.mainData.actIntegralExchangeData.integral-f*h
local i=a:getVaRewardData()
i[tostring(d)]=i[tostring(d)]+h
if e then e()end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_49]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_49)
end
function essentialData(a)return{g.mainData.actIntegralExchangeData}end end)
_R("game/modules/activity/actLanternRiddles/ActLanternRiddlesPanel",function(...) module(...,_SU"BasePanel",_PS)
ActLanternRiddlesProxy=_RM"activity.actLanternRiddles.ActLanternRiddlesProxy"
ListItem=_RM"activity.actLanternRiddles.RewardLanternItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
a.proxy=ActLanternRiddlesProxy:ins()
a:loadRes()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:loadRes()
a:initlayout()
a:initTimer()
a:refreshUI()
a:addNoter()
a:panelReady()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_Lanternriddles_main")
a:addWidget(a.layout)
a.panel_open=a.layout:getUIByName("Panel_start")
a.panel_end=a.layout:getUIByName("Panel_end")
a.lbl_subject=a.layout:getUIByName("Label_question")
a.btn_confirm=a.layout:getUIByName("Button_confirm")
a.Label_time=a.layout:getUIByName("Label_activityTime")
a.Label_time_end=a.layout:getUIByName("Label_activityTime_end")
a.lihui=a.layout:getUIByName("Panel_spine")
a:initLihui()
for b=1,3 do
a["lbl_answer"..b]=a.layout:getUIByName("Label_answer"..b)
a["img_answer"..b]=a.layout:getUIByName("Image_answer"..b)
a["img_answer"..b]:setTouchEnabled(true)
a["img_answer"..b].index=b
a["img_answer"..b]:loadTexture(string.format("%sbg/public_bg_datixuanze1.png",g.resPathConst.PublicSource))
local function c(b,c)
if c==TOUCH_EVENT_BEGAN then
elseif c==TOUCH_EVENT_ENDED then
a:touchAnswer(b)
end
end
a["img_answer"..b]:addTouchEventListener(c)
end
a.lbl_question_num=a.layout:getUIByName("Label_question_num")
a._listView_item=a.layout:getUIByName("ListView_answer_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ListItem,80,5,1,80,0)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function initTimer(a)
local b=a.proxy:getTimeLeft()
a.Label_time:setText(g.timeUtil:getTimeString(b))
a.Label_time_end:setText(g.timeUtil:getTimeString(b))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
a._timeLblAdapterEnd=LessTimeLabelAdapter:new()
a._timeLblAdapterEnd:regInfo(a.Label_time_end,a._lessTimerChangeFuncEnd,a,a._lessTimerCompleteEnd,a)
a._timeLblAdapterEnd:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",2691,"_lessTimerComplete",168,"_lessTimerChangeFuncEnd",2691)
function _lessTimerCompleteEnd(a)a:removeTimeEnd()end
_B(_M,"removeTime",2120)
function removeTimeEnd(a)
if a._timeLblAdapterEnd then
a._timeLblAdapterEnd:dispose()
a._timeLblAdapterEnd=nil
end
end
function refreshUI(a)
local b=a.proxy:getSubjectTab().progress
a.panel_open:setVisible(b<#a.proxy:getInfo())
a.panel_end:setVisible(b>=#a.proxy:getInfo())
local c=a.proxy:getSubject()
a.lbl_subject:setText(c.question)
a.lbl_answer1:setText(c.answer1)
a.lbl_answer2:setText(c.answer2)
a.lbl_answer3:setText(c.answer3)
local d=a.proxy:getSubjectTab().tab_index
local e=#a.proxy:getInfo()
a.lbl_question_num:setText(string.format(lang("translate_2429"),d,e))
local f=math.min(#a.proxy:getDbData(),a.proxy:getDayPass())
a.reward=a.proxy:getDbData()[f]["question_reward"..math.min(d,e)]
a._listViewAdapter:resetData(a.reward)
end
function initLihui(a)
local b=1431
a.spine=g.spineSpriteManager:getLihuiSprite(b)
a.lihui:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
_B(_M,"loadRes",2,"removeRes",2)
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_confirm"]=function()a:answer()end
b["Button_introduction"]=function()a:introduction()end
return b
end
function resetAnsImg(a)
for b=1,3 do
a["img_answer"..b]:loadTexture(string.format("%sbg/public_bg_datixuanze1.png",g.resPathConst.PublicSource))
end
end
function touchAnswer(a,b)
a:resetAnsImg()
b:loadTexture(string.format("%sbg/public_bg_datixuanze2.png",g.resPathConst.PublicSource))
a.choose_index=b.index
end
function answer(a)
if not a.proxy:checkIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if not a.choose_index then
g.alertSuspend:showAlert(lang("translate_2431"))
return
end
local b=a.choose_index
a.choose_index=nil
a:resetAnsImg()
local c=a.proxy:getSubjectTab().subject_id
g.network:sendMsg(g.netConst.CS_ACTIVITY_LANTERN_RIDDLE_ANSWER,function(b,c)
a:answerCallBack(b)
end,{c,b})
end
function answerCallBack(a,b)
local c=a.proxy:getSubjectTab().tab_index
local d=g.actLanternRiddlesConst.ANSWER_TAB[b]
if d then
if d==g.actLanternRiddlesConst.OBJECT_INDEX_WRONG then
g.alertSuspend:showAlert(lang("translate_2432"))
return
end
if d==g.actLanternRiddlesConst.OBJECT_WRONG then
g.alertSuspend:showAlert(lang("translate_2433"))
a:resetDataAndUI(c,d)
return
end
if d==g.actLanternRiddlesConst.OBJECT_RIGHT then
g.rewardManager:addRewardsByFixTb(a.reward,false)
local function e()
a:resetDataAndUI(c,d)
if c>=#a.proxy:getInfo()then
g.alertSuspend:showAlert(lang("translate_2434"))
local b=a.proxy:getDayPass()
local e=a.proxy:getDbData()[b].bonus
g.rewardManager:addRewardsByFixTb(e,false)
g.util:performWithDelay(a,function(...)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
end,0)
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=a.reward,closeCb=e})
end
end
end
function resetDataAndUI(a,b,c)a.proxy:resetStageBySingleSub(b,c)a:refreshUI()end
function infoChanged(a)
if not a.proxy:getInfoChanged()then
return
end
a.proxy:checkDataAvialable(function()
g.alertSuspend:showAlert(lang("translate_2435"))
a:refreshUI()
end)
end
function introduction(a)g.moduleManager.open(g.panelNameConst.introductionPanel,64)end
function getName(a)return g.panelNameConst.actLanternRiddlesPanel end
function addNoter(a)a.proxy:bindSetter("info_changed",a.infoChanged,a)end
function removeNoter(a)a.proxy:unbindSetter("info_changed",a)end
function dispose(a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
end
a:removeTime()
a:removeTimeEnd()
a:removeNoter()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activity/actLanternRiddles/ActLanternRiddlesProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actLanternRiddlesData}end
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_LANTERN_RIDDLE_GETINFO end
function parseData(a,b)g.mainData.actLanternRiddlesData:parseData(b)end
function getSubjectTab(a)
local b=g.mainData.actLanternRiddlesData:getInfo()
local c=nil
local d=0
local e=0
for f,h in ipairs(b)do
c=h.id
e=f
local i=h.stage
if i==g.actLanternRiddlesConst.OBJECT_WRONG or i==g.actLanternRiddlesConst.OBJECT_NOT_READ then
break
end
d=d+1
end
return{subject_id=c,progress=d,tab_index=e}
end
function getSubject(a)
local b=tonumber(a:getSubjectTab().subject_id)
return g.databaseManager.activityLanternRiddlesReader:getRowById(b)
end
function getDbData(a)return g.mainData.actLanternRiddlesData:getDbData()end
function resetStageBySingleSub(a,b,c)
g.mainData.actLanternRiddlesData:resetStageBySingleSub(b,c)
end
function getActStartTime(a)return g.mainData.actLanternRiddlesData:getActStartTime()end
function getActEndTime(a)return g.mainData.actLanternRiddlesData:getActEndTime()end
function getDayPass(a)
local b=g.timeUtil:getToday0AmTimeStamp(a:getActStartTime())
local c=g.timeManager:getServerTime()-b
local d=math.ceil(c/86400)
return d
end
_B(_M,"getTimeLeft",2746)
function getInfo(a)return g.mainData.actLanternRiddlesData:getInfo()end
function getInfoChanged(a)return g.mainData.actLanternRiddlesData:getInfoChanged()end
function checkIsOpen(a)return g.mainData.actLanternRiddlesData:checkIsOpen()end
function bindSetter(a,b,c,d)g.mainData.actLanternRiddlesData:bindSetter(b,c,d)end
function unbindSetter(a,b,c)g.mainData.actLanternRiddlesData:unbindSetter(b,c)end end)
_R("game/modules/activity/actLanternRiddles/RewardLanternItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",982,"initlayout",2)
function setData(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activity/actLimit/ActLimitCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActLimitItemCell=_RM"activity.actLimit.ActLimitItemCell"
ActLimitProxy=_RM"activity.actLimit.ActLimitProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActLimitProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_limitItem")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_now=a.panel:getUIByName("Label_now")
a.lb_gang=a.panel:getUIByName("Label_gang")
a.lb_total=a.panel:getUIByName("Label_total")
a.listView_show=a.panel:getUIByName("ListView_4")
a.btn_have=a.panel:getUIByName("Button_have")
a.btn_have:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_show,ActLimitItemCell,80,5,1,80,0)
a:initIcon()
end
function initIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(644,66))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_have"]=function()a:onClick()end
return b
end
_B(_M,"createTabSound",1951)
function setData(a,b)
a.id=b["id"]
a.title=b["title"]
a.condition=b["condition"]
a.reward=b["reward"]
a.linkId=b["link_target_id"]
a.linkData=b["link_target_data"]
a.lb_title:setText(a.title)
a.lb_total:setText(a.condition)
a.curNum=a.proxy:getCurNum()
if a.condition<a.curNum then
a.curNum=a.condition
end
a.lb_now:setText(a.curNum)
a:setBtnState()
a:setListView()
end
function onClick(a)
local b=function()
if a.proxy:getActEndTime()<=0 then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.curNum==a.condition then
local b=function()
a:setBtnState()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
g.rewardManager:addRewardsByFixTb(a.reward,false)
end
a.proxy:getReward(a.condition,b)
else
g.linkTargetManager:linkById(a.linkId,a.linkData,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
end
g.festivalManager:updateRemoteCsv(b)
end
function setBtnState(a)
if a.proxy:checkRewardIsGetByConditionId(a.condition)then
a.icon:setVisible(true)
a.btn_have:setVisible(false)
else
a.icon:setVisible(false)
a.btn_have:setVisible(true)
end
end
_B(_M,"setListView",783,"dispose",3792) end)
_R("game/modules/activity/actLimit/ActLimitCopyItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActLimitCell=_RM"activity.actLimit.ActLimitCell"
ActLimitProxy=_RM"activity.actLimit.ActLimitProxy"
function ctor(a,b)
a.actId=b
a.proxy=ActLimitProxy:ins()
a.proxy:checkDataAvialable(function(...)
if a.proxy:getActEndTime()<0 and a.proxy.isOver then
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_LIMIT,function()a:dataReady()a.proxy.isOver=false end,a.proxy.isOver)
else
a:dataReady()
end
end)
end
function dataReady(a)
a.proxy:setLimitData()
a.type=a.proxy:getType()
a:initLayout()
a:addNoter()
end
function addNoter(a)regNotification(g.netConst.SC_ACTIVITY_LIMIT_ADDNUM,a.resetLimitNum,a)end
function removeNoter(a)removeNotification(g.netConst.SC_ACTIVITY_LIMIT_ADDNUM,a)end
_B(_M,"resetLimitNum",595)
function initLayout(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT)
a.panel=g.baseJsonUI:new("UI_activity_limit")
a:addChild(a.panel)
a.img_title=a.panel:getUIByName("Image_title")
a.lb_table=a.panel:getUIByName("Label_title")
a.lb_left=a.panel:getUIByName("Label_left")
a.lb_time=a.panel:getUIByName("Label_time")
a.listView_show=a.panel:getUIByName("ListView_4")
local b=g.databaseManager.activityReader:getInfoById(a.actId)
a.lb_table:setText(b["des"])
a:initList()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
end
function getLessTime(a)
local b=a.db:getRowById(a.type)
return a.db.startTime+b["end_time"]-g.timeManager:getServerTime()
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",1302)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_show,ActLimitCell,130,5,1,130,0)
a:setList()
end
_B(_M,"setList",1804,"resetItem",604)
function getListData(a)
local b={}
local c=a.db:getRowById(a.type)
local d=c["title"]
local e=c["condition"]
local f=function()a:setList()end
for g,h in ipairs(e)do
local i={}
i["id"]=g
i["type"]=a.type
i["title"]=d[g]
i["condition"]=h
i["reward"]=c["reward"..g]
i["link_target_id"]=c["link_target_id"]
i["link_target_data"]=c["link_target_data"]
i.isGet=a.proxy:checkRewardIsGetByConditionId(h)
i.cbFn=f
b[g]=i
end
a:sortByGet(b)
return b
end
_B(_M,"sortByGet",6286,"createInstance",239,"dispose",2920) end)
_R("game/modules/activity/actLimit/ActLimitItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506,"createIcon",6116) end)
_R("game/modules/activity/actLimit/ActLimitProxy",function(...) module(...,_SC"BaseProxy",_PS)
id=nil
num=nil
reward_record=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._timerId=-1
a.types={}
a.types[1]=g.activityConst.ACTIVITY_13
a.types[2]=g.activityConst.ACTIVITY_14
a.types[3]=g.activityConst.ACTIVITY_15
a.types[4]=g.activityConst.ACTIVITY_17
local b=function(b)a:onAddNum(b)end
g.network:ins():regPushCallback(g.netConst.SC_ACTIVITY_LIMIT_ADDNUM,b)
end
function onAddNum(a,b)
local c=g.mainData.activityData:getLimitData()
if c.id==b[1]then
c.num=c.num+b[2]
a:setLimitData()
a:resetRpState()
sendNotification(g.netConst.SC_ACTIVITY_LIMIT_ADDNUM)
end
end
function resetRpState(a)
g.actRedPointManager.rpNodes[a.types[a.id]]:clearState()
g.actRedPointManager:setActBtnRp(a.types[a.id])
end
function getReward(a,b,c)
local d=function(d,e)a:getRewardHandler(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_LIMIT_GETREWARD,d,{b})
end
function getRewardHandler(a,b,c,d,e)
if b=="ok"then
table.insert(a.reward_record,d)
a:resetRpState()
if e then e()end
end
end
function setLimitData(a)
local b=g.mainData and g.mainData.activityData and g.mainData.activityData:getLimitData()
if type(b)~="table"then return end
for c,d in pairs(b)do
a[c]=d
end
end
_B(_M,"getCurNum",93)
function getType(a)return a.id end
function checkRewardIsGetByConditionId(a,b)
local c=a.reward_record
for d,e in pairs(c)do
if e==b then
return true
end
end
return false
end
function closeAct(a)
if a.isTimeOver then
a.isOver=true
end
end
_B(_M,"removeTime",3075)
function getActEndTime(a)
if a.id==nil then return 0 end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT)
local c=b:getRowById(a.id)
return b.startTime+c["end_time"]-g.timeManager:getServerTime()
end
function checkShowRedPointById(a,b)
a:setLimitData()
if a.id==b then
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT)
if not c or next(c)then return false end
local d=c:getRowById(a.id)
for e,f in ipairs(d["condition"])do
if a.num>=f and not a:checkIsGetByConditionId(f)then
return true
end
end
end
return false
end
function checkIsGetByConditionId(a,b)
if not a.reward_record then return false end
for c,d in pairs(a.reward_record)do
if d==b then
return true
end
end
return false
end
_B(_M,"essentialData",37) end)
_R("game/modules/activity/actLimit/ActLimitTavernCell",function(...) module(...,_SM"activity.actLimit.ActLimitCell",_PS)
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
a.btn_goto:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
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
a.icon:setPosition(ccp(639,65))
a:addChild(a.icon)
a.icon:setVisible(false)
end
_B(_M,"createTabEvent",4198,"createTabSound",3359)
function onClick(a)
if a.proxy:getActEndTime()<=0 then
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
a.proxy:getReward(a.condition,b)
else
end
end
function onGoto(a)
if a.proxy:getActEndTime()<=0 then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.linkTargetManager:linkById(a.linkId,a.linkData,function()
g.moduleManager.close(g.panelNameConst.activityPanel)end)
end
_B(_M,"setData",7980,"closeItems",4346)
function setBtnState(a)
if a.proxy:checkRewardIsGetByConditionId(a.condition)then
a.icon:setVisible(true)
a.btn_have:setVisible(false)
else
a.icon:setVisible(false)
a.btn_have:setVisible(true)
end
local b=""
if a.curNum==a.condition then
b=lang("activity_5")
a.btn_goto:setVisible(false)
else
b=lang("activity_4")
a.btn_have:setVisible(false)
a.btn_goto:setVisible(true)
end
end
_B(_M,"dispose",978) end)
_R("game/modules/activity/actLimit/ActLimitTavernItem",function(...) module(...,_SM"activity.actLimit.ActLimitCopyItem",_PS)
ActLimitTavernCell=_RM"activity.actLimit.ActLimitTavernCell"
function initLayout(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_LIMIT)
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
a:initList()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_show,ActLimitTavernCell,166,5,1,730,0)
a:setList()
end end)
_R("game/modules/activity/actLimitRechargeDouble/ActLimitRechargeDoublePanel",function(...) module(...,_SU"BaseUI",_PS)
ActLimitRechargeDoubleCell=_RM"activity.actLimitRechargeDouble.cell.ActLimitRechargeDoubleCell"
ActLimitRechargeDoubleProxy=_RM"activity.actLimitRechargeDouble.ActLimitRechargeDoubleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActLimitRechargeDoubleProxy:ins()
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE,function()
a:dataReady()
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE)
a.proxy:resetRpState()
a:initlayout()
local b=a.db:getAllIds()
a.maxNum=#b
a.dateTab={}
a:resetListData()
end
function resetListData(a)
for b=1,a.maxNum do
local c=a.db:getRowById(b)
c.fn=function()a:resetListData()end
a.dateTab[b]=c
local d=a.proxy:checkGetStateByIdx(a.dateTab[b]["recharge"])
a.dateTab[b]["isGet"]=d==2
a.dateTab[b]["isReceive"]=d
if d==1 then
a.dateTab[b]["isReceive"]=1
elseif d==2 then
a.dateTab[b]["isReceive"]=-1
end
end
a:sortByGet(a.dateTab)
a._listViewAdapter:resetData(a.dateTab)
end
function sortByGet(a,b)
table.sort(b,function(a,b)
if a.isReceive~=b.isReceive then
return a.isReceive>b.isReceive
end
if a.isGet~=b.isGet then
if b.isGet then
return true
end
if a.isGet then
return false
end
end
return a.id<b.id
end)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_rechargeDouble")
a:addChild(a.panel)
a.ListView_reward=a.panel:getUIByName("ListView_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ActLimitRechargeDoubleCell,166,5,1,166,0)
local b=a.panel:getUIByName("Label_time")
local c=a.panel:getUIByName("Label_lingqu_des")
a.label_convertTime=a.panel:getUIByName("Label_lingqu_time")
a.label_actTime=a.panel:getUIByName("Label_activityTime")
g.util.addLabelStroke(a.label_convertTime,ccc3(0,0,0))
g.util.addLabelStroke(a.label_actTime,ccc3(0,0,0))
g.util.addLabelStroke(b,ccc3(0,0,0))
g.util.addLabelStroke(c,ccc3(0,0,0))
a:initTimer()
end
function initTimer(a)
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.label_convertTime,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter1:setLessTime(a.db.endTime-g.timeManager:getServerTime())
a._timeLblAdapter2=LessTimeLabelAdapter:new()
a._timeLblAdapter2:regInfo(a.label_actTime,a._lessTimerChangeFunc,a,a._lessTimerComplete2,a)
a._timeLblAdapter2:setLessTime(a.db.endTime-g.timeManager:getServerTime()-86400)
end
_B(_M,"_lessTimerChangeFunc",1858,"_lessTimerComplete",4262)
function resetItem(a)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE,function()
if a._listViewAdapter then
a._listViewAdapter:selectedIndex(1)
end
end)
end
_B(_M,"createInstance",239,"dispose",3552) end)
_R("game/modules/activity/actLimitRechargeDouble/ActLimitRechargeDoubleProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",1011)
function getNetData(a)return g.mainData.activityData:getLimitActRechargeDoubleData()end
function getRewardMaxNum(a)return#a:getVaReward()end
function doGetReward(a,b,c)
local d=function(b,d)a:onReceiveReward(b,d,idx,c)end
a.rechargeNum=b
g.network:sendMsg(g.netConst.CS_ACTIVITY_RECHARGE_DOUBLE_GETREWARD,d,{b})
end
function onReceiveReward(a,b,c,d,e)
if b=="ok"then
local f=a:getNetData()
local h=tostring(a.rechargeNum)
if f[h]then
f[h]=2
end
if e then e()end
a:resetRpState()
elseif b=="time"then
g.alertSuspend:showAlert(lang("activity_10"))
end
end
function resetRpState(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_50]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_50)
end
function checkGetStateByIdx(a,b)
local c=a:getNetData()
if c[tostring(b)]then return c[tostring(b)]end
return 0
end
function checkLimitActState(a)
local b=a:getNetData()
local c=0
for d,e in pairs(b)do
if e==1 then
return true
end
end
return false
end end)
_R("game/modules/activity/actLimitRechargeDouble/cell/ActLimitRechargeDoubleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActLimitRechargeDoubleProxy=_RM"activity.actLimitRechargeDouble.ActLimitRechargeDoubleProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActLimitRechargeDoubleProxy:ins()
a:initlayout()
end
function initlayout(a)
a.items={}
a.panel=g.baseJsonUI:new("UI_activity_rechargeDouble_cell")
a:addChild(a.panel)
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a.label_num=a.panel:getUIByName("Label_num")
a.progress=a.panel:getUIByName("Label_progress")
a.getBtn=a.panel:getUIByName("Button_get")
a.rechargeBtn=a.panel:getUIByName("Button_recharge")
a.getFlag=a.panel:getUIByName("Image_received")
a.rechargeFlag=a.panel:getUIByName("Image_discountBg")
a.getBtn:setVisible(false)
a.getFlag:setVisible(false)
end
_B(_M,"createTabEvent",4776,"createTabSound",3361)
function onGet(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_RECHARGE_DOUBLE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
end
a:getReward()
g.festivalManager:updateRemoteCsv(b)
end
function getReward(a)
local b=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.fn then a.fn()end
a:setCellState()
end
a.proxy:doGetReward(a.rechargeNum,b)
end
function setData(a,b,c)
super.setData(a,b,c)
a.id=b["id"]or 1
a.rechargeNum=b["recharge"]or 0
a.reward=b["reward"]or{}
a.fn=b["fn"]
a:closeItems()
a.label_num:setText(a.rechargeNum)
a:createIcon(a.reward)
a:setCellState()
end
function setCellState(a)
local b=a.proxy:getNetData()
local c=b[tostring(a.rechargeNum)]or 0
local d="0/1"
if c==0 then
a.getBtn:setVisible(false)
a.rechargeBtn:setVisible(true)
a.rechargeFlag:setVisible(true)
a.getFlag:setVisible(false)
elseif c==1 then
a.rechargeBtn:setVisible(false)
a.rechargeFlag:setVisible(false)
a.getBtn:setVisible(true)
a.getFlag:setVisible(false)
elseif c==2 then
a.getBtn:setVisible(false)
a.rechargeFlag:setVisible(false)
a.rechargeBtn:setVisible(false)
a.getFlag:setVisible(true)
d="1/1"
end
a.progress:setText(d)
end
function createIcon(a,b)
if not b or type(b)~="table"then b={}end
for c=1,#b do
local d=g.priceIconFactory:createIconByTable(b[c],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if d then
a:addChild(d)
local e=30+(120*(c-1))
d:setPosition(ccp(e,13))
a.items[c]=d
end
end
end
_B(_M,"closeItems",4346,"dispose",1663) end)
_R("game/modules/activity/actLimitSingleRecharge/ActLimitSingleRechargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActLimitSingleRechargeProxy=_RM"activity.actLimitSingleRecharge.ActLimitSingleRechargeProxy"
function ctor(a)
a.proxy=ActLimitSingleRechargeProxy:ins()
a.items={}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_time_limit_recharge_cell")
a:addChild(a.panel)
a.image_reward1=a.panel:getUIByName("Image_reward1")
a.image_line=a.panel:getUIByName("Image_line")
a.label_times=a.panel:getUIByName("Label_times")
a.panel_reward2=a.panel:getUIByName("Panel_reward2")
a.button_recharge=a.panel:getUIByName("Button_recharge")
a.button_get=a.panel:getUIByName("Button_get")
a.label_get=a.panel:getUIByName("Label_get")
a.label_recharge=a.panel:getUIByName("Label_recharge")
a.image_reset=a.panel:getUIByName("Image_reset")
g.util.addLabelStroke(a.label_times,ccc3(0,0,0))
g.util.addLabelStroke(a.label_recharge,ccc3(0,0,0))
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
_B(_M,"createTabSound",3371,"createTabEvent",4201)
function setData(a,b,c)
super.setData(a,b,c)
a.rechargeId=b["id"]
a.rewardInfo=a.proxy:getRewardInfoById(a.rechargeId)
a:createIcon1(b)
a:createIcon2(b)
a:setCellState()
end
function createIcon1(a,b)
if a.item1 then a.item1:removeFromParentAndCleanup(true)end
a.item1=g.priceIconFactory:createIconByTable(b["reward1"][1],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.item1:setAnchorPoint(CCPoint(.5,.5))
a.image_reward1:addChild(a.item1)
end
function createIcon2(a,b)
for c,d in ipairs(a.items)do
d:removeFromParentAndCleanup(true)
end
a.items={}
for e=1,#b["reward2"]do
local f=g.priceIconFactory:createIconByTable(b["reward2"][e],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if f then
a.panel_reward2:addChild(f)
local h=(100*(e-1))
f:setPosition(ccp(h,0))
a.items[e]=f
end
end
end
function setCellState(a)
a.button_recharge:setVisible(true)
a.button_get:setVisible(true)
a.state=1
if a.rewardInfo["recharge_num"]>0 and a.rewardInfo["recieve_num"]<a.rewardInfo["recharge_num"]then
a.state=2
end
if a.rewardInfo["recieve_num"]>=a.data["times"]then
a.state=3
end
local b=(a.state==1)
if b then
a.label_recharge:setText(a.data.recharge..lang("ui_49"))
else
a.label_get:setText(lang("friend_5"))
end
a.button_recharge:setVisible(b)
a.button_get:setVisible(not b)
if a.state==3 then
g.util:shader(a.button_get,1)
a.button_get:setTouchEnabled(false)
a.label_get:setText(lang("ui_627"))
else
g.util:shader(a.button_get,0)
a.button_get:setTouchEnabled(true)
end
local c=a.data.reset_type==1
a.image_reset:setVisible(c)
local d=a.data.times
if c then
a.label_times:setText(string.format(lang("translate_2659"),d-a.rewardInfo["recieve_num"],d))
else
a.label_times:setText(string.format(lang("translate_2660"),d-a.rewardInfo["recieve_num"],d))
end
end
function onRecharge(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
function onGetReward(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local b=function()
a.rewards=g.util:mergeTable(a.data["reward1"],a.data["reward2"])
g.rewardManager:addRewardsByFixTb(a.rewards,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.rewards)
a:setCellState()
end
a.proxy:recieveReward(a.rechargeId,b)
end
_B(_M,"dispose",965) end)
_R("game/modules/activity/actLimitSingleRecharge/ActLimitSingleRechargeItem",function(...) module(...,_SU"BaseUI",_PS)
ActLimitSingleRechargeCell=_RM"activity.actLimitSingleRecharge.ActLimitSingleRechargeCell"
ActLimitSingleRechargeProxy=_RM"activity.actLimitSingleRecharge.ActLimitSingleRechargeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)a.proxy=ActLimitSingleRechargeProxy:ins()a:dataReady()end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)
a:initPanel()
a:resetList()
g.mainData.actLimitSingleRechargeData:bindSetter("isRechargeChange",a._rechargeChange,a)
end
_B(_M,"_rechargeChange",173)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_activity_time_limit_recharge")
a:addChild(a.panel)
a.listView_reward=a.panel:getUIByName("ListView_reward")
a.label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.label_time,ccc3(0,0,0))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_reward,ActLimitSingleRechargeCell,130,5,1,900,0)
local b=a.db.endTime-g.timeManager:getServerTime()
a.label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter1:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",2689,"_lessTimerComplete",524)
function resetList(a)
local b=a.proxy:getDbdata()
local c={}
for d,e in ipairs(b)do
e["info"]=a.proxy:getRewardInfoById(e["id"])
c[d]=e
end
a:sortByGet(c)
a._listViewAdapter:resetData(c)
end
function sortByGet(a,b)
table.sort(b,function(a,b)
if(a["info"]["recieve_num"]<a["info"]["recharge_num"])~=(b["info"]["recieve_num"]<b["info"]["recharge_num"])then
if(b["info"]["recieve_num"]<b["info"]["recharge_num"])then
return false
end
if(a["info"]["recieve_num"]<a["info"]["recharge_num"])then
return true
end
end
if(a["info"]["recieve_num"]==a["times"])~=(b["info"]["recieve_num"]==b["times"])then
if(b["info"]["recieve_num"]==b["times"])then
return true
end
if(a["info"]["recieve_num"]==a["times"])then
return false
end
end
if tonumber(a.id)~=tonumber(b.id)then
return tonumber(a.id)<tonumber(b.id)
end
end)
end
function dispose(a)
g.mainData.actLimitSingleRechargeData:unbindSetter("isRechargeChange",a)
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a._timeLblAdapter1:dispose()
a._timeLblAdapter1=nil
end
_B(_M,"createInstance",239) end)
_R("game/modules/activity/actLimitSingleRecharge/ActLimitSingleRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",2)
function getDbdata(a)
if a.dateTab then return a.dateTab end
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)
local b=a.db:getAllIds()
a.dateTab={}
for c,d in ipairs(b)do
a.dateTab[c]=a.db:getRowById(d)
end
return a.dateTab
end
function recieveReward(a,b,c)
local d=function(d,e)a:onReceiveReward(d,e,b,c)end
g.network:sendMsg("timeLimitRecharge.recieveReward",d,{b})
end
function onReceiveReward(a,b,c,d,e)
if b=="ok"then
g.mainData.actLimitSingleRechargeData:setRecieveNumById(d)
if e then e()end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_59]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_59)
end
end
function getRewardInfoById(a,b)
return g.mainData.actLimitSingleRechargeData:getRewardInfoById(b)
end end)
_R("game/modules/activity/actLoginReward/ActivityLoginRewardCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityLoginRewardProxy=_RM"activity.actLoginReward.ActivityLoginRewardProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3177,"initlayout",8059,"onChooseCall",6549,"createTabSound",1945)
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.LOGINREWARD)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a.proxy:make(a.login_num,function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end)
end
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"setData",7893,"closeItems",4346,"setBtnState",7329,"dispose",3554) end)
_R("game/modules/activity/actLoginReward/ActivityLoginRewardItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityRewardCell=_RM"activity.actLoginReward.ActivityLoginRewardCell"
ActivityLoginRewardProxy=_RM"activity.actLoginReward.ActivityLoginRewardProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityLoginRewardProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.LOGINREWARD,function()a:dataReady()end)
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.LOGINREWARD)
a:initlayout()
a:initList()
a:setData()
a:addNoter()
end
function addNoter(a)regNotification(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE,a.setData,a)end
function removeNoter(a)removeNotification(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE,a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_login")
a:addChild(a.panel)
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
a.Label_time=a.panel:getUIByName("Label_activityTime")
a.image_title=a.panel:getUIByName("Image_title")
a.label_des=a.panel:getUIByName("Label_des")
local b=a.db:getRowById(1)
if b.des_spec then
a.label_des:setText(b.des_spec)
end
if b.art then
local c=string.format("%sactivity/%s.png",g.resPathConst.UiSource,b.art)
a.image_title:loadTexture(c)
end
local d=a.db.endTime-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(d)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(d)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524,"initList",5088,"resetItem",2590,"getListData",5098,"setData",2590,"createInstance",239,"dispose",4148) end)
_R("game/modules/activity/actLoginReward/ActivityLoginRewardProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",678)
function getMonthSignNum(a)
local b=g.mainData.activityData:getLoginRewardData()
return b.login_num or 0
end
function getMaked(a)local b=g.mainData.activityData:getLoginRewardData()return b.maked or 0 end
function make(a,b,c,d)
local e=function(d,e)a:onMake(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE,e,{b,d})
end
function onMake(a,b,c,d,e)
local f=a:getMaked()
table.insert(f,d)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_1]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_1)
if e then e()end
sendNotification(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE)
end
function checkShowRedPoint(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_1)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not g.festivalManager:isOpen(g.festivalConst.LOGINREWARD)then
return false
end
for c=1,a:getMonthSignNum()do
if not a:checkMakedByDay(c)then
local d=g.festivalManager:getDb(g.festivalConst.LOGINREWARD)
if d then
local e=d:getAllIds()
return#e>=c
end
return false
end
end
return false
end
_B(_M,"checkMakedByDay",3395) end)
_R("game/modules/activity/actLoginReward1/ActivityLoginRewardCell_1",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityLoginRewardProxy=_RM"activity.actLoginReward1.ActivityLoginRewardProxy_1"
_B(_M,"ctor",3177)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_loginCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_num=a.panel:getUIByName("Panel_num")
a.Button_get=a.panel:getUIByName("Button_get")
a.Image_itemBg=a.panel:getUIByName("Image_itemBg")
a.Label_progress=a.panel:getUIByName("Label_progress")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(789,66))
a:addChild(a.icon)
a.icon:setVisible(false)
a.dayImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.dayImg:setPosition(ccp(0,0))
a.dayImg:setScale(0.8)
a.Panel_num:addChild(a.dayImg)
end
_B(_M,"createTabSound",1945)
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.LOGINREWARD_1)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
a.proxy:make(a.login_num,function()a:setBtnState()g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end)
end
g.festivalManager:updateRemoteCsv(b)
end
function setData(a,b)
a.reward=b["reward"]
a.login_num=b["days"]
a.dayImg:setText(a.login_num)
local c=a.proxy:getMonthSignNum()
if c>a.login_num then
c=a.login_num
end
a.Label_progress:setText(string.format("%s/%s",c,a.login_num))
a._listViewAdapter:regUI(a._list_view,ActivityItemCell,100,5,1,105,0)
local d={}
for e=1,#a.reward do
d[e]={reward=a.reward[e],max=#a.reward,type=1,isShowName=false}
end
a:setBtnState()
end
_B(_M,"closeItems",4346,"setBtnState",7329,"dispose",965) end)
_R("game/modules/activity/actLoginReward1/ActivityLoginRewardItem_1",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityRewardCell=_RM"activity.actLoginReward1.ActivityLoginRewardCell_1"
ActivityLoginRewardProxy=_RM"activity.actLoginReward1.ActivityLoginRewardProxy_1"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityLoginRewardProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.LOGINREWARD_1,function()a:dataReady()end)
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.LOGINREWARD_1)
a:initlayout()
a:initList()
a:setData()
a:addNoter()
end
function addNoter(a)regNotification(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE_1,a.setData,a)end
function removeNoter(a)removeNotification(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE_1,a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_login")
a:addChild(a.panel)
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
a.Label_time=a.panel:getUIByName("Label_time")
local b=a.db.endTime-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("avtivity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524,"initList",5088,"resetItem",2590,"getListData",5098,"setData",2590,"createInstance",239)
function dispose(a)
a._timeLblAdapter1:dispose()
a.db=nil
a:removeNoter()
a.proxy=nil
a._listViewAdapter:dispose()
super.dispose(a)
end end)
_R("game/modules/activity/actLoginReward1/ActivityLoginRewardProxy_1",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",678)
function getMonthSignNum(a)
local b=g.mainData.activityData:getLoginRewardData_1()
return b.login_num or 0
end
function getMaked(a)
local b=g.mainData.activityData:getLoginRewardData_1()
return b.maked or{}
end
function make(a,b,c)
local d=function(d,e)a:onMake(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE_1,d,{b})
end
function onMake(a,b,c,d,e)
local f=a:getMaked()
table.insert(f,d)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_10]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_10)
if e then e()end
sendNotification(g.netConst.CS_ACTIVITY_LOGIN_REWARD_MAKE_1)
end
function checkShowRedPoint(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_10)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not g.festivalManager:isOpen(g.festivalConst.LOGINREWARD_1)then
return false
end
for c=1,a:getMonthSignNum()do
if not a:checkMakedByDay(c)then
local d=g.festivalManager:getDb(g.festivalConst.LOGINREWARD_1)
if d then
local e=d:getAllIds()
return#e>=c
end
return false
end
end
return false
end
_B(_M,"checkMakedByDay",3395) end)
_R("game/modules/activity/actMine/ActMineItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_MINE)
a:initlayout()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_35]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_35)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_mine")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_word=a.panel:getUIByName("Label_word")
a.Label_des=a.panel:getUIByName("Label_des")
a.Panel_position=a.panel:getUIByName("Panel_position")
a.armature=g.spineSpriteManager:getLihuiSprite(1108)
a.armature:setScale(1.2)
a.Panel_position:addChild(a.armature)
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_word,ccc3(0x27,0x35,0x29))
g.util.addLabelStroke(a.Label_name,ccc3(0x27,0x1e,0x0c))
local b=a.db.endTime-g.timeManager:getServerTime()
if b<0 then b=0 end
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524)
function createTabEvent(a)
local b={}
b["Button_go"]=function(...)
g.linkTargetManager:linkById(60,nil,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
b["Button_explain"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,11)
end
return b
end
function createTabSound(a)
local b={}
b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",2340) end)
_R("game/modules/activity/actMonthCard/ActivityMonthCardItem",function(...) module(...,_SU"BaseUI",_PS)
ActivityMonthCardProxy=_RM"activity.actMonthCard.ActivityMonthCardProxy"
function ctor(a,b)
a.actId=b
a.proxy=ActivityMonthCardProxy:ins()
a.proxy:checkDataAvialable(function()a:init()end)
end
function init(a)
a.chickenId=g.mainData.actChickenData:getCurChickenStartAndEndTimeTime()
a.monthCardInfo=a.proxy:getMonthCardInfo()
a.proxy:resetReceived()
a:initlayout()
a:addNoter()
end
_B(_M,"addBindable",2,"removeBindable",2)
function addNoter(a)regNotification(g.noteConst.NOTE_BUY_CARD_SUCCESS,a.updateLayer,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_BUY_CARD_SUCCESS,a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_yueka")
a:addChild(a.panel)
a.tfd_month_des1=a.panel:getUIByName("Label_day_month")
a.tfd_month_des2=a.panel:getUIByName("Label_shengyu")
a.tfd_month_des3=a.panel:getUIByName("Label_zhongshen1")
local b=a.panel:getUIByName("Image_word1")
local c,d=b:getPosition()
b:setPosition(ccp(c-170,d))
b=a.panel:getUIByName("Image_word2")
local e,f=b:getPosition()
b:setPosition(ccp(e-85,f-7))
a.tfd_long_des=a.panel:getUIByName("Label_zhongshen")
a.btn_to_month=a.panel:getUIByName("Button_yueka")
a.btn_get_month=a.panel:getUIByName("Button_get_month")
a.btn_get_month:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.btn_to_lang=a.panel:getUIByName("Button_zhongshen")
a.btn_get_lang=a.panel:getUIByName("Button_get_lifelong")
a.btn_get_lang:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
g.util.addLabelStrokeHex(a.tfd_month_des1,"823d0f")
g.util.addLabelStrokeHex(a.tfd_month_des2,"823d0f")
g.util.addLabelStrokeHex(a.tfd_month_des3,"823d0f")
g.util.addLabelStrokeHex(a.tfd_long_des,"823d0f")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateLayer()
end
function updateLayer(a)
local b=a.proxy:getCardDataByCardId(a.monthCardInfo[1].card_id)
if a.monthCardInfo[g.activityConst.CARD_TYPE_MONTH].is_bought==true then
local c=a.monthCardInfo[g.activityConst.CARD_TYPE_MONTH]
a.tfd_month_des1:setVisible(false)
a.tfd_month_des2:setVisible(true)
a.btn_to_month:setVisible(false)
a.btn_get_month:setVisible(true)
a.tfd_month_des2:setText(string.format(lang("act_month_haicheng"),c.less_day))
a.month_data=c
if c.isreceived==true then
a.btn_get_month:setTouchEnabled(false)
a.btn_get_month:setTitleText(lang("ui_627"))
g.util:shader(a.btn_get_month,1,true)
end
else
local d=a.monthCardInfo[g.activityConst.CARD_TYPE_MONTH]
a.tfd_month_des1:setVisible(true)
a.tfd_month_des2:setVisible(false)
a.btn_to_month:setVisible(true)
a.btn_get_month:setVisible(false)
a.tfd_month_des1:setText(string.format(lang("act_month_chixu"),d.days))
end
if a.monthCardInfo[g.activityConst.CARD_TYPE_LONG].is_bought==true then
local e=a.monthCardInfo[g.activityConst.CARD_TYPE_LONG]
a.btn_to_lang:setVisible(false)
a.btn_get_lang:setVisible(true)
a.card_id_lang=e.card_id
a.lang_data=e
if e.isreceived==true then
a.btn_get_lang:setTouchEnabled(false)
a.btn_get_lang:setTitleText(lang("ui_627"))
g.util:shader(a.btn_get_lang,1,true)
end
a.tfd_long_des:setText(string.format(lang("act_month_haicheng"),e.less_day))
else
local f=a.monthCardInfo[g.activityConst.CARD_TYPE_LONG]
local h=g.databaseManager.battleConfigReader:getInfoById(1)
a.btn_to_lang:setVisible(true)
a.btn_get_lang:setVisible(false)
a.tfd_long_des:setText(string.format(lang("act_month_chixu"),f.days))
a.tfd_month_des3:setText(lang("translate_2381"))
end
end
function createTabEvent(a)
local b={}
b["Button_yueka"]=function()a:gotobuy()end
b["Button_get_month"]=function()a:receive(a.month_data)end
b["Button_zhongshen"]=function()a:gotobuy()end
b["Button_get_lifelong"]=function()a:receive(a.lang_data)end
return b
end
function createTabSound(a)
local b={}
b["Button_yueka"]=g.soundConst.SOUND_CHICKKEN_BTN
b["Button_get_month"]=g.soundConst.SOUND_CHICKKEN_BTN
b["Button_zhongshen"]=g.soundConst.SOUND_CHICKKEN_BTN
b["Button_get_lifelong"]=g.soundConst.SOUND_CHICKKEN_BTN
return b
end
function receive(a,b)
local c=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{g.priceTypeConst.GOLD,0,b.dailyReward}})
a:updateLayer()
end
a.proxy:sendReceive(b,c)
end
_B(_M,"gotobuy",1189,"createInstance",239)
function dispose(a)
a.panel=nil
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/activity/actMonthCard/ActivityMonthCardProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.monthCardData}end
function sendReceive(a,b,c)
local d=function(d,e)a:responseReceive(d,e,c,b)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_MONTH_CARD_RECEIVE,d,{b.card_id})
end
function responseReceive(a,b,c,d,e)
if b=="ok"then
g.mainData.monthCardData:setReceived(e)
g.mainData.userdata:addGoldRecharge(e.dailyReward)
if d then d(e)end
end
end
function getMonthCardInfo(a)return g.mainData.monthCardData.monthCardInfo end
function getCardDataByCardId(a,b)return g.mainData.monthCardData:getCardDataByCardId(b)end
function resetReceived(a)return g.mainData.monthCardData:resetReceived()end end)
_R("game/modules/activity/actMoreGold/ActMoreGoldCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActMoreGoldProxy=_RM"activity.actMoreGold.ActMoreGoldProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
function ctor(a)super.ctor(a)a.proxy=ActMoreGoldProxy:ins()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_give_moreGoldCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_num=a.panel:getUIByName("Panel_num")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.Label_progress=a.panel:getUIByName("Label_progress")
a.dayImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.dayImg:setPosition(ccp(1,0))
a.dayImg:setAnchorPoint(CCPoint(0.5,0.5));
a.dayImg:setScale(0.8)
a.Panel_num:addChild(a.dayImg)
a:initIcon()
end
_B(_M,"initIcon",6159)
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
local b=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.cbFn then a.cbFn()end
end
a.proxy:receiveReward(a.days,b)
end
end
function onChooseCall(a,b)
local c=b.data
local d=b.id
local e=c.index
local f=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[e]})
if a.cbFn then a.cbFn()end
end
a.proxy:receiveReward(a.days,f,e-1)
end
function setData(a,b)
a.days=b["days"]
a.reward=b["reward"]
a.isGet=b["isGet"]
a.cbFn=b["cbFn"]
a.dayImg:setText(a.days)
a.ware_buy_type=b["reward_type"]
local c=a.proxy.login_num
if c>a.days then
c=a.days
end
a.Label_progress:setText(string.format("%d/%d",c,a.days))
a:closeItems()
local d=0
if a.ware_buy_type==2 then
d=20
end
for e,f in ipairs(a.reward)do
local g=ActivityItemCell:new()
local h={reward=f,max=#a.reward,type=a.ware_buy_type}
g:setData(h,e)
a:addChild(g)
local i=30+((110+d)*(e-1))
g:setPosition(ccp(i,13))
a.items[e]=g
end
a:setBtnState()
end
_B(_M,"closeItems",4346)
function setBtnState(a)
if a.isGet then
a.Button_recieve:setVisible(false)
a.getIcon:setVisible(true)
return
end
a.Button_recieve:setVisible(true)
a.getIcon:setVisible(false)
if a.days>a.proxy.login_num then
g.util:shader(a.Button_recieve,1)
a.Button_recieve:setTouchEnabled(false)
else
g.util:shader(a.Button_recieve,0)
a.Button_recieve:setTouchEnabled(true)
end
end
function dispose(a)
a:closeItems()
a.dayImg:dispose()
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/activity/actMoreGold/ActMoreGoldPanel",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActMoreGoldCell=_RM"activity.actMoreGold.ActMoreGoldCell"
ActMoreGoldProxy=_RM"activity.actMoreGold.ActMoreGoldProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActMoreGoldProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a._vipLv=g.mainData.userdata.vip
a._max_level=g.databaseManager.vipReader:getMaxVipLevel()
a:initlayout()
a:initList()
a:refreshList()
a:addBindable()
end
function addBindable(a)
g.mainData.userdata:bindSetter("vip_exp",a._vipExpChange,a)
g.mainData.userdata:bindSetter("vip",a._vipChange,a)
end
function removeBindable(a)
g.mainData.userdata:unbindSetter("vip_exp",a)
g.mainData.userdata:unbindSetter("vip",a)
end
function _vipChange(a)
a._vipLv=g.mainData.userdata.vip
a._max_level=g.databaseManager.vipReader:getMaxVipLevel()
a:updateProgress()
end
function _vipExpChange(a)a:updateProgress()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_give_moreGold")
a:addChild(a.panel)
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
a._progresss_bar=a.panel:getUIByName("ProgressBar_18")
a.label_schedule=a.panel:getUIByName("Label_schedule")
a.panel_vip=a.panel:getUIByName("Panel_vip")
a.lvImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.lvImg:setPosition(ccp(1,0))
a.lvImg:setAnchorPoint(CCPoint(0.5,0.5));
a.lvImg:setScale(0.8)
a.panel_vip:addChild(a.lvImg)
a:updateProgress()
end
function updateProgress(a)
local b=0
local c=""
if a._vipLv>=a._max_level then
local d=g.mainData.userdata.vip_exp
local e=g.databaseManager.vipReader:getChargeRequire(a._max_level)
b=d*100/e
c=string.format("%d/%d",d,e)
else
local f=g.mainData.userdata.vip_exp
local h=g.databaseManager.vipReader:getChargeRequire(a._vipLv+1)
b=f*100/h
c=string.format("%d/%d",f,h)
end
a.lvImg:setText(a._vipLv)
a._progresss_bar:setPercent(b)
a.label_schedule:setText(c)
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActMoreGoldCell,166,5,1,166,0)
end
_B(_M,"refreshList",1804)
function getListData(a)
local b=g.databaseManager.activityLoginGiveGoldReader:getAllIds()
local c={}
local d=function()a:refreshList()end
for e,f in ipairs(b)do
local h=g.databaseManager.activityLoginGiveGoldReader:getRowById(f)
if g.mainData.userdata.level>=h["open_lv"]then
h.cbFn=d
h.isGet=a.proxy:checkIsGetByDay(h["days"])
table.insert(c,h)
end
end
a:sortByGet(c)
return c
end
_B(_M,"sortByGet",6286)
function dispose(a)
a:removeBindable()
a.proxy=nil
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/activity/actMoreGold/ActMoreGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.login_num=0
a.isGetTab={}
regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)
end
function _fixedTimeRefreshData(a)a.login_num=a.login_num+1 a:checkRedIsShow()end
function _moduleRequestMethodName(a)return"activityLoginGiveGold.getInfo"end
_B(_M,"_isModuleRequestRepeat",6)
function parseData(a,b)
if type(b)~="table"then return end
if type(b.va_login)~="table"then return end
a.login_num=tonumber(b["login_num"])or 0
a.va_login=b["va_login"]
for c,d in ipairs(a.va_login)do
if tonumber(d)then
a.isGetTab[tonumber(d)]=true
end
end
a:checkRedIsShow()
end
function actLoginGiveGoldIsOpenByTime(a)
local b=tonumber(g.mainData.userdata and g.mainData.userdata.activity_login_give_gold_open_time)or 0
local c=g.timeManager:getServerTime()
return b<=c
end
function receiveReward(a,b,c,d)
local e=function(d,e)a:onReceiveReward(d,e,b,c)end
g.network:sendMsg("activityLoginGiveGold.receiveReward",e,{b,d})
end
function onReceiveReward(a,b,c,d,e)
a.isGetTab[d]=true
if e then e()end
a:checkRedIsShow()
end
function checkRedIsShow(a)
if g.actRedPointManager and g.actRedPointManager.rpNodes and g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_40]then
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_40]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_40)
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SONGWUWANYUANBAO,isShow=a:showRedPoint(),isAct=true})
end
function showRedPoint(a)
local b=tonumber(a.login_num)or 0
local c=g.databaseManager.activityLoginGiveGoldReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.activityLoginGiveGoldReader:getRowById(e)
if f and(tonumber(f["days"])or 0)<=b and not a:checkIsGetByDay(f["days"])then
return true
end
end
return false
end
function checkEnterBtnIsShow(a)
local b=g.databaseManager.currentConfigReader:getConfig()["login_give_gold_lv"]
if g.mainData.userdata.level>=b then
return false
end
return not a:checkAllRewardGetOver()
end
function checkAllRewardGetOver(a)
local b=g.databaseManager.activityLoginGiveGoldReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.activityLoginGiveGoldReader:getRowById(d)
if not a:checkIsGetByDay(e["days"])then
return false
end
end
return true
end
function checkIsGetByDay(a,b)return a.isGetTab[b]end end)
_R("game/modules/activity/actMoreThan/ActMoreThanCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActLimitItemCell=_RM"activity.actLimit.ActLimitItemCell"
ActMoreThanProxy=_RM"activity.actMoreThan.ActMoreThanProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActMoreThanProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_taskCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.desLbl=a.panel:getUIByName("Label_des1")
a.progressLbl=a.panel:getUIByName("Label_schedule")
a.listView_show=a.panel:getUIByName("ListView_reward")
a.getRewardBtn=a.panel:getUIByName("Button_get")
a.linkBtn=a.panel:getUIByName("Button_go")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_show,ActLimitItemCell,80,5,1,80,0)
a:initIcon()
end
function initIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(ccp(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(a.getRewardBtn:getPosition()))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:onClick()end
b["Button_go"]=function()a:onClick()end
return b
end
_B(_M,"createTabSound",3358)
function setData(a,b)
a.type=b["type"]
a.id=b["id"]
a.des=b["des"]
a.linkId=b["link_target_id"]
a.db=b["db"]
a.actId=b["actId"]
local c=a.db:getRowById(a.id)
a.condition=c["task_num"]
a.reward=c["reward"]
local d=string.gsub(a.des,'{num}',a.condition)
a.desLbl:setText(d)
a.curNum=a.proxy:getCurNum(a.type)
if a.condition<a.curNum then
a.curNum=a.condition
end
a.progressLbl:setText(string.format("%d/%d",a.curNum,a.condition))
a:setBtnState()
a:setListView()
end
function onClick(a)
local b=function()
if a.db.endTime-g.timeManager:getServerTime()<=0 then
g.alertSuspend:showAlert(lang("activity_discount_over"))
return
end
if a.curNum>=a.condition then
local function b()
a:setBtnState()
end
a.proxy:getReward(a.type,a.id,a.reward,b)
else
g.linkTargetManager:linkById(a.linkId,a.linkData,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
end
g.festivalManager:updateRemoteCsv(b)
end
function setBtnState(a)
a.curNum=a.proxy:getCurNum(a.type)
if a.curNum>=a.condition then
a.linkBtn:setVisible(false)
if a.proxy:checkRewardIsGot(a.type,a.id)then
a.icon:setVisible(true)
a.getRewardBtn:setVisible(false)
else
a.getRewardBtn:setVisible(true)
a.icon:setVisible(false)
end
else
a.getRewardBtn:setVisible(false)
a.linkBtn:setVisible(true)
a.icon:setVisible(false)
end
end
_B(_M,"setListView",783,"dispose",3792) end)
_R("game/modules/activity/actMoreThan/ActMoreThanItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActMoreThanCell=_RM"activity.actMoreThan.ActMoreThanCell"
ActMoreThanProxy=_RM"activity.actMoreThan.ActMoreThanProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActMoreThanProxy:ins()
a.actId=b
a.id=a.proxy:getIdByActId(a.actId)
a.activityConfig=g.databaseManager.morethanReader:getRowById(a.id)
a.type=a.activityConfig["type"]
local c=a.proxy:getDbNameByActId(a.actId)
a.db=g.festivalManager:getDb(c)
a.proxy:checkDataAvialable(function(...)
a:dataReady()
end)
end
_B(_M,"dataReady",813)
function addNoter(a)regNotification(g.netConst.SC_ACTIVITY_MORETHAN_ADDNUM,a.resetNum,a)end
function removeNoter(a)removeNotification(g.netConst.SC_ACTIVITY_MORETHAN_ADDNUM,a)end
_B(_M,"resetNum",595)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_task")
a:addChild(a.panel)
a.titleLbl=a.panel:getUIByName("Label_name")
a.desLbl=a.panel:getUIByName("Label_word")
a.timeLbl=a.panel:getUIByName("Label_time")
a.listView_show=a.panel:getUIByName("ListView_show")
a.desLbl:setText(a.activityConfig["activity_des"])
a.titleLbl:setText(a.activityConfig["title"])
g.util.addLabelStroke(a.titleLbl,ccc3(0x27,0x1e,0x0c))
g.util.addLabelStroke(a.desLbl,ccc3(0x27,0x35,0x29))
g.util.addLabelStroke(a.timeLbl)
a:initList()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.timeLbl,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
end
function getLessTime(a)return a.db.endTime-g.timeManager:getServerTime()end
function _lessTimerChangeFunc(a,b)
return string.format(lang("activity_3")," "..g.timeUtil:getDayTimeStringBySecond(b))
end
_B(_M,"_lessTimerComplete",1302)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_show,ActMoreThanCell,135,5,1,166,0)
a:setList()
end
_B(_M,"setList",1804,"resetItem",2)
function getListData(a)
local b={}
local c=a.db:getAllIds()
local d=function()a:setList()end
local e=1
for f,g in ipairs(c)do
local h={}
h["actId"]=a.actId
h["id"]=g
h["type"]=a.type
h["des"]=a.activityConfig["des"]
h["link_target_id"]=a.activityConfig["link_id"]
h["db"]=a.db
h.isGet=a.proxy:checkRewardIsGot(a.type,g)
h.cbFn=d
b[e]=h
e=e+1
end
a:sortByGet(b)
return b
end
_B(_M,"sortByGet",6286,"createInstance",239,"dispose",2920) end)
_R("game/modules/activity/actMoreThan/ActMoreThanProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._timerId=-1
a.ids=g.mainData.activityMoreThanData.ids
a.types=g.mainData.activityMoreThanData.types
end
function getIdByActId(a,b)return a.ids[b]end
function getDbNameByActId(a,b)return g.mainData.activityMoreThanData:getDbNameByActId(b)end
_B(_M,"doCallback",1266)
function getReward(a,b,c,d,e)
if g.util:checkBagsFullByRewards(d)then
return
end
local f=function(f)a:getRewardHandler(f,b,c,d,e)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_MORETHAN_GETREWARD,f,{b,c})
end
function rewardGot(a,b,c)
local d=a:getDataByType(b)
local e=d.info
e[c].isRewardGot=1
end
function getRewardHandler(a,b,c,d,e,f)
if b=="ok"then
a:rewardGot(c,d)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
g.rewardManager:addRewardsByFixTb(e,false)
g.mainData.activityMoreThanData:resetRpState(c)
a:doCallback(f)
end
end
function checkRewardIsGot(a,b,c)return g.mainData.activityMoreThanData:checkRewardIsGot(b,c)end
function getDataByType(a,b)return g.mainData.activityMoreThanData:getDataByType(b)end
function getCurNum(a,b)return g.mainData.activityMoreThanData:getCurNum(b)end
function essentialData(a)return{g.mainData.activityMoreThanData}end end)
_R("game/modules/activity/actNewWeekFund/ActNewWeekFundPanel",function(...) module(...,_SU"BaseUI",_PS)
ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActNewWeekFundCell=_RM"activity.actNewWeekFund.components.ActNewWeekFundCell"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
listViewAdapter=nil
TabButtonList=_RU"TabButtonList"
UIEffectUtil=_RU"UIEffectUtil"
items=nil
function dispose(a)
removeNotification(g.noteConst.NOTE_NEW_WEEK_FUND_UPDATE_RED,a)
a:removeCdTimer()
if a._list_show_adapter then
a._list_show_adapter:dispose()
end
a._list_show_adapter=nil
if a._list_reward_adapter then
a._list_reward_adapter:dispose()
end
a._list_reward_adapter=nil
a._show_list=nil
a:clearSpine()
a._cur_type=nil
a._proxy=nil
a.datas=nil
a:removeRes()
super.dispose(a)
end
_B(_M,"removeCdTimer",2562,"clearSpine",4269,"removeRes",1706,"loadRes",1699)
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ActNewWeekFundProxy:ins()
a:loadRes()
a:dataReady()
end
function dataReady(a)
a.items={}
a._cur_type=nil
a:initLayout()
a:updateLayout()
regNotification(g.noteConst.NOTE_NEW_WEEK_FUND_UPDATE_RED,a.updateLayout,a)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_weekFund_title")
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_time=a._panel:getUIByName("Label_time")
a._img_bg=a._panel:getUIByName("Image_bg")
g.util.addLabelStroke(a._lb_time,ccc3(0,0,0))
a._panel_charge=a._panel:getUIByName("Panel_16")
a._panel_reward=a._panel:getUIByName("Panel_13")
local b=a._panel:getUIByName("ListView_reward")
a._list_reward_adapter=ListViewWithBaseCellAdapter:new()
a._list_reward_adapter:regUI(b,ActNewWeekFundCell,160,5)
local c=a._panel:getUIByName("ListView_reward1")
a._list_show_adapter=ListViewWithBaseCellAdapter:new()
a._list_show_adapter:regUI(c,ActivityItemCell,115,10,5,80,20)
for d=1,6 do
local e=a._panel:getUIByName("Label_"..d)
g.util.addLabelStroke(e,ccc3(0,0,0))
end
a._btn_buy_reward=a._panel:getUIByName("Button_allbuy1")
a._btn_first=a._panel:getUIByName("Button_first")
a._btn_second=a._panel:getUIByName("Button_second")
a._btn_third=a._panel:getUIByName("Button_third")
local f={a._btn_first,a._btn_second,a._btn_third}
local h=a._proxy:getDbReader()
local i=h:getAllIds()
for j,k in ipairs(i)do
local l=h:getRowById(k)
local m=f[j]
m:setTitleText(string.format(lang("activity_actRechargeGift_2"),l["price"]*10))
local n=a._panel:getUIByName("Panel_"..j)
local o=g.baseNumberImage:new(g.numberImageConst.FIGHT_BAOJI,0)
o:setText(l["price"]*10)
o:setScale(0.8)
o:setPosition(ccp(0,-5))
n:addChild(o)
end
local p={}
p[a._btn_first]=function()a:onClickTabButton(1)end
p[a._btn_second]=function()a:onClickTabButton(2)end
p[a._btn_third]=function()a:onClickTabButton(3)end
a.tabButtons=TabButtonList:new()
a.tabButtons:setBtnList(f)
a.tabButtons:setButtons(p)
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setDefaultSelect(f[1])
a._cur_type=1
a:initLihui()
end
function initLihui(a)
local b=1309
a.spine=g.spineSpriteManager:getLihuiSprite(b)
a._img_bg:addChild(a.spine)
a.spine:setPosition(ccp(180,30))
a.spine:setScale(1.25)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
function updateLayout(a)
a:initCdTimer()
if a._proxy:getIsRechargedByType(a._cur_type)then
a._panel_reward:setVisible(true)
a._panel_charge:setVisible(false)
a:updateRewardList()
else
a._panel_reward:setVisible(false)
a._panel_charge:setVisible(true)
a:updateRechargeList()
end
a:updateRed()
a:updateBox()
end
function updateBox(a)
if a._box_close_armature then
a._box_close_armature:removeFromParentAndCleanup(true)
a._box_close_armature=nil
end
if a._box_open_armature then
a._box_open_armature:removeFromParentAndCleanup(true)
a._box_open_armature=nil
end
local b=""
local c=a._proxy:getBoxRewardIsGet()
local d=a._proxy:checkCanGetBoxReward()
if c then
b="public_button_allbuyclear.png"
else
if d then
b="public_button_allbuyopen.png"
a._box_open_armature=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._btn_buy_reward)
else
b="public_button_allbuyclose.png"
local e=ccp(a._btn_buy_reward:getPosition())
a._box_close_armature=UIEffectUtil:playArmature("quangoulibaoTX_baoxiang_he",nil,e,1,a._panel)
end
end
local f=g.resPathConst.PublicSource.."button/"..b
a._btn_buy_reward:loadTextures(f,f,f)
end
_B(_M,"updateRed",5698,"initCdTimer",7433)
function getLessTime(a)
local b=0
local c=a._proxy:getDbReader()
local d=c:getRowById(a._cur_type)
local e=d["charge_time"]
local f=a._proxy:getOpenTime()
local h=g.timeManager:getServerTime()
b=e*86400+g.timeUtil:getToday0AmTimeStamp(f)-h
local i=lang("translate_1829")
local j=false
local k=c:getAllIds()
for l,m in pairs(k)do
if not a._proxy:getIsRechargedByType(m)then
j=true
break
end
end
if not j then
i=lang("ui_3101")
b=a._proxy:getEndTime()-h
end
if b<=0 then
b=a._proxy:getEndTime()-h
i=lang("ui_3101")
end
return b,i
end
_B(_M,"updateRechargeList",5797)
function getShowReviewList(a)
local b={}
local c=a._proxy:getDbReader()
local d=c:getRowById(a._cur_type)
local e={}
local f={}
for h=1,d["time"]do
local i=d["reward"..h]
for j,k in ipairs(i)do
if k[1]==g.priceTypeConst.ITEM then
local l=k[2]
e[l]=(e[l]or 0)+k[3]
else
local m=k[1]
f[m]=(f[m]or 0)+k[3]
end
end
end
local n={}
for o,p in pairs(e)do
local q={g.priceTypeConst.ITEM,o,p}
q.quality=g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,o)
table.insert(n,q)
end
table.sort(n,function(a,b)
return a.quality>b.quality
end)
local r={}
for s,t in pairs(f)do
local u={s,0,t}
table.insert(r,u)
end
table.sort(r,function(a,b)
return a[1]<b[1]
end)
for v,w in ipairs(r)do
table.insert(b,w)
end
for x,y in ipairs(n)do
table.insert(b,y)
end
local z={}
for A,B in ipairs(b)do
local C={B[1],B[2],B[3],icon_type=g.priceTypeConst.TYPE_4}
local D={reward=C,max=#b,type=1,isShowName=true}
table.insert(z,D)
end
return z
end
_B(_M,"updateRewardList",1805,"getListData",7381,"sortRewardDataList",5232,"rewardSuccess",189)
function onClickTabButton(a,b)a._cur_type=b a:updateLayout()end
function checkReward(a)
g.moduleManager.open(g.panelNameConst.actNewWeekFundPreviewPanel,a._cur_type)
end
_B(_M,"gotoBuy",6750)
function buyRewardHandler(a)
local b=a._proxy:getDbReader()
local c=b:getRowById(1)
local d={}
local e=c["allbuy_reward"]
d["reward"]=e
d["can_get"]=a._proxy:checkCanGetBoxReward()
d["is_receive"]=a._proxy:getBoxRewardIsGet()
d["call_back"]=function()
a._proxy:sendGetBoxReward(function()
g.moduleManager.close(g.panelNameConst.actFundBuyBoxPanel)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
a:updateBox()
end)
end
g.moduleManager.open(g.panelNameConst.actFundBuyBoxPanel,d)
end
function createTabEvent(a)
local b={}
b["Button_check"]=function()a:checkReward()end
b["Button_buy"]=function()a:gotoBuy()end
b["Button_allbuy1"]=function()a:buyRewardHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_allbuy1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/activity/actNewWeekFund/ActNewWeekFundProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function addNoter(a)
if a.cur_recharge_goldNum then return end
a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.onRechargeChange,a)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
end
_B(_M,"essentialData",678,"_moduleRequestMethodName",2,"_moduleRequestArgs",37)
function getRechargeTimeByType(a,b)
local c=g.mainData.activityData:getNewWeekFundData()
if not c["va_open_time"]then
return 0
end
return c["va_open_time"][tostring(b)]or 0
end
function getRewardDataByType(a,b)
local c=g.mainData.activityData:getNewWeekFundData()
return c["va_reward"][tostring(b)]
end
_B(_M,"onRechargeAccum",2682)
function onRechargeChange(a)a:rechargeChange()end
function rechargeChange(a,b)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEW_WEEK_FUND)then
return
end
local c=a:getDbReader()
if not c then
return
end
local d=c:getRowById(1)
local e=g.timeManager:getServerTime()
local f=g.timeUtil:getToday0AmTimeStamp(a:getOpenTime())
local h=d["charge_time"]
if e>=(f+h*24*3600)then
return
end
local i=g.mainData.activityData:getNewWeekFundData()
local j=b or(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)
local k=c:getAllIds()
for l,m in pairs(k)do
local n=c:getRowById(m)
if j==(n["price"]*10)then
if not i["va_open_time"]then i["va_open_time"]={}end
local o=i["va_open_time"][tostring(m)]
if not o or o<=0 then
i["va_open_time"][tostring(m)]=g.timeManager:getServerTime()
sendNotification(g.noteConst.NOTE_NEW_WEEK_FUND_UPDATE_RED)
end
break
end
end
a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all
end
function getOpenTime(a)
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEW_WEEK_FUND).startTime
end
function getEndTime(a)
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEW_WEEK_FUND).endTime
end
function getDbReader(a)
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEW_WEEK_FUND)
end
_B(_M,"getIsRechargedByType",2681)
function getIsCanReceiveByTypeAndDay(a,b,c)
local d=a:getIsRechargedByType(b)
if not d then
return
end
local e=a:getIsReceiveByTypeAndDay(b,c)
if e then
return
end
local f=a:getRechargeTimeByType(b)
local h=g.mainData.activityData:getNewWeekFundData()
local i=g.timeUtil:getToday0AmTimeStamp(f)
local j=g.timeUtil:getToday0AmTimeStamp(a:getOpenTime())
local k=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())
if math.ceil((k+1-j)/86400)>=c then
return true
end
end
function getIsReceiveByTypeAndDay(a,b,c)
local d=a:getRewardDataByType(b)
if d then
local e=d[tostring(c)]
if e and e>0 then
return true
end
end
end
function checkIsShow(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEW_WEEK_FUND)then
return
end
local b=a:getOpenTime()
local c=g.timeManager:getServerTime()
local d=a:getDbReader()
local e=d:getRowById(1)
local f=e["charge_time"]
local h=e["time"]
local i=g.timeUtil:getToday0AmTimeStamp(b)
local j=g.timeManager:getServerTime()
if(j-i)<f*86400 then
return true
end
local k=d:getAllIds()
local l=false
for m,n in pairs(k)do
if a:getIsRechargedByType(n)then
return true
end
end
return false
end
_B(_M,"getCanGetRewardByType",5868)
function getRpShow(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEW_WEEK_FUND)then
return
end
if a:checkCanGetBoxReward()then
return true
end
local b=g.timeManager:getServerTime()
local c=a:getDbReader()
local d=c:getAllIds()
for e,f in pairs(d)do
if a:getIsRechargedByType(f)and a:getCanGetRewardByType(f)then
return true
end
end
return false
end
function getReward(a,b,c,d,e)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEW_WEEK_FUND)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local f=function(d,f)a:onGetReward(d,b,c,e)end
g.network:sendMsg(g.netConst.CS_NEW_WEEK_FUND_GET_REWARD,f,{b,c,d})
end
function onGetReward(a,b,c,d,e)
local f=a:getRewardDataByType(c)
if not f then
local h=g.mainData.activityData:getNewWeekFundData()
h["va_reward"][tostring(c)]={}
h["va_reward"][tostring(c)][tostring(d)]=g.timeManager:getServerTime()
else
f[tostring(d)]=g.timeManager:getServerTime()
end
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_55]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_55)
if e then e()end
sendNotification(g.noteConst.NOTE_NEW_WEEK_FUND_UPDATE_RED)
end
function getBoxRewardIsGet(a)
local b=g.mainData.activityData:getNewWeekFundData()
local c=b["all_reward"]
if c and c>0 then
return true
end
return false
end
function checkCanGetBoxReward(a,b)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEW_WEEK_FUND)then
if b then
g.alertSuspend:showAlert(lang("newYear_5"))
end
return
end
if a:getBoxRewardIsGet()then
if b then
g.alertSuspend:showAlert(lang("activity_binding_reward"))
end
return false
end
local c=a:getDbReader()
local d=c:getAllIds()
for e,f in pairs(d)do
if not a:getIsRechargedByType(f)then
return false
end
end
return true
end
function sendGetBoxReward(a,b)
if not a:checkCanGetBoxReward(true)then
return
end
g.network:sendMsg(g.netConst.CS_NEW_WEEK_FUND_GET_BOX_REWARD,function(a,c)
local d=g.mainData.activityData:getNewWeekFundData()
d["all_reward"]=g.timeManager:getServerTime()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_55]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_55)
if b then
b()
end
end,{})
end end)
_R("game/modules/activity/actNewWeekFund/components/ActNewWeekFundCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
reward=nil
_B(_M,"dispose",1871,"ctor",3907)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_weekFund_list")
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_day=a._panel:getUIByName("Label_day")
a._btn_reward=a._panel:getUIByName("Button_get")
a._lb_reward=a._panel:getUIByName("Label_get")
a.rewardLV=a._panel:getUIByName("ListView_reward")
a.rewardLV:setBounceEnabled(false)
g.util.addLabelStroke(a._lb_reward,ccc3(179,42,0))
a._img_get=a._panel:getUIByName("Image_get")
end
_B(_M,"setData",8113,"clearData",1073,"setBtnState",7810,"onChooseCall",3746)
function onGet(a,b)
local c=function()
if b==nil then
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
else
g.rewardManager:addRewardsByFixTb({a.reward[b]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[b]})
end
if a.cbFn then a.cbFn()end
end
if b==nil then
a._proxy:getReward(a.recharge_type,a.id,nil,c)
else
a._proxy:getReward(a.recharge_type,a.id,b,c)
end
end
_B(_M,"getReward",6275,"createTabEvent",2624,"createTabSound",1945) end)
_R("game/modules/activity/actNewWeekFund/components/ActNewWeekFundPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"
ActNewWeekFundReviewCell=_RM"activity.actNewWeekFund.components.ActNewWeekFundReviewCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"dispose",4071)
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActNewWeekFundProxy:ins()
a._recharge_id=c
a:initLayout()
a:setOutSideClose(true)
a:panelReady()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_weekFund_dialog")
a:addWidget(a._panel)
g.util.addLabelStroke(a._panel:getUIByName("Label_showtitle"),ccc3(79,32,0))
local b=a._panel:getUIByName("ListView_rewardshow")
a._list_apapter=ListViewWithBaseCellAdapter:new()
a._list_apapter:regUI(b,ActNewWeekFundReviewCell,160,5)
local c=a:getListData()
a._list_apapter:resetData(c)
end
_B(_M,"getListData",6723)
function getName(a)return g.panelNameConst.actNewWeekFundPreviewPanel end end)
_R("game/modules/activity/actNewWeekFund/components/ActNewWeekFundReviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActNewWeekFundProxy=_RM"activity.actNewWeekFund.ActNewWeekFundProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
items=nil
reward=nil
_B(_M,"dispose",1871,"ctor",3907)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_weekFund_list")
a:addChild(a._panel)
a._lb_day=a._panel:getUIByName("Label_day")
a._btn_reward=a._panel:getUIByName("Button_get")
a._lb_reward=a._panel:getUIByName("Label_get")
a.rewardLV=a._panel:getUIByName("ListView_reward")
a.rewardLV:setBounceEnabled(false)
a.rewardLV:setSize(CCSizeMake(550,110))
g.util.addLabelStroke(a._lb_reward,ccc3(179,42,0))
a._img_get=a._panel:getUIByName("Image_get")
end
_B(_M,"setData",8119,"clearData",1073) end)
_R("game/modules/activity/actPassCity/ActPassCityItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_PASS_CITY)
a:initlayout()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_39]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_39)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_passCity")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_word=a.panel:getUIByName("Label_word")
a.Label_des=a.panel:getUIByName("Label_des")
a.Panel_position=a.panel:getUIByName("Panel_position")
a.armature=g.spineSpriteManager:getLihuiSprite(1108)
a.armature:setScale(1.2)
a.Panel_position:addChild(a.armature)
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_word,ccc3(0x27,0x35,0x29))
g.util.addLabelStroke(a.Label_name,ccc3(0x27,0x1e,0x0c))
local b=a.db.endTime-g.timeManager:getServerTime()
if b<0 then b=0 end
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524,"createTabEvent",4938,"createTabSound",1950,"dispose",2340) end)
_R("game/modules/activity/actPhoto/ActPhotoPanel",function(...) module(...,_SU"BasePanel",_PS)
TaskNote=_RC"TaskNote"
ActPhotoProxy=_RM"activity.actPhoto.ActPhotoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",4224,"dataReady",3666)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_4year_photo_main")
a:addWidget(a.layout)
a.layout_init_pos_y=a.layout:getPositionY()
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a.label_time=a.layout:getUIByName("Label_num_3")
a.label_single_person_photo=a.layout:getUIByName("Label_num_1")
a.label_server_photo=a.layout:getUIByName("Label_num_2")
a.label_score=a.layout:getUIByName("Label_num_4")
for b=1,3 do
a["panel_photo"..b]=a.layout:getUIByName("Panel_model"..b)
a["btn_box"..b]=a.layout:getUIByName("Button_box"..b)
a["rp"..b]=a.layout:getUIByName("Image_reddotbox"..b)
a["Label_credits"..b]=a.layout:getUIByName("Label_credits"..b)
g.util.addLabelStroke(a["Label_credits"..b],ccc3(0x4c,0x02,0x02))
end
a.btn_photo=a.layout:getUIByName("Button_press")
a.btn_photo_rp=a.layout:getUIByName("Image_reddot")
a.progressbar=a.layout:getUIByName("ProgressBar")
a.label_paizhao=a.layout:getUIByName("Label_paizhao")
g.util.addLabelStroke(a.label_paizhao,ccc3(0x9a,0x32,0x1e))
a["Label_intro"]=a.layout:getUIByName("Label_intro")
g.util.addLabelStroke(a["Label_intro"],ccc3(0x26,0x17,0x17))
end
function refreshUI(a)
a:initTimer()
a.label_single_person_photo:setText(g.mainData.actPhotoData:getPersonalPhotoNum())
a.label_server_photo:setText(g.mainData.actPhotoData:getAllServerPhotoNum())
a:setModel()
a.btn_photo_rp:setVisible(g.mainData.actPhotoData:checkCanPhoto())
a:setBox()
a:setProgressbar()
a.label_score:setText(g.mainData.actPhotoData:getInfo().score)
end
function setModel(a)
a:removeEffect()
local b=g.mainData.actPhotoData:getInfo().va_photo
local c=g.mainData.actPhotoData:getInfo().next_photo_id
c=c==0 and b[#b]or c
local d=g.mainData.actPhotoData:getPhotoStaticDataById(c).lhid
for e,f in ipairs(d)do
if g.mainData.actPhotoData:checkBoxCanReceiveById(e)then
a["model_"..e]=g.spineSpriteManager:getLihuiSprite(f[1])
a["model_"..e]:setFlipX(f[2]~=1)
a["model_"..e]:setPosition(ccp(a["panel_photo"..e]:getContentSize().width/2,0))
a["panel_photo"..e]:addChild(a["model_"..e])
a["model_"..e]:setBgVisible(true)
a["model_"..e]:setScale(f[3])
a["model_"..e]:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
end
end
function setBox(a)
for b=1,3 do
a["btn_box"..b]:setTouchEnabled(true)
g.util:shader(a["btn_box"..b],1,true)
a["rp"..b]:setVisible(false)
if g.mainData.actPhotoData:checkBoxCanReceiveById(b)and(not g.mainData.actPhotoData:checkBoxHasReceivedById(b))then
a["btn_box"..b]:setTouchEnabled(true)
g.util:shader(a["btn_box"..b],0)
a["rp"..b]:setVisible(true)
elseif g.mainData.actPhotoData:checkBoxCanReceiveById(b)and g.mainData.actPhotoData:checkBoxHasReceivedById(b)then
a["btn_box"..b]:setTouchEnabled(true)
g.util:shader(a["btn_box"..b],0)
a["rp"..b]:setVisible(false)
end
g.util:shader(a["rp"..b],0)
end
end
function setProgressbar(a)
local b=g.mainData.actPhotoData:getScore()
local c=g.mainData.actPhotoData:getDbData()[1]["box3requirements"]
a.progressbar:setPercent(b/c*100)
end
function initTimer(a)
local b=g.mainData.actPhotoData:getActPhotoTimeLeft()
a.label_time:setText(g.timeUtil:getTimeString(b))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2,"refreshRedpoint",2)
function addNoter(a)
if not hasNotification(g.noteConst.NOTE_ACT_PHOTO_PANEL_REFRESH,a)then
regNotification(g.noteConst.NOTE_ACT_PHOTO_PANEL_REFRESH,a.refreshUI,a)
end
g.mainData.actPhotoData:bindSetter("info_changed",a.refreshUI,a)
g.mainData.actPhotoData:bindSetter("info",a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACT_PHOTO_PANEL_REFRESH,a)
g.mainData.actPhotoData:unbindSetter("info_changed",a)
g.mainData.actPhotoData:unbindSetter("info",a)
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_photowall"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_press"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,70)end
b["Button_photowall"]=function()a:goPhotoWall()end
b["Button_box1"]=function()a:getReward(1)end
b["Button_box2"]=function()a:getReward(2)end
b["Button_box3"]=function()a:getReward(3)end
b["Button_press"]=function()a:photo()end
return b
end
function showRewardDetail(a)
g.moduleManager.open(g.panelNameConst.actPhotoRewardPanel,g.mainData.actPhotoData:getRewardDetailData())
end
function goPhotoWall(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
g.moduleManager.open(g.panelNameConst.actPhotoWallPanel)
end
function photo(a)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if not g.mainData.actPhotoData:checkCanPhoto()then
g.alertManager:showAlert(lang("translate_2649"),function(...)
g.moduleManager.open(g.panelNameConst.taskPanel,{page=1})
end,lang("friend_18"))
return
end
local b=g.mainData.actPhotoData:getDbData()[1].dailylimits
if g.mainData.actPhotoData:getInfo().photo_num>=b then
g.alertSuspend:showAlert(string.format(lang("translate_2650"),b))
return
end
a.layout:setPositionY(a.layout_init_pos_y+1000)
a.proxy:photo(function(b)
g.moduleManager.open(g.panelNameConst.actPhotoWallPanel,b)
g.util:performWithDelay(a,function(...)
a.layout:setPositionY(a.layout_init_pos_y)
if g.mainData.actPhotoData:checkPersonalPhotoWallEnough()then
a:close()
end
end,0)
end)
end
function getReward(a,b)
if not g.mainData.actPhotoData:actPhotoIsOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if not g.mainData.actPhotoData:checkBoxCanReceiveById(b)then
g.moduleManager.open(g.panelNameConst.actPhotoRewardPanel,{[1]=g.mainData.actPhotoData:getRewardDetailData()[b]})
return
end
if g.mainData.actPhotoData:checkBoxHasReceivedById(b)then
g.alertSuspend:showAlert(lang("translate_2648"))
return
end
a.proxy:getRewardById(b)
end
function getName(a)return g.panelNameConst.actPhotoPanel end
function removeEffect(a)
for b=1,3 do
if a["model_"..b]then
a["model_"..b]:dispose()
if a["model_"..b]:getParent()then
a["model_"..b]:removeFromParentAndCleanup(true)
end
a["model_"..b]=nil
end
end
end
function dispose(a)
a:removeEffect()
a:removeTime()
a:removeNoter()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activity/actPhoto/ActPhotoProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actPhotoData}end
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_PHOTO_GETINFO end
function parseData(a,b)g.mainData.actPhotoData:parseData(b)end
function getData(a)return g.mainData.actPhotoData:getData()end
function actPhotoIsOpen(a)return g.mainData.actPhotoData:actPhotoIsOpen()end
function getDbData(a)return g.mainData.actPhotoData:getDbData()end
function checkActPhotoRP(a)return g.mainData.actPhotoData:checkActPhotoRP()end
function getInfo(a)return g.mainData.actPhotoData:getInfo()end
function setInfo(a,b)g.mainData.actPhotoData:setInfo(b)end
function getRewardById(a,b)
g.network:sendMsg(g.netConst.CS_ACTIVITY_PHOTO_RECIEVE_BOX,function(c,d)
if c=="ok"then
local e=a:getDbData()[1]["box"..b]
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
local f=a:getInfo()
local h=g.util:getTblLen(f.va_box)
f.va_box[h+1]=b
f.flag_for_client=(not f.flag_for_client)and true or false
a:setInfo(f)
end
end,{tonumber(b)})
end
function photo(a,b)
g.network:sendMsg(g.netConst.CS_ACTIVITY_PHOTO_TAKE_PHOTO,function(c,d)
local e=tonumber(c)
local f=a:getInfo()
local h=f.next_photo_id
local i=g.util:getTblLen(f.va_photo)
f.va_photo[i+1]=h
f.next_photo_id=e==0 and h or e
f.photo_num=f.photo_num+1
a:setInfo(f)
b(h)
end,{})
end
function getPhotoWallReward(a)
g.network:sendMsg(g.netConst.CS_ACTIVITY_PHOTO_RECIEVE_SELF_REWARD,function(b,c)
if b=="ok"then
local d=a:getDbData()[1].personalreward
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
local e=a:getInfo()
e.self_reward_time=g.timeManager:getServerTime()
a:setInfo(e)
end
end,{})
end
function getPhotoAllServerReward(a)
g.network:sendMsg(g.netConst.CS_ACTIVITY_PHOTO_RECIEVE_SERVER_REWARD,function(b,c)
if b=="ok"then
local d=a:getDbData()[1].allreward
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
local e=a:getInfo()
e.server_reward_time=g.timeManager:getServerTime()
a:setInfo(e)
end
end,{})
end
function getLoginRewardByDay(a,b)
g.network:sendMsg(g.netConst.CS_ACTIVITY_PHOTO_RECIEVE_LOGIN_REWARD,function(c,d)
if c=="ok"then
local e=a:getDbData()[1]["reward_day"..b]
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
local f=a:getInfo()
local h=g.util:getTblLen(f.va_login)
f.va_login[h+1]=b
f.flag_for_client=(not f.flag_for_client)and true or false
a:setInfo(f)
end
end,{b})
end
function setServerPhoto(a)
local b=g.mainData.actPhotoData:getActStartTime()
local c=g.timeManager:getServerTime()-b
local d=g.mainData.actPhotoData:getInfo()
local e=d.server_photo
for f,h in ipairs(g.mainData.actPhotoData:getDbData()[1].logintimer)do
if c>=h then
e[f]=f
end
end
d.flag_for_client=(not d.flag_for_client)and true or false
a:setInfo(d)
end end)
