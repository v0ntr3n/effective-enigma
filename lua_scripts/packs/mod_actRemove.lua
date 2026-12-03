local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm
_R("game/modules/actRemove/ActRemoveRechargePanel",function(...) module(...,_SU"BasePanel",_PS)
ActRemoveRechargeProxy=_RM"actRemove.ActRemoveRechargeProxy"
_proxy=nil
function dispose(a)
if a._lihui_sprite then
a._lihui_sprite:dispose()
a._lihui_sprite:removeFromParentAndCleanup(true)
end
a._lihui_sprite=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._cur_id=c
a._proxy=ActRemoveRechargeProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:setOutSideClose(true)
a:updateLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_shandang")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_word1")
local c=a._panel:getUIByName("Label_word3")
g.util.addLabelStroke(b)
g.util.addLabelStroke(c)
a._lb_gold=a._panel:getUIByName("Label_gold")
a._btn_reward=a._panel:getUIByName("Button_go")
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local d=a._panel:getUIByName("Panel_location")
local e=1108
if e then
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(e)
d:addChild(a._lihui_sprite)
end
local f=g.loginHash.returnGold
a._lb_gold:setText(f)
local h,i=a._proxy:getCanGetReward()
local j=a._panel:getUIByName("Panel_item")
local k=g.priceIconFactory:createIconByTable({g.priceTypeConst.GOLD,0,h},g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
k:setPosition(ccp(-70,0))
j:addChild(k)
local l=g.priceIconFactory:createIconByTable({g.priceTypeConst.VIP_EXP,0,i},g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
l:setPosition(ccp(70,0))
j:addChild(l)
end
_B(_M,"updateLayout",2)
function rechargeHandler(a)a._proxy:sendGetReward()end
function createTabEvent(a)
local b={}
b["Button_go"]=function()a:rechargeHandler()end
return b
end
_B(_M,"createTabSound",1950)
function getName(a)return g.panelNameConst.actRemoveRechargePanel end end)
_R("game/modules/actRemove/ActRemoveRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)_is_get_reward=nil _is_end=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2,"essentialData",37,"parseData",36)
function checkCanOpenPanel(a)
local b=g.loginHash.returnGold or 0
if b>0 then
local c=true
if a._is_get_reward then
c=false
end
if a._is_end then
c=false
end
return c
end
return false
end
function checkCanGetReward(a)
local b=g.loginHash.returnGold or 0
if b>0 then
if a._is_get_reward then
g.alertSuspend:showAlert(lang("have_get_reward"))
return
end
if a._is_end then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
return true
end
end
function getCanGetReward(a)
local b=g.loginHash.returnGold or 0
if b>0 then
local c=200000
local d=0
local e=0
if b>c then
d=b-c
d=d+c*2
e=c
else
e=b
d=b*2
end
return d,e
end
return 0,0
end
function sendGetReward(a)
local b=g.loginHash.returnGold or 0
if a:checkCanGetReward()then
g.network:sendMsg(g.netConst.SC_ACTIVITY_RECHARGEBACK,
function(b,c)
a:getRewardResponse(b)
end,{b})
end
end
function getRewardResponse(a,b)
if"ok"==b then
a._is_get_reward=true
g.moduleManager.close(g.panelNameConst.actRemoveRechargePanel)
local c,d=a:getCanGetReward()
local e={}
e[1]={g.priceTypeConst.GOLD,0,c}
e[2]={g.priceTypeConst.VIP_EXP,0,d}
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
elseif"timeover"==b then
a._is_end=true
g.alertSuspend:showAlert(lang("activity_2"))
g.moduleManager.close(g.panelNameConst.actRemoveRechargePanel)
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
elseif"error"==b then
g.alertSuspend:showAlert(lang("activity_10"))
end
end end)
