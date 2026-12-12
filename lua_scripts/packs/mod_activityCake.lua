local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RU=_P.ru _R("game/modules/activityCake/ActivityCakeMakePanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ActivityCakeRewardPreviewCell=_RM
"activityCake.ActivityCakeRewardPreviewCell"CakeProxy=_RM"activityCake.ActivityCakeProxy"function ctor(a,b,c)super.ctor(a,b)a
._proxy=CakeProxy:ins()a:_initData()a._cb=c a:initLayout()a:setOutSideClose(true)a:_addNotification()end function getName(a)
return g.panelNameConst.activityCakeMakePanel end function initLayout(a)a._panel=g.baseJsonUI:new"UI_activity_cake_make"a:
addWidget(a._panel)a._labelOwnNum=a._panel:getUIByName"Label_ownNum"a._labelNum=a._panel:getUIByName"Label_num"a._iconCreame=
a._panel:getUIByName"Image_cream"a._icon=a._panel:getUIByName"Image_icon"a._panel:addEvent(a:_createEventTab())a._panel:
addTouchBeginSoundMap(a:_createTabSound())a._labelOwnNum:setText(a._ownNum)a._labelNum:setText(a._num)a._iconCreame:
setVisible(false)local b=g.mainData.activityCakeData:getCreamTid()local c=g.priceIconFactory:createIconByTable({4,b,1},g.
priceTypeConst.TYPE_5,true)a._icon:addChild(c)end function _createEventTab(a)local b={}b.Button_min=function()a._num=1 a.
_labelNum:setText(a._num)end b.Button_reduce10=function()a._num=a._num-10 if a._num<1 then a._num=1 end a._labelNum:setText(a
._num)end b.Button_reduce=function()if a._num>1 then a._num=a._num-1 end a._labelNum:setText(a._num)end b.Button_add=function
()if a._num<a._ownNum then a._num=a._num+1 end a._labelNum:setText(a._num)end b.Button_add10=function()a._num=a._num+10 if a.
_num>a._ownNum then a._num=a._ownNum end if a._num<1 then a._num=1 end a._labelNum:setText(a._num)end b.Button_max=function()
a._num=a._ownNum if a._num<1 then a._num=1 end a._labelNum:setText(a._num)end b.Button_confirm=function()if a._ownNum==0 then
g.alertSuspend:showAlert(lang"translate_2252")else a._proxy:addCream(a._num,function()if a._cb then a._cb()end a:close()end)
end end b.Button_cancel=function()a:close()end return b end function _createTabSound(a)local b={}b.Button_min=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_reduce10=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reduce=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add10=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_max=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function dispose(a)a:_deleteNotification()super.dispose(a)end _B(_M,"_addNotification",1431,
"_deleteNotification",841)function onBagDataChange(a)a._ownNum=g.mainData.bagData:getNumByTempId(g.mainData.activityCakeData:
getCreamTid())a._labelOwnNum:setText(a._ownNum)end function _initData(a)a._ownNum=g.mainData.bagData:getNumByTempId(g.
mainData.activityCakeData:getCreamTid())a._num=math.max(a._ownNum,1)end end)_R("game/modules/activityCake/ActivityCakePanel",
function(...)module(...,_SU"BasePanel",_PS)LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"CakeProxy=_RM
"activityCake.ActivityCakeProxy"UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b)super.ctor(a,b)a._proxy=CakeProxy:ins()a.
_cakeFinish=false a._proxy:checkDataAvialable(function()a:initLayout()end)g.assetManager:loadRes("common/baoxiangTX_A_1")g.
assetManager:loadRes("common/zhounianqing_sanzaichunqiuTX")g.assetManager:loadRes("common/zhounianqingTX_anniu")end function
initLayout(a)a._panel=g.baseJsonUI:new("UI_activity_cake_main")a:addWidget(a._panel)local iht=a._panel:getWidgetByName("Image_huodongtiao")if iht and iht.setScale9Enabled then iht:setScale9Enabled(true)end a._labelTime=a._panel:getUIByName(
"Label_num_3")a._labelWeightSelf=a._panel:getUIByName("Label_num_1")a._labelWeightWorld=a._panel:getUIByName("Label_num_2")a.
_progressBar=a._panel:getUIByName("ProgressBar")a._buttonExit=a._panel:getUIByName("Button_exit")a._button_press=a._panel:
getUIByName("Button_press")a._buttonCake={}a._imageCake={}a._panelCake={}a._availableCake={}a._labelWeight={}a._dontclick={}a
._Image_weight_label={}a._effectTable={}for b=1,5 do a["_button_box"..b]=a._panel:getUIByName("Button_box"..b)a["_button_box"
..b.."_0"]=a._panel:getUIByName("Button_box"..b.."_0")a["_Label_box"..b]=a._panel:getUIByName("Label_box"..b)a._effectTable[b
]=CCArmature:create("baoxiangTX_A_1")a._effectTable[b]:setPosition(ccp(0,a["_button_box"..b]:getSize().height/2-15))local c=a
._effectTable[b]:getAnimation()c:play("baoxiangTX_A_1",-1,-1,1)a._effectTable[b]:setScale(0.8)a["_button_box"..b]:addNode(a.
_effectTable[b])end for d=1,3 do a._buttonCake[d]=a._panel:getUIByName("Button_cake"..d)a._imageCake[d]=a._panel:getUIByName(
"Image_cake"..d)a._panelCake[d]=a._panel:getUIByName("Panel_cake"..d)a._availableCake[d]=a._panel:getUIByName(
"Image_kelingjiang"..d)a._labelWeight[d]=a._panel:getUIByName("Label_weight"..d)a._Image_weight_label[d]=a._panel:
getUIByName("Image_weight_label_"..d)g.uiEffectUtil:playFloat(a._availableCake[d],ccp(-10,-10),ccp(10,10),0.5)end a.
_shiningWords=a._panel:getUIByName("Image_faguangzi")a._shiningWords:setVisible(false)a._panel:addEvent(a:_createEventTab())a
._panel:addTouchBeginSoundMap(a:_createTabSound())a:_regCakeButtons()a:_initTimer()a:_updateView()end function upToTopLayer(a
)if not a._cakeFinish then return end a._cakeFinish=false AudioEngine.playEffectByID(547)end function _regCakeButtons(a)for b
,c in ipairs(a._panelCake)do c:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then a._buttonCake[b]:setScale(1.1)
AudioEngine.playEffectByID(2)elseif d==TOUCH_EVENT_ENDED then a._buttonCake[b]:setScale(1.0)a:_tapCake(b)elseif d==
TOUCH_EVENT_CANCELED then a._buttonCake[b]:setScale(1.0)elseif d==TOUCH_EVENT_MOVED then local e=tolua.cast(c:
getTouchMovePos(),"CCPoint")if c:hitTest(e)then a._buttonCake[b]:setScale(1.1)else a._buttonCake[b]:setScale(1.0)end end end)
end end function _tapCake(a,b)if g.mainData.activityCakeData:isRewardedSelfById(b)then return end a._proxy:getRewardSelf(b,
function()a:_updateView()for b=1,g.mainData.activityCakeData.SELF_TIER do if not g.mainData.activityCakeData:
isRewardedSelfById(b)then return end end a._cakeFinish=true end)end function _createEventTab(a)local b={}b["Button_exit"]=
function()a:close()end b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,59)end b[
"Button_jiangliyulan"]=function()g.moduleManager.open(g.panelNameConst.activityCakeRewardPreviewPanel)end b["Button_press"]=
function()UIEffectUtil:playArmatureOnce("zhounianqingTX_anniu",nil,ccp(0,0),0,a._button_press,nil)g.moduleManager.open(g.
panelNameConst.activityCakeMakePanel,function()a:_updateView()end)end for c=1,5 do b["Button_box"..c]=function()a:
getRewardWorld(c)end b["Button_box"..c.."_0"]=function()a:getRewardWorld(c)end end return b end function _getScale(a,b)local
c=a._panel:getContentSize()local d=CCArmature:create("zhounianqing_yanhuaTX_cuanhua")local e=d:getContentSize()local f=c.
width/e.width local g=c.height/e.height local h=d:getAnchorPoint()return ccp(c.width/2,c.height/2),ccp(f,g)end function
getRewardWorld(a,b,...)local db=a._db or(g.mainData.activityCakeData:getDb()and g.mainData.activityCakeData:getDb():getRowById(1))if not db or not db.weight_number then return end local c=function()if g.mainData.activityCakeData:checkRewardIsGetById(b)then return end a._proxy:
getRewardWorld(b,function()a:_updateView()end)end local d={type=b,info={id=b,score=db.weight_number[b],reward=db[
"weight_reward"..b]},cb=c}g.moduleManager.open(g.panelNameConst.activityCakeWoldRewardPanel,d)end function _createTabSound(a)
local b={}b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_jiangliyulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_press"]=g.soundConst.SOUND_UI_NORMAL_CLICK for c=1,5 do b
["Button_box"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK end return b end function getName(a)return g.panelNameConst.
activityCakePanel end function _initTimer(a)if not a._sec then local b=g.timeManager:getServerTime()local c=g.mainData.
activityCakeData:getEndTime()or b a._sec=c-b end a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.
_labelTime,a._cdTimeUpdate,a,a._cdTimerClose,a)a._timeLblAdapter:setLessTime(a._sec)end _B(_M,"_cdTimeUpdate",2182,
"_cdTimerClose",143)function dispose(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end g.
assetManager:removeRes("common/baoxiangTX_A_1")g.assetManager:removeRes("common/zhounianqing_sanzaichunqiuTX")g.assetManager:
removeRes("common/zhounianqingTX_anniu")super.dispose(a)end function _updateView(a)local dbObj=g.mainData.activityCakeData:getDb()a._db=dbObj and dbObj:
getRowById(1)if not a._db then return end local b=g.mainData.activityCakeData:getWeightSelf()local c=g.mainData.activityCakeData:getWeightWorld()a.
_labelWeightSelf:setText(b)a._labelWeightWorld:setText(c)local d=a._db.number for e,f in ipairs(d)do a._buttonCake[e]:
setVisible(b>=f)a._buttonCake[e]:setTouchEnabled(false)a._imageCake[e]:setVisible(b<f)a._panelCake[e]:setVisible(b>=f and not
g.mainData.activityCakeData:isRewardedSelfById(e))a._availableCake[e]:setVisible(b>=f and not g.mainData.activityCakeData:
isRewardedSelfById(e))a._availableCake[e]:setTouchEnabled(false)if(d[e-1]or 0)<=b and b<d[e]then a._Image_weight_label[e]:
setVisible(true)else a._Image_weight_label[e]:setVisible(false)end a._labelWeight[e]:setText(f..lang("translate_2253"))if a.
_availableCake[e]:isVisible()then a._Image_weight_label[e]:setVisible(false)end end local h=a._db.weight_number local i=g.
mainData.activityCakeData:getRewardedWorldLevel()for j,k in ipairs(h)do local l=k/1000 if l>=1 then a["_Label_box"..j]:
setText(l.."kg")else a["_Label_box"..j]:setText(k.."g")end if c>=k then a["_button_box"..j.."_0"]:setVisible(false)a[
"_button_box"..j]:setVisible(true)local m=g.mainData.activityCakeData:checkRewardIsGetById(j)a._effectTable[j]:setVisible(not
m)a["_button_box"..j]:setBright(not m)a["_button_box"..j]:setTouchEnabled(not m)else a["_button_box"..j]:setVisible(false)a[
"_button_box"..j.."_0"]:setVisible(true)end end local n=h[#h]local o=c/n*100 if o>100 then o=100 end a._progressBar:
setPercent(o)end end)_R("game/modules/activityCake/ActivityCakeProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",
951)function ctor(a)super.ctor(a)a:regNote()end function essentialData(a)return{g.mainData.activityCakeData}end _B(_M,
"_moduleRequestMethodName",282)function parseData(a,b)g.mainData.activityCakeData:parseData(b)end function regNote(a)g.
network:regPushCallback(g.netConst.SC_ACTIVITY_CAKE_ONWEIGHT,function(a)g.mainData.activityCakeData:setWeightWorld(a[1
])sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CAKE,isShow=true,isAct=true}
)end)regNotification(g.noteConst.BAG_DATA_CHANGE,a.checkRedPoint,a)a:checkRedPoint()end function checkRedPoint(a)local b=g.
mainData.activityCakeData:getCreamTid()local c=g.mainData.bagData:getNumByTempId(b)>0 sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CAKE,isShow=c,isAct=true})end function getRewardSelf(a,b,c)
g.network:sendMsg(g.netConst.CS_ACTIVITY_CAKE_GETREWARD,function(a)g.mainData.activityCakeData:addRewardedSelf(b)g.
rewardManager:addRewardsByFixTb(a,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a)g.mainData.
activityCakeData:refreshRed()if c then c()end end,{b,0},true)end function getRewardWorld(a,b,c)g.network:sendMsg(g.netConst.
CS_ACTIVITY_CAKE_GETREWARD,function(a)g.mainData.activityCakeData:addRewardedWorldLevel()table.insert(g.mainData.
activityCakeData.va_world,b)g.rewardManager:addRewardsByFixTb(a,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,a)g.mainData.activityCakeData:refreshRed()if c then c()end end,{b,1},true)end function addCream(a,b,c)g
.network:sendMsg(g.netConst.CS_ACTIVITY_CAKE_ADDCREAM,function(a)g.mainData.activityCakeData:addWeightSelf(b)g.mainData.
activityCakeData:setWeightWorld(a.weight)g.rewardManager:addRewardsByFixTb(a.reward,false)g.moduleManager.open(g.
panelNameConst.gainItemListInfoPanel,a.reward)g.mainData.activityCakeData:refreshRed()if c then c()end end,{b},true)end
function buyCream(a,b,c)g.network:sendMsg(g.netConst.CS_ACTIVITY_CAKE_BUYCREAM,function(a)if c then c()end end,{b},true)end
end)_R("game/modules/activityCake/ActivityCakeRewardPreviewCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActivityCakeRewardPreviewItem=_RM"activityCake.ActivityCakeRewardPreviewItem"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"ctor",1015)function initLayout(a)a._panel=g.baseJsonUI:new("UI_activity_cake_cell")a:
addChild(a._panel)a._label=a._panel:getUIByName("Label_rank")a._listView=a._panel:getUIByName("ListView_rewards")a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,100,0,1,100,0)a._listViewAdapter:
regCellCreater(a._cellCreater,a)end function _cellCreater(a)local b=a._listViewAdapter:getCellByCellTypeFromPool(
"ActivityCakeRewardPreviewItem")if b~=nil then return b end b=ActivityCakeRewardPreviewItem:new()b:setCellType(
"ActivityCakeRewardPreviewItem")return b end function setData(a,b)a._label:setText(b.name)a._listViewAdapter:resetData(b.
items)end end)_R("game/modules/activityCake/ActivityCakeRewardPreviewItem",function(...)module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a:setSize(CCSize(100,100))end _B(_M,"setData",2792)function createIcon(a,b)if a._icon then a.
_icon:removeFromParentAndCleanup(true)a._icon=nil end a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,
true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a._icon:setPosition(ccp(a._icon:getPositionX()+5,a._icon:getPositionY()+2))a:
addChild(a._icon)end end)_R("game/modules/activityCake/ActivityCakeRewardPreviewPanel",function(...)module(...,_SU"BasePanel"
,_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityCakeRewardPreviewCell=_RM
"activityCake.ActivityCakeRewardPreviewCell"function ctor(a,b)super.ctor(a,b)if not g.mainData.activityCakeData:getDb()then a:abortCtor()return end a:initLayout()a:setOutSideClose(true)end
function getName(a)return g.panelNameConst.activityCakeRewardPreviewPanel end function initLayout(a)a._panel=g.baseJsonUI:
new("UI_activity_cake_reward")a:addWidget(a._panel)a._listView=a._panel:getUIByName("ListView_reward")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,168,0,1,755,0)a._listViewAdapter:regCellCreater(a.
_cellCreater,a)a:_initData()end function _cellCreater(a)local b=a._listViewAdapter:getCellByCellTypeFromPool(
"ActivityCakeRewardPreviewCell")if b~=nil then return b end b=ActivityCakeRewardPreviewCell:new()b:setCellType(
"ActivityCakeRewardPreviewCell")return b end function _initData(a)local b=g.mainData.activityCakeData:getDb():getRowById(1)
local c={}c[1]={name=lang("translate_2247"),items=b.reward1}c[2]={name=lang("translate_2248"),items=b.reward2}c[3]={name=
lang("translate_2249"),items=b.reward3}for d=1,g.mainData.activityCakeData.WORLD_TIER do c[d+3]={name=string.format(lang(
"translate_2250"),b.weight_number[d]>=1000 and tostring(b.weight_number[d]/1000)..lang("translate_2251")or b.weight_number[d]
),items=b["weight_reward"..d]}end a._listViewAdapter:resetData(c)end end)_R(
"game/modules/activityCake/ActivityCakeWoldRewardPanel",function(...)module(...,_SM"actNewYear.ActNewYearRewardPanel",_PS)
CakeProxy=_RM"activityCake.ActivityCakeProxy"function ctor(a,b,c)super.ctor(a,b,c)if a._closedDuringCtor or not a.panel then return end a._proxy=CakeProxy:ins()a:resetlayout()end
function resetlayout(a)a.Label_tips1=a.panel:getUIByName("Label_tips1")a.Label_tips2=a.panel:getUIByName("Label_tips2")a.
Label_reward_title=a.panel:getUIByName("Label_reward_title")a.Label_tips1:setText(lang("translate_2255"))a.Label_tips2:
setText(lang("translate_2256"))a.Label_reward_title:setText(lang("ui_9"))a.Label_score:setText("1000")local b=a.Label_score:
getSize().width if a.score>=1000 then a.Label_score:setText(a.score/1000)a.Label_tips2:setText(lang("translate_2257"))else a.
Label_score:setText(a.score)end local c=a.Label_score:getContentSize().width local d=b<c and(c-b)/2 or 0 print("width",c,b,d)
local e=a.Label_tips1:getPositionX()a.Label_tips1:setPositionX(e+30-d)local f=a.Label_score:getPositionX()a.Label_score:
setPositionX(f+39)local g=a.Label_tips2:getPositionX()a.Label_tips2:setPositionX(g+47+d)end function setBtnState(a)a._db=a.
_db or g.mainData.activityCakeData:getDb():getRowById(1)local b=g.mainData.activityCakeData:getWeightWorld()print(a.id,a._db.
weight_number[a.id],b,"=====ActivityCakeWoldRewardPanel==========")if a._db.weight_number[a.id]>b then a.Button_gain:
setTouchEnabled(false)g.util:shader(a.Button_gain,1)else a.Button_gain:setTouchEnabled(true)g.util:shader(a.Button_gain,0)end
end function _getReward(a)if a.reward and g.util:checkBagsFullByRewards(a.reward)then return end if a.cbFun then a.cbFun()end
a:close()end function getName(a,b,...)return g.panelNameConst.activityCakeWoldRewardPanel end end)

