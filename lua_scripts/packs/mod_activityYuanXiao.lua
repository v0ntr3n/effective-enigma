local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/activityYuanXiao/ActivityYuanxiaoBuyMatCommonItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)a._itemContainer=Layout:create()a:addChild(a._itemContainer)end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a:_refreshLayout();
end
function _refreshLayout(a)
a._itemContainer:removeAllChildrenWithCleanup(true)
local b=g.priceIconFactory:createIconByTable(a._data,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._itemContainer:addChild(b)
end end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoBuyMatListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityYuanxiaoBuyMatCommonItem=_RM"activityYuanXiao.ActivityYuanxiaoBuyMatCommonItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityYuanxiaoProxy=_RM"activityYuanXiao.ActivityYuanxiaoProxy"
function ctor(a)
super.ctor(a)
a._proxy=ActivityYuanxiaoProxy:ins()
a:_initLayout()
g.mainData.actYuanxiaoData:bindSetter("rechargeStatus",a._rechargeChange,a)
end
function _rechargeChange(a)if not a._data then return end a:_refreshLayout()end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_yuanxiao_buyItem")
a:addChild(a._layout)
a._layout:addEvent(a:_createEventTab())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_12"),ActivityYuanxiaoBuyMatCommonItem,100,10)
a._goldLbl=a._layout:getUIByName("Label_money")
a._lessNumLbl=a._layout:getUIByName("Label_times")
a._getRewardBtn=a._layout:getUIByName("Button_receive")
a._rechargeBtn=a._layout:getUIByName("Button_charge")
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=g.databaseManager.activityYuanxiaoReader:getRechargeConfigById(b)
a._listViewAdapter:resetData(a._data.rewards)
a:_refreshLayout();
end
function clearData(a)super.clearData(a)a._data=nil end
function _refreshLayout(a)
local b=a._data.gold
a._goldLbl:setText(b)
local c=a._data.exchangeLimit
local d=g.mainData.actYuanxiaoData:getReceiveNumByRechargeGold(b)
local e=math.max(c-d,0)
a._lessNumLbl:setText(string.format(lang("shen_137"),e,c))
local f=g.mainData.actYuanxiaoData:getLessReceiveRechargeNumByGold(b)
f=math.min(e,f)
if f<=0 then
a._getRewardBtn:setVisible(false)
a._rechargeBtn:setVisible(true)
a._rechargeBtn:setTouchEnabled(e>0)
if e>0 then
g.util:shader(a._rechargeBtn,0)
a._rechargeBtn:setTouchEnabled(true)
else
g.util:shader(a._rechargeBtn,1)
a._rechargeBtn:setTouchEnabled(false)
end
else
a._getRewardBtn:setVisible(true)
a._rechargeBtn:setVisible(false)
end
end
function _createEventTab(a)
local b={}
b["Button_receive"]=function()a:_getReward()end
b["Button_charge"]=function()a:_rechargeHandler()end
return b
end
function _createTabSound(a)
local b={}
b["Button_receive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_charge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"_rechargeHandler",1189)
function _getReward(a)a._proxy:receiveRechargeReward(a._data,a._refreshLayout,a)end
function dispose(a)
g.mainData.actYuanxiaoData:unbindSetter("rechargeStatus",a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoBuyMatPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityYuanxiaoBuyMatListItem=_RM"activityYuanXiao.ActivityYuanxiaoBuyMatListItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b)
super.ctor(a)
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_yuanxiao_buy")
a:addWidget(a._panel)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._panel:getUIByName("ListView_item"),ActivityYuanxiaoBuyMatListItem,160,5)
a._listViewAdapter:resetData(g.databaseManager.activityYuanxiaoReader:getAllRechargeIds())
end
function getName(a)return g.panelNameConst.activityYuanxiaoBuyMatPanel end
_B(_M,"dispose",2941) end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoHistoryListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)a._layout=Layout:create()a:addChild(a._layout)end
function setData(a,b,c)super.setData(a,b,c)a:_createHistory(b,c)end
function _createHistory(a,b,c)
a._layout:removeAllChildrenWithCleanup(true)
local d=22
local e=b.quality
local f=b.uname
local h=string.format("<tp=1,c=%s,fs=%d,>%s@|",a:getColorByQuality(e),d,f)
local i=""
local j=g.priceTypeConst.ITEM
local k=nil
local l=""
for m,n in ipairs(b.va_source)do
k=n[1]
f=g.priceIconFactory:getPriceNameByTypeAndID(j,k)
i=string.format("%s%s%sx%d",i,l,f,n[2])
l=", "
end
k=b.reward
e=g.priceIconFactory:getPriceQualityByTypeAndID(j,k)
f=g.priceIconFactory:getPriceNameByTypeAndID(j,k)
local o=string.format("<tp=1,c=%s,fs=%d,>%s@|",a:getColorByQuality(e),24,f)
local p=string.format("%d.%s%s%s%s%sx%d",c,h,lang('shen_138'),i,lang("shen_139"),o,b.num)
local q,r=g.richTextUtil:hypertextToTable(p)
local s={["fontSize"]=d,["color"]=ccc3(0xcb,0xcc,0xa5)}
a._label=g.richTextUtil:createRichTextFromTable(q,CCSize(816,45),s)
a._label:setAnchorPoint(CCPoint(0,0))
a._label:setPosition(ccp(0,2))
a._layout:addChild(a._label)
end
function getColorByQuality(a,b)
if b then return g.qualityColourConst.getColorStrByQid(b)end
return"cbcca5";
end end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_yuanxiao_cell")
a:addChild(a._layout)
a._nameLbl=a._layout:getUIByName("Label_name1")
a._mainItemImg=a._layout:getUIByName("Image_yuebing")
a._mainItemBg=a._layout:getUIByName("Panel_yueBingBg")
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._mainItemImg:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
a._mainItemBg:setScale(1.1)
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif c==TOUCH_EVENT_ENDED then
a._mainItemBg:setScale(1)
g.moduleManager.open(g.panelNameConst.activityYuanxiaoMakePanel,{data=a._data})
elseif c==TOUCH_EVENT_CANCELED then
a._mainItemBg:setScale(1)
end
end)
end
function _createEvents(a)
local b={}
b["Button_press1"]=function()g.moduleManager.open(g.panelNameConst.activityYuanxiaoMakePanel,{data=a._data})end
return b
end
function _createTabSound(a)
local b={}
b["Button_press1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b;
end
function setData(a,b,c)
super.setData(a,b,c)
a._id=b
a._data=g.databaseManager.activityYuanxiaoReader:getYuanxiaoConfigById(a._id)
a:_refreshLayout()
a._mainItemImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"icon/public_icon_shengdanshu"..c))
end
function _refreshLayout(a)
a._nameLbl:setText(a._data.name);
a._nameLbl:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))
end end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoMakeCommonItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a:_initLayout()
regNotification(g.noteConst.BAG_DATA_CHANGE,a._numChange,a)
end
function _initLayout(a)
a._itemContainer=Layout:create()
a._itemContainer:setPosition(ccp(10,48))
a:addChild(a._itemContainer)
a._numLbl=Label:create()
a._numLbl:setFontSize(20)
a:addChild(a._numLbl)
a._numLbl:setPosition(ccp(50,12))
a._nameLbl=Label:create()
a._nameLbl:setFontSize(20)
a:addChild(a._nameLbl)
a._nameLbl:setPosition(ccp(50,32))
end
function setData(a,b,c)
super.setData(a,b,c)
a._id=b[1];
a._num=b[2];
a:_refreshLayout();
end
function _refreshLayout(a)
a._itemContainer:removeAllChildrenWithCleanup(true)
local b=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,a._id,a._num},g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._itemContainer:addChild(b)
local c=g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,a._id)
a._nameLbl:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c)))
a._nameLbl:setText(g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,a._id))
a:_numChange()
end
function clearData(a)a._id=nil super.clearData(a)end
function _numChange(a)
if not a._id then return end
local b=g.mainData.bagData:getNumByTempId(a._id)
a._numLbl:setText(string.format("(%d/%d)",b,a._num))
local c=nil
if b>=a._num then
c=ccc3(0,0xff,0)
else
c=ccc3(0xff,0,0)
end
a._numLbl:setColor(c)
end
_B(_M,"dispose",1746) end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoMakeItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityYuanxiaoProxy=_RM"activityYuanXiao.ActivityYuanxiaoProxy"
ActivityYuanxiaoMakeCommonItem=_RM"activityYuanXiao.ActivityYuanxiaoMakeCommonItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a._proxy=ActivityYuanxiaoProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_yuanxiao_makeItem")
a:addChild(a._layout)
a._itemContainer=a._layout:getUIByName("Panel_item")
a._nameLbl=a._layout:getUIByName("Label_name")
a._numLbl=a._layout:getUIByName("Label_times")
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_12"),ActivityYuanxiaoMakeCommonItem,100)
end
function _createTabSound(a)
local b={}
b["Button_make"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b;
end
function _refreshNumLbl(a)
local b=g.databaseManager.activityYuanxiaoReader:getYuanxiaoMakeLimit(a._id)
if b==0 then
a._numLbl:setText("")
else
local c=a._proxy:getLessMakeNumByTid(a._id)
a._numLbl:setText(string.format(lang("shen_140"),c,b))
local d=a._layout:getUIByName("Button_make")
if c<=0 then
g.util:shader(d,1)
d:setTouchEnabled(false)
else
g.util:shader(d,0)
d:setTouchEnabled(true)
end
end
end
function _createEvents(a)
local b={}
b["Button_make"]=function()a:_makeHandler()end
return b
end
function _makeHandler(a)
local b=a._proxy:getLessMakeNumByTid(a._id)
local c=0
while(true)do
if c>=b then
break
else
local d=a._proxy:getMakeYuanxiaoSpendItems(a._id,c+1)
if not g.spendManager:checkItemIsEnoughByFixTb(d,c==0)then break end
c=c+1
end
end
if c==0 then
return
end
c=math.min(c,b)
c=math.min(c,50)
local e=function(b)
a._proxy:makeYuanxiao(a._id,b.num,function()a:_refreshNumLbl()end)
end
g.moduleManager.open(g.panelNameConst.batchBuyPanel2,{id=a._id,rewardData={g.priceTypeConst.ITEM,a._id,1},
tips=string.format(lang("shen_141"),c),maxNum=c,sureCb=e,title=lang("shen_142")
})
end
function setData(a,b,c)
super.setData(a,b,c)
a._id=b;
a:_refreshLayout();
end
function _refreshLayout(a)
a._itemContainer:removeAllChildrenWithCleanup(true)
local b=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,a._id,0},g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._itemContainer:addChild(b)
local c=g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,a._id)
a._nameLbl:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c)))
a._nameLbl:setText(g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,a._id))
a:_refreshNumLbl()
local d=a._proxy:getMakeYuanxiaoSpendItems(a._id)
a._listViewAdapter:resetData(d)
end
_B(_M,"dipose",2941) end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoMakePanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityYuanxiaoMakeItem=_RM"activityYuanXiao.ActivityYuanxiaoMakeItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityYuanxiaoProxy=_RM"activityYuanXiao.ActivityYuanxiaoProxy"
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ActivityYuanxiaoProxy:ins()
a._data=c.data
a._proxy:setMakeType(a._data.id)
a:_initLayout()
a:_refreshLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_yuanxiao_makeBg")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_item"),ActivityYuanxiaoMakeItem,160,5)
a._titleLbl=a._layout:getUIByName("Label_title")
a._titleLbl:setText(lang("translate_504"))
end
function _refreshLayout(a)a._listViewAdapter:resetData(a._data.itemIds)end
_B(_M,"_createEvents",533)
function _makeHandler(a)a._proxy:makeYuanxiao()end
function getName(a)return g.panelNameConst.activityYuanxiaoMakePanel end
function clear(a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.clear(a)
end end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoMsgProxy",function(...) module(...,seeall("lib.Class"),_PS)
ActivityYuanxiaoProxy=_RM"activityYuanXiao.ActivityYuanxiaoProxy"
function checkGetMsg(a,b,c)
if a._isGot then
a:doCallBack(b,c)
return
end
a._isGot=true
g.network:sendMsg(g.netConst.CS_YUANXIAO_GETMSG,function(d)
a._msg={}
if d then
local e=d
table.sort(e,function(a,b)return(a.make_time<b.make_time)end)
local f=0
for h,i in ipairs(e)do
f=f+1
a._msg[f]=a:_dealMsg(i,f)
end
end
a:doCallBack(b,c)
local function j(b)
local c=#a._msg
for d,e in ipairs({b})do
c=c+1
local f=a:_dealMsg(b,c)
a._msg[c]=f
if a._changeCb then
a._changeCb(f)
end
end
end
g.network:regPushCallback(g.netConst.SC_YUANXIAO_RECEIVE_MSG,j)
end)
end
function getMsg(a)return a._msg end
function _dealMsg(a,b,c)
local d={
index=c,
uname=b.uname,
quality=b.quality,
va_source=ActivityYuanxiaoProxy:ins():getMakeYuanxiaoSpendItems(b.reward,b.num),
reward=b.reward,
num=b.num or 1
}
return d
end
function regChangeMsgCb(a,b)a._changeCb=b end
_B(_M,"doCallBack",1266)
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoPanel",function(...) module(...,_SU"BasePanel",_PS)
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ActivityYuanxiaoScoreUI=_RM"activityYuanXiao.ActivityYuanxiaoScoreUI"
ActivityYuanxiaoListItem=_RM"activityYuanXiao.ActivityYuanxiaoListItem"
ActivityYuanxiaoHistoryListItem=_RM"activityYuanXiao.ActivityYuanxiaoHistoryListItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityYuanxiaoProxy=_RM"activityYuanXiao.ActivityYuanxiaoProxy"
ActivityYuanxiaoMsgProxy=_RM"activityYuanXiao.ActivityYuanxiaoMsgProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ACT_YUANXIAO=1
ACT_SHENGDAN=2
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ActivityYuanxiaoProxy:ins()
a._msgProxy=ActivityYuanxiaoMsgProxy:ins()
a.config=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_YUANXIAO):getRowById(1)
a:loadRes()
a:_initLayout()
a:_refreshLayout()
a:_initRedPoint()
a:_redPointChange()
a._msgProxy:checkGetMsg(a._initMsg,a)
g.mainData.actYuanxiaoData:bindSetter("rechargeRedPoint",a._redPointChange,a)
end
function loadRes(a)
if a.config.actType==ACT_YUANXIAO then
g.assetManager:loadRes("common/zhongqiuTX_cj")
g.assetManager:loadRes("common/zhongqiuTX_hhyy")
elseif a.config.actType==ACT_SHENGDAN then
g.assetManager:loadRes("common/effect_sence_zhucheng_shengdan_1")
g.assetManager:loadRes("common/effect_sence_zhucheng_shengdan_2")
g.assetManager:loadRes("common/effect_sence_binfenkuaile_1")
g.assetManager:loadRes("common/effect_sence_binfenkuaile_ui")
g.assetManager:loadRes("common/binfenkuaileTX_shengdanshu")
end
end
function removeRes(a)
if a.config.actType==ACT_YUANXIAO then
g.assetManager:removeRes("common/zhongqiuTX_cj")
g.assetManager:removeRes("common/zhongqiuTX_hhyy")
elseif a.config.actType==ACT_SHENGDAN then
g.assetManager:removeRes("common/effect_sence_zhucheng_shengdan_1")
g.assetManager:removeRes("common/effect_sence_zhucheng_shengdan_2")
g.assetManager:removeRes("common/effect_sence_binfenkuaile_1")
g.assetManager:removeRes("common/effect_sence_binfenkuaile_ui")
g.assetManager:removeRes("common/binfenkuaileTX_shengdanshu")
end
end
function _initRedPoint(a)
a._redPoint=a:_creatRedPoint(a._layout:getUIByName("Button_goumaicailiao"))
end
_B(_M,"_creatRedPoint",5973)
function _redPointChange(a)
a._redPoint:setVisible(g.mainData.actYuanxiaoData.rechargeRedPoint)
end
function _initMsg(a)
if not a._listViewAdapter_history then return end
local b={}
b=a._msgProxy:getMsg()
a._listViewAdapter_history:setDataAndJumpToPercent(b,100)
a._msgProxy:regChangeMsgCb(function(b)
a._listViewAdapter_history:addData(b)
a._listViewAdapter_history:scrollToPercent(100)
end)
end
_B(_M,"_initResources",2898)
function _createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_box1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_box3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goumaicailiao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_activity_yuanxiao")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._bgPnl=a._layout:getUIByName("Panel_bg")
a._scoreUI=ActivityYuanxiaoScoreUI:new()
a._scoreUI:regUI(a._layout)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_yuanxiao"),ActivityYuanxiaoListItem,320)
a._listViewAdapter_history=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_history:regUI(a._layout:getUIByName("ListView_message"),ActivityYuanxiaoHistoryListItem,50)
local b=a._layout:getUIByName("Label_time")
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(b,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getLessTime())
a:_initEffect()
end
function _initEffect(a)
a._effectContainer=a._layout:getUIByName("Panel_effect")
if a.config.actType==ACT_YUANXIAO then
a._spine1=g.spineSpriteManager:getEffectSprite("denglong","denglong")
a._effectContainer:addChild(a._spine1)
a._spine1:playAnimation("deng",true)
a._spine1:setPosition(ccp(774,360))
a._spine2=g.spineSpriteManager:getEffectSprite("huazhi1","huazhi1")
a._effectContainer:addChild(a._spine2)
a._spine2:playAnimation("animation",true)
a._spine2:setPosition(ccp(72,450))
a._spine3=g.spineSpriteManager:getEffectSprite("huazhi2","huazhi2")
a._effectContainer:addChild(a._spine3)
a._spine3:playAnimation("animation",true)
a._spine3:setPosition(ccp(939,450))
g.uiEffectUtil:playArmature("zhongqiuTX_hhyy","zhongqiuTX_hhyy",ccp(0,0),0,a._layout:getUIByName("Panel_title"))
g.uiEffectUtil:playArmature("zhongqiuTX_cj","zhongqiuTX_cj",ccp(0,0),5,a._layout:getUIByName("Panel_piaohua"))
elseif a.config.actType==ACT_SHENGDAN then
g.uiEffectUtil:playArmature("effect_sence_zhucheng_shengdan_1","effect_sence_zhucheng_shengdan_1",ccp(568,640),0,a._layout)
g.uiEffectUtil:playArmature("effect_sence_zhucheng_shengdan_2","effect_sence_zhucheng_shengdan_2",ccp(0,0),0,a._bgPnl)
g.uiEffectUtil:playArmature("effect_sence_binfenkuaile_1","effect_sence_binfenkuaile_1",ccp(0,0),0,a._bgPnl)
g.uiEffectUtil:playArmature("effect_sence_binfenkuaile_ui","effect_sence_binfenkuaile_ui",ccp(0,0),0,a._layout:getUIByName("Panel_title"))
end
end
function getLessTime(a)
return g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_YUANXIAO).endTime-g.timeManager:getServerTime()
end
_B(_M,"_lessTimerChangeFunc",2690,"_lessTimerComplete",2120)
function _refreshLayout(a)
a._scoreUI:refreshLayout()
a._listViewAdapter:resetData(g.databaseManager.activityYuanxiaoReader:getYuanxiaoTypeArr())
end
function _createEvents(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_box1"]=function()a:_boxHandler(1)end
b["Button_box2"]=function()a:_boxHandler(2)end
b["Button_box3"]=function()a:_boxHandler(3)end
b["Button_goumaicailiao"]=function()g.moduleManager.open(g.panelNameConst.activityYuanxiaoBuyMatPanel)end
return b
end
function _boxHandler(a,b)
local c=a._proxy:getBoxState(b)
local d=g.databaseManager.activityYuanxiaoReader:getBoxRewardByIndex(b)
local e=g.databaseManager.activityYuanxiaoReader:getBoxPoints()[b]
local f=function()
a._proxy:receiveBox(b,function()
g.moduleManager.close(g.panelNameConst.activityYuanxiaoRewardPanel)
if a._scoreUI then a._scoreUI:refreshLayout()end
end)
end;
g.moduleManager.open(g.panelNameConst.activityYuanxiaoRewardPanel,{score=e,reward=d,state=c,getRewardBtnHandler=f})
end
_B(_M,"addNoter",2,"removeNoter",2)
function clear(a)
a:removeRes()
if a._spine then
a._spine:dispose()
a._spine=nil
end
g.mainData.actYuanxiaoData:unbindSetter("rechargeRedPoint",a)
a._msgProxy:regChangeMsgCb(nil)
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._listViewAdapter_history then
a._listViewAdapter_history:dispose()
a._listViewAdapter_history=nil
end
if a._scoreUI then
a._scoreUI:dispose()
a._scoreUI=nil
end
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
super.clear(a)
end
function getName(a)return g.panelNameConst.activityYuanxiaoPanel end end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoProxy",function(...) module(...,seeall("lib.Class"),_PS)
function checkIsOpenActivity(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_YUANXIAO)then
g.alertSuspend:showAlert(lang("ativity_2"))
return false
end
return true
end
function receiveRechargeReward(a,b,c,d)
if not a:checkIsOpenActivity()then return end
local e=b.rewards
if g.util:checkBagsFullByRewards(e)then return end
local f=b.gold
if g.mainData.actYuanxiaoData:getLessReceiveRechargeNumByGold(f)>0 then
g.network:sendMsg(g.netConst.CS_YUANXIAO_RECEIVE_RECHARGE,function(b)
if b~='ok'then return end
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
g.mainData.actYuanxiaoData:receiveRechargeReward(f)
a:doCallBack(c,d)
end,{f})
end
end
function receiveBox(a,b,c,d)
if not a:checkIsOpenActivity()then return end
local e=a:getBoxState(b)
local f=g.databaseManager.activityYuanxiaoReader:getBoxRewardByIndex(b)
if g.util:checkBagsFullByRewards(f)then return end
if e==1 then
g.network:sendMsg(g.netConst.CS_YUANXIAO_RECEIVE_BOX,function(e)
if e~='ok'then return end
g.rewardManager:addRewardsByFixTb(f,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)
g.mainData.actYuanxiaoData:receiveBox(b)
a:doCallBack(c,d)
end,{b-1})
end
end
function getBoxState(a,b)return g.mainData.actYuanxiaoData:getBoxState(b)end
function makeYuanxiao(a,b,c,d,e)
c=c or 1
if not a:checkIsOpenActivity()then return end
local f=a:getMakeYuanxiaoSpendItems(b,c)
if not g.spendManager:checkItemIsEnoughByFixTb(f,true)then return end
if a:getLessMakeNumByTid(b)<=0 then
g.alertSuspend:showAlert(lang("shen_69"))
return
end
local h={{g.priceTypeConst.ITEM,b,c}}
if g.util:checkBagsFullByRewards(h)then return end
g.network:sendMsg(g.netConst.CS_YUANXIAO_MAKE,function(f)
if f~='ok'then return end
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
g.mainData.actYuanxiaoData:makeYuanxiao(b,c)
a:doCallBack(d,e)
end,{a._yuanxiaoType,b,c})
end
function getMakeYuanxiaoSpendItems(a,b,c)
c=c or 1
local d=g.databaseManager.directInfoReader:getRowById(b)
d=d.compose_ids
local e={}
for f,h in ipairs(d)do
e[f]={h[1],h[2]*c}
end
return e
end
function setMakeType(a,b)a._yuanxiaoType=b end
function getLessMakeNumByTid(a,b)
local c=g.databaseManager.activityYuanxiaoReader:getYuanxiaoMakeLimit(b)
if c==0 then return 99999999 end
return c-g.mainData.actYuanxiaoData:getMakeNumByTid(b)
end
_B(_M,"doCallBack",1266)
function getCurrentScore(a)return g.mainData.actYuanxiaoData:getScore()end
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
function ctor(a,b,c)
super.ctor(a)
a._title=c.title or lang("translate_2083")
a._tips1=c.tips1 or lang("translate_2084")
a._data=c
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100,27)
local b=a._data.reward
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
local c=a._data.score
a._numLbl=a._panel:getUIByName("Label_choujiangNum")
a._numLbl:setText(c)
local d=a._panel:getUIByName("Label_title")
d:setText(a._title)
g.util.addLabelStroke(d,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Panel_strongh2"):setVisible(false)
a._panel:getUIByName("Panel_choujiang"):setVisible(true)
local e=a._panel:getUIByName("Button_confirm")
e:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if a._data.state==-1 then
local f=ImageView:create()
f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
f:setScale(0.75)
e:setVisible(false)
e:getParent():addChild(f)
f:setPosition(ccp(e:getPositionX(),e:getPositionY()))
a._numLbl:setColor(ccc3(0,255,0))
else
if a._data.state==1 then
e:setTouchEnabled(true)
a._numLbl:setColor(ccc3(0,255,0))
g.util:shader(e,0)
else
e:setTouchEnabled(false)
a._numLbl:setColor(ccc3(255,0,0))
g.util:shader(e,1)
end
end
local h=a._panel:getUIByName("Label_jfiendadao")
h:setText(a._tips1)
local i=a._numLbl
local j=a._panel:getUIByName("Label_kelingqu")
j:setText(lang("can_get_reward"))
local k=h:getSize().width
local l=i:getSize().width
local m=j:getSize().width
local n=k+l+m
local o=e:getPositionX()-n*0.5+k
h:setPositionX(o)
o=o+l*0.5
i:setPositionX(o)
o=o+l*0.5
j:setPositionX(o)
end
_B(_M,"_setItemContainerData",7517,"_initItemContainer",2289,"_createEventTab",2610,"_createTabSound",1933,"_getReward",1574)
function getName(a)return g.panelNameConst.activityYuanxiaoRewardPanel end
_B(_M,"dispose",2944) end)
_R("game/modules/activityYuanXiao/ActivityYuanxiaoScoreUI",function(...) module(...,seeall("lib.Class"),_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ActivityYuanxiaoProxy=_RM"activityYuanXiao.ActivityYuanxiaoProxy"
yuanxiaojieTX_baoxiang="common/yuanxiaojieTX_baoxiang_up"
yuanxiaojieTX_baoxiang_down="common/yuanxiaojieTX_baoxiang_down"
function ctor(a,b)
super.ctor(a,b)
g.assetManager:loadRes(yuanxiaojieTX_baoxiang)
g.assetManager:loadRes(yuanxiaojieTX_baoxiang_down)
a._proxy=ActivityYuanxiaoProxy:ins()
g.mainData.actYuanxiaoData:bindSetter("_score",a.refreshLayout,a)
end
function regUI(a,b)
a._layout=b
local c=g.databaseManager.activityYuanxiaoReader:getBoxPoints()
a:_updateBoxPos(c)
a._maxScore=c[#c]
a._scorePro=ProgressBarWithUI:new(a._layout:getUIByName("ProgressBar_1"))
local d=a._layout:getUIByName("Label_12_0")
g.util.addLabelStroke(d,ccc3(0x8a,0,0))
end
function _updateBoxPos(a,b)
local c=b[#b]
local d=a._layout:getUIByName("ProgressBar_1")
local e=d:getSize().width-50
local f=a._layout:getUIByName("Panel_bar"):getPositionX()+d:getPositionX()-e/2
for h,i in ipairs(b)do
d=a._layout:getUIByName("Button_box"..h)
d=a._layout:getUIByName("Label_box"..h)
d:setText(i)
g.util.addLabelStroke(d,ccc3(0x8a,0,0))
end
end
function refreshLayout(a)
local b=a._proxy:getCurrentScore()
local c=a._layout:getUIByName("Label_num")
c:setText(b)
a._scorePro:setPercent(b/a._maxScore*100)
a:_updateBoxStatus()
end
function _updateBoxStatus(a)
local b=g.databaseManager.activityYuanxiaoReader:getBoxPoints()
for c,d in ipairs(b)do
a:_resetStatusByIndex(c)
end
end
function _resetStatusByIndex(a,b)
local c=a._proxy:getBoxState(b)
local d=a._layout:getUIByName("Button_box"..b)
d:setBright(true)
if c==1 then
d:loadTextureNormal(string.format("%sicon/%s.png",g.resPathConst.PublicSource,"public_icon_box_open"))
local e=a[string.format("_armature%d",b)]
if not e then
a[string.format("_armature%d_down",b)]=g.uiEffectUtil:playArmature("yuanxiaojieTX_baoxiang_down",nil,ccp(0,0),1,d,-999)
a[string.format("_armature%d_down",b)]:setScale(10/9)
a[string.format("_armature%d",b)]=g.uiEffectUtil:playArmature("yuanxiaojieTX_baoxiang_up",nil,ccp(0,0),1,d,99)
a[string.format("_armature%d",b)]:setScale(10/9)
end
else
d:loadTextureNormal(string.format("%sicon/%s.png",g.resPathConst.PublicSource,"public_icon_box_close"))
a:_clearArmatureByIndex(b)
if c==-1 then
d:setBright(false)
end
end
end
_B(_M,"_clearArmatureByIndex",6547)
function dispose(a)
g.assetManager:removeRes(yuanxiaojieTX_baoxiang)
g.assetManager:removeRes(yuanxiaojieTX_baoxiang_down)
g.mainData.actYuanxiaoData:unbindSetter("_score",a)
super.dispose(a)
end end)
