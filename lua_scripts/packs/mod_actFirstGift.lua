local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/actFirstGift/ActFirstGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActFirstGiftItem=_RM"actFirstGift.ActFirstGiftItem"
ActFirstGiftProxy=_RM"actFirstGift.ActFirstGiftProxy"
function ctor(a)
super.ctor(a)
a.items={}
a.proxy=ActFirstGiftProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_shouchongItem")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_location=a.panel:getUIByName("Panel_location")
for b=1,5 do
a["panel_"..b]=a.panel:getUIByName("Panel_"..b)
a["Label_word"..b]=a.panel:getUIByName("Label_word"..b)
g.util.addLabelStroke(a["Label_word"..b],ccc3(0x9e,0x2f,0x1a),2)
end
local c=a.panel:getUIByName("Image_reward_bg1")
c:setVisible(false)
local d=a.panel:getUIByName("Image_reward_bg2")
d:setVisible(false)
local e=a.panel:getUIByName("Image_reward_bg3")
e:setVisible(false)
local f=a.panel:getUIByName("Image_recharge_des1")
local h=a.panel:getUIByName("Image_recharge_num1")
local j=a.panel:getUIByName("Image_reward_des1")
local k=f:getSize()
local l=h:getSize()
local m=j:getSize()
local n=f:getPositionX()
h:setPositionX(n+k.width/2+l.width/2+8)
j:setPositionX(h:getPositionX()+l.width/2+m.width/2+10)
local q=a.panel:getUIByName("Image_recharge_des3")
local r=a.panel:getUIByName("Image_recharge_num3")
local s=a.panel:getUIByName("Image_reward_des3")
local t=q:getSize()
local u=r:getSize()
local v=s:getSize()
local w=q:getPositionX()
r:setPositionX(w+t.width/2+u.width/2+8)
s:setPositionX(r:getPositionX()+u.width/2+v.width/2+10)
local z=a.panel:getUIByName("Image_recharge_des2")
local A=a.panel:getUIByName("Image_recharge_num2")
local B=a.panel:getUIByName("Image_reward_des2")
local C=z:getSize()
local D=A:getSize()
local E=B:getSize()
local F=z:getPositionX()
A:setPositionX(F+C.width/2+D.width/2+8)
B:setPositionX(A:getPositionX()+D.width/2+E.width/2+10)
a.button_go=a.panel:getUIByName("Button_have")
a.button_recharge=a.panel:getUIByName("Button_recharge")
end
function createTabEvent(a)
local b={}
b["Button_have"]=function()
a:clickBtn()
end
b["Button_recharge"]=function()
a:clickBtn()
end
return b
end
_B(_M,"createTabSound",3365)
function clickBtn(a)
local b=g.mainData.actFirstGiftData._gold_recharge
local c=a.proxy:chackRechargeIsFullByGold(a.id,b)
if not c then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
local d=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
g.rewardManager:addRewardsByFixTb(a.reward,false)
a:setBtnState()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_22]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_22)
if a.fun then a.fun()end
end
a.proxy:receiveReward(a.id,d)
end
function setBtnState(a)
local b=g.mainData.actFirstGiftData._gold_recharge
local c=a.proxy:chackRechargeIsFullByGold(a.id,b)
if c then
a.button_recharge:setVisible(false)
else
end
a.button_go:setVisible(c)
a.button_recharge:setVisible(not c)
local d=a.proxy:checkIsReceieved(a.id)
if d==1 then
a.button_go:setTouchEnabled(false)
g.util:shader(a.button_go,1,true)
else
a.button_go:setTouchEnabled(true)
g.util:shader(a.button_go,0)
end
end
function setData(a,b,c)
super.setData(a,b,c)
a.id=b["id"]
a.reward=b["reward"]
a.effect=b["effect"]
a.gold=b["gold"]
a.fun=b["fun"]
local d={}
for e,f in ipairs(a.reward)do
d[e]={reward=f,effect=a.effect[e]}
end
a:closeItems()
for g=1,#d do
local h=ActFirstGiftItem:new()
h:setData(d[g])
a.Panel_location:addChild(h)
local i=15+(110*(g-1))
h:setPosition(ccp(i,0))
a.items[g]=h
end
a:setBtnState()
a:setPanelVisibelById(a.id)
end
_B(_M,"closeItems",4346)
function setPanelVisibelById(a,b)
for c=1,5 do
a["panel_"..c]:setVisible(false)
end
a["panel_"..b]:setVisible(true)
end
_B(_M,"dispose",1663) end)
_R("game/modules/actFirstGift/ActFirstGiftItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
a.isEffect=b.effect==1
a:createIcon(b.reward)
end
function createIcon(a,b)
if a._icon==nil then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="touxiangkuang_up"
c.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.effectSprite:setVisible(a.isEffect)
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
a:addChild(a._icon)
a._icon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2+22/2))
else
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end end)
_R("game/modules/actFirstGift/ActFirstGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ActFirstGiftProxy=_RM"actFirstGift.ActFirstGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActFirstGiftCell=_RM"actFirstGift.ActFirstGiftCell"
function ctor(a,b)
a:registerScriptHandler(function(ev)if ev=="enter"then a:onEnter()elseif ev=="exit"then a:onExit()end end)
a.proxy=ActFirstGiftProxy:ins()
a.proxy.initRpShow=false
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_22]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_22)
a:initlayout()
a:setData()
g.guideManager:register(a)
sendNotification(g.noteConst.NOTE_ENTER_SHOUCHONG,{isShow=false})
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_shouchong")
a:addChild(a.panel)
a.Label_3=a.panel:getUIByName("Label_3")
a.Image_title=a.panel:getUIByName("Image_title")
a.listView_list=a.panel:getUIByName("ListView_14")
a.Panel_location=a.panel:getUIByName("Panel_location")
a.Image_fashion_name=a.panel:getUIByName("Image_fashion_name")
g.util.addLabelStroke(a.Label_3,ccc3(0,0,0))
local b=string.format("%sfashion/%s.png",g.resPathConst.Icon,"fashion_qingmeizhuma")
a.Image_fashion_name:loadTexture(b)
local c=1227
if g.mainData.userdata.sex==1 then
c=1226
end
a.armature=g.spineSpriteManager:getLihuiSprite(c)
a.armature:setScale(1.2)
a.Panel_location:addChild(a.armature)
a:initList()
a:addBindable()
end
function addBindable(a)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._goldRechargeChange,a)
end
function removeBindable(a)g.mainData.userdata:unbindSetter("gold_recharge_accum_all",a)end
function _goldRechargeChange(a)
a:setData()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_22]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_22)
end
_B(_M,"resetItem",604)
function setData(a)
local b=a.proxy:getRewardByPlatform(g.SDKUtil.getPL())
for c,d in ipairs(b)do
d.isGet=a.proxy:checkIsReceieved(d.id)
d.fun=function()a:setData()end
end
a:sortByGet(b)
a._listViewAdapter:resetData(b)
a:resetItem()
end
function sortByGet(a,b)
table.sort(b,function(a,b)
if a.isGet~=b.isGet then
if b.isGet==1 then
return true
end
if a.isGet==1 then
return false
end
end
if tonumber(a.id)~=tonumber(b.id)then
return tonumber(a.id)<tonumber(b.id)
end
end)
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_list,ActFirstGiftCell,250,10,1,710,0)
end
function onEnter(a)
super.onEnter(a)
if a.panel and g.layerManager and a:getParent()==g.layerManager.panelLayer and not a._standaloneCentered then
a._standaloneCentered=true
local tg=TouchGroup:create()
local mask=Layout:create()
mask:setSize(g.config.designSize)
g.selfAdaptationBgUtil.setLayoutScaleX(mask)
mask:setBackGroundColorType(LAYOUT_COLOR_SOLID)
mask:setBackGroundColor(ccc3(0,0,0))
mask:setBackGroundColorOpacity(180)
mask:setTouchEnabled(true)
mask:addTouchEventListener(function(s,ev)if ev==TOUCH_EVENT_ENDED then g.moduleManager.close(a:getName())end end)
tg:addWidget(mask)
a:addChild(tg,-1)
local sz=a.panel:getSize()
if sz and sz.width>0 and sz.height>0 then
a.panel:setPosition(ccp((g.config.designSize.width-sz.width)*0.5,(g.config.designSize.height-sz.height)*0.5))
end
end
end
function getName(a)return g.panelNameConst.actFirstGiftPanel end
_B(_M,"createInstance",239)
function dispose(a)
a:removeBindable()
a.armature:dispose()
g.guideManager:unregister(a)
super.dispose(a)
end
function getGuideName(a)return"ActFirstGiftPanel"end
_B(_M,"guideClear",108)
function guideProcess(a,b)
Logger.showInfo("guideProcess--ll")
a._guideDto=b
g.guideManager:nextStep(b)
end end)
_R("game/modules/actFirstGift/ActFirstGiftProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.initRpShow=false
regNotification(g.noteConst.USER_DATA_CHANGE,a._goldRechargeChange,a)
end
function _goldRechargeChange(a)a:getRpState()end
function getDbData(a)
if a.dbDatas then return a.dbDatas end
local b=g.databaseManager.actFirstGiftReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.actFirstGiftReader:getRowById(e)
table.insert(c,f)
end
a.dbDatas=c
return c
end
function getDbLen(a)
if a.dbLen then return a.dbLen end
local b=a:getDbData()
for c,d in ipairs(b)do
if g.SDKUtil.getPL()==d["platform_type"]then
a.dbLen=d["reward_num"]
return a.dbLen
end
end
return 0
end
function getRewardByPlatform(a,b)
local c=a:getDbData()
for d,e in ipairs(c)do
if b==e["platform_type"]then
local f={}
local h=g.timeManager:getServerTime()
local i=g.timeUtil:getDateByTime(h)
local j=tonumber(string.format("%04d%02d%02d%02d%02d%02d",i.year,i.month,i.day,i.hour,i.min,i.sec))
if j>e.reset_time then
for k=1,e["reward_num"]do
table.insert(f,{id=k,reward=e["reward"..k.."_new"],gold=e["gold"..k.."_new"],effect=e["effect"..k.."_new"]})
end
else
for l=1,e["reward_num"]do
table.insert(f,{id=l,reward=e["reward"..l],gold=e["gold"..l],effect=e["effect"..l]})
end
end
a.fdata=f
return f
end
end
return{}
end
function getFirstCharge(a)return g.mainData.userdata:getFirstCharge()end
function getFirstChargeById(a,b)return g.mainData.userdata:getFirstChargeById(b)end
_B(_M,"getResetBeginTime",7489)
function checkIsReceieved(a,b,c)
local d=c
if not d then
d=a:getResetBeginTime()
end
local e=g.mainData.userdata:getFirstChargeById(b)
if not e or e==0 then
return 0
end
if d==0 then
return 1
end
local f=g.timeUtil:getDateByTime(e)
local h=tonumber(string.format("%04d%02d%02d%02d%02d%02d",f.year,f.month,f.day,f.hour,f.min,f.sec))
if h-d>=0 then
return 1
else
return 0
end
end
function chackRechargeIsFullByGold(a,b,c)
local d=a:getRewardByPlatform(g.SDKUtil.getPL())
for e,f in ipairs(d)do
if f["id"]==b then
return c>=f["gold"]
end
end
return nil
end
function receiveReward(a,b,c)
local d=function(d,e)a:onReceiveReward(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_FIRSTGIFT_RECEIVEREWARD,d,{b})
end
function onReceiveReward(a,b,c,d,e)
if b=="ok"then
local f=g.mainData.userdata:getFirstCharge()
local h=g.timeManager:getServerTime()
f[tostring(d)]=h
local i=0
for j,k in pairs(f)do
i=i+1
end
if i==a:getDbLen()then
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end
if e then e()end
end
end
function getRpState(a)
local b=g.mainData.actFirstGiftData._gold_recharge
local c=a:chackRechargeIsFullByGold(1,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SHOUCHONG,isShow=c,isAct=true})
end end)
