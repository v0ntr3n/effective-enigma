local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/superCheckIn/SuperCheckInDayItem",function(...) module(...,_SU"BaseListViewCell",_PS)
superCheckInData=g.mainData.superCheckInData
superCheckInProxy=_RM("superCheckIn.SuperCheckInProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_superCheckIn_item")
a:addChild(a.panel)
a.iconImg=a.panel:getUIByName("Image_icon")
a.buqianImg=a.panel:getUIByName("Image_buqian")
a.gouImg=a.panel:getUIByName("Image_gou")
a.checkInPnl=a.panel:getUIByName("Panel_checkIn")
a.armPnl=a.panel:getUIByName("Panel_noticeArm")
a.completeLab=a.panel:getUIByName("Label_buqian")
UIEffectUtil:playArmature("suimosongliTX_fangkuang",nil,ccp(0,0),0,a.armPnl)
g.util.addLabelStrokeHex(a.completeLab,"000000",1)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=g.databaseManager.superCheckInDailyReader:getRowById(a.data)
local e=superCheckInData.signMap[a.data]
if e then
a.armPnl:setVisible(false)
a.gouImg:setVisible(true)
a.buqianImg:setVisible(false)
a.checkInPnl:setVisible(false)
else
a.gouImg:setVisible(false)
if b<superCheckInData.curDay then
a.armPnl:setVisible(false)
a.buqianImg:setVisible(true)
a.checkInPnl:setVisible(true)
elseif b==superCheckInData.curDay then
a.armPnl:setVisible(true)
a.buqianImg:setVisible(false)
a.checkInPnl:setVisible(true)
else
a.armPnl:setVisible(false)
a.buqianImg:setVisible(false)
a.checkInPnl:setVisible(false)
end
end
local f=g.priceIconFactory:createIconByTable(d.sign_in_reward[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,isShowName,true)
a.iconImg:addChild(f)
f:setPosition(ccp(0,0))
end
_B(_M,"createTabSound",1998)
function createEventTable(a)
local b={}
b["Panel_checkIn"]=
function()
superCheckInProxy:checkIn(a.data)
end
return b
end
_B(_M,"clearData",222,"dispose",224) end)
_R("game/modules/superCheckIn/SuperCheckInPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
superCheckInDayItem=_RM"superCheckIn.SuperCheckInDayItem"
superCheckInRewardItem=_RM"superCheckIn.SuperCheckInRewardItem"
superCheckInData=g.mainData.superCheckInData
superCheckInProxy=_RM("superCheckIn.SuperCheckInProxy"):ins()
function ctor(a,b,c)
super.ctor(a,b)
superCheckInProxy:checkDataAvialable(function(...)a:initLayout()end)
end
_B(_M,"initLayout",2360)
function initPanel(a)
a.typeMap={}
a.panel=g.baseJsonUI:new("UI_superCheckIn_main")
a:addWidget(a.panel)
a.resourcesUI=ResourcesFreeCombineUI:new()
a.resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addChild(a.resourcesUI)
a.backBtn=a.panel:getUIByName("Button_back")
a.timesLab=a.panel:getUIByName("Label_times")
a.restLab=a.panel:getUIByName("Label_restTime1")
local b=a.panel:getUIByName("ListView_reward")
local c=a.panel:getUIByName("ListView_checkIn")
a.checkInLVA=ListViewWithBaseCellAdapter:new()
a.checkInLVA:regUI(c,superCheckInDayItem,90,5,10,90,5)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,superCheckInRewardItem,272,10,1,115)
a.checkInData={}
for d=1,30 do
a.checkInData[d]=d
end
a.rewardData=g.databaseManager.superCheckInConfigReader:getRowById(1).reqiure_number
g.util.addLabelStrokeHex(a.timesLab,"781f05",2)
g.util.addLabelStrokeHex(a.restLab,"781f05",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_danqian"),"781f05",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_restTime"),"781f05",2)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1920,"createEventTable",2599)
function setDataToUI(a)
a.timesLab:setText(superCheckInData.checkNum)
a.restLab:setText(string.format(lang("translate_1805"),30-superCheckInData.curDay))
a.checkInLVA:resetData(a.checkInData)
a.rewardLVA:resetData(a.rewardData)
end
function getName(a)return g.panelNameConst.superCheckInPanel end
function regNote(a)
regNotification(g.noteConst.NOTE_SUPER_CHECK_IN_REFRESH_PANEL,a.setDataToUI,a)
end
function removeNote(a)removeNotification(g.noteConst.NOTE_SUPER_CHECK_IN_REFRESH_PANEL,a)end
function loadRes(a)
g.assetManager:loadRes("common/chaojiqiandaoTX")
g.assetManager:loadRes("common/suimosongliTX_fangkuang")
end
function removeRes(a)
g.assetManager:removeRes("common/chaojiqiandaoTX")
g.assetManager:removeRes("common/suimosongliTX_fangkuang")
end
function clear(a)
a:removeRes()
a:removeNote()
a.resourcesUI:dispose()
super.clear(a)
end end)
_R("game/modules/superCheckIn/SuperCheckInProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)local function a()return g.mainData and g.mainData.superCheckInData end _ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.checkInCostChoose=false end
function essentialData(b)return{a()}end
function checkIn(b,c)local d=g.databaseManager.superCheckInConfigReader:getRowById(1)local e=g.mainData.userdata local f local h if c<a().curDay then f=g.util.getYByX(d.repair_times,e.vip)[2]if a().complementNum>=f then local i=#(g.databaseManager.vipReader:getAllIds())-1 local j if e.vip>=i then j=lang"translate_1882"else j=lang"translate_1806"end g.alertSuspend:showAlert(j)return end h=g.util.getYByX(d.repair_cost,a().complementNum+1)[2]if e:getAllGold()<h then g.alertSuspend:showAlert(lang"world_team_23")return end else if g.mainData.dayTaskData.super_checkin_score<d.require_activePoint then g.alertSuspend:showAlert(lang"translate_1807")return end end local k=g.databaseManager.superCheckInDailyReader:getRowById(c).sign_in_reward if g.util:checkBagsFullByRewards(k)then g.alertSuspend:showAlert(lang"translate_1714")return else if b.checkInCostChoose or not h then g.network:sendMsg(g.netConst.CS_SUPER_CHECK_IN_SIGN,function(a,d)b:onCheckIn(a,c,h,k)end,{c},true)else local l={title=lang"translate_1808",des=string.format(lang"translate_1809",h),choose=b.checkInCostChoose,confirmFunc=function(a)b.checkInCostChoose=a g.network:sendMsg(g.netConst.CS_SUPER_CHECK_IN_SIGN,function(a,d)b:onCheckIn(a,c,h,k)end,{c},true)end}g.alertManager:showChooseAlert(l)end end end
function onCheckIn(b,c,d,e,f)g.rewardManager:addRewardsByFixTb(f,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)a().checkNum=a().checkNum+1 if d<a().curDay then a().signMap[d]=2 a().complementNum=a().complementNum+1 g.mainData.userdata:delAllGold(e)else a().signMap[d]=1 end a().superCheckInRedP:refreshState()sendNotification(g.noteConst.NOTE_SUPER_CHECK_IN_REFRESH_PANEL)end
function fetchReward(a,b)local c=g.databaseManager.superCheckInConfigReader:getRowById(1)local d=c["reward"..b]if g.util:checkBagsFullByRewards(d)then g.alertSuspend:showAlert(lang"translate_1714")return end g.network:sendMsg(g.netConst.CS_SUPER_CHECK_IN_FETCH_REWARD,function(c,e)a:onFetchReward(c,b,d)end,{},true)end
function onFetchReward(b,c,d,e)a().accNum=a().accNum+1 g.rewardManager:addRewardsByFixTb(e,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)a().superCheckInRedP:refreshState()sendNotification(g.noteConst.NOTE_SUPER_CHECK_IN_REFRESH_PANEL)end
if not _patchedDeepAudit3V1_scripts_game_modules_superCheckIn_SuperCheckInProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_superCheckIn_SuperCheckInProxy_lua=true local e=onCheckIn function onCheckIn(b,c,d,f,g)b._checkingInUntil=nil if c=="err"or c=="fail"or c==false or(type(c)=="table"and(c.err=="err"or c.err=="fail"or c.ret=="err"or c.ret=="fail"))then return end if a()and a().signMap and a().signMap[d]and a().signMap[d]>0 then return end return e(b,c,d,f,g)end local c=onFetchReward function onFetchReward(a,b,d,e)if b=="err"or b=="fail"or b==false or(type(b)=="table"and(b.err=="err"or b.err=="fail"or b.ret=="err"or b.ret=="fail"))then return end return c(a,b,d,e)end end _patchedStuck99SciProxyV1=true end end,true)
_R("game/modules/superCheckIn/SuperCheckInRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
superCheckInData=g.mainData.superCheckInData
superCheckInProxy=_RM("superCheckIn.SuperCheckInProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_superCheckIn_addCell")
a:addChild(a.panel)
a.numLab=a.panel:getUIByName("Label_num")
a.gotImg=a.panel:getUIByName("Image_got")
a.fetchPnl=a.panel:getUIByName("Panel_checkIn")
a.itemPnl=a.panel:getUIByName("Panel_item")
a.bgImg=a.panel:getUIByName("Image_bg")
a.armPnl=a.panel:getUIByName("Panel_noticeArm")
UIEffectUtil:playArmature("chaojiqiandaoTX",nil,ccp(0,0),0,a.armPnl)
a.icons={}
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=g.databaseManager.superCheckInConfigReader:getRowById(1)
local e=d["reward"..c]
local f=(70+10)*#e-10
for h,i in ipairs(e)do
local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,isShowName,true)
a.itemPnl:addChild(j)
j:setPosition(ccp(-f/2+(h-1)*80,-35))
a.icons[h]=j
end
a.numLab:setText(string.format(lang("translate_1810"),b))
if a.index<=superCheckInData.accNum then
a.gotImg:setVisible(true)
a.fetchPnl:setVisible(false)
a.armPnl:setVisible(false)
a.bgImg:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_putong.png")
else
a.gotImg:setVisible(false)
if a.index==superCheckInData.accNum+1 and b<=superCheckInData.checkNum then
a.fetchPnl:setVisible(true)
a.armPnl:setVisible(true)
a.bgImg:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_kelingqu.png")
else
a.fetchPnl:setVisible(false)
a.armPnl:setVisible(false)
a.bgImg:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_putong.png")
end
end
end
_B(_M,"refreshChooseWidget",4128,"createTabSound",1998)
function createEventTable(a)
local b={}
b["Panel_checkIn"]=
function()
superCheckInProxy:fetchReward(a.index)
end
return b
end
function clearData(a)
for b,c in ipairs(a.icons)do
c:removeFromParentAndCleanup(true)
end
a.icons={}
super.clearData(a)
end
_B(_M,"dispose",224) end)
