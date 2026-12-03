local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/limitLvGift/LimitLvGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.items={}
a:initlayout()
end
_B(_M,"initlayout",2)
function setData(a,b,c)
super.setData(a,b,c)
a.reward=b
a:closeItems()
a.temp=g.priceIconFactory:createIconByTable(a.reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a.temp)
a.temp:setPosition(ccp(0,0))
end
function closeItems(a)
if a.temp then
a.temp:removeFromParentAndCleanup(true)
end
end
_B(_M,"dispose",978) end)
_R("game/modules/limitLvGift/LimitLvGiftFunOpenPanel",function(...) module(...,_SU"BasePanel",_PS)
copyProxy=_RM("copy.CopyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
xingongnengkaiqi_zi="common/xingongnengkaiqi_zi"
xingongnengkaiqi_guangzhuan="common/xingongnengkaiqi_guangzhuan"
xingongnengkaiqi_guangzhuan1="common/xingongnengkaiqi_guangzhuan1"
xingongnengkaiqi_baoguang="common/xingongnengkaiqi_baoguang"
xingongnengkaiqi_huxi="common/xingongnengkaiqi_huxi"
function ctor(a,b,c)
super.ctor(a,b)
local d=a:getListDataByLv(c.id)
a._id=d.id
a._icon=d.icon
a._linkId=d.link_target_id
a._linkData=d.link_target_data
a:loadRes()
a:_initLayout()
a:setBlackBg()
end
function getListDataByLv(a,b)
local c=g.databaseManager.activityLevelGiftReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.activityLevelGiftReader:getRowById(e)
if f["level"]==b then
return f
end
end
return nil
end
_B(_M,"loadRes",4603,"removeRes",4606)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_levelup_functionOpen")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a.Image_title=a._layout:getUIByName("Image_title")
a.Label_word=a._layout:getUIByName("Label_word")
a.Image_bg=a._layout:getUIByName("Image_bg")
a.Button_cancel=a._layout:getUIByName("Button_cancel")
a.Button_jump=a._layout:getUIByName("Button_jump")
a.panel_cut=a._layout:getUIByName("Panel_cut")
local b=a._layout:getUIByName("Button_cancel")
b:setTitleText(lang("translate_329"))
b=a._layout:getUIByName("Button_jump")
b:setTitleText(lang("translate_330"))
a._iconImg=a._layout:getUIByName("Image_pic")
local c=string.format("%s%s%s.png",g.resPathConst.PublicSource,"main_button/",a._icon)
a._iconImg:loadTexture(c)
a:startMotion()
end
function startMotion(a)
UIEffectUtil:playScaleToAndFadeIn(a.Image_bg,4,15,0.1,1)
UIEffectUtil:playScaleToAndFadeIn(a.Image_title,18,25,0.1,1)
UIEffectUtil:playArmatureOnce("xingongnengkaiqi_zi",nil,ccp(0,8),25,a.Image_title)
UIEffectUtil:playArmature("xingongnengkaiqi_guangzhuan",nil,ccp(275,0),24,a.panel_cut,-3)
UIEffectUtil:playArmatureOnce("xingongnengkaiqi_guangzhuan1",nil,ccp(0,0),24,a.Image_title,-2)
UIEffectUtil:playScaleToAndFadeIn(a._iconImg,35,45,2,1)
UIEffectUtil:playArmatureOnce("xingongnengkaiqi_baoguang",nil,ccp(0,0),45,a._iconImg,-2)
UIEffectUtil:playArmature("xingongnengkaiqi_huxi",nil,ccp(0,0),45,a._iconImg,-3)
UIEffectUtil:playScaleToAndFadeIn(a.Label_word,46,50,0.1,1)
UIEffectUtil:playScaleToAndFadeIn(a.Button_cancel,52,60,0.1,1)
UIEffectUtil:playScaleToAndFadeIn(a.Button_jump,52,60,0.1,1)
end
_B(_M,"_createEvents",4188)
function _cancleHandler(a)sendNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL)a:close()end
_B(_M,"_link",4249)
function clear(a)a:removeRes()super.clear()end
function getName(a)return g.panelNameConst.limitLvGiftFunOpenPanel end end)
_R("game/modules/limitLvGift/LimitLvGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
LimitLvGiftCell=_RM"limitLvGift.LimitLvGiftCell"
LimitLvGiftProxy=_RM"limitLvGift.LimitLvGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a.lv=c
a.proxy=LimitLvGiftProxy:ins()
a.proxy:checkDataAvialable(function(...)a:initlayout()end)
a:setOutSideClose(true)
end
function initlayout(a)
a.data=g.mainData.limitLvGiftData:getLimitLvGiftByLv(a.lv)or{}
a.dbDatas=a.proxy:getListDataByLv(a.lv)
a.panel=g.baseJsonUI:new("UI_limitLvGift")
a:addWidget(a.panel)
a.listView_list=a.panel:getUIByName("ListView_list")
a.btn_left=a.panel:getUIByName("Button_left")
a.btn_right=a.panel:getUIByName("Button_right")
a.lb_time=a.panel:getUIByName("Label_time")
a.lb_des=a.panel:getUIByName("Label_des")
a.lb_money=a.panel:getUIByName("Label_money")
a.lb_lv=a.panel:getUIByName("Label_lv")
a.btn_get=a.panel:getUIByName("Button_get")
a.btn_receive=a.panel:getUIByName("Button_receive")
a.btn_left=a.panel:getUIByName("Button_left")
a.btn_right=a.panel:getUIByName("Button_right")
a.btn_left:setVisible(false)
a.btn_right:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setBtnState()
a:initList()
g.util.addLabelStrokeHex(a.lb_money,"782054")
g.util.addLabelStrokeHex(a.lb_lv,"ad3404")
g.util.addLabelStrokeHex(a.lb_time,"5c3320")
g.util.addLabelStrokeHex(a.lb_des,"5c3320")
a.btn_receive:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.lb_money:setText(string.format(lang("translate_331"),a.dbDatas["price_lv"][1]))
a.lb_lv:setText(string.format(lang("boss_14"),a.dbDatas["price_lv"][2]))
local b=a:getTime()
a.lb_time:setText(g.timeUtil:getDayTimeStringBySecond(b,true))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",2183,"_lessTimerComplete",2120)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_list,LimitLvGiftCell,100,0,1,120,0)
a:setList()
end
function getTime(a)
local b=a.data["upgrade_time"]+a.dbDatas["online_seconds"]-g.timeManager:getServerTime()
return b
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()
local b=a:getTime()
if b<1 and a.state==0 then
g.tipsManager:showAlertSuspend(lang("translate_332"))
return
end
if a.state==1 then
a:getReward()
else
a:recharge()
end
end
b["Button_receive"]=function()
local b=a:getTime()
if b<1 and a.state==0 then
g.tipsManager:showAlertSuspend(lang("translate_332"))
return
end
if a.state==1 then
a:getReward()
else
a:recharge()
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_receive"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function setList(a)a._listViewAdapter:resetData(a.dbDatas["reward"])end
function setBtnState(a)
if not a.data then return end
a.state=a.data["stat"]
if a.state==0 then
a.btn_get:setVisible(true)
a.btn_receive:setVisible(false)
elseif a.state==1 then
a.btn_get:setVisible(false)
a.btn_receive:setVisible(true)
elseif a.state==2 then
a.btn_get:setVisible(false)
a.btn_receive:setVisible(true)
end
end
_B(_M,"recharge",1189)
function getReward(a)
local b=function()
g.rewardManager:addRewardsByFixTb(a.dbDatas["reward"],false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.dbDatas["reward"])
g.mainData.limitLvGiftData:removeLimitLvGiftByLv(a.lv)
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
a:close()
end
a.proxy:getReward(a.lv,b)
end
function getName(a)return g.panelNameConst.limitLvGiftPanel end
_B(_M,"dispose",2950) end)
_R("game/modules/limitLvGift/LimitLvGiftProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.limitLvGiftData}end
function getReward(a,b,c)local d=function(d,e)a:onGetReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_LEVEL_RECHARGE_GETREWARD,d,{b},true)end
function onGetReward(a,b,c,d,e)if b=="ok"then if e then e()end end end
function getListDataByLv(a,b)local c=g.databaseManager.activityLevelGiftReader:getAllIds()for d,e in ipairs(c)do local f=g.databaseManager.activityLevelGiftReader:getRowById(e)if f.level==b then return f end end return nil end end)
