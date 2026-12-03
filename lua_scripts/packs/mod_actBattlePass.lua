local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/actBattlePass/ActBattlePassChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActBattlePassChooseCell=_RM"actBattlePass.cell.ActBattlePassChooseCell"
_B(_M,"dispose",1271)
function ctor(a,b)
super.ctor(a,b)
a:initLayout()
a:setData()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_choose")
a:addWidget(a.panel)
a.Label_title=a.panel:getUIByName("Label_title")
a.Label_tips1=a.panel:getUIByName("Label_tips1")
a.ListView_list=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ActBattlePassChooseCell,276,5,2,475,5)
end
function setData(a)
a.datas={}
local b=g.databaseManager.actBattlePassOptionalReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.actBattlePassOptionalReader:getRowById(d)
table.insert(a.datas,e)
end
a._listViewAdapter:resetData(a.datas)
end
function getName(a)return g.panelNameConst.actBattlePassChoosePanel end end)
_R("game/modules/actBattlePass/ActBattlePassPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActNineYearsProxy=_RM"actBattlePass.ActBattlePassProxy"
ActBattlePassItemCell=_RM"actBattlePass.cell.ActBattlePassItemCell"
ActBattlePassTaskCell=_RM"actBattlePass.cell.ActBattlePassTaskCell"
function dispose(a)
a:removeNoter()
a:removeBindable()
a.proxy.chooseId=nil
a._listViewAdapter:dispose()
a._listViewTaskAdapter:dispose()
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActNineYearsProxy:ins()
a.proxy:checkDataAvialable(function(...)
a.proxy.chooseId=g.mainData.actBattlePassData.passId
a:dataReady()
g.mainData.actBattlePassData:updateRedPoint()
end)
end
function dataReady(a)
a:initLayout()
a:setItemListData()
a:setTaskListData()
a:addNoter()
a:addBindable()
end
function addNoter(a)
regNotification(g.noteConst.NOTE_BATTLE_PASS_CHOOSE_REFRESH,a.refreshItem,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_BATTLE_PASS_CHOOSE_REFRESH,a)end
function addBindable(a)
g.mainData.actBattlePassData:bindSetter("passId",a._passIdChange,a)
g.mainData.actBattlePassData:bindSetter("passScore",a._passScoreChange,a)
end
function removeBindable(a)
g.mainData.actBattlePassData:unbindSetter("passId",a)
g.mainData.actBattlePassData:unbindSetter("passScore",a)
end
function _passScoreChange(a)a:setTaskListData()end
function _passIdChange(a)
a.proxy.chooseId=g.mainData.actBattlePassData.passId
a:refreshItem()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_main")
a:addWidget(a.panel)
a.Button_entrance=a.panel:getUIByName("Button_entrance")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.Image_bought=a.panel:getUIByName("Image_bought")
a.Label_recharge=a.panel:getUIByName("Label_recharge")
a.Label_entranceDes=a.panel:getUIByName("Label_entranceDes")
g.util.addLabelStroke(a.Label_recharge,ccc3(0xa0,0x3a,0x22))
g.util.addLabelStroke(a.Label_entranceDes,ccc3(0xda,0x44,0x16))
a.ListView_rechargeReward=a.panel:getUIByName("ListView_rechargeReward")
a.ListView_task=a.panel:getUIByName("ListView_task")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_time=a.panel:getUIByName("Label_time")
a.lb_time=a.panel:getUIByName("Label_activityTime")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)
local b=g.timeManager:getServerTime()
local c=g.festivalManager:getDb(g.festivalConst.BATTLEPASS_OPTIONAL)
a._timeAdapter:setLessTime(c.endTime-b)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rechargeReward,ActBattlePassItemCell,80,0,1,80,0)
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_task,ActBattlePassTaskCell,114,0,1,660,0)
a:panelReady()
a:setButtonStatus()
end
function setButtonStatus(a)
a.Button_recharge:setVisible(true)
a.Image_bought:setVisible(false)
if a.proxy.chooseId and a.proxy.chooseId>0 then
local b=g.databaseManager.actBattlePassOptionalReader:getRowById(a.proxy.chooseId)
a.Label_recharge:setText(string.format(lang("translate_3118"),b["price"]))
else
a.Label_recharge:setText(lang("translate_4484"))
end
if g.mainData.actBattlePassData.passId>0 then
a.Button_recharge:setVisible(false)
a.Button_entrance:setVisible(false)
a.Image_bought:setVisible(true)
end
end
function refreshItem(a)
a:setItemListData()
a:setTaskListData()
a:setButtonStatus()
end
function setItemListData(a)
local b={1,1,1,1}
if a.proxy.chooseId and a.proxy.chooseId>0 then
local c=g.databaseManager.actBattlePassOptionalReader:getRowById(a.proxy.chooseId)
b=c["buy_reward"]
end
a._listViewAdapter:resetData(b)
end
function setTaskListData(a)
local b={}
local c={}
if a.proxy.chooseId and a.proxy.chooseId>0 then
local d=g.databaseManager.actBattlePassOptionalReader:getRowById(a.proxy.chooseId)
c=d["battlePass_reward"]
if a.ListView_task then
g.util:performWithDelay(a.ListView_task,function()
a.proxy.palyEffect=false
end,0.5)
end
end
for e,f in ipairs(a.proxy.dbData)do
b[e]={}
b[e]["id"]=e
b[e]["normal"]=f
b[e]["high"]=c
b[e]["isGet"]=a:cellIsGet(b[e])
end
a:sortByGet(b)
a._listViewTaskAdapter:resetData(b)
end
function cellIsGet(a,b)
local c=b["normal"]
if g.mainData.actBattlePassData.passScore>=c["integral"]then
local d=g.mainData.actBattlePassData.passInfo
local e=d[tostring(c["id"])]or{}
return e["normal"]and e["high"]
end
return false
end
_B(_M,"sortByGet",6286,"timeChangeCallback",1610)
function timeEndCallback(a)
g.alertSuspend:showAlert(lang("newYear_5"))
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.introductionPanel)then
g.moduleManager.close(g.panelNameConst.introductionPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actBattlePassChoosePanel)then
g.moduleManager.close(g.panelNameConst.actBattlePassChoosePanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actBattlePassRemindPanel)then
g.moduleManager.close(g.panelNameConst.actBattlePassRemindPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actBattlePassPanel)then
g.moduleManager.close(g.panelNameConst.actBattlePassPanel)
end
end
function createTabEvent(a)
local b={}
b["Button_exit"]=function(...)
a:close()
end
b["Button_introduction"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,156)
end
b["Button_go"]=function(...)
g.moduleManager.open(g.panelNameConst.taskPanel,{page=1})
end
b["Button_entrance"]=function(...)
g.moduleManager.open(g.panelNameConst.actBattlePassChoosePanel)
end
b["Button_recharge"]=function(...)
if a.proxy.chooseId and a.proxy.chooseId>0 then
g.moduleManager.open(g.panelNameConst.actBattlePassRemindPanel,a.proxy.chooseId)
else
g.moduleManager.open(g.panelNameConst.actBattlePassChoosePanel)
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_entrance"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.actBattlePassPanel end end)
_R("game/modules/actBattlePass/ActBattlePassProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function essentialData(a)
return{
g.mainData.actBattlePassData
}
end
function ctor(a)
super.ctor(a)
a.palyEffect=false
a.chooseId=nil
a.dbData=a:getFDBData()
end
function getFDBData(a)
a.datas={}
local b=g.festivalManager:getDb(g.festivalConst.BATTLEPASS_OPTIONAL):getAllIds()
for c,d in ipairs(b)do
local e=g.festivalManager:getDb(g.festivalConst.BATTLEPASS_OPTIONAL):getRowById(d)
table.insert(a.datas,e)
end
return a.datas
end
function getTaskExtraAllReward(a,b)
local c=#a.dbData
local d=g.databaseManager.actBattlePassOptionalReader:getRowById(b)
local e={}
for f,h in ipairs(d["battlePass_reward"])do
e[f]={}
e[f][1]=h[1]
e[f][2]=h[2]
e[f][3]=h[3]*c
end
return e
end
function recvReward(a,b,c)
local d=function(d,e)a:onRecvReward(d,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_BATTLE_PASS_RECVREWARD,d,{b})
end
function onRecvReward(a,b,c,d)
if b=="ok"then
local e=g.mainData.actBattlePassData.passInfo
if not e[tostring(c)]then e[tostring(c)]={}end
local f={}
if not e[tostring(c)]["normal"]then
e[tostring(c)]["normal"]=true
f=a:mergeTable(f,a.dbData[c]["normal_reward"])
end
if g.mainData.actBattlePassData.passId>0 then
if not e[tostring(c)]["high"]then
e[tostring(c)]["high"]=true
local h=g.databaseManager.actBattlePassOptionalReader:getRowById(g.mainData.actBattlePassData.passId)
f=a:mergeTable(f,h["battlePass_reward"])
end
end
g.rewardManager:addRewardsByFixTb(f,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f,true)
g.mainData.actBattlePassData:updateRedPoint()
if d then d()end
elseif b=="cfg error"then
g.alertSuspend:showAlert(lang("translate_4153"))
elseif b=="not open"then
g.alertSuspend:showAlert(lang("ui_1718"))
elseif b=="'id error"then
g.alertSuspend:showAlert(lang("translate_4485"))
elseif b=="have received"then
g.alertSuspend:showAlert(lang("activity_binding_reward"))
elseif b=="not enough"then
g.alertSuspend:showAlert(lang("translate_4486"))
end
end
_B(_M,"mergeTable",5249)
function useVoucher(a,b,c)
local d=function(b,d)a:onUseVoucher(b,d,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_BATTLE_PASS_USEVOUCHER,d,{b})
end
function onUseVoucher(a,b,c,d)
if b=="ok"then
if d then d()end
g.alertSuspend:showAlert(lang("translate_4487"))
elseif b=="voucher not enough"then
g.alertSuspend:showAlert(lang("translate_4487"))
elseif b=="not open"then
g.alertSuspend:showAlert(lang("ui_1718"))
elseif b=="already bought"then
g.alertSuspend:showAlert(lang("translate_4488"))
elseif b=="gift id error"then
g.alertSuspend:showAlert(lang("translate_4489"))
end
end end)
_R("game/modules/actBattlePass/ActBattlePassRemindPanel",function(...) module(...,_SU"BasePanel",_PS)
ActNineYearsProxy=_RM"actBattlePass.ActBattlePassProxy"
_B(_M,"dispose",965)
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=ActNineYearsProxy:ins()
a.id=c
a:initLayout()
a:setData()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_remind")
a:addWidget(a.panel)
a.Label_tishi=a.panel:getUIByName("Label_tishi")
a.Label_tishi2=a.panel:getUIByName("Label_tishi2")
a.Label_tishi3=a.panel:getUIByName("Label_tishi3")
a.Label_tishi4=a.panel:getUIByName("Label_tishi4")
a.Label_name=a.panel:getUIByName("Label_name")
a.Button_cancel=a.panel:getUIByName("Button_cancel")
a.Button_confirm=a.panel:getUIByName("Button_confirm")
a.Button_cancel:enableTitleStroke(ccc3(0x9e,0x29,0x1b),1,true);
a.Button_confirm:enableTitleStroke(ccc3(0x9e,0x29,0x1b),1,true);
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a)
a.data=g.databaseManager.actBattlePassOptionalReader:getRowById(a.id)
a.Label_name:setText(a.data["name"])
end
function createTabEvent(a)
local b={}
b["Button_cancel"]=function(...)
a:close()
end
b["Button_confirm"]=function(...)
a:purchaseCallF()
a:close()
g.moduleManager.close(g.panelNameConst.actBattlePassChoosePanel)
end
return b
end
_B(_M,"createTabSound",3342)
function purchaseCallF(a)
local b="04"
local c=a.data[g.SDKUtil.getPL()]
local d=29
local e=g.databaseManager.payReader:getRowById(c)
if g.mainData.bagData:getNumByTempId(e.moneytransferticket)>0 then
local f=function()g.alertSuspend:showAlert(lang("translate_4482"))end
return a.proxy:useVoucher(a.data.id,f)
end
g.SDKUtil.pay(tostring(e.id),tostring(e.consume_money),b,e.title,e.currency_name,e.des,{d,a.data.id,c})
end
function getName(a)return g.panelNameConst.actBattlePassRemindPanel end end)
_R("game/modules/actBattlePass/cell/ActBattlePassChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"reward.cell.RewardItem2"
ActNineYearsProxy=_RM"actBattlePass.ActBattlePassProxy"
function dispose(a)
a._listViewAdapter1:dispose()
a._listViewAdapter2:dispose()
a.proxy=nil
super.dispose(a)
end
_B(_M,"ctor",2406)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_chooseCell")
a:addChild(a.panel)
a.Label_des1=a.panel:getUIByName("Label_des1")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_price=a.panel:getUIByName("Label_price")
a.Button_choose=a.panel:getUIByName("Button_choose")
g.util.addLabelStroke(a.Label_name,ccc3(0x63,0x44,0x30))
g.util.addLabelStroke(a.Label_des1,ccc3(0x2e,0x0f,0x03))
g.util.addLabelStroke(a.Label_des2,ccc3(0x2e,0x0f,0x03))
g.util.addLabelStroke(a.Label_price,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.Label_des,ccc3(0x9e,0x29,0x1b))
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_bg1=a.panel:getUIByName("Image_bg1")
a.ListView_reward1=a.panel:getUIByName("ListView_reward1")
a.ListView_reward2=a.panel:getUIByName("ListView_reward2")
a._listViewAdapter1=ListViewWithBaseCellAdapter:new()
a._listViewAdapter1:regUI(a.ListView_reward1,nil,60,5,1,60,0)
a._listViewAdapter1:regCellCreater(function()
local b=a._listViewAdapter1:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new(2)
b:setCellType("RewardCell")
return b
end,a)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.ListView_reward2,nil,60,5,1,60,0)
a._listViewAdapter2:regCellCreater(function()
local b=a._listViewAdapter2:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new(2)
b:setCellType("RewardCell")
return b
end,a)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_choose"]=function(...)
a.proxy.chooseId=a.data["id"]
a.proxy.palyEffect=true
sendNotification(g.noteConst.NOTE_BATTLE_PASS_CHOOSE_REFRESH)
g.moduleManager.close(g.panelNameConst.actBattlePassChoosePanel)
end
b["Button_price"]=function(...)
g.moduleManager.open(g.panelNameConst.actBattlePassRemindPanel,a.data["id"])
end
return b
end
function createTabSound(a)
local b={}
b["Button_choose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_price"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a.extraAllReward=a.proxy:getTaskExtraAllReward(b["id"])
a.Label_name:setText(b["name"])
a.Label_price:setText(string.format(lang("translate_3118"),b["price"]))
a._listViewAdapter1:resetData(b["buy_reward"])
a._listViewAdapter2:resetData(a.extraAllReward)
a.Image_bg:loadTexture(string.format("%s/%s.png",g.resPathConst.UiSource,a.data.pic))
a.Image_bg1:loadTexture(string.format("%s/%s.png",g.resPathConst.UiSource,a.data.pic2))
if a.proxy.chooseId==b.id then
a.Label_des:setText(lang("translate_4483"))
g.util:shader(a.Button_choose,1)
a.Button_choose:setTouchEnabled(false)
else
a.Label_des:setText(lang("ui_577"))
g.util:shader(a.Button_choose,0)
a.Button_choose:setTouchEnabled(true)
end
end end)
_R("game/modules/actBattlePass/cell/ActBattlePassItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_main_itemCell")
a:addChild(a.panel)
a.Image_add=a.panel:getUIByName("Image_add")
a.Image_received=a.panel:getUIByName("Image_received")
a.Image_rechargeReward_item=a.panel:getUIByName("Image_rechargeReward_item")
g.uiEffectUtil:playBreathing(a.Image_add,1.5,1.15)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",4705,"createTabSound",1929)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a.Image_add:setVisible(true)
a.Image_received:setVisible(false)
if b==1 then
return
end
if g.mainData.actBattlePassData.passId>0 then
a:createIcon(b)
a:setItemStatus()
a.Image_add:setVisible(false)
a.effectSprite:setVisible(false)
else
g.util:performWithDelay(a,function()
a:createIcon(b)
a:setItemStatus()
a.Image_add:setVisible(false)
g.util:performWithDelay(a._icon,function()
a.effectSprite:setVisible(false)
end,2)
end,0.2)
end
end
function createIcon(a,b)
if a._icon==nil then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="battlePass_effect"
c.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("battlePass_effect")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setScale(70/120)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_rechargeReward_item:addChild(a._icon)
a._icon:setAnchorPoint(ccp(.5,.5))
a._icon:addNode(a.effectSprite)
if a._icon.setNumFontSize then
a._icon:setNumFontSize(18)
end
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
else
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
function setItemStatus(a)
if g.mainData.actBattlePassData.passId>0 then
a.Image_received:setVisible(true)
a.effectSprite:setVisible(false)
end
end end)
_R("game/modules/actBattlePass/cell/ActBattlePassTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActBattlePassTaskItemCell=_RM"actBattlePass.cell.ActBattlePassTaskItemCell"
ActBattlePassTaskNormalItemCell=_RM"actBattlePass.cell.ActBattlePassTaskNormalItemCell"
ActNineYearsProxy=_RM"actBattlePass.ActBattlePassProxy"
function dispose(a)
a:removeItem()
a.proxy=nil
super.dispose(a)
end
_B(_M,"ctor",2406)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_taskCell")
a:addChild(a.panel)
a.Label_desc=a.panel:getUIByName("Label_desc")
a.Label_value=a.panel:getUIByName("Label_value")
a.Label_process=a.panel:getUIByName("Label_process")
a.Label_pointValue=a.panel:getUIByName("Label_pointValue")
a.Panel_normalReward=a.panel:getUIByName("Panel_normalReward")
a.Panel_normalReward1=a.panel:getUIByName("Panel_normalReward1")
a.Panel_normalReward2=a.panel:getUIByName("Panel_normalReward2")
a.Button_goto=a.panel:getUIByName("Button_goto")
a.Button_get=a.panel:getUIByName("Button_get")
a.Button_goon=a.panel:getUIByName("Button_goon")
a.Image_done=a.panel:getUIByName("Image_done")
a.Label_get=a.panel:getUIByName("Label_get")
a.Label_goon=a.panel:getUIByName("Label_goon")
g.util.addLabelStroke(a.Label_get,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.Label_goon,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
a.normalData=b["normal"]
a.highData=b["high"]
a.Label_value:setText(a.normalData["integral"])
a.Label_process:setText(g.mainData.actBattlePassData.passScore)
a.Label_pointValue:setText("/"..a.normalData["integral"])
a:removeItem()
a.normalItem=ActBattlePassTaskNormalItemCell:new()
a.Panel_normalReward:addChild(a.normalItem)
a.normalItem:setData(a.normalData["normal_reward"][1],a.normalData.id)
a.item1=ActBattlePassTaskItemCell:new()
a.item2=ActBattlePassTaskItemCell:new()
a.Panel_normalReward1:addChild(a.item1)
a.Panel_normalReward2:addChild(a.item2)
for d,e in ipairs(a.highData)do
if a["item"..d]then
a["item"..d]:setData(e,a.normalData.id)
end
end
a:setButtonStatus()
end
function hideItemEffect(a)
if a.item1 .battlePassEffect then
a.item1:removeBattlePassEffect()
end
if a.item2 .battlePassEffect then
a.item2:removeBattlePassEffect()
end
end
function setButtonStatus(a)
a.Button_goto:setVisible(false)
a.Button_get:setVisible(false)
a.Button_goon:setVisible(false)
a.Image_done:setVisible(false)
if g.mainData.actBattlePassData.passScore>=a.normalData["integral"]then
local b=g.mainData.actBattlePassData.passInfo
local c=b[tostring(a.normalData["id"])]or{}
if not c["normal"]then
a.Button_get:setVisible(true)
elseif not c["high"]then
a.Button_goon:setVisible(true)
else
a.Image_done:setVisible(true)
end
else
a.Button_goto:setVisible(true)
end
end
function removeItem(a)
if a.normalItem then
a.normalItem:dispose()
a.normalItem:removeFromParentAndCleanup(true)
a.normalItem=nil
end
if a.item1 then
a.item1:dispose()
a.item1:removeFromParentAndCleanup(true)
a.item1=nil
end
if a.item2 then
a.item2:dispose()
a.item2:removeFromParentAndCleanup(true)
a.item2=nil
end
end
function createTabEvent(a)
local b={}
b["Button_goto"]=function(...)
g.moduleManager.open(g.panelNameConst.taskPanel,{page=1})
end
b["Button_get"]=function(...)
local b=function()a:setData(a.data,a.index)end
a.proxy:recvReward(a.normalData["id"],b)
end
b["Button_goon"]=function(...)
if g.mainData.actBattlePassData.passId==0 then
g.moduleManager.open(g.panelNameConst.actBattlePassChoosePanel)
return
end
local b=function()a:setData(a.data,a.index)end
a.proxy:recvReward(a.normalData["id"],b)
end
return b
end
function createTabSound(a)
local b={}
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/actBattlePass/cell/ActBattlePassTaskItemCell",function(...) module(...,_SU"BaseUI",_PS)
ActNineYearsProxy=_RM"actBattlePass.ActBattlePassProxy"
function dispose(a)
a.proxy=nil
a:removeBattlePassEffect()
super.dispose(a)
end
_B(_M,"ctor",2406)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_main_itemCell")
a:addChild(a.panel)
a.Image_add=a.panel:getUIByName("Image_add")
a.Image_received=a.panel:getUIByName("Image_received")
a.Image_rechargeReward_item=a.panel:getUIByName("Image_rechargeReward_item")
a.Image_received:setVisible(false)
g.uiEffectUtil:playBreathing(a.Image_add,1.5,1.15)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",4705,"createTabSound",1929)
function setData(a,b,c)
a.id=c
a.Image_received:setVisible(false)
if a.proxy.palyEffect then
g.util:performWithDelay(a,function()
a:createIcon(b)
a:setItemStatus()
a:palyBattlePassEffect()
a.Image_add:setVisible(not a.proxy.chooseId)
end,0.2)
else
a:createIcon(b)
a:setItemStatus()
a.Image_add:setVisible(not a.proxy.chooseId)
end
end
function palyBattlePassEffect(a)
if a.battlePassEffect==nil then
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="battlePass_effect"
b.path="common/"
a.battlePassEffect=g.actionDisplayManager:getActionSprite(b)
a.battlePassEffect:playArmature("battlePass_effect")
a.battlePassEffect:playArmatureWithIndex(0)
a.battlePassEffect:play()
a.battlePassEffect:setScale(80/120)
a.battlePassEffect:setAnchorPoint(ccp(0.5,0.5))
a._icon:addNode(a.battlePassEffect)
a.battlePassEffect:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
else
a.battlePassEffect:dispose()
a.battlePassEffect:removeFromParentAndCleanup(true)
a.battlePassEffect=nil
a:palyBattlePassEffect()
end
end
function removeBattlePassEffect(a)
if a.battlePassEffect then
a.battlePassEffect:dispose()
a.battlePassEffect:removeFromParentAndCleanup(true)
a.battlePassEffect=nil
end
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
a.effectSprite:setScale(0.8)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_rechargeReward_item:addChild(a._icon)
a._icon:setAnchorPoint(ccp(.5,.5))
a.effectSprite:setVisible(false)
a._icon:addNode(a.effectSprite)
if a._icon.setNumFontSize then
a._icon:setNumFontSize(18)
end
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
else
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
function setItemStatus(a)
local b=a.proxy.dbData[a.id]
if g.mainData.actBattlePassData.passId>0 then
a.Image_add:setVisible(false)
if b["integral"]<=g.mainData.actBattlePassData.passScore then
local c=g.mainData.actBattlePassData.passInfo
if c[tostring(a.id)]and c[tostring(a.id)].high then
a.Image_received:setVisible(true)
else
a.Image_received:setVisible(false)
a.effectSprite:setVisible(true)
end
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/actBattlePass/cell/ActBattlePassTaskNormalItemCell",function(...) module(...,_SU"BaseUI",_PS)
ActNineYearsProxy=_RM"actBattlePass.ActBattlePassProxy"
_B(_M,"dispose",965,"ctor",2406)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_battlePass_optional_main_itemCell")
a:addChild(a.panel)
a.Image_add=a.panel:getUIByName("Image_add")
a.Image_received=a.panel:getUIByName("Image_received")
a.Image_rechargeReward_item=a.panel:getUIByName("Image_rechargeReward_item")
a.Image_received:setVisible(false)
a.Image_add:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",4705,"createTabSound",1929)
function setData(a,b,c)
a:createIcon(b)
local d=a.proxy.dbData[c]
a.effectSprite:setVisible(false)
a.Image_add:setVisible(false)
if d["integral"]<=g.mainData.actBattlePassData.passScore then
local e=g.mainData.actBattlePassData.passInfo
if e[tostring(c)]and e[tostring(c)].normal then
a.Image_received:setVisible(true)
else
a.Image_received:setVisible(false)
a.effectSprite:setVisible(true)
end
end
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
a.effectSprite:setScale(0.8)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_rechargeReward_item:addChild(a._icon)
a._icon:setAnchorPoint(ccp(.5,.5))
a._icon:addNode(a.effectSprite)
if a._icon.setNumFontSize then
a._icon:setNumFontSize(18)
end
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
else
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
_B(_M,"createInstance",239) end)
