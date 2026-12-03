local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/findBack/FindBackCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FindBackProxy=_RM"findBack.FindBackProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"
function ctor(a)
super.ctor(a)
a.proxy=FindBackProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_recover_rewards_cell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_expend=a.panel:getUIByName("Label_expend")
a.Label_recoverNum=a.panel:getUIByName("Label_recoverNum")
a.Button_copper=a.panel:getUIByName("Button_copper")
a.Button_gold=a.panel:getUIByName("Button_gold")
a.Button_copper:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true);
g.util.addLabelStroke(a.Label_expend,ccc3(0x82,0x3d,0x0f),2)
g.util.addLabelStroke(a.panel:getUIByName("Label_des"),ccc3(0x82,0x3d,0x0f),2);
a.Label_countdown=a.panel:getUIByName("Label_countdown")
a.Label_title=a.panel:getUIByName("Label_title")
a.listview=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DisCountItemCell,100,10,1,100,0)
end
function createTabEvent(a)
local b={}
b["Button_copper"]=function(...)a:getReward(2)end
b["Button_gold"]=function(...)a:getReward(1)end
return b
end
function createTabSound(a)
local b={}
b["Button_copper"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getReward(a,b)
local c=b==2 and a.dbData.recover_recharge_cost or a.dbData.recover_gold_cost
if not g.spendManager:checkIsEnoughByInfo(c[1][1],c[1][3],true)then
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local d=a.reward
if(b==2)then
d={}
for e=1,#a.reward do
table.insert(d,{a.reward[e][1],a.reward[e][2],math.ceil(a.reward[e][3]*a.dbData.percentage/10000)})
end
end
local f=function()
a.proxy:recover(function()
g.spendManager:spendByFixSingleData({c[1][1],c[1][3]})
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
if a.fn then a.fn()end
end,b,a.data.id)
end
g.moduleManager.open(g.panelNameConst.findBackOkPanel,{callBack=f,type=b,num=c[1][3],info=d})
end
function addCD(a)
a.Label_countdown:stopAllActions()
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b)
local d=g.timeUtil:getTimeByDate({year=c.year,month=c.month,day=c.day,hour="23",min=59,sec=59})
local e=d-b+1
local f=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
a.Label_countdown:setText(g.timeUtil:getTimeString(e))
if(e<=0)then
a.Label_countdown:stopAllActions()
sendNotification("find_back_reload")
return
end
e=e-1
end),CCDelayTime:create(1)))
a.Label_countdown:runAction(f)
end
function setListView(a)a._listViewAdapter:resetData(a:getRealData(a.reward))end
_B(_M,"getRealData",4566)
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a.reward=b["reward"]
a.dbData=b["dbData"]
a:setListView()
a.Label_expend:setText(a.dbData.recover_gold_cost[1][3])
a.Label_recoverNum:setText(b.num)
a.Label_title:setText(a.dbData.name)
if(a.dbData.percentage)then
a.Button_copper:setVisible(true)
a.Button_gold:setPositionY(-30)
else
a.Button_copper:setVisible(false)
a.Button_gold:setPositionY(4)
end
a:addCD()
a.fn=function()
a.Label_recoverNum:setText(b.num-1)
sendNotification("find_back_reload",{a.data.id})
end
end
_B(_M,"setBtnState",7022)
function dispose(a)
a.proxy=nil
super.dispose(a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
end end)
_R("game/modules/findBack/FindBackOKPanel",function(...) module(...,_SU"BasePanel",_PS)
FindBackProxy=_RM"findBack.FindBackProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"
FindBackProxy=_RM"findBack.FindBackProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.data=c
a.proxy=FindBackProxy:ins()
a:initLayout()
a:setOutSideClose(true)
local d=c.info
a:setListView(d)
end
function setListView(a,b)a._listViewAdapter1:resetData(a:getRealData(b))end
_B(_M,"getRealData",4566)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_recover_rewards_hint")
a:addWidget(a.panel)
a.Label_money_num=a.panel:getUIByName("Label_money_num")
a.Label_money_num:setText(a.data.num)
a.Button_cancel=a.panel:getUIByName("Button_cancel")
a.Button_cancel:setTitleText(lang("dzj_str_24"))
a.Button_confirm=a.panel:getUIByName("Button_confirm")
a.Button_confirm:setTitleText(lang("dzj_str_25"))
a.Button_cancel:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true);
a.Button_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true);
a.Image_copper_icon=a.panel:getUIByName("Image_copper_icon")
a.Image_gold_icon=a.panel:getUIByName("Image_gold_icon")
a.Label_title=a.panel:getUIByName("Label_title")
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_title:setText(lang("dzj_str_21"))
a.Label_des:setText(lang("dzj_str_22"))
a.Label_des2:setText(lang("dzj_str_23"))
a.ListView_label1=a.panel:getUIByName("ListView_show")
if(a.data.type==1)then
a.Image_copper_icon:setVisible(false)
elseif(a.data.type==2)then
a.Image_gold_icon:setVisible(false)
else
a.Image_copper_icon:setVisible(false)
a.Image_gold_icon:setVisible(false)
a.Label_money_num:setVisible(false)
a.Button_cancel:setVisible(false)
a.Button_confirm:setVisible(false)
a.Label_title:setText(lang("dzj_str_13"))
a.Label_des:setVisible(false)
a.Label_des2:setVisible(false)
a.Label_money_num:setVisible(false)
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if(#a.data.info<5)then
local b=a.ListView_label1:getPositionX()
a.ListView_label1:setPositionX(b+(4.5-#a.data.info)*120/2)
end
a._listViewAdapter1=ListViewWithBaseCellAdapter:new()
a._listViewAdapter1:regUI(a.ListView_label1,DisCountItemCell,120,3)
end
function createTabEvent(a)
local b={}
b["Panel_27"]=function(...)a:close()end
b["Button_cancel"]=function(...)a:close()end
b["Button_confirm"]=function(...)
a.data.callBack()
a:close()
end
return b
end
function createTabSound(a)
local b={}
b["Panel_27"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function getName(a)return g.panelNameConst.findBackOkPanel end
function dispose(a)
super.dispose(a)
if a._listViewAdapter1 then
a._listViewAdapter1:dispose()
a._listViewAdapter1=nil
end
end end)
_R("game/modules/findBack/FindBackPanel",function(...) module(...,_SU"BasePanel",_PS)
FindBackProxy=_RM"findBack.FindBackProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FindBackCell=_RM"findBack.FindBackCell"
function ctor(a,b)
super.ctor(a,b)
a:initLayout()
a:setBlackBg()
a:setOutSideClose(true)
a.proxy=FindBackProxy:ins()
regNotification("find_back_reload",a.reloadData,a)
a.proxy:getInfo(function(b)
a.info_data=b
a:dataReady()
end)
end
function reloadData(a,b)
local c=b.data
local d=a.proxy.totalCost
if(c==nil)then
a.proxy:getInfo(function(b)
a.info_data=b
a:dataReady()
end)
return
end
for e=1,#c do
local f=c[e]
for g=1,#a.info_data do
local h=a.info_data[g]
if(h.id==f)then
h.num=h.num-1
local i=h.dbData
d[1]=d[1]-i.recover_gold_cost[1][3]
d[2]=i.percentage and d[2]-i.recover_recharge_cost[1][3]or d[2]
if(h.num==0)then
table.remove(a.info_data,g)
end
break
end
end
end
a.Label_expend:setText(a.proxy.totalCost[1])
a._listViewAdapter1:resetData(a.info_data)
end
function dataReady(a)
a._listViewAdapter1:resetData(a.info_data)
a.Label_expend:setText(a.proxy.totalCost[1])
g.util.addLabelStroke(a.Label_expend,ccc3(0x82,0x3d,0x0f),2);
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_recover_rewards_main")
a:addWidget(a.panel)
a.Button_part=a.panel:getUIByName("Button_part")
a.Button_all=a.panel:getUIByName("Button_all")
a.Button_part:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true);
g.util.addLabelStroke(a.panel:getUIByName("Label_all"),ccc3(0x82,0x3d,0x0f),2);
a.Label_expend=a.panel:getUIByName("Label_expend")
a.CheckBox_18=a.panel:getUIByName("CheckBox_18")
local b=function(b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
a.isShow=false
else
a.isShow=true
end
AudioEngine.playEffectByID(65)
end
a.CheckBox_18:addEventListenerCheckBox(b)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_label1=a.panel:getUIByName("ListView_show")
a._listViewAdapter1=ListViewWithBaseCellAdapter:new()
a._listViewAdapter1:regUI(a.ListView_label1,FindBackCell,190,3)
end
function getReward(a,b)
local c,d=a.proxy:getAllReword(b)
if(#d==0)then
return
end
local e={{b==1 and 2 or 1,0,a.proxy.totalCost[b]}}
if not g.spendManager:checkIsEnoughByInfo(e[1][1],e[1][3],true)then
return
end
if g.util:checkBagsFullByRewards(c)then
return
end
a.proxy:recoverAll(function()
local b=function()
a:close()
end
g.spendManager:spendByFixSingleData({e[1][1],e[1][3]})
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=c,closeCb=b})
sendNotification("find_back_reload",d)
end,b,d)
end
function openOKPanel(a,b)
local function c()
a:getReward(b)
end
g.moduleManager.open(g.panelNameConst.findBackOkPanel,{callBack=c,type=b,num=a.proxy.totalCost[b],info=a.proxy:getAllReword(b)})
end
function createTabEvent(a)
local b={}
b["Panel_1"]=function(...)a:close()end
b["Button_part"]=function(...)a:openOKPanel(2)end
b["Button_all"]=function(...)a:openOKPanel(1)end
return b
end
function createTabSound(a)
local b={}
b["Panel_1"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_part"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_all"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function getName(a)return g.panelNameConst.findBackPanel end
function dispose(a)
super.dispose(a)
removeNotification("find_back_reload",a)
if a._listViewAdapter1 then
a._listViewAdapter1:dispose()
a._listViewAdapter1=nil
end
if(a.isShow==false or(a.info_data and#a.info_data==0))then
g.mainData.findBackData:setShow(false)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ZIYUANZHUIHUI})
end
end end)
_R("game/modules/findBack/FindBackProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)local _type=type _ins=nil
function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)super.ctor(self)end
function isShowRedPoint(self)end
function getInfo(self,fn)local callBackFun=function(ret,args)self:onGetInfo(ret,args,fn)end g.network:sendMsg("recoverReward.getInfo",callBackFun)
end function onGetInfo(self,ret,args,fn)self.dataInfo=(_type(ret)=="table")and ret or{}self.db=g.databaseManager.findBackReader
self.totalCost={0,0}for i=1,#self.dataInfo do local info=self.dataInfo[i]local dbInfo=(_type(info)=="table"and self.db)and self.db:getRowById(info.id)or nil
if _type(info)=="table"and dbInfo~=nil then info.dbData=dbInfo local num=tonumber(info.num)or 0 if _type(dbInfo.recover_gold_cost)=="table"and _type(dbInfo.recover_gold_cost[1])=="table"then
self.totalCost[1]=self.totalCost[1]+(tonumber(dbInfo.recover_gold_cost[1][3])or 0)*num end if dbInfo.percentage and _type(dbInfo.recover_recharge_cost)=="table"and _type(dbInfo.recover_recharge_cost[1])=="table"then
self.totalCost[2]=self.totalCost[2]+(tonumber(dbInfo.recover_recharge_cost[1][3])or 0)*num end end end if(fn)then
fn(ret,args)end end function recover(self,fn,type,id)local callBackFun=function(ret,args)self:onReceiveReward(ret,args,fn)end
g.network:sendMsg("recoverReward.recover",callBackFun,{type,id})end
function recoverAll(self,fn,type,idArray)g.network:sendMsg("recoverReward.recoverAll",fn,{type,idArray})
end function getAllReword(self,type)local info={}local idArray={}if _type(self.dataInfo)~="table"then
return info,idArray end for i=1,#self.dataInfo do local item=self.dataInfo[i]if _type(item)=="table"and item.dbData~=nil then
local reward=_type(item.reward)=="table"and item.reward or{}local isOK=(type==2 and item.dbData.percentage or type==1)
for k=1,(tonumber(item.num)or 0)do if(isOK)then table.insert(idArray,item.id)end for j=1,#reward do if(type==2 and item.dbData.percentage)then
table.insert(info,{reward[j][1],reward[j][2],math.ceil(reward[j][3]*item.dbData.percentage/10000)})elseif(type==1)then
table.insert(info,reward[j])end end end end end return info,idArray end
function onReceiveReward(self,ret,args,fn)if(fn)then fn(ret,args)end end
end end,true)
