local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
_R("game/modules/avoidAddiction/AccountUpgradePanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",2787)
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_vip_account_upgrade")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=a.panel:getUIByName("Label_content1")
local c=a.panel:getUIByName("Button_confirm")
local d=nil
if a.data then
d=a.data.des
end
b:setText(d or" ")
local e=a.panel:getUIByName("Label_content2")
e:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_cancel"]=
function()
a:close()
if g.isSDK then
g.SDKUtil.logout()
end
end
b["Button_confirm"]=
function()
g.SDKUtil.enterUserCenter()
a:close()
end
return b
end
_B(_M,"createTabSound",3340)
function getName(a)return g.panelNameConst.accountUpgradePanel end end)
_R("game/modules/avoidAddiction/AvoidAddictionComp",function(...) module(...,seeall("lib.Class"),_PS)
_layPrompt=nil
_mainAddictionTimer=nil
_noticeTimer=nil
_mainData=nil
NOTIFY_WALLOW_PROMPT="AvoidAddiction_NOTIFY_WALLOW_PROMPT"
_ins=nil
_B(_M,"ins",951)
function ctor(a,...)a:init()super.ctor(a,...)end
function stopAllTimer(a)
if(a._mainAddictionTimer)then
g.timerManager:removeTimer(a._mainAddictionTimer)
a._mainAddictionTimer=nil
end
if(a._noticeTimer)then
g.timerManager:removeTimer(a._noticeTimer)
a._noticeTimer=nil
end
end
function setShowStatus(a,b)a._mainData.bShow=b end
function init(a)a:stopAllTimer()a._mainData={bShow=false,message="",bOpenAlert=false}end
function moduleName()return"AvoidAddiction"end
function removeBuiltinBrowser(a)g.SDKUtil.closeCustomWebView()end
function showAddictionAlert(a)
if a._mainData.bShow then
if a._mainData.type==5 then
a:showAddictionAlert_2()
elseif a._mainData.type==4 then
a:showAccountUpgrade()
else
a:showAddictionAlert_1()
end
end
end
function showAccountUpgrade(a)
if g.moduleManager.getTopPanelOrSceneName()==g.sceneNameConst.mainScene then
if g.guideManager:getOnceGuideRunningState()==false and g.guideManager:getMainGuideRunningState()==false then
a._mainData.bShow=false
g.moduleManager.open(g.panelNameConst.accountUpgradePanel,{des=a._mainData.message})
end
end
end
function showAddictionAlert_1(a)
if g.moduleManager.getTopPanelOrSceneName()~=g.sceneNameConst.loginServerScene then
a._mainData.bShow=false
local b
local c
if a._mainData.type==3 then
b=function()
g.SDKUtil.logout()
end
c=lang("translate_1253")
else
b=nil
c=lang("ui_862")
end
g.alertManager:showConfirmAlert(nil,a._mainData.message,c,b)
end
end
function showAddictionAlert_2(a)
if a._mainData.bShow then
if g.moduleManager.getTopPanelOrSceneName()~=g.sceneNameConst.loginServerScene then
a._mainData.bShow=false
local b=lang("friend_18")
local c=function()
g.SDKUtil.logout()
end
local d=nil
g.alertManager:showAlert(a._mainData.message,d,b,c,lang("friend_19"),lang("friend_20"))
end
end
end
function startAvoidAddiction(a,b)
local c=g.SDKUtil.userExInfo
if c and c.isConcern==0 then
if g.otherPLinfo["isAdult"]or g.otherPLinfo["idcardStatus"]or g.otherPLinfo["isFastUser"]or g.otherPLinfo["idcardInfo"]then
g.SDKUtil.setCallback(1002,
function(c)
a:addictionCallbackOther(c)
if b then b(c)end
end
)
g.SDKUtil.avoidAddictionOther(a._mainData)
else
if b then b()end
end
return
end
g.SDKUtil.setCallback(1002,
function(c)
a:addictionCallback(c)
if b then b(c)end
end
)
g.SDKUtil.avoidAddiction(a._mainData)
end
function resetCallback(a)
local b=g.SDKUtil.userExInfo
if b.isConcern==0 then
if g.otherPLinfo["isAdult"]or g.otherPLinfo["idcardStatus"]or g.otherPLinfo["isFastUser"]or g.otherPLinfo["idcardInfo"]then
g.SDKUtil.setCallback(1002,
function(b)
a:addictionCallbackOther(b)
end
)
end
return
end
g.SDKUtil.setCallback(1002,
function(b)
a:addictionCallback(b)
end
)
end
function addictionCallbackOther(a,b)
if(tonumber(b.limit_time)==0)then
return
end
if b.type~=0 then
a._mainData.message=b.message
a._mainData.type=b.type
end
a._mainData.limit_time=b.limit_time
local c=b.type
if(c==0)then
elseif c==1 then
a:setShowStatus(true)
a:showAddictionAlert()
elseif(c==2)then
a._mainData.replay_time=b.replay_time
if(b.replay_time and tonumber(b.replay_time)>0)then
a:setShowStatus(true)
if(not a._noticeTimer)then
a:showAddictionAlert()
local d=function(...)
a:setShowStatus(true)
a:showAddictionAlert()
end
a._noticeTimer=g.timerManager:addTimer(b.replay_time,d,nil,0)
end
end
elseif c==3 then
a:removeBuiltinBrowser()
a:stopAllTimer()
a:setShowStatus(true)
a:showAddictionAlert()
elseif c==4 then
a:removeBuiltinBrowser()
a:stopAllTimer()
a:setShowStatus(true)
a:showAddictionAlert()
elseif c==5 then
a:setShowStatus(true)
a:showAddictionAlert()
end
if c~=3 or c~=4 then
local e=function(...)
g.SDKUtil.avoidAddictionOther(a._mainData)
end
a._mainAddictionTimer=g.timerManager:addTimer(a._mainData.limit_time,nil,e,1)
end
end
function addictionCallback(a,b)
if b.type~=0 then
a._mainData.message=b.message
a._mainData.type=b.type
end
a._mainData.limit_time=b.limit_time
local c=b.type
if(c==0)then
elseif c==1 then
a:setShowStatus(true)
a:showAddictionAlert()
elseif(c==2)then
a._mainData.replay_time=b.replay_time
if(b.replay_time and tonumber(b.replay_time)>0)then
a:setShowStatus(true)
if(not a._noticeTimer)then
a:showAddictionAlert()
local d=function(...)
a:setShowStatus(true)
a:showAddictionAlert()
end
a._noticeTimer=g.timerManager:addTimer(b.replay_time,d,nil,0)
end
end
elseif c==3 then
a:removeBuiltinBrowser()
a:stopAllTimer()
a:setShowStatus(true)
a:showAddictionAlert()
elseif c==4 then
a:removeBuiltinBrowser()
a:stopAllTimer()
a:setShowStatus(true)
a:showAddictionAlert()
elseif c==5 then
a:setShowStatus(true)
a:showAddictionAlert()
end
if c~=3 or c~=4 then
local e=function(...)
g.SDKUtil.avoidAddiction(a._mainData)
end
if(tonumber(b.limit_time)==0)then return end
a._mainAddictionTimer=g.timerManager:addTimer(a._mainData.limit_time,nil,e,1)
end
end end)
