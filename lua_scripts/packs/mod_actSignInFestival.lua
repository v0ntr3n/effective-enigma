local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/actSignInFestival/ActSignInFestivalPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActSignInFestivalCell=_RM"actSignInFestival.cell.ActSignInFestivalCell"
ActSignInFestivalProxy=_RM"actSignInFestival.ActSignInFestivalProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")
UIEffectUtil=_RU"UIEffectUtil"
function dispose(a)
a._listViewAdapter:dispose()
g.assetManager:removeSpriteFrameByName("UI_signin_festival")
a._resourcesUI:dispose()
for b,c in pairs(a.nums)do
c:dispose()
end
a.proxy=nil
if a.bgSpine then
a.bgSpine:dispose()
end
a:removeRes()
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a:loadRes()
a.proxy=ActSignInFestivalProxy:ins()
g.assetManager:addSpriteFrameByName("UI_signin_festival")
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL,function()a:dataReady()end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)
a.dbLen=#a.db:getAllIds()
a.proxy:getDayNum(a.db.startTime)
a:initLayout()
a:run()
a:panelReady()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_signin_festival_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bgImg=a.panel:getUIByName("Image_bg")
a.ListView_list=a.panel:getUIByName("ListView_4")
a.label_times=a.panel:getUIByName("Label_times")
a.progressBar_progress=a.panel:getUIByName("ProgressBar_bar")
a.label_time=a.panel:getUIByName("Label_time")
local b=g.timeUtil:getDateByTime(a.db.startTime)
local c=g.timeUtil:getDateByTime(a.db.endTime)
local d=string.format(lang("signInFestival_1"),b["month"],b["day"],c["month"],c["day"])
a.label_time:setText(d)
a.nums={}
for e=1,4 do
a["Panel_word"..e]=a.panel:getUIByName("Panel_word"..e)
a.nums[e]=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.nums[e]:setPosition(ccp(1,0))
a.nums[e]:setText(e)
a["Panel_word"..e]:addChild(a.nums[e])
a["imgBarBg"..e]=a.panel:getUIByName("Image_barBg"..e)
end
local f=a.db:getRowById(1)
a.panel:getUIByName("Image_7"):loadTexture(g.resPathConst.PublicSource.."word/"..f["sign_title"])
for h=1,4 do
local i=f["sign_UI"..h]
local j=a.panel:getUIByName("Image_icon"..h)
j:loadTexture(g.resPathConst.UiSource.."signin_festival/"..i[1])
j:setPosition(ccp(i[2][1],i[2][2]))
a.panel:getUIByName("Image_word"..h):loadTexture(g.resPathConst.PublicSource.."word/"..i[3])
end
a.panel:getUIByName("Image_yuanbao"):loadTexture(g.resPathConst.PublicSource.."word/"..f["sign_goldShow"])
a:createBgEffect()
a:initList()
a:initResources()
end
_B(_M,"createBgEffect",2,"createTabEvent",2748,"createTabSound",1920,"initResources",2898)
function setBarBgState(a)
local b=a.proxy:getRewardMaxNum()
a.label_times:setText(string.format("%s/%s",b,a.dbLen))
local c=a:getShowBoxNumByCurNum(b)
for d=1,4 do
if c>=d then
g.util:shader(a["imgBarBg"..d],0,true)
else
g.util:shader(a["imgBarBg"..d],1,true)
end
end
local e=b/a.dbLen*100
a.progressBar_progress:setPercent(e)
end
function getShowBoxNumByCurNum(a,b)
local c=1
for d=1,#a.isShowBoxNum do
if a.isShowBoxNum[d]<=b then
c=c+1
end
end
return c
end
function run(a)
local b=a:getListData()
a._listViewAdapter:resetData(b)
a:setBarBgState()
end
function getListData(a)
local b=a.db:getAllIds()
local c={}
a.isShowBoxNum={}
for d,e in ipairs(b)do
local f=a.db:getRowById(e)
f.fun=function()
a:setBarBgState()
local b=a:getListData()
a._listViewAdapter:resetData(b)
end
table.insert(c,f)
if f["is_show"]==1 then
table.insert(a.isShowBoxNum,f["sign"])
end
end
return c
end
function initList(a,b)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ActSignInFestivalCell,100,0,7,100,0)
end
function getName(a)return g.panelNameConst.actSignInFestivalPanel end
_B(_M,"loadRes",2,"removeRes",2) end)
_R("game/modules/actSignInFestival/ActSignInFestivalProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getDayNum(a,b)local c=g.timeUtil:getToday0AmTimeStamp(b)local d=g.timeManager:getServerTime()-c a.dayNum=math.ceil(d/86400)return a.dayNum end
function getRewardMaxNum(a)return#a:getVaReward()end
function getVaReward(a)return g.mainData.activityData:getActivitySigninFestivalData().va_reward end
function checkGetRewardById(a,b)for c,d in ipairs(a:getVaReward()or{})do if b==d then return true end end return false end
function receive(a,b,c)local d=function(d,e)a:onReceive(d,e,b,c)end g.network:sendMsg("activitySignInFestival.receive",d,{b},true)end
function onReceive(a,b,c,d,e)table.insert(a:getVaReward(),d)a:getSignInFestivalRpState()if e then e()end end
function getSignInFestivalRpState(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_SUIMOQIANDAO,isShow=a:_checkRpShow(),isAct=true})end
function _checkRpShow(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)then return false end a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)for b,c in ipairs(a.db:getAllIds())do local d=a:checkGetRewardById(c)if not d then if a:getDayNum(a.db.startTime)>=c then return true end end end return false end
_B(_M,"getState",5379)
if not _patchedDeepAudit3V1_scripts_game_modules_actSignInFestival_ActSignInFestivalProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_actSignInFestival_ActSignInFestivalProxy_lua=true local b=onReceive function onReceive(a,c,d,e,f)if c=="err"or c=="fail"or c==false or(type(c)=="table"and(c.err=="err"or c.err=="fail"))then return end return b(a,c,d,e,f)end end end end,true)
_R("game/modules/actSignInFestival/cell/ActSignInFestivalCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSignInFestivalProxy=_RM"actSignInFestival.ActSignInFestivalProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActSignInFestivalProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_signin_festival_item")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Image_gou=a.panel:getUIByName("Image_gou")
a.Image_bg1=a.panel:getUIByName("Image_bg1")
a.Image_bg2=a.panel:getUIByName("Image_bg2")
a.Image_zhezhao=a.panel:getUIByName("Image_zhezhao")
end
_B(_M,"addEffect",6304,"removeEffect",3197,"createTabEvent",2657,"createTabSound",1986)
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local b=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.fun then a.fun()end
end
a.proxy:receive(a.id,b)
end
g.festivalManager:updateRemoteCsv(b)
end
function setData(a,b,c)
super.setData(a,b,c)
a.id=b["id"]
a.sign=b["sign"]
a.reward=b["sign_in_reward"]
a.isShow=b["is_show"]
a.fun=b["fun"]
local d=a.isShow==1
a.Image_bg1:setVisible(not d)
a.Image_bg2:setVisible(d)
a:createIcon(a.reward[1])
a:setItemState()
end
_B(_M,"setItemState",6936,"getState",5379)
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a.Image_icon:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
function dispose(a)
a.proxy=nil
a:removeEffect()
super.dispose(a)
end end)