_R("game/modules/activityCake/ActivityCakeWoldRewardNewPanel",function(...)
module( ... , seeall("ui.BasePanel") , package.seeall)
CakeProxy = require("game.modules.activityCake.ActivityCakeProxy")
ListViewWithBaseCellAdapter = require("ui.ListViewWithBaseCellAdapter")
ActivityCakeRewardPreviewItem = require("game.modules.activityCake.ActivityCakeRewardPreviewItem")
function ctor(self,options, data)
super.ctor(self,options, data) if type(data)~="table"or type(data["info"])~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end
self.type = data["type"]
self.info = data["info"]
self.id = data["info"]["id"]
self.score = data["info"]["score"]
self.reward = data["info"]["reward"]
self.cbFun = data["cb"]
self._proxy = CakeProxy:ins()
self:_initlayout()
self:_initList()
self:setOutSideClose(true)
end
function _initlayout( self )
self.panel = g.baseJsonUI:new("UI_activity_cake_weight_reward")
self:addWidget(self.panel)
self.ListView_list = self.panel:getUIByName("ListView_show")
self._lable_score = self.panel:getUIByName("Label_score")
self._button_gain = self.panel:getUIByName("Button_gain")
self.panel:addEvent(self:_createEventTab())
self.panel:addTouchBeginSoundMap(self:_creatEventSoundTb())
self._lable_score:setText(self.score)
end
function _initList(self)
self._listViewAdapter = ListViewWithBaseCellAdapter:new()
self._listViewAdapter:regUI(self.ListView_list, ActivityCakeRewardPreviewItem, 100, 5, 1, 100, 0)
self._listViewAdapter:resetData(self.reward)
self.listX = self.ListView_list:getPositionX()
self:setListViewPos(self.reward)
end
function setListViewPos(self,data)
if #data < 6 then
self.ListView_list:setPositionX(self.listX + (self.ListView_list:getSize().width - 100 * #data - 5*(#data-1))/2 )
self.panel:getUIByName("ListView_show"):setTouchEnabled(false)
else
self.ListView_list:setPositionX(self.listX)
self.panel:getUIByName("ListView_show"):setTouchEnabled(true)
end
end
function _creatEventSoundTb(self)
local tab = {}
tab["Button_gain"] = g.soundConst.SOUND_UI_NORMAL_CLICK
return tab
end
function _createEventTab(self)
local table = {}
table["Button_gain"] = function () self:_getAward() end
return table
end
function _getAward( self )
if self.reward and g.util:checkBagsFullByRewards(self.reward) then
return
end
if self.cbFun then self.cbFun() end
self:close()
end
function getName(self)
return g.panelNameConst.activityCakeWoldRewardNewPanel
end
function dispose(self)
super.dispose(self)
end
end)
_R("game/modules/activityCake/BatchBuyAndUsePanel",function(...)
module(... , seeall("ui.BasePanel") , package.seeall)
ListViewWithBaseCellAdapter = require("ui.ListViewWithBaseCellAdapter")
ActivityCakeRewardPreviewCell = require("game.modules.activityCake.ActivityCakeRewardPreviewCell")
CakeProxy = require("game.modules.activityCake.ActivityCakeProxy")
function ctor(self,options,args)
	super.ctor(self,options)
if type(args)~="table"then self:abortCtor()return end
	self._proxy = CakeProxy:ins()
	self:_initData(args)
	self:initLayout()
	self:setOutSideClose(true)
end
function getName(self)
	return g.panelNameConst.batchBuyAndUsePanel
end
function initLayout(self)
	self._panel = g.baseJsonUI:new("UI_activity_cake_buy")
	self:addWidget(self._panel)
	self._labelTitle = self._panel:getUIByName("Label_title")
	self._labelName = self._panel:getUIByName("Label_name")
	self._labelOwnNum = self._panel:getUIByName("Label_ownNum")
	self._labelNum = self._panel:getUIByName("Label_num")
	self._labelCostNum = self._panel:getUIByName("Label_costNum")
	self._icon = self._panel:getUIByName("Image_icon")
	self._iconCream = self._panel:getUIByName("Image_cream")
	self._iconSmall = self._panel:getUIByName("Image_gold")
	self._tick = self._panel:getUIByName("Image_16")
	self._labelUse = self._panel:getUIByName("Label_todayNum")
	self._panel:addEvent(self:_createEventTab())
    self._panel:addTouchBeginSoundMap(self:_createTabSound())
    local ownNum = g.mainData.bagData:getNumByTempId(self._itemTid)
	self._labelOwnNum:setText(ownNum)
	self:_refreshView()
	if self._title then self._labelTitle:setText(self._title) end
	if self._name then self._labelTitle:setText(self._name) end
	if self._useText then self._labelUse:setText(self._useText) end
	self._iconSmall:loadTexture(g.priceIconFactory:getPriceIconPath(self._costType))
	local icon = g.priceIconFactory:createIconByTable({4,self._itemTid,1},g.priceTypeConst.TYPE_5,true)
    self._icon:addChild(icon)
    self._iconCream:setVisible(false)
end
function _refreshView(self)
	self._labelNum:setText(self._num)
	self._totalCost = self._num*self._price
	self._labelCostNum:setText(self._totalCost)
	local isEnough = g.spendManager:checkIsEnoughByInfo(self._costType,self._totalCost,false)
	if isEnough then
		self._labelCostNum:setColor(ccc3(255,255,255))
	else
		self._labelCostNum:setColor(ccc3(255,0,0))
	end
end
function _createEventTab(self)
	local tab ={}
	tab.Button_reduce10=function ()
		self._num = self._num - 10
		if self._num < 1 then
			self._num = 1
		end
		self:_refreshView()
	end
	tab.Button_reduce=function ()
		if self._num > 1 then
			self._num = self._num -1
		end
		self:_refreshView()
	end
	tab.Button_add=function ()
		if not self._maxNum or self._num < self._maxNum then
			self._num = self._num +1
		end
		self:_refreshView()
	end
	tab.Button_add10=function ()
		self._num = self._num +10
		if self._maxNum and self._num > self._maxNum then
			self._num = self._maxNum
		end
		if self._num < 1 then
			self._num =1
		end
		self:_refreshView()
	end
	tab.Image_bg_choose=function ()
		self._ticked = not self._ticked
		self._tick:setVisible(self._ticked)
	end
	tab.Button_confirm=function ()
		local isEnough = g.spendManager:checkIsEnoughByInfo(self._costType,self._totalCost,false)
		if isEnough then
			if type(self._cb)=="function" then
			  g.spendManager:spendByInfo(self._costType,self._totalCost)
				self._cb({num=self._num,flag=self._ticked})
			end
			self:close()
		else
			g.alertSuspend:showAlert(lang("translate_2254"))
		end
	end
	tab.Button_cancel=function ()
		self:close()
	end
	return tab
end
function _createTabSound(self)
	local tab ={}
	tab.Button_reduce10 = g.soundConst.SOUND_UI_NORMAL_CLICK
	tab.Button_reduce = g.soundConst.SOUND_UI_NORMAL_CLICK
	tab.Button_add = g.soundConst.SOUND_UI_NORMAL_CLICK
	tab.Button_add10 = g.soundConst.SOUND_UI_NORMAL_CLICK
	tab.Image_bg_choose = g.soundConst.SOUND_UI_NORMAL_CLICK
	tab.Button_confirm = g.soundConst.SOUND_UI_NORMAL_CLICK
	tab.Button_cancel = g.soundConst.SOUND_UI_NORMAL_CLICK
	return tab
end
function dispose(self)
	super.dispose(self)
end
function _initData(self,args)
	self._num = 1
	self._ticked = true
	self._costType = args.costType or g.priceTypeConst.GOLD
	self._price = args.price or 0
	self._title = args.title
	self._name = args.name
	self._itemTid = args.itemTid or g.mainData.activityCakeData:getCreamTid() or 14191
	self._maxNum = args.maxNum
	if self._maxNum and self._maxNum < 1 then
		self._maxNum = nil
	end
	self._useText = args.useText
	self._cb = args.callback
end
end)
