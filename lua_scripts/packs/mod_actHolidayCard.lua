local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm
_R("game/modules/actHolidayCard/ActHolidayCardItem",function(...) module(...,_SU"BaseUI",_PS)
ActHolidayCardProxy=_RM"actHolidayCard.ActHolidayCardProxy"
_B(_M,"ctor",2202)
function getProxy(a)return ActHolidayCardProxy:ins()end
_B(_M,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_holidayCard")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.ListView_show=a.panel:getUIByName("ListView_show")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createMail(a)
local b=g.mainData.userdata.uname
local c=g.mainData.userdata.create_time
local d=g.timeUtil:getDateByTime(c)
local e=math.floor((g.timeManager:getServerTime()-c)/(24*3600))
local f={}
f[1]=string.format(lang("translate_4232"),b)
f[2]=lang("translate_4233")
f[3]=string.format(lang("translate_4247"),
d.year,d.month,d.day,e)
f[4]=lang("translate_4235")
f[5]=lang("translate_4236")
f[6]=lang("translate_4237")
f[7]=lang("translate_4238")
local h=18
local i=10
local j={h+i,h*2+i,h*3,h*3+i,h*2,h,h}
for k,l in ipairs(f)do
a:_createTitle(l,j[k])
end
end
function _createTitle(a,b,c)
local d={["type"]=1,["fontSize"]=14,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(560,c),d)
h:setAnchorPoint(CCPoint(0.5,0.5))
a.ListView_show:pushBackCustomItem(h)
end
_B(_M,"createTabSound",3357)
function createEventTable(a)
local b={}
b["Button_get"]=function(...)
local b=g.databaseManager.activityHolidayCardReader:getRowById(1)
local c=b.item_id
if g.mainData.userdata.can_receive and not g.mainData.userdata.can_receive[tostring(c)]then
return g.alertSuspend:showAlert(lang("activity_binding_reward"))
end
a.proxy:getCardReward()
end
b["Button_close"]=function(...)
sendNotification(g.noteConst.NOTE_ACTIVITY_HOLIDAYCARD_CLOSE)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/actHolidayCard/ActHolidayCardPanel",function(...) module(...,_SU"BasePanel",_PS)
ActHolidayCardItem=_RM"actHolidayCard.ActHolidayCardItem"
RES_CONST={
ARM_PATH="spineRes/holidayCard",
ARMATURE_URL="holidayCard/holidayCard_open",
}
_B(_M,"ctor",1763)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HOLIDAYCARD_CLOSE,a.closeCard,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_ACTIVITY_HOLIDAYCARD_CLOSE,a)end
_B(_M,"getSpineSprite",7019,"playEffect",7392)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_holidayCard_main")
a:addWidget(a.layout)
a:setBlackBg()
a.spineSprite={}
a.Panel_ani=a.layout:getUIByName("Panel_ani")
a.Panel_effect=a.layout:getUIByName("Panel_effect")
a.Panel_effect_up=a.layout:getUIByName("Panel_effect_up")
a.Button_click=a.layout:getUIByName("Button_click")
a.Button_click:setVisible(false)
a.Button_click:setTouchEnabled(false)
local function b()
a:getSpineSprite("holidayCard_standby","LIHUI",true,nil,a.Panel_ani)
a:playEffect(0.1,"holidayCard_standby_effect","holidayCard_standby_effect",true,a.Panel_effect)
a:playEffect(0.1,"holidayCard_standby_effect_up","holidayCard_standby_effect_up",true,a.Panel_effect_up)
a.Button_click:setVisible(true)
a.Button_click:setTouchEnabled(true)
end
a:getSpineSprite("holidayCard_begin","LIHUI",false,b,a.Panel_ani)
a:playEffect(0.1,"holidayCard_begin_effect","holidayCard_begin_effect",true,a.Panel_effect)
AudioEngine.playEffectByID(g.soundConst.SOUND_ACT_HOLIDAY_APPEAR)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function openCard(a)
a.Button_click:setVisible(false)
a.Button_click:setTouchEnabled(false)
a.Panel_ani:removeAllChildrenWithCleanup(true)
a.Panel_effect:removeAllChildrenWithCleanup(true)
a.Panel_effect_up:removeAllChildrenWithCleanup(true)
a.Panel_effect:setZOrder(2)
a:playEffect(1/60*6,"holidayCard_open_effect_yanhua","holidayCard_open_effect_yanhua",false,a.Panel_effect)
local function b()
a.Panel_ani:removeAllChildrenWithCleanup(true)
a.Panel_ani:removeAllNodes()
a.card=ActHolidayCardItem:new()
a.card:setAnchorPoint(CCPoint(0.5,0.5))
a.card:setPosition(ccp(-20,8))
a.Panel_ani:addChild(a.card,2)
g.uiEffectUtil:playFloat(a.card,ccp(0,-10),ccp(0,10),1)
a:playEffect(0.1,"holidayCard_standby2_effect_up","holidayCard_standby2_effect_up",true,a.Panel_effect_up)
end
g.assetManager:loadRes(RES_CONST.ARMATURE_URL)
AudioEngine.playEffectByID(g.soundConst.SOUND_ACT_HOLIDAY_OPEN)
local c=g.uiEffectUtil:playArmature("holidayCard_open","holidayCard_open",ccp(0,0),0,a.Panel_ani,0,b)
local d=c:getBone("heka")
local e=ActHolidayCardItem:new()
e:setPosition(ccp(0,-466))
d:addDisplay(e,0)
end
function closeCard(a)
a.card:setVisible(false)
a.Panel_effect_up:removeAllChildrenWithCleanup(true)
a:getSpineSprite("holidayCard_close","LIHUI",false,function(...)
a:close()
end,a.Panel_ani)
end
_B(_M,"createTabSound",1929,"createEventTable",2751)
function getName(a)return g.panelNameConst.actHolidayCardPanel end
_B(_M,"removeRes",831,"dispose",1766) end)
_R("game/modules/actHolidayCard/ActHolidayCardProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",37,"_moduleRequestMethodName",2,"parseData",36)
function isActivityOpen(a)
local b=g.databaseManager.activityHolidayCardReader:getRowById(1)
if not b then return false end local c=g.timeUtil:getSecondByString2(b.activity_picture[1])
local d=g.timeUtil:getSecondByString2(b.activity_picture[2])
if g.mainData.userdata.level>=b.open_lv
and g.timeManager:getServerTime()>=c and g.timeManager:getServerTime()<=d
and g.mainData.bagData:getNumByTempId(b.item_id)>0
and g.mainData.userdata.can_send then
return true
end
return false
end
function getCardReward(a)
local b=g.databaseManager.activityHolidayCardReader:getRowById(1)
local c=b.card_reward
if g.util:checkBagsFullByRewards(c)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.SC_HOLIDAYCARD_RECEIVEREWARD,function(a,d)
if a=="ok"then
g.mainData.userdata.can_receive[tostring(b.item_id)]=false
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
end
end,{b.item_id})
end end)
